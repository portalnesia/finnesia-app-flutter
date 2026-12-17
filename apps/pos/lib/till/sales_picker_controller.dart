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

  /// Reads the first page, once; a page that failed is asked for again. Called when the
  /// picker opens. What changes on the server meanwhile comes with [refresh].
  Future<void> open() async {
    if (_state is Ready<List<Contact>>) return;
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
      if (isCurrent(request)) _state = Ready(_activeOnly(result.contacts));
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
  ///
  /// The first page is kept for the offline till as the server gave it, inactive people and
  /// all: the offline search hides them on its own pass.
  Future<({List<Contact> contacts, TransportException? fellBack})> _fetch(
    String query,
  ) async {
    final kept = (await copy?.read())?.salesPeople?.value;
    final result = await searchContacts(
      client,
      type: ContactType.sales,
      query: query,
      cached: kept,
    );
    if (query.isEmpty && result.fellBack == null) {
      unawaited(copy?.keep(salesPeople: result.contacts));
    }
    return result;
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
