/*
 * Copyright (c) Portalnesia - All Rights Reserved
 * Unauthorized copying of this file, via any medium is strictly prohibited
 * Proprietary and confidential
 * Written by Putu Aditya <aditya@portalnesia.com>
 */

// ignore_for_file: invalid_annotation_target (freezed reads json_serializable's options from the factory constructor, which is the pattern its docs prescribe)

/// What a POS device syncs to price promotions and customer prices offline.
///
/// Ported from `finnesia-monorepo/packages/types/src/pos-promotion.ts`, which mirrors
/// `apps/api/internal/dto/pos_promotion.go`. The keys of a rule, its targets, its schedule and a
/// price row are the keys of the shared `discount-cases.json` (sections `promotions.evaluate`,
/// `promotions.schedule` and `price_resolution`), so the engines read the sync data exactly as
/// they read the fixture.
///
/// Every field has a zero default: the fixture leaves out fields that are zero, and the engine
/// reads a missing field as zero (`promoRuleFromSync` in the source).
library;

import 'package:freezed_annotation/freezed_annotation.dart';

part 'pos_promotion.freezed.dart';
part 'pos_promotion.g.dart';

/// What a condition looks at, or what a result gives the discount to. Lists are ids.
@freezed
abstract class POSPromotionTargets with _$POSPromotionTargets {
  const factory POSPromotionTargets({
    /// `ALL` or `SELECTED`.
    @Default('') String scope,
    @Default(<String>[]) List<String> products,

    /// Already holds every descendant of a named category.
    @Default(<String>[]) List<String> categories,
    @Default(<String>[]) List<String> brands,
    @JsonKey(name: 'ex_products') @Default(<String>[]) List<String> exProducts,
    @JsonKey(name: 'ex_categories')
    @Default(<String>[])
    List<String> exCategories,
    @JsonKey(name: 'ex_brands') @Default(<String>[]) List<String> exBrands,
  }) = _POSPromotionTargets;

  factory POSPromotionTargets.fromJson(Map<String, dynamic> json) =>
      _$POSPromotionTargetsFromJson(json);
}

/// Days of the month a promotion runs, both ends included.
@freezed
abstract class POSPromotionMonthDayRange with _$POSPromotionMonthDayRange {
  const factory POSPromotionMonthDayRange({
    required int from,
    required int to,
  }) = _POSPromotionMonthDayRange;

  factory POSPromotionMonthDayRange.fromJson(Map<String, dynamic> json) =>
      _$POSPromotionMonthDayRangeFromJson(json);
}

/// When and where a promotion applies; null and empty lists are no limit.
@freezed
abstract class POSPromotionSchedule with _$POSPromotionSchedule {
  const factory POSPromotionSchedule({
    /// YYYY-MM-DD
    @JsonKey(name: 'start_at') String? startAt,

    /// YYYY-MM-DD
    @JsonKey(name: 'end_at') String? endAt,

    /// ISO weekdays, 1 Monday to 7 Sunday.
    @JsonKey(name: 'days_of_week') @Default(<int>[]) List<int> daysOfWeek,
    @JsonKey(name: 'month_day_ranges')
    @Default(<POSPromotionMonthDayRange>[])
    List<POSPromotionMonthDayRange> monthDayRanges,

    /// HH:MM or HH:MM:SS; from after to runs past midnight. Only the till knows the hour.
    @JsonKey(name: 'time_from') String? timeFrom,
    @JsonKey(name: 'time_to') String? timeTo,
    @JsonKey(name: 'channel_pos') @Default(false) bool channelPos,
    @JsonKey(name: 'channel_sales') @Default(false) bool channelSales,
    @JsonKey(name: 'branch_ids') @Default(<String>[]) List<String> branchIds,
    @JsonKey(name: 'outlet_ids') @Default(<String>[]) List<String> outletIds,

    /// The sales channels (Saluran Penjualan) the promotion is limited to; empty or absent is
    /// every channel. Only sent with `?sales_channels=1`.
    @JsonKey(name: 'sales_channel_ids')
    @Default(<String>[])
    List<String> salesChannelIds,
  }) = _POSPromotionSchedule;

  factory POSPromotionSchedule.fromJson(Map<String, dynamic> json) =>
      _$POSPromotionScheduleFromJson(json);
}

