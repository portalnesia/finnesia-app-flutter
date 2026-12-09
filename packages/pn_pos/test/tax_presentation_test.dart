/*
 * Copyright (c) Portalnesia - All Rights Reserved
 * Unauthorized copying of this file, via any medium is strictly prohibited
 * Proprietary and confidential
 * Written by Putu Aditya <aditya@portalnesia.com>
 */

import 'package:pn_pos/src/tax_presentation.dart';
import 'package:pn_types/src/pos.dart';
import 'package:test/test.dart';

// Oracle port of `finnesia-monorepo/apps/web/src/lib/invoice-tax-presentation.test.ts`.
// Inputs and expectations are copied unchanged; only the syntax changed
// (describe/it -> group/test, toEqual -> equals). 5 cases, plus local edge cases below.

TaxPresentationItem line({required bool inclusive, required num tax}) =>
    (isTaxInclusive: inclusive, lineTax: tax);

void main() {
  group('taxInclusivePresentation', () {
    test('reads a wholly tax-exclusive document as all added tax', () {
      final p =
          taxInclusivePresentation([line(inclusive: false, tax: 1100)], 1100);
      expect(
          p, equals((addedTax: 1100, includedTax: 0, hasIncludedTax: false)));
    });

    test(
        'reports a wholly tax-inclusive document as nothing added, tax only inside the price',
        () {
      final p =
          taxInclusivePresentation([line(inclusive: true, tax: 1000)], 1000);
      expect(p, equals((addedTax: 0, includedTax: 1000, hasIncludedTax: true)));
    });

    test('splits a mixed card: only the exclusive part is added to the total',
        () {
      final p = taxInclusivePresentation(
        [line(inclusive: true, tax: 1000), line(inclusive: false, tax: 550)],
        1550,
      );
      expect(
          p, equals((addedTax: 550, includedTax: 1000, hasIncludedTax: true)));
    });

    test(
        'keeps the whole tax as added when the invoice relation was never loaded',
        () {
      expect(
        taxInclusivePresentation(null, 1100),
        equals((addedTax: 1100, includedTax: 0, hasIncludedTax: false)),
      );
    });

    test('never reports a negative added tax when the lines outrun the header',
        () {
      final p =
          taxInclusivePresentation([line(inclusive: true, tax: 2000)], 1000);
      expect(p.addedTax, equals(0));
    });

    // Local edge cases.

    test('an empty line list reads like a sale whose invoice was not loaded',
        () {
      expect(
        taxInclusivePresentation(const [], 1100),
        equals((addedTax: 1100, includedTax: 0, hasIncludedTax: false)),
      );
    });

    test('a missing header total and a negative one both read as no added tax',
        () {
      expect(
        taxInclusivePresentation(null, null),
        equals((addedTax: 0, includedTax: 0, hasIncludedTax: false)),
      );
      expect(taxInclusivePresentation(null, -5).addedTax, equals(0));
    });

    test('an inclusive line with no tax is not an included tax', () {
      // A tax-inclusive price on an untaxed product: nothing is inside the price, so the
      // receipt must not print an "included" row of Rp 0.
      final p = taxInclusivePresentation([line(inclusive: true, tax: 0)], 0);
      expect(p, equals((addedTax: 0, includedTax: 0, hasIncludedTax: false)));
    });
  });

  group('taxPresentationItemOf', () {
    test('reads the inclusive flag and the line tax of a recorded line', () {
      const item = SalesInvoiceItem(
        id: 'itm_1',
        quantity: 1,
        price: 10000,
        isTaxInclusive: true,
        lineSubtotal: 9009,
        lineTax: 991,
        lineTotal: 10000,
      );
      expect(
        taxPresentationItemOf(item),
        equals((isTaxInclusive: true, lineTax: 991)),
      );
    });

    test('a line without the fields reads as exclusive and untaxed', () {
      final item = SalesInvoiceItem.fromJson(const {
        'id': 'itm_1',
        'quantity': 1,
        'price': 10000,
        'line_subtotal': 10000,
        'line_total': 10000,
      });
      expect(
        taxPresentationItemOf(item),
        equals((isTaxInclusive: false, lineTax: 0)),
      );
    });
  });

  // The receipt prints each line as quantity x printed price, its discounts under it, then this
  // subtotal: the sale's own (net, before tax) plus the tax already inside tax-inclusive prices.
  group('printedSubtotal', () {
    num printed(num subtotal, List<TaxPresentationItem> items, num tax) =>
        printedSubtotal(subtotal, taxInclusivePresentation(items, tax));

    test('(a) tax-exclusive only: the sale subtotal as it is', () {
      expect(printed(25000, [line(inclusive: false, tax: 2750)], 2750), 25000);
    });

    test('(b) tax-inclusive: the subtotal with the tax inside the prices', () {
      expect(printed(20000, [line(inclusive: true, tax: 2200)], 2200), 22200);
    });

    test('(c) mixed: only the inclusive tax is added back', () {
      expect(
        printed(
          45000,
          [line(inclusive: false, tax: 2750), line(inclusive: true, tax: 2200)],
          4950,
        ),
        47200,
      );
    });

    test('(d) untaxed: the sale subtotal as it is', () {
      expect(printed(45000, [line(inclusive: false, tax: 0)], 0), 45000);
    });
  });
}
