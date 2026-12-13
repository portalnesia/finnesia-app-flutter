// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'pos_cart.dart';

// **************************************************************************
// JsonSerializableGenerator
// **************************************************************************

_AppliedLinePromo _$AppliedLinePromoFromJson(Map<String, dynamic> json) =>
    _AppliedLinePromo(
      promotionId: json['promotion_id'] as String,
      name: json['name'] as String,
      formula: json['formula'] as String,
      sequence: (json['sequence'] as num).toInt(),
      discountAmount: json['discount_amount'] as num,
      allowOtherDiscounts: json['allow_other_discounts'] as bool,
    );

Map<String, dynamic> _$AppliedLinePromoToJson(_AppliedLinePromo instance) =>
    <String, dynamic>{
      'promotion_id': instance.promotionId,
      'name': instance.name,
      'formula': instance.formula,
      'sequence': instance.sequence,
      'discount_amount': instance.discountAmount,
      'allow_other_discounts': instance.allowOtherDiscounts,
    };

_LineInitialDiscount _$LineInitialDiscountFromJson(Map<String, dynamic> json) =>
    _LineInitialDiscount(
      formula: json['formula'] as String,
      source: $enumDecode(_$POSInitialDiscountSourceEnumMap, json['source']),
      label: json['label'] as String,
    );

Map<String, dynamic> _$LineInitialDiscountToJson(
        _LineInitialDiscount instance) =>
    <String, dynamic>{
      'formula': instance.formula,
      'source': _$POSInitialDiscountSourceEnumMap[instance.source]!,
      'label': instance.label,
    };

const _$POSInitialDiscountSourceEnumMap = {
  POSInitialDiscountSource.adjustment: 'ADJUSTMENT',
  POSInitialDiscountSource.customer: 'CUSTOMER',
  POSInitialDiscountSource.product: 'PRODUCT',
};

_CartDiscountOverride _$CartDiscountOverrideFromJson(
        Map<String, dynamic> json) =>
    _CartDiscountOverride(
      kind: $enumDecode(_$POSDiscountOverrideKindEnumMap, json['kind']),
      lineId: json['line_id'] as String?,
      promotionId: json['promotion_id'] as String?,
      before: json['before'] as String?,
      after: json['after'] as String?,
    );

Map<String, dynamic> _$CartDiscountOverrideToJson(
        _CartDiscountOverride instance) =>
    <String, dynamic>{
      'kind': _$POSDiscountOverrideKindEnumMap[instance.kind]!,
      'line_id': instance.lineId,
      'promotion_id': instance.promotionId,
      'before': instance.before,
      'after': instance.after,
    };

const _$POSDiscountOverrideKindEnumMap = {
  POSDiscountOverrideKind.promotion: 'PROMOTION',
  POSDiscountOverrideKind.initialDiscount: 'INITIAL_DISCOUNT',
};

_AppliedTransactionPromo _$AppliedTransactionPromoFromJson(
        Map<String, dynamic> json) =>
    _AppliedTransactionPromo(
      promotionId: json['promotion_id'] as String,
      name: json['name'] as String,
      formula: json['formula'] as String,
      sequence: (json['sequence'] as num).toInt(),
      discountAmount: json['discount_amount'] as num,
      allowOtherDiscounts: json['allow_other_discounts'] as bool?,
    );

Map<String, dynamic> _$AppliedTransactionPromoToJson(
        _AppliedTransactionPromo instance) =>
    <String, dynamic>{
      'promotion_id': instance.promotionId,
      'name': instance.name,
      'formula': instance.formula,
      'sequence': instance.sequence,
      'discount_amount': instance.discountAmount,
      'allow_other_discounts': instance.allowOtherDiscounts,
    };
