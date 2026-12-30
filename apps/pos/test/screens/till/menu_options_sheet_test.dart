/*
 * Copyright (c) Portalnesia - All Rights Reserved
 * Unauthorized copying of this file, via any medium is strictly prohibited
 * Proprietary and confidential
 * Written by Putu Aditya <aditya@portalnesia.com>
 */

import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:pn_pos/src/format.dart';
import 'package:pn_pos/src/pos_addon.dart';
import 'package:pn_pos/src/pos_cart.dart';
import 'package:pn_pos/src/pos_promotion.dart';
import 'package:pn_types/src/addon.dart';
import 'package:pn_types/src/pos_promotion.dart';
import 'package:pn_types/src/product.dart';
import 'package:pn_ui/src/theme/tokens.dart';
import 'package:pos/l10n/app_localizations.dart';
import 'package:pos/screens/till/menu_options_sheet.dart';

import '../../support/app_harness.dart';
import '../../support/menu_options.dart';

// The behaviour is `apps/web/src/components/pos/pos-menu-options-dialog.tsx`'s; the drawing is
// this app's own. The arithmetic of picks and prices is `menu_options_test.dart`'s.

const sizes = {
  'phone': Size(360, 800),
  'tablet portrait': Size(800, 1280),
  'tablet landscape': Size(1280, 800),
};

final l10n = lookupL10n(const Locale('id'));
final groups = menuOptionGroups(menuOptions, 'prd_pizza');

Finder key(String name) => find.byKey(Key(name));

bool canConfirm(WidgetTester tester) =>
    tester.widget<FilledButton>(key('menu-options-confirm')).onPressed != null;

Finder confirmText(String text) =>
    find.descendant(of: key('menu-options-confirm'), matching: find.text(text));

Future<void> press(WidgetTester tester, String name) async {
  await tester.ensureVisible(key(name));
  await tester.pumpAndSettle();
  await tester.tap(key(name));
  await tester.pumpAndSettle();
}

/// Opens the panel on the pizza and records what it resolved to.
Future<List<MenuOptionsOrder?>> show(
  WidgetTester tester, {
  Size size = const Size(1280, 800),
  List<AddonGroup>? offered,
  Map<String, List<AddonGroup>>? offeredBy,
  List<Product>? products,
  Map<String, num>? stock,
  ValueListenable<PriceCartContext?>? pricing,
  MenuOptionsEdit? edit,
  Product product = pizza,
  CartUnit? unit,
  double textScale = 1,
  Locale locale = const Locale('id'),
}) async {
  final results = <MenuOptionsOrder?>[];
  await tester.useSize(size);
  await tester.pumpWidget(
    harness(
      Builder(
        builder: (context) => Scaffold(
          body: Center(
            child: FilledButton(
              key: const Key('open'),
              onPressed: () async => results.add(
                await showMenuOptionsSheet(
                  context,
                  product: product,
                  groupsOf: (id) => offeredBy?[id] ?? offered ?? groups,
                  products: products ?? menuOptions.products,
                  stock: stock,
                  pricing: pricing,
                  edit: edit,
                  unit: unit,
                ),
              ),
              child: const Text('open'),
            ),
          ),
        ),
      ),
      textScale: textScale,
      locale: locale,
    ),
  );
  await tester.tap(key('open'));
  await tester.pumpAndSettle();
  return results;
}

