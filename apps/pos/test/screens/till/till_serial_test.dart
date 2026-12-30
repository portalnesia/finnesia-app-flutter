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
import 'package:pn_pos/src/pos_serial.dart';
import 'package:pn_pos/src/pos_serial_cache.dart';
import 'package:pn_pos/src/pos_serial_cache_fake.dart';
import 'package:pn_pos/src/pos_serial_warning.dart';
import 'package:pn_pos/src/pos_serial_warning_fake.dart';
import 'package:pn_types/src/api/transport.dart';
import 'package:pn_types/src/pos_serial.dart';
import 'package:pn_types/src/product.dart' as model;
import 'package:pn_types/src/pos_shift.dart';
import 'package:pos/app/app_scope.dart';
import 'package:pos/app/pos_app.dart';
import 'package:pos/l10n/app_localizations.dart';
import 'package:pos/preferences/app_preferences.dart';
import 'package:pos/printer/printer_service.dart';
import 'package:pos/screens/payment/done_screen.dart';
import 'package:pos/screens/queue/pending_sales_screen.dart';
import 'package:pos/screens/till/serial_number_sheet.dart';
import 'package:pos/screens/till/till_screen.dart';

import '../../support/boot_rig.dart';
import '../../support/routed_http.dart';
import 'till_screen_test.dart'
    show
        byCodePath,
        catalog,
        l10n,
        line,
        noSuchCode,
        openCartMore,
        permissionsPath,
        product,
        productsPath,
        pumpTill,
        signedIn,
        tapProduct;

// `plan/nomor-seri` (KONTRAK-POS-FLUTTER §5, §6, §7, §9): the till wired to the numbers. The rules
// are `pn_pos`'s and the dialog is its own widget, both tested on their own; here, that the till
// opens, checks, sends and refreshes them where the web till does (`pos-cart-page.tsx`).

const syncPath = '/api/v1/pos/serial-numbers';
const lookupPath = '/api/v1/pos/serial-numbers/lookup';
const checkoutPath = '/api/v1/pos/sales/checkout';

final hp = {
  ...product('hp', 'HP Samsung A15', 1000000),
  'serial_tracking': 'UNIQUE',
};
final obat = {...product('obat', 'Obat', 5000), 'serial_tracking': 'BATCH'};
final kopi = product('a', 'Kopi', 15000, sku: 'KOPI-1');

final hpProduct = model.Product.fromJson(hp);

POSSerialNumber imei(String number) => POSSerialNumber(
  serialNumberId: 'sn_$number',
  productId: 'hp',
  number: number,
  kind: SerialTracking.unique,
  quantity: 1,
);

POSSerialNumber lot(String number, num quantity, String expiry) =>
    POSSerialNumber(
      serialNumberId: 'sn_$number',
      productId: 'obat',
      number: number,
      kind: SerialTracking.batch,
      quantity: quantity,
      expiryDate: expiry,
    );

/// A rig whose device already holds a list (the add-on is on), or none ([on] false: off).
Rig serialRig({
  bool on = true,
  List<POSSerialNumber> numbers = const [],
  bool? required,
  Rig? base,
}) {
  final store = FakeSerialCacheStore();
  if (on) {
    store.write(
      'comp_1',
      'out_1',
      SerialCache(
        numbers: numbers,
        syncedAt: '2026-12-12T03:00:00Z',
        required: required,
      ),
    );
  }
  return (base ?? Rig(storedSession(signedIn)))
    ..serialCacheStore = store
    ..serialWarningStore = FakeSerialWarningStore();
}

/// The asks the serial sync made (the lookup is another path).
int syncs(RoutedHttp http) =>
    http.calls.where((c) => c.path.split('?').first == syncPath).length;

TransportResponse saleBody() => ok({
  'id': 'x1',
  'number': 'POS-0001',
  'shift_id': 's1',
  'outlet_id': 'out_1',
  'cashier_id': 'user_1',
  'transaction_date': '2026-09-20',
  'subtotal': 1000000,
  'discount_amount': 0,
  'tax_amount': 0,
  'grand_total': 1000000,
  'tendered_amount': 1000000,
  'change_amount': 0,
  'status': 'POSTED',
  'created_at': '2026-09-20T03:00:00Z',
});

