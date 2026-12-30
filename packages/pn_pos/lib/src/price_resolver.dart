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
/// discount fixture are read by all three test suites, so a rule changes there first.
///
/// One deliberate difference: the source copies each synced row into its own `PriceCandidate`
/// shape first. The fields are the same, so this reads [POSPriceCandidate] directly rather than
/// keep a second type that could drift from the first.
library;

import 'dart:math' show min;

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

/// One line to price. [quantity] is in the unit of the line. An empty [priceCategoryId] or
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

    /// The transaction's sales channel, already the id of Langsung when none was picked. ''
    /// only takes the adjustments made for every channel.
    required String salesChannelId,

    /// The unit of the line; '' is the product's own.
    @Default('') String unitId,

    /// How many own units one unit of the line holds (0 reads as 1). A line that keeps another
    /// content than the product has now comes with an empty [unitId] and its own [unitFactor]: the
    /// unit's prices are for the content of now.
    @Default(1) num unitFactor,

    /// The price the product sets for that unit; null for none.
    num? unitSellPrice,
  }) = _PriceQuoteInput;
}

/// The answer for one line, per unit of the line. [minPrice] and the adjustment are the
/// chosen row's; [discountFormula] and [discountSource] are null when nothing gives a starting
/// discount. [categoryId] and [salesChannelId] are the category and channel ('' = every
/// channel) of the adjustment row the starting discount came from, the names its label shows;
/// both '' when the starting discount did not come from an adjustment.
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

    /// Of the starting-discount row, not of the price row.
    @Default('') String categoryId,

    /// Of the starting-discount row, not of the price row; '' = every channel.
    @Default('') String salesChannelId,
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

/// Prices one line from the adjustment rows found for it. Rows limited to a sales channel other
/// than the transaction's are never used; within the rest the most specific step that has a tier
/// applying wins.
///
/// Price: the customer's price category for the channel; Umum for the channel; the customer's
/// price category for every channel; Umum for every channel; then the product's selling price,
/// without a minimum price. A customer without a category (or in Umum) only has the Umum steps.
///
/// Starting discount: the customer's discount category for the channel; Umum for the channel;
/// the customer's discount category for every channel (Umum when the customer has none); then
/// the customer's default discount; then the product's. Umum for every channel is not taken
/// when the customer has a discount category of its own. The first one found is used, never a
/// sum.
///
/// A line in another unit takes every step over the rows of that unit first, their threshold
/// compared with the quantity of the line. A price then falls back to the unit's selling price, and
/// only without one to the own unit's price times the content. The own unit's rows compare their
/// threshold with the quantity in own units. The formula of a discount is returned as written: its
/// per-unit steps always count own units.
PriceQuote resolvePrice(
  PriceQuoteInput input,
  List<POSPriceCandidate> priceRows,
  List<POSPriceCandidate> discountRows,
) {
  final own = input.copyWith(
    unitId: '',
    quantity: _contentOrOne(input.unitFactor) == 1
        ? input.quantity
        : baseQuantity(input.quantity, input.unitFactor),
  );
  final price = _resolveListPrice(input, own, priceRows);
  final discount = _resolveStartingDiscount(input, own, discountRows);
  return switch (discount) {
    null => price,
    (:final formula, :final source, :final row) => price.copyWith(
        discountFormula: formula,
        discountSource: source,
        categoryId: row?.categoryId ?? '',
        salesChannelId: row?.salesChannelId ?? '',
      ),
  };
}

// [own] is [input] counted in the product's own unit.
PriceQuote _resolveListPrice(
  PriceQuoteInput input,
  PriceQuoteInput own,
  List<POSPriceCandidate> rows,
) {
  final general = input.generalCategoryId;
  final category = _orGeneral(input.priceCategoryId, general);
  const adjustment = PriceSource.adjustment;
  final steps = category == general
      ? <_Step<PriceSource>>[
          (general, true, adjustment),
          (general, false, adjustment),
        ]
      : <_Step<PriceSource>>[
          (category, true, adjustment),
          (general, true, PriceSource.general),
          (category, false, adjustment),
          (general, false, PriceSource.general),
        ];
  final inOtherUnit = input.unitId.isNotEmpty;
  final ofUnit = inOtherUnit ? _firstStep(rows, steps, input, _hasPrice) : null;
  final unitSellPrice = input.unitSellPrice;
  if (ofUnit == null && inOtherUnit && unitSellPrice != null) {
    return PriceQuote(price: unitSellPrice, priceSource: PriceSource.product);
  }
  final found = ofUnit ?? _firstStep(rows, steps, own, _hasPrice);
  final price = found?.row.price;
  if (found == null || price == null) {
    return PriceQuote(
      price: unitPrice(input.sellPrice, input.unitFactor),
      priceSource: PriceSource.product,
    );
  }
  final factor = ofUnit != null ? 1 : input.unitFactor;
  final minPrice = found.row.minPrice;
  return PriceQuote(
    price: unitPrice(price, factor),
    priceSource: found.source,
    adjustmentId: found.row.adjustmentId,
    adjustmentNumber: found.row.number,
    minPrice: minPrice == null ? null : unitPrice(minPrice, factor),
  );
}

