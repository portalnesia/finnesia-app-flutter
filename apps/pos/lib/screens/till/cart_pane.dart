/*
 * Copyright (c) Portalnesia - All Rights Reserved
 * Unauthorized copying of this file, via any medium is strictly prohibited
 * Proprietary and confidential
 * Written by Putu Aditya <aditya@portalnesia.com>
 */

import 'package:flutter/material.dart';
import 'package:pn_pos/src/format.dart';
import 'package:pn_pos/src/pos_calculations.dart';
import 'package:pn_pos/src/pos_cart.dart';
import 'package:pn_pos/src/pos_promotion.dart';
import 'package:pn_pos/src/pos_escpos_format.dart' show receiptDiscountRowLabel;
import 'package:pn_pos/src/pos_receipt.dart';
import 'package:pn_pos/src/pos_print_category.dart';
import 'package:pn_types/src/pos_promotion.dart';
import 'package:pn_ui/src/theme/app_theme.dart';
import 'package:pn_ui/src/theme/tokens.dart';
import 'package:pn_ui/src/widgets/money_text.dart';
import 'package:pn_ui/src/widgets/top_notice.dart';
import 'package:pos/l10n/app_localizations.dart';
import 'package:pos/printer/receipt.dart' show receiptLabels;
import 'package:pos/screens/common/category_ticket_buttons.dart';
import 'package:pos/screens/till/discount_input.dart';
import 'package:pos/screens/till/line_discount_dialog.dart';
import 'package:pos/screens/till/line_note_dialog.dart';
import 'package:pos/screens/till/promotion_permissions.dart';
import 'package:pos/screens/till/transaction_detail_sheet.dart';
import 'package:pos/till/cart_controller.dart';
import 'package:pos/till/transaction_detail_controller.dart';

/// What is in the basket, and what it comes to.
///
/// [onPay] is the way to the payment screen. It is null while the basket is empty, and the
/// button is then not drawn at all rather than drawn disabled: a cashier cannot pay for nothing,
/// and a greyed button on an empty cart is a control that never does anything (R-26).
///
/// [onHold] parks the basket in the store that survives a restart, and is absent for the same
/// reason.
class CartPane extends StatelessWidget {
  const CartPane({
    super.key,
    required this.cart,
    required this.detail,
    this.onPay,
    this.onHold,
    this.onSplit,
    this.onMove,
    this.onPrintBill,
    this.permissions = PromotionPermissions.none,
  });

  final CartController cart;

  /// Batalkan / Gunakan on a promotion (`promotion.override`) and changing or cancelling a
  /// starting discount (`sales.initial_discount.override`): without them the actions are not
  /// drawn. Read live, in the pane and in the dialogs it opens.
  final PromotionPermissions permissions;

  /// Who the sale is for. Drawn as one row above the lines, always the same height, so the
  /// cashier can see a customer is attached without the fields pushing the goods off the
  /// screen (`cart-panel.tsx`).
  final TransactionDetailController detail;

  /// Opens the payment screen. Null when the caller has no payment screen to open.
  final VoidCallback? onPay;

  /// Parks the basket. Absent while the basket is empty, like Pay: there is nothing to park.
  final VoidCallback? onHold;

  /// Opens the split-bill sheet. Absent, like Pay, while there is nothing that can be split: a
  /// bill of one piece has no second part (R-26).
  final VoidCallback? onSplit;

  /// Opens the move-items sheet: lines of this cart go to another held basket. Absent, like Pay,
  /// while the cart is empty. Unlike the split it works for one piece: the whole cart can move.
  final VoidCallback? onMove;

  /// Prints the basket as a bill the guest checks before paying (KONTRAK-POS-FLUTTER §12): the
  /// first item of More. Like every action of that row it is absent while the cart is empty.
  final VoidCallback? onPrintBill;