/// One promotion as the engine reads it. `min_qty`, `min_amount` and `max_discounted_qty` are 0
/// when not set.
@freezed
abstract class POSPromotionRule with _$POSPromotionRule {
  const factory POSPromotionRule({
    @Default('') String id,
    @Default('') String code,
    @Default('') String name,

    /// Higher first.
    @Default(0) int priority,
    @JsonKey(name: 'is_stackable') @Default(false) bool isStackable,

    /// Missing reads as true, as the web reads it (`allow_other_discounts !== false`): a server
    /// that does not send the flag must not lock every promoted line against other discounts.
    @JsonKey(name: 'allow_other_discounts')
    @Default(true)
    bool allowOtherDiscounts,

    /// A promotion the cashier picks by hand ("Promo Transaksi"); [conditionNote] tells what to
    /// check.
    @JsonKey(name: 'is_manual') @Default(false) bool isManual,
    @JsonKey(name: 'condition_type') @Default('') String conditionType,
    @JsonKey(name: 'condition_note') String? conditionNote,
    @JsonKey(name: 'min_qty') @Default(0) num minQty,
    @JsonKey(name: 'min_amount') @Default(0) num minAmount,
    @JsonKey(name: 'is_multiple') @Default(false) bool isMultiple,
    @JsonKey(name: 'result_type') @Default('') String resultType,

    /// Canonical step formula ("100", "10", "#5000").
    @Default('') String formula,
    @JsonKey(name: 'max_discounted_qty') @Default(0) num maxDiscountedQty,
    @Default(POSPromotionTargets()) POSPromotionTargets condition,
    @Default(POSPromotionTargets()) POSPromotionTargets result,
    @Default(POSPromotionSchedule()) POSPromotionSchedule schedule,
  }) = _POSPromotionRule;

  factory POSPromotionRule.fromJson(Map<String, dynamic> json) =>
      _$POSPromotionRuleFromJson(json);
}

/// `GET /api/v1/pos/promotions?outlet_id=`
@freezed
abstract class POSPromotionSyncResponse with _$POSPromotionSyncResponse {
  const factory POSPromotionSyncResponse({
    /// false while the promotions add-on is off: the list is empty and the device clears its
    /// cache.
    @Default(false) bool enabled,

    /// RFC3339
    @JsonKey(name: 'synced_at') @Default('') String syncedAt,
    @JsonKey(name: 'branch_id') @Default('') String branchId,
    @JsonKey(name: 'outlet_id') @Default('') String outletId,
    @Default(<POSPromotionRule>[]) List<POSPromotionRule> promotions,
  }) = _POSPromotionSyncResponse;

  factory POSPromotionSyncResponse.fromJson(Map<String, dynamic> json) =>
      _$POSPromotionSyncResponseFromJson(json);
}

/// One price or discount adjustment line.
@freezed
abstract class POSPriceCandidate with _$POSPriceCandidate {
  const factory POSPriceCandidate({
    @JsonKey(name: 'category_id') @Default('') String categoryId,
    @JsonKey(name: 'adjustment_id') @Default('') String adjustmentId,
    @Default('') String number,

    /// YYYY-MM-DD; the device keeps rows effective on or before the sale's date.
    @JsonKey(name: 'effective_date') @Default('') String effectiveDate,

    /// RFC3339Nano, UTC.
    @JsonKey(name: 'created_at') @Default('') String createdAt,
    @JsonKey(name: 'product_id') @Default('') String productId,

    /// null is the base tier; m applies above m (wholesale).
    @JsonKey(name: 'min_qty') num? minQty,
    num? price,
    @JsonKey(name: 'min_price') num? minPrice,

    /// Canonical step formula on a discount row.
    @JsonKey(name: 'discount_formula') String? discountFormula,

    /// The sales channel the row is limited to; null or absent is every channel. Only sent to a
    /// device that asks with `?sales_channels=1`; without it the rows of a channel are left out.
    @JsonKey(name: 'sales_channel_id') String? salesChannelId,

    /// The unit the row prices; null or absent is the product's own. Only sent to a device that
    /// asks with `?units=1`.
    @JsonKey(name: 'unit_id', includeIfNull: false) String? unitId,
  }) = _POSPriceCandidate;

  factory POSPriceCandidate.fromJson(Map<String, dynamic> json) =>
      _$POSPriceCandidateFromJson(json);
}

@freezed
abstract class POSSalesCategoryItem with _$POSSalesCategoryItem {
  const factory POSSalesCategoryItem({
    required String id,
    @Default('') String name,
  }) = _POSSalesCategoryItem;

  factory POSSalesCategoryItem.fromJson(Map<String, dynamic> json) =>
      _$POSSalesCategoryItemFromJson(json);
}

/// A sales channel the till may pick.
@freezed
abstract class POSSalesChannelItem with _$POSSalesChannelItem {
  const factory POSSalesChannelItem({
    required String id,
    @Default('') String name,
    @JsonKey(name: 'is_system') @Default(false) bool isSystem,
  }) = _POSSalesChannelItem;

