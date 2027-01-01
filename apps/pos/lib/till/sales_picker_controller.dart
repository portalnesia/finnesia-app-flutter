/*
 * Copyright (c) Portalnesia - All Rights Reserved
 * Unauthorized copying of this file, via any medium is strictly prohibited
 * Proprietary and confidential
 * Written by Putu Aditya <aditya@portalnesia.com>
 */

import 'dart:async';

import 'package:flutter/foundation.dart';
import 'package:pn_types/src/api/client.dart';
import 'package:pn_types/src/api/endpoints/master.dart';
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
/// The whole list, by name, is kept as the `salesPeople` part of the till copy whenever its
/// first page is read, and offline the search answers from that copy through the same helper.
/// The till reads it when it opens, so a cashier who never opened the picker can still pick
/// somebody offline. A searched page is not kept: it is one letter's answer.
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

  /// The till copy the list is kept in and searched offline. Null: no copy.
  final TillCopy? copy;

  final Duration debounce;

  LoadState<List<Contact>> _state = const Loading();
  String _search = '';

  /// The trimmed text last asked for. Set when the request goes out, not when it answers: a
  /// search cleared while it is on the wire must ask again, or its answer lands under an
  /// empty field.
  String _applied = '';
  Timer? _debounceTimer;
  bool _disposed = false;

  /// The salespeople the picker can offer: still loading, the page (active ones only),
  /// or why there is none.
  LoadState<List<Contact>> get state => _state;

  /// What is in the picker's search field, as typed.
  String get search => _search;

  /// Whether the rows on screen are the kept ones, for want of a connection.
  bool _fromCopy = false;

  /// Reads the first page, once; a page that failed, or that the copy stood in for, is asked for
  /// again. Called when the till opens and when the picker does. What changes on the server
  /// meanwhile comes with [refresh].
  Future<void> open() async {
    if (_state is Ready<List<Contact>> && !_fromCopy) return;
    await _read();
  }

  /// Asks again for what is in the search field now: the failed state's button.
  Future<void> retry() {
    _debounceTimer?.cancel();
    _applied = _search.trim();
    return _read();
  }

  /// Reads the page for the search in use again (the till's refresh), keeping the rows on
  /// screen meanwhile and when it fails. Answers why it failed, or null; a page answered from
  /// the copy for want of a connection is a failure too.
  Future<Object?> refresh() async {
    final request = startRequest();
    final shown = _state;
    final rows = shown is Ready<List<Contact>> ? shown.data : null;
    if (rows != null) {
      _state = Ready(rows, refreshing: true);
      notifyListeners();
    }
    Object? failed;
    try {
      final result = await _fetch(_applied);
      if (isCurrent(request)) {
        _state = Ready(_activeOnly(result.contacts));
        _fromCopy = result.fellBack != null;
      }
      failed = result.fellBack;
    } on Object catch (error) {
      if (isCurrent(request)) {
        _state = rows == null ? Failed(error) : Ready(rows);
      }
      if (!isServerOrNetworkFailure(error)) rethrow;
      failed = error;
    }
    if (!_disposed) notifyListeners();
    return failed;
  }

  /// Records what the cashier typed, and asks the server once they stop. A text that
  /// trims to what is already on screen asks nothing.
  void setQuery(String text) {
    _search = text;
    _debounceTimer?.cancel();
    if (_disposed) return;
    _debounceTimer = Timer(debounce, () {
      final wanted = text.trim();
      if (_disposed) return;
      // A text already asked for asks nothing, unless that asking failed.
      if (wanted == _applied && _state is! Failed<List<Contact>>) return;
      _applied = wanted;
      unawaited(_read());
    });
  }

  /// Reads the page for [_applied].
  Future<void> _read() async {
    final request = startRequest();
    switch (_state) {
      // The list already on screen stays while the next one is on its way: clearing it
      // would make the picker blink empty on every letter.
      case Ready(:final data):
        _state = Ready(data, refreshing: true);
        notifyListeners();
      case Failed():
        _state = const Loading();
        notifyListeners();
      case Loading():
        break;
    }
    try {
      final result = await _fetch(_applied);
      if (!isCurrent(request)) return;
      _state = Ready(_activeOnly(result.contacts));
      _fromCopy = result.fellBack != null;
    } on Object catch (error) {
      if (isCurrent(request)) _state = Failed(error);
      if (!isServerOrNetworkFailure(error)) rethrow;
    }
    if (_disposed) return;
    notifyListeners();
  }

  /// One page of salespeople for [query]: the server's, or the kept list searched
  /// here when the server cannot be reached (the helper's fallback). A server refusal
  /// propagates: it is an answer, and the picker shows it. The kept list is read through
  /// the copy at the start of the read, so a list kept by an earlier visit is searched.
  Future<
    ({List<Contact> contacts, String? nextCursor, TransportException? fellBack})
  >
  _fetch(String query) async {
    final kept = (await copy?.read())?.salesPeople?.value;
    final result = await searchContacts(
      client,
      type: ContactType.sales,
      query: query,
      cached: kept,
    );
    if (query.isEmpty && result.fellBack == null) {
      unawaited(_keepAll(result.contacts, result.nextCursor));
    }
    return result;
  }

  /// Pages of [_keptPageSize] read after the first one: two thousand people. A company with more
  /// keeps the first ones and finds the rest online.
  static const _keptPages = 10;
  static const _keptPageSize = 200;

  int _keeping = 0;

  /// Keeps everybody who can be picked, from [first] and the pages after it. All of them or, when
  /// one cannot be read, what was kept before: a shorter list would hide people it used to offer.
  ///
  /// One request after another, since each page names the cursor of the next.
  Future<void> _keepAll(List<Contact> first, String? next) async {
    final copy = this.copy;
    if (copy == null) return;
    final run = ++_keeping;
    final people = [...first];
    var cursor = next;
    for (var page = 0; cursor != null && page < _keptPages; page++) {
      final asked = cursor;
      try {
        final answer = await MasterApi.contactsList(
          client,
          cursor: asked,
          query: {'type': ContactType.sales.wire, 'page_size': _keptPageSize},
        );
        people.addAll(answer.items);
        cursor = answer.nextCursor == asked ? null : answer.nextCursor;
      } on Object catch (error) {
        if (!isServerOrNetworkFailure(error)) rethrow;
        if ((await copy.read()).salesPeople != null) return;
        // Nothing was kept yet: some of them is better than nobody.
        cursor = null;
      }
      // The till is gone, or a newer read keeps its own list.
      if (_disposed || run != _keeping) return;
    }
    await copy.keep(
      salesPeople: [
        for (final person in _activeOnly(people))
          Contact(
            id: person.id,
            name: person.name,
            code: person.code,
            type: person.type,
          ),
      ],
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