void main() {
  group('what it asks', () {
    testWidgets('the groups in the menu order, each with its rule', (
      tester,
    ) async {
      await show(tester, size: const Size(800, 1280));

      expect(find.text('Margherita Pizza'), findsOneWidget);
      double top(String text) => tester.getTopLeft(find.text(text)).dy;
      expect(top('Minuman'), lessThan(top('Topping')));
      expect(top('Topping'), lessThan(top('Permintaan')));
      expect(find.text('Wajib, pilih 1'), findsOneWidget);
      expect(find.text('Opsional, maks. 3'), findsOneWidget);
      expect(find.text('Opsional, maks. 2'), findsOneWidget);
    });

    testWidgets('names the other rules too', (tester) async {
      await show(
        tester,
        offered: [
          toppings.copyWith(id: 'a', minSelect: 1),
          toppings.copyWith(id: 'b', minSelect: 2, maxSelect: null),
          toppings.copyWith(id: 'c', maxSelect: null),
        ],
      );

      expect(find.text('Wajib, pilih 1 sampai 3'), findsOneWidget);
      expect(find.text('Wajib, minimal 2'), findsOneWidget);
      expect(find.text('Opsional'), findsOneWidget);
    });

    testWidgets('an optional group of one can be taken back', (tester) async {
      final results = await show(
        tester,
        offered: [drinks.copyWith(minSelect: 0)],
      );

      await press(tester, 'menu-option-grp_drink-opt_tea');
      await press(tester, 'menu-option-none-grp_drink');
      await press(tester, 'menu-options-confirm');

      expect(results.single!.selection.addons, isEmpty);
    });

    testWidgets('a required group offers no way to pick nothing', (
      tester,
    ) async {
      await show(tester);

      expect(key('menu-option-none-grp_drink'), findsNothing);
    });
  });

  group('until it is complete', () {
    testWidgets('Tambah is off and says what is missing', (tester) async {
      await show(tester);

      expect(canConfirm(tester), isFalse);
      expect(find.text('Pilih 1 lagi di Minuman.'), findsOneWidget);

      await press(tester, 'menu-option-grp_drink-opt_tea');

      expect(canConfirm(tester), isTrue);
      expect(key('menu-options-issue'), findsNothing);
    });

    testWidgets('a group takes no more than its most: plus and the boxes left '
        'go off', (tester) async {
      await show(tester);

      for (var i = 0; i < 2; i++) {
        await press(tester, 'menu-option-plus-grp_topping-opt_egg');
      }
      await press(tester, 'menu-option-plus-grp_topping-opt_cheese');

      IconButton plus(String option) => tester.widget<IconButton>(
        key('menu-option-plus-grp_topping-$option'),
      );
      expect(plus('opt_egg').onPressed, isNull);
      expect(plus('opt_cheese').onPressed, isNull);
      expect(find.text('Opsional, maks. 3 · 3 dipilih'), findsOneWidget);

      await press(tester, 'menu-option-grp_request-opt_mild');
      await press(tester, 'menu-option-grp_request-opt_cut');
      await press(tester, 'menu-option-grp_request-opt_box');
      expect(find.text('Opsional, maks. 2 · 2 dipilih'), findsOneWidget);
    });
  });

  group('what it hands back', () {
    testWidgets('the picks, how many menus and the note', (tester) async {
      final results = await show(tester);

      await press(tester, 'menu-option-grp_drink-opt_tea');
      await press(tester, 'menu-option-plus-grp_topping-opt_egg');
      await press(tester, 'menu-option-plus-grp_topping-opt_egg');
      await press(tester, 'menu-option-grp_request-opt_mild');
      await press(tester, 'menu-options-plus');
      await tester.ensureVisible(key('menu-options-note'));
      await tester.enterText(key('menu-options-note'), 'tanpa kotak');
      await tester.pump();

      expect(confirmText('Tambah ${formatCurrency(120000)}'), findsOneWidget);
      await press(tester, 'menu-options-confirm');

      final order = results.single!;
      expect(
        cartRows(
          addMenuToCart(
            const [],
            pizza,
            order.selection,
            order.qty,
            note: order.note,
          ),
        ),
        ['2x Margherita Pizza (Tidak pedas)', '+ 2x Es Teh', '+ 4x Telur'],
      );
      expect(order.note, 'tanpa kotak');
    });

    testWidgets('nothing when it is closed', (tester) async {
      final results = await show(tester);

      await tester.tap(find.byTooltip(l10n.commonClose));
      await tester.pumpAndSettle();

      expect(results, [null]);
    });
  });

  group('the prices', () {
    testWidgets('per option, a free one in words, a text without any', (
      tester,
    ) async {
      await show(tester);

      expect(find.text('Gratis'), findsOneWidget);
      expect(find.text('+${formatCurrency(9000)}'), findsOneWidget);
      expect(find.text('+${formatCurrency(5000)}'), findsOneWidget);
      expect(find.text('+${formatCurrency(8000)}'), findsOneWidget);
    });

    testWidgets('follow the customer the sale is for', (tester) async {
      final pricing = ValueNotifier<PriceCartContext?>(null);
      addTearDown(pricing.dispose);
      await show(tester, pricing: pricing);
      await press(tester, 'menu-option-grp_drink-opt_tea');
      await press(tester, 'menu-option-plus-grp_topping-opt_egg');
      expect(confirmText('Tambah ${formatCurrency(55000)}'), findsOneWidget);

      pricing.value = PriceCartContext(
        date: '2026-12-23',
        pricing: cartPricingFromSync(
          const POSPriceAdjustmentSyncResponse(
            enabled: true,
            generalCategoryId: 'umum',
            salesCategories: [POSSalesCategoryItem(id: 'umum', name: 'Umum')],
            priceRows: [
              POSPriceCandidate(
                categoryId: 'umum',
                productId: 'prd_egg',
                price: 4000,
              ),
            ],
          ),
        ),
      );
      await tester.pumpAndSettle();

      expect(find.text('+${formatCurrency(4000)}'), findsOneWidget);
      expect(confirmText('Tambah ${formatCurrency(54000)}'), findsOneWidget);
    });

    testWidgets('an option out of stock says so, and can still be sold', (
      tester,
    ) async {
      final results = await show(
        tester,
        offered: [toppings],
        products: [
          egg.copyWith(type: ProductType.inventory),
          cheese,
        ],
        stock: const {'prd_egg': 0},
      );

      expect(find.text('Habis'), findsOneWidget);
      await press(tester, 'menu-option-plus-grp_topping-opt_egg');
      await press(tester, 'menu-options-confirm');
      expect(results.single!.selection.addons.single.product.id, 'prd_egg');
    });

    testWidgets('nothing is called sold out while the stock is not known', (
      tester,
    ) async {
      await show(
        tester,
        offered: [toppings],
        products: [
          egg.copyWith(type: ProductType.inventory),
          cheese,
        ],
      );

      expect(find.text('Habis'), findsNothing);
    });
  });

  group('a menu already in the cart', () {
    final lines = addMenuToCart(
      const [],
      pizza,
      picks(eggs: 2, freeTea: true),
      2,
    );
    final MenuOptionsEdit edit = (
      picks: [
        (groupId: 'grp_drink', optionId: 'opt_tea', quantity: 1),
        (groupId: 'grp_topping', optionId: 'opt_egg', quantity: 2),
      ],
      gone: const [],
      qty: lines.first.qty,
    );

    testWidgets('opens on its picks, for all of its units, and without the '
        'quantity and note its line has', (tester) async {
      final results = await show(tester, edit: edit);

      expect(find.text('Ubah pilihan Margherita Pizza'), findsOneWidget);
      expect(
        find.textContaining('Berlaku untuk 2 Margherita Pizza di baris ini.'),
        findsOneWidget,
      );
      expect(key('menu-options-plus'), findsNothing);
      expect(key('menu-options-note'), findsNothing);
      expect(confirmText('Simpan ${formatCurrency(120000)}'), findsOneWidget);

      await press(tester, 'menu-option-minus-grp_topping-opt_egg');
      await press(tester, 'menu-options-confirm');

      expect(results.single!.selection.addons.last.quantity, 1);
    });

    testWidgets('names what is not offered any more before it goes', (
      tester,
    ) async {
      await show(
        tester,
        edit: (picks: edit.picks, gone: const ['Sosis', 'Pedas'], qty: 1),
      );

      expect(
        find.text(
          'Tidak ditawarkan lagi: Sosis, Pedas. Pilihan ini hilang dari '
          'pesanan setelah disimpan.',
        ),
        findsOneWidget,
      );
    });

    testWidgets('more picks than the group takes now ask for fewer', (
      tester,
    ) async {
      await show(
        tester,
        offered: [drinks, toppings.copyWith(maxSelect: 1)],
        edit: edit,
      );

      expect(canConfirm(tester), isFalse);
      expect(find.text('Kurangi 1 di Topping.'), findsOneWidget);
    });
  });

  group('a card of variants', () {
    bool isOpen(WidgetTester tester, String name) =>
        tester
            .widget<InkWell>(
              find.descendant(
                of: key('menu-variant-$name'),
                matching: find.byType(InkWell),
              ),
            )
            .onTap !=
        null;
    bool isPicked(String name) => find
        .descendant(
          of: key('menu-variant-$name'),
          matching: find.byIcon(Icons.radio_button_checked),
        )
        .evaluate()
        .isNotEmpty;
    Finder inValue(String name, String text) => find.descendant(
      of: key('menu-variant-$name'),
      matching: find.text(text),
    );

    testWidgets('asks for the variant first, naming what is missing, and hands '
        'back the product picked', (tester) async {
      final results = await show(tester, product: latte, offered: const []);

      expect(find.text('Latte'), findsOneWidget);
      expect(find.text('Ukuran'), findsOneWidget);
      expect(find.text('Suhu'), findsOneWidget);
      expect(find.text('mulai ${formatCurrency(18000)}'), findsOneWidget);
      expect(find.text('Pilih Ukuran.'), findsOneWidget);
      expect(confirmText('Tambah'), findsOneWidget);
      expect(canConfirm(tester), isFalse);

      await press(tester, 'menu-variant-0-Large');
      expect(find.text('Pilih Suhu.'), findsOneWidget);
      expect(canConfirm(tester), isFalse);
      await press(tester, 'menu-variant-1-Ice');
      expect(key('menu-options-issue'), findsNothing);
      expect(
        find.text('${formatCurrency(26000)} · Latte Large Ice'),
        findsOneWidget,
      );
      await press(tester, 'menu-options-plus');
      expect(confirmText('Tambah ${formatCurrency(52000)}'), findsOneWidget);
      await press(tester, 'menu-options-confirm');

      final order = results.single!;
      expect((order.product.id, order.qty), ('latte_li', 2));
      expect(order.selection.addons, isEmpty);
      expect(order.selection.choices, isEmpty);
    });

    testWidgets('closes a combination that is not sold, and opens it again '
        'from the kind above', (tester) async {
      await show(tester, product: latte, offered: const []);

      await press(tester, 'menu-variant-0-Small');
      expect(isOpen(tester, '1-Ice'), isFalse);
      await press(tester, 'menu-variant-0-Large');
      expect(isOpen(tester, '1-Ice'), isTrue);
      await press(tester, 'menu-variant-1-Ice');
      // The kind above never closes, or this pair could not be left.
      expect(isOpen(tester, '0-Small'), isTrue);
      await press(tester, 'menu-variant-0-Small');
      expect(isPicked('1-Ice'), isFalse);
      expect(find.text('Pilih Suhu.'), findsOneWidget);
    });

    testWidgets('prices each value when there is one kind, and leaves out a '
        'value nobody sells', (tester) async {
      await show(tester, product: coffeeSizes, offered: const []);

      expect(inValue('0-Small', formatCurrency(18000)), findsOneWidget);
      expect(inValue('0-Large', formatCurrency(25000)), findsOneWidget);
      expect(key('menu-variant-0-Medium'), findsNothing);

      await tester.pumpWidget(const SizedBox());
      await show(tester, product: latte, offered: const []);
      expect(inValue('0-Small', formatCurrency(18000)), findsNothing);
    });

    testWidgets('a kind with one value left is picked already', (tester) async {
      final results = await show(
        tester,
        product: latte.copyWith(variants: latte.variants!.sublist(1)),
        offered: const [],
      );

      expect(isPicked('0-Large'), isTrue);
      expect(find.text('Pilih Suhu.'), findsOneWidget);
      await press(tester, 'menu-variant-1-Hot');
      await press(tester, 'menu-options-confirm');
      expect(results.single!.product.id, 'latte_lh');
    });

    testWidgets('marks a variant that is sold out, and still sells it', (
      tester,
    ) async {
      final results = await show(
        tester,
        product: coffeeSizes,
        offered: const [],
        stock: const {'kopi_s': 0, 'kopi_l': 3},
      );

      expect(inValue('0-Small', 'Habis'), findsOneWidget);
      expect(inValue('0-Large', 'Habis'), findsNothing);
      await press(tester, 'menu-variant-0-Small');
      await press(tester, 'menu-options-confirm');
      expect(results.single!.product.id, 'kopi_s');
    });

    testWidgets('offers what every variant offers until one is picked, then '
        'its own, and keeps the picks still offered', (tester) async {
      final results = await show(
        tester,
        product: coffeeSizes,
        offeredBy: {
          'kopi_s': [requests, toppings],
          'kopi_l': [requests, drinks.copyWith(minSelect: 0)],
        },
      );

      expect(find.text('Permintaan'), findsOneWidget);
      expect(find.text('Topping'), findsNothing);
      expect(find.text('Minuman'), findsNothing);

      await press(tester, 'menu-option-grp_request-opt_mild');
      await press(tester, 'menu-variant-0-Small');
      await press(tester, 'menu-option-plus-grp_topping-opt_egg');
      expect(confirmText('Tambah ${formatCurrency(23000)}'), findsOneWidget);
      await press(tester, 'menu-variant-0-Large');

      expect(find.text('Topping'), findsNothing);
      expect(find.text('Minuman'), findsOneWidget);
      // The egg is not offered with the Large, so it is not charged either.
      expect(confirmText('Tambah ${formatCurrency(25000)}'), findsOneWidget);
      await press(tester, 'menu-options-confirm');
      final order = results.single!;
      expect(order.selection.addons, isEmpty);
      expect(order.selection.choices.map((c) => c.name), ['Tidak pedas']);
    });

    for (final MapEntry(key: name, value: size) in sizes.entries) {
      testWidgets('fits a $name with large text, and every value is a full '
          'touch target', (tester) async {
        await show(
          tester,
          product: latte,
          size: size,
          textScale: 1.3,
          stock: const {},
        );

        expect(tester.takeException(), isNull);
        for (final value in ['0-Small', '0-Large', '1-Hot', '1-Ice']) {
          await tester.ensureVisible(key('menu-variant-$value'));
          final box = tester.getSize(key('menu-variant-$value'));
          expect(box.height, greaterThanOrEqualTo(PnTouch.min));
          expect(box.width, greaterThanOrEqualTo(PnTouch.min));
        }
        expect(tester.takeException(), isNull);
      });
    }
  });

  group('the unit it is rung up in', () {
    const boxName = 'Kardus Besar Isi Campuran';
    final boxed = pizza.copyWith(
      units: const [
        ProductOtherUnit(
          unitId: 'u_box',
          quantity: 4,
          sellPrice: 180000,
          unit: ProductUnit(id: 'u_box', name: boxName),
        ),
      ],
    );
    const box = CartUnit(unitId: 'u_box', factor: 4);

    for (final MapEntry(key: name, value: size) in sizes.entries) {
      testWidgets('is beside the price and in what it comes to on a $name', (
        tester,
      ) async {
        await show(
          tester,
          product: boxed,
          unit: box,
          offered: const [],
          size: size,
          textScale: 2,
        );

        expect(find.text('Rp 180.000 / $boxName'), findsOneWidget);
        expect(confirmText(l10n.menuOptionsAdd('Rp 180.000')), findsOneWidget);
        expect(tester.takeException(), isNull);
      });
    }

    testWidgets("is not named when it is the product's own", (tester) async {
      await show(tester, product: boxed, offered: const []);

      expect(find.text('Rp 50.000'), findsOneWidget);
    });
  });

  for (final MapEntry(key: name, value: size) in sizes.entries) {
    for (final locale in const [Locale('id'), Locale('en')]) {
      testWidgets('fits a $name in ${locale.languageCode} with large text, '
          'and every control is a full touch target', (tester) async {
        await show(tester, size: size, textScale: 1.3, locale: locale);

        expect(tester.takeException(), isNull);
        for (final name in [
          'menu-option-grp_drink-opt_tea',
          'menu-option-plus-grp_topping-opt_egg',
          'menu-option-grp_request-opt_mild',
        ]) {
          await tester.ensureVisible(key(name));
          final box = tester.getSize(key(name));
          expect(box.height, greaterThanOrEqualTo(PnTouch.min), reason: name);
          expect(box.width, greaterThanOrEqualTo(PnTouch.min), reason: name);
        }
        expect(tester.takeException(), isNull);
      });
    }

    testWidgets('the keyboard leaves Tambah in sight on a $name', (
      tester,
    ) async {
      await show(tester, size: size);
      tester.view.viewInsets = const FakeViewPadding(bottom: 320);
      await tester.pumpAndSettle();
      await tester.ensureVisible(key('menu-options-note'));
      await tester.pumpAndSettle();

      final limit = size.height - 320;
      expect(tester.takeException(), isNull);
      expect(
        tester.getBottomLeft(key('menu-options-confirm')).dy,
        lessThanOrEqualTo(limit),
      );
      expect(
        tester.getTopLeft(key('menu-options-note')).dy,
        lessThan(tester.getTopLeft(key('menu-options-confirm')).dy),
      );
    });
  }

  testWidgets('it is a sheet up to a tablet, and a dialog on a wide screen', (
    tester,
  ) async {
    await show(tester, size: const Size(1000, 800));
    expect(find.byType(BottomSheet), findsOneWidget);

    await tester.pumpWidget(const SizedBox());
    await show(tester, size: const Size(1280, 800));
    expect(find.byType(BottomSheet), findsNothing);
    expect(find.byType(Dialog), findsOneWidget);
  });
}
