/*
 * Copyright (c) Portalnesia - All Rights Reserved
 * Unauthorized copying of this file, via any medium is strictly prohibited
 * Proprietary and confidential
 * Written by Putu Aditya <aditya@portalnesia.com>
 */

import 'dart:convert';

import 'package:flutter_test/flutter_test.dart';
import 'package:pn_pos/src/datetime.dart';
import 'package:pn_pos/src/pos_bundle_recipe.dart';
import 'package:pn_pos/src/pos_cart.dart';
import 'package:pn_pos/src/pos_hold.dart';
import 'package:pn_pos/src/pos_serial.dart';
import 'package:pn_types/src/pos_serial.dart';
import 'package:pn_pos/src/pos_hold_fake.dart';
import 'package:pn_pos/src/pos_pricing_cache.dart';
import 'package:pn_pos/src/pos_split.dart';
import 'package:pn_pos/src/pos_transaction_detail.dart';
import 'package:pn_types/src/api/client.dart';
import 'package:pn_types/src/api/transport.dart';
import 'package:pn_types/src/api/transport_fake.dart';
import 'package:pn_types/src/native/analytics_fake.dart';
import 'package:pn_types/src/pos_promotion.dart';
import 'package:pn_types/src/product.dart';

import '../support/menu_options.dart';

import 'package:pos/till/cart_controller.dart';
import 'package:pos/till/hold_controller.dart';
import 'package:pos/till/transaction_detail_controller.dart';

// Written new. The behaviour lives in nine `useState`/`useCallback` calls in a page, around the
// pure functions of `pos-hold.ts` (ported to `pn_pos`, and tested there). What is ported is the
// behaviour: a basket parked without a server call, a resumed basket updating its own slot when it
// is held again, the basket on screen parked and not discarded when another is resumed, and a paid
// basket dropped. What is tested here is the controller that joins them to the cart.
//
// Added over the source: the basket is only cleared once it is **known to be stored**. The port
// swallows a failed write (a parked basket must not interrupt a sale), so the only way to know is
// to read it back, and clearing a cart into a store that dropped it loses the sale.

Product product(String id, {num price = 10000}) =>
    Product(id: id, name: 'Produk $id', unitId: 'unit_1', sellPrice: price);

final noon = DateTime.utc(2026, 9, 21, 5, 30); // 12.30 in WIB

typedef Rig = ({
  FakeApiTransport transport,
  HoldController hold,
  CartController cart,
  TransactionDetailController detail,
  FakeHoldOrderStore store,
  FakeAnalytics analytics,
});

/// [clock] is the cart's own: the hour a promotion with hours is read at.
Rig rig({
  List<HeldOrder>? seed,
  String? cashierId,
  DateTime? now,
  DateTime Function()? clock,
  String? defaultCustomerId,
  SerialRecipes? Function()? serialRecipes,
  List<Product> Function()? currentProducts,
}) {
  final store = FakeHoldOrderStore(seed);
  final analytics = FakeAnalytics();
  // A separate fake: the cart's own events (`item_added_to_cart`, ...) are not what this
  // controller's analytics tests assert on.
  final cart = CartController(
    analytics: FakeAnalytics(),
    outletId: 'out_1',
    now: clock,
  );
  final transport = FakeApiTransport();
  final detail = TransactionDetailController(
    client: ApiClient(transport: transport, language: () => 'id'),
    outletId: 'out_1',
    defaultCustomerId: defaultCustomerId,
  );
  final hold = HoldController(
    store: store,
    outletId: 'out_1',
    cart: cart,
    detail: detail,
    analytics: analytics,
    now: () => now ?? noon,
    serialRecipes: serialRecipes,
    currentProducts: currentProducts,
    cashierId: cashierId,
  );
  addTearDown(() {
    hold.dispose();
    detail.dispose();
    cart.dispose();
  });
  return (
    transport: transport,
    hold: hold,
    cart: cart,
    detail: detail,
    store: store,
    analytics: analytics,
  );
}

HeldOrder heldOrder(
  String id, {
  String outletId = 'out_1',
  String heldAt = '2026-09-21T03:00:00.000Z',
  String label = 'Meja',
  List<Product>? goods,
}) => HeldOrder(
  id: id,
  label: label,
  outletId: outletId,
  headerDiscount: 0,
  lines: [
    for (final p in goods ?? [product('a')])
      CartLine(id: 'line_$id', product: p, qty: 1),
  ],
  heldAt: heldAt,
);

