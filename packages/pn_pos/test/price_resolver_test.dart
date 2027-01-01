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
      // Absent in the cases written before sales channels: read as no channel.
      salesChannelId: i['sales_channel_id'] as String? ?? '',
      // Absent in the cases written before units: the product's own unit.
      unitId: i['unit_id'] as String? ?? '',
      unitFactor: i['unit_factor'] as num? ?? 1,
      unitSellPrice: i['unit_sell_price'] as num?,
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
  String? salesChannelId,
  String? unitId,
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
      salesChannelId: salesChannelId,
      unitId: unitId,
    );

const baseInput = PriceQuoteInput(
  productId: 'p1',
  quantity: 1,
  sellPrice: 15000,
  wholesaleEnabled: true,
  priceCategoryId: 'grosir',
  discountCategoryId: 'grosir',
  generalCategoryId: 'umum',
  salesChannelId: '',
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
        // Only the sales channel cases carry these: the starting discount's adjustment row.
        if (want.containsKey('category_id')) {
          expect(got.categoryId, want['category_id']);
        }
        if (want.containsKey('sales_channel_id')) {
          expect(got.salesChannelId, want['sales_channel_id']);
        }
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

    test('keeps the units apart', () {
      final rows = [
        candidate(adjustmentId: 'own'),
        candidate(
          adjustmentId: 'dus',
          unitId: 'dus',
          effectiveDate: '2026-12-05',
        ),
        candidate(adjustmentId: 'dus-4', unitId: 'dus', minQty: 4),
      ];
      final own = newestTiers(rows, 'grosir', 'p1', discount: false);
      expect([for (final r in own.values) r.adjustmentId], ['own']);
      final dus =
          newestTiers(rows, 'grosir', 'p1', discount: false, unitId: 'dus');
      expect([for (final r in dus.values) r.adjustmentId], ['dus', 'dus-4']);
    });

    test('reads a unit written as an empty text as the own unit', () {
      final rows = [candidate(adjustmentId: 'own', unitId: '')];
      expect(newestTiers(rows, 'grosir', 'p1', discount: false), hasLength(1));
    });
  });

  group('resolvePrice units', () {
    test('does not round the own unit', () {
      for (final factor in [1, 0]) {
        final input =
            baseInput.copyWith(sellPrice: 1000.123456, unitFactor: factor);
        expect(resolvePrice(input, const [], const []).price, 1000.123456);
      }
    });
  });

  group('baseQuantity', () {
    // The same figures as the server's BaseQuantity: a piece out of a box of 30 is stored as 0.0333.
    for (final (quantity, factor, want) in const <(num, num, num)>[
      (2, 40, 80),
      (0.0333, 30, 1),
      (0.3333, 12, 4),
      (1.5, 1, 1.5),
      (3, 0, 3),
      (2, 0.25, 0.5),
      (0.1234, 10, 1.234),
    ]) {
      test('$quantity units of $factor are $want own units', () {
        expect(baseQuantity(quantity, factor), want);
      });
    }
  });

  group('sales channel rows', () {
    // `priceCandidateFromSync` in the source; Dart reads the synced row directly.
    test('reads the row sales channel, null as every channel', () {
      const row = {
        'category_id': 'grosir',
        'adjustment_id': 'a',
        'number': 'n',
        'effective_date': '2026-12-01',
        'created_at': '2026-12-01T00:00:00Z',
        'product_id': 'p1',
        'min_qty': null,
        'price': 5,
        'min_price': null,
        'discount_formula': null,
      };
      final online = POSPriceCandidate.fromJson({
        ...row,
        'sales_channel_id': 'online',
      });
      final every = POSPriceCandidate.fromJson({
        ...row,
        'sales_channel_id': null,
      });
      expect(online.salesChannelId, 'online');
      expect(every.salesChannelId, isNull);
      // A null channel is a row for every channel: a transaction without a channel takes it, a
      // transaction on "online" takes the online row first.
      expect(resolvePrice(baseInput, [every], []).adjustmentId, 'a');
      expect(resolvePrice(baseInput, [online], []).priceSource,
          PriceSource.product);
      expect(
        resolvePrice(
          baseInput.copyWith(salesChannelId: 'online'),
          [every, online.copyWith(adjustmentId: 'b', price: 4)],
          [],
        ).adjustmentId,
        'b',
      );
    });

    test(
        'a customer with a category never takes Umum for every channel as its discount',
        () {
      // The steps for the transaction's channel are skipped when it has none: read as "every
      // channel" they would put Umum before the customer's own discount category.
      final rows = [
        candidate(
          adjustmentId: 'UMUM',
          categoryId: 'umum',
          price: null,
          discountFormula: '5',
        ),
      ];
      final got = resolvePrice(baseInput, [], rows);
      expect(got.discountFormula, isNull);
      expect(got.discountSource, isNull);
      expect(got.categoryId, '');
    });

    test('newestTiers reads the lines of one channel, every channel by default',
        () {
      final rows = [
        candidate(adjustmentId: 'every'),
        candidate(adjustmentId: 'gofood', salesChannelId: 'gofood'),
      ];
      expect(
        newestTiers(rows, 'grosir', 'p1', discount: false)[0]?.adjustmentId,
        'every',
      );
      expect(
        newestTiers(
          rows,
          'grosir',
          'p1',
          discount: false,
          salesChannelId: 'gofood',
        )[0]
            ?.adjustmentId,
        'gofood',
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
