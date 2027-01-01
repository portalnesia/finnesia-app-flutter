/*
 * Copyright (c) Portalnesia - All Rights Reserved
 * Unauthorized copying of this file, via any medium is strictly prohibited
 * Proprietary and confidential
 * Written by Putu Aditya <aditya@portalnesia.com>
 */

import 'package:flutter_test/flutter_test.dart';
import 'package:pn_types/src/category.dart';
import 'package:pn_types/src/product.dart';
import 'package:pos/native/catalog/catalog_store.dart';
import 'package:pos/native/catalog/catalog_store_fake.dart';
import 'package:pos/native/catalog/catalog_store_sqlite.dart';
import 'package:pos/native/db/app_database.dart';
import 'package:sqflite_common_ffi/sqflite_ffi.dart';

final savedAt = DateTime.utc(2026, 12, 31, 3);

const full = Product(
  id: 'a',
  name: 'Indomie',
  unitId: 'pcs',
  sku: 'IND',
  barcode: '111',
  sellPrice: 3000,
  type: ProductType.inventory,
  category: Category(id: 'cat', name: 'Mie'),
  categoryId: 'cat',
  merekId: 'merek',
  taxId: 'tax',
  isActive: true,
  isSellable: true,
  wholesaleEnabled: true,
  defaultDiscountFormula: '10+5',
  units: [ProductOtherUnit(unitId: 'dus', quantity: 40, sellPrice: 110000)],
  barcodes: [ProductBarcode(unitId: 'dus', barcode: '222')],
  variantGroupId: 'g',
  variantSort: 2,
);

/// [count] products, in the order the server sends them.
CatalogCopy copyOf(int count, {String version = 'v1'}) => CatalogCopy(
  version: version,
  savedAt: savedAt,
  products: [
    for (var i = 0; i < count; i++)
      Product(id: 'p${'$i'.padLeft(6, '0')}', name: 'Barang $i', unitId: 'pcs'),
  ],
);

