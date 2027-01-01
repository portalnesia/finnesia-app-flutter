/*
 * Copyright (c) Portalnesia - All Rights Reserved
 * Unauthorized copying of this file, via any medium is strictly prohibited
 * Proprietary and confidential
 * Written by Putu Aditya <aditya@portalnesia.com>
 */

import 'dart:typed_data';

import 'package:flutter_test/flutter_test.dart';
import 'package:image/image.dart' as img;
import 'package:pdf/pdf.dart';
import 'package:pn_pos/src/datetime.dart';
import 'package:pn_pos/src/escpos.dart';
import 'package:pn_pos/src/escpos_pdf_layout.dart';
import 'package:pn_pos/src/format.dart';
import 'package:pn_pos/src/pos_escpos_format.dart';
import 'package:pn_pos/src/pos_receipt.dart';
import 'package:pn_pos/src/tax_presentation.dart';
import 'package:pn_types/src/pos.dart';
import 'package:pn_types/src/pos_promotion.dart';
import 'package:pos/printer/windows_receipt_pdf.dart';

String _tenderMethod(String method, String? _) => method;

String _paidByMethod(String method, String? _) => 'Paid by $method';

String _discountPercent(String percent) => 'Discount ($percent%)';

String _discountDetail(String detail) => 'Discount ($detail)';

String _initialDiscount(
  POSInitialDiscountSource? source,
  String label,
  String value,
) => '$label discount $value';

const _labels = ReceiptEscPosLabels(
  title: 'Receipt',
  cashier: 'Cashier',
  tableNumber: 'Table',
  queueNumber: 'Queue',
  discount: 'Discount',
  subtotal: 'Subtotal',
  tax: 'Tax',
  paymentMethodLabel: 'Payment method',
  paymentTotal: 'Total',
  cashTendered: 'Cash tendered',
  change: 'Change',
  voided: 'VOIDED',
  noItems: 'No items',
  tenderMethod: _tenderMethod,
  paidByMethod: _paidByMethod,
  taxIncludedNote: 'Tax included',
  note: 'Note',
  discountPercent: _discountPercent,
  discountDetail: _discountDetail,
  initialDiscount: _initialDiscount,
  finnesiaBranding: 'Finnesia POS',
);

const _thermalPageFormat = PdfPageFormat(
  80 * PdfPageFormat.mm,
  300 * PdfPageFormat.mm,
);

ReceiptSale _sale({
  List<InvoiceItem>? items,
  String? status,
  num? discountPercent,
  num taxAmount = 0,
  List<TaxPresentationItem>? taxItems,
}) => (
  number: 'POS-0007',
  createdAt: '2026-11-11T01:30:00Z',
  transactionDate: null,
  outletName: 'Outlet Pusat',
  cashierName: 'Putu',
  tableNumber: '12',
  queueNumber: '45',
  subtotal: 50000,
  discountAmount: 1000,
  discountPercent: discountPercent,
  taxAmount: taxAmount,
  grandTotal: 49000,
  tenderedAmount: 50000,
  changeAmount: 1000,
  status: status ?? POSSaleStatus.posted.wire,
  invoiceItems: InvoiceItems.plain(
    items ??
        const [
          (
            id: 'i1',
            productName: 'Kopi Susu Café',
            description: null,
            quantity: 2,
            price: 25000,
            discountPercent: null,
            discountAmount: 1000,
            lineSubtotal: 49000,
            lineTotal: 49000,
            category: null,
            note: null,
            discountFormula: null,
            manualDiscountFormula: null,
            promotions: null,
            initialDiscountFormula: null,
            initialDiscountSource: null,
            initialDiscountLabel: null,
            serials: null,
            soldUnit: null,
          ),
        ],
  ),
  taxItems: taxItems,
  payments: const [(method: 'CASH', methodName: null, amount: 50000)],
  promotionDiscountAmount: null,
  promotions: null,
);

