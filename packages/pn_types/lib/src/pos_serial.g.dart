// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'pos_serial.dart';

// **************************************************************************
// JsonSerializableGenerator
// **************************************************************************

_POSSerialNumber _$POSSerialNumberFromJson(Map<String, dynamic> json) =>
    _POSSerialNumber(
      serialNumberId: json['serial_number_id'] as String,
      productId: json['product_id'] as String,
      number: json['number'] as String,
      kind: $enumDecodeNullable(
        _$SerialTrackingEnumMap,
        json['kind'],
        unknownValue: JsonKey.nullForUndefinedEnumValue,
      ),
      quantity: json['quantity'] as num,
      expiryDate: json['expiry_date'] as String?,
      note: json['note'] as String?,
    );

Map<String, dynamic> _$POSSerialNumberToJson(_POSSerialNumber instance) =>
    <String, dynamic>{
      'serial_number_id': instance.serialNumberId,
      'product_id': instance.productId,
      'number': instance.number,
      'kind': _$SerialTrackingEnumMap[instance.kind],
      'quantity': instance.quantity,
      'expiry_date': instance.expiryDate,
      'note': instance.note,
    };

const _$SerialTrackingEnumMap = {
  SerialTracking.unique: 'UNIQUE',
  SerialTracking.batch: 'BATCH',
};

_POSSerialProduct _$POSSerialProductFromJson(Map<String, dynamic> json) =>
    _POSSerialProduct(
      productId: json['product_id'] as String,
      serialTracking: $enumDecodeNullable(
        _$SerialTrackingEnumMap,
        json['serial_tracking'],
        unknownValue: JsonKey.nullForUndefinedEnumValue,
      ),
    );

Map<String, dynamic> _$POSSerialProductToJson(_POSSerialProduct instance) =>
    <String, dynamic>{
      'product_id': instance.productId,
      'serial_tracking': _$SerialTrackingEnumMap[instance.serialTracking],
    };

_POSSerialBundleComponent _$POSSerialBundleComponentFromJson(
  Map<String, dynamic> json,
) => _POSSerialBundleComponent(
  productId: json['product_id'] as String,
  name: json['name'] as String? ?? '',
  serialTracking: $enumDecodeNullable(
    _$SerialTrackingEnumMap,
    json['serial_tracking'],
    unknownValue: JsonKey.nullForUndefinedEnumValue,
  ),
  quantity: json['quantity'] as num,
);

Map<String, dynamic> _$POSSerialBundleComponentToJson(
  _POSSerialBundleComponent instance,
) => <String, dynamic>{
  'product_id': instance.productId,
  'name': instance.name,
  'serial_tracking': _$SerialTrackingEnumMap[instance.serialTracking],
  'quantity': instance.quantity,
};

_POSSerialBundle _$POSSerialBundleFromJson(Map<String, dynamic> json) =>
    _POSSerialBundle(
      productId: json['product_id'] as String,
      components:
          (json['components'] as List<dynamic>?)
              ?.map(
                (e) => POSSerialBundleComponent.fromJson(
                  e as Map<String, dynamic>,
                ),
              )
              .toList() ??
          const <POSSerialBundleComponent>[],
    );

Map<String, dynamic> _$POSSerialBundleToJson(_POSSerialBundle instance) =>
    <String, dynamic>{
      'product_id': instance.productId,
      'components': instance.components.map((e) => e.toJson()).toList(),
    };

_POSSerialSyncResponse _$POSSerialSyncResponseFromJson(
  Map<String, dynamic> json,
) => _POSSerialSyncResponse(
  enabled: json['enabled'] as bool? ?? false,
  warehouseId: json['warehouse_id'] as String? ?? '',
  serialNumbers:
      (json['serial_numbers'] as List<dynamic>?)
          ?.map((e) => POSSerialNumber.fromJson(e as Map<String, dynamic>))
          .toList() ??
      const <POSSerialNumber>[],
  removedIds:
      (json['removed_ids'] as List<dynamic>?)
          ?.map((e) => e as String)
          .toList() ??
      const <String>[],
  products:
      (json['products'] as List<dynamic>?)
          ?.map((e) => POSSerialProduct.fromJson(e as Map<String, dynamic>))
          .toList() ??
      const <POSSerialProduct>[],
  bundles:
      (json['bundles'] as List<dynamic>?)
          ?.map((e) => POSSerialBundle.fromJson(e as Map<String, dynamic>))
          .toList() ??
      const <POSSerialBundle>[],
  syncedAt: json['synced_at'] as String? ?? '',
);

