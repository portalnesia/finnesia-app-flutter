/*
 * Copyright (c) Portalnesia - All Rights Reserved
 * Unauthorized copying of this file, via any medium is strictly prohibited
 * Proprietary and confidential
 * Written by Putu Aditya <aditya@portalnesia.com>
 */

import 'dart:convert';
import 'dart:io';

import 'package:flutter/foundation.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:pn_pos/src/datetime.dart';
import 'package:pn_pos/src/format.dart';
import 'package:pn_pos/src/pos_cart.dart';
import 'package:pn_pos/src/pos_escpos_format.dart' show BillSale;
import 'package:pn_pos/src/pos_pending_sale.dart';
import 'package:pn_types/src/api/client.dart';
import 'package:pn_types/src/api/transport.dart';
import 'package:pn_types/src/api/transport_fake.dart';
import 'package:pn_types/src/native/print_queue_fake.dart';
import 'package:pn_types/src/native/printer_fake.dart';
import 'package:pn_types/src/native/store_fake.dart';
import 'package:pn_types/src/pos.dart';
import 'package:pn_types/src/product.dart';
import 'package:pos/l10n/app_localizations.dart';
import 'package:pos/printer/print_receipt.dart';
import 'package:pos/printer/printer_service.dart';
import 'package:pos/printer/receipt_layouts.dart';

// Every way a receipt is printed hands the company's layout what it may name
// (`plan/struk-kustom/KONTRAK.md` in `finnesia-monorepo`).

/// A source that answers one layout and records what it was asked with.
class FixedLayout implements ReceiptLayoutSource {
  FixedLayout(this.layout);

  final POSReceiptLayout? layout;
  final asked = <({String outletId, String? branchId, POSPreferences? read})>[];

  @override
  Future<POSReceiptLayout?> forPrint({
    required String outletId,
    String? branchId,
    POSPreferences? read,
  }) async {
    asked.add((outletId: outletId, branchId: branchId, read: read));
    return layout;
  }

  @override
  Future<POSPreferences?> kept() async => null;
}

const everyField = POSReceiptLayout(
  hidden: [POSReceiptPart.cashier],
  rows: [
    POSReceiptRow(slot: POSReceiptSlot.top, text: 'Nota {number}'),
    POSReceiptRow(slot: POSReceiptSlot.top, text: '{customer} {channel}'),
    POSReceiptRow(slot: POSReceiptSlot.item, text: 'Terapis: {sales}'),
    POSReceiptRow(slot: POSReceiptSlot.bottom, text: '{sales}/{note}'),
  ],
);

final saleJson = {
  'id': 's1',
  'number': 'PS/001',
  'shift_id': 'shift',
  'outlet_id': 'out_1',
  'branch_id': 'b1',
  'cashier_id': 'u',
  'cashier': {'id': 'u', 'name': 'Budi'},
  'transaction_date': '2027-01-01',
  'created_at': '2027-01-01T03:00:00Z',
  'subtotal': 10000,
  'discount_amount': 0,
  'tax_amount': 0,
  'grand_total': 10000,
  'tendered_amount': 10000,
  'change_amount': 0,
  'notes': 'kado',
  'sales_channel': {'id': 'c', 'name': 'GoFood'},
  'payments': [
    {'id': 'p', 'method': 'CASH', 'amount': 10000},
  ],
  'invoice': {
    'customer': {'id': 'k', 'name': 'Sri'},
    'sales': {'id': 'a', 'name': 'Ani'},
    'items': [
      {
        'id': 'i1',
        'quantity': 1,
        'price': 10000,
        'line_subtotal': 10000,
        'line_total': 10000,
        'product': {'id': 'p1', 'name': 'Potong'},
        'sales': {'id': 'a', 'name': 'Ani'},
      },
    ],
  },
};

PendingSale pending({String clientRef = '01J0000000000000000ABC123'}) =>
    buildPendingSale(
      clientRef: clientRef,
      companyId: 'co_1',
      outletId: 'out_1',
      cashierId: 'user_1',
      shiftId: 'shift_1',
      transactionDate: '2027-01-01',
      lines: const [
        CartLine(
          id: 'l1',
          product: Product(
            id: 'p1',
            name: 'Potong',
            unitId: 'u',
            sellPrice: 10000,
          ),
          qty: 1,
        ),
      ],
      payments: const [POSTenderDTO(method: 'CASH', amount: 10000)],
      discountAmount: 0,
      notes: 'kado',
      outletName: 'Salon Pusat',
      cashierName: 'Budi',
      customerName: 'Sri',
      salesChannelName: 'GoFood',
      salesId: 'a',
      salesName: 'Ani',
      salesCommission: true,
      now: DateTime.utc(2027, 1, 1, 3),
    );

