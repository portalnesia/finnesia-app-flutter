/*
 * Copyright (c) Portalnesia - All Rights Reserved
 * Unauthorized copying of this file, via any medium is strictly prohibited
 * Proprietary and confidential
 * Written by Putu Aditya <aditya@portalnesia.com>
 */

import 'package:flutter_test/flutter_test.dart';
import 'package:pn_pos/src/pos_addon.dart';
import 'package:pn_pos/src/pos_bundle_serial.dart';
import 'package:pn_pos/src/pos_cart.dart';
import 'package:pn_pos/src/pos_hold.dart';
import 'package:pn_pos/src/pos_serial.dart';
import 'package:pn_types/src/addon.dart';
import 'package:pn_types/src/category.dart';
import 'package:pn_pos/src/price_resolver.dart';
import 'package:pn_types/src/pos_promotion.dart';
import 'package:pn_types/src/pos_serial.dart';
import 'package:pn_types/src/product.dart';
import 'package:pos/native/db/app_database.dart';
import 'package:pos/native/hold/hold_sqlite.dart';
import 'package:sqflite_common_ffi/sqflite_ffi.dart';

import '../../support/menu_options.dart';

// The real `HoldOrderStore`, against the real engine: SQLite in memory (`sqflite_common_ffi`), so
// the SQL is actually run: the constraints, the transaction, the order. A store faked in memory
// never executes one line of it (`.claude/rules/testing.md` §2.1).
//
// The contract is the port's (`pn_pos/pos_hold_store.dart`): an unreadable store looks empty and a
// failed write is swallowed, because a parked basket must never interrupt a sale in progress.

const kopi = Product(
  id: 'p1',
  name: 'Kopi Susu',
  sku: 'KS-1',
  unitId: 'u1',
  sellPrice: 15000,
  type: ProductType.inventory,
  isActive: true,
);

HeldOrder order(
  String id, {
  String? cashierId,
  String outletId = 'out_1',
  String heldAt = '2026-09-21T03:00:00.000Z',
  List<CartLine>? lines,
}) => HeldOrder(
  id: id,
  label: 'Meja $id',
  outletId: outletId,
  headerDiscount: 0,
  lines: lines ?? [const CartLine(id: 'l1', product: kopi, qty: 2)],
  heldAt: heldAt,
  cashierId: cashierId,
);

Future<SqliteHoldOrderStore> store() async {
  sqfliteFfiInit();
  final db = await openAppDatabase(
    factory: databaseFactoryFfi,
    path: inMemoryDatabasePath,
  );
  addTearDown(db.close);
  return SqliteHoldOrderStore(() async => db);
}

