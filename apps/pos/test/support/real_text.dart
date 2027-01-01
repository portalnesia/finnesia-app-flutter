/*
 * Copyright (c) Portalnesia - All Rights Reserved
 * Unauthorized copying of this file, via any medium is strictly prohibited
 * Proprietary and confidential
 * Written by Putu Aditya <aditya@portalnesia.com>
 */

import 'dart:io';

import 'package:flutter/material.dart';
import 'package:flutter/rendering.dart';
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';

/// Loads the fonts a tablet draws with. Without them a test draws every letter as a square, which
/// is wider than any word is on screen, so whether a label fits cannot be told.
Future<void> loadRealFonts(WidgetTester tester) => tester.runAsync(() async {
  // The test runner is `<cache>/artifacts/engine/<platform>/flutter_tester`.
  final fonts = File(Platform.resolvedExecutable).parent.parent.parent.uri
      .resolve('material_fonts/');
  // By lower-cased name: the cache spells them differently from one platform to another.
  final files = {
    for (final file in Directory.fromUri(fonts).listSync().whereType<File>())
      file.uri.pathSegments.last.toLowerCase(): file,
  };
  Future<ByteData> read(String name) async =>
      ByteData.sublistView(await files[name]!.readAsBytes());
  // Windows asks for its own font; the metrics are close enough to stand in for it.
  for (final family in ['Roboto', 'Segoe UI']) {
    final text = FontLoader(family);
    for (final weight in ['regular', 'medium', 'bold']) {
      text.addFont(read('roboto-$weight.ttf'));
    }
    await text.load();
  }
  final icons = FontLoader('MaterialIcons')
    ..addFont(read('materialicons-regular.otf'));
  await icons.load();
});

/// The labels under [scope] that do not show whole: cut off by the button around them, running
/// past the edge of [scope], or with a word broken in the middle.
List<String> cutLabels(WidgetTester tester, Finder scope) => [
  for (final element
      in find.descendant(of: scope, matching: find.byType(RichText)).evaluate())
    if (_cut(tester, element, tester.renderObject<RenderBox>(scope))
        case final reason?)
      reason,
];

String? _cut(WidgetTester tester, Element element, RenderBox scope) {
  final text = element.renderObject! as RenderParagraph;
  final words = text.text.toPlainText();
  final icon = words.length == 1 && words.codeUnitAt(0) >= 0xE000;
  if (icon) return null;

  var box = scope;
  element.visitAncestorElements((ancestor) {
    if (ancestor.widget is! ButtonStyleButton) return true;
    box = ancestor.renderObject! as RenderBox;
    return false;
  });
  final needed = text.getMaxIntrinsicHeight(text.size.width);
  if (needed > box.size.height) {
    return '"$words" needs $needed, has ${box.size.height}';
  }
  final right = text.localToGlobal(text.size.topRight(Offset.zero)).dx;
  if (right > scope.localToGlobal(scope.size.topRight(Offset.zero)).dx) {
    return '"$words" runs past the edge';
  }
  final longestWord = text.getMinIntrinsicWidth(double.infinity);
  return longestWord > text.size.width + 0.5 ? '"$words" breaks a word' : null;
}
