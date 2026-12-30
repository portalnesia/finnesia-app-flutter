/*
 * Copyright (c) Portalnesia - All Rights Reserved
 * Unauthorized copying of this file, via any medium is strictly prohibited
 * Proprietary and confidential
 * Written by Putu Aditya <aditya@portalnesia.com>
 */

/// Add-ons and text choices of a menu in the till's cart, as pure functions over cart lines.
///
/// Ported from `finnesia-monorepo/packages/shared/src/pos/pos-addon.ts`, locked to it by the
/// shared `menu-addon-cases.json`.
///
/// An add-on is a cart line of its own whose [CartLine.addon] names the menu it belongs to, so
/// prices, discounts, promotions, the override log and the checkout treat it like any line. Three
/// things hold for every cart, and every cart function keeps them:
///
/// 1. a menu's add-ons stand right behind it, before the next menu;
/// 2. an add-on's quantity is `perUnit` x the menu's quantity;
/// 3. an add-on always has its menu, and that menu is not an add-on.
///
/// An add-on is also booked to its menu's salesperson. A text choice has no price and no stock,
/// so it is only kept on the menu's line.
library;

import 'dart:convert';
import 'dart:math' show max, min;

import 'package:freezed_annotation/freezed_annotation.dart';
import 'package:pn_types/src/addon.dart';
import 'package:pn_types/src/product.dart';

import 'js_compat.dart';
import 'pos_cart.dart';

part 'pos_addon.freezed.dart';

bool isAddonLine(CartLine line) => line.addon != null;

/// The lines without the add-ons: what the cashier counts, picks from and removes.
List<CartLine> menuLines(List<CartLine> lines) => [
      for (final l in lines)
        if (!isAddonLine(l)) l,
    ];

/// The add-ons of one menu, in the order they are kept.
List<CartLine> addonsOf(List<CartLine> lines, String parentId) => [
      for (final l in lines)
        if (l.addon?.parentId == parentId) l,
    ];

/// How many items a basket holds ("3 item"): its menus, add-ons not counted.
num cartItemCount(List<CartLine> lines) =>
    menuLines(lines).fold<num>(0, (sum, l) => sum + l.qty);

/// Every menu's add-ons by the menu's id, read in one pass.
Map<String, List<CartLine>> addonsByMenu(List<CartLine> lines) {
  final out = <String, List<CartLine>>{};
  for (final l in lines) {
    final addon = l.addon;
    if (addon != null) (out[addon.parentId] ??= []).add(l);
  }
  return out;
}

/// One product picked in the options panel, [quantity] per menu.
typedef MenuAddonPick = ({
  AddonGroup group,
  AddonOption option,
  Product product,
  num quantity,
});

/// What the options panel hands over: the picks of one menu, quantities per menu.
typedef MenuSelection = ({
  List<MenuAddonPick> addons,
  List<CartMenuChoice> choices,
});

/// A menu rung up without picks.
const MenuSelection emptyMenuSelection = (addons: [], choices: []);

/// One pick by its ids; [quantity] is per menu.
typedef MenuPick = ({String groupId, String optionId, num quantity});

/// The picks of a menu in the cart, for opening the panel on it again.
typedef MenuSelectionIds = ({
  List<MenuPick> addons,
  List<CartMenuChoice> choices,
});

// A quantity out of JSON can be 2.0 where another line holds 2; JavaScript has one number type and
// writes both as 2, so the keys below must too.
num? _keyNumber(num? value) => value == null || value is int
    ? value
    : num.tryParse(jsNumber(value)) ?? value;

/// One add-on as far as joining menus goes: the same key is the same thing at the same price.
String addonKey(CartLine line) {
  final a = line.addon;
  final unit = lineUnit(line);
  return jsonEncode([
    a?.groupId,
    a?.optionId,
    line.product.id,
    line.product.unitId,
    _keyNumber(a?.perUnit),
    _keyNumber(a?.fixedPrice),
    a?.ticketMode.wire,
    unit.unitId,
    _keyNumber(unit.factor),
  ]);
}

/// What makes two menus of one product the same order: their add-ons and text choices, whatever
/// order they were picked in. '' for a line with neither. Discounts are not part of it
/// (`canFoldLines`).
String menuConfigKey(CartLine line, List<CartLine> addons) {
  final choices = line.menuChoices ?? const <CartMenuChoice>[];
  if (addons.isEmpty && choices.isEmpty) return '';
  return jsonEncode([
    [for (final a in addons) addonKey(a)]..sort(),
    [
      for (final c in choices)
        jsonEncode([
          c.groupId,
          c.group,
          c.optionId,
          c.name,
          _keyNumber(c.quantity),
        ]),
    ]..sort(),
  ]);
}

