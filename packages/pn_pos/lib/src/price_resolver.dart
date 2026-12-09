/*
 * Copyright (c) Portalnesia - All Rights Reserved
 * Unauthorized copying of this file, via any medium is strictly prohibited
 * Proprietary and confidential
 * Written by Putu Aditya <aditya@portalnesia.com>
 */

/// The price and starting discount of a sales line, the same as the server's
/// `shared.ResolvePrice`.
///
/// Ported from `finnesia-monorepo/packages/shared/src/pos/price-resolver.ts`
/// (`plan/promo-diskon/README.md`). The cashier prices lines offline from the synced adjustment
/// rows, so every rule here follows the Go resolver; the `price_resolution` cases of the shared
/// discount fixture are read by all three test suites.
///
/// One deliberate difference: the source copies each synced row into its own `PriceCandidate`
/// shape first. The fields are the same, so this reads [POSPriceCandidate] directly rather than
/// keep a second type that could drift from the first.
library;

import 'package:freezed_annotation/freezed_annotation.dart';
import 'package:pn_types/src/pos_promotion.dart';

import 'discount_formula.dart';

part 'price_resolver.freezed.dart';

/// Where a line's price came from.
enum PriceSource {
  /// The customer's own price category.
  adjustment('ADJUSTMENT'),

  /// Umum, because the customer's category had no tier for the line.
  general('GENERAL'),

  /// The item's selling price.
  product('PRODUCT');

  const PriceSource(this.wire);

  final String wire;
}

/// One line to price. [quantity] is in the product's own unit. An empty [priceCategoryId] or
/// [discountCategoryId] is a customer without that category, which reads as Umum
/// ([generalCategoryId]).
@freezed
abstract class PriceQuoteInput with _$PriceQuoteInput {
  const factory PriceQuoteInput({
    required String productId,
    required num quantity,
    required num sellPrice,
    required bool wholesaleEnabled,
    String? productDiscountFormula,
    String? customerDiscountFormula,
    required String priceCategoryId,
    required String discountCategoryId,
    required String generalCategoryId,
  }) = _PriceQuoteInput;
}

/// The answer for one line, per unit of the product. [minPrice] and the adjustment are the
/// chosen row's; [discountFormula] and [discountSource] are null when nothing gives a starting
/// discount.
@freezed
abstract class PriceQuote with _$PriceQuote {
  const factory PriceQuote({
    required num price,
    required PriceSource priceSource,
    String? adjustmentId,
    String? adjustmentNumber,
    num? minPrice,
    String? discountFormula,
    POSInitialDiscountSource? discountSource,
  }) = _PriceQuote;
}

/// The rows in effect on [day] (YYYY-MM-DD): made effective on or before it. The sync sends
/// every row of the branch regardless of date, so the cashier filters by the transaction date
/// before resolving, as the server's lookup does.
List<POSPriceCandidate> effectiveCandidates(
  List<POSPriceCandidate> rows,
  String day,
) =>
    [
      for (final r in rows)
        if (_datePart(r.effectiveDate).compareTo(day) <= 0) r,
    ];

String _datePart(String text) =>
    text.length > 10 ? text.substring(0, 10) : text;

/// Prices one line from the adjustment rows found for it.
///
/// Price: the customer's price category; when none of its tiers applies, Umum (when that is
/// another category); then the product's selling price, without a minimum price. Starting
/// discount: the customer's discount category, with no fallback to Umum unless that category is
/// Umum itself; then the customer's default discount; then the product's. The first one found
/// is used, never a sum.
PriceQuote resolvePrice(
  PriceQuoteInput input,
  List<POSPriceCandidate> priceRows,
  List<POSPriceCandidate> discountRows,
) {
  final (price, discount) = (
    _resolveListPrice(input, priceRows),
    _resolveStartingDiscount(input, discountRows),
  );
  return price.copyWith(
    discountFormula: discount?.$1,
    discountSource: discount?.$2,
  );
}

PriceQuote _resolveListPrice(
  PriceQuoteInput input,
  List<POSPriceCandidate> rows,
) {
  final general = input.generalCategoryId;
  final category = _orGeneral(input.priceCategoryId, general);
  var row = _pickTier(rows, category, input, _hasPrice);
  var source = PriceSource.adjustment;
  if (row == null && general.isNotEmpty && general != category) {
    row = _pickTier(rows, general, input, _hasPrice);
    source = PriceSource.general;
  }
  final price = row?.price;
  if (row == null || price == null) {
    return PriceQuote(price: input.sellPrice, priceSource: PriceSource.product);
  }
  return PriceQuote(
    price: price,
    priceSource: source,
    adjustmentId: row.adjustmentId,
    adjustmentNumber: row.number,
    minPrice: row.minPrice,
  );
}

(String, POSInitialDiscountSource)? _resolveStartingDiscount(
  PriceQuoteInput input,
  List<POSPriceCandidate> rows,
) {
  final category = _orGeneral(
    input.discountCategoryId,
    input.generalCategoryId,
  );
  final formula =
      _pickTier(rows, category, input, _hasFormula)?.discountFormula;
  if (formula != null) return (formula, POSInitialDiscountSource.adjustment);
  final customer = input.customerDiscountFormula;
  if (customer != null && customer.isNotEmpty) {
    return (customer, POSInitialDiscountSource.customer);
  }
  final product = input.productDiscountFormula;
  if (product != null && product.isNotEmpty) {
    return (product, POSInitialDiscountSource.product);
  }
  return null;
}

