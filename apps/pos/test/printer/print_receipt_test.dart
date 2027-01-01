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
import 'package:pn_pos/src/pos_cart.dart';
import 'package:pn_pos/src/pos_escpos_format.dart' show BillSale;
import 'package:pn_pos/src/pos_pending_sale.dart';
import 'package:pn_pos/src/pos_receipt_logo.dart';
import 'package:pn_types/src/native/print_queue_fake.dart';
import 'package:pn_types/src/native/printer_fake.dart';
import 'package:pn_types/src/native/store_fake.dart';
import 'package:pn_types/src/pos.dart';
import 'package:pn_types/src/product.dart';
import 'package:pos/l10n/app_localizations.dart';
import 'package:pos/printer/print_receipt.dart';
import 'package:pos/printer/printer_service.dart';
import 'package:pos/printer/receipt.dart';
import 'package:pos/printer/receipt_logo.dart';

// The receipt logo on the tickets printed without the network: the bill and the temporary receipt
// (`plan/logo-struk-pos/SPEC.md` §1). The logo comes from the kept copy, the cashier's printer
// switch decides, and the Windows driver route draws it without handing it to the text reader.

/// A source that answers [logo] and records what it was asked with.
class FixedLogo implements ReceiptLogoSource {
  FixedLogo(this.logo);

  final PrintLogo? logo;
  final asked = <PrinterFormatSettings>[];

  @override
  Future<PrintLogo?> forPrint(PrinterFormatSettings format) async {
    asked.add(format);
    return format.printLogo ? logo : null;
  }
}

