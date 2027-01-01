/*
 * Copyright (c) Portalnesia - All Rights Reserved
 * Unauthorized copying of this file, via any medium is strictly prohibited
 * Proprietary and confidential
 * Written by Putu Aditya <aditya@portalnesia.com>
 */

import 'dart:io';

import 'package:flutter_test/flutter_test.dart';
import 'package:pn_pos/src/pos_cart.dart';
import 'package:pn_pos/src/pos_hold.dart';
import 'package:pn_types/src/pos.dart';
import 'package:pn_types/src/product.dart';
import 'package:pos/native/catalog/catalog_store.dart';
import 'package:pos/native/catalog/catalog_store_sqlite.dart';
import 'package:pos/native/db/app_database.dart';
import 'package:pn_pos/src/pos_tender.dart';
import 'package:pos/native/hold/hold_sqlite.dart';
import 'package:pos/native/payment_method/payment_method_cache_sqlite.dart';
import 'package:pos/native/pricing/pricing_cache_sqlite.dart';
import 'package:pos/native/queue/pending_sale_sqlite.dart';
import 'package:pos/native/serial/serial_cache_sqlite.dart';
import 'package:pos/native/serial/serial_warning_sqlite.dart';
import 'package:pos/native/till_cache/till_cache_sqlite.dart';
import 'package:pn_pos/src/pos_till_cache.dart';
import 'package:pos/native/menu_options/menu_options_cache_sqlite.dart';
import 'package:sqflite_common_ffi/sqflite_ffi.dart';

import '../../support/menu_options.dart';

// Where the database file goes, and that what is written to it is still there when it is opened
// again, which SQLite in memory cannot show.
//
// The rule is one for every platform: the application support directory, which is where the
// other plugins already keep their files on Windows (`%APPDATA%\<company>\<product>`, from
// `Runner.rc`). Nothing here names a folder, so a rename of the app moves this file with the rest.
// The factory is FFI in these tests on any platform; only the path is what is being checked.

