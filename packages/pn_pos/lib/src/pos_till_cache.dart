/*
 * Copyright (c) Portalnesia - All Rights Reserved
 * Unauthorized copying of this file, via any medium is strictly prohibited
 * Proprietary and confidential
 * Written by Putu Aditya <aditya@portalnesia.com>
 */

/// The till's first screen as this device last read it, per company and outlet, kept so a till
/// that cannot reach the server still shows the shop: the categories, the first page of products,
/// the stock, the customer picker's first page, the default customer and the POS settings.
///
/// It is only what the till opens with. The server's answer replaces each part as it arrives, and
/// every successful read writes its part again. Search and the category strip filter this copy
/// while there is no connection ([filterCachedProducts]).
library;

import 'package:freezed_annotation/freezed_annotation.dart';
import 'package:pn_types/src/category.dart';
import 'package:pn_types/src/master_data.dart';
import 'package:pn_types/src/pos.dart';
import 'package:pn_types/src/product.dart';

part 'pos_till_cache.freezed.dart';

/// One kept part, and when it was read from the server.
@freezed
abstract class TillCachePart<T> with _$TillCachePart<T> {
  const factory TillCachePart({required T value, required DateTime savedAt}) =
      _TillCachePart<T>;
}

/// The kept parts of one company and outlet. A null part was never kept (or could not be read).
@freezed
abstract class TillCache with _$TillCache {
  const TillCache._();

  const factory TillCache({
    TillCachePart<List<Category>>? categories,

    /// The grid's first page: no search, no category.
    TillCachePart<List<Product>>? products,
    TillCachePart<Map<String, num>>? stock,

    /// The customer picker's first page: no search.
    TillCachePart<List<Contact>>? customers,
    TillCachePart<Contact>? defaultCustomer,
    TillCachePart<POSPreferences>? preferences,
  }) = _TillCache;

  /// This copy with the parts set in [parts] put in place; the parts [parts] leaves null stay.
  TillCache withParts(TillCache parts) => copyWith(
        categories: parts.categories ?? categories,
        products: parts.products ?? products,
        stock: parts.stock ?? stock,
        customers: parts.customers ?? customers,
        defaultCustomer: parts.defaultCustomer ?? defaultCustomer,
        preferences: parts.preferences ?? preferences,
      );

  bool get isEmpty =>
      categories == null &&
      products == null &&
      stock == null &&
      customers == null &&
      defaultCustomer == null &&
      preferences == null;
}

/// Where [TillCache] is kept.
///
/// SQLite in the app (`native/till_cache/`). Like the pricing cache it must not take the till
/// down: an unreadable store reads as nothing kept, and a failed write is swallowed, because a
/// till that cannot see its copy still sells from what the server answers.
abstract interface class TillCacheStore {
  /// Every kept part of [companyId] and [outletId], in one read.
  Future<TillCache> read(String companyId, String outletId);

  /// Keeps the parts set in [parts], each replacing the one kept before; the parts left null are
  /// not touched.
  Future<void> write(String companyId, String outletId, TillCache parts);

  /// Removes every company's copy: a device reset, which must not leave a tenant's products and
  /// customers on the tablet.
  Future<void> clearAll();
}

/// The kept products that match what the cashier is looking for, in the order kept: [query] in
/// the name, the sku or the barcode (ignoring case), and [categoryId] as the product's category
/// or that category's parent (the strip offers top-level categories).
///
/// Only the first page is kept, so offline this finds what the till opened with, not the whole
/// catalogue.
List<Product> filterCachedProducts(
  List<Product> products, {
  String query = '',
  String? categoryId,
}) {
  final wanted = query.trim().toLowerCase();
  return [
    for (final product in products)
      if (_inCategory(product, categoryId) && _matches(product, wanted))
        product,
  ];
}

bool _inCategory(Product product, String? categoryId) {
  if (categoryId == null) return true;
  return product.categoryId == categoryId ||
      product.category?.id == categoryId ||
      product.category?.parentId == categoryId;
}

bool _matches(Product product, String wanted) {
  if (wanted.isEmpty) return true;
  return _contains(product.name, wanted) ||
      _contains(product.sku, wanted) ||
      _contains(product.barcode, wanted);
}

/// The kept customers whose name, phone or email holds [query], ignoring case.
List<Contact> filterCachedContacts(List<Contact> contacts, String query) {
  final wanted = query.trim().toLowerCase();
  if (wanted.isEmpty) return List.of(contacts);
  return [
    for (final contact in contacts)
      if (_contains(contact.name, wanted) ||
          _contains(contact.phone, wanted) ||
          _contains(contact.email, wanted))
        contact,
  ];
}

bool _contains(String? text, String wanted) =>
    text != null && text.toLowerCase().contains(wanted);
