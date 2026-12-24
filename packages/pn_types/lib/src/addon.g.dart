// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'addon.dart';

// **************************************************************************
// JsonSerializableGenerator
// **************************************************************************

_AddonOption _$AddonOptionFromJson(Map<String, dynamic> json) => _AddonOption(
  id: json['id'] as String,
  addonGroupId: json['addon_group_id'] as String? ?? '',
  productId: json['product_id'] as String?,
  name: json['name'] as String?,
  price: json['price'] as num?,
  sortOrder: (json['sort_order'] as num?)?.toInt() ?? 0,
  isActive: json['is_active'] as bool? ?? true,
  product: json['product'] == null
      ? null
      : Product.fromJson(json['product'] as Map<String, dynamic>),
);

Map<String, dynamic> _$AddonOptionToJson(_AddonOption instance) =>
    <String, dynamic>{
      'id': instance.id,
      'addon_group_id': instance.addonGroupId,
      'product_id': instance.productId,
      'name': instance.name,
      'price': instance.price,
      'sort_order': instance.sortOrder,
      'is_active': instance.isActive,
      'product': instance.product?.toJson(),
    };

_AddonGroup _$AddonGroupFromJson(Map<String, dynamic> json) => _AddonGroup(
  id: json['id'] as String,
  companyId: json['company_id'] as String? ?? '',
  name: json['name'] as String,
  minSelect: (json['min_select'] as num?)?.toInt() ?? 0,
  maxSelect: (json['max_select'] as num?)?.toInt(),
  allowQuantity: json['allow_quantity'] as bool? ?? false,
  ticketMode:
      $enumDecodeNullable(
        _$AddonTicketModeEnumMap,
        json['ticket_mode'],
        unknownValue: AddonTicketMode.menu,
      ) ??
      AddonTicketMode.menu,
  isActive: json['is_active'] as bool? ?? true,
  options:
      (json['options'] as List<dynamic>?)
          ?.map((e) => AddonOption.fromJson(e as Map<String, dynamic>))
          .toList() ??
      const <AddonOption>[],
  productCount: (json['product_count'] as num?)?.toInt() ?? 0,
  createdAt: json['created_at'] as String? ?? '',
  updatedAt: json['updated_at'] as String? ?? '',
);

Map<String, dynamic> _$AddonGroupToJson(_AddonGroup instance) =>
    <String, dynamic>{
      'id': instance.id,
      'company_id': instance.companyId,
      'name': instance.name,
      'min_select': instance.minSelect,
      'max_select': instance.maxSelect,
      'allow_quantity': instance.allowQuantity,
      'ticket_mode': _$AddonTicketModeEnumMap[instance.ticketMode]!,
      'is_active': instance.isActive,
      'options': instance.options.map((e) => e.toJson()).toList(),
      'product_count': instance.productCount,
      'created_at': instance.createdAt,
      'updated_at': instance.updatedAt,
    };

const _$AddonTicketModeEnumMap = {
  AddonTicketMode.menu: 'MENU',
  AddonTicketMode.ownCategory: 'OWN_CATEGORY',
};

_VariantOption _$VariantOptionFromJson(Map<String, dynamic> json) =>
    _VariantOption(
      name: json['name'] as String? ?? '',
      values:
          (json['values'] as List<dynamic>?)
              ?.map((e) => e as String)
              .toList() ??
          const <String>[],
    );

Map<String, dynamic> _$VariantOptionToJson(_VariantOption instance) =>
    <String, dynamic>{'name': instance.name, 'values': instance.values};

_VariantGroupRef _$VariantGroupRefFromJson(Map<String, dynamic> json) =>
    _VariantGroupRef(
      id: json['id'] as String? ?? '',
      name: json['name'] as String? ?? '',
      image: json['image'] == null
          ? null
          : FileRef.fromJson(json['image'] as Map<String, dynamic>),
      options:
          (json['options'] as List<dynamic>?)
              ?.map((e) => VariantOption.fromJson(e as Map<String, dynamic>))
              .toList() ??
          const <VariantOption>[],
    );

Map<String, dynamic> _$VariantGroupRefToJson(_VariantGroupRef instance) =>
    <String, dynamic>{
      'id': instance.id,
      'name': instance.name,
      'image': instance.image?.toJson(),
      'options': instance.options.map((e) => e.toJson()).toList(),
    };

_MenuChoice _$MenuChoiceFromJson(Map<String, dynamic> json) => _MenuChoice(
  group: json['group'] as String? ?? '',
  name: json['name'] as String? ?? '',
  quantity: json['quantity'] as num? ?? 1,
  optionId: json['option_id'] as String?,
);

Map<String, dynamic> _$MenuChoiceToJson(_MenuChoice instance) =>
    <String, dynamic>{
      'group': instance.group,
      'name': instance.name,
      'quantity': instance.quantity,
      'option_id': ?instance.optionId,
    };

_POSMenuOptionsResponse _$POSMenuOptionsResponseFromJson(
  Map<String, dynamic> json,
) => _POSMenuOptionsResponse(
  groups:
      (json['groups'] as List<dynamic>?)
          ?.map((e) => AddonGroup.fromJson(e as Map<String, dynamic>))
          .toList() ??
      const <AddonGroup>[],
  products:
      (json['products'] as List<dynamic>?)
          ?.map((e) => Product.fromJson(e as Map<String, dynamic>))
          .toList() ??
      const <Product>[],
  productGroups:
      (json['product_groups'] as Map<String, dynamic>?)?.map(
        (k, e) =>
            MapEntry(k, (e as List<dynamic>).map((e) => e as String).toList()),
      ) ??
      const <String, List<String>>{},
);

Map<String, dynamic> _$POSMenuOptionsResponseToJson(
  _POSMenuOptionsResponse instance,
) => <String, dynamic>{
  'groups': instance.groups.map((e) => e.toJson()).toList(),
  'products': instance.products.map((e) => e.toJson()).toList(),
  'product_groups': instance.productGroups,
};
