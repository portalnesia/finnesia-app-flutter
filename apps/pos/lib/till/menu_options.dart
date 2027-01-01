/*
 * Copyright (c) Portalnesia - All Rights Reserved
 * Unauthorized copying of this file, via any medium is strictly prohibited
 * Proprietary and confidential
 * Written by Putu Aditya <aditya@portalnesia.com>
 */

/// What the options panel does with a cashier's picks before they become cart lines.
///
/// Ported from `finnesia-monorepo/apps/web/src/lib/pos-menu-options.ts`. The rules of the groups
/// themselves (`effectiveMin`, `selectionIssues`) are in `pn_pos`.
library;

import 'dart:math' as math;

import 'package:pn_pos/src/js_compat.dart';
import 'package:pn_pos/src/pos_addon.dart';
import 'package:pn_pos/src/pos_cart.dart';
import 'package:pn_pos/src/pos_promotion.dart';
import 'package:pn_pos/src/pos_receipt.dart' show cartLineUnitName;
import 'package:pn_types/src/addon.dart';
import 'package:pn_types/src/product.dart';

/// "2x Sambal", or the name alone for one: how a text choice reads wherever it is shown, as it
/// does on paper.
String menuChoiceText(String name, num quantity) =>
    quantity > 1 ? '${jsNumber(quantity)}x $name' : name;

/// A group that takes one pick at most: picking another replaces it.
bool isSingleChoice(AddonGroup group) => group.maxSelect == 1;

/// How many units of the group are picked, as its limits count them.
num pickCount(AddonGroup group, List<MenuPick> picks) => picks.fold<num>(
  0,
  (sum, p) => p.groupId == group.id ? sum + p.quantity : sum,
);

/// The group takes no more units; never without a limit.
bool isGroupFull(AddonGroup group, List<MenuPick> picks) {
  final most = group.maxSelect;
  return most != null && pickCount(group, picks) >= most;
}

num pickQuantity(AddonGroup group, String optionId, List<MenuPick> picks) =>
    picks
        .where((p) => p.groupId == group.id && p.optionId == optionId)
        .firstOrNull
        ?.quantity ??
    0;

/// The picks with [quantity] of one option, cut to what the group takes; zero takes it out.
List<MenuPick> setPick(
  AddonGroup group,
  List<MenuPick> picks,
  String optionId,
  num quantity,
) {
  bool isThis(MenuPick p) => p.groupId == group.id && p.optionId == optionId;
  final others = [
    for (final p in picks)
      if (p.groupId != group.id || (!isThis(p) && !isSingleChoice(group))) p,
  ];
  var units = math.max<num>(0, quantity);
  if (!group.allowQuantity) units = math.min(units, 1);
  if (group.maxSelect case final most?) {
    units = math.min(units, math.max<num>(0, most - pickCount(group, others)));
  }
  if (units == 0) return others;
  final pick = (groupId: group.id, optionId: optionId, quantity: units);
  if (!picks.any(isThis)) return [...others, pick];
  return [
    for (final p in picks)
      if (isThis(p)) pick else if (others.contains(p)) p,
  ];
}

/// The groups every one of these lists has, in the order of the first.
List<AddonGroup> groupsInAll(List<List<AddonGroup>> lists) {
  if (lists.isEmpty) return const [];
  final others = [
    for (final groups in lists.skip(1)) {for (final g in groups) g.id},
  ];
  return [
    for (final g in lists.first)
      if (others.every((ids) => ids.contains(g.id))) g,
  ];
}

/// An option by its product's name, or by its own text.
String optionName(AddonOption option, Map<String, Product> products) =>
    (orAbsent(option.productId) == null
        ? option.name
        : products[option.productId]?.name) ??
    '';

/// The picks as the cart takes them, in the order the panel lists them.
MenuSelection menuSelection(
  List<AddonGroup> groups,
  List<Product> products,
  List<MenuPick> picks,
) {
  final byId = {for (final p in products) p.id: p};
  final addons = <MenuAddonPick>[];
  final choices = <CartMenuChoice>[];
  for (final group in groups) {
    for (final option in group.options) {
      final quantity = pickQuantity(group, option.id, picks);
      if (quantity == 0) continue;
      final productId = orAbsent(option.productId);
      if (productId == null) {
        choices.add(
          CartMenuChoice(
            groupId: group.id,
            group: group.name,
            optionId: option.id,
            name: option.name ?? '',
            quantity: quantity,
          ),
        );
      } else if (byId[productId] case final product?) {
        addons.add((
          group: group,
          option: option,
          product: product,
          quantity: quantity,
        ));
      }
    }
  }
  return (addons: addons, choices: choices);
}

