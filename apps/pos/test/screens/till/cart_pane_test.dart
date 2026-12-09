/*
 * Copyright (c) Portalnesia - All Rights Reserved
 * Unauthorized copying of this file, via any medium is strictly prohibited
 * Proprietary and confidential
 * Written by Putu Aditya <aditya@portalnesia.com>
 */

import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:pn_types/src/pos.dart';
import 'package:pn_types/src/pos_promotion.dart';
import 'package:pn_pos/src/pos_pricing_cache.dart';
import 'package:pn_pos/src/pos_promotion.dart';
import 'package:pn_pos/src/pos_cart.dart';
import 'package:pn_types/src/api/client.dart';
import 'package:pn_types/src/api/transport_fake.dart';
import 'package:pn_types/src/native/analytics_fake.dart';
import 'package:pn_types/src/product.dart';
import 'package:pn_ui/src/widgets/money_text.dart';
import 'package:pos/screens/till/cart_pane.dart';
import 'package:pos/screens/till/promotion_permissions.dart';
import 'package:pos/till/cart_controller.dart';
import 'package:pos/till/transaction_detail_controller.dart';

import '../../support/app_harness.dart';

// The basket panel on its own: the per-line note and the whole-bill discount. The web counterpart
// is `pos-cart-panel.test.tsx` (note button, note dialog, Rp/% pair); the layout is this app's
// own. The rules the controller applies are covered by `cart_controller_test.dart`.

Product product(String id, {num price = 10000}) =>
    Product(id: id, name: 'Produk $id', unitId: 'unit_1', sellPrice: price);

({CartController cart, TransactionDetailController detail}) rig() {
  final cart = CartController(analytics: FakeAnalytics());
  final detail = TransactionDetailController(
    client: ApiClient(transport: FakeApiTransport(), language: () => 'id'),
    outletId: 'out_1',
  );
  addTearDown(() {
    cart.dispose();
    detail.dispose();
  });
  return (cart: cart, detail: detail);
}

Widget pane(CartController cart, TransactionDetailController detail) => harness(
  Scaffold(
    body: CartPane(cart: cart, detail: detail, onPay: () {}),
  ),
);

Finder get noteDialogField => find.byKey(const Key('line-note-field'));

Finder get billField => find.byKey(const Key('bill-discount-field'));

Finder noteButton(CartController cart) =>
    find.byKey(Key('line-note-${cart.lines.first.id}'));

bool hasFocus(WidgetTester tester, Finder field) {
  final editable = tester.widget<EditableText>(
    find.descendant(of: field, matching: find.byType(EditableText)),
  );
  return editable.focusNode.hasFocus;
}

Future<void> pumpPane(
  WidgetTester tester,
  CartController cart,
  TransactionDetailController detail,
) async {
  await tester.useSize(const Size(1000, 1400));
  await tester.pumpWidget(pane(cart, detail));
  await tester.pumpAndSettle();
}

String totalText(WidgetTester tester) =>
    tester.widget<MoneyText>(find.byKey(const Key('cart-total'))).text;

