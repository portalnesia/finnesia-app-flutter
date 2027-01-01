/*
 * Copyright (c) Portalnesia - All Rights Reserved
 * Unauthorized copying of this file, via any medium is strictly prohibited
 * Proprietary and confidential
 * Written by Putu Aditya <aditya@portalnesia.com>
 */

import 'dart:convert';

import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:pdf/pdf.dart';
import 'package:pn_pos/src/pos_pending_sale.dart';
import 'package:pn_types/src/category.dart';
import 'package:pn_types/src/native/print_queue_fake.dart';
import 'package:pn_types/src/native/print_queue_port.dart';
import 'package:pn_types/src/native/printer_fake.dart';
import 'package:pn_types/src/native/printer_port.dart';
import 'package:pn_types/src/pos.dart';
import 'package:pn_types/src/product.dart';
import 'package:pn_types/src/session.dart';
import 'package:pn_ui/src/theme/tokens.dart';
import 'package:pos/app/app_scope.dart';
import 'package:pos/app/pos_app.dart';
import 'package:pos/printer/print_receipt.dart'
    show readCachedOutletName, saveOutletName;
import 'package:pos/printer/printer_service.dart';
import 'package:pos/screens/payment/done_screen.dart';

import '../../support/boot_rig.dart';
import '../../support/print_failures.dart';
import '../../support/routed_http.dart';

// D2: the receipt, from the screen that says the sale went through. What is on paper is
// `receipt_test`; what is here is what the button needs, and what happens when it cannot.

const kitchen = PrinterDevice(address: 'AA:BB', name: 'Dapur');
const salePath = '/api/v1/pos/sales/sale_1';
const outletPath = '/api/v1/outlets/out_1';

final signedIn = paired.copyWith(
  user: const SessionUser(id: 'user_1', name: 'Budi'),
);

Map<String, Object?> saleJson({bool full = true}) => {
  'id': 'sale_1',
  'number': 'POS-0007',
  'shift_id': 's1',
  'outlet_id': 'out_1',
  'cashier_id': 'user_1',
  'transaction_date': '2026-09-20',
  'subtotal': 50000,
  'discount_amount': 0,
  'tax_amount': 0,
  'grand_total': 50000,
  'tendered_amount': 100000,
  'change_amount': 50000,
  'status': 'POSTED',
  'created_at': '2026-09-20T03:00:00Z',
  'cashier': {'id': 'user_1', 'name': 'Budi'},
  if (full) ...{
    'payments': [
      {'id': 'p1', 'method': 'CASH', 'amount': 100000},
    ],
    'invoice': {
      'items': [
        {
          'id': 'i1',
          'quantity': 2,
          'price': 25000,
          'line_subtotal': 50000,
          'line_total': 50000,
          'product': {'id': 'p', 'name': 'Kopi Susu'},
        },
      ],
    },
  },
};

POSSale sale({bool full = true}) => POSSale.fromJson(saleJson(full: full));

/// A sale the server has not confirmed yet — what the done screen shows while it is queued.
PendingSale pendingSale() => const PendingSale(
  clientRef: 'REF-1',
  companyId: 'comp_1',
  outletId: 'out_1',
  cashierId: 'user_1',
  status: PendingSaleStatus.pending,
  paidAt: '2026-09-20T03:00:00.000Z',
  createdAt: '2026-09-20T03:00:00.000Z',
  payload: POSCheckoutDTO(
    outletId: 'out_1',
    transactionDate: '2026-09-20',
    items: [
      POSCheckoutItemDTO(
        productId: 'p',
        unitId: 'u1',
        quantity: 2,
        price: 25000,
      ),
    ],
    payments: [POSTenderDTO(method: 'CASH', amount: 100000)],
  ),
  receipt: PendingSaleReceipt(
    subtotal: 50000,
    discountAmount: 0,
    taxAmount: 0,
    grandTotal: 50000,
    tenderedAmount: 100000,
    changeAmount: 50000,
    items: [],
  ),
);

Finder get printButton => find.widgetWithText(OutlinedButton, 'Cetak struk');

