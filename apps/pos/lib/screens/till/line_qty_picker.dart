/*
 * Copyright (c) Portalnesia - All Rights Reserved
 * Unauthorized copying of this file, via any medium is strictly prohibited
 * Proprietary and confidential
 * Written by Putu Aditya <aditya@portalnesia.com>
 */

import 'package:flutter/material.dart';
import 'package:pn_pos/src/format.dart';
import 'package:pn_pos/src/js_compat.dart';
import 'package:pn_pos/src/pos_cart.dart';
import 'package:pn_pos/src/pos_receipt.dart' show cartLineUnitName;
import 'package:pn_pos/src/pos_serial.dart';
import 'package:pn_pos/src/pos_serial_cart.dart';
import 'package:pn_pos/src/pos_split.dart';
import 'package:pn_types/src/pos_serial.dart' show SerialTracking;
import 'package:pn_ui/src/theme/app_theme.dart';
import 'package:pn_ui/src/theme/tokens.dart';
import 'package:pos/l10n/app_localizations.dart';
import 'package:pos/screens/common/serial_warnings.dart' show formatSerialCount;
import 'package:pos/till/menu_options.dart' show menuChoiceText;

/// One cart line with a stepper for how many of its units are picked, and "All".
///
/// Shared by the split-bill sheet and the move-items sheet: both ask the same question of the
/// same lines. What is on top is the name, so a narrow phone has room for both the name and the
/// controls beneath it.
///
/// [keyPrefix] names the keys (`<prefix>-minus-<id>`, `-qty-`, `-plus-`, `-all-`): the two sheets
/// are tested separately and a test must be able to tell them apart.
///
/// A line with IMEIs lists them under the stepper when [onSerialToggle] is given, so the cashier
/// says which phones go ([pickedSerials] are the ticked ones, [serialPickLabel] heads the list).
///
/// A line charged by a worker goes whole (`normalizeSelection`): its stepper goes from none to all,
/// and its IMEIs are not picked one by one.
class LineQtyPicker extends StatelessWidget {
  const LineQtyPicker({
    super.key,
    required this.line,
    required this.qty,
    required this.onChanged,
    required this.keyPrefix,
    this.addons = const [],
    this.pickedSerials = const [],
    this.onSerialToggle,
    this.serialPickLabel,
  });

  final CartLine line;

  /// What the menu was ordered with: it goes where its menu goes, so it is shown, per menu, and
  /// has no stepper of its own.
  final List<CartLine> addons;
  final num qty;
  final ValueChanged<num> onChanged;
  final String keyPrefix;
  final List<String> pickedSerials;
  final ValueChanged<String>? onSerialToggle;
  final String? serialPickLabel;

  @override
  Widget build(BuildContext context) {
    final l10n = L10n.of(context);
    final theme = Theme.of(context).textTheme;
    final pn = context.pn;
    final name = line.product.name;
    final id = line.id;
    final whole = line.charge != null;
    final unit = cartLineUnitName(line);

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
            if (whole)
              Text(
                l10n.chargeSplitWhole,
                style: theme.bodySmall!.copyWith(color: pn.inkMuted),
              ),
            // The price the line is sold at, a customer's or a channel's included.
            Text(
              [formatCurrency(linePrice(line)), ?unit].join(' / '),
              style: theme.bodySmall!.copyWith(color: pn.inkMuted),
            ),
            for (final text in [
              for (final c in line.menuChoices ?? const <CartMenuChoice>[])
                '- ${menuChoiceText(c.name, c.quantity)}',
              for (final a in addons)
                [
                  '+ ${jsNumber(a.addon!.perUnit)}x ${a.product.name}',
                  if (linePrice(a) > 0) formatCurrency(linePrice(a)),
                ].join(', '),
            ])
              Padding(
                padding: const EdgeInsets.only(left: 12),
                child: Text(
                  text,
                  style: theme.bodySmall!.copyWith(color: pn.inkMuted),
                ),
              ),
            Row(
              mainAxisAlignment: MainAxisAlignment.end,
              children: [
                IconButton(
                  key: Key('$keyPrefix-minus-$id'),
                  tooltip: l10n.tillSplitBillDecrease(name),
                  icon: const Icon(Icons.remove),
                  onPressed: qty <= 0
                      ? null
                      : () => onChanged(whole ? 0 : qty - 1),
                ),
                SizedBox(
                  width: 44,
                  child: Column(
                    mainAxisSize: MainAxisSize.min,
                    crossAxisAlignment: CrossAxisAlignment.stretch,
                    children: [
                      Text(
                        formatSerialCount(qty),
                        key: Key('$keyPrefix-qty-$id'),
                        textAlign: TextAlign.center,
                        style: theme.titleMedium,
                      ),
                      // Cut when it is long: the price above names it in full.
                      if (unit != null)
                        Text(
                          unit,
                          key: Key('$keyPrefix-unit-$id'),
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                          textAlign: TextAlign.center,
                          style: theme.bodySmall!.copyWith(color: pn.inkMuted),
                        ),
                    ],
                  ),
                ),
                IconButton(
                  key: Key('$keyPrefix-plus-$id'),
                  tooltip: l10n.tillSplitBillIncrease(name),
                  icon: const Icon(Icons.add),
                  onPressed: qty >= line.qty
                      ? null
                      : () => onChanged(whole ? line.qty : qty + 1),
                ),
                const SizedBox(width: 8),
                Semantics(
                  label: l10n.tillSplitBillSelectAllLabel(name),
                  child: TextButton(
                    key: Key('$keyPrefix-all-$id'),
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
            if (onSerialToggle != null && !whole && lineHasImeis(line))
              _ImeiPicks(
                keyPrefix: keyPrefix,
                line: line,
                picked: pickedSerials,
                label: serialPickLabel,
                onToggle: onSerialToggle!,
              ),
          ],
        ),
      ),
    );
  }
}