/// A price kept to the 4 decimals numeric(18,4) holds, half away from zero.
double roundPrice(num value) => roundHalfAwayFromZero(value * 10000) / 10000;

/// For one category and product, the newest adjustment line of each tier (0 is the base tier),
/// the lines the price list prints. [discount] picks discount lines (with a formula), otherwise
/// price lines (with a price).
Map<num, POSPriceCandidate> newestTiers(
  List<POSPriceCandidate> rows,
  String categoryId,
  String productId, {
  required bool discount,
}) =>
    _newestPerTier(
      rows,
      categoryId,
      productId,
      discount ? _hasFormula : _hasPrice,
    );

String _orGeneral(String category, String general) =>
    category.isEmpty ? general : category;

bool _hasPrice(POSPriceCandidate c) => c.price != null;

bool _hasFormula(POSPriceCandidate c) {
  final f = c.discountFormula;
  return f != null && f.isNotEmpty;
}

num _tierOf(POSPriceCandidate c) {
  final m = c.minQty;
  return m != null && m > 0 ? m : 0;
}

// The row of one category and the line's product that prices the line: per tier the newest
// adjustment, then among the tiers that apply the one with the highest threshold. The base tier
// always applies; a threshold m applies only on a product sold at wholesale prices and for a
// quantity above m (a quantity of exactly m is not wholesale). Null when no tier applies.
POSPriceCandidate? _pickTier(
  List<POSPriceCandidate> rows,
  String categoryId,
  PriceQuoteInput input,
  bool Function(POSPriceCandidate) usable,
) {
  if (categoryId.isEmpty) return null;
  POSPriceCandidate? best;
  num bestTier = -1;
  final tiers = _newestPerTier(rows, categoryId, input.productId, usable);
  for (final MapEntry(key: tier, value: r) in tiers.entries) {
    if (tier > 0 && !(input.wholesaleEnabled && input.quantity > tier)) {
      continue;
    }
    if (tier > bestTier) {
      best = r;
      bestTier = tier;
    }
  }
  return best;
}

// The usable lines of one category and product grouped by tier, the newest of each kept.
Map<num, POSPriceCandidate> _newestPerTier(
  List<POSPriceCandidate> rows,
  String categoryId,
  String productId,
  bool Function(POSPriceCandidate) usable,
) {
  final newest = <num, POSPriceCandidate>{};
  for (final r in rows) {
    if (r.categoryId != categoryId || r.productId != productId || !usable(r)) {
      continue;
    }
    final tier = _tierOf(r);
    final cur = newest[tier];
    if (cur == null || _newerThan(r, cur)) newest[tier] = r;
  }
  return newest;
}

final _rfc3339 = RegExp(
  r'^(\d{4})-(\d{2})-(\d{2})(?:[Tt ](\d{2}):(\d{2}):(\d{2})(?:\.(\d+))?([Zz]|[+-]\d{2}:\d{2})?)?$',
);

// An instant to the nanosecond, as (microseconds since the epoch, nanoseconds within the
// microsecond): the server orders created_at at nanosecond precision, finer than a DateTime
// holds. Null when the text is not RFC 3339.
(int, int)? _instantOf(String text) {
  final m = _rfc3339.firstMatch(text.trim());
  if (m == null) return null;
  int at(int group) => int.parse(m.group(group) ?? '0');
  final fraction = (m.group(7) ?? '').padRight(9, '0').substring(0, 9);
  var micros = DateTime.utc(
        at(1),
        at(2),
        at(3),
        at(4),
        at(5),
        at(6),
      ).microsecondsSinceEpoch +
      int.parse(fraction.substring(0, 6));
  final zone = m.group(8);
  if (zone != null && zone != 'Z' && zone != 'z') {
    final sign = zone.startsWith('-') ? -1 : 1;
    final minutes =
        int.parse(zone.substring(1, 3)) * 60 + int.parse(zone.substring(4, 6));
    micros -= sign * minutes * Duration.microsecondsPerMinute;
  }
  return (micros, int.parse(fraction.substring(6)));
}

// Compares two instants: negative when a is earlier, 0 when equal (or either is unreadable, as
// the source's NaN compares), positive when later.
int _compareInstant(String a, String b) {
  final ia = _instantOf(a);
  final ib = _instantOf(b);
  if (ia == null || ib == null) return 0;
  final byMicros = ia.$1.compareTo(ib.$1);
  return byMicros != 0 ? byMicros : ia.$2.compareTo(ib.$2);
}

// Orders two adjustments of one tier: the later effective date, then the one made later, then
// the larger number.
bool _newerThan(POSPriceCandidate a, POSPriceCandidate b) {
  final byDate = _compareInstant(a.effectiveDate, b.effectiveDate);
  if (byDate != 0) return byDate > 0;
  final byCreated = _compareInstant(a.createdAt, b.createdAt);
  if (byCreated != 0) return byCreated > 0;
  return a.number.compareTo(b.number) > 0;
}
