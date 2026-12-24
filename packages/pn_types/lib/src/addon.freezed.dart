// GENERATED CODE - DO NOT MODIFY BY HAND
// coverage:ignore-file
// ignore_for_file: type=lint, type=warning, deprecated_member_use, deprecated_member_use_from_same_package
// ignore_for_file: unused_element, deprecated_member_use, deprecated_member_use_from_same_package, use_function_type_syntax_for_parameters, unnecessary_const, avoid_init_to_null, invalid_override_different_default_values_named, prefer_expression_function_bodies, annotate_overrides, invalid_annotation_target, unnecessary_question_mark

part of 'addon.dart';

// **************************************************************************
// FreezedGenerator
// **************************************************************************

// GENERATED CODE - DO NOT MODIFY BY HAND
// dart format off
T _$identity<T>(T value) => value;

/// @nodoc
mixin _$AddonOption {

 String get id;@JsonKey(name: 'addon_group_id') String get addonGroupId;@JsonKey(name: 'product_id') String? get productId;/// The text of a text choice; null on a product choice. One with a price or ingredients of its
/// own comes with a [productId] as well: the product it is sold through.
 String? get name;/// The special price; null follows the product's price, 0 is free.
 num? get price;@JsonKey(name: 'sort_order') int get sortOrder;@JsonKey(name: 'is_active') bool get isActive;/// Null on a text choice, and in the till's menu options: look it up in
/// [POSMenuOptionsResponse.products].
 Product? get product;
/// Create a copy of AddonOption
/// with the given fields replaced by the non-null parameter values.
@JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
$AddonOptionCopyWith<AddonOption> get copyWith => _$AddonOptionCopyWithImpl<AddonOption>(this as AddonOption, _$identity);

  /// Serializes this AddonOption to a JSON map.
  Map<String, dynamic> toJson();


@override
bool operator ==(Object other) {
  final _this = this as AddonOption;
  return identical(this, other) || (other.runtimeType == runtimeType&&other is AddonOption&&(identical(other.id, _this.id) || other.id == _this.id)&&(identical(other.addonGroupId, _this.addonGroupId) || other.addonGroupId == _this.addonGroupId)&&(identical(other.productId, _this.productId) || other.productId == _this.productId)&&(identical(other.name, _this.name) || other.name == _this.name)&&(identical(other.price, _this.price) || other.price == _this.price)&&(identical(other.sortOrder, _this.sortOrder) || other.sortOrder == _this.sortOrder)&&(identical(other.isActive, _this.isActive) || other.isActive == _this.isActive)&&(identical(other.product, _this.product) || other.product == _this.product));
}

@JsonKey(includeFromJson: false, includeToJson: false)
@override
int get hashCode {
  final _this = this as AddonOption;
  return Object.hash(runtimeType,_this.id,_this.addonGroupId,_this.productId,_this.name,_this.price,_this.sortOrder,_this.isActive,_this.product);
}

@override
String toString() {
  final _this = this as AddonOption;
  return 'AddonOption(id: ${_this.id}, addonGroupId: ${_this.addonGroupId}, productId: ${_this.productId}, name: ${_this.name}, price: ${_this.price}, sortOrder: ${_this.sortOrder}, isActive: ${_this.isActive}, product: ${_this.product})';
}


}

/// @nodoc
abstract mixin class $AddonOptionCopyWith<$Res>  {
  factory $AddonOptionCopyWith(AddonOption value, $Res Function(AddonOption) _then) = _$AddonOptionCopyWithImpl;
@useResult
$Res call({
 String id,@JsonKey(name: 'addon_group_id') String addonGroupId,@JsonKey(name: 'product_id') String? productId, String? name, num? price,@JsonKey(name: 'sort_order') int sortOrder,@JsonKey(name: 'is_active') bool isActive, Product? product
});


$ProductCopyWith<$Res>? get product;

}
/// @nodoc
class _$AddonOptionCopyWithImpl<$Res>
    implements $AddonOptionCopyWith<$Res> {
  _$AddonOptionCopyWithImpl(this._self, this._then);

  final AddonOption _self;
  final $Res Function(AddonOption) _then;

/// Create a copy of AddonOption
/// with the given fields replaced by the non-null parameter values.
@pragma('vm:prefer-inline') @override $Res call({Object? id = null,Object? addonGroupId = null,Object? productId = freezed,Object? name = freezed,Object? price = freezed,Object? sortOrder = null,Object? isActive = null,Object? product = freezed,}) {
  return _then(AddonOption(
id: null == id ? _self.id : id // ignore: cast_nullable_to_non_nullable
as String,addonGroupId: null == addonGroupId ? _self.addonGroupId : addonGroupId // ignore: cast_nullable_to_non_nullable
as String,productId: freezed == productId ? _self.productId : productId // ignore: cast_nullable_to_non_nullable
as String?,name: freezed == name ? _self.name : name // ignore: cast_nullable_to_non_nullable
as String?,price: freezed == price ? _self.price : price // ignore: cast_nullable_to_non_nullable
as num?,sortOrder: null == sortOrder ? _self.sortOrder : sortOrder // ignore: cast_nullable_to_non_nullable
as int,isActive: null == isActive ? _self.isActive : isActive // ignore: cast_nullable_to_non_nullable
as bool,product: freezed == product ? _self.product : product // ignore: cast_nullable_to_non_nullable
as Product?,
  ));
}
/// Create a copy of AddonOption
/// with the given fields replaced by the non-null parameter values.
@override
@pragma('vm:prefer-inline')
$ProductCopyWith<$Res>? get product {
    if (_self.product == null) {
    return null;
  }

  return $ProductCopyWith<$Res>(_self.product!, (value) {
    return _then(_self.copyWith(product: value));
  });
}
}


/// Adds pattern-matching-related methods to [AddonOption].
extension AddonOptionPatterns on AddonOption {
/// A variant of `map` that fallback to returning `orElse`.
///
/// It is equivalent to doing:
/// ```dart
/// switch (sealedClass) {
///   case final Subclass value:
///     return ...;
///   case _:
///     return orElse();
/// }
/// ```

@optionalTypeArgs TResult maybeMap<TResult extends Object?>(TResult Function( _AddonOption value)?  $default,{required TResult orElse(),}){
final _that = this;
switch (_that) {
case _AddonOption() when $default != null:
return $default(_that);case _:
  return orElse();

}
}
/// A `switch`-like method, using callbacks.
///
/// Callbacks receives the raw object, upcasted.
/// It is equivalent to doing:
/// ```dart
/// switch (sealedClass) {
///   case final Subclass value:
///     return ...;
///   case final Subclass2 value:
///     return ...;
/// }
/// ```

@optionalTypeArgs TResult map<TResult extends Object?>(TResult Function( _AddonOption value)  $default,){
final _that = this;
switch (_that) {
case _AddonOption():
return $default(_that);case _:
  throw StateError('Unexpected subclass');

}
}
/// A variant of `map` that fallback to returning `null`.
///
/// It is equivalent to doing:
/// ```dart
/// switch (sealedClass) {
///   case final Subclass value:
///     return ...;
///   case _:
///     return null;
/// }
/// ```

@optionalTypeArgs TResult? mapOrNull<TResult extends Object?>(TResult? Function( _AddonOption value)?  $default,){
final _that = this;
switch (_that) {
case _AddonOption() when $default != null:
return $default(_that);case _:
  return null;

}
}
/// A variant of `when` that fallback to an `orElse` callback.
///
/// It is equivalent to doing:
/// ```dart
/// switch (sealedClass) {
///   case Subclass(:final field):
///     return ...;
///   case _:
///     return orElse();
/// }
/// ```

@optionalTypeArgs TResult maybeWhen<TResult extends Object?>(TResult Function( String id, @JsonKey(name: 'addon_group_id')  String addonGroupId, @JsonKey(name: 'product_id')  String? productId,  String? name,  num? price, @JsonKey(name: 'sort_order')  int sortOrder, @JsonKey(name: 'is_active')  bool isActive,  Product? product)?  $default,{required TResult orElse(),}) {final _that = this;
switch (_that) {
case _AddonOption() when $default != null:
return $default(_that.id,_that.addonGroupId,_that.productId,_that.name,_that.price,_that.sortOrder,_that.isActive,_that.product);case _:
  return orElse();

}
}
/// A `switch`-like method, using callbacks.
///
/// As opposed to `map`, this offers destructuring.
/// It is equivalent to doing:
/// ```dart
/// switch (sealedClass) {
///   case Subclass(:final field):
///     return ...;
///   case Subclass2(:final field2):
///     return ...;
/// }
/// ```

@optionalTypeArgs TResult when<TResult extends Object?>(TResult Function( String id, @JsonKey(name: 'addon_group_id')  String addonGroupId, @JsonKey(name: 'product_id')  String? productId,  String? name,  num? price, @JsonKey(name: 'sort_order')  int sortOrder, @JsonKey(name: 'is_active')  bool isActive,  Product? product)  $default,) {final _that = this;
switch (_that) {
case _AddonOption():
return $default(_that.id,_that.addonGroupId,_that.productId,_that.name,_that.price,_that.sortOrder,_that.isActive,_that.product);case _:
  throw StateError('Unexpected subclass');

}
}
/// A variant of `when` that fallback to returning `null`
///
/// It is equivalent to doing:
/// ```dart
/// switch (sealedClass) {
///   case Subclass(:final field):
///     return ...;
///   case _:
///     return null;
/// }
/// ```

@optionalTypeArgs TResult? whenOrNull<TResult extends Object?>(TResult? Function( String id, @JsonKey(name: 'addon_group_id')  String addonGroupId, @JsonKey(name: 'product_id')  String? productId,  String? name,  num? price, @JsonKey(name: 'sort_order')  int sortOrder, @JsonKey(name: 'is_active')  bool isActive,  Product? product)?  $default,) {final _that = this;
switch (_that) {
case _AddonOption() when $default != null:
return $default(_that.id,_that.addonGroupId,_that.productId,_that.name,_that.price,_that.sortOrder,_that.isActive,_that.product);case _:
  return null;

}
}

}

