/*
 * Copyright (c) Portalnesia - All Rights Reserved
 * Unauthorized copying of this file, via any medium is strictly prohibited
 * Proprietary and confidential
 * Written by Putu Aditya <aditya@portalnesia.com>
 */

import 'dart:convert';

import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:pn_types/src/native/printer_fake.dart';
import 'package:pn_types/src/native/printer_port.dart';
import 'package:pos/printer/printer_service.dart';
import 'package:pos/screens/menu/lan_printer_sheet.dart';

import '../../support/boot_rig.dart';
import '../../support/real_text.dart';
import 'menu_screen_test.dart' show pumpMenu;

// The printer card on Android: Bluetooth, a USB cable, or the network.

const kitchen = PrinterDevice(address: 'AA:BB', name: 'Dapur');
const eppos = PrinterDevice(
  address: 'usbpath:0416:5011:/dev/bus/usb/001/002',
  name: 'EPPOS A820UL',
);

String stored(String address, String name) =>
    jsonEncode({'address': address, 'name': name});

Future<PrinterMode?> modeOf(Rig rig) =>
    readPrinterMode(rig.store, platform: TargetPlatform.android);

Future<void> tap(WidgetTester tester, Finder finder) async {
  await tester.ensureVisible(finder);
  await tester.pumpAndSettle();
  await tester.tap(finder);
  await tester.pumpAndSettle();
}

Finder get host => find.byKey(const Key('lan-host'));
Finder get port => find.byKey(const Key('lan-port'));
Finder get connect => find.widgetWithText(FilledButton, 'Sambungkan');

