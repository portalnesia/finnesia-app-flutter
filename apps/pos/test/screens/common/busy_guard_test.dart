/*
 * Copyright (c) Portalnesia - All Rights Reserved
 * Unauthorized copying of this file, via any medium is strictly prohibited
 * Proprietary and confidential
 * Written by Putu Aditya <aditya@portalnesia.com>
 */

import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:pos/screens/common/busy_guard.dart';
import 'package:pos/screens/till/pos_sheet.dart';

import '../../support/app_harness.dart';

void main() {
  late ValueNotifier<bool> busy;
  late int pressed;

  setUp(() {
    busy = ValueNotifier(false);
    pressed = 0;
  });

  Future<void> openSheet(WidgetTester tester) async {
    await tester.pumpWidget(
      harness(
        Builder(
          builder: (context) => TextButton(
            onPressed: () => showPosSheet<void>(
              context,
              heightFactor: 0.9,
              builder: (_) => ValueListenableBuilder(
                valueListenable: busy,
                builder: (_, isBusy, _) => BusyGuard(
                  busy: isBusy,
                  child: Column(
                    children: [
                      const PosSheetHeader(title: 'Lembar'),
                      TextButton(
                        onPressed: () => pressed++,
                        child: const Text('Isi'),
                      ),
                    ],
                  ),
                ),
              ),
            ),
            child: const Text('Buka'),
          ),
        ),
      ),
    );
    await tester.tap(find.text('Buka'));
    await tester.pumpAndSettle();
  }

  final ways = <String, Future<void> Function(WidgetTester)>{
    'the close button': (tester) =>
        tester.tap(find.byIcon(Icons.close), warnIfMissed: false),
    'back': (tester) => tester.binding.handlePopRoute(),
    'a tap outside': (tester) => tester.tapAt(const Offset(10, 10)),
    'a drag down': (tester) => tester.fling(
      find.text('Lembar'),
      const Offset(0, 500),
      2000,
      warnIfMissed: false,
    ),
  };

  for (final MapEntry(key: name, value: leave) in ways.entries) {
    testWidgets('$name closes an idle sheet and not a busy one', (
      tester,
    ) async {
      await openSheet(tester);
      busy.value = true;
      await tester.pump();

      await leave(tester);
      await tester.pumpAndSettle();
      expect(find.text('Lembar'), findsOneWidget);

      busy.value = false;
      await tester.pump();
      await leave(tester);
      await tester.pumpAndSettle();
      expect(find.text('Lembar'), findsNothing);
    });
  }

  testWidgets('nothing in it can be pressed while busy', (tester) async {
    await openSheet(tester);
    busy.value = true;
    await tester.pump();
    await tester.tap(find.text('Isi'), warnIfMissed: false);
    expect(pressed, 0);

    busy.value = false;
    await tester.pump();
    await tester.tap(find.text('Isi'));
    expect(pressed, 1);
  });
}