/// What the receipt reads besides the sale: the outlet name and the footer of the tenant. Read on
/// every press, so a test that presses more than once needs an answer for each.
void backend(
  RoutedHttp http, {
  bool settingsReadable = true,
  bool outletReadable = true,
  bool saleReadable = true,
  String? nameMode,
}) {
  for (var i = 0; i < 4; i++) {
    if (settingsReadable) {
      http.respond(
        settingsPath,
        ok({
          'require_shift': true,
          'receipt_footer_text': 'Terima kasih',
          'receipt_name_mode': ?nameMode,
        }),
      );
    } else {
      http.fail(settingsPath);
    }
    if (outletReadable) {
      http.respond(outletPath, ok({'id': 'out_1', 'name': 'Outlet Pusat'}));
    } else {
      http.fail(outletPath);
    }
    if (saleReadable) {
      http.respond(salePath, ok(saleJson()));
    } else {
      http.fail(salePath);
    }
  }
}

Future<({Rig rig, RoutedHttp http})> pumpDone(
  WidgetTester tester, {
  POSSale? completed,
  PendingSale? pending,
  bool paired = true,
  List<PrinterDevice> nearby = const [],
  bool settingsReadable = true,
  bool outletReadable = true,
  bool saleReadable = true,
  PosSession? session,
  String? nameMode,
  Size size = const Size(1280, 800),
  double textScale = 1,
  VoidCallback? onNewSale,
}) async {
  tester.view.physicalSize = size;
  tester.view.devicePixelRatio = 1;
  tester.platformDispatcher.textScaleFactorTestValue = textScale;
  addTearDown(tester.view.reset);
  addTearDown(tester.platformDispatcher.clearTextScaleFactorTestValue);
  final http = RoutedHttp();
  backend(
    http,
    settingsReadable: settingsReadable,
    outletReadable: outletReadable,
    saleReadable: saleReadable,
    nameMode: nameMode,
  );
  final rig = Rig({
    ...storedSession(session ?? signedIn),
    if (paired)
      printerKey: jsonEncode({
        'address': kitchen.address,
        'name': kitchen.name,
      }),
  });
  rig.printer = FakePrinter(nearby);
  final done = pending == null ? completed ?? sale() : null;
  await tester.pumpWidget(
    PosApp(
      boot: () => rig.bootWith(http: http),
      language: rig.language,
      theme: rig.theme,
      screens: (
        pairing: (_) => const Text('pairing'),
        login: (_) => const Text('login'),
        till: (_) => DoneScreen(
          sale: done,
          pending: pending,
          onNewSale: onNewSale ?? () {},
        ),
      ),
    ),
  );
  await tester.pumpAndSettle();
  return (rig: rig, http: http);
}

String paper(Rig rig) => String.fromCharCodes(rig.printer.written.single);

double pdfPageWidth(List<int> bytes) {
  final match = RegExp(
    r'/MediaBox\s*\[\s*0(?:\.0)?\s+0(?:\.0)?\s+([0-9.]+)\s+([0-9.]+)\s*\]',
  ).firstMatch(String.fromCharCodes(bytes));
  if (match == null) throw StateError('PDF page has no MediaBox');
  return double.parse(match.group(1)!);
}

int asked(RoutedHttp http, String path) =>
    http.calls.where((c) => c.path.split('?').first == path).length;

Future<void> settleAsyncPrint(
  WidgetTester tester,
  FakePrintQueuePort queue, {
  required int expectedOperations,
}) async {
  // Advance both the widget-test clock and real async time for PDF font asset reads.
  for (
    var i = 0;
    i < 200 && queue.operations.length < expectedOperations;
    i++
  ) {
    await tester.pump(const Duration(milliseconds: 10));
    await tester.runAsync(
      () => Future<void>.delayed(const Duration(milliseconds: 10)),
    );
  }
  for (var i = 0; i < 5; i++) {
    await tester.pump(const Duration(milliseconds: 10));
    await tester.runAsync(
      () => Future<void>.delayed(const Duration(milliseconds: 10)),
    );
  }
  await tester.pumpAndSettle();
}

