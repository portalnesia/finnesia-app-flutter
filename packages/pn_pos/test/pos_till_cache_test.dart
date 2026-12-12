/*
 * Copyright (c) Portalnesia - All Rights Reserved
 * Unauthorized copying of this file, via any medium is strictly prohibited
 * Proprietary and confidential
 * Written by Putu Aditya <aditya@portalnesia.com>
 */

import 'package:pn_pos/src/pos_till_cache.dart';
import 'package:pn_pos/src/pos_till_cache_fake.dart';
import 'package:pn_types/src/category.dart';
import 'package:pn_types/src/master_data.dart';
import 'package:pn_types/src/pos.dart';
import 'package:pn_types/src/product.dart';
import 'package:test/test.dart';

// The copy of the till's first screen kept on the tablet, per company and outlet: what a till
// opened without a connection shows, and what search and the category strip filter offline.

const kopi = Product(
  id: 'a',
  name: 'Kopi Susu',
  sku: 'KS-01',
  barcode: '899111',
  unitId: 'u',
  categoryId: 'cat_drink',
);
const teh = Product(
  id: 'b',
  name: 'Teh Manis',
  unitId: 'u',
  category: Category(id: 'cat_tea', name: 'Teh', parentId: 'cat_drink'),
);
const roti = Product(
  id: 'c',
  name: 'Roti Bakar',
  barcode: '899222',
  unitId: 'u',
  categoryId: 'cat_food',
);

final at = DateTime.utc(2026, 12, 13, 7);

void main() {
  group('filterCachedProducts', () {
    test('everything, in order, with no search and no category', () {
      expect(filterCachedProducts(const [kopi, teh, roti]), [kopi, teh, roti]);
    });

    test('searches the name, the sku and the barcode, ignoring case', () {
      const all = [kopi, teh, roti];

      expect(filterCachedProducts(all, query: 'kopi'), [kopi]);
      expect(filterCachedProducts(all, query: 'MANIS'), [teh]);
      expect(filterCachedProducts(all, query: 'ks-0'), [kopi]);
      expect(filterCachedProducts(all, query: '899'), [kopi, roti]);
    });

    test('a search of spaces is no search', () {
      expect(filterCachedProducts(const [kopi, teh], query: '   '), [
        kopi,
        teh,
      ]);
    });

    test('nothing matches: an empty list, not the whole copy', () {
      expect(filterCachedProducts(const [kopi, teh], query: 'sabun'), isEmpty);
    });

    // A product names its category by id, by the category it carries, or by that category's
    // parent: the strip shows top-level categories, and a sub-category belongs to its parent.
    test('limits to a category, a sub-category counting for its parent', () {
      const all = [kopi, teh, roti];

      expect(filterCachedProducts(all, categoryId: 'cat_drink'), [kopi, teh]);
      expect(filterCachedProducts(all, categoryId: 'cat_tea'), [teh]);
      expect(filterCachedProducts(all, categoryId: 'cat_food'), [roti]);
      expect(filterCachedProducts(all, categoryId: 'cat_none'), isEmpty);
    });

    test('search and category together', () {
      expect(
        filterCachedProducts(
          const [kopi, teh, roti],
          query: 'i',
          categoryId: 'cat_drink',
        ),
        [kopi, teh],
      );
    });
  });

  group('filterCachedContacts', () {
    const budi = Contact(id: 'c1', name: 'Budi', phone: '0812 111');
    const sari = Contact(id: 'c2', name: 'Sari', email: 'sari@toko.id');

    test('searches the name, the phone and the email, ignoring case', () {
      expect(filterCachedContacts(const [budi, sari], 'BUD'), [budi]);
      expect(filterCachedContacts(const [budi, sari], '0812'), [budi]);
      expect(filterCachedContacts(const [budi, sari], 'toko.id'), [sari]);
    });

    test('an empty search keeps everyone', () {
      expect(filterCachedContacts(const [budi, sari], ' '), [budi, sari]);
    });
  });

  group('the fake store', () {
    test('keeps each part apart, per company and outlet', () async {
      final store = FakeTillCacheStore();

      await store.write(
        'co_1',
        'out_1',
        TillCache(
          categories: TillCachePart(
            value: const [Category(id: 'cat_drink', name: 'Minuman')],
            savedAt: at,
          ),
        ),
      );
      await store.write(
        'co_1',
        'out_1',
        TillCache(
          stock: TillCachePart(value: const {'a': 5}, savedAt: at),
        ),
      );

      final read = await store.read('co_1', 'out_1');
      expect(read.categories?.value.single.name, 'Minuman');
      expect(read.stock?.value, {'a': 5});
      expect(await store.read('co_1', 'out_2'), const TillCache());
      expect(await store.read('co_2', 'out_1'), const TillCache());
    });

    test('a part written again replaces the one before', () async {
      final store = FakeTillCacheStore();
      final later = at.add(const Duration(hours: 1));

      await store.write(
        'co_1',
        'out_1',
        TillCache(
          preferences: TillCachePart(
            value: const POSPreferences(requireShift: true),
            savedAt: at,
          ),
        ),
      );
      await store.write(
        'co_1',
        'out_1',
        TillCache(
          preferences: TillCachePart(
            value: const POSPreferences(
              requireShift: true,
              showTableNumber: true,
            ),
            savedAt: later,
          ),
        ),
      );

      final read = await store.read('co_1', 'out_1');
      expect(read.preferences?.value.showTableNumber, isTrue);
      expect(read.preferences?.savedAt, later);
    });

    test('an unreadable store reads as nothing kept', () async {
      final store = FakeTillCacheStore();
      await store.write(
        'co_1',
        'out_1',
        TillCache(
          products: TillCachePart(value: const [kopi], savedAt: at),
        ),
      );

      store.failRead = true;

      expect(await store.read('co_1', 'out_1'), const TillCache());
    });

    test('clearAll forgets every company', () async {
      final store = FakeTillCacheStore();
      await store.write(
        'co_1',
        'out_1',
        TillCache(
          products: TillCachePart(value: const [kopi], savedAt: at),
        ),
      );

      await store.clearAll();

      expect(await store.read('co_1', 'out_1'), const TillCache());
      expect(store.clears, 1);
    });
  });

  group('TillCache.withParts', () {
    test('takes the parts given and keeps the rest', () {
      final later = at.add(const Duration(hours: 1));
      final kept = TillCache(
        stock: TillCachePart(value: const {'a': 1}, savedAt: at),
        products: TillCachePart(value: const [kopi], savedAt: at),
      );

      final next = kept.withParts(
        TillCache(
          stock: TillCachePart(value: const {'a': 2}, savedAt: later),
        ),
      );

      expect(next.stock?.value, {'a': 2});
      expect(next.products?.value, [kopi]);
    });

    test('nothing given changes nothing', () {
      final kept = TillCache(
        stock: TillCachePart(value: const {'a': 1}, savedAt: at),
      );

      expect(kept.withParts(const TillCache()), kept);
    });
  });

  group('TillCache.isEmpty', () {
    test('is true only when no part is kept', () {
      expect(const TillCache().isEmpty, isTrue);
      expect(
        TillCache(stock: TillCachePart(value: const {}, savedAt: at)).isEmpty,
        isFalse,
      );
    });
  });
}
