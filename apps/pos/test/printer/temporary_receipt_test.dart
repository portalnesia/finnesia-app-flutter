/*
 * Copyright (c) Portalnesia - All Rights Reserved
 * Unauthorized copying of this file, via any medium is strictly prohibited
 * Proprietary and confidential
 * Written by Putu Aditya <aditya@portalnesia.com>
 */

import 'dart:convert';

import 'package:flutter/foundation.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:pn_pos/src/datetime.dart';
import 'package:pn_pos/src/format.dart';
import 'package:pn_pos/src/pos_cart.dart';
import 'package:pn_pos/src/pos_escpos_format.dart' show BillSale;
import 'package:pn_pos/src/pos_pending_sale.dart';
import 'package:pn_pos/src/pos_till_cache_fake.dart';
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

// The paper of a sale the server does not have yet is the one the customer takes home, so it is
// the receipt in everything but the number: same goods, same words, same shop footer.

const _layout = POSReceiptLayout(
  id: 'L',
  hidden: [POSReceiptPart.cashier],
  rows: [
    POSReceiptRow(slot: POSReceiptSlot.top, text: '{customer} {channel}'),
    POSReceiptRow(
      slot: POSReceiptSlot.item,
      text: 'Terapis: {sales} {sku} {category}',
    ),
    POSReceiptRow(slot: POSReceiptSlot.bottom, text: '{sales}/{note}'),
    POSReceiptRow(
      slot: POSReceiptSlot.bottom,
      text: '{outlet} {table} {queue} {cashier}',
    ),
  ],
);

Product _product(String id, String name, num price) => Product.fromJson({
  'id': id,
  'name': name,
  'sku': 'SKU-$id',
  'unit_id': 'u',
  'sell_price': price,
  'category': {'id': 'c1', 'name': 'Perawatan'},
  'tax_id': 't1',
  'tax': {'id': 't1', 'name': 'PPN', 'rate': 11},
});

final _cut = CartLine(
  id: 'l1',
  product: _product('p1', 'Potong Rambut', 85000),
  qty: 1,
  note: 'poni pendek',
);

final _menu = CartLine(
  id: 'l2',
  product: _product('p2', 'Creambath', 150000),
  qty: 2,
  salesId: 'b',
  salesName: 'Dewi',
  menuChoices: const [
    CartMenuChoice(
      groupId: 'g',
      optionId: 'o',
      group: 'Aroma',
      name: 'Mawar',
      quantity: 1,
    ),
  ],
);

final _addon = CartLine(
  id: 'l3',
  product: _product('p3', 'Masker', 20000),
  qty: 2,
  addon: const CartAddon(
    parentId: 'l2',
    groupId: 'g2',
    optionId: 'o2',
    perUnit: 1,
  ),
);

final _promoted = CartLine(
  id: 'l4',
  product: _product('p4', 'Hair Spa', 200000),
  qty: 1,
  promotions: const [
    AppliedLinePromo(
      promotionId: 'pr1',
      name: 'Promo Awal Tahun',
      formula: '10',
      sequence: 1,
      discountAmount: 20000,
      allowOtherDiscounts: true,
    ),
  ],
  discountFormula: '5',
);

const _wholeSale = [
  AppliedTransactionPromo(
    promotionId: 'pr2',
    name: 'Promo Anggota',
    formula: '#5000',
    sequence: 1,
    discountAmount: 5000,
  ),
];

PendingSale _sale({
  required List<CartLine> lines,
  required List<POSTenderDTO> payments,
  POSPreferences? preferences,
  List<AppliedTransactionPromo> promotions = const [],
  num discountPercent = 0,
  bool salesCommission = true,
}) => buildPendingSale(
  clientRef: '01J0000000000000000ABC123',
  companyId: 'co_1',
  outletId: 'out_1',
  cashierId: 'user_1',
  shiftId: 'shift_1',
  transactionDate: '2027-01-01',
  lines: lines,
  payments: payments,
  discountAmount: 0,
  discountPercent: discountPercent,
  preferences: preferences,
  transactionPromotions: promotions,
  notes: 'kado',
  tableNumber: '7',
  queueNumber: '12',
  outletName: 'Salon Pusat',
  cashierName: 'Budi',
  soldToName: 'Ibu Sri',
  salesChannelName: 'GoFood',
  salesId: 'a',
  salesName: 'Ani',
  salesCommission: salesCommission,
  now: DateTime.utc(2027, 1, 1, 3),
);

const _methodNames = {'CASH': 'Tunai', 'OVO_TOKO': 'OVO Toko'};

