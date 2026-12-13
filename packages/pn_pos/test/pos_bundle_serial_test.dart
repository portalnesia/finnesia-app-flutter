/*
 * Copyright (c) Portalnesia - All Rights Reserved
 * Unauthorized copying of this file, via any medium is strictly prohibited
 * Proprietary and confidential
 * Written by Putu Aditya <aditya@portalnesia.com>
 */

import 'package:pn_pos/src/pos_bundle_serial.dart';
import 'package:pn_pos/src/pos_cart.dart';
import 'package:pn_pos/src/pos_serial.dart';
import 'package:pn_types/src/pos_serial.dart';
import 'package:pn_types/src/product.dart';
import 'package:test/test.dart';

// Ported from `finnesia-monorepo/packages/shared/src/pos/pos-bundle-serial.test.ts`. A bundle line
// sells its components, so the numbers of a bundle belong to its numbered components: one list
// per component, counted against recipe quantity x bundles, sent flat on the bundle line.

const phone = Product(
  id: 'phone',
  name: 'HP',
  unitId: 'u',
  serialTracking: SerialTracking.unique,
);
const bundleProduct = Product(
  id: 'paket',
  name: 'Paket HP',
  unitId: 'u',
  type: ProductType.bundle,
  sellPrice: 100,
);

const comps = [
  BundleSerialComponent(
    productId: 'phone',
    name: 'HP',
    tracking: SerialTracking.unique,
    perUnit: 1,
  ),
  BundleSerialComponent(
    productId: 'med',
    name: 'Obat',
    tracking: SerialTracking.batch,
    perUnit: 2,
  ),
];

CartLine bundle(num qty, {ComponentSerials? componentSerials}) => CartLine(
      id: 'b1',
      product: bundleProduct,
      qty: qty,
      bundleComponents: comps,
      componentSerials: componentSerials,
    );

CartSerial s(String number, [num quantity = 1, String? expiryDate]) =>
    CartSerial(number: number, quantity: quantity, expiryDate: expiryDate);

BundleRecipeRow row(
  String productId,
  num quantity, {
  ProductType type = ProductType.inventory,
  String? name,
  SerialTracking? tracking,
}) =>
    BundleRecipeRow(
      productId: productId,
      type: type,
      quantity: quantity,
      product: BundleRecipeProduct(
        id: productId,
        name: name,
        serialTracking: tracking,
      ),
    );

