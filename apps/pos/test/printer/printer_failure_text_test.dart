/*
 * Copyright (c) Portalnesia - All Rights Reserved
 * Unauthorized copying of this file, via any medium is strictly prohibited
 * Proprietary and confidential
 * Written by Putu Aditya <aditya@portalnesia.com>
 */

import 'package:flutter/widgets.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:pn_types/src/native/printer_port.dart';
import 'package:pos/l10n/app_localizations.dart';
import 'package:pos/printer/printer_failure_text.dart';

void main() {
  for (final language in ['id', 'en']) {
    final l10n = lookupL10n(Locale(language));

    // Each reason has its own cure, so no two may read the same.
    test('every reason a print fails for reads differently ($language)', () {
      const reasons = [
        PrinterFailure.notConnected,
        PrinterFailure.printFailed,
        PrinterFailure.bluetoothOff,
        PrinterFailure.permissionDenied,
        PrinterFailure.unsupported,
        PrinterFailure.usbNotFound,
        PrinterFailure.usbPermissionDenied,
        PrinterFailure.usbBusy,
        PrinterFailure.usbNotPrinter,
        PrinterFailure.usbPrintFailed,
        PrinterFailure.lanUnreachable,
        PrinterFailure.lanRefused,
        PrinterFailure.lanPrintFailed,
      ];

      expect({
        for (final reason in reasons) printFailureText(l10n, reason),
      }, hasLength(reasons.length));
    });

    // The way out has to use the name the switch carries, or it cannot be found.
    test('a print that broke off names the logo switch ($language)', () {
      for (final reason in [
        PrinterFailure.printFailed,
        PrinterFailure.usbPrintFailed,
        PrinterFailure.lanPrintFailed,
      ]) {
        expect(
          printFailureText(l10n, reason),
          contains(l10n.printerPrintLogo),
          reason: '$reason',
        );
      }
    });

    // A USB or network printer has no battery and no Bluetooth to check.
    test(
      'a cable or network failure gives no Bluetooth advice ($language)',
      () {
        for (final reason in PrinterFailure.values) {
          if (!reason.name.startsWith(RegExp('usb|lan'))) continue;
          expect(
            printFailureText(l10n, reason).toLowerCase(),
            isNot(matches('bluetooth|baterai|battery')),
            reason: '$reason',
          );
        }
      },
    );

    // Pairing words the same reasons for what was being tried there.
    test('the pairing fallback is left as it is ($language)', () {
      expect(
        printerFailureText(
          l10n,
          PrinterFailure.notConnected,
          fallback: l10n.printerPairFailed,
        ),
        l10n.printerPairFailed,
      );
    });
  }
}
