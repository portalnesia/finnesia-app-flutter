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
import 'package:pn_pos/src/pos_bundle_serial.dart';
import 'package:pn_pos/src/pos_cart.dart';
import 'package:pn_pos/src/pos_checkout.dart';
import 'package:pn_pos/src/permissions.dart';
import 'package:pn_pos/src/pos_promotion.dart';
import 'package:pn_pos/src/pos_promotion_offer.dart';
import 'package:pn_pos/src/pos_serial.dart';
import 'package:pn_pos/src/price_resolver.dart';
import 'package:pn_types/src/pos.dart';
import 'package:pn_types/src/pos_promotion.dart';
import 'package:pn_types/src/pos_serial.dart';
import 'package:pn_types/src/product.dart';
import 'package:test/test.dart';

import 'bill_discount_fixture.dart';
import 'discount_fixture.dart' show discountTolerance;
import 'promo_offer_fixture.dart';

const noTax = POSPreferences(requireShift: false);

Product product({
  String id = 'prd_kopi',
  String name = 'Kopi',
  num sellPrice = 15000,
  bool wholesaleEnabled = false,
  String? defaultDiscountFormula,
  String? taxId,
  ProductTax? tax,
}) =>
    Product(
      id: id,
      name: name,
      sellPrice: sellPrice,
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
  String salesChannelId = '',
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
      salesChannelId: salesChannelId,
    );

POSPriceAdjustmentSyncResponse sync({
  bool enabled = true,
  List<POSPriceCandidate> priceRows = const [],
  List<POSPriceCandidate> discountRows = const [],
  List<POSSalesCategoryItem> salesCategories = const [
    POSSalesCategoryItem(id: 'sc_umum', name: 'Umum'),
    POSSalesCategoryItem(id: 'sc_grosir', name: 'Grosir'),
  ],
  List<POSSalesChannelItem> salesChannels = const [],
  String defaultSalesChannelId = '',
}) =>
    POSPriceAdjustmentSyncResponse(
      enabled: enabled,
      syncedAt: '2026-12-08T00:00:00Z',
      branchId: 'br_1',
      generalCategoryId: 'sc_umum',
      salesCategories: salesCategories,
      priceRows: priceRows,
      discountRows: discountRows,
      salesChannels: salesChannels,
      defaultSalesChannelId: defaultSalesChannelId,
    );

POSPriceCandidate row({
  String categoryId = 'sc_grosir',
  String adjustmentId = 'adj_1',
  String effectiveDate = '2026-12-01',
  String productId = 'prd_kopi',
  num? minQty,
  num? price,
  String? discountFormula,
  String? salesChannelId,
  String? unitId,
}) =>
    POSPriceCandidate(
      categoryId: categoryId,
      adjustmentId: adjustmentId,
      number: 'PHD/1',
      effectiveDate: effectiveDate,
      createdAt: '2026-12-01T00:00:00Z',
      productId: productId,
      minQty: minQty,
      price: price,
      discountFormula: discountFormula,
      salesChannelId: salesChannelId,
      unitId: unitId,
    );

// Bungkus 3,000; a dus holds 40 at 110,000, a renteng 10 without a price of its own.
final bungkus = product(sellPrice: 3000, wholesaleEnabled: true).copyWith(
  unitId: 'unt_bungkus',
  units: const [
    ProductOtherUnit(unitId: 'unt_renteng', quantity: 10, sort: 1),
    ProductOtherUnit(
      unitId: 'unt_dus',
      quantity: 40,
      sellPrice: 110000,
      sort: 2,
    ),
  ],
);

CartLine inUnit(String? unitId, num qty, {num? unitFactor}) =>
    line('a', qty: qty, p: bungkus)
        .copyWith(unitId: unitId, unitFactor: unitFactor);

// A row that counts the reads of its product id, the source's `Object.defineProperty` getter:
// grouping reads it once per row, while a filter per line or per card reads every row again for
// each of them. Only the fields the cart reads are forwarded.
final class _CountedRow implements POSPriceCandidate {
  _CountedRow(this._row, this._onRead);

  final POSPriceCandidate _row;
  final void Function() _onRead;

  @override
  String get productId {
    _onRead();
    return _row.productId;
  }

  @override
  String get categoryId => _row.categoryId;
  @override
  String get adjustmentId => _row.adjustmentId;
  @override
  String get number => _row.number;
  @override
  String get effectiveDate => _row.effectiveDate;
  @override
  String get createdAt => _row.createdAt;
  @override
  num? get minQty => _row.minQty;
  @override
  num? get price => _row.price;
  @override
  num? get minPrice => _row.minPrice;
  @override
  String? get discountFormula => _row.discountFormula;
  @override
  String? get salesChannelId => _row.salesChannelId;
  @override
  String? get unitId => _row.unitId;

  @override
  Object? noSuchMethod(Invocation invocation) => super.noSuchMethod(invocation);
}

