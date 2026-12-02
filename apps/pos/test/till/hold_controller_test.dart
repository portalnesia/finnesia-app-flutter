/*
 * Copyright (c) Portalnesia - All Rights Reserved
 * Unauthorized copying of this file, via any medium is strictly prohibited
 * Proprietary and confidential
 * Written by Putu Aditya <aditya@portalnesia.com>
 */

import 'package:flutter_test/flutter_test.dart';
import 'package:pn_pos/src/datetime.dart';
import 'package:pn_pos/src/pos_cart.dart';
import 'package:pn_pos/src/pos_hold.dart';
import 'package:pn_pos/src/pos_hold_fake.dart';
import 'package:pn_pos/src/pos_split.dart';
import 'package:pn_pos/src/pos_transaction_detail.dart';
import 'package:pn_types/src/api/client.dart';
import 'package:pn_types/src/api/transport.dart';
import 'package:pn_types/src/api/transport_fake.dart';
import 'package:pn_types/src/native/analytics_fake.dart';
import 'package:pn_types/src/product.dart';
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

Rig rig({List<HeldOrder>? seed, DateTime? now}) {
  final store = FakeHoldOrderStore(seed);
  final analytics = FakeAnalytics();
  // A separate fake: the cart's own events (`item_added_to_cart`, ...) are not what this
  // controller's analytics tests assert on.
  final cart = CartController(analytics: FakeAnalytics());
  final transport = FakeApiTransport();
  final detail = TransactionDetailController(
    client: ApiClient(transport: transport, language: () => 'id'),
    outletId: 'out_1',
  );
  final hold = HoldController(
    store: store,
    outletId: 'out_1',
    cart: cart,
    detail: detail,
    analytics: analytics,
    now: () => now ?? noon,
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
  setUpAll(() async {
    // The label a basket gets when the cashier names none is the time, in the tablet's zone.
    await initializePosDateTime();
    useFixedLocalZone(const Duration(hours: 7));
  });

  group('holding the basket', () {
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
        final r = rig(seed: [heldOrder('h1', label: 'Meja 1')]);
        await r.hold.resume(heldOrder('h1', label: 'Meja 1'));
        r.cart.add(product('extra'));

        await r.hold.hold();

        final all = await r.store.readAll();
        expect(all, hasLength(1));
        expect(all.single.id, 'h1');
        expect(all.single.label, 'Meja 1');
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
      'a flat discount larger than the basket is stored as clamped',
      () async {
        final r = rig();
        r.cart.add(product('a', price: 1000));
        r.cart.setBillDiscount(const BillDiscount(amount: 9999));

        await r.hold.hold();

        expect((await r.store.readAll()).single.headerDiscount, 1000);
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
          seed: [
            heldOrder('a', goods: [product('a'), product('b')]),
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
      final target = heldOrder('tgt', label: 'Meja 1');
      final source = basket('src');
      final r = rig(seed: [target, source]);
      await r.hold.refresh();
      await r.hold.resume(target);

      final outcome = await r.hold.merge(source);

      expect(outcome, MergeOutcome.merged);
      final stored = await r.store.readAll();
      expect(stored.map((o) => o.id), ['tgt']);
      expect(stored.single.label, 'Meja 1');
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
      final target = heldOrder('tgt', label: 'Meja 2');
      final r = rig(seed: [target]);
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
      expect(stored.lines.map((l) => (l.product.id, l.qty)), [('a', 2)]);
      expect(r.cart.lines.map((l) => (l.product.id, l.qty)), [
        ('a', 1),
        ('b', 1),
      ]);
    });

    test(
      'into a new basket: created with the name given and no header',
      () async {
        final r = rig();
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
        final source = twoLines('src');
        final target = heldOrder('tgt', label: 'Meja 2');
        final r = rig(seed: [source, target]);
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
}
