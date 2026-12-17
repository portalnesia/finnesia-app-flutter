/*
 * Copyright (c) Portalnesia - All Rights Reserved
 * Unauthorized copying of this file, via any medium is strictly prohibited
 * Proprietary and confidential
 * Written by Putu Aditya <aditya@portalnesia.com>
 */

import 'dart:async';

import 'package:flutter/foundation.dart';
import 'package:pn_pos/src/permissions.dart';
import 'package:pn_pos/src/pos_pending_sale.dart';
import 'package:pn_pos/src/pos_pending_sale_store.dart';
import 'package:pn_types/src/api/api_error.dart';
import 'package:pn_types/src/api/client.dart';
import 'package:pn_types/src/api/endpoints/pos.dart';
import 'package:pn_types/src/api/endpoints/team.dart';
import 'package:pn_types/src/api/transport.dart';
import 'package:pn_types/src/pos.dart';
import 'package:pn_types/src/pos_shift.dart';
import 'package:pn_types/src/tenant.dart';
import 'package:pos/shift/outlet_shift_mode.dart';
import 'package:pos/state/loadable.dart';
import 'package:pos/state/paged_loadable.dart';

/// What the shift screen reads: the open drawer, and behind it the figures, the movements and the
/// individual sales.
///
/// The figures are not just totals. `expected_cash` is opening plus cash sales plus cash in, minus
/// cash out and drops, so every term is listed, and the sales and movements behind it are listed
/// too: a cashier who has to explain a variance can only do that by looking at what made it
/// (`shift-page.tsx`).
///
/// **Four reads, four states.** They fail differently and the screen shows them differently: a
/// summary that could not be read must not take the sales list down with it, and the other way
/// round. The shift is read first because everything else asks by its id; the other three then
/// start together.
///
/// The shift is read from the same endpoint the till reads (`pos.shifts.getActive`, filtered by the
/// paired outlet), not taken from the gate: the outlet has one open drawer at a time, and the till
/// and this screen must never disagree about which.
class ShiftDetailController extends ChangeNotifier {
  ShiftDetailController({
    required this._client,
    required this.outletId,
    required this.userId,
    required this.membership,
    required this._queue,
    required this._queueChanges,
    POSShift? shift,
  }) : _picked = shift {
    this.shift = Loadable(() async {
      // A shift the history handed over is the one to show: nothing asks which drawer is open, and
      // this may be long closed.
      if (_picked != null) return _picked;
      // Asking without an outlet lets the server answer with another outlet's drawer, which is
      // worse than showing none (`MenuScreenController` skips its reads for the same reason).
      if (outletId.isEmpty) return null;
      return PosApi.shiftsGetActive(_client, query: {'outlet_id': outletId});
    });
    summary = Loadable(() => PosApi.shiftsGetSummary(_client, (id: _shiftId!)));
    movements = Loadable(
      () => PosApi.shiftsCashMovements(_client, (id: _shiftId!)),
    );
    // The transactions the closing figures are made of. A report the cashier cannot drill into is
    // a number they have to take on trust, and when it disagrees with the drawer the individual
    // sales are the only place the answer can be.
    sales = PagedLoadable(
      (cursor) => PosApi.salesList(
        _client,
        cursor: cursor,
        query: {'shift_id': _shiftId, 'page_size': _salesPageSize},
      ),
    );
    shiftMode = Loadable(() => readOutletShiftMode(_client, outletId));
    _queueChanges.addListener(_onQueueChanged);
  }

  static const _salesPageSize = 50;

  final ApiClient _client;

  /// The shift the history picked, or null when this reads the drawer that is open now.
  final POSShift? _picked;

  /// The outlet pairing locked.
  final String outletId;

  /// The cashier at the tablet. Null when the session names nobody.
  final String? userId;

  /// The cashier's membership in the paired company, which is where "owner" comes from.
  final UserCompany? membership;
  final PendingSaleStore _queue;
  final Listenable _queueChanges;

  late final Loadable<POSShift?> shift;
  late final Loadable<ShiftSummaryResponse> summary;
  late final Loadable<List<POSCashMovement>> movements;
  late final PagedLoadable<POSSale> sales;
  late final Loadable<OutletShiftMode?> shiftMode;
  final _queuedForClose = ValueNotifier<LoadState<int>>(const Loading());

  /// The unsent sales that hold the close back. Only a settled `Ready` of 0 lets it through:
  /// still counting, counting again (`refreshing`), and a queue that could not be read all hold
  /// it, and the screen says which.
  ValueListenable<LoadState<int>> get queuedForClose => _queuedForClose;
  int _countRevision = 0;
  int _loadRevision = 0;
  bool _disposed = false;
  bool _closeInputsReady = false;

  /// The shift the three reads behind it ask about. Set once the shift is known, and only ever
  /// read by them, which only run after that.
  String? _shiftId;

  OutletShiftMode? get shiftModeValue => switch (shiftMode.state) {
    Ready(:final data) => data,
    _ => null,
  };

  PendingShiftScope? get closeScope {
    final current = switch (summary.state) {
      Ready(:final data) => data,
      _ => null,
    };
    return current == null
        ? null
        : pendingShiftScope(shiftModeValue, _shiftId, current.cashierId);
  }

