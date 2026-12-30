/*
 * Copyright (c) Portalnesia - All Rights Reserved
 * Unauthorized copying of this file, via any medium is strictly prohibited
 * Proprietary and confidential
 * Written by Putu Aditya <aditya@portalnesia.com>
 */

import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:pn_pos/src/pos_bundle_serial.dart';
import 'package:pn_pos/src/pos_cart.dart';
import 'package:pn_pos/src/pos_serial.dart';
import 'package:pn_types/src/api/client.dart';
import 'package:pn_types/src/api/transport_fake.dart';
import 'package:pn_types/src/native/analytics_fake.dart';
import 'package:pn_types/src/pos_serial.dart';
import 'package:pn_types/src/product.dart';
import 'package:pn_ui/src/theme/tokens.dart';
import 'package:pn_ui/src/widgets/money_text.dart';
import 'package:pos/l10n/app_localizations.dart';
import 'package:pos/screens/till/cart_pane.dart';
import 'package:pos/screens/till/promotion_permissions.dart';
import 'package:pos/till/cart_controller.dart';
import 'package:pos/till/transaction_detail_controller.dart';

import '../../support/app_harness.dart';

// The unit of a line in the basket. The web counterpart is `pos-line-unit.tsx` in
// `pos-cart-panel.tsx`; what a unit costs and holds is `pos_cart_test.dart`'s.

const sizes = {
  'phone': Size(360, 800),
  'tablet portrait': Size(800, 1280),
  'tablet landscape': Size(1280, 800),
};

final l10n = lookupL10n(const Locale('id'));

const noodles = Product(
  id: 'p1',
  name: 'Mie',
  unitId: 'u_pack',
  unit: ProductUnit(id: 'u_pack', name: 'Bungkus'),
  sellPrice: 3000,
  units: [
    ProductOtherUnit(
      unitId: 'u_box',
      quantity: 40,
      sellPrice: 110000,
      unit: ProductUnit(id: 'u_box', name: 'Dus'),
    ),
    ProductOtherUnit(
      unitId: 'u_five',
      quantity: 5,
      sort: 1,
      unit: ProductUnit(id: 'u_five', name: 'Renteng'),
    ),
  ],
);

const single = Product(
  id: 'p2',
  name: 'Kopi',
  unitId: 'u_pack',
  unit: ProductUnit(id: 'u_pack', name: 'Bungkus'),
  sellPrice: 15000,
);

CartLine box({
  Product product = noodles,
  num qty = 2,
  num factor = 40,
  List<CartSerial>? serials,
  CartCharge? charge,
}) => CartLine(
  id: 'l1',
  product: product,
  qty: qty,
  unitId: 'u_box',
  unitFactor: factor,
  serials: serials,
  charge: charge,
);

CartLine pack({
  Product product = noodles,
  num qty = 2,
  List<CartSerial>? serials,
}) => CartLine(id: 'l1', product: product, qty: qty, serials: serials);

/// The product with the box holding [quantity] now, or without it.
Product boxNow(num? quantity, {Product product = noodles}) => product.copyWith(
  units: [
    for (final u in product.units!)
      if (u.unitId != 'u_box')
        u
      else if (quantity != null)
        u.copyWith(quantity: quantity),
  ],
);

class Rig {
  Rig(this.cart, this.detail);

  final CartController cart;
  final TransactionDetailController detail;
  final latest = <String>[];
  final changes = <(String, CartUnit)>[];
}

Rig rig(List<CartLine> lines) {
  final cart = CartController(analytics: FakeAnalytics())..setLines(lines);
  final detail = TransactionDetailController(
    client: ApiClient(transport: FakeApiTransport(), language: () => 'id'),
    outletId: 'out_1',
  );
  addTearDown(() {
    cart.dispose();
    detail.dispose();
  });
  return Rig(cart, detail);
}

