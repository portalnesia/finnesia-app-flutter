/*
 * Copyright (c) Portalnesia - All Rights Reserved
 * Unauthorized copying of this file, via any medium is strictly prohibited
 * Proprietary and confidential
 * Written by Putu Aditya <aditya@portalnesia.com>
 */

import 'package:pn_pos/src/pos_catalog.dart';
import 'package:pn_types/src/addon.dart';
import 'package:pn_types/src/product.dart';
import 'package:test/test.dart';

// The `searchCatalog` cases of `finnesia-monorepo/apps/web/src/lib/pos-catalog-store.test.ts`.
void main() {
  const coffee = VariantGroupRef(id: 'g', name: 'Kopi');
  Product product(
    String id, {
    String? name,
    String? sku,
    String? categoryId,
    VariantGroupRef? group,
    int? sort,
    List<ProductBarcode>? barcodes,
  }) =>
      Product(
        id: id,
        name: name ?? id,
        sku: sku,
        unitId: 'bks',
        sellPrice: 1000,
        categoryId: categoryId,
        variantGroup: group,
        variantSort: sort,
        barcodes: barcodes,
      );

  final products = [
    product('teh', name: 'Teh Botol', sku: 'TB-1', categoryId: 'min'),
    product(
      'large',
      name: 'Kopi Large',
      group: coffee,
      sort: 2,
      categoryId: 'min',
    ),
    product(
      'small',
      name: 'Kopi Small',
      group: coffee,
      sort: 1,
      categoryId: 'min',
    ),
    product(
      'mie',
      name: 'Mie',
      categoryId: 'mkn',
      barcodes: const [ProductBarcode(unitId: 'dus', barcode: '899123')],
    ),
  ];
  List<String> names(String search, {String? categoryId}) => [
        for (final p
            in searchCatalog(products, search: search, categoryId: categoryId))
          p.name,
      ];

  group('searchCatalog', () {
    test('finds by name, SKU and barcode, in order of name', () {
      expect(names(''), ['Kopi Small', 'Mie', 'Teh Botol']);
      expect(names('botol'), ['Teh Botol']);
      expect(names(' TB-1 '), ['Teh Botol']);
      expect(names('899123'), ['Mie']);
      expect(names('', categoryId: 'mkn'), ['Mie']);
      expect(names('kopi', categoryId: 'mkn'), isEmpty);
    });

    test('shows a group as one card with every variant, whichever was found',
        () {
      final card = searchCatalog(products, search: 'large').single;
      expect(card.variantGroup?.name, 'Kopi');
      expect(
        [for (final v in card.variants!) v.name],
        ['Kopi Small', 'Kopi Large'],
      );
    });

    test('orders names without regard to their case', () {
      final mixed = [product('b', name: 'teh'), product('a', name: 'Zaitun')];
      expect(
        [for (final p in searchCatalog(mixed)) p.name],
        ['teh', 'Zaitun'],
      );
    });

    // The grid cuts it into pages: a shop with more than one page still reaches all of it.
    test('gives everything it finds', () {
      final many = [for (var i = 0; i < 80; i++) product('p$i')];
      expect(searchCatalog(many), hasLength(80));
    });
  });
}
