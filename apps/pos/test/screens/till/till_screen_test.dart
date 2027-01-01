/*
 * Copyright (c) Portalnesia - All Rights Reserved
 * Unauthorized copying of this file, via any medium is strictly prohibited
 * Proprietary and confidential
 * Written by Putu Aditya <aditya@portalnesia.com>
 */

import 'dart:async';
import 'dart:convert';

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:pn_pos/src/pos_cart.dart';
import 'package:pn_pos/src/pos_pricing_cache.dart';
import 'package:pn_pos/src/pos_pricing_cache_fake.dart';
import 'package:pn_pos/src/pos_till_cache.dart';
import 'package:pn_pos/src/pos_till_cache_fake.dart';
import 'package:pn_pos/src/pos_transaction_detail.dart';
import 'package:pn_types/src/pos_promotion.dart';
import 'package:pn_pos/src/pos_hold.dart';
import 'package:pn_pos/src/pos_pending_sale.dart';
import 'package:pn_pos/src/format.dart';
import 'package:pn_types/src/api/transport.dart';
import 'package:pn_types/src/native/printer_port.dart';
import 'package:pn_types/src/native/realtime_socket_fake.dart';
import 'package:pn_types/src/product.dart' as model;
import 'package:pn_types/src/pos.dart';
import 'package:pn_types/src/pos_shift.dart';
import 'package:pn_ui/src/theme/tokens.dart';
import 'package:pn_ui/src/widgets/pn_badge.dart';
import 'package:pn_ui/src/widgets/status_strip.dart';
import 'package:pn_types/src/session.dart';
import 'package:pos/app/app_scope.dart';
import 'package:pos/app/pos_app.dart';
import 'package:pos/booking/booking_chime.dart';
import 'package:pos/bootstrap.dart';
import 'package:pos/l10n/app_localizations.dart';
import 'package:pos/native/sound/sound_fake.dart';
import 'package:pos/native/sound/sound_port.dart';
import 'package:pos/printer/print_receipt.dart' show saveOutletName;
import 'package:pos/printer/printer_service.dart';
import 'package:pos/screens/menu/printer_pairing_sheet.dart';
import 'package:pos/screens/queue/pending_sales_screen.dart';
import 'package:pos/screens/till/cart_pane.dart';
import 'package:pos/screens/till/catalog_pane.dart';
import 'package:pos/screens/till/till_screen.dart';
import 'package:pos/screens/payment/done_screen.dart';
import 'package:pos/screens/payment/payment_screen.dart';
import 'package:pos/till/cart_parking.dart';

import '../../support/boot_rig.dart';
import '../../support/print_failures.dart';
import '../../support/routed_http.dart';

// S5. Run inside the real `PosApp`, so the boot, the theme and the language are the ones the
// cashier gets. The behaviour of the grid, the cart panel and the till bar is the contract; the
// layout, the keypad-free flow, undo and the scanner are this app's own.

const categoriesPath = '/api/v1/master/categories';
const productsPath = '/api/v1/products';
const stockPath = '/api/v1/pos/stock';
const permissionsPath = '/api/v1/team/my-permissions';
const companyFeaturesPath = '/api/v1/company-features';
const unitsPath = '/api/v1/master/units';
const quickProductPath = '/api/v1/pos/products';
const contactsPath = '/api/v1/master/contacts';

Map<String, Object?> product(
  String id,
  String name,
  num price, {
  String type = 'INVENTORY',
  String? sku,
  String? barcode,
}) => {
  'id': id,
  'name': name,
  'unit_id': 'unit_1',
  'sell_price': price,
  'type': type,
  'sku': sku,
  'barcode': barcode,
};

TransportResponse page(List<Map<String, Object?>> items, {String? next}) =>
    TransportResponse(
      status: 200,
      headers: const {'content-type': 'application/json'},
      body: jsonEncode({
        'data': items,
        'meta': {'next_cursor': next},
      }),
    );

const byCodePath = '/api/v1/products/by-code';

/// What the server answers to a code of [product], in its own unit or in [unitId].
TransportResponse codeOf(
  Map<String, Object?> product, {
  String? unitId,
  num factor = 1,
}) => ok({
  'product': product,
  'unit_id': unitId ?? product['unit_id'],
  'unit_factor': factor,
});

/// What it answers to a code nobody registered.
final noSuchCode = refused(404, 'Not found');

final kopi = product('a', 'Kopi', 15000, sku: 'KOPI-1', barcode: '8991234');
final teh = product('b', 'Teh', 8000);
final jasa = product('c', 'Jasa antar', 5000, type: 'NON_INVENTORY');

/// What opening the till reads: the categories, one page of products, and the stock.
void catalog(
  RoutedHttp http, {
  List<Map<String, Object?>>? products,
  String? next,
  Map<String, num> stock = const {'a': 5, 'b': 0},
}) {
  http.respond(
    categoriesPath,
    ok([
      {'id': 'cat_1', 'name': 'Minuman'},
    ]),
  );
  http.respond(productsPath, page(products ?? [kopi, teh, jasa], next: next));
  // The till reads the company's add-ons when it opens (sales commission). Off here: these
  // cases predate the sales fields. The inactive record is what the server sends a company
  // that has not turned the add-on on.
  http.respond(
    companyFeaturesPath,
    ok([
      {'feature_id': 'feat_sales_commission', 'is_active': false},
    ]),
  );
  // The opening read, and the reads after each sale the server records (a split bill is up to
  // three sales); an answer left over is never asked for.
  for (var read = 0; read < 4; read++) {
    http.respond(stockPath, ok(stock));
  }
}

/// The last sale sent to the server: the stock read after it may have gone out since.
TransportRequest lastCheckout(RoutedHttp http) => http.calls.lastWhere(
  (call) => call.path.startsWith('/api/v1/pos/sales/checkout'),
);

final signedIn = paired.copyWith(
  user: const SessionUser(id: 'user_1', name: 'Budi'),
);

const shift = POSShift(
  id: 's1',
  number: 'SH-0001',
  cashierId: 'user_1',
  outletId: 'out_1',
  openedAt: '2026-09-20T01:00:00Z',
  openingCash: 100000,
  totalSales: 0,
  totalTransactions: 0,
);

Widget appWith(
  Rig rig,
  RoutedHttp http, {
  Duration Function()? clock,
  POSPreferences? preferences,
  DateTime Function()? now,
}) => PosApp(
  boot: () => rig.bootWith(http: http),
  language: rig.language,
  theme: rig.theme,
  screens: (
    pairing: (_) => const Text('pairing'),
    login: (_) => const Text('login'),
    till: (_) => TillScreen(
      shift: shift,
      preferences: preferences,
      clock: clock,
      now: now,
    ),
  ),
);

void useSize(WidgetTester tester, Size size, double textScale) {
  tester.view.physicalSize = size;
  tester.view.devicePixelRatio = 1;
  tester.platformDispatcher.textScaleFactorTestValue = textScale;
  addTearDown(tester.view.reset);
  addTearDown(tester.platformDispatcher.clearTextScaleFactorTestValue);
}

Future<void> pumpTill(
  WidgetTester tester,
  RoutedHttp http, {
  Rig? rig,
  Size size = const Size(1280, 800),
  double textScale = 1,
  Duration Function()? clock,
  POSPreferences? preferences,
  // What `team/my-permissions` answers. The seeded cashier role holds `pos.quick_create`, so the
  // header carries "New product" in every layout test unless a test says otherwise.
  List<String> granted = const ['pos.cashier.access', 'pos.quick_create'],
  DateTime Function()? now,
}) async {
  useSize(tester, size, textScale);
  http.respond(permissionsPath, ok(granted));
  // As in [catalog]: opening the till reads the add-ons. Off, so the sales fields these
  // cases predate stay out of the way.
  http.respond(
    companyFeaturesPath,
    ok([
      {'feature_id': 'feat_sales_commission', 'is_active': false},
    ]),
  );
  await tester.pumpWidget(
    appWith(
      rig ?? Rig(storedSession(signedIn)),
      http,
      clock: clock,
      preferences: preferences,
      now: now,
    ),
  );
  await tester.pumpAndSettle();
}

Finder card(String name) =>
    find.ancestor(of: find.text(name), matching: find.byType(ProductCard));

Finder line(String name) =>
    find.ancestor(of: find.text(name), matching: find.byType(CartLineTile));

Finder get cartTotal => find.descendant(
  of: find.byKey(const Key('cart-total')),
  matching: find.byType(Text),
);

final l10n = lookupL10n(const Locale('id'));

/// Opens the cart's More menu (split, kitchen tickets).
Future<void> openCartMore(WidgetTester tester) async {
  await tester.tap(find.byKey(const Key('cart-more')));
  await tester.pumpAndSettle();
}

/// Sets the bill discount through its line in the totals and the dialog it opens.
Future<void> enterBillDiscount(
  WidgetTester tester,
  String value, {
  bool percent = false,
}) async {
  await tester.tap(find.byKey(const Key('bill-discount')));
  await tester.pumpAndSettle();
  if (percent) {
    await tester.tap(find.byKey(const Key('bill-discount-percent')));
    await tester.pumpAndSettle();
  }
  await tester.enterText(find.byKey(const Key('bill-discount-field')), value);
  await tester.pumpAndSettle();
  await tester.tap(find.byKey(const Key('bill-discount-save')));
  await tester.pumpAndSettle();
}

/// The one summary row of the footer: subtotal, discounts and tax (KONTRAK §10).
String totalsSummary(WidgetTester tester) => tester
    .widget<Text>(
      find.descendant(
        of: find.byKey(const Key('totals-summary')),
        matching: find.byType(Text),
      ),
    )
    .data!;

Future<void> tapProduct(WidgetTester tester, String name) async {
  await tester.tap(card(name));
  await tester.pump();
}

