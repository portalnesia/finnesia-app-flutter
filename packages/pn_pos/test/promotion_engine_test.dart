/*
 * Copyright (c) Portalnesia - All Rights Reserved
 * Unauthorized copying of this file, via any medium is strictly prohibited
 * Proprietary and confidential
 * Written by Putu Aditya <aditya@portalnesia.com>
 */

// Port of `packages/shared/src/pos/promotion-engine.test.ts`. The `promotions` cases of the
// shared fixture are read by the Go, TypeScript and Dart suites alike.
import 'package:pn_pos/src/discount_formula.dart';
import 'package:pn_pos/src/promotion_engine.dart';
import 'package:pn_types/src/pos_promotion.dart';
import 'package:test/test.dart';

import 'discount_fixture.dart';

const openSchedule = POSPromotionSchedule(channelPos: true, channelSales: true);

PromoLine lineOf(Object raw) {
  final l = raw as Map<String, Object?>;
  return PromoLine(
    key: l['key']! as String,
    productId: l['product_id'] as String? ?? '',
    categoryId: l['category_id'] as String? ?? '',
    brandId: l['brand_id'] as String? ?? '',
    quantity: l['quantity'] as num? ?? 0,
    price: l['price'] as num? ?? 0,
    baseRatio: l['base_ratio'] as num? ?? 0,
    unitFactor: l['unit_factor'] as num? ?? 1,
    manualFormula: l['manual_formula'] as String? ?? '',
    taxRate: l['tax_rate'] as num? ?? 0,
    isAddon: l['is_addon'] as bool? ?? false,
  );
}

void expectApplied(
  List<Object?> want,
  List<PromoApplied> got,
  Map<String, String> names,
) {
  expect(got, hasLength(want.length));
  for (var i = 0; i < want.length; i++) {
    final w = want[i]! as Map<String, Object?>;
    final g = got[i];
    expect(g.promotionId, w['promotion_id']);
    expect(g.name, names[w['promotion_id']]);
    expect(g.formula, w['formula']);
    expect(g.sequence, w['sequence']);
    expect(
      g.discountAmount,
      closeTo(w['discount_amount']! as num, discountTolerance),
    );
    // Every formula the engine hands out is one the line parser takes back unchanged.
    expect(normalizeDiscountFormula(g.formula), g.formula);
  }
}

