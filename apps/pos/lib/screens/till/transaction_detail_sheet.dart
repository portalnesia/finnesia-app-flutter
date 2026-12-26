/*
 * Copyright (c) Portalnesia - All Rights Reserved
 * Unauthorized copying of this file, via any medium is strictly prohibited
 * Proprietary and confidential
 * Written by Putu Aditya <aditya@portalnesia.com>
 */

import 'dart:async';
import 'dart:math';

import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:pn_pos/src/pos_transaction_detail.dart';
import 'package:pn_types/src/pos_promotion.dart';
import 'package:pn_ui/src/theme/app_theme.dart';
import 'package:pn_ui/src/theme/tokens.dart';
import 'package:pos/l10n/app_localizations.dart';
import 'package:pos/screens/till/customer_picker_dialog.dart';
import 'package:pos/screens/till/pos_sheet.dart';
import 'package:pos/screens/till/activity_picker_sheet.dart';
import 'package:pos/screens/till/promotion_permissions.dart';
import 'package:pos/screens/till/sales_picker_sheet.dart';
import 'package:pos/till/activity_items_controller.dart';
import 'package:pos/till/cart_controller.dart';
import 'package:pos/till/sales_picker_controller.dart';
import 'package:pos/till/transaction_detail_controller.dart';
import 'package:pos/till/visit_billing.dart';

/// S8: who the sale is for, and what the floor or the kitchen needs to know about it.
///
/// A sheet from the bottom, not a centred dialog. A browser has no other shape for this; here
/// the cart sits in a column on a wide tablet, and a sheet leaves the basket readable while the
/// cashier fills the detail in. The fields are the same four the checkout payload takes, and so
/// are the rules about them (`plan/ui/README.md` §6).
///
/// The panel is deliberately **not** a form with a Save button. Every field writes to the
/// controller as it is typed, so closing the sheet at any moment keeps what was filled in. A
/// Save button would mean a cashier who typed a table number and tapped outside had lost it.
///
/// The customer is one row, and the list it is chosen from is a dialog of its own
/// (`customer_picker_dialog.dart`): a list drawn here would push every field below it off the
/// screen, more of them with every customer the shop has.
///
/// The sales channel is picked from [cart]'s synced list, so it can be changed offline, and only
/// with `sales.sales_channel.override` in [permissions].
///
/// The bill's salesperson sits under the customer, and only while the add-on is on
/// ([salesOn]): a company that did not buy it must not see the field, and a basket that
/// carries one from a held sale sends none while it is off.
Future<void> showTransactionDetailSheet(
  BuildContext context, {
  required TransactionDetailController controller,
  required CartController cart,
  required PromotionPermissions permissions,
  ValueListenable<bool>? salesOn,
  SalesPickerController? salesPicker,
  ActivityItemsController? visits,
}) => showPosSheet<void>(
  context,
  heightFactor: 0.9,
  // A modal sheet does not move for the tablet's keyboard by itself: without this it sits over
  // the memo being typed and the Done button.
  builder: (context) => Padding(
    padding: EdgeInsets.only(bottom: MediaQuery.viewInsetsOf(context).bottom),
    child: TransactionDetailSheet(
      controller: controller,
      cart: cart,
      permissions: permissions,
      salesOn: salesOn,
      salesPicker: salesPicker,
      visits: visits,
    ),
  ),
);

class TransactionDetailSheet extends StatefulWidget {
  const TransactionDetailSheet({
    super.key,
    required this.controller,
    required this.cart,
    required this.permissions,
    this.salesOn,
    this.salesPicker,
    this.visits,
  });

  final TransactionDetailController controller;

  /// Where the channels come from, and which one the basket is on.
  final CartController cart;
  final PromotionPermissions permissions;

  /// Whether the sales commission add-on is on, as the till last read it. Null or
  /// off: no salesperson field is drawn.
  final ValueListenable<bool>? salesOn;

  /// Where the salesperson is searched. Null: the picker cannot be opened.
  final SalesPickerController? salesPicker;

  /// Today's visits. The field is drawn while the till offers them, and stays while the sale
  /// carries one.
  final ActivityItemsController? visits;

  @override
  State<TransactionDetailSheet> createState() => _TransactionDetailSheetState();
}

class _TransactionDetailSheetState extends State<TransactionDetailSheet> {
  final _memo = TextEditingController();
  final _table = TextEditingController();
  final _queue = TextEditingController();

