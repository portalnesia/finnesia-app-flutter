/*
 * Copyright (c) Portalnesia - All Rights Reserved
 * Unauthorized copying of this file, via any medium is strictly prohibited
 * Proprietary and confidential
 * Written by Putu Aditya <aditya@portalnesia.com>
 */

import 'package:flutter/material.dart';
import 'package:pn_pos/src/datetime.dart';
import 'package:pn_pos/src/format.dart';
import 'package:pn_pos/src/pos_addon.dart';
import 'package:pn_pos/src/pos_hold.dart';
import 'package:pn_pos/src/pos_print_category.dart';
import 'package:pn_pos/src/pos_receipt.dart' show formatDiscountPercent;
import 'package:pn_ui/src/theme/app_theme.dart';
import 'package:pn_ui/src/theme/tokens.dart';
import 'package:pn_ui/src/widgets/state_view.dart';
import 'package:pos/l10n/app_localizations.dart';
import 'package:pos/screens/common/item_count.dart';
import 'package:pos/screens/common/category_ticket_buttons.dart';
import 'package:pos/screens/till/pos_sheet.dart';
import 'package:pos/till/hold_controller.dart';

/// S9: the baskets parked mid-sale.
///
/// A held basket never reaches the server: it is not a sale until it is paid for. So the list is
/// short and plain: the cashier needs the name, the size and the moment it was parked, and a way
/// to take it back or throw it away.
Future<void> showHeldOrdersSheet(
  BuildContext context, {
  required HoldController hold,
  required Future<void> Function(HeldOrder order) onResume,
  required Future<void> Function(HeldOrder order) onMerge,
  Future<void> Function(HeldOrder order)? onPrintBill,
}) => showPosSheet<void>(
  context,
  heightFactor: 0.9,
  builder: (context) => HeldOrdersSheet(
    hold: hold,
    onResume: onResume,
    onMerge: onMerge,
    onPrintBill: onPrintBill,
  ),
);

class HeldOrdersSheet extends StatelessWidget {
  const HeldOrdersSheet({
    super.key,
    required this.hold,
    required this.onResume,
    required this.onMerge,
    this.onPrintBill,
  });

  final HoldController hold;
  final Future<void> Function(HeldOrder order) onResume;

  /// Prints a basket's bill without taking it back onto the till (KONTRAK-POS-FLUTTER §12.1).
  final Future<void> Function(HeldOrder order)? onPrintBill;

  /// Merges the basket into the one on the till, once the cashier has confirmed (the sheet asks).
  final Future<void> Function(HeldOrder order) onMerge;

  /// Throwing a basket away loses a sale in progress, so it asks first. The safe answer is the quiet
  /// one and the destructive one is the filled one, so it is not the easier one to hit.
  Future<void> _confirmDrop(BuildContext context, HeldOrder order) async {
    final l10n = L10n.of(context);
    final confirmed = await showDialog<bool>(
      context: context,
      builder: (context) => AlertDialog(
        title: Text(l10n.heldDropTitle),
        content: Text(l10n.heldDropDesc(order.label)),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(context).pop(false),
            child: Text(l10n.commonCancel),
          ),
          FilledButton(
            onPressed: () => Navigator.of(context).pop(true),
            child: Text(l10n.heldDrop),
          ),
        ],
      ),
    );
    if (confirmed == true) await hold.drop(order);
  }

  /// Merging deletes the source and drops what it does not share with the till's basket, so it asks
  /// first and names what is lost: the source's bill discount, and a customer that differs. The
  /// quiet answer is Cancel and the filled one is the action, as in [_confirmDrop].
  Future<void> _confirmMerge(BuildContext context, HeldOrder order) async {
    final l10n = L10n.of(context);
    final preview = hold.previewMerge(order);
    final dropped = preview.droppedDiscount;
    final percent = dropped.percent ?? 0;
    final amount = dropped.amount ?? 0;
    final discount = percent > 0
        ? '${formatDiscountPercent(percent)}%'
        : formatCurrency(amount);
    final confirmed = await showDialog<bool>(
      context: context,
      builder: (context) => AlertDialog(
        title: Text(l10n.heldMergeTitle),
        content: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(l10n.heldMergeDesc(order.label)),
            if (percent > 0 || amount > 0) ...[
              const SizedBox(height: 8),
              Text(l10n.heldMergeDropsDiscount(order.label, discount)),
            ],
            if (preview.customerReplaced) ...[
              const SizedBox(height: 8),
              Text(l10n.heldMergeDropsCustomer(order.label)),
            ],
          ],
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(context).pop(false),
            child: Text(l10n.commonCancel),
          ),
          FilledButton(
            key: const Key('held-merge-confirm'),
            onPressed: () => Navigator.of(context).pop(true),
            child: Text(l10n.heldMergeConfirm),
          ),
        ],
      ),
    );
    if (confirmed == true) await onMerge(order);
  }

  @override
  Widget build(BuildContext context) {
    final l10n = L10n.of(context);
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        PosSheetHeader(title: l10n.heldTitle),
        Expanded(
          // The cart too: Merge needs something to merge into, so it follows the cart's lines.
          child: ListenableBuilder(
            listenable: Listenable.merge([hold, hold.cart]),
            builder: (context, _) {
              final orders = hold.waiting;
              if (orders.isEmpty) {
                return StateView(title: l10n.heldEmpty);
              }
              final canMerge = hold.cart.lines.isNotEmpty;
              return ListView.builder(
                padding: const EdgeInsets.fromLTRB(16, 0, 16, 16),
                // One more than the baskets: the hint above them while Merge is off.
                itemCount: orders.length + (canMerge ? 0 : 1),
                itemBuilder: (context, i) {
                  if (!canMerge && i == 0) {
                    return Padding(
                      padding: const EdgeInsets.symmetric(vertical: 12),
                      child: Text(
                        l10n.heldMergeNeedsCart,
                        style: Theme.of(context).textTheme.bodySmall!
                            .copyWith(color: context.pn.inkMuted),
                      ),
                    );
                  }
                  final order = orders[canMerge ? i : i - 1];
                  return _HeldRow(
                    order: order,
                    // What the basket comes to once resumed, and what its bill prints: after its
                    // promotions and its bill discount, not the sum of its lines.
                    total: hold.summarize(order).summary.grandTotal,
                    onResume: () => onResume(order),
                    onDrop: () => _confirmDrop(context, order),
                    onMerge: canMerge
                        ? () => _confirmMerge(context, order)
                        : null,
                    onPrintBill: onPrintBill == null
                        ? null
                        : () => onPrintBill!(order),
                  );
                },
              );
            },
          ),
        ),
      ],
    );
  }
}