/// Whether [line] holds IMEIs the cashier can tick.
bool lineHasImeis(CartLine line) =>
    productTracking(line.product) == SerialTracking.unique &&
    (line.serials?.isNotEmpty ?? false);

/// The IMEIs of one line as toggles. A ticked one is told by a check mark, in words for a screen
/// reader too, not by turning the button into a coloured one.
class _ImeiPicks extends StatelessWidget {
  const _ImeiPicks({
    required this.keyPrefix,
    required this.line,
    required this.picked,
    required this.onToggle,
    this.label,
  });

  final String keyPrefix;
  final CartLine line;
  final List<String> picked;
  final String? label;
  final ValueChanged<String> onToggle;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context).textTheme;
    final pn = context.pn;
    return Padding(
      padding: const EdgeInsets.only(top: 4),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          if (label case final label?)
            Padding(
              padding: const EdgeInsets.only(bottom: 4),
              child: Text(
                label,
                style: theme.bodySmall!.copyWith(color: pn.inkMuted),
              ),
            ),
          Wrap(
            spacing: 8,
            runSpacing: 8,
            children: [
              for (final s in line.serials!)
                _ImeiToggle(
                  buttonKey: Key('$keyPrefix-serial-${line.id}-${s.number}'),
                  number: s.number,
                  on: picked.any((p) => serialKey(p) == serialKey(s.number)),
                  onTap: () => onToggle(s.number),
                ),
            ],
          ),
        ],
      ),
    );
  }
}

class _ImeiToggle extends StatelessWidget {
  const _ImeiToggle({
    required this.buttonKey,
    required this.number,
    required this.on,
    required this.onTap,
  });

  final Key buttonKey;
  final String number;
  final bool on;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) => Semantics(
    selected: on,
    toggled: on,
    child: OutlinedButton.icon(
      key: buttonKey,
      style: OutlinedButton.styleFrom(minimumSize: const Size(0, PnTouch.min)),
      onPressed: onTap,
      icon: Icon(on ? Icons.check_box_outlined : Icons.check_box_outline_blank),
      label: Text(number),
    ),
  );
}

/// The units picked per line, and on a line with IMEIs which IMEIs go with them (Pecah Nota,
/// Pindah barang; `use-unique-picks.ts`). The stepper and the ticks stay in step: fewer units
/// drops the last ticked IMEI, a ticked IMEI adds its unit. A sheet keeps one and starts it empty
/// each time it opens.
class UniquePicks {
  const UniquePicks({this.selection = const {}, this.picks = const {}});

  final SplitSelection selection;

  /// The IMEIs ticked per line id.
  final Map<String, List<String>> picks;

  /// The stepper of [line] moved to [qty].
  UniquePicks withQty(List<CartLine> lines, CartLine line, num qty) {
    final next = normalizeSelection(lines, {...selection, line.id: qty});
    return UniquePicks(
      selection: next,
      picks: lineHasImeis(line)
          ? {
              ...picks,
              line.id: fitUniquePick(
                line,
                next[line.id] ?? 0,
                picks[line.id] ?? const [],
              ),
            }
          : picks,
    );
  }

  /// [number] of [line] ticked or unticked.
  UniquePicks toggled(List<CartLine> lines, CartLine line, String number) {
    final result = toggleUniquePick(
      line,
      selection[line.id] ?? 0,
      picks[line.id] ?? const [],
      number,
    );
    return UniquePicks(
      selection: normalizeSelection(lines, {...selection, line.id: result.qty}),
      picks: {...picks, line.id: result.numbers},
    );
  }

  /// What `splitLines` / `planSplit` take.
  SerialPicks get serialPicks => {
    for (final e in picks.entries) e.key: SerialPick(numbers: e.value),
  };
}