Future<void> pump(
  WidgetTester tester,
  Rig r, {
  Size size = const Size(1280, 800),
  double? width,
  double textScale = 1,
  bool units = true,
  bool serial = false,
  Locale locale = const Locale('id'),
}) async {
  await tester.useSize(size);
  await tester.pumpWidget(
    harness(
      Scaffold(
        body: Align(
          alignment: Alignment.centerRight,
          child: SizedBox(
            width: width,
            child: CartPane(
              cart: r.cart,
              detail: r.detail,
              onPay: () {},
              permissions: const PromotionPermissions.fixed(
                canEditVisitCharge: true,
              ),
              serial: serial ? CartSerialSupport(onOpen: (_) {}) : null,
              units: units
                  ? CartUnitOptions(
                      priceOf: r.cart.priceOf,
                      onChange: (id, unit) {
                        r.changes.add((id, unit));
                        r.cart.setUnit(id, unit);
                      },
                      onUseLatest: r.latest.add,
                    )
                  : null,
            ),
          ),
        ),
      ),
      textScale: textScale,
      locale: locale,
    ),
  );
  await tester.pumpAndSettle();
}

Finder key(String name) => find.byKey(Key(name));
final button = key('line-unit-l1');
final notice = key('line-unit-notice-l1');
Finder choice(String unitId) => key('unit-choice-$unitId');
Finder within(Finder of, String text) =>
    find.descendant(of: of, matching: find.text(text));

Future<void> openChoices(WidgetTester tester) async {
  await tester.ensureVisible(button);
  await tester.pumpAndSettle();
  await tester.tap(button);
  await tester.pumpAndSettle();
}

VoidCallback? stepper(WidgetTester tester, IconData icon) => tester
    .widget<IconButton>(find.widgetWithIcon(IconButton, icon).first)
    .onPressed;

/// Every text of the pane and where it is drawn.
List<String> drawn(WidgetTester tester) => [
  for (final e in find.byType(RichText).evaluate())
    '${(e.widget as RichText).text.toPlainText()} '
        '${tester.getRect(find.byWidget(e.widget))}',
];

