/*
 * Copyright (c) Portalnesia - All Rights Reserved
 * Unauthorized copying of this file, via any medium is strictly prohibited
 * Proprietary and confidential
 * Written by Putu Aditya <aditya@portalnesia.com>
 */

import 'package:flutter/material.dart';
import 'package:pn_pos/src/format.dart';
import 'package:pn_pos/src/pos_addon.dart';
import 'package:pn_pos/src/pos_calculations.dart';
import 'package:pn_pos/src/pos_cart.dart';
import 'package:pn_pos/src/pos_hold.dart';
import 'package:pn_pos/src/pos_split.dart';
import 'package:pn_types/src/pos.dart';
import 'package:pn_ui/src/theme/app_theme.dart';
import 'package:pn_ui/src/theme/tokens.dart';
import 'package:pos/l10n/app_localizations.dart';
import 'package:pos/screens/common/item_count.dart';
import 'package:pos/screens/till/line_qty_picker.dart';
import 'package:pos/screens/till/pos_sheet.dart';

/// What the cashier asked for: which units, and where. Nothing is changed by the sheet itself.
class MoveLinesRequest {
  const MoveLinesRequest({
    required this.selection,
    this.targetId,
    this.newLabel = '',
    this.picks = const {},
  });

  /// Units picked per cart line id.
  final SplitSelection selection;

  /// The held basket to move into, or null for a new one.
  final String? targetId;

  /// The name of the new basket as typed (blank means "call it by the time"). Unused with
  /// [targetId].
  final String newLabel;

  /// The IMEIs the cashier ticked per line, for the lines that move in part; empty when none were.
  final SerialPicks picks;
}

/// Opens the sheet where the cashier picks lines of the cart to move to another held basket of this
/// outlet, or to a new one. Resolves to the request, or null when it was closed.
Future<MoveLinesRequest?> showMoveLinesSheet(
  BuildContext context, {
  required List<CartLine> lines,
  required List<HeldOrder> targets,
  POSPreferences? preferences,
}) => showPosSheet<MoveLinesRequest>(
  context,
  heightFactor: 0.9,
  // A modal sheet does not move for the tablet's keyboard by itself: without this it sits over
  // the new basket's name and the move button.
  builder: (context) => Padding(
    padding: EdgeInsets.only(bottom: MediaQuery.viewInsetsOf(context).bottom),
    child: MoveLinesSheet(
      lines: lines,
      targets: targets,
      preferences: preferences,
    ),
  ),
);

/// Pick units per line (the same picker as the split bill), then where they go.
///
/// Moving every unit is allowed, unlike paying every unit of a split: the cart then ends empty and
/// the sheet says so beforehand.
class MoveLinesSheet extends StatefulWidget {
  const MoveLinesSheet({
    super.key,
    required this.lines,
    required this.targets,
    this.preferences,
  });

  final List<CartLine> lines;
  final List<HeldOrder> targets;
  final POSPreferences? preferences;

  @override
  State<MoveLinesSheet> createState() => _MoveLinesSheetState();
}

class _MoveLinesSheetState extends State<MoveLinesSheet> {
  // Each opening starts from nothing picked, as the split bill does.
  UniquePicks _unique = const UniquePicks();

  SplitSelection get _selection => _unique.selection;

  /// Null is "a new basket".
  String? _targetId;
  final _name = TextEditingController();

  @override
  void dispose() {
    _name.dispose();
    super.dispose();
  }

  num get _picked => normalizeSelection(
    widget.lines,
    _selection,
  ).values.fold<num>(0, (sum, q) => sum + q);

  num get _total => cartItemCount(widget.lines);

  void _set(CartLine line, num qty) =>
      setState(() => _unique = _unique.withQty(widget.lines, line, qty));

  void _toggle(CartLine line, String number) =>
      setState(() => _unique = _unique.toggled(widget.lines, line, number));

