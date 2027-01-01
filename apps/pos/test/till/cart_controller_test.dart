/*
 * Copyright (c) Portalnesia - All Rights Reserved
 * Unauthorized copying of this file, via any medium is strictly prohibited
 * Proprietary and confidential
 * Written by Putu Aditya <aditya@portalnesia.com>
 */

import 'package:flutter_test/flutter_test.dart';
import 'package:pn_pos/src/pos_addon.dart';
import 'package:pn_pos/src/pos_bundle_serial.dart';
import 'package:pn_pos/src/pos_cart.dart';
import 'package:pn_pos/src/pos_pricing_cache.dart';
import 'package:pn_pos/src/pos_promotion.dart';
import 'package:pn_pos/src/pos_promotion_offer.dart';
import 'package:pn_pos/src/pos_serial.dart';
import 'package:pn_pos/src/pos_serial_cart.dart';
import 'package:pn_pos/src/pos_split.dart';
import 'package:pn_types/src/addon.dart';
import 'package:pn_types/src/native/analytics_fake.dart';
import 'package:pn_types/src/pos.dart';
import 'package:pn_types/src/pos_promotion.dart';
import 'package:pn_types/src/pos_serial.dart';
import 'package:pn_types/src/product.dart';
import 'package:pos/till/cart_controller.dart';

import '../support/menu_options.dart';

// Written new: the cart is a list in the page's state and every mutation is a call to a pure
// function of `pn_pos`, so there is no source object to port. What is ported is the arithmetic
// (`pos_cart`, `pos_calculations`, already tested there); what is tested here is that the
// controller uses it, plus two things the page never had: undo a removal, and tell listeners.

Product product(String id, {num price = 10000}) =>
    Product(id: id, name: 'Produk $id', unitId: 'unit_1', sellPrice: price);

CartController cartWithPreferences(POSPreferences preferences) =>
    CartController(analytics: FakeAnalytics(), preferences: preferences);

