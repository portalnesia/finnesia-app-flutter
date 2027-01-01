/*
 * Copyright (c) Portalnesia - All Rights Reserved
 * Unauthorized copying of this file, via any medium is strictly prohibited
 * Proprietary and confidential
 * Written by Putu Aditya <aditya@portalnesia.com>
 */

import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:pn_pos/src/format.dart';
import 'package:pn_pos/src/pos_addon.dart';
import 'package:pn_pos/src/pos_calculations.dart';
import 'package:pn_pos/src/pos_bundle_serial.dart';
import 'package:pn_pos/src/pos_cart.dart';
import 'package:pn_pos/src/pos_promotion.dart';
import 'package:pn_pos/src/pos_promotion_offer.dart';
import 'package:pn_pos/src/pos_serial.dart';
import 'package:pn_pos/src/pos_visit_charge.dart';
import 'package:pn_types/src/pos_serial.dart' show SerialTracking;
import 'package:pn_pos/src/pos_escpos_format.dart' show receiptDiscountRowLabel;
import 'package:pn_pos/src/pos_receipt.dart';
import 'package:pn_pos/src/pos_print_category.dart';
import 'package:pn_types/src/pos_promotion.dart';
import 'package:pn_ui/src/theme/app_theme.dart';
import 'package:pn_ui/src/theme/tokens.dart';
import 'package:pn_ui/src/widgets/money_text.dart';
import 'package:pn_ui/src/widgets/pn_badge.dart';
import 'package:pn_ui/src/widgets/top_notice.dart';
import 'package:pos/l10n/app_localizations.dart';
import 'package:pos/printer/receipt.dart' show receiptLabels;
import 'package:pos/screens/common/category_ticket_buttons.dart';
import 'package:pos/screens/common/item_count.dart';
import 'package:pos/screens/common/serial_warnings.dart' show formatSerialCount;
import 'package:pos/screens/till/discount_input.dart';
import 'package:pos/screens/till/line_discount_dialog.dart';
import 'package:pos/screens/till/line_note_dialog.dart';
import 'package:pos/screens/till/line_unit.dart';
import 'package:pos/screens/till/promotion_permissions.dart';
import 'package:pos/screens/till/sales_picker_sheet.dart';
import 'package:pos/screens/till/transaction_detail_sheet.dart';
import 'package:pos/till/activity_items_controller.dart';
import 'package:pos/till/cart_controller.dart';
import 'package:pos/till/menu_options.dart' show menuChoiceText;
import 'package:pos/till/sales_picker_controller.dart';
import 'package:pos/till/transaction_detail_controller.dart';
import 'package:pos/till/visit_billing.dart';

/// The item count, and beside it the basket's sales channel when it is not the outlet's default
/// ([CartController.salesChannelName] is empty then). The count never gives way: the channel is
/// the part that is cut. One widget for the cart pane and the phone's cart bar, so both cut the
/// same way (the web's `POSSalesChannelBadge`).
class ItemCountWithChannel extends StatelessWidget {
  const ItemCountWithChannel({
    super.key,
    required this.count,
    required this.style,
    required this.channelName,
    required this.markKey,
    required this.gap,
  });

  final String count;
  final TextStyle? style;
  final String channelName;
  final Key markKey;
  final double gap;

  /// Less room than this beside the count and the mark is left out: below its padding, border
  /// and an ellipsis the box would be drawn broken.
  static const _shortestMark = 32.0;

  @override
  Widget build(BuildContext context) {
    final countText = Text(
      count,
      maxLines: 1,
      softWrap: false,
      overflow: TextOverflow.ellipsis,
      style: style,
    );
    if (channelName.isEmpty) return countText;
    return LayoutBuilder(
      builder: (context, box) {
        if (_countWidth(context) + gap + _shortestMark > box.maxWidth) {
          return countText;
        }
        return Row(
          children: [
            countText,
            SizedBox(width: gap),
            Flexible(
              child: PnBadge(
                key: markKey,
                text: channelName,
                semanticsLabel: L10n.of(context)
                    .tillSalesChannelMark(channelName),
              ),
            ),
          ],
        );
      },
    );
  }

