// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'pos_promotion_offer.dart';

// **************************************************************************
// JsonSerializableGenerator
// **************************************************************************

PromotionOfferMinQty _$PromotionOfferMinQtyFromJson(
        Map<String, dynamic> json) =>
    PromotionOfferMinQty(
      need: json['need'] as num,
      have: json['have'] as num,
      productIds: (json['product_ids'] as List<dynamic>)
          .map((e) => e as String)
          .toList(),
      $type: json['code'] as String?,
    );

Map<String, dynamic> _$PromotionOfferMinQtyToJson(
        PromotionOfferMinQty instance) =>
    <String, dynamic>{
      'need': instance.need,
      'have': instance.have,
      'product_ids': instance.productIds,
      'code': instance.$type,
    };

PromotionOfferMinAmount _$PromotionOfferMinAmountFromJson(
        Map<String, dynamic> json) =>
    PromotionOfferMinAmount(
      need: json['need'] as num,
      have: json['have'] as num,
      $type: json['code'] as String?,
    );

Map<String, dynamic> _$PromotionOfferMinAmountToJson(
        PromotionOfferMinAmount instance) =>
    <String, dynamic>{
      'need': instance.need,
      'have': instance.have,
      'code': instance.$type,
    };

PromotionOfferNotCombinable _$PromotionOfferNotCombinableFromJson(
        Map<String, dynamic> json) =>
    PromotionOfferNotCombinable(
      promotionName: json['promotion_name'] as String,
      $type: json['code'] as String?,
    );

Map<String, dynamic> _$PromotionOfferNotCombinableToJson(
        PromotionOfferNotCombinable instance) =>
    <String, dynamic>{
      'promotion_name': instance.promotionName,
      'code': instance.$type,
    };

PromotionOfferAllNotCombinable _$PromotionOfferAllNotCombinableFromJson(
        Map<String, dynamic> json) =>
    PromotionOfferAllNotCombinable(
      $type: json['code'] as String?,
    );

Map<String, dynamic> _$PromotionOfferAllNotCombinableToJson(
        PromotionOfferAllNotCombinable instance) =>
    <String, dynamic>{
      'code': instance.$type,
    };

PromotionOfferOtherLine _$PromotionOfferOtherLineFromJson(
        Map<String, dynamic> json) =>
    PromotionOfferOtherLine(
      $type: json['code'] as String?,
    );

Map<String, dynamic> _$PromotionOfferOtherLineToJson(
        PromotionOfferOtherLine instance) =>
    <String, dynamic>{
      'code': instance.$type,
    };

PromotionOfferNotApplied _$PromotionOfferNotAppliedFromJson(
        Map<String, dynamic> json) =>
    PromotionOfferNotApplied(
      $type: json['code'] as String?,
    );

Map<String, dynamic> _$PromotionOfferNotAppliedToJson(
        PromotionOfferNotApplied instance) =>
    <String, dynamic>{
      'code': instance.$type,
    };

_PromotionOffer _$PromotionOfferFromJson(Map<String, dynamic> json) =>
    _PromotionOffer(
      promotionId: json['promotion_id'] as String,
      name: json['name'] as String,
      conditionNote: json['condition_note'] as String?,
      status: $enumDecode(_$PromotionOfferStatusEnumMap, json['status']),
      reason: json['reason'] == null
          ? null
          : PromotionOfferReason.fromJson(
              json['reason'] as Map<String, dynamic>),
    );

Map<String, dynamic> _$PromotionOfferToJson(_PromotionOffer instance) =>
    <String, dynamic>{
      'promotion_id': instance.promotionId,
      'name': instance.name,
      'condition_note': instance.conditionNote,
      'status': _$PromotionOfferStatusEnumMap[instance.status]!,
      'reason': instance.reason,
    };

const _$PromotionOfferStatusEnumMap = {
  PromotionOfferStatus.applied: 'APPLIED',
  PromotionOfferStatus.available: 'AVAILABLE',
  PromotionOfferStatus.unmet: 'UNMET',
  PromotionOfferStatus.blocked: 'BLOCKED',
};

_PromotionOffers _$PromotionOffersFromJson(Map<String, dynamic> json) =>
    _PromotionOffers(
      transaction: (json['transaction'] as List<dynamic>?)
              ?.map((e) => PromotionOffer.fromJson(e as Map<String, dynamic>))
              .toList() ??
          const <PromotionOffer>[],
      lines: (json['lines'] as Map<String, dynamic>?)?.map(
            (k, e) => MapEntry(
                k,
                (e as List<dynamic>)
                    .map((e) =>
                        PromotionOffer.fromJson(e as Map<String, dynamic>))
                    .toList()),
          ) ??
          const <String, List<PromotionOffer>>{},
      manual: (json['manual'] as List<dynamic>?)
              ?.map((e) => PromotionOffer.fromJson(e as Map<String, dynamic>))
              .toList() ??
          const <PromotionOffer>[],
    );

Map<String, dynamic> _$PromotionOffersToJson(_PromotionOffers instance) =>
    <String, dynamic>{
      'transaction': instance.transaction,
      'lines': instance.lines,
      'manual': instance.manual,
    };

_DiscountMark _$DiscountMarkFromJson(Map<String, dynamic> json) =>
    _DiscountMark(
      inUse: json['in_use'] as bool,
      offer: json['offer'] as bool,
    );

Map<String, dynamic> _$DiscountMarkToJson(_DiscountMark instance) =>
    <String, dynamic>{
      'in_use': instance.inUse,
      'offer': instance.offer,
    };
