/*
 * Copyright (c) Portalnesia - All Rights Reserved
 * Unauthorized copying of this file, via any medium is strictly prohibited
 * Proprietary and confidential
 * Written by Putu Aditya <aditya@portalnesia.com>
 */

import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:pn_ui/src/theme/app_theme.dart';
import 'package:pn_ui/src/theme/tokens.dart';
import 'package:pn_ui/src/widgets/pn_badge.dart';

import '../support/harness.dart';

Widget boxed(Widget child, double width) => Center(
      child: SizedBox(
        width: width,
        child: Align(alignment: Alignment.centerLeft, child: child),
      ),
    );

void main() {
  group('a badge', () {
    testWidgets('shows its text in a box with a control radius and an outline',
        (
      tester,
    ) async {
      await tester.pumpWidget(harness(const PnBadge(text: 'Buka')));

      expect(find.text('Buka'), findsOneWidget);
      final box = tester.widget<DecoratedBox>(
        find.descendant(
          of: find.byType(PnBadge),
          matching: find.byType(DecoratedBox),
        ),
      );
      final decoration = box.decoration as BoxDecoration;
      expect(
        decoration.borderRadius,
        BorderRadius.circular(PnRadius.control),
      );
      final context = tester.element(find.byType(PnBadge));
      expect(decoration.border, Border.all(color: context.pn.outline));
    });

    testWidgets('stays on one line and ends in an ellipsis when it is too long',
        (
      tester,
    ) async {
      await tester.pumpWidget(
        harness(
          boxed(
            const Row(
              children: [Flexible(child: PnBadge(text: 'GoFood Kuta Utara'))],
            ),
            90,
          ),
        ),
      );

      expect(tester.takeException(), isNull);
      final text = tester.widget<Text>(find.text('GoFood Kuta Utara'));
      expect(text.maxLines, 1);
      expect(text.overflow, TextOverflow.ellipsis);
      expect(text.softWrap, isFalse);
      expect(
        tester.getSize(find.byType(PnBadge)).width,
        lessThanOrEqualTo(90.5),
      );
    });

    testWidgets('is read out by its label, once', (tester) async {
      final handle = tester.ensureSemantics();
      await tester.pumpWidget(
        harness(
          const PnBadge(
            text: 'GoFood',
            semanticsLabel: 'Saluran penjualan: GoFood',
          ),
        ),
      );

      expect(
          find.bySemanticsLabel('Saluran penjualan: GoFood'), findsOneWidget);
      expect(find.bySemanticsLabel('GoFood'), findsNothing);
      handle.dispose();
    });

    testWidgets('is read out by its text when it has no label', (tester) async {
      final handle = tester.ensureSemantics();
      await tester.pumpWidget(harness(const PnBadge(text: 'Buka')));

      expect(find.bySemanticsLabel('Buka'), findsOneWidget);
      handle.dispose();
    });

    testWidgets('shows the whole label in a tooltip, for a cut-off name', (
      tester,
    ) async {
      await tester.pumpWidget(
        harness(
          const PnBadge(
            text: 'GoFood Kuta Utara',
            semanticsLabel: 'Saluran penjualan: GoFood Kuta Utara',
          ),
        ),
      );

      final tooltip = tester.widget<Tooltip>(
        find.descendant(
          of: find.byType(PnBadge),
          matching: find.byType(Tooltip),
        ),
      );
      expect(tooltip.message, 'Saluran penjualan: GoFood Kuta Utara');
    });

    testWidgets('fits at every checked width and text scale', (tester) async {
      for (final width in checkedWidths) {
        for (final scale in checkedTextScales) {
          await tester.useSize(width);
          await tester.pumpWidget(
            harness(
              boxed(
                const Row(
                  children: [
                    Flexible(child: PnBadge(text: 'GoFood Kuta Utara')),
                  ],
                ),
                120,
              ),
              textScale: scale,
            ),
          );
          expect(tester.takeException(), isNull, reason: '$width @ $scale');
        }
      }
    });
  });
}
