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
import 'package:pn_pos/src/pos_escpos_format.dart' show BillSale;
import 'package:pn_types/src/pos.dart';
import 'package:pn_types/src/pos_promotion.dart';
import 'package:pn_types/src/pos_serial.dart';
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
  Map<String, String> methodNames = const {},
}) => String.fromCharCodes(
  receiptBytes(
    sale,
    l10n: lookupL10n(Locale(locale)),
    outletName: outletName,
    footerText: footerText,
    methodNames: methodNames,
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

  // The label chain of `posMethodLabel`: the server's name, the till's own words for a
  // built-in code, the stored list, the code.
  group('the name of a payment method', () {
    test('a method the company added is named as the server named it', () {
      final paper = _paper(
        _sale(
          payments: const [
            POSSalePayment(
              id: 'p1',
              method: '01JPM',
              methodName: 'Dompet Toko',
              amount: 50000,
            ),
          ],
        ),
      );

      expect(paper, contains('Metode Pembayaran: Dompet Toko'));
      expect(paper, isNot(contains('01JPM')));
    });

    test('each row of a split names its own method', () {
      final paper = _paper(
        _sale(
          payments: const [
            POSSalePayment(
              id: 'p1',
              method: 'CASH',
              methodName: 'Tunai',
              amount: 30000,
            ),
            POSSalePayment(
              id: 'p2',
              method: '01JPM',
              methodName: 'Dompet Toko',
              amount: 20000,
            ),
          ],
        ),
      );

      expect(paper, contains('Bayar (Tunai)'));
      expect(paper, contains('Bayar (Dompet Toko)'));
    });

    test('the server name wins over the till words for a built-in code', () {
      final paper = _paper(
        _sale(
          payments: const [
            POSSalePayment(
              id: 'p1',
              method: 'QRIS',
              methodName: 'QRIS Toko',
              amount: 50000,
            ),
          ],
        ),
      );

      expect(paper, contains('Metode Pembayaran: QRIS Toko'));
    });

    // An older server sends no name: the stored list names a method the company added.
    test('without a name, the stored list names an added method', () {
      final sale = _sale(
        payments: const [
          POSSalePayment(id: 'p1', method: '01JPM', amount: 50000),
        ],
      );

      expect(
        _paper(sale, methodNames: const {'01JPM': 'Dompet Toko'}),
        contains('Metode Pembayaran: Dompet Toko'),
      );
      expect(_paper(sale), contains('Metode Pembayaran: 01JPM'));
    });

    test('a retired GIRO is named in the cashier language', () {
      final sale = _sale(
        payments: const [
          POSSalePayment(id: 'p1', method: 'GIRO', amount: 50000),
        ],
      );

      expect(_paper(sale), contains('Metode Pembayaran: Giro'));
      expect(_paper(sale, locale: 'en'), contains('Giro'));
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

  group('serial and production numbers', () {
    List<SalesInvoiceItem> numbered() => const [
      SalesInvoiceItem(
        id: 'i1',
        quantity: 2,
        price: 2000000,
        lineSubtotal: 4000000,
        lineTotal: 4000000,
        product: SalesInvoiceItemProduct(id: 'p1', name: 'HP Samsung A15'),
        serialNumbers: [
          POSSerialAssignment(
            serialNumberId: 's1',
            number: '356789012345678',
            kind: SerialTracking.unique,
            quantity: 1,
          ),
          POSSerialAssignment(
            serialNumberId: 's2',
            number: '356789012345679',
            kind: SerialTracking.unique,
            quantity: 1,
          ),
        ],
      ),
      SalesInvoiceItem(
        id: 'i2',
        quantity: 3,
        price: 15000,
        lineSubtotal: 45000,
        lineTotal: 45000,
        product: SalesInvoiceItemProduct(id: 'p2', name: 'Susu UHT'),
        serialNumbers: [
          POSSerialAssignment(
            serialNumberId: 's3',
            number: 'LOT-2412',
            kind: SerialTracking.batch,
            quantity: 3,
            expiryDate: '2027-01-31',
          ),
        ],
      ),
    ];

    test('prints the IMEIs and the lot under the goods, in Indonesian', () {
      final paper = _paper(_sale(items: numbered()));

      expect(paper, contains('  SN: 356789012345678\n'));
      expect(paper, contains('  SN: 356789012345679\n'));
      // 32 columns: the date token does not fit after the lot and goes on to the next row.
      expect(
        paper,
        contains('  No. Produksi: LOT-2412 x3\n  (ED 31-01-2027)\n'),
      );
    });

    test('uses the English words for an English cashier', () {
      final paper = _paper(_sale(items: numbered()), locale: 'en');

      expect(paper, contains('  SN: 356789012345678\n'));
      expect(paper, contains('  Prod. No.: LOT-2412 x3\n  (EXP 31-01-2027)\n'));
    });

    test('the numbers sit between the name and the quantity line', () {
      final paper = _paper(_sale(items: numbered()));

      expect(
        paper,
        matches(RegExp(r'HP Samsung A15\n(  SN: \d+\n){2}2 x', dotAll: false)),
      );
    });

    test('a sale without numbers prints exactly what it printed before', () {
      final paper = _paper(_sale());

      expect(paper, isNot(contains('SN:')));
      expect(paper, isNot(contains('No. Produksi')));
    });

    test('names the component a bundle number belongs to', () {
      final paper = _paper(
        _sale(
          items: const [
            SalesInvoiceItem(
              id: 'i1',
              quantity: 1,
              price: 2100000,
              lineSubtotal: 2100000,
              lineTotal: 2100000,
              product: SalesInvoiceItemProduct(id: 'b1', name: 'Paket HP'),
              serialNumbers: [
                POSSerialAssignment(
                  serialNumberId: 's1',
                  number: 'IMEI-1',
                  kind: SerialTracking.unique,
                  quantity: 1,
                  productId: 'p1',
                  productName: 'HP A15',
                ),
              ],
            ),
          ],
        ),
      );

      expect(paper, contains('  Komponen: HP A15\n    SN: IMEI-1\n'));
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

  // A recorded sale, printed or printed again: each line is quantity x printed price with its
  // discounts under it, and the subtotal is what they come to, in the printed prices.
  group('line amounts and the subtotal', () {
    const promoted = SalesInvoiceItem(
      id: 'i1',
      quantity: 2,
      price: 25000,
      lineSubtotal: 25000,
      lineTax: 2750,
      lineTotal: 27750,
      product: SalesInvoiceItemProduct(id: 'p', name: 'Kopi Susu'),
      promotions: [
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
    const inclusive = SalesInvoiceItem(
      id: 'i2',
      quantity: 2,
      price: 11100,
      isTaxInclusive: true,
      lineSubtotal: 20000,
      lineTax: 2200,
      lineTotal: 22200,
      product: SalesInvoiceItemProduct(id: 'p2', name: 'Teh'),
    );
    const cashier = SalesInvoiceItem(
      id: 'i3',
      quantity: 2,
      price: 25000,
      discountPercent: 10,
      discountFormula: '10',
      lineSubtotal: 45000,
      lineTotal: 45000,
      product: SalesInvoiceItemProduct(id: 'p', name: 'Kopi Susu'),
    );

    String row(String left, String right) =>
        left + ' ' * (32 - left.length - right.length) + right;

    /// The rows from the first item to the Total, as they land on paper.
    List<String> slip(POSSale sale, String firstItem) {
      final rows = _paper(sale)
          .split('\n')
          .map((r) => r.replaceAll(RegExp(r'\x1b@|\x1b[aE][\x00-\x02]'), ''))
          .toList();
      final start = rows.indexOf(firstItem);
      final end = rows.indexWhere((r) => r.startsWith('Total'), start);
      return rows.sublist(start, end + 1);
    }

    // No bill discount on these sales: Total is the subtotal plus every tax.
    POSSale sale(List<SalesInvoiceItem> items, num subtotal, num tax) => _sale(
      tax: tax,
      items: items,
    ).copyWith(subtotal: subtotal, grandTotal: subtotal + tax);

    test('(a) promotion, 11% added', () {
      expect(slip(sale(const [promoted], 25000, 2750), 'Kopi Susu'), [
        'Kopi Susu',
        row('2 x Rp 25.000', 'Rp 50.000'),
        row('Promo Kopi', '-Rp 25.000'),
        '-' * 32,
        row('Subtotal', 'Rp 25.000'),
        row('Pajak', 'Rp 2.750'),
        row('Total', 'Rp 27.750'),
      ]);
    });

    test('(b) 11% inside the price', () {
      expect(slip(sale(const [inclusive], 20000, 2200), 'Teh'), [
        'Teh',
        row('2 x Rp 11.100', 'Rp 22.200'),
        '-' * 32,
        row('Subtotal', 'Rp 22.200'),
        row('Termasuk PPN', 'Rp 2.200'),
        row('Total', 'Rp 22.200'),
      ]);
    });

    test('(c) both on one sale', () {
      expect(
        slip(sale(const [promoted, inclusive], 45000, 4950), 'Kopi Susu'),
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
      );
    });

    test('(d) untaxed, the cashier\'s 10% on the line', () {
      expect(slip(sale(const [cashier], 45000, 0), 'Kopi Susu'), [
        'Kopi Susu',
        row('2 x Rp 25.000', 'Rp 50.000'),
        row('Diskon (10%)', '-Rp 5.000'),
        '-' * 32,
        row('Subtotal', 'Rp 45.000'),
        row('Total', 'Rp 45.000'),
      ]);
    });

    // The unpaid bill prints the same rows as the receipt, (a) to (d).
    test('the bill prints the same line amounts and subtotal', () {
      final cases = [
        sale(const [promoted], 25000, 2750),
        sale(const [inclusive], 20000, 2200),
        sale(const [promoted, inclusive], 45000, 4950),
        sale(const [cashier], 45000, 0),
      ];
      for (final recorded in cases) {
        final data = receiptData(recorded);
        final BillSale bill = (
          printedAt: '2026-12-10T10:00:00Z',
          outletName: null,
          cashierName: null,
          customerName: null,
          tableNumber: null,
          queueNumber: null,
          subtotal: data.subtotal,
          discountAmount: data.discountAmount,
          discountPercent: data.discountPercent,
          taxAmount: data.taxAmount,
          grandTotal: data.grandTotal,
          invoiceItems: data.invoiceItems,
          taxItems: data.taxItems,
          promotionDiscountAmount: data.promotionDiscountAmount,
          promotions: data.promotions,
        );
        final first = data.invoiceItems!.first.productName!;
        final rows =
            String.fromCharCodes(
                  billBytesFor(bill, l10n: lookupL10n(const Locale('id'))),
                )
                .split('\n')
                .map(
                  (r) => r.replaceAll(RegExp(r'\x1b@|\x1b[aE][\x00-\x02]'), ''),
                )
                .toList();
        final start = rows.indexOf(first);
        final end = rows.indexWhere((r) => r.startsWith('Total'), start);
        expect(rows.sublist(start, end + 1), slip(recorded, first));
      }
    });
  });
}
