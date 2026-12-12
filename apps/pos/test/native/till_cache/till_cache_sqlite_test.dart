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
    expect(await db.query('till_cache'), hasLength(6));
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
}
