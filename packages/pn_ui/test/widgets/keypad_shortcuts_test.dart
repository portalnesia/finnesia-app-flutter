/*
 * Copyright (c) Portalnesia - All Rights Reserved
 * Unauthorized copying of this file, via any medium is strictly prohibited
 * Proprietary and confidential
 * Written by Putu Aditya <aditya@portalnesia.com>
 */

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:pn_ui/src/widgets/keypad_shortcuts.dart';

import '../support/harness.dart';

// The physical keyboard of a tablet in a dock, or a keypad on a USB numpad, drives the same
// callbacks as the on-screen keypad. (Verification V4 in `plan/ui/findings.md`: this is where
// it is proved that key events reach a widget under `flutter test`.)

class Rig {
  final digits = <String>[];
  var backspaces = 0;
  var submits = 0;
  var pressed = 0;

  Widget app({Widget child = const SizedBox(), bool submit = true}) => harness(
        KeypadShortcuts(
          onDigit: digits.add,
          onBackspace: () => backspaces++,
          snapshot: () {
            final before = [...digits];
            return () => digits
              ..clear()
              ..addAll(before);
          },
          onSubmit: submit ? () => submits++ : null,
          child: child,
        ),
      );
}

void main() {
  // `sendKeyEvent` stamps every key with the same time, which is a scanner's pace. A hand on the
  // numpad is tested where the clock can be set: `payment_scan_test.dart` of the app.
  group('a barcode scanner', () {
    Future<void> scan(WidgetTester tester, String digits) async {
      for (final digit in digits.split('')) {
        await tester.sendKeyEvent(LogicalKeyboardKey(digit.codeUnitAt(0)));
      }
    }

    testWidgets('leaves the amount and presses nothing', (tester) async {
      final rig = Rig();
      await tester.pumpWidget(rig.app());
      await tester.sendKeyEvent(LogicalKeyboardKey.digit5);
      await tester.pump(const Duration(milliseconds: 200));

      await scan(tester, '8991234');
      expect(rig.digits, hasLength(8));
      await tester.sendKeyEvent(LogicalKeyboardKey.enter);
      await tester.sendKeyEvent(LogicalKeyboardKey.enter);

      expect(rig.digits, ['5']);
      expect(rig.submits, 0);
    });

    testWidgets('that sends no ending leaves the amount after a silence', (
      tester,
    ) async {
      final rig = Rig();
      await tester.pumpWidget(rig.app());

      await scan(tester, '8991234');
      await tester.pump(const Duration(milliseconds: 100));
      await tester.pump(Duration.zero);

      expect(rig.digits, isEmpty);
    });

    testWidgets('five digits and Enter are an amount', (tester) async {
      final rig = Rig();
      await tester.pumpWidget(rig.app());

      await scan(tester, '50000');
      await tester.sendKeyEvent(LogicalKeyboardKey.enter);

      expect(rig.digits, hasLength(5));
      expect(rig.submits, 1);
    });

    testWidgets('digits corrected with Backspace are typed by hand', (
      tester,
    ) async {
      final rig = Rig();
      await tester.pumpWidget(rig.app());

      await scan(tester, '1234');
      await tester.sendKeyEvent(LogicalKeyboardKey.backspace);
      await scan(tester, '567');
      await tester.sendKeyEvent(LogicalKeyboardKey.enter);

      expect(rig.digits, hasLength(7));
      expect(rig.submits, 1);
    });

    testWidgets('is no longer read once the keypad is gone', (tester) async {
      final rig = Rig();
      await tester.pumpWidget(rig.app());
      await tester.pumpWidget(
        harness(
          TextButton(
            autofocus: true,
            onPressed: () => rig.pressed++,
            child: const Text('Tutup'),
          ),
        ),
      );
      await tester.pump();

      await scan(tester, '8991234');
      await tester.sendKeyEvent(LogicalKeyboardKey.enter);

      expect(rig.pressed, 1);
    });

    testWidgets('does not press the button that has focus', (tester) async {
      final rig = Rig();
      final focus = FocusNode();
      addTearDown(focus.dispose);
      await tester.pumpWidget(
        rig.app(
          child: TextButton(
            focusNode: focus,
            onPressed: () => rig.pressed++,
            child: const Text('Bayar'),
          ),
        ),
      );
      focus.requestFocus();
      await tester.pump();

      await scan(tester, '8991234');
      await tester.sendKeyEvent(LogicalKeyboardKey.enter);

      expect(rig.pressed, 0);
      expect(rig.submits, 0);
    });

    testWidgets('scanned into a dialog over the keypad is the dialog\'s', (
      tester,
    ) async {
      final rig = Rig();
      await tester.pumpWidget(rig.app());
      showDialog<void>(
        context: tester.element(find.byType(KeypadShortcuts)),
        builder: (context) => TextButton(
          autofocus: true,
          onPressed: () => rig.pressed++,
          child: const Text('Tutup'),
        ),
      );
      await tester.pumpAndSettle();

      await scan(tester, '8991234');
      await tester.sendKeyEvent(LogicalKeyboardKey.enter);

      expect(rig.pressed, 1);
      expect(rig.digits, isEmpty);
    });
  });

  group('the physical keyboard', () {
    testWidgets('types digits with the number row, without a tap first', (
      tester,
    ) async {
      final rig = Rig();
      await tester.pumpWidget(rig.app());

      for (final key in [
        LogicalKeyboardKey.digit0,
        LogicalKeyboardKey.digit5,
        LogicalKeyboardKey.digit9,
      ]) {
        await tester.sendKeyEvent(key);
      }

      expect(rig.digits, ['0', '5', '9']);
    });

    testWidgets('types digits with the numpad', (tester) async {
      final rig = Rig();
      await tester.pumpWidget(rig.app());

      await tester.sendKeyEvent(LogicalKeyboardKey.numpad1);
      await tester.sendKeyEvent(LogicalKeyboardKey.numpad0);

      expect(rig.digits, ['1', '0']);
    });

    testWidgets('takes a digit back, and keeps taking them back while held', (
      tester,
    ) async {
      final rig = Rig();
      await tester.pumpWidget(rig.app());

      await tester.sendKeyDownEvent(LogicalKeyboardKey.backspace);
      await tester.sendKeyRepeatEvent(LogicalKeyboardKey.backspace);
      await tester.sendKeyUpEvent(LogicalKeyboardKey.backspace);

      expect(rig.backspaces, 2);
    });

    testWidgets('does not type a digit again while its key is held', (
      tester,
    ) async {
      final rig = Rig();
      await tester.pumpWidget(rig.app());

      await tester.sendKeyDownEvent(LogicalKeyboardKey.digit7);
      await tester.sendKeyRepeatEvent(LogicalKeyboardKey.digit7);
      await tester.sendKeyRepeatEvent(LogicalKeyboardKey.digit7);
      await tester.sendKeyUpEvent(LogicalKeyboardKey.digit7);

      expect(rig.digits, ['7']);
    });

    testWidgets('submits on Enter, and on the numpad Enter', (tester) async {
      final rig = Rig();
      await tester.pumpWidget(rig.app());

      await tester.sendKeyEvent(LogicalKeyboardKey.enter);
      await tester.sendKeyEvent(LogicalKeyboardKey.numpadEnter);

      expect(rig.submits, 2);
    });

    testWidgets('ignores Enter when nothing is to be submitted', (
      tester,
    ) async {
      final rig = Rig();
      await tester.pumpWidget(rig.app(submit: false));

      await tester.sendKeyEvent(LogicalKeyboardKey.enter);

      expect(rig.submits, 0);
      expect(tester.takeException(), isNull);
    });

    testWidgets('ignores every other key', (tester) async {
      final rig = Rig();
      await tester.pumpWidget(rig.app());

      await tester.sendKeyEvent(LogicalKeyboardKey.keyA);
      await tester.sendKeyEvent(LogicalKeyboardKey.space);
      await tester.sendKeyEvent(LogicalKeyboardKey.escape);

      expect(rig.digits, isEmpty);
      expect(rig.backspaces, 0);
      expect(rig.submits, 0);
    });

    testWidgets('leaves a shortcut alone: Ctrl and a digit is not a digit', (
      tester,
    ) async {
      final rig = Rig();
      await tester.pumpWidget(rig.app());

      await tester.sendKeyDownEvent(LogicalKeyboardKey.controlLeft);
      await tester.sendKeyEvent(LogicalKeyboardKey.digit1);
      await tester.sendKeyUpEvent(LogicalKeyboardKey.controlLeft);

      expect(rig.digits, isEmpty);
    });

    testWidgets('leaves a text field its own digits', (tester) async {
      // A memo field on the same screen: what is typed there is text, not an amount. It is
      // focused the way a cashier does it, by a tap.
      final rig = Rig();
      await tester.pumpWidget(rig.app(child: const TextField()));
      await tester.tap(find.byType(TextField));
      await tester.pump();
      // The precondition, so this cannot pass by the field never having had focus.
      final focused = FocusManager.instance.primaryFocus!.context!;
      expect(
        focused.widget is EditableText ||
            focused.findAncestorWidgetOfExactType<EditableText>() != null,
        isTrue,
      );

      await tester.sendKeyEvent(LogicalKeyboardKey.digit1);
      await tester.sendKeyEvent(LogicalKeyboardKey.backspace);

      expect(rig.digits, isEmpty);
      expect(rig.backspaces, 0);
    });
  });
}
