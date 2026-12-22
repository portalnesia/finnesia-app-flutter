/*
 * Copyright (c) Portalnesia - All Rights Reserved
 * Unauthorized copying of this file, via any medium is strictly prohibited
 * Proprietary and confidential
 * Written by Putu Aditya <aditya@portalnesia.com>
 */

import 'dart:convert';

import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:flutter/rendering.dart';
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:pn_pos/src/pos_pricing_cache.dart';
import 'package:pn_pos/src/pos_transaction_detail.dart';
import 'package:pn_types/src/api/client.dart';
import 'package:pn_types/src/api/endpoints/features.dart';
import 'package:pn_types/src/api/transport.dart';
import 'package:pn_types/src/api/transport_fake.dart';
import 'package:pn_types/src/native/analytics_fake.dart';
import 'package:pn_types/src/pos_promotion.dart';
import 'package:pos/l10n/app_localizations.dart';
import 'package:pos/screens/till/promotion_permissions.dart';
import 'package:pos/screens/till/transaction_detail_sheet.dart';
import 'package:pos/till/activity_items_controller.dart';
import 'package:pos/till/cart_controller.dart';
import 'package:pos/till/sales_picker_controller.dart';
import 'package:pos/till/transaction_detail_controller.dart';

import '../../support/app_harness.dart';

// S8. Behaviour from `transaction-detail-dialog.tsx` and `quick-add-contact-dialog.tsx`; the
// shape is this app's own (a bottom sheet, not a centred dialog, so the basket stays readable
// while the detail is filled in).
//
// The controller's own rules are covered by `transaction_detail_controller_test.dart`; this is
// what the cashier sees and taps.

const _json = {'content-type': 'application/json'};

final l10n = lookupL10n(const Locale('id'));

TransportResponse ok(Object? data) => TransportResponse(
  status: 200,
  headers: _json,
  body: jsonEncode({'data': data}),
);

TransportResponse page(List<Map<String, Object?>> items) => TransportResponse(
  status: 200,
  headers: _json,
  body: jsonEncode({
    'data': items,
    'meta': {'next_cursor': null},
  }),
);

Map<String, Object?> contactJson(String id, String name) => {
  'id': id,
  'name': name,
  'type': 'CUSTOMER',
};

/// The customers the picker reads when the sheet opens.
void opening(
  FakeApiTransport transport, {
  List<Map<String, Object?>>? customers,
}) => transport.respond(page(customers ?? [contactJson('c1', 'Budi')]));

({TransactionDetailController controller, FakeApiTransport transport}) rig({
  bool showTableNumber = false,
  bool showQueueNumber = false,
  bool canCreateContact = true,
  String? defaultCustomerId,
}) {
  final transport = FakeApiTransport();
  final controller = TransactionDetailController(
    client: ApiClient(transport: transport, language: () => 'id'),
    outletId: 'out_1',
    showTableNumber: showTableNumber,
    showQueueNumber: showQueueNumber,
    canCreateContact: canCreateContact,
    defaultCustomerId: defaultCustomerId,
    debounce: Duration.zero,
  );
  addTearDown(controller.dispose);
  return (controller: controller, transport: transport);
}

/// A cart for the sheet's channel picker, disposed with the test.
CartController cartFor() {
  final cart = CartController(analytics: FakeAnalytics());
  addTearDown(cart.dispose);
  return cart;
}

const langsung = POSSalesChannelItem(
  id: 'ch_direct',
  name: 'Langsung',
  isSystem: true,
);
const goFood = POSSalesChannelItem(id: 'ch_gofood', name: 'GoFood Kuta Utara');

/// Customer pricing on, with [channels] synced and Langsung the outlet's default.
PricingSnapshot channelPricing({
  List<POSSalesChannelItem> channels = const [langsung, goFood],
}) => PricingSnapshot(
  priceAdjustments: POSPriceAdjustmentSyncResponse(
    enabled: true,
    generalCategoryId: 'umum',
    salesChannels: channels,
    defaultSalesChannelId: 'ch_direct',
  ),
);

/// The till's summary row, rebuilt from the controller the way the cart pane does it, and the
/// till's own wiring from the detail to the cart (`till_screen._applyDetail`).
Widget rowOn(
  TransactionDetailController controller, {
  CartController? cart,
  PromotionPermissions permissions = PromotionPermissions.none,
  double? width,
  double textScale = 1,
  ValueListenable<bool>? salesOn,
  SalesPickerController? salesPicker,
  ActivityItemsController? visits,
}) {
  final till = cart ?? cartFor();
  controller.addListener(
    () => till.setSalesChannel(controller.detail.salesChannelId),
  );
  final row = ListenableBuilder(
    listenable: controller,
    builder: (context, _) => TransactionDetailRow(
      detail: controller.detail,
      isDefaultCustomer:
          controller.defaultCustomerId != null &&
          controller.detail.customerId == controller.defaultCustomerId,
      showTableNumber: controller.showTableNumber,
      showQueueNumber: controller.showQueueNumber,
      salesOn: salesOn,
      onOpen: () => showTransactionDetailSheet(
        context,
        controller: controller,
        cart: till,
        permissions: permissions,
        salesOn: salesOn,
        salesPicker: salesPicker,
        visits: visits,
      ),
    ),
  );
  return harness(
    Scaffold(
      body: width == null
          ? row
          : Align(
              alignment: Alignment.topLeft,
              child: SizedBox(width: width, child: row),
            ),
    ),
    textScale: textScale,
  );
}

Future<void> openSheet(
  WidgetTester tester,
  TransactionDetailController c, {
  CartController? cart,
  PromotionPermissions permissions = PromotionPermissions.none,
  ValueListenable<bool>? salesOn,
  SalesPickerController? salesPicker,
  ActivityItemsController? visits,
}) async {
  await tester.pumpWidget(
    rowOn(
      c,
      cart: cart,
      permissions: permissions,
      salesOn: salesOn,
      salesPicker: salesPicker,
      visits: visits,
    ),
  );
  await tester.tap(find.byKey(const Key('transaction-detail-row')));
  await tester.pumpAndSettle();
}