void main() {
  testWidgets('a tablet paired before there was a choice stays on Bluetooth', (
    tester,
  ) async {
    await pumpMenu(tester, savedPrinter: kitchen);

    final kinds = tester.widget<SegmentedButton<PrinterMode>>(
      find.byType(SegmentedButton<PrinterMode>),
    );
    expect(kinds.segments.map((s) => s.value), [
      PrinterMode.bluetooth,
      PrinterMode.usb,
      PrinterMode.lan,
    ]);
    expect(kinds.selected, {PrinterMode.bluetooth});
    expect(find.text('Dapur'), findsOneWidget);
  });

  testWidgets('switching kinds keeps every printer, and its settings', (
    tester,
  ) async {
    final rig = await pumpMenu(
      tester,
      savedPrinter: kitchen,
      extraStored: {
        usbPrinterKey: stored('usb:0416:5011', ''),
        lanPrinterKey: stored('lan:10.0.0.9:9100', '10.0.0.9:9100'),
      },
    );

    await tap(tester, find.text('Kabel USB'));
    expect(find.text('Printer USB'), findsOneWidget);
    expect(await modeOf(rig), PrinterMode.usb);

    await tap(tester, find.text('LAN'));
    expect(find.text('10.0.0.9:9100'), findsOneWidget);
    for (final setting in [
      'Karakter per baris',
      'Cetak logo',
      'Jarak sobek',
      'Cetak halaman tes',
    ]) {
      expect(find.text(setting), findsWidgets, reason: setting);
    }

    await tap(tester, find.text('Bluetooth'));
    expect(find.text('Dapur'), findsOneWidget);
    expect(await modeOf(rig), PrinterMode.bluetooth);
  });

  group('USB', () {
    testWidgets('lists what is plugged in at once, and keeps the one chosen', (
      tester,
    ) async {
      final rig = await pumpMenu(tester, printer: FakePrinter([eppos]));

      await tap(tester, find.text('Kabel USB'));
      expect(rig.printer.scanLinks, [PrinterLink.usb]);
      expect(find.text('USB 0416:5011'), findsOneWidget);
      await tap(tester, find.text('EPPOS A820UL'));

      expect(await modeOf(rig), PrinterMode.usb);
      expect(find.text('EPPOS A820UL'), findsOneWidget);
      expect(find.text('Ganti printer'), findsOneWidget);
    });

    testWidgets('closing the list without choosing stays on Bluetooth', (
      tester,
    ) async {
      final rig = await pumpMenu(tester, savedPrinter: kitchen);

      await tap(tester, find.text('Kabel USB'));
      expect(find.textContaining('Tidak ada printer USB'), findsOneWidget);
      await tap(tester, find.byIcon(Icons.close));

      expect(await modeOf(rig), PrinterMode.bluetooth);
      expect(find.text('Dapur'), findsOneWidget);
    });

    testWidgets('says why a printer would not open', (tester) async {
      final rig = await pumpMenu(tester, printer: FakePrinter([eppos]));
      await tap(tester, find.text('Kabel USB'));
      rig.printer.failNext(
        PrinterOp.connect,
        PrinterException(PrinterFailure.usbPermissionDenied),
      );

      await tap(tester, find.text('EPPOS A820UL'));

      expect(
        find.textContaining('Akses ke printer USB ditolak'),
        findsOneWidget,
      );
      expect(await modeOf(rig), PrinterMode.bluetooth);
    });

    testWidgets('the test page goes there, and the printer is let go', (
      tester,
    ) async {
      final rig = await pumpMenu(
        tester,
        extraStored: {
          usbPrinterKey: stored('usb:0416:5011', 'EPPOS'),
          printerOutputModeKey: 'usb',
          printerFormatSettingsKey: '{"columns": 48, "autoCutter": true}',
        },
      );

      await tap(tester, find.text('Cetak halaman tes'));

      expect(rig.printer.operations, [
        PrinterOp.connect,
        PrinterOp.write,
        PrinterOp.disconnect,
      ]);
      // GS V, the cut: the cutter setting holds for a cable too.
      expect(
        String.fromCharCodes(rig.printer.written.single),
        contains('\x1dV'),
      );
    });

    testWidgets('forgetting it leaves the Bluetooth one', (tester) async {
      final rig = await pumpMenu(
        tester,
        savedPrinter: kitchen,
        extraStored: {
          usbPrinterKey: stored('usb:0416:5011', 'EPPOS'),
          printerOutputModeKey: 'usb',
        },
      );

      await tap(tester, find.text('Lupakan printer'));
      await tap(tester, find.widgetWithText(FilledButton, 'Ya, lupakan'));

      expect(await readSavedPrinter(rig.store, mode: PrinterMode.usb), isNull);
      expect(await readSavedPrinter(rig.store), kitchen);
      expect(find.text('Belum ada printer'), findsOneWidget);
    });
  });

  group('LAN', () {
    testWidgets('tries the address typed in, and keeps it', (tester) async {
      final rig = await pumpMenu(tester);

      await tap(tester, find.text('LAN'));
      expect(find.textContaining('jaringan yang sama'), findsOneWidget);
      // Some number keyboards only have a comma.
      await tester.enterText(host, '192,168,1,50');
      await tap(tester, connect);

      final saved = await readSavedPrinter(rig.store, mode: PrinterMode.lan);
      expect(saved?.address, 'lan:192.168.1.50:9100');
      expect(rig.printer.operations, [PrinterOp.connect, PrinterOp.disconnect]);
      expect(await modeOf(rig), PrinterMode.lan);
    });

    testWidgets('a wrong address or port is said at the field', (tester) async {
      final rig = await pumpMenu(tester);
      await tap(tester, find.text('LAN'));
      expect(find.text('Isian ini wajib diisi.'), findsNothing);

      await tap(tester, connect);
      expect(find.text('Isian ini wajib diisi.'), findsOneWidget);

      await tester.enterText(host, '192.168.1');
      await tester.enterText(port, '70000');
      await tap(tester, connect);

      expect(find.textContaining('Isi alamat IP seperti'), findsOneWidget);
      expect(find.textContaining('angka 1 sampai 65535'), findsOneWidget);
      expect(rig.printer.operations, isEmpty);
    });

    testWidgets('a printer that does not answer is not kept', (tester) async {
      final rig = await pumpMenu(tester);
      await tap(tester, find.text('LAN'));
      await tester.enterText(host, '192.168.1.50');
      rig.printer.failNext(
        PrinterOp.connect,
        PrinterException(PrinterFailure.lanUnreachable),
      );

      await tap(tester, connect);

      expect(find.textContaining('Printer LAN tidak menjawab'), findsOneWidget);
      expect(await modeOf(rig), PrinterMode.bluetooth);
    });

    testWidgets('changing it starts from the saved address', (tester) async {
      await pumpMenu(
        tester,
        extraStored: {
          lanPrinterKey: stored('lan:10.0.0.9:9101', '10.0.0.9:9101'),
          printerOutputModeKey: 'lan',
        },
      );

      await tap(tester, find.text('Ganti printer'));

      expect(tester.widget<TextField>(host).controller!.text, '10.0.0.9');
      expect(tester.widget<TextField>(port).controller!.text, '9101');
    });
  });

  for (final (size, scale) in [
    (const Size(360, 740), 1.0),
    (const Size(360, 740), 1.5),
    (const Size(800, 1280), 1.0),
  ]) {
    testWidgets('everything fits at $size, text x$scale', (tester) async {
      await loadRealFonts(tester);
      await pumpMenu(tester, size: size, textScale: scale);

      await tap(tester, find.text('LAN'));
      await tester.enterText(host, '1');
      await tester.scrollUntilVisible(
        connect,
        100,
        scrollable: find
            .descendant(
              of: find.byType(LanPrinterSheet),
              matching: find.byType(Scrollable),
            )
            .first,
      );
      await tap(tester, connect);
      await tap(tester, find.byIcon(Icons.close));
      await tap(tester, find.text('Kabel USB'));

      expect(tester.takeException(), isNull);
    });
  }
}
