/*
 * Copyright (c) Portalnesia - All Rights Reserved
 * Unauthorized copying of this file, via any medium is strictly prohibited
 * Proprietary and confidential
 * Written by Putu Aditya <aditya@portalnesia.com>
 */

import 'dart:ui' show Offset, Size;

import 'package:flutter/foundation.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mobile_scanner/mobile_scanner.dart'
    show Barcode, BarcodeCapture;
import 'package:pos/native/scanner/active.dart';
import 'package:pos/native/scanner/scanner_fake.dart';
import 'package:pos/native/scanner/scanner_mobile.dart';

void main() {
  // `mobile_scanner` ships Android, iOS, macOS and web. On Windows its channels do not exist, and
  // opening the view throws `MissingPluginException` from inside the plugin, where nothing here
  // can catch it: so the button is simply not offered there.
  group('MobileScannerReader', () {
    test('is available on Android', () {
      expect(
        MobileScannerReader(platform: TargetPlatform.android).isAvailable,
        isTrue,
      );
    });

    test('is not available on Windows', () {
      expect(
        MobileScannerReader(platform: TargetPlatform.windows).isAvailable,
        isFalse,
      );
    });
  });

  group('the codes of one camera frame', () {
    Barcode at(String? text, double x, double y) => Barcode(
      rawValue: text,
      corners: [
        Offset(x - 10, y - 5),
        Offset(x + 10, y - 5),
        Offset(x + 10, y + 5),
        Offset(x - 10, y + 5),
      ],
    );

    test('come nearest the middle of the picture first', () {
      final capture = BarcodeCapture(
        size: const Size(640, 480),
        barcodes: [
          at('corner', 40, 40),
          at('middle', 330, 230),
          at('edge', 320, 460),
        ],
      );

      expect(codesNearestCentre(capture), ['middle', 'edge', 'corner']);
    });

    test('come once each, without the ones that could not be read', () {
      final capture = BarcodeCapture(
        size: const Size(640, 480),
        barcodes: [at('A', 320, 240), at(null, 320, 240), at('A', 40, 40)],
      );

      expect(codesNearestCentre(capture), ['A']);
    });
  });

  group('active ScannerPort', () {
    test('can be replaced, and then hands out the replacement', () {
      final original = scanner;
      addTearDown(() => setScanner(original));
      final fake = FakeScanner();

      setScanner(fake);

      expect(scanner, same(fake));
    });
  });
}
