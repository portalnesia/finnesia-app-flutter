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
import 'package:pn_pos/src/format.dart';
import 'package:pn_types/src/native/printer_fake.dart';
import 'package:pn_types/src/native/printer_port.dart';
import 'package:pn_types/src/session.dart';
import 'package:pn_types/src/tenant.dart';
import 'package:pos/app/pos_app.dart';
import 'package:pos/l10n/app_localizations.dart';
import 'package:pos/printer/printer_service.dart';
import 'package:pos/screens/common/serial_warnings.dart';
import 'package:pos/screens/shift/sale_detail_sheet.dart';
import 'package:pn_pos/src/pos_serial_warning.dart';
import 'package:pn_pos/src/pos_serial_warning_fake.dart';
import 'package:pn_types/src/pos_serial.dart';

import '../../support/boot_rig.dart';
import '../../support/routed_http.dart';

// S11. What a cashier reads when a sale in the shift's list is tapped: the goods, the payments and
// the totals of one recorded sale. Behaviour from `pos-receipt.tsx` (what a receipt lists and
// when it lists it); the shape is this app's own, a sheet rather than a page, so the list the
// cashier came from stays where it was.
//
// Words come from the generated `L10n`, not from literals: the test should break when a sentence
// stops being shown, not when it is reworded.

final l10n = lookupL10n(const Locale('id'));

const salePath = '/api/v1/pos/sales/x1';
const outletPath = '/api/v1/outlets/out_1';
const permissionsPath = '/api/v1/team/my-permissions';

const kitchen = PrinterDevice(address: 'AA:BB', name: 'Dapur');

Map<String, Object?> line(
  String id, {
  String? name,
  String? description,
  num quantity = 1,
  num price = 15000,
  num? subtotal,
  num? total,
  num? discountPercent,
  num? discountAmount,
  String? note,
  Map<String, Object?>? category,
}) => {
  'id': id,
  'quantity': quantity,
  'price': price,
  'line_subtotal': subtotal ?? quantity * price,
  'line_total': total ?? subtotal ?? quantity * price,
  'discount_percent': ?discountPercent,
  'discount_amount': ?discountAmount,
  'description': ?description,
  'note': ?note,
  if (name != null)
    'product': {'id': 'p_$id', 'name': name, 'category': ?category},
};

Map<String, Object?> payment(String method, num amount, {String? reference}) =>
    {
      'id': 'pay_$method',
      'method': method,
      'amount': amount,
      'reference': ?reference,
    };

Map<String, Object?> sale({
  String status = 'POSTED',
  List<Map<String, Object?>>? items,
  List<Map<String, Object?>>? payments,
  num subtotal = 30000,
  num discount = 0,
  num discountPercent = 0,
  num tax = 0,
  num total = 30000,
  num tendered = 50000,
  num change = 20000,
  String? tableNumber,
  String? queueNumber,
  String? notes,
  bool invoice = true,
  Map<String, Object?>? activityItem,
}) => {
  'id': 'x1',
  'number': 'POS-0001',
  'shift_id': 's1',
  'outlet_id': 'out_1',
  'cashier_id': 'user_1',
  'transaction_date': '2026-09-20',
  'subtotal': subtotal,
  'discount_amount': discount,
  'discount_percent': discountPercent,
  'tax_amount': tax,
  'grand_total': total,
  'tendered_amount': tendered,
  'change_amount': change,
  'status': status,
  'created_at': '2026-09-20T03:00:00Z',
  'cashier': {'id': 'user_1', 'name': 'Budi'},
  'payments': payments ?? [payment('CASH', 30000)],
  'table_number': ?tableNumber,
  'queue_number': ?queueNumber,
  'notes': ?notes,
  'activity_item': ?activityItem,
  if (invoice)
    'invoice': {
      'items': items ?? [line('i1', name: 'Kopi Susu', quantity: 2)],
    },
};

final signedIn = paired.copyWith(
  user: const SessionUser(id: 'user_1', name: 'Budi'),
);

class _Host extends StatelessWidget {
  const _Host();

  @override
  Widget build(BuildContext context) => Scaffold(
    body: Builder(
      builder: (context) => Center(
        child: FilledButton(
          onPressed: () => showSaleDetailSheet(context, saleId: 'x1'),
          child: const Text('open sale'),
        ),
      ),
    ),
  );
}

Widget appWith(Rig rig, RoutedHttp http) => PosApp(
  boot: () => rig.bootWith(http: http),
  language: rig.language,
  theme: rig.theme,
  screens: (
    pairing: (_) => const Text('pairing'),
    login: (_) => const Text('login'),
    till: (_) => const _Host(),
  ),
);

void useSize(WidgetTester tester, Size size, double textScale) {
  tester.view.physicalSize = size;
  tester.view.devicePixelRatio = 1;
  tester.platformDispatcher.textScaleFactorTestValue = textScale;
  addTearDown(tester.view.reset);
  addTearDown(tester.platformDispatcher.clearTextScaleFactorTestValue);
}