void main() {
  group('the note on a line', () {
    testWidgets('each line has a note button named for its product', (
      tester,
    ) async {
      final r = rig();
      r.cart.add(product('a'));
      await pumpPane(tester, r.cart, r.detail);

      expect(find.byTooltip('Catatan untuk Produk a'), findsOneWidget);
    });

    testWidgets('the dialog takes focus on its field as it opens', (
      tester,
    ) async {
      final r = rig();
      r.cart.add(product('a'));
      await pumpPane(tester, r.cart, r.detail);

      await tester.tap(noteButton(r.cart));
      await tester.pumpAndSettle();

      expect(noteDialogField, findsOneWidget);
      expect(hasFocus(tester, noteDialogField), isTrue);
    });

    testWidgets(
      'saving puts the note on the line and shows it under the name',
      (tester) async {
        final r = rig();
        r.cart.add(product('a'));
        await pumpPane(tester, r.cart, r.detail);

        await tester.tap(noteButton(r.cart));
        await tester.pumpAndSettle();
        await tester.enterText(noteDialogField, '  tidak pedas ');
        await tester.tap(find.byKey(const Key('line-note-save')));
        await tester.pumpAndSettle();

        expect(r.cart.lines.single.note, 'tidak pedas');
        expect(find.text('Catatan: tidak pedas'), findsOneWidget);
        expect(noteDialogField, findsNothing);
      },
    );

    testWidgets('the dialog opens with the note the line has, and clearing '
        'it removes it', (tester) async {
      final r = rig();
      r.cart.add(product('a'));
      r.cart.setLineNote(r.cart.lines.single.id, 'tanpa es');
      await pumpPane(tester, r.cart, r.detail);

      await tester.tap(noteButton(r.cart));
      await tester.pumpAndSettle();
      expect(find.widgetWithText(TextField, 'tanpa es'), findsOneWidget);
      await tester.enterText(noteDialogField, '');
      await tester.tap(find.byKey(const Key('line-note-save')));
      await tester.pumpAndSettle();

      expect(r.cart.lines.single.note, isNull);
    });

    testWidgets('cancel leaves the line as it was', (tester) async {
      final r = rig();
      r.cart.add(product('a'));
      await pumpPane(tester, r.cart, r.detail);

      await tester.tap(noteButton(r.cart));
      await tester.pumpAndSettle();
      await tester.enterText(noteDialogField, 'diabaikan');
      await tester.tap(find.text('Batal'));
      await tester.pumpAndSettle();

      expect(r.cart.lines.single.note, isNull);
    });

    testWidgets('the field stops at the 200 characters the server takes', (
      tester,
    ) async {
      final r = rig();
      r.cart.add(product('a'));
      await pumpPane(tester, r.cart, r.detail);

      await tester.tap(noteButton(r.cart));
      await tester.pumpAndSettle();
      await tester.enterText(noteDialogField, 'x' * 250);
      await tester.tap(find.byKey(const Key('line-note-save')));
      await tester.pumpAndSettle();

      expect(r.cart.lines.single.note, hasLength(maxLineNoteLength));
    });

    testWidgets('the button is filled once the line has a note, plain before', (
      tester,
    ) async {
      final r = rig();
      r.cart.add(product('a'));
      await pumpPane(tester, r.cart, r.detail);
      expect(
        tester.widget<IconButton>(noteButton(r.cart)).isSelected,
        isNot(isTrue),
      );

      r.cart.setLineNote(r.cart.lines.single.id, 'tanpa es');
      await tester.pumpAndSettle();

      expect(tester.widget<IconButton>(noteButton(r.cart)).isSelected, isTrue);
    });
  });

  // `pos-cart-panel.tsx`'s line discount dialog: a percent field and an amount field, applied as
  // typed, one emptying the other.
  group('the discount on a line', () {
    Finder discountButton(CartController cart) =>
        find.byKey(Key('line-discount-${cart.lines.first.id}'));

    testWidgets('each line has a discount button named for its product', (
      tester,
    ) async {
      final r = rig();
      r.cart.add(product('a'));
      await pumpPane(tester, r.cart, r.detail);

      expect(find.byTooltip('Diskon untuk Produk a'), findsOneWidget);
    });

    testWidgets('a percent is applied as typed and shown under the name', (
      tester,
    ) async {
      final r = rig();
      r.cart.add(product('a', price: 20000));
      await pumpPane(tester, r.cart, r.detail);

      await tester.tap(discountButton(r.cart));
      await tester.pumpAndSettle();
      await tester.enterText(
        find.byKey(const Key('line-discount-percent')),
        '10',
      );
      await tester.pumpAndSettle();

      expect(r.cart.lines.single.discountPercent, 10);
      await tester.tap(find.byKey(const Key('line-discount-close')));
      await tester.pumpAndSettle();
      expect(find.text('Diskon: 10%'), findsOneWidget);
      // What the row comes to is after its discount.
      expect(
        find.descendant(
          of: find.byType(CartLineTile),
          matching: find.text('Rp 18.000'),
        ),
        findsOneWidget,
      );
      expect(
        tester.widget<IconButton>(discountButton(r.cart)).isSelected,
        isTrue,
      );
    });

    testWidgets('typing an amount replaces the percent, never both', (
      tester,
    ) async {
      final r = rig();
      r.cart.add(product('a', price: 20000));
      await pumpPane(tester, r.cart, r.detail);
      await tester.tap(discountButton(r.cart));
      await tester.pumpAndSettle();
      await tester.enterText(
        find.byKey(const Key('line-discount-percent')),
        '10',
      );

      await tester.enterText(
        find.byKey(const Key('line-discount-amount')),
        '5000',
      );
      await tester.pumpAndSettle();

      expect(r.cart.lines.single.discountPercent, isNull);
      expect(r.cart.lines.single.discountAmount, 5000);
      expect(
        tester
            .widget<TextField>(find.byKey(const Key('line-discount-percent')))
            .controller!
            .text,
        isEmpty,
      );
    });
  });

  // The web puts the bill discount field in the cart footer. Here it is one line of the totals,
  // and the field opens in a dialog so the basket lines keep the room.
  group('the whole-bill discount', () {
    Finder billRow() => find.byKey(const Key('bill-discount'));

    Future<void> open(WidgetTester tester) async {
      await tester.tap(billRow());
      await tester.pumpAndSettle();
    }

    Future<void> save(WidgetTester tester) async {
      await tester.tap(find.byKey(const Key('bill-discount-save')));
      await tester.pumpAndSettle();
    }

    bool pressed(String key) => find
        .ancestor(of: find.byKey(Key(key)), matching: find.byType(FilledButton))
        .evaluate()
        .isNotEmpty;

    testWidgets('is one line of the totals, not a field in the cart', (
      tester,
    ) async {
      final r = rig();
      r.cart.add(product('a'));
      await pumpPane(tester, r.cart, r.detail);

      expect(billRow(), findsOneWidget);
      expect(find.text('Tambah'), findsOneWidget);
      expect(billField, findsNothing);
    });

    testWidgets('opens on Rp, with the field focused', (tester) async {
      final r = rig();
      r.cart.add(product('a'));
      await pumpPane(tester, r.cart, r.detail);

      await open(tester);

      expect(pressed('bill-discount-amount'), isTrue);
      expect(pressed('bill-discount-percent'), isFalse);
      expect(hasFocus(tester, billField), isTrue);
    });

    testWidgets(
      'a percent is rounded, shown on the line, and comes off the total',
      (tester) async {
        final r = rig();
        r.cart.add(product('a', price: 34815));
        await pumpPane(tester, r.cart, r.detail);

        await open(tester);
        await tester.tap(find.byKey(const Key('bill-discount-percent')));
        await tester.pumpAndSettle();
        await tester.enterText(billField, '10');
        await tester.pumpAndSettle();
        await save(tester);

        expect(r.cart.billDiscount, const BillDiscount(percent: 10));
        // The percent sits with the amount, not in the label (KONTRAK §10.2).
        // Two pieces, as on the web: the percent quiet, the amount beside it.
        final bill = find.byKey(const Key('bill-discount'));
        expect(
          find.descendant(of: bill, matching: find.text('10%')),
          findsOneWidget,
        );
        expect(
          find.descendant(of: bill, matching: find.text('-Rp 3.482')),
          findsOneWidget,
        );
        expect(totalText(tester), 'Rp 31.333');
      },
    );

    testWidgets('a flat amount comes off the total', (tester) async {
      final r = rig();
      r.cart.add(product('a', price: 20000));
      await pumpPane(tester, r.cart, r.detail);

      await open(tester);
      await tester.enterText(billField, '5000');
      await tester.pumpAndSettle();
      await save(tester);

      expect(r.cart.billDiscount, const BillDiscount(amount: 5000));
      expect(totalText(tester), 'Rp 15.000');
    });

    testWidgets('switching to the other mode drops the discount, as the web', (
      tester,
    ) async {
      final r = rig();
      r.cart.add(product('a', price: 20000));
      await pumpPane(tester, r.cart, r.detail);
      await open(tester);
      await tester.enterText(billField, '5000');
      await tester.pumpAndSettle();

      await tester.tap(find.byKey(const Key('bill-discount-percent')));
      await tester.pumpAndSettle();

      expect(r.cart.resolvedBillDiscount.amount, 0);
      expect(tester.widget<TextField>(billField).controller!.text, isEmpty);
    });

    testWidgets('nothing is applied until it is saved', (tester) async {
      final r = rig();
      r.cart.add(product('a', price: 20000));
      await pumpPane(tester, r.cart, r.detail);
      await open(tester);

      await tester.enterText(billField, '5000');
      await tester.pumpAndSettle();
      expect(r.cart.billDiscount, const BillDiscount());

      await tester.tap(find.byKey(const Key('bill-discount-cancel')));
      await tester.pumpAndSettle();
      expect(r.cart.billDiscount, const BillDiscount());
    });

    // KONTRAK-POS-FLUTTER §9.1: refused, never trimmed.
    testWidgets('an amount equal to the total cannot be saved, and says why', (
      tester,
    ) async {
      final r = rig();
      r.cart.add(product('a', price: 20000));
      await pumpPane(tester, r.cart, r.detail);
      await open(tester);

      await tester.enterText(billField, '20000');
      await tester.pumpAndSettle();

      final saveButton = tester.widget<FilledButton>(
        find.byKey(const Key('bill-discount-save')),
      );
      expect(saveButton.onPressed, isNull);
      expect(
        find.text(
          'Diskon nota harus lebih kecil dari total belanja Rp 20.000. Untuk '
          'memberi gratis, simpan tanpa diskon ini lalu bayar dengan Komplimen.',
        ),
        findsOneWidget,
      );
      // Below the row, so the Rp / % pair stays level with the field.
      final message = tester.getRect(
        find.byKey(const Key('bill-discount-too-large')),
      );
      expect(
        message.top,
        greaterThanOrEqualTo(tester.getRect(billField).bottom),
      );
      expect(r.cart.billDiscount, const BillDiscount());
    });

    testWidgets('a percent of 100 cannot be saved, 99 can', (tester) async {
      final r = rig();
      r.cart.add(product('a', price: 20000));
      await pumpPane(tester, r.cart, r.detail);
      await open(tester);
      await tester.tap(find.byKey(const Key('bill-discount-percent')));
      await tester.pumpAndSettle();

      await tester.enterText(billField, '100');
      await tester.pumpAndSettle();
      expect(
        tester
            .widget<FilledButton>(find.byKey(const Key('bill-discount-save')))
            .onPressed,
        isNull,
      );

      await tester.enterText(billField, '99');
      await tester.pumpAndSettle();
      expect(find.byKey(const Key('bill-discount-too-large')), findsNothing);
      await save(tester);
      expect(r.cart.billDiscount, const BillDiscount(percent: 99));
    });

    testWidgets('a saved discount can be removed from the dialog', (
      tester,
    ) async {
      final r = rig();
      r.cart.add(product('a', price: 20000));
      r.cart.setBillDiscount(const BillDiscount(amount: 5000));
      await pumpPane(tester, r.cart, r.detail);
      await open(tester);

      await tester.tap(find.byKey(const Key('bill-discount-remove')));
      await tester.pumpAndSettle();
      expect(r.cart.billDiscount, const BillDiscount());
    });

    testWidgets('opens with the discount of a resumed basket', (tester) async {
      final r = rig();
      r.cart.add(product('a', price: 20000));
      await pumpPane(tester, r.cart, r.detail);

      r.cart.replaceAll([
        CartLine(id: 'x', product: product('a', price: 20000), qty: 1),
      ], billDiscount: const BillDiscount(percent: 5));
      await tester.pumpAndSettle();
      await open(tester);

      expect(tester.widget<TextField>(billField).controller!.text, '5');
      expect(pressed('bill-discount-percent'), isTrue);
    });

    testWidgets('the Rp / % pair is as tall as the field beside it', (
      tester,
    ) async {
      final r = rig();
      r.cart.add(product('a'));
      await pumpPane(tester, r.cart, r.detail);
      await open(tester);

      final fieldBox = tester.getRect(billField);
      final pairBox = tester.getRect(
        find.byKey(const Key('bill-discount-mode')),
      );

      expect(pairBox.height, closeTo(fieldBox.height, 1));
      expect(pairBox.top, closeTo(fieldBox.top, 1));
    });

    testWidgets('shows no percent for none', (tester) async {
      final r = rig();
      r.cart.add(product('a'));
      await pumpPane(tester, r.cart, r.detail);

      expect(find.textContaining('%'), findsNothing);
    });
  });

  // `pos-cart-panel.tsx`'s action row: Hold, a More menu and Pay on one line.
  group('the actions', () {
    Widget paneWith(CartController cart, TransactionDetailController detail) =>
        harness(
          Scaffold(
            body: CartPane(
              cart: cart,
              detail: detail,
              onPay: () {},
              onHold: () {},
              onSplit: () {},
            ),
          ),
        );

    Future<void> pumpWith(WidgetTester tester, Size size) async {
      final r = rig();
      r.cart.add(product('a'));
      r.cart.add(product('a'));
      await tester.useSize(size);
      await tester.pumpWidget(paneWith(r.cart, r.detail));
      await tester.pumpAndSettle();
    }

    testWidgets('Hold, More and Pay sit in one row of one height', (
      tester,
    ) async {
      await pumpWith(tester, const Size(1000, 1400));

      final hold = tester.getRect(find.byKey(const Key('hold')));
      final more = tester.getRect(find.byKey(const Key('cart-more')));
      final pay = tester.getRect(find.byKey(const Key('pay')));
      for (final box in [more, pay]) {
        expect(box.top, closeTo(hold.top, 1));
        expect(box.height, closeTo(hold.height, 1));
      }
      expect(find.text('Pecah Nota'), findsNothing);
    });

    testWidgets('More holds the split and one kitchen ticket per category', (
      tester,
    ) async {
      await pumpWith(tester, const Size(1000, 1400));

      await tester.tap(find.byKey(const Key('cart-more')));
      await tester.pumpAndSettle();

      expect(find.byKey(const Key('split-bill')), findsOneWidget);
      expect(find.textContaining('Cetak '), findsOneWidget);
    });

    testWidgets('More holds Move items beside the split, when it is wired', (
      tester,
    ) async {
      final r = rig();
      r.cart.add(product('a'));
      r.cart.add(product('a'));
      await tester.useSize(const Size(1000, 1400));
      await tester.pumpWidget(
        harness(
          Scaffold(
            body: CartPane(
              cart: r.cart,
              detail: r.detail,
              onPay: () {},
              onSplit: () {},
              onMove: () {},
            ),
          ),
        ),
      );
      await tester.pumpAndSettle();

      await tester.tap(find.byKey(const Key('cart-more')));
      await tester.pumpAndSettle();

      expect(find.byKey(const Key('move-lines')), findsOneWidget);
      // The web's words (pos.ts `moveLines`).
      expect(find.text('Pindah barang'), findsOneWidget);
      expect(find.byKey(const Key('split-bill')), findsOneWidget);
    });

    testWidgets('Move items is not drawn without a handler, and it works with '
        'a single piece (unlike the split)', (tester) async {
      final r = rig();
      r.cart.add(product('a'));
      await tester.useSize(const Size(1000, 1400));
      await tester.pumpWidget(
        harness(
          Scaffold(
            body: CartPane(
              cart: r.cart,
              detail: r.detail,
              onPay: () {},
              onSplit: () {},
            ),
          ),
        ),
      );
      await tester.pumpAndSettle();
      expect(find.byKey(const Key('cart-more')), findsOneWidget);
      await tester.tap(find.byKey(const Key('cart-more')));
      await tester.pumpAndSettle();
      expect(find.byKey(const Key('move-lines')), findsNothing);
      await tester.tapAt(Offset.zero);
      await tester.pumpAndSettle();

      await tester.pumpWidget(
        harness(
          Scaffold(
            body: CartPane(
              cart: r.cart,
              detail: r.detail,
              onPay: () {},
              onMove: () {},
            ),
          ),
        ),
      );
      await tester.pumpAndSettle();
      await tester.tap(find.byKey(const Key('cart-more')));
      await tester.pumpAndSettle();
      expect(find.byKey(const Key('move-lines')), findsOneWidget);
    });

    testWidgets('a narrow pane keeps only the icons of Hold and More', (
      tester,
    ) async {
      await pumpWith(tester, const Size(340, 900));

      expect(find.text('Tahan'), findsNothing);
      expect(find.text('Lainnya'), findsNothing);
      expect(find.byKey(const Key('pay')), findsOneWidget);
    });
  });

  // KONTRAK-POS-FLUTTER §12.1: "Cetak Tagihan" is the first item of More, above the split, on the
  // wide pane and on the phone's sheet alike.
  group('Cetak Tagihan', () {
    Widget paneWith(
      CartController cart,
      TransactionDetailController detail, {
      VoidCallback? onPrintBill,
    }) => harness(
      Scaffold(
        body: CartPane(
          cart: cart,
          detail: detail,
          onPay: () {},
          onHold: () {},
          onSplit: () {},
          onMove: () {},
          onPrintBill: onPrintBill,
        ),
      ),
    );

    final printBill = find.byKey(const Key('print-bill'));

    for (final (name, size) in [
      ('the wide pane', const Size(1000, 1400)),
      ('the phone sheet', const Size(340, 900)),
    ]) {
      testWidgets('is the first item of More on $name', (tester) async {
        final r = rig();
        r.cart.add(product('a'));
        r.cart.add(product('a'));
        await tester.useSize(size);
        await tester.pumpWidget(paneWith(r.cart, r.detail, onPrintBill: () {}));
        await tester.pumpAndSettle();

        await tester.tap(find.byKey(const Key('cart-more')));
        await tester.pumpAndSettle();

        expect(printBill, findsOneWidget);
        expect(find.text('Cetak Tagihan'), findsOneWidget);
        final items = tester
            .widgetList<MenuItemButton>(find.byType(MenuItemButton))
            .toList();
        expect(items.first.key, const Key('print-bill'));
        expect(
          tester.getRect(printBill).top,
          lessThan(tester.getRect(find.byKey(const Key('split-bill'))).top),
        );
      });
    }

    testWidgets('calls for the print, and leaves the basket as it is', (
      tester,
    ) async {
      final r = rig();
      r.cart.add(product('a'));
      var printed = 0;
      await tester.useSize(const Size(1000, 1400));
      await tester.pumpWidget(
        paneWith(r.cart, r.detail, onPrintBill: () => printed++),
      );
      await tester.pumpAndSettle();

      for (var i = 0; i < 2; i++) {
        await tester.tap(find.byKey(const Key('cart-more')));
        await tester.pumpAndSettle();
        await tester.tap(printBill);
        await tester.pumpAndSettle();
      }

      expect(printed, 2);
      expect(r.cart.lines, hasLength(1));
      expect(totalText(tester), 'Rp 10.000');
    });

    testWidgets('an empty cart offers no bill to print', (tester) async {
      final r = rig();
      await tester.useSize(const Size(1000, 1400));
      await tester.pumpWidget(paneWith(r.cart, r.detail, onPrintBill: () {}));
      await tester.pumpAndSettle();

      // R-26: the actions row, More included, is not drawn on an empty cart.
      expect(find.byKey(const Key('cart-more')), findsNothing);
      expect(printBill, findsNothing);
    });
  });

  // KONTRAK-POS-FLUTTER §10: the promotions must not make the footer taller.
  group('the compact footer', () {
    const open = POSPromotionSchedule(channelPos: true);
    POSPromotionRule rule(
      String id, {
      String name = 'Promo',
      String result = 'TRANSACTION_DISCOUNT',
      bool isManual = false,
      String? conditionNote,
    }) => POSPromotionRule(
      id: id,
      name: name,
      conditionType: 'ITEM_QTY',
      minQty: 1,
      resultType: result,
      formula: '10',
      isManual: isManual,
      conditionNote: conditionNote,
      condition: const POSPromotionTargets(scope: 'ALL'),
      result: const POSPromotionTargets(scope: 'ALL'),
      schedule: open,
    );

    ({CartController cart, TransactionDetailController detail}) promoRig(
      List<POSPromotionRule> rules,
    ) {
      final r = rig();
      r.cart.setPricing(
        PricingSnapshot(
          promotions: POSPromotionSyncResponse(
            enabled: true,
            promotions: rules,
          ),
        ),
      );
      return r;
    }

    Widget paneWith(
      CartController cart,
      TransactionDetailController detail, {
      bool canOverridePromotion = false,
    }) => harness(
      Scaffold(
        body: CartPane(
          cart: cart,
          detail: detail,
          onPay: () {},
          permissions: PromotionPermissions.fixed(
            canOverridePromotion: canOverridePromotion,
          ),
        ),
      ),
    );

    Future<void> pumpWith(
      WidgetTester tester,
      CartController cart,
      TransactionDetailController detail, {
      bool canOverridePromotion = false,
    }) async {
      await tester.useSize(const Size(1000, 1400));
      await tester.pumpWidget(
        paneWith(cart, detail, canOverridePromotion: canOverridePromotion),
      );
      await tester.pumpAndSettle();
    }

    String summaryText(WidgetTester tester) => tester
        .widget<Text>(
          find.descendant(
            of: find.byKey(const Key('totals-summary')),
            matching: find.byType(Text),
          ),
        )
        .data!;

    testWidgets(
      'one summary row, the discount first, the promotions folded in',
      (tester) async {
        final r = promoRig([
          rule('t1', name: 'Hemat Satu'),
          rule('t2', name: 'Hemat Dua'),
        ]);
        r.cart.add(product('a', price: 20000));
        r.cart.setLineDiscount(
          r.cart.lines.single.id,
          const CartDiscountAmount(1000),
        );
        await pumpWith(tester, r.cart, r.detail);

        expect(find.byKey(const Key('totals-summary')), findsOneWidget);
        final text = summaryText(tester);
        expect(text, startsWith('Diskon -Rp '));
        expect(text, contains('Subtotal Rp 20.000'));
        expect(text, isNot(contains('Pajak')));
        // Named only in the Rincian dialog, never in the footer.
        expect(find.text('Hemat Satu'), findsNothing);
        final summary = tester.widget<Text>(
          find.descendant(
            of: find.byKey(const Key('totals-summary')),
            matching: find.byType(Text),
          ),
        );
        expect(summary.maxLines, 1);
        expect(summary.overflow, TextOverflow.ellipsis);
      },
    );

    // The web's order (pos-cart-panel.tsx `totalsSummary`): discount, then tax, then subtotal.
    testWidgets('puts the tax between the discount and the subtotal', (
      tester,
    ) async {
      final cart = CartController(
        analytics: FakeAnalytics(),
        preferences: const POSPreferences(
          requireShift: false,
          taxEnabled: true,
        ),
      );
      final r = rig();
      addTearDown(cart.dispose);
      cart.add(
        product('a', price: 20000).copyWith(
          taxId: 't',
          tax: const ProductTax(id: 't', rate: 10),
        ),
      );
      cart.setLineDiscount(
        cart.lines.single.id,
        const CartDiscountAmount(1000),
      );
      await pumpWith(tester, cart, r.detail);

      expect(
        summaryText(tester),
        matches(
          RegExp(
            r'^Diskon -Rp [\d.]+ · Pajak Rp [\d.]+ · Subtotal Rp 20\.000$',
          ),
        ),
      );
    });

    testWidgets(
      'the summary row is 24 high and the bill discount row 32, as on the web',
      (tester) async {
        final r = rig();
        r.cart.add(product('a'));
        await pumpPane(tester, r.cart, r.detail);
        expect(
          tester.getSize(find.byKey(const Key('totals-summary'))).height,
          24,
        );
        expect(
          tester.getSize(find.byKey(const Key('bill-discount'))).height,
          32,
        );
      },
    );

    testWidgets(
      'an empty bill discount offers Tambah with a plus, a set one a pencil',
      (tester) async {
        final r = rig();
        r.cart.add(product('a', price: 20000));
        await pumpPane(tester, r.cart, r.detail);
        final bill = find.byKey(const Key('bill-discount'));
        expect(
          find.descendant(of: bill, matching: find.text('Tambah')),
          findsOneWidget,
        );
        expect(
          find.descendant(of: bill, matching: find.byIcon(Icons.add)),
          findsOneWidget,
        );
        expect(
          find.descendant(of: bill, matching: find.byIcon(Icons.edit_outlined)),
          findsNothing,
        );

        r.cart.setBillDiscount(const BillDiscount(percent: 10));
        await tester.pumpAndSettle();
        expect(
          find.descendant(of: bill, matching: find.text('10%')),
          findsOneWidget,
        );
        expect(
          find.descendant(of: bill, matching: find.text('-Rp 2.000')),
          findsOneWidget,
        );
        expect(
          find.descendant(of: bill, matching: find.byIcon(Icons.edit_outlined)),
          findsOneWidget,
        );
      },
    );

    // Review 5: what the cashier saved decides set or not, as the web's hasBillDiscount; a saved
    // discount that nothing is left to take from still shows, at Rp 0.
    testWidgets('a saved bill discount cut to nothing still shows, at Rp 0', (
      tester,
    ) async {
      final r = rig();
      r.cart.add(product('a'));
      r.cart.setBillDiscount(const BillDiscount(amount: 1000));
      r.cart.setLineDiscount(
        r.cart.lines.single.id,
        const CartDiscountAmount(10000),
      );
      await pumpPane(tester, r.cart, r.detail);

      final bill = find.byKey(const Key('bill-discount'));
      expect(
        find.descendant(of: bill, matching: find.text('-Rp 0')),
        findsOneWidget,
      );
      expect(
        find.descendant(of: bill, matching: find.byIcon(Icons.edit_outlined)),
        findsOneWidget,
      );
      expect(
        find.descendant(of: bill, matching: find.text('Tambah')),
        findsNothing,
      );
    });

    // Review 12: a percent that does not read as a number cannot be saved; saving it used to
    // remove the discount without a word.
    // With a comma the dots are thousands separators: "1.2.3,4" is 123,4%.
    testWidgets('a percent over 100 cannot be saved', (tester) async {
      final r = rig();
      r.cart.add(product('a', price: 20000));
      r.cart.setBillDiscount(const BillDiscount(percent: 10));
      await pumpPane(tester, r.cart, r.detail);
      await tester.tap(find.byKey(const Key('bill-discount')));
      await tester.pumpAndSettle();

      await tester.enterText(
        find.byKey(const Key('bill-discount-field')),
        '1.2.3,4',
      );
      await tester.pumpAndSettle();

      expect(
        tester
            .widget<FilledButton>(find.byKey(const Key('bill-discount-save')))
            .onPressed,
        isNull,
      );
      expect(r.cart.billDiscount, const BillDiscount(percent: 10));
    });

    testWidgets('a cart without discounts shows the subtotal alone', (
      tester,
    ) async {
      final r = rig();
      r.cart.add(product('a'));
      await pumpPane(tester, r.cart, r.detail);
      expect(summaryText(tester), 'Subtotal Rp 10.000');
    });

    testWidgets('Rincian names every figure behind the total, and only reads', (
      tester,
    ) async {
      final r = promoRig([rule('t1', name: 'Hemat Satu')]);
      r.cart.add(product('a', price: 20000));
      r.cart.setBillDiscount(const BillDiscount(amount: 1000));
      await pumpWith(tester, r.cart, r.detail);

      await tester.tap(find.byKey(const Key('totals-summary')));
      await tester.pumpAndSettle();

      final dialog = find.byType(AlertDialog);
      expect(
        find.descendant(of: dialog, matching: find.text('Rincian')),
        findsOneWidget,
      );
      expect(
        find.descendant(of: dialog, matching: find.text('Hemat Satu')),
        findsOneWidget,
      );
      expect(
        find.descendant(of: dialog, matching: find.text('-Rp 2.000')),
        findsOneWidget,
      );
      expect(
        find.descendant(of: dialog, matching: find.text('Diskon Nota')),
        findsOneWidget,
      );
      // The bill discount's own figure, on its own row.
      final billRow = find
          .ancestor(
            of: find.descendant(of: dialog, matching: find.text('Diskon Nota')),
            matching: find.byType(Row),
          )
          .first;
      expect(
        find.descendant(of: billRow, matching: find.text('-Rp 1.000')),
        findsOneWidget,
      );
      expect(
        find.descendant(of: dialog, matching: find.text('Rp 17.000')),
        findsOneWidget,
      );
      expect(
        find.descendant(of: dialog, matching: find.byType(TextField)),
        findsNothing,
      );
    });

    testWidgets(
      'no Promo button without a hand-picked or removable promotion',
      (tester) async {
        final r = promoRig([rule('t1')]);
        r.cart.add(product('a'));
        await pumpWith(tester, r.cart, r.detail);
        expect(find.byKey(const Key('promo-transaction-open')), findsNothing);
      },
    );

    testWidgets(
      'the Promo button sits in the bill discount row, at its height',
      (tester) async {
        final r = promoRig([rule('m1', name: 'Follow IG', isManual: true)]);
        r.cart.add(product('a'));
        await pumpWith(tester, r.cart, r.detail);

        final promo = tester.getRect(
          find.byKey(const Key('promo-transaction-open')),
        );
        final bill = tester.getRect(find.byKey(const Key('bill-discount')));
        expect(promo.top, closeTo(bill.top, 1));
        expect(promo.height, closeTo(bill.height, 1));
        expect(find.text('Promo'), findsOneWidget);
      },
    );

    // The web hides the word below a 22rem (352px) row: the phone sheet.
    for (final (width, labelled) in const [(351.0, false), (353.0, true)]) {
      testWidgets(
        'the Promo button at a ${width}px pane shows its word: $labelled',
        (tester) async {
          final r = promoRig([rule('m1', name: 'Follow IG', isManual: true)]);
          r.cart.add(product('a'));
          await tester.useSize(const Size(1000, 1400));
          await tester.pumpWidget(
            harness(
              Scaffold(
                body: Align(
                  alignment: Alignment.topLeft,
                  child: SizedBox(
                    // The row is the pane less its 16px padding on each side.
                    width: width + 32,
                    child: CartPane(
                      cart: r.cart,
                      detail: r.detail,
                      onPay: () {},
                    ),
                  ),
                ),
              ),
            ),
          );
          await tester.pumpAndSettle();
          final promo = find.byKey(const Key('promo-transaction-open'));
          expect(promo, findsOneWidget);
          expect(
            find.descendant(of: promo, matching: find.text('Promo')),
            labelled ? findsOneWidget : findsNothing,
          );
        },
      );
    }

    testWidgets(
      'Promo Transaksi picks a hand-picked promotion and puts it back',
      (tester) async {
        final r = promoRig([
          rule(
            'm1',
            name: 'Follow IG',
            isManual: true,
            conditionNote: 'Tunjukkan akun',
          ),
        ]);
        r.cart.add(product('a', price: 20000));
        await pumpWith(tester, r.cart, r.detail);

        await tester.tap(find.byKey(const Key('promo-transaction-open')));
        await tester.pumpAndSettle();
        expect(find.text('Tunjukkan akun'), findsOneWidget);
        await tester.tap(find.byKey(const Key('promo-use-m1')));
        await tester.pumpAndSettle();
        expect(r.cart.payable, 18000);
        expect(find.text('Batalkan'), findsOneWidget);

        await tester.tap(find.byKey(const Key('promo-use-m1')));
        await tester.pumpAndSettle();
        expect(r.cart.payable, 20000);
      },
    );

    // KONTRAK-PERBAIKAN-AKHIR "Promo yang dilepas bisa dipakai lagi", revised: the hand-picked
    // promotions' Batalkan / Gunakan pair, without a confirmation.
    testWidgets(
      'an automatic promotion is turned off and on again from Promo Transaksi',
      (tester) async {
        final r = promoRig([
          rule('t1', name: 'Hemat Satu', conditionNote: 'Minimal 1'),
          rule('t2', name: 'Hemat Dua'),
        ]);
        r.cart.add(product('a', price: 20000));
        final payable = r.cart.payable;
        await pumpWith(tester, r.cart, r.detail, canOverridePromotion: true);

        await tester.tap(find.byKey(const Key('promo-transaction-open')));
        await tester.pumpAndSettle();
        // The web's words (pos.ts): promoTransactionApplied.
        expect(find.text('Dipakai · -Rp 2.000'), findsOneWidget);
        final toggle = find.byKey(const Key('promo-toggle-t1'));
        expect(
          find.descendant(of: toggle, matching: find.text('Batalkan')),
          findsOneWidget,
        );
        await tester.tap(toggle);
        await tester.pumpAndSettle();

        expect(
          r.cart.transactionPromotions.map((p) => p.promotionId),
          isNot(contains('t1')),
        );
        expect(r.cart.promotionHeader.excludedPromotionIds, ['t1']);
        // Still listed, in its place, with its condition and Gunakan.
        expect(find.text('Hemat Satu'), findsOneWidget);
        expect(find.text('Minimal 1'), findsOneWidget);
        // The one that lands in its stead is listed after it, in the order of the sync.
        expect(
          tester.getRect(toggle).top,
          lessThan(
            tester.getRect(find.byKey(const Key('promo-toggle-t2'))).top,
          ),
        );
        expect(
          find.descendant(of: toggle, matching: find.text('Gunakan')),
          findsOneWidget,
        );
        expect(find.text('Lepas promo'), findsNothing);

        await tester.tap(toggle);
        await tester.pumpAndSettle();
        expect(r.cart.payable, payable);
        expect(r.cart.promotionHeader, const CartPromotionHeader());
      },
    );

    testWidgets(
      'the Promo button stays while every automatic promotion is turned off',
      (tester) async {
        final r = promoRig([rule('t1')]);
        r.cart.add(product('a'));
        r.cart.removePromotion('t1', '10');
        await pumpWith(tester, r.cart, r.detail, canOverridePromotion: true);
        expect(find.byKey(const Key('promo-transaction-open')), findsOneWidget);
      },
    );

    testWidgets('without the permission there is no Gunakan to turn it on', (
      tester,
    ) async {
      final r = promoRig([rule('t1'), rule('m1', isManual: true)]);
      r.cart.add(product('a'));
      r.cart.removePromotion('t1', '10');
      await pumpWith(tester, r.cart, r.detail);
      await tester.tap(find.byKey(const Key('promo-transaction-open')));
      await tester.pumpAndSettle();
      expect(find.byKey(const Key('promo-toggle-t1')), findsNothing);
    });

    testWidgets('the footer is no taller with promotions than without', (
      tester,
    ) async {
      double footerHeight() =>
          tester.getRect(find.byKey(const Key('cart-footer'))).height;

      final plain = rig();
      plain.cart.add(product('a'));
      plain.cart.setLineDiscount(
        plain.cart.lines.single.id,
        const CartDiscountAmount(500),
      );
      await pumpPane(tester, plain.cart, plain.detail);
      final before = footerHeight();

      final promoted = promoRig([
        rule('t1'),
        rule('t2'),
        rule('m1', isManual: true),
      ]);
      promoted.cart.add(product('a'));
      promoted.cart.setLineDiscount(
        promoted.cart.lines.single.id,
        const CartDiscountAmount(500),
      );
      await pumpWith(tester, promoted.cart, promoted.detail);

      expect(footerHeight(), lessThanOrEqualTo(before));
    });
  });

  // KONTRAK-POS-FLUTTER §6: each promotion by name with its rupiah, the starting discount by where
  // it came from, never formula syntax.
  group('a promoted line', () {
    POSPromotionRule itemRule({
      bool allowOtherDiscounts = true,
      String formula = '10',
    }) => POSPromotionRule(
      id: 'p1',
      name: 'Jam Ngopi',
      conditionType: 'ITEM_QTY',
      minQty: 1,
      resultType: 'ITEM_DISCOUNT',
      formula: formula,
      allowOtherDiscounts: allowOtherDiscounts,
      condition: const POSPromotionTargets(scope: 'ALL'),
      result: const POSPromotionTargets(scope: 'ALL'),
      schedule: const POSPromotionSchedule(channelPos: true),
    );

    ({CartController cart, TransactionDetailController detail}) lineRig(
      List<POSPromotionRule> rules, {
      bool adjustments = false,
    }) {
      final r = rig();
      r.cart.setPricing(
        PricingSnapshot(
          promotions: POSPromotionSyncResponse(
            enabled: true,
            promotions: rules,
          ),
          priceAdjustments: adjustments
              ? const POSPriceAdjustmentSyncResponse(
                  enabled: true,
                  generalCategoryId: 'umum',
                )
              : null,
        ),
      );
      return r;
    }

    Future<void> pumpLine(
      WidgetTester tester,
      CartController cart,
      TransactionDetailController detail, {
      bool canOverridePromotion = false,
      bool canOverrideInitialDiscount = false,
    }) async {
      await tester.useSize(const Size(1000, 1400));
      await tester.pumpWidget(
        harness(
          Scaffold(
            body: CartPane(
              cart: cart,
              detail: detail,
              onPay: () {},
              permissions: PromotionPermissions.fixed(
                canOverridePromotion: canOverridePromotion,
                canOverrideInitialDiscount: canOverrideInitialDiscount,
              ),
            ),
          ),
        ),
      );
      await tester.pumpAndSettle();
    }

    Finder inLine(Finder f) =>
        find.descendant(of: find.byType(CartLineTile), matching: f);

    testWidgets('shows the promotion by name with what it takes off', (
      tester,
    ) async {
      final r = lineRig([itemRule()]);
      r.cart.add(product('a', price: 20000));
      await pumpLine(tester, r.cart, r.detail);

      expect(inLine(find.text('Jam Ngopi')), findsOneWidget);
      expect(inLine(find.text('-Rp 2.000')), findsOneWidget);
    });

    testWidgets(
      'shows a starting discount by where it came from, never the formula',
      (tester) async {
        final r = lineRig(const [], adjustments: true);
        r.cart.add(
          product('a', price: 20000).copyWith(defaultDiscountFormula: '5+#500'),
        );
        await pumpLine(tester, r.cart, r.detail);

        expect(inLine(find.text('Diskon barang 5% + Rp 500')), findsOneWidget);
        expect(inLine(find.textContaining('#')), findsNothing);
      },
    );

    testWidgets('an exclusive promotion locks the line discount and says why', (
      tester,
    ) async {
      final r = lineRig([itemRule(allowOtherDiscounts: false)]);
      r.cart.add(product('a', price: 20000));
      await pumpLine(tester, r.cart, r.detail);

      expect(
        inLine(
          find.text(
            'Jam Ngopi tidak bisa digabung dengan diskon lain, jadi baris ini tidak bisa diberi diskon.',
          ),
        ),
        findsOneWidget,
      );
      final button = tester.widget<IconButton>(
        find.byKey(Key('line-discount-${r.cart.lines.single.id}')),
      );
      expect(button.onPressed, isNull);
    });

    testWidgets('a cashier who may take promotions off does it from the line', (
      tester,
    ) async {
      final r = lineRig([itemRule(allowOtherDiscounts: false)]);
      r.cart.add(product('a', price: 20000));
      await pumpLine(tester, r.cart, r.detail, canOverridePromotion: true);

      await tester.tap(
        find.byKey(Key('line-discount-${r.cart.lines.single.id}')),
      );
      await tester.pumpAndSettle();
      // The cashier's own fields stay locked while the promotion holds the line.
      expect(find.byKey(const Key('line-discount-percent')), findsNothing);
      final payable = r.cart.payable;
      final toggle = find.byKey(const Key('line-promo-toggle-p1'));
      expect(
        find.descendant(of: toggle, matching: find.text('Batalkan')),
        findsOneWidget,
      );
      await tester.tap(toggle);
      await tester.pumpAndSettle();

      expect(r.cart.lines.single.promotions, isNull);
      expect(
        r.cart.promotionHeader.discountOverrides.single.lineId,
        r.cart.lines.single.id,
      );
      // Still named, with Gunakan to put it back.
      expect(
        find.descendant(
          of: find.byType(AlertDialog),
          matching: find.text('Jam Ngopi'),
        ),
        findsOneWidget,
      );
      expect(
        find.descendant(of: toggle, matching: find.text('Gunakan')),
        findsOneWidget,
      );

      await tester.tap(toggle);
      await tester.pumpAndSettle();
      expect(r.cart.lines.single.promotions?.single.promotionId, 'p1');
      expect(r.cart.payable, payable);
      expect(r.cart.promotionHeader, const CartPromotionHeader());
    });

    testWidgets(
      'a promotion turned off on another line is offered on this one too',
      (tester) async {
        final r = lineRig([itemRule()]);
        r.cart
          ..add(product('a', price: 20000))
          ..add(product('b', price: 20000));
        r.cart.removePromotion('p1', '10', lineId: r.cart.lines.first.id);
        await pumpLine(tester, r.cart, r.detail, canOverridePromotion: true);
        await tester.tap(
          find.byKey(Key('line-discount-${r.cart.lines.last.id}')),
        );
        await tester.pumpAndSettle();
        await tester.tap(find.byKey(const Key('line-promo-toggle-p1')));
        await tester.pumpAndSettle();
        expect(r.cart.lines.every((l) => l.promotions != null), isTrue);
      },
    );

    testWidgets(
      'without the permission a turned-off promotion is not offered',
      (tester) async {
        final r = lineRig([itemRule()]);
        r.cart.add(product('a', price: 20000));
        r.cart.removePromotion('p1', '10', lineId: r.cart.lines.single.id);
        await pumpLine(tester, r.cart, r.detail);
        await tester.tap(
          find.byKey(Key('line-discount-${r.cart.lines.single.id}')),
        );
        await tester.pumpAndSettle();
        expect(find.byKey(const Key('line-promo-toggle-p1')), findsNothing);
        expect(
          find.descendant(
            of: find.byType(AlertDialog),
            matching: find.text('Jam Ngopi'),
          ),
          findsNothing,
        );
      },
    );

    testWidgets(
      'without the permission there is no way to take a promotion off',
      (tester) async {
        final r = lineRig([itemRule()]);
        r.cart.add(product('a', price: 20000));
        await pumpLine(tester, r.cart, r.detail);
        await tester.tap(
          find.byKey(Key('line-discount-${r.cart.lines.single.id}')),
        );
        await tester.pumpAndSettle();
        expect(find.byKey(const Key('line-promo-toggle-p1')), findsNothing);
      },
    );

    testWidgets(
      'a starting discount is removed with the permission, and logged',
      (tester) async {
        final r = lineRig(const [], adjustments: true);
        r.cart.add(
          product('a', price: 20000).copyWith(defaultDiscountFormula: '5'),
        );
        await pumpLine(
          tester,
          r.cart,
          r.detail,
          canOverrideInitialDiscount: true,
        );

        await tester.tap(
          find.byKey(Key('line-discount-${r.cart.lines.single.id}')),
        );
        await tester.pumpAndSettle();
        await tester.tap(find.byKey(const Key('initial-discount-toggle')));
        await tester.pumpAndSettle();

        expect(r.cart.lines.single.initialDiscount, isNull);
        expect(r.cart.promotionHeader.discountOverrides.single.before, '5');
      },
    );

    testWidgets('a starting discount is changed with the permission', (
      tester,
    ) async {
      final r = lineRig(const [], adjustments: true);
      r.cart.add(
        product('a', price: 20000).copyWith(defaultDiscountFormula: '5'),
      );
      await pumpLine(
        tester,
        r.cart,
        r.detail,
        canOverrideInitialDiscount: true,
      );

      await tester.tap(
        find.byKey(Key('line-discount-${r.cart.lines.single.id}')),
      );
      await tester.pumpAndSettle();
      await tester.tap(find.byKey(const Key('initial-discount-change')));
      await tester.pumpAndSettle();
      await tester.enterText(
        find.byKey(const Key('initial-discount-field')),
        '3',
      );
      // The mode already pressed: tapping it again keeps what was typed (the web's
      // `if (initialMode === mode) return`).
      await tester.tap(find.byKey(const Key('initial-discount-percent')));
      await tester.pumpAndSettle();
      expect(
        tester
            .widget<TextField>(find.byKey(const Key('initial-discount-field')))
            .controller!
            .text,
        '3',
      );
      await tester.tap(find.byKey(const Key('initial-discount-save')));
      await tester.pumpAndSettle();

      expect(r.cart.lines.single.initialDiscount?.formula, '3');
    });

    testWidgets('Rp pressed twice keeps the amount, and saves it as #', (
      tester,
    ) async {
      final r = lineRig(const [], adjustments: true);
      r.cart.add(
        product('a', price: 20000).copyWith(defaultDiscountFormula: '5'),
      );
      await pumpLine(
        tester,
        r.cart,
        r.detail,
        canOverrideInitialDiscount: true,
      );
      await tester.tap(
        find.byKey(Key('line-discount-${r.cart.lines.single.id}')),
      );
      await tester.pumpAndSettle();
      await tester.tap(find.byKey(const Key('initial-discount-change')));
      await tester.pumpAndSettle();
      await tester.tap(find.byKey(const Key('initial-discount-amount')));
      await tester.pumpAndSettle();
      await tester.enterText(
        find.byKey(const Key('initial-discount-field')),
        '500',
      );
      await tester.tap(find.byKey(const Key('initial-discount-amount')));
      await tester.pumpAndSettle();
      await tester.tap(find.byKey(const Key('initial-discount-save')));
      await tester.pumpAndSettle();

      expect(r.cart.lines.single.initialDiscount?.formula, '#500');
    });

    // Review 1: the web's CurrencyInput takes two decimals; a longer one the formula cannot hold
    // used to remove the starting discount and log `after: null`.
    testWidgets('a starting discount typed with five decimals keeps two', (
      tester,
    ) async {
      final r = lineRig(const [], adjustments: true);
      r.cart.add(
        product('a', price: 20000).copyWith(defaultDiscountFormula: '5'),
      );
      await pumpLine(
        tester,
        r.cart,
        r.detail,
        canOverrideInitialDiscount: true,
      );

      await tester.tap(
        find.byKey(Key('line-discount-${r.cart.lines.single.id}')),
      );
      await tester.pumpAndSettle();
      await tester.tap(find.byKey(const Key('initial-discount-change')));
      await tester.pumpAndSettle();
      await tester.enterText(
        find.byKey(const Key('initial-discount-field')),
        '12,34567',
      );
      await tester.tap(find.byKey(const Key('initial-discount-save')));
      await tester.pumpAndSettle();

      expect(r.cart.lines.single.initialDiscount?.formula, '12.34');
    });

    testWidgets('a cashier step typed with five decimals is not dropped', (
      tester,
    ) async {
      final r = lineRig(const [], adjustments: true);
      r.cart.add(
        product('a', price: 20000).copyWith(defaultDiscountFormula: '5'),
      );
      await pumpLine(tester, r.cart, r.detail);

      await tester.tap(
        find.byKey(Key('line-discount-${r.cart.lines.single.id}')),
      );
      await tester.pumpAndSettle();
      await tester.enterText(
        find.byKey(const Key('line-discount-percent')),
        '12,34567',
      );
      await tester.pumpAndSettle();

      expect(r.cart.lines.single.discountPercent, 12.34);
      expect(lineManualFormula(r.cart.lines.single), contains('12.34'));
    });

    // Review 4: the web opens the change dialog on %.
    testWidgets('the change dialog opens on percent', (tester) async {
      final r = lineRig(const [], adjustments: true);
      r.cart.add(
        product('a', price: 20000).copyWith(defaultDiscountFormula: '5'),
      );
      await pumpLine(
        tester,
        r.cart,
        r.detail,
        canOverrideInitialDiscount: true,
      );
      await tester.tap(
        find.byKey(Key('line-discount-${r.cart.lines.single.id}')),
      );
      await tester.pumpAndSettle();
      await tester.tap(find.byKey(const Key('initial-discount-change')));
      await tester.pumpAndSettle();
      await tester.enterText(
        find.byKey(const Key('initial-discount-field')),
        '3',
      );
      await tester.tap(find.byKey(const Key('initial-discount-save')));
      await tester.pumpAndSettle();

      expect(r.cart.lines.single.initialDiscount?.formula, '3');
    });

    // KONTRAK-PERBAIKAN-AKHIR TAMBAHAN: Batalkan / Gunakan, the cancelled one still named by the
    // line's own starting discount.
    testWidgets(
      'a starting discount is cancelled and used again from the line',
      (tester) async {
        final r = lineRig(const [], adjustments: true);
        r.cart.add(
          product('a', price: 20000).copyWith(defaultDiscountFormula: '5'),
        );
        final payable = r.cart.payable;
        await pumpLine(
          tester,
          r.cart,
          r.detail,
          canOverrideInitialDiscount: true,
        );
        await tester.tap(
          find.byKey(Key('line-discount-${r.cart.lines.single.id}')),
        );
        await tester.pumpAndSettle();
        final toggle = find.byKey(const Key('initial-discount-toggle'));
        expect(
          find.descendant(of: toggle, matching: find.text('Batalkan')),
          findsOneWidget,
        );
        await tester.tap(toggle);
        await tester.pumpAndSettle();

        final dialog = find.byType(AlertDialog);
        expect(
          find.descendant(of: dialog, matching: find.text('Diskon barang 5%')),
          findsOneWidget,
        );
        expect(
          find.descendant(of: dialog, matching: find.textContaining('-Rp')),
          findsNothing,
        );
        expect(
          find.descendant(of: toggle, matching: find.text('Gunakan')),
          findsOneWidget,
        );
        expect(
          find.byKey(const Key('initial-discount-change')),
          findsOneWidget,
        );

        await tester.tap(toggle);
        await tester.pumpAndSettle();
        expect(r.cart.lines.single.initialDiscount?.formula, '5');
        expect(r.cart.payable, payable);
        expect(r.cart.promotionHeader.discountOverrides, isEmpty);
      },
    );

    // Review 3: once cancelled there is no figure to show, and the change dialog names the item
    // (the web's openInitialEdit), not a formula.
    testWidgets(
      'a cancelled starting discount keeps Ubah, named for the item',
      (tester) async {
        final r = lineRig(const [], adjustments: true);
        r.cart.add(
          product('a', price: 20000).copyWith(defaultDiscountFormula: '5'),
        );
        await pumpLine(
          tester,
          r.cart,
          r.detail,
          canOverrideInitialDiscount: true,
        );
        await tester.tap(
          find.byKey(Key('line-discount-${r.cart.lines.single.id}')),
        );
        await tester.pumpAndSettle();
        await tester.tap(find.byKey(const Key('initial-discount-toggle')));
        await tester.pumpAndSettle();

        final dialog = find.byType(AlertDialog);
        expect(
          find.descendant(of: dialog, matching: find.text('-Rp 0')),
          findsNothing,
        );
        expect(
          find.byKey(const Key('initial-discount-change')),
          findsOneWidget,
        );

        await tester.tap(find.byKey(const Key('initial-discount-change')));
        await tester.pumpAndSettle();
        expect(find.textContaining('Produk a'), findsWidgets);
        expect(
          find.descendant(
            of: find.byType(AlertDialog).last,
            matching: find.textContaining('Produk a'),
          ),
          findsOneWidget,
        );
      },
    );

    testWidgets('without the permission the starting discount only reads', (
      tester,
    ) async {
      final r = lineRig(const [], adjustments: true);
      r.cart.add(
        product('a', price: 20000).copyWith(defaultDiscountFormula: '5'),
      );
      await pumpLine(tester, r.cart, r.detail);
      await tester.tap(
        find.byKey(Key('line-discount-${r.cart.lines.single.id}')),
      );
      await tester.pumpAndSettle();
      expect(find.byKey(const Key('initial-discount-toggle')), findsNothing);
      expect(find.byKey(const Key('initial-discount-change')), findsNothing);
    });
  });

  // Every discount field reads typed text as the web's `CurrencyInput` does
  // (`formatTypedNumber`, id-ID): only the digits and the decimal comma count, "." is a thousands
  // separator, anything else pasted in is dropped, two decimals at most, and empty is nothing.
  group('typing a discount, as the web CurrencyInput', () {
    const big = 1000000;

    Future<void> openLine(WidgetTester tester, CartController cart) async {
      await tester.tap(find.byKey(Key('line-discount-${cart.lines.first.id}')));
      await tester.pumpAndSettle();
    }

    ({CartController cart, TransactionDetailController detail}) startRig() {
      final r = rig();
      r.cart.setPricing(
        const PricingSnapshot(
          priceAdjustments: POSPriceAdjustmentSyncResponse(
            enabled: true,
            generalCategoryId: 'umum',
          ),
        ),
      );
      r.cart.add(
        product('a', price: big).copyWith(defaultDiscountFormula: '5'),
      );
      return r;
    }

    Future<void> pumpStart(
      WidgetTester tester,
      ({CartController cart, TransactionDetailController detail}) r,
    ) async {
      await tester.useSize(const Size(1000, 1400));
      await tester.pumpWidget(
        harness(
          Scaffold(
            body: CartPane(
              cart: r.cart,
              detail: r.detail,
              onPay: () {},
              permissions: const PromotionPermissions.fixed(
                canOverrideInitialDiscount: true,
              ),
            ),
          ),
        ),
      );
      await tester.pumpAndSettle();
    }

    // A percent field reads a dot as the decimal point while there is no comma (the iOS keypad
    // of a US region and the Windows numpad have only the dot); with a comma the dots go, as in
    // the amount fields.
    for (final (typed, percent, shown) in const [
      ('1.500', 1.5, '1,50'),
      ('1,5', 1.5, '1,5'),
      ('1.5', 1.5, '1,5'),
      ('12,34567', 12.34, '12,34'),
      ('12.345', 12.34, '12,34'),
      ('1.2.3', 1.23, '1,23'),
      ('1.500,5', 100, '1500,5'),
      ('Rp 1.500,00', 100, '1500,00'),
      ('10', 10, '10'),
      ('-5', 5, '5'),
      ('', null, ''),
    ]) {
      testWidgets('Diskon (%) on a line: "$typed" is $percent, shown '
          '"$shown"', (tester) async {
        final r = rig();
        r.cart.add(product('a', price: big));
        await pumpPane(tester, r.cart, r.detail);
        await openLine(tester, r.cart);
        final field = find.byKey(const Key('line-discount-percent'));
        await tester.enterText(field, typed);
        await tester.pumpAndSettle();

        expect(r.cart.lines.single.discountPercent, percent);
        expect(tester.widget<TextField>(field).controller!.text, shown);
      });
    }

    for (final (typed, amount, shown) in const [
      ('1500', 1500, '1.500'),
      ('1.500', 1500, '1.500'),
      ('1.5', 15, '15'),
      ('1,5', 1.5, '1,5'),
      ('12,34567', 12.34, '12,34'),
      ('1.2.3', 123, '123'),
      ('Rp 1.500,00', 1500, '1.500,00'),
      ('-5', 5, '5'),
      ('', null, ''),
    ]) {
      testWidgets(
        'Diskon (Rp) on a line: "$typed" is $amount, shown "$shown"',
        (tester) async {
          final r = rig();
          r.cart.add(product('a', price: big));
          await pumpPane(tester, r.cart, r.detail);
          await openLine(tester, r.cart);
          final field = find.byKey(const Key('line-discount-amount'));
          await tester.enterText(field, typed);
          await tester.pumpAndSettle();

          expect(r.cart.lines.single.discountAmount, amount);
          expect(tester.widget<TextField>(field).controller!.text, shown);
        },
      );
    }

    for (final (typed, percentFormula, amountFormula) in const [
      ('1.500', '1.5', '#1500'),
      ('1.5', '1.5', '#15'),
      ('1,5', '1.5', '#1.5'),
      ('12,34567', '12.34', '#12.34'),
      ('12.345', '12.34', '#12345'),
      ('1.2.3', '1.23', '#123'),
      ('1.500,5', '100', '#1500.5'),
      ('Rp 1.500,00', '100', '#1500'),
      ('10', '10', '#10'),
      ('', null, null),
    ]) {
      for (final percent in const [true, false]) {
        final expected = percent ? percentFormula : amountFormula;
        testWidgets('Ubah diskon awal (${percent ? '%' : 'Rp'}): "$typed" is '
            '$expected', (tester) async {
          final r = startRig();
          await pumpStart(tester, r);
          await openLine(tester, r.cart);
          await tester.tap(find.byKey(const Key('initial-discount-change')));
          await tester.pumpAndSettle();
          if (!percent) {
            await tester.tap(find.byKey(const Key('initial-discount-amount')));
            await tester.pumpAndSettle();
          }
          await tester.enterText(
            find.byKey(const Key('initial-discount-field')),
            typed,
          );
          await tester.pumpAndSettle();
          await tester.tap(find.byKey(const Key('initial-discount-save')));
          await tester.pumpAndSettle();

          expect(r.cart.lines.single.initialDiscount?.formula, expected);
        });
      }
    }

    // A percent over 100 is refused here, not capped: Simpan is off (the web's billDraftTooLarge).
    for (final (typed, amount, percent) in const [
      ('1.500', BillDiscount(amount: 1500), BillDiscount(percent: 1.5)),
      ('1.5', BillDiscount(amount: 15), BillDiscount(percent: 1.5)),
      ('1,5', BillDiscount(amount: 1.5), BillDiscount(percent: 1.5)),
      ('12,34567', BillDiscount(amount: 12.34), BillDiscount(percent: 12.34)),
      ('12.345', BillDiscount(amount: 12345), BillDiscount(percent: 12.34)),
      ('1.2.3', BillDiscount(amount: 123), BillDiscount(percent: 1.23)),
      ('1.500,5', BillDiscount(amount: 1500.5), null),
      ('Rp 1.500,00', BillDiscount(amount: 1500), null),
      ('10', BillDiscount(amount: 10), BillDiscount(percent: 10)),
      ('', BillDiscount(), BillDiscount()),
    ]) {
      for (final asPercent in const [false, true]) {
        final expected = asPercent ? percent : amount;
        testWidgets('Diskon Nota (${asPercent ? '%' : 'Rp'}): "$typed" is '
            '${expected ?? 'refused'}', (tester) async {
          final r = rig();
          r.cart.add(product('a', price: big));
          await pumpPane(tester, r.cart, r.detail);
          await tester.tap(find.byKey(const Key('bill-discount')));
          await tester.pumpAndSettle();
          if (asPercent) {
            await tester.tap(find.byKey(const Key('bill-discount-percent')));
            await tester.pumpAndSettle();
          }
          await tester.enterText(billField, typed);
          await tester.pumpAndSettle();
          final save = tester.widget<FilledButton>(
            find.byKey(const Key('bill-discount-save')),
          );
          if (expected == null) {
            expect(save.onPressed, isNull);
            expect(
              find.byKey(const Key('bill-discount-too-large')),
              findsOneWidget,
            );
            return;
          }
          await tester.tap(find.byKey(const Key('bill-discount-save')));
          await tester.pumpAndSettle();
          expect(r.cart.billDiscount, expected);
        });
      }
    }

    // Leaving the field tidies what it shows, as the web's blur does; the value does not change.
    for (final (typed, shown) in const [
      ('1.50', '1,5'),
      ('12,', '12'),
      ('00.5', '0,5'),
      ('100.00', '100'),
      ('12.5%', '12,5'),
    ]) {
      testWidgets('Diskon Nota (%): "$typed" is tidied to "$shown" on blur', (
        tester,
      ) async {
        final r = rig();
        r.cart.add(product('a', price: big));
        await pumpPane(tester, r.cart, r.detail);
        await tester.tap(find.byKey(const Key('bill-discount')));
        await tester.pumpAndSettle();
        await tester.tap(find.byKey(const Key('bill-discount-percent')));
        await tester.pumpAndSettle();
        await tester.enterText(billField, typed);
        await tester.pumpAndSettle();
        FocusManager.instance.primaryFocus?.unfocus();
        await tester.pumpAndSettle();

        expect(tester.widget<TextField>(billField).controller!.text, shown);
      });

      testWidgets('Ubah diskon awal (%): "$typed" is tidied to "$shown" on '
          'blur', (tester) async {
        final r = startRig();
        await pumpStart(tester, r);
        await openLine(tester, r.cart);
        await tester.tap(find.byKey(const Key('initial-discount-change')));
        await tester.pumpAndSettle();
        final field = find.byKey(const Key('initial-discount-field'));
        await tester.enterText(field, typed);
        await tester.pumpAndSettle();
        FocusManager.instance.primaryFocus?.unfocus();
        await tester.pumpAndSettle();

        expect(tester.widget<TextField>(field).controller!.text, shown);
      });
    }

    testWidgets('Diskon Nota (Rp): "1500,50" is tidied to "1.500,5" on blur', (
      tester,
    ) async {
      final r = rig();
      r.cart.add(product('a', price: big));
      await pumpPane(tester, r.cart, r.detail);
      await tester.tap(find.byKey(const Key('bill-discount')));
      await tester.pumpAndSettle();
      await tester.enterText(billField, '1500,50');
      await tester.pumpAndSettle();
      FocusManager.instance.primaryFocus?.unfocus();
      await tester.pumpAndSettle();
      expect(tester.widget<TextField>(billField).controller!.text, '1.500,5');
    });

    testWidgets('a saved amount opens grouped, as the web shows it', (
      tester,
    ) async {
      final r = rig();
      r.cart.add(product('a', price: big));
      r.cart.setBillDiscount(const BillDiscount(amount: 12500.5));
      r.cart.setLineDiscount(
        r.cart.lines.single.id,
        const CartDiscountAmount(1500),
      );
      await pumpPane(tester, r.cart, r.detail);

      await tester.tap(find.byKey(const Key('bill-discount')));
      await tester.pumpAndSettle();
      expect(tester.widget<TextField>(billField).controller!.text, '12.500,5');
      await tester.tap(find.byKey(const Key('bill-discount-cancel')));
      await tester.pumpAndSettle();

      await openLine(tester, r.cart);
      expect(
        tester
            .widget<TextField>(find.byKey(const Key('line-discount-amount')))
            .controller!
            .text,
        '1.500',
      );
    });
  });

  // The web's `CurrencyInput` selects its text on focus, so what is typed replaces the old figure.
  group('a discount field selects its figure on focus', () {
    TextEditingController controllerOf(WidgetTester tester, Finder field) =>
        tester.widget<TextField>(field).controller!;

    // What the keyboard does to a field: the typed text replaces the selection.
    Future<void> typeOver(
      WidgetTester tester,
      Finder field,
      String text,
    ) async {
      final value = controllerOf(tester, field).value;
      final selection = value.selection;
      final start = selection.isValid ? selection.start : value.text.length;
      final end = selection.isValid ? selection.end : value.text.length;
      tester.testTextInput.enterText(value.text.replaceRange(start, end, text));
      await tester.pumpAndSettle();
    }

    testWidgets('a line at 10% opened and typed 5 is 5%', (tester) async {
      final r = rig();
      r.cart.add(product('a', price: 20000));
      r.cart.setLineDiscount(
        r.cart.lines.single.id,
        const CartDiscountPercent(10),
      );
      await pumpPane(tester, r.cart, r.detail);
      await tester.tap(
        find.byKey(Key('line-discount-${r.cart.lines.first.id}')),
      );
      await tester.pumpAndSettle();
      final field = find.byKey(const Key('line-discount-percent'));
      expect(
        controllerOf(tester, field).selection,
        const TextSelection(baseOffset: 0, extentOffset: 2),
      );

      await typeOver(tester, field, '5');

      expect(r.cart.lines.single.discountPercent, 5);
    });

    testWidgets('a line at Rp 1.500 focused and typed 5 is Rp 5', (
      tester,
    ) async {
      final r = rig();
      r.cart.add(product('a', price: 20000));
      r.cart.setLineDiscount(
        r.cart.lines.single.id,
        const CartDiscountAmount(1500),
      );
      await pumpPane(tester, r.cart, r.detail);
      await tester.tap(
        find.byKey(Key('line-discount-${r.cart.lines.first.id}')),
      );
      await tester.pumpAndSettle();
      final field = find.byKey(const Key('line-discount-amount'));
      await tester.tap(field);
      await tester.pumpAndSettle();
      expect(
        controllerOf(tester, field).selection,
        const TextSelection(baseOffset: 0, extentOffset: 5),
      );

      await typeOver(tester, field, '5');

      expect(r.cart.lines.single.discountAmount, 5);
    });

    testWidgets('Diskon Nota at Rp 2.000 opened and typed 5 is Rp 5', (
      tester,
    ) async {
      final r = rig();
      r.cart.add(product('a', price: 20000));
      r.cart.setBillDiscount(const BillDiscount(amount: 2000));
      await pumpPane(tester, r.cart, r.detail);
      await tester.tap(find.byKey(const Key('bill-discount')));
      await tester.pumpAndSettle();
      expect(
        controllerOf(tester, billField).selection,
        const TextSelection(baseOffset: 0, extentOffset: 5),
      );

      await typeOver(tester, billField, '5');
      await tester.tap(find.byKey(const Key('bill-discount-save')));
      await tester.pumpAndSettle();

      expect(r.cart.billDiscount, const BillDiscount(amount: 5));
    });
  });

  // The web fills the field again from the cart once it loses focus: the percent kept is shown.
  testWidgets('Diskon (%) over 100 shows 100 once the field is left', (
    tester,
  ) async {
    final r = rig();
    r.cart.add(product('a', price: 20000));
    await pumpPane(tester, r.cart, r.detail);
    await tester.tap(find.byKey(Key('line-discount-${r.cart.lines.first.id}')));
    await tester.pumpAndSettle();
    final percent = find.byKey(const Key('line-discount-percent'));
    await tester.enterText(percent, '150');
    await tester.pumpAndSettle();
    expect(tester.widget<TextField>(percent).controller!.text, '150');

    await tester.tap(find.byKey(const Key('line-discount-amount')));
    await tester.pumpAndSettle();

    expect(tester.widget<TextField>(percent).controller!.text, '100');
    expect(r.cart.lines.single.discountPercent, 100);
  });

  // The web draws its dialogs again from props: one already open follows the cart.
  group('a dialog already open', () {
    testWidgets('Diskon Nota works its limit out again as the cart changes', (
      tester,
    ) async {
      final r = rig();
      r.cart.add(product('a', price: 20000));
      await pumpPane(tester, r.cart, r.detail);
      await tester.tap(find.byKey(const Key('bill-discount')));
      await tester.pumpAndSettle();
      await tester.enterText(billField, '20000');
      await tester.pumpAndSettle();
      expect(find.byKey(const Key('bill-discount-too-large')), findsOneWidget);

      r.cart.add(product('b', price: 10000));
      await tester.pumpAndSettle();

      expect(find.byKey(const Key('bill-discount-too-large')), findsNothing);
      expect(
        tester
            .widget<FilledButton>(find.byKey(const Key('bill-discount-save')))
            .onPressed,
        isNotNull,
      );
      await tester.tap(find.byKey(const Key('bill-discount-save')));
      await tester.pumpAndSettle();
      expect(r.cart.billDiscount, const BillDiscount(amount: 20000));
    });

    testWidgets('Rincian shows the figures the cart has now', (tester) async {
      final r = rig();
      r.cart.add(product('a', price: 20000));
      await pumpPane(tester, r.cart, r.detail);
      await tester.tap(find.byKey(const Key('totals-summary')));
      await tester.pumpAndSettle();

      r.cart.setQty(r.cart.lines.single.id, 2);
      await tester.pumpAndSettle();

      final dialog = find.byType(AlertDialog);
      expect(
        find.descendant(of: dialog, matching: find.text('Rp 40.000')),
        findsWidgets,
      );
      expect(
        find.descendant(of: dialog, matching: find.text('Rp 20.000')),
        findsNothing,
      );
    });
  });
}
