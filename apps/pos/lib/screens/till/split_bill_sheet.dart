/*
 * Copyright (c) Portalnesia - All Rights Reserved
 * Unauthorized copying of this file, via any medium is strictly prohibited
 * Proprietary and confidential
 * Written by Putu Aditya <aditya@portalnesia.com>
 */

import 'package:flutter/material.dart';
import 'package:pn_pos/src/format.dart';
import 'package:pn_pos/src/pos_cart.dart';
import 'package:pn_pos/src/pos_split.dart';
import 'package:pn_types/src/pos.dart';
import 'package:pn_ui/src/theme/app_theme.dart';
import 'package:pn_ui/src/theme/tokens.dart';
import 'package:pn_ui/src/widgets/money_text.dart';
import 'package:pos/l10n/app_localizations.dart';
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
}) => showPosSheet<SplitPlan>(
  context,
  heightFactor: 0.85,
  builder: (_) => SplitBillSheet(
    lines: lines,
    billDiscount: billDiscount,
    preferences: preferences,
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
  });

  final List<CartLine> lines;
  final BillDiscount billDiscount;
  final POSPreferences? preferences;

  @override
  State<SplitBillSheet> createState() => _SplitBillSheetState();
}

class _SplitBillSheetState extends State<SplitBillSheet> {
  // Each opening starts from nothing picked: a leftover pick from the last customer would be paid
  // for by the next one.
  SplitSelection _selection = const {};

  SplitPlan get _plan => planSplit(
    widget.lines,
    _selection,
    widget.billDiscount,
    preferences: widget.preferences,
  );

  void _set(CartLine line, num qty) => setState(() {
    _selection = normalizeSelection(widget.lines, {
      ..._selection,
      line.id: qty,
    });
  });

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
              for (final line in widget.lines)
                _SplitRow(
                  line: line,
                  qty: _selection[line.id] ?? 0,
                  onChanged: (qty) => _set(line, qty),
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

/// One line: what it is on top, the stepper and "All" beneath, so a narrow phone has room for
/// both the name and the controls.
class _SplitRow extends StatelessWidget {
  const _SplitRow({
    required this.line,
    required this.qty,
    required this.onChanged,
  });

  final CartLine line;
  final num qty;
  final ValueChanged<num> onChanged;

  @override
  Widget build(BuildContext context) {
    final l10n = L10n.of(context);
    final theme = Theme.of(context).textTheme;
    final pn = context.pn;
    final name = line.product.name;
    final id = line.id;

    return DecoratedBox(
      decoration: BoxDecoration(
        border: Border(bottom: BorderSide(color: pn.border)),
      ),
      child: Padding(
        padding: const EdgeInsets.symmetric(vertical: 8),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(name, style: theme.titleSmall),
            if (line.note != null)
              Text(
                '${l10n.posNote}: ${line.note}',
                maxLines: 2,
                overflow: TextOverflow.ellipsis,
                style: theme.bodySmall!.copyWith(color: pn.inkMuted),
              ),
            Text(
              formatCurrency(line.product.sellPrice ?? 0),
              style: theme.bodySmall!.copyWith(color: pn.inkMuted),
            ),
            Row(
              mainAxisAlignment: MainAxisAlignment.end,
              children: [
                IconButton(
                  key: Key('split-minus-$id'),
                  tooltip: l10n.tillSplitBillDecrease(name),
                  icon: const Icon(Icons.remove),
                  onPressed: qty <= 0 ? null : () => onChanged(qty - 1),
                ),
                SizedBox(
                  width: 44,
                  child: Text(
                    '$qty',
                    key: Key('split-qty-$id'),
                    textAlign: TextAlign.center,
                    style: theme.titleMedium,
                  ),
                ),
                IconButton(
                  key: Key('split-plus-$id'),
                  tooltip: l10n.tillSplitBillIncrease(name),
                  icon: const Icon(Icons.add),
                  onPressed: qty >= line.qty ? null : () => onChanged(qty + 1),
                ),
                const SizedBox(width: 8),
                Semantics(
                  label: l10n.tillSplitBillSelectAllLabel(name),
                  child: TextButton(
                    key: Key('split-all-$id'),
                    style: TextButton.styleFrom(
                      minimumSize: const Size(0, PnTouch.min),
                    ),
                    onPressed: qty >= line.qty
                        ? null
                        : () => onChanged(line.qty),
                    child: Text(l10n.tillSplitBillSelectAll),
                  ),
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }
}
