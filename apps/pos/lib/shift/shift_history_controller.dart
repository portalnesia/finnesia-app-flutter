/*
 * Copyright (c) Portalnesia - All Rights Reserved
 * Unauthorized copying of this file, via any medium is strictly prohibited
 * Proprietary and confidential
 * Written by Putu Aditya <aditya@portalnesia.com>
 */

import 'dart:async';

import 'package:flutter/foundation.dart';
import 'package:pn_types/src/api/client.dart';
import 'package:pn_types/src/api/endpoints/pos.dart';
import 'package:pn_types/src/api/page.dart';
import 'package:pn_types/src/pos_shift.dart';
import 'package:pos/state/loadable.dart';
import 'package:pos/state/paged_loadable.dart';

/// Which shifts the history lists: all of them, or only the ones still open or already closed.
enum ShiftHistoryFilter {
  all,
  open,
  closed;

  /// The value the server filters by, or null for no filter.
  String? get wire => switch (this) {
    all => null,
    open => ShiftStatus.open.wire,
    closed => ShiftStatus.closed.wire,
  };
}

/// The shifts of the paired outlet, newest first, a page at a time (`pos-shifts-page.tsx`).
///
/// Every filter is the server's: narrowing the page already downloaded would hide the rows that
/// match on any page but the first. The outlet is the one pairing locked, so it is not a filter
/// the cashier picks: the web lists every outlet, which is not this tablet's business.
class ShiftHistoryController extends ChangeNotifier {
  ShiftHistoryController({
    required this.client,
    required this.outletId,
    this.debounce = const Duration(milliseconds: 300),
  }) {
    shifts = PagedLoadable(_readPage);
    openShifts = Loadable(_readOpenShifts);
  }

  static const _pageSize = 25;

  // The panel only needs the first page for the few drawers open at an outlet.
  static const openShiftsPageSize = 50;

  final ApiClient client;

  /// The outlet pairing locked.
  final String outletId;

  /// How long typing has to pause before the search is asked.
  final Duration debounce;

  late final PagedLoadable<POSShift> shifts;
  late final Loadable<List<POSShift>> openShifts;

  ShiftHistoryFilter _filter = ShiftHistoryFilter.all;
  ShiftHistoryFilter get filter => _filter;

  String _cashierId = '';
  String get cashierId => _cashierId;

  String _search = '';
  Timer? _searchTimer;

  ({String from, String to})? _dates;

  /// The first and last day listed, both included (`YYYY-MM-DD`), or null for every day.
  ({String from, String to})? get dates => _dates;

  /// Whether a search or a filter is keeping shifts out of the list.
  bool get narrowed =>
      _search.isNotEmpty ||
      _cashierId.isNotEmpty ||
      _dates != null ||
      _filter != ShiftHistoryFilter.all;

  Future<CursorPage<POSShift>> _readPage(String? cursor) async {
    // Asking without an outlet lets the server answer with other outlets' shifts, which is worse
    // than showing none (`ShiftDetailController` skips its reads for the same reason).
    if (outletId.isEmpty) return const CursorPage(items: []);
    return PosApi.shiftsList(
      client,
      cursor: cursor,
      query: {
        'outlet_id': outletId,
        'status': _filter.wire,
        'page_size': _pageSize,
        if (_search.isNotEmpty) 'q': _search,
        if (_cashierId.isNotEmpty) 'cashier_id': _cashierId,
        if (_dates case final dates?) ...{
          'date_from': dates.from,
          'date_to': dates.to,
        },
      },
    );
  }

  Future<List<POSShift>> _readOpenShifts() async {
    if (outletId.isEmpty) return const [];
    final page = await PosApi.shiftsList(
      client,
      query: {
        'outlet_id': outletId,
        'status': ShiftStatus.open.wire,
        'page_size': openShiftsPageSize,
      },
    );
    return page.items;
  }

  /// Reads the first page, or reads it again.
  Future<void> load() async {
    await Future.wait([shifts.load(), openShifts.load()]);
  }

  /// Looks for what is typed in the shift number and the cashier's name, once the typing pauses.
  void setSearch(String text) {
    _searchTimer?.cancel();
    _searchTimer = Timer(debounce, () {
      final wanted = text.trim();
      if (wanted == _search) return;
      _search = wanted;
      notifyListeners();
      unawaited(shifts.load());
    });
  }

  Future<void> setDates(({String from, String to})? next) async {
    if (next == _dates) return;
    _dates = next;
    notifyListeners();
    await shifts.load();
  }

  Future<void> setCashier(String id) async {
    if (id == _cashierId) return;
    _cashierId = id;
    notifyListeners();
    await shifts.load();
  }

  /// Narrows the list, and starts again from its top: a cursor points into the result the old
  /// filter made.
  Future<void> setFilter(ShiftHistoryFilter next) async {
    if (next == _filter) return;
    _filter = next;
    notifyListeners();
    await shifts.load();
  }

  @override
  void dispose() {
    _searchTimer?.cancel();
    shifts.dispose();
    openShifts.dispose();
    super.dispose();
  }
}

class ShiftCashierSearch extends ChangeNotifier with RequestGuard {
  ShiftCashierSearch({required this.client});

  final ApiClient client;
  Timer? _timer;
  LoadState<List<POSShiftCashier>> _state = const Loading();
  ({String id, String name})? _picked;

  LoadState<List<POSShiftCashier>> get state => _state;
  ({String id, String name})? get picked => _picked;

  void setQuery(String query) {
    _timer?.cancel();
    final request = startRequest();
    _timer = Timer(
      const Duration(milliseconds: 300),
      () => unawaited(_read(query, request)),
    );
  }

  void select(({String id, String name})? value) {
    if (_picked == value) return;
    _picked = value;
    notifyListeners();
  }

  Future<void> _read(String query, int request) async {
    final shown = _state;
    _state = switch (shown) {
      Ready(:final data) => Ready(data, refreshing: true),
      _ => const Loading(),
    };
    notifyListeners();
    try {
      final results = await PosApi.shiftsCashiers(
        client,
        query: {if (query.isNotEmpty) 'q': query, 'page_size': 50},
      );
      if (isCurrent(request)) _state = Ready(results);
    } on Object catch (error) {
      if (isCurrent(request)) _state = Failed(error);
      if (!isServerOrNetworkFailure(error)) rethrow;
    }
    if (isCurrent(request)) notifyListeners();
  }

  @override
  void dispose() {
    _timer?.cancel();
    super.dispose();
  }
}