/// @nodoc

@JsonSerializable(explicitToJson: true)
class _AddonOption implements AddonOption {
  const _AddonOption({required this.id, @JsonKey(name: 'addon_group_id') this.addonGroupId = '', @JsonKey(name: 'product_id') this.productId, this.name, this.price, @JsonKey(name: 'sort_order') this.sortOrder = 0, @JsonKey(name: 'is_active') this.isActive = true, this.product});
  factory _AddonOption.fromJson(Map<String, dynamic> json) => _$AddonOptionFromJson(json);

@override final  String id;
@override@JsonKey(name: 'addon_group_id') final  String addonGroupId;
@override@JsonKey(name: 'product_id') final  String? productId;
/// The text of a text choice; null on a product choice. One with a price or ingredients of its
/// own comes with a [productId] as well: the product it is sold through.
@override final  String? name;
/// The special price; null follows the product's price, 0 is free.
@override final  num? price;
@override@JsonKey(name: 'sort_order') final  int sortOrder;
@override@JsonKey(name: 'is_active') final  bool isActive;
/// Null on a text choice, and in the till's menu options: look it up in
/// [POSMenuOptionsResponse.products].
@override final  Product? product;

/// Create a copy of AddonOption
/// with the given fields replaced by the non-null parameter values.
@override @JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
_$AddonOptionCopyWith<_AddonOption> get copyWith => __$AddonOptionCopyWithImpl<_AddonOption>(this, _$identity);

@override
Map<String, dynamic> toJson() {
  return _$AddonOptionToJson(this, );
}

@override
bool operator ==(Object other) {
    return identical(this, other) || (other.runtimeType == runtimeType&&other is _AddonOption&&(identical(other.id, id) || other.id == id)&&(identical(other.addonGroupId, addonGroupId) || other.addonGroupId == addonGroupId)&&(identical(other.productId, productId) || other.productId == productId)&&(identical(other.name, name) || other.name == name)&&(identical(other.price, price) || other.price == price)&&(identical(other.sortOrder, sortOrder) || other.sortOrder == sortOrder)&&(identical(other.isActive, isActive) || other.isActive == isActive)&&(identical(other.product, product) || other.product == product));
}

@JsonKey(includeFromJson: false, includeToJson: false)
@override
int get hashCode {
    return Object.hash(runtimeType,id,addonGroupId,productId,name,price,sortOrder,isActive,product);
}

@override
String toString() {
    return 'AddonOption(id: $id, addonGroupId: $addonGroupId, productId: $productId, name: $name, price: $price, sortOrder: $sortOrder, isActive: $isActive, product: $product)';
}


}

/// @nodoc
abstract mixin class _$AddonOptionCopyWith<$Res> implements $AddonOptionCopyWith<$Res> {
  factory _$AddonOptionCopyWith(_AddonOption value, $Res Function(_AddonOption) _then) = __$AddonOptionCopyWithImpl;
@override @useResult
$Res call({
 String id,@JsonKey(name: 'addon_group_id') String addonGroupId,@JsonKey(name: 'product_id') String? productId, String? name, num? price,@JsonKey(name: 'sort_order') int sortOrder,@JsonKey(name: 'is_active') bool isActive, Product? product
});


@override $ProductCopyWith<$Res>? get product;

}
/// @nodoc
class __$AddonOptionCopyWithImpl<$Res>
    implements _$AddonOptionCopyWith<$Res> {
  __$AddonOptionCopyWithImpl(this._self, this._then);

  final _AddonOption _self;
  final $Res Function(_AddonOption) _then;

/// Create a copy of AddonOption
/// with the given fields replaced by the non-null parameter values.
@override @pragma('vm:prefer-inline') $Res call({Object? id = null,Object? addonGroupId = null,Object? productId = freezed,Object? name = freezed,Object? price = freezed,Object? sortOrder = null,Object? isActive = null,Object? product = freezed,}) {
  return _then(_AddonOption(
id: null == id ? _self.id : id // ignore: cast_nullable_to_non_nullable
as String,addonGroupId: null == addonGroupId ? _self.addonGroupId : addonGroupId // ignore: cast_nullable_to_non_nullable
as String,productId: freezed == productId ? _self.productId : productId // ignore: cast_nullable_to_non_nullable
as String?,name: freezed == name ? _self.name : name // ignore: cast_nullable_to_non_nullable
as String?,price: freezed == price ? _self.price : price // ignore: cast_nullable_to_non_nullable
as num?,sortOrder: null == sortOrder ? _self.sortOrder : sortOrder // ignore: cast_nullable_to_non_nullable
as int,isActive: null == isActive ? _self.isActive : isActive // ignore: cast_nullable_to_non_nullable
as bool,product: freezed == product ? _self.product : product // ignore: cast_nullable_to_non_nullable
as Product?,
  ));
}

/// Create a copy of AddonOption
/// with the given fields replaced by the non-null parameter values.
@override
@pragma('vm:prefer-inline')
$ProductCopyWith<$Res>? get product {
    if (_self.product == null) {
    return null;
  }

  return $ProductCopyWith<$Res>(_self.product!, (value) {
    return _then(_self.copyWith(product: value));
  });
}
}


/// @nodoc
mixin _$AddonGroup {

 String get id;@JsonKey(name: 'company_id') String get companyId; String get name;@JsonKey(name: 'min_select') int get minSelect;/// Null is no upper limit.
@JsonKey(name: 'max_select') int? get maxSelect;/// One choice may be picked more than once; the limits then count the quantity.
@JsonKey(name: 'allow_quantity') bool get allowQuantity;@JsonKey(name: 'ticket_mode', unknownEnumValue: AddonTicketMode.menu) AddonTicketMode get ticketMode;@JsonKey(name: 'is_active') bool get isActive; List<AddonOption> get options;/// How many products offer the group.
@JsonKey(name: 'product_count') int get productCount;@JsonKey(name: 'created_at') String get createdAt;@JsonKey(name: 'updated_at') String get updatedAt;
/// Create a copy of AddonGroup
/// with the given fields replaced by the non-null parameter values.
@JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
$AddonGroupCopyWith<AddonGroup> get copyWith => _$AddonGroupCopyWithImpl<AddonGroup>(this as AddonGroup, _$identity);

  /// Serializes this AddonGroup to a JSON map.
  Map<String, dynamic> toJson();


@override
bool operator ==(Object other) {
  final _this = this as AddonGroup;
  return identical(this, other) || (other.runtimeType == runtimeType&&other is AddonGroup&&(identical(other.id, _this.id) || other.id == _this.id)&&(identical(other.companyId, _this.companyId) || other.companyId == _this.companyId)&&(identical(other.name, _this.name) || other.name == _this.name)&&(identical(other.minSelect, _this.minSelect) || other.minSelect == _this.minSelect)&&(identical(other.maxSelect, _this.maxSelect) || other.maxSelect == _this.maxSelect)&&(identical(other.allowQuantity, _this.allowQuantity) || other.allowQuantity == _this.allowQuantity)&&(identical(other.ticketMode, _this.ticketMode) || other.ticketMode == _this.ticketMode)&&(identical(other.isActive, _this.isActive) || other.isActive == _this.isActive)&&const DeepCollectionEquality().equals(other.options, _this.options)&&(identical(other.productCount, _this.productCount) || other.productCount == _this.productCount)&&(identical(other.createdAt, _this.createdAt) || other.createdAt == _this.createdAt)&&(identical(other.updatedAt, _this.updatedAt) || other.updatedAt == _this.updatedAt));
}

@JsonKey(includeFromJson: false, includeToJson: false)
@override
int get hashCode {
  final _this = this as AddonGroup;
  return Object.hash(runtimeType,_this.id,_this.companyId,_this.name,_this.minSelect,_this.maxSelect,_this.allowQuantity,_this.ticketMode,_this.isActive,const DeepCollectionEquality().hash(_this.options),_this.productCount,_this.createdAt,_this.updatedAt);
}

@override
String toString() {
  final _this = this as AddonGroup;
  return 'AddonGroup(id: ${_this.id}, companyId: ${_this.companyId}, name: ${_this.name}, minSelect: ${_this.minSelect}, maxSelect: ${_this.maxSelect}, allowQuantity: ${_this.allowQuantity}, ticketMode: ${_this.ticketMode}, isActive: ${_this.isActive}, options: ${_this.options}, productCount: ${_this.productCount}, createdAt: ${_this.createdAt}, updatedAt: ${_this.updatedAt})';
}


}