  factory POSSalesChannelItem.fromJson(Map<String, dynamic> json) =>
      _$POSSalesChannelItemFromJson(json);
}

/// `GET /api/v1/pos/price-adjustments?outlet_id=`
@freezed
abstract class POSPriceAdjustmentSyncResponse
    with _$POSPriceAdjustmentSyncResponse {
  const factory POSPriceAdjustmentSyncResponse({
    /// false while the customer pricing add-on is off: every list is empty.
    @Default(false) bool enabled,
    @JsonKey(name: 'synced_at') @Default('') String syncedAt,
    @JsonKey(name: 'branch_id') @Default('') String branchId,

    /// The company's "Umum" sales category: a customer without a category, or no customer.
    @JsonKey(name: 'general_category_id') @Default('') String generalCategoryId,
    @JsonKey(name: 'sales_categories')
    @Default(<POSSalesCategoryItem>[])
    List<POSSalesCategoryItem> salesCategories,
    @JsonKey(name: 'price_rows')
    @Default(<POSPriceCandidate>[])
    List<POSPriceCandidate> priceRows,
    @JsonKey(name: 'discount_rows')
    @Default(<POSPriceCandidate>[])
    List<POSPriceCandidate> discountRows,

    /// The company's live sales channels; only with `?sales_channels=1`.
    @JsonKey(name: 'sales_channels')
    @Default(<POSSalesChannelItem>[])
    List<POSSalesChannelItem> salesChannels,

    /// The outlet's default channel, else the id of Langsung; only with `?sales_channels=1`.
    @JsonKey(name: 'default_sales_channel_id')
    @Default('')
    String defaultSalesChannelId,
  }) = _POSPriceAdjustmentSyncResponse;

  factory POSPriceAdjustmentSyncResponse.fromJson(Map<String, dynamic> json) =>
      _$POSPriceAdjustmentSyncResponseFromJson(json);
}

/// Where a POS line's starting discount came from.
@JsonEnum(valueField: 'wire')
enum POSInitialDiscountSource {
  /// A discount row of a price adjustment for the customer's sales category.
  adjustment('ADJUSTMENT'),

  /// The customer's own default discount.
  customer('CUSTOMER'),

  /// The item's own default discount.
  product('PRODUCT');

  const POSInitialDiscountSource(this.wire);

  final String wire;

  static POSInitialDiscountSource? tryParse(String? wire) {
    for (final s in values) {
      if (s.wire == wire) return s;
    }
    return null;
  }
}

/// What a [POSDiscountOverride] changed.
@JsonEnum(valueField: 'wire')
enum POSDiscountOverrideKind {
  promotion('PROMOTION'),
  initialDiscount('INITIAL_DISCOUNT');

  const POSDiscountOverrideKind(this.wire);

  final String wire;
}

/// A promotion taken off, or a starting discount changed or removed, at the till; logged with
/// the sale.
@freezed
abstract class POSDiscountOverride with _$POSDiscountOverride {
  const factory POSDiscountOverride({
    required POSDiscountOverrideKind kind,

    /// 1-based checkout line; null for a transaction promotion. Required for INITIAL_DISCOUNT.
    @JsonKey(name: 'line_no') int? lineNo,

    /// Required for PROMOTION.
    @JsonKey(name: 'promotion_id') String? promotionId,
    String? before,

    /// null when the discount was removed.
    String? after,
  }) = _POSDiscountOverride;

  factory POSDiscountOverride.fromJson(Map<String, dynamic> json) =>
      _$POSDiscountOverrideFromJson(json);
}

/// One promotion of a checkout line or of the whole sale, in the order it applies.
/// `AppliedPromotionInput` in `packages/types/src/promotion.ts`.
@freezed
abstract class POSAppliedPromotionInput with _$POSAppliedPromotionInput {
  const factory POSAppliedPromotionInput({
    @JsonKey(name: 'promotion_id') required String promotionId,
    required String formula,

    /// On a transaction promotion only: what the till took off with it (the engine reads only the
    /// items without a promotion that combines with no other). The server posts it, capped between
    /// 0 and what the formula takes off the whole sale; left out (a line promotion, or a sale queued
    /// before this field), the server works it out on the whole sale.
    @JsonKey(includeIfNull: false) num? amount,
  }) = _POSAppliedPromotionInput;

  factory POSAppliedPromotionInput.fromJson(Map<String, dynamic> json) =>
      _$POSAppliedPromotionInputFromJson(json);
}
