/*
 * Copyright (c) Portalnesia - All Rights Reserved
 * Unauthorized copying of this file, via any medium is strictly prohibited
 * Proprietary and confidential
 * Written by Putu Aditya <aditya@portalnesia.com>
 */

import 'package:flutter_test/flutter_test.dart';
import 'package:pn_pos/src/pos_serial_cache.dart';
import 'package:pn_pos/src/pos_serial_warning.dart';
import 'package:pn_types/src/pos_serial.dart';
import 'package:pos/native/db/app_database.dart';
import 'package:pos/native/serial/serial_cache_sqlite.dart';
import 'package:pos/native/serial/serial_warning_sqlite.dart';
import 'package:sqflite_common_ffi/sqflite_ffi.dart';

// The real `SerialCacheStore` and `SerialWarningStore` against SQLite in memory
// (`.claude/rules/testing.md` §2.1): the SQL runs, so a column that does not exist or a value that
// does not survive its encoding fails here and not on a till.

const numbers = [
  POSSerialNumber(
    serialNumberId: 'sn_1',
    productId: 'p1',
    number: '356938035643809',
    kind: SerialTracking.unique,
    quantity: 1,
    note: 'Dus rusak',
  ),
  POSSerialNumber(
    serialNumberId: 'sn_2',
    productId: 'p2',
    number: 'LOT-7',
    kind: SerialTracking.batch,
    quantity: 12.5,
    expiryDate: '2027-03-01',
  ),
];

SerialCache cache({bool? required, String? warehouseId = 'wh_1'}) =>
    SerialCache(
      numbers: numbers,
      syncedAt: '2026-12-12T03:00:00.000Z',
      warehouseId: warehouseId,
      products: const [
        POSSerialProduct(
          productId: 'p1',
          serialTracking: SerialTracking.unique,
        ),
        POSSerialProduct(productId: 'p2', serialTracking: SerialTracking.batch),
      ],
      bundles: const [
        POSSerialBundle(
          productId: 'b1',
          components: [
            POSSerialBundleComponent(
              productId: 'p1',
              name: 'Ponsel',
              serialTracking: SerialTracking.unique,
              quantity: 1,
            ),
          ],
        ),
      ],
      required: required,
    );

Future<Database> memoryDb() async {
  sqfliteFfiInit();
  final db = await openAppDatabase(
    factory: databaseFactoryFfi,
    path: inMemoryDatabasePath,
  );
  addTearDown(db.close);
  return db;
}

SerialWarningEntry entry(
  String ref, {
  String companyId = 'co_1',
  String? saleId = 'sale_1',
}) => SerialWarningEntry(
  companyId: companyId,
  clientRef: ref,
  saleId: saleId,
  saleNumber: 'POS/0001',
  paidAt: '2026-12-12T04:00:00.000Z',
  itemNames: const ['Ponsel', 'Susu'],
  warnings: const [
    POSSerialWarning(
      lineNo: 1,
      productId: 'p1',
      number: '356938035643809',
      code: 'serial_not_available',
    ),
  ],
);