/// @nodoc
abstract mixin class $AddonGroupCopyWith<$Res>  {
  factory $AddonGroupCopyWith(AddonGroup value, $Res Function(AddonGroup) _then) = _$AddonGroupCopyWithImpl;
@useResult
$Res call({
 String id,@JsonKey(name: 'company_id') String companyId, String name,@JsonKey(name: 'min_select') int minSelect,@JsonKey(name: 'max_select') int? maxSelect,@JsonKey(name: 'allow_quantity') bool allowQuantity,@JsonKey(name: 'ticket_mode', unknownEnumValue: AddonTicketMode.menu) AddonTicketMode ticketMode,@JsonKey(name: 'is_active') bool isActive, List<AddonOption> options,@JsonKey(name: 'product_count') int productCount,@JsonKey(name: 'created_at') String createdAt,@JsonKey(name: 'updated_at') String updatedAt
});




}
/// @nodoc
class _$AddonGroupCopyWithImpl<$Res>
    implements $AddonGroupCopyWith<$Res> {
  _$AddonGroupCopyWithImpl(this._self, this._then);

  final AddonGroup _self;
  final $Res Function(AddonGroup) _then;

/// Create a copy of AddonGroup
/// with the given fields replaced by the non-null parameter values.
@pragma('vm:prefer-inline') @override $Res call({Object? id = null,Object? companyId = null,Object? name = null,Object? minSelect = null,Object? maxSelect = freezed,Object? allowQuantity = null,Object? ticketMode = null,Object? isActive = null,Object? options = null,Object? productCount = null,Object? createdAt = null,Object? updatedAt = null,}) {
  return _then(AddonGroup(
id: null == id ? _self.id : id // ignore: cast_nullable_to_non_nullable
as String,companyId: null == companyId ? _self.companyId : companyId // ignore: cast_nullable_to_non_nullable
as String,name: null == name ? _self.name : name // ignore: cast_nullable_to_non_nullable
as String,minSelect: null == minSelect ? _self.minSelect : minSelect // ignore: cast_nullable_to_non_nullable
as int,maxSelect: freezed == maxSelect ? _self.maxSelect : maxSelect // ignore: cast_nullable_to_non_nullable
as int?,allowQuantity: null == allowQuantity ? _self.allowQuantity : allowQuantity // ignore: cast_nullable_to_non_nullable
as bool,ticketMode: null == ticketMode ? _self.ticketMode : ticketMode // ignore: cast_nullable_to_non_nullable
as AddonTicketMode,isActive: null == isActive ? _self.isActive : isActive // ignore: cast_nullable_to_non_nullable
as bool,options: null == options ? _self.options : options // ignore: cast_nullable_to_non_nullable
as List<AddonOption>,productCount: null == productCount ? _self.productCount : productCount // ignore: cast_nullable_to_non_nullable
as int,createdAt: null == createdAt ? _self.createdAt : createdAt // ignore: cast_nullable_to_non_nullable
as String,updatedAt: null == updatedAt ? _self.updatedAt : updatedAt // ignore: cast_nullable_to_non_nullable
as String,
  ));
}

}


/// Adds pattern-matching-related methods to [AddonGroup].
extension AddonGroupPatterns on AddonGroup {
/// A variant of `map` that fallback to returning `orElse`.
///
/// It is equivalent to doing:
/// ```dart
/// switch (sealedClass) {
///   case final Subclass value:
///     return ...;
///   case _:
///     return orElse();
/// }
/// ```

@optionalTypeArgs TResult maybeMap<TResult extends Object?>(TResult Function( _AddonGroup value)?  $default,{required TResult orElse(),}){
final _that = this;
switch (_that) {
case _AddonGroup() when $default != null:
return $default(_that);case _:
  return orElse();

}
}
/// A `switch`-like method, using callbacks.
///
/// Callbacks receives the raw object, upcasted.
/// It is equivalent to doing:
/// ```dart
/// switch (sealedClass) {
///   case final Subclass value:
///     return ...;
///   case final Subclass2 value:
///     return ...;
/// }
/// ```

@optionalTypeArgs TResult map<TResult extends Object?>(TResult Function( _AddonGroup value)  $default,){
final _that = this;
switch (_that) {
case _AddonGroup():
return $default(_that);case _:
  throw StateError('Unexpected subclass');

}
}
/// A variant of `map` that fallback to returning `null`.
///
/// It is equivalent to doing:
/// ```dart
/// switch (sealedClass) {
///   case final Subclass value:
///     return ...;
///   case _:
///     return null;
/// }
/// ```

@optionalTypeArgs TResult? mapOrNull<TResult extends Object?>(TResult? Function( _AddonGroup value)?  $default,){
final _that = this;
switch (_that) {
case _AddonGroup() when $default != null:
return $default(_that);case _:
  return null;

}
}
/// A variant of `when` that fallback to an `orElse` callback.
///
/// It is equivalent to doing:
/// ```dart
/// switch (sealedClass) {
///   case Subclass(:final field):
///     return ...;
///   case _:
///     return orElse();
/// }
/// ```

@optionalTypeArgs TResult maybeWhen<TResult extends Object?>(TResult Function( String id, @JsonKey(name: 'company_id')  String companyId,  String name, @JsonKey(name: 'min_select')  int minSelect, @JsonKey(name: 'max_select')  int? maxSelect, @JsonKey(name: 'allow_quantity')  bool allowQuantity, @JsonKey(name: 'ticket_mode', unknownEnumValue: AddonTicketMode.menu)  AddonTicketMode ticketMode, @JsonKey(name: 'is_active')  bool isActive,  List<AddonOption> options, @JsonKey(name: 'product_count')  int productCount, @JsonKey(name: 'created_at')  String createdAt, @JsonKey(name: 'updated_at')  String updatedAt)?  $default,{required TResult orElse(),}) {final _that = this;
switch (_that) {
case _AddonGroup() when $default != null:
return $default(_that.id,_that.companyId,_that.name,_that.minSelect,_that.maxSelect,_that.allowQuantity,_that.ticketMode,_that.isActive,_that.options,_that.productCount,_that.createdAt,_that.updatedAt);case _:
  return orElse();

}
}
/// A `switch`-like method, using callbacks.
///
/// As opposed to `map`, this offers destructuring.
/// It is equivalent to doing:
/// ```dart
/// switch (sealedClass) {
///   case Subclass(:final field):
///     return ...;
///   case Subclass2(:final field2):
///     return ...;
/// }
/// ```

@optionalTypeArgs TResult when<TResult extends Object?>(TResult Function( String id, @JsonKey(name: 'company_id')  String companyId,  String name, @JsonKey(name: 'min_select')  int minSelect, @JsonKey(name: 'max_select')  int? maxSelect, @JsonKey(name: 'allow_quantity')  bool allowQuantity, @JsonKey(name: 'ticket_mode', unknownEnumValue: AddonTicketMode.menu)  AddonTicketMode ticketMode, @JsonKey(name: 'is_active')  bool isActive,  List<AddonOption> options, @JsonKey(name: 'product_count')  int productCount, @JsonKey(name: 'created_at')  String createdAt, @JsonKey(name: 'updated_at')  String updatedAt)  $default,) {final _that = this;
switch (_that) {
case _AddonGroup():
return $default(_that.id,_that.companyId,_that.name,_that.minSelect,_that.maxSelect,_that.allowQuantity,_that.ticketMode,_that.isActive,_that.options,_that.productCount,_that.createdAt,_that.updatedAt);case _:
  throw StateError('Unexpected subclass');

}
}
/// A variant of `when` that fallback to returning `null`
///
/// It is equivalent to doing:
/// ```dart
/// switch (sealedClass) {
///   case Subclass(:final field):
///     return ...;
///   case _:
///     return null;
/// }
/// ```

@optionalTypeArgs TResult? whenOrNull<TResult extends Object?>(TResult? Function( String id, @JsonKey(name: 'company_id')  String companyId,  String name, @JsonKey(name: 'min_select')  int minSelect, @JsonKey(name: 'max_select')  int? maxSelect, @JsonKey(name: 'allow_quantity')  bool allowQuantity, @JsonKey(name: 'ticket_mode', unknownEnumValue: AddonTicketMode.menu)  AddonTicketMode ticketMode, @JsonKey(name: 'is_active')  bool isActive,  List<AddonOption> options, @JsonKey(name: 'product_count')  int productCount, @JsonKey(name: 'created_at')  String createdAt, @JsonKey(name: 'updated_at')  String updatedAt)?  $default,) {final _that = this;
switch (_that) {
case _AddonGroup() when $default != null:
return $default(_that.id,_that.companyId,_that.name,_that.minSelect,_that.maxSelect,_that.allowQuantity,_that.ticketMode,_that.isActive,_that.options,_that.productCount,_that.createdAt,_that.updatedAt);case _:
  return null;

}
}

}

/// @nodoc

