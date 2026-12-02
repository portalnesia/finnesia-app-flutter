/*
 * Copyright (c) Portalnesia - All Rights Reserved
 * Unauthorized copying of this file, via any medium is strictly prohibited
 * Proprietary and confidential
 * Written by Putu Aditya <aditya@portalnesia.com>
 */

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:pn_pos/src/format.dart';
import 'package:pn_pos/src/pos_calculations.dart';
import 'package:pn_pos/src/pos_cart.dart';
import 'package:pn_pos/src/pos_receipt.dart' show formatDiscountPercent;
import 'package:pn_pos/src/pos_print_category.dart';
import 'package:pn_ui/src/theme/app_theme.dart';
import 'package:pn_ui/src/theme/tokens.dart';
import 'package:pn_ui/src/widgets/money_text.dart';
import 'package:pn_ui/src/widgets/top_notice.dart';
import 'package:pos/l10n/app_localizations.dart';
import 'package:pos/screens/common/category_ticket_buttons.dart';
import 'package:pos/screens/till/line_discount_dialog.dart';
import 'package:pos/screens/till/line_note_dialog.dart';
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
  });

  final CartController cart;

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

  @override
  Widget build(BuildContext context) {
    final l10n = L10n.of(context);
    final theme = Theme.of(context).textTheme;

    return ListenableBuilder(
      listenable: Listenable.merge([cart, detail]),
      builder: (context, _) {
        final lines = cart.lines;
        final totals = cart.totals;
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
                      ),
                    ),
            ),
            // The totals and the actions, kept compact (the web's cart footer): every row here is
            // a row of basket lines the cashier cannot see on a tablet.
            DecoratedBox(
              decoration: BoxDecoration(
                border: Border(top: BorderSide(color: context.pn.border)),
              ),
              child: Padding(
                padding: const EdgeInsets.fromLTRB(16, 8, 16, 12),
                child: Column(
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
                      _TotalsRow(
                        label: l10n.posTax,
                        value: formatCurrency(totals.tax),
                      ),
                    if (lines.isNotEmpty) _BillDiscountRow(cart: cart),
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
/// actions (split, and one kitchen/bar ticket per category however many there are), and Pay taking
/// the rest. All three are one height (`pos-cart-panel.tsx`).
///
/// A control with nothing to do is not drawn (R-26): Hold without [onHold], Pay without [onPay],
/// the split item without [onSplit], the move item without [onMove], and More when it would hold nothing.
class _CartActions extends StatelessWidget {
  const _CartActions({
    required this.printGroups,
    this.onHold,
    this.onSplit,
    this.onMove,
    this.onPay,
  });

  final List<CategoryGroup> printGroups;
  final VoidCallback? onHold;
  final VoidCallback? onSplit;
  final VoidCallback? onMove;
  final VoidCallback? onPay;

  @override
  Widget build(BuildContext context) {
    final l10n = L10n.of(context);
    // The pane's context, not a menu item's: the item is gone once the menu closes, and the print
    // flow reports its outcome after an await.
    final paneContext = context;
    final hasMore = onSplit != null || onMove != null || printGroups.isNotEmpty;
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
  const CartLineTile({super.key, required this.line, required this.cart});

  final CartLine line;
  final CartController cart;

  @override
  Widget build(BuildContext context) {
    final l10n = L10n.of(context);
    final theme = Theme.of(context).textTheme;
    final pn = context.pn;
    final name = line.product.name;
    final price = line.product.sellPrice ?? 0;
    final muted = theme.bodySmall!.copyWith(color: pn.inkMuted);
    final percent = line.discountPercent;
    final amount = line.discountAmount;
    final discount = amount != null && amount > 0
        ? formatCurrency(amount)
        : (percent != null && percent > 0
              ? '${formatDiscountPercent(percent)}%'
              : null);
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
                style: theme.bodySmall!.copyWith(
                  color: Theme.of(context).colorScheme.primary,
                ),
              ),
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
                _DiscountButton(line: line, cart: cart),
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
}

/// Opens the line discount dialog. Filled once the line has a discount, like the note button.
class _DiscountButton extends StatelessWidget {
  const _DiscountButton({required this.line, required this.cart});

  final CartLine line;
  final CartController cart;

  @override
  Widget build(BuildContext context) {
    final l10n = L10n.of(context);
    final has =
        (line.discountPercent ?? 0) > 0 || (line.discountAmount ?? 0) > 0;
    final key = Key('line-discount-${line.id}');
    final tooltip = l10n.tillLineDiscountFor(line.product.name);
    const icon = Icon(Icons.percent);
    void open() => showLineDiscountDialog(context, cart: cart, line: line);
    return has
        ? IconButton.filledTonal(
            key: key,
            tooltip: tooltip,
            isSelected: true,
            icon: icon,
            onPressed: open,
          )
        : IconButton(key: key, tooltip: tooltip, icon: icon, onPressed: open);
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

/// A line of the totals: a quiet label and its amount, as compact as the web's cart footer so the
/// lines above keep the room. [onTap] makes it the way into what the line sums up, with a chevron
/// to say so.
class _TotalsRow extends StatelessWidget {
  const _TotalsRow({
    super.key,
    required this.label,
    required this.value,
    this.valueColor,
    this.onTap,
  });

  final String label;
  final String value;
  final Color? valueColor;
  final VoidCallback? onTap;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context).textTheme;
    final pn = context.pn;
    final row = Padding(
      padding: EdgeInsets.symmetric(vertical: onTap == null ? 4 : 10),
      child: MergeSemantics(
        child: Row(
          children: [
            Expanded(
              child: Text(
                label,
                style: theme.bodyMedium!.copyWith(color: pn.inkMuted),
              ),
            ),
            MoneyText(
              value,
              style: theme.bodyMedium!.copyWith(color: valueColor),
            ),
            if (onTap != null) ...[
              const SizedBox(width: 4),
              Icon(Icons.chevron_right, size: 18, color: pn.inkMuted),
            ],
          ],
        ),
      ),
    );
    return onTap == null ? row : InkWell(onTap: onTap, child: row);
  }
}

/// The whole-bill discount as one line of the totals. Tapping it opens the field and the Rp / %
/// pair in a dialog, so the basket lines keep the room a field would take.
class _BillDiscountRow extends StatelessWidget {
  const _BillDiscountRow({required this.cart});

  final CartController cart;

  void _open(BuildContext context) {
    final l10n = L10n.of(context);
    showDialog<void>(
      context: context,
      builder: (context) => AlertDialog(
        title: Text(l10n.tillBillDiscount),
        content: SizedBox(
          width: 320,
          child: _BillDiscountEditor(cart: cart, discount: cart.billDiscount),
        ),
        actions: [
          FilledButton(
            key: const Key('bill-discount-close'),
            onPressed: () => Navigator.of(context).pop(),
            child: Text(l10n.commonClose),
          ),
        ],
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final l10n = L10n.of(context);
    final bill = cart.resolvedBillDiscount;
    final set = bill.amount > 0;
    return _TotalsRow(
      key: const Key('bill-discount'),
      label: set && bill.percent > 0
          ? l10n.tillBillDiscountPercentRow(formatDiscountPercent(bill.percent))
          : l10n.tillBillDiscount,
      value: set ? '-${formatCurrency(bill.amount)}' : l10n.tillBillDiscountAdd,
      valueColor: Theme.of(context).colorScheme.primary,
      onTap: () => _open(context),
    );
  }
}

/// The bill discount's field and the Rp / % pair that says what the number means, one height.
/// What is typed goes into the cart at once. The cart is the source of truth; this keeps only what
/// it cannot: the text as it is being typed, and which mode the pair is on while the field is
/// still empty.
class _BillDiscountEditor extends StatefulWidget {
  const _BillDiscountEditor({required this.cart, required this.discount});

  final CartController cart;

  /// What the cart holds. When it differs from what this editor last sent, the cart changed under
  /// it and the field follows.
  final BillDiscount discount;

  @override
  State<_BillDiscountEditor> createState() => _BillDiscountEditorState();
}

class _BillDiscountEditorState extends State<_BillDiscountEditor> {
  static const _height = 40.0;

  late final _text = TextEditingController();
  late BillDiscount _sent = widget.discount;
  var _percent = false;

  @override
  void initState() {
    super.initState();
    _adopt(widget.discount);
  }

  @override
  void didUpdateWidget(_BillDiscountEditor old) {
    super.didUpdateWidget(old);
    if (widget.discount != _sent) _adopt(widget.discount);
  }

  @override
  void dispose() {
    _text.dispose();
    super.dispose();
  }

  void _adopt(BillDiscount discount) {
    _sent = discount;
    final percent = discount.percent;
    final amount = discount.amount;
    _percent = percent != null && percent > 0;
    _text.text = _percent
        ? formatDiscountPercent(percent!)
        : (amount != null && amount > 0 ? '${amount.round()}' : '');
  }

  void _send() {
    final typed = num.tryParse(_text.text.trim().replaceAll(',', '.')) ?? 0;
    final next = _percent
        ? BillDiscount(percent: typed)
        : BillDiscount(amount: typed);
    // The same normalisation the cart applies, so what is compared above is what it holds.
    _sent = setBillDiscount(next);
    widget.cart.setBillDiscount(next);
  }

  @override
  Widget build(BuildContext context) {
    final l10n = L10n.of(context);
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 4),
      child: Row(
        children: [
          Expanded(
            child: SizedBox(
              height: _height,
              child: TextField(
                key: const Key('bill-discount-field'),
                controller: _text,
                autofocus: true,
                keyboardType: const TextInputType.numberWithOptions(
                  decimal: true,
                ),
                inputFormatters: [
                  FilteringTextInputFormatter.allow(
                    _percent ? RegExp(r'[0-9.,]') : RegExp(r'[0-9]'),
                  ),
                ],
                textAlign: TextAlign.end,
                decoration: InputDecoration(
                  isDense: true,
                  labelText: l10n.tillBillDiscount,
                  border: const OutlineInputBorder(),
                ),
                onChanged: (_) => _send(),
              ),
            ),
          ),
          const SizedBox(width: 8),
          // Two buttons rather than a select, as the web: the cashier flips between them
          // mid-sale, and the pressed one has to be readable at a glance. Switching drops the
          // value, since 10 meant something else a moment ago.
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
      setState(() => _percent = percent);
      _text.clear();
      _send();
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
