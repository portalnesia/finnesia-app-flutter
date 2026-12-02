/*
 * Copyright (c) Portalnesia - All Rights Reserved
 * Unauthorized copying of this file, via any medium is strictly prohibited
 * Proprietary and confidential
 * Written by Putu Aditya <aditya@portalnesia.com>
 */

import 'package:flutter_test/flutter_test.dart';
import 'package:pn_pos/src/pos_cart.dart';
import 'package:pn_pos/src/pos_split.dart';
import 'package:pn_types/src/native/analytics_fake.dart';
import 'package:pn_types/src/pos.dart';
import 'package:pn_types/src/product.dart';
import 'package:pos/till/cart_controller.dart';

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

    test('a flat bill discount is clamped to the lines it is asked about', () {
      final cart = CartController(analytics: FakeAnalytics())
        ..add(product('a', price: 3000))
        ..add(product('b', price: 10000))
        ..setBillDiscount(const BillDiscount(amount: 5000));

      expect(cart.resolvedBillDiscountFor([cart.lines.first]).amount, 3000);
      expect(cart.resolvedBillDiscountFor(cart.lines.toList()).amount, 5000);
    });
  });
}