Map<String, dynamic> _$POSSerialSyncResponseToJson(
  _POSSerialSyncResponse instance,
) => <String, dynamic>{
  'enabled': instance.enabled,
  'warehouse_id': instance.warehouseId,
  'serial_numbers': instance.serialNumbers.map((e) => e.toJson()).toList(),
  'removed_ids': instance.removedIds,
  'products': instance.products.map((e) => e.toJson()).toList(),
  'bundles': instance.bundles.map((e) => e.toJson()).toList(),
  'synced_at': instance.syncedAt,
};

_POSSerialWarning _$POSSerialWarningFromJson(Map<String, dynamic> json) =>
    _POSSerialWarning(
      lineNo: (json['line_no'] as num).toInt(),
      productId: json['product_id'] as String? ?? '',
      number: json['number'] as String,
      code: json['code'] as String,
    );

Map<String, dynamic> _$POSSerialWarningToJson(_POSSerialWarning instance) =>
    <String, dynamic>{
      'line_no': instance.lineNo,
      'product_id': instance.productId,
      'number': instance.number,
      'code': instance.code,
    };

_POSSerialAssignmentInput _$POSSerialAssignmentInputFromJson(
  Map<String, dynamic> json,
) => _POSSerialAssignmentInput(
  number: json['number'] as String,
  quantity: json['quantity'] as num?,
);

Map<String, dynamic> _$POSSerialAssignmentInputToJson(
  _POSSerialAssignmentInput instance,
) => <String, dynamic>{
  'number': instance.number,
  'quantity': ?instance.quantity,
};

_POSSerialAssignment _$POSSerialAssignmentFromJson(Map<String, dynamic> json) =>
    _POSSerialAssignment(
      serialNumberId: json['serial_number_id'] as String?,
      number: json['number'] as String,
      kind: $enumDecodeNullable(
        _$SerialTrackingEnumMap,
        json['kind'],
        unknownValue: JsonKey.nullForUndefinedEnumValue,
      ),
      quantity: json['quantity'] as num? ?? 1,
      expiryDate: json['expiry_date'] as String?,
      note: json['note'] as String?,
      fillingId: json['filling_id'] as String?,
      productId: json['product_id'] as String?,
      productName: json['product_name'] as String?,
    );

Map<String, dynamic> _$POSSerialAssignmentToJson(
  _POSSerialAssignment instance,
) => <String, dynamic>{
  'serial_number_id': instance.serialNumberId,
  'number': instance.number,
  'kind': _$SerialTrackingEnumMap[instance.kind],
  'quantity': instance.quantity,
  'expiry_date': instance.expiryDate,
  'note': instance.note,
  'filling_id': instance.fillingId,
  'product_id': instance.productId,
  'product_name': instance.productName,
};

_SerialNumberRestriction _$SerialNumberRestrictionFromJson(
  Map<String, dynamic> json,
) => _SerialNumberRestriction(required: json['required'] as bool?);

Map<String, dynamic> _$SerialNumberRestrictionToJson(
  _SerialNumberRestriction instance,
) => <String, dynamic>{'required': instance.required};

_RestrictionPreference _$RestrictionPreferenceFromJson(
  Map<String, dynamic> json,
) => _RestrictionPreference(
  serialNumber: json['serial_number'] == null
      ? const SerialNumberRestriction()
      : SerialNumberRestriction.fromJson(
          json['serial_number'] as Map<String, dynamic>,
        ),
);

Map<String, dynamic> _$RestrictionPreferenceToJson(
  _RestrictionPreference instance,
) => <String, dynamic>{'serial_number': instance.serialNumber};

_CompanyPreference _$CompanyPreferenceFromJson(Map<String, dynamic> json) =>
    _CompanyPreference(
      restriction: json['restriction'] == null
          ? const RestrictionPreference()
          : RestrictionPreference.fromJson(
              json['restriction'] as Map<String, dynamic>,
            ),
    );

Map<String, dynamic> _$CompanyPreferenceToJson(_CompanyPreference instance) =>
    <String, dynamic>{'restriction': instance.restriction};
