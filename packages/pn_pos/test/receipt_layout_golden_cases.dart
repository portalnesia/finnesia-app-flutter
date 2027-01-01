/*
 * Copyright (c) Portalnesia - All Rights Reserved
 * Unauthorized copying of this file, via any medium is strictly prohibited
 * Proprietary and confidential
 * Written by Putu Aditya <aditya@portalnesia.com>
 */

import 'dart:convert';
import 'dart:typed_data';

import 'package:pn_pos/src/pos_bill.dart';
import 'package:pn_pos/src/pos_cart.dart';
import 'package:pn_pos/src/pos_escpos_format.dart';
import 'package:pn_pos/src/pos_print_category.dart';
import 'package:pn_pos/src/pos_promotion.dart';
import 'package:pn_pos/src/pos_receipt.dart';
import 'package:pn_pos/src/pos_serial.dart';
import 'package:pn_pos/src/tax_presentation.dart';
import 'package:pn_types/src/pos.dart';
import 'package:pn_types/src/pos_serial.dart';
import 'package:pn_types/src/product.dart';

import 'mie_cart.dart';
import 'pizza_cart.dart';

// Slips holding everything a slip can print (add-ons, text choices, units, serial numbers, notes, a
// logo, the cutter, a void), plus the tickets a receipt layout must never touch. The same code ran
// before receipt layouts were added and its output is `fixtures/receipt-layout-golden.txt`.

final _logo = Uint8List.fromList([
  0x1b, 0x61, 0x01, 0x1d, 0x76, 0x30, 0x00, 0x01, //
  0x00, 0x01, 0x00, 0xff, 0x1b, 0x61, 0x00,
]);

const _phone = Product(
  id: 'p9',
  name: 'HP Samsung A15',
  unitId: 'u1',
  sku: 'HP-A15',
  sellPrice: 1000000,
  serialTracking: SerialTracking.unique,
);

final List<CartLine> _lines = [
  ...pizzas,
  dusLine,
  const CartLine(
    id: 'n1',
    product: _phone,
    qty: 1,
    note: 'bungkus kado',
    serials: [CartSerial(number: 'IMEI-1', serialNumberId: 's1')],
  ),
];

const _labels = ReceiptEscPosLabels(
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
  discountPercent: _detail,
  discountDetail: _detail,
  initialDiscount: _initial,
  finnesiaBranding: 'Finnesia.com\nAplikasi Kasir Otomatis',
  serial: ReceiptSerialLabels(
    serial: 'SN',
    batch: 'No. Produksi',
    expiry: 'ED',
    component: 'Komponen',
  ),
);

String _method(String m, String? _) => 'Metode $m';
String _paidBy(String m, String? _) => 'Bayar ($m)';
String _detail(String d) => 'Diskon ($d)';
String _initial(Object? _, String label, String value) =>
    'Diskon $label $value';

/// Every case by name: base64 of the printed bytes.
Map<String, String> receiptLayoutGoldenOutputs() {
  final summary =
      summarizeCart(_lines, const [], const BillDiscount(percent: 5), null);
  final figures = cartReceiptFigures(
    lines: _lines,
    transactionPromotions: const [],
    summary: summary,
  );
  final bill = cartBillSale(
    lines: _lines,
    transactionPromotions: const [],
    summary: summary,
    printedAt: '2027-01-01T03:00:00.000Z',
    outletName: 'Salon Pusat',
    cashierName: 'Budi',
    customerName: 'Andi',
    tableNumber: '7',
    queueNumber: 'A12',
  );
  ReceiptSale sale(POSSaleStatus status, List<PaymentLine> payments) => (
        number: 'POS/2027/000001',
        createdAt: '2027-01-01T03:00:00Z',
        transactionDate: '2027-01-01',
        outletName: 'Salon Pusat',
        cashierName: 'Budi',
        tableNumber: '7',
        queueNumber: 'A12',
        subtotal: figures.subtotal,
        discountAmount: figures.discountAmount,
        discountPercent: figures.discountPercent,
        taxAmount: figures.taxAmount,
        grandTotal: figures.grandTotal,
        tenderedAmount: 2000000,
        changeAmount: 2000000 - figures.grandTotal,
        status: status.wire,
        invoiceItems: invoiceItemsOf(figures.items),
        taxItems: figures.items.map(taxPresentationItemOf).toList(),
        payments: payments,
        promotionDiscountAmount: null,
        promotions: null,
      );
  final cash = sale(POSSaleStatus.posted, const [
    (method: 'CASH', methodName: null, amount: 2000000),
  ]);
  final voided = sale(POSSaleStatus.voided, const [
    (method: 'CASH', methodName: null, amount: 1000000),
    (method: 'QRIS', methodName: null, amount: 1000000),
  ]);
  const billLabels = BillEscPosLabels(
    title: 'TAGIHAN - BELUM DIBAYAR',
    customer: 'Pelanggan',
    receipt: _labels,
  );
  final out = <String, Uint8List>{
    for (final columns in const [32, 42, 48]) ...{
      'receipt $columns': formatReceiptEscPos(
          cash, 'Barang', _labels, 'Terima kasih', true, columns),
      'receipt void logo cutter $columns': formatReceiptEscPos(voided, 'Barang',
          _labels, null, true, columns, true, defaultTearFeedLines, _logo),
      'bill $columns': formatBillEscPos(bill, 'Barang', billLabels,
          footerText: 'Terima kasih',
          showBranding: true,
          columns: columns,
          logo: _logo),
    },
    for (final group in groupByCategory(cartLinesWithCategory(_lines, '-')))
      'ticket ${group.name}': formatCategoryTicketEscPos(
        group.name,
        group.lines,
        'Salon Pusat',
        'POS/2027/000001',
        const CategoryTicketEscPosLabels(
          noItems: 'Kosong',
          tableNumber: 'Meja',
          queueNumber: 'Antrian',
          note: 'Catatan',
          finnesiaBranding: 'Finnesia.com',
        ),
        '7',
        'A12',
        DateTime.utc(2027, 1, 1, 3),
        32,
        false,
        true,
      ),
    'shift report': formatShiftReportEscPos(
      const (
        number: 'SHF-1',
        cashierName: 'Budi',
        openedAt: '2027-01-01T01:00:00Z',
        totalSales: 100000,
        openingCash: 50000,
        salesByMethod: {'CASH': 60000, 'QRIS': 40000},
        methodNames: null,
        cashOut: 0,
        cashDrop: 0,
        nonCashTenders: [],
        productSales: [],
      ),
      '2027-01-01T09:00:00Z',
      const ShiftReportEscPosLabels(
        title: 'LAPORAN SHIFT',
        cashier: 'Kasir',
        openedAt: 'Buka',
        printedAt: 'Cetak',
        totalSales: 'Total penjualan',
        paymentsByMethod: 'Pembayaran',
        total: 'Total',
        deposit: 'Setoran',
        openingCash: 'Kas awal',
        cashSales: 'Tunai',
        cashOut: 'Kas keluar',
        totalDeposit: 'Total setoran',
        nonCashPayments: 'Non tunai',
        tenderMethod: _method,
        noTenders: '-',
        productsSoldTitle: 'Produk',
        productsSoldTotal: 'Total produk',
        finnesiaBranding: 'Finnesia.com',
      ),
      true,
      'Terima kasih',
      true,
    ),
  };
  return {
    for (final MapEntry(:key, :value) in out.entries) key: base64Encode(value),
  };
}
