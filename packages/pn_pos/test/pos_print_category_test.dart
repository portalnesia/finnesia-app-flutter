/*
 * Copyright (c) Portalnesia - All Rights Reserved
 * Unauthorized copying of this file, via any medium is strictly prohibited
 * Proprietary and confidential
 * Written by Putu Aditya <aditya@portalnesia.com>
 */

import 'package:pn_pos/src/pos_cart.dart';
import 'package:pn_pos/src/pos_print_category.dart';
import 'package:pn_pos/src/pos_receipt.dart';
import 'package:pn_types/src/category.dart';
import 'package:pn_types/src/pos.dart';
import 'package:pn_types/src/product.dart';
import 'package:test/test.dart';

import 'mie_cart.dart';
import 'pizza_cart.dart';

// Oracle port of `finnesia-monorepo/apps/web/src/lib/pos-print-category.test.ts`.
// Inputs and expectations are copied unchanged; only the syntax changed
// (describe/it -> group/test, toEqual -> equals). 9 cases.

const makanan = Category(id: 'cat_makanan', name: 'Makanan');
final nasiGoreng = Category(
  id: 'cat_nasgor',
  name: 'Nasi Goreng',
  parentId: 'cat_makanan',
  parent: makanan,
);
const minuman = Category(id: 'cat_minuman', name: 'Minuman');

Product product(String id, String name, [Category? category]) => Product(
      id: id,
      name: name,
      unitId: 'u1',
      category: category,
    );

