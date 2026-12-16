// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'company_feature.dart';

// **************************************************************************
// JsonSerializableGenerator
// **************************************************************************

_CompanyFeature _$CompanyFeatureFromJson(Map<String, dynamic> json) =>
    _CompanyFeature(
      featureId: json['feature_id'] as String,
      isActive: json['is_active'] as bool? ?? true,
      expiredAt: json['expired_at'] == null
          ? null
          : DateTime.parse(json['expired_at'] as String),
    );

Map<String, dynamic> _$CompanyFeatureToJson(_CompanyFeature instance) =>
    <String, dynamic>{
      'feature_id': instance.featureId,
      'is_active': instance.isActive,
      'expired_at': instance.expiredAt?.toIso8601String(),
    };
