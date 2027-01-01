/*
 * Copyright (c) Portalnesia - All Rights Reserved
 * Unauthorized copying of this file, via any medium is strictly prohibited
 * Proprietary and confidential
 * Written by Putu Aditya <aditya@portalnesia.com>
 */

import 'dart:async';

import 'package:flutter/foundation.dart';
import 'package:pn_pos/src/pos_hold.dart';
import 'package:pn_pos/src/pos_transaction_detail.dart';
import 'package:pn_types/src/api/api_error.dart';
import 'package:pn_types/src/api/client.dart';
import 'package:pn_types/src/api/endpoints/master.dart';
import 'package:pn_types/src/api/endpoints/pos.dart';
import 'package:pn_types/src/api/transport.dart';
import 'package:pn_types/src/master_data.dart';
import 'package:pn_types/src/pos.dart';
import 'package:pos/state/loadable.dart';
import 'package:pos/till/contact_search.dart';
import 'package:pos/till/quick_create.dart';
import 'package:pos/till/till_copy.dart';

/// The transaction detail being filled in, and the customer picker it is filled from.
///
/// There is no object to port: the detail and the picker's two reads are one component's state
/// in a page. It is a controller here because the till's summary row reads the detail while the
/// sheet edits it, and because the picker's reads are worth testing without a widget.
///
/// **It does not decide what the sale is attributed to.** The server owns that: when the till
/// sends no customer it falls back to the company's `default_customer_id`, and refuses the sale
/// with `pos_customer_required` when there is no default either (`pos_service.go:1506-1513`).
/// What this controller adds is the part the cashier needs to *see*: the default is attached to
/// the detail so the row can name it, instead of the row claiming there is no customer on a sale
/// that has one.
class TransactionDetailController extends ChangeNotifier with RequestGuard {
  TransactionDetailController({
    required this.client,
    required this.outletId,

    /// From `POSPreferences`: a dine-in outlet shows a table number, a queue one does not.
    this._showTableNumber = false,
    this._showQueueNumber = false,

    /// Whether the company auto-numbers the queue. The field is drawn from [showQueueNumber];
    /// this is what asks the server for a number to put in it.
    this._queueNumberAuto = false,

    /// Whether the cashier may create a customer at all.
    ///
    /// `POST /pos/customers` needs `pos.quick_create` or `master.contact.manage`
    /// (`canQuickAddCustomer`). Asked of the caller rather than decided here, because the answer
    /// comes from the permission list the caller reads. Defaults to allowed: a caller that has
    /// not worked it out is not the same as one that has said no.
    this._canCreateContact = true,

    /// The company's `default_customer_id`, when it has one.
    ///
    /// Attached at once, before any read, because the till's summary row is drawn whether or not
    /// this sheet is ever opened. The **name** comes from the picker's list once it arrives: a
    /// name is worth having for the row, and is not worth a request of its own.
    this._defaultCustomerId,

    /// How long the search text has to sit still before the server is asked. The tablet's
    /// keyboard types a letter at a time, and a request per letter is what N+1 looks like from
    /// the UI (`optimization.md` §6.1).
    this.debounce = const Duration(milliseconds: 300),

    /// The queue numbers the held baskets of this outlet already carry.
    ///
    /// The server counts only paid sales and never sees a held basket, so without these the next
    /// sale would be offered the number a parked basket is still waiting under.
    this.heldQueueNumbers,

    /// The copy kept on the tablet: the picker's first page and the default customer, offered
    /// when the server cannot be reached. Null: no copy, as before.
    this.copy,
  }) {
    _detail = _freshDetail();
  }

  final ApiClient client;

  /// The outlet this till sells from. Stock, queue numbers and customers are all per tenant,
  /// but the queue number is per outlet.
  final String outletId;

  final Duration debounce;
  final Future<List<String?>> Function()? heldQueueNumbers;
  final TillCopy? copy;

