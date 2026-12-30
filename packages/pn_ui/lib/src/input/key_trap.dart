/*
 * Copyright (c) Portalnesia - All Rights Reserved
 * Unauthorized copying of this file, via any medium is strictly prohibited
 * Proprietary and confidential
 * Written by Putu Aditya <aditya@portalnesia.com>
 */

import 'package:flutter/services.dart';
import 'package:flutter/widgets.dart';

/// Sees every key of the physical keyboard first, whatever has focus, and keeps the ones it takes
/// from everyone else.
///
/// A key taken in [HardwareKeyboard] still goes through the focus tree, where the Enter of a scan
/// would press the focused button, so it is stopped there as well.
class KeyTrap {
  /// [_onKey] answers whether it takes the key. It is not told of keys that are let go.
  KeyTrap(this._onKey) {
    HardwareKeyboard.instance.addHandler(_handle);
    FocusManager.instance.addEarlyKeyEventHandler(_beforeFocusTree);
  }

  final bool Function(KeyEvent event) _onKey;
  KeyEvent? _taken;

  bool _handle(KeyEvent event) {
    final taken = event is! KeyUpEvent && _onKey(event);
    _taken = taken ? event : null;
    return taken;
  }

  /// Runs after [_handle], on the same event.
  KeyEventResult _beforeFocusTree(KeyEvent event) => identical(event, _taken)
      ? KeyEventResult.handled
      : KeyEventResult.ignored;

  void dispose() {
    HardwareKeyboard.instance.removeHandler(_handle);
    FocusManager.instance.removeEarlyKeyEventHandler(_beforeFocusTree);
  }
}

bool isEnterKey(KeyEvent event) =>
    event.logicalKey == LogicalKeyboardKey.enter ||
    event.logicalKey == LogicalKeyboardKey.numpadEnter;

/// The character [event] types, or null for a key that types none and for a shortcut.
String? typedCharacter(KeyEvent event) {
  final char = event.character;
  if (char == null || char.length != 1) return null;
  final code = char.codeUnitAt(0);
  if (code < 0x20 || code == 0x7f) return null;
  final keyboard = HardwareKeyboard.instance;
  // Ctrl and Alt together are AltGr, which types a character on some layouts.
  final isShortcut = keyboard.isMetaPressed ||
      keyboard.isControlPressed != keyboard.isAltPressed;
  return isShortcut ? null : char;
}

/// Whether a text field has the cursor.
bool isTypingInAField() {
  final focus = FocusManager.instance.primaryFocus?.context;
  if (focus == null) return false;
  return focus.widget is EditableText ||
      focus.findAncestorWidgetOfExactType<EditableText>() != null;
}
