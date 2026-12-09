/*
 * Copyright (c) Portalnesia - All Rights Reserved
 * Unauthorized copying of this file, via any medium is strictly prohibited
 * Proprietary and confidential
 * Written by Putu Aditya <aditya@portalnesia.com>
 */

// Port of `packages/shared/src/pos/price-resolver.test.ts`. The `price_resolution` cases of the
// shared fixture are read by the Go, TypeScript and Dart suites alike.
import 'package:pn_pos/src/price_resolver.dart';
import 'package:pn_types/src/pos_promotion.dart';
import 'package:test/test.dart';

import 'discount_fixture.dart';

PriceQuoteInput inputOf(Map<String, Object?> i) => PriceQuoteInput(
      productId: i['product_id']! as String,
      quantity: i['quantity']! as num,
      sellPrice: i['sell_price']! as num,
      wholesaleEnabled: i['wholesale_enabled']! as bool,
      productDiscountFormula: i['product_discount_formula'] as String?,
      customerDiscountFormula: i['customer_discount_formula'] as String?,
      priceCategoryId: i['price_category_id']! as String,
      discountCategoryId: i['discount_category_id']! as String,
      generalCategoryId: i['general_category_id']! as String,
    );

List<POSPriceCandidate> rowsOf(Object? raw) => [
      for (final r in raw! as List<Object?>)
        POSPriceCandidate.fromJson(r! as Map<String, dynamic>),
    ];

POSPriceCandidate candidate({
  String categoryId = 'grosir',
  String adjustmentId = 'A1',
  String number = 'PA-1',
  String effectiveDate = '2026-12-01',
  String createdAt = '2026-12-01T00:00:00Z',
  num? minQty,
  num? price = 10000,
  String? discountFormula,
}) =>
    POSPriceCandidate(
      categoryId: categoryId,
      adjustmentId: adjustmentId,
      number: number,
      effectiveDate: effectiveDate,
      createdAt: createdAt,
      productId: 'p1',
      minQty: minQty,
      price: price,
      discountFormula: discountFormula,
    );

const baseInput = PriceQuoteInput(
  productId: 'p1',
  quantity: 1,
  sellPrice: 15000,
  wholesaleEnabled: true,
  priceCategoryId: 'grosir',
  discountCategoryId: 'grosir',
  generalCategoryId: 'umum',
);

