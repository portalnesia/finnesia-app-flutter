// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'product.dart';

// **************************************************************************
// JsonSerializableGenerator
// **************************************************************************

_ProductTax _$ProductTaxFromJson(Map<String, dynamic> json) =>
    _ProductTax(id: json['id'] as String, rate: json['rate'] as num);

Map<String, dynamic> _$ProductTaxToJson(_ProductTax instance) =>
    <String, dynamic>{'id': instance.id, 'rate': instance.rate};

_ProductUnit _$ProductUnitFromJson(Map<String, dynamic> json) => _ProductUnit(
  id: json['id'] as String?,
  conversionRatio: json['conversion_ratio'] as num? ?? 1,
);

Map<String, dynamic> _$ProductUnitToJson(_ProductUnit instance) =>
    <String, dynamic>{
      'id': instance.id,
      'conversion_ratio': instance.conversionRatio,
    };

_Product _$ProductFromJson(Map<String, dynamic> json) => _Product(
  id: json['id'] as String,
  name: json['name'] as String,
  sku: json['sku'] as String?,
  barcode: json['barcode'] as String?,
  unitId: json['unit_id'] as String,
  sellPrice: json['sell_price'] as num?,
  type: $enumDecodeNullable(
    _$ProductTypeEnumMap,
    json['type'],
    unknownValue: JsonKey.nullForUndefinedEnumValue,
  ),
  category: json['category'] == null
      ? null
      : Category.fromJson(json['category'] as Map<String, dynamic>),
  image: json['image'] == null
      ? null
      : FileRef.fromJson(json['image'] as Map<String, dynamic>),
  taxId: json['tax_id'] as String?,
  tax: json['tax'] == null
      ? null
      : ProductTax.fromJson(json['tax'] as Map<String, dynamic>),
  isActive: json['is_active'] as bool?,
  categoryId: json['category_id'] as String?,
  merekId: json['merek_id'] as String?,
  wholesaleEnabled: json['wholesale_enabled'] as bool? ?? false,
  defaultDiscountFormula: json['default_discount_formula'] as String?,
  unit: json['unit'] == null
      ? null
      : ProductUnit.fromJson(json['unit'] as Map<String, dynamic>),
);

Map<String, dynamic> _$ProductToJson(_Product instance) => <String, dynamic>{
  'id': instance.id,
  'name': instance.name,
  'sku': instance.sku,
  'barcode': instance.barcode,
  'unit_id': instance.unitId,
  'sell_price': instance.sellPrice,
  'type': _$ProductTypeEnumMap[instance.type],
  'category': instance.category,
  'image': instance.image,
  'tax_id': instance.taxId,
  'tax': instance.tax,
  'is_active': instance.isActive,
  'category_id': instance.categoryId,
  'merek_id': instance.merekId,
  'wholesale_enabled': instance.wholesaleEnabled,
  'default_discount_formula': instance.defaultDiscountFormula,
  'unit': instance.unit,
};

const _$ProductTypeEnumMap = {
  ProductType.inventory: 'INVENTORY',
  ProductType.nonInventory: 'NON_INVENTORY',
  ProductType.bundle: 'BUNDLE',
};
