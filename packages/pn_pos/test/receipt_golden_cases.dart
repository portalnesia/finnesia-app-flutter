/*
 * Copyright (c) Portalnesia - All Rights Reserved
 * Unauthorized copying of this file, via any medium is strictly prohibited
 * Proprietary and confidential
 * Written by Putu Aditya <aditya@portalnesia.com>
 */

import 'dart:convert';

import 'package:pn_pos/src/pos_bill.dart';
import 'package:pn_pos/src/pos_cart.dart';
import 'package:pn_pos/src/pos_escpos_format.dart';
import 'package:pn_pos/src/pos_promotion.dart';
import 'package:pn_pos/src/pos_receipt.dart';
import 'package:pn_pos/src/tax_presentation.dart';
import 'package:pn_types/src/pos.dart';
import 'package:pn_types/src/pos_promotion.dart';
import 'package:pn_types/src/product.dart';

// Receipts and bills without serial numbers, built only through types and functions whose shape
// the serial numbers left alone (SalesInvoiceItem, CartLine, invoiceItemOf, cartBillSale). The
// same code ran before the serial numbers were added and its output was written down in
// `pos_escpos_format_test.dart` ("receipts without numbers print as before"); running it again
// must give the same bytes.

String _method(String m, String? _) => 'Metode $m';
String _paidBy(String m, String? _) => 'Bayar ($m)';
String _percent(String p) => 'Diskon ($p%)';
String _detail(String d) => 'Diskon ($d)';
String _initial(POSInitialDiscountSource? s, String label, String value) =>
    switch (s) {
      POSInitialDiscountSource.customer => 'Diskon pelanggan $value',
      POSInitialDiscountSource.product => 'Diskon barang $value',
      _ => 'Diskon $label $value',
    };

/// The receipt words, as the tests elsewhere in this package write them.
const goldenReceiptLabels = ReceiptEscPosLabels(
  title: 'STRUK',
  cashier: 'Kasir',
  tableNumber: 'No. Meja',
  queueNumber: 'No. Antrian',
  discount: 'Diskon',
  subtotal: 'Subtotal',
  tax: 'Pajak',
  paymentMethodLabel: 'Metode',
  paymentTotal: 'Total',
  cashTendered: 'Bayar',
  change: 'Kembali',
  voided: 'DIBATALKAN',
  noItems: 'Tidak ada barang',
  tenderMethod: _method,
  paidByMethod: _paidBy,
  taxIncludedNote: 'Termasuk PPN',
  note: 'Catatan',
  discountPercent: _percent,
  discountDetail: _detail,
  initialDiscount: _initial,
  finnesiaBranding: 'finnesia.com',
);

const _kopi = SalesInvoiceItemProduct(id: 'p1', name: 'Kopi Susu Gula Aren');
const _teh = SalesInvoiceItemProduct(id: 'p2', name: 'Teh');

/// Posted lines of every shape a receipt tells: plain, noted, percent, tiered, promoted with a
/// starting discount, tax-inclusive, and one with no product left.
const goldenPostedItems = [
  SalesInvoiceItem(
    id: 'a',
    quantity: 2,
    price: 18000,
    lineSubtotal: 36000,
    lineTotal: 36000,
    product: _kopi,
  ),
  SalesInvoiceItem(
    id: 'b',
    quantity: 1,
    price: 10000,
    discountPercent: 10,
    lineSubtotal: 9000,
    lineTotal: 9000,
    note: 'tidak terlalu manis, es sedikit saja ya kak',
    product: _teh,
  ),
  SalesInvoiceItem(
    id: 'c',
    quantity: 3,
    price: 5000,
    discountFormula: '10+#500',
    lineSubtotal: 13000,
    lineTotal: 13000,
    product: _teh,
  ),
  SalesInvoiceItem(
    id: 'd',
    quantity: 1,
    price: 20000,
    lineSubtotal: 16150,
    lineTotal: 16150,
    product: _kopi,
    discountFormula: '#2000+5+5',
    manualDiscountFormula: '5+5',
    initialDiscountFormula: '5',
    initialDiscountSource: POSInitialDiscountSource.customer,
    promotions: [
      SalesInvoicePromotion(
        id: 'd_1',
        invoiceItemId: 'd',
        promotionId: 'prm_1',
        promotionName: 'Promo Kopi Pagi Hari Spesial',
        sequence: 1,
        formula: '#2000',
        discountAmount: 2000,
      ),
    ],
  ),
  SalesInvoiceItem(
    id: 'e',
    quantity: 1,
    price: 11100,
    taxRate: 11,
    isTaxInclusive: true,
    lineSubtotal: 10000,
    lineTax: 1100,
    lineTotal: 11100,
    product: _kopi,
  ),
  SalesInvoiceItem(
    id: 'f',
    quantity: 1.5,
    price: 4000,
    discountAmount: 500,
    lineSubtotal: 5500,
    lineTotal: 5500,
    description: '',
  ),
];

