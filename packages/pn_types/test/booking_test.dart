/*
 * Copyright (c) Portalnesia - All Rights Reserved
 * Unauthorized copying of this file, via any medium is strictly prohibited
 * Proprietary and confidential
 * Written by Putu Aditya <aditya@portalnesia.com>
 */

import 'package:pn_types/src/booking.dart';
import 'package:test/test.dart';

Map<String, dynamic> _row([Map<String, dynamic> change = const {}]) => {
  'id': 'i1',
  'type_id': 't1',
  'type_name': 'Potong rambut',
  'branch_id': 'b1',
  'branch_name': 'Denpasar',
  'status': 'requested',
  'auto_confirmed': false,
  'name': 'Sari',
  'phone': '0812',
  'note': null,
  'staff_name': 'Made',
  'staff_chosen': true,
  'date': '2026-12-27',
  'start': '10:00',
  'end': '10:30',
  'timezone': 'Asia/Makassar',
  'created_at': '2026-12-26T01:00:00Z',
  'overdue': false,
  'can_answer': true,
  ...change,
};

void main() {
  group('BookingInbox', () {
    test('reads the rows, the count and the switch', () {
      final inbox = BookingInbox.fromJson({
        'enabled': true,
        'items': [_row()],
        'waiting_count': 120,
      });

      expect(inbox.enabled, isTrue);
      expect(inbox.waitingCount, 120);
      final row = inbox.items.single;
      expect(row.typeId, 't1');
      expect(row.isWaiting, isTrue);
      expect(row.canAnswer, isTrue);
      expect(row.staffChosen, isTrue);
      expect(row.start, '10:00');
      expect(row.timezone, 'Asia/Makassar');
    });

    test('reads the list a Go nil slice sends as null as empty', () {
      final inbox = BookingInbox.fromJson({
        'enabled': false,
        'items': null,
        'waiting_count': 0,
      });

      expect(inbox.items, isEmpty);
      expect(inbox.enabled, isFalse);
    });

    test('a confirmed row does not wait, and optional texts may be null', () {
      final row = BookingInboxRow.fromJson(
        _row({
          'status': 'planned',
          'auto_confirmed': true,
          'staff_name': null,
          'end': null,
        }),
      );

      expect(row.isWaiting, isFalse);
      expect(row.autoConfirmed, isTrue);
      expect(row.staffName, isNull);
      expect(row.end, isNull);
    });

    test('reads the outlet, absent or null when it serves every outlet', () {
      final one = BookingInboxRow.fromJson(
        _row({'outlet_id': 'o1', 'outlet_name': 'Teuku Umar'}),
      );
      expect(one.outletId, 'o1');
      expect(one.outletName, 'Teuku Umar');

      for (final row in [
        _row(),
        _row({'outlet_id': null, 'outlet_name': null}),
      ]) {
        final every = BookingInboxRow.fromJson(row);
        expect(every.outletId, isNull);
        expect(every.outletName, isNull);
      }
    });

    test('a status this build does not know is not waiting', () {
      final row = BookingInboxRow.fromJson(_row({'status': 'paused'}));

      expect(row.status, isNull);
      expect(row.isWaiting, isFalse);
    });
  });
}