void main() {
  sqfliteFfiInit();

  // The same contract for the fake the till's tests use, so it cannot drift from the real one.
  for (final (name, open) in [
    ('SqliteCatalogStore', _sqlite),
    ('FakeCatalogStore', () async => FakeCatalogStore()),
  ]) {
    group(name, () {
      late CatalogStore store;
      setUp(() async => store = await open());

      test('has nothing until something is kept', () async {
        expect(await store.read('co_1'), isNull);
      });

      test('gives back every field the till sells with', () async {
        await store.write(
          'co_1',
          CatalogCopy(version: 'v1', savedAt: savedAt, products: const [full]),
        );

        final copy = (await store.read('co_1'))!;
        expect(copy.version, 'v1');
        expect(copy.savedAt, savedAt);
        expect(copy.products, [full]);
      });

      test('gives back more products than one read takes, in order', () async {
        final kept = copyOf(1203);
        await store.write('co_1', kept);

        expect((await store.read('co_1'))!.products, kept.products);
      });

      test('a new copy replaces the one before whole', () async {
        await store.write('co_1', copyOf(700));
        await store.write('co_1', copyOf(2, version: 'v2'));

        final copy = (await store.read('co_1'))!;
        expect(copy.version, 'v2');
        expect(copy.products, hasLength(2));
      });

      test('a company that sells nothing has a copy, an empty one', () async {
        await store.write('co_1', copyOf(0));

        expect((await store.read('co_1'))!.products, isEmpty);
      });

      test('companies do not see each other', () async {
        await store.write('co_1', copyOf(1));
        await store.write('co_2', copyOf(3));

        expect((await store.read('co_1'))!.products, hasLength(1));
        expect((await store.read('co_2'))!.products, hasLength(3));
      });

      test(
        'a copy found unchanged keeps its products and gets the later time',
        () async {
          final later = savedAt.add(const Duration(days: 1));
          await store.write('co_1', copyOf(3));

          await store.confirm('co_1', later);
          await store.confirm('co_2', later);

          final copy = (await store.read('co_1'))!;
          expect(copy.savedAt, later);
          expect(copy.version, 'v1');
          expect(copy.products, hasLength(3));
          expect(await store.read('co_2'), isNull);
        },
      );

      test('a reset takes every company', () async {
        await store.write('co_1', copyOf(1));
        await store.write('co_2', copyOf(1));

        await store.clearAll();

        expect(await store.read('co_1'), isNull);
        expect(await store.read('co_2'), isNull);
      });
    });
  }

  group('SqliteCatalogStore', () {
    test('a copy with a row it cannot read is no copy', () async {
      final db = await _memory();
      final store = SqliteCatalogStore(() async => db);
      await store.write('co_1', copyOf(3));
      await db.update(
        'catalog_products',
        {'payload': '{'},
        where: 'product_id = ?',
        whereArgs: ['p000001'],
      );

      // Its version would keep the server from sending the product again.
      expect(await store.read('co_1'), isNull);
    });

    test('a write that fails half way leaves the copy before', () async {
      final db = await _memory();
      final store = SqliteCatalogStore(() async => db);
      await store.write('co_1', copyOf(3));
      await db.execute('DROP TABLE catalog_versions');
      await db.execute('CREATE TABLE catalog_versions (company_id TEXT)');

      await store.write('co_1', copyOf(9, version: 'v2'));

      expect(await db.query('catalog_products'), hasLength(3));
    });

    test('a database that does not open reads as nothing kept', () async {
      final store = SqliteCatalogStore(() => throw StateError('locked'));

      await store.write('co_1', copyOf(1));
      expect(await store.read('co_1'), isNull);
      await store.clearAll();
    });

    // The device now belongs to another company, or to none.
    test('a reset while a copy is being written leaves nothing', () async {
      final db = await _memory();
      final store = SqliteCatalogStore(() async => db);

      final writing = store.write('co_1', copyOf(1000));
      await Future<void>.delayed(Duration.zero);
      await store.clearAll();
      await writing;

      expect(await db.query('catalog_products'), isEmpty);
      expect(await store.read('co_1'), isNull);
    });

    // Every product in one row would pass what Android reads of a row.
    test('keeps one row per product', () async {
      final db = await _memory();
      await SqliteCatalogStore(() async => db).write('co_1', copyOf(3));

      expect(await db.query('catalog_products'), hasLength(3));
    });

    test('the screen goes on being drawn while a big copy is read', () async {
      // SQLite off this thread, as on a device: what is measured is the work done on it.
      final db = await _memory(databaseFactoryFfi);
      final store = SqliteCatalogStore(() async => db);
      final kept = copyOf(4000);
      final longest = await _longestGap(() => store.write('co_1', kept));
      final longestRead = await _longestGap(() => store.read('co_1'));

      // Far below the time all of it takes at once; a slow test machine has room.
      expect(longest, lessThan(const Duration(milliseconds: 100)));
      expect(longestRead, lessThan(const Duration(milliseconds: 100)));
    });
  });
}

/// The longest the event loop, and so the screen, was held up while [work] ran.
Future<Duration> _longestGap(Future<void> Function() work) async {
  final clock = Stopwatch()..start();
  var last = Duration.zero;
  var longest = Duration.zero;
  var done = false;
  Future<void> watch() async {
    while (!done) {
      await Future<void>.delayed(Duration.zero);
      final gap = clock.elapsed - last;
      if (gap > longest) longest = gap;
      last = clock.elapsed;
    }
  }

  final watching = watch();
  await work();
  done = true;
  await watching;
  return longest;
}

Future<Database> _memory([DatabaseFactory? factory]) async {
  final db = await openAppDatabase(
    factory: factory ?? databaseFactoryFfiNoIsolate,
    path: inMemoryDatabasePath,
  );
  addTearDown(db.close);
  return db;
}

Future<CatalogStore> _sqlite() async {
  final db = await _memory();
  return SqliteCatalogStore(() async => db);
}