/// Opens the customer picker from the field in the sheet.
///
/// The picker is a dialog of its own, not a list drawn in the sheet, so that a long list cannot
/// push the fields below it off the screen.
Future<void> openPicker(WidgetTester tester) async {
  await tester.tap(find.byKey(const Key('customer-field')));
  await tester.pumpAndSettle();
}

/// Taps [finder] after scrolling it into view.
///
/// The new-customer form is taller than the sheet, so its Save button sits below the fold. A
/// plain `tap` on an off-screen widget warns and does nothing, which would make a test pass by
/// never pressing anything.
Future<void> tapVisible(WidgetTester tester, Finder finder) async {
  await tester.ensureVisible(finder);
  await tester.pumpAndSettle();
  await tester.tap(finder);
  await tester.pumpAndSettle();
}

/// A tablet, so the new-customer form fits without scrolling.
///
/// The default test viewport is 800x600, which is smaller than any tablet this app targets and
/// short enough that the form's buttons fall outside the sheet. A tap on an off-screen widget
/// warns and does nothing, so a test written at that size would pass by pressing nothing.
void useTablet(WidgetTester tester) {
  tester.view.physicalSize = const Size(1280, 800);
  tester.view.devicePixelRatio = 1;
  addTearDown(tester.view.reset);
}