/// Opens the sheet over the host, with [http] holding the answers.
Future<Rig> openSheet(
  WidgetTester tester,
  RoutedHttp http, {
  Size size = const Size(1280, 800),
  double textScale = 1,
  ThemeMode theme = ThemeMode.light,
  bool settle = true,
  PrinterDevice? savedPrinter,
  FakePrinter? printer,
  List<String>? granted = const ['pos.cashier.access', 'pos.sale.reprint'],
  PosSession? session,
  Widget Function(Widget app)? wrap,
}) async {
  useSize(tester, size, textScale);
  // What `team/my-permissions` answers. Null leaves it unanswered, for a test that queues its
  // own answer (a failure) or expects no question at all.
  if (granted != null) http.respond(permissionsPath, ok(granted));
  final stored = {
    ...storedSession(session ?? signedIn),
    if (savedPrinter != null)
      printerKey: jsonEncode({
        'address': savedPrinter.address,
        'name': savedPrinter.name,
      }),
  };
  final rig = Rig(stored);
  if (printer != null) rig.printer = printer;
  await rig.theme.select(theme);
  final app = appWith(rig, http);
  await tester.pumpWidget(wrap?.call(app) ?? app);
  await tester.pumpAndSettle();
  await tester.tap(find.text('open sale'));
  if (settle) {
    await tester.pumpAndSettle();
  } else {
    await tester.pump();
    await tester.pump();
  }
  return rig;
}

String money(num v) => formatCurrency(v);

