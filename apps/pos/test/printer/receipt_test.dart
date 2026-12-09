/*
 * Copyright (c) Portalnesia - All Rights Reserved
 * Unauthorized copying of this file, via any medium is strictly prohibited
 * Proprietary and confidential
 * Written by Putu Aditya <aditya@portalnesia.com>
 */

import 'dart:ui';

import 'package:flutter_test/flutter_test.dart';
import 'package:pn_pos/src/datetime.dart';
import 'package:pn_pos/src/format.dart';
import 'package:pn_types/src/pos.dart';
import 'package:pn_types/src/pos_promotion.dart';
import 'package:pos/l10n/app_localizations.dart';
import 'package:pos/printer/receipt.dart';

// The customer receipt, as the words and figures that end up on paper. The byte layout is the
// formatter's, ported and checked byte for byte against the web app in `pn_pos`; what is checked
// here is that this app hands it the right words and the right numbers.

POSSale _sale({
  List<POSSalePayment>? payments,
  POSSaleStatus status = POSSaleStatus.posted,
  num discount = 0,
  num tax = 0,
  num discountPercent = 0,
  List<SalesInvoiceItem>? items,
}) => POSSale(
  id: 'sale_1',
  number: 'POS-0007',
  shiftId: 's1',
  outletId: 'out_1',
  cashierId: 'user_1',
  transactionDate: '2026-09-20',
  subtotal: 50000,
  discountAmount: discount,
  discountPercent: discountPercent,
  taxAmount: tax,
  grandTotal: 50000 - discount + tax,
  tenderedAmount: 100000,
  changeAmount: 50000,
  status: status,
  createdAt: '2026-09-20T03:00:00Z',
  tableNumber: '12',
  queueNumber: '45',
  cashier: const NamedRef(id: 'user_1', name: 'Budi'),
  payments:
      payments ??
      const [POSSalePayment(id: 'p1', method: 'CASH', amount: 100000)],
  invoice: SalesInvoice(
    items:
        items ??
        const [
          SalesInvoiceItem(
            id: 'i1',
            quantity: 2,
            price: 25000,
            lineSubtotal: 50000,
            lineTotal: 50000,
            product: SalesInvoiceItemProduct(id: 'p', name: 'Kopi Susu'),
          ),
        ],
  ),
);

String _paper(
  POSSale sale, {
  String locale = 'id',
  String? outletName = 'Outlet Pusat',
  String? footerText,
}) => String.fromCharCodes(
  receiptBytes(
    sale,
    l10n: lookupL10n(Locale(locale)),
    outletName: outletName,
    footerText: footerText,
  ),
);

