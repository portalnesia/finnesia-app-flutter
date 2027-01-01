/*
 * Copyright (c) Portalnesia - All Rights Reserved
 * Unauthorized copying of this file, via any medium is strictly prohibited
 * Proprietary and confidential
 * Written by Putu Aditya <aditya@portalnesia.com>
 */

import 'package:pn_pos/src/pos_addon.dart';
import 'package:pn_pos/src/pos_cart.dart';
import 'package:pn_pos/src/pos_serial.dart';
import 'package:pn_pos/src/price_resolver.dart';
import 'package:pn_types/src/addon.dart';
import 'package:pn_types/src/pos_promotion.dart';
import 'package:pn_types/src/pos_serial.dart';
import 'package:pn_types/src/product.dart';
import 'package:test/test.dart';

import 'cart_unit_fixture.dart';

// Oracle port of `finnesia-monorepo/packages/shared/src/pos/pos-cart.test.ts`.
// Inputs and expectations are copied unchanged; only the syntax changed
// (describe/it -> group/test, toBe -> equals, toBeUndefined -> isNull).
//
// 25 cases, not the 22 the counting command in `.claude/rules/cross-repo.md` §3
// reports. That command matches `it(` and `it.each(` as *lines*, so it counts the
// parameterized block once and misses the three extra rows it expands into
// (4 rows, 1 line). Inputs and expectations are unaffected; only the tally is.
Product product({
  String id = 'prd_1',
  String name = 'Kopi',
  String? sku,
  String? barcode,
  String unitId = 'unt_1',
  num? sellPrice = 10000,
}) =>
    Product(
      id: id,
      name: name,
      sku: sku,
      barcode: barcode,
      unitId: unitId,
      sellPrice: sellPrice,
    );

