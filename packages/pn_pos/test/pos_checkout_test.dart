/*
 * Copyright (c) Portalnesia - All Rights Reserved
 * Unauthorized copying of this file, via any medium is strictly prohibited
 * Proprietary and confidential
 * Written by Putu Aditya <aditya@portalnesia.com>
 */

import 'dart:convert';

import 'package:pn_pos/src/pos_cart.dart';
import 'package:pn_pos/src/pos_checkout.dart';
import 'package:pn_pos/src/pos_serial.dart';
import 'package:pn_types/src/pos_promotion.dart';
import 'package:pn_types/src/pos.dart';
import 'package:pn_types/src/pos_serial.dart';
import 'package:pn_types/src/product.dart';
import 'package:test/test.dart';

// The module has no monorepo counterpart. The cases after `// New` cover what an earlier
// suite never asserted.

const product = Product(
  id: 'prod_1',
  name: 'Kopi Susu',
  unitId: 'unit_1',
  sellPrice: 18000,
  type: ProductType.inventory,
);

const line = CartLine(id: 'line_1', product: product, qty: 2);

const cash = POSTenderDTO(method: 'CASH', amount: 36000);

/// A draft that would post successfully, so each test changes one thing.
POSCheckoutDTO build({
  String? shiftId = 'shift_1',
  String customerId = '',
  String notes = '',
  String tableNumber = '',
  String queueNumber = '',
  num discountAmount = 0,
  num discountPercent = 0,
  List<CartLine> lines = const [line],
  String salesChannelId = '',
  String? salesId,
  bool salesCommission = false,
  String? activityItemId,
  List<String> removedChargeIds = const [],
}) =>
    buildCheckoutPayload(
      shiftId: shiftId,
      outletId: 'out_1',
      customerId: customerId,
      notes: notes,
      tableNumber: tableNumber,
      queueNumber: queueNumber,
      discountAmount: discountAmount,
      discountPercent: discountPercent,
      transactionDate: '2026-09-18',
      lines: lines,
      payments: const [cash],
      salesChannelId: salesChannelId,
      salesId: salesId,
      salesCommission: salesCommission,
      activityItemId: activityItemId,
      removedChargeIds: removedChargeIds,
    );

POSCheckoutDTO buildWithTaxSettings({
  required Product product,
  required POSPreferences preferences,
}) =>
    buildCheckoutPayload(
      shiftId: 'shift_1',
      outletId: 'out_1',
      customerId: '',
      notes: '',
      tableNumber: '',
      queueNumber: '',
      discountAmount: 0,
      transactionDate: '2026-09-18',
      lines: [CartLine(id: 'tax_line', product: product, qty: 1)],
      payments: const [cash],
      preferences: preferences,
    );

