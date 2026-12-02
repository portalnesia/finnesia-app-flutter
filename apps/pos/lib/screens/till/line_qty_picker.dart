/*
 * Copyright (c) Portalnesia - All Rights Reserved
 * Unauthorized copying of this file, via any medium is strictly prohibited
 * Proprietary and confidential
 * Written by Putu Aditya <aditya@portalnesia.com>
 */

import 'package:flutter/material.dart';
import 'package:pn_pos/src/format.dart';
import 'package:pn_pos/src/pos_cart.dart';
import 'package:pn_ui/src/theme/app_theme.dart';
import 'package:pn_ui/src/theme/tokens.dart';
import 'package:pos/l10n/app_localizations.dart';

/// One cart line with a stepper for how many of its units are picked, and "All".
///
/// Shared by the split-bill sheet and the move-items sheet: both ask the same question of the
/// same lines. What is on top is the name, so a narrow phone has room for both the name and the
/// controls beneath it.
///
/// [keyPrefix] names the keys (`<prefix>-minus-<id>`, `-qty-`, `-plus-`, `-all-`): the two sheets
/// are tested separately and a test must be able to tell them apart.
class LineQtyPicker extends StatelessWidget {
  const LineQtyPicker({
    super.key,
    required this.line,
    required this.qty,
    required this.onChanged,
    required this.keyPrefix,
  });

  final CartLine line;
  final num qty;
  final ValueChanged<num> onChanged;
  final String keyPrefix;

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
                  key: Key('$keyPrefix-minus-$id'),
                  tooltip: l10n.tillSplitBillDecrease(name),
                  icon: const Icon(Icons.remove),
                  onPressed: qty <= 0 ? null : () => onChanged(qty - 1),
                ),
                SizedBox(
                  width: 44,
                  child: Text(
                    '$qty',
                    key: Key('$keyPrefix-qty-$id'),
                    textAlign: TextAlign.center,
                    style: theme.titleMedium,
                  ),
                ),
                IconButton(
                  key: Key('$keyPrefix-plus-$id'),
                  tooltip: l10n.tillSplitBillIncrease(name),
                  icon: const Icon(Icons.add),
                  onPressed: qty >= line.qty ? null : () => onChanged(qty + 1),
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
          ],
        ),
      ),
    );
  }
}
