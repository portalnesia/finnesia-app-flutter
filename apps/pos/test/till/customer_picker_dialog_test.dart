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

void main() {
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
