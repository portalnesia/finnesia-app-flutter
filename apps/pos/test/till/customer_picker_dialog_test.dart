/*
 * Copyright (c) Portalnesia - All Rights Reserved
 * Unauthorized copying of this file, via any medium is strictly prohibited
 * Proprietary and confidential
 * Written by Putu Aditya <aditya@portalnesia.com>
 */

import 'dart:convert';

import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:pn_types/src/api/client.dart';
import 'package:pn_types/src/api/transport.dart';
import 'package:pn_types/src/api/transport_fake.dart';
import 'package:pos/l10n/app_localizations.dart';
import 'package:pos/screens/till/customer_picker_dialog.dart';
import 'package:pos/till/transaction_detail_controller.dart';

import '../support/app_harness.dart';

// The customer picker's own taps are covered with the transaction sheet
// (`screens/till/transaction_detail_sheet_test.dart`); this is the pricing a customer added from
// the till is put on the sale with. A customer made here is the one the cashier is serving, and
// the server's answer already carries their categories: the sale must price for them at once,
// offline included, not as Umum until the contact is read again.

const _json = {'content-type': 'application/json'};

TransportResponse _ok(Object? data) => TransportResponse(
  status: 200,
  headers: _json,
  body: jsonEncode({'data': data}),
);

/// Opens the picker and its new-customer form, over a list with nobody in it.
Future<FakeApiTransport> openNewCustomer(WidgetTester tester) async {
  tester.view.physicalSize = const Size(1280, 800);
  tester.view.devicePixelRatio = 1;
  addTearDown(tester.view.reset);

  final transport = FakeApiTransport()
    ..respond(
      TransportResponse(
        status: 200,
        headers: _json,
        body: jsonEncode({
          'data': <Object?>[],
          'meta': {'next_cursor': null},
        }),
      ),
    );
  final controller = TransactionDetailController(
    client: ApiClient(transport: transport, language: () => 'id'),
    outletId: 'out_1',
    debounce: Duration.zero,
  );
  addTearDown(controller.dispose);
  await controller.open();

  await tester.pumpWidget(
    harness(
      Scaffold(
        body: Builder(
          builder: (context) => TextButton(
            key: const Key('open-picker'),
            onPressed: () =>
                showCustomerPickerDialog(context, controller: controller),
            child: const Text('open'),
          ),
        ),
      ),
    ),
  );
  await tester.tap(find.byKey(const Key('open-picker')));
  await tester.pumpAndSettle();
  transport.respond(_ok(null));
  await tester.tap(find.byKey(const Key('add-customer')));
  await tester.pumpAndSettle();
  return transport;
}

Future<void> tapSave(WidgetTester tester) async {
  final save = find.byKey(const Key('save-customer'));
  await tester.ensureVisible(save);
  await tester.pumpAndSettle();
  await tester.tap(save);
  await tester.pumpAndSettle();
}

Iterable<TransportRequest> posts(FakeApiTransport t) =>
    t.requests.where((r) => r.method.wire == 'POST');

