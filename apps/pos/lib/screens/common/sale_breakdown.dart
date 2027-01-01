/*
 * Copyright (c) Portalnesia - All Rights Reserved
 * Unauthorized copying of this file, via any medium is strictly prohibited
 * Proprietary and confidential
 * Written by Putu Aditya <aditya@portalnesia.com>
 */

/// What one sale holds, as the rows of a sheet: the recorded sale (`sale_detail_sheet.dart`) and
/// the one still waiting to be sent (`pending_sale_detail_sheet.dart`) read the same.
library;

import 'package:flutter/material.dart';
import 'package:pn_pos/src/format.dart';
import 'package:pn_pos/src/pos_escpos_format.dart'
    show ReceiptEscPosLabels, receiptDiscountRowLabel;
import 'package:pn_pos/src/pos_receipt.dart';
import 'package:pn_pos/src/pos_tender.dart';
import 'package:pn_pos/src/tax_presentation.dart';
import 'package:pn_ui/src/widgets/ledger_row.dart';
import 'package:pos/app/app_scope.dart';
import 'package:pos/l10n/app_localizations.dart';
import 'package:pos/printer/receipt.dart';
import 'package:pos/screens/common/tender_label.dart';
import 'package:pos/till/menu_options.dart' show menuChoiceText;

/// One payment of a sale. [name] is the method's name as the server resolved it, when it did.
typedef SalePayment = ({
  String method,
  String? name,
  String? reference,
  num amount,
});

/// Who rang the sale up, for whom and where the guest sits; a value that is not known has no row.
List<Widget> saleWhoRows(
  L10n l10n, {
  String? cashier,
  Iterable<String> sales = const [],
  String? customer,
  String? table,
  String? queue,
}) => [
  if (cashier != null && cashier.isNotEmpty)
    LedgerRow.text(label: l10n.saleDetailCashier, value: cashier),
  if (sales.isNotEmpty)
    LedgerRow.text(label: l10n.salesPerson, value: sales.join(', ')),
  if (customer != null && customer.isNotEmpty)
    LedgerRow.text(label: l10n.posCustomer, value: customer),
  if (table != null && table.isNotEmpty)
    LedgerRow.text(label: l10n.posTableNumber, value: table),
  if (queue != null && queue.isNotEmpty)
    LedgerRow(label: l10n.posQueueNumber, value: queue),
];

/// The goods, each add-on set in under its menu.
List<Widget> saleItemRows(L10n l10n, List<ReceiptLine> lines) {
  if (lines.isEmpty) {
    return [
      Builder(
        builder: (context) => Text(
          l10n.saleDetailNoItems,
          style: Theme.of(context).textTheme.bodyLarge,
        ),
      ),
    ];
  }
  // The words the printed receipt uses, so the sheet and the paper name a discount the same.
  final labels = receiptLabels(l10n);
  return [
    for (final line in lines)
      if (line.isAddon)
        _addonRow(l10n, labels, line)
      else
        LedgerRow(
          label: line.name,
          detail: _lineDetail(l10n, labels, line),
          value: formatCurrency(line.total),
        ),
  ];
}

/// From the subtotal down to the total.
List<Widget> saleTotalRows(
  L10n l10n, {
  required num subtotal,
  required ReceiptBill bill,
  required num discountPercent,
  required TaxPresentation tax,
  required num grandTotal,
}) => [
  LedgerRow(label: l10n.tillSubtotal, value: formatCurrency(subtotal)),
  // Transaction promotions by name, above what is left of the discount: the cashier's own.
  for (final promo in bill.promotions)
    if (promo.amount > 0)
      LedgerRow(label: promo.name, value: '-${formatCurrency(promo.amount)}'),
  if (bill.manualDiscount > 0)
    LedgerRow(
      label: discountPercent > 0
          ? l10n.posDiscountPercent(formatDiscountPercent(discountPercent))
          : l10n.tillDiscount,
      value: '-${formatCurrency(bill.manualDiscount)}',
    ),
  // The receipt's rule: only the tax added to the prices is a tax row; the tax already inside a
  // tax-inclusive price is reported as included, so it never reads as charged twice.
  if (tax.addedTax > 0)
    LedgerRow(label: l10n.saleDetailTax, value: formatCurrency(tax.addedTax)),
  if (tax.hasIncludedTax)
    LedgerRow(
      label: l10n.receiptTaxIncludedNote,
      value: formatCurrency(tax.includedTax),
    ),
  LedgerRow(
    label: l10n.tillTotal,
    value: formatCurrency(grandTotal),
    emphasized: true,
  ),
];