  bool _showTableNumber;
  bool _showQueueNumber;
  bool _queueNumberAuto;
  String? _defaultCustomerId;

  bool get showTableNumber => _showTableNumber;
  bool get showQueueNumber => _showQueueNumber;
  bool get queueNumberAuto => _queueNumberAuto;
  String? get defaultCustomerId => _defaultCustomerId;

  /// Puts the company's POS settings, read again, on the detail: the table and queue fields, the
  /// queue numbering, and the default customer.
  ///
  /// A new default customer takes the place of the old one only on a sale that still carries the
  /// old one (or none): a customer the cashier picked stays. The next sale starts from the new
  /// default either way. Nothing changes, and nobody is told, when the settings are the same.
  void applyPreferences(POSPreferences? preferences) {
    final table = preferences?.showTableNumber ?? false;
    final queue = preferences?.showQueueNumber ?? false;
    final queueAuto = preferences?.queueNumberAuto ?? false;
    final defaultId = _idOrNull(preferences?.defaultCustomerId);
    final defaultChanged = defaultId != _idOrNull(_defaultCustomerId);
    if (table == _showTableNumber &&
        queue == _showQueueNumber &&
        queueAuto == _queueNumberAuto &&
        !defaultChanged) {
      return;
    }
    final numberingStarted = queueAuto && !_queueNumberAuto;
    _showTableNumber = table;
    _showQueueNumber = queue;
    _queueNumberAuto = queueAuto;
    if (defaultChanged) _replaceDefault(defaultId);
    notifyListeners();
    if (defaultChanged) unawaited(loadDefault());
    if (numberingStarted) unawaited(loadQueueNumber());
  }

  void _replaceDefault(String? next) {
    final onOldDefault =
        _detail.customerId == (_idOrNull(_defaultCustomerId) ?? '');
    _defaultCustomerId = next;
    _default = null;
    _keptDefaultName = null;
    _defaultUnread = false;
    if (!onOldDefault) return;
    _detail = _detail.withCustomerOf(
      next == null
          ? TransactionDetail.empty
          : TransactionDetail(customerId: next),
    );
  }

  bool _canCreateContact;
  TransactionDetail _detail = TransactionDetail.empty;
  LoadState<List<TransactionDetail>> _state = const Loading();
  String _search = '';

  /// The trimmed text the list on screen was asked for. Apart from [_search] so that a trailing
  /// space, which changes the field and nothing else, is not a new request.
  String _applied = '';
  String? _queuePlaceholder;

  /// The default customer with its name and pricing, once either read has found it. Kept apart
  /// from [_detail] because [reset] rebuilds that.
  TransactionDetail? _default;

  /// The default customer's name once a read has found it, else null. For a held basket's bill,
  /// which names its customer from what the till already knows rather than with a request.
  String? get defaultCustomerName => _default?.customerName;

  /// Who the server will book the sale to, by name; null when that name was never read.
  String? get soldToName {
    final onDefault =
        _detail.customerId.isEmpty || _detail.customerId == defaultCustomerId;
    return orAbsent(_detail.customerName ?? '') ??
        (onDefault ? defaultCustomerName ?? _keptDefaultName : null);
  }

  /// The default customer's name in the copy kept on the tablet, for a sale paid before the server
  /// answered who that is.
  String? _keptDefaultName;

  Future<void> _readKeptDefaultName(String id) async {
    final kept = (await copy?.read())?.defaultCustomer?.value;
    if (kept?.id == id && id == defaultCustomerId)
      _keptDefaultName = kept?.name;
  }

  Timer? _debounceTimer;
  bool _opened = false;

  /// The queue-number read on the wire, if any.
  Future<void>? _queueRead;
  bool _disposed = false;
  final _creating = QuickCreateRunner<Contact>();

  /// The codes of the customers the picker listed: a row carries none of its own.
  final _codes = <String, String>{};

  String? codeOf(String customerId) => _codes[customerId];

