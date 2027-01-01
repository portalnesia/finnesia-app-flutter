/*
 * Copyright (c) Portalnesia - All Rights Reserved
 * Unauthorized copying of this file, via any medium is strictly prohibited
 * Proprietary and confidential
 * Written by Putu Aditya <aditya@portalnesia.com>
 */

/// The whole catalogue kept on the device (`GET /pos/catalog`), searched without the server.
///
/// Ported from `searchCatalog` in `finnesia-monorepo/apps/web/src/lib/pos-catalog-store.ts`. Where
/// `filterCachedProducts` filters the rows of the grid, which come with their variants, this reads
/// the catalogue: one row per product, a variant included, so it puts the cards together itself.
library;

import 'package:pn_types/src/product.dart';

/// The products of the catalogue the grid shows for a [search], one card per variant group with
/// every variant of it, in order of name. A null or empty [categoryId] is every category.
List<Product> searchCatalog(
  List<Product> products, {
  String search = '',
  String? categoryId,
}) {
  final wanted = search.trim().toLowerCase();
  final category = categoryId ?? '';
  final groups = <String, List<Product>>{};
  for (final p in products) {
    if (p.variantGroup case final group?) (groups[group.id] ??= []).add(p);
  }
  // A product and a group are told apart, so an id used by both keeps two rows.
  final rows = <(bool, String), Product>{};
  for (final p in products) {
    if (category.isNotEmpty && p.categoryId != category) continue;
    if (!_matches(p, wanted)) continue;
    final group = p.variantGroup;
    if (group == null) {
      rows[(false, p.id)] = p;
    } else {
      rows.putIfAbsent((true, group.id), () => _card(groups[group.id]!));
    }
  }
  // Dart has no collation: names compare without their case, and equal ones keep their order.
  final named = [
    for (final (i, p) in rows.values.indexed)
      (index: i, name: p.name.toLowerCase(), product: p),
  ]..sort((a, b) {
      final byName = a.name.compareTo(b.name);
      return byName != 0 ? byName : a.index - b.index;
    });
  return [for (final row in named) row.product];
}

Product _card(List<Product> members) {
  final variants = [...members]..sort((a, b) {
      final bySort = (a.variantSort ?? 0).compareTo(b.variantSort ?? 0);
      return bySort != 0 ? bySort : a.id.compareTo(b.id);
    });
  return variants.first.copyWith(variants: variants);
}

bool _matches(Product product, String wanted) {
  bool has(String? text) => (text ?? '').toLowerCase().contains(wanted);
  return wanted.isEmpty ||
      has(product.name) ||
      has(product.variantGroup?.name) ||
      has(product.sku) ||
      has(product.barcode) ||
      (product.barcodes?.any((b) => has(b.barcode)) ?? false);
}
