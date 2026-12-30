/*
 * Copyright (c) Portalnesia - All Rights Reserved
 * Unauthorized copying of this file, via any medium is strictly prohibited
 * Proprietary and confidential
 * Written by Putu Aditya <aditya@portalnesia.com>
 */

import 'dart:convert';

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:pn_pos/src/pos_cart.dart';
import 'package:pn_pos/src/pos_hold.dart';
import 'package:pn_pos/src/pos_pricing_cache_fake.dart';
import 'package:pn_pos/src/pos_till_cache.dart';
import 'package:pn_pos/src/pos_till_cache_fake.dart';
import 'package:pn_types/src/api/transport.dart';
import 'package:pn_types/src/product.dart' as model;
import 'package:pos/app/app_scope.dart';
import 'package:pos/native/catalog/catalog_store.dart';
import 'package:pos/native/catalog/catalog_store_fake.dart';
import 'package:pos/native/scanner/scanner_port.dart';
import 'package:pos/native/sound/sound_fake.dart';
import 'package:pos/screens/payment/payment_screen.dart';
import 'package:pos/screens/till/cart_pane.dart';
import 'package:pos/screens/till/menu_options_sheet.dart';
import 'package:pos/screens/till/quick_product_sheet.dart';
import 'package:pos/screens/till/scan_camera_sheet.dart';
import 'package:pos/screens/till/till_screen.dart';
import 'package:pos/till/scan_sound.dart';

import '../../support/boot_rig.dart';
import '../../support/menu_options.dart';
import '../../support/routed_http.dart';
import 'till_menu_options_test.dart' show keyed, menuRig, pizzaJson;
import 'till_screen_test.dart'
    show
        byCodePath,
        cartTotal,
        catalog,
        codeOf,
        kopi,
        l10n,
        line,
        noSuchCode,
        page,
        productsPath,
        pumpTill,
        signedIn,
        tapProduct,
        teh,
        unitsPath;

// Scanning at the till, as a cashier does it: with a scanner, in the search field and with the
// camera. The order, the clock and the pace have their own tests (`scan_queue_test.dart`,
// `scan_lookup_test.dart`, `scan_buffer_test.dart`).

const catalogPath = '/api/v1/pos/catalog';
const checkoutPath = '/api/v1/pos/sales/checkout';
const narrow = Size(360, 800);

final box = {
  ...kopi,
  'units': [
    {
      'unit_id': 'unit_box',
      'quantity': 12,
      'sell_price': 170000,
      'unit': {'id': 'unit_box', 'name': 'Dus'},
    },
  ],
};

Rig till() => Rig(storedSession(signedIn));

/// A device that holds [products], from a server that has nothing newer.
Rig tillWithCopy(RoutedHttp http, List<Map<String, Object?>> products) {
  final store = FakeCatalogStore();
  store.write(
    'comp_1',
    CatalogCopy(
      version: 'v1',
      savedAt: DateTime.utc(2026, 9, 20),
      products: [for (final p in products) model.Product.fromJson(p)],
    ),
  );
  http.respond(catalogPath, ok({'version': 'v1', 'unchanged': true}));
  return till()..catalogStore = store;
}