@JsonSerializable(explicitToJson: true)
class _AddonGroup implements AddonGroup {
  const _AddonGroup({required this.id, @JsonKey(name: 'company_id') this.companyId = '', required this.name, @JsonKey(name: 'min_select') this.minSelect = 0, @JsonKey(name: 'max_select') this.maxSelect, @JsonKey(name: 'allow_quantity') this.allowQuantity = false, @JsonKey(name: 'ticket_mode', unknownEnumValue: AddonTicketMode.menu) this.ticketMode = AddonTicketMode.menu, @JsonKey(name: 'is_active') this.isActive = true,  List<AddonOption> options = const <AddonOption>[], @JsonKey(name: 'product_count') this.productCount = 0, @JsonKey(name: 'created_at') this.createdAt = '', @JsonKey(name: 'updated_at') this.updatedAt = ''}): _options = options;
  factory _AddonGroup.fromJson(Map<String, dynamic> json) => _$AddonGroupFromJson(json);

@override final  String id;
@override@JsonKey(name: 'company_id') final  String companyId;
@override final  String name;
@override@JsonKey(name: 'min_select') final  int minSelect;
/// Null is no upper limit.
@override@JsonKey(name: 'max_select') final  int? maxSelect;
/// One choice may be picked more than once; the limits then count the quantity.
@override@JsonKey(name: 'allow_quantity') final  bool allowQuantity;
@override@JsonKey(name: 'ticket_mode', unknownEnumValue: AddonTicketMode.menu) final  AddonTicketMode ticketMode;
@override@JsonKey(name: 'is_active') final  bool isActive;
 final  List<AddonOption> _options;
@override@JsonKey() List<AddonOption> get options {
  if (_options is EqualUnmodifiableListView) return _options;
  // ignore: implicit_dynamic_type
  return EqualUnmodifiableListView(_options);
}

/// How many products offer the group.
@override@JsonKey(name: 'product_count') final  int productCount;
@override@JsonKey(name: 'created_at') final  String createdAt;
@override@JsonKey(name: 'updated_at') final  String updatedAt;

/// Create a copy of AddonGroup
/// with the given fields replaced by the non-null parameter values.
@override @JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
_$AddonGroupCopyWith<_AddonGroup> get copyWith => __$AddonGroupCopyWithImpl<_AddonGroup>(this, _$identity);

@override
Map<String, dynamic> toJson() {
  return _$AddonGroupToJson(this, );
}

@override
bool operator ==(Object other) {
    return identical(this, other) || (other.runtimeType == runtimeType&&other is _AddonGroup&&(identical(other.id, id) || other.id == id)&&(identical(other.companyId, companyId) || other.companyId == companyId)&&(identical(other.name, name) || other.name == name)&&(identical(other.minSelect, minSelect) || other.minSelect == minSelect)&&(identical(other.maxSelect, maxSelect) || other.maxSelect == maxSelect)&&(identical(other.allowQuantity, allowQuantity) || other.allowQuantity == allowQuantity)&&(identical(other.ticketMode, ticketMode) || other.ticketMode == ticketMode)&&(identical(other.isActive, isActive) || other.isActive == isActive)&&const DeepCollectionEquality().equals(other.options, _options)&&(identical(other.productCount, productCount) || other.productCount == productCount)&&(identical(other.createdAt, createdAt) || other.createdAt == createdAt)&&(identical(other.updatedAt, updatedAt) || other.updatedAt == updatedAt));
}

@JsonKey(includeFromJson: false, includeToJson: false)
@override
int get hashCode {
    return Object.hash(runtimeType,id,companyId,name,minSelect,maxSelect,allowQuantity,ticketMode,isActive,const DeepCollectionEquality().hash(_options),productCount,createdAt,updatedAt);
}

@override
String toString() {
    return 'AddonGroup(id: $id, companyId: $companyId, name: $name, minSelect: $minSelect, maxSelect: $maxSelect, allowQuantity: $allowQuantity, ticketMode: $ticketMode, isActive: $isActive, options: $options, productCount: $productCount, createdAt: $createdAt, updatedAt: $updatedAt)';
}


}

/// @nodoc
abstract mixin class _$AddonGroupCopyWith<$Res> implements $AddonGroupCopyWith<$Res> {
  factory _$AddonGroupCopyWith(_AddonGroup value, $Res Function(_AddonGroup) _then) = __$AddonGroupCopyWithImpl;
@override @useResult
$Res call({
 String id,@JsonKey(name: 'company_id') String companyId, String name,@JsonKey(name: 'min_select') int minSelect,@JsonKey(name: 'max_select') int? maxSelect,@JsonKey(name: 'allow_quantity') bool allowQuantity,@JsonKey(name: 'ticket_mode', unknownEnumValue: AddonTicketMode.menu) AddonTicketMode ticketMode,@JsonKey(name: 'is_active') bool isActive, List<AddonOption> options,@JsonKey(name: 'product_count') int productCount,@JsonKey(name: 'created_at') String createdAt,@JsonKey(name: 'updated_at') String updatedAt
});




}
/// @nodoc
class __$AddonGroupCopyWithImpl<$Res>
    implements _$AddonGroupCopyWith<$Res> {
  __$AddonGroupCopyWithImpl(this._self, this._then);

  final _AddonGroup _self;
  final $Res Function(_AddonGroup) _then;

/// Create a copy of AddonGroup
/// with the given fields replaced by the non-null parameter values.
@override @pragma('vm:prefer-inline') $Res call({Object? id = null,Object? companyId = null,Object? name = null,Object? minSelect = null,Object? maxSelect = freezed,Object? allowQuantity = null,Object? ticketMode = null,Object? isActive = null,Object? options = null,Object? productCount = null,Object? createdAt = null,Object? updatedAt = null,}) {
  return _then(_AddonGroup(
id: null == id ? _self.id : id // ignore: cast_nullable_to_non_nullable
as String,companyId: null == companyId ? _self.companyId : companyId // ignore: cast_nullable_to_non_nullable
as String,name: null == name ? _self.name : name // ignore: cast_nullable_to_non_nullable
as String,minSelect: null == minSelect ? _self.minSelect : minSelect // ignore: cast_nullable_to_non_nullable
as int,maxSelect: freezed == maxSelect ? _self.maxSelect : maxSelect // ignore: cast_nullable_to_non_nullable
as int?,allowQuantity: null == allowQuantity ? _self.allowQuantity : allowQuantity // ignore: cast_nullable_to_non_nullable
as bool,ticketMode: null == ticketMode ? _self.ticketMode : ticketMode // ignore: cast_nullable_to_non_nullable
as AddonTicketMode,isActive: null == isActive ? _self.isActive : isActive // ignore: cast_nullable_to_non_nullable
as bool,options: null == options ? _self._options : options // ignore: cast_nullable_to_non_nullable
as List<AddonOption>,productCount: null == productCount ? _self.productCount : productCount // ignore: cast_nullable_to_non_nullable
as int,createdAt: null == createdAt ? _self.createdAt : createdAt // ignore: cast_nullable_to_non_nullable
as String,updatedAt: null == updatedAt ? _self.updatedAt : updatedAt // ignore: cast_nullable_to_non_nullable
as String,
  ));
}


}


/// @nodoc
mixin _$VariantOption {

 String get name; List<String> get values;
/// Create a copy of VariantOption
/// with the given fields replaced by the non-null parameter values.
@JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
$VariantOptionCopyWith<VariantOption> get copyWith => _$VariantOptionCopyWithImpl<VariantOption>(this as VariantOption, _$identity);

  /// Serializes this VariantOption to a JSON map.
  Map<String, dynamic> toJson();


@override
bool operator ==(Object other) {
  final _this = this as VariantOption;
  return identical(this, other) || (other.runtimeType == runtimeType&&other is VariantOption&&(identical(other.name, _this.name) || other.name == _this.name)&&const DeepCollectionEquality().equals(other.values, _this.values));
}

@JsonKey(includeFromJson: false, includeToJson: false)
@override
int get hashCode {
  final _this = this as VariantOption;
  return Object.hash(runtimeType,_this.name,const DeepCollectionEquality().hash(_this.values));
}

@override
String toString() {
  final _this = this as VariantOption;
  return 'VariantOption(name: ${_this.name}, values: ${_this.values})';
}


}

/// @nodoc
abstract mixin class $VariantOptionCopyWith<$Res>  {
  factory $VariantOptionCopyWith(VariantOption value, $Res Function(VariantOption) _then) = _$VariantOptionCopyWithImpl;
@useResult
$Res call({
 String name, List<String> values
});




}
/// @nodoc
class _$VariantOptionCopyWithImpl<$Res>
    implements $VariantOptionCopyWith<$Res> {
  _$VariantOptionCopyWithImpl(this._self, this._then);

  final VariantOption _self;
  final $Res Function(VariantOption) _then;

/// Create a copy of VariantOption
/// with the given fields replaced by the non-null parameter values.
@pragma('vm:prefer-inline') @override $Res call({Object? name = null,Object? values = null,}) {
  return _then(VariantOption(
name: null == name ? _self.name : name // ignore: cast_nullable_to_non_nullable
as String,values: null == values ? _self.values : values // ignore: cast_nullable_to_non_nullable
as List<String>,
  ));
}

}