void main() {
  final fixture = readDiscountFixture();
  final promotions = fixture['promotions']! as Map<String, Object?>;

  group('fixture: promotions.schedule', () {
    final cases = promotions['schedule']! as List<Object?>;
    test('has the cases', () => expect(cases, isNotEmpty));
    for (final raw in cases) {
      final c = raw! as Map<String, Object?>;
      test(c['name'], () {
        final s = promoScheduleFromSync(
          POSPromotionSchedule.fromJson(
            c['schedule']! as Map<String, dynamic>,
          ),
        );
        expect(
          promoScheduleMatches(
            s,
            date: c['date']! as String,
            clock: c['clock']! as String,
            channel: c['channel']! as String,
            branchId: c['branch_id']! as String,
            outletId: c['outlet_id']! as String,
            // The transaction's sales channel, already resolved; absent in the cases written
            // before channels.
            salesChannelId: c['sales_channel_id'] as String? ?? '',
          ),
          c['match'],
        );
      });
    }
  });

  group('fixture: promotions.evaluate', () {
    final cases = promotions['evaluate']! as List<Object?>;
    test('has the cases', () => expect(cases.length, greaterThanOrEqualTo(47)));
    for (final raw in cases) {
      final c = raw! as Map<String, Object?>;
      test(c['name'], () {
        final names = <String, String>{};
        final rules = [
          for (final r in c['rules']! as List<Object?>)
            () {
              final sync = POSPromotionRule.fromJson(
                r! as Map<String, dynamic>,
              );
              names[sync.id] = sync.name;
              return promoRuleFromSync(sync);
            }(),
        ];
        final got = evaluatePromotions(
          [for (final l in c['lines']! as List<Object?>) lineOf(l!)],
          rules,
          taxInclusive: c['tax_inclusive'] as bool? ?? false,
        );

        final want = c['expect']! as Map<String, Object?>;
        final wantLines = want['lines']! as List<Object?>;
        expect(got.lines, hasLength(wantLines.length));
        for (var i = 0; i < wantLines.length; i++) {
          final w = wantLines[i]! as Map<String, Object?>;
          expect(got.lines[i].key, w['key']);
          expect(got.lines[i].formula, w['formula']);
          expectApplied(
            w['applied']! as List<Object?>,
            got.lines[i].applied,
            names,
          );
        }
        expectApplied(
          want['transaction']! as List<Object?>,
          got.transaction,
          names,
        );
        expect(
          got.transactionDiscount,
          closeTo(want['transaction_discount']! as num, discountTolerance),
        );
      });
    }
  });

  group('evaluatePromotions', () {
    test('gives empty results for empty input', () {
      final got = evaluatePromotions(const [], const [], taxInclusive: false);
      expect(got.lines, isEmpty);
      expect(got.transaction, isEmpty);
      expect(got.transactionDiscount, 0);
    });

    test('keeps a line without promotions on its manual formula', () {
      const line = PromoLine(
        key: 'L1',
        productId: 'p',
        quantity: 1,
        price: 1000,
        baseRatio: 1,
        manualFormula: '5',
      );
      final got =
          evaluatePromotions(const [line], const [], taxInclusive: false);
      expect(got.lines.single.key, 'L1');
      expect(got.lines.single.applied, isEmpty);
      expect(got.lines.single.formula, '5');
    });

    test('writes a rule formula in canonical form', () {
      const line =
          PromoLine(key: 'L1', productId: 'p', quantity: 3, price: 1000);
      final rule = promoRuleFromSync(
        const POSPromotionRule(
          id: 'R1',
          code: 'PRM-1',
          conditionType: 'ITEM_QTY',
          minQty: 1,
          resultType: 'ITEM_DISCOUNT',
          formula: '10.00',
          condition: POSPromotionTargets(scope: 'ALL'),
          result: POSPromotionTargets(scope: 'ALL'),
        ),
      );
      final got = evaluatePromotions(const [line], [rule], taxInclusive: false);
      expect(got.lines.single.formula, '10');
      expect(rule.formula, '10.00');
    });
  });

  group('promoRuleFromSync', () {
    test('copies every field and turns the id lists into sets', () {
      final r = promoRuleFromSync(
        const POSPromotionRule(
          id: 'R1',
          code: 'PRM-1',
          name: 'Promo',
          priority: 3,
          isStackable: true,
          allowOtherDiscounts: true,
          isManual: true,
          conditionType: 'OTHER',
          minQty: 2,
          minAmount: 50000,
          isMultiple: true,
          resultType: 'TRANSACTION_DISCOUNT',
          formula: '#5000',
          maxDiscountedQty: 1,
          condition: POSPromotionTargets(
            scope: 'SELECTED',
            products: ['a', 'b'],
            exBrands: ['x'],
          ),
          result: POSPromotionTargets(
            scope: 'SELECTED',
            categories: ['c1', 'c2'],
          ),
        ),
      );
      expect(r.id, 'R1');
      expect(r.code, 'PRM-1');
      expect(r.name, 'Promo');
      expect(r.priority, 3);
      expect(r.isStackable, isTrue);
      expect(r.allowOtherDiscounts, isTrue);
      expect(r.isManual, isTrue);
      expect(r.conditionType, 'OTHER');
      expect(r.minQty, 2);
      expect(r.minAmount, 50000);
      expect(r.isMultiple, isTrue);
      expect(r.resultType, 'TRANSACTION_DISCOUNT');
      expect(r.formula, '#5000');
      expect(r.maxDiscountedQty, 1);
      expect(r.condition.scope, 'SELECTED');
      expect(r.condition.products, {'a', 'b'});
      expect(r.condition.exBrands, {'x'});
      expect(r.result.categories, {'c1', 'c2'});
      expect(r.result.products, isEmpty);
    });
  });

  group('promoScheduleFromSync', () {
    test('reads null dates and hours as no limit', () {
      final s = promoScheduleFromSync(openSchedule);
      expect(s.startAt, '');
      expect(s.endAt, '');
      expect(s.timeFrom, '');
      expect(s.timeTo, '');
      expect(s.daysOfWeek, isEmpty);
      expect(s.monthDayRanges, isEmpty);
      expect(s.channelPos, isTrue);
      expect(s.channelSales, isTrue);
      expect(s.salesChannelIds, isEmpty);
    });

    test(
        'reads an absent channel list, as an older server sends it, as every channel',
        () {
      expect(promoScheduleFromSync(openSchedule).salesChannelIds, isEmpty);
      final s = promoScheduleFromSync(
        openSchedule.copyWith(salesChannelIds: const ['ch2', 'ch1']),
      );
      expect(s.salesChannelIds, ['ch2', 'ch1']);
    });
  });

  // The same table as TestPromoScheduleMatches_SalesChannel in promotion_engine_test.go and
  // SALES_CHANNEL_CASES in promotion-engine.test.ts. "direct" stands for the company's Langsung:
  // the caller resolves an empty or switched-off channel to it, so the engine only compares ids
  // and an empty transaction channel never matches a list.
  group('promoScheduleMatches: sales channel', () {
    const salesChannelCases = <({
      String name,
      String channel,
      List<String> channelIds,
      String salesChannelId,
      bool match,
      bool salesOff,
    })>[
      (
        name: 'no channel list applies on every channel',
        channel: 'POS',
        channelIds: [],
        salesChannelId: 'online',
        match: true,
        salesOff: false,
      ),
      (
        name: 'no channel list applies on Langsung',
        channel: 'SALES',
        channelIds: [],
        salesChannelId: 'direct',
        match: true,
        salesOff: false,
      ),
      (
        name: 'no channel list applies to a caller that sends no channel',
        channel: 'POS',
        channelIds: [],
        salesChannelId: '',
        match: true,
        salesOff: false,
      ),
      (
        name: 'a listed channel at the cashier',
        channel: 'POS',
        channelIds: ['online', 'grab'],
        salesChannelId: 'grab',
        match: true,
        salesOff: false,
      ),
      (
        name: 'a listed channel on a sales document',
        channel: 'SALES',
        channelIds: ['online'],
        salesChannelId: 'online',
        match: true,
        salesOff: false,
      ),
      (
        name: 'a channel outside the list',
        channel: 'POS',
        channelIds: ['online'],
        salesChannelId: 'direct',
        match: false,
        salesOff: false,
      ),
      (
        name: 'Langsung in the list',
        channel: 'SALES',
        channelIds: ['direct', 'online'],
        salesChannelId: 'direct',
        match: true,
        salesOff: false,
      ),
      (
        name: 'an empty transaction channel never matches a list',
        channel: 'POS',
        channelIds: ['online'],
        salesChannelId: '',
        match: false,
        salesOff: false,
      ),
      (
        name: 'the old channel still has to hold',
        channel: 'SALES',
        channelIds: ['online'],
        salesChannelId: 'online',
        match: false,
        salesOff: true,
      ),
    ];
    test('has the 9 cases of the source table', () {
      expect(salesChannelCases, hasLength(9));
    });
    for (final c in salesChannelCases) {
      test(c.name, () {
        final s = promoScheduleFromSync(
          openSchedule.copyWith(
            channelSales: !c.salesOff,
            salesChannelIds: c.channelIds,
          ),
        );
        expect(
          promoScheduleMatches(
            s,
            date: '2026-12-13',
            clock: '',
            channel: c.channel,
            branchId: 'b1',
            outletId: '',
            salesChannelId: c.salesChannelId,
          ),
          c.match,
        );
      });
    }
  });

  group('promoScheduleMatches', () {
    final open = promoScheduleFromSync(openSchedule);
    bool matches(
      PromoSchedule s,
      String date, {
      String clock = '',
      String channel = 'SALES',
    }) =>
        promoScheduleMatches(
          s,
          date: date,
          clock: clock,
          channel: channel,
          branchId: 'b1',
          outletId: '',
          salesChannelId: '',
        );

    test('refuses a date that is not a real day', () {
      expect(matches(open, '2026-02-30'), isFalse);
      expect(matches(open, '2026-13-01'), isFalse);
      expect(matches(open, '2026-1-01'), isFalse);
      expect(matches(open, '2026-12-08 '), isFalse);
      expect(matches(open, '2028-02-29'), isTrue);
    });

    test('refuses an unknown channel', () {
      expect(matches(open, '2026-12-08', channel: 'WEB'), isFalse);
    });

    test('compares a stored end date that carries a time by its day', () {
      final s = promoScheduleFromSync(
        openSchedule.copyWith(endAt: '2026-12-08T23:59:59+07:00'),
      );
      expect(matches(s, '2026-12-08'), isTrue);
      expect(matches(s, '2026-12-09'), isFalse);
    });

    test('reads a one-digit hour and refuses an unreadable clock', () {
      final s = promoScheduleFromSync(
        openSchedule.copyWith(timeFrom: '09:00', timeTo: '10:00'),
      );
      bool at(String clock) =>
          matches(s, '2026-12-08', clock: clock, channel: 'POS');
      expect(at('9:30'), isTrue);
      expect(at('09:30:00.5'), isTrue);
      expect(at('24:00'), isFalse);
      expect(at('09:3'), isFalse);
      expect(at('pagi'), isFalse);
    });

    test('treats an unreadable hour limit as no limit', () {
      final s = promoScheduleFromSync(
        openSchedule.copyWith(timeFrom: 'x', timeTo: ''),
      );
      expect(matches(s, '2026-12-08'), isTrue);
    });

    test('stops a day range at the end of a 31-day month only at the 31st', () {
      final s = promoScheduleFromSync(
        openSchedule.copyWith(
          monthDayRanges: const [POSPromotionMonthDayRange(from: 25, to: 40)],
        ),
      );
      expect(matches(s, '2026-12-31'), isTrue);
      expect(matches(s, '2026-11-30'), isTrue);
    });
  });
}
