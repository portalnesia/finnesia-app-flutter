/*
 * Copyright (c) Portalnesia - All Rights Reserved
 * Unauthorized copying of this file, via any medium is strictly prohibited
 * Proprietary and confidential
 * Written by Putu Aditya <aditya@portalnesia.com>
 */

import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:pn_pos/src/pos_cart.dart';
import 'package:pn_types/src/api/client.dart';
import 'package:pn_types/src/api/transport_fake.dart';
import 'package:pn_types/src/native/analytics_fake.dart';
import 'package:pn_types/src/product.dart';
import 'package:pn_ui/src/widgets/money_text.dart';
import 'package:pos/screens/till/cart_pane.dart';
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

    Future<void> close(WidgetTester tester) async {
      await tester.tap(find.byKey(const Key('bill-discount-close')));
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
        await close(tester);

        expect(r.cart.billDiscount, const BillDiscount(percent: 10));
        expect(find.text('Diskon Nota (10%)'), findsOneWidget);
        expect(find.text('-Rp 3.482'), findsOneWidget);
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
      await close(tester);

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

    testWidgets('a percent above 100 comes to the whole bill and no more', (
      tester,
    ) async {
      final r = rig();
      r.cart.add(product('a', price: 20000));
      await pumpPane(tester, r.cart, r.detail);
      await open(tester);
      await tester.tap(find.byKey(const Key('bill-discount-percent')));
      await tester.pumpAndSettle();

      await tester.enterText(billField, '250');
      await tester.pumpAndSettle();

      expect(r.cart.payable, 0);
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

    testWidgets('shows no percent label for none', (tester) async {
      final r = rig();
      r.cart.add(product('a'));
      await pumpPane(tester, r.cart, r.detail);

      expect(find.textContaining('Diskon Nota ('), findsNothing);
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
      expect(find.text('Pindah Barang'), findsOneWidget);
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
}
