/*
 * Copyright (c) Portalnesia - All Rights Reserved
 * Unauthorized copying of this file, via any medium is strictly prohibited
 * Proprietary and confidential
 * Written by Putu Aditya <aditya@portalnesia.com>
 */

/// The till's first screen as this device last read it, per company and outlet, kept so a till
/// that cannot reach the server still shows the shop: the categories, up to 500 sellable products,
/// the stock, the customer picker's first page, the default customer and the POS settings. Beside
/// it, per cashier, the shift gate's last answer ([KeptShiftContext]). The receipt logo is kept
/// here too, so a ticket printed without a connection still carries it.
///
/// It is only what the till opens with. The server's answer replaces each part as it arrives, and
/// every successful read writes its part again. Search and the category strip filter this copy
/// while there is no connection ([filterCachedProducts]).
library;

import 'package:freezed_annotation/freezed_annotation.dart';
import 'package:pn_types/src/category.dart';
import 'package:pn_types/src/master_data.dart';
import 'package:pn_types/src/pos.dart';
import 'package:pn_types/src/pos_shift.dart';
import 'package:pn_types/src/product.dart';

import 'pos_variant.dart';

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

    /// Up to 500 rows of what is sold, read apart from the grid: no search, no category. A variant
    /// group is one row (`pos_variant.dart`); a copy from before variants has none.
    TillCachePart<List<Product>>? products,
    TillCachePart<Map<String, num>>? stock,

    /// The customer picker's first page: no search.
    TillCachePart<List<Contact>>? customers,
    TillCachePart<Contact>? defaultCustomer,
    TillCachePart<POSPreferences>? preferences,

    /// Whether the sales commission add-on was on when last read. Absent is "never read":
    /// the till then treats it as off, so no sales UI shows before a first read answers.
    TillCachePart<bool>? salesCommission,

    /// The sales picker's first page: no search, filtered offline like [customers].
    TillCachePart<List<Contact>>? salesPeople,

    /// Whether the activity schedule add-on was on when last read, as [salesCommission]: a till
    /// opened offline keeps its visits button.
    TillCachePart<bool>? activitySchedule,

    /// The receipt logo as the server last answered it, for one paper width
    /// (`pickReceiptLogo`). A kept null is the server saying there is no logo, which replaces a
    /// logo kept before; an absent part is "never read".
    TillCachePart<POSReceiptLogo?>? receiptLogo,
  }) = _TillCache;

  /// This copy with the parts set in [parts] put in place; the parts [parts] leaves null stay.
  TillCache withParts(TillCache parts) => copyWith(
        categories: parts.categories ?? categories,
        products: parts.products ?? products,
        stock: parts.stock ?? stock,
        customers: parts.customers ?? customers,
        defaultCustomer: parts.defaultCustomer ?? defaultCustomer,
        preferences: parts.preferences ?? preferences,
        salesCommission: parts.salesCommission ?? salesCommission,
        salesPeople: parts.salesPeople ?? salesPeople,
        activitySchedule: parts.activitySchedule ?? activitySchedule,
        receiptLogo: parts.receiptLogo ?? receiptLogo,
      );

  bool get isEmpty =>
      categories == null &&
      products == null &&
      stock == null &&
      customers == null &&
      defaultCustomer == null &&
      preferences == null &&
      salesCommission == null &&
      salesPeople == null &&
      activitySchedule == null &&
      receiptLogo == null;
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

  /// The shift gate's last answer for [cashierId] at [companyId] and [outletId], or null when
  /// none was kept (or it cannot be read).
  Future<KeptShiftContext?> readShiftContext(
    String companyId,
    String outletId,
    String cashierId,
  );

  /// Keeps [context] for [cashierId] at [companyId] and [outletId], replacing the one before.
  Future<void> writeShiftContext(
    String companyId,
    String outletId,
    String cashierId,
    KeptShiftContext context,
  );

  /// Removes every company's copy and every kept shift context: a device reset, which must not
  /// leave a tenant's products, customers or shifts on the tablet.
  Future<void> clearAll();
}

/// What the shift gate last read for one cashier at one outlet: the open shift (null when none
/// was open) and the company's POS settings, and when.
///
/// Kept so a till that cannot reach the server can still open, within the limits of
/// [canSellFromKeptShift].
@freezed
abstract class KeptShiftContext with _$KeptShiftContext {
  const factory KeptShiftContext({
    POSShift? shift,
    required POSPreferences preferences,
    required DateTime savedAt,
  }) = _KeptShiftContext;
}

/// How old a kept shift context may be and still open the till offline.
///
/// About one working day. Past it, the drawer the copy names has most likely been closed and
/// counted somewhere else, and selling into it on the tablet's word is a guess.
const keptShiftContextMaxAge = Duration(hours: 12);

/// Whether a till that cannot reach the server may open on [kept], for [cashierId], at [now].
///
/// Yes only when the copy is at most [keptShiftContextMaxAge] old, and either the company runs
/// without shifts, or the kept shift is open and is [cashierId]'s own. A copy dated after [now]
/// means the device clock went back, and its age cannot be known, so it is not used.
///
/// Only for a server that did not answer: an answer (an error included) always wins over the
/// copy, which is the caller's to enforce.
bool canSellFromKeptShift(
  KeptShiftContext kept, {
  required String? cashierId,
  required DateTime now,
}) {
  final age = now.difference(kept.savedAt);
  if (age.isNegative || age > keptShiftContextMaxAge) return false;
  if (!kept.preferences.requireShift) return true;
  final shift = kept.shift;
  if (shift == null || shift.status == ShiftStatus.closed) return false;
  return cashierId != null &&
      cashierId.isNotEmpty &&
      shift.cashierId == cashierId;
}

/// The kept products that match what the cashier is looking for, in the order kept: [query] in
/// the name, the sku or the barcode (ignoring case), and [categoryId] as the product's category
/// or that category's parent (the strip offers top-level categories).
///
/// A card of variants is kept when one of its variants matches both, as on the server: its group's
/// name counts for each of them, so typing the name on the card finds it.
///
/// The copy holds up to 500 sellable products (one read of its own, apart from the grid), so
/// offline this finds the whole catalogue of nearly every shop, though not of the largest.
List<Product> filterCachedProducts(
  List<Product> products, {
  String query = '',
  String? categoryId,
}) {
  final wanted = query.trim().toLowerCase();
  return [
    for (final product in products)
      if (_isWanted(product, wanted, categoryId)) product,
  ];
}

bool _isWanted(Product row, String wanted, String? categoryId) {
  final byGroup =
      isVariantCard(row) && _contains(row.variantGroup?.name, wanted);
  return sellableRows([row]).any(
    (p) => _inCategory(p, categoryId) && (byGroup || _matches(p, wanted)),
  );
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

/// The kept contacts whose name, code, phone or email holds [query], ignoring case.
List<Contact> filterCachedContacts(List<Contact> contacts, String query) {
  final wanted = query.trim().toLowerCase();
  if (wanted.isEmpty) return List.of(contacts);
  return [
    for (final contact in contacts)
      if (_contains(contact.name, wanted) ||
          _contains(contact.code, wanted) ||
          _contains(contact.phone, wanted) ||
          _contains(contact.email, wanted))
        contact,
  ];
}

bool _contains(String? text, String wanted) =>
    text != null && text.toLowerCase().contains(wanted);