void main() {
  group('buildCheckoutPayload', () {
    test('maps each cart line to an API item at the price on the product', () {
      expect(build().items, const [
        POSCheckoutItemDTO(
          productId: 'prod_1',
          unitId: 'unit_1',
          quantity: 2,
          price: 18000,
        ),
      ]);
    });

    test('carries the line discount through, whichever kind it is', () {
      final items = build(
        lines: const [
          CartLine(id: 'line_1', product: product, qty: 1, discountPercent: 10),
          CartLine(
            id: 'line_2',
            product: product,
            qty: 1,
            discountAmount: 2000,
          ),
        ],
      ).items;

      expect(items[0].discountPercent, 10);
      expect(items[0].discountAmount, isNull);
      expect(items[1].discountAmount, 2000);
      expect(items[1].discountPercent, isNull);
    });

    // Oracle: pos-transaction-detail.test.ts "sends the item with the checkout only while one is
    // on the sale".
    test('sends the activity item only while one is on the sale', () {
      expect(
        build(activityItemId: 'ai_1').toJson()['activity_item_id'],
        'ai_1',
      );
      for (final none in [null, '']) {
        expect(
          build(activityItemId: none).toJson().containsKey('activity_item_id'),
          isFalse,
        );
      }
    });

    test('sends the removed visit charges only when there are any', () {
      expect(
        build(removedChargeIds: ['ch_1']).toJson()['removed_charge_ids'],
        ['ch_1'],
      );
      expect(build().toJson().containsKey('removed_charge_ids'), isFalse);
    });

    test('sends the sales channel only when the cart has one', () {
      // '' is customer pricing off or a sync without channels: the server then takes the
      // outlet's default, as for a device from before channels.
      final none = build();
      expect(none.salesChannelId, isNull);
      expect(none.toJson().containsKey('sales_channel_id'), isFalse);
      final picked = build(salesChannelId: 'ch_x');
      expect(picked.salesChannelId, 'ch_x');
      expect(picked.toJson()['sales_channel_id'], 'ch_x');
    });

    test('leaves the shift out when the company runs without shifts', () {
      expect(build(shiftId: null).shiftId, isNull);
    });

    test('never sends an empty string where the API expects an id or a number',
        () {
      // An empty string is not "absent" to the server: it is a customer id that does not
      // exist, and a checkout that fails validation after the cashier pressed Pay.
      final p = build();

      expect(p.customerId, isNull);
      expect(p.discountAmount, isNull);
      expect(p.notes, isNull);
      expect(p.tableNumber, isNull);
      expect(p.queueNumber, isNull);
    });

    test('trims the optional text fields and drops the ones left blank', () {
      final p = build(
        customerId: 'cust_1',
        notes: '  take away  ',
        tableNumber: '   ',
        queueNumber: ' 12 ',
      );

      expect(p.customerId, 'cust_1');
      expect(p.notes, 'take away');
      expect(p.tableNumber, isNull);
      expect(p.queueNumber, '12');
    });

    test(
        'keeps the outlet and the date the till worked out, and passes the tenders on',
        () {
      final p = build(discountAmount: 5000);

      expect(p.outletId, 'out_1');
      expect(p.transactionDate, '2026-09-18');
      expect(p.discountAmount, 5000);
      expect(p.payments, const [cash]);
    });

    test(
        'sends an empty item list for an empty cart rather than inventing a line',
        () {
      // The server refuses a checkout with no items, and that refusal belongs to the
      // cashier as a disabled Pay button, not as a line the builder made up.
      expect(build(lines: const []).items, isEmpty);
    });

    // New: the JavaScript semantics the oracle never asserted (`patterns.md` §1.1).

    test('treats an empty shift id as no shift, the way `"" || undefined` does',
        () {
      expect(build(shiftId: '').shiftId, isNull);
    });

    test('reads a product with no price as zero, not as an error', () {
      // `line.product.sell_price ?? 0` in the source: the type says required, the till
      // has always treated it as possibly absent.
      const free = Product(id: 'p2', name: 'Bonus', unitId: 'u2');

      final item = build(
        lines: const [CartLine(id: 'l', product: free, qty: 1)],
      ).items.single;

      expect(item.price, 0);
    });

    test('drops a bill discount that is NaN, as JavaScript does (NaN is falsy)',
        () {
      expect(build(discountAmount: double.nan).discountAmount, isNull);
    });

    test(
        'does not trim the customer id, which the source only tests for emptiness',
        () {
      // `draft.customerId || undefined`: `'  '` is truthy in JavaScript and is sent as it
      // is. Preserved because the oracle defines the behaviour (`cross-repo.md` §4); the
      // picker only ever supplies a real id, so this is not reachable from the till.
      expect(build(customerId: '  ').customerId, '  ');
    });

    test('leaves the client_ref to the checkout service', () {
      // Not in the source, and not this function's to choose: `CheckoutService` makes one per
      // basket, because the server returns whatever sale it already has under a ref
      // without comparing contents.
      expect(build().clientRef, isNull);
    });

    test('sends the product tax id only when tax is enabled', () {
      const taxedProduct = Product(
        id: 'p_tax',
        name: 'Kopi',
        unitId: 'u1',
        sellPrice: 10000,
        taxId: 'tax_1',
        tax: ProductTax(id: 'tax_1', rate: 11),
      );

      final enabled = buildWithTaxSettings(
        product: taxedProduct,
        preferences:
            const POSPreferences(requireShift: false, taxEnabled: true),
      );
      final disabled = buildWithTaxSettings(
        product: taxedProduct,
        preferences: const POSPreferences(requireShift: false),
      );

      expect(enabled.items.single.taxId, 'tax_1');
      expect(disabled.items.single.taxId, isNull);
    });

    test('writes a payload with no null keys, ready to post as it is', () {
      expect(
        build().toJson().keys,
        unorderedEquals([
          'outlet_id',
          'transaction_date',
          'items',
          'payments',
          'shift_id',
        ]),
      );
    });

    // Oracle: pos-cart-page.test.tsx 3 judul checkout @ 7b014eb6
    // ("sends no sales_id without a salesperson on the bill", "the add-on off sends no salesperson",
    // dan judul sales nota+baris).
    test('sends the bill salesperson and a line salesperson', () {
      final p = build(
        salesId: 'sls_a',
        salesCommission: true,
        lines: const [
          CartLine(
            id: 'line_1',
            product: product,
            qty: 1,
            salesId: 'sls_b',
            salesName: 'Bayu',
          ),
          CartLine(id: 'line_2', product: product, qty: 1),
        ],
      );
      expect(p.salesId, 'sls_a');
      expect(p.toJson()['sales_id'], 'sls_a');
      final items = p.toJson()['items']! as List;
      expect((items[0] as Map)['sales_id'], 'sls_b');
      // The line that names no one posts no key: the server books it to the bill's salesperson.
      expect((items[1] as Map).containsKey('sales_id'), isFalse);
    });

    test('sends no sales_id without a salesperson on the bill', () {
      final p = build(salesCommission: true);
      expect(p.salesId, isNull);
      expect(p.toJson().containsKey('sales_id'), isFalse);
      expect(p.items.single.toJson().containsKey('sales_id'), isFalse);
    });

    test('the add-on off sends no salesperson', () {
      final p = build(
        salesId: 'sls_a',
        salesCommission: false,
        lines: const [
          CartLine(
            id: 'line_1',
            product: product,
            qty: 1,
            salesId: 'sls_b',
          ),
        ],
      );
      expect(p.salesId, isNull);
      expect(p.toJson().containsKey('sales_id'), isFalse);
      expect(p.items.any((i) => i.toJson().containsKey('sales_id')), isFalse);
    });
  });

  group('buildCheckoutPayload notes and percent discount', () {
    test('carries the line note, trimmed by the cart, and none when absent',
        () {
      final items = build(
        lines: const [
          CartLine(id: 'line_1', product: product, qty: 1, note: 'tidak pedas'),
          line,
        ],
      ).items;

      expect(items[0].note, 'tidak pedas');
      expect(items[1].note, isNull);
      expect(items[1].toJson().containsKey('note'), isFalse);
    });

    test('a percent goes as the percent and sends no amount', () {
      final p = build(discountAmount: 3482, discountPercent: 10);

      expect(p.discountPercent, 10);
      expect(p.discountAmount, isNull);
    });

    test('a flat amount goes as the amount and sends no percent', () {
      final p = build(discountAmount: 5000);

      expect(p.discountAmount, 5000);
      expect(p.discountPercent, isNull);
    });

    test('a zero or NaN percent is absent, like a zero amount', () {
      expect(build(discountPercent: 0).discountPercent, isNull);
      expect(build(discountPercent: double.nan).discountPercent, isNull);
    });
  });

  group('buildCheckoutPayload promotions', () {
    test('sends a priced or promoted line by its parts', () {
      final promoted = line.copyWith(
        unitPrice: 9000,
        discountFormula: '10+5',
        promotions: const [
          AppliedLinePromo(
            promotionId: 'prm_1',
            name: 'Promo',
            formula: '10',
            sequence: 1,
            discountAmount: 900,
            allowOtherDiscounts: true,
          ),
        ],
        initialDiscount: const LineInitialDiscount(
          formula: '5',
          source: POSInitialDiscountSource.product,
          label: '',
        ),
      );
      final item = build(lines: [promoted]).items.single;
      expect(item.price, 9000);
      expect(item.discountFormula, '10+5');
      expect(item.manualDiscountFormula, '5');
      expect(item.promotions, const [
        POSAppliedPromotionInput(promotionId: 'prm_1', formula: '10'),
      ]);
      expect(item.excludesHeaderDiscount, isFalse);
    });

    test('carries the transaction promotions and the override log', () {
      final dto = buildCheckoutPayload(
        shiftId: 'shift_1',
        outletId: 'out_1',
        customerId: '',
        notes: '',
        tableNumber: '',
        queueNumber: '',
        discountAmount: 0,
        transactionDate: '2026-09-18',
        lines: const [line],
        payments: const [cash],
        transactionPromotions: const [
          AppliedTransactionPromo(
            promotionId: 'prm_t',
            name: 'T',
            formula: '5',
            sequence: 1,
            discountAmount: 500,
          ),
        ],
        discountOverrides: const [
          CartDiscountOverride(
            kind: POSDiscountOverrideKind.initialDiscount,
            lineId: 'gone',
            before: '5',
          ),
          CartDiscountOverride(
            kind: POSDiscountOverrideKind.promotion,
            promotionId: 'prm_x',
            before: '10',
          ),
        ],
      );
      expect(dto.promotions, const [
        POSAppliedPromotionInput(
          promotionId: 'prm_t',
          formula: '5',
          amount: 500,
        ),
      ]);
      expect(dto.discountOverrides, const [
        POSDiscountOverride(
          kind: POSDiscountOverrideKind.promotion,
          promotionId: 'prm_x',
          before: '10',
        ),
      ]);
    });

    // The server posts what the till took off with a transaction promotion (the engine leaves out
    // items holding a promotion that combines with no other), so the sale matches the receipt.
    // A line promotion sends no amount: the server works it out from the formula.
    test(
        'sends what each transaction promotion took off as its amount, and no amount on a line promotion',
        () {
      final promoted = line.copyWith(
        promotions: const [
          AppliedLinePromo(
            promotionId: 'prm_1',
            name: 'Promo',
            formula: '100',
            sequence: 1,
            discountAmount: 36000,
            allowOtherDiscounts: true,
          ),
        ],
      );
      final dto = buildCheckoutPayload(
        shiftId: 'shift_1',
        outletId: 'out_1',
        customerId: '',
        notes: '',
        tableNumber: '',
        queueNumber: '',
        discountAmount: 0,
        transactionDate: '2026-12-13',
        lines: [promoted],
        payments: const [cash],
        transactionPromotions: const [
          AppliedTransactionPromo(
            promotionId: 'prm_t',
            name: 'T',
            formula: '5',
            sequence: 1,
            discountAmount: 1250.5,
          ),
          AppliedTransactionPromo(
            promotionId: 'prm_u',
            name: 'U',
            formula: '#100000',
            sequence: 2,
            discountAmount: 0,
          ),
        ],
      );
      final json = jsonDecode(jsonEncode(dto.toJson())) as Map<String, Object?>;
      expect(json['promotions'], [
        {'promotion_id': 'prm_t', 'formula': '5', 'amount': 1250.5},
        {'promotion_id': 'prm_u', 'formula': '#100000', 'amount': 0},
      ]);
      final item = (json['items']! as List).single as Map<String, Object?>;
      expect(item['promotions'], [
        {'promotion_id': 'prm_1', 'formula': '100'},
      ]);
    });

    test('adds no promotion keys to a sale without promotions', () {
      final json = build().toJson();
      expect(json.containsKey('promotions'), isFalse);
      expect(json.containsKey('discount_overrides'), isFalse);
    });
  });

  // Nomor seri (Tahap 5). A sale without numbered goods must post byte for byte what it posted
  // before numbers existed: [goldenCheckout] is the JSON this function produced on the commit
  // before them (captured by running it, not written by hand).
  group('serial numbers', () {
    test('a sale without numbered goods posts exactly what it posted before',
        () {
      expect(jsonEncode(goldenBuild().toJson()), goldenCheckout);
      expect(jsonEncode(goldenBuild(serials: false).toJson()), goldenCheckout);
    });

    test('a numbered line sends its numbers, an empty list when it has none',
        () {
      final phone = product.copyWith(
        id: 'prod_phone',
        serialTracking: SerialTracking.unique,
      );
      final payload = build(
        lines: [
          CartLine(
            id: 'l1',
            product: phone,
            qty: 2,
            serials: const [CartSerial(number: 'A1', quantity: 1)],
          ),
          CartLine(id: 'l2', product: phone.copyWith(id: 'prod_2'), qty: 1),
          line,
        ],
      ).toJson();
      final items = payload['items']! as List;
      expect((items[0] as Map)['serial_numbers'], [
        {'number': 'A1'},
      ]);
      expect((items[1] as Map)['serial_numbers'], isEmpty);
      expect((items[2] as Map).containsKey('serial_numbers'), isFalse);
      expect(payload.containsKey('from_queue'), isFalse);
    });

    test('the add-on off sends no numbers at all', () {
      final payload = buildCheckoutPayload(
        shiftId: 'shift_1',
        outletId: 'out_1',
        customerId: '',
        notes: '',
        tableNumber: '',
        queueNumber: '',
        discountAmount: 0,
        transactionDate: '2026-09-18',
        lines: [
          CartLine(
            id: 'l1',
            product: product.copyWith(serialTracking: SerialTracking.unique),
            qty: 1,
            serials: const [CartSerial(number: 'A1', quantity: 1)],
          ),
        ],
        payments: const [cash],
        serials: false,
      ).toJson();
      expect(
        ((payload['items']! as List).single as Map)
            .containsKey('serial_numbers'),
        isFalse,
      );
    });
  });
}

