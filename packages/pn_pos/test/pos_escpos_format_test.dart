/*
 * Copyright (c) Portalnesia - All Rights Reserved
 * Unauthorized copying of this file, via any medium is strictly prohibited
 * Proprietary and confidential
 * Written by Putu Aditya <aditya@portalnesia.com>
 */

import 'dart:convert';
import 'dart:io';
import 'dart:typed_data';

import 'package:pn_pos/src/datetime.dart';
import 'package:pn_pos/src/escpos.dart';
import 'package:pn_pos/src/escpos_pdf_layout.dart';
import 'package:pn_pos/src/format.dart';
import 'package:pn_pos/src/pos_bill.dart';
import 'package:pn_pos/src/pos_cart.dart';
import 'package:pn_pos/src/pos_escpos_format.dart';
import 'package:pn_pos/src/pos_print_category.dart';
import 'package:pn_pos/src/pos_promotion.dart';
import 'package:pn_pos/src/pos_receipt.dart';
import 'package:pn_pos/src/tax_presentation.dart';
import 'package:pn_types/src/pos.dart';
import 'package:pn_types/src/pos_promotion.dart';
import 'package:pn_types/src/pos_serial.dart';
import 'package:test/test.dart';

import 'mie_cart.dart';
import 'pizza_cart.dart';
import 'receipt_golden_cases.dart';

// Oracle port of `finnesia-monorepo/apps/web/src/lib/pos-escpos-format.test.ts`.
// Inputs and expectations are copied unchanged; only the syntax changed
// (describe/it -> group/test, toEqual -> equals). 38 cases, plus 6 added below, plus the
// later oracle groups ported where they appear (e.g. "method names the server resolved").
//
// Verified against the running source rather than only against the oracle: a probe ran
// every added case through the TypeScript formatter and its byte output was compared with
// this port's, byte for byte. The oracle is the only source for this module — it covers all
// three formatters (`cross-repo.md` §5.1).
//
// Deliberate divergence (fix/pos-printer-tear-margin): the manual-tear margins are bare LFs
// (2 on top, [defaultTearFeedLines] or the chosen count at the tail) instead of ESC d 2 /
// ESC d 5, which a Kassen RPP02N ignored. The three "pads manual-tear" oracle cases and the
// test-page case assert the LF bytes here; the web formatter still sends ESC d until its
// oracle is changed the same way (`cross-repo.md` §2.1).

String _decode(Uint8List bytes) => utf8.decode(bytes);

/// [count] bare line feeds: the manual-tear margin every ESC/POS printer honours.
Uint8List _lf(int count) => Uint8List.fromList(List.filled(count, 0x0a));

/// ESC d n anywhere in [bytes]. Some firmware ignores it (Star reads it as a cut, ignored on
/// tear-bar models), which left the footer inside a Kassen RPP02N.
/// A manual-tear ticket without its LF margins: ESC @, then everything between the two
/// top-padding LFs and the default tear feed. Row indexes and blank-row checks read this.
String _bodyOf(Uint8List bytes) => _decode(Uint8List.fromList([
      ...bytes.sublist(0, 2),
      ...bytes.sublist(4, bytes.length - defaultTearFeedLines),
    ]));

/// A row as it lands on paper: without the ESC @ / ESC a n / ESC E n commands in front of it.
String _visible(String row) =>
    row.replaceAll(RegExp(r'\x1b@|\x1b[aE][\x00-\x02]'), '');

/// The rows of a named discount printed by [formatReceiptEscPos] at [columns]: everything after
/// the row that starts with [after], up to and including the row that ends with [amount].
List<String> _namedAmountRows(
  Uint8List bytes, {
  required String after,
  required String amount,
}) {
  final rows = _bodyOf(bytes).split('\n').map(_visible).toList();
  final start = rows.indexWhere((r) => r.startsWith(after));
  final end = rows.indexWhere((r) => r.endsWith(amount), start + 1);
  expect(start, greaterThan(-1), reason: 'no row starts with "$after"');
  expect(end, greaterThan(start), reason: 'no row ends with "$amount"');
  return rows.sublist(start + 1, end + 1);
}

bool _hasEscFeed(Uint8List bytes) {
  for (var i = 0; i + 1 < bytes.length; i++) {
    if (bytes[i] == 0x1b && bytes[i + 1] == 0x64) return true;
  }
  return false;
}

// The source's one-argument callbacks: the name the server resolved reaches them as a second
// argument they ignore, so every older case prints exactly as before.
String _methodLabel(String method, String? _) => 'Metode $method';
String _paidByMethodLabel(String method, String? _) => 'Bayar (Metode $method)';
String _discountPercentLabel(String percent) => 'Diskon ($percent%)';
String _discountDetailLabel(String detail) => 'Diskon ($detail)';
String _initialDiscountLabel(
  POSInitialDiscountSource? source,
  String label,
  String value,
) =>
    switch (source) {
      POSInitialDiscountSource.customer => 'Diskon pelanggan $value',
      POSInitialDiscountSource.product => 'Diskon barang $value',
      _ => 'Diskon $label $value',
    };

const receiptLabels = ReceiptEscPosLabels(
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
  tenderMethod: _methodLabel,
  paidByMethod: _paidByMethodLabel,
  taxIncludedNote: 'Termasuk PPN',
  note: 'Catatan',
  discountPercent: _discountPercentLabel,
  discountDetail: _discountDetailLabel,
  initialDiscount: _initialDiscountLabel,
  finnesiaBranding: 'finnesia.com',
);