void main() {
  group('what the sheet shows', () {
    testWidgets('puts what a menu was ordered with under it', (tester) async {
      final http = RoutedHttp()
        ..respond(
          salePath,
          ok(
            sale(
              items: [
                {
                  ...line('i1', name: 'Pizza', price: 50000),
                  'menu_choices': [
                    {'group': 'Permintaan', 'name': 'Tidak pedas'},
                  ],
                },
                {
                  ...line('i2', name: 'Telur', quantity: 2, price: 5000),
                  'parent_item_id': 'i1',
                },
                {
                  ...line('i3', name: 'Es Teh', price: 0),
                  'parent_item_id': 'i1',
                },
              ],
              subtotal: 60000,
              total: 60000,
            ),
          ),
        );

      await openSheet(tester, http);

      expect(find.textContaining('- Tidak pedas'), findsOneWidget);
      expect(
        tester.getTopLeft(find.text('+ Telur')).dx,
        greaterThan(tester.getTopLeft(find.text('Pizza')).dx),
      );
      expect(find.text(l10n.menuOptionsFree), findsOneWidget);
    });

    testWidgets('reads the one sale, once', (tester) async {
      final http = RoutedHttp()..respond(salePath, ok(sale()));

      await openSheet(tester, http);

      expect(http.count(salePath), 1);
    });

    testWidgets('names the sale, when it was made and by whom', (tester) async {
      final http = RoutedHttp()..respond(salePath, ok(sale()));

      await openSheet(tester, http);

      expect(find.text('POS-0001'), findsOneWidget);
      expect(find.text('Budi'), findsOneWidget);
      expect(find.textContaining('20 Sep 2026'), findsOneWidget);
    });

    testWidgets('names the unit of a line sold in another one', (tester) async {
      Map<String, Object?> mie(String id, Map<String, Object?> unit) => {
        ...line(id, quantity: 2, price: 110000),
        'product': {'id': 'mie', 'name': 'Mie $id', 'unit_id': 'bks'},
        ...unit,
      };
      final http = RoutedHttp()
        ..respond(
          salePath,
          ok(
            sale(
              items: [
                mie('a', {
                  'unit_id': 'dus',
                  'unit_factor': 40,
                  'unit': {'id': 'dus', 'name': 'Dus'},
                }),
                mie('b', {
                  'unit_id': 'bks',
                  'unit_factor': 1,
                  'unit': {'id': 'bks', 'name': 'Bungkus'},
                }),
              ],
              subtotal: 440000,
              total: 440000,
            ),
          ),
        );

      await openSheet(tester, http, size: const Size(320, 640));

      expect(find.text('2 Dus x ${money(110000)}'), findsOneWidget);
      expect(find.text('2 x ${money(110000)}'), findsOneWidget);
      expect(tester.takeException(), isNull);
    });

    testWidgets('lists each line with what was bought and what it cost', (
      tester,
    ) async {
      final http = RoutedHttp()
        ..respond(
          salePath,
          ok(
            sale(
              items: [
                line('i1', name: 'Kopi Susu', quantity: 2),
                line('i2', name: 'Roti Bakar', price: 12000),
              ],
              subtotal: 42000,
              total: 42000,
            ),
          ),
        );

      await openSheet(tester, http);

      expect(find.text('Kopi Susu'), findsOneWidget);
      expect(find.text('Roti Bakar'), findsOneWidget);
      expect(find.textContaining('2 x ${money(15000)}'), findsOneWidget);
      // The line's own total, in the amount column.
      expect(find.text(money(30000)), findsWidgets);
      expect(find.text(money(12000)), findsWidgets);
    });

    testWidgets(
      'shows a fractional quantity with a comma, as the receipt does',
      (tester) async {
        final http = RoutedHttp()
          ..respond(
            salePath,
            ok(
              sale(
                items: [line('i1', name: 'Gula', quantity: 1.5, price: 10000)],
              ),
            ),
          );

        await openSheet(tester, http);

        expect(find.textContaining('1,5 x ${money(10000)}'), findsOneWidget);
      },
    );

    testWidgets('shows a whole quantity the server sent as 2.0 as 2', (
      tester,
    ) async {
      // JSON `2.0` decodes to a double, and Dart would print `2.0 x`. The web app prints `2 x`.
      final http = RoutedHttp()
        ..respond(
          salePath,
          ok(sale(items: [line('i1', name: 'Kopi', quantity: 2.0)])),
        );

      await openSheet(tester, http);

      expect(find.textContaining('2 x ${money(15000)}'), findsOneWidget);
      expect(find.textContaining('2.0'), findsNothing);
    });

    testWidgets('falls back to the description, then to a word, for a line '
        'with no product name', (tester) async {
      final http = RoutedHttp()
        ..respond(
          salePath,
          ok(
            sale(
              items: [
                // An empty name is not a name: the receipt would print a blank line.
                line('i1', name: '', description: 'Bungkus'),
                line('i2', name: '', description: ''),
              ],
            ),
          ),
        );

      await openSheet(tester, http);

      expect(find.text('Bungkus'), findsOneWidget);
      expect(find.text(l10n.saleDetailUnknownProduct), findsOneWidget);
    });

    testWidgets('a line the customer got a discount on says how much', (
      tester,
    ) async {
      final http = RoutedHttp()
        ..respond(
          salePath,
          ok(
            sale(
              items: [
                line(
                  'i1',
                  name: 'Kopi Susu',
                  quantity: 2,
                  discountAmount: 3000,
                  subtotal: 27000, // 30000 less 3000
                  total: 27000,
                ),
              ],
              subtotal: 27000,
              total: 27000,
            ),
          ),
        );

      await openSheet(tester, http);

      expect(find.textContaining('-${money(3000)}'), findsOneWidget);
    });

    testWidgets('says the goods are not available when the sale came without '
        'its invoice', (tester) async {
      final http = RoutedHttp()..respond(salePath, ok(sale(invoice: false)));

      await openSheet(tester, http);

      expect(find.text(l10n.saleDetailNoItems), findsOneWidget);
    });

    testWidgets('shows the table, the queue number and the note only when '
        'there are ones', (tester) async {
      final http = RoutedHttp()..respond(salePath, ok(sale()));
      await openSheet(tester, http);
      expect(find.text(l10n.posTableNumber), findsNothing);
      expect(find.text(l10n.posQueueNumber), findsNothing);
      expect(find.text(l10n.saleDetailNotes), findsNothing);
      expect(find.text(l10n.visit), findsNothing);
    });

    testWidgets('names the visit the sale paid for', (tester) async {
      final http = RoutedHttp()
        ..respond(
          salePath,
          ok(
            sale(
              activityItem: {
                'id': 'act_1',
                'type_name': 'Servis',
                'activity_date': '2026-09-20',
                'time': '09:00',
                'staff_name': 'Ayu',
              },
            ),
          ),
        );

      await openSheet(tester, http, size: const Size(360, 800), textScale: 1.6);

      expect(find.text(l10n.visit), findsOneWidget);
      expect(find.text('Servis · 20/09/2026 · 09.00 · Ayu'), findsOneWidget);
      expect(tester.takeException(), isNull);
    });

    testWidgets('shows the table, the queue number and the note when there '
        'are ones', (tester) async {
      final http = RoutedHttp()
        ..respond(
          salePath,
          ok(sale(tableNumber: '12', queueNumber: 'A-45', notes: 'Tanpa es')),
        );

      await openSheet(tester, http);

      expect(find.text('12'), findsOneWidget);
      expect(find.text('A-45'), findsOneWidget);
      expect(find.text('Tanpa es'), findsOneWidget);
    });
  });

  group('the totals', () {
    testWidgets('shows the subtotal and the total, and no discount or tax '
        'row when there is none', (tester) async {
      final http = RoutedHttp()..respond(salePath, ok(sale()));

      await openSheet(tester, http);

      expect(find.text(l10n.tillSubtotal), findsOneWidget);
      expect(find.text(l10n.tillTotal), findsOneWidget);
      expect(find.text(l10n.tillDiscount), findsNothing);
      expect(find.text(l10n.saleDetailTax), findsNothing);
    });

    testWidgets('shows the discount and the tax when they are above zero', (
      tester,
    ) async {
      final http = RoutedHttp()
        ..respond(
          salePath,
          ok(sale(subtotal: 30000, discount: 2000, tax: 3080, total: 31080)),
        );

      await openSheet(tester, http);

      expect(find.text(l10n.tillDiscount), findsOneWidget);
      expect(find.text('-${money(2000)}'), findsOneWidget);
      expect(find.text(l10n.saleDetailTax), findsOneWidget);
      expect(find.text(money(3080)), findsOneWidget);
    });

    testWidgets('names the percent when the bill discount was one', (
      tester,
    ) async {
      final http = RoutedHttp()
        ..respond(
          salePath,
          ok(
            sale(
              subtotal: 30000,
              discount: 3000,
              discountPercent: 10,
              total: 27000,
            ),
          ),
        );

      await openSheet(tester, http);

      expect(find.text('Diskon (10%)'), findsOneWidget);
      expect(find.text('-${money(3000)}'), findsOneWidget);
      expect(find.text(l10n.tillDiscount), findsNothing);
    });

    testWidgets('shows the note of a line under its quantity and price', (
      tester,
    ) async {
      final http = RoutedHttp()
        ..respond(
          salePath,
          ok(
            sale(
              items: [
                line('i1', name: 'Nasi Goreng', note: 'tidak pedas'),
                line('i2', name: 'Es Teh'),
              ],
            ),
          ),
        );

      await openSheet(tester, http);

      expect(find.textContaining('Catatan: tidak pedas'), findsOneWidget);
      expect(find.textContaining('Catatan:'), findsOneWidget);
    });
  });

  // Contract §6 (T29): the sheet tells discounts the way the receipt does, never as a formula.
  group('promotions and the starting discount', () {
    Map<String, Object?> promotedSale() => {
      ...sale(subtotal: 16758, discount: 6000, total: 10758),
      'invoice': {
        'items': [
          {
            ...line('i1', name: 'Kopi Susu', quantity: 2, price: 10000),
            'line_subtotal': 16758,
            'line_total': 16758,
            'discount_formula': '10+5+2',
            'manual_discount_formula': '5+2',
            'initial_discount_formula': '5',
            'initial_discount_source': 'ADJUSTMENT',
            'initial_discount_label': 'Grosir',
            'promotions': [
              {
                'id': 't1',
                'invoice_id': 'inv_1',
                'invoice_item_id': 'i1',
                'promotion_id': 'prm_1',
                'promotion_name': 'Promo Kopi',
                'sequence': 1,
                'formula': '10',
                'discount_amount': 2000,
              },
            ],
          },
        ],
        'promotion_discount_amount': 5000,
        'promotions': [
          {
            'id': 't2',
            'invoice_id': 'inv_1',
            'invoice_item_id': null,
            'promotion_id': 'prm_t',
            'promotion_name': 'Belanja Hemat',
            'sequence': 1,
            'formula': '#5000',
            'discount_amount': 5000,
          },
        ],
      },
    };

    testWidgets('names each part of a line discount with its rupiah', (
      tester,
    ) async {
      final http = RoutedHttp()..respond(salePath, ok(promotedSale()));

      await openSheet(tester, http);

      expect(find.textContaining('Promo Kopi -${money(2000)}'), findsOneWidget);
      expect(
        find.textContaining('Diskon Grosir 5% -${money(900)}'),
        findsOneWidget,
      );
      expect(find.textContaining('Diskon (2%) -${money(342)}'), findsOneWidget);
      expect(find.textContaining('10+5+2'), findsNothing);
    });

    testWidgets(
      'names the transaction promotion and leaves the cashier its own '
      'bill discount',
      (tester) async {
        final http = RoutedHttp()..respond(salePath, ok(promotedSale()));

        await openSheet(tester, http);

        expect(find.text('Belanja Hemat'), findsOneWidget);
        expect(find.text('-${money(5000)}'), findsOneWidget);
        expect(find.text(l10n.tillDiscount), findsOneWidget);
        expect(find.text('-${money(1000)}'), findsOneWidget);
        expect(find.text('-${money(6000)}'), findsNothing);
      },
    );

    // Like the web print controls: a source this build does not know is told by the label the
    // server stored, as a price adjustment is.
    testWidgets('a starting discount from a source this build does not know is '
        'told by its label', (tester) async {
      final unknown = promotedSale();
      final invoice = unknown['invoice']! as Map<String, Object?>;
      final item = (invoice['items']! as List).single as Map<String, Object?>;
      final http = RoutedHttp()
        ..respond(
          salePath,
          ok({
            ...unknown,
            'invoice': {
              ...invoice,
              'items': [
                {...item, 'initial_discount_source': 'LOYALTY'},
              ],
            },
          }),
        );

      await openSheet(tester, http);

      expect(
        find.textContaining('Diskon Grosir 5% -${money(900)}'),
        findsOneWidget,
      );
    });
  });

  group('an old line with a tiered discount', () {
    testWidgets('tells the tiered discount in words with its rupiah', (
      tester,
    ) async {
      final http = RoutedHttp()
        ..respond(
          salePath,
          ok(
            sale(
              items: [
                {
                  ...line(
                    'i1',
                    name: 'Nasi Goreng',
                    quantity: 3,
                    price: 10000,
                    discountAmount: 1100,
                    subtotal: 28900,
                  ),
                  'discount_formula': '2+#1500',
                },
              ],
              subtotal: 28900,
              total: 28900,
            ),
          ),
        );

      await openSheet(tester, http);

      expect(
        find.textContaining('Diskon (2% + Rp 1.500) -${money(1100)}'),
        findsOneWidget,
      );
      expect(find.textContaining('#1500'), findsNothing);
    });
  });

  // The receipt's rule: the tax already inside a tax-inclusive price is reported as included,
  // never as a "Pajak" row on top of prices that hold it.
  group('tax inside the price', () {
    Map<String, Object?> taxed(
      String id, {
      required bool inclusive,
      required num tax,
      required num total,
    }) => {
      ...line(id, name: 'Barang $id', price: total, subtotal: total - tax),
      'line_total': total,
      'is_tax_inclusive': inclusive,
      'line_tax': tax,
    };

    testWidgets('a tax-inclusive sale says the tax is included, with no tax '
        'row', (tester) async {
      final http = RoutedHttp()
        ..respond(
          salePath,
          ok(
            sale(
              items: [taxed('i1', inclusive: true, tax: 4955, total: 50000)],
              subtotal: 45045,
              tax: 4955,
              total: 50000,
            ),
          ),
        );

      await openSheet(tester, http);

      expect(find.text(l10n.receiptTaxIncludedNote), findsOneWidget);
      expect(find.text(money(4955)), findsOneWidget);
      expect(find.text(l10n.saleDetailTax), findsNothing);
    });

    testWidgets('a mixed sale shows only the added tax as tax, with the '
        'included part under it', (tester) async {
      final http = RoutedHttp()
        ..respond(
          salePath,
          ok(
            sale(
              items: [
                taxed('i1', inclusive: true, tax: 4955, total: 50000),
                taxed('i2', inclusive: false, tax: 1100, total: 11100),
              ],
              subtotal: 55045,
              tax: 6055,
              total: 61100,
            ),
          ),
        );

      await openSheet(tester, http);

      expect(find.text(money(6055)), findsNothing);
      final added = tester.getTopLeft(find.text(l10n.saleDetailTax)).dy;
      final included = tester
          .getTopLeft(find.text(l10n.receiptTaxIncludedNote))
          .dy;
      final total = tester.getTopLeft(find.text(l10n.tillTotal)).dy;
      expect(added, lessThan(included));
      expect(included, lessThan(total));
      expect(
        tester.getTopLeft(find.text(money(1100))).dy,
        moreOrLessEquals(added, epsilon: 2),
      );
      expect(
        tester.getTopLeft(find.text(money(4955))).dy,
        moreOrLessEquals(included, epsilon: 2),
      );
    });
  });

  group('the payments', () {
    testWidgets('a single cash payment shows what was received and the '
        'change', (tester) async {
      final http = RoutedHttp()..respond(salePath, ok(sale()));

      await openSheet(tester, http);

      expect(find.text(l10n.posTenderMethodCASH), findsOneWidget);
      expect(find.text(l10n.saleDetailTendered), findsOneWidget);
      expect(find.text(money(50000)), findsOneWidget);
      expect(find.text(l10n.posChangeDue), findsOneWidget);
      expect(find.text(money(20000)), findsOneWidget);
    });

    testWidgets('a single transfer shows neither received nor change: the '
        'customer did not hand over cash', (tester) async {
      final http = RoutedHttp()
        ..respond(
          salePath,
          ok(
            sale(
              payments: [payment('TRANSFER', 30000, reference: 'TRX-99')],
              tendered: 30000,
              change: 0,
            ),
          ),
        );

      await openSheet(tester, http);

      expect(find.text(l10n.posTenderMethodTRANSFER), findsOneWidget);
      expect(find.text('TRX-99'), findsOneWidget);
      expect(find.text(l10n.saleDetailTendered), findsNothing);
      expect(find.text(l10n.posChangeDue), findsNothing);
    });

    testWidgets('a split sale lists every payment, and the change once when '
        'cash was one of them', (tester) async {
      final http = RoutedHttp()
        ..respond(
          salePath,
          ok(
            sale(
              payments: [payment('CASH', 10000), payment('QRIS', 20000)],
              tendered: 40000,
              change: 10000,
            ),
          ),
        );

      await openSheet(tester, http);

      expect(find.text(l10n.posTenderMethodCASH), findsOneWidget);
      expect(find.text(l10n.posTenderMethodQRIS), findsOneWidget);
      expect(find.text(money(10000)), findsNWidgets(2)); // cash and change
      expect(find.text(l10n.posChangeDue), findsOneWidget);
      // `tendered_amount` totals every method, so "received" would be a wrong figure here.
      expect(find.text(l10n.saleDetailTendered), findsNothing);
    });

    // GIRO is off the till but keeps a translation of its own, as on the web
    // (`posMethodLabel`): a sale recorded with it still reads in the cashier's words.
    testWidgets(
      'names a method this build no longer offers in the cashier words',
      (tester) async {
        final http = RoutedHttp()
          ..respond(
            salePath,
            ok(
              sale(
                payments: [payment('GIRO', 30000)],
                tendered: 30000,
                change: 0,
              ),
            ),
          );

        await openSheet(tester, http);

        expect(find.text(l10n.posTenderMethodGIRO), findsOneWidget);
      },
    );

    testWidgets('names a method the company added as the server named it', (
      tester,
    ) async {
      final http = RoutedHttp()
        ..respond(
          salePath,
          ok(
            sale(
              payments: [
                {...payment('01JPM', 30000), 'method_name': 'Dompet Toko'},
              ],
              tendered: 30000,
              change: 0,
            ),
          ),
        );

      await openSheet(tester, http);

      expect(find.text('Dompet Toko'), findsOneWidget);
      expect(find.text('01JPM'), findsNothing);
    });

    testWidgets('prints an added method nothing names as its code', (
      tester,
    ) async {
      final http = RoutedHttp()
        ..respond(
          salePath,
          ok(
            sale(
              payments: [payment('01JPM', 30000)],
              tendered: 30000,
              change: 0,
            ),
          ),
        );

      await openSheet(tester, http);

      expect(find.text('01JPM'), findsOneWidget);
    });

    testWidgets('a sale with no payments loaded lists none and shows no '
        'change', (tester) async {
      final json = sale()..remove('payments');
      final http = RoutedHttp()..respond(salePath, ok(json));

      await openSheet(tester, http);

      expect(find.text(l10n.saleDetailPayments), findsNothing);
      expect(find.text(l10n.posChangeDue), findsNothing);
    });
  });

  group('a voided sale', () {
    testWidgets('says so in words', (tester) async {
      final http = RoutedHttp()..respond(salePath, ok(sale(status: 'VOID')));

      await openSheet(tester, http);

      expect(find.text(l10n.saleDetailVoided), findsOneWidget);
    });

    testWidgets('a posted sale does not', (tester) async {
      final http = RoutedHttp()..respond(salePath, ok(sale()));

      await openSheet(tester, http);

      expect(find.text(l10n.saleDetailVoided), findsNothing);
    });
  });

  group('while it reads, and when it cannot', () {
    testWidgets('says it is loading', (tester) async {
      final http = RoutedHttp()..hold(salePath);

      await openSheet(tester, http, settle: false);

      expect(find.text(l10n.commonLoading), findsOneWidget);

      http.release(salePath, ok(sale()));
      await tester.pumpAndSettle();
    });

    testWidgets('a failed read says so and offers to try again, and trying '
        'again reads it again', (tester) async {
      final http = RoutedHttp()
        ..respond(salePath, refused(500, 'Gagal'))
        ..respond(salePath, ok(sale()));

      await openSheet(tester, http);

      expect(find.text('Gagal'), findsOneWidget);
      expect(find.text('POS-0001'), findsNothing);

      await tester.tap(find.text(l10n.commonRetry));
      await tester.pumpAndSettle();

      expect(find.text('POS-0001'), findsOneWidget);
      expect(http.count(salePath), 2);
    });

    testWidgets('no answer at all is a failed read, not a crash', (
      tester,
    ) async {
      final http = RoutedHttp()..fail(salePath);

      await openSheet(tester, http);

      expect(find.text(l10n.saleDetailLoadFailed), findsOneWidget);
      expect(tester.takeException(), isNull);
    });
  });

  group('closing it', () {
    testWidgets('the close button takes it away', (tester) async {
      final http = RoutedHttp()..respond(salePath, ok(sale()));
      await openSheet(tester, http);

      await tester.tap(find.byTooltip(l10n.commonClose));
      await tester.pumpAndSettle();

      expect(find.text('POS-0001'), findsNothing);
      expect(find.text('open sale'), findsOneWidget);
    });

    testWidgets('Escape takes it away', (tester) async {
      final http = RoutedHttp()..respond(salePath, ok(sale()));
      await openSheet(tester, http);

      await tester.sendKeyEvent(LogicalKeyboardKey.escape);
      await tester.pumpAndSettle();

      expect(find.text('POS-0001'), findsNothing);
    });
  });

  // A sale in the shift's list was printed when it went through, so printing it from here is a
  // reprint: it needs pos.sale.reprint, as on the web (`pos-sale-detail-page.tsx` passes
  // `reprint`). The server cannot hold this back, because the receipt is drawn on the device.
  group('who may print the receipt again', () {
    Finder printButton() =>
        find.widgetWithText(OutlinedButton, l10n.receiptPrint);

    testWidgets('a cashier holding pos.sale.reprint is offered it', (
      tester,
    ) async {
      final http = RoutedHttp()..respond(salePath, ok(sale()));

      await openSheet(tester, http);

      expect(printButton(), findsOneWidget);
      expect(http.count(permissionsPath), 1);
    });

    testWidgets('a cashier without it is not, and still sees the sale', (
      tester,
    ) async {
      final http = RoutedHttp()..respond(salePath, ok(sale()));

      await openSheet(tester, http, granted: const ['pos.cashier.access']);

      expect(printButton(), findsNothing);
      expect(find.text('POS-0001'), findsOneWidget);
    });

    testWidgets('nothing is offered when the permissions could not be read', (
      tester,
    ) async {
      final http = RoutedHttp()
        ..respond(salePath, ok(sale()))
        ..fail(permissionsPath);

      await openSheet(tester, http, granted: null);

      expect(printButton(), findsNothing);
      expect(find.text('POS-0001'), findsOneWidget);
    });

    testWidgets('the owner is offered it without asking', (tester) async {
      final http = RoutedHttp()..respond(salePath, ok(sale()));

      await openSheet(
        tester,
        http,
        granted: null,
        session: signedIn.copyWith(
          companies: const [
            UserCompany(
              id: 'uc_1',
              userId: 'user_1',
              companyId: 'comp_1',
              isActive: true,
              role: 'owner',
            ),
          ],
        ),
      );

      expect(printButton(), findsOneWidget);
      expect(http.count(permissionsPath), 0);
    });
  });

  group('printing the receipt', () {
    Finder printButton() => find.widgetWithText(OutlinedButton, 'Cetak struk');
    String paper(Rig rig) => String.fromCharCodes(rig.printer.written.single);

    testWidgets('sends the official receipt to the printer that is paired', (
      tester,
    ) async {
      final http = RoutedHttp()
        ..respond(salePath, ok(sale()))
        ..respond(settingsPath, ok({'require_shift': true}))
        ..respond(outletPath, ok({'id': 'out_1', 'name': 'Outlet Pusat'}));

      final rig = await openSheet(tester, http, savedPrinter: kitchen);
      await tester.tap(printButton());
      await tester.pumpAndSettle();

      final text = paper(rig);
      expect(text, contains('POS-0001'));
      expect(text, contains('Kopi Susu'));
      expect(text, contains('Outlet Pusat'));
      expect(find.text(l10n.receiptSent), findsOneWidget);
    });

    testWidgets('names the company where the shop chose to', (tester) async {
      final http = RoutedHttp()
        ..respond(salePath, ok(sale()))
        ..respond(
          settingsPath,
          ok({'require_shift': true, 'receipt_name_mode': 'BOTH'}),
        )
        ..respond(outletPath, ok({'id': 'out_1', 'name': 'Outlet Pusat'}));

      final rig = await openSheet(
        tester,
        http,
        savedPrinter: kitchen,
        session: signedIn.copyWith(companyName: 'PT Melati Jaya'),
      );
      await tester.tap(printButton());
      await tester.pumpAndSettle();

      expect(paper(rig), contains('PT Melati Jaya\nOutlet Pusat\n'));
    });

    testWidgets('logs receipt_printed', (tester) async {
      final http = RoutedHttp()
        ..respond(salePath, ok(sale()))
        ..respond(settingsPath, ok({'require_shift': true}))
        ..respond(outletPath, ok({'id': 'out_1', 'name': 'Outlet Pusat'}));

      final rig = await openSheet(tester, http, savedPrinter: kitchen);
      await tester.tap(printButton());
      await tester.pumpAndSettle();

      expect(rig.analytics.logged.map((e) => e.$1), ['tenant_receipt_printed']);
    });

    // A slip for a cancelled sale still has to say so — the same banner the printed receipt
    // showed the first time, from the same formatter (`receiptVoided`).
    testWidgets('a voided sale reprints with the cancellation banner', (
      tester,
    ) async {
      final http = RoutedHttp()
        ..respond(salePath, ok(sale(status: 'VOID')))
        ..respond(settingsPath, ok({'require_shift': true}))
        ..respond(outletPath, ok({'id': 'out_1', 'name': 'Outlet Pusat'}));

      final rig = await openSheet(tester, http, savedPrinter: kitchen);
      await tester.tap(printButton());
      await tester.pumpAndSettle();

      expect(paper(rig), contains(l10n.receiptVoided));
    });

    testWidgets('with no printer paired it offers one, and prints once it is', (
      tester,
    ) async {
      final http = RoutedHttp()
        ..respond(salePath, ok(sale()))
        ..respond(settingsPath, ok({'require_shift': true}))
        ..respond(outletPath, ok({'id': 'out_1', 'name': 'Outlet Pusat'}));

      final rig = await openSheet(
        tester,
        http,
        printer: FakePrinter([kitchen]),
      );
      await tester.tap(printButton());
      await tester.pumpAndSettle();
      expect(find.text(l10n.printerPairTitle), findsOneWidget);

      await tester.tap(
        find.widgetWithText(FilledButton, l10n.printerScanButton),
      );
      await tester.pumpAndSettle();
      await tester.tap(find.text('Dapur'));
      await tester.pumpAndSettle();

      expect(paper(rig), contains('POS-0001'));
    });

    testWidgets('the reason a printer will not connect is said in words', (
      tester,
    ) async {
      final http = RoutedHttp()
        ..respond(salePath, ok(sale()))
        ..respond(settingsPath, ok({'require_shift': true}))
        ..respond(outletPath, ok({'id': 'out_1', 'name': 'Outlet Pusat'}));
      final printer = FakePrinter()
        ..failNext(
          PrinterOp.connect,
          PrinterException(PrinterFailure.bluetoothOff),
        );

      final rig = await openSheet(
        tester,
        http,
        savedPrinter: kitchen,
        printer: printer,
      );
      await tester.tap(printButton());
      await tester.pumpAndSettle();

      expect(find.text(l10n.printerBluetoothOff), findsOneWidget);
      expect(rig.printer.written, isEmpty);
    });
  });

  // The kitchen/bar tickets of `pos-print-controls.tsx`: one button per top-level category, each
  // printing only that category's goods, with no prices.
  group('printing the category tickets', () {
    final drinks = {
      'id': 'c3',
      'name': 'Teh',
      'parent_id': 'c2',
      'parent': {'id': 'c2', 'name': 'Minuman'},
    };
    final items = [
      line(
        'i1',
        name: 'Nasi Goreng',
        category: {'id': 'c1', 'name': 'Makanan'},
      ),
      line('i2', name: 'Es Teh', quantity: 3, category: drinks),
      line('i3', name: 'Kerupuk'),
    ];

    testWidgets(
      'prints one ticket per top-level category, with only its goods',
      (tester) async {
        final http = RoutedHttp()
          ..respond(salePath, ok(sale(items: items, tableNumber: 'A1')))
          ..respond(outletPath, ok({'id': 'out_1', 'name': 'Outlet Pusat'}));

        final rig = await openSheet(tester, http, savedPrinter: kitchen);
        await tester.scrollUntilVisible(
          find.text(l10n.posPrintCategoryTicket(l10n.posUncategorized)),
          200,
          scrollable: find.byType(Scrollable).last,
        );
        expect(
          find.text(l10n.posPrintCategoryTicket('Makanan')),
          findsOneWidget,
        );
        expect(
          find.text(l10n.posPrintCategoryTicket(l10n.posUncategorized)),
          findsOneWidget,
        );

        final button = find.text(l10n.posPrintCategoryTicket('Minuman'));
        await tester.ensureVisible(button);
        await tester.tap(button);
        await tester.pumpAndSettle();

        final text = String.fromCharCodes(rig.printer.written.single);
        expect(text, contains('Minuman'));
        expect(text, contains('Es Teh'));
        expect(text, contains('x3'));
        expect(text, contains('POS-0001'));
        expect(text, contains('Outlet Pusat'));
        expect(text, contains('${l10n.posTableNumber}: A1'));
        expect(text, contains('Finnesia.com'));
        expect(text, isNot(contains('Nasi Goreng')));
        expect(text, isNot(contains('Rp')));
        expect(find.text(l10n.receiptSent), findsOneWidget);
        expect(rig.analytics.logged.map((e) => e.$1), [
          'tenant_category_ticket_printed',
        ]);
      },
    );

    // `flex flex-wrap gap-2` with `flex-1`: the receipt and the tickets share a row while they fit,
    // and the rest go to the next row. Here: the receipt and three tickets.
    for (final (name, size, thirdOnFirstRow) in [
      ('a wide sheet fits three to a row', const Size(1280, 800), true),
      ('a phone wraps them two to a row', const Size(360, 740), false),
    ]) {
      testWidgets(name, (tester) async {
        final http = RoutedHttp()..respond(salePath, ok(sale(items: items)));
        await openSheet(tester, http, size: size);
        final last = find.text(
          l10n.posPrintCategoryTicket(l10n.posUncategorized),
        );
        await tester.scrollUntilVisible(
          last,
          200,
          scrollable: find.byType(Scrollable).last,
        );

        double top(Finder f) => tester.getTopLeft(f).dy;
        final receipt = top(find.text(l10n.receiptPrint));
        final makanan = top(find.text(l10n.posPrintCategoryTicket('Makanan')));
        final minuman = top(find.text(l10n.posPrintCategoryTicket('Minuman')));
        expect(makanan, receipt);
        expect(minuman == receipt, thirdOnFirstRow);
        // The fourth never fits beside three on this sheet, so it always opens a row.
        expect(top(last), greaterThan(receipt));
        expect(tester.takeException(), isNull);
      });
    }
  });

  group('fitting the screen', () {
    const shapes = {
      '360 dp phone': Size(360, 740),
      '600 dp tablet, portrait': Size(600, 960),
      '800 dp tablet, portrait': Size(800, 1280),
      '1280 dp tablet, landscape': Size(1280, 800),
    };
    for (final MapEntry(key: name, value: size) in shapes.entries) {
      for (final scale in [1.0, 1.3]) {
        for (final theme in [ThemeMode.light, ThemeMode.dark]) {
          testWidgets(
            'a full sale fits a $name at text ${scale}x in the ${theme.name} theme',
            (tester) async {
              final http = RoutedHttp()
                ..respond(
                  salePath,
                  ok(
                    sale(
                      items: [
                        line(
                          'i1',
                          name: 'Kopi Susu Gula Aren Dingin Ukuran Besar',
                          quantity: 12.5,
                          price: 1234567,
                        ),
                        line('i2', name: 'Roti'),
                      ],
                      payments: [
                        payment('CASH', 10000),
                        payment(
                          'TRANSFER',
                          20000,
                          reference: 'TRX-REFERENSI-PANJANG-99',
                        ),
                      ],
                      discount: 2000,
                      tax: 3080,
                      tableNumber: '12',
                      queueNumber: 'A-45',
                      notes: 'Catatan yang cukup panjang untuk membungkus ke baris kedua',
                    ),
                  ),
                );

              await openSheet(
                tester,
                http,
                size: size,
                textScale: scale,
                theme: theme,
              );

              expect(tester.takeException(), isNull);
              expect(find.text('POS-0001'), findsOneWidget);
            },
          );
        }
      }
    }
  });

  group('numbers the server dropped', () {
    Future<void> openWith(
      WidgetTester tester, {
      required List<SerialWarningEntry> notes,
    }) async {
      final store = FakeSerialWarningStore();
      for (final n in notes) {
        await store.put(n);
      }
      final http = RoutedHttp()..respond(salePath, ok(sale()));
      await openSheet(
        tester,
        http,
        wrap: (app) =>
            SerialWarningsScope(store: store, companyId: 'comp_1', child: app),
      );
    }

    SerialWarningEntry note(String saleId) => SerialWarningEntry(
      companyId: 'comp_1',
      clientRef: 'REF-1',
      saleId: saleId,
      saleNumber: 'POS-0001',
      paidAt: '2026-09-20T03:00:00.000Z',
      itemNames: const ['Kopi Susu'],
      warnings: const [
        POSSerialWarning(
          lineNo: 1,
          productId: 'p_i1',
          number: 'IMEI-2',
          code: 'serial_feature_off',
        ),
      ],
    );

    testWidgets(
      'a sale with a note carries the card with each number and why',
      (tester) async {
        await openWith(tester, notes: [note('x1')]);

        expect(find.byKey(const Key('sale-warned-card')), findsOneWidget);
        expect(find.text(l10n.serialWarnedTitle), findsOneWidget);
        expect(
          find.text(
            'Kopi Susu: nomor IMEI-2 dilepas, add-on Nomor Seri/Produksi tidak aktif.',
          ),
          findsOneWidget,
        );
      },
    );

    testWidgets('another sale\'s note does not show here', (tester) async {
      await openWith(tester, notes: [note('other')]);

      expect(find.byKey(const Key('sale-warned-card')), findsNothing);
      expect(find.text('POS-0001'), findsOneWidget);
    });

    testWidgets('a sale with no note looks as it always did', (tester) async {
      await openWith(tester, notes: const []);

      expect(find.byKey(const Key('sale-warned-card')), findsNothing);
    });
  });
}
