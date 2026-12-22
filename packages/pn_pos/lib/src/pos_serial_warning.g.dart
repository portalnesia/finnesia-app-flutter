// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'pos_serial_warning.dart';

// **************************************************************************
// JsonSerializableGenerator
// **************************************************************************

_SerialWarningEntry _$SerialWarningEntryFromJson(Map<String, dynamic> json) =>
    _SerialWarningEntry(
      companyId: json['company_id'] as String,
      clientRef: json['client_ref'] as String,
      saleId: json['sale_id'] as String?,
      saleNumber: json['sale_number'] as String?,
      paidAt: json['paid_at'] as String,
      itemNames: (json['item_names'] as List<dynamic>?)
              ?.map((e) => e as String)
              .toList() ??
          const <String>[],
      warnings: (json['warnings'] as List<dynamic>)
          .map((e) => POSSerialWarning.fromJson(e as Map<String, dynamic>))
          .toList(),
      activityLinkWarning: json['activity_link_warning'] as String?,
    );

Map<String, dynamic> _$SerialWarningEntryToJson(_SerialWarningEntry instance) =>
    <String, dynamic>{
      'company_id': instance.companyId,
      'client_ref': instance.clientRef,
      'sale_id': instance.saleId,
      'sale_number': instance.saleNumber,
      'paid_at': instance.paidAt,
      'item_names': instance.itemNames,
      'warnings': instance.warnings.map((e) => e.toJson()).toList(),
      'activity_link_warning': instance.activityLinkWarning,
    };
