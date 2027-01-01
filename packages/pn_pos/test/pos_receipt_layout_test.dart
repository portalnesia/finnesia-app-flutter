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
import 'package:pn_pos/src/format.dart';
import 'package:pn_pos/src/pos_bill.dart';
import 'package:pn_pos/src/pos_cart.dart';
import 'package:pn_pos/src/pos_escpos_format.dart';
import 'package:pn_pos/src/pos_pending_sale.dart';
import 'package:pn_pos/src/pos_promotion.dart';
import 'package:pn_pos/src/pos_receipt.dart';
import 'package:pn_pos/src/pos_receipt_layout.dart';
import 'package:pn_types/src/addon.dart';
import 'package:pn_types/src/category.dart';
import 'package:pn_types/src/pos.dart';
import 'package:pn_types/src/product.dart';
import 'package:test/test.dart';

import 'receipt_golden_cases.dart';
import 'receipt_layout_golden_cases.dart';

// `plan/struk-kustom/KONTRAK.md` in `finnesia-monorepo`.

POSReceiptRow row(
  POSReceiptSlot slot,
  String text, {
  POSReceiptAlign align = POSReceiptAlign.left,
  bool bold = false,
}) =>
    POSReceiptRow(slot: slot, text: text, align: align, bold: bold);

POSReceiptRow top(String text) => row(POSReceiptSlot.top, text);
POSReceiptRow item(String text) => row(POSReceiptSlot.item, text);
POSReceiptRow bottom(String text) => row(POSReceiptSlot.bottom, text);

const ani = NamedRef(id: 's1', name: 'Ani');
const budi = NamedRef(id: 's2', name: 'Budi');

const _hair = Category(id: 'c1', name: 'Rambut');

const goods = [
  SalesInvoiceItem(
    id: 'i1',
    quantity: 1,
    price: 50000,
    lineSubtotal: 50000,
    lineTotal: 50000,
    note: 'pendek',
    sales: ani,
    product: SalesInvoiceItemProduct(
      id: 'p1',
      name: 'Potong Rambut',
      sku: 'PTG-1',
      category: _hair,
    ),
    menuChoices: [MenuChoice(group: 'Gaya', name: 'Bob', quantity: 1)],
  ),
  SalesInvoiceItem(
    id: 'i2',
    parentItemId: 'i1',
    quantity: 1,
    price: 10000,
    lineSubtotal: 10000,
    lineTotal: 10000,
    sales: ani,
    product: SalesInvoiceItemProduct(id: 'p2', name: 'Vitamin', sku: 'VIT'),
  ),
  SalesInvoiceItem(
    id: 'i3',
    quantity: 1,
    price: 30000,
    lineSubtotal: 30000,
    lineTotal: 30000,
    sales: budi,
    product: SalesInvoiceItemProduct(id: 'p3', name: 'Creambath'),
  ),
];

ReceiptSale sale({
  List<SalesInvoiceItem> items = goods,
  String status = 'POSTED',
  List<PaymentLine> payments = const [
    (method: 'CASH', methodName: null, amount: 100000),
  ],
}) =>
    (
      number: 'POS-0001',
      createdAt: '2027-01-01T03:00:00Z',
      transactionDate: '2027-01-01',
      outletName: 'Salon Pusat',
      cashierName: 'Citra',
      tableNumber: '7',
      queueNumber: 'A12',
      subtotal: 90000,
      discountAmount: 0,
      discountPercent: 0,
      taxAmount: 0,
      grandTotal: 90000,
      tenderedAmount: 100000,
      changeAmount: 10000,
      status: status,
      invoiceItems: invoiceItemsOf(items),
      taxItems: null,
      payments: payments,
      promotionDiscountAmount: null,
      promotions: null,
    );

ReceiptLayoutUse use(
  List<POSReceiptRow> rows, {
  List<POSReceiptPart> hidden = const [],
  String? number = 'POS-0001',
  String? customerName,
  String? channelName,
  String? note,
  String? salesName,
}) =>
    (
      layout: POSReceiptLayout(rows: rows, hidden: hidden),
      number: number,
      customerName: customerName,
      channelName: channelName,
      note: note,
      salesName: salesName,
    );

