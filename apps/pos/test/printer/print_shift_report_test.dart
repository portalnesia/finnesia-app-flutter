/*
 * Copyright (c) Portalnesia - All Rights Reserved
 * Unauthorized copying of this file, via any medium is strictly prohibited
 * Proprietary and confidential
 * Written by Putu Aditya <aditya@portalnesia.com>
 */

import 'dart:convert';
import 'dart:ui';

import 'package:flutter/foundation.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:image/image.dart' as img;
import 'package:pn_pos/src/datetime.dart';
import 'package:pn_pos/src/format.dart';
import 'package:pn_pos/src/pos_receipt_logo.dart';
import 'package:pn_types/src/api/client.dart';
import 'package:pn_types/src/api/transport.dart';
import 'package:pn_types/src/api/transport_fake.dart';
import 'package:pn_types/src/native/print_queue_fake.dart';
import 'package:pn_types/src/native/printer_fake.dart';
import 'package:pn_types/src/native/store_fake.dart';
import 'package:pn_types/src/pos_shift.dart';
import 'package:pos/l10n/app_localizations.dart';
import 'package:pos/printer/print_shift_report.dart';
import 'package:pos/printer/printer_service.dart';
import 'package:pos/printer/receipt_logo.dart';

// The shift report is a POS ticket like the receipt, so the receipt logo heads it too, including a
// report printed again from the shift history (`plan/logo-struk-pos/SPEC.md` §1).

class FixedLogo implements ReceiptLogoSource {
  FixedLogo(this.logo);

  final PrintLogo? logo;

  @override
  Future<PrintLogo?> forPrint(PrinterFormatSettings format) async =>
      format.printLogo ? logo : null;
}

final logoBytes = Uint8List.fromList([
  0x1b,
  0x61,
  0x01,
  0x1d,
  0x76,
  0x30,
  0x00,
]);

PrintLogo logo() => (
  escpos: logoBytes,
  png: img.encodePng(
    img.Image(width: 8, height: 4)..clear(img.ColorRgb8(0, 0, 0)),
  ),
  width: 256,
  height: 128,
);

const office = (
  id: 'windows-printer://office',
  name: 'Office Laser',
  isDefault: false,
  isAvailable: true,
);

const summary = ShiftSummaryResponse(
  shiftId: 's1',
  number: 'SH-0001',
  status: ShiftStatus.closed,
  outletId: 'out_1',
  cashierId: 'user_1',
  cashierName: 'Budi',
  openedAt: '2026-09-20T01:00:00Z',
  totalTransactions: 1,
  totalSales: 10000,
  openingCash: 0,
  expectedCash: 10000,
  cashIn: 0,
  cashOut: 0,
  cashDrop: 0,
  salesByMethod: {'CASH': 10000},
  nonCashTenders: [],
  productSales: [],
);

/// A client whose settings read fails: the report still prints, without the optional parts.
ApiClient offlineClient() {
  final transport = FakeApiTransport()..fail(TransportException('offline'));
  return ApiClient(transport: transport, language: () => 'id');
}

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();
  final l10n = lookupL10n(const Locale('id'));

  setUpAll(() async {
    initializePosNumberFormat();
    await initializePosDateTime();
    useFixedLocalZone(Duration.zero);
  });

  test('the logo heads the report, right after its start', () async {
    final printer = FakePrinter();

    await printShiftReport(
      summary,
      client: offlineClient(),
      printer: printer,
      printQueue: FakePrintQueuePort([office]),
      store: FakeStorePort({
        printerKey: jsonEncode({'address': 'AA:BB', 'name': 'Kasir'}),
      }),
      l10n: l10n,
      now: DateTime.utc(2026, 9, 20, 9),
      platform: TargetPlatform.android,
      receiptLogo: FixedLogo(logo()),
    );

    final sent = printer.written.single;
    // Manual tear by default: initialise and two lines of top margin come first.
    expect(sent.sublist(0, 4), [0x1b, 0x40, 0x0a, 0x0a]);
    expect(sent.sublist(4, 4 + logoBytes.length), logoBytes);
  });

  test(
    'the Windows driver route draws the logo, and does not fail on it',
    () async {
      final printQueue = FakePrintQueuePort([office]);

      await printShiftReport(
        summary,
        client: offlineClient(),
        printer: FakePrinter(),
        printQueue: printQueue,
        store: FakeStorePort({
          printerOutputModeKey: 'windows_queue',
          windowsPrinterQueueKey: jsonEncode({
            'id': office.id,
            'name': office.name,
          }),
          windowsQueueFormatKey: 'pdf',
        }),
        l10n: l10n,
        now: DateTime.utc(2026, 9, 20, 9),
        platform: TargetPlatform.windows,
        receiptLogo: FixedLogo(logo()),
      );

      expect(
        String.fromCharCodes(printQueue.printed.single.bytes),
        contains('/Subtype/Image'),
      );
    },
  );
}
