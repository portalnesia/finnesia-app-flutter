// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'pos_bundle_serial.dart';

// **************************************************************************
// JsonSerializableGenerator
// **************************************************************************

_BundleSerialComponent _$BundleSerialComponentFromJson(
        Map<String, dynamic> json) =>
    _BundleSerialComponent(
      productId: json['productId'] as String,
      name: json['name'] as String,
      tracking: $enumDecode(_$SerialTrackingEnumMap, json['tracking']),
      perUnit: json['perUnit'] as num,
    );

Map<String, dynamic> _$BundleSerialComponentToJson(
        _BundleSerialComponent instance) =>
    <String, dynamic>{
      'productId': instance.productId,
      'name': instance.name,
      'tracking': _$SerialTrackingEnumMap[instance.tracking]!,
      'perUnit': instance.perUnit,
    };

const _$SerialTrackingEnumMap = {
  SerialTracking.unique: 'UNIQUE',
  SerialTracking.batch: 'BATCH',
};