  @override
  Widget build(BuildContext context) {
    final l10n = L10n.of(context);
    final theme = Theme.of(context).textTheme;

    return ListenableBuilder(
      listenable: Listenable.merge([cart, detail, ?permissions.changes]),
      builder: (context, _) {
        final lines = cart.lines;
        return Column(
          children: [
            Padding(
              padding: const EdgeInsets.fromLTRB(16, 8, 8, 0),
              child: Row(
                children: [
                  Expanded(
                    child: Text(
                      l10n.tillItemCount(cart.itemCount.toInt()),
                      style: theme.titleMedium,
                    ),
                  ),
                  if (lines.isNotEmpty)
                    TextButton(
                      onPressed: () => _confirmClear(context),
                      child: Text(l10n.tillClearCart),
                    ),
                ],
              ),
            ),
            TransactionDetailRow(
              detail: detail.detail,
              // The note is folded into the customer's parentheses for the company's nominated
              // walk-in, and stands on its own row for anyone else.
              isDefaultCustomer: _isDefaultCustomer(detail),
              showTableNumber: detail.showTableNumber,
              showQueueNumber: detail.showQueueNumber,
              onOpen: () =>
                  showTransactionDetailSheet(context, controller: detail),
            ),
            Expanded(
              child: lines.isEmpty
                  ? _Empty()
                  : ListView.builder(
                      padding: const EdgeInsets.symmetric(horizontal: 16),
                      itemCount: lines.length,
                      itemBuilder: (context, i) => CartLineTile(
                        key: ValueKey(lines[i].id),
                        line: lines[i],
                        cart: cart,
                        permissions: permissions,
                      ),
                    ),
            ),
            // The totals and the actions, kept compact (the web's cart footer): every row here is
            // a row of basket lines the cashier cannot see on a tablet. One summary row stands for
            // subtotal, discounts, tax and every transaction promotion, however many there are
            // (KONTRAK-POS-FLUTTER §10); the Rincian dialog names them.
            DecoratedBox(
              key: const Key('cart-footer'),
              decoration: BoxDecoration(
                border: Border(top: BorderSide(color: context.pn.border)),
              ),
              child: Padding(
                padding: const EdgeInsets.fromLTRB(16, 8, 16, 12),
                child: Column(
                  children: [
                    _TotalsSummaryRow(cart: cart),
                    if (lines.isNotEmpty)
                      _BillDiscountRow(cart: cart, permissions: permissions),
                    if (lines.isNotEmpty && cart.summary.allLinesExclusive)
                      Padding(
                        padding: const EdgeInsets.only(bottom: 4),
                        child: Text(
                          l10n.tillBillDiscountAllExclusive,
                          style: theme.bodySmall!.copyWith(
                            color: context.pn.inkMuted,
                          ),
                        ),
                      ),
                    const SizedBox(height: 4),
                    Row(
                      crossAxisAlignment: CrossAxisAlignment.baseline,
                      textBaseline: TextBaseline.alphabetic,
                      children: [
                        Expanded(
                          child: Text(l10n.tillTotal, style: theme.titleSmall),
                        ),
                        MoneyText(
                          key: const Key('cart-total'),
                          formatCurrency(cart.payable),
                          style: theme.headlineSmall!.copyWith(
                            fontWeight: FontWeight.w700,
                          ),
                        ),
                      ],
                    ),
                    if (lines.isNotEmpty) ...[
                      const SizedBox(height: 12),
                      _CartActions(
                        printGroups: groupByCategory(
                          cartLinesWithCategory(lines, l10n.posUncategorized),
                        ),
                        onHold: onPay == null ? null : onHold,
                        onSplit: onPay != null && cart.canSplit
                            ? onSplit
                            : null,
                        onMove: onPay == null ? null : onMove,
                        onPrintBill: onPrintBill,
                        onPay: onPay,
                      ),
                    ],
                  ],
                ),
              ),
            ),
          ],
        );
      },
    );
  }

  Future<void> _confirmClear(BuildContext context) async {
    final l10n = L10n.of(context);
    final confirmed = await showDialog<bool>(
      context: context,
      builder: (context) => AlertDialog(
        title: Text(l10n.tillClearTitle),
        content: Text(l10n.tillClearDesc),
        actions: [
          // Destructive, so it is the filled one and Cancel is the quiet one: the safe choice
          // should be the easier one to hit.
          TextButton(
            onPressed: () => Navigator.of(context).pop(false),
            child: Text(l10n.commonCancel),
          ),
          FilledButton(
            onPressed: () => Navigator.of(context).pop(true),
            child: Text(l10n.tillClearCart),
          ),
        ],
      ),
    );
    if (confirmed == true) cart.clear();
  }
}

/// Below this width Hold and More keep only their icon, or Pay would be the narrowest of the three
/// (the web's rule; its 22rem is too narrow here, where the labels are set larger: at 440px the
/// labelled More came out wider than Pay).
const _labelledActionsMinWidth = 520.0;

/// One row, so the lines above keep their height on a tablet: Hold, a menu for the less frequent
/// actions (the bill, split, and one kitchen/bar ticket per category however many there are), and
/// Pay taking the rest. All three are one height (`pos-cart-panel.tsx`).
///
/// A control with nothing to do is not drawn (R-26): Hold without [onHold], Pay without [onPay],
/// the bill item without [onPrintBill], the split item without [onSplit], the move item without
/// [onMove], and More when it would hold nothing.
class _CartActions extends StatelessWidget {
  const _CartActions({
    required this.printGroups,
    this.onHold,
    this.onSplit,
    this.onMove,
    this.onPrintBill,
    this.onPay,
  });

  final List<CategoryGroup> printGroups;
  final VoidCallback? onHold;
  final VoidCallback? onSplit;
  final VoidCallback? onMove;
  final VoidCallback? onPrintBill;
  final VoidCallback? onPay;

