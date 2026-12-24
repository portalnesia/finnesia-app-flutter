/*
 * Copyright (c) Portalnesia - All Rights Reserved
 * Unauthorized copying of this file, via any medium is strictly prohibited
 * Proprietary and confidential
 * Written by Putu Aditya <aditya@portalnesia.com>
 */

import 'package:pn_pos/src/pos_cart.dart';
import 'package:pn_types/src/addon.dart';
import 'package:pn_types/src/category.dart';
import 'package:pn_types/src/product.dart';

const _food = Category(id: 'c-makanan', name: 'Makanan');
const _pizza = Category(id: 'c-pizza', name: 'Pizza', parent: _food);
const _topping = Category(id: 'c-topping', name: 'Topping', parent: _food);
const _drink = Category(id: 'c-minuman', name: 'Minuman');

Product _product(String id, String name, num price, Category category) =>
    Product(
      id: id,
      name: name,
      unitId: 'u',
      sellPrice: price,
      categoryId: category.id,
      category: category,
    );

final _margherita = _product('margherita', 'Margherita Pizza', 50000, _pizza);
final _egg = _product('telur', 'Telur', 10000, _topping);
final _cheese = _product('keju', 'Keju', 8000, _topping);
final _tea = _product('esteh', 'Es Teh', 6000, _drink);

CartAddon _of(
  String menu, {
  int perUnit = 1,
  num? fixedPrice,
  AddonTicketMode mode = AddonTicketMode.menu,
}) =>
    CartAddon(
      parentId: menu,
      groupId: 'g',
      optionId: 'o',
      perUnit: perUnit,
      fixedPrice: fixedPrice,
      ticketMode: mode,
    );

/// Four pizzas with other picks each, for the paper tests: an add-on with a price and a text
/// choice; a free drink for its own ticket; an add-on whose own ticket is the menu's anyway, with a
/// discount of its own; none at all.
final List<CartLine> pizzas = [
  CartLine(
    id: 'a',
    product: _margherita,
    qty: 2,
    note: 'potong 8',
    discountPercent: 10,
    menuChoices: const [
      CartMenuChoice(
        groupId: 'p',
        group: 'Pedas',
        optionId: 'x',
        name: 'Tidak pedas',
        quantity: 1,
      ),
      CartMenuChoice(
        groupId: 'e',
        group: 'Es',
        optionId: 'y',
        name: 'Es batu',
        quantity: 2,
      ),
    ],
  ),
  CartLine(id: 'a1', product: _egg, qty: 2, addon: _of('a')),
  CartLine(id: 'b', product: _margherita, qty: 1),
  CartLine(
    id: 'b1',
    product: _tea,
    qty: 2,
    addon: _of(
      'b',
      perUnit: 2,
      fixedPrice: 0,
      mode: AddonTicketMode.ownCategory,
    ),
  ),
  CartLine(id: 'c', product: _margherita, qty: 1),
  CartLine(
    id: 'c1',
    product: _cheese,
    qty: 1,
    discountPercent: 50,
    addon: _of('c', mode: AddonTicketMode.ownCategory),
  ),
  CartLine(id: 'd', product: _margherita, qty: 1),
];
