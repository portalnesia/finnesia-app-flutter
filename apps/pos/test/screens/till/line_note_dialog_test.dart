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
import 'package:pn_types/src/native/analytics_fake.dart';
import 'package:pn_types/src/product.dart';
import 'package:pos/l10n/app_localizations.dart';
import 'package:pos/screens/till/cart_pane.dart';
import 'package:pos/till/cart_controller.dart';
import 'package:pos/till/sales_picker_controller.dart';
import 'package:pos/till/transaction_detail_controller.dart';

import '../../support/app_harness.dart';

// The line note, and with the add-on on the line's salesperson (§D.3): off, the dialog is
// exactly what it was; on, it also names the salesperson the line follows, and the note
// and any sales change are saved together. Opened here through the cart pane's note
// button, which is the dialog's one caller; the button's own label and dot are covered
// by `cart_pane_test.dart`.

const _json = {'content-type': 'application/json'};

TransportResponse ok(Object? data) => TransportResponse(
  status: 200,
  headers: _json,
  body: jsonEncode({'data': data}),
);

Map<String, Object?> person(String id, String name) => {
  'id': id,
  'name': name,
  'type': 'SALES',
};

Product prod(String id) =>
    Product(id: id, name: 'Produk $id', unitId: 'unit_1', sellPrice: 10000);

SalesPickerController pickerFor(FakeApiTransport transport) {
  final picker = SalesPickerController(
    client: ApiClient(transport: transport, language: () => 'id'),
    debounce: Duration.zero,
  );
  addTearDown(picker.dispose);
  return picker;
}

typedef PaneRig = ({
  CartController cart,
  TransactionDetailController detail,
  ValueNotifier<bool> on,
});

PaneRig rigPane({bool salesOn = true}) {
  final cart = CartController(analytics: FakeAnalytics());
  final detail = TransactionDetailController(
    client: ApiClient(transport: FakeApiTransport(), language: () => 'id'),
    outletId: 'out_1',
  );
  final on = ValueNotifier<bool>(salesOn);
  addTearDown(() {
    cart.dispose();
    detail.dispose();
    on.dispose();
  });
  return (cart: cart, detail: detail, on: on);
}

Future<void> pumpPane(
  WidgetTester tester,
  PaneRig r, {
  SalesPickerController? picker,
}) async {
  await tester.useSize(const Size(1000, 1400));
  await tester.pumpWidget(
    harness(
      Scaffold(
        body: CartPane(
          cart: r.cart,
          detail: r.detail,
          onPay: () {},
          salesOn: r.on,
          salesPicker: picker,
        ),
      ),
    ),
  );
  await tester.pumpAndSettle();
}

Finder noteButtonOf(CartController cart) =>
    find.byKey(Key('line-note-${cart.lines.first.id}'));

Future<void> openNote(WidgetTester tester, CartController cart) async {
  await tester.tap(noteButtonOf(cart));
  await tester.pumpAndSettle();
}

Future<void> saveNote(WidgetTester tester) async {
  await tester.tap(find.byKey(const Key('line-note-save')));
  await tester.pumpAndSettle();
}

