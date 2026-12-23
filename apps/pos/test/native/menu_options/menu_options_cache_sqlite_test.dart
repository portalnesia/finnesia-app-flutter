/*
 * Copyright (c) Portalnesia - All Rights Reserved
 * Unauthorized copying of this file, via any medium is strictly prohibited
 * Proprietary and confidential
 * Written by Putu Aditya <aditya@portalnesia.com>
 */

import 'dart:io';

import 'package:flutter_test/flutter_test.dart';
import 'package:pos/native/db/app_database.dart';
import 'package:pos/native/menu_options/menu_options_cache_sqlite.dart';
import 'package:sqflite_common_ffi/sqflite_ffi.dart';

import '../../support/menu_options.dart';

// The real `MenuOptionsCacheStore` against SQLite (`.claude/rules/testing.md` §2.1).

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
  test(
    'the groups come back as they went in, per company and outlet',
    () async {
      final db = await memoryDb();
      final store = SqliteMenuOptionsCacheStore(() async => db);

      await store.write('co_1', 'out_1', menuOptions);

      expect(await store.read('co_1', 'out_1'), menuOptions);
      expect(await store.read('co_1', 'out_2'), isNull);
      expect(await store.read('co_2', 'out_1'), isNull);
    },
  );

  test('writing again replaces the copy', () async {
    final db = await memoryDb();
    final store = SqliteMenuOptionsCacheStore(() async => db);
    await store.write('co_1', 'out_1', menuOptions);

    final fewer = menuOptions.copyWith(groups: const [drinks]);
    await store.write('co_1', 'out_1', fewer);

    expect(await store.read('co_1', 'out_1'), fewer);
    expect(await db.query('menu_options_cache'), hasLength(1));
  });

  test('clearAll removes every row', () async {
    final db = await memoryDb();
    final store = SqliteMenuOptionsCacheStore(() async => db);
    await store.write('co_1', 'out_1', menuOptions);
    await store.write('co_2', 'out_9', menuOptions);

    await store.clearAll();

    expect(await db.query('menu_options_cache'), isEmpty);
  });

  test('a database that cannot be opened reads as nothing, and swallows '
      'writes', () async {
    final store = SqliteMenuOptionsCacheStore(
      () async => throw const FileSystemException('locked'),
    );

    await store.write('co_1', 'out_1', menuOptions);
    await store.clearAll();

    expect(await store.read('co_1', 'out_1'), isNull);
  });

  test('a row that cannot be read is nothing', () async {
    final db = await memoryDb();
    await db.insert('menu_options_cache', {
      'company_id': 'co_1',
      'outlet_id': 'out_1',
      'options': '{broken',
    });

    final store = SqliteMenuOptionsCacheStore(() async => db);

    expect(await store.read('co_1', 'out_1'), isNull);
  });
}
