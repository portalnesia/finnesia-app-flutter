/*
 * Copyright (c) Portalnesia - All Rights Reserved
 * Unauthorized copying of this file, via any medium is strictly prohibited
 * Proprietary and confidential
 * Written by Putu Aditya <aditya@portalnesia.com>
 */

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:pos/checkout/checkout_service.dart';

import '../../support/timed_keys.dart';
import 'payment_screen_test.dart' show paymentScreen, sale, type;

// A cashier who scans one more item while the payment is open. The code must neither become the
// money received nor confirm the sale, and a hand on the numpad must go on working.

const barcode = '8991234567890';
const cr = LogicalKeyboardKey.enter;

void main() {
  late int sent;
  setUp(() => sent = 0);

  Future<TimedKeys> open(WidgetTester tester, {CheckoutOutcome? answer}) async {
    await tester.pumpWidget(
      paymentScreen(
        submit: (payload, {required entry}) async {
          sent++;
          return answer ?? CheckoutSynced(sale);
        },
      ),
    );
    await tester.pumpAndSettle();
    return TimedKeys(tester);
  }

  final row = find.byKey(const Key('tender-amount'));
  Finder amount(String text) =>
      find.descendant(of: row, matching: find.text(text));

  Future<void> settle(WidgetTester tester) =>
      tester.pump(const Duration(milliseconds: 500));

  Future<void> focusOn(WidgetTester tester, Finder button) async {
    final label = find.descendant(of: button, matching: find.byType(Text));
    Focus.of(tester.element(label.first)).requestFocus();
    await tester.pump();
  }

  for (final (name, code, ending) in [
    ('digits', barcode, [cr]),
    ('letters and digits', 'DUS-123456', [cr]),
    ('a code with a space', 'DUS 123456', [cr]),
    ('a code that ends with Tab', barcode, [LogicalKeyboardKey.tab]),
    ('a code that ends twice', barcode, [cr, cr]),
    ('a code without an ending', barcode, <LogicalKeyboardKey>[]),
  ]) {
    testWidgets('$name: the amount stays and nothing is sent', (tester) async {
      final keys = await open(tester);

      await keys.scan(code, ending: ending);
      await settle(tester);

      expect(sent, 0);
      expect(amount('Rp 15.000'), findsOneWidget);
    });
  }

  testWidgets('an amount typed before the scan is back as it was, and goes on '
      'from there', (tester) async {
    final keys = await open(tester);
    await type(tester, '20');

    await keys.scan(barcode);
    await settle(tester);
    expect(amount('Rp 20'), findsOneWidget);

    await keys.type('000', gap: const Duration(milliseconds: 200));
    await tester.pump();
    expect(amount('Rp 20.000'), findsOneWidget);
    expect(sent, 0);
  });

  testWidgets('an amount emptied before the scan stays empty', (tester) async {
    final keys = await open(tester);
    await type(tester, '5');
    await keys.press(
      LogicalKeyboardKey.backspace,
      gap: const Duration(milliseconds: 200),
    );
    await tester.pump();
    expect(amount('Rp 0'), findsOneWidget);

    await keys.scan(barcode);
    await settle(tester);

    expect(amount('Rp 0'), findsOneWidget);
    expect(sent, 0);
  });

  testWidgets('a refusal on screen stays on screen', (tester) async {
    final keys = await open(
      tester,
      answer: const CheckoutRejected('Stok Kopi habis', 422),
    );
    await tester.tap(find.byKey(const Key('confirm-payment')));
    await settle(tester);
    expect(sent, 1);

    await keys.scan(barcode);
    await settle(tester);

    expect(find.text('Stok Kopi habis'), findsOneWidget);
    expect(sent, 1);
  });

  for (final code in [barcode, 'DUS 123456']) {
    testWidgets('$code does not press the focused Confirm', (tester) async {
      final keys = await open(tester);
      await focusOn(tester, find.byKey(const Key('confirm-payment')));

      await keys.scan(code, ending: [cr, cr]);
      await settle(tester);

      expect(sent, 0);
      expect(amount('Rp 15.000'), findsOneWidget);
    });
  }

  testWidgets('a scan does not press a focused payment method', (tester) async {
    final keys = await open(tester);
    await focusOn(tester, find.widgetWithText(OutlinedButton, 'QRIS'));

    await keys.scan('DUS 123456');
    await settle(tester);

    // Any method but cash has a reference to fill in.
    expect(find.byType(TextField), findsNothing);
    expect(sent, 0);
  });

  testWidgets('a reference being typed is left to its field', (tester) async {
    final keys = await open(tester);
    await tester.tap(find.widgetWithText(OutlinedButton, 'QRIS'));
    await tester.pumpAndSettle();
    await tester.ensureVisible(find.byType(TextField));
    await tester.pumpAndSettle();
    await tester.tap(find.byType(TextField));
    await tester.pump();
    expect(amount('Rp 15.000'), findsOneWidget);

    final taken = await keys.type(
      'DUS 123456',
      gap: const Duration(milliseconds: 5),
    );
    await settle(tester);

    expect(taken, isFalse);
    expect(amount('Rp 15.000'), findsOneWidget);
    expect(sent, 0);
  });

  group('a hand on the numpad', () {
    for (final (typed, gap, shown) in [
      ('50000', 30, 'Rp 50.000'),
      ('100000', 80, 'Rp 100.000'),
      ('100000', 51, 'Rp 100.000'),
    ]) {
      testWidgets('$typed, $gap ms apart, shows at once and Enter confirms', (
        tester,
      ) async {
        final keys = await open(tester);
        final pace = Duration(milliseconds: gap);

        await keys.type(typed[0], gap: pace);
        await tester.pump();
        expect(amount('Rp ${typed[0]}'), findsOneWidget);
        await keys.type(typed.substring(1), gap: pace);
        await tester.pump();
        expect(amount(shown), findsOneWidget);
        await keys.press(cr, gap: pace);
        await tester.pump();

        expect(sent, 1);
      });
    }

    testWidgets('Enter works again after a scan', (tester) async {
      final keys = await open(tester);
      await keys.scan(barcode);

      await keys.press(cr, gap: const Duration(milliseconds: 400));
      await tester.pump();

      expect(sent, 1);
    });
  });
}