/// Adds pattern-matching-related methods to [VariantOption].
extension VariantOptionPatterns on VariantOption {
/// A variant of `map` that fallback to returning `orElse`.
///
/// It is equivalent to doing:
/// ```dart
/// switch (sealedClass) {
///   case final Subclass value:
///     return ...;
///   case _:
///     return orElse();
/// }
/// ```

@optionalTypeArgs TResult maybeMap<TResult extends Object?>(TResult Function( _VariantOption value)?  $default,{required TResult orElse(),}){
final _that = this;
switch (_that) {
case _VariantOption() when $default != null:
return $default(_that);case _:
  return orElse();

}
}
/// A `switch`-like method, using callbacks.
///
/// Callbacks receives the raw object, upcasted.
/// It is equivalent to doing:
/// ```dart
/// switch (sealedClass) {
///   case final Subclass value:
///     return ...;
///   case final Subclass2 value:
///     return ...;
/// }
/// ```

@optionalTypeArgs TResult map<TResult extends Object?>(TResult Function( _VariantOption value)  $default,){
final _that = this;
switch (_that) {
case _VariantOption():
return $default(_that);case _:
  throw StateError('Unexpected subclass');

}
}
/// A variant of `map` that fallback to returning `null`.
///
/// It is equivalent to doing:
/// ```dart
/// switch (sealedClass) {
///   case final Subclass value:
///     return ...;
///   case _:
///     return null;
/// }
/// ```

@optionalTypeArgs TResult? mapOrNull<TResult extends Object?>(TResult? Function( _VariantOption value)?  $default,){
final _that = this;
switch (_that) {
case _VariantOption() when $default != null:
return $default(_that);case _:
  return null;

}
}
/// A variant of `when` that fallback to an `orElse` callback.
///
/// It is equivalent to doing:
/// ```dart
/// switch (sealedClass) {
///   case Subclass(:final field):
///     return ...;
///   case _:
///     return orElse();
/// }
/// ```

@optionalTypeArgs TResult maybeWhen<TResult extends Object?>(TResult Function( String name,  List<String> values)?  $default,{required TResult orElse(),}) {final _that = this;
switch (_that) {
case _VariantOption() when $default != null:
return $default(_that.name,_that.values);case _:
  return orElse();

}
}
/// A `switch`-like method, using callbacks.
///
/// As opposed to `map`, this offers destructuring.
/// It is equivalent to doing:
/// ```dart
/// switch (sealedClass) {
///   case Subclass(:final field):
///     return ...;
///   case Subclass2(:final field2):
///     return ...;
/// }
/// ```

@optionalTypeArgs TResult when<TResult extends Object?>(TResult Function( String name,  List<String> values)  $default,) {final _that = this;
switch (_that) {
case _VariantOption():
return $default(_that.name,_that.values);case _:
  throw StateError('Unexpected subclass');

}
}
/// A variant of `when` that fallback to returning `null`
///
/// It is equivalent to doing:
/// ```dart
/// switch (sealedClass) {
///   case Subclass(:final field):
///     return ...;
///   case _:
///     return null;
/// }
/// ```

@optionalTypeArgs TResult? whenOrNull<TResult extends Object?>(TResult? Function( String name,  List<String> values)?  $default,) {final _that = this;
switch (_that) {
case _VariantOption() when $default != null:
return $default(_that.name,_that.values);case _:
  return null;

}
}

}

/// @nodoc
@JsonSerializable()

class _VariantOption implements VariantOption {
  const _VariantOption({this.name = '',  List<String> values = const <String>[]}): _values = values;
  factory _VariantOption.fromJson(Map<String, dynamic> json) => _$VariantOptionFromJson(json);

@override@JsonKey() final  String name;
 final  List<String> _values;
@override@JsonKey() List<String> get values {
  if (_values is EqualUnmodifiableListView) return _values;
  // ignore: implicit_dynamic_type
  return EqualUnmodifiableListView(_values);
}


/// Create a copy of VariantOption
/// with the given fields replaced by the non-null parameter values.
@override @JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
_$VariantOptionCopyWith<_VariantOption> get copyWith => __$VariantOptionCopyWithImpl<_VariantOption>(this, _$identity);

@override
Map<String, dynamic> toJson() {
  return _$VariantOptionToJson(this, );
}

@override
bool operator ==(Object other) {
    return identical(this, other) || (other.runtimeType == runtimeType&&other is _VariantOption&&(identical(other.name, name) || other.name == name)&&const DeepCollectionEquality().equals(other.values, _values));
}

@JsonKey(includeFromJson: false, includeToJson: false)
@override
int get hashCode {
    return Object.hash(runtimeType,name,const DeepCollectionEquality().hash(_values));
}

@override
String toString() {
    return 'VariantOption(name: $name, values: $values)';
}


}

/// @nodoc
abstract mixin class _$VariantOptionCopyWith<$Res> implements $VariantOptionCopyWith<$Res> {
  factory _$VariantOptionCopyWith(_VariantOption value, $Res Function(_VariantOption) _then) = __$VariantOptionCopyWithImpl;
@override @useResult
$Res call({
 String name, List<String> values
});




}
/// @nodoc
class __$VariantOptionCopyWithImpl<$Res>
    implements _$VariantOptionCopyWith<$Res> {
  __$VariantOptionCopyWithImpl(this._self, this._then);

  final _VariantOption _self;
  final $Res Function(_VariantOption) _then;

/// Create a copy of VariantOption
/// with the given fields replaced by the non-null parameter values.
@override @pragma('vm:prefer-inline') $Res call({Object? name = null,Object? values = null,}) {
  return _then(_VariantOption(
name: null == name ? _self.name : name // ignore: cast_nullable_to_non_nullable
as String,values: null == values ? _self._values : values // ignore: cast_nullable_to_non_nullable
as List<String>,
  ));
}


}


/// @nodoc
mixin _$VariantGroupRef {

 String get id; String get name; FileRef? get image; List<VariantOption> get options;
/// Create a copy of VariantGroupRef
/// with the given fields replaced by the non-null parameter values.
@JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
$VariantGroupRefCopyWith<VariantGroupRef> get copyWith => _$VariantGroupRefCopyWithImpl<VariantGroupRef>(this as VariantGroupRef, _$identity);

  /// Serializes this VariantGroupRef to a JSON map.
  Map<String, dynamic> toJson();


@override
bool operator ==(Object other) {
  final _this = this as VariantGroupRef;
  return identical(this, other) || (other.runtimeType == runtimeType&&other is VariantGroupRef&&(identical(other.id, _this.id) || other.id == _this.id)&&(identical(other.name, _this.name) || other.name == _this.name)&&(identical(other.image, _this.image) || other.image == _this.image)&&const DeepCollectionEquality().equals(other.options, _this.options));
}

@JsonKey(includeFromJson: false, includeToJson: false)
@override
int get hashCode {
  final _this = this as VariantGroupRef;
  return Object.hash(runtimeType,_this.id,_this.name,_this.image,const DeepCollectionEquality().hash(_this.options));
}

@override
String toString() {
  final _this = this as VariantGroupRef;
  return 'VariantGroupRef(id: ${_this.id}, name: ${_this.name}, image: ${_this.image}, options: ${_this.options})';
}


}

/// @nodoc
abstract mixin class $VariantGroupRefCopyWith<$Res>  {
  factory $VariantGroupRefCopyWith(VariantGroupRef value, $Res Function(VariantGroupRef) _then) = _$VariantGroupRefCopyWithImpl;
@useResult
$Res call({
 String id, String name, FileRef? image, List<VariantOption> options
});


$FileRefCopyWith<$Res>? get image;

}
/// @nodoc
class _$VariantGroupRefCopyWithImpl<$Res>
    implements $VariantGroupRefCopyWith<$Res> {
  _$VariantGroupRefCopyWithImpl(this._self, this._then);

  final VariantGroupRef _self;
  final $Res Function(VariantGroupRef) _then;

/// Create a copy of VariantGroupRef
/// with the given fields replaced by the non-null parameter values.
@pragma('vm:prefer-inline') @override $Res call({Object? id = null,Object? name = null,Object? image = freezed,Object? options = null,}) {
  return _then(VariantGroupRef(
id: null == id ? _self.id : id // ignore: cast_nullable_to_non_nullable
as String,name: null == name ? _self.name : name // ignore: cast_nullable_to_non_nullable
as String,image: freezed == image ? _self.image : image // ignore: cast_nullable_to_non_nullable
as FileRef?,options: null == options ? _self.options : options // ignore: cast_nullable_to_non_nullable
as List<VariantOption>,
  ));
}
/// Create a copy of VariantGroupRef
/// with the given fields replaced by the non-null parameter values.
@override
@pragma('vm:prefer-inline')
$FileRefCopyWith<$Res>? get image {
    if (_self.image == null) {
    return null;
  }

  return $FileRefCopyWith<$Res>(_self.image!, (value) {
    return _then(_self.copyWith(image: value));
  });
}
}


