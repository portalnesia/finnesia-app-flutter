/*
 * Copyright (c) Portalnesia - All Rights Reserved
 * Unauthorized copying of this file, via any medium is strictly prohibited
 * Proprietary and confidential
 * Written by Putu Aditya <aditya@portalnesia.com>
 */

import 'package:flutter_test/flutter_test.dart';
import 'package:pn_pos/src/pos_till_cache.dart';
import 'package:pn_types/src/category.dart';
import 'package:pn_types/src/file_ref.dart';
import 'package:pn_types/src/master_data.dart';
import 'package:pn_types/src/pos.dart';
import 'package:pn_types/src/pos_shift.dart';
import 'package:pn_types/src/product.dart';
import 'package:pos/native/db/app_database.dart';
import 'package:pos/native/till_cache/till_cache_sqlite.dart';
import 'package:sqflite_common_ffi/sqflite_ffi.dart';

// The real `TillCacheStore` against SQLite in memory (`.claude/rules/testing.md` §2.1).

final at = DateTime.utc(2026, 12, 13, 7, 30);

const kopi = Product(
  id: 'a',
  name: 'Kopi',
  sku: 'K-1',
  unitId: 'u',
  sellPrice: 15000,
  type: ProductType.inventory,
  categoryId: 'cat_1',
  category: Category(id: 'cat_1', name: 'Minuman'),
  image: FileRef(id: 'f1', status: 'attached', url: '/static/p/kopi.png'),
  isActive: true,
);

const budi = Contact(
  id: 'c1',
  name: 'Budi',
  type: ContactType.customer,
  priceCategoryId: 'pc_1',
);

const sari = Contact(id: 's_1', name: 'Sari', type: ContactType.sales);

TillCache everything(DateTime savedAt) => TillCache(
  categories: TillCachePart(
    value: const [Category(id: 'cat_1', name: 'Minuman')],
    savedAt: savedAt,
  ),
  products: TillCachePart(value: const [kopi], savedAt: savedAt),
  stock: TillCachePart(value: const {'a': 5, 'b': 1.5}, savedAt: savedAt),
  customers: TillCachePart(value: const [budi], savedAt: savedAt),
  defaultCustomer: TillCachePart(value: budi, savedAt: savedAt),
  preferences: TillCachePart(
    value: const POSPreferences(
      requireShift: true,
      showTableNumber: true,
      defaultCustomerId: 'c1',
    ),
    savedAt: savedAt,
  ),
  salesCommission: TillCachePart(value: true, savedAt: savedAt),
  salesPeople: TillCachePart(value: const [sari], savedAt: savedAt),
  activitySchedule: TillCachePart(value: true, savedAt: savedAt),
  receiptLogo: TillCachePart(value: logo, savedAt: savedAt),
);

