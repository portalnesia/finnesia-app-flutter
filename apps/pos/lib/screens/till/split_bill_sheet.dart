/*
 * Copyright (c) Portalnesia - All Rights Reserved
 * Unauthorized copying of this file, via any medium is strictly prohibited
 * Proprietary and confidential
 * Written by Putu Aditya <aditya@portalnesia.com>
 */

import 'package:flutter/material.dart';
import 'package:pn_pos/src/format.dart';
import 'package:pn_pos/src/pos_addon.dart';
import 'package:pn_pos/src/pos_cart.dart';
import 'package:pn_pos/src/pos_split.dart';
import 'package:pn_types/src/pos.dart';
import 'package:pn_ui/src/theme/app_theme.dart';
import 'package:pn_ui/src/theme/tokens.dart';
import 'package:pn_ui/src/widgets/money_text.dart';
import 'package:pos/l10n/app_localizations.dart';
import 'package:pos/screens/till/line_qty_picker.dart';
import 'package:pos/screens/till/pos_sheet.dart';

/// Opens the sheet where the cashier picks the menus one customer pays now.
///
/// Resolves to the plan of the part (what is paid, what stays), or null when the sheet was closed
/// without paying. Nothing is changed on the cart here: only a confirmed payment does that.
Future<SplitPlan?> showSplitBillSheet(
  BuildContext context, {
  required List<CartLine> lines,
  required BillDiscount billDiscount,
  POSPreferences? preferences,
  SplitPlan Function(SplitSelection selection)? planner,
  SplitPlan Function(SplitSelection selection, SerialPicks picks)?
  serialPlanner,
}) => showPosSheet<SplitPlan>(
  context,
  heightFactor: 0.85,
  builder: (_) => SplitBillSheet(
    lines: lines,
    billDiscount: billDiscount,
    preferences: preferences,
    planner: planner,
    serialPlanner: serialPlanner,
  ),
);

/// One customer pays for some of the menus and the rest stay in the cart for the next payer.
///
/// Paying everything is not a split, so that choice is refused with a hint instead of silently
/// turning into a normal payment. The figures come from `planSplit`, the same call the till makes
/// when the part is paid, so the share shown is the share sent.
class SplitBillSheet extends StatefulWidget {
  const SplitBillSheet({
    super.key,
    required this.lines,
    required this.billDiscount,
    this.preferences,
    this.planner,
    this.serialPlanner,
  });

  final List<CartLine> lines;
  final BillDiscount billDiscount;
  final POSPreferences? preferences;

  /// Works out the part for a selection; the till's own (`CartController.planPart`) so a promoted
  /// cart is split with its promotions worked out again. Null: `planSplit`, as before.
  final SplitPlan Function(SplitSelection selection)? planner;

  /// Like [planner], and told which IMEIs the cashier ticked as well; wins over it. A till that
  /// sells numbered goods passes this one, or the ticks would not reach the part it pays.
  final SplitPlan Function(SplitSelection selection, SerialPicks picks)?
  serialPlanner;

  @override
  State<SplitBillSheet> createState() => _SplitBillSheetState();
}

class _SplitBillSheetState extends State<SplitBillSheet> {
  // Each opening starts from nothing picked: a leftover pick from the last customer would be paid
  // for by the next one.
  UniquePicks _picked = const UniquePicks();

  SplitSelection get _selection => _picked.selection;

  SplitPlan get _plan {
    final picks = _picked.serialPicks;
    final serialPlanner = widget.serialPlanner;
    if (serialPlanner != null) return serialPlanner(_selection, picks);
    return widget.planner?.call(_selection) ??
        planSplit(
          widget.lines,
          _selection,
          widget.billDiscount,
          preferences: widget.preferences,
          picks: picks,
        );
  }

  void _set(CartLine line, num qty) =>
      setState(() => _picked = _picked.withQty(widget.lines, line, qty));

