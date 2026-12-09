/*
 * Copyright (c) Portalnesia - All Rights Reserved
 * Unauthorized copying of this file, via any medium is strictly prohibited
 * Proprietary and confidential
 * Written by Putu Aditya <aditya@portalnesia.com>
 */

import 'package:pn_pos/src/pos_pricing_cache.dart';
import 'package:pn_pos/src/pos_pricing_cache_fake.dart';
import 'package:pn_types/src/pos_promotion.dart';
import 'package:test/test.dart';

const promos = POSPromotionSyncResponse(
  enabled: true,
  branchId: 'br_1',
  outletId: 'out_1',
  promotions: [POSPromotionRule(id: 'prm_1')],
);
const prices = POSPriceAdjustmentSyncResponse(
  enabled: true,
  generalCategoryId: 'umum',
);
const off = POSPromotionSyncResponse();
const pricesOff = POSPriceAdjustmentSyncResponse();

Future<PricingSnapshot> sync(
  FakePricingCacheStore store, {
  Future<POSPromotionSyncResponse> Function()? promotions,
  Future<POSPriceAdjustmentSyncResponse> Function()? priceAdjustments,
  String outletId = 'out_1',
}) =>
    syncPricing(
      store,
      companyId: 'co_1',
      outletId: outletId,
      fetchPromotions: promotions ?? () async => promos,
      fetchPriceAdjustments: priceAdjustments ?? () async => prices,
    );

Future<Never> offline() async => throw Exception('no network');

void main() {
  late FakePricingCacheStore store;
  setUp(() => store = FakePricingCacheStore());

  test(
      'keeps what the server answered, and caches it for the company and outlet',
      () async {
    final snap = await sync(store);
    expect(snap.promotions, promos);
    expect(snap.priceAdjustments, prices);
    expect(await store.read('co_1', 'out_1'), snap);
    expect(await store.read('co_1', 'out_2'), const PricingSnapshot());
  });

  test('falls back to the last cached answer while offline', () async {
    await sync(store);
    final snap = await sync(
      store,
      promotions: offline,
      priceAdjustments: offline,
    );
    expect(snap.promotions, promos);
    expect(snap.priceAdjustments, prices);
  });

  test('has nothing offline when nothing was ever synced', () async {
    final snap = await sync(
      store,
      promotions: offline,
      priceAdjustments: offline,
    );
    expect(snap, const PricingSnapshot());
  });

  test('drops the cache of an add-on that was switched off', () async {
    await sync(store);
    final snap = await sync(
      store,
      promotions: () async => off,
      priceAdjustments: () async => pricesOff,
    );
    expect(snap, const PricingSnapshot());
    expect(await store.read('co_1', 'out_1'), const PricingSnapshot());
  });

  test('keeps each half on its own: one failing does not lose the other',
      () async {
    await sync(store);
    final snap = await sync(
      store,
      promotions: () async => off,
      priceAdjustments: offline,
    );
    expect(snap.promotions, isNull);
    expect(snap.priceAdjustments, prices);
  });

  test('still answers when the cache cannot be written', () async {
    store.failWrite = true;
    final snap = await sync(store);
    expect(snap.promotions, promos);
  });

  test(
      'writes nothing when the answer is no longer wanted by the time it '
      'arrives (a device reset cleared the cache meanwhile)', () async {
    final snap = await syncPricing(
      store,
      companyId: 'co_1',
      outletId: 'out_1',
      fetchPromotions: () async => promos,
      fetchPriceAdjustments: () async => prices,
      stillWanted: () => false,
    );
    expect(snap.promotions, promos);
    expect(store.writes, 0);
    expect(await store.read('co_1', 'out_1'), const PricingSnapshot());
  });
}
