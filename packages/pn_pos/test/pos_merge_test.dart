/*
 * Copyright (c) Portalnesia - All Rights Reserved
 * Unauthorized copying of this file, via any medium is strictly prohibited
 * Proprietary and confidential
 * Written by Putu Aditya <aditya@portalnesia.com>
 */

import 'package:pn_pos/src/pos_bundle_serial.dart';
import 'package:pn_pos/src/pos_cart.dart';
import 'package:pn_pos/src/pos_hold.dart';
import 'package:pn_pos/src/pos_merge.dart';
import 'package:pn_pos/src/pos_serial.dart';
import 'package:pn_types/src/pos_promotion.dart';
import 'package:pn_types/src/pos_serial.dart';
import 'package:pn_types/src/product.dart';
import 'package:test/test.dart';

// Written new: the contract of `plan/gabung-nota/README.md` §4 (K2-K4). The web twin is
// `pos-merge.ts`; both sides are written from that spec, so the cases below are the spec's
// §5 list and have to say the same thing there.

Product product(String id, {String unitId = 'unt_1', num price = 1000}) =>
    Product(id: id, name: 'Menu $id', unitId: unitId, sellPrice: price);

CartLine line(
  String id,
  String productId, {
  num qty = 1,
  String unitId = 'unt_1',
  String? note,
  num? discountPercent,
  num? discountAmount,
  String? salesId,
  String? salesName,
}) =>
    CartLine(
      id: id,
      product: product(productId, unitId: unitId),
      qty: qty,
      note: note,
      discountPercent: discountPercent,
      discountAmount: discountAmount,
      salesId: salesId,
      salesName: salesName,
    );

HeldOrderDraft target({
  String? customerId,
  String? customerMemo,
  String? tableNumber,
  String? queueNumber,
  num headerDiscount = 0,
  num? headerDiscountPercent,
  String? salesId,
  String? salesName,
}) =>
    HeldOrderDraft(
      label: 'Tujuan',
      outletId: 'out_1',
      customerId: customerId,
      customerMemo: customerMemo,
      tableNumber: tableNumber,
      queueNumber: queueNumber,
      headerDiscount: headerDiscount,
      headerDiscountPercent: headerDiscountPercent,
      salesId: salesId,
      salesName: salesName,
      lines: const [],
    );

HeldOrder source({
  String? customerId,
  String? customerMemo,
  String? tableNumber,
  String? queueNumber,
  num headerDiscount = 0,
  num? headerDiscountPercent,
  String? salesId,
  String? salesName,
}) =>
    HeldOrder(
      id: 'hold_src',
      label: 'Sumber',
      outletId: 'out_1',
      customerId: customerId,
      customerMemo: customerMemo,
      tableNumber: tableNumber,
      queueNumber: queueNumber,
      headerDiscount: headerDiscount,
      headerDiscountPercent: headerDiscountPercent,
      salesId: salesId,
      salesName: salesName,
      lines: const [],
      heldAt: '2026-01-01T00:00:00.000Z',
    );