void main() {
  setUpAll(() async {
    initializePosNumberFormat();
    await initializePosDateTime();
    useFixedLocalZone(Duration.zero);
  });

  group('what the receipt says', () {
    test('names the shop, the sale and who rang it up', () {
      final paper = _paper(_sale());

      expect(paper, contains('Struk Penjualan'));
      expect(paper, contains('Outlet Pusat'));
      expect(paper, contains('POS-0007'));
      expect(paper, contains('Kasir: Budi'));
      expect(paper, contains('No. Meja: 12'));
      expect(paper, contains('No. Antrian: 45'));
    });

    test('is in the language of the cashier', () {
      final en = _paper(_sale(), locale: 'en');

      expect(en, isNot(contains('Struk Penjualan')));
      expect(en, contains('POS-0007'));
    });

    test('lists what was sold, with quantity, price and the line total', () {
      final paper = _paper(_sale());

      expect(paper, contains('Kopi Susu'));
      expect(paper, contains('2 x ${formatCurrency(25000)}'));
      expect(paper, contains(formatCurrency(50000)));
    });

    test(
      'a sale whose goods were not loaded says so rather than printing none',
      () {
        final paper = _paper(_sale(items: const []));

        expect(paper, contains('Tidak ada rincian barang'));
      },
    );

    test('a product deleted since the sale still gets a name', () {
      final paper = _paper(
        _sale(
          items: const [
            SalesInvoiceItem(
              id: 'i1',
              quantity: 1,
              price: 10000,
              lineSubtotal: 10000,
              lineTotal: 10000,
              product: SalesInvoiceItemProduct(id: 'gone', name: ''),
            ),
          ],
        ),
      );

      expect(paper, contains('Barang tidak dikenal'));
    });
  });

  group('the payment', () {
    test('cash names the tender and the change', () {
      final paper = _paper(_sale());

      expect(paper, contains('Bayar'));
      expect(paper, contains(formatCurrency(100000)));
      expect(paper, contains('Kembalian'));
      expect(paper, contains(formatCurrency(50000)));
    });

    test('a sale paid another way does not claim cash was handed over', () {
      final paper = _paper(
        _sale(
          payments: const [
            POSSalePayment(id: 'p1', method: 'QRIS', amount: 50000),
          ],
        ),
      );

      expect(paper, contains('Metode Pembayaran'));
      expect(paper, contains('QRIS'));
      expect(paper, isNot(contains('Kembalian')));
    });

    test('a split sale lists each payment', () {
      final paper = _paper(
        _sale(
          payments: const [
            POSSalePayment(id: 'p1', method: 'CASH', amount: 30000),
            POSSalePayment(id: 'p2', method: 'QRIS', amount: 20000),
          ],
        ),
      );

      expect(paper, contains('Bayar (Tunai)'));
      expect(paper, contains('Bayar (QRIS)'));
    });
  });

  group('what changes it', () {
    test('a voided sale is marked as voided', () {
      expect(_paper(_sale()), isNot(contains('DIBATALKAN')));
      expect(
        _paper(_sale(status: POSSaleStatus.voided)),
        contains('DIBATALKAN'),
      );
    });

    test('the footer of the tenant is printed when there is one', () {
      expect(_paper(_sale()), isNot(contains('Terima kasih')));
      expect(
        _paper(_sale(), footerText: 'Terima kasih'),
        contains('Terima kasih'),
      );
    });

    test('always centers Finnesia branding after the tenant footer', () {
      final paper = _paper(_sale(), footerText: 'Terima kasih');

      expect(
        paper,
        contains(
          '\x1Ba\x01Terima kasih\n\nFinnesia.com\nAplikasi Kasir Otomatis\n',
        ),
      );
    });

    test('no outlet name is no line, not a blank one', () {
      expect(
        _paper(_sale(), outletName: null),
        isNot(contains('Outlet Pusat')),
      );
    });
  });

  group('notes and a percent bill discount', () {
    final noted = [
      const SalesInvoiceItem(
        id: 'i1',
        quantity: 1,
        price: 25000,
        lineSubtotal: 25000,
        lineTotal: 25000,
        note: 'tidak pedas',
        product: SalesInvoiceItemProduct(id: 'p', name: 'Nasi Goreng'),
      ),
    ];

    test(
      'prints the line note under the item, in the language of the cashier',
      () {
        expect(
          _paper(_sale(items: noted)),
          contains('Nasi Goreng\n  Catatan: tidak pedas\n'),
        );
        expect(
          _paper(_sale(items: noted), locale: 'en'),
          contains('Nasi Goreng\n  Note: tidak pedas\n'),
        );
      },
    );

    test('names the percent a bill discount was', () {
      final paper = _paper(_sale(discount: 5000, discountPercent: 10));

      expect(paper, contains('Diskon (10%)'));
      expect(paper, contains('-${formatCurrency(5000)}'));
      expect(
        _paper(_sale(discount: 5000, discountPercent: 10), locale: 'en'),
        contains('Discount (10%)'),
      );
    });

    test('a flat bill discount keeps the plain label', () {
      expect(_paper(_sale(discount: 5000)), isNot(contains('Diskon (')));
    });

    test('receiptData carries the percent', () {
      expect(
        receiptData(_sale(discount: 5000, discountPercent: 12.5))
            .discountPercent,
        12.5,
      );
    });
  });

  // Contract §6 (T29): promotions by name with their rupiah, the starting discount by where it
  // came from, the cashier's step, and named transaction promotions; never the formula.
  group('promotions and the starting discount', () {
    SalesInvoiceItem line({
      POSInitialDiscountSource source = POSInitialDiscountSource.adjustment,
      String initial = '5',
    }) => SalesInvoiceItem(
      id: 'i1',
      quantity: 2,
      price: 25000,
      lineSubtotal: 41895,
      lineTotal: 41895,
      discountFormula: '10+$initial+2',
      manualDiscountFormula: '$initial+2',
      initialDiscountFormula: initial,
      initialDiscountSource: source,
      initialDiscountLabel: 'Grosir',
      product: const SalesInvoiceItemProduct(id: 'p', name: 'Kopi Susu'),
      promotions: const [
        SalesInvoicePromotion(
          id: 't1',
          invoiceItemId: 'i1',
          promotionId: 'prm_1',
          promotionName: 'Promo Kopi',
          sequence: 1,
          formula: '10',
          discountAmount: 5000,
        ),
      ],
    );

    POSSale promoted(SalesInvoiceItem item) =>
        _sale(discount: 6000, items: [item]).copyWith.invoice!(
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
        );

    test('names each part of a line discount in words, never the formula', () {
      final paper = _paper(promoted(line()));

      expect(paper, contains('Promo Kopi'));
      expect(paper, contains('-${formatCurrency(5000)}'));
      expect(paper, contains('Diskon Grosir 5%'));
      expect(paper, contains('Diskon (2%)'));
      expect(paper, isNot(contains('10+5+2')));
      expect(paper, isNot(contains('#')));
    });

    test(
      'says whose starting discount it was, in the language of the cashier',
      () {
        expect(
          _paper(promoted(line(source: POSInitialDiscountSource.customer))),
          contains('Diskon pelanggan 5%'),
        );
        expect(
          _paper(promoted(line(source: POSInitialDiscountSource.product))),
          contains('Diskon barang 5%'),
        );
        expect(
          _paper(
            promoted(line(source: POSInitialDiscountSource.customer)),
            locale: 'en',
          ),
          contains('Customer discount 5%'),
        );
        // More than one step is told as words, not as a percent.
        expect(
          _paper(promoted(line(initial: '5+#1000'))),
          contains('Diskon Grosir 5% + Rp 1.000'),
        );
      },
    );

    test('names the transaction promotion above the cashier bill discount', () {
      final paper = _paper(promoted(line()));
      final promo = paper.indexOf('Belanja Hemat');

      expect(promo, greaterThan(-1));
      expect(paper.indexOf('-${formatCurrency(1000)}'), greaterThan(promo));
    });

    // Same as the web print controls: a source this build does not know is told by the label
    // the server stored, like a price adjustment.
    test('a starting discount from an unknown source is told by its label', () {
      final l10n = lookupL10n(const Locale('id'));
      expect(
        initialDiscountLabel(l10n, null, 'Grosir', '5%'),
        'Diskon Grosir 5%',
      );
      expect(
        _paper(promoted(line().copyWith(initialDiscountSource: null))),
        contains('Diskon Grosir 5%'),
      );
      expect(
        initialDiscountLabel(
          lookupL10n(const Locale('en')),
          null,
          'Grosir',
          '5%',
        ),
        'Grosir discount 5%',
      );
    });
  });

  group('an old line with a tiered discount', () {
    // A line stored before promotions: one discount, the tiered formula in
    // `discount_formula` and nothing else.
    const tiered = SalesInvoiceItem(
      id: 'i1',
      quantity: 3,
      price: 10000,
      discountAmount: 1100,
      discountFormula: '2+#1500',
      lineSubtotal: 28900,
      lineTotal: 28900,
      product: SalesInvoiceItemProduct(id: 'p', name: 'Nasi Goreng'),
    );

    test(
      'tells the tiered discount in words, in the language of the cashier',
      () {
        expect(
          _paper(_sale(items: const [tiered])),
          contains('Diskon (2% + Rp 1.500)'),
        );
        expect(
          _paper(_sale(items: const [tiered]), locale: 'en'),
          contains('Discount (2% + Rp 1.500)'),
        );
        expect(_paper(_sale(items: const [tiered])), isNot(contains('#')));
      },
    );
  });

  // The tax already inside a tax-inclusive price is reported as included, never as a "Pajak"
  // row on top of prices that already hold it (same as the web receipt).
  group('tax inside the price', () {
    const inclusive = SalesInvoiceItem(
      id: 'i1',
      quantity: 2,
      price: 25000,
      isTaxInclusive: true,
      lineSubtotal: 45045,
      lineTax: 4955,
      lineTotal: 50000,
      product: SalesInvoiceItemProduct(id: 'p', name: 'Kopi Susu'),
    );
    const exclusive = SalesInvoiceItem(
      id: 'i2',
      quantity: 1,
      price: 10000,
      lineSubtotal: 10000,
      lineTax: 1100,
      lineTotal: 11100,
      product: SalesInvoiceItemProduct(id: 'p2', name: 'Roti'),
    );

    test(
      'a tax-inclusive sale says the tax is included, with no Pajak row',
      () {
        final sale = _sale(tax: 4955, items: const [inclusive]);
        final paper = _paper(sale);

        expect(paper, contains('Termasuk PPN'));
        expect(paper, contains(formatCurrency(4955)));
        expect(paper, isNot(contains('Pajak')));
        expect(_paper(sale, locale: 'en'), contains('Tax included'));
      },
    );

    test('a mixed sale adds only the exclusive tax, and reports the rest as included', () {
      final paper = _paper(
        _sale(tax: 6055, items: const [inclusive, exclusive]),
      );
      final added = paper.indexOf('Pajak');
      final included = paper.indexOf('Termasuk PPN');

      expect(added, greaterThan(-1));
      expect(included, greaterThan(added));
      expect(paper.substring(added, included), contains(formatCurrency(1100)));
      expect(paper, contains(formatCurrency(4955)));
    });

    test('a tax-exclusive sale keeps its Pajak row and no included note', () {
      final paper = _paper(_sale(tax: 1100, items: const [exclusive]));

      expect(paper, contains('Pajak'));
      expect(paper, isNot(contains('Termasuk PPN')));
    });

    test('receiptData carries the tax side of every line', () {
      expect(
        receiptData(_sale(tax: 6055, items: const [inclusive, exclusive]))
            .taxItems,
        [
          (isTaxInclusive: true, lineTax: 4955),
          (isTaxInclusive: false, lineTax: 1100),
        ],
      );
    });
  });
}
