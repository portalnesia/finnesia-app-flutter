/*
 * Copyright (c) Portalnesia - All Rights Reserved
 * Unauthorized copying of this file, via any medium is strictly prohibited
 * Proprietary and confidential
 * Written by Putu Aditya <aditya@portalnesia.com>
 */

import 'package:pn_types/src/native/printer_port.dart';
import 'package:pos/l10n/app_localizations.dart';

/// The sentence for a printer that would not do what was asked, or [fallback] when none of the
/// reasons that have a cure of their own is the one.
///
/// Most reasons read the same wherever they happen, because the cure is the same: allow
/// Bluetooth in Settings, plug the USB cable in, check the address. The rest depend on what was
/// being attempted, so the caller says it: "could not scan" is no help to someone whose
/// printer refused to connect.
String printerFailureText(
  L10n l10n,
  PrinterFailure reason, {
  required String fallback,
}) => switch (reason) {
  PrinterFailure.permissionDenied => l10n.printerPermissionDenied,
  PrinterFailure.bluetoothOff => l10n.printerBluetoothOff,
  PrinterFailure.unsupported => l10n.printerUnsupported,
  PrinterFailure.usbNotFound => l10n.printerUsbNotFound,
  PrinterFailure.usbPermissionDenied => l10n.printerUsbPermissionDenied,
  PrinterFailure.usbBusy => l10n.printerUsbBusy,
  PrinterFailure.usbNotPrinter => l10n.printerUsbNotPrinter,
  PrinterFailure.usbPrintFailed => l10n.printerUsbPrintFailed,
  PrinterFailure.lanUnreachable => l10n.printerLanUnreachable,
  PrinterFailure.lanRefused => l10n.printerLanRefused,
  PrinterFailure.lanPrintFailed => l10n.printerLanPrintFailed,
  PrinterFailure.notConnected ||
  PrinterFailure.printFailed ||
  PrinterFailure.scanFailed => fallback,
};

/// The sentence for a print that did not come out, whatever was being printed.
///
/// A printer that cannot be reached and one that stopped halfway need different advice. Pairing
/// words these two itself, for what was being tried there ([printerFailureText]).
String printFailureText(L10n l10n, PrinterFailure reason) => printerFailureText(
  l10n,
  reason,
  fallback: reason == PrinterFailure.notConnected
      ? l10n.printerNotConnected
      : l10n.printerPrintFailed,
);

/// How long that sentence stays up: it says what to do at the printer, which takes longer to read
/// than the usual notice.
const printFailureDuration = Duration(seconds: 10);