void main() {
  var now = Duration.zero;
  Duration clock() => now;
  setUp(() => now = Duration.zero);

  /// The keys of [code] and the scanner's Enter, with no frame drawn between them.
  Future<void> scan(WidgetTester tester, String code) async {
    for (final digit in code.split('')) {
      now += const Duration(milliseconds: 2);
      await tester.sendKeyEvent(
        LogicalKeyboardKey(LogicalKeyboardKey.digit0.keyId + int.parse(digit)),
        character: digit,
      );
    }
    now += const Duration(milliseconds: 2);
    await tester.sendKeyEvent(LogicalKeyboardKey.enter);
  }

  Future<void> settle(WidgetTester tester) =>
      tester.pump(const Duration(milliseconds: 500));

  /// Lets every notice go, so no timer is left.
  Future<void> letGo(WidgetTester tester) =>
      tester.pumpAndSettle(const Duration(seconds: 11));

  group('one scan after another', () {
    testWidgets('ten without a pause are ten items', (tester) async {
      final http = RoutedHttp();
      catalog(http);
      await pumpTill(tester, http, clock: clock);
      for (var i = 0; i < 10; i++) {
        http.respond(byCodePath, codeOf(i.isEven ? kopi : teh));
      }

      for (var i = 0; i < 10; i++) {
        await scan(tester, '899100$i');
      }
      await settle(tester);

      expect(find.text('10 item'), findsOneWidget);
      expect(http.count(byCodePath), 10);
    });

    testWidgets('an unknown code in the middle stops none of the others', (
      tester,
    ) async {
      final http = RoutedHttp();
      final sound = FakeSound();
      catalog(http);
      await pumpTill(tester, http, rig: till()..sound = sound, clock: clock);
      http
        ..respond(byCodePath, codeOf(kopi))
        ..respond(byCodePath, noSuchCode)
        ..respond(byCodePath, codeOf(teh));

      await scan(tester, '8991001');
      await scan(tester, '8991002');
      await scan(tester, '8991003');
      await settle(tester);

      expect(find.text('2 item'), findsOneWidget);
      expect(line('Kopi'), findsOneWidget);
      expect(line('Teh'), findsOneWidget);
      expect(find.text(l10n.scanUnknown('8991002')), findsOneWidget);
      expect(sound.tones, [
        acceptedScanTone,
        refusedScanTone,
        acceptedScanTone,
      ]);
      await letGo(tester);
    });

    testWidgets('a slow server does not ring the item up twice', (
      tester,
    ) async {
      final http = RoutedHttp();
      catalog(http);
      final rig = tillWithCopy(http, [kopi, teh]);
      await pumpTill(tester, http, rig: rig, clock: clock);
      http.hold(byCodePath);

      await scan(tester, '8991234');
      await settle(tester);
      expect(line('Kopi'), findsNothing);
      await tester.pump(const Duration(seconds: 3));
      expect(find.text('1 item'), findsOneWidget);

      http.release(byCodePath, codeOf(kopi));
      await letGo(tester);
      expect(find.text('1 item'), findsOneWidget);
    });

    testWidgets('in a unit the item is sold in goes in as that unit', (
      tester,
    ) async {
      final http = RoutedHttp();
      catalog(http, products: [box]);
      await pumpTill(tester, http, clock: clock);
      http.respond(byCodePath, codeOf(box, unitId: 'unit_box', factor: 12));

      await scan(tester, '8991234');
      await settle(tester);

      expect(tester.widget<Text>(cartTotal).data, 'Rp 170.000');
      expect(
        find.descendant(of: line('Kopi'), matching: find.textContaining('Dus')),
        findsWidgets,
      );
    });

    testWidgets('an inactive item is refused by name', (tester) async {
      final http = RoutedHttp();
      catalog(http);
      await pumpTill(tester, http, clock: clock);
      http.respond(byCodePath, codeOf({...kopi, 'is_active': false}));

      await scan(tester, '8991234');
      await settle(tester);

      expect(find.text(l10n.scanInactive('Kopi')), findsOneWidget);
      expect(find.byType(CartLineTile), findsNothing);
      await letGo(tester);
    });

    testWidgets('the tablet shakes harder for a code that is refused', (
      tester,
    ) async {
      final shakes = <Object?>[];
      tester.binding.defaultBinaryMessenger.setMockMethodCallHandler(
        SystemChannels.platform,
        (call) async {
          if (call.method == 'HapticFeedback.vibrate') {
            shakes.add(call.arguments);
          }
          return null;
        },
      );
      addTearDown(
        () => tester.binding.defaultBinaryMessenger.setMockMethodCallHandler(
          SystemChannels.platform,
          null,
        ),
      );
      final http = RoutedHttp();
      catalog(http);
      await pumpTill(tester, http, clock: clock);
      http
        ..respond(byCodePath, codeOf(kopi))
        ..respond(byCodePath, noSuchCode);

      await scan(tester, '8991234');
      await scan(tester, '8990000');
      await settle(tester);

      expect(shakes, [
        'HapticFeedbackType.lightImpact',
        'HapticFeedbackType.heavyImpact',
      ]);
      await letGo(tester);
    });
  });

  group('without the server', () {
    testWidgets('a code is found in the copy, and one that is not says so', (
      tester,
    ) async {
      final http = RoutedHttp();
      catalog(http);
      final rig = tillWithCopy(http, [kopi]);
      await pumpTill(tester, http, rig: rig, clock: clock);
      http
        ..fail(byCodePath)
        ..fail(byCodePath);

      await scan(tester, '8991234');
      await scan(tester, '8990000');
      await settle(tester);

      expect(find.text('1 item'), findsOneWidget);
      expect(find.text(l10n.scanNotOnDevice('8990000')), findsOneWidget);
      expect(find.text(l10n.scanAddProduct), findsNothing);
      await letGo(tester);
    });

    testWidgets('a server from before the catalogue leaves the older copy in '
        'use', (tester) async {
      final http = RoutedHttp();
      catalog(http);
      http
        ..respond(catalogPath, refused(404, 'Not found'))
        ..respond(receiptLogoPath, ok(null));
      final older = FakeTillCacheStore();
      await older.write(
        'comp_1',
        'out_1',
        TillCache(
          products: TillCachePart(
            value: [model.Product.fromJson(kopi)],
            savedAt: DateTime.utc(2026, 9, 20),
          ),
        ),
      );
      final rig = till()
        ..tillCacheStore = older
        ..catalogStore = FakeCatalogStore();
      await pumpTill(tester, http, rig: rig, clock: clock);
      http.fail(byCodePath);

      await scan(tester, '8991234');
      await settle(tester);

      expect(line('Kopi'), findsOneWidget);
    });

    testWidgets('the till keeps every product when it opens', (tester) async {
      final http = RoutedHttp();
      catalog(http);
      http.respond(
        catalogPath,
        ok({
          'version': 'v2',
          'products': [kopi, teh],
        }),
      );
      final store = FakeCatalogStore();
      await pumpTill(tester, http, rig: till()..catalogStore = store);

      final kept = await store.read('comp_1');
      expect(kept?.version, 'v2');
      expect(kept?.products.map((p) => p.name), ['Kopi', 'Teh']);
    });

    testWidgets('a search that finds nothing offers no new product', (
      tester,
    ) async {
      final http = RoutedHttp();
      catalog(http);
      final rig = tillWithCopy(http, [kopi]);
      await pumpTill(tester, http, rig: rig);
      http.fail(productsPath);

      await tester.enterText(find.byType(TextField), 'Gula');
      await tester.pumpAndSettle(const Duration(seconds: 1));

      expect(find.text(l10n.tillNoProducts), findsOneWidget);
      expect(find.text(l10n.quickProductAddNamed('Gula')), findsNothing);
    });
  });

  for (final (name, size) in const [
    ('wide', Size(1280, 800)),
    ('narrow', narrow),
  ]) {
    testWidgets('emptying the cart waits for the codes being looked up, on a '
        '$name screen', (tester) async {
      final http = RoutedHttp();
      catalog(http);
      await pumpTill(tester, http, clock: clock, size: size);
      await tapProduct(tester, 'Teh');
      if (size == narrow) {
        await tester.tap(find.text(l10n.tillCartTitle));
        await tester.pumpAndSettle();
      }
      http.hold(byCodePath);
      await scan(tester, '8991234');

      await tester.tap(find.widgetWithText(TextButton, l10n.tillClearCart));
      await tester.pumpAndSettle();
      await tester.tap(find.widgetWithText(FilledButton, l10n.tillClearCart));
      await settle(tester);
      expect(line('Teh'), findsOneWidget);
      expect(find.text(l10n.scanWaiting(1)), findsOneWidget);

      http.release(byCodePath, codeOf(kopi));
      await tester.pumpAndSettle();
      expect(find.byType(CartLineTile), findsNothing);
      expect(find.text(l10n.scanWaiting(1)), findsNothing);
    });
  }

  group('Pay', () {
    testWidgets('waits for the codes still being looked up', (tester) async {
      final http = RoutedHttp();
      catalog(http);
      await pumpTill(tester, http, clock: clock);
      await tapProduct(tester, 'Teh');
      http.hold(byCodePath);
      await scan(tester, '8991234');

      await tester.tap(find.byKey(const Key('pay')));
      await settle(tester);
      expect(find.byType(PaymentScreen), findsNothing);
      expect(find.text(l10n.scanWaiting(1)), findsOneWidget);

      http.release(byCodePath, codeOf(kopi));
      await tester.pumpAndSettle();
      expect(find.byType(PaymentScreen), findsOneWidget);
      // Rp 8.000 and the Rp 15.000 that was still on its way.
      expect(find.textContaining('23.000'), findsWidgets);
    });

    testWidgets('is called off by a code that is refused', (tester) async {
      final http = RoutedHttp();
      catalog(http);
      await pumpTill(tester, http, clock: clock);
      await tapProduct(tester, 'Teh');
      http.hold(byCodePath);
      await scan(tester, '8990000');
      await tester.tap(find.byKey(const Key('pay')));
      await settle(tester);

      http.release(byCodePath, noSuchCode);
      await letGo(tester);

      expect(find.byType(PaymentScreen), findsNothing);
      expect(find.text(l10n.scanWaiting(1)), findsNothing);
    });

    testWidgets('is not pressed by the Enter of a scan, focused or not', (
      tester,
    ) async {
      final http = RoutedHttp();
      catalog(http);
      await pumpTill(tester, http, clock: clock);
      await tapProduct(tester, 'Teh');
      http.respond(byCodePath, codeOf(kopi));
      final label = find.descendant(
        of: find.byKey(const Key('pay')),
        matching: find.byType(Text),
      );
      Focus.of(tester.element(label.first)).requestFocus();
      await tester.pump();

      await scan(tester, '8991234');
      await tester.pumpAndSettle();

      expect(find.byType(PaymentScreen), findsNothing);
      expect(find.text('2 item'), findsOneWidget);
    });

    testWidgets('no code is read on the payment screen', (tester) async {
      final http = RoutedHttp();
      catalog(http);
      await pumpTill(tester, http, clock: clock);
      await tapProduct(tester, 'Teh');
      await tester.tap(find.byKey(const Key('pay')));
      await tester.pumpAndSettle();
      expect(find.byType(PaymentScreen), findsOneWidget);

      await scan(tester, '8991234');
      await tester.pumpAndSettle();
      await settle(tester);

      expect(http.count(byCodePath), 0);
      expect(http.count(checkoutPath), 0);
    });

    testWidgets(
      'a unit that changed closes the payment and shows on the line',
      (tester) async {
        final http = RoutedHttp();
        catalog(http, products: [box]);
        await pumpTill(tester, http, clock: clock);
        http.respond(byCodePath, codeOf(box, unitId: 'unit_box', factor: 12));
        await scan(tester, '8991234');
        await tester.pumpAndSettle();
        http
          ..respond(
            checkoutPath,
            TransportResponse(
              status: 422,
              headers: const {'content-type': 'application/json'},
              body: jsonEncode({
                'error': {
                  'description': 'Data tidak valid',
                  'details': [
                    {
                      'field': 'items[0].unit_factor',
                      'message': 'Isi Dus Kopi sekarang 24',
                    },
                  ],
                },
              }),
            ),
          )
          ..respond(
            productsPath,
            page([
              {
                ...box,
                'units': [
                  {...(box['units']! as List).first as Map, 'quantity': 24},
                ],
              },
            ]),
          );

        await tester.tap(find.byKey(const Key('pay')));
        await tester.pumpAndSettle();
        await tester.tap(find.byKey(const Key('confirm-payment')));
        await tester.pump();
        await tester.pump(const Duration(seconds: 1));

        expect(find.byType(PaymentScreen), findsNothing);
        expect(find.text('Isi Dus Kopi sekarang 24'), findsOneWidget);
        final asked = http.calls.lastWhere(
          (c) => c.path.startsWith('$productsPath?'),
        );
        expect(Uri.parse(asked.path).queryParameters['ids'], 'a');
        expect(find.text(l10n.unitTake('24')), findsOneWidget);
        await letGo(tester);

        await tester.tap(find.text(l10n.unitTake('24')));
        await tester.pump();
        expect(find.text(l10n.unitTake('24')), findsNothing);
        expect(find.text('1 item'), findsOneWidget);
      },
    );
  });

  testWidgets('the unit of a line is changed from its price', (tester) async {
    final http = RoutedHttp();
    catalog(http, products: [box]);
    await pumpTill(tester, http, clock: clock);
    await tapProduct(tester, 'Kopi');

    await tester.tap(keyed('line-unit-'));
    await tester.pumpAndSettle();
    await tester.tap(find.byKey(const Key('unit-choice-unit_box')));
    await tester.pumpAndSettle();

    expect(tester.widget<Text>(cartTotal).data, 'Rp 170.000');
  });

  testWidgets('a held basket opens with the units its products have now', (
    tester,
  ) async {
    final http = RoutedHttp();
    catalog(http, products: [box]);
    final now24 = {
      ...box,
      'units': [
        <String, Object?>{
          ...(box['units']! as List).first as Map<String, Object?>,
          'quantity': 24,
        },
      ],
    };
    final rig = tillWithCopy(http, [now24]);
    await rig.holdStore.writeAll([
      HeldOrder(
        id: 'h1',
        label: 'Meja 1',
        outletId: 'out_1',
        headerDiscount: 0,
        lines: [
          CartLine(
            id: 'l1',
            product: model.Product.fromJson(box),
            qty: 1,
            unitId: 'unit_box',
            unitFactor: 12,
          ),
        ],
        heldAt: '2026-09-21T03:00:00.000Z',
      ),
    ]);
    await pumpTill(tester, http, rig: rig);

    await tester.tap(find.byKey(const Key('held-button')));
    await tester.pumpAndSettle();
    await tester.tap(find.text(l10n.heldResume));
    await tester.pumpAndSettle();

    expect(find.text(l10n.unitTake('24')), findsOneWidget);
  });

  testWidgets('the price lists are asked for with their units', (tester) async {
    final http = RoutedHttp()
      ..fail('/api/v1/pos/promotions')
      ..fail('/api/v1/pos/price-adjustments');
    catalog(http);
    await pumpTill(
      tester,
      http,
      rig: till()..pricingCacheStore = FakePricingCacheStore(),
    );

    final asked = http.calls.singleWhere(
      (c) => c.path.startsWith('/api/v1/pos/price-adjustments'),
    );
    expect(Uri.parse(asked.path).queryParameters['units'], '1');
  });

  group('on a narrow screen', () {
    testWidgets('a scan goes in while the cart is open over the till, and not '
        'while a dialog is open over the cart', (tester) async {
      final http = RoutedHttp();
      catalog(http);
      await pumpTill(tester, http, clock: clock, size: narrow);
      await tapProduct(tester, 'Teh');
      await tester.tap(find.text(l10n.tillCartTitle));
      await tester.pumpAndSettle();
      http.respond(byCodePath, codeOf(kopi));

      await scan(tester, '8991234');
      await tester.pumpAndSettle();
      expect(line('Kopi'), findsOneWidget);

      await tester.tap(find.widgetWithText(TextButton, 'Kosongkan'));
      await tester.pumpAndSettle();
      await scan(tester, '8991234');
      await tester.pumpAndSettle();
      expect(http.count(byCodePath), 1);
    });
  });

  group('in the search field', () {
    testWidgets('a scan leaves nothing behind in the field, late keys '
        'included', (tester) async {
      final http = RoutedHttp();
      catalog(http);
      await pumpTill(tester, http, clock: clock);
      await tester.tap(find.byType(TextField));
      await tester.pump();
      http.respond(byCodePath, codeOf(kopi));
      final before = http.count(productsPath);

      await tester.enterText(find.byType(TextField), '89912');
      await scan(tester, '8991234');
      // The tablet hands the last characters to the field after the scan was read.
      await tester.enterText(find.byType(TextField), '34');
      await tester.pump();
      expect(
        tester.widget<TextField>(find.byType(TextField)).controller!.text,
        '',
      );
      await tester.pumpAndSettle(const Duration(seconds: 1));

      expect(find.text('1 item'), findsOneWidget);
      // The one ask is the code itself: the grid was never searched for it.
      expect(http.count(productsPath), before + 1);
    });

    testWidgets('a long number typed by hand is a barcode: a miss says so', (
      tester,
    ) async {
      final http = RoutedHttp();
      catalog(http);
      await pumpTill(tester, http);
      http.respond(byCodePath, noSuchCode);

      await tester.enterText(find.byType(TextField), '8990000000017');
      await tester.testTextInput.receiveAction(TextInputAction.done);
      await settle(tester);

      expect(find.text(l10n.scanUnknown('8990000000017')), findsOneWidget);
      await letGo(tester);
    });
  });

  testWidgets('an unknown code can be added as a product with that barcode', (
    tester,
  ) async {
    final http = RoutedHttp();
    catalog(http);
    await pumpTill(tester, http, clock: clock);
    final units = ok([
      {'id': 'unit_1', 'name': 'Pcs'},
    ]);
    http
      ..respond(byCodePath, noSuchCode)
      ..respond(unitsPath, units)
      ..respond(unitsPath, units);

    await scan(tester, '8990000');
    await settle(tester);
    await tester.tap(find.text(l10n.scanAddProduct));
    await tester.pumpAndSettle();

    final sheet = tester.widget<QuickProductSheet>(
      find.byType(QuickProductSheet),
    );
    expect(sheet.initialBarcode, '8990000');
    expect(sheet.initialName, '');
  });

  testWidgets('without the right to add products nothing is offered', (
    tester,
  ) async {
    final http = RoutedHttp();
    catalog(http);
    await pumpTill(
      tester,
      http,
      clock: clock,
      granted: const ['pos.cashier.access'],
    );
    http.respond(byCodePath, noSuchCode);

    await scan(tester, '8990000');
    await settle(tester);

    expect(find.text(l10n.scanUnknown('8990000')), findsOneWidget);
    expect(find.text(l10n.scanAddProduct), findsNothing);
    await letGo(tester);
  });

  group('the camera', () {
    Future<void> openCamera(WidgetTester tester) async {
      await tester.tap(find.byKey(const Key('scan-camera-button')));
      await tester.pumpAndSettle();
    }

    /// Two frames, which is what a read takes.
    Future<void> show(WidgetTester tester, Rig rig, String code) async {
      rig.scanner
        ..read(code)
        ..read(code);
      await settle(tester);
    }

    testWidgets('stays open for one item after another, and lists what did '
        'not go in', (tester) async {
      final http = RoutedHttp();
      final rig = till();
      catalog(http);
      await pumpTill(tester, http, rig: rig);
      http
        ..respond(byCodePath, codeOf(kopi))
        ..respond(byCodePath, codeOf({...teh, 'is_active': false}))
        ..respond(byCodePath, codeOf(teh));
      await openCamera(tester);
      expect(find.text(l10n.scanReady), findsOneWidget);
      expect(rig.scanner.formats, ScanFormat.values.toSet());

      await show(tester, rig, '8991001');
      expect(find.text(l10n.scanAdded('Kopi')), findsOneWidget);
      await show(tester, rig, '8991002');
      expect(find.text(l10n.scanInactive('Teh')), findsOneWidget);
      await show(tester, rig, '8991003');

      expect(find.text(l10n.scanAdded('Teh')), findsOneWidget);
      expect(find.text(l10n.scanCount(2)), findsOneWidget);
      expect(find.text(l10n.scanInactive('Teh')), findsOneWidget);

      await tester.tap(find.byKey(const Key('scan-done')));
      await tester.pumpAndSettle();
      expect(rig.scanner.isShowing, isFalse);
      expect(find.text('2 item'), findsOneWidget);
    });

    testWidgets('makes way for the options of a menu', (tester) async {
      final http = RoutedHttp();
      catalog(http, products: [pizzaJson]);
      http
        ..respond(
          '/api/v1/pos/menu-options',
          ok(jsonDecode(jsonEncode(menuOptions))),
        )
        ..respond(byCodePath, codeOf(pizzaJson));
      final rig = menuRig();
      await pumpTill(tester, http, rig: rig);
      await openCamera(tester);

      await show(tester, rig, '8995678');
      await tester.pumpAndSettle();

      expect(find.byType(ScanCameraSheet), findsNothing);
      expect(find.byType(MenuOptionsSheet), findsOneWidget);
    });

    testWidgets('says what to do when it may not be used', (tester) async {
      final http = RoutedHttp();
      final rig = till();
      catalog(http);
      await pumpTill(tester, http, rig: rig);
      await openCamera(tester);

      rig.scanner.fail(ScannerFailure.permissionDenied);
      await tester.pump();

      expect(find.text(l10n.scanCameraDenied), findsOneWidget);
    });

    testWidgets('has no button on a device without one', (tester) async {
      final http = RoutedHttp();
      catalog(http);
      await pumpTill(tester, http, rig: till()..scanner.isAvailable = false);

      expect(find.byKey(const Key('scan-camera-button')), findsNothing);
    });

    for (final (name, size) in const [
      ('phone', Size(360, 640)),
      ('tablet portrait', Size(800, 1280)),
      ('tablet landscape', Size(1280, 800)),
      ('small laptop', Size(1366, 768)),
    ]) {
      testWidgets('fits a $name with large text and a long list', (
        tester,
      ) async {
        final http = RoutedHttp();
        final rig = till();
        catalog(http);
        await pumpTill(tester, http, rig: rig, size: size, textScale: 1.6);
        await openCamera(tester);
        for (var i = 0; i < 6; i++) {
          http.respond(byCodePath, codeOf({...kopi, 'is_active': false}));
          await show(tester, rig, '899100$i');
        }

        expect(tester.takeException(), isNull);
        final done = tester.getRect(find.byKey(const Key('scan-done')));
        expect(done.bottom, lessThanOrEqualTo(size.height));
        expect(done.height, greaterThanOrEqualTo(48));
      });
    }
  });

  testWidgets('the store of the app is the one the till fills', (tester) async {
    final http = RoutedHttp();
    catalog(http);
    final rig = tillWithCopy(http, [kopi]);
    await pumpTill(tester, http, rig: rig);

    expect(
      AppScope.of(tester.element(find.byType(TillScreen))).catalogStore,
      same(rig.catalogStore),
    );
  });
}
