/*
 * Copyright (c) Portalnesia - All Rights Reserved
 * Unauthorized copying of this file, via any medium is strictly prohibited
 * Proprietary and confidential
 * Written by Putu Aditya <aditya@portalnesia.com>
 */

import 'dart:convert';
import 'dart:io';

import 'package:pn_pos/src/pos_cart.dart';
import 'package:pn_pos/src/pos_promotion.dart';
import 'package:pn_types/src/pos_promotion.dart';
import 'package:pn_types/src/product.dart';

/// The shared `promo-offer-cases.json`, copied byte for byte (LF) from
/// `finnesia-monorepo/packages/shared/fixtures/` (`plan/promo-diskon/README.md`).
///
/// Read relative to the package root, which is where `dart test` runs.
Map<String, Object?> readPromoOfferFixture() =>
    jsonDecode(File('test/fixtures/promo-offer-cases.json').readAsStringSync())
        as Map<String, Object?>;

/// The cases of the fixture.
List<Map<String, Object?>> promoOfferCases(Map<String, Object?> fixture) =>
    [for (final c in fixture['cases']! as List) c as Map<String, Object?>];

Map<String, Object?> _targets(Object? raw) => {
      'scope': 'SELECTED',
      ...?(raw as Map<String, Object?>?),
    };

/// A fixture rule, read the way the TypeScript runner reads it: what a rule leaves out is zero,
/// false, null or empty (so `allow_other_discounts` too, which the payload otherwise reads as
/// true); targets default to SELECTED; a rule without a schedule applies at the till at any time.
POSPromotionRule promoOfferRule(Map<String, Object?> raw) =>
    POSPromotionRule.fromJson({
      'is_stackable': false,
      'allow_other_discounts': false,
      ...raw,
      'condition': _targets(raw['condition']),
      'result': _targets(raw['result']),
      'schedule': {
        'channel_pos': true,
        'channel_sales': false,
        ...?(raw['schedule'] as Map<String, Object?>?),
      },
    });

/// A fixture line: its product by key, with the unit ratio, and the cashier's own percent.
CartLine promoOfferLine(
  Map<String, Object?> fixture,
  Map<String, Object?> raw,
) {
  final products = fixture['products']! as Map<String, Object?>;
  final p = products[raw['product']]! as Map<String, Object?>;
  final taxRate = raw['tax_rate'] as num?;
  final percent = raw['discount_percent'] as num?;
  return CartLine(
    id: raw['id']! as String,
    qty: raw['qty']! as num,
    discountPercent: percent != null && percent != 0 ? percent : null,
    product: Product(
      id: p['id']! as String,
      name: p['name']! as String,
      sellPrice: p['price']! as num,
      unitId: 'unt_pcs',
      unit: ProductUnit(
        id: 'unt_pcs',
        conversionRatio: (p['ratio'] as num?) ?? 1,
      ),
      categoryId: p['category_id'] as String?,
      merekId: p['brand_id'] as String?,
      isActive: true,
      taxId: taxRate != null && taxRate != 0 ? 'tax_1' : null,
      tax: taxRate != null && taxRate != 0
          ? ProductTax(id: 'tax_1', rate: taxRate)
          : null,
    ),
  );
}

/// The case's context over the runner's default (branch b1, outlet o1, 2026-12-08 10:00:00).
PromotionContext promoOfferContext(Map<String, Object?> raw) {
  final c = (raw['context'] as Map<String, Object?>?) ?? const {};
  List<String> ids(String key) =>
      [for (final id in (c[key] as List?) ?? const []) id as String];
  return PromotionContext(
    date: '2026-12-08',
    clock: '10:00:00',
    branchId: 'b1',
    outletId: 'o1',
    taxEnabled: (c['tax_enabled'] as bool?) ?? false,
    taxInclusive: (c['tax_inclusive'] as bool?) ?? false,
    manualPromotionIds: ids('manual_promotion_ids'),
    excludedPromotionIds: ids('excluded_promotion_ids'),
  );
}
