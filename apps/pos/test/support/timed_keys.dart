/*
 * Copyright (c) Portalnesia - All Rights Reserved
 * Unauthorized copying of this file, via any medium is strictly prohibited
 * Proprietary and confidential
 * Written by Putu Aditya <aditya@portalnesia.com>
 */

// The way in that `KeyEventSimulator` itself uses; it has no other that takes a time.
// ignore_for_file: deprecated_member_use

import 'dart:ui' as ui;

import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';

/// A physical keyboard with its own clock. `tester.sendKeyEvent` stamps every key at zero, so it
/// cannot tell a scanner from a hand.
class TimedKeys {
  TimedKeys(this.tester);

  final WidgetTester tester;
  Duration _at = Duration.zero;

  /// Presses and lets go of [key], [gap] after the one before; the app's clock runs along. Answers
  /// whether the app took the press, which then types nothing in a text field.
  Future<bool> press(
    LogicalKeyboardKey key, {
    required Duration gap,
    String? character,
  }) async {
    _at += gap;
    await tester.pump(gap);
    var taken = false;
    for (final type in [ui.KeyEventType.down, ui.KeyEventType.up]) {
      final isDown = type == ui.KeyEventType.down;
      final raw = KeyEventSimulator.getKeyData(
        key,
        platform: 'android',
        isDown: isDown,
        character: isDown ? character : null,
      );
      final manager = ServicesBinding.instance.keyEventManager
        ..handleKeyData(
          ui.KeyData(
            type: type,
            physical: _physical[key]!.usbHidUsage,
            logical: key.keyId,
            timeStamp: _at,
            character: isDown ? character : null,
            synthesized: false,
          ),
        );
      final answer = await manager.handleRawKeyMessage(raw);
      if (isDown) taken = answer['handled'] == true;
    }
    return taken;
  }

  /// Answers whether the app took any of it.
  Future<bool> type(String text, {required Duration gap}) async {
    var taken = false;
    for (final char in text.split('')) {
      if (await press(_keyOf(char), gap: gap, character: char)) taken = true;
    }
    return taken;
  }

  /// A code at the pace of a scanner, and the keys it ends with.
  Future<void> scan(
    String code, {
    List<LogicalKeyboardKey> ending = const [LogicalKeyboardKey.enter],
  }) async {
    const pace = Duration(milliseconds: 5);
    await type(code, gap: pace);
    for (final key in ending) {
      await press(key, gap: pace);
    }
  }
}

LogicalKeyboardKey _keyOf(String char) =>
    LogicalKeyboardKey(char.toLowerCase().codeUnitAt(0));

final _physical = {
  LogicalKeyboardKey.enter: PhysicalKeyboardKey.enter,
  LogicalKeyboardKey.tab: PhysicalKeyboardKey.tab,
  LogicalKeyboardKey.space: PhysicalKeyboardKey.space,
  LogicalKeyboardKey.minus: PhysicalKeyboardKey.minus,
  LogicalKeyboardKey.backspace: PhysicalKeyboardKey.backspace,
  LogicalKeyboardKey.keyD: PhysicalKeyboardKey.keyD,
  LogicalKeyboardKey.keyS: PhysicalKeyboardKey.keyS,
  LogicalKeyboardKey.keyU: PhysicalKeyboardKey.keyU,
  LogicalKeyboardKey.digit0: PhysicalKeyboardKey.digit0,
  LogicalKeyboardKey.digit1: PhysicalKeyboardKey.digit1,
  LogicalKeyboardKey.digit2: PhysicalKeyboardKey.digit2,
  LogicalKeyboardKey.digit3: PhysicalKeyboardKey.digit3,
  LogicalKeyboardKey.digit4: PhysicalKeyboardKey.digit4,
  LogicalKeyboardKey.digit5: PhysicalKeyboardKey.digit5,
  LogicalKeyboardKey.digit6: PhysicalKeyboardKey.digit6,
  LogicalKeyboardKey.digit7: PhysicalKeyboardKey.digit7,
  LogicalKeyboardKey.digit8: PhysicalKeyboardKey.digit8,
  LogicalKeyboardKey.digit9: PhysicalKeyboardKey.digit9,
};