void main() {
  group('newLineId', () {
    test('never repeats within one run', () {
      final ids = {for (var i = 0; i < 200; i++) newLineId()};
      expect(ids, hasLength(200));
    });

    // A basket held yesterday keeps its old ids while the counter restarts at zero. The
    // timestamp part is what keeps a fresh id from landing on one of them.
    test('carries a time part, so a restarted counter cannot reuse an old id',
        () {
      expect(newLineId(), matches(RegExp(r'^line_[0-9a-z]+_\d+$')));
      expect(newLineId().startsWith('line_1_'), isFalse);
    });

    test('addToCart uses it for new lines', () {
      final lines =
          addToCart(addToCart([], product(id: 'a')), product(id: 'b'));
      expect(lines[0].id, isNot(lines[1].id));
      expect(lines[0].id, matches(RegExp(r'^line_[0-9a-z]+_\d+$')));
    });
  });

  group('addToCart', () {
    test('adds a new product as its own line', () {
      final lines = addToCart([], product(id: 'prd_1'));
      expect(lines, hasLength(1));
      expect(lines[0].qty, equals(1));
    });

    test('increments the existing line instead of stacking duplicates', () {
      final lines =
          addToCart(addToCart([], product(id: 'prd_1')), product(id: 'prd_1'));
      expect(lines, hasLength(1));
      expect(lines[0].qty, equals(2));
    });

    // The old cart keyed lines on String(Date.now()), so two different products scanned
    // inside the same millisecond — which a barcode gun does routinely — collided as
    // React keys and rendered as one row.
    test(
        'gives every line a distinct id even when added in the same millisecond',
        () {
      var lines = <CartLine>[];
      for (var i = 0; i < 50; i++) {
        lines = addToCart(lines, product(id: 'prd_$i'));
      }
      expect(lines.map((l) => l.id).toSet(), hasLength(50));
    });

    test('does not mutate the array it was given', () {
      final before = addToCart([], product(id: 'prd_1'));
      addToCart(before, product(id: 'prd_2'));
      expect(before, hasLength(1));
    });
  });

  group('setLineQty', () {
    List<CartLine> base() => addToCart([], product(id: 'prd_1'));

    test('sets a normal quantity', () {
      final lines = base();
      expect(setLineQty(lines, lines[0].id, 5)[0].qty, equals(5));
    });

    // A bare <input type="number"> hands back 0, a negative, or NaN. All three used to
    // reach the payload: NaN made the grand total NaN and the pay button unusable, and a
    // zero-quantity line was posted to the server as a real sale line.
    for (final (input, expected) in const <(num, num)>[
      (0, 1),
      (-3, 1),
      (double.nan, 1),
      (double.infinity, 1),
    ]) {
      test('clamps $input to $expected', () {
        final lines = base();
        expect(setLineQty(lines, lines[0].id, input)[0].qty, equals(expected));
      });
    }

    test('leaves other lines alone', () {
      final lines = addToCart(base(), product(id: 'prd_2'));
      final next = setLineQty(lines, lines[0].id, 7);
      expect(next[1].qty, equals(1));
    });

    test('ignores an id that is not in the cart', () {
      expect(setLineQty(base(), 'nope', 9)[0].qty, equals(1));
    });
  });

  group('removeLine', () {
    test('removes only the named line', () {
      final lines =
          addToCart(addToCart([], product(id: 'prd_1')), product(id: 'prd_2'));
      final next = removeLine(lines, lines[0].id);
      expect(next, hasLength(1));
      expect(next[0].product.id, equals('prd_2'));
    });
  });

  group('setLineDiscount', () {
    List<CartLine> base() => addToCart([], product(id: 'prd_1'));

    test('sets a percentage', () {
      final lines = base();
      expect(
        setLineDiscount(lines, lines[0].id, const CartDiscountPercent(10))[0]
            .discountPercent,
        equals(10),
      );
    });

    // The server applies discount_amount when present and only then falls back to the
    // percentage, so a line carrying both quietly loses the percentage.
    test('replaces a percentage with an amount rather than keeping both', () {
      final lines = base();
      final withPct =
          setLineDiscount(lines, lines[0].id, const CartDiscountPercent(10));
      final withAmt =
          setLineDiscount(withPct, lines[0].id, const CartDiscountAmount(5000));
      expect(withAmt[0].discountAmount, equals(5000));
      expect(withAmt[0].discountPercent, isNull);
    });

    test('clamps a percentage into 0..100', () {
      final lines = base();
      expect(
        setLineDiscount(lines, lines[0].id, const CartDiscountPercent(150))[0]
            .discountPercent,
        equals(100),
      );
      expect(
        setLineDiscount(lines, lines[0].id, const CartDiscountPercent(-5))[0]
            .discountPercent,
        isNull,
      );
    });

    test('never accepts a negative or NaN amount', () {
      final lines = base();
      expect(
        setLineDiscount(lines, lines[0].id, const CartDiscountAmount(-1000))[0]
            .discountAmount,
        isNull,
      );
      expect(
        setLineDiscount(
                lines, lines[0].id, const CartDiscountAmount(double.nan))[0]
            .discountAmount,
        isNull,
      );
    });

    test('clears a discount when set back to zero', () {
      final lines = base();
      final withAmt =
          setLineDiscount(lines, lines[0].id, const CartDiscountAmount(5000));
      expect(
        setLineDiscount(withAmt, lines[0].id, const CartDiscountAmount(0))[0]
            .discountAmount,
        isNull,
      );
    });
  });

  group('clampHeaderDiscount', () {
    test('passes a normal discount through', () {
      expect(clampHeaderDiscount(5000, 20000), equals(5000));
    });

    // A total below zero is a sale that pays the customer; the server rejects it.
    test('never exceeds the bill', () {
      expect(clampHeaderDiscount(50000, 20000), equals(20000));
    });

    test('never goes negative', () {
      expect(clampHeaderDiscount(-100, 20000), equals(0));
      expect(clampHeaderDiscount(double.nan, 20000), equals(0));
      expect(clampHeaderDiscount(5000, -1), equals(0));
    });
  });

  group('line notes', () {
    final kopi = product(id: 'prd_1');

    test('a tap adds to an existing line of the product that has no note', () {
      final lines = addToCart(addToCart([], kopi), kopi);
      expect(lines, hasLength(1));
      expect(lines[0].qty, equals(2));
    });

    test('a line with a note never absorbs taps: a new plain line is added',
        () {
      final first = addToCart([], kopi);
      final noted = setLineNote(first, first[0].id, 'tidak pedas');
      final lines = addToCart(noted, kopi);
      expect(lines, hasLength(2));
      expect(lines[0].qty, equals(1));
      expect(lines[0].note, equals('tidak pedas'));
      expect(lines[1].qty, equals(1));
      expect(lines[1].note, isNull);
    });

    test('keeps tapping the plain line once it exists, leaving the noted one',
        () {
      final first = addToCart([], kopi);
      final noted = setLineNote(first, first[0].id, 'tidak pedas');
      final lines = addToCart(addToCart(addToCart(noted, kopi), kopi), kopi);
      expect(lines, hasLength(2));
      expect(lines[0].qty, equals(1));
      expect(lines[1].qty, equals(3));
    });

    test('two lines of one product with different notes stay separate', () {
      var lines = addToCart([], kopi);
      lines = setLineNote(lines, lines[0].id, 'a');
      lines = addToCart(lines, kopi);
      lines = setLineNote(lines, lines[1].id, 'b');
      expect(lines.map((l) => l.note).toList(), equals(['a', 'b']));
    });

    test('trims the note, and a blank note clears it', () {
      final lines = addToCart([], kopi);
      final noted = setLineNote(lines, lines[0].id, '  tanpa es  ');
      expect(noted[0].note, equals('tanpa es'));
      final cleared = setLineNote(noted, noted[0].id, '   ');
      expect(cleared[0].note, isNull);
    });

    test('caps the note at the server limit', () {
      final lines = addToCart([], kopi);
      final noted =
          setLineNote(lines, lines[0].id, 'x' * (maxLineNoteLength + 50));
      expect(noted[0].note, hasLength(maxLineNoteLength));
    });

    test('normalizeNote returns null for blank input', () {
      expect(normalizeNote(null), isNull);
      expect(normalizeNote(' \n '), isNull);
      expect(normalizeNote(' ok '), equals('ok'));
    });
  });

  group('line salespeople', () {
    final kopi = product(id: 'prd_1');

    test('a tap does not fold into a line with its own salesperson', () {
      // Oracle: pos-sales.test.ts "does not fold a tap into a line with its own salesperson".
      final own = CartLine(
        id: 'a',
        product: kopi,
        qty: 1,
        salesId: 'sls_b',
        salesName: 'Bayu',
      );
      final tapped = addToCart([own], own.product);
      expect(tapped, hasLength(2));
      expect(tapped[0], own);
      expect(tapped[1].salesId, isNull);
      expect(addToCart([CartLine(id: 'b', product: kopi, qty: 1)], kopi)[0].qty,
          2);
    });

    test('setLineSales sets, and empty id clears both fields', () {
      final lines = [
        CartLine(id: 'a', product: kopi, qty: 1),
        CartLine(id: 'b', product: kopi, qty: 1),
      ];
      final set = setLineSales(lines, 'a', id: 'sls_a', name: 'Ayu');
      expect(set[0].salesId, 'sls_a');
      expect(set[0].salesName, 'Ayu');
      expect(set[1], lines[1]);
      final cleared = setLineSales(set, 'a', id: '');
      expect(cleared[0].salesId, isNull);
      expect(cleared[0].salesName, isNull);
      final nulled = setLineSales(set, 'a');
      expect(nulled[0].salesId, isNull);
      expect(nulled[0].salesName, isNull);
    });
  });

  group('bill discount', () {
    test('a percent resolves against the base and carries the percent', () {
      final r = resolveBillDiscount(const BillDiscount(percent: 10), 50000);
      expect((r.amount, r.percent), equals((5000, 10)));
    });

    test('a percent rounds to a whole rupiah', () {
      final a = resolveBillDiscount(const BillDiscount(percent: 10), 34815);
      final b = resolveBillDiscount(const BillDiscount(percent: 10), 34814);
      expect((a.amount, a.percent), equals((3482, 10)));
      expect((b.amount, b.percent), equals((3481, 10)));
    });

    test('a flat amount resolves as-is, clamped to the base', () {
      final a = resolveBillDiscount(const BillDiscount(amount: 8000), 50000);
      final b = resolveBillDiscount(const BillDiscount(amount: 90000), 50000);
      expect((a.amount, a.percent), equals((8000, 0)));
      expect((b.amount, b.percent), equals((50000, 0)));
    });

    test('clamps percent to 0-100', () {
      final a = resolveBillDiscount(const BillDiscount(percent: 250), 50000);
      final b = resolveBillDiscount(const BillDiscount(percent: -5), 50000);
      final c =
          resolveBillDiscount(const BillDiscount(percent: double.nan), 50000);
      expect((a.amount, a.percent), equals((50000, 100)));
      expect((b.amount, b.percent), equals((0, 0)));
      expect((c.amount, c.percent), equals((0, 0)));
    });

    test('percent wins when both are present, nothing resolves to zero', () {
      expect(
          resolveBillDiscount(
                  const BillDiscount(percent: 10, amount: 999), 50000)
              .amount,
          equals(5000));
      final none = resolveBillDiscount(const BillDiscount(), 50000);
      expect((none.amount, none.percent), equals((0, 0)));
      final zeroBase = resolveBillDiscount(const BillDiscount(percent: 10), 0);
      expect((zeroBase.amount, zeroBase.percent), equals((0, 10)));
    });

    test('setting one mode clears the other', () {
      expect(setBillDiscount(const BillDiscount(percent: 10)),
          equals(const BillDiscount(percent: 10)));
      expect(setBillDiscount(const BillDiscount(amount: 5000)),
          equals(const BillDiscount(amount: 5000)));
      expect(setBillDiscount(const BillDiscount(percent: 0)),
          equals(const BillDiscount()));
      expect(setBillDiscount(const BillDiscount(percent: 150)),
          equals(const BillDiscount(percent: 100)));
      expect(setBillDiscount(const BillDiscount(percent: 10, amount: 999)),
          equals(const BillDiscount(percent: 10)));
    });
  });

  group('priced and promoted lines', () {
    final plain = CartLine(id: 'a', product: product(), qty: 1);

    test('sells a line at the resolved unit price, else the product price', () {
      expect(linePrice(plain.copyWith(unitPrice: 8000)), 8000);
      expect(linePrice(plain), 10000);
      expect(
        linePrice(plain.copyWith(product: product(sellPrice: null))),
        0,
      );
    });

    test('says whether a line went through pricing or promotions', () {
      expect(hasPricingParts(plain), isFalse);
      expect(hasPricingParts(plain.copyWith(discountFormula: '10')), isFalse);
      expect(hasPricingParts(plain.copyWith(unitPrice: 1)), isTrue);
      expect(
        hasPricingParts(plain.copyWith(priceSource: PriceSource.product)),
        isTrue,
      );
      expect(
        hasPricingParts(
          plain.copyWith(
            initialDiscount: const LineInitialDiscount(
              formula: '5',
              source: POSInitialDiscountSource.product,
              label: '',
            ),
          ),
        ),
        isTrue,
      );
      expect(
        hasPricingParts(plain.copyWith(initialDiscountOverridden: true)),
        isTrue,
      );
      expect(hasPricingParts(plain.copyWith(promotions: const [])), isTrue);
      expect(
        hasPricingParts(plain.copyWith(excludesHeaderDiscount: false)),
        isTrue,
      );
    });
  });

  // `pos-cart.test.ts` "serial numbers on cart lines" (nomor seri, Tahap 5).
  group('serial numbers on cart lines', () {
    final phone = product(id: 'prd_phone', name: 'HP')
        .copyWith(serialTracking: SerialTracking.unique);
    final milk = product(id: 'prd_milk', name: 'Susu')
        .copyWith(serialTracking: SerialTracking.batch);
    CartSerial imei(String number) => CartSerial(number: number, quantity: 1);

    test('keeps the numbers of a line a tap adds a unit to', () {
      final lines = [
        CartLine(id: 'l1', product: phone, qty: 1, serials: [imei('A1')]),
      ];
      expect(
        addToCart(lines, phone)[0],
        CartLine(id: 'l1', product: phone, qty: 2, serials: [imei('A1')]),
      );
    });

    test(
        'never takes a UNIQUE line below its IMEIs: an IMEI leaves only by being removed',
        () {
      final lines = [
        CartLine(
          id: 'l1',
          product: phone,
          qty: 3,
          serials: [imei('A1'), imei('A2')],
        ),
      ];
      expect(setLineQty(lines, 'l1', 1)[0].qty, 2);
      expect(setLineQty(lines, 'l1', 2)[0].serials, [imei('A1'), imei('A2')]);
    });

    test(
        'takes the units of a BATCH line that goes down from its last lot first',
        () {
      final lines = [
        CartLine(
          id: 'l1',
          product: milk,
          qty: 5,
          serials: const [
            CartSerial(number: 'L1', quantity: 3),
            CartSerial(number: 'L2', quantity: 2),
          ],
        ),
      ];
      expect(
        setLineQty(lines, 'l1', 2)[0],
        CartLine(
          id: 'l1',
          product: milk,
          qty: 2,
          serials: const [CartSerial(number: 'L1', quantity: 2)],
        ),
      );
      // Going up leaves the lots alone: the new units have no number yet.
      expect(setLineQty(lines, 'l1', 7)[0].serials, lines[0].serials);
    });

    test('leaves a line without numbers as it was', () {
      final lines = [CartLine(id: 'l1', product: product(), qty: 2)];
      expect(
        setLineQty(lines, 'l1', 1)[0],
        CartLine(id: 'l1', product: product(), qty: 1),
      );
    });

    test(
        'setLineSerials replaces the numbers; a UNIQUE line grows to its IMEI count',
        () {
      final lines = [
        CartLine(id: 'l1', product: phone, qty: 1, serials: [imei('A1')]),
        CartLine(id: 'l2', product: milk, qty: 4),
      ];
      final next = setLineSerials(lines, 'l1', [imei('B1'), imei('B2')]);
      expect(
        next[0],
        CartLine(
          id: 'l1',
          product: phone,
          qty: 2,
          serials: [imei('B1'), imei('B2')],
        ),
      );
      expect(
        setLineSerials(lines, 'l2', const [
          CartSerial(number: 'L1', quantity: 1),
        ])[1],
        CartLine(
          id: 'l2',
          product: milk,
          qty: 4,
          serials: const [CartSerial(number: 'L1', quantity: 1)],
        ),
      );
      expect(lines[0].serials, [imei('A1')]);
    });

    test(
        'setLineSerials takes a removed IMEI off with its unit, and the line with its last unit',
        () {
      final lines = [
        CartLine(
          id: 'l1',
          product: phone,
          qty: 3,
          serials: [imei('A1'), imei('A2')],
        ),
      ];
      // One IMEI removed: 3 units become 2, one of them still without an IMEI.
      expect(
        setLineSerials(lines, 'l1', [imei('A2')])[0],
        CartLine(id: 'l1', product: phone, qty: 2, serials: [imei('A2')]),
      );
      final single = [
        CartLine(id: 'l1', product: phone, qty: 1, serials: [imei('A1')]),
      ];
      expect(setLineSerials(single, 'l1', const []), isEmpty);
    });
  });

  group('linePrice', () {
    const kopi = Product(
      id: 'p',
      name: 'Kopi',
      sellPrice: 3000,
      unitId: 'bungkus',
      units: [
        ProductOtherUnit(unitId: 'dus', quantity: 40, sellPrice: 110000),
        ProductOtherUnit(unitId: 'renteng', quantity: 10),
      ],
    );
    num priceOf({String? unitId, num? unitFactor, num? unitPrice}) => linePrice(
          CartLine(
            id: 'a',
            product: kopi,
            qty: 1,
            unitId: unitId,
            unitFactor: unitFactor,
            unitPrice: unitPrice,
          ),
        );

    test('is the price of the unit of the line while nothing priced it', () {
      expect(priceOf(), 3000);
      expect(priceOf(unitId: 'bungkus'), 3000);
      expect(priceOf(unitId: 'dus'), 110000);
      expect(priceOf(unitId: 'renteng'), 30000);
      expect(priceOf(unitId: 'dus', unitFactor: 48), 144000);
      expect(priceOf(unitId: 'dus', unitPrice: 105000), 105000);
    });
  });

  group('a product sold in more than one unit', () {
    final fixture = readUnitFixture();
    final cases = [
      for (final c in fixture['cases']! as List) c as Map<String, Object?>,
    ];
    test('reads every case of the fixture', () => expect(cases, hasLength(49)));
    for (final c in cases) {
      test(c['name'], () {
        expect(runUnitCase(fixture, c), expectedUnitResult(fixture, c));
      });
    }

    final kopi = unitProduct(fixture, 'kopi');
    final units = kopi.units!;
    const dus = CartUnit(unitId: 'dus', factor: 40);
    final own = CartLine(id: 'a', product: kopi, qty: 2);

    test('names the unit of every line, the own one included', () {
      expect(
        lineUnit(own),
        (unitId: 'bungkus', factor: 1, unit: kopi.unit, isOwn: true),
      );
      expect(
        lineUnit(own.copyWith(unitId: 'bungkus', unitFactor: 1)),
        lineUnit(own),
      );
      // The content is the one the line keeps, not the one of now; a line that keeps none reads it.
      expect(
        lineUnit(own.copyWith(unitId: 'dus', unitFactor: 48)),
        (unitId: 'dus', factor: 48, unit: units[0].unit, isOwn: false),
      );
      final box = own.copyWith(unitId: 'dus');
      expect(lineUnit(box).factor, 40);
      expect(sameLineUnit(box, box.copyWith(unitFactor: 40.00001)), isTrue);
      expect(
        sameLineUnit(
          box.copyWith(unitFactor: 40),
          box.copyWith(unitFactor: 40.0001),
        ),
        isFalse,
      );
    });

    test('counts a line in the own unit, and leaves a quantity already in it',
        () {
      expect(lineBaseQty(own.copyWith(unitId: 'dus', unitFactor: 40)), 80);
      // Hours of work are charged as they were written, more decimals than a stored quantity has.
      expect(lineBaseQty(own.copyWith(qty: 1 / 3)), 1 / 3);
    });

    test('offers the own unit first and then the others in their order', () {
      expect(unitsForSale(kopi), [
        (unitId: 'bungkus', name: 'Bungkus', factor: 1, sellPrice: 3000),
        (unitId: 'renteng', name: 'Renteng', factor: 10, sellPrice: null),
        (unitId: 'dus', name: 'Dus', factor: 40, sellPrice: 110000),
      ]);
      expect(unitsForSale(product()), hasLength(1));
    });

    test('offers a bundle in its own unit only', () {
      final bundle = unitProduct(fixture, 'paket');
      expect([for (final u in unitsForSale(bundle)) u.unitId], ['pcs']);
    });

    test('keeps the order of units with the same sort', () {
      final many = kopi.copyWith(
        units: [
          for (var i = 0; i < 60; i++)
            ProductOtherUnit(unitId: 'u$i', quantity: 2, sort: i % 2),
        ],
      );
      expect(
        [for (final u in unitsForSale(many).skip(1)) u.unitId],
        [
          for (var i = 0; i < 60; i += 2) 'u$i',
          for (var i = 1; i < 60; i += 2) 'u$i',
        ],
      );
    });

    test('prices a line whose unit changed from that unit', () {
      final lines = [
        own.copyWith(
          qty: 1,
          unitPrice: 2500,
          priceSource: PriceSource.adjustment,
        ),
      ];
      expect(linePrice(setLineUnit(lines, 'a', dus).single), 110000);
    });

    test('keeps the price of a line asked for the unit it already has', () {
      final lines = [
        own.copyWith(qty: 1, unitId: 'dus', unitFactor: 40, unitPrice: 99000),
      ];
      expect(setLineUnit(lines, 'a', dus).single.unitPrice, 99000);
    });

    test('leaves an add-on in its unit and in step with its menu', () {
      final lines = [
        own.copyWith(qty: 3),
        CartLine(
          id: 'b',
          product: product(id: 'saus'),
          qty: 6,
          addon: const CartAddon(
            parentId: 'a',
            groupId: 'g',
            optionId: 'o',
            perUnit: 2,
          ),
        ),
      ];
      expect(setLineUnit(lines, 'b', dus), lines);
      expect(setLineUnit(lines, 'a', dus)[1], lines[1]);
    });

    test('takes the units of the products read again, and nothing else of them',
        () {
      final lines = [
        own.copyWith(qty: 1, unitId: 'dus', unitFactor: 40),
        CartLine(id: 'b', product: product(id: 'other'), qty: 1),
      ];
      final now = kopi.copyWith(
        name: 'Kopi Baru',
        sellPrice: 1,
        units: [units[0].copyWith(quantity: 48)],
      );
      final next = refreshLineUnits(lines, [now]);
      expect(
        next[0],
        lines[0].copyWith(product: kopi.copyWith(units: now.units)),
      );
      expect(identical(next[1], lines[1]), isTrue);
      expect(staleLineUnit(next[0]), const StaleLineUnit.content(48));
      expect(refreshLineUnits(lines, const []), lines);
    });

    test('takes an add-on out of step only until its menu is picked again', () {
      final saus = product(id: 'saus', unitId: 'pcs');
      final sausNow = saus.copyWith(unitId: 'dus', units: const []);
      MenuSelection pick(Product p) => (
            addons: [
              (
                group: const AddonGroup(id: 'g', name: 'Saus'),
                option: const AddonOption(id: 'o', price: 500),
                product: p,
                quantity: 1,
              ),
            ],
            choices: const [],
          );
      final held = refreshLineUnits(
        addMenuToCart(const [], kopi, pick(saus), 1),
        [sausNow],
      );
      expect((held[1].unitId, held[1].unitFactor), ('pcs', 1));
      expect(staleLineUnit(held[1]), const StaleLineUnit.removed());
      // The same menu rung up again is sold with the new unit, so it does not join.
      expect(addMenuToCart(held, kopi, pick(sausNow), 1), hasLength(4));
      final again = replaceMenuSelection(held, held[0].id, pick(sausNow));
      expect(again[1].id, held[1].id);
      expect(again[1].product, sausNow);
      expect((again[1].unitId, again[1].unitFactor), (null, null));
    });
  });
}