  @override
  Widget build(BuildContext context) {
    final l10n = L10n.of(context);
    // The pane's context, not a menu item's: the item is gone once the menu closes, and the print
    // flow reports its outcome after an await.
    final paneContext = context;
    final hasMore =
        onPrintBill != null ||
        onSplit != null ||
        onMove != null ||
        printGroups.isNotEmpty;
    return LayoutBuilder(
      builder: (context, constraints) {
        final labelled = constraints.maxWidth >= _labelledActionsMinWidth;
        return SizedBox(
          height: PnTouch.primary,
          child: Row(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              if (onHold != null) ...[
                Tooltip(
                  message: l10n.tillHold,
                  child: labelled
                      ? OutlinedButton.icon(
                          key: const Key('hold'),
                          onPressed: onHold,
                          style: _compact,
                          icon: const Icon(
                            Icons.pause_circle_outline,
                            size: 18,
                          ),
                          label: Text(l10n.tillHold),
                        )
                      : OutlinedButton(
                          key: const Key('hold'),
                          onPressed: onHold,
                          style: _compact,
                          child: const Icon(
                            Icons.pause_circle_outline,
                            size: 18,
                          ),
                        ),
                ),
                const SizedBox(width: 8),
              ],
              if (hasMore) ...[
                MenuAnchor(
                  alignmentOffset: const Offset(0, 6),
                  menuChildren: [
                    // First, above the split: a guest asking for the bill is the common case, and
                    // the kitchen tickets below are what a cashier found instead (§12).
                    if (onPrintBill != null)
                      MenuItemButton(
                        key: const Key('print-bill'),
                        leadingIcon: const Icon(
                          Icons.receipt_long_outlined,
                          size: 18,
                        ),
                        onPressed: onPrintBill,
                        child: Text(l10n.billPrint),
                      ),
                    if (onSplit != null)
                      MenuItemButton(
                        key: const Key('split-bill'),
                        leadingIcon: const Icon(Icons.call_split, size: 18),
                        onPressed: onSplit,
                        child: Text(l10n.tillSplitBill),
                      ),
                    if (onMove != null)
                      MenuItemButton(
                        key: const Key('move-lines'),
                        leadingIcon: const Icon(
                          Icons.drive_file_move_outline,
                          size: 18,
                        ),
                        onPressed: onMove,
                        child: Text(l10n.tillMoveLines),
                      ),
                    if ((onSplit != null || onMove != null) &&
                        printGroups.isNotEmpty)
                      const Divider(height: 1),
                    for (final group in printGroups)
                      MenuItemButton(
                        leadingIcon: const Icon(Icons.print_outlined, size: 18),
                        onPressed: () => printCategoryGroup(paneContext, group),
                        child: Text(l10n.posPrintCategoryTicket(group.name)),
                      ),
                  ],
                  builder: (context, menu, _) => Tooltip(
                    message: l10n.tillMoreActions,
                    child: OutlinedButton(
                      key: const Key('cart-more'),
                      style: _compact,
                      onPressed: () => menu.isOpen ? menu.close() : menu.open(),
                      child: labelled
                          ? Row(
                              mainAxisSize: MainAxisSize.min,
                              children: [
                                Text(l10n.tillMoreActionsShort),
                                const SizedBox(width: 4),
                                const Icon(Icons.expand_less, size: 18),
                              ],
                            )
                          : const Icon(Icons.more_horiz, size: 18),
                    ),
                  ),
                ),
                const SizedBox(width: 8),
              ],
              // The one action this screen exists for, and the only amber on it.
              if (onPay != null)
                Expanded(
                  child: FilledButton(
                    key: const Key('pay'),
                    onPressed: onPay,
                    child: Text(l10n.posPay),
                  ),
                ),
            ],
          ),
        );
      },
    );
  }
}

final _compact = OutlinedButton.styleFrom(
  padding: const EdgeInsets.symmetric(horizontal: 12),
  minimumSize: const Size(PnTouch.min, PnTouch.min),
);

class _Empty extends StatelessWidget {
  @override
  Widget build(BuildContext context) {
    final l10n = L10n.of(context);
    final theme = Theme.of(context).textTheme;
    return Center(
      child: Padding(
        padding: const EdgeInsets.all(24),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Text(l10n.tillCartEmpty, style: theme.titleMedium),
            const SizedBox(height: 4),
            Text(
              l10n.tillCartEmptyDesc,
              style: theme.bodyMedium,
              textAlign: TextAlign.center,
            ),
          ],
        ),
      ),
    );
  }
}

/// Whether the customer on the sale is the company's nominated walk-in.
///
/// Compared by id against the preference the till was given, not by name: the name is a label a
/// tenant can change, and two customers can share one.
bool _isDefaultCustomer(TransactionDetailController controller) {
  final id = controller.defaultCustomerId;
  return id != null && id.isNotEmpty && controller.detail.customerId == id;
}

/// One row of the basket.
///
/// Two lines, so it fits a phone: the name and what the row comes to, then the unit price and
/// the controls. A note and a discount show under the name, as on the web.
///
/// A change to one row rebuilds the rows that are on screen, not only that one: a widget cannot
/// be made to skip a rebuild by overriding `==` (Flutter forbids it), and the list is lazy, so
/// what is rebuilt is what is visible. The catalogue, which is the expensive part, is not
/// (`plan/ui/findings.md` F32).
class CartLineTile extends StatelessWidget {
  const CartLineTile({
    super.key,
    required this.line,
    required this.cart,
    this.permissions = PromotionPermissions.none,
  });

  final CartLine line;
  final CartController cart;
  final PromotionPermissions permissions;

