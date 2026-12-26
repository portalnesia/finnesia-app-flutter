/*
 * Copyright (c) Portalnesia - All Rights Reserved
 * Unauthorized copying of this file, via any medium is strictly prohibited
 * Proprietary and confidential
 * Written by Putu Aditya <aditya@portalnesia.com>
 */

import 'dart:io';

import 'package:flutter_test/flutter_test.dart';
import 'package:pn_pos/src/pos_pricing_cache.dart';
import 'package:pn_types/src/pos_promotion.dart';
import 'package:pos/native/db/app_database.dart';
import 'package:pos/native/hold/hold_sqlite.dart';
import 'package:pos/native/pricing/pricing_cache_sqlite.dart';
import 'package:sqflite_common_ffi/sqflite_ffi.dart';

// The real `PricingCacheStore` against SQLite in memory (`.claude/rules/testing.md` §2.1).

const snap = PricingSnapshot(
  promotions: POSPromotionSyncResponse(
    enabled: true,
    outletId: 'out_1',
    promotions: [
      POSPromotionRule(
        id: 'prm_1',
        name: 'Hemat',
        formula: '10',
        schedule: POSPromotionSchedule(daysOfWeek: [1, 2]),
      ),
    ],
  ),
  priceAdjustments: POSPriceAdjustmentSyncResponse(
    enabled: true,
    generalCategoryId: 'umum',
    salesCategories: [POSSalesCategoryItem(id: 'umum', name: 'Umum')],
    priceRows: [POSPriceCandidate(productId: 'p1', price: 9000, minQty: 5)],
  ),
);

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
  test('a snapshot comes back as it went in, per company and outlet', () async {
    final db = await memoryDb();
    final store = SqlitePricingCacheStore(() async => db);
    await store.write('co_1', 'out_1', snap);
    expect(await store.read('co_1', 'out_1'), snap);
    expect(await store.read('co_1', 'out_2'), const PricingSnapshot());
    expect(await store.read('co_2', 'out_1'), const PricingSnapshot());
  });

  test(
    'writing again replaces, and an empty snapshot removes the row',
    () async {
      final db = await memoryDb();
      final store = SqlitePricingCacheStore(() async => db);
      await store.write('co_1', 'out_1', snap);
      await store.write(
        'co_1',
        'out_1',
        PricingSnapshot(promotions: snap.promotions),
      );
      expect(
        await store.read('co_1', 'out_1'),
        PricingSnapshot(promotions: snap.promotions),
      );
      await store.write('co_1', 'out_1', const PricingSnapshot());
      expect(await db.query('pricing_cache'), isEmpty);
    },
  );

  test(
    'a database that cannot be opened reads as empty and swallows writes',
    () async {
      final store = SqlitePricingCacheStore(
        () async => throw StateError('locked'),
      );
      await store.write('co_1', 'out_1', snap);
      expect(await store.read('co_1', 'out_1'), const PricingSnapshot());
    },
  );

  // Review 11: a device reset takes every company's and outlet's cache.
  test('clearAll removes every row', () async {
    final db = await memoryDb();
    final store = SqlitePricingCacheStore(() async => db);
    await store.write('co_1', 'out_1', snap);
    await store.write('co_2', 'out_9', snap);

    await store.clearAll();

    expect(await db.query('pricing_cache'), isEmpty);
  });

  test('a row that is not JSON reads as empty', () async {
    final db = await memoryDb();
    await db.insert('pricing_cache', {
      'company_id': 'co_1',
      'outlet_id': 'out_1',
      'promotions': '{broken',
      'price_adjustments': null,
    });
    final store = SqlitePricingCacheStore(() async => db);
    expect(await store.read('co_1', 'out_1'), const PricingSnapshot());
  });

  // `plan/saluran-penjualan` SPEC §A.9: the till prices offline from this copy, so the channels,
  // the outlet's default, a row's channel and a promotion's channel list must survive it.
  test('a snapshot with sales channels comes back whole', () async {
    final db = await memoryDb();
    final store = SqlitePricingCacheStore(() async => db);
    const withChannels = PricingSnapshot(
      promotions: POSPromotionSyncResponse(
        enabled: true,
        outletId: 'out_1',
        promotions: [
          POSPromotionRule(
            id: 'prm_go',
            name: 'GoFood hemat',
            formula: '10',
            schedule: POSPromotionSchedule(
              channelPos: true,
              salesChannelIds: ['ch_gofood', 'ch_grab'],
            ),
          ),
        ],
      ),
      priceAdjustments: POSPriceAdjustmentSyncResponse(
        enabled: true,
        generalCategoryId: 'umum',
        salesChannels: [
          POSSalesChannelItem(
            id: 'ch_direct',
            name: 'Langsung',
            isSystem: true,
          ),
          POSSalesChannelItem(id: 'ch_gofood', name: 'GoFood'),
        ],
        defaultSalesChannelId: 'ch_gofood',
        priceRows: [
          POSPriceCandidate(
            productId: 'p1',
            price: 12000,
            salesChannelId: 'ch_gofood',
          ),
          POSPriceCandidate(productId: 'p1', price: 9000),
        ],
      ),
    );

    await store.write('co_1', 'out_1', withChannels);

    final back = await store.read('co_1', 'out_1');
    expect(back, withChannels);
    final adjustments = back.priceAdjustments!;
    expect(adjustments.defaultSalesChannelId, 'ch_gofood');
    expect(adjustments.salesChannels.map((c) => c.isSystem), [true, false]);
    expect(adjustments.priceRows.map((r) => r.salesChannelId), [
      'ch_gofood',
      null,
    ]);
    expect(back.promotions!.promotions.single.schedule.salesChannelIds, [
      'ch_gofood',
      'ch_grab',
    ]);
  });

  test('a copy kept before sales channels reads without any', () async {
    final db = await memoryDb();
    await db.insert('pricing_cache', {
      'company_id': 'co_1',
      'outlet_id': 'out_1',
      'promotions':
          '{"enabled":true,"promotions":[{"id":"prm_1","name":"Hemat","formula":"10",'
          '"schedule":{"channel_pos":true}}]}',
      'price_adjustments':
          '{"enabled":true,"general_category_id":"umum",'
          '"price_rows":[{"product_id":"p1","price":9000}]}',
    });
    final store = SqlitePricingCacheStore(() async => db);

    final back = await store.read('co_1', 'out_1');

    final adjustments = back.priceAdjustments!;
    expect(adjustments.salesChannels, isEmpty);
    expect(adjustments.defaultSalesChannelId, '');
    expect(adjustments.priceRows.single.salesChannelId, isNull);
    expect(
      back.promotions!.promotions.single.schedule.salesChannelIds,
      isEmpty,
    );
  });

  test('a version 1 file is upgraded: its baskets stay and the cache table is added', () async {
    final dir = await Directory.systemTemp.createTemp('pricing_upgrade');
    addTearDown(() => dir.delete(recursive: true));
    sqfliteFfiInit();
    final before = await databaseFactoryFfi.openDatabase(
      '${dir.path}/finnesia_pos.db',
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

    final after = await openAppDatabase(
      factory: databaseFactoryFfi,
      supportDirectory: () async => dir,
    );
    addTearDown(after.close);

    expect(await after.getVersion(), 8);
    expect(await after.query('held_orders'), hasLength(1));
    final store = SqlitePricingCacheStore(() async => after);
    await store.write('co_1', 'out_1', snap);
    expect(await store.read('co_1', 'out_1'), snap);
  });
}