/// [entry] as the server answers it once recorded: ids of its own, zeros and empty lists where the
/// tablet keeps nothing, and the payment methods named. The amounts are the tablet's; that they are
/// the server's too is the cart's own tests.
///
/// [booked] is the payments as the server records them: the change taken off the cash rows in order,
/// and a row it uses up not recorded (`pos_service.go`). One cash row for the total when left out.
POSSale _recorded(
  PendingSale entry, {
  required bool salesCommission,
  List<(String, num)>? booked,
}) {
  final receipt = entry.receipt;
  final json = {
    'id': 's1',
    'number': 'PS/001',
    'shift_id': 'shift_1',
    'outlet_id': 'out_1',
    'branch_id': 'b1',
    'cashier_id': 'user_1',
    'cashier': {'id': 'user_1', 'name': receipt.cashierName},
    'transaction_date': '2027-01-01',
    'created_at': entry.paidAt,
    'subtotal': receipt.subtotal,
    'discount_amount': receipt.discountAmount,
    'discount_percent': receipt.discountPercent,
    'tax_amount': receipt.taxAmount,
    'grand_total': receipt.grandTotal,
    'tendered_amount': receipt.tenderedAmount,
    'change_amount': receipt.changeAmount,
    'status': 'POSTED',
    'notes': entry.payload.notes,
    'table_number': entry.payload.tableNumber,
    'queue_number': entry.payload.queueNumber,
    'sales_channel': {'id': 'ch', 'name': receipt.salesChannelName},
    'payments': [
      for (final (i, (method, amount))
          in (booked ?? [('CASH', receipt.grandTotal)]).indexed)
        {
          'id': 'pay_$i',
          'method': method,
          'method_name': _methodNames[method],
          'amount': amount,
        },
    ],
    'invoice': {
      'customer': {'id': 'k', 'name': receipt.soldToName},
      'sales': salesCommission ? {'id': 'a', 'name': 'Ani'} : null,
      'promotion_discount_amount': receipt.promotionDiscountAmount ?? 0,
      'promotions': [...?receipt.promotions?.map((p) => p.toJson())],
      'items': [
        for (final (i, item) in receipt.items.indexed)
          {
            'discount_percent': 0,
            'discount_amount': 0,
            'note': null,
            'promotions': <Object>[],
            'menu_choices': <Object>[],
            'serial_numbers': <Object>[],
            'unit': {'id': 'u', 'name': 'Pcs'},
            'unit_factor': 1,
            ...item.toJson(),
            'unit_id': 'u',
            'id': 'inv_${item.id}',
            'line_order': i + 1,
            if (item.parentItemId case final parent?)
              'parent_item_id': 'inv_$parent',
            'product': {...item.product!.toJson(), 'unit_id': 'u'},
          },
      ],
    },
  };
  return POSSale.fromJson(jsonDecode(jsonEncode(json)) as Map<String, dynamic>);
}

TransportResponse _ok(Object data) => TransportResponse(
  status: 200,
  headers: const {'content-type': 'application/json'},
  body: jsonEncode({'data': data}),
);

/// A tablet with its kept settings and a printer.
class _Tablet {
  final transport = FakeApiTransport();
  final cache = FakeTillCacheStore();
  final printer = FakePrinter();
  final store = FakeStorePort({
    printerKey: jsonEncode({'address': 'AA:BB', 'name': 'Kasir'}),
  });
  ({String companyId, String outletId}) place = (
    companyId: 'co_1',
    outletId: 'out_1',
  );
  final l10n = lookupL10n(const Locale('id'));

  /// The name the session has for the company.
  String? company;

  late final client = ApiClient(transport: transport, language: () => 'id');

  /// A new source over the same tablet: the app opened again.
  ReceiptLayoutKeeper open() => ReceiptLayoutKeeper(
    client: client,
    cache: cache,
    place: () => place,
    store: store,
    now: () => DateTime.utc(2027),
  );

  Future<List<int>> temporary(PendingSale entry) async {
    await printPendingReceipt(
      entry,
      printer: printer,
      printQueue: FakePrintQueuePort(const []),
      store: store,
      l10n: l10n,
      platform: TargetPlatform.android,
      methodNames: _methodNames,
      receiptLayouts: open(),
      companyName: company,
    );
    return printer.written.last;
  }

  Future<List<int>> recorded(POSSale sale) async {
    await printReceipt(
      sale,
      client: client,
      printer: printer,
      printQueue: FakePrintQueuePort(const []),
      store: store,
      l10n: l10n,
      platform: TargetPlatform.android,
      methodNames: _methodNames,
      receiptLayouts: open(),
      companyName: company,
    );
    return printer.written.last;
  }