  @override
  Widget build(BuildContext context) {
    final l10n = L10n.of(context);
    final theme = Theme.of(context).textTheme;
    final pn = context.pn;
    final primary = Theme.of(context).colorScheme.primary;
    final name = line.product.name;
    // The unit price the line is sold at: an adjustment's when one applies.
    final price = linePrice(line);
    final muted = theme.bodySmall!.copyWith(color: pn.inkMuted);
    final rows = lineDiscountRows(line);
    final discount = rows != null ? null : _plainDiscount(line);
    final exclusive = exclusivePromotion(line);
    // Before tax, as the web's `lineTotal`: the tax is its own row below.
    final total = calcLineTotal(toCartMathLine(line));

    return DecoratedBox(
      decoration: BoxDecoration(
        border: Border(bottom: BorderSide(color: pn.border)),
      ),
      child: Padding(
        padding: const EdgeInsets.only(top: 8),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                Expanded(child: Text(name, style: theme.titleSmall)),
                const SizedBox(width: 12),
                MoneyText(formatCurrency(total), style: theme.titleSmall),
              ],
            ),
            if (line.note != null)
              Text(
                '${l10n.posNote}: ${line.note}',
                maxLines: 2,
                overflow: TextOverflow.ellipsis,
                style: muted,
              ),
            if (discount != null)
              Text(
                l10n.tillLineDiscountValue(discount),
                style: theme.bodySmall!.copyWith(color: primary),
              ),
            // Each promotion by name, the starting discount by where it came from, then the
            // cashier's own step: what the receipt will print, never the formula.
            for (final row in rows ?? const <ReceiptDiscountRow>[])
              if (row.amount > 0)
                Row(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Expanded(
                      child: Text(
                        receiptDiscountRowLabel(row, receiptLabels(l10n)),
                        style: theme.bodySmall!.copyWith(color: primary),
                      ),
                    ),
                    const SizedBox(width: 8),
                    MoneyText(
                      '-${formatCurrency(row.amount)}',
                      style: theme.bodySmall!.copyWith(color: primary),
                    ),
                  ],
                ),
            if (exclusive != null)
              Text(l10n.tillPromoExclusiveLocked(exclusive.name), style: muted),
            Row(
              children: [
                Expanded(child: Text(formatCurrency(price), style: muted)),
                IconButton(
                  tooltip: l10n.tillQtyLess(name),
                  icon: const Icon(Icons.remove),
                  onPressed: () => cart.setQty(line.id, line.qty - 1),
                ),
                SizedBox(
                  width: 36,
                  child: Text(
                    '${line.qty}',
                    textAlign: TextAlign.center,
                    style: theme.titleMedium,
                  ),
                ),
                IconButton(
                  tooltip: l10n.tillQtyMore(name),
                  icon: const Icon(Icons.add),
                  onPressed: () => cart.setQty(line.id, line.qty + 1),
                ),
                _NoteButton(line: line, cart: cart),
                _DiscountButton(
                  line: line,
                  cart: cart,
                  permissions: permissions,
                ),
                IconButton(
                  tooltip: l10n.tillRemoveLine(name),
                  icon: const Icon(Icons.delete_outline),
                  onPressed: () => removeWithUndo(context, cart, line),
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }

  // The discount of a line without pricing parts, as it has always been shown.
  static String? _plainDiscount(CartLine line) {
    final formula = line.discountFormula;
    if (formula != null && formula.isNotEmpty) {
      return readableDiscountFormula(formula);
    }
    final percent = line.discountPercent;
    final amount = line.discountAmount;
    if (amount != null && amount > 0) return formatCurrency(amount);
    if (percent != null && percent > 0) {
      return '${formatDiscountPercent(percent)}%';
    }
    return null;
  }
}

/// The discounts of a priced or promoted line, told the way the receipt tells them; null for any
/// other line, which shows its discount as before.
List<ReceiptDiscountRow>? lineDiscountRows(CartLine line) {
  if (!hasPricingParts(line)) return null;
  return posReceiptLines(
    invoiceItems: [invoiceItemOf(cartReceiptItem(line))],
    fallbackName: '',
  ).first.discountRows;
}

/// The promotion that keeps other discounts off [line], if one does.
AppliedLinePromo? exclusivePromotion(CartLine line) {
  if (line.excludesHeaderDiscount != true) return null;
  for (final p in line.promotions ?? const <AppliedLinePromo>[]) {
    if (!p.allowOtherDiscounts) return p;
  }
  return null;
}

/// Opens the line discount dialog. Filled once the line has a discount, like the note button.
/// Locked on a line held by an exclusive promotion, unless the cashier may take it off.
class _DiscountButton extends StatelessWidget {
  const _DiscountButton({
    required this.line,
    required this.cart,
    required this.permissions,
  });

  final CartLine line;
  final CartController cart;
  final PromotionPermissions permissions;

  @override
  Widget build(BuildContext context) {
    final l10n = L10n.of(context);
    final has =
        (line.discountPercent ?? 0) > 0 ||
        (line.discountAmount ?? 0) > 0 ||
        (line.discountFormula ?? '').isNotEmpty;
    final key = Key('line-discount-${line.id}');
    final exclusive = exclusivePromotion(line);
    final tooltip = exclusive != null
        ? l10n.tillPromoExclusiveLocked(exclusive.name)
        : l10n.tillLineDiscountFor(line.product.name);
    const icon = Icon(Icons.percent);
    final locked = exclusive != null && !permissions.canOverridePromotion;
    void open() => showLineDiscountDialog(
      context,
      cart: cart,
      line: line,
      permissions: permissions,
    );
    return has
        ? IconButton.filledTonal(
            key: key,
            tooltip: tooltip,
            isSelected: true,
            icon: icon,
            onPressed: locked ? null : open,
          )
        : IconButton(
            key: key,
            tooltip: tooltip,
            icon: icon,
            onPressed: locked ? null : open,
          );
  }
}

/// Removes [line] and offers to put it back for a few seconds: a slipped thumb costs a tap, not
/// a rescan. Swiping is not the way to remove (a gesture must never be the only way, R-32); this
/// button is.
///
/// The notice goes to the top of the screen (`showTopNotice`), not to the bottom where a
/// `SnackBar` would sit: the bottom of this pane is the Pay button, and a cashier who removes a
/// line and then wants to pay must not have to wait out a message they did not ask for.
void removeWithUndo(BuildContext context, CartController cart, CartLine line) {
  final l10n = L10n.of(context);
  cart.remove(line.id);
  showTopNotice(
    context,
    message: l10n.tillLineRemoved(line.product.name),
    actionLabel: l10n.tillUndo,
    onAction: cart.undoRemove,
  );
}

/// Opens the note dialog of one line. Filled once the line has a note, so the cashier can see
/// which lines carry one without opening each.
class _NoteButton extends StatelessWidget {
  const _NoteButton({required this.line, required this.cart});

  final CartLine line;
  final CartController cart;

  Future<void> _edit(BuildContext context) async {
    final note = await showLineNoteDialog(
      context,
      productName: line.product.name,
      initial: line.note ?? '',
    );
    if (note != null) cart.setLineNote(line.id, note);
  }

  @override
  Widget build(BuildContext context) {
    final l10n = L10n.of(context);
    final hasNote = line.note != null;
    final key = Key('line-note-${line.id}');
    final tooltip = l10n.tillLineNoteFor(line.product.name);
    const icon = Icon(Icons.edit_note_outlined);
    const selectedIcon = Icon(Icons.edit_note);
    return hasNote
        ? IconButton.filledTonal(
            key: key,
            tooltip: tooltip,
            isSelected: true,
            icon: icon,
            selectedIcon: selectedIcon,
            onPressed: () => _edit(context),
          )
        : IconButton(
            key: key,
            tooltip: tooltip,
            icon: icon,
            onPressed: () => _edit(context),
          );
  }
}

/// A line of the totals: a quiet label and its amount, as compact as the web's cart footer.
class _TotalsRow extends StatelessWidget {
  const _TotalsRow({required this.label, required this.value});

  final String label;
  final String value;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context).textTheme;
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 4),
      child: MergeSemantics(
        child: Row(
          children: [
            Expanded(
              child: Text(
                label,
                style: theme.bodyMedium!.copyWith(color: context.pn.inkMuted),
              ),
            ),
            MoneyText(value, style: theme.bodyMedium),
          ],
        ),
      ),
    );
  }
}