/// What was paid with, and what came back; nothing for a sale without payments.
///
/// [tendered] and [change] total **every** method, not cash specifically, so "received" is only
/// shown for a sale paid with one method and that method cash: on a split sale, or a transfer, it
/// would read as if the customer had handed over cash they did not (`pos-receipt.tsx`). The change
/// is shown whenever cash was one of the methods, because only the drawer gives change.
List<Widget> salePaymentRows(
  BuildContext context, {
  required List<SalePayment> payments,
  required num tendered,
  required num change,
}) {
  if (payments.isEmpty) return const [];

  final l10n = L10n.of(context);
  final hasCash = hasCashTender(payments.map((p) => p.method));
  final isSingleCash = payments.length == 1 && hasCash;
  final knownNames = AppScope.of(context).tenderMethods.names;
  return [
    const SizedBox(height: 16),
    Builder(
      builder: (context) => Text(
        l10n.saleDetailPayments,
        style: Theme.of(context).textTheme.labelLarge,
      ),
    ),
    for (final payment in payments)
      LedgerRow(
        label: tenderMethodLabel(
          l10n,
          payment.method,
          name: payment.name,
          knownNames: knownNames,
        ),
        detail: payment.reference,
        value: formatCurrency(payment.amount),
      ),
    if (isSingleCash)
      LedgerRow(
        label: l10n.saleDetailTendered,
        value: formatCurrency(tendered),
      ),
    if (hasCash)
      LedgerRow(label: l10n.posChangeDue, value: formatCurrency(change)),
  ];
}

/// The cashier's note on the sale; nothing when there is none.
List<Widget> saleNoteRows(BuildContext context, String? notes) {
  if (notes == null || notes.isEmpty) return const [];
  final theme = Theme.of(context).textTheme;
  return [
    const SizedBox(height: 16),
    Text(L10n.of(context).saleDetailNotes, style: theme.labelLarge),
    const SizedBox(height: 4),
    Text(notes, style: theme.bodyLarge),
  ];
}

/// An add-on, set in under the menu above it. A free one has no amounts to tell, so its quantity
/// goes before its name, as on the receipt.
Widget _addonRow(L10n l10n, ReceiptEscPosLabels labels, ReceiptLine line) {
  final free = line.price == 0;
  return Padding(
    padding: const EdgeInsets.only(left: 16),
    child: LedgerRow(
      label: free
          ? '+ ${formatCount(line.quantity)}x ${line.name}'
          : '+ ${line.name}',
      detail: free ? null : _lineDetail(l10n, labels, line),
      value: free ? l10n.menuOptionsFree : formatCurrency(line.total),
    ),
  );
}

/// `quantity x price`, and the discount the customer got on the line when there is one: each
/// promotion, the starting discount and the cashier's step on a line that carries them, or the
/// single discount (in words when it was tiered) on an old-style line. Never the formula (T29).
String _lineDetail(L10n l10n, ReceiptEscPosLabels labels, ReceiptLine line) {
  final base =
      '${countWithUnit(line.quantity, line.unit)} x ${formatCurrency(line.price)}';
  final note = line.note;
  final rows = [
    note == null ? base : '$base\n${l10n.posNote}: $note',
    for (final c in line.choices) '- ${menuChoiceText(c.name, c.quantity)}',
    for (final row in line.discountRows ?? const <ReceiptDiscountRow>[])
      if (row.amount > 0)
        '${receiptDiscountRowLabel(row, labels)} -${formatCurrency(row.amount)}',
    if (line.discount > 0) _oldStyleDiscount(l10n, line),
  ];
  return rows.join('\n');
}

String _oldStyleDiscount(L10n l10n, ReceiptLine line) {
  final detail = line.discountDetail;
  final label = detail == null
      ? l10n.tillDiscount
      : l10n.receiptDiscountDetail(detail);
  return '$label -${formatCurrency(line.discount)}';
}