/// Mirrors the source test's `item(over)` builder. The source casts with
/// `as SalesInvoiceItem` because the real type has twenty-odd fields the formatter never
/// touches; the Dart [InvoiceItem] record declares only the seven that are read.
InvoiceItem invoiceItem({
  String id = 'itm_1',
  String? productName = 'Kopi Susu',
  String? description,
  num quantity = 1,
  num price = 10000,
  num lineSubtotal = 10000,
  num lineTotal = 10000,
  String? note,
  num? discountAmount,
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
      serials: serials,
      soldUnit: null,
    );

PaymentLine payment(String method, num amount, [String? methodName]) =>
    (method: method, methodName: methodName, amount: amount);

ReceiptSale receiptSale({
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
      invoiceItems: _saleOf(invoiceItems ?? [invoiceItem()]),
      taxItems: taxItems,
      payments: payments,
      promotionDiscountAmount: promotionDiscountAmount,
      promotions: promotions,
    );

/// The lines of a sale: with their add-ons when the caller has them, else without any.
InvoiceItems _saleOf(List<InvoiceItem> items) =>
    items is InvoiceItems ? items : InvoiceItems.plain(items);

/// The rows between the first two dividers of a slip: its goods.
List<String> _goodsOf(Uint8List bytes, [int columns = 32]) =>
    _decode(bytes).split('${'-' * columns}\n')[1].trimRight().split('\n');

/// The rows under the divider of a kitchen ticket.
List<String> _ticketRows(TicketLines lines, [int columns = 32]) {
  final text = _decode(formatCategoryTicketEscPos(
    'Makanan',
    lines,
    null,
    null,
    CategoryTicketEscPosLabels(
      noItems: 'Kosong',
      tableNumber: 'Meja',
      queueNumber: 'Antrian',
      note: 'Catatan',
      forMenu: (menu) => 'untuk $menu',
    ),
    null,
    null,
    null,
    columns,
  ));
  return text.split('${'-' * columns}\n')[1].trimRight().split('\n');
}

void main() {
  setUpAll(() async {
    await initializePosDateTime();
    initializePosNumberFormat();
  });

  // KONTRAK-TAHAP1 K7.1 (`plan/addon-varian-menu`). The web prints the same rows.
  group('add-ons and text choices on paper', () {
    List<InvoiceItem> sold(List<CartLine> lines) =>
        invoiceItemsOf(lines.map(cartReceiptItem));
    List<String> goods(List<InvoiceItem> items, [int columns = 32]) => _goodsOf(
          formatReceiptEscPos(
            receiptSale(invoiceItems: items),
            'Barang',
            receiptLabels,
            null,
            null,
            columns,
          ),
          columns,
        );
    CartLine renamed(CartLine l, String name) =>
        l.copyWith(product: l.product.copyWith(name: name));

    test('the receipt puts every add-on under its menu', () {
      expect(goods(sold(pizzas)), [
        'Margherita Pizza',
        '  Catatan: potong 8',
        '2 x Rp 50.000         Rp 100.000',
        'Diskon                -Rp 10.000',
        '  - Tidak pedas',
        '  - 2x Es batu',
        '  + Telur',
        '    2 x Rp 10.000      Rp 20.000',
        'Margherita Pizza',
        '1 x Rp 50.000          Rp 50.000',
        '  + 2x Es Teh',
        'Margherita Pizza',
        '1 x Rp 50.000          Rp 50.000',
        '  + Keju',
        '    1 x Rp 8.000        Rp 8.000',
        '    Diskon             -Rp 4.000',
        'Margherita Pizza',
        '1 x Rp 50.000          Rp 50.000',
      ]);
    });

    test('the bill prints the same goods, and the same total', () {
      const discount = BillDiscount();
      final bill = cartBillSale(
        lines: pizzas,
        transactionPromotions: const [],
        summary: summarizeCart(pizzas, const [], discount, null),
        printedAt: '2026-12-23T12:30:00.000Z',
      );
      final bytes = formatBillEscPos(
        bill,
        'Barang',
        const BillEscPosLabels(
          title: 'TAGIHAN',
          customer: 'Pelanggan',
          receipt: receiptLabels,
        ),
      );
      expect(_goodsOf(bytes), goods(sold(pizzas)));
      // 250.000 - 10.000 for the pizzas, 20.000 of eggs, 4.000 of cheese.
      expect(bill.grandTotal, 264000);
      expect(_decode(bytes), contains('Rp 264.000'));
    });

    test('a promotion on an add-on is named under the add-on', () {
      final lines = [
        pizzas[0]
            .copyWith(menuChoices: null, note: null, discountPercent: null),
        pizzas[1].copyWith(
          discountFormula: '20',
          promotions: const [
            AppliedLinePromo(
              promotionId: 'x',
              name: 'Promo Topping Akhir Tahun Meriah',
              formula: '20',
              sequence: 1,
              discountAmount: 4000,
              allowOtherDiscounts: true,
            ),
          ],
        ),
      ];
      expect(goods(sold(lines)).skip(2), [
        '  + Telur',
        '    2 x Rp 10.000      Rp 20.000',
        '    Promo Topping Akhir Tahun',
        '    Meriah',
        '                       -Rp 4.000',
      ]);
    });

    test('the indent counts when a discount name is fitted on one row', () {
      // 20 characters and the amount fit 32 columns, but not behind the indent.
      final lines = [
        pizzas[6].copyWith(id: 'a'),
        pizzas[1].copyWith(
          discountFormula: '20',
          promotions: const [
            AppliedLinePromo(
              promotionId: 'x',
              name: 'Promo Topping Meriah',
              formula: '20',
              sequence: 1,
              discountAmount: 4000,
              allowOtherDiscounts: true,
            ),
          ],
        ),
      ];
      expect(goods(sold(lines)).skip(4), [
        '    Promo Topping Meriah',
        '                       -Rp 4.000',
      ]);
    });

    test('a tiered discount that does not fit goes under the add-on, wrapped',
        () {
      final lines = [
        pizzas[6].copyWith(id: 'a'),
        pizzas[1].copyWith(
          discountFormula: '10+5+2.5+#1500',
          discountAmount: 4878,
        ),
      ];
      expect(goods(sold(lines)).skip(4), [
        '    Diskon             -Rp 4.878',
        '      Diskon (10% + 5% + 2,5% +',
        '      Rp 1.500)',
      ]);
    });

    test('long names wrap under their own sign at 32 and 48 columns', () {
      final lines = [
        pizzas[0].copyWith(
          note: null,
          discountPercent: null,
          menuChoices: [
            pizzas[0].menuChoices!.last.copyWith(
                  name: 'Es batu dipisah dalam gelas plastik besar tertutup',
                ),
          ],
        ),
        renamed(pizzas[1], 'Telur Mata Sapi Setengah Matang Dengan Lada Hitam'),
        renamed(
          pizzas[3],
          'Es Teh Manis Jumbo Gelas Besar Bonus Akhir Tahun',
        ).copyWith(addon: pizzas[3].addon!.copyWith(parentId: 'a')),
      ];
      expect(goods(sold(lines)).skip(2), [
        '  - 2x Es batu dipisah dalam',
        '    gelas plastik besar tertutup',
        '  + Telur Mata Sapi Setengah',
        '    Matang Dengan Lada Hitam',
        '    2 x Rp 10.000      Rp 20.000',
        '  + 2x Es Teh Manis Jumbo Gelas',
        '    Besar Bonus Akhir Tahun',
      ]);
      expect(goods(sold(lines), 48).skip(2), [
        '  - 2x Es batu dipisah dalam gelas plastik besar',
        '    tertutup',
        '  + Telur Mata Sapi Setengah Matang Dengan Lada',
        '    Hitam',
        '    2 x Rp 10.000                      Rp 20.000',
        '  + 2x Es Teh Manis Jumbo Gelas Besar Bonus',
        '    Akhir Tahun',
      ]);
    });

    test('an add-on whose menu is gone prints as a line of its own', () {
      expect(goods(sold([pizzas[1], pizzas[6]])), [
        'Telur',
        '2 x Rp 10.000          Rp 20.000',
        'Margherita Pizza',
        '1 x Rp 50.000          Rp 50.000',
      ]);
    });

    test('the kitchen gets each add-on with its dish, the bar its own', () {
      final [kitchen, bar] = groupByCategory(cartLinesWithCategory(
        pizzas,
        'Tanpa Kategori',
      ));
      expect(_ticketRows(kitchen.lines), [
        'Margherita Pizza              x2',
        '  Catatan: potong 8',
        '  - Tidak pedas',
        '  - 2x Es batu',
        '  + 2x Telur',
        'Margherita Pizza              x1',
        'Margherita Pizza              x1',
        '  + 1x Keju',
        'Margherita Pizza              x1',
      ]);
      expect(_ticketRows(bar.lines), [
        'Es Teh                        x2',
        '  untuk Margherita Pizza',
      ]);
    });

    test('long names wrap on the ticket too', () {
      final lines = [
        renamed(pizzas[0], 'Margherita Pizza Keju Mozarella Ekstra Besar')
            .copyWith(note: null, menuChoices: null),
        renamed(pizzas[1], 'Telur Mata Sapi Setengah Matang Dengan Lada Hitam'),
        pizzas[3].copyWith(addon: pizzas[3].addon!.copyWith(parentId: 'a')),
      ];
      final [kitchen, bar] =
          groupByCategory(cartLinesWithCategory(lines, 'Tanpa Kategori'));
      expect(_ticketRows(kitchen.lines).skip(1), [
        '  + 2x Telur Mata Sapi Setengah',
        '    Matang Dengan Lada Hitam',
      ]);
      expect(_ticketRows(bar.lines), [
        'Es Teh                        x2',
        '  untuk Margherita Pizza Keju',
        '  Mozarella Ekstra Besar',
      ]);
      expect(_ticketRows(kitchen.lines, 48).skip(1), [
        '  + 2x Telur Mata Sapi Setengah Matang Dengan',
        '    Lada Hitam',
      ]);
    });

    test('without a word for it the ticket still names the menu', () {
      final bar = groupByCategory(cartLinesWithCategory(pizzas, '-')).last;
      final text = _decode(formatCategoryTicketEscPos(
        bar.name,
        bar.lines,
        null,
        null,
        const CategoryTicketEscPosLabels(
          noItems: 'Kosong',
          tableNumber: 'Meja',
          queueNumber: 'Antrian',
          note: 'Catatan',
        ),
      ));
      expect(text, contains('\n  Margherita Pizza\n'));
    });
  });

  // Port of `describe('promotions and starting discount on the printed receipt')`.
  group('promotions and starting discount on the printed receipt', () {
    ReceiptSale promoted() => receiptSale(
          subtotal: 16758,
          discountAmount: 6000,
          grandTotal: 10758,
          promotionDiscountAmount: 5000,
          promotions: const [
            SalesInvoicePromotion(
              id: 't2',
              promotionId: 'prm_t',
              promotionName: 'Belanja Hemat',
              sequence: 1,
              formula: '#5000',
              discountAmount: 5000,
            ),
          ],
          invoiceItems: [
            invoiceItem(
              quantity: 2,
              price: 10000,
              discountFormula: '10+5+2',
              manualDiscountFormula: '5+2',
              initialDiscountFormula: '5',
              initialDiscountSource: POSInitialDiscountSource.adjustment,
              initialDiscountLabel: 'Grosir',
              lineTotal: 16758,
              promotions: const [
                SalesInvoicePromotion(
                  id: 't1',
                  invoiceItemId: 'itm_1',
                  promotionId: 'prm_1',
                  promotionName: 'Promo Kopi',
                  sequence: 1,
                  formula: '10',
                  discountAmount: 2000,
                ),
              ],
            ),
          ],
        );

    test('names the promotion and the starting discount, never the formula',
        () {
      final text =
          _decode(formatReceiptEscPos(promoted(), 'Barang', receiptLabels));
      expect(text, contains('Promo Kopi'));
      expect(text, contains('-Rp 2.000'));
      expect(text, contains('Diskon Grosir 5%'));
      expect(text, contains('-Rp 900'));
      expect(text, contains('Diskon (2%)'));
      expect(text, isNot(contains('10+5+2')));
    });

    test(
        'prints the transaction promotion above the cashier bill discount, which keeps its own amount',
        () {
      final text =
          _decode(formatReceiptEscPos(promoted(), 'Barang', receiptLabels));
      final promo = text.indexOf('Belanja Hemat');
      final bill = text.indexOf('-Rp 1.000');
      expect(promo, greaterThan(-1));
      expect(bill, greaterThan(promo));
      expect(text, contains('-Rp 5.000'));
    });

    // Not in the oracle: a name too long for one row is wrapped above its amount, not cut,
    // so the customer still reads which promotion it was.
    //
    // Every row is checked against the exact paper width: the name rows stay inside it, and the
    // amount row is the amount alone, right-aligned to the last column. The names are chosen
    // so a wrap two columns too wide would put 34 characters on the first row at 32 columns.
    const longLineName = 'Diskon Besar Akhir Tahun Kopi Susu Aren';
    const longBillName =
        'Diskon Besar Akhir Tahun Kopi Susu Gula Aren Spesial Natal';
    const fittingName = 'Promo Akhir Tahun Kopi Susu Gula Aren';

    ReceiptSale longLinePromo([String name = longLineName]) => receiptSale(
          invoiceItems: [
            invoiceItem(
              promotions: [
                SalesInvoicePromotion(
                  id: 't1',
                  invoiceItemId: 'itm_1',
                  promotionId: 'prm_1',
                  promotionName: name,
                  sequence: 1,
                  formula: '10',
                  discountAmount: 1000,
                ),
              ],
            ),
          ],
        );

    ReceiptSale longBillPromo() => receiptSale(
          discountAmount: 2500,
          grandTotal: 7500,
          promotionDiscountAmount: 2500,
          promotions: const [
            SalesInvoicePromotion(
              id: 't2',
              promotionId: 'prm_t',
              promotionName: longBillName,
              sequence: 1,
              formula: '#2500',
              discountAmount: 2500,
            ),
          ],
        );

    void expectWrappedAbove(
      List<String> rows, {
      required String name,
      required String amount,
      required int columns,
    }) {
      // The name does not fit beside the amount, so it sits on its own rows above it: more
      // than one exactly when it is longer than the paper is wide.
      final nameRows = rows.sublist(0, rows.length - 1);
      expect(nameRows.length, name.length > columns ? greaterThan(1) : 1);
      for (final row in nameRows) {
        expect(row.length, lessThanOrEqualTo(columns), reason: '"$row"');
      }
      expect(nameRows.join(' '), equals(name));
      expect(rows.last, equals('${' ' * (columns - amount.length)}$amount'));
      expect(rows.last.length, equals(columns));
    }

    for (final columns in const [32, 42, 48]) {
      test(
          'wraps a long line promotion name above its amount at $columns columns',
          () {
        final rows = _namedAmountRows(
          formatReceiptEscPos(
              longLinePromo(), 'Barang', receiptLabels, null, null, columns),
          after: '1 x Rp 10.000',
          amount: '-Rp 1.000',
        );
        expectWrappedAbove(rows,
            name: longLineName, amount: '-Rp 1.000', columns: columns);
      });
    }

    test(
        'keeps a line promotion name that fits at 48 columns on its amount row',
        () {
      final rows = _namedAmountRows(
        formatReceiptEscPos(longLinePromo(fittingName), 'Barang', receiptLabels,
            null, null, 48),
        after: '1 x Rp 10.000',
        amount: '-Rp 1.000',
      );
      expect(rows, hasLength(1));
      expect(
        rows.single,
        equals('$fittingName${' ' * (48 - fittingName.length - 9)}-Rp 1.000'),
      );
    });

    for (final columns in const [32, 42, 48]) {
      test(
          'wraps a long transaction promotion name above its amount at $columns columns',
          () {
        final rows = _namedAmountRows(
          formatReceiptEscPos(
              longBillPromo(), 'Barang', receiptLabels, null, null, columns),
          after: 'Subtotal',
          amount: '-Rp 2.500',
        );
        expectWrappedAbove(rows,
            name: longBillName, amount: '-Rp 2.500', columns: columns);
      });
    }
  });

  // Port of the tax-inclusive cases in `pos-escpos-format.test.ts` (same inputs, same
  // expectations), plus the row order the web receipt prints them in.
  group('tax-inclusive prices on the printed receipt', () {
    test(
        'tax-inclusive sale: no Pajak row, an inclusive note carries the tax already inside',
        () {
      final text = _decode(formatReceiptEscPos(
        receiptSale(
          subtotal: 9000,
          taxAmount: 1000,
          grandTotal: 10000,
          invoiceItems: [
            invoiceItem(lineSubtotal: 9000, lineTotal: 10000),
          ],
          taxItems: [(isTaxInclusive: true, lineTax: 1000)],
        ),
        'Barang',
        receiptLabels,
      ));
      expect(text, contains('Termasuk PPN'));
      expect(text, contains('Rp 1.000'));
      expect(text, isNot(contains('Pajak')));
      expect(text, contains('Rp 10.000'));
    });

    test('tax-exclusive sale keeps the Pajak row and prints no inclusive note',
        () {
      final text = _decode(formatReceiptEscPos(
        receiptSale(
          subtotal: 9000,
          taxAmount: 1000,
          grandTotal: 10000,
          invoiceItems: [invoiceItem(lineSubtotal: 9000, lineTotal: 10000)],
          taxItems: [(isTaxInclusive: false, lineTax: 1000)],
        ),
        'Barang',
        receiptLabels,
      ));
      expect(text, contains('Pajak'));
      expect(text, isNot(contains('Termasuk PPN')));
    });

    test(
        'mixed card: Pajak row carries only the exclusive tax, note carries the inclusive tax',
        () {
      final text = _decode(formatReceiptEscPos(
        receiptSale(
          subtotal: 9000,
          taxAmount: 1550,
          grandTotal: 10550,
          invoiceItems: [
            invoiceItem(id: 'itm_1', lineSubtotal: 9000, lineTotal: 10000),
            invoiceItem(id: 'itm_2', lineSubtotal: 0, lineTotal: 550),
          ],
          taxItems: [
            (isTaxInclusive: true, lineTax: 1000),
            (isTaxInclusive: false, lineTax: 550),
          ],
        ),
        'Barang',
        receiptLabels,
      ));
      expect(text, contains('Termasuk PPN'));
      expect(text, contains('Rp 1.000'));
      expect(text, contains('Pajak'));
      expect(text, contains('Rp 550'));
      expect(text, contains('Rp 10.550'));
    });

    // Not in the oracle: the rows' order and their exact text, as the web receipt has them
    // (`pos-escpos-format.ts`): bill discount, then the added tax, then the inclusive note,
    // then Total.
    test(
        'prints the added tax, then the inclusive note, between the discount and Total',
        () {
      final rows = _bodyOf(formatReceiptEscPos(
        receiptSale(
          subtotal: 10000,
          discountAmount: 500,
          taxAmount: 1550,
          grandTotal: 10050,
          invoiceItems: [
            invoiceItem(id: 'itm_1', lineTotal: 10000),
            invoiceItem(id: 'itm_2', lineTotal: 550),
          ],
          taxItems: [
            (isTaxInclusive: true, lineTax: 1000),
            (isTaxInclusive: false, lineTax: 550),
          ],
        ),
        'Barang',
        receiptLabels,
        null,
        null,
        32,
      )).split('\n').map(_visible).toList();
      final discount = rows.indexWhere((r) => r.endsWith('-Rp 500'));
      expect(rows[discount + 1], equals('Pajak${' ' * 21}Rp 550'));
      expect(rows[discount + 2], equals('Termasuk PPN${' ' * 12}Rp 1.000'));
      expect(rows[discount + 3], startsWith('Total'));
    });

    test('a sale without line detail prints its whole tax as added', () {
      final text = _decode(formatReceiptEscPos(
        receiptSale(taxAmount: 1000, grandTotal: 11000),
        'Barang',
        receiptLabels,
      ));
      expect(text, contains('Pajak'));
      expect(text, isNot(contains('Termasuk PPN')));
    });
  });

  // Port of `describe('line discount formula on the printed receipt')`.
  group('line discount formula on the printed receipt', () {
    InvoiceItem formulaItem(String? formula) => invoiceItem(
          productName: 'Nasi Goreng',
          quantity: 3,
          price: 10000,
          discountFormula: formula,
          discountAmount: 1100,
        );

    test('prints the formula in display form as the line discount label', () {
      final text = _decode(formatReceiptEscPos(
        receiptSale(invoiceItems: [formulaItem('2+#1500')]),
        'Barang',
        receiptLabels,
      ));
      expect(text, contains('Diskon (2% + Rp 1.500)'));
      expect(text, contains('-Rp 1.100'));
    });

    test('keeps the plain label for a line stored without a formula', () {
      final text = _decode(formatReceiptEscPos(
        receiptSale(invoiceItems: [formulaItem(null)]),
        'Barang',
        receiptLabels,
      ));
      expect(text, isNot(contains('Diskon (')));
      expect(text, contains('Diskon'));
    });

    // A truncated formula would tell the customer the wrong discount, so one that does not
    // fit beside the amount moves to its own wrapped rows.
    test('keeps a long formula whole by wrapping it inside the paper width',
        () {
      final text = _bodyOf(formatReceiptEscPos(
        receiptSale(invoiceItems: [formulaItem('1+2+3+4+5+6+7+8+9+10')]),
        'Barang',
        receiptLabels,
        null,
        null,
        32,
      ));
      final rows = text.split('\n');
      final start = rows
          .indexWhere((r) => r.startsWith('Diskon') && r.endsWith('-Rp 1.100'));
      expect(rows[start],
          'Diskon${' ' * (32 - 'Diskon'.length - '-Rp 1.100'.length)}-Rp 1.100');
      final wrapped = <String>[];
      for (var i = start + 1;
          i < rows.length && rows[i].startsWith('  ');
          i++) {
        expect(rows[i].length, lessThanOrEqualTo(32));
        wrapped.add(rows[i].trim());
      }
      expect(wrapped.join(' '),
          'Diskon (1% + 2% + 3% + 4% + 5% + 6% + 7% + 8% + 9% + 10%)');
    });
  });

  group('formatReceiptEscPos', () {
    // Changed from the oracle (fix/pos-printer-tear-margin): the margins were ESC d 2 / ESC d 5.
    test('manual-tear mode ends with the default tear feed as bare LFs', () {
      final arr = formatReceiptEscPos(receiptSale(), 'Barang', receiptLabels);
      expect(arr.sublist(arr.length - defaultTearFeedLines - 1),
          equals(Uint8List.fromList([0x0a, ..._lf(defaultTearFeedLines)])));
      expect(_hasEscFeed(arr), isFalse);
    });

    test('starts with init plus two LFs of top padding', () {
      final arr = formatReceiptEscPos(receiptSale(), 'Barang', receiptLabels);
      expect(arr.sublist(0, 4),
          equals(Uint8List.fromList([0x1b, 0x40, 0x0a, 0x0a])));
    });

    test('manual-tear mode feeds the requested tear margin', () {
      final arr = formatReceiptEscPos(
        receiptSale(),
        'Barang',
        receiptLabels,
        null,
        null,
        32,
        false,
        10,
      );
      expect(arr.sublist(arr.length - 11),
          equals(Uint8List.fromList([0x0a, ..._lf(10)])));
      expect(arr[arr.length - 12], isNot(0x0a));
    });

    test('cutter mode ignores the tear margin and still ends with the cut', () {
      final arr = formatReceiptEscPos(
        receiptSale(),
        'Barang',
        receiptLabels,
        null,
        null,
        32,
        true,
        10,
      );
      expect(arr.sublist(0, 3), equals(Uint8List.fromList([0x1b, 0x40, 0x1b])));
      expect(arr.sublist(arr.length - 5),
          equals(Uint8List.fromList([0x0a, 0x1d, 0x56, 66, 0])));
    });

    test('includes the sale number, item name and total', () {
      final text =
          _decode(formatReceiptEscPos(receiptSale(), 'Barang', receiptLabels));
      expect(text, contains('PS/001'));
      expect(text, contains('Kopi Susu'));
      expect(text, contains('Total'));
      expect(text, contains('Rp 10.000'));
    });

    test('prints no Grand Total row — Total is the single bill total', () {
      final text =
          _decode(formatReceiptEscPos(receiptSale(), 'Barang', receiptLabels));
      expect(text, isNot(contains('Grand Total')));
      expect(RegExp('Total').allMatches(text).length, equals(1));
    });

    test(
        'keeps subtotal and Total in one section, Total before the tender rows',
        () {
      final text = _decode(formatReceiptEscPos(
        receiptSale(
          subtotal: 100000,
          grandTotal: 90000,
          discountAmount: 10000,
          payments: [payment('CASH', 50000), payment('TRANSFER', 40000)],
        ),
        'Barang',
        receiptLabels,
      ));
      final subtotalIndex = text.indexOf('Subtotal');
      final totalIndex = text.indexOf('Total');
      final firstTenderIndex = text.indexOf('Bayar (Metode');
      expect(subtotalIndex, greaterThan(-1));
      expect(totalIndex, greaterThan(subtotalIndex));
      expect(firstTenderIndex, greaterThan(totalIndex));
      expect(text, contains('Diskon'));
    });

    test('leaves a blank line after Total before the tender rows', () {
      final text = _decode(formatReceiptEscPos(
        receiptSale(payments: [payment('CASH', 10000)]),
        'Barang',
        receiptLabels,
      ));
      // Raw bytes: the Total row is bold, so its line ends with bold-off
      // (ESC E 0) followed by one blank line-feed before the tender rows. The
      // Subtotal row above is not bold, so only Total matches this.
      final esc = String.fromCharCode(0x1b);
      final nul = String.fromCharCode(0);
      expect(text, contains('Total${' ' * 18}Rp 10.000\n${esc}E$nul\n'));
    });

    test('separates the footer with a blank line, not a divider', () {
      final text = _decode(formatReceiptEscPos(
        receiptSale(),
        'Barang',
        receiptLabels,
        'Terima kasih\nSampai jumpa',
      ));
      final lines = text.split('\n');
      final footerIndex = lines.indexWhere((l) => l.contains('Terima kasih'));
      expect(footerIndex, greaterThan(0));
      expect(lines[footerIndex - 1], equals(''));
    });

    test('prints the table number only when present', () {
      final withTable = _decode(formatReceiptEscPos(
        receiptSale(tableNumber: 'A1'),
        'Barang',
        receiptLabels,
      ));
      expect(withTable, contains('No. Meja: A1'));

      final withoutTable =
          _decode(formatReceiptEscPos(receiptSale(), 'Barang', receiptLabels));
      expect(withoutTable, isNot(contains('No. Meja')));
    });

    test('prints the queue number only when present', () {
      final withQueue = _decode(formatReceiptEscPos(
        receiptSale(queueNumber: '12'),
        'Barang',
        receiptLabels,
      ));
      expect(withQueue, contains('No. Antrian: 12'));

      final withoutQueue =
          _decode(formatReceiptEscPos(receiptSale(), 'Barang', receiptLabels));
      expect(withoutQueue, isNot(contains('No. Antrian')));
    });

    // Single payment method: the header names the method, the body just shows Total —
    // no per-method loop row (that only exists for a split payment now).
    test(
        'single cash payment: header names the method, body shows Total + Bayar + Kembali',
        () {
      final text = _decode(formatReceiptEscPos(
        receiptSale(payments: [payment('CASH', 10000)]),
        'Barang',
        receiptLabels,
      ));
      expect(text, contains('Metode: Metode CASH'));
      expect(text, contains('Total'));
      expect(text, contains('Bayar'));
      expect(text, contains('Kembali'));
      expect(text, isNot(contains('Bayar (Metode CASH)')));
    });

    test(
        'single non-cash payment: header names the method, body shows only Total',
        () {
      final text = _decode(formatReceiptEscPos(
        receiptSale(payments: [payment('TRANSFER', 10000)]),
        'Barang',
        receiptLabels,
      ));
      expect(text, contains('Metode: Metode TRANSFER'));
      expect(text, contains('Total'));
      expect(text, isNot(contains('Bayar')));
      expect(text, isNot(contains('Kembali')));
    });

    // A pure KOMPLIMEN sale is still a single payment, just not cash: only Total prints.
    test('single complimentary payment: no Bayar/Kembali', () {
      final text = _decode(formatReceiptEscPos(
        receiptSale(payments: [payment('KOMPLIMEN', 10000)]),
        'Barang',
        receiptLabels,
      ));
      expect(text, isNot(contains('Bayar')));
      expect(text, isNot(contains('Kembali')));
    });

    test(
        'split payment with cash: no header method line, Total once, a Bayar row per method, Kembali once',
        () {
      final text = _decode(formatReceiptEscPos(
        receiptSale(
          payments: [payment('CASH', 4000), payment('TRANSFER', 6000)],
        ),
        'Barang',
        receiptLabels,
      ));
      expect(text, isNot(contains('Metode:')));
      expect(text, contains('Bayar (Metode CASH)'));
      expect(text, contains('Bayar (Metode TRANSFER)'));
      expect(RegExp('Kembali').allMatches(text).length, equals(1));
    });

    test('split payment without cash: Bayar rows per method, no Kembali', () {
      final text = _decode(formatReceiptEscPos(
        receiptSale(
          payments: [payment('TRANSFER', 4000), payment('EDC', 6000)],
        ),
        'Barang',
        receiptLabels,
      ));
      expect(text, contains('Bayar (Metode TRANSFER)'));
      expect(text, contains('Bayar (Metode EDC)'));
      expect(text, isNot(contains('Kembali')));
    });

    test('marks a void sale', () {
      final text = _decode(formatReceiptEscPos(
          receiptSale(status: 'VOID'), 'Barang', receiptLabels));
      expect(text, contains('DIBATALKAN'));
    });

    test('falls back to the no-items label for an empty invoice', () {
      final text = _decode(formatReceiptEscPos(
        receiptSale(invoiceItems: const []),
        'Barang',
        receiptLabels,
      ));
      expect(text, contains('Tidak ada barang'));
    });

    test('prints each line of footer text after everything else', () {
      final text = _decode(formatReceiptEscPos(
        receiptSale(),
        'Barang',
        receiptLabels,
        'Terima kasih\nSampai jumpa',
      ));
      expect(text, contains('Terima kasih'));
      expect(text, contains('Sampai jumpa'));
    });

    test('prints the Finnesia branding line only when passed true', () {
      final without =
          _decode(formatReceiptEscPos(receiptSale(), 'Barang', receiptLabels));
      expect(without, isNot(contains(receiptLabels.finnesiaBranding)));

      final withBranding = _decode(formatReceiptEscPos(
        receiptSale(),
        'Barang',
        receiptLabels,
        null,
        true,
      ));
      expect(withBranding, contains(receiptLabels.finnesiaBranding));
    });

    // ---- Not in the oracle. Each pins a JavaScript semantic Dart lacks, verified by
    // ---- running the source in Node and diffing the bytes against this port.

    test('omits the outlet line when the outlet name is empty', () {
      // `if (sale.outlet?.name)`: JavaScript treats '' as falsy. Dart has no truthiness,
      // so a literal `!= null` port would print an empty line under the title.
      final text = _bodyOf(formatReceiptEscPos(
        receiptSale(outletName: ''),
        'Barang',
        receiptLabels,
      ));
      final esc = String.fromCharCode(0x1b);
      final nul = String.fromCharCode(0);
      final lines = text.split('\n');
      // The sale number follows the title directly — there is no blank row between them.
      expect(lines[1], equals('${esc}E${nul}PS/001'));
      expect(text, isNot(contains('\n\n\n')));
    });

    test('omits the cashier line when the cashier name is empty', () {
      final text = _decode(formatReceiptEscPos(
        receiptSale(cashierName: ''),
        'Barang',
        receiptLabels,
      ));
      expect(text, isNot(contains('Kasir:')));
    });

    test(
        'falls back to transaction_date, and to the raw value when neither parses',
        () {
      // `sale.created_at || sale.transaction_date` — the JavaScript `||` chain. An empty
      // created_at must fall through, not print an empty date row.
      final fallback = _decode(formatReceiptEscPos(
        receiptSale(createdAt: '', transactionDate: '2026-09-09'),
        'Barang',
        receiptLabels,
      ));
      expect(fallback, contains('Sep 2026'));

      // Both empty: the chain evaluates to '' and the date row renders the dash.
      final bothEmpty = _decode(formatReceiptEscPos(
        receiptSale(createdAt: '', transactionDate: ''),
        'Barang',
        receiptLabels,
      ));
      expect(bothEmpty.split('\n').any((l) => l.endsWith('-')), isTrue);

      // Unparsable: formatDateTime returns the value untouched rather than throwing.
      final unparsable = _decode(formatReceiptEscPos(
        receiptSale(createdAt: 'not-a-date'),
        'Barang',
        receiptLabels,
      ));
      expect(unparsable, contains('not-a-date'));
    });

    test('prints an integral quantity without a decimal point', () {
      // The quantity comes from a `numeric(18,4)` column and `jsonDecode` hands Dart a
      // `double` where TypeScript had a plain `number`. Dart's `toString()` would render
      // `2.0` and the customer would read "2.0 x Rp 10.000" where the web app prints "2 x".
      final text = _decode(formatReceiptEscPos(
        receiptSale(invoiceItems: [invoiceItem(quantity: 2.0)]),
        'Barang',
        receiptLabels,
      ));
      expect(text, contains('2 x Rp 10.000'));
      expect(text, isNot(contains('2.0 x')));
    });

    // Half an hour of work a worker billed reads like the amounts beside it.
    test('prints a fraction of a unit with a comma', () {
      final text = _decode(formatReceiptEscPos(
        receiptSale(invoiceItems: [invoiceItem(quantity: 0.5)]),
        'Barang',
        receiptLabels,
      ));
      expect(text, contains('0,5 x Rp 10.000'));
    });
    test('uses the selected width and auto-cutter commands', () {
      final bytes = formatReceiptEscPos(
        receiptSale(),
        'Barang',
        receiptLabels,
        null,
        null,
        48,
        true,
      );
      final text = _decode(bytes);
      expect(text, contains('-' * 48));
      expect(bytes.sublist(0, 2), equals(Uint8List.fromList([0x1b, 0x40])));
      expect(bytes.sublist(bytes.length - 4),
          equals(Uint8List.fromList([0x1d, 0x56, 66, 0])));
      final itemRow = text.split('\n').firstWhere(
            (line) => line.startsWith('1 x Rp 10.000'),
          );
      expect(itemRow.length, 48);
    });

    test('leaves a centered blank line between tenant footer and branding', () {
      final text = _decode(formatReceiptEscPos(
        receiptSale(),
        'Barang',
        receiptLabels,
        'Terima kasih',
        true,
      ));
      final lines = text.split('\n');
      final brandIndex = lines.indexOf(receiptLabels.finnesiaBranding);
      expect(brandIndex, greaterThan(0));
      expect(lines[brandIndex - 1], isEmpty);
      expect(text, contains('${String.fromCharCode(0x1b)}a\u0001Terima kasih'));
    });
  });

  group('formatCategoryTicketEscPos', () {
    PrintableLine line({
      String id = 'l1',
      String name = 'Nasi Goreng',
      num quantity = 2,
      String? note,
    }) =>
        (
          id: id,
          name: name,
          quantity: quantity,
          unit: null,
          categoryKey: 'cat_1',
          categoryName: 'Makanan',
          note: note,
        );

    const categoryLabels = CategoryTicketEscPosLabels(
      noItems: 'Kosong',
      tableNumber: 'No. Meja',
      queueNumber: 'No. Antrian',
      note: 'Catatan',
    );

    test('prints a fraction of a unit with a comma', () {
      final text = _decode(formatCategoryTicketEscPos(
        'Makanan',
        TicketLines.plain([line(quantity: 1.5)]),
        'Outlet Pusat',
        'PS/002',
        categoryLabels,
      ));
      expect(text, contains('x1,5'));
    });

    test(
        'prints the category name, outlet, sale number, and each line with its quantity',
        () {
      final text = _decode(formatCategoryTicketEscPos(
        'Makanan',
        TicketLines.plain([line()]),
        'Outlet Pusat',
        'PS/002',
        categoryLabels,
      ));
      expect(text, contains('Makanan'));
      expect(text, contains('Outlet Pusat'));
      expect(text, contains('PS/002'));
      expect(text, contains('Nasi Goreng'));
      expect(text, contains('x2'));
    });

    test('never prints a price — this is a kitchen ticket, not a bill', () {
      final text = _decode(formatCategoryTicketEscPos(
        'Makanan',
        TicketLines.plain([line(name: 'Ayam Bakar')]),
        null,
        null,
        categoryLabels,
      ));
      expect(text, isNot(contains('Rp')));
    });

    test('falls back to the empty label with no lines', () {
      final text = _decode(formatCategoryTicketEscPos(
        'Makanan',
        TicketLines.plain(const []),
        null,
        null,
        categoryLabels,
      ));
      expect(text, contains('Kosong'));
    });

    test('prints the table number only when present', () {
      final withTable = _decode(formatCategoryTicketEscPos(
        'Makanan',
        TicketLines.plain([line()]),
        null,
        null,
        categoryLabels,
        'A1',
      ));
      expect(withTable, contains('No. Meja: A1'));

      final withoutTable = _decode(formatCategoryTicketEscPos(
        'Makanan',
        TicketLines.plain([line()]),
        null,
        null,
        categoryLabels,
      ));
      expect(withoutTable, isNot(contains('No. Meja')));
    });

    test('prints the queue number only when present', () {
      final withQueue = _decode(formatCategoryTicketEscPos(
        'Makanan',
        TicketLines.plain([line()]),
        null,
        null,
        categoryLabels,
        null,
        '12',
      ));
      expect(withQueue, contains('No. Antrian: 12'));

      final withoutQueue = _decode(formatCategoryTicketEscPos(
        'Makanan',
        TicketLines.plain([line()]),
        null,
        null,
        categoryLabels,
      ));
      expect(withoutQueue, isNot(contains('No. Antrian')));
    });

    test('pads manual-tear tickets without sending a cut command', () {
      final arr = formatCategoryTicketEscPos(
        'Makanan',
        TicketLines.plain([line()]),
        null,
        null,
        categoryLabels,
      );
      expect(arr.sublist(0, 4),
          equals(Uint8List.fromList([0x1b, 0x40, 0x0a, 0x0a])));
      expect(arr.sublist(arr.length - defaultTearFeedLines),
          equals(_lf(defaultTearFeedLines)));
      expect(_hasEscFeed(arr), isFalse);
    });

    test('feeds the requested tear margin on a category ticket', () {
      final arr = formatCategoryTicketEscPos(
        'Makanan',
        TicketLines.plain([line()]),
        null,
        null,
        categoryLabels,
        null,
        null,
        null,
        32,
        false,
        null,
        3,
      );
      expect(arr.sublist(arr.length - 4),
          equals(Uint8List.fromList([0x0a, ..._lf(3)])));
      expect(arr[arr.length - 5], isNot(0x0a));
    });

    // ---- Not in the oracle.

    test('omits the outlet and sale number lines when they are empty strings',
        () {
      // `if (outletName)` / `if (saleNumber)` — falsy in JavaScript, but Dart has no
      // truthiness, so a `!= null` port would print two blank lines before the divider.
      //
      // `now` is injected rather than left to the wall clock. This test used to assert on
      // `Sep 2026` while passing no clock, so it passed only during the month it was written
      // and failed on the first of the next one — the date is the print instant and has
      // nothing to do with what this test is about.
      final text = _bodyOf(formatCategoryTicketEscPos(
        'Makanan',
        TicketLines.plain([line()]),
        '',
        '',
        categoryLabels,
        null,
        null,
        DateTime.utc(2026, 9, 15, 10),
      ));
      final lines = text.split('\n');
      // The date line follows the category directly, so neither the outlet nor the sale
      // number produced a row.
      expect(lines[1], contains('Sep 2026'));
      expect(text, isNot(contains('\n\n\n')));
    });

    test(
        'ends with a blank line and the centred branding when asked, as the web does',
        () {
      const labels = CategoryTicketEscPosLabels(
        noItems: 'Kosong',
        tableNumber: 'No. Meja',
        queueNumber: 'No. Antrian',
        note: 'Catatan',
        finnesiaBranding: 'Finnesia.com\nAplikasi Kasir Otomatis',
      );
      final branded = _decode(formatCategoryTicketEscPos(
        'Makanan',
        TicketLines.plain([line()]),
        null,
        null,
        labels,
        null,
        null,
        DateTime.utc(2026, 9, 15),
        32,
        false,
        true,
      ));
      expect(
        branded,
        contains(
          'x2\n\n${String.fromCharCode(0x1b)}a\u0001'
          'Finnesia.com\nAplikasi Kasir Otomatis\n',
        ),
      );

      final plain = _decode(formatCategoryTicketEscPos(
        'Makanan',
        TicketLines.plain([line()]),
        null,
        null,
        labels,
      ));
      expect(plain, isNot(contains('Finnesia.com')));
    });

    test('prints an integral quantity without a decimal point', () {
      final text = _decode(formatCategoryTicketEscPos(
        'Makanan',
        TicketLines.plain([line(quantity: 2.0)]),
        null,
        null,
        categoryLabels,
      ));
      expect(text, contains('x2'));
      expect(text, isNot(contains('x2.0')));
    });
    test('uses the selected width and cutter profile', () {
      final bytes = formatCategoryTicketEscPos(
        'Makanan',
        TicketLines.plain([line()]),
        null,
        null,
        categoryLabels,
        null,
        null,
        DateTime.utc(2026, 9, 15),
        48,
        true,
      );
      final text = _decode(bytes);
      expect(text, contains('-' * 48));
      expect(bytes.sublist(0, 2), equals(Uint8List.fromList([0x1b, 0x40])));
      expect(bytes.sublist(bytes.length - 4),
          equals(Uint8List.fromList([0x1d, 0x56, 66, 0])));
    });
  });

  ShiftReportSummary summary({
    String number = 'SHIFT/001',
    String? cashierName = 'Budi',
    String? openedAt = '2026-09-09T08:00:00Z',
    num totalSales = 100000,
    num openingCash = 50000,
    Map<String, num> salesByMethod = const {'CASH': 70000, 'QRIS': 30000},
    Map<String, String>? methodNames,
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
        methodNames: methodNames,
        cashOut: cashOut,
        cashDrop: cashDrop,
        nonCashTenders: nonCashTenders,
        productSales: productSales,
      );

  const shiftLabels = ShiftReportEscPosLabels(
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
    tenderMethod: _methodLabel,
    noTenders: 'Tidak ada',
    productsSoldTitle: 'Rincian Produk',
    productsSoldTotal: 'Total Rincian Produk',
    finnesiaBranding: 'finnesia.com',
  );

  const printedAt = '2026-09-09T12:00:00Z';

  const kopiSusu = (
    productName: 'Kopi Susu',
    quantity: 3,
    unit: null,
    unitPrice: 15000,
    total: 45000,
  );

  group('formatShiftReportEscPos', () {
    test('includes the shift number, cashier name, and total sales', () {
      final text =
          _decode(formatShiftReportEscPos(summary(), printedAt, shiftLabels));
      expect(text, contains('SHIFT/001'));
      expect(text, contains('Budi'));
      expect(text, contains('Rp 100.000'));
    });

    test('itemizes each non-cash tender with its sale number and reference',
        () {
      final text =
          _decode(formatShiftReportEscPos(summary(), printedAt, shiftLabels));
      expect(text, contains('PS/010'));
      expect(text, contains('REF1'));
      expect(text, contains('Metode QRIS'));
    });

    test('never lists cash among the non-cash tenders', () {
      final withCashTender = summary(nonCashTenders: const [
        (
          method: 'QRIS',
          methodName: null,
          reference: null,
          amount: 30000,
          saleNumber: 'PS/010',
        ),
      ]);
      final text = _decode(
          formatShiftReportEscPos(withCashTender, printedAt, shiftLabels));
      // "Metode CASH" would only appear if the formatter mistakenly injected cash into the
      // itemized section — the aggregate "Pembayaran" section is allowed to mention it.
      final nonCashSectionStart = text.indexOf(shiftLabels.nonCashPayments);
      expect(
          text.substring(nonCashSectionStart), isNot(contains('Metode CASH')));
    });

    test('falls back to the no-tenders label when the shift took only cash',
        () {
      final text = _decode(formatShiftReportEscPos(
        summary(nonCashTenders: const []),
        printedAt,
        shiftLabels,
      ));
      expect(text, contains('Tidak ada'));
    });

    test(
        'computes the cash deposit total from opening cash, cash sales, and cash out',
        () {
      final text =
          _decode(formatShiftReportEscPos(summary(), printedAt, shiftLabels));
      // opening_cash 50000 + cash sales 70000 - cash_out 5000 - cash_drop 0 = 115000
      expect(text, contains('Rp 115.000'));
    });

    // The per-product breakdown is opt-in (POSPreferences.show_product_sales_summary), so
    // the formatter must stay silent about it unless the caller explicitly passes true —
    // the response always carries product_sales regardless of the preference.
    test('omits the product sales section when showProductSales is not passed',
        () {
      final text = _decode(formatShiftReportEscPos(
        summary(productSales: const [kopiSusu]),
        printedAt,
        shiftLabels,
      ));
      expect(text, isNot(contains('Rincian Produk')));
      expect(text, isNot(contains('Kopi Susu')));
    });

    test('prints a fraction of a product with a comma', () {
      final text = _decode(formatShiftReportEscPos(
        summary(productSales: const [
          (
            productName: 'Jasa Servis',
            quantity: 1.5,
            unit: null,
            unitPrice: 100000,
            total: 150000,
          ),
        ]),
        printedAt,
        shiftLabels,
        true,
      ));
      expect(text, contains('1,5 x Rp 100.000'));
    });

    test(
        'omits the product sales section when showProductSales is true but there is nothing sold',
        () {
      final text = _decode(formatShiftReportEscPos(
        summary(productSales: const []),
        printedAt,
        shiftLabels,
        true,
      ));
      expect(text, isNot(contains('Rincian Produk')));
    });

    test(
        'prints each product with quantity x unit price and the line total when enabled',
        () {
      final text = _decode(formatShiftReportEscPos(
        summary(productSales: const [kopiSusu]),
        printedAt,
        shiftLabels,
        true,
      ));
      expect(text, contains('Rincian Produk'));
      expect(text, contains('Kopi Susu'));
      expect(text, contains('3 x Rp 15.000'));
      expect(text, contains('Rp 45.000'));
    });

    // Reposition (I18): must print above Pembayaran Non Tunai, not after.
    test(
        'places the product sales section before Pembayaran Non Tunai when enabled',
        () {
      final text = _decode(formatShiftReportEscPos(
        summary(productSales: const [kopiSusu]),
        printedAt,
        shiftLabels,
        true,
      ));
      final productIndex = text.indexOf(shiftLabels.productsSoldTitle);
      final nonCashIndex = text.indexOf(shiftLabels.nonCashPayments);
      expect(productIndex, greaterThan(-1));
      expect(nonCashIndex, greaterThan(-1));
      expect(productIndex, lessThan(nonCashIndex));
    });

    // Audit requirement (I18): total sums the product lines themselves, not total_sales —
    // the fixture makes them differ (line sum 65000 vs total_sales 100000) to prove it.
    test(
        'prints a total row after the product list, summed from the product lines themselves',
        () {
      final text = _decode(formatShiftReportEscPos(
        summary(productSales: const [
          kopiSusu,
          (
            productName: 'Roti Bakar',
            quantity: 2,
            unit: null,
            unitPrice: 10000,
            total: 20000,
          ),
        ]),
        printedAt,
        shiftLabels,
        true,
      ));
      expect(text, contains(shiftLabels.productsSoldTotal));
      expect(text, contains('Rp 65.000'));
    });

    test('prints each line of footer text after everything else', () {
      final text = _decode(formatShiftReportEscPos(
        summary(),
        printedAt,
        shiftLabels,
        false,
        'Terima kasih\nSampai jumpa',
      ));
      expect(text, contains('Terima kasih'));
      expect(text, contains('Sampai jumpa'));
    });

    test('separates the footer with a blank line, not a divider', () {
      final text = _decode(formatShiftReportEscPos(
        summary(),
        printedAt,
        shiftLabels,
        false,
        'Terima kasih\nSampai jumpa',
      ));
      final lines = text.split('\n');
      final footerIndex = lines.indexWhere((l) => l.contains('Terima kasih'));
      expect(footerIndex, greaterThan(0));
      expect(lines[footerIndex - 1], equals(''));
    });

    test('prints the Finnesia branding line only when passed true', () {
      final without =
          _decode(formatShiftReportEscPos(summary(), printedAt, shiftLabels));
      expect(without, isNot(contains(shiftLabels.finnesiaBranding)));

      final withBranding = _decode(formatShiftReportEscPos(
        summary(),
        printedAt,
        shiftLabels,
        false,
        null,
        true,
      ));
      expect(withBranding, contains(shiftLabels.finnesiaBranding));
    });

    test('pads manual-tear reports without sending a cut command', () {
      final arr = formatShiftReportEscPos(summary(), printedAt, shiftLabels);
      expect(arr.sublist(0, 4),
          equals(Uint8List.fromList([0x1b, 0x40, 0x0a, 0x0a])));
      expect(arr.sublist(arr.length - defaultTearFeedLines),
          equals(_lf(defaultTearFeedLines)));
      expect(_hasEscFeed(arr), isFalse);
    });

    test('feeds the requested tear margin on a shift report', () {
      final arr = formatShiftReportEscPos(
        summary(),
        printedAt,
        shiftLabels,
        false,
        null,
        null,
        32,
        false,
        8,
      );
      expect(arr.sublist(arr.length - 9),
          equals(Uint8List.fromList([0x0a, ..._lf(8)])));
      expect(arr[arr.length - 10], isNot(0x0a));
    });

    // ---- Not in the oracle.

    test('prints the payment methods in insertion order, not sorted', () {
      // `Object.entries` iterates a JS object in insertion order, and Dart's Map does the
      // same — but relying on that silently would be relying on an implementation detail.
      // A sorted port would print CASH before QRIS and look entirely plausible.
      final text = _decode(formatShiftReportEscPos(
        summary(salesByMethod: const {'QRIS': 30000, 'CASH': 70000}),
        printedAt,
        shiftLabels,
      ));
      expect(
          text.indexOf('Metode QRIS'), lessThan(text.indexOf('Metode CASH')));
    });

    test('treats a shift with no cash method as zero cash sales', () {
      // `summary.sales_by_method['CASH'] ?? 0` — the `??` is load-bearing, not defensive:
      // a card-only shift has no CASH key at all, and the deposit would become NaN.
      final text = _decode(formatShiftReportEscPos(
        summary(salesByMethod: const {'QRIS': 30000}),
        printedAt,
        shiftLabels,
      ));
      // opening_cash 50000 + cash sales 0 - cash_out 5000 - cash_drop 0 = 45000
      expect(text, contains('Rp 45.000'));
      expect(text, isNot(contains('NaN')));
    });

    test('prints an integral product quantity without a decimal point', () {
      final text = _decode(formatShiftReportEscPos(
        summary(productSales: const [
          (
            productName: 'Kopi Susu',
            quantity: 3.0,
            unit: null,
            unitPrice: 15000,
            total: 45000,
          ),
        ]),
        printedAt,
        shiftLabels,
        true,
      ));
      expect(text, contains('3 x Rp 15.000'));
      expect(text, isNot(contains('3.0 x')));
    });

    test('prints a tender with no reference as an empty left column', () {
      // `tender.reference ?? ''` — an optional reference must not render the word "null".
      final text = _decode(formatShiftReportEscPos(
        summary(nonCashTenders: const [
          (
            method: 'QRIS',
            methodName: null,
            reference: null,
            amount: 30000,
            saleNumber: 'PS/010',
          ),
        ]),
        printedAt,
        shiftLabels,
      ));
      expect(text, contains('PS/010 Metode QRIS'));
      expect(text, isNot(contains('null')));
    });
    test('uses selected columns and auto-cutter on shift reports', () {
      final bytes = formatShiftReportEscPos(
        summary(),
        printedAt,
        shiftLabels,
        false,
        null,
        true,
        48,
        true,
      );
      final text = _decode(bytes);
      expect(text, contains('-' * 48));
      expect(bytes.sublist(0, 2), equals(Uint8List.fromList([0x1b, 0x40])));
      expect(bytes.sublist(bytes.length - 4),
          equals(Uint8List.fromList([0x1d, 0x56, 66, 0])));
    });
  });

  group('formatTestPageEscPos', () {
    test('prints the selected column ruler and honors the cutter mode', () {
      final manual = formatTestPageEscPos('TEST', '48 columns', 48);
      final text = _decode(manual);
      expect(text, contains('48 columns'));
      expect(text, contains('1234567890' * 4 + '12345678'));
      expect(manual.sublist(manual.length - defaultTearFeedLines),
          equals(_lf(defaultTearFeedLines)));
      expect(_hasEscFeed(manual), isFalse);

      final cut = formatTestPageEscPos('TEST', '48 columns', 48, true);
      expect(cut.sublist(0, 2), equals(Uint8List.fromList([0x1b, 0x40])));
      expect(cut.sublist(cut.length - 4),
          equals(Uint8List.fromList([0x1d, 0x56, 66, 0])));
    });

    test('feeds the selected tear margin so the cashier can check it', () {
      final page = formatTestPageEscPos('TEST', '32 columns', 32, false, 12);
      expect(page.sublist(0, 4),
          equals(Uint8List.fromList([0x1b, 0x40, 0x0a, 0x0a])));
      expect(page.sublist(page.length - 13),
          equals(Uint8List.fromList([0x0a, ..._lf(12)])));
      // The row before the margin is the divider, not another blank line.
      expect(page[page.length - 14], 0x2d);
    });

    test('ignores the tear margin when the printer cuts', () {
      final cut = formatTestPageEscPos('TEST', '32 columns', 32, true, 12);
      expect(cut.sublist(cut.length - 5),
          equals(Uint8List.fromList([0x0a, 0x1d, 0x56, 66, 0])));
      expect(cut.where((b) => b == 0x0a).length, 4);
    });
  });

  group('notes and percent discount on the receipt', () {
    List<String> rowsOf(Uint8List b) => _decode(b).split('\n');

    test('prints the note right under the item name, before the price row', () {
      final rows = rowsOf(formatReceiptEscPos(
        receiptSale(invoiceItems: [
          invoiceItem(id: 'a', productName: 'Nasi Goreng', note: 'tidak pedas'),
          invoiceItem(id: 'b', productName: 'Es Teh'),
        ]),
        'Barang',
        receiptLabels,
      ));
      final nameRow = rows.indexWhere((r) => r.startsWith('Nasi Goreng'));
      expect(rows[nameRow + 1], equals('  Catatan: tidak pedas'));
      expect(rows[nameRow + 2], contains('1 x Rp 10.000'));
      expect(rows[nameRow + 3], equals('Es Teh'));
    });

    test('wraps a long note inside the paper width at word boundaries', () {
      const note =
          'tanpa bawang goreng dan tanpa seledri, pedasnya dipisah ya mas';
      final rows = rowsOf(formatReceiptEscPos(
        receiptSale(
            invoiceItems: [invoiceItem(productName: 'Mie', note: note)]),
        'Barang',
        receiptLabels,
        null,
        null,
        32,
      ));
      final start = rows.indexWhere((r) => r.startsWith('  Catatan: '));
      expect(start, greaterThan(0));
      final noteRows = <String>[];
      for (var i = start; i < rows.length && rows[i].startsWith('  '); i++) {
        noteRows.add(rows[i]);
      }
      expect(noteRows.length, greaterThan(1));
      expect(noteRows.every((r) => r.length <= 32), isTrue);
      expect(
          noteRows.map((r) => r.trim()).join(' ').replaceFirst('Catatan: ', ''),
          equals(note));
    });

    test('wraps to the 48 column width as well', () {
      final note = '${'x' * 10} ${'y' * 45}';
      final rows = rowsOf(formatReceiptEscPos(
        receiptSale(
            invoiceItems: [invoiceItem(productName: 'Mie', note: note)]),
        'Barang',
        receiptLabels,
        null,
        null,
        48,
      ));
      final start = rows.indexWhere((r) => r.startsWith('  Catatan: '));
      expect(rows[start].length, lessThanOrEqualTo(48));
      expect(rows[start + 1].length, lessThanOrEqualTo(48));
    });

    test('prints no note row for a line without a note', () {
      expect(
          _decode(formatReceiptEscPos(receiptSale(), 'Barang', receiptLabels)),
          isNot(contains('Catatan')));
    });

    test('labels the bill discount with the percentage when one was used', () {
      final text = _decode(formatReceiptEscPos(
        receiptSale(discountAmount: 1000, discountPercent: 10),
        'Barang',
        receiptLabels,
      ));
      expect(text, contains('Diskon (10%)'));
      expect(text, contains('-Rp 1.000'));
    });

    test('keeps the plain label for a flat bill discount', () {
      final text = _decode(formatReceiptEscPos(
        receiptSale(discountAmount: 1000, discountPercent: 0),
        'Barang',
        receiptLabels,
      ));
      expect(text, isNot(contains('Diskon (')));
      expect(text, contains('Diskon'));
    });
  });

  group('notes on the kitchen ticket', () {
    const ticketLabels = CategoryTicketEscPosLabels(
      noItems: 'Kosong',
      tableNumber: 'Meja',
      queueNumber: 'Antrian',
      note: 'Catatan',
    );
    PrintableLine line(String id, String name, num quantity, [String? note]) =>
        (
          id: id,
          name: name,
          quantity: quantity,
          unit: null,
          categoryKey: 'k',
          categoryName: 'Makanan',
          note: note,
        );

    test('prints the note right under its item', () {
      final rows = _decode(formatCategoryTicketEscPos(
        'Makanan',
        TicketLines.plain([
          line('l1', 'Nasi Goreng', 2, 'tidak pedas'),
          line('l2', 'Mie', 1),
        ]),
        null,
        null,
        ticketLabels,
      )).split('\n');
      final i = rows.indexWhere((r) => r.startsWith('Nasi Goreng'));
      expect(rows[i + 1], equals('  Catatan: tidak pedas'));
      expect(rows[i + 2], startsWith('Mie'));
    });

    test('wraps a long note within the width', () {
      final text = _decode(formatCategoryTicketEscPos(
        'Makanan',
        TicketLines.plain([
          line('l1', 'Nasi Goreng', 2,
              'tanpa bawang goreng dan tanpa seledri pedasnya dipisah ya'),
        ]),
        null,
        null,
        ticketLabels,
        null,
        null,
        null,
        32,
      ));
      final noteRows = text.split('\n').where((r) => r.startsWith('  '));
      expect(noteRows.every((r) => r.length <= 32), isTrue);
      expect(text, contains('Catatan: '));
    });
  });

  // KONTRAK-POS-FLUTTER §12: the bill a guest asks for before paying. The receipt's layout with
  // its own title, and nothing of a payment: no number, no method, no tendered, no change.
  group('formatBillEscPos', () {
    const billLabels = BillEscPosLabels(
      title: 'TAGIHAN - BELUM DIBAYAR',
      customer: 'Pelanggan',
      receipt: receiptLabels,
    );

    BillSale bill({
      String printedAt = '2026-12-09T12:30:00.000Z',
      String? outletName,
      String? cashierName = 'Budi',
      String? customerName = 'Andi',
      String? tableNumber = '7',
      String? queueNumber = 'A12',
      num discountPercent = 10,
      List<InvoiceItem>? invoiceItems,
    }) =>
        (
          printedAt: printedAt,
          outletName: outletName,
          cashierName: cashierName,
          customerName: customerName,
          tableNumber: tableNumber,
          queueNumber: queueNumber,
          subtotal: 16758,
          discountAmount: 6000,
          discountPercent: discountPercent,
          taxAmount: 0,
          grandTotal: 10758,
          invoiceItems: _saleOf(invoiceItems ??
              [
                invoiceItem(
                  quantity: 2,
                  price: 10000,
                  discountFormula: '10+5+2',
                  manualDiscountFormula: '5+2',
                  initialDiscountFormula: '5',
                  initialDiscountSource: POSInitialDiscountSource.adjustment,
                  initialDiscountLabel: 'Grosir',
                  lineTotal: 16758,
                  promotions: const [
                    SalesInvoicePromotion(
                      id: 't1',
                      invoiceItemId: 'itm_1',
                      promotionId: 'prm_1',
                      promotionName: 'Promo Kopi',
                      sequence: 1,
                      formula: '10',
                      discountAmount: 2000,
                    ),
                  ],
                ),
              ]),
          taxItems: null,
          promotionDiscountAmount: 5000,
          promotions: const [
            SalesInvoicePromotion(
              id: 'trx_1',
              promotionId: 'prm_t',
              promotionName: 'Belanja Hemat',
              sequence: 1,
              formula: '#5000',
              discountAmount: 5000,
            ),
          ],
        );

    List<String> rows(Uint8List bytes) =>
        _bodyOf(bytes).split('\n').map(_visible).toList();

    test('is titled as a bill, in bold, above the print time', () {
      final bytes = formatBillEscPos(bill(), 'Barang', billLabels);
      final text = _decode(bytes);

      expect(
        text,
        contains('\x1ba\x01\x1bE\x01TAGIHAN - BELUM DIBAYAR\n\x1bE\x00'),
      );
      expect(text, isNot(contains('STRUK')));
      expect(text, contains(formatDateTime('2026-12-09T12:30:00.000Z')));
    });

    test('names the customer, the cashier, the table and the queue', () {
      final text = _decode(formatBillEscPos(bill(), 'Barang', billLabels));

      expect(text, contains('Pelanggan: Andi\n'));
      expect(text, contains('Kasir: Budi\n'));
      expect(text, contains('No. Meja: 7\n'));
      expect(text, contains('No. Antrian: A12\n'));
    });

    test('lines, promotions, bill discount and total as the receipt has them',
        () {
      final text = _decode(formatBillEscPos(bill(), 'Barang', billLabels));

      expect(text, contains('Kopi Susu\n'));
      expect(text, contains('Promo Kopi'));
      expect(text, contains('Diskon Grosir 5%'));
      expect(text, contains('Belanja Hemat'));
      // 6.000 off in all, 5.000 of it the promotion: the cashier's own 10% is the rest.
      expect(text, contains('Diskon (10%)'));
      expect(text, contains('-Rp 1.000'));
      expect(text, contains(_decode(cmdLineColumns('Total', 'Rp 10.758', 32))));
      expect(text.indexOf('Belanja Hemat'), lessThan(text.indexOf('Total')));
    });

    test('prints nothing of a payment: no number, method, tendered or change',
        () {
      final text = _decode(formatBillEscPos(bill(), 'Barang', billLabels));

      expect(text, isNot(contains('PS/')));
      expect(text, isNot(contains('Metode')));
      expect(text, isNot(contains('Bayar')));
      expect(text, isNot(contains('Kembali')));
      expect(text, isNot(contains('DIBATALKAN')));
    });

    test('leaves out a detail it was not given', () {
      final text = _decode(formatBillEscPos(
        bill(
          cashierName: null,
          customerName: '',
          tableNumber: null,
          queueNumber: '',
        ),
        'Barang',
        billLabels,
      ));

      expect(text, isNot(contains('Pelanggan')));
      expect(text, isNot(contains('Kasir')));
      expect(text, isNot(contains('No. Meja')));
      expect(text, isNot(contains('No. Antrian')));
    });

    test('the outlet name sits under the title when the till knows it', () {
      final text = _decode(formatBillEscPos(
        bill(outletName: 'Outlet Pusat'),
        'Barang',
        billLabels,
      ));

      expect(
        text.indexOf('Outlet Pusat'),
        greaterThan(text.indexOf('TAGIHAN')),
      );
    });

    test('a flat bill discount prints without a percent', () {
      final text = _decode(formatBillEscPos(
        bill(discountPercent: 0),
        'Barang',
        billLabels,
      ));

      expect(
          text, contains(_decode(cmdLineColumns('Diskon', '-Rp 1.000', 32))));
    });

    test('fits the paper it is given: 32 and 48 columns', () {
      for (final columns in [32, 48]) {
        final printed = rows(formatBillEscPos(
          bill(),
          'Barang',
          billLabels,
          columns: columns,
        ));
        expect(printed, contains('-' * columns));
        expect(
          printed.where((r) => r.length > columns),
          isEmpty,
          reason: '$columns columns',
        );
        expect(
          printed,
          contains(
              _visible(_decode(cmdLineColumns('Total', 'Rp 10.758', columns)))
                  .trimRight()),
        );
      }
    });

    test('ends as the receipt does: tear feed, or a cut with a cutter', () {
      final torn = formatBillEscPos(bill(), 'Barang', billLabels);
      expect(torn.sublist(torn.length - defaultTearFeedLines),
          _lf(defaultTearFeedLines));
      expect(_hasEscFeed(torn), isFalse);

      final cut = formatBillEscPos(
        bill(),
        'Barang',
        billLabels,
        autoCutter: true,
      );
      expect(cut.sublist(cut.length - cmdCut().length), cmdCut());
    });

    test('is the same bytes every time it is printed', () {
      expect(
        formatBillEscPos(bill(), 'Barang', billLabels),
        formatBillEscPos(bill(), 'Barang', billLabels),
      );
    });

    test('carries the Finnesia branding when asked, as the receipt does', () {
      final text = _decode(formatBillEscPos(
        bill(),
        'Barang',
        billLabels,
        showBranding: true,
      ));
      expect(text, contains('finnesia.com'));
    });
  });

  // Each line prints quantity x printed price, its discounts under it; the subtotal is what the
  // lines come to after those discounts, in the printed prices (the sale's subtotal plus the tax
  // already inside tax-inclusive prices). Pajak is only the added tax; Total is the sale's.
  // The same figures on the receipt and on the bill, which share the rows.
  group('line amounts and the subtotal on the slip', () {
    String row(String left, String right) =>
        _visible(_decode(cmdLineColumns(left, right, 32))).trimRight();

    final promoted = invoiceItem(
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
    final inclusive = invoiceItem(
      id: 'itm_2',
      productName: 'Teh',
      quantity: 2,
      price: 11100,
      lineSubtotal: 20000,
      lineTotal: 22200,
    );
    const exclusiveTax = (isTaxInclusive: false, lineTax: 2750);
    const inclusiveTax = (isTaxInclusive: true, lineTax: 2200);

    final cases = <(String, ReceiptSale, List<String>)>[
      (
        '(a) promotion, 11% added',
        receiptSale(
          subtotal: 25000,
          taxAmount: 2750,
          grandTotal: 27750,
          invoiceItems: [promoted],
          taxItems: const [exclusiveTax],
        ),
        [
          'Kopi Susu',
          row('2 x Rp 25.000', 'Rp 50.000'),
          row('Promo Kopi', '-Rp 25.000'),
          '-' * 32,
          row('Subtotal', 'Rp 25.000'),
          row('Pajak', 'Rp 2.750'),
          row('Total', 'Rp 27.750'),
        ],
      ),
      (
        '(b) 11% inside the price',
        receiptSale(
          subtotal: 20000,
          taxAmount: 2200,
          grandTotal: 22200,
          invoiceItems: [inclusive],
          taxItems: const [inclusiveTax],
        ),
        [
          'Teh',
          row('2 x Rp 11.100', 'Rp 22.200'),
          '-' * 32,
          row('Subtotal', 'Rp 22.200'),
          row('Termasuk PPN', 'Rp 2.200'),
          row('Total', 'Rp 22.200'),
        ],
      ),
      (
        '(c) both on one sale',
        receiptSale(
          subtotal: 45000,
          taxAmount: 4950,
          grandTotal: 49950,
          invoiceItems: [promoted, inclusive],
          taxItems: const [exclusiveTax, inclusiveTax],
        ),
        [
          'Kopi Susu',
          row('2 x Rp 25.000', 'Rp 50.000'),
          row('Promo Kopi', '-Rp 25.000'),
          'Teh',
          row('2 x Rp 11.100', 'Rp 22.200'),
          '-' * 32,
          row('Subtotal', 'Rp 47.200'),
          row('Pajak', 'Rp 2.750'),
          row('Termasuk PPN', 'Rp 2.200'),
          row('Total', 'Rp 49.950'),
        ],
      ),
      (
        '(d) untaxed, the cashier\'s 10% on the line',
        receiptSale(
          subtotal: 45000,
          grandTotal: 45000,
          invoiceItems: [
            invoiceItem(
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
        [
          'Kopi Susu',
          row('2 x Rp 25.000', 'Rp 50.000'),
          row('Diskon (10%)', '-Rp 5.000'),
          '-' * 32,
          row('Subtotal', 'Rp 45.000'),
          row('Total', 'Rp 45.000'),
        ],
      ),
    ];

    /// The rows from the first item to the Total.
    List<String> slip(Uint8List bytes, String firstItem) {
      final rows = _bodyOf(bytes).split('\n').map(_visible).toList();
      final start = rows.indexOf(firstItem);
      final end = rows.indexWhere((r) => r.startsWith('Total'), start);
      return rows.sublist(start, end + 1);
    }

    for (final (name, sale, expected) in cases) {
      test('receipt $name', () {
        expect(
          slip(formatReceiptEscPos(sale, 'Barang', receiptLabels),
              expected.first),
          expected,
        );
      });

      test('bill $name', () {
        final BillSale bill = (
          printedAt: '2026-12-10T10:00:00Z',
          outletName: null,
          cashierName: null,
          customerName: null,
          tableNumber: null,
          queueNumber: null,
          subtotal: sale.subtotal,
          discountAmount: sale.discountAmount,
          discountPercent: sale.discountPercent,
          taxAmount: sale.taxAmount,
          grandTotal: sale.grandTotal,
          invoiceItems: sale.invoiceItems,
          taxItems: sale.taxItems,
          promotionDiscountAmount: sale.promotionDiscountAmount,
          promotions: sale.promotions,
        );
        expect(
          slip(
            formatBillEscPos(
              bill,
              'Barang',
              const BillEscPosLabels(
                title: 'TAGIHAN',
                customer: 'Pelanggan',
                receipt: receiptLabels,
              ),
            ),
            expected.first,
          ),
          expected,
        );
      });
    }
  });

  // Port of `describe('serial and production numbers on the printed receipt')` in
  // `pos-escpos-format.test.ts` (3 cases), each also on 48 columns, plus the bill and the kitchen
  // ticket. Both tills put out the same rows in the same place: name, note, numbers, quantity.
  group('serial and production numbers on the printed receipt', () {
    const serialLabels = ReceiptSerialLabels(
      serial: 'SN',
      batch: 'No. Produksi',
      expiry: 'ED',
    );
    final withSerials = _withSerial(receiptLabels, serialLabels);
    List<String> rowsOf(Uint8List bytes) =>
        _bodyOf(bytes).split('\n').map(_visible).toList();
    ReceiptSale numbered() => receiptSale(
          invoiceItems: [
            invoiceItem(
              id: 'a',
              productName: 'Samsung A15',
              note: 'garansi',
              quantity: 2,
              serials: const [
                POSSerialAssignment(
                  serialNumberId: 's1',
                  number: '356789012345678',
                  kind: SerialTracking.unique,
                  note: 'dual sim',
                ),
                POSSerialAssignment(
                  serialNumberId: 's2',
                  number: '356789012345679',
                  kind: SerialTracking.unique,
                ),
              ],
            ),
            invoiceItem(
              id: 'b',
              productName: 'Susu',
              quantity: 2,
              serials: const [
                POSSerialAssignment(
                  serialNumberId: 's3',
                  number: 'LOT-2412',
                  kind: SerialTracking.batch,
                  quantity: 2,
                  expiryDate: '2027-12-31',
                ),
              ],
            ),
          ],
        );

    test('prints one row per number under the line note, before the price row',
        () {
      final rows =
          rowsOf(formatReceiptEscPos(numbered(), 'Barang', withSerials));
      final at = rows.indexOf('Samsung A15');
      expect(rows.sublist(at + 1, at + 4), [
        '  Catatan: garansi',
        '  SN: 356789012345678',
        '  SN: 356789012345679',
      ]);
      expect(rows[at + 4], contains('2 x Rp 10.000'));
      final milk = rows.indexOf('Susu');
      // 32 columns: the expiry moves to the next row whole.
      expect(rows.sublist(milk + 1, milk + 3), [
        '  No. Produksi: LOT-2412 x2',
        '  (ED 31-12-2027)',
      ]);
      expect(rows[milk + 3], contains('2 x Rp 10.000'));
    });

    test('on 48 columns the expiry stays on the number row', () {
      final rows = rowsOf(formatReceiptEscPos(
          numbered(), 'Barang', withSerials, null, null, 48));
      final at = rows.indexOf('Samsung A15');
      expect(rows.sublist(at + 1, at + 4), [
        '  Catatan: garansi',
        '  SN: 356789012345678',
        '  SN: 356789012345679',
      ]);
      final milk = rows.indexOf('Susu');
      expect(rows.sublist(milk + 1, milk + 2), [
        '  No. Produksi: LOT-2412 x2 (ED 31-12-2027)',
      ]);
      expect(rows[milk + 2], startsWith('2 x Rp 10.000'));
      expect(rows[milk + 2].length, 48);
    });

    test('prints nothing extra without the labels or without numbers', () {
      final plain =
          _decode(formatReceiptEscPos(numbered(), 'Barang', receiptLabels));
      expect(plain, isNot(contains('356789012345678')));
      expect(
        _decode(formatReceiptEscPos(receiptSale(), 'Barang', withSerials)),
        isNot(contains('SN:')),
      );
    });

    for (final columns in const [32, 48]) {
      test('names each component of a bundle above its numbers ($columns)', () {
        final labels = _withSerial(
          receiptLabels,
          const ReceiptSerialLabels(
            serial: 'SN',
            batch: 'No. Produksi',
            expiry: 'ED',
            component: 'Komponen',
          ),
        );
        final bundled = receiptSale(
          invoiceItems: [
            invoiceItemOf(const SalesInvoiceItem(
              id: 'c',
              quantity: 1,
              price: 10000,
              lineSubtotal: 10000,
              lineTotal: 10000,
              product: SalesInvoiceItemProduct(id: 'paket', name: 'Paket HP'),
              serialNumbers: [
                POSSerialAssignment(
                  serialNumberId: 's1',
                  number: 'IMEI-1',
                  kind: SerialTracking.unique,
                  productId: 'phone',
                  productName: 'HP A15',
                ),
                POSSerialAssignment(
                  serialNumberId: 's2',
                  number: 'LOT-9',
                  kind: SerialTracking.batch,
                  productId: 'med',
                  productName: 'Obat',
                ),
              ],
            )),
          ],
        );
        final rows = rowsOf(formatReceiptEscPos(
            bundled, 'Barang', labels, null, null, columns));
        final at = rows.indexOf('Paket HP');
        expect(rows.sublist(at + 1, at + 5), [
          '  Komponen: HP A15',
          '    SN: IMEI-1',
          '  Komponen: Obat',
          '    No. Produksi: LOT-9 x1',
        ]);
        expect(rows[at + 5], startsWith('1 x Rp 10.000'));
      });
    }

    test('the bill prints the numbers in the same place', () {
      final bill = (
        printedAt: '2026-12-09T12:30:00.000Z',
        outletName: null,
        cashierName: null,
        customerName: null,
        tableNumber: null,
        queueNumber: null,
        subtotal: 20000,
        discountAmount: 0,
        discountPercent: null,
        taxAmount: 0,
        grandTotal: 20000,
        invoiceItems: numbered().invoiceItems,
        taxItems: null,
        promotionDiscountAmount: null,
        promotions: null,
      );
      final rows = rowsOf(formatBillEscPos(
        bill,
        'Barang',
        BillEscPosLabels(
          title: 'TAGIHAN',
          customer: 'Pelanggan',
          receipt: withSerials,
        ),
      ));
      final at = rows.indexOf('Samsung A15');
      expect(rows.sublist(at + 1, at + 4), [
        '  Catatan: garansi',
        '  SN: 356789012345678',
        '  SN: 356789012345679',
      ]);
    });

    test('the kitchen ticket prints no numbers', () {
      final lines = receiptLinesWithCategory(
        invoiceItems: numbered().invoiceItems,
        fallbackName: 'Barang',
        uncategorizedLabel: 'Lainnya',
      );
      final text = _decode(formatCategoryTicketEscPos(
        'Lainnya',
        lines,
        null,
        'PS/001',
        const CategoryTicketEscPosLabels(
          noItems: '-',
          tableNumber: 'Meja',
          queueNumber: 'Antrian',
          note: 'Catatan',
        ),
        null,
        null,
        DateTime.utc(2026, 12, 10, 10),
      ));
      expect(text, contains('Samsung A15'));
      expect(text, isNot(contains('356789012345678')));
      expect(text, isNot(contains('LOT-2412')));
    });
  });

  // Receipts without numbers, locked against the bytes the code printed before the numbers were
  // added (`fixtures/receipt-legacy-golden.txt`, written by running `receipt_golden_cases.dart`
  // on that code). Also with the serial labels set: a line without numbers prints alike. One change
  // since, on both tills: a fraction of a unit prints with a comma (`1,5 x`).
  group('lines in another unit', () {
    List<String> rowsOf(Uint8List bytes) =>
        _decode(bytes).split('\n').map(_visible).toList();

    List<String> billRows(List<CartLine> lines, [int columns = 32]) =>
        rowsOf(formatBillEscPos(
          cartBillSale(
            lines: lines,
            transactionPromotions: const [],
            summary: summarizeCart(lines, const [], const BillDiscount(), null),
            printedAt: '2026-12-30T10:00:00Z',
          ),
          'Barang',
          const BillEscPosLabels(
            title: 'TAGIHAN',
            customer: 'Pelanggan',
            receipt: receiptLabels,
          ),
          columns: columns,
        ));

    test('prints the unit beside the quantity, and nothing for the own unit',
        () {
      expect(billRows([mieLine]), contains('3 x Rp 3.000            Rp 9.000'));
      expect(billRows([dusLine]), contains('2 Dus x Rp 110.000    Rp 220.000'));
      expect(
        billRows([dusLine], 48),
        contains('2 Dus x Rp 110.000                    Rp 220.000'),
      );
    });

    test(
        'puts the total on a row of its own when a long unit leaves no room, '
        'and never cuts an amount', () {
      final rows = billRows([bigLine]);
      final at = rows.indexOf('2 Kardus Besar x Rp 1.250.000');
      expect(at, greaterThan(-1));
      expect(rows[at + 1].trim(), 'Rp 2.500.000');
      expect(rows.every((r) => r.length <= 32), isTrue);
    });

    test('a row in the own unit too long for the paper stays one row', () {
      expect(
        billRows([mieLine.copyWith(qty: 100, unitPrice: 99999999)]),
        contains('100 x Rp 99.999 Rp 9.999.999.900'),
      );
    });

    test('the receipt of a posted sale prints the same row', () {
      final items = invoiceItemsOf([cartReceiptItem(dusLine)]);
      final bytes = formatReceiptEscPos(
        receiptSale(invoiceItems: items),
        'Barang',
        receiptLabels,
      );
      const row = '2 Dus x Rp 110.000    Rp 220.000';
      expect(_goodsOf(bytes), ['Mie Goreng', row]);
      // The Windows document is drawn from these rows.
      expect(parseEscPosPdfLayout(bytes).map((l) => l.text), contains(row));
    });

    test('an add-on prints its rows with the quantity alone', () {
      final egg = pizzas[1].copyWith(
        addon: pizzas[1].addon!.copyWith(parentId: 'dus'),
      );
      expect(
        _goodsOf(formatReceiptEscPos(
          receiptSale(
            invoiceItems: invoiceItemsOf(
              [dusLine, egg].map(cartReceiptItem),
            ),
          ),
          'Barang',
          receiptLabels,
        )),
        [
          'Mie Goreng',
          '2 Dus x Rp 110.000    Rp 220.000',
          '  + Telur',
          '    2 x Rp 10.000      Rp 20.000',
        ],
      );
    });

    test('names the unit in the shift report', () {
      final rows = rowsOf(formatShiftReportEscPos(
        summary(productSales: const [
          (
            productName: 'Mie Goreng',
            quantity: 3,
            unit: null,
            unitPrice: 3000,
            total: 9000,
          ),
          (
            productName: 'Mie Goreng',
            quantity: 2,
            unit: 'Dus',
            unitPrice: 110000,
            total: 220000,
          ),
          (
            productName: 'Mie Goreng',
            quantity: 2,
            unit: 'Kardus Besar',
            unitPrice: 1250000,
            total: 2500000,
          ),
        ]),
        printedAt,
        shiftLabels,
        true,
      ));
      expect(rows, contains('3 x Rp 3.000            Rp 9.000'));
      expect(rows, contains('2 Dus x Rp 110.000    Rp 220.000'));
      expect(rows, contains('2 Kardus Besar x Rp 1.250.000'));
      expect(rows.map((r) => r.trim()), contains('Rp 2.500.000'));
    });

    test('a shift report row names its unit unless it is the own one', () {
      expect(salesLineUnit(unitName: 'Dus', unitFactor: 40), 'Dus');
      expect(salesLineUnit(unitName: 'Bungkus', unitFactor: 1), isNull);
      expect(salesLineUnit(unitName: 'Dus', unitFactor: 0), isNull);
      expect(salesLineUnit(unitName: '', unitFactor: 40), isNull);
    });

    test('names the unit on a category ticket and keeps the whole product name',
        () {
      List<String> ticket(CartLine line) =>
          _ticketRows(cartLinesWithCategory([line], 'K'));
      expect(ticket(mieLine), ['Mie Goreng                    x3']);
      expect(ticket(dusLine), ['Mie Goreng                x2 Dus']);
      final long = ticket(bigLine.copyWith(
        product: mie.copyWith(name: 'Mie Goreng Rasa Ayam Bawang'),
      ));
      expect(
          long, ['Mie Goreng Rasa Ayam Bawang', '${' ' * 17}x2 Kardus Besar']);
    });
  });

  group('receipts without numbers print as before', () {
    final golden = {
      for (final row in File('test/fixtures/receipt-legacy-golden.txt')
          .readAsLinesSync()
          .where((r) => r.isNotEmpty))
        row.split('\t').first: row.split('\t').last,
    };
    test('has cases', () => expect(golden, hasLength(7)));
    final labelled = _withSerial(
      goldenReceiptLabels,
      const ReceiptSerialLabels(
        serial: 'SN',
        batch: 'No. Produksi',
        expiry: 'ED',
        component: 'Komponen',
      ),
    );
    for (final entry in {
      'without the serial labels': goldenReceiptLabels,
      'with the serial labels': labelled,
    }.entries) {
      test(entry.key, () {
        final now = goldenReceiptOutputs(entry.value);
        expect(now.keys, golden.keys);
        for (final name in golden.keys) {
          expect(now[name], golden[name], reason: name);
        }
      });
    }
  });

  // Port of `describe('method names the server resolved')`: 5 cases.
  group('method names the server resolved', () {
    final named = _withMethods(
      receiptLabels,
      tenderMethod: (m, name) => name ?? 'Metode $m',
      paidByMethod: (m, name) => 'Bayar (${name ?? 'Metode $m'})',
    );
    final namedShift = ShiftReportEscPosLabels(
      title: shiftLabels.title,
      cashier: shiftLabels.cashier,
      openedAt: shiftLabels.openedAt,
      printedAt: shiftLabels.printedAt,
      totalSales: shiftLabels.totalSales,
      paymentsByMethod: shiftLabels.paymentsByMethod,
      total: shiftLabels.total,
      deposit: shiftLabels.deposit,
      openingCash: shiftLabels.openingCash,
      cashSales: shiftLabels.cashSales,
      cashOut: shiftLabels.cashOut,
      totalDeposit: shiftLabels.totalDeposit,
      nonCashPayments: shiftLabels.nonCashPayments,
      tenderMethod: (m, name) => name ?? 'Metode $m',
      noTenders: shiftLabels.noTenders,
      productsSoldTitle: shiftLabels.productsSoldTitle,
      productsSoldTotal: shiftLabels.productsSoldTotal,
      finnesiaBranding: shiftLabels.finnesiaBranding,
    );

    test('receipt header gets the name of a single payment', () {
      final text = _decode(formatReceiptEscPos(
        receiptSale(payments: [payment('01JPM', 10000, 'Dompet Toko')]),
        'Barang',
        named,
      ));
      expect(text, contains('Metode: Dompet Toko'));
    });

    test('every row of a split payment gets its own name', () {
      final text = _decode(formatReceiptEscPos(
        receiptSale(payments: [
          payment('CASH', 5000, 'Tunai'),
          payment('01JPM', 5000, 'Dompet Toko'),
        ]),
        'Barang',
        named,
      ));
      expect(text, contains('Bayar (Tunai)'));
      expect(text, contains('Bayar (Dompet Toko)'));
    });

    test('a payment without a name still reaches the callback by its code', () {
      final text = _decode(formatReceiptEscPos(
        receiptSale(payments: [payment('01JPM', 10000)]),
        'Barang',
        named,
      ));
      expect(text, contains('Metode: Metode 01JPM'));
    });

    test('shift report names each method of the totals from method_names', () {
      final text = _decode(formatShiftReportEscPos(
        summary(
          salesByMethod: const {'CASH': 70000, '01JPM': 30000},
          methodNames: const {'CASH': 'Tunai', '01JPM': 'Dompet Toko'},
          nonCashTenders: const [],
        ),
        '2026-09-09T12:00:00Z',
        namedShift,
      ));
      expect(text, contains('Dompet Toko'));
      expect(text, isNot(contains('Metode 01JPM')));
    });

    test('shift report names each itemized tender from its own method_name',
        () {
      final text = _decode(formatShiftReportEscPos(
        summary(nonCashTenders: const [
          (
            method: '01JPM',
            methodName: 'Dompet Toko',
            reference: null,
            amount: 30000,
            saleNumber: 'PS/010',
          ),
        ]),
        '2026-09-09T12:00:00Z',
        namedShift,
      ));
      expect(text, contains('PS/010 Dompet Toko'));
    });
  });

  // Port of `describe('receipt logo')`: 5 tickets x (2 cutter modes + 1 without a logo) = 15
  // cases. The web passes `unpaid` to formatReceiptEscPos for the bill; here the bill has its own
  // formatter, so that row calls formatBillEscPos.
  //
  // The receipt logo arrives as a complete ESC/POS command from the server (centring on, picture,
  // centring off). It goes right after the ticket start, above the title, on every POS ticket. A
  // ticket without one keeps the bytes it always had, so a company that never chose a logo prints
  // exactly what it printed before.
  group('receipt logo', () {
    final logo = Uint8List.fromList([
      0x1b, 0x61, 0x01, 0x1d, 0x76, 0x30, 0x00, 0x01, //
      0x00, 0x01, 0x00, 0xff, 0x1b, 0x61, 0x00,
    ]);
    const categoryLabels = CategoryTicketEscPosLabels(
      noItems: 'Kosong',
      tableNumber: 'Meja',
      queueNumber: 'Antrian',
      note: 'Catatan',
      finnesiaBranding: 'Finnesia.com',
    );
    final lines = TicketLines.plain(const [
      (
        id: 'l1',
        name: 'Nasi',
        quantity: 1,
        unit: null,
        categoryKey: 'c',
        categoryName: 'Makanan',
        note: null,
      ),
    ]);
    final clock = DateTime.utc(2026, 9, 9, 12);
    const billLabels = BillEscPosLabels(
      title: 'TAGIHAN - BELUM DIBAYAR',
      customer: 'Pelanggan',
      receipt: receiptLabels,
    );
    final bill = (
      printedAt: '2026-09-09T12:00:00Z',
      outletName: null,
      cashierName: 'Budi',
      customerName: 'Budi',
      tableNumber: null,
      queueNumber: null,
      subtotal: 10000,
      discountAmount: 0,
      discountPercent: 0,
      taxAmount: 0,
      grandTotal: 10000,
      invoiceItems: _saleOf([invoiceItem()]),
      taxItems: null,
      promotionDiscountAmount: null,
      promotions: null,
    );
    final docs = <String, Uint8List Function(bool autoCutter, Uint8List? logo)>{
      'receipt': (c, l) => formatReceiptEscPos(
            receiptSale(payments: [payment('CASH', 10000)]),
            'Barang',
            receiptLabels,
            'Terima kasih',
            true,
            32,
            c,
            6,
            l,
          ),
      'unpaidBill': (c, l) => formatBillEscPos(
            bill,
            'Barang',
            billLabels,
            footerText: 'Terima kasih',
            showBranding: true,
            autoCutter: c,
            tearFeedLines: 6,
            logo: l,
          ),
      'category': (c, l) => formatCategoryTicketEscPos(
            'Makanan',
            lines,
            null,
            null,
            categoryLabels,
            null,
            null,
            clock,
            32,
            c,
            true,
            6,
            l,
          ),
      'shift': (c, l) => formatShiftReportEscPos(
            summary(),
            printedAt,
            shiftLabels,
            false,
            null,
            true,
            32,
            c,
            6,
            l,
          ),
      'testPage': (c, l) => formatTestPageEscPos('T', 'L', 32, c, 6, l),
    };

    for (final MapEntry(key: name, value: build) in docs.entries) {
      for (final autoCutter in [false, true]) {
        final start = autoCutter ? [0x1b, 0x40] : [0x1b, 0x40, 0x0a, 0x0a];
        test(
            '$name${autoCutter ? ' (auto cutter)' : ''}: the logo sits right '
            'after the ticket start', () {
          final arr = build(autoCutter, logo).toList();
          expect(arr.sublist(0, start.length), start);
          expect(
            arr.sublist(start.length, start.length + logo.length),
            logo.toList(),
          );
          // The rest of the ticket is the one printed without a logo.
          final without = build(autoCutter, null).toList();
          expect(
            [
              ...arr.sublist(0, start.length),
              ...arr.sublist(start.length + logo.length),
            ],
            without,
          );
        });
      }

      test(
          '$name: without a logo the bytes are the ones printed before the '
          'logo existed', () {
        expect(build(false, null), build(false, Uint8List(0)));
      });
    }
  });
}

/// [labels] with other method callbacks, every other word as it is.
ReceiptEscPosLabels _withMethods(
  ReceiptEscPosLabels labels, {
  required String Function(String method, String? name) tenderMethod,
  required String Function(String method, String? name) paidByMethod,
}) =>
    ReceiptEscPosLabels(
      title: labels.title,
      cashier: labels.cashier,
      tableNumber: labels.tableNumber,
      queueNumber: labels.queueNumber,
      discount: labels.discount,
      subtotal: labels.subtotal,
      tax: labels.tax,
      paymentMethodLabel: labels.paymentMethodLabel,
      paymentTotal: labels.paymentTotal,
      cashTendered: labels.cashTendered,
      change: labels.change,
      voided: labels.voided,
      noItems: labels.noItems,
      tenderMethod: tenderMethod,
      paidByMethod: paidByMethod,
      taxIncludedNote: labels.taxIncludedNote,
      note: labels.note,
      discountPercent: labels.discountPercent,
      discountDetail: labels.discountDetail,
      initialDiscount: labels.initialDiscount,
      finnesiaBranding: labels.finnesiaBranding,
      serial: labels.serial,
    );

/// [labels] with the number words set, every other word as it is.
ReceiptEscPosLabels _withSerial(
  ReceiptEscPosLabels labels,
  ReceiptSerialLabels serial,
) =>
    ReceiptEscPosLabels(
      title: labels.title,
      cashier: labels.cashier,
      tableNumber: labels.tableNumber,
      queueNumber: labels.queueNumber,
      discount: labels.discount,
      subtotal: labels.subtotal,
      tax: labels.tax,
      paymentMethodLabel: labels.paymentMethodLabel,
      paymentTotal: labels.paymentTotal,
      cashTendered: labels.cashTendered,
      change: labels.change,
      voided: labels.voided,
      noItems: labels.noItems,
      tenderMethod: labels.tenderMethod,
      paidByMethod: labels.paidByMethod,
      taxIncludedNote: labels.taxIncludedNote,
      note: labels.note,
      discountPercent: labels.discountPercent,
      discountDetail: labels.discountDetail,
      initialDiscount: labels.initialDiscount,
      finnesiaBranding: labels.finnesiaBranding,
      serial: serial,
    );