  Future<List<int>> bill({String? footerText}) async {
    await printBill(
      _bill,
      outletId: 'out_1',
      footerText: footerText,
      printer: printer,
      printQueue: FakePrintQueuePort(const []),
      store: store,
      l10n: l10n,
      platform: TargetPlatform.android,
      receiptLayouts: open(),
      companyName: company,
    );
    return printer.written.last;
  }
}

const BillSale _bill = (
  printedAt: '2027-01-01T03:00:00Z',
  outletName: 'Salon Pusat',
  cashierName: 'Budi',
  customerName: null,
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

const _footer = 'Terima kasih\nSampai jumpa';
const _settings = POSPreferences(
  requireShift: true,
  receiptFooterText: _footer,
);

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  setUpAll(() async {
    initializePosNumberFormat();
    await initializePosDateTime();
    useFixedLocalZone(Duration.zero);
  });

  final entry = _sale(
    lines: [_cut],
    payments: const [POSTenderDTO(method: 'CASH', amount: 100000)],
  );

  group('the shop footer comes from the settings kept on the tablet', () {
    Matcher printsFooter() => predicate<List<int>>(
      (bytes) => utf8.decode(bytes).contains('Terima kasih\nSampai jumpa\n'),
      'prints the footer',
    );

    test('on a temporary receipt, without a request', () async {
      final tablet = _Tablet();
      await tablet.open().keep(_settings);

      expect(await tablet.temporary(entry), printsFooter());
      expect(tablet.transport.requests, isEmpty);
    });

    test('on a bill the till has no settings for yet', () async {
      final tablet = _Tablet();
      await tablet.open().keep(_settings);

      expect(await tablet.bill(), printsFooter());
      expect(tablet.transport.requests, isEmpty);
    });

    test('on a reprint whose settings cannot be read', () async {
      final tablet = _Tablet();
      await tablet.open().keep(_settings);
      tablet.transport
        ..fail(TransportException('offline'))
        ..respond(_ok({'id': 'out_1', 'name': 'Salon Pusat'}));

      expect(
        await tablet.recorded(_recorded(entry, salesCommission: true)),
        printsFooter(),
      );
    });

    test(
      'a footer just read wins over the kept one, and replaces it',
      () async {
        final tablet = _Tablet();
        await tablet.open().keep(_settings);
        tablet.transport
          ..respond(_ok({'require_shift': true}))
          ..respond(_ok({'id': 'out_1', 'name': 'Salon Pusat'}));

        expect(
          await tablet.recorded(_recorded(entry, salesCommission: true)),
          isNot(printsFooter()),
        );
        expect(await tablet.temporary(entry), isNot(printsFooter()));
      },
    );

    test(
      'nothing ever read, or read for another company, prints none',
      () async {
        final tablet = _Tablet();
        final never = await tablet.temporary(entry);
        expect(never, isNot(printsFooter()));

        await tablet.open().keep(_settings);
        tablet.place = (companyId: 'co_2', outletId: 'out_1');
        expect(await tablet.temporary(entry), never);
      },
    );
  });

  group('the names under the title', () {
    const company = 'PT Melati Jaya';
    Matcher names(String expected) => predicate<List<int>>(
      (bytes) => utf8.decode(bytes).contains('\x1bE\x00$expected'),
      'prints "$expected" under the title',
    );
    final both = names('$company\nSalon Pusat\n');
    const settings = POSPreferences(
      requireShift: true,
      receiptNameMode: POSReceiptNameMode.both,
    );

    test('follow the kept choice on a temporary receipt and a bill, with no '
        'layout at all and without a request', () async {
      final tablet = _Tablet()..company = company;
      await tablet.open().keep(settings);

      expect(await tablet.temporary(entry), both);
      expect(await tablet.bill(), both);
      expect(await tablet.bill(footerText: 'Kaki'), both);
      expect(tablet.transport.requests, isEmpty);
    });

    test('follow the choice just read, else the kept one, on a recorded '
        'receipt', () async {
      final tablet = _Tablet()..company = company;
      final sale = _recorded(entry, salesCommission: true);
      tablet.transport
        ..respond(_ok(settings.toJson()))
        ..respond(_ok({'id': 'out_1', 'name': 'Salon Pusat'}))
        ..fail(TransportException('offline'))
        ..respond(_ok({'id': 'out_1', 'name': 'Salon Pusat'}))
        ..respond(_ok({'require_shift': true}))
        ..respond(_ok({'id': 'out_1', 'name': 'Salon Pusat'}));

      expect(await tablet.recorded(sale), both);
      expect(await tablet.recorded(sale), both);
      expect(await tablet.recorded(sale), names('Salon Pusat\n'));
    });

    test('are those of the layout where it chooses', () async {
      final tablet = _Tablet()..company = company;
      await tablet.open().keep(
        settings.copyWith(
          receiptLayouts: const [
            POSReceiptLayout(id: 'L', nameMode: POSReceiptNameMode.company),
          ],
        ),
      );
      final only = names('$company\nSEMENTARA');
      expect(await tablet.temporary(entry), only);
    });

    test('are the outlet while the company is not known, or nothing was ever '
        'read', () async {
      final tablet = _Tablet();
      await tablet.open().keep(settings);
      expect(await tablet.temporary(entry), names('Salon Pusat\n'));
      final never = _Tablet()..company = company;
      expect(await never.temporary(entry), names('Salon Pusat\n'));
    });
  });

  group('is the recorded receipt but for the number', () {
    const taxAdded = POSPreferences(requireShift: true, taxEnabled: true);
    const taxInside = POSPreferences(
      requireShift: true,
      taxEnabled: true,
      priceIncludesTax: true,
    );
    final sales = <String, (PendingSale, bool, List<(String, num)>?)>{
      'cash with change': (entry, true, null),
      'split between methods, one of the company': (
        _sale(
          lines: [_cut, _menu],
          payments: const [
            POSTenderDTO(method: 'OVO_TOKO', amount: 185000),
            POSTenderDTO(method: 'CASH', amount: 300000),
          ],
        ),
        true,
        [('OVO_TOKO', 185000), ('CASH', 200000)],
      ),
      'cash given back whole, and cash in two rows': (
        _sale(
          lines: [_cut, _menu],
          payments: const [
            POSTenderDTO(method: 'CASH', amount: 20000),
            POSTenderDTO(method: 'OVO_TOKO', amount: 185000),
            POSTenderDTO(method: 'CASH', amount: 210000),
          ],
        ),
        true,
        [('OVO_TOKO', 185000), ('CASH', 200000)],
      ),
      'a method of the company alone': (
        _sale(
          lines: [_cut],
          payments: const [POSTenderDTO(method: 'OVO_TOKO', amount: 85000)],
        ),
        true,
        [('OVO_TOKO', 85000)],
      ),
      'add-ons, choices and promotions': (
        _sale(
          lines: [_menu, _addon, _promoted],
          payments: const [POSTenderDTO(method: 'CASH', amount: 600000)],
          promotions: _wholeSale,
          discountPercent: 10,
        ),
        true,
        null,
      ),
      'tax added': (
        _sale(
          lines: [_cut, _promoted],
          payments: const [POSTenderDTO(method: 'CASH', amount: 400000)],
          preferences: taxAdded,
        ),
        true,
        null,
      ),
      'tax in the prices': (
        _sale(
          lines: [_cut, _promoted],
          payments: const [POSTenderDTO(method: 'CASH', amount: 400000)],
          preferences: taxInside,
          discountPercent: 5,
        ),
        true,
        null,
      ),
      'no sales commission': (
        _sale(
          lines: [_cut, _menu],
          payments: const [POSTenderDTO(method: 'CASH', amount: 400000)],
          salesCommission: false,
        ),
        false,
        null,
      ),
    };
    for (final MapEntry(key: name, value: (pending, commission, booked))
        in sales.entries) {
      for (final layouts in const [
        <POSReceiptLayout>[],
        [_layout],
      ]) {
        test('$name${layouts.isEmpty ? '' : ', with a layout'}', () async {
          final tablet = _Tablet()..company = 'PT Melati Jaya';
          final settings = _settings.copyWith(
            receiptLayouts: layouts,
            receiptNameMode: POSReceiptNameMode.both,
          );
          await tablet.open().keep(settings);
          final temporary = await tablet.temporary(
            // As the queue gives it back.
            PendingSale.fromJson(
              jsonDecode(jsonEncode(pending.toJson())) as Map<String, dynamic>,
            ),
          );
          tablet.transport
            ..respond(_ok(settings.toJson()))
            ..respond(_ok({'id': 'out_1', 'name': 'Salon Pusat'}));
          final recorded = await tablet.recorded(
            _recorded(pending, salesCommission: commission, booked: booked),
          );

          expect(
            utf8.decode(temporary),
            utf8
                .decode(recorded)
                .replaceFirst('PS/001', 'SEMENTARA - Kode ABC123'),
          );
          expect(utf8.decode(temporary), contains('Terima kasih'));
        });
      }
    }
  });
}