void main() {
  group('what is kept', () {
    test('an order comes back as it went in, with its goods and every '
        'optional field', () async {
      final s = await store();
      final full = HeldOrder(
        id: 'h1',
        label: 'Meja 4',
        outletId: 'out_1',
        customerId: 'c1',
        customerMemo: 'Alergi kacang',
        tableNumber: '4',
        queueNumber: 'A-7',
        headerDiscount: 2500.5,
        lines: [
          const CartLine(id: 'l1', product: kopi, qty: 2, discountPercent: 10),
          const CartLine(
            id: 'l2',
            product: kopi,
            qty: 1.5,
            discountAmount: 500,
          ),
        ],
        heldAt: '2026-09-21T03:00:00.000Z',
        cashierId: 'usr_a',
      );

      await s.writeAll([full]);

      expect(await s.readAll(), [full]);
    });

    test('clears the closing cashier and legacy baskets from SQLite', () async {
      final s = await store();
      await s.writeAll([
        order('mine', cashierId: 'usr_a'),
        order('other', cashierId: 'usr_b'),
        order('legacy'),
      ]);

      await clearHeldOrders(s, 'out_1', cashierId: 'usr_a');

      expect((await s.readAll()).map((order) => order.id), ['other']);
    });

    test('a new database has nothing held', () async {
      final s = await store();

      expect(await s.readAll(), isEmpty);
    });

    test('keeps the order it was given, also for equal timestamps: the list '
        'orders ties by insertion', () async {
      final s = await store();
      final same = '2026-09-21T03:00:00.000Z';

      await s.writeAll([
        order('c', heldAt: same),
        order('a', heldAt: same),
        order('b', heldAt: same),
      ]);

      expect((await s.readAll()).map((o) => o.id), ['c', 'a', 'b']);
    });

    test('writing replaces the whole list, it does not add to it', () async {
      final s = await store();
      await s.writeAll([order('a'), order('b')]);

      await s.writeAll([order('b'), order('c')]);

      expect((await s.readAll()).map((o) => o.id), ['b', 'c']);
    });

    test('writing nothing empties it', () async {
      final s = await store();
      await s.writeAll([order('a')]);

      await s.writeAll([]);

      expect(await s.readAll(), isEmpty);
    });

    test('holds the baskets of several outlets side by side', () async {
      final s = await store();

      await s.writeAll([order('a'), order('b', outletId: 'out_2')]);

      expect((await s.readAll()).map((o) => (o.id, o.outletId)), [
        ('a', 'out_1'),
        ('b', 'out_2'),
      ]);
    });

    test('a product keeps its category and the parent of it: the kitchen '
        'ticket groups on that', () async {
      final s = await store();
      final withCategory = order(
        'a',
        lines: [
          CartLine(
            id: 'l1',
            product: kopi.copyWith(
              category: const Category(
                id: 'c2',
                name: 'Kopi',
                parentId: 'c1',
                parent: Category(id: 'c1', name: 'Minuman'),
              ),
            ),
            qty: 1,
          ),
        ],
      );

      await s.writeAll([withCategory]);

      expect(await s.readAll(), [withCategory]);
    });
  });

  group('serial and production numbers', () {
    const phone = Product(
      id: 'p2',
      name: 'Ponsel',
      unitId: 'u1',
      sellPrice: 2000000,
      type: ProductType.inventory,
      serialTracking: SerialTracking.unique,
    );
    const bundle = Product(
      id: 'b1',
      name: 'Paket Ponsel',
      unitId: 'u1',
      sellPrice: 2500000,
      type: ProductType.bundle,
    );

    test('the numbers of a line come back with it', () async {
      final s = await store();
      final held = order(
        'a',
        lines: [
          const CartLine(
            id: 'l1',
            product: phone,
            qty: 2,
            serials: [
              CartSerial(number: '356938035643809', serialNumberId: 'sn_1'),
              CartSerial(number: '356938035643817', unseen: true),
            ],
          ),
          const CartLine(
            id: 'l2',
            product: kopi,
            qty: 5,
            serials: [
              CartSerial(
                number: 'LOT-7',
                quantity: 2.5,
                expiryDate: '2027-03-01',
              ),
            ],
          ),
        ],
      );

      await s.writeAll([held]);

      final back = (await s.readAll()).single;
      expect(back, held);
      expect(back.lines[0].serials?.map((n) => n.number), [
        '356938035643809',
        '356938035643817',
      ]);
      expect(back.lines[0].serials?.last.unseen, true);
      expect(back.lines[1].serials?.single.quantity, 2.5);
    });

    test(
      'a numbered bundle keeps its parts and the numbers of each part',
      () async {
        final s = await store();
        final held = order(
          'a',
          lines: [
            const CartLine(
              id: 'l1',
              product: bundle,
              qty: 1,
              bundleComponents: [
                BundleSerialComponent(
                  productId: 'p2',
                  name: 'Ponsel',
                  tracking: SerialTracking.unique,
                  perUnit: 1,
                ),
                BundleSerialComponent(
                  productId: 'p3',
                  name: 'Susu',
                  tracking: SerialTracking.batch,
                  perUnit: 2,
                ),
              ],
              componentSerials: {
                'p2': [CartSerial(number: '356938035643809')],
                'p3': [CartSerial(number: 'LOT-7', quantity: 2)],
              },
            ),
          ],
        );

        await s.writeAll([held]);

        final line = (await s.readAll()).single.lines.single;
        expect(line, held.lines.single);
        expect(line.bundleComponents?.map((c) => c.productId), ['p2', 'p3']);
        expect(line.componentSerials?['p3']?.single.quantity, 2);
      },
    );

    test(
      'a line with an empty list of numbers keeps it empty, not null',
      () async {
        final s = await store();
        final held = order(
          'a',
          lines: [
            const CartLine(id: 'l1', product: phone, qty: 1, serials: []),
          ],
        );

        await s.writeAll([held]);

        expect((await s.readAll()).single.lines.single.serials, isEmpty);
      },
    );

    test('a basket held before numbers existed reads with none', () async {
      final sqlite = await _database();
      final s = SqliteHoldOrderStore(() async => sqlite);
      await sqlite.insert('held_orders', {
        'id': 'old',
        'label': 'Meja 1',
        'outlet_id': 'out_1',
        'header_discount': 0,
        'held_at': '2026-09-21T03:00:00.000Z',
        'lines': '{"lines":[{"id":"l1","product":{"id":"p1","name":"Kopi Susu","unit_id":"u1"},"qty":1}]}',
      });

      final line = (await s.readAll()).single.lines.single;

      expect(line.serials, isNull);
      expect(line.bundleComponents, isNull);
      expect(line.componentSerials, isNull);
    });
  });

  group('when the storage misbehaves', () {
    test('a row that cannot be read is left out, and the rest is returned: '
        'one corrupted basket must not take the queue down', () async {
      final sqlite = await _database();
      final s = SqliteHoldOrderStore(() async => sqlite);
      await s.writeAll([order('a'), order('c')]);
      await sqlite.insert('held_orders', {
        'id': 'broken',
        'label': 'x',
        'outlet_id': 'out_1',
        'header_discount': 0,
        'held_at': '2026-09-21T03:00:00.000Z',
        'lines': '{not json',
      });

      expect((await s.readAll()).map((o) => o.id), ['a', 'c']);
    });

    test('an unreadable store looks empty, and does not throw', () async {
      final sqlite = await _database();
      final s = SqliteHoldOrderStore(() async => sqlite);
      await s.writeAll([order('a')]);
      await sqlite.close();

      expect(await s.readAll(), isEmpty);
    });

    test('a failed write is swallowed: it must not interrupt a sale', () async {
      final sqlite = await _database();
      final s = SqliteHoldOrderStore(() async => sqlite);
      await sqlite.close();

      await s.writeAll([order('a')]); // completes; a throw fails the test
    });

    test('a write that fails half way changes nothing: the whole list is '
        'replaced or none of it is', () async {
      final s = await store();
      await s.writeAll([order('a'), order('b')]);

      // Two orders with one id: the second insert violates the primary key.
      await s.writeAll([order('x'), order('x')]);

      expect((await s.readAll()).map((o) => o.id), ['a', 'b']);
    });
  });

  group('menus with add-ons', () {
    test('a menu comes back with its add-ons and text choices', () async {
      final s = await store();
      final lines = addMenuToCart(
        const [],
        pizza,
        picks(eggs: 2, freeTea: true, mild: true),
        2,
      );

      await s.writeAll([order('a', lines: lines)]);

      final back = (await s.readAll()).single;
      expect(back.lines, lines);
      expect(back.lines[1].addon?.fixedPrice, 0);
      expect(back.lines[1].addon?.ticketMode, AddonTicketMode.ownCategory);
      expect(back.lines.first.menuChoices?.single.name, 'Tidak pedas');
    });

    test('a basket held before add-ons reads as plain lines', () async {
      final sqlite = await _database();
      final s = SqliteHoldOrderStore(() async => sqlite);
      await sqlite.insert('held_orders', {
        'id': 'old',
        'label': 'Meja 1',
        'outlet_id': 'out_1',
        'header_discount': 0,
        'held_at': '2026-09-21T03:00:00.000Z',
        'lines': '{"lines":[{"id":"l1","product":{"id":"p1","name":"Kopi Susu","unit_id":"u1"},"qty":3}]}',
      });

      final line = (await s.readAll()).single.lines.single;

      expect(line.qty, 3);
      expect(line.addon, isNull);
      expect(line.menuChoices, isNull);
    });
  });

  group('line notes and the percent bill discount', () {
    test('a line note comes back with its line', () async {
      final s = await store();
      final noted = order(
        'n1',
        lines: [
          const CartLine(id: 'l1', product: kopi, qty: 1, note: 'tidak pedas'),
          const CartLine(id: 'l2', product: kopi, qty: 1),
        ],
      );

      await s.writeAll([noted]);

      final back = (await s.readAll()).single;
      expect(back, noted);
      expect(back.lines.map((l) => l.note), ['tidak pedas', null]);
    });

    test('a percent bill discount comes back as a percent', () async {
      final s = await store();
      final withPercent = order('p1').copyWith(headerDiscountPercent: 12.5);

      await s.writeAll([withPercent]);

      final back = (await s.readAll()).single;
      expect(back.headerDiscountPercent, 12.5);
      expect(back.headerDiscount, 0);
      expect(back, withPercent);
    });

    test('a basket without a percent comes back without one', () async {
      final s = await store();

      await s.writeAll([order('a').copyWith(headerDiscount: 5000)]);

      final back = (await s.readAll()).single;
      expect(back.headerDiscountPercent, isNull);
      expect(back.headerDiscount, 5000);
    });

    test('a row written before notes and percents existed still reads: its '
        'lines are a bare JSON list and it is a flat discount', () async {
      final sqlite = await _database();
      final s = SqliteHoldOrderStore(() async => sqlite);
      await sqlite.insert('held_orders', {
        'id': 'old',
        'label': 'Lama',
        'outlet_id': 'out_1',
        'header_discount': 5000,
        'held_at': '2026-09-21T03:00:00.000Z',
        'lines': '[{"id":"l1","product":{"id":"p1","name":"Kopi Susu","unit_id":"u1"},"qty":2,"discount_percent":null,"discount_amount":null}]',
      });

      final back = (await s.readAll()).single;

      expect(back.id, 'old');
      expect(back.headerDiscount, 5000);
      expect(back.headerDiscountPercent, isNull);
      expect(back.lines.single.qty, 2);
      expect(back.lines.single.note, isNull);
    });
  });
  group('promotions', () {
    test('a priced and promoted line and the promotion header come back as they went in', () async {
      final s = await store();
      final line = const CartLine(id: 'l1', product: kopi, qty: 2).copyWith(
        discountFormula: '10+5',
        unitPrice: 14000,
        priceSource: PriceSource.adjustment,
        initialDiscount: const LineInitialDiscount(
          formula: '5',
          source: POSInitialDiscountSource.adjustment,
          label: 'Member',
        ),
        initialDiscountOverridden: true,
        promotions: const [
          AppliedLinePromo(
            promotionId: 'prm_1',
            name: 'Hemat',
            formula: '10',
            sequence: 1,
            discountAmount: 2800,
            allowOtherDiscounts: false,
          ),
        ],
        excludesHeaderDiscount: true,
      );
      const header = CartPromotionHeader(
        manualPromotionIds: ['prm_m'],
        excludedPromotionIds: ['prm_x'],
        discountOverrides: [
          CartDiscountOverride(
            kind: POSDiscountOverrideKind.initialDiscount,
            lineId: 'l1',
            before: '5',
          ),
        ],
      );
      final held = order('o1', lines: [line]).copyWith(
        promotionHeader: header,
        customerId: 'c1',
        customerPriceCategoryId: 'grosir',
        customerDiscountCategoryId: 'member',
        customerDiscountFormula: '5',
      );
      await s.writeAll([held]);
      expect((await s.readAll()).single, held);
    });

    // Review 10: a value a newer build wrote (an unknown price source or starting-discount
    // source) reads as absent; it must not cost the cashier the whole held basket.
    test('an unknown price or starting-discount source reads as none, and the basket stays', () async {
      final sqlite = await _database();
      final s = SqliteHoldOrderStore(() async => sqlite);
      await sqlite.insert('held_orders', {
        'id': 'newer',
        'label': 'Baru',
        'outlet_id': 'out_1',
        'header_discount': 0,
        'held_at': '2026-09-21T03:00:00.000Z',
        'lines':
            '{"lines":[{"id":"l1","product":{"id":"p1","name":"Kopi Susu","unit_id":"u1"},"qty":1,'
            '"unit_price":14000,"price_source":"FUTURE_SOURCE",'
            '"initial_discount":{"formula":"5","source":"FUTURE_SOURCE","label":"x"}}]}',
      });

      final back = (await s.readAll()).single;

      expect(back.id, 'newer');
      expect(back.lines.single.unitPrice, 14000);
      expect(back.lines.single.priceSource, isNull);
      expect(back.lines.single.initialDiscount, isNull);
    });

    // KONTRAK-POS-FLUTTER §12: the customer's name is kept with the basket for its bill, in the
    // lines JSON for the reason the pricing is; a basket held before it reads without a name.
    test(
      'keeps the customer name, and an older basket reads without one',
      () async {
        final sqlite = await _database();
        final s = SqliteHoldOrderStore(() async => sqlite);
        final named = order('o1')
            .copyWith(customerId: 'c1', customerName: 'Andi');
        await s.writeAll([named]);
        expect((await s.readAll()).single.customerName, 'Andi');

        await sqlite.delete('held_orders');
        await sqlite.insert('held_orders', {
          'id': 'old',
          'label': 'Lama',
          'outlet_id': 'out_1',
          'customer_id': 'c1',
          'header_discount': 0,
          'held_at': '2026-09-21T03:00:00.000Z',
          'lines':
              '{"lines":[{"id":"l1","product":{"id":"p1","name":"Kopi Susu","unit_id":"u1"},"qty":1}],'
              '"customer_pricing":{"price_category_id":"grosir"}}',
        });
        final old = (await s.readAll()).single;
        expect(old.customerId, 'c1');
        expect(old.customerPriceCategoryId, 'grosir');
        expect(old.customerName, isNull);
      },
    );

    test(
      'an override of an unknown kind is left out, and the basket stays',
      () async {
        final sqlite = await _database();
        final s = SqliteHoldOrderStore(() async => sqlite);
        await sqlite.insert('held_orders', {
          'id': 'newer',
          'label': 'Baru',
          'outlet_id': 'out_1',
          'header_discount': 0,
          'held_at': '2026-09-21T03:00:00.000Z',
          'lines':
              '{"lines":[{"id":"l1","product":{"id":"p1","name":"Kopi Susu","unit_id":"u1"},"qty":1}],'
              '"promotion_header":{"manual_promotion_ids":[],"excluded_promotion_ids":["p1"],'
              '"discount_overrides":[{"kind":"FUTURE_KIND","line_id":"l1"},'
              '{"kind":"PROMOTION","promotion_id":"p1","before":"10"}]}}',
        });

        final back = (await s.readAll()).single;

        expect(back.promotionHeader.excludedPromotionIds, ['p1']);
        expect(back.promotionHeader.discountOverrides, hasLength(1));
      },
    );
  });

  // `plan/saluran-penjualan` SPEC §A.9, K6: the picked channel lives in the lines JSON, for the
  // reason the percent does; absent is the outlet's default.
  group('sales channel', () {
    test('a picked channel comes back with its basket', () async {
      final s = await store();
      final picked = order('o1').copyWith(salesChannelId: 'ch_gofood');

      await s.writeAll([picked, order('o2')]);

      final back = await s.readAll();
      expect(back.first, picked);
      expect(back.first.salesChannelId, 'ch_gofood');
      expect(back.last.salesChannelId, isNull);
    });

    test('a basket held before channels reads as the outlet default', () async {
      final sqlite = await _database();
      final s = SqliteHoldOrderStore(() async => sqlite);
      await sqlite.insert('held_orders', {
        'id': 'old',
        'label': 'Lama',
        'outlet_id': 'out_1',
        'header_discount': 0,
        'held_at': '2026-09-21T03:00:00.000Z',
        'lines':
            '{"lines":[{"id":"l1","product":{"id":"p1","name":"Kopi Susu","unit_id":"u1"},"qty":1}],'
            '"header_discount_percent":null}',
      });
      await sqlite.insert('held_orders', {
        'id': 'older',
        'label': 'Lebih lama',
        'outlet_id': 'out_1',
        'header_discount': 0,
        'held_at': '2026-09-21T03:00:00.000Z',
        'lines': '[{"id":"l1","product":{"id":"p1","name":"Kopi Susu","unit_id":"u1"},"qty":1}]',
      });

      final back = await s.readAll();

      expect(back.map((o) => o.id), ['old', 'older']);
      expect(back.map((o) => o.salesChannelId), [null, null]);
      expect(back.map((o) => o.cashierId), [null, null]);
    });
  });

  group('activity item', () {
    test(
      'comes back with its basket, and without a label when it had none',
      () async {
        final s = await store();
        final linked = order('o1')
            .copyWith(activityItemId: 'ai_1', activityItemLabel: 'Janji Temu');

        await s.writeAll([
          linked,
          order('o2').copyWith(activityItemId: 'ai_2'),
          order('o3'),
        ]);

        final back = await s.readAll();
        expect(back.first, linked);
        expect(back[1].activityItemId, 'ai_2');
        expect(back[1].activityItemLabel, isNull);
        expect(back.last.activityItemId, isNull);
      },
    );

    test('a basket held before activity items reads without one', () async {
      final sqlite = await _database();
      final s = SqliteHoldOrderStore(() async => sqlite);
      const line =
          '[{"id":"l1","product":{"id":"p1","name":"Kopi Susu","unit_id":"u1"},"qty":1}]';
      for (final (id, lines) in [
        ('old', '{"lines":$line,"sales_id":"s_1"}'),
        ('older', line),
      ]) {
        await sqlite.insert('held_orders', {
          'id': id,
          'label': id,
          'outlet_id': 'out_1',
          'header_discount': 0,
          'held_at': '2026-09-21T03:00:00.000Z',
          'lines': lines,
        });
      }

      final back = await s.readAll();

      expect(back.map((o) => o.id), ['old', 'older']);
      expect(back.map((o) => o.activityItemId), [null, null]);
      expect(back.map((o) => o.activityItemLabel), [null, null]);
      expect(back.first.salesId, 's_1');
    });
  });

  // Komisi Sales (K1, §C.1): header and line salespeople live in the lines JSON, no migration.
  // Absent keys read as none, so a basket held before salespeople stays readable.
  group('salespeople', () {
    test(
      'the bill salesperson and a line salesperson come back as they went in',
      () async {
        final s = await store();
        final held = order(
          'o1',
          lines: const [
            CartLine(
              id: 'l1',
              product: kopi,
              qty: 1,
              salesId: 's_2',
              salesName: 'Tono',
            ),
            CartLine(id: 'l2', product: kopi, qty: 1),
          ],
        ).copyWith(salesId: 's_1', salesName: 'Sari');

        await s.writeAll([held]);

        final back = (await s.readAll()).single;
        expect(back, held);
        expect(back.salesId, 's_1');
        expect(back.salesName, 'Sari');
        expect(back.lines.first.salesId, 's_2');
        expect(back.lines.first.salesName, 'Tono');
        expect(back.lines.last.salesId, isNull);
        expect(back.lines.last.salesName, isNull);
      },
    );

    // §0.4: cashier, bill salesperson and a line's own salesperson are independent; a round
    // trip must keep all three, none overwriting another.
    test(
      'combined with the shift cashier: all three survive the round trip',
      () async {
        final s = await store();
        final held = order(
          'o1',
          cashierId: 'usr_a',
          lines: const [
            CartLine(
              id: 'l1',
              product: kopi,
              qty: 2,
              salesId: 's_9',
              salesName: 'Rina',
            ),
          ],
        ).copyWith(salesId: 's_1', salesName: 'Sari');

        await s.writeAll([held]);

        final back = (await s.readAll()).single;
        expect(back, held);
        expect(back.cashierId, 'usr_a');
        expect(back.salesId, 's_1');
        expect(back.salesName, 'Sari');
        expect(back.lines.single.salesId, 's_9');
        expect(back.lines.single.salesName, 'Rina');
      },
    );

    test('a basket held before salespeople reads without them', () async {
      final sqlite = await _database();
      final s = SqliteHoldOrderStore(() async => sqlite);
      await sqlite.insert('held_orders', {
        'id': 'old',
        'label': 'Lama',
        'outlet_id': 'out_1',
        'header_discount': 0,
        'held_at': '2026-09-21T03:00:00.000Z',
        'lines':
            '{"lines":[{"id":"l1","product":{"id":"p1","name":"Kopi Susu","unit_id":"u1"},"qty":1}],'
            '"cashier_id":"usr_a"}',
      });

      final back = (await s.readAll()).single;

      expect(back.cashierId, 'usr_a');
      expect(back.salesId, isNull);
      expect(back.salesName, isNull);
      expect(back.lines.single.salesId, isNull);
      expect(back.lines.single.salesName, isNull);
    });
  });

  // In the lines JSON like the activity item, so no migration.
  group('visit charges', () {
    test('a charged line and the removed charges come back as they went '
        'in', () async {
      final s = await store();
      final held = order(
        'o1',
        lines: const [
          CartLine(
            id: 'l1',
            product: kopi,
            qty: 1.5,
            charge: CartCharge(id: 'ch_1', itemId: 'ai_1'),
          ),
          CartLine(id: 'l2', product: kopi, qty: 1),
        ],
      ).copyWith(removedChargeIds: ['ch_2']);

      await s.writeAll([held]);

      expect((await s.readAll()).single, held);
    });

    test('a basket held before them reads without any', () async {
      final sqlite = await _database();
      final s = SqliteHoldOrderStore(() async => sqlite);
      await sqlite.insert('held_orders', {
        'id': 'old',
        'label': 'old',
        'outlet_id': 'out_1',
        'header_discount': 0,
        'held_at': '2026-09-21T03:00:00.000Z',
        'lines':
            '{"lines":[{"id":"l1","product":{"id":"p1","name":"Kopi Susu","unit_id":"u1"},"qty":1}],'
            '"activity_item_id":"ai_1"}',
      });

      final back = (await s.readAll()).single;

      expect(back.lines.single.charge, isNull);
      expect(back.removedChargeIds, isEmpty);
      expect(back.activityItemId, 'ai_1');
    });
  });

  group('the unit of a line', () {
    final boxed = kopi.copyWith(
      units: const [
        ProductOtherUnit(unitId: 'dus', quantity: 40, sellPrice: 110000),
      ],
    );

    test('comes back with what it held when it was sold', () async {
      final s = await store();
      final held = order(
        'h',
        lines: [
          CartLine(
            id: 'l1',
            product: boxed,
            qty: 2,
            unitId: 'dus',
            unitFactor: 40,
          ),
          CartLine(id: 'l2', product: boxed, qty: 1),
        ],
      );

      await s.writeAll([held]);

      expect(await s.readAll(), [held]);
    });

    test('is not written for the product\'s own unit', () async {
      final db = await _database();
      final s = SqliteHoldOrderStore(() async => db);
      await s.writeAll([order('h')]);

      final text = (await db.query('held_orders')).single['lines']! as String;

      expect(text, isNot(contains('unit_factor')));
      expect('"unit_id"'.allMatches(text), hasLength(1)); // The product's.
    });

    test('is the product\'s own on a basket held before units', () async {
      final db = await _database();
      final s = SqliteHoldOrderStore(() async => db);
      await db.insert('held_orders', {
        'id': 'old',
        'label': 'old',
        'outlet_id': 'out_1',
        'header_discount': 0,
        'held_at': '2026-09-21T03:00:00.000Z',
        'lines': '{"lines":[{"id":"l1","product":{"id":"p1","name":"Kopi Susu","unit_id":"u1"},"qty":3}]}',
      });

      final line = (await s.readAll()).single.lines.single;

      expect(line.unitId, isNull);
      expect(line.unitFactor, isNull);
      expect(lineUnit(line).isOwn, isTrue);
      expect(lineBaseQty(line), 3);
    });
  });
}

Future<Database> _database() async {
  sqfliteFfiInit();
  final db = await openAppDatabase(
    factory: databaseFactoryFfi,
    path: inMemoryDatabasePath,
  );
  addTearDown(() async {
    if (db.isOpen) await db.close();
  });
  return db;
}
