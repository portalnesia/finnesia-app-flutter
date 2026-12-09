/*
 * Copyright (c) Portalnesia - All Rights Reserved
 * Unauthorized copying of this file, via any medium is strictly prohibited
 * Proprietary and confidential
 * Written by Putu Aditya <aditya@portalnesia.com>
 */

import 'dart:convert';

import 'package:pn_types/src/pos_promotion.dart';
import 'package:test/test.dart';

Map<String, dynamic> decode(String json) =>
    jsonDecode(json) as Map<String, dynamic>;

void main() {
  group('POSPromotionSyncResponse', () {
    test('reads a full payload as the server sends it', () {
      final r = POSPromotionSyncResponse.fromJson(
        decode('''
{"enabled":true,"synced_at":"2026-12-09T03:00:00Z","branch_id":"b1","outlet_id":"o1",
 "promotions":[{"id":"p1","code":"KOPI","name":"Kopi 10%","priority":2,"is_stackable":true,
  "allow_other_discounts":false,"is_manual":false,"condition_type":"ITEM_QTY",
  "condition_note":null,"min_qty":2,"min_amount":0,"is_multiple":true,
  "result_type":"ITEM_DISCOUNT","formula":"10","max_discounted_qty":1,
  "condition":{"scope":"SELECTED","products":["kopi"],"categories":[],"brands":[],
   "ex_products":[],"ex_categories":[],"ex_brands":[]},
  "result":{"scope":"ALL","products":[],"categories":["c1"],"brands":[],
   "ex_products":["x"],"ex_categories":[],"ex_brands":["br"]},
  "schedule":{"start_at":"2026-12-01","end_at":null,"days_of_week":[1,5],
   "month_day_ranges":[{"from":1,"to":10}],"time_from":"08:00","time_to":null,
   "channel_pos":true,"channel_sales":false,"branch_ids":["b1"],"outlet_ids":[]}}]}
'''),
      );
      expect(r.enabled, isTrue);
      expect(r.outletId, 'o1');
      final p = r.promotions.single;
      expect(p.priority, 2);
      expect(p.isStackable, isTrue);
      expect(p.minQty, 2);
      expect(p.maxDiscountedQty, 1);
      expect(p.conditionNote, isNull);
      expect(p.condition.products, ['kopi']);
      expect(p.result.exProducts, ['x']);
      expect(p.result.exBrands, ['br']);
      expect(p.schedule.startAt, '2026-12-01');
      expect(p.schedule.endAt, isNull);
      expect(p.schedule.daysOfWeek, [1, 5]);
      expect(p.schedule.monthDayRanges.single.to, 10);
      expect(p.schedule.timeFrom, '08:00');
      expect(p.schedule.channelPos, isTrue);
      expect(p.schedule.branchIds, ['b1']);
    });

    test('reads a field the payload leaves out as its zero value', () {
      // The shared fixture leaves out every field that is zero, and so may an older server.
      final p = POSPromotionRule.fromJson(decode('{"id":"p1"}'));
      expect(p.code, '');
      expect(p.priority, 0);
      expect(p.isManual, isFalse);
      expect(p.minAmount, 0);
      expect(p.formula, '');
      expect(p.condition.scope, '');
      expect(p.condition.categories, isEmpty);
      expect(p.schedule.channelPos, isFalse);
      expect(p.schedule.daysOfWeek, isEmpty);
    });

    test('reads a disabled add-on as an empty list', () {
      final r = POSPromotionSyncResponse.fromJson(
        decode(
          '{"enabled":false,"synced_at":"","branch_id":"","outlet_id":""}',
        ),
      );
      expect(r.enabled, isFalse);
      expect(r.promotions, isEmpty);
    });

    test('round-trips through toJson, so the cache reads back what it wrote', () {
      final r = POSPromotionSyncResponse.fromJson(
        decode(
          '{"enabled":true,"synced_at":"t","branch_id":"b","outlet_id":"o",'
          '"promotions":[{"id":"p","min_amount":50000.5,"schedule":{"channel_pos":true}}]}',
        ),
      );
      final back = POSPromotionSyncResponse.fromJson(
        decode(jsonEncode(r.toJson())),
      );
      expect(back, r);
    });
  });

  // Review 8: the web reads a missing flag as "takes other discounts" (`!== false` in
  // pos-promotion.ts); an older server that never sends it must not lock every line.
  test('a rule without allow_other_discounts takes other discounts', () {
    final rule = POSPromotionRule.fromJson(
      decode('{"id":"p1","name":"Hemat","formula":"10"}'),
    );
    expect(rule.allowOtherDiscounts, isTrue);
  });

  group('POSPriceAdjustmentSyncResponse', () {
    test('reads price and discount rows, null tiers kept as null', () {
      final r = POSPriceAdjustmentSyncResponse.fromJson(
        decode('''
{"enabled":true,"synced_at":"t","branch_id":"b1","general_category_id":"umum",
 "sales_categories":[{"id":"umum","name":"Umum"},{"id":"vip","name":"VIP"}],
 "price_rows":[{"category_id":"vip","adjustment_id":"a1","number":"ADJ-1",
  "effective_date":"2026-12-01","created_at":"2026-12-01T01:02:03.456789Z",
  "product_id":"kopi","min_qty":null,"price":9000,"min_price":null,"discount_formula":null}],
 "discount_rows":[{"category_id":"vip","adjustment_id":"a2","number":"ADJ-2",
  "effective_date":"2026-12-02","created_at":"2026-12-02T00:00:00Z",
  "product_id":"kopi","min_qty":10,"price":null,"min_price":null,"discount_formula":"5"}]}
'''),
      );
      expect(r.generalCategoryId, 'umum');
      expect(r.salesCategories.last.name, 'VIP');
      final price = r.priceRows.single;
      expect(price.minQty, isNull);
      expect(price.price, 9000);
      expect(price.createdAt, '2026-12-01T01:02:03.456789Z');
      final discount = r.discountRows.single;
      expect(discount.minQty, 10);
      expect(discount.discountFormula, '5');
    });

    test('reads a disabled add-on as empty lists', () {
      final r = POSPriceAdjustmentSyncResponse.fromJson(
        decode(
          '{"enabled":false,"synced_at":"","branch_id":"","general_category_id":""}',
        ),
      );
      expect(r.priceRows, isEmpty);
      expect(r.discountRows, isEmpty);
      expect(r.salesCategories, isEmpty);
    });
  });

  group('POSDiscountOverride', () {
    test('writes the wire kind and leaves out what is not set', () {
      const o = POSDiscountOverride(
        kind: POSDiscountOverrideKind.promotion,
        promotionId: 'p1',
        before: '10',
      );
      expect(o.toJson(), {
        'kind': 'PROMOTION',
        'line_no': null,
        'promotion_id': 'p1',
        'before': '10',
        'after': null,
      });
    });

    test('reads INITIAL_DISCOUNT with a line number', () {
      final o = POSDiscountOverride.fromJson(
        decode(
          '{"kind":"INITIAL_DISCOUNT","line_no":2,"before":"5","after":null}',
        ),
      );
      expect(o.kind, POSDiscountOverrideKind.initialDiscount);
      expect(o.lineNo, 2);
      expect(o.after, isNull);
    });
  });

  group('POSInitialDiscountSource', () {
    test('reads and writes the wire value', () {
      for (final s in POSInitialDiscountSource.values) {
        expect(POSInitialDiscountSource.tryParse(s.wire), s);
      }
      expect(POSInitialDiscountSource.tryParse('OTHER'), isNull);
    });
  });
}