/// The one summary row of the totals: the discounts first (on a narrow pane the end is what gets
/// cut, and the subtotal is the figure the cashier needs least), then the subtotal, then the tax
/// when there is any. Tapping it opens Rincian.
class _TotalsSummaryRow extends StatelessWidget {
  const _TotalsSummaryRow({required this.cart});

  final CartController cart;

  @override
  Widget build(BuildContext context) {
    final l10n = L10n.of(context);
    final theme = Theme.of(context).textTheme;
    final pn = context.pn;
    final summary = cart.summary;
    final totals = summary.totals;
    final discount = totals.discount + summary.promotionDiscount;
    // The web's order: the discount, the tax, then the subtotal, the figure needed least.
    final text = [
      if (discount > 0) '${l10n.tillDiscount} -${formatCurrency(discount)}',
      if (totals.tax > 0) '${l10n.posTax} ${formatCurrency(totals.tax)}',
      '${l10n.tillSubtotal} ${formatCurrency(totals.subtotal)}',
    ].join(' · ');
    return Semantics(
      button: true,
      label: l10n.tillTotalsSummaryOpen,
      child: InkWell(
        key: const Key('totals-summary'),
        onTap: () => _showTotalsDetail(context, cart),
        // 24, not the bill row's 32: it stands for a single text line.
        child: SizedBox(
          height: 24,
          child: Row(
            children: [
              Expanded(
                child: Text(
                  text,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: theme.bodyMedium!.copyWith(color: pn.inkMuted),
                ),
              ),
              Icon(Icons.chevron_right, size: 14, color: pn.inkMuted),
            ],
          ),
        ),
      ),
    );
  }
}

/// Rincian: every figure behind the total, read only. Drawn from the cart as it is now, so the
/// minute's clock or a sync that changes a promotion shows in a dialog already open.
void _showTotalsDetail(BuildContext context, CartController cart) {
  final l10n = L10n.of(context);
  showDialog<void>(
    context: context,
    builder: (context) => ListenableBuilder(
      listenable: cart,
      builder: (context, _) => _totalsDetail(context, l10n, cart),
    ),
  );
}

Widget _totalsDetail(BuildContext context, L10n l10n, CartController cart) {
  final summary = cart.summary;
  final totals = summary.totals;
  final bill = summary.bill;
  final theme = Theme.of(context).textTheme;
  return AlertDialog(
    title: Text(l10n.tillTotalsDetail),
    content: SizedBox(
      width: 360,
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          _TotalsRow(
            label: l10n.tillSubtotal,
            value: formatCurrency(totals.subtotal),
          ),
          if (totals.discount > 0)
            _TotalsRow(
              label: l10n.tillDiscount,
              value: '-${formatCurrency(totals.discount)}',
            ),
          if (totals.tax > 0)
            _TotalsRow(label: l10n.posTax, value: formatCurrency(totals.tax)),
          for (final promo in cart.transactionPromotions)
            if (promo.discountAmount > 0)
              _TotalsRow(
                label: promo.name,
                value: '-${formatCurrency(promo.discountAmount)}',
              ),
          if (bill.amount > 0)
            _TotalsRow(
              label: bill.percent > 0
                  ? l10n.tillBillDiscountPercentRow(
                      formatDiscountPercent(bill.percent),
                    )
                  : l10n.tillBillDiscount,
              value: '-${formatCurrency(bill.amount)}',
            ),
          const Divider(),
          Row(
            children: [
              Expanded(child: Text(l10n.tillTotal, style: theme.titleSmall)),
              MoneyText(
                formatCurrency(summary.grandTotal),
                style: theme.titleMedium!.copyWith(fontWeight: FontWeight.w700),
              ),
            ],
          ),
        ],
      ),
    ),
    actions: [
      FilledButton(
        onPressed: () => Navigator.of(context).pop(),
        child: Text(l10n.commonClose),
      ),
    ],
  );
}

/// The bill discount and, beside it, the way into Promo Transaksi: one row the height of a total
/// line, so the promotions take no row of their own (KONTRAK-POS-FLUTTER §10.2).
class _BillDiscountRow extends StatelessWidget {
  const _BillDiscountRow({required this.cart, required this.permissions});

  final CartController cart;
  final PromotionPermissions permissions;

  static const _height = 32.0;

  /// The web's `@[22rem]`: below it (the phone sheet) Promo keeps only its icon.
  static const _promoLabelMinWidth = 352.0;

