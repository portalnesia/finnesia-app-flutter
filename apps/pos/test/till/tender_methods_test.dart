/*
 * Copyright (c) Portalnesia - All Rights Reserved
 * Unauthorized copying of this file, via any medium is strictly prohibited
 * Proprietary and confidential
 * Written by Putu Aditya <aditya@portalnesia.com>
 */

import 'dart:async';

import 'package:flutter_test/flutter_test.dart';
import 'package:pn_pos/src/pos_payment_method_cache_fake.dart';
import 'package:pn_pos/src/pos_tender.dart';
import 'package:pn_types/src/api/api_error.dart';
import 'package:pn_types/src/master_data.dart';
import 'package:pos/till/tender_methods.dart';

// The till's payment methods: the stored list at once, then the server's, kept for the next
// start. The rules are `syncTillMethods`'s (`pn_pos`); this is when they run and what the
// screens read meanwhile.

const cash = TenderMethodOption(code: 'CASH', name: 'Tunai');
const wallet = TenderMethodOption(code: '01JPM', name: 'Dompet Toko');

const walletMethod = PaymentMethod(
  id: '01JPM',
  code: '01JPM',
  name: 'Dompet Toko',
  sortOrder: 2,
);
const cashMethod = PaymentMethod(
  id: 'c',
  code: 'CASH',
  name: 'Tunai',
  isBuiltin: true,
  sortOrder: 1,
);

void main() {
  late FakePaymentMethodCacheStore store;
  var fetches = 0;

  setUp(() {
    store = FakePaymentMethodCacheStore();
    fetches = 0;
  });

  TenderMethods methods(
    Future<List<PaymentMethod>> Function() fetch, {
    String companyId = 'co_1',
    bool withStore = true,
  }) {
    final m = TenderMethods(
      store: withStore ? store : null,
      companyId: companyId,
      fetch: () {
        fetches++;
        return fetch();
      },
    );
    addTearDown(m.dispose);
    return m;
  }

  // The till's refresh says which lists it could not read again; the methods are one of them.
  group('the last failure', () {
    test('is why the last load kept the stored list', () async {
      await store.write('co_1', const [cash]);
      final m = methods(() async => throw ApiError('down', status: 503));

      await m.load();

      expect(m.lastFailure, isA<ApiError>());
      expect(m.options, const [cash]);
    });

    test('is cleared by a load that gets through', () async {
      var fail = true;
      final m = methods(() async {
        if (fail) throw ApiError('down', status: 503);
        return const [cashMethod];
      });
      await m.load();

      fail = false;
      await m.load();

      expect(m.lastFailure, isNull);
    });

    test('a server without the list (404) is not a failure', () async {
      final m = methods(() async => throw ApiError('none', status: 404));

      await m.load();

      expect(m.lastFailure, isNull);
    });
  });

  test('knows no list before it has loaded one', () {
    final m = methods(() async => const [cashMethod]);

    expect(m.options, isNull);
    expect(m.names, isEmpty);
  });

  test(
    'loads the server list, in order, and keeps it for the next start',
    () async {
      final m = methods(() async => const [walletMethod, cashMethod]);

      await m.load();

      expect(m.options, const [cash, wallet]);
      expect(m.names, {'CASH': 'Tunai', '01JPM': 'Dompet Toko'});
      expect(await store.read('co_1'), const [cash, wallet]);
    },
  );

  // The cashier sees the stored buttons at once, not after the network has had its say.
  test('shows the stored list while the server is still answering', () async {
    await store.write('co_1', const [wallet]);
    final answer = Completer<List<PaymentMethod>>();
    final m = methods(() => answer.future);
    final seen = <List<TenderMethodOption>?>[];
    m.addListener(() => seen.add(m.options));

    final loading = m.load();
    await pumpEventQueue();

    expect(m.options, const [wallet]);
    answer.complete(const [cashMethod, walletMethod]);
    await loading;

    expect(m.options, const [cash, wallet]);
    expect(seen, [
      const [wallet],
      const [cash, wallet],
    ]);
  });

  test(
    'keeps the stored list when the server is too old for the list',
    () async {
      await store.write('co_1', const [wallet]);
      final m = methods(() async => throw ApiError('Not Found', status: 404));

      await m.load();

      expect(m.options, const [wallet]);
    },
  );

  test('stays without a list when offline and nothing was stored', () async {
    final m = methods(() async => throw StateError('offline'));

    await m.load();

    expect(m.options, isNull);
  });

  test('asks once for two loads at the same time', () async {
    final answer = Completer<List<PaymentMethod>>();
    final m = methods(() => answer.future);

    final a = m.load();
    final b = m.load();
    answer.complete(const [cashMethod]);
    await Future.wait([a, b]);

    expect(fetches, 1);
  });

  // A test that boots the app without a store, and a till not paired to a company, ask
  // nothing: the fake transport would answer this with a reply meant for another request.
  test('asks nothing without a store or a company', () async {
    await methods(() async => const [cashMethod], withStore: false).load();
    await methods(() async => const [cashMethod], companyId: '').load();

    expect(fetches, 0);
  });

  test(
    'a slow answer after the till is gone is neither shown nor stored',
    () async {
      final answer = Completer<List<PaymentMethod>>();
      final m = TenderMethods(
        store: store,
        companyId: 'co_1',
        fetch: () => answer.future,
      );

      final loading = m.load();
      await pumpEventQueue();
      m.dispose();
      answer.complete(const [cashMethod]);
      await loading;

      expect(await store.read('co_1'), isNull);
    },
  );
}
