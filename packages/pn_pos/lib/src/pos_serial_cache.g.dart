// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'pos_serial_cache.dart';

// **************************************************************************
// JsonSerializableGenerator
// **************************************************************************

_SerialCache _$SerialCacheFromJson(Map<String, dynamic> json) => _SerialCache(
      numbers: (json['numbers'] as List<dynamic>)
          .map((e) => POSSerialNumber.fromJson(e as Map<String, dynamic>))
          .toList(),
      syncedAt: json['synced_at'] as String,
      warehouseId: json['warehouse_id'] as String?,
      products: (json['products'] as List<dynamic>?)
          ?.map((e) => POSSerialProduct.fromJson(e as Map<String, dynamic>))
          .toList(),
      bundles: (json['bundles'] as List<dynamic>?)
          ?.map((e) => POSSerialBundle.fromJson(e as Map<String, dynamic>))
          .toList(),
      required: json['required'] as bool?,
    );

Map<String, dynamic> _$SerialCacheToJson(_SerialCache instance) =>
    <String, dynamic>{
      'numbers': instance.numbers.map((e) => e.toJson()).toList(),
      'synced_at': instance.syncedAt,
      'warehouse_id': instance.warehouseId,
      'products': instance.products?.map((e) => e.toJson()).toList(),
      'bundles': instance.bundles?.map((e) => e.toJson()).toList(),
      'required': instance.required,
    };