Map<String, dynamic> sent(RoutedHttp http) =>
    jsonDecode(http.calls.lastWhere((c) => c.path == checkoutPath).body!)
        as Map<String, dynamic>;

/// Types [code] in the search field and presses Enter. The lookup answers no product.
Future<void> search(WidgetTester tester, RoutedHttp http, String code) async {
  http.respond(byCodePath, noSuchCode);
  // The grid may ask again for what was typed: a code that was refused stays in the field.
  http.fail(productsPath);
  await tester.enterText(find.byType(TextField).first, code);
  await tester.testTextInput.receiveAction(TextInputAction.done);
  await tester.pumpAndSettle();
}

Future<void> payExact(WidgetTester tester) async {
  await tester.tap(find.byKey(const Key('pay')));
  await tester.pumpAndSettle();
  await tester.tap(find.byKey(const Key('confirm-payment')));
  await tester.pumpAndSettle();
}

HeldOrder heldHp(String id, String label, List<String> numbers, String at) =>
    HeldOrder(
      id: id,
      label: label,
      outletId: 'out_1',
      headerDiscount: 0,
      lines: [
        CartLine(
          id: 'line_$id',
          product: hpProduct,
          qty: numbers.length,
          serials: [for (final n in numbers) CartSerial(number: n)],
        ),
      ],
      heldAt: at,
    );

