/*
 * Copyright (c) Portalnesia - All Rights Reserved
 * Unauthorized copying of this file, via any medium is strictly prohibited
 * Proprietary and confidential
 * Written by Putu Aditya <aditya@portalnesia.com>
 */

import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:pn_pos/src/datetime.dart';
import 'package:pn_pos/src/format.dart';
import 'package:pn_pos/src/js_compat.dart';
import 'package:pn_pos/src/permission_viewer.dart';
import 'package:pn_pos/src/pos_escpos_format.dart'
    show ReceiptEscPosLabels, receiptDiscountRowLabel;
import 'package:pn_pos/src/pos_print_category.dart';
import 'package:pn_pos/src/pos_receipt.dart';
import 'package:pn_pos/src/pos_reprint.dart';
import 'package:pn_pos/src/pos_serial_warning.dart';
import 'package:pn_pos/src/pos_tender.dart';
import 'package:pn_pos/src/tax_presentation.dart';
import 'package:pn_types/src/api/endpoints/pos.dart';
import 'package:pn_types/src/pos.dart';
import 'package:pn_ui/src/theme/app_theme.dart';
import 'package:pn_ui/src/widgets/ledger_row.dart';
import 'package:pn_ui/src/widgets/state_view.dart';
import 'package:pos/app/app_scope.dart';
import 'package:pos/l10n/app_localizations.dart';
import 'package:pos/screens/till/activity_picker_sheet.dart';
import 'package:pos/printer/print_receipt.dart';
import 'package:pos/printer/receipt.dart';
import 'package:pos/till/menu_options.dart' show menuChoiceText;
import 'package:pos/screens/common/category_ticket_buttons.dart';
import 'package:pos/screens/common/print_flow.dart';
import 'package:pos/screens/common/serial_warnings.dart';
import 'package:pos/screens/common/tender_label.dart';
import 'package:pos/screens/till/pos_sheet.dart';
import 'package:pos/state/granted_permissions.dart';
import 'package:pos/state/loadable.dart';

/// S11: one recorded sale, as a sheet over the list it was tapped in.
///
/// A sheet and not a page (`pos-sale-detail-page.tsx` is one): the shift's list keeps its place
/// and its scroll position, and closing the sheet is the whole way back.
///
/// Read-only except for printing (Q10): the official receipt can be sent again from here, the
/// same formatter and the same button as the screen that first said the sale went through
/// (`print_receipt.dart`, `done_screen.dart`). This is what replaces a queued sale's temporary
/// slip once it has a real number (`plan/offline-queue/README.md` D-Q3). Voiding is the web
/// app's, and is not built here.
Future<void> showSaleDetailSheet(
  BuildContext context, {
  required String saleId,
}) => showPosSheet<void>(
  context,
  heightFactor: 0.9,
  builder: (context) => SaleDetailSheet(saleId: saleId),
);

class SaleDetailSheet extends StatefulWidget {
  const SaleDetailSheet({super.key, required this.saleId});

  final String saleId;

  @override
  State<SaleDetailSheet> createState() => _SaleDetailSheetState();
}

class _SaleDetailSheetState extends State<SaleDetailSheet> {
  Loadable<POSSale>? _sale;
  GrantedPermissions? _access;

  /// The numbers the server dropped when this sale was sent from the queue, kept on this device.
  SerialWarningEntry? _warning;

  Future<void> _loadWarning() async {
    final scope = SerialWarningsScope.maybeOf(context);
    if (scope == null) return;
    final entries = await scope.store.readAll(scope.companyId);
    final found = serialWarningsBySale(entries)[widget.saleId];
    if (mounted) setState(() => _warning = found);
  }

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    if (_sale != null) return;
    final services = AppScope.of(context);
    final client = services.client;
    // Not awaited: the sheet reports its own state, and a bug it rethrows stays loud.
    _sale = Loadable(() => PosApi.salesGet(client, (id: widget.saleId)))
      ..load();
    // Asked alongside the sale: whether its receipt may be printed again.
    _access = GrantedPermissions(
      client: client,
      membership: resolvePermissionViewer(services.session.current)
          .activeUserCompany,
    )..load();
    _loadWarning();
  }

  @override
  void dispose() {
    _sale?.dispose();
    _access?.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final l10n = L10n.of(context);
    final sale = _sale!;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        PosSheetHeader(title: l10n.saleDetailTitle),
        Expanded(
          child: ListenableBuilder(
            listenable: sale,
            builder: (context, _) => switch (sale.state) {
              Loading() => StateView.loading(label: l10n.commonLoading),
              Failed(:final error) => StateView(
                title: failedReadText(error, l10n.saleDetailLoadFailed),
                actionLabel: l10n.commonRetry,
                onAction: sale.load,
              ),
              Ready(:final data) => ListenableBuilder(
                listenable: _access!,
                builder: (context, _) => _SaleBody(
                  sale: data,
                  warning: _warning,
                  canPrintReceipt: canReprintReceipt(_access!.permissions),
                ),
              ),
            },
          ),
        ),
      ],
    );
  }
}