  @override
  Widget build(BuildContext context) {
    final l10n = L10n.of(context);
    final theme = Theme.of(context).textTheme;
    final pn = context.pn;
    final primary = Theme.of(context).colorScheme.primary;
    final summary = cart.summary;
    final bill = summary.bill;
    // What the cashier saved, not what it comes to: a saved discount nothing is left to take
    // from still reads as set, at Rp 0 (the web's `hasBillDiscount`).
    final set = _hasBillDiscount(cart.billDiscount);
    final disabled = summary.allLinesExclusive;
    final showPromo =
        cart.manualPromotions.isNotEmpty ||
        _automaticTransaction(
          cart,
          permissions.canOverridePromotion,
        ).isNotEmpty;
    return LayoutBuilder(
      builder: (context, constraints) {
        final labelled = constraints.maxWidth >= _promoLabelMinWidth;
        return SizedBox(
          height: _height,
          child: Row(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              Expanded(
                child: Semantics(
                  button: true,
                  label: l10n.tillBillDiscountEdit,
                  child: InkWell(
                    key: const Key('bill-discount'),
                    onTap: disabled
                        ? null
                        : () => _openBillDiscount(context, cart),
                    child: Row(
                      children: [
                        Icon(Icons.percent, size: 16, color: pn.inkMuted),
                        const SizedBox(width: 4),
                        Expanded(
                          child: Text(
                            l10n.tillBillDiscount,
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                            style: theme.bodyMedium!.copyWith(
                              color: pn.inkMuted,
                            ),
                          ),
                        ),
                        // The percent sits with the amount, which never truncates: beside the label
                        // it was the first thing a narrow pane cut off.
                        if (set) ...[
                          if (bill.percent > 0) ...[
                            Text(
                              '${formatDiscountPercent(bill.percent)}%',
                              style: theme.bodyMedium!.copyWith(
                                color: pn.inkMuted,
                              ),
                            ),
                            const SizedBox(width: 4),
                          ],
                          MoneyText(
                            '-${formatCurrency(bill.amount)}',
                            style: theme.bodyMedium,
                          ),
                          const SizedBox(width: 4),
                          Icon(
                            Icons.edit_outlined,
                            size: 14,
                            color: pn.inkMuted,
                          ),
                        ] else ...[
                          Icon(
                            Icons.add,
                            size: 14,
                            color: disabled ? pn.inkMuted : primary,
                          ),
                          const SizedBox(width: 4),
                          Text(
                            l10n.tillBillDiscountAdd,
                            style: theme.bodyMedium!.copyWith(
                              fontWeight: FontWeight.w500,
                              color: disabled ? pn.inkMuted : primary,
                            ),
                          ),
                        ],
                      ],
                    ),
                  ),
                ),
              ),
              if (showPromo) ...[
                Center(
                  child: SizedBox(
                    height: 16,
                    child: VerticalDivider(width: 12, color: pn.border),
                  ),
                ),
                Tooltip(
                  message: l10n.tillPromoTransaction,
                  child: InkWell(
                    key: const Key('promo-transaction-open'),
                    onTap: () => _showPromoTransaction(
                      context,
                      cart,
                      permissions: permissions,
                    ),
                    child: Padding(
                      padding: const EdgeInsets.symmetric(horizontal: 8),
                      child: Row(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          Icon(
                            Icons.sell_outlined,
                            size: 16,
                            color: pn.inkMuted,
                          ),
                          // Icon only on a narrow pane, so the bill discount keeps its label.
                          if (labelled) ...[
                            const SizedBox(width: 4),
                            Text(
                              l10n.tillPromoShort,
                              style: theme.bodyMedium!.copyWith(
                                color: pn.inkMuted,
                              ),
                            ),
                          ],
                        ],
                      ),
                    ),
                  ),
                ),
              ],
            ],
          ),
        );
      },
    );
  }
}

bool _hasBillDiscount(BillDiscount discount) =>
    (discount.percent ?? 0) > 0 || (discount.amount ?? 0) > 0;

/// A promotion the cashier may turn off (Batalkan) or on again (Gunakan), with what it takes off
/// while on.
typedef PromoToggle = ({
  String id,
  String name,
  String formula,
  num? amount,
  String? note,
  bool on,
});

/// The promotions in the order the sync lists them, so a toggled one keeps its place in the list.
List<PromoToggle> _inSyncOrder(
  CartController cart,
  Iterable<PromoToggle> toggles,
) {
  final order = {for (final (i, r) in cart.promotionRules.indexed) r.id: i};
  return toggles.toList()..sort(
    (a, b) =>
        (order[a.id] ?? order.length).compareTo(order[b.id] ?? order.length),
  );
}

/// The promotions of the whole sale a cashier with the permission may turn off and on: the
/// automatic ones on the sale, and the transaction ones cancelled
/// ([CartController.releasedPromotions]; a hand-picked one comes back picked). A hand-picked one
/// on the sale is turned off with its own Batalkan instead. Without the permission there are none,
/// so a cancelled one alone does not bring the Promo button.
List<PromoToggle> _automaticTransaction(
  CartController cart,
  bool canOverridePromotion,
) {
  if (!canOverridePromotion) return const [];
  final manual = cart.promotionHeader.manualPromotionIds.toSet();
  return _inSyncOrder(cart, [
    for (final p in cart.transactionPromotions)
      if (!manual.contains(p.promotionId))
        (
          id: p.promotionId,
          name: p.name,
          formula: p.formula,
          amount: p.discountAmount,
          note: null,
          on: true,
        ),
    for (final r in cart.releasedPromotions.transaction)
      (
        id: r.id,
        name: r.name,
        formula: r.formula,
        amount: null,
        note: r.conditionNote,
        on: false,
      ),
  ]);
}

