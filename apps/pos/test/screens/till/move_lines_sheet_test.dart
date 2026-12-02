/*
 * Copyright (c) Portalnesia - All Rights Reserved
 * Unauthorized copying of this file, via any medium is strictly prohibited
 * Proprietary and confidential
 * Written by Putu Aditya <aditya@portalnesia.com>
 */

import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:pn_pos/src/pos_cart.dart';
import 'package:pn_pos/src/pos_hold.dart';
import 'package:pn_types/src/product.dart';
import 'package:pos/l10n/app_localizations.dart';
import 'package:pos/screens/till/move_lines_sheet.dart';

import '../../support/app_harness.dart';

// Written new, from `plan/gabung-nota/README.md` §3.2. The sheet only gathers a request (which
// units, to which basket); the move itself and its figures are `hold_controller_test.dart`'s.

Product product(String id, {num price = 10000}) =>
    Product(id: id, name: 'Produk $id', unitId: 'unit_1', sellPrice: price);

CartLine line(String id, num qty, {String? note}) =>
    CartLine(id: id, product: product(id), qty: qty, note: note);

HeldOrder basket(String id, String label) => HeldOrder(
  id: id,
  label: label,
  outletId: 'out_1',
  headerDiscount: 0,
  lines: [line('x', 2)],
  heldAt: '2026-09-21T03:00:00.000Z',
);

final l10n = lookupL10n(const Locale('id'));

Finder key(String name) => find.byKey(Key(name));

bool confirmEnabled(WidgetTester tester) =>
    tester.widget<FilledButton>(key('move-confirm')).onPressed != null;

/// Opens the sheet and records what it resolved to.
Future<List<MoveLinesRequest?>> show(
  WidgetTester tester,
  List<CartLine> lines, {
  List<HeldOrder> targets = const [],
}) async {
  final results = <MoveLinesRequest?>[];
  await tester.useSize(const Size(800, 1200));
  await tester.pumpWidget(
    harness(
      Builder(
        builder: (context) => Scaffold(
          body: Center(
            child: FilledButton(
              key: const Key('open'),
              onPressed: () async => results.add(
                await showMoveLinesSheet(
                  context,
                  lines: lines,
                  targets: targets,
                ),
              ),
              child: const Text('open'),
            ),
          ),
        ),
      ),
    ),
  );
  await tester.tap(key('open'));
  await tester.pumpAndSettle();
  return results;
}

void main() {
  group('what the sheet lists', () {
    testWidgets('every line, and every basket it can move into', (
      tester,
    ) async {
      await show(
        tester,
        [line('a', 2, note: 'tidak pedas'), line('b', 1)],
        targets: [basket('h1', 'Meja 1'), basket('h2', 'Meja 2')],
      );

      expect(find.text('Produk a'), findsOneWidget);
      expect(find.text('Produk b'), findsOneWidget);
      expect(find.text('Catatan: tidak pedas'), findsOneWidget);
      expect(key('move-target-new'), findsOneWidget);
      expect(find.text('Meja 1'), findsOneWidget);
      expect(find.text('Meja 2'), findsOneWidget);
    });

    testWidgets('with no basket waiting, the only way is a new one', (
      tester,
    ) async {
      await show(tester, [line('a', 2)]);

      expect(key('move-target-new'), findsOneWidget);
      expect(key('move-new-name'), findsOneWidget);
    });

    testWidgets('starts from nothing picked, and refuses to move nothing', (
      tester,
    ) async {
      await show(tester, [line('a', 2)]);

      expect(find.text('0'), findsOneWidget);
      expect(confirmEnabled(tester), isFalse);
      expect(find.text(l10n.tillMoveLinesNoneHint), findsOneWidget);
    });
  });

  group('what it hands back', () {
    testWidgets('units per line, to a new basket under the name typed', (
      tester,
    ) async {
      final results = await show(tester, [line('a', 3), line('b', 1)]);

      await tester.tap(key('move-plus-a'));
      await tester.pump();
      await tester.tap(key('move-plus-a'));
      await tester.pump();
      await tester.tap(key('move-all-b'));
      await tester.pump();
      await tester.enterText(key('move-new-name'), '  Meja 9 ');
      await tester.pump();
      expect(confirmEnabled(tester), isTrue);
      await tester.tap(key('move-confirm'));
      await tester.pumpAndSettle();

      final request = results.single!;
      expect(request.selection, {'a': 2, 'b': 1});
      expect(request.targetId, isNull);
      expect(request.newLabel.trim(), 'Meja 9');
    });

    testWidgets('to a basket that is waiting, by its id', (tester) async {
      final results = await show(
        tester,
        [line('a', 2)],
        targets: [basket('h1', 'Meja 1'), basket('h2', 'Meja 2')],
      );

      await tester.tap(key('move-all-a'));
      await tester.pump();
      await tester.tap(key('move-target-h2'));
      await tester.pump();
      await tester.tap(key('move-confirm'));
      await tester.pumpAndSettle();

      final request = results.single!;
      expect(request.targetId, 'h2');
      expect(request.selection, {'a': 2});
    });

    testWidgets('picking a waiting basket and then going back to a new one '
        'forgets the first', (tester) async {
      final results = await show(
        tester,
        [line('a', 2)],
        targets: [basket('h1', 'Meja 1')],
      );

      await tester.tap(key('move-all-a'));
      await tester.tap(key('move-target-h1'));
      await tester.pump();
      await tester.tap(key('move-target-new'));
      await tester.pump();
      await tester.tap(key('move-confirm'));
      await tester.pumpAndSettle();

      expect(results.single!.targetId, isNull);
    });

    testWidgets('closing the sheet resolves to nothing', (tester) async {
      final results = await show(tester, [line('a', 2)]);

      await tester.tap(find.byTooltip(l10n.commonClose));
      await tester.pumpAndSettle();

      expect(results, [null]);
    });
  });

  group('moving everything', () {
    testWidgets('is allowed, and says the cart will be empty', (tester) async {
      final results = await show(tester, [line('a', 2), line('b', 1)]);

      await tester.tap(key('move-all-a'));
      await tester.tap(key('move-all-b'));
      await tester.pump();

      expect(find.text(l10n.tillMoveLinesAllHint), findsOneWidget);
      expect(confirmEnabled(tester), isTrue);
      await tester.tap(key('move-confirm'));
      await tester.pumpAndSettle();
      expect(results.single!.selection, {'a': 2, 'b': 1});
    });

    testWidgets('the hint is not shown while something stays behind', (
      tester,
    ) async {
      await show(tester, [line('a', 2)]);

      await tester.tap(key('move-plus-a'));
      await tester.pump();

      expect(find.text(l10n.tillMoveLinesAllHint), findsNothing);
    });
  });
}