({String formula, POSInitialDiscountSource source, POSPriceCandidate? row})?
    _resolveStartingDiscount(
  PriceQuoteInput input,
  PriceQuoteInput own,
  List<POSPriceCandidate> rows,
) {
  final general = input.generalCategoryId;
  final category = _orGeneral(input.discountCategoryId, general);
  const adjustment = POSInitialDiscountSource.adjustment;
  final steps = category == general
      ? <_Step<POSInitialDiscountSource>>[
          (general, true, adjustment),
          (general, false, adjustment),
        ]
      : <_Step<POSInitialDiscountSource>>[
          (category, true, adjustment),
          (general, true, adjustment),
          (category, false, adjustment),
        ];
  final ofUnit =
      input.unitId.isEmpty ? null : _firstStep(rows, steps, input, _hasFormula);
  final found = ofUnit ?? _firstStep(rows, steps, own, _hasFormula);
  final formula = found?.row.discountFormula;
  if (found != null && formula != null) {
    return (formula: formula, source: found.source, row: found.row);
  }
  final customer = input.customerDiscountFormula;
  if (customer != null && customer.isNotEmpty) {
    return (
      formula: customer,
      source: POSInitialDiscountSource.customer,
      row: null
    );
  }
  final product = input.productDiscountFormula;
  if (product != null && product.isNotEmpty) {
    return (
      formula: product,
      source: POSInitialDiscountSource.product,
      row: null
    );
  }
  return null;
}

// One step of the order: a category, whether it takes the rows of the transaction's channel
// (true) or the rows made for every channel (false), and the source a row found there gives.
typedef _Step<S> = (String category, bool forChannel, S source);

// The row of the first step that has a tier applying, with the step's source. A step whose
// category is empty never matches. The steps for the transaction's channel are skipped when it
// has none: read as "every channel" they would put Umum before the customer's own discount
// category.
({POSPriceCandidate row, S source})? _firstStep<S>(
  List<POSPriceCandidate> rows,
  List<_Step<S>> steps,
  PriceQuoteInput input,
  bool Function(POSPriceCandidate) usable,
) {
  for (final (category, forChannel, source) in steps) {
    if (forChannel && input.salesChannelId.isEmpty) continue;
    final channel = forChannel ? input.salesChannelId : '';
    final row = _pickTier(rows, category, channel, input, usable);
    if (row != null) return (row: row, source: source);
  }
  return null;
}

/// A price per own unit for a unit that holds [factor] of them (0 reads as 1). The own unit's price
/// is returned as it is stored, not rounded again.
num unitPrice(num price, num factor) {
  final content = _contentOrOne(factor);
  return content == 1 ? price : _plain(roundPrice(price * content));
}

/// A line quantity counted in the product's own unit, the same as the server's `BaseQuantity`: 4
/// decimals, and a result that close to a whole number is the whole number (one piece out of a box
/// of 30 is stored as 0.0333 box, which multiplies back to 0.999).
num baseQuantity(num quantity, num factor) {
  final content = _contentOrOne(factor);
  final base = roundPrice(quantity * content);
  if (content <= 1 || content % 1 != 0) return _plain(base);
  final whole = roundHalfAwayFromZero(base);
  final near = min(content * 0.0001, 0.05) + 1e-9;
  return _plain((base - whole).abs() <= near ? whole : base);
}

num _contentOrOne(num factor) => factor > 0 ? factor : 1;

// A whole number as an int, so what is counted here is written in a payload or a held basket the way
// JavaScript writes it: 80, not 80.0.
num _plain(num value) =>
    value.isFinite && value % 1 == 0 ? value.toInt() : value;

/// A price kept to the 4 decimals numeric(18,4) holds, half away from zero.
double roundPrice(num value) => roundHalfAwayFromZero(value * 10000) / 10000;

/// For one category, channel, product and unit, the newest adjustment line of each tier (0 is the
/// base tier), the lines the price list prints. [discount] picks discount lines (with a formula),
/// otherwise price lines (with a price). [salesChannelId] '' (the default) is the lines made for
/// every channel, [unitId] '' (the default) those of the product's own unit.
Map<num, POSPriceCandidate> newestTiers(
  List<POSPriceCandidate> rows,
  String categoryId,
  String productId, {
  required bool discount,
  String salesChannelId = '',
  String unitId = '',
}) =>
    _newestPerTier(
      rows,
      categoryId,
      salesChannelId,
      productId,
      unitId,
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

// The row of one category and channel ('' = the rows made for every channel) and the line's
// product and unit that prices the line: per tier the newest adjustment, then among the tiers that apply
// the one with the highest threshold. The base tier always applies; a threshold m applies only
// on a product sold at wholesale prices and for a quantity above m (a quantity of exactly m is
// not wholesale). Null when no tier applies.
POSPriceCandidate? _pickTier(
  List<POSPriceCandidate> rows,
  String categoryId,
  String salesChannelId,
  PriceQuoteInput input,
  bool Function(POSPriceCandidate) usable,
) {
  if (categoryId.isEmpty) return null;
  POSPriceCandidate? best;
  num bestTier = -1;
  final tiers = _newestPerTier(
    rows,
    categoryId,
    salesChannelId,
    input.productId,
    input.unitId,
    usable,
  );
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

// The usable lines of one category, channel ('' = every channel), product and unit ('' = the
// product's own) grouped by tier, the newest of each kept. A row's null channel or unit reads as ''.
Map<num, POSPriceCandidate> _newestPerTier(
  List<POSPriceCandidate> rows,
  String categoryId,
  String salesChannelId,
  String productId,
  String unitId,
  bool Function(POSPriceCandidate) usable,
) {
  final newest = <num, POSPriceCandidate>{};
  for (final r in rows) {
    if (r.categoryId != categoryId ||
        (r.salesChannelId ?? '') != salesChannelId) {
      continue;
    }
    if (r.productId != productId || (r.unitId ?? '') != unitId || !usable(r)) {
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
