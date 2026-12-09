/*
 * Copyright (c) Portalnesia - All Rights Reserved
 * Unauthorized copying of this file, via any medium is strictly prohibited
 * Proprietary and confidential
 * Written by Putu Aditya <aditya@portalnesia.com>
 */

// Port of `packages/shared/src/pos/pos-promotion.test.ts`. Inputs and expectations are the
// source's; `undefined` reads as `null`, and the web's `{ taxEnabled, inclusiveTax }` is the
// till's `POSPreferences`.
import 'dart:convert';

import 'package:pn_pos/src/pos_calculations.dart';
import 'package:pn_pos/src/pos_cart.dart';
import 'package:pn_pos/src/permissions.dart';
import 'package:pn_pos/src/pos_promotion.dart';
import 'package:pn_pos/src/price_resolver.dart';
import 'package:pn_types/src/pos.dart';
import 'package:pn_types/src/pos_promotion.dart';
import 'package:pn_types/src/product.dart';
import 'package:test/test.dart';

const noTax = POSPreferences(requireShift: false);

Product product({
  String id = 'prd_kopi',
  bool wholesaleEnabled = false,
  String? defaultDiscountFormula,
  String? taxId,
  ProductTax? tax,
}) =>
    Product(
      id: id,
      name: 'Kopi',
      sellPrice: 15000,
      unitId: 'unt_pcs',
      unit: const ProductUnit(id: 'unt_pcs', conversionRatio: 1),
      categoryId: 'cat_minum',
      merekId: 'brd_1',
      isActive: true,
      wholesaleEnabled: wholesaleEnabled,
      defaultDiscountFormula: defaultDiscountFormula,
      taxId: taxId,
      tax: tax,
    );

CartLine line(String id, {num qty = 1, Product? p}) =>
    CartLine(id: id, product: p ?? product(), qty: qty);

POSPromotionTargets targets(String scope, [List<String> products = const []]) =>
    POSPromotionTargets(scope: scope, products: products);

const openSchedule = POSPromotionSchedule(channelPos: true, channelSales: true);

POSPromotionRule rule({
  String id = 'prm_1',
  String code = 'PRM-1',
  String name = 'Promo Kopi',
  bool isStackable = true,
  bool allowOtherDiscounts = true,
  bool isManual = false,
  String conditionType = 'ITEM_QTY',
  String? conditionNote,
  num minQty = 1,
  num minAmount = 0,
  bool isMultiple = false,
  String resultType = 'ITEM_DISCOUNT',
  String formula = '10',
  num maxDiscountedQty = 0,
  POSPromotionTargets? condition,
  POSPromotionTargets? result,
  POSPromotionSchedule schedule = openSchedule,
}) =>
    POSPromotionRule(
      id: id,
      code: code,
      name: name,
      isStackable: isStackable,
      allowOtherDiscounts: allowOtherDiscounts,
      isManual: isManual,
      conditionType: conditionType,
      conditionNote: conditionNote,
      minQty: minQty,
      minAmount: minAmount,
      isMultiple: isMultiple,
      resultType: resultType,
      formula: formula,
      maxDiscountedQty: maxDiscountedQty,
      condition: condition ?? targets('SELECTED', ['prd_kopi']),
      result: result ?? targets('SELECTED', ['prd_kopi']),
      schedule: schedule,
    );

PromotionContext ctx({
  String clock = '10:00:00',
  List<String> manualPromotionIds = const [],
  List<String> excludedPromotionIds = const [],
}) =>
    PromotionContext(
      date: '2026-12-08',
      clock: clock,
      branchId: 'br_1',
      outletId: 'out_1',
      taxEnabled: false,
      taxInclusive: false,
      manualPromotionIds: manualPromotionIds,
      excludedPromotionIds: excludedPromotionIds,
    );

POSPriceAdjustmentSyncResponse sync({
  bool enabled = true,
  List<POSPriceCandidate> priceRows = const [],
  List<POSPriceCandidate> discountRows = const [],
}) =>
    POSPriceAdjustmentSyncResponse(
      enabled: enabled,
      syncedAt: '2026-12-08T00:00:00Z',
      branchId: 'br_1',
      generalCategoryId: 'sc_umum',
      salesCategories: const [
        POSSalesCategoryItem(id: 'sc_umum', name: 'Umum'),
        POSSalesCategoryItem(id: 'sc_grosir', name: 'Grosir'),
      ],
      priceRows: priceRows,
      discountRows: discountRows,
    );

POSPriceCandidate row({
  String categoryId = 'sc_grosir',
  String adjustmentId = 'adj_1',
  String effectiveDate = '2026-12-01',
  num? minQty,
  num? price,
  String? discountFormula,
}) =>
    POSPriceCandidate(
      categoryId: categoryId,
      adjustmentId: adjustmentId,
      number: 'PHD/1',
      effectiveDate: effectiveDate,
      createdAt: '2026-12-01T00:00:00Z',
      productId: 'prd_kopi',
      minQty: minQty,
      price: price,
      discountFormula: discountFormula,
    );

const grosir = PricingCustomer(
  priceCategoryId: 'sc_grosir',
  discountCategoryId: 'sc_grosir',
);

LineInitialDiscount initial(
  String formula,
  POSInitialDiscountSource source, [
  String label = '',
]) =>
    LineInitialDiscount(formula: formula, source: source, label: label);

