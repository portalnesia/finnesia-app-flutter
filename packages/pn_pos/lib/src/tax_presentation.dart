/*
 * Copyright (c) Portalnesia - All Rights Reserved
 * Unauthorized copying of this file, via any medium is strictly prohibited
 * Proprietary and confidential
 * Written by Putu Aditya <aditya@portalnesia.com>
 */

/// How a sale's tax is **presented**, given the lines behind it.
///
/// Ported from `apps/web/src/lib/invoice-tax-presentation.ts` in `finnesia-monorepo`.
///
/// The money is already settled by the server: `line_tax` holds the tax per line,
/// `is_tax_inclusive` records whether that tax sat inside the printed price, and the header's
/// `tax_amount` is the sum of every line's tax regardless of kind. Nothing here recalculates a
/// figure; it only splits one known total into the part that adds to the printed prices and
/// the part already printed inside them.
///
/// Why it exists: a tax-inclusive receipt used to print the line prices (tax inside) and then a
/// "Pajak" row on top, so the customer read the same tax as charged twice. The honest receipt
/// prints the price paid and says what is inside it.
library;

import 'dart:math' show max;

import 'package:pn_types/src/pos.dart';

/// The two fields of a sale line the presentation reads.
///
/// A record rather than [SalesInvoiceItem], so the receipt formatter asks only for what it uses
/// (the same reasoning as `ReceiptSale` in `pos_escpos_format.dart`).
typedef TaxPresentationItem = ({bool isTaxInclusive, num lineTax});

/// [addedTax] is the tax of tax-exclusive lines, genuinely added on top of the printed prices;
/// [includedTax] the tax already inside the printed prices of tax-inclusive lines;
/// [hasIncludedTax] whether any line carried such a tax.
typedef TaxPresentation = ({
  num addedTax,
  num includedTax,
  bool hasIncludedTax,
});

/// A recorded line, reduced to what the presentation reads.
TaxPresentationItem taxPresentationItemOf(SalesInvoiceItem item) =>
    (isTaxInclusive: item.isTaxInclusive, lineTax: item.lineTax);

/// Splits a sale's tax into the part the summary adds and the part it only reports.
///
/// [totalTaxAmount] is the header figure the server computed; the inclusive share comes from
/// the lines themselves, so [TaxPresentation.addedTax] is what is left. With no line available
/// (a sale whose invoice was not loaded) nothing can be detected as inclusive, so the whole
/// total reads as added tax, which is how every tax-exclusive sale has always printed.
TaxPresentation taxInclusivePresentation(
  Iterable<TaxPresentationItem>? items,
  num? totalTaxAmount,
) {
  final includedTax = (items ?? const <TaxPresentationItem>[]).fold<num>(
    0,
    (sum, line) => line.isTaxInclusive ? sum + line.lineTax : sum,
  );
  final total = totalTaxAmount ?? 0;
  if (includedTax <= 0) {
    return (
      addedTax: max<num>(0, total),
      includedTax: 0,
      hasIncludedTax: false
    );
  }
  return (
    addedTax: max<num>(0, total - includedTax),
    includedTax: includedTax,
    hasIncludedTax: true,
  );
}

/// The subtotal a printed slip shows: what its lines come to after their own discounts, in the
/// prices it printed.
///
/// [subtotal] is the sale's `subtotal` (net line subtotals, before tax). A tax-inclusive line
/// prints its price with the tax inside, so that tax ([TaxPresentation.includedTax]) is added
/// back; a sale with only tax-exclusive lines prints [subtotal] as it is. The rows under it are
/// unchanged: the added tax as "Pajak", the included tax as a note, and the sale's total.
num printedSubtotal(num subtotal, TaxPresentation tax) =>
    subtotal + tax.includedTax;
