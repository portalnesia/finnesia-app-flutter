/*
 * Copyright (c) Portalnesia - All Rights Reserved
 * Unauthorized copying of this file, via any medium is strictly prohibited
 * Proprietary and confidential
 * Written by Putu Aditya <aditya@portalnesia.com>
 */

import 'package:pn_pos/src/pos_addon.dart';
import 'package:pn_pos/src/pos_cart.dart';
import 'package:pn_types/src/addon.dart';
import 'package:pn_types/src/category.dart';
import 'package:pn_types/src/product.dart';

const foodCategory = Category(id: 'cat_food', name: 'Makanan');
const drinkCategory = Category(id: 'cat_drink', name: 'Minuman');

const pizza = Product(
  id: 'prd_pizza',
  name: 'Margherita Pizza',
  unitId: 'unt_1',
  sellPrice: 50000,
  categoryId: 'cat_food',
  category: foodCategory,
);
const egg = Product(
  id: 'prd_egg',
  name: 'Telur',
  unitId: 'unt_1',
  sellPrice: 5000,
  categoryId: 'cat_food',
  category: foodCategory,
);
const cheese = Product(
  id: 'prd_cheese',
  name: 'Keju',
  unitId: 'unt_1',
  sellPrice: 8000,
  categoryId: 'cat_food',
  category: foodCategory,
);
const tea = Product(
  id: 'prd_tea',
  name: 'Es Teh',
  unitId: 'unt_1',
  sellPrice: 6000,
  categoryId: 'cat_drink',
  category: drinkCategory,
);

/// Required, one of two, on the bar's ticket; the tea comes free.
const drinks = AddonGroup(
  id: 'grp_drink',
  name: 'Minuman',
  minSelect: 1,
  maxSelect: 1,
  ticketMode: AddonTicketMode.ownCategory,
  options: [
    AddonOption(id: 'opt_tea', productId: 'prd_tea', price: 0),
    AddonOption(id: 'opt_cheese_drink', productId: 'prd_cheese', price: 9000),
  ],
);

/// Up to three units, an option as often as the guest likes.
const toppings = AddonGroup(
  id: 'grp_topping',
  name: 'Topping',
  maxSelect: 3,
  allowQuantity: true,
  options: [
    AddonOption(id: 'opt_egg', productId: 'prd_egg'),
    AddonOption(id: 'opt_cheese', productId: 'prd_cheese'),
  ],
);

/// Text choices, at most two different ones.
const requests = AddonGroup(
  id: 'grp_request',
  name: 'Permintaan',
  maxSelect: 2,
  options: [
    AddonOption(id: 'opt_mild', name: 'Tidak pedas'),
    AddonOption(id: 'opt_cut', name: 'Potong 8'),
    AddonOption(id: 'opt_box', name: 'Dibungkus'),
  ],
);

/// What the till synced: the pizza offers all three groups, nothing else offers any.
const menuOptions = POSMenuOptionsResponse(
  groups: [toppings, requests, drinks],
  products: [egg, cheese, tea],
  productGroups: {
    'prd_pizza': ['grp_drink', 'grp_topping', 'grp_request'],
  },
);

/// A variant of a menu: a counted product with a value for each kind of its group.
Product variant(String id, String name, num price, List<String> values) =>
    Product(
      id: id,
      name: name,
      unitId: 'unt_1',
      sellPrice: price,
      type: ProductType.inventory,
      isActive: true,
      variantGroupId: 'vg_1',
      variantValues: values,
    );

/// The row of the product list that stands for [variants], sold as [name].
Product variantCardRow(
  String name,
  Map<String, List<String>> kinds,
  List<Product> variants,
) => variants.first.copyWith(
  variantGroup: VariantGroupRef(
    id: 'vg_$name',
    name: name,
    options: [
      for (final MapEntry(:key, :value) in kinds.entries)
        VariantOption(name: key, values: value),
    ],
  ),
  variants: variants,
);

/// One kind; nobody sells the Medium any more.
final coffeeSizes = variantCardRow(
  'Kopi',
  const {
    'Ukuran': ['Small', 'Medium', 'Large'],
  },
  [
    variant('kopi_s', 'Kopi Small', 18000, const ['Small']),
    variant('kopi_l', 'Kopi Large', 25000, const ['Large']),
  ],
);

/// Two kinds, without a Small Ice.
final latte = variantCardRow(
  'Latte',
  const {
    'Ukuran': ['Small', 'Large'],
    'Suhu': ['Hot', 'Ice'],
  },
  [
    variant('latte_sh', 'Latte Small Hot', 18000, const ['Small', 'Hot']),
    variant('latte_lh', 'Latte Large Hot', 24000, const ['Large', 'Hot']),
    variant('latte_li', 'Latte Large Ice', 26000, const ['Large', 'Ice']),
  ],
);

MenuAddonPick _pick(
  AddonGroup group,
  String optionId,
  Product product,
  int quantity,
) => (
  group: group,
  option: group.options.firstWhere((o) => o.id == optionId),
  product: product,
  quantity: quantity,
);

/// Picks of [menuOptions], per menu.
MenuSelection picks({
  int eggs = 0,
  int cheeses = 0,
  bool freeTea = false,
  bool mild = false,
}) => (
  addons: [
    if (freeTea) _pick(drinks, 'opt_tea', tea, 1),
    if (eggs > 0) _pick(toppings, 'opt_egg', egg, eggs),
    if (cheeses > 0) _pick(toppings, 'opt_cheese', cheese, cheeses),
  ],
  choices: [
    if (mild)
      const CartMenuChoice(
        groupId: 'grp_request',
        group: 'Permintaan',
        optionId: 'opt_mild',
        name: 'Tidak pedas',
        quantity: 1,
      ),
  ],
);

/// A cart as rows a test can read: an add-on starts with "+", text choices end the menu.
List<String> cartRows(List<CartLine> lines) => [
  for (final l in lines)
    [
      if (l.addon != null) '+',
      '${l.qty}x ${l.product.name}',
      for (final c in l.menuChoices ?? const <CartMenuChoice>[]) '(${c.name})',
    ].join(' '),
];

/// Whether every add-on stands right behind its own menu.
bool addonsInPlace(List<CartLine> lines) {
  String? menu;
  for (final l in lines) {
    if (l.addon == null) {
      menu = l.id;
    } else if (l.addon!.parentId != menu) {
      return false;
    }
  }
  return true;
}
