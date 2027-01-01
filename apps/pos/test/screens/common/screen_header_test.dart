/*
 * Copyright (c) Portalnesia - All Rights Reserved
 * Unauthorized copying of this file, via any medium is strictly prohibited
 * Proprietary and confidential
 * Written by Putu Aditya <aditya@portalnesia.com>
 */

import 'package:flutter/material.dart';
import 'package:flutter/rendering.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:pn_ui/src/theme/app_theme.dart';
import 'package:pos/l10n/app_localizations.dart';
import 'package:pos/screens/common/screen_header.dart';

const longTitle = 'Penjualan tertunda';

Future<void> pumpHeader(
  WidgetTester tester, {
  required Size size,
  double scale = 1,
  String title = longTitle,
  List<Widget> trailing = const [],
}) async {
  tester.view.physicalSize = size;
  tester.view.devicePixelRatio = 1;
  tester.platformDispatcher.textScaleFactorTestValue = scale;
  addTearDown(tester.view.reset);
  addTearDown(tester.platformDispatcher.clearTextScaleFactorTestValue);
  await tester.pumpWidget(
    MaterialApp(
      theme: pnTheme(Brightness.light),
      locale: const Locale('id'),
      localizationsDelegates: L10n.localizationsDelegates,
      supportedLocales: L10n.supportedLocales,
      home: Scaffold(
        body: Column(
          children: [
            ScreenHeader(
              title: title,
              trailing: Wrap(
                crossAxisAlignment: WrapCrossAlignment.center,
                children: trailing,
              ),
            ),
          ],
        ),
      ),
    ),
  );
}

final button = TextButton(
  onPressed: () {},
  child: const Text('Kirim sekarang'),
);
const avatar = SizedBox.square(key: Key('avatar'), dimension: 48);

void main() {
  for (final size in const [Size(800, 1280), Size(1280, 800)]) {
    testWidgets('one bar on a tablet, $size', (tester) async {
      await pumpHeader(tester, size: size, trailing: [button, avatar]);

      final bar = tester.getRect(find.byType(ScreenHeader));
      expect(bar, Rect.fromLTWH(0, 0, size.width, 56));
      expect(tester.getTopLeft(find.byType(IconButton)), const Offset(4, 3.5));
      final title = tester.getRect(find.text(longTitle));
      expect(title.left, 56);
      expect(title.center.dy, 27.5);
      final end = tester.getRect(find.byKey(const Key('avatar')));
      expect(end.right, size.width - 16);
      expect(end.center.dy, 27.5);
    });
  }

  testWidgets('a short title keeps one bar on a phone', (tester) async {
    await pumpHeader(
      tester,
      size: const Size(360, 780),
      title: 'Menu',
      trailing: const [avatar],
    );
    expect(tester.getSize(find.byType(ScreenHeader)).height, 56);
  });

  for (final scale in [1.0, 2.0]) {
    testWidgets(
      'a phone shows the whole title and every button, text x$scale',
      (tester) async {
        await pumpHeader(
          tester,
          size: const Size(360, 780),
          scale: scale,
          trailing: [button, button, avatar],
        );

        expect(tester.takeException(), isNull);
        final title = tester.renderObject<RenderParagraph>(
          find.text(longTitle),
        );
        expect(title.didExceedMaxLines, isFalse);
        expect(title.size.width, greaterThan(150));
        final bar = tester.getRect(find.byType(ScreenHeader));
        for (final part in [
          find.byType(TextButton).first,
          find.byType(TextButton).last,
          find.byKey(const Key('avatar')),
        ]) {
          final rect = tester.getRect(part);
          expect(bar.contains(rect.topLeft), isTrue);
          expect(rect.right, lessThanOrEqualTo(bar.right));
          expect(rect.bottom, lessThanOrEqualTo(bar.bottom));
        }
      },
    );
  }
}
