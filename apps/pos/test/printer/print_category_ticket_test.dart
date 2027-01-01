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
import 'package:pn_pos/src/format.dart';
import 'package:pn_pos/src/datetime.dart';
import 'package:pn_pos/src/pos_addon.dart';
import 'package:pn_pos/src/pos_cart.dart';
import 'package:pn_pos/src/pos_print_category.dart';
import 'package:pn_pos/src/pos_receipt_logo.dart';
import 'package:pn_types/src/native/print_queue_fake.dart';
import 'package:pn_types/src/native/printer_fake.dart';
import 'package:pn_types/src/native/store_fake.dart';
import 'package:pos/l10n/app_localizations.dart';
import 'package:pos/printer/print_category_ticket.dart';
import 'package:pos/printer/printer_service.dart';
import 'package:pos/printer/receipt_logo.dart';

import '../support/menu_options.dart';

// The kitchen/bar ticket is a POS ticket like the receipt, so the receipt logo heads it too
// (`plan/logo-struk-pos/SPEC.md` §1).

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

final CategoryGroup group = (
  key: 'c1',
  name: 'Makanan',
  lines: TicketLines.plain(const [
    (
      id: 'l1',
      name: 'Nasi Goreng',
      quantity: 2,
      unit: null,
      categoryKey: 'c1',
      categoryName: 'Makanan',
      note: null,
    ),
  ]),
);

/// The ticket as a kitchen reads it: its text rows, without the control bytes.
Future<List<String>> ticketRows(CategoryGroup group, L10n l10n) async {
  final printer = FakePrinter();
  await printCategoryTicket(
    group,
    printer: printer,
    printQueue: FakePrintQueuePort([office]),
    store: FakeStorePort({
      printerKey: jsonEncode({'address': 'AA:BB', 'name': 'Dapur'}),
    }),
    l10n: l10n,
    platform: TargetPlatform.android,
  );
  return String.fromCharCodes(printer.written.single)
      .split('\n')
      .map((row) => row.replaceAll(RegExp(r'[\x00-\x1f]'), '').trimRight())
      .toList();
}

void main() {
  // A ticket writes its quantities as the receipt does; the app loads this at boot.
  setUpAll(initializePosNumberFormat);

  _menusWithAddons();
  _logo();
}

void _menusWithAddons() {
  final id = lookupL10n(const Locale('id'));
  final en = lookupL10n(const Locale('en'));

  setUpAll(() async {
    await initializePosDateTime();
    useFixedLocalZone(Duration.zero);
  });

  List<CategoryGroup> tickets(List<CartLine> lines) =>
      groupByCategory(cartLinesWithCategory(lines, 'Lainnya'));

  test('four pizzas ordered differently stay four orders on one ticket, each '
      'with its own add-ons', () async {
    var lines = const <CartLine>[];
    for (final selection in [
      picks(eggs: 2),
      picks(cheeses: 1),
      picks(mild: true),
      emptyMenuSelection,
    ]) {
      lines = addMenuToCart(lines, pizza, selection, 1);
    }

    final groups = tickets(lines);
    expect(groups.map((g) => g.name), ['Makanan']);
    final rows = await ticketRows(groups.single, id);

    expect(rows.where((r) => r.contains('Margherita Pizza')), hasLength(4));
    final from = rows.indexWhere((r) => r.contains('Margherita Pizza'));
    expect(rows.skip(from).take(7), [
      contains('Margherita Pizza'),
      contains('+ 2x Telur'),
      contains('Margherita Pizza'),
      contains('+ 1x Keju'),
      contains('Margherita Pizza'),
      contains('- Tidak pedas'),
      contains('Margherita Pizza'),
    ]);
  });

  test('a drink of its own category goes to the bar, named for its menu, and '
      'not to the kitchen', () async {
    final groups = tickets(
      addMenuToCart(const [], pizza, picks(freeTea: true, eggs: 1), 2),
    );

    expect(groups.map((g) => g.name), unorderedEquals(['Makanan', 'Minuman']));
    final bar = groups.firstWhere((g) => g.name == 'Minuman');
    final kitchen = groups.firstWhere((g) => g.name == 'Makanan');

    final barRows = await ticketRows(bar, id);
    expect(barRows, contains(contains('Es Teh')));
    expect(barRows, contains('  untuk Margherita Pizza'));
    expect(barRows.join('\n'), isNot(contains('Telur')));
    expect(await ticketRows(bar, en), contains('  for Margherita Pizza'));
    expect(
      (await ticketRows(kitchen, id)).join('\n'),
      isNot(contains('Es Teh')),
    );
  });

  test('a category that only has add-ons on their menu ticket gets no ticket '
      'of its own', () {
    final toppedTea = addMenuToCart(const [], tea, picks(eggs: 1), 1);

    expect(tickets(toppedTea).map((g) => g.name), ['Minuman']);
  });
}

void _logo() {
  TestWidgetsFlutterBinding.ensureInitialized();
  final l10n = lookupL10n(const Locale('id'));

  setUpAll(() async {
    await initializePosDateTime();
    useFixedLocalZone(Duration.zero);
  });

  test('the logo heads the ticket, right after its start', () async {
    final printer = FakePrinter();

    await printCategoryTicket(
      group,
      printer: printer,
      printQueue: FakePrintQueuePort([office]),
      store: FakeStorePort({
        printerKey: jsonEncode({'address': 'AA:BB', 'name': 'Dapur'}),
        printerFormatSettingsKey: jsonEncode({
          'columns': 32,
          'autoCutter': true,
          'tearFeedLines': 6,
        }),
      }),
      l10n: l10n,
      platform: TargetPlatform.android,
      receiptLogo: FixedLogo(logo()),
    );

    final sent = printer.written.single;
    expect(sent.sublist(0, 2), [0x1b, 0x40]);
    expect(sent.sublist(2, 2 + logoBytes.length), logoBytes);
  });

  test('without a logo the ticket starts with its title, as before', () async {
    final printer = FakePrinter();

    await printCategoryTicket(
      group,
      printer: printer,
      printQueue: FakePrintQueuePort([office]),
      store: FakeStorePort({
        printerKey: jsonEncode({'address': 'AA:BB', 'name': 'Dapur'}),
        printerFormatSettingsKey: jsonEncode({
          'columns': 32,
          'autoCutter': true,
          'tearFeedLines': 6,
          'printLogo': false,
        }),
      }),
      l10n: l10n,
      platform: TargetPlatform.android,
      receiptLogo: FixedLogo(logo()),
    );

    // Initialise, then centring for the title: no picture between them.
    expect(printer.written.single.sublist(0, 5), [
      0x1b,
      0x40,
      0x1b,
      0x61,
      0x01,
    ]);
  });

  test(
    'the Windows driver route draws the logo, and does not fail on it',
    () async {
      final printQueue = FakePrintQueuePort([office]);

      await printCategoryTicket(
        group,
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