final logoBytes = Uint8List.fromList([
  0x1b, 0x61, 0x01, 0x1d, 0x76, 0x30, 0x00, 0x01, //
  0x00, 0x01, 0x00, 0xff, 0x1b, 0x61, 0x00,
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

FakeStorePort bluetoothStore({
  bool printLogo = true,
  bool autoCutter = false,
}) => FakeStorePort({
  printerKey: jsonEncode({'address': 'AA:BB', 'name': 'Kasir'}),
  printerFormatSettingsKey: jsonEncode({
    'columns': 32,
    'autoCutter': autoCutter,
    'tearFeedLines': 6,
    'printLogo': printLogo,
  }),
});

FakeStorePort windowsStore({required String format}) => FakeStorePort({
  printerOutputModeKey: 'windows_queue',
  windowsPrinterQueueKey: jsonEncode({'id': office.id, 'name': office.name}),
  windowsQueueFormatKey: format,
});

const BillSale bill = (
  printedAt: '2026-12-19T10:00:00Z',
  outletName: 'Outlet Pusat',
  cashierName: 'Budi',
  customerName: 'Andi',
  tableNumber: null,
  queueNumber: null,
  subtotal: 10000,
  discountAmount: 0,
  discountPercent: 0,
  taxAmount: 0,
  grandTotal: 10000,
  invoiceItems: null,
  taxItems: null,
  promotionDiscountAmount: null,
  promotions: null,
);

PendingSale pending() => buildPendingSale(
  clientRef: '01J0000000000000000000000A',
  companyId: 'co_1',
  outletId: 'out_1',
  cashierId: 'user_1',
  shiftId: 'shift_1',
  transactionDate: '2026-12-19',
  lines: const [
    CartLine(
      id: 'l1',
      product: Product(id: 'p1', name: 'Kopi', unitId: 'u', sellPrice: 10000),
      qty: 1,
    ),
  ],
  payments: const [POSTenderDTO(method: 'CASH', amount: 10000)],
  discountAmount: 0,
  outletName: 'Outlet Pusat',
  cashierName: 'Budi',
  now: DateTime.utc(2026, 12, 19, 10),
);

bool hasImage(Uint8List pdf) =>
    String.fromCharCodes(pdf).contains('/Subtype/Image');

void main() {
  // The driver route loads its fonts from the asset bundle.
  TestWidgetsFlutterBinding.ensureInitialized();
  final l10n = lookupL10n(const Locale('id'));

  setUpAll(() async {
    initializePosNumberFormat();
    await initializePosDateTime();
    useFixedLocalZone(Duration.zero);
  });

  Future<void> printTheBill(
    FakeStorePort store, {
    FakePrinter? printer,
    FakePrintQueuePort? printQueue,
    ReceiptLogoSource? receiptLogo,
    TargetPlatform platform = TargetPlatform.android,
  }) => printBill(
    bill,
    outletId: 'out_1',
    printer: printer ?? FakePrinter(),
    printQueue: printQueue ?? FakePrintQueuePort([office]),
    store: store,
    l10n: l10n,
    platform: platform,
    receiptLogo: receiptLogo,
    companyName: null,
  );

  group('printBill', () {
    test(
      'the logo goes right after the ticket start, over Bluetooth',
      () async {
        final printer = FakePrinter();
        final source = FixedLogo(logo());

        await printTheBill(
          bluetoothStore(),
          printer: printer,
          receiptLogo: source,
        );

        final sent = printer.written.single;
        final start = [0x1b, 0x40, 0x0a, 0x0a];
        expect(sent.sublist(0, start.length), start);
        expect(
          sent.sublist(start.length, start.length + logoBytes.length),
          logoBytes,
        );
        expect(source.asked.single.columns, 32);
      },
    );

    // A company that never chose a logo, a tablet that has none kept, or an app without the copy:
    // the bill prints what it printed before logos existed.
    test('without a logo the bytes are the ones printed before', () async {
      for (final source in [null, FixedLogo(null)]) {
        final printer = FakePrinter();

        await printTheBill(
          bluetoothStore(),
          printer: printer,
          receiptLogo: source,
        );

        expect(
          printer.written.single,
          billBytesFor(bill, l10n: l10n, columns: 32, tearFeedLines: 6),
        );
      }
    });

    test('the printer switch turned off prints without the logo', () async {
      final printer = FakePrinter();

      await printTheBill(
        bluetoothStore(printLogo: false),
        printer: printer,
        receiptLogo: FixedLogo(logo()),
      );

      expect(
        printer.written.single,
        billBytesFor(bill, l10n: l10n, columns: 32, tearFeedLines: 6),
      );
    });

    test(
      'a Windows queue printing RAW gets the same bytes, logo included',
      () async {
        final printQueue = FakePrintQueuePort([office]);

        await printTheBill(
          windowsStore(format: 'escpos'),
          printQueue: printQueue,
          receiptLogo: FixedLogo(logo()),
          platform: TargetPlatform.windows,
        );

        final sent = printQueue.rawPrinted.single.bytes;
        expect(sent.sublist(4, 4 + logoBytes.length), logoBytes);
      },
    );

    // The driver route reads the text back out of the bytes and refuses a picture command, so the
    // logo is drawn from its PNG instead.
    test(
      'the Windows driver route draws the logo, and does not fail on it',
      () async {
        final printQueue = FakePrintQueuePort([office]);

        await printTheBill(
          windowsStore(format: 'pdf'),
          printQueue: printQueue,
          receiptLogo: FixedLogo(logo()),
          platform: TargetPlatform.windows,
        );

        expect(hasImage(printQueue.printed.single.bytes), isTrue);
      },
    );
  });

  group('printPendingReceipt', () {
    test('the temporary receipt carries the logo too', () async {
      final printer = FakePrinter();

      await printPendingReceipt(
        pending(),
        printer: printer,
        printQueue: FakePrintQueuePort([office]),
        store: bluetoothStore(autoCutter: true),
        l10n: l10n,
        platform: TargetPlatform.android,
        receiptLogo: FixedLogo(logo()),
        companyName: null,
      );

      final sent = printer.written.single;
      expect(sent.sublist(0, 2), [0x1b, 0x40]);
      expect(sent.sublist(2, 2 + logoBytes.length), logoBytes);
    });

    test('the Windows driver route draws it', () async {
      final printQueue = FakePrintQueuePort([office]);

      await printPendingReceipt(
        pending(),
        printer: FakePrinter(),
        printQueue: printQueue,
        store: windowsStore(format: 'pdf'),
        l10n: l10n,
        platform: TargetPlatform.windows,
        receiptLogo: FixedLogo(logo()),
        companyName: null,
      );

      expect(hasImage(printQueue.printed.single.bytes), isTrue);
    });
  });
}