  void _keepCode(Contact contact) {
    if (contact.code case final code? when code.isNotEmpty) {
      _codes[contact.id] = code;
    }
  }

  /// Whether the picker offers "Add customer".
  bool get canCreateContact => _canCreateContact;

  /// Changed by the caller once it knows: the till reads the cashier's permissions after this
  /// controller is built, and the picker is drawn from this answer.
  set canCreateContact(bool value) {
    if (value == _canCreateContact) return;
    _canCreateContact = value;
    notifyListeners();
  }

  /// What the cashier has filled in so far. Read by the till's summary row as well as by the
  /// sheet, which is why it lives here and not in the sheet's own state.
  TransactionDetail get detail => _detail;

  /// The customers the picker can offer: still loading, the page, or why there is none.
  LoadState<List<TransactionDetail>> get state => _state;

  /// The next queue number the server would assign, for the field's placeholder. Null when the
  /// company does not auto-number, or when the number could not be read.
  String? get queuePlaceholder => _queuePlaceholder;

  /// What is in the picker's search field, as typed.
  String get search => _search;

  /// Reads the company's default customer by id, to put a name on the row.
  ///
  /// The default is attached by id at once (`_freshDetail`), and the row is drawn from the first
  /// frame, so without this it read "Pelanggan: Pelanggan" until the sheet had been opened and
  /// the picker's list arrived. By id rather than from that list because the list is one page of
  /// fifty, and the default is not promised to be on it.
  ///
  /// A failure leaves the customer attached and unnamed: the id is what the sale carries, the
  /// name is only for the row.
  ///
  /// Offline the copy kept on the tablet names it, when it is the copy of this customer. Answers
  /// why the read failed, or null.
  Future<Object?> loadDefault() async {
    final id = defaultCustomerId;
    if (id == null || id.isEmpty) return null;
    unawaited(_readKeptDefaultName(id));
    final read = await _readContact(id);
    if (id != defaultCustomerId) return null;
    _defaultUnread = read.retry;
    var contact = read.contact;
    if (contact != null) {
      unawaited(copy?.keep(defaultCustomer: contact));
    } else if (read.error is TransportException) {
      final kept = (await copy?.read())?.defaultCustomer?.value;
      if (kept?.id == id) contact = kept;
    }
    if (contact == null || id != defaultCustomerId) return read.error;
    _default = TransactionDetail.fromContact(contact);
    _applyContact(contact);
    return read.error;
  }

  /// Reads again what the till's refresh covers here: the default customer (its name and
  /// pricing) and the picker's page for the search in use, keeping the rows on screen
  /// meanwhile. Answers why a read failed, or null when both worked.
  Future<Object?> refresh() async {
    final (defaultFailed, listFailed) = await (
      loadDefault(),
      _refreshContacts(),
    ).wait;
    return defaultFailed ?? listFailed;
  }

  /// The default customer could not be read for want of a connection: [retryUnreadContacts] reads
  /// it again.
  bool _defaultUnread = false;

  /// The customer of a resumed basket or a picked activity item that could not be read for want of
  /// a connection. The sale prices from what the basket carried until [retryUnreadContacts] reads it.
  String? _unreadCustomerId;

  Future<void>? _retrying;

  /// Reads again the customers that could not be read offline: the company's default, and the
  /// customer of a resumed basket while it is still the one on the sale. Their live name and
  /// pricing then replace what the sale carried, as on the web, where the contact query is read
  /// again once the browser is back online.
  ///
  /// Called by the till when a sync reached the server. A customer that is read, or that the
  /// server refused (a 4xx is an answer), is not asked about again; at most two reads, and one
  /// retry at a time.
  Future<void> retryUnreadContacts() =>
      _retrying ??= _retryUnread().whenComplete(() => _retrying = null);