/// Adds pattern-matching-related methods to [VariantGroupRef].
extension VariantGroupRefPatterns on VariantGroupRef {
/// A variant of `map` that fallback to returning `orElse`.
///
/// It is equivalent to doing:
/// ```dart
/// switch (sealedClass) {
///   case final Subclass value:
///     return ...;
///   case _:
///     return orElse();
/// }
/// ```

@optionalTypeArgs TResult maybeMap<TResult extends Object?>(TResult Function( _VariantGroupRef value)?  $default,{required TResult orElse(),}){
final _that = this;
switch (_that) {
case _VariantGroupRef() when $default != null:
return $default(_that);case _:
  return orElse();

}
}
/// A `switch`-like method, using callbacks.
///
/// Callbacks receives the raw object, upcasted.
/// It is equivalent to doing:
/// ```dart
/// switch (sealedClass) {
///   case final Subclass value:
///     return ...;
///   case final Subclass2 value:
///     return ...;
/// }
/// ```

@optionalTypeArgs TResult map<TResult extends Object?>(TResult Function( _VariantGroupRef value)  $default,){
final _that = this;
switch (_that) {
case _VariantGroupRef():
return $default(_that);case _:
  throw StateError('Unexpected subclass');

}
}
/// A variant of `map` that fallback to returning `null`.
///
/// It is equivalent to doing:
/// ```dart
/// switch (sealedClass) {
///   case final Subclass value:
///     return ...;
///   case _:
///     return null;
/// }
/// ```

@optionalTypeArgs TResult? mapOrNull<TResult extends Object?>(TResult? Function( _VariantGroupRef value)?  $default,){
final _that = this;
switch (_that) {
case _VariantGroupRef() when $default != null:
return $default(_that);case _:
  return null;

}
}
/// A variant of `when` that fallback to an `orElse` callback.
///
/// It is equivalent to doing:
/// ```dart
/// switch (sealedClass) {
///   case Subclass(:final field):
///     return ...;
///   case _:
///     return orElse();
/// }
/// ```

@optionalTypeArgs TResult maybeWhen<TResult extends Object?>(TResult Function( String id,  String name,  FileRef? image,  List<VariantOption> options)?  $default,{required TResult orElse(),}) {final _that = this;
switch (_that) {
case _VariantGroupRef() when $default != null:
return $default(_that.id,_that.name,_that.image,_that.options);case _:
  return orElse();

}
}
/// A `switch`-like method, using callbacks.
///
/// As opposed to `map`, this offers destructuring.
/// It is equivalent to doing:
/// ```dart
/// switch (sealedClass) {
///   case Subclass(:final field):
///     return ...;
///   case Subclass2(:final field2):
///     return ...;
/// }
/// ```

@optionalTypeArgs TResult when<TResult extends Object?>(TResult Function( String id,  String name,  FileRef? image,  List<VariantOption> options)  $default,) {final _that = this;
switch (_that) {
case _VariantGroupRef():
return $default(_that.id,_that.name,_that.image,_that.options);case _:
  throw StateError('Unexpected subclass');

}
}
/// A variant of `when` that fallback to returning `null`
///
/// It is equivalent to doing:
/// ```dart
/// switch (sealedClass) {
///   case Subclass(:final field):
///     return ...;
///   case _:
///     return null;
/// }
/// ```

@optionalTypeArgs TResult? whenOrNull<TResult extends Object?>(TResult? Function( String id,  String name,  FileRef? image,  List<VariantOption> options)?  $default,) {final _that = this;
switch (_that) {
case _VariantGroupRef() when $default != null:
return $default(_that.id,_that.name,_that.image,_that.options);case _:
  return null;

}
}

}

/// @nodoc

@JsonSerializable(explicitToJson: true)
class _VariantGroupRef implements VariantGroupRef {
  const _VariantGroupRef({this.id = '', this.name = '', this.image,  List<VariantOption> options = const <VariantOption>[]}): _options = options;
  factory _VariantGroupRef.fromJson(Map<String, dynamic> json) => _$VariantGroupRefFromJson(json);

@override@JsonKey() final  String id;
@override@JsonKey() final  String name;
@override final  FileRef? image;
 final  List<VariantOption> _options;
@override@JsonKey() List<VariantOption> get options {
  if (_options is EqualUnmodifiableListView) return _options;
  // ignore: implicit_dynamic_type
  return EqualUnmodifiableListView(_options);
}


/// Create a copy of VariantGroupRef
/// with the given fields replaced by the non-null parameter values.
@override @JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
_$VariantGroupRefCopyWith<_VariantGroupRef> get copyWith => __$VariantGroupRefCopyWithImpl<_VariantGroupRef>(this, _$identity);

@override
Map<String, dynamic> toJson() {
  return _$VariantGroupRefToJson(this, );
}

@override
bool operator ==(Object other) {
    return identical(this, other) || (other.runtimeType == runtimeType&&other is _VariantGroupRef&&(identical(other.id, id) || other.id == id)&&(identical(other.name, name) || other.name == name)&&(identical(other.image, image) || other.image == image)&&const DeepCollectionEquality().equals(other.options, _options));
}

@JsonKey(includeFromJson: false, includeToJson: false)
@override
int get hashCode {
    return Object.hash(runtimeType,id,name,image,const DeepCollectionEquality().hash(_options));
}

@override
String toString() {
    return 'VariantGroupRef(id: $id, name: $name, image: $image, options: $options)';
}


}

/// @nodoc
abstract mixin class _$VariantGroupRefCopyWith<$Res> implements $VariantGroupRefCopyWith<$Res> {
  factory _$VariantGroupRefCopyWith(_VariantGroupRef value, $Res Function(_VariantGroupRef) _then) = __$VariantGroupRefCopyWithImpl;
@override @useResult
$Res call({
 String id, String name, FileRef? image, List<VariantOption> options
});


@override $FileRefCopyWith<$Res>? get image;

}
/// @nodoc
class __$VariantGroupRefCopyWithImpl<$Res>
    implements _$VariantGroupRefCopyWith<$Res> {
  __$VariantGroupRefCopyWithImpl(this._self, this._then);

  final _VariantGroupRef _self;
  final $Res Function(_VariantGroupRef) _then;

/// Create a copy of VariantGroupRef
/// with the given fields replaced by the non-null parameter values.
@override @pragma('vm:prefer-inline') $Res call({Object? id = null,Object? name = null,Object? image = freezed,Object? options = null,}) {
  return _then(_VariantGroupRef(
id: null == id ? _self.id : id // ignore: cast_nullable_to_non_nullable
as String,name: null == name ? _self.name : name // ignore: cast_nullable_to_non_nullable
as String,image: freezed == image ? _self.image : image // ignore: cast_nullable_to_non_nullable
as FileRef?,options: null == options ? _self._options : options // ignore: cast_nullable_to_non_nullable
as List<VariantOption>,
  ));
}

/// Create a copy of VariantGroupRef
/// with the given fields replaced by the non-null parameter values.
@override
@pragma('vm:prefer-inline')
$FileRefCopyWith<$Res>? get image {
    if (_self.image == null) {
    return null;
  }

  return $FileRefCopyWith<$Res>(_self.image!, (value) {
    return _then(_self.copyWith(image: value));
  });
}
}


/// @nodoc
mixin _$MenuChoice {

 String get group; String get name; num get quantity;@JsonKey(name: 'option_id', includeIfNull: false) String? get optionId;
/// Create a copy of MenuChoice
/// with the given fields replaced by the non-null parameter values.
@JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
$MenuChoiceCopyWith<MenuChoice> get copyWith => _$MenuChoiceCopyWithImpl<MenuChoice>(this as MenuChoice, _$identity);

  /// Serializes this MenuChoice to a JSON map.
  Map<String, dynamic> toJson();


@override
bool operator ==(Object other) {
  final _this = this as MenuChoice;
  return identical(this, other) || (other.runtimeType == runtimeType&&other is MenuChoice&&(identical(other.group, _this.group) || other.group == _this.group)&&(identical(other.name, _this.name) || other.name == _this.name)&&(identical(other.quantity, _this.quantity) || other.quantity == _this.quantity)&&(identical(other.optionId, _this.optionId) || other.optionId == _this.optionId));
}

@JsonKey(includeFromJson: false, includeToJson: false)
@override
int get hashCode {
  final _this = this as MenuChoice;
  return Object.hash(runtimeType,_this.group,_this.name,_this.quantity,_this.optionId);
}

@override
String toString() {
  final _this = this as MenuChoice;
  return 'MenuChoice(group: ${_this.group}, name: ${_this.name}, quantity: ${_this.quantity}, optionId: ${_this.optionId})';
}


}

/// @nodoc
abstract mixin class $MenuChoiceCopyWith<$Res>  {
  factory $MenuChoiceCopyWith(MenuChoice value, $Res Function(MenuChoice) _then) = _$MenuChoiceCopyWithImpl;
@useResult
$Res call({
 String group, String name, num quantity,@JsonKey(name: 'option_id', includeIfNull: false) String? optionId
});




}
/// @nodoc
class _$MenuChoiceCopyWithImpl<$Res>
    implements $MenuChoiceCopyWith<$Res> {
  _$MenuChoiceCopyWithImpl(this._self, this._then);

  final MenuChoice _self;
  final $Res Function(MenuChoice) _then;

/// Create a copy of MenuChoice
/// with the given fields replaced by the non-null parameter values.
@pragma('vm:prefer-inline') @override $Res call({Object? group = null,Object? name = null,Object? quantity = null,Object? optionId = freezed,}) {
  return _then(MenuChoice(
group: null == group ? _self.group : group // ignore: cast_nullable_to_non_nullable
as String,name: null == name ? _self.name : name // ignore: cast_nullable_to_non_nullable
as String,quantity: null == quantity ? _self.quantity : quantity // ignore: cast_nullable_to_non_nullable
as num,optionId: freezed == optionId ? _self.optionId : optionId // ignore: cast_nullable_to_non_nullable
as String?,
  ));
}

}