  @override
  void initState() {
    super.initState();
    final detail = widget.controller.detail;
    _memo.text = detail.customerMemo;
    _table.text = detail.tableNumber;
    _queue.text = detail.queueNumber;
    // Not awaited: the picker draws its own loading state, and a bug it rethrows stays loud.
    widget.controller.open();
  }

  @override
  void dispose() {
    _memo.dispose();
    _table.dispose();
    _queue.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final l10n = L10n.of(context);
    final pn = context.pn;
    final controller = widget.controller;
    final cart = widget.cart;
    final permissions = widget.permissions;

    return ListenableBuilder(
      // The cart too: a sync that brings the channels, or the till's wiring that moves the cart
      // to the channel just picked, redraws the picker while the sheet is open.
      listenable: Listenable.merge([
        controller,
        cart,
        ?permissions.changes,
        ?widget.salesOn,
        ?widget.visits,
      ]),
      builder: (context, _) {
        final detail = controller.detail;
        final picker = salesChannelPicker(
          cart.cartPricing,
          canOverride: permissions.canOverrideSalesChannel,
        );
        return Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            PosSheetHeader(title: l10n.posTransactionDetail),
            Expanded(
              child: ListView(
                padding: const EdgeInsets.fromLTRB(16, 12, 16, 16),
                children: [
                  _SectionLabel(l10n.posCustomer),
                  const SizedBox(height: 8),
                  _CustomerField(
                    detail: detail,
                    onOpen: () => showCustomerPickerDialog(
                      context,
                      controller: controller,
                    ),
                    onClear: () =>
                        controller.pickCustomer(TransactionDetail.empty),
                  ),
                  if (widget.salesOn?.value ?? false) ...[
                    const SizedBox(height: 16),
                    _SectionLabel(l10n.salesPerson),
                    const SizedBox(height: 8),
                    _SalesField(
                      detail: detail,
                      onOpen: widget.salesPicker == null
                          ? null
                          : () => _openSalesPicker(context),
                    ),
                  ],
                  if ((widget.visits?.isOn ?? false) ||
                      detail.activityItemId.isNotEmpty) ...[
                    const SizedBox(height: 16),
                    _SectionLabel(l10n.visit),
                    const SizedBox(height: 8),
                    _VisitField(
                      detail: detail,
                      onOpen: (widget.visits?.isOn ?? false)
                          ? () => chooseVisit(
                              context,
                              visits: widget.visits!,
                              detail: controller,
                              salesOn: widget.salesOn?.value ?? false,
                            )
                          : null,
                      onClear: () =>
                          releaseVisit(cart, controller, detail.activityItemId),
                    ),
                  ],
                  if (picker.show) ...[
                    const SizedBox(height: 16),
                    _SalesChannelField(
                      channels: cart.salesChannels,
                      value: cart.salesChannelId,
                      locked: picker.locked,
                      onChanged: controller.setSalesChannel,
                    ),
                  ],
                  const SizedBox(height: 20),
                  _Field(
                    label: l10n.posCustomerMemo,
                    hint: l10n.posCustomerMemoPlaceholder,
                    controller: _memo,
                    onChanged: controller.setMemo,
                  ),
                  // Only drawn when the outlet asks for them. The value is still carried either
                  // way: the preference decides what is shown, not what the sale may hold.
                  if (controller.showTableNumber) ...[
                    const SizedBox(height: 16),
                    _Field(
                      label: l10n.posTableNumber,
                      hint: l10n.posTableNumberPlaceholder,
                      controller: _table,
                      onChanged: controller.setTableNumber,
                    ),
                  ],
                  if (controller.showQueueNumber) ...[
                    const SizedBox(height: 16),
                    _Field(
                      label: l10n.posQueueNumber,
                      hint:
                          controller.queuePlaceholder ??
                          l10n.posQueueNumberPlaceholder,
                      controller: _queue,
                      onChanged: controller.setQueueNumber,
                    ),
                  ],
                ],
              ),
            ),
            DecoratedBox(
              decoration: BoxDecoration(
                border: Border(top: BorderSide(color: pn.border)),
              ),
              child: Padding(
                padding: const EdgeInsets.all(16),
                child: SizedBox(
                  height: PnTouch.primary,
                  child: FilledButton(
                    key: const Key('detail-done'),
                    onPressed: () => Navigator.of(context).pop(),
                    child: Text(l10n.tillDetailDone),
                  ),
                ),
              ),
            ),
          ],
        );
      },
    );
  }

  Future<void> _openSalesPicker(BuildContext context) async {
    final picker = widget.salesPicker;
    if (picker == null) return;
    final controller = widget.controller;
    final result = await showSalesPickerSheet(
      context,
      picker: picker,
      selectedId: controller.detail.salesId,
    );
    if (!context.mounted) return;
    switch (result) {
      case SalesPicked(:final id, :final name):
        controller.setSales(id, name);
      case SalesCleared():
        controller.setSales(null, null);
      case null:
        break;
    }
  }
}