  Future<void> _retryUnread() async {
    if (_disposed) return;
    if (_defaultUnread) await loadDefault();
    final id = _unreadCustomerId;
    if (id == null || _disposed) return;
    if (id != _detail.customerId ||
        (id == defaultCustomerId && _default != null)) {
      // Another customer is on the sale now, or the default's read above has named it.
      _unreadCustomerId = null;
      return;
    }
    final read = await _readContact(id);
    // Only the mark of the customer that was read: the cashier may have resumed another basket
    // whose customer could not be read while this read was on the wire.
    if (!read.retry && _unreadCustomerId == id) _unreadCustomerId = null;
    final contact = read.contact;
    if (contact != null) _applyContact(contact);
  }

  /// Customer [id] as the server has it, or null when it could not be read (which is not an
  /// error here: the id is what the sale carries; the name and the categories only name the row
  /// and price the cart). [retry] says the read never got an answer (no connection, or a server
  /// error) and is worth asking again.
  Future<({Contact? contact, bool retry, Object? error})> _readContact(
    String id,
  ) async {
    try {
      return (
        contact: await MasterApi.contactsGet(client, (id: id)),
        retry: false,
        error: null,
      );
    } on Object catch (error) {
      if (!isServerOrNetworkFailure(error)) rethrow;
      final unanswered =
          error is TransportException ||
          (error is ApiError && error.status >= 500);
      return (contact: null, retry: unanswered, error: error);
    }
  }

  /// Puts the name and pricing of [contact] on the sale, only while it is still the customer on
  /// it: the cashier may have picked someone else while the read was on the wire. The rest of the
  /// detail (memo, table, queue number) stays as it is.
  void _applyContact(Contact contact) {
    if (_disposed || _detail.customerId != contact.id) return;
    _detail = _detail.withCustomerOf(TransactionDetail.fromContact(contact));
    notifyListeners();
  }

  /// Reads the picker's first page, once, and the next queue number when the sale has none.
  ///
  /// Called when the sheet opens. The list is read once, and a first attempt that failed is
  /// retried: the flag is set on success, not on the attempt.
  ///
  /// The queue number is normally in place before the sheet is ever opened ([loadQueueNumber]
  /// runs when the till starts and after every [reset]); reading it again here covers a read that
  /// failed then.
  Future<void> open() async {
    if (!_opened) {
      await _readContacts();
      if (_state is! Ready) return;
      _opened = true;
    }
    await loadQueueNumber();
  }

  /// Gives the sale on the till its queue number, when the company auto-numbers and the sale has
  /// none yet.
  ///
  /// Called when the till starts and after every [reset], because the till's summary row shows
  /// the number from the first frame: reading it only when the sheet opened left the row on "-"
  /// until the cashier opened and closed the sheet.
  ///
  /// A read already on the wire is shared rather than repeated: the sheet opened right after a
  /// hold would otherwise ask a second time for the number the first read is about to bring.
  Future<void> loadQueueNumber() {
    if (!(showQueueNumber && queueNumberAuto)) return Future.value();
    if (_detail.queueNumber.isNotEmpty) return Future.value();
    return _queueRead ??= _readQueueNumber().whenComplete(
      () => _queueRead = null,
    );
  }

  Future<void> _readQueueNumber() async {
    String? serverNext;
    try {
      serverNext = await PosApi.queueNext(
        client,
        query: {'outlet_id': outletId},
      );
    } on Object catch (error) {
      // A queue number that could not be read must not take the customer list with it: the two
      // are separate reads, and attaching a customer is still worth doing without a number.
      if (!isServerOrNetworkFailure(error)) rethrow;
    }
    _queuePlaceholder = suggestQueueNumber(
      serverNext,
      await heldQueueNumbers?.call() ?? const [],
    );
    if (_disposed) return;
    _fillQueueNumber();
    notifyListeners();
  }

