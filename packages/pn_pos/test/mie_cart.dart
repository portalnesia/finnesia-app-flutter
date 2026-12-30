/*
 * Copyright (c) Portalnesia - All Rights Reserved
 * Unauthorized copying of this file, via any medium is strictly prohibited
 * Proprietary and confidential
 * Written by Putu Aditya <aditya@portalnesia.com>
 */

import 'package:pn_pos/src/pos_cart.dart';
import 'package:pn_types/src/product.dart';

// Port of `apps/web/src/lib/pos-unit-fixture.ts`: a product sold by the piece, by the carton of 40,
// and by a long-named larger carton.

const bungkus = ProductUnit(id: 'bks', name: 'Bungkus');
const dus = ProductUnit(id: 'dus', name: 'Dus');

const mie = Product(
  id: 'mie',
  name: 'Mie Goreng',
  unitId: 'bks',
  sellPrice: 3000,
  unit: bungkus,
  units: [
    ProductOtherUnit(
      unitId: 'dus',
      quantity: 40,
      sort: 1,
      sellPrice: 110000,
      unit: dus,
    ),
    ProductOtherUnit(
      unitId: 'big',
      quantity: 480,
      sort: 2,
      sellPrice: 1250000,
      unit: ProductUnit(id: 'big', name: 'Kardus Besar'),
    ),
  ],
);

const mieLine = CartLine(id: 'own', product: mie, qty: 3, unitPrice: 3000);
const dusLine = CartLine(
  id: 'dus',
  product: mie,
  qty: 2,
  unitId: 'dus',
  unitFactor: 40,
  unitPrice: 110000,
);
const bigLine = CartLine(
  id: 'big',
  product: mie,
  qty: 2,
  unitId: 'big',
  unitFactor: 480,
  unitPrice: 1250000,
);