Uint8List receiptOf(
  ReceiptLayoutUse? layout, {
  ReceiptSale? of,
  int columns = 32,
  String? footer = 'Terima kasih',
}) =>
    formatReceiptEscPos(of ?? sale(), 'Barang', goldenReceiptLabels, footer,
        true, columns, false, defaultTearFeedLines, null, layout);

Uint8List named(
  ReceiptNameUse? name, {
  ReceiptLayoutUse? layout,
  int columns = 32,
}) =>
    formatReceiptEscPos(sale(), 'Barang', goldenReceiptLabels, 'Terima kasih',
        true, columns, false, defaultTearFeedLines, null, layout, name);

Uint8List namedBill(ReceiptNameUse? name, {int columns = 32}) =>
    formatBillEscPos(
      (
        printedAt: '2027-01-01T03:00:00Z',
        outletName: 'Salon Pusat',
        cashierName: 'Citra',
        customerName: null,
        tableNumber: null,
        queueNumber: null,
        subtotal: 1000,
        discountAmount: 0,
        discountPercent: 0,
        taxAmount: 0,
        grandTotal: 1000,
        invoiceItems: null,
        taxItems: null,
        promotionDiscountAmount: null,
        promotions: null,
      ),
      'Barang',
      const BillEscPosLabels(
        title: 'TAGIHAN',
        customer: 'Pelanggan',
        receipt: goldenReceiptLabels,
      ),
      columns: columns,
      name: name,
    );

/// The rows as they land on paper, without the style commands.
List<String> paper(Uint8List bytes) => utf8
    .decode(bytes)
    .replaceAll(RegExp(r'\x1b@|\x1b[aE][\x00-\x02]'), '')
    .split('\n');

final divider = '-' * 32;