void main() {
  late Directory support;

  setUp(() {
    sqfliteFfiInit();
    support = Directory.systemTemp.createTempSync('finnesia_support_');
    addTearDown(() => support.deleteSync(recursive: true));
  });

  HeldOrder order() => const HeldOrder(
    id: 'h1',
    label: 'Meja 4',
    outletId: 'out_1',
    headerDiscount: 0,
    lines: [
      CartLine(
        id: 'l1',
        product: Product(id: 'p', name: 'Kopi', unitId: 'u'),
        qty: 2,
      ),
    ],
    heldAt: '2026-09-21T03:00:00.000Z',
  );

  for (final windows in [true, false]) {
    group('on ${windows ? 'Windows' : 'Android'}', () {
      test('the file is in the application support directory', () async {
        final db = await openAppDatabase(
          factory: databaseFactoryFfi,
          windows: windows,
          supportDirectory: () async => support,
        );
        await db.close();

        expect(File('${support.path}/finnesia_pos.db').existsSync(), isTrue);
      });

      test('what was written survives closing and opening it again', () async {
        Future<dynamic> open() => openAppDatabase(
          factory: databaseFactoryFfi,
          windows: windows,
          supportDirectory: () async => support,
        );
        final first = await open();
        await SqliteHoldOrderStore(() async => first).writeAll([order()]);
        await first.close();

        final second = await open();
        addTearDown(second.close);

        expect(await SqliteHoldOrderStore(() async => second).readAll(), [
          order(),
        ]);
      });
    });
  }

  test('the directory is made when it is not there yet', () async {
    final missing = Directory('${support.path}/not/yet');

    final db = await openAppDatabase(
      factory: databaseFactoryFfi,
      supportDirectory: () async => missing,
    );
    await db.close();

    expect(File('${missing.path}/finnesia_pos.db').existsSync(), isTrue);
  });

  // The queue's table (Q0 of `plan/offline-queue`). It is created in `_create` beside the held
  // orders, and these tests read the schema back out of SQLite: the columns, the constraints the
  // store will lean on, and the indexes the queue is read by.

  group('the upgrade to version 3 (serial numbers)', () {
    Future<Database> openOld(
      int version,
      Future<void> Function(Database db) create,
    ) async {
      final before = await databaseFactoryFfi.openDatabase(
        '${support.path}/finnesia_pos.db',
        options: OpenDatabaseOptions(
          version: version,
          onCreate: (db, _) => create(db),
        ),
      );
      await before.insert('held_orders', {
        'id': 'h1',
        'label': 'Meja 1',
        'outlet_id': 'out_1',
        'header_discount': 0,
        'held_at': '2026-09-21T03:00:00.000Z',
        'lines': '[]',
      });
      return before;
    }

    Future<Database> reopen() async {
      final after = await openAppDatabase(
        factory: databaseFactoryFfi,
        supportDirectory: () async => support,
      );
      addTearDown(after.close);
      return after;
    }

    test('a version 2 file keeps its baskets, queue and pricing cache, and '
        'gains the serial tables', () async {
      final before = await openOld(2, (db) async {
        await SqliteHoldOrderStore.createTable(db);
        await SqlitePendingSaleStore.createTable(db);
        await SqlitePricingCacheStore.createTable(db);
      });
      await before.insert('pending_sales', {
        'client_ref': 'ref_1',
        'company_id': 'co_1',
        'outlet_id': 'out_1',
        'cashier_id': 'u_1',
        'status': 'pending',
        'paid_at': '2026-12-12T03:00:00.000Z',
        'created_at': '2026-12-12T03:00:00.000Z',
        'payload': '{}',
        'receipt': '{}',
      });
      await before.insert('pricing_cache', {
        'company_id': 'co_1',
        'outlet_id': 'out_1',
        'promotions': '{"enabled":true}',
      });
      await before.close();

      final after = await reopen();

      expect(await after.getVersion(), 9);
      expect(
        await _tableNames(after),
        containsAll(['serial_cache', 'pos_serial_warnings']),
      );
      expect(await after.query('held_orders'), hasLength(1));
      expect(await after.query('pending_sales'), hasLength(1));
      expect(
        (await after.query('pricing_cache')).single['promotions'],
        '{"enabled":true}',
      );
    });

    test(
      'a version 1 file keeps its baskets and gains every later table',
      () async {
        final before = await openOld(1, SqliteHoldOrderStore.createTable);
        await before.close();

        final after = await reopen();

        expect(await after.getVersion(), 9);
        expect(await after.query('held_orders'), hasLength(1));
        expect(
          await _tableNames(after),
          containsAll([
            'pricing_cache',
            'serial_cache',
            'pos_serial_warnings',
            'payment_method_cache',
          ]),
        );
      },
    );

    test(
      'opening a version 3 file again does not fail or empty the tables',
      () async {
        final first = await reopen();
        await first.insert('serial_cache', {
          'company_id': 'co_1',
          'outlet_id': 'out_1',
          'synced_at': 't',
          'numbers': '[]',
        });
        await first.close();

        final again = await reopen();

        expect(await again.query('serial_cache'), hasLength(1));
      },
    );
  });

  group('the upgrade to version 4 (payment methods)', () {
    Future<Database> reopen() async {
      final after = await openAppDatabase(
        factory: databaseFactoryFfi,
        supportDirectory: () async => support,
      );
      addTearDown(after.close);
      return after;
    }

    test('a version 3 file keeps every table and row, and gains the payment '
        'method cache', () async {
      final before = await databaseFactoryFfi.openDatabase(
        '${support.path}/finnesia_pos.db',
        options: OpenDatabaseOptions(
          version: 3,
          onCreate: (db, _) async {
            await SqliteHoldOrderStore.createTable(db);
            await SqlitePendingSaleStore.createTable(db);
            await SqlitePricingCacheStore.createTable(db);
            await SqliteSerialCacheStore.createTable(db);
            await SqliteSerialWarningStore.createTable(db);
          },
        ),
      );
      // A sale queued by an older build, its payment by a built-in code: money already taken.
      await before.insert('pending_sales', {
        'client_ref': 'ref_1',
        'company_id': 'co_1',
        'outlet_id': 'out_1',
        'cashier_id': 'u_1',
        'status': 'pending',
        'paid_at': '2026-12-12T03:00:00.000Z',
        'created_at': '2026-12-12T03:00:00.000Z',
        'payload': '{"payments":[{"method":"CASH","amount":1000}]}',
        'receipt': '{}',
      });
      await before.insert('serial_cache', {
        'company_id': 'co_1',
        'outlet_id': 'out_1',
        'synced_at': 't',
        'numbers': '[]',
      });
      await before.close();

      final after = await reopen();

      expect(await after.getVersion(), 9);
      expect(await _tableNames(after), contains('payment_method_cache'));
      expect(
        (await after.query('pending_sales')).single['payload'],
        '{"payments":[{"method":"CASH","amount":1000}]}',
      );
      expect(await after.query('serial_cache'), hasLength(1));
      final store = SqlitePaymentMethodCacheStore(() async => after);
      await store.write('co_1', const [
        TenderMethodOption(code: 'CASH', name: 'Tunai'),
      ]);
      expect(await store.read('co_1'), const [
        TenderMethodOption(code: 'CASH', name: 'Tunai'),
      ]);
    });

    test('a version 1 file gains the payment method cache too', () async {
      final before = await databaseFactoryFfi.openDatabase(
        '${support.path}/finnesia_pos.db',
        options: OpenDatabaseOptions(
          version: 1,
          onCreate: (db, _) => SqliteHoldOrderStore.createTable(db),
        ),
      );
      await before.close();

      final after = await reopen();

      expect(await after.getVersion(), 9);
      expect(await _tableNames(after), contains('payment_method_cache'));
    });

    test(
      'opening a version 4 file again does not fail or empty the cache',
      () async {
        final first = await reopen();
        await first.insert('payment_method_cache', {
          'company_id': 'co_1',
          'methods': '[]',
        });
        await first.close();

        final again = await reopen();

        expect(await again.query('payment_method_cache'), hasLength(1));
      },
    );
  });

  group('the upgrade to version 5 (the till copy)', () {
    Future<Database> reopen() async {
      final after = await openAppDatabase(
        factory: databaseFactoryFfi,
        supportDirectory: () async => support,
      );
      addTearDown(after.close);
      return after;
    }

    test('a version 4 file keeps every table and row, and gains the till '
        'copy', () async {
      final before = await databaseFactoryFfi.openDatabase(
        '${support.path}/finnesia_pos.db',
        options: OpenDatabaseOptions(
          version: 4,
          onCreate: (db, _) async {
            await SqliteHoldOrderStore.createTable(db);
            await SqlitePendingSaleStore.createTable(db);
            await SqlitePricingCacheStore.createTable(db);
            await SqliteSerialCacheStore.createTable(db);
            await SqliteSerialWarningStore.createTable(db);
            await SqlitePaymentMethodCacheStore.createTable(db);
          },
        ),
      );
      // Money already taken by an older build, and the lists the till kept.
      await before.insert('pending_sales', {
        'client_ref': 'ref_1',
        'company_id': 'co_1',
        'outlet_id': 'out_1',
        'cashier_id': 'u_1',
        'status': 'pending',
        'paid_at': '2026-12-12T03:00:00.000Z',
        'created_at': '2026-12-12T03:00:00.000Z',
        'payload': '{"payments":[{"method":"CASH","amount":1000}]}',
        'receipt': '{}',
      });
      await before.insert('held_orders', {
        'id': 'h1',
        'label': 'Meja 1',
        'outlet_id': 'out_1',
        'header_discount': 0,
        'held_at': '2026-09-21T03:00:00.000Z',
        'lines': '[]',
      });
      await before.insert('payment_method_cache', {
        'company_id': 'co_1',
        'methods': '[]',
      });
      await before.close();

      final after = await reopen();

      expect(await after.getVersion(), 9);
      expect(await _tableNames(after), contains('till_cache'));
      expect(
        (await after.query('pending_sales')).single['payload'],
        '{"payments":[{"method":"CASH","amount":1000}]}',
      );
      expect(await after.query('held_orders'), hasLength(1));
      expect(await after.query('payment_method_cache'), hasLength(1));
      final store = SqliteTillCacheStore(() async => after);
      final at = DateTime.utc(2026, 12, 13);
      await store.write(
        'co_1',
        'out_1',
        TillCache(
          stock: TillCachePart(value: const {'a': 1}, savedAt: at),
        ),
      );
      expect(
        (await store.read('co_1', 'out_1')).stock,
        TillCachePart<Map<String, num>>(value: const {'a': 1}, savedAt: at),
      );
    });

    test(
      'a version 1 file gains the till copy and keeps its baskets',
      () async {
        final before = await databaseFactoryFfi.openDatabase(
          '${support.path}/finnesia_pos.db',
          options: OpenDatabaseOptions(
            version: 1,
            onCreate: (db, _) => SqliteHoldOrderStore.createTable(db),
          ),
        );
        await before.insert('held_orders', {
          'id': 'h1',
          'label': 'Meja 1',
          'outlet_id': 'out_1',
          'header_discount': 0,
          'held_at': '2026-09-21T03:00:00.000Z',
          'lines': '[]',
        });
        await before.close();

        final after = await reopen();

        expect(await after.getVersion(), 9);
        expect(await after.query('held_orders'), hasLength(1));
        expect(
          await _tableNames(after),
          containsAll(['payment_method_cache', 'till_cache']),
        );
      },
    );

    test(
      'opening a version 5 file again does not fail or empty the copy',
      () async {
        final first = await reopen();
        await first.insert('till_cache', {
          'company_id': 'co_1',
          'outlet_id': 'out_1',
          'part': 'stock',
          'saved_at': '2026-12-13T00:00:00.000Z',
          'payload': '{}',
        });
        await first.close();

        final again = await reopen();

        expect(await again.query('till_cache'), hasLength(1));
      },
    );
  });

  group('the upgrade to version 6 (the kept shift context)', () {
    Future<Database> reopen() async {
      final after = await openAppDatabase(
        factory: databaseFactoryFfi,
        supportDirectory: () async => support,
      );
      addTearDown(after.close);
      return after;
    }

    final context = KeptShiftContext(
      preferences: const POSPreferences(requireShift: false),
      savedAt: DateTime.utc(2026, 12, 13),
    );

    test('a version 5 file keeps every table and row, and gains the shift '
        'context', () async {
      final before = await databaseFactoryFfi.openDatabase(
        '${support.path}/finnesia_pos.db',
        options: OpenDatabaseOptions(
          version: 5,
          onCreate: (db, _) async {
            await SqliteHoldOrderStore.createTable(db);
            await SqlitePendingSaleStore.createTable(db);
            await SqlitePricingCacheStore.createTable(db);
            await SqliteSerialCacheStore.createTable(db);
            await SqliteSerialWarningStore.createTable(db);
            await SqlitePaymentMethodCacheStore.createTable(db);
            await SqliteTillCacheStore.createTable(db);
          },
        ),
      );
      await before.insert('pending_sales', {
        'client_ref': 'ref_1',
        'company_id': 'co_1',
        'outlet_id': 'out_1',
        'cashier_id': 'u_1',
        'shift_id': 's_1',
        'status': 'pending',
        'paid_at': '2026-12-13T03:00:00.000Z',
        'created_at': '2026-12-13T03:00:00.000Z',
        'payload': '{"payments":[{"method":"CASH","amount":1000}]}',
        'receipt': '{}',
      });
      await before.insert('till_cache', {
        'company_id': 'co_1',
        'outlet_id': 'out_1',
        'part': 'stock',
        'saved_at': '2026-12-13T00:00:00.000Z',
        'payload': '{"a":1}',
      });
      await before.close();

      final after = await reopen();

      expect(await after.getVersion(), 9);
      expect(await _tableNames(after), contains('shift_gate_cache'));
      final sale = (await after.query('pending_sales')).single;
      expect(sale['shift_id'], 's_1');
      expect(sale['payload'], '{"payments":[{"method":"CASH","amount":1000}]}');
      expect(await after.query('till_cache'), hasLength(1));
      final store = SqliteTillCacheStore(() async => after);
      await store.writeShiftContext('co_1', 'out_1', 'u_1', context);
      expect(await store.readShiftContext('co_1', 'out_1', 'u_1'), context);
    });

    test('a version 1 file gains every table up to the shift context, and '
        'keeps its baskets', () async {
      final before = await databaseFactoryFfi.openDatabase(
        '${support.path}/finnesia_pos.db',
        options: OpenDatabaseOptions(
          version: 1,
          onCreate: (db, _) => SqliteHoldOrderStore.createTable(db),
        ),
      );
      await before.insert('held_orders', {
        'id': 'h1',
        'label': 'Meja 1',
        'outlet_id': 'out_1',
        'header_discount': 0,
        'held_at': '2026-09-21T03:00:00.000Z',
        'lines': '[]',
      });
      await before.close();

      final after = await reopen();

      expect(await after.getVersion(), 9);
      expect(await after.query('held_orders'), hasLength(1));
      expect(
        await _tableNames(after),
        containsAll(['till_cache', 'shift_gate_cache']),
      );
    });

    test(
      'opening a version 6 file again does not fail or empty the context',
      () async {
        final first = await reopen();
        await SqliteTillCacheStore(() async => first)
            .writeShiftContext('co_1', 'out_1', 'u_1', context);
        await first.close();

        final again = await reopen();

        expect(await again.query('shift_gate_cache'), hasLength(1));
      },
    );
  });

  group('the upgrade to version 7 (the add-on groups)', () {
    Future<Database> reopen() async {
      final after = await openAppDatabase(
        factory: databaseFactoryFfi,
        supportDirectory: () async => support,
      );
      addTearDown(after.close);
      return after;
    }

    test('a version 6 file keeps its baskets and its queue as they were, and '
        'gains the cache', () async {
      final before = await databaseFactoryFfi.openDatabase(
        '${support.path}/finnesia_pos.db',
        options: OpenDatabaseOptions(
          version: 6,
          onCreate: (db, _) async {
            await SqliteHoldOrderStore.createTable(db);
            await SqlitePendingSaleStore.createTable(db);
            await SqlitePricingCacheStore.createTable(db);
            await SqliteSerialCacheStore.createTable(db);
            await SqliteSerialWarningStore.createTable(db);
            await SqlitePaymentMethodCacheStore.createTable(db);
            await SqliteTillCacheStore.createTable(db);
            await SqliteTillCacheStore.createShiftTable(db);
          },
        ),
      );
      // As version 6 wrote them: no line knows an add-on.
      await before.insert('held_orders', {
        'id': 'h1',
        'label': 'Meja 1',
        'outlet_id': 'out_1',
        'header_discount': 0,
        'held_at': '2026-12-20T03:00:00.000Z',
        'lines': '{"lines":[{"id":"l1","product":{"id":"p1","name":"Kopi","unit_id":"u1"},"qty":2,"note":"panas"}]}',
      });
      const payload =
          '{"outlet_id":"out_1","transaction_date":"2026-12-20","items":'
          '[{"product_id":"p1","unit_id":"u1","quantity":1,"price":15000}],'
          '"payments":[{"method":"CASH","amount":15000}]}';
      await before.insert('pending_sales', {
        'client_ref': 'ref_1',
        'company_id': 'co_1',
        'outlet_id': 'out_1',
        'cashier_id': 'u_1',
        'status': 'pending',
        'paid_at': '2026-12-20T03:00:00.000Z',
        'created_at': '2026-12-20T03:00:00.000Z',
        'payload': payload,
        'receipt': '{}',
      });
      await before.close();

      final after = await reopen();

      expect(await after.getVersion(), 9);
      final basket = (await SqliteHoldOrderStore(
        () async => after,
      ).readAll()).single;
      expect(basket.lines.single.qty, 2);
      expect(basket.lines.single.note, 'panas');
      expect(basket.lines.single.addon, isNull);
      expect((await after.query('pending_sales')).single['payload'], payload);
      final cache = SqliteMenuOptionsCacheStore(() async => after);
      await cache.write('co_1', 'out_1', menuOptions);
      expect(await cache.read('co_1', 'out_1'), menuOptions);
    });

    test(
      'opening an upgraded file again does not fail or empty the cache',
      () async {
        final first = await reopen();
        await SqliteMenuOptionsCacheStore(() async => first)
            .write('co_1', 'out_1', menuOptions);
        await first.close();

        final again = await reopen();

        expect(await again.query('menu_options_cache'), hasLength(1));
      },
    );
  });

  group('the upgrade to version 8 (activity link warnings)', () {
    Future<Database> reopen() async {
      final after = await openAppDatabase(
        factory: databaseFactoryFfi,
        supportDirectory: () async => support,
      );
      addTearDown(after.close);
      return after;
    }

    test('a version 7 file keeps its baskets, queue, warnings and add-on groups, '
        'and takes an activity link warning', () async {
      final before = await databaseFactoryFfi.openDatabase(
        '${support.path}/finnesia_pos.db',
        options: OpenDatabaseOptions(
          version: 7,
          onCreate: (db, _) async {
            await SqliteHoldOrderStore.createTable(db);
            await SqlitePendingSaleStore.createTable(db);
            await SqlitePricingCacheStore.createTable(db);
            await SqliteSerialCacheStore.createTable(db);
            // As version 7 shipped it, spelled out so this stays the old shape.
            await db.execute('''
              CREATE TABLE pos_serial_warnings (
                position INTEGER PRIMARY KEY AUTOINCREMENT,
                company_id TEXT NOT NULL,
                client_ref TEXT NOT NULL,
                sale_id TEXT,
                sale_number TEXT,
                paid_at TEXT NOT NULL,
                item_names TEXT NOT NULL,
                warnings TEXT NOT NULL,
                UNIQUE (company_id, client_ref)
              )
            ''');
            await SqlitePaymentMethodCacheStore.createTable(db);
            await SqliteTillCacheStore.createTable(db);
            await SqliteTillCacheStore.createShiftTable(db);
            await SqliteMenuOptionsCacheStore.createTable(db);
          },
        ),
      );
      await before.insert('held_orders', {
        'id': 'h1',
        'label': 'Meja 1',
        'outlet_id': 'out_1',
        'header_discount': 0,
        'held_at': '2026-09-21T03:00:00.000Z',
        'lines': '[]',
      });
      await before.insert('pending_sales', {
        'client_ref': 'ref_1',
        'company_id': 'co_1',
        'outlet_id': 'out_1',
        'cashier_id': 'u_1',
        'status': 'pending',
        'paid_at': '2026-12-13T03:00:00.000Z',
        'created_at': '2026-12-13T03:00:00.000Z',
        'payload': '{"payments":[]}',
        'receipt': '{}',
      });
      await before.insert('pos_serial_warnings', {
        'company_id': 'co_1',
        'client_ref': 'ref_0',
        'sale_id': 'sale_0',
        'paid_at': '2026-12-13T03:00:00.000Z',
        'item_names': '["Ponsel"]',
        'warnings': '[{"line_no":1,"product_id":"p1","number":"N1","code":"serial_not_available"}]',
      });
      await SqliteMenuOptionsCacheStore(() async => before)
          .write('co_1', 'out_1', menuOptions);
      await before.close();

      final after = await reopen();

      expect(await after.getVersion(), 9);
      expect(await after.query('held_orders'), hasLength(1));
      expect(
        (await after.query('pending_sales')).single['payload'],
        '{"payments":[]}',
      );
      expect(
        await SqliteMenuOptionsCacheStore(() async => after)
            .read('co_1', 'out_1'),
        menuOptions,
      );
      final store = SqliteSerialWarningStore(() async => after);
      final old = (await store.readAll('co_1')).single;
      expect(old.warnings.single.number, 'N1');
      expect(old.activityLinkWarning, isNull);
      final linkOnly = old.copyWith(
        clientRef: 'ref_1',
        warnings: const [],
        activityLinkWarning: 'activity_item_closed',
      );
      await store.put(linkOnly);
      expect(await store.readAll('co_1'), [old, linkOnly]);
    });

    test(
      'a file an older app opened in between can be upgraded again',
      () async {
        final first = await reopen();
        await SqliteMenuOptionsCacheStore(() async => first)
            .write('co_1', 'out_1', menuOptions);
        await first.close();
        // The release before this one: no downgrade step, so only the version goes back.
        final older = await databaseFactoryFfi.openDatabase(
          '${support.path}/finnesia_pos.db',
          options: OpenDatabaseOptions(version: 7),
        );
        expect(await older.getVersion(), 7);
        await older.close();

        final again = await reopen();

        expect(await again.getVersion(), 9);
        expect(await again.query('menu_options_cache'), hasLength(1));
      },
    );

    test(
      'a new file and one upgraded from version 1 have the same column',
      () async {
        Future<bool> hasColumn(Database db) async => [
          for (final c in await db.rawQuery(
            'PRAGMA table_info(pos_serial_warnings)',
          ))
            c['name'],
        ].contains('activity_link_warning');

        final old = await databaseFactoryFfi.openDatabase(
          '${support.path}/finnesia_pos.db',
          options: OpenDatabaseOptions(
            version: 1,
            onCreate: (db, _) => SqliteHoldOrderStore.createTable(db),
          ),
        );
        await old.close();
        expect(await hasColumn(await reopen()), isTrue);

        final fresh = await openAppDatabase(
          factory: databaseFactoryFfi,
          path: inMemoryDatabasePath,
        );
        addTearDown(fresh.close);
        expect(await hasColumn(fresh), isTrue);
      },
    );
  });

  group('the upgrade to version 9 (the whole catalogue)', () {
    Future<Database> reopen() async {
      final after = await openAppDatabase(
        factory: databaseFactoryFfi,
        supportDirectory: () async => support,
      );
      addTearDown(after.close);
      return after;
    }

    final copy = CatalogCopy(
      version: 'v1',
      savedAt: DateTime.utc(2026, 12, 31),
      products: const [Product(id: 'a', name: 'Kopi', unitId: 'pcs')],
    );

    test('a version 8 file keeps its baskets, queue, warnings and till copy, '
        'and gains the catalogue', () async {
      final before = await databaseFactoryFfi.openDatabase(
        '${support.path}/finnesia_pos.db',
        options: OpenDatabaseOptions(
          version: 8,
          onCreate: (db, _) async {
            await SqliteHoldOrderStore.createTable(db);
            await SqlitePendingSaleStore.createTable(db);
            await SqlitePricingCacheStore.createTable(db);
            await SqliteSerialCacheStore.createTable(db);
            await SqliteSerialWarningStore.createTable(db);
            await SqlitePaymentMethodCacheStore.createTable(db);
            await SqliteTillCacheStore.createTable(db);
            await SqliteTillCacheStore.createShiftTable(db);
            await SqliteMenuOptionsCacheStore.createTable(db);
            await SqliteSerialWarningStore.addActivityLinkColumn(db);
          },
        ),
      );
      await before.insert('held_orders', {
        'id': 'h1',
        'label': 'Meja 1',
        'outlet_id': 'out_1',
        'header_discount': 0,
        'held_at': '2026-12-30T03:00:00.000Z',
        'lines': '[]',
      });
      await before.insert('pending_sales', {
        'client_ref': 'ref_1',
        'company_id': 'co_1',
        'outlet_id': 'out_1',
        'cashier_id': 'u_1',
        'status': 'pending',
        'paid_at': '2026-12-30T03:00:00.000Z',
        'created_at': '2026-12-30T03:00:00.000Z',
        'payload': '{"payments":[{"method":"CASH","amount":1000}]}',
        'receipt': '{}',
      });
      await before.insert('pos_serial_warnings', {
        'company_id': 'co_1',
        'client_ref': 'ref_0',
        'paid_at': '2026-12-30T03:00:00.000Z',
        'item_names': '["Ponsel"]',
        'warnings': '[]',
        'activity_link_warning': 'activity_item_closed',
      });
      await before.insert('till_cache', {
        'company_id': 'co_1',
        'outlet_id': 'out_1',
        'part': 'products',
        'saved_at': '2026-12-30T00:00:00.000Z',
        'payload': '[{"id":"a","name":"Kopi","unit_id":"pcs"}]',
      });
      await before.close();

      final after = await reopen();

      expect(await after.getVersion(), 9);
      expect(await after.query('held_orders'), hasLength(1));
      expect(
        (await after.query('pending_sales')).single['payload'],
        '{"payments":[{"method":"CASH","amount":1000}]}',
      );
      expect(
        (await after.query('pos_serial_warnings'))
            .single['activity_link_warning'],
        'activity_item_closed',
      );
      expect(
        (await SqliteTillCacheStore(
          () async => after,
        ).read('co_1', 'out_1')).products?.value.single.name,
        'Kopi',
      );
      final store = SqliteCatalogStore(() async => after);
      expect(await store.read('co_1'), isNull);
      await store.write('co_1', copy);
      expect((await store.read('co_1'))!.products, copy.products);
    });

    test('a file an older app opened in between can be upgraded again, and '
        'keeps the catalogue', () async {
      final first = await reopen();
      await SqliteCatalogStore(() async => first).write('co_1', copy);
      await first.close();
      final older = await databaseFactoryFfi.openDatabase(
        '${support.path}/finnesia_pos.db',
        options: OpenDatabaseOptions(version: 8),
      );
      await older.close();

      final again = await reopen();

      expect(await again.getVersion(), 9);
      expect(
        (await SqliteCatalogStore(() async => again).read('co_1'))!.version,
        'v1',
      );
    });
  });

  group('the pending sales table', () {
    test('a new database has both tables', () async {
      final db = await _inMemory();

      expect(
        await _tableNames(db),
        containsAll([
          'held_orders',
          'pending_sales',
          'pricing_cache',
          'serial_cache',
          'pos_serial_warnings',
          'payment_method_cache',
          'till_cache',
          'menu_options_cache',
          'catalog_products',
          'catalog_versions',
        ]),
      );
    });

    test('it carries every column the queue needs, with the constraints it '
        'leans on', () async {
      final db = await _inMemory();

      final columns = {
        for (final row in await db.rawQuery('PRAGMA table_info(pending_sales)'))
          row['name']! as String: row,
      };

      expect(columns.keys, [
        'position',
        'client_ref',
        'company_id',
        'outlet_id',
        'cashier_id',
        'shift_id',
        'status',
        'error',
        'paid_at',
        'created_at',
        'attempts',
        'payload',
        'receipt',
      ]);

      // The idempotency key is the database's promise, not the store's: a second enqueue of the
      // same basket must fail the insert instead of quietly writing a second sale.
      expect(columns['client_ref']!['notnull'], 1);
      // `position` is the send order, so it is the primary key rather than a column that is sorted.
      expect(columns['position']!['pk'], 1);
      // Retries are counted from zero, so the column has to default rather than be passed in.
      expect(columns['attempts']!['dflt_value'], '0');
      // A basket that is not in a shift, and one that has not failed, are ordinary states.
      expect(columns['shift_id']!['notnull'], 0);
      expect(columns['error']!['notnull'], 0);
    });

    test(
      'the indexes are there, over the columns the queue is read by',
      () async {
        final db = await _inMemory();

        expect(await _indexColumns(db, 'pending_sales_status'), [
          'status',
          'position',
        ]);
        expect(await _indexColumns(db, 'pending_sales_outlet'), [
          'outlet_id',
          'status',
        ]);
      },
    );

    test('the queue reads use those indexes: the plan says so, not the '
        'schema', () async {
      // `optimization.md` §4.1 asks for the index to be checked, and a table that merely has one
      // proves nothing: a query can ignore it. The plan is the engine's own answer, so the drain
      // loop and the close-shift guard are each explained here.
      final db = await _inMemory();

      expect(
        await _plan(
          db,
          'SELECT * FROM pending_sales WHERE status = ? '
          'ORDER BY position',
          ['pending'],
        ),
        contains(contains('pending_sales_status')),
      );
      // `COUNT(*)` over two indexed columns is answered from the index alone ("COVERING"), which
      // is still the index and not a table scan, so the assertion is on the name.
      expect(
        await _plan(
          db,
          'SELECT COUNT(*) FROM pending_sales '
          'WHERE outlet_id = ? AND status = ?',
          ['out_1', 'pending'],
        ),
        contains(contains('pending_sales_outlet')),
      );
    });

    test('the plan check can fail: a query the index cannot serve does not '
        'name it', () async {
      // The control for the test above. Without this, "the plan names the index" could be true of
      // every query, including ones the index does not help — the detector would never be able to
      // report a miss (`testing.md` §0.3).
      final db = await _inMemory();

      final steps = await _plan(
        db,
        'SELECT * FROM pending_sales WHERE error = ?',
        ['x'],
      );

      expect(steps, isNot(contains(contains('pending_sales_status'))));
      expect(steps, contains(contains('SCAN')));
    });

    test('the second column of the status index buys nothing: the rowid is '
        'already in every entry', () async {
      // Q0 built the index as `(status, position)` on the plan's reasoning that `position` is the
      // send order. It is — but `position` is `INTEGER PRIMARY KEY`, so it **is** the rowid, and
      // every index entry already carries the rowid. An index on `(status)` alone answers
      // `ORDER BY position` with no sort step.
      //
      // This asserts that directly rather than trusting the reasoning: the same query against the
      // same table, with the second column taken away. If a future SQLite stops ordering by rowid
      // for free, the `ORDER BY` appears here and the column earns its place.
      final db = await _inMemory();
      const query =
          'SELECT * FROM pending_sales WHERE status = ? '
          'ORDER BY position';

      await db.execute('DROP INDEX pending_sales_status');
      await db.execute(
        'CREATE INDEX pending_sales_status ON pending_sales (status)',
      );
      final withoutPosition = await _plan(db, query, ['pending']);

      await db.execute('DROP INDEX pending_sales_status');
      await db.execute(
        'CREATE INDEX pending_sales_status ON pending_sales (status, position)',
      );
      final withPosition = await _plan(db, query, ['pending']);

      // Neither shape sorts, so the second column is decoration. The control above is what makes
      // this readable: it shows a sort step *is* visible when one exists.
      expect(withoutPosition, isNot(contains(contains('TEMP B-TREE'))));
      expect(withPosition, isNot(contains(contains('TEMP B-TREE'))));
    });

    test('a row goes in with only the required fields: the rest default or '
        'stay empty', () async {
      final db = await _inMemory();

      await db.insert('pending_sales', {
        'client_ref': '01J0REF',
        'company_id': 'comp_1',
        'outlet_id': 'out_1',
        'cashier_id': 'user_1',
        'status': 'pending',
        'paid_at': '2026-09-21T03:00:00.000Z',
        'created_at': '2026-09-21T03:00:00.000Z',
        'payload': '{}',
        'receipt': '{}',
      });

      final row = (await db.query('pending_sales')).single;
      expect(row['position'], 1);
      expect(row['attempts'], 0);
      expect(row['shift_id'], isNull);
      expect(row['error'], isNull);
    });

    test('the same client_ref cannot be queued twice: the database refuses it, '
        'not the store', () async {
      // The store checks too, but this is the constraint that holds when two writers race, and
      // the sale it guards has already been paid for.
      final db = await _inMemory();
      Future<void> enqueue() => db.insert('pending_sales', {
        'client_ref': '01J0REF',
        'company_id': 'comp_1',
        'outlet_id': 'out_1',
        'cashier_id': 'user_1',
        'status': 'pending',
        'paid_at': '2026-09-21T03:00:00.000Z',
        'created_at': '2026-09-21T03:00:00.000Z',
        'payload': '{}',
        'receipt': '{}',
      });
      await enqueue();

      await expectLater(enqueue(), throwsA(isA<DatabaseException>()));
      expect(await db.query('pending_sales'), hasLength(1));
    });

    test(
      'a database made before the queue is upgraded without silently gaining '
      'the queue table',
      () async {
        // A development tablet holds a version 1 file with only the held orders in it. The queue
        // table came before migrations existed (`plan/offline-queue` §4.2), so the upgrade to
        // version 2 adds only what version 2 brought (the pricing cache), and the missing queue
        // table still fails loudly rather than appearing empty.
        final before = await databaseFactoryFfi.openDatabase(
          '${support.path}/finnesia_pos.db',
          options: OpenDatabaseOptions(
            version: 1,
            onCreate: (db, version) => SqliteHoldOrderStore.createTable(db),
          ),
        );
        await before.close();

        final after = await openAppDatabase(
          factory: databaseFactoryFfi,
          supportDirectory: () async => support,
        );
        addTearDown(after.close);

        expect(await after.getVersion(), 9);
        expect(await _tableNames(after), isNot(contains('pending_sales')));
        expect(await _tableNames(after), contains('pricing_cache'));
        expect(await _tableNames(after), contains('serial_cache'));
        expect(await _tableNames(after), contains('pos_serial_warnings'));
      },
    );
  });
}

Future<Database> _inMemory() async {
  sqfliteFfiInit();
  final db = await openAppDatabase(
    factory: databaseFactoryFfi,
    path: inMemoryDatabasePath,
  );
  addTearDown(db.close);
  return db;
}

Future<List<String>> _tableNames(Database db) async {
  final rows = await db.rawQuery(
    "SELECT name FROM sqlite_master WHERE type = 'table'",
  );
  return [for (final row in rows) row['name']! as String];
}

Future<List<String>> _indexColumns(Database db, String index) async {
  final rows = await db.rawQuery('PRAGMA index_info($index)');
  return [for (final row in rows) row['name']! as String];
}

/// `EXPLAIN QUERY PLAN`, as one string per step, so a test can ask which index the engine chose.
Future<List<String>> _plan(
  Database db,
  String sql, [
  List<Object?> args = const [],
]) async {
  final rows = await db.rawQuery('EXPLAIN QUERY PLAN $sql', args);
  return [for (final row in rows) row['detail']! as String];
}
