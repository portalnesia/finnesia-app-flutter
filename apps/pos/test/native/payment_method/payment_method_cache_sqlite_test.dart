/*
 * Copyright (c) Portalnesia - All Rights Reserved
 * Unauthorized copying of this file, via any medium is strictly prohibited
 * Proprietary and confidential
 * Written by Putu Aditya <aditya@portalnesia.com>
 */

import 'package:flutter_test/flutter_test.dart';
import 'package:pn_pos/src/pos_tender.dart';
import 'package:pos/native/db/app_database.dart';
import 'package:pos/native/payment_method/payment_method_cache_sqlite.dart';
import 'package:sqflite_common_ffi/sqflite_ffi.dart';

// The real `PaymentMethodCacheStore` against SQLite in memory (`.claude/rules/testing.md` §2.1).

const cash = TenderMethodOption(code: 'CASH', name: 'Tunai');
const wallet = TenderMethodOption(code: '01JPM', name: 'Dompet Toko');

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
  test('a list comes back as it went in, in order, per company', () async {
    final db = await memoryDb();
    final store = SqlitePaymentMethodCacheStore(() async => db);

    await store.write('co_1', const [wallet, cash]);

    expect(await store.read('co_1'), const [wallet, cash]);
    expect(await store.read('co_2'), isNull);
  });

  test(
    'writing again replaces the company list, one row per company',
    () async {
      final db = await memoryDb();
      final store = SqlitePaymentMethodCacheStore(() async => db);

      await store.write('co_1', const [cash]);
      await store.write('co_1', const [cash, wallet]);
      await store.write('co_2', const [wallet]);

      expect(await store.read('co_1'), const [cash, wallet]);
      expect(await store.read('co_2'), const [wallet]);
      expect(await db.query('payment_method_cache'), hasLength(2));
    },
  );

  // Every method hidden from the till is the owner's choice and must stay that way offline;
  // only a device that never stored a list falls back to the built-in five.
  test('an empty list is kept as empty, not as nothing stored', () async {
    final db = await memoryDb();
    final store = SqlitePaymentMethodCacheStore(() async => db);

    await store.write('co_1', const []);

    expect(await store.read('co_1'), isEmpty);
  });

  test('clearAll removes every company', () async {
    final db = await memoryDb();
    final store = SqlitePaymentMethodCacheStore(() async => db);
    await store.write('co_1', const [cash]);
    await store.write('co_2', const [wallet]);

    await store.clearAll();

    expect(await db.query('payment_method_cache'), isEmpty);
  });

  test('a database that cannot be opened reads as nothing stored and swallows writes', () async {
    final store = SqlitePaymentMethodCacheStore(
      () async => throw StateError('locked'),
    );

    await store.write('co_1', const [cash]);
    await store.clearAll();

    expect(await store.read('co_1'), isNull);
  });

  test('a row that is not a list of methods reads as nothing stored', () async {
    final db = await memoryDb();
    final store = SqlitePaymentMethodCacheStore(() async => db);
    for (final broken in ['{broken', '{"code":"CASH"}', '[{"code":1}]']) {
      await db.insert('payment_method_cache', {
        'company_id': 'co_1',
        'methods': broken,
      }, conflictAlgorithm: ConflictAlgorithm.replace);

      expect(await store.read('co_1'), isNull, reason: broken);
    }
  });
}
