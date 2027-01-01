/*
 * Copyright (c) Portalnesia - All Rights Reserved
 * Unauthorized copying of this file, via any medium is strictly prohibited
 * Proprietary and confidential
 * Written by Putu Aditya <aditya@portalnesia.com>
 */

import 'package:pn_pos/src/permissions.dart';
import 'package:pn_pos/src/pos_addon.dart';
import 'package:pn_pos/src/pos_cart.dart';
import 'package:pn_pos/src/pos_hold.dart';
import 'package:pn_pos/src/pos_merge.dart';
import 'package:pn_pos/src/pos_pending_sale.dart';
import 'package:pn_pos/src/pos_promotion.dart';
import 'package:pn_pos/src/pos_serial.dart';
import 'package:pn_pos/src/pos_split.dart';
import 'package:pn_pos/src/pos_visit_charge.dart';
import 'package:pn_types/src/pos.dart';
import 'package:pn_types/src/pos_serial.dart';
import 'package:pn_types/src/product.dart';
import 'package:test/test.dart';

// The bill a worker wrote for a visit, as cart lines. The same cases under the same names as
// `finnesia-monorepo/packages/shared/src/pos/pos-visit-charge.test.ts` (43); the group at the end
// is this till's own.

Product product(String id, {SerialTracking? tracking}) => Product(
      id: id,
      name: id,
      sellPrice: 1000,
      unitId: 'unit_1',
      serialTracking: tracking,
    );

POSVisitLine row(
  String id,
  String productId,
  num quantity, {
  String? note,
  NamedRef? sales,
  Product? of,
}) =>
    POSVisitLine(
      chargeId: id,
      product: of ?? product(productId),
      quantity: quantity,
      note: note,
      sales: sales,
    );

CartLine plain(String id, String productId, [num qty = 1]) =>
    CartLine(id: id, product: product(productId), qty: qty);

CartLine charged(
  String id,
  String productId, [
  num qty = 1,
  String itemId = 'item_a',
]) =>
    plain(id, productId, qty)
        .copyWith(charge: CartCharge(id: 'ch_$id', itemId: itemId));

CartLine addonOf(String menuId, {int perUnit = 1}) => plain('x', 'p9').copyWith(
      addon: CartAddon(
        parentId: menuId,
        groupId: 'g',
        optionId: 'o',
        perUnit: perUnit,
      ),
    );

HeldOrder held(String id, List<CartLine> lines) => HeldOrder(
      id: id,
      label: id,
      outletId: 'o1',
      headerDiscount: 0,
      lines: lines,
      heldAt: '2026-12-25T00:00:00.000Z',
    );

List<String> ids(List<CartLine> lines) => [for (final l in lines) l.id];

const a = CartSerial(number: 'A');
const b = CartSerial(number: 'B');