void main() {
  final fixture = readDiscountFixture();
  final cases = (fixture['price_resolution']! as Map<String, Object?>)['cases']!
      as List<Object?>;

  group('fixture: price_resolution.cases', () {
    test('has at least 15 cases', () {
      expect(cases.length, greaterThanOrEqualTo(15));
    });
    for (final raw in cases) {
      final c = raw! as Map<String, Object?>;
      test(c['name'], () {
        final got = resolvePrice(
          inputOf(c['input']! as Map<String, Object?>),
          rowsOf(c['price_rows']),
          rowsOf(c['discount_rows']),
        );
        final want = c['expect']! as Map<String, Object?>;
        expect(got.price, closeTo(want['price']! as num, discountTolerance));
        expect(got.priceSource.wire, want['price_source']);
        expect(got.adjustmentId, want['adjustment_id']);
        expect(got.adjustmentNumber, want['adjustment_number']);
        expect(got.minPrice, want['min_price']);
        expect(got.discountFormula, want['discount_formula']);
        expect(got.discountSource?.wire, want['discount_source']);
      });
    }
  });

  group('fixture: the answer does not depend on row order', () {
    for (final raw in cases) {
      final c = raw! as Map<String, Object?>;
      test(c['name'], () {
        final input = inputOf(c['input']! as Map<String, Object?>);
        final price = rowsOf(c['price_rows']);
        final discount = rowsOf(c['discount_rows']);
        expect(
          resolvePrice(
            input,
            price.reversed.toList(),
            discount.reversed.toList(),
          ),
          resolvePrice(input, price, discount),
        );
      });
    }
  });

  group('resolvePrice tiers', () {
    final rows = [
      candidate(adjustmentId: 'BASE', price: 10000),
      candidate(adjustmentId: 'T10', minQty: 10, price: 9000),
    ];

    test('applies a threshold only above it, never at it', () {
      expect(
        resolvePrice(baseInput.copyWith(quantity: 10), rows, []).adjustmentId,
        'BASE',
      );
      expect(
        resolvePrice(baseInput.copyWith(quantity: 10.5), rows, []).adjustmentId,
        'T10',
      );
    });

    test('needs wholesale prices on the product for a threshold', () {
      expect(
        resolvePrice(
          baseInput.copyWith(quantity: 50, wholesaleEnabled: false),
          rows,
          [],
        ).adjustmentId,
        'BASE',
      );
    });

    test('reads a zero threshold as the base tier', () {
      final zero = [
        candidate(
          adjustmentId: 'ZERO',
          minQty: 0,
          price: 8000,
          effectiveDate: '2026-12-02',
        ),
        candidate(adjustmentId: 'BASE', price: 10000),
      ];
      expect(resolvePrice(baseInput, zero, []).adjustmentId, 'ZERO');
    });
  });

  group('newestTiers', () {
    test(
        'keeps the newest line of each tier: effective date, then created at, then number',
        () {
      final rows = [
        candidate(adjustmentId: 'old', effectiveDate: '2026-11-01'),
        candidate(
          adjustmentId: 'same-day-early',
          createdAt: '2026-12-01T01:00:00Z',
        ),
        candidate(
          adjustmentId: 'same-day-late',
          createdAt: '2026-12-01T08:00:00+07:00',
        ),
        candidate(
          adjustmentId: 'same-time-lower',
          createdAt: '2026-12-01T02:00:00Z',
          number: 'PA-2',
        ),
        candidate(
          adjustmentId: 'same-time-higher',
          createdAt: '2026-12-01T02:00:00Z',
          number: 'PA-3',
        ),
        candidate(adjustmentId: 'tier-5', minQty: 5),
        candidate(
          adjustmentId: 'other-category',
          categoryId: 'umum',
          effectiveDate: '2027-01-01',
        ),
        candidate(
          adjustmentId: 'no-price',
          price: null,
          effectiveDate: '2027-01-01',
        ),
      ];
      final tiers = newestTiers(rows, 'grosir', 'p1', discount: false);
      expect(tiers.keys.toList()..sort(), [0, 5]);
      // 08:00+07:00 is 01:00Z, earlier than 02:00Z.
      expect(tiers[0]?.adjustmentId, 'same-time-higher');
      expect(tiers[5]?.adjustmentId, 'tier-5');
    });

    test('orders created_at to the nanosecond', () {
      final rows = [
        candidate(
          adjustmentId: 'earlier',
          createdAt: '2026-12-01T02:00:00.123456788Z',
          number: 'PA-9',
        ),
        candidate(
          adjustmentId: 'later',
          createdAt: '2026-12-01T02:00:00.123456789Z',
          number: 'PA-1',
        ),
      ];
      expect(
        newestTiers(rows, 'grosir', 'p1', discount: false)[0]?.adjustmentId,
        'later',
      );
    });

    test('picks discount lines by their formula', () {
      final rows = [
        candidate(adjustmentId: 'price-only', effectiveDate: '2026-12-05'),
        candidate(
          adjustmentId: 'blank',
          price: null,
          discountFormula: '',
          effectiveDate: '2026-12-04',
        ),
        candidate(adjustmentId: 'disc', price: null, discountFormula: '5'),
      ];
      expect(
        newestTiers(rows, 'grosir', 'p1', discount: true)[0]?.adjustmentId,
        'disc',
      );
    });
  });

  group('effectiveCandidates', () {
    test('keeps the lines made effective on or before the day', () {
      final rows = [
        candidate(adjustmentId: 'before', effectiveDate: '2026-12-07'),
        candidate(adjustmentId: 'on', effectiveDate: '2026-12-08'),
        candidate(adjustmentId: 'after', effectiveDate: '2026-12-09'),
      ];
      expect(
        effectiveCandidates(rows, '2026-12-08').map((r) => r.adjustmentId),
        ['before', 'on'],
      );
    });

    test('compares an effective date that carries a time by its day', () {
      final rows = [
        candidate(adjustmentId: 'on', effectiveDate: '2026-12-08T00:00:00Z'),
      ];
      expect(effectiveCandidates(rows, '2026-12-08'), hasLength(1));
    });
  });

  group('roundPrice', () {
    test('keeps four decimals, half away from zero', () {
      expect(roundPrice(10000 / 3), closeTo(3333.3333, 1e-9));
      expect(roundPrice(12500), 12500);
      expect(roundPrice(0.00005), 0.0001);
      expect(roundPrice(-0.00005), -0.0001);
    });
  });
}