void main() {
  group('topLevelCategory', () {
    test('returns null for no category', () {
      expect(topLevelCategory(null), isNull);
    });

    test('returns the category itself when it has no parent', () {
      expect(
        topLevelCategory(makanan),
        equals((key: 'cat_makanan', name: 'Makanan')),
      );
    });

    test('rolls a sub-category up to its parent', () {
      expect(
        topLevelCategory(nasiGoreng),
        equals((key: 'cat_makanan', name: 'Makanan')),
      );
    });
  });

  group('cartLinesWithCategory', () {
    test('maps a live cart line to its top-level category', () {
      final lines = [
        CartLine(
            id: 'l1',
            product: product('p1', 'Nasi Goreng Spesial', nasiGoreng),
            qty: 2),
      ];
      expect(
        cartLinesWithCategory(lines, 'Tanpa Kategori'),
        equals([
          (
            id: 'l1',
            name: 'Nasi Goreng Spesial',
            quantity: 2,
            unit: null,
            categoryKey: 'cat_makanan',
            categoryName: 'Makanan',
            note: null,
          ),
        ]),
      );
    });

    test(
        'falls back to the uncategorized label when the product has no category',
        () {
      final lines = [
        CartLine(id: 'l1', product: product('p1', 'Es Batu'), qty: 1)
      ];
      final line = cartLinesWithCategory(lines, 'Tanpa Kategori')[0];
      expect(line.categoryKey, equals('__none__'));
      expect(line.categoryName, equals('Tanpa Kategori'));
    });
  });

  group('receiptLinesWithCategory', () {
    test('maps a posted sale line to its top-level category', () {
      final lines = receiptLinesWithCategory(
        invoiceItems: InvoiceItems.plain([
          (
            id: 'it1',
            productName: 'Es Teh',
            description: null,
            quantity: 3,
            price: 10000,
            discountPercent: null,
            discountAmount: null,
            lineSubtotal: 30000,
            lineTotal: 30000,
            category: minuman,
            note: null,
            discountFormula: null,
            manualDiscountFormula: null,
            promotions: null,
            initialDiscountFormula: null,
            initialDiscountSource: null,
            initialDiscountLabel: null,
            serials: null,
            soldUnit: null,
          ),
        ]),
        fallbackName: 'Produk',
        uncategorizedLabel: 'Tanpa Kategori',
      );
      expect(
        lines,
        equals([
          (
            id: 'it1',
            name: 'Es Teh',
            quantity: 3,
            unit: null,
            categoryKey: 'cat_minuman',
            categoryName: 'Minuman',
            note: null,
          ),
        ]),
      );
    });

    test('has nothing to print when the sale has no invoice items', () {
      expect(
        receiptLinesWithCategory(
          invoiceItems: null,
          fallbackName: 'Produk',
          uncategorizedLabel: 'Tanpa Kategori',
        ),
        isEmpty,
      );
    });
  });

  group('groupByCategory', () {
    test('groups in first-seen order, not alphabetically', () {
      final groups = groupByCategory(TicketLines.plain(const [
        (
          id: 'l1',
          name: 'Es Teh',
          quantity: 1,
          unit: null,
          categoryKey: 'cat_minuman',
          categoryName: 'Minuman',
          note: null,
        ),
        (
          id: 'l2',
          name: 'Nasi Goreng',
          quantity: 1,
          unit: null,
          categoryKey: 'cat_makanan',
          categoryName: 'Makanan',
          note: null,
        ),
        (
          id: 'l3',
          name: 'Es Jeruk',
          quantity: 1,
          unit: null,
          categoryKey: 'cat_minuman',
          categoryName: 'Minuman',
          note: null,
        ),
      ]));
      expect(
          groups.map((g) => g.name).toList(), equals(['Minuman', 'Makanan']));
      expect(groups[0].lines, hasLength(2));
      expect(groups[1].lines, hasLength(1));
    });

    test('returns nothing for an empty ticket', () {
      expect(groupByCategory(TicketLines.plain(const [])), isEmpty);
    });
  });

  // KONTRAK-TAHAP1 K7: the same tickets from the cart, a queued sale and a posted one.
  group('add-ons on kitchen lines', () {
    List<Object?> told(TicketLines lines) => [
          for (final g in groupByCategory(lines))
            for (final l in g.lines)
              (
                g.name,
                l.name,
                l.quantity,
                [
                  for (final c in g.lines.extrasOf(l).choices)
                    (c.name, c.quantity),
                ].toString(),
                g.lines.extrasOf(l).children.toString(),
                g.lines.extrasOf(l).forMenu,
              ),
        ];
    TicketLines fromSale(List<SalesInvoiceItem> items) =>
        receiptLinesWithCategory(
          invoiceItems: invoiceItemsOf(items),
          fallbackName: 'Produk',
          uncategorizedLabel: 'Tanpa Kategori',
        );
    final sale = pizzas.map(cartReceiptItem).toList();
    const pizza = 'Margherita Pizza';
    const expected = [
      (
        'Makanan',
        pizza,
        2,
        '[(Tidak pedas, 1), (Es batu, 2)]',
        '[(name: Telur, quantity: 2)]',
        null,
      ),
      ('Makanan', pizza, 1, '[]', '[]', null),
      ('Makanan', pizza, 1, '[]', '[(name: Keju, quantity: 1)]', null),
      ('Makanan', pizza, 1, '[]', '[]', null),
      ('Minuman', 'Es Teh', 2, '[]', '[]', pizza),
    ];

    test('from the cart: under the menu, or once on their own ticket', () {
      expect(told(cartLinesWithCategory(pizzas, 'Tanpa Kategori')), expected);
    });

    test('from a sale: the same', () {
      expect(told(fromSale(sale)), expected);
    });

    test('from a sale whose lines come in another order: line_order decides',
        () {
      final numbered = [
        for (final (i, item) in sale.indexed) item.copyWith(lineOrder: i + 1),
      ];
      expect(told(fromSale(numbered.reversed.toList())), expected);
    });

    test(
        'an add-on on its own ticket without a category stays with a menu '
        'without one', () {
      CartLine bare(CartLine l) =>
          l.copyWith(product: l.product.copyWith(category: null));
      expect(
        told(cartLinesWithCategory(
          [bare(pizzas[2]), bare(pizzas[3])],
          'Tanpa Kategori',
        )),
        [
          (
            'Tanpa Kategori',
            pizza,
            1,
            '[]',
            '[(name: Es Teh, quantity: 2)]',
            null,
          ),
        ],
      );
    });

    test('a sale that does not say the ticket prints it with the menu', () {
      final old = [
        for (final item in sale) item.copyWith(addonTicketMode: null),
      ];
      expect(
          told(fromSale(old)).map((r) =>
              (r! as (Object?, Object?, Object?, Object?, Object?, Object?))
                  .$1),
          everyElement('Makanan'));
    });

    test('an add-on whose menu is gone is a line like any other', () {
      const orphans = [
        ('Makanan', 'Telur', 2, '[]', '[]', null),
        ('Minuman', 'Es Teh', 2, '[]', '[]', null),
      ];
      expect(
        told(cartLinesWithCategory([pizzas[1], pizzas[3]], '-')),
        orphans,
      );
      expect(told(fromSale([sale[1], sale[3]])), orphans);
    });

    // A copy made with `map` or `toList` lost which add-on belongs to which menu, so nothing on the
    // way to the printer may accept one.
    test('a plain list is not taken for a sale or a ticket', () {
      expect(
        groupByCategory,
        isNot(isA<List<CategoryGroup> Function(List<PrintableLine>)>()),
      );
      expect(
        posReceiptLines,
        isNot(isA<
            List<ReceiptLine> Function({
              required List<InvoiceItem>? invoiceItems,
              required String fallbackName,
            })>()),
      );
      expect(
        receiptLinesWithCategory,
        isNot(isA<
            TicketLines Function({
              required List<InvoiceItem>? invoiceItems,
              required String fallbackName,
              required String uncategorizedLabel,
            })>()),
      );
    });

    test('lines without add-ons are the plain lines', () {
      final plain = cartLinesWithCategory([pizzas[6]], '-');
      expect(
        plain.extrasOf(plain.single),
        TicketLines.plain([plain.single]).extrasOf(plain.single),
      );
    });
  });

  group('notes on kitchen lines', () {
    test('carries the note from a live cart line', () {
      final lines = [
        CartLine(
          id: 'l1',
          product: product('p1', 'Nasi Goreng', nasiGoreng),
          qty: 1,
          note: 'tidak pedas',
        ),
      ];
      expect(cartLinesWithCategory(lines, 'Tanpa Kategori')[0].note,
          equals('tidak pedas'));
    });

    test('carries the note from a paid sale line, and drops a blank one', () {
      InvoiceItem item(String id, Category cat, String? note) => (
            id: id,
            productName: 'x',
            description: null,
            quantity: 1,
            price: 1,
            discountPercent: null,
            discountAmount: null,
            lineSubtotal: 1,
            lineTotal: 1,
            category: cat,
            note: note,
            discountFormula: null,
            manualDiscountFormula: null,
            promotions: null,
            initialDiscountFormula: null,
            initialDiscountSource: null,
            initialDiscountLabel: null,
            serials: null,
            soldUnit: null,
          );
      final lines = receiptLinesWithCategory(
        invoiceItems: InvoiceItems.plain(
            [item('i1', nasiGoreng, 'tanpa es'), item('i2', minuman, null)]),
        fallbackName: 'Barang',
        uncategorizedLabel: 'Tanpa Kategori',
      );
      expect(lines[0].note, equals('tanpa es'));
      expect(lines[1].note, isNull);
    });
  });

  group('units on kitchen lines', () {
    test(
        'names another unit from the cart and from the sale, and leaves the own '
        'one out', () {
      const lines = [mieLine, dusLine];
      expect(
        [for (final l in cartLinesWithCategory(lines, 'x')) l.unit],
        [null, 'Dus'],
      );
      final sold = receiptLinesWithCategory(
        invoiceItems: invoiceItemsOf(lines.map(cartReceiptItem)),
        fallbackName: 'Barang',
        uncategorizedLabel: 'x',
      );
      expect([for (final l in sold) l.unit], [null, 'Dus']);
      expect([for (final l in sold) l.quantity], [3, 2]);
    });
  });
}
