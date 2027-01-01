// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'pos_promotion.dart';

// **************************************************************************
// JsonSerializableGenerator
// **************************************************************************

_POSPromotionTargets _$POSPromotionTargetsFromJson(
  Map<String, dynamic> json,
) => _POSPromotionTargets(
  scope: json['scope'] as String? ?? '',
  products:
      (json['products'] as List<dynamic>?)?.map((e) => e as String).toList() ??
      const <String>[],
  categories:
      (json['categories'] as List<dynamic>?)
          ?.map((e) => e as String)
          .toList() ??
      const <String>[],
  brands:
      (json['brands'] as List<dynamic>?)?.map((e) => e as String).toList() ??
      const <String>[],
  exProducts:
      (json['ex_products'] as List<dynamic>?)
          ?.map((e) => e as String)
          .toList() ??
      const <String>[],
  exCategories:
      (json['ex_categories'] as List<dynamic>?)
          ?.map((e) => e as String)
          .toList() ??
      const <String>[],
  exBrands:
      (json['ex_brands'] as List<dynamic>?)?.map((e) => e as String).toList() ??
      const <String>[],
);

Map<String, dynamic> _$POSPromotionTargetsToJson(
  _POSPromotionTargets instance,
) => <String, dynamic>{
  'scope': instance.scope,
  'products': instance.products,
  'categories': instance.categories,
  'brands': instance.brands,
  'ex_products': instance.exProducts,
  'ex_categories': instance.exCategories,
  'ex_brands': instance.exBrands,
};

_POSPromotionMonthDayRange _$POSPromotionMonthDayRangeFromJson(
  Map<String, dynamic> json,
) => _POSPromotionMonthDayRange(
  from: (json['from'] as num).toInt(),
  to: (json['to'] as num).toInt(),
);

Map<String, dynamic> _$POSPromotionMonthDayRangeToJson(
  _POSPromotionMonthDayRange instance,
) => <String, dynamic>{'from': instance.from, 'to': instance.to};

_POSPromotionSchedule _$POSPromotionScheduleFromJson(
  Map<String, dynamic> json,
) => _POSPromotionSchedule(
  startAt: json['start_at'] as String?,
  endAt: json['end_at'] as String?,
  daysOfWeek:
      (json['days_of_week'] as List<dynamic>?)
          ?.map((e) => (e as num).toInt())
          .toList() ??
      const <int>[],
  monthDayRanges:
      (json['month_day_ranges'] as List<dynamic>?)
          ?.map(
            (e) =>
                POSPromotionMonthDayRange.fromJson(e as Map<String, dynamic>),
          )
          .toList() ??
      const <POSPromotionMonthDayRange>[],
  timeFrom: json['time_from'] as String?,
  timeTo: json['time_to'] as String?,
  channelPos: json['channel_pos'] as bool? ?? false,
  channelSales: json['channel_sales'] as bool? ?? false,
  branchIds:
      (json['branch_ids'] as List<dynamic>?)
          ?.map((e) => e as String)
          .toList() ??
      const <String>[],
  outletIds:
      (json['outlet_ids'] as List<dynamic>?)
          ?.map((e) => e as String)
          .toList() ??
      const <String>[],
  salesChannelIds:
      (json['sales_channel_ids'] as List<dynamic>?)
          ?.map((e) => e as String)
          .toList() ??
      const <String>[],
);

Map<String, dynamic> _$POSPromotionScheduleToJson(
  _POSPromotionSchedule instance,
) => <String, dynamic>{
  'start_at': instance.startAt,
  'end_at': instance.endAt,
  'days_of_week': instance.daysOfWeek,
  'month_day_ranges': instance.monthDayRanges,
  'time_from': instance.timeFrom,
  'time_to': instance.timeTo,
  'channel_pos': instance.channelPos,
  'channel_sales': instance.channelSales,
  'branch_ids': instance.branchIds,
  'outlet_ids': instance.outletIds,
  'sales_channel_ids': instance.salesChannelIds,
};