void main() {
  final l10n = lookupL10n(const Locale('id'));

  testWidgets('a search that failed can be retried from the button', (
    tester,
  ) async {
    Object contact(String id, String name) => {
      'id': id,
      'name': name,
      'type': 'CUSTOMER',
    };
    final transport = FakeApiTransport()
      ..respond(_ok([contact('c1', 'Budi')]))
      ..fail(TransportException('offline'))
      ..respond(_ok([contact('c2', 'Sari')]));
    final controller = TransactionDetailController(
      client: ApiClient(transport: transport, language: () => 'id'),
      outletId: 'out_1',
      debounce: Duration.zero,
    );
    addTearDown(controller.dispose);
    await controller.open();
    await tester.pumpWidget(
      harness(CustomerPickerDialog(controller: controller)),
    );

    await tester.enterText(find.byKey(const Key('customer-search')), 'sar');
    await tester.pumpAndSettle();
    await tester.tap(find.text(l10n.commonRetry));
    await tester.pumpAndSettle();

    expect(find.byKey(const ValueKey('customer-c2')), findsOneWidget);
  });

  group('the new-customer form', () {
    testWidgets('marks the name required', (tester) async {
      await openNewCustomer(tester);

      expect(find.text(l10n.quickCustomerNameRequired), findsOneWidget);
      expect(find.text(l10n.quickCustomerName), findsNothing);
    });

    testWidgets('saving with no name says so under the name, and sends '
        'nothing', (tester) async {
      final transport = await openNewCustomer(tester);

      await tapSave(tester);

      expect(
        find.descendant(
          of: find.byKey(const Key('new-customer-name')),
          matching: find.text(l10n.quickNameRequired),
        ),
        findsOneWidget,
      );
      expect(find.text(l10n.quickNameRequired), findsOneWidget);
      expect(posts(transport), isEmpty);

      await tester.enterText(
        find.byKey(const Key('new-customer-name')),
        'Sari',
      );
      await tester.pump();
      expect(find.text(l10n.quickNameRequired), findsNothing);
    });

    testWidgets('what the server says about a field shows under that field', (
      tester,
    ) async {
      final transport = await openNewCustomer(tester);
      await tester.enterText(
        find.byKey(const Key('new-customer-name')),
        'Sari',
      );
      transport.respond(
        TransportResponse(
          status: 422,
          headers: _json,
          body: jsonEncode({
            'error': {
              'message': 'Ditolak',
              'details': [
                {'field': 'name', 'message': 'Nama sudah dipakai'},
                {'field': 'phone', 'message': 'Telepon tidak valid'},
                {'field': 'email', 'message': 'Email tidak valid'},
              ],
            },
          }),
        ),
      );

      await tapSave(tester);

      for (final (key, message) in [
        ('new-customer-name', 'Nama sudah dipakai'),
        ('new-customer-phone', 'Telepon tidak valid'),
        ('new-customer-email', 'Email tidak valid'),
      ]) {
        expect(
          find.descendant(
            of: find.byKey(Key(key)),
            matching: find.text(message),
          ),
          findsOneWidget,
          reason: key,
        );
      }

      // Editing the field answers its message.
      await tester.enterText(
        find.byKey(const Key('new-customer-phone')),
        '0812',
      );
      await tester.pump();
      expect(find.text('Telepon tidak valid'), findsNothing);
      expect(find.text('Email tidak valid'), findsOneWidget);
    });

    testWidgets('a refusal with no field stays above the form', (tester) async {
      final transport = await openNewCustomer(tester);
      await tester.enterText(
        find.byKey(const Key('new-customer-name')),
        'Sari',
      );
      transport.respond(
        TransportResponse(
          status: 402,
          headers: _json,
          body: jsonEncode({
            'error': {'message': 'Kuota kontak habis'},
          }),
        ),
      );

      await tapSave(tester);

      expect(find.text('Kuota kontak habis'), findsOneWidget);
    });
  });

  testWidgets('a customer added from the till is put on the sale with their '
      'pricing', (tester) async {
    tester.view.physicalSize = const Size(1280, 800);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.reset);

    final transport = FakeApiTransport()
      ..respond(
        TransportResponse(
          status: 200,
          headers: _json,
          body: jsonEncode({
            'data': <Object?>[],
            'meta': {'next_cursor': null},
          }),
        ),
      );
    final controller = TransactionDetailController(
      client: ApiClient(transport: transport, language: () => 'id'),
      outletId: 'out_1',
      debounce: Duration.zero,
    );
    addTearDown(controller.dispose);
    await controller.open();

    await tester.pumpWidget(
      harness(
        Scaffold(
          body: Builder(
            builder: (context) => TextButton(
              key: const Key('open-picker'),
              onPressed: () =>
                  showCustomerPickerDialog(context, controller: controller),
              child: const Text('open'),
            ),
          ),
        ),
      ),
    );
    await tester.tap(find.byKey(const Key('open-picker')));
    await tester.pumpAndSettle();
    transport.respond(_ok(null));
    await tester.tap(find.byKey(const Key('add-customer')));
    await tester.pumpAndSettle();
    await tester.enterText(find.byKey(const Key('new-customer-name')), 'Sari');
    transport.respond(
      _ok({
        'id': 'c9',
        'name': 'Sari',
        'type': 'CUSTOMER',
        'price_category_id': 'grosir',
        'discount_category_id': 'member',
        'default_discount_formula': '5',
      }),
    );
    final save = find.byKey(const Key('save-customer'));
    await tester.ensureVisible(save);
    await tester.pumpAndSettle();
    await tester.tap(save);
    await tester.pumpAndSettle();

    expect(controller.detail.customerId, 'c9');
    expect(controller.detail.customerName, 'Sari');
    final pricing = controller.detail.pricingCustomer;
    expect(pricing.priceCategoryId, 'grosir');
    expect(pricing.discountCategoryId, 'member');
    expect(pricing.defaultDiscountFormula, '5');
  });
}
