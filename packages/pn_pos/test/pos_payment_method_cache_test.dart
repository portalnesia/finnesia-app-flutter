/*
 * Copyright (c) Portalnesia - All Rights Reserved
 * Unauthorized copying of this file, via any medium is strictly prohibited
 * Proprietary and confidential
 * Written by Putu Aditya <aditya@portalnesia.com>
 */

import 'package:pn_pos/src/pos_payment_method_cache.dart';
import 'package:pn_pos/src/pos_payment_method_cache_fake.dart';
import 'package:pn_pos/src/pos_tender.dart';
import 'package:pn_types/src/master_data.dart';
import 'package:test/test.dart';

// The till's method list as last loaded, per company: the Dart side of
// `finnesia-monorepo/apps/web/src/lib/pos-payment-methods-cache.ts` (localStorage there,
// a port backed by SQLite here) and of the refresh in `use-pos-payment-methods.ts`.

const cashOpt = TenderMethodOption(code: 'CASH', name: 'Tunai');
const walletOpt = TenderMethodOption(code: '01JPM', name: 'Dompet Toko');

PaymentMethod method(
  String code,
  String name, {
  int sortOrder = 1,
  bool isActive = true,
}) =>
    PaymentMethod(
      id: code,
      code: code,
      name: name,
      sortOrder: sortOrder,
      isActive: isActive,
    );

void main() {
  late FakePaymentMethodCacheStore store;
  var fetches = 0;

  setUp(() {
    store = FakePaymentMethodCacheStore();
    fetches = 0;
  });

  Future<List<PaymentMethod>> Function() answer(List<PaymentMethod> methods) =>
      () async {
        fetches++;
        return methods;
      };

  Future<List<PaymentMethod>> offline() async {
    fetches++;
    throw StateError('no network');
  }

  group('the store fake', () {
    test('keeps one list per company', () async {
      await store.write('co_1', const [cashOpt, walletOpt]);

      expect(await store.read('co_1'), equals(const [cashOpt, walletOpt]));
      expect(await store.read('co_2'), isNull);
    });

    // An empty list is the owner's choice (every method hidden from the till); "nothing
    // stored" is a device that never loaded one. Only the second falls back to the old five.
    test('tells an empty list apart from nothing stored', () async {
      await store.write('co_1', const []);

      expect(await store.read('co_1'), isEmpty);
      expect(await store.read('co_1'), isNotNull);
    });

    test('an unreadable store reads as nothing stored', () async {
      await store.write('co_1', const [cashOpt]);
      store.failRead = true;

      expect(await store.read('co_1'), isNull);
    });

    test('clearAll forgets every company', () async {
      await store.write('co_1', const [cashOpt]);
      await store.write('co_2', const [walletOpt]);

      await store.clearAll();

      expect(await store.read('co_1'), isNull);
      expect(await store.read('co_2'), isNull);
    });
  });

  group('syncTillMethods', () {
    test('keeps the till methods of the answer, in order, and stores them once',
        () async {
      final out = await syncTillMethods(
        store,
        companyId: 'co_1',
        cached: null,
        fetch: answer([
          method('01JPM', 'Dompet Toko', sortOrder: 2),
          method('CASH', 'Tunai', sortOrder: 1),
          method('OFF', 'Mati', isActive: false),
        ]),
      );

      expect(out, equals(const [cashOpt, walletOpt]));
      expect(fetches, 1);
      expect(store.writes, 1);
      expect(await store.read('co_1'), equals(const [cashOpt, walletOpt]));
    });

    test('does not write again when the answer is what was stored', () async {
      final out = await syncTillMethods(
        store,
        companyId: 'co_1',
        cached: const [cashOpt, walletOpt],
        fetch: answer([
          method('CASH', 'Tunai', sortOrder: 1),
          method('01JPM', 'Dompet Toko', sortOrder: 2),
        ]),
      );

      expect(out, equals(const [cashOpt, walletOpt]));
      expect(store.writes, 0);
    });

    test('writes when a name or the order changed', () async {
      final out = await syncTillMethods(
        store,
        companyId: 'co_1',
        cached: const [cashOpt, walletOpt],
        fetch: answer([
          method('01JPM', 'OVO', sortOrder: 1),
          method('CASH', 'Tunai', sortOrder: 2),
        ]),
      );

      expect(
        out,
        equals(const [TenderMethodOption(code: '01JPM', name: 'OVO'), cashOpt]),
      );
      expect(store.writes, 1);
    });

    // A server without the endpoint (an older version: 404), or no network at all: the
    // cashier keeps paying with the last list, never blocked by the failure.
    test('keeps the stored list when the server cannot answer', () async {
      final out = await syncTillMethods(
        store,
        companyId: 'co_1',
        cached: const [walletOpt],
        fetch: offline,
      );

      expect(out, equals(const [walletOpt]));
      expect(fetches, 1);
      expect(store.writes, 0);
    });

    test('answers nothing when the server cannot answer and nothing was stored',
        () async {
      final out = await syncTillMethods(
        store,
        companyId: 'co_1',
        cached: null,
        fetch: offline,
      );

      expect(out, isNull);
      expect(store.writes, 0);
    });

    test('keeps an empty answer as an empty list, not as nothing', () async {
      final out = await syncTillMethods(
        store,
        companyId: 'co_1',
        cached: null,
        fetch: answer(const []),
      );

      expect(out, isEmpty);
      expect(await store.read('co_1'), isEmpty);
    });

    // The till that asked may be gone (a device reset cleared the cache meanwhile): a slow
    // answer must not put a tenant's methods back on a released tablet.
    test('writes nothing once the till that asked is gone', () async {
      final out = await syncTillMethods(
        store,
        companyId: 'co_1',
        cached: null,
        fetch: answer([method('CASH', 'Tunai')]),
        stillWanted: () => false,
      );

      expect(out, equals(const [cashOpt]));
      expect(store.writes, 0);
    });

    test('a store that cannot write still answers the fresh list', () async {
      store.failWrite = true;

      final out = await syncTillMethods(
        store,
        companyId: 'co_1',
        cached: null,
        fetch: answer([method('CASH', 'Tunai')]),
      );

      expect(out, equals(const [cashOpt]));
    });
  });
}