void main() {
  group('the catalogue', () {
    testWidgets('shows what can be sold, with its price', (tester) async {
      final http = RoutedHttp();
      catalog(http);

      await pumpTill(tester, http);

      expect(card('Kopi'), findsOneWidget);
      expect(
        find.descendant(of: card('Kopi'), matching: find.text('Rp 15.000')),
        findsOneWidget,
      );
      expect(card('Teh'), findsOneWidget);
    });

    testWidgets('has a strip of categories, starting with all of them', (
      tester,
    ) async {
      final http = RoutedHttp();
      catalog(http);

      await pumpTill(tester, http);

      expect(find.widgetWithText(ChoiceChip, 'Semua'), findsOneWidget);
      expect(find.widgetWithText(ChoiceChip, 'Minuman'), findsOneWidget);
      expect(
        tester
            .widget<ChoiceChip>(find.widgetWithText(ChoiceChip, 'Semua'))
            .selected,
        isTrue,
      );
    });

    testWidgets('says what is left of a counted product, and when it is gone', (
      tester,
    ) async {
      final http = RoutedHttp();
      catalog(http);

      await pumpTill(tester, http);

      expect(
        find.descendant(of: card('Kopi'), matching: find.text('5')),
        findsOneWidget,
      );
      expect(
        find.descendant(of: card('Teh'), matching: find.text('Habis')),
        findsOneWidget,
      );
    });

    testWidgets('says nothing of stock for a service', (tester) async {
      final http = RoutedHttp();
      catalog(http);

      await pumpTill(tester, http);

      expect(
        find.descendant(of: card('Jasa antar'), matching: find.text('Habis')),
        findsNothing,
      );
      expect(
        find.descendant(of: card('Jasa antar'), matching: find.text('0')),
        findsNothing,
      );
    });

    testWidgets('a catalogue that could not be read is not an empty shop', (
      tester,
    ) async {
      final http = RoutedHttp();
      http.respond(categoriesPath, ok([]));
      http.respond(productsPath, refused(500, 'boom'));
      http.respond(stockPath, ok({}));

      await pumpTill(tester, http);

      expect(find.text('boom'), findsOneWidget);
      expect(find.text('Tidak ada produk'), findsNothing);

      catalog(http);
      await tester.tap(find.widgetWithText(FilledButton, 'Coba lagi'));
      await tester.pumpAndSettle();
      expect(card('Kopi'), findsOneWidget);
    });

    // Stock is a separate read. Failing to make it must not turn every counted product into
    // "Habis": a cashier would send customers away from goods that are on the shelf.
    testWidgets('a stock that could not be read says nothing, not Habis', (
      tester,
    ) async {
      final http = RoutedHttp();
      http.respond(categoriesPath, ok([]));
      http.respond(productsPath, page([kopi, teh]));
      http.respond(stockPath, refused(500, 'boom'));

      await pumpTill(tester, http);

      expect(card('Kopi'), findsOneWidget);
      expect(find.text('Habis'), findsNothing);
    });

    testWidgets('says so when there is nothing to sell', (tester) async {
      final http = RoutedHttp();
      catalog(http, products: []);

      await pumpTill(tester, http);

      expect(find.text('Tidak ada produk'), findsOneWidget);
    });

    testWidgets('a deactivated product is not offered', (tester) async {
      final http = RoutedHttp();
      catalog(
        http,
        products: [
          kopi,
          {...teh, 'is_active': false},
        ],
      );

      await pumpTill(tester, http);

      expect(card('Teh'), findsNothing);
    });

    testWidgets('choosing a category asks for it, and marks it chosen', (
      tester,
    ) async {
      final http = RoutedHttp();
      catalog(http);
      await pumpTill(tester, http);
      http.respond(productsPath, page([teh]));

      await tester.tap(find.widgetWithText(ChoiceChip, 'Minuman'));
      await tester.pumpAndSettle();

      final asked = http.calls
          .where((c) => c.path.startsWith(productsPath))
          .last;
      expect(Uri.parse(asked.path).queryParameters['category_id'], 'cat_1');
      expect(
        tester
            .widget<ChoiceChip>(find.widgetWithText(ChoiceChip, 'Minuman'))
            .selected,
        isTrue,
      );
      expect(card('Kopi'), findsNothing);
    });

    testWidgets('typing in the search asks the server, once they stop', (
      tester,
    ) async {
      final http = RoutedHttp();
      catalog(http);
      await pumpTill(tester, http);
      http.respond(productsPath, page([teh]));

      await tester.enterText(find.byType(TextField), 'te');
      await tester.enterText(find.byType(TextField), 'teh');
      await tester.pump(const Duration(milliseconds: 400));
      await tester.pumpAndSettle();

      final searches = http.calls
          .where(
            (c) => c.path.startsWith(productsPath) && c.path.contains('q='),
          )
          .toList();
      expect(searches, hasLength(1));
      expect(Uri.parse(searches.single.path).queryParameters['q'], 'teh');
    });

    testWidgets('scrolling to the end asks for the next page', (tester) async {
      final http = RoutedHttp();
      final many = [
        for (var i = 0; i < 40; i++) product('p$i', 'Barang $i', 1000),
      ];
      catalog(http, products: many, next: 'cur_2');
      await pumpTill(tester, http);
      http.respond(
        productsPath,
        page([product('last', 'Barang terakhir', 1000)]),
      );

      await tester.fling(find.byType(GridView), const Offset(0, -6000), 3000);
      await tester.pumpAndSettle();

      final asked = http.calls
          .where((c) => c.path.startsWith(productsPath))
          .last;
      expect(Uri.parse(asked.path).queryParameters['next_cursor'], 'cur_2');
    });
  });

  group('the cart', () {
    // `pos-cart-page.tsx` prints the kitchen/bar ticket straight from the cart, before any sale.
    testWidgets('prints a category ticket of what is in the basket', (
      tester,
    ) async {
      final http = RoutedHttp();
      catalog(
        http,
        products: [
          {
            ...kopi,
            'category': {'id': 'cat_1', 'name': 'Minuman'},
          },
          teh,
        ],
      );
      final rig = Rig({
        ...storedSession(signedIn),
        printerKey: jsonEncode({'address': 'AA:BB', 'name': 'Dapur'}),
      });
      await pumpTill(tester, http, rig: rig);
      expect(find.text(l10n.posPrintCategoryTicket('Minuman')), findsNothing);

      await tapProduct(tester, 'Kopi');
      await tapProduct(tester, 'Teh');
      await openCartMore(tester);
      await tester.tap(find.text(l10n.posPrintCategoryTicket('Minuman')));
      await tester.pumpAndSettle();

      final text = String.fromCharCodes(rig.printer.written.single);
      expect(text, contains('Kopi'));
      expect(text, contains('x1'));
      expect(text, isNot(contains('Teh')));
      await openCartMore(tester);
      expect(
        find.text(l10n.posPrintCategoryTicket(l10n.posUncategorized)),
        findsOneWidget,
      );
      // Printing leaves the basket as it was.
      expect(line('Kopi'), findsOneWidget);
    });

    // KONTRAK-POS-FLUTTER §12: the bill a guest asks for before paying, from the More menu.
    group('Cetak Tagihan', () {
      Rig printerRig() => Rig({
        ...storedSession(signedIn),
        printerKey: jsonEncode({'address': 'AA:BB', 'name': 'Kasir'}),
      });

      Future<void> printBill(WidgetTester tester) async {
        await openCartMore(tester);
        await tester.tap(find.byKey(const Key('print-bill')));
        await tester.pumpAndSettle();
      }

      testWidgets('prints the basket as a bill with the total the cart shows, offline '
          'and as often as asked', (tester) async {
        final http = RoutedHttp();
        catalog(http);
        final rig = printerRig();
        await pumpTill(tester, http, rig: rig);
        await tapProduct(tester, 'Kopi');
        await tapProduct(tester, 'Kopi');
        await tapProduct(tester, 'Jasa antar');
        await enterBillDiscount(tester, '10', percent: true);
        final shown = tester.widget<Text>(cartTotal).data!;
        final calls = http.calls.length;

        await printBill(tester);
        await printBill(tester);

        expect(rig.printer.written, hasLength(2));
        final text = utf8.decode(rig.printer.written.first);
        expect(text, contains(l10n.billTitle));
        // A plain hyphen, as the web prints it: an em dash is three UTF-8 bytes that a
        // thermal printer's code page prints as garbage.
        expect(text, contains('TAGIHAN - BELUM DIBAYAR\n'));
        expect(lookupL10n(const Locale('en')).billTitle, 'BILL - NOT PAID');
        expect(text, isNot(contains(l10n.receiptTitle)));
        // 2 x 15.000 + 5.000 = 35.000, less 10%: what the footer and Pay show.
        expect(shown, 'Rp 31.500');
        expect(text, contains(l10n.posTotal));
        expect(text, contains(shown));
        expect(text, contains('Kopi'));
        expect(text, contains('Jasa antar'));
        expect(text, contains('Kasir: Budi'));
        expect(text, isNot(contains(l10n.posCashTendered)));
        expect(text, isNot(contains(l10n.posChangeDue)));
        expect(text, isNot(contains(l10n.receiptPaymentMethod)));
        final again = utf8.decode(rig.printer.written.last);
        expect(again, contains(l10n.billTitle));
        expect(again, contains(shown));
        // No request: the bill is the till's own, and prints without a connection.
        expect(http.calls.length, calls);
        expect(find.text(l10n.billSent), findsWidgets);
        // The basket is still on the till, unpaid.
        expect(line('Kopi'), findsOneWidget);
        expect(tester.widget<Text>(cartTotal).data, shown);
      });

      // As the web's bill: the outlet's name under the title and the shop's receipt footer, when
      // the tablet already holds them (the name kept from a receipt, the footer from the settings
      // the till opened with). Nothing is read for it.
      testWidgets(
        'names the outlet and prints the shop footer the till knows',
        (tester) async {
          final http = RoutedHttp();
          catalog(http);
          final rig = printerRig();
          await saveOutletName(rig.store, 'out_1', 'Outlet Kuta');
          await pumpTill(
            tester,
            http,
            rig: rig,
            preferences: const POSPreferences(
              requireShift: false,
              receiptFooterText: 'Terima kasih',
            ),
          );
          await tapProduct(tester, 'Kopi');
          final calls = http.calls.length;

          await printBill(tester);

          final text = utf8.decode(rig.printer.written.single);
          expect(
            text.indexOf('Outlet Kuta'),
            greaterThan(text.indexOf(l10n.billTitle)),
          );
          expect(text, contains('Terima kasih'));
          expect(http.calls.length, calls);
        },
      );

      testWidgets('names the company where the shop chose to', (tester) async {
        final http = RoutedHttp();
        catalog(http);
        final rig = Rig({
          ...storedSession(signedIn.copyWith(companyName: 'PT Melati Jaya')),
          printerKey: jsonEncode({'address': 'AA:BB', 'name': 'Kasir'}),
        });
        await saveOutletName(rig.store, 'out_1', 'Outlet Kuta');
        await pumpTill(
          tester,
          http,
          rig: rig,
          preferences: const POSPreferences(
            requireShift: false,
            receiptNameMode: POSReceiptNameMode.both,
          ),
        );
        await tapProduct(tester, 'Kopi');

        await printBill(tester);

        expect(
          utf8.decode(rig.printer.written.single),
          contains('PT Melati Jaya\nOutlet Kuta\n'),
        );
      });

      testWidgets('prints without an outlet name it has never read', (
        tester,
      ) async {
        final http = RoutedHttp();
        catalog(http);
        final rig = printerRig();
        await pumpTill(tester, http, rig: rig);
        await tapProduct(tester, 'Kopi');

        await printBill(tester);

        final text = utf8.decode(rig.printer.written.single);
        expect(text, contains(l10n.billTitle));
        expect(text, contains('Rp 15.000'));
        expect(text, isNot(contains('Outlet')));
      });

      testWidgets('the phone sheet prints it from its More menu too', (
        tester,
      ) async {
        final http = RoutedHttp();
        catalog(http);
        final rig = printerRig();
        await pumpTill(tester, http, rig: rig, size: const Size(400, 800));
        await tapProduct(tester, 'Kopi');

        await tester.tap(find.text(l10n.tillCartTitle));
        await tester.pumpAndSettle();
        await printBill(tester);

        final text = utf8.decode(rig.printer.written.single);
        expect(text, contains(l10n.billTitle));
        expect(text, contains('Rp 15.000'));
      });

      testWidgets('a printer that fails says what the receipt says', (
        tester,
      ) async {
        final http = RoutedHttp();
        catalog(http);
        final rig = printerRig();
        await pumpTill(tester, http, rig: rig);
        await tapProduct(tester, 'Kopi');

        for (final MapEntry(key: (op, reason), :value)
            in printFailureSentences.entries) {
          rig.printer.failNext(op, PrinterException(reason));
          await printBill(tester);

          expect(find.textContaining(value), findsOneWidget, reason: '$reason');
          expect(find.text(l10n.billSent), findsNothing);
        }
      });

      // `plan/struk-kustom/KONTRAK.md`: a till that is offline from the moment it opens prints the
      // company's own slips, naming who each line is booked to, and the queued sale keeps the names.
      testWidgets(
        "the kept layout is on a held basket's bill, on the till's own "
        'and in the queued sale',
        (tester) async {
          final store = FakeTillCacheStore();
          final keptAt = DateTime(2027);
          await store.write(
            'comp_1',
            'out_1',
            TillCache(
              preferences: TillCachePart(
                value: const POSPreferences(
                  requireShift: false,
                  receiptLayouts: [
                    POSReceiptLayout(
                      outletIds: ['out_1'],
                      hidden: [POSReceiptPart.cashier],
                      rows: [
                        POSReceiptRow(
                          slot: POSReceiptSlot.item,
                          text: 'Terapis: {sales}',
                        ),
                        POSReceiptRow(
                          slot: POSReceiptSlot.bottom,
                          text: '{customer}: {note}',
                        ),
                      ],
                    ),
                  ],
                ),
                savedAt: keptAt,
              ),
              salesCommission: TillCachePart(value: true, savedAt: keptAt),
            ),
          );
          final rig = printerRig()..tillCacheStore = store;
          await rig.holdStore.writeAll([
            HeldOrder(
              id: 'h1',
              label: 'Meja 1',
              outletId: 'out_1',
              headerDiscount: 0,
              salesId: 's_1',
              salesName: 'Ani',
              customerId: 'c_1',
              customerName: 'Sri',
              customerMemo: 'kado',
              lines: [
                CartLine(
                  id: 'l1',
                  product: model.Product.fromJson(kopi),
                  qty: 1,
                ),
                CartLine(
                  id: 'l2',
                  product: model.Product.fromJson(jasa),
                  qty: 1,
                  salesId: 's_2',
                  salesName: 'Dewi',
                ),
              ],
              heldAt: '2026-09-21T01:00:00.000Z',
            ),
          ]);
          final http = RoutedHttp()
            ..fail(companyFeaturesPath)
            ..fail(receiptLogoPath)
            ..fail(contactsPath)
            ..fail('/api/v1/master/contacts/c_1')
            ..fail('/api/v1/pos/sales/checkout');
          // Every slip asks again for the logo it has not got.
          for (var slip = 0; slip < 3; slip++) {
            http.fail(receiptLogoPath);
          }
          catalog(http);
          await pumpTill(tester, http, rig: rig);

          void expectCustomized() {
            final text = utf8.decode(rig.printer.written.last);
            expect(text, contains('  Terapis: Ani\n'));
            expect(text, contains('  Terapis: Dewi\n'));
            expect(text, contains('Sri: kado\n'));
            expect(text, isNot(contains('Kasir: Budi')));
          }

          await tester.tap(find.byKey(const Key('held-button')));
          await tester.pumpAndSettle();
          await tester.tap(find.text(l10n.billPrint));
          await tester.pumpAndSettle();
          expect(rig.printer.written, hasLength(1));
          expectCustomized();

          await tester.tap(find.text(l10n.heldResume));
          await tester.pumpAndSettle();
          await printBill(tester);
          expect(rig.printer.written, hasLength(2));
          expectCustomized();

          await tester.tap(find.byKey(const Key('pay')));
          await tester.pumpAndSettle();
          await tester.tap(find.byKey(const Key('confirm-payment')));
          await tester.pumpAndSettle();
          final queued = (await rig.pendingSaleStore.readAll()).single;
          expect(queued.receipt.customerName, 'Sri');
          expect(queued.receipt.items.map((i) => i.sales?.name), [
            'Ani',
            'Dewi',
          ]);

          await tester.tap(find.text(l10n.receiptPrint));
          await tester.pumpAndSettle();
          expectCustomized();
          expect(
            utf8.decode(rig.printer.written.last),
            contains(
              'SEMENTARA - Kode '
              '${queued.clientRef.substring(queued.clientRef.length - 6)}\n',
            ),
          );
        },
      );

      testWidgets('without a printer it asks for one first, as the receipt '
          'does', (tester) async {
        final http = RoutedHttp();
        catalog(http);
        final rig = Rig(storedSession(signedIn));
        await pumpTill(tester, http, rig: rig);
        await tapProduct(tester, 'Kopi');

        await printBill(tester);

        expect(find.byType(PrinterPairingSheet), findsOneWidget);
        expect(rig.printer.written, isEmpty);
      });
    });

    testWidgets(
      'the salespeople read when the till opened can be picked when it '
      'opens again offline, and go with the sale',
      (tester) async {
        final store = FakeTillCacheStore();
        final online = RoutedHttp()
          ..fail(receiptLogoPath)
          ..respond(
            companyFeaturesPath,
            ok([
              {'feature_id': 'feat_sales_commission', 'is_active': true},
            ]),
          )
          ..respond(
            contactsPath,
            ok([
              {'id': 's_1', 'name': 'Ani', 'type': 'SALES'},
            ]),
          );
        catalog(online);
        await pumpTill(
          tester,
          online,
          rig: Rig(storedSession(signedIn))..tillCacheStore = store,
        );
        // Nobody opened the picker.
        expect(
          (await store.read('comp_1', 'out_1')).salesPeople?.value.single.name,
          'Ani',
        );
        await tester.pumpWidget(const SizedBox());

        final offline = RoutedHttp()
          ..fail(receiptLogoPath)
          ..fail(companyFeaturesPath)
          ..fail(contactsPath)
          ..fail(contactsPath)
          ..fail(contactsPath)
          ..fail('/api/v1/pos/sales/checkout');
        catalog(offline);
        final rig = Rig(storedSession(signedIn))..tillCacheStore = store;
        await pumpTill(tester, offline, rig: rig);
        await tapProduct(tester, 'Kopi');
        await tester.tap(find.byKey(const Key('transaction-detail-row')));
        await tester.pumpAndSettle();
        await tester.ensureVisible(find.byKey(const Key('sales-field')));
        await tester.tap(find.byKey(const Key('sales-field')));
        await tester.pumpAndSettle();
        await tester.tap(find.byKey(const ValueKey('sales-s_1')));
        await tester.pumpAndSettle();
        await tester.tap(find.text(l10n.tillDetailDone));
        await tester.pumpAndSettle();
        await tester.tap(find.byKey(const Key('pay')));
        await tester.pumpAndSettle();
        await tester.tap(find.byKey(const Key('confirm-payment')));
        await tester.pumpAndSettle();

        final queued = (await rig.pendingSaleStore.readAll()).single;
        expect(queued.payload.salesId, 's_1');
        expect(queued.receipt.items.single.sales?.name, 'Ani');
      },
    );

    testWidgets('starts empty, and says how to fill it', (tester) async {
      final http = RoutedHttp();
      catalog(http);

      await pumpTill(tester, http);

      expect(find.text('Keranjang kosong'), findsOneWidget);
      expect(line('Kopi'), findsNothing);
    });

    testWidgets('a tap on a product puts it in, with what it comes to', (
      tester,
    ) async {
      final http = RoutedHttp();
      catalog(http);
      await pumpTill(tester, http);

      await tapProduct(tester, 'Kopi');

      expect(line('Kopi'), findsOneWidget);
      expect(find.text('1 item'), findsOneWidget);
      expect(tester.widget<Text>(cartTotal).data, 'Rp 15.000');
      expect(find.text('Keranjang kosong'), findsNothing);
    });

    testWidgets('shows exclusive tax separately and adds it to the total', (
      tester,
    ) async {
      final http = RoutedHttp();
      catalog(
        http,
        products: [
          {
            ...kopi,
            'tax_id': 'tax_1',
            'tax': {'id': 'tax_1', 'name': 'PPN', 'rate': 11},
          },
        ],
      );
      await pumpTill(
        tester,
        http,
        preferences: const POSPreferences(
          requireShift: false,
          taxEnabled: true,
        ),
      );

      await tapProduct(tester, 'Kopi');

      expect(totalsSummary(tester), contains('${l10n.posTax} Rp 1.650'));
      expect(tester.widget<Text>(cartTotal).data, 'Rp 16.650');
    });

    testWidgets('keeps an inclusive product price as the amount due', (
      tester,
    ) async {
      final http = RoutedHttp();
      catalog(
        http,
        products: [
          {
            ...kopi,
            'tax_id': 'tax_1',
            'tax': {'id': 'tax_1', 'name': 'PPN', 'rate': 11},
          },
        ],
      );
      await pumpTill(
        tester,
        http,
        preferences: const POSPreferences(
          requireShift: false,
          taxEnabled: true,
          priceIncludesTax: true,
        ),
      );

      await tapProduct(tester, 'Kopi');

      expect(totalsSummary(tester), contains(l10n.posTax));
      expect(tester.widget<Text>(cartTotal).data, 'Rp 15.000');
    });

    testWidgets('the same product again is one more, on one line', (
      tester,
    ) async {
      final http = RoutedHttp();
      catalog(http);
      await pumpTill(tester, http);

      await tapProduct(tester, 'Kopi');
      await tapProduct(tester, 'Kopi');

      expect(line('Kopi'), findsOneWidget);
      expect(find.text('2 item'), findsOneWidget);
      expect(tester.widget<Text>(cartTotal).data, 'Rp 30.000');
    });

    testWidgets('plus and minus change the quantity, and stop at one', (
      tester,
    ) async {
      final http = RoutedHttp();
      catalog(http);
      await pumpTill(tester, http);
      await tapProduct(tester, 'Kopi');

      await tester.tap(find.byTooltip('Tambah jumlah Kopi'));
      await tester.pump();
      expect(find.text('2 item'), findsOneWidget);

      await tester.tap(find.byTooltip('Kurangi jumlah Kopi'));
      await tester.tap(find.byTooltip('Kurangi jumlah Kopi'));
      await tester.pump();
      // Removing a line is the delete button's job, not a side effect of minus.
      expect(find.text('1 item'), findsOneWidget);
    });

    testWidgets('a removed line goes, and Urungkan brings it back', (
      tester,
    ) async {
      final http = RoutedHttp();
      catalog(http);
      await pumpTill(tester, http);
      await tapProduct(tester, 'Kopi');
      await tapProduct(tester, 'Teh');

      await tester.tap(find.byTooltip('Hapus Kopi'));
      await tester.pump();
      await tester.pump(const Duration(milliseconds: 300));

      expect(line('Kopi'), findsNothing);
      expect(find.text('Kopi dihapus'), findsOneWidget);

      await tester.tap(find.text('Urungkan'));
      await tester.pumpAndSettle();

      expect(line('Kopi'), findsOneWidget);
      // Where it was: first.
      final kopiAt = tester.getTopLeft(line('Kopi')).dy;
      final tehAt = tester.getTopLeft(line('Teh')).dy;
      expect(kopiAt, lessThan(tehAt));
    });

    // The undo notice was a SnackBar at the bottom, which is where Pay is, and a SnackBar with
    // an action never left on its own in this framework version (measured: still on screen after
    // 12 s against a 4 s duration). Both are why it is an overlay at the top now.
    testWidgets('the undo notice stays clear of the Pay button', (
      tester,
    ) async {
      final http = RoutedHttp();
      catalog(http);
      await pumpTill(tester, http);
      // Two products, so removing one leaves the cart non-empty and Pay on screen: with an
      // empty cart there is no Pay button to compare against, which is how the first version
      // of this test failed.
      await tapProduct(tester, 'Kopi');
      await tapProduct(tester, 'Teh');

      await tester.tap(find.byTooltip('Hapus Kopi'));
      await tester.pump();
      await tester.pump(const Duration(milliseconds: 300));

      final notice = tester.getRect(find.text('Kopi dihapus'));
      final pay = tester.getRect(find.byKey(const Key('pay')));
      expect(
        notice.bottom,
        lessThan(pay.top),
        reason: 'the notice must not cover the button the till exists for',
      );
    });

    testWidgets('the undo notice goes away on its own', (tester) async {
      final http = RoutedHttp();
      catalog(http);
      await pumpTill(tester, http);
      await tapProduct(tester, 'Kopi');

      await tester.tap(find.byTooltip('Hapus Kopi'));
      await tester.pump();
      await tester.pump(const Duration(milliseconds: 300));
      expect(find.text('Kopi dihapus'), findsOneWidget);

      // Past its four seconds, in frames so the timer can run.
      for (var i = 0; i < 60; i++) {
        await tester.pump(const Duration(milliseconds: 100));
      }

      expect(find.text('Kopi dihapus'), findsNothing);
    });

    testWidgets('clearing asks first, and Batal keeps everything', (
      tester,
    ) async {
      final http = RoutedHttp();
      catalog(http);
      await pumpTill(tester, http);
      await tapProduct(tester, 'Kopi');

      await tester.tap(find.widgetWithText(TextButton, 'Kosongkan'));
      await tester.pumpAndSettle();
      expect(find.text('Kosongkan keranjang?'), findsOneWidget);

      await tester.tap(find.widgetWithText(TextButton, 'Batal'));
      await tester.pumpAndSettle();

      expect(line('Kopi'), findsOneWidget);
    });

    testWidgets('clearing empties it when confirmed', (tester) async {
      final http = RoutedHttp();
      catalog(http);
      await pumpTill(tester, http);
      await tapProduct(tester, 'Kopi');

      await tester.tap(find.widgetWithText(TextButton, 'Kosongkan'));
      await tester.pumpAndSettle();
      await tester.tap(
        find.descendant(
          of: find.byType(AlertDialog),
          matching: find.text('Kosongkan'),
        ),
      );
      await tester.pumpAndSettle();

      expect(find.text('Keranjang kosong'), findsOneWidget);
    });

    testWidgets('has nothing to clear while it is empty', (tester) async {
      final http = RoutedHttp();
      catalog(http);

      await pumpTill(tester, http);

      expect(find.widgetWithText(TextButton, 'Kosongkan'), findsNothing);
    });
  });

  group('the search field', () {
    testWidgets('Enter on an exact code rings the product up and clears it', (
      tester,
    ) async {
      final http = RoutedHttp();
      catalog(http);
      await pumpTill(tester, http);
      http.respond(byCodePath, codeOf(kopi));

      await tester.enterText(find.byType(TextField), 'KOPI-1');
      await tester.testTextInput.receiveAction(TextInputAction.done);
      await tester.pumpAndSettle();

      expect(line('Kopi'), findsOneWidget);
      expect(
        // The search field, the first one on the till.
        tester.widget<TextField>(find.byType(TextField).first).controller!.text,
        '',
      );
    });

    testWidgets('Enter on a partial name adds nothing, and says nothing', (
      tester,
    ) async {
      final http = RoutedHttp();
      catalog(http);
      await pumpTill(tester, http);
      http.respond(byCodePath, noSuchCode);
      http.respond(productsPath, page([kopi]));

      await tester.enterText(find.byType(TextField), 'KOP');
      await tester.testTextInput.receiveAction(TextInputAction.done);
      await tester.pumpAndSettle();

      expect(line('Kopi'), findsNothing);
      expect(find.text(l10n.scanUnknown('KOP')), findsNothing);
      expect(find.text('KOP'), findsOneWidget);
    });

    testWidgets('a lookup that fails says so, and adds nothing', (
      tester,
    ) async {
      final http = RoutedHttp();
      catalog(http);
      await pumpTill(tester, http);
      http.respond(byCodePath, refused(500, 'boom'));
      http.respond(productsPath, page([]));

      await tester.enterText(find.byType(TextField), 'KOPI-1');
      await tester.testTextInput.receiveAction(TextInputAction.done);
      await tester.pump(const Duration(milliseconds: 500));

      expect(find.text('boom'), findsOneWidget);
      expect(line('Kopi'), findsNothing);
      await tester.pumpAndSettle();
    });
  });

  group('a barcode scanner', () {
    var now = Duration.zero;
    Duration clock() => now;

    /// Types [code] one key at a time, [gap] apart, then Enter.
    Future<void> scan(WidgetTester tester, String code, Duration gap) async {
      for (final digit in code.split('')) {
        now += gap;
        await tester.pump(gap);
        await tester.sendKeyEvent(_digit[digit]!, character: digit);
      }
      now += gap;
      await tester.pump(gap);
      await tester.sendKeyEvent(LogicalKeyboardKey.enter);
      await tester.pump(const Duration(milliseconds: 500));
    }

    setUp(() => now = Duration.zero);

    testWidgets('rings a product up without touching any field', (
      tester,
    ) async {
      final http = RoutedHttp();
      catalog(http);
      await pumpTill(tester, http, clock: clock);
      http.respond(byCodePath, codeOf(kopi));

      await scan(tester, '8991234', const Duration(milliseconds: 8));

      expect(line('Kopi'), findsOneWidget);
      expect(find.text('1 item'), findsOneWidget);
      final asked = http.calls.lastWhere((c) => c.path.startsWith(byCodePath));
      expect(Uri.parse(asked.path).queryParameters, {'code': '8991234'});
    });

    testWidgets('a person typing at their own pace is not a scan', (
      tester,
    ) async {
      final http = RoutedHttp();
      catalog(http);
      await pumpTill(tester, http, clock: clock);
      final before = http.calls.length;

      await scan(tester, '8991234', const Duration(milliseconds: 300));

      expect(line('Kopi'), findsNothing);
      expect(http.calls.length, before);
    });

    testWidgets('an unknown code says so, since a scan is never habit', (
      tester,
    ) async {
      final http = RoutedHttp();
      catalog(http);
      await pumpTill(tester, http, clock: clock);
      http.respond(byCodePath, noSuchCode);

      await scan(tester, '8990000', const Duration(milliseconds: 8));

      expect(find.text(l10n.scanUnknown('8990000')), findsOneWidget);
      expect(find.text('Keranjang kosong'), findsOneWidget);
      await tester.pumpAndSettle(const Duration(seconds: 11));
    });

    testWidgets('a lookup that fails says so', (tester) async {
      final http = RoutedHttp();
      catalog(http);
      await pumpTill(tester, http, clock: clock);
      http.respond(byCodePath, refused(500, 'boom'));

      await scan(tester, '8991234', const Duration(milliseconds: 8));

      expect(find.text('boom'), findsOneWidget);
      await tester.pumpAndSettle();
    });

    testWidgets('two scans are two lookups, one after the other', (
      tester,
    ) async {
      final http = RoutedHttp();
      catalog(http);
      await pumpTill(tester, http, clock: clock);
      http.respond(byCodePath, codeOf(kopi));
      http.respond(byCodePath, codeOf(kopi));

      await scan(tester, '8991234', const Duration(milliseconds: 8));
      now += const Duration(seconds: 1);
      await scan(tester, '8991234', const Duration(milliseconds: 8));

      expect(find.text('2 item'), findsOneWidget);
    });

    testWidgets('a scan with the cursor in the search field rings up once', (
      tester,
    ) async {
      final http = RoutedHttp();
      catalog(http);
      await pumpTill(tester, http, clock: clock);
      await tester.tap(find.byType(TextField));
      await tester.pump();
      http.respond(byCodePath, codeOf(kopi));

      await scan(tester, '8991234', const Duration(milliseconds: 8));

      expect(find.text('1 item'), findsOneWidget);
      expect(http.count(byCodePath), 1);
    });

    testWidgets('typing in the search field is not a scan', (tester) async {
      final http = RoutedHttp();
      catalog(http);
      await pumpTill(tester, http, clock: clock);
      await tester.tap(find.byType(TextField));
      await tester.pump();
      final before = http.calls.length;

      await scan(tester, '8991234', const Duration(milliseconds: 150));

      expect(line('Kopi'), findsNothing);
      expect(http.calls.length, before);
    });

    testWidgets('does not add behind a dialog', (tester) async {
      final http = RoutedHttp();
      catalog(http);
      await pumpTill(tester, http, clock: clock);
      await tapProduct(tester, 'Teh');
      await tester.tap(find.widgetWithText(TextButton, 'Kosongkan'));
      await tester.pumpAndSettle();
      final before = http.calls.length;

      await scan(tester, '8991234', const Duration(milliseconds: 8));

      expect(http.calls.length, before);
      expect(find.text('1 item'), findsOneWidget);
    });

    testWidgets('logs barcode_scanned with found: true', (tester) async {
      final http = RoutedHttp();
      final rig = Rig(storedSession(signedIn));
      catalog(http);
      await pumpTill(tester, http, rig: rig, clock: clock);
      http.respond(byCodePath, codeOf(kopi));

      await scan(tester, '8991234', const Duration(milliseconds: 8));

      // A found scan also rings the product up, which logs its own event
      // (`cart_controller_test.dart`) — this only checks the scan's own.
      final scanned = rig.analytics.logged.where(
        (e) => e.$1 == 'tenant_barcode_scanned',
      );
      expect(scanned.single.$2, {'found': true});
    });

    testWidgets('logs barcode_scanned with found: false for an unknown code', (
      tester,
    ) async {
      final http = RoutedHttp();
      final rig = Rig(storedSession(signedIn));
      catalog(http);
      await pumpTill(tester, http, rig: rig, clock: clock);
      http.respond(byCodePath, noSuchCode);

      await scan(tester, '8990000', const Duration(milliseconds: 8));

      expect(rig.analytics.logged.single.$2, {'found': false});
      await tester.pumpAndSettle(const Duration(seconds: 11));
    });

    testWidgets('does not log for the search field\'s own Enter', (
      tester,
    ) async {
      final http = RoutedHttp();
      final rig = Rig(storedSession(signedIn));
      catalog(http);
      await pumpTill(tester, http, rig: rig);
      http.respond(byCodePath, codeOf(kopi));

      await tester.enterText(find.byType(TextField), '8991234');
      await tester.testTextInput.receiveAction(TextInputAction.done);
      await tester.pumpAndSettle();

      // Rings the product up (`item_added_to_cart`) but is not a scan.
      expect(
        rig.analytics.logged.where((e) => e.$1 == 'tenant_barcode_scanned'),
        isEmpty,
      );
    });
  });
  group('who is selling', () {
    testWidgets('spends no row on the cashier\'s name', (tester) async {
      final http = RoutedHttp();
      catalog(http);

      await pumpTill(tester, http);

      // Owner decision 2026-12-14: the name took a whole row above the search field. It is
      // in the Menu, beside the cashier's photo; with nothing else to say the strip is gone.
      expect(find.textContaining('Budi'), findsNothing);
      expect(tester.getSize(find.byType(StatusStrip)).height, 0);
    });

    testWidgets('does not put the shift number on the strip', (tester) async {
      final http = RoutedHttp();
      catalog(http);

      await pumpTill(tester, http);

      // Owner decision 2026-09-20: the shift number is a variable that changes every shift, and
      // it sat directly above the product search where the cashier reads and types all day. It
      // crowded the strip without answering a question anyone asks mid-sale. The shift is still
      // named where it is the subject: the Menu, and the shift gate's own panels.
      expect(find.text('Shift SH-0001'), findsNothing);
      expect(find.textContaining('SH-0001'), findsNothing);
    });
  });

  // C5: the way out of the till. The payment screen has its own tests; this is the join
  // between them, and the one thing the till owns: when the basket may be emptied.
  group('paying', () {
    const checkoutPath = '/api/v1/pos/sales/checkout';

    TransportResponse saleBody() => ok({
      'id': 'x1',
      'number': 'POS-0001',
      'shift_id': 's1',
      'outlet_id': 'out_1',
      'cashier_id': 'user_1',
      'transaction_date': '2026-09-20',
      'subtotal': 15000,
      'discount_amount': 0,
      'tax_amount': 0,
      'grand_total': 15000,
      'tendered_amount': 15000,
      'change_amount': 0,
      'status': 'POSTED',
      'created_at': '2026-09-20T03:00:00Z',
    });

    testWidgets('there is no Pay button until there is something to pay for', (
      tester,
    ) async {
      final http = RoutedHttp();
      catalog(http);

      await pumpTill(tester, http);

      // An empty cart has nothing to sell, so the button is absent rather than disabled
      // (R-26: a control that never does anything is not shipped).
      expect(find.byKey(const Key('pay')), findsNothing);
    });

    testWidgets('Pay opens the payment screen for what is in the cart', (
      tester,
    ) async {
      final http = RoutedHttp();
      catalog(http);
      await pumpTill(tester, http);
      await tapProduct(tester, 'Kopi');

      await tester.tap(find.byKey(const Key('pay')));
      await tester.pumpAndSettle();

      expect(find.byType(PaymentScreen), findsOneWidget);
      // The total it is asking for is the cart's, not something it worked out itself.
      expect(find.byKey(const Key('grand-total')), findsOneWidget);
    });

    testWidgets('uses the taxed cart total as the amount due', (tester) async {
      final http = RoutedHttp();
      catalog(
        http,
        products: [
          {
            ...kopi,
            'tax_id': 'tax_1',
            'tax': {'id': 'tax_1', 'name': 'PPN', 'rate': 11},
          },
        ],
      );
      await pumpTill(
        tester,
        http,
        preferences: const POSPreferences(
          requireShift: false,
          taxEnabled: true,
        ),
      );
      await tapProduct(tester, 'Kopi');

      await tester.tap(find.byKey(const Key('pay')));
      await tester.pumpAndSettle();

      final grandTotal = find.descendant(
        of: find.byKey(const Key('grand-total')),
        matching: find.byType(Text),
      );
      expect(tester.widget<Text>(grandTotal).data, 'Rp 16.650');
    });

    testWidgets('a recorded sale shows the change and empties the basket', (
      tester,
    ) async {
      final http = RoutedHttp();
      catalog(http);
      http.respond(checkoutPath, saleBody());
      await pumpTill(tester, http);
      await tapProduct(tester, 'Kopi');

      await tester.tap(find.byKey(const Key('pay')));
      await tester.pumpAndSettle();
      await tester.tap(find.byKey(const Key('confirm-payment')));
      await tester.pumpAndSettle();

      // The cashier gets the change screen, with the sale's own number on it.
      expect(find.byType(DoneScreen), findsOneWidget);
      expect(find.text('POS-0001'), findsOneWidget);

      // And the basket is empty behind it — checked after dismissing, because the till is
      // behind the change screen and its texts are not on the screen yet.
      await tester.tap(find.text('Transaksi Baru'));
      await tester.pumpAndSettle();
      expect(find.byType(DoneScreen), findsNothing);
      expect(find.text('Keranjang kosong'), findsOneWidget);
    });

    testWidgets(
      'a refused sale keeps the basket and stays on the payment screen',
      (tester) async {
        final http = RoutedHttp();
        catalog(http);
        http.respond(
          checkoutPath,
          refused(422, 'Akun TRANSFER belum dipetakan'),
        );
        await pumpTill(tester, http);
        await tapProduct(tester, 'Kopi');

        await tester.tap(find.byKey(const Key('pay')));
        await tester.pumpAndSettle();
        await tester.tap(find.byKey(const Key('confirm-payment')));
        await tester.pumpAndSettle();

        // Nothing was recorded, so nothing may be thrown away: the cashier still has a
        // customer in front of them and the goods are still theirs to sell.
        expect(find.byType(DoneScreen), findsNothing);
        expect(find.byType(PaymentScreen), findsOneWidget);
        expect(find.text('Akun TRANSFER belum dipetakan'), findsOneWidget);
      },
    );

    testWidgets(
      'a sale nobody can confirm goes to the change screen and is queued',
      (tester) async {
        final http = RoutedHttp();
        catalog(http);
        http.fail(checkoutPath);
        await pumpTill(tester, http);
        await tapProduct(tester, 'Kopi');

        await tester.tap(find.byKey(const Key('pay')));
        await tester.pumpAndSettle();
        await tester.tap(find.byKey(const Key('confirm-payment')));
        await tester.pumpAndSettle();

        // The sale was written down **before** the send (`security.md` §5), so the customer is
        // served and the queue sends it later. D-Q2 replaced F33 here: the cashier is no longer
        // held on the payment form, because the sale is not lost either way.
        expect(find.byType(DoneScreen), findsOneWidget);
        // No transaction number: only the server issues one (D-Q3).
        expect(find.text('POS-0001'), findsNothing);
        expect(find.text('SEMENTARA'), findsOneWidget);
        expect(find.byKey(const Key('done-not-sent')), findsOneWidget);

        // The goods have left the shop, so the basket is cleared — exactly as for a recorded
        // sale, and after `_hold.paid()` so the held basket is not left behind to be sold twice.
        await tester.tap(find.text('Transaksi Baru'));
        await tester.pumpAndSettle();
        expect(find.byType(DoneScreen), findsNothing);
        expect(find.text('Keranjang kosong'), findsOneWidget);
      },
    );

    testWidgets('keeps tax in checkout and the queued receipt', (tester) async {
      final http = RoutedHttp();
      catalog(
        http,
        products: [
          {
            ...kopi,
            'tax_id': 'tax_1',
            'tax': {'id': 'tax_1', 'name': 'PPN', 'rate': 11},
          },
        ],
      );
      http.fail(checkoutPath);
      final rig = Rig(storedSession(signedIn));
      await pumpTill(
        tester,
        http,
        rig: rig,
        preferences: const POSPreferences(
          requireShift: false,
          taxEnabled: true,
        ),
      );
      await tapProduct(tester, 'Kopi');

      await tester.tap(find.byKey(const Key('pay')));
      await tester.pumpAndSettle();
      await tester.tap(find.byKey(const Key('confirm-payment')));
      await tester.pumpAndSettle();

      final request =
          jsonDecode(lastCheckout(http).body!) as Map<String, dynamic>;
      final requestItem =
          (request['items'] as List<dynamic>).single as Map<String, dynamic>;
      final queued = (await rig.pendingSaleStore.readAll()).single;
      expect(requestItem['tax_id'], 'tax_1');
      expect(queued.payload.items.single.taxId, 'tax_1');
      expect(queued.receipt.taxAmount, 1650);
      expect(queued.receipt.grandTotal, 16650);
      expect(queued.receipt.items.single.lineTax, 1650);
    });

    // The outlet's name the tablet kept from a receipt goes onto the temporary receipt of a sale
    // that could not be sent, as onto the bill: it is printed offline, with no request.
    testWidgets('a queued sale keeps the outlet name the tablet knows', (
      tester,
    ) async {
      final http = RoutedHttp();
      catalog(http);
      http.fail(checkoutPath);
      final rig = Rig(storedSession(signedIn));
      await saveOutletName(rig.store, 'out_1', 'Outlet Kuta');
      await pumpTill(tester, http, rig: rig);
      await tapProduct(tester, 'Kopi');

      await tester.tap(find.byKey(const Key('pay')));
      await tester.pumpAndSettle();
      await tester.tap(find.byKey(const Key('confirm-payment')));
      await tester.pumpAndSettle();

      final queued = (await rig.pendingSaleStore.readAll()).single;
      expect(queued.receipt.outletName, 'Outlet Kuta');
    });

    testWidgets(
      'the checkout carries the shift, the outlet and one client_ref',
      (tester) async {
        final http = RoutedHttp();
        catalog(http);
        http.respond(checkoutPath, saleBody());
        await pumpTill(tester, http);
        await tapProduct(tester, 'Kopi');

        await tester.tap(find.byKey(const Key('pay')));
        await tester.pumpAndSettle();
        await tester.tap(find.byKey(const Key('confirm-payment')));
        await tester.pumpAndSettle();

        final sent =
            jsonDecode(lastCheckout(http).body!) as Map<String, dynamic>;
        expect(sent['shift_id'], 's1');
        expect(sent['outlet_id'], 'out_1');
        expect(sent['transaction_date'], isA<String>());
        // The idempotency key, without which a retry after a lost answer would charge twice
        // (`plan/ui/README.md` §4.3).
        expect(sent['client_ref'], isA<String>());
        expect(sent['payments'], hasLength(1));
        expect(sent['items'], hasLength(1));
      },
    );

    testWidgets('a percent bill discount lowers the amount due', (
      tester,
    ) async {
      final http = RoutedHttp();
      catalog(http);
      await pumpTill(tester, http);
      await tapProduct(tester, 'Kopi');
      await enterBillDiscount(tester, '10', percent: true);

      await tester.tap(find.byKey(const Key('pay')));
      await tester.pumpAndSettle();

      final grandTotal = find.descendant(
        of: find.byKey(const Key('grand-total')),
        matching: find.byType(Text),
      );
      expect(tester.widget<Text>(grandTotal).data, 'Rp 13.500');
    });

    testWidgets('the checkout carries the percent and no amount, and the line '
        'note', (tester) async {
      final http = RoutedHttp();
      catalog(http);
      http.respond(checkoutPath, saleBody());
      await pumpTill(tester, http);
      await tapProduct(tester, 'Kopi');
      await tester.tap(find.byTooltip('Catatan untuk Kopi'));
      await tester.pumpAndSettle();
      await tester.enterText(
        find.byKey(const Key('line-note-field')),
        'tanpa gula',
      );
      await tester.tap(find.byKey(const Key('line-note-save')));
      await tester.pumpAndSettle();
      await enterBillDiscount(tester, '10', percent: true);

      await tester.tap(find.byKey(const Key('pay')));
      await tester.pumpAndSettle();
      await tester.tap(find.byKey(const Key('confirm-payment')));
      await tester.pumpAndSettle();

      final sent = jsonDecode(lastCheckout(http).body!) as Map<String, dynamic>;
      expect(sent['discount_percent'], 10);
      expect(sent.containsKey('discount_amount'), isFalse);
      expect((sent['items'] as List).single['note'], 'tanpa gula');
    });
  });

  group('splitting the bill', () {
    const checkoutPath = '/api/v1/pos/sales/checkout';

    TransportResponse saleBody({String? queue, num total = 15000}) => ok({
      'id': 'x1',
      'number': 'POS-0001',
      'shift_id': 's1',
      'outlet_id': 'out_1',
      'cashier_id': 'user_1',
      'transaction_date': '2026-09-20',
      'subtotal': total,
      'discount_amount': 0,
      'tax_amount': 0,
      'grand_total': total,
      'tendered_amount': total,
      'change_amount': 0,
      'status': 'POSTED',
      'created_at': '2026-09-20T03:00:00Z',
      'queue_number': queue,
    });

    final splitButton = find.byKey(const Key('split-bill'));

    Map<String, dynamic> lastSent(RoutedHttp http) =>
        jsonDecode(lastCheckout(http).body!) as Map<String, dynamic>;

    /// Two Kopi (15.000 each) and one Teh (8.000) on the till.
    Future<void> fill(WidgetTester tester) async {
      await tapProduct(tester, 'Kopi');
      await tapProduct(tester, 'Kopi');
      await tapProduct(tester, 'Teh');
    }

    Future<void> pickOne(WidgetTester tester, String name) async {
      await tester.tap(find.byTooltip(l10n.tillSplitBillIncrease(name)));
      await tester.pump();
    }

    /// Opens the sheet, takes one [name] and pays that part.
    Future<void> payOne(WidgetTester tester, String name) async {
      await openCartMore(tester);
      await tester.tap(splitButton);
      await tester.pumpAndSettle();
      await pickOne(tester, name);
      await tester.tap(find.byKey(const Key('split-pay')));
      await tester.pumpAndSettle();
    }

    Future<void> confirm(WidgetTester tester) async {
      await tester.tap(find.byKey(const Key('confirm-payment')));
      await tester.pumpAndSettle();
    }

    Text totalOf(WidgetTester tester) => tester.widget<Text>(cartTotal);

    testWidgets('is offered from two pieces on, not for one', (tester) async {
      final http = RoutedHttp();
      catalog(http);
      await pumpTill(tester, http);
      await tapProduct(tester, 'Kopi');

      await openCartMore(tester);
      expect(splitButton, findsNothing);
      await tester.tapAt(Offset.zero);
      await tester.pumpAndSettle();

      await tapProduct(tester, 'Kopi');
      await openCartMore(tester);
      expect(splitButton, findsOneWidget);
      expect(find.text('Pecah Nota'), findsOneWidget);
    });

    testWidgets('pays only the picked lines, with the part total due', (
      tester,
    ) async {
      final http = RoutedHttp();
      catalog(http);
      http.respond(checkoutPath, saleBody());
      await pumpTill(tester, http);
      await fill(tester);

      await payOne(tester, 'Kopi');

      expect(find.byType(PaymentScreen), findsOneWidget);
      final due = find.descendant(
        of: find.byKey(const Key('grand-total')),
        matching: find.byType(Text),
      );
      expect(tester.widget<Text>(due).data, 'Rp 15.000');

      await confirm(tester);

      final items = lastSent(http)['items'] as List<dynamic>;
      expect(items, hasLength(1));
      expect((items.single as Map<String, dynamic>)['quantity'], 1);
      expect((items.single as Map<String, dynamic>)['product_id'], 'a');
    });

    testWidgets('keeps the rest in the cart and says to continue with it', (
      tester,
    ) async {
      final http = RoutedHttp();
      catalog(http);
      http.respond(checkoutPath, saleBody());
      await pumpTill(tester, http);
      await fill(tester);

      await payOne(tester, 'Kopi');
      await confirm(tester);

      expect(find.byType(DoneScreen), findsOneWidget);
      expect(find.text('Transaksi Baru'), findsNothing);
      await tester.tap(find.text('Lanjut ke sisa nota'));
      await tester.pumpAndSettle();

      expect(find.byType(DoneScreen), findsNothing);
      expect(find.text('Keranjang kosong'), findsNothing);
      expect(line('Kopi'), findsOneWidget);
      expect(line('Teh'), findsOneWidget);
      expect(totalOf(tester).data, 'Rp 23.000');
    });

    testWidgets('a flat bill discount goes to the part by value, and the rest '
        'keeps what is left', (tester) async {
      final http = RoutedHttp();
      catalog(http);
      http.respond(checkoutPath, saleBody());
      await pumpTill(tester, http);
      await fill(tester);
      await enterBillDiscount(tester, '3800');

      await payOne(tester, 'Kopi');
      final due = find.descendant(
        of: find.byKey(const Key('grand-total')),
        matching: find.byType(Text),
      );
      expect(tester.widget<Text>(due).data, 'Rp 13.500');
      await confirm(tester);

      expect(lastSent(http)['discount_amount'], 1500);
      await tester.tap(find.text('Lanjut ke sisa nota'));
      await tester.pumpAndSettle();
      // 23.000 less what is left of the discount, 3.800 - 1.500.
      expect(totalOf(tester).data, 'Rp 20.700');
    });

    testWidgets('a percent bill discount goes to the part as the same '
        'percent, and stays on the rest', (tester) async {
      final http = RoutedHttp();
      catalog(http);
      http.respond(checkoutPath, saleBody());
      await pumpTill(tester, http);
      await fill(tester);
      await enterBillDiscount(tester, '10', percent: true);

      await payOne(tester, 'Kopi');
      await confirm(tester);

      expect(lastSent(http)['discount_percent'], 10);
      expect(lastSent(http).containsKey('discount_amount'), isFalse);
      await tester.tap(find.text('Lanjut ke sisa nota'));
      await tester.pumpAndSettle();
      expect(totalOf(tester).data, 'Rp 20.700');
    });

    testWidgets('the queue number the server gave the first part goes with '
        'the next', (tester) async {
      final http = RoutedHttp();
      catalog(http);
      http.respond(checkoutPath, saleBody(queue: 'A7'));
      http.respond(checkoutPath, saleBody(total: 23000));
      await pumpTill(tester, http);
      await fill(tester);

      await payOne(tester, 'Kopi');
      await confirm(tester);
      expect(lastSent(http).containsKey('queue_number'), isFalse);
      await tester.tap(find.text('Lanjut ke sisa nota'));
      await tester.pumpAndSettle();

      await tester.tap(find.byKey(const Key('pay')));
      await tester.pumpAndSettle();
      await confirm(tester);

      expect(lastSent(http)['queue_number'], 'A7');
      // The remaining lines were the whole second sale.
      expect(lastSent(http)['items'], hasLength(2));
    });

    testWidgets('a part that could not be sent is queued, and the rest stays', (
      tester,
    ) async {
      final http = RoutedHttp();
      catalog(http);
      http.fail(checkoutPath);
      final rig = Rig(storedSession(signedIn));
      await pumpTill(tester, http, rig: rig);
      await fill(tester);

      await payOne(tester, 'Kopi');
      await confirm(tester);

      expect(find.byKey(const Key('done-not-sent')), findsOneWidget);
      expect(find.text('Lanjut ke sisa nota'), findsOneWidget);
      final queued = (await rig.pendingSaleStore.readAll()).single;
      expect(queued.payload.items, hasLength(1));
      await tester.tap(find.text('Lanjut ke sisa nota'));
      await tester.pumpAndSettle();
      expect(totalOf(tester).data, 'Rp 23.000');
    });

    testWidgets('two identical parts are two sales, even when the first was '
        'only queued', (tester) async {
      final http = RoutedHttp();
      catalog(http);
      http.fail(checkoutPath);
      http.respond(checkoutPath, saleBody());
      await pumpTill(tester, http);
      await tapProduct(tester, 'Kopi');
      await tapProduct(tester, 'Kopi');

      await payOne(tester, 'Kopi');
      await confirm(tester);
      final firstRef = lastSent(http)['client_ref'];
      await tester.tap(find.text('Lanjut ke sisa nota'));
      await tester.pumpAndSettle();
      await tester.tap(find.byKey(const Key('pay')));
      await tester.pumpAndSettle();
      await confirm(tester);

      expect(lastSent(http)['client_ref'], isNot(firstRef));
    });

    testWidgets('cancelling the payment leaves the cart as it was', (
      tester,
    ) async {
      final http = RoutedHttp();
      catalog(http);
      await pumpTill(tester, http);
      await fill(tester);

      await payOne(tester, 'Kopi');
      await tester.tap(find.byTooltip(l10n.commonCancel));
      await tester.pumpAndSettle();

      expect(find.byType(PaymentScreen), findsNothing);
      expect(find.byType(DoneScreen), findsNothing);
      expect(totalOf(tester).data, 'Rp 38.000');
    });

    testWidgets('a whole-bill payment still says new sale and empties the '
        'cart', (tester) async {
      final http = RoutedHttp();
      catalog(http);
      http.respond(checkoutPath, saleBody());
      await pumpTill(tester, http);
      await fill(tester);

      await tester.tap(find.byKey(const Key('pay')));
      await tester.pumpAndSettle();
      await confirm(tester);

      expect(find.text('Lanjut ke sisa nota'), findsNothing);
      await tester.tap(find.text('Transaksi Baru'));
      await tester.pumpAndSettle();
      expect(find.text('Keranjang kosong'), findsOneWidget);
    });

    group('from a resumed held basket', () {
      final kopiModel = model.Product(
        id: 'a',
        name: 'Kopi',
        unitId: 'unit_1',
        sellPrice: 15000,
        type: model.ProductType.inventory,
      );

      Future<Rig> resumed(WidgetTester tester, RoutedHttp http) async {
        catalog(http);
        final rig = Rig(storedSession(signedIn));
        await rig.holdStore.writeAll([
          HeldOrder(
            id: 'h1',
            label: 'Meja 1',
            outletId: 'out_1',
            headerDiscount: 0,
            lines: [CartLine(id: 'line_h1', product: kopiModel, qty: 3)],
            heldAt: '2026-09-21T03:00:00.000Z',
          ),
        ]);
        await pumpTill(tester, http, rig: rig);
        await tester.tap(find.byKey(const Key('held-button')));
        await tester.pumpAndSettle();
        await tester.tap(find.text(l10n.heldResume));
        await tester.pumpAndSettle();
        return rig;
      }

      testWidgets('is rewritten with what is left, not dropped', (
        tester,
      ) async {
        final http = RoutedHttp();
        http.respond(checkoutPath, saleBody());
        final rig = await resumed(tester, http);

        await payOne(tester, 'Kopi');
        await confirm(tester);

        final stored = await rig.holdStore.readAll();
        expect(stored, hasLength(1));
        expect(stored.single.id, 'h1');
        expect(stored.single.label, 'Meja 1');
        expect(stored.single.lines.single.qty, 2);
      });

      testWidgets('is dropped once the rest is paid whole', (tester) async {
        final http = RoutedHttp();
        http.respond(checkoutPath, saleBody());
        http.respond(checkoutPath, saleBody(total: 30000));
        final rig = await resumed(tester, http);

        await payOne(tester, 'Kopi');
        await confirm(tester);
        await tester.tap(find.text('Lanjut ke sisa nota'));
        await tester.pumpAndSettle();
        await tester.tap(find.byKey(const Key('pay')));
        await tester.pumpAndSettle();
        await confirm(tester);

        expect(await rig.holdStore.readAll(), isEmpty);
      });
    });
  });

  group('on a wide screen', () {
    testWidgets('the catalogue and the cart are side by side', (tester) async {
      final http = RoutedHttp();
      catalog(http);

      await pumpTill(tester, http);

      expect(card('Kopi'), findsOneWidget);
      expect(find.text('Keranjang kosong'), findsOneWidget);
      expect(
        tester.getTopLeft(find.text('Keranjang kosong')).dx,
        greaterThan(tester.getTopLeft(card('Kopi')).dx),
      );
    });
  });

  group('on a narrow screen', () {
    const narrow = Size(600, 960);

    testWidgets('the cart is a bar with the total, and no second column', (
      tester,
    ) async {
      final http = RoutedHttp();
      catalog(http);
      await pumpTill(tester, http, size: narrow);

      expect(find.text('Keranjang kosong'), findsNothing);
      expect(find.text('0 item'), findsOneWidget);

      await tapProduct(tester, 'Kopi');

      expect(find.text('1 item'), findsOneWidget);
      expect(find.text('Rp 15.000'), findsNWidgets(2)); // the card and the bar
    });

    // Review 2: the bar is what the cashier reads before Pay on a phone; it has to be what Pay
    // will ask for, after transaction promotions and the bill discount.
    testWidgets('the bar shows the amount due, after the bill discount', (
      tester,
    ) async {
      final http = RoutedHttp();
      catalog(http);
      await pumpTill(tester, http, size: narrow);
      await tapProduct(tester, 'Kopi');
      await tester.tap(find.text('Keranjang'));
      await tester.pumpAndSettle();
      await enterBillDiscount(tester, '1500');
      final due = tester.widget<Text>(cartTotal).data;
      Navigator.of(tester.element(find.byType(CartPane))).pop();
      await tester.pumpAndSettle();

      expect(due, 'Rp 13.500');
      expect(find.text('Rp 13.500'), findsOneWidget);
    });

    testWidgets(
      'the bar opens the whole cart, and it can be worked from there',
      (tester) async {
        final http = RoutedHttp();
        catalog(http);
        await pumpTill(tester, http, size: narrow);
        await tapProduct(tester, 'Kopi');

        await tester.tap(find.text('Keranjang'));
        await tester.pumpAndSettle();
        expect(line('Kopi'), findsOneWidget);

        await tester.tap(find.byTooltip('Tambah jumlah Kopi'));
        await tester.pump();
        expect(tester.widget<Text>(cartTotal).data, 'Rp 30.000');
      },
    );

    testWidgets('holding from the cart sheet closes the sheet: the basket is '
        'parked, and what is left to look at is the catalogue', (tester) async {
      final http = RoutedHttp();
      catalog(http);
      final rig = Rig(storedSession(signedIn));
      await pumpTill(tester, http, rig: rig, size: narrow);
      await tapProduct(tester, 'Kopi');
      await tester.tap(find.text('Keranjang'));
      await tester.pumpAndSettle();

      await tester.tap(find.byKey(const Key('hold')));
      await tester.pumpAndSettle();
      await tester.tap(find.byKey(const Key('hold-confirm')));
      await tester.pumpAndSettle(const Duration(seconds: 10));

      expect(await rig.holdStore.readAll(), hasLength(1));
      expect(find.byType(CartPane), findsNothing);
    });
  });

  group('what is rebuilt', () {
    testWidgets('adding to the cart does not rebuild the catalogue', (
      tester,
    ) async {
      final http = RoutedHttp();
      catalog(http);
      await pumpTill(tester, http);
      final rebuilt = <String>[];
      final previous = debugOnRebuildDirtyWidget;
      debugOnRebuildDirtyWidget = (element, builtOnce) =>
          rebuilt.add(element.widget.runtimeType.toString());
      addTearDown(() => debugOnRebuildDirtyWidget = previous);

      await tapProduct(tester, 'Kopi');
      await tapProduct(tester, 'Teh');

      // The grid is the expensive part of the screen, and a tap in it is the most frequent
      // thing a cashier does: it must not redraw every card for a line added to the cart.
      expect(rebuilt, isNot(contains('ProductCard')));
      expect(rebuilt, contains('CartLineTile'));
    });
  });

  group('the layout', () {
    testWidgets('has controls big enough to hit', (tester) async {
      final http = RoutedHttp();
      catalog(http);
      await pumpTill(tester, http);
      await tapProduct(tester, 'Kopi');

      for (final label in [
        'Tambah jumlah Kopi',
        'Kurangi jumlah Kopi',
        'Hapus Kopi',
      ]) {
        expect(
          tester.getSize(find.byTooltip(label)).shortestSide,
          greaterThanOrEqualTo(PnTouch.min),
          reason: label,
        );
      }
      expect(
        tester.getSize(card('Kopi')).height,
        greaterThanOrEqualTo(PnTouch.min),
      );
    });

    const shapes = {
      '360 dp phone': Size(360, 800),
      '600 dp tablet': Size(600, 960),
      '800 dp tablet, portrait': Size(800, 1280),
      '1024 dp tablet': Size(1024, 768),
      '1280 dp tablet, landscape': Size(1280, 800),
    };
    for (final MapEntry(key: name, value: size) in shapes.entries) {
      for (final scale in [1.0, 1.3]) {
        for (final brightness in Brightness.values) {
          testWidgets(
            'fits a $name at text ${scale}x in the ${brightness.name} theme, with a full cart',
            (tester) async {
              final rig = Rig(storedSession(signedIn));
              await rig.theme.select(
                brightness == Brightness.dark
                    ? ThemeMode.dark
                    : ThemeMode.light,
              );
              final http = RoutedHttp();
              catalog(http);
              await pumpTill(
                tester,
                http,
                rig: rig,
                size: size,
                textScale: scale,
              );
              await tapProduct(tester, 'Kopi');
              await tapProduct(tester, 'Teh');
              await tapProduct(tester, 'Jasa antar');
              await tester.pumpAndSettle();

              expect(tester.takeException(), isNull);

              if (size.width < 840) {
                await tester.tap(find.text('Keranjang'));
                await tester.pumpAndSettle();
                expect(tester.takeException(), isNull);
                expect(line('Kopi'), findsOneWidget);
              }
            },
          );
        }
      }
    }
  });

  group('holding a basket', () {
    testWidgets('there is no Hold button until there is something to hold', (
      tester,
    ) async {
      final http = RoutedHttp();
      catalog(http);

      await pumpTill(tester, http);

      expect(find.byKey(const Key('hold')), findsNothing);

      await tapProduct(tester, 'Kopi');
      expect(find.byKey(const Key('hold')), findsOneWidget);
    });

    testWidgets('asks for the name without raising the keyboard', (
      tester,
    ) async {
      final http = RoutedHttp();
      catalog(http);
      await pumpTill(tester, http);
      await tapProduct(tester, 'Kopi');

      await tester.tap(find.byKey(const Key('hold')));
      await tester.pumpAndSettle();

      expect(find.byKey(const Key('hold-name')), findsOneWidget);
      expect(tester.testTextInput.isVisible, isFalse);
    });

    testWidgets('asks for a name, parks the basket under it, and clears the '
        'till for the next customer', (tester) async {
      final http = RoutedHttp();
      catalog(http);
      final rig = Rig(storedSession(signedIn));
      await pumpTill(tester, http, rig: rig);
      await tapProduct(tester, 'Kopi');
      await tapProduct(tester, 'Kopi');

      await tester.tap(find.byKey(const Key('hold')));
      await tester.pumpAndSettle();
      await tester.enterText(find.byKey(const Key('hold-name')), 'Meja 4');
      await tester.tap(find.byKey(const Key('hold-confirm')));
      await tester.pumpAndSettle(const Duration(seconds: 10));

      final held = (await rig.holdStore.readAll()).single;
      expect(held.label, 'Meja 4');
      expect(held.lines.single.qty, 2);
      expect(line('Kopi'), findsNothing);
      expect(find.byKey(const Key('hold')), findsNothing);
    });
  });

  group('the held baskets', () {
    final kopiModel = model.Product(
      id: 'a',
      name: 'Kopi',
      unitId: 'unit_1',
      sellPrice: 15000,
      type: model.ProductType.inventory,
      taxId: 'tax_1',
      tax: const model.ProductTax(id: 'tax_1', rate: 11),
    );

    HeldOrder held(
      String id,
      String label, {
      num qty = 2,
      String heldAt = '2026-09-21T03:00:00.000Z',
    }) => HeldOrder(
      id: id,
      label: label,
      outletId: 'out_1',
      headerDiscount: 0,
      lines: [CartLine(id: 'line_$id', product: kopiModel, qty: qty)],
      heldAt: heldAt,
    );

    Future<Rig> pumpHeld(
      WidgetTester tester, {
      List<HeldOrder> seed = const [],
      Size size = const Size(1280, 800),
      POSPreferences? preferences,
    }) async {
      final http = RoutedHttp();
      catalog(http);
      final rig = Rig(storedSession(signedIn));
      await rig.holdStore.writeAll(seed);
      await pumpTill(
        tester,
        http,
        rig: rig,
        size: size,
        preferences: preferences,
      );
      return rig;
    }

    final heldButton = find.byKey(const Key('held-button'));

    // `pos-held-orders-dialog.tsx`: the kitchen should not wait for the basket to be resumed.
    testWidgets(
      'a held basket prints its category ticket without being resumed',
      (tester) async {
        final http = RoutedHttp();
        catalog(http);
        final rig = Rig({
          ...storedSession(signedIn),
          printerKey: jsonEncode({'address': 'AA:BB', 'name': 'Dapur'}),
        });
        await rig.holdStore.writeAll([held('a', 'Meja 1')]);
        await pumpTill(tester, http, rig: rig);

        await tester.tap(heldButton);
        await tester.pumpAndSettle();
        await tester.tap(
          find.text(l10n.posPrintCategoryTicket(l10n.posUncategorized)),
        );
        await tester.pumpAndSettle();

        final text = String.fromCharCodes(rig.printer.written.single);
        expect(text, contains('Kopi'));
        expect(text, contains('x2'));
        expect((await rig.holdStore.readAll()).single.label, 'Meja 1');
        expect(find.text(l10n.heldTitle), findsOneWidget);
      },
    );

    // KONTRAK-POS-FLUTTER §12.1: the guest at table 1 asks for the bill while another basket is
    // on the till; the cashier prints it from the list without taking it back.
    testWidgets('a held basket prints its bill without being resumed', (
      tester,
    ) async {
      final http = RoutedHttp();
      catalog(http);
      final rig = Rig({
        ...storedSession(signedIn),
        printerKey: jsonEncode({'address': 'AA:BB', 'name': 'Kasir'}),
      });
      final order = held('a', 'Meja 1').copyWith(
        tableNumber: '1',
        headerDiscount: 3000,
        customerId: 'c1',
        customerName: 'Andi',
      );
      await rig.holdStore.writeAll([order]);
      await pumpTill(tester, http, rig: rig);
      await tapProduct(tester, 'Jasa antar');
      final calls = http.calls.length;

      await tester.tap(heldButton);
      await tester.pumpAndSettle();
      await tester.tap(find.byKey(const Key('held-bill-a')));
      await tester.pumpAndSettle();

      final text = utf8.decode(rig.printer.written.single);
      expect(text, contains(l10n.billTitle));
      expect(text, contains('Kopi'));
      expect(text, contains('${l10n.posTableNumber}: 1'));
      // The name the basket was held with: no request is made for it.
      expect(text, contains('${l10n.posCustomer}: Andi'));
      // 2 x 15.000 less the held flat 3.000: what the basket shows once resumed.
      expect(text, contains('-Rp 3.000'));
      expect(text, contains('Rp 27.000'));
      expect(text, isNot(contains('Jasa antar')));
      expect(http.calls.length, calls);
      // Not resumed: the list is still open, the basket still held, the till's basket untouched.
      expect(find.text(l10n.heldTitle), findsOneWidget);
      expect((await rig.holdStore.readAll()).single, order);
      expect(line('Jasa antar'), findsOneWidget);
      expect(line('Kopi'), findsNothing);
    });

    testWidgets('the button says how many are waiting', (tester) async {
      await pumpHeld(tester, seed: [held('a', 'Meja 1'), held('b', 'Meja 2')]);

      expect(
        find.descendant(
          of: heldButton,
          matching: find.text(l10n.tillHeldCount(2)),
        ),
        findsOneWidget,
      );
    });

    testWidgets('with none waiting it is just the word', (tester) async {
      await pumpHeld(tester);

      expect(
        find.descendant(of: heldButton, matching: find.text(l10n.tillHeld)),
        findsOneWidget,
      );
    });

    testWidgets('opens a list of what is waiting: its name, what it holds and '
        'what it comes to', (tester) async {
      await pumpHeld(tester, seed: [held('a', 'Meja 1')]);

      await tester.tap(heldButton);
      await tester.pumpAndSettle();

      expect(find.text(l10n.heldTitle), findsOneWidget);
      expect(find.text('Meja 1'), findsOneWidget);
      expect(
        find.textContaining(
          '${l10n.tillItemCount(2)} · ${formatCurrency(30000)}',
        ),
        findsOneWidget,
      );
    });

    testWidgets('includes company tax when showing a held basket total', (
      tester,
    ) async {
      await pumpHeld(
        tester,
        seed: [held('taxed', 'Meja 1')],
        preferences: const POSPreferences(
          requireShift: false,
          taxEnabled: true,
        ),
      );

      await tester.tap(heldButton);
      await tester.pumpAndSettle();

      expect(
        find.textContaining(
          '${l10n.tillItemCount(2)} · ${formatCurrency(33300)}',
        ),
        findsOneWidget,
      );
    });

    // The row's figure is what the basket comes to once resumed, and what its bill prints: after
    // its bill discount, not the sum of its lines.
    testWidgets('a held basket shows its total after its bill discount', (
      tester,
    ) async {
      await pumpHeld(
        tester,
        seed: [
          held('a', 'Meja 1').copyWith(headerDiscount: 3000),
          held('b', 'Meja 2').copyWith(headerDiscountPercent: 10),
        ],
      );

      await tester.tap(heldButton);
      await tester.pumpAndSettle();

      // 2 x 15.000 less a flat 3.000, and less 10%: both 27.000.
      expect(
        find.text('${l10n.tillItemCount(2)} · ${formatCurrency(27000)}'),
        findsNWidgets(2),
      );
      expect(find.textContaining(formatCurrency(30000)), findsNothing);
    });

    testWidgets('an empty list says so', (tester) async {
      await pumpHeld(tester);

      await tester.tap(heldButton);
      await tester.pumpAndSettle();

      expect(find.text(l10n.heldEmpty), findsOneWidget);
    });

    testWidgets('resuming puts the basket on the till and closes the list', (
      tester,
    ) async {
      await pumpHeld(tester, seed: [held('a', 'Meja 1')]);
      await tester.tap(heldButton);
      await tester.pumpAndSettle();

      await tester.tap(find.text(l10n.heldResume));
      await tester.pumpAndSettle();

      expect(find.text(l10n.heldTitle), findsNothing);
      expect(line('Kopi'), findsOneWidget);
      // On the till, so no longer counted as waiting.
      expect(
        find.descendant(of: heldButton, matching: find.text(l10n.tillHeld)),
        findsOneWidget,
      );
    });

    testWidgets('the basket that was on the till is parked when another is '
        'resumed', (tester) async {
      final rig = await pumpHeld(tester, seed: [held('a', 'Meja 1')]);
      await tapProduct(tester, 'Teh');

      await tester.tap(heldButton);
      await tester.pumpAndSettle();
      await tester.tap(find.text(l10n.heldResume));
      await tester.pumpAndSettle();

      expect((await rig.holdStore.readAll()), hasLength(2));
      expect(line('Teh'), findsNothing);
      expect(
        find.descendant(
          of: heldButton,
          matching: find.text(l10n.tillHeldCount(1)),
        ),
        findsOneWidget,
      );
    });

    group('merging into the till', () {
      Finder merge(String id) => find.byKey(Key('held-merge-$id'));

      testWidgets('is off while the till is empty, and the list says why', (
        tester,
      ) async {
        await pumpHeld(tester, seed: [held('a', 'Meja 1')]);
        await tester.tap(heldButton);
        await tester.pumpAndSettle();

        expect(tester.widget<TextButton>(merge('a')).onPressed, isNull);
        expect(find.text(l10n.heldMergeNeedsCart), findsOneWidget);
      });

      testWidgets('asks first, then joins the baskets and removes the source', (
        tester,
      ) async {
        final rig = await pumpHeld(tester, seed: [held('a', 'Meja 1')]);
        await tapProduct(tester, 'Teh');
        await tester.tap(heldButton);
        await tester.pumpAndSettle();

        await tester.tap(merge('a'));
        await tester.pumpAndSettle();
        expect(find.text(l10n.heldMergeTitle), findsOneWidget);
        // The web's `mergeConfirm`: "Gabungkan nota", not the list's "Gabungkan".
        expect(
          find.descendant(
            of: find.byKey(const Key('held-merge-confirm')),
            matching: find.text('Gabungkan nota'),
          ),
          findsOneWidget,
        );
        expect(await rig.holdStore.readAll(), hasLength(1));
        await tester.tap(find.byKey(const Key('held-merge-confirm')));
        await tester.pumpAndSettle();

        final stored = await rig.holdStore.readAll();
        expect(stored, hasLength(1));
        expect(stored.single.id, isNot('a'));
        expect(stored.single.lines.map((l) => l.product.name), ['Teh', 'Kopi']);
        expect(find.text(l10n.tillMergeDone('Meja 1')), findsOneWidget);
      });

      testWidgets('names the bill discount that would be dropped', (
        tester,
      ) async {
        await pumpHeld(
          tester,
          seed: [held('a', 'Meja 1').copyWith(headerDiscount: 5000)],
        );
        await tapProduct(tester, 'Teh');
        await tester.tap(heldButton);
        await tester.pumpAndSettle();

        await tester.tap(merge('a'));
        await tester.pumpAndSettle();

        expect(
          find.text(
            l10n.heldMergeDropsDiscount('Meja 1', formatCurrency(5000)),
          ),
          findsOneWidget,
        );
        expect(find.text(l10n.heldMergeDropsCustomer('Meja 1')), findsNothing);
      });

      testWidgets('says nothing about a discount the source never had', (
        tester,
      ) async {
        await pumpHeld(tester, seed: [held('a', 'Meja 1')]);
        await tapProduct(tester, 'Teh');
        await tester.tap(heldButton);
        await tester.pumpAndSettle();

        await tester.tap(merge('a'));
        await tester.pumpAndSettle();

        expect(find.textContaining('Diskon nota Meja 1'), findsNothing);
      });

      testWidgets('cancelling changes nothing', (tester) async {
        final rig = await pumpHeld(tester, seed: [held('a', 'Meja 1')]);
        await tapProduct(tester, 'Teh');
        await tester.tap(heldButton);
        await tester.pumpAndSettle();
        await tester.tap(merge('a'));
        await tester.pumpAndSettle();

        await tester.tap(find.text(l10n.commonCancel));
        await tester.pumpAndSettle();

        expect((await rig.holdStore.readAll()).single.id, 'a');
      });
    });

    group('moving items to another basket', () {
      testWidgets(
        'takes the picked items to a new basket and leaves the rest',
        (tester) async {
          final rig = await pumpHeld(tester);
          await tapProduct(tester, 'Kopi');
          await tapProduct(tester, 'Teh');

          await openCartMore(tester);
          await tester.tap(find.byKey(const Key('move-lines')));
          await tester.pumpAndSettle();
          await tester.tap(find.byTooltip(l10n.tillSplitBillIncrease('Teh')));
          await tester.pump();
          await tester.enterText(
            find.byKey(const Key('move-new-name')),
            'Meja 7',
          );
          await tester.tap(find.byKey(const Key('move-confirm')));
          await tester.pumpAndSettle();

          final stored = await rig.holdStore.readAll();
          expect(stored.single.label, 'Meja 7');
          expect(stored.single.lines.map((l) => l.product.name), ['Teh']);
          expect(line('Kopi'), findsOneWidget);
          expect(line('Teh'), findsNothing);
          expect(
            find.text(l10n.tillMoveLinesDone('1', 'Meja 7')),
            findsOneWidget,
          );
        },
      );

      testWidgets('is offered for a single piece', (tester) async {
        await pumpHeld(tester);
        await tapProduct(tester, 'Kopi');

        await openCartMore(tester);

        expect(find.byKey(const Key('move-lines')), findsOneWidget);
      });
    });

    testWidgets('discarding asks first, and then the basket is gone', (
      tester,
    ) async {
      final rig = await pumpHeld(tester, seed: [held('a', 'Meja 1')]);
      await tester.tap(heldButton);
      await tester.pumpAndSettle();

      await tester.tap(find.text(l10n.heldDrop));
      await tester.pumpAndSettle();
      expect(find.text(l10n.heldDropTitle), findsOneWidget);
      await tester.tap(find.widgetWithText(FilledButton, l10n.heldDrop));
      await tester.pumpAndSettle();

      expect(await rig.holdStore.readAll(), isEmpty);
      expect(find.text('Meja 1'), findsNothing);
    });

    testWidgets('changing its mind keeps the basket', (tester) async {
      final rig = await pumpHeld(tester, seed: [held('a', 'Meja 1')]);
      await tester.tap(heldButton);
      await tester.pumpAndSettle();
      await tester.tap(find.text(l10n.heldDrop));
      await tester.pumpAndSettle();

      await tester.tap(find.text(l10n.commonCancel));
      await tester.pumpAndSettle();

      expect(await rig.holdStore.readAll(), hasLength(1));
      expect(find.text('Meja 1'), findsOneWidget);
    });

    testWidgets('paying for a resumed basket removes it from the queue, and '
        'paying for a fresh one touches nothing', (tester) async {
      final http = RoutedHttp();
      catalog(http);
      http.respond(
        '/api/v1/pos/sales/checkout',
        ok({
          'id': 'x1',
          'number': 'POS-0001',
          'shift_id': 's1',
          'outlet_id': 'out_1',
          'cashier_id': 'user_1',
          'transaction_date': '2026-09-20',
          'subtotal': 30000,
          'discount_amount': 0,
          'tax_amount': 0,
          'grand_total': 30000,
          'tendered_amount': 30000,
          'change_amount': 0,
          'status': 'POSTED',
          'created_at': '2026-09-20T03:00:00Z',
        }),
      );
      final rig = Rig(storedSession(signedIn));
      await rig.holdStore.writeAll([held('a', 'Meja 1'), held('b', 'Meja 2')]);
      await pumpTill(tester, http, rig: rig);
      await tester.tap(heldButton);
      await tester.pumpAndSettle();
      await tester.tap(find.text(l10n.heldResume).first);
      await tester.pumpAndSettle();

      await tester.tap(find.byKey(const Key('pay')));
      await tester.pumpAndSettle();
      await tester.tap(find.byKey(const Key('confirm-payment')));
      await tester.pumpAndSettle();

      // Only the basket that was paid for is gone.
      expect((await rig.holdStore.readAll()).length, 1);
    });

    testWidgets('holding a resumed basket again does not ask for its name '
        'twice', (tester) async {
      await pumpHeld(tester, seed: [held('a', 'Meja 1')]);
      await tester.tap(heldButton);
      await tester.pumpAndSettle();
      await tester.tap(find.text(l10n.heldResume));
      await tester.pumpAndSettle();

      await tester.tap(find.byKey(const Key('hold')));
      await tester.pumpAndSettle();

      final field = tester.widget<TextField>(
        find.byKey(const Key('hold-name')),
      );
      expect(field.controller!.text, 'Meja 1');
    });

    testWidgets('a basket the store did not keep says so, and stays on the '
        'till', (tester) async {
      final rig = await pumpHeld(tester);
      await tapProduct(tester, 'Kopi');
      rig.holdStore.failWrite = true;

      await tester.tap(find.byKey(const Key('hold')));
      await tester.pumpAndSettle();
      await tester.tap(find.byKey(const Key('hold-confirm')));
      await tester.pumpAndSettle();

      expect(find.text(l10n.tillHoldNotStored), findsOneWidget);
      expect(line('Kopi'), findsOneWidget);
      await tester.pumpAndSettle(const Duration(seconds: 10));
    });

    testWidgets('a basket on the till that cannot be parked stops the resume, '
        'and says so', (tester) async {
      final rig = await pumpHeld(tester, seed: [held('a', 'Meja 1')]);
      await tapProduct(tester, 'Teh');
      rig.holdStore.failWrite = true;
      await tester.tap(heldButton);
      await tester.pumpAndSettle();

      await tester.tap(find.text(l10n.heldResume));
      await tester.pumpAndSettle();

      expect(find.text(l10n.tillResumeNotStored), findsOneWidget);
      expect(line('Teh'), findsOneWidget);
      await tester.pumpAndSettle(const Duration(seconds: 10));
    });
  });

  group('the held list fits the screen', () {
    const shapes = {
      '360 dp phone': Size(360, 740),
      '600 dp tablet, portrait': Size(600, 960),
      '800 dp tablet, portrait': Size(800, 1280),
      '1024 dp tablet': Size(1024, 768),
      '1280 dp tablet, landscape': Size(1280, 800),
    };
    for (final MapEntry(key: name, value: size) in shapes.entries) {
      for (final scale in [1.0, 1.3]) {
        testWidgets('a $name at text ${scale}x, with long names and a full '
            'basket', (tester) async {
          final http = RoutedHttp();
          catalog(http);
          final rig = Rig(storedSession(signedIn));
          final big = model.Product(
            id: 'big',
            name: 'Barang mahal',
            unitId: 'unit_1',
            sellPrice: 1234567890,
          );
          await rig.holdStore.writeAll([
            for (var i = 0; i < 6; i++)
              HeldOrder(
                id: 'h$i',
                label:
                    'Meja nomor $i untuk rombongan keluarga besar yang memesan banyak',
                outletId: 'out_1',
                headerDiscount: 0,
                lines: [CartLine(id: 'l$i', product: big, qty: 999)],
                heldAt: '2026-09-21T0$i:00:00.000Z',
              ),
          ]);
          await pumpTill(tester, http, rig: rig, size: size, textScale: scale);
          await tester.tap(find.byKey(const Key('held-button')));
          await tester.pumpAndSettle();

          expect(tester.takeException(), isNull);

          await tester.tap(find.text(l10n.heldDrop).first);
          await tester.pumpAndSettle();
          expect(tester.takeException(), isNull);
        });
      }
    }
  });

  group('adding a product from the till', () {
    final quickButton = find.byKey(const Key('quick-product-button'));
    final heldButton = find.byKey(const Key('held-button'));

    /// The units the sheet reads when it opens: the PCS lookup, then the page.
    void units(RoutedHttp http, {bool hasPcs = false}) {
      final pcs = {
        'id': 'u-pcs',
        'company_id': 'comp_1',
        'name': 'Pieces',
        'symbol': 'PCS',
        'conversion_ratio': 1,
        'is_base': true,
      };
      http
        ..respond(unitsPath, ok(hasPcs ? [pcs] : <Object>[]))
        ..respond(unitsPath, ok(hasPcs ? [pcs] : <Object>[]));
    }

    Future<void> searchFor(
      WidgetTester tester,
      RoutedHttp http,
      String text,
    ) async {
      http.respond(productsPath, page(const []));
      await tester.enterText(find.byType(TextField).first, text);
      await tester.pump(const Duration(milliseconds: 400));
      await tester.pumpAndSettle();
    }

    testWidgets('the header offers it by name on a tablet', (tester) async {
      final http = RoutedHttp();
      catalog(http);

      await pumpTill(tester, http);

      expect(
        find.descendant(of: quickButton, matching: find.text('Produk Baru')),
        findsOneWidget,
      );
    });

    testWidgets('is not offered to a cashier without the permission', (
      tester,
    ) async {
      // The server would refuse it with a 403; a button it refuses is worse than none (R-26).
      final http = RoutedHttp();
      catalog(http);
      await pumpTill(tester, http, granted: const ['pos.cashier.access']);

      expect(quickButton, findsNothing);
      await searchFor(tester, http, 'Es Teh');
      expect(find.text('Tambah produk "Es Teh"'), findsNothing);
    });

    testWidgets('is not offered while the permissions cannot be read', (
      tester,
    ) async {
      final http = RoutedHttp();
      catalog(http);
      useSize(tester, const Size(1280, 800), 1);
      http.fail(permissionsPath);
      await tester.pumpWidget(appWith(Rig(storedSession(signedIn)), http));
      await tester.pumpAndSettle();

      expect(quickButton, findsNothing);
      expect(card('Kopi'), findsOneWidget);
    });

    testWidgets(
      'on a narrow screen the header buttons are icons that keep their names',
      (tester) async {
        final http = RoutedHttp();
        catalog(http);

        await pumpTill(tester, http, size: const Size(360, 800));

        expect(find.text('Produk Baru'), findsNothing);
        expect(find.byTooltip('Produk Baru'), findsOneWidget);
        expect(
          find.descendant(of: heldButton, matching: find.text(l10n.tillHeld)),
          findsNothing,
        );
        expect(find.byTooltip(l10n.tillHeld), findsOneWidget);
        for (final button in [quickButton, heldButton]) {
          final size = tester.getSize(button);
          expect(size.width, greaterThanOrEqualTo(44));
          expect(size.height, greaterThanOrEqualTo(44));
        }
        expect(tester.takeException(), isNull);
      },
    );

    testWidgets('a narrow held button still says how many are waiting', (
      tester,
    ) async {
      final http = RoutedHttp();
      catalog(http);
      final rig = Rig(storedSession(signedIn));
      await rig.holdStore.writeAll([
        HeldOrder(
          id: 'h1',
          label: 'Meja 1',
          outletId: 'out_1',
          headerDiscount: 0,
          lines: [
            CartLine(id: 'l1', product: model.Product.fromJson(kopi), qty: 1),
          ],
          heldAt: '2026-09-21T01:00:00.000Z',
        ),
      ]);

      await pumpTill(tester, http, rig: rig, size: const Size(360, 800));

      expect(find.byTooltip(l10n.tillHeldCount(1)), findsOneWidget);
      expect(
        find.descendant(of: heldButton, matching: find.text('1')),
        findsOneWidget,
      );
    });

    testWidgets('the header button starts the name from the search field', (
      tester,
    ) async {
      final http = RoutedHttp();
      catalog(http);
      await pumpTill(tester, http);
      await searchFor(tester, http, 'Es Teh');
      units(http);

      await tester.tap(quickButton);
      await tester.pumpAndSettle();

      expect(find.text('Tambah Produk dari Kasir'), findsOneWidget);
      expect(
        tester
            .widget<TextField>(find.byKey(const Key('quick-product-name')))
            .controller!
            .text,
        'Es Teh',
      );
    });

    testWidgets('a search that finds nothing offers to add it by that name', (
      tester,
    ) async {
      final http = RoutedHttp();
      catalog(http);
      await pumpTill(tester, http);
      await searchFor(tester, http, '  Es Teh ');
      units(http);

      await tester.tap(find.text('Tambah produk "Es Teh"'));
      await tester.pumpAndSettle();

      expect(
        tester
            .widget<TextField>(find.byKey(const Key('quick-product-name')))
            .controller!
            .text,
        'Es Teh',
      );
    });

    testWidgets('starts on PCS to be created when the company has none', (
      tester,
    ) async {
      final http = RoutedHttp();
      catalog(http);
      await pumpTill(tester, http);
      units(http);

      await tester.tap(quickButton);
      await tester.pumpAndSettle();

      expect(find.text('PCS (dibuat saat disimpan)'), findsOneWidget);
    });

    testWidgets('starts on the company PCS when it has one', (tester) async {
      final http = RoutedHttp();
      catalog(http);
      await pumpTill(tester, http);
      units(http, hasPcs: true);

      await tester.tap(quickButton);
      await tester.pumpAndSettle();

      expect(find.text('Pieces (PCS)'), findsOneWidget);
      expect(find.text('PCS (dibuat saat disimpan)'), findsNothing);
    });

    testWidgets(
      'saving puts the new product in the cart and clears the search',
      (tester) async {
        final http = RoutedHttp();
        catalog(http);
        await pumpTill(tester, http);
        await searchFor(tester, http, 'Es Teh');
        units(http);
        await tester.tap(find.text('Tambah produk "Es Teh"'));
        await tester.pumpAndSettle();
        http
          ..respond(
            quickProductPath,
            ok(product('n1', 'Es Teh', 5000, type: 'NON_INVENTORY')),
          )
          // Clearing the search reads the catalogue again.
          ..respond(productsPath, page([kopi, teh, jasa]));

        for (final digit in ['5', '0', '0', '0']) {
          await tester.tap(
            find
                .descendant(
                  of: find.byKey(const Key('quick-product-sheet')),
                  matching: find.text(digit),
                )
                .first,
          );
          await tester.pump();
        }
        await tester.tap(find.byKey(const Key('quick-product-save')));
        await tester.pumpAndSettle();

        final posted = http.calls.singleWhere(
          (c) => c.path == quickProductPath,
        );
        expect(jsonDecode(posted.body!), {
          'name': 'Es Teh',
          'sell_price': 5000,
        });
        expect(find.byKey(const Key('quick-product-sheet')), findsNothing);
        expect(line('Es Teh'), findsOneWidget);
        expect(find.text('Es Teh masuk ke keranjang'), findsOneWidget);
        expect(
          tester
              .widget<TextField>(find.byType(TextField).first)
              .controller!
              .text,
          isEmpty,
        );
        await tester.pumpAndSettle(const Duration(seconds: 10));
      },
    );

    testWidgets('an empty name keeps the sheet open and says why', (
      tester,
    ) async {
      final http = RoutedHttp();
      catalog(http);
      await pumpTill(tester, http);
      units(http);
      await tester.tap(quickButton);
      await tester.pumpAndSettle();

      await tester.tap(find.byKey(const Key('quick-product-save')));
      await tester.pumpAndSettle();

      expect(find.text('Nama wajib diisi'), findsOneWidget);
      expect(http.count(quickProductPath), 0);
    });

    testWidgets('a refusal is shown in the words of the server', (
      tester,
    ) async {
      final http = RoutedHttp();
      catalog(http);
      await pumpTill(tester, http);
      units(http);
      await tester.tap(quickButton);
      await tester.pumpAndSettle();
      await tester.enterText(
        find.byKey(const Key('quick-product-name')),
        'Es Teh',
      );
      http.respond(quickProductPath, refused(402, 'Kuota produk habis'));

      await tester.tap(find.byKey(const Key('quick-product-save')));
      await tester.pumpAndSettle();

      expect(find.text('Kuota produk habis'), findsOneWidget);
      expect(find.byKey(const Key('quick-product-sheet')), findsOneWidget);
    });

    for (final MapEntry(key: name, value: size) in const {
      '360 dp phone': Size(360, 740),
      '1280 dp tablet': Size(1280, 800),
    }.entries) {
      testWidgets('the sheet fits a $name at text 1.3x', (tester) async {
        final http = RoutedHttp();
        catalog(http);
        await pumpTill(tester, http, size: size, textScale: 1.3);
        units(http);

        await tester.tap(quickButton);
        await tester.pumpAndSettle();

        expect(tester.takeException(), isNull);
        expect(find.byKey(const Key('quick-product-save')), findsOneWidget);
      });
    }
  });

  group('adding a customer from the till', () {
    Future<void> openPicker(WidgetTester tester, RoutedHttp http) async {
      http.respond(contactsPath, page(const []));
      await tester.tap(find.byKey(const Key('transaction-detail-row')));
      await tester.pumpAndSettle();
      await tester.tap(find.byKey(const Key('customer-field')));
      await tester.pumpAndSettle();
    }

    testWidgets('is offered to a cashier holding pos.quick_create', (
      tester,
    ) async {
      final http = RoutedHttp();
      catalog(http);
      await pumpTill(tester, http);

      await openPicker(tester, http);

      expect(find.byKey(const Key('add-customer')), findsOneWidget);
    });

    testWidgets('is not offered to a cashier holding neither permission', (
      tester,
    ) async {
      final http = RoutedHttp();
      catalog(http);
      await pumpTill(tester, http, granted: const ['pos.cashier.access']);

      await openPicker(tester, http);

      expect(find.byKey(const Key('add-customer')), findsNothing);
    });
  });

  group('the offline queue status item', () {
    const draft = POSCheckoutDTO(
      outletId: 'out_1',
      transactionDate: '2026-09-20',
      items: [
        POSCheckoutItemDTO(
          productId: 'p1',
          unitId: 'u1',
          quantity: 1,
          price: 15000,
        ),
      ],
      payments: [POSTenderDTO(method: 'CASH', amount: 15000)],
    );

    PendingSale pendingEntry({
      String ref = 'REF-1',
      PendingSaleStatus status = PendingSaleStatus.pending,
    }) => PendingSale(
      clientRef: ref,
      companyId: 'comp_1',
      outletId: 'out_1',
      cashierId: 'user_1',
      status: status,
      error: status == PendingSaleStatus.failed ? 'ditolak' : null,
      paidAt: '2026-09-20T03:00:00.000Z',
      createdAt: '2026-09-20T03:00:00.000Z',
      payload: draft,
      receipt: const PendingSaleReceipt(
        subtotal: 15000,
        discountAmount: 0,
        taxAmount: 0,
        grandTotal: 15000,
        tenderedAmount: 15000,
        changeAmount: 0,
        items: [],
      ),
    );

    /// Writes [entries] straight to the store — the way a sale already sits there when the
    /// cashier looks up, not the way one gets queued mid-sale — then asks `QueueSync` to count
    /// them again: a store write alone does not, on its own, change what it already read
    /// (`plan/offline-queue/findings.md` F17).
    Future<void> seedQueue(
      WidgetTester tester,
      List<PendingSale> entries,
    ) async {
      final services = AppScope.of(tester.element(find.byType(TillScreen)));
      for (final e in entries) {
        await services.pendingSaleStore.enqueue(e);
      }
      await services.queueSync.refreshCounts();
      await tester.pump();
    }

    testWidgets('is absent when nothing is queued', (tester) async {
      final http = RoutedHttp();
      catalog(http);
      await pumpTill(tester, http);

      expect(find.text(l10n.tillStatusQueue(1)), findsNothing);
    });

    testWidgets('says how many sales are not sent', (tester) async {
      final http = RoutedHttp();
      catalog(http);
      await pumpTill(tester, http);

      await seedQueue(tester, [pendingEntry()]);

      expect(find.text(l10n.tillStatusQueue(1)), findsOneWidget);
    });

    testWidgets('says so when one of them has failed', (tester) async {
      final http = RoutedHttp();
      catalog(http);
      await pumpTill(tester, http);

      await seedQueue(tester, [
        pendingEntry(ref: 'REF-1'),
        pendingEntry(ref: 'REF-2', status: PendingSaleStatus.failed),
      ]);

      expect(find.text(l10n.tillStatusQueueFailed(2)), findsOneWidget);
    });

    testWidgets('opens the pending sales screen when tapped', (tester) async {
      final http = RoutedHttp();
      catalog(http);
      await pumpTill(tester, http);
      await seedQueue(tester, [pendingEntry()]);

      await tester.tap(find.text(l10n.tillStatusQueue(1)));
      await tester.pumpAndSettle();

      expect(find.byType(PendingSalesScreen), findsOneWidget);
    });
  });

  // Review 17: the wiring of the till, not the pieces. Pricing comes from a cached snapshot
  // (the server is not answered, so the sync keeps the cache), permissions from
  // `team/my-permissions`.
  group('promotions at the till', () {
    const all = POSPromotionTargets(scope: 'ALL');
    const open = POSPromotionSchedule(channelPos: true);
    POSPromotionRule rule(
      String id, {
      String result = 'ITEM_DISCOUNT',
      num minQty = 1,
    }) => POSPromotionRule(
      id: id,
      name: 'Promo $id',
      conditionType: 'ITEM_QTY',
      minQty: minQty,
      resultType: result,
      formula: '10',
      condition: all,
      result: all,
      schedule: open,
    );

    Rig rigWith(PricingSnapshot snapshot) {
      final store = FakePricingCacheStore();
      store.write('comp_1', 'out_1', snapshot);
      return Rig(storedSession(signedIn))..pricingCacheStore = store;
    }

    PricingSnapshot promos(List<POSPromotionRule> rules) => PricingSnapshot(
      promotions: POSPromotionSyncResponse(enabled: true, promotions: rules),
    );

    const adjustments = PricingSnapshot(
      priceAdjustments: POSPriceAdjustmentSyncResponse(
        enabled: true,
        generalCategoryId: 'umum',
        priceRows: [
          POSPriceCandidate(
            categoryId: 'grosir',
            adjustmentId: 'adj_1',
            effectiveDate: '2026-01-01',
            productId: 'a',
            price: 12000,
          ),
        ],
      ),
    );

    Finder lineDiscount() => find.byWidgetPredicate(
      (w) =>
          w.key is ValueKey<String> &&
          (w.key! as ValueKey<String>).value.startsWith('line-discount-'),
    );

    testWidgets('a cached promotion lands on the line it was rung up on', (
      tester,
    ) async {
      final http = RoutedHttp();
      catalog(http);
      await pumpTill(tester, http, rig: rigWith(promos([rule('p1')])));
      await tapProduct(tester, 'Kopi');

      expect(
        find.descendant(of: line('Kopi'), matching: find.text('Promo p1')),
        findsOneWidget,
      );
      expect(tester.widget<Text>(cartTotal).data, 'Rp 13.500');
    });

    for (final (granted, shown) in const [
      (['pos.cashier.access', 'promotion.override'], true),
      (['pos.cashier.access'], false),
    ]) {
      testWidgets(
        'promotion.override ${shown ? 'gives' : 'withholds'} Batalkan '
        'promo on the line',
        (tester) async {
          final http = RoutedHttp();
          catalog(http);
          await pumpTill(
            tester,
            http,
            rig: rigWith(promos([rule('p1')])),
            granted: granted,
          );
          await tapProduct(tester, 'Kopi');
          await tester.tap(lineDiscount().first);
          await tester.pumpAndSettle();

          expect(
            find.byKey(const Key('line-promo-toggle-p1')),
            shown ? findsOneWidget : findsNothing,
          );
        },
      );
    }

    testWidgets('sales.initial_discount.override gives Ubah on the line', (
      tester,
    ) async {
      final http = RoutedHttp();
      catalog(
        http,
        products: [
          {...kopi, 'default_discount_formula': '5'},
        ],
      );
      await pumpTill(
        tester,
        http,
        rig: rigWith(adjustments),
        granted: const [
          'pos.cashier.access',
          'sales.initial_discount.override',
        ],
      );
      await tapProduct(tester, 'Kopi');
      await tester.tap(lineDiscount().first);
      await tester.pumpAndSettle();

      expect(find.byKey(const Key('initial-discount-change')), findsOneWidget);
    });

    // Review 13: on a phone the cart is a sheet. Permissions that come in while it is open
    // reach it at once, not at the next opening.
    testWidgets(
      'the phone sheet follows permissions that arrive while it is open',
      (tester) async {
        final http = RoutedHttp();
        catalog(http);
        useSize(tester, const Size(600, 960), 1);
        http.hold(permissionsPath);
        await tester.pumpWidget(appWith(rigWith(promos([rule('p1')])), http));
        await tester.pumpAndSettle();
        await tapProduct(tester, 'Kopi');
        await tester.tap(find.text('Keranjang'));
        await tester.pumpAndSettle();

        http.release(
          permissionsPath,
          ok(['pos.cashier.access', 'promotion.override']),
        );
        await tester.pumpAndSettle();
        await tester.tap(lineDiscount().first);
        await tester.pumpAndSettle();

        expect(find.byKey(const Key('line-promo-toggle-p1')), findsOneWidget);
      },
    );

    // The sheet itself is drawn again, not only the dialogs it opens next.
    testWidgets('the phone sheet unlocks a line held by an exclusive promotion '
        'when promotion.override arrives', (tester) async {
      final http = RoutedHttp();
      catalog(http);
      useSize(tester, const Size(600, 960), 1);
      http.hold(permissionsPath);
      await tester.pumpWidget(
        appWith(
          rigWith(promos([rule('p1').copyWith(allowOtherDiscounts: false)])),
          http,
        ),
      );
      await tester.pumpAndSettle();
      await tapProduct(tester, 'Kopi');
      await tester.tap(find.text('Keranjang'));
      await tester.pumpAndSettle();
      expect(tester.widget<IconButton>(lineDiscount().first).onPressed, isNull);

      http.release(
        permissionsPath,
        ok(['pos.cashier.access', 'promotion.override']),
      );
      await tester.pumpAndSettle();

      expect(
        tester.widget<IconButton>(lineDiscount().first).onPressed,
        isNotNull,
      );
    });

    testWidgets('the phone sheet shows Promo Transaksi when promotion.override '
        'arrives', (tester) async {
      final http = RoutedHttp();
      catalog(http);
      useSize(tester, const Size(600, 960), 1);
      http.hold(permissionsPath);
      await tester.pumpWidget(
        appWith(
          rigWith(promos([rule('t1', result: 'TRANSACTION_DISCOUNT')])),
          http,
        ),
      );
      await tester.pumpAndSettle();
      await tapProduct(tester, 'Kopi');
      await tester.tap(find.text('Keranjang'));
      await tester.pumpAndSettle();
      expect(find.byKey(const Key('promo-transaction-open')), findsNothing);

      http.release(
        permissionsPath,
        ok(['pos.cashier.access', 'promotion.override']),
      );
      await tester.pumpAndSettle();

      expect(find.byKey(const Key('promo-transaction-open')), findsOneWidget);
    });

    testWidgets('picking a customer prices the cart for them', (tester) async {
      final http = RoutedHttp();
      catalog(http);
      await pumpTill(tester, http, rig: rigWith(adjustments));
      await tapProduct(tester, 'Kopi');
      expect(tester.widget<Text>(cartTotal).data, 'Rp 15.000');

      tester
          .widget<CartPane>(find.byType(CartPane))
          .detail
          .pickCustomer(
            const TransactionDetail(
              customerId: 'c1',
              customerName: 'Budi',
              customerPriceCategoryId: 'grosir',
            ),
          );
      await tester.pumpAndSettle();

      expect(tester.widget<Text>(cartTotal).data, 'Rp 12.000');
    });

    // The part is a cart of its own: a promotion the whole basket earned does not go with one
    // unit of it to Pay.
    testWidgets('a split part takes only its own promotions to Pay', (
      tester,
    ) async {
      final http = RoutedHttp();
      catalog(http);
      await pumpTill(
        tester,
        http,
        rig: rigWith(
          promos([rule('t2', result: 'TRANSACTION_DISCOUNT', minQty: 2)]),
        ),
      );
      await tapProduct(tester, 'Kopi');
      await tapProduct(tester, 'Kopi');
      await openCartMore(tester);
      await tester.tap(find.byKey(const Key('split-bill')));
      await tester.pumpAndSettle();
      await tester.tap(find.byTooltip(l10n.tillSplitBillIncrease('Kopi')));
      await tester.pump();
      await tester.tap(find.byKey(const Key('split-pay')));
      await tester.pumpAndSettle();

      final pay = tester.widget<PaymentScreen>(find.byType(PaymentScreen));
      expect(pay.transactionPromotions, isEmpty);
      expect(pay.grandTotal, 15000);
    });

    testWidgets('a whole cart takes its promotions to Pay', (tester) async {
      final http = RoutedHttp();
      catalog(http);
      await pumpTill(
        tester,
        http,
        rig: rigWith(
          promos([rule('t2', result: 'TRANSACTION_DISCOUNT', minQty: 2)]),
        ),
      );
      await tapProduct(tester, 'Kopi');
      await tapProduct(tester, 'Kopi');
      await tester.tap(find.byKey(const Key('pay')));
      await tester.pumpAndSettle();

      final pay = tester.widget<PaymentScreen>(find.byType(PaymentScreen));
      expect(pay.transactionPromotions.single.promotionId, 't2');
    });

    // A dialog already open follows permissions that arrive while it is (the web draws its
    // dialogs again from props), on a tablet as in the phone sheet.
    testWidgets('an open line discount dialog gains Batalkan when the '
        'permission arrives', (tester) async {
      final http = RoutedHttp();
      catalog(http);
      useSize(tester, const Size(1280, 800), 1);
      http.hold(permissionsPath);
      await tester.pumpWidget(appWith(rigWith(promos([rule('p1')])), http));
      await tester.pumpAndSettle();
      await tapProduct(tester, 'Kopi');
      await tester.tap(lineDiscount().first);
      await tester.pumpAndSettle();
      expect(find.byKey(const Key('line-promo-toggle-p1')), findsNothing);

      http.release(
        permissionsPath,
        ok(['pos.cashier.access', 'promotion.override']),
      );
      await tester.pumpAndSettle();

      expect(find.byKey(const Key('line-promo-toggle-p1')), findsOneWidget);
    });

    testWidgets('an open line discount dialog gains Ubah when the permission '
        'arrives', (tester) async {
      final http = RoutedHttp();
      catalog(
        http,
        products: [
          {...kopi, 'default_discount_formula': '5'},
        ],
      );
      useSize(tester, const Size(1280, 800), 1);
      http.hold(permissionsPath);
      await tester.pumpWidget(appWith(rigWith(adjustments), http));
      await tester.pumpAndSettle();
      await tapProduct(tester, 'Kopi');
      await tester.tap(lineDiscount().first);
      await tester.pumpAndSettle();
      expect(find.byKey(const Key('initial-discount-change')), findsNothing);

      http.release(
        permissionsPath,
        ok(['pos.cashier.access', 'sales.initial_discount.override']),
      );
      await tester.pumpAndSettle();

      expect(find.byKey(const Key('initial-discount-change')), findsOneWidget);
    });

    testWidgets('an open Promo Transaksi gains Batalkan when the permission '
        'arrives', (tester) async {
      final http = RoutedHttp();
      catalog(http);
      useSize(tester, const Size(1280, 800), 1);
      http.hold(permissionsPath);
      await tester.pumpWidget(
        appWith(
          rigWith(
            promos([
              rule('t1', result: 'TRANSACTION_DISCOUNT'),
              rule(
                'm1',
                result: 'TRANSACTION_DISCOUNT',
              ).copyWith(isManual: true),
            ]),
          ),
          http,
        ),
      );
      await tester.pumpAndSettle();
      await tapProduct(tester, 'Kopi');
      await tester.tap(find.byKey(const Key('promo-transaction-open')));
      await tester.pumpAndSettle();
      expect(find.byKey(const Key('promo-toggle-t1')), findsNothing);

      http.release(
        permissionsPath,
        ok(['pos.cashier.access', 'promotion.override']),
      );
      await tester.pumpAndSettle();

      expect(find.byKey(const Key('promo-toggle-t1')), findsOneWidget);
    });

    testWidgets('without sales.initial_discount.override there is no Ubah on '
        'the line', (tester) async {
      final http = RoutedHttp();
      catalog(
        http,
        products: [
          {...kopi, 'default_discount_formula': '5'},
        ],
      );
      await pumpTill(
        tester,
        http,
        rig: rigWith(adjustments),
        granted: const ['pos.cashier.access'],
      );
      await tapProduct(tester, 'Kopi');
      await tester.tap(lineDiscount().first);
      await tester.pumpAndSettle();

      expect(find.byKey(const Key('initial-discount-change')), findsNothing);
      expect(find.byKey(const Key('initial-discount-toggle')), findsNothing);
    });

    for (final (granted, shown) in const [
      (['pos.cashier.access', 'sales.initial_discount.override'], true),
      (['pos.cashier.access'], false),
    ]) {
      testWidgets('in the phone sheet sales.initial_discount.override '
          '${shown ? 'gives' : 'withholds'} Ubah', (tester) async {
        final http = RoutedHttp();
        catalog(
          http,
          products: [
            {...kopi, 'default_discount_formula': '5'},
          ],
        );
        await pumpTill(
          tester,
          http,
          rig: rigWith(adjustments),
          size: const Size(600, 960),
          granted: granted,
        );
        await tapProduct(tester, 'Kopi');
        await tester.tap(find.text('Keranjang'));
        await tester.pumpAndSettle();
        await tester.tap(lineDiscount().first);
        await tester.pumpAndSettle();

        expect(
          find.byKey(const Key('initial-discount-change')),
          shown ? findsOneWidget : findsNothing,
        );
      });
    }

    // The part is priced as a cart of its own: one that earns a promotion by itself takes it.
    testWidgets('a split part that earns a promotion itself takes it to Pay', (
      tester,
    ) async {
      final http = RoutedHttp();
      catalog(http);
      await pumpTill(
        tester,
        http,
        rig: rigWith(promos([rule('t1', result: 'TRANSACTION_DISCOUNT')])),
      );
      await tapProduct(tester, 'Kopi');
      await tapProduct(tester, 'Kopi');
      await openCartMore(tester);
      await tester.tap(find.byKey(const Key('split-bill')));
      await tester.pumpAndSettle();
      await tester.tap(find.byTooltip(l10n.tillSplitBillIncrease('Kopi')));
      await tester.pump();
      await tester.tap(find.byKey(const Key('split-pay')));
      await tester.pumpAndSettle();

      final pay = tester.widget<PaymentScreen>(find.byType(PaymentScreen));
      expect(pay.transactionPromotions.single.promotionId, 't1');
      expect(pay.transactionPromotions.single.discountAmount, 1500);
      expect(pay.grandTotal, 13500);
    });

    testWidgets('a split part takes the override log to Pay', (tester) async {
      final http = RoutedHttp();
      catalog(http);
      await pumpTill(
        tester,
        http,
        rig: rigWith(promos([rule('p1')])),
        granted: const ['pos.cashier.access', 'promotion.override'],
      );
      await tapProduct(tester, 'Kopi');
      await tapProduct(tester, 'Kopi');
      await tester.tap(lineDiscount().first);
      await tester.pumpAndSettle();
      await tester.tap(find.byKey(const Key('line-promo-toggle-p1')));
      await tester.pumpAndSettle();
      await tester.tap(find.byKey(const Key('line-discount-close')));
      await tester.pumpAndSettle();
      await openCartMore(tester);
      await tester.tap(find.byKey(const Key('split-bill')));
      await tester.pumpAndSettle();
      await tester.tap(find.byTooltip(l10n.tillSplitBillIncrease('Kopi')));
      await tester.pump();
      await tester.tap(find.byKey(const Key('split-pay')));
      await tester.pumpAndSettle();

      final pay = tester.widget<PaymentScreen>(find.byType(PaymentScreen));
      expect(pay.discountOverrides.single.promotionId, 'p1');
    });

    // The default customer could not be read offline, so the cart priced as Umum. The first sync
    // that reaches the server is the sign the connection is back: the customer is read again and
    // the cart moves to their price category (the web reads the contact again once online).
    testWidgets('a default customer unread offline is read again once a sync '
        'reaches the server', (tester) async {
      final http = RoutedHttp();
      catalog(http);
      const contactPath = '$contactsPath/c1';
      http.fail(contactPath);
      http.respond(
        contactPath,
        ok({'id': 'c1', 'name': 'Toko Grosir', 'price_category_id': 'grosir'}),
      );
      http.hold('/api/v1/pos/promotions');
      http.hold('/api/v1/pos/price-adjustments');
      await pumpTill(
        tester,
        http,
        rig: rigWith(adjustments),
        preferences: const POSPreferences(
          requireShift: false,
          defaultCustomerId: 'c1',
        ),
      );
      await tapProduct(tester, 'Kopi');
      expect(tester.widget<Text>(cartTotal).data, 'Rp 15.000');

      // The server answers, if only with a refusal: it was reached.
      http.release('/api/v1/pos/promotions', refused(404, 'Tidak ada'));
      http.release('/api/v1/pos/price-adjustments', refused(404, 'Tidak ada'));
      await tester.pumpAndSettle();

      expect(tester.widget<Text>(cartTotal).data, 'Rp 12.000');
    });

    // A promotion with hours starts on its own: the till reads the clock again every minute.
    testWidgets('a promotion with hours starts without a tap', (tester) async {
      var now = DateTime(2026, 12, 9, 10, 59, 30);
      final http = RoutedHttp();
      catalog(http);
      await pumpTill(
        tester,
        http,
        now: () => now,
        rig: rigWith(
          promos([
            rule('p1').copyWith(
              schedule: const POSPromotionSchedule(
                channelPos: true,
                timeFrom: '11:00',
                timeTo: '12:00',
              ),
            ),
          ]),
        ),
      );
      await tapProduct(tester, 'Kopi');
      expect(tester.widget<Text>(cartTotal).data, 'Rp 15.000');

      now = DateTime(2026, 12, 9, 11, 0, 30);
      await tester.pump(const Duration(minutes: 1));
      await tester.pump();

      expect(tester.widget<Text>(cartTotal).data, 'Rp 13.500');
    });

    // The photo the API signs as a path loads from the paired server, through the till.
    testWidgets('a catalogue photo loads from the paired server', (
      tester,
    ) async {
      final http = RoutedHttp();
      catalog(
        http,
        products: [
          {
            ...kopi,
            'image': {
              'id': 'f1',
              'status': 'attached',
              'url': '/static/p/kopi.png?signature=s&expired=1',
            },
          },
        ],
      );
      await pumpTill(tester, http);

      expect(
        tester
            .widget<Image>(
              find.descendant(of: card('Kopi'), matching: find.byType(Image)),
            )
            .image,
        isA<NetworkImage>().having(
          (i) => i.url,
          'url',
          '${signedIn.baseUrl}/static/p/kopi.png?signature=s&expired=1',
        ),
      );
    });
  });

  // The refresh beside the shift detail (and on coming back to the app): everything the till
  // shows read again in the background, the old data on screen until the new arrives.
  group("refreshing the till's data", () {
    AppServices servicesOf(WidgetTester tester) =>
        AppScope.of(tester.element(find.byType(TillScreen)));

    /// What a refresh reads again beside the catalogue: the settings, the cashier's permissions,
    /// the customers' first page and the profile.
    void refreshAnswers(
      RoutedHttp http, {
      Map<String, Object?> settings = const {'require_shift': true},
      String name = 'Budi',
    }) {
      http
        ..respond(settingsPath, ok(settings))
        ..respond(permissionsPath, ok(['pos.cashier.access']))
        ..respond(contactsPath, ok(<Object?>[]))
        ..respond(
          companyFeaturesPath,
          ok([
            {'feature_id': 'feat_sales_commission', 'is_active': false},
          ]),
        )
        ..respond(
          '/api/auth/me',
          ok({
            'user': {'id': 'user_1', 'name': name},
          }),
        );
    }

    Future<void> refresh(WidgetTester tester) async {
      unawaited(servicesOf(tester).tillRefresh.refresh());
      await tester.pumpAndSettle();
    }

    testWidgets('reads the online bookings too', (tester) async {
      const bookingInboxPath = '/api/v1/pos/booking-inbox';
      final http = RoutedHttp()
        ..respond(
          '/api/v1/realtime/ticket',
          ok({'ticket': 't1', 'expires_in': 30}),
        )
        ..respond(bookingInboxPath, ok({'enabled': false}));
      catalog(http);
      await pumpTill(
        tester,
        http,
        rig: Rig(storedSession(signedIn))
          ..realtimeSocket = FakeRealtimeSockets(),
      );
      final before = http.count(bookingInboxPath);

      catalog(http);
      refreshAnswers(http);
      http.respond(bookingInboxPath, ok({'enabled': true}));
      await refresh(tester);

      expect(http.count(bookingInboxPath), before + 1);
      expect(find.byKey(const Key('booking-button')), findsOneWidget);
    });

    testWidgets('is offered while the till is open, and not after', (
      tester,
    ) async {
      final http = RoutedHttp();
      catalog(http);
      await pumpTill(tester, http);
      final services = servicesOf(tester);

      expect(services.tillRefresh.isAvailable, isTrue);

      await tester.pumpWidget(const SizedBox());
      expect(services.tillRefresh.isAvailable, isFalse);
    });

    testWidgets('reads the catalogue again for the search in use', (
      tester,
    ) async {
      final http = RoutedHttp();
      catalog(http);
      await pumpTill(tester, http);
      http.respond(productsPath, page([kopi]));
      await tester.enterText(find.byType(TextField).first, 'Kop');
      await tester.pumpAndSettle();

      catalog(http, products: [kopi], stock: const {'a': 2});
      refreshAnswers(http);
      await refresh(tester);

      final products = http.calls
          .where((c) => c.path.startsWith(productsPath))
          .toList();
      expect(products, hasLength(3));
      expect(products.last.path, contains('q=Kop'));
      expect(http.count(stockPath), 2);
      expect(http.count(settingsPath), 1);
      expect(find.text('Kopi'), findsWidgets);
    });

    testWidgets('applies the settings it read again to the cart', (
      tester,
    ) async {
      final http = RoutedHttp();
      catalog(
        http,
        products: [
          {
            ...kopi,
            'tax_id': 'tax_1',
            'tax': {'id': 'tax_1', 'name': 'PPN', 'rate': 11},
          },
        ],
      );
      await pumpTill(
        tester,
        http,
        preferences: const POSPreferences(requireShift: false),
      );
      await tapProduct(tester, 'Kopi');
      expect(tester.widget<Text>(cartTotal).data, 'Rp 15.000');

      catalog(http);
      refreshAnswers(
        http,
        settings: {'require_shift': false, 'tax_enabled': true},
      );
      await refresh(tester);

      expect(tester.widget<Text>(cartTotal).data, 'Rp 16.650');
    });

    for (final on in [false, true]) {
      testWidgets('reads the sales add-on again, and its people while it is '
          '${on ? 'on' : 'off'}', (tester) async {
        final http = RoutedHttp();
        catalog(http);
        await pumpTill(tester, http);
        expect(http.count(companyFeaturesPath), 1);
        http.hold(companyFeaturesPath);
        catalog(http);
        refreshAnswers(http);
        http.respond(contactsPath, ok(<Object?>[]));

        unawaited(servicesOf(tester).tillRefresh.refresh());
        await tester.pump();
        http.release(
          companyFeaturesPath,
          ok([
            {'feature_id': 'feat_sales_commission', 'is_active': on},
          ]),
        );
        await tester.pumpAndSettle();

        expect(http.count(companyFeaturesPath), 2);
        final salesReads = http.calls.where(
          (c) =>
              c.path.startsWith(contactsPath) && c.path.contains('type=SALES'),
        );
        // Off: nobody to list, so nobody is asked for.
        expect(salesReads, hasLength(on ? 1 : 0));
      });
    }

    testWidgets('takes the profile it read again', (tester) async {
      final http = RoutedHttp();
      catalog(http);
      await pumpTill(tester, http);

      catalog(http);
      refreshAnswers(http, name: 'Budi Santoso');
      await refresh(tester);

      expect(servicesOf(tester).session.current?.user?.name, 'Budi Santoso');
    });

    testWidgets(
      'says which parts could not be read, and keeps them on screen',
      (tester) async {
        // One stock answer, for the opening read: the refresh's is the one that fails.
        final http = RoutedHttp()
          ..respond(
            categoriesPath,
            ok([
              {'id': 'cat_1', 'name': 'Minuman'},
            ]),
          )
          ..respond(productsPath, page([kopi, teh, jasa]))
          ..respond(stockPath, ok({'a': 5, 'b': 0}));
        await pumpTill(tester, http);

        http
          ..respond(
            categoriesPath,
            ok([
              {'id': 'cat_1', 'name': 'Minuman'},
            ]),
          )
          ..fail(productsPath)
          ..fail(stockPath);
        refreshAnswers(http);
        await refresh(tester);

        expect(
          find.text(
            l10n.tillRefreshFailed(
              '${l10n.tillRefreshPartProducts}, ${l10n.tillRefreshPartStock}',
            ),
          ),
          findsOneWidget,
        );
        expect(find.text('Kopi'), findsWidgets);
        expect(find.text('Teh'), findsWidgets);
      },
    );

    testWidgets('says nothing when every part was read', (tester) async {
      final http = RoutedHttp();
      catalog(http);
      await pumpTill(tester, http);

      catalog(http);
      refreshAnswers(http);
      await refresh(tester);

      expect(find.textContaining(l10n.tillRefreshPartStock), findsNothing);
    });

    testWidgets('reads the stock again after a recorded sale', (tester) async {
      final http = RoutedHttp();
      catalog(http);
      http.respond(
        '/api/v1/pos/sales/checkout',
        ok({
          'id': 'x1',
          'number': 'POS-0001',
          'shift_id': 's1',
          'outlet_id': 'out_1',
          'cashier_id': 'user_1',
          'transaction_date': '2026-09-20',
          'subtotal': 15000,
          'discount_amount': 0,
          'tax_amount': 0,
          'grand_total': 15000,
          'tendered_amount': 15000,
          'change_amount': 0,
          'status': 'POSTED',
          'created_at': '2026-09-20T03:00:00Z',
        }),
      );
      await pumpTill(tester, http);
      expect(http.count(stockPath), 1);
      http.respond(stockPath, ok({'a': 4, 'b': 0}));
      await tapProduct(tester, 'Kopi');

      await tester.tap(find.byKey(const Key('pay')));
      await tester.pumpAndSettle();
      await tester.tap(find.byKey(const Key('confirm-payment')));
      await tester.pumpAndSettle();

      expect(http.count(stockPath), 2);
    });

    testWidgets(
      'shows when the data on screen is from, when the server cannot be reached',
      (tester) async {
        final keptAt = DateTime(2026, 12, 13, 8, 5);
        final store = FakeTillCacheStore();
        await store.write(
          'comp_1',
          'out_1',
          TillCache(
            categories: TillCachePart(value: const [], savedAt: keptAt),
            products: TillCachePart(
              value: [model.Product.fromJson(kopi)],
              savedAt: keptAt,
            ),
            stock: TillCachePart(value: const {'a': 3}, savedAt: keptAt),
          ),
        );
        final rig = Rig(storedSession(signedIn))..tillCacheStore = store;
        final http = RoutedHttp()
          ..fail(categoriesPath)
          ..fail(productsPath)
          ..fail(stockPath)
          ..fail(receiptLogoPath);

        await pumpTill(
          tester,
          http,
          rig: rig,
          now: () => DateTime(2026, 12, 13, 9),
        );

        expect(find.text('Kopi'), findsWidgets);
        expect(find.text(l10n.tillStatusCopy('08.05')), findsOneWidget);
      },
    );

    testWidgets('a copy read the day before says the day too', (tester) async {
      final keptAt = DateTime(2026, 12, 12, 17, 30);
      final store = FakeTillCacheStore();
      await store.write(
        'comp_1',
        'out_1',
        TillCache(
          products: TillCachePart(
            value: [model.Product.fromJson(kopi)],
            savedAt: keptAt,
          ),
        ),
      );
      final rig = Rig(storedSession(signedIn))..tillCacheStore = store;
      final http = RoutedHttp()
        ..respond(
          categoriesPath,
          ok([
            {'id': 'cat_1', 'name': 'Minuman'},
          ]),
        )
        ..fail(productsPath)
        ..respond(stockPath, ok({'a': 5}))
        ..fail(receiptLogoPath);

      await pumpTill(
        tester,
        http,
        rig: rig,
        now: () => DateTime(2026, 12, 13, 9),
      );

      expect(find.text(l10n.tillStatusCopy('12 Des, 17.30')), findsOneWidget);
    });

    testWidgets('says nothing about a copy once the server answers', (
      tester,
    ) async {
      final store = FakeTillCacheStore();
      final rig = Rig(storedSession(signedIn))..tillCacheStore = store;
      final http = RoutedHttp();
      catalog(http);
      http.respond(receiptLogoPath, ok(null));

      await pumpTill(tester, http, rig: rig);

      expect(find.textContaining('Data terakhir diperbarui'), findsNothing);
      // What it read is kept for the next time the server cannot be reached. The products are kept
      // apart, every one of them (`catalog_sync_test.dart`).
      final kept = await store.read('comp_1', 'out_1');
      expect(kept.stock?.value, {'a': 5, 'b': 0});
      expect(http.count(productsPath), 1);
    });

    // The receipt logo is read when the till opens, at this device's paper width, and kept with
    // the copy, so the bill prints it offline (`plan/logo-struk-pos/SPEC.md` §7).
    testWidgets('keeps the receipt logo for this paper width when it opens', (
      tester,
    ) async {
      final store = FakeTillCacheStore();
      final rig = Rig(storedSession(signedIn))..tillCacheStore = store;
      final http = RoutedHttp();
      catalog(http);
      http
        ..respond(productsPath, page([teh, kopi]))
        ..respond(
          receiptLogoPath,
          ok({
            'version': 'v1',
            'columns': 32,
            'width': 256,
            'height': 64,
            'escpos': 'G2EB',
            'png': 'iVBO',
          }),
        );

      await pumpTill(tester, http, rig: rig);
      await AppScope.of(tester.element(find.byType(TillScreen)))
          .receiptLogo
          .refreshing;

      final logoRead = http.calls.singleWhere(
        (c) => c.path.startsWith(receiptLogoPath),
      );
      expect(Uri.parse(logoRead.path).queryParameters['columns'], '32');
      final kept = await store.read('comp_1', 'out_1');
      expect(kept.receiptLogo?.value?.version, 'v1');
    });

    // Pricing from the last lists is said once, not at every five-minute ask that fails.
    testWidgets('says once that promotions are priced from the last lists', (
      tester,
    ) async {
      final rig = Rig(storedSession(signedIn))
        ..pricingCacheStore = FakePricingCacheStore();
      final http = RoutedHttp()
        ..fail('/api/v1/pos/promotions')
        ..fail('/api/v1/pos/price-adjustments');
      catalog(http);

      await pumpTill(tester, http, rig: rig);

      expect(find.text(l10n.tillPricingStale), findsOneWidget);
    });
  });

  // The shift turned out to be closed on another device (or now another cashier's). Leaving the
  // till is not the cashier's choice, so the basket is kept as a held basket first.
  group('when the shift is gone', () {
    AppServices servicesOf(WidgetTester tester) =>
        AppScope.of(tester.element(find.byType(TillScreen)));

    testWidgets('parks a basket with goods in it as a held basket', (
      tester,
    ) async {
      final http = RoutedHttp();
      catalog(http);
      final rig = Rig(storedSession(signedIn));
      await pumpTill(tester, http, rig: rig);
      await tapProduct(tester, 'Kopi');

      final outcome = await servicesOf(tester).cartParking.park();
      await tester.pumpAndSettle();

      expect(outcome, CartParkOutcome.held);
      final held = await rig.holdStore.readAll();
      expect(held, hasLength(1));
      expect(held.single.outletId, 'out_1');
      expect(held.single.lines.single.product.name, 'Kopi');
      expect(find.text('Keranjang kosong'), findsOneWidget);
    });

    // Held baskets belong to the outlet, not to a shift: the parked one is waiting on the till
    // that opens next, under the new shift, and resumes like any other.
    testWidgets('the parked basket can be resumed on the next till', (
      tester,
    ) async {
      final http = RoutedHttp();
      catalog(http);
      final rig = Rig(storedSession(signedIn));
      await pumpTill(tester, http, rig: rig);
      await tapProduct(tester, 'Kopi');
      await servicesOf(tester).cartParking.park();
      await tester.pumpAndSettle();
      await tester.pumpWidget(const SizedBox());

      catalog(http);
      await pumpTill(tester, http, rig: rig);
      await tester.tap(find.byKey(const Key('held-button')));
      await tester.pumpAndSettle();
      await tester.tap(find.text(l10n.heldResume));
      await tester.pumpAndSettle();

      expect(line('Kopi'), findsOneWidget);
    });

    // A sale on its way is recorded or queued whatever comes next; a held copy of its basket
    // could be sold a second time.
    testWidgets('does not park a basket whose sale is on its way', (
      tester,
    ) async {
      final http = RoutedHttp()..hold('/api/v1/pos/sales/checkout');
      catalog(http);
      final rig = Rig(storedSession(signedIn));
      await pumpTill(tester, http, rig: rig);
      await tapProduct(tester, 'Kopi');
      final services = servicesOf(tester);
      await tester.tap(find.byKey(const Key('pay')));
      await tester.pumpAndSettle();
      await tester.tap(find.byKey(const Key('confirm-payment')));
      await tester.pump();

      expect(await services.cartParking.park(), CartParkOutcome.paying);
      expect(await rig.holdStore.readAll(), isEmpty);

      http.release(
        '/api/v1/pos/sales/checkout',
        TransportResponse(
          status: 503,
          headers: const {'content-type': 'application/json'},
          body: '{}',
        ),
      );
      await tester.pumpAndSettle();
    });

    testWidgets('keeps nothing for an empty basket', (tester) async {
      final http = RoutedHttp();
      catalog(http);
      final rig = Rig(storedSession(signedIn));
      await pumpTill(tester, http, rig: rig);

      final outcome = await servicesOf(tester).cartParking.park();

      expect(outcome, CartParkOutcome.nothingToPark);
      expect(await rig.holdStore.readAll(), isEmpty);
    });

    testWidgets('closes the payment screen it is under first', (tester) async {
      final http = RoutedHttp();
      catalog(http);
      final rig = Rig(storedSession(signedIn));
      await pumpTill(tester, http, rig: rig);
      await tapProduct(tester, 'Kopi');
      final services = servicesOf(tester);
      await tester.tap(find.byKey(const Key('pay')));
      await tester.pumpAndSettle();

      final parking = services.cartParking.park();
      await tester.pumpAndSettle();

      expect(await parking, CartParkOutcome.held);
      expect(find.byType(PaymentScreen), findsNothing);
      expect(await rig.holdStore.readAll(), hasLength(1));
    });

    testWidgets('a sale refused for the shift leaves the payment screen and '
        'asks the gate to read the shift again', (tester) async {
      final http = RoutedHttp();
      catalog(http);
      http.respond(
        '/api/v1/pos/sales/checkout',
        TransportResponse(
          status: 422,
          headers: const {'content-type': 'application/json'},
          body: jsonEncode({
            'error': {
              'key': 'pos_shift_closed',
              'description': 'Shift sudah ditutup',
            },
          }),
        ),
      );
      await pumpTill(tester, http);
      await tapProduct(tester, 'Kopi');
      final services = servicesOf(tester);
      final before = services.shiftRejected.value;

      await tester.tap(find.byKey(const Key('pay')));
      await tester.pumpAndSettle();
      await tester.tap(find.byKey(const Key('confirm-payment')));
      await tester.pumpAndSettle();

      expect(find.byType(PaymentScreen), findsNothing);
      expect(find.text('Shift sudah ditutup'), findsNothing);
      expect(services.shiftRejected.value, before + 1);
      // The basket is still on the till for the gate to park.
      expect(find.text('Keranjang kosong'), findsNothing);
    });
  });

  // The till opened on the shift kept on the tablet, for want of a connection.
  group('selling on the kept shift', () {
    AppServices servicesOf(WidgetTester tester) =>
        AppScope.of(tester.element(find.byType(TillScreen)));

    testWidgets('says so in the status strip, with when it was read', (
      tester,
    ) async {
      final http = RoutedHttp();
      catalog(http);
      await pumpTill(tester, http, now: () => DateTime(2026, 12, 13, 9));

      servicesOf(tester).shiftKeptAt.value = DateTime(2026, 12, 13, 8, 5);
      await tester.pumpAndSettle();

      expect(find.text(l10n.tillStatusOfflineShift('08.05')), findsOneWidget);

      servicesOf(tester).shiftKeptAt.value = null;
      await tester.pumpAndSettle();

      expect(find.textContaining('Offline, memakai shift'), findsNothing);
    });

    testWidgets('asks the gate to read the shift again once a promotion sync '
        'reaches the server', (tester) async {
      final rig = Rig(storedSession(signedIn))
        ..pricingCacheStore = FakePricingCacheStore();
      final http = RoutedHttp()
        ..respond('/api/v1/pos/promotions', ok(<Object?>[]))
        ..respond('/api/v1/pos/price-adjustments', ok(<Object?>[]));
      catalog(http);

      await pumpTill(tester, http, rig: rig);

      expect(servicesOf(tester).shiftRecheck.value, greaterThan(0));
    });

    testWidgets('does not, while the promotion sync cannot reach it', (
      tester,
    ) async {
      final rig = Rig(storedSession(signedIn))
        ..pricingCacheStore = FakePricingCacheStore();
      final http = RoutedHttp()
        ..fail('/api/v1/pos/promotions')
        ..fail('/api/v1/pos/price-adjustments');
      catalog(http);

      await pumpTill(tester, http, rig: rig);

      expect(servicesOf(tester).shiftRecheck.value, 0);
    });

    testWidgets('asks again after the refresh button', (tester) async {
      final http = RoutedHttp();
      catalog(http);
      await pumpTill(tester, http);
      final services = servicesOf(tester);
      final before = services.shiftRecheck.value;

      catalog(http);
      http
        ..respond(settingsPath, ok({'require_shift': true}))
        ..respond(permissionsPath, ok(['pos.cashier.access']))
        ..respond(contactsPath, ok(<Object?>[]))
        ..respond(
          '/api/auth/me',
          ok({
            'user': {'id': 'user_1', 'name': 'Budi'},
          }),
        );
      unawaited(services.tillRefresh.refresh());
      await tester.pumpAndSettle();

      expect(services.shiftRecheck.value, before + 1);
    });
  });

  // SPEC §A.10 and §B: the till sells on a sales channel, picked offline from the synced list.
  group('sales channels at the till', () {
    const checkoutPath = '/api/v1/pos/sales/checkout';
    const langsung = POSSalesChannelItem(
      id: 'ch_direct',
      name: 'Langsung',
      isSystem: true,
    );
    const goFood = POSSalesChannelItem(
      id: 'ch_gofood',
      name: 'GoFood Kuta Utara',
    );
    const mayChange = ['pos.cashier.access', 'sales.sales_channel.override'];
    TransportResponse saleBody() => ok({
      'id': 'x1',
      'number': 'POS-0001',
      'shift_id': 's1',
      'outlet_id': 'out_1',
      'cashier_id': 'user_1',
      'transaction_date': '2026-09-20',
      'subtotal': 12000,
      'discount_amount': 0,
      'tax_amount': 0,
      'grand_total': 12000,
      'tendered_amount': 12000,
      'change_amount': 0,
      'status': 'POSTED',
      'created_at': '2026-09-20T03:00:00Z',
    });
    const tableAndQueue = POSPreferences(
      requireShift: false,
      showTableNumber: true,
      showQueueNumber: true,
    );

    PricingSnapshot channelPricing({
      List<POSSalesChannelItem> channels = const [langsung, goFood],
    }) => PricingSnapshot(
      priceAdjustments: POSPriceAdjustmentSyncResponse(
        enabled: true,
        generalCategoryId: 'umum',
        salesChannels: channels,
        defaultSalesChannelId: 'ch_direct',
        // Kopi is cheaper on GoFood, for every customer.
        priceRows: const [
          POSPriceCandidate(
            categoryId: 'umum',
            adjustmentId: 'adj_gofood',
            effectiveDate: '2026-01-01',
            productId: 'a',
            price: 12000,
            salesChannelId: 'ch_gofood',
          ),
        ],
      ),
    );

    Rig rigWith(PricingSnapshot snapshot) {
      final store = FakePricingCacheStore();
      store.write('comp_1', 'out_1', snapshot);
      return Rig(storedSession(signedIn))..pricingCacheStore = store;
    }

    final field = find.byKey(const Key('sales-channel-field'));

    /// Opens the detail sheet; its customer picker reads the contacts as it opens.
    Future<void> openDetail(WidgetTester tester, RoutedHttp http) async {
      http.respond(contactsPath, ok(<Object?>[]));
      await tester.tap(find.byKey(const Key('transaction-detail-row')));
      await tester.pumpAndSettle();
    }

    Future<void> pickGoFood(WidgetTester tester, RoutedHttp http) async {
      await openDetail(tester, http);
      await tester.tap(field);
      await tester.pumpAndSettle();
      await tester.tap(find.text('GoFood Kuta Utara').last);
      await tester.pumpAndSettle();
      await tester.tap(find.byKey(const Key('detail-done')));
      await tester.pumpAndSettle();
    }

    testWidgets('both syncs ask the server for the channels', (tester) async {
      final rig = Rig(storedSession(signedIn))
        ..pricingCacheStore = FakePricingCacheStore();
      final http = RoutedHttp()
        ..respond('/api/v1/pos/promotions', ok(<Object?>[]))
        ..respond('/api/v1/pos/price-adjustments', ok(<Object?>[]));
      catalog(http);

      await pumpTill(tester, http, rig: rig);

      for (final path in [
        '/api/v1/pos/promotions',
        '/api/v1/pos/price-adjustments',
      ]) {
        final asked = Uri.parse(
          http.calls.firstWhere((c) => c.path.startsWith(path)).path,
        ).queryParameters;
        expect(asked['sales_channels'], '1', reason: path);
        expect(asked['outlet_id'], 'out_1', reason: path);
      }
    });

    testWidgets('a channel picked in the detail reprices the line and the '
        'grid, and goes out with the sale', (tester) async {
      final http = RoutedHttp();
      catalog(http);
      http.respond(checkoutPath, saleBody());
      await pumpTill(
        tester,
        http,
        rig: rigWith(channelPricing()),
        granted: mayChange,
      );
      await tapProduct(tester, 'Kopi');
      expect(tester.widget<Text>(cartTotal).data, 'Rp 15.000');

      await pickGoFood(tester, http);

      expect(tester.widget<Text>(cartTotal).data, 'Rp 12.000');
      // The card: the channel's price, the selling price struck through beside it.
      expect(
        find.descendant(of: card('Kopi'), matching: find.text('Rp 12.000')),
        findsOneWidget,
      );
      final struck = tester.widget<Text>(
        find.descendant(of: card('Kopi'), matching: find.text('Rp 15.000')),
      );
      expect(struck.style!.decoration, TextDecoration.lineThrough);
      expect(
        tester
            .widget<PnBadge>(find.byKey(const Key('cart-sales-channel')))
            .text,
        'GoFood Kuta Utara',
      );

      await tester.tap(find.byKey(const Key('pay')));
      await tester.pumpAndSettle();
      await tester.tap(find.byKey(const Key('confirm-payment')));
      await tester.pumpAndSettle();

      final sent = jsonDecode(lastCheckout(http).body!) as Map<String, dynamic>;
      expect(sent['sales_channel_id'], 'ch_gofood');
    });

    testWidgets('a sale on the outlet default sends the default channel', (
      tester,
    ) async {
      final http = RoutedHttp();
      catalog(http);
      http.respond(checkoutPath, saleBody());
      await pumpTill(tester, http, rig: rigWith(channelPricing()));
      await tapProduct(tester, 'Kopi');

      expect(find.byKey(const Key('cart-sales-channel')), findsNothing);
      await tester.tap(find.byKey(const Key('pay')));
      await tester.pumpAndSettle();
      await tester.tap(find.byKey(const Key('confirm-payment')));
      await tester.pumpAndSettle();

      final sent = jsonDecode(lastCheckout(http).body!) as Map<String, dynamic>;
      expect(sent['sales_channel_id'], 'ch_direct');
    });

    testWidgets('a cashier without the permission sees the channel locked', (
      tester,
    ) async {
      final http = RoutedHttp();
      catalog(http);
      await pumpTill(tester, http, rig: rigWith(channelPricing()));

      await openDetail(tester, http);

      expect(field, findsOneWidget);
      expect(
        tester
            .widget<DropdownButton<String>>(
              find.descendant(
                of: field,
                matching: find.byType(DropdownButton<String>),
              ),
            )
            .onChanged,
        isNull,
      );
      expect(find.text(l10n.tillDetailSalesChannelLocked), findsOneWidget);
    });

    testWidgets('a grant of everything, as the owner has, opens the picker', (
      tester,
    ) async {
      final http = RoutedHttp();
      catalog(http);
      await pumpTill(
        tester,
        http,
        rig: rigWith(channelPricing()),
        granted: const ['*'],
      );

      await openDetail(tester, http);

      expect(find.text(l10n.tillDetailSalesChannelLocked), findsNothing);
    });

    testWidgets('an outlet with one channel has no picker', (tester) async {
      final http = RoutedHttp();
      catalog(http);
      await pumpTill(
        tester,
        http,
        rig: rigWith(channelPricing(channels: const [langsung])),
        granted: mayChange,
      );

      await openDetail(tester, http);

      expect(field, findsNothing);
    });

    // The layout with the longest names the till meets: the customer and the channel both cut,
    // the count, Meja, Antrian and the total whole (SPEC §B.2, §B.3).
    const shapes = {
      'tablet landscape': Size(1280, 800),
      'tablet portrait': Size(800, 1280),
      '360 dp phone': Size(360, 800),
      '412 dp phone': Size(412, 915),
    };
    for (final MapEntry(key: name, value: size) in shapes.entries) {
      for (final scale in const [1.0, 1.3]) {
        testWidgets('fits a $name at text ${scale}x with long names', (
          tester,
        ) async {
          final http = RoutedHttp();
          catalog(http);
          await pumpTill(
            tester,
            http,
            rig: rigWith(channelPricing()),
            granted: mayChange,
            size: size,
            textScale: scale,
            preferences: tableAndQueue,
          );
          await tapProduct(tester, 'Kopi');
          await tapProduct(tester, 'Teh');
          // Below the wide layout the cart is a sheet behind the bar.
          final phone = find.byType(CartPane).evaluate().isEmpty;
          if (phone) {
            await tester.tap(find.text(l10n.tillCartTitle));
            await tester.pumpAndSettle();
          }
          tester.widget<CartPane>(find.byType(CartPane)).detail
            ..pickCustomer(
              const TransactionDetail(
                customerId: 'c9',
                customerName: 'Putu Aditya Pratama',
              ),
            )
            ..setTableNumber('12')
            ..setQueueNumber('7')
            ..setSalesChannel('ch_gofood');
          await tester.pumpAndSettle();

          expect(tester.takeException(), isNull);
          // In the test font (twice Roboto's width) the phone sheet at 1.3 leaves no room.
          if (!phone || scale == 1.0) {
            expect(find.byKey(const Key('cart-sales-channel')), findsOneWidget);
          }
          // Whole at every width a till has, in real glyphs; the test font is twice as wide,
          // so on a phone they can be the one line the row falls back to.
          expect(find.textContaining('Meja: 12'), findsOneWidget);
          expect(find.textContaining('Antrian: 7'), findsOneWidget);
          expect(find.text('2 item'), findsWidgets);

          if (!phone) return;
          Navigator.of(tester.element(find.byType(CartPane))).pop();
          await tester.pumpAndSettle();

          expect(tester.takeException(), isNull);
          final mark = find.byKey(const Key('summary-sales-channel'));
          // The test font is about twice as wide as Roboto, so on the narrowest bar the count
          // leaves no room for the mark and it is left out rather than shown as an ellipsis.
          if (size.width >= 800) expect(mark, findsOneWidget);
          if (mark.evaluate().isNotEmpty) {
            expect(tester.widget<PnBadge>(mark).text, 'GoFood Kuta Utara');
            expect(
              tester.getTopRight(mark).dx,
              lessThanOrEqualTo(
                tester.getTopLeft(find.text(l10n.tillCartTitle)).dx,
              ),
            );
          }
          // The total is never what gives way.
          final total = find.text('Rp 20.000');
          expect(total, findsOneWidget);
          expect(
            tester.getTopRight(total).dx,
            lessThanOrEqualTo(
              tester.getTopLeft(find.text(l10n.tillCartTitle)).dx,
            ),
          );
        });
      }
    }

    testWidgets('the phone bar has no mark on the outlet default', (
      tester,
    ) async {
      final http = RoutedHttp();
      catalog(http);
      await pumpTill(
        tester,
        http,
        rig: rigWith(channelPricing()),
        size: const Size(360, 800),
      );
      await tapProduct(tester, 'Kopi');

      expect(find.byKey(const Key('summary-sales-channel')), findsNothing);
    });
  });

  group('product view toggle', () {
    Finder row(String name) =>
        find.ancestor(of: find.text(name), matching: find.byType(ProductRow));

    testWidgets('defaults to grid with one button that offers the list', (
      tester,
    ) async {
      final http = RoutedHttp();
      catalog(http);

      await pumpTill(tester, http);

      expect(find.byType(ProductCard), findsWidgets);
      expect(find.byType(ProductRow), findsNothing);
      expect(find.byKey(const Key('product-view-grid')), findsNothing);
      expect(find.byKey(const Key('product-view-list')), findsOneWidget);
    });

    testWidgets('tapping list shows rows and tapping a row adds to the cart', (
      tester,
    ) async {
      final http = RoutedHttp();
      catalog(http);

      await pumpTill(tester, http);
      await tester.tap(find.byKey(const Key('product-view-list')));
      await tester.pumpAndSettle();

      expect(find.byType(ProductRow), findsWidgets);
      expect(find.byType(ProductCard), findsNothing);

      await tester.tap(row('Kopi'));
      await tester.pump();

      expect(line('Kopi'), findsOneWidget);
    });

    for (final (size, beside) in const [
      (Size(800, 1280), false),
      (Size(1280, 800), true),
    ]) {
      testWidgets('at ${size.width.round()} dp one button switches, '
          '${beside ? 'beside the search' : 'on the category strip'}', (
        tester,
      ) async {
        final http = RoutedHttp();
        catalog(http);
        await pumpTill(tester, http, size: size);
        final search = find.byType(TextField).first;
        final grid = find.byKey(const Key('product-view-grid'));
        final list = find.byKey(const Key('product-view-list'));

        expect(grid, findsNothing);
        if (beside) {
          expect(tester.getCenter(list).dy, tester.getCenter(search).dy);
        } else {
          expect(
            tester.getTopLeft(list).dy,
            greaterThan(tester.getBottomLeft(search).dy),
          );
        }

        await tester.tap(list);
        await tester.pumpAndSettle();
        expect(find.byType(ProductRow), findsWidgets);
        expect(list, findsNothing);

        await tester.tap(grid);
        await tester.pumpAndSettle();
        expect(find.byType(ProductCard), findsWidgets);
        expect(tester.takeException(), isNull);
      });
    }

    // Two 48 px buttons beside the search left a phone 44 px to type in, so the switch is one
    // button, on the category strip.
    for (final size in const [Size(360, 800), Size(412, 915)]) {
      testWidgets(
        'on a ${size.width.round()} dp phone one button switches and the search keeps its room',
        (tester) async {
          final http = RoutedHttp();
          catalog(http);
          await pumpTill(tester, http, size: size);
          final search = find.byType(TextField).first;
          final grid = find.byKey(const Key('product-view-grid'));
          final list = find.byKey(const Key('product-view-list'));

          expect(grid, findsNothing);
          // Padding, the two header buttons and their gaps are all that stands beside it.
          expect(
            tester.getSize(search).width,
            moreOrLessEquals(size.width - 24 - 2 * 56, epsilon: 1),
          );
          expect(
            tester.getTopLeft(list).dy,
            greaterThan(tester.getBottomLeft(search).dy),
          );

          await tester.tap(list);
          await tester.pumpAndSettle();
          expect(find.byType(ProductRow), findsWidgets);
          expect(list, findsNothing);

          await tester.tap(grid);
          await tester.pumpAndSettle();
          expect(find.byType(ProductCard), findsWidgets);
          expect(tester.takeException(), isNull);
        },
      );
    }

    testWidgets('tapping list writes pos_product_view=list', (tester) async {
      final http = RoutedHttp();
      catalog(http);
      final rig = Rig(storedSession(signedIn));

      await pumpTill(tester, http, rig: rig);
      await tester.tap(find.byKey(const Key('product-view-list')));
      await tester.pumpAndSettle();

      expect(rig.preferences.values['pos_product_view'], 'list');
    });

    testWidgets('a stored list choice survives a restart', (tester) async {
      final http = RoutedHttp();
      catalog(http);
      final rig = Rig(storedSession(signedIn));
      rig.preferences.values['pos_product_view'] = 'list';
      await rig.productView.load();

      await pumpTill(tester, http, rig: rig);

      expect(find.byType(ProductRow), findsWidgets);
      expect(find.byType(ProductCard), findsNothing);
    });

    testWidgets('a corrupt stored view falls back to grid without crashing', (
      tester,
    ) async {
      final http = RoutedHttp();
      catalog(http);
      final rig = Rig(storedSession(signedIn));
      rig.preferences.values['pos_product_view'] = 'bogus';
      await rig.productView.load();

      await pumpTill(tester, http, rig: rig);

      expect(find.byType(ProductCard), findsWidgets);
      expect(find.byType(ProductRow), findsNothing);
      expect(tester.takeException(), isNull);
    });

    testWidgets('loading in list mode shows the list skeleton', (tester) async {
      final http = RoutedHttp();
      http.respond(categoriesPath, ok([]));
      http.respond(stockPath, ok({}));
      http.hold(productsPath);
      final rig = Rig(storedSession(signedIn));
      rig.preferences.values['pos_product_view'] = 'list';
      await rig.productView.load();

      await pumpTill(tester, http, rig: rig);

      expect(find.byKey(const Key('product-list-skeleton')), findsOneWidget);
    });
  });
  group('visits', () {
    const activityPath = '/api/v1/pos/activity-items';
    const checkoutPath = '/api/v1/pos/sales/checkout';
    final button = find.byKey(const Key('visits-button'));

    TransportResponse features() => ok([
      {'feature_id': 'feat_sales_commission', 'is_active': false},
      {'feature_id': 'feat_activity_schedule', 'is_active': true},
    ]);

    TransportResponse visits({
      bool enabled = true,
      int unpaid = 0,
      List<Object?> items = const [],
    }) => TransportResponse(
      status: 200,
      headers: const {'content-type': 'application/json'},
      body: jsonEncode({
        'data': {'enabled': enabled, 'items': items},
        'meta': {'unpaid_count': unpaid, 'next_cursor': null},
      }),
    );

    const visit = {
      'id': 'act_1',
      'type_name': 'Servis',
      'activity_date': '2026-09-20',
      'time': '09:00',
      'status': 'planned',
      'customer': null,
      'sales': null,
      'staff_name': 'Ayu',
      'sale_count': 0,
    };

    TransportResponse sale() => ok({
      'id': 'x1',
      'number': 'POS-0001',
      'shift_id': 's1',
      'outlet_id': 'out_1',
      'cashier_id': 'user_1',
      'transaction_date': '2026-09-20',
      'subtotal': 15000,
      'discount_amount': 0,
      'tax_amount': 0,
      'grand_total': 15000,
      'tendered_amount': 15000,
      'change_amount': 0,
      'status': 'POSTED',
      'created_at': '2026-09-20T03:00:00Z',
    });

    /// The till with the schedule add-on on, and [badge] as the first count it reads.
    Future<void> pumpWithSchedule(
      WidgetTester tester,
      RoutedHttp http,
      TransportResponse? badge, {
      Size size = const Size(1280, 800),
      double textScale = 1,
    }) async {
      http.respond(companyFeaturesPath, features());
      catalog(http);
      if (badge == null) {
        http.fail(activityPath);
      } else {
        http.respond(activityPath, badge);
      }
      await pumpTill(tester, http, size: size, textScale: textScale);
    }

    testWidgets('there is no button and no read without the add-on', (
      tester,
    ) async {
      final http = RoutedHttp();
      catalog(http);
      await pumpTill(tester, http);

      expect(button, findsNothing);
      expect(http.count(activityPath), 0);
    });

    testWidgets('the button counts the unpaid visits, on one add-on read', (
      tester,
    ) async {
      final http = RoutedHttp();
      await pumpWithSchedule(tester, http, visits(unpaid: 2));

      expect(
        find.descendant(of: button, matching: find.text(l10n.visitCount(2))),
        findsOneWidget,
      );
      expect(http.count(companyFeaturesPath), 1);
      expect(http.count(activityPath), 1);
    });

    testWidgets('there is no button when the server says it is off', (
      tester,
    ) async {
      final http = RoutedHttp();
      await pumpWithSchedule(tester, http, visits(enabled: false));

      expect(button, findsNothing);
    });

    testWidgets('a till opened offline keeps the button it had', (
      tester,
    ) async {
      final store = FakeTillCacheStore();
      final at = DateTime(2026, 9, 20);
      await store.write(
        'comp_1',
        'out_1',
        TillCache(activitySchedule: TillCachePart(value: true, savedAt: at)),
      );
      final http = RoutedHttp()
        ..fail(companyFeaturesPath)
        ..fail(receiptLogoPath);
      catalog(http);
      // The copy's own read of the catalogue, apart from the grid.
      http.fail(productsPath);
      await pumpTill(
        tester,
        http,
        rig: Rig(storedSession(signedIn))..tillCacheStore = store,
      );

      expect(button, findsOneWidget);
    });

    for (final (size, says) in const [
      (Size(360, 800), true),
      (Size(1280, 800), false),
    ]) {
      testWidgets('picking a visit at ${size.width} wide '
          '${says ? 'says so: the cart is hidden' : 'needs no notice'}', (
        tester,
      ) async {
        final http = RoutedHttp();
        await pumpWithSchedule(tester, http, visits(unpaid: 1), size: size);
        http.respond(activityPath, visits(unpaid: 1, items: [visit]));

        await tester.tap(button);
        await tester.pumpAndSettle();
        await tester.tap(find.byKey(const Key('activity-act_1')));
        await tester.pump();
        await tester.pump(const Duration(milliseconds: 500));

        expect(
          find.textContaining('Ditagihkan ke kunjungan: Servis'),
          findsOneWidget,
        );
        expect(
          find.byKey(const Key('cart-visit')),
          says ? findsNothing : findsOneWidget,
        );
        await tester.pumpAndSettle(const Duration(seconds: 10));
      });
    }

    testWidgets('a count that cannot be read stays quiet', (tester) async {
      final http = RoutedHttp();
      await pumpWithSchedule(tester, http, null);

      expect(
        find.descendant(of: button, matching: find.text(l10n.visit)),
        findsOneWidget,
      );
      expect(find.byType(SnackBar), findsNothing);
    });

    testWidgets('a server without the list of visits sells as it always did', (
      tester,
    ) async {
      final http = RoutedHttp();
      await pumpWithSchedule(
        tester,
        http,
        TransportResponse(
          status: 404,
          headers: const {'content-type': 'application/json'},
          body: jsonEncode({
            'error': {'key': 'endpoint_not_found', 'message': 'x'},
          }),
        ),
      );
      http.respond(checkoutPath, sale());

      expect(button, findsNothing);
      expect(find.byType(SnackBar), findsNothing);
      await tapProduct(tester, 'Kopi');
      await tester.tap(find.byKey(const Key('pay')));
      await tester.pumpAndSettle();
      await tester.tap(find.byKey(const Key('confirm-payment')));
      await tester.pumpAndSettle();

      final body = jsonDecode(lastCheckout(http).body!) as Map<String, dynamic>;
      expect(body, isNot(contains('activity_item_id')));
      expect(body, isNot(contains('from_queue')));
    });

    testWidgets('a picked visit goes with the sale, and the count is read '
        'again after it', (tester) async {
      final http = RoutedHttp();
      await pumpWithSchedule(tester, http, visits(unpaid: 1));
      http
        ..respond(activityPath, visits(unpaid: 1, items: [visit]))
        ..respond(checkoutPath, sale())
        ..respond(activityPath, visits());
      await tapProduct(tester, 'Kopi');

      await tester.tap(button);
      await tester.pumpAndSettle();
      await tester.tap(find.byKey(const Key('activity-act_1')));
      await tester.pumpAndSettle();
      expect(find.byKey(const Key('cart-visit')), findsOneWidget);

      await tester.tap(find.byKey(const Key('pay')));
      await tester.pumpAndSettle();
      await tester.tap(find.byKey(const Key('confirm-payment')));
      await tester.pumpAndSettle();

      final body = jsonDecode(lastCheckout(http).body!) as Map<String, dynamic>;
      expect(body['activity_item_id'], 'act_1');
      expect(http.count(activityPath), 3);
    });

    const chargesPath = '/api/v1/pos/activity-items/act_1';
    final billed = {...visit, 'charge_count': 2, 'paid': false};
    TransportResponse charges() => ok({
      'item': billed,
      'lines': [
        {
          'charge_id': 'ch_1',
          'product': kopi,
          'quantity': 0.5,
          'note': 'kiri',
          'sales': null,
        },
      ],
      'unavailable': [
        {'charge_id': 'ch_2', 'product_name': 'Busi'},
      ],
    });

    testWidgets('a visit with charges holds the basket, fills the cart, and '
        'each line pays its charge', (tester) async {
      final http = RoutedHttp();
      await pumpWithSchedule(tester, http, visits(unpaid: 1));
      http
        ..respond(activityPath, visits(unpaid: 1, items: [billed]))
        ..respond(chargesPath, charges())
        ..respond(checkoutPath, sale())
        ..respond(activityPath, visits());
      await tapProduct(tester, 'Teh');

      await tester.tap(button);
      await tester.pumpAndSettle();
      await tester.tap(find.byKey(const Key('activity-act_1')));
      await tester.pump();
      await tester.pump(const Duration(milliseconds: 500));

      expect(
        http.calls.map((c) => c.path),
        contains('$chargesPath?outlet_id=out_1&units=1'),
      );
      expect(
        find.textContaining(
          l10n.visitCartHeld('').split(' ').take(3).join(' '),
        ),
        findsOneWidget,
      );
      expect(
        find.textContaining(l10n.visitChargesUnavailable('Busi')),
        findsOneWidget,
      );
      expect(find.text(l10n.chargeLocked), findsOneWidget);
      expect(find.text(l10n.tillHeldCount(1)), findsOneWidget);
      await tester.pumpAndSettle(const Duration(seconds: 5));

      await tester.tap(find.byKey(const Key('pay')));
      await tester.pumpAndSettle();
      await tester.tap(find.byKey(const Key('confirm-payment')));
      await tester.pumpAndSettle();

      final body = jsonDecode(lastCheckout(http).body!) as Map<String, dynamic>;
      final line = (body['items'] as List).single as Map<String, dynamic>;
      expect(line['activity_charge_id'], 'ch_1');
      expect(line['quantity'], 0.5);
      expect(line['note'], 'kiri');
      expect(body['activity_item_id'], 'act_1');
      expect(body, isNot(contains('removed_charge_ids')));
    });

    testWidgets('charges that cannot be read leave the sale as it is', (
      tester,
    ) async {
      final http = RoutedHttp();
      await pumpWithSchedule(tester, http, visits(unpaid: 1));
      http
        ..respond(activityPath, visits(unpaid: 1, items: [billed]))
        ..fail(chargesPath);
      await tapProduct(tester, 'Teh');

      await tester.tap(button);
      await tester.pumpAndSettle();
      await tester.tap(find.byKey(const Key('activity-act_1')));
      await tester.pump();
      await tester.pump(const Duration(milliseconds: 500));

      expect(find.text(l10n.visitChargesLoadFailed), findsOneWidget);
      // The list is still there to try again.
      expect(find.byKey(const Key('activity-act_1')), findsOneWidget);
      expect(find.byKey(const Key('cart-visit')), findsNothing);
      await tester.pumpAndSettle(const Duration(seconds: 5));
    });

    testWidgets('a server that counts charges but cannot list them names the '
        'visit alone', (tester) async {
      final http = RoutedHttp();
      await pumpWithSchedule(tester, http, visits(unpaid: 1));
      http
        ..respond(activityPath, visits(unpaid: 1, items: [billed]))
        ..respond(
          chargesPath,
          TransportResponse(
            status: 404,
            headers: const {'content-type': 'application/json'},
            body: jsonEncode({
              'error': {'key': 'endpoint_not_found', 'message': 'x'},
            }),
          ),
        );
      await tapProduct(tester, 'Teh');

      await tester.tap(button);
      await tester.pumpAndSettle();
      await tester.tap(find.byKey(const Key('activity-act_1')));
      await tester.pumpAndSettle();

      expect(find.byKey(const Key('cart-visit')), findsOneWidget);
      expect(find.text(l10n.tillHeld), findsOneWidget);
    });

    testWidgets('the count is read again after the queue is sent', (
      tester,
    ) async {
      final http = RoutedHttp();
      await pumpWithSchedule(tester, http, visits(unpaid: 1));
      http
        ..respond('/api/v1/pos/shifts/active', ok(shift.toJson()))
        ..respond(checkoutPath, sale())
        ..respond(activityPath, visits());
      final services = AppScope.of(tester.element(find.byType(TillScreen)));
      await services.pendingSaleStore.enqueue(
        const PendingSale(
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
            items: [],
            payments: [POSTenderDTO(method: 'CASH', amount: 15000)],
          ),
          receipt: PendingSaleReceipt(
            subtotal: 15000,
            discountAmount: 0,
            taxAmount: 0,
            grandTotal: 15000,
            tenderedAmount: 15000,
            changeAmount: 0,
            items: [],
          ),
        ),
      );

      await services.queueSync.sync();
      await tester.pumpAndSettle();

      expect(http.count(activityPath), 2);
      expect(http.count(companyFeaturesPath), 1);
    });

    for (final size in const [
      Size(360, 800),
      Size(600, 960),
      Size(800, 1280),
      Size(1280, 800),
    ]) {
      testWidgets('the header fits at ${size.width} wide with large text', (
        tester,
      ) async {
        final http = RoutedHttp();
        await pumpWithSchedule(
          tester,
          http,
          visits(unpaid: 12),
          size: size,
          textScale: 1.6,
        );

        expect(tester.takeException(), isNull);
        expect(button, findsOneWidget);
        expect(tester.getSize(button).height, greaterThanOrEqualTo(44));
      });
    }
  });

  group('online bookings', () {
    const bookingInboxPath = '/api/v1/pos/booking-inbox';
    final button = find.byKey(const Key('booking-button'));
    late FakeSound sound;

    setUp(() => sound = FakeSound());

    Map<String, Object?> booking(String id) => {
      'id': id,
      'type_id': 't1',
      'type_name': 'Potong rambut',
      'branch_id': 'b1',
      'branch_name': 'Pusat',
      'status': 'requested',
      'name': 'Sari',
      'phone': '081234567890',
      'date': '2026-12-28',
      'start': '10:00',
      'can_answer': true,
    };

    TransportResponse inbox(List<String> ids, {bool enabled = true}) => ok({
      'enabled': enabled,
      'waiting_count': ids.length,
      'items': [for (final id in ids) booking(id)],
    });

    /// The till of a device with a sound, and what the app holds behind it.
    Future<AppServices> pumpWithSound(
      WidgetTester tester,
      RoutedHttp http, {
      Size size = const Size(1280, 800),
      double textScale = 1,
    }) async {
      catalog(http);
      final rig = Rig(storedSession(signedIn));
      rig
        ..sound = sound
        ..chimeSettings = BookingChimeSettings(rig.preferences);
      await pumpTill(tester, http, rig: rig, size: size, textScale: textScale);
      return AppScope.of(tester.element(find.byType(TillScreen)));
    }

    /// The server says [ids] are waiting, the way an event makes the app read them.
    Future<void> receive(
      WidgetTester tester,
      AppServices services,
      RoutedHttp http,
      TransportResponse answer,
    ) async {
      http.respond(bookingInboxPath, answer);
      await services.bookingInbox.refresh();
      await tester.pumpAndSettle();
    }

    Future<void> letNoticeGo(WidgetTester tester) async {
      await tester.pump(const Duration(seconds: 5));
      await tester.pumpAndSettle();
    }

    testWidgets('there is no button while the company takes none', (
      tester,
    ) async {
      final http = RoutedHttp();
      final services = await pumpWithSound(tester, http);
      expect(button, findsNothing);

      await receive(tester, services, http, inbox([], enabled: false));

      expect(button, findsNothing);
      expect(sound.played, isEmpty);
    });

    testWidgets('a new one rings once, is named, and opens from its notice', (
      tester,
    ) async {
      final http = RoutedHttp();
      final services = await pumpWithSound(tester, http);

      await receive(tester, services, http, inbox(['b1']));
      await receive(tester, services, http, inbox(['b1']));

      expect(sound.played, hasLength(1));
      expect(
        find.text(l10n.bookingArrived('Potong rambut, 28/12/2026, 10.00')),
        findsOneWidget,
      );
      expect(
        find.descendant(of: button, matching: find.text('1')),
        findsOneWidget,
      );
      expect(find.byTooltip(l10n.bookingButtonCount(1)), findsOneWidget);

      await tester.tap(find.text(l10n.bookingArrivedView));
      await tester.pumpAndSettle();
      expect(find.text(l10n.bookingInboxTitle), findsOneWidget);
      expect(find.byKey(const Key('booking-confirm-b1')), findsOneWidget);
    });

    testWidgets('the notice does not open a second list over the first', (
      tester,
    ) async {
      final http = RoutedHttp();
      final services = await pumpWithSound(tester, http);
      await receive(tester, services, http, inbox([]));
      await tester.tap(button);
      await tester.pumpAndSettle();

      await receive(tester, services, http, inbox(['b1']));
      await tester.tap(find.text(l10n.bookingArrivedView));
      await tester.pumpAndSettle();

      expect(find.text(l10n.bookingInboxTitle), findsOneWidget);
    });

    testWidgets('a device that cannot play the sound still tells', (
      tester,
    ) async {
      final http = RoutedHttp();
      final services = await pumpWithSound(tester, http);
      sound.failNext(SoundException('no audio device'));

      await receive(tester, services, http, inbox(['b1']));

      expect(tester.takeException(), isNull);
      expect(find.text(l10n.bookingArrivedView), findsOneWidget);
      await letNoticeGo(tester);
    });

    testWidgets('the button fits over the catalogue of a small tablet lying '
        'down', (tester) async {
      final http = RoutedHttp();
      final services = await pumpWithSound(
        tester,
        http,
        size: const Size(840, 1200),
        textScale: 1.6,
      );

      await receive(tester, services, http, inbox(['b1']));
      await letNoticeGo(tester);

      expect(tester.takeException(), isNull);
      expect(button.hitTestable(), findsOneWidget);
    });

    for (final size in const [
      Size(360, 800),
      Size(600, 960),
      Size(800, 1280),
      Size(1280, 800),
    ]) {
      testWidgets('the button fits beside the visits at ${size.width} wide '
          'with large text', (tester) async {
        final http = RoutedHttp()
          ..respond(
            companyFeaturesPath,
            ok([
              {'feature_id': 'feat_activity_schedule', 'is_active': true},
            ]),
          )
          ..respond(
            '/api/v1/pos/activity-items',
            TransportResponse(
              status: 200,
              headers: const {'content-type': 'application/json'},
              body: jsonEncode({
                'data': {'enabled': true, 'items': <Object?>[]},
                'meta': {'unpaid_count': 12, 'next_cursor': null},
              }),
            ),
          );
        final services = await pumpWithSound(
          tester,
          http,
          size: size,
          textScale: 1.6,
        );
        final search = find.byType(TextField).first;
        final before = tester.getSize(search).width;

        await receive(
          tester,
          services,
          http,
          inbox([for (var i = 0; i < 12; i++) 'b$i']),
        );
        await letNoticeGo(tester);

        expect(tester.takeException(), isNull);
        expect(find.byKey(const Key('visits-button')), findsOneWidget);
        expect(tester.getSize(button).height, greaterThanOrEqualTo(48));
        expect(
          find.descendant(of: button, matching: find.textContaining('12')),
          findsOneWidget,
        );
        if (size.width < 840) {
          // On the category strip: the search gives nothing up for it.
          expect(tester.getSize(search).width, before);
        } else {
          // Beside the search, next to the view switch, at the cost of one icon.
          final view = find.byKey(const Key('product-view-list'));
          expect(tester.getCenter(button).dy, tester.getCenter(search).dy);
          expect(tester.getTopLeft(button).dx, tester.getTopRight(view).dx + 8);
          expect(tester.getSize(search).width, closeTo(before - 56, 0.001));
        }
      });
    }
  });
}

const _digit = {
  '0': LogicalKeyboardKey.digit0,
  '1': LogicalKeyboardKey.digit1,
  '2': LogicalKeyboardKey.digit2,
  '3': LogicalKeyboardKey.digit3,
  '4': LogicalKeyboardKey.digit4,
  '5': LogicalKeyboardKey.digit5,
  '6': LogicalKeyboardKey.digit6,
  '7': LogicalKeyboardKey.digit7,
  '8': LogicalKeyboardKey.digit8,
  '9': LogicalKeyboardKey.digit9,
};
