/*
 * Copyright (c) Portalnesia - All Rights Reserved
 * Unauthorized copying of this file, via any medium is strictly prohibited
 * Proprietary and confidential
 * Written by Putu Aditya <aditya@portalnesia.com>
 */

/// Emits the JSON cases that the differential check compares against the TypeScript source.
///
/// Not a test — it is run by hand when re-verifying the port against `finnesia-monorepo`:
///
/// ```bash
/// # 1. Dart side
/// cd packages/pn_pos && dart run tool/escpos_format_cases.dart > /tmp/dart.json
/// # 2. TypeScript side — a throwaway generator, not kept in finnesia-monorepo: write it
/// #    outside that repo's tracked tree, build the same cases with `formatReceiptEscPos` /
/// #    `formatCategoryTicketEscPos` / `formatShiftReportEscPos` and the same labels, print
/// #    `{ name: Array.from(bytes) }` as JSON, and run it with bun from `apps/web`.
/// # 3. Compare
/// python tool/compare_cases.py /tmp/dart.json /tmp/ts.json
/// ```
///
/// The label shapes differ where the languages do: the branding is one string here (rows
/// split by `\n`) and an array on the web, so the generator passes `['finnesia.com']`; the
/// starting-discount source is the enum here and the wire string (`'CUSTOMER'`) there. The
/// TypeScript generator gives `taxItems` as `is_tax_inclusive` / `line_tax` on the invoice
/// items.
///
/// It lives in `tool/` rather than `test/` on purpose: `.claude/rules/testing.md` §3 forbids
/// a second test file per module, and this is not a test — it is the fixture generator for
/// a one-off cross-repo comparison. The cases below mirror the ones in
/// `test/pos_escpos_format_test.dart`, so the two stay in step.
library;

import 'dart:convert';

import 'package:pn_pos/src/datetime.dart';
import 'package:pn_pos/src/format.dart';
import 'package:pn_pos/src/pos_escpos_format.dart';
import 'package:pn_pos/src/pos_print_category.dart';
import 'package:pn_pos/src/pos_receipt.dart';
import 'package:pn_pos/src/tax_presentation.dart';
import 'package:pn_types/src/pos.dart';
import 'package:pn_types/src/pos_promotion.dart';

String _method(String m, String? _) => 'Metode $m';

final _receiptLabels = ReceiptEscPosLabels(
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
  paidByMethod: (m, _) => 'Bayar (Metode $m)',
  taxIncludedNote: 'Termasuk PPN',
  note: 'Catatan',
  discountPercent: (p) => 'Diskon ($p%)',
  discountDetail: (d) => 'Diskon ($d)',
  // Same words as the TypeScript generator's label, by source.
  initialDiscount: (source, label, value) => switch (source) {
    POSInitialDiscountSource.customer => 'Diskon pelanggan $value',
    POSInitialDiscountSource.product => 'Diskon barang $value',
    _ => 'Diskon $label $value',
  },
  finnesiaBranding: 'finnesia.com',
);

const _categoryLabels = CategoryTicketEscPosLabels(
  noItems: 'Kosong',
  tableNumber: 'No. Meja',
  queueNumber: 'No. Antrian',
  note: 'Catatan',
);

final _shiftLabels = ShiftReportEscPosLabels(
  title: 'LAPORAN TUTUP SHIFT',
  cashier: 'Kasir',
  openedAt: 'Login',
  printedAt: 'Dicetak',
  totalSales: 'Total Belanja',
  paymentsByMethod: 'Pembayaran',
  total: 'Total',
  deposit: 'Setoran',
  openingCash: 'Setor Awal',
  cashSales: 'Pembayaran Tunai',
  cashOut: 'Tarik Uang',
  totalDeposit: 'Total Setoran',
  nonCashPayments: 'Pembayaran Non Tunai',
  tenderMethod: _method,
  noTenders: 'Tidak ada',
  productsSoldTitle: 'Rincian Produk',
  productsSoldTotal: 'Total Rincian Produk',
  finnesiaBranding: 'finnesia.com',
);

ProductSalesLine _sold(String name, num quantity, num price, [String? unit]) =>
    (
      productName: name,
      quantity: quantity,
      unit: unit,
      unitPrice: price,
      total: quantity * price,
    );

