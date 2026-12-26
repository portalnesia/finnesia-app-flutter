/*
 * Copyright (c) Portalnesia - All Rights Reserved
 * Unauthorized copying of this file, via any medium is strictly prohibited
 * Proprietary and confidential
 * Written by Putu Aditya <aditya@portalnesia.com>
 */

import 'package:flutter_test/flutter_test.dart';
import 'package:pn_pos/src/datetime.dart';
import 'package:pn_pos/src/pos_bundle_recipe.dart';
import 'package:pn_pos/src/pos_bundle_serial.dart';
import 'package:pn_pos/src/pos_cart.dart';
import 'package:pn_pos/src/pos_hold_fake.dart';
import 'package:pn_pos/src/pos_pending_sale.dart';
import 'package:pn_pos/src/pos_pending_sale_fake.dart';
import 'package:pn_pos/src/pos_transaction_detail.dart';
import 'package:pn_types/src/api/client.dart';
import 'package:pn_types/src/api/transport_fake.dart';
import 'package:pn_types/src/native/analytics_fake.dart';
import 'package:pn_types/src/pos.dart';
import 'package:pn_types/src/pos_serial.dart';
import 'package:pn_types/src/product.dart';
import 'package:pos/till/cart_controller.dart';
import 'package:pos/till/hold_controller.dart';
import 'package:pos/till/transaction_detail_controller.dart';
import 'package:pos/till/visit_billing.dart';

// What picking a visit does to the cart (`placeVisit` of `pos-cart-page.tsx`), joined to the real
// cart, detail and held baskets; only the stores are fakes.

Product product(String id, {ProductType? type}) => Product(
  id: id,
  name: 'Produk $id',
  unitId: 'unit_1',
  sellPrice: 10000,
  type: type,
);

ActivityItemForSale visit(String id) =>
    ActivityItemForSale(itemId: id, label: 'Servis $id');

POSActivityItem row(String id, {int charges = 0}) => POSActivityItem(
  id: id,
  typeName: 'Servis',
  activityDate: '2026-12-25',
  chargeCount: charges,
);

POSVisitLine line(String charge, {num qty = 1, Product? of}) => POSVisitLine(
  chargeId: charge,
  product: of ?? product('p_$charge'),
  quantity: qty,
);

POSActivityItemCharges answer(
  List<POSVisitLine> lines, {
  List<POSVisitUnavailable> unavailable = const [],
}) => POSActivityItemCharges(
  item: row('x'),
  lines: lines,
  unavailable: unavailable,
);

PendingSale queuedSale(String charge) => buildPendingSale(
  clientRef: 'REF_$charge',
  companyId: 'comp_1',
  outletId: 'out_1',
  cashierId: 'user_1',
  shiftId: null,
  transactionDate: '2026-12-25',
  lines: [
    CartLine(
      id: 'l',
      product: product('p'),
      qty: 1,
      charge: CartCharge(id: charge, itemId: 'ai_1'),
    ),
  ],
  payments: const [POSTenderDTO(method: 'CASH', amount: 10000)],
  discountAmount: 0,
);

typedef Rig = ({
  VisitBilling billing,
  CartController cart,
  TransactionDetailController detail,
  HoldController hold,
  FakeHoldOrderStore store,
  FakePendingSaleStore queue,
});

Rig rig({SerialRecipes? recipes}) {
  final cart = CartController(analytics: FakeAnalytics(), outletId: 'out_1');
  final detail = TransactionDetailController(
    client: ApiClient(transport: FakeApiTransport(), language: () => 'id'),
    outletId: 'out_1',
  );
  final store = FakeHoldOrderStore();
  final hold = HoldController(
    store: store,
    outletId: 'out_1',
    cart: cart,
    detail: detail,
    analytics: FakeAnalytics(),
    cashierId: null,
    serialRecipes: () => recipes,
  );
  final queue = FakePendingSaleStore();
  addTearDown(() {
    hold.dispose();
    detail.dispose();
    cart.dispose();
  });
  return (
    billing: VisitBilling(cart: cart, detail: detail, hold: hold, queue: queue),
    cart: cart,
    detail: detail,
    hold: hold,
    store: store,
    queue: queue,
  );
}

List<String?> charges(Iterable<CartLine> lines) => [
  for (final l in lines) l.charge?.id,
];

