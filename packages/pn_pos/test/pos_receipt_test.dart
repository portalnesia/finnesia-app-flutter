/*
 * Copyright (c) Portalnesia - All Rights Reserved
 * Unauthorized copying of this file, via any medium is strictly prohibited
 * Proprietary and confidential
 * Written by Putu Aditya <aditya@portalnesia.com>
 */

import 'dart:convert';

import 'package:pn_pos/src/format.dart';
import 'package:pn_pos/src/pos_bundle_serial.dart';
import 'package:pn_pos/src/pos_cart.dart';
import 'package:pn_pos/src/pos_receipt.dart';
import 'package:pn_pos/src/pos_serial.dart';
import 'package:pn_types/src/addon.dart';
import 'package:pn_types/src/category.dart';
import 'package:pn_types/src/pos.dart';
import 'package:pn_types/src/pos_promotion.dart';
import 'package:pn_types/src/pos_serial.dart';
import 'package:pn_types/src/product.dart';
import 'package:test/test.dart';

import 'mie_cart.dart';
import 'pizza_cart.dart';

// Oracle port of `finnesia-monorepo/apps/web/src/lib/pos-receipt.test.ts`.
// Inputs and expectations are copied unchanged; only the syntax changed
// (describe/it -> group/test, toBe -> equals). 6 cases, plus local edge cases below.

/// Mirrors the source test's `item(over)` builder: every field the receipt reads, with the
/// oracle's own defaults (quantity 1, price 10.000, no discount).
///
/// The source test casts with `as SalesInvoiceItem` because the real type has twenty-odd
/// fields the receipt never touches. The Dart `InvoiceItem` record declares only the fields
/// that are read, so no cast is needed and a caller cannot pass a field this module ignores.
InvoiceItem invoiceItem({
  String id = 'itm_1',
  String? productName,
  String? description,
  num quantity = 1,
  num price = 10000,
  num? discountPercent,
  num? discountAmount,
  num lineSubtotal = 10000,
  num lineTotal = 10000,
  Category? category,
  String? note,
  String? discountFormula,
  String? manualDiscountFormula,
  List<SalesInvoicePromotion>? promotions,
  String? initialDiscountFormula,
  POSInitialDiscountSource? initialDiscountSource,
  String? initialDiscountLabel,
  List<POSSerialAssignment>? serials,
}) =>
    (
      id: id,
      productName: productName,
      description: description,
      quantity: quantity,
      price: price,
      discountPercent: discountPercent,
      discountAmount: discountAmount,
      lineSubtotal: lineSubtotal,
      lineTotal: lineTotal,
      category: category,
      note: note,
      discountFormula: discountFormula,
      manualDiscountFormula: manualDiscountFormula,
      promotions: promotions,
      initialDiscountFormula: initialDiscountFormula,
      initialDiscountSource: initialDiscountSource,
      initialDiscountLabel: initialDiscountLabel,
      serials: serials,
      soldUnit: null,
    );

/// The receipt rows of a sale without add-ons.
List<ReceiptLine> plainReceiptLines({
  required List<InvoiceItem>? invoiceItems,
  required String fallbackName,
}) =>
    posReceiptLines(
      invoiceItems:
          invoiceItems == null ? null : InvoiceItems.plain(invoiceItems),
      fallbackName: fallbackName,
    );

SalesInvoicePromotion trail({
  int sequence = 1,
  String name = 'Promo Kopi',
  num discountAmount = 2000,
  String? invoiceItemId = 'itm_1',
}) =>
    SalesInvoicePromotion(
      id: 'trl_$sequence',
      invoiceItemId: invoiceItemId,
      promotionId: 'prm_$sequence',
      promotionName: name,
      sequence: sequence,
      formula: '10',
      discountAmount: discountAmount,
    );