_POSPromotionRule _$POSPromotionRuleFromJson(
  Map<String, dynamic> json,
) => _POSPromotionRule(
  id: json['id'] as String? ?? '',
  code: json['code'] as String? ?? '',
  name: json['name'] as String? ?? '',
  priority: (json['priority'] as num?)?.toInt() ?? 0,
  isStackable: json['is_stackable'] as bool? ?? false,
  allowOtherDiscounts: json['allow_other_discounts'] as bool? ?? true,
  isManual: json['is_manual'] as bool? ?? false,
  conditionType: json['condition_type'] as String? ?? '',
  conditionNote: json['condition_note'] as String?,
  minQty: json['min_qty'] as num? ?? 0,
  minAmount: json['min_amount'] as num? ?? 0,
  isMultiple: json['is_multiple'] as bool? ?? false,
  resultType: json['result_type'] as String? ?? '',
  formula: json['formula'] as String? ?? '',
  maxDiscountedQty: json['max_discounted_qty'] as num? ?? 0,
  condition: json['condition'] == null
      ? const POSPromotionTargets()
      : POSPromotionTargets.fromJson(json['condition'] as Map<String, dynamic>),
  result: json['result'] == null
      ? const POSPromotionTargets()
      : POSPromotionTargets.fromJson(json['result'] as Map<String, dynamic>),
  schedule: json['schedule'] == null
      ? const POSPromotionSchedule()
      : POSPromotionSchedule.fromJson(json['schedule'] as Map<String, dynamic>),
);

Map<String, dynamic> _$POSPromotionRuleToJson(_POSPromotionRule instance) =>
    <String, dynamic>{
      'id': instance.id,
      'code': instance.code,
      'name': instance.name,
      'priority': instance.priority,
      'is_stackable': instance.isStackable,
      'allow_other_discounts': instance.allowOtherDiscounts,
      'is_manual': instance.isManual,
      'condition_type': instance.conditionType,
      'condition_note': instance.conditionNote,
      'min_qty': instance.minQty,
      'min_amount': instance.minAmount,
      'is_multiple': instance.isMultiple,
      'result_type': instance.resultType,
      'formula': instance.formula,
      'max_discounted_qty': instance.maxDiscountedQty,
      'condition': instance.condition,
      'result': instance.result,
      'schedule': instance.schedule,
    };

_POSPromotionSyncResponse _$POSPromotionSyncResponseFromJson(
  Map<String, dynamic> json,
) => _POSPromotionSyncResponse(
  enabled: json['enabled'] as bool? ?? false,
  syncedAt: json['synced_at'] as String? ?? '',
  branchId: json['branch_id'] as String? ?? '',
  outletId: json['outlet_id'] as String? ?? '',
  promotions:
      (json['promotions'] as List<dynamic>?)
          ?.map((e) => POSPromotionRule.fromJson(e as Map<String, dynamic>))
          .toList() ??
      const <POSPromotionRule>[],
);

Map<String, dynamic> _$POSPromotionSyncResponseToJson(
  _POSPromotionSyncResponse instance,
) => <String, dynamic>{
  'enabled': instance.enabled,
  'synced_at': instance.syncedAt,
  'branch_id': instance.branchId,
  'outlet_id': instance.outletId,
  'promotions': instance.promotions,
};

_POSPriceCandidate _$POSPriceCandidateFromJson(Map<String, dynamic> json) =>
    _POSPriceCandidate(
      categoryId: json['category_id'] as String? ?? '',
      adjustmentId: json['adjustment_id'] as String? ?? '',
      number: json['number'] as String? ?? '',
      effectiveDate: json['effective_date'] as String? ?? '',
      createdAt: json['created_at'] as String? ?? '',
      productId: json['product_id'] as String? ?? '',
      minQty: json['min_qty'] as num?,
      price: json['price'] as num?,
      minPrice: json['min_price'] as num?,
      discountFormula: json['discount_formula'] as String?,
      salesChannelId: json['sales_channel_id'] as String?,
      unitId: json['unit_id'] as String?,
    );

Map<String, dynamic> _$POSPriceCandidateToJson(_POSPriceCandidate instance) =>
    <String, dynamic>{
      'category_id': instance.categoryId,
      'adjustment_id': instance.adjustmentId,
      'number': instance.number,
      'effective_date': instance.effectiveDate,
      'created_at': instance.createdAt,
      'product_id': instance.productId,
      'min_qty': instance.minQty,
      'price': instance.price,
      'min_price': instance.minPrice,
      'discount_formula': instance.discountFormula,
      'sales_channel_id': instance.salesChannelId,
      'unit_id': ?instance.unitId,
    };

_POSSalesCategoryItem _$POSSalesCategoryItemFromJson(
  Map<String, dynamic> json,
) => _POSSalesCategoryItem(
  id: json['id'] as String,
  name: json['name'] as String? ?? '',
);