  /// Asks again for what is in the picker's search field now: the failed state's button. Not
  /// [open], which reads the list once and so does nothing for a search that failed later.
  Future<void> retryContacts() async {
    _debounceTimer?.cancel();
    _applied = _search.trim();
    await _readContacts();
    if (_state is Ready) _opened = true;
  }

  /// Records what the cashier typed, and asks the server once they stop.
  void setSearch(String text) {
    _search = text;
    notifyListeners();
    _debounceTimer?.cancel();
    _debounceTimer = Timer(debounce, () {
      final wanted = text.trim();
      if (_disposed || wanted == _applied) return;
      _applied = wanted;
      _readContacts();
    });
  }

  /// Picks [picked] as the sale's customer, or clears it when its id is empty.
  void pickCustomer(TransactionDetail picked) {
    // With its pricing: the cart prices for the customer on the sale.
    _detail = _detail.withCustomerOf(picked);
    notifyListeners();
  }

  void setMemo(String memo) {
    _detail = _detail.copyWith(customerMemo: memo);
    notifyListeners();
  }

  void setTableNumber(String number) {
    _detail = _detail.copyWith(tableNumber: number);
    notifyListeners();
  }

  void setQueueNumber(String number) {
    _detail = _detail.copyWith(queueNumber: number);
    notifyListeners();
  }

  /// The sales channel the cashier picked; `''` goes back to the outlet's default. The next sale
  /// starts on the default again ([reset]).
  void setSalesChannel(String id) {
    _detail = _detail.copyWith(salesChannelId: id);
    notifyListeners();
  }

  /// The bill's salesperson. A null or empty id clears both id and name, as in
  /// JavaScript (`''` is falsy): a name behind no id would name nobody. A fresh
  /// detail ([reset]) carries none, with the rest of the detail.
  void setSales(String? id, String? name) {
    if (id == null || id.isEmpty) {
      _detail = _detail.copyWith(salesId: '', salesName: null);
    } else {
      _detail = _detail.copyWith(salesId: id, salesName: name);
    }
    notifyListeners();
  }

  /// Puts an activity item picked from the list on the sale ([TransactionDetail.withActivityItem]).
  /// [salesOn] is whether Komisi Sales is on at this till.
  ///
  /// Its customer is on the sale at once and priced once the contact is read, unless they were on
  /// the sale already: their pricing is then known.
  Future<void> pickActivityItem(
    ActivityItemForSale item, {
    required bool salesOn,
  }) async {
    final before = _detail;
    _detail = before.withActivityItem(item, salesOn: salesOn);
    final customerId = item.customer?.id;
    if (customerId != null && customerId == before.customerId) {
      _detail = _detail
          .withCustomerOf(before)
          .copyWith(customerName: item.customer?.name);
      notifyListeners();
      return;
    }
    notifyListeners();
    if (customerId != null) await _readAttached(customerId);
  }

  /// Takes the activity item off the sale; the customer and salesperson it brought stay.
  void removeActivityItem() {
    _detail = _detail.withoutActivityItem();
    notifyListeners();
  }

  /// The activity item alone, as a merged basket carries it. A null or empty id clears both, as
  /// [setSales] does.
  void setActivityItem(String? id, String? label) {
    final item = activityFromHeld(id, label);
    _detail = _detail.copyWith(
      activityItemId: item.id,
      activityItemLabel: item.label,
    );
    notifyListeners();
  }

  /// Puts back what a held basket carried, and names the customer.
  ///
  /// The customer is attached at once with the name the basket was held with, so it shows offline
  /// too. A basket held before names were kept has the id alone: its name is unknown (`''`, which
  /// is not `null`: see [TransactionDetail.shownCustomerName]) until the read by id comes back,
  /// which also refreshes a kept name.
  Future<void> restore(TransactionDetail held) async {
    final kept = held.customerName?.trim() ?? '';
    _detail = held.copyWith(
      customerName: held.customerId.isEmpty
          ? null
          : kept.isEmpty
          ? ''
          : kept,
    );
    _unreadCustomerId = null;
    notifyListeners();
    if (held.customerId.isEmpty) return;
    await _readAttached(held.customerId);
  }