void main() {
  testWidgets('a menu prints with what it was ordered with under it, from the '
      'server and from the queue', (tester) async {
    final recorded = sale();
    final menu = recorded.invoice!.items.single;
    final completed = recorded.copyWith(
      invoice: recorded.invoice!.copyWith(
        items: [
          menu,
          menu.copyWith(
            id: 'i2',
            price: 5000,
            lineSubtotal: 10000,
            lineTotal: 10000,
            product: const SalesInvoiceItemProduct(id: 'p2', name: 'Gula Aren'),
            parentItemId: 'i1',
          ),
        ],
      ),
    );
    final queued = pendingSale();

    final online = await pumpDone(tester, completed: completed);
    await tester.tap(printButton);
    await tester.pumpAndSettle();
    expect(paper(online.rig), contains('+ Gula Aren'));

    await tester.pumpWidget(const SizedBox());
    final offline = await pumpDone(
      tester,
      pending: queued.copyWith(
        receipt: queued.receipt.copyWith(items: completed.invoice!.items),
      ),
    );
    await tester.tap(printButton);
    await tester.pumpAndSettle();
    expect(paper(offline.rig), contains('+ Gula Aren'));
  });

  const office = (
    id: 'windows-printer://office',
    name: 'Office Laser',
    isDefault: true,
    isAvailable: true,
  );
  void windowsTest(String description, WidgetTesterCallback callback) {
    testWidgets(
      description,
      callback,
      variant: const TargetPlatformVariant({TargetPlatform.windows}),
    );
  }

  group('printing it', () {
    testWidgets('sends the receipt to the printer that is paired', (
      tester,
    ) async {
      final (:rig, :http) = await pumpDone(tester);

      await tester.tap(printButton);
      await tester.pumpAndSettle();

      expect(rig.printer.connectedAddress, kitchen.address);
      final text = paper(rig);
      expect(text, contains('POS-0007'));
      expect(text, contains('Kopi Susu'));
      // The words of the shop, read for it: the name of the outlet and the footer.
      expect(text, contains('Outlet Pusat'));
      expect(text, contains('Terima kasih'));
      expect(
        text,
        contains('Terima kasih\n\nFinnesia.com\nAplikasi Kasir Otomatis\n'),
      );
      expect(find.text('Struk terkirim ke printer'), findsOneWidget);
    });

    testWidgets(
      'does not ask the server for a sale that already has its goods',
      (tester) async {
        final (:rig, :http) = await pumpDone(tester);

        await tester.tap(printButton);
        await tester.pumpAndSettle();

        expect(asked(http, salePath), 0);
      },
    );

    testWidgets('reads the sale first when it came without its goods', (
      tester,
    ) async {
      final (:rig, :http) = await pumpDone(
        tester,
        completed: sale(full: false),
      );

      await tester.tap(printButton);
      await tester.pumpAndSettle();

      expect(asked(http, salePath), 1);
      expect(paper(rig), contains('Kopi Susu'));
    });

    testWidgets('the name of the shop and the footer are optional', (
      tester,
    ) async {
      final (:rig, :http) = await pumpDone(
        tester,
        settingsReadable: false,
        outletReadable: false,
      );

      await tester.tap(printButton);
      await tester.pumpAndSettle();

      final text = paper(rig);
      expect(text, contains('Kopi Susu'));
      expect(text, isNot(contains('Outlet Pusat')));
      expect(find.text('Struk terkirim ke printer'), findsOneWidget);
    });

    // KONTRAK-POS-FLUTTER §12: the outlet's name, once read for a receipt, is kept on the tablet,
    // so the bill and a receipt printed offline can name the shop without a request.
    testWidgets('keeps the outlet name it read, for when it cannot be read', (
      tester,
    ) async {
      final (:rig, :http) = await pumpDone(tester);

      await tester.tap(printButton);
      await tester.pumpAndSettle();

      expect(paper(rig), contains('Outlet Pusat'));
      expect(await readCachedOutletName(rig.store, 'out_1'), 'Outlet Pusat');
      expect(await readCachedOutletName(rig.store, 'out_2'), isNull);
    });

    testWidgets('an outlet that cannot be read prints the name kept for it', (
      tester,
    ) async {
      final (:rig, :http) = await pumpDone(tester, outletReadable: false);
      await saveOutletName(rig.store, 'out_1', 'Outlet Pusat');

      await tester.tap(printButton);
      await tester.pumpAndSettle();

      expect(paper(rig), contains('Outlet Pusat'));
    });

    // The session knows the company; the choice comes with the settings read for the slip, and is
    // kept for the temporary one.
    testWidgets('names the company where the shop chose to, recorded or not', (
      tester,
    ) async {
      for (final pending in [null, pendingSale()]) {
        final (:rig, :http) = await pumpDone(
          tester,
          pending: pending,
          session: signedIn.copyWith(companyName: 'PT Melati Jaya'),
          nameMode: 'COMPANY',
        );
        if (pending != null) {
          await AppScope.of(tester.element(find.byType(DoneScreen)))
              .receiptLayouts
              .keep(
                const POSPreferences(
                  requireShift: true,
                  receiptNameMode: POSReceiptNameMode.company,
                ),
              );
        }

        await tester.tap(printButton);
        await tester.pumpAndSettle();

        expect(paper(rig), contains('PT Melati Jaya\n'));
        expect(paper(rig), isNot(contains('Outlet Pusat')));
        await tester.pumpWidget(const SizedBox());
      }
    });

    testWidgets('logs receipt_printed', (tester) async {
      final (:rig, :http) = await pumpDone(tester);

      await tester.tap(printButton);
      await tester.pumpAndSettle();

      expect(rig.analytics.logged.map((e) => e.$1), ['tenant_receipt_printed']);
    });

    testWidgets('logs pending_receipt_printed for a queued sale', (
      tester,
    ) async {
      final (:rig, :http) = await pumpDone(tester, pending: pendingSale());

      await tester.tap(printButton);
      await tester.pumpAndSettle();

      expect(paper(rig), contains('Finnesia.com\nAplikasi Kasir Otomatis\n'));
      expect(rig.analytics.logged.map((e) => e.$1), [
        'tenant_pending_receipt_printed',
      ]);
    });

    testWidgets('the temporary receipt of a queued sale keeps the note and '
        'the percent bill discount', (tester) async {
      final queued = pendingSale().copyWith(
        receipt: pendingSale().receipt.copyWith(
          discountAmount: 5000,
          discountPercent: 10,
          items: const [
            SalesInvoiceItem(
              id: 'l1',
              quantity: 2,
              price: 25000,
              lineSubtotal: 50000,
              lineTotal: 50000,
              note: 'tidak pedas',
              product: SalesInvoiceItemProduct(id: 'p', name: 'Kopi Susu'),
            ),
          ],
        ),
      );
      final (:rig, :http) = await pumpDone(tester, pending: queued);

      await tester.tap(printButton);
      await tester.pumpAndSettle();

      final text = paper(rig);
      expect(text, contains('Kopi Susu\n  Catatan: tidak pedas\n'));
      expect(text, contains('Diskon (10%)'));
    });

    testWidgets('the temporary receipt names the transaction promotion above '
        'the cashier bill discount', (tester) async {
      final queued = pendingSale().copyWith(
        receipt: pendingSale().receipt.copyWith(
          discountAmount: 6000,
          grandTotal: 44000,
          promotionDiscountAmount: 5000,
          promotions: const [
            SalesInvoicePromotion(
              id: 'trx_1',
              promotionId: 'prm_t',
              promotionName: 'Belanja Hemat',
              sequence: 1,
              formula: '#5000',
              discountAmount: 5000,
            ),
          ],
        ),
      );
      final (:rig, :http) = await pumpDone(tester, pending: queued);

      await tester.tap(printButton);
      await tester.pumpAndSettle();

      final text = paper(rig);
      final promo = text.indexOf('Belanja Hemat');
      expect(promo, greaterThan(-1));
      expect(text.indexOf('-Rp 1.000'), greaterThan(promo));
      expect(text, isNot(contains('#5000')));
    });

    // The copy taken at payment carries each line's tax side (`cartReceiptItem`), so the
    // temporary receipt reports a tax-inclusive price's tax as included, like the recorded one.
    testWidgets('the temporary receipt reports the tax inside the prices as '
        'included, with no Pajak row', (tester) async {
      final queued = pendingSale().copyWith(
        receipt: pendingSale().receipt.copyWith(
          taxAmount: 4955,
          items: const [
            SalesInvoiceItem(
              id: 'l1',
              quantity: 2,
              price: 25000,
              isTaxInclusive: true,
              lineSubtotal: 45045,
              lineTax: 4955,
              lineTotal: 50000,
              product: SalesInvoiceItemProduct(id: 'p', name: 'Kopi Susu'),
            ),
          ],
        ),
      );
      final (:rig, :http) = await pumpDone(tester, pending: queued);

      await tester.tap(printButton);
      await tester.pumpAndSettle();

      final text = paper(rig);
      expect(text, contains('Termasuk PPN'));
      expect(text, contains('Rp 4.955'));
      expect(text, isNot(contains('Pajak')));
    });

    // The temporary receipt prints each line as quantity x printed price with its discounts
    // under it, and a subtotal of what they come to in the printed prices, like the recorded one.
    {
      const promoted = SalesInvoiceItem(
        id: 'l1',
        quantity: 2,
        price: 25000,
        lineSubtotal: 25000,
        lineTax: 2750,
        lineTotal: 27750,
        product: SalesInvoiceItemProduct(id: 'p', name: 'Kopi Susu'),
        promotions: [
          SalesInvoicePromotion(
            id: 'l1_1',
            invoiceItemId: 'l1',
            promotionId: 'prm_1',
            promotionName: 'Promo Kopi',
            sequence: 1,
            formula: '50',
            discountAmount: 25000,
          ),
        ],
      );
      const inclusive = SalesInvoiceItem(
        id: 'l2',
        quantity: 2,
        price: 11100,
        isTaxInclusive: true,
        lineSubtotal: 20000,
        lineTax: 2200,
        lineTotal: 22200,
        product: SalesInvoiceItemProduct(id: 'p2', name: 'Teh'),
      );
      const cashier = SalesInvoiceItem(
        id: 'l3',
        quantity: 2,
        price: 25000,
        discountPercent: 10,
        discountFormula: '10',
        lineSubtotal: 45000,
        lineTotal: 45000,
        product: SalesInvoiceItemProduct(id: 'p', name: 'Kopi Susu'),
      );
      String row(String left, String right) =>
          left + ' ' * (32 - left.length - right.length) + right;
      final cases = <(String, List<SalesInvoiceItem>, num, num, List<String>)>[
        (
          '(a) promotion, 11% added',
          const [promoted],
          25000,
          2750,
          [
            'Kopi Susu',
            row('2 x Rp 25.000', 'Rp 50.000'),
            row('Promo Kopi', '-Rp 25.000'),
            '-' * 32,
            row('Subtotal', 'Rp 25.000'),
            row('Pajak', 'Rp 2.750'),
            row('Total', 'Rp 27.750'),
          ],
        ),
        (
          '(b) 11% inside the price',
          const [inclusive],
          20000,
          2200,
          [
            'Teh',
            row('2 x Rp 11.100', 'Rp 22.200'),
            '-' * 32,
            row('Subtotal', 'Rp 22.200'),
            row('Termasuk PPN', 'Rp 2.200'),
            row('Total', 'Rp 22.200'),
          ],
        ),
        (
          '(c) both on one sale',
          const [promoted, inclusive],
          45000,
          4950,
          [
            'Kopi Susu',
            row('2 x Rp 25.000', 'Rp 50.000'),
            row('Promo Kopi', '-Rp 25.000'),
            'Teh',
            row('2 x Rp 11.100', 'Rp 22.200'),
            '-' * 32,
            row('Subtotal', 'Rp 47.200'),
            row('Pajak', 'Rp 2.750'),
            row('Termasuk PPN', 'Rp 2.200'),
            row('Total', 'Rp 49.950'),
          ],
        ),
        (
          '(d) untaxed, the cashier\'s 10% on the line',
          const [cashier],
          45000,
          0,
          [
            'Kopi Susu',
            row('2 x Rp 25.000', 'Rp 50.000'),
            row('Diskon (10%)', '-Rp 5.000'),
            '-' * 32,
            row('Subtotal', 'Rp 45.000'),
            row('Total', 'Rp 45.000'),
          ],
        ),
      ];
      for (final (name, items, subtotal, tax, expected) in cases) {
        testWidgets('the temporary receipt prints the line amounts and the '
            'subtotal $name', (tester) async {
          final queued = pendingSale().copyWith(
            receipt: pendingSale().receipt.copyWith(
              subtotal: subtotal,
              taxAmount: tax,
              grandTotal: subtotal + tax,
              items: items,
            ),
          );
          final (:rig, :http) = await pumpDone(tester, pending: queued);

          await tester.tap(printButton);
          await tester.pumpAndSettle();

          final rows = paper(rig)
              .split('\n')
              .map(
                (r) => r.replaceAll(RegExp(r'\x1b@|\x1b[aE][\x00-\x02]'), ''),
              )
              .toList();
          final start = rows.indexOf(expected.first);
          final end = rows.indexWhere((r) => r.startsWith('Total'), start);
          expect(rows.sublist(start, end + 1), expected);
        });
      }
    }

    windowsTest(
      'first Windows print asks for a printer type and a queue, then sends ESC/POS RAW',
      (tester) async {
        final rig = (await pumpDone(tester, paired: false)).rig;
        rig.printQueue.queues.add(office);

        await tester.tap(printButton);
        await tester.pumpAndSettle();
        expect(find.text('Pilih jenis printer'), findsOneWidget);

        await tester.tap(find.text('Printer Windows'));
        await tester.pumpAndSettle();
        expect(find.text('Pilih printer Windows'), findsOneWidget);
        await tester.tap(find.text('Office Laser'));
        await settleAsyncPrint(tester, rig.printQueue, expectedOperations: 3);

        expect(
          await readPrinterMode(rig.store, platform: TargetPlatform.windows),
          PrinterMode.windowsQueue,
        );
        // A queue chosen for the first time gets the same ESC/POS bytes as Bluetooth.
        expect(rig.printQueue.printed, isEmpty);
        expect(rig.printQueue.rawPrinted.single.bytes.take(2), [0x1b, 0x40]);
        expect(rig.printer.operations, isEmpty);
        expect(tester.takeException(), isNull);
      },
    );

    windowsTest('sends a recorded receipt PDF to the selected Windows queue', (
      tester,
    ) async {
      final (:rig, :http) = await pumpDone(tester);
      rig.printQueue.queues.add(office);
      await rememberWindowsPrinterQueue(office, rig.store);
      await saveWindowsQueueFormat(WindowsQueueFormat.pdf, rig.store);
      expect(
        await readPrinterMode(rig.store, platform: TargetPlatform.windows),
        PrinterMode.windowsQueue,
      );
      expect((await readSavedWindowsPrinterQueue(rig.store))?.id, office.id);

      await tester.tap(printButton);
      await settleAsyncPrint(tester, rig.printQueue, expectedOperations: 2);

      final visibleText = tester
          .widgetList<Text>(find.byType(Text))
          .map((widget) => widget.data)
          .whereType<String>()
          .toList();
      expect(
        tester.takeException(),
        isNull,
        reason: 'visible text: $visibleText',
      );
      expect(
        rig.printQueue.operations,
        [PrintQueueOperation.list, PrintQueueOperation.print],
        reason:
            'BLE operations: ${rig.printer.operations}; visible: $visibleText',
      );
      final bytes = rig.printQueue.printed.single.bytes;
      expect(String.fromCharCodes(bytes.take(5)), '%PDF-');
      expect(pdfPageWidth(bytes), closeTo(PdfPageFormat.roll80.width, 0.01));
      expect(rig.printQueue.printed.single.queueId, office.id);
      expect(rig.printer.operations, isEmpty);
      expect(find.text('Struk terkirim ke printer'), findsOneWidget);
      expect(asked(http, salePath), 0);
      expect(tester.takeException(), isNull);
    });

    windowsTest('sends a pending receipt PDF without reading the server sale', (
      tester,
    ) async {
      final (:rig, :http) = await pumpDone(tester, pending: pendingSale());
      rig.printQueue.queues.add(office);
      await rememberWindowsPrinterQueue(office, rig.store);
      await saveWindowsQueueFormat(WindowsQueueFormat.pdf, rig.store);

      await tester.tap(printButton);
      await settleAsyncPrint(tester, rig.printQueue, expectedOperations: 2);

      expect(
        String.fromCharCodes(rig.printQueue.printed.single.bytes.take(5)),
        '%PDF-',
      );
      expect(rig.printer.operations, isEmpty);
      expect(asked(http, salePath), 0);
      expect(rig.analytics.logged.map((event) => event.$1), [
        'tenant_pending_receipt_printed',
      ]);
      expect(tester.takeException(), isNull);
    });

    windowsTest('reports a queue submission error in the cashier language', (
      tester,
    ) async {
      final rig = (await pumpDone(tester)).rig;
      rig.printQueue.queues.add(office);
      await rememberWindowsPrinterQueue(office, rig.store);
      await saveWindowsQueueFormat(WindowsQueueFormat.pdf, rig.store);
      rig.printQueue.failNext(
        PrintQueueOperation.print,
        const PrintQueueException(PrintQueueFailure.printFailed),
      );

      await tester.tap(printButton);
      await settleAsyncPrint(tester, rig.printQueue, expectedOperations: 2);

      expect(
        find.text('Cetakan belum bisa dikirim ke printer Windows.'),
        findsOneWidget,
      );
      expect(rig.printQueue.printed, isEmpty);
      expect(rig.printer.operations, isEmpty);
      expect(tester.takeException(), isNull);
    });

    windowsTest('reports a Windows queue that was removed after selection', (
      tester,
    ) async {
      final (:rig, :http) = await pumpDone(tester);
      await rememberWindowsPrinterQueue(office, rig.store);
      await saveWindowsQueueFormat(WindowsQueueFormat.pdf, rig.store);

      await tester.tap(printButton);
      await settleAsyncPrint(tester, rig.printQueue, expectedOperations: 1);

      expect(
        find.text(
          'Printer Windows yang dipilih sudah tidak tersedia. Pilih lagi.',
        ),
        findsOneWidget,
      );
      expect(rig.printQueue.printed, isEmpty);
      expect(rig.printer.operations, isEmpty);
      expect(tester.takeException(), isNull);
    });
  });

  group('when it does not come out', () {
    testWidgets('a sale that could not be read says so, and prints nothing', (
      tester,
    ) async {
      final (:rig, :http) = await pumpDone(
        tester,
        completed: sale(full: false),
        saleReadable: false,
      );

      await tester.tap(printButton);
      await tester.pumpAndSettle();

      expect(find.text('Struk belum bisa dimuat. Coba lagi.'), findsOneWidget);
      expect(rig.printer.written, isEmpty);
      expect(tester.takeException(), isNull);
    });

    testWidgets('the reason is said in words, and the sale is left alone', (
      tester,
    ) async {
      var newSales = 0;
      final (:rig, :http) = await pumpDone(tester, onNewSale: () => newSales++);
      rig.printer.failNext(
        PrinterOp.connect,
        PrinterException(PrinterFailure.bluetoothOff),
      );

      await tester.tap(printButton);
      await tester.pumpAndSettle();

      expect(
        find.textContaining('Bluetooth tablet sedang mati'),
        findsOneWidget,
      );
      // The change is still on screen, and so is the way on to the next customer.
      expect(find.byKey(const Key('change-amount')), findsOneWidget);
      await tester.tap(find.text('Transaksi Baru'));
      expect(newSales, 1);
    });

    testWidgets('a printer that cannot be reached and one that stops halfway '
        'read differently', (tester) async {
      final (:rig, :http) = await pumpDone(tester);

      for (final MapEntry(key: (op, reason), :value)
          in printFailureSentences.entries) {
        rig.printer.failNext(op, PrinterException(reason));
        await tester.tap(printButton);
        await tester.pumpAndSettle();

        expect(find.textContaining(value), findsOneWidget, reason: '$reason');
      }
    });

    testWidgets('with no printer paired it offers one, and prints once it is', (
      tester,
    ) async {
      final (:rig, :http) = await pumpDone(
        tester,
        paired: false,
        nearby: [kitchen],
      );

      await tester.tap(printButton);
      await tester.pumpAndSettle();
      expect(find.text('Sambungkan Printer'), findsOneWidget);

      await tester.tap(find.widgetWithText(FilledButton, 'Pindai printer'));
      await tester.pumpAndSettle();
      await tester.tap(find.text('Dapur'));
      await tester.pumpAndSettle();

      expect(paper(rig), contains('POS-0007'));
    });
  });

  group('the layout', () {
    testWidgets('fits a phone-sized screen at text 1.3x, with both buttons', (
      tester,
    ) async {
      await pumpDone(tester, size: const Size(360, 640), textScale: 1.3);

      expect(tester.takeException(), isNull);
      expect(
        tester.getSize(printButton).height,
        greaterThanOrEqualTo(PnTouch.min),
      );
      expect(find.text('Transaksi Baru'), findsOneWidget);
    });
  });

  // The web's change dialog offers the kitchen/bar tickets next to the receipt.
  group('category tickets', () {
    const drinks = Category(
      id: 'c2',
      name: 'Teh',
      parentId: 'c1',
      parent: Category(id: 'c1', name: 'Minuman'),
    );

    testWidgets('a recorded sale prints its category ticket, and says why when '
        'it cannot', (tester) async {
      final json = saleJson();
      final invoice = json['invoice']! as Map<String, Object?>;
      final item = (invoice['items']! as List).single as Map<String, Object?>;
      item['product'] = {
        'id': 'p',
        'name': 'Kopi Susu',
        'category': {
          'id': 'c2',
          'name': 'Teh',
          'parent_id': 'c1',
          'parent': {'id': 'c1', 'name': 'Minuman'},
        },
      };
      final setup = await pumpDone(tester, completed: POSSale.fromJson(json));

      for (final MapEntry(key: (op, reason), :value)
          in printFailureSentences.entries) {
        setup.rig.printer.failNext(op, PrinterException(reason));
        await tester.tap(find.text('Cetak Minuman'));
        await tester.pumpAndSettle();
        expect(find.textContaining(value), findsOneWidget, reason: '$reason');
      }

      await tester.tap(find.text('Cetak Minuman'));
      await tester.pumpAndSettle();

      final text = paper(setup.rig);
      expect(text, contains('Minuman'));
      expect(text, contains('Kopi Susu'));
      expect(text, contains('x2'));
      expect(text, contains('POS-0007'));
      expect(text, contains('Outlet Pusat'));
    });

    testWidgets('a queued sale prints it from the copy taken at payment', (
      tester,
    ) async {
      final queued = pendingSale().copyWith(
        receipt: pendingSale().receipt.copyWith(
          outletName: 'Outlet Pusat',
          items: const [
            SalesInvoiceItem(
              id: 'l1',
              quantity: 2,
              price: 25000,
              lineSubtotal: 50000,
              lineTotal: 50000,
              product: SalesInvoiceItemProduct(
                id: 'p',
                name: 'Kopi Susu',
                category: drinks,
              ),
            ),
          ],
        ),
      );
      final setup = await pumpDone(tester, pending: queued);

      await tester.tap(find.text('Cetak Minuman'));
      await tester.pumpAndSettle();

      final text = paper(setup.rig);
      expect(text, contains('Kopi Susu'));
      expect(text, contains('Outlet Pusat'));
      // No server number yet: the same marker the temporary receipt carries.
      expect(text, contains('SEMENTARA'));
    });

    testWidgets('a queued sale names the unit on its receipt and its ticket', (
      tester,
    ) async {
      // Read back from its JSON, as the queue gives it.
      final queued = PendingSale.fromJson(
        jsonDecode(
          jsonEncode(
            pendingSale().copyWith(
              receipt: pendingSale().receipt.copyWith(
                items: const [
                  SalesInvoiceItem(
                    id: 'l1',
                    quantity: 2,
                    price: 110000,
                    lineSubtotal: 220000,
                    lineTotal: 220000,
                    unitId: 'dus',
                    unitFactor: 40,
                    unit: ProductUnit(id: 'dus', name: 'Dus'),
                    product: SalesInvoiceItemProduct(
                      id: 'mie',
                      name: 'Mie Goreng',
                      unitId: 'bks',
                      category: drinks,
                    ),
                  ),
                ],
              ),
            ),
          ),
        ) as Map<String, dynamic>,
      );
      final setup = await pumpDone(tester, pending: queued);

      await tester.tap(printButton);
      await tester.pumpAndSettle();
      expect(paper(setup.rig), contains('2 Dus x Rp 110.000    Rp 220.000\n'));

      await tester.tap(find.text('Cetak Minuman'));
      await tester.pumpAndSettle();
      expect(
        String.fromCharCodes(setup.rig.printer.written.last),
        contains('Mie Goreng                x2 Dus\n'),
      );
    });

    testWidgets('a queued sale prints the note under the item on the ticket', (
      tester,
    ) async {
      final queued = pendingSale().copyWith(
        receipt: pendingSale().receipt.copyWith(
          items: const [
            SalesInvoiceItem(
              id: 'l1',
              quantity: 2,
              price: 25000,
              lineSubtotal: 50000,
              lineTotal: 50000,
              note: 'tanpa es',
              product: SalesInvoiceItemProduct(
                id: 'p',
                name: 'Kopi Susu',
                category: drinks,
              ),
            ),
          ],
        ),
      );
      final setup = await pumpDone(tester, pending: queued);

      await tester.tap(find.text('Cetak Minuman'));
      await tester.pumpAndSettle();

      expect(paper(setup.rig), contains('  Catatan: tanpa es\n'));
    });
  });
}
