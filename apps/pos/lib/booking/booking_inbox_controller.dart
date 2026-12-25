/*
 * Copyright (c) Portalnesia - All Rights Reserved
 * Unauthorized copying of this file, via any medium is strictly prohibited
 * Proprietary and confidential
 * Written by Putu Aditya <aditya@portalnesia.com>
 */

import 'dart:async';

import 'package:flutter/foundation.dart';
import 'package:pn_types/src/api/api_error.dart';
import 'package:pn_types/src/api/client.dart';
import 'package:pn_types/src/api/endpoints/activity.dart';
import 'package:pn_types/src/api/endpoints/pos.dart';
import 'package:pn_types/src/api/transport.dart';
import 'package:pn_types/src/booking.dart';

/// The online bookings of the outlet's branch: what the till's panel lists, how many wait for an
/// answer, and which of them the device has not announced yet.
///
/// One for the whole app (`AppServices.bookingInbox`), so a booking is noticed on every screen
/// behind the login. It is read on its own as bookings change (`RealtimeFeed`); a screen only
/// listens.
class BookingInboxController extends ChangeNotifier {
  BookingInboxController({required this.api, required this.outletId});

  final ApiClient api;

  /// The outlet a cashier is signed in at right now; empty reads nothing.
  final String Function() outletId;

  BookingInbox _inbox = const BookingInbox();
  final _fresh = <String>{};

  /// The type of every booking seen since the app came up. Its keys are what makes a booking fresh
  /// once only, and they outlive a sign-out: the next cashier hears new bookings, not the old ones.
  final _typeIds = <String, String>{};

  Future<void>? _running;
  bool _again = false;

  /// Moves when what is shown changed by other means than a read, so a read that was already out
  /// knows its answer is older.
  int _revision = 0;
  bool _disposed = false;

  /// Whether the panel is offered at all.
  bool get enabled => _inbox.enabled;

  /// Waiting ones first, at most 100.
  List<BookingInboxRow> get items => _inbox.items;

  /// Right even when more are waiting than [items] holds.
  int get waitingCount => _inbox.waitingCount;

  /// The ids that came in since [clearFresh], overdue ones left out. The sound plays once for
  /// all of them.
  Set<String> get fresh => Set.unmodifiable(_fresh);

  /// Forgets [fresh] once it was announced. Notifies nobody.
  void clearFresh() => _fresh.clear();

  /// Reads the list again. Never throws for a read without an answer: what was shown stays.
  ///
  /// Asked for during a read, it makes one more read after it, however often it was asked: that
  /// read may have started before the change.
  Future<void> refresh() {
    if (_running case final running?) {
      _again = true;
      return running;
    }
    return _running = _readUntilCurrent();
  }

  Future<void> _readUntilCurrent() async {
    try {
      do {
        _again = false;
        await _read();
      } while (_again && !_disposed);
    } finally {
      _running = null;
    }
  }

  Future<void> _read() async {
    final outlet = outletId();
    if (_disposed || outlet.isEmpty) return;
    final revision = _revision;
    BookingInbox next;
    try {
      next = await PosApi.bookingInbox(api, query: {'outlet_id': outlet});
    } on TransportException {
      return;
    } on ApiError catch (error) {
      // An answer, unlike the other failures: this server has no bookings to list, or not for
      // this cashier.
      if (error.status != 403 && !ApiError.isEndpointMissing(error)) return;
      next = const BookingInbox();
    }
    if (_disposed || revision != _revision) return;
    for (final item in next.items) {
      final isNew = !_typeIds.containsKey(item.id);
      _typeIds[item.id] = item.typeId;
      if (isNew && !item.overdue) _fresh.add(item.id);
    }
    _inbox = next;
    notifyListeners();
  }

  /// Confirms a waiting booking, then reads the list again. Throws [ApiError] or
  /// [TransportException] when the booking was not answered.
  Future<void> confirm(String id) =>
      _answer(id, (item) => ActivityApi.confirm(api, item, null));

  /// Refuses a waiting booking for [reason], which the server requires. Throws like [confirm].
  Future<void> reject(String id, String reason) =>
      _answer(id, (item) => ActivityApi.reject(api, item, reason));

  Future<void> _answer(
    String id,
    Future<void> Function(ActivityItemRef item) send,
  ) async {
    final typeId = _typeIds[id];
    if (typeId == null) {
      throw ArgumentError('only a booking of the list can be answered');
    }
    try {
      await send((typeId: typeId, id: id));
      _takeOff(id);
    } finally {
      // After a refusal too: somebody else may have answered it, and the list is what shows it.
      unawaited(refresh());
    }
  }

  void _takeOff(String id) {
    if (_disposed) return;
    _revision++;
    final row = _inbox.items.where((item) => item.id == id).firstOrNull;
    if (row == null) return;
    _inbox = _inbox.copyWith(
      items: [
        for (final item in _inbox.items)
          if (item.id != id) item,
      ],
      waitingCount: _inbox.waitingCount - (row.isWaiting ? 1 : 0),
    );
    notifyListeners();
  }

  /// Nobody is signed in: the visitors' names go off the screen with the cashier.
  void clear() {
    if (_disposed) return;
    _revision++;
    _fresh.clear();
    _inbox = const BookingInbox();
    notifyListeners();
  }

  @override
  void dispose() {
    _disposed = true;
    super.dispose();
  }
}
