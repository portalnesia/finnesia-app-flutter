/*
 * Copyright (c) Portalnesia - All Rights Reserved
 * Unauthorized copying of this file, via any medium is strictly prohibited
 * Proprietary and confidential
 * Written by Putu Aditya <aditya@portalnesia.com>
 */

import 'dart:convert';
import 'dart:io';

import 'package:pn_pos/src/pos_addon.dart';
import 'package:pn_pos/src/pos_cart.dart';
import 'package:pn_types/src/addon.dart';
import 'package:pn_types/src/category.dart';
import 'package:pn_types/src/pos_promotion.dart';
import 'package:pn_types/src/product.dart';

typedef Json = Map<String, Object?>;

/// Every section of `menu-addon-cases.json` with the keys its cases may have. The reader refuses
/// anything else: a section or a field added in the monorepo must be read here, not skipped.
const menuAddonSections = <String, Set<String>>{
  'add': {'name', 'lines', 'product', 'picks', 'quantity', 'note', 'expected'},
  'edit': {
    'name',
    'lines',
    'op',
    'line',
    'product',
    'value',
    'picks',
    'expected',
  },
  'config': {'name', 'a', 'b', 'same'},
  'merge': {'name', 'target', 'incoming', 'expected'},
  'split': {'name', 'lines', 'selection', 'expected'},
  'move_back': {'name', 'lines', 'selection', 'overrides', 'expected'},
  'totals': {
    'name',
    'lines',
    'pricing',
    'customer_discount',
    'price_rows',
    'rules',
    'bill',
    'expected',
  },
  'checkout': {
    'name',
    'lines',
    'tax',
    'sales_commission',
    'overrides',
    'expected',
  },
  'panel': {'name', 'groups', 'picks', 'expected'},
  'offers': {'name', 'lines', 'rules', 'expected', 'have'},
  'text_choice_tax': {
    'name',
    'product',
    'picks',
    'quantity',
    'inclusive_tax',
    'expected',
  },
};

const _lineKeys = {
  'id',
  'product',
  'qty',
  'addon',
  'choices',
  'note',
  'sales_id',
  'sales_name',
  'discount_percent',
  'discount_amount',
  'unit_price',
  'initial_discount',
  'initial_discount_overridden',
};

/// Throws when [raw] has a key outside [known].
void onlyKeys(Json raw, Set<String> known, String where) {
  final extra = raw.keys.toSet().difference(known);
  if (extra.isNotEmpty) throw StateError('$where: unread keys $extra');
}

List<Json> jsonList(Object? raw) => [
      for (final e in (raw as List<Object?>?) ?? const <Object?>[]) e! as Json,
    ];

/// The shared `menu-addon-cases.json`, copied byte for byte from
/// `finnesia-monorepo/packages/shared/fixtures/`.
///
/// Read relative to the package root, which is where `dart test` runs.
Json readMenuAddonFixture() {
  final fixture =
      jsonDecode(File('test/fixtures/menu-addon-cases.json').readAsStringSync())
          as Json;
  onlyKeys(
    fixture,
    {'comment', 'products', 'groups', ...menuAddonSections.keys},
    'menu-addon-cases.json',
  );
  for (final MapEntry(key: section, value: keys) in menuAddonSections.entries) {
    for (final c in jsonList(fixture[section])) {
      onlyKeys(c, keys, '$section: ${c['name']}');
    }
  }
  return fixture;
}

final Json _fixture = readMenuAddonFixture();

/// The fixture's products, by the key its lines name them with.
final Map<String, Product> menuProducts = {
  for (final MapEntry(:key, :value) in (_fixture['products']! as Json).entries)
    key: _product(value! as Json),
};

final Map<String, String> _productKey = {
  for (final MapEntry(:key, :value) in menuProducts.entries) value.id: key,
};

Product _product(Json p) {
  onlyKeys(
    p,
    {
      'id',
      'name',
      'price',
      'category_id',
      'brand_id',
      'unit_id',
      'tax_id',
      'tax_rate',
    },
    'product ${p['id']}',
  );
  final taxId = p['tax_id'] as String?;
  final categoryId = p['category_id']! as String;
  return Product(
    id: p['id']! as String,
    name: p['name']! as String,
    type: ProductType.inventory,
    sellPrice: p['price']! as num,
    categoryId: categoryId,
    category: Category(id: categoryId, name: categoryId),
    merekId: p['brand_id'] as String?,
    unitId: p['unit_id']! as String,
    unit: ProductUnit(id: p['unit_id']! as String),
    isActive: true,
    taxId: taxId,
    tax: taxId == null
        ? null
        : ProductTax(id: taxId, rate: p['tax_rate']! as num),
  );
}

/// The fixture's groups by id, as the till syncs them.
final Map<String, AddonGroup> menuGroups = {
  for (final g in jsonList(_fixture['groups'])) g['id']! as String: _group(g),
};

AddonGroup _group(Json g) {
  onlyKeys(
    g,
    {
      'id',
      'name',
      'min_select',
      'max_select',
      'allow_quantity',
      'ticket_mode',
      'options',
    },
    'group ${g['id']}',
  );
  return AddonGroup.fromJson({
    ...g,
    'options': [
      for (final o in jsonList(g['options']))
        {
          'id': o['id'],
          'product_id':
              o['product'] == null ? null : menuProducts[o['product']]!.id,
          'name': o['name'],
          'price': o['price'],
        },
    ],
  });
}