ReceiptSale _pendingSale() => (
  number: 'BELUM TERKIRIM',
  createdAt: '2026-11-11T01:30:00Z',
  transactionDate: null,
  outletName: 'Outlet Pusat',
  cashierName: 'Putu',
  tableNumber: null,
  queueNumber: null,
  subtotal: 50000,
  discountAmount: 0,
  discountPercent: null,
  taxAmount: 0,
  grandTotal: 50000,
  tenderedAmount: 50000,
  changeAmount: 0,
  status: '',
  invoiceItems: _sale().invoiceItems,
  taxItems: null,
  payments: const [(method: 'CASH', methodName: null, amount: 50000)],
  promotionDiscountAmount: null,
  promotions: null,
);

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  setUpAll(() async {
    initializePosNumberFormat();
    await initializePosDateTime();
    useFixedLocalZone(Duration.zero);
  });

  group('Windows ordinary-printer PDF receipt', () {
    test(
      'keeps the centered tenant footer and branding gap from Bluetooth',
      () {
        for (final sale in [_sale(), _pendingSale()]) {
          final lines = parseEscPosPdfLayout(
            formatReceiptEscPos(
              sale,
              'Unknown item',
              _labels,
              'Terima kasih\nSampai jumpa',
              true,
              32,
            ),
          );
          final footerStart = lines.indexWhere(
            (line) => line.text == 'Terima kasih',
          );

          expect(footerStart, greaterThanOrEqualTo(0));
          expect(lines[footerStart].alignment, EscPosAlign.center);
          expect(lines[footerStart].bold, isFalse);
          expect(lines[footerStart + 1].text, 'Sampai jumpa');
          expect(lines[footerStart + 2].text, '');
          expect(lines[footerStart + 3].text, 'Finnesia POS');
          expect(lines[footerStart + 3].alignment, EscPosAlign.center);
        }
      },
    );

    test('renders a normal sale into a valid PDF document', () async {
      final bytes = await renderReceiptPdf(
        escPosBytes: formatReceiptEscPos(
          _sale(),
          'Unknown item',
          _labels,
          'Terima kasih\nSampai jumpa',
          true,
          32,
        ),
        columns: 32,
        pageFormat: _thermalPageFormat,
      );

      expect(bytes, isNotEmpty);
      expect(String.fromCharCodes(bytes.take(5)), '%PDF-');
      expect(String.fromCharCodes(bytes), contains('NotoSansMono-Regular'));
      expect(String.fromCharCodes(bytes), contains('NotoSansMono-Bold'));
      expect(bytes.length, greaterThan(1000));
    });

    test(
      'renders empty and voided sales without requiring printer hardware',
      () async {
        final bytes = await renderReceiptPdf(
          escPosBytes: formatReceiptEscPos(
            _sale(items: const [], status: POSSaleStatus.voided.wire),
            'Unknown item',
            _labels,
            null,
            true,
            32,
          ),
          columns: 32,
          pageFormat: PdfPageFormat.a4,
        );

        expect(String.fromCharCodes(bytes.take(5)), '%PDF-');
        expect(bytes.length, greaterThan(500));
      },
    );

    test('the note rows and the percent label reach the PDF layout', () {
      final noted = _sale(
        discountPercent: 10,
        items: const [
          (
            id: 'i1',
            productName: 'Nasi Goreng',
            description: null,
            quantity: 1,
            price: 25000,
            discountPercent: null,
            discountAmount: null,
            lineSubtotal: 25000,
            lineTotal: 25000,
            category: null,
            note: 'tanpa bawang goreng dan tanpa seledri pedasnya dipisah ya',
            discountFormula: null,
            manualDiscountFormula: null,
            promotions: null,
            initialDiscountFormula: null,
            initialDiscountSource: null,
            initialDiscountLabel: null,
            serials: null,
            soldUnit: null,
          ),
        ],
      );

      final texts = [
        for (final line in parseEscPosPdfLayout(
          formatReceiptEscPos(noted, 'Unknown item', _labels, null, true, 32),
        ))
          line.text,
      ];

      final at = texts.indexOf('Nasi Goreng');
      expect(texts[at + 1], startsWith('  Note: tanpa bawang'));
      expect(texts[at + 2], startsWith('  '));
      expect(texts.any((t) => t.startsWith('Discount (10%)')), isTrue);
    });

    // The PDF is drawn from the Bluetooth bytes, so the tax rows come from the same formatter:
    // the added part as "Tax", the part inside the prices as the included note, before Total.
    test(
      'the included tax row reaches the PDF layout in place of the tax row',
      () {
        List<String> texts(ReceiptSale sale) => [
          for (final line in parseEscPosPdfLayout(
            formatReceiptEscPos(sale, 'Unknown item', _labels, null, true, 32),
          ))
            line.text,
        ];

        final inclusive = texts(
          _sale(
            taxAmount: 4855,
            taxItems: const [(isTaxInclusive: true, lineTax: 4855)],
          ),
        );
        final note = inclusive.indexWhere((t) => t.startsWith('Tax included'));
        expect(note, greaterThan(-1));
        expect(inclusive[note], endsWith(formatCurrency(4855)));
        expect(inclusive[note + 1], startsWith('Total'));
        expect(
          inclusive.any(
            (t) => t.startsWith('Tax ') && !t.startsWith('Tax included'),
          ),
          isFalse,
        );

        final mixed = texts(
          _sale(
            taxAmount: 5955,
            taxItems: const [
              (isTaxInclusive: true, lineTax: 4855),
              (isTaxInclusive: false, lineTax: 1100),
            ],
          ),
        );
        final added = mixed.indexWhere(
          (t) => t.startsWith('Tax ') && !t.startsWith('Tax included'),
        );
        expect(mixed[added], endsWith(formatCurrency(1100)));
        expect(mixed[added + 1], startsWith('Tax included'));
      },
    );
  });

  // The PDF is drawn from the Bluetooth bytes: each line is quantity x printed price with its
  // discounts under it, and the subtotal is what they come to in the printed prices.
  group('line amounts and the subtotal in the PDF layout', () {
    InvoiceItem item({
      required String id,
      required String name,
      required num price,
      required num lineSubtotal,
      required num lineTotal,
      num? discountAmount,
      String? discountFormula,
      List<SalesInvoicePromotion>? promotions,
    }) => (
      id: id,
      productName: name,
      description: null,
      quantity: 2,
      price: price,
      discountPercent: null,
      discountAmount: discountAmount,
      lineSubtotal: lineSubtotal,
      lineTotal: lineTotal,
      category: null,
      note: null,
      discountFormula: discountFormula,
      manualDiscountFormula: null,
      promotions: promotions,
      initialDiscountFormula: null,
      initialDiscountSource: null,
      initialDiscountLabel: null,
      serials: null,
      soldUnit: null,
    );

    final promoted = item(
      id: 'i1',
      name: 'Kopi Susu',
      price: 25000,
      lineSubtotal: 25000,
      lineTotal: 27750,
      promotions: const [
        SalesInvoicePromotion(
          id: 't1',
          invoiceItemId: 'i1',
          promotionId: 'prm_1',
          promotionName: 'Promo Kopi',
          sequence: 1,
          formula: '50',
          discountAmount: 25000,
        ),
      ],
    );
    final inclusive = item(
      id: 'i2',
      name: 'Teh',
      price: 11100,
      lineSubtotal: 20000,
      lineTotal: 22200,
    );
    const exclusiveTax = (isTaxInclusive: false, lineTax: 2750);
    const inclusiveTax = (isTaxInclusive: true, lineTax: 2200);

    ReceiptSale sale(
      List<InvoiceItem> items,
      List<TaxPresentationItem> taxItems,
      num subtotal,
      num tax,
    ) => (
      number: 'POS-0007',
      createdAt: '2026-11-11T01:30:00Z',
      transactionDate: null,
      outletName: null,
      cashierName: null,
      tableNumber: null,
      queueNumber: null,
      subtotal: subtotal,
      discountAmount: 0,
      discountPercent: null,
      taxAmount: tax,
      grandTotal: subtotal + tax,
      tenderedAmount: subtotal + tax,
      changeAmount: 0,
      status: POSSaleStatus.posted.wire,
      invoiceItems: InvoiceItems.plain(items),
      taxItems: taxItems,
      payments: const [(method: 'CASH', methodName: null, amount: 0)],
      promotionDiscountAmount: null,
      promotions: null,
    );

    String row(String left, String right) =>
        left + ' ' * (32 - left.length - right.length) + right;

    /// The PDF rows from the first item to the Total.
    List<String> slip(ReceiptSale sale, String firstItem) {
      final texts = [
        for (final line in parseEscPosPdfLayout(
          formatReceiptEscPos(sale, 'Unknown item', _labels, null, true, 32),
        ))
          line.text,
      ];
      final start = texts.indexOf(firstItem);
      final end = texts.indexWhere((t) => t.startsWith('Total'), start);
      return texts.sublist(start, end + 1);
    }

    test('(a) promotion, 11% added', () {
      expect(slip(sale([promoted], [exclusiveTax], 25000, 2750), 'Kopi Susu'), [
        'Kopi Susu',
        row('2 x Rp 25.000', 'Rp 50.000'),
        row('Promo Kopi', '-Rp 25.000'),
        '-' * 32,
        row('Subtotal', 'Rp 25.000'),
        row('Tax', 'Rp 2.750'),
        row('Total', 'Rp 27.750'),
      ]);
    });

    test('(b) 11% inside the price', () {
      expect(slip(sale([inclusive], [inclusiveTax], 20000, 2200), 'Teh'), [
        'Teh',
        row('2 x Rp 11.100', 'Rp 22.200'),
        '-' * 32,
        row('Subtotal', 'Rp 22.200'),
        row('Tax included', 'Rp 2.200'),
        row('Total', 'Rp 22.200'),
      ]);
    });

    test('(c) both on one sale', () {
      expect(
        slip(
          sale(
            [promoted, inclusive],
            [exclusiveTax, inclusiveTax],
            45000,
            4950,
          ),
          'Kopi Susu',
        ),
        [
          'Kopi Susu',
          row('2 x Rp 25.000', 'Rp 50.000'),
          row('Promo Kopi', '-Rp 25.000'),
          'Teh',
          row('2 x Rp 11.100', 'Rp 22.200'),
          '-' * 32,
          row('Subtotal', 'Rp 47.200'),
          row('Tax', 'Rp 2.750'),
          row('Tax included', 'Rp 2.200'),
          row('Total', 'Rp 49.950'),
        ],
      );
    });

    test('(d) untaxed, the cashier\'s 10% on the line', () {
      final cashier = item(
        id: 'i3',
        name: 'Kopi Susu',
        price: 25000,
        discountAmount: 5000,
        discountFormula: '10',
        lineSubtotal: 45000,
        lineTotal: 45000,
      );
      expect(
        slip(
          sale(
            [cashier],
            const [(isTaxInclusive: false, lineTax: 0)],
            45000,
            0,
          ),
          'Kopi Susu',
        ),
        [
          'Kopi Susu',
          row('2 x Rp 25.000', 'Rp 50.000'),
          row('Discount (10%)', '-Rp 5.000'),
          '-' * 32,
          row('Subtotal', 'Rp 45.000'),
          row('Total', 'Rp 45.000'),
        ],
      );
    });
  });

  // The Windows driver route reads the ticket's text back out of the ESC/POS bytes, and that
  // reader refuses a picture command. So it is handed the bytes without the logo, and the logo is
  // drawn from its PNG above the text (`plan/logo-struk-pos/SPEC.md` §7).
  group('the receipt logo on the Windows driver route', () {
    Uint8List onePixelPng() => img.encodePng(
      img.Image(width: 8, height: 4)..clear(img.ColorRgb8(0, 0, 0)),
    );

    Uint8List receipt() =>
        formatReceiptEscPos(_sale(), 'Unknown item', _labels, null, true, 32);

    bool hasImage(Uint8List pdf) =>
        String.fromCharCodes(pdf).contains('/Subtype/Image');

    test('draws the logo picture above the text', () async {
      final png = onePixelPng();
      final withLogo = await renderReceiptPdf(
        escPosBytes: receipt(),
        columns: 32,
        pageFormat: _thermalPageFormat,
        logo: (escpos: Uint8List(0), png: png, width: 256, height: 128),
      );
      final without = await renderReceiptPdf(
        escPosBytes: receipt(),
        columns: 32,
        pageFormat: _thermalPageFormat,
      );

      expect(hasImage(withLogo), isTrue);
      expect(hasImage(without), isFalse);
    });

    // A picture the driver route cannot read is no reason to hold the ticket back.
    test(
      'a logo picture that cannot be read prints the ticket without it',
      () async {
        final bytes = await renderReceiptPdf(
          escPosBytes: receipt(),
          columns: 32,
          pageFormat: _thermalPageFormat,
          logo: (
            escpos: Uint8List(0),
            png: Uint8List.fromList([1, 2, 3]),
            width: 256,
            height: 128,
          ),
        );

        expect(String.fromCharCodes(bytes.take(5)), '%PDF-');
        expect(hasImage(bytes), isFalse);
      },
    );

    // Why the logo never travels inside the bytes this route reads.
    test('the text reader refuses the bytes with the logo in them', () {
      final logo = Uint8List.fromList([
        0x1b, 0x61, 0x01, 0x1d, 0x76, 0x30, 0x00, 0x01, //
        0x00, 0x01, 0x00, 0xff, 0x1b, 0x61, 0x00,
      ]);
      expect(
        () => parseEscPosPdfLayout(
          formatReceiptEscPos(
            _sale(),
            'Unknown item',
            _labels,
            null,
            true,
            32,
            false,
            6,
            logo,
          ),
        ),
        throwsA(anything),
      );
    });
  });
}