void main() {
  setUpAll(initializePosNumberFormat);

  // Port of `describe('posReceiptLines - promotions and starting discount')`.
  group('posReceiptLines - promotions and starting discount', () {
    test('names every promotion, in its order, with what it took off', () {
      final line = plainReceiptLines(
        invoiceItems: [
          invoiceItem(
            discountFormula: '10+5',
            promotions: [
              trail(sequence: 2, name: 'B', discountAmount: 1),
              trail(sequence: 1, name: 'A'),
            ],
          ),
        ],
        fallbackName: 'Barang',
      ).single;
      expect(line.discount, 0);
      expect(line.discountDetail, isNull);
      expect(line.discountRows, const [
        ReceiptDiscountRow.promotion(name: 'A', amount: 2000),
        ReceiptDiscountRow.promotion(name: 'B', amount: 1),
      ]);
    });

    test(
        'names the starting discount after the promotions, from what they left',
        () {
      final line = plainReceiptLines(
        invoiceItems: [
          invoiceItem(
            quantity: 2,
            price: 10000,
            discountFormula: '10+5',
            manualDiscountFormula: '5',
            initialDiscountFormula: '5',
            initialDiscountSource: POSInitialDiscountSource.adjustment,
            initialDiscountLabel: 'Grosir',
            promotions: [trail()],
          ),
        ],
        fallbackName: 'Barang',
      ).single;
      expect(line.discountRows, const [
        ReceiptDiscountRow.promotion(name: 'Promo Kopi', amount: 2000),
        ReceiptDiscountRow.initial(
          source: POSInitialDiscountSource.adjustment,
          label: 'Grosir',
          text: '5%',
          amount: 900,
        ),
      ]);
    });

    test('a starting discount alone, in rupiah, is told in words', () {
      final line = plainReceiptLines(
        invoiceItems: [
          invoiceItem(
            discountFormula: '#1000',
            initialDiscountFormula: '#1000',
            initialDiscountSource: POSInitialDiscountSource.customer,
          ),
        ],
        fallbackName: 'Barang',
      ).single;
      expect(line.discountRows, const [
        ReceiptDiscountRow.initial(
          source: POSInitialDiscountSource.customer,
          label: '',
          text: 'Rp 1.000',
          amount: 1000,
        ),
      ]);
    });

    test('counts every unit of a discount per unit', () {
      final line = plainReceiptLines(
        invoiceItems: [
          invoiceItem(
            quantity: 3,
            price: 10000,
            manualDiscountFormula: '@500+@100',
            initialDiscountFormula: '@500',
            initialDiscountSource: POSInitialDiscountSource.adjustment,
            initialDiscountLabel: 'Grosir',
            lineTotal: 28200,
          ),
        ],
        fallbackName: 'Barang',
      ).single;
      expect(line.discountRows, const [
        ReceiptDiscountRow.initial(
          source: POSInitialDiscountSource.adjustment,
          label: 'Grosir',
          text: '@Rp 500',
          amount: 1500,
        ),
        ReceiptDiscountRow.manual(amount: 300),
      ]);
    });

    test('names the cashier step last, with its percent when it is one', () {
      final line = plainReceiptLines(
        invoiceItems: [
          invoiceItem(
            quantity: 2,
            price: 10000,
            discountFormula: '10+5+2',
            manualDiscountFormula: '5+2',
            initialDiscountFormula: '5',
            initialDiscountSource: POSInitialDiscountSource.adjustment,
            initialDiscountLabel: 'Grosir',
            promotions: [trail()],
            lineTotal: 16758,
          ),
        ],
        fallbackName: 'Barang',
      ).single;
      expect(line.discountRows, const [
        ReceiptDiscountRow.promotion(name: 'Promo Kopi', amount: 2000),
        ReceiptDiscountRow.initial(
          source: POSInitialDiscountSource.adjustment,
          label: 'Grosir',
          text: '5%',
          amount: 900,
        ),
        ReceiptDiscountRow.manual(percent: '2', amount: 342),
      ]);
      expect(line.total, 16758);
    });

    test('shows a flat cashier step without a percent', () {
      final line = plainReceiptLines(
        invoiceItems: [
          invoiceItem(
            manualDiscountFormula: '#1000+#500',
            initialDiscountFormula: '#1000',
            initialDiscountSource: POSInitialDiscountSource.customer,
            lineTotal: 8500,
          ),
        ],
        fallbackName: 'Barang',
      ).single;
      expect(line.discountRows, const [
        ReceiptDiscountRow.initial(
          source: POSInitialDiscountSource.customer,
          label: '',
          text: 'Rp 1.000',
          amount: 1000,
        ),
        ReceiptDiscountRow.manual(amount: 500),
      ]);
    });

    test('leaves an exclusive line with its promotion only', () {
      final line = plainReceiptLines(
        invoiceItems: [
          invoiceItem(promotions: [trail(discountAmount: 1000)]),
        ],
        fallbackName: 'Barang',
      ).single;
      expect(line.discountRows, const [
        ReceiptDiscountRow.promotion(name: 'Promo Kopi', amount: 1000),
      ]);
    });

    // A line without promotions keeps manual_discount_formula NULL on the server; the whole
    // formula is in discount_formula, starting with the starting discount's steps.
    test(
        'finds the cashier step in the line formula when no manual part is stored',
        () {
      final line = plainReceiptLines(
        invoiceItems: [
          invoiceItem(
            discountFormula: '5+10',
            initialDiscountFormula: '5',
            initialDiscountSource: POSInitialDiscountSource.customer,
            lineTotal: 8550,
          ),
        ],
        fallbackName: 'Barang',
      ).single;
      expect(line.discountRows, const [
        ReceiptDiscountRow.initial(
          source: POSInitialDiscountSource.customer,
          label: '',
          text: '5%',
          amount: 500,
        ),
        ReceiptDiscountRow.manual(percent: '10', amount: 950),
      ]);
    });

    // With promotions, discount_formula starts with the promotion steps, so it cannot stand in
    // for a missing manual part: reading it would print a promotion twice.
    test(
        'does not read the line formula as the cashier step on a promoted line',
        () {
      final line = plainReceiptLines(
        invoiceItems: [
          invoiceItem(
              discountFormula: '10', promotions: [trail(discountAmount: 1000)]),
        ],
        fallbackName: 'Barang',
      ).single;
      expect(line.discountRows, hasLength(1));
    });

    test('an old-style line has no rows', () {
      final line = plainReceiptLines(
        invoiceItems: [invoiceItem(discountPercent: 10)],
        fallbackName: 'Barang',
      ).single;
      expect(line.discountRows, isNull);
      expect(line.discount, 1000);
    });
  });

  // Port of `describe('posReceiptLines - discount formula')` in `pos-receipt.test.ts`.
  group('posReceiptLines - discount formula', () {
    InvoiceItem withFormula(String? formula,
            {num? discountPercent, num? discountAmount}) =>
        invoiceItem(
          quantity: 3,
          price: 10000,
          discountFormula: formula,
          discountPercent: discountPercent,
          discountAmount: discountAmount,
        );

    test('carries the discount as words in the company number format', () {
      final lines = plainReceiptLines(
        invoiceItems: [withFormula('2.5+#1500')],
        fallbackName: 'Barang',
      );
      expect(lines.single.discountDetail, '2,5% + Rp 1.500');
    });

    test('has no formula for a line without one, old or new', () {
      for (final item in [
        withFormula(null),
        withFormula(''),
        invoiceItem(discountPercent: 10),
      ]) {
        expect(
          plainReceiptLines(invoiceItems: [item], fallbackName: 'Barang')
              .single
              .discountDetail,
          isNull,
        );
      }
    });

    // The server stores the rupiah the formula came to in discount_amount and zero in the
    // percent.
    test('reports the stored amount as the line discount', () {
      final lines = plainReceiptLines(
        invoiceItems: [
          withFormula('2+#500', discountPercent: 0, discountAmount: 1100),
        ],
        fallbackName: 'Barang',
      );
      expect(lines.single.discount, 1100);
    });
  });

  group('posReceiptLines', () {
    test('reads the lines off the invoice, where the server actually puts them',
        () {
      final lines = plainReceiptLines(
        invoiceItems: [
          invoiceItem(productName: 'Kopi Susu'),
        ],
        fallbackName: 'Barang',
      );
      expect(lines, hasLength(1));
      expect(lines[0].name, equals('Kopi Susu'));
    });

    test('never shows an id to the customer when the product is gone', () {
      // The item still carries its product_id; the point is that nothing in the name
      // derivation reaches for it.
      final lines = plainReceiptLines(
        invoiceItems: [invoiceItem()],
        fallbackName: 'Barang',
      );
      expect(lines[0].name, equals('Barang'));
      expect(lines[0].name, isNot(contains('01M1')));
    });

    test('prefers a typed description over the fallback', () {
      final lines = plainReceiptLines(
        invoiceItems: [invoiceItem(description: 'Titipan warung')],
        fallbackName: 'Barang',
      );
      expect(lines[0].name, equals('Titipan warung'));
    });

    test(
        'reports the discount the customer actually got, however it was entered',
        () {
      final byAmount = plainReceiptLines(
        invoiceItems: [
          invoiceItem(
            quantity: 2,
            price: 10000,
            discountAmount: 3000,
            lineSubtotal: 17000,
          ),
        ],
        fallbackName: 'Barang',
      );
      expect(byAmount[0].discount, equals(3000));

      final byPercent = plainReceiptLines(
        invoiceItems: [
          invoiceItem(
            quantity: 2,
            price: 10000,
            discountPercent: 10,
            lineSubtotal: 18000,
          ),
        ],
        fallbackName: 'Barang',
      );
      expect(byPercent[0].discount, equals(2000));
    });

    test('percentage wins over amount when both discounts are set', () {
      final lines = plainReceiptLines(
        invoiceItems: [
          invoiceItem(
            discountPercent: 10,
            discountAmount: 500,
            lineSubtotal: 8500,
          ),
        ],
        fallbackName: 'Barang',
      );

      expect(lines.single.discount, 1000);
    });

    // The right of a receipt line is quantity x printed price, before the discounts under it;
    // [ReceiptLine.total] stays the server's line total, which the sale history reads.
    test('prints quantity x price at the right, the line total kept apart', () {
      final lines = plainReceiptLines(
        invoiceItems: [
          // (a) 2 x 25.000, a 25.000 promotion, 11% added on top.
          invoiceItem(
            quantity: 2,
            price: 25000,
            lineSubtotal: 25000,
            lineTotal: 27750,
            promotions: [trail(discountAmount: 25000)],
          ),
          // (b) 2 x 11.100 with 11% inside the price.
          invoiceItem(
            id: 'itm_2',
            quantity: 2,
            price: 11100,
            lineSubtotal: 20000,
            lineTotal: 22200,
          ),
          // (d) untaxed, the cashier's 10%.
          invoiceItem(
            id: 'itm_3',
            quantity: 2,
            price: 25000,
            discountPercent: 10,
            discountFormula: '10',
            lineSubtotal: 45000,
            lineTotal: 45000,
          ),
        ],
        fallbackName: 'Barang',
      );

      expect(lines.map((l) => l.gross), [50000, 22200, 50000]);
      expect(lines.map((l) => l.total), [27750, 22200, 45000]);
    });

    test('does not treat inclusive tax carved from the line as a discount', () {
      final lines = plainReceiptLines(
        invoiceItems: [
          invoiceItem(lineSubtotal: 10000 / 1.11, lineTotal: 10000),
        ],
        fallbackName: 'Barang',
      );

      expect(lines.single.discount, 0);
    });

    test(
        'never reports a negative discount when tax pushes the line above its base',
        () {
      final lines = plainReceiptLines(
        invoiceItems: [
          invoiceItem(quantity: 1, price: 10000, lineSubtotal: 11000),
        ],
        fallbackName: 'Barang',
      );
      expect(lines[0].discount, equals(0));
    });

    // A sale fetched from the list endpoint carries no invoice relation; the receipt must
    // render empty rather than throw on the way to the printer.
    test('survives a sale with no invoice loaded', () {
      expect(plainReceiptLines(invoiceItems: null, fallbackName: 'Barang'),
          isEmpty);
      expect(plainReceiptLines(invoiceItems: const [], fallbackName: 'Barang'),
          isEmpty);
    });

    // BUKAN dari oracle. The source's chain is `item.product?.name || item.description ||
    // fallbackName`, and JavaScript's `||` treats `''` as absent. Dart's `??` only treats
    // `null` as absent, so a literal port would let an empty product name win and print a
    // **blank line** on the customer's receipt instead of the fallback.
    //
    // Verified against the running source: `product.name = ''` gives `'Barang'` there, and
    // so does `description = ''`. The empty-string case is reachable — a product whose name
    // was cleared in the catalogue, or a description field submitted empty by a form.
    test('treats an empty name as absent, the way JavaScript does', () {
      expect(
        plainReceiptLines(
          invoiceItems: [invoiceItem(productName: '')],
          fallbackName: 'Barang',
        )[0]
            .name,
        equals('Barang'),
      );
      expect(
        plainReceiptLines(
          invoiceItems: [invoiceItem(description: '')],
          fallbackName: 'Barang',
        )[0]
            .name,
        equals('Barang'),
      );
      // A description still wins over the fallback when it has content, and the product
      // name still wins over the description — the chain's order is unchanged.
      expect(
        plainReceiptLines(
          invoiceItems: [
            invoiceItem(productName: 'Kopi', description: 'Titipan'),
          ],
          fallbackName: 'Barang',
        )[0]
            .name,
        equals('Kopi'),
      );
      expect(
        plainReceiptLines(
          invoiceItems: [invoiceItem(description: '   ')],
          fallbackName: 'Barang',
        )[0]
            .name,
        equals('   '),
      );
    });
  });

  group('posReceiptLines notes', () {
    test('carries the line note', () {
      final lines = plainReceiptLines(
        invoiceItems: [invoiceItem(note: 'tidak pedas')],
        fallbackName: 'Barang',
      );
      expect(lines[0].note, equals('tidak pedas'));
    });

    test('leaves the note out for a null or blank note', () {
      final lines = plainReceiptLines(
        invoiceItems: [invoiceItem(), invoiceItem(id: 'itm_2', note: '  ')],
        fallbackName: 'Barang',
      );
      expect(lines[0].note, isNull);
      expect(lines[1].note, isNull);
    });
  });

  group('invoiceItemOf', () {
    test('reads the promotion parts off a recorded line', () {
      final item = invoiceItemOf(
        SalesInvoiceItem(
          id: 'itm_1',
          quantity: 2,
          price: 10000,
          lineSubtotal: 16758,
          lineTotal: 16758,
          discountFormula: '10+5+2',
          manualDiscountFormula: '5+2',
          initialDiscountFormula: '5',
          initialDiscountSource: POSInitialDiscountSource.adjustment,
          initialDiscountLabel: 'Grosir',
          promotions: [trail()],
          product: const SalesInvoiceItemProduct(id: 'p1', name: 'Kopi'),
        ),
      );
      expect(item.productName, 'Kopi');
      expect(item.discountFormula, '10+5+2');
      expect(item.manualDiscountFormula, '5+2');
      expect(item.initialDiscountFormula, '5');
      expect(item.initialDiscountSource, POSInitialDiscountSource.adjustment);
      expect(item.initialDiscountLabel, 'Grosir');
      expect(item.promotions, [trail()]);
    });
  });

  // Port of `describe('cart lines in the receipt shape')`: the cart, an offline receipt and a
  // posted receipt tell discounts the same way.
  group('cartReceiptItem', () {
    const kopi =
        Product(id: 'prd_1', name: 'Kopi', unitId: 'unt_1', sellPrice: 10000);
    List<ReceiptLine> told(CartLine line) => plainReceiptLines(
          invoiceItems: [invoiceItemOf(cartReceiptItem(line))],
          fallbackName: 'Barang',
        );

    test('tells a promoted cart line the same way the posted sale will', () {
      final line = told(
        const CartLine(
          id: 'line_1',
          product: kopi,
          qty: 2,
          discountPercent: 2,
          discountFormula: '10+5+2',
          initialDiscount: LineInitialDiscount(
            formula: '5',
            source: POSInitialDiscountSource.adjustment,
            label: 'Grosir',
          ),
          promotions: [
            AppliedLinePromo(
              promotionId: 'prm_1',
              name: 'Promo Kopi',
              formula: '10',
              sequence: 1,
              discountAmount: 2000,
              allowOtherDiscounts: true,
            ),
          ],
        ),
      ).single;
      expect(line.discountRows, const [
        ReceiptDiscountRow.promotion(name: 'Promo Kopi', amount: 2000),
        ReceiptDiscountRow.initial(
          source: POSInitialDiscountSource.adjustment,
          label: 'Grosir',
          text: '5%',
          amount: 900,
        ),
        ReceiptDiscountRow.manual(percent: '2', amount: 342),
      ]);
      expect(line.total, closeTo(16758, 1e-6));
    });

    test('an exclusive line keeps its promotion and drops the manual part', () {
      final item = cartReceiptItem(
        const CartLine(
          id: 'line_1',
          product: kopi,
          qty: 1,
          discountFormula: '10',
          excludesHeaderDiscount: true,
          initialDiscount: LineInitialDiscount(
            formula: '5',
            source: POSInitialDiscountSource.customer,
            label: '',
          ),
          promotions: [
            AppliedLinePromo(
              promotionId: 'prm_1',
              name: 'Promo Kopi',
              formula: '10',
              sequence: 1,
              discountAmount: 1000,
              allowOtherDiscounts: false,
            ),
          ],
        ),
      );
      expect(item.manualDiscountFormula, isNull);
      expect(item.excludesHeaderDiscount, isTrue);
      expect(item.initialDiscountLabel, isNull);
      expect(item.promotions?.single.invoiceItemId, 'line_1');
    });

    test('keeps an old-style line as before', () {
      final item = cartReceiptItem(
        const CartLine(
          id: 'line_1',
          product: kopi,
          qty: 2,
          discountAmount: 1000,
          unitPrice: 9000,
        ),
      );
      final line = plainReceiptLines(
        invoiceItems: [invoiceItemOf(item)],
        fallbackName: 'Barang',
      ).single;
      expect(line.price, 9000);
      expect(line.discount, 1000);
      expect(line.discountRows, isNull);
      expect(line.total, 17000);
      // Nothing new is written for it, so its queued JSON looks exactly as it did.
      expect(
        item.toJson().keys,
        isNot(anyOf(
          contains('promotions'),
          contains('manual_discount_formula'),
          contains('initial_discount_formula'),
          contains('excludes_header_discount'),
          contains('discount_formula'),
        )),
      );
    });
  });

  group('posReceiptBill', () {
    test(
        'lists the transaction promotions and leaves the cashier bill discount on its own',
        () {
      final bill = posReceiptBill(
        discountAmount: 6500,
        promotionDiscountAmount: 5000,
        promotions: [
          trail(
              invoiceItemId: null, name: 'Belanja 100rb', discountAmount: 5000),
        ],
      );
      expect(bill.promotions, [(name: 'Belanja 100rb', amount: 5000)]);
      expect(bill.manualDiscount, 1500);
    });

    test('reads the promotions in their order and skips a line promotion', () {
      final bill = posReceiptBill(
        discountAmount: 3000,
        promotionDiscountAmount: null,
        promotions: [
          trail(
              sequence: 2,
              invoiceItemId: null,
              name: 'B',
              discountAmount: 1000),
          trail(sequence: 3, name: 'Baris', discountAmount: 999),
          trail(
              sequence: 1, invoiceItemId: null, name: 'A', discountAmount: 500),
        ],
      );
      expect(bill.promotions.map((p) => p.name), ['A', 'B']);
      // Without a stored total the promotions' own amounts are summed.
      expect(bill.manualDiscount, 1500);
    });

    test('reads an old sale as a bill discount alone', () {
      final bill = posReceiptBill(
        discountAmount: 1000,
        promotionDiscountAmount: null,
        promotions: null,
      );
      expect(bill.promotions, isEmpty);
      expect(bill.manualDiscount, 1000);
    });

    test('never reports a negative cashier discount', () {
      final bill = posReceiptBill(
        discountAmount: 0,
        promotionDiscountAmount: 500,
        promotions: [trail(invoiceItemId: null, discountAmount: 500)],
      );
      expect(bill.manualDiscount, 0);
    });
  });

  // Port of `describe('serial numbers on receipt lines')` in `pos-receipt.test.ts`.
  group('serial numbers on receipt lines', () {
    const milk = Product(
      id: 'milk',
      name: 'Susu',
      unitId: 'u',
      sellPrice: 1000,
      serialTracking: SerialTracking.batch,
    );
    const phone = Product(
      id: 'phone',
      name: 'HP',
      unitId: 'u',
      sellPrice: 1000,
      serialTracking: SerialTracking.unique,
    );

    test('carries the numbers a posted line returns', () {
      const numbers = [
        POSSerialAssignment(
          serialNumberId: 's1',
          number: 'A1',
          kind: SerialTracking.unique,
        ),
      ];
      List<ReceiptLine> told(List<POSSerialAssignment>? serials) =>
          plainReceiptLines(
            invoiceItems: [
              invoiceItemOf(SalesInvoiceItem(
                id: 'itm_1',
                quantity: 1,
                price: 10000,
                lineSubtotal: 10000,
                lineTotal: 10000,
                product: const SalesInvoiceItemProduct(id: 'p1', name: 'HP'),
                serialNumbers: serials,
              )),
            ],
            fallbackName: '',
          );
      expect(told(numbers).single.serials, numbers);
      expect(told(null).single.serials, isNull);
      // An empty list prints nothing either, as the source's `length > 0`.
      expect(told(const []).single.serials, isNull);
    });

    test(
        'builds them from the cart for an offline receipt, by the product kind',
        () {
      const line = CartLine(
        id: 'l1',
        product: milk,
        qty: 3,
        serials: [
          CartSerial(
            number: 'LOT-1',
            quantity: 3,
            expiryDate: '2027-01-31',
            serialNumberId: 's9',
          ),
        ],
      );
      expect(cartReceiptItem(line).serialNumbers, const [
        POSSerialAssignment(
          serialNumberId: 's9',
          number: 'LOT-1',
          kind: SerialTracking.batch,
          quantity: 3,
          expiryDate: '2027-01-31',
        ),
      ]);
      final plain = cartReceiptItem(
        line.copyWith(product: milk.copyWith(serialTracking: null)),
      );
      expect(plain.serialNumbers, isNull);
      // Nothing new is written for a line without numbers, so its queued JSON is as before.
      expect(plain.toJson().keys, isNot(contains('serial_numbers')));
    });

    test('prints no numbers while the add-on is off, as the sale sends none',
        () {
      const line = CartLine(
        id: 'l1',
        product: phone,
        qty: 1,
        serials: [CartSerial(number: 'IMEI-1')],
      );
      expect(cartReceiptItem(line, serials: false).serialNumbers, isNull);
      expect(cartReceiptItem(line).serialNumbers, hasLength(1));
    });

    test('prints the numbers a cart line holds with no number note', () {
      final item = cartReceiptItem(
        const CartLine(
          id: 'l1',
          product: phone,
          qty: 1,
          serials: [CartSerial(number: 'IMEI-1', serialNumberId: 's1')],
        ),
      );
      final line = plainReceiptLines(
        invoiceItems: [invoiceItemOf(item)],
        fallbackName: 'Barang',
      ).single;
      expect(line.serials, const [
        POSSerialAssignment(
          serialNumberId: 's1',
          number: 'IMEI-1',
          kind: SerialTracking.unique,
        ),
      ]);
    });
  });

  // Port of `describe('bundle numbers on receipt lines')` in `pos-receipt.test.ts`.
  //
  // Not ported, on purpose: `withBundleSerialOwners` (KONTRAK §16 point 5), the server always names a number's product.
  group('bundle numbers on receipt lines', () {
    const bundleLine = CartLine(
      id: 'b1',
      product:
          Product(id: 'paket', name: 'Paket HP', unitId: 'u', sellPrice: 1000),
      qty: 1,
      bundleComponents: [
        BundleSerialComponent(
          productId: 'phone',
          name: 'HP A15',
          tracking: SerialTracking.unique,
          perUnit: 1,
        ),
        BundleSerialComponent(
          productId: 'med',
          name: 'Obat',
          tracking: SerialTracking.batch,
          perUnit: 1,
        ),
      ],
      componentSerials: {
        'phone': [CartSerial(number: 'IMEI-1')],
        'med': [CartSerial(number: 'LOT-9', expiryDate: '2027-01-31')],
      },
    );
    const labels = ReceiptSerialLabels(
      serial: 'SN',
      batch: 'No. Produksi',
      expiry: 'ED',
      component: 'Komponen',
    );

    test('builds them from the cart with the component each one belongs to',
        () {
      expect(cartReceiptItem(bundleLine).serialNumbers, const [
        POSSerialAssignment(
          number: 'IMEI-1',
          kind: SerialTracking.unique,
          productId: 'phone',
          productName: 'HP A15',
        ),
        POSSerialAssignment(
          number: 'LOT-9',
          kind: SerialTracking.batch,
          expiryDate: '2027-01-31',
          productId: 'med',
          productName: 'Obat',
        ),
      ]);
      // The add-on off: none, as for any other line.
      expect(cartReceiptItem(bundleLine, serials: false).serialNumbers, isNull);
      // A bundle without numbers yet writes nothing.
      expect(
        cartReceiptItem(bundleLine.copyWith(componentSerials: null))
            .serialNumbers,
        isNull,
      );
    });

    test(
        'names the components of a reprinted sale from what the server says, and only on a bundle',
        () {
      POSSerialAssignment number(String n, String productId, String name) =>
          POSSerialAssignment(
            serialNumberId: n,
            number: n,
            kind: SerialTracking.unique,
            productId: productId,
            productName: name,
          );
      SalesInvoiceItem item(
        String id,
        String productId,
        List<POSSerialAssignment> serials,
      ) =>
          SalesInvoiceItem(
            id: id,
            quantity: 1,
            price: 10000,
            lineSubtotal: 10000,
            lineTotal: 10000,
            product: SalesInvoiceItemProduct(id: productId, name: productId),
            serialNumbers: serials,
          );
      final lines = plainReceiptLines(
        invoiceItems: [
          item('b', 'paket', [
            number('IMEI-1', 'phone', 'HP A15'),
            number('CH-1', 'charger', 'Charger'),
          ]),
          item('p', 'phone', [number('IMEI-2', 'phone', 'HP A15')]),
        ].map(invoiceItemOf).toList(),
        fallbackName: '',
      );
      expect(receiptSerialRows(lines[0].serials!, labels, 40), [
        '  Komponen: HP A15',
        '    SN: IMEI-1',
        '  Komponen: Charger',
        '    SN: CH-1',
      ]);
      // The line's own numbers stay as on any other line.
      expect(
          receiptSerialRows(lines[1].serials!, labels, 40), ['  SN: IMEI-2']);
    });

    test('a cart bundle prints its components on the receipt rows', () {
      final line = plainReceiptLines(
        invoiceItems: [invoiceItemOf(cartReceiptItem(bundleLine))],
        fallbackName: '',
      ).single;
      expect(receiptSerialRows(line.serials!, labels, 32), [
        '  Komponen: HP A15',
        '    SN: IMEI-1',
        '  Komponen: Obat',
        '    No. Produksi: LOT-9 x1',
        '    (ED 31-01-2027)',
      ]);
    });

    test('without the component word the numbers print as on any line', () {
      const plain = ReceiptSerialLabels(
          serial: 'SN', batch: 'No. Produksi', expiry: 'ED');
      final serials = cartReceiptItem(bundleLine).serialNumbers!;
      expect(receiptSerialRows(serials, plain, 48), [
        '  SN: IMEI-1',
        '  No. Produksi: LOT-9 x1 (ED 31-01-2027)',
      ]);
    });
  });

  group('invoiceItemsOf', () {
    List<(String, bool, int)> rows(InvoiceItems items) => [
          for (final l
              in posReceiptLines(invoiceItems: items, fallbackName: 'Barang'))
            (l.id, l.isAddon, l.choices.length),
        ];
    final sale = pizzas.map(cartReceiptItem).toList();
    const inOrder = [
      ('a', false, 2),
      ('a1', true, 0),
      ('b', false, 0),
      ('b1', true, 0),
      ('c', false, 0),
      ('c1', true, 0),
      ('d', false, 0),
    ];

    test('ties every add-on to its menu', () {
      final items = invoiceItemsOf(sale);
      expect(rows(items), inOrder);
      expect(items.menuOf(items[1]), items[0]);
      expect(items.addonsOf(items[0]), [items[1]]);
      expect(items.ticketModeOf(items[3]), AddonTicketMode.ownCategory);
    });

    test('puts an add-on behind its menu wherever the sale lists it', () {
      expect(
        rows(invoiceItemsOf([sale[1], sale[3], sale[0], sale[2]])),
        [
          ('a', false, 2),
          ('a1', true, 0),
          ('b', false, 0),
          ('b1', true, 0),
        ],
      );
    });

    test('reads the order of the sale from line_order', () {
      final numbered = [
        for (final (i, item) in sale.indexed) item.copyWith(lineOrder: i + 1),
      ];
      expect(rows(invoiceItemsOf(numbered.reversed)), inOrder);
    });

    test('a sale without line_order keeps the order it came in', () {
      final many = [
        for (var i = 0; i < 60; i++) sale[6].copyWith(id: 'l$i'),
      ];
      expect(
        invoiceItemsOf(many).map((i) => i.id),
        [for (var i = 0; i < 60; i++) 'l$i'],
      );
    });

    test('a menu that is gone, or is itself an add-on, holds no add-ons', () {
      expect(rows(invoiceItemsOf([sale[1]])), [('a1', false, 0)]);
      expect(
        rows(invoiceItemsOf([
          sale[0],
          sale[1],
          sale[3].copyWith(parentItemId: 'a1'),
          sale[5].copyWith(parentItemId: 'c1'),
        ])),
        [('a', false, 2), ('a1', true, 0), ('b1', false, 0), ('c1', false, 0)],
      );
    });

    test('a plain list has no add-ons, and every line is still there', () {
      expect(
        rows(InvoiceItems.plain(sale.map(invoiceItemOf).toList())),
        [for (final l in pizzas) (l.id, false, 0)],
      );
    });

    test('a line without add-ons is stored with none of their keys', () {
      final json = cartReceiptItem(pizzas[6]).toJson();
      for (final key in [
        'parent_item_id',
        'line_order',
        'addon_ticket_mode',
        'menu_choices',
      ]) {
        expect(json, isNot(contains(key)));
      }
    });
  });

  // Port of `describe('a line in another unit')`.
  group('a line in another unit', () {
    const master = SalesInvoiceItemProduct(
      id: 'mie',
      name: 'Mie Goreng',
      unitId: 'bks',
    );
    const item = SalesInvoiceItem(
      id: 'i1',
      quantity: 2,
      price: 110000,
      lineSubtotal: 220000,
      lineTotal: 220000,
      product: master,
      unitId: 'dus',
      unitFactor: 40,
      unit: dus,
    );
    ReceiptLine posted(SalesInvoiceItem item) => posReceiptLines(
          invoiceItems: invoiceItemsOf([item]),
          fallbackName: 'Barang',
        ).single;
    List<num> amounts(SalesInvoiceItem item) => [
          for (final row in posted(item).discountRows!) row.amount,
        ];

    test('names the unit of a posted line, and none for the own unit', () {
      expect(posted(item).unit, 'Dus');
      final own = item.copyWith(unitId: 'bks', unit: bungkus, unitFactor: 1);
      expect(posted(own).unit, isNull);
    });

    test('finds the name among the units of the product when it came without',
        () {
      final bare = item.copyWith(unit: null);
      final product = master.copyWith(units: const [
        ProductOtherUnit(unitId: 'dus', quantity: 48, unit: dus),
      ]);
      expect(posted(bare.copyWith(product: product)).unit, 'Dus');
      expect(posted(bare).unit, isNull);
      expect(itemSoldUnit(bare), (name: null, factor: 40));
    });

    test('still names a carton that became the own unit of the product later',
        () {
      final now = item.copyWith(product: master.copyWith(unitId: 'dus'));
      expect(posted(now).unit, 'Dus');
    });

    test('names another unit that holds one of the own', () {
      final one = item.copyWith(unitFactor: 1);
      expect(posted(one).unit, 'Dus');
      // From a server or a queue that does not say what the own unit is.
      expect(posted(one.copyWith(product: null)).unit, isNull);
    });

    test('a line queued before units has none, whatever it says', () {
      final old = item.copyWith(unitId: null, unitFactor: null, unit: null);
      expect(itemSoldUnit(old), isNull);
      expect(itemSoldUnit(old.copyWith(product: null)), isNull);
      expect(itemSoldUnit(old.copyWith(unitFactor: 0)), isNull);
    });

    test('names the unit of a cart line only when it is another one', () {
      expect(cartLineUnitName(mieLine), isNull);
      expect(cartLineUnitName(dusLine), 'Dus');
      expect(cartLineUnitName(dusLine.copyWith(unitId: 'gone')), isNull);
    });

    test('takes a discount per unit off every piece in the carton', () {
      final off = item.copyWith(
        initialDiscountFormula: '@500',
        initialDiscountSource: POSInitialDiscountSource.product,
        discountFormula: '@500+@100',
      );
      expect(amounts(off), [40000, 8000]);
      expect(
          amounts(off.copyWith(unitId: 'bks', unitFactor: null)), [1000, 200]);
    });

    test('a cart line keeps the unit through the offline queue', () {
      final line = dusLine.copyWith(
        initialDiscount: const LineInitialDiscount(
          formula: '@500',
          source: POSInitialDiscountSource.product,
          label: '',
        ),
        discountFormula: '@500',
      );
      final json = cartReceiptItem(line).toJson();
      expect(json['unit_id'], 'dus');
      expect(json['unit_factor'], 40);
      expect((json['unit'] as Map)['name'], 'Dus');
      expect((json['product'] as Map)['unit_id'], 'bks');
      final back = SalesInvoiceItem.fromJson(
        jsonDecode(jsonEncode(json)) as Map<String, dynamic>,
      );
      expect(amounts(back), [40000]);
      expect(back.lineTotal, 180000);
    });

    test('a line in the own unit is stored with none of the unit keys', () {
      final json = cartReceiptItem(mieLine).toJson();
      for (final key in ['unit_id', 'unit_factor', 'unit']) {
        expect(json, isNot(contains(key)));
      }
      expect((json['product'] as Map).keys, isNot(contains('unit_id')));
    });
  });

  group('formatDiscountPercent', () {
    test('drops trailing zeros and keeps real decimals', () {
      expect(formatDiscountPercent(10), equals('10'));
      expect(formatDiscountPercent(12.5), equals('12.5'));
      expect(formatDiscountPercent(7.25), equals('7.25'));
      expect(formatDiscountPercent(7.2512), equals('7.25'));
    });
  });
}