/// The sheet's title bar, with the way out on it.
///
/// A close button as well as the drag handle and the barrier: the cashier may have opened this by
/// mistake, and one tap should undo that.
class _SectionLabel extends StatelessWidget {
  const _SectionLabel(this.text);

  final String text;

  @override
  Widget build(BuildContext context) =>
      Text(text, style: Theme.of(context).textTheme.labelLarge);
}

/// The customer on the sale as one row that looks like a field and opens the picker.
///
/// Always one row high, whether a customer is attached or not, so nothing under it moves.
class _CustomerField extends StatelessWidget {
  const _CustomerField({
    required this.detail,
    required this.onOpen,
    required this.onClear,
  });

  final TransactionDetail detail;
  final VoidCallback onOpen;
  final VoidCallback onClear;

  @override
  Widget build(BuildContext context) {
    final l10n = L10n.of(context);
    final theme = Theme.of(context).textTheme;
    final pn = context.pn;
    final hasCustomer = detail.customerId.isNotEmpty;
    // A customer whose name is not known yet is not the same as no customer, so an empty name
    // still says a customer is attached. The name fills in as soon as the picker's list has it.
    final name = detail.shownCustomerName ?? '';

    return Material(
      color: pn.surfaceMuted,
      clipBehavior: Clip.antiAlias,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(PnRadius.control),
        side: BorderSide(color: pn.border),
      ),
      child: InkWell(
        key: const Key('customer-field'),
        onTap: onOpen,
        child: ConstrainedBox(
          constraints: const BoxConstraints(minHeight: PnTouch.primary),
          child: Row(
            children: [
              const SizedBox(width: 12),
              Expanded(
                child: Text(
                  hasCustomer
                      ? (name.isEmpty ? l10n.posCustomer : name)
                      : l10n.tillDetailSelectCustomer,
                  style: hasCustomer
                      ? theme.titleSmall
                      : theme.bodyMedium!.copyWith(color: pn.inkMuted),
                ),
              ),
              if (hasCustomer)
                IconButton(
                  key: const Key('customer-clear'),
                  onPressed: onClear,
                  tooltip: l10n.tillDetailClearCustomer,
                  icon: const Icon(Icons.close),
                ),
              Icon(Icons.arrow_drop_down, color: pn.inkMuted),
              const SizedBox(width: 8),
            ],
          ),
        ),
      ),
    );
  }
}

/// The bill's salesperson as one row, the customer field's twin: always one row high,
/// whether one is attached or not, and empty reads "Tanpa Sales", not a blank.
class _SalesField extends StatelessWidget {
  const _SalesField({required this.detail, required this.onOpen});

  final TransactionDetail detail;
  final VoidCallback? onOpen;

  @override
  Widget build(BuildContext context) {
    final l10n = L10n.of(context);
    final theme = Theme.of(context).textTheme;
    final pn = context.pn;
    final hasSales = detail.salesId.isNotEmpty;
    final name = detail.salesName ?? '';

    return Material(
      color: pn.surfaceMuted,
      clipBehavior: Clip.antiAlias,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(PnRadius.control),
        side: BorderSide(color: pn.border),
      ),
      child: InkWell(
        key: const Key('sales-field'),
        onTap: onOpen,
        child: ConstrainedBox(
          constraints: const BoxConstraints(minHeight: PnTouch.primary),
          child: Row(
            children: [
              const SizedBox(width: 12),
              Expanded(
                child: Text(
                  hasSales
                      ? (name.isEmpty ? l10n.salesPerson : name)
                      : l10n.noSalesPerson,
                  style: hasSales
                      ? theme.titleSmall
                      : theme.bodyMedium!.copyWith(color: pn.inkMuted),
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                ),
              ),
              Icon(Icons.arrow_drop_down, color: pn.inkMuted),
              const SizedBox(width: 8),
            ],
          ),
        ),
      ),
    );
  }
}