ReceiptSale _sale({
  required String status,
  required List<PaymentLine> payments,
}) {
  const items = goldenPostedItems;
  return (
    number: 'PS/2026/000123',
    createdAt: '2026-12-10T10:00:00Z',
    transactionDate: '2026-12-10',
    outletName: 'Toko Pusat',
    cashierName: 'Budi',
    tableNumber: '7',
    queueNumber: 'A12',
    subtotal: 88650,
    discountAmount: 6000,
    discountPercent: null,
    taxAmount: 1100,
    grandTotal: 83750,
    tenderedAmount: 100000,
    changeAmount: 16250,
    status: status,
    invoiceItems: items.map(invoiceItemOf).toList(),
    taxItems: items.map(taxPresentationItemOf).toList(),
    payments: payments,
    promotionDiscountAmount: 5000,
    promotions: const [
      SalesInvoicePromotion(
        id: 't1',
        promotionId: 'prm_t',
        promotionName: 'Belanja Hemat Akhir Tahun Untuk Semua Pelanggan',
        sequence: 1,
        formula: '#5000',
        discountAmount: 5000,
      ),
    ],
  );
}

const _roti = Product(
  id: 'p3',
  name: 'Roti Bakar Coklat Keju Spesial Jumbo',
  unitId: 'u1',
  sellPrice: 15000,
  taxId: 'tax_1',
  tax: ProductTax(id: 'tax_1', rate: 11),
);
const _air = Product(id: 'p4', name: 'Air', unitId: 'u1', sellPrice: 4000);

const _hemat = AppliedTransactionPromo(
  promotionId: 'prm_t',
  name: 'Belanja Hemat',
  formula: '#1000',
  sequence: 1,
  discountAmount: 1000,
);

/// Cart lines for a bill and a queued receipt: noted, discounted, promoted, plain.
const goldenCartLines = [
  CartLine(id: 'l1', product: _roti, qty: 2, note: 'potong dua'),
  CartLine(id: 'l2', product: _air, qty: 3, discountPercent: 10),
  CartLine(
    id: 'l3',
    product: _roti,
    qty: 1,
    discountFormula: '#1500+5',
    initialDiscount: LineInitialDiscount(
      formula: '5',
      source: POSInitialDiscountSource.product,
      label: '',
    ),
    promotions: [
      AppliedLinePromo(
        promotionId: 'prm_r',
        name: 'Roti Hemat',
        formula: '#1500',
        sequence: 1,
        discountAmount: 1500,
        allowOtherDiscounts: true,
      ),
    ],
  ),
  CartLine(id: 'l4', product: _air, qty: 1, discountAmount: 500),
];

const _preferences = POSPreferences(requireShift: false, taxEnabled: true);

BillSale _bill() => cartBillSale(
      lines: goldenCartLines,
      transactionPromotions: const [_hemat],
      summary: summarizeCart(
        goldenCartLines,
        const [_hemat],
        const BillDiscount(percent: 5),
        _preferences,
      ),
      preferences: _preferences,
      printedAt: '2026-12-09T12:30:00.000Z',
      outletName: 'Toko Pusat',
      cashierName: 'Budi',
      customerName: 'Pak Andi',
      tableNumber: '3',
    );

/// Every golden case by name: base64 of the printed bytes, or the JSON of the goods a queued
/// receipt stores. [labels] lets a test print the same cases with more words set (the serial
/// labels) and expect the same bytes, since none of the lines carries a number.
Map<String, String> goldenReceiptOutputs([
  ReceiptEscPosLabels labels = goldenReceiptLabels,
]) {
  final billLabels = BillEscPosLabels(
    title: 'TAGIHAN - BELUM DIBAYAR',
    customer: 'Pelanggan',
    receipt: labels,
  );
  final single = _sale(status: 'POSTED', payments: const [
    (method: 'CASH', methodName: null, amount: 83750),
  ]);
  final split = _sale(status: 'VOIDED', payments: const [
    (method: 'CASH', methodName: null, amount: 50000),
    (method: 'QRIS', methodName: null, amount: 33750),
  ]);
  final out = <String, String>{};
  for (final columns in const [32, 48]) {
    out['receipt single $columns'] = base64Encode(formatReceiptEscPos(
        single, 'Barang', labels, 'Terima kasih\nSampai jumpa', true, columns));
    out['receipt split voided $columns'] = base64Encode(formatReceiptEscPos(
        split, 'Barang', labels, null, false, columns, true));
    out['bill $columns'] = base64Encode(formatBillEscPos(
        _bill(), 'Barang', billLabels,
        footerText: 'Terima kasih', showBranding: true, columns: columns));
  }
  final figures = cartReceiptFigures(
    lines: goldenCartLines,
    transactionPromotions: const [_hemat],
    summary: summarizeCart(
      goldenCartLines,
      const [_hemat],
      const BillDiscount(percent: 5),
      _preferences,
    ),
    preferences: _preferences,
  );
  out['queued items json'] =
      jsonEncode([for (final i in figures.items) i.toJson()]);
  return out;
}
