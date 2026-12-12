/*
 * Copyright (c) Portalnesia - All Rights Reserved
 * Unauthorized copying of this file, via any medium is strictly prohibited
 * Proprietary and confidential
 * Written by Putu Aditya <aditya@portalnesia.com>
 */

import 'package:pn_pos/src/pos_serial.dart';
import 'package:pn_pos/src/pos_serial_cache.dart';
import 'package:pn_pos/src/pos_serial_cache_fake.dart';
import 'package:pn_types/src/pos_serial.dart';
import 'package:test/test.dart';

// Ported from the pure part of
// `finnesia-monorepo/apps/web/src/components/pos/use-pos-serial-sync.test.ts`. The web keeps the
// list in `localStorage`; here it goes through the `SerialCacheStore` port, so the store is the
// first argument and every read is `async`. Cases marked "New" cover what only the Flutter side
// has: the `required` setting kept with the list, and the store that fails.

POSSerialNumber num_(
  String id,
  String number, {
  String productId = 'phone',
  SerialTracking? kind = SerialTracking.unique,
  num quantity = 1,
  String? expiryDate,
}) =>
    POSSerialNumber(
      serialNumberId: id,
      productId: productId,
      number: number,
      kind: kind,
      quantity: quantity,
      expiryDate: expiryDate,
    );

POSSerialSyncResponse answer({
  bool enabled = true,
  List<POSSerialNumber> serialNumbers = const [],
  List<String> removedIds = const [],
  String warehouseId = 'w1',
  List<POSSerialProduct> products = const [],
  List<POSSerialBundle> bundles = const [],
}) =>
    POSSerialSyncResponse(
      enabled: enabled,
      serialNumbers: serialNumbers,
      removedIds: removedIds,
      warehouseId: warehouseId,
      products: products,
      bundles: bundles,
      syncedAt: '2026-12-09T10:00:00Z',
    );