void main() {
  setUpAll(() async {
    await initializePosDateTime();
    initializePosNumberFormat();
    useFixedLocalZone(Duration.zero);
  });

  group('without a layout', () {
    final golden = {
      for (final line in File('test/fixtures/receipt-layout-golden.txt')
          .readAsLinesSync()
          .where((r) => r.isNotEmpty))
        line.split('\t').first: line.split('\t').last,
    };
    test('every slip and ticket prints the bytes it printed before layouts',
        () {
      final now = receiptLayoutGoldenOutputs();
      expect(golden, hasLength(13));
      expect(now.keys, golden.keys);
      for (final name in golden.keys) {
        expect(now[name], golden[name], reason: name);
      }
    });

    test('the outlet as the name prints the same bytes, known company or not',
        () {
      for (final companyName in ['PT Melati Jaya', null]) {
        final name =
            (mode: POSReceiptNameMode.outlet, companyName: companyName);
        expect(named(name), receiptOf(null));
        expect(namedBill(name), namedBill(null));
      }
      const unknown = (mode: POSReceiptNameMode.both, companyName: null);
      expect(named(unknown), receiptOf(null));
    });

    test('a layout that changes nothing prints the same bytes', () {
      expect(receiptOf(use(const [])), receiptOf(null));
    });
  });

  test(
      'the names stand centred and unbolded under the title, the company '
      'wrapped by word to the paper', () {
    const long = (
      mode: POSReceiptNameMode.both,
      companyName: 'PT Melati Jaya Sejahtera Abadi Nusantara',
    );
    const centred = '\x1ba\x01\x1bE\x01';
    for (final (columns, company) in [
      (32, 'PT Melati Jaya Sejahtera Abadi\nNusantara'),
      (48, 'PT Melati Jaya Sejahtera Abadi Nusantara'),
    ]) {
      final names = '\x1bE\x00$company\nSalon Pusat\n';
      final receipt = utf8.decode(named(long, columns: columns));
      final title = receipt.substring(
        receipt.indexOf(centred) + centred.length,
        receipt.indexOf('\x1bE\x00'),
      );
      expect(receipt, contains('$centred$title$names'));
      expect(
        utf8.decode(namedBill(long, columns: columns)),
        contains('${centred}TAGIHAN\n$names\x1ba\x00'),
      );
    }
  });

  test('a layout that hides the outlet prints no name at all', () {
    const both = (
      mode: POSReceiptNameMode.both,
      companyName: 'PT Melati Jaya',
    );
    List<String> rows(ReceiptLayoutUse layout) =>
        paper(named(both, layout: layout));
    expect(rows(use(const [])), contains('PT Melati Jaya'));
    final hidden = rows(use(const [], hidden: [POSReceiptPart.outlet]));
    expect(hidden, isNot(contains('PT Melati Jaya')));
    expect(hidden, isNot(contains('Salon Pusat')));
  });

  // The web's own file, copied byte for byte: one rule, two tills.
  group('receipt-layout-cases.json', () {
    final cases = jsonDecode(
      File('test/fixtures/receipt-layout-cases.json').readAsStringSync(),
    ) as Map<String, dynamic>;
    List<Map<String, dynamic>> of(String name) =>
        (cases[name] as List).cast<Map<String, dynamic>>();

    for (final c in of('resolve')) {
      test('resolve: ${c['name']}', () {
        // Through the settings' own reader, as the layouts reach the till.
        final layouts = POSPreferences.fromJson({
          'require_shift': false,
          'receipt_layouts': c['layouts'],
        }).receiptLayouts;
        final picked = pickReceiptLayout(
          layouts,
          outletId: c['outlet_id'] as String?,
          branchId: c['branch_id'] as String?,
        );
        expect(picked?.id, c['expected']);
      });
    }

    for (final c in of('names')) {
      test('names: ${c['name']}', () {
        final settings = POSPreferences.fromJson({
          'require_shift': false,
          'receipt_name_mode': c['general'],
        });
        final layout = c['layout'] as Map<String, dynamic>?;
        final names = receiptNames(
          layout == null ? null : POSReceiptLayout.fromJson(layout),
          (
            mode: settings.receiptNameMode,
            companyName: c['company'] as String?,
          ),
          outletName: c['outlet'] as String?,
        );
        expect([names.company, names.outlet].nonNulls, c['expect']);
      });
    }

    for (final c in of('content')) {
      final sold = c['sale'] as Map<String, dynamic>;
      final invoice = sold['invoice'] as Map<String, dynamic>;
      final items = [
        for (final i in (invoice['items'] as List).cast<Map<String, dynamic>>())
          SalesInvoiceItem.fromJson({
            'line_subtotal': i['price'],
            'line_total': i['price'],
            ...i,
          }),
      ];
      String? nameOf(Object? ref) => (ref as Map?)?['name'] as String?;
      final layout = (
        layout: POSReceiptLayout.fromJson(c['layout'] as Map<String, dynamic>),
        number: sold['number'] as String?,
        customerName: nameOf(invoice['customer']),
        channelName: nameOf(sold['sales_channel']),
        note: sold['notes'] as String?,
        salesName: nameOf(invoice['sales']),
      );
      final content = receiptContent(layout, (
        outletName: nameOf(sold['outlet']),
        cashierName: nameOf(sold['cashier']),
        tableNumber: sold['table_number'] as String?,
        queueNumber: sold['queue_number'] as String?,
        date: c['date'] as String,
        items: invoiceItemsOf(items),
      ));
      final rows = c['rows'] as Map<String, dynamic>;
      final printed = c['printed'] as Map<String, dynamic>;
      List<Map<String, Object>> json(List<ReceiptLayoutRow> rows) => [
            for (final r in rows)
              {'text': r.text, 'align': r.align.wire, 'bold': r.bold},
          ];

      test('content: ${c['name']}', () {
        expect(json(content.top), rows['top']);
        expect(json(content.bottom), rows['bottom']);
        for (final i in items.where((i) => i.parentItemId == null)) {
          expect(json(content.under(i.id)), (rows['items'] as Map)[i.id]);
        }
        expect(
          [
            for (final p in POSReceiptPart.values)
              if (content.hides(p)) p.wire,
          ],
          (c['layout'] as Map)['hidden'],
        );
      });

      test('printed: ${c['name']}', () {
        // The same slip without the layout's rows, and the expected rows put in their places.
        final slip = sale(items: items, payments: const []);
        final columns = c['columns'] as int;
        List<String> print(List<POSReceiptRow> rows) => paper(receiptOf(
              (
                layout: layout.layout.copyWith(rows: rows),
                number: layout.number,
                customerName: layout.customerName,
                channelName: layout.channelName,
                note: layout.note,
                salesName: layout.salesName,
              ),
              of: (
                number: slip.number,
                createdAt: slip.createdAt,
                transactionDate: slip.transactionDate,
                outletName: nameOf(sold['outlet']),
                cashierName: nameOf(sold['cashier']),
                tableNumber: sold['table_number'] as String?,
                queueNumber: sold['queue_number'] as String?,
                subtotal: slip.subtotal,
                discountAmount: slip.discountAmount,
                discountPercent: slip.discountPercent,
                taxAmount: slip.taxAmount,
                grandTotal: slip.grandTotal,
                tenderedAmount: slip.tenderedAmount,
                changeAmount: slip.changeAmount,
                status: slip.status,
                invoiceItems: slip.invoiceItems,
                taxItems: slip.taxItems,
                payments: slip.payments,
                promotionDiscountAmount: slip.promotionDiscountAmount,
                promotions: slip.promotions,
              ),
              columns: columns,
            ));
        final plain = print(const []);
        final rule = '-' * columns;
        final first = plain.indexOf(rule);
        final last = plain.lastIndexOf(rule);
        final ordered = [...items]
          ..sort((a, b) => (a.lineOrder ?? 0) - (b.lineOrder ?? 0));
        final menus = ordered.where((i) => i.parentItemId == null).toList();
        final names = {for (final m in menus) m.product?.name ?? '': m.id};
        final goods = <String>[];
        // A menu's rows go right after its own price row, before its add-ons.
        String? open;
        for (final line in plain.sublist(first + 1, last)) {
          goods.add(line);
          if (names[line] case final id?) {
            open = id;
          } else if (open case final id? when line.startsWith('1 x ')) {
            goods.addAll(
              ((printed['items'] as Map)[id] as List).cast<String>(),
            );
            open = null;
          }
        }
        final end = plain.lastIndexOf('Terima kasih') - 1;
        final actual = print(layout.layout.rows);
        final time = formatDateTime(slip.createdAt);
        List<String> rowsOf(String slot) => [
              for (final r in printed[slot] as List)
                (r as String).replaceAll(c['date'] as String, time),
            ];
        expect(actual, [
          ...plain.sublist(0, first),
          ...rowsOf('top'),
          rule,
          ...goods,
          ...plain.sublist(last, end),
          ...rowsOf('bottom'),
          ...plain.sublist(end),
        ]);
      });
    }
  });

  group('pickReceiptLayout', () {
    const all = POSReceiptLayout(id: 'all');
    const all2 = POSReceiptLayout(id: 'all2');
    const branch = POSReceiptLayout(id: 'branch', branchIds: ['b0', 'b1']);
    const outlet = POSReceiptLayout(id: 'outlet', outletIds: ['o1']);
    const both =
        POSReceiptLayout(id: 'both', branchIds: ['b1'], outletIds: ['o9']);

    String? pick(
      List<POSReceiptLayout> layouts, {
      String outletId = 'o1',
      String? branchId = 'b1',
    }) =>
        pickReceiptLayout(layouts, outletId: outletId, branchId: branchId)?.id;

    test('the outlet wins over its branch, and the branch over every place',
        () {
      expect(pick([all, branch, outlet]), 'outlet');
      expect(pick([all, branch, outlet], outletId: 'o2'), 'branch');
      expect(pick([all, branch], outletId: 'o2', branchId: 'b9'), 'all');
    });

    test('the first of equals', () {
      expect(pick([all, all2]), 'all');
      expect(pick([all2, all]), 'all2');
    });

    test('a layout naming outlets and branches applies to either', () {
      expect(pick([both]), 'both');
      expect(pick([both], outletId: 'o9', branchId: 'b2'), 'both');
    });

    test('a layout for other places is never used', () {
      expect(pick([both, outlet], outletId: 'o2', branchId: 'b2'), isNull);
      expect(pick(const []), isNull);
    });

    test('an unknown branch or outlet matches no named place', () {
      const blank = POSReceiptLayout(
        id: 'blank',
        branchIds: [''],
        outletIds: [''],
      );
      expect(pick([branch, all], branchId: null), 'all');
      expect(pick([blank, all], outletId: '', branchId: ''), 'all');
    });
  });

  group('the rows of a layout', () {
    test(
        'top goes after the header, item under each menu, bottom before the '
        'footer', () {
      final rows = paper(receiptOf(use([
        top('Terapis: {sales}'),
        item('Terapis: {sales}'),
        bottom('Simpan struk ini'),
      ])));
      final header = rows.indexOf('Metode: Metode CASH');
      expect(
        rows.sublist(header, header + 13),
        [
          'Metode: Metode CASH',
          'Terapis: Ani, Budi',
          divider,
          'Potong Rambut',
          '  Catatan: pendek',
          '1 x Rp 50.000          Rp 50.000',
          '  - Bob',
          '  Terapis: Ani',
          '  + Vitamin',
          '    1 x Rp 10.000      Rp 10.000',
          'Creambath',
          '1 x Rp 30.000          Rp 30.000',
          '  Terapis: Budi',
        ],
      );
      final end = rows.indexWhere((r) => r.startsWith('Kembali'));
      expect(
        rows.sublist(end + 1, end + 4),
        ['Simpan struk ini', '', 'Terima kasih'],
      );
    });

    test('bottom comes after the void mark', () {
      final rows = paper(receiptOf(
        use([bottom('Simpan struk ini')]),
        of: sale(status: 'VOID'),
      ));
      expect(rows[rows.indexOf('DIBATALKAN') + 1], 'Simpan struk ini');
    });

    test('every value of the sale fills its placeholder', () {
      final rows = paper(receiptOf(
        use(
          [
            top('{customer}|{cashier}|{outlet}'),
            top('{number}|{date}'),
            top('{table}|{queue}|{channel}|{note}'),
          ],
          customerName: 'Sri',
          channelName: 'GoFood',
          note: 'kado',
        ),
      ));
      expect(
        rows,
        containsAllInOrder([
          'Sri|Citra|Salon Pusat',
          'POS-0001|1 Jan 2027, 03.00',
          '7|A12|GoFood|kado',
        ]),
      );
    });

    test('an item fills its code and category', () {
      final rows = paper(receiptOf(use([item('{sku} / {category}')])));
      expect(rows, contains('  PTG-1 / Rambut'));
      // Creambath has neither, and an add-on prints no item row.
      expect(rows.where((r) => r.contains(' / ')), hasLength(1));
      expect(rows.where((r) => r.contains('VIT')), isEmpty);
    });

    test('a row whose placeholders are all empty is left out', () {
      final rows = paper(receiptOf(use([
        top('Pelanggan: {customer}'),
        top('Catatan: {note} {channel}'),
        top('{customer} di {outlet}'),
      ], note: '  ')));
      expect(rows.where((r) => r.startsWith('Pelanggan')), isEmpty);
      expect(rows.where((r) => r.startsWith('Catatan')), isEmpty);
      expect(rows, contains('di Salon Pusat'));
    });

    test('other braces are plain text, and a value is not filled again', () {
      final rows = paper(receiptOf(use(
        [top('{} {Promo} { sales } {customer}')],
        customerName: '{outlet}',
      )));
      expect(rows, contains('{} {Promo} { sales } {outlet}'));
    });

    test('the sale salesperson stands in only when no line has one', () {
      final plain = [for (final g in goods) g.copyWith(sales: null)];
      final layout = use([top('Terapis: {sales}')], salesName: 'Dewi');
      expect(paper(receiptOf(layout, of: sale(items: plain))),
          contains('Terapis: Dewi'));
      expect(paper(receiptOf(layout)), contains('Terapis: Ani, Budi'));
    });

    test('hidden outlet and cashier still fill their placeholders', () {
      final rows = paper(receiptOf(use(
        [bottom('{cashier} - {outlet}')],
        hidden: const [POSReceiptPart.cashier, POSReceiptPart.outlet],
      )));
      expect(rows, contains('Citra - Salon Pusat'));
      expect(rows, isNot(contains('Kasir: Citra')));
      expect(rows, isNot(contains('Salon Pusat')));
    });

    test('long text wraps by word, set in under an item', () {
      final text = 'Garansi tujuh hari untuk semua jasa {sku}';
      final rows = paper(receiptOf(use([top(text), item(text)])));
      expect(
        rows,
        containsAllInOrder([
          'Garansi tujuh hari untuk semua',
          'jasa {sku}',
          divider,
          '  Garansi tujuh hari untuk semua',
          '  jasa PTG-1',
        ]),
        reason: 'wrapped',
      );
    });

    test('alignment and bold apply to the row alone', () {
      final bytes = receiptOf(use([
        row(
          POSReceiptSlot.top,
          'Promo',
          align: POSReceiptAlign.center,
          bold: true,
        ),
        row(POSReceiptSlot.item, 'Ya',
            align: POSReceiptAlign.right, bold: true),
        row(POSReceiptSlot.bottom, 'Akhir', align: POSReceiptAlign.right),
      ]));
      final text = utf8.decode(bytes);
      expect(
        text,
        contains('\x1ba\x01\x1bE\x01Promo\n\x1bE\x00\x1ba\x00$divider'),
      );
      // An item row stays at the left whatever its layout says.
      expect(text, contains('\x1bE\x01  Ya\n\x1bE\x00'));
      expect(text, contains('\x1ba\x02Akhir\n\x1ba\x00'));
    });
  });

  group('hidden parts', () {
    late final full = paper(receiptOf(null));
    for (final (part, rows) in const [
      (POSReceiptPart.outlet, ['Salon Pusat']),
      (POSReceiptPart.cashier, ['Kasir: Citra']),
      (POSReceiptPart.table, ['No. Meja: 7']),
      (POSReceiptPart.queue, ['No. Antrian: A12']),
      (POSReceiptPart.itemNote, ['  Catatan: pendek']),
    ]) {
      test('${part.wire} alone goes, the rest stays', () {
        final shown = paper(receiptOf(use(const [], hidden: [part])));
        expect(full, containsAll(rows));
        expect(shown, [
          for (final r in full)
            if (!rows.contains(r)) r,
        ]);
      });
    }

    test('everything hidden keeps every locked part', () {
      final shown = paper(receiptOf(
        use(const [], hidden: POSReceiptPart.values),
        of: sale(status: 'VOID'),
      ));
      for (final locked in [
        'STRUK',
        'POS-0001',
        '1 Jan 2027, 03.00',
        'Metode: Metode CASH',
        'Potong Rambut',
        'DIBATALKAN',
        'Terima kasih',
        'finnesia.com',
      ]) {
        expect(shown, contains(locked));
      }
      for (final amount in ['Subtotal', 'Total', 'Bayar', 'Kembali']) {
        expect(shown.any((r) => r.startsWith(amount)), isTrue, reason: amount);
      }
    });
  });

  group('a cart not recorded yet', () {
    const cut = Product(
      id: 'p1',
      name: 'Potong Rambut',
      unitId: 'u',
      sellPrice: 50000,
      sku: 'PTG-1',
      category: _hair,
    );
    const lines = [
      CartLine(id: 'l1', product: cut, qty: 1),
      CartLine(
        id: 'l2',
        product: cut,
        qty: 1,
        salesId: 's2',
        salesName: 'Budi',
      ),
    ];

    BillSale bill({bool salesCommission = true}) => cartBillSale(
          lines: lines,
          transactionPromotions: const [],
          summary: summarizeCart(lines, const [], const BillDiscount(), null),
          printedAt: '2027-01-01T03:00:00Z',
          outletName: 'Salon Pusat',
          cashierName: 'Citra',
          customerName: 'Sri',
          salesCommission: salesCommission,
          salesId: 's1',
          salesName: 'Ani',
        );
    List<String> billPaper(BillSale bill, ReceiptLayoutUse layout) =>
        paper(formatBillEscPos(
          bill,
          'Barang',
          const BillEscPosLabels(
            title: 'TAGIHAN',
            customer: 'Pelanggan',
            receipt: goldenReceiptLabels,
          ),
          layout: layout,
        ));

    test('the bill names the salesperson a line will be booked to', () {
      final rows = billPaper(
        bill(),
        use(
          [
            top('Terapis: {sales}'),
            top('Nota {number}'),
            item('{sku} {sales}'),
            bottom('{date}'),
          ],
          number: null,
          hidden: const [POSReceiptPart.cashier],
        ),
      );
      expect(
        rows,
        containsAllInOrder([
          'Pelanggan: Sri',
          'Terapis: Ani, Budi',
          divider,
          '  PTG-1 Ani',
          '  PTG-1 Budi',
          '1 Jan 2027, 03.00',
        ]),
      );
      expect(rows.where((r) => r.startsWith('Nota')), isEmpty);
      expect(rows.where((r) => r.startsWith('Kasir')), isEmpty);
    });

    test("an add-on is booked to its menu's salesperson, not the bill's", () {
      final withAddon = [
        lines.last,
        const CartLine(
          id: 'l3',
          product: cut,
          qty: 1,
          addon: CartAddon(
            parentId: 'l2',
            groupId: 'g',
            optionId: 'o',
            perUnit: 1,
          ),
        ),
      ];
      final figures = cartReceiptFigures(
        lines: withAddon,
        transactionPromotions: const [],
        summary: summarizeCart(withAddon, const [], const BillDiscount(), null),
        salesCommission: true,
        salesId: 's1',
        salesName: 'Ani',
      );
      expect(figures.items.map((i) => i.sales), [budi, budi]);
    });

    test('nobody is named while the commission add-on is off', () {
      final rows = billPaper(
        bill(salesCommission: false),
        use([top('Terapis: {sales}'), item('Terapis: {sales}')]),
      );
      expect(rows.where((r) => r.contains('Terapis')), isEmpty);
    });

    PendingSale queued({bool salesCommission = true}) => buildPendingSale(
          clientRef: 'REF',
          companyId: 'c',
          outletId: 'o',
          cashierId: 'u',
          shiftId: null,
          transactionDate: '2027-01-01',
          lines: lines,
          payments: const [POSTenderDTO(method: 'CASH', amount: 100000)],
          discountAmount: 0,
          customerName: 'Sri',
          salesChannelName: 'GoFood',
          salesId: 's1',
          salesName: 'Ani',
          salesCommission: salesCommission,
        );

    test('a queued sale keeps the names through its JSON', () {
      final sent = queued();
      final back = PendingSale.fromJson(
        jsonDecode(jsonEncode(sent)) as Map<String, dynamic>,
      );
      expect(back, sent);
      expect(back.receipt.customerName, 'Sri');
      expect(back.receipt.salesChannelName, 'GoFood');
      expect(back.receipt.items.map((i) => i.sales), [ani, budi]);
      expect(back.receipt.items.first.product?.sku, 'PTG-1');
      // None of it is sent: the checkout knows ids only.
      expect(jsonEncode(toCheckoutPayload(back)), isNot(contains('Sri')));
    });

    test('an entry queued before the names reads, without them', () {
      final json =
          jsonDecode(jsonEncode(queued(salesCommission: false))) as Map;
      final receipt = json['receipt'] as Map
        ..remove('customerName')
        ..remove('salesChannelName');
      expect(jsonEncode(receipt), isNot(contains('"sales"')));
      final back = PendingSale.fromJson(json.cast<String, dynamic>());
      expect(back.receipt.customerName, isNull);
      expect(back.receipt.items.first.sales, isNull);
    });

    test('blank names are not kept', () {
      final entry = buildPendingSale(
        clientRef: 'REF',
        companyId: 'c',
        outletId: 'o',
        cashierId: 'u',
        shiftId: null,
        transactionDate: '2027-01-01',
        lines: lines.take(1).toList(),
        payments: const [],
        discountAmount: 0,
        customerName: '',
        salesChannelName: '',
      );
      expect(entry.receipt.customerName, isNull);
      expect(entry.receipt.salesChannelName, isNull);
    });
  });
}