void main() {
  test('add-ons move, merge and are counted with their menu', () async {
    final r = rig();
    final menu = r.cart.addMenu(
      pizza,
      picks(eggs: 2, freeTea: true, mild: true),
      qty: 3,
    );

    final moved = await r.hold.moveLines({menu: 1}, newLabel: 'Meja 2');

    expect(moved.outcome, MoveOutcome.moved);
    expect(moved.pieces, 1);
    expect(cartRows(r.cart.lines), [
      '2x Margherita Pizza (Tidak pedas)',
      '+ 2x Es Teh',
      '+ 4x Telur',
    ]);
    final target = (await r.store.readAll()).singleWhere(
      (o) => o.label == 'Meja 2',
    );
    expect(cartRows(target.lines), [
      '1x Margherita Pizza (Tidak pedas)',
      '+ 1x Es Teh',
      '+ 2x Telur',
    ]);
    expect(addonsInPlace(target.lines), isTrue);

    expect(await r.hold.merge(target), MergeOutcome.merged);

    expect(cartRows(r.cart.lines), [
      '3x Margherita Pizza (Tidak pedas)',
      '+ 3x Es Teh',
      '+ 6x Telur',
    ]);
    expect(addonsInPlace(r.cart.lines), isTrue);
    expect(r.cart.itemCount, 3);
  });

  setUpAll(() async {
    // The label a basket gets when the cashier names none is the time, in the tablet's zone.
    await initializePosDateTime();
    useFixedLocalZone(const Duration(hours: 7));
  });

  group('holding the basket', () {
    test('assigns the signed-in cashier to a newly held basket', () async {
      final r = rig(cashierId: 'user_1');
      r.cart.add(product('owner'));
      expect(await r.hold.hold(label: 'Owner'), HoldOutcome.held);
      expect((await r.store.readAll()).single.cashierId, 'user_1');
    });
    test('parks it, with the goods and what was filled in, and clears the '
        'till for the next customer', () async {
      final r = rig();
      r.cart
        ..add(product('a'))
        ..add(product('a'))
        ..add(product('b'));
      r.detail.pickCustomer(
        const TransactionDetail(customerId: 'c1', customerName: 'Budi'),
      );
      r.detail.setMemo('  Alergi kacang ');
      r.detail.setTableNumber('4');

      final outcome = await r.hold.hold(label: '  Meja 4 ');

      expect(outcome, HoldOutcome.held);
      final held = (await r.store.readAll()).single;
      expect(held.label, 'Meja 4');
      expect(held.outletId, 'out_1');
      expect(held.cashierId, isNull);
      expect(held.lines.map((l) => (l.product.id, l.qty)), [
        ('a', 2),
        ('b', 1),
      ]);
      expect(held.customerId, 'c1');
      expect(held.customerMemo, 'Alergi kacang');
      expect(held.tableNumber, '4');
      expect(held.queueNumber, isNull); // nothing typed is not an empty string
      expect(r.cart.lines, isEmpty);
      expect(r.detail.detail.tableNumber, isEmpty);
    });

    test('with no name it is called by the time, in the tablet zone', () async {
      final r = rig();
      r.cart.add(product('a'));

      await r.hold.hold(label: '   ');

      expect((await r.store.readAll()).single.label, '12.30');
    });

    test('an empty till has nothing to hold, and stores nothing', () async {
      final r = rig();

      final outcome = await r.hold.hold(label: 'Meja 4');

      expect(outcome, HoldOutcome.nothingToHold);
      expect(r.store.writeCount, 0);
    });

    test(
      'a basket the store did not keep stays on the till: the store '
      'swallows a failed write, so the only way to know is to read it back',
      () async {
        final r = rig();
        r.cart.add(product('a'));
        r.store.failWrite = true;

        final outcome = await r.hold.hold(label: 'Meja 4');

        expect(outcome, HoldOutcome.notStored);
        expect(r.cart.lines, hasLength(1));
      },
    );
  });

  group('what is waiting', () {
    test(
      'lists the baskets of this outlet, latest first, and counts them',
      () async {
        final r = rig(
          seed: [
            heldOrder('old', heldAt: '2026-09-21T01:00:00.000Z'),
            heldOrder('elsewhere', outletId: 'out_2'),
            heldOrder('new', heldAt: '2026-09-21T02:00:00.000Z'),
          ],
        );

        await r.hold.refresh();

        expect(r.hold.waiting.map((o) => o.id), ['new', 'old']);
        expect(r.hold.count, 2);
      },
    );

    test('a store that cannot be read has nothing waiting', () async {
      final r = rig(seed: [heldOrder('a')]);
      r.store.failRead = true;

      await r.hold.refresh();

      expect(r.hold.waiting, isEmpty);
    });

    test('a basket just held is waiting, without asking again', () async {
      final r = rig();
      r.cart.add(product('a'));

      await r.hold.hold(label: 'Meja 4');

      expect(r.hold.count, 1);
      expect(r.hold.waiting.single.label, 'Meja 4');
    });

    test('tells its listeners when the list changes', () async {
      final r = rig(seed: [heldOrder('a')]);
      var told = 0;
      r.hold.addListener(() => told++);

      await r.hold.refresh();

      expect(told, 1);
    });
  });

  group('resuming a basket', () {
    HeldOrder table4() => HeldOrder(
      id: 'h4',
      label: 'Meja 4',
      outletId: 'out_1',
      customerMemo: 'Alergi kacang',
      tableNumber: '4',
      headerDiscount: 0,
      lines: [
        CartLine(
          id: 'line_1',
          product: product('a'),
          qty: 2,
          discountPercent: 10,
        ),
        CartLine(id: 'line_2', product: product('b'), qty: 1),
      ],
      heldAt: '2026-09-21T03:00:00.000Z',
    );

    test('puts its goods and details on the till', () async {
      final r = rig(seed: [table4()]);

      final outcome = await r.hold.resume(table4());

      expect(outcome, ResumeOutcome.resumed);
      expect(r.cart.lines.map((l) => (l.product.id, l.qty)), [
        ('a', 2),
        ('b', 1),
      ]);
      expect(r.cart.lines.first.discountPercent, 10);
      expect(r.detail.detail.customerMemo, 'Alergi kacang');
      expect(r.detail.detail.tableNumber, '4');
    });

    test('brings back its own customer and queue number, not the ones on the '
        'till before it', () async {
      final held = table4().copyWith(customerId: 'c-budi', queueNumber: '5');
      final r = rig(seed: [held]);
      r.transport.respond(
        TransportResponse(
          status: 200,
          headers: const {'content-type': 'application/json'},
          body: '{"data":{"id":"c-budi","name":"Budi","type":"CUSTOMER"}}',
        ),
      );
      r.detail
        ..pickCustomer(
          const TransactionDetail(customerId: 'c-bayu', customerName: 'Bayu'),
        )
        ..setQueueNumber('3');

      await r.hold.resume(held);
      await Future<void>.delayed(Duration.zero);

      expect(r.detail.detail.customerId, 'c-budi');
      expect(r.detail.detail.customerName, 'Budi');
      expect(r.detail.detail.queueNumber, '5');
      expect(r.detail.detail.tableNumber, '4');
    });

    // Review 15: the customer's pricing is held with the basket, and a basket resumed while the
    // customer cannot be read prices from it rather than as Umum.
    test('holds the customer pricing, and resumes with it offline', () async {
      final r = rig();
      r.cart.add(product('a'));
      r.detail.pickCustomer(
        const TransactionDetail(
          customerId: 'c1',
          customerName: 'Budi',
          customerPriceCategoryId: 'grosir',
          customerDiscountCategoryId: 'member',
          customerDiscountFormula: '5',
        ),
      );
      await r.hold.hold(label: 'Meja 4');
      final held = (await r.store.readAll()).single;
      expect(held.customerPriceCategoryId, 'grosir');
      expect(held.customerDiscountCategoryId, 'member');
      expect(held.customerDiscountFormula, '5');

      r.transport.fail(TransportException('offline'));
      await r.hold.resume(held);
      await Future<void>.delayed(Duration.zero);

      final pricing = r.detail.detail.pricingCustomer;
      expect(pricing.priceCategoryId, 'grosir');
      expect(pricing.discountCategoryId, 'member');
      expect(pricing.defaultDiscountFormula, '5');
    });

    test(
      'names the customer it carried, without waiting for the name',
      () async {
        final r = rig();
        final withCustomer = table4().copyWith(customerId: 'c2');
        r.transport.respond(
          TransportResponse(
            status: 200,
            headers: const {'content-type': 'application/json'},
            body: '{"data":{"id":"c2","name":"Budi","type":"CUSTOMER"}}',
          ),
        );

        await r.hold.resume(withCustomer);
        expect(r.detail.detail.customerId, 'c2');
        await Future<void>.delayed(Duration.zero);

        expect(r.detail.detail.customerName, 'Budi');
      },
    );

    test('stays in the queue until it is paid, but is not listed as waiting '
        'while it is the one on the till', () async {
      final r = rig(seed: [table4(), heldOrder('other')]);
      await r.hold.refresh();

      await r.hold.resume(table4());

      expect((await r.store.readAll()).map((o) => o.id), contains('h4'));
      expect(r.hold.waiting.map((o) => o.id), ['other']);
      expect(r.hold.count, 1);
      expect(r.hold.resumedLabel, 'Meja 4');
    });
  });

  group('the basket on the till when another is resumed', () {
    test('is parked, not discarded: resuming must never be why a cashier loses '
        'a sale they were halfway through', () async {
      final r = rig(seed: [heldOrder('waiting')]);
      r.cart.add(product('z'));

      await r.hold.resume(heldOrder('waiting'));

      final all = await r.store.readAll();
      expect(all, hasLength(2));
      final parked = all.firstWhere((o) => o.id != 'waiting');
      expect(parked.lines.single.product.id, 'z');
      expect(parked.label, '12.30');
    });

    test('an empty till parks nothing', () async {
      final r = rig(seed: [heldOrder('waiting')]);

      await r.hold.resume(heldOrder('waiting'));

      expect(await r.store.readAll(), hasLength(1));
    });

    test('a resumed basket that is being replaced is written back to its own '
        'slot, not parked a second time', () async {
      final r = rig(
        seed: [
          heldOrder('first', label: 'Meja 1'),
          heldOrder('second'),
        ],
      );
      await r.hold.resume(heldOrder('first', label: 'Meja 1'));
      r.cart.add(product('extra'));

      await r.hold.resume(heldOrder('second'));

      final all = await r.store.readAll();
      expect(all.map((o) => o.id).toSet(), {'first', 'second'});
      final first = all.firstWhere((o) => o.id == 'first');
      expect(first.label, 'Meja 1');
      expect(first.lines.map((l) => l.product.id), containsAll(['a', 'extra']));
    });

    test('when it cannot be parked, nothing is resumed: the till is left as '
        'it was', () async {
      final r = rig(seed: [heldOrder('waiting')]);
      r.cart.add(product('z'));
      r.store.failWrite = true;

      final outcome = await r.hold.resume(heldOrder('waiting'));

      expect(outcome, ResumeOutcome.currentNotStored);
      expect(r.cart.lines.single.product.id, 'z');
    });
  });

  group('holding a resumed basket again', () {
    test(
      'updates the same slot, and keeps its name when none is typed',
      () async {
        final source = heldOrder(
          'h1',
          label: 'Meja 1',
        ).copyWith(cashierId: 'user_2');
        final r = rig(seed: [source], cashierId: 'user_1');
        await r.hold.resume(source);
        r.cart.add(product('extra'));

        await r.hold.hold();

        final all = await r.store.readAll();
        expect(all, hasLength(1));
        expect(all.single.id, 'h1');
        expect(all.single.label, 'Meja 1');
        expect(all.single.cashierId, 'user_1');
        expect(
          all.single.lines.map((l) => l.product.id),
          containsAll(['a', 'extra']),
        );
      },
    );

    test('a name typed now replaces the old one', () async {
      final r = rig(seed: [heldOrder('h1', label: 'Meja 1')]);
      await r.hold.resume(heldOrder('h1', label: 'Meja 1'));

      await r.hold.hold(label: 'Meja 2');

      expect((await r.store.readAll()).single.label, 'Meja 2');
    });

    test(
      'a basket dropped from under it is parked as a new one, not lost',
      () async {
        final r = rig(seed: [heldOrder('h1')]);
        await r.hold.resume(heldOrder('h1'));
        r.store.failRead = false;
        await r.store.writeAll([]); // dropped elsewhere while it was open

        await r.hold.hold(label: 'Meja 9');

        final all = await r.store.readAll();
        expect(all, hasLength(1));
        expect(all.single.label, 'Meja 9');
      },
    );

    test('the till forgets the link once it is empty: a later, unrelated hold '
        'must not overwrite that basket', () async {
      final r = rig(seed: [heldOrder('h1', label: 'Meja 1')]);
      await r.hold.resume(heldOrder('h1', label: 'Meja 1'));

      r.cart.clear();
      r.cart.add(product('new'));
      await r.hold.hold(label: 'Lain');

      final all = await r.store.readAll();
      expect(all, hasLength(2));
      expect(r.hold.resumedLabel, isNull);
    });
  });

  group('dropping and paying', () {
    test('a dropped basket is gone from the queue and the list', () async {
      final r = rig(seed: [heldOrder('a'), heldOrder('b')]);
      await r.hold.refresh();

      await r.hold.drop(heldOrder('a'));

      expect((await r.store.readAll()).map((o) => o.id), ['b']);
      expect(r.hold.waiting.map((o) => o.id), ['b']);
    });

    test('dropping the one on the till forgets the link, and leaves the till '
        'as it is', () async {
      final r = rig(seed: [heldOrder('a')]);
      await r.hold.resume(heldOrder('a'));

      await r.hold.drop(heldOrder('a'));

      expect(r.hold.resumedLabel, isNull);
      expect(r.cart.lines, isNotEmpty);
    });

    test(
      'a resumed basket that was paid for is dropped from the queue',
      () async {
        final r = rig(seed: [heldOrder('a'), heldOrder('b')]);
        await r.hold.resume(heldOrder('a'));

        await r.hold.paid();

        expect((await r.store.readAll()).map((o) => o.id), ['b']);
        expect(r.hold.resumedLabel, isNull);
      },
    );

    test('paying for a fresh basket drops nothing', () async {
      final r = rig(seed: [heldOrder('a')]);
      r.cart.add(product('z'));

      await r.hold.paid();

      expect(await r.store.readAll(), hasLength(1));
    });
  });

  group('how much storage work it does', () {
    Future<(int, int)> workFor(int waiting) async {
      final r = rig(seed: [for (var i = 0; i < waiting; i++) heldOrder('w$i')]);
      r.cart.add(product('z'));
      await r.hold.hold(label: 'x');
      return (r.store.readCount, r.store.writeCount);
    }

    test('holding reads and writes the same number of times whether one basket '
        'is waiting or thirty', () async {
      final few = await workFor(1);
      final many = await workFor(30);

      expect(many, few);
      expect(few.$2, 1); // one write of the whole list
    });
  });

  group('analytics', () {
    test('logs basket_held', () async {
      final r = rig();
      r.cart.add(product('a'));

      await r.hold.hold(label: 'Meja 4');

      expect(r.analytics.logged.map((e) => e.$1), ['tenant_basket_held']);
    });

    test('logs nothing for an empty till', () async {
      final r = rig();

      await r.hold.hold(label: 'Meja 4');

      expect(r.analytics.logged, isEmpty);
    });

    test('logs nothing when the store did not keep it', () async {
      final r = rig();
      r.cart.add(product('a'));
      r.store.failWrite = true;

      await r.hold.hold(label: 'Meja 4');

      expect(r.analytics.logged, isEmpty);
    });

    test('logs basket_resumed', () async {
      final r = rig(seed: [heldOrder('a')]);

      await r.hold.resume(heldOrder('a'));

      expect(r.analytics.logged.map((e) => e.$1), ['tenant_basket_resumed']);
    });

    test('logs nothing when the basket on the till could not be parked '
        'first', () async {
      final r = rig(seed: [heldOrder('waiting')]);
      r.cart.add(product('z'));
      r.store.failWrite = true;

      await r.hold.resume(heldOrder('waiting'));

      expect(r.analytics.logged, isEmpty);
    });

    test('logs basket_discarded', () async {
      final r = rig(seed: [heldOrder('a')]);
      await r.hold.refresh();

      await r.hold.drop(heldOrder('a'));

      expect(r.analytics.logged.map((e) => e.$1), ['tenant_basket_discarded']);
    });

    test('does not log a discard for a basket that was paid for', () async {
      final r = rig(seed: [heldOrder('a')]);
      await r.hold.resume(heldOrder('a'));

      await r.hold.paid();

      expect(
        r.analytics.logged.where((e) => e.$1 == 'tenant_basket_discarded'),
        isEmpty,
      );
    });
  });

  group('notes and the bill discount', () {
    test('holding keeps a line note and a percent bill discount', () async {
      final r = rig();
      r.cart.add(product('a'));
      r.cart.setLineNote(r.cart.lines.single.id, 'tidak pedas');
      r.cart.setBillDiscount(const BillDiscount(percent: 10));

      await r.hold.hold();

      final held = (await r.store.readAll()).single;
      expect(held.lines.single.note, 'tidak pedas');
      expect(held.headerDiscountPercent, 10);
      expect(held.headerDiscount, 0);
    });

    test(
      'holding keeps a flat bill discount as the amount, with no percent',
      () async {
        final r = rig();
        r.cart.add(product('a'));
        r.cart.setBillDiscount(const BillDiscount(amount: 2500));

        await r.hold.hold();

        final held = (await r.store.readAll()).single;
        expect(held.headerDiscount, 2500);
        expect(held.headerDiscountPercent, isNull);
      },
    );

    test(
      'a flat discount larger than the basket is stored as entered; only what '
      'it comes to is capped',
      () async {
        final r = rig();
        r.cart.add(product('a', price: 1000));
        r.cart.setBillDiscount(const BillDiscount(amount: 9999));
        expect(r.cart.resolvedBillDiscount.amount, 1000);

        await r.hold.hold();

        expect((await r.store.readAll()).single.headerDiscount, 9999);
      },
    );

    test('holding a resumed basket again keeps the amount entered, not what it '
        'comes to', () async {
      final r = rig(
        seed: [
          heldOrder(
            'h1',
            goods: [product('a', price: 1000)],
          ).copyWith(headerDiscount: 9999),
        ],
      );
      await r.hold.refresh();
      await r.hold.resume(r.hold.waiting.single);
      expect(r.cart.billDiscount, const BillDiscount(amount: 9999));
      expect(r.cart.payable, 0);

      await r.hold.hold();

      final stored = await r.store.readAll();
      expect(stored, hasLength(1));
      expect(stored.single.headerDiscount, 9999);
    });

    test(
      'the basket parked when another is resumed keeps the amount entered',
      () async {
        final r = rig(seed: [heldOrder('h1')]);
        await r.hold.refresh();
        r.cart
          ..add(product('z', price: 1000))
          ..setBillDiscount(const BillDiscount(amount: 9999));

        await r.hold.resume(r.hold.waiting.single);

        final parked = (await r.store.readAll()).firstWhere(
          (o) => o.id != 'h1',
        );
        expect(parked.headerDiscount, 9999);
      },
    );

    test('resuming puts a percent discount back on the till', () async {
      final r = rig(
        seed: [heldOrder('h1').copyWith(headerDiscountPercent: 15)],
      );
      await r.hold.refresh();

      await r.hold.resume(r.hold.waiting.single);

      expect(r.cart.billDiscount, const BillDiscount(percent: 15));
    });

    test(
      'resuming puts a flat discount back, and an old basket reads as flat',
      () async {
        final r = rig(seed: [heldOrder('h1').copyWith(headerDiscount: 3000)]);
        await r.hold.refresh();

        await r.hold.resume(r.hold.waiting.single);

        expect(r.cart.billDiscount, const BillDiscount(amount: 3000));
      },
    );

    test(
      'holding the resumed basket again keeps its discount in its own slot',
      () async {
        final r = rig(
          seed: [heldOrder('h1').copyWith(headerDiscountPercent: 15)],
        );
        await r.hold.refresh();
        await r.hold.resume(r.hold.waiting.single);

        await r.hold.hold();

        final stored = await r.store.readAll();
        expect(stored, hasLength(1));
        expect(stored.single.headerDiscountPercent, 15);
      },
    );
  });

  group('after one part of a split bill is paid', () {
    test(
      'the resumed basket is rewritten with what is left, not dropped',
      () async {
        final r = rig(
          cashierId: 'user_1',
          seed: [
            heldOrder(
              'a',
              goods: [product('a'), product('b')],
            ).copyWith(cashierId: 'user_2'),
          ],
        );
        await r.hold.refresh();
        await r.hold.resume(r.hold.waiting.single);
        final first = r.cart.lines.first.id;
        r.cart.applyPaidPart(
          planSplit(r.cart.lines.toList(), {first: 1}, r.cart.billDiscount),
        );
        r.detail.setQueueNumber('A7');

        await r.hold.keepRemaining();

        final stored = await r.store.readAll();
        expect(stored, hasLength(1));
        expect(stored.single.id, 'a');
        expect(stored.single.lines.map((l) => l.product.id), ['b']);
        expect(stored.single.cashierId, 'user_1');
        expect(stored.single.queueNumber, 'A7');
        expect(r.hold.resumedLabel, 'Meja');
      },
    );

    test('keeps what is left of the discount in the slot', () async {
      final r = rig(
        seed: [
          heldOrder(
            'a',
            goods: [product('a'), product('b')],
          ).copyWith(headerDiscount: 2000),
        ],
      );
      await r.hold.refresh();
      await r.hold.resume(r.hold.waiting.single);
      final first = r.cart.lines.first.id;
      r.cart.applyPaidPart(
        planSplit(r.cart.lines.toList(), {first: 1}, r.cart.billDiscount),
      );

      await r.hold.keepRemaining();

      expect((await r.store.readAll()).single.headerDiscount, 1000);
    });

    test('a fresh basket has no slot, so nothing is written', () async {
      final r = rig();
      r.cart
        ..add(product('a'))
        ..add(product('b'));

      await r.hold.keepRemaining();

      expect(await r.store.readAll(), isEmpty);
      expect(r.store.writeCount, 0);
    });

    test('a slot dropped elsewhere is forgotten, and the cart stays', () async {
      final r = rig(
        seed: [
          heldOrder('a', goods: [product('a'), product('b')]),
        ],
      );
      await r.hold.refresh();
      await r.hold.resume(r.hold.waiting.single);
      await r.store.writeAll(const []);

      await r.hold.keepRemaining();

      expect(r.hold.resumedLabel, isNull);
      expect(r.cart.lines, isNotEmpty);
    });
  });

  // Written new, from `plan/gabung-nota/README.md` §3. Both operations change two slots at once, so
  // each one is a single write of the queue, and the cart is only touched once the queue is known
  // to hold the result.
  group('merging a held basket into the till', () {
    HeldOrder basket(
      String id, {
      String label = 'Sumber',
      List<Product>? goods,
      String? customerId,
      String? memo,
      String? table,
      num discount = 0,
      num? percent,
    }) => HeldOrder(
      id: id,
      label: label,
      outletId: 'out_1',
      customerId: customerId,
      customerMemo: memo,
      tableNumber: table,
      headerDiscount: discount,
      headerDiscountPercent: percent,
      lines: [
        for (final (i, p) in (goods ?? [product('b')]).indexed)
          CartLine(id: 'line_${i + 1}', product: p, qty: 1),
      ],
      heldAt: '2026-09-21T03:00:00.000Z',
    );

    // The name of a customer the till carries is read by id; a queued answer keeps the fake
    // transport from refusing the read.
    void answerName(Rig r, String id) => r.transport.respond(
      TransportResponse(
        status: 200,
        headers: const {'content-type': 'application/json'},
        body: '{"data":{"id":"$id","name":"Budi","type":"CUSTOMER"}}',
      ),
    );

    test('a fresh till becomes a new basket: lines joined, the source gone, '
        'all in one write, and the till linked to it', () async {
      final source = basket('src', goods: [product('b'), product('c')]);
      final r = rig(seed: [source]);
      await r.hold.refresh();
      r.cart.add(product('a'));

      final outcome = await r.hold.merge(source);

      expect(outcome, MergeOutcome.merged);
      expect(r.store.writeCount, 1);
      final stored = await r.store.readAll();
      expect(stored, hasLength(1));
      expect(stored.single.id, isNot('src'));
      expect(stored.single.label, '12.30');
      expect(stored.single.lines.map((l) => l.product.id), ['a', 'b', 'c']);
      expect(r.cart.lines.map((l) => l.product.id), ['a', 'b', 'c']);
      expect(r.hold.resumedLabel, '12.30');
      expect(r.hold.waiting, isEmpty);
    });

    test('a resumed till updates its own slot and keeps its name', () async {
      final target = heldOrder(
        'tgt',
        label: 'Meja 1',
      ).copyWith(cashierId: 'user_2');
      final source = basket('src');
      final r = rig(seed: [target, source], cashierId: 'user_1');
      await r.hold.refresh();
      await r.hold.resume(target);

      final outcome = await r.hold.merge(source);

      expect(outcome, MergeOutcome.merged);
      final stored = await r.store.readAll();
      expect(stored.map((o) => o.id), ['tgt']);
      expect(stored.single.label, 'Meja 1');
      expect(stored.single.cashierId, 'user_1');
      expect(stored.single.lines.map((l) => l.product.id), ['a', 'b']);
      expect(r.hold.resumedLabel, 'Meja 1');
    });

    test('lines of the same product add up instead of stacking', () async {
      final source = basket('src', goods: [product('a')]);
      final r = rig(seed: [source]);
      await r.hold.refresh();
      r.cart.add(product('a'));

      await r.hold.merge(source);

      expect(r.cart.lines, hasLength(1));
      expect(r.cart.lines.single.qty, 2);
    });

    test('two baskets that both hold line_1 never share a row id', () async {
      final target = heldOrder('tgt');
      final source = basket('src');
      final r = rig(seed: [target, source]);
      await r.hold.refresh();
      await r.hold.resume(target);

      await r.hold.merge(source);

      final ids = r.cart.lines.map((l) => l.id).toList();
      expect(ids.toSet(), hasLength(ids.length));
      final stored = (await r.store.readAll()).single.lines.map((l) => l.id);
      expect(stored.toSet(), hasLength(2));
    });

    test('empty fields are filled from the source, the memos joined, and the '
        'target bill discount kept', () async {
      final target = heldOrder('tgt')
          .copyWith(customerMemo: 'Bungkus', headerDiscount: 1000);
      final source = basket(
        'src',
        customerId: 'c9',
        memo: 'Tanpa es',
        table: '4',
        discount: 5000,
      );
      final r = rig(seed: [target, source]);
      await r.hold.refresh();
      await r.hold.resume(target);
      answerName(r, 'c9');

      await r.hold.merge(source);
      await Future<void>.delayed(Duration.zero);

      final stored = (await r.store.readAll()).single;
      expect(stored.customerId, 'c9');
      expect(stored.customerMemo, 'Bungkus / Tanpa es');
      expect(stored.tableNumber, '4');
      expect(stored.headerDiscount, 1000);
      expect(r.detail.detail.customerId, 'c9');
      expect(r.detail.detail.customerName, 'Budi');
      expect(r.detail.detail.customerMemo, 'Bungkus / Tanpa es');
      expect(r.detail.detail.tableNumber, '4');
      expect(r.cart.billDiscount.amount, 1000);
    });

    test('the till keeps its bill discount as entered, on screen and in the '
        'slot, even above what the till had before the merge', () async {
      final target = heldOrder(
        'tgt',
        goods: [product('a', price: 1000)],
      ).copyWith(headerDiscount: 5000);
      final source = basket('src', goods: [product('b', price: 10000)]);
      final r = rig(seed: [target, source]);
      await r.hold.refresh();
      await r.hold.resume(target);

      await r.hold.merge(source);

      final stored = (await r.store.readAll()).single;
      expect(stored.headerDiscount, 5000);
      expect(r.cart.billDiscount, const BillDiscount(amount: 5000));
      expect(r.cart.resolvedBillDiscount.amount, 5000);
    });

    test('into a fresh till, the till keeps its own customer and queue number; '
        'only what it left empty comes from the source', () async {
      final source = basket(
        'src',
        customerId: 'c-budi',
        table: '1',
      ).copyWith(queueNumber: '5');
      final r = rig(seed: [source]);
      await r.hold.refresh();
      r.detail
        ..pickCustomer(
          const TransactionDetail(customerId: 'c-bayu', customerName: 'Bayu'),
        )
        ..setQueueNumber('3');
      r.cart.add(product('a'));

      expect(r.hold.previewMerge(source).customerReplaced, isTrue);
      await r.hold.merge(source);

      final stored = (await r.store.readAll()).single;
      expect(stored.customerId, 'c-bayu');
      expect(stored.queueNumber, '3');
      expect(stored.tableNumber, '1');
      expect(r.detail.detail.customerId, 'c-bayu');
      expect(r.detail.detail.customerName, 'Bayu');
      expect(r.detail.detail.queueNumber, '3');
      expect(r.detail.detail.tableNumber, '1');
    });

    test('the preview names the discount that will be dropped and a customer '
        'that will be replaced', () async {
      final target = heldOrder('tgt').copyWith(customerId: 'c1');
      final source = basket('src', customerId: 'c2', percent: 10);
      final r = rig(seed: [target, source]);
      await r.hold.refresh();
      answerName(r, 'c1');
      await r.hold.resume(target);
      await Future<void>.delayed(Duration.zero);

      final preview = r.hold.previewMerge(source);

      expect(preview.droppedDiscount.percent, 10);
      expect(preview.customerReplaced, isTrue);
    });

    test(
      'an empty till has nothing to merge into: nothing is written',
      () async {
        final source = basket('src');
        final r = rig(seed: [source]);
        await r.hold.refresh();

        final outcome = await r.hold.merge(source);

        expect(outcome, MergeOutcome.cartEmpty);
        expect(r.store.writeCount, 0);
        expect((await r.store.readAll()).single.id, 'src');
      },
    );

    test(
      'a source that was dropped meanwhile is refused, and nothing changes',
      () async {
        final source = basket('src');
        final r = rig(seed: [source]);
        await r.hold.refresh();
        r.cart.add(product('a'));
        await r.store.writeAll(const []);
        final writes = r.store.writeCount;

        final outcome = await r.hold.merge(source);

        expect(outcome, MergeOutcome.sourceMissing);
        expect(r.store.writeCount, writes);
        expect(r.cart.lines.single.product.id, 'a');
      },
    );

    test('the basket on the till cannot be merged into itself', () async {
      final target = heldOrder('tgt');
      final r = rig(seed: [target]);
      await r.hold.resume(target);

      final outcome = await r.hold.merge(target);

      expect(outcome, MergeOutcome.sourceMissing);
      expect(r.cart.lines, hasLength(1));
    });

    test('a store that did not keep it leaves the till and the source as they '
        'were', () async {
      final source = basket('src');
      final r = rig(seed: [source]);
      await r.hold.refresh();
      r.cart.add(product('a'));
      r.store.failWrite = true;

      final outcome = await r.hold.merge(source);

      expect(outcome, MergeOutcome.notStored);
      expect(r.cart.lines.map((l) => l.product.id), ['a']);
      expect((await r.store.readAll()).single.id, 'src');
      expect(r.hold.resumedLabel, isNull);
    });

    test('tells analytics, and the list drops the source', () async {
      final source = basket('src');
      final r = rig(seed: [source]);
      await r.hold.refresh();
      r.cart.add(product('a'));

      await r.hold.merge(source);

      expect(
        r.analytics.logged.map((e) => e.$1),
        contains('tenant_basket_merged'),
      );
      expect(r.hold.waiting, isEmpty);
    });
  });

  group('moving lines from the till to another basket', () {
    SplitSelection select(Rig r, Map<int, num> byIndex) => {
      for (final e in byIndex.entries) r.cart.lines[e.key].id: e.value,
    };

    HeldOrder twoLines(String id) => heldOrder(id).copyWith(
      lines: [
        CartLine(id: 'line_1', product: product('a'), qty: 1),
        CartLine(id: 'line_2', product: product('b'), qty: 1),
      ],
    );

    test('into a basket that exists: lines join it, what is left stays on the '
        'till, in one write', () async {
      final target = heldOrder(
        'tgt',
        label: 'Meja 2',
      ).copyWith(cashierId: 'user_2');
      final r = rig(seed: [target], cashierId: 'user_1');
      await r.hold.refresh();
      r.cart
        ..add(product('a'))
        ..add(product('a'))
        ..add(product('b'));

      final result = await r.hold.moveLines(
        select(r, {0: 1, 1: 0}),
        targetId: 'tgt',
      );

      expect(result.outcome, MoveOutcome.moved);
      expect(result.pieces, 1);
      expect(result.targetLabel, 'Meja 2');
      expect(r.store.writeCount, 1);
      final stored = (await r.store.readAll()).single;
      expect(stored.id, 'tgt');
      expect(stored.cashierId, 'user_2');
      expect(stored.lines.map((l) => (l.product.id, l.qty)), [('a', 2)]);
      expect(r.cart.lines.map((l) => (l.product.id, l.qty)), [
        ('a', 1),
        ('b', 1),
      ]);
    });

    test(
      'into a new basket: created with the name given and no header',
      () async {
        final r = rig(cashierId: 'user_1');
        r.detail.setMemo('Punya cart');
        r.cart
          ..add(product('a'))
          ..add(product('b'));

        final result = await r.hold.moveLines(
          select(r, {1: 1}),
          newLabel: '  Meja 9 ',
        );

        expect(result.outcome, MoveOutcome.moved);
        expect(result.targetLabel, 'Meja 9');
        final stored = (await r.store.readAll()).single;
        expect(stored.label, 'Meja 9');
        expect(stored.outletId, 'out_1');
        expect(stored.cashierId, 'user_1');
        expect(stored.lines.map((l) => l.product.id), ['b']);
        expect(stored.customerMemo, isNull);
        expect(stored.headerDiscount, 0);
        expect(r.cart.lines.map((l) => l.product.id), ['a']);
        expect(r.hold.waiting.single.label, 'Meja 9');
      },
    );

    test('a new basket with no name is called by the time', () async {
      final r = rig();
      r.cart
        ..add(product('a'))
        ..add(product('b'));

      final result = await r.hold.moveLines(select(r, {0: 1}));

      expect(result.targetLabel, '12.30');
    });

    test(
      'a resumed till has its own slot rewritten with what is left',
      () async {
        final source = twoLines('src').copyWith(cashierId: 'user_2');
        final target = heldOrder(
          'tgt',
          label: 'Meja 2',
        ).copyWith(cashierId: 'user_3');
        final r = rig(seed: [source, target], cashierId: 'user_1');
        await r.hold.refresh();
        await r.hold.resume(source);

        final result = await r.hold.moveLines(
          select(r, {0: 1}),
          targetId: 'tgt',
        );

        expect(result.outcome, MoveOutcome.moved);
        expect(r.store.writeCount, 1);
        final stored = {for (final o in await r.store.readAll()) o.id: o};
        expect(stored['src']!.lines.map((l) => l.product.id), ['b']);
        expect(stored['src']!.cashierId, 'user_1');
        expect(stored['tgt']!.cashierId, 'user_3');
        expect(stored['tgt']!.lines.map((l) => (l.product.id, l.qty)), [
          ('a', 2),
        ]);
        expect(r.hold.resumedLabel, isNotNull);
      },
    );

    test('moving everything empties the till and drops the source slot, in the '
        'same write', () async {
      final source = heldOrder('src');
      final target = heldOrder('tgt', label: 'Meja 2');
      final r = rig(seed: [source, target]);
      await r.hold.refresh();
      await r.hold.resume(source);
      r.detail.setMemo('Memo sumber');

      final result = await r.hold.moveLines(select(r, {0: 1}), targetId: 'tgt');

      expect(result.outcome, MoveOutcome.moved);
      expect(r.store.writeCount, 1);
      expect((await r.store.readAll()).map((o) => o.id), ['tgt']);
      expect(r.cart.lines, isEmpty);
      expect(r.detail.detail.customerMemo, isEmpty);
      expect(r.hold.resumedLabel, isNull);
    });

    test(
      'moving everything from a fresh till writes only the target',
      () async {
        final r = rig();
        r.cart.add(product('a'));

        final result = await r.hold.moveLines(
          select(r, {0: 1}),
          newLabel: 'Baru',
        );

        expect(result.outcome, MoveOutcome.moved);
        expect((await r.store.readAll()).map((o) => o.label), ['Baru']);
        expect(r.cart.lines, isEmpty);
      },
    );

    test(
      'a partly moved line divides its flat discount without losing a rupiah',
      () async {
        final r = rig();
        r.cart.add(product('a'));
        r.cart.setQty(r.cart.lines.single.id, 3);
        r.cart.setLineDiscount(
          r.cart.lines.single.id,
          const CartDiscountAmount(100),
        );

        await r.hold.moveLines(select(r, {0: 1}), newLabel: 'Baru');

        expect(
          (await r.store.readAll()).single.lines.single.discountAmount,
          33,
        );
        expect(r.cart.lines.single.discountAmount, 67);
      },
    );

    test(
      'the bill discount stays with the till and does not follow the lines',
      () async {
        final source = twoLines('src').copyWith(headerDiscount: 2000);
        final r = rig(seed: [source]);
        await r.hold.refresh();
        await r.hold.resume(source);

        await r.hold.moveLines(select(r, {0: 1}), newLabel: 'Baru');

        expect(r.cart.billDiscount.amount, 2000);
        final stored = {for (final o in await r.store.readAll()) o.label: o};
        expect(stored['Baru']!.headerDiscount, 0);
      },
    );

    test('nothing selected moves nothing and writes nothing', () async {
      final r = rig();
      r.cart.add(product('a'));

      final result = await r.hold.moveLines(const {}, newLabel: 'Baru');

      expect(result.outcome, MoveOutcome.nothingSelected);
      expect(r.store.writeCount, 0);
      expect(r.cart.lines, hasLength(1));
    });

    test('an empty till has nothing to move', () async {
      final r = rig();

      final result = await r.hold.moveLines(const {'x': 1}, newLabel: 'Baru');

      expect(result.outcome, MoveOutcome.nothingSelected);
      expect(r.store.writeCount, 0);
    });

    test(
      'a target dropped meanwhile is refused and the till is untouched',
      () async {
        final r = rig(seed: [heldOrder('tgt')]);
        await r.hold.refresh();
        r.cart.add(product('a'));
        await r.store.writeAll(const []);
        final writes = r.store.writeCount;

        final result = await r.hold.moveLines(
          select(r, {0: 1}),
          targetId: 'tgt',
        );

        expect(result.outcome, MoveOutcome.targetMissing);
        expect(r.store.writeCount, writes);
        expect(r.cart.lines, hasLength(1));
      },
    );

    test('the basket on the till is not a target for its own lines', () async {
      final source = heldOrder('src', goods: [product('a')]);
      final r = rig(seed: [source]);
      await r.hold.resume(source);

      final result = await r.hold.moveLines(select(r, {0: 1}), targetId: 'src');

      expect(result.outcome, MoveOutcome.targetMissing);
      expect(r.cart.lines, hasLength(1));
    });

    test('a store that did not keep it leaves the till as it was', () async {
      final r = rig();
      r.cart
        ..add(product('a'))
        ..add(product('b'));
      r.store.failWrite = true;

      final result = await r.hold.moveLines(
        select(r, {0: 1}),
        newLabel: 'Baru',
      );

      expect(result.outcome, MoveOutcome.notStored);
      expect(r.cart.lines.map((l) => l.product.id), ['a', 'b']);
      expect(await r.store.readAll(), isEmpty);
    });

    test('tells analytics', () async {
      final r = rig();
      r.cart.add(product('a'));

      await r.hold.moveLines(select(r, {0: 1}), newLabel: 'Baru');

      expect(
        r.analytics.logged.map((e) => e.$1),
        contains('tenant_basket_lines_moved'),
      );
    });

    test('the moved half of a cut line gets an id of its own, apart from the '
        'half left on the till', () async {
      final target = heldOrder('tgt', goods: [product('z')]);
      final r = rig(seed: [target]);
      await r.hold.refresh();
      r.cart.add(product('a'));
      r.cart.setQty(r.cart.lines.single.id, 2);

      await r.hold.moveLines(select(r, {0: 1}), targetId: 'tgt');

      final moved = (await r.store.readAll()).single.lines;
      final ids = {...moved.map((l) => l.id), ...r.cart.lines.map((l) => l.id)};
      expect(ids, hasLength(moved.length + r.cart.lines.length));
    });
  });

  group('promotions on a held basket', () {
    const taken = CartDiscountOverride(
      kind: POSDiscountOverrideKind.promotion,
      promotionId: 'prm_1',
      before: '10',
    );

    test('a held basket keeps what was picked and taken off, and gets it back when resumed', () async {
      final r = rig();
      r.cart.add(product('a'));
      r.cart.removePromotion('prm_1', '10');
      await r.hold.hold(label: 'Meja 1');
      expect(r.cart.promotionHeader, const CartPromotionHeader());

      final stored = (await r.store.readAll()).single;
      expect(stored.promotionHeader.excludedPromotionIds, ['prm_1']);
      r.transport.respond(
        TransportResponse(status: 404, headers: const {}, body: '{}'),
      );
      await r.hold.resume(stored);
      expect(r.cart.promotionHeader.excludedPromotionIds, ['prm_1']);
      expect(r.cart.promotionHeader.discountOverrides, [taken]);
    });

    test('a resumed starting-discount change still names its line', () async {
      final order = heldOrder('h1').copyWith(
        promotionHeader: const CartPromotionHeader(
          discountOverrides: [
            CartDiscountOverride(
              kind: POSDiscountOverrideKind.initialDiscount,
              lineId: 'line_h1',
              before: '5',
            ),
          ],
        ),
      );
      final r = rig(seed: [order]);
      await r.hold.resume(order);
      expect(
        r.cart.promotionHeader.discountOverrides.single.lineId,
        r.cart.lines.single.id,
      );
    });

    test('merging joins the promotion picks of both baskets', () async {
      final source = heldOrder('h1', goods: [product('b')]).copyWith(
        promotionHeader: const CartPromotionHeader(
          manualPromotionIds: ['prm_m'],
        ),
      );
      final r = rig(seed: [source]);
      r.cart.add(product('a'));
      r.cart.removePromotion('prm_1', '10');
      await r.hold.merge(source);
      expect(r.cart.promotionHeader.manualPromotionIds, ['prm_m']);
      expect(r.cart.promotionHeader.excludedPromotionIds, ['prm_1']);
      final stored = (await r.store.readAll()).single;
      expect(stored.promotionHeader, r.cart.promotionHeader);
    });
  });

  // A merged basket and the rest of a move are written by the controller itself, not by the
  // `holdOrder`/`updateHeldOrder` of pn_pos: the customer's pricing has to be carried there too.
  group('customer pricing on a merged or moved basket', () {
    const priced = TransactionDetail(
      customerId: 'c1',
      customerName: 'Toko Maju',
      customerPriceCategoryId: 'grosir',
      customerDiscountCategoryId: 'member',
      customerDiscountFormula: '5',
    );

    void expectPriced(HeldOrder? order) {
      expect(order?.customerPriceCategoryId, 'grosir');
      expect(order?.customerDiscountCategoryId, 'member');
      expect(order?.customerDiscountFormula, '5');
    }

    // The customer's own price: 8.000 for grosir, 10.000 for everyone else.
    const adjustments = PricingSnapshot(
      priceAdjustments: POSPriceAdjustmentSyncResponse(
        enabled: true,
        generalCategoryId: 'umum',
        priceRows: [
          POSPriceCandidate(
            categoryId: 'grosir',
            adjustmentId: 'adj_1',
            effectiveDate: '2026-09-01',
            productId: 'a',
            price: 8000,
          ),
        ],
      ),
    );

    /// Opens [order] on a till whose customer cannot be read, wired as the till screen wires it.
    Future<Rig> resumeOffline(HeldOrder order) async {
      final r = rig(seed: [order], clock: () => DateTime(2026, 9, 21, 12));
      r.cart.setPricing(adjustments);
      r.detail.addListener(
        () => r.cart.setCustomer(r.detail.detail.pricingCustomer),
      );
      r.transport.fail(TransportException('offline'));
      await r.hold.resume(order);
      await Future<void>.delayed(Duration.zero);
      return r;
    }

    test('a merged basket keeps the customer of the till, priced, and prices '
        'as that customer when resumed offline', () async {
      final source = heldOrder('src', goods: [product('b')]);
      final r = rig(seed: [source]);
      await r.hold.refresh();
      r.detail.pickCustomer(priced);
      r.cart.add(product('a'));

      expect(await r.hold.merge(source), MergeOutcome.merged);

      final stored = (await r.store.readAll()).single;
      expectPriced(stored);

      final reopened = await resumeOffline(stored);
      expect(reopened.detail.detail.pricingCustomer.priceCategoryId, 'grosir');
      final a = reopened.cart.lines.firstWhere((l) => l.product.id == 'a');
      expect(a.unitPrice, 8000);
    });

    test('a merged basket takes the pricing of the customer that came from the '
        'source', () async {
      final source = heldOrder('src', goods: [product('b')]).copyWith(
        customerId: 'c1',
        customerPriceCategoryId: 'grosir',
        customerDiscountCategoryId: 'member',
        customerDiscountFormula: '5',
      );
      final r = rig(seed: [source]);
      await r.hold.refresh();
      r.cart.add(product('a'));
      r.transport.fail(TransportException('offline'));

      await r.hold.merge(source);

      expectPriced((await r.store.readAll()).single);
    });

    test('what is left after a move keeps the customer pricing, and prices as '
        'that customer when resumed offline', () async {
      final mine = heldOrder('mine', goods: [product('a'), product('b')])
          .copyWith(
            customerId: 'c1',
            customerPriceCategoryId: 'grosir',
            customerDiscountCategoryId: 'member',
            customerDiscountFormula: '5',
          );
      final r = rig(seed: [mine]);
      r.transport.fail(TransportException('offline'));
      await r.hold.resume(mine);
      await Future<void>.delayed(Duration.zero);
      final b = r.cart.lines.firstWhere((l) => l.product.id == 'b');

      final result = await r.hold.moveLines({b.id: 1}, newLabel: 'Meja 9');

      expect(result.outcome, MoveOutcome.moved);
      final left = (await r.store.readAll())
          .where((o) => o.id == 'mine')
          .single;
      expect(left.lines.map((l) => l.product.id), ['a']);
      expectPriced(left);

      final reopened = await resumeOffline(left);
      expect(reopened.cart.lines.single.unitPrice, 8000);
    });
  });

  // KONTRAK-POS-FLUTTER §12, as the web (`HeldOrder.customerName`): the customer's name is written
  // wherever the customer's pricing is, so a held basket's bill names the customer without a read
  // and a resumed basket shows them offline. A basket held before it behaves as before.
  group('the customer name on a held basket', () {
    const andi = TransactionDetail(customerId: 'c1', customerName: 'Andi');

    test(
      'holding writes the name; a customer not named yet writes none',
      () async {
        final r = rig();
        r.cart.add(product('a'));
        r.detail.pickCustomer(andi);
        await r.hold.hold(label: 'Meja 1');
        expect((await r.store.readAll()).single.customerName, 'Andi');

        final unnamed = rig();
        unnamed.cart.add(product('a'));
        unnamed.detail.pickCustomer(
          const TransactionDetail(customerId: 'c2', customerName: ''),
        );
        await unnamed.hold.hold(label: 'Meja 2');
        final held = (await unnamed.store.readAll()).single;
        expect(held.customerId, 'c2');
        expect(held.customerName, isNull);
      },
    );

    test(
      'resuming shows the stored name, even when the customer cannot be read',
      () async {
        final order = heldOrder('h1')
            .copyWith(customerId: 'c1', customerName: 'Andi');
        final r = rig(seed: [order]);
        r.transport.fail(TransportException('offline'));

        await r.hold.resume(order);
        await Future<void>.delayed(Duration.zero);

        expect(r.detail.detail.customerId, 'c1');
        expect(r.detail.detail.customerName, 'Andi');
      },
    );

    test(
      'a basket held before the name was kept resumes as before, unnamed',
      () async {
        final order = heldOrder('h1').copyWith(customerId: 'c1');
        final r = rig(seed: [order]);
        r.transport.fail(TransportException('offline'));

        await r.hold.resume(order);
        await Future<void>.delayed(Duration.zero);

        expect(r.detail.detail.customerName, '');
      },
    );

    test('the basket parked when another is resumed keeps its name', () async {
      final other = heldOrder('h2');
      final r = rig(seed: [other]);
      r.cart.add(product('b'));
      r.detail.pickCustomer(andi);

      await r.hold.resume(other);

      final parked = (await r.store.readAll())
          .where((o) => o.id != 'h2')
          .single;
      expect(parked.customerName, 'Andi');
    });

    test(
      'the slot rewritten after a split part is paid keeps the name',
      () async {
        final order = heldOrder(
          'h1',
          goods: [product('a'), product('b')],
        ).copyWith(customerId: 'c1', customerName: 'Andi');
        final r = rig(seed: [order]);
        r.transport.fail(TransportException('offline'));
        await r.hold.resume(order);
        await Future<void>.delayed(Duration.zero);

        await r.hold.keepRemaining();

        expect((await r.store.readAll()).single.customerName, 'Andi');
      },
    );

    test('a merge keeps the name of the customer it keeps', () async {
      final source = heldOrder(
        'src',
        goods: [product('b')],
      ).copyWith(customerId: 'c1', customerName: 'Andi');
      final r = rig(seed: [source]);
      await r.hold.refresh();
      r.cart.add(product('a'));
      r.transport.fail(TransportException('offline'));

      await r.hold.merge(source);
      await Future<void>.delayed(Duration.zero);

      expect((await r.store.readAll()).single.customerName, 'Andi');
      expect(r.detail.detail.customerName, 'Andi');
    });

    test('a move keeps the name of the basket the lines go to', () async {
      final target = heldOrder(
        't1',
        goods: [product('b')],
      ).copyWith(customerId: 'c9', customerName: 'Sari');
      final r = rig(seed: [target]);
      r.cart.add(product('a'));
      r.detail.pickCustomer(andi);

      await r.hold.moveLines({r.cart.lines.single.id: 1}, targetId: 't1');

      expect((await r.store.readAll()).single.customerName, 'Sari');
    });

    test(
      'the bill names the stored name, else the customer on the till when it '
      'is the same one, else none',
      () async {
        final r = rig();
        r.detail.pickCustomer(andi);

        expect(
          r.hold.billCustomerName(
            heldOrder('a').copyWith(customerId: 'c1', customerName: 'Andi W.'),
          ),
          'Andi W.',
        );
        expect(
          r.hold.billCustomerName(heldOrder('b').copyWith(customerId: 'c1')),
          'Andi',
        );
        expect(
          r.hold.billCustomerName(heldOrder('c').copyWith(customerId: 'c7')),
          isNull,
        );
        expect(r.hold.billCustomerName(heldOrder('d')), isNull);
      },
    );

    test('an unnamed basket of the company default customer is named by the '
        'default the till already read', () async {
      final r = rig(defaultCustomerId: 'c9');
      r.transport.respond(
        TransportResponse(
          status: 200,
          headers: const {'content-type': 'application/json'},
          body: jsonEncode({
            'data': {'id': 'c9', 'name': 'UMUM', 'type': 'CUSTOMER'},
          }),
        ),
      );
      await r.detail.loadDefault();
      r.detail.pickCustomer(andi);
      final calls = r.transport.requests.length;

      expect(
        r.hold.billCustomerName(heldOrder('a').copyWith(customerId: 'c9')),
        'UMUM',
      );
      expect(r.transport.requests.length, calls);
    });
  });

  // What the cashier entered on a line (a starting discount changed or removed, their own step)
  // is what a basket is kept with, even while an exclusive promotion keeps it off the line.
  group('a held basket keeps what the cashier entered', () {
    final productA = product('a').copyWith(defaultDiscountFormula: '10');
    var at = DateTime(2026, 9, 21, 10);

    // Three or more of product a, from 09.00 to 11.00: 20% off and no other discount.
    const snapshot = PricingSnapshot(
      priceAdjustments: POSPriceAdjustmentSyncResponse(
        enabled: true,
        generalCategoryId: 'umum',
      ),
      promotions: POSPromotionSyncResponse(
        enabled: true,
        promotions: [
          POSPromotionRule(
            id: 'excl',
            name: 'Tiga lebih hemat',
            conditionType: 'ITEM_QTY',
            minQty: 3,
            resultType: 'ITEM_DISCOUNT',
            formula: '20',
            allowOtherDiscounts: false,
            condition: POSPromotionTargets(scope: 'SELECTED', products: ['a']),
            result: POSPromotionTargets(scope: 'SELECTED', products: ['a']),
            schedule: POSPromotionSchedule(
              channelPos: true,
              timeFrom: '09:00',
              timeTo: '11:00',
            ),
          ),
        ],
      ),
    );

    setUp(() => at = DateTime(2026, 9, 21, 10));

    /// A till with line A held by the exclusive promotion: its starting discount removed by the
    /// cashier, and 5% of their own on it.
    Rig heldByPromotion({List<HeldOrder>? seed}) {
      final r = rig(seed: seed, clock: () => at)..cart.setPricing(snapshot);
      r.cart.add(productA);
      final id = r.cart.lines.single.id;
      r.cart
        ..changeInitialDiscount(id, null)
        ..setLineDiscount(id, const CartDiscountPercent(5))
        ..setQty(id, 3);
      expect(r.cart.lines.single.excludesHeaderDiscount, isTrue);
      return r;
    }

    /// What the cashier entered on line A. In the queue the line may still carry the promotion
    /// worked out when it was stored; what matters is that the entered parts are next to it.
    void expectEnteredParts(CartLine? a) {
      expect(a?.initialDiscount, isNull);
      expect(a?.initialDiscountOverridden, isTrue);
      expect(a?.discountPercent, 5);
    }

    /// Line A on the till once the promotion no longer holds it.
    void expectAsEntered(CartLine? a) {
      expect(a?.promotions, isNull);
      expectEnteredParts(a);
    }

    test('held while the promotion holds the line, and resumed once its hours '
        'are over: the removed starting discount stays removed and the '
        "cashier's step is back", () async {
      final r = heldByPromotion();
      await r.hold.hold(label: 'Meja 1');
      final stored = (await r.store.readAll()).single;
      expect(stored.lines.single.initialDiscountOverridden, isTrue);
      expect(stored.lines.single.discountPercent, 5);

      at = DateTime(2026, 9, 21, 11, 30);
      await r.hold.resume(stored);

      final a = r.cart.lines.single;
      expectAsEntered(a);
      expect(
        r.cart.promotionHeader.discountOverrides.single,
        CartDiscountOverride(
          kind: POSDiscountOverrideKind.initialDiscount,
          lineId: a.id,
          before: '10',
        ),
      );
      // 3 x 10.000 less 5%.
      expect(r.cart.payable, 28500);
    });

    test('a merged basket keeps it, on the till and in the queue', () async {
      final source = heldOrder('src', goods: [product('b')]);
      final r = heldByPromotion(seed: [source]);
      await r.hold.refresh();

      await r.hold.merge(source);
      final stored = (await r.store.readAll()).single;
      final a = r.cart.lines.firstWhere((l) => l.product.id == 'a');
      r.cart.setQty(a.id, 1);

      expectEnteredParts(stored.lines.firstWhere((l) => l.product.id == 'a'));
      expectAsEntered(r.cart.lines.firstWhere((l) => l.product.id == 'a'));
    });

    test(
      'what stays after a move keeps it, on the till and in its slot',
      () async {
        final mine = heldOrder('mine', label: 'Meja 1').copyWith(
          lines: [
            CartLine(
              id: 'line_a',
              product: productA,
              qty: 3,
              discountPercent: 5,
              initialDiscountOverridden: true,
            ),
            CartLine(id: 'line_b', product: product('b'), qty: 1),
          ],
        );
        final r = rig(seed: [mine], clock: () => at)..cart.setPricing(snapshot);
        await r.hold.resume(mine);
        expect(r.cart.lines.first.excludesHeaderDiscount, isTrue);
        final b = r.cart.lines.firstWhere((l) => l.product.id == 'b');

        await r.hold.moveLines({b.id: 1}, newLabel: 'Meja 9');

        final left = (await r.store.readAll())
            .where((o) => o.id == 'mine')
            .single;
        expectEnteredParts(left.lines.single);
        r.cart.setQty(r.cart.lines.single.id, 1);
        expectAsEntered(r.cart.lines.single);
      },
    );

    // The bill discount the cashier typed is what they entered too: an exclusive promotion that
    // holds every line only zeroes it for now.
    const entered = [BillDiscount(percent: 10), BillDiscount(amount: 2000)];

    /// Three of product a with [bill] typed while there was one: the promotion now holds every
    /// line, so the bill discount comes to nothing.
    Future<Rig> billUnderPromotion(
      BillDiscount bill, {
      List<HeldOrder>? seed,
    }) async {
      final r = rig(seed: seed, clock: () => at)..cart.setPricing(snapshot);
      await r.hold.refresh();
      r.cart
        ..add(productA)
        ..setBillDiscount(bill)
        ..setQty(r.cart.lines.single.id, 3);
      expect(r.cart.summary.allLinesExclusive, isTrue);
      expect(r.cart.resolvedBillDiscount.amount, 0);
      return r;
    }

    BillDiscount storedBill(HeldOrder o) => heldBillDiscount(o);

    test('a bill discount held while every line is exclusive comes back once '
        'the promotion is over', () async {
      for (final bill in entered) {
        at = DateTime(2026, 9, 21, 10);
        final r = await billUnderPromotion(bill);
        await r.hold.hold(label: 'Meja 1');
        final stored = (await r.store.readAll()).single;
        expect(storedBill(stored), bill, reason: '$bill');

        at = DateTime(2026, 9, 21, 11, 30);
        await r.hold.resume(stored);

        expect(r.cart.billDiscount, bill, reason: '$bill');
        // 3 x 10.000 less the 10% starting discount: 27.000.
        expect(
          r.cart.resolvedBillDiscount.amount,
          bill.percent != null ? 2700 : 2000,
          reason: '$bill',
        );
      }
    });

    test('parked when another basket is resumed, it keeps it', () async {
      for (final bill in entered) {
        final other = heldOrder('other', goods: [product('b')]);
        final r = await billUnderPromotion(bill, seed: [other]);

        await r.hold.resume(other);

        final parked = (await r.store.readAll()).firstWhere(
          (o) => o.id != 'other',
        );
        expect(storedBill(parked), bill, reason: '$bill');
      }
    });

    test('merged with another basket, the till keeps it', () async {
      for (final bill in entered) {
        final source = heldOrder('src', goods: [product('b')]);
        final r = await billUnderPromotion(bill, seed: [source]);

        await r.hold.merge(source);

        expect(
          storedBill((await r.store.readAll()).single),
          bill,
          reason: '$bill',
        );
        expect(r.cart.billDiscount, bill, reason: '$bill');
      }
    });

    test('what is left of a split bill keeps it', () async {
      for (final bill in entered) {
        final mine = heldOrder('mine').copyWith(
          headerDiscount: bill.amount ?? 0,
          headerDiscountPercent: bill.percent,
          lines: [CartLine(id: 'line_a', product: productA, qty: 4)],
        );
        final r = rig(seed: [mine], clock: () => at)..cart.setPricing(snapshot);
        await r.hold.resume(mine);
        expect(r.cart.summary.allLinesExclusive, isTrue);

        final plan = r.cart.planPart({r.cart.lines.single.id: 1});
        // The part is one a, out of the promotion: 10.000 less its 10% starting discount = 9.000.
        // A percent gives it 10% of that; an amount its share by value of the whole cart
        // (4 x 10.000 less the 20% promotion = 32.000): round(2.000 x 9.000 / 32.000) = 563.
        final kept = bill.percent != null
            ? bill
            : const BillDiscount(amount: 1437);
        expect(
          plan.partDiscountAmount,
          bill.percent != null ? 900 : 563,
          reason: '$bill',
        );
        r.cart.applyPaidPart(plan);
        await r.hold.keepRemaining();

        expect(r.cart.billDiscount, kept, reason: '$bill');
        expect(
          storedBill((await r.store.readAll()).single),
          kept,
          reason: '$bill',
        );
      }
    });

    test(
      'what is left of a move keeps it when no line left can bear it',
      () async {
        for (final bill in entered) {
          final mine = heldOrder('mine').copyWith(
            headerDiscount: bill.amount ?? 0,
            headerDiscountPercent: bill.percent,
            lines: [
              CartLine(id: 'line_a', product: productA, qty: 3),
              CartLine(id: 'line_b', product: product('b'), qty: 1),
            ],
          );
          final r = rig(seed: [mine], clock: () => at)
            ..cart.setPricing(snapshot);
          await r.hold.resume(mine);
          final b = r.cart.lines.firstWhere((l) => l.product.id == 'b');

          await r.hold.moveLines({b.id: 1}, newLabel: 'Meja 9');

          final left = (await r.store.readAll()).firstWhere(
            (o) => o.id == 'mine',
          );
          expect(storedBill(left), bill, reason: '$bill');
          expect(r.cart.billDiscount, bill, reason: '$bill');
        }
      },
    );
  });

  group('moving lines takes their promotion state along', () {
    const onA = CartDiscountOverride(
      kind: POSDiscountOverrideKind.promotion,
      lineId: 'x',
      promotionId: 'prm_a',
      before: '10',
    );

    /// A till with a (qty [qtyA]) and b, a promotion taken off each line and one off the sale.
    Future<Rig> withTakings({List<HeldOrder>? seed, num qtyA = 1}) async {
      final r = rig(seed: seed);
      await r.hold.refresh();
      r.cart
        ..add(product('a'))
        ..add(product('b'));
      final a = r.cart.lines.first.id;
      final b = r.cart.lines.last.id;
      r.cart
        ..setQty(a, qtyA)
        ..removePromotion('prm_a', '10', lineId: a)
        ..removePromotion('prm_b', '20', lineId: b)
        ..removePromotion('prm_t', '#5000');
      return r;
    }

    CartDiscountOverride? entryOf(CartPromotionHeader h, String promotionId) =>
        h.discountOverrides
            .where((o) => o.promotionId == promotionId)
            .firstOrNull;

    test('to a new basket: the line takes its log and the promotion taken '
        'off it; the till keeps only its own', () async {
      final r = await withTakings();
      final a = r.cart.lines.first.id;

      await r.hold.moveLines({a: 1}, newLabel: 'Meja 9');

      final moved = (await r.store.readAll()).single;
      final entry = entryOf(moved.promotionHeader, 'prm_a');
      expect(entry, onA.copyWith(lineId: moved.lines.single.id));
      expect(moved.promotionHeader.discountOverrides, hasLength(1));
      expect(moved.promotionHeader.excludedPromotionIds, ['prm_a']);

      final left = r.cart.promotionHeader;
      expect(entryOf(left, 'prm_a'), isNull);
      expect(entryOf(left, 'prm_b')?.lineId, r.cart.lines.single.id);
      expect(entryOf(left, 'prm_t')?.lineId, isNull);
    });

    test('to a basket that exists: it keeps its own and adds the line\'s; '
        'the slot left behind has none of it', () async {
      final target = heldOrder('tgt', label: 'Meja 2').copyWith(
        promotionHeader: const CartPromotionHeader(
          excludedPromotionIds: ['prm_x'],
          discountOverrides: [
            CartDiscountOverride(
              kind: POSDiscountOverrideKind.promotion,
              promotionId: 'prm_x',
            ),
          ],
        ),
      );
      final mine = heldOrder('mine', label: 'Meja 1');
      final r = rig(seed: [target, mine]);
      await r.hold.refresh();
      // The till is the resumed "Meja 1", so what is left is written to its slot.
      await r.hold.resume(mine);
      r.cart.add(product('b'));
      final a = r.cart.lines.first.id;
      final b = r.cart.lines.last.id;
      r.cart
        ..removePromotion('prm_a', '10', lineId: a)
        ..removePromotion('prm_b', '20', lineId: b);

      await r.hold.moveLines({a: 1}, targetId: 'tgt');

      final stored = {for (final o in await r.store.readAll()) o.id: o};
      final into = stored['tgt']!;
      final aThere = into.lines.firstWhere((l) => l.product.id == 'a');
      expect(into.promotionHeader.excludedPromotionIds, ['prm_x', 'prm_a']);
      expect(into.promotionHeader.discountOverrides, [
        const CartDiscountOverride(
          kind: POSDiscountOverrideKind.promotion,
          promotionId: 'prm_x',
        ),
        onA.copyWith(lineId: aThere.id),
      ]);
      final slot = stored['mine']!;
      expect(entryOf(slot.promotionHeader, 'prm_a'), isNull);
      expect(entryOf(slot.promotionHeader, 'prm_b'), isNotNull);
    });

    test('a line moved in part has its log on both sides', () async {
      final r = await withTakings(qtyA: 2);
      final a = r.cart.lines.first.id;

      await r.hold.moveLines({a: 1}, newLabel: 'Meja 9');

      final moved = (await r.store.readAll()).single;
      expect(
        entryOf(moved.promotionHeader, 'prm_a')?.lineId,
        moved.lines.single.id,
      );
      expect(entryOf(r.cart.promotionHeader, 'prm_a')?.lineId, a);
    });
  });

  group('the bill discount on the till after a move', () {
    test('is the amount entered, on the till and in its slot; only what it '
        'comes to is capped at what is left', () async {
      final mine = heldOrder('mine').copyWith(
        headerDiscount: 5000,
        lines: [
          CartLine(id: 'line_a', product: product('a', price: 3000), qty: 1),
          CartLine(id: 'line_b', product: product('b'), qty: 1),
        ],
      );
      final r = rig(seed: [mine]);
      await r.hold.resume(mine);
      final b = r.cart.lines.last.id;

      await r.hold.moveLines({b: 1}, newLabel: 'Meja 9');

      final stored = await r.store.readAll();
      final slot = stored.firstWhere((o) => o.id == 'mine');
      expect(slot.headerDiscount, 5000);
      expect(r.cart.billDiscount, const BillDiscount(amount: 5000));
      expect(r.cart.resolvedBillDiscount.amount, 3000);
      expect(stored.firstWhere((o) => o.id != 'mine').headerDiscount, 0);
    });

    test('on a fresh till too', () async {
      final r = rig();
      r.cart
        ..add(product('a', price: 3000))
        ..add(product('b'))
        ..setBillDiscount(const BillDiscount(amount: 5000));

      await r.hold.moveLines({r.cart.lines.last.id: 1}, newLabel: 'Meja 9');

      expect(r.cart.billDiscount, const BillDiscount(amount: 5000));
      expect(r.cart.resolvedBillDiscount.amount, 3000);
      expect((await r.store.readAll()).single.headerDiscount, 0);
    });
  });

  // `plan/nomor-seri` §5.2 and §7: one IMEI is one phone, so no two baskets of this device may
  // carry it, and a held basket takes numbers the way its products do now.
  group('serial numbers', () {
    final hp = Product(
      id: 'hp',
      name: 'HP',
      unitId: 'unit_1',
      sellPrice: 1000000,
      serialTracking: SerialTracking.unique,
    );

    HeldOrder heldWith(
      String id,
      List<String> imeis, {
      String label = 'Meja',
    }) => HeldOrder(
      id: id,
      label: label,
      outletId: 'out_1',
      headerDiscount: 0,
      lines: [
        CartLine(
          id: 'line_$id',
          product: hp,
          qty: imeis.length,
          serials: [for (final n in imeis) CartSerial(number: n)],
        ),
      ],
      heldAt: '2026-09-21T03:00:00.000Z',
    );

    test(
      'the numbers of the other baskets are taken, not the resumed one\'s',
      () async {
        final r = rig(
          seed: [
            heldWith('h1', ['IMEI-1']),
            heldWith('h2', ['IMEI-2']),
          ],
        );
        await r.hold.refresh();
        await r.hold.resume(
          (await r.store.readAll()).firstWhere((o) => o.id == 'h1'),
        );

        expect(r.hold.takenSerials.map((t) => t.number), ['IMEI-2']);
      },
    );

    test(
      'a merge with the same IMEI in both baskets is refused, naming it',
      () async {
        final r = rig(
          seed: [
            heldWith('h1', ['IMEI-1', 'IMEI-2']),
          ],
        );
        await r.hold.refresh();
        r.cart.addSerial(hp, const CartSerial(number: 'imei-1'));

        final outcome = await r.hold.merge(r.hold.waiting.single);

        expect(outcome, MergeOutcome.serialConflict);
        expect(r.hold.serialConflicts, ['IMEI-1']);
        expect(r.cart.lines.single.qty, 1);
        expect((await r.store.readAll()).single.id, 'h1');
      },
    );

    test('a merge without a shared IMEI folds the numbers together', () async {
      final r = rig(
        seed: [
          heldWith('h1', ['IMEI-2']),
        ],
      );
      await r.hold.refresh();
      r.cart.addSerial(hp, const CartSerial(number: 'IMEI-1'));

      final outcome = await r.hold.merge(r.hold.waiting.single);

      expect(outcome, MergeOutcome.merged);
      expect(r.cart.lines.single.serials!.map((s) => s.number), [
        'IMEI-1',
        'IMEI-2',
      ]);
    });

    test('moving an IMEI into a basket that has it is refused', () async {
      final r = rig(
        seed: [
          heldWith('h1', ['IMEI-1'], label: 'Meja 2'),
        ],
      );
      await r.hold.refresh();
      r.cart.addSerial(hp, const CartSerial(number: 'IMEI-1'));

      final result = await r.hold.moveLines({
        r.cart.lines.single.id: 1,
      }, targetId: 'h1');

      expect(result.outcome, MoveOutcome.serialConflict);
      expect(result.targetLabel, 'Meja 2');
      expect(r.hold.serialConflicts, ['IMEI-1']);
      expect(r.cart.lines, hasLength(1));
    });

    test('the IMEIs ticked go with the units that move', () async {
      final r = rig();
      r.cart
        ..addSerial(hp, const CartSerial(number: 'IMEI-1'))
        ..addSerial(hp, const CartSerial(number: 'IMEI-2'));
      final id = r.cart.lines.single.id;

      final result = await r.hold.moveLines(
        {id: 1},
        picks: {
          id: const SerialPick(numbers: ['IMEI-1']),
        },
      );

      expect(result.outcome, MoveOutcome.moved);
      expect(r.cart.lines.single.serials!.single.number, 'IMEI-2');
      final moved = (await r.store.readAll()).single;
      expect(moved.lines.single.serials!.single.number, 'IMEI-1');
    });

    test(
      'a resumed basket takes numbers the way its products do now',
      () async {
        final plain = product('hp');
        final r = rig(
          seed: [
            HeldOrder(
              id: 'h1',
              label: 'Meja',
              outletId: 'out_1',
              headerDiscount: 0,
              lines: [CartLine(id: 'line_1', product: plain, qty: 1)],
              heldAt: '2026-09-21T03:00:00.000Z',
            ),
          ],
          serialRecipes: () => const SerialRecipes(
            tracking: {'hp': SerialTracking.unique},
            bundles: {},
          ),
        );
        await r.hold.refresh();
        await r.hold.resume(r.hold.waiting.single);

        expect(
          r.cart.lines.single.product.serialTracking,
          SerialTracking.unique,
        );
      },
    );
  });

  group('a unit that holds something else since the basket was held', () {
    Product boxOf(num content) => product('mi').copyWith(
      units: [ProductOtherUnit(unitId: 'dus', quantity: content)],
    );
    HeldOrder boxes() => HeldOrder(
      id: 'h1',
      label: 'Meja',
      outletId: 'out_1',
      headerDiscount: 0,
      lines: [
        CartLine(
          id: 'l1',
          product: boxOf(40),
          qty: 1,
          unitId: 'dus',
          unitFactor: 40,
        ),
      ],
      heldAt: '2026-09-21T03:00:00.000Z',
    );
    StaleLineUnit? staleOf(Rig r) =>
        staleLineUnit(r.cart.lines.firstWhere((l) => l.unitId == 'dus'));

    test('shows when the basket is resumed', () async {
      final r = rig(seed: [boxes()], currentProducts: () => [boxOf(48)]);
      await r.hold.refresh();
      await r.hold.resume(r.hold.waiting.single);

      expect(staleOf(r), const StaleLineUnit.content(48));
      expect(lineBaseQty(r.cart.lines.single), 40);
    });

    test('shows when the basket is merged in', () async {
      final r = rig(seed: [boxes()], currentProducts: () => [boxOf(48)]);
      r.cart.add(product('a'));
      await r.hold.refresh();

      expect(await r.hold.merge(r.hold.waiting.single), MergeOutcome.merged);
      expect(staleOf(r), const StaleLineUnit.content(48));
    });

    test('leaves the basket as held when nothing is known of now', () async {
      final r = rig(seed: [boxes()]);
      await r.hold.refresh();
      await r.hold.resume(r.hold.waiting.single);

      expect(staleOf(r), isNull);
    });
  });

  // `plan/saluran-penjualan` SPEC §A.9, §D.3: a basket keeps its sales channel through a hold, a
  // resume, a merge, a move and a split, and a held basket is priced on its own channel.
  group('sales channel', () {
    // Product a: 10.000 everywhere, 12.000 on GoFood. Langsung is the outlet's default.
    const channels = PricingSnapshot(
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
          POSSalesChannelItem(id: 'ch_grab', name: 'GrabFood'),
        ],
        defaultSalesChannelId: 'ch_direct',
        priceRows: [
          POSPriceCandidate(
            categoryId: 'umum',
            adjustmentId: 'adj_go',
            effectiveDate: '2026-09-01',
            productId: 'a',
            price: 12000,
            salesChannelId: 'ch_gofood',
          ),
        ],
      ),
    );

    /// A till priced with [channels], its detail wired to its cart as the till screen wires it.
    Rig channelRig({List<HeldOrder>? seed}) {
      final r = rig(seed: seed, clock: () => DateTime(2026, 9, 21, 12));
      r.cart.setPricing(channels);
      r.detail.addListener(
        () => r.cart
          ..setCustomer(r.detail.detail.pricingCustomer)
          ..setSalesChannel(r.detail.detail.salesChannelId),
      );
      return r;
    }

    test('holding keeps the picked channel, and resuming brings it back '
        'priced on it', () async {
      final r = channelRig();
      r.cart.add(product('a'));
      r.detail.setSalesChannel('ch_gofood');
      expect(r.cart.lines.single.unitPrice, 12000);

      expect(await r.hold.hold(), HoldOutcome.held);

      expect((await r.store.readAll()).single.salesChannelId, 'ch_gofood');
      // The next sale starts on the outlet's default.
      expect(r.detail.detail.salesChannelId, '');
      expect(r.cart.salesChannelId, 'ch_direct');

      await r.hold.resume(r.hold.waiting.single);

      expect(r.detail.detail.salesChannelId, 'ch_gofood');
      expect(r.cart.salesChannelId, 'ch_gofood');
      expect(r.cart.lines.single.unitPrice, 12000);
    });

    test('a basket on the outlet default is held without a channel, and a '
        'basket held before channels resumes on the default', () async {
      final r = channelRig(seed: [heldOrder('old')]);
      await r.hold.refresh();
      r.cart.add(product('b'));

      await r.hold.hold();
      final parked = (await r.store.readAll()).where((o) => o.id != 'old');
      expect(parked.single.salesChannelId, isNull);

      r.detail.setSalesChannel('ch_gofood');
      await r.hold.resume(r.hold.waiting.firstWhere((o) => o.id == 'old'));

      expect(r.detail.detail.salesChannelId, '');
      expect(r.cart.salesChannelId, 'ch_direct');
      expect(r.cart.lines.single.unitPrice, 10000);
    });

    test('the list and the bill price a held basket on its own channel, not '
        'the till\'s', () async {
      final onGoFood = heldOrder('go').copyWith(salesChannelId: 'ch_gofood');
      final plain = heldOrder('plain');
      final r = channelRig(seed: [onGoFood, plain]);
      r.detail.setSalesChannel('ch_grab');

      expect(r.hold.summarize(onGoFood).summary.grandTotal, 12000);
      expect(r.hold.summarize(plain).summary.grandTotal, 10000);
      expect(heldTransactionDetail(onGoFood).salesChannelId, 'ch_gofood');
      expect(heldTransactionDetail(plain).salesChannelId, '');
    });

    test('a merge keeps the till\'s channel and prices the merged basket on '
        'it', () async {
      final source = heldOrder('src').copyWith(salesChannelId: 'ch_grab');
      final r = channelRig(seed: [source]);
      await r.hold.refresh();
      r.cart.add(product('a'));
      r.detail.setSalesChannel('ch_gofood');

      expect(await r.hold.merge(source), MergeOutcome.merged);

      expect((await r.store.readAll()).single.salesChannelId, 'ch_gofood');
      expect(r.detail.detail.salesChannelId, 'ch_gofood');
      expect(r.cart.lines.single.qty, 2);
      expect(r.cart.lines.single.unitPrice, 12000);
    });

    test('a till on the default stays there after merging a basket on '
        'another channel', () async {
      final source = heldOrder('src').copyWith(salesChannelId: 'ch_gofood');
      final r = channelRig(seed: [source]);
      await r.hold.refresh();
      r.cart.add(product('a'));

      await r.hold.merge(source);

      expect((await r.store.readAll()).single.salesChannelId, isNull);
      expect(r.detail.detail.salesChannelId, '');
      expect(r.cart.lines.single.unitPrice, 10000);
    });

    test('a merge that brings the source\'s customer keeps the till\'s '
        'channel', () async {
      final source = heldOrder('src')
          .copyWith(customerId: 'c1', salesChannelId: 'ch_grab');
      final r = channelRig(seed: [source]);
      await r.hold.refresh();
      r.cart.add(product('a'));
      r.detail.setSalesChannel('ch_gofood');
      r.transport.fail(TransportException('offline'));

      await r.hold.merge(source);
      await Future<void>.delayed(Duration.zero);

      expect(r.detail.detail.customerId, 'c1');
      expect(r.detail.detail.salesChannelId, 'ch_gofood');
      expect(r.cart.lines.single.unitPrice, 12000);
    });

    test('lines moved to a new basket take the till\'s channel; what is left '
        'of a resumed till keeps it too', () async {
      final mine = heldOrder(
        'mine',
        goods: [product('a'), product('b')],
      ).copyWith(salesChannelId: 'ch_gofood');
      final r = channelRig(seed: [mine]);
      await r.hold.refresh();
      await r.hold.resume(r.hold.waiting.single);
      final b = r.cart.lines.firstWhere((l) => l.product.id == 'b');

      final result = await r.hold.moveLines({b.id: 1}, newLabel: 'Meja 9');

      expect(result.outcome, MoveOutcome.moved);
      final stored = await r.store.readAll();
      expect(
        stored.firstWhere((o) => o.label == 'Meja 9').salesChannelId,
        'ch_gofood',
      );
      expect(
        stored.firstWhere((o) => o.id == 'mine').salesChannelId,
        'ch_gofood',
      );
    });

    test('lines moved into a basket that exists take its channel, and one '
        'without stays on the default', () async {
      final onGrab = heldOrder(
        'grab',
        label: 'Meja 2',
        goods: [product('c')],
      ).copyWith(salesChannelId: 'ch_grab');
      final plain = heldOrder('plain', label: 'Meja 3', goods: [product('c')]);
      final r = channelRig(seed: [onGrab, plain]);
      await r.hold.refresh();
      r.cart
        ..add(product('a'))
        ..add(product('b'));
      r.detail.setSalesChannel('ch_gofood');

      await r.hold.moveLines({r.cart.lines.first.id: 1}, targetId: 'grab');
      await r.hold.moveLines({r.cart.lines.first.id: 1}, targetId: 'plain');

      final stored = {for (final o in await r.store.readAll()) o.id: o};
      expect(stored['grab']!.salesChannelId, 'ch_grab');
      expect(stored['plain']!.salesChannelId, isNull);
    });

    test(
      'what is left of a split bill keeps the channel in its slot',
      () async {
        final r = channelRig(
          seed: [
            heldOrder(
              'a',
              goods: [product('a'), product('b')],
            ).copyWith(salesChannelId: 'ch_gofood'),
          ],
        );
        await r.hold.refresh();
        await r.hold.resume(r.hold.waiting.single);
        final first = r.cart.lines.first.id;
        r.cart.applyPaidPart(
          planSplit(r.cart.lines.toList(), {first: 1}, r.cart.billDiscount),
        );

        await r.hold.keepRemaining();

        final stored = (await r.store.readAll()).single;
        expect(stored.lines.map((l) => l.product.id), ['b']);
        expect(stored.salesChannelId, 'ch_gofood');
      },
    );
  });

  group('salespeople on held, merged and moved baskets', () {
    CartLine line(
      String id,
      String productId, {
      String? salesId,
      String? salesName,
      num qty = 1,
    }) => CartLine(
      id: id,
      product: product(productId),
      qty: qty,
      salesId: salesId,
      salesName: salesName,
    );

    HeldOrder salesBasket(
      String id, {
      String? salesId,
      String? salesName,
      String? cashierId,
      List<CartLine>? lines,
    }) => HeldOrder(
      id: id,
      label: id,
      outletId: 'out_1',
      cashierId: cashierId,
      salesId: salesId,
      salesName: salesName,
      headerDiscount: 0,
      lines: lines ?? [line('line_1', 'a')],
      heldAt: '2026-09-21T03:00:00.000Z',
    );

    test('holding keeps header sales and a line own sales', () async {
      final r = rig(cashierId: 'usr_a');
      r.cart.add(product('a'));
      r.cart.add(product('b'));
      r.cart.setLineSales(
        r.cart.lines.firstWhere((l) => l.product.id == 'b').id,
        id: 'usr_line',
        name: 'Line Sales',
      );
      r.detail.setSales('usr_head', 'Header Sales');

      expect(await r.hold.hold(label: 'Sales'), HoldOutcome.held);

      final held = (await r.store.readAll()).single;
      expect(held.cashierId, 'usr_a');
      expect(held.salesId, 'usr_head');
      expect(held.salesName, 'Header Sales');
      expect(
        held.lines.firstWhere((l) => l.product.id == 'b').salesId,
        'usr_line',
      );
      expect(
        held.lines.firstWhere((l) => l.product.id == 'b').salesName,
        'Line Sales',
      );
    });

    test(
      'resuming a held basket restores header sales, line sales stay on lines',
      () async {
        final order = salesBasket(
          'h1',
          salesId: 'usr_head',
          salesName: 'Header Sales',
          cashierId: 'usr_a',
          lines: [
            line('line_1', 'a', salesId: 'usr_line', salesName: 'Line Sales'),
          ],
        );
        final r = rig(seed: [order]);
        r.transport.fail(TransportException('offline'));

        await r.hold.resume(order);
        await Future<void>.delayed(Duration.zero);

        expect(r.detail.detail.salesId, 'usr_head');
        expect(r.detail.detail.salesName, 'Header Sales');
        expect(r.cart.lines.single.salesId, 'usr_line');
        expect(r.cart.inputLines.single.salesId, 'usr_line');
      },
    );

    test('sisa nota (keepRemaining) keeps header and line sales', () async {
      final order = salesBasket(
        'h1',
        salesId: 'usr_head',
        salesName: 'Header Sales',
        cashierId: 'usr_a',
        lines: [
          line('line_1', 'a'),
          line('line_2', 'b', salesId: 'usr_line', salesName: 'Line Sales'),
        ],
      );
      final r = rig(seed: [order], cashierId: 'usr_a');
      r.transport.fail(TransportException('offline'));
      await r.hold.refresh();
      await r.hold.resume(r.hold.waiting.single);
      final first = r.cart.lines.first.id;
      r.cart.applyPaidPart(
        planSplit(r.cart.lines.toList(), {first: 1}, r.cart.billDiscount),
      );

      await r.hold.keepRemaining();

      final stored = (await r.store.readAll()).single;
      expect(stored.cashierId, 'usr_a');
      expect(stored.salesId, 'usr_head');
      expect(stored.salesName, 'Header Sales');
      expect(stored.lines.single.salesId, 'usr_line');
    });

    test('gabung: source sales beda di-stamp ke baris tanpa sales sendiri, header tujuan tetap', () async {
      final source = salesBasket(
        'src',
        salesId: 'usr_src',
        salesName: 'Source Sales',
        lines: [
          line('line_1', 'b'),
          line('line_2', 'c', salesId: 'usr_own', salesName: 'Own Sales'),
        ],
      );
      final r = rig(seed: [source]);
      await r.hold.refresh();
      r.cart.add(product('a'));
      r.detail.setSales('usr_tgt', 'Target Sales');

      await r.hold.merge(source);

      final stored = (await r.store.readAll()).single;
      expect(stored.salesId, 'usr_tgt');
      expect(stored.salesName, 'Target Sales');
      final b = stored.lines.firstWhere((l) => l.product.id == 'b');
      final c = stored.lines.firstWhere((l) => l.product.id == 'c');
      expect(b.salesId, 'usr_src');
      expect(b.salesName, 'Source Sales');
      expect(c.salesId, 'usr_own');
      expect(c.salesName, 'Own Sales');
      expect(r.detail.detail.salesId, 'usr_tgt');
    });

    test('gabung: source tanpa sales, baris apa adanya, header tujuan lewat mergeHeldHeader', () async {
      final source = salesBasket('src', lines: [line('line_1', 'b')]);
      final r = rig(seed: [source]);
      await r.hold.refresh();
      r.cart.add(product('a'));
      r.detail.setSales('usr_tgt', 'Target Sales');

      await r.hold.merge(source);

      final stored = (await r.store.readAll()).single;
      expect(stored.salesId, 'usr_tgt');
      expect(
        stored.lines.firstWhere((l) => l.product.id == 'b').salesId,
        isNull,
      );
    });

    test('gabung: source sales sama dgn tujuan fold seperti biasa', () async {
      final source = salesBasket(
        'src',
        salesId: 'usr_same',
        salesName: 'Same Sales',
        lines: [line('line_1', 'a', qty: 1)],
      );
      final r = rig(seed: [source]);
      await r.hold.refresh();
      r.cart.add(product('a'));
      r.detail.setSales('usr_same', 'Same Sales');

      await r.hold.merge(source);

      final stored = (await r.store.readAll()).single;
      expect(stored.salesId, 'usr_same');
      expect(stored.lines, hasLength(1));
      expect(stored.lines.single.qty, 2);
      expect(stored.lines.single.salesId, isNull);
    });

    test('pindah ke nota ada: baris di-stamp sales nota sekarang, header+cashierId tujuan tetap (0.4)', () async {
      final target = salesBasket(
        'tgt',
        salesId: 'usr_b',
        salesName: 'Target B',
        cashierId: 'usr_b',
        lines: [line('line_t', 'c')],
      );
      final r = rig(seed: [target], cashierId: 'usr_a');
      await r.hold.refresh();
      r.cart.add(product('mine'));
      r.cart.setLineSales(
        r.cart.lines.single.id,
        id: 'usr_line',
        name: 'Line Sales',
      );
      r.detail.setSales('usr_a', 'Sales A');

      final result = await r.hold.moveLines({
        r.cart.lines.single.id: 1,
      }, targetId: 'tgt');

      expect(result.outcome, MoveOutcome.moved);
      final stored = (await r.store.readAll()).single;
      expect(stored.id, 'tgt');
      expect(stored.salesId, 'usr_b');
      expect(stored.salesName, 'Target B');
      expect(stored.cashierId, 'usr_b');
      final movedLine = stored.lines.firstWhere((l) => l.product.id == 'mine');
      expect(movedLine.salesId, 'usr_line');
      expect(movedLine.salesName, 'Line Sales');
      expect(r.cart.lines, isEmpty);
      expect(r.detail.detail.salesId, isEmpty);
    });

    test('pindah ke nota ada: baris tanpa sales sendiri di-stamp sales nota sekarang', () async {
      final target = salesBasket(
        'tgt',
        salesId: 'usr_b',
        salesName: 'Target B',
        cashierId: 'usr_b',
        lines: [line('line_t', 'c')],
      );
      final r = rig(seed: [target], cashierId: 'usr_a');
      await r.hold.refresh();
      r.cart.add(product('mine'));
      r.detail.setSales('usr_a', 'Sales A');

      await r.hold.moveLines({r.cart.lines.single.id: 1}, targetId: 'tgt');

      final stored = (await r.store.readAll()).single;
      expect(stored.salesId, 'usr_b');
      expect(stored.cashierId, 'usr_b');
      final movedLine = stored.lines.firstWhere((l) => l.product.id == 'mine');
      expect(movedLine.salesId, 'usr_a');
      expect(movedLine.salesName, 'Sales A');
    });

    test('pindah ke nota ada dgn sales sama: baris tanpa stamp', () async {
      final target = salesBasket(
        'tgt',
        salesId: 'usr_a',
        salesName: 'Sales A',
        cashierId: 'usr_b',
        lines: [line('line_t', 'c')],
      );
      final r = rig(seed: [target], cashierId: 'usr_a');
      await r.hold.refresh();
      r.cart.add(product('mine'));
      r.detail.setSales('usr_a', 'Sales A');

      await r.hold.moveLines({r.cart.lines.single.id: 1}, targetId: 'tgt');

      final stored = (await r.store.readAll()).single;
      expect(stored.salesId, 'usr_a');
      expect(stored.cashierId, 'usr_b');
      expect(
        stored.lines.firstWhere((l) => l.product.id == 'mine').salesId,
        isNull,
      );
    });

    test(
      'pindah ke nota baru: draft bawa sales nota, baris tanpa stamp',
      () async {
        final r = rig(cashierId: 'usr_a');
        r.cart.add(product('a'));
        r.cart.add(product('b'));
        r.detail.setSales('usr_head', 'Header Sales');
        final moveId = r.cart.lines.firstWhere((l) => l.product.id == 'b').id;

        final result = await r.hold.moveLines({moveId: 1}, newLabel: 'Baru');

        expect(result.outcome, MoveOutcome.moved);
        final stored = (await r.store.readAll()).single;
        expect(stored.label, 'Baru');
        expect(stored.salesId, 'usr_head');
        expect(stored.salesName, 'Header Sales');
        expect(stored.cashierId, 'usr_a');
        expect(stored.lines.single.salesId, isNull);
        expect(stored.lines.single.salesName, isNull);
        expect(r.cart.lines.single.product.id, 'a');
        expect(r.detail.detail.salesId, 'usr_head');
      },
    );

    test('kasus gabungan 0.4: cashier usr_a + sales, pindah sebagian ke usr_b bersales beda', () async {
      final r = rig(cashierId: 'usr_a');
      r.cart.add(product('a'));
      r.cart.add(product('b'));
      r.cart.setLineSales(
        r.cart.lines.firstWhere((l) => l.product.id == 'b').id,
        id: 'usr_line',
        name: 'Line Sales',
      );
      r.detail.setSales('usr_a', 'Sales A');

      final target = salesBasket(
        'tgt',
        salesId: 'usr_b_sales',
        salesName: 'Sales B',
        cashierId: 'usr_b',
        lines: [line('line_t', 'c')],
      );
      final seeded = rig(seed: [target], cashierId: 'usr_a');
      // Use seeded rig's store for target; current cart is on r, so move via seeded after re-setup.
      seeded.cart.setLines(r.cart.inputLines.toList());
      seeded.detail.setSales('usr_a', 'Sales A');
      await seeded.hold.refresh();
      final bId = seeded.cart.lines.firstWhere((l) => l.product.id == 'b').id;

      final result = await seeded.hold.moveLines({bId: 1}, targetId: 'tgt');

      expect(result.outcome, MoveOutcome.moved);
      final stored = {for (final o in await seeded.store.readAll()) o.id: o};
      expect(stored['tgt']!.cashierId, 'usr_b');
      expect(stored['tgt']!.salesId, 'usr_b_sales');
      final moved = stored['tgt']!.lines.firstWhere((l) => l.product.id == 'b');
      expect(moved.salesId, 'usr_line');
      expect(seeded.cart.lines.single.product.id, 'a');
    });

    test('heldTransactionDetail mengembalikan salesId/salesName', () {
      final order = salesBasket(
        'h1',
        salesId: 'usr_head',
        salesName: 'Header Sales',
        lines: [line('line_1', 'a')],
      );
      final detail = heldTransactionDetail(order);
      expect(detail.salesId, 'usr_head');
      expect(detail.salesName, 'Header Sales');

      final none = heldTransactionDetail(salesBasket('h2'));
      expect(none.salesId, '');
      expect(none.salesName, isNull);
    });
  });

  // Oracle: pos-cart-page.tsx (hold, resume, merge, move, split) with `heldActivityItem` and
  // `activityFromHeld`.
  group('the activity item of a basket', () {
    HeldOrder linked(String id, String item, {String? customerId}) =>
        heldOrder(id, goods: [product('a'), product('b')]).copyWith(
          activityItemId: item,
          activityItemLabel: 'Label $item',
          customerId: customerId,
        );

    (String, String?) onTill(Rig r) =>
        (r.detail.detail.activityItemId, r.detail.detail.activityItemLabel);

    test('is held with it, off the next sale, and back when resumed', () async {
      final r = rig();
      r.cart.add(product('a'));
      r.detail.setActivityItem('ai_1', 'Janji Temu');

      expect(await r.hold.hold(label: 'Meja 1'), HoldOutcome.held);
      final held = (await r.store.readAll()).single;
      expect(held.activityItemId, 'ai_1');
      expect(held.activityItemLabel, 'Janji Temu');
      expect(onTill(r), ('', null));

      await r.hold.resume(held);
      expect(onTill(r), ('ai_1', 'Janji Temu'));
    });

    test(
      'a basket held without one takes the item of the last sale off',
      () async {
        final plain = heldOrder('plain');
        final r = rig(seed: [plain]);
        r.detail.setActivityItem('ai_1', 'Janji Temu');
        await r.hold.resume(plain);
        expect(onTill(r), ('', null));
      },
    );

    test('a merge keeps the item of the till', () async {
      final source = linked('src', 'ai_s');
      final r = rig(seed: [source]);
      r.cart.add(product('c'));
      r.detail.setActivityItem('ai_t', 'Tujuan');

      expect(await r.hold.merge(source), MergeOutcome.merged);

      expect((await r.store.readAll()).single.activityItemId, 'ai_t');
      expect(onTill(r), ('ai_t', 'Tujuan'));
    });

    // Both ways the merged header reaches the till: with the customer unchanged, and with the
    // source's customer brought in.
    for (final customerId in [null, 'c1']) {
      test('a merge brings the item of the source to a till without one '
          '(customer $customerId)', () async {
        final source = linked('src', 'ai_s', customerId: customerId);
        final r = rig(seed: [source]);
        r.cart.add(product('c'));
        if (customerId != null) r.transport.fail(TransportException('offline'));

        await r.hold.merge(source);
        await Future<void>.delayed(Duration.zero);

        expect((await r.store.readAll()).single.activityItemId, 'ai_s');
        expect(onTill(r), ('ai_s', 'Label ai_s'));
      });
    }

    test('lines moved to a new basket leave the item with the till', () async {
      final mine = linked('mine', 'ai_1');
      final r = rig(seed: [mine]);
      await r.hold.resume(mine);

      await r.hold.moveLines({r.cart.lines.first.id: 1}, newLabel: 'Meja 9');

      final stored = await r.store.readAll();
      expect(
        stored.firstWhere((o) => o.label == 'Meja 9').activityItemId,
        isNull,
      );
      expect(stored.firstWhere((o) => o.id == 'mine').activityItemId, 'ai_1');
      expect(onTill(r).$1, 'ai_1');
    });

    test(
      'lines moved into a basket that exists leave it its own item',
      () async {
        final r = rig(seed: [linked('other', 'ai_o'), heldOrder('plain')]);
        await r.hold.refresh();
        r.cart
          ..add(product('c'))
          ..add(product('d'))
          ..add(product('e'));
        r.detail.setActivityItem('ai_t', 'Tujuan');

        await r.hold.moveLines({r.cart.lines.first.id: 1}, targetId: 'other');
        await r.hold.moveLines({r.cart.lines.first.id: 1}, targetId: 'plain');

        final stored = {for (final o in await r.store.readAll()) o.id: o};
        expect(stored['other']!.activityItemId, 'ai_o');
        expect(stored['plain']!.activityItemId, isNull);
      },
    );

    test('what is left of a split bill keeps the item, on the till and in its '
        'slot', () async {
      final mine = linked('mine', 'ai_1');
      final r = rig(seed: [mine]);
      await r.hold.resume(mine);
      r.cart.applyPaidPart(
        planSplit(r.cart.lines.toList(), {
          r.cart.lines.first.id: 1,
        }, r.cart.billDiscount),
      );

      await r.hold.keepRemaining();

      expect((await r.store.readAll()).single.activityItemId, 'ai_1');
      expect(onTill(r).$1, 'ai_1');
    });
  });

  group('visit charges', () {
    CartLine charge(String id, {String item = 'ai_1'}) => CartLine(
      id: 'line_$id',
      product: product('p_$id'),
      qty: 1.5,
      charge: CartCharge(id: id, itemId: item),
    );
    HeldOrder basket(
      String id,
      List<CartLine> lines, {
      List<String> removed = const [],
      String? visit,
    }) => heldOrder(
      id,
    ).copyWith(lines: lines, removedChargeIds: removed, activityItemId: visit);
    List<String?> charges(Iterable<CartLine> lines) => [
      for (final l in lines) l.charge?.id,
    ];

    test('holding and resuming keep them, with what was removed', () async {
      final r = rig();
      r.cart.placeVisitCharges('ai_1', [charge('c1'), charge('c2')]);
      r.cart.remove(r.cart.lines.first.id);

      await r.hold.hold(label: 'Sari');
      final stored = (await r.store.readAll()).single;
      expect(charges(stored.lines), ['c2']);
      expect(stored.removedChargeIds, ['c1']);
      expect(r.cart.removedChargeIds, isEmpty);

      await r.hold.resume(stored);
      expect(charges(r.cart.lines), ['c2']);
      expect(r.cart.lines.single.qty, 1.5);
      expect(r.cart.removedChargeIds, ['c1']);
    });

    test('a merge bills a charge one basket removed and the other still '
        'holds', () async {
      final source = basket('src', [charge('c1')], removed: ['c3']);
      final r = rig(seed: [source]);
      r.cart.placeVisitCharges('ai_1', [charge('c1'), charge('c2')]);
      r.cart.remove(r.cart.lines.first.id);

      expect(await r.hold.merge(source), MergeOutcome.merged);

      expect(charges(r.cart.lines), ['c2', 'c1']);
      expect(r.cart.removedChargeIds, ['c3']);
      expect((await r.store.readAll()).single.removedChargeIds, ['c3']);
    });

    test('moved into a basket without a visit take theirs along; the removals '
        'stay with the cart', () async {
      final r = rig(
        seed: [
          basket('plain', [charge('x', item: 'ai_9')]),
          basket('other', [charge('y', item: 'ai_9')], visit: 'ai_9'),
        ],
      );
      r.detail.setActivityItem('ai_1', 'Servis');
      r.cart
        ..placeVisitCharges('ai_1', [
          charge('c1'),
          charge('c2'),
          charge('c3'),
          charge('c4'),
        ])
        ..add(product('kopi'));
      r.cart.remove(r.cart.lines.first.id);

      Future<void> move(String? target) async {
        await r.hold.moveLines({r.cart.lines.first.id: 1}, targetId: target);
      }

      await move('plain');
      await move('other');
      await move(null);
      // A plain line takes no visit with it.
      await move(null);

      final stored = await r.store.readAll();
      HeldOrder of(String id) => stored.firstWhere((o) => o.id == id);
      expect(charges(of('plain').lines), ['x', 'c2']);
      expect(of('plain').activityItemId, 'ai_1');
      expect(of('plain').activityItemLabel, 'Servis');
      expect(of('other').activityItemId, 'ai_9');
      final fresh = stored
          .where((o) => o.id != 'plain' && o.id != 'other')
          .toList();
      expect([for (final o in fresh) o.activityItemId], ['ai_1', null]);
      expect(stored.expand((o) => o.removedChargeIds), ['c1']);
      expect(fresh.last.removedChargeIds, ['c1'], reason: 'the last line left');
      expect(r.cart.lines, isEmpty);
    });

    test('the rest of a split bill does not name the removals again', () async {
      final mine = basket(
        'mine',
        [charge('c1'), charge('c2')],
        removed: ['c0'],
      );
      final r = rig(seed: [mine]);
      await r.hold.resume(mine);
      r.cart.applyPaidPart(r.cart.planPart({r.cart.lines.first.id: 1}));

      await r.hold.keepRemaining();

      final kept = (await r.store.readAll()).single;
      expect(charges(kept.lines), ['c2']);
      expect(kept.removedChargeIds, isEmpty);
    });
  });
}
