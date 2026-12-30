/*
 * Copyright (c) Portalnesia - All Rights Reserved
 * Unauthorized copying of this file, via any medium is strictly prohibited
 * Proprietary and confidential
 * Written by Putu Aditya <aditya@portalnesia.com>
 */

import 'package:pn_pos/src/pos_bundle_serial.dart';
import 'package:pn_pos/src/pos_cart.dart';
import 'package:pn_pos/src/pos_calculations.dart';
import 'package:pn_pos/src/pos_serial.dart';
import 'package:pn_pos/src/pos_split.dart';
import 'package:pn_types/src/pos_promotion.dart';
import 'package:pn_types/src/pos.dart';
import 'package:pn_types/src/pos_serial.dart';
import 'package:pn_types/src/product.dart';
import 'package:test/test.dart';

// Oracle port of `finnesia-monorepo/packages/shared/src/pos/pos-split.test.ts` (22 cases).
// Inputs and expectations are copied unchanged; only the syntax changed. The web's
// `{ taxEnabled, inclusiveTax }` argument is the till's `POSPreferences`.
const noTax = POSPreferences(requireShift: false);
const noDiscount = BillDiscount();

CartLine line(
  String id,
  num price,
  num qty, {
  String? note,
  num? discountPercent,
  num? discountAmount,
  ProductTax? tax,
  String? discountFormula,
}) =>
    CartLine(
      id: id,
      product: Product(
        id: 'prd_$id',
        name: 'Menu $id',
        unitId: 'unit_1',
        sellPrice: price,
        tax: tax,
      ),
      qty: qty,
      note: note,
      discountPercent: discountPercent,
      discountAmount: discountAmount,
      discountFormula: discountFormula,
    );

List<List<Object>> pairs(List<CartLine> lines) => [
      for (final l in lines) [l.id, l.qty],
    ];

SplitPlan split(
  List<CartLine> lines,
  SplitSelection selection, [
  BillDiscount bill = noDiscount,
  POSPreferences preferences = noTax,
]) =>
    planSplit(lines, selection, bill, preferences: preferences);

