/*
 * Copyright (c) Portalnesia - All Rights Reserved
 * Unauthorized copying of this file, via any medium is strictly prohibited
 * Proprietary and confidential
 * Written by Putu Aditya <aditya@portalnesia.com>
 */

import 'dart:async';

import 'package:flutter/foundation.dart';
import 'package:pn_types/src/booking.dart';
import 'package:pos/booking/booking_inbox_controller.dart';

BookingInboxRow bookingRow(
  String id, {
  String type = 'Potong rambut',
  String name = 'Sari',
  BookingStatus status = BookingStatus.requested,
  bool autoConfirmed = false,
  bool overdue = false,
  bool canAnswer = true,
  String? note,
  String? staffName,
  bool staffChosen = false,
  String? end = '10:30',
  String? outletName,
}) => BookingInboxRow(
  id: id,
  typeId: 'type_1',
  typeName: type,
  branchId: 'br_1',
  branchName: 'Pusat',
  outletId: outletName == null ? null : 'out_1',
  outletName: outletName,
  status: status,
  autoConfirmed: autoConfirmed,
  name: name,
  phone: '081234567890',
  note: note,
  staffName: staffName,
  staffChosen: staffChosen,
  date: '2026-12-28',
  start: '10:00',
  end: end,
  timezone: 'Asia/Jakarta',
  overdue: overdue,
  canAnswer: canAnswer,
);

/// A [BookingInboxController] a test fills by hand, with the answers given recorded.
class FakeBookingInbox extends ChangeNotifier
    implements BookingInboxController {
  FakeBookingInbox({
    this.enabled = true,
    List<BookingInboxRow> items = const [],
  }) : items = [...items];

  @override
  bool enabled;

  @override
  List<BookingInboxRow> items;

  int? _waiting;

  @override
  int get waitingCount => _waiting ?? items.where((r) => r.isWaiting).length;
  set waitingCount(int value) => _waiting = value;

  @override
  Set<String> fresh = {};

  int refreshes = 0;
  final confirmed = <String>[];
  final rejected = <({String id, String reason})>[];

  /// What the next answer fails with.
  Object? failNext;

  /// Holds the next answer until it is completed.
  Completer<void>? gate;

  /// [rows] came in: they are listed, and not announced yet.
  void arrive(List<BookingInboxRow> rows) {
    items = [...rows, ...items];
    fresh = {...fresh, for (final row in rows) row.id};
    notifyListeners();
  }

  void changed() => notifyListeners();

  @override
  void clearFresh() => fresh = {};

  @override
  Future<void> refresh() async => refreshes++;

  @override
  Future<void> confirm(String id) async {
    confirmed.add(id);
    await _answer(id);
  }

  @override
  Future<void> reject(String id, String reason) async {
    rejected.add((id: id, reason: reason));
    await _answer(id);
  }

  Future<void> _answer(String id) async {
    await gate?.future;
    final failure = failNext;
    failNext = null;
    if (failure != null) throw failure;
    items = [
      for (final row in items)
        if (row.id != id) row,
    ];
    notifyListeners();
  }

  @override
  dynamic noSuchMethod(Invocation invocation) => super.noSuchMethod(invocation);
}
