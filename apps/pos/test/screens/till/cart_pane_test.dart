/*
 * Copyright (c) Portalnesia - All Rights Reserved
 * Unauthorized copying of this file, via any medium is strictly prohibited
 * Proprietary and confidential
 * Written by Putu Aditya <aditya@portalnesia.com>
 */

import 'package:flutter/material.dart';
import 'package:flutter/rendering.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:pn_types/src/pos.dart';
import 'package:pn_types/src/pos_promotion.dart';
import 'package:pn_pos/src/format.dart';
import 'package:pn_pos/src/pos_pricing_cache.dart';
import 'package:pn_pos/src/pos_promotion.dart';
import 'package:pn_pos/src/pos_cart.dart';
import 'package:pn_pos/src/pos_bundle_serial.dart';
import 'package:pn_pos/src/pos_serial.dart';
import 'package:pn_types/src/pos_serial.dart';
import 'package:pn_pos/src/pos_transaction_detail.dart';
import 'package:pn_types/src/api/client.dart';
import 'package:pn_types/src/api/transport.dart';
import 'package:pn_types/src/api/transport_fake.dart';
import 'package:pn_types/src/native/analytics_fake.dart';
import 'package:pn_types/src/product.dart';
import 'package:pn_ui/src/theme/tokens.dart';
import 'package:pn_ui/src/widgets/money_text.dart';
import 'package:pn_ui/src/widgets/pn_badge.dart';
import 'package:pos/l10n/app_localizations.dart';
import 'package:pos/screens/till/cart_pane.dart';
import 'package:pos/screens/till/promotion_permissions.dart';
import 'package:pos/till/cart_controller.dart';
import 'package:pos/till/sales_picker_controller.dart';
import 'package:pos/till/transaction_detail_controller.dart';

import '../../support/app_harness.dart';
import '../../support/menu_options.dart' show picks, pizza;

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

/// The dot on the corner of [button], if it shows.
Finder markOf(Finder button) => find.descendant(
  of: find.ancestor(of: button, matching: find.byType(CartMark)).first,
  matching: find.byKey(const Key('cart-mark')),
);

String totalText(WidgetTester tester) =>
    tester.widget<MoneyText>(find.byKey(const Key('cart-total'))).text;

final salesL10n = lookupL10n(const Locale('id'));

class SalesPaneRig {
  const SalesPaneRig({
    required this.cart,
    required this.detail,
    required this.on,
  });

  final CartController cart;
  final TransactionDetailController detail;
  final ValueNotifier<bool> on;
}