void main() {
  group('normalizeSelection', () {
    test(
      'clamps to whole numbers between 0 and the line quantity and drops unknown lines',
      () {
        final lines = [line('a', 1000, 3)];
        expect(normalizeSelection(lines, {'a': 9, 'zzz': 2}), equals({'a': 3}));
        expect(normalizeSelection(lines, {'a': -2}), equals({'a': 0}));
        expect(normalizeSelection(lines, {'a': 1.9}), equals({'a': 1}));
        expect(normalizeSelection(lines, {'a': double.nan}), equals({'a': 0}));
        expect(normalizeSelection(lines, {}), equals({'a': 0}));
      },
    );
  });

  group('splitLines', () {
    test('divides a flat line discount without losing a rupiah', () {
      final r = splitLines(
        [line('a', 1000, 3, discountAmount: 100)],
        {'a': 1},
      );

      expect(r.picked.single.qty, equals(1));
      expect(r.picked.single.discountAmount, equals(33));
      expect(r.remaining.single.qty, equals(2));
      expect(r.remaining.single.discountAmount, equals(67));
    });

    test('keeps a percent line discount on both halves', () {
      final r = splitLines([line('a', 1000, 4, discountPercent: 10)], {'a': 1});

      expect(r.picked.single.discountPercent, equals(10));
      expect(r.remaining.single.discountPercent, equals(10));
    });

    test('a fully picked line moves whole and leaves nothing behind', () {
      final r = splitLines([line('a', 1000, 2), line('b', 500, 1)], {'a': 2});

      expect(pairs(r.picked), [
        ['a', 2]
      ]);
      expect(pairs(r.remaining), [
        ['b', 1]
      ]);
    });

    test('nothing picked leaves every line where it was', () {
      final lines = [line('a', 1000, 2)];
      final r = splitLines(lines, {});

      expect(r.picked, isEmpty);
      expect(r.remaining, equals(lines));
    });

    test('clamps like planSplit: over the quantity, fractions, unknown ids',
        () {
      final r = splitLines([line('a', 1000, 2)], {'a': 9, 'zzz': 1});

      expect(pairs(r.picked), [
        ['a', 2]
      ]);
      expect(r.remaining, isEmpty);
    });

    test('planSplit divides exactly as splitLines does', () {
      final lines = [
        line('a', 1000, 3, discountAmount: 100),
        line('b', 700, 2)
      ];
      final sel = {'a': 2, 'b': 1};
      final r = splitLines(lines, sel);
      final plan = planSplit(lines, sel, noDiscount, preferences: noTax);

      expect(plan.partLines, equals(r.picked));
      expect(plan.remainingLines, equals(r.remaining));
    });
  });

  group('planSplit - lines', () {
    test('splits part of a line and keeps the rest', () {
      final plan = split([line('a', 10000, 3)], {'a': 1});

      expect(plan.partLines, hasLength(1));
      expect(plan.partLines[0].qty, equals(1));
      expect(plan.remainingLines, hasLength(1));
      expect(plan.remainingLines[0].qty, equals(2));
      expect(plan.remainingLines[0].id, equals('a'));
      expect(plan.selectedQty, equals(1));
      expect(plan.isEmpty, isFalse);
      expect(plan.isAll, isFalse);
    });

    test('removes a line that is taken in full', () {
      final plan = split([line('a', 10000, 2), line('b', 5000, 1)], {'a': 2});

      expect(
        pairs(plan.partLines),
        equals([
          ['a', 2],
        ]),
      );
      expect(
        pairs(plan.remainingLines),
        equals([
          ['b', 1],
        ]),
      );
    });

    test(
      'splits several lines at once and ignores lines with nothing selected',
      () {
        final plan = split(
          [line('a', 10000, 2), line('b', 5000, 3), line('c', 2000, 1)],
          {'a': 1, 'b': 3},
        );

        expect(
          pairs(plan.partLines),
          equals([
            ['a', 1],
            ['b', 3],
          ]),
        );
        expect(
          pairs(plan.remainingLines),
          equals([
            ['a', 1],
            ['c', 1],
          ]),
        );
        expect(plan.partBase, equals(25000));
      },
    );

    test('keeps note, percent discount and product on the part line', () {
      final plan = split(
        [line('a', 10000, 2, note: 'tidak pedas', discountPercent: 10)],
        {'a': 1},
      );

      expect(plan.partLines[0].note, equals('tidak pedas'));
      expect(plan.partLines[0].discountPercent, equals(10));
      expect(plan.partLines[0].product.id, equals('prd_a'));
      expect(plan.remainingLines[0].note, equals('tidak pedas'));
      expect(plan.remainingLines[0].discountPercent, equals(10));
      expect(plan.partBase, equals(9000));
    });

    test('does not mutate the cart it was given', () {
      final lines = [line('a', 10000, 3, discountAmount: 900)];
      split(lines, {'a': 1});

      expect(lines[0].qty, equals(3));
      expect(lines[0].discountAmount, equals(900));
    });

    test('adds the product tax to the part base while tax is on', () {
      final taxed = line(
        'a',
        10000,
        2,
        tax: const ProductTax(id: 'tax_1', rate: 10),
      );

      final plan = split(
        [taxed],
        {'a': 1},
        noDiscount,
        const POSPreferences(requireShift: false, taxEnabled: true),
      );

      expect(plan.partBase, closeTo(11000, 1e-6));
    });
  });

  group('planSplit - line flat discount', () {
    test('gives the part round(amount x q / n) and the remainder to the rest',
        () {
      final plan = split([line('a', 10000, 3, discountAmount: 1000)], {'a': 2});

      expect(plan.partLines[0].discountAmount, equals(667));
      expect(plan.remainingLines[0].discountAmount, equals(333));
    });

    test('rounds down when the share is below half a rupiah', () {
      final plan = split([line('a', 10000, 3, discountAmount: 1000)], {'a': 1});

      expect(plan.partLines[0].discountAmount, equals(333));
      expect(plan.remainingLines[0].discountAmount, equals(667));
    });

    test('never loses a rupiah: part plus remainder equals the original', () {
      for (final q in [1, 2, 3, 4, 5, 6]) {
        final plan =
            split([line('a', 7000, 7, discountAmount: 1001)], {'a': q});
        final part = plan.partLines[0].discountAmount ?? 0;
        final rest = plan.remainingLines.isEmpty
            ? 0
            : (plan.remainingLines[0].discountAmount ?? 0);
        expect(part + rest, equals(1001));
      }
    });

    test(
      'moves the whole amount to the part when the line is taken in full',
      () {
        final plan = split(
          [line('a', 10000, 2, discountAmount: 1000), line('b', 1000, 1)],
          {'a': 2},
        );

        expect(plan.partLines[0].discountAmount, equals(1000));
        expect(plan.remainingLines.map((l) => l.id).toList(), equals(['b']));
      },
    );

    test(
      'keeps a tiny discount on the remainder when the part share rounds to nothing',
      () {
        final plan = split(
          [line('a', 10000, 3, discountAmount: 1), line('b', 1000, 1)],
          {'a': 1},
        );

        expect(plan.partLines[0].discountAmount, isNull);
        expect(
          plan.remainingLines.firstWhere((l) => l.id == 'a').discountAmount,
          equals(1),
        );
      },
    );
  });

  group('planSplit - bill discount', () {
    // 40000
    List<CartLine> cart() => [line('a', 10000, 3), line('b', 5000, 2)];

    test(
      'passes a percent through to the part unchanged and keeps it on the rest',
      () {
        final plan = split(cart(), {'a': 1}, const BillDiscount(percent: 10));

        expect(plan.partDiscount, equals(const BillDiscount(percent: 10)));
        expect(plan.partDiscountAmount, equals(1000));
        expect(plan.partTotal, equals(9000));
        expect(plan.remainingDiscount, equals(const BillDiscount(percent: 10)));
      },
    );

    test(
      'apportions a flat amount by value: round(flat x partBase / cartBase)',
      () {
        final plan = split(cart(), {'a': 1}, const BillDiscount(amount: 4000));

        expect(plan.partDiscount, equals(const BillDiscount(amount: 1000)));
        expect(plan.partDiscountAmount, equals(1000));
        expect(plan.partTotal, equals(9000));
        expect(
            plan.remainingDiscount, equals(const BillDiscount(amount: 3000)));
      },
    );

    test('rounds the share and gives the remainder to the rest', () {
      final three = [
        line('a', 10000, 1),
        line('b', 10000, 1),
        line('c', 10000, 1),
      ];
      final plan = split(three, {'a': 1}, const BillDiscount(amount: 1000));

      expect(plan.partDiscount, equals(const BillDiscount(amount: 333)));
      expect(plan.remainingDiscount, equals(const BillDiscount(amount: 667)));
    });

    test('clamps a flat amount larger than the cart before sharing it', () {
      final plan = split(cart(), {'a': 2}, const BillDiscount(amount: 90000));

      expect(plan.partDiscountAmount, equals(20000));
      expect(plan.partTotal, equals(0));
      expect(plan.remainingDiscount, equals(const BillDiscount(amount: 20000)));
    });

    test('never lets the remaining flat discount go below zero', () {
      final plan = split(
        cart(),
        {'a': 3, 'b': 1},
        const BillDiscount(amount: 1),
      );

      expect(plan.partDiscount.amount ?? 0, greaterThanOrEqualTo(0));
      expect(plan.remainingDiscount.amount ?? 0, greaterThanOrEqualTo(0));
      expect(
        (plan.partDiscount.amount ?? 0) + (plan.remainingDiscount.amount ?? 0),
        equals(1),
      );
    });

    test('sends no discount at all when none was set', () {
      final plan = split(cart(), {'a': 1});

      expect(plan.partDiscount, equals(noDiscount));
      expect(plan.remainingDiscount, equals(noDiscount));
      expect(plan.partTotal, equals(10000));
    });

    test('shows exactly the share that is sent', () {
      final plan = split(cart(), {'b': 1}, const BillDiscount(amount: 3333));

      expect(plan.partDiscountAmount, equals(plan.partDiscount.amount ?? 0));
      expect(plan.partTotal, equals(plan.partBase - plan.partDiscountAmount));
    });
  });

  group('planSplit - empty and full selection', () {
    test('flags nothing selected', () {
      final plan = split([line('a', 1000, 2)], {});

      expect(plan.isEmpty, isTrue);
      expect(plan.isAll, isFalse);
      expect(plan.partLines, isEmpty);
    });

    test('flags everything selected', () {
      final plan = split(
        [line('a', 1000, 2), line('b', 1000, 1)],
        {'a': 2, 'b': 1},
      );

      expect(plan.isAll, isTrue);
      expect(plan.isEmpty, isFalse);
      expect(plan.remainingLines, isEmpty);
    });

    test('is not "all" when one unit is left', () {
      final plan = split(
        [line('a', 1000, 2), line('b', 1000, 1)],
        {'a': 1, 'b': 1},
      );

      expect(plan.isAll, isFalse);
    });
  });

  group('splitLines - lines that carry a formula', () {
    test('keeps a percent-only formula as it is on both sides', () {
      final r = splitLines(
        [line('a', 10000, 4, discountFormula: '10+5')],
        {'a': 1},
      );
      expect(r.picked.single.discountFormula, '10+5');
      expect(r.remaining.single.discountFormula, '10+5');
    });

    test('keeps an amount off every unit on both sides', () {
      final r = splitLines(
        [line('a', 10000, 4, discountFormula: '10+@500')],
        {'a': 1},
      );
      expect(r.picked.single.discountFormula, '10+@500');
      expect(r.remaining.single.discountFormula, '10+@500');
    });

    // Beside a step off the line total it is worked out over the units: 1.500 + 600, shared.
    test('counts the units when "@" sits beside "#"', () {
      final r = splitLines(
        [line('a', 10000, 3, discountFormula: '@500+#600')],
        {'a': 1},
      );
      expect(r.picked.single.discountAmount, 700);
      expect(r.remaining.single.discountAmount, 1400);
    });

    // 3 x 10000 = 30000, "2+#500" takes 600 then 500 = 1100, shared like a flat discount.
    test(
        'shares the computed discount of a rupiah-step formula like a flat discount',
        () {
      final r = splitLines(
        [line('a', 10000, 3, discountFormula: '2+#500')],
        {'a': 1},
      );
      expect(r.picked.single.discountFormula, isNull);
      expect(r.remaining.single.discountFormula, isNull);
      expect(r.picked.single.discountAmount, 367);
      expect(r.remaining.single.discountAmount, 733);
    });

    test('loses and invents no rupiah when sharing a rupiah-step formula', () {
      for (var q = 1; q <= 6; q++) {
        final r = splitLines(
          [line('a', 7000, 7, discountFormula: '3+#1001')],
          {'a': q},
        );
        expect(
          (r.picked.single.discountAmount ?? 0) +
              (r.remaining.single.discountAmount ?? 0),
          closeTo(1470 + 1001, 1e-6),
        );
      }
    });

    test('moves a whole formula line untouched', () {
      expect(
        splitLines(
          [line('a', 10000, 3, discountFormula: '2+#500')],
          {'a': 3},
        ).picked.single.discountFormula,
        '2+#500',
      );
    });
  });

  group('planSplit - line that carries a formula', () {
    test('prices the part from the formula', () {
      // 2 x 10000 = 20000, "10+#500" -> 17500; the part is half: 8750.
      final plan = split(
        [line('a', 10000, 2, discountFormula: '10+#500')],
        {'a': 1},
      );
      expect(plan.partBase, closeTo(8750, 1e-6));
    });
  });

  group('priced and promoted lines', () {
    test('prices a line at the resolved unit price', () {
      expect(
        toCartMathLine(line('a', 10000, 2).copyWith(unitPrice: 8000)).price,
        8000,
      );
      expect(toCartMathLine(line('a', 10000, 2)).price, 10000);
    });

    test(
        'splits the parts of a promoted line and leaves the promotions to be worked out again',
        () {
      final promoted = line('a', 10000, 4, discountAmount: 2000).copyWith(
        unitPrice: 9000,
        initialDiscount: const LineInitialDiscount(
          formula: '5',
          source: POSInitialDiscountSource.product,
          label: '',
        ),
        promotions: const [
          AppliedLinePromo(
            promotionId: 'p',
            name: 'P',
            formula: '#9000',
            sequence: 1,
            discountAmount: 9000,
            allowOtherDiscounts: true,
          ),
        ],
        discountFormula: '#9000+5+#2000',
      );
      final r = splitLines([promoted], {'a': 1});
      for (final side in [r.picked.single, r.remaining.single]) {
        expect(side.promotions, isNull);
        expect(side.discountFormula, isNull);
        expect(side.initialDiscount?.formula, '5');
        expect(side.unitPrice, 9000);
      }
      // The cashier's flat amount is shared by units, as on a plain line.
      expect(r.picked.single.discountAmount, 500);
      expect(r.remaining.single.discountAmount, 1500);
    });
  });

  // `pos-split.test.ts` "splitLines - serial numbers" and "splitLines: bundle components".
  group('a line in another unit', () {
    CartLine dus(num qty, String formula, {num? unitFactor}) => CartLine(
          id: 'a',
          product: const Product(
            id: 'p',
            name: 'Kopi',
            sellPrice: 3000,
            unitId: 'bungkus',
            units: [
              ProductOtherUnit(unitId: 'dus', quantity: 40, sellPrice: 110000),
            ],
          ),
          qty: qty,
          unitId: 'dus',
          unitFactor: unitFactor,
          discountFormula: formula,
        );

    test('calculates with the price and the content of the unit', () {
      final now = toCartMathLine(dus(1, '@500'));
      expect((now.quantity, now.price, now.unitFactor), (1, 110000, 40));
      final kept = toCartMathLine(dus(1, '@500', unitFactor: 48));
      expect((kept.price, kept.unitFactor), (144000, 48));
      expect(toCartMathLine(line('b', 1000, 1)).unitFactor, isNull);
    });

    test(
        'shares a formula with a whole-line step by what it comes to on the whole content',
        () {
      // 2 dus: @500 x 80 + 1,000 = 41,000.
      final r = splitLines([dus(2, '@500+#1000')], {'a': 1});
      expect(r.picked.single.discountAmount, 20500);
      expect(r.remaining.single.discountAmount, 20500);
      expect(r.picked.single.unitId, 'dus');
    });
  });

  group('splitLines - serial numbers', () {
    CartSerial imei(String number) => CartSerial(number: number, quantity: 1);
    CartLine phone(List<CartSerial> serials, [num qty = 3]) =>
        line('p', 1000, qty).copyWith(
          product: const Product(
            id: 'phone',
            name: 'HP',
            unitId: 'u',
            sellPrice: 1000,
            serialTracking: SerialTracking.unique,
          ),
          serials: serials,
        );
    CartLine milk(List<CartSerial> serials, [num qty = 5]) =>
        line('m', 1000, qty).copyWith(
          product: const Product(
            id: 'milk',
            name: 'Susu',
            unitId: 'u',
            sellPrice: 1000,
            serialTracking: SerialTracking.batch,
          ),
          serials: serials,
        );

    test('moves the IMEIs the cashier picked', () {
      final r = splitLines(
        [
          phone([imei('A1'), imei('A2'), imei('A3')]),
        ],
        {'p': 1},
        {
          'p': const SerialPick(numbers: ['a1']),
        },
      );
      expect(r.picked[0].serials, [imei('A1')]);
      expect(r.remaining[0].serials, [imei('A2'), imei('A3')]);
    });

    test('moves the last IMEIs when none were picked, before units without one',
        () {
      final r = splitLines(
        [
          phone([imei('A1'), imei('A2'), imei('A3')], 4),
        ],
        {'p': 2},
      );
      expect(r.picked[0].serials, [imei('A2'), imei('A3')]);
      expect(r.remaining[0].serials, [imei('A1')]);
      expect(r.picked[0].qty + r.remaining[0].qty, 4);
    });

    test('takes BATCH units from the last lot back', () {
      final r = splitLines(
        [
          milk(const [
            CartSerial(number: 'L1', quantity: 3),
            CartSerial(number: 'L2', quantity: 2),
          ]),
        ],
        {'m': 3},
      );
      expect(r.picked[0].serials, const [
        CartSerial(number: 'L1', quantity: 1),
        CartSerial(number: 'L2', quantity: 2),
      ]);
      expect(r.remaining[0].serials, const [
        CartSerial(number: 'L1', quantity: 2),
      ]);
    });

    test(
        'falls back to the last IMEIs when a pick does not fit the units moved',
        () {
      final r = splitLines(
        [
          phone([imei('A1'), imei('A2'), imei('A3')]),
        ],
        {'p': 1},
        {
          'p': const SerialPick(numbers: ['A1', 'A2']),
        },
      );
      expect(r.picked[0].serials, [imei('A3')]);
    });

    test('carries the picks through planSplit', () {
      final plan = planSplit(
        [
          phone([imei('A1'), imei('A2'), imei('A3')]),
        ],
        {'p': 1},
        noDiscount,
        preferences: noTax,
        picks: {
          'p': const SerialPick(numbers: ['A2']),
        },
      );
      expect(plan.partLines[0].serials, [imei('A2')]);
    });

    test('moves the last component numbers with the bundles that move', () {
      const bundle = CartLine(
        id: 'b',
        product:
            Product(id: 'paket', name: 'Paket', unitId: 'u', sellPrice: 100),
        qty: 2,
        bundleComponents: [
          BundleSerialComponent(
            productId: 'phone',
            name: 'HP',
            tracking: SerialTracking.unique,
            perUnit: 1,
          ),
        ],
        componentSerials: {
          'phone': [
            CartSerial(number: 'A', quantity: 1),
            CartSerial(number: 'B', quantity: 1),
          ],
        },
      );
      final r = splitLines([bundle], {'b': 1});
      expect(r.picked[0].componentSerials, {
        'phone': const [CartSerial(number: 'B', quantity: 1)],
      });
      expect(r.remaining[0].componentSerials, {
        'phone': const [CartSerial(number: 'A', quantity: 1)],
      });
    });
  });
}