/// The visit the sale is paid for, the customer field's twin.
class _VisitField extends StatelessWidget {
  const _VisitField({
    required this.detail,
    required this.onOpen,
    required this.onClear,
  });

  final TransactionDetail detail;

  /// Null while the till does not offer visits: the one on the sale can still be taken off.
  final VoidCallback? onOpen;
  final VoidCallback onClear;

  @override
  Widget build(BuildContext context) {
    final l10n = L10n.of(context);
    final theme = Theme.of(context).textTheme;
    final pn = context.pn;
    final chosen = detail.activityItemId.isNotEmpty;

    return Material(
      color: pn.surfaceMuted,
      clipBehavior: Clip.antiAlias,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(PnRadius.control),
        side: BorderSide(color: pn.border),
      ),
      child: InkWell(
        key: const Key('visit-field'),
        onTap: onOpen,
        child: ConstrainedBox(
          constraints: const BoxConstraints(minHeight: PnTouch.primary),
          child: Row(
            children: [
              const SizedBox(width: 12),
              Expanded(
                child: Text(
                  chosen
                      ? (detail.activityItemLabel ?? l10n.visitChosen)
                      : l10n.visitChoose,
                  style: chosen
                      ? theme.titleSmall
                      : theme.bodyMedium!.copyWith(color: pn.inkMuted),
                ),
              ),
              if (chosen)
                IconButton(
                  key: const Key('visit-clear'),
                  onPressed: onClear,
                  tooltip: l10n.visitRemove,
                  icon: const Icon(Icons.close),
                ),
              if (onOpen != null)
                Icon(Icons.arrow_drop_down, color: pn.inkMuted),
              const SizedBox(width: 8),
            ],
          ),
        ),
      ),
    );
  }
}

/// The basket's sales channel, as a dropdown over the synced list: the cashier can change it
/// offline. Locked, it still says which channel the sale is on and why it cannot be changed.
class _SalesChannelField extends StatelessWidget {
  const _SalesChannelField({
    required this.channels,
    required this.value,
    required this.locked,
    required this.onChanged,
  });

  final List<POSSalesChannelItem> channels;

  /// The effective channel. One no longer in [channels] (deleted since a held basket took it) is
  /// shown as no value: a value outside the items trips the dropdown's assert.
  final String value;
  final bool locked;
  final ValueChanged<String> onChanged;

  @override
  Widget build(BuildContext context) {
    final l10n = L10n.of(context);
    final known = channels.any((c) => c.id == value);
    final shown = known ? value : null;
    return KeyedSubtree(
      key: const Key('sales-channel-field'),
      child: _dropdown(l10n, shown),
    );
  }

  Widget _dropdown(L10n l10n, String? shown) {
    return DropdownButtonFormField<String>(
      // Keyed by the value: the field keeps its first value otherwise, and a channel set from
      // outside (a held basket resumed) would not show.
      key: ValueKey(shown),
      initialValue: shown,
      isExpanded: true,
      decoration: InputDecoration(
        labelText: l10n.tillDetailSalesChannel,
        helperText: locked ? l10n.tillDetailSalesChannelLocked : null,
        helperMaxLines: 3,
      ),
      items: [
        for (final c in channels)
          DropdownMenuItem(
            value: c.id,
            child: Text(c.name, maxLines: 1, overflow: TextOverflow.ellipsis),
          ),
      ],
      onChanged: locked
          ? null
          : (id) {
              if (id != null) onChanged(id);
            },
    );
  }
}

/// One labelled field. The tablet's own keyboard is what opens here: these are names and numbers
/// a cashier reads off a slip, not an amount they count out, so the keypad-in-the-screen the
/// payment screen uses would be the wrong tool.
class _Field extends StatelessWidget {
  const _Field({
    required this.label,
    required this.hint,
    required this.controller,
    required this.onChanged,
  });

  final String label;
  final String hint;
  final TextEditingController controller;
  final ValueChanged<String> onChanged;

  @override
  Widget build(BuildContext context) => TextField(
    controller: controller,
    decoration: InputDecoration(labelText: label, hintText: hint),
    onChanged: onChanged,
  );
}

/// The customer on the sale, or an invitation to add one, as one tappable row.
///
/// Always the same height whether or not anything is filled in, which is the point of keeping the
/// detail out of the basket: the cashier can see that a customer is attached without four fields
/// pushing the goods off the screen (`cart-panel.tsx`).
class TransactionDetailRow extends StatelessWidget {
  const TransactionDetailRow({
    super.key,
    required this.detail,
    required this.isDefaultCustomer,
    required this.onOpen,
    this.showTableNumber = false,
    this.showQueueNumber = false,
    this.salesOn,
  });