/// The promotions of [line] a cashier with the permission may turn off and on: the ones on it,
/// and the cancelled ones it would hold again or was cancelled on. Without the permission, only
/// the ones on it, and no way to turn them off.
List<PromoToggle> linePromotionToggles(
  CartController cart,
  CartLine line, {
  required bool canOverridePromotion,
}) => _inSyncOrder(cart, [
  for (final p in line.promotions ?? const <AppliedLinePromo>[])
    (
      id: p.promotionId,
      name: p.name,
      formula: p.formula,
      amount: p.discountAmount,
      note: null,
      on: true,
    ),
  if (canOverridePromotion)
    for (final r
        in cart.releasedPromotions.lines[line.id] ?? const <POSPromotionRule>[])
      (
        id: r.id,
        name: r.name,
        formula: r.formula,
        amount: null,
        note: null,
        on: false,
      ),
]);

/// Batalkan or Gunakan for one promotion, as the hand-picked ones have it: outlined while it is
/// on, filled while it is off. No confirmation: it is undone by the same button. [lineId] is the
/// line it is turned off from, logged with it; none for the whole sale.
Widget promoToggleButton(
  L10n l10n,
  CartController cart,
  PromoToggle promo, {
  required Key key,
  String? lineId,
}) => promo.on
    ? OutlinedButton(
        key: key,
        onPressed: () =>
            cart.removePromotion(promo.id, promo.formula, lineId: lineId),
        child: Text(l10n.tillPromoCancel),
      )
    : FilledButton(
        key: key,
        onPressed: () => cart.restorePromotion(promo.id),
        child: Text(l10n.tillPromoUse),
      );

void _openBillDiscount(BuildContext context, CartController cart) {
  showDialog<void>(
    context: context,
    builder: (context) => _BillDiscountDialog(cart: cart),
  );
}

/// Promo Transaksi: the hand-picked promotions that apply here and now, each with Gunakan or
/// Batalkan and the condition the cashier checks, and, for a cashier with the permission, the
/// automatic ones of the sale with the same pair ([_automaticTransaction]). The permission is read
/// live, like the cart.
void _showPromoTransaction(
  BuildContext context,
  CartController cart, {
  required PromotionPermissions permissions,
}) {
  final l10n = L10n.of(context);
  showDialog<void>(
    context: context,
    builder: (dialogContext) => ListenableBuilder(
      listenable: Listenable.merge([cart, ?permissions.changes]),
      builder: (dialogContext, _) {
        final theme = Theme.of(dialogContext).textTheme;
        final pn = dialogContext.pn;
        final picked = cart.promotionHeader.manualPromotionIds.toSet();
        final automatic = _automaticTransaction(
          cart,
          permissions.canOverridePromotion,
        );
        Widget row({
          required String title,
          String? subtitle,
          required Widget action,
        }) => Padding(
          padding: const EdgeInsets.symmetric(vertical: 8),
          child: Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(title, style: theme.titleSmall),
                    if (subtitle != null && subtitle.isNotEmpty)
                      Text(
                        subtitle,
                        style: theme.bodySmall!.copyWith(color: pn.inkMuted),
                      ),
                  ],
                ),
              ),
              const SizedBox(width: 12),
              action,
            ],
          ),
        );
        return AlertDialog(
          title: Text(l10n.tillPromoTransaction),
          content: SizedBox(
            width: 420,
            child: SingleChildScrollView(
              child: Column(
                mainAxisSize: MainAxisSize.min,
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    l10n.tillPromoTransactionDesc,
                    style: theme.bodyMedium!.copyWith(color: pn.inkMuted),
                  ),
                  for (final promo in cart.manualPromotions)
                    row(
                      title: promo.name,
                      subtitle: promo.conditionNote,
                      action: picked.contains(promo.id)
                          ? OutlinedButton(
                              key: Key('promo-use-${promo.id}'),
                              onPressed: () => cart.setPromotionPicked(
                                promo.id,
                                picked: false,
                              ),
                              child: Text(l10n.tillPromoCancel),
                            )
                          : FilledButton(
                              key: Key('promo-use-${promo.id}'),
                              onPressed: () => cart.setPromotionPicked(
                                promo.id,
                                picked: true,
                              ),
                              child: Text(l10n.tillPromoUse),
                            ),
                    ),
                  for (final promo in automatic)
                    row(
                      title: promo.name,
                      subtitle: switch (promo.amount) {
                        final amount? => l10n.tillPromoApplied(
                          '-${formatCurrency(amount)}',
                        ),
                        null => promo.note,
                      },
                      action: promoToggleButton(
                        l10n,
                        cart,
                        promo,
                        key: Key('promo-toggle-${promo.id}'),
                      ),
                    ),
                ],
              ),
            ),
          ),
          actions: [
            FilledButton(
              onPressed: () => Navigator.of(dialogContext).pop(),
              child: Text(l10n.commonClose),
            ),
          ],
        );
      },
    ),
  );
}

/// The bill discount's dialog: a draft the cashier types, applied only by Simpan.
///
/// A draft that would bring the sale to zero or below is refused, never trimmed: Simpan is off and
/// the reason shows under the field and the Rp / % pair, not as the field's helper text, so the
/// pair stays level with the field (KONTRAK-POS-FLUTTER §9.1). A free sale is paid with Komplimen.
class _BillDiscountDialog extends StatefulWidget {
  const _BillDiscountDialog({required this.cart});

  final CartController cart;

  @override
  State<_BillDiscountDialog> createState() => _BillDiscountDialogState();
}

