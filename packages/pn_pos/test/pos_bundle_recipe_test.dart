/*
 * Copyright (c) Portalnesia - All Rights Reserved
 * Unauthorized copying of this file, via any medium is strictly prohibited
 * Proprietary and confidential
 * Written by Putu Aditya <aditya@portalnesia.com>
 */

import 'package:pn_pos/src/pos_bundle_recipe.dart';
import 'package:pn_pos/src/pos_bundle_serial.dart';
import 'package:pn_pos/src/pos_cart.dart';
import 'package:pn_pos/src/pos_serial.dart';
import 'package:pn_pos/src/pos_serial_cache.dart';
import 'package:pn_types/src/pos_serial.dart';
import 'package:pn_types/src/product.dart';
import 'package:test/test.dart';

// Ported from `finnesia-monorepo/apps/web/src/components/pos/pos-bundle-recipe.test.ts`. The web
// fetcher answers the whole product; here it answers the product's recipe rows (`GET
// /products/:id` `bundle_components`), which is all the function reads of it. The web case that
// checks `localStorage` stays empty checks that nothing reaches the serial cache store instead:
// there is no store argument at all, so nothing can be kept.

const paket = Product(
  id: 'paket',
  name: 'Paket HP',
  unitId: 'u',
  type: ProductType.bundle,
);
const recipeRows = [
  BundleRecipeRow(
    productId: 'phone',
    type: ProductType.inventory,
    quantity: 1,
    product: BundleRecipeProduct(
      id: 'phone',
      name: 'HP',
      serialTracking: SerialTracking.unique,
    ),
  ),
  BundleRecipeRow(
    productId: 'charger',
    type: ProductType.inventory,
    quantity: 1,
    product: BundleRecipeProduct(id: 'charger', name: 'Charger'),
  ),
];
const comps = [
  BundleSerialComponent(
    productId: 'phone',
    name: 'HP',
    tracking: SerialTracking.unique,
    perUnit: 1,
  ),
];

// What the serial sync last answered: the phone and the milk are numbered, the paket holds a phone.
final recipes = serialRecipesOf(
  const SerialCache(
    numbers: [],
    syncedAt: 'x',
    products: [
      POSSerialProduct(
          productId: 'phone', serialTracking: SerialTracking.unique),
      POSSerialProduct(productId: 'milk', serialTracking: SerialTracking.batch),
    ],
    bundles: [
      POSSerialBundle(
        productId: 'paket',
        components: [
          POSSerialBundleComponent(
            productId: 'phone',
            name: 'HP',
            serialTracking: SerialTracking.unique,
            quantity: 1,
          ),
        ],
      ),
    ],
  ),
);

CartLine line(
  String id, {
  SerialTracking? tracking,
  ProductType? type,
  List<CartSerial>? serials,
  List<BundleSerialComponent>? bundleComponents,
  ComponentSerials? componentSerials,
}) =>
    CartLine(
      id: id,
      product: Product(
        id: id,
        name: id,
        unitId: 'u',
        type: type,
        serialTracking: tracking,
      ),
      qty: 1,
      serials: serials,
      bundleComponents: bundleComponents,
      componentSerials: componentSerials,
    );

