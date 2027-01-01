/*
 * Copyright (c) Portalnesia - All Rights Reserved
 * Unauthorized copying of this file, via any medium is strictly prohibited
 * Proprietary and confidential
 * Written by Putu Aditya <aditya@portalnesia.com>
 */

import 'dart:convert';

import 'package:pn_types/src/addon.dart';
import 'package:pn_types/src/pos.dart';
import 'package:pn_types/src/pos_promotion.dart';
import 'package:pn_types/src/pos_serial.dart';
import 'package:test/test.dart';

// Every input here is a string the API really sends, run through `jsonDecode` the way
// the transport will: the offline queue reads its stored payload back through the same
// `fromJson`, so a decode that throws would strand a sale that was already paid for.
POSTenderDTO parse(String json) =>
    POSTenderDTO.fromJson(jsonDecode(json) as Map<String, dynamic>);

void main() {
  group('POSTenderDTO wire format', () {
    test('reads the code of a built-in method as the API sends it', () {
      for (final code in ['CASH', 'TRANSFER', 'EDC', 'QRIS', 'KOMPLIMEN']) {
        expect(parse('{"method":"$code","amount":1}').method, code);
      }
    });

    // The methods are the company's own now: one it added is recorded by its id, and a
    // payment queued before a method was retired still names it. Neither may throw.
    test(
      'reads a method the company added (its id) and a retired one (GIRO)',
      () {
        expect(
          parse('{"method":"01JABCDEFGHJKMNPQRSTVWXYZ0","amount":1}').method,
          '01JABCDEFGHJKMNPQRSTVWXYZ0',
        );
        expect(parse('{"method":"GIRO","amount":1}').method, 'GIRO');
      },
    );

    test('writes the code back exactly as it was given', () {
      const dto = POSTenderDTO(method: 'QRIS', amount: 5);
      expect(dto.toJson()['method'], 'QRIS');
      const added = POSTenderDTO(method: '01JPM', amount: 5);
      expect(added.toJson()['method'], '01JPM');
    });

    test('maps account_id and reference', () {
      final dto = parse(
        '{"method":"TRANSFER","amount":1,"account_id":"acc-1","reference":"r-9"}',
      );
      expect(dto.accountId, 'acc-1');
      expect(dto.reference, 'r-9');
    });

    test('leaves account_id and reference null when absent', () {
      final dto = parse('{"method":"CASH","amount":1}');
      expect(dto.accountId, isNull);
      expect(dto.reference, isNull);
    });

    // The code is the server's key, compared exactly there; folding its case here would
    // send a different method than the one recorded.
    test('keeps the code as sent, without changing its case', () {
      expect(parse('{"method":"cash","amount":1}').method, 'cash');
    });

    test('refuses a payment without a method', () {
      expect(() => parse('{"amount":1}'), throwsA(isA<TypeError>()));
    });
  });

  group('POSTenderDTO money', () {
    // `jsonDecode` yields int for `10` and double for `10.5`, `1e2` and `10.0`.
    // A field cast `as double` throws on the first; `num` accepts all four.
    test('accepts a whole-number amount (int)', () {
      expect(parse('{"method":"CASH","amount":10}').amount, 10);
    });

    test('accepts a fractional amount (double)', () {
      expect(parse('{"method":"CASH","amount":10.5}').amount, 10.5);
    });

    test('accepts exponent and trailing-zero forms (double)', () {
      expect(parse('{"method":"CASH","amount":1e2}').amount, 100);
      expect(parse('{"method":"CASH","amount":10.0}').amount, 10);
    });

    test('rejects a non-numeric amount', () {
      expect(
        () => parse('{"method":"CASH","amount":"10"}'),
        throwsA(isA<TypeError>()),
      );
    });
  });

  group('POSSale', () {
    Map<String, dynamic> sale([String status = 'POSTED']) =>
        jsonDecode('''
{"id":"x1","number":"POS-0001","shift_id":"s1","outlet_id":"o1","cashier_id":"u1",
 "transaction_date":"2026-09-20","subtotal":90000,"discount_amount":0,"tax_amount":0,
 "grand_total":87500.5,"tendered_amount":100000,"change_amount":12499.5,
 "status":"$status","created_at":"2026-09-20T03:00:00Z",
 "payments":[{"id":"p1","method":"GIRO","amount":87500.5,"reference":"r-1"}],
 "cashier":{"id":"u1","name":"Sari"}}''')
            as Map<String, dynamic>;

    test('reads the wire status, not the Dart name', () {
      expect(POSSale.fromJson(sale('POSTED')).status, POSSaleStatus.posted);
      expect(POSSale.fromJson(sale('VOID')).status, POSSaleStatus.voided);
    });

    test('reads a status this build does not know as null', () {
      expect(POSSale.fromJson(sale('ARCHIVED')).status, isNull);
    });

    test('accepts money as int and as double', () {
      final s = POSSale.fromJson(sale());

      expect(s.subtotal, 90000); // int
      expect(s.grandTotal, 87500.5); // double
      expect(s.tenderedAmount, 100000);
      expect(s.changeAmount, 12499.5);
    });

    test('reads the identity a receipt and the list need', () {
      final s = POSSale.fromJson(sale());

      expect(s.id, 'x1');
      expect(s.number, 'POS-0001');
      expect(s.transactionDate, '2026-09-20');
      expect(s.createdAt, '2026-09-20T03:00:00Z');
      expect(s.cashier?.name, 'Sari');
    });

    test('preserves invoice_id for the analytics transaction identity', () {
      final parsed = POSSale.fromJson(sale()..['invoice_id'] = 'inv_1');
      expect(parsed.toJson()['invoice_id'], 'inv_1');
      expect(POSSale.fromJson(sale()).toJson()['invoice_id'], isNull);
    });

    test('leaves the optional fields null when the API omits them', () {
      final s = POSSale.fromJson(sale());

      expect(s.notes, isNull);
      expect(s.tableNumber, isNull);
      expect(s.queueNumber, isNull);
      expect(s.clientRef, isNull);
      expect(s.paidAt, isNull);
    });

    test('reads payments with the method as a plain string', () {
      // A sale from before 2026-09-09 can carry GIRO, which the till no longer offers.
      // The receipt prints the string as it is.
      final p = POSSale.fromJson(sale()).payments!.single;

      expect(p.method, 'GIRO');
      expect(p.amount, 87500.5);
      expect(p.reference, 'r-1');
    });

    test('reads the method name the server resolved for a payment', () {
      final json = sale()
        ..['payments'] = [
          {
            'id': 'p1',
            'method': '01JPM',
            'method_name': 'Dompet Toko',
            'amount': 10000,
          },
        ];

      final p = POSSale.fromJson(json).payments!.single;

      expect(p.method, '01JPM');
      expect(p.methodName, 'Dompet Toko');
    });

    // An older server sends no name: the label falls back to the till's own words.
    test('leaves the method name null when the server sends none', () {
      expect(POSSale.fromJson(sale()).payments!.single.methodName, isNull);
    });

    test('reads a sale with no payments loaded as null, not empty', () {
      // "Not loaded" and "no payments" are different answers: the list endpoint does not
      // preload them, and a receipt must not read that as "paid nothing".
      final json = sale()..remove('payments');

      expect(POSSale.fromJson(json).payments, isNull);
    });

    Map<String, dynamic> withInvoice(String items) =>
        sale()..['invoice'] = jsonDecode('{"items":$items}');

    test('reads the goods sold from the invoice, money as int and double', () {
      final s = POSSale.fromJson(
        withInvoice('''[
          {"id":"i1","product_id":"p1","quantity":2,"price":15000,
           "line_subtotal":30000,"line_total":33300,"description":"",
           "product":{"id":"p1","name":"Kopi Susu"}},
          {"id":"i2","product_id":"p2","quantity":1.5,"price":1000.5,
           "line_subtotal":1500.75,"line_total":1500.75,"description":"Bungkus"}
        ]'''),
      );

      final items = s.invoice!.items;
      expect(items, hasLength(2));
      expect(items[0].id, 'i1');
      expect(items[0].product?.name, 'Kopi Susu');
      expect(items[0].quantity, 2); // int
      expect(items[0].lineTotal, 33300);
      expect(items[1].quantity, 1.5); // double
      expect(items[1].price, 1000.5);
      expect(items[1].description, 'Bungkus');
      expect(items[1].product, isNull);
    });

    test('reads the line note, and null for a line without one', () {
      final s = POSSale.fromJson(
        withInvoice('''[
          {"id":"i1","quantity":1,"price":15000,"line_subtotal":15000,
           "line_total":15000,"note":"tidak pedas"},
          {"id":"i2","quantity":1,"price":15000,"line_subtotal":15000,
           "line_total":15000,"note":null},
          {"id":"i3","quantity":1,"price":15000,"line_subtotal":15000,
           "line_total":15000}
        ]'''),
      );
      expect(s.invoice!.items.map((i) => i.note).toList(), [
        'tidak pedas',
        null,
        null,
      ]);
    });

    test('reads the percent the bill discount was, 0 when none was sent', () {
      expect(POSSale.fromJson(sale()).discountPercent, 0);
      final withPercent = sale()
        ..['discount_amount'] = 3482
        ..['discount_percent'] = 10.5;
      expect(POSSale.fromJson(withPercent).discountPercent, 10.5);
    });

    test('has no invoice when the endpoint did not load it', () {
      // The list endpoint never does: "not loaded" is not "sold nothing".
      expect(POSSale.fromJson(sale()).invoice, isNull);
    });

    test('reads an invoice whose items came as null as having none', () {
      // A Go nil slice marshals to `null`, and the detail must still open.
      final json = sale()..['invoice'] = {'items': null};

      expect(POSSale.fromJson(json).invoice!.items, isEmpty);
    });
  });

  group('POSCheckoutDTO', () {
    const item = POSCheckoutItemDTO(
      productId: 'p1',
      unitId: 'u1',
      quantity: 2,
      price: 15000,
    );
    const cash = POSTenderDTO(method: 'CASH', amount: 30000);
    const minimal = POSCheckoutDTO(
      outletId: 'o1',
      transactionDate: '2026-09-20',
      items: [item],
      payments: [cash],
    );

    test('writes the wire names the API validates', () {
      final json = minimal.toJson();

      expect(json['outlet_id'], 'o1');
      expect(json['transaction_date'], '2026-09-20');
    });

    test('leaves out every optional field that was not set', () {
      // An optional field sent as null is not "absent" to a server that validates
      // `omitempty,ulid`: the cashier has taken the money by the time it is refused
      // (`pos-checkout.ts`). The keys must simply not be there.
      expect(
        minimal.toJson().keys,
        unorderedEquals(['outlet_id', 'transaction_date', 'items', 'payments']),
      );
    });

    test('sends the sales channel only when the till names one', () {
      // Absent: the server takes the outlet's default channel, else Langsung, which is also
      // what a device from before channels gets.
      expect(minimal.toJson().containsKey('sales_channel_id'), isFalse);
      final json = minimal.copyWith(salesChannelId: 'gofood').toJson();
      expect(json['sales_channel_id'], 'gofood');
      expect(
        POSCheckoutDTO.fromJson(
          jsonDecode(jsonEncode(json)) as Map<String, dynamic>,
        ).salesChannelId,
        'gofood',
      );
      expect(POSCheckoutDTO.fromJson(minimal.toJson()).salesChannelId, isNull);
    });

    test('sends the optional fields that were set, including client_ref', () {
      final json = minimal
          .copyWith(
            shiftId: 's1',
            customerId: 'c1',
            discountAmount: 1000,
            discountPercent: 10,
            notes: 'tanpa gula',
            tableNumber: '7',
            queueNumber: 'A12',
            clientRef: '01J8ZV0000000000000000ABCD',
            paidAt: '2026-09-20T03:00:00Z',
          )
          .toJson();

      expect(json['shift_id'], 's1');
      expect(json['customer_id'], 'c1');
      expect(json['discount_amount'], 1000);
      expect(json['discount_percent'], 10);
      expect(json['notes'], 'tanpa gula');
      expect(json['table_number'], '7');
      expect(json['queue_number'], 'A12');
      expect(json['client_ref'], '01J8ZV0000000000000000ABCD');
      expect(json['paid_at'], '2026-09-20T03:00:00Z');
    });

    test('writes the items as plain maps, so the body is already JSON', () {
      final items = minimal.toJson()['items'];

      expect(items, [
        {'product_id': 'p1', 'unit_id': 'u1', 'quantity': 2, 'price': 15000},
      ]);
    });

    test('writes an item discount only when one was set', () {
      final json = const POSCheckoutItemDTO(
        productId: 'p1',
        unitId: 'u1',
        quantity: 1,
        price: 5000,
        discountPercent: 10,
      ).toJson();

      expect(json['discount_percent'], 10);
      expect(json.containsKey('discount_amount'), isFalse);
    });

    test('writes an item note only when one was set', () {
      const item = POSCheckoutItemDTO(
        productId: 'p1',
        unitId: 'u1',
        quantity: 1,
        price: 5000,
      );
      expect(item.toJson().containsKey('note'), isFalse);
      expect(
        item.copyWith(note: 'tidak pedas').toJson()['note'],
        'tidak pedas',
      );
    });

    test('writes the payments with the wire method and no empty keys', () {
      // A tender's `account_id` and `reference` are absent for cash. `null` would be
      // sent for both if the tender kept json_serializable's default.
      final payments = minimal.toJson()['payments'];

      expect(payments, [
        {'method': 'CASH', 'amount': 30000},
      ]);
    });
  });

  // The invoice types are only ever *decoded* today — a sale arrives from the server with its
  // invoice attached — so nothing caught that they cannot be encoded. The offline queue does
  // encode them: a queued sale's goods are stored as JSON text so the temporary receipt can be
  // printed without the server (`plan/offline-queue/README.md` §4.2).
  group('SalesInvoice serialization', () {
    const item = SalesInvoiceItem(
      id: 'i1',
      quantity: 2,
      price: 15000,
      lineSubtotal: 30000,
      lineTotal: 30000,
      description: 'Kopi Susu',
      product: SalesInvoiceItemProduct(id: 'p1', name: 'Kopi Susu'),
    );

    test('toJson writes plain maps, not live objects', () {
      // Without `explicitToJson` the nested `product` stays a `NamedRef` instance, and
      // `jsonEncode` on the *map* — which is what a store that keeps this as text does —
      // fails with "not a subtype of Map<String, dynamic>".
      final json = item.toJson();

      expect(json['product'], {'id': 'p1', 'name': 'Kopi Susu'});
      expect(jsonEncode(json), isA<String>());
    });

    test(
      'a line note survives a full encode and decode, and is absent when null',
      () {
        expect(item.toJson().containsKey('note'), isFalse);
        final noted = item.copyWith(note: 'tanpa es');
        expect(
          SalesInvoiceItem.fromJson(jsonDecode(jsonEncode(noted.toJson()))),
          noted,
        );
      },
    );

    test('an invoice with items survives a full encode and decode', () {
      const invoice = SalesInvoice(items: [item]);

      final text = jsonEncode(invoice.toJson());

      expect(SalesInvoice.fromJson(jsonDecode(text)), invoice);
    });

    test('the field names are the wire names, not the Dart ones', () {
      // The store writes this and reads it back, so a rename of a Dart field would silently
      // change what the database holds.
      expect(
        item.toJson().keys,
        unorderedEquals([
          'id',
          'quantity',
          'price',
          'tax_rate',
          'is_tax_inclusive',
          'line_subtotal',
          'line_tax',
          'line_total',
          'description',
          'product',
        ]),
      );
    });
  });

  group('POSPreferences', () {
    test('reads the settings the till branches on', () {
      final p = POSPreferences.fromJson(
        jsonDecode('''
{"require_shift":false,"show_table_number":true,"show_queue_number":true,
 "queue_number_auto":true,"show_product_sales_summary":true,
 "cash_account_id":"a1","receipt_footer_text":"Terima kasih"}''')
            as Map<String, dynamic>,
      );

      expect(p.requireShift, isFalse);
      expect(p.showTableNumber, isTrue);
      expect(p.showQueueNumber, isTrue);
      expect(p.queueNumberAuto, isTrue);
      expect(p.showProductSalesSummary, isTrue);
      expect(p.cashAccountId, 'a1');
      expect(p.receiptFooterText, 'Terima kasih');
    });

    test('reads the customer the company nominates', () {
      // The server attributes a sale to this customer when the till sends none
      // (`pos_service.go:1509`), and refuses the sale with `pos_customer_required` when there is
      // no default either. The till reads it so the cashier can see who the sale is for.
      final p = POSPreferences.fromJson(
        jsonDecode('{"require_shift":true,"default_customer_id":"c1"}')
            as Map<String, dynamic>,
      );

      expect(p.defaultCustomerId, 'c1');
    });

    test('treats the optional flags as off when the API omits them', () {
      // "Off by default" is written in `POSPreferences` in `pos.ts` for every one of them.
      final p = POSPreferences.fromJson(
        jsonDecode('{"require_shift":true}') as Map<String, dynamic>,
      );

      expect(p.showTableNumber, isFalse);
      expect(p.showQueueNumber, isFalse);
      expect(p.queueNumberAuto, isFalse);
      expect(p.showProductSalesSummary, isFalse);
      expect(p.cashAccountId, isNull);
      expect(p.receiptFooterText, isNull);
      expect(p.defaultCustomerId, isNull);
    });
  });

  group('receipt layouts', () {
    List<POSReceiptLayout> read(Object? layouts) => POSPreferences.fromJson(
      jsonDecode(
            jsonEncode({'require_shift': true, 'receipt_layouts': layouts}),
          )
          as Map<String, dynamic>,
    ).receiptLayouts;

    const row = {
      'slot': 'item',
      'text': 'Terapis: {sales}',
      'align': 'left',
      'bold': false,
    };
    const salon = {
      'id': 'L1',
      'name': 'Salon',
      'branch_ids': ['b1'],
      'outlet_ids': ['o1', 'o2'],
      'hidden': ['cashier', 'item_note'],
      'rows': [row],
    };

    test('reads a layout as the server sends it, and writes it back', () {
      final layout = read([salon]).single;
      expect(layout.name, 'Salon');
      expect(layout.branchIds, ['b1']);
      expect(layout.outletIds, ['o1', 'o2']);
      expect(layout.hidden, [POSReceiptPart.cashier, POSReceiptPart.itemNote]);
      expect(layout.rows.single.slot, POSReceiptSlot.item);
      expect(layout.rows.single.text, 'Terapis: {sales}');
      expect(jsonDecode(jsonEncode(layout)), salon);
    });

    test('the names under the title: what the server sends, and the outlet or '
        'the general choice for anything else', () {
      const modes = {
        'OUTLET': POSReceiptNameMode.outlet,
        'COMPANY': POSReceiptNameMode.company,
        'BOTH': POSReceiptNameMode.both,
        'BRANCH': POSReceiptNameMode.outlet,
        3: POSReceiptNameMode.outlet,
        '': null,
        null: null,
      };
      for (final MapEntry(key: sent, value: read) in modes.entries) {
        final settings = POSPreferences.fromJson({
          'require_shift': true,
          'receipt_name_mode': sent,
          'receipt_layouts': [
            {...salon, 'name_mode': sent},
          ],
        });
        expect(
          settings.receiptNameMode,
          read ?? POSReceiptNameMode.outlet,
          reason: '$sent',
        );
        expect(settings.receiptLayouts.single.nameMode, read, reason: '$sent');
        // As the tablet keeps it.
        expect(
          POSPreferences.fromJson(
            jsonDecode(jsonEncode(settings)) as Map<String, dynamic>,
          ),
          settings,
        );
      }
      final older = POSPreferences.fromJson(const {
        'require_shift': true,
        'receipt_layouts': [salon],
      });
      expect(older.receiptNameMode, POSReceiptNameMode.outlet);
      expect(older.receiptLayouts.single.nameMode, isNull);
    });

    test('absent, null, empty and unreadable lists read as the standard '
        'receipt', () {
      expect(
        POSPreferences.fromJson(const {'require_shift': true}).receiptLayouts,
        isEmpty,
      );
      for (final value in [
        null,
        const <Object>[],
        'x',
        3,
        const {'a': 1},
      ]) {
        expect(read(value), isEmpty, reason: '$value');
      }
    });

    test('null lists in a layout (a Go nil slice) read as empty', () {
      final layout = read([
        {
          'id': 'L1',
          'name': 'Semua',
          'branch_ids': null,
          'outlet_ids': null,
          'hidden': null,
          'rows': null,
        },
      ]).single;
      expect(layout.branchIds, isEmpty);
      expect(layout.outletIds, isEmpty);
      expect(layout.hidden, isEmpty);
      expect(layout.rows, isEmpty);
    });

    test('a layout it cannot read is left out alone', () {
      // Places that cannot be read must not turn into "every place".
      final layouts = read([
        {...salon, 'outlet_ids': 'o1'},
        null,
        7,
        {...salon, 'id': 'L2'},
      ]);
      expect(layouts.map((l) => l.id), ['L2']);
    });

    test('a row or a hidden part it does not know is left out alone', () {
      final layout = read([
        {
          ...salon,
          'hidden': ['total', 'table', 4],
          'rows': [
            {...row, 'slot': 'qr'},
            {'slot': 'top'},
            null,
            {'slot': 'bottom', 'text': 'Sampai jumpa', 'align': 'justify'},
          ],
        },
      ]).single;
      expect(layout.hidden, [POSReceiptPart.table]);
      expect(layout.rows.single.text, 'Sampai jumpa');
      expect(layout.rows.single.align, POSReceiptAlign.left);
      expect(layout.rows.single.bold, isFalse);
    });
  });

  group('who and what a receipt layout names', () {
    test('a sale carries its salespeople, customer, channel and branch', () {
      final sale = POSSale.fromJson(
        jsonDecode('''
{"id":"s","number":"N","shift_id":"","outlet_id":"o","cashier_id":"u","branch_id":"b1",
 "transaction_date":"2027-01-01","subtotal":1,"discount_amount":0,"tax_amount":0,
 "grand_total":1,"tendered_amount":1,"change_amount":0,"created_at":"2027-01-01T00:00:00Z",
 "sales_channel":{"id":"c1","name":"GoFood"},
 "invoice":{"sales":{"id":"x","name":"Ani"},"customer":{"id":"k","name":"Ibu Sri"},
  "items":[{"id":"i","quantity":1,"price":1,"line_subtotal":1,"line_total":1,
   "sales":{"id":"y","name":"Budi"},"product":{"id":"p","name":"Potong","sku":"PTG"}}]}}''')
            as Map<String, dynamic>,
      );
      expect(sale.branchId, 'b1');
      expect(sale.salesChannel?.name, 'GoFood');
      expect(sale.invoice?.sales?.name, 'Ani');
      expect(sale.invoice?.customer?.name, 'Ibu Sri');
      expect(sale.invoice?.items.single.sales?.name, 'Budi');
      expect(sale.invoice?.items.single.product?.sku, 'PTG');
    });

    test('a line without them writes none of the keys', () {
      const line = SalesInvoiceItem(
        id: 'i',
        quantity: 1,
        price: 1,
        lineSubtotal: 1,
        lineTotal: 1,
        product: SalesInvoiceItemProduct(id: 'p', name: 'Potong'),
      );
      expect(line.toJson().containsKey('sales'), isFalse);
      expect((line.toJson()['product'] as Map).containsKey('sku'), isFalse);
    });
  });

  group('POS tax wire fields', () {
    test('reads the company-wide tax settings', () {
      final p = POSPreferences.fromJson(
        jsonDecode('''
          {"require_shift":true,"tax_enabled":true,"price_includes_tax":true}''')
            as Map<String, dynamic>,
      );

      final wire = p.toJson();
      expect(wire['tax_enabled'], isTrue);
      expect(wire['price_includes_tax'], isTrue);
    });

    test('defaults both tax settings off when absent', () {
      final p = POSPreferences.fromJson(
        jsonDecode('{"require_shift":true}') as Map<String, dynamic>,
      );

      expect(p.taxEnabled, isFalse);
      expect(p.priceIncludesTax, isFalse);
    });

    test('round-trips a checkout item tax id', () {
      final item = POSCheckoutItemDTO.fromJson(
        jsonDecode('''
          {"product_id":"p1","unit_id":"u1","quantity":1,"price":10000,
           "tax_id":"tax_1"}''')
            as Map<String, dynamic>,
      );

      expect(item.toJson()['tax_id'], 'tax_1');
    });

    test('keeps invoice line discounts available to the receipt', () {
      final item = SalesInvoiceItem.fromJson(
        jsonDecode('''
          {"id":"i1","quantity":1,"price":10000,"line_subtotal":9000,
           "line_total":9990,"discount_percent":10}''')
            as Map<String, dynamic>,
      );

      expect(item.toJson()['discount_percent'], 10);
    });

    test('round-trips tax details on an invoice item', () {
      final item = SalesInvoiceItem.fromJson(
        jsonDecode('''
          {"id":"i1","quantity":1,"price":10000,"line_subtotal":9009.01,
           "line_tax":990.99,"line_total":10000,"tax_id":"tax_1",
           "tax_rate":11,"is_tax_inclusive":true}''')
            as Map<String, dynamic>,
      );

      final wire = item.toJson();
      expect(wire['tax_id'], 'tax_1');
      expect(wire['tax_rate'], 11);
      expect(wire['is_tax_inclusive'], isTrue);
      expect(wire['line_tax'], 990.99);
    });

    test('keeps the product category the kitchen ticket groups by', () {
      // The single-sale endpoint preloads Items.Product.Category and its Parent; the queue
      // writes the item back out, so the category has to survive the round trip too.
      final item = SalesInvoiceItem.fromJson(
        jsonDecode('''
          {"id":"i1","quantity":1,"price":10000,"line_subtotal":10000,
           "line_total":10000,
           "product":{"id":"p1","name":"Es Teh","category":{"id":"c2","name":"Teh",
             "parent_id":"c1","parent":{"id":"c1","name":"Minuman"}}}}''')
            as Map<String, dynamic>,
      );

      expect(item.product?.name, 'Es Teh');
      expect(item.product?.category?.parent?.name, 'Minuman');
      final again = SalesInvoiceItem.fromJson(
        jsonDecode(jsonEncode(item.toJson())) as Map<String, dynamic>,
      );
      expect(again, item);
    });
  });

  group('another unit than the product\'s own', () {
    test('a checkout line writes the content right behind its unit', () {
      const item = POSCheckoutItemDTO(
        productId: 'p1',
        unitId: 'dus',
        unitFactor: 40,
        quantity: 2,
        price: 110000,
      );

      expect(
        jsonEncode(item.toJson()),
        '{"product_id":"p1","unit_id":"dus","unit_factor":40,"quantity":2,'
        '"price":110000}',
      );
      expect(
        POSCheckoutItemDTO.fromJson(
          jsonDecode(jsonEncode(item)) as Map<String, dynamic>,
        ),
        item,
      );
    });

    // The server compares the content only when it is sent, and a sale queued by an older build
    // has none.
    test('a checkout line in the own unit writes no content', () {
      const item = POSCheckoutItemDTO(
        productId: 'p1',
        unitId: 'bks',
        quantity: 2,
        price: 3000,
      );

      expect(item.toJson().containsKey('unit_factor'), isFalse);
      expect(
        POSCheckoutItemDTO.fromJson({
          'product_id': 'p1',
          'unit_id': 'bks',
          'quantity': 2,
          'price': 3000,
        }).unitFactor,
        isNull,
      );
    });

    test('a sale line reads its unit, and the units of its product', () {
      final item = SalesInvoiceItem.fromJson(
        jsonDecode('''
          {"id":"i1","quantity":2,"price":110000,"line_subtotal":220000,
           "line_total":220000,"unit_id":"dus","unit_factor":40,
           "unit":{"id":"dus","name":"Dus"},
           "product":{"id":"p1","name":"Mie","unit_id":"bks",
             "units":[{"unit_id":"dus","quantity":40,"unit":{"id":"dus","name":"Dus"}}]}}''')
            as Map<String, dynamic>,
      );

      expect(item.unitId, 'dus');
      expect(item.unitFactor, 40);
      expect(item.unit?.name, 'Dus');
      expect(item.product?.unitId, 'bks');
      expect(item.product?.units?.single.unit?.name, 'Dus');
      // The offline queue keeps the line as text.
      expect(
        SalesInvoiceItem.fromJson(
          jsonDecode(jsonEncode(item)) as Map<String, dynamic>,
        ),
        item,
      );
    });

    test('a billed line reads its unit, and none from an older answer', () {
      const plain =
          '{"charge_id":"ch","quantity":2,"product":{"id":"p","name":"n","unit_id":"u"}}';
      final own = POSVisitLine.fromJson(
        jsonDecode(plain) as Map<String, dynamic>,
      );
      final box = POSVisitLine.fromJson({
        ...jsonDecode(plain) as Map<String, dynamic>,
        'unit_id': 'dus',
        'unit_factor': 40,
      });

      expect(own.unitId, isNull);
      expect(own.unitFactor, isNull);
      expect(own.toJson().keys, isNot(contains('unit_id')));
      expect(box.unitId, 'dus');
      expect(box.unitFactor, 40);
    });
  });

  group('POSCatalogResponse', () {
    POSCatalogResponse read(String json) =>
        POSCatalogResponse.fromJson(jsonDecode(json) as Map<String, dynamic>);

    test('reads a page and where the next one starts', () {
      final page = read(
        '{"version":"v1","unchanged":false,'
        '"products":[{"id":"p","name":"Mie","unit_id":"bks"}],'
        '"next":"p","synced_at":"2026-12-31T01:00:00Z"}',
      );

      expect(page.version, 'v1');
      expect(page.unchanged, isFalse);
      expect(page.products.single.id, 'p');
      expect(page.next, 'p');
      expect(page.syncedAt, '2026-12-31T01:00:00Z');
    });

    test('reads an unchanged answer, and a null list as empty', () {
      final page = read(
        '{"version":"v1","unchanged":true,"products":null,"next":null,'
        '"synced_at":"2026-12-31T01:00:00Z"}',
      );

      expect(page.unchanged, isTrue);
      expect(page.products, isEmpty);
      expect(page.next, isNull);
    });
  });

  // `POSQuickProductDTO` / `POSQuickCustomerDTO` in the server's `dto/pos.go`. Optional fields
  // are validated `omitempty` there, so an unfilled one must be absent, not `null`.
  group('adding from the till', () {
    test('a product sends its barcode only when it has one', () {
      expect(
        const POSQuickProductDTO(
          name: 'Es Teh',
          sellPrice: 5000,
          barcode: '899',
        ).toJson(),
        {'name': 'Es Teh', 'sell_price': 5000, 'barcode': '899'},
      );
    });

    test('a product without a unit leaves unit_id out, so PCS is used', () {
      expect(
        const POSQuickProductDTO(name: 'Es Teh', sellPrice: 5000).toJson(),
        {'name': 'Es Teh', 'sell_price': 5000},
      );
    });

    test('a product with a unit sends it, and a zero price as zero', () {
      expect(
        const POSQuickProductDTO(
          name: 'Es Teh',
          sellPrice: 0,
          unitId: 'u1',
        ).toJson(),
        {'name': 'Es Teh', 'sell_price': 0, 'unit_id': 'u1'},
      );
    });

    test('a customer sends only what was filled in', () {
      expect(const POSQuickCustomerDTO(name: 'Sari').toJson(), {
        'name': 'Sari',
      });
      expect(
        const POSQuickCustomerDTO(
          name: 'Sari',
          phone: '0812',
          email: 'sari@contoh.id',
        ).toJson(),
        {'name': 'Sari', 'phone': '0812', 'email': 'sari@contoh.id'},
      );
    });
  });

  // What `GET /pos/sales/:id` answers for a sale with promotions (`packages/types/src/sales.ts`
  // and `SalesInvoicePromotion` in `promotion.ts`).
  group('sale promotion fields', () {
    const promotedLine = '''
      {"id":"itm_1","quantity":2,"price":10000,"line_subtotal":16758,
       "line_total":16758,"discount_formula":"10+5+2",
       "manual_discount_formula":"5+2","initial_discount_formula":"5",
       "initial_discount_source":"ADJUSTMENT","initial_discount_label":"Grosir",
       "excludes_header_discount":false,
       "promotions":[{"id":"t1","invoice_id":"inv_1","invoice_item_id":"itm_1",
         "promotion_id":"prm_1","promotion_name":"Promo Kopi","sequence":1,
         "formula":"10","discount_amount":2000}]}''';

    test('a line reads its formula, its parts and its promotion trail', () {
      final item = SalesInvoiceItem.fromJson(
        jsonDecode(promotedLine) as Map<String, dynamic>,
      );
      expect(item.discountFormula, '10+5+2');
      expect(item.manualDiscountFormula, '5+2');
      expect(item.initialDiscountFormula, '5');
      expect(item.initialDiscountSource, POSInitialDiscountSource.adjustment);
      expect(item.initialDiscountLabel, 'Grosir');
      expect(item.excludesHeaderDiscount, isFalse);
      expect(item.promotions, [
        const SalesInvoicePromotion(
          id: 't1',
          invoiceItemId: 'itm_1',
          promotionId: 'prm_1',
          promotionName: 'Promo Kopi',
          sequence: 1,
          formula: '10',
          discountAmount: 2000,
        ),
      ]);
      // The offline queue writes the line back out and reads it again.
      expect(
        SalesInvoiceItem.fromJson(
          jsonDecode(jsonEncode(item.toJson())) as Map<String, dynamic>,
        ),
        item,
      );
    });

    test('a source this build does not know reads as none, not a crash', () {
      final item = SalesInvoiceItem.fromJson(
        jsonDecode(promotedLine.replaceFirst('"ADJUSTMENT"', '"LOYALTY"'))
            as Map<String, dynamic>,
      );
      expect(item.initialDiscountSource, isNull);
      expect(item.initialDiscountFormula, '5');
    });

    test('a line the server stored with nulls and no trail still opens', () {
      final item = SalesInvoiceItem.fromJson(
        jsonDecode('''
          {"id":"i1","quantity":1,"price":10000,"line_subtotal":10000,
           "line_total":10000,"discount_formula":null,
           "manual_discount_formula":null,"initial_discount_formula":null,
           "initial_discount_source":null,"initial_discount_label":null,
           "promotions":null}''')
            as Map<String, dynamic>,
      );
      expect(item.promotions, isNull);
      expect(item.initialDiscountSource, isNull);
      expect(item.excludesHeaderDiscount, isNull);
    });

    test('the invoice reads its transaction promotions and their total', () {
      final invoice = SalesInvoice.fromJson(
        jsonDecode('''
          {"items":[],"promotion_discount_amount":5000,
           "promotions":[{"id":"t2","invoice_id":"inv_1","invoice_item_id":null,
             "promotion_id":"prm_t","promotion_name":"Belanja Hemat","sequence":1,
             "formula":"#5000","discount_amount":5000}]}''')
            as Map<String, dynamic>,
      );
      expect(invoice.promotionDiscountAmount, 5000);
      expect(invoice.promotions?.single.promotionName, 'Belanja Hemat');
      expect(invoice.promotions?.single.invoiceItemId, isNull);
      expect(
        SalesInvoice.fromJson(
          jsonDecode(jsonEncode(invoice.toJson())) as Map<String, dynamic>,
        ),
        invoice,
      );
    });

    test('an invoice without promotions writes none of the new keys', () {
      // A queued receipt of an older shape must read back, and a new one without promotions
      // must look exactly like it.
      expect(const SalesInvoice().toJson().keys, ['items']);
    });
  });

  group('checkout promotion fields', () {
    test('a line with promotion parts writes them, false included', () {
      const item = POSCheckoutItemDTO(
        productId: 'p',
        unitId: 'u',
        quantity: 1,
        price: 15000,
        discountFormula: '10+5',
        manualDiscountFormula: '5',
        promotions: [
          POSAppliedPromotionInput(promotionId: 'prm', formula: '10'),
        ],
        initialDiscountFormula: '5',
        initialDiscountSource: POSInitialDiscountSource.adjustment,
        initialDiscountLabel: 'Grosir',
        excludesHeaderDiscount: false,
      );
      final json =
          jsonDecode(jsonEncode(item.toJson())) as Map<String, dynamic>;
      expect(json['discount_formula'], '10+5');
      expect(json['manual_discount_formula'], '5');
      expect(json['promotions'], [
        {'promotion_id': 'prm', 'formula': '10'},
      ]);
      expect(json['initial_discount_source'], 'ADJUSTMENT');
      expect(json['initial_discount_label'], 'Grosir');
      expect(json['excludes_header_discount'], false);
      expect(POSCheckoutItemDTO.fromJson(json), item);
    });

    test('a plain line writes none of them', () {
      const item = POSCheckoutItemDTO(
        productId: 'p',
        unitId: 'u',
        quantity: 1,
        price: 15000,
        discountPercent: 10,
      );
      expect(item.toJson().keys.toSet(), {
        'product_id',
        'unit_id',
        'quantity',
        'price',
        'discount_percent',
      });
    });

    test('the sale carries transaction promotions and the override log', () {
      const dto = POSCheckoutDTO(
        outletId: 'o',
        transactionDate: '2026-12-09',
        items: [],
        payments: [],
        promotions: [POSAppliedPromotionInput(promotionId: 't', formula: '5')],
        discountOverrides: [
          POSDiscountOverride(
            kind: POSDiscountOverrideKind.promotion,
            promotionId: 'p',
            before: '10',
          ),
        ],
      );
      final json = jsonDecode(jsonEncode(dto.toJson())) as Map<String, dynamic>;
      expect(json['promotions'], [
        {'promotion_id': 't', 'formula': '5'},
      ]);
      expect((json['discount_overrides'] as List).single, {
        'kind': 'PROMOTION',
        'line_no': null,
        'promotion_id': 'p',
        'before': '10',
        'after': null,
      });
      expect(POSCheckoutDTO.fromJson(json), dto);
      const plain = POSCheckoutDTO(
        outletId: 'o',
        transactionDate: '2026-12-09',
        items: [],
        payments: [],
      );
      expect(plain.toJson().containsKey('promotions'), isFalse);
      expect(plain.toJson().containsKey('discount_overrides'), isFalse);
    });
  });

  group('serial numbers on the checkout', () {
    const base = POSCheckoutItemDTO(
      productId: 'p',
      unitId: 'u',
      quantity: 1,
      price: 15000,
    );

    test('a line without the field writes no serial_numbers key', () {
      expect(base.serialNumbers, isNull);
      expect(base.toJson().containsKey('serial_numbers'), isFalse);
      expect(base.toJson(), {
        'product_id': 'p',
        'unit_id': 'u',
        'quantity': 1,
        'price': 15000,
      });
    });

    test(
      'an empty list is written: the till knows numbers, the line has none',
      () {
        final json = base.copyWith(serialNumbers: const []).toJson();

        expect(json.containsKey('serial_numbers'), isTrue);
        expect(json['serial_numbers'], <Object?>[]);
      },
    );

    test('writes serial numbers without a quantity and lots with one', () {
      final item = base.copyWith(
        serialNumbers: const [
          POSSerialAssignmentInput(number: 'A1'),
          POSSerialAssignmentInput(number: 'LOT-1', quantity: 2),
        ],
      );
      final json =
          jsonDecode(jsonEncode(item.toJson())) as Map<String, dynamic>;

      expect(json['serial_numbers'], [
        {'number': 'A1'},
        {'number': 'LOT-1', 'quantity': 2},
      ]);
      expect(POSCheckoutItemDTO.fromJson(json), item);
    });

    test('serial_numbers is the last key of the line', () {
      final item = base.copyWith(
        note: 'x',
        excludesHeaderDiscount: true,
        serialNumbers: const [POSSerialAssignmentInput(number: 'A1')],
      );

      expect(item.toJson().keys.last, 'serial_numbers');
    });

    test('a line without add-ons writes none of the add-on keys', () {
      final keys = base.copyWith(note: 'x', serialNumbers: const []).toJson();

      expect(keys.keys, [
        'product_id',
        'unit_id',
        'quantity',
        'price',
        'note',
        'serial_numbers',
      ]);
    });

    test('the add-on keys follow serial_numbers and read back', () {
      final item = base.copyWith(
        serialNumbers: const [],
        parentLineNo: 2,
        addonTicketMode: AddonTicketMode.ownCategory,
        menuChoices: const [MenuChoice(group: 'Es', name: 'Dingin')],
      );
      final json =
          jsonDecode(jsonEncode(item.toJson())) as Map<String, dynamic>;

      expect(json.keys.skip(4), [
        'serial_numbers',
        'parent_line_no',
        'addon_ticket_mode',
        'menu_choices',
      ]);
      expect(json['parent_line_no'], 2);
      expect(json['addon_ticket_mode'], 'OWN_CATEGORY');
      expect(json['menu_choices'], [
        {'group': 'Es', 'name': 'Dingin', 'quantity': 1},
      ]);
      expect(POSCheckoutItemDTO.fromJson(json), item);
    });

    test('from_queue is absent unless set, and written when true', () {
      const plain = POSCheckoutDTO(
        outletId: 'o',
        transactionDate: '2026-12-12',
        items: [],
        payments: [],
      );

      expect(plain.fromQueue, isNull);
      expect(plain.toJson().containsKey('from_queue'), isFalse);
      expect(plain.copyWith(fromQueue: true).toJson()['from_queue'], true);
      expect(
        POSCheckoutDTO.fromJson(
          plain.copyWith(fromQueue: true).toJson(),
        ).fromQueue,
        isTrue,
      );
    });
  });

  group('serial numbers on a sold line', () {
    const item = SalesInvoiceItem(
      id: 'i1',
      quantity: 2,
      price: 15000,
      lineSubtotal: 30000,
      lineTotal: 30000,
    );

    // The JSON of a fully filled line as it was written before the serial fields existed. A
    // queued receipt stored by an older build must read back the same, and a line without
    // numbers must write the same bytes.
    test('a line without numbers writes exactly what it wrote before', () {
      const full = SalesInvoiceItem(
        id: 'i1',
        quantity: 2,
        price: 15000,
        discountPercent: 10,
        discountAmount: 500,
        taxId: 't1',
        taxRate: 11,
        isTaxInclusive: true,
        lineSubtotal: 30000,
        lineTax: 3000,
        lineTotal: 33000,
        description: 'Kopi',
        note: 'tanpa es',
        product: SalesInvoiceItemProduct(id: 'p1', name: 'Kopi'),
        discountFormula: '10+5',
        manualDiscountFormula: '5',
        initialDiscountFormula: '5',
        initialDiscountSource: POSInitialDiscountSource.adjustment,
        initialDiscountLabel: 'Grosir',
        excludesHeaderDiscount: false,
      );

      expect(full.toJson(), {
        'id': 'i1',
        'quantity': 2,
        'price': 15000,
        'discount_percent': 10,
        'discount_amount': 500,
        'tax_id': 't1',
        'tax_rate': 11,
        'is_tax_inclusive': true,
        'line_subtotal': 30000,
        'line_tax': 3000,
        'line_total': 33000,
        'description': 'Kopi',
        'note': 'tanpa es',
        'product': {'id': 'p1', 'name': 'Kopi'},
        'discount_formula': '10+5',
        'manual_discount_formula': '5',
        'initial_discount_formula': '5',
        'initial_discount_source': 'ADJUSTMENT',
        'initial_discount_label': 'Grosir',
        'excludes_header_discount': false,
      });
      expect(item.toJson().containsKey('serial_numbers'), isFalse);
    });

    test('reads the numbers the server sent, with the owning product', () {
      final line = SalesInvoiceItem.fromJson(
        jsonDecode(
              '{"id":"i1","quantity":1,"price":1,"line_subtotal":1,"line_total":1,'
              '"serial_numbers":[{"serial_number_id":"sn1","number":"IMEI-1",'
              '"kind":"UNIQUE","quantity":1,"expiry_date":null,"note":null,'
              '"filling_id":null,"product_id":"p1","product_name":"HP"}]}',
            )
            as Map<String, dynamic>,
      );

      expect(line.serialNumbers, hasLength(1));
      expect(line.serialNumbers!.single.number, 'IMEI-1');
      expect(line.serialNumbers!.single.productName, 'HP');
    });

    test('a line with no numbers key or null reads as null', () {
      expect(
        SalesInvoiceItem.fromJson(
          jsonDecode(
                '{"id":"i1","quantity":1,"price":1,"line_subtotal":1,"line_total":1}',
              )
              as Map<String, dynamic>,
        ).serialNumbers,
        isNull,
      );
      expect(
        SalesInvoiceItem.fromJson(
          jsonDecode(
                '{"id":"i1","quantity":1,"price":1,"line_subtotal":1,"line_total":1,'
                '"serial_numbers":null}',
              )
              as Map<String, dynamic>,
        ).serialNumbers,
        isNull,
      );
    });

    test('numbers survive the encode a queued receipt goes through', () {
      final numbered = item.copyWith(
        serialNumbers: const [
          POSSerialAssignment(
            number: 'LOT-1',
            kind: SerialTracking.batch,
            quantity: 2,
            productId: 'p1',
            productName: 'Kopi',
          ),
        ],
      );

      final json =
          jsonDecode(jsonEncode(numbered.toJson())) as Map<String, dynamic>;

      expect(
        (json['serial_numbers'] as List).single,
        isA<Map<String, dynamic>>(),
      );
      expect(SalesInvoiceItem.fromJson(json), numbered);
    });
  });

  group('add-ons on a sold line', () {
    const wire = {
      'id': 'i2',
      'quantity': 2,
      'price': 0,
      'line_subtotal': 0,
      'line_total': 0,
    };
    SalesInvoiceItem read(Map<String, dynamic> more) =>
        SalesInvoiceItem.fromJson(
          jsonDecode(jsonEncode({...wire, ...more})) as Map<String, dynamic>,
        );

    test('an older server or a stored receipt without the fields reads', () {
      final item = read({});

      expect(item.parentItemId, isNull);
      expect(item.lineOrder, isNull);
      expect(item.addonTicketMode, isNull);
      expect(item.menuChoices, isNull);
      expect(
        read({
          'parent_item_id': null,
          'line_order': 0,
          'addon_ticket_mode': null,
          'menu_choices': null,
        }),
        item.copyWith(lineOrder: 0),
      );
    });

    test('an add-on and a menu with text choices read and write back', () {
      final item = read({
        'parent_item_id': 'i1',
        'line_order': 2,
        'addon_ticket_mode': 'OWN_CATEGORY',
        'menu_choices': [
          {'group': 'Level', 'name': 'Sedang', 'quantity': 2},
        ],
      });

      expect(item.parentItemId, 'i1');
      expect(item.lineOrder, 2);
      expect(item.addonTicketMode, AddonTicketMode.ownCategory);
      expect(item.menuChoices, const [
        MenuChoice(group: 'Level', name: 'Sedang', quantity: 2),
      ]);
      expect(
        SalesInvoiceItem.fromJson(
          jsonDecode(jsonEncode(item.toJson())) as Map<String, dynamic>,
        ),
        item,
      );
    });

    test('a ticket mode this build does not know reads as MENU', () {
      expect(
        read({'addon_ticket_mode': 'BAR'}).addonTicketMode,
        AddonTicketMode.menu,
      );
      expect(
        POSCheckoutItemDTO.fromJson(const {
          'product_id': 'p',
          'unit_id': 'u',
          'quantity': 1,
          'price': 1,
          'addon_ticket_mode': 'BAR',
        }).addonTicketMode,
        AddonTicketMode.menu,
      );
    });
  });

  group('serial warnings on a sale', () {
    const sale = {
      'id': 'x1',
      'number': 'POS-0001',
      'shift_id': 's1',
      'outlet_id': 'o1',
      'cashier_id': 'u1',
      'transaction_date': '2026-12-12',
      'subtotal': 1000,
      'discount_amount': 0,
      'tax_amount': 0,
      'grand_total': 1000,
      'tendered_amount': 1000,
      'change_amount': 0,
      'created_at': '2026-12-12T03:00:00Z',
    };

    test('reads the numbers the server dropped', () {
      final s = POSSale.fromJson({
        ...sale,
        'serial_warnings': [
          {
            'line_no': 2,
            'product_id': 'p1',
            'number': 'IMEI-2',
            'code': 'serial_not_available',
          },
        ],
      });

      expect(s.serialWarnings, hasLength(1));
      expect(s.serialWarnings!.single.lineNo, 2);
      expect(s.serialWarnings!.single.code, 'serial_not_available');
    });

    test('a sale without them reads null', () {
      expect(POSSale.fromJson(sale).serialWarnings, isNull);
    });
  });

  group('POSCheckoutDTO sales_id', () {
    POSCheckoutDTO checkout({String? salesId}) => POSCheckoutDTO(
      outletId: 'o1',
      transactionDate: '2026-09-20',
      items: const [
        POSCheckoutItemDTO(
          productId: 'p1',
          unitId: 'u1',
          quantity: 1,
          price: 1000,
        ),
      ],
      payments: const [POSTenderDTO(method: 'CASH', amount: 1000)],
      salesId: salesId,
    );

    test('null sales_id leaves the key off the wire', () {
      expect(checkout().toJson().containsKey('sales_id'), isFalse);
    });

    test('a set sales_id goes on the wire as sales_id', () {
      expect(checkout(salesId: 'sls_a').toJson()['sales_id'], 'sls_a');
    });

    test('an item without sales_id leaves the key off the wire', () {
      expect(checkout().items.single.toJson().containsKey('sales_id'), isFalse);
    });

    test('an item with sales_id goes on the wire as sales_id', () {
      const item = POSCheckoutItemDTO(
        productId: 'p1',
        unitId: 'u1',
        quantity: 1,
        price: 1000,
        salesId: 'sls_b',
      );
      expect(item.toJson()['sales_id'], 'sls_b');
    });

    test('reads sales_id back from JSON', () {
      const json =
          '{"outlet_id":"o1","transaction_date":"2026-09-20","sales_id":"sls_a",'
          '"items":[{"product_id":"p1","unit_id":"u1","quantity":1,"price":1000,"sales_id":"sls_b"}],'
          '"payments":[{"method":"CASH","amount":1000}]}';
      final dto = POSCheckoutDTO.fromJson(
        jsonDecode(json) as Map<String, dynamic>,
      );
      expect(dto.salesId, 'sls_a');
      expect(dto.items.single.salesId, 'sls_b');
    });
  });

  group('activity items', () {
    test('a row without a customer, salesperson or time still reads', () {
      final item = POSActivityItem.fromJson(
        jsonDecode(
              '{"id":"ai_1","type_name":"Home Visit","activity_date":"2026-12-21",'
              '"time":null,"status":"no_show","customer":null,"sales":null,'
              '"staff_name":"","sale_count":2}',
            )
            as Map<String, dynamic>,
      );
      expect(item.time, isNull);
      expect(item.customer, isNull);
      expect(item.sales, isNull);
      expect(item.status, POSActivityItemStatus.noShow);
      expect(item.saleCount, 2);
    });

    test('an older server says neither the bills nor whether it is paid', () {
      POSActivityItem read(String extra) => POSActivityItem.fromJson(
        jsonDecode(
              '{"id":"ai_1","type_name":"X","activity_date":"2026-12-21"$extra}',
            )
            as Map<String, dynamic>,
      );
      expect(read('').chargeCount, 0);
      expect(read('').isPaid, isFalse);
      expect(read(',"sale_count":1').isPaid, isTrue);
      // A second worker billed after the first sale: the server's answer wins over the count.
      final again = read(',"sale_count":1,"charge_count":2,"paid":false');
      expect(again.chargeCount, 2);
      expect(again.isPaid, isFalse);
      expect(read(',"sale_count":0,"paid":true').isPaid, isTrue);
    });

    test('an item says its outlet, absent or null for every outlet', () {
      POSActivityItem read(String extra) => POSActivityItem.fromJson(
        jsonDecode(
              '{"id":"ai_1","type_name":"X","activity_date":"2026-12-21"$extra}',
            )
            as Map<String, dynamic>,
      );
      final one = read(',"outlet_id":"o1","outlet_name":"Teuku Umar"');
      expect(one.outletId, 'o1');
      expect(one.outletName, 'Teuku Umar');
      for (final extra in ['', ',"outlet_id":null,"outlet_name":null']) {
        expect(read(extra).outletId, isNull);
        expect(read(extra).outletName, isNull);
      }
    });

    test('checkout writes the charge fields only when set', () {
      const line = POSCheckoutItemDTO(
        productId: 'p1',
        unitId: 'u1',
        quantity: 1,
        price: 1,
      );
      expect(line.toJson().containsKey('activity_charge_id'), isFalse);
      final billed = line.copyWith(activityChargeId: 'ch_1');
      expect(billed.toJson()['activity_charge_id'], 'ch_1');
      const dto = POSCheckoutDTO(
        outletId: 'o1',
        transactionDate: '2026-12-21',
        items: [],
        payments: [],
      );
      expect(dto.toJson().containsKey('removed_charge_ids'), isFalse);
      final removed = dto.copyWith(items: [billed], removedChargeIds: ['ch_2']);
      expect(removed.toJson()['removed_charge_ids'], ['ch_2']);
      expect(POSCheckoutDTO.fromJson(removed.toJson()), removed);
    });

    test('a status this build does not know reads as null', () {
      final item = POSActivityItem.fromJson(
        jsonDecode(
              '{"id":"ai_1","type_name":"X","activity_date":"2026-12-21",'
              '"status":"arrived"}',
            )
            as Map<String, dynamic>,
      );
      expect(item.status, isNull);
      expect(item.saleCount, 0);
    });

    test('a sale reads its item and the link warning, null when absent', () {
      const base =
          '"id":"x1","number":"P1","shift_id":"s1","outlet_id":"o1",'
          '"cashier_id":"u1","transaction_date":"2026-12-21","subtotal":1,'
          '"discount_amount":0,"tax_amount":0,"grand_total":1,'
          '"tendered_amount":1,"change_amount":0,"created_at":"x"';
      POSSale read(String extra) =>
          POSSale.fromJson(jsonDecode('{$base$extra}') as Map<String, dynamic>);

      final linked = read(
        ',"activity_item":{"id":"ai_1","type_name":"Janji Temu",'
        '"activity_date":"2026-12-21","time":"09:00","staff_name":"Dewi"}',
      );
      expect(linked.activityItem?.typeName, 'Janji Temu');
      expect(linked.activityItem?.time, '09:00');
      expect(linked.activityLinkWarning, isNull);

      expect(read(',"activity_item":null').activityItem, isNull);
      expect(read('').activityItem, isNull);
      expect(
        read(
          ',"activity_link_warning":"activity_item_closed"',
        ).activityLinkWarning,
        'activity_item_closed',
      );
    });

    test('checkout writes activity_item_id only when set', () {
      const dto = POSCheckoutDTO(
        outletId: 'o1',
        transactionDate: '2026-12-21',
        items: [],
        payments: [],
      );
      expect(dto.toJson().containsKey('activity_item_id'), isFalse);
      final linked = dto.copyWith(activityItemId: 'ai_1');
      expect(linked.toJson()['activity_item_id'], 'ai_1');
      expect(POSCheckoutDTO.fromJson(linked.toJson()), linked);
    });

    test('a customer sends its attributes only when there are any', () {
      expect(const POSQuickCustomerDTO(name: 'Sari').toJson(), {
        'name': 'Sari',
      });
      expect(
        const POSQuickCustomerDTO(
          name: 'Sari',
          attributes: {'blood': 'a'},
        ).toJson(),
        {
          'name': 'Sari',
          'attributes': {'blood': 'a'},
        },
      );
    });
  });
}
