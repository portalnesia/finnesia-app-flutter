/*
 * Copyright (c) Portalnesia - All Rights Reserved
 * Unauthorized copying of this file, via any medium is strictly prohibited
 * Proprietary and confidential
 * Written by Putu Aditya <aditya@portalnesia.com>
 */

import 'dart:typed_data';

import 'package:pn_types/src/native/printer_port.dart';
import 'package:pos/native/printer/printer_lan.dart';
import 'package:pos/native/printer/printer_usb.dart';

/// The printer of an Android tablet: hands each call to the link its address names. What prints
/// does not have to know which one the cashier chose.
class AndroidPrinter implements PrinterPort {
  AndroidPrinter({
    required this._bluetooth,
    required this._usb,
    required this._lan,
  }) : _current = _bluetooth;

  final PrinterPort _bluetooth;
  final PrinterPort _usb;
  final PrinterPort _lan;

  /// The link last connected over.
  PrinterPort _current;

  @override
  Future<List<PrinterDevice>> scan({
    Duration duration = defaultPrinterScanDuration,
    PrinterLink link = PrinterLink.bluetooth,
  }) => switch (link) {
    PrinterLink.bluetooth => _bluetooth,
    PrinterLink.usb => _usb,
    PrinterLink.lan => _lan,
  }.scan(duration: duration, link: link);

  @override
  Future<PrinterDevice> connect(String address) async {
    final next = isUsbAddress(address)
        ? _usb
        : isLanAddress(address)
        ? _lan
        : _bluetooth;
    if (!identical(next, _current)) {
      final previous = _current;
      _current = next;
      await previous.disconnect();
    }
    return next.connect(address);
  }

  @override
  Future<void> write(Uint8List bytes) => _current.write(bytes);

  @override
  Future<void> disconnect() => _current.disconnect();
}