class _BillDiscountDialogState extends State<_BillDiscountDialog> {
  static const _height = 40.0;

  late final _text = TextEditingController();
  final _focus = FocusNode();
  late bool _percent;

  @override
  void initState() {
    super.initState();
    final discount = widget.cart.billDiscount;
    final percent = discount.percent;
    final amount = discount.amount;
    _percent = percent != null && percent > 0;
    _text.text = formatDiscountInput(_percent ? percent : amount);
    selectAllOnFocus(_focus, _text);
    tidyOnBlur(_focus, _text, () => _percent);
  }

  @override
  void dispose() {
    _text.dispose();
    _focus.dispose();
    super.dispose();
  }

  BillDiscount get _draft {
    final typed = parseDiscountInput(_text.text, percent: _percent);
    return _percent
        ? BillDiscount(percent: typed)
        : BillDiscount(amount: typed);
  }

  void _save() {
    widget.cart.setBillDiscount(_draft);
    Navigator.of(context).pop();
  }

  // The limit, the preview and Simpan are worked out from the cart as it is now: the minute's
  // clock or a sync can change the total under a dialog already open (the web renders it again).
  @override
  Widget build(BuildContext context) => ListenableBuilder(
    listenable: widget.cart,
    builder: (context, _) => _build(context),
  );

  Widget _build(BuildContext context) {
    final l10n = L10n.of(context);
    final theme = Theme.of(context).textTheme;
    final cart = widget.cart;
    final summary = cart.summary;
    final draft = _draft;
    final tooLarge = billDiscountTooLarge(draft, summary);
    final preview = draft.percent != null && draft.percent! > 0
        ? resolveBillDiscount(draft, summary.billBasis).amount
        : resolveBillDiscount(draft, billDiscountCeiling(summary)).amount;
    final saved = cart.billDiscount;
    final hasSaved = _hasBillDiscount(saved);
    return AlertDialog(
      title: Text(l10n.tillBillDiscount),
      content: SizedBox(
        width: 360,
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                Expanded(
                  child: SizedBox(
                    height: _height,
                    child: TextField(
                      key: const Key('bill-discount-field'),
                      controller: _text,
                      focusNode: _focus,
                      autofocus: true,
                      keyboardType: const TextInputType.numberWithOptions(
                        decimal: true,
                      ),
                      inputFormatters: [
                        _percent
                            ? percentInputFormatter
                            : discountInputFormatter,
                      ],
                      textAlign: TextAlign.end,
                      decoration: InputDecoration(
                        isDense: true,
                        labelText: l10n.tillBillDiscount,
                        border: const OutlineInputBorder(),
                      ),
                      onChanged: (_) => setState(() {}),
                    ),
                  ),
                ),
                const SizedBox(width: 8),
                // Two buttons rather than a select: the cashier flips between them mid-sale, and
                // the pressed one has to read at a glance. Switching clears the value, since 10 as
                // rupiah and 10 as percent are different discounts.
                Semantics(
                  label: l10n.tillBillDiscountMode,
                  container: true,
                  child: Row(
                    key: const Key('bill-discount-mode'),
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      _modeButton(
                        percent: false,
                        label: l10n.tillBillDiscountAmount,
                        key: const Key('bill-discount-amount'),
                      ),
                      const SizedBox(width: 4),
                      _modeButton(
                        percent: true,
                        label: l10n.tillBillDiscountPercent,
                        key: const Key('bill-discount-percent'),
                      ),
                    ],
                  ),
                ),
              ],
            ),
            if (tooLarge)
              Padding(
                key: const Key('bill-discount-too-large'),
                padding: const EdgeInsets.only(top: 8),
                child: Semantics(
                  liveRegion: true,
                  child: Text(
                    l10n.tillBillDiscountTooLarge(
                      formatCurrency(billDiscountCeiling(summary)),
                    ),
                    style: theme.bodySmall!.copyWith(
                      color: Theme.of(context).colorScheme.error,
                    ),
                  ),
                ),
              ),
            _TotalsRow(
              label: l10n.tillBillDiscountPreview,
              value: '-${formatCurrency(preview)}',
            ),
          ],
        ),
      ),
      actions: [
        if (hasSaved)
          TextButton(
            key: const Key('bill-discount-remove'),
            onPressed: () {
              cart.setBillDiscount(const BillDiscount());
              Navigator.of(context).pop();
            },
            child: Text(l10n.tillBillDiscountRemove),
          ),
        TextButton(
          key: const Key('bill-discount-cancel'),
          onPressed: () => Navigator.of(context).pop(),
          child: Text(l10n.commonCancel),
        ),
        FilledButton(
          key: const Key('bill-discount-save'),
          onPressed: tooLarge ? null : _save,
          child: Text(l10n.commonSave),
        ),
      ],
    );
  }

  Widget _modeButton({
    required bool percent,
    required String label,
    required Key key,
  }) {
    final pressed = _percent == percent;
    void select() {
      if (pressed) return;
      setState(() {
        _percent = percent;
        _text.clear();
      });
    }

    final style = ButtonStyle(
      minimumSize: const WidgetStatePropertyAll(Size(_height, _height)),
      fixedSize: const WidgetStatePropertyAll(Size(_height, _height)),
      padding: const WidgetStatePropertyAll(EdgeInsets.zero),
      tapTargetSize: MaterialTapTargetSize.shrinkWrap,
    );
    final text = Text(label, key: key);
    return Semantics(
      selected: pressed,
      button: true,
      child: pressed
          ? FilledButton(style: style, onPressed: select, child: text)
          : OutlinedButton(style: style, onPressed: select, child: text),
    );
  }
}
