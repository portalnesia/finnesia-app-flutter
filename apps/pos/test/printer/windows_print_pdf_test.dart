/*
 * Copyright (c) Portalnesia - All Rights Reserved
 * Unauthorized copying of this file, via any medium is strictly prohibited
 * Proprietary and confidential
 * Written by Putu Aditya <aditya@portalnesia.com>
 */

import 'dart:convert';
import 'dart:io';
import 'dart:typed_data';

import 'package:flutter_test/flutter_test.dart';
import 'package:image/image.dart' as img;
import 'package:pdf/pdf.dart';
import 'package:pn_pos/src/escpos.dart';
import 'package:pos/printer/windows_print_format.dart';
import 'package:pos/printer/windows_print_pdf.dart';

// Where the rows of a slip stand on the page. Every document of the Windows driver route
// (receipt, bill, kitchen ticket, shift report, test page) is drawn by this one function.

/// The drawing commands of the page, unpacked.
String drawing(Uint8List pdf) {
  final text = latin1.decode(pdf);
  final out = StringBuffer();
  for (final m in RegExp(r'stream\r?\n').allMatches(text)) {
    if (m.start >= 3 && text.substring(m.start - 3, m.start) == 'end') continue;
    final end = text.indexOf('endstream', m.end);
    try {
      final body = latin1.decode(zlib.decode(pdf.sublist(m.end, end)));
      if (body.contains(' Tf ') || body.contains(' Do')) out.writeln(body);
    } on Object {
      continue;
    }
  }
  return out.toString();
}

/// The left edge of the first word of every row, and of the picture when there is one, in points.
({List<double> rows, double? picture}) leftEdges(Uint8List pdf) {
  final tokens = drawing(pdf).split(RegExp(r'\s+'));
  final saved = <double>[];
  final rows = <double>[];
  double? picture;
  var x = 0.0;
  var rowStarted = false;
  double back(int from, int by) => double.parse(tokens[from - by]);
  for (final (i, token) in tokens.indexed) {
    switch (token) {
      case 'q':
        saved.add(x);
      case 'Q':
        x = saved.removeLast();
        rowStarted = false;
      // `1 0 0 1 x y cm` moves, `w 0 0 h x y cm` also scales the picture drawn in it.
      case 'cm':
        x += back(i, 2);
      case 'Td':
        if (!rowStarted) rows.add(x + back(i, 2));
        rowStarted = true;
      case 'Do':
        picture = x;
    }
  }
  return (rows: rows, picture: picture);
}

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  const mm = PdfPageFormat.mm;
  for (final (name, columns, width) in [
    ('32 columns on 80 mm', 32, 80 * mm),
    ('48 columns on 80 mm', 48, 80 * mm),
    ('32 columns on 58 mm', 32, 58 * mm),
    ('32 columns on A4', 32, 210 * mm),
  ]) {
    test('$name: every row is set inside one block in the middle', () async {
      final page = PdfPageFormat(width, 300 * mm);
      final metrics = windowsPrintMetrics(page, columns: columns);
      final cell = metrics.contentWidth / columns;
      final left = (width - metrics.contentWidth) / 2;

      final edges = leftEdges(
        await renderWindowsPrintPdf(
          escPosBytes: buildCommands([
            cmdText('X' * columns),
            cmdText('XX'),
            cmdAlign(EscPosAlign.center),
            cmdText('XX'),
            cmdAlign(EscPosAlign.right),
            cmdText('XX'),
          ]),
          columns: columns,
          pageFormat: page,
          logo: (
            escpos: Uint8List(0),
            png: img.encodePng(img.Image(width: 80, height: 40)),
            width: 80,
            height: 40,
          ),
        ),
      );

      final printed = 80 / 8 * mm;
      for (final (found, expected) in [
        (edges.rows[0], left),
        (edges.rows[1], left),
        (edges.rows[2], (width - 2 * cell) / 2),
        (edges.rows[3], left + metrics.contentWidth - 2 * cell),
        (edges.picture!, (width - printed) / 2),
      ]) {
        expect(found, closeTo(expected, 0.5));
      }
    });
  }
}