  /// Reads customer [id], just attached to the sale, for their live name and pricing. One that got
  /// no answer is left to [retryUnreadContacts].
  Future<void> _readAttached(String id) async {
    _unreadCustomerId = null;
    final read = await _readContact(id);
    // Only while it is still the customer on the sale: the read below is for this sale's row.
    if (read.retry && _detail.customerId == id) _unreadCustomerId = id;
    final contact = read.contact;
    if (contact != null) _applyContact(contact);
  }

  /// Back to nothing filled in, for the next sale. The company's default customer is attached
  /// again: a fresh sale belongs to the same default as the one before it.
  void reset() {
    _detail = _freshDetail();
    _search = '';
    _applied = '';
    _debounceTimer?.cancel();
    notifyListeners();
    // Not awaited: the row shows "-" until the number arrives, and a bug it rethrows stays loud.
    unawaited(loadQueueNumber());
  }

  /// Adds a customer from the till, without leaving it, and offers it at the top of the list.
  ///
  /// Name, phone, email, and the [attributes] the company made required
  /// (`formEntryPayload`; empty sends no key). [attributeFields] are the server paths the
  /// form shows a message under (`formEntryPaths`). Terms, accounts and addresses stay on the contact page. A name
  /// of nothing but spaces is refused here, before it leaves; one create goes out at a time
  /// ([QuickCreateRunner]).
  Future<QuickCreateOutcome<Contact>> create({
    required String name,
    required String phone,
    required String email,
    Map<String, Object?> attributes = const {},
    Iterable<String> attributeFields = const [],
  }) async {
    final trimmed = name.trim();
    if (trimmed.isEmpty) return const QuickCreateInvalid();

    final outcome = await _creating.run(
      () => PosApi.customersCreate(
        client,
        POSQuickCustomerDTO(
          name: trimmed,
          phone: orAbsent(phone),
          email: orAbsent(email),
          attributes: attributes.isEmpty ? null : attributes,
        ),
      ),
      fields: ['name', 'phone', 'email', ...attributeFields],
    );
    if (outcome case QuickCreateOk(:final created)) {
      _keepCode(created);
      _offer(TransactionDetail.fromContact(created));
    }
    return outcome;
  }

  /// Reads the picker's page for whatever is in the search field now.
  Future<void> _readContacts() async {
    final request = startRequest();
    final shown = _state;
    if (shown is Ready<List<TransactionDetail>>) {
      // The list already on screen stays while the next one is on its way: clearing it would
      // make the picker blink empty on every letter.
      _state = Ready(shown.data, refreshing: true);
      notifyListeners();
    } else if (shown is Failed<List<TransactionDetail>>) {
      _state = const Loading();
      notifyListeners();
    }
    try {
      final contacts = await _fetchContacts(_applied);
      if (!isCurrent(request)) return;
      _showContacts(contacts);
    } on Object catch (error) {
      if (isCurrent(request)) _state = Failed(error);
      if (!isServerOrNetworkFailure(error)) rethrow;
    }
    if (_disposed) return;
    notifyListeners();
  }

  /// Reads the picker's page again for the search in use (the till's refresh), keeping the rows
  /// on screen meanwhile and when it fails. Answers why it failed, or null; a page replaced by
  /// the copy for want of a connection is a failure too.
  Future<Object?> _refreshContacts() async {
    final request = startRequest();
    final shown = _state;
    final rows = shown is Ready<List<TransactionDetail>> ? shown.data : null;
    if (rows != null) {
      _state = Ready(rows, refreshing: true);
      notifyListeners();
    }
    _contactsFellBack = null;
    Object? failed;
    try {
      final contacts = await _fetchContacts(_applied);
      if (isCurrent(request)) {
        _showContacts(contacts);
        _opened = true;
      }
      failed = _contactsFellBack;
    } on Object catch (error) {
      if (!isServerOrNetworkFailure(error)) rethrow;
      failed = error;
      if (isCurrent(request)) {
        _state = rows == null ? Failed(error) : Ready(rows);
      }
    }
    if (!_disposed) notifyListeners();
    return failed;
  }

