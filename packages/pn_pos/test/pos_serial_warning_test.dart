/*
 * Copyright (c) Portalnesia - All Rights Reserved
 * Unauthorized copying of this file, via any medium is strictly prohibited
 * Proprietary and confidential
 * Written by Putu Aditya <aditya@portalnesia.com>
 */

import 'package:pn_pos/src/pos_serial_warning.dart';
import 'package:pn_pos/src/pos_serial_warning_fake.dart';
import 'package:pn_types/src/pos_serial.dart';
import 'package:test/test.dart';

// The numbers the server dropped from a queued sale, kept for the queue screen and the sales
// history. The web keeps them as a `warned` entry of its queue (`pos-offline-queue.ts`
// `markSentWithWarnings`, `serialWarningsBySale`) and names the reason in
// `pos-serial-warnings.tsx` (`reasonKey`); the till keeps them in a store of their own so the
// money queue is not touched.

const warning = POSSerialWarning(
  lineNo: 1,
  productId: 'prd_1',
  number: 'IMEI-2',
  code: 'serial_not_available',
);

SerialWarningEntry entry(String clientRef, {String? saleId}) =>
    SerialWarningEntry(
      companyId: 'comp_1',
      clientRef: clientRef,
      saleId: saleId,
      saleNumber: 'POS/1',
      paidAt: '2026-12-12T00:00:00.000Z',
      itemNames: const ['Samsung A15'],
      warnings: const [warning],
    );

void main() {
  group('serialWarningReason', () {
    test('names why the server dropped a number, from its code', () {
      for (final code in [
        'serial_not_available',
        'serial_not_available_last',
        'serial_insufficient',
        'serial_in_transit',
      ]) {
        expect(serialWarningReason(code), SerialWarningReason.notAvailable);
      }
      expect(
        serialWarningReason('serial_feature_off'),
        SerialWarningReason.featureOff,
      );
      expect(
        serialWarningReason('serial_duplicate_in_document'),
        SerialWarningReason.duplicate,
      );
      expect(
        serialWarningReason('serial_balance_changed'),
        SerialWarningReason.other,
      );
    });
  });

  group('serialWarningItemName', () {
    test(
        'names the goods of a warning by its line, nothing when the line is unknown',
        () {
      final e = entry('r1');
      expect(serialWarningItemName(e, warning), 'Samsung A15');
      expect(
        serialWarningItemName(e, warning.copyWith(lineNo: 2)),
        isNull,
      );
      expect(
        serialWarningItemName(
          e.copyWith(itemNames: const ['']),
          warning,
        ),
        isNull,
      );
    });
  });

  group('serialWarningsBySale', () {
    test('the sales posted with dropped numbers, by sale id', () {
      final bySale = serialWarningsBySale([
        entry('r1', saleId: 'sale_1'),
        entry('r2'),
        entry('r3', saleId: 'sale_3'),
      ]);
      expect(bySale.keys, ['sale_1', 'sale_3']);
      expect(bySale['sale_3']!.clientRef, 'r3');
    });

    test('leaves out a sale that only lost its activity link', () {
      final linkOnly = entry('r1', saleId: 'sale_1').copyWith(
        warnings: const [],
        activityLinkWarning: 'activity_item_closed',
      );
      expect(serialWarningsBySale([linkOnly]), isEmpty);
    });
  });

  group('the fake store', () {
    test('keeps one entry per sale, per company, and forgets it on dismiss',
        () async {
      final store = FakeSerialWarningStore();
      await store.put(entry('r1'));
      await store.put(entry('r1').copyWith(saleNumber: 'POS/2'));
      await store.put(entry('r2').copyWith(companyId: 'comp_2'));
      expect(
        [for (final e in await store.readAll('comp_1')) e.saleNumber],
        ['POS/2'],
      );
      await store.remove('comp_1', 'r1');
      expect(await store.readAll('comp_1'), isEmpty);
      expect(await store.readAll('comp_2'), hasLength(1));
      await store.clearAll();
      expect(await store.readAll('comp_2'), isEmpty);
    });

    test('reads an unreadable store as empty and swallows a failed write',
        () async {
      final store = FakeSerialWarningStore()..failWrite = true;
      await store.put(entry('r1'));
      expect(await store.readAll('comp_1'), isEmpty);
      store
        ..failWrite = false
        ..failRead = true;
      await store.put(entry('r1'));
      expect(await store.readAll('comp_1'), isEmpty);
    });

    test('survives a JSON round trip, as the SQLite store keeps it', () {
      final e = entry('r1', saleId: 'sale_1');
      expect(SerialWarningEntry.fromJson(e.toJson()), e);
      final link = e.copyWith(activityLinkWarning: 'activity_item_closed');
      expect(SerialWarningEntry.fromJson(link.toJson()), link);
    });
  });
}