void main() {
  // Oracle: pos-merge.test.ts "salespeople in a merge" @ 7b014eb6.
  group('salespeople in a merge', () {
    test('lines with different salespeople do not fold', () {
      final a = line('a', 'p1', salesId: 'sls_a', salesName: 'Ayu');
      final b = line('b', 'p1', salesId: 'sls_b', salesName: 'Bayu');
      expect(canFoldLines(a, b), isFalse);
      expect(canFoldLines(a, line('c', 'p1')), isFalse);
      expect(canFoldLines(a, line('d', 'p1', salesId: 'sls_a')), isTrue);
      expect(
          canFoldLines(line('e', 'p1'), line('f', 'p1', salesId: '')), isTrue);
      expect(mergeLines([a], [b]), hasLength(2));
    });

    test('merged header keeps the target salesperson', () {
      final header = mergeHeldHeader(
        target(salesId: 'sls_t', salesName: 'Target'),
        source(salesId: 'sls_s', salesName: 'Source'),
      ).header;
      expect(header.salesId, 'sls_t');
      expect(header.salesName, 'Target');
      // A target without one stays without: the source's lines are stamped by the caller.
      final empty = mergeHeldHeader(
        target(),
        source(salesId: 'sls_s', salesName: 'Source'),
      ).header;
      expect(empty.salesId, isNull);
      expect(empty.salesName, isNull);
    });
  });

  group('canFoldLines', () {
    test('folds the same product with nothing special on either line', () {
      expect(canFoldLines(line('1', 'a'), line('2', 'a')), isTrue);
    });

    test('does not fold different products', () {
      expect(canFoldLines(line('1', 'a'), line('2', 'b')), isFalse);
    });

    test('does not fold the same product in a different unit', () {
      expect(
        canFoldLines(line('1', 'a'), line('2', 'a', unitId: 'unt_2')),
        isFalse,
      );
    });

    test('does not fold when either line has a note', () {
      expect(
        canFoldLines(line('1', 'a', note: 'pedas'), line('2', 'a')),
        isFalse,
      );
      expect(
        canFoldLines(line('1', 'a'), line('2', 'a', note: 'pedas')),
        isFalse,
      );
      expect(
        canFoldLines(
          line('1', 'a', note: 'pedas'),
          line('2', 'a', note: 'pedas'),
        ),
        isFalse,
        reason: 'a note is a specific order, even when both say the same',
      );
    });

    test('does not fold when either line has a flat discount', () {
      expect(
        canFoldLines(line('1', 'a', discountAmount: 500), line('2', 'a')),
        isFalse,
      );
      expect(
        canFoldLines(line('1', 'a'), line('2', 'a', discountAmount: 500)),
        isFalse,
      );
    });

    test('a zero flat discount counts as none', () {
      expect(
        canFoldLines(line('1', 'a', discountAmount: 0), line('2', 'a')),
        isTrue,
      );
    });

    test('folds equal percent discounts and refuses different ones', () {
      expect(
        canFoldLines(
          line('1', 'a', discountPercent: 10),
          line('2', 'a', discountPercent: 10),
        ),
        isTrue,
      );
      expect(
        canFoldLines(
          line('1', 'a', discountPercent: 10),
          line('2', 'a', discountPercent: 5),
        ),
        isFalse,
      );
      expect(
        canFoldLines(line('1', 'a', discountPercent: 10), line('2', 'a')),
        isFalse,
      );
    });
  });

  group('mergeLines', () {
    test('adds the quantities of lines that fold, keeping the target id', () {
      final merged = mergeLines(
        [line('t1', 'a', qty: 2)],
        [line('s1', 'a', qty: 3)],
      );

      expect(merged, hasLength(1));
      expect(merged.single.id, 't1');
      expect(merged.single.qty, 5);
    });

    test('target lines come first, then new lines in the source order', () {
      final merged = mergeLines(
        [line('t1', 'a'), line('t2', 'b')],
        [line('s1', 'c'), line('s2', 'd'), line('s3', 'a')],
      );

      expect(merged.map((l) => l.product.id), ['a', 'b', 'c', 'd']);
      expect(merged.first.qty, 2);
    });

    test('a noted line is added beside the plain one, not folded into it', () {
      final merged = mergeLines(
        [line('t1', 'a')],
        [line('s1', 'a', note: 'tidak pedas')],
      );

      expect(merged, hasLength(2));
      expect(merged.last.note, 'tidak pedas');
    });

    test('a flat-discount line stays a line of its own', () {
      final merged = mergeLines(
        [line('t1', 'a', discountAmount: 100)],
        [line('s1', 'a', discountAmount: 100)],
      );

      expect(merged.map((l) => l.qty), [1, 1]);
      expect(merged.map((l) => l.discountAmount), [100, 100]);
    });

    test('two baskets that both hold line_1 end with unique ids', () {
      final merged = mergeLines(
        [line('line_1', 'a'), line('line_2', 'b')],
        [line('line_1', 'c'), line('line_2', 'd')],
      );

      expect(merged, hasLength(4));
      expect({for (final l in merged) l.id}, hasLength(4));
    });

    test('incoming lines that fold into each other are joined too', () {
      final merged = mergeLines(
        [],
        [line('s1', 'a', qty: 1), line('s2', 'a', qty: 2)],
      );

      expect(merged, hasLength(1));
      expect(merged.single.qty, 3);
    });

    test('an empty source returns the target as it is', () {
      final t = [line('t1', 'a')];

      expect(mergeLines(t, const []), equals(t));
    });

    test('an empty target takes every source line, with fresh ids', () {
      final s = [line('line_1', 'a'), line('line_2', 'b')];
      final merged = mergeLines(const [], s);

      expect(merged.map((l) => l.product.id), ['a', 'b']);
      expect(merged.map((l) => l.id), isNot(contains('line_1')));
    });

    test('leaves both inputs untouched', () {
      final t = [line('t1', 'a')];
      final s = [line('s1', 'a', qty: 2)];

      mergeLines(t, s);

      expect(t.single.qty, 1);
      expect(s.single.qty, 2);
    });
  });

  group('mergeHeldHeader', () {
    test('fills what the target left empty from the source', () {
      final r = mergeHeldHeader(
        target(),
        source(
          customerId: 'c1',
          customerMemo: 'Alergi kacang',
          tableNumber: '4',
          queueNumber: 'A7',
        ),
      );

      expect(r.header.customerId, 'c1');
      expect(r.header.customerMemo, 'Alergi kacang');
      expect(r.header.tableNumber, '4');
      expect(r.header.queueNumber, 'A7');
      expect(r.customerReplaced, isFalse);
    });

    // Review 15: the customer and the pricing they bring travel together.
    test('a customer taken from the source brings its pricing', () {
      final r = mergeHeldHeader(
        target(),
        source(customerId: 'c1').copyWith(
          customerPriceCategoryId: 'grosir',
          customerDiscountCategoryId: 'member',
          customerDiscountFormula: '5',
        ),
      );

      expect(r.header.customerId, 'c1');
      expect(r.header.customerPriceCategoryId, 'grosir');
      expect(r.header.customerDiscountCategoryId, 'member');
      expect(r.header.customerDiscountFormula, '5');
    });

    // KONTRAK-POS-FLUTTER §12 (web `mergeHeldHeader`): the stored name belongs to its customer,
    // so it follows whichever customer the merged basket keeps.
    test('a customer taken from the source brings its name', () {
      final r = mergeHeldHeader(
        target(),
        source(customerId: 'c1').copyWith(customerName: 'Andi'),
      );

      expect(r.header.customerName, 'Andi');
    });

    test('the target keeps its own customer name, not the source\'s', () {
      final r = mergeHeldHeader(
        target(customerId: 'c1').copyWith(customerName: 'Budi'),
        source(customerId: 'c2').copyWith(customerName: 'Andi'),
      );

      expect(r.header.customerName, 'Budi');
    });

    test('a merged basket without a customer carries no name', () {
      final r = mergeHeldHeader(
        target().copyWith(customerName: 'Sisa'),
        source().copyWith(customerName: 'Lain'),
      );

      expect(r.header.customerId, isNull);
      expect(r.header.customerName, isNull);
    });

    test('the target keeps its own customer pricing', () {
      final r = mergeHeldHeader(
        target(customerId: 'c1').copyWith(customerPriceCategoryId: 'vip'),
        source(customerId: 'c2').copyWith(customerPriceCategoryId: 'grosir'),
      );

      expect(r.header.customerPriceCategoryId, 'vip');
    });

    test('keeps what the target already has', () {
      final r = mergeHeldHeader(
        target(tableNumber: '2', queueNumber: 'B1', customerId: 'c1'),
        source(tableNumber: '9', queueNumber: 'Z9', customerId: 'c1'),
      );

      expect(r.header.tableNumber, '2');
      expect(r.header.queueNumber, 'B1');
      expect(r.header.customerId, 'c1');
      expect(r.customerReplaced, isFalse);
    });

    test('treats a blank string like nothing', () {
      final r = mergeHeldHeader(
        target(tableNumber: '  '),
        source(tableNumber: '5'),
      );

      expect(r.header.tableNumber, '5');
    });

    test('joins two different memos as target / source', () {
      final r = mergeHeldHeader(
        target(customerMemo: 'Bungkus'),
        source(customerMemo: 'Tanpa es'),
      );

      expect(r.header.customerMemo, 'Bungkus / Tanpa es');
    });

    test('does not repeat a memo both baskets share', () {
      final r = mergeHeldHeader(
        target(customerMemo: 'Bungkus'),
        source(customerMemo: ' Bungkus '),
      );

      expect(r.header.customerMemo, 'Bungkus');
    });

    test('cuts a joined memo to the checkout limit', () {
      final long = 'a' * maxMergedMemoLength;
      final r = mergeHeldHeader(
        target(customerMemo: long),
        source(customerMemo: 'b' * 50),
      );

      expect(r.header.customerMemo!.length, maxMergedMemoLength);
      expect(r.header.customerMemo, startsWith(long));
    });

    test('drops the source bill discount and says how much it was', () {
      final flat = mergeHeldHeader(
        target(headerDiscount: 1000),
        source(headerDiscount: 5000),
      );
      final percent = mergeHeldHeader(
        target(),
        source(headerDiscountPercent: 10),
      );

      expect(flat.header.headerDiscount, 1000);
      expect(flat.droppedDiscount, const BillDiscount(amount: 5000));
      expect(percent.header.headerDiscountPercent, isNull);
      expect(percent.droppedDiscount, const BillDiscount(percent: 10));
    });

    test('reports no dropped discount when the source had none', () {
      final r = mergeHeldHeader(target(), source());

      expect(r.droppedDiscount, const BillDiscount());
    });

    test('flags a source customer that differs from a filled target', () {
      final r = mergeHeldHeader(
        target(customerId: 'c1'),
        source(customerId: 'c2'),
      );

      expect(r.header.customerId, 'c1');
      expect(r.customerReplaced, isTrue);
    });

    test('does not flag when the target has no customer or the source none',
        () {
      expect(
        mergeHeldHeader(target(), source(customerId: 'c2')).customerReplaced,
        isFalse,
      );
      expect(
        mergeHeldHeader(target(customerId: 'c1'), source()).customerReplaced,
        isFalse,
      );
    });

    test(
        'keeps the sales channel of the kept basket, an old basket without one reading as the outlet default',
        () {
      expect(
        mergeHeldHeader(
          target().copyWith(salesChannelId: 'ch_gofood'),
          source().copyWith(salesChannelId: 'ch_online'),
        ).header.salesChannelId,
        'ch_gofood',
      );
      // The kept basket on the outlet default stays there: the source's channel does not fill
      // it in, not even when the source's customer does.
      expect(
        mergeHeldHeader(
          target(),
          source().copyWith(salesChannelId: 'ch_online'),
        ).header.salesChannelId,
        isNull,
      );
      expect(
        mergeHeldHeader(
          target(),
          source(customerId: 'c2').copyWith(salesChannelId: 'ch_online'),
        ).header.salesChannelId,
        isNull,
      );
      expect(
        mergeHeldHeader(
          target().copyWith(salesChannelId: 'ch_online'),
          source(),
        ).header.salesChannelId,
        'ch_online',
      );
    });
  });

  group('canFoldLines - lines that carry a formula', () {
    CartLine f(String id, String formula, {num qty = 1}) =>
        line(id, 'p1', qty: qty).copyWith(discountFormula: formula);

    test('folds two lines with the same percent-only formula', () {
      expect(canFoldLines(f('a', '10+5'), f('b', '10+5', qty: 2)), isTrue);
    });

    test('does not fold formulas that differ, even when they total the same',
        () {
      expect(canFoldLines(f('a', '10+5'), f('b', '5+10')), isFalse);
    });

    test('does not fold a formula line with a plain line or a percent line',
        () {
      expect(canFoldLines(f('a', '10'), line('b', 'p1')), isFalse);
      expect(
        canFoldLines(f('a', '10'), line('b', 'p1', discountPercent: 10)),
        isFalse,
      );
    });

    // A rupiah step is for the whole line, so folding would spread it over units it was not
    // given for.
    test('never folds a formula with a rupiah step, even when both are equal',
        () {
      expect(canFoldLines(f('a', '2+#500'), f('b', '2+#500')), isFalse);
    });

    test('mergeLines keeps rupiah-step formula lines apart', () {
      expect(mergeLines([f('a', '2+#500')], [f('b', '2+#500')]), hasLength(2));
    });
  });

  group('priced and promoted lines fold by their parts', () {
    List<AppliedLinePromo> promo(String formula) => [
          AppliedLinePromo(
            promotionId: 'p',
            name: 'P',
            formula: formula,
            sequence: 1,
            discountAmount: 1,
            allowOtherDiscounts: true,
          ),
        ];
    LineInitialDiscount initial(String formula) => LineInitialDiscount(
          formula: formula,
          source: POSInitialDiscountSource.product,
          label: '',
        );
    CartLine priced(String id, {num qty = 1}) =>
        line(id, 'p1', qty: qty).copyWith(unitPrice: 900);

    test(
        'folds two lines with the same starting discount whatever their promotions came to',
        () {
      final a = priced('a').copyWith(
        initialDiscount: initial('5'),
        promotions: promo('#900'),
        discountFormula: '#900+5',
      );
      final b = priced('b', qty: 2).copyWith(
        initialDiscount: initial('5'),
        discountFormula: '5',
      );
      expect(canFoldLines(a, b), isTrue);
    });

    test('keeps apart a different, a flat or a changed starting discount', () {
      expect(
        canFoldLines(
          priced('a').copyWith(initialDiscount: initial('5')),
          priced('b').copyWith(initialDiscount: initial('3')),
        ),
        isFalse,
      );
      expect(
        canFoldLines(
          priced('a').copyWith(initialDiscount: initial('#500')),
          priced('b').copyWith(initialDiscount: initial('#500')),
        ),
        isFalse,
      );
      expect(
        canFoldLines(
          priced('a').copyWith(
            initialDiscount: initial('5'),
            initialDiscountOverridden: true,
          ),
          priced('b').copyWith(initialDiscount: initial('5')),
        ),
        isFalse,
      );
    });

    test('mergeLinesTracked says where every incoming line went', () {
      final r = mergeLinesTracked(
        [line('t1', 'p1')],
        [line('s1', 'p1', qty: 2), line('s2', 'p2')],
      );
      expect(r.lines, hasLength(2));
      expect(r.idMap['s1'], 't1');
      expect(r.idMap['s2'], r.lines[1].id);
    });

    test(
        'mergePromotionHeader joins the picks and the takings-off and follows the moved lines',
        () {
      final merged = mergePromotionHeader(
        const CartPromotionHeader(
          manualPromotionIds: ['m1'],
          excludedPromotionIds: ['x1'],
          discountOverrides: [
            CartDiscountOverride(
              kind: POSDiscountOverrideKind.promotion,
              promotionId: 'x1',
              before: '5',
            ),
          ],
        ),
        const CartPromotionHeader(
          manualPromotionIds: ['m1', 'm2'],
          excludedPromotionIds: ['x2'],
          discountOverrides: [
            CartDiscountOverride(
              kind: POSDiscountOverrideKind.initialDiscount,
              lineId: 's1',
              before: '5',
            ),
          ],
        ),
        {'s1': 't1'},
      );
      expect(merged.manualPromotionIds, ['m1', 'm2']);
      expect(merged.excludedPromotionIds, ['x1', 'x2']);
      expect(merged.discountOverrides, const [
        CartDiscountOverride(
          kind: POSDiscountOverrideKind.promotion,
          promotionId: 'x1',
          before: '5',
        ),
        CartDiscountOverride(
          kind: POSDiscountOverrideKind.initialDiscount,
          lineId: 't1',
          before: '5',
        ),
      ]);
    });

    test(
        'mergePromotionHeader keeps one of an entry both logs hold (a line '
        'moved in part and merged back)', () {
      const onA = CartDiscountOverride(
        kind: POSDiscountOverrideKind.promotion,
        lineId: 'a',
        promotionId: 'prm_a',
        before: '10',
      );
      const onSale = CartDiscountOverride(
        kind: POSDiscountOverrideKind.promotion,
        promotionId: 'prm_t',
        before: '#5000',
      );
      const changedOnA = CartDiscountOverride(
        kind: POSDiscountOverrideKind.initialDiscount,
        lineId: 'a',
        before: '5',
        after: '2',
      );
      final merged = mergePromotionHeader(
        const CartPromotionHeader(discountOverrides: [onA, onSale]),
        CartPromotionHeader(
          discountOverrides: [
            onA.copyWith(lineId: 'n1'),
            onSale,
            changedOnA.copyWith(lineId: 'n1'),
          ],
        ),
        {'n1': 'a'},
      );
      expect(merged.discountOverrides, const [onA, onSale, changedOnA]);
    });
  });

  // Moving lines to another basket takes their override log and the promotions taken off them
  // along, as a merge does; what stays keeps only what is still about its own lines.
  group('movePromotionHeader', () {
    const onA = CartDiscountOverride(
      kind: POSDiscountOverrideKind.promotion,
      lineId: 'a',
      promotionId: 'prm_a',
      before: '10',
    );
    const initialOnA = CartDiscountOverride(
      kind: POSDiscountOverrideKind.initialDiscount,
      lineId: 'a',
      before: '5',
    );
    const onB = CartDiscountOverride(
      kind: POSDiscountOverrideKind.promotion,
      lineId: 'b',
      promotionId: 'prm_b',
      before: '20',
    );
    const onSale = CartDiscountOverride(
      kind: POSDiscountOverrideKind.promotion,
      promotionId: 'prm_t',
      before: '#5000',
    );
    const source = CartPromotionHeader(
      manualPromotionIds: ['m1'],
      excludedPromotionIds: ['prm_a', 'prm_b', 'prm_t'],
      discountOverrides: [onA, initialOnA, onB, onSale],
    );

    test(
        'a line moved whole takes its log to its new id, and leaves none '
        'behind', () {
      final moved = movePromotionHeader(
        source: source,
        staying: {'b'},
        idMap: {'a': 'n1'},
      );
      expect(moved.target.manualPromotionIds, isEmpty);
      expect(moved.target.excludedPromotionIds, ['prm_a']);
      expect(moved.target.discountOverrides, [
        onA.copyWith(lineId: 'n1'),
        initialOnA.copyWith(lineId: 'n1'),
      ]);
      expect(moved.left.manualPromotionIds, ['m1']);
      expect(moved.left.excludedPromotionIds, ['prm_a', 'prm_b', 'prm_t']);
      expect(moved.left.discountOverrides, [onB, onSale]);
    });

    test('only a promotion this basket still takes off goes along', () {
      final moved = movePromotionHeader(
        source: source.copyWith(excludedPromotionIds: ['prm_b', 'prm_t']),
        staying: {'b'},
        idMap: {'a': 'n1'},
      );
      expect(moved.target.excludedPromotionIds, isEmpty);
      expect(moved.target.discountOverrides, hasLength(2));
    });

    test('a line moved in part has its log on both sides', () {
      final moved = movePromotionHeader(
        source: source,
        staying: {'a', 'b'},
        idMap: {'a': 'n1'},
      );
      expect(moved.target.discountOverrides, [
        onA.copyWith(lineId: 'n1'),
        initialOnA.copyWith(lineId: 'n1'),
      ]);
      expect(moved.left.discountOverrides, source.discountOverrides);
    });

    test("a basket moved into keeps its own state and adds the lines' own", () {
      final moved = movePromotionHeader(
        source: source,
        target: const CartPromotionHeader(
          manualPromotionIds: ['m9'],
          excludedPromotionIds: ['prm_a', 'prm_x'],
          discountOverrides: [
            CartDiscountOverride(
              kind: POSDiscountOverrideKind.promotion,
              promotionId: 'prm_x',
            ),
          ],
        ),
        staying: {'a'},
        idMap: {'b': 't1'},
      );
      expect(moved.target.manualPromotionIds, ['m9']);
      expect(moved.target.excludedPromotionIds, ['prm_a', 'prm_x', 'prm_b']);
      expect(moved.target.discountOverrides, const [
        CartDiscountOverride(
          kind: POSDiscountOverrideKind.promotion,
          promotionId: 'prm_x',
        ),
        CartDiscountOverride(
          kind: POSDiscountOverrideKind.promotion,
          lineId: 't1',
          promotionId: 'prm_b',
          before: '20',
        ),
      ]);
      expect(moved.left.discountOverrides, [onA, initialOnA, onSale]);
    });

    test(
        'a line moved in part twice into the same basket does not log twice '
        'there', () {
      final first = movePromotionHeader(
        source: source,
        staying: {'a', 'b'},
        idMap: {'a': 'n1'},
      );
      final second = movePromotionHeader(
        source: first.left,
        target: first.target,
        staying: {'a', 'b'},
        idMap: {'a': 'n1'},
      );
      expect(second.target.discountOverrides, [
        onA.copyWith(lineId: 'n1'),
        initialOnA.copyWith(lineId: 'n1'),
      ]);
    });
  });

  // `pos-merge.test.ts` "mergeLinesTracked - serial numbers" and "mergeLines: bundle components".
  group('mergeLinesTracked - serial numbers', () {
    final phone = product('phone').copyWith(
      name: 'HP',
      serialTracking: SerialTracking.unique,
    );
    final milk = product('milk').copyWith(
      name: 'Susu',
      serialTracking: SerialTracking.batch,
    );

    test('joins the IMEIs of two folded lines', () {
      final targetLines = [
        CartLine(
          id: 't1',
          product: phone,
          qty: 1,
          serials: const [CartSerial(number: 'A1', quantity: 1)],
        ),
      ];
      final incoming = [
        CartLine(
          id: 'i1',
          product: phone,
          qty: 2,
          serials: const [CartSerial(number: 'A2', quantity: 1)],
        ),
      ];
      expect(mergeLines(targetLines, incoming), [
        CartLine(
          id: 't1',
          product: phone,
          qty: 3,
          serials: const [
            CartSerial(number: 'A1', quantity: 1),
            CartSerial(number: 'A2', quantity: 1),
          ],
        ),
      ]);
    });

    test(
        'adds up a lot both lines hold, and keeps a line without numbers as it was',
        () {
      final targetLines = [
        CartLine(
          id: 't1',
          product: milk,
          qty: 2,
          serials: const [CartSerial(number: 'L1', quantity: 2)],
        ),
      ];
      final incoming = [
        CartLine(
          id: 'i1',
          product: milk,
          qty: 3,
          serials: const [CartSerial(number: 'L1', quantity: 1)],
        ),
      ];
      expect(
        mergeLines(targetLines, incoming)[0].serials,
        const [CartSerial(number: 'L1', quantity: 3)],
      );
      final plain = mergeLines([line('a', 'p1')], [line('b', 'p1', qty: 2)]);
      expect(plain, [line('a', 'p1', qty: 3)]);
    });

    test('folds the component numbers of two bundle lines', () {
      const paket = Product(id: 'paket', name: 'Paket', unitId: 'u');
      const comps = [
        BundleSerialComponent(
          productId: 'phone',
          name: 'HP',
          tracking: SerialTracking.unique,
          perUnit: 1,
        ),
      ];
      final merged = mergeLines(
        const [
          CartLine(
            id: 'a',
            product: paket,
            qty: 1,
            bundleComponents: comps,
            componentSerials: {
              'phone': [CartSerial(number: 'A', quantity: 1)],
            },
          ),
        ],
        const [
          CartLine(
            id: 'b',
            product: paket,
            qty: 1,
            bundleComponents: comps,
            componentSerials: {
              'phone': [CartSerial(number: 'B', quantity: 1)],
            },
          ),
        ],
      ).single;
      expect(merged.qty, 2);
      expect(merged.componentSerials, {
        'phone': const [
          CartSerial(number: 'A', quantity: 1),
          CartSerial(number: 'B', quantity: 1),
        ],
      });
    });
  });

  // Oracle: pos-merge.test.ts "the activity item of a merged basket".
  group('the activity item of a merged basket', () {
    test(
        'keeps the target item, and takes the source item only when the target has none',
        () {
      final from = source()
          .copyWith(activityItemId: 'ai_s', activityItemLabel: 'Source');
      final both = mergeHeldHeader(
        target().copyWith(activityItemId: 'ai_t', activityItemLabel: 'Target'),
        from,
      ).header;
      expect(both.activityItemId, 'ai_t');
      expect(both.activityItemLabel, 'Target');

      final filled = mergeHeldHeader(target(), from).header;
      expect(filled.activityItemId, 'ai_s');
      expect(filled.activityItemLabel, 'Source');

      expect(mergeHeldHeader(target(), source()).header.activityItemId, isNull);
    });

    test('a target item without a label does not borrow the source label', () {
      final header = mergeHeldHeader(
        target().copyWith(activityItemId: 'ai_t'),
        source().copyWith(activityItemId: 'ai_s', activityItemLabel: 'Source'),
      ).header;
      expect(header.activityItemId, 'ai_t');
      expect(header.activityItemLabel, isNull);
    });
  });
}
