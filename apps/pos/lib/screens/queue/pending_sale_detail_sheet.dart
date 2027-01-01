/*
 * Copyright (c) Portalnesia - All Rights Reserved
 * Unauthorized copying of this file, via any medium is strictly prohibited
 * Proprietary and confidential
 * Written by Putu Aditya <aditya@portalnesia.com>
 */

import 'package:flutter/material.dart';
import 'package:pn_pos/src/datetime.dart';
import 'package:pn_pos/src/js_compat.dart';
import 'package:pn_pos/src/pos_pending_sale.dart';
import 'package:pn_pos/src/pos_receipt.dart';
import 'package:pn_pos/src/tax_presentation.dart';
import 'package:pn_types/src/pos.dart';
import 'package:pn_ui/src/theme/app_theme.dart';
import 'package:pos/l10n/app_localizations.dart';
import 'package:pos/printer/print_receipt.dart' show shortRef;
import 'package:pos/screens/common/sale_breakdown.dart';
import 'package:pos/screens/till/pos_sheet.dart';

/// One sale still waiting to be sent, as a sheet over the queue: everything shown is what the
/// entry kept at payment, so it opens offline.
Future<void> showPendingSaleDetailSheet(
  BuildContext context, {
  required PendingSale entry,
}) => showPosSheet<void>(
  context,
  heightFactor: 0.9,
  builder: (context) => _PendingSaleDetailSheet(entry: entry),
);

/// The goods of [entry]. An entry that kept none reads its payload, which has no names and no
/// line totals: each line is then its quantity at its price.
List<SalesInvoiceItem> _itemsOf(PendingSale entry) {
  if (entry.receipt.items.isNotEmpty) return entry.receipt.items;
  return [
    for (final (index, item) in entry.payload.items.indexed)
      SalesInvoiceItem(
        id: '${index + 1}',
        quantity: item.quantity,
        price: item.price,
        lineSubtotal: item.quantity * item.price,
        lineTotal: item.quantity * item.price,
        note: item.note,
        menuChoices: item.menuChoices,
        parentItemId: item.parentLineNo?.toString(),
      ),
  ];
}

class _PendingSaleDetailSheet extends StatelessWidget {
  const _PendingSaleDetailSheet({required this.entry});

  final PendingSale entry;

  @override
  Widget build(BuildContext context) {
    final l10n = L10n.of(context);
    final pn = context.pn;
    final theme = Theme.of(context).textTheme;
    final receipt = entry.receipt;
    final failed = entry.status == PendingSaleStatus.failed;
    final error = orAbsent(entry.error);

    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        PosSheetHeader(title: l10n.saleDetailTitle),
        Expanded(
          child: ListView(
            padding: const EdgeInsets.fromLTRB(16, 16, 16, 24),
            children: [
              // The queue has no transaction number yet; the short code stands in for it.
              Text(
                '${l10n.posQueuedRef} ${shortRef(entry.clientRef)}',
                style: theme.titleLarge,
              ),
              const SizedBox(height: 4),
              Text(
                formatDateTime(entry.paidAt),
                style: theme.bodyMedium!.copyWith(color: pn.inkMuted),
              ),
              const SizedBox(height: 8),
              Text(
                failed ? l10n.queueStatusFailed : l10n.queueStatusPending,
                style: theme.titleSmall!.copyWith(
                  color: failed ? pn.errorText : pn.inkMuted,
                ),
              ),
              if (error != null)
                Text(
                  error,
                  style: theme.bodyMedium!.copyWith(color: pn.errorText),
                ),
              const SizedBox(height: 8),
              ...saleWhoRows(
                l10n,
                cashier: receipt.cashierName,
                sales: {
                  for (final item in receipt.items) ?orAbsent(item.sales?.name),
                },
                customer: receipt.customerName,
                table: entry.payload.tableNumber,
                queue: entry.payload.queueNumber,
              ),
              const SizedBox(height: 16),
              ...saleItemRows(
                l10n,
                posReceiptLines(
                  invoiceItems: invoiceItemsOf(_itemsOf(entry)),
                  fallbackName: l10n.saleDetailUnknownProduct,
                ),
              ),
              const SizedBox(height: 16),
              ...saleTotalRows(
                l10n,
                subtotal: receipt.subtotal,
                bill: posReceiptBill(
                  discountAmount: receipt.discountAmount,
                  promotionDiscountAmount: receipt.promotionDiscountAmount,
                  promotions: receipt.promotions,
                ),
                discountPercent: receipt.discountPercent,
                tax: taxInclusivePresentation(
                  receipt.items.map(taxPresentationItemOf),
                  receipt.taxAmount,
                ),
                grandTotal: receipt.grandTotal,
              ),
              ...salePaymentRows(
                context,
                payments: [
                  for (final payment in entry.recordedPayments)
                    (
                      method: payment.method,
                      name: null,
                      reference: payment.reference,
                      amount: payment.amount,
                    ),
                ],
                tendered: receipt.tenderedAmount,
                change: receipt.changeAmount,
              ),
              ...saleNoteRows(context, entry.payload.notes),
            ],
          ),
        ),
      ],
    );
  }
}
