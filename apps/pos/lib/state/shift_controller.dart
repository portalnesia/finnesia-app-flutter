/*
 * Copyright (c) Portalnesia - All Rights Reserved
 * Unauthorized copying of this file, via any medium is strictly prohibited
 * Proprietary and confidential
 * Written by Putu Aditya <aditya@portalnesia.com>
 */

import 'dart:async';

import 'package:flutter/foundation.dart';
import 'package:pn_pos/src/pos_till_cache.dart';
import 'package:pn_pos/src/shift_gate.dart';
import 'package:pn_types/src/api/api_error.dart';
import 'package:pn_types/src/api/client.dart';
import 'package:pn_types/src/api/endpoints/pos.dart';
import 'package:pn_types/src/api/transport.dart';
import 'package:pn_types/src/native/analytics_port.dart';
import 'package:pn_types/src/pos.dart';
import 'package:pn_types/src/pos_shift.dart';
import 'package:pos/shift/shift_forms_controller.dart';
import 'package:pos/shift/submit_problem.dart';
import 'package:pos/state/loadable.dart';
import 'package:pos/till/cart_parking.dart';

/// What the gate decides from: the drawer that is open (if any), and the company's POS
/// preferences.
///
/// The preferences are read here because the gate already asks for them, and one request that
/// answers several questions is cheaper than several that answer one each. The till's detail
/// sheet reads `show_table_number` and `default_customer_id` off the same answer rather than
/// asking for the settings again.
typedef ShiftContext = ({POSShift? shift, POSPreferences preferences});

/// The state behind the shift gate: what the till reads before it may sell, which open shift the
/// cashier has consciously chosen to continue, and the act of opening one.
///
/// Where `pos-page.tsx` holds two queries and a `useSyncExternalStore` and `shift-gate.tsx` holds
/// the open form, this is one object, so the gate (which asks) and the till (which may render)
/// cannot disagree about whether the decision was made.
///
/// **The decision to continue lives here and nowhere else.** Not in storage: persisting it would
/// silently resume yesterday's shift on the next sign-in, which is the mistake the "already
/// open" screen exists to prevent (`plan/ui/findings.md` F6). The controller belongs to the
/// screen, so a sign-out that removes the screen removes the decision with it.
class ShiftController extends ChangeNotifier {
  ShiftController({
    required this._client,
    required this.outletId,
    required this.userId,
    required this._analytics,
    this._copyStore,
    this.companyId = '',
    DateTime Function()? now,
    this._onShiftEnded,
  }) : _now = now ?? DateTime.now {
    _context = Loadable(_read);
    _context.addListener(_forward);
  }

  final ApiClient _client;
  final AnalyticsPort _analytics;

  /// Where the last answer is kept for a till that opens without a connection. Null: nothing is
  /// kept, and a dropped connection fails the gate as it always did.
  final TillCacheStore? _copyStore;

  /// The company the device is paired to; the kept answer belongs to it.
  final String companyId;

  final DateTime Function() _now;

  /// When the answer the gate stands on was read, while it is the kept one because the server
  /// could not be reached. Null while the gate stands on the server's own answer.
  DateTime? get keptAt => _keptAt;
  DateTime? _keptAt;

  /// The shift the till was selling into is no longer one it may sell into: the server, reached
  /// again or refusing a sale, said so. The gate tells the cashier while it shows them the shift
  /// screen; continuing or opening a shift answers it.
  bool get shiftEndedElsewhere => _shiftEndedElsewhere;
  bool _shiftEndedElsewhere = false;

  /// Asked to park the till's basket before the till gives way to the shift screen. Null: no till
  /// to ask.
  final Future<CartParkOutcome> Function()? _onShiftEnded;

  /// What became of the till's basket when the shift turned out to be gone; null before that, and
  /// once a shift is continued or opened.
  CartParkOutcome? get cartParked => _cartParked;
  CartParkOutcome? _cartParked;

  /// The outlet pairing locked.
  final String outletId;

  /// The cashier at the till, from the session. Null when the session names nobody.
  final String? userId;

  late final Loadable<ShiftContext> _context;
  bool _disposed = false;

  String? _resumedShiftId;
  bool _isOpening = false;
  SubmitProblem? _openProblem;

  LoadState<ShiftContext> get state => _context.state;

  /// The open drawer, once it has been read. Null before that, and when none is open.
  POSShift? get activeShift => switch (state) {
    Ready(:final data) => data.shift,
    _ => null,
  };