void main() {
  group('cartPricingFromSync', () {
    test('is null while the add-on is off, so the cart prices from sell_price',
        () {
      expect(cartPricingFromSync(sync(enabled: false)), isNull);
      expect(cartPricingFromSync(null), isNull);
    });

    test('keeps the category names for the starting-discount label', () {
      final pricing = cartPricingFromSync(sync());
      expect(pricing?.categoryNames['sc_grosir'], 'Grosir');
      expect(pricing?.generalCategoryId, 'sc_umum');
    });
  });

  group('priceCart', () {
    test('leaves a line untouched while customer pricing is off', () {
      final plain = line('a', qty: 2);
      final out = priceCart([plain], date: '2026-12-08');
      expect(out.single, plain);
    });

    test('takes the price off a line once customer pricing is switched off',
        () {
      final priced = line('a').copyWith(
        unitPrice: 12000,
        priceSource: PriceSource.adjustment,
        initialDiscount: initial('5', POSInitialDiscountSource.customer),
      );
      expect(priceCart([priced], date: '2026-12-08').single, line('a'));
    });

    test('prices from the customer category and its wholesale tier', () {
      final pricing = cartPricingFromSync(
        sync(
          priceRows: [
            row(price: 13500),
            row(adjustmentId: 'adj_2', minQty: 10, price: 12500),
          ],
        ),
      );
      final wholesale = product(wholesaleEnabled: true);
      final out = priceCart(
        [line('a', qty: 2, p: wholesale), line('b', qty: 12, p: wholesale)],
        date: '2026-12-08',
        pricing: pricing,
        customer: grosir,
      );
      expect(out[0].unitPrice, 13500);
      expect(out[0].priceSource, PriceSource.adjustment);
      expect(out[1].unitPrice, 12500);
    });

    test('ignores rows that start after the sale date', () {
      final pricing = cartPricingFromSync(
        sync(priceRows: [row(price: 13500, effectiveDate: '2026-12-09')]),
      );
      final out = priceCart(
        [line('a')],
        date: '2026-12-08',
        pricing: pricing,
        customer: grosir,
      );
      expect(out.single.unitPrice, 15000);
      expect(out.single.priceSource, PriceSource.product);
    });

    test('reads a walk-in sale as Umum', () {
      final pricing = cartPricingFromSync(
        sync(discountRows: [row(categoryId: 'sc_umum', discountFormula: '5')]),
      );
      final out = priceCart([line('a')], date: '2026-12-08', pricing: pricing);
      expect(
        out.single.initialDiscount,
        initial('5', POSInitialDiscountSource.adjustment, 'Umum'),
      );
    });

    test(
        'gives the starting discount from the category, then the customer, then the product',
        () {
      final pricing = cartPricingFromSync(
        sync(discountRows: [row(discountFormula: '5+2')]),
      );
      expect(
        priceCart(
          [line('a')],
          date: '2026-12-08',
          pricing: pricing,
          customer: grosir,
        ).single.initialDiscount,
        initial('5+2', POSInitialDiscountSource.adjustment, 'Grosir'),
      );

      final none = cartPricingFromSync(sync());
      final withDefault = line('a', p: product(defaultDiscountFormula: '3'));
      expect(
        priceCart(
          [withDefault],
          date: '2026-12-08',
          pricing: none,
          customer: const PricingCustomer(defaultDiscountFormula: '#1000'),
        ).single.initialDiscount,
        initial('#1000', POSInitialDiscountSource.customer),
      );
      expect(
        priceCart(
          [withDefault],
          date: '2026-12-08',
          pricing: none,
        ).single.initialDiscount,
        initial('3', POSInitialDiscountSource.product),
      );
    });

    test('keeps a starting discount the cashier changed or removed', () {
      final pricing = cartPricingFromSync(
        sync(discountRows: [row(discountFormula: '5')]),
      );
      final changed = line('a').copyWith(
        initialDiscountOverridden: true,
        initialDiscount: initial(
          '2',
          POSInitialDiscountSource.adjustment,
          'Grosir',
        ),
      );
      final removed = line('b').copyWith(initialDiscountOverridden: true);
      final out = priceCart(
        [changed, removed],
        date: '2026-12-08',
        pricing: pricing,
        customer: grosir,
      );
      expect(out[0].initialDiscount?.formula, '2');
      expect(out[1].initialDiscount, isNull);
    });
  });

  group('applyCartPromotions', () {
    test(
        'composes the starting discount and the cashier step when promotions are off',
        () {
      final lines = [
        line('a').copyWith(
          discountPercent: 10,
          initialDiscount: initial('5', POSInitialDiscountSource.product),
        ),
        line('b').copyWith(discountAmount: 2000),
      ];
      final out = applyCartPromotions(lines, null, ctx());
      expect(out.lines[0].discountFormula, '5+10');
      expect(out.lines[0].discountPercent, 10);
      // A plain line keeps the old fields and no formula.
      expect(out.lines[1], lines[1]);
      expect(out.transactionPromotions, isEmpty);
    });

    test(
        'changes the formula when the cashier edits Rp/% on a line holding a promotion',
        () {
      final first = applyCartPromotions([line('a', qty: 2)], [rule()], ctx());
      expect(first.lines.single.discountFormula, '10');
      final edited = applyCartPromotions(
        [first.lines.single.copyWith(discountAmount: 1000)],
        [rule()],
        ctx(),
      );
      expect(edited.lines.single.discountFormula, '10+#1000');
    });

    test(
        'puts the promotion first, then the starting discount, then the cashier',
        () {
      final out = applyCartPromotions(
        [
          line('a').copyWith(
            discountPercent: 2,
            initialDiscount: initial('5', POSInitialDiscountSource.customer),
          ),
        ],
        [rule()],
        ctx(),
      );
      final l = out.lines.single;
      expect(l.discountFormula, '10+5+2');
      expect(l.promotions, const [
        AppliedLinePromo(
          promotionId: 'prm_1',
          name: 'Promo Kopi',
          formula: '10',
          sequence: 1,
          discountAmount: 1500,
          allowOtherDiscounts: true,
        ),
      ]);
      expect(l.excludesHeaderDiscount, isNull);
    });

    test('gives buy two get one free on the third unit only', () {
      final b2g1 = rule(
        minQty: 2,
        formula: '100',
        maxDiscountedQty: 1,
        isMultiple: true,
        isStackable: false,
      );
      expect(
        applyCartPromotions(
          [line('a', qty: 2)],
          [b2g1],
          ctx(),
        ).lines.single.promotions,
        isNull,
      );
      final three = applyCartPromotions(
        [line('a', qty: 3)],
        [b2g1],
        ctx(),
      ).lines.single;
      expect(three.promotions?.first.formula, '#15000');
      expect(three.promotions?.first.discountAmount, 15000);
    });

    test(
        'strips the starting discount and the cashier step off a line holding an exclusive promotion',
        () {
      final out = applyCartPromotions(
        [
          line('a').copyWith(
            discountPercent: 5,
            initialDiscount: initial('3', POSInitialDiscountSource.product),
          ),
          line('b', p: product(id: 'prd_teh')).copyWith(discountPercent: 5),
        ],
        [rule(allowOtherDiscounts: false)],
        ctx(),
      );
      final held = out.lines[0];
      expect(held.discountFormula, '10');
      expect(held.discountPercent, isNull);
      expect(held.initialDiscount, isNull);
      expect(held.excludesHeaderDiscount, isTrue);
      // The other line is not touched.
      expect(out.lines[1].discountPercent, 5);
      expect(out.lines[1].excludesHeaderDiscount, isNull);
    });

    test(
        'measures an amount condition with the exclusive line stripped of its other discounts',
        () {
      // 2 x 15.000 = 30.000; 10% promo -> 27.000. The 50% cashier step would leave 13.500 and
      // miss the 20.000 threshold, but it is stripped, so the line counts as 27.000 and the
      // transaction promo lands.
      final spend = rule(
        id: 'prm_spend',
        code: 'PRM-9',
        name: 'Belanja 20rb',
        conditionType: 'TRANSACTION_AMOUNT',
        minAmount: 20000,
        resultType: 'TRANSACTION_DISCOUNT',
        formula: '#1000',
        condition: targets('ALL'),
        result: targets('ALL'),
      );
      final out = applyCartPromotions(
        [line('a', qty: 2).copyWith(discountPercent: 50)],
        [rule(allowOtherDiscounts: false), spend],
        ctx(),
      );
      expect(out.transactionPromotions.map((p) => p.promotionId), [
        'prm_spend',
      ]);
    });

    test('keeps only the promotions the schedule allows now, here, at the till',
        () {
      final lines = [line('a')];
      List<AppliedLinePromo>? landed(
        POSPromotionSchedule schedule, [
        String clock = '10:00:00',
      ]) =>
          applyCartPromotions(
            lines,
            [rule(schedule: schedule)],
            ctx(clock: clock),
          ).lines.single.promotions;

      final hours = openSchedule.copyWith(timeFrom: '14:00', timeTo: '17:00');
      expect(landed(hours, '10:00:00'), isNull);
      expect(landed(hours, '15:00:00'), hasLength(1));
      expect(landed(openSchedule.copyWith(outletIds: ['out_2'])), isNull);
      expect(landed(openSchedule.copyWith(channelPos: false)), isNull);
      expect(landed(openSchedule.copyWith(startAt: '2026-12-09')), isNull);
    });

    test(
        'applies a hand-picked promotion only once it is picked, and offers it meanwhile',
        () {
      final instagram = rule(
        id: 'prm_ig',
        code: 'PRM-IG',
        name: 'Follow Instagram',
        isManual: true,
        conditionType: 'OTHER',
        conditionNote: 'Tunjukkan akun yang sudah follow',
        minQty: 0,
        resultType: 'TRANSACTION_DISCOUNT',
        formula: '5',
        result: targets('ALL'),
      );
      final lines = [line('a', qty: 2)];
      final idle = applyCartPromotions(lines, [instagram], ctx());
      expect(idle.transactionPromotions, isEmpty);
      expect(idle.manualPromotions.map((r) => r.id), ['prm_ig']);

      final picked = applyCartPromotions(
        lines,
        [instagram],
        ctx(manualPromotionIds: ['prm_ig']),
      );
      expect(picked.transactionPromotions, const [
        AppliedTransactionPromo(
          promotionId: 'prm_ig',
          name: 'Follow Instagram',
          formula: '5',
          sequence: 1,
          discountAmount: 1500,
        ),
      ]);
    });

    test('drops a promotion the cashier took off', () {
      final out = applyCartPromotions(
        [line('a')],
        [rule()],
        ctx(excludedPromotionIds: ['prm_1']),
      );
      expect(out.lines.single.promotions, isNull);
      expect(out.lines.single.discountFormula, isNull);
    });

    test('removes the promotion data once promotions are switched off', () {
      final first = applyCartPromotions(
        [line('a')],
        [rule(allowOtherDiscounts: false)],
        ctx(),
      ).lines;
      expect(applyCartPromotions(first, null, ctx()).lines.single, line('a'));
    });

    test('prices with the resolved unit price', () {
      final out = applyCartPromotions(
        [line('a').copyWith(unitPrice: 10000)],
        [rule()],
        ctx(),
      );
      expect(out.lines.single.promotions?.first.discountAmount, 1000);
    });
  });

  group('summarizeCart', () {
    test('matches the old bill discount when nothing is promoted or excluded',
        () {
      final lines = [
        line('a', qty: 2),
        line('b').copyWith(discountPercent: 10),
      ];
      final s = summarizeCart(
        lines,
        const [],
        const BillDiscount(percent: 10),
        noTax,
      );
      final old = totalsOfLines(lines, preferences: noTax);
      expect(s.totals.grandTotal, old.grandTotal);
      expect(s.totals.discount, old.discount);
      expect(
        s.bill,
        resolveBillDiscount(const BillDiscount(percent: 10), old.grandTotal),
      );
      expect(s.grandTotal, old.grandTotal - s.bill.amount);
    });

    test(
        'takes the bill percent only from lines that are not held by an exclusive promotion',
        () {
      final lines = [
        line(
          'a',
          qty: 2,
        ).copyWith(excludesHeaderDiscount: true, discountFormula: '10'),
        line('b'),
      ];
      final s = summarizeCart(
        lines,
        const [],
        const BillDiscount(percent: 10),
        noTax,
      );
      expect(s.billBasis, 15000);
      expect(s.bill.amount, 1500);
      expect(s.grandTotal, 27000 + 15000 - 1500);
    });

    test('takes transaction promotions off before the bill discount', () {
      final lines = [line('a', qty: 2)];
      const promos = [
        AppliedTransactionPromo(
          promotionId: 'p',
          name: 'P',
          formula: '#5000',
          sequence: 1,
          discountAmount: 5000,
        ),
      ];
      final s = summarizeCart(
        lines,
        promos,
        const BillDiscount(amount: 100000),
        noTax,
      );
      expect(s.promotionDiscount, 5000);
      // A flat amount is capped at what is left after the promotion.
      expect(s.bill.amount, 25000);
      expect(s.grandTotal, 0);
      // A percent is taken from the lines, not from what the promotion left.
      expect(
        summarizeCart(
          lines,
          promos,
          const BillDiscount(percent: 10),
          noTax,
        ).bill.amount,
        3000,
      );
    });

    test(
        'takes no bill discount at all when every line is held by an exclusive promotion',
        () {
      final lines = [
        line('a', qty: 2).copyWith(excludesHeaderDiscount: true),
        line('b').copyWith(excludesHeaderDiscount: true),
      ];
      for (final bill in const [
        BillDiscount(percent: 10),
        BillDiscount(amount: 5000),
      ]) {
        final s = summarizeCart(lines, const [], bill, noTax);
        expect(s.allLinesExclusive, isTrue);
        expect(s.bill, (amount: 0, percent: 0));
        expect(s.grandTotal, 45000);
      }
      expect(
        summarizeCart(
          [line('a').copyWith(excludesHeaderDiscount: true), line('b')],
          const [],
          const BillDiscount(),
          noTax,
        ).allLinesExclusive,
        isFalse,
      );
      expect(
        summarizeCart(const [], const [], const BillDiscount(), noTax)
            .allLinesExclusive,
        isFalse,
      );
    });

    test(
        'builds the percent basis line by line from subtotal and tax, as the server does',
        () {
      const tax = POSPreferences(requireShift: false, taxEnabled: true);
      final taxed = product(
        taxId: 'tax_1',
        tax: const ProductTax(id: 'tax_1', rate: 11),
      );
      final lines = [
        line('a', qty: 3, p: taxed).copyWith(discountPercent: 7),
        line('b', p: taxed).copyWith(excludesHeaderDiscount: true),
        line('c', qty: 2, p: taxed).copyWith(discountAmount: 333),
      ];
      final included = totalsOfLines([lines[0], lines[2]], preferences: tax);
      final s = summarizeCart(
        lines,
        const [],
        const BillDiscount(percent: 12.5),
        tax,
      );
      expect(
        s.billBasis,
        closeTo(included.subtotal - included.discount + included.tax, 1e-9),
      );
      expect(s.bill.amount, (s.billBasis * 12.5 / 100).round());
    });

    test('totals with the resolved unit price', () {
      expect(
        summarizeCart(
          [line('a', qty: 2).copyWith(unitPrice: 12000)],
          const [],
          const BillDiscount(),
          noTax,
        ).grandTotal,
        24000,
      );
    });
  });

  group('posCheckoutItem', () {
    test(
        'sends a line without promotion or starting discount exactly as before',
        () {
      final plain = line(
        'a',
        qty: 2,
        p: product(taxId: 'tax_1'),
      ).copyWith(discountPercent: 10, note: 'tanpa gula');
      expect(
        jsonEncode(posCheckoutItem(plain, taxEnabled: true)),
        jsonEncode({
          'product_id': 'prd_kopi',
          'unit_id': 'unt_pcs',
          'quantity': 2,
          'price': 15000,
          'tax_id': 'tax_1',
          'discount_percent': 10,
          'note': 'tanpa gula',
        }),
      );
      expect(
        jsonEncode(
          posCheckoutItem(
            line('b').copyWith(discountFormula: '2+#500'),
            taxEnabled: false,
          ),
        ),
        jsonEncode({
          'product_id': 'prd_kopi',
          'unit_id': 'unt_pcs',
          'quantity': 1,
          'price': 15000,
          'discount_formula': '2+#500',
        }),
      );
    });

    test('sends the resolved price on a plain line', () {
      expect(
        posCheckoutItem(
          line('a').copyWith(
            unitPrice: 12500,
            priceSource: PriceSource.adjustment,
          ),
          taxEnabled: false,
        ).price,
        12500,
      );
    });

    test('sends the promotions and the non-promotion part separately', () {
      final promoted = applyCartPromotions(
        [
          line('a').copyWith(
            discountPercent: 2,
            initialDiscount: initial(
              '5',
              POSInitialDiscountSource.adjustment,
              'Grosir',
            ),
          ),
        ],
        [rule()],
        ctx(),
      ).lines.single;
      expect(
        posCheckoutItem(promoted, taxEnabled: false),
        const POSCheckoutItemDTO(
          productId: 'prd_kopi',
          unitId: 'unt_pcs',
          quantity: 1,
          price: 15000,
          discountFormula: '10+5+2',
          manualDiscountFormula: '5+2',
          promotions: [
            POSAppliedPromotionInput(promotionId: 'prm_1', formula: '10'),
          ],
          initialDiscountFormula: '5',
          initialDiscountSource: POSInitialDiscountSource.adjustment,
          initialDiscountLabel: 'Grosir',
          excludesHeaderDiscount: false,
        ),
      );
    });

    test('marks a line held by an exclusive promotion and sends no manual part',
        () {
      final held = applyCartPromotions(
        [line('a').copyWith(discountPercent: 5)],
        [rule(allowOtherDiscounts: false)],
        ctx(),
      ).lines.single;
      final item = posCheckoutItem(held, taxEnabled: false);
      expect(item.excludesHeaderDiscount, isTrue);
      expect(item.manualDiscountFormula, isNull);
      expect(item.promotions, const [
        POSAppliedPromotionInput(promotionId: 'prm_1', formula: '10'),
      ]);
    });

    test('sends a starting discount alone as the manual part', () {
      final l = applyCartPromotions(
        [
          line('a').copyWith(
            initialDiscount:
                initial('#1000', POSInitialDiscountSource.customer),
          ),
        ],
        null,
        ctx(),
      ).lines.single;
      final item = posCheckoutItem(l, taxEnabled: false);
      expect(item.manualDiscountFormula, '#1000');
      expect(item.promotions, isNull);
      expect(item.initialDiscountLabel, isNull);
    });
  });

  group('posCheckoutHeader', () {
    test('adds nothing to a sale without promotions or overrides', () {
      final h = posCheckoutHeader([line('a')], const [], const []);
      expect(h.promotions, isNull);
      expect(h.discountOverrides, isNull);
    });

    test(
        'numbers the overrides by checkout line and drops one whose line is gone',
        () {
      final header = posCheckoutHeader(
        [line('a'), line('b')],
        const [
          AppliedTransactionPromo(
            promotionId: 'prm_t',
            name: 'T',
            formula: '5',
            sequence: 1,
            discountAmount: 100,
          ),
        ],
        const [
          CartDiscountOverride(
            kind: POSDiscountOverrideKind.promotion,
            lineId: 'b',
            promotionId: 'prm_1',
            before: '10',
          ),
          CartDiscountOverride(
            kind: POSDiscountOverrideKind.promotion,
            promotionId: 'prm_2',
            before: '#5000',
          ),
          CartDiscountOverride(
            kind: POSDiscountOverrideKind.initialDiscount,
            lineId: 'gone',
            before: '5',
          ),
          CartDiscountOverride(
            kind: POSDiscountOverrideKind.initialDiscount,
            lineId: 'a',
            before: '5',
            after: '2',
          ),
        ],
      );
      expect(header.promotions, const [
        POSAppliedPromotionInput(promotionId: 'prm_t', formula: '5'),
      ]);
      expect(header.discountOverrides, const [
        POSDiscountOverride(
          kind: POSDiscountOverrideKind.promotion,
          lineNo: 2,
          promotionId: 'prm_1',
          before: '10',
        ),
        POSDiscountOverride(
          kind: POSDiscountOverrideKind.promotion,
          promotionId: 'prm_2',
          before: '#5000',
        ),
        POSDiscountOverride(
          kind: POSDiscountOverrideKind.initialDiscount,
          lineNo: 1,
          before: '5',
          after: '2',
        ),
      ]);
    });

    test(
        'a sale without the line of an override (a part of a split bill) does '
        'not send it; one on the whole sale goes with every part', () {
      const overrides = [
        CartDiscountOverride(
          kind: POSDiscountOverrideKind.promotion,
          lineId: 'b',
          promotionId: 'prm_b',
          before: '10',
        ),
        CartDiscountOverride(
          kind: POSDiscountOverrideKind.initialDiscount,
          lineId: 'b',
          before: '5',
        ),
        CartDiscountOverride(
          kind: POSDiscountOverrideKind.promotion,
          promotionId: 'prm_t',
          before: '#5000',
        ),
        CartDiscountOverride(
          kind: POSDiscountOverrideKind.promotion,
          lineId: 'a',
          promotionId: 'prm_a',
          before: '20',
        ),
      ];
      expect(
        posCheckoutHeader([line('a')], const [], overrides).discountOverrides,
        const [
          POSDiscountOverride(
            kind: POSDiscountOverrideKind.promotion,
            promotionId: 'prm_t',
            before: '#5000',
          ),
          POSDiscountOverride(
            kind: POSDiscountOverrideKind.promotion,
            lineNo: 1,
            promotionId: 'prm_a',
            before: '20',
          ),
        ],
      );
      expect(
        posCheckoutHeader([line('b')], const [], overrides).discountOverrides,
        const [
          POSDiscountOverride(
            kind: POSDiscountOverrideKind.promotion,
            lineNo: 1,
            promotionId: 'prm_b',
            before: '10',
          ),
          POSDiscountOverride(
            kind: POSDiscountOverrideKind.initialDiscount,
            lineNo: 1,
            before: '5',
          ),
          POSDiscountOverride(
            kind: POSDiscountOverrideKind.promotion,
            promotionId: 'prm_t',
            before: '#5000',
          ),
        ],
      );
    });

    test(
        'a starting discount change without its line is not sent: it is always '
        'about one line', () {
      final header = posCheckoutHeader([
        line('a')
      ], const [], const [
        CartDiscountOverride(
          kind: POSDiscountOverrideKind.initialDiscount,
          before: '5',
          after: '2',
        ),
        CartDiscountOverride(
          kind: POSDiscountOverrideKind.promotion,
          promotionId: 'prm_t',
          before: '#5000',
        ),
      ]);
      expect(header.discountOverrides, const [
        POSDiscountOverride(
          kind: POSDiscountOverrideKind.promotion,
          promotionId: 'prm_t',
          before: '#5000',
        ),
      ]);
    });

    test('keeps only the most recent 50 overrides', () {
      final header = posCheckoutHeader([
        line('a')
      ], const [], [
        for (var i = 0; i < 60; i++)
          CartDiscountOverride(
            kind: POSDiscountOverrideKind.promotion,
            promotionId: 'p$i',
          ),
      ]);
      expect(header.discountOverrides, hasLength(maxDiscountOverrides));
      expect(header.discountOverrides!.first.promotionId, 'p10');
    });
  });

  // KONTRAK-PERBAIKAN-AKHIR TAMBAHAN: Gunakan on a cancelled starting discount.
  group('restoreInitialDiscount', () {
    test('the line is priced again and its log entries go', () {
      final changed = line('a').copyWith(
        initialDiscountOverridden: true,
        initialDiscount: null,
      );
      const entries = [
        CartDiscountOverride(
          kind: POSDiscountOverrideKind.initialDiscount,
          lineId: 'a',
          before: '5',
          after: '3',
        ),
        CartDiscountOverride(
          kind: POSDiscountOverrideKind.initialDiscount,
          lineId: 'a',
          before: '3',
        ),
        CartDiscountOverride(
          kind: POSDiscountOverrideKind.initialDiscount,
          lineId: 'b',
          before: '5',
        ),
        CartDiscountOverride(
          kind: POSDiscountOverrideKind.promotion,
          lineId: 'a',
          promotionId: 'p',
        ),
      ];
      final r = restoreInitialDiscount([changed, line('b')], entries, 'a');
      expect(r.lines.first.initialDiscountOverridden, isNull);
      expect(r.lines.last, line('b'));
      expect(r.overrides, [entries[2], entries[3]]);
    });

    test('an unknown line changes nothing', () {
      final r = restoreInitialDiscount([line('a')], const [], 'x');
      expect(r.lines, [line('a')]);
      expect(r.overrides, isEmpty);
    });
  });

  group('overrideInitialDiscount', () {
    test(
        'changes the starting discount, keeps where it came from and logs the change',
        () {
      final lines = [
        line('a').copyWith(
          initialDiscount: initial(
            '5',
            POSInitialDiscountSource.adjustment,
            'Grosir',
          ),
        ),
      ];
      final r = overrideInitialDiscount(lines, 'a', '2');
      expect(
        r.lines.single.initialDiscount,
        initial('2', POSInitialDiscountSource.adjustment, 'Grosir'),
      );
      expect(r.lines.single.initialDiscountOverridden, isTrue);
      expect(
        r.override,
        const CartDiscountOverride(
          kind: POSDiscountOverrideKind.initialDiscount,
          lineId: 'a',
          before: '5',
          after: '2',
        ),
      );
    });

    test('removes it', () {
      final lines = [
        line('a').copyWith(
          initialDiscount: initial('5', POSInitialDiscountSource.product),
        ),
      ];
      final r = overrideInitialDiscount(lines, 'a', null);
      expect(r.lines.single.initialDiscount, isNull);
      expect(r.lines.single.initialDiscountOverridden, isTrue);
      expect(r.override?.after, isNull);
    });

    test('does nothing for a line that is not there', () {
      final r = overrideInitialDiscount([line('a')], 'zzz', '2');
      expect(r.override, isNull);
      expect(r.lines.single, line('a'));
    });
  });

  group('promotionOverride', () {
    test('logs a promotion taken off a line or off the sale', () {
      expect(
        promotionOverride('p', '10', lineId: 'a'),
        const CartDiscountOverride(
          kind: POSDiscountOverrideKind.promotion,
          lineId: 'a',
          promotionId: 'p',
          before: '10',
        ),
      );
      expect(promotionOverride('t', '#5000').lineId, isNull);
    });
  });

  // KONTRAK-PERBAIKAN-AKHIR "Promo yang dilepas bisa dipakai lagi".
  group('restorePromotionHeader', () {
    const header = CartPromotionHeader(
      manualPromotionIds: ['m'],
      excludedPromotionIds: ['p', 'q'],
      discountOverrides: [
        CartDiscountOverride(
          kind: POSDiscountOverrideKind.promotion,
          lineId: 'a',
          promotionId: 'p',
          before: '10',
        ),
        CartDiscountOverride(
          kind: POSDiscountOverrideKind.promotion,
          promotionId: 'p',
          before: '10',
        ),
        CartDiscountOverride(
          kind: POSDiscountOverrideKind.promotion,
          lineId: 'b',
          promotionId: 'q',
          before: '5',
        ),
        CartDiscountOverride(
          kind: POSDiscountOverrideKind.initialDiscount,
          lineId: 'a',
          before: '3',
        ),
      ],
    );

    test('takes the id off and every promotion entry of it from the log', () {
      final next = restorePromotionHeader(header, 'p', [rule(id: 'p')]);
      expect(next.excludedPromotionIds, ['q']);
      expect(next.manualPromotionIds, ['m']);
      expect(next.discountOverrides, [
        header.discountOverrides[2],
        header.discountOverrides[3],
      ]);
    });

    test('a hand-picked one is picked again, once', () {
      final manual = [rule(id: 'q', isManual: true)];
      expect(
        restorePromotionHeader(header, 'q', manual).manualPromotionIds,
        ['m', 'q'],
      );
      expect(
        restorePromotionHeader(
          header.copyWith(manualPromotionIds: ['q']),
          'q',
          manual,
        ).manualPromotionIds,
        ['q'],
      );
    });
  });

  group('releasedPromotions', () {
    final item = rule(id: 'p', name: 'Promo Baris');
    final whole = rule(
      id: 't',
      name: 'Promo Nota',
      resultType: 'TRANSACTION_DISCOUNT',
    );
    final lines = [line('a'), line('b', p: product(id: 'prd_teh'))];
    var asked = 0;
    ReleasedPromotions released(
      CartPromotionHeader header, [
      List<POSPromotionRule>? rules,
    ]) =>
        releasedPromotions(rules ?? [item, whole], header, (h) {
          asked++;
          return applyCartPromotions(
            lines,
            rules ?? [item, whole],
            ctx(
              manualPromotionIds: h.manualPromotionIds,
              excludedPromotionIds: h.excludedPromotionIds,
            ),
          );
        });
    setUp(() => asked = 0);

    test('nothing taken off is nothing listed, and nothing evaluated', () {
      final r = released(const CartPromotionHeader());
      expect(r.transaction, isEmpty);
      expect(r.lines, isEmpty);
      expect(asked, 0);
    });

    test('a transaction one by its result type, a line one where it lands', () {
      final r = released(
        const CartPromotionHeader(excludedPromotionIds: ['t', 'p']),
      );
      expect(r.transaction.map((p) => p.name), ['Promo Nota']);
      expect(r.lines.keys, ['a']);
      expect(r.lines['a']!.single.name, 'Promo Baris');
      expect(asked, 1);
    });

    test('a transaction one that would not land now is still listed', () {
      final r = released(
        const CartPromotionHeader(excludedPromotionIds: ['t']),
        [rule(id: 't', minQty: 5, resultType: 'TRANSACTION_DISCOUNT')],
      );
      expect(r.transaction.single.id, 't');
      expect(asked, 0);
    });

    test('the line it was taken off keeps it, though it no longer lands', () {
      final r = released(
        const CartPromotionHeader(
          excludedPromotionIds: ['p'],
          discountOverrides: [
            CartDiscountOverride(
              kind: POSDiscountOverrideKind.promotion,
              lineId: 'b',
              promotionId: 'p',
            ),
          ],
        ),
        [rule(id: 'p', minQty: 5)],
      );
      expect(r.lines.keys, ['b']);
    });

    test('a promotion no longer synced is not offered', () {
      final r = released(
        const CartPromotionHeader(excludedPromotionIds: ['x']),
      );
      expect(r.transaction, isEmpty);
      expect(r.lines, isEmpty);
    });

    test('a hand-picked one is tried picked', () {
      final r = released(
        const CartPromotionHeader(excludedPromotionIds: ['m']),
        [rule(id: 'm', isManual: true)],
      );
      expect(r.lines['a']!.single.id, 'm');
    });
  });

  group('repricedSplit', () {
    test('evaluates the part and the rest on their own lines', () {
      final b2g1 = rule(
        minQty: 2,
        formula: '100',
        maxDiscountedQty: 1,
        isMultiple: true,
        isStackable: false,
      );
      CartPromotionResult evaluate(List<CartLine> ls) =>
          applyCartPromotions(ls, [b2g1], ctx());
      final cart = evaluate([line('a', qty: 6)]).lines;
      final plan = repricedSplit(
        cart,
        {'a': 3},
        const BillDiscount(),
        noTax,
        evaluate,
      );
      // 3 units hold one free unit on each side.
      expect(plan.partLines.single.qty, 3);
      expect(plan.partLines.single.promotions?.first.discountAmount, 15000);
      expect(
          plan.remainingLines.single.promotions?.first.discountAmount, 15000);
      expect(plan.partTotal, 30000);
      expect(plan.isEmpty, isFalse);
      expect(plan.isAll, isFalse);
    });

    test('a percent bill discount stays the same percent on both sides', () {
      CartPromotionResult evaluate(List<CartLine> ls) =>
          applyCartPromotions(ls, const [], ctx());
      final plan = repricedSplit(
        [line('a', qty: 2)],
        {'a': 1},
        const BillDiscount(percent: 10),
        noTax,
        evaluate,
      );
      expect(plan.partDiscount, const BillDiscount(percent: 10));
      expect(plan.remainingDiscount, const BillDiscount(percent: 10));
      expect(plan.partDiscountAmount, 1500);
      expect(plan.partTotal, 13500);
    });

    test(
        'a part whose lines are all held by an exclusive promotion comes to no '
        'bill discount, and the rest keeps the one entered', () {
      final exclusive = rule(minQty: 1, allowOtherDiscounts: false);
      CartPromotionResult evaluate(List<CartLine> ls) =>
          applyCartPromotions(ls, [exclusive], ctx());
      for (final entered in const [
        BillDiscount(percent: 10),
        BillDiscount(amount: 2000),
      ]) {
        final plan = repricedSplit(
          [line('a', qty: 3)],
          {'a': 1},
          entered,
          noTax,
          evaluate,
        );
        expect(plan.partDiscountAmount, 0, reason: '$entered');
        expect(plan.remainingDiscount, entered, reason: '$entered');
      }
    });

    // Each part is a cart of its own with the bill discount the cashier entered, also when the
    // promotion holds every line of the whole cart.
    group('Kopi x4, exclusive from 3 (10% off), one Kopi paid now', () {
      final exclusive = rule(minQty: 3, allowOtherDiscounts: false);
      CartPromotionResult evaluate(List<CartLine> ls) =>
          applyCartPromotions(ls, [exclusive], ctx());
      PromotionSplitPlan plan(BillDiscount entered) => repricedSplit(
            [line('a', qty: 4)],
            {'a': 1},
            entered,
            noTax,
            evaluate,
          );

      test('a percent: the part gets 10% of its Kopi, the rest keeps 10%', () {
        final p = plan(const BillDiscount(percent: 10));
        expect(p.partBase, 15000);
        expect(p.partDiscount, const BillDiscount(percent: 10));
        expect(p.partDiscountAmount, 1500);
        expect(p.partTotal, 13500);
        expect(p.remainingDiscount, const BillDiscount(percent: 10));
        // Kopi x3 is still held: on the till the 10% comes to nothing.
        final rest = evaluate(p.remainingLines);
        expect(
          summarizeCart(rest.lines, const [], p.remainingDiscount, noTax).bill,
          (amount: 0, percent: 0),
        );
      });

      test('an amount: shared by value from what was entered', () {
        // Whole cart 4 x 15.000 less the 10% promotion = 54.000; the part 15.000.
        // round(2.000 x 15.000 / 54.000) = 556, and the rest keeps 2.000 - 556.
        final p = plan(const BillDiscount(amount: 2000));
        expect(p.partBase, 15000);
        expect(p.partDiscount, const BillDiscount(amount: 556));
        expect(p.partDiscountAmount, 556);
        expect(p.partTotal, 14444);
        expect(p.remainingDiscount, const BillDiscount(amount: 1444));
      });

      test('an amount above the whole cart is shared as entered', () {
        // round(100.000 x 15.000 / 54.000) = 27.778, capped at the part's 15.000; the rest keeps
        // 100.000 - 15.000.
        final p = plan(const BillDiscount(amount: 100000));
        expect(p.partDiscountAmount, 15000);
        expect(p.partTotal, 0);
        expect(p.remainingDiscount, const BillDiscount(amount: 85000));
      });
    });

    group('Kopi and Teh, the promotion on Kopi only', () {
      final exclusive = rule(
        minQty: 3,
        allowOtherDiscounts: false,
        condition: targets('SELECTED', ['prd_kopi']),
        result: targets('SELECTED', ['prd_kopi']),
      );
      CartPromotionResult evaluate(List<CartLine> ls) =>
          applyCartPromotions(ls, [exclusive], ctx());
      final teh = product(id: 'prd_teh');

      test('Kopi x6 + Teh x1 with Rp 2.000, Kopi x3 + Teh x1 paid now', () {
        // Whole cart 6 x 15.000 less 10% + 15.000 = 96.000; the part 40.500 + 15.000 = 55.500.
        // round(2.000 x 55.500 / 96.000) = 1.156.
        final p = repricedSplit(
          [line('k', qty: 6), line('t', p: teh)],
          {'k': 3, 't': 1},
          const BillDiscount(amount: 2000),
          noTax,
          evaluate,
        );
        expect(p.partBase, 55500);
        expect(p.partDiscountAmount, 1156);
        expect(p.partTotal, 54344);
        expect(p.remainingDiscount, const BillDiscount(amount: 844));
      });

      test(
          'without a promotion, Rp 50.000 on Kopi x2 + Teh x1 (45.000) is '
          'shared as entered, Teh paid now', () {
        // round(50.000 x 15.000 / 45.000) = 16.667, capped at the part's 15.000; the rest keeps
        // 50.000 - 15.000.
        final p = repricedSplit(
          [line('k', qty: 2), line('t', p: teh)],
          {'t': 1},
          const BillDiscount(amount: 50000),
          noTax,
          evaluate,
        );
        expect(p.partDiscountAmount, 15000);
        expect(p.partTotal, 0);
        expect(p.remainingDiscount, const BillDiscount(amount: 35000));
      });
    });

    test(
        'a part worth more than the whole cart (a transaction promotion on the '
        'cart only) gets no more than the amount entered', () {
      // A 90.000 + B 20.000 = 110.000, less the Rp 30.000 promotion from 100.000 = 80.000.
      // A alone is 90.000, under the promotion: round(10.000 x 90.000 / 80.000) = 11.250 is
      // more than the 10.000 entered, so the part takes exactly 10.000 and nothing is left.
      final spend = rule(
        id: 'prm_spend',
        conditionType: 'TRANSACTION_AMOUNT',
        minAmount: 100000,
        resultType: 'TRANSACTION_DISCOUNT',
        formula: '#30000',
        condition: targets('ALL'),
        result: targets('ALL'),
      );
      CartPromotionResult evaluate(List<CartLine> ls) =>
          applyCartPromotions(ls, [spend], ctx());
      final a = line('a', p: product(id: 'prd_a').copyWith(sellPrice: 90000));
      final b = line('b', p: product(id: 'prd_b').copyWith(sellPrice: 20000));
      final p = repricedSplit(
        [a, b],
        {'a': 1},
        const BillDiscount(amount: 10000),
        noTax,
        evaluate,
      );
      expect(p.partBase, 90000);
      expect(p.partTransactionPromotions, isEmpty);
      expect(p.partDiscount, const BillDiscount(amount: 10000));
      expect(p.partDiscountAmount, 10000);
      expect(p.partTotal, 80000);
      expect(p.remainingDiscount, const BillDiscount());
    });

    test(
        'a cart that comes to nothing gives the part no discount, and the rest '
        'keeps all of the amount entered', () {
      // Kopi given away (price 0) x2 with Rp 5.000, one paid now: the whole cart is 0.
      CartPromotionResult evaluate(List<CartLine> ls) =>
          applyCartPromotions(ls, const [], ctx());
      final free = product().copyWith(sellPrice: 0);
      final p = repricedSplit(
        [line('a', qty: 2, p: free)],
        {'a': 1},
        const BillDiscount(amount: 5000),
        noTax,
        evaluate,
      );
      expect(p.partBase, 0);
      expect(p.partDiscount, const BillDiscount());
      expect(p.partDiscountAmount, 0);
      expect(p.partTotal, 0);
      expect(p.remainingDiscount, const BillDiscount(amount: 5000));
    });

    group('Kopi x6, exclusive from 3 (10% off), three Kopi paid now', () {
      final exclusive = rule(minQty: 3, allowOtherDiscounts: false);
      CartPromotionResult evaluate(List<CartLine> ls) =>
          applyCartPromotions(ls, [exclusive], ctx());
      PromotionSplitPlan plan(BillDiscount entered) => repricedSplit(
            [line('a', qty: 6)],
            {'a': 3},
            entered,
            noTax,
            evaluate,
          );

      test(
          'both sides held: a percent comes to nothing on the part, the rest '
          'keeps it', () {
        final p = plan(const BillDiscount(percent: 10));
        expect(p.partDiscountAmount, 0);
        expect(p.partTotal, 40500);
        expect(p.remainingDiscount, const BillDiscount(percent: 10));
      });

      test(
          'both sides held: an amount comes to nothing on the part, the rest '
          'keeps all of it', () {
        final p = plan(const BillDiscount(amount: 2000));
        expect(p.partDiscountAmount, 0);
        expect(p.partTotal, 40500);
        expect(p.remainingDiscount, const BillDiscount(amount: 2000));
      });
    });

    test(
        'what stays on the till keeps what the cashier entered on a line an '
        'exclusive promotion holds', () {
      final exclusive = rule(minQty: 3, allowOtherDiscounts: false);
      CartPromotionResult evaluate(List<CartLine> ls) =>
          applyCartPromotions(ls, [exclusive], ctx());
      final entered = line('a', qty: 4).copyWith(
        discountPercent: 5,
        initialDiscountOverridden: true,
      );
      final plan = repricedSplit(
        [entered],
        {'a': 1},
        const BillDiscount(),
        noTax,
        evaluate,
      );
      // The three left still hold the exclusive promotion, so the evaluation strips the
      // cashier's parts; the till keeps them for when the promotion goes.
      final rest = plan.remainingLines.single;
      expect(rest.qty, 3);
      expect(rest.discountPercent, 5);
      expect(rest.initialDiscountOverridden, isTrue);
      expect(rest.initialDiscount, isNull);
    });
  });

  group('cartInputLines', () {
    final exclusive = rule(minQty: 1, allowOtherDiscounts: false);

    test(
        'puts back the cashier step and a changed starting discount an '
        'exclusive promotion stripped', () {
      final entered = [
        line('a').copyWith(
          discountAmount: 2000,
          initialDiscountOverridden: true,
          initialDiscount: initial('3', POSInitialDiscountSource.product),
        ),
      ];
      final evaluated = applyCartPromotions(entered, [exclusive], ctx()).lines;
      expect(evaluated.single.excludesHeaderDiscount, isTrue);
      expect(evaluated.single.initialDiscountOverridden, isNull);

      final kept = cartInputLines(evaluated, entered).single;
      expect(kept.discountAmount, 2000);
      expect(kept.discountPercent, isNull);
      expect(kept.initialDiscountOverridden, isTrue);
      expect(kept.initialDiscount?.formula, '3');
      // What the evaluation worked out stays: the promotion and its formula.
      expect(kept.promotions?.single.promotionId, 'prm_1');
      expect(kept.excludesHeaderDiscount, isTrue);
    });

    test('a field the entered line does not have stays off', () {
      final entered = [line('a').copyWith(discountPercent: 5)];
      final evaluated = [
        line('a').copyWith(
          excludesHeaderDiscount: true,
          discountAmount: 900,
          initialDiscount: initial('10', POSInitialDiscountSource.product),
        ),
      ];
      final kept = cartInputLines(evaluated, entered).single;
      expect(kept.discountPercent, 5);
      expect(kept.discountAmount, isNull);
      expect(kept.initialDiscount, isNull);
      expect(kept.initialDiscountOverridden, isNull);
    });

    test('leaves a line no exclusive promotion holds as evaluated', () {
      // Its fields are what the cashier sees and changes; nothing was stripped from it.
      final entered = [line('a').copyWith(discountPercent: 5)];
      final evaluated = [
        line('a').copyWith(
          discountPercent: 7,
          initialDiscount: initial('10', POSInitialDiscountSource.product),
        ),
      ];
      expect(cartInputLines(evaluated, entered), evaluated);
    });

    test('leaves a line it has no entered copy of as evaluated', () {
      final evaluated = [
        line('b').copyWith(discountPercent: 7, excludesHeaderDiscount: true),
      ];
      expect(cartInputLines(evaluated, [line('a')]), evaluated);
    });
  });

  group('who may override', () {
    Permissions granted(List<String> codes) =>
        Permissions.of(membership: null, granted: codes);

    test('taking a promotion off needs promotion.override', () {
      expect(canOverridePromotion(granted(['promotion.override'])), isTrue);
      expect(canOverridePromotion(granted(['pos.cashier.access'])), isFalse);
      expect(canOverridePromotion(granted(const [])), isFalse);
    });

    test('changing a starting discount needs sales.initial_discount.override',
        () {
      expect(
        canOverrideInitialDiscount(
            granted(['sales.initial_discount.override'])),
        isTrue,
      );
      expect(
          canOverrideInitialDiscount(granted(['promotion.override'])), isFalse);
    });

    test('a wildcard grant allows both', () {
      expect(canOverridePromotion(granted(['*'])), isTrue);
      expect(canOverrideInitialDiscount(granted(['*'])), isTrue);
    });
  });

  // KONTRAK-POS-FLUTTER §9.1: the server refuses a sale the bill discount brings to zero or
  // below, so the dialog refuses that draft rather than trimming it.
  group('bill discount ceiling', () {
    const promo = AppliedTransactionPromo(
      promotionId: 't',
      name: 'T',
      formula: '#3000',
      sequence: 1,
      discountAmount: 3000,
    );
    CartSummary summary(List<CartLine> lines,
            [List<AppliedTransactionPromo> t = const []]) =>
        summarizeCart(lines, t, const BillDiscount(), noTax);

    test('the ceiling is what is left after the transaction promotions', () {
      expect(billDiscountCeiling(summary([line('a')], [promo])), 12000);
    });

    test('an amount equal to what is left is refused, one rupiah less is not',
        () {
      final s = summary([line('a')], [promo]);
      expect(
          billDiscountTooLarge(const BillDiscount(amount: 12000), s), isTrue);
      expect(
          billDiscountTooLarge(const BillDiscount(amount: 11999), s), isFalse);
    });

    test('a percent of 100 or more is refused, 99 is not', () {
      final s = summary([line('a')]);
      expect(billDiscountTooLarge(const BillDiscount(percent: 100), s), isTrue);
      expect(billDiscountTooLarge(const BillDiscount(percent: 150), s), isTrue);
      expect(billDiscountTooLarge(const BillDiscount(percent: 99), s), isFalse);
    });

    test('a percent that would leave nothing after the promotions is refused',
        () {
      // 15000 basis, 14000 off by promotion: 10% of the basis (1500) leaves nothing.
      final s = summary([line('a')], [promo.copyWith(discountAmount: 14000)]);
      expect(billDiscountTooLarge(const BillDiscount(percent: 10), s), isTrue);
    });

    test('nothing is refused while the draft is empty', () {
      final s = summary([line('a')]);
      expect(billDiscountTooLarge(const BillDiscount(), s), isFalse);
      expect(billDiscountTooLarge(const BillDiscount(amount: 0), s), isFalse);
    });

    test(
        'with every line held by an exclusive promotion the basis is zero and any discount is refused',
        () {
      final s = summary([line('a').copyWith(excludesHeaderDiscount: true)]);
      expect(s.billBasis, 0);
      expect(billDiscountTooLarge(const BillDiscount(percent: 1), s), isTrue);
      expect(billDiscountTooLarge(const BillDiscount(amount: 1), s), isTrue);
    });
  });
}