void main() {
  testWidgets('off: no sales field, and the note is saved as before', (
    tester,
  ) async {
    final r = rigPane(salesOn: false);
    r.cart.add(prod('a'));
    await pumpPane(tester, r);

    await openNote(tester, r.cart);

    expect(find.byKey(const Key('line-sales-field')), findsNothing);
    expect(find.byKey(const Key('line-note-field')), findsOneWidget);

    await tester.enterText(find.byKey(const Key('line-note-field')), 'baru');
    await saveNote(tester);

    expect(r.cart.lines.single.note, 'baru');
    expect(r.cart.lines.single.salesId, isNull);
  });

  testWidgets('the title says what the dialog holds', (tester) async {
    final l10n = lookupL10n(const Locale('id'));
    Finder titled(String text) => find.descendant(
      of: find.byType(AlertDialog),
      matching: find.text(text),
    );
    final r = rigPane();
    r.cart.add(prod('a'));
    await pumpPane(tester, r);

    await openNote(tester, r.cart);
    expect(titled(l10n.lineNoteAndSales), findsOneWidget);
    // The field says what it is, not only whom it follows.
    expect(titled(l10n.salesPerson), findsOneWidget);
    await tester.tap(find.text(l10n.commonCancel));
    await tester.pumpAndSettle();

    r.on.value = false;
    await tester.pumpAndSettle();
    await openNote(tester, r.cart);
    expect(titled(l10n.tillLineNote), findsOneWidget);
    expect(titled(l10n.lineNoteAndSales), findsNothing);
  });

  // On a line, naming nobody does not mean nobody: the line goes back to the bill's.
  testWidgets(
    'the picker offers to follow the bill, and ticks the line\'s own',
    (tester) async {
      final transport = FakeApiTransport()
        ..respond(ok([person('s_2', 'Tono')]));
      final r = rigPane();
      r.cart.add(prod('a'));
      r.cart.setLineSales(r.cart.lines.single.id, id: 's_2', name: 'Tono');
      r.detail.setSales('s_1', 'Sari');
      await pumpPane(tester, r, picker: pickerFor(transport));

      await openNote(tester, r.cart);
      await tester.tap(find.byKey(const Key('line-sales-field')));
      await tester.pumpAndSettle();

      expect(find.text('Tanpa Sales'), findsNothing);
      expect(find.text('Ikut sales nota (Sari)'), findsOneWidget);
      Finder tick(Key key) => find.descendant(
        of: find.byKey(key),
        matching: find.byIcon(Icons.check),
      );
      expect(tick(const ValueKey('sales-s_2')), findsOneWidget);
      expect(tick(const Key('sales-none')), findsNothing);
    },
  );

  testWidgets('on, the line follows the bill: the field names the bill sales', (
    tester,
  ) async {
    final r = rigPane();
    r.cart.add(prod('a'));
    r.detail.setSales('s_1', 'Sari');
    await pumpPane(tester, r);

    await openNote(tester, r.cart);

    expect(find.byKey(const Key('line-sales-field')), findsOneWidget);
    expect(find.textContaining('Ikut sales nota (Sari)'), findsOneWidget);
  });

  testWidgets('on, neither has one: the field says it follows the empty bill', (
    tester,
  ) async {
    final r = rigPane();
    r.cart.add(prod('a'));
    await pumpPane(tester, r);

    await openNote(tester, r.cart);

    expect(find.textContaining('Ikut sales nota (kosong)'), findsOneWidget);
  });

  testWidgets('on, a line with its own salesperson names it in the field', (
    tester,
  ) async {
    final r = rigPane();
    r.cart.add(prod('a'));
    r.cart.setLineSales(r.cart.lines.single.id, id: 's_2', name: 'Tono');
    r.detail.setSales('s_1', 'Sari');
    await pumpPane(tester, r);

    await openNote(tester, r.cart);

    // The pane behind the dialog also names Tono (the line's own row).
    expect(find.text('Tono'), findsOneWidget);
    expect(find.textContaining('Ikut sales nota'), findsNothing);
  });

  testWidgets('on, saving the note alone leaves the line sales unchanged', (
    tester,
  ) async {
    final r = rigPane();
    r.cart.add(prod('a'));
    r.cart.setLineSales(r.cart.lines.single.id, id: 's_2', name: 'Tono');
    await pumpPane(tester, r);

    await openNote(tester, r.cart);
    await tester.enterText(find.byKey(const Key('line-note-field')), 'baru');
    await saveNote(tester);

    expect(r.cart.lines.single.note, 'baru');
    expect(r.cart.lines.single.salesId, 's_2');
    expect(r.cart.lines.single.salesName, 'Tono');
  });

  testWidgets('on, picking in the dialog sets the line sales on save', (
    tester,
  ) async {
    final transport = FakeApiTransport()..respond(ok([person('s_2', 'Tono')]));
    final picker = pickerFor(transport);
    final r = rigPane();
    r.cart.add(prod('a'));
    r.detail.setSales('s_1', 'Sari');
    await pumpPane(tester, r, picker: picker);

    await openNote(tester, r.cart);
    await tester.tap(find.byKey(const Key('line-sales-field')));
    await tester.pumpAndSettle();
    expect(find.byKey(const Key('sales-search')), findsOneWidget);
    await tester.tap(find.byKey(const ValueKey('sales-s_2')));
    await tester.pumpAndSettle();

    // Back in the note dialog, now naming the pick; saving applies note and pick together.
    expect(find.textContaining('Tono'), findsOneWidget);
    await tester.enterText(
      find.byKey(const Key('line-note-field')),
      'tanpa es',
    );
    await saveNote(tester);

    expect(r.cart.lines.single.note, 'tanpa es');
    expect(r.cart.lines.single.salesId, 's_2');
    expect(r.cart.lines.single.salesName, 'Tono');
  });

  testWidgets('on, choosing Tanpa Sales in the picker clears on save', (
    tester,
  ) async {
    final transport = FakeApiTransport()..respond(ok([person('s_2', 'Tono')]));
    final picker = pickerFor(transport);
    final r = rigPane();
    r.cart.add(prod('a'));
    r.cart.setLineSales(r.cart.lines.single.id, id: 's_2', name: 'Tono');
    await pumpPane(tester, r, picker: picker);

    await openNote(tester, r.cart);
    await tester.tap(find.byKey(const Key('line-sales-field')));
    await tester.pumpAndSettle();
    await tester.tap(find.byKey(const Key('sales-none')));
    await tester.pumpAndSettle();

    expect(find.textContaining('Ikut sales nota (kosong)'), findsOneWidget);
    await saveNote(tester);

    expect(r.cart.lines.single.salesId, isNull);
    expect(r.cart.lines.single.salesName, isNull);
  });

  testWidgets('on, cancelling after a pick leaves the line as it was', (
    tester,
  ) async {
    final transport = FakeApiTransport()..respond(ok([person('s_2', 'Tono')]));
    final picker = pickerFor(transport);
    final r = rigPane();
    r.cart.add(prod('a'));
    await pumpPane(tester, r, picker: picker);

    await openNote(tester, r.cart);
    await tester.tap(find.byKey(const Key('line-sales-field')));
    await tester.pumpAndSettle();
    await tester.tap(find.byKey(const ValueKey('sales-s_2')));
    await tester.pumpAndSettle();
    await tester.enterText(find.byKey(const Key('line-note-field')), 'baru');
    await tester.tap(find.text('Batal'));
    await tester.pumpAndSettle();

    expect(r.cart.lines.single.note, isNull);
    expect(r.cart.lines.single.salesId, isNull);
  });
}