  /// The company's POS preferences, once they have been read. Null before that.
  ///
  /// Read from the same answer the gate is decided on, so the till's detail sheet does not have
  /// to ask for the settings a second time.
  POSPreferences? get preferences => switch (state) {
    Ready(:final data) => data.preferences,
    _ => null,
  };

  bool get isOpening => _isOpening;

  /// Why the last attempt did not open a shift. Null when there is nothing to say.
  SubmitProblem? get openProblem => _openProblem;

  /// The cashier changed the opening cash: the server's message about it no longer applies.
  void openingCashEdited() {
    final problem = _openProblem;
    if (problem == null) return;
    final next = problem.withoutField('opening_cash');
    if (identical(next, problem)) return;
    _openProblem = next;
    notifyListeners();
  }

  /// Which screen the cashier gets.
  ///
  /// [ShiftGateState.loading] also stands for a read that failed: the failure is [state]'s to
  /// report, and it must not be taken for "no shift is open", which would offer to open one the
  /// server may already have.
  ShiftGateState get gate => _gateFor(switch (state) {
    Ready(:final data) => data,
    _ => null,
  });

  /// The gate [context] would give; null is "not read yet".
  ShiftGateState _gateFor(ShiftContext? context) {
    return resolveShiftGate(
      isLoading: context == null,
      activeShift: context?.shift,
      // Not yet read means "unknown"; `isLoading` has already answered before this is looked at.
      requireShift: context?.preferences.requireShift ?? true,
      outletId: outletId,
      currentUserId: userId,
      resumedShiftId: _resumedShiftId,
    );
  }

  /// Reads the shift and the settings, or reads them again.
  Future<void> load() => _context.load();

  /// Reads again while the gate stands on the kept answer, so a connection that came back puts
  /// the server's answer in its place. Nothing to do otherwise: the gate is already current.
  Future<void> recheck() async {
    if (_keptAt == null) return;
    await _readWatchingForEnd();
  }

  /// Reads again because the server refused a sale for the shift (closed, or not this cashier's),
  /// whatever the gate stands on.
  Future<void> confirmShift() => _readWatchingForEnd();

  /// A read that may find the shift the till sells into gone. Only these reads look: a plain
  /// [load] follows a shift closed from inside the app, which the cashier chose, and whose basket
  /// the close already dealt with.
  Future<void> _readWatchingForEnd() async {
    _watchingForEnd = true;
    try {
      await _context.load();
    } finally {
      _watchingForEnd = false;
    }
  }

  bool _watchingForEnd = false;

  /// The cashier chose to continue the shift that is open.
  void resume() {
    final shift = activeShift;
    if (shift == null) return;
    _resumedShiftId = shift.id;
    _shiftEndedElsewhere = false;
    _cartParked = null;
    _forward();
  }

  /// Opens a shift with [openingCash] counted in the drawer.
  ///
  /// Asked again while one is being opened, it does nothing: a double tap must not open two. Nothing
  /// is sent while a required answer of [forms] is empty; the form then says which.
  Future<void> open(num openingCash, {ShiftFormsController? forms}) async {
    if (_isOpening) return;
    if (forms != null && !forms.check()) return;
    _isOpening = true;
    _openProblem = null;
    _shiftEndedElsewhere = false;
    _cartParked = null;
    notifyListeners();

    try {
      final shift = await PosApi.shiftsOpen(
        _client,
        OpenShiftDTO(
          outletId: outletId,
          openingCash: openingCash,
          forms: forms?.collect(),
        ),
      );
      // Opening is the "continue" decision, already made. Without recording it the gate would
      // answer the cashier's own form with the "already open" screen, as if it were someone
      // else's drawer.
      // The screen may be gone by now (a sign-out replaces it): nothing is left to tell.
      if (_disposed) return;
      _resumedShiftId = shift.id;
      await _analytics.logEvent(
        'tenant_shift_open',
        parameters: {'opening_cash': openingCash},
      );
      // Read again while still opening, so the form stays on screen until the answer is there
      // rather than flashing back to "open a shift" for a shift that now exists.
      await _context.load();
    } on ApiError catch (failure) {
      final problem = SubmitProblem.answered(
        failure,
        fields: ['opening_cash', ...?forms?.paths],
      );
      _openProblem = problem;
      if (!problem.mayHaveSucceeded && !_disposed) {
        await forms?.refused(failure);
      }
      // Only a 4xx is a refusal. A 5xx may have committed before it failed, and a 2xx that
      // could not be read means the shift exists: either way "no shift is open" is no longer
      // known, so the screen asks the server instead of guessing.
      if (problem.mayHaveSucceeded && !_disposed) await _context.load();
    } on TransportException {
      _openProblem = const SubmitProblem.noAnswer();
    } finally {
      _isOpening = false;
      _forward();
    }
  }