/// Adds pattern-matching-related methods to [MenuChoice].
extension MenuChoicePatterns on MenuChoice {
/// A variant of `map` that fallback to returning `orElse`.
///
/// It is equivalent to doing:
/// ```dart
/// switch (sealedClass) {
///   case final Subclass value:
///     return ...;
///   case _:
///     return orElse();
/// }
/// ```

@optionalTypeArgs TResult maybeMap<TResult extends Object?>(TResult Function( _MenuChoice value)?  $default,{required TResult orElse(),}){
final _that = this;
switch (_that) {
case _MenuChoice() when $default != null:
return $default(_that);case _:
  return orElse();

}
}
/// A `switch`-like method, using callbacks.
///
/// Callbacks receives the raw object, upcasted.
/// It is equivalent to doing:
/// ```dart
/// switch (sealedClass) {
///   case final Subclass value:
///     return ...;
///   case final Subclass2 value:
///     return ...;
/// }
/// ```

@optionalTypeArgs TResult map<TResult extends Object?>(TResult Function( _MenuChoice value)  $default,){
final _that = this;
switch (_that) {
case _MenuChoice():
return $default(_that);case _:
  throw StateError('Unexpected subclass');

}
}
/// A variant of `map` that fallback to returning `null`.
///
/// It is equivalent to doing:
/// ```dart
/// switch (sealedClass) {
///   case final Subclass value:
///     return ...;
///   case _:
///     return null;
/// }
/// ```

@optionalTypeArgs TResult? mapOrNull<TResult extends Object?>(TResult? Function( _MenuChoice value)?  $default,){
final _that = this;
switch (_that) {
case _MenuChoice() when $default != null:
return $default(_that);case _:
  return null;

}
}
/// A variant of `when` that fallback to an `orElse` callback.
///
/// It is equivalent to doing:
/// ```dart
/// switch (sealedClass) {
///   case Subclass(:final field):
///     return ...;
///   case _:
///     return orElse();
/// }
/// ```

@optionalTypeArgs TResult maybeWhen<TResult extends Object?>(TResult Function( String group,  String name,  num quantity, @JsonKey(name: 'option_id', includeIfNull: false)  String? optionId)?  $default,{required TResult orElse(),}) {final _that = this;
switch (_that) {
case _MenuChoice() when $default != null:
return $default(_that.group,_that.name,_that.quantity,_that.optionId);case _:
  return orElse();

}
}
/// A `switch`-like method, using callbacks.
///
/// As opposed to `map`, this offers destructuring.
/// It is equivalent to doing:
/// ```dart
/// switch (sealedClass) {
///   case Subclass(:final field):
///     return ...;
///   case Subclass2(:final field2):
///     return ...;
/// }
/// ```

@optionalTypeArgs TResult when<TResult extends Object?>(TResult Function( String group,  String name,  num quantity, @JsonKey(name: 'option_id', includeIfNull: false)  String? optionId)  $default,) {final _that = this;
switch (_that) {
case _MenuChoice():
return $default(_that.group,_that.name,_that.quantity,_that.optionId);case _:
  throw StateError('Unexpected subclass');

}
}
/// A variant of `when` that fallback to returning `null`
///
/// It is equivalent to doing:
/// ```dart
/// switch (sealedClass) {
///   case Subclass(:final field):
///     return ...;
///   case _:
///     return null;
/// }
/// ```

@optionalTypeArgs TResult? whenOrNull<TResult extends Object?>(TResult? Function( String group,  String name,  num quantity, @JsonKey(name: 'option_id', includeIfNull: false)  String? optionId)?  $default,) {final _that = this;
switch (_that) {
case _MenuChoice() when $default != null:
return $default(_that.group,_that.name,_that.quantity,_that.optionId);case _:
  return null;

}
}

}

/// @nodoc
@JsonSerializable()

class _MenuChoice implements MenuChoice {
  const _MenuChoice({this.group = '', this.name = '', this.quantity = 1, @JsonKey(name: 'option_id', includeIfNull: false) this.optionId});
  factory _MenuChoice.fromJson(Map<String, dynamic> json) => _$MenuChoiceFromJson(json);

@override@JsonKey() final  String group;
@override@JsonKey() final  String name;
@override@JsonKey() final  num quantity;
@override@JsonKey(name: 'option_id', includeIfNull: false) final  String? optionId;

/// Create a copy of MenuChoice
/// with the given fields replaced by the non-null parameter values.
@override @JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
_$MenuChoiceCopyWith<_MenuChoice> get copyWith => __$MenuChoiceCopyWithImpl<_MenuChoice>(this, _$identity);

@override
Map<String, dynamic> toJson() {
  return _$MenuChoiceToJson(this, );
}

@override
bool operator ==(Object other) {
    return identical(this, other) || (other.runtimeType == runtimeType&&other is _MenuChoice&&(identical(other.group, group) || other.group == group)&&(identical(other.name, name) || other.name == name)&&(identical(other.quantity, quantity) || other.quantity == quantity)&&(identical(other.optionId, optionId) || other.optionId == optionId));
}

@JsonKey(includeFromJson: false, includeToJson: false)
@override
int get hashCode {
    return Object.hash(runtimeType,group,name,quantity,optionId);
}

@override
String toString() {
    return 'MenuChoice(group: $group, name: $name, quantity: $quantity, optionId: $optionId)';
}


}

/// @nodoc
abstract mixin class _$MenuChoiceCopyWith<$Res> implements $MenuChoiceCopyWith<$Res> {
  factory _$MenuChoiceCopyWith(_MenuChoice value, $Res Function(_MenuChoice) _then) = __$MenuChoiceCopyWithImpl;
@override @useResult
$Res call({
 String group, String name, num quantity,@JsonKey(name: 'option_id', includeIfNull: false) String? optionId
});




}
/// @nodoc
class __$MenuChoiceCopyWithImpl<$Res>
    implements _$MenuChoiceCopyWith<$Res> {
  __$MenuChoiceCopyWithImpl(this._self, this._then);

  final _MenuChoice _self;
  final $Res Function(_MenuChoice) _then;

/// Create a copy of MenuChoice
/// with the given fields replaced by the non-null parameter values.
@override @pragma('vm:prefer-inline') $Res call({Object? group = null,Object? name = null,Object? quantity = null,Object? optionId = freezed,}) {
  return _then(_MenuChoice(
group: null == group ? _self.group : group // ignore: cast_nullable_to_non_nullable
as String,name: null == name ? _self.name : name // ignore: cast_nullable_to_non_nullable
as String,quantity: null == quantity ? _self.quantity : quantity // ignore: cast_nullable_to_non_nullable
as num,optionId: freezed == optionId ? _self.optionId : optionId // ignore: cast_nullable_to_non_nullable
as String?,
  ));
}


}


/// @nodoc
mixin _$POSMenuOptionsResponse {

 List<AddonGroup> get groups;/// The products of the options, each once, including ones not for sale on their own.
 List<Product> get products;/// The groups each menu offers, in order, by product id. A variant's are its group's first,
/// then its own.
@JsonKey(name: 'product_groups') Map<String, List<String>> get productGroups;
/// Create a copy of POSMenuOptionsResponse
/// with the given fields replaced by the non-null parameter values.
@JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
$POSMenuOptionsResponseCopyWith<POSMenuOptionsResponse> get copyWith => _$POSMenuOptionsResponseCopyWithImpl<POSMenuOptionsResponse>(this as POSMenuOptionsResponse, _$identity);

  /// Serializes this POSMenuOptionsResponse to a JSON map.
  Map<String, dynamic> toJson();


@override
bool operator ==(Object other) {
  final _this = this as POSMenuOptionsResponse;
  return identical(this, other) || (other.runtimeType == runtimeType&&other is POSMenuOptionsResponse&&const DeepCollectionEquality().equals(other.groups, _this.groups)&&const DeepCollectionEquality().equals(other.products, _this.products)&&const DeepCollectionEquality().equals(other.productGroups, _this.productGroups));
}

@JsonKey(includeFromJson: false, includeToJson: false)
@override
int get hashCode {
  final _this = this as POSMenuOptionsResponse;
  return Object.hash(runtimeType,const DeepCollectionEquality().hash(_this.groups),const DeepCollectionEquality().hash(_this.products),const DeepCollectionEquality().hash(_this.productGroups));
}

@override
String toString() {
  final _this = this as POSMenuOptionsResponse;
  return 'POSMenuOptionsResponse(groups: ${_this.groups}, products: ${_this.products}, productGroups: ${_this.productGroups})';
}


}

