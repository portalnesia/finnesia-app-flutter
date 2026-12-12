/*
 * Copyright (c) Portalnesia - All Rights Reserved
 * Unauthorized copying of this file, via any medium is strictly prohibited
 * Proprietary and confidential
 * Written by Putu Aditya <aditya@portalnesia.com>
 */

import 'dart:convert';

import 'package:pn_pos/src/datetime.dart';
import 'package:pn_pos/src/escpos.dart';
import 'package:pn_pos/src/format.dart';
import 'package:pn_pos/src/pos_bill.dart';
import 'package:pn_pos/src/pos_cart.dart';
import 'package:pn_pos/src/pos_escpos_format.dart';
import 'package:pn_pos/src/pos_pending_sale.dart';
import 'package:pn_pos/src/pos_promotion.dart';
import 'package:pn_pos/src/pos_serial.dart';
import 'package:pn_types/src/pos.dart';
import 'package:pn_types/src/pos_promotion.dart';
import 'package:pn_types/src/pos_serial.dart';
import 'package:pn_types/src/product.dart';
import 'package:test/test.dart';

// KONTRAK-POS-FLUTTER §12: the bill printed from the cart before it is paid. Its figures are the
// cart's own summary (`summarizeCart`, what the footer shows), turned into receipt fields by the
// same function the temporary receipt uses, so the bill, the footer and the receipt the guest
// gets after paying cannot disagree. The web counterpart is the bill case of
// `apps/web/src/lib/pos-escpos-format.test.ts` (KONTRAK §12 point 6).

const kopi =
    Product(id: 'p1', name: 'Kopi Susu', unitId: 'u1', sellPrice: 15000);
const teh = Product(id: 'p2', name: 'Teh', unitId: 'u1', sellPrice: 5000);

List<CartLine> basket() => const [
      CartLine(id: 'l1', product: kopi, qty: 2),
      CartLine(id: 'l2', product: teh, qty: 1),
    ];

const hemat = AppliedTransactionPromo(
  promotionId: 'prm_t',
  name: 'Belanja Hemat',
  formula: '#1000',
  sequence: 1,
  discountAmount: 1000,
);

const billLabels = BillEscPosLabels(
  title: 'TAGIHAN - BELUM DIBAYAR',
  customer: 'Pelanggan',
  receipt: ReceiptEscPosLabels(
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
    paidByMethod: _method,
    taxIncludedNote: 'Termasuk PPN',
    note: 'Catatan',
    discountPercent: _percent,
    discountDetail: _percent,
    initialDiscount: _initial,
    finnesiaBranding: 'finnesia.com',
  ),
);

String _method(String m) => 'Metode $m';
String _percent(String p) => 'Diskon ($p%)';
String _initial(POSInitialDiscountSource? s, String label, String value) =>
    'Diskon $label $value';

BillSale billOf(
  List<CartLine> lines, {
  List<AppliedTransactionPromo> promotions = const [],
  BillDiscount discount = const BillDiscount(),
  POSPreferences? preferences,
  String? customerName,
  String? cashierName,
  String? tableNumber,
  String? queueNumber,
}) =>
    cartBillSale(
      lines: lines,
      transactionPromotions: promotions,
      summary: summarizeCart(lines, promotions, discount, preferences),
      preferences: preferences,
      printedAt: '2026-12-09T12:30:00.000Z',
      customerName: customerName,
      cashierName: cashierName,
      tableNumber: tableNumber,
      queueNumber: queueNumber,
    );