  double _countWidth(BuildContext context) {
    final painter = TextPainter(
      text: TextSpan(
        text: count,
        style: DefaultTextStyle.of(context).style.merge(style),
      ),
      textDirection: Directionality.of(context),
      textScaler: MediaQuery.textScalerOf(context),
      maxLines: 1,
    )..layout();
    final width = painter.width;
    painter.dispose();
    return width;
  }
}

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
    this.onClear,
    this.onPrintBill,
    this.permissions = PromotionPermissions.none,
    this.serial,
    this.menuOptions,
    this.units,
    this.payBlockedReason,
    this.salesOn,
    this.salesPicker,
    this.visits,
  });

  final CartController cart;

  /// Whether the sales commission add-on is on, as the till last read it. While
  /// it is on a line's note button also carries its salesperson, and a line with one of
  /// its own names them under its note; off, neither is drawn (the checkout sends none
  /// then, §0.2).
  final ValueListenable<bool>? salesOn;

  /// Where a line's salesperson is searched. Null: the note dialog's sales field
  /// cannot be opened.
  final SalesPickerController? salesPicker;

  /// Today's visits, for the detail sheet. The marker of a visit already on the sale is drawn
  /// with or without it.
  final ActivityItemsController? visits;

  /// Serial and production numbers (add-on on): a numbered line shows its numbers and opens the
  /// number dialog through [CartSerialSupport.onOpen]; an IMEI line's quantity follows its IMEIs.
  /// Null, the add-on is off: the lines show no numbers and the stepper is free.
  final CartSerialSupport? serial;

  /// "Ubah pilihan" on the menus it applies to. Null, no line offers it: nothing was synced.
  final CartMenuOptions? menuOptions;

  /// The units a product is sold in: a line with a choice opens them from its price. Null, none
  /// does.
  final CartUnitOptions? units;

  /// Why Pay is closed (numbers missing or too many on a line). Shown above the action row, and
  /// Pay is drawn disabled while it is set. The till works it out (`serialPayGate`); the pane only
  /// shows it.
  final String? payBlockedReason;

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

  /// Empties the cart, once the cashier has confirmed it. Null: the pane empties it itself.
  final VoidCallback? onClear;

  /// Prints the basket as a bill the guest checks before paying (KONTRAK-POS-FLUTTER §12): the
  /// first item of More. Like every action of that row it is absent while the cart is empty.
  final VoidCallback? onPrintBill;

  @override
  Widget build(BuildContext context) {
    final l10n = L10n.of(context);
    final theme = Theme.of(context).textTheme;

    return ListenableBuilder(
      listenable: Listenable.merge([
        cart,
        detail,
        ?permissions.changes,
        ?salesOn,
      ]),
      builder: (context, _) {
        final lines = cart.lines;
        LineUnitNames.of(cart).remember(lines);
        // One tile per menu; its add-ons are drawn inside it.
        final menus = menuLines(lines);
        final addons = addonsByMenu(lines);
        final salesBill = salesOn?.value ?? false
            ? billSalesOf(detail.detail)
            : null;
        return Column(
          children: [
            Padding(
              padding: const EdgeInsets.fromLTRB(16, 8, 8, 0),
              child: Row(
                children: [
                  Expanded(
                    child: ItemCountWithChannel(
                      count: itemCountText(l10n, cart.itemCount),
                      style: theme.titleMedium,
                      channelName: cart.salesChannelName,
                      markKey: const Key('cart-sales-channel'),
                      gap: 8,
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
            if (detail.detail.activityItemId.isNotEmpty)
              _VisitMarker(
                key: const Key('cart-visit'),
                text: switch (detail.detail.activityItemLabel) {
                  null => l10n.visitChosen,
                  final label => l10n.visitBilledTo(label),
                },
                removeKey: const Key('cart-visit-remove'),
                removeLabel: l10n.visitRemove,
                onRemove: () => _release(context, detail.detail.activityItemId),
              ),
            // A merged sale can hold the charges of visits it does not name (a family paying
            // together). The cashier may not remove those lines, so each visit goes whole.
            for (final other in foreignVisitCharges(
              lines,
              detail.detail.activityItemId,
            ))
              _VisitMarker(
                key: Key('other-visit-${other.itemId}'),
                text: l10n.visitChargesOther(other.count),
                removeKey: Key('other-visit-remove-${other.itemId}'),
                removeLabel: l10n.visitChargesOtherRemove,
                onRemove: () => _release(context, other.itemId),
              ),
            TransactionDetailRow(
              detail: detail.detail,
              // The note is folded into the customer's parentheses for the company's nominated
              // walk-in, and stands on its own row for anyone else.
              isDefaultCustomer: _isDefaultCustomer(detail),
              showTableNumber: detail.showTableNumber,
              showQueueNumber: detail.showQueueNumber,
              salesOn: salesOn,
              onOpen: () => showTransactionDetailSheet(
                context,
                controller: detail,
                cart: cart,
                permissions: permissions,
                salesOn: salesOn,
                salesPicker: salesPicker,
                visits: visits,
              ),
            ),
            Expanded(
              child: lines.isEmpty
                  ? _Empty()
                  : ListView.builder(
                      padding: const EdgeInsets.symmetric(horizontal: 16),
                      itemCount: menus.length,
                      itemBuilder: (context, i) => CartLineTile(
                        key: ValueKey(menus[i].id),
                        line: menus[i],
                        addons: addons[menus[i].id] ?? const [],
                        menuOptions: menuOptions,
                        units: units,
                        cart: cart,
                        permissions: permissions,
                        serial: serial,
                        salesOn: salesOn,
                        salesPicker: salesPicker,
                        billSales: salesBill,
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
                    if (lines.isNotEmpty)
                      for (final (key, text) in _billDiscountNotes(
                        l10n,
                        cart.summary,
                      ))
                        Padding(
                          key: key,
                          padding: const EdgeInsets.only(bottom: 4),
                          child: Text(
                            text,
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
                        Text(l10n.tillTotal, style: theme.titleSmall),
                        const SizedBox(width: 12),
                        // Bounded, so a large total at a large text size shrinks to fit.
                        Expanded(
                          child: MoneyText(
                            key: const Key('cart-total'),
                            formatCurrency(cart.payable),
                            style: theme.headlineSmall!.copyWith(
                              fontWeight: FontWeight.w700,
                            ),
                          ),
                        ),
                      ],
                    ),
                    if (lines.isNotEmpty) ...[
                      if (payBlockedReason case final reason?)
                        Padding(
                          padding: const EdgeInsets.only(top: 8),
                          child: Semantics(
                            liveRegion: true,
                            child: Text(
                              reason,
                              key: const Key('pay-blocked-reason'),
                              style: theme.bodySmall!.copyWith(
                                color: Theme.of(context).colorScheme.error,
                              ),
                            ),
                          ),
                        ),
                      const SizedBox(height: 12),
                      _CartActions(
                        payBlocked: payBlockedReason != null,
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

  void _release(BuildContext context, String itemId) {
    if (!releaseVisit(cart, detail, itemId)) return;
    showTopNotice(context, message: L10n.of(context).visitChargesReleased);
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
    if (confirmed == true) (onClear ?? cart.clear)();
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
    this.payBlocked = false,
  });

  final List<CategoryGroup> printGroups;

  /// Pay is drawn but cannot be pressed: the reason is on the line above.
  final bool payBlocked;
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
                    onPressed: payBlocked ? null : onPay,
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

/// Which visit the sale is paid for, with a way to take it off: the customer it brought stays.
class _VisitMarker extends StatelessWidget {
  const _VisitMarker({
    super.key,
    required this.text,
    required this.removeKey,
    required this.removeLabel,
    required this.onRemove,
  });

  final String text;
  final Key removeKey;
  final String removeLabel;
  final VoidCallback onRemove;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.fromLTRB(16, 0, 8, 0),
      child: Row(
        children: [
          Expanded(
            child: Text(text, style: Theme.of(context).textTheme.bodyMedium),
          ),
          IconButton(
            key: removeKey,
            onPressed: onRemove,
            tooltip: removeLabel,
            icon: const Icon(Icons.close),
          ),
        ],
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
    this.addons = const [],
    this.menuOptions,
    this.units,
    this.permissions = PromotionPermissions.none,
    this.serial,
    this.salesOn,
    this.salesPicker,
    this.billSales,
  });

  final CartLine line;
  final CartController cart;

  /// What the menu was ordered with, in cart order.
  final List<CartLine> addons;
  final CartMenuOptions? menuOptions;
  final CartUnitOptions? units;
  final PromotionPermissions permissions;
  final CartSerialSupport? serial;

  /// Whether the sales commission add-on is on. While it is on, a line with a
  /// salesperson of its own names them under its note: the bill's is already named by
  /// the detail row above, and repeating it on every line would say nothing new.
  final ValueListenable<bool>? salesOn;

  /// Where the line's salesperson is searched, through its note button.
  final SalesPickerController? salesPicker;

  /// The bill's salesperson, as the note dialog names the fallback.
  final ({String? id, String? name})? billSales;

  static const double _qtyWidth = 36;

  // The five buttons and the quantity between them.
  static const double _controlsWidth = 5 * PnTouch.min + _qtyWidth;

  // "Rp 110.000 / Dus" on one line.
  static const double _unitPriceWidth = 120;

  @override
  Widget build(BuildContext context) {
    final l10n = L10n.of(context);
    final theme = Theme.of(context).textTheme;
    final pn = context.pn;
    final name = line.product.name;
    // The unit price the line is sold at: an adjustment's when one applies.
    final price = linePrice(line);
    final muted = theme.bodySmall!.copyWith(color: pn.inkMuted);
    // Before tax, as the web's `lineTotal`: the tax is its own row below.
    final total = calcLineTotal(toCartMathLine(line));
    // An IMEI is a unit: the quantity follows the IMEIs, and minus only takes off a unit that has
    // none. A bundle's stepper stays free; its components carry the numbers.
    final numbered = serial != null;
    final unique =
        numbered && productTracking(line.product) == SerialTracking.unique;
    // The units of a line a worker charged are theirs, whatever numbers it holds.
    final charge = line.charge;
    // A line sold by the box counts boxes, so its quantity stays open.
    final unit = lineUnit(line);
    final imeiLocked = unique && charge == null && unit.isOwn;
    final withUnit = showsLineUnit(line, units);
    final unitNames = LineUnitNames.of(cart);
    final lockedReason =
        chargeLocked(line, mayEdit: permissions.canEditVisitCharge)
        ? l10n.chargeLocked
        : null;
    final locked = lockedReason != null;
    // The mark names the worker, so the salesperson is not named twice.
    final worker = charge == null ? '' : line.salesName ?? '';
    final filled = serialsFilled(line.serials);
    final numberRows = numbered ? serialNumberRows(line) : const <SerialRow>[];

    Widget controls(Widget price) => Row(
      children: [
        Expanded(child: price),
        IconButton(
          tooltip: lockedReason ?? l10n.tillQtyLess(name),
          icon: const Icon(Icons.remove),
          // Half a unit has no whole unit to take off.
          onPressed:
              locked ||
                  line.qty < 1 ||
                  (unique && line.qty <= unitsHolding(filled, unit.factor))
              ? null
              : () => cart.setQty(line.id, line.qty - 1),
        ),
        SizedBox(
          width: _qtyWidth,
          child: Text(
            formatSerialCount(line.qty),
            textAlign: TextAlign.center,
            style: theme.titleMedium,
          ),
        ),
        // Locked, not hidden, and the tooltip says how to add one: a disabled button
        // with no word is a control that looks broken.
        IconButton(
          tooltip:
              lockedReason ??
              (imeiLocked
                  ? l10n.serialStepperLocked(name)
                  : l10n.tillQtyMore(name)),
          icon: const Icon(Icons.add),
          onPressed: locked || imeiLocked
              ? null
              : () => cart.setQty(line.id, line.qty + 1),
        ),
        _NoteButton(
          line: line,
          cart: cart,
          salesOn: salesOn,
          salesPicker: salesPicker,
          billSales: billSales,
          lockedReason: lockedReason,
        ),
        _DiscountButton(line: line, cart: cart, permissions: permissions),
        IconButton(
          tooltip: lockedReason ?? l10n.tillRemoveLine(name),
          icon: const Icon(Icons.delete_outline),
          onPressed: locked ? null : () => removeWithUndo(context, cart, line),
        ),
      ],
    );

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
            if (charge != null)
              Row(
                key: Key('charge-mark-${line.id}'),
                children: [
                  Icon(
                    Icons.event_available_outlined,
                    size: 14,
                    color: pn.inkMuted,
                  ),
                  const SizedBox(width: 4),
                  Expanded(
                    child: Text(
                      worker.isEmpty
                          ? l10n.chargeFromVisit
                          : l10n.chargeFrom(worker),
                      style: muted,
                    ),
                  ),
                ],
              ),
            if (line.note != null)
              Text(
                '${l10n.posNote}: ${line.note}',
                maxLines: 2,
                overflow: TextOverflow.ellipsis,
                style: muted,
              ),
            if (lockedReason != null) Text(lockedReason, style: muted),
            if ((salesOn?.value ?? false) &&
                (line.salesId ?? '').isNotEmpty &&
                worker.isEmpty)
              Text(
                l10n.lineSalesName(line.salesName ?? ''),
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
                style: muted,
              ),
            ..._discountTexts(context, line),
            // What the menu was ordered with. Its quantity and its removal are the menu's, so an
            // add-on only has its discount here.
            for (final choice in line.menuChoices ?? const <CartMenuChoice>[])
              Padding(
                padding: const EdgeInsets.only(left: 12, top: 2),
                child: Text(
                  '- ${menuChoiceText(choice.name, choice.quantity)}',
                  style: muted,
                ),
              ),
            for (final addon in addons)
              _AddonRow(line: addon, cart: cart, permissions: permissions),
            if (menuOptions case final options? when options.canEdit(line))
              _MenuOptionsButton(
                line: line,
                onOpen: locked ? null : () => options.onEdit(line.id),
              ),
            // The numbers of the line, one tap from the number dialog: the whole row is the
            // target, as tall as the buttons below it.
            for (final row in numberRows)
              _SerialRowButton(
                row: row,
                onOpen: () => serial!.onOpen(row.line.id),
              ),
            LineUnitNotice(line: line, names: unitNames, units: units),
            if (withUnit)
              LayoutBuilder(
                builder: (context, box) {
                  final unitPrice = LineUnitPrice(
                    line: line,
                    cart: cart,
                    names: unitNames,
                    units: units,
                  );
                  // Beside the buttons a phone leaves it 52 pixels: there it is a row of its own.
                  final beside =
                      box.maxWidth - _controlsWidth >=
                      MediaQuery.textScalerOf(context).scale(_unitPriceWidth);
                  return beside
                      ? controls(unitPrice)
                      : Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            unitPrice,
                            controls(const SizedBox.shrink()),
                          ],
                        );
                },
              )
            else
              controls(Text(formatCurrency(price), style: muted)),
          ],
        ),
      ),
    );
  }
}

// The discount of a line without pricing parts, as it has always been shown.
String? _plainDiscount(CartLine line) {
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

/// What is taken off [line], under its name: each promotion, the starting discount by where it came
/// from, then the cashier's own step (what the receipt will print, never the formula), and the
/// promotion that keeps the others off. The same for a menu and for an add-on under it.
List<Widget> _discountTexts(BuildContext context, CartLine line) {
  final l10n = L10n.of(context);
  final theme = Theme.of(context).textTheme;
  final style = theme.bodySmall!.copyWith(
    color: Theme.of(context).colorScheme.primary,
  );
  final rows = lineDiscountRows(line);
  final discount = rows != null ? null : _plainDiscount(line);
  final exclusive = exclusivePromotion(line);
  return [
    if (discount != null)
      Text(l10n.tillLineDiscountValue(discount), style: style),
    for (final row in rows ?? const <ReceiptDiscountRow>[])
      if (row.amount > 0)
        Row(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Expanded(
              child: Text(
                receiptDiscountRowLabel(row, receiptLabels(l10n)),
                style: style,
              ),
            ),
            const SizedBox(width: 8),
            MoneyText('-${formatCurrency(row.amount)}', style: style),
          ],
        ),
    if (exclusive != null)
      Text(
        l10n.tillPromoExclusiveLocked(exclusive.name),
        style: theme.bodySmall!.copyWith(color: context.pn.inkMuted),
      ),
  ];
}

/// What the pane needs to offer "Ubah pilihan"; absent while no add-on list was synced.
class CartMenuOptions {
  const CartMenuOptions({required this.canEdit, required this.onEdit});

  final bool Function(CartLine line) canEdit;
  final void Function(String lineId) onEdit;
}

/// What the pane needs to sell a line in another unit; absent, a line only names its unit.
class CartUnitOptions {
  const CartUnitOptions({
    required this.priceOf,
    required this.onChange,
    required this.onUseLatest,
  });

  /// The price of one [CartUnit] of the line for this customer, channel and quantity
  /// (`CartController.priceOf`). Changes nothing.
  final num Function(CartLine line, CartUnit unit) priceOf;
  final void Function(String lineId, CartUnit unit) onChange;

  /// Takes over what the unit of a line holds now, after it changed in the back office.
  final void Function(String lineId) onUseLatest;
}

/// One add-on under its menu: how many, its name, what it comes to, and its own discount.
class _AddonRow extends StatelessWidget {
  const _AddonRow({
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
    final theme = Theme.of(context).textTheme;
    final free = linePrice(line) == 0;
    return Padding(
      key: Key('cart-addon-${line.id}'),
      padding: const EdgeInsets.only(left: 12),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          ConstrainedBox(
            constraints: const BoxConstraints(minHeight: PnTouch.min),
            child: Row(
              children: [
                Expanded(
                  child: Text(
                    '+ ${line.qty}x ${line.product.name}',
                    style: theme.bodyMedium,
                  ),
                ),
                const SizedBox(width: 8),
                MoneyText(
                  free
                      ? l10n.menuOptionsFree
                      : formatCurrency(calcLineTotal(toCartMathLine(line))),
                  style: theme.bodyMedium,
                ),
                // Nothing to take off a free one; the empty slot keeps the amounts in line.
                if (free)
                  const SizedBox(width: PnTouch.min)
                else
                  _DiscountButton(
                    line: line,
                    cart: cart,
                    permissions: permissions,
                  ),
              ],
            ),
          ),
          ..._discountTexts(context, line),
        ],
      ),
    );
  }
}

/// "Ubah pilihan", as a full-width target like the row of numbers under it.
class _MenuOptionsButton extends StatelessWidget {
  const _MenuOptionsButton({required this.line, required this.onOpen});

  final CartLine line;

  /// Null while the line is a worker's: the reason stands on the line.
  final VoidCallback? onOpen;

  @override
  Widget build(BuildContext context) {
    final l10n = L10n.of(context);
    return Semantics(
      container: true,
      button: true,
      enabled: onOpen != null,
      label: l10n.menuOptionsEdit(line.product.name),
      // The tap of the row below is left out with its texts.
      onTap: onOpen,
      excludeSemantics: true,
      child: InkWell(
        key: Key('menu-options-open-${line.id}'),
        onTap: onOpen,
        child: ConstrainedBox(
          constraints: const BoxConstraints(minHeight: PnTouch.min),
          child: Row(
            children: [
              Expanded(
                child: Text(
                  l10n.menuOptionsEditShort,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: Theme.of(context).textTheme.bodySmall!.copyWith(
                    color: onOpen == null
                        ? Theme.of(context).disabledColor
                        : Theme.of(context).colorScheme.primary,
                    fontWeight: FontWeight.w500,
                  ),
                ),
              ),
              Icon(Icons.chevron_right, size: 16, color: context.pn.inkMuted),
            ],
          ),
        ),
      ),
    );
  }
}

/// What the pane needs to show serial and production numbers; absent while the add-on is off.
class CartSerialSupport {
  const CartSerialSupport({required this.onOpen});

  /// Opens the number dialog of a row. The id is the line's own, or, for a component of a bundle,
  /// `bundleSerialLineId(line id, component product id)`: the till decodes it with
  /// `componentOfSerialLineId`.
  final void Function(String serialLineId) onOpen;
}

/// One row of numbers under a line: the line itself, or one component of a numbered bundle (the
/// `serialView` line of that component, so its quantity and numbers read like a line's).
typedef SerialRow = ({CartLine line, SerialTracking kind, String? component});

/// The rows of numbers a line shows: its own when it is numbered, one per numbered component for
/// a bundle, none for any other line. A line sold by the box counts what is in the boxes
/// (`serialView`).
List<SerialRow> serialNumberRows(CartLine line) {
  if (numberedBundle(line)) {
    return [
      for (final c in line.bundleComponents!)
        (line: componentLine(line, c), kind: c.tracking, component: c.name),
    ];
  }
  final kind = productTracking(line.product);
  return [
    if (kind != null)
      for (final row in serialView([line]))
        (line: row, kind: kind, component: null),
  ];
}

// How many numbers a row shows before "+n more": the row is one line on a phone sheet.
const _serialsShown = 2;

/// "IMEI: 3567…01, 3567…02 +1 more": the numbers as the receipt names them, a lot with its units.
String _serialText(L10n l10n, CartLine row, SerialTracking kind) {
  final serials = row.serials ?? const <CartSerial>[];
  final shown = serials
      .take(_serialsShown)
      .map(
        (s) => kind == SerialTracking.batch
            ? '${s.number} x${formatSerialCount(s.quantity)}'
            : s.number,
      )
      .join(', ');
  final more = serials.length > _serialsShown
      ? ' ${l10n.serialLineMore('${serials.length - _serialsShown}')}'
      : '';
  return (kind == SerialTracking.unique
          ? l10n.serialLineUnique(shown)
          : l10n.serialLineBatch(shown)) +
      more;
}

/// The numbers of one row, as a full-width tap target that opens the number dialog. Empty reads
/// as the call to fill it in; missing units are told in words and in the error colour.
class _SerialRowButton extends StatelessWidget {
  const _SerialRowButton({required this.row, required this.onOpen});

  final SerialRow row;
  final VoidCallback onOpen;

  @override
  Widget build(BuildContext context) {
    final l10n = L10n.of(context);
    final theme = Theme.of(context).textTheme;
    final pn = context.pn;
    final scheme = Theme.of(context).colorScheme;
    final line = row.line;
    final filled = serialsFilled(line.serials);
    final kind = row.kind == SerialTracking.unique
        ? l10n.serialKindUnique
        : l10n.serialKindBatch;
    final text = filled == 0
        ? l10n.serialLineEmpty(kind)
        : _serialText(l10n, line, row.kind);
    final component = row.component;
    final missing = filled < line.qty;
    return Semantics(
      container: true,
      button: true,
      label: l10n.serialLineOpen(
        kind,
        line.product.name,
        formatSerialCount(filled),
        formatSerialCount(line.qty),
      ),
      // The tap of the row below is left out with its texts.
      onTap: onOpen,
      excludeSemantics: true,
      child: InkWell(
        key: Key('serial-open-${line.id}'),
        onTap: onOpen,
        child: ConstrainedBox(
          constraints: const BoxConstraints(minHeight: PnTouch.min),
          child: Row(
            children: [
              Expanded(
                child: Text(
                  component == null
                      ? text
                      : l10n.serialComponentLine(component, text),
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: theme.bodySmall!.copyWith(
                    color: filled == 0 ? scheme.primary : null,
                    fontWeight: filled == 0 ? FontWeight.w500 : null,
                  ),
                ),
              ),
              const SizedBox(width: 8),
              Text(
                missing
                    ? l10n.serialLineMissing(
                        formatSerialCount(line.qty - filled),
                      )
                    : '${formatSerialCount(filled)}/${formatSerialCount(line.qty)}',
                style: theme.bodySmall!.copyWith(
                  color: missing ? scheme.error : pn.inkMuted,
                  fontWeight: missing ? FontWeight.w500 : null,
                ),
              ),
              Icon(Icons.chevron_right, size: 16, color: pn.inkMuted),
            ],
          ),
        ),
      ),
    );
  }
}

/// The discounts of a priced or promoted line, told the way the receipt tells them; null for any
/// other line, which shows its discount as before.
List<ReceiptDiscountRow>? lineDiscountRows(CartLine line) {
  if (!hasPricingParts(line)) return null;
  return posReceiptLines(
    invoiceItems: invoiceItemsOf([cartReceiptItem(line)]),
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

/// The dot on a cart button that has something in it (a note, a discount, a promotion in use or
/// waiting): the one mark every such button uses instead of turning filled, which reads as
/// pressed (`CornerMark` of `pos-cart-panel.tsx`). It sits on the corner of the button's box,
/// over a ring of the card's colour, so it never moves the icon or the buttons beside it. It is
/// left out of the semantics tree: the button's label says the state.
class CartMark extends StatelessWidget {
  const CartMark({super.key, required this.shown, required this.child});

  final bool shown;
  final Widget child;

  static const _size = 12.0;

  @override
  Widget build(BuildContext context) => Stack(
    clipBehavior: Clip.none,
    // The button keeps the size its row gives it (the Promo row stretches it to its height).
    fit: StackFit.passthrough,
    children: [
      child,
      if (shown)
        Positioned(
          top: 0,
          right: 0,
          child: IgnorePointer(
            child: ExcludeSemantics(
              child: Container(
                key: const Key('cart-mark'),
                width: _size,
                height: _size,
                decoration: BoxDecoration(
                  color: Theme.of(context).colorScheme.primary,
                  shape: BoxShape.circle,
                  border: Border.all(color: context.pn.surface, width: 2),
                ),
              ),
            ),
          ),
        ),
    ],
  );
}

/// Opens the line discount dialog. Always the plain look of the buttons beside it; a dot says a
/// discount is on the line or a promotion is waiting for it ([lineDiscountMark]), and the label
/// says which. Locked on a line held by an exclusive promotion, unless the cashier may take it
/// off.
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
    final mark = lineDiscountMark(cart.promotionOffers, line);
    final exclusive = exclusivePromotion(line);
    final state = switch ((mark.inUse, mark.offer)) {
      (true, true) => l10n.tillLineDiscountInUsePromoAvailable,
      (true, false) => l10n.tillLineDiscountInUse,
      (false, true) => l10n.tillLineDiscountPromoAvailable,
      (false, false) => null,
    };
    final name = line.product.name;
    final tooltip = exclusive != null
        ? l10n.tillPromoExclusiveLocked(exclusive.name)
        : state == null
        ? l10n.tillLineDiscountFor(name)
        // An add-on's button names it, or two of them under one menu read alike.
        : isAddonLine(line)
        ? l10n.addonDiscountEdit(state, name)
        : state;
    final locked = exclusive != null && !permissions.canOverridePromotion;
    return CartMark(
      shown: mark.shown,
      child: IconButton(
        key: Key('line-discount-${line.id}'),
        tooltip: tooltip,
        icon: const Icon(Icons.percent),
        onPressed: locked
            ? null
            : () => showLineDiscountDialog(
                context,
                cart: cart,
                line: line,
                permissions: permissions,
              ),
      ),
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

/// Opens the note dialog of one line, and, while the add-on is on, its salesperson
/// with it. A line with a note or a salesperson of its own keeps the plain button and
/// gets the dot ([CartMark]), so the cashier can see which lines carry one without
/// opening each.
class _NoteButton extends StatelessWidget {
  const _NoteButton({
    required this.line,
    required this.cart,
    this.salesOn,
    this.salesPicker,
    this.billSales,
    this.lockedReason,
  });

  final CartLine line;
  final CartController cart;
  final ValueListenable<bool>? salesOn;
  final SalesPickerController? salesPicker;
  final ({String? id, String? name})? billSales;

  /// Why the note may not be changed (a worker billed the line); null when it may.
  final String? lockedReason;

  Future<void> _edit(BuildContext context) async {
    final result = await showLineNoteDialog(
      context,
      productName: line.product.name,
      initial: line.note ?? '',
      salesOn: salesOn,
      salesPicker: salesPicker,
      currentLineSales: (id: line.salesId, name: line.salesName),
      billSales: billSales,
      noteLockedReason: lockedReason,
    );
    if (result == null) return;
    // Note and salesperson through the same line update the note has always taken, so
    // saving one never rebuilds the basket behind the other (`optimization.md` §6.3).
    if (lockedReason == null) cart.setLineNote(line.id, result.note);
    switch (result.sales) {
      case LineSalesUnchanged():
        break;
      case LineSalesPicked(:final id, :final name):
        cart.setLineSales(line.id, id: id, name: name);
      case LineSalesCleared():
        cart.setLineSales(line.id, id: null, name: null);
    }
  }

  @override
  Widget build(BuildContext context) {
    final l10n = L10n.of(context);
    final on = salesOn?.value ?? false;
    final hasNote = (line.note ?? '').isNotEmpty;
    final hasOwnSales = (line.salesId ?? '').isNotEmpty;
    final filled = hasNote || (on && hasOwnSales);
    // While the add-on is on the button carries both, and its name says so; off, it is
    // the note button it has always been.
    final tooltip = filled
        ? (on ? l10n.lineNoteAndSalesFilled : l10n.tillLineNoteFilled)
        : on
        ? l10n.lineNoteAndSalesFor(line.product.name)
        : l10n.tillLineNoteFor(line.product.name);
    // While the add-on is on it still opens for the salesperson; only the note is closed there.
    final closed = lockedReason != null && !on;
    return CartMark(
      shown: filled,
      child: IconButton(
        key: Key('line-note-${line.id}'),
        tooltip: closed ? lockedReason : tooltip,
        icon: const Icon(Icons.edit_note_outlined),
        onPressed: closed ? null : () => _edit(context),
      ),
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
    // from still reads as set, at Rp 0 (the web's `hasBillDiscount`). While the bill discount is
    // closed it reads as empty: the entry is kept but neither shown nor counted.
    final disabled = _billClosed(summary);
    final set = !disabled && _hasBillDiscount(cart.billDiscount);
    final offers = cart.promotionOffers;
    final mark = transactionPromotionMark(offers);
    final showPromo =
        cart.manualPromotions.isNotEmpty ||
        _automaticTransaction(
          cart,
          permissions.canOverridePromotion,
        ).isNotEmpty ||
        _offeredTransaction(cart, offers).isNotEmpty;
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
                // The same dot as a line's buttons: a promotion is on the sale, or one can be
                // added now. The label says which.
                Tooltip(
                  message: switch ((mark.inUse, mark.offer)) {
                    (true, true) => l10n.tillPromoTransactionInUseAvailable,
                    (true, false) => l10n.tillPromoTransactionInUse,
                    (false, true) => l10n.tillPromoTransactionAvailable,
                    (false, false) => l10n.tillPromoTransaction,
                  },
                  child: CartMark(
                    shown: mark.shown,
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

/// The bill discount is closed: every line is held by an exclusive promotion, or a transaction
/// promotion that allows no other discount is on the sale. What the cashier entered stays on the
/// cart, neither shown nor counted, and comes back once the promotion is off (the web's
/// `billClosed`).
bool _billClosed(CartSummary summary) =>
    summary.allLinesExclusive || summary.billLockedBy != null;

/// The notes under the bill discount row, as the web's cart footer has them: why it is closed, or
/// that the flat amount entered was cut to what the lines no exclusive promotion holds come to.
List<(Key, String)> _billDiscountNotes(L10n l10n, CartSummary summary) => [
  if (summary.allLinesExclusive)
    (
      const Key('bill-discount-all-exclusive'),
      l10n.tillBillDiscountAllExclusive,
    )
  else if (summary.billLockedBy case final name?)
    (const Key('bill-discount-locked'), l10n.tillBillDiscountPromoLocked(name)),
  if (summary.billCapped)
    (
      const Key('bill-discount-capped'),
      l10n.tillBillDiscountCapped(formatCurrency(summary.billAmountCap)),
    ),
];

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

/// The transaction promotions not on the sale, for Promo Transaksi: the hand-picked ones are
/// already listed with their own Gunakan / Batalkan.
List<PromotionOffer> _offeredTransaction(
  CartController cart,
  PromotionOffers? offers,
) {
  final manual = {for (final r in cart.manualPromotions) r.id};
  return [
    for (final o in offers?.transaction ?? const <PromotionOffer>[])
      if (o.status != PromotionOfferStatus.applied &&
          !manual.contains(o.promotionId))
        o,
  ];
}

/// The promotions of [line] not on it, for Diskon Baris: the ones on it are listed from the line,
/// with what they take off.
List<PromotionOffer> lineOffers(CartController cart, CartLine line) => [
  for (final o
      in cart.promotionOffers?.lines[line.id] ?? const <PromotionOffer>[])
    if (o.status != PromotionOfferStatus.applied) o,
];

/// What a promotion not in use still needs, in the cashier's words (`offerReason` of
/// `pos-cart-panel.tsx`). A condition on a list of products names them from the cart; anything
/// else (a category, a brand, a product not in the cart) is told as the promotion's items in
/// general. One refused because another does not combine is told for what it would land on: the
/// item ([bill] false) or the bill.
String? promoOfferReason(
  L10n l10n,
  List<CartLine> lines,
  PromotionOffer offer, {
  required bool bill,
}) => switch (offer.reason) {
  null => null,
  PromotionOfferMinQty(:final need, :final have, :final productIds) =>
    l10n.tillPromoReasonMinQty(
      formatSerialCount(need),
      _offerItems(l10n, lines, productIds),
      formatSerialCount(have),
    ),
  PromotionOfferMinAmount(:final need, :final have) =>
    l10n.tillPromoReasonMinAmount(formatCurrency(need), formatCurrency(have)),
  PromotionOfferNotCombinable(:final promotionName) =>
    bill
        ? l10n.tillPromoReasonNotCombinableBill(promotionName)
        : l10n.tillPromoReasonNotCombinable(promotionName),
  PromotionOfferAllNotCombinable() => l10n.tillPromoReasonAllNotCombinable,
  PromotionOfferOtherLine() => l10n.tillPromoReasonOtherLine,
  PromotionOfferNotApplied() => l10n.tillPromoReasonNotApplied,
};

String _offerItems(L10n l10n, List<CartLine> lines, List<String> productIds) {
  final names = {for (final l in lines) l.product.id: l.product.name};
  final found = [for (final id in productIds) names[id]];
  return found.isNotEmpty && found.every((n) => n != null && n.isNotEmpty)
      ? found.join(' / ')
      : l10n.tillPromoReasonItems;
}

/// A promotion not in use, as a row of a promotions list: its name, the condition the cashier
/// checks, and what is still missing. A hand-picked one ([PromotionOfferStatus.available]) has
/// Gunakan; the rest are greyed out with Gunakan closed (`offerRow` of `pos-cart-panel.tsx`).
class PromoOfferRow extends StatelessWidget {
  const PromoOfferRow({
    super.key,
    required this.cart,
    required this.offer,
    required this.bill,
  });

  final CartController cart;
  final PromotionOffer offer;

  /// In Promo Transaksi rather than Diskon Baris: words a refusal for the bill.
  final bool bill;

  @override
  Widget build(BuildContext context) {
    final l10n = L10n.of(context);
    final theme = Theme.of(context).textTheme;
    final pn = context.pn;
    final usable = offer.status == PromotionOfferStatus.available;
    final reason = promoOfferReason(l10n, cart.lines, offer, bill: bill);
    final note = offer.conditionNote;
    final muted = theme.bodySmall!.copyWith(color: pn.inkMuted);
    final key = Key('promo-offer-${offer.promotionId}');
    final label = Text(l10n.tillPromoUse);
    return PromoListRow(
      details: [
        Text(
          offer.name,
          style: theme.titleSmall!.copyWith(color: usable ? null : pn.inkMuted),
        ),
        if (note != null && note.isNotEmpty) Text(note, style: muted),
        if (reason != null) Text(reason, style: muted),
      ],
      actions: [
        if (usable)
          FilledButton(
            key: key,
            onPressed: () =>
                cart.setPromotionPicked(offer.promotionId, picked: true),
            child: label,
          )
        else
          OutlinedButton(key: key, onPressed: null, child: label),
      ],
    );
  }
}

/// One row of a promotions list: what it is on the left, what may be done on the right. On a
/// dialog narrowed by a phone the actions go under the words instead, so two buttons never push
/// the row past the dialog's edge.
class PromoListRow extends StatelessWidget {
  const PromoListRow({super.key, required this.details, required this.actions});

  final List<Widget> details;
  final List<Widget> actions;

  // Below it a name and two buttons ("Ubah", "Batalkan") do not fit on one line.
  static const _stackBelow = 360.0;

  // Filled buttons are 56 tall in the theme (the primary action of a screen); a row's action is
  // not that, so it takes the same 48 as every other tappable thing and a tighter side padding.
  static const _compactAction = ButtonStyle(
    minimumSize: WidgetStatePropertyAll(Size(0, PnTouch.min)),
    padding: WidgetStatePropertyAll(EdgeInsets.symmetric(horizontal: 12)),
  );

  // `merge` keeps the receiver's properties over the argument's, so the compact ones go first.
  static ButtonStyle _compacted(ButtonStyle? base) =>
      _compactAction.merge(base);

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final words = Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: details,
    );
    final buttons = Theme(
      data: theme.copyWith(
        filledButtonTheme: FilledButtonThemeData(
          style: _compacted(theme.filledButtonTheme.style),
        ),
        outlinedButtonTheme: OutlinedButtonThemeData(
          style: _compacted(theme.outlinedButtonTheme.style),
        ),
      ),
      child: Wrap(
        spacing: 8,
        runSpacing: 8,
        alignment: WrapAlignment.end,
        children: actions,
      ),
    );
    return Padding(
      padding: const EdgeInsets.all(12),
      child: LayoutBuilder(
        builder: (context, constraints) =>
            actions.isNotEmpty && constraints.maxWidth < _stackBelow
            ? Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  words,
                  const SizedBox(height: 8),
                  Align(alignment: Alignment.centerRight, child: buttons),
                ],
              )
            : Row(
                // A name alone sits level with the button; a condition or a reason under it makes
                // the words the taller part, and they read from the top.
                crossAxisAlignment: details.length > 1
                    ? CrossAxisAlignment.start
                    : CrossAxisAlignment.center,
                children: [
                  Expanded(child: words),
                  if (actions.isNotEmpty) ...[
                    const SizedBox(width: 12),
                    buttons,
                  ],
                ],
              ),
      ),
    );
  }
}

/// The rows of a promotions list in one bordered, rounded box with a line between them, as the
/// web's `<ul className="divide-y rounded-md border">`. Draws nothing for no rows.
class PromoList extends StatelessWidget {
  const PromoList({super.key, required this.children});

  final List<Widget> children;

  @override
  Widget build(BuildContext context) {
    if (children.isEmpty) return const SizedBox.shrink();
    final line = context.pn.border;
    return DecoratedBox(
      key: const Key('promo-list'),
      decoration: BoxDecoration(
        border: Border.all(color: line),
        borderRadius: BorderRadius.circular(PnRadius.control),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          for (final (i, child) in children.indexed) ...[
            if (i > 0) Divider(height: 1, thickness: 1, color: line),
            child,
          ],
        ],
      ),
    );
  }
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
        final offered = _offeredTransaction(cart, cart.promotionOffers);
        // Where each hand-picked promotion stands. One that cannot take anything off (not reached,
        // or every item holding a promotion it cannot join) is greyed out with the reason, picked
        // or not: Batalkan only shows while it is really on the sale.
        final standing = {
          for (final o
              in cart.promotionOffers?.manual ?? const <PromotionOffer>[])
            o.promotionId: o,
        };
        bool inUse(String id) => switch (standing[id]) {
          final o? => o.status == PromotionOfferStatus.applied,
          null => picked.contains(id),
        };
        Widget row({
          required String title,
          String? subtitle,
          required Widget action,
        }) => PromoListRow(
          details: [
            Text(title, style: theme.titleSmall),
            if (subtitle != null && subtitle.isNotEmpty)
              Text(
                subtitle,
                style: theme.bodySmall!.copyWith(color: pn.inkMuted),
              ),
          ],
          actions: [action],
        );
        return AlertDialog(
          constraints: PnDialog.form,
          title: Text(l10n.tillPromoTransaction),
          content: SizedBox(
            width: PnDialog.width,
            child: SingleChildScrollView(
              child: Column(
                mainAxisSize: MainAxisSize.min,
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    l10n.tillPromoTransactionDesc,
                    style: theme.bodyMedium!.copyWith(color: pn.inkMuted),
                  ),
                  const SizedBox(height: 12),
                  PromoList(
                    children: [
                      for (final promo in cart.manualPromotions)
                        if (standing[promo.id] case final o?
                            when o.status != PromotionOfferStatus.applied &&
                                o.status != PromotionOfferStatus.available)
                          PromoOfferRow(cart: cart, offer: o, bill: true)
                        else
                          row(
                            title: promo.name,
                            subtitle: promo.conditionNote,
                            action: inUse(promo.id)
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
                      // Not in use: greyed out with what is missing.
                      for (final offer in offered)
                        PromoOfferRow(cart: cart, offer: offer, bill: true),
                    ],
                  ),
                ],
              ),
            ),
          ),
          actions: [
            TextButton(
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
    // Worked out as the cart works the saved one out: with some lines held by an exclusive
    // promotion a flat amount is cut to what the other lines come to, and the note says why.
    final resolved = resolveCartBill(summary.figures, draft);
    final preview = resolved.bill.amount;
    final saved = cart.billDiscount;
    final hasSaved = _hasBillDiscount(saved);
    return AlertDialog(
      constraints: PnDialog.form,
      title: Text(l10n.tillBillDiscount),
      content: SizedBox(
        width: PnDialog.width,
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
              )
            else if (!_percent && resolved.capped)
              Padding(
                key: const Key('bill-discount-draft-capped'),
                padding: const EdgeInsets.only(top: 8),
                child: Text(
                  l10n.tillBillDiscountCapped(
                    formatCurrency(summary.billAmountCap),
                  ),
                  style: theme.bodySmall!.copyWith(color: context.pn.inkMuted),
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