/// @nodoc
abstract mixin class $POSMenuOptionsResponseCopyWith<$Res>  {
  factory $POSMenuOptionsResponseCopyWith(POSMenuOptionsResponse value, $Res Function(POSMenuOptionsResponse) _then) = _$POSMenuOptionsResponseCopyWithImpl;
@useResult
$Res call({
 List<AddonGroup> groups, List<Product> products,@JsonKey(name: 'product_groups') Map<String, List<String>> productGroups
});




}
/// @nodoc
class _$POSMenuOptionsResponseCopyWithImpl<$Res>
    implements $POSMenuOptionsResponseCopyWith<$Res> {
  _$POSMenuOptionsResponseCopyWithImpl(this._self, this._then);

  final POSMenuOptionsResponse _self;
  final $Res Function(POSMenuOptionsResponse) _then;

/// Create a copy of POSMenuOptionsResponse
/// with the given fields replaced by the non-null parameter values.
@pragma('vm:prefer-inline') @override $Res call({Object? groups = null,Object? products = null,Object? productGroups = null,}) {
  return _then(POSMenuOptionsResponse(
groups: null == groups ? _self.groups : groups // ignore: cast_nullable_to_non_nullable
as List<AddonGroup>,products: null == products ? _self.products : products // ignore: cast_nullable_to_non_nullable
as List<Product>,productGroups: null == productGroups ? _self.productGroups : productGroups // ignore: cast_nullable_to_non_nullable
as Map<String, List<String>>,
  ));
}

}


/// Adds pattern-matching-related methods to [POSMenuOptionsResponse].
extension POSMenuOptionsResponsePatterns on POSMenuOptionsResponse {
/// A variant of `map` that fallback to returning `orElse`.
///
/// It is equivalent to doing:
/// ```dart
/// switch (sealedClass) {
///   case final Subclass value:
///     return ...;
///   case _:
///     return orElse();
/// }
/// ```

@optionalTypeArgs TResult maybeMap<TResult extends Object?>(TResult Function( _POSMenuOptionsResponse value)?  $default,{required TResult orElse(),}){
final _that = this;
switch (_that) {
case _POSMenuOptionsResponse() when $default != null:
return $default(_that);case _:
  return orElse();

}
}
/// A `switch`-like method, using callbacks.
///
/// Callbacks receives the raw object, upcasted.
/// It is equivalent to doing:
/// ```dart
/// switch (sealedClass) {
///   case final Subclass value:
///     return ...;
///   case final Subclass2 value:
///     return ...;
/// }
/// ```

@optionalTypeArgs TResult map<TResult extends Object?>(TResult Function( _POSMenuOptionsResponse value)  $default,){
final _that = this;
switch (_that) {
case _POSMenuOptionsResponse():
return $default(_that);case _:
  throw StateError('Unexpected subclass');

}
}
/// A variant of `map` that fallback to returning `null`.
///
/// It is equivalent to doing:
/// ```dart
/// switch (sealedClass) {
///   case final Subclass value:
///     return ...;
///   case _:
///     return null;
/// }
/// ```

@optionalTypeArgs TResult? mapOrNull<TResult extends Object?>(TResult? Function( _POSMenuOptionsResponse value)?  $default,){
final _that = this;
switch (_that) {
case _POSMenuOptionsResponse() when $default != null:
return $default(_that);case _:
  return null;

}
}
/// A variant of `when` that fallback to an `orElse` callback.
///
/// It is equivalent to doing:
/// ```dart
/// switch (sealedClass) {
///   case Subclass(:final field):
///     return ...;
///   case _:
///     return orElse();
/// }
/// ```

@optionalTypeArgs TResult maybeWhen<TResult extends Object?>(TResult Function( List<AddonGroup> groups,  List<Product> products, @JsonKey(name: 'product_groups')  Map<String, List<String>> productGroups)?  $default,{required TResult orElse(),}) {final _that = this;
switch (_that) {
case _POSMenuOptionsResponse() when $default != null:
return $default(_that.groups,_that.products,_that.productGroups);case _:
  return orElse();

}
}
/// A `switch`-like method, using callbacks.
///
/// As opposed to `map`, this offers destructuring.
/// It is equivalent to doing:
/// ```dart
/// switch (sealedClass) {
///   case Subclass(:final field):
///     return ...;
///   case Subclass2(:final field2):
///     return ...;
/// }
/// ```

@optionalTypeArgs TResult when<TResult extends Object?>(TResult Function( List<AddonGroup> groups,  List<Product> products, @JsonKey(name: 'product_groups')  Map<String, List<String>> productGroups)  $default,) {final _that = this;
switch (_that) {
case _POSMenuOptionsResponse():
return $default(_that.groups,_that.products,_that.productGroups);case _:
  throw StateError('Unexpected subclass');

}
}
/// A variant of `when` that fallback to returning `null`
///
/// It is equivalent to doing:
/// ```dart
/// switch (sealedClass) {
///   case Subclass(:final field):
///     return ...;
///   case _:
///     return null;
/// }
/// ```

@optionalTypeArgs TResult? whenOrNull<TResult extends Object?>(TResult? Function( List<AddonGroup> groups,  List<Product> products, @JsonKey(name: 'product_groups')  Map<String, List<String>> productGroups)?  $default,) {final _that = this;
switch (_that) {
case _POSMenuOptionsResponse() when $default != null:
return $default(_that.groups,_that.products,_that.productGroups);case _:
  return null;

}
}

}

/// @nodoc

@JsonSerializable(explicitToJson: true)
class _POSMenuOptionsResponse implements POSMenuOptionsResponse {
  const _POSMenuOptionsResponse({ List<AddonGroup> groups = const <AddonGroup>[],  List<Product> products = const <Product>[], @JsonKey(name: 'product_groups')  Map<String, List<String>> productGroups = const <String, List<String>>{}}): _groups = groups,_products = products,_productGroups = productGroups;
  factory _POSMenuOptionsResponse.fromJson(Map<String, dynamic> json) => _$POSMenuOptionsResponseFromJson(json);

 final  List<AddonGroup> _groups;
@override@JsonKey() List<AddonGroup> get groups {
  if (_groups is EqualUnmodifiableListView) return _groups;
  // ignore: implicit_dynamic_type
  return EqualUnmodifiableListView(_groups);
}

/// The products of the options, each once, including ones not for sale on their own.
 final  List<Product> _products;
/// The products of the options, each once, including ones not for sale on their own.
@override@JsonKey() List<Product> get products {
  if (_products is EqualUnmodifiableListView) return _products;
  // ignore: implicit_dynamic_type
  return EqualUnmodifiableListView(_products);
}

/// The groups each menu offers, in order, by product id. A variant's are its group's first,
/// then its own.
 final  Map<String, List<String>> _productGroups;
/// The groups each menu offers, in order, by product id. A variant's are its group's first,
/// then its own.
@override@JsonKey(name: 'product_groups') Map<String, List<String>> get productGroups {
  if (_productGroups is EqualUnmodifiableMapView) return _productGroups;
  // ignore: implicit_dynamic_type
  return EqualUnmodifiableMapView(_productGroups);
}


/// Create a copy of POSMenuOptionsResponse
/// with the given fields replaced by the non-null parameter values.
@override @JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
_$POSMenuOptionsResponseCopyWith<_POSMenuOptionsResponse> get copyWith => __$POSMenuOptionsResponseCopyWithImpl<_POSMenuOptionsResponse>(this, _$identity);

@override
Map<String, dynamic> toJson() {
  return _$POSMenuOptionsResponseToJson(this, );
}

@override
bool operator ==(Object other) {
    return identical(this, other) || (other.runtimeType == runtimeType&&other is _POSMenuOptionsResponse&&const DeepCollectionEquality().equals(other.groups, _groups)&&const DeepCollectionEquality().equals(other.products, _products)&&const DeepCollectionEquality().equals(other.productGroups, _productGroups));
}

@JsonKey(includeFromJson: false, includeToJson: false)
@override
int get hashCode {
    return Object.hash(runtimeType,const DeepCollectionEquality().hash(_groups),const DeepCollectionEquality().hash(_products),const DeepCollectionEquality().hash(_productGroups));
}

@override
String toString() {
    return 'POSMenuOptionsResponse(groups: $groups, products: $products, productGroups: $productGroups)';
}


}

/// @nodoc
abstract mixin class _$POSMenuOptionsResponseCopyWith<$Res> implements $POSMenuOptionsResponseCopyWith<$Res> {
  factory _$POSMenuOptionsResponseCopyWith(_POSMenuOptionsResponse value, $Res Function(_POSMenuOptionsResponse) _then) = __$POSMenuOptionsResponseCopyWithImpl;
@override @useResult
$Res call({
 List<AddonGroup> groups, List<Product> products,@JsonKey(name: 'product_groups') Map<String, List<String>> productGroups
});




}
/// @nodoc
class __$POSMenuOptionsResponseCopyWithImpl<$Res>
    implements _$POSMenuOptionsResponseCopyWith<$Res> {
  __$POSMenuOptionsResponseCopyWithImpl(this._self, this._then);

  final _POSMenuOptionsResponse _self;
  final $Res Function(_POSMenuOptionsResponse) _then;

/// Create a copy of POSMenuOptionsResponse
/// with the given fields replaced by the non-null parameter values.
@override @pragma('vm:prefer-inline') $Res call({Object? groups = null,Object? products = null,Object? productGroups = null,}) {
  return _then(_POSMenuOptionsResponse(
groups: null == groups ? _self._groups : groups // ignore: cast_nullable_to_non_nullable
as List<AddonGroup>,products: null == products ? _self._products : products // ignore: cast_nullable_to_non_nullable
as List<Product>,productGroups: null == productGroups ? _self._productGroups : productGroups // ignore: cast_nullable_to_non_nullable
as Map<String, List<String>>,
  ));
}


}

// dart format on
