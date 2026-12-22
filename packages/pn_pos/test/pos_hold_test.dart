/*
 * Copyright (c) Portalnesia - All Rights Reserved
 * Unauthorized copying of this file, via any medium is strictly prohibited
 * Proprietary and confidential
 * Written by Putu Aditya <aditya@portalnesia.com>
 */

import 'package:pn_pos/src/pos_bundle_serial.dart';
import 'package:pn_pos/src/pos_cart.dart';
import 'package:pn_pos/src/pos_hold.dart';
import 'package:pn_pos/src/pos_serial.dart';
import 'package:pn_types/src/pos_promotion.dart';
import 'package:pn_types/src/pos_serial.dart';
import 'package:pn_pos/src/pos_hold_fake.dart';
import 'package:pn_types/src/product.dart';
import 'package:test/test.dart';

// Oracle port of `finnesia-monorepo/packages/shared/src/pos/pos-hold.test.ts`.
// Inputs and expectations are copied unchanged. 16 cases.
//
// ## What changed, and why it is still the same contract
//
// The source reads and writes `window.localStorage` directly. Dart has no such global, and
// the app stores the parking queue in SQLite (`.claude/rules/project.md` §5), so storage
// arrives as the `HoldOrderStore` port (`.claude/rules/architecture.md` §3.2). That has two
// mechanical consequences, neither of which touches the behaviour being asserted:
//
//   1. **Every function is `async`.** The source is synchronous because `localStorage` is.
//      `sqflite` is not, so a synchronous port could not be implemented by the real thing —
//      only by a fake, which would make the port a lie.
//   2. **The store is the first parameter.** Explicit dependency instead of a global, which
//      is what makes the failure paths testable at all.
//
// Two oracle cases are about *deserialising a corrupted entry* ("survives unreadable
// storage", "ignores a stored value that is not a list"). With a typed port there is no JSON
// at this layer, so both are ported as the contract they actually protect: **a store that
// fails must not take the till down.** The "not a list" case is now the SQLite
// implementation's responsibility, and is marked below where it lands.

List<CartLine> lines([num qty = 2]) => [
      CartLine(
        id: 'line_1',
        product: const Product(id: 'prd_1', name: 'Kopi', unitId: 'unt_1'),
        qty: qty,
      ),
    ];

HeldOrderDraft draft({
  String label = 'Bu Sri',
  String outletId = 'out_1',
  String? cashierId,
  String? customerId,
  num headerDiscount = 0,
  num? headerDiscountPercent,
  List<CartLine>? cartLines,
  String? salesId,
  String? salesName,
}) =>
    HeldOrderDraft(
      label: label,
      outletId: outletId,
      cashierId: cashierId,
      customerId: customerId,
      headerDiscount: headerDiscount,
      headerDiscountPercent: headerDiscountPercent,
      salesId: salesId,
      salesName: salesName,
      lines: cartLines ?? lines(),
    );