void main() {
  // A basket held without a name is called by the time.
  setUpAll(initializePosDateTime);

  test('a visit without charges is only named, as before', () async {
    final r = rig();
    r.cart.add(product('kopi'));
    expect(r.billing.needsRead(row('ai_1')), isFalse);

    final placed = await r.billing.place(visit('ai_1'), null, salesOn: false);

    expect(r.detail.detail.activityItemId, 'ai_1');
    expect([for (final l in r.cart.lines) l.product.id], ['kopi']);
    expect(await r.store.readAll(), isEmpty);
    expect(placed.stored, isTrue);
  });

  test('charges fill an empty till', () async {
    final r = rig();
    expect(r.billing.needsRead(row('ai_1', charges: 2)), isTrue);

    final placed = await r.billing.place(
      visit('ai_1'),
      answer([line('c1', qty: 0.5), line('c2')]),
      salesOn: false,
    );

    expect([for (final l in r.cart.lines) l.qty], [0.5, 1]);
    expect(charges(r.cart.lines), ['c1', 'c2']);
    expect(r.detail.detail.activityItemId, 'ai_1');
    expect(placed.heldAs, isNull);
  });

  test('a basket on the till is held first, under the name it had', () async {
    final r = rig();
    r.cart.add(product('kopi'));
    r.detail.setMemo('meja 4');

    final placed = await r.billing.place(
      visit('ai_1'),
      answer([line('c1')]),
      salesOn: false,
    );

    final held = (await r.store.readAll()).single;
    expect(placed.heldAs, held.label);
    expect(held.lines.single.product.id, 'kopi');
    expect(held.customerMemo, 'meja 4');
    expect(charges(r.cart.lines), ['c1']);
    expect(r.detail.detail.customerMemo, isEmpty);
  });

  test('a basket that cannot be held stays, and nothing is placed', () async {
    final r = rig();
    r.cart.add(product('kopi'));
    r.store.failWrite = true;

    final placed = await r.billing.place(
      visit('ai_1'),
      answer([line('c1')]),
      salesOn: false,
    );

    expect(placed.stored, isFalse);
    expect(r.cart.lines.single.product.id, 'kopi');
    expect(r.detail.detail.activityItemId, isEmpty);
  });

  test('a held basket with the visit is opened instead of billing '
      'twice', () async {
    final r = rig();
    await r.billing.place(visit('ai_1'), answer([line('c1')]), salesOn: false);
    await r.hold.hold(label: 'Sari');
    r.cart.add(product('kopi'));

    final placed = await r.billing.place(
      visit('ai_1'),
      answer([line('c1')]),
      salesOn: false,
    );

    expect(placed.opened, 'Sari');
    expect(placed.held, isEmpty, reason: 'it is the one on screen');
    expect(charges(r.cart.lines), ['c1']);
    expect(r.detail.detail.activityItemId, 'ai_1');
    // The coffee was parked, not lost.
    expect(r.hold.waiting.single.lines.single.product.id, 'kopi');
  });

  test(
    'the same visit again refreshes its charges and leaves the rest',
    () async {
      final r = rig();
      await r.billing.place(
        visit('ai_1'),
        answer([line('c1'), line('c2')]),
        salesOn: false,
      );
      r.cart.add(product('kopi'));
      // Everything was paid elsewhere, so the list shows none; it still has to be read.
      expect(r.billing.needsRead(row('ai_1')), isTrue);

      await r.billing.place(
        visit('ai_1'),
        answer([line('c2', qty: 3), line('c3')]),
        salesOn: false,
      );

      expect(charges(r.cart.lines), ['c2', null, 'c3']);
      expect(r.cart.lines.first.qty, 3);
      expect(await r.store.readAll(), isEmpty);
    },
  );

  test(
    'a visit named before its worker billed keeps the lines rung up',
    () async {
      final r = rig();
      await r.billing.place(visit('ai_1'), null, salesOn: false);
      r.cart.add(product('kopi'));

      await r.billing.place(
        visit('ai_1'),
        answer([line('c1')]),
        salesOn: false,
      );

      expect(charges(r.cart.lines), [null, 'c1']);
      expect(await r.store.readAll(), isEmpty);
    },
  );

  test('picked again leaves out what another held basket bills or '
      'removed', () async {
    final r = rig();
    await r.billing.place(
      visit('ai_1'),
      answer([line('c1'), line('c2'), line('c3')]),
      salesOn: false,
    );
    await r.hold.moveLines({r.cart.lines.first.id: 1}, newLabel: 'Istri');

    final again = await r.billing.place(
      visit('ai_1'),
      answer([line('c1'), line('c2'), line('c3')]),
      salesOn: false,
    );

    expect(charges(r.cart.lines), ['c2', 'c3']);
    expect(again.held, [(label: 'Istri', count: 1)]);
  });

  test('a charge paid by a sale still in the queue is not billed '
      'again', () async {
    final r = rig();
    await r.queue.enqueue(queuedSale('c1'));

    final placed = await r.billing.place(
      visit('ai_1'),
      answer([line('c1'), line('c2')]),
      salesOn: false,
    );

    expect(charges(r.cart.lines), ['c2']);
    expect(placed.queued, 1);

    r.queue.failRead = true;
    final unread = await r.billing.place(
      visit('ai_1'),
      answer([line('c2')]),
      salesOn: false,
    );
    expect(unread.queued, 0);

    // Sent, with or without a warning, its row is gone: the server's answer stands.
    r.queue.failRead = false;
    await r.queue.remove('REF_c1');
    final sent = await r.billing.place(
      visit('ai_1'),
      answer([line('c1'), line('c2')]),
      salesOn: false,
    );
    expect(charges(r.cart.lines), ['c2', 'c1']);
    expect(sent.queued, 0);
  });

  test('another visit without charges takes the first one\'s off', () async {
    final r = rig();
    await r.billing.place(visit('ai_1'), answer([line('c1')]), salesOn: false);
    r.cart.add(product('kopi'));

    await r.billing.place(visit('ai_2'), null, salesOn: false);

    expect([for (final l in r.cart.lines) l.product.id], ['kopi']);
    expect(r.detail.detail.activityItemId, 'ai_2');
  });

  test('names what this outlet cannot sell, once each', () async {
    final placed = await rig().billing.place(
      visit('ai_1'),
      answer(
        const [],
        unavailable: const [
          POSVisitUnavailable(chargeId: 'a', productName: 'Busi'),
          POSVisitUnavailable(chargeId: 'b', productName: 'Busi'),
          POSVisitUnavailable(chargeId: 'c', productName: 'Aki'),
        ],
      ),
      salesOn: false,
    );
    expect(placed.unavailable, ['Busi', 'Aki']);
  });

  test('a bundle gets its numbered components, like a tap gives it', () async {
    const phone = BundleSerialComponent(
      productId: 'hp',
      name: 'HP',
      tracking: SerialTracking.unique,
      perUnit: 1,
    );
    final r = rig(
      recipes: const SerialRecipes(
        tracking: {},
        bundles: {
          'paket': [phone],
        },
      ),
    );
    await r.billing.place(
      visit('ai_1'),
      answer([line('c1', of: product('paket', type: ProductType.bundle))]),
      salesOn: false,
    );
    expect(r.cart.lines.single.bundleComponents, [phone]);
  });

  group('releaseVisit', () {
    test('takes the visit and its charges off, and deletes nothing', () async {
      final r = rig();
      await r.billing.place(
        visit('ai_1'),
        answer([line('c1'), line('c2')]),
        salesOn: false,
      );
      r.cart.add(product('kopi'));
      r.cart.remove(r.cart.lines.first.id);
      expect(r.cart.removedChargeIds, ['c1']);

      expect(releaseVisit(r.cart, r.detail, 'ai_1'), isTrue);

      expect(charges(r.cart.lines), [null]);
      expect(r.cart.removedChargeIds, isEmpty);
      expect(r.detail.detail.activityItemId, isEmpty);
    });

    test('of a visit the sale does not name leaves the one it does', () {
      final r = rig();
      r.detail.setActivityItem('ai_1', 'Servis');
      r.cart
        ..placeVisitCharges('ai_1', [
          CartLine(
            id: 'a',
            product: product('a'),
            qty: 1,
            charge: const CartCharge(id: 'c1', itemId: 'ai_1'),
          ),
        ])
        ..placeVisitCharges('ai_2', [
          CartLine(
            id: 'b',
            product: product('b'),
            qty: 1,
            charge: const CartCharge(id: 'c2', itemId: 'ai_2'),
          ),
        ]);

      expect(releaseVisit(r.cart, r.detail, 'ai_2'), isTrue);

      expect(charges(r.cart.lines), ['c1']);
      expect(r.detail.detail.activityItemId, 'ai_1');
    });
  });
}