void main() {
  group('the serial cache', () {
    for (final required in [null, true, false]) {
      test('a list comes back as it went in, required $required', () async {
        final db = await memoryDb();
        final store = SqliteSerialCacheStore(() async => db);
        await store.write('co_1', 'out_1', cache(required: required));

        final back = await store.read('co_1', 'out_1');

        expect(back, cache(required: required));
        expect(back?.required, required);
      });
    }

    test('a warehouse that is not known stays null', () async {
      final db = await memoryDb();
      final store = SqliteSerialCacheStore(() async => db);
      await store.write('co_1', 'out_1', cache(warehouseId: null));

      expect((await store.read('co_1', 'out_1'))?.warehouseId, isNull);
    });

    test('products and bundles never answered stay null, an empty answer '
        'stays empty', () async {
      final db = await memoryDb();
      final store = SqliteSerialCacheStore(() async => db);
      await store.write(
        'co_1',
        'out_1',
        const SerialCache(numbers: [], syncedAt: 't'),
      );
      await store.write(
        'co_1',
        'out_2',
        const SerialCache(
          numbers: [],
          syncedAt: 't',
          products: [],
          bundles: [],
        ),
      );

      final never = await store.read('co_1', 'out_1');
      final empty = await store.read('co_1', 'out_2');
      expect(never?.products, isNull);
      expect(never?.bundles, isNull);
      expect(empty?.products, isEmpty);
      expect(empty?.bundles, isEmpty);
    });

    test(
      'one row per company and outlet, and writing again replaces it',
      () async {
        final db = await memoryDb();
        final store = SqliteSerialCacheStore(() async => db);
        await store.write('co_1', 'out_1', cache());
        await store.write('co_1', 'out_2', cache(warehouseId: 'wh_2'));
        await store.write('co_1', 'out_1', cache(required: true));

        expect(await db.query('serial_cache'), hasLength(2));
        expect((await store.read('co_1', 'out_1'))?.required, true);
        expect((await store.read('co_1', 'out_2'))?.warehouseId, 'wh_2');
        expect(await store.read('co_2', 'out_1'), isNull);
      },
    );

    test('a null list removes the row', () async {
      final db = await memoryDb();
      final store = SqliteSerialCacheStore(() async => db);
      await store.write('co_1', 'out_1', cache());

      await store.write('co_1', 'out_1', null);

      expect(await db.query('serial_cache'), isEmpty);
      expect(await store.read('co_1', 'out_1'), isNull);
    });

    test('clearAll removes every company and outlet', () async {
      final db = await memoryDb();
      final store = SqliteSerialCacheStore(() async => db);
      await store.write('co_1', 'out_1', cache());
      await store.write('co_2', 'out_9', cache());

      await store.clearAll();

      expect(await db.query('serial_cache'), isEmpty);
    });

    test('a database that cannot be opened reads as no list and swallows '
        'writes', () async {
      final store = SqliteSerialCacheStore(
        () async => throw StateError('locked'),
      );

      await store.write('co_1', 'out_1', cache());
      await store.clearAll();

      expect(await store.read('co_1', 'out_1'), isNull);
    });

    test('a row that is not JSON reads as no list', () async {
      final db = await memoryDb();
      await db.insert('serial_cache', {
        'company_id': 'co_1',
        'outlet_id': 'out_1',
        'synced_at': 't',
        'numbers': '{broken',
      });
      final store = SqliteSerialCacheStore(() async => db);

      expect(await store.read('co_1', 'out_1'), isNull);
    });
  });

  group('the serial warnings', () {
    test('an entry comes back as it went in', () async {
      final db = await memoryDb();
      final store = SqliteSerialWarningStore(() async => db);
      await store.put(entry('ref_1'));

      expect(await store.readAll('co_1'), [entry('ref_1')]);
    });

    test(
      'keeps why a sale lost its activity link, with or without numbers',
      () async {
        final db = await memoryDb();
        final store = SqliteSerialWarningStore(() async => db);
        final linkOnly = entry('r1').copyWith(
          warnings: const [],
          activityLinkWarning: 'activity_item_closed',
        );
        final both = entry('r2')
            .copyWith(activityLinkWarning: 'activity_item_closed');

        await store.put(linkOnly);
        await store.put(both);

        expect(await store.readAll('co_1'), [linkOnly, both]);
      },
    );

    test('an entry without a sale id comes back without one', () async {
      final db = await memoryDb();
      final store = SqliteSerialWarningStore(() async => db);
      await store.put(entry('ref_1', saleId: null));

      expect((await store.readAll('co_1')).single.saleId, isNull);
    });

    test('they are read per company, in the order they were kept', () async {
      final db = await memoryDb();
      final store = SqliteSerialWarningStore(() async => db);
      await store.put(entry('ref_b'));
      await store.put(entry('ref_a'));
      await store.put(entry('ref_x', companyId: 'co_2'));

      expect(
        [for (final e in await store.readAll('co_1')) e.clientRef],
        ['ref_b', 'ref_a'],
      );
    });

    test('the same company and client_ref replaces the entry', () async {
      final db = await memoryDb();
      final store = SqliteSerialWarningStore(() async => db);
      await store.put(entry('ref_1', saleId: 'old'));
      await store.put(entry('ref_1', saleId: 'new'));

      final all = await store.readAll('co_1');
      expect(all, hasLength(1));
      expect(all.single.saleId, 'new');
    });

    test('remove drops one entry and ignores an unknown ref', () async {
      final db = await memoryDb();
      final store = SqliteSerialWarningStore(() async => db);
      await store.put(entry('ref_1'));
      await store.put(entry('ref_2'));

      await store.remove('co_1', 'ref_1');
      await store.remove('co_1', 'nope');

      expect(
        [for (final e in await store.readAll('co_1')) e.clientRef],
        ['ref_2'],
      );
    });

    test('clearAll removes every company', () async {
      final db = await memoryDb();
      final store = SqliteSerialWarningStore(() async => db);
      await store.put(entry('ref_1'));
      await store.put(entry('ref_1', companyId: 'co_2'));

      await store.clearAll();

      expect(await db.query('pos_serial_warnings'), isEmpty);
    });

    test('an unreadable database reads as empty and swallows writes', () async {
      final store = SqliteSerialWarningStore(
        () async => throw StateError('locked'),
      );

      await store.put(entry('ref_1'));
      await store.remove('co_1', 'ref_1');
      await store.clearAll();

      expect(await store.readAll('co_1'), isEmpty);
    });

    test(
      'a row that cannot be read is left out, the rest is returned',
      () async {
        final db = await memoryDb();
        final store = SqliteSerialWarningStore(() async => db);
        await store.put(entry('ref_1'));
        await db.insert('pos_serial_warnings', {
          'company_id': 'co_1',
          'client_ref': 'bad',
          'paid_at': 't',
          'item_names': '{broken',
          'warnings': '[]',
        });

        expect(
          [for (final e in await store.readAll('co_1')) e.clientRef],
          ['ref_1'],
        );
      },
    );
  });
}