void main() {
  group('the summary row', () {
    testWidgets('invites the cashier to add a detail when there is none', (
      tester,
    ) async {
      final (:controller, :transport) = rig();

      await tester.pumpWidget(rowOn(controller));
      await tester.pumpAndSettle();

      expect(find.text('Tambah detail transaksi'), findsOneWidget);
    });

    testWidgets('names the customer once one is picked', (tester) async {
      final (:controller, :transport) = rig();
      controller.pickCustomer(
        const TransactionDetail(customerId: 'c1', customerName: 'Budi'),
      );

      await tester.pumpWidget(rowOn(controller));
      await tester.pumpAndSettle();

      expect(find.textContaining('Pelanggan: Budi'), findsOneWidget);
    });

    testWidgets('puts the note in the customer parentheses for the default', (
      tester,
    ) async {
      // The owner's rule (2026-09-21): the note is folded for the company's nominated walk-in,
      // and stands on its own for anyone else.
      final (:controller, :transport) = rig(defaultCustomerId: 'c1');
      controller.pickCustomer(
        const TransactionDetail(customerId: 'c1', customerName: 'UMUM'),
      );
      controller.setMemo('meja 4');

      await tester.pumpWidget(rowOn(controller));
      await tester.pumpAndSettle();

      expect(find.textContaining('Pelanggan: UMUM (meja 4)'), findsOneWidget);
      // Not twice: the note has its own row only for a picked customer.
      expect(find.textContaining('Catatan:'), findsNothing);
    });

    testWidgets('keeps the note on its own row for a picked customer', (
      tester,
    ) async {
      final (:controller, :transport) = rig(defaultCustomerId: 'c1');
      controller.pickCustomer(
        const TransactionDetail(customerId: 'c2', customerName: 'Siti'),
      );
      controller.setMemo('meja 4');

      await tester.pumpWidget(rowOn(controller));
      await tester.pumpAndSettle();

      expect(find.textContaining('Pelanggan: Siti'), findsOneWidget);
      expect(find.textContaining('Catatan: meja 4'), findsOneWidget);
    });

    testWidgets('shows a table that was filled in even when unasked', (
      tester,
    ) async {
      // The preference decides what the **sheet** offers, not what the row reports: a table
      // number that is on the sale is a fact about the sale, and the source's `DetailRow` prints
      // every field it has (`cart-panel.tsx:288-304`).
      final (:controller, :transport) = rig();
      controller.setTableNumber('12');

      await tester.pumpWidget(rowOn(controller));
      await tester.pumpAndSettle();

      expect(find.textContaining('Meja: 12'), findsOneWidget);
    });

    testWidgets('shows the table and the queue when the outlet asks', (
      tester,
    ) async {
      final (:controller, :transport) = rig(
        showTableNumber: true,
        showQueueNumber: true,
      );
      controller.setTableNumber('12');
      controller.setQueueNumber('45');

      await tester.pumpWidget(rowOn(controller));
      await tester.pumpAndSettle();

      expect(find.textContaining('Meja: 12'), findsOneWidget);
      expect(find.textContaining('Antrian: 45'), findsOneWidget);
    });

    testWidgets('shows an empty slot for a table the outlet asks for', (
      tester,
    ) async {
      // The row used to print only what was filled in, so a cashier at a dine-in outlet saw
      // "Pelanggan: UMUM" and had no hint that a table number belonged anywhere.
      final (:controller, :transport) = rig(
        showTableNumber: true,
        showQueueNumber: true,
        defaultCustomerId: 'c1',
      );
      controller.pickCustomer(
        const TransactionDetail(customerId: 'c1', customerName: 'UMUM'),
      );

      await tester.pumpWidget(rowOn(controller));
      await tester.pumpAndSettle();

      expect(find.textContaining('Pelanggan: UMUM'), findsOneWidget);
      expect(find.textContaining('Meja: -'), findsOneWidget);
      expect(find.textContaining('Antrian: -'), findsOneWidget);
    });

    testWidgets('has no empty slot once the table is filled in', (
      tester,
    ) async {
      final (:controller, :transport) = rig(showTableNumber: true);
      controller.setTableNumber('12');

      await tester.pumpWidget(rowOn(controller));
      await tester.pumpAndSettle();

      expect(find.textContaining('Meja: 12'), findsOneWidget);
      expect(find.textContaining('Meja: -'), findsNothing);
    });

    testWidgets('has no empty slot for a field the outlet does not ask for', (
      tester,
    ) async {
      final (:controller, :transport) = rig();

      await tester.pumpWidget(rowOn(controller));
      await tester.pumpAndSettle();

      expect(find.textContaining('Meja: -'), findsNothing);
      expect(find.textContaining('Antrian: -'), findsNothing);
      expect(find.text('Tambah detail transaksi'), findsOneWidget);
    });
  });

  group('the sheet', () {
    testWidgets('opens from the row and closes with Done', (tester) async {
      final (:controller, :transport) = rig();
      opening(transport);

      await openSheet(tester, controller);

      expect(find.text('Detail Transaksi'), findsOneWidget);

      await tester.tap(find.byKey(const Key('detail-done')));
      await tester.pumpAndSettle();

      expect(find.text('Detail Transaksi'), findsNothing);
    });

    testWidgets('keeps Done clear of the system navigation bar', (
      tester,
    ) async {
      // `useSafeArea` on a modal sheet guards the top and the sides, not the bottom. On a tablet
      // with three-button navigation the bar covered the Done button.
      const bar = 48.0;
      tester.view.physicalSize = const Size(1280, 800);
      tester.view.devicePixelRatio = 1;
      tester.view.padding = const FakeViewPadding(bottom: bar);
      tester.view.viewPadding = const FakeViewPadding(bottom: bar);
      addTearDown(tester.view.reset);
      final (:controller, :transport) = rig();
      opening(transport);

      await openSheet(tester, controller);

      expect(
        tester.getBottomLeft(find.byKey(const Key('detail-done'))).dy,
        lessThanOrEqualTo(800 - bar),
      );
    });

    testWidgets('closes on Escape', (tester) async {
      // A sheet the keyboard cannot dismiss is a sheet a keyboard user is stuck behind (R-32).
      final (:controller, :transport) = rig();
      opening(transport);
      await openSheet(tester, controller);

      await tester.sendKeyEvent(LogicalKeyboardKey.escape);
      await tester.pumpAndSettle();

      expect(find.text('Detail Transaksi'), findsNothing);
    });

    testWidgets('shows only the fields the outlet asked for', (tester) async {
      final (:controller, :transport) = rig();
      opening(transport);

      await openSheet(tester, controller);

      expect(find.text('Pelanggan'), findsWidgets);
      expect(find.text('Catatan Pelanggan'), findsOneWidget);
      expect(find.text('No. Meja'), findsNothing);
      expect(find.text('No. Antrian'), findsNothing);
    });

    testWidgets('shows the table and queue fields when the outlet asks', (
      tester,
    ) async {
      final (:controller, :transport) = rig(
        showTableNumber: true,
        showQueueNumber: true,
      );
      opening(transport);

      await openSheet(tester, controller);

      expect(find.text('No. Meja'), findsOneWidget);
      expect(find.text('No. Antrian'), findsOneWidget);
    });

    testWidgets('the customer is one row until it is tapped', (tester) async {
      final (:controller, :transport) = rig();
      opening(transport);

      await openSheet(tester, controller);

      expect(find.byKey(const Key('customer-field')), findsOneWidget);
      expect(find.text('Pilih pelanggan'), findsOneWidget);
      expect(find.byKey(const Key('customer-search')), findsNothing);
    });

    testWidgets('picks the customer tapped, and closes the picker', (
      tester,
    ) async {
      final (:controller, :transport) = rig();
      opening(
        transport,
        customers: [contactJson('c1', 'Budi'), contactJson('c2', 'Siti')],
      );

      await openSheet(tester, controller);
      await openPicker(tester);
      await tester.tap(find.byKey(const ValueKey('customer-c2')));
      await tester.pumpAndSettle();

      expect(controller.detail.customerId, 'c2');
      expect(controller.detail.customerName, 'Siti');
      expect(find.byKey(const Key('customer-search')), findsNothing);
      expect(
        find.descendant(
          of: find.byKey(const Key('customer-field')),
          matching: find.text('Siti'),
        ),
        findsOneWidget,
      );
    });

    testWidgets('the fields below do not move when a customer is picked', (
      tester,
    ) async {
      // The picker used to be drawn in the sheet, above the fields, so every customer it listed
      // pushed them further down.
      final (:controller, :transport) = rig();
      opening(transport);
      await openSheet(tester, controller);
      final before = tester.getTopLeft(find.byType(TextField).last);

      await openPicker(tester);
      await tester.tap(find.byKey(const ValueKey('customer-c1')));
      await tester.pumpAndSettle();

      expect(tester.getTopLeft(find.byType(TextField).last), before);
    });

    testWidgets('builds only the rows in view, however many there are', (
      tester,
    ) async {
      final (:controller, :transport) = rig();
      opening(
        transport,
        customers: [
          for (var i = 0; i < 60; i++) contactJson('c$i', 'Pelanggan $i'),
        ],
      );
      await openSheet(tester, controller);
      await openPicker(tester);

      expect(find.byKey(const ValueKey('customer-c0')), findsOneWidget);
      expect(find.byKey(const ValueKey('customer-c59')), findsNothing);

      await tester.scrollUntilVisible(
        find.byKey(const ValueKey('customer-c59')),
        200,
        scrollable: find.descendant(
          of: find.byKey(const Key('customer-list')),
          matching: find.byType(Scrollable),
        ),
      );
      expect(find.byKey(const ValueKey('customer-c59')), findsOneWidget);
    });

    testWidgets('leaves the customer alone when it is closed without picking', (
      tester,
    ) async {
      final (:controller, :transport) = rig(defaultCustomerId: 'c1');
      opening(transport);
      await openSheet(tester, controller);
      await openPicker(tester);

      await tester.tap(find.byKey(const Key('customer-picker-close')));
      await tester.pumpAndSettle();

      expect(find.byKey(const Key('customer-picker')), findsNothing);
      expect(controller.detail.customerId, 'c1');
    });

    testWidgets('clears the customer from the field', (tester) async {
      final (:controller, :transport) = rig(defaultCustomerId: 'c1');
      opening(transport);
      await openSheet(tester, controller);

      await tester.tap(find.byKey(const Key('customer-clear')));
      await tester.pumpAndSettle();

      expect(controller.detail.customerId, isEmpty);
      expect(find.text('Pilih pelanggan'), findsOneWidget);
    });

    testWidgets('marks the customer that is on the sale in the list', (
      tester,
    ) async {
      final (:controller, :transport) = rig(defaultCustomerId: 'c1');
      opening(
        transport,
        customers: [contactJson('c1', 'Budi'), contactJson('c2', 'Siti')],
      );

      await openSheet(tester, controller);
      await openPicker(tester);

      Finder tick(String id) => find.descendant(
        of: find.byKey(ValueKey('customer-$id')),
        matching: find.byIcon(Icons.check),
      );
      expect(tick('c1'), findsOneWidget);
      expect(tick('c2'), findsNothing);
    });

    testWidgets('says so when the search found nobody', (tester) async {
      final (:controller, :transport) = rig();
      opening(transport, customers: []);

      await openSheet(tester, controller);
      await openPicker(tester);

      expect(find.text('Tidak ada pelanggan ditemukan.'), findsOneWidget);
    });

    testWidgets('a list that could not be read is not an empty list', (
      tester,
    ) async {
      // A shop with customers must never be shown "nobody found" because the request failed.
      final (:controller, :transport) = rig();
      transport.fail(TransportException('offline'));

      await openSheet(tester, controller);
      await openPicker(tester);

      expect(find.text('Tidak ada pelanggan ditemukan.'), findsNothing);
      expect(
        find.text(
          'Belum bisa membaca daftar pelanggan. Periksa koneksi lalu coba lagi.',
        ),
        findsOneWidget,
      );
    });

    testWidgets('the note typed into the sheet reaches the row', (
      tester,
    ) async {
      final (:controller, :transport) = rig();
      opening(transport);
      await openSheet(tester, controller);

      await tester.enterText(find.byType(TextField).last, 'tanpa gula');
      await tester.pump();

      expect(controller.detail.customerMemo, 'tanpa gula');
    });
  });

  group('adding a customer from the till', () {
    testWidgets('is not offered when the cashier may not create one', (
      tester,
    ) async {
      // `POST /pos/customers` needs `pos.quick_create` or `master.contact.manage`. A button the
      // server refuses is worse than no button (R-26).
      useTablet(tester);
      final (:controller, :transport) = rig(canCreateContact: false);
      opening(transport);

      await openSheet(tester, controller);
      await openPicker(tester);

      expect(find.byKey(const Key('add-customer')), findsNothing);
    });

    testWidgets('is offered, and posts what was typed', (tester) async {
      useTablet(tester);
      final (:controller, :transport) = rig();
      opening(transport);
      await openSheet(tester, controller);
      await openPicker(tester);

      transport.respond(ok(null));
      await tester.tap(find.byKey(const Key('add-customer')));
      await tester.pumpAndSettle();
      await tester.enterText(
        find.byKey(const Key('new-customer-name')),
        'Sari',
      );
      transport.respond(ok(contactJson('c9', 'Sari')));
      await tapVisible(tester, find.byKey(const Key('save-customer')));

      final posted = transport.requests.singleWhere(
        (r) => r.method.wire == 'POST',
      );
      expect(Uri.parse(posted.path).path, '/api/v1/pos/customers');
      expect(jsonDecode(posted.body!), {'name': 'Sari'});
      // Picked straight away: the cashier made this customer to use them.
      expect(controller.detail.customerId, 'c9');
      expect(controller.detail.customerName, 'Sari');
      // And the picker is done: nothing is left to choose.
      expect(find.byKey(const Key('customer-picker')), findsNothing);
    });

    testWidgets('appears once the permission arrives, with the picker open', (
      tester,
    ) async {
      // The till reads the cashier's permissions after the controller is built; a picker opened
      // before the answer must not stay without the button.
      useTablet(tester);
      final (:controller, :transport) = rig(canCreateContact: false);
      opening(transport);
      await openSheet(tester, controller);
      await openPicker(tester);
      expect(find.byKey(const Key('add-customer')), findsNothing);

      controller.canCreateContact = true;
      await tester.pump();

      expect(find.byKey(const Key('add-customer')), findsOneWidget);
    });

    testWidgets('carries what was searched into the button and the form', (
      tester,
    ) async {
      useTablet(tester);
      final (:controller, :transport) = rig();
      opening(transport);
      await openSheet(tester, controller);
      await openPicker(tester);

      // The search reads the server; nobody named Wati is there yet.
      transport.respond(page(const []));
      await tester.enterText(find.byKey(const Key('customer-search')), 'Wati');
      await tester.pumpAndSettle();

      expect(find.text('Tambah pelanggan "Wati"'), findsOneWidget);
      transport.respond(ok(null));
      await tester.tap(find.byKey(const Key('add-customer')));
      await tester.pumpAndSettle();
      expect(find.text('Wati'), findsOneWidget);
    });

    testWidgets('asks only for name, phone and email', (tester) async {
      // The three things a cashier can ask across the counter, and all the till's route takes.
      useTablet(tester);
      final (:controller, :transport) = rig();
      opening(transport);
      await openSheet(tester, controller);
      await openPicker(tester);

      transport.respond(ok(null));
      await tester.tap(find.byKey(const Key('add-customer')));
      await tester.pumpAndSettle();

      expect(find.text('Tambah Pelanggan'), findsOneWidget);
      // The required mark of the form pattern (SPEC §C, K9).
      expect(find.text('Nama pelanggan (wajib)'), findsOneWidget);
      expect(find.text('Telepon/HP'), findsOneWidget);
      expect(find.text('Email'), findsOneWidget);
      expect(find.text('Simpan & Pilih Pelanggan'), findsOneWidget);
      expect(
        find.descendant(
          of: find.byKey(const Key('customer-picker')),
          matching: find.byType(TextField),
        ),
        findsNWidgets(3),
      );
    });

    testWidgets('an empty name is refused without asking the server', (
      tester,
    ) async {
      useTablet(tester);
      final (:controller, :transport) = rig();
      opening(transport);
      await openSheet(tester, controller);
      await openPicker(tester);

      transport.respond(ok(null));
      await tester.tap(find.byKey(const Key('add-customer')));
      await tester.pumpAndSettle();
      await tester.enterText(find.byKey(const Key('new-customer-name')), '   ');
      await tapVisible(tester, find.byKey(const Key('save-customer')));

      expect(find.text('Nama wajib diisi'), findsOneWidget);
      expect(transport.requests.where((r) => r.method.wire == 'POST'), isEmpty);
    });

    testWidgets('a refusal from the server is shown in its own words', (
      tester,
    ) async {
      useTablet(tester);
      final (:controller, :transport) = rig();
      opening(transport);
      await openSheet(tester, controller);
      await openPicker(tester);

      transport.respond(ok(null));
      await tester.tap(find.byKey(const Key('add-customer')));
      await tester.pumpAndSettle();
      await tester.enterText(
        find.byKey(const Key('new-customer-name')),
        'Sari',
      );
      transport.respond(
        TransportResponse(
          status: 422,
          headers: _json,
          body: jsonEncode({
            'error': {'message': 'Nama sudah dipakai'},
          }),
        ),
      );
      await tapVisible(tester, find.byKey(const Key('save-customer')));

      expect(find.text('Nama sudah dipakai'), findsOneWidget);
    });
  });

  // SPEC §A.10: the channel is picked from the synced list, so it works offline; the cashier
  // needs `sales.sales_channel.override` to change it.
  group('the sales channel picker', () {
    final field = find.byKey(const Key('sales-channel-field'));

    DropdownButton<String> dropdownOf(WidgetTester tester) =>
        tester.widget<DropdownButton<String>>(
          find.descendant(
            of: field,
            matching: find.byType(DropdownButton<String>),
          ),
        );

    const mayChange = PromotionPermissions.fixed(canOverrideSalesChannel: true);

    testWidgets('is not drawn while customer pricing is off', (tester) async {
      final (:controller, :transport) = rig();
      opening(transport);

      await openSheet(tester, controller, permissions: mayChange);

      expect(field, findsNothing);
    });

    testWidgets('is not drawn for an outlet with one channel', (tester) async {
      final (:controller, :transport) = rig();
      opening(transport);
      final cart = cartFor()
        ..setPricing(channelPricing(channels: const [langsung]));

      await openSheet(tester, controller, cart: cart, permissions: mayChange);

      expect(field, findsNothing);
    });

    testWidgets('sits under the customer, on the outlet default', (
      tester,
    ) async {
      useTablet(tester);
      final (:controller, :transport) = rig();
      opening(transport);
      final cart = cartFor()..setPricing(channelPricing());

      await openSheet(tester, controller, cart: cart, permissions: mayChange);

      expect(field, findsOneWidget);
      expect(dropdownOf(tester).value, 'ch_direct');
      expect(
        tester.getTopLeft(field).dy,
        greaterThan(
          tester.getBottomLeft(find.byKey(const Key('customer-field'))).dy,
        ),
      );
      expect(find.text(l10n.tillDetailSalesChannel), findsOneWidget);
      expect(find.text(l10n.tillDetailSalesChannelLocked), findsNothing);
    });

    testWidgets('a channel picked reaches the detail and the cart', (
      tester,
    ) async {
      useTablet(tester);
      final (:controller, :transport) = rig();
      opening(transport);
      final cart = cartFor()..setPricing(channelPricing());
      await openSheet(tester, controller, cart: cart, permissions: mayChange);

      await tester.tap(field);
      await tester.pumpAndSettle();
      await tester.tap(find.text('GoFood Kuta Utara').last);
      await tester.pumpAndSettle();

      expect(controller.detail.salesChannelId, 'ch_gofood');
      expect(cart.salesChannelId, 'ch_gofood');
      expect(dropdownOf(tester).value, 'ch_gofood');
    });

    testWidgets('is locked without the permission, and says why', (
      tester,
    ) async {
      useTablet(tester);
      final (:controller, :transport) = rig();
      opening(transport);
      final cart = cartFor()..setPricing(channelPricing());

      await openSheet(tester, controller, cart: cart);

      expect(field, findsOneWidget);
      expect(dropdownOf(tester).onChanged, isNull);
      expect(find.text(l10n.tillDetailSalesChannelLocked), findsOneWidget);
    });

    testWidgets('a channel deleted since it was picked shows no value', (
      tester,
    ) async {
      // A held basket can come back on a channel the owner has since deleted. A value that is
      // not among the items trips the dropdown's assert; the field shows nothing instead.
      useTablet(tester);
      final (:controller, :transport) = rig();
      opening(transport);
      final cart = cartFor()..setPricing(channelPricing());
      controller.setSalesChannel('ch_gone');
      cart.setSalesChannel('ch_gone');

      await openSheet(tester, controller, cart: cart, permissions: mayChange);

      expect(tester.takeException(), isNull);
      expect(dropdownOf(tester).value, isNull);
    });
  });

  // SPEC §B.3: one line. The customer gives way first after the note; Meja and Antrian stay whole.
  group('summaryRowWidths', () {
    test('both stay whole when they fit', () {
      final w = summaryRowWidths(available: 200, customer: 80, memo: 60);
      expect((w.customer, w.memo), (80.0, 60.0));
    });

    test('the note gives way first', () {
      final w = summaryRowWidths(available: 200, customer: 150, memo: 100);
      expect((w.customer, w.memo), (150.0, 50.0));
    });

    test('the customer is cut once the note is gone', () {
      final w = summaryRowWidths(available: 100, customer: 150, memo: 40);
      expect((w.customer, w.memo), (100.0, 0.0));
    });

    test('no room at all gives nothing, never a negative width', () {
      final w = summaryRowWidths(available: -12, customer: 50, memo: 20);
      expect((w.customer, w.memo), (0.0, 0.0));
    });
  });

  group('the summary row on one line', () {
    const longName = 'Putu Aditya Pratama';

    TransactionDetailController filled({String memo = ''}) {
      final (:controller, :transport) = rig(
        showTableNumber: true,
        showQueueNumber: true,
      );
      controller.pickCustomer(
        const TransactionDetail(customerId: 'c9', customerName: longName),
      );
      controller.setTableNumber('12');
      controller.setQueueNumber('7');
      if (memo.isNotEmpty) controller.setMemo(memo);
      return controller;
    }

    RenderParagraph paragraph(WidgetTester tester, Finder text) =>
        tester.renderObject<RenderParagraph>(text);

    final row = find.byKey(const Key('transaction-detail-row'));

    // The web's 295 dp panel, in the test font. That font draws every glyph a full em wide, about
    // twice Roboto's average, so 295 of real text is about 590 here: "Pelanggan: Putu Aditya
    // Pratama" measures 427.5 in it at 14 sp (measured with `TextPainter`).
    const panel = 590.0;

    for (final scale in const [1.0, 1.3]) {
      testWidgets('cuts the customer and keeps Meja and Antrian whole in a '
          '295 panel (text ${scale}x)', (tester) async {
        final controller = filled();

        await tester.pumpWidget(
          rowOn(controller, width: panel * scale, textScale: scale),
        );
        await tester.pumpAndSettle();

        expect(tester.takeException(), isNull);
        final customer = find.textContaining('Pelanggan: Putu');
        expect(paragraph(tester, customer).didExceedMaxLines, isTrue);
        for (final whole in ['Meja: 12', 'Antrian: 7']) {
          expect(find.text(whole), findsOneWidget);
          expect(
            paragraph(tester, find.text(whole)).didExceedMaxLines,
            isFalse,
          );
          expect(
            tester.getTopRight(find.text(whole)).dx,
            lessThanOrEqualTo(tester.getTopRight(row).dx),
          );
        }
        // Customer, then Meja, then Antrian.
        expect(
          tester.getTopLeft(customer).dx,
          lessThan(tester.getTopLeft(find.text('Meja: 12')).dx),
        );
        expect(
          tester.getTopLeft(find.text('Meja: 12')).dx,
          lessThan(tester.getTopLeft(find.text('Antrian: 7')).dx),
        );
      });
    }

    testWidgets('stays one line high', (tester) async {
      final short = rig().controller..setTableNumber('12');
      await tester.pumpWidget(rowOn(short, width: panel));
      await tester.pumpAndSettle();
      final oneLine = tester.getSize(row).height;

      await tester.pumpWidget(rowOn(filled(memo: 'tanpa es'), width: panel));
      await tester.pumpAndSettle();

      expect(tester.getSize(row).height, oneLine);
    });

    // Narrower than Meja and Antrian themselves: they share the row, cut, rather than overflow.
    for (final width in const [295.0, 200.0]) {
      testWidgets('never overflows, even at $width in the test font', (
        tester,
      ) async {
        await tester.pumpWidget(
          rowOn(filled(memo: 'tanpa es'), width: width, textScale: 1.3),
        );
        await tester.pumpAndSettle();

        expect(tester.takeException(), isNull);
        expect(find.textContaining('Meja: 12'), findsOneWidget);
      });
    }

    testWidgets('drops the note before it cuts the customer', (tester) async {
      final (:controller, :transport) = rig(defaultCustomerId: 'c1');
      controller.pickCustomer(
        const TransactionDetail(customerId: 'c2', customerName: 'Siti'),
      );
      controller.setTableNumber('12');
      controller.setMemo('tolong dibungkus terpisah dan tanpa sendok plastik');

      await tester.pumpWidget(rowOn(controller, width: panel));
      await tester.pumpAndSettle();

      expect(tester.takeException(), isNull);
      expect(
        paragraph(tester, find.text('Pelanggan: Siti')).didExceedMaxLines,
        isFalse,
      );
      expect(find.text('Meja: 12'), findsOneWidget);
    });

    testWidgets('an empty slot keeps the place of the field it stands for', (
      tester,
    ) async {
      final (:controller, :transport) = rig(
        showTableNumber: true,
        showQueueNumber: true,
      );
      controller.setQueueNumber('7');

      await tester.pumpWidget(rowOn(controller, width: panel));
      await tester.pumpAndSettle();

      expect(
        tester.getTopLeft(find.text('Meja: -')).dx,
        lessThan(tester.getTopLeft(find.text('Antrian: 7')).dx),
      );
    });

    testWidgets('gives the whole text to a screen reader and a tooltip', (
      tester,
    ) async {
      final handle = tester.ensureSemantics();
      final controller = filled();

      await tester.pumpWidget(rowOn(controller, width: panel));
      await tester.pumpAndSettle();

      const full = 'Pelanggan: $longName  ·  Meja: 12  ·  Antrian: 7';
      expect(find.bySemanticsLabel(full), findsOneWidget);
      expect(
        tester
            .widget<Tooltip>(
              find.descendant(of: row, matching: find.byType(Tooltip)),
            )
            .message,
        full,
      );
      handle.dispose();
    });
  });

  // The memo and the numbers are typed at the bottom of the sheet: behind the keyboard the
  // cashier would type blind, with Done out of reach.
  testWidgets('the sheet stays clear of the keyboard', (tester) async {
    useTablet(tester);
    tester.view.viewInsets = const FakeViewPadding(bottom: 300);
    addTearDown(tester.view.resetViewInsets);
    final (:controller, :transport) = rig();
    opening(transport);

    await openSheet(tester, controller);

    expect(
      tester.getBottomLeft(find.byKey(const Key('detail-done'))).dy,
      lessThanOrEqualTo(500),
    );
  });

  testWidgets('the customer picker shows the code under the name', (
    tester,
  ) async {
    useTablet(tester);
    final (:controller, :transport) = rig();
    opening(
      transport,
      customers: [
        {...contactJson('c1', 'Budi'), 'code': 'PLG-0001'},
        contactJson('c2', 'Sari'),
      ],
    );

    await openSheet(tester, controller);
    await openPicker(tester);

    final budi = find.byKey(const ValueKey('customer-c1'));
    expect(
      find.descendant(of: budi, matching: find.text('PLG-0001')),
      findsOneWidget,
    );
    final sari = find.byKey(const ValueKey('customer-c2'));
    expect(tester.widget<ListTile>(sari).subtitle, isNull);
  });

  group('the visit', () {
    final field = find.byKey(const Key('visit-field'));

    TransportResponse ok(Object? data) => TransportResponse(
      status: 200,
      headers: {'content-type': 'application/json'},
      body: jsonEncode({'data': data, 'meta': <String, Object?>{}}),
    );

    Future<ActivityItemsController> visitsOf(FakeApiTransport transport) async {
      final client = ApiClient(transport: transport, language: () => 'id');
      final visits = ActivityItemsController(
        api: client,
        outletId: 'out_1',
        copy: null,
        loadFeatures: () => FeaturesApi.company.call(client),
        now: () => DateTime(2026, 12, 23, 10),
      );
      addTearDown(visits.dispose);
      transport
        ..respond(
          ok([
            {'feature_id': 'feat_activity_schedule', 'is_active': true},
          ]),
        )
        ..respond(ok({'enabled': true, 'items': <Object?>[]}));
      await visits.refresh();
      return visits;
    }

    Map<String, Object?> visitJson(String id) => {
      'id': id,
      'type_name': 'Servis',
      'activity_date': '2026-12-23',
      'time': '09:00',
      'status': 'planned',
      'customer': {'id': 'c9', 'name': 'Sari'},
      'sales': null,
      'staff_name': 'Ayu',
      'sale_count': 0,
    };

    testWidgets('is not drawn without the add-on or a visit', (tester) async {
      final (:controller, :transport) = rig();
      opening(transport);

      await openSheet(tester, controller);

      expect(field, findsNothing);
    });

    testWidgets('picking one puts its customer and label on the sale', (
      tester,
    ) async {
      useTablet(tester);
      final (:controller, :transport) = rig();
      opening(transport);
      final visitTransport = FakeApiTransport();
      final visits = await visitsOf(visitTransport);
      visitTransport.respond(
        ok({
          'enabled': true,
          'items': [visitJson('act_1')],
        }),
      );
      // The picked customer is read once, for their pricing.
      transport.respond(ok(contactJson('c9', 'Sari')));

      await openSheet(tester, controller, visits: visits);
      expect(find.text(l10n.visitChoose), findsOneWidget);
      await tester.tap(field);
      await tester.pumpAndSettle();
      await tester.tap(find.byKey(const Key('activity-act_1')));
      await tester.pumpAndSettle();

      expect(controller.detail.activityItemId, 'act_1');
      expect(controller.detail.customerName, 'Sari');
      expect(find.text('Servis · 23/12/2026 · 09.00'), findsOneWidget);
    });

    testWidgets('removing it keeps the customer', (tester) async {
      useTablet(tester);
      final (:controller, :transport) = rig();
      opening(transport);
      controller.pickCustomer(
        const TransactionDetail(customerId: 'c9', customerName: 'Sari'),
      );
      controller.setActivityItem('act_1', 'Servis · 23/12/2026');
      final visits = await visitsOf(FakeApiTransport());

      await openSheet(tester, controller, visits: visits);
      await tester.tap(find.byKey(const Key('visit-clear')));
      await tester.pumpAndSettle();

      expect(controller.detail.activityItemId, isEmpty);
      expect(controller.detail.customerName, 'Sari');
      expect(find.text(l10n.visitChoose), findsOneWidget);
    });

    testWidgets('a visit already on the sale shows without the add-on', (
      tester,
    ) async {
      final (:controller, :transport) = rig();
      opening(transport);
      controller.setActivityItem('act_1', null);

      await openSheet(tester, controller);

      expect(find.text(l10n.visitChosen), findsOneWidget);
      expect(find.byKey(const Key('visit-clear')), findsOneWidget);
    });
  });

  group('the salesperson (Komisi Sales §D.2)', () {
    final salesField = find.byKey(const Key('sales-field'));

    SalesPickerController salesPickerFor(FakeApiTransport transport) {
      final picker = SalesPickerController(
        client: ApiClient(transport: transport, language: () => 'id'),
        debounce: Duration.zero,
      );
      addTearDown(picker.dispose);
      return picker;
    }

    Map<String, Object?> salesJson(String id, String name) => {
      'id': id,
      'name': name,
      'type': 'SALES',
    };

    testWidgets('is not drawn while the add-on is off, picker or none', (
      tester,
    ) async {
      final (:controller, :transport) = rig();
      opening(transport);
      final off = ValueNotifier(false);
      addTearDown(off.dispose);

      await openSheet(
        tester,
        controller,
        salesOn: off,
        salesPicker: salesPickerFor(FakeApiTransport()),
      );

      expect(salesField, findsNothing);
    });

    testWidgets('sits under the customer and names nobody yet', (tester) async {
      useTablet(tester);
      final (:controller, :transport) = rig();
      opening(transport);
      final on = ValueNotifier(true);
      addTearDown(on.dispose);

      await openSheet(
        tester,
        controller,
        salesOn: on,
        salesPicker: salesPickerFor(FakeApiTransport()),
      );

      expect(salesField, findsOneWidget);
      expect(find.text(l10n.noSalesPerson), findsOneWidget);
      expect(find.text(l10n.salesPerson), findsOneWidget);
      expect(
        tester.getTopLeft(salesField).dy,
        greaterThan(
          tester.getBottomLeft(find.byKey(const Key('customer-field'))).dy,
        ),
      );
    });

    testWidgets('names the salesperson on the sale', (tester) async {
      final (:controller, :transport) = rig();
      opening(transport);
      controller.setSales('s_1', 'Sari');
      final on = ValueNotifier(true);
      addTearDown(on.dispose);

      await openSheet(
        tester,
        controller,
        salesOn: on,
        salesPicker: salesPickerFor(FakeApiTransport()),
      );

      expect(find.text('Sari'), findsOneWidget);
      expect(find.text(l10n.noSalesPerson), findsNothing);
    });

    testWidgets('picking one calls setSales and closes the picker', (
      tester,
    ) async {
      useTablet(tester);
      final (:controller, :transport) = rig();
      opening(transport);
      final on = ValueNotifier(true);
      addTearDown(on.dispose);
      final salesTransport = FakeApiTransport()
        ..respond(page([salesJson('s_1', 'Sari'), salesJson('s_2', 'Tono')]));

      await openSheet(
        tester,
        controller,
        salesOn: on,
        salesPicker: salesPickerFor(salesTransport),
      );
      await tester.tap(salesField);
      await tester.pumpAndSettle();
      expect(find.byKey(const Key('sales-search')), findsOneWidget);

      await tester.tap(find.byKey(const ValueKey('sales-s_2')));
      await tester.pumpAndSettle();

      expect(controller.detail.salesId, 's_2');
      expect(controller.detail.salesName, 'Tono');
      expect(find.byKey(const Key('sales-search')), findsNothing);
      expect(find.text('Tono'), findsOneWidget);
    });

    testWidgets('Tanpa Sales clears the salesperson from the sale', (
      tester,
    ) async {
      useTablet(tester);
      final (:controller, :transport) = rig();
      opening(transport);
      controller.setSales('s_1', 'Sari');
      final on = ValueNotifier(true);
      addTearDown(on.dispose);
      final salesTransport = FakeApiTransport()
        ..respond(page([salesJson('s_1', 'Sari')]));

      await openSheet(
        tester,
        controller,
        salesOn: on,
        salesPicker: salesPickerFor(salesTransport),
      );
      await tester.tap(salesField);
      await tester.pumpAndSettle();
      await tester.tap(find.byKey(const Key('sales-none')));
      await tester.pumpAndSettle();

      expect(controller.detail.salesId, isEmpty);
      expect(controller.detail.salesName, isNull);
      expect(find.text(l10n.noSalesPerson), findsOneWidget);
    });

    testWidgets('the picker ticks the salesperson on the sale', (tester) async {
      useTablet(tester);
      final (:controller, :transport) = rig();
      opening(transport);
      controller.setSales('s_1', 'Sari');
      final on = ValueNotifier(true);
      addTearDown(on.dispose);
      final salesTransport = FakeApiTransport()
        ..respond(page([salesJson('s_1', 'Sari')]));

      await openSheet(
        tester,
        controller,
        salesOn: on,
        salesPicker: salesPickerFor(salesTransport),
      );
      await tester.tap(salesField);
      await tester.pumpAndSettle();

      expect(
        find.descendant(
          of: find.byKey(const ValueKey('sales-s_1')),
          matching: find.byIcon(Icons.check),
        ),
        findsOneWidget,
      );
      expect(
        find.descendant(
          of: find.byKey(const Key('sales-none')),
          matching: find.byIcon(Icons.check),
        ),
        findsNothing,
      );
    });

    testWidgets('the add-on turning on while open draws the field', (
      tester,
    ) async {
      useTablet(tester);
      final (:controller, :transport) = rig();
      opening(transport);
      final on = ValueNotifier(false);
      addTearDown(on.dispose);

      await openSheet(
        tester,
        controller,
        salesOn: on,
        salesPicker: salesPickerFor(FakeApiTransport()),
      );
      expect(salesField, findsNothing);

      on.value = true;
      await tester.pumpAndSettle();

      expect(salesField, findsOneWidget);
    });

    testWidgets('the summary row names the bill salesperson', (tester) async {
      final (:controller, :transport) = rig();
      controller.setSales('s_1', 'Sari');
      final on = ValueNotifier(true);
      addTearDown(on.dispose);

      await tester.pumpWidget(rowOn(controller, salesOn: on));
      await tester.pumpAndSettle();

      expect(find.textContaining(l10n.detailSales('Sari')), findsOneWidget);
    });

    testWidgets('the summary row does not name one the add-on hides', (
      tester,
    ) async {
      // A held basket can carry a salesperson while the add-on is off: checkout sends
      // none, so the row names none either (§0.2: add-on mati).
      final (:controller, :transport) = rig();
      controller.setSales('s_1', 'Sari');
      final off = ValueNotifier(false);
      addTearDown(off.dispose);

      await tester.pumpWidget(rowOn(controller, salesOn: off));
      await tester.pumpAndSettle();

      expect(find.textContaining('Sari'), findsNothing);
      expect(find.text('Tambah detail transaksi'), findsOneWidget);
    });

    testWidgets('the summary row fits 360 dp at text 1.3x without overflow', (
      tester,
    ) async {
      final (:controller, :transport) = rig(
        showTableNumber: true,
        showQueueNumber: true,
      );
      controller.pickCustomer(
        const TransactionDetail(
          customerId: 'c9',
          customerName: 'Putu Aditya Pratama',
        ),
      );
      controller.setTableNumber('12');
      controller.setQueueNumber('7');
      controller.setMemo('tolong dibungkus');
      controller.setSales('s_1', 'Sari Wulandari');
      final on = ValueNotifier(true);
      addTearDown(on.dispose);

      await tester.pumpWidget(
        rowOn(controller, width: 360, textScale: 1.3, salesOn: on),
      );
      await tester.pumpAndSettle();

      expect(tester.takeException(), isNull);
      expect(find.byKey(const Key('transaction-detail-row')), findsOneWidget);
    });
  });

  group('the layout', () {
    for (final entry in tabletSizes.entries) {
      testWidgets('fits ${entry.key} at text 1.3x', (tester) async {
        // The sheet carries up to six fields and a list; a layout that only fits the size it was
        // drawn at is not a layout (R-03).
        final (:controller, :transport) = rig(
          showTableNumber: true,
          showQueueNumber: true,
        );
        opening(transport);
        tester.view.physicalSize = entry.value;
        tester.view.devicePixelRatio = 1;
        tester.platformDispatcher.textScaleFactorTestValue = 1.3;
        addTearDown(tester.view.reset);
        addTearDown(tester.platformDispatcher.clearTextScaleFactorTestValue);

        await openSheet(tester, controller);
        expect(tester.takeException(), isNull);

        await openPicker(tester);
        expect(tester.takeException(), isNull);
      });
    }
  });
}