/// The picks a menu in the cart has, for opening the panel on it again. One that its groups do not
/// offer any more cannot be picked again, so it is named in `gone` instead of leaving unnoticed.
({List<MenuPick> picks, List<String> gone}) currentPicks(
  List<AddonGroup> groups,
  List<CartLine> lines,
  String lineId,
) {
  final offered = {
    for (final g in groups)
      for (final o in g.options) (g.id, o.id): o,
  };
  final picks = <MenuPick>[];
  final gone = <String>[];
  for (final line in addonsOf(lines, lineId)) {
    final CartAddon(:groupId, :optionId, :perUnit) = line.addon!;
    if (offered[(groupId, optionId)]?.productId == line.product.id) {
      picks.add((groupId: groupId, optionId: optionId, quantity: perUnit));
    } else {
      gone.add(line.product.name);
    }
  }
  for (final choice in selectionOf(lines, lineId).choices) {
    final option = offered[(choice.groupId, choice.optionId)];
    if (option != null && orAbsent(option.productId) == null) {
      picks.add((
        groupId: choice.groupId,
        optionId: choice.optionId,
        quantity: choice.quantity,
      ));
    } else {
      gone.add(choice.name);
    }
  }
  return (picks: picks, gone: gone);
}

/// What the panel shows: the menu's own price, the unit price of every option that sells a product
/// (by group and option id), and what the picks come to. [unit] is the name of the unit the menu is
/// in, null for its own.
typedef MenuPanelPrices = ({
  num menu,
  String? unit,
  Map<(String, String), num> options,
  num total,
});

/// Read off cart lines priced the way the cart prices them, so a customer's, a channel's, a tier's
/// or an option's own price shows before it is charged. An option not picked yet is priced as one
/// unit of it. [pricing] is the cart's, null while customer pricing is off.
MenuPanelPrices menuPanelPrices(
  Product product,
  List<AddonGroup> groups,
  List<Product> products,
  List<MenuPick> picks,
  num qty, {
  PriceCartContext? pricing,
  CartUnit? unit,
}) {
  List<CartLine> priced(List<MenuPick> chosen) => _inCart(
    addMenuToCart(
      const [],
      product,
      menuSelection(groups, products, chosen),
      qty,
      unit: unit,
    ),
    pricing,
  );

  final everyOption = [
    for (final g in groups)
      for (final o in g.options)
        (
          groupId: g.id,
          optionId: o.id,
          quantity: math.max<num>(1, pickQuantity(g, o.id, picks)),
        ),
  ];
  final chosen = priced(picks);
  return (
    menu: linePrice(chosen.first),
    unit: cartLineUnitName(chosen.first),
    options: {
      for (final line in priced(everyOption))
        if (line.addon case final addon?)
          (addon.groupId, addon.optionId): linePrice(line),
    },
    total: chosen.fold<num>(0, (sum, l) => sum + l.qty * linePrice(l)),
  );
}

/// What each of [variants] costs by product id, priced like [menuPanelPrices] for [qty] of it.
Map<String, num> variantPrices(
  List<Product> variants,
  num qty, {
  PriceCartContext? pricing,
}) => {
  for (final line in _inCart([
    for (final v in variants)
      ...addMenuToCart(const [], v, emptyMenuSelection, qty),
  ], pricing))
    line.product.id: linePrice(line),
};

List<CartLine> _inCart(List<CartLine> lines, PriceCartContext? pricing) =>
    pricing == null
    ? lines
    : priceCart(
        lines,
        date: pricing.date,
        pricing: pricing.pricing,
        customer: pricing.customer,
        salesChannelId: pricing.salesChannelId,
      );

/// Whether [line] offers "Ubah pilihan": its menu has groups, or it carries picks that may have to
/// go. Never without a synced list, which would read every pick as no longer offered.
bool canEditMenuOptions(
  POSMenuOptionsResponse? options,
  List<CartLine> lines,
  CartLine line,
) =>
    options != null &&
    (menuOptionGroups(options, line.product.id).isNotEmpty ||
        (line.menuChoices ?? const []).isNotEmpty ||
        addonsOf(lines, line.id).isNotEmpty);