  Future<ShiftContext> _read() async {
    // Two different resources, one request each. Together, so the gate is never decided on one
    // half: `require_shift` defaults to true while unread, and deciding early would flash "open
    // a shift" at a company that has shifts switched off (`pos-page.tsx`).
    //
    // `Future.wait` and not a record's `.wait`: the record form reports a failure as a
    // `ParallelWaitError`, which is neither an `ApiError` nor a `TransportException` and would
    // read as a bug.
    final List<Object?> answers;
    try {
      answers = await Future.wait<Object?>([
        PosApi.shiftsGetActive(_client, query: {'outlet_id': outletId}),
        PosApi.settingsGet(_client),
      ]);
    } on TransportException {
      // Only for no answer at all. A server that answered with an error has said something about
      // this till (a subscription that ended, a role without access), and the copy must not
      // hide it.
      final kept = await _usableKept();
      if (kept == null) {
        _keptAt = null;
        rethrow;
      }
      _keptAt = kept.savedAt;
      return (shift: kept.shift, preferences: kept.preferences);
    }
    final read = (
      shift: answers[0] as POSShift?,
      preferences: answers[1] as POSPreferences,
    );
    await _parkIfEnded(read);
    _keptAt = null;
    await _keep(read);
    return read;
  }

  /// The till was selling and [read] would take it away: the shift was closed somewhere else, or
  /// is now another cashier's. Leaving was not the cashier's choice, so the basket is parked as a
  /// held basket first, while the till is still on screen (the state still holds the old answer).
  Future<void> _parkIfEnded(ShiftContext read) async {
    if (!_watchingForEnd) return;
    if (gate != ShiftGateState.cart) return;
    if (_gateFor(read) == ShiftGateState.cart) return;
    _shiftEndedElsewhere = true;
    _cartParked = await _onShiftEnded?.call();
  }

  /// The kept answer for this cashier, when it may open the till ([canSellFromKeptShift]).
  Future<KeptShiftContext?> _usableKept() async {
    final store = _copyStore;
    final cashierId = userId;
    if (store == null || !_canKeep || cashierId == null) return null;
    final kept = await store.readShiftContext(companyId, outletId, cashierId);
    if (kept == null) return null;
    return canSellFromKeptShift(kept, cashierId: cashierId, now: _now())
        ? kept
        : null;
  }

  /// Keeps [read] for this cashier. The store swallows its own failures: a copy that could not
  /// be kept never stops the gate.
  Future<void> _keep(ShiftContext read) async {
    final store = _copyStore;
    final cashierId = userId;
    if (store == null || !_canKeep || cashierId == null) return;
    await store.writeShiftContext(
      companyId,
      outletId,
      cashierId,
      KeptShiftContext(
        shift: read.shift,
        preferences: read.preferences,
        savedAt: _now(),
      ),
    );
  }

  /// Without a company, an outlet and a cashier the copy would be keyed to nobody, and could open
  /// another person's till.
  bool get _canKeep =>
      companyId.isNotEmpty &&
      outletId.isNotEmpty &&
      (userId?.isNotEmpty ?? false);

  // What [gate] answered the last time it was reported, so a rebuild that leaves the cashier
  // in the same blocked screen (an unrelated `_isOpening` toggle, a second identical read)
  // does not log the event again. `null` before anything has been reported.
  ShiftGateState? _lastReportedGate;

  void _forward() {
    if (_disposed) return;
    _reportGateIfBlocked();
    notifyListeners();
  }

  void _reportGateIfBlocked() {
    final current = gate;
    if (current == _lastReportedGate) return;
    _lastReportedGate = current;
    final reason = switch (current) {
      ShiftGateState.alreadyOpen => 'already_open',
      ShiftGateState.heldByOther => 'held_by_other',
      _ => null,
    };
    if (reason == null) return;
    // Not awaited: `_forward` is a synchronous callback (`notifyListeners`, `_context`'s own
    // listener), and the port's contract is that logging never throws.
    unawaited(
      _analytics.logEvent(
        'tenant_shift_open_blocked',
        parameters: {'reason': reason},
      ),
    );
  }

  @override
  void dispose() {
    _disposed = true;
    _context.removeListener(_forward);
    _context.dispose();
    super.dispose();
  }
}