  @override
  Widget build(BuildContext context) {
    final l10n = L10n.of(context);
    final theme = Theme.of(context).textTheme;
    final pn = context.pn;
    final picked = _picked;
    final all = picked > 0 && picked == _total;

    return Column(
      children: [
        PosSheetHeader(title: l10n.tillMoveLinesTitle),
        Expanded(
          child: ListView(
            padding: const EdgeInsets.symmetric(horizontal: 16),
            children: [
              Padding(
                padding: const EdgeInsets.symmetric(vertical: 12),
                child: Text(
                  l10n.tillMoveLinesDesc,
                  style: theme.bodyMedium!.copyWith(color: pn.inkMuted),
                ),
              ),
              // Menus are picked; what they were ordered with goes along.
              for (final line in menuLines(widget.lines))
                LineQtyPicker(
                  keyPrefix: 'move',
                  line: line,
                  addons: addonsOf(widget.lines, line.id),
                  qty: _selection[line.id] ?? 0,
                  onChanged: (qty) => _set(line, qty),
                  pickedSerials: _unique.picks[line.id] ?? const [],
                  onSerialToggle: (number) => _toggle(line, number),
                  serialPickLabel: l10n.moveSerialPick,
                ),
              Padding(
                padding: const EdgeInsets.only(top: 16, bottom: 4),
                child: Semantics(
                  header: true,
                  child: Text(
                    l10n.tillMoveLinesTarget,
                    style: theme.titleSmall,
                  ),
                ),
              ),
              _TargetTile(
                tileKey: const Key('move-target-new'),
                selected: _targetId == null,
                title: l10n.tillMoveLinesNewBasket,
                onTap: () => setState(() => _targetId = null),
              ),
              if (_targetId == null)
                Padding(
                  padding: const EdgeInsets.fromLTRB(16, 4, 16, 8),
                  child: TextField(
                    key: const Key('move-new-name'),
                    controller: _name,
                    textCapitalization: TextCapitalization.sentences,
                    textInputAction: TextInputAction.done,
                    decoration: InputDecoration(
                      labelText: l10n.tillMoveLinesNewName,
                      hintText: l10n.tillMoveLinesNewNameHint,
                    ),
                  ),
                ),
              for (final target in widget.targets)
                _TargetTile(
                  tileKey: Key('move-target-${target.id}'),
                  selected: _targetId == target.id,
                  title: target.label,
                  subtitle:
                      '${itemCountText(l10n, cartItemCount(target.lines))}'
                      ' · ${formatCurrency(totalsOfLines(target.lines, preferences: widget.preferences).grandTotal)}',
                  onTap: () => setState(() => _targetId = target.id),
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
                if (picked == 0 || all)
                  Padding(
                    padding: const EdgeInsets.only(bottom: 8),
                    child: Text(
                      all
                          ? l10n.tillMoveLinesAllHint
                          : l10n.tillMoveLinesNoneHint,
                      style: theme.bodySmall!.copyWith(color: pn.inkMuted),
                    ),
                  ),
                SizedBox(
                  width: double.infinity,
                  height: PnTouch.primary,
                  child: FilledButton(
                    key: const Key('move-confirm'),
                    onPressed: picked == 0
                        ? null
                        : () => Navigator.of(context).pop(
                            MoveLinesRequest(
                              selection: normalizeSelection(
                                widget.lines,
                                _selection,
                              ),
                              targetId: _targetId,
                              newLabel: _targetId == null ? _name.text : '',
                              picks: _unique.serialPicks,
                            ),
                          ),
                    child: Text(l10n.tillMoveLinesConfirm),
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

/// One destination: a radio-style row. A plain tile rather than `RadioListTile`, whose group API
/// changed between Flutter releases and which would add nothing to what a tap does here.
class _TargetTile extends StatelessWidget {
  const _TargetTile({
    required this.tileKey,
    required this.selected,
    required this.title,
    required this.onTap,
    this.subtitle,
  });

  final Key tileKey;
  final bool selected;
  final String title;
  final String? subtitle;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return Semantics(
      inMutuallyExclusiveGroup: true,
      checked: selected,
      child: ListTile(
        key: tileKey,
        minTileHeight: PnTouch.min,
        selected: selected,
        leading: Icon(
          selected ? Icons.radio_button_checked : Icons.radio_button_unchecked,
        ),
        title: Text(title),
        subtitle: subtitle == null ? null : Text(subtitle!),
        onTap: onTap,
      ),
    );
  }
}
