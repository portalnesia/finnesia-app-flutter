/*
 * Copyright (c) Portalnesia - All Rights Reserved
 * Unauthorized copying of this file, via any medium is strictly prohibited
 * Proprietary and confidential
 * Written by Putu Aditya <aditya@portalnesia.com>
 */

import 'dart:convert';
import 'dart:typed_data';

import 'package:pn_pos/src/pos_receipt_logo.dart';
import 'package:pn_pos/src/pos_till_cache.dart';
import 'package:pn_types/src/pos.dart';
import 'package:test/test.dart';

// Which receipt logo a ticket prints, from the copy kept on the tablet. Printing only ever reads
// the copy: a ticket never waits for the network, and a copy that does not fit means no logo on
// this ticket and a new read in the background.

final at = DateTime.utc(2026, 12, 19, 8);
final escpos = Uint8List.fromList([0x1b, 0x61, 0x01, 0x1d, 0x76, 0x30, 0x00]);
final png = Uint8List.fromList([0x89, 0x50, 0x4e, 0x47]);

POSReceiptLogo logo({
  int columns = 32,
  String? escposText,
  String? pngText,
}) =>
    POSReceiptLogo(
      version: 'v1',
      columns: columns,
      width: 256,
      height: 128,
      escpos: escposText ?? base64Encode(escpos),
      png: pngText ?? base64Encode(png),
    );

TillCachePart<POSReceiptLogo?> kept(POSReceiptLogo? value) =>
    TillCachePart(value: value, savedAt: at);

void main() {
  group('pickReceiptLogo', () {
    test('a logo kept for this paper width prints, decoded', () {
      final pick = pickReceiptLogo(kept(logo()), columns: 32);

      switch (pick) {
        case ReceiptLogoReady(:final logo):
          expect(logo.escpos, escpos);
          expect(logo.png, png);
          expect(logo.width, 256);
          expect(logo.height, 128);
        case _:
          fail('expected a logo, got $pick');
      }
    });

    test('nothing kept yet: no logo now, read it', () {
      expect(pickReceiptLogo(null, columns: 32), isA<ReceiptLogoFetch>());
    });

    test('the server said there is no logo: none, and nothing to read', () {
      expect(pickReceiptLogo(kept(null), columns: 32), isA<ReceiptLogoNone>());
    });

    // The cashier changed the paper width after the logo was read: the kept dots are the wrong
    // size, so this ticket prints without and the right ones are read.
    test('a logo kept for another paper width: no logo now, read it', () {
      expect(
        pickReceiptLogo(kept(logo(columns: 32)), columns: 48),
        isA<ReceiptLogoFetch>(),
      );
    });

    test('a kept logo that is not base64 prints nothing', () {
      expect(
        pickReceiptLogo(kept(logo(escposText: '%%%')), columns: 32),
        isA<ReceiptLogoNone>(),
      );
      expect(
        pickReceiptLogo(kept(logo(pngText: '%%%')), columns: 32),
        isA<ReceiptLogoNone>(),
      );
    });

    test('a kept logo with no printer bytes prints nothing', () {
      expect(
        pickReceiptLogo(kept(logo(escposText: '')), columns: 32),
        isA<ReceiptLogoNone>(),
      );
    });
  });
}