class _HeldRow extends StatelessWidget {
  const _HeldRow({
    required this.order,
    required this.total,
    required this.onResume,
    required this.onDrop,
    required this.onMerge,
    required this.onPrintBill,
  });

  final HeldOrder order;
  final num total;
  final VoidCallback onResume;
  final VoidCallback onDrop;
  final VoidCallback? onPrintBill;

  /// Null while the till is empty: the button stays, switched off, so the cashier sees it exists.
  final VoidCallback? onMerge;

  @override
  Widget build(BuildContext context) {
    final l10n = L10n.of(context);
    final theme = Theme.of(context).textTheme;
    final pn = context.pn;
    final pieces = cartItemCount(order.lines);

    return DecoratedBox(
      decoration: BoxDecoration(
        border: Border(bottom: BorderSide(color: pn.border)),
      ),
      child: Padding(
        padding: const EdgeInsets.symmetric(vertical: 12),
        // The name and what it holds above, the two actions under it: side by side they compete
        // for the width, and at 360 dp with large text one of them lost by 11 px (measured).
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(order.label, style: theme.titleMedium),
            Text(
              '${itemCountText(l10n, pieces)} · ${formatCurrency(total)}',
              style: theme.bodyMedium,
            ),
            Text(
              formatDateTime(order.heldAt),
              style: theme.bodyMedium!.copyWith(color: pn.inkMuted),
            ),
            const SizedBox(height: 8),
            Align(
              alignment: Alignment.centerRight,
              child: Wrap(
                spacing: 8,
                children: [
                  SizedBox(
                    height: PnTouch.min,
                    child: TextButton(
                      onPressed: onDrop,
                      child: Text(l10n.heldDrop),
                    ),
                  ),
                  SizedBox(
                    height: PnTouch.min,
                    child: TextButton(
                      key: Key('held-merge-${order.id}'),
                      onPressed: onMerge,
                      child: Text(l10n.heldMerge),
                    ),
                  ),
                  SizedBox(
                    height: PnTouch.min,
                    child: FilledButton(
                      onPressed: onResume,
                      child: Text(l10n.heldResume),
                    ),
                  ),
                ],
              ),
            ),
            // The kitchen should not wait for the basket to be resumed, and neither should the
            // guest who asks for the bill: it leads the row, as the receipt's button does.
            const SizedBox(height: 8),
            CategoryTicketButtons(
              lines: cartLinesWithCategory(order.lines, l10n.posUncategorized),
              leading: onPrintBill == null
                  ? null
                  : OutlinedButton(
                      key: Key('held-bill-${order.id}'),
                      onPressed: onPrintBill,
                      child: Text(
                        l10n.billPrint,
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                      ),
                    ),
            ),
          ],
        ),
      ),
    );
  }
}
