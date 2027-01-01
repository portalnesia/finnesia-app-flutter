/*
 * Copyright (c) Portalnesia - All Rights Reserved
 * Unauthorized copying of this file, via any medium is strictly prohibited
 * Proprietary and confidential
 * Written by Putu Aditya <aditya@portalnesia.com>
 */

import 'dart:typed_data';

import 'package:flutter_test/flutter_test.dart';
import 'package:pn_types/src/native/printer_fake.dart';
import 'package:pn_types/src/native/printer_port.dart';
import 'package:pos/native/printer/printer_android.dart';

void main() {
  late FakePrinter bluetooth;
  late FakePrinter usb;
  late FakePrinter lan;
  late AndroidPrinter printer;
  final bytes = Uint8List.fromList([1, 2, 3]);

  setUp(() {
    bluetooth = FakePrinter();
    usb = FakePrinter();
    lan = FakePrinter();
    printer = AndroidPrinter(bluetooth: bluetooth, usb: usb, lan: lan);
  });

  for (final (address, pick) in [
    ('AA:BB:CC:DD:EE:FF', () => bluetooth),
    ('usb:0416:5011', () => usb),
    ('usbpath:0416:5011:/dev/bus/usb/001/002', () => usb),
    ('lan:192.168.1.50:9100', () => lan),
  ]) {
    test('$address goes to its own link only', () async {
      await printer.connect(address);
      await printer.write(bytes);

      final used = pick();
      expect(used.written, [bytes]);
      for (final other in [bluetooth, usb, lan]) {
        if (identical(other, used)) continue;
        expect(other.operations, isNot(contains(PrinterOp.connect)));
        expect(other.written, isEmpty);
      }
    });
  }

  test('a scan asks the link it names, Bluetooth when it names none', () async {
    await printer.scan();
    await printer.scan(link: PrinterLink.usb);

    expect(bluetooth.scanDurations, [defaultPrinterScanDuration]);
    expect(usb.scanDurations, hasLength(1));
  });

  // The Bluetooth link is held between prints, which also keeps every other device off the printer.
  test('moving to another link lets go of the one before', () async {
    await printer.connect('AA:BB');
    await printer.connect('usb:0416:5011');

    expect(bluetooth.connectedAddress, isNull);
  });

  test('printing over the same link again does not drop it', () async {
    await printer.connect('AA:BB');
    await printer.write(bytes);
    await printer.connect('AA:BB');

    expect(bluetooth.operations, [
      PrinterOp.connect,
      PrinterOp.write,
      PrinterOp.connect,
    ]);
  });

  test(
    'disconnect lets go of Bluetooth even before anything printed',
    () async {
      await printer.disconnect();

      expect(bluetooth.operations, [PrinterOp.disconnect]);
    },
  );
}
