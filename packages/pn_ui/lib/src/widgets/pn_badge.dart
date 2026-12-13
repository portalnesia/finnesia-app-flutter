/*
 * Copyright (c) Portalnesia - All Rights Reserved
 * Unauthorized copying of this file, via any medium is strictly prohibited
 * Proprietary and confidential
 * Written by Putu Aditya <aditya@portalnesia.com>
 */

import 'package:flutter/material.dart';
import 'package:pn_ui/src/theme/app_theme.dart';
import 'package:pn_ui/src/theme/tokens.dart';

/// A short word in a box: a state or a mark beside a figure. A control radius, not a pill
/// (`DESIGN.md`).
///
/// It stays on one line and cuts a long [text] with an ellipsis, so a badge never pushes the
/// figure next to it onto a second line. Put it in a `Flexible` when the room is shared. The
/// whole text still reaches a screen reader and a long press, through [semanticsLabel].
class PnBadge extends StatelessWidget {
  const PnBadge({super.key, required this.text, this.semanticsLabel});

  final String text;

  /// What a screen reader and the tooltip say. Defaults to [text]; give a fuller sentence when
  /// the word alone does not say what it marks.
  final String? semanticsLabel;

  @override
  Widget build(BuildContext context) {
    final pn = context.pn;
    final label = semanticsLabel ?? text;
    return Tooltip(
      message: label,
      excludeFromSemantics: true,
      child: Semantics(
        label: label,
        excludeSemantics: true,
        child: DecoratedBox(
          decoration: BoxDecoration(
            borderRadius: BorderRadius.circular(PnRadius.control),
            border: Border.all(color: pn.outline),
          ),
          child: Padding(
            padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
            child: Text(
              text,
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
              softWrap: false,
              style: Theme.of(context).textTheme.labelLarge,
            ),
          ),
        ),
      ),
    );
  }
}