InvoiceItem _item({
  String id = 'itm_1',
  String? productName = 'Kopi Susu',
  String? description,
  num quantity = 1,
  num price = 10000,
  num lineSubtotal = 10000,
  num lineTotal = 10000,
  num? discountAmount,
  String? note,
  String? discountFormula,
  String? manualDiscountFormula,
  List<SalesInvoicePromotion>? promotions,
  String? initialDiscountFormula,
  POSInitialDiscountSource? initialDiscountSource,
  String? initialDiscountLabel,
  SoldUnit? soldUnit,
}) =>
    (
      id: id,
      productName: productName,
      description: description,
      quantity: quantity,
      price: price,
      discountPercent: null,
      discountAmount: discountAmount,
      lineSubtotal: lineSubtotal,
      lineTotal: lineTotal,
      category: null,
      note: note,
      discountFormula: discountFormula,
      manualDiscountFormula: manualDiscountFormula,
      promotions: promotions,
      initialDiscountFormula: initialDiscountFormula,
      initialDiscountSource: initialDiscountSource,
      initialDiscountLabel: initialDiscountLabel,
      serials: null,
      soldUnit: soldUnit,
    );

ReceiptSale _sale({
  String number = 'PS/001',
  String? createdAt = '2026-09-09T10:00:00Z',
  String? transactionDate = '2026-09-09',
  String? outletName,
  String? cashierName,
  String? tableNumber,
  String? queueNumber,
  num subtotal = 10000,
  num discountAmount = 0,
  num? discountPercent,
  num taxAmount = 0,
  num grandTotal = 10000,
  num tenderedAmount = 10000,
  num changeAmount = 0,
  String status = 'POSTED',
  List<InvoiceItem>? invoiceItems,
  List<TaxPresentationItem>? taxItems,
  List<PaymentLine>? payments,
  num? promotionDiscountAmount,
  List<SalesInvoicePromotion>? promotions,
}) =>
    (
      number: number,
      createdAt: createdAt,
      transactionDate: transactionDate,
      outletName: outletName,
      cashierName: cashierName,
      tableNumber: tableNumber,
      queueNumber: queueNumber,
      subtotal: subtotal,
      discountAmount: discountAmount,
      discountPercent: discountPercent,
      taxAmount: taxAmount,
      grandTotal: grandTotal,
      tenderedAmount: tenderedAmount,
      changeAmount: changeAmount,
      status: status,
      invoiceItems: InvoiceItems.plain(invoiceItems ?? [_item()]),
      taxItems: taxItems,
      payments: payments,
      promotionDiscountAmount: promotionDiscountAmount,
      promotions: promotions,
    );

ShiftReportSummary _summary({
  String number = 'SHIFT/001',
  String? cashierName = 'Budi',
  String? openedAt = '2026-09-09T08:00:00Z',
  num totalSales = 100000,
  num openingCash = 50000,
  Map<String, num> salesByMethod = const {'CASH': 70000, 'QRIS': 30000},
  num cashOut = 5000,
  num cashDrop = 0,
  List<NonCashTenderLine> nonCashTenders = const [
    (
      method: 'QRIS',
      methodName: null,
      reference: 'REF1',
      amount: 30000,
      saleNumber: 'PS/010',
    ),
  ],
  List<ProductSalesLine> productSales = const [],
}) =>
    (
      number: number,
      cashierName: cashierName,
      openedAt: openedAt,
      totalSales: totalSales,
      openingCash: openingCash,
      salesByMethod: salesByMethod,
      methodNames: null,
      cashOut: cashOut,
      cashDrop: cashDrop,
      nonCashTenders: nonCashTenders,
      productSales: productSales,
    );

const _printedAt = '2026-09-09T12:00:00Z';

