/*
 * Copyright (c) Portalnesia - All Rights Reserved
 * Unauthorized copying of this file, via any medium is strictly prohibited
 * Proprietary and confidential
 * Written by Putu Aditya <aditya@portalnesia.com>
 */

import 'package:flutter_test/flutter_test.dart';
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

String _tenderMethod(String method) => method;

String _paidByMethod(String method) => 'Paid by $method';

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
  invoiceItems:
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
        ),
      ],
  taxItems: taxItems,
  payments: const [(method: 'CASH', amount: 50000)],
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
  payments: const [(method: 'CASH', amount: 50000)],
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
}
