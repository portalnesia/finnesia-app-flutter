/*
 * Copyright (c) Portalnesia - All Rights Reserved
 * Unauthorized copying of this file, via any medium is strictly prohibited
 * Proprietary and confidential
 * Written by Putu Aditya <aditya@portalnesia.com>
 */

import 'dart:typed_data';

import 'package:flutter_test/flutter_test.dart';
import 'package:pn_types/src/native/printer_port.dart';
import 'package:pos/native/printer/printer_usb.dart';
import 'package:pos/native/printer/usb_host.dart';

import '../../support/fake_usb_host.dart';

void main() {
  const bulkOut = (isOut: true, isBulk: true);
  const bulkIn = (isOut: false, isBulk: true);
  const interruptOut = (isOut: true, isBulk: false);

  Matcher throwsPrinter(PrinterFailure reason) => throwsA(
    isA<PrinterException>().having((e) => e.reason, 'reason', reason),
  );

  Uint8List bytesOf(int length) =>
      Uint8List.fromList([for (var i = 0; i < length; i++) i % 251]);

  group('where to write', () {
    test('the bulk OUT endpoint of the printer interface', () {
      expect(pickUsbTarget(usbPrinter().configurations), (
        configuration: 0,
        interface: 0,
        endpoint: 1,
      ));
    });

    // A printer with a cash drawer board or a keyboard puts something else first.
    test('a printer interface wins over a vendor one listed before it', () {
      expect(
        pickUsbTarget([
          [
            usbInterface(classCode: 255),
            usbInterface(id: 1, endpoints: [bulkOut]),
          ],
        ]),
        (configuration: 0, interface: 1, endpoint: 0),
      );
    });

    test('a printer interface in a later configuration wins too', () {
      expect(
        pickUsbTarget([
          [usbInterface(classCode: 255)],
          [usbInterface()],
        ]),
        (configuration: 1, interface: 0, endpoint: 1),
      );
    });

    // Alternate settings are entries of their own, with the same id.
    test('the alternate setting that has the endpoint', () {
      expect(
        pickUsbTarget([
          [
            usbInterface(endpoints: []),
            usbInterface(alternate: 1, endpoints: [bulkIn, bulkOut]),
          ],
        ]),
        (configuration: 0, interface: 1, endpoint: 1),
      );
    });

    test('a vendor interface when there is no printer one', () {
      expect(
        pickUsbTarget([
          [usbInterface(classCode: 3), usbInterface(id: 1, classCode: 255)],
        ]),
        (configuration: 0, interface: 1, endpoint: 1),
      );
    });

    test('nowhere, for a device without a bulk OUT endpoint', () {
      expect(
        pickUsbTarget([
          [
            usbInterface(endpoints: [bulkIn, interruptOut]),
            usbInterface(id: 1, classCode: 8),
          ],
        ]),
        isNull,
      );
      expect(pickUsbTarget(const []), isNull);
    });
  });

  group('scan', () {
    test('lists what may be a printer, printer-class devices first', () async {
      final printer = UsbPrinter(
        FakeUsbHost([
          usbPrinter(
            path: '/a',
            name: 'Vendor',
            configurations: [
              [usbInterface(classCode: 255)],
            ],
          ),
          usbPrinter(
            path: '/b',
            name: 'Mouse',
            configurations: [
              [usbInterface(classCode: 3)],
            ],
          ),
          usbPrinter(path: '/c', name: 'EPPOS'),
        ]),
      );

      final found = await printer.scan();

      expect(found.map((device) => device.name), ['EPPOS', 'Vendor']);
    });

    test('nothing plugged in is an answer, not a failure', () async {
      expect(await UsbPrinter(FakeUsbHost()).scan(), isEmpty);
    });
  });

  group('connect', () {
    test('asks for permission once, and opens the printer', () async {
      final host = FakeUsbHost([usbPrinter(permitted: false, serial: 'S1')]);
      final printer = UsbPrinter(host);
      final found = (await printer.scan()).single;

      final connected = await printer.connect(found.address);
      await printer.disconnect();
      await printer.connect(connected.address);

      expect(host.asked, hasLength(1));
      expect(host.opened, hasLength(2));
      expect(connected.name, 'POS80 Printer');
    });

    // The path changes with every plug, so a saved one would point at nothing, or at another device.
    test('the address it gives back names the printer, not its path', () async {
      final host = FakeUsbHost([usbPrinter(serial: 'S:1')]);
      final printer = UsbPrinter(host);

      final connected = await printer.connect(
        (await printer.scan()).single.address,
      );

      expect(connected.address, 'usb:0416:5011:S:1');
      host.attached[0] = usbPrinter(
        path: '/dev/bus/usb/001/009',
        serial: 'S:1',
      );
      await printer.connect(connected.address);
      expect(host.opened.last.$1, '/dev/bus/usb/001/009');
    });

    test('a printer without a serial number is known by its ids', () async {
      final host = FakeUsbHost([usbPrinter()]);

      final connected = await UsbPrinter(host).connect('usb:0416:5011');

      expect(connected.address, 'usb:0416:5011');
    });

    test('picks the saved one of two printers of the same model', () async {
      final host = FakeUsbHost([
        usbPrinter(path: '/kitchen', serial: 'K', permitted: false),
        usbPrinter(path: '/till', serial: 'T', permitted: false),
      ]);

      await UsbPrinter(host).connect('usb:0416:5011:T');

      expect(host.opened.single.$1, '/till');
    });

    test('picks the one chosen from the list, not its twin', () async {
      final host = FakeUsbHost([
        usbPrinter(path: '/one'),
        usbPrinter(path: '/two'),
      ]);
      final printer = UsbPrinter(host);

      await printer.connect((await printer.scan()).last.address);

      expect(host.opened.single.$1, '/two');
    });

    test('a refused permission says so, and opens nothing', () async {
      final host = FakeUsbHost([usbPrinter(permitted: false)])..allow = false;

      await expectLater(
        UsbPrinter(host).connect('usb:0416:5011'),
        throwsPrinter(PrinterFailure.usbPermissionDenied),
      );
      expect(host.opened, isEmpty);
    });

    test('a pulled cable or another printer is not found', () async {
      for (final attached in [
        <UsbDeviceInfo>[],
        [usbPrinter(productId: 1)],
        [usbPrinter(serial: 'other')],
      ]) {
        await expectLater(
          UsbPrinter(FakeUsbHost(attached)).connect('usb:0416:5011:mine'),
          throwsPrinter(PrinterFailure.usbNotFound),
        );
      }
    });

    test('an address that is not a USB one is not found', () async {
      for (final address in ['', 'AA:BB', 'usb:', 'usb:zz:5011', 'lan:1:2']) {
        await expectLater(
          UsbPrinter(FakeUsbHost([usbPrinter()])).connect(address),
          throwsPrinter(PrinterFailure.usbNotFound),
          reason: address,
        );
      }
    });

    test('a device with nowhere to write is not a printer', () async {
      final host = FakeUsbHost([
        usbPrinter(
          configurations: [
            [
              usbInterface(endpoints: [bulkIn]),
            ],
          ],
        ),
      ]);

      await expectLater(
        UsbPrinter(host).connect('usb:0416:5011'),
        throwsPrinter(PrinterFailure.usbNotPrinter),
      );
      expect(host.opened, isEmpty);
    });

    test('a printer held by another app, and one pulled as it opens', () async {
      for (final (failure, reason) in [
        (UsbHostFailure.busy, PrinterFailure.usbBusy),
        (UsbHostFailure.failed, PrinterFailure.usbBusy),
        (UsbHostFailure.gone, PrinterFailure.usbNotFound),
      ]) {
        final host = FakeUsbHost([usbPrinter()])
          ..openFailure = UsbHostException(failure);

        await expectLater(
          UsbPrinter(host).connect('usb:0416:5011'),
          throwsPrinter(reason),
        );
      }
    });
  });

  group('write', () {
    Future<(FakeUsbHost, UsbPrinter)> connected() async {
      final host = FakeUsbHost([usbPrinter()]);
      final printer = UsbPrinter(host);
      await printer.connect('usb:0416:5011');
      return (host, printer);
    }

    test('sends every byte in order, in pieces with a time limit', () async {
      final (host, printer) = await connected();
      final bytes = bytesOf(usbChunkBytes * 2 + 7);

      await printer.write(bytes);

      expect(host.chunks.map((chunk) => chunk.length), [
        usbChunkBytes,
        usbChunkBytes,
        7,
      ]);
      expect([for (final chunk in host.chunks) ...chunk], bytes);
      expect(host.timeouts.toSet(), {usbChunkTimeout});
    });

    test('what a write left behind goes out with the next', () async {
      final (host, printer) = await connected();
      host.mostPerWrite = 3000;
      final bytes = bytesOf(usbChunkBytes + 100);

      await printer.write(bytes);

      expect([for (final chunk in host.chunks) ...chunk], bytes);
    });

    test('no bytes write nothing', () async {
      final (host, printer) = await connected();

      await printer.write(Uint8List(0));

      expect(host.chunks, isEmpty);
    });

    // Out of paper, or the cover open: the printer is there and stops reading.
    test('a printer that stops reading fails the print', () async {
      final (host, printer) = await connected();
      host.writesBeforeFailure = 1;

      await expectLater(
        printer.write(bytesOf(usbChunkBytes * 3)),
        throwsPrinter(PrinterFailure.usbPrintFailed),
      );
      expect(host.chunks, hasLength(1));
    });

    test('a write that takes nothing does not loop forever', () async {
      final (host, printer) = await connected();
      host.mostPerWrite = 0;

      await expectLater(
        printer.write(bytesOf(10)),
        throwsPrinter(PrinterFailure.usbPrintFailed),
      );
    });

    test('a cable pulled partway reads as not found', () async {
      final (host, printer) = await connected();
      host
        ..writesBeforeFailure = 1
        ..onWriteFailure = host.attached.clear;

      await expectLater(
        printer.write(bytesOf(usbChunkBytes * 3)),
        throwsPrinter(PrinterFailure.usbNotFound),
      );
    });

    test('nothing is written without a printer open', () async {
      await expectLater(
        UsbPrinter(FakeUsbHost([usbPrinter()])).write(bytesOf(3)),
        throwsPrinter(PrinterFailure.usbPrintFailed),
      );
    });
  });

  test('disconnect lets go of the printer', () async {
    final host = FakeUsbHost([usbPrinter()]);
    final printer = UsbPrinter(host);
    await printer.connect('usb:0416:5011');

    await printer.disconnect();

    expect(host.isOpen, isFalse);
    await expectLater(
      printer.write(bytesOf(3)),
      throwsPrinter(PrinterFailure.usbPrintFailed),
    );
  });

  group('what the list shows under the name', () {
    test('the ids, without the path or the serial number', () {
      expect(
        usbAddressLabel('usbpath:0416:5011:/dev/bus/usb/001/002'),
        'USB 0416:5011',
      );
      expect(usbAddressLabel('usb:0416:5011:S:1'), 'USB 0416:5011');
    });
  });
}
