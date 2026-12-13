/*
 * Copyright (c) Portalnesia - All Rights Reserved
 * Unauthorized copying of this file, via any medium is strictly prohibited
 * Proprietary and confidential
 * Written by Putu Aditya <aditya@portalnesia.com>
 */

import 'package:flutter/material.dart';
import 'package:pn_ui/src/theme/app_theme.dart';
import 'package:pn_ui/src/theme/tokens.dart';

/// The till's one piece of chrome: the way out to the Menu.
///
/// Ported from the first control of `till-bar.tsx`, which is a bar of its own and not the status
/// strip. The two say different things: the status strip is *facts* — who is signed in, which
/// shift, which outlet (`README.md` §3.2, R3 caps it at four) — and this is a *way out of the
/// screen*. Putting a button in the strip would make it a navigation bar with a quota, which is
/// the one thing R3 says it must not become.
///
/// **Always present, including while the shift gate is up.** The source is explicit about why:
/// a cashier who cannot sell yet still has to be able to change the language or sign out. A
/// tablet whose cashier left without signing out has no other way back to the login screen.
///
/// **Icon and word, in ink.** Both halves matter and they are there for different reasons:
///
/// - The icon is the affordance a cashier recognises without reading, and the word says where it
///   goes. The source does the same (`till-bar.tsx`).
/// - The **colour** is the part that had to be fixed. `TextButton` takes its foreground from
///   `colorScheme.primary`, and this theme puts the accent there, so the button was drawn in
///   amber: the accent is the one primary action per screen (R-29), and on the till that is Pay.
///   A navigation control wearing it competes with the button that takes money, and it is what
///   made the bar read as a web header rather than as part of the app. It is ink now.
class TillBar extends StatelessWidget {
  const TillBar({
    super.key,
    required this.label,
    required this.onOpen,
    this.trailingLabel,
    this.trailingIcon,
    this.onTrailing,
    this.refreshLabel,
    this.onRefresh,
    this.isRefreshing = false,
  });

  /// The refresh of the till's data, just before the shift detail: an icon only, since it sits
  /// beside a labelled action and the label is its tooltip and its screen-reader name. Drawn
  /// only when [refreshLabel] is given.
  final String? refreshLabel;

  /// Null draws the icon disabled.
  final VoidCallback? onRefresh;

  /// The data is being read: the icon turns (unless the device asks for less motion) and takes
  /// no tap, so one refresh cannot be started twice.
  final bool isRefreshing;

  /// Already in the cashier's language. `pn_ui` never reads a translation itself
  /// (`style.md` §7.1), and this widget is prop-driven for that reason.
  final String label;

  final VoidCallback onOpen;

  /// A second way out, at the far end of the row: the shift detail. Drawn only when all three
  /// are given.
  final String? trailingLabel;
  final IconData? trailingIcon;
  final VoidCallback? onTrailing;

  @override
  Widget build(BuildContext context) {
    final pn = context.pn;
    final trailingLabel = this.trailingLabel;
    final trailingIcon = this.trailingIcon;
    final onTrailing = this.onTrailing;

    return Material(
      color: pn.background,
      child: SizedBox(
        height: PnTouch.primary,
        child: Row(
          children: [
            const SizedBox(width: 4),
            _action(context, Icons.menu, label, onOpen),
            const Spacer(),
            if (refreshLabel case final label?) ...[
              _refresh(context, label),
              const SizedBox(width: 4),
            ],
            if (trailingLabel != null &&
                trailingIcon != null &&
                onTrailing != null) ...[
              _action(context, trailingIcon, trailingLabel, onTrailing),
              const SizedBox(width: 4),
            ],
          ],
        ),
      ),
    );
  }

  /// The refresh icon, in ink like the others: a way to act on the screen, not the screen's one
  /// primary action.
  ///
  /// Named through [Semantics] and not only the tooltip: a tooltip is read as a hint, and the
  /// icon alone says nothing.
  Widget _refresh(BuildContext context, String label) {
    final onPressed = isRefreshing ? null : onRefresh;
    return Tooltip(
      message: label,
      child: Semantics(
        button: true,
        enabled: onPressed != null,
        label: label,
        onTap: onPressed,
        excludeSemantics: true,
        child: IconButton(
          onPressed: onPressed,
          icon: _Turning(
            turning: isRefreshing,
            child: const Icon(Icons.refresh),
          ),
          style: IconButton.styleFrom(
            foregroundColor: context.pn.ink,
            minimumSize: const Size.square(PnTouch.min),
            shape: RoundedRectangleBorder(
              borderRadius: BorderRadius.circular(PnRadius.control),
            ),
          ),
        ),
      ),
    );
  }

  /// The word and the icon in landscape; the icon alone in portrait, where two words would crowd a
  /// narrow row. The word is still there as the tooltip, which is also what a screen reader reads.
  Widget _action(
    BuildContext context,
    IconData icon,
    String text,
    VoidCallback onPressed,
  ) {
    final shape = RoundedRectangleBorder(
      borderRadius: BorderRadius.circular(PnRadius.control),
    );
    // Ink, not `colorScheme.primary`: the theme puts the accent there, and the accent belongs to
    // Pay.
    final ink = context.pn.ink;

    if (MediaQuery.orientationOf(context) == Orientation.portrait) {
      return IconButton(
        onPressed: onPressed,
        tooltip: text,
        icon: Icon(icon),
        style: IconButton.styleFrom(
          foregroundColor: ink,
          minimumSize: const Size.square(PnTouch.min),
          shape: shape,
        ),
      );
    }
    return TextButton.icon(
      onPressed: onPressed,
      icon: Icon(icon),
      label: Text(text),
      style: TextButton.styleFrom(
        foregroundColor: ink,
        // The whole height of the bar is the target, not just the glyph and the word.
        minimumSize: const Size(0, PnTouch.min),
        padding: const EdgeInsets.symmetric(horizontal: 16),
        textStyle: Theme.of(context).textTheme.titleSmall,
        shape: shape,
      ),
    );
  }
}

/// [child] turning once a second while [turning], and still otherwise. A device that asks for
/// less motion gets it still: the disabled button already says a refresh is under way.
class _Turning extends StatefulWidget {
  const _Turning({required this.turning, required this.child});

  final bool turning;
  final Widget child;

  @override
  State<_Turning> createState() => _TurningState();
}

class _TurningState extends State<_Turning>
    with SingleTickerProviderStateMixin {
  late final _controller = AnimationController(
    vsync: this,
    duration: const Duration(seconds: 1),
  );

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    _follow();
  }

  @override
  void didUpdateWidget(_Turning oldWidget) {
    super.didUpdateWidget(oldWidget);
    _follow();
  }

  void _follow() {
    final still = MediaQuery.maybeDisableAnimationsOf(context) ?? false;
    if (widget.turning && !still) {
      if (!_controller.isAnimating) _controller.repeat();
    } else {
      _controller
        ..stop()
        ..value = 0;
    }
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) =>
      RotationTransition(turns: _controller, child: widget.child);
}