void main() {
  group('the visit on the sale', () {
    final marker = find.byKey(const Key('cart-visit'));

    testWidgets('is named above the lines, and taken off with its button', (
      tester,
    ) async {
      final r = rig();
      r.detail.pickCustomer(
        const TransactionDetail(customerId: 'c1', customerName: 'Sari'),
      );
      r.detail.setActivityItem('act_1', 'Servis · 23/12/2026');
      await pumpPane(tester, r.cart, r.detail);

      expect(
        find.text(salesL10n.visitBilledTo('Servis · 23/12/2026')),
        findsOneWidget,
      );
      final remove = find.byKey(const Key('cart-visit-remove'));
      expect(tester.getSize(remove).height, greaterThanOrEqualTo(44));
      expect(find.byTooltip(salesL10n.visitRemove), findsOneWidget);

      await tester.tap(remove);
      await tester.pumpAndSettle();

      expect(marker, findsNothing);
      expect(r.detail.detail.activityItemId, isEmpty);
      expect(r.detail.detail.customerName, 'Sari');
    });

    testWidgets('says a visit is chosen when its label is not known', (
      tester,
    ) async {
      final r = rig();
      r.detail.setActivityItem('act_1', null);
      await pumpPane(tester, r.cart, r.detail);

      expect(find.text(salesL10n.visitChosen), findsOneWidget);
    });

    testWidgets('is absent without a visit', (tester) async {
      final r = rig();
      await pumpPane(tester, r.cart, r.detail);

      expect(marker, findsNothing);
    });
  });

  group('a line a worker billed', () {
    CartLine charge(
      String id, {
      num qty = 1,
      String item = 'act_1',
      String? worker,
    }) => CartLine(
      id: id,
      product: product(id),
      qty: qty,
      note: 'kiri',
      salesId: worker == null ? null : 's1',
      salesName: worker,
      charge: CartCharge(id: 'ch_$id', itemId: item),
    );

    Future<void> pump(
      WidgetTester tester,
      ({CartController cart, TransactionDetailController detail}) r, {
      bool mayEdit = false,
      bool sales = false,
      Size size = const Size(1000, 1400),
      double textScale = 1,
    }) async {
      final on = ValueNotifier(sales);
      addTearDown(on.dispose);
      await tester.useSize(size);
      await tester.pumpWidget(
        harness(
          Scaffold(
            body: CartPane(
              cart: r.cart,
              detail: r.detail,
              onPay: () {},
              salesOn: on,
              permissions: PromotionPermissions.fixed(
                canEditVisitCharge: mayEdit,
              ),
            ),
          ),
          textScale: textScale,
        ),
      );
      await tester.pumpAndSettle();
    }

    VoidCallback? pressed(WidgetTester tester, IconData icon) => tester
        .widget<IconButton>(find.widgetWithIcon(IconButton, icon))
        .onPressed;

    testWidgets('is marked, and closed to a cashier with the reason; the '
        'discount stays open', (tester) async {
      final r = rig();
      r.cart.placeVisitCharges('act_1', [charge('a', qty: 1.5)]);
      await pump(tester, r);

      expect(
        find.byKey(Key('charge-mark-${r.cart.lines.single.id}')),
        findsOneWidget,
      );
      expect(find.text(salesL10n.chargeFromVisit), findsOneWidget);
      expect(find.text(salesL10n.chargeLocked), findsOneWidget);
      expect(find.text('1,5'), findsOneWidget);
      expect(find.text('1,5 item'), findsOneWidget);
      for (final icon in [
        Icons.remove,
        Icons.add,
        Icons.edit_note_outlined,
        Icons.delete_outline,
      ]) {
        expect(pressed(tester, icon), isNull, reason: '$icon');
      }
      expect(find.byTooltip(salesL10n.chargeLocked), findsNWidgets(4));
      expect(pressed(tester, Icons.percent), isNotNull);
    });

    testWidgets('opens with the right, and a removal is named for the '
        'checkout', (tester) async {
      final r = rig();
      r.cart.placeVisitCharges('act_1', [charge('a', qty: 2, worker: 'Dewi')]);
      await pump(tester, r, mayEdit: true);

      expect(find.text(salesL10n.chargeFrom('Dewi')), findsOneWidget);
      expect(find.text(salesL10n.chargeLocked), findsNothing);
      await tester.tap(find.widgetWithIcon(IconButton, Icons.add));
      await tester.pump();
      expect(r.cart.lines.single.qty, 3);

      await tester.tap(find.byIcon(Icons.delete_outline));
      await tester.pump();
      expect(r.cart.removedChargeIds, ['ch_a']);
      await tester.pumpAndSettle(const Duration(seconds: 5));
    });

    testWidgets('half a unit has nothing to take off', (tester) async {
      final r = rig();
      r.cart.placeVisitCharges('act_1', [charge('a', qty: 0.5)]);
      await pump(tester, r, mayEdit: true);

      expect(pressed(tester, Icons.remove), isNull);
      expect(pressed(tester, Icons.add), isNotNull);
    });

    testWidgets('with Komisi Sales its note opens to read, for the '
        'salesperson', (tester) async {
      final r = rig();
      r.cart.placeVisitCharges('act_1', [charge('a')]);
      await pump(tester, r, sales: true);

      await tester.tap(noteButton(r.cart));
      await tester.pumpAndSettle();

      expect(tester.widget<TextField>(noteDialogField).readOnly, isTrue);
      expect(find.textContaining(salesL10n.chargeLocked), findsNWidgets(2));
      await tester.tap(find.byKey(const Key('line-note-save')));
      await tester.pumpAndSettle();
      expect(r.cart.lines.single.note, 'kiri');
    });

    testWidgets('leaves with its visit, and each other visit goes whole', (
      tester,
    ) async {
      final r = rig();
      r.detail.setActivityItem('act_1', 'Servis');
      r.cart
        ..placeVisitCharges('act_1', [charge('a')])
        ..placeVisitCharges('act_2', [
          charge('b', item: 'act_2'),
          charge('c', item: 'act_2'),
        ]);
      await pump(tester, r);
      expect(find.text(salesL10n.visitChargesOther(2)), findsOneWidget);

      await tester.tap(find.byKey(const Key('other-visit-remove-act_2')));
      await tester.pump();
      expect(find.text(salesL10n.visitChargesReleased), findsOneWidget);
      expect(r.cart.lines.single.product.id, 'a');
      expect(r.detail.detail.activityItemId, 'act_1');

      await tester.tap(find.byKey(const Key('cart-visit-remove')));
      await tester.pump();
      expect(r.cart.lines, isEmpty);
      expect(r.cart.removedChargeIds, isEmpty);
      expect(r.detail.detail.activityItemId, isEmpty);
      await tester.pumpAndSettle(const Duration(seconds: 5));
    });

    testWidgets('fits a phone sheet with large text', (tester) async {
      final r = rig();
      r.cart.placeVisitCharges('act_1', [
        charge('a', qty: 12.75, worker: 'Raden Mas Haryo Kusumawardhana'),
        charge('b', item: 'act_9'),
      ]);
      await pump(tester, r, size: const Size(360, 1400), textScale: 1.6);
      expect(tester.takeException(), isNull);
    });
  });

  group('a menu with add-ons', () {
    ({CartController cart, TransactionDetailController detail, String menu})
    ordered() {
      final r = rig();
      final menu = r.cart.addMenu(
        pizza,
        picks(eggs: 2, freeTea: true, mild: true),
        qty: 2,
      );
      return (cart: r.cart, detail: r.detail, menu: menu);
    }

    testWidgets('is one row, with what it was ordered with under it', (
      tester,
    ) async {
      final r = ordered();
      await pumpPane(tester, r.cart, r.detail);

      expect(find.byType(CartLineTile), findsOneWidget);
      expect(find.text('- Tidak pedas'), findsOneWidget);
      expect(find.text('+ 2x Es Teh'), findsOneWidget);
      expect(find.text('+ 4x Telur'), findsOneWidget);
      expect(find.text('Gratis'), findsOneWidget);
      expect(find.text(formatCurrency(20000)), findsOneWidget);
      expect(
        tester.getTopLeft(find.text('+ 4x Telur')).dx,
        greaterThan(tester.getTopLeft(find.text('Margherita Pizza')).dx),
      );
    });

    testWidgets('has one stepper, note and removal: the menu\'s', (
      tester,
    ) async {
      final r = ordered();
      await pumpPane(tester, r.cart, r.detail);

      expect(find.byIcon(Icons.remove), findsOneWidget);
      expect(find.byIcon(Icons.edit_note_outlined), findsOneWidget);
      expect(find.byIcon(Icons.delete_outline), findsOneWidget);

      await tester.tap(find.byTooltip(salesL10n.tillQtyMore(pizza.name)));
      await tester.pumpAndSettle();
      expect(find.text('+ 6x Telur'), findsOneWidget);
    });

    testWidgets('a discount on an add-on is the add-on\'s, and a free one has '
        'none to give', (tester) async {
      final r = ordered();
      await pumpPane(tester, r.cart, r.detail);
      final [_, tea, egg] = r.cart.lines.toList();

      expect(find.byKey(Key('line-discount-${tea.id}')), findsNothing);
      await tester.tap(find.byKey(Key('line-discount-${egg.id}')));
      await tester.pumpAndSettle();
      expect(find.byType(AlertDialog), findsOneWidget);
      Navigator.of(tester.element(find.byType(AlertDialog))).pop();
      await tester.pumpAndSettle();

      r.cart.setLineDiscount(egg.id, const CartDiscountAmount(5000));
      await tester.pumpAndSettle();
      expect(
        find.descendant(
          of: find.byKey(Key('cart-addon-${egg.id}')),
          matching: find.text(
            salesL10n.tillLineDiscountValue(formatCurrency(5000)),
          ),
        ),
        findsOneWidget,
      );
      expect(
        find.byTooltip(
          salesL10n.addonDiscountEdit(salesL10n.tillLineDiscountInUse, 'Telur'),
        ),
        findsOneWidget,
      );
    });

    testWidgets('offers "Ubah pilihan" only when the till can change it', (
      tester,
    ) async {
      final r = ordered();
      await pumpPane(tester, r.cart, r.detail);
      final button = find.byKey(Key('menu-options-open-${r.menu}'));
      expect(button, findsNothing);

      final opened = <String>[];
      await tester.pumpWidget(
        harness(
          Scaffold(
            body: CartPane(
              cart: r.cart,
              detail: r.detail,
              menuOptions: CartMenuOptions(
                canEdit: (_) => true,
                onEdit: opened.add,
              ),
            ),
          ),
        ),
      );
      await tester.pumpAndSettle();
      expect(tester.getSize(button).height, greaterThanOrEqualTo(PnTouch.min));
      await tester.tap(button);

      expect(opened, [r.menu]);
    });
  });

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

    // Improvement 2026-12-12: the button keeps the look of the buttons beside it (a filled one
    // reads as pressed); a dot on its corner says the line has a note, and its label says so.
    testWidgets(
      'the button stays plain with a note, and a dot says it has one',
      (tester) async {
        final r = rig();
        r.cart.add(product('a'));
        await pumpPane(tester, r.cart, r.detail);
        expect(
          tester.widget<IconButton>(noteButton(r.cart)).isSelected,
          isNull,
        );
        expect(markOf(noteButton(r.cart)), findsNothing);
        final before = tester.getRect(noteButton(r.cart));

        r.cart.setLineNote(r.cart.lines.single.id, 'tanpa es');
        await tester.pumpAndSettle();

        expect(
          tester.widget<IconButton>(noteButton(r.cart)).isSelected,
          isNull,
        );
        expect(markOf(noteButton(r.cart)), findsOneWidget);
        expect(find.byTooltip('Catatan baris, sudah diisi'), findsOneWidget);
        // The dot sits on the corner: the button does not grow, and stays level with the one
        // beside it (the note text above moves the whole row down, not the button alone).
        final after = tester.getRect(noteButton(r.cart));
        expect(after.size, before.size);
        expect(
          after.top,
          tester
              .getRect(
                find.byKey(Key('line-discount-${r.cart.lines.single.id}')),
              )
              .top,
        );
      },
    );
  });

  group('the line salesperson (Komisi Sales §D.3)', () {
    SalesPaneRig salesRig({bool salesOn = true}) {
      final r = rig();
      final on = ValueNotifier<bool>(salesOn);
      addTearDown(on.dispose);
      return SalesPaneRig(cart: r.cart, detail: r.detail, on: on);
    }

    Widget salesPane(SalesPaneRig r, {SalesPickerController? picker}) =>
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
        );

    Future<void> pumpSales(
      WidgetTester tester,
      SalesPaneRig r, {
      SalesPickerController? picker,
    }) async {
      await tester.useSize(const Size(1000, 1400));
      await tester.pumpWidget(salesPane(r, picker: picker));
      await tester.pumpAndSettle();
    }

    SalesPickerController pickerFor(FakeApiTransport transport) {
      final picker = SalesPickerController(
        client: ApiClient(transport: transport, language: () => 'id'),
        debounce: Duration.zero,
      );
      addTearDown(picker.dispose);
      return picker;
    }

    String tooltipOf(WidgetTester tester, CartController cart) =>
        tester.widget<IconButton>(noteButton(cart)).tooltip ?? '';

    testWidgets(
      'off: the button says Catatan, and a line sales draws nothing',
      (tester) async {
        final r = salesRig(salesOn: false);
        r.cart.add(product('a'));
        r.cart.setLineSales(r.cart.lines.single.id, id: 's_2', name: 'Tono');
        await pumpSales(tester, r);

        expect(
          tooltipOf(tester, r.cart),
          salesL10n.tillLineNoteFor('Produk a'),
        );
        expect(markOf(noteButton(r.cart)), findsNothing);
        expect(find.textContaining('Sales: Tono'), findsNothing);
      },
    );

    testWidgets('on: an empty button says Catatan & Sales for the item', (
      tester,
    ) async {
      final r = salesRig();
      r.cart.add(product('a'));
      await pumpSales(tester, r);

      expect(
        tooltipOf(tester, r.cart),
        salesL10n.lineNoteAndSalesFor('Produk a'),
      );
    });

    testWidgets('on: a filled button says Catatan & Sales', (tester) async {
      final r = salesRig();
      r.cart.add(product('a'));
      r.cart.setLineNote(r.cart.lines.single.id, 'tanpa es');
      await pumpSales(tester, r);

      expect(tooltipOf(tester, r.cart), salesL10n.lineNoteAndSalesFilled);
    });

    testWidgets('the dot shows for a note alone', (tester) async {
      final r = salesRig();
      r.cart.add(product('a'));
      await pumpSales(tester, r);
      expect(markOf(noteButton(r.cart)), findsNothing);

      r.cart.setLineNote(r.cart.lines.single.id, 'tanpa es');
      await tester.pumpAndSettle();

      expect(markOf(noteButton(r.cart)), findsOneWidget);
      expect(tooltipOf(tester, r.cart), salesL10n.lineNoteAndSalesFilled);
    });

    testWidgets('the dot shows for a line salesperson alone', (tester) async {
      final r = salesRig();
      r.cart.add(product('a'));
      await pumpSales(tester, r);
      expect(markOf(noteButton(r.cart)), findsNothing);

      r.cart.setLineSales(r.cart.lines.single.id, id: 's_2', name: 'Tono');
      await tester.pumpAndSettle();

      expect(markOf(noteButton(r.cart)), findsOneWidget);
      expect(tooltipOf(tester, r.cart), salesL10n.lineNoteAndSalesFilled);
      expect(find.text(salesL10n.lineSalesName('Tono')), findsOneWidget);
    });

    testWidgets('the dot shows for both, and both lines are named', (
      tester,
    ) async {
      final r = salesRig();
      r.cart.add(product('a'));
      r.cart.setLineNote(r.cart.lines.single.id, 'tanpa es');
      r.cart.setLineSales(r.cart.lines.single.id, id: 's_2', name: 'Tono');
      await pumpSales(tester, r);

      expect(markOf(noteButton(r.cart)), findsOneWidget);
      expect(find.text('Catatan: tanpa es'), findsOneWidget);
      expect(find.text(salesL10n.lineSalesName('Tono')), findsOneWidget);
    });

    testWidgets(
      'the line under the note names its salesperson, not the bill\'s',
      (tester) async {
        final r = salesRig();
        r.cart.add(product('a'));
        r.detail.setSales('s_1', 'Sari');
        await pumpSales(tester, r);

        // The line follows the bill: the bill's row above names it, the line repeats none.
        expect(
          find.descendant(
            of: find.byType(CartLineTile),
            matching: find.textContaining('Sales:'),
          ),
          findsNothing,
        );
        expect(find.byKey(const Key('detail-sales-row')), findsOneWidget);
      },
    );

    testWidgets(
      'picking through the note button saves note and sales together',
      (tester) async {
        final transport = FakeApiTransport()
          ..respond(
            TransportResponse(
              status: 200,
              headers: const {'content-type': 'application/json'},
              body: '{"data":[{"id":"s_2","name":"Tono","type":"SALES"}]}',
            ),
          );
        final r = salesRig();
        r.cart.add(product('a'));
        await pumpSales(tester, r, picker: pickerFor(transport));

        await tester.tap(noteButton(r.cart));
        await tester.pumpAndSettle();
        await tester.tap(find.byKey(const Key('line-sales-field')));
        await tester.pumpAndSettle();
        await tester.tap(find.byKey(const ValueKey('sales-s_2')));
        await tester.pumpAndSettle();
        await tester.enterText(
          find.byKey(const Key('line-note-field')),
          'baru',
        );
        await tester.tap(find.byKey(const Key('line-note-save')));
        await tester.pumpAndSettle();

        expect(r.cart.lines.single.note, 'baru');
        expect(r.cart.lines.single.salesId, 's_2');
        expect(find.text('Catatan: baru'), findsOneWidget);
        expect(find.text(salesL10n.lineSalesName('Tono')), findsOneWidget);
      },
    );

    testWidgets('at 360 dp and text 1.3x the line fits without overflow', (
      tester,
    ) async {
      final r = salesRig();
      r.cart.add(product('a'));
      r.cart.setLineNote(r.cart.lines.single.id, 'tanpa es, pedasnya sedang');
      r.cart.setLineSales(
        r.cart.lines.single.id,
        id: 's_2',
        name: 'Tono Wulandari',
      );
      await tester.useSize(const Size(360, 740));
      tester.platformDispatcher.textScaleFactorTestValue = 1.3;
      addTearDown(tester.platformDispatcher.clearTextScaleFactorTestValue);
      await tester.pumpWidget(salesPane(r));
      await tester.pumpAndSettle();

      expect(tester.takeException(), isNull);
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
      // Plain, with the dot and a label that says a discount is on it.
      expect(
        tester.widget<IconButton>(discountButton(r.cart)).isSelected,
        isNull,
      );
      expect(markOf(discountButton(r.cart)), findsOneWidget);
      expect(find.byTooltip('Diskon Baris, sudah ada diskon'), findsOneWidget);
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

    // `pos-cart-panel.tsx` reads each hand-picked row off `offers.manual`: one that cannot take
    // anything off is greyed out with the reason, Gunakan closed and no Batalkan, picked or not.
    const allHeldReason =
        'Semua barang sudah kena promo yang tidak bisa digabung, jadi promo ini '
        'tidak bisa ditambahkan';
    Finder inDialog(Finder f) =>
        find.descendant(of: find.byType(AlertDialog), matching: f);

    for (final picked in const [false, true]) {
      testWidgets(
        'Promo Transaksi greys out a hand-picked transaction promotion while every item holds '
        'a promotion that combines with no other (picked: $picked)',
        (tester) async {
          final r = promoRig([
            rule('l1', name: 'Hemat Barang', result: 'ITEM_DISCOUNT'),
            rule('m1', name: 'Follow IG', isManual: true),
          ]);
          r.cart.add(product('a', price: 20000));
          if (picked) r.cart.setPromotionPicked('m1', picked: true);
          await pumpWith(tester, r.cart, r.detail);
          // The item promotion alone: the picked one takes nothing off.
          expect(r.cart.payable, 18000);

          await tester.tap(find.byKey(const Key('promo-transaction-open')));
          await tester.pumpAndSettle();
          expect(inDialog(find.text('Follow IG')), findsOneWidget);
          expect(inDialog(find.text(allHeldReason)), findsOneWidget);
          expect(inDialog(find.text('Batalkan')), findsNothing);
          final use = tester.widget<OutlinedButton>(
            find.byKey(const Key('promo-offer-m1')),
          );
          expect(use.onPressed, isNull);
          expect(find.byKey(const Key('promo-use-m1')), findsNothing);
        },
      );
    }

    testWidgets(
      'Promo Transaksi greys out a hand-picked promotion not reached yet, with what it needs',
      (tester) async {
        final r = promoRig([
          rule('m1', name: 'Follow IG', isManual: true).copyWith(minQty: 3),
        ]);
        r.cart.add(product('a', price: 20000));
        await pumpWith(tester, r.cart, r.detail);

        await tester.tap(find.byKey(const Key('promo-transaction-open')));
        await tester.pumpAndSettle();
        expect(
          // Every item counts toward it, so the items are told in general.
          inDialog(find.text('Beli minimal 3 barang promo ini (baru 1)')),
          findsOneWidget,
        );
        expect(
          tester
              .widget<OutlinedButton>(find.byKey(const Key('promo-offer-m1')))
              .onPressed,
          isNull,
        );
        expect(find.byKey(const Key('promo-use-m1')), findsNothing);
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
            'Sudah kena promo Jam Ngopi, jadi barang ini tidak bisa diberi diskon tambahan.',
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

  // `pos-cart-panel.test.tsx` "Diskon Nota beside a promotion that allows no other discount": a
  // transaction promotion that allows none closes the bill discount, and a flat one is cut to the
  // lines no exclusive promotion holds (`pos-bill-discount-cases.json`).
  group('the bill discount beside an exclusive promotion', () {
    const billRule = POSPromotionRule(
      id: 'pt',
      name: 'Nota Hemat',
      conditionType: 'TRANSACTION_AMOUNT',
      minAmount: 10000,
      resultType: 'TRANSACTION_DISCOUNT',
      formula: '#1000',
      allowOtherDiscounts: false,
      condition: POSPromotionTargets(scope: 'ALL'),
      result: POSPromotionTargets(scope: 'ALL'),
      schedule: POSPromotionSchedule(channelPos: true),
    );
    // Holds product a only, and allows no other discount there.
    const lineRule = POSPromotionRule(
      id: 'pa',
      name: 'Jam Ngopi',
      conditionType: 'ITEM_QTY',
      minQty: 1,
      resultType: 'ITEM_DISCOUNT',
      formula: '10',
      allowOtherDiscounts: false,
      condition: POSPromotionTargets(scope: 'SELECTED', products: ['a']),
      result: POSPromotionTargets(scope: 'SELECTED', products: ['a']),
      schedule: POSPromotionSchedule(channelPos: true),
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

    Future<void> pumpIn(
      WidgetTester tester,
      CartController cart,
      TransactionDetailController detail,
      Locale locale,
    ) async {
      await tester.useSize(const Size(1000, 1400));
      await tester.pumpWidget(
        harness(
          Scaffold(
            body: CartPane(cart: cart, detail: detail, onPay: () {}),
          ),
          locale: locale,
        ),
      );
      await tester.pumpAndSettle();
    }

    Finder inFooter(Finder f) =>
        find.descendant(of: find.byKey(const Key('cart-footer')), matching: f);

    final locked = {
      'id': 'Sudah kena promo Nota Hemat, jadi nota ini tidak bisa diberi diskon tambahan.',
      'en': 'This bill already has the promotion Nota Hemat, so it cannot get an extra discount.',
    };
    String capped(String language, num amount) => switch (language) {
      'id' =>
        'Diskon nota paling besar ${formatCurrency(amount)}, karena barang lain sudah kena promo yang tidak bisa digabung.',
      _ =>
        'The bill discount can be at most ${formatCurrency(amount)}, because the other items already have a promotion that cannot be combined.',
    };

    for (final language in const ['id', 'en']) {
      testWidgets(
        '$language: a transaction promotion that allows no other discount closes it, and the entry comes back once it is off',
        (tester) async {
          final r = promoRig(const [billRule]);
          r.cart.add(product('b', price: 20000));
          r.cart.setBillDiscount(const BillDiscount(amount: 3000));
          await pumpIn(tester, r.cart, r.detail, Locale(language));

          expect(inFooter(find.text(locked[language]!)), findsOneWidget);
          final row = tester.widget<InkWell>(
            find.byKey(const Key('bill-discount')),
          );
          expect(row.onTap, isNull);
          // The row reads as empty: the entry is neither shown nor counted.
          expect(inFooter(find.text('-${formatCurrency(3000)}')), findsNothing);
          expect(r.cart.summary.bill, (amount: 0, percent: 0));
          expect(r.cart.payable, 19000);
          // It is kept on the cart all the same.
          expect(r.cart.billDiscount, const BillDiscount(amount: 3000));

          r.cart.setPricing(
            const PricingSnapshot(
              promotions: POSPromotionSyncResponse(enabled: true),
            ),
          );
          await tester.pumpAndSettle();
          expect(inFooter(find.text(locked[language]!)), findsNothing);
          expect(
            inFooter(find.text('-${formatCurrency(3000)}')),
            findsOneWidget,
          );
          expect(r.cart.payable, 17000);
        },
      );

      testWidgets(
        '$language: a flat amount above the lines no exclusive promotion holds is cut, in the footer and in the dialog',
        (tester) async {
          // a: 20.000 held by Jam Ngopi; b: 5.000, the only line the bill discount reaches.
          final r = promoRig(const [lineRule]);
          r.cart.add(product('a', price: 20000));
          r.cart.add(product('b', price: 5000));
          r.cart.setBillDiscount(const BillDiscount(amount: 8000));
          await pumpIn(tester, r.cart, r.detail, Locale(language));

          expect(r.cart.summary.bill, (amount: 5000, percent: 0));
          expect(r.cart.payable, 18000);
          expect(
            inFooter(find.text('-${formatCurrency(5000)}')),
            findsOneWidget,
          );
          expect(inFooter(find.text(capped(language, 5000))), findsOneWidget);

          await tester.tap(find.byKey(const Key('bill-discount')));
          await tester.pumpAndSettle();
          final dialog = find.byType(AlertDialog);
          expect(
            find.descendant(
              of: dialog,
              matching: find.text(capped(language, 5000)),
            ),
            findsOneWidget,
          );
          expect(
            find.descendant(
              of: dialog,
              matching: find.text('-${formatCurrency(5000)}'),
            ),
            findsOneWidget,
          );
          // Cut, not refused: Simpan stays open.
          expect(
            tester
                .widget<FilledButton>(
                  find.byKey(const Key('bill-discount-save')),
                )
                .onPressed,
            isNotNull,
          );
          expect(
            find.byKey(const Key('bill-discount-too-large')),
            findsNothing,
          );

          await tester.enterText(billField, '4000');
          await tester.pumpAndSettle();
          expect(
            find.descendant(
              of: dialog,
              matching: find.text(capped(language, 5000)),
            ),
            findsNothing,
          );
          expect(
            find.descendant(
              of: dialog,
              matching: find.text('-${formatCurrency(4000)}'),
            ),
            findsOneWidget,
          );
        },
      );
    }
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

  group('serial and production numbers on a line', () {
    const phone = Product(
      id: 'p1',
      name: 'HP Samsung A15',
      unitId: 'unit_1',
      sellPrice: 2000000,
      serialTracking: SerialTracking.unique,
    );
    const milk = Product(
      id: 'p2',
      name: 'Susu UHT',
      unitId: 'unit_1',
      sellPrice: 15000,
      serialTracking: SerialTracking.batch,
    );

    Future<List<String>> pumpNumbered(
      WidgetTester tester,
      CartController cart,
      TransactionDetailController detail, {
      bool addOn = true,
      String? payBlockedReason,
    }) async {
      final opened = <String>[];
      await tester.useSize(const Size(1000, 1400));
      await tester.pumpWidget(
        harness(
          Scaffold(
            body: CartPane(
              cart: cart,
              detail: detail,
              onPay: () {},
              serial: addOn ? CartSerialSupport(onOpen: opened.add) : null,
              payBlockedReason: payBlockedReason,
            ),
          ),
        ),
      );
      await tester.pumpAndSettle();
      return opened;
    }

    Finder key(String name) => find.byKey(Key(name));

    // `byTooltip` finds the tooltip inside the button, not the button.
    Finder iconButtonOf(String tooltip) => find.ancestor(
      of: find.byTooltip(tooltip),
      matching: find.byType(IconButton),
    );

    testWidgets(
      'an empty IMEI line asks for its numbers and opens the dialog',
      (tester) async {
        final r = rig();
        r.cart.setLines([CartLine(id: 'l1', product: phone, qty: 2)]);
        final opened = await pumpNumbered(tester, r.cart, r.detail);

        expect(find.text('Isi IMEI'), findsOneWidget);
        expect(find.text('kurang 2'), findsOneWidget);
        expect(
          tester.getSize(key('serial-open-l1')).height,
          greaterThanOrEqualTo(48),
        );

        await tester.tap(key('serial-open-l1'));

        expect(opened, ['l1']);
      },
    );

    testWidgets(
      'a filled line shows its first two numbers and the rest as a count',
      (tester) async {
        final r = rig();
        r.cart.setLines([
          CartLine(
            id: 'l1',
            product: phone,
            qty: 3,
            serials: const [
              CartSerial(number: 'A1'),
              CartSerial(number: 'A2'),
              CartSerial(number: 'A3'),
            ],
          ),
        ]);
        await pumpNumbered(tester, r.cart, r.detail);

        expect(find.text('IMEI: A1, A2 +1 lainnya'), findsOneWidget);
        expect(find.text('3/3'), findsOneWidget);
      },
    );

    testWidgets('a production line shows each lot with its units', (
      tester,
    ) async {
      final r = rig();
      r.cart.setLines([
        CartLine(
          id: 'l1',
          product: milk,
          qty: 5,
          serials: const [CartSerial(number: 'LOT-1', quantity: 4)],
        ),
      ]);
      await pumpNumbered(tester, r.cart, r.detail);

      expect(find.text('No. Produksi: LOT-1 x4'), findsOneWidget);
      expect(find.text('kurang 1'), findsOneWidget);
    });

    testWidgets('a bundle shows one row per numbered component', (
      tester,
    ) async {
      final r = rig();
      const bundle = Product(
        id: 'b1',
        name: 'Paket HP',
        unitId: 'unit_1',
        sellPrice: 2100000,
      );
      r.cart.setLines([
        CartLine(
          id: 'l1',
          product: bundle,
          qty: 1,
          bundleComponents: const [
            BundleSerialComponent(
              productId: 'p1',
              name: 'HP Samsung A15',
              tracking: SerialTracking.unique,
              perUnit: 1,
            ),
          ],
        ),
      ]);
      final opened = await pumpNumbered(tester, r.cart, r.detail);

      expect(find.text('HP Samsung A15: Isi IMEI'), findsOneWidget);
      await tester.tap(key('serial-open-${bundleSerialLineId('l1', 'p1')}'));
      expect(opened, [bundleSerialLineId('l1', 'p1')]);
      // The bundle's own stepper is not locked.
      expect(
        tester
            .widget<IconButton>(iconButtonOf('Tambah jumlah Paket HP'))
            .onPressed,
        isNotNull,
      );
    });

    testWidgets(
      'an IMEI line locks plus, with the way to add one in its tooltip',
      (tester) async {
        final r = rig();
        r.cart.setLines([
          CartLine(
            id: 'l1',
            product: phone,
            qty: 2,
            serials: const [
              CartSerial(number: 'A1'),
              CartSerial(number: 'A2'),
            ],
          ),
        ]);
        await pumpNumbered(tester, r.cart, r.detail);

        final plus = find.byWidgetPredicate(
          (w) =>
              w is IconButton &&
              (w.tooltip ?? '').startsWith(
                'Jumlah HP Samsung A15 mengikuti IMEI',
              ),
        );
        expect(plus, findsOneWidget);
        expect(tester.widget<IconButton>(plus).onPressed, isNull);
      },
    );

    testWidgets('minus stops at the number of IMEIs the line holds', (
      tester,
    ) async {
      final r = rig();
      r.cart.setLines([
        CartLine(
          id: 'l1',
          product: phone,
          qty: 2,
          serials: const [
            CartSerial(number: 'A1'),
            CartSerial(number: 'A2'),
          ],
        ),
      ]);
      await pumpNumbered(tester, r.cart, r.detail);
      IconButton minus() => tester.widget<IconButton>(
        iconButtonOf('Kurangi jumlah HP Samsung A15'),
      );

      expect(minus().onPressed, isNull);

      // One unit has no IMEI yet: minus takes that one off.
      r.cart.setLines([
        CartLine(
          id: 'l1',
          product: phone,
          qty: 2,
          serials: const [CartSerial(number: 'A1')],
        ),
      ]);
      await tester.pumpAndSettle();
      expect(minus().onPressed, isNotNull);
    });

    testWidgets('a production line keeps a free stepper', (tester) async {
      final r = rig();
      r.cart.setLines([CartLine(id: 'l1', product: milk, qty: 2)]);
      await pumpNumbered(tester, r.cart, r.detail);

      expect(
        tester
            .widget<IconButton>(iconButtonOf('Tambah jumlah Susu UHT'))
            .onPressed,
        isNotNull,
      );
    });

    testWidgets('with the add-on off no numbers show and the stepper is free', (
      tester,
    ) async {
      final r = rig();
      r.cart.setLines([CartLine(id: 'l1', product: phone, qty: 2)]);
      await pumpNumbered(tester, r.cart, r.detail, addOn: false);

      expect(key('serial-open-l1'), findsNothing);
      expect(find.text('Isi IMEI'), findsNothing);
      expect(
        tester
            .widget<IconButton>(iconButtonOf('Tambah jumlah HP Samsung A15'))
            .onPressed,
        isNotNull,
      );
    });

    testWidgets(
      'a line without a tracking kind shows nothing even with the add-on on',
      (tester) async {
        final r = rig();
        r.cart.add(product('a'));
        await pumpNumbered(tester, r.cart, r.detail);

        expect(find.textContaining('IMEI'), findsNothing);
        expect(find.textContaining('kurang'), findsNothing);
      },
    );

    testWidgets(
      'the reason Pay is closed shows above the actions and Pay cannot be pressed',
      (tester) async {
        final r = rig();
        r.cart.setLines([CartLine(id: 'l1', product: phone, qty: 2)]);
        await pumpNumbered(
          tester,
          r.cart,
          r.detail,
          payBlockedReason: 'Lengkapi IMEI HP Samsung A15 (0 dari 2).',
        );

        expect(
          tester.widget<Text>(key('pay-blocked-reason')).data,
          'Lengkapi IMEI HP Samsung A15 (0 dari 2).',
        );
        expect(
          tester.getRect(key('pay-blocked-reason')).bottom,
          lessThanOrEqualTo(tester.getRect(key('pay')).top),
        );
        expect(tester.widget<FilledButton>(key('pay')).onPressed, isNull);
      },
    );

    testWidgets('without a reason there is no line and Pay is pressable', (
      tester,
    ) async {
      final r = rig();
      r.cart.add(product('a'));
      await pumpNumbered(tester, r.cart, r.detail);

      expect(key('pay-blocked-reason'), findsNothing);
      expect(tester.widget<FilledButton>(key('pay')).onPressed, isNotNull);
    });
  });

  // The promotions list as the web draws it (`pos-cart-panel.tsx`: `<ul className="divide-y
  // rounded-md border">`): a bordered, rounded list with a line between rows, compact row
  // buttons, and a Tutup that is not the big filled primary button.
  group('the promotions list design', () {
    const open = POSPromotionSchedule(channelPos: true);
    POSPromotionRule manual(String id, {bool bill = true}) => POSPromotionRule(
      id: id,
      name: 'Promo $id',
      isManual: true,
      conditionType: 'NONE',
      resultType: bill ? 'TRANSACTION_DISCOUNT' : 'ITEM_DISCOUNT',
      formula: '10',
      condition: bill
          ? const POSPromotionTargets(scope: 'ALL')
          : const POSPromotionTargets(scope: 'SELECTED', products: ['a']),
      result: bill
          ? const POSPromotionTargets(scope: 'ALL')
          : const POSPromotionTargets(scope: 'SELECTED', products: ['a']),
      schedule: open,
    );

    Future<CartController> pumpDialog(
      WidgetTester tester,
      Size size, {
      required bool bill,
      int count = 2,
    }) async {
      final r = rig();
      r.cart.setPricing(
        PricingSnapshot(
          promotions: POSPromotionSyncResponse(
            enabled: true,
            promotions: [
              for (var i = 1; i <= count; i++) manual('m$i', bill: bill),
            ],
          ),
        ),
      );
      r.cart.add(product('a', price: 20000));
      await tester.useSize(size);
      await tester.pumpWidget(
        harness(
          Scaffold(
            body: CartPane(cart: r.cart, detail: r.detail, onPay: () {}),
          ),
        ),
      );
      await tester.pumpAndSettle();
      return r.cart;
    }

    final list = find.byKey(const Key('promo-list'));

    void expectBorderedList(WidgetTester tester, {required int rows}) {
      final box = tester.widget<DecoratedBox>(list).decoration as BoxDecoration;
      expect(box.border, isNotNull);
      expect(box.borderRadius, isNotNull);
      expect(
        find.descendant(of: list, matching: find.byType(Divider)),
        findsNWidgets(rows - 1),
      );
    }

    for (final size in const [Size(1280, 720), Size(375, 812)]) {
      testWidgets(
        'Promo Transaksi at ${size.width.toInt()}x${size.height.toInt()}: bordered list, compact buttons, Tutup is a text button',
        (tester) async {
          await pumpDialog(tester, size, bill: true);
          await tester.tap(find.byKey(const Key('promo-transaction-open')));
          await tester.pumpAndSettle();

          expectBorderedList(tester, rows: 2);
          expect(
            tester.getSize(find.byKey(const Key('promo-use-m1'))).height,
            PnTouch.min,
          );
          expect(
            find.descendant(
              of: find.byType(AlertDialog),
              matching: find.widgetWithText(TextButton, 'Tutup'),
            ),
            findsOneWidget,
          );
          expect(
            find.descendant(
              of: find.byType(AlertDialog),
              matching: find.byType(FilledButton),
            ),
            findsNWidgets(2),
          );
          expect(tester.takeException(), isNull);
        },
      );
    }

    testWidgets(
      'a promotion with only its name sits in the middle of its row, level with the button',
      (tester) async {
        await pumpDialog(tester, const Size(1280, 720), bill: true);
        await tester.tap(find.byKey(const Key('promo-transaction-open')));
        await tester.pumpAndSettle();

        final name = tester.getCenter(find.text('Promo m1'));
        final button = tester.getCenter(find.byKey(const Key('promo-use-m1')));
        expect(name.dy, closeTo(button.dy, 0.5));
      },
    );

    for (final size in const [Size(1280, 720), Size(375, 812)]) {
      for (final bill in const [true, false]) {
        testWidgets(
          '30 promotions in the ${bill ? 'Promo Transaksi' : 'Diskon Baris'} dialog scroll at ${size.width.toInt()}x${size.height.toInt()} without overflow',
          (tester) async {
            final cart = await pumpDialog(tester, size, bill: bill, count: 30);
            await tester.tap(
              bill
                  ? find.byKey(const Key('promo-transaction-open'))
                  : find.byKey(Key('line-discount-${cart.lines.first.id}')),
            );
            await tester.pumpAndSettle();

            final last = find.byKey(
              Key(bill ? 'promo-use-m30' : 'promo-offer-m30'),
            );
            await tester.scrollUntilVisible(
              last,
              200,
              scrollable: find
                  .descendant(
                    of: find.byType(AlertDialog),
                    matching: find.byType(Scrollable),
                  )
                  .first,
            );
            expect(last, findsOneWidget);
            expect(tester.takeException(), isNull);
          },
        );
      }
    }

    testWidgets('Tutup of the line discount dialog is a text button', (
      tester,
    ) async {
      final cart = await pumpDialog(tester, const Size(1280, 720), bill: false);
      await tester.tap(find.byKey(Key('line-discount-${cart.lines.first.id}')));
      await tester.pumpAndSettle();

      expect(
        tester.widget(find.byKey(const Key('line-discount-close'))),
        isA<TextButton>(),
      );
    });

    testWidgets('the line discount dialog lists its promotions the same way', (
      tester,
    ) async {
      final cart = await pumpDialog(tester, const Size(1280, 720), bill: false);
      await tester.tap(find.byKey(Key('line-discount-${cart.lines.first.id}')));
      await tester.pumpAndSettle();

      expectBorderedList(tester, rows: 2);
      expect(
        tester.getSize(find.byKey(const Key('promo-offer-m1'))).height,
        PnTouch.min,
      );
      expect(tester.takeException(), isNull);
    });
  });

  // Improvement 2026-12-12 (`plan/promo-diskon/LAPORAN-IMPROVEMENT-DAFTAR-PROMO.md`): every
  // promotion is listed, the ones not usable yet closed with why, and the buttons say through a
  // dot, never by turning filled, that something is on them or waiting for them.
  group('promotions on offer', () {
    const open = POSPromotionSchedule(channelPos: true);
    POSPromotionRule itemRule(
      String id, {
      String name = 'Beli 2 Produk a',
      num minQty = 2,
      bool isManual = false,
      bool isStackable = true,
      int priority = 0,
      List<String> products = const ['a'],
    }) => POSPromotionRule(
      id: id,
      name: name,
      priority: priority,
      isStackable: isStackable,
      isManual: isManual,
      conditionType: isManual ? 'NONE' : 'ITEM_QTY',
      minQty: isManual ? 0 : minQty,
      resultType: 'ITEM_DISCOUNT',
      formula: '10',
      condition: POSPromotionTargets(scope: 'SELECTED', products: products),
      result: POSPromotionTargets(scope: 'SELECTED', products: products),
      schedule: open,
    );
    POSPromotionRule billRule(
      String id, {
      String name = 'Belanja 100rb',
      num minAmount = 100000,
      bool isManual = false,
      bool isStackable = true,
      String formula = '#1000',
    }) => POSPromotionRule(
      id: id,
      name: name,
      isStackable: isStackable,
      isManual: isManual,
      conditionType: isManual ? 'NONE' : 'TRANSACTION_AMOUNT',
      minAmount: isManual ? 0 : minAmount,
      resultType: 'TRANSACTION_DISCOUNT',
      formula: formula,
      condition: const POSPromotionTargets(scope: 'ALL'),
      result: const POSPromotionTargets(scope: 'ALL'),
      schedule: open,
    );

    Future<({CartController cart, TransactionDetailController detail})>
    pumpOffers(
      WidgetTester tester,
      List<POSPromotionRule> rules,
      List<Product> products, {
      bool canOverridePromotion = false,
    }) async {
      final r = rig();
      r.cart.setPricing(
        PricingSnapshot(
          promotions: POSPromotionSyncResponse(
            enabled: true,
            promotions: rules,
          ),
        ),
      );
      for (final p in products) {
        r.cart.add(p);
      }
      await tester.useSize(const Size(1000, 1400));
      await tester.pumpWidget(
        harness(
          Scaffold(
            body: CartPane(
              cart: r.cart,
              detail: r.detail,
              onPay: () {},
              permissions: PromotionPermissions.fixed(
                canOverridePromotion: canOverridePromotion,
              ),
            ),
          ),
        ),
      );
      await tester.pumpAndSettle();
      return r;
    }

    Finder discountOf(CartController cart, [int i = 0]) =>
        find.byKey(Key('line-discount-${cart.lines[i].id}'));
    final promoButton = find.byKey(const Key('promo-transaction-open'));
    Finder offer(String id) => find.byKey(Key('promo-offer-$id'));

    testWidgets(
      'a line whose promotion is not reached yet has a dot, and its dialog lists it closed with why',
      (tester) async {
        final r = await pumpOffers(tester, [itemRule('r1')], [product('a')]);

        final button = discountOf(r.cart);
        expect(tester.widget<IconButton>(button).isSelected, isNull);
        expect(markOf(button), findsOneWidget);
        expect(
          find.byTooltip('Diskon Baris, ada promo untuk barang ini'),
          findsOneWidget,
        );

        await tester.tap(button);
        await tester.pumpAndSettle();
        expect(find.text('Beli 2 Produk a'), findsOneWidget);
        expect(find.text('Beli minimal 2 Produk a (baru 1)'), findsOneWidget);
        expect(tester.widget<OutlinedButton>(offer('r1')).onPressed, isNull);
      },
    );

    testWidgets('a line no promotion is for has no dot and its own label', (
      tester,
    ) async {
      final r = await pumpOffers(tester, [itemRule('r1')], [product('b')]);

      expect(markOf(discountOf(r.cart)), findsNothing);
      expect(find.byTooltip('Diskon untuk Produk b'), findsOneWidget);
    });

    testWidgets(
      'a line holding one promotion keeps the dot for another one not reached yet',
      (tester) async {
        final r = await pumpOffers(
          tester,
          [itemRule('r0', name: 'Produk a 10%', minQty: 1), itemRule('r1')],
          [product('a')],
        );

        expect(markOf(discountOf(r.cart)), findsOneWidget);
        expect(
          find.byTooltip(
            'Diskon Baris, sudah ada diskon dan ada promo lain untuk barang ini',
          ),
          findsOneWidget,
        );
      },
    );

    testWidgets(
      'a promotion kept off the line by one that does not combine says so for the item',
      (tester) async {
        final r = await pumpOffers(
          tester,
          [
            itemRule(
              'solo',
              name: 'Hemat Solo',
              minQty: 1,
              isStackable: false,
              priority: 5,
            ),
            itemRule('r1', minQty: 1),
          ],
          [product('a')],
        );

        // Only a promotion it cannot take: in use, no offer.
        expect(
          find.byTooltip('Diskon Baris, sudah ada diskon'),
          findsOneWidget,
        );
        await tester.tap(discountOf(r.cart));
        await tester.pumpAndSettle();
        expect(
          find.text(
            'Barang ini sudah kena promo Hemat Solo, jadi promo ini tidak bisa ditambahkan',
          ),
          findsOneWidget,
        );
        expect(tester.widget<OutlinedButton>(offer('r1')).onPressed, isNull);
      },
    );

    testWidgets('a hand-picked line promotion is used from the line dialog', (
      tester,
    ) async {
      final r = await pumpOffers(
        tester,
        [itemRule('kupon', name: 'Kupon Produk a', isManual: true)],
        [product('a', price: 20000)],
      );

      expect(markOf(discountOf(r.cart)), findsOneWidget);
      await tester.tap(discountOf(r.cart));
      await tester.pumpAndSettle();
      final use = tester.widget<FilledButton>(offer('kupon'));
      expect(use.onPressed, isNotNull);
      await tester.tap(offer('kupon'));
      await tester.pumpAndSettle();

      expect(r.cart.promotionHeader.manualPromotionIds, ['kupon']);
      expect(r.cart.lines.single.promotions?.single.promotionId, 'kupon');
      // In use now: listed with what it takes off, no longer as an offer.
      expect(offer('kupon'), findsNothing);
    });

    testWidgets(
      'a bill promotion not reached yet brings the Promo button without a dot, closed with why',
      (tester) async {
        await pumpOffers(tester, [billRule('amount')], [product('a')]);

        expect(promoButton, findsOneWidget);
        expect(markOf(promoButton), findsNothing);
        expect(find.byTooltip('Promo Transaksi'), findsOneWidget);
        await tester.tap(promoButton);
        await tester.pumpAndSettle();
        expect(
          find.text('Belanja minimal Rp 100.000 (baru Rp 10.000)'),
          findsOneWidget,
        );
        expect(
          tester.widget<OutlinedButton>(offer('amount')).onPressed,
          isNull,
        );
      },
    );

    testWidgets('a hand-picked bill promotion lights the Promo button', (
      tester,
    ) async {
      await pumpOffers(
        tester,
        [billRule('member', name: 'Member', isManual: true)],
        [product('a')],
      );

      expect(markOf(promoButton), findsOneWidget);
      expect(
        find.byTooltip('Promo Transaksi, ada promo yang bisa dipakai'),
        findsOneWidget,
      );
      // Still a plain row, never filled.
      expect(tester.widget<InkWell>(promoButton), isA<InkWell>());
    });

    testWidgets(
      'a bill promotion on the sale lights the Promo button, and one it keeps off says so for the bill',
      (tester) async {
        await pumpOffers(
          tester,
          [
            billRule(
              'big',
              name: 'Diskon Besar',
              minAmount: 1000,
              formula: '10',
              isStackable: false,
            ),
            billRule('other', name: 'Diskon Lain', minAmount: 500),
          ],
          [product('a')],
          canOverridePromotion: true,
        );

        expect(markOf(promoButton), findsOneWidget);
        expect(
          find.byTooltip('Promo Transaksi, ada promo terpasang'),
          findsOneWidget,
        );
        await tester.tap(promoButton);
        await tester.pumpAndSettle();
        expect(
          find.text(
            'Nota ini sudah kena promo Diskon Besar, jadi promo ini tidak bisa ditambahkan',
          ),
          findsOneWidget,
        );
      },
    );
  });

  testWidgets('a screen reader can tap the rows that open a dialog', (
    tester,
  ) async {
    final handle = tester.ensureSemantics();
    final r = rig();
    r.cart.setLines([
      CartLine(
        id: 'a',
        product: product('a').copyWith(serialTracking: SerialTracking.unique),
        qty: 2,
      ),
      CartLine(id: 'b', product: product('b'), qty: 1),
    ]);
    final opened = <String>[];
    await tester.useSize(const Size(1000, 1400));
    await tester.pumpWidget(
      harness(
        Scaffold(
          body: CartPane(
            cart: r.cart,
            detail: r.detail,
            onPay: () {},
            serial: CartSerialSupport(onOpen: (id) => opened.add('serial $id')),
            menuOptions: CartMenuOptions(
              canEdit: (line) => line.id == 'b',
              onEdit: (id) => opened.add('menu $id'),
            ),
          ),
        ),
      ),
    );
    await tester.pumpAndSettle();

    for (final (label, answer) in [
      (salesL10n.serialLineOpen('IMEI', 'Produk a', '0', '2'), 'serial a'),
      (salesL10n.menuOptionsEdit('Produk b'), 'menu b'),
    ]) {
      // Exactly this label: the row is read apart from the texts of its line.
      final row = find.semantics.byLabel(label);
      expect(row, findsOne, reason: label);
      tester.semantics.tap(row);
      expect(opened.last, answer);
    }
    handle.dispose();
  });

  // SPEC §B.2: the channel is marked beside the item count only when it is not the outlet's
  // default, and the count never gives way to it.
  group('the sales channel mark', () {
    const langsung = POSSalesChannelItem(
      id: 'ch_direct',
      name: 'Langsung',
      isSystem: true,
    );
    const goFood = POSSalesChannelItem(
      id: 'ch_gofood',
      name: 'GoFood Kuta Utara',
    );
    PricingSnapshot channels({String outletDefault = 'ch_direct'}) =>
        PricingSnapshot(
          priceAdjustments: POSPriceAdjustmentSyncResponse(
            enabled: true,
            generalCategoryId: 'umum',
            salesChannels: const [langsung, goFood],
            defaultSalesChannelId: outletDefault,
          ),
        );
    final mark = find.byKey(const Key('cart-sales-channel'));

    Future<void> pumpNarrow(
      WidgetTester tester,
      CartController cart,
      TransactionDetailController detail, {
      double textScale = 1,
      double width = 360,
    }) async {
      await tester.useSize(const Size(800, 1280));
      await tester.pumpWidget(
        harness(
          Scaffold(
            body: Align(
              alignment: Alignment.topLeft,
              // The narrowest cart this app draws: the phone's sheet at 360. The web's 295 is
              // its own panel; here the line tiles alone need more than that.
              child: SizedBox(
                width: width,
                height: 900,
                child: CartPane(cart: cart, detail: detail, onPay: () {}),
              ),
            ),
          ),
          textScale: textScale,
        ),
      );
      await tester.pumpAndSettle();
    }

    testWidgets('is not drawn on the outlet default', (tester) async {
      final r = rig();
      r.cart
        ..setPricing(channels())
        ..add(product('a'));
      await pumpNarrow(tester, r.cart, r.detail);

      expect(mark, findsNothing);
    });

    testWidgets('is not drawn while customer pricing is off', (tester) async {
      final r = rig();
      r.cart
        ..setSalesChannel('ch_gofood')
        ..add(product('a'));
      await pumpNarrow(tester, r.cart, r.detail);

      expect(mark, findsNothing);
    });

    // The test font draws every glyph a full em wide, about twice Roboto: at 1.3 the phone's
    // 360 leaves the mark no room in it, so 1.3 is checked at the wide column (440).
    for (final (width, scale) in const [(360.0, 1.0), (440.0, 1.3)]) {
      testWidgets('names another channel, cut to fit $width beside a whole '
          'count (text ${scale}x)', (tester) async {
        final r = rig();
        r.cart
          ..setPricing(channels())
          ..setSalesChannel('ch_gofood')
          ..add(product('a'))
          ..add(product('b'));
        await pumpNarrow(
          tester,
          r.cart,
          r.detail,
          textScale: scale,
          width: width,
        );

        expect(tester.takeException(), isNull);
        expect(mark, findsOneWidget);
        expect(tester.widget<PnBadge>(mark).text, 'GoFood Kuta Utara');
        expect(
          tester.widget<PnBadge>(mark).semanticsLabel,
          'Saluran penjualan: GoFood Kuta Utara',
        );
        final count = tester.renderObject<RenderParagraph>(find.text('2 item'));
        expect(count.didExceedMaxLines, isFalse);
        expect(
          tester.getTopRight(mark).dx,
          lessThanOrEqualTo(tester.getTopLeft(find.text('Kosongkan')).dx),
        );
        expect(
          tester.getTopLeft(mark).dx,
          greaterThanOrEqualTo(tester.getTopRight(find.text('2 item')).dx),
        );
      });
    }

    testWidgets('is left out, not drawn broken, when the count leaves it no '
        'room', (tester) async {
      final r = rig();
      r.cart
        ..setPricing(channels())
        ..setSalesChannel('ch_gofood')
        ..add(product('a'))
        ..add(product('b'));
      await pumpNarrow(tester, r.cart, r.detail, textScale: 1.3);

      expect(tester.takeException(), isNull);
      expect(mark, findsNothing);
      expect(
        tester
            .renderObject<RenderParagraph>(find.text('2 item'))
            .didExceedMaxLines,
        isFalse,
      );
    });

    testWidgets('names Langsung on an outlet whose default is GoFood', (
      tester,
    ) async {
      final r = rig();
      r.cart
        ..setPricing(channels(outletDefault: 'ch_gofood'))
        ..setSalesChannel('ch_direct')
        ..add(product('a'));
      await pumpNarrow(tester, r.cart, r.detail);

      expect(tester.widget<PnBadge>(mark).text, 'Langsung');
    });
  });
}