/// Brings the add-ons back in step with their menus after a change to the menus: the quantity
/// follows, and an add-on whose menu left goes too. A cart without add-ons is returned as it is.
List<CartLine> followMenus(List<CartLine> lines) {
  if (!lines.any(isAddonLine)) return lines;
  final menuQty = {
    for (final l in lines)
      if (!isAddonLine(l)) l.id: l.qty,
  };
  final out = <CartLine>[];
  for (final l in lines) {
    final addon = l.addon;
    if (addon == null) {
      out.add(l);
      continue;
    }
    final qty = menuQty[addon.parentId];
    if (qty == null) continue;
    final own = addon.perUnit * qty;
    out.add(l.qty == own ? l : l.copyWith(qty: own));
  }
  return out;
}

int _wholeUnits(num quantity) =>
    quantity.isFinite ? max(0, quantity.floor()) : 0;

// The picks with an option named twice added up and an empty one left out.
List<(P, int)> _uniquePicks<P>(
  List<P> picks,
  String Function(P) keyOf,
  num Function(P) quantityOf,
) {
  final out = <String, (P, int)>{};
  for (final p in picks) {
    final quantity = _wholeUnits(quantityOf(p));
    if (quantity == 0) continue;
    out.update(
      keyOf(p),
      (seen) => (seen.$1, seen.$2 + quantity),
      ifAbsent: () => (p, quantity),
    );
  }
  return out.values.toList();
}

// The menu line with these text choices, or without any.
CartLine _withChoices(CartLine menu, List<CartMenuChoice> choices) {
  final kept = _uniquePicks(
    choices,
    (c) => jsonEncode([c.groupId, c.optionId]),
    (c) => c.quantity,
  );
  return menu.copyWith(
    menuChoices: kept.isEmpty
        ? null
        : [for (final (c, quantity) in kept) c.copyWith(quantity: quantity)],
  );
}

String _pickKey(String groupId, String optionId, String productId) =>
    jsonEncode([groupId, optionId, productId]);

String _heldKey(CartAddon addon, CartLine line) =>
    _pickKey(addon.groupId, addon.optionId, line.product.id);

String _panelKey(MenuAddonPick p) =>
    _pickKey(p.group.id, p.option.id, p.product.id);

// The add-on lines of [menu] for these picks. One that is in [current] already keeps its line (id,
// discounts) and takes the pick's quantity, price and product as the panel showed them.
List<CartLine> _addonLinesFor(
  CartLine menu,
  List<MenuAddonPick> picks,
  List<CartLine> current,
) {
  final held = {
    for (final l in current)
      if (l.addon case final addon?) _heldKey(addon, l): l,
  };
  final out = <CartLine>[];
  for (final (p, perUnit)
      in _uniquePicks(picks, _panelKey, (p) => p.quantity)) {
    final qty = perUnit * menu.qty;
    // A text choice with a price or ingredients of its own is sold through a product that knows no tax
    // and no category, so it follows the tax and the ticket of its menu.
    final isText = _filled(p.option.name);
    final product = isText
        ? p.product.copyWith(taxId: menu.product.taxId, tax: menu.product.tax)
        : p.product;
    final line = (held[_panelKey(p)] ??
            CartLine(id: newLineId(), product: product, qty: qty))
        .copyWith(
      // Numbered products cannot be add-ons; one that became numbered since the last sync is sold
      // without its number instead of holding the sale up for a number no dialog asks for.
      product: product.serialTracking == null
          ? product
          : product.copyWith(serialTracking: null),
      qty: qty,
      // An add-on is always picked in its product's own unit, whatever a held line kept.
      unitId: null,
      unitFactor: null,
      addon: CartAddon(
        parentId: menu.id,
        groupId: p.group.id,
        optionId: p.option.id,
        perUnit: perUnit,
        fixedPrice: p.option.price,
        ticketMode: isText ? AddonTicketMode.menu : p.group.ticketMode,
      ),
    );
    out.add(
      _filled(menu.salesId)
          ? line.copyWith(salesId: menu.salesId, salesName: menu.salesName)
          : line,
    );
  }
  return out;
}

// JavaScript truthiness of a string: '' counts as none.
bool _filled(String? value) => orAbsent(value) != null;