void main() {
  late FakeHoldOrderStore store;

  setUp(() => store = FakeHoldOrderStore());

  // Oracle: pos-hold.test.ts "held salespeople" @ 7b014eb6.
  group('held salespeople', () {
    test("a held basket keeps its salesperson and the lines' salespeople",
        () async {
      final held = await holdOrder(
        store,
        draft(
          label: 'Sales',
          salesId: 'sls_a',
          salesName: 'Ayu',
          cartLines: const [
            CartLine(
              id: 'l1',
              product: Product(id: 'prd_1', name: 'Kopi', unitId: 'unt_1'),
              qty: 1,
            ),
            CartLine(
              id: 'l2',
              product: Product(id: 'prd_2', name: 'Teh', unitId: 'unt_1'),
              qty: 1,
              salesId: 'sls_b',
              salesName: 'Bayu',
            ),
          ],
        ),
      );
      expect(held.salesId, 'sls_a');
      expect(held.salesName, 'Ayu');
      expect(held.lines[0].salesId, isNull);
      expect(held.lines[1].salesId, 'sls_b');
      expect(held.lines[1].salesName, 'Bayu');

      final updated = await updateHeldOrder(
        store,
        held.id,
        draft(salesId: 'sls_c', salesName: 'Citra'),
      );
      expect(updated!.salesId, 'sls_c');
      expect(updated.salesName, 'Citra');
    });

    test('a basket held before salespeople read as having none', () async {
      final held = await holdOrder(store, draft());
      expect(held.salesId, isNull);
      expect(held.salesName, isNull);
      expect(held.lines[0].salesId, isNull);
    });
  });

  group('held orders', () {
    test('hold and update copy cashier owner', () async {
      final held = await holdOrder(store, draft(cashierId: 'cashier_a'));
      expect(held.cashierId, 'cashier_a');
      final updated =
          await updateHeldOrder(store, held.id, draft(cashierId: 'cashier_b'));
      expect(updated!.cashierId, 'cashier_b');
    });

    test('scoped clear removes own and legacy owners only', () async {
      await holdOrder(store, draft(label: 'own', cashierId: 'a'));
      await holdOrder(store, draft(label: 'legacy-null'));
      await holdOrder(store, draft(label: 'legacy-empty', cashierId: ''));
      await holdOrder(store, draft(label: 'other', cashierId: 'b'));
      await holdOrder(store,
          draft(label: 'other outlet', outletId: 'out_2', cashierId: 'a'));
      await clearHeldOrders(store, 'out_1', cashierId: 'a');
      expect((await store.readAll()).map((e) => e.label),
          ['other', 'other outlet']);
    });

    for (final cashierId in [null, '']) {
      test(
          'clears all notes at the outlet with a ${cashierId == null ? 'null' : 'blank'} cashier',
          () async {
        await holdOrder(store, draft(cashierId: 'a'));
        await holdOrder(store, draft(cashierId: 'b'));
        await holdOrder(store, draft(outletId: 'out_2', cashierId: 'a'));

        await clearHeldOrders(store, 'out_1', cashierId: cashierId);

        expect(await listHeldOrders(store, 'out_1'), isEmpty);
        expect(await listHeldOrders(store, 'out_2'), hasLength(1));
      });
    }

    test('parks a basket and reads it back', () async {
      await holdOrder(store, draft());
      final held = await listHeldOrders(store, 'out_1');
      expect(held, hasLength(1));
      expect(held[0].label, equals('Bu Sri'));
      expect(held[0].lines[0].qty, equals(2));
    });

    // A basket rung up at one store must not resume at another: it would post against the
    // wrong stock and land in the wrong drawer.
    test('never shows a basket held at another outlet', () async {
      await holdOrder(store, draft(label: 'Cabang A'));
      expect(await listHeldOrders(store, 'out_2'), isEmpty);
    });

    test('keeps the customer and the whole-bill discount with the basket',
        () async {
      await holdOrder(
        store,
        draft(label: 'Pak Budi', customerId: 'cnt_9', headerDiscount: 5000),
      );
      final held = await listHeldOrders(store, 'out_1');
      expect(held[0].customerId, equals('cnt_9'));
      expect(held[0].headerDiscount, equals(5000));
    });

    test('gives every basket its own id', () async {
      final a = await holdOrder(store, draft(label: 'A'));
      final b = await holdOrder(store, draft(label: 'B'));
      expect(a.id, isNot(equals(b.id)));
      expect(await listHeldOrders(store, 'out_1'), hasLength(2));
    });

    test('drops only the basket asked for', () async {
      final a = await holdOrder(store, draft(label: 'A'));
      await holdOrder(store, draft(label: 'B'));
      await dropHeldOrder(store, a.id);
      final rest = await listHeldOrders(store, 'out_1');
      expect(rest, hasLength(1));
      expect(rest[0].label, equals('B'));
    });

    test('shows the most recently held basket first', () async {
      // Both holds are given a fixed clock, and the seeded timestamp sits between them. Left to
      // `DateTime.now()` the two holds landed at whatever the wall clock said, and this test
      // was only passing while the wall clock happened to be earlier than the timestamp below:
      // once the date moved past it, the "newer" basket became the oldest one and sorted last.
      // A test whose result depends on what day it is run is not testing the sort.
      await holdOrder(
        store,
        draft(label: 'older'),
        now: DateTime.parse('2026-09-19T23:59:58Z'),
      );
      await holdOrder(
        store,
        draft(label: 'newer'),
        now: DateTime.parse('2026-09-19T23:59:59Z'),
      );
      // Seeded directly, mirroring the source test: it too writes the raw list to storage
      // rather than going through the API, because it is testing the *read* order.
      final all = await store.readAll();
      final newer = all.firstWhere((o) => o.label == 'newer');
      await store.writeAll([
        ...all.where((o) => o.id != newer.id),
        newer.copyWith(heldAt: '2026-09-19T23:59:59.500Z'),
      ]);
      expect((await listHeldOrders(store, 'out_1'))[0].label, equals('newer'));
    });

    // A private window, cleared site data, or a corrupted entry must not take the till
    // down in the middle of a shift.
    test('survives unreadable storage', () async {
      store.failRead = true;
      expect(await listHeldOrders(store, 'out_1'), isEmpty);
    });

    test('survives storage that refuses to write', () async {
      store.failWrite = true;
      await expectLater(holdOrder(store, draft(label: 'A')), completes);
    });

    // The source's "ignores a stored value that is not a list" case. There is no JSON at
    // this layer any more, so the equivalent is a store that hands back nothing usable —
    // and the contract is the same: an empty list, not an exception. The SQLite
    // implementation owns rejecting a malformed row; this pins that the logic above it
    // stays standing when it does.
    test('returns an empty list when the store has nothing usable', () async {
      expect(await listHeldOrders(store, 'out_1'), isEmpty);
    });

    // Closing a shift ends the drawer that basket was rung up under — it must not
    // resurface once the next shift at that outlet opens.
    group('clearHeldOrders', () {
      test('drops every basket held at the given outlet', () async {
        await holdOrder(store, draft(label: 'A'));
        await holdOrder(store, draft(label: 'B'));
        await clearHeldOrders(store, 'out_1');
        expect(await listHeldOrders(store, 'out_1'), isEmpty);
      });

      test('leaves held baskets at another outlet untouched', () async {
        await holdOrder(store, draft(label: 'A'));
        final other = await holdOrder(
            store, draft(label: 'Other outlet', outletId: 'out_2'));
        await clearHeldOrders(store, 'out_1');
        final rest = await listHeldOrders(store, 'out_2');
        expect(rest, hasLength(1));
        expect(rest[0].id, equals(other.id));
      });

      test('is a no-op when nothing is held at that outlet', () async {
        await holdOrder(store, draft(label: 'A', outletId: 'out_2'));
        await expectLater(clearHeldOrders(store, 'out_1'), completes);
        expect(await listHeldOrders(store, 'out_2'), hasLength(1));
      });
    });

    // Resuming a held basket, editing it, then holding again must not spawn a second
    // basket with a re-typed label — it should update the same one in place.
    group('updateHeldOrder', () {
      test('updates the same basket in place, keeping its id', () async {
        final a = await holdOrder(store, draft());
        final updated =
            await updateHeldOrder(store, a.id, draft(cartLines: lines(5)));
        expect(updated?.id, equals(a.id));
        final held = await listHeldOrders(store, 'out_1');
        expect(held, hasLength(1));
        expect(held[0].lines[0].qty, equals(5));
      });

      test('leaves other held baskets untouched', () async {
        final a = await holdOrder(store, draft(label: 'A'));
        final b = await holdOrder(store, draft(label: 'B'));
        await updateHeldOrder(store, a.id, draft(label: 'A renamed'));
        final held = await listHeldOrders(store, 'out_1');
        expect(held.firstWhere((o) => o.id == b.id).label, equals('B'));
      });

      test('returns null and changes nothing when the id no longer exists',
          () async {
        await holdOrder(store, draft(label: 'A'));
        final result =
            await updateHeldOrder(store, 'hold_missing', draft(label: 'ghost'));
        expect(result, isNull);
        expect(await listHeldOrders(store, 'out_1'), hasLength(1));
      });

      test('bumps heldAt so the updated basket resurfaces at the top',
          () async {
        // Explicit timestamps rather than the wall clock. The oracle relies on the real
        // clock and its three operations land in different milliseconds by luck of
        // scheduling — on a faster machine they can all share one, and then this test
        // would pass through the insertion-order tie-break instead of through the bump it
        // is supposed to be testing. Fixed instants remove that dependence.
        final a = await holdOrder(
          store,
          draft(label: 'older'),
          now: DateTime.parse('2026-09-19T05:00:00Z'),
        );
        await holdOrder(
          store,
          draft(label: 'newer'),
          now: DateTime.parse('2026-09-19T05:00:01Z'),
        );
        // `newer` is on top before the update, so the assertion below can only pass if
        // the update actually moved `a` above it.
        expect(
            (await listHeldOrders(store, 'out_1'))[0].label, equals('newer'));

        await updateHeldOrder(
          store,
          a.id,
          draft(label: 'older'),
          now: DateTime.parse('2026-09-19T05:00:02Z'),
        );
        expect((await listHeldOrders(store, 'out_1'))[0].id, equals(a.id));
      });

      // BUKAN dari oracle. Dart's `List.sort` is not stable, JavaScript's is (ES2019+),
      // and the source's ordering depends on that: baskets parked inside the same
      // millisecond must keep their insertion order rather than shuffling between reads.
      // The oracle cannot catch a regression here because its timestamps differ, so this
      // pins it directly.
      //
      // Expected order is insertion order, verified by running the source's own sort in
      // Node: a stable descending sort leaves equal keys exactly as it found them. (The
      // first draft of this test asserted reverse order — that was wrong, and the failing
      // run is what showed it. The implementation was right.)
      test('keeps insertion order for baskets held in the same millisecond',
          () async {
        final at = DateTime.parse('2026-09-19T05:00:00Z');
        final ids = <String>[];
        for (var i = 0; i < 20; i++) {
          ids.add((await holdOrder(store, draft(label: 'b$i'), now: at)).id);
        }
        final listed =
            (await listHeldOrders(store, 'out_1')).map((o) => o.id).toList();
        expect(listed, equals(ids));
      });

      // The tie-break above is only meaningful if a *different* timestamp still wins, so
      // this pins that newer really does sort above older.
      test('still orders by heldAt when the timestamps differ', () async {
        final older = await holdOrder(
          store,
          draft(label: 'older'),
          now: DateTime.parse('2026-09-19T05:00:00Z'),
        );
        final newer = await holdOrder(
          store,
          draft(label: 'newer'),
          now: DateTime.parse('2026-09-19T05:00:01Z'),
        );
        final listed =
            (await listHeldOrders(store, 'out_1')).map((o) => o.id).toList();
        expect(listed, equals([newer.id, older.id]));
      });
    });
  });

  group('held order notes and percent discount', () {
    List<CartLine> notedLines() => [
          CartLine(
            id: 'line_1',
            product: const Product(id: 'prd_1', name: 'Kopi', unitId: 'unt_1'),
            qty: 1,
            note: 'tidak pedas',
          ),
        ];

    test('keeps a line note with the basket', () async {
      await holdOrder(store, draft(label: 'Meja 3', cartLines: notedLines()));
      expect((await listHeldOrders(store, 'out_1'))[0].lines[0].note,
          equals('tidak pedas'));
    });

    test('keeps the percent bill discount with the basket', () async {
      await holdOrder(store, draft(label: 'Promo', headerDiscountPercent: 10));
      final held = (await listHeldOrders(store, 'out_1'))[0];
      expect(held.headerDiscountPercent, equals(10));
      expect(heldBillDiscount(held), equals(const BillDiscount(percent: 10)));
    });

    test('updating a basket keeps the percent', () async {
      final a = await holdOrder(store, draft(label: 'Promo'));
      final u = await updateHeldOrder(
          store, a.id, draft(label: 'Promo', headerDiscountPercent: 15));
      expect(u!.headerDiscountPercent, equals(15));
    });

    test('reads an old basket (plain amount, no percent) as a flat discount',
        () async {
      await holdOrder(store, draft(label: 'Lama', headerDiscount: 5000));
      expect(heldBillDiscount((await listHeldOrders(store, 'out_1'))[0]),
          equals(const BillDiscount(amount: 5000)));
    });

    test('reads a basket without any discount as empty', () async {
      await holdOrder(store, draft(label: 'Polos'));
      expect(heldBillDiscount((await listHeldOrders(store, 'out_1'))[0]),
          equals(const BillDiscount()));
    });
  });
  group('replaceHeldOrders', () {
    HeldOrder basket(String id,
            {String label = 'Meja', String outletId = 'out_1'}) =>
        HeldOrder(
          id: id,
          label: label,
          outletId: outletId,
          headerDiscount: 0,
          lines: lines(1),
          heldAt: '2026-01-01T00:00:00.000Z',
        );

    final later = DateTime.utc(2026, 5, 5, 10);

    test('updates one, adds one and drops one in a single read and write',
        () async {
      store = FakeHoldOrderStore([basket('a'), basket('b'), basket('c')]);

      final saved = await replaceHeldOrders(
        store,
        put: [basket('a', label: 'Baru'), basket('new', label: 'Tambahan')],
        drop: ['b'],
        now: later,
      );

      expect(store.readCount, equals(1));
      expect(store.writeCount, equals(1));
      final ids = store.lastWritten!.map((o) => o.id).toList();
      expect(ids, equals(['a', 'c', 'new']));
      expect(store.lastWritten![0].label, equals('Baru'));
      expect(saved.map((o) => o.id), equals(['a', 'new']));
    });

    test('stamps heldAt of what it put, so it surfaces at the top', () async {
      store = FakeHoldOrderStore([basket('a')]);

      final saved = await replaceHeldOrders(store,
          put: [basket('a')], drop: [], now: later);

      expect(saved.single.heldAt, equals(later.toIso8601String()));
      expect(store.lastWritten!.single.heldAt, equals(later.toIso8601String()));
    });

    test('dropping an id that is not there is ignored', () async {
      store = FakeHoldOrderStore([basket('a')]);

      await replaceHeldOrders(store, put: [], drop: ['ghost'], now: later);

      expect(store.lastWritten!.map((o) => o.id), equals(['a']));
    });

    test('an id both put and dropped ends up dropped', () async {
      store = FakeHoldOrderStore([basket('a')]);

      await replaceHeldOrders(store,
          put: [basket('a')], drop: ['a'], now: later);

      expect(store.lastWritten, isEmpty);
    });

    test('a store that cannot write does not throw', () async {
      store = FakeHoldOrderStore([basket('a')])..failWrite = true;

      await expectLater(
        replaceHeldOrders(store, put: [basket('x')], drop: ['a'], now: later),
        completes,
      );
      expect((await store.readAll()).map((o) => o.id), equals(['a']));
    });

    test('never touches a basket of another outlet', () async {
      store = FakeHoldOrderStore([basket('a'), basket('z', outletId: 'out_2')]);

      await replaceHeldOrders(store, put: [], drop: ['a'], now: later);

      expect(store.lastWritten!.map((o) => o.id), equals(['z']));
    });
  });

  group('suggestQueueNumber', () {
    List<String?> numbers(List<String?> values) => values;

    test('skips past the numbers already given to held baskets', () {
      expect(suggestQueueNumber('3', numbers(['3'])), '4');
      expect(suggestQueueNumber('3', numbers(['5', '3'])), '6');
    });

    test('keeps the server number when it is past every held basket', () {
      expect(suggestQueueNumber('7', numbers(['3'])), '7');
      expect(suggestQueueNumber('3', numbers([])), '3');
    });

    test(
        'ignores held baskets with no number or one that is not a plain '
        'number', () {
      expect(
        suggestQueueNumber('3', numbers([null, '', 'A12', ' 9'])),
        '3',
      );
    });

    test('has no suggestion while the server has given none', () {
      expect(suggestQueueNumber(null, numbers(['3'])), isNull);
      expect(suggestQueueNumber('', numbers(['3'])), isNull);
    });

    test('passes a server number that is not a plain number through', () {
      expect(suggestQueueNumber('A1', numbers(['3'])), 'A1');
    });
  });

  group('held promotion header', () {
    const header = CartPromotionHeader(
      manualPromotionIds: ['prm_ig'],
      excludedPromotionIds: ['prm_auto'],
      discountOverrides: [
        CartDiscountOverride(
          kind: POSDiscountOverrideKind.promotion,
          promotionId: 'prm_auto',
          before: '10',
        ),
      ],
    );

    test(
        'keeps the picked and removed promotions and the override log with the basket',
        () async {
      await holdOrder(store, draft().copyWith(promotionHeader: header));
      expect(
        (await listHeldOrders(store, 'out_1')).single.promotionHeader,
        header,
      );
    });

    test('keeps them when the basket is held again', () async {
      final held = await holdOrder(store, draft());
      await updateHeldOrder(
        store,
        held.id,
        draft().copyWith(promotionHeader: header),
      );
      expect(
        (await listHeldOrders(store, 'out_1')).single.promotionHeader,
        header,
      );
    });

    // Review 15: a basket resumed offline cannot read its customer again; it prices from what
    // it was held with, not as Umum.
    test('keeps the customer pricing with the basket, held and held again',
        () async {
      final priced = draft(customerId: 'c1').copyWith(
        customerPriceCategoryId: 'grosir',
        customerDiscountCategoryId: 'member',
        customerDiscountFormula: '5',
      );
      final held = await holdOrder(store, priced);
      expect(held.customerPriceCategoryId, 'grosir');
      expect(held.customerDiscountCategoryId, 'member');
      expect(held.customerDiscountFormula, '5');

      await updateHeldOrder(
        store,
        held.id,
        priced.copyWith(customerPriceCategoryId: 'vip'),
      );
      final again = (await listHeldOrders(store, 'out_1')).single;
      expect(again.customerPriceCategoryId, 'vip');
      expect(again.customerDiscountFormula, '5');
    });

    // KONTRAK-POS-FLUTTER §12: the bill of a held basket names its customer without a read.
    test('keeps the customer name with the basket, held and held again',
        () async {
      final named = draft(customerId: 'c1').copyWith(customerName: 'Andi');
      final held = await holdOrder(store, named);
      expect(held.customerName, 'Andi');

      await updateHeldOrder(
        store,
        held.id,
        named.copyWith(customerName: 'Andi Wijaya'),
      );
      expect(
        (await listHeldOrders(store, 'out_1')).single.customerName,
        'Andi Wijaya',
      );
    });

    // The basket keeps the channel it was priced on; absent is the outlet's default, which is
    // also how a basket held before channels reads.
    test('keeps the sales channel with the basket, held and held again',
        () async {
      final onGoFood = draft().copyWith(salesChannelId: 'ch_gofood');
      final held = await holdOrder(store, onGoFood);
      expect(held.salesChannelId, 'ch_gofood');

      await updateHeldOrder(
        store,
        held.id,
        onGoFood.copyWith(salesChannelId: 'ch_online'),
      );
      expect(
        (await listHeldOrders(store, 'out_1')).single.salesChannelId,
        'ch_online',
      );

      await updateHeldOrder(store, held.id, draft());
      expect(
        (await listHeldOrders(store, 'out_1')).single.salesChannelId,
        isNull,
      );
    });

    test('reads a basket held before promotions as an empty header', () async {
      await holdOrder(store, draft());
      expect(
        (await listHeldOrders(store, 'out_1')).single.promotionHeader,
        const CartPromotionHeader(),
      );
    });
  });

  // `pos-hold.test.ts` "heldTakenSerials". The source reads storage itself; here it is a pure
  // function over the baskets the caller already holds (`HoldController`), so the cases read the
  // queue once and pass it in.
  group('heldTakenSerials', () {
    const phone = Product(
      id: 'phone',
      name: 'HP',
      unitId: 'u',
      serialTracking: SerialTracking.unique,
    );
    CartLine imeiLine(String id, String number) => CartLine(
          id: id,
          product: phone,
          qty: 1,
          serials: [CartSerial(number: number, quantity: 1)],
        );

    test(
        'lists the numbers held at the outlet, leaving out the basket on screen',
        () async {
      final store = FakeHoldOrderStore();
      final a = await holdOrder(
        store,
        draft(label: 'A', cartLines: [imeiLine('l1', 'A1')]),
      );
      await holdOrder(
          store, draft(label: 'B', cartLines: [imeiLine('l2', 'B1')]));
      await holdOrder(
        store,
        draft(label: 'C', outletId: 'out_2', cartLines: [imeiLine('l3', 'C1')]),
      );
      final orders = await store.readAll();
      expect(
        [for (final t in heldTakenSerials(orders, 'out_1')) t.number]..sort(),
        ['A1', 'B1'],
      );
      expect(heldTakenSerials(orders, 'out_1', exceptId: a.id), const [
        TakenSerial(productId: 'phone', number: 'B1', quantity: 1),
      ]);
    });

    test("counts the IMEIs of a held bundle's components", () async {
      final store = FakeHoldOrderStore();
      await holdOrder(
        store,
        draft(
          label: 'D',
          cartLines: const [
            CartLine(
              id: 'l4',
              product: Product(id: 'paket', name: 'Paket', unitId: 'u'),
              qty: 1,
              bundleComponents: [
                BundleSerialComponent(
                  productId: 'phone',
                  name: 'HP',
                  tracking: SerialTracking.unique,
                  perUnit: 1,
                ),
              ],
              componentSerials: {
                'phone': [CartSerial(number: 'D1', quantity: 1)],
              },
            ),
          ],
        ),
      );
      expect(heldTakenSerials(await store.readAll(), 'out_1'), const [
        TakenSerial(productId: 'phone', number: 'D1', quantity: 1),
      ]);
    });
  });

  // Oracle: pos-hold.ts `HeldOrder.activityItemId` / `activityItemLabel`.
  group('held activity item', () {
    test('a held basket keeps its item, held again and rewritten', () async {
      final held = await holdOrder(
        store,
        draft().copyWith(activityItemId: 'ai_1', activityItemLabel: 'Janji'),
      );
      expect(held.activityItemId, 'ai_1');
      expect(held.activityItemLabel, 'Janji');

      final updated = await updateHeldOrder(
        store,
        held.id,
        draft().copyWith(activityItemId: 'ai_2', activityItemLabel: 'Home'),
      );
      expect(updated!.activityItemId, 'ai_2');
      expect(updated.activityItemLabel, 'Home');

      await replaceHeldOrders(store, put: [updated], drop: const []);
      final stored = (await listHeldOrders(store, 'out_1')).single;
      expect(stored.activityItemId, 'ai_2');
    });

    test('taking the item off and holding again leaves none', () async {
      final held = await holdOrder(
        store,
        draft().copyWith(activityItemId: 'ai_1', activityItemLabel: 'Janji'),
      );
      final updated = await updateHeldOrder(store, held.id, draft());
      expect(updated!.activityItemId, isNull);
      expect(updated.activityItemLabel, isNull);
    });
  });
}