void main() {
  group('visitChargeLines', () {
    test('keeps a fractional quantity as the worker wrote it', () {
      expect(
        visitChargeLines('item_a', [row('c1', 'p1', 0.5)]).single.qty,
        0.5,
      );
    });

    test('carries the note, the product and the charge', () {
      final l = visitChargeLines('item_a', [row('c1', 'p1', 2, note: ' kiri ')])
          .single;
      expect(l.qty, 2);
      expect(l.note, 'kiri');
      expect(l.charge, const CartCharge(id: 'c1', itemId: 'item_a'));
      expect(l.product.id, 'p1');
    });

    test('names the salesperson only while Komisi Sales is on', () {
      final rows = [
        row('c1', 'p1', 1, sales: const NamedRef(id: 's1', name: 'Dewi')),
      ];
      final on = visitChargeLines('item_a', rows, salesOn: true).single;
      expect((on.salesId, on.salesName), ('s1', 'Dewi'));
      expect(visitChargeLines('item_a', rows).single.salesId, isNull);
    });

    test(
      'keeps two charges of the same product as two lines with ids of their '
      'own',
      () {
        final lines = visitChargeLines(
          'item_a',
          [row('c1', 'p1', 1), row('c2', 'p1', 1)],
        );
        expect(lines, hasLength(2));
        expect(lines[0].id, isNot(lines[1].id));
      },
    );
  });

  group('chargeLocked', () {
    test('locks a charged line for a cashier without the permission', () {
      expect(chargeLocked(charged('a', 'p1'), mayEdit: false), isTrue);
    });
    test('leaves it open with the permission', () {
      expect(chargeLocked(charged('a', 'p1'), mayEdit: true), isFalse);
    });
    test('never locks an ordinary line', () {
      expect(chargeLocked(plain('a', 'p1'), mayEdit: false), isFalse);
    });
  });

  group('withoutVisitCharges', () {
    test('takes off the lines of that visit only', () {
      final lines = [
        charged('a', 'p1'),
        plain('b', 'p1'),
        charged('c', 'p2', 1, 'item_b'),
      ];
      expect(ids(withoutVisitCharges(lines, 'item_a')), ['b', 'c']);
    });
    test('takes the add-ons of a charged menu with it', () {
      final lines = [charged('a', 'p1'), addonOf('a'), plain('b', 'p2')];
      expect(ids(withoutVisitCharges(lines, 'item_a')), ['b']);
    });
  });

  group('heldWithVisit', () {
    test('finds the held basket that carries a charge of the visit', () {
      final orders = [
        held('h1', [plain('a', 'p1')]),
        held('h2', [plain('b', 'p1'), charged('c', 'p2')]),
      ];
      expect(heldWithVisit(orders, 'item_a')?.id, 'h2');
    });
    test('does not count a basket that only names the visit', () {
      final named =
          held('h1', [plain('a', 'p1')]).copyWith(activityItemId: 'item_a');
      expect(heldWithVisit([named], 'item_a'), isNull);
    });
  });

  group('refreshVisitCharges', () {
    List<CartLine> fresh(List<POSVisitLine> rows) =>
        visitChargeLines('item_a', rows);

    test(
      'updates a charge in place, keeping its line id and discount, and leaves '
      'other lines alone',
      () {
        final lines = [
          plain('b', 'p1'),
          charged('a', 'p2').copyWith(discountPercent: 10),
          plain('c', 'p3'),
        ];
        final out = refreshVisitCharges(
          lines,
          'item_a',
          fresh([row('ch_a', 'p2', 3, note: 'baru')]),
        );
        expect(ids(out), ['b', 'a', 'c']);
        expect(out[1].qty, 3);
        expect(out[1].note, 'baru');
        expect(out[1].discountPercent, 10);
      },
    );
    test('adds a new charge at the end and drops one that is gone', () {
      final out = refreshVisitCharges(
        [charged('a', 'p1'), plain('b', 'p2')],
        'item_a',
        fresh([row('ch_new', 'p3', 1)]),
      );
      expect([for (final l in out) l.product.id], ['p2', 'p3']);
    });
    test('keeps the charges of another visit', () {
      final lines = [charged('z', 'p1', 1, 'item_b')];
      expect(ids(refreshVisitCharges(lines, 'item_a', const [])), ['z']);
    });
    test('clears a note the worker took off', () {
      final out = refreshVisitCharges(
        [charged('a', 'p1').copyWith(note: 'lama')],
        'item_a',
        fresh([row('ch_a', 'p1', 1)]),
      );
      expect(out.single.note, isNull);
    });
    test('keeps the numbers that still fit when the quantity goes down', () {
      final p = product('p1', tracking: SerialTracking.unique);
      final line =
          charged('a', 'p1', 2).copyWith(product: p, serials: const [a, b]);
      final out = refreshVisitCharges(
        [line],
        'item_a',
        fresh([row('ch_a', 'p1', 1, of: p)]),
      );
      expect([for (final s in out.single.serials!) s.number], ['A']);
    });
    test('keeps the add-ons of a charge in step with its quantity', () {
      final out = refreshVisitCharges(
        [charged('a', 'p1'), addonOf('a', perUnit: 2)],
        'item_a',
        fresh([row('ch_a', 'p1', 3)]),
      );
      expect([for (final l in out) l.qty], [3, 6]);
    });
  });

  group('a charge in another unit', () {
    Product noodles({
      num content = 40,
      SerialTracking? tracking,
      bool sold = true,
    }) =>
        product('p1', tracking: tracking).copyWith(
          units: [
            if (sold)
              ProductOtherUnit(
                unitId: 'dus',
                quantity: content,
                sort: 1,
                unit: const ProductUnit(id: 'dus', name: 'Dus'),
              ),
          ],
        );
    List<CartLine> inDus([Product? of]) => visitChargeLines('item_a', [
          row('c1', 'p1', 2, of: of ?? noodles())
              .copyWith(unitId: 'dus', unitFactor: 40),
        ]);

    test('comes in the unit and content the worker wrote', () {
      final l = inDus().single;
      expect((l.qty, l.unitId, l.unitFactor), (2, 'dus', 40));
      expect(lineBaseQty(l), 80);
      final item = posCheckoutItems([l], taxEnabled: false).single;
      expect((item.quantity, item.unitId, item.unitFactor), (2, 'dus', 40));
      expect(item.activityChargeId, 'c1');
    });
    test('a base charge carries no unit', () {
      final l = visitChargeLines('item_a', [row('c1', 'p1', 3)]).single;
      expect((l.unitId, l.unitFactor), (null, null));
    });
    test('a charge in the own unit, named with its content, carries no unit',
        () {
      final named =
          row('c1', 'p1', 3).copyWith(unitId: 'unit_1', unitFactor: 1);
      final l = visitChargeLines('item_a', [named]).single;
      expect((l.unitId, l.unitFactor), (null, null));
    });
    test(
        'picked again takes the unit the worker changed it to, and drops the price of the old one',
        () {
      final before = [
        visitChargeLines('item_a', [row('c1', 'p1', 80)])
            .single
            .copyWith(unitPrice: 900, discountPercent: 10),
      ];
      final l = refreshVisitCharges(before, 'item_a', inDus()).single;
      expect((l.qty, l.unitId, l.unitFactor), (2, 'dus', 40));
      expect(l.discountPercent, 10);
      expect(l.unitPrice, isNull);
    });
    test(
        'keeps its content when the product holds another one now, until the cashier takes that',
        () {
      final lines = inDus(noodles(content: 48));
      expect(staleLineUnit(lines[0]), const StaleLineUnit.content(48));
      final taken = takeChargeContent(
        [lines[0].copyWith(unitPrice: 40000)],
        lines[0].id,
      ).single;
      expect((taken.qty, taken.unitId, taken.unitFactor), (2, 'dus', 48));
      expect(taken.charge?.id, 'c1');
      expect(taken.unitPrice, isNull);
    });
    test('only the content can be taken: another unit stays refused', () {
      final lines = inDus();
      const own = CartUnit(unitId: 'unit_1', factor: 1);
      expect(setLineUnit(lines, lines[0].id, own), lines);
      expect(takeChargeContent(lines, lines[0].id), lines);
      final removed = inDus(noodles(sold: false));
      expect(takeChargeContent(removed, removed[0].id), removed);
    });
    test(
        'a smaller content keeps the numbers that fit, and the quantity the worker wrote',
        () {
      final line = inDus(noodles(content: 1, tracking: SerialTracking.unique))
          .single
          .copyWith(
        id: 'x',
        serials: const [
          CartSerial(number: 'A'),
          CartSerial(number: 'B'),
          CartSerial(number: 'C'),
        ],
      );
      final taken = takeChargeContent([line], 'x').single;
      expect(taken.qty, 2);
      expect([for (final s in taken.serials!) s.number], ['A', 'B']);
    });
    test(
        'takes the unit of the charge as the server has it now, over one kept from before the own unit was replaced',
        () {
      final now = product('p1').copyWith(unitId: 'unit_2');
      final held = refreshLineUnits([charged('a', 'p1', 2)], [now]);
      expect((held[0].unitId, held[0].unitFactor), ('unit_1', 1));
      final out = refreshVisitCharges(
        held,
        'item_a',
        visitChargeLines('item_a', [row('ch_a', 'p1', 2, of: now)]),
      );
      expect((out.single.unitId, out.single.unitFactor), (null, null));
    });
  });

  group('removedCharges', () {
    test('records a charge taken off the cart', () {
      final before = [charged('a', 'p1'), plain('b', 'p2')];
      expect(
        removedCharges(const [], before, removeLine(before, 'a')),
        ['ch_a'],
      );
    });
    test('records nothing for an ordinary line', () {
      final before = [charged('a', 'p1'), plain('b', 'p2')];
      expect(
        removedCharges(const ['ch_x'], before, removeLine(before, 'b')),
        ['ch_x'],
      );
    });
    test('names a charge once', () {
      expect(
        removedCharges(const ['ch_a'], [charged('a', 'p1')], const []),
        ['ch_a'],
      );
    });
    test('a charge back on the cart is no longer removed', () {
      expect(
        pendingRemovals(const ['ch_a', 'ch_b'], [charged('a', 'p1')]),
        ['ch_b'],
      );
    });
  });

  group('foreignVisitCharges', () {
    test('counts the charges of other visits, per visit', () {
      final lines = [
        charged('a', 'p1'),
        charged('b', 'p1', 1, 'item_b'),
        charged('c', 'p1', 1, 'item_b'),
        plain('d', 'p1'),
      ];
      expect(
        foreignVisitCharges(lines, 'item_a'),
        [(itemId: 'item_b', count: 2)],
      );
    });
  });

  group('a charged line is never folded', () {
    test('a tap on the same product opens its own line', () {
      final out = addToCart([charged('a', 'p1')], product('p1'));
      expect([for (final l in out) l.qty], [1, 1]);
      expect(out[1].charge, isNull);
    });
    test('a menu rung up through the options panel opens its own line', () {
      expect(
        addMenuToCart(
          [charged('a', 'p1')],
          product('p1'),
          emptyMenuSelection,
          1,
        ),
        hasLength(2),
      );
    });
    test('does not fold with an ordinary line or with another charge', () {
      expect(canFoldLines(charged('a', 'p1'), plain('b', 'p1')), isFalse);
      expect(canFoldLines(plain('b', 'p1'), charged('a', 'p1')), isFalse);
      expect(canFoldLines(charged('a', 'p1'), charged('b', 'p1')), isFalse);
    });
    test('a merge carries the charge along on its own line', () {
      final lines = mergeLines([plain('a', 'p1')], [charged('b', 'p1', 2)]);
      expect([
        for (final l in lines) (l.qty, l.charge?.id)
      ], [
        (1, null),
        (2, 'ch_b'),
      ]);
    });
    test('a merge puts the same charge on the sale once', () {
      final merged = mergeLinesTracked(
        [charged('a', 'p1')],
        [charged('a', 'p1').copyWith(id: 'other')],
      );
      expect(merged.lines, hasLength(1));
      expect(merged.idMap['other'], 'a');
    });
    test('a merge joins the removals of both baskets', () {
      final header = mergeHeldHeader(
        const HeldOrderDraft(
          label: 'x',
          outletId: 'o1',
          headerDiscount: 0,
          lines: [],
          removedChargeIds: ['c1', 'c2'],
        ),
        held('h', const []).copyWith(removedChargeIds: ['c2', 'c3']),
      ).header;
      expect(header.removedChargeIds, ['c1', 'c2', 'c3']);
    });
    test('changing the options of a charged menu keeps its charge', () {
      expect(
        replaceMenuSelection([charged('a', 'p1')], 'a', emptyMenuSelection)
            .single
            .charge
            ?.id,
        'ch_a',
      );
    });
  });

  group('a charged line is split whole', () {
    test('any unit picked takes the whole line', () {
      final r = splitLines(
        [charged('a', 'p1', 3), plain('b', 'p2', 2)],
        {'a': 1, 'b': 1},
      );
      expect([for (final l in r.picked) (l.id, l.qty)], [('a', 3), ('b', 1)]);
      expect([for (final l in r.remaining) (l.id, l.qty)], [('b', 1)]);
    });
    test('a fraction of a unit goes too', () {
      final r = splitLines(
        [charged('a', 'p1', 0.5), plain('b', 'p2')],
        {'a': 0.5},
      );
      expect([for (final l in r.picked) l.qty], [0.5]);
      expect(ids(r.remaining), ['b']);
    });
    test('nothing picked leaves it in the cart', () {
      expect(splitLines([charged('a', 'p1', 3)], {'a': 0}).picked, isEmpty);
    });
    test('picking every line is the whole bill, fractions included', () {
      final plan = planSplit(
        [charged('a', 'p1', 0.1), charged('b', 'p2', 0.2), plain('c', 'p3')],
        {'a': 1, 'b': 1, 'c': 1},
        const BillDiscount(),
      );
      expect(plan.isAll, isTrue);
    });
  });

  group('numbers on a charged line', () {
    final phone = product('p1', tracking: SerialTracking.unique);
    CartLine line({num qty = 2, String? note, List<CartSerial>? serials}) =>
        charged('a', 'p1', qty)
            .copyWith(product: phone, note: note, serials: serials);

    test('taking a number off does not take a unit off', () {
      final both = line(serials: const [a, b]);
      expect(setLineSerials([both], 'a', const [a]).single.qty, 2);
      expect(setLineSerials([both], 'a', const []), hasLength(1));
      expect(removeSerialFromLine([both], 'a', 'A').single.qty, 2);
    });
    test('a scan fills a unit the worker billed before it opens another line',
        () {
      final r = addSerialToCart([line(note: 'kiri')], phone, a) as AddSerialOk;
      expect(
        [for (final l in r.lines) (l.qty, l.serials?.length)],
        [(2, 1)],
      );
    });
    test('a scan with every billed unit filled opens a line of its own', () {
      final full = line(qty: 1, serials: const [a]);
      final r = addSerialToCart([full], phone, b) as AddSerialOk;
      expect(
        [for (final l in r.lines) (l.qty, l.charge?.id)],
        [(1, 'ch_a'), (1, null)],
      );
    });
    test('refuses more numbers than units billed', () {
      final full = line(qty: 1, serials: const [a]);
      expect(
        (addSerialToLine([full], 'a', b) as AddSerialFailed).code,
        SerialErrorCode.countExceeds,
      );
    });
  });

  group('checkout', () {
    test('names the charge of a line, and nothing on an ordinary one', () {
      final items = posCheckoutItems(
        [charged('a', 'p1', 0.5), plain('b', 'p2')],
        taxEnabled: false,
      );
      expect(items[0].quantity, 0.5);
      expect(items[0].toJson()['activity_charge_id'], 'ch_a');
      expect(items[1].toJson().containsKey('activity_charge_id'), isFalse);
    });
  });

  group('queuedChargeIds', () {
    PendingSale queued(
      String ref,
      List<CartLine> lines, {
      List<String> removed = const [],
      PendingSaleStatus status = PendingSaleStatus.pending,
    }) =>
        buildPendingSale(
          clientRef: ref,
          companyId: 'comp_1',
          outletId: 'o1',
          cashierId: 'u1',
          shiftId: null,
          transactionDate: '2026-12-25',
          lines: lines,
          payments: const [POSTenderDTO(method: 'CASH', amount: 100000)],
          discountAmount: 0,
          removedChargeIds: removed,
        ).copyWith(status: status);

    test('queues the charge of each line and the removed ones', () {
      final ids = queuedChargeIds([
        queued('r1', [charged('a', 'p1'), plain('b', 'p2')], removed: ['ch_x']),
        // Refused by the server, but the money is taken and the cashier may send it again.
        queued(
          'r2',
          [charged('c', 'p1')],
          status: PendingSaleStatus.failed,
        ),
      ]);
      expect(ids, {'ch_a', 'ch_x', 'ch_c'});
    });
  });

  group('billableVisitLines', () {
    final rows = [
      row('ch_a', 'p1', 1),
      row('ch_b', 'p2', 1),
      row('ch_c', 'p3', 1),
    ];
    List<String> left(BillableVisitLines out) =>
        [for (final l in out.lines) l.chargeId];

    test('picked again leaves out what another held basket bills or removed',
        () {
      final out = billableVisitLines(
        rows,
        [
          held('Istri', [charged('a', 'p1')]),
          held('Anak', const []).copyWith(removedChargeIds: ['ch_b']),
        ],
        const {},
      );
      expect(left(out), ['ch_c']);
      expect(out.held, [(label: 'Istri', count: 1), (label: 'Anak', count: 1)]);
    });
    test('a charge paid by a sale still in the queue is not billed again', () {
      final out = billableVisitLines(
        rows,
        [
          held('Istri', [charged('a', 'p1')]),
        ],
        const {'ch_a', 'ch_x'},
      );
      expect(left(out), ['ch_b', 'ch_c']);
      // Paid is said once, not also as held.
      expect(out.queued, 1);
      expect(out.held, isEmpty);
    });
    test('leaves everything in with nothing held or queued', () {
      final out = billableVisitLines(
        rows,
        [
          held('h', [plain('a', 'p1')]),
        ],
        const {},
      );
      expect(out.lines, rows);
      expect(out.queued, 0);
      expect(out.held, isEmpty);
    });
  });

  group('the till', () {
    test('only pos.visit_charge.update opens a worker\'s line', () {
      bool may(List<String> granted) => canEditVisitCharge(
            Permissions.of(membership: null, granted: granted),
          );
      expect(may(['pos.visit_charge.update']), isTrue);
      expect(may(['pos.cashier.access']), isFalse);
    });
    test('a bill splits by units, a charged line counting as one', () {
      expect(canSplitCart([charged('a', 'p1', 3)]), isFalse);
      expect(
        canSplitCart([charged('a', 'p1', 0.5), charged('b', 'p1', 0.5)]),
        isTrue,
      );
      expect(canSplitCart([plain('a', 'p1')]), isFalse);
      expect(canSplitCart([plain('a', 'p1', 2)]), isTrue);
      expect(canSplitCart([plain('a', 'p1'), addonOf('a')]), isFalse);
    });
  });
}