/// The panel's selection for picks of the fixture.
MenuSelection menuSelection(List<Json> picks) {
  final addons = <MenuAddonPick>[];
  final choices = <CartMenuChoice>[];
  for (final p in picks) {
    onlyKeys(p, {'group', 'option', 'quantity'}, 'pick');
    final group = menuGroups[p['group']]!;
    final option = group.options.firstWhere((o) => o.id == p['option']);
    final quantity = p['quantity']! as num;
    if (option.productId != null) {
      addons.add((
        group: group,
        option: option,
        product: menuProducts[_productKey[option.productId]]!,
        quantity: quantity,
      ));
    } else {
      choices.add(
        CartMenuChoice(
          groupId: group.id,
          group: group.name,
          optionId: option.id,
          name: option.name!,
          quantity: quantity,
        ),
      );
    }
  }
  return (addons: addons, choices: choices);
}

/// A cart line of the fixture.
CartLine menuLine(Json l) {
  onlyKeys(l, _lineKeys, 'line ${l['id']}');
  final addon = l['addon'] as Json?;
  if (addon != null) {
    onlyKeys(
      addon,
      {'parent', 'group', 'option', 'per_unit', 'fixed_price', 'ticket_mode'},
      'addon of ${l['id']}',
    );
  }
  final initial = l['initial_discount'] as Json?;
  return CartLine(
    id: l['id']! as String,
    product: menuProducts[l['product']]!,
    qty: l['qty']! as num,
    addon: addon == null
        ? null
        : CartAddon(
            parentId: addon['parent']! as String,
            groupId: addon['group']! as String,
            optionId: addon['option']! as String,
            perUnit: addon['per_unit']! as int,
            fixedPrice: addon['fixed_price'] as num?,
            ticketMode: AddonTicketMode.values
                .firstWhere((m) => m.wire == addon['ticket_mode']),
          ),
    menuChoices: l['choices'] == null
        ? null
        : [
            for (final c in jsonList(l['choices']))
              CartMenuChoice(
                groupId: c['group']! as String,
                group: c['group_name']! as String,
                optionId: c['option']! as String,
                name: c['name']! as String,
                quantity: c['quantity']! as num,
              ),
          ],
    note: l['note'] as String?,
    salesId: l['sales_id'] as String?,
    salesName: l['sales_name'] as String?,
    discountPercent: l['discount_percent'] as num?,
    discountAmount: l['discount_amount'] as num?,
    unitPrice: l['unit_price'] as num?,
    initialDiscount:
        initial == null ? null : LineInitialDiscount.fromJson(initial),
    initialDiscountOverridden: l['initial_discount_overridden'] as bool?,
  );
}

List<CartLine> menuCart(Object? raw) => jsonList(raw).map(menuLine).toList();

/// Names the ids a call made up new1, new2, ... in the order they stand in [lines].
String Function(String id) lineRenamer(
  List<CartLine> lines,
  Iterable<String> known,
) {
  final names = {for (final id in known) id: id};
  var n = 0;
  for (final l in lines) {
    names.putIfAbsent(l.id, () => 'new${++n}');
  }
  return (id) => names[id] ?? id;
}

/// Cart lines written back as the fixture writes them: a field that is not set is left out.
List<Json> menuCartJson(
  List<CartLine> lines, [
  String Function(String id) name = _same,
]) =>
    [
      for (final l in lines)
        {
          'id': name(l.id),
          'product': _productKey[l.product.id],
          'qty': l.qty,
          if (l.addon case final a?)
            'addon': {
              'parent': name(a.parentId),
              'group': a.groupId,
              'option': a.optionId,
              'per_unit': a.perUnit,
              if (a.fixedPrice != null) 'fixed_price': a.fixedPrice,
              'ticket_mode': a.ticketMode.wire,
            },
          if (l.menuChoices case final choices?)
            'choices': [
              for (final c in choices)
                {
                  'group': c.groupId,
                  'group_name': c.group,
                  'option': c.optionId,
                  'name': c.name,
                  'quantity': c.quantity,
                },
            ],
          if (l.note != null) 'note': l.note,
          if (l.salesId != null) 'sales_id': l.salesId,
          if (l.salesName != null) 'sales_name': l.salesName,
          if (l.discountPercent != null) 'discount_percent': l.discountPercent,
          if (l.discountAmount != null) 'discount_amount': l.discountAmount,
          if (l.unitPrice != null) 'unit_price': l.unitPrice,
          if (l.initialDiscount != null)
            'initial_discount': l.initialDiscount!.toJson(),
          if (l.initialDiscountOverridden ?? false)
            'initial_discount_overridden': true,
        },
    ];

String _same(String id) => id;

/// An override of the fixture's log.
CartDiscountOverride menuOverride(Json o) {
  onlyKeys(o, {'kind', 'line', 'before', 'after'}, 'override');
  return CartDiscountOverride(
    kind: POSDiscountOverrideKind.values.firstWhere((k) => k.wire == o['kind']),
    lineId: o['line']! as String,
    before: o['before'] as String?,
    after: o['after'] as String?,
  );
}
