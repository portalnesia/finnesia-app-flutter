/*
 * Copyright (c) Portalnesia - All Rights Reserved
 * Unauthorized copying of this file, via any medium is strictly prohibited
 * Proprietary and confidential
 * Written by Putu Aditya <aditya@portalnesia.com>
 */

import 'package:flutter/services.dart';
import 'package:pn_ui/src/input/key_trap.dart';
import 'package:pos/till/scan_buffer.dart';

/// Feeds the tablet's key events to a [ScanKeys], and keeps the ones it took from everyone else.
class ScanKeyboard {
  ScanKeyboard({
    required void Function(ScanRead read) onRead,
    required this._isInFront,
    this._clock,
  }) {
    _keys = ScanKeys(
      onRead: onRead,
      now: () => _clock?.call() ?? _since.elapsed,
    );
    _trap = KeyTrap(_read);
  }

  /// Whether what is typed now is typed at the till, and not at something over it.
  final bool Function() _isInFront;

  /// Tests hand in their own.
  final Duration Function()? _clock;

  late final ScanKeys _keys;
  late final KeyTrap _trap;
  final _since = Stopwatch()..start();

  bool _read(KeyEvent event) {
    final focus = !_isInFront()
        ? ScanFocus.elsewhere
        : isTypingInAField()
        ? ScanFocus.field
        : ScanFocus.till;
    final repeat = event is KeyRepeatEvent;
    final key = event.logicalKey;
    if (isEnterKey(event)) {
      return _keys.ending(ScanEnding.enter, focus: focus, repeat: repeat);
    }
    if (key == LogicalKeyboardKey.tab) {
      return _keys.ending(ScanEnding.tab, focus: focus, repeat: repeat);
    }
    if (key == LogicalKeyboardKey.shiftLeft ||
        key == LogicalKeyboardKey.shiftRight) {
      return false;
    }
    final char = typedCharacter(event);
    if (char == null) {
      _keys.other(focus: focus);
      return false;
    }
    return _keys.character(
      char,
      // The keyboard's own clock: a busy screen gets its keys late, all at once.
      at: _clock?.call() ?? event.timeStamp,
      focus: focus,
      repeat: repeat,
    );
  }

  void dispose() {
    _trap.dispose();
    _keys.dispose();
  }
}