void main() {
  group('serialRecipesOf', () {
    test('is unknown until a sync answered with the products', () {
      expect(serialRecipesOf(null), isNull);
      expect(
        serialRecipesOf(const SerialCache(numbers: [], syncedAt: 'x')),
        isNull,
      );
    });
  });

  group('readBundleComponents', () {
    test(
        'answers from the last sync: the numbered leaves, or none for a bundle the sync does not name',
        () {
      expect(readBundleComponents(recipes, 'paket'), comps);
      expect(readBundleComponents(recipes, 'paket_kopi'), isEmpty);
      expect(readBundleComponents(null, 'paket'), isNull);
    });
  });

  group('loadBundleComponents', () {
    test('takes the synced recipe without a request', () async {
      var reads = 0;
      Future<List<BundleRecipeRow>> fetcher(String _) async {
        reads += 1;
        return recipeRows;
      }

      expect(await loadBundleComponents(recipes, paket, fetcher), comps);
      expect(reads, 0);
    });

    test('reads the recipe while no sync answered yet, and keeps nothing',
        () async {
      var reads = 0;
      Future<List<BundleRecipeRow>> fetcher(String _) async {
        reads += 1;
        return recipeRows;
      }

      expect(await loadBundleComponents(null, paket, fetcher), comps);
      expect(await loadBundleComponents(null, paket, fetcher), comps);
      expect(reads, 2);
    });

    test(
        'answers nothing for a product that is not a bundle, and null when the recipe cannot be read',
        () async {
      expect(
        await loadBundleComponents(
          null,
          const Product(
            id: 'kopi',
            name: 'Kopi',
            unitId: 'u',
            type: ProductType.inventory,
          ),
          (_) async => recipeRows,
        ),
        isEmpty,
      );
      expect(
        await loadBundleComponents(
          null,
          paket,
          (_) async => throw const FormatException('Failed to fetch'),
        ),
        isNull,
      );
    });
  });

  group('refreshHeldSerials', () {
    test('brings a held basket up to what the products carry now', () {
      final held = [
        // Numbered since the basket was held: the cashier is asked for its IMEI.
        line('phone'),
        // No longer numbered: its numbers stay on the line but are no longer sent or checked.
        line(
          'kopi',
          tracking: SerialTracking.batch,
          serials: const [CartSerial(number: 'L1', quantity: 1)],
        ),
        // Unique before, production numbers now.
        line('milk', tracking: SerialTracking.unique),
        // A bundle held with an old recipe (no numbered component) and one whose component is no
        // longer numbered.
        line('paket', type: ProductType.bundle, bundleComponents: const []),
        line(
          'paket_kopi',
          type: ProductType.bundle,
          bundleComponents: const [
            BundleSerialComponent(
              productId: 'kopi',
              name: 'Kopi',
              tracking: SerialTracking.batch,
              perUnit: 1,
            ),
          ],
          componentSerials: const {
            'kopi': [CartSerial(number: 'L1', quantity: 1)],
          },
        ),
      ];
      final next = refreshHeldSerials(held, recipes!);
      expect(
        [for (final l in next) l.product.serialTracking],
        [SerialTracking.unique, null, SerialTracking.batch, null, null],
      );
      expect(next[1].serials, const [CartSerial(number: 'L1', quantity: 1)]);
      expect(next[3].bundleComponents, comps);
      expect(next[4].bundleComponents, isEmpty);
      expect(next[4].componentSerials, <String, List<CartSerial>>{});
    });

    test('keeps the basket as it is when nothing changed', () {
      final held = [
        line(
          'phone',
          tracking: SerialTracking.unique,
          serials: const [CartSerial(number: 'A1', quantity: 1)],
        ),
        line('kabel'),
        line(
          'paket',
          type: ProductType.bundle,
          bundleComponents: comps,
          componentSerials: const {
            'phone': [CartSerial(number: 'A2', quantity: 1)],
          },
        ),
      ];
      expect(identical(refreshHeldSerials(held, recipes!), held), isTrue);
    });

    test('never turns an add-on into a line that asks for numbers', () {
      const addon = CartAddon(
        parentId: 'menu',
        groupId: 'g',
        optionId: 'o',
        perUnit: 1,
      );
      final held = [
        line('kabel').copyWith(id: 'menu'),
        line('phone').copyWith(addon: addon),
        line('paket', type: ProductType.bundle).copyWith(addon: addon),
      ];
      expect(identical(refreshHeldSerials(held, recipes!), held), isTrue);
      expect(
        identical(attachBundleComponents(held, 'paket', comps), held),
        isTrue,
      );
    });
  });

  group('attachBundleComponents', () {
    test(
        'gives the components to the lines of the bundle that do not have them yet',
        () {
      final lines = [
        const CartLine(id: 'a', product: paket, qty: 1),
        const CartLine(
          id: 'b',
          product: Product(id: 'kopi', name: 'Kopi', unitId: 'u'),
          qty: 1,
        ),
        const CartLine(id: 'c', product: paket, qty: 1, bundleComponents: []),
      ];
      final next = attachBundleComponents(lines, 'paket', comps);
      expect(
          [for (final l in next) l.bundleComponents], [comps, null, isEmpty]);
      expect(identical(attachBundleComponents(next, 'paket', comps), next),
          isTrue);
    });
  });
}