void main() async {
  await initializePosDateTime();
  initializePosNumberFormat();

  final out = <String, List<int>>{};

  out['bytes_receipt_simple'] =
      formatReceiptEscPos(_sale(), 'Barang', _receiptLabels);
  out['bytes_receipt_full'] = formatReceiptEscPos(
    _sale(
      tableNumber: 'A1',
      queueNumber: '12',
      status: 'VOID',
      subtotal: 100000,
      grandTotal: 90000,
      discountAmount: 10000,
      taxAmount: 5000,
      tenderedAmount: 100000,
      changeAmount: 10000,
      outletName: 'Outlet Pusat',
      cashierName: 'Budi',
      payments: [(method: 'CASH', methodName: null, amount: 90000)],
      invoiceItems: [
        _item(quantity: 2, price: 50000, lineSubtotal: 90000, lineTotal: 90000),
      ],
    ),
    'Barang',
    _receiptLabels,
    'Terima kasih\nSampai jumpa',
    true,
  );
  out['bytes_receipt_split_cash'] = formatReceiptEscPos(
    _sale(
      subtotal: 100000,
      grandTotal: 90000,
      discountAmount: 10000,
      payments: [
        (method: 'CASH', methodName: null, amount: 50000),
        (method: 'TRANSFER', methodName: null, amount: 40000),
      ],
    ),
    'Barang',
    _receiptLabels,
  );
  out['bytes_receipt_split_nocash'] = formatReceiptEscPos(
    _sale(
      payments: [
        (method: 'TRANSFER', methodName: null, amount: 4000),
        (method: 'EDC', methodName: null, amount: 6000),
      ],
    ),
    'Barang',
    _receiptLabels,
  );
  out['bytes_receipt_komplimen'] = formatReceiptEscPos(
    _sale(payments: [(method: 'KOMPLIMEN', methodName: null, amount: 10000)]),
    'Barang',
    _receiptLabels,
  );
  out['bytes_receipt_empty_invoice'] = formatReceiptEscPos(
    _sale(invoiceItems: const []),
    'Barang',
    _receiptLabels,
  );
  out['bytes_receipt_empty_outlet'] = formatReceiptEscPos(
    _sale(outletName: ''),
    'Barang',
    _receiptLabels,
  );
  out['bytes_receipt_empty_cashier'] = formatReceiptEscPos(
    _sale(cashierName: ''),
    'Barang',
    _receiptLabels,
  );
  out['bytes_receipt_empty_dates'] = formatReceiptEscPos(
    _sale(createdAt: '', transactionDate: ''),
    'Barang',
    _receiptLabels,
  );
  out['bytes_receipt_bad_date'] = formatReceiptEscPos(
    _sale(createdAt: 'not-a-date'),
    'Barang',
    _receiptLabels,
  );
  out['bytes_receipt_empty_footer'] = formatReceiptEscPos(
    _sale(),
    'Barang',
    _receiptLabels,
    '',
  );
  out['bytes_receipt_footer_no_text'] = formatReceiptEscPos(
    _sale(),
    'Barang',
    _receiptLabels,
    null,
    true,
  );
  out['bytes_receipt_no_payments'] = formatReceiptEscPos(
    _sale(payments: const []),
    'Barang',
    _receiptLabels,
  );
  out['bytes_receipt_line_discount'] = formatReceiptEscPos(
    _sale(
      invoiceItems: [
        _item(quantity: 2, price: 10000, lineSubtotal: 17000, lineTotal: 17000)
      ],
    ),
    'Barang',
    _receiptLabels,
  );
  out['bytes_receipt_double_qty'] = formatReceiptEscPos(
    _sale(invoiceItems: [_item(quantity: 2.0)]),
    'Barang',
    _receiptLabels,
  );
  out['bytes_receipt_fractional_qty'] = formatReceiptEscPos(
    _sale(invoiceItems: [_item(quantity: 2.5)]),
    'Barang',
    _receiptLabels,
  );
  out['bytes_receipt_long_right'] = formatReceiptEscPos(
    _sale(grandTotal: 1234567890123),
    'Barang',
    _receiptLabels,
  );
  out['bytes_receipt_long_name'] = formatReceiptEscPos(
    _sale(
      invoiceItems: [
        _item(productName: 'Kopi Susu Spesial Gula Aren Extra Panjang Sekali'),
      ],
    ),
    'Barang',
    _receiptLabels,
  );
  out['bytes_receipt_non_ascii'] = formatReceiptEscPos(
    _sale(invoiceItems: [_item(productName: 'Kopi 日本語 Susu')]),
    'Barang',
    _receiptLabels,
  );
  out['bytes_receipt_empty_product_name'] = formatReceiptEscPos(
    _sale(invoiceItems: [_item(productName: '', description: 'Titipan')]),
    'Barang',
    _receiptLabels,
  );
  out['bytes_receipt_whitespace_product_name'] = formatReceiptEscPos(
    _sale(invoiceItems: [_item(productName: '   ')]),
    'Barang',
    _receiptLabels,
  );
  out['bytes_receipt_nan_total'] = formatReceiptEscPos(
    _sale(grandTotal: double.nan),
    'Barang',
    _receiptLabels,
  );
  out['bytes_receipt_nan_qty'] = formatReceiptEscPos(
    _sale(invoiceItems: [_item(quantity: double.nan)]),
    'Barang',
    _receiptLabels,
  );
  out['bytes_receipt_table_only'] = formatReceiptEscPos(
    _sale(tableNumber: 'A1'),
    'Barang',
    _receiptLabels,
  );
  out['bytes_receipt_queue_only'] = formatReceiptEscPos(
    _sale(queueNumber: '12'),
    'Barang',
    _receiptLabels,
  );
  out['bytes_receipt_branding_only'] = formatReceiptEscPos(
    _sale(),
    'Barang',
    _receiptLabels,
    null,
    true,
  );
  out['bytes_receipt_giro_payment'] = formatReceiptEscPos(
    _sale(payments: [(method: 'GIRO', methodName: null, amount: 10000)]),
    'Barang',
    _receiptLabels,
  );

  out['bytes_receipt_note'] = formatReceiptEscPos(
    _sale(invoiceItems: [_item(note: 'tidak pedas')]),
    'Barang',
    _receiptLabels,
  );
  out['bytes_receipt_note_wrapped_32'] = formatReceiptEscPos(
    _sale(invoiceItems: [
      _item(
          note:
              'tanpa bawang goreng dan tanpa seledri, pedasnya dipisah ya mas'),
    ]),
    'Barang',
    _receiptLabels,
  );
  out['bytes_receipt_note_wrapped_48'] = formatReceiptEscPos(
    _sale(invoiceItems: [_item(note: '${'x' * 10} ${'y' * 45}')]),
    'Barang',
    _receiptLabels,
    null,
    null,
    48,
  );
  out['bytes_receipt_percent_discount'] = formatReceiptEscPos(
    _sale(discountAmount: 1000, discountPercent: 10),
    'Barang',
    _receiptLabels,
  );
  out['bytes_receipt_flat_discount_zero_percent'] = formatReceiptEscPos(
    _sale(discountAmount: 1000, discountPercent: 0),
    'Barang',
    _receiptLabels,
  );

  // Promotions and the starting discount. Same inputs as the test's "promoted" sale: a line
  // promotion, an ADJUSTMENT starting discount, the cashier's step, and a transaction promotion
  // above the cashier's bill discount.
  const linePromo = SalesInvoicePromotion(
    id: 't1',
    invoiceItemId: 'itm_1',
    promotionId: 'prm_1',
    promotionName: 'Promo Kopi',
    sequence: 1,
    formula: '10',
    discountAmount: 2000,
  );
  const billPromo = SalesInvoicePromotion(
    id: 't2',
    promotionId: 'prm_t',
    promotionName: 'Belanja Hemat',
    sequence: 1,
    formula: '#5000',
    discountAmount: 5000,
  );
  out['bytes_receipt_promotions'] = formatReceiptEscPos(
    _sale(
      subtotal: 16758,
      discountAmount: 6000,
      grandTotal: 10758,
      promotionDiscountAmount: 5000,
      promotions: const [billPromo],
      invoiceItems: [
        _item(
          quantity: 2,
          lineTotal: 16758,
          discountFormula: '10+5+2',
          manualDiscountFormula: '5+2',
          initialDiscountFormula: '5',
          initialDiscountSource: POSInitialDiscountSource.adjustment,
          initialDiscountLabel: 'Grosir',
          promotions: const [linePromo],
        ),
      ],
    ),
    'Barang',
    _receiptLabels,
  );
  out['bytes_receipt_initial_discount_customer'] = formatReceiptEscPos(
    _sale(
      grandTotal: 9500,
      invoiceItems: [
        _item(
          lineTotal: 9500,
          discountFormula: '5',
          initialDiscountFormula: '5',
          initialDiscountSource: POSInitialDiscountSource.customer,
        ),
      ],
    ),
    'Barang',
    _receiptLabels,
  );
  for (final columns in const [32, 42, 48]) {
    out['bytes_receipt_long_line_promotion_$columns'] = formatReceiptEscPos(
      _sale(invoiceItems: [
        _item(promotions: const [
          SalesInvoicePromotion(
            id: 't1',
            invoiceItemId: 'itm_1',
            promotionId: 'prm_1',
            promotionName: 'Diskon Besar Akhir Tahun Kopi Susu Aren',
            sequence: 1,
            formula: '10',
            discountAmount: 1000,
          ),
        ]),
      ]),
      'Barang',
      _receiptLabels,
      null,
      null,
      columns,
    );
    out['bytes_receipt_long_transaction_promotion_$columns'] =
        formatReceiptEscPos(
      _sale(
        discountAmount: 2500,
        grandTotal: 7500,
        promotionDiscountAmount: 2500,
        promotions: const [
          SalesInvoicePromotion(
            id: 't2',
            promotionId: 'prm_t',
            promotionName:
                'Diskon Besar Akhir Tahun Kopi Susu Gula Aren Spesial Natal',
            sequence: 1,
            formula: '#2500',
            discountAmount: 2500,
          ),
        ],
      ),
      'Barang',
      _receiptLabels,
      null,
      null,
      columns,
    );
  }

  // Tax inside the price: the TypeScript side reads `is_tax_inclusive` / `line_tax` from the
  // invoice items, this side from `taxItems`.
  out['bytes_receipt_tax_inclusive'] = formatReceiptEscPos(
    _sale(
      subtotal: 9000,
      taxAmount: 1000,
      grandTotal: 10000,
      invoiceItems: [_item(lineSubtotal: 9000)],
      taxItems: const [(isTaxInclusive: true, lineTax: 1000)],
    ),
    'Barang',
    _receiptLabels,
  );
  out['bytes_receipt_tax_exclusive'] = formatReceiptEscPos(
    _sale(
      subtotal: 9000,
      taxAmount: 1000,
      grandTotal: 10000,
      invoiceItems: [_item(lineSubtotal: 9000)],
      taxItems: const [(isTaxInclusive: false, lineTax: 1000)],
    ),
    'Barang',
    _receiptLabels,
  );
  out['bytes_receipt_tax_mixed'] = formatReceiptEscPos(
    _sale(
      subtotal: 9000,
      taxAmount: 1550,
      grandTotal: 10550,
      invoiceItems: [
        _item(lineSubtotal: 9000),
        _item(id: 'itm_2', lineSubtotal: 0, lineTotal: 550),
      ],
      taxItems: const [
        (isTaxInclusive: true, lineTax: 1000),
        (isTaxInclusive: false, lineTax: 550),
      ],
    ),
    'Barang',
    _receiptLabels,
  );

  // Line amounts and the subtotal: each line quantity x printed price with its discounts under
  // it, the subtotal in the printed prices. (a) a promotion with 11% added, (b) 11% inside the
  // price, (c) both, (d) untaxed with the cashier's 10% on the line.
  final promoted = _item(
    quantity: 2,
    price: 25000,
    lineSubtotal: 25000,
    lineTotal: 27750,
    promotions: const [
      SalesInvoicePromotion(
        id: 't1',
        invoiceItemId: 'itm_1',
        promotionId: 'prm_1',
        promotionName: 'Promo Kopi',
        sequence: 1,
        formula: '50',
        discountAmount: 25000,
      ),
    ],
  );
  final inclusive = _item(
    id: 'itm_2',
    productName: 'Teh',
    quantity: 2,
    price: 11100,
    lineSubtotal: 20000,
    lineTotal: 22200,
  );
  const exclusiveTax = (isTaxInclusive: false, lineTax: 2750);
  const inclusiveTax = (isTaxInclusive: true, lineTax: 2200);
  out['bytes_receipt_line_amounts_a'] = formatReceiptEscPos(
    _sale(
      subtotal: 25000,
      taxAmount: 2750,
      grandTotal: 27750,
      invoiceItems: [promoted],
      taxItems: const [exclusiveTax],
    ),
    'Barang',
    _receiptLabels,
  );
  out['bytes_receipt_line_amounts_b'] = formatReceiptEscPos(
    _sale(
      subtotal: 20000,
      taxAmount: 2200,
      grandTotal: 22200,
      invoiceItems: [inclusive],
      taxItems: const [inclusiveTax],
    ),
    'Barang',
    _receiptLabels,
  );
  out['bytes_receipt_line_amounts_c'] = formatReceiptEscPos(
    _sale(
      subtotal: 45000,
      taxAmount: 4950,
      grandTotal: 49950,
      invoiceItems: [promoted, inclusive],
      taxItems: const [exclusiveTax, inclusiveTax],
    ),
    'Barang',
    _receiptLabels,
  );
  out['bytes_receipt_line_amounts_d'] = formatReceiptEscPos(
    _sale(
      subtotal: 45000,
      grandTotal: 45000,
      invoiceItems: [
        _item(
          quantity: 2,
          price: 25000,
          discountAmount: 5000,
          discountFormula: '10',
          lineSubtotal: 45000,
          lineTotal: 45000,
        ),
      ],
      taxItems: const [(isTaxInclusive: false, lineTax: 0)],
    ),
    'Barang',
    _receiptLabels,
  );

  final catLine = (
    id: 'l1',
    name: 'Nasi Goreng',
    quantity: 2,
    unit: null,
    categoryKey: 'cat_1',
    categoryName: 'Makanan',
    note: null,
  );

  // The category ticket stamps itself with the print instant, so both sides are given the
  // same one — otherwise the comparison measures how far apart the two processes started.
  final frozenNow = DateTime.utc(2026, 9, 19, 7, 4);
  out['bytes_category_full'] = formatCategoryTicketEscPos(
    'Makanan',
    TicketLines.plain([catLine]),
    'Outlet Pusat',
    'PS/002',
    _categoryLabels,
    'A1',
    '12',
    frozenNow,
  );
  out['bytes_category_note'] = formatCategoryTicketEscPos(
    'Makanan',
    TicketLines.plain([
      (
        id: 'l1',
        name: 'Nasi Goreng',
        quantity: 2,
        unit: null,
        categoryKey: 'cat_1',
        categoryName: 'Makanan',
        note: 'tanpa bawang goreng dan tanpa seledri pedasnya dipisah ya',
      )
    ]),
    null,
    null,
    _categoryLabels,
    null,
    null,
    frozenNow,
  );
  out['bytes_category_minimal'] = formatCategoryTicketEscPos(
    'Makanan',
    TicketLines.plain([catLine]),
    null,
    null,
    _categoryLabels,
    null,
    null,
    frozenNow,
  );
  out['bytes_category_empty_strings'] = formatCategoryTicketEscPos(
    'Makanan',
    TicketLines.plain([catLine]),
    '',
    '',
    _categoryLabels,
    null,
    null,
    frozenNow,
  );
  out['bytes_category_no_lines'] = formatCategoryTicketEscPos(
    'Makanan',
    TicketLines.plain(const []),
    null,
    null,
    _categoryLabels,
    null,
    null,
    frozenNow,
  );
  out['bytes_category_no_price'] = formatCategoryTicketEscPos(
    'Makanan',
    TicketLines.plain([
      (
        id: 'l1',
        name: 'Ayam Bakar',
        quantity: 2,
        unit: null,
        categoryKey: 'c',
        categoryName: 'M',
        note: null,
      )
    ]),
    null,
    null,
    _categoryLabels,
    null,
    null,
    frozenNow,
  );
  out['bytes_category_zero_qty'] = formatCategoryTicketEscPos(
    'Makanan',
    TicketLines.plain([
      (
        id: 'l1',
        name: 'Nasi Goreng',
        quantity: 0,
        unit: null,
        categoryKey: 'c',
        categoryName: 'M',
        note: null,
      )
    ]),
    null,
    null,
    _categoryLabels,
    null,
    null,
    frozenNow,
  );
  out['bytes_category_empty_name'] = formatCategoryTicketEscPos(
    'Makanan',
    TicketLines.plain([
      (
        id: 'l1',
        name: '',
        quantity: 2,
        unit: null,
        categoryKey: 'c',
        categoryName: 'M',
        note: null
      )
    ]),
    null,
    null,
    _categoryLabels,
    null,
    null,
    frozenNow,
  );
  out['bytes_category_double_qty'] = formatCategoryTicketEscPos(
    'Makanan',
    TicketLines.plain([
      (
        id: 'l1',
        name: 'Nasi Goreng',
        quantity: 2.0,
        unit: null,
        categoryKey: 'c',
        categoryName: 'M',
        note: null,
      )
    ]),
    null,
    null,
    _categoryLabels,
    null,
    null,
    frozenNow,
  );

  for (final (key, unit) in [('unit', 'Dus'), ('long_unit', 'Kardus Besar')]) {
    final item = _item(
      productName: 'Mie Goreng Rasa Ayam Bawang',
      quantity: 2,
      price: 1250000,
      lineSubtotal: 2460000,
      lineTotal: 2460000,
      discountFormula: '@500',
      initialDiscountFormula: '@500',
      initialDiscountSource: POSInitialDiscountSource.product,
      soldUnit: (name: unit, factor: 40),
    );
    out['bytes_receipt_$key'] = formatReceiptEscPos(
        _sale(invoiceItems: [item]), 'Barang', _receiptLabels);
    out['bytes_category_$key'] = formatCategoryTicketEscPos(
      'Makanan',
      receiptLinesWithCategory(
        invoiceItems: InvoiceItems.plain([item]),
        fallbackName: 'Barang',
        uncategorizedLabel: 'Makanan',
      ),
      null,
      null,
      _categoryLabels,
      null,
      null,
      frozenNow,
    );
  }

  out['bytes_shift_default'] =
      formatShiftReportEscPos(_summary(), _printedAt, _shiftLabels);
  out['bytes_shift_no_cash'] = formatShiftReportEscPos(
    _summary(salesByMethod: const {'QRIS': 30000}),
    _printedAt,
    _shiftLabels,
  );
  out['bytes_shift_empty_methods'] = formatShiftReportEscPos(
    _summary(salesByMethod: const {}),
    _printedAt,
    _shiftLabels,
  );
  out['bytes_shift_reordered_methods'] = formatShiftReportEscPos(
    _summary(salesByMethod: const {'QRIS': 30000, 'CASH': 70000}),
    _printedAt,
    _shiftLabels,
  );
  out['bytes_shift_no_tenders'] = formatShiftReportEscPos(
    _summary(nonCashTenders: const []),
    _printedAt,
    _shiftLabels,
  );
  out['bytes_shift_tender_no_ref'] = formatShiftReportEscPos(
    _summary(nonCashTenders: const [
      (
        method: 'QRIS',
        methodName: null,
        reference: null,
        amount: 30000,
        saleNumber: 'PS/010',
      ),
    ]),
    _printedAt,
    _shiftLabels,
  );
  out['bytes_shift_empty_cashier'] = formatShiftReportEscPos(
    _summary(cashierName: ''),
    _printedAt,
    _shiftLabels,
  );
  out['bytes_shift_no_cashier'] = formatShiftReportEscPos(
    _summary(cashierName: null),
    _printedAt,
    _shiftLabels,
  );
  out['bytes_shift_products_off'] = formatShiftReportEscPos(
    _summary(productSales: [
      _sold('Kopi Susu', 3, 15000),
    ]),
    _printedAt,
    _shiftLabels,
  );
  out['bytes_shift_products_on'] = formatShiftReportEscPos(
    _summary(productSales: [
      _sold('Kopi Susu', 3, 15000),
      _sold('Roti Bakar', 2, 10000),
    ]),
    _printedAt,
    _shiftLabels,
    true,
  );
  out['bytes_shift_products_empty_name'] = formatShiftReportEscPos(
    _summary(productSales: [
      _sold('', 1, 1000),
    ]),
    _printedAt,
    _shiftLabels,
    true,
  );
  out['bytes_shift_products_double_qty'] = formatShiftReportEscPos(
    _summary(productSales: [
      _sold('Kopi Susu', 3.0, 15000),
    ]),
    _printedAt,
    _shiftLabels,
    true,
  );
  out['bytes_shift_products_unit'] = formatShiftReportEscPos(
    _summary(productSales: [
      _sold('Mie Goreng', 3, 3000),
      _sold('Mie Goreng', 2, 110000, 'Dus'),
      _sold('Mie Goreng', 2, 1250000, 'Kardus Besar'),
    ]),
    _printedAt,
    _shiftLabels,
    true,
  );
  out['bytes_shift_footer'] = formatShiftReportEscPos(
    _summary(),
    _printedAt,
    _shiftLabels,
    false,
    'Terima kasih\nSampai jumpa',
  );
  out['bytes_shift_branding'] = formatShiftReportEscPos(
    _summary(),
    _printedAt,
    _shiftLabels,
    false,
    null,
    true,
  );
  out['bytes_shift_giro_tender'] = formatShiftReportEscPos(
    _summary(nonCashTenders: const [
      (
        method: 'GIRO',
        methodName: null,
        reference: 'G1',
        amount: 30000,
        saleNumber: 'PS/011',
      ),
    ]),
    _printedAt,
    _shiftLabels,
  );

  print(jsonEncode(out));
}