void main() {
  group('bundleComponentsFromRecipe', () {
    test('keeps only the numbered components, with their recipe quantity', () {
      expect(
        bundleComponentsFromRecipe([
          row('phone', 1, name: 'HP', tracking: SerialTracking.unique),
          row('charger', 1, name: 'Charger'),
          row('med', 2, name: 'Obat', tracking: SerialTracking.batch),
        ]),
        comps,
      );
      expect(bundleComponentsFromRecipe(null), isEmpty);
    });

    test(
        'takes only stocked leaves, one per product, like the checkout expands a bundle',
        () {
      expect(
        bundleComponentsFromRecipe([
          // A nested bundle row is never a leaf: GET /products/:id already flattens nested
          // bundles.
          row(
            'inner',
            1,
            type: ProductType.bundle,
            name: 'Isi',
            tracking: SerialTracking.unique,
          ),
          row('phone', 1, name: 'HP', tracking: SerialTracking.unique),
          row('phone', 2, name: 'HP', tracking: SerialTracking.unique),
        ]),
        const [
          BundleSerialComponent(
            productId: 'phone',
            name: 'HP',
            tracking: SerialTracking.unique,
            perUnit: 3,
          ),
        ],
      );
    });

    // New: a recipe row reads from the wire, with the name falling back to the id.
    test(
        'reads a recipe row from the product JSON, the name falling back to the id',
        () {
      final parsed = BundleRecipeRow.fromJson({
        'product_id': 'phone',
        'type': 'INVENTORY',
        'quantity': 2,
        'product': {'id': 'phone', 'serial_tracking': 'UNIQUE'},
      });
      expect(bundleComponentsFromRecipe([parsed]), const [
        BundleSerialComponent(
          productId: 'phone',
          name: 'phone',
          tracking: SerialTracking.unique,
          perUnit: 2,
        ),
      ]);
    });
  });

  group('serialView', () {
    test(
        'turns a numbered bundle into one line per component, counted per bundle',
        () {
      final line = bundle(2, componentSerials: {
        'phone': [s('IMEI-1')],
      });
      final view = serialView([
        line,
        const CartLine(id: 'p', product: phone, qty: 1),
      ]);
      expect(
        [for (final l in view) (l.id, l.product.id, l.product.name, l.qty)],
        [
          (bundleSerialLineId('b1', 'phone'), 'phone', 'Paket HP · HP', 2),
          (bundleSerialLineId('b1', 'med'), 'med', 'Paket HP · Obat', 4),
          ('p', 'phone', 'HP', 1),
        ],
      );
      expect(view[0].serials, [s('IMEI-1')]);
      expect(
        componentOfSerialLineId(view[1].id),
        (lineId: 'b1', productId: 'med'),
      );
      expect(componentOfSerialLineId('p'), isNull);
    });

    test('lets the pay gate count the components', () {
      final gate = serialPayGate(
        serialView([
          bundle(1, componentSerials: {
            'phone': [s('A')],
          }),
        ]),
        required: true,
      );
      expect(gate.ok, false);
      expect(
        [for (final m in gate.missing) (m.productName, m.filled, m.quantity)],
        [('Paket HP · Obat', 0, 2)],
      );
    });

    test(
        'makes an IMEI in a bundle a duplicate of the same IMEI on a phone line',
        () {
      final held = takenSerials(
        serialView([
          bundle(1, componentSerials: {
            'phone': [s('A')],
          }),
        ]),
      );
      expect(held, const [
        TakenSerial(productId: 'phone', number: 'A', quantity: 1),
      ]);
      final cart = serialView([
        CartLine(id: 'p', product: phone, qty: 1, serials: [s('a')]),
      ]);
      expect(
        basketSerialConflicts(
          cart,
          serialView([
            bundle(1, componentSerials: {
              'phone': [s('A')],
            }),
          ]),
        ),
        ['A'],
      );
    });
  });

  group('setComponentSerials', () {
    test(
        'replaces one component and drops it when emptied, leaving the bundle quantity alone',
        () {
      var lines = [bundle(1)];
      lines = setComponentSerials(lines, 'b1', 'phone', [s('A')]);
      expect(lines[0].componentSerials, {
        'phone': [s('A')],
      });
      lines = setComponentSerials(lines, 'b1', 'phone', []);
      expect(lines[0].componentSerials, <String, List<CartSerial>>{});
      expect(lines[0].qty, 1);
    });
  });

  group('bundleCheckoutPayload', () {
    test(
        'sends every component number flat on the bundle line, a lot with its units',
        () {
      final line = bundle(1, componentSerials: {
        'phone': [s('A')],
        'med': [s('LOT', 2, '2099-01-01')],
      });
      expect(
        bundleCheckoutPayload(line),
        const [
          POSSerialAssignmentInput(number: 'A'),
          POSSerialAssignmentInput(number: 'LOT', quantity: 2),
        ],
      );
      expect(bundleCheckoutPayload(bundle(1)), isEmpty);
    });

    test(
        'sends no key for a bundle without numbered components or a plain line',
        () {
      expect(
        bundleCheckoutPayload(
          const CartLine(id: 'x', product: bundleProduct, qty: 1),
        ),
        isNull,
      );
      expect(
        bundleCheckoutPayload(const CartLine(id: 'p', product: phone, qty: 1)),
        isNull,
      );
      expect(
        numberedBundle(
          const CartLine(
            id: 'x',
            product: bundleProduct,
            qty: 1,
            bundleComponents: [],
          ),
        ),
        false,
      );
    });
  });

  group('quantity, merge and split', () {
    test('trims the component numbers to what fewer bundles need', () {
      final line = bundle(2, componentSerials: {
        'phone': [s('A'), s('B')],
        'med': [s('L1', 2), s('L2', 2)],
      });
      final one = setLineQty([line], 'b1', 1).single;
      expect(one.componentSerials, {
        'phone': [s('A')],
        'med': [s('L1', 2)],
      });
    });

    test('folds two bundles: lots add up, IMEIs follow each other', () {
      expect(
        foldComponentSerials(
          {
            'phone': [s('A')],
            'med': [s('L', 2)],
          },
          {
            'phone': [s('B')],
            'med': [s('L', 2)],
          },
        ),
        {
          'phone': [s('A'), s('B')],
          'med': [s('L', 4)],
        },
      );
    });

    test('moves the last numbers of each component with the bundles that move',
        () {
      final line = bundle(2, componentSerials: {
        'phone': [s('A'), s('B')],
        'med': [s('L1', 2), s('L2', 2)],
      });
      final split = splitBundleSerials(line, 1);
      expect(split.picked, {
        'phone': [s('B')],
        'med': [s('L2', 2)],
      });
      expect(split.remaining, {
        'phone': [s('A')],
        'med': [s('L1', 2)],
      });
    });
  });
}