const BillSale bill = (
  printedAt: '2027-01-01T03:00:00Z',
  outletName: 'Salon Pusat',
  cashierName: 'Budi',
  customerName: 'Sri',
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

List<String> paper(Uint8List bytes) => utf8
    .decode(bytes)
    .replaceAll(RegExp(r'\x1b@|\x1b[aE][\x00-\x02]'), '')
    .split('\n');

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();
  final id = lookupL10n(const Locale('id'));

  setUpAll(() async {
    initializePosNumberFormat();
    await initializePosDateTime();
    useFixedLocalZone(Duration.zero);
  });

  late FakePrinter printer;
  late FakeStorePort store;
  setUp(() {
    printer = FakePrinter();
    store = FakeStorePort({
      printerKey: jsonEncode({'address': 'AA:BB', 'name': 'Kasir'}),
    });
  });

  Future<List<String>> temporary(
    PendingSale entry, {
    ReceiptLayoutSource? layouts,
    L10n? l10n,
  }) async {
    await printPendingReceipt(
      entry,
      printer: printer,
      printQueue: FakePrintQueuePort(const []),
      store: store,
      l10n: l10n ?? id,
      platform: TargetPlatform.android,
      receiptLayouts: layouts,
      companyName: null,
    );
    return paper(printer.written.last);
  }

  test('a recorded sale', () async {
    final transport = FakeApiTransport();
    TransportResponse ok(Object data) => TransportResponse(
      status: 200,
      headers: const {'content-type': 'application/json'},
      body: jsonEncode({'data': data}),
    );
    transport
      ..respond(
        ok({
          'require_shift': true,
          'receipt_layouts': [
            {'id': 'L', 'name': 'L'},
          ],
        }),
      )
      ..respond(ok({'id': 'out_1', 'name': 'Salon Pusat'}));
    final source = FixedLayout(everyField);

    await printReceipt(
      POSSale.fromJson(
        jsonDecode(jsonEncode(saleJson)) as Map<String, dynamic>,
      ),
      client: ApiClient(transport: transport, language: () => 'id'),
      printer: printer,
      printQueue: FakePrintQueuePort(const []),
      store: store,
      l10n: id,
      platform: TargetPlatform.android,
      receiptLayouts: source,
      companyName: null,
    );

    final asked = source.asked.single;
    expect((asked.outletId, asked.branchId), ('out_1', 'b1'));
    expect(asked.read?.receiptLayouts.single.id, 'L');
    final rows = paper(printer.written.single);
    expect(
      rows,
      containsAllInOrder([
        'PS/001',
        'Nota PS/001',
        'Sri GoFood',
        'Potong',
        '  Terapis: Ani',
        'Ani/kado',
      ]),
    );
    expect(rows.where((r) => r.contains('Budi')), isEmpty);
  });

  test('a temporary receipt, whose number is never the placeholder', () async {
    final source = FixedLayout(everyField);
    final rows = await temporary(pending(), layouts: source);

    expect(source.asked.single.outletId, 'out_1');
    expect(source.asked.single.read, isNull);
    expect(
      rows,
      containsAllInOrder([
        'SEMENTARA - Kode ABC123',
        'Sri GoFood',
        'Potong',
        '  Terapis: Ani',
        'Ani/kado',
      ]),
    );
    expect(rows.where((r) => r.startsWith('Nota')), isEmpty);
  });

  test('a bill', () async {
    final source = FixedLayout(everyField);
    await printBill(
      bill,
      outletId: 'out_1',
      channelName: 'GoFood',
      note: 'kado',
      printer: printer,
      printQueue: FakePrintQueuePort(const []),
      store: store,
      l10n: id,
      platform: TargetPlatform.android,
      receiptLayouts: source,
      companyName: null,
    );
    expect(source.asked.single.outletId, 'out_1');
    final rows = paper(printer.written.single);
    expect(rows, containsAllInOrder(['Pelanggan: Sri', 'Sri GoFood', '/kado']));
    expect(rows.where((r) => r.startsWith('Nota')), isEmpty);
    expect(rows, isNot(contains('Kasir: Budi')));
  });

  test('the Windows driver route prints from the same bytes', () async {
    const office = (
      id: 'windows-printer://office',
      name: 'Office Laser',
      isDefault: false,
      isAvailable: true,
    );
    final queue = FakePrintQueuePort([office]);
    Future<int> size(ReceiptLayoutSource? layouts) async {
      await printPendingReceipt(
        pending(),
        printer: printer,
        printQueue: queue,
        store: FakeStorePort({
          printerOutputModeKey: 'windows_queue',
          windowsQueueFormatKey: 'pdf',
          windowsPrinterQueueKey: jsonEncode({
            'id': office.id,
            'name': office.name,
          }),
        }),
        l10n: id,
        platform: TargetPlatform.windows,
        receiptLayouts: layouts,
        companyName: null,
      );
      return queue.printed.last.bytes.length;
    }

    expect(await size(FixedLayout(everyField)), isNot(await size(null)));
    expect(printer.written, isEmpty);
  });

  group('the code of a sale not sent yet', () {
    test('stands where the number goes, and is the only change', () async {
      final rows = await temporary(pending());
      expect(rows.where((r) => r.contains('SEMENTARA')), [
        'SEMENTARA - Kode ABC123',
      ]);
      expect(rows[rows.indexOf('Salon Pusat') + 1], 'SEMENTARA - Kode ABC123');
    });

    test('in English', () async {
      final rows = await temporary(
        pending(),
        l10n: lookupL10n(const Locale('en')),
      );
      expect(rows, contains('NOT SENT - Code ABC123'));
    });

    test('is the one both tills work out', () {
      final cases = jsonDecode(
        File('../../packages/pn_pos/test/fixtures/receipt-layout-cases.json')
            .readAsStringSync(),
      ) as Map<String, dynamic>;
      for (final c in cases['codes'] as List) {
        expect(shortRef((c as Map)['client_ref'] as String), c['code']);
      }
    });
  });
}
