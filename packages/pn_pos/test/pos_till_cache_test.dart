/*
 * Copyright (c) Portalnesia - All Rights Reserved
 * Unauthorized copying of this file, via any medium is strictly prohibited
 * Proprietary and confidential
 * Written by Putu Aditya <aditya@portalnesia.com>
 */

import 'package:pn_pos/src/pos_till_cache.dart';
import 'package:pn_pos/src/pos_till_cache_fake.dart';
import 'package:pn_types/src/addon.dart';
import 'package:pn_types/src/category.dart';
import 'package:pn_types/src/master_data.dart';
import 'package:pn_types/src/pos.dart';
import 'package:pn_types/src/pos_shift.dart';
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

    // A copy is kept with one row per variant group, and searched the way the server searches it.
    group('a card of variants', () {
      const small = Product(
        id: 'v_s',
        name: 'Latte Small',
        sku: 'LT-S',
        unitId: 'u',
        categoryId: 'cat_drink',
      );
      const large = Product(
        id: 'v_l',
        name: 'Latte Large',
        barcode: '777',
        unitId: 'u',
        categoryId: 'cat_promo',
      );
      final card = small.copyWith(
        variantGroup: const VariantGroupRef(id: 'vg', name: 'Es Kopi Gayo'),
        variants: const [small, large],
      );
      final all = [teh, card];

      test('is found by its name and by any of its variants', () {
        expect(filterCachedProducts(all, query: 'gayo'), [card]);
        expect(filterCachedProducts(all, query: 'large'), [card]);
        expect(filterCachedProducts(all, query: 'lt-s'), [card]);
        expect(filterCachedProducts(all, query: '777'), [card]);
        expect(filterCachedProducts(all, query: 'sabun'), isEmpty);
      });

      test('is in the category of any of its variants', () {
        expect(filterCachedProducts(all, categoryId: 'cat_promo'), [card]);
        expect(filterCachedProducts(all, categoryId: 'cat_drink'), all);
        expect(filterCachedProducts(all, categoryId: 'cat_food'), isEmpty);
      });

      test('needs one variant that has both, unless the name matches', () {
        List<Product> found(String query) => filterCachedProducts(
              all,
              query: query,
              categoryId: 'cat_promo',
            );
        expect(found('large'), [card]);
        expect(found('small'), isEmpty);
        expect(found('gayo'), [card]);
      });

      test('a variant that is not sold does not find it', () {
        final row = card.copyWith(
          variants: [small, large.copyWith(isActive: false)],
        );
        expect(filterCachedProducts([row], query: 'large'), isEmpty);
        expect(filterCachedProducts([row], query: 'small'), [row]);
      });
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

    test('finds a contact by code, ignoring case', () {
      const rina = Contact(id: 'c3', name: 'Rina', code: 'PLG-0007');
      expect(
          filterCachedContacts(const [budi, sari, rina], 'plg-0007'), [rina]);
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

  group('sales commission parts', () {
    test('withParts carries salesCommission and salesPeople', () {
      final kept = const TillCache();
      final next = kept.withParts(
        TillCache(
          salesCommission: TillCachePart(value: true, savedAt: at),
          salesPeople: TillCachePart(
            value: const [
              Contact(id: 's1', name: 'Ayu', type: ContactType.sales)
            ],
            savedAt: at,
          ),
        ),
      );
      expect(next.salesCommission?.value, isTrue);
      expect(next.salesPeople?.value.single.name, 'Ayu');
      expect(next.isEmpty, isFalse);
    });

    test('isEmpty is false when only a sales part is kept', () {
      expect(
        TillCache(salesCommission: TillCachePart(value: false, savedAt: at))
            .isEmpty,
        isFalse,
      );
      expect(
        TillCache(salesPeople: TillCachePart(value: const [], savedAt: at))
            .isEmpty,
        isFalse,
      );
    });

    test('the activity schedule status is kept like the others', () {
      final part = TillCachePart(value: true, savedAt: at);
      final next = const TillCache().withParts(
        TillCache(activitySchedule: part),
      );
      expect(next.activitySchedule, part);
      expect(next.isEmpty, isFalse);
      expect(next.withParts(const TillCache()).activitySchedule, part);
    });

    test('filterCachedContacts is reused for salespeople offline', () {
      const ayu = Contact(id: 's1', name: 'Ayu', type: ContactType.sales);
      const citra = Contact(id: 's2', name: 'Citra', type: ContactType.sales);
      expect(filterCachedContacts(const [ayu, citra], 'citra'), [citra]);
      expect(filterCachedContacts(const [ayu, citra], ''), [ayu, citra]);
    });
  });

  // The receipt logo as the server last answered it. "No logo" is an answer too (a kept null), and
  // must replace a logo kept before: a company that turned the logo off must not keep printing it.
  group('receipt logo part', () {
    const logo = POSReceiptLogo(
      version: 'v1',
      columns: 32,
      width: 256,
      height: 128,
      escpos: 'AA==',
      png: 'AA==',
    );

    test('withParts carries the logo', () {
      final next = const TillCache().withParts(
        TillCache(receiptLogo: TillCachePart(value: logo, savedAt: at)),
      );
      expect(next.receiptLogo?.value, logo);
      expect(next.isEmpty, isFalse);
    });

    test('a kept "no logo" replaces the logo kept before', () {
      final kept = TillCache(
        receiptLogo: TillCachePart(value: logo, savedAt: at),
      );
      final next = kept.withParts(
        TillCache(receiptLogo: TillCachePart(value: null, savedAt: at)),
      );
      expect(next.receiptLogo, isNotNull);
      expect(next.receiptLogo!.value, isNull);
    });

    test('another part written leaves the logo alone', () {
      final kept = TillCache(
        receiptLogo: TillCachePart(value: logo, savedAt: at),
      );
      final next = kept.withParts(
        TillCache(stock: TillCachePart(value: const {'a': 1}, savedAt: at)),
      );
      expect(next.receiptLogo?.value, logo);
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

  // The shift gate's last answer, kept per company, outlet and cashier, and the rule that decides
  // whether a till that cannot reach the server may open on it.
  group('canSellFromKeptShift', () {
    POSShift shift({String cashierId = 'u_1', ShiftStatus? status}) => POSShift(
          id: 's_1',
          number: 'SH-1',
          cashierId: cashierId,
          outletId: 'out_1',
          openedAt: '2026-12-13T01:00:00Z',
          openingCash: 0,
          totalSales: 0,
          totalTransactions: 0,
          status: status,
        );

    KeptShiftContext kept({
      POSShift? shift,
      bool requireShift = true,
      DateTime? savedAt,
    }) =>
        KeptShiftContext(
          shift: shift,
          preferences: POSPreferences(requireShift: requireShift),
          savedAt: savedAt ?? at,
        );

    bool canSell(KeptShiftContext context,
            {String? cashierId = 'u_1',
            Duration age = const Duration(hours: 1)}) =>
        canSellFromKeptShift(
          context,
          cashierId: cashierId,
          now: context.savedAt.add(age),
        );

    test('the cashier own open shift, read an hour ago', () {
      expect(canSell(kept(shift: shift(status: ShiftStatus.open))), isTrue);
      // The active shift is open by definition, and the server may not say so.
      expect(canSell(kept(shift: shift())), isTrue);
    });

    test('up to twelve hours old, and not a second more', () {
      final context = kept(shift: shift());
      expect(canSell(context, age: const Duration(hours: 12)), isTrue);
      expect(
        canSell(context, age: const Duration(hours: 12, seconds: 1)),
        isFalse,
      );
    });

    test('not when the device clock went back past the moment it was kept', () {
      expect(
        canSell(kept(shift: shift()), age: const Duration(minutes: -1)),
        isFalse,
      );
    });

    test('not another cashier shift while shifts are required', () {
      expect(canSell(kept(shift: shift(cashierId: 'u_2'))), isFalse);
    });

    test('not without a cashier to match while shifts are required', () {
      expect(canSell(kept(shift: shift()), cashierId: null), isFalse);
      expect(canSell(kept(shift: shift()), cashierId: ''), isFalse);
    });

    test('not when no shift was open and one is required', () {
      expect(canSell(kept()), isFalse);
    });

    test('not a shift kept as closed', () {
      expect(canSell(kept(shift: shift(status: ShiftStatus.closed))), isFalse);
    });

    test('with shifts switched off, whoever holds the open one', () {
      expect(canSell(kept(requireShift: false)), isTrue);
      expect(
        canSell(kept(shift: shift(cashierId: 'u_2'), requireShift: false)),
        isTrue,
      );
    });

    test('with shifts switched off, still not past twelve hours', () {
      expect(
        canSell(
          kept(requireShift: false),
          age: const Duration(hours: 12, minutes: 1),
        ),
        isFalse,
      );
    });
  });

  group('the fake store, shift context', () {
    final context = KeptShiftContext(
      preferences: const POSPreferences(requireShift: false),
      savedAt: at,
    );

    test('keeps one per company, outlet and cashier', () async {
      final store = FakeTillCacheStore();

      await store.writeShiftContext('co_1', 'out_1', 'u_1', context);

      expect(await store.readShiftContext('co_1', 'out_1', 'u_1'), context);
      expect(await store.readShiftContext('co_1', 'out_1', 'u_2'), isNull);
      expect(await store.readShiftContext('co_1', 'out_2', 'u_1'), isNull);
      expect(await store.readShiftContext('co_2', 'out_1', 'u_1'), isNull);
    });

    test('an unreadable store reads as nothing kept', () async {
      final store = FakeTillCacheStore();
      await store.writeShiftContext('co_1', 'out_1', 'u_1', context);

      store.failRead = true;

      expect(await store.readShiftContext('co_1', 'out_1', 'u_1'), isNull);
    });

    test('clearAll forgets the shift contexts too', () async {
      final store = FakeTillCacheStore();
      await store.writeShiftContext('co_1', 'out_1', 'u_1', context);

      await store.clearAll();

      expect(await store.readShiftContext('co_1', 'out_1', 'u_1'), isNull);
    });
  });
}
