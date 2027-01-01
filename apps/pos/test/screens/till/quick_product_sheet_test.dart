/*
 * Copyright (c) Portalnesia - All Rights Reserved
 * Unauthorized copying of this file, via any medium is strictly prohibited
 * Proprietary and confidential
 * Written by Putu Aditya <aditya@portalnesia.com>
 */

import 'dart:convert';

import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:pn_pos/src/pos_quick_create.dart';
import 'package:pn_types/src/api/transport.dart';
import 'package:pn_types/src/session.dart';
import 'package:pos/app/pos_app.dart';
import 'package:pos/l10n/app_localizations.dart';
import 'package:pos/screens/common/amount_entry.dart';
import 'package:pos/screens/till/quick_product_sheet.dart';

import '../../support/boot_rig.dart';
import '../../support/routed_http.dart';

// The form pattern on the sheet that adds a product from the till: the name marked required, what
// is missing said under the field, and what the server says about a field put on that field. How
// the till opens it and what it does with the product are `till_screen_test.dart`'s; the rules are
// `quick_product_controller_test.dart`'s.
//
// Words come from the generated `L10n`, not from literals.

final l10n = lookupL10n(const Locale('id'));

const unitsPath = '/api/v1/master/units';
const productPath = '/api/v1/pos/products';

final signedIn = paired.copyWith(
  user: const SessionUser(id: 'user_1', name: 'Budi'),
);

void units(RoutedHttp http) => http
  ..respond(unitsPath, ok(<Object>[]))
  ..respond(unitsPath, ok(<Object>[]));

/// A 422 whose details name the fields they are about, as the server's validator sends it.
TransportResponse refusedOn(List<Map<String, Object?>> details) =>
    TransportResponse(
      status: 422,
      headers: const {'content-type': 'application/json'},
      body: jsonEncode({
        'error': {
          'message': 'Ditolak',
          'description': 'Ditolak',
          'details': details,
        },
      }),
    );

class _Host extends StatelessWidget {
  const _Host({required this.initialName, required this.barcode});

  final String initialName;
  final String barcode;

  @override
  Widget build(BuildContext context) => Scaffold(
    body: Center(
      child: FilledButton(
        onPressed: () => showQuickProductSheet(
          context,
          initialName: initialName,
          initialBarcode: barcode,
        ),
        child: const Text('open sheet'),
      ),
    ),
  );
}

Future<void> openSheet(
  WidgetTester tester,
  RoutedHttp http, {
  String initialName = '',
  String barcode = '',
}) async {
  tester.view.physicalSize = const Size(1280, 1000);
  tester.view.devicePixelRatio = 1;
  addTearDown(tester.view.reset);
  final rig = Rig(storedSession(signedIn));
  await tester.pumpWidget(
    PosApp(
      boot: () => rig.bootWith(http: http),
      language: rig.language,
      theme: rig.theme,
      screens: (
        pairing: (_) => const Text('pairing'),
        login: (_) => const Text('login'),
        till: (_) => _Host(initialName: initialName, barcode: barcode),
      ),
    ),
  );
  await tester.pumpAndSettle();
  await tester.tap(find.text('open sheet'));
  await tester.pumpAndSettle();
}

Finder get nameField => find.byKey(const Key('quick-product-name'));
Finder get saveButton => find.byKey(const Key('quick-product-save'));

void main() {
  testWidgets('marks the name required', (tester) async {
    final http = RoutedHttp();
    units(http);
    await openSheet(tester, http);

    expect(find.text(l10n.quickProductNameRequired), findsOneWidget);
    expect(find.text(l10n.quickProductName), findsNothing);
  });

  testWidgets('saving with no name says so under the name, and sends '
      'nothing', (tester) async {
    final http = RoutedHttp();
    units(http);
    await openSheet(tester, http);

    await tester.tap(saveButton);
    await tester.pumpAndSettle();

    expect(
      find.descendant(
        of: nameField,
        matching: find.text(l10n.quickNameRequired),
      ),
      findsOneWidget,
    );
    expect(find.text(l10n.quickNameRequired), findsOneWidget);
    expect(http.count(productPath), 0);

    await tester.enterText(nameField, 'Es Teh');
    await tester.pump();
    expect(find.text(l10n.quickNameRequired), findsNothing);
  });

  testWidgets('what the server says about the name and the price shows '
      'under each, and not again above the form', (tester) async {
    final http = RoutedHttp();
    units(http);
    http.respond(
      productPath,
      refusedOn([
        {'field': 'name', 'message': 'Nama sudah dipakai'},
        {'field': 'sell_price', 'message': 'Harga tidak valid'},
        {'field': 'unit_id', 'message': 'Satuan tidak ditemukan'},
      ]),
    );
    await openSheet(tester, http, initialName: 'Es Teh');

    await tester.tap(saveButton);
    await tester.pumpAndSettle();

    expect(
      find.descendant(of: nameField, matching: find.text('Nama sudah dipakai')),
      findsOneWidget,
    );
    expect(
      find.descendant(
        of: find.byType(AmountEntry),
        matching: find.text('Harga tidak valid'),
      ),
      findsOneWidget,
    );
    expect(
      find.descendant(
        of: find.byType(DropdownButtonFormField<QuickUnitChoice>),
        matching: find.text('Satuan tidak ditemukan'),
      ),
      findsOneWidget,
    );
    expect(find.text('Ditolak'), findsNothing);
  });

  testWidgets('shows the scanned barcode, and what the server says about it '
      'under it', (tester) async {
    final http = RoutedHttp();
    units(http);
    http.respond(
      productPath,
      refusedOn([
        {'field': 'barcode', 'message': 'Barcode ini milik Kopi'},
      ]),
    );
    await openSheet(tester, http, initialName: 'Es Teh', barcode: '8991');
    final field = find.byKey(const Key('quick-product-barcode'));
    expect(
      find.descendant(of: field, matching: find.text('8991')),
      findsOneWidget,
    );

    await tester.tap(saveButton);
    await tester.pumpAndSettle();

    expect(
      find.descendant(of: field, matching: find.text('Barcode ini milik Kopi')),
      findsOneWidget,
    );
    expect(find.text('Ditolak'), findsNothing);

    await tester.enterText(field, '9' * 101);
    await tester.pump();
    expect(find.text(l10n.scanBarcodeTooLong), findsOneWidget);
    await tester.tap(saveButton);
    await tester.pumpAndSettle();
    expect(http.count(productPath), 1);
  });

  testWidgets('a refusal with no field stays above the form', (tester) async {
    final http = RoutedHttp();
    units(http);
    http.respond(productPath, refused(402, 'Kuota produk habis'));
    await openSheet(tester, http, initialName: 'Es Teh');

    await tester.tap(saveButton);
    await tester.pumpAndSettle();

    expect(find.text('Kuota produk habis'), findsOneWidget);
    expect(find.byType(QuickProductSheet), findsOneWidget);
  });

  testWidgets('no answer says the server could not be reached', (tester) async {
    final http = RoutedHttp();
    units(http);
    http.fail(productPath);
    await openSheet(tester, http, initialName: 'Es Teh');

    await tester.tap(saveButton);
    await tester.pumpAndSettle();

    expect(find.text(l10n.tillDetailCreateNoAnswer), findsOneWidget);
  });
}