Map<String, dynamic> _$POSSalesCategoryItemToJson(
  _POSSalesCategoryItem instance,
) => <String, dynamic>{'id': instance.id, 'name': instance.name};

_POSSalesChannelItem _$POSSalesChannelItemFromJson(Map<String, dynamic> json) =>
    _POSSalesChannelItem(
      id: json['id'] as String,
      name: json['name'] as String? ?? '',
      isSystem: json['is_system'] as bool? ?? false,
    );

Map<String, dynamic> _$POSSalesChannelItemToJson(
  _POSSalesChannelItem instance,
) => <String, dynamic>{
  'id': instance.id,
  'name': instance.name,
  'is_system': instance.isSystem,
};

_POSPriceAdjustmentSyncResponse _$POSPriceAdjustmentSyncResponseFromJson(
  Map<String, dynamic> json,
) => _POSPriceAdjustmentSyncResponse(
  enabled: json['enabled'] as bool? ?? false,
  syncedAt: json['synced_at'] as String? ?? '',
  branchId: json['branch_id'] as String? ?? '',
  generalCategoryId: json['general_category_id'] as String? ?? '',
  salesCategories:
      (json['sales_categories'] as List<dynamic>?)
          ?.map((e) => POSSalesCategoryItem.fromJson(e as Map<String, dynamic>))
          .toList() ??
      const <POSSalesCategoryItem>[],
  priceRows:
      (json['price_rows'] as List<dynamic>?)
          ?.map((e) => POSPriceCandidate.fromJson(e as Map<String, dynamic>))
          .toList() ??
      const <POSPriceCandidate>[],
  discountRows:
      (json['discount_rows'] as List<dynamic>?)
          ?.map((e) => POSPriceCandidate.fromJson(e as Map<String, dynamic>))
          .toList() ??
      const <POSPriceCandidate>[],
  salesChannels:
      (json['sales_channels'] as List<dynamic>?)
          ?.map((e) => POSSalesChannelItem.fromJson(e as Map<String, dynamic>))
          .toList() ??
      const <POSSalesChannelItem>[],
  defaultSalesChannelId: json['default_sales_channel_id'] as String? ?? '',
);

Map<String, dynamic> _$POSPriceAdjustmentSyncResponseToJson(
  _POSPriceAdjustmentSyncResponse instance,
) => <String, dynamic>{
  'enabled': instance.enabled,
  'synced_at': instance.syncedAt,
  'branch_id': instance.branchId,
  'general_category_id': instance.generalCategoryId,
  'sales_categories': instance.salesCategories,
  'price_rows': instance.priceRows,
  'discount_rows': instance.discountRows,
  'sales_channels': instance.salesChannels,
  'default_sales_channel_id': instance.defaultSalesChannelId,
};

_POSDiscountOverride _$POSDiscountOverrideFromJson(Map<String, dynamic> json) =>
    _POSDiscountOverride(
      kind: $enumDecode(_$POSDiscountOverrideKindEnumMap, json['kind']),
      lineNo: (json['line_no'] as num?)?.toInt(),
      promotionId: json['promotion_id'] as String?,
      before: json['before'] as String?,
      after: json['after'] as String?,
    );

Map<String, dynamic> _$POSDiscountOverrideToJson(
  _POSDiscountOverride instance,
) => <String, dynamic>{
  'kind': _$POSDiscountOverrideKindEnumMap[instance.kind]!,
  'line_no': instance.lineNo,
  'promotion_id': instance.promotionId,
  'before': instance.before,
  'after': instance.after,
};

const _$POSDiscountOverrideKindEnumMap = {
  POSDiscountOverrideKind.promotion: 'PROMOTION',
  POSDiscountOverrideKind.initialDiscount: 'INITIAL_DISCOUNT',
};

_POSAppliedPromotionInput _$POSAppliedPromotionInputFromJson(
  Map<String, dynamic> json,
) => _POSAppliedPromotionInput(
  promotionId: json['promotion_id'] as String,
  formula: json['formula'] as String,
  amount: json['amount'] as num?,
);

Map<String, dynamic> _$POSAppliedPromotionInputToJson(
  _POSAppliedPromotionInput instance,
) => <String, dynamic>{
  'promotion_id': instance.promotionId,
  'formula': instance.formula,
  'amount': ?instance.amount,
};