/// Rings up [qty] menus with their picks. They join a menu already there with exactly the same
/// picks, under the rules of a tap (`addToCart`): one without a note and without a salesperson of
/// its own. With a note they are always a line of their own. An empty selection is a plain line. The
/// picks are per menu sold, whatever [unit] it is sold in (its own when left out).
List<CartLine> addMenuToCart(
  List<CartLine> lines,
  Product product,
  MenuSelection selection,
  num qty, {
  String? note,
  CartUnit? unit,
}) {
  final units = max(1, _wholeUnits(qty));
  final ownNote = normalizeNote(note);
  final sold = cartUnitFields(product, unit);
  final menu = _withChoices(
    CartLine(
      id: newLineId(),
      product: product,
      qty: units,
      unitId: sold.unitId,
      unitFactor: sold.unitFactor,
      note: ownNote,
    ),
    selection.choices,
  );
  final addons = _addonLinesFor(menu, selection.addons, const []);
  if (ownNote == null) {
    final key = menuConfigKey(menu, addons);
    final held = addonsByMenu(lines);
    final host = lines
        .where(
          (l) =>
              !isAddonLine(l) &&
              l.charge == null &&
              l.product.id == product.id &&
              sameLineUnit(l, menu) &&
              !_filled(l.note) &&
              !_filled(l.salesId) &&
              menuConfigKey(l, held[l.id] ?? const []) == key,
        )
        .firstOrNull;
    if (host != null) {
      return followMenus([
        for (final l in lines)
          identical(l, host) ? l.copyWith(qty: l.qty + units) : l,
      ]);
    }
  }
  return [...lines, menu, ...addons];
}

/// "Ubah": gives a menu in the cart other picks, for all of its units. An add-on that stays keeps
/// its line id and its discounts; one that goes leaves with them. The menu's own line stays, and it
/// is not joined with another menu that now has the same picks.
List<CartLine> replaceMenuSelection(
  List<CartLine> lines,
  String lineId,
  MenuSelection selection,
) {
  final target = lines.where((l) => l.id == lineId).firstOrNull;
  if (target == null || isAddonLine(target)) return lines;
  final menu = _withChoices(target, selection.choices);
  final addons =
      _addonLinesFor(menu, selection.addons, addonsOf(lines, lineId));
  return [
    for (final l in lines)
      if (l.id == lineId) ...[
        menu,
        ...addons,
      ] else if (l.addon?.parentId != lineId)
        l,
  ];
}

/// The picks a menu in the cart was rung up with; empty for a line that is not there.
MenuSelectionIds selectionOf(List<CartLine> lines, String lineId) => (
      addons: [
        for (final l in lines)
          if (l.addon case final addon? when addon.parentId == lineId)
            (
              groupId: addon.groupId,
              optionId: addon.optionId,
              quantity: addon.perUnit,
            ),
      ],
      choices: [
        ...?lines.where((l) => l.id == lineId).firstOrNull?.menuChoices,
      ],
    );

/// The add-on groups the panel shows for a product, in the product's order: active ones, with the
/// options that can be sold (active, and with their product in the sync). A group with none left is
/// not shown, so a product whose groups are all empty is rung up with one tap.
List<AddonGroup> menuOptionGroups(
  POSMenuOptionsResponse? sync,
  String productId,
) {
  final ids = sync?.productGroups[productId];
  if (sync == null || ids == null) return const [];
  final byId = {for (final g in sync.groups) g.id: g};
  final sellable = {for (final p in sync.products) p.id};
  final out = <AddonGroup>[];
  for (final id in ids) {
    final group = byId[id];
    if (group == null || !group.isActive) continue;
    final options = [
      for (final o in group.options)
        if (o.isActive &&
            (!_filled(o.productId) || sellable.contains(o.productId)))
          o,
    ];
    if (options.isNotEmpty) out.add(group.copyWith(options: options));
  }
  return out;
}

/// How many the cashier has to pick: the group's minimum, or all that is left when fewer options
/// are still offered, so a menu can always be sold.
int effectiveMin(AddonGroup group) {
  if (group.options.isEmpty) return 0;
  return group.allowQuantity
      ? group.minSelect
      : min(group.minSelect, group.options.length);
}

/// Whether a group has too few or too many picks.
enum SelectionIssueCode { min, max }

/// A group whose picks do not fit it: it needs [need] and has [have].
@freezed
abstract class SelectionIssue with _$SelectionIssue {
  const factory SelectionIssue({
    required String groupId,
    required SelectionIssueCode code,
    required int need,
    required int have,
  }) = _SelectionIssue;
}

/// The groups whose picks are too few or too many, in the order shown; empty when the menu can be
/// added. Units are counted, and only of options still offered.
List<SelectionIssue> selectionIssues(
  List<AddonGroup> groups,
  List<MenuPick> picked,
) {
  final out = <SelectionIssue>[];
  for (final g in groups) {
    final offered = {for (final o in g.options) o.id};
    var have = 0;
    for (final p in picked) {
      if (p.groupId == g.id && offered.contains(p.optionId)) {
        have += _wholeUnits(p.quantity);
      }
    }
    final need = effectiveMin(g);
    final most = g.maxSelect;
    if (have < need) {
      out.add(
        SelectionIssue(
          groupId: g.id,
          code: SelectionIssueCode.min,
          need: need,
          have: have,
        ),
      );
    } else if (most != null && have > most) {
      out.add(
        SelectionIssue(
          groupId: g.id,
          code: SelectionIssueCode.max,
          need: most,
          have: have,
        ),
      );
    }
  }
  return out;
}