  /// Whose held baskets go when this shift closes; null clears the whole outlet's.
  ///
  /// The outlet's only when the server said the cashiers share one drawer, or named no mode (one
  /// older than the setting). While the mode is not known it is the holder's alone: the other
  /// cashiers' shifts may still be open, and a basket left over can be discarded by hand while a
  /// cleared one cannot be brought back.
  String? get heldOrdersCashierId => switch (shiftMode.state) {
    Ready(:final data) when data != OutletShiftMode.perCashier => null,
    _ => switch (summary.state) {
      Ready(:final data) => data.cashierId,
      _ => null,
    },
  };

  void _onQueueChanged() => unawaited(_countQueue());

  /// Whether the drawer, still open, belongs to someone else.
  ///
  /// Read the way the gate reads it: a session that names nobody cannot prove the drawer is the
  /// cashier's, and the safe direction is to say it is not (`resolveShiftGate`).
  ///
  /// Only for a shift that exists; without one there is nothing to hold.
  bool get isHeldByOther {
    final open = switch (shift.state) {
      Ready(:final data) => data,
      _ => null,
    };
    if (open == null) return false;
    // A closed drawer is nobody's to work: its figures are there to be read and printed, whoever
    // closed it. A status this build cannot read counts as open, the safe direction.
    if (open.status == ShiftStatus.closed) return false;
    final id = userId;
    return id == null || id.isEmpty || open.cashierId != id;
  }

  /// Whether the cashier may work another cashier's drawer (`pos.shift.override`).
  ///
  /// False until the permissions have been read, and when they could not be: the safe direction
  /// for a permission question (`Permissions.can`).
  bool get canOverride => Permissions.of(
    membership: membership,
    granted: _granted,
  ).can('pos.shift.override');

  List<String>? _granted;

  /// Reads the shift and, when it is the cashier's own, the figures behind it. Or reads them all
  /// again.
  ///
  /// Another cashier's drawer is read further only when this cashier may override it (an owner, or
  /// `pos.shift.override`): without that the screen shows no figures for it, and asking would fetch
  /// what nobody looks at.
  Future<void> load() async {
    final revision = ++_loadRevision;
    _countRevision++;
    _closeInputsReady = false;
    _queuedForClose.value = const Loading();
    await shift.load();
    if (_disposed || revision != _loadRevision) return;
    final open = switch (shift.state) {
      Ready(:final data) => data,
      _ => null,
    };
    if (open == null) return;
    if (isHeldByOther) {
      _granted = null;
      final granted = await _readGranted();
      if (_disposed || revision != _loadRevision) return;
      _granted = granted;
      if (!canOverride) return;
    }

    _shiftId = open.id;
    // `Future.wait` and not a record's `.wait`: the record form reports a failure as a
    // `ParallelWaitError`, which is neither an `ApiError` nor a `TransportException` and would
    // read as a bug (`shift_controller.dart`).
    final figures = summary.load();
    final lists = [movements.load(), sales.load()];
    final mode = shiftMode.load();
    await Future.wait([
      ...lists,
      // The count needs the figures and the mode only: a slow list must not hold the close.
      Future.wait([figures, mode]).then((_) async {
        if (_disposed || revision != _loadRevision) return;
        _closeInputsReady = true;
        await _countQueue();
      }),
    ]);
  }

  Future<void> _countQueue() async {
    if (_disposed || !_closeInputsReady) return;
    final current = switch (summary.state) {
      Ready(:final data) => data,
      _ => null,
    };
    // Without the figures the screen offers no close, so there is nothing to count for.
    if (current == null) return;
    final outlet = current.outletId.isEmpty ? outletId : current.outletId;
    final revision = ++_countRevision;
    // The last count stays readable while it is counted again, so the notice does not blink.
    _queuedForClose.value = switch (_queuedForClose.value) {
      Ready(:final data) => Ready(data, refreshing: true),
      _ => const Loading(),
    };
    try {
      final count = await _queue.count(
        outletId: outlet,
        status: null,
        shift: closeScope,
      );
      if (!_disposed && revision == _countRevision) {
        _queuedForClose.value = Ready(count);
      }
    } on PendingSaleStoreException catch (error) {
      if (!_disposed && revision == _countRevision) {
        _queuedForClose.value = Failed(error);
      }
    }
  }

  /// Asks what the server allows this cashier, unless they own the company and need no asking.
  ///
  /// Only for a drawer that is someone else's: for one's own, nothing here depends on it.
  Future<List<String>?> _readGranted() async {
    if (Permissions.of(membership: membership).isOwner) return null;
    try {
      return await TeamApi.permissionsMy(_client);
    } on ApiError {
      return null;
    } on TransportException {
      return null;
    }
  }

  @override
  void dispose() {
    _disposed = true;
    _queueChanges.removeListener(_onQueueChanged);
    shift.dispose();
    summary.dispose();
    movements.dispose();
    sales.dispose();
    shiftMode.dispose();
    _queuedForClose.dispose();
    super.dispose();
  }
}
