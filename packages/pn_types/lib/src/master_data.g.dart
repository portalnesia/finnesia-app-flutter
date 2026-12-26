// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'master_data.dart';

// **************************************************************************
// JsonSerializableGenerator
// **************************************************************************

_Contact _$ContactFromJson(Map<String, dynamic> json) => _Contact(
  id: json['id'] as String,
  name: json['name'] as String,
  code: json['code'] as String?,
  type: $enumDecodeNullable(
    _$ContactTypeEnumMap,
    json['type'],
    unknownValue: JsonKey.nullForUndefinedEnumValue,
  ),
  companyName: json['company_name'] as String?,
  email: json['email'] as String?,
  phone: json['phone'] as String?,
  priceCategoryId: json['price_category_id'] as String?,
  discountCategoryId: json['discount_category_id'] as String?,
  defaultDiscountFormula: json['default_discount_formula'] as String?,
  isActive: json['is_active'] as bool? ?? true,
  birthDate: json['birth_date'] as String?,
  gender: json['gender'] as String?,
  identityNumber: json['identity_number'] as String?,
);

Map<String, dynamic> _$ContactToJson(_Contact instance) => <String, dynamic>{
  'id': instance.id,
  'name': instance.name,
  'code': instance.code,
  'type': _$ContactTypeEnumMap[instance.type],
  'company_name': instance.companyName,
  'email': instance.email,
  'phone': instance.phone,
  'price_category_id': instance.priceCategoryId,
  'discount_category_id': instance.discountCategoryId,
  'default_discount_formula': instance.defaultDiscountFormula,
  'is_active': instance.isActive,
  'birth_date': instance.birthDate,
  'gender': instance.gender,
  'identity_number': instance.identityNumber,
};

const _$ContactTypeEnumMap = {
  ContactType.customer: 'CUSTOMER',
  ContactType.supplier: 'SUPPLIER',
  ContactType.sales: 'SALES',
};

_Unit _$UnitFromJson(Map<String, dynamic> json) => _Unit(
  id: json['id'] as String,
  name: json['name'] as String,
  symbol: json['symbol'] as String,
);

Map<String, dynamic> _$UnitToJson(_Unit instance) => <String, dynamic>{
  'id': instance.id,
  'name': instance.name,
  'symbol': instance.symbol,
};

_PaymentMethod _$PaymentMethodFromJson(Map<String, dynamic> json) =>
    _PaymentMethod(
      id: json['id'] as String,
      code: json['code'] as String,
      name: json['name'] as String,
      isBuiltin: json['is_builtin'] as bool? ?? false,
      showInPos: json['show_in_pos'] as bool? ?? true,
      isActive: json['is_active'] as bool? ?? true,
      sortOrder: (json['sort_order'] as num?)?.toInt() ?? 0,
    );

Map<String, dynamic> _$PaymentMethodToJson(_PaymentMethod instance) =>
    <String, dynamic>{
      'id': instance.id,
      'code': instance.code,
      'name': instance.name,
      'is_builtin': instance.isBuiltin,
      'show_in_pos': instance.showInPos,
      'is_active': instance.isActive,
      'sort_order': instance.sortOrder,
    };

_ChartOfAccount _$ChartOfAccountFromJson(Map<String, dynamic> json) =>
    _ChartOfAccount(
      id: json['id'] as String,
      code: json['code'] as String,
      name: json['name'] as String,
    );

Map<String, dynamic> _$ChartOfAccountToJson(_ChartOfAccount instance) =>
    <String, dynamic>{
      'id': instance.id,
      'code': instance.code,
      'name': instance.name,
    };