void main() {
  group('a tap', () {
    testWidgets('on a phone opens its IMEI dialog', (tester) async {
      final http = RoutedHttp();
      catalog(http, products: [hp, kopi]);
      await pumpTill(tester, http, rig: serialRig());

      await tapProduct(tester, 'HP Samsung A15');
      await tester.pumpAndSettle();

      expect(find.byType(SerialNumberSheet), findsOneWidget);
    });

    testWidgets(
      'with the add-on off is a plain line: no dialog, no numbers row',
      (tester) async {
        final http = RoutedHttp();
        catalog(http, products: [hp, kopi]);
        await pumpTill(tester, http, rig: serialRig(on: false));

        await tapProduct(tester, 'HP Samsung A15');
        await tester.pumpAndSettle();

        expect(find.byType(SerialNumberSheet), findsNothing);
        expect(line('HP Samsung A15'), findsOneWidget);
        expect(
          find.byWidgetPredicate(
            (w) =>
                w.key is ValueKey<String> &&
                (w.key! as ValueKey<String>).value.startsWith('serial-open-'),
          ),
          findsNothing,
        );
      },
    );

    testWidgets('on a production-number product takes the nearest-expiry lot', (
      tester,
    ) async {
      final http = RoutedHttp();
      catalog(http, products: [obat]);
      await pumpTill(
        tester,
        http,
        rig: serialRig(
          numbers: [
            lot('LOT-LATE', 9, '2027-09-30'),
            lot('LOT-SOON', 9, '2027-01-31'),
          ],
        ),
      );

      await tapProduct(tester, 'Obat');
      await tester.pumpAndSettle();

      expect(find.byType(SerialNumberSheet), findsNothing);
      expect(
        find.descendant(
          of: line('Obat'),
          matching: find.textContaining('LOT-SOON'),
        ),
        findsOneWidget,
      );
    });

    testWidgets('on a production-number product says when the lots run short', (
      tester,
    ) async {
      final http = RoutedHttp();
      catalog(http, products: [obat]);
      await pumpTill(
        tester,
        http,
        rig: serialRig(numbers: [lot('LOT-1', 1, '2027-01-31')]),
      );

      await tapProduct(tester, 'Obat');
      await tapProduct(tester, 'Obat');
      await tester.pumpAndSettle();

      expect(
        find.text(l10n.serialAutofillShort('Obat', '1', '2')),
        findsOneWidget,
      );
    });

    group('on a bundle', () {
      final paket = {
        ...product('paket', 'Paket HP', 1200000),
        'type': 'BUNDLE',
      };
      const paketPath = '/api/v1/products/paket';

      testWidgets(
        'known to the sync opens its first component short of numbers',
        (tester) async {
          final http = RoutedHttp();
          catalog(http, products: [paket, kopi]);
          final rig = serialRig();
          await rig.serialCacheStore!.write(
            'comp_1',
            'out_1',
            const SerialCache(
              numbers: [],
              syncedAt: '2026-12-12T03:00:00Z',
              products: [],
              bundles: [
                POSSerialBundle(
                  productId: 'paket',
                  components: [
                    POSSerialBundleComponent(
                      productId: 'hp',
                      name: 'HP Samsung A15',
                      serialTracking: SerialTracking.unique,
                      quantity: 1,
                    ),
                  ],
                ),
              ],
            ),
          );
          await pumpTill(tester, http, rig: rig);

          await tapProduct(tester, 'Paket HP');
          await tester.pumpAndSettle();

          expect(find.byType(SerialNumberSheet), findsOneWidget);
          expect(
            find.text(l10n.serialComponentTitle('HP Samsung A15', 'Paket HP')),
            findsOneWidget,
          );
          expect(http.count(paketPath), 0);
        },
      );

      testWidgets('before the first sync reads its recipe from the bundle', (
        tester,
      ) async {
        final http = RoutedHttp();
        catalog(http, products: [paket, kopi]);
        http.respond(
          paketPath,
          ok({
            ...paket,
            'bundle_components': [
              {
                'product_id': 'hp',
                'type': 'INVENTORY',
                'quantity': 1,
                'product': {
                  'id': 'hp',
                  'name': 'HP Samsung A15',
                  'serial_tracking': 'UNIQUE',
                },
              },
            ],
          }),
        );
        await pumpTill(tester, http, rig: serialRig());

        await tapProduct(tester, 'Paket HP');
        await tester.pumpAndSettle();

        expect(http.count(paketPath), 1);
        expect(
          find.text(l10n.serialComponentTitle('HP Samsung A15', 'Paket HP')),
          findsOneWidget,
        );
      });

      testWidgets(
        'offline before the first sync goes in, and the till says the '
        'recipe is unknown',
        (tester) async {
          final http = RoutedHttp();
          catalog(http, products: [paket, kopi]);
          http.fail(paketPath);
          await pumpTill(tester, http, rig: serialRig());

          await tapProduct(tester, 'Paket HP');
          await tester.pumpAndSettle();

          expect(line('Paket HP'), findsOneWidget);
          expect(find.byType(SerialNumberSheet), findsNothing);
          expect(
            find.text(l10n.serialBundleRecipeUnknown('Paket HP')),
            findsOneWidget,
          );
        },
      );
    });
  });

  group('a scanned number', () {
    testWidgets('on the device list rings its phone up with it', (
      tester,
    ) async {
      final http = RoutedHttp();
      catalog(http, products: [hp, kopi]);
      await pumpTill(tester, http, rig: serialRig(numbers: [imei('IMEI-1')]));

      await search(tester, http, 'imei-1');

      expect(
        find.descendant(
          of: line('HP Samsung A15'),
          matching: find.textContaining('IMEI-1'),
        ),
        findsOneWidget,
      );
      expect(http.count(lookupPath), 0);
    });

    testWidgets('not on the device list is looked up on the server', (
      tester,
    ) async {
      final http = RoutedHttp();
      catalog(http, products: [hp, kopi]);
      await pumpTill(tester, http, rig: serialRig());
      http.respond(lookupPath, ok([imei('IMEI-7').toJson()]));

      await search(tester, http, 'IMEI-7');

      final asked = Uri.parse(
        http.calls.lastWhere((c) => c.path.startsWith(lookupPath)).path,
      );
      expect(asked.queryParameters, {'outlet_id': 'out_1', 'code': 'IMEI-7'});
      expect(
        find.descendant(
          of: line('HP Samsung A15'),
          matching: find.textContaining('IMEI-7'),
        ),
        findsOneWidget,
      );
    });

    testWidgets('offline rings up from the device list, and nothing else', (
      tester,
    ) async {
      final http = RoutedHttp();
      catalog(http, products: [hp, kopi]);
      await pumpTill(tester, http, rig: serialRig(numbers: [imei('IMEI-1')]));

      // The lookup finds no connection. Rung up, the field is cleared before the grid asks.
      http.fail(byCodePath);
      await tester.enterText(find.byType(TextField).first, 'IMEI-1');
      await tester.testTextInput.receiveAction(TextInputAction.done);
      await tester.pumpAndSettle();
      expect(
        find.descendant(
          of: line('HP Samsung A15'),
          matching: find.textContaining('IMEI-1'),
        ),
        findsOneWidget,
      );

      // Not on the list: offline, not looked up. Nothing is said, as for any name that was typed.
      http.fail(byCodePath);
      http.fail(productsPath);
      await tester.enterText(find.byType(TextField).first, 'IMEI-9');
      await tester.testTextInput.receiveAction(TextInputAction.done);
      await tester.pumpAndSettle();
      expect(http.count(lookupPath), 0);
      expect(find.text(l10n.scanNotOnDevice('IMEI-9')), findsNothing);
      expect(find.text('1 item'), findsOneWidget);
    });

    testWidgets('kept by a held basket is refused, saying where it is', (
      tester,
    ) async {
      final http = RoutedHttp();
      catalog(http, products: [hp, kopi]);
      final rig = serialRig(numbers: [imei('IMEI-1')]);
      await rig.holdStore.writeAll([
        heldHp('h1', 'Meja 1', ['IMEI-1'], '2026-09-21T03:00:00.000Z'),
      ]);
      await pumpTill(tester, http, rig: rig);

      await search(tester, http, 'IMEI-1');

      expect(find.text(l10n.serialDuplicateHeld('IMEI-1')), findsOneWidget);
      expect(line('HP Samsung A15'), findsNothing);
    });
  });

  testWidgets('the dialog keeps the scanner to itself', (tester) async {
    final http = RoutedHttp();
    catalog(http, products: [hp, kopi]);
    var now = Duration.zero;
    await pumpTill(tester, http, rig: serialRig(), clock: () => now);
    await tapProduct(tester, 'HP Samsung A15');
    await tester.pumpAndSettle();
    final before = http.count(productsPath);

    for (final c in '12345678'.split('')) {
      now += const Duration(milliseconds: 8);
      await tester.sendKeyEvent(
        LogicalKeyboardKey(LogicalKeyboardKey.digit0.keyId + int.parse(c)),
        character: c,
      );
    }
    now += const Duration(milliseconds: 8);
    await tester.sendKeyEvent(LogicalKeyboardKey.enter);
    await tester.pumpAndSettle();

    expect(http.count(productsPath), before);
    expect(find.byType(SerialNumberSheet), findsOneWidget);
  });

  group('Pay', () {
    testWidgets('waits for the IMEIs when the company requires them, and says '
        'which', (tester) async {
      final http = RoutedHttp();
      catalog(http, products: [hp, kopi]);
      await pumpTill(tester, http, rig: serialRig(required: true));
      await tapProduct(tester, 'HP Samsung A15');
      await tester.pumpAndSettle();
      await tester.tap(find.byKey(const Key('serial-cancel')));
      await tester.pumpAndSettle();

      final reason = l10n.serialPayMissing(
        l10n.serialKindUnique,
        'HP Samsung A15',
        '0',
        '1',
      );
      expect(find.text(reason), findsOneWidget);
      expect(
        tester.widget<FilledButton>(find.byKey(const Key('pay'))).onPressed,
        isNull,
      );
    });

    testWidgets('goes ahead without them when they are not required', (
      tester,
    ) async {
      final http = RoutedHttp();
      catalog(http, products: [hp, kopi]);
      http.respond(checkoutPath, saleBody());
      await pumpTill(tester, http, rig: serialRig(required: false));
      await tapProduct(tester, 'HP Samsung A15');
      await tester.pumpAndSettle();
      await tester.tap(find.byKey(const Key('serial-cancel')));
      await tester.pumpAndSettle();

      await payExact(tester);

      expect(find.byType(DoneScreen), findsOneWidget);
      // Known to the server as a numbered line without numbers.
      expect((sent(http)['items'] as List).single['serial_numbers'], isEmpty);
    });

    testWidgets('a part of a split bill short of its IMEIs is held back too', (
      tester,
    ) async {
      final http = RoutedHttp();
      catalog(http, products: [hp, kopi]);
      await pumpTill(tester, http, rig: serialRig(required: true));
      await tapProduct(tester, 'Kopi');
      await tapProduct(tester, 'HP Samsung A15');
      await tester.pumpAndSettle();
      await tester.tap(find.byKey(const Key('serial-cancel')));
      await tester.pumpAndSettle();

      await openCartMore(tester);
      await tester.tap(find.byKey(const Key('split-bill')));
      await tester.pumpAndSettle();
      await tester.tap(
        find.byTooltip(l10n.tillSplitBillIncrease('HP Samsung A15')),
      );
      await tester.pump();
      await tester.tap(find.byKey(const Key('split-pay')));
      await tester.pumpAndSettle();

      expect(find.byKey(const Key('confirm-payment')), findsNothing);
      expect(
        find.text(
          l10n.serialPayMissing(
            l10n.serialKindUnique,
            'HP Samsung A15',
            '0',
            '1',
          ),
        ),
        findsWidgets,
      );
    });
  });

  group('the checkout', () {
    testWidgets('sends the IMEIs while the add-on is on, and reads the numbers '
        'again after', (tester) async {
      final http = RoutedHttp();
      catalog(http, products: [hp, kopi]);
      http.respond(checkoutPath, saleBody());
      await pumpTill(tester, http, rig: serialRig(numbers: [imei('IMEI-1')]));
      await search(tester, http, 'IMEI-1');
      final before = syncs(http);

      await payExact(tester);

      expect((sent(http)['items'] as List).single['serial_numbers'], [
        {'number': 'IMEI-1'},
      ]);
      expect(syncs(http), before + 1);
    });

    testWidgets('sends no serial key at all while the add-on is off', (
      tester,
    ) async {
      final http = RoutedHttp();
      catalog(http, products: [hp, kopi]);
      http.respond(checkoutPath, saleBody());
      await pumpTill(tester, http, rig: serialRig(on: false));
      await tapProduct(tester, 'HP Samsung A15');
      await tester.pumpAndSettle();

      await payExact(tester);

      final item = (sent(http)['items'] as List).single as Map<String, dynamic>;
      expect(item.containsKey('serial_numbers'), isFalse);
    });

    testWidgets('a sale the queue sent makes the till read its numbers again', (
      tester,
    ) async {
      final http = RoutedHttp();
      catalog(http, products: [hp, kopi]);
      final rig = serialRig(numbers: [imei('IMEI-1')]);
      await pumpTill(tester, http, rig: rig);
      await search(tester, http, 'IMEI-1');
      http.fail(checkoutPath);
      await payExact(tester);
      expect(await rig.pendingSaleStore.readAll(), hasLength(1));
      // Queued, so nothing was sold yet: no read for it.
      final before = syncs(http);

      http.respond(activePath, ok(null));
      http.respond(checkoutPath, saleBody());
      final services = AppScope.of(tester.element(find.byType(DoneScreen)));
      await services.queueSync.sync();
      await tester.pumpAndSettle();

      expect(await rig.pendingSaleStore.readAll(), isEmpty);
      expect(syncs(http), before + 1);
    });
  });

  testWidgets('a merge with an IMEI in both baskets is refused, naming it', (
    tester,
  ) async {
    final http = RoutedHttp();
    catalog(http, products: [hp, kopi]);
    final rig = serialRig();
    await rig.holdStore.writeAll([
      heldHp('a', 'Meja 1', ['IMEI-1'], '2026-09-21T04:00:00.000Z'),
      heldHp('b', 'Meja 2', ['IMEI-1', 'IMEI-2'], '2026-09-21T03:00:00.000Z'),
    ]);
    await pumpTill(tester, http, rig: rig);
    final heldButton = find.byKey(const Key('held-button'));
    await tester.tap(heldButton);
    await tester.pumpAndSettle();
    await tester.tap(find.text(l10n.heldResume).first);
    await tester.pumpAndSettle();

    await tester.tap(heldButton);
    await tester.pumpAndSettle();
    await tester.tap(find.byKey(const Key('held-merge-b')));
    await tester.pumpAndSettle();
    await tester.tap(find.byKey(const Key('held-merge-confirm')));
    await tester.pumpAndSettle();

    expect(find.text(l10n.mergeSerialConflict('IMEI-1')), findsOneWidget);
    expect(await rig.holdStore.readAll(), hasLength(2));
  });

  group('Cetak Tagihan', () {
    Rig printerRig({required bool on}) => serialRig(
      on: on,
      base: Rig({
        ...storedSession(signedIn),
        printerKey: jsonEncode({'address': 'AA:BB', 'name': 'Kasir'}),
      }),
    );

    for (final on in [true, false]) {
      testWidgets(
        'prints the IMEIs of a resumed basket only while the add-on is '
        '${on ? 'on' : 'off'}',
        (tester) async {
          final http = RoutedHttp();
          catalog(http, products: [hp, kopi]);
          final rig = printerRig(on: on);
          await rig.holdStore.writeAll([
            heldHp('a', 'Meja 1', ['IMEI-1'], '2026-09-21T03:00:00.000Z'),
          ]);
          await pumpTill(tester, http, rig: rig);
          await tester.tap(find.byKey(const Key('held-button')));
          await tester.pumpAndSettle();
          await tester.tap(find.text(l10n.heldResume));
          await tester.pumpAndSettle();

          await openCartMore(tester);
          await tester.tap(find.byKey(const Key('print-bill')));
          await tester.pumpAndSettle();

          final text = utf8.decode(rig.printer.written.single);
          expect(text.contains('SN: IMEI-1'), on);
        },
      );

      testWidgets(
        'prints the IMEIs of a basket from the held list only while the add-on '
        'is ${on ? 'on' : 'off'}',
        (tester) async {
          final http = RoutedHttp();
          catalog(http, products: [hp, kopi]);
          final rig = printerRig(on: on);
          await rig.holdStore.writeAll([
            heldHp('a', 'Meja 1', ['IMEI-1'], '2026-09-21T03:00:00.000Z'),
          ]);
          await pumpTill(tester, http, rig: rig);
          await tester.tap(find.byKey(const Key('held-button')));
          await tester.pumpAndSettle();

          await tester.tap(find.byKey(const Key('held-bill-a')));
          await tester.pumpAndSettle();

          final text = utf8.decode(rig.printer.written.single);
          expect(text, contains('HP Samsung A15'));
          expect(text.contains('SN: IMEI-1'), on);
        },
      );
    }
  });

  // A new shift may sell from another warehouse (`didUpdateWidget`): the numbers are read again
  // for it, whole, not continued from the old warehouse's list.
  testWidgets('another shift with another warehouse reads its numbers whole', (
    tester,
  ) async {
    final http = RoutedHttp();
    catalog(http, products: [hp, kopi]);
    http.respond(
      syncPath,
      ok({
        'enabled': true,
        'warehouse_id': 'wh_1',
        'serial_numbers': [imei('IMEI-1').toJson()],
        'synced_at': '2026-12-12T03:00:00Z',
      }),
    );
    http.respond(
      syncPath,
      ok({
        'enabled': true,
        'warehouse_id': 'wh_2',
        'serial_numbers': <Object>[],
        'synced_at': '2026-12-12T03:01:00Z',
      }),
    );
    final shift = ValueNotifier(
      const POSShift(
        id: 's1',
        number: 'SH-0001',
        cashierId: 'user_1',
        outletId: 'out_1',
        openedAt: '2026-09-20T01:00:00Z',
        openingCash: 100000,
        totalSales: 0,
        totalTransactions: 0,
        warehouseId: 'wh_1',
      ),
    );
    addTearDown(shift.dispose);
    final rig = serialRig(on: false);
    tester.view.physicalSize = const Size(1280, 800);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.reset);
    http.respond(permissionsPath, ok(['pos.cashier.access']));
    await tester.pumpWidget(
      PosApp(
        boot: () => rig.bootWith(http: http),
        language: rig.language,
        theme: rig.theme,
        screens: (
          pairing: (_) => const Text('pairing'),
          login: (_) => const Text('login'),
          till: (_) => ValueListenableBuilder<POSShift>(
            valueListenable: shift,
            builder: (_, s, _) => TillScreen(shift: s),
          ),
        ),
      ),
    );
    await tester.pumpAndSettle();

    shift.value = shift.value.copyWith(id: 's2', warehouseId: 'wh_2');
    await tester.pumpAndSettle();

    final asked = [
      for (final c in http.calls)
        if (c.path.split('?').first == syncPath)
          Uri.parse(c.path).queryParameters,
    ];
    expect(asked, [
      {'outlet_id': 'out_1', 'warehouse_id': 'wh_1'},
      {'outlet_id': 'out_1', 'warehouse_id': 'wh_2'},
    ]);
    // The old warehouse's IMEI is no longer offered, and the new one's stock has none.
    http.respond(lookupPath, ok(<Object>[]));
    await search(tester, http, 'IMEI-1');
    expect(line('HP Samsung A15'), findsNothing);
  });

  // KONTRAK-POS-FLUTTER §10: figures in the till's sentences are written as the web's
  // `formatCount` writes them: in the till's number locale (`posNumberLocale`, the web's
  // company number locale, `id-ID` by default), whatever language the cashier reads.
  for (final language in AppLanguage.values) {
    testWidgets('a part of a unit reads 0,5 in ${language.name}', (
      tester,
    ) async {
      final http = RoutedHttp();
      catalog(http, products: [obat]);
      final rig = serialRig(
        numbers: [lot('LOT-1', 0.5, '2027-01-31')],
        required: true,
      );
      await rig.language.select(language);
      await pumpTill(tester, http, rig: rig);
      final words = lookupL10n(language.locale);

      await tapProduct(tester, 'Obat');
      await tester.pumpAndSettle();

      expect(
        find.text(words.serialAutofillShort('Obat', '0,5', '1')),
        findsOneWidget,
      );
      expect(
        find.text(
          words.serialPayMissing(words.serialKindBatch, 'Obat', '0,5', '1'),
        ),
        findsOneWidget,
      );
      expect(
        find.descendant(
          of: line('Obat'),
          matching: find.textContaining('LOT-1 x0,5'),
        ),
        findsOneWidget,
      );
      expect(
        find.descendant(
          of: line('Obat'),
          matching: find.text(words.serialLineMissing('0,5')),
        ),
        findsOneWidget,
      );
    });
  }

  testWidgets('the numbers the server dropped from a queued sale show in the '
      'queue', (tester) async {
    final http = RoutedHttp();
    catalog(http, products: [hp, kopi]);
    final rig = serialRig();
    final warnings = rig.serialWarningStore! as FakeSerialWarningStore;
    await warnings.put(
      const SerialWarningEntry(
        companyId: 'comp_1',
        clientRef: 'REF-1',
        saleId: 'x1',
        saleNumber: 'POS-0001',
        paidAt: '2026-09-20T03:00:00.000Z',
        itemNames: ['HP Samsung A15'],
        warnings: [
          POSSerialWarning(
            lineNo: 1,
            productId: 'hp',
            number: 'IMEI-2',
            code: 'serial_not_available',
          ),
        ],
      ),
    );
    await pumpTill(tester, http, rig: rig);

    Navigator.of(
      tester.element(find.byType(TillScreen)),
    ).push(MaterialPageRoute<void>(builder: (_) => const PendingSalesScreen()));
    await tester.pumpAndSettle();

    expect(find.text(l10n.serialWarnedStatus), findsOneWidget);
  });
}