class _SaleBody extends StatelessWidget {
  const _SaleBody({
    required this.sale,
    required this.canPrintReceipt,
    this.warning,
  });

  final POSSale sale;

  /// Numbers the server dropped from this sale, when it came through the queue.
  final SerialWarningEntry? warning;

  /// The sale was printed when it went through, so printing it from here is a reprint
  /// (`pos.sale.reprint`). Without it the kitchen/bar tickets stay: they go to the kitchen, never
  /// the customer.
  final bool canPrintReceipt;

  Future<void> _print(BuildContext context) {
    final services = AppScope.of(context);
    final l10n = L10n.of(context);
    return runPrint(
      context,
      successMessage: l10n.receiptSent,
      loadFailedMessage: l10n.receiptLoadFailed,
      analyticsEvent: 'tenant_receipt_printed',
      print: () => printReceipt(
        sale,
        client: services.client,
        printer: services.printer,
        printQueue: services.printQueue,
        store: services.store,
        l10n: l10n,
        platform: defaultTargetPlatform,
        methodNames: services.tenderMethods.names,
        receiptLogo: services.receiptLogo,
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final l10n = L10n.of(context);
    final pn = context.pn;
    final theme = Theme.of(context).textTheme;
    final cashier = sale.cashier?.name;
    final table = sale.tableNumber;
    final queue = sale.queueNumber;
    final notes = sale.notes;
    final items = invoiceItemsOf(sale.invoice?.items ?? const []);
    final lines = posReceiptLines(
      invoiceItems: items,
      fallbackName: l10n.saleDetailUnknownProduct,
    );
    // The words the printed receipt uses, so the sheet and the paper name a discount the same.
    final labels = receiptLabels(l10n);
    final bill = posReceiptBill(
      discountAmount: sale.discountAmount,
      promotionDiscountAmount: sale.invoice?.promotionDiscountAmount,
      promotions: sale.invoice?.promotions,
    );
    final tax = taxInclusivePresentation(
      sale.invoice?.items.map(taxPresentationItemOf),
      sale.taxAmount,
    );

    return ListView(
      padding: const EdgeInsets.fromLTRB(16, 16, 16, 24),
      children: [
        Text(sale.number, style: theme.titleLarge),
        const SizedBox(height: 4),
        Text(
          formatDateTime(firstNonEmpty([sale.createdAt, sale.transactionDate])),
          style: theme.bodyMedium!.copyWith(color: pn.inkMuted),
        ),
        // In words, not only in colour: a voided sale that looks like a valid one is the mistake
        // this line is here to prevent.
        if (sale.status == POSSaleStatus.voided) ...[
          const SizedBox(height: 8),
          Text(
            l10n.saleDetailVoided,
            style: theme.titleSmall!.copyWith(color: pn.errorText),
          ),
        ],
        if (warning case final warning?) ...[
          const SizedBox(height: 12),
          _WarningCard(entry: warning),
        ],
        const SizedBox(height: 8),
        if (cashier != null && cashier.isNotEmpty)
          LedgerRow.text(label: l10n.saleDetailCashier, value: cashier),
        if (table != null && table.isNotEmpty)
          LedgerRow.text(label: l10n.posTableNumber, value: table),
        if (queue != null && queue.isNotEmpty)
          LedgerRow(label: l10n.posQueueNumber, value: queue),
        if (sale.activityItem case final visit?)
          LedgerRow.text(
            label: l10n.visit,
            value: [
              visit.typeName,
              formatDateOnly(visit.activityDate),
              visitTimeText(visit.time),
              visit.staffName,
            ].nonNulls.where((part) => part.isNotEmpty).join(' · '),
          ),
        const SizedBox(height: 16),
        if (lines.isEmpty)
          Text(l10n.saleDetailNoItems, style: theme.bodyLarge)
        else
          for (final line in lines)
            if (line.isAddon)
              _addonRow(l10n, labels, line)
            else
              LedgerRow(
                label: line.name,
                detail: _lineDetail(l10n, labels, line),
                value: formatCurrency(line.total),
              ),
        const SizedBox(height: 16),
        LedgerRow(
          label: l10n.tillSubtotal,
          value: formatCurrency(sale.subtotal),
        ),
        // Transaction promotions by name, above what is left of the discount: the cashier's own.
        for (final promo in bill.promotions)
          if (promo.amount > 0)
            LedgerRow(
              label: promo.name,
              value: '-${formatCurrency(promo.amount)}',
            ),
        if (bill.manualDiscount > 0)
          LedgerRow(
            label: sale.discountPercent > 0
                ? l10n.posDiscountPercent(
                    formatDiscountPercent(sale.discountPercent),
                  )
                : l10n.tillDiscount,
            value: '-${formatCurrency(bill.manualDiscount)}',
          ),
        // The receipt's rule: only the tax added to the prices is a tax row; the tax already
        // inside a tax-inclusive price is reported as included, so it never reads as charged twice.
        if (tax.addedTax > 0)
          LedgerRow(
            label: l10n.saleDetailTax,
            value: formatCurrency(tax.addedTax),
          ),
        if (tax.hasIncludedTax)
          LedgerRow(
            label: l10n.receiptTaxIncludedNote,
            value: formatCurrency(tax.includedTax),
          ),
        LedgerRow(
          label: l10n.tillTotal,
          value: formatCurrency(sale.grandTotal),
          emphasized: true,
        ),
        ..._payments(context, l10n),
        if (notes != null && notes.isNotEmpty) ...[
          const SizedBox(height: 16),
          Text(l10n.saleDetailNotes, style: theme.labelLarge),
          const SizedBox(height: 4),
          Text(notes, style: theme.bodyLarge),
        ],
        const SizedBox(height: 24),
        // The receipt and the kitchen/bar tickets share one row, as on the web.
        CategoryTicketButtons(
          leading: !canPrintReceipt
              ? null
              : OutlinedButton(
                  onPressed: () => _print(context),
                  child: Row(
                    mainAxisAlignment: MainAxisAlignment.center,
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      const Icon(Icons.print_outlined),
                      const SizedBox(width: 8),
                      Flexible(
                        child: Text(
                          l10n.receiptPrint,
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                        ),
                      ),
                    ],
                  ),
                ),
          lines: receiptLinesWithCategory(
            invoiceItems: items,
            fallbackName: l10n.saleDetailUnknownProduct,
            uncategorizedLabel: l10n.posUncategorized,
          ),
          outletId: sale.outletId,
          saleNumber: sale.number,
          tableNumber: table,
          queueNumber: queue,
        ),
      ],
    );
  }

  /// What was paid with, and what came back.
  ///
  /// `tendered_amount` and `change_amount` total **every** method, not cash specifically, so
  /// "received" is only shown for a sale paid with one method and that method cash: on a split
  /// sale, or a transfer, it would read as if the customer had handed over cash they did not
  /// (`pos-receipt.tsx`). The change is shown whenever cash was one of the methods, because only
  /// the drawer gives change.
  List<Widget> _payments(BuildContext context, L10n l10n) {
    final payments = sale.payments;
    if (payments == null || payments.isEmpty) return const [];

    final hasCash = hasCashTender(payments.map((p) => p.method));
    final isSingleCash = payments.length == 1 && hasCash;
    final knownNames = AppScope.of(context).tenderMethods.names;
    return [
      const SizedBox(height: 16),
      Text(
        l10n.saleDetailPayments,
        style: Theme.of(context).textTheme.labelLarge,
      ),
      for (final payment in payments)
        LedgerRow(
          label: tenderMethodLabel(
            l10n,
            payment.method,
            name: payment.methodName,
            knownNames: knownNames,
          ),
          detail: payment.reference,
          value: formatCurrency(payment.amount),
        ),
      if (isSingleCash)
        LedgerRow(
          label: l10n.saleDetailTendered,
          value: formatCurrency(sale.tenderedAmount),
        ),
      if (hasCash)
        LedgerRow(
          label: l10n.posChangeDue,
          value: formatCurrency(sale.changeAmount),
        ),
    ];
  }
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

/// The numbers that were dropped when the sale was sent, and why: the same words as the queue
/// screen, kept here so a cashier who finds the sale in the history can still see what is missing.
class _WarningCard extends StatelessWidget {
  const _WarningCard({required this.entry});

  final SerialWarningEntry entry;

  @override
  Widget build(BuildContext context) {
    final l10n = L10n.of(context);
    final pn = context.pn;
    return DecoratedBox(
      key: const Key('sale-warned-card'),
      decoration: BoxDecoration(
        border: Border.all(color: pn.errorText),
        borderRadius: BorderRadius.circular(8),
      ),
      child: Padding(
        padding: const EdgeInsets.all(12),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Semantics(
              header: true,
              child: Text(
                l10n.serialWarnedTitle,
                style: Theme.of(context).textTheme.titleSmall,
              ),
            ),
            const SizedBox(height: 8),
            SerialWarningRows(entry: entry),
          ],
        ),
      ),
    );
  }
}
