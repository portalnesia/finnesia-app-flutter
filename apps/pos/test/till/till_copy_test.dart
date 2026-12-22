/*
 * Copyright (c) Portalnesia - All Rights Reserved
 * Unauthorized copying of this file, via any medium is strictly prohibited
 * Proprietary and confidential
 * Written by Putu Aditya <aditya@portalnesia.com>
 */

import 'package:flutter_test/flutter_test.dart';
import 'package:pn_pos/src/pos_till_cache.dart';
import 'package:pn_pos/src/pos_till_cache_fake.dart';
import 'package:pn_types/src/master_data.dart';
import 'package:pos/till/till_copy.dart';

// The till's handle on the copy of its first screen: read once for every part of the till, kept
// current in memory as answers arrive, and written through to the store.

final at = DateTime.utc(2026, 12, 13, 9);
final earlier = DateTime.utc(2026, 12, 12, 17);

TillCopy copyOver(FakeTillCacheStore store, {String companyId = 'comp_1'}) =>
    TillCopy(
      store: store,
      companyId: companyId,
      outletId: 'out_1',
      now: () => at,
    );

void main() {
  test('reads the store once, however many parts ask', () async {
    final store = FakeTillCacheStore();
    final copy = copyOver(store);

    await Future.wait([copy.read(), copy.read(), copy.read()]);

    expect(store.reads, 1);
  });

  test('keeps an answer, stamped now, in the store and in memory', () async {
    final store = FakeTillCacheStore();
    final copy = copyOver(store);

    await copy.keep(stock: const {'a': 1});

    expect(
      (await store.read('comp_1', 'out_1')).stock,
      TillCachePart<Map<String, num>>(value: const {'a': 1}, savedAt: at),
    );
    expect((await copy.read()).stock?.value, {'a': 1});
  });

  // An answer kept while the first read is still out is newer than what the read brings back.
  test('a part kept before the read came back wins over the read', () async {
    final store = FakeTillCacheStore();
    await store.write(
      'comp_1',
      'out_1',
      TillCache(
        stock: TillCachePart(value: const {'a': 9}, savedAt: earlier),
        products: TillCachePart(value: const [], savedAt: earlier),
      ),
    );
    final copy = copyOver(store);

    final reading = copy.read();
    await copy.keep(stock: const {'a': 1});
    final read = await reading;

    expect(read.stock?.value, {'a': 1});
    expect(read.products?.savedAt, earlier);
  });

  test(
    'keeps nothing and reads nothing without a store or a company',
    () async {
      final none = TillCopy(
        store: null,
        companyId: 'comp_1',
        outletId: 'out_1',
        now: () => at,
      );
      final store = FakeTillCacheStore();
      final noCompany = copyOver(store, companyId: '');

      await none.keep(stock: const {'a': 1});
      await noCompany.keep(stock: const {'a': 1});

      expect(await none.read(), const TillCache());
      expect(await noCompany.read(), const TillCache());
      expect(store.writes, 0);
    },
  );

  // Komisi Sales (K2/K5): the add-on status and the salespeople's first page are kept like
  // every other part; null keeps nothing (the caller read nothing worth keeping).
  test(
    'keeps the sales commission status and the salespeople, stamped now',
    () async {
      final store = FakeTillCacheStore();
      final copy = copyOver(store);
      const people = [
        Contact(id: 's_1', name: 'Sari', type: ContactType.sales),
      ];

      await copy.keep(salesCommission: true, salesPeople: people);

      final stored = await store.read('comp_1', 'out_1');
      expect(
        stored.salesCommission,
        TillCachePart<bool>(value: true, savedAt: at),
      );
      expect(
        stored.salesPeople,
        TillCachePart<List<Contact>>(value: people, savedAt: at),
      );
      expect((await copy.read()).salesCommission?.value, isTrue);
      expect((await copy.read()).salesPeople?.value, people);
    },
  );

  test('keeps the activity schedule status, off included', () async {
    final store = FakeTillCacheStore();
    final copy = copyOver(store);

    await copy.keep(activitySchedule: false);

    expect(
      (await store.read('comp_1', 'out_1')).activitySchedule,
      TillCachePart<bool>(value: false, savedAt: at),
    );
  });

  test('keeps an off status too: off is an answer worth keeping', () async {
    final store = FakeTillCacheStore();
    final copy = copyOver(store);

    await copy.keep(salesCommission: false);

    expect((await copy.read()).salesCommission?.value, isFalse);
    expect(
      (await store.read('comp_1', 'out_1')).salesCommission?.value,
      isFalse,
    );
  });

  // A device reset clears the store after the till is gone; a late answer must not put the
  // tenant's data back.
  test('writes nothing once closed', () async {
    final store = FakeTillCacheStore();
    final copy = copyOver(store);

    copy.close();
    await copy.keep(stock: const {'a': 1});

    expect(store.writes, 0);
  });

  // The copy sits on a shared tablet, and nothing offline reads these.
  test(
    'keeps a customer without birth date, gender or identity number',
    () async {
      final store = FakeTillCacheStore();
      final copy = copyOver(store);
      const contact = Contact(
        id: 'c1',
        name: 'Budi',
        code: 'P-001',
        priceCategoryId: 'grosir',
        birthDate: '1990-05-17',
        gender: 'male',
        identityNumber: '5201',
      );
      const kept = Contact(
        id: 'c1',
        name: 'Budi',
        code: 'P-001',
        priceCategoryId: 'grosir',
      );

      await copy.keep(
        customers: const [contact],
        defaultCustomer: contact,
        salesPeople: const [contact],
      );

      for (final cache in [
        await store.read('comp_1', 'out_1'),
        await copy.read(),
      ]) {
        expect(cache.customers?.value, [kept]);
        expect(cache.defaultCustomer?.value, kept);
        expect(cache.salesPeople?.value, [kept]);
      }
    },
  );
}
