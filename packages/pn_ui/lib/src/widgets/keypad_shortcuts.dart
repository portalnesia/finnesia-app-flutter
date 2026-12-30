/*
 * Copyright (c) Portalnesia - All Rights Reserved
 * Unauthorized copying of this file, via any medium is strictly prohibited
 * Proprietary and confidential
 * Written by Putu Aditya <aditya@portalnesia.com>
 */

import 'package:flutter/widgets.dart';
import 'package:flutter/services.dart';
import 'package:pn_ui/src/input/key_trap.dart';
import 'package:pn_ui/src/input/scan_pace.dart';

/// Lets the physical keyboard drive an amount the way [Keypad] does: digits from the number row
/// and the numpad, Backspace, and Enter to submit.
///
/// It takes focus when it appears, so a cashier with a keyboard can type without tapping first.
///
/// A barcode scanner is a keyboard too. A digit counts at once, because only the pace of the ones
/// after it tells a scan from a hand; once it is a scan the amount goes back to what it was, and
/// the Enter that ends the code presses nothing on the screen.
class KeypadShortcuts extends StatefulWidget {
  const KeypadShortcuts({
    super.key,
    required this.onDigit,
    required this.onBackspace,
    required this.snapshot,
    required this.child,
    this.onSubmit,
  });

  final ValueChanged<String> onDigit;
  final VoidCallback onBackspace;
  final VoidCallback? onSubmit;

  /// Notes the amount before a key that may start a scan, and returns what puts it back. Deleting
  /// the digits again would not: a first digit replaces the amount, and one too many is dropped.
  final VoidCallback Function() snapshot;
  final Widget child;

  @override
  State<KeypadShortcuts> createState() => _KeypadShortcutsState();
}

class _KeypadShortcutsState extends State<KeypadShortcuts> {
  // The number row and the numpad both type digits.
  static final _digits = {
    LogicalKeyboardKey.digit0: '0',
    LogicalKeyboardKey.digit1: '1',
    LogicalKeyboardKey.digit2: '2',
    LogicalKeyboardKey.digit3: '3',
    LogicalKeyboardKey.digit4: '4',
    LogicalKeyboardKey.digit5: '5',
    LogicalKeyboardKey.digit6: '6',
    LogicalKeyboardKey.digit7: '7',
    LogicalKeyboardKey.digit8: '8',
    LogicalKeyboardKey.digit9: '9',
    LogicalKeyboardKey.numpad0: '0',
    LogicalKeyboardKey.numpad1: '1',
    LogicalKeyboardKey.numpad2: '2',
    LogicalKeyboardKey.numpad3: '3',
    LogicalKeyboardKey.numpad4: '4',
    LogicalKeyboardKey.numpad5: '5',
    LogicalKeyboardKey.numpad6: '6',
    LogicalKeyboardKey.numpad7: '7',
    LogicalKeyboardKey.numpad8: '8',
    LogicalKeyboardKey.numpad9: '9',
  };

  late final KeyTrap _trap;
  late final ScanPace _typed = ScanPace(() => _end(_typed.last + scanIdle));
  VoidCallback? _putBack;
  ModalRoute<Object?>? _route;

  /// When the last scan ended, on the keyboard's clock.
  Duration? _scanEnded;

  @override
  void initState() {
    super.initState();
    // Not the focus node below: a scan ends on whatever button has focus.
    _trap = KeyTrap(_beforeAll);
  }

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    _route = ModalRoute.of(context);
  }

  @override
  void dispose() {
    _trap.dispose();
    _typed.take();
    super.dispose();
  }

  /// Ends what was typed so far, and puts the amount back when it was a scan. Answers whether it
  /// was.
  bool _end(Duration at) {
    final isScan = _typed.isScan;
    _typed.take();
    if (isScan) {
      _putBack?.call();
      _scanEnded = at;
    }
    _putBack = null;
    return isScan;
  }

  bool _beforeAll(KeyEvent event) {
    final at = event.timeStamp;
    if (!(_route?.isCurrent ?? true) || isTypingInAField()) {
      _end(at);
      return false;
    }
    if (isEnterKey(event) || event.logicalKey == LogicalKeyboardKey.tab) {
      final ended = _scanEnded;
      return _end(at) || (ended != null && at - ended < lateScanEnding);
    }
    if (event.logicalKey == LogicalKeyboardKey.backspace ||
        event is KeyRepeatEvent) {
      _end(at);
      return false;
    }
    final char = typedCharacter(event);
    if (char == null) return false;
    // A space in a code would press the focused button; a space by itself is meant to.
    final isInCode = !_typed.isEmpty;
    if (!isInCode) _putBack = widget.snapshot();
    _typed.add(char, at);
    return char == ' ' && isInCode;
  }

  KeyEventResult _onKey(FocusNode node, KeyEvent event) {
    if (event is KeyUpEvent) return KeyEventResult.ignored;
    // A text field on the same screen (a memo) owns its keys: digits there are text.
    if (isTypingInAField() || _isShortcut()) return KeyEventResult.ignored;

    final key = event.logicalKey;
    // Held Backspace keeps deleting; a held digit or Enter must not repeat, or one press of 7
    // on a slow tablet is 7777.
    if (key == LogicalKeyboardKey.backspace) {
      widget.onBackspace();
      return KeyEventResult.handled;
    }
    if (event is! KeyDownEvent) return KeyEventResult.ignored;

    final digit = _digits[key];
    if (digit != null) {
      widget.onDigit(digit);
      return KeyEventResult.handled;
    }
    final submit = widget.onSubmit;
    if (isEnterKey(event) && submit != null) {
      submit();
      return KeyEventResult.handled;
    }
    return KeyEventResult.ignored;
  }

  // Ctrl+1 and its kind belong to whatever shortcut the platform or the app gives them.
  bool _isShortcut() {
    final keyboard = HardwareKeyboard.instance;
    return keyboard.isControlPressed ||
        keyboard.isAltPressed ||
        keyboard.isMetaPressed;
  }

  @override
  Widget build(BuildContext context) =>
      Focus(autofocus: true, onKeyEvent: _onKey, child: widget.child);
}