void main() {
  group('putting things in', () {
    test('a product becomes one line of one', () {
      final cart = CartController(analytics: FakeAnalytics())
        ..add(product('a'));

      expect(cart.lines, hasLength(1));
      expect(cart.lines.single.qty, 1);
    });

    test('the same product again is one more, not another line', () {
      final cart = CartController(analytics: FakeAnalytics())
        ..add(product('a'))
        ..add(product('a'));

      expect(cart.lines, hasLength(1));
      expect(cart.lines.single.qty, 2);
    });

    // The group and its list belong to the catalogue: kept on a line they would be stored with
    // every held basket.
    test('a line holds its variant alone, not the group it came with', () {
      final variant = product('v')
          .copyWith(variantGroupId: 'vg', variantValues: const ['Large']);
      final row = variant.copyWith(
        variantGroup: const VariantGroupRef(id: 'vg', name: 'Kopi'),
        variants: [variant, product('w')],
      );
      final cart = CartController(analytics: FakeAnalytics())
        ..add(row)
        ..addMenu(row, picks(eggs: 1))
        ..addSerial(
          row.copyWith(id: 'x', serialTracking: SerialTracking.unique),
          const CartSerial(number: 'IMEI-1'),
        );

      expect(cart.lines, hasLength(4));
      for (final line in cart.lines) {
        expect(line.product.variantGroup, isNull);
        expect(line.product.variants, isNull);
      }
      expect(cart.lines.first.product, variant);
    });

    test('counts the pieces, not the lines', () {
      final cart = CartController(analytics: FakeAnalytics())
        ..add(product('a'))
        ..add(product('a'))
        ..add(product('b'));

      expect(cart.itemCount, 3);
    });

    test('a quantity is never below one', () {
      final cart = CartController(analytics: FakeAnalytics())
        ..add(product('a'));

      cart.setQty(cart.lines.single.id, 0);

      expect(cart.lines.single.qty, 1);
    });

    test('a quantity can be set', () {
      final cart = CartController(analytics: FakeAnalytics())
        ..add(product('a'));

      cart.setQty(cart.lines.single.id, 7);

      expect(cart.lines.single.qty, 7);
    });
  });

  group('what it adds up to', () {
    test('is the price times the quantity, line by line', () {
      final cart = CartController(analytics: FakeAnalytics())
        ..add(product('a', price: 10000))
        ..add(product('a', price: 10000))
        ..add(product('b', price: 2500));

      expect(cart.totals.subtotal, 22500);
      expect(cart.totals.grandTotal, 22500);
    });

    test('is nothing for an empty cart', () {
      expect(CartController(analytics: FakeAnalytics()).totals.grandTotal, 0);
    });

    test('counts a product with no price as free rather than failing', () {
      final cart = CartController(analytics: FakeAnalytics())
        ..add(const Product(id: 'x', name: 'Tanpa harga', unitId: 'unit_1'));

      expect(cart.totals.grandTotal, 0);
    });

    test('applies exclusive product tax from the company preferences', () {
      const taxedProduct = Product(
        id: 'p_tax',
        name: 'Kopi',
        unitId: 'unit_1',
        sellPrice: 10000,
        taxId: 'tax_1',
        tax: ProductTax(id: 'tax_1', rate: 11),
      );
      final cart = cartWithPreferences(
        const POSPreferences(requireShift: false, taxEnabled: true),
      )..add(taxedProduct);

      expect(cart.totals.tax, 1100);
      expect(cart.totals.grandTotal, 11100);
    });

    test('keeps the entered inclusive price as the amount due', () {
      const taxedProduct = Product(
        id: 'p_tax',
        name: 'Kopi',
        unitId: 'unit_1',
        sellPrice: 10000,
        taxId: 'tax_1',
        tax: ProductTax(id: 'tax_1', rate: 11),
      );
      final cart = cartWithPreferences(
        const POSPreferences(
          requireShift: false,
          taxEnabled: true,
          priceIncludesTax: true,
        ),
      )..add(taxedProduct);

      expect(cart.totals.tax, 10000 - 10000 / 1.11);
      expect(cart.totals.grandTotal, 10000);
    });

    // The till's refresh reads the settings again: tax switched on at the web reaches the cart
    // on the till, the basket on it included.
    test('follows the settings read again, and tells listeners', () {
      const taxedProduct = Product(
        id: 'p_tax',
        name: 'Kopi',
        unitId: 'unit_1',
        sellPrice: 10000,
        taxId: 'tax_1',
        tax: ProductTax(id: 'tax_1', rate: 11),
      );
      final cart = CartController(analytics: FakeAnalytics())
        ..add(taxedProduct);
      var told = 0;
      cart.addListener(() => told++);
      expect(cart.totals.tax, 0);

      cart.preferences = const POSPreferences(
        requireShift: false,
        taxEnabled: true,
      );

      expect(cart.preferences?.taxEnabled, isTrue);
      expect(cart.totals.tax, 1100);
      expect(told, 1);
    });

    test('the same settings again change nothing', () {
      const settings = POSPreferences(requireShift: false, taxEnabled: true);
      final cart = cartWithPreferences(settings);
      var told = 0;
      cart.addListener(() => told++);

      cart.preferences = settings;

      expect(told, 0);
    });
  });

  group('taking things out', () {
    test('a removed line is gone', () {
      final cart = CartController(analytics: FakeAnalytics())
        ..add(product('a'))
        ..add(product('b'));

      cart.remove(cart.lines.first.id);

      expect(cart.lines.map((l) => l.product.id), ['b']);
    });

    test('and can be brought back where it was', () {
      final cart = CartController(analytics: FakeAnalytics())
        ..add(product('a'))
        ..add(product('b'))
        ..add(product('c'));
      final middle = cart.lines[1];
      cart.remove(middle.id);

      cart.undoRemove();

      expect(cart.lines.map((l) => l.product.id), ['a', 'b', 'c']);
      expect(cart.lines[1].qty, middle.qty);
    });

    test('keeps the quantity it had', () {
      final cart = CartController(analytics: FakeAnalytics())
        ..add(product('a'));
      cart.setQty(cart.lines.single.id, 5);
      cart.remove(cart.lines.single.id);

      cart.undoRemove();

      expect(cart.lines.single.qty, 5);
    });

    test('still comes back after other lines were changed meanwhile', () {
      final cart = CartController(analytics: FakeAnalytics())
        ..add(product('a'))
        ..add(product('b'))
        ..add(product('c'));
      cart.remove(cart.lines[2].id);
      cart.remove(cart.lines[1].id);
      // Only the last removal is remembered, and the cart is shorter than where it sat.
      cart.remove(cart.lines[0].id);

      cart.undoRemove();

      expect(cart.lines.map((l) => l.product.id), ['a']);
    });

    test('merges into the line the product got in the meantime', () {
      final cart = CartController(analytics: FakeAnalytics())
        ..add(product('a'));
      cart.setQty(cart.lines.single.id, 3);
      cart.remove(cart.lines.single.id);
      // Scanned again before the undo: a second row for one product would print twice.
      cart.add(product('a'));

      cart.undoRemove();

      expect(cart.lines, hasLength(1));
      expect(cart.lines.single.qty, 4);
    });

    test('has nothing to bring back at first, or a second time', () {
      final cart = CartController(analytics: FakeAnalytics())
        ..add(product('a'));

      cart.undoRemove();
      expect(cart.lines, hasLength(1));

      cart.remove(cart.lines.single.id);
      cart.undoRemove();
      cart.undoRemove();
      expect(cart.lines, hasLength(1));
    });

    test('says whether there is something to bring back', () {
      final cart = CartController(analytics: FakeAnalytics())
        ..add(product('a'));
      expect(cart.canUndoRemove, isFalse);

      cart.remove(cart.lines.single.id);
      expect(cart.canUndoRemove, isTrue);

      cart.undoRemove();
      expect(cart.canUndoRemove, isFalse);
    });

    test('only the last removal is remembered', () {
      final cart = CartController(analytics: FakeAnalytics())
        ..add(product('a'))
        ..add(product('b'));
      cart.remove(cart.lines[0].id);
      cart.remove(cart.lines[0].id);

      cart.undoRemove();

      expect(cart.lines.map((l) => l.product.id), ['b']);
    });

    test('clearing empties it, and there is no undo for it', () {
      final cart = CartController(analytics: FakeAnalytics())
        ..add(product('a'))
        ..add(product('b'));

      cart.clear();
      cart.undoRemove();

      expect(cart.lines, isEmpty);
      expect(cart.canUndoRemove, isFalse);
    });

    test('a removal that never happened is not remembered', () {
      final cart = CartController(analytics: FakeAnalytics())
        ..add(product('a'));

      cart.remove('no such line');

      expect(cart.canUndoRemove, isFalse);
    });
  });

  group('menus with add-ons', () {
    CartController rig() => CartController(analytics: FakeAnalytics());

    test(
      'a menu goes in with its picks, and the same order again joins it',
      () {
        final cart = rig();
        final first = cart.addMenu(pizza, picks(eggs: 2, freeTea: true));
        final again = cart.addMenu(
          pizza,
          picks(eggs: 2, freeTea: true),
          qty: 2,
        );

        expect(cartRows(cart.lines), [
          '3x Margherita Pizza',
          '+ 3x Es Teh',
          '+ 6x Telur',
        ]);
        expect(again, first);
        expect(cart.itemCount, 3);
        expect(cart.payable, 3 * (50000 + 2 * 5000));
      },
    );

    test('four pizzas with other picks are four orders', () {
      final cart = rig()
        ..addMenu(pizza, picks(eggs: 1))
        ..addMenu(pizza, picks(cheeses: 1))
        ..addMenu(pizza, picks(mild: true))
        ..addMenu(pizza, emptyMenuSelection);

      expect(cartRows(cart.lines), [
        '1x Margherita Pizza',
        '+ 1x Telur',
        '1x Margherita Pizza',
        '+ 1x Keju',
        '1x Margherita Pizza (Tidak pedas)',
        '1x Margherita Pizza',
      ]);
      expect(cart.itemCount, 4);
    });

    test('a scanned number goes on the menu it was scanned for', () {
      final phone = pizza.copyWith(serialTracking: SerialTracking.unique);
      final cart = rig()..addMenu(phone, picks(eggs: 1));

      final id = cart.addMenu(
        phone,
        picks(cheeses: 1),
        serial: const CartSerial(number: 'SN-1'),
      );

      final line = cart.lines.firstWhere((l) => l.id == id);
      expect(line.serials!.single.number, 'SN-1');
      expect(line.qty, 1);
      expect(cart.lines.first.serials, isNull);
    });

    test('other picks for a menu keep its quantity, note and place', () {
      final cart = rig();
      final id = cart.addMenu(pizza, picks(eggs: 1), qty: 2, note: 'potong 8');
      cart.add(product('b'));

      cart.changeMenu(id, picks(cheeses: 1));

      expect(cartRows(cart.lines), [
        '2x Margherita Pizza',
        '+ 2x Keju',
        '1x Produk b',
      ]);
      expect(cart.lines.first.note, 'potong 8');
      expect(cart.lines.first.id, id);
    });

    test('a removed menu comes back with its add-ons, behind the menu it '
        'followed', () {
      final cart = rig()..addMenu(pizza, picks(eggs: 1));
      final middle = cart.addMenu(pizza, picks(cheeses: 2, freeTea: true));
      cart.setLineDiscount(cart.lines.last.id, const CartDiscountPercent(50));
      cart.add(product('b'));
      final before = cart.lines.toList();

      cart.remove(middle);
      expect(cartRows(cart.lines), [
        '1x Margherita Pizza',
        '+ 1x Telur',
        '1x Produk b',
      ]);
      // The menu before it grows while the notice is still up: the place is counted in menus.
      cart.changeMenu(cart.lines.first.id, picks(eggs: 1, cheeses: 1));
      cart.undoRemove();

      expect(cartRows(cart.lines), [
        '1x Margherita Pizza',
        '+ 1x Telur',
        '+ 1x Keju',
        '1x Margherita Pizza',
        '+ 1x Es Teh',
        '+ 2x Keju',
        '1x Produk b',
      ]);
      expect(addonsInPlace(cart.lines), isTrue);
      expect(cart.lines.sublist(3, 6), before.sublist(2, 5));
    });

    test('undoing joins only the very same order, and brings its add-ons', () {
      final cart = rig();
      final id = cart.addMenu(pizza, picks(eggs: 1), qty: 2);
      cart.remove(id);
      cart
        ..addMenu(pizza, emptyMenuSelection)
        ..addMenu(pizza, picks(eggs: 1));

      cart.undoRemove();

      expect(cartRows(cart.lines), [
        '1x Margherita Pizza',
        '3x Margherita Pizza',
        '+ 3x Telur',
      ]);
    });

    test(
      'undoing a plain product never joins an add-on of the same product',
      () {
        final cart = rig()..add(egg);
        cart.remove(cart.lines.single.id);
        cart.addMenu(pizza, picks(eggs: 1));

        cart.undoRemove();

        expect(cartRows(cart.lines), [
          '1x Telur',
          '1x Margherita Pizza',
          '+ 1x Telur',
        ]);
      },
    );

    test('an add-on is not taken out on its own', () {
      final cart = rig()..addMenu(pizza, picks(eggs: 1));

      cart.remove(cart.lines.last.id);

      expect(cart.lines, hasLength(2));
      expect(cart.canUndoRemove, isFalse);
    });

    test('a basket taken over keeps every add-on with its menu', () {
      final held = rig()
        ..addMenu(pizza, picks(eggs: 1))
        ..addMenu(pizza, picks(cheeses: 1, freeTea: true));
      final lines = held.inputLines;

      final cart = rig()..replaceAll(lines);

      expect(cartRows(cart.lines), cartRows(lines));
      expect(addonsInPlace(cart.lines), isTrue);
      cart.setQty(cart.lines[2].id, 3);
      expect(cartRows(cart.lines).skip(2), [
        '3x Margherita Pizza',
        '+ 3x Es Teh',
        '+ 3x Keju',
      ]);
    });
  });

  group('telling the screen', () {
    test('every change is announced, and a no-op is not', () {
      final cart = CartController(analytics: FakeAnalytics());
      var announced = 0;
      cart.addListener(() => announced++);

      cart.add(product('a'));
      expect(announced, 1);
      cart.setQty(cart.lines.single.id, 2);
      expect(announced, 2);
      cart.remove(cart.lines.single.id);
      expect(announced, 3);
      cart.undoRemove();
      expect(announced, 4);
      cart.undoRemove();
      expect(announced, 4);
      cart.remove('no such line');
      expect(announced, 4);
      cart.clear();
      expect(announced, 5);
      cart.clear();
      expect(announced, 5);
    });

    test('the lines it hands out cannot be changed from outside', () {
      final cart = CartController(analytics: FakeAnalytics())
        ..add(product('a'));

      expect(() => cart.lines.clear(), throwsUnsupportedError);
    });
  });

  group('taking a whole basket', () {
    // What a resumed held basket is: lines that were rung up earlier, possibly before a restart.
    final held = [
      CartLine(id: 'line_1', product: product('a'), qty: 2),
      CartLine(
        id: 'line_2',
        product: product('b'),
        qty: 1,
        discountPercent: 10,
      ),
    ];

    test(
      'replaces what is there, with the quantities and discounts it had',
      () {
        final cart = CartController(analytics: FakeAnalytics())
          ..add(product('z'));

        cart.replaceAll(held);

        expect(cart.lines.map((l) => (l.product.id, l.qty)), [
          ('a', 2),
          ('b', 1),
        ]);
        expect(cart.lines.last.discountPercent, 10);
      },
    );

    test('gives the lines ids of its own: the ones it came with were made by a '
        'counter that starts again after a restart, and would collide', () {
      final cart = CartController(analytics: FakeAnalytics())..replaceAll(held);

      final ids = cart.lines.map((l) => l.id).toList();
      expect(ids.toSet(), hasLength(ids.length));
      expect(ids, isNot(contains('line_1')));
      expect(ids, isNot(contains('line_2')));
      // And what is rung up next does not collide with them either.
      cart.add(product('c'));
      final all = cart.lines.map((l) => l.id).toList();
      expect(all.toSet(), hasLength(all.length));
    });

    test(
      'tells the listeners, and forgets the removal it could have undone',
      () {
        final cart = CartController(analytics: FakeAnalytics())
          ..add(product('z'));
        cart.remove(cart.lines.single.id);
        var told = 0;
        cart.addListener(() => told++);

        cart.replaceAll(held);

        expect(told, 1);
        expect(cart.canUndoRemove, isFalse);
      },
    );
  });

  group('analytics', () {
    test(
      'logs item_added_to_cart for every add, even the same product twice',
      () {
        final analytics = FakeAnalytics();
        CartController(analytics: analytics)
          ..add(product('a'))
          ..add(product('a'));

        expect(analytics.logged.map((e) => e.$1), [
          'tenant_item_added_to_cart',
          'tenant_item_added_to_cart',
        ]);
      },
    );

    test('logs item_removed_from_cart', () {
      final analytics = FakeAnalytics();
      final cart = CartController(analytics: analytics)..add(product('a'));

      cart.remove(cart.lines.single.id);

      expect(analytics.logged.map((e) => e.$1), [
        'tenant_item_added_to_cart',
        'tenant_item_removed_from_cart',
      ]);
    });

    test('logs nothing for a removal that never happened', () {
      final analytics = FakeAnalytics();
      final cart = CartController(analytics: analytics);

      cart.remove('no such line');

      expect(analytics.logged, isEmpty);
    });

    test('logs cart_cleared, but not for an already-empty cart', () {
      final analytics = FakeAnalytics();
      final cart = CartController(analytics: analytics)..add(product('a'));

      cart.clear();
      cart.clear();

      expect(
        analytics.logged.where((e) => e.$1 == 'tenant_cart_cleared'),
        hasLength(1),
      );
    });
  });

  group('line notes', () {
    test('a note is set on its own line and normalised', () {
      final cart = CartController(analytics: FakeAnalytics())
        ..add(product('a'));

      cart.setLineNote(cart.lines.single.id, '  tidak pedas ');

      expect(cart.lines.single.note, 'tidak pedas');
    });

    test('a blank note clears it', () {
      final cart = CartController(analytics: FakeAnalytics())
        ..add(product('a'));
      cart.setLineNote(cart.lines.single.id, 'x');

      cart.setLineNote(cart.lines.single.id, '   ');

      expect(cart.lines.single.note, isNull);
    });

    test('a tap after a note makes a plain second line', () {
      final cart = CartController(analytics: FakeAnalytics())
        ..add(product('a'));
      cart.setLineNote(cart.lines.single.id, 'tidak pedas');

      cart.add(product('a'));

      expect(cart.lines, hasLength(2));
      expect(cart.lines[0].note, 'tidak pedas');
      expect(cart.lines[1].note, isNull);
    });

    test('an unknown line id changes nothing and announces nothing', () {
      final cart = CartController(analytics: FakeAnalytics())
        ..add(product('a'));
      var calls = 0;
      cart.addListener(() => calls++);

      cart.setLineNote('nope', 'x');

      expect(calls, 0);
      expect(cart.lines.single.note, isNull);
    });

    test('bringing back a noted line does not fold it into a plain one', () {
      final cart = CartController(analytics: FakeAnalytics())
        ..add(product('a'));
      cart.setLineNote(cart.lines.single.id, 'tidak pedas');
      cart.remove(cart.lines.single.id);
      cart.add(product('a'));

      cart.undoRemove();

      expect(cart.lines, hasLength(2));
      expect(cart.lines.map((l) => l.note).toSet(), {null, 'tidak pedas'});
      expect(cart.lines.every((l) => l.qty == 1), isTrue);
    });
  });

  group('line salespeople', () {
    test('setLineSales puts id and name on its line', () {
      final cart = CartController(analytics: FakeAnalytics())
        ..add(product('a'));
      var told = 0;
      cart.addListener(() => told++);

      cart.setLineSales(cart.lines.single.id, id: 'usr_sales_a', name: 'Andi');

      expect(cart.lines.single.salesId, 'usr_sales_a');
      expect(cart.lines.single.salesName, 'Andi');
      expect(cart.inputLines.single.salesId, 'usr_sales_a');
      expect(told, 1);
    });

    test('null id clears both', () {
      final cart = CartController(analytics: FakeAnalytics())
        ..add(product('a'));
      final id = cart.lines.single.id;
      cart.setLineSales(id, id: 'usr_sales_a', name: 'Andi');

      cart.setLineSales(id, id: null, name: 'Stale');

      expect(cart.lines.single.salesId, isNull);
      expect(cart.lines.single.salesName, isNull);
    });

    test('empty id clears both', () {
      final cart = CartController(analytics: FakeAnalytics())
        ..add(product('a'));
      final id = cart.lines.single.id;
      cart.setLineSales(id, id: 'usr_sales_a', name: 'Andi');

      cart.setLineSales(id, id: '', name: 'Stale');

      expect(cart.lines.single.salesId, isNull);
      expect(cart.lines.single.salesName, isNull);
    });

    test('an unknown line id changes nothing and announces nothing', () {
      final cart = CartController(analytics: FakeAnalytics())
        ..add(product('a'));
      var calls = 0;
      cart.addListener(() => calls++);

      cart.setLineSales('nope', id: 'usr_sales_a', name: 'Andi');

      expect(calls, 0);
      expect(cart.lines.single.salesId, isNull);
    });
  });

  group('bill discount', () {
    CartController filled() =>
        CartController(analytics: FakeAnalytics())
          ..add(product('a', price: 34815));

    test('is nothing at first, and payable is the cart total', () {
      final cart = filled();

      expect(cart.billDiscount, const BillDiscount());
      expect(cart.resolvedBillDiscount, (amount: 0, percent: 0));
      expect(cart.payable, 34815);
    });

    test('a percent is rounded to a whole rupiah and comes off the total', () {
      final cart = filled()..setBillDiscount(const BillDiscount(percent: 10));

      expect(cart.resolvedBillDiscount, (amount: 3482, percent: 10));
      expect(cart.payable, 31333);
    });

    test('a flat amount is clamped to the cart total', () {
      final cart = filled()..setBillDiscount(const BillDiscount(amount: 99999));

      expect(cart.resolvedBillDiscount, (amount: 34815, percent: 0));
      expect(cart.payable, 0);
    });

    test('setting one mode replaces the other', () {
      final cart = filled()
        ..setBillDiscount(const BillDiscount(percent: 10))
        ..setBillDiscount(const BillDiscount(amount: 5000));

      expect(cart.billDiscount, const BillDiscount(amount: 5000));
    });

    test('follows the cart: a percent is taken of the new total', () {
      final cart = filled()..setBillDiscount(const BillDiscount(percent: 10));

      cart.add(product('b', price: 5000));

      expect(cart.resolvedBillDiscount.amount, 3982);
    });

    test('clearing the cart forgets the discount', () {
      final cart = filled()..setBillDiscount(const BillDiscount(percent: 10));

      cart.clear();

      expect(cart.billDiscount, const BillDiscount());
    });

    test('a resumed basket brings its discount back', () {
      final cart = CartController(analytics: FakeAnalytics());

      cart.replaceAll([
        CartLine(id: 'x', product: product('a', price: 20000), qty: 1),
      ], billDiscount: const BillDiscount(percent: 5));

      expect(cart.billDiscount, const BillDiscount(percent: 5));
      expect(cart.payable, 19000);
    });

    test('a resumed basket without one clears the previous discount', () {
      final cart = filled()..setBillDiscount(const BillDiscount(percent: 10));

      cart.replaceAll([
        CartLine(id: 'x', product: product('a', price: 20000), qty: 1),
      ]);

      expect(cart.billDiscount, const BillDiscount());
    });

    test('setting it is announced', () {
      final cart = filled();
      var calls = 0;
      cart.addListener(() => calls++);

      cart.setBillDiscount(const BillDiscount(percent: 10));

      expect(calls, 1);
    });
  });

  group('applying a paid part of a split bill', () {
    SplitPlan planOf(CartController cart, Map<String, num> picked) =>
        planSplit(cart.lines.toList(), picked, cart.billDiscount);

    test('keeps the units that were not paid, under the same line ids', () {
      final cart = CartController(analytics: FakeAnalytics())
        ..add(product('a'))
        ..add(product('a'))
        ..add(product('a'))
        ..add(product('b'));
      final a = cart.lines.first.id;
      final plan = planOf(cart, {a: 1});

      cart.applyPaidPart(plan);

      expect(cart.lines.map((l) => (l.id, l.qty)).toList(), [
        (a, 2),
        (cart.lines.last.id, 1),
      ]);
      expect(cart.itemCount, 3);
    });

    test('a line that was paid in full goes', () {
      final cart = CartController(analytics: FakeAnalytics())
        ..add(product('a'))
        ..add(product('b'));
      final a = cart.lines.first.id;

      cart.applyPaidPart(planOf(cart, {a: 1}));

      expect(cart.lines.single.product.id, 'b');
    });

    test('keeps what is left of a flat bill discount', () {
      final cart = CartController(analytics: FakeAnalytics())
        ..add(product('a', price: 10000))
        ..add(product('b', price: 30000))
        ..setBillDiscount(const BillDiscount(amount: 4000));
      final a = cart.lines.first.id;

      cart.applyPaidPart(planOf(cart, {a: 1}));

      expect(cart.billDiscount, const BillDiscount(amount: 3000));
      expect(cart.payable, 27000);
    });

    test('keeps a percent bill discount as the same percent', () {
      final cart = CartController(analytics: FakeAnalytics())
        ..add(product('a', price: 10000))
        ..add(product('b', price: 30000))
        ..setBillDiscount(const BillDiscount(percent: 10));
      final a = cart.lines.first.id;

      cart.applyPaidPart(planOf(cart, {a: 1}));

      expect(cart.billDiscount, const BillDiscount(percent: 10));
      expect(cart.payable, 27000);
    });

    test('forgets a line removed earlier, so undo cannot bring it back', () {
      final cart = CartController(analytics: FakeAnalytics())
        ..add(product('a'))
        ..add(product('b'))
        ..add(product('c'));
      cart.remove(cart.lines.last.id);
      expect(cart.canUndoRemove, isTrue);

      cart.applyPaidPart(planOf(cart, {cart.lines.first.id: 1}));

      expect(cart.canUndoRemove, isFalse);
    });

    test('is announced once', () {
      final cart = CartController(analytics: FakeAnalytics())
        ..add(product('a'))
        ..add(product('b'));
      var calls = 0;
      cart.addListener(() => calls++);

      cart.applyPaidPart(planOf(cart, {cart.lines.first.id: 1}));

      expect(calls, 1);
    });

    test('a cart with fewer than two pieces cannot be split', () {
      final cart = CartController(analytics: FakeAnalytics())
        ..add(product('a'));
      expect(cart.canSplit, isFalse);

      cart.add(product('a'));
      expect(cart.canSplit, isTrue);
    });
  });

  group('setLines and the discount of other lines', () {
    test(
      'setLines keeps the ids and the bill discount, and tells listeners',
      () {
        final cart = CartController(analytics: FakeAnalytics())
          ..add(product('a'))
          ..add(product('b'))
          ..setBillDiscount(const BillDiscount(amount: 500));
        var told = 0;
        cart.addListener(() => told++);
        final kept = [cart.lines.last];

        cart.setLines(kept);

        expect(cart.lines.single.id, kept.single.id);
        expect(cart.billDiscount.amount, 500);
        expect(told, 1);
      },
    );

    test('an empty list is an empty till: the bill discount goes with it', () {
      final cart = CartController(analytics: FakeAnalytics())
        ..add(product('a'))
        ..setBillDiscount(const BillDiscount(amount: 500));

      cart.setLines(const []);

      expect(cart.lines, isEmpty);
      expect(cart.billDiscount, const BillDiscount());
    });

    test(
      'new lines keep the bill discount as entered; only what it comes to is '
      'capped at them',
      () {
        final cart = CartController(analytics: FakeAnalytics())
          ..add(product('a', price: 3000))
          ..add(product('b', price: 10000))
          ..setBillDiscount(const BillDiscount(amount: 5000));

        cart.setLines([cart.inputLines.first]);

        expect(cart.billDiscount, const BillDiscount(amount: 5000));
        expect(cart.resolvedBillDiscount.amount, 3000);
        expect(cart.payable, 0);
      },
    );
  });

  group('prices and promotions', () {
    const openSchedule = POSPromotionSchedule(channelPos: true);
    POSPromotionRule promo({
      String id = 'prm_1',
      String formula = '10',
      bool isManual = false,
      bool allowOtherDiscounts = true,
      String resultType = 'ITEM_DISCOUNT',
      POSPromotionSchedule schedule = openSchedule,
    }) => POSPromotionRule(
      id: id,
      name: 'Promo $id',
      conditionType: 'ITEM_QTY',
      minQty: 1,
      resultType: resultType,
      formula: formula,
      isManual: isManual,
      allowOtherDiscounts: allowOtherDiscounts,
      condition: const POSPromotionTargets(scope: 'SELECTED', products: ['a']),
      result: const POSPromotionTargets(scope: 'SELECTED', products: ['a']),
      schedule: schedule,
    );
    PricingSnapshot promos(List<POSPromotionRule> rules) => PricingSnapshot(
      promotions: POSPromotionSyncResponse(
        enabled: true,
        branchId: 'br_1',
        outletId: 'out_1',
        promotions: rules,
      ),
    );
    var now = DateTime(2026, 12, 9, 10);
    CartController cart() {
      final c = CartController(
        analytics: FakeAnalytics(),
        outletId: 'out_1',
        now: () => now,
      );
      addTearDown(c.dispose);
      return c;
    }

    setUp(() => now = DateTime(2026, 12, 9, 10));

    // Review 14: worked out once per change, not again on every getter.
    test('the summary is worked out once per change', () {
      final c = cart()..add(product('a'));
      expect(identical(c.summary, c.summary), isTrue);
      final before = c.summary;
      c.setBillDiscount(const BillDiscount(amount: 1000));
      expect(identical(c.summary, before), isFalse);
      expect(c.payable, 9000);
    });

    // Improvement 2026-12-12: the lists of the discount dialogs and the dots on the cart's buttons.
    test('the offers follow the picks, once per change', () {
      expect((cart()..add(product('a'))).promotionOffers, isNull);

      final c = cart()
        ..setPricing(promos([promo(isManual: true)]))
        ..add(product('a'));
      final offers = c.promotionOffers!;
      expect(identical(c.promotionOffers, offers), isTrue);
      expect(
        offers.lines[c.lines.single.id]!.single.status,
        PromotionOfferStatus.available,
      );

      c.setPromotionPicked('prm_1', picked: true);
      expect(
        c.promotionOffers!.lines[c.lines.single.id]!.single.status,
        PromotionOfferStatus.applied,
      );
    });

    test('the offers read the minute the lines were worked out at', () {
      final c = cart()
        ..setPricing(
          promos([
            promo(
              schedule: openSchedule.copyWith(
                timeFrom: '10:00',
                timeTo: '10:30',
              ),
            ),
          ]),
        )
        ..add(product('a'));
      now = DateTime(2026, 12, 9, 11);
      // The line still holds it until the minute is read again, and so does the list.
      expect(c.lines.single.promotions, isNotNull);
      expect(c.promotionOffers!.lines.keys, [c.lines.single.id]);

      c.refreshClock();
      expect(c.lines.single.promotions, isNull);
      expect(c.promotionOffers!.lines, isEmpty);
    });

    test('without any sync the cart prices as before', () {
      final c = cart()..add(product('a'));
      expect(c.lines.single.promotions, isNull);
      expect(c.payable, 10000);
    });

    test('a synced promotion lands on its line and comes off what is paid', () {
      final c = cart()..setPricing(promos([promo()]));
      c.add(product('a'));
      expect(c.lines.single.promotions?.single.name, 'Promo prm_1');
      expect(c.payable, 9000);
    });

    test('a promotion on the whole sale is listed and taken off the total', () {
      final c = cart()
        ..setPricing(promos([promo(resultType: 'TRANSACTION_DISCOUNT')]))
        ..add(product('a'));
      expect(c.transactionPromotions.single.discountAmount, 1000);
      expect(c.summary.promotionDiscount, 1000);
      expect(c.payable, 9000);
    });

    test('a promotion whose hours have passed comes off when the minute is read again', () {
      final c = cart()
        ..setPricing(
          promos([
            promo(
              schedule: const POSPromotionSchedule(
                channelPos: true,
                timeFrom: '09:00',
                timeTo: '11:00',
              ),
            ),
          ]),
        )
        ..add(product('a'));
      expect(c.payable, 9000);
      now = DateTime(2026, 12, 9, 11, 30);
      c.refreshClock();
      expect(c.payable, 10000);
    });

    test('a customer price category prices the line from its adjustment', () {
      final c = cart()
        ..setPricing(
          const PricingSnapshot(
            priceAdjustments: POSPriceAdjustmentSyncResponse(
              enabled: true,
              generalCategoryId: 'umum',
              priceRows: [
                POSPriceCandidate(
                  categoryId: 'grosir',
                  adjustmentId: 'adj_1',
                  effectiveDate: '2026-12-01',
                  productId: 'a',
                  price: 8000,
                ),
              ],
            ),
          ),
        )
        ..add(product('a'));
      expect(c.payable, 10000);
      c.setCustomer(const PricingCustomer(priceCategoryId: 'grosir'));
      expect(c.lines.single.unitPrice, 8000);
      expect(c.payable, 8000);
    });

    test(
      'a hand-picked promotion is offered and applies only once it is picked',
      () {
        final c = cart()
          ..setPricing(promos([promo(isManual: true)]))
          ..add(product('a'));
        expect(c.manualPromotions.single.id, 'prm_1');
        expect(c.payable, 10000);
        c.setPromotionPicked('prm_1', picked: true);
        expect(c.payable, 9000);
        c.setPromotionPicked('prm_1', picked: false);
        expect(c.payable, 10000);
      },
    );

    test('a promotion taken off stays off and is logged', () {
      final c = cart()
        ..setPricing(promos([promo()]))
        ..add(product('a'));
      c.removePromotion('prm_1', '10', lineId: c.lines.single.id);
      expect(c.payable, 10000);
      expect(c.promotionHeader.excludedPromotionIds, ['prm_1']);
      expect(
        c.promotionHeader.discountOverrides.single.kind,
        POSDiscountOverrideKind.promotion,
      );
      c.setQty(c.lines.single.id, 2);
      expect(c.lines.single.promotions, isNull);
    });

    // KONTRAK-PERBAIKAN-AKHIR "Promo yang dilepas bisa dipakai lagi".
    group('a promotion taken off is used again', () {
      // The payload as text: the lists in it compare by identity.
      ({num payable, String payload}) state(CartController c) => (
        payable: c.payable,
        payload: posCheckoutHeader(
          c.lines,
          c.transactionPromotions,
          c.promotionHeader.discountOverrides,
        ).toString(),
      );

      test('on a line: the figures and the payload are as before', () {
        final c = cart()
          ..setPricing(promos([promo()]))
          ..add(product('a'))
          ..add(product('b'));
        final before = state(c);
        final lineId = c.lines.first.id;
        c.removePromotion('prm_1', '10', lineId: lineId);
        expect(c.releasedPromotions.lines.keys, [lineId]);
        expect(c.releasedPromotions.transaction, isEmpty);

        c.restorePromotion('prm_1');
        expect(state(c), before);
        expect(c.promotionHeader, const CartPromotionHeader());
        expect(c.releasedPromotions.lines, isEmpty);
        expect(c.lines.first.promotions?.single.promotionId, 'prm_1');
      });

      test('on the sale: the figures and the payload are as before', () {
        final c = cart()
          ..setPricing(promos([promo(resultType: 'TRANSACTION_DISCOUNT')]))
          ..add(product('a'));
        final before = state(c);
        c.removePromotion('prm_1', '10');
        expect(c.payable, 10000);
        expect(c.releasedPromotions.lines, isEmpty);
        expect(c.releasedPromotions.transaction.single.name, 'Promo prm_1');

        c.restorePromotion('prm_1');
        expect(state(c), before);
        expect(c.promotionHeader.discountOverrides, isEmpty);
      });

      test('a hand-picked one comes back picked', () {
        final c = cart()
          ..setPricing(promos([promo(isManual: true)]))
          ..add(product('a'))
          ..setPromotionPicked('prm_1', picked: true);
        expect(c.payable, 9000);
        c.removePromotion('prm_1', '10', lineId: c.lines.single.id);
        expect(c.payable, 10000);
        c.restorePromotion('prm_1');
        expect(c.payable, 9000);
        expect(c.promotionHeader.manualPromotionIds, ['prm_1']);
      });

      test('only that promotion comes back; other entries stay', () {
        final c = cart()
          ..setPricing(
            promos([
              promo(),
              promo(id: 'prm_2', resultType: 'TRANSACTION_DISCOUNT'),
            ]),
          )
          ..add(product('a'));
        c.removePromotion('prm_1', '10', lineId: c.lines.single.id);
        c.removePromotion('prm_2', '10');
        c.restorePromotion('prm_1');
        expect(c.promotionHeader.excludedPromotionIds, ['prm_2']);
        expect(c.promotionHeader.discountOverrides.single.promotionId, 'prm_2');
      });

      test('after holding and resuming the basket', () {
        final c = cart()
          ..setPricing(promos([promo()]))
          ..add(product('a'));
        final payable = c.payable;
        c.removePromotion('prm_1', '10', lineId: c.lines.single.id);
        final held = (lines: c.inputLines, header: c.promotionHeader);
        c
          ..clear()
          ..replaceAll(held.lines, promotionHeader: held.header);
        expect(c.releasedPromotions.lines.keys, [c.lines.single.id]);

        c.restorePromotion('prm_1');
        expect(c.payable, payable);
        expect(c.promotionHeader.discountOverrides, isEmpty);
      });
    });

    test('a starting discount changed by the cashier stays and is logged', () {
      final c = cart()
        ..setPricing(
          const PricingSnapshot(
            priceAdjustments: POSPriceAdjustmentSyncResponse(
              enabled: true,
              generalCategoryId: 'umum',
            ),
          ),
        )
        ..add(product('a').copyWith(defaultDiscountFormula: '10'));
      expect(c.lines.single.initialDiscount?.formula, '10');
      c.changeInitialDiscount(c.lines.single.id, null);
      expect(c.lines.single.initialDiscount, isNull);
      expect(c.payable, 10000);
      expect(c.promotionHeader.discountOverrides.single.before, '10');
    });

    // KONTRAK-PERBAIKAN-AKHIR TAMBAHAN: a cancelled starting discount is used again.
    group('a cancelled starting discount is used again', () {
      CartController priced() => cart()
        ..setPricing(
          const PricingSnapshot(
            priceAdjustments: POSPriceAdjustmentSyncResponse(
              enabled: true,
              generalCategoryId: 'umum',
            ),
          ),
        )
        ..add(product('a').copyWith(defaultDiscountFormula: '10'))
        ..add(product('b').copyWith(defaultDiscountFormula: '5'));

      test('the figures and the log are as before', () {
        final c = priced();
        final id = c.lines.first.id;
        final payable = c.payable;
        c.changeInitialDiscount(id, '3');
        c.changeInitialDiscount(id, null);
        c.changeInitialDiscount(c.lines.last.id, null);
        expect(c.originalInitialDiscount(id)?.formula, '10');

        c.restoreInitialDiscount(id);
        expect(c.lines.first.initialDiscount?.formula, '10');
        expect(c.lines.first.initialDiscountOverridden, isNull);
        expect(c.originalInitialDiscount(id)?.formula, '10');
        // Only the other line's entry stays.
        expect(
          c.promotionHeader.discountOverrides.single.lineId,
          c.lines.last.id,
        );
        c.restoreInitialDiscount(c.lines.last.id);
        expect(c.payable, payable);
        expect(c.promotionHeader.discountOverrides, isEmpty);
      });

      test('after holding and resuming the basket', () {
        final c = priced();
        final payable = c.payable;
        c.changeInitialDiscount(c.lines.first.id, null);
        final held = (lines: c.inputLines, header: c.promotionHeader);
        c
          ..clear()
          ..replaceAll(held.lines, promotionHeader: held.header);
        final id = c.lines.first.id;
        expect(c.originalInitialDiscount(id)?.formula, '10');
        c.restoreInitialDiscount(id);
        expect(c.payable, payable);
        expect(c.promotionHeader.discountOverrides, isEmpty);
      });
    });

    test('emptying the till forgets the picks and the log', () {
      final c = cart()
        ..setPricing(promos([promo()]))
        ..add(product('a'));
      c.removePromotion('prm_1', '10');
      c.clear();
      expect(c.promotionHeader, const CartPromotionHeader());
    });

    test('a resumed basket brings its promotion header', () {
      const header = CartPromotionHeader(excludedPromotionIds: ['prm_1']);
      final c = cart()..setPricing(promos([promo()]));
      c.replaceAll([
        CartLine(id: 'x', product: product('a'), qty: 1),
      ], promotionHeader: header);
      expect(c.promotionHeader, header);
      expect(c.payable, 10000);
    });

    test('the add-on switched off takes the promotions off at once', () {
      final c = cart()
        ..setPricing(promos([promo()]))
        ..add(product('a'));
      c.setPricing(const PricingSnapshot());
      expect(c.lines.single.promotions, isNull);
      expect(c.payable, 10000);
    });

    // KONTRAK-POS-FLUTTER §12: a held basket's bill, printed from the list without resuming it,
    // shows what the basket would show on the till now.
    group('summarizeBasket', () {
      const grosir = PricingSnapshot(
        priceAdjustments: POSPriceAdjustmentSyncResponse(
          enabled: true,
          generalCategoryId: 'umum',
          priceRows: [
            POSPriceCandidate(
              categoryId: 'grosir',
              adjustmentId: 'adj_1',
              effectiveDate: '2026-12-01',
              productId: 'a',
              price: 8000,
            ),
          ],
        ),
      );

      test('is what the basket comes to once resumed, with its promotions '
          'and its bill discount', () {
        final c = cart()
          ..setPricing(promos([promo(resultType: 'TRANSACTION_DISCOUNT')]));
        final basket = [CartLine(id: 'x', product: product('a'), qty: 2)];
        const discount = BillDiscount(amount: 1000);

        final held = c.summarizeBasket(basket, billDiscount: discount);
        c.replaceAll(basket, billDiscount: discount);

        expect(held.transactionPromotions.single.discountAmount, 2000);
        expect(held.summary.grandTotal, c.payable);
        expect(held.summary.grandTotal, 17000);
        expect(held.lines.length, c.lines.length);
      });

      test('prices for the basket\'s own customer, not the till\'s', () {
        final c = cart()
          ..setPricing(grosir)
          ..add(product('b'))
          ..setCustomer(const PricingCustomer(priceCategoryId: 'grosir'));
        final basket = [CartLine(id: 'x', product: product('a'), qty: 1)];

        final walkIn = c.summarizeBasket(
          basket,
          billDiscount: const BillDiscount(),
        );
        final wholesale = c.summarizeBasket(
          basket,
          billDiscount: const BillDiscount(),
          customer: const PricingCustomer(priceCategoryId: 'grosir'),
        );

        expect(walkIn.summary.grandTotal, 10000);
        expect(wholesale.summary.grandTotal, 8000);
      });

      test('leaves the basket on the till as it was, and tells no one', () {
        final c = cart()
          ..setPricing(promos([promo(isManual: true)]))
          ..add(product('b'));
        var told = 0;
        c.addListener(() => told++);

        final held = c.summarizeBasket(
          [CartLine(id: 'x', product: product('a'), qty: 1)],
          billDiscount: const BillDiscount(percent: 10),
          header: const CartPromotionHeader(manualPromotionIds: ['prm_1']),
        );

        // The hand-picked promotion of the held basket (10%), then 10% of what is left.
        expect(held.summary.grandTotal, 8100);
        expect(told, 0);
        expect(c.lines.single.product.id, 'b');
        expect(c.promotionHeader, const CartPromotionHeader());
        expect(c.payable, 10000);
      });
    });

    // `plan/saluran-penjualan` SPEC §A.9: the cart is priced and promoted on its channel, the one
    // picked, else the outlet's default from the sync.
    group('sales channel', () {
      // Product a: 10.000 everywhere, 12.000 and a 5% starting discount on GoFood. Langsung is
      // the outlet's default.
      const adjustments = POSPriceAdjustmentSyncResponse(
        enabled: true,
        generalCategoryId: 'umum',
        salesCategories: [POSSalesCategoryItem(id: 'umum', name: 'Umum')],
        salesChannels: [
          POSSalesChannelItem(
            id: 'ch_direct',
            name: 'Langsung',
            isSystem: true,
          ),
          POSSalesChannelItem(id: 'ch_gofood', name: 'GoFood'),
        ],
        defaultSalesChannelId: 'ch_direct',
        priceRows: [
          POSPriceCandidate(
            categoryId: 'umum',
            adjustmentId: 'adj_go',
            effectiveDate: '2026-12-01',
            productId: 'a',
            price: 12000,
            salesChannelId: 'ch_gofood',
          ),
        ],
        discountRows: [
          POSPriceCandidate(
            categoryId: 'umum',
            adjustmentId: 'adj_go_disc',
            effectiveDate: '2026-12-01',
            productId: 'a',
            discountFormula: '5',
            salesChannelId: 'ch_gofood',
          ),
        ],
      );
      // A promotion on the whole sale that only GoFood gets.
      final goFoodPromo = promo(
        resultType: 'TRANSACTION_DISCOUNT',
        schedule: openSchedule.copyWith(salesChannelIds: ['ch_gofood']),
      );
      PricingSnapshot withChannels([List<POSPromotionRule>? rules]) =>
          PricingSnapshot(
            promotions: promos(rules ?? [goFoodPromo]).promotions,
            priceAdjustments: adjustments,
          );

      test('starts on the outlet default, with the synced list', () {
        final c = cart()..setPricing(withChannels());

        expect(c.salesChannelId, 'ch_direct');
        expect(c.salesChannelName, '');
        expect(c.salesChannels.map((s) => s.id), ['ch_direct', 'ch_gofood']);
        expect(c.cartPricing?.defaultSalesChannelId, 'ch_direct');
      });

      test('another channel prices the lines, the starting discount and the '
          'promotions again, once', () {
        final c = cart()
          ..setPricing(withChannels())
          ..add(product('a'));
        expect(c.lines.single.unitPrice, 10000);
        expect(c.lines.single.initialDiscount, isNull);
        expect(c.transactionPromotions, isEmpty);
        var told = 0;
        c.addListener(() => told++);

        c.setSalesChannel('ch_gofood');

        expect(told, 1);
        expect(c.salesChannelId, 'ch_gofood');
        expect(c.salesChannelName, 'GoFood');
        expect(c.lines.single.unitPrice, 12000);
        expect(c.lines.single.initialDiscount?.formula, '5');
        expect(c.lines.single.initialDiscount?.label, 'Umum · GoFood');
        expect(c.transactionPromotions.single.promotionId, 'prm_1');

        // The same channel again changes nothing and tells no one.
        c.setSalesChannel('ch_gofood');
        expect(told, 1);

        // Back to the default.
        c.setSalesChannel('');
        expect(c.salesChannelId, 'ch_direct');
        expect(c.lines.single.unitPrice, 10000);
        expect(c.transactionPromotions, isEmpty);
      });

      test('the original starting discount and the offers read the cart\'s '
          'channel', () {
        final c = cart()
          ..setPricing(
            withChannels([
              promo(
                isManual: true,
                schedule: openSchedule.copyWith(salesChannelIds: ['ch_gofood']),
              ),
            ]),
          )
          ..add(product('a'));
        final id = c.lines.single.id;
        expect(c.originalInitialDiscount(id), isNull);
        expect(c.promotionOffers!.lines, isEmpty);

        c.setSalesChannel('ch_gofood');
        c.changeInitialDiscount(id, null);

        expect(c.lines.single.initialDiscount, isNull);
        expect(c.originalInitialDiscount(id)?.formula, '5');
        expect(
          c.promotionOffers!.lines[id]!.single.status,
          PromotionOfferStatus.available,
        );
      });

      test('without customer pricing there is no channel, and a promotion '
          'limited to one does not apply', () {
        final c = cart()
          ..setPricing(promos([goFoodPromo]))
          ..add(product('a'));

        c.setSalesChannel('ch_gofood');

        expect(c.salesChannelId, '');
        expect(c.salesChannelName, '');
        expect(c.salesChannels, isEmpty);
        expect(c.cartPricing, isNull);
        expect(c.transactionPromotions, isEmpty);
        expect(c.payable, 10000);
      });

      test('a sync from before channels prices with the rows for every '
          'channel', () {
        final c = cart()
          ..setPricing(
            const PricingSnapshot(
              priceAdjustments: POSPriceAdjustmentSyncResponse(
                enabled: true,
                generalCategoryId: 'umum',
                priceRows: [
                  POSPriceCandidate(
                    categoryId: 'umum',
                    adjustmentId: 'adj_1',
                    effectiveDate: '2026-12-01',
                    productId: 'a',
                    price: 9000,
                  ),
                ],
              ),
            ),
          )
          ..add(product('a'));

        expect(c.salesChannelId, '');
        expect(c.salesChannels, isEmpty);
        expect(c.lines.single.unitPrice, 9000);
      });

      test('a picked channel the sync no longer names keeps its id and shows '
          'no name', () {
        final c = cart()..setPricing(withChannels());

        c.setSalesChannel('ch_gone');

        expect(c.salesChannelId, 'ch_gone');
        expect(c.salesChannelName, '');
      });

      group('summarizeBasket', () {
        final basket = [CartLine(id: 'x', product: product('a'), qty: 1)];

        test('a held basket is priced on its own channel', () {
          final c = cart()..setPricing(withChannels());

          final held = c.summarizeBasket(
            basket,
            billDiscount: const BillDiscount(),
            salesChannelId: 'ch_gofood',
          );

          expect(held.lines.single.unitPrice, 12000);
          // 12.000 less the 5% starting discount, less GoFood's 10% on the sale.
          expect(held.summary.grandTotal, 10260);
        });

        test('none is the outlet default, not the channel on the till', () {
          final c = cart()
            ..setPricing(withChannels())
            ..setSalesChannel('ch_gofood');

          final held = c.summarizeBasket(
            basket,
            billDiscount: const BillDiscount(),
          );

          expect(held.lines.single.unitPrice, 10000);
          expect(held.summary.grandTotal, 10000);
        });
      });

      group('gridPricing', () {
        test('is null while customer pricing is off', () {
          final c = cart()..setPricing(promos([promo()]));
          expect(c.gridPricing.value, isNull);
        });

        test('carries the day, the synced rows, the customer and the '
            'channel', () {
          const grosir = PricingCustomer(priceCategoryId: 'grosir');
          final c = cart()
            ..setPricing(withChannels())
            ..setCustomer(grosir)
            ..setSalesChannel('ch_gofood');

          final ctx = c.gridPricing.value!;
          expect(ctx.date, '2026-12-09');
          expect(identical(ctx.pricing, c.cartPricing), isTrue);
          expect(ctx.customer?.priceCategoryId, 'grosir');
          expect(ctx.salesChannelId, 'ch_gofood');
          expect(productUnitPrices([product('a'), product('b')], ctx), {
            'a': 12000,
            'b': 10000,
          });
        });

        test('is not renewed by a new line or the next minute; it is by the '
            'customer, the channel, the sync and the next day', () {
          final c = cart()..setPricing(withChannels());
          var told = 0;
          c.gridPricing.addListener(() => told++);

          c
            ..add(product('a'))
            ..setQty(c.lines.single.id, 3);
          now = DateTime(2026, 12, 9, 10, 1);
          c.refreshClock();
          c.setCustomer(const PricingCustomer());
          expect(told, 0);

          c.setCustomer(const PricingCustomer(priceCategoryId: 'grosir'));
          expect(told, 1);

          c.setSalesChannel('ch_gofood');
          expect(told, 2);
          expect(c.gridPricing.value!.salesChannelId, 'ch_gofood');

          c.setPricing(withChannels([promo()]));
          expect(told, 2, reason: 'the rows are the same object');
          c.setPricing(
            PricingSnapshot(
              priceAdjustments: adjustments.copyWith(syncedAt: 'later'),
            ),
          );
          expect(told, 3);
        });

        test('the next day renews it, on an empty till too', () {
          final c = cart()..setPricing(withChannels());
          var told = 0;
          c.gridPricing.addListener(() => told++);

          now = DateTime(2026, 12, 10, 0, 1);
          c.refreshClock();

          expect(told, 1);
          expect(c.gridPricing.value!.date, '2026-12-10');
        });

        test('goes back to null when customer pricing is switched off', () {
          final c = cart()..setPricing(withChannels());

          c.setPricing(promos([promo()]));

          expect(c.gridPricing.value, isNull);
        });
      });
    });
  });

  group('splitting a promoted cart', () {
    test('each part works its promotions out again on its own lines', () {
      final c = CartController(
        analytics: FakeAnalytics(),
        outletId: 'out_1',
        now: () => DateTime(2026, 12, 9, 10),
      );
      addTearDown(c.dispose);
      c.setPricing(
        const PricingSnapshot(
          promotions: POSPromotionSyncResponse(
            enabled: true,
            promotions: [
              POSPromotionRule(
                id: 'prm_1',
                name: 'Dua lebih hemat',
                conditionType: 'ITEM_QTY',
                minQty: 2,
                resultType: 'ITEM_DISCOUNT',
                formula: '10',
                condition: POSPromotionTargets(
                  scope: 'SELECTED',
                  products: ['a'],
                ),
                result: POSPromotionTargets(scope: 'SELECTED', products: ['a']),
                schedule: POSPromotionSchedule(channelPos: true),
              ),
            ],
          ),
        ),
      );
      c.add(product('a'));
      c.add(product('a'));
      expect(c.payable, 18000);

      final plan = c.planPart({c.lines.single.id: 1});
      // One unit alone no longer meets "two or more".
      expect(plan.partTotal, 10000);
      expect(plan.partLines.single.promotions, isNull);
    });

    // Review 16: two of three units picked. The part keeps the "two or more" promotion
    // (18.000, not 20.000), each side carries its own transaction promotion, and a flat bill
    // discount is shared by value.
    test('two of three: the part is repriced, each side has its promotions, the bill shared', () {
      final c = CartController(
        analytics: FakeAnalytics(),
        outletId: 'out_1',
        now: () => DateTime(2026, 12, 9, 10),
      );
      addTearDown(c.dispose);
      const all = POSPromotionTargets(scope: 'ALL');
      const open = POSPromotionSchedule(channelPos: true);
      c.setPricing(
        const PricingSnapshot(
          promotions: POSPromotionSyncResponse(
            enabled: true,
            promotions: [
              // Combines with others: a line holding a promotion that combines with no other is
              // out of the transaction promotion's reach, and this case is about both landing.
              POSPromotionRule(
                id: 'two',
                name: 'Dua lebih hemat',
                isStackable: true,
                conditionType: 'ITEM_QTY',
                minQty: 2,
                resultType: 'ITEM_DISCOUNT',
                formula: '10',
                condition: all,
                result: all,
                schedule: open,
              ),
              POSPromotionRule(
                id: 'sale',
                name: 'Potong 500',
                conditionType: 'ITEM_QTY',
                minQty: 1,
                resultType: 'TRANSACTION_DISCOUNT',
                formula: '#500',
                condition: all,
                result: all,
                schedule: open,
              ),
            ],
          ),
        ),
      );
      for (var i = 0; i < 3; i++) {
        c.add(product('a'));
      }
      c.setBillDiscount(const BillDiscount(amount: 3000));

      final plan = c.planPart({c.lines.single.id: 2});

      expect(plan, isA<PromotionSplitPlan>());
      final split = plan as PromotionSplitPlan;
      expect(split.partLines.single.qty, 2);
      expect(split.partLines.single.promotions?.single.promotionId, 'two');
      // 2 x 10.000 less 10%, less the 500 on the sale.
      expect(split.partBase, 17500);
      expect(split.partTransactionPromotions.single.discountAmount, 500);
      expect(split.remainingLines.single.promotions, isNull);
      expect(split.remainingTransactionPromotions.single.promotionId, 'sale');
      expect(split.remainingTransactionPromotions.single.discountAmount, 500);
      // 3.000 shared by value: 17.500 of the 26.500 the whole cart comes to.
      expect(split.partDiscountAmount, 1981);
      expect(split.partDiscount, const BillDiscount(amount: 1981));
      expect(split.remainingDiscount, const BillDiscount(amount: 1019));
    });

    test('a cart without prices or promotions splits as before', () {
      final c = CartController(analytics: FakeAnalytics())
        ..add(product('a'))
        ..add(product('b'));
      final plan = c.planPart({c.lines.first.id: 1});
      expect(plan, isNot(isA<PromotionSplitPlan>()));
      expect(plan.partTotal, 10000);
    });
  });

  // What the cashier entered on a line (a starting discount changed or removed, their own step)
  // is the basket's state; an exclusive promotion only keeps it off what is shown and posted.
  group('what the cashier entered outlives an exclusive promotion', () {
    // Three or more of product a: 20% off, and no other discount on the line.
    const snapshot = PricingSnapshot(
      priceAdjustments: POSPriceAdjustmentSyncResponse(
        enabled: true,
        generalCategoryId: 'umum',
      ),
      promotions: POSPromotionSyncResponse(
        enabled: true,
        promotions: [
          POSPromotionRule(
            id: 'excl',
            name: 'Tiga lebih hemat',
            conditionType: 'ITEM_QTY',
            minQty: 3,
            resultType: 'ITEM_DISCOUNT',
            formula: '20',
            allowOtherDiscounts: false,
            condition: POSPromotionTargets(scope: 'SELECTED', products: ['a']),
            result: POSPromotionTargets(scope: 'SELECTED', products: ['a']),
            schedule: POSPromotionSchedule(channelPos: true),
          ),
        ],
      ),
    );
    final productA = product('a').copyWith(defaultDiscountFormula: '10');
    final productB = product('b').copyWith(defaultDiscountFormula: '5');

    CartController cart() {
      final c = CartController(
        analytics: FakeAnalytics(),
        outletId: 'out_1',
        now: () => DateTime(2026, 12, 9, 10),
      )..setPricing(snapshot);
      addTearDown(c.dispose);
      return c;
    }

    test('a starting discount removed on line A stays removed after another '
        'line changes it while A is held by the promotion', () {
      final c = cart()
        ..add(productA)
        ..add(productB);
      final aId = c.lines.first.id;
      final bId = c.lines.last.id;
      c
        ..changeInitialDiscount(aId, null)
        ..setLineDiscount(aId, const CartDiscountPercent(5))
        ..setQty(aId, 3);
      expect(c.lines.first.excludesHeaderDiscount, isTrue);
      expect(c.lines.first.initialDiscount, isNull);
      expect(c.lines.first.discountPercent, isNull);

      c
        ..changeInitialDiscount(bId, '7')
        ..setQty(aId, 1);

      final a = c.lines.first;
      expect(a.promotions, isNull);
      expect(a.initialDiscount, isNull);
      expect(a.initialDiscountOverridden, isTrue);
      expect(a.discountPercent, 5);
      expect(c.lines.last.initialDiscount?.formula, '7');
      expect(
        c.promotionHeader.discountOverrides.map(
          (o) => (o.kind, o.lineId, o.before, o.after),
        ),
        [
          (POSDiscountOverrideKind.initialDiscount, aId, '10', null),
          (POSDiscountOverrideKind.initialDiscount, bId, '5', '7'),
        ],
      );
      // 10.000 less 5% and 10.000 less 7%.
      expect(c.payable, 9500 + 9300);
    });

    test(
      'what the basket is stored with keeps it, and what is shown does not',
      () {
        final c = cart()..add(productA);
        final aId = c.lines.single.id;
        c
          ..changeInitialDiscount(aId, null)
          ..setLineDiscount(aId, const CartDiscountAmount(1000))
          ..setQty(aId, 3);

        expect(c.lines.single.discountAmount, isNull);
        final stored = c.inputLines.single;
        expect(stored.discountAmount, 1000);
        expect(stored.initialDiscountOverridden, isTrue);
        expect(stored.initialDiscount, isNull);
        expect(stored.promotions?.single.promotionId, 'excl');
      },
    );

    test('a split bill prices the part from what was entered, and the rest '
        'keeps it on the till', () {
      final c = cart()..add(productA);
      final aId = c.lines.single.id;
      c
        ..changeInitialDiscount(aId, null)
        ..setLineDiscount(aId, const CartDiscountPercent(5))
        ..setQty(aId, 4);

      final plan = c.planPart({aId: 1});
      // One unit alone is not held by the promotion: the removed starting discount stays removed
      // and the cashier's 5% applies.
      final part = plan.partLines.single;
      expect(part.promotions, isNull);
      expect(part.initialDiscount, isNull);
      expect(part.discountPercent, 5);
      expect(plan.partTotal, 9500);

      c
        ..applyPaidPart(plan)
        ..setQty(aId, 2);
      final rest = c.lines.single;
      expect(rest.promotions, isNull);
      expect(rest.initialDiscount, isNull);
      expect(rest.discountPercent, 5);
    });
  });

  // `plan/nomor-seri` §5.2: the cart side of numbers. The rules are `pn_pos`'s, tested there;
  // here that the controller calls them on what the cashier entered.
  group('serial numbers', () {
    Product numbered(String id, SerialTracking tracking) => Product(
      id: id,
      name: 'Produk $id',
      unitId: 'unit_1',
      sellPrice: 10000,
      serialTracking: tracking,
    );

    POSSerialNumber lot(String number, num quantity, String? expiry) =>
        POSSerialNumber(
          serialNumberId: 'sn_$number',
          productId: 'obat',
          number: number,
          kind: SerialTracking.batch,
          quantity: quantity,
          expiryDate: expiry,
        );

    ({CartController cart, List<List<SerialAutofillShort>> shorts}) rig({
      List<POSSerialNumber> numbers = const [],
      List<TakenSerial> taken = const [],
    }) {
      final shorts = <List<SerialAutofillShort>>[];
      final cart = CartController(analytics: FakeAnalytics())
        ..serialSource = CartSerialSource(
          numbers: () => numbers,
          taken: () => taken,
          today: () => '2026-12-12',
          onShort: shorts.add,
        );
      return (cart: cart, shorts: shorts);
    }

    test('a production-number line takes its lots as it grows, nearest expiry '
        'first', () {
      final r = rig(
        numbers: [
          lot('LOT-LATE', 5, '2027-06-30'),
          lot('LOT-SOON', 1, '2027-01-31'),
        ],
      );
      r.cart
        ..add(numbered('obat', SerialTracking.batch))
        ..add(numbered('obat', SerialTracking.batch));

      final serials = r.cart.lines.single.serials!;
      expect(serials.map((s) => (s.number, s.quantity)), [
        ('LOT-SOON', 1),
        ('LOT-LATE', 1),
      ]);
      expect(r.shorts, isEmpty);
    });

    test('a lot the held baskets keep is not handed out again', () {
      final r = rig(
        numbers: [lot('LOT-1', 2, null)],
        taken: [
          const TakenSerial(productId: 'obat', number: 'LOT-1', quantity: 2),
        ],
      );
      r.cart.add(numbered('obat', SerialTracking.batch));

      expect(r.cart.lines.single.serials ?? const [], isEmpty);
      expect(r.shorts.single.single.filled, 0);
    });

    test('the stepper fills too, and says when the lots ran short', () {
      final r = rig(numbers: [lot('LOT-1', 2, null)]);
      r.cart.add(numbered('obat', SerialTracking.batch));
      r.cart.setQty(r.cart.lines.single.id, 3);

      expect(serialsFilled(r.cart.lines.single.serials), 2);
      expect(r.shorts.last.single.filled, 2);
    });

    test('nothing is filled while the add-on is off', () {
      final cart = CartController(analytics: FakeAnalytics())
        ..add(numbered('obat', SerialTracking.batch));

      expect(cart.lines.single.serials, isNull);
    });

    test('an IMEI goes on its line, and the same IMEI twice is refused', () {
      final r = rig();
      final hp = numbered('hp', SerialTracking.unique);

      final first = r.cart.addSerial(hp, const CartSerial(number: 'IMEI-1'));
      expect(first, isA<AddSerialOk>());
      expect(r.cart.lines.single.serials!.single.number, 'IMEI-1');

      final again = r.cart.addSerial(hp, const CartSerial(number: 'imei-1 '));
      expect(again, isA<AddSerialFailed>());
      expect(r.cart.lines.single.qty, 1);
    });

    test('an IMEI another basket holds is refused', () {
      final r = rig();
      final result = r.cart.addSerial(
        numbered('hp', SerialTracking.unique),
        const CartSerial(number: 'IMEI-1'),
        taken: const [
          TakenSerial(productId: 'hp', number: 'IMEI-1', quantity: 1),
        ],
      );

      expect(
        result,
        isA<AddSerialFailed>().having(
          (f) => f.where,
          'where',
          SerialHeldWhere.held,
        ),
      );
      expect(r.cart.lines, isEmpty);
    });

    test('removing an IMEI in the dialog takes its unit with it', () {
      final r = rig();
      final hp = numbered('hp', SerialTracking.unique);
      r.cart
        ..addSerial(hp, const CartSerial(number: 'IMEI-1'))
        ..addSerial(hp, const CartSerial(number: 'IMEI-2'));
      final id = r.cart.lines.single.id;

      r.cart.setLineSerials(id, const [CartSerial(number: 'IMEI-2')]);

      expect(r.cart.lines.single.qty, 1);
      expect(r.cart.lines.single.serials!.single.number, 'IMEI-2');
    });

    test(
      'a bundle rung up with its recipe carries its numbered components, and '
      'their numbers are kept per component',
      () {
        final r = rig();
        const component = BundleSerialComponent(
          productId: 'hp',
          name: 'HP',
          tracking: SerialTracking.unique,
          perUnit: 1,
        );
        r.cart.add(
          Product(
            id: 'paket',
            name: 'Paket',
            unitId: 'unit_1',
            sellPrice: 10000,
            type: ProductType.bundle,
          ),
          bundleComponents: const [component],
        );
        final id = r.cart.lines.single.id;
        expect(r.cart.lines.single.bundleComponents, [component]);

        r.cart.setComponentSerials(id, 'hp', const [CartSerial(number: 'X1')]);

        expect(
          r.cart.lines.single.componentSerials!['hp']!.single.number,
          'X1',
        );
      },
    );

    test('a part of a split bill takes the IMEI the cashier ticked', () {
      final r = rig();
      final hp = numbered('hp', SerialTracking.unique);
      r.cart
        ..addSerial(hp, const CartSerial(number: 'IMEI-1'))
        ..addSerial(hp, const CartSerial(number: 'IMEI-2'));
      final id = r.cart.lines.single.id;

      final plan = r.cart.planPart(
        {id: 1},
        {
          id: const SerialPick(numbers: ['IMEI-1']),
        },
      );

      expect(plan.partLines.single.serials!.single.number, 'IMEI-1');
      expect(plan.remainingLines.single.serials!.single.number, 'IMEI-2');
    });
  });

  group('the charges of a visit', () {
    CartLine charge(String id, {num qty = 1, String item = 'item_a'}) =>
        CartLine(
          id: 'fresh_$id',
          product: product('p_$id'),
          qty: qty,
          charge: CartCharge(id: id, itemId: item),
        );
    CartController withCharges(List<CartLine> lines) =>
        CartController(analytics: FakeAnalytics())
          ..placeVisitCharges('item_a', lines);
    List<String?> charges(CartController cart) => [
      for (final l in cart.lines) l.charge?.id,
    ];

    test(
      'keep the quantity the worker wrote, and a tap opens its own line',
      () {
        final cart = withCharges([charge('c1', qty: 1.5)])
          ..add(product('p_c1'));

        expect([for (final l in cart.lines) l.qty], [1.5, 1]);
        expect(charges(cart), ['c1', null]);
      },
    );

    test('picked again are refreshed, the other lines and their discount '
        'untouched', () {
      final cart = withCharges([charge('c1'), charge('c2')])..add(product('x'));
      cart.setLineDiscount(cart.lines.first.id, const CartDiscountPercent(10));

      cart.placeVisitCharges('item_a', [charge('c1', qty: 2), charge('c3')]);

      expect(charges(cart), ['c1', null, 'c3']);
      expect(cart.lines.first.qty, 2);
      expect(cart.lines.first.discountPercent, 10);
    });

    test('a removed one is named for the checkout, and undo takes that '
        'back', () {
      final cart = withCharges([charge('c1'), charge('c2')]);

      cart.remove(cart.lines.first.id);
      expect(cart.removedChargeIds, ['c1']);

      cart.undoRemove();
      expect(charges(cart), ['c1', 'c2']);
      expect(cart.removedChargeIds, isEmpty);
    });

    test('undo never folds a charge with a line rung up meanwhile', () {
      final cart = withCharges([charge('c1', qty: 2)]);
      cart
        ..remove(cart.lines.single.id)
        ..add(product('p_c1'))
        ..undoRemove();

      expect(
        [for (final l in cart.lines) (l.qty, l.charge?.id)],
        [(2, 'c1'), (1, null)],
      );

      // Nor an ordinary line with the charge of the same product.
      final other = CartController(analytics: FakeAnalytics())
        ..add(product('p_c1'));
      other
        ..remove(other.lines.single.id)
        ..placeVisitCharges('item_b', [charge('c1', qty: 2, item: 'item_b')])
        ..undoRemove();
      expect(charges(other), ['c1']);
    });

    test('emptying the cart and releasing the visit delete nothing', () {
      final cart = withCharges([charge('c1'), charge('c2')]);
      cart.remove(cart.lines.first.id);
      cart.clear();
      expect(cart.removedChargeIds, isEmpty);

      final other = withCharges([charge('c1'), charge('c2')])
        ..add(product('x'));
      other.remove(other.lines.first.id);
      expect(other.releaseVisitCharges('item_a'), isTrue);
      expect(charges(other), [null]);
      other.forgetRemovedCharges();
      expect(other.removedChargeIds, isEmpty);
      expect(other.releaseVisitCharges('item_a'), isFalse);
      // The undo of a line that belonged to the released visit is gone with it.
      expect(other.canUndoRemove, isFalse);
    });

    test('the paid part of a split bill takes the removals with it', () {
      final cart = withCharges([charge('c1'), charge('c2'), charge('c3')]);
      cart.remove(cart.lines.first.id);
      cart.applyPaidPart(cart.planPart({cart.lines.first.id: 1}));

      expect(charges(cart), ['c3']);
      expect(cart.removedChargeIds, isEmpty);
    });

    test('one charge is one part, whatever its quantity', () {
      final cart = withCharges([charge('c1', qty: 3)]);
      expect(cart.canSplit, isFalse);
      cart.placeVisitCharges('item_a', [charge('c1', qty: 0.5), charge('c2')]);
      expect(cart.canSplit, isTrue);
    });

    test('are priced for the customer, and their lots are filled in', () {
      final cart = CartController(analytics: FakeAnalytics())
        ..serialSource = CartSerialSource(
          numbers: () => const [
            POSSerialNumber(
              serialNumberId: 'sn1',
              productId: 'lot',
              number: 'LOT-1',
              quantity: 9,
            ),
          ],
          taken: () => const [],
          today: () => '2026-12-25',
        );
      cart.placeVisitCharges('item_a', [
        CartLine(
          id: 'l',
          product: product('lot')
              .copyWith(serialTracking: SerialTracking.batch),
          qty: 1.5,
          charge: const CartCharge(id: 'c1', itemId: 'item_a'),
        ),
      ]);

      expect(cart.lines.single.serials?.single.number, 'LOT-1');
      expect(cart.lines.single.serials?.single.quantity, 1.5);
    });
  });

  group('a product sold in more than one unit', () {
    const box = CartUnit(unitId: 'dus', factor: 40);
    const pack = CartUnit(unitId: 'pak', factor: 10);
    final noodles = product('mi', price: 3000).copyWith(
      units: const [
        ProductOtherUnit(unitId: 'dus', quantity: 40, sellPrice: 110000),
        ProductOtherUnit(unitId: 'pak', quantity: 10),
      ],
    );
    Product boxOf(num content) => noodles.copyWith(
      units: [
        ProductOtherUnit(unitId: 'dus', quantity: content, sellPrice: 110000),
      ],
    );
    CartController empty() => CartController(analytics: FakeAnalytics());

    test('each unit is a row of its own, and the same unit joins its row', () {
      final cart = empty()
        ..add(noodles)
        ..add(noodles, unit: box)
        ..add(noodles, unit: box);

      expect(
        [for (final l in cart.lines) (l.unitId, l.qty)],
        [(null, 1), ('dus', 2)],
      );
      expect(cart.totals.grandTotal, 3000 + 2 * 110000);
    });

    test('a menu rung up in a unit keeps it, and its add-ons do not', () {
      final cart = empty();
      final id = cart.addMenu(
        noodles.copyWith(id: pizza.id),
        picks(eggs: 1),
        unit: box,
      );

      expect(cart.lines.first.id, id);
      expect(cart.lines.first.unitId, 'dus');
      expect(cart.lines.last.addon, isNotNull);
      expect(cart.lines.last.unitId, isNull);
    });

    test('the unit of a line changes, with its price', () {
      final cart = empty()..add(noodles);
      final id = cart.lines.single.id;

      cart.setUnit(id, pack);
      expect(cart.lines.single.unitId, 'pak');
      expect(cart.totals.grandTotal, 30000);

      cart.setUnit(id, const CartUnit(unitId: 'unit_1', factor: 1));
      expect(cart.lines.single.unitId, isNull);
      expect(cart.totals.grandTotal, 3000);
    });

    test('an unknown line changes nothing and tells nobody', () {
      final cart = empty()..add(noodles);
      var told = 0;
      cart
        ..addListener(() => told++)
        ..setUnit('gone', box)
        ..takeChargeContent('gone')
        ..refreshUnits(const []);

      expect(told, 0);
      expect(cart.lines.single.unitId, isNull);
    });

    test('a line put in a bigger unit takes lots for all it holds', () {
      final lots = noodles.copyWith(serialTracking: SerialTracking.batch);
      final cart = empty()
        ..serialSource = CartSerialSource(
          numbers: () => const [
            POSSerialNumber(
              serialNumberId: 'sn1',
              productId: 'mi',
              number: 'LOT-1',
              quantity: 100,
            ),
          ],
          taken: () => const [],
          today: () => '2026-12-31',
        )
        ..add(lots);
      expect(cart.lines.single.serials?.single.quantity, 1);

      cart.setUnit(cart.lines.single.id, box);

      expect(cart.lines.single.qty, 1);
      expect(cart.lines.single.serials?.single.quantity, 40);
    });

    test('the price of a unit is what the line would cost in it, and asking '
        'changes nothing', () {
      final cart = empty()
        ..setPricing(
          const PricingSnapshot(
            priceAdjustments: POSPriceAdjustmentSyncResponse(
              enabled: true,
              generalCategoryId: 'umum',
              priceRows: [
                POSPriceCandidate(
                  adjustmentId: 'pa',
                  categoryId: 'umum',
                  productId: 'mi',
                  unitId: 'dus',
                  price: 99000,
                  effectiveDate: '2026-01-01',
                ),
              ],
            ),
          ),
        )
        ..add(noodles);
      final line = cart.lines.single;
      var told = 0;
      cart.addListener(() => told++);

      expect(cart.priceOf(line, box), 99000);
      expect(cart.priceOf(line, pack), 30000);
      expect(
        cart.priceOf(line, const CartUnit(unitId: 'unit_1', factor: 1)),
        3000,
      );
      expect(cart.lines.single, line);
      expect(told, 0);
    });

    test('new contents show on the line, which keeps what it was sold as', () {
      final cart = empty()..add(noodles, unit: box);
      final id = cart.lines.single.id;

      cart.refreshUnits([boxOf(48)]);

      expect(lineUnit(cart.lines.single).factor, 40);
      expect(staleLineUnit(cart.lines.single), const StaleLineUnit.content(48));
      cart.setUnit(id, const CartUnit(unitId: 'dus', factor: 48));
      expect(staleLineUnit(cart.lines.single), isNull);
      expect(lineBaseQty(cart.lines.single), 48);
    });

    test('a removed line comes back with the contents read meanwhile', () {
      final cart = empty()..add(noodles, unit: box);
      cart
        ..remove(cart.lines.single.id)
        ..refreshUnits([boxOf(48)])
        ..undoRemove();

      expect(staleLineUnit(cart.lines.single), const StaleLineUnit.content(48));
    });

    test('undo joins the row of the same unit only', () {
      final cart = empty()..add(noodles, unit: box);
      cart
        ..remove(cart.lines.single.id)
        ..add(noodles)
        ..undoRemove();

      expect(
        {for (final l in cart.lines) (l.unitId, l.qty)},
        {(null, 1), ('dus', 1)},
      );

      cart
        ..remove(cart.lines.firstWhere((l) => l.unitId == 'dus').id)
        ..add(noodles, unit: box)
        ..undoRemove();
      expect(cart.lines.firstWhere((l) => l.unitId == 'dus').qty, 2);
      expect(cart.lines, hasLength(2));
    });

    test('a charge takes the content of now and nothing else does', () {
      final charge = CartLine(
        id: 'l',
        product: boxOf(48),
        qty: 1,
        unitId: 'dus',
        unitFactor: 40,
        charge: const CartCharge(id: 'c1', itemId: 'item_a'),
      );
      final cart = empty()..placeVisitCharges('item_a', [charge]);
      final id = cart.lines.single.id;

      cart.takeChargeContent(id);

      expect(lineBaseQty(cart.lines.single), 48);
      expect(cart.lines.single.charge?.id, 'c1');
    });
  });
}