void main() {
  group('applySerialSync', () {
    test('takes a full read as the whole list', () {
      final cache = applySerialSync(
        null,
        answer(serialNumbers: [num_('s1', 'A1')]),
        delta: false,
      );
      expect(
        cache,
        SerialCache(
          numbers: [num_('s1', 'A1')],
          syncedAt: '2026-12-09T10:00:00Z',
          warehouseId: 'w1',
          products: const [],
          bundles: const [],
        ),
      );
    });

    test(
        'lays a delta over the cache: changed numbers replaced, run-out ones gone',
        () {
      final before = SerialCache(
        numbers: [
          num_('s1', 'A1'),
          num_('s2', 'A2'),
          num_('s3', 'L1', kind: SerialTracking.batch, quantity: 5),
        ],
        syncedAt: 'old',
      );
      final cache = applySerialSync(
        before,
        answer(
          serialNumbers: [
            num_('s3', 'L1', kind: SerialTracking.batch, quantity: 2),
            num_('s4', 'A4'),
          ],
          removedIds: ['s1'],
        ),
        delta: true,
      )!;
      expect(
        [for (final n in cache.numbers) (n.serialNumberId, n.quantity)],
        [('s2', 1), ('s3', 2), ('s4', 1)],
      );
      expect(cache.syncedAt, '2026-12-09T10:00:00Z');
    });

    test(
        'keeps the products and bundles of the latest answer whole, a delta too',
        () {
      const products = [
        POSSerialProduct(
          productId: 'phone',
          serialTracking: SerialTracking.unique,
        ),
      ];
      const bundles = [
        POSSerialBundle(
          productId: 'paket',
          components: [
            POSSerialBundleComponent(
              productId: 'phone',
              name: 'HP',
              serialTracking: SerialTracking.unique,
              quantity: 1,
            ),
          ],
        ),
      ];
      final first = applySerialSync(
        null,
        answer(products: products, bundles: bundles),
        delta: false,
      );
      expect(first!.products, products);
      expect(first.bundles, bundles);
      final next = applySerialSync(first, answer(), delta: true);
      expect(next!.products, isEmpty);
      expect(next.bundles, isEmpty);
    });

    test('empties the cache once the add-on is off', () {
      expect(
        applySerialSync(
          SerialCache(numbers: [num_('s1', 'A1')], syncedAt: 'x'),
          answer(enabled: false),
          delta: true,
        ),
        isNull,
      );
    });

    // New: L0 reads a kind this build does not know as null; such a number cannot be sold right,
    // so the till does not keep it.
    test('drops a number of a kind this build does not know', () {
      final cache = applySerialSync(
        null,
        answer(serialNumbers: [num_('s1', 'A1'), num_('s2', 'X', kind: null)]),
        delta: false,
      );
      expect([for (final n in cache!.numbers) n.number], ['A1']);
    });

    // New: an answer without its warehouse (an older server) is "unknown", not "".
    test('keeps no warehouse for an answer that does not name one', () {
      final cache =
          applySerialSync(null, answer(warehouseId: ''), delta: false);
      expect(cache!.warehouseId, isNull);
    });
  });

  group('runSerialSync', () {
    test(
        'reads everything the first time, then only what changed since the last answer',
        () async {
      final store = FakeSerialCacheStore();
      final asked = <String?>[];
      Future<POSSerialSyncResponse> fetcher(String? since) async {
        asked.add(since);
        return answer(serialNumbers: since == null ? [num_('s1', 'A1')] : []);
      }

      await runSerialSync(store,
          companyId: 'c1', outletId: 'o1', warehouseId: 'w1', fetch: fetcher);
      await runSerialSync(store,
          companyId: 'c1', outletId: 'o1', warehouseId: 'w1', fetch: fetcher);
      expect(asked, [null, '2026-12-09T10:00:00Z']);
      expect((await readSerialCache(store, 'c1', 'o1'))!.numbers,
          [num_('s1', 'A1')]);
    });

    test('removes the stored list when the server says the add-on is off',
        () async {
      final store = FakeSerialCacheStore();
      await runSerialSync(store,
          companyId: 'c1',
          outletId: 'o1',
          warehouseId: 'w1',
          fetch: (_) async => answer(serialNumbers: [num_('s1', 'A1')]));
      await runSerialSync(store,
          companyId: 'c1',
          outletId: 'o1',
          warehouseId: 'w1',
          fetch: (_) async => answer(enabled: false));
      expect(await readSerialCache(store, 'c1', 'o1'), isNull);
      expect(await store.read('c1', 'o1'), isNull);
    });

    test('keeps the stored list when the read fails', () async {
      final store = FakeSerialCacheStore();
      await runSerialSync(store,
          companyId: 'c1',
          outletId: 'o1',
          warehouseId: 'w1',
          fetch: (_) async => answer(serialNumbers: [num_('s1', 'A1')]));
      await expectLater(
        runSerialSync(store,
            companyId: 'c1',
            outletId: 'o1',
            warehouseId: 'w1',
            fetch: (_) async => throw const FormatException('offline')),
        throwsA(isA<FormatException>()),
      );
      expect((await readSerialCache(store, 'c1', 'o1'))!.numbers, hasLength(1));
    });

    // New: the "required" setting (§16.3): read again on every run, the last answer kept with the
    // list, a failed read keeps the value before it.
    test(
        'keeps the required setting with the list, the old value when it cannot be read',
        () async {
      final store = FakeSerialCacheStore();
      Future<POSSerialSyncResponse> fetch(String? _) async => answer();
      var cache = await runSerialSync(store,
          companyId: 'c1', outletId: 'o1', warehouseId: 'w1', fetch: fetch);
      expect(cache!.required, isNull);
      expect(serialNumbersRequired(cache), isFalse);

      cache = await runSerialSync(store,
          companyId: 'c1',
          outletId: 'o1',
          warehouseId: 'w1',
          fetch: fetch,
          fetchRequired: () async => true);
      expect(cache!.required, isTrue);
      expect(serialNumbersRequired(cache), isTrue);

      cache = await runSerialSync(store,
          companyId: 'c1',
          outletId: 'o1',
          warehouseId: 'w1',
          fetch: fetch,
          fetchRequired: () async => throw const FormatException('offline'));
      expect(cache!.required, isTrue);
      expect((await store.read('c1', 'o1'))!.required, isTrue);

      cache = await runSerialSync(store,
          companyId: 'c1',
          outletId: 'o1',
          warehouseId: 'w1',
          fetch: fetch,
          fetchRequired: () async => false);
      expect(serialNumbersRequired(cache), isFalse);
      // No list (add-on off, never synced): nothing is required.
      expect(serialNumbersRequired(null), isFalse);
    });

    // New: the sibling's guard against a slow answer landing on a released tablet.
    test('writes nothing once the till that asked is gone', () async {
      final store = FakeSerialCacheStore();
      final cache = await runSerialSync(store,
          companyId: 'c1',
          outletId: 'o1',
          warehouseId: 'w1',
          fetch: (_) async => answer(serialNumbers: [num_('s1', 'A1')]),
          stillWanted: () => false);
      expect(cache!.numbers, hasLength(1));
      expect(store.writes, 0);
    });
  });

  group('the warehouse of the shift', () {
    test(
        'names the outlet and, once the shift is known, its warehouse on every read',
        () {
      expect(
          serialPlace('o1', 'w1'), {'outlet_id': 'o1', 'warehouse_id': 'w1'});
      expect(serialPlace('o1', null), {'outlet_id': 'o1'});
      expect(serialPlace('o1', ''), {'outlet_id': 'o1'});
    });

    test('drops a list of another warehouse and reads the new one whole',
        () async {
      final store = FakeSerialCacheStore();
      final asked = <(String, String?)>[];
      Future<POSSerialSyncResponse> Function(String?) fetcher(String wh) =>
          (since) async {
            asked.add((wh, since));
            return answer(
              warehouseId: wh,
              serialNumbers: [
                num_(wh == 'w1' ? 's1' : 's2', wh == 'w1' ? 'A1' : 'B1')
              ],
            );
          };
      await runSerialSync(store,
          companyId: 'c1',
          outletId: 'o1',
          warehouseId: 'w1',
          fetch: fetcher('w1'));
      // The shift now sells from w2: the w1 list is not offered and the read is not a delta.
      expect(await readSerialCache(store, 'c1', 'o1', 'w2'), isNull);
      await runSerialSync(store,
          companyId: 'c1',
          outletId: 'o1',
          warehouseId: 'w2',
          fetch: fetcher('w2'));
      expect(asked, [('w1', null), ('w2', null)]);
      expect(
        [
          for (final n
              in (await readSerialCache(store, 'c1', 'o1', 'w2'))!.numbers)
            n.number
        ],
        ['B1'],
      );
    });

    test(
        'keeps the list while the shift (and so its warehouse) is not known yet',
        () async {
      final store = FakeSerialCacheStore();
      await runSerialSync(store,
          companyId: 'c1',
          outletId: 'o1',
          warehouseId: 'w1',
          fetch: (_) async => answer(serialNumbers: [num_('s1', 'A1')]));
      expect((await readSerialCache(store, 'c1', 'o1'))!.numbers, hasLength(1));
      expect((await readSerialCache(store, 'c1', 'o1', 'w1'))!.numbers,
          hasLength(1));
    });

    // New: a store that cannot be read is an empty cache, not a crash (sibling contract).
    test('reads an unreadable store as no list', () async {
      final store = FakeSerialCacheStore()..failRead = true;
      expect(await readSerialCache(store, 'c1', 'o1'), isNull);
    });
  });

  group('reading the cache', () {
    final numbers = [
      num_('s1', 'IMEI-1'),
      num_('s2', 'LOT-A',
          productId: 'milk',
          kind: SerialTracking.batch,
          quantity: 4,
          expiryDate: '2027-01-31'),
      num_('s3', 'LOT-B',
          productId: 'milk', kind: SerialTracking.batch, quantity: 2),
    ];

    test('finds a scanned number whatever its case and the spaces around it',
        () {
      expect(findCachedSerial(numbers, '  imei-1 '), [numbers[0]]);
      expect(findCachedSerial(numbers, 'nope'), isEmpty);
    });

    test('gives the lots of a product as the cart takes them', () {
      expect(cachedLotsOf(numbers, 'milk'), const [
        CartSerial(
          number: 'LOT-A',
          quantity: 4,
          expiryDate: '2027-01-31',
          serialNumberId: 's2',
        ),
        CartSerial(number: 'LOT-B', quantity: 2, serialNumberId: 's3'),
      ]);
    });
  });
}
