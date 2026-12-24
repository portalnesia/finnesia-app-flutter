/*
 * Copyright (c) Portalnesia - All Rights Reserved
 * Unauthorized copying of this file, via any medium is strictly prohibited
 * Proprietary and confidential
 * Written by Putu Aditya <aditya@portalnesia.com>
 */

/// Variants of a menu at the till, as pure functions. A variant is an ordinary product; the product
/// list answers one row per group, carrying the group and all of its variants. The cashier picks one
/// value per kind ("Ukuran", "Suhu") until one variant is left, and that product goes into the cart.
///
/// Ported from `finnesia-monorepo/packages/shared/src/pos/pos-variant.ts`, locked to it by the
/// shared `menu-variant-cases.json`.
library;

import 'dart:math' show max, min;

import 'package:pn_types/src/addon.dart';
import 'package:pn_types/src/file_ref.dart';
import 'package:pn_types/src/product.dart';

import 'js_compat.dart';
import 'pos_product_stock.dart';

/// The active variants of a row that stands for a group, in order; empty for any other product.
List<Product> variantsOf(Product row) => row.variantGroup == null
    ? const []
    : [
        for (final v in row.variants ?? const <Product>[])
          if (v.isActive != false) v,
      ];

/// Whether a row of the product list is a group to pick from, not a product to ring up.
bool isVariantCard(Product row) => variantsOf(row).isNotEmpty;

/// The products a page of the list sells: the variants in the place of the row that stands for them.
List<Product> sellableRows(List<Product> rows) => [
      for (final row in rows)
        if (variantsOf(row) case final variants when variants.isNotEmpty)
          ...variants
        else
          row,
    ];

/// What the card of a row shows: `price` is the lowest one, and `priceVaries` when another variant
/// sells for more; `quantity` is what is on hand over all variants, 0 only when every one is sold
/// out and null when there is no count to show.
typedef VariantCard = ({
  String name,
  FileRef? image,
  num price,
  bool priceVaries,
  num? quantity,
});

/// What the card of a row shows; an ordinary product reads as itself. [stock] is the till's stock
/// answer by product id: without one nothing is counted, so nothing is called sold out.
///
/// The picture is the first that can be drawn ([FileRef.renderableUrl]), where the web asks for an
/// address only: the till draws no picture that is not attached yet.
VariantCard variantCard(
  Product row,
  num Function(Product product) priceOf, [
  Map<String, num>? stock,
]) {
  final variants = variantsOf(row);
  final group = variants.isEmpty ? null : row.variantGroup;
  final products = variants.isEmpty ? [row] : variants;
  final prices = products.map(priceOf).toList();
  final price = prices.reduce(min);
  return (
    name: orAbsent(group?.name) ?? row.name,
    image: [group?.image, for (final p in products) p.image]
        .where((image) => image?.renderableUrl != null)
        .firstOrNull,
    price: price,
    priceVaries: prices.any((p) => p != price),
    quantity: stock == null ? null : _onHand(products, stock),
  );
}

num? _onHand(List<Product> products, Map<String, num> stock) {
  num sum = 0;
  for (final p in products) {
    final type = p.type;
    final own = type == null
        ? null
        : resolveProductStockBadge(type, stock[p.id]).quantity;
    if (own == null) return null;
    sum += max(0, own);
  }
  return sum;
}

/// The value picked for each kind, in the order of the group's options; null is not picked yet.
typedef VariantPicks = List<String?>;

String? _valueOf(Product variant, int kind) =>
    variant.variantValues?.elementAtOrNull(kind);

/// The variants with [value] that also have the pick of every other kind.
List<Product> variantsWith(
  List<Product> variants,
  VariantPicks picks,
  int kind,
  String value,
) =>
    [
      for (final v in variants)
        if (_valueOf(v, kind) == value &&
            picks.indexed.every(
              (p) => p.$1 == kind || p.$2 == null || _valueOf(v, p.$1) == p.$2,
            ))
          v,
    ];

/// The values of a kind that some variant has, in the group's order; the others are not shown.
List<String> kindValues(
  List<VariantOption> options,
  List<Product> variants,
  int kind,
) =>
    [
      for (final value
          in options.elementAtOrNull(kind)?.values ?? const <String>[])
        if (variants.any((v) => _valueOf(v, kind) == value)) value,
    ];

/// Whether [value] is sold together with the picks of all the other kinds.
bool valueAvailable(
  List<Product> variants,
  VariantPicks picks,
  int kind,
  String value,
) =>
    variantsWith(variants, picks, kind, value).isNotEmpty;

/// Whether [value] can be tapped: it is sold together with the picks of the kinds BEFORE it. A later
/// pick closes nothing, since two combinations with no value in common would otherwise close each
/// other and leave the cashier stuck on the first one; [pickValue] takes back the later pick instead.
bool valueOpen(
  List<Product> variants,
  VariantPicks picks,
  int kind,
  String value,
) =>
    valueAvailable(
      variants,
      [for (final (k, pick) in picks.indexed) k < kind ? pick : null],
      kind,
      value,
    );

/// Nothing picked, except a kind with a single value on offer.
VariantPicks initialPicks(
  List<VariantOption> options,
  List<Product> variants,
) =>
    [
      for (var kind = 0; kind < options.length; kind++)
        kindValues(options, variants, kind).singleOrNull,
    ];

/// The picks with [value] for one kind. The other picks stay as far as they are still sold with it,
/// an earlier kind before a later one; the rest are open again. A value no variant has changes
/// nothing.
VariantPicks pickValue(
  List<VariantOption> options,
  List<Product> variants,
  VariantPicks picks,
  int kind,
  String value,
) {
  var left = variants.where((v) => _valueOf(v, kind) == value).toList();
  if (left.isEmpty) return picks;
  final next = <String?>[];
  for (var k = 0; k < options.length; k++) {
    final pick = k == kind ? value : picks.elementAtOrNull(k);
    final still = left.where((v) => _valueOf(v, k) == pick).toList();
    final stays = pick != null && still.isNotEmpty;
    if (stays) left = still;
    next.add(stays ? pick : null);
  }
  return next;
}

/// The variant the picks name; null until every kind is picked.
Product? variantFor(List<Product> variants, VariantPicks picks) {
  if (picks.contains(null)) return null;
  return variants
      .where((v) => picks.indexed.every((p) => _valueOf(v, p.$1) == p.$2))
      .firstOrNull;
}

/// The names of the kinds still to be picked, in order.
List<String> missingKinds(List<VariantOption> options, VariantPicks picks) => [
      for (final (kind, option) in options.indexed)
        if (picks.elementAtOrNull(kind) == null) option.name,
    ];
