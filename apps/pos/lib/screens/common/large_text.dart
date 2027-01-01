/*
 * Copyright (c) Portalnesia - All Rights Reserved
 * Unauthorized copying of this file, via any medium is strictly prohibited
 * Proprietary and confidential
 * Written by Putu Aditya <aditya@portalnesia.com>
 */

import 'package:flutter/material.dart';
import 'package:pn_ui/src/theme/tokens.dart';

// What keeps a label whole when the tablet's letters are set larger. At the normal size each of
// these draws exactly what the plain widget does.

/// The room a label of several lines keeps from the edge of its button or title bar.
const _edge = 4.0;

/// The words of a button that grows with them. The box around the button has to let it: a least
/// height (`BoxConstraints.minHeight`), not a fixed one.
class ButtonText extends StatelessWidget {
  const ButtonText(this.text, {super.key});

  final String text;

  @override
  Widget build(BuildContext context) => Padding(
    padding: const EdgeInsets.symmetric(vertical: _edge),
    child: Text(text),
  );
}

/// Two buttons sharing a row, or under each other at the full width once the words of either no
/// longer fit in its half.
///
/// [labels] is every label the two can show, so that one that changes while it works does not move
/// the other. [height] is that of the buttons in the row, and the least they have under each other.
class ButtonPair extends StatelessWidget {
  const ButtonPair({
    super.key,
    required this.labels,
    required this.height,
    required this.first,
    required this.second,
  });

  final List<String> labels;
  final double height;
  final Widget first;
  final Widget second;

  static const _gap = 12.0;

  @override
  Widget build(BuildContext context) => LayoutBuilder(
    builder: (context, constraints) {
      final width =
          (constraints.maxWidth - _gap) / 2 - _buttonPadding(context, 24);
      final beside = labels.every(
        (label) => _fits(context, label, width, height: height - 2 * _edge),
      );
      Widget button(Widget child) => ConstrainedBox(
        constraints: BoxConstraints(minHeight: height),
        child: child,
      );
      if (beside) {
        return Row(
          children: [
            Expanded(child: button(first)),
            const SizedBox(width: _gap),
            Expanded(child: button(second)),
          ],
        );
      }
      return Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          button(first),
          const SizedBox(height: _gap),
          button(second),
        ],
      );
    },
  );
}

/// A [SegmentedButton] whose choices go under each other once the words of one no longer fit beside
/// the rest: where Material would break a word in the middle, or make the row so high that the
/// round ends cut into the lines.
class ChoiceButtons<T> extends StatelessWidget {
  const ChoiceButtons({
    super.key,
    required this.choices,
    required this.selected,
    required this.onSelectionChanged,
    this.showSelectedIcon = false,
    this.emptySelectionAllowed = false,
    this.style,
  });

  final Map<T, String> choices;
  final Set<T> selected;
  final ValueChanged<Set<T>>? onSelectionChanged;
  final bool showSelectedIcon;
  final bool emptySelectionAllowed;
  final ButtonStyle? style;

  /// Material's tick and the room around it, at its widest.
  static const _tick = 18.0 + 8 + 4;

  @override
  Widget build(BuildContext context) => LayoutBuilder(
    builder: (context, constraints) {
      final around =
          _buttonPadding(context, 12) + (showSelectedIcon ? _tick : 0);
      final width = constraints.maxWidth / choices.length - around;
      final beside = choices.values.every(
        (label) => _fits(context, label, width, height: PnTouch.min),
      );
      final buttons = SegmentedButton<T>(
        direction: beside ? Axis.horizontal : Axis.vertical,
        showSelectedIcon: showSelectedIcon,
        emptySelectionAllowed: emptySelectionAllowed,
        style: beside ? style : _stacked.merge(style),
        segments: [
          for (final MapEntry(key: value, value: label) in choices.entries)
            ButtonSegment(
              value: value,
              label: beside
                  ? Text(label)
                  : _stackedLabel(
                      context,
                      label,
                      constraints.maxWidth - around,
                    ),
            ),
        ],
        selected: selected,
        onSelectionChanged: onSelectionChanged,
      );
      return beside
          ? buttons
          : SizedBox(width: double.infinity, child: buttons);
    },
  );

  /// Under each other Material gives every choice the width and the height of its words on one
  /// line, past the edge of the screen if need be. So a longer label says what it takes wrapped.
  static Widget _stackedLabel(
    BuildContext context,
    String label,
    double width,
  ) => ConstrainedBox(
    constraints: BoxConstraints(
      maxWidth: width,
      minHeight: _measure(context, label, width).height,
    ),
    child: Text(label, textAlign: TextAlign.center),
  );

  /// A capsule as high as all the choices would cut into the words of the first and the last.
  static final _stacked = ButtonStyle(
    shape: WidgetStatePropertyAll(
      RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(PnRadius.control),
      ),
    ),
  );
}

/// Both sides of a Material button's padding, [side] each at the normal letter size.
double _buttonPadding(BuildContext context, double side) {
  final size = Theme.of(context).textTheme.labelLarge?.fontSize ?? 14;
  return ButtonStyleButton.scaledPadding(
    EdgeInsets.symmetric(horizontal: side),
    EdgeInsets.symmetric(horizontal: side == 24 ? 12 : 8),
    EdgeInsets.symmetric(horizontal: side == 24 ? 6 : 4),
    MediaQuery.textScalerOf(context).scale(size) / 14,
  ).horizontal;
}

/// Whether [label], as a button writes it, goes in [width] without breaking a word, and in
/// [height].
bool _fits(
  BuildContext context,
  String label,
  double width, {
  required double height,
}) {
  if (width == double.infinity) return true;
  final needed = _measure(context, label, width);
  return needed.word <= width && needed.height <= height;
}

/// The longest word of [label] as a button writes it, and how high all of it is in [width].
({double word, double height}) _measure(
  BuildContext context,
  String label,
  double width,
) {
  final painter = TextPainter(
    text: TextSpan(text: label, style: Theme.of(context).textTheme.labelLarge),
    textDirection: Directionality.of(context),
    textScaler: MediaQuery.textScalerOf(context),
  )..layout();
  // Read before wrapping: a word already broken to fit counts as its longest piece.
  final word = painter.minIntrinsicWidth;
  painter.layout(maxWidth: width);
  final height = painter.height;
  painter.dispose();
  return (word: word, height: height);
}
