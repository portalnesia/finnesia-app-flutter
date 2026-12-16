/*
 * Copyright (c) Portalnesia - All Rights Reserved
 * Unauthorized copying of this file, via any medium is strictly prohibited
 * Proprietary and confidential
 * Written by Putu Aditya <aditya@portalnesia.com>
 */

import 'dart:async';

import 'package:flutter/foundation.dart';
import 'package:pn_types/src/api/client.dart';
import 'package:pn_types/src/api/transport.dart';
import 'package:pn_types/src/master_data.dart';
import 'package:pos/state/loadable.dart';
import 'package:pos/till/contact_search.dart';
import 'package:pos/till/till_copy.dart';

/// The salesperson picker's search, and its first page (Komisi Sales §C.4).
///
/// The same shape as the cashier search it follows ([ShiftCashierSearch] in the shift
/// history): typing is debounced, a newer search makes every earlier answer stale, and
/// the list on screen stays while the next page is on its way. The search itself is
/// [searchContacts] with `type: SALES` — the customer picker's helper, shared rather
/// than copied — and a person who is no longer active is hidden here: the server lists
/// them, and the till must not offer someone the back office switched off.
///
/// The first page (no search) is kept as the `salesPeople` part of the till copy, and
/// offline the search answers from that copy through the same helper. A searched page
/// is not kept: it is one letter's answer, and keeping it would replace the page the
/// offline till opens with.
class SalesPickerController extends ChangeNotifier with RequestGuard {
  SalesPickerController({
    required this.client,
    this.copy,

    /// How long the search text has to sit still before the server is asked, as in
    /// [ShiftCashierSearch] and the customer picker: a request per letter is what N+1
    /// looks like from the UI (`optimization.md` §6.1).
    this.debounce = const Duration(milliseconds: 300),
  });

  final ApiClient client;

  /// The till copy the first page is kept in and searched offline. Null: no copy.
  final TillCopy? copy;

  final Duration debounce;

  LoadState<List<Contact>> _state = const Loading();
  String _search = '';
  String _applied = '';
  Timer? _debounceTimer;
  bool _opened = false;
  bool _disposed = false;

  /// The salespeople the picker can offer: still loading, the page (active ones only),
  /// or why there is none.
  LoadState<List<Contact>> get state => _state;

  /// What is in the picker's search field, as typed.
  String get search => _search;

  /// Reads the first page, once. Called when the picker opens; a first attempt that
  /// failed is retried by typing again, as the cashier search does.
  Future<void> open() async {
    if (_opened) return;
    await _read('');
    if (_state is Ready<List<Contact>>) _opened = true;
  }

  /// Records what the cashier typed, and asks the server once they stop. A text that
  /// trims to what is already on screen asks nothing.
  void setQuery(String text) {
    _search = text;
    _debounceTimer?.cancel();
    _debounceTimer = Timer(debounce, () {
      final wanted = text.trim();
      if (_disposed) return;
      // The text already on screen asks nothing; a failed page asks again when typed
      // again, so the guard is the answer shown, not the last text asked about.
      if (wanted == _applied && _state is! Failed<List<Contact>>) return;
      unawaited(_read(wanted));
    });
  }

  Future<void> _read(String query) async {
    final request = startRequest();
    final shown = _state;
    if (shown is Ready<List<Contact>>) {
      // The list already on screen stays while the next one is on its way: clearing it
      // would make the picker blink empty on every letter.
      _state = Ready(shown.data, refreshing: true);
      notifyListeners();
    }
    try {
      final result = await _fetch(query);
      if (!isCurrent(request)) return;
      _state = Ready(_activeOnly(result.contacts));
      _applied = query;
      if (query.isEmpty && result.fellBack == null) {
        // The first page, kept for the offline till. What stays on screen is the active
        // subset; what is kept is the page the server gave, so the offline search hides
        // the inactive on its own pass.
        unawaited(copy?.keep(salesPeople: result.contacts));
      }
      _opened = true;
    } on Object catch (error) {
      if (isCurrent(request)) _state = Failed(error);
      if (!isServerOrNetworkFailure(error)) rethrow;
    }
    if (_disposed) return;
    notifyListeners();
  }

  /// One page of salespeople for [query]: the server's, or the kept first page searched
  /// here when the server cannot be reached (the helper's fallback). A server refusal
  /// propagates: it is an answer, and the picker shows it. The kept page is read through
  /// the copy at the start of the read, so a page kept by an earlier visit is searched.
  Future<({List<Contact> contacts, TransportException? fellBack})> _fetch(
    String query,
  ) async {
    final kept = (await copy?.read())?.salesPeople?.value;
    return searchContacts(
      client,
      type: ContactType.sales,
      query: query,
      cached: kept,
    );
  }

  /// Hides a salesperson the back office switched off. A record without the flag reads
  /// active (`Contact.isActive` defaults true), so only an explicit off hides.
  static List<Contact> _activeOnly(List<Contact> contacts) => [
    for (final contact in contacts)
      if (contact.isActive) contact,
  ];

  @override
  void dispose() {
    _disposed = true;
    _debounceTimer?.cancel();
    super.dispose();
  }
}