const _plain = Product(
  id: 'p1',
  name: 'Kopi',
  unitId: 'u1',
  sellPrice: 18000,
  type: ProductType.inventory,
);
const _taxed = Product(
  id: 'p2',
  name: 'Teh',
  unitId: 'u1',
  sellPrice: 10000,
  taxId: 'tax_1',
  tax: ProductTax(id: 'tax_1', rate: 11),
);

/// Plain, noted and taxed, percent, flat, formula, and priced-with-a-starting-discount lines: every
/// shape a checkout item had before numbers.
const goldenLines = [
  CartLine(id: 'l1', product: _plain, qty: 2),
  CartLine(
    id: 'l2',
    product: _taxed,
    qty: 1,
    note: 'tidak manis',
    discountPercent: 10,
  ),
  CartLine(id: 'l3', product: _plain, qty: 3, discountAmount: 1500),
  CartLine(id: 'l4', product: _taxed, qty: 1, discountFormula: '10+5'),
  CartLine(
    id: 'l5',
    product: _plain,
    qty: 1,
    unitPrice: 17000,
    initialDiscount: LineInitialDiscount(
      formula: '5',
      source: POSInitialDiscountSource.product,
      label: '',
    ),
    discountFormula: '5',
  ),
];

POSCheckoutDTO goldenBuild({bool serials = true}) => buildCheckoutPayload(
      shiftId: 'shift_1',
      outletId: 'out_1',
      customerId: 'cus_1',
      notes: 'memo',
      tableNumber: '4',
      queueNumber: '7',
      discountAmount: 2000,
      transactionDate: '2026-12-12',
      lines: goldenLines,
      payments: const [
        POSTenderDTO(method: 'CASH', amount: 100000),
      ],
      preferences: const POSPreferences(requireShift: true, taxEnabled: true),
      serials: serials,
    );

const goldenCheckout =
    '{"outlet_id":"out_1","transaction_date":"2026-12-12","items":[{"product_id":"p1","unit_id":"u1","quantity":2,"price":18000},{"product_id":"p2","unit_id":"u1","quantity":1,"price":10000,"tax_id":"tax_1","discount_percent":10,"note":"tidak manis"},{"product_id":"p1","unit_id":"u1","quantity":3,"price":18000,"discount_amount":1500},{"product_id":"p2","unit_id":"u1","quantity":1,"price":10000,"tax_id":"tax_1","discount_formula":"10+5"},{"product_id":"p1","unit_id":"u1","quantity":1,"price":17000,"discount_formula":"5","manual_discount_formula":"5","initial_discount_formula":"5","initial_discount_source":"PRODUCT","excludes_header_discount":false}],"payments":[{"method":"CASH","amount":100000}],"shift_id":"shift_1","customer_id":"cus_1","discount_amount":2000,"notes":"memo","table_number":"4","queue_number":"7"}';