  void _toggle(CartLine line, String number) =>
      setState(() => _picked = _picked.toggled(widget.lines, line, number));

  @override
  Widget build(BuildContext context) {
    final l10n = L10n.of(context);
    final theme = Theme.of(context).textTheme;
    final pn = context.pn;
    final plan = _plan;
    final canPay = !plan.isEmpty && !plan.isAll;

    return Column(
      children: [
        PosSheetHeader(title: l10n.tillSplitBillTitle),
        Expanded(
          child: ListView(
            padding: const EdgeInsets.symmetric(horizontal: 16),
            children: [
              Padding(
                padding: const EdgeInsets.symmetric(vertical: 12),
                child: Text(
                  l10n.tillSplitBillDesc,
                  style: theme.bodyMedium!.copyWith(color: pn.inkMuted),
                ),
              ),
              // Menus are picked; what they were ordered with goes along.
              for (final line in menuLines(widget.lines))
                LineQtyPicker(
                  keyPrefix: 'split',
                  line: line,
                  addons: addonsOf(widget.lines, line.id),
                  qty: _selection[line.id] ?? 0,
                  onChanged: (qty) => _set(line, qty),
                  pickedSerials: _picked.picks[line.id] ?? const [],
                  onSerialToggle: (number) => _toggle(line, number),
                  serialPickLabel: l10n.splitSerialPick,
                ),
            ],
          ),
        ),
        DecoratedBox(
          decoration: BoxDecoration(
            border: Border(top: BorderSide(color: pn.border)),
          ),
          child: Padding(
            padding: const EdgeInsets.fromLTRB(16, 12, 16, 16),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                _FigureRow(
                  label: l10n.tillSplitBillSubtotal,
                  valueKey: const Key('split-subtotal'),
                  value: formatCurrency(plan.partBase),
                ),
                if (plan.partDiscountAmount > 0)
                  _FigureRow(
                    label: l10n.tillSplitBillDiscountShare,
                    valueKey: const Key('split-discount'),
                    value: '-${formatCurrency(plan.partDiscountAmount)}',
                  ),
                const SizedBox(height: 4),
                Row(
                  children: [
                    Expanded(
                      child: Text(
                        l10n.tillSplitBillTotal,
                        style: theme.titleMedium,
                      ),
                    ),
                    Expanded(
                      flex: 2,
                      child: MoneyText(
                        key: const Key('split-total'),
                        formatCurrency(plan.partTotal),
                        style: theme.headlineSmall,
                      ),
                    ),
                  ],
                ),
                if (plan.isEmpty || plan.isAll)
                  Padding(
                    padding: const EdgeInsets.only(top: 8),
                    child: Text(
                      plan.isAll
                          ? l10n.tillSplitBillAllHint
                          : l10n.tillSplitBillNoneHint,
                      style: theme.bodySmall!.copyWith(color: pn.inkMuted),
                    ),
                  ),
                const SizedBox(height: 12),
                SizedBox(
                  width: double.infinity,
                  height: PnTouch.primary,
                  child: FilledButton(
                    key: const Key('split-pay'),
                    onPressed: canPay
                        ? () => Navigator.of(context).pop(plan)
                        : null,
                    child: Text(l10n.tillSplitBillPay),
                  ),
                ),
              ],
            ),
          ),
        ),
      ],
    );
  }
}

class _FigureRow extends StatelessWidget {
  const _FigureRow({
    required this.label,
    required this.valueKey,
    required this.value,
  });

  final String label;
  final Key valueKey;
  final String value;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context).textTheme;
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 2),
      child: Row(
        children: [
          Expanded(
            child: Text(
              label,
              style: theme.bodyMedium!.copyWith(color: context.pn.inkMuted),
            ),
          ),
          Expanded(
            flex: 2,
            child: MoneyText(key: valueKey, value, style: theme.bodyMedium),
          ),
        ],
      ),
    );
  }
}