  /// Why the last page fell back to the copy, for [_refreshContacts] to report.
  Object? _contactsFellBack;

  /// The picker's page for [search]: the server's, kept as the copy when it is the first page;
  /// or, when the server cannot be reached, the copy searched here. A server error is thrown as
  /// before: it is an answer, and the picker shows it.
  ///
  /// The search itself lives in [searchContacts], shared with the salesperson picker. What stays
  /// here is the customer copy in both directions: the first page is kept for the offline till,
  /// and a fallback to that copy is remembered for [_refreshContacts] to report. The helper
  /// cannot do either, because it does not know which part of the copy a type belongs to.
  Future<List<Contact>> _fetchContacts(String search) async {
    final kept = (await copy?.read())?.customers?.value;
    final result = await searchContacts(
      client,
      type: ContactType.customer,
      query: search,
      cached: kept,
    );
    if (result.fellBack case final error?) _contactsFellBack = error;
    if (search.isEmpty && result.fellBack == null) {
      unawaited(copy?.keep(customers: result.contacts));
    }
    return result.contacts;
  }

  void _showContacts(List<Contact> contacts) {
    contacts.forEach(_keepCode);
    _state = Ready([
      for (final contact in contacts) TransactionDetail.fromContact(contact),
    ]);
    _fillCustomerName();
  }

  /// Puts [created] at the top of the picker's list, once.
  ///
  /// The cashier has just made this customer and wants to pick them; making them search for the
  /// name they just typed would be a strange way to finish the job.
  void _offer(TransactionDetail created) {
    final current = _state;
    final rows = current is Ready<List<TransactionDetail>>
        ? current.data
        : const <TransactionDetail>[];
    _state = Ready([
      created,
      for (final row in rows)
        if (row.customerId != created.customerId) row,
    ]);
    notifyListeners();
  }

  /// Fills in the name for a customer that is attached without one.
  ///
  /// The company's default customer is attached by id alone, because its name would otherwise
  /// cost a request of its own for a row that is usually read and never opened. Once the picker's
  /// list is in hand the name is there for free.
  void _fillCustomerName() {
    if (_detail.customerId.isEmpty) return;
    final name = _detail.customerName;
    if (name != null && name.isNotEmpty) return;
    final rows = switch (_state) {
      Ready(:final data) => data,
      _ => const <TransactionDetail>[],
    };
    for (final row in rows) {
      if (row.customerId == _detail.customerId) {
        _detail = _detail.withCustomerOf(row);
        if (row.customerId == defaultCustomerId) _default = row;
        return;
      }
    }
  }

  /// Puts the server's next queue number in the field, when the cashier has not filled it in.
  void _fillQueueNumber() {
    final number = _queuePlaceholder;
    if (number == null || number.isEmpty) return;
    if (_detail.queueNumber.isNotEmpty) return;
    _detail = _detail.copyWith(queueNumber: number);
  }

  /// A detail for a fresh sale: nothing filled in, with the company's default customer on it.
  TransactionDetail _freshDetail() {
    final id = defaultCustomerId;
    if (id == null || id.isEmpty) return TransactionDetail.empty;
    // The name and pricing once they are known, so the sale after this one starts with them and
    // the row does not go back to "Pelanggan" for want of a second request.
    return _default ?? TransactionDetail(customerId: id);
  }

  @override
  void dispose() {
    _disposed = true;
    _debounceTimer?.cancel();
    super.dispose();
  }
}

/// An id, or null when there is none worth naming.
String? _idOrNull(String? id) => (id == null || id.isEmpty) ? null : id;