void main() {
  group('a product in one unit', () {
    testWidgets('is drawn exactly as without units', (tester) async {
      final r = rig([pack(product: single)]);
      await pump(tester, r, units: false);
      final before = drawn(tester);

      await pump(tester, r);

      expect(drawn(tester), before);
      expect(button, findsNothing);
      expect(find.text('Rp 15.000'), findsOneWidget);
      expect(find.textContaining('Bungkus'), findsNothing);
    });
  });

  group('the price of a line', () {
    testWidgets('names the unit and what the line comes to in the own one', (
      tester,
    ) async {
      final r = rig([box()]);
      await pump(tester, r);

      expect(within(button, 'Rp 110.000 / Dus'), findsOneWidget);
      expect(within(button, '= 80 Bungkus'), findsOneWidget);
      expect(tester.getSize(button).height, greaterThanOrEqualTo(PnTouch.min));
    });

    for (final (width, scale, beside) in [
      (360.0, 1.0, false),
      (380.0, 1.0, false),
      (440.0, 1.0, true),
      (440.0, 2.0, false),
      (640.0, 1.0, true),
    ]) {
      testWidgets('is ${beside ? 'beside' : 'above'} the buttons in $width, '
          'text x$scale', (tester) async {
        await pump(tester, rig([box()]), width: width, textScale: scale);

        final price = tester.getRect(button);
        final minus = tester.getRect(
          find.widgetWithIcon(IconButton, Icons.remove),
        );
        expect(price.overlaps(minus), isFalse);
        expect(price.bottom > minus.top, beside);
      });
    }

    testWidgets('names the own unit too when there is a choice', (
      tester,
    ) async {
      final r = rig([pack()]);
      await pump(tester, r);

      expect(within(button, 'Rp 3.000 / Bungkus'), findsOneWidget);
      expect(find.textContaining('= '), findsNothing);
    });

    testWidgets('says to a screen reader what a tap does', (tester) async {
      final handle = tester.ensureSemantics();
      final r = rig([box()]);
      await pump(tester, r);

      expect(
        tester.getSemantics(button),
        isSemantics(
          label: l10n.unitChange('Rp 110.000 / Dus', 'Mie'),
          value: '= 80 Bungkus',
          isButton: true,
          hasTapAction: true,
        ),
      );
      handle.dispose();
    });

    testWidgets('is text on a visit charge, and without unit options', (
      tester,
    ) async {
      final charged = rig([
        box(
          charge: const CartCharge(id: 'c1', itemId: 'act_1'),
        ),
      ]);
      await pump(tester, charged);
      expect(button, findsNothing);
      expect(find.text('Rp 110.000 / Dus'), findsOneWidget);
      expect(find.text('= 80 Bungkus'), findsOneWidget);

      final bare = rig([box()]);
      await pump(tester, bare, units: false);
      expect(button, findsNothing);
      expect(find.text('Rp 110.000 / Dus'), findsOneWidget);
    });

    testWidgets('of a visit charge in the own unit is as it was', (
      tester,
    ) async {
      final r = rig([
        pack().copyWith(
          charge: const CartCharge(id: 'c1', itemId: 'act_1'),
        ),
      ]);
      await pump(tester, r);

      expect(button, findsNothing);
      expect(find.text('Rp 3.000'), findsOneWidget);
    });
  });

  group('picking a unit', () {
    for (final MapEntry(key: name, value: size) in sizes.entries) {
      testWidgets('lists name, content and price, and sells the one picked: '
          '$name', (tester) async {
        final r = rig([pack()]);
        await pump(tester, r, size: size);
        await openChoices(tester);

        expect(find.text(l10n.unitPickTitle), findsOneWidget);
        expect(within(choice('u_pack'), 'Bungkus'), findsOneWidget);
        expect(within(choice('u_pack'), 'Rp 3.000'), findsOneWidget);
        expect(within(choice('u_box'), 'Dus'), findsOneWidget);
        expect(within(choice('u_box'), 'isi 40 Bungkus'), findsOneWidget);
        expect(within(choice('u_box'), 'Rp 110.000'), findsOneWidget);
        expect(within(choice('u_five'), 'Rp 15.000'), findsOneWidget);
        expect(
          tester.getSize(choice('u_box')).height,
          greaterThanOrEqualTo(PnTouch.primary),
        );

        await tester.tap(choice('u_box'));
        await tester.pumpAndSettle();

        expect(choice('u_box'), findsNothing);
        expect(r.changes, [
          ('l1', const CartUnit(unitId: 'u_box', factor: 40)),
        ]);
        expect(r.cart.lines.single.qty, 2);
        expect(within(button, 'Rp 110.000 / Dus'), findsOneWidget);
      });
    }

    testWidgets('is a sheet on a phone and a dialog on a wider window', (
      tester,
    ) async {
      final r = rig([pack()]);
      await pump(tester, r, size: sizes['phone']!);
      await openChoices(tester);
      expect(find.byType(BottomSheet), findsOneWidget);
      await tester.tap(find.byTooltip(l10n.commonClose));
      await tester.pumpAndSettle();
      expect(r.changes, isEmpty);

      await pump(tester, r, size: sizes['tablet landscape']!);
      await openChoices(tester);
      expect(find.byType(Dialog), findsOneWidget);
    });

    testWidgets('marks the unit of the line, and picking it changes nothing', (
      tester,
    ) async {
      final r = rig([box()]);
      await pump(tester, r);
      await openChoices(tester);

      final marked = find.byIcon(Icons.radio_button_checked);
      expect(marked, findsOneWidget);
      expect(
        find.descendant(of: choice('u_box'), matching: marked),
        findsOneWidget,
      );

      await tester.tap(choice('u_box'));
      await tester.pumpAndSettle();

      expect(choice('u_box'), findsNothing);
      expect(r.changes, isEmpty);
    });

    testWidgets('follows the cart while it is open', (tester) async {
      final r = rig([pack()]);
      await pump(tester, r);
      await openChoices(tester);

      r.cart.refreshUnits([boxNow(48)]);
      await tester.pumpAndSettle();

      expect(within(choice('u_box'), 'isi 48 Bungkus'), findsOneWidget);
    });

    testWidgets('a content of four decimals is not cut to three', (
      tester,
    ) async {
      final r = rig([pack(product: boxNow(0.0625))]);
      await pump(tester, r);
      await openChoices(tester);

      expect(find.text('isi 0,0625 Bungkus'), findsOneWidget);
    });
  });

  group('a unit that changed in the back office', () {
    testWidgets('says what it holds now and takes it over on a tap', (
      tester,
    ) async {
      final r = rig([box(product: boxNow(48))]);
      await pump(tester, r);

      expect(within(notice, 'Isi Dus sekarang 48 Bungkus.'), findsOneWidget);
      final take = find.widgetWithText(OutlinedButton, 'Pakai isi 48');
      expect(tester.getSize(take).height, greaterThanOrEqualTo(PnTouch.min));
      // In line with the total above it.
      expect(
        tester.getRect(take).right,
        tester.getRect(find.byType(CartLineTile)).right,
      );
      await tester.tap(take);

      expect(r.latest, ['l1']);
    });

    testWidgets('has no notice while nothing changed', (tester) async {
      await pump(tester, rig([box()]));

      expect(notice, findsNothing);
    });

    testWidgets('a removed one keeps its name and asks for another', (
      tester,
    ) async {
      final r = rig([box()]);
      await pump(tester, r);

      r.cart.refreshUnits([boxNow(null)]);
      await tester.pumpAndSettle();

      expect(within(notice, l10n.unitRemoved('Dus')), findsOneWidget);
      expect(key('line-unit-take-l1'), findsNothing);
      expect(find.textContaining('/ Dus'), findsOneWidget);

      await openChoices(tester);
      expect(find.byIcon(Icons.radio_button_checked), findsNothing);
      await tester.tap(choice('u_pack'));
      await tester.pumpAndSettle();
      expect(r.changes, [('l1', const CartUnit(unitId: 'u_pack', factor: 1))]);
      expect(notice, findsNothing);
    });

    testWidgets('the name outlives the pane, which a phone builds again each '
        'time', (tester) async {
      final r = rig([box()]);
      await pump(tester, r);
      await tester.pumpWidget(const SizedBox());

      r.cart.refreshUnits([boxNow(null)]);
      await pump(tester, r);

      expect(within(notice, l10n.unitRemoved('Dus')), findsOneWidget);
    });

    testWidgets('a removed one whose name was never known is told in general', (
      tester,
    ) async {
      await pump(tester, rig([box(product: boxNow(null))]));

      expect(within(notice, l10n.unitRemovedUnnamed), findsOneWidget);
    });

    testWidgets('a visit charge is told to pick the visit again', (
      tester,
    ) async {
      final r = rig([
        box(
          product: boxNow(null),
          charge: const CartCharge(id: 'c1', itemId: 'act_1'),
        ),
      ]);
      await pump(tester, r);

      expect(within(notice, l10n.unitRemovedCharge), findsOneWidget);
    });

    testWidgets('one that became the main unit has words of its own', (
      tester,
    ) async {
      final r = rig([
        box(
          product: noodles.copyWith(
            unitId: 'u_box',
            unit: const ProductUnit(id: 'u_box', name: 'Dus'),
            units: const [],
          ),
        ),
      ]);
      await pump(tester, r);

      expect(within(notice, l10n.unitNowOwn('Dus', '40')), findsOneWidget);
      expect(find.text(l10n.unitTakeOwn('Dus')), findsOneWidget);
      expect(find.textContaining('= 80'), findsNothing);
    });

    testWidgets('a bundle is only ever offered its own unit', (tester) async {
      final r = rig([
        box(product: boxNow(48).copyWith(type: ProductType.bundle)),
      ]);
      await pump(tester, r);

      expect(within(notice, l10n.unitRemoved('Dus')), findsOneWidget);
      expect(key('line-unit-take-l1'), findsNothing);
      await openChoices(tester);
      expect(choice('u_pack'), findsOneWidget);
      expect(choice('u_box'), findsNothing);
    });
  });

  group('numbers of a line sold by the box', () {
    final phone = noodles.copyWith(serialTracking: SerialTracking.unique);

    testWidgets('are counted in the own unit', (tester) async {
      final r = rig([
        box(
          product: phone,
          serials: const [
            CartSerial(number: 'A1'),
            CartSerial(number: 'A2'),
          ],
        ),
      ]);
      await pump(tester, r, serial: true);

      expect(find.text(l10n.serialLineMissing('78')), findsOneWidget);
    });

    testWidgets('leave the quantity open, down to the boxes that hold them', (
      tester,
    ) async {
      final r = rig([
        box(
          product: boxNow(2, product: phone),
          factor: 2,
          qty: 3,
          serials: const [
            CartSerial(number: 'A1'),
            CartSerial(number: 'A2'),
            CartSerial(number: 'A3'),
          ],
        ),
      ]);
      await pump(tester, r, serial: true);

      expect(stepper(tester, Icons.add), isNotNull);
      stepper(tester, Icons.remove)!();
      await tester.pumpAndSettle();

      expect(r.cart.lines.single.qty, 2);
      expect(stepper(tester, Icons.remove), isNull);
    });

    testWidgets('still lock the quantity in the own unit', (tester) async {
      await pump(tester, rig([pack(product: phone)]), serial: true);

      expect(stepper(tester, Icons.add), isNull);
      expect(find.byTooltip(l10n.serialStepperLocked('Mie')), findsOneWidget);
    });

    testWidgets('of a bundle component are counted as before', (tester) async {
      final r = rig([
        pack(product: noodles.copyWith(type: ProductType.bundle)).copyWith(
          bundleComponents: const [
            BundleSerialComponent(
              productId: 'c1',
              name: 'HP',
              tracking: SerialTracking.unique,
              perUnit: 3,
            ),
          ],
        ),
      ]);
      await pump(tester, r, serial: true);

      expect(find.text(l10n.serialLineMissing('6')), findsOneWidget);
      expect(button, findsNothing);
    });
  });

  testWidgets('an amount per unit is taken off for every one in the box', (
    tester,
  ) async {
    final r = rig([box().copyWith(discountFormula: '@500')]);
    await pump(tester, r);

    // 2 x 110.000 - 80 x 500
    final total = find.descendant(
      of: find.byType(CartLineTile),
      matching: find.byWidgetPredicate(
        (w) => w is MoneyText && w.text == 'Rp 180.000',
      ),
    );
    expect(total, findsOneWidget);
  });

  group('fits', () {
    const long = 'Kardus Besar Isi Campuran';
    final wide = noodles.copyWith(
      name: 'Mie Instan Rasa Ayam Bawang Spesial Jumbo',
      unit: const ProductUnit(id: 'u_pack', name: 'Bungkus Plastik Kecil'),
      sellPrice: 3000,
      units: [
        noodles.units!.first.copyWith(
          sellPrice: 125000,
          unit: const ProductUnit(id: 'u_box', name: long),
        ),
      ],
    );
    // The widths the till gives its cart: the whole phone, 380 and 440.
    for (final (size, width) in [
      (sizes['phone']!, 360.0),
      (sizes['tablet portrait']!, 800.0),
      (const Size(1000, 800), 380.0),
      (sizes['tablet landscape']!, 440.0),
    ]) {
      for (final scale in [1.0, 2.0]) {
        for (final locale in const [Locale('id'), Locale('en')]) {
          testWidgets('$width wide, text x$scale, $locale', (tester) async {
            final r = rig([box(product: boxNow(48, product: wide))]);
            await pump(
              tester,
              r,
              size: size,
              width: width,
              textScale: scale,
              locale: locale,
            );
            expect(tester.takeException(), isNull);
            for (final icon in [
              Icons.remove,
              Icons.add,
              Icons.delete_outline,
            ]) {
              final rect = tester.getRect(
                find.widgetWithIcon(IconButton, icon),
              );
              expect(rect.right, lessThanOrEqualTo(size.width));
              expect(rect.left, greaterThanOrEqualTo(size.width - width));
            }

            await openChoices(tester);
            expect(tester.takeException(), isNull);
            await tester.ensureVisible(choice('u_box'));
            await tester.pumpAndSettle();
            final row = tester.getRect(choice('u_box'));
            expect(row.right, lessThanOrEqualTo(size.width));
            await tester.tap(choice('u_box'));
            await tester.pumpAndSettle();
            expect(r.changes, hasLength(1));
            expect(tester.takeException(), isNull);
          });
        }
      }
    }
  });
}