void main() {
  setUpAll(() async {
    await initializePosDateTime();
    initializePosNumberFormat();
  });

  group('cartBillSale', () {
    // 2 x 15.000 + 5.000 = 35.000; the promotion takes 1.000 first, then 10% of the lines
    // (3.500): 30.500, what the footer shows and what Pay will ask for.
    test(
        'totals what the cart totals, with the promotion and the bill discount',
        () {
      final lines = basket();
      final summary = summarizeCart(
        lines,
        const [hemat],
        const BillDiscount(percent: 10),
        null,
      );
      final bill = billOf(
        lines,
        promotions: const [hemat],
        discount: const BillDiscount(percent: 10),
      );

      expect(summary.grandTotal, 30500);
      expect(bill.grandTotal, summary.grandTotal);
      expect(bill.discountAmount, 4500);
      expect(bill.discountPercent, 10);
      expect(bill.promotionDiscountAmount, 1000);
      expect(bill.promotions!.single.promotionName, 'Belanja Hemat');
      expect(bill.subtotal, 35000);
    });

    test('has the figures the temporary receipt of the same cart has', () {
      const preferences = POSPreferences(requireShift: false, taxEnabled: true);
      const taxed = Product(
        id: 'p3',
        name: 'Roti',
        unitId: 'u1',
        sellPrice: 10000,
        taxId: 'tax_1',
        tax: ProductTax(id: 'tax_1', rate: 11),
      );
      final lines = [
        ...basket(),
        const CartLine(id: 'l3', product: taxed, qty: 1, discountPercent: 10),
      ];
      final bill = billOf(
        lines,
        promotions: const [hemat],
        discount: const BillDiscount(amount: 2000),
        preferences: preferences,
      );
      final receipt = buildPendingSale(
        clientRef: 'REF',
        companyId: 'c',
        outletId: 'o',
        cashierId: 'u',
        shiftId: null,
        transactionDate: '2026-12-09',
        lines: lines,
        payments: const [
          POSTenderDTO(method: POSTenderMethod.cash, amount: 100000),
        ],
        discountAmount: 2000,
        preferences: preferences,
        transactionPromotions: const [hemat],
      ).receipt;

      expect(bill.subtotal, receipt.subtotal);
      expect(bill.discountAmount, receipt.discountAmount);
      expect(bill.discountPercent, receipt.discountPercent);
      expect(bill.taxAmount, receipt.taxAmount);
      expect(bill.taxAmount, greaterThan(0));
      expect(bill.grandTotal, receipt.grandTotal);
      expect(bill.promotions, receipt.promotions);
      expect(bill.invoiceItems!.length, receipt.items.length);
    });

    test('a cart without promotions carries none', () {
      final bill = billOf(basket());

      expect(bill.promotions, isNull);
      expect(bill.promotionDiscountAmount, isNull);
      expect(bill.discountAmount, 0);
      expect(bill.grandTotal, 35000);
    });

    test('carries who and where, and the moment it was printed', () {
      final bill = billOf(
        basket(),
        customerName: 'Andi',
        cashierName: 'Budi',
        tableNumber: '7',
        queueNumber: 'A12',
      );

      expect(bill.printedAt, '2026-12-09T12:30:00.000Z');
      expect(bill.customerName, 'Andi');
      expect(bill.cashierName, 'Budi');
      expect(bill.tableNumber, '7');
      expect(bill.queueNumber, 'A12');
    });
  });

  group('the printed bill of a cart', () {
    String printed(BillSale bill, {int columns = 32}) => utf8
        .decode(formatBillEscPos(bill, 'Barang', billLabels, columns: columns));

    test('is titled TAGIHAN and totals the cart payable', () {
      final lines = basket();
      final summary = summarizeCart(
        lines,
        const [hemat],
        const BillDiscount(percent: 10),
        null,
      );
      final text = printed(billOf(
        lines,
        promotions: const [hemat],
        discount: const BillDiscount(percent: 10),
      ));

      expect(text, contains('TAGIHAN - BELUM DIBAYAR'));
      expect(
        text,
        contains(utf8.decode(
          cmdLineColumns('Total', formatCurrency(summary.grandTotal), 32),
        )),
      );
      expect(text, contains('Belanja Hemat'));
      expect(text, contains('Diskon (10%)'));
    });

    test('has no payment, change or transaction number rows', () {
      final text = printed(billOf(basket()));

      expect(text, isNot(contains('Metode')));
      expect(text, isNot(contains('Bayar')));
      expect(text, isNot(contains('Kembali')));
      expect(text, isNot(contains('STRUK')));
    });

    test('printed twice is the same bill', () {
      final bill = billOf(basket(), promotions: const [hemat]);
      expect(
        formatBillEscPos(bill, 'Barang', billLabels),
        formatBillEscPos(bill, 'Barang', billLabels),
      );
    });

    test('an empty cart prints the no-items row and a zero total', () {
      final text = printed(billOf(const []));

      expect(text, contains('Tidak ada barang'));
      expect(text, contains(utf8.decode(cmdLineColumns('Total', 'Rp 0', 32))));
    });

    // The web's case, input for input (`pos-escpos-format.test.ts`, "formatReceiptEscPos: unpaid
    // bill"): 2 x 10.000, Belanja Hemat #1000, 10% bill discount (2.000 of the lines), 17.000.
    test('the web\'s unpaid bill case prints the same rows and total', () {
      const kopiSusu = Product(
        id: 'prd_1',
        name: 'Kopi Susu',
        unitId: 'unt_1',
        sellPrice: 10000,
      );
      const lines = [CartLine(id: 'line_1', product: kopiSusu, qty: 2)];
      const promo = AppliedTransactionPromo(
        promotionId: 'prm_t',
        name: 'Belanja Hemat',
        formula: '#1000',
        sequence: 1,
        discountAmount: 1000,
      );
      final summary = summarizeCart(
        lines,
        const [promo],
        const BillDiscount(percent: 10),
        null,
      );
      final bill = cartBillSale(
        lines: lines,
        transactionPromotions: const [promo],
        summary: summary,
        printedAt: '2026-12-09T12:30:00Z',
        tableNumber: '7',
        customerName: 'Budi',
        outletName: 'Outlet Kuta',
        cashierName: 'Sari',
      );
      final rows = printed(bill)
          .split('\n')
          .map((r) => r.replaceAll(RegExp(r'\x1b@|\x1b[aE][\x00-\x02]'), ''))
          .toList();

      expect(summary.grandTotal, 17000);
      expect(rows, contains('Outlet Kuta'));
      // No number row under the outlet: the date follows it.
      expect(
        rows[rows.indexOf('Outlet Kuta') + 1],
        formatDateTime('2026-12-09T12:30:00Z'),
      );
      expect(
        [
          for (final r in rows)
            if (r.contains(': ')) r
        ],
        ['Kasir: Sari', 'No. Meja: 7', 'Pelanggan: Budi'],
      );
      expect(rows.join('\n'), contains('Belanja Hemat'));
      expect(rows.join('\n'), contains('-Rp 1.000'));
      expect(rows.join('\n'), contains('Diskon (10%)'));
      expect(rows.join('\n'), contains('-Rp 2.000'));
      expect(rows.join('\n'), matches(RegExp(r'Total +Rp 17\.000')));
    });

    test('prints the date it is given', () {
      final text = printed(billOf(basket()));
      expect(text, contains(formatDateTime('2026-12-09T12:30:00.000Z')));
    });
  });

  // KONTRAK-POS-FLUTTER §8: the bill and the temporary receipt of a queued sale print the numbers
  // the cart holds, and none while the add-on is off (`cartReceiptItem(..., serials: false)`).
  group('serial numbers on a slip built from the cart', () {
    const phone = Product(
      id: 'p9',
      name: 'HP',
      unitId: 'u1',
      sellPrice: 1000000,
      serialTracking: SerialTracking.unique,
    );
    final lines = [
      ...basket(),
      const CartLine(
        id: 'l3',
        product: phone,
        qty: 1,
        serials: [CartSerial(number: 'IMEI-1', serialNumberId: 's1')],
      ),
    ];
    BillSale bill({bool? serials}) => cartBillSale(
          lines: lines,
          transactionPromotions: const [],
          summary: summarizeCart(lines, const [], const BillDiscount(), null),
          printedAt: '2026-12-09T12:30:00.000Z',
          serials: serials ?? true,
        );
    PendingSale queued({bool? serials}) => buildPendingSale(
          clientRef: 'REF',
          companyId: 'c',
          outletId: 'o',
          cashierId: 'u',
          shiftId: null,
          transactionDate: '2026-12-09',
          lines: lines,
          payments: const [
            POSTenderDTO(method: POSTenderMethod.cash, amount: 2000000),
          ],
          discountAmount: 0,
          serials: serials ?? true,
        );

    test('the bill carries them', () {
      expect(
        bill().invoiceItems!.last.serials!.single.number,
        'IMEI-1',
      );
      expect(bill().invoiceItems!.first.serials, isNull);
    });

    test('the queued receipt carries them', () {
      expect(
        queued().receipt.items.last.serialNumbers!.single.number,
        'IMEI-1',
      );
    });

    test('neither carries them while the add-on is off', () {
      expect(bill(serials: false).invoiceItems!.last.serials, isNull);
      expect(queued(serials: false).receipt.items.last.serialNumbers, isNull);
    });
  });
}