const logo = POSReceiptLogo(
  version: 'v1',
  columns: 32,
  width: 256,
  height: 128,
  escpos: 'G2EB',
  png: 'iVBO',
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

void main() {
  test('every part comes back as it went in, with when it was read', () async {
    final db = await memoryDb();
    final store = SqliteTillCacheStore(() async => db);

    await store.write('co_1', 'out_1', everything(at));

    expect(await store.read('co_1', 'out_1'), everything(at));
  });

  test('a copy belongs to one company and one outlet', () async {
    final db = await memoryDb();
    final store = SqliteTillCacheStore(() async => db);

    await store.write('co_1', 'out_1', everything(at));

    expect(await store.read('co_1', 'out_2'), const TillCache());
    expect(await store.read('co_2', 'out_1'), const TillCache());
  });

  test('a part written again replaces only that part', () async {
    final db = await memoryDb();
    final store = SqliteTillCacheStore(() async => db);
    final later = at.add(const Duration(minutes: 40));
    await store.write('co_1', 'out_1', everything(at));

    await store.write(
      'co_1',
      'out_1',
      TillCache(
        stock: TillCachePart(value: const {'a': 2}, savedAt: later),
      ),
    );

    final read = await store.read('co_1', 'out_1');
    expect(
      read.stock,
      TillCachePart<Map<String, num>>(value: const {'a': 2}, savedAt: later),
    );
    expect(read.products, everything(at).products);
    // One row per part, not one per write.
    expect(await db.query('till_cache'), hasLength(10));
  });

  test('clearAll removes every company', () async {
    final db = await memoryDb();
    final store = SqliteTillCacheStore(() async => db);
    await store.write('co_1', 'out_1', everything(at));
    await store.write('co_2', 'out_9', everything(at));

    await store.clearAll();

    expect(await db.query('till_cache'), isEmpty);
  });

  test('a database that cannot be opened reads as nothing kept and swallows '
      'writes', () async {
    final store = SqliteTillCacheStore(() async => throw StateError('locked'));

    await store.write('co_1', 'out_1', everything(at));
    await store.clearAll();

    expect(await store.read('co_1', 'out_1'), const TillCache());
  });

  // A row an older or broken build wrote is dropped alone: the other parts still show.
  test('a part that cannot be read is left out, the rest still read', () async {
    final db = await memoryDb();
    final store = SqliteTillCacheStore(() async => db);
    await store.write('co_1', 'out_1', everything(at));
    await db.update(
      'till_cache',
      {'payload': '{broken'},
      where: 'part = ?',
      whereArgs: ['products'],
    );
    await db.update(
      'till_cache',
      {'saved_at': 'not a date'},
      where: 'part = ?',
      whereArgs: ['stock'],
    );
    await db.insert('till_cache', {
      'company_id': 'co_1',
      'outlet_id': 'out_1',
      'part': 'something_newer',
      'saved_at': at.toIso8601String(),
      'payload': '[]',
    });

    final read = await store.read('co_1', 'out_1');

    expect(read.products, isNull);
    expect(read.stock, isNull);
    expect(read.categories, everything(at).categories);
  });

  // Komisi Sales parts read like every other part; a broken one is left out alone, and an
  // off status comes back off rather than as nothing kept.
  test('a broken sales part reads as not kept, the rest still read', () async {
    final db = await memoryDb();
    final store = SqliteTillCacheStore(() async => db);
    await store.write('co_1', 'out_1', everything(at));
    await db.update(
      'till_cache',
      {'payload': '{broken'},
      where: 'part = ?',
      whereArgs: ['sales_commission'],
    );
    await db.update(
      'till_cache',
      {'payload': '{"not":"a list"}'},
      where: 'part = ?',
      whereArgs: ['sales_people'],
    );

    final read = await store.read('co_1', 'out_1');

    expect(read.salesCommission, isNull);
    expect(read.salesPeople, isNull);
    expect(read.products, everything(at).products);
  });

  test('an off sales commission comes back off, not as nothing kept', () async {
    final db = await memoryDb();
    final store = SqliteTillCacheStore(() async => db);

    await store.write(
      'co_1',
      'out_1',
      TillCache(salesCommission: TillCachePart(value: false, savedAt: at)),
    );

    expect(
      (await store.read('co_1', 'out_1')).salesCommission,
      TillCachePart<bool>(value: false, savedAt: at),
    );
  });

  // "No logo" is the server's answer, kept as such: it must replace a logo kept before, and must
  // not read back as "never read" (which would ask the server again at every print).
  test('a kept "no logo" comes back as no logo, not as nothing kept', () async {
    final db = await memoryDb();
    final store = SqliteTillCacheStore(() async => db);
    await store.write('co_1', 'out_1', everything(at));

    await store.write(
      'co_1',
      'out_1',
      TillCache(receiptLogo: TillCachePart(value: null, savedAt: at)),
    );

    expect(
      (await store.read('co_1', 'out_1')).receiptLogo,
      TillCachePart<POSReceiptLogo?>(value: null, savedAt: at),
    );
  });

  test('a broken logo part reads as not kept, the rest still read', () async {
    final db = await memoryDb();
    final store = SqliteTillCacheStore(() async => db);
    await store.write('co_1', 'out_1', everything(at));
    await db.update(
      'till_cache',
      {'payload': '{"columns":"wide"}'},
      where: 'part = ?',
      whereArgs: ['receipt_logo'],
    );

    final read = await store.read('co_1', 'out_1');

    expect(read.receiptLogo, isNull);
    expect(read.products, everything(at).products);
  });

  // One statement for the read, whatever the number of parts (`optimization.md`).
  test('reading the whole copy opens the database once', () async {
    final db = await memoryDb();
    var queries = 0;
    final store = SqliteTillCacheStore(() async {
      queries++;
      return db;
    });
    await store.write('co_1', 'out_1', everything(at));
    queries = 0;

    await store.read('co_1', 'out_1');

    expect(queries, 1);
  });

  // The shift gate's last answer, kept per company, outlet and cashier (version 6).
  group('the shift context', () {
    const shift = POSShift(
      id: 's_1',
      number: 'SH-1',
      cashierId: 'u_1',
      outletId: 'out_1',
      openedAt: '2026-12-13T01:00:00Z',
      openingCash: 100000,
      totalSales: 0,
      totalTransactions: 0,
      status: ShiftStatus.open,
      warehouseId: 'wh_1',
    );
    final withShift = KeptShiftContext(
      shift: shift,
      preferences: const POSPreferences(
        requireShift: true,
        defaultCustomerId: 'c1',
      ),
      savedAt: at,
    );
    final withoutShift = KeptShiftContext(
      preferences: const POSPreferences(requireShift: false),
      savedAt: at,
    );

    test('comes back as it went in, with or without a shift', () async {
      final db = await memoryDb();
      final store = SqliteTillCacheStore(() async => db);

      await store.writeShiftContext('co_1', 'out_1', 'u_1', withShift);
      await store.writeShiftContext('co_1', 'out_1', 'u_2', withoutShift);

      expect(await store.readShiftContext('co_1', 'out_1', 'u_1'), withShift);
      expect(
        await store.readShiftContext('co_1', 'out_1', 'u_2'),
        withoutShift,
      );
    });

    test('belongs to one company, outlet and cashier', () async {
      final db = await memoryDb();
      final store = SqliteTillCacheStore(() async => db);
      await store.writeShiftContext('co_1', 'out_1', 'u_1', withShift);

      expect(await store.readShiftContext('co_2', 'out_1', 'u_1'), isNull);
      expect(await store.readShiftContext('co_1', 'out_2', 'u_1'), isNull);
      expect(await store.readShiftContext('co_1', 'out_1', 'u_2'), isNull);
    });

    test('written again, replaces the one before', () async {
      final db = await memoryDb();
      final store = SqliteTillCacheStore(() async => db);
      await store.writeShiftContext('co_1', 'out_1', 'u_1', withShift);
      final later = withoutShift.copyWith(
        savedAt: at.add(const Duration(hours: 1)),
      );

      await store.writeShiftContext('co_1', 'out_1', 'u_1', later);

      expect(await store.readShiftContext('co_1', 'out_1', 'u_1'), later);
      expect(await db.query('shift_gate_cache'), hasLength(1));
    });

    test('clearAll removes it with the copy', () async {
      final db = await memoryDb();
      final store = SqliteTillCacheStore(() async => db);
      await store.write('co_1', 'out_1', everything(at));
      await store.writeShiftContext('co_1', 'out_1', 'u_1', withShift);
      await store.writeShiftContext('co_2', 'out_9', 'u_7', withoutShift);

      await store.clearAll();

      expect(await db.query('shift_gate_cache'), isEmpty);
      expect(await db.query('till_cache'), isEmpty);
    });

    test('a database that cannot be opened reads as nothing kept and swallows '
        'the write', () async {
      final store = SqliteTillCacheStore(
        () async => throw StateError('locked'),
      );

      await store.writeShiftContext('co_1', 'out_1', 'u_1', withShift);

      expect(await store.readShiftContext('co_1', 'out_1', 'u_1'), isNull);
    });

    test('a row that cannot be read reads as nothing kept', () async {
      final db = await memoryDb();
      final store = SqliteTillCacheStore(() async => db);
      await store.writeShiftContext('co_1', 'out_1', 'u_1', withShift);
      await db.update('shift_gate_cache', {'preferences': '{broken'});

      expect(await store.readShiftContext('co_1', 'out_1', 'u_1'), isNull);

      await db.update('shift_gate_cache', {
        'preferences': '{"require_shift":true}',
        'saved_at': 'not a date',
      });

      expect(await store.readShiftContext('co_1', 'out_1', 'u_1'), isNull);
    });
  });
}