  final TransactionDetail detail;

  /// Whether the sales commission add-on is on. While it is off the row names no
  /// salesperson even when the basket carries one (a held sale): checkout sends none
  /// then, so the row naming one would promise a commission that is not booked.
  final ValueListenable<bool>? salesOn;

  /// What the outlet asks for, from `POSPreferences`. A field that is asked for and still empty
  /// is drawn as an empty slot, so the cashier can see where it goes; without this the row named
  /// only what was filled in and gave no hint that a table number existed at all.
  final bool showTableNumber;
  final bool showQueueNumber;

  /// Whether the customer on the sale is the company's nominated walk-in. The note is folded into
  /// its parentheses for that one, and stands on its own row for any other
  /// (`TransactionDetail.summaryTexts`).
  final bool isDefaultCustomer;

  final VoidCallback onOpen;

  @override
  Widget build(BuildContext context) {
    final l10n = L10n.of(context);
    final theme = Theme.of(context).textTheme;
    final pn = context.pn;
    final shown = detail.summaryTexts(isDefaultCustomer: isDefaultCustomer);

    final ink = theme.bodyMedium!.copyWith(color: pn.ink);
    // Asked for by the outlet and still empty: drawn muted in the field's own place, since it says
    // where something goes, not that something is there.
    final muted = theme.bodyMedium!.copyWith(color: pn.inkMuted);
    final table = detail.shownTableNumber;
    final queue = detail.shownQueueNumber;
    final customer = shown.customer;
    final memo = shown.memo;
    final pieces = <_SummaryPiece>[
      if (customer != null)
        _SummaryPiece.cut(
          l10n.tillDetailCustomer(
            customer.isEmpty ? l10n.posCustomer : customer,
          ),
          ink,
        ),
      if (table != null)
        _SummaryPiece.whole(l10n.tillDetailTable(table), ink)
      else if (showTableNumber)
        _SummaryPiece.whole(l10n.tillDetailTable('-'), muted),
      if (queue != null)
        _SummaryPiece.whole(l10n.tillDetailQueue(queue), ink)
      else if (showQueueNumber)
        _SummaryPiece.whole(l10n.tillDetailQueue('-'), muted),
      if (memo != null) _SummaryPiece.cut(l10n.tillDetailMemo(memo), ink),
    ];
    final full = pieces.map((p) => p.text).join(_summarySeparator);
    // The bill's salesperson stands on its own line under the summary: a second piece
    // on the one line would squeeze the customer out long before it said who is booked.
    final salesShown = (salesOn?.value ?? false) && detail.salesId.isNotEmpty
        ? (detail.salesName ?? '')
        : null;

    return Material(
      color: pn.surface,
      child: InkWell(
        key: const Key('transaction-detail-row'),
        onTap: onOpen,
        child: ConstrainedBox(
          constraints: const BoxConstraints(minHeight: PnTouch.min),
          child: Padding(
            padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  children: [
                    Expanded(
                      child: pieces.isEmpty
                          ? Text(l10n.tillDetailAdd, style: muted)
                          // The whole text for a screen reader and a long press, as the web's
                          // `title`: what is cut on screen is still there to be read.
                          : Tooltip(
                              message: full,
                              excludeFromSemantics: true,
                              child: Semantics(
                                label: full,
                                excludeSemantics: true,
                                child: LayoutBuilder(
                                  builder: (context, box) => _SummaryLine(
                                    pieces: pieces,
                                    width: box.maxWidth,
                                    separatorStyle: ink,
                                  ),
                                ),
                              ),
                            ),
                    ),
                    Icon(Icons.chevron_right, size: 20, color: pn.inkMuted),
                  ],
                ),
                if (salesShown != null)
                  Padding(
                    key: const Key('detail-sales-row'),
                    padding: const EdgeInsets.only(top: 2),
                    child: Text(
                      l10n.detailSales(
                        salesShown.isEmpty ? l10n.salesPerson : salesShown,
                      ),
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: muted,
                    ),
                  ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

const _summarySeparator = '  ·  ';

/// How the summary row shares the room left once Meja, Antrian and the separators are placed:
/// the note gives way first, then the customer. Widths in logical pixels.
///
/// The counterpart of the web row, where the note shrinks a hundred times faster than the customer
/// (`shrink-[100]`) and Meja and Antrian do not shrink at all.
({double customer, double memo}) summaryRowWidths({
  required double available,
  required double customer,
  required double memo,
}) {
  final room = max(0.0, available);
  if (customer + memo <= room) return (customer: customer, memo: memo);
  final memoRoom = max(0.0, room - customer);
  return (
    customer: memoRoom == 0 ? min(customer, room) : customer,
    memo: memoRoom,
  );
}

enum _SummaryKind { cut, whole }

/// One part of the summary row: the customer and the note may be cut, Meja and Antrian may not.
final class _SummaryPiece {
  const _SummaryPiece.cut(this.text, this.style) : kind = _SummaryKind.cut;
  const _SummaryPiece.whole(this.text, this.style) : kind = _SummaryKind.whole;

  final String text;
  final TextStyle style;
  final _SummaryKind kind;
}

/// The summary row's parts on one line, measured with the text scale in force so the parts that
/// must stay whole are placed first and the customer and the note share what is left.
class _SummaryLine extends StatelessWidget {
  const _SummaryLine({
    required this.pieces,
    required this.width,
    required this.separatorStyle,
  });

  /// In order: the customer (if any), Meja and Antrian, the note (if any).
  final List<_SummaryPiece> pieces;
  final double width;
  final TextStyle separatorStyle;

  /// The customer or the note cut shorter than this would read as a lone ellipsis.
  static const _shortestCut = 24.0;

  @override
  Widget build(BuildContext context) {
    final scaler = MediaQuery.textScalerOf(context);
    final direction = Directionality.of(context);
    double measure(String text, TextStyle style) {
      final painter = TextPainter(
        text: TextSpan(text: text, style: style),
        textDirection: direction,
        textScaler: scaler,
        maxLines: 1,
      )..layout();
      final w = painter.width;
      painter.dispose();
      return w;
    }

    final separator = measure(_summarySeparator, separatorStyle);
    final natural = [for (final p in pieces) measure(p.text, p.style)];
    // The customer can only be the first part and the note only the last (`build` above).
    final hasCustomer = pieces.first.kind == _SummaryKind.cut;
    final hasMemo = pieces.length > 1 && pieces.last.kind == _SummaryKind.cut;
    var whole = separator * (pieces.length - 1);
    for (final (i, p) in pieces.indexed) {
      if (p.kind == _SummaryKind.whole) whole += natural[i];
    }
    // One pixel of slack: a part measured to exactly its room must not wrap on rounding.
    final shares = summaryRowWidths(
      available: width - whole - 1,
      customer: hasCustomer ? natural.first : 0,
      memo: hasMemo ? natural.last : 0,
    );
    // Meja and Antrian alone wider than the row: only on a screen far narrower than any till, or
    // at a text size far beyond 1.3. They are then one line cut at its end, because a striped
    // overflow hides more than an ellipsis does.
    if (width - whole - 1 < 0) return _squeezed();

    final shown = <Widget>[];
    for (final (i, p) in pieces.indexed) {
      final isMemo = hasMemo && i == pieces.length - 1;
      if (p.kind == _SummaryKind.whole) {
        shown.add(_text(p));
        continue;
      }
      final room = isMemo ? shares.memo : shares.customer;
      if (room < _shortestCut) continue;
      shown.add(
        room >= natural[i] ? _text(p) : SizedBox(width: room, child: _text(p)),
      );
    }
    return Row(
      children: [
        for (final (i, part) in shown.indexed) ...[
          if (i > 0) Text(_summarySeparator, style: separatorStyle),
          part,
        ],
      ],
    );
  }

  /// Meja and Antrian only, as one line with an ellipsis at its end.
  Widget _squeezed() {
    final whole = pieces.where((p) => p.kind == _SummaryKind.whole);
    return Text.rich(
      TextSpan(
        children: [
          for (final (i, p) in whole.indexed) ...[
            if (i > 0) TextSpan(text: _summarySeparator, style: separatorStyle),
            TextSpan(text: p.text, style: p.style),
          ],
        ],
      ),
      maxLines: 1,
      softWrap: false,
      overflow: TextOverflow.ellipsis,
    );
  }

  /// One part on one line, ending in an ellipsis wherever it is given less than its width.
  Widget _text(_SummaryPiece piece) => Text(
    piece.text,
    style: piece.style,
    maxLines: 1,
    softWrap: false,
    overflow: TextOverflow.ellipsis,
  );
}
