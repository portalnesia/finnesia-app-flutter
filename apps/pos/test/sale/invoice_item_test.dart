/*
 * Copyright (c) Portalnesia - All Rights Reserved
 * Unauthorized copying of this file, via any medium is strictly prohibited
 * Proprietary and confidential
 * Written by Putu Aditya <aditya@portalnesia.com>
 */

import 'package:flutter_test/flutter_test.dart';
import 'package:pn_pos/src/pos_receipt.dart';
import 'package:pn_types/src/pos.dart';
import 'package:pn_types/src/pos_promotion.dart';
import 'package:pos/sale/invoice_item.dart';

ReceiptLine receiptLine(SalesInvoiceItem item) => posReceiptLines(
  invoiceItems: [toInvoiceItem(item)],
  fallbackName: 'Barang',
).single;

void main() {
  group('invoice item receipt mapping', () {
    test('does not print inclusive tax as a line discount', () {
      const item = SalesInvoiceItem(
        id: 'i_tax',
        quantity: 1,
        price: 10000,
        discountPercent: 0,
        discountAmount: 0,
        taxId: 'tax_1',
        taxRate: 11,
        isTaxInclusive: true,
        lineSubtotal: 9009.009009,
        lineTax: 990.990991,
        lineTotal: 10000,
      );

      expect(receiptLine(item).discount, 0);
    });

    test('prints the entered discount and percentage wins over amount', () {
      const item = SalesInvoiceItem(
        id: 'i_discount',
        quantity: 1,
        price: 10000,
        discountPercent: 10,
        discountAmount: 500,
        taxId: 'tax_1',
        taxRate: 11,
        isTaxInclusive: true,
        lineSubtotal: 8108.108108,
        lineTax: 891.891892,
        lineTotal: 9000,
      );

      expect(receiptLine(item).discount, 1000);
      expect(receiptLine(item).total, 9000);
    });

    test('carries the promotion parts, so the receipt names them', () {
      const item = SalesInvoiceItem(
        id: 'i_promo',
        quantity: 2,
        price: 10000,
        lineSubtotal: 16758,
        lineTotal: 16758,
        discountFormula: '10+5+2',
        manualDiscountFormula: '5+2',
        initialDiscountFormula: '5',
        initialDiscountSource: POSInitialDiscountSource.adjustment,
        initialDiscountLabel: 'Grosir',
        promotions: [
          SalesInvoicePromotion(
            id: 't1',
            invoiceItemId: 'i_promo',
            promotionId: 'prm_1',
            promotionName: 'Promo Kopi',
            sequence: 1,
            formula: '10',
            discountAmount: 2000,
          ),
        ],
      );

      expect(receiptLine(item).discountRows, const [
        ReceiptDiscountRow.promotion(name: 'Promo Kopi', amount: 2000),
        ReceiptDiscountRow.initial(
          source: POSInitialDiscountSource.adjustment,
          label: 'Grosir',
          text: '5%',
          amount: 900,
        ),
        ReceiptDiscountRow.manual(percent: '2', amount: 342),
      ]);
    });

    test('carries the line note, and none when it is blank or absent', () {
      SalesInvoiceItem withNote(String? note) => SalesInvoiceItem(
        id: 'i_note',
        quantity: 1,
        price: 10000,
        lineSubtotal: 10000,
        lineTotal: 10000,
        note: note,
      );

      expect(receiptLine(withNote('tidak pedas')).note, 'tidak pedas');
      expect(receiptLine(withNote('  ')).note, isNull);
      expect(receiptLine(withNote(null)).note, isNull);
    });
  });
}