({CartPricing pricing, int Function() reads}) countedPricing(int rowCount) {
  var reads = 0;
  final base = cartPricingFromSync(sync())!;
  final rows = <POSPriceCandidate>[
    for (var i = 0; i < rowCount; i++)
      _CountedRow(
        row(categoryId: 'sc_umum', adjustmentId: 'adj_$i', price: 14000),
        () => reads++,
      ),
  ];
  return (
    pricing: CartPricing(
      generalCategoryId: base.generalCategoryId,
      categoryNames: base.categoryNames,
      priceRows: rows,
      discountRows: rows,
    ),
    reads: () => reads,
  );
}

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

    test(
        'keeps the sales channels and the outlet default a server that knows channels sends',
        () {
      final pricing = cartPricingFromSync(
        sync(
          salesChannels: const [
            POSSalesChannelItem(id: 'ch_gofood', name: 'GoFood'),
            POSSalesChannelItem(
              id: 'ch_langsung',
              name: 'Langsung',
              isSystem: true,
            ),
          ],
          defaultSalesChannelId: 'ch_langsung',
        ),
      );
      expect(pricing?.salesChannels, const [
        POSSalesChannelItem(id: 'ch_gofood', name: 'GoFood'),
        POSSalesChannelItem(
            id: 'ch_langsung', name: 'Langsung', isSystem: true),
      ]);
      expect(pricing?.channelNames['ch_gofood'], 'GoFood');
      expect(pricing?.defaultSalesChannelId, 'ch_langsung');
    });

    test(
        'reads an answer without channels (an older server or cache) as no channel at all',
        () {
      final pricing = cartPricingFromSync(sync());
      expect(pricing?.salesChannels, isEmpty);
      expect(pricing?.channelNames, isEmpty);
      expect(pricing?.defaultSalesChannelId, '');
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

    group('sales channel', () {
      CartPricing channelSync() => cartPricingFromSync(
            sync(
              salesChannels: const [
                POSSalesChannelItem(
                  id: 'ch_langsung',
                  name: 'Langsung',
                  isSystem: true,
                ),
                POSSalesChannelItem(id: 'ch_gofood', name: 'GoFood'),
              ],
              defaultSalesChannelId: 'ch_langsung',
              priceRows: [
                row(categoryId: 'sc_umum', price: 14000),
                row(
                  categoryId: 'sc_umum',
                  adjustmentId: 'adj_go',
                  price: 18000,
                  salesChannelId: 'ch_gofood',
                ),
              ],
              discountRows: [
                row(adjustmentId: 'adj_d1', discountFormula: '5'),
                row(
                  categoryId: 'sc_umum',
                  adjustmentId: 'adj_d2',
                  discountFormula: '10',
                  salesChannelId: 'ch_gofood',
                ),
              ],
            ),
          )!;

      test('prices with the rows of the cart channel', () {
        final out = priceCart(
          [line('a')],
          date: '2026-12-08',
          pricing: channelSync(),
          salesChannelId: 'ch_gofood',
        );
        expect(out.single.unitPrice, 18000);
      });

      test(
          'never uses another channel row, and no channel takes only every-channel rows',
          () {
        final pricing = channelSync();
        expect(
          priceCart(
            [line('a')],
            date: '2026-12-08',
            pricing: pricing,
            salesChannelId: 'ch_langsung',
          ).single.unitPrice,
          14000,
        );
        expect(
          priceCart([line('a')], date: '2026-12-08', pricing: pricing)
              .single
              .unitPrice,
          14000,
        );
      });

      test(
          'labels the starting discount by the row that gave it, with its channel',
          () {
        final pricing = channelSync();
        final onGoFood = priceCart(
          [line('a')],
          date: '2026-12-08',
          pricing: pricing,
          customer: grosir,
          salesChannelId: 'ch_gofood',
        );
        // Umum for the channel beats Grosir for every channel: the label names the row used,
        // not the customer.
        expect(
          onGoFood.single.initialDiscount,
          initial('10', POSInitialDiscountSource.adjustment, 'Umum · GoFood'),
        );
        final direct = priceCart(
          [line('a')],
          date: '2026-12-08',
          pricing: pricing,
          customer: grosir,
          salesChannelId: 'ch_langsung',
        );
        expect(
          direct.single.initialDiscount,
          initial('5', POSInitialDiscountSource.adjustment, 'Grosir'),
        );
      });
    });
  });

  group('priceCart: a line in another unit', () {
    CartLine priced(
      CartLine l, {
      List<POSPriceCandidate> rows = const [],
      List<POSPriceCandidate> discounts = const [],
    }) =>
        priceCart(
          [l],
          date: '2026-12-08',
          pricing: cartPricingFromSync(
            sync(priceRows: rows, discountRows: discounts),
          ),
        ).single;
    POSPriceCandidate umum(
      String id, {
      num? price,
      num? minQty,
      String? unitId,
      String? formula,
    }) =>
        row(
          categoryId: 'sc_umum',
          adjustmentId: id,
          price: price,
          minQty: minQty,
          unitId: unitId,
          discountFormula: formula,
        );
    final own = umum('own', price: 2700);
    final own39 = umum('own39', price: 2600, minQty: 39);
    final dus = umum('dus', price: 105000, unitId: 'unt_dus');
    final dus4 = umum('dus4', price: 100000, minQty: 4, unitId: 'unt_dus');

    for (final (name, l, rows, want)
        in <(String, CartLine, List<POSPriceCandidate>, num)>[
      ('a dus costs its selling price', inUnit('unt_dus', 1), [own], 110000),
      ('a renteng costs 10 bungkus', inUnit('unt_renteng', 1), [own], 27000),
      (
        '4 renteng pass the threshold of 39 bungkus',
        inUnit('unt_renteng', 4),
        [own39],
        26000,
      ),
      ('3 renteng do not', inUnit('unt_renteng', 3), [own39], 30000),
      (
        'the dus adjustment prices the dus',
        inUnit('unt_dus', 1),
        [own, dus],
        105000,
      ),
      (
        'the dus threshold counts dus',
        inUnit('unt_dus', 5),
        [dus4],
        100000,
      ),
      (
        'the dus adjustment never prices a bungkus',
        inUnit(null, 50),
        [dus, dus4],
        3000,
      ),
      (
        'the own unit named is the own unit',
        inUnit('unt_bungkus', 1),
        [own, dus],
        2700,
      ),
      (
        'a kept content of 48 is 48 bungkus',
        inUnit('unt_dus', 1, unitFactor: 48),
        [dus],
        144000,
      ),
      (
        'a kept content of 40 is the dus of now',
        inUnit('unt_dus', 1, unitFactor: 40),
        [dus],
        105000,
      ),
      (
        'a unit the product does not have counts as 1',
        inUnit('unt_kg', 1),
        [dus],
        3000,
      ),
    ]) {
      test(name, () => expect(priced(l, rows: rows).unitPrice, want));
    }

    test('takes the starting discount of the unit first, else the own unit one',
        () {
      final own2 = umum('d2', formula: '2');
      final dus5 = umum('d5', formula: '5', unitId: 'unt_dus');
      String? formulaOf(CartLine l, List<POSPriceCandidate> rows) =>
          priced(l, discounts: rows).initialDiscount?.formula;
      expect(formulaOf(inUnit('unt_dus', 1), [own2, dus5]), '5');
      expect(formulaOf(inUnit('unt_dus', 1), [own2]), '2');
      expect(formulaOf(inUnit(null, 1), [own2, dus5]), '2');
    });
  });

  group('applyCartPromotions: a line in another unit', () {
    final min40 = rule(minQty: 40);
    List<num>? landed(CartLine l) =>
        applyCartPromotions([l], [min40], ctx()).lines.single.promotions == null
            ? null
            : [
                for (final p in applyCartPromotions([l], [min40], ctx())
                    .lines
                    .single
                    .promotions!)
                  p.discountAmount,
              ];

    test('reaches a minimum of 40 bungkus with one dus, not with 3 renteng',
        () {
      expect(landed(inUnit('unt_dus', 1)), [11000]);
      expect(landed(inUnit('unt_renteng', 3)), isNull);
      expect(landed(inUnit('unt_renteng', 4)), [12000]);
      expect(landed(inUnit('unt_dus', 1, unitFactor: 30)), isNull);
    });

    test('counts the content on top of the ratio of the own unit', () {
      final dozen = inUnit('unt_dus', 1).copyWith(
        product: bungkus.copyWith(
          unit: const ProductUnit(id: 'unt_bungkus', conversionRatio: 12),
        ),
      );
      List<AppliedLinePromo>? promotionsAt(num minQty) =>
          applyCartPromotions([dozen], [rule(minQty: minQty)], ctx())
              .lines
              .single
              .promotions;
      expect(promotionsAt(480), isNotNull);
      expect(promotionsAt(481), isNull);
    });

    test(
        'takes @500 off every bungkus of the dus, in the cart total and in an amount condition',
        () {
      final dus = inUnit('unt_dus', 1).copyWith(
        initialDiscount: initial('@500', POSInitialDiscountSource.product),
      );
      CartPromotionResult spend(num min) => applyCartPromotions(
            [dus],
            [
              rule(
                conditionType: 'TRANSACTION_AMOUNT',
                minAmount: min,
                resultType: 'TRANSACTION_DISCOUNT',
              ),
            ],
            ctx(),
          );
      final out = spend(90000);
      expect(totalsOfLines(out.lines, preferences: noTax).grandTotal, 90000);
      expect(out.transactionPromotions, hasLength(1));
      expect(spend(90001).transactionPromotions, isEmpty);
    });

    test('says how many bungkus a promotion still needs', () {
      final offers = promotionOffers(
        applyCartPromotions([inUnit('unt_renteng', 3)], [min40], ctx()),
        [min40],
        ctx(),
      );
      expect(
        offers.lines['a']?.first.reason,
        const PromotionOfferReason.minQty(
          need: 40,
          have: 30,
          productIds: ['prd_kopi'],
        ),
      );
    });
  });

  group('productUnitPrices', () {
    const putu = PricingCustomer(
      priceCategoryId: 'sc_member',
      discountCategoryId: 'sc_member',
      defaultDiscountFormula: '10',
    );
    CartPricing channelPricing() => cartPricingFromSync(
          sync(
            salesCategories: const [
              POSSalesCategoryItem(id: 'sc_umum', name: 'Umum'),
              POSSalesCategoryItem(id: 'sc_member', name: 'Member'),
            ],
            salesChannels: const [
              POSSalesChannelItem(
                id: 'ch_langsung',
                name: 'Langsung',
                isSystem: true,
              ),
              POSSalesChannelItem(id: 'ch_online', name: 'Online'),
            ],
            defaultSalesChannelId: 'ch_langsung',
            priceRows: [
              row(categoryId: 'sc_umum', price: 26000),
              row(
                categoryId: 'sc_member',
                adjustmentId: 'adj_on',
                price: 28000,
                salesChannelId: 'ch_online',
              ),
              row(
                categoryId: 'sc_member',
                adjustmentId: 'adj_w',
                price: 20000,
                minQty: 10,
                salesChannelId: 'ch_online',
              ),
              row(
                categoryId: 'sc_umum',
                adjustmentId: 'adj_late',
                productId: 'prd_teh',
                price: 9000,
                effectiveDate: '2026-12-09',
              ),
            ],
            discountRows: [
              row(
                categoryId: 'sc_member',
                adjustmentId: 'adj_d',
                discountFormula: '50',
              ),
            ],
          ),
        )!;
    final kopi = product(sellPrice: 25000, wholesaleEnabled: true);
    final teh = product(id: 'prd_teh', name: 'Teh', sellPrice: 8000);

    test(
        'is empty while customer pricing is off, so the grid keeps the selling price',
        () {
      expect(
        productUnitPrices(
          [kopi],
          const PriceCartContext(date: '2026-12-08', customer: putu),
        ),
        isEmpty,
      );
    });

    test(
        'prices one unit for the customer and the channel, without the starting discount or a wholesale tier',
        () {
      final prices = productUnitPrices(
        [kopi, teh],
        PriceCartContext(
          date: '2026-12-08',
          pricing: channelPricing(),
          customer: putu,
          salesChannelId: 'ch_online',
        ),
      );
      // Member on Online, not the 20.000 tier for more than 10 and not less the 50% starting
      // discount.
      expect(prices['prd_kopi'], 28000);
      // Its only row starts tomorrow: the selling price.
      expect(prices['prd_teh'], 8000);
    });

    test('follows the channel and the customer like the cart', () {
      final pricing = channelPricing();
      expect(
        productUnitPrices(
          [kopi],
          PriceCartContext(
            date: '2026-12-08',
            pricing: pricing,
            customer: putu,
            salesChannelId: 'ch_langsung',
          ),
        )['prd_kopi'],
        26000,
      );
      expect(
        productUnitPrices(
          [kopi],
          PriceCartContext(
            date: '2026-12-08',
            pricing: pricing,
            salesChannelId: 'ch_online',
          ),
        )['prd_kopi'],
        26000,
      );
    });

    test('gives the same unit price the cart gives a line of one', () {
      final pricing = channelPricing();
      for (final salesChannelId in ['', 'ch_langsung', 'ch_online']) {
        for (final customer in [null, putu]) {
          final c = PriceCartContext(
            date: '2026-12-08',
            pricing: pricing,
            customer: customer,
            salesChannelId: salesChannelId,
          );
          final prices = productUnitPrices([kopi, teh], c);
          final lines = priceCart(
            [line('a', p: kopi), line('b', p: teh)],
            date: c.date,
            pricing: c.pricing,
            customer: c.customer,
            salesChannelId: c.salesChannelId,
          );
          expect(prices['prd_kopi'], lines[0].unitPrice);
          expect(prices['prd_teh'], lines[1].unitPrice);
        }
      }
    });

    test('groups the rows by product once, whatever the number of cards', () {
      final few = countedPricing(20);
      productUnitPrices(
        [kopi, teh],
        PriceCartContext(
          date: '2026-12-08',
          pricing: few.pricing,
          customer: putu,
        ),
      );
      final many = countedPricing(20);
      final cards = [for (var i = 0; i < 50; i++) product(id: 'prd_$i')];
      productUnitPrices(
        [kopi, teh, ...cards],
        PriceCartContext(
          date: '2026-12-08',
          pricing: many.pricing,
          customer: putu,
        ),
      );
      expect(few.reads(), greaterThan(0));
      expect(many.reads(), few.reads());
    });
  });

  group('priceCart: one pass over the rows', () {
    test('groups the rows by product once, whatever the number of lines', () {
      final few = countedPricing(20);
      priceCart([line('a')], date: '2026-12-08', pricing: few.pricing);
      final many = countedPricing(20);
      final others = [
        for (var i = 0; i < 50; i++) line('l$i', p: product(id: 'prd_$i')),
      ];
      priceCart(
        [line('a'), ...others],
        date: '2026-12-08',
        pricing: many.pricing,
      );
      expect(few.reads(), greaterThan(0));
      expect(many.reads(), few.reads());
    });
  });

  group('applyCartPromotions', () {
    test(
        'lands a promotion limited to sales channels only on a cart sold on one of them',
        () {
      final goFoodOnly = rule(
        schedule: openSchedule.copyWith(salesChannelIds: const ['ch_gofood']),
      );
      final onGoFood = applyCartPromotions(
        [line('a', qty: 2)],
        [goFoodOnly],
        ctx(salesChannelId: 'ch_gofood'),
      );
      expect(onGoFood.lines.single.promotions, isNotNull);
      final direct = applyCartPromotions(
        [line('a', qty: 2)],
        [goFoodOnly],
        ctx(salesChannelId: 'ch_langsung'),
      );
      expect(direct.lines.single.promotions, isNull);
    });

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

    test(
        'marks a transaction promotion that allows no other discount, and only that one',
        () {
      POSPromotionRule bill({String name = 'Nota hemat', bool allow = true}) =>
          rule(
            id: 'prm_t',
            code: 'PRM-T',
            name: name,
            allowOtherDiscounts: allow,
            conditionType: 'TRANSACTION_AMOUNT',
            minAmount: 10000,
            resultType: 'TRANSACTION_DISCOUNT',
            formula: '#1000',
            condition: targets('ALL'),
            result: targets('ALL'),
          );
      final lines = [line('a', qty: 2).copyWith(discountPercent: 10)];
      final solo = applyCartPromotions(lines, [bill(allow: false)], ctx());
      expect(solo.transactionPromotions, const [
        AppliedTransactionPromo(
          promotionId: 'prm_t',
          name: 'Nota hemat',
          formula: '#1000',
          sequence: 1,
          discountAmount: 1000,
          allowOtherDiscounts: false,
        ),
      ]);
      // Its lines keep what the cashier gave them: only the bill discount is refused.
      expect(solo.lines.single.discountPercent, 10);
      expect(solo.lines.single.excludesHeaderDiscount, isNull);
      // One that combines is exactly as before: the flag is left unset.
      final open = applyCartPromotions(lines, [bill()], ctx());
      expect(open.transactionPromotions, const [
        AppliedTransactionPromo(
          promotionId: 'prm_t',
          name: 'Nota hemat',
          formula: '#1000',
          sequence: 1,
          discountAmount: 1000,
        ),
      ]);
      expect(open.transactionPromotions.single.allowOtherDiscounts, isNull);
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

    test(
        'leaves the bill figures as before when no line and no transaction promotion is exclusive',
        () {
      final lines = [line('a', qty: 2), line('b')];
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
      expect(s.bill, (amount: 40000, percent: 0));
      expect(s.billAmountCap, isNull);
      expect(s.billCapped, isFalse);
      expect(s.billLockedBy, isNull);
    });

    test(
        'caps a flat bill discount at the lines not held by an exclusive promotion',
        () {
      // 2 x 15.000 held (30.000) + 15.000 free: the flat amount reaches only the 15.000.
      final lines = [
        line('a', qty: 2).copyWith(excludesHeaderDiscount: true),
        line('b'),
      ];
      final under = summarizeCart(
        lines,
        const [],
        const BillDiscount(amount: 5000),
        noTax,
      );
      expect(under.billAmountCap, 15000);
      expect(under.bill, (amount: 5000, percent: 0));
      expect(under.billCapped, isFalse);
      expect(under.grandTotal, 40000);

      final over = summarizeCart(
        lines,
        const [],
        const BillDiscount(amount: 25000),
        noTax,
      );
      expect(over.bill, (amount: 15000, percent: 0));
      expect(over.billCapped, isTrue);
      expect(over.grandTotal, 30000);
    });

    test(
        'takes no bill discount while a transaction promotion that allows no other discount is on the sale',
        () {
      final lines = [line('a', qty: 2), line('b')];
      const promos = [
        AppliedTransactionPromo(
          promotionId: 'p',
          name: 'Nota 10%',
          formula: '10',
          sequence: 1,
          discountAmount: 4500,
          allowOtherDiscounts: false,
        ),
      ];
      for (final bill in const [
        BillDiscount(percent: 10),
        BillDiscount(amount: 3000),
      ]) {
        final s = summarizeCart(lines, promos, bill, noTax);
        expect(s.billLockedBy, 'Nota 10%');
        expect(s.bill, (amount: 0, percent: 0));
        expect(s.billCapped, isFalse);
        expect(s.grandTotal, 40500);
      }
    });
  });

  group('resolveCartBill', () {
    test(
        'works a draft out the way summarizeCart works the entered discount out',
        () {
      final lines = [
        line('a', qty: 2).copyWith(excludesHeaderDiscount: true),
        line('b'),
      ];
      final s = summarizeCart(lines, const [], const BillDiscount(), noTax);
      expect(
        resolveCartBill(s.figures, const BillDiscount(amount: 25000)),
        (bill: (amount: 15000, percent: 0), capped: true),
      );
      expect(
        resolveCartBill(s.figures, const BillDiscount(amount: 1000)),
        (bill: (amount: 1000, percent: 0), capped: false),
      );
      expect(
        resolveCartBill(s.figures, const BillDiscount(percent: 10)),
        (bill: (amount: 1500, percent: 10), capped: false),
      );
      for (final bill in const [
        BillDiscount(),
        BillDiscount(amount: 25000),
        BillDiscount(percent: 10),
      ]) {
        final entered = summarizeCart(lines, const [], bill, noTax);
        expect(
          resolveCartBill(s.figures, bill),
          (bill: entered.bill, capped: entered.billCapped),
        );
      }
    });
  });

  // The shared bill discount cases (`pos-bill-discount-cases.json`), run the way the TypeScript
  // runner runs them: the till's figures (`expected`) and what the till sends (`server.sent`,
  // through the checkout payload itself). The rest of `server` (what the server posts and how it
  // shares the amount over the lines) is the Go checkout's: the till never posts or shares it.
  group('fixture: pos-bill-discount-cases', () {
    final cases = billDiscountCases(readBillDiscountFixture());
    test('has the 15 shared cases', () {
      expect(cases, hasLength(15));
    });
    for (final c in cases) {
      test(c['name']! as String, () {
        // One unit at the line's total, without tax: the line comes to exactly its total.
        final lines = [
          for (final (i, l) in (c['lines']! as List).indexed)
            CartLine(
              id: 'l$i',
              product: product().copyWith(
                sellPrice: (l as Map<String, Object?>)['total']! as num,
              ),
              qty: 1,
              excludesHeaderDiscount: l['exclusive'] == true ? true : null,
            ),
        ];
        final promos = [
          for (final (i, p)
              in ((c['transaction_promotions'] as List?) ?? const []).indexed)
            AppliedTransactionPromo(
              promotionId: 't$i',
              name: (p as Map<String, Object?>)['name']! as String,
              formula: '#${p['discount_amount']}',
              sequence: i + 1,
              discountAmount: p['discount_amount']! as num,
              allowOtherDiscounts:
                  p['allow_other_discounts'] == false ? false : null,
            ),
        ];
        final bill = c['bill']! as Map<String, Object?>;
        final s = summarizeCart(
          lines,
          promos,
          BillDiscount(
            amount: bill['amount'] as num?,
            percent: bill['percent'] as num?,
          ),
          noTax,
        );
        final expected = c['expected']! as Map<String, Object?>;
        // Money compares with a tolerance of 1e-6, as in discount-cases.json.
        expect(
          s.bill.amount,
          closeTo(expected['bill_amount']! as num, discountTolerance),
        );
        expect(
          s.grandTotal,
          closeTo(expected['grand_total']! as num, discountTolerance),
        );
        final cap = expected['bill_amount_cap'] as num?;
        expect(
          s.billAmountCap,
          cap == null ? isNull : closeTo(cap, discountTolerance),
        );
        expect(
          {
            'bill_percent': s.bill.percent,
            'bill_capped': s.billCapped,
            'bill_locked_by': s.billLockedBy,
            'all_lines_exclusive': s.allLinesExclusive,
          },
          {
            'bill_percent': expected['bill_percent'],
            'bill_capped': expected['bill_capped'],
            'bill_locked_by': expected['bill_locked_by'],
            'all_lines_exclusive': expected['all_lines_exclusive'],
          },
        );
        // What this till sends for the sale, read off the checkout payload the payment screen
        // builds from the same summary, unless the case is what a till from before these rules
        // sent.
        final server = c['server']! as Map<String, Object?>;
        if (server['from_older_till'] != true) {
          final json = buildCheckoutPayload(
            shiftId: null,
            outletId: 'out_1',
            customerId: '',
            notes: '',
            tableNumber: '',
            queueNumber: '',
            discountAmount: s.bill.amount,
            discountPercent: s.bill.percent,
            transactionDate: '2026-12-13',
            lines: lines,
            payments: const [],
            preferences: noTax,
            transactionPromotions: promos,
          ).toJson();
          expect(
            {
              if (json['discount_percent'] case final percent?)
                'percent': percent,
              if (json['discount_amount'] case final amount?) 'amount': amount,
            },
            server['sent'],
          );
        }
      });
    }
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
        POSAppliedPromotionInput(
          promotionId: 'prm_t',
          formula: '5',
          amount: 100,
        ),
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

    test('changing the sales channel needs sales.sales_channel.override', () {
      expect(
        canOverrideSalesChannel(granted(['sales.sales_channel.override'])),
        isTrue,
      );
      expect(
        canOverrideSalesChannel(granted(['sales.initial_discount.override'])),
        isFalse,
      );
      expect(canOverrideSalesChannel(granted(const [])), isFalse);
      expect(canOverrideSalesChannel(granted(['*'])), isTrue);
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

    test(
        'with some lines held, an amount above the cap is cut rather than refused; only what is left after the cut decides',
        () {
      // 30.000 held + 15.000 free: the cap is 15.000, the ceiling 45.000.
      final lines = [
        line('a', qty: 2).copyWith(excludesHeaderDiscount: true),
        line('b'),
      ];
      final s = summary(lines);
      expect(s.billAmountCap, 15000);
      expect(
          billDiscountTooLarge(const BillDiscount(amount: 50000), s), isFalse);
      // A promotion leaves 15.000: the cap is that, and reaching it leaves nothing to pay.
      final left = summary(lines, [promo.copyWith(discountAmount: 30000)]);
      expect(left.billAmountCap, 15000);
      expect(billDiscountTooLarge(const BillDiscount(amount: 15000), left),
          isTrue);
      expect(billDiscountTooLarge(const BillDiscount(amount: 14999), left),
          isFalse);
    });

    test(
        'a transaction promotion that allows no other discount takes nothing off a draft, so only the old limits apply',
        () {
      final s = summary(
        [line('a')],
        [promo.copyWith(allowOtherDiscounts: false)],
      );
      expect(s.billLockedBy, 'T');
      expect(billDiscountTooLarge(const BillDiscount(percent: 50), s), isFalse);
      expect(billDiscountTooLarge(const BillDiscount(percent: 100), s), isTrue);
      expect(
          billDiscountTooLarge(const BillDiscount(amount: 11999), s), isFalse);
      expect(
          billDiscountTooLarge(const BillDiscount(amount: 12000), s), isTrue);
    });
  });

  // Oracle: pos-promotion.test.ts "posCheckoutItem sends sales_id ..." @ 7b014eb6.
  group('posCheckoutItem - salespeople', () {
    test('sends sales_id only when the add-on is on and the line has one', () {
      final own = line('a').copyWith(salesId: 'sls_a', salesName: 'Ayu');
      expect(
        posCheckoutItem(own, taxEnabled: false, salesCommission: true).salesId,
        'sls_a',
      );
      expect(
        posCheckoutItem(own, taxEnabled: false, salesCommission: true)
            .toJson()['sales_id'],
        'sls_a',
      );
      final off =
          posCheckoutItem(own, taxEnabled: false, salesCommission: false);
      expect(off.salesId, isNull);
      expect(off.toJson().containsKey('sales_id'), isFalse);
      final buttoned = posCheckoutItem(own, taxEnabled: false);
      expect(buttoned.toJson().containsKey('sales_id'), isFalse);
      expect(
        posCheckoutItem(line('b'), taxEnabled: false, salesCommission: true)
            .toJson()
            .containsKey('sales_id'),
        isFalse,
      );
      // A promoted line sends it too.
      final promoted = line('c').copyWith(
        salesId: 'sls_a',
        promotions: const [
          AppliedLinePromo(
            promotionId: 'pr_1',
            name: 'P',
            formula: '10',
            sequence: 1,
            discountAmount: 1500,
            allowOtherDiscounts: true,
          ),
        ],
      );
      expect(
        posCheckoutItem(promoted, taxEnabled: false, salesCommission: true)
            .salesId,
        'sls_a',
      );
    });

    test('without a salesperson keeps the old payload key for key', () {
      final plain = line('a', qty: 2).copyWith(
        discountPercent: 10,
        note: 'tanpa gula',
        product: product(taxId: 'tax_1'),
      );
      final old = jsonEncode(posCheckoutItem(plain, taxEnabled: true));
      expect(
        jsonEncode(
            posCheckoutItem(plain, taxEnabled: true, salesCommission: true)),
        old,
      );
      // The bill's salesperson is not a line's own: nothing is stamped onto the line payload.
      final withName = plain.copyWith(salesName: 'Ayu');
      expect(
        jsonEncode(
            posCheckoutItem(withName, taxEnabled: true, salesCommission: true)),
        old,
      );
    });
  });

  // `pos-promotion.test.ts` "posCheckoutItem" (numbers) and "posCheckoutItem: bundle components".
  group('posCheckoutItem - serial numbers', () {
    final phoneProduct =
        product().copyWith(serialTracking: SerialTracking.unique);
    final batchProduct =
        product().copyWith(serialTracking: SerialTracking.batch);
    const comps = [
      BundleSerialComponent(
        productId: 'hp',
        name: 'HP',
        tracking: SerialTracking.unique,
        perUnit: 1,
      ),
    ];

    test(
        'sends the numbers of a numbered line last, and no key for a product without numbers',
        () {
      final phone = line('a', qty: 2, p: phoneProduct).copyWith(
        serials: const [CartSerial(number: 'A1', quantity: 1)],
      );
      final item = posCheckoutItem(phone, taxEnabled: false).toJson();
      expect(item['serial_numbers'], [
        {'number': 'A1'},
      ]);
      expect(item.keys.last, 'serial_numbers');
      // Numbered but nothing filled yet: an empty list, so the server knows this till reads
      // numbers.
      expect(
        posCheckoutItem(line('b', p: batchProduct), taxEnabled: false)
            .toJson()['serial_numbers'],
        isEmpty,
      );
      final promoted = line('c', p: batchProduct).copyWith(
        initialDiscount: const LineInitialDiscount(
          formula: '5',
          source: POSInitialDiscountSource.product,
          label: '',
        ),
        serials: const [CartSerial(number: 'L1', quantity: 1)],
      );
      expect(
        posCheckoutItem(promoted, taxEnabled: false).toJson()['serial_numbers'],
        [
          {'number': 'L1', 'quantity': 1},
        ],
      );
      expect(
        posCheckoutItem(line('d'), taxEnabled: false)
            .toJson()
            .containsKey('serial_numbers'),
        isFalse,
      );
    });

    test(
        'sends no numbers while the add-on is off, even those a held basket still carries',
        () {
      final phone = line('a', p: phoneProduct).copyWith(
        serials: const [CartSerial(number: 'A1', quantity: 1)],
      );
      expect(
        posCheckoutItem(phone, taxEnabled: false, serials: false)
            .toJson()
            .containsKey('serial_numbers'),
        isFalse,
      );
      final paket = line('p').copyWith(
        bundleComponents: comps,
        componentSerials: const {
          'hp': [CartSerial(number: 'IMEI-1', quantity: 1)],
        },
      );
      expect(
        posCheckoutItem(paket, taxEnabled: false, serials: false)
            .toJson()
            .containsKey('serial_numbers'),
        isFalse,
      );
      expect(posCheckoutItem(paket, taxEnabled: false).serialNumbers, const [
        POSSerialAssignmentInput(number: 'IMEI-1'),
      ]);
    });

    test("sends the components' numbers on the bundle line", () {
      const bundle = CartLine(
        id: 'b',
        product:
            Product(id: 'paket', name: 'Paket', unitId: 'u', sellPrice: 100),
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
          'phone': [CartSerial(number: 'IMEI-9', quantity: 1)],
        },
      );
      expect(posCheckoutItem(bundle, taxEnabled: false).serialNumbers, const [
        POSSerialAssignmentInput(number: 'IMEI-9'),
      ]);
    });

    // New: repricedSplit hands the cashier's IMEI picks to splitLines (`pos-promotion.ts`
    // `repricedSplit(..., picks)`).
    test('repricedSplit carries the IMEI picks to the part', () {
      final phone = line('a', qty: 3, p: phoneProduct).copyWith(
        serials: const [
          CartSerial(number: 'A1', quantity: 1),
          CartSerial(number: 'A2', quantity: 1),
          CartSerial(number: 'A3', quantity: 1),
        ],
      );
      final plan = repricedSplit(
        [phone],
        {'a': 1},
        const BillDiscount(),
        noTax,
        (lines) => CartPromotionResult(
          lines: lines,
          transactionPromotions: const [],
          manualPromotions: const [],
        ),
        picks: {
          'a': const SerialPick(numbers: ['A2']),
        },
      );
      expect(plan.partLines.single.serials, const [
        CartSerial(number: 'A2', quantity: 1),
      ]);
    });
  });

  group('promotionOffers', () {
    final nasi = product(id: 'prd_nasi')
        .copyWith(name: 'Nasi', sellPrice: 10000, categoryId: 'cat_makan');
    final half = rule(
      id: 'prm_nasi',
      name: 'Beli 2 Nasi, Disc 50%',
      minQty: 2,
      formula: '50',
      condition: targets('SELECTED', ['prd_nasi']),
      result: targets('SELECTED', ['prd_nasi']),
    );
    PromotionOffers offersFor(
      List<CartLine> lines,
      List<POSPromotionRule>? rules, [
      PromotionContext? c,
    ]) {
      final context = c ?? ctx();
      return promotionOffers(
        applyCartPromotions(lines, rules, context),
        rules,
        context,
      );
    }

    test(
        'lists a line promotion whose quantity is not reached yet, with what it needs and what the cart has',
        () {
      final offers = offersFor([line('a', p: nasi)], [half]);
      expect(offers.lines['a'], const [
        PromotionOffer(
          promotionId: 'prm_nasi',
          name: 'Beli 2 Nasi, Disc 50%',
          status: PromotionOfferStatus.unmet,
          reason: PromotionOfferReason.minQty(
            need: 2,
            have: 1,
            productIds: ['prd_nasi'],
          ),
        ),
      ]);
      expect(offers.transaction, isEmpty);
    });

    test('marks the promotion applied once the line reaches it', () {
      final offers = offersFor([line('a', qty: 2, p: nasi)], [half]);
      expect(
        [for (final o in offers.lines['a']!) (o.status, o.reason)],
        [(PromotionOfferStatus.applied, null)],
      );
    });

    test(
        'counts the units a capped result gives away out of the condition (buy 2, the 3rd free)',
        () {
      final free = half.copyWith(
        id: 'prm_free',
        name: 'Beli 2 gratis 1',
        formula: '100',
        maxDiscountedQty: 1,
      );
      expect(
        offersFor([line('a', qty: 2, p: nasi)], [free]).lines['a']![0].reason,
        const PromotionOfferReason.minQty(
          need: 3,
          have: 2,
          productIds: ['prd_nasi'],
        ),
      );
      expect(
        offersFor([line('a', qty: 3, p: nasi)], [free]).lines['a']![0].status,
        PromotionOfferStatus.applied,
      );
    });

    test('reads the quantity in base units, like the engine', () {
      final box = nasi.copyWith(
        unit: const ProductUnit(id: 'unt_box', conversionRatio: 12),
      );
      final dozen = half.copyWith(minQty: 24);
      expect(
        offersFor([line('a', p: box)], [dozen]).lines['a']![0].reason,
        const PromotionOfferReason.minQty(
          need: 24,
          have: 12,
          productIds: ['prd_nasi'],
        ),
      );
    });

    test('names no product when the condition is a category or a brand', () {
      final byCategory = half.copyWith(
        condition: targets('SELECTED').copyWith(categories: ['cat_makan']),
      );
      expect(
        offersFor([line('a', p: nasi)], [byCategory]).lines['a']![0].reason,
        const PromotionOfferReason.minQty(need: 2, have: 1, productIds: []),
      );
    });

    test(
        'names no product when the condition counts every item, whatever products it still lists',
        () {
      final everything = half.copyWith(condition: targets('ALL', ['prd_nasi']));
      expect(
        offersFor([line('a', p: nasi)], [everything]).lines['a']![0].reason,
        const PromotionOfferReason.minQty(need: 2, have: 1, productIds: []),
      );
    });

    test(
        'says which promotion keeps a met one off the line when they do not combine',
        () {
      final solo = rule(
        id: 'prm_solo',
        code: 'A',
        name: 'Nasi Hemat',
        minQty: 1,
        formula: '10',
        isStackable: false,
        condition: targets('SELECTED', ['prd_nasi']),
        result: targets('SELECTED', ['prd_nasi']),
      ).copyWith(priority: 5);
      final offers = offersFor([line('a', qty: 2, p: nasi)], [solo, half]);
      expect(
        [
          for (final o in offers.lines['a']!)
            (o.promotionId, o.status, o.reason)
        ],
        [
          ('prm_solo', PromotionOfferStatus.applied, null),
          (
            'prm_nasi',
            PromotionOfferStatus.blocked,
            const PromotionOfferReason.notCombinable(
              promotionName: 'Nasi Hemat',
            ),
          ),
        ],
      );
    });

    test(
        'says the discount went to another line when a capped result picked a cheaper one',
        () {
      const both = ['prd_kopi', 'prd_teh'];
      final free = rule(
        id: 'prm_free',
        name: 'Beli 2 gratis 1',
        minQty: 2,
        formula: '100',
        maxDiscountedQty: 1,
        condition: targets('SELECTED', both),
        result: targets('SELECTED', both),
      );
      final teh = product(id: 'prd_teh').copyWith(name: 'Teh', sellPrice: 8000);
      final offers = offersFor(
        [line('k', qty: 2), line('t', p: teh)],
        [free],
      );
      expect(offers.lines['t']![0].status, PromotionOfferStatus.applied);
      expect(offers.lines['k']![0].status, PromotionOfferStatus.blocked);
      expect(
        offers.lines['k']![0].reason,
        const PromotionOfferReason.otherLine(),
      );
    });

    test('offers a hand-picked line promotion until it is picked', () {
      final pick = half.copyWith(
        id: 'prm_pick',
        isManual: true,
        conditionType: 'NONE',
        minQty: 0,
        conditionNote: 'Tunjukkan kupon',
      );
      expect(offersFor([line('a', p: nasi)], [pick]).lines['a'], [
        PromotionOffer(
          promotionId: 'prm_pick',
          name: half.name,
          conditionNote: 'Tunjukkan kupon',
          status: PromotionOfferStatus.available,
        ),
      ]);
      final picked = offersFor(
        [line('a', p: nasi)],
        [pick],
        ctx(manualPromotionIds: ['prm_pick']),
      );
      expect(picked.lines['a']![0].status, PromotionOfferStatus.applied);
    });

    test(
        'leaves out promotions taken off, out of schedule, for other items, or that can never land',
        () {
      final late = half.copyWith(
        id: 'prm_late',
        schedule: half.schedule.copyWith(timeFrom: '20:00', timeTo: '22:00'),
      );
      final tea = half.copyWith(
          id: 'prm_tea', result: targets('SELECTED', ['prd_teh']));
      final broken = half.copyWith(id: 'prm_broken', minQty: 0);
      final auto = half.copyWith(
        id: 'prm_auto_none',
        conditionType: 'NONE',
        isManual: false,
      );
      final offers = offersFor(
        [line('a', p: nasi)],
        [half, late, tea, broken, auto],
        ctx(excludedPromotionIds: ['prm_nasi']),
      );
      expect(offers.lines, isEmpty);
      expect(offersFor([line('a', p: nasi)], null), const PromotionOffers());
    });

    test(
        'lists transaction promotions: an amount not reached, a hand-picked one, one applied',
        () {
      final amount = rule(
        id: 'prm_amount',
        name: 'Belanja 100rb diskon 10rb',
        conditionType: 'TRANSACTION_AMOUNT',
        minAmount: 100000,
        resultType: 'TRANSACTION_DISCOUNT',
        formula: '#10000',
        condition: targets('ALL'),
        result: targets('ALL'),
      );
      final member = amount.copyWith(
        id: 'prm_member',
        name: 'Member',
        conditionType: 'NONE',
        minAmount: 0,
        isManual: true,
      );
      final small = amount.copyWith(
        id: 'prm_small',
        name: 'Belanja 20rb',
        minAmount: 20000,
        formula: '#1000',
      );
      final offers =
          offersFor([line('a', qty: 3, p: nasi)], [amount, member, small]);
      expect(
        [
          for (final o in offers.transaction)
            (o.promotionId, o.status, o.reason)
        ],
        [
          (
            'prm_amount',
            PromotionOfferStatus.unmet,
            const PromotionOfferReason.minAmount(need: 100000, have: 30000),
          ),
          ('prm_member', PromotionOfferStatus.available, null),
          ('prm_small', PromotionOfferStatus.applied, null),
        ],
      );
      expect(offers.lines, isEmpty);
      expect(offersFor([], [amount, member]).transaction, isEmpty);
    });

    test('says which transaction promotion keeps a met one off', () {
      final base = rule(
        conditionType: 'TRANSACTION_AMOUNT',
        resultType: 'TRANSACTION_DISCOUNT',
        condition: targets('ALL'),
        result: targets('ALL'),
      );
      final big = base.copyWith(
        id: 'prm_big',
        code: 'A',
        name: 'Diskon Besar',
        minAmount: 10000,
        formula: '10',
        isStackable: false,
      );
      final other = base.copyWith(
        id: 'prm_other',
        code: 'B',
        name: 'Diskon Lain',
        minAmount: 5000,
        formula: '#500',
      );
      final offers = offersFor([line('a', qty: 3, p: nasi)], [big, other]);
      expect(
        [
          for (final o in offers.transaction)
            (o.promotionId, o.status, o.reason)
        ],
        [
          ('prm_big', PromotionOfferStatus.applied, null),
          (
            'prm_other',
            PromotionOfferStatus.blocked,
            const PromotionOfferReason.notCombinable(
              promotionName: 'Diskon Besar',
            ),
          ),
        ],
      );
    });

    test(
        'counts an item-quantity condition on a transaction promotion over every matching line',
        () {
      final trx = half.copyWith(
        id: 'prm_trx',
        resultType: 'TRANSACTION_DISCOUNT',
        formula: '#5000',
        minQty: 5,
        condition: targets('ALL'),
      );
      expect(
        offersFor([line('a', p: nasi), line('b', qty: 2)], [trx])
            .transaction[0]
            .reason,
        const PromotionOfferReason.minQty(need: 5, have: 3, productIds: []),
      );
    });
  });

  // The shared offer cases (`promo-offer-cases.json`), run the way the TypeScript runner runs them.
  group('fixture: promo-offer-cases', () {
    final fixture = readPromoOfferFixture();
    final cases = promoOfferCases(fixture);
    test('has cases', () {
      expect(cases.length, greaterThanOrEqualTo(15));
    });
    for (final c in cases) {
      test(c['name']! as String, () {
        final rules = [
          for (final r in c['rules']! as List)
            promoOfferRule(r as Map<String, Object?>),
        ];
        final lines = [
          for (final l in c['lines']! as List)
            promoOfferLine(fixture, l as Map<String, Object?>),
        ];
        final context = promoOfferContext(c);
        final evaluated = applyCartPromotions(lines, rules, context);
        final offers = promotionOffers(evaluated, rules, context);
        final expected = c['expected']! as Map<String, Object?>;
        expect(
          offers,
          PromotionOffers.fromJson(expected['offers']! as Map<String, Object?>),
        );
        final marks = expected['marks']! as Map<String, Object?>;
        expect(
          {for (final l in evaluated.lines) l.id: lineDiscountMark(offers, l)},
          {
            for (final e in (marks['lines']! as Map<String, Object?>).entries)
              e.key: DiscountMark.fromJson(e.value! as Map<String, Object?>),
          },
        );
        expect(
          transactionPromotionMark(offers),
          DiscountMark.fromJson(marks['transaction']! as Map<String, Object?>),
        );
      });
    }
  });

  group('discount marks', () {
    final nasi =
        product(id: 'prd_nasi').copyWith(name: 'Nasi', sellPrice: 10000);
    final half = rule(
      id: 'prm_nasi',
      minQty: 2,
      formula: '50',
      condition: targets('SELECTED', ['prd_nasi']),
      result: targets('SELECTED', ['prd_nasi']),
    );
    (CartPromotionResult, PromotionOffers) run(
      List<CartLine> lines,
      List<POSPromotionRule> rules, [
      PromotionContext? c,
    ]) {
      final context = c ?? ctx();
      final evaluated = applyCartPromotions(lines, rules, context);
      return (evaluated, promotionOffers(evaluated, rules, context));
    }

    DiscountMark mark((CartPromotionResult, PromotionOffers) r, [int i = 0]) =>
        lineDiscountMark(r.$2, r.$1.lines[i]);

    test(
        'marks a line with a promotion not reached yet as an offer, and as in use once it lands',
        () {
      expect(
        mark(run([line('a', p: nasi)], [half])),
        const DiscountMark(inUse: false, offer: true),
      );
      expect(
        mark(run([line('a', qty: 2, p: nasi)], [half])),
        const DiscountMark(inUse: true, offer: false),
      );
    });

    // The cashier sells up from it ("one more and it's half price"), whatever the line already
    // holds.
    test(
        'marks a line holding a promotion as in use and as an offer when another one is not reached yet',
        () {
      final any = rule(
        id: 'prm_any',
        name: 'Nasi 10%',
        minQty: 1,
        condition: targets('SELECTED', ['prd_nasi']),
        result: targets('SELECTED', ['prd_nasi']),
      );
      final r = run([line('a', p: nasi)], [any, half]);
      expect(
        [for (final o in r.$2.lines['a']!) o.status],
        [PromotionOfferStatus.applied, PromotionOfferStatus.unmet],
      );
      expect(mark(r), const DiscountMark(inUse: true, offer: true));
    });

    test(
        'does not count a promotion blocked by the one the line holds as an offer',
        () {
      final solo = rule(
        id: 'prm_solo',
        code: 'A',
        name: 'Nasi Hemat',
        isStackable: false,
        minQty: 1,
        condition: targets('SELECTED', ['prd_nasi']),
        result: targets('SELECTED', ['prd_nasi']),
      ).copyWith(priority: 5);
      final r = run([line('a', qty: 2, p: nasi)], [solo, half]);
      expect(
        [for (final o in r.$2.lines['a']!) o.status],
        [PromotionOfferStatus.applied, PromotionOfferStatus.blocked],
      );
      expect(mark(r), const DiscountMark(inUse: true, offer: false));
    });

    test('does not mark a line whose only offers cannot be used there', () {
      const both = ['prd_kopi', 'prd_teh'];
      final free = rule(
        id: 'prm_free',
        minQty: 2,
        formula: '100',
        maxDiscountedQty: 1,
        condition: targets('SELECTED', both),
        result: targets('SELECTED', both),
      );
      final teh = product(id: 'prd_teh').copyWith(sellPrice: 8000);
      final r = run([line('k', qty: 2), line('t', p: teh)], [free]);
      expect(mark(r), const DiscountMark(inUse: false, offer: false));
    });

    test(
        "counts the cashier's own discount and the starting discount as in use, with or without promotions",
        () {
      const off = DiscountMark(inUse: true, offer: false);
      final base = line('a', p: nasi);
      for (final over in [
        base.copyWith(discountPercent: 5),
        base.copyWith(discountAmount: 1000),
        base.copyWith(discountFormula: '5+#100'),
        base.copyWith(
          initialDiscount: initial('5', POSInitialDiscountSource.product),
        ),
      ]) {
        expect(lineDiscountMark(null, over), off);
      }
      expect(
        lineDiscountMark(null, base),
        const DiscountMark(inUse: false, offer: false),
      );
      // A zero typed and left is no discount.
      expect(
        lineDiscountMark(
          null,
          base.copyWith(discountPercent: 0, discountAmount: 0),
        ),
        const DiscountMark(inUse: false, offer: false),
      );
    });

    test(
        'marks the transaction for a promotion on it and for one that can be added now',
        () {
      final trx = rule(
        condition: targets('ALL'),
        result: targets('ALL'),
        resultType: 'TRANSACTION_DISCOUNT',
        formula: '#1000',
      );
      final unmet = trx.copyWith(
        id: 'prm_amount',
        conditionType: 'TRANSACTION_AMOUNT',
        minAmount: 999999,
      );
      final member = trx.copyWith(
        id: 'prm_member',
        conditionType: 'NONE',
        minQty: 0,
        isManual: true,
      );
      final one = [line('a', p: nasi)];
      expect(
        transactionPromotionMark(run(one, [unmet]).$2),
        const DiscountMark(inUse: false, offer: false),
      );
      expect(
        transactionPromotionMark(run(one, [unmet, member]).$2),
        const DiscountMark(inUse: false, offer: true),
      );
      final picked =
          run(one, [member], ctx(manualPromotionIds: ['prm_member']));
      expect(
        transactionPromotionMark(picked.$2),
        const DiscountMark(inUse: true, offer: false),
      );
      expect(
        transactionPromotionMark(null),
        const DiscountMark(inUse: false, offer: false),
      );
    });
  });
}
