// GENERATED CODE - DO NOT MODIFY BY HAND
// coverage:ignore-file
// ignore_for_file: type=lint, type=warning, deprecated_member_use, deprecated_member_use_from_same_package
// ignore_for_file: unused_element, deprecated_member_use, deprecated_member_use_from_same_package, use_function_type_syntax_for_parameters, unnecessary_const, avoid_init_to_null, invalid_override_different_default_values_named, prefer_expression_function_bodies, annotate_overrides, invalid_annotation_target, unnecessary_question_mark

part of 'product.dart';

// **************************************************************************
// FreezedGenerator
// **************************************************************************

// GENERATED CODE - DO NOT MODIFY BY HAND
// dart format off
T _$identity<T>(T value) => value;

/// @nodoc
mixin _$ProductTax {

 String get id; num get rate;
/// Create a copy of ProductTax
/// with the given fields replaced by the non-null parameter values.
@JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
$ProductTaxCopyWith<ProductTax> get copyWith => _$ProductTaxCopyWithImpl<ProductTax>(this as ProductTax, _$identity);

  /// Serializes this ProductTax to a JSON map.
  Map<String, dynamic> toJson();


@override
bool operator ==(Object other) {
  final _this = this as ProductTax;
  return identical(this, other) || (other.runtimeType == runtimeType&&other is ProductTax&&(identical(other.id, _this.id) || other.id == _this.id)&&(identical(other.rate, _this.rate) || other.rate == _this.rate));
}

@JsonKey(includeFromJson: false, includeToJson: false)
@override
int get hashCode {
  final _this = this as ProductTax;
  return Object.hash(runtimeType,_this.id,_this.rate);
}

@override
String toString() {
  final _this = this as ProductTax;
  return 'ProductTax(id: ${_this.id}, rate: ${_this.rate})';
}


}

/// @nodoc
abstract mixin class $ProductTaxCopyWith<$Res>  {
  factory $ProductTaxCopyWith(ProductTax value, $Res Function(ProductTax) _then) = _$ProductTaxCopyWithImpl;
@useResult
$Res call({
 String id, num rate
});




}
/// @nodoc
class _$ProductTaxCopyWithImpl<$Res>
    implements $ProductTaxCopyWith<$Res> {
  _$ProductTaxCopyWithImpl(this._self, this._then);

  final ProductTax _self;
  final $Res Function(ProductTax) _then;

/// Create a copy of ProductTax
/// with the given fields replaced by the non-null parameter values.
@pragma('vm:prefer-inline') @override $Res call({Object? id = null,Object? rate = null,}) {
  return _then(ProductTax(
id: null == id ? _self.id : id // ignore: cast_nullable_to_non_nullable
as String,rate: null == rate ? _self.rate : rate // ignore: cast_nullable_to_non_nullable
as num,
  ));
}

}


/// Adds pattern-matching-related methods to [ProductTax].
extension ProductTaxPatterns on ProductTax {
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

@optionalTypeArgs TResult maybeMap<TResult extends Object?>(TResult Function( _ProductTax value)?  $default,{required TResult orElse(),}){
final _that = this;
switch (_that) {
case _ProductTax() when $default != null:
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

@optionalTypeArgs TResult map<TResult extends Object?>(TResult Function( _ProductTax value)  $default,){
final _that = this;
switch (_that) {
case _ProductTax():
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

@optionalTypeArgs TResult? mapOrNull<TResult extends Object?>(TResult? Function( _ProductTax value)?  $default,){
final _that = this;
switch (_that) {
case _ProductTax() when $default != null:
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

@optionalTypeArgs TResult maybeWhen<TResult extends Object?>(TResult Function( String id,  num rate)?  $default,{required TResult orElse(),}) {final _that = this;
switch (_that) {
case _ProductTax() when $default != null:
return $default(_that.id,_that.rate);case _:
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

@optionalTypeArgs TResult when<TResult extends Object?>(TResult Function( String id,  num rate)  $default,) {final _that = this;
switch (_that) {
case _ProductTax():
return $default(_that.id,_that.rate);case _:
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

@optionalTypeArgs TResult? whenOrNull<TResult extends Object?>(TResult? Function( String id,  num rate)?  $default,) {final _that = this;
switch (_that) {
case _ProductTax() when $default != null:
return $default(_that.id,_that.rate);case _:
  return null;

}
}

}

/// @nodoc
@JsonSerializable()

class _ProductTax implements ProductTax {
  const _ProductTax({required this.id, required this.rate});
  factory _ProductTax.fromJson(Map<String, dynamic> json) => _$ProductTaxFromJson(json);

@override final  String id;
@override final  num rate;

/// Create a copy of ProductTax
/// with the given fields replaced by the non-null parameter values.
@override @JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
_$ProductTaxCopyWith<_ProductTax> get copyWith => __$ProductTaxCopyWithImpl<_ProductTax>(this, _$identity);

@override
Map<String, dynamic> toJson() {
  return _$ProductTaxToJson(this, );
}

@override
bool operator ==(Object other) {
    return identical(this, other) || (other.runtimeType == runtimeType&&other is _ProductTax&&(identical(other.id, id) || other.id == id)&&(identical(other.rate, rate) || other.rate == rate));
}

@JsonKey(includeFromJson: false, includeToJson: false)
@override
int get hashCode {
    return Object.hash(runtimeType,id,rate);
}

@override
String toString() {
    return 'ProductTax(id: $id, rate: $rate)';
}


}

/// @nodoc
abstract mixin class _$ProductTaxCopyWith<$Res> implements $ProductTaxCopyWith<$Res> {
  factory _$ProductTaxCopyWith(_ProductTax value, $Res Function(_ProductTax) _then) = __$ProductTaxCopyWithImpl;
@override @useResult
$Res call({
 String id, num rate
});




}
/// @nodoc
class __$ProductTaxCopyWithImpl<$Res>
    implements _$ProductTaxCopyWith<$Res> {
  __$ProductTaxCopyWithImpl(this._self, this._then);

  final _ProductTax _self;
  final $Res Function(_ProductTax) _then;

/// Create a copy of ProductTax
/// with the given fields replaced by the non-null parameter values.
@override @pragma('vm:prefer-inline') $Res call({Object? id = null,Object? rate = null,}) {
  return _then(_ProductTax(
id: null == id ? _self.id : id // ignore: cast_nullable_to_non_nullable
as String,rate: null == rate ? _self.rate : rate // ignore: cast_nullable_to_non_nullable
as num,
  ));
}


}


/// @nodoc
mixin _$BundleRecipeProduct {

 String? get id; String? get name;@JsonKey(name: 'serial_tracking', unknownEnumValue: JsonKey.nullForUndefinedEnumValue) SerialTracking? get serialTracking;
/// Create a copy of BundleRecipeProduct
/// with the given fields replaced by the non-null parameter values.
@JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
$BundleRecipeProductCopyWith<BundleRecipeProduct> get copyWith => _$BundleRecipeProductCopyWithImpl<BundleRecipeProduct>(this as BundleRecipeProduct, _$identity);

  /// Serializes this BundleRecipeProduct to a JSON map.
  Map<String, dynamic> toJson();


@override
bool operator ==(Object other) {
  final _this = this as BundleRecipeProduct;
  return identical(this, other) || (other.runtimeType == runtimeType&&other is BundleRecipeProduct&&(identical(other.id, _this.id) || other.id == _this.id)&&(identical(other.name, _this.name) || other.name == _this.name)&&(identical(other.serialTracking, _this.serialTracking) || other.serialTracking == _this.serialTracking));
}

@JsonKey(includeFromJson: false, includeToJson: false)
@override
int get hashCode {
  final _this = this as BundleRecipeProduct;
  return Object.hash(runtimeType,_this.id,_this.name,_this.serialTracking);
}

@override
String toString() {
  final _this = this as BundleRecipeProduct;
  return 'BundleRecipeProduct(id: ${_this.id}, name: ${_this.name}, serialTracking: ${_this.serialTracking})';
}


}

/// @nodoc
abstract mixin class $BundleRecipeProductCopyWith<$Res>  {
  factory $BundleRecipeProductCopyWith(BundleRecipeProduct value, $Res Function(BundleRecipeProduct) _then) = _$BundleRecipeProductCopyWithImpl;
@useResult
$Res call({
 String? id, String? name,@JsonKey(name: 'serial_tracking', unknownEnumValue: JsonKey.nullForUndefinedEnumValue) SerialTracking? serialTracking
});




}
/// @nodoc
class _$BundleRecipeProductCopyWithImpl<$Res>
    implements $BundleRecipeProductCopyWith<$Res> {
  _$BundleRecipeProductCopyWithImpl(this._self, this._then);

  final BundleRecipeProduct _self;
  final $Res Function(BundleRecipeProduct) _then;

/// Create a copy of BundleRecipeProduct
/// with the given fields replaced by the non-null parameter values.
@pragma('vm:prefer-inline') @override $Res call({Object? id = freezed,Object? name = freezed,Object? serialTracking = freezed,}) {
  return _then(BundleRecipeProduct(
id: freezed == id ? _self.id : id // ignore: cast_nullable_to_non_nullable
as String?,name: freezed == name ? _self.name : name // ignore: cast_nullable_to_non_nullable
as String?,serialTracking: freezed == serialTracking ? _self.serialTracking : serialTracking // ignore: cast_nullable_to_non_nullable
as SerialTracking?,
  ));
}

}


/// Adds pattern-matching-related methods to [BundleRecipeProduct].
extension BundleRecipeProductPatterns on BundleRecipeProduct {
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

@optionalTypeArgs TResult maybeMap<TResult extends Object?>(TResult Function( _BundleRecipeProduct value)?  $default,{required TResult orElse(),}){
final _that = this;
switch (_that) {
case _BundleRecipeProduct() when $default != null:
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

@optionalTypeArgs TResult map<TResult extends Object?>(TResult Function( _BundleRecipeProduct value)  $default,){
final _that = this;
switch (_that) {
case _BundleRecipeProduct():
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

@optionalTypeArgs TResult? mapOrNull<TResult extends Object?>(TResult? Function( _BundleRecipeProduct value)?  $default,){
final _that = this;
switch (_that) {
case _BundleRecipeProduct() when $default != null:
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

@optionalTypeArgs TResult maybeWhen<TResult extends Object?>(TResult Function( String? id,  String? name, @JsonKey(name: 'serial_tracking', unknownEnumValue: JsonKey.nullForUndefinedEnumValue)  SerialTracking? serialTracking)?  $default,{required TResult orElse(),}) {final _that = this;
switch (_that) {
case _BundleRecipeProduct() when $default != null:
return $default(_that.id,_that.name,_that.serialTracking);case _:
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

@optionalTypeArgs TResult when<TResult extends Object?>(TResult Function( String? id,  String? name, @JsonKey(name: 'serial_tracking', unknownEnumValue: JsonKey.nullForUndefinedEnumValue)  SerialTracking? serialTracking)  $default,) {final _that = this;
switch (_that) {
case _BundleRecipeProduct():
return $default(_that.id,_that.name,_that.serialTracking);case _:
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

@optionalTypeArgs TResult? whenOrNull<TResult extends Object?>(TResult? Function( String? id,  String? name, @JsonKey(name: 'serial_tracking', unknownEnumValue: JsonKey.nullForUndefinedEnumValue)  SerialTracking? serialTracking)?  $default,) {final _that = this;
switch (_that) {
case _BundleRecipeProduct() when $default != null:
return $default(_that.id,_that.name,_that.serialTracking);case _:
  return null;

}
}

}

/// @nodoc
@JsonSerializable()

class _BundleRecipeProduct implements BundleRecipeProduct {
  const _BundleRecipeProduct({this.id, this.name, @JsonKey(name: 'serial_tracking', unknownEnumValue: JsonKey.nullForUndefinedEnumValue) this.serialTracking});
  factory _BundleRecipeProduct.fromJson(Map<String, dynamic> json) => _$BundleRecipeProductFromJson(json);

@override final  String? id;
@override final  String? name;
@override@JsonKey(name: 'serial_tracking', unknownEnumValue: JsonKey.nullForUndefinedEnumValue) final  SerialTracking? serialTracking;

/// Create a copy of BundleRecipeProduct
/// with the given fields replaced by the non-null parameter values.
@override @JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
_$BundleRecipeProductCopyWith<_BundleRecipeProduct> get copyWith => __$BundleRecipeProductCopyWithImpl<_BundleRecipeProduct>(this, _$identity);

@override
Map<String, dynamic> toJson() {
  return _$BundleRecipeProductToJson(this, );
}

@override
bool operator ==(Object other) {
    return identical(this, other) || (other.runtimeType == runtimeType&&other is _BundleRecipeProduct&&(identical(other.id, id) || other.id == id)&&(identical(other.name, name) || other.name == name)&&(identical(other.serialTracking, serialTracking) || other.serialTracking == serialTracking));
}

@JsonKey(includeFromJson: false, includeToJson: false)
@override
int get hashCode {
    return Object.hash(runtimeType,id,name,serialTracking);
}

@override
String toString() {
    return 'BundleRecipeProduct(id: $id, name: $name, serialTracking: $serialTracking)';
}


}

/// @nodoc
abstract mixin class _$BundleRecipeProductCopyWith<$Res> implements $BundleRecipeProductCopyWith<$Res> {
  factory _$BundleRecipeProductCopyWith(_BundleRecipeProduct value, $Res Function(_BundleRecipeProduct) _then) = __$BundleRecipeProductCopyWithImpl;
@override @useResult
$Res call({
 String? id, String? name,@JsonKey(name: 'serial_tracking', unknownEnumValue: JsonKey.nullForUndefinedEnumValue) SerialTracking? serialTracking
});




}
/// @nodoc
class __$BundleRecipeProductCopyWithImpl<$Res>
    implements _$BundleRecipeProductCopyWith<$Res> {
  __$BundleRecipeProductCopyWithImpl(this._self, this._then);

  final _BundleRecipeProduct _self;
  final $Res Function(_BundleRecipeProduct) _then;

/// Create a copy of BundleRecipeProduct
/// with the given fields replaced by the non-null parameter values.
@override @pragma('vm:prefer-inline') $Res call({Object? id = freezed,Object? name = freezed,Object? serialTracking = freezed,}) {
  return _then(_BundleRecipeProduct(
id: freezed == id ? _self.id : id // ignore: cast_nullable_to_non_nullable
as String?,name: freezed == name ? _self.name : name // ignore: cast_nullable_to_non_nullable
as String?,serialTracking: freezed == serialTracking ? _self.serialTracking : serialTracking // ignore: cast_nullable_to_non_nullable
as SerialTracking?,
  ));
}


}


/// @nodoc
mixin _$BundleRecipeRow {

@JsonKey(name: 'product_id') String get productId;@JsonKey(unknownEnumValue: JsonKey.nullForUndefinedEnumValue) ProductType? get type;/// Recipe quantity per one bundle, in the leaf's unit; absent for a service leaf.
 num? get quantity; BundleRecipeProduct? get product;
/// Create a copy of BundleRecipeRow
/// with the given fields replaced by the non-null parameter values.
@JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
$BundleRecipeRowCopyWith<BundleRecipeRow> get copyWith => _$BundleRecipeRowCopyWithImpl<BundleRecipeRow>(this as BundleRecipeRow, _$identity);

  /// Serializes this BundleRecipeRow to a JSON map.
  Map<String, dynamic> toJson();


@override
bool operator ==(Object other) {
  final _this = this as BundleRecipeRow;
  return identical(this, other) || (other.runtimeType == runtimeType&&other is BundleRecipeRow&&(identical(other.productId, _this.productId) || other.productId == _this.productId)&&(identical(other.type, _this.type) || other.type == _this.type)&&(identical(other.quantity, _this.quantity) || other.quantity == _this.quantity)&&(identical(other.product, _this.product) || other.product == _this.product));
}

@JsonKey(includeFromJson: false, includeToJson: false)
@override
int get hashCode {
  final _this = this as BundleRecipeRow;
  return Object.hash(runtimeType,_this.productId,_this.type,_this.quantity,_this.product);
}

@override
String toString() {
  final _this = this as BundleRecipeRow;
  return 'BundleRecipeRow(productId: ${_this.productId}, type: ${_this.type}, quantity: ${_this.quantity}, product: ${_this.product})';
}


}

/// @nodoc
abstract mixin class $BundleRecipeRowCopyWith<$Res>  {
  factory $BundleRecipeRowCopyWith(BundleRecipeRow value, $Res Function(BundleRecipeRow) _then) = _$BundleRecipeRowCopyWithImpl;
@useResult
$Res call({
@JsonKey(name: 'product_id') String productId,@JsonKey(unknownEnumValue: JsonKey.nullForUndefinedEnumValue) ProductType? type, num? quantity, BundleRecipeProduct? product
});


$BundleRecipeProductCopyWith<$Res>? get product;

}
/// @nodoc
class _$BundleRecipeRowCopyWithImpl<$Res>
    implements $BundleRecipeRowCopyWith<$Res> {
  _$BundleRecipeRowCopyWithImpl(this._self, this._then);

  final BundleRecipeRow _self;
  final $Res Function(BundleRecipeRow) _then;

/// Create a copy of BundleRecipeRow
/// with the given fields replaced by the non-null parameter values.
@pragma('vm:prefer-inline') @override $Res call({Object? productId = null,Object? type = freezed,Object? quantity = freezed,Object? product = freezed,}) {
  return _then(BundleRecipeRow(
productId: null == productId ? _self.productId : productId // ignore: cast_nullable_to_non_nullable
as String,type: freezed == type ? _self.type : type // ignore: cast_nullable_to_non_nullable
as ProductType?,quantity: freezed == quantity ? _self.quantity : quantity // ignore: cast_nullable_to_non_nullable
as num?,product: freezed == product ? _self.product : product // ignore: cast_nullable_to_non_nullable
as BundleRecipeProduct?,
  ));
}
/// Create a copy of BundleRecipeRow
/// with the given fields replaced by the non-null parameter values.
@override
@pragma('vm:prefer-inline')
$BundleRecipeProductCopyWith<$Res>? get product {
    if (_self.product == null) {
    return null;
  }

  return $BundleRecipeProductCopyWith<$Res>(_self.product!, (value) {
    return _then(_self.copyWith(product: value));
  });
}
}


/// Adds pattern-matching-related methods to [BundleRecipeRow].
extension BundleRecipeRowPatterns on BundleRecipeRow {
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

@optionalTypeArgs TResult maybeMap<TResult extends Object?>(TResult Function( _BundleRecipeRow value)?  $default,{required TResult orElse(),}){
final _that = this;
switch (_that) {
case _BundleRecipeRow() when $default != null:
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

@optionalTypeArgs TResult map<TResult extends Object?>(TResult Function( _BundleRecipeRow value)  $default,){
final _that = this;
switch (_that) {
case _BundleRecipeRow():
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

@optionalTypeArgs TResult? mapOrNull<TResult extends Object?>(TResult? Function( _BundleRecipeRow value)?  $default,){
final _that = this;
switch (_that) {
case _BundleRecipeRow() when $default != null:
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

@optionalTypeArgs TResult maybeWhen<TResult extends Object?>(TResult Function(@JsonKey(name: 'product_id')  String productId, @JsonKey(unknownEnumValue: JsonKey.nullForUndefinedEnumValue)  ProductType? type,  num? quantity,  BundleRecipeProduct? product)?  $default,{required TResult orElse(),}) {final _that = this;
switch (_that) {
case _BundleRecipeRow() when $default != null:
return $default(_that.productId,_that.type,_that.quantity,_that.product);case _:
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

@optionalTypeArgs TResult when<TResult extends Object?>(TResult Function(@JsonKey(name: 'product_id')  String productId, @JsonKey(unknownEnumValue: JsonKey.nullForUndefinedEnumValue)  ProductType? type,  num? quantity,  BundleRecipeProduct? product)  $default,) {final _that = this;
switch (_that) {
case _BundleRecipeRow():
return $default(_that.productId,_that.type,_that.quantity,_that.product);case _:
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

@optionalTypeArgs TResult? whenOrNull<TResult extends Object?>(TResult? Function(@JsonKey(name: 'product_id')  String productId, @JsonKey(unknownEnumValue: JsonKey.nullForUndefinedEnumValue)  ProductType? type,  num? quantity,  BundleRecipeProduct? product)?  $default,) {final _that = this;
switch (_that) {
case _BundleRecipeRow() when $default != null:
return $default(_that.productId,_that.type,_that.quantity,_that.product);case _:
  return null;

}
}

}

/// @nodoc

@JsonSerializable(explicitToJson: true)
class _BundleRecipeRow implements BundleRecipeRow {
  const _BundleRecipeRow({@JsonKey(name: 'product_id') required this.productId, @JsonKey(unknownEnumValue: JsonKey.nullForUndefinedEnumValue) this.type, this.quantity, this.product});
  factory _BundleRecipeRow.fromJson(Map<String, dynamic> json) => _$BundleRecipeRowFromJson(json);

@override@JsonKey(name: 'product_id') final  String productId;
@override@JsonKey(unknownEnumValue: JsonKey.nullForUndefinedEnumValue) final  ProductType? type;
/// Recipe quantity per one bundle, in the leaf's unit; absent for a service leaf.
@override final  num? quantity;
@override final  BundleRecipeProduct? product;

/// Create a copy of BundleRecipeRow
/// with the given fields replaced by the non-null parameter values.
@override @JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
_$BundleRecipeRowCopyWith<_BundleRecipeRow> get copyWith => __$BundleRecipeRowCopyWithImpl<_BundleRecipeRow>(this, _$identity);

@override
Map<String, dynamic> toJson() {
  return _$BundleRecipeRowToJson(this, );
}

@override
bool operator ==(Object other) {
    return identical(this, other) || (other.runtimeType == runtimeType&&other is _BundleRecipeRow&&(identical(other.productId, productId) || other.productId == productId)&&(identical(other.type, type) || other.type == type)&&(identical(other.quantity, quantity) || other.quantity == quantity)&&(identical(other.product, product) || other.product == product));
}

@JsonKey(includeFromJson: false, includeToJson: false)
@override
int get hashCode {
    return Object.hash(runtimeType,productId,type,quantity,product);
}

@override
String toString() {
    return 'BundleRecipeRow(productId: $productId, type: $type, quantity: $quantity, product: $product)';
}


}

/// @nodoc
abstract mixin class _$BundleRecipeRowCopyWith<$Res> implements $BundleRecipeRowCopyWith<$Res> {
  factory _$BundleRecipeRowCopyWith(_BundleRecipeRow value, $Res Function(_BundleRecipeRow) _then) = __$BundleRecipeRowCopyWithImpl;
@override @useResult
$Res call({
@JsonKey(name: 'product_id') String productId,@JsonKey(unknownEnumValue: JsonKey.nullForUndefinedEnumValue) ProductType? type, num? quantity, BundleRecipeProduct? product
});


@override $BundleRecipeProductCopyWith<$Res>? get product;

}
/// @nodoc
class __$BundleRecipeRowCopyWithImpl<$Res>
    implements _$BundleRecipeRowCopyWith<$Res> {
  __$BundleRecipeRowCopyWithImpl(this._self, this._then);

  final _BundleRecipeRow _self;
  final $Res Function(_BundleRecipeRow) _then;

/// Create a copy of BundleRecipeRow
/// with the given fields replaced by the non-null parameter values.
@override @pragma('vm:prefer-inline') $Res call({Object? productId = null,Object? type = freezed,Object? quantity = freezed,Object? product = freezed,}) {
  return _then(_BundleRecipeRow(
productId: null == productId ? _self.productId : productId // ignore: cast_nullable_to_non_nullable
as String,type: freezed == type ? _self.type : type // ignore: cast_nullable_to_non_nullable
as ProductType?,quantity: freezed == quantity ? _self.quantity : quantity // ignore: cast_nullable_to_non_nullable
as num?,product: freezed == product ? _self.product : product // ignore: cast_nullable_to_non_nullable
as BundleRecipeProduct?,
  ));
}

/// Create a copy of BundleRecipeRow
/// with the given fields replaced by the non-null parameter values.
@override
@pragma('vm:prefer-inline')
$BundleRecipeProductCopyWith<$Res>? get product {
    if (_self.product == null) {
    return null;
  }

  return $BundleRecipeProductCopyWith<$Res>(_self.product!, (value) {
    return _then(_self.copyWith(product: value));
  });
}
}


/// @nodoc
mixin _$ProductUnit {

 String? get id;@JsonKey(includeIfNull: false) String? get name;@JsonKey(includeIfNull: false) String? get symbol;@JsonKey(name: 'conversion_ratio') num get conversionRatio;
/// Create a copy of ProductUnit
/// with the given fields replaced by the non-null parameter values.
@JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
$ProductUnitCopyWith<ProductUnit> get copyWith => _$ProductUnitCopyWithImpl<ProductUnit>(this as ProductUnit, _$identity);

  /// Serializes this ProductUnit to a JSON map.
  Map<String, dynamic> toJson();


@override
bool operator ==(Object other) {
  final _this = this as ProductUnit;
  return identical(this, other) || (other.runtimeType == runtimeType&&other is ProductUnit&&(identical(other.id, _this.id) || other.id == _this.id)&&(identical(other.name, _this.name) || other.name == _this.name)&&(identical(other.symbol, _this.symbol) || other.symbol == _this.symbol)&&(identical(other.conversionRatio, _this.conversionRatio) || other.conversionRatio == _this.conversionRatio));
}

@JsonKey(includeFromJson: false, includeToJson: false)
@override
int get hashCode {
  final _this = this as ProductUnit;
  return Object.hash(runtimeType,_this.id,_this.name,_this.symbol,_this.conversionRatio);
}

@override
String toString() {
  final _this = this as ProductUnit;
  return 'ProductUnit(id: ${_this.id}, name: ${_this.name}, symbol: ${_this.symbol}, conversionRatio: ${_this.conversionRatio})';
}


}

/// @nodoc
abstract mixin class $ProductUnitCopyWith<$Res>  {
  factory $ProductUnitCopyWith(ProductUnit value, $Res Function(ProductUnit) _then) = _$ProductUnitCopyWithImpl;
@useResult
$Res call({
 String? id,@JsonKey(includeIfNull: false) String? name,@JsonKey(includeIfNull: false) String? symbol,@JsonKey(name: 'conversion_ratio') num conversionRatio
});




}
/// @nodoc
class _$ProductUnitCopyWithImpl<$Res>
    implements $ProductUnitCopyWith<$Res> {
  _$ProductUnitCopyWithImpl(this._self, this._then);

  final ProductUnit _self;
  final $Res Function(ProductUnit) _then;

/// Create a copy of ProductUnit
/// with the given fields replaced by the non-null parameter values.
@pragma('vm:prefer-inline') @override $Res call({Object? id = freezed,Object? name = freezed,Object? symbol = freezed,Object? conversionRatio = null,}) {
  return _then(ProductUnit(
id: freezed == id ? _self.id : id // ignore: cast_nullable_to_non_nullable
as String?,name: freezed == name ? _self.name : name // ignore: cast_nullable_to_non_nullable
as String?,symbol: freezed == symbol ? _self.symbol : symbol // ignore: cast_nullable_to_non_nullable
as String?,conversionRatio: null == conversionRatio ? _self.conversionRatio : conversionRatio // ignore: cast_nullable_to_non_nullable
as num,
  ));
}

}


/// Adds pattern-matching-related methods to [ProductUnit].
extension ProductUnitPatterns on ProductUnit {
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

@optionalTypeArgs TResult maybeMap<TResult extends Object?>(TResult Function( _ProductUnit value)?  $default,{required TResult orElse(),}){
final _that = this;
switch (_that) {
case _ProductUnit() when $default != null:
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

@optionalTypeArgs TResult map<TResult extends Object?>(TResult Function( _ProductUnit value)  $default,){
final _that = this;
switch (_that) {
case _ProductUnit():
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

@optionalTypeArgs TResult? mapOrNull<TResult extends Object?>(TResult? Function( _ProductUnit value)?  $default,){
final _that = this;
switch (_that) {
case _ProductUnit() when $default != null:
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

@optionalTypeArgs TResult maybeWhen<TResult extends Object?>(TResult Function( String? id, @JsonKey(includeIfNull: false)  String? name, @JsonKey(includeIfNull: false)  String? symbol, @JsonKey(name: 'conversion_ratio')  num conversionRatio)?  $default,{required TResult orElse(),}) {final _that = this;
switch (_that) {
case _ProductUnit() when $default != null:
return $default(_that.id,_that.name,_that.symbol,_that.conversionRatio);case _:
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

@optionalTypeArgs TResult when<TResult extends Object?>(TResult Function( String? id, @JsonKey(includeIfNull: false)  String? name, @JsonKey(includeIfNull: false)  String? symbol, @JsonKey(name: 'conversion_ratio')  num conversionRatio)  $default,) {final _that = this;
switch (_that) {
case _ProductUnit():
return $default(_that.id,_that.name,_that.symbol,_that.conversionRatio);case _:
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

@optionalTypeArgs TResult? whenOrNull<TResult extends Object?>(TResult? Function( String? id, @JsonKey(includeIfNull: false)  String? name, @JsonKey(includeIfNull: false)  String? symbol, @JsonKey(name: 'conversion_ratio')  num conversionRatio)?  $default,) {final _that = this;
switch (_that) {
case _ProductUnit() when $default != null:
return $default(_that.id,_that.name,_that.symbol,_that.conversionRatio);case _:
  return null;

}
}

}

/// @nodoc
@JsonSerializable()

class _ProductUnit implements ProductUnit {
  const _ProductUnit({this.id, @JsonKey(includeIfNull: false) this.name, @JsonKey(includeIfNull: false) this.symbol, @JsonKey(name: 'conversion_ratio') this.conversionRatio = 1});
  factory _ProductUnit.fromJson(Map<String, dynamic> json) => _$ProductUnitFromJson(json);

@override final  String? id;
@override@JsonKey(includeIfNull: false) final  String? name;
@override@JsonKey(includeIfNull: false) final  String? symbol;
@override@JsonKey(name: 'conversion_ratio') final  num conversionRatio;

/// Create a copy of ProductUnit
/// with the given fields replaced by the non-null parameter values.
@override @JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
_$ProductUnitCopyWith<_ProductUnit> get copyWith => __$ProductUnitCopyWithImpl<_ProductUnit>(this, _$identity);

@override
Map<String, dynamic> toJson() {
  return _$ProductUnitToJson(this, );
}

@override
bool operator ==(Object other) {
    return identical(this, other) || (other.runtimeType == runtimeType&&other is _ProductUnit&&(identical(other.id, id) || other.id == id)&&(identical(other.name, name) || other.name == name)&&(identical(other.symbol, symbol) || other.symbol == symbol)&&(identical(other.conversionRatio, conversionRatio) || other.conversionRatio == conversionRatio));
}

@JsonKey(includeFromJson: false, includeToJson: false)
@override
int get hashCode {
    return Object.hash(runtimeType,id,name,symbol,conversionRatio);
}

@override
String toString() {
    return 'ProductUnit(id: $id, name: $name, symbol: $symbol, conversionRatio: $conversionRatio)';
}


}

/// @nodoc
abstract mixin class _$ProductUnitCopyWith<$Res> implements $ProductUnitCopyWith<$Res> {
  factory _$ProductUnitCopyWith(_ProductUnit value, $Res Function(_ProductUnit) _then) = __$ProductUnitCopyWithImpl;
@override @useResult
$Res call({
 String? id,@JsonKey(includeIfNull: false) String? name,@JsonKey(includeIfNull: false) String? symbol,@JsonKey(name: 'conversion_ratio') num conversionRatio
});




}
/// @nodoc
class __$ProductUnitCopyWithImpl<$Res>
    implements _$ProductUnitCopyWith<$Res> {
  __$ProductUnitCopyWithImpl(this._self, this._then);

  final _ProductUnit _self;
  final $Res Function(_ProductUnit) _then;

/// Create a copy of ProductUnit
/// with the given fields replaced by the non-null parameter values.
@override @pragma('vm:prefer-inline') $Res call({Object? id = freezed,Object? name = freezed,Object? symbol = freezed,Object? conversionRatio = null,}) {
  return _then(_ProductUnit(
id: freezed == id ? _self.id : id // ignore: cast_nullable_to_non_nullable
as String?,name: freezed == name ? _self.name : name // ignore: cast_nullable_to_non_nullable
as String?,symbol: freezed == symbol ? _self.symbol : symbol // ignore: cast_nullable_to_non_nullable
as String?,conversionRatio: null == conversionRatio ? _self.conversionRatio : conversionRatio // ignore: cast_nullable_to_non_nullable
as num,
  ));
}


}


/// @nodoc
mixin _$ProductOtherUnit {

@JsonKey(name: 'unit_id') String get unitId;/// How many of the product's own unit one of this unit holds.
 num get quantity;/// Null: the price follows the product's own price times [quantity].
@JsonKey(name: 'sell_price') num? get sellPrice; int get sort;@JsonKey(includeIfNull: false) ProductUnit? get unit;
/// Create a copy of ProductOtherUnit
/// with the given fields replaced by the non-null parameter values.
@JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
$ProductOtherUnitCopyWith<ProductOtherUnit> get copyWith => _$ProductOtherUnitCopyWithImpl<ProductOtherUnit>(this as ProductOtherUnit, _$identity);

  /// Serializes this ProductOtherUnit to a JSON map.
  Map<String, dynamic> toJson();


@override
bool operator ==(Object other) {
  final _this = this as ProductOtherUnit;
  return identical(this, other) || (other.runtimeType == runtimeType&&other is ProductOtherUnit&&(identical(other.unitId, _this.unitId) || other.unitId == _this.unitId)&&(identical(other.quantity, _this.quantity) || other.quantity == _this.quantity)&&(identical(other.sellPrice, _this.sellPrice) || other.sellPrice == _this.sellPrice)&&(identical(other.sort, _this.sort) || other.sort == _this.sort)&&(identical(other.unit, _this.unit) || other.unit == _this.unit));
}

@JsonKey(includeFromJson: false, includeToJson: false)
@override
int get hashCode {
  final _this = this as ProductOtherUnit;
  return Object.hash(runtimeType,_this.unitId,_this.quantity,_this.sellPrice,_this.sort,_this.unit);
}

@override
String toString() {
  final _this = this as ProductOtherUnit;
  return 'ProductOtherUnit(unitId: ${_this.unitId}, quantity: ${_this.quantity}, sellPrice: ${_this.sellPrice}, sort: ${_this.sort}, unit: ${_this.unit})';
}


}

/// @nodoc
abstract mixin class $ProductOtherUnitCopyWith<$Res>  {
  factory $ProductOtherUnitCopyWith(ProductOtherUnit value, $Res Function(ProductOtherUnit) _then) = _$ProductOtherUnitCopyWithImpl;
@useResult
$Res call({
@JsonKey(name: 'unit_id') String unitId, num quantity,@JsonKey(name: 'sell_price') num? sellPrice, int sort,@JsonKey(includeIfNull: false) ProductUnit? unit
});


$ProductUnitCopyWith<$Res>? get unit;

}
/// @nodoc
class _$ProductOtherUnitCopyWithImpl<$Res>
    implements $ProductOtherUnitCopyWith<$Res> {
  _$ProductOtherUnitCopyWithImpl(this._self, this._then);

  final ProductOtherUnit _self;
  final $Res Function(ProductOtherUnit) _then;

/// Create a copy of ProductOtherUnit
/// with the given fields replaced by the non-null parameter values.
@pragma('vm:prefer-inline') @override $Res call({Object? unitId = null,Object? quantity = null,Object? sellPrice = freezed,Object? sort = null,Object? unit = freezed,}) {
  return _then(ProductOtherUnit(
unitId: null == unitId ? _self.unitId : unitId // ignore: cast_nullable_to_non_nullable
as String,quantity: null == quantity ? _self.quantity : quantity // ignore: cast_nullable_to_non_nullable
as num,sellPrice: freezed == sellPrice ? _self.sellPrice : sellPrice // ignore: cast_nullable_to_non_nullable
as num?,sort: null == sort ? _self.sort : sort // ignore: cast_nullable_to_non_nullable
as int,unit: freezed == unit ? _self.unit : unit // ignore: cast_nullable_to_non_nullable
as ProductUnit?,
  ));
}
/// Create a copy of ProductOtherUnit
/// with the given fields replaced by the non-null parameter values.
@override
@pragma('vm:prefer-inline')
$ProductUnitCopyWith<$Res>? get unit {
    if (_self.unit == null) {
    return null;
  }

  return $ProductUnitCopyWith<$Res>(_self.unit!, (value) {
    return _then(_self.copyWith(unit: value));
  });
}
}


/// Adds pattern-matching-related methods to [ProductOtherUnit].
extension ProductOtherUnitPatterns on ProductOtherUnit {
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

@optionalTypeArgs TResult maybeMap<TResult extends Object?>(TResult Function( _ProductOtherUnit value)?  $default,{required TResult orElse(),}){
final _that = this;
switch (_that) {
case _ProductOtherUnit() when $default != null:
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

@optionalTypeArgs TResult map<TResult extends Object?>(TResult Function( _ProductOtherUnit value)  $default,){
final _that = this;
switch (_that) {
case _ProductOtherUnit():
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

@optionalTypeArgs TResult? mapOrNull<TResult extends Object?>(TResult? Function( _ProductOtherUnit value)?  $default,){
final _that = this;
switch (_that) {
case _ProductOtherUnit() when $default != null:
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

@optionalTypeArgs TResult maybeWhen<TResult extends Object?>(TResult Function(@JsonKey(name: 'unit_id')  String unitId,  num quantity, @JsonKey(name: 'sell_price')  num? sellPrice,  int sort, @JsonKey(includeIfNull: false)  ProductUnit? unit)?  $default,{required TResult orElse(),}) {final _that = this;
switch (_that) {
case _ProductOtherUnit() when $default != null:
return $default(_that.unitId,_that.quantity,_that.sellPrice,_that.sort,_that.unit);case _:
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

@optionalTypeArgs TResult when<TResult extends Object?>(TResult Function(@JsonKey(name: 'unit_id')  String unitId,  num quantity, @JsonKey(name: 'sell_price')  num? sellPrice,  int sort, @JsonKey(includeIfNull: false)  ProductUnit? unit)  $default,) {final _that = this;
switch (_that) {
case _ProductOtherUnit():
return $default(_that.unitId,_that.quantity,_that.sellPrice,_that.sort,_that.unit);case _:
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

@optionalTypeArgs TResult? whenOrNull<TResult extends Object?>(TResult? Function(@JsonKey(name: 'unit_id')  String unitId,  num quantity, @JsonKey(name: 'sell_price')  num? sellPrice,  int sort, @JsonKey(includeIfNull: false)  ProductUnit? unit)?  $default,) {final _that = this;
switch (_that) {
case _ProductOtherUnit() when $default != null:
return $default(_that.unitId,_that.quantity,_that.sellPrice,_that.sort,_that.unit);case _:
  return null;

}
}

}

/// @nodoc

@JsonSerializable(explicitToJson: true)
class _ProductOtherUnit implements ProductOtherUnit {
  const _ProductOtherUnit({@JsonKey(name: 'unit_id') required this.unitId, this.quantity = 0, @JsonKey(name: 'sell_price') this.sellPrice, this.sort = 0, @JsonKey(includeIfNull: false) this.unit});
  factory _ProductOtherUnit.fromJson(Map<String, dynamic> json) => _$ProductOtherUnitFromJson(json);

@override@JsonKey(name: 'unit_id') final  String unitId;
/// How many of the product's own unit one of this unit holds.
@override@JsonKey() final  num quantity;
/// Null: the price follows the product's own price times [quantity].
@override@JsonKey(name: 'sell_price') final  num? sellPrice;
@override@JsonKey() final  int sort;
@override@JsonKey(includeIfNull: false) final  ProductUnit? unit;

/// Create a copy of ProductOtherUnit
/// with the given fields replaced by the non-null parameter values.
@override @JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
_$ProductOtherUnitCopyWith<_ProductOtherUnit> get copyWith => __$ProductOtherUnitCopyWithImpl<_ProductOtherUnit>(this, _$identity);

@override
Map<String, dynamic> toJson() {
  return _$ProductOtherUnitToJson(this, );
}

@override
bool operator ==(Object other) {
    return identical(this, other) || (other.runtimeType == runtimeType&&other is _ProductOtherUnit&&(identical(other.unitId, unitId) || other.unitId == unitId)&&(identical(other.quantity, quantity) || other.quantity == quantity)&&(identical(other.sellPrice, sellPrice) || other.sellPrice == sellPrice)&&(identical(other.sort, sort) || other.sort == sort)&&(identical(other.unit, unit) || other.unit == unit));
}

@JsonKey(includeFromJson: false, includeToJson: false)
@override
int get hashCode {
    return Object.hash(runtimeType,unitId,quantity,sellPrice,sort,unit);
}

@override
String toString() {
    return 'ProductOtherUnit(unitId: $unitId, quantity: $quantity, sellPrice: $sellPrice, sort: $sort, unit: $unit)';
}


}

/// @nodoc
abstract mixin class _$ProductOtherUnitCopyWith<$Res> implements $ProductOtherUnitCopyWith<$Res> {
  factory _$ProductOtherUnitCopyWith(_ProductOtherUnit value, $Res Function(_ProductOtherUnit) _then) = __$ProductOtherUnitCopyWithImpl;
@override @useResult
$Res call({
@JsonKey(name: 'unit_id') String unitId, num quantity,@JsonKey(name: 'sell_price') num? sellPrice, int sort,@JsonKey(includeIfNull: false) ProductUnit? unit
});


@override $ProductUnitCopyWith<$Res>? get unit;

}
/// @nodoc
class __$ProductOtherUnitCopyWithImpl<$Res>
    implements _$ProductOtherUnitCopyWith<$Res> {
  __$ProductOtherUnitCopyWithImpl(this._self, this._then);

  final _ProductOtherUnit _self;
  final $Res Function(_ProductOtherUnit) _then;

/// Create a copy of ProductOtherUnit
/// with the given fields replaced by the non-null parameter values.
@override @pragma('vm:prefer-inline') $Res call({Object? unitId = null,Object? quantity = null,Object? sellPrice = freezed,Object? sort = null,Object? unit = freezed,}) {
  return _then(_ProductOtherUnit(
unitId: null == unitId ? _self.unitId : unitId // ignore: cast_nullable_to_non_nullable
as String,quantity: null == quantity ? _self.quantity : quantity // ignore: cast_nullable_to_non_nullable
as num,sellPrice: freezed == sellPrice ? _self.sellPrice : sellPrice // ignore: cast_nullable_to_non_nullable
as num?,sort: null == sort ? _self.sort : sort // ignore: cast_nullable_to_non_nullable
as int,unit: freezed == unit ? _self.unit : unit // ignore: cast_nullable_to_non_nullable
as ProductUnit?,
  ));
}

/// Create a copy of ProductOtherUnit
/// with the given fields replaced by the non-null parameter values.
@override
@pragma('vm:prefer-inline')
$ProductUnitCopyWith<$Res>? get unit {
    if (_self.unit == null) {
    return null;
  }

  return $ProductUnitCopyWith<$Res>(_self.unit!, (value) {
    return _then(_self.copyWith(unit: value));
  });
}
}


/// @nodoc
mixin _$ProductBarcode {

@JsonKey(name: 'unit_id') String get unitId; String get barcode;
/// Create a copy of ProductBarcode
/// with the given fields replaced by the non-null parameter values.
@JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
$ProductBarcodeCopyWith<ProductBarcode> get copyWith => _$ProductBarcodeCopyWithImpl<ProductBarcode>(this as ProductBarcode, _$identity);

  /// Serializes this ProductBarcode to a JSON map.
  Map<String, dynamic> toJson();


@override
bool operator ==(Object other) {
  final _this = this as ProductBarcode;
  return identical(this, other) || (other.runtimeType == runtimeType&&other is ProductBarcode&&(identical(other.unitId, _this.unitId) || other.unitId == _this.unitId)&&(identical(other.barcode, _this.barcode) || other.barcode == _this.barcode));
}

@JsonKey(includeFromJson: false, includeToJson: false)
@override
int get hashCode {
  final _this = this as ProductBarcode;
  return Object.hash(runtimeType,_this.unitId,_this.barcode);
}

@override
String toString() {
  final _this = this as ProductBarcode;
  return 'ProductBarcode(unitId: ${_this.unitId}, barcode: ${_this.barcode})';
}


}

/// @nodoc
abstract mixin class $ProductBarcodeCopyWith<$Res>  {
  factory $ProductBarcodeCopyWith(ProductBarcode value, $Res Function(ProductBarcode) _then) = _$ProductBarcodeCopyWithImpl;
@useResult
$Res call({
@JsonKey(name: 'unit_id') String unitId, String barcode
});




}
/// @nodoc
class _$ProductBarcodeCopyWithImpl<$Res>
    implements $ProductBarcodeCopyWith<$Res> {
  _$ProductBarcodeCopyWithImpl(this._self, this._then);

  final ProductBarcode _self;
  final $Res Function(ProductBarcode) _then;

/// Create a copy of ProductBarcode
/// with the given fields replaced by the non-null parameter values.
@pragma('vm:prefer-inline') @override $Res call({Object? unitId = null,Object? barcode = null,}) {
  return _then(ProductBarcode(
unitId: null == unitId ? _self.unitId : unitId // ignore: cast_nullable_to_non_nullable
as String,barcode: null == barcode ? _self.barcode : barcode // ignore: cast_nullable_to_non_nullable
as String,
  ));
}

}


/// Adds pattern-matching-related methods to [ProductBarcode].
extension ProductBarcodePatterns on ProductBarcode {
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

@optionalTypeArgs TResult maybeMap<TResult extends Object?>(TResult Function( _ProductBarcode value)?  $default,{required TResult orElse(),}){
final _that = this;
switch (_that) {
case _ProductBarcode() when $default != null:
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

@optionalTypeArgs TResult map<TResult extends Object?>(TResult Function( _ProductBarcode value)  $default,){
final _that = this;
switch (_that) {
case _ProductBarcode():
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

@optionalTypeArgs TResult? mapOrNull<TResult extends Object?>(TResult? Function( _ProductBarcode value)?  $default,){
final _that = this;
switch (_that) {
case _ProductBarcode() when $default != null:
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

@optionalTypeArgs TResult maybeWhen<TResult extends Object?>(TResult Function(@JsonKey(name: 'unit_id')  String unitId,  String barcode)?  $default,{required TResult orElse(),}) {final _that = this;
switch (_that) {
case _ProductBarcode() when $default != null:
return $default(_that.unitId,_that.barcode);case _:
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

@optionalTypeArgs TResult when<TResult extends Object?>(TResult Function(@JsonKey(name: 'unit_id')  String unitId,  String barcode)  $default,) {final _that = this;
switch (_that) {
case _ProductBarcode():
return $default(_that.unitId,_that.barcode);case _:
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

@optionalTypeArgs TResult? whenOrNull<TResult extends Object?>(TResult? Function(@JsonKey(name: 'unit_id')  String unitId,  String barcode)?  $default,) {final _that = this;
switch (_that) {
case _ProductBarcode() when $default != null:
return $default(_that.unitId,_that.barcode);case _:
  return null;

}
}

}

/// @nodoc
@JsonSerializable()

class _ProductBarcode implements ProductBarcode {
  const _ProductBarcode({@JsonKey(name: 'unit_id') required this.unitId, required this.barcode});
  factory _ProductBarcode.fromJson(Map<String, dynamic> json) => _$ProductBarcodeFromJson(json);

@override@JsonKey(name: 'unit_id') final  String unitId;
@override final  String barcode;

/// Create a copy of ProductBarcode
/// with the given fields replaced by the non-null parameter values.
@override @JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
_$ProductBarcodeCopyWith<_ProductBarcode> get copyWith => __$ProductBarcodeCopyWithImpl<_ProductBarcode>(this, _$identity);

@override
Map<String, dynamic> toJson() {
  return _$ProductBarcodeToJson(this, );
}

@override
bool operator ==(Object other) {
    return identical(this, other) || (other.runtimeType == runtimeType&&other is _ProductBarcode&&(identical(other.unitId, unitId) || other.unitId == unitId)&&(identical(other.barcode, barcode) || other.barcode == barcode));
}

@JsonKey(includeFromJson: false, includeToJson: false)
@override
int get hashCode {
    return Object.hash(runtimeType,unitId,barcode);
}

@override
String toString() {
    return 'ProductBarcode(unitId: $unitId, barcode: $barcode)';
}


}

/// @nodoc
abstract mixin class _$ProductBarcodeCopyWith<$Res> implements $ProductBarcodeCopyWith<$Res> {
  factory _$ProductBarcodeCopyWith(_ProductBarcode value, $Res Function(_ProductBarcode) _then) = __$ProductBarcodeCopyWithImpl;
@override @useResult
$Res call({
@JsonKey(name: 'unit_id') String unitId, String barcode
});




}
/// @nodoc
class __$ProductBarcodeCopyWithImpl<$Res>
    implements _$ProductBarcodeCopyWith<$Res> {
  __$ProductBarcodeCopyWithImpl(this._self, this._then);

  final _ProductBarcode _self;
  final $Res Function(_ProductBarcode) _then;

/// Create a copy of ProductBarcode
/// with the given fields replaced by the non-null parameter values.
@override @pragma('vm:prefer-inline') $Res call({Object? unitId = null,Object? barcode = null,}) {
  return _then(_ProductBarcode(
unitId: null == unitId ? _self.unitId : unitId // ignore: cast_nullable_to_non_nullable
as String,barcode: null == barcode ? _self.barcode : barcode // ignore: cast_nullable_to_non_nullable
as String,
  ));
}


}


/// @nodoc
mixin _$ProductCodeMatch {

/// Shaped like a row of the product list. It can be inactive or not for sale.
 Product get product;@JsonKey(name: 'unit_id') String get unitId;/// How many of the product's own unit one [unitId] holds.
@JsonKey(name: 'unit_factor') num get unitFactor;/// The barcode as stored; null when the code is the product's SKU.
 String? get barcode;
/// Create a copy of ProductCodeMatch
/// with the given fields replaced by the non-null parameter values.
@JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
$ProductCodeMatchCopyWith<ProductCodeMatch> get copyWith => _$ProductCodeMatchCopyWithImpl<ProductCodeMatch>(this as ProductCodeMatch, _$identity);

  /// Serializes this ProductCodeMatch to a JSON map.
  Map<String, dynamic> toJson();


@override
bool operator ==(Object other) {
  final _this = this as ProductCodeMatch;
  return identical(this, other) || (other.runtimeType == runtimeType&&other is ProductCodeMatch&&(identical(other.product, _this.product) || other.product == _this.product)&&(identical(other.unitId, _this.unitId) || other.unitId == _this.unitId)&&(identical(other.unitFactor, _this.unitFactor) || other.unitFactor == _this.unitFactor)&&(identical(other.barcode, _this.barcode) || other.barcode == _this.barcode));
}

@JsonKey(includeFromJson: false, includeToJson: false)
@override
int get hashCode {
  final _this = this as ProductCodeMatch;
  return Object.hash(runtimeType,_this.product,_this.unitId,_this.unitFactor,_this.barcode);
}

@override
String toString() {
  final _this = this as ProductCodeMatch;
  return 'ProductCodeMatch(product: ${_this.product}, unitId: ${_this.unitId}, unitFactor: ${_this.unitFactor}, barcode: ${_this.barcode})';
}


}

/// @nodoc
abstract mixin class $ProductCodeMatchCopyWith<$Res>  {
  factory $ProductCodeMatchCopyWith(ProductCodeMatch value, $Res Function(ProductCodeMatch) _then) = _$ProductCodeMatchCopyWithImpl;
@useResult
$Res call({
 Product product,@JsonKey(name: 'unit_id') String unitId,@JsonKey(name: 'unit_factor') num unitFactor, String? barcode
});


$ProductCopyWith<$Res> get product;

}
/// @nodoc
class _$ProductCodeMatchCopyWithImpl<$Res>
    implements $ProductCodeMatchCopyWith<$Res> {
  _$ProductCodeMatchCopyWithImpl(this._self, this._then);

  final ProductCodeMatch _self;
  final $Res Function(ProductCodeMatch) _then;

/// Create a copy of ProductCodeMatch
/// with the given fields replaced by the non-null parameter values.
@pragma('vm:prefer-inline') @override $Res call({Object? product = null,Object? unitId = null,Object? unitFactor = null,Object? barcode = freezed,}) {
  return _then(ProductCodeMatch(
product: null == product ? _self.product : product // ignore: cast_nullable_to_non_nullable
as Product,unitId: null == unitId ? _self.unitId : unitId // ignore: cast_nullable_to_non_nullable
as String,unitFactor: null == unitFactor ? _self.unitFactor : unitFactor // ignore: cast_nullable_to_non_nullable
as num,barcode: freezed == barcode ? _self.barcode : barcode // ignore: cast_nullable_to_non_nullable
as String?,
  ));
}
/// Create a copy of ProductCodeMatch
/// with the given fields replaced by the non-null parameter values.
@override
@pragma('vm:prefer-inline')
$ProductCopyWith<$Res> get product {
  
  return $ProductCopyWith<$Res>(_self.product, (value) {
    return _then(_self.copyWith(product: value));
  });
}
}


/// Adds pattern-matching-related methods to [ProductCodeMatch].
extension ProductCodeMatchPatterns on ProductCodeMatch {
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

@optionalTypeArgs TResult maybeMap<TResult extends Object?>(TResult Function( _ProductCodeMatch value)?  $default,{required TResult orElse(),}){
final _that = this;
switch (_that) {
case _ProductCodeMatch() when $default != null:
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

@optionalTypeArgs TResult map<TResult extends Object?>(TResult Function( _ProductCodeMatch value)  $default,){
final _that = this;
switch (_that) {
case _ProductCodeMatch():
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

@optionalTypeArgs TResult? mapOrNull<TResult extends Object?>(TResult? Function( _ProductCodeMatch value)?  $default,){
final _that = this;
switch (_that) {
case _ProductCodeMatch() when $default != null:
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

@optionalTypeArgs TResult maybeWhen<TResult extends Object?>(TResult Function( Product product, @JsonKey(name: 'unit_id')  String unitId, @JsonKey(name: 'unit_factor')  num unitFactor,  String? barcode)?  $default,{required TResult orElse(),}) {final _that = this;
switch (_that) {
case _ProductCodeMatch() when $default != null:
return $default(_that.product,_that.unitId,_that.unitFactor,_that.barcode);case _:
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

@optionalTypeArgs TResult when<TResult extends Object?>(TResult Function( Product product, @JsonKey(name: 'unit_id')  String unitId, @JsonKey(name: 'unit_factor')  num unitFactor,  String? barcode)  $default,) {final _that = this;
switch (_that) {
case _ProductCodeMatch():
return $default(_that.product,_that.unitId,_that.unitFactor,_that.barcode);case _:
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

@optionalTypeArgs TResult? whenOrNull<TResult extends Object?>(TResult? Function( Product product, @JsonKey(name: 'unit_id')  String unitId, @JsonKey(name: 'unit_factor')  num unitFactor,  String? barcode)?  $default,) {final _that = this;
switch (_that) {
case _ProductCodeMatch() when $default != null:
return $default(_that.product,_that.unitId,_that.unitFactor,_that.barcode);case _:
  return null;

}
}

}

/// @nodoc
@JsonSerializable()

class _ProductCodeMatch implements ProductCodeMatch {
  const _ProductCodeMatch({required this.product, @JsonKey(name: 'unit_id') required this.unitId, @JsonKey(name: 'unit_factor') required this.unitFactor, this.barcode});
  factory _ProductCodeMatch.fromJson(Map<String, dynamic> json) => _$ProductCodeMatchFromJson(json);

/// Shaped like a row of the product list. It can be inactive or not for sale.
@override final  Product product;
@override@JsonKey(name: 'unit_id') final  String unitId;
/// How many of the product's own unit one [unitId] holds.
@override@JsonKey(name: 'unit_factor') final  num unitFactor;
/// The barcode as stored; null when the code is the product's SKU.
@override final  String? barcode;

/// Create a copy of ProductCodeMatch
/// with the given fields replaced by the non-null parameter values.
@override @JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
_$ProductCodeMatchCopyWith<_ProductCodeMatch> get copyWith => __$ProductCodeMatchCopyWithImpl<_ProductCodeMatch>(this, _$identity);

@override
Map<String, dynamic> toJson() {
  return _$ProductCodeMatchToJson(this, );
}

@override
bool operator ==(Object other) {
    return identical(this, other) || (other.runtimeType == runtimeType&&other is _ProductCodeMatch&&(identical(other.product, product) || other.product == product)&&(identical(other.unitId, unitId) || other.unitId == unitId)&&(identical(other.unitFactor, unitFactor) || other.unitFactor == unitFactor)&&(identical(other.barcode, barcode) || other.barcode == barcode));
}

@JsonKey(includeFromJson: false, includeToJson: false)
@override
int get hashCode {
    return Object.hash(runtimeType,product,unitId,unitFactor,barcode);
}

@override
String toString() {
    return 'ProductCodeMatch(product: $product, unitId: $unitId, unitFactor: $unitFactor, barcode: $barcode)';
}


}

/// @nodoc
abstract mixin class _$ProductCodeMatchCopyWith<$Res> implements $ProductCodeMatchCopyWith<$Res> {
  factory _$ProductCodeMatchCopyWith(_ProductCodeMatch value, $Res Function(_ProductCodeMatch) _then) = __$ProductCodeMatchCopyWithImpl;
@override @useResult
$Res call({
 Product product,@JsonKey(name: 'unit_id') String unitId,@JsonKey(name: 'unit_factor') num unitFactor, String? barcode
});


@override $ProductCopyWith<$Res> get product;

}
/// @nodoc
class __$ProductCodeMatchCopyWithImpl<$Res>
    implements _$ProductCodeMatchCopyWith<$Res> {
  __$ProductCodeMatchCopyWithImpl(this._self, this._then);

  final _ProductCodeMatch _self;
  final $Res Function(_ProductCodeMatch) _then;

/// Create a copy of ProductCodeMatch
/// with the given fields replaced by the non-null parameter values.
@override @pragma('vm:prefer-inline') $Res call({Object? product = null,Object? unitId = null,Object? unitFactor = null,Object? barcode = freezed,}) {
  return _then(_ProductCodeMatch(
product: null == product ? _self.product : product // ignore: cast_nullable_to_non_nullable
as Product,unitId: null == unitId ? _self.unitId : unitId // ignore: cast_nullable_to_non_nullable
as String,unitFactor: null == unitFactor ? _self.unitFactor : unitFactor // ignore: cast_nullable_to_non_nullable
as num,barcode: freezed == barcode ? _self.barcode : barcode // ignore: cast_nullable_to_non_nullable
as String?,
  ));
}

/// Create a copy of ProductCodeMatch
/// with the given fields replaced by the non-null parameter values.
@override
@pragma('vm:prefer-inline')
$ProductCopyWith<$Res> get product {
  
  return $ProductCopyWith<$Res>(_self.product, (value) {
    return _then(_self.copyWith(product: value));
  });
}
}


/// @nodoc
mixin _$Product {

 String get id; String get name; String? get sku; String? get barcode;@JsonKey(name: 'unit_id') String get unitId;/// Nullable because the source's only read site treats it as possibly absent: the
/// checkout payload writes `l.product.sell_price ?? 0`
/// (`apps/web/src/pages/pos/pos-cart-page.tsx`). The TypeScript type declares it
/// non-optional, so that `?? 0` is the observed contract and it wins.
@JsonKey(name: 'sell_price') num? get sellPrice;/// What kind of thing this is. Drives the stock badge and whether it can run out.
/// A type this build does not know reads as `null`, matching
/// [ProductType.tryParse]: a newer catalogue must not crash the till.
@JsonKey(unknownEnumValue: JsonKey.nullForUndefinedEnumValue) ProductType? get type;/// The product's own category, which may be nested one level. `topLevelCategory`
/// rolls a sub-category up to its parent for kitchen/bar tickets.
 Category? get category;/// The catalogue photo, as a file reference: the tile renders it only when
/// [FileRef.renderableUrl] is non-null, and falls back to an icon otherwise.
@JsonKey(name: 'image') FileRef? get image;/// The tax selected on the product. The tax id is posted on checkout; [tax]
/// supplies its rate while a sale is priced on-device.
@JsonKey(name: 'tax_id') String? get taxId; ProductTax? get tax;/// Null on rows that predate the field, which the till reads as active
/// (`p.is_active !== false`).
@JsonKey(name: 'is_active') bool? get isActive;/// What promotions target (`plan/promo-diskon/README.md`): the category and brand ids,
/// read as they come rather than from [category], which a slim payload may leave out.
@JsonKey(name: 'category_id') String? get categoryId;@JsonKey(name: 'merek_id') String? get merekId;/// Quantity-tier prices of a price adjustment apply to this product.
@JsonKey(name: 'wholesale_enabled') bool get wholesaleEnabled;/// The starting discount of this product, as a canonical formula such as "10+5".
@JsonKey(name: 'default_discount_formula') String? get defaultDiscountFormula;/// The product's unit, for how many base units one sold unit holds.
 ProductUnit? get unit;/// Whether the product carries numbers (IMEI or production lot) and which kind; null when
/// it carries none. A tracking this build does not know reads as null too.
@JsonKey(name: 'serial_tracking', unknownEnumValue: JsonKey.nullForUndefinedEnumValue) SerialTracking? get serialTracking;/// A lot of this product carries an expiry date.
@JsonKey(name: 'serial_use_expiry') bool get serialUseExpiry;/// The recipe of a BUNDLE, flattened to its leaves. Only `GET /products/:id` sends it, and
/// only for bundles; the list endpoint never does. Null when absent.
@JsonKey(name: 'bundle_components') List<BundleRecipeRow>? get bundleComponents;/// The variant group this product is a variant of, and its value for each kind of the group in
/// the order of the group's options. Null on any other product.
///
/// These four are left out of the JSON when null, so a held basket and the offline copy of a
/// shop without variants are written as they were before variants.
@JsonKey(name: 'variant_group_id', includeIfNull: false) String? get variantGroupId;@JsonKey(name: 'variant_values', includeIfNull: false) List<String>? get variantValues;/// The group itself: on the detail read, and on a row of the list that stands for the group
/// (`collapse_variants`).
@JsonKey(name: 'variant_group', includeIfNull: false) VariantGroupRef? get variantGroup;/// Only on such a row: every variant of the group on offer, itself included, in order.
/// `pos_variant.dart` in `pn_pos` reads them.
@JsonKey(includeIfNull: false) List<Product>? get variants;/// The place of a variant in its group.
@JsonKey(name: 'variant_sort', includeIfNull: false) int? get variantSort;/// False on a product kept only to be bought or used up. Null on rows that predate the
/// field, which sell.
@JsonKey(name: 'is_sellable', includeIfNull: false) bool? get isSellable;/// The other units the product is sold in. Null when it only has [unitId].
@JsonKey(includeIfNull: false) List<ProductOtherUnit>? get units;/// The barcodes of every unit, in order. Null when there is none, and on a copy kept from
/// before units, whose only barcode is [barcode].
@JsonKey(includeIfNull: false) List<ProductBarcode>? get barcodes;
/// Create a copy of Product
/// with the given fields replaced by the non-null parameter values.
@JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
$ProductCopyWith<Product> get copyWith => _$ProductCopyWithImpl<Product>(this as Product, _$identity);

  /// Serializes this Product to a JSON map.
  Map<String, dynamic> toJson();


@override
bool operator ==(Object other) {
  final _this = this as Product;
  return identical(this, other) || (other.runtimeType == runtimeType&&other is Product&&(identical(other.id, _this.id) || other.id == _this.id)&&(identical(other.name, _this.name) || other.name == _this.name)&&(identical(other.sku, _this.sku) || other.sku == _this.sku)&&(identical(other.barcode, _this.barcode) || other.barcode == _this.barcode)&&(identical(other.unitId, _this.unitId) || other.unitId == _this.unitId)&&(identical(other.sellPrice, _this.sellPrice) || other.sellPrice == _this.sellPrice)&&(identical(other.type, _this.type) || other.type == _this.type)&&(identical(other.category, _this.category) || other.category == _this.category)&&(identical(other.image, _this.image) || other.image == _this.image)&&(identical(other.taxId, _this.taxId) || other.taxId == _this.taxId)&&(identical(other.tax, _this.tax) || other.tax == _this.tax)&&(identical(other.isActive, _this.isActive) || other.isActive == _this.isActive)&&(identical(other.categoryId, _this.categoryId) || other.categoryId == _this.categoryId)&&(identical(other.merekId, _this.merekId) || other.merekId == _this.merekId)&&(identical(other.wholesaleEnabled, _this.wholesaleEnabled) || other.wholesaleEnabled == _this.wholesaleEnabled)&&(identical(other.defaultDiscountFormula, _this.defaultDiscountFormula) || other.defaultDiscountFormula == _this.defaultDiscountFormula)&&(identical(other.unit, _this.unit) || other.unit == _this.unit)&&(identical(other.serialTracking, _this.serialTracking) || other.serialTracking == _this.serialTracking)&&(identical(other.serialUseExpiry, _this.serialUseExpiry) || other.serialUseExpiry == _this.serialUseExpiry)&&const DeepCollectionEquality().equals(other.bundleComponents, _this.bundleComponents)&&(identical(other.variantGroupId, _this.variantGroupId) || other.variantGroupId == _this.variantGroupId)&&const DeepCollectionEquality().equals(other.variantValues, _this.variantValues)&&(identical(other.variantGroup, _this.variantGroup) || other.variantGroup == _this.variantGroup)&&const DeepCollectionEquality().equals(other.variants, _this.variants)&&(identical(other.variantSort, _this.variantSort) || other.variantSort == _this.variantSort)&&(identical(other.isSellable, _this.isSellable) || other.isSellable == _this.isSellable)&&const DeepCollectionEquality().equals(other.units, _this.units)&&const DeepCollectionEquality().equals(other.barcodes, _this.barcodes));
}

@JsonKey(includeFromJson: false, includeToJson: false)
@override
int get hashCode {
  final _this = this as Product;
  return Object.hashAll([runtimeType,_this.id,_this.name,_this.sku,_this.barcode,_this.unitId,_this.sellPrice,_this.type,_this.category,_this.image,_this.taxId,_this.tax,_this.isActive,_this.categoryId,_this.merekId,_this.wholesaleEnabled,_this.defaultDiscountFormula,_this.unit,_this.serialTracking,_this.serialUseExpiry,const DeepCollectionEquality().hash(_this.bundleComponents),_this.variantGroupId,const DeepCollectionEquality().hash(_this.variantValues),_this.variantGroup,const DeepCollectionEquality().hash(_this.variants),_this.variantSort,_this.isSellable,const DeepCollectionEquality().hash(_this.units),const DeepCollectionEquality().hash(_this.barcodes)]);
}

@override
String toString() {
  final _this = this as Product;
  return 'Product(id: ${_this.id}, name: ${_this.name}, sku: ${_this.sku}, barcode: ${_this.barcode}, unitId: ${_this.unitId}, sellPrice: ${_this.sellPrice}, type: ${_this.type}, category: ${_this.category}, image: ${_this.image}, taxId: ${_this.taxId}, tax: ${_this.tax}, isActive: ${_this.isActive}, categoryId: ${_this.categoryId}, merekId: ${_this.merekId}, wholesaleEnabled: ${_this.wholesaleEnabled}, defaultDiscountFormula: ${_this.defaultDiscountFormula}, unit: ${_this.unit}, serialTracking: ${_this.serialTracking}, serialUseExpiry: ${_this.serialUseExpiry}, bundleComponents: ${_this.bundleComponents}, variantGroupId: ${_this.variantGroupId}, variantValues: ${_this.variantValues}, variantGroup: ${_this.variantGroup}, variants: ${_this.variants}, variantSort: ${_this.variantSort}, isSellable: ${_this.isSellable}, units: ${_this.units}, barcodes: ${_this.barcodes})';
}


}

/// @nodoc
abstract mixin class $ProductCopyWith<$Res>  {
  factory $ProductCopyWith(Product value, $Res Function(Product) _then) = _$ProductCopyWithImpl;
@useResult
$Res call({
 String id, String name, String? sku, String? barcode,@JsonKey(name: 'unit_id') String unitId,@JsonKey(name: 'sell_price') num? sellPrice,@JsonKey(unknownEnumValue: JsonKey.nullForUndefinedEnumValue) ProductType? type, Category? category,@JsonKey(name: 'image') FileRef? image,@JsonKey(name: 'tax_id') String? taxId, ProductTax? tax,@JsonKey(name: 'is_active') bool? isActive,@JsonKey(name: 'category_id') String? categoryId,@JsonKey(name: 'merek_id') String? merekId,@JsonKey(name: 'wholesale_enabled') bool wholesaleEnabled,@JsonKey(name: 'default_discount_formula') String? defaultDiscountFormula, ProductUnit? unit,@JsonKey(name: 'serial_tracking', unknownEnumValue: JsonKey.nullForUndefinedEnumValue) SerialTracking? serialTracking,@JsonKey(name: 'serial_use_expiry') bool serialUseExpiry,@JsonKey(name: 'bundle_components') List<BundleRecipeRow>? bundleComponents,@JsonKey(name: 'variant_group_id', includeIfNull: false) String? variantGroupId,@JsonKey(name: 'variant_values', includeIfNull: false) List<String>? variantValues,@JsonKey(name: 'variant_group', includeIfNull: false) VariantGroupRef? variantGroup,@JsonKey(includeIfNull: false) List<Product>? variants,@JsonKey(name: 'variant_sort', includeIfNull: false) int? variantSort,@JsonKey(name: 'is_sellable', includeIfNull: false) bool? isSellable,@JsonKey(includeIfNull: false) List<ProductOtherUnit>? units,@JsonKey(includeIfNull: false) List<ProductBarcode>? barcodes
});


$CategoryCopyWith<$Res>? get category;$FileRefCopyWith<$Res>? get image;$ProductTaxCopyWith<$Res>? get tax;$ProductUnitCopyWith<$Res>? get unit;$VariantGroupRefCopyWith<$Res>? get variantGroup;

}
/// @nodoc
class _$ProductCopyWithImpl<$Res>
    implements $ProductCopyWith<$Res> {
  _$ProductCopyWithImpl(this._self, this._then);

  final Product _self;
  final $Res Function(Product) _then;

/// Create a copy of Product
/// with the given fields replaced by the non-null parameter values.
@pragma('vm:prefer-inline') @override $Res call({Object? id = null,Object? name = null,Object? sku = freezed,Object? barcode = freezed,Object? unitId = null,Object? sellPrice = freezed,Object? type = freezed,Object? category = freezed,Object? image = freezed,Object? taxId = freezed,Object? tax = freezed,Object? isActive = freezed,Object? categoryId = freezed,Object? merekId = freezed,Object? wholesaleEnabled = null,Object? defaultDiscountFormula = freezed,Object? unit = freezed,Object? serialTracking = freezed,Object? serialUseExpiry = null,Object? bundleComponents = freezed,Object? variantGroupId = freezed,Object? variantValues = freezed,Object? variantGroup = freezed,Object? variants = freezed,Object? variantSort = freezed,Object? isSellable = freezed,Object? units = freezed,Object? barcodes = freezed,}) {
  return _then(Product(
id: null == id ? _self.id : id // ignore: cast_nullable_to_non_nullable
as String,name: null == name ? _self.name : name // ignore: cast_nullable_to_non_nullable
as String,sku: freezed == sku ? _self.sku : sku // ignore: cast_nullable_to_non_nullable
as String?,barcode: freezed == barcode ? _self.barcode : barcode // ignore: cast_nullable_to_non_nullable
as String?,unitId: null == unitId ? _self.unitId : unitId // ignore: cast_nullable_to_non_nullable
as String,sellPrice: freezed == sellPrice ? _self.sellPrice : sellPrice // ignore: cast_nullable_to_non_nullable
as num?,type: freezed == type ? _self.type : type // ignore: cast_nullable_to_non_nullable
as ProductType?,category: freezed == category ? _self.category : category // ignore: cast_nullable_to_non_nullable
as Category?,image: freezed == image ? _self.image : image // ignore: cast_nullable_to_non_nullable
as FileRef?,taxId: freezed == taxId ? _self.taxId : taxId // ignore: cast_nullable_to_non_nullable
as String?,tax: freezed == tax ? _self.tax : tax // ignore: cast_nullable_to_non_nullable
as ProductTax?,isActive: freezed == isActive ? _self.isActive : isActive // ignore: cast_nullable_to_non_nullable
as bool?,categoryId: freezed == categoryId ? _self.categoryId : categoryId // ignore: cast_nullable_to_non_nullable
as String?,merekId: freezed == merekId ? _self.merekId : merekId // ignore: cast_nullable_to_non_nullable
as String?,wholesaleEnabled: null == wholesaleEnabled ? _self.wholesaleEnabled : wholesaleEnabled // ignore: cast_nullable_to_non_nullable
as bool,defaultDiscountFormula: freezed == defaultDiscountFormula ? _self.defaultDiscountFormula : defaultDiscountFormula // ignore: cast_nullable_to_non_nullable
as String?,unit: freezed == unit ? _self.unit : unit // ignore: cast_nullable_to_non_nullable
as ProductUnit?,serialTracking: freezed == serialTracking ? _self.serialTracking : serialTracking // ignore: cast_nullable_to_non_nullable
as SerialTracking?,serialUseExpiry: null == serialUseExpiry ? _self.serialUseExpiry : serialUseExpiry // ignore: cast_nullable_to_non_nullable
as bool,bundleComponents: freezed == bundleComponents ? _self.bundleComponents : bundleComponents // ignore: cast_nullable_to_non_nullable
as List<BundleRecipeRow>?,variantGroupId: freezed == variantGroupId ? _self.variantGroupId : variantGroupId // ignore: cast_nullable_to_non_nullable
as String?,variantValues: freezed == variantValues ? _self.variantValues : variantValues // ignore: cast_nullable_to_non_nullable
as List<String>?,variantGroup: freezed == variantGroup ? _self.variantGroup : variantGroup // ignore: cast_nullable_to_non_nullable
as VariantGroupRef?,variants: freezed == variants ? _self.variants : variants // ignore: cast_nullable_to_non_nullable
as List<Product>?,variantSort: freezed == variantSort ? _self.variantSort : variantSort // ignore: cast_nullable_to_non_nullable
as int?,isSellable: freezed == isSellable ? _self.isSellable : isSellable // ignore: cast_nullable_to_non_nullable
as bool?,units: freezed == units ? _self.units : units // ignore: cast_nullable_to_non_nullable
as List<ProductOtherUnit>?,barcodes: freezed == barcodes ? _self.barcodes : barcodes // ignore: cast_nullable_to_non_nullable
as List<ProductBarcode>?,
  ));
}
/// Create a copy of Product
/// with the given fields replaced by the non-null parameter values.
@override
@pragma('vm:prefer-inline')
$CategoryCopyWith<$Res>? get category {
    if (_self.category == null) {
    return null;
  }

  return $CategoryCopyWith<$Res>(_self.category!, (value) {
    return _then(_self.copyWith(category: value));
  });
}/// Create a copy of Product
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
}/// Create a copy of Product
/// with the given fields replaced by the non-null parameter values.
@override
@pragma('vm:prefer-inline')
$ProductTaxCopyWith<$Res>? get tax {
    if (_self.tax == null) {
    return null;
  }

  return $ProductTaxCopyWith<$Res>(_self.tax!, (value) {
    return _then(_self.copyWith(tax: value));
  });
}/// Create a copy of Product
/// with the given fields replaced by the non-null parameter values.
@override
@pragma('vm:prefer-inline')
$ProductUnitCopyWith<$Res>? get unit {
    if (_self.unit == null) {
    return null;
  }

  return $ProductUnitCopyWith<$Res>(_self.unit!, (value) {
    return _then(_self.copyWith(unit: value));
  });
}/// Create a copy of Product
/// with the given fields replaced by the non-null parameter values.
@override
@pragma('vm:prefer-inline')
$VariantGroupRefCopyWith<$Res>? get variantGroup {
    if (_self.variantGroup == null) {
    return null;
  }

  return $VariantGroupRefCopyWith<$Res>(_self.variantGroup!, (value) {
    return _then(_self.copyWith(variantGroup: value));
  });
}
}


/// Adds pattern-matching-related methods to [Product].
extension ProductPatterns on Product {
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

@optionalTypeArgs TResult maybeMap<TResult extends Object?>(TResult Function( _Product value)?  $default,{required TResult orElse(),}){
final _that = this;
switch (_that) {
case _Product() when $default != null:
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

@optionalTypeArgs TResult map<TResult extends Object?>(TResult Function( _Product value)  $default,){
final _that = this;
switch (_that) {
case _Product():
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

@optionalTypeArgs TResult? mapOrNull<TResult extends Object?>(TResult? Function( _Product value)?  $default,){
final _that = this;
switch (_that) {
case _Product() when $default != null:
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

@optionalTypeArgs TResult maybeWhen<TResult extends Object?>(TResult Function( String id,  String name,  String? sku,  String? barcode, @JsonKey(name: 'unit_id')  String unitId, @JsonKey(name: 'sell_price')  num? sellPrice, @JsonKey(unknownEnumValue: JsonKey.nullForUndefinedEnumValue)  ProductType? type,  Category? category, @JsonKey(name: 'image')  FileRef? image, @JsonKey(name: 'tax_id')  String? taxId,  ProductTax? tax, @JsonKey(name: 'is_active')  bool? isActive, @JsonKey(name: 'category_id')  String? categoryId, @JsonKey(name: 'merek_id')  String? merekId, @JsonKey(name: 'wholesale_enabled')  bool wholesaleEnabled, @JsonKey(name: 'default_discount_formula')  String? defaultDiscountFormula,  ProductUnit? unit, @JsonKey(name: 'serial_tracking', unknownEnumValue: JsonKey.nullForUndefinedEnumValue)  SerialTracking? serialTracking, @JsonKey(name: 'serial_use_expiry')  bool serialUseExpiry, @JsonKey(name: 'bundle_components')  List<BundleRecipeRow>? bundleComponents, @JsonKey(name: 'variant_group_id', includeIfNull: false)  String? variantGroupId, @JsonKey(name: 'variant_values', includeIfNull: false)  List<String>? variantValues, @JsonKey(name: 'variant_group', includeIfNull: false)  VariantGroupRef? variantGroup, @JsonKey(includeIfNull: false)  List<Product>? variants, @JsonKey(name: 'variant_sort', includeIfNull: false)  int? variantSort, @JsonKey(name: 'is_sellable', includeIfNull: false)  bool? isSellable, @JsonKey(includeIfNull: false)  List<ProductOtherUnit>? units, @JsonKey(includeIfNull: false)  List<ProductBarcode>? barcodes)?  $default,{required TResult orElse(),}) {final _that = this;
switch (_that) {
case _Product() when $default != null:
return $default(_that.id,_that.name,_that.sku,_that.barcode,_that.unitId,_that.sellPrice,_that.type,_that.category,_that.image,_that.taxId,_that.tax,_that.isActive,_that.categoryId,_that.merekId,_that.wholesaleEnabled,_that.defaultDiscountFormula,_that.unit,_that.serialTracking,_that.serialUseExpiry,_that.bundleComponents,_that.variantGroupId,_that.variantValues,_that.variantGroup,_that.variants,_that.variantSort,_that.isSellable,_that.units,_that.barcodes);case _:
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

@optionalTypeArgs TResult when<TResult extends Object?>(TResult Function( String id,  String name,  String? sku,  String? barcode, @JsonKey(name: 'unit_id')  String unitId, @JsonKey(name: 'sell_price')  num? sellPrice, @JsonKey(unknownEnumValue: JsonKey.nullForUndefinedEnumValue)  ProductType? type,  Category? category, @JsonKey(name: 'image')  FileRef? image, @JsonKey(name: 'tax_id')  String? taxId,  ProductTax? tax, @JsonKey(name: 'is_active')  bool? isActive, @JsonKey(name: 'category_id')  String? categoryId, @JsonKey(name: 'merek_id')  String? merekId, @JsonKey(name: 'wholesale_enabled')  bool wholesaleEnabled, @JsonKey(name: 'default_discount_formula')  String? defaultDiscountFormula,  ProductUnit? unit, @JsonKey(name: 'serial_tracking', unknownEnumValue: JsonKey.nullForUndefinedEnumValue)  SerialTracking? serialTracking, @JsonKey(name: 'serial_use_expiry')  bool serialUseExpiry, @JsonKey(name: 'bundle_components')  List<BundleRecipeRow>? bundleComponents, @JsonKey(name: 'variant_group_id', includeIfNull: false)  String? variantGroupId, @JsonKey(name: 'variant_values', includeIfNull: false)  List<String>? variantValues, @JsonKey(name: 'variant_group', includeIfNull: false)  VariantGroupRef? variantGroup, @JsonKey(includeIfNull: false)  List<Product>? variants, @JsonKey(name: 'variant_sort', includeIfNull: false)  int? variantSort, @JsonKey(name: 'is_sellable', includeIfNull: false)  bool? isSellable, @JsonKey(includeIfNull: false)  List<ProductOtherUnit>? units, @JsonKey(includeIfNull: false)  List<ProductBarcode>? barcodes)  $default,) {final _that = this;
switch (_that) {
case _Product():
return $default(_that.id,_that.name,_that.sku,_that.barcode,_that.unitId,_that.sellPrice,_that.type,_that.category,_that.image,_that.taxId,_that.tax,_that.isActive,_that.categoryId,_that.merekId,_that.wholesaleEnabled,_that.defaultDiscountFormula,_that.unit,_that.serialTracking,_that.serialUseExpiry,_that.bundleComponents,_that.variantGroupId,_that.variantValues,_that.variantGroup,_that.variants,_that.variantSort,_that.isSellable,_that.units,_that.barcodes);case _:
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

@optionalTypeArgs TResult? whenOrNull<TResult extends Object?>(TResult? Function( String id,  String name,  String? sku,  String? barcode, @JsonKey(name: 'unit_id')  String unitId, @JsonKey(name: 'sell_price')  num? sellPrice, @JsonKey(unknownEnumValue: JsonKey.nullForUndefinedEnumValue)  ProductType? type,  Category? category, @JsonKey(name: 'image')  FileRef? image, @JsonKey(name: 'tax_id')  String? taxId,  ProductTax? tax, @JsonKey(name: 'is_active')  bool? isActive, @JsonKey(name: 'category_id')  String? categoryId, @JsonKey(name: 'merek_id')  String? merekId, @JsonKey(name: 'wholesale_enabled')  bool wholesaleEnabled, @JsonKey(name: 'default_discount_formula')  String? defaultDiscountFormula,  ProductUnit? unit, @JsonKey(name: 'serial_tracking', unknownEnumValue: JsonKey.nullForUndefinedEnumValue)  SerialTracking? serialTracking, @JsonKey(name: 'serial_use_expiry')  bool serialUseExpiry, @JsonKey(name: 'bundle_components')  List<BundleRecipeRow>? bundleComponents, @JsonKey(name: 'variant_group_id', includeIfNull: false)  String? variantGroupId, @JsonKey(name: 'variant_values', includeIfNull: false)  List<String>? variantValues, @JsonKey(name: 'variant_group', includeIfNull: false)  VariantGroupRef? variantGroup, @JsonKey(includeIfNull: false)  List<Product>? variants, @JsonKey(name: 'variant_sort', includeIfNull: false)  int? variantSort, @JsonKey(name: 'is_sellable', includeIfNull: false)  bool? isSellable, @JsonKey(includeIfNull: false)  List<ProductOtherUnit>? units, @JsonKey(includeIfNull: false)  List<ProductBarcode>? barcodes)?  $default,) {final _that = this;
switch (_that) {
case _Product() when $default != null:
return $default(_that.id,_that.name,_that.sku,_that.barcode,_that.unitId,_that.sellPrice,_that.type,_that.category,_that.image,_that.taxId,_that.tax,_that.isActive,_that.categoryId,_that.merekId,_that.wholesaleEnabled,_that.defaultDiscountFormula,_that.unit,_that.serialTracking,_that.serialUseExpiry,_that.bundleComponents,_that.variantGroupId,_that.variantValues,_that.variantGroup,_that.variants,_that.variantSort,_that.isSellable,_that.units,_that.barcodes);case _:
  return null;

}
}

}

/// @nodoc
@JsonSerializable()

class _Product implements Product {
  const _Product({required this.id, required this.name, this.sku, this.barcode, @JsonKey(name: 'unit_id') required this.unitId, @JsonKey(name: 'sell_price') this.sellPrice, @JsonKey(unknownEnumValue: JsonKey.nullForUndefinedEnumValue) this.type, this.category, @JsonKey(name: 'image') this.image, @JsonKey(name: 'tax_id') this.taxId, this.tax, @JsonKey(name: 'is_active') this.isActive, @JsonKey(name: 'category_id') this.categoryId, @JsonKey(name: 'merek_id') this.merekId, @JsonKey(name: 'wholesale_enabled') this.wholesaleEnabled = false, @JsonKey(name: 'default_discount_formula') this.defaultDiscountFormula, this.unit, @JsonKey(name: 'serial_tracking', unknownEnumValue: JsonKey.nullForUndefinedEnumValue) this.serialTracking, @JsonKey(name: 'serial_use_expiry') this.serialUseExpiry = false, @JsonKey(name: 'bundle_components')  List<BundleRecipeRow>? bundleComponents, @JsonKey(name: 'variant_group_id', includeIfNull: false) this.variantGroupId, @JsonKey(name: 'variant_values', includeIfNull: false)  List<String>? variantValues, @JsonKey(name: 'variant_group', includeIfNull: false) this.variantGroup, @JsonKey(includeIfNull: false)  List<Product>? variants, @JsonKey(name: 'variant_sort', includeIfNull: false) this.variantSort, @JsonKey(name: 'is_sellable', includeIfNull: false) this.isSellable, @JsonKey(includeIfNull: false)  List<ProductOtherUnit>? units, @JsonKey(includeIfNull: false)  List<ProductBarcode>? barcodes}): _bundleComponents = bundleComponents,_variantValues = variantValues,_variants = variants,_units = units,_barcodes = barcodes;
  factory _Product.fromJson(Map<String, dynamic> json) => _$ProductFromJson(json);

@override final  String id;
@override final  String name;
@override final  String? sku;
@override final  String? barcode;
@override@JsonKey(name: 'unit_id') final  String unitId;
/// Nullable because the source's only read site treats it as possibly absent: the
/// checkout payload writes `l.product.sell_price ?? 0`
/// (`apps/web/src/pages/pos/pos-cart-page.tsx`). The TypeScript type declares it
/// non-optional, so that `?? 0` is the observed contract and it wins.
@override@JsonKey(name: 'sell_price') final  num? sellPrice;
/// What kind of thing this is. Drives the stock badge and whether it can run out.
/// A type this build does not know reads as `null`, matching
/// [ProductType.tryParse]: a newer catalogue must not crash the till.
@override@JsonKey(unknownEnumValue: JsonKey.nullForUndefinedEnumValue) final  ProductType? type;
/// The product's own category, which may be nested one level. `topLevelCategory`
/// rolls a sub-category up to its parent for kitchen/bar tickets.
@override final  Category? category;
/// The catalogue photo, as a file reference: the tile renders it only when
/// [FileRef.renderableUrl] is non-null, and falls back to an icon otherwise.
@override@JsonKey(name: 'image') final  FileRef? image;
/// The tax selected on the product. The tax id is posted on checkout; [tax]
/// supplies its rate while a sale is priced on-device.
@override@JsonKey(name: 'tax_id') final  String? taxId;
@override final  ProductTax? tax;
/// Null on rows that predate the field, which the till reads as active
/// (`p.is_active !== false`).
@override@JsonKey(name: 'is_active') final  bool? isActive;
/// What promotions target (`plan/promo-diskon/README.md`): the category and brand ids,
/// read as they come rather than from [category], which a slim payload may leave out.
@override@JsonKey(name: 'category_id') final  String? categoryId;
@override@JsonKey(name: 'merek_id') final  String? merekId;
/// Quantity-tier prices of a price adjustment apply to this product.
@override@JsonKey(name: 'wholesale_enabled') final  bool wholesaleEnabled;
/// The starting discount of this product, as a canonical formula such as "10+5".
@override@JsonKey(name: 'default_discount_formula') final  String? defaultDiscountFormula;
/// The product's unit, for how many base units one sold unit holds.
@override final  ProductUnit? unit;
/// Whether the product carries numbers (IMEI or production lot) and which kind; null when
/// it carries none. A tracking this build does not know reads as null too.
@override@JsonKey(name: 'serial_tracking', unknownEnumValue: JsonKey.nullForUndefinedEnumValue) final  SerialTracking? serialTracking;
/// A lot of this product carries an expiry date.
@override@JsonKey(name: 'serial_use_expiry') final  bool serialUseExpiry;
/// The recipe of a BUNDLE, flattened to its leaves. Only `GET /products/:id` sends it, and
/// only for bundles; the list endpoint never does. Null when absent.
 final  List<BundleRecipeRow>? _bundleComponents;
/// The recipe of a BUNDLE, flattened to its leaves. Only `GET /products/:id` sends it, and
/// only for bundles; the list endpoint never does. Null when absent.
@override@JsonKey(name: 'bundle_components') List<BundleRecipeRow>? get bundleComponents {
  final value = _bundleComponents;
  if (value == null) return null;
  if (_bundleComponents is EqualUnmodifiableListView) return _bundleComponents;
  // ignore: implicit_dynamic_type
  return EqualUnmodifiableListView(value);
}

/// The variant group this product is a variant of, and its value for each kind of the group in
/// the order of the group's options. Null on any other product.
///
/// These four are left out of the JSON when null, so a held basket and the offline copy of a
/// shop without variants are written as they were before variants.
@override@JsonKey(name: 'variant_group_id', includeIfNull: false) final  String? variantGroupId;
 final  List<String>? _variantValues;
@override@JsonKey(name: 'variant_values', includeIfNull: false) List<String>? get variantValues {
  final value = _variantValues;
  if (value == null) return null;
  if (_variantValues is EqualUnmodifiableListView) return _variantValues;
  // ignore: implicit_dynamic_type
  return EqualUnmodifiableListView(value);
}

/// The group itself: on the detail read, and on a row of the list that stands for the group
/// (`collapse_variants`).
@override@JsonKey(name: 'variant_group', includeIfNull: false) final  VariantGroupRef? variantGroup;
/// Only on such a row: every variant of the group on offer, itself included, in order.
/// `pos_variant.dart` in `pn_pos` reads them.
 final  List<Product>? _variants;
/// Only on such a row: every variant of the group on offer, itself included, in order.
/// `pos_variant.dart` in `pn_pos` reads them.
@override@JsonKey(includeIfNull: false) List<Product>? get variants {
  final value = _variants;
  if (value == null) return null;
  if (_variants is EqualUnmodifiableListView) return _variants;
  // ignore: implicit_dynamic_type
  return EqualUnmodifiableListView(value);
}

/// The place of a variant in its group.
@override@JsonKey(name: 'variant_sort', includeIfNull: false) final  int? variantSort;
/// False on a product kept only to be bought or used up. Null on rows that predate the
/// field, which sell.
@override@JsonKey(name: 'is_sellable', includeIfNull: false) final  bool? isSellable;
/// The other units the product is sold in. Null when it only has [unitId].
 final  List<ProductOtherUnit>? _units;
/// The other units the product is sold in. Null when it only has [unitId].
@override@JsonKey(includeIfNull: false) List<ProductOtherUnit>? get units {
  final value = _units;
  if (value == null) return null;
  if (_units is EqualUnmodifiableListView) return _units;
  // ignore: implicit_dynamic_type
  return EqualUnmodifiableListView(value);
}

/// The barcodes of every unit, in order. Null when there is none, and on a copy kept from
/// before units, whose only barcode is [barcode].
 final  List<ProductBarcode>? _barcodes;
/// The barcodes of every unit, in order. Null when there is none, and on a copy kept from
/// before units, whose only barcode is [barcode].
@override@JsonKey(includeIfNull: false) List<ProductBarcode>? get barcodes {
  final value = _barcodes;
  if (value == null) return null;
  if (_barcodes is EqualUnmodifiableListView) return _barcodes;
  // ignore: implicit_dynamic_type
  return EqualUnmodifiableListView(value);
}


/// Create a copy of Product
/// with the given fields replaced by the non-null parameter values.
@override @JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
_$ProductCopyWith<_Product> get copyWith => __$ProductCopyWithImpl<_Product>(this, _$identity);

@override
Map<String, dynamic> toJson() {
  return _$ProductToJson(this, );
}

@override
bool operator ==(Object other) {
    return identical(this, other) || (other.runtimeType == runtimeType&&other is _Product&&(identical(other.id, id) || other.id == id)&&(identical(other.name, name) || other.name == name)&&(identical(other.sku, sku) || other.sku == sku)&&(identical(other.barcode, barcode) || other.barcode == barcode)&&(identical(other.unitId, unitId) || other.unitId == unitId)&&(identical(other.sellPrice, sellPrice) || other.sellPrice == sellPrice)&&(identical(other.type, type) || other.type == type)&&(identical(other.category, category) || other.category == category)&&(identical(other.image, image) || other.image == image)&&(identical(other.taxId, taxId) || other.taxId == taxId)&&(identical(other.tax, tax) || other.tax == tax)&&(identical(other.isActive, isActive) || other.isActive == isActive)&&(identical(other.categoryId, categoryId) || other.categoryId == categoryId)&&(identical(other.merekId, merekId) || other.merekId == merekId)&&(identical(other.wholesaleEnabled, wholesaleEnabled) || other.wholesaleEnabled == wholesaleEnabled)&&(identical(other.defaultDiscountFormula, defaultDiscountFormula) || other.defaultDiscountFormula == defaultDiscountFormula)&&(identical(other.unit, unit) || other.unit == unit)&&(identical(other.serialTracking, serialTracking) || other.serialTracking == serialTracking)&&(identical(other.serialUseExpiry, serialUseExpiry) || other.serialUseExpiry == serialUseExpiry)&&const DeepCollectionEquality().equals(other.bundleComponents, _bundleComponents)&&(identical(other.variantGroupId, variantGroupId) || other.variantGroupId == variantGroupId)&&const DeepCollectionEquality().equals(other.variantValues, _variantValues)&&(identical(other.variantGroup, variantGroup) || other.variantGroup == variantGroup)&&const DeepCollectionEquality().equals(other.variants, _variants)&&(identical(other.variantSort, variantSort) || other.variantSort == variantSort)&&(identical(other.isSellable, isSellable) || other.isSellable == isSellable)&&const DeepCollectionEquality().equals(other.units, _units)&&const DeepCollectionEquality().equals(other.barcodes, _barcodes));
}

@JsonKey(includeFromJson: false, includeToJson: false)
@override
int get hashCode {
    return Object.hashAll([runtimeType,id,name,sku,barcode,unitId,sellPrice,type,category,image,taxId,tax,isActive,categoryId,merekId,wholesaleEnabled,defaultDiscountFormula,unit,serialTracking,serialUseExpiry,const DeepCollectionEquality().hash(_bundleComponents),variantGroupId,const DeepCollectionEquality().hash(_variantValues),variantGroup,const DeepCollectionEquality().hash(_variants),variantSort,isSellable,const DeepCollectionEquality().hash(_units),const DeepCollectionEquality().hash(_barcodes)]);
}

@override
String toString() {
    return 'Product(id: $id, name: $name, sku: $sku, barcode: $barcode, unitId: $unitId, sellPrice: $sellPrice, type: $type, category: $category, image: $image, taxId: $taxId, tax: $tax, isActive: $isActive, categoryId: $categoryId, merekId: $merekId, wholesaleEnabled: $wholesaleEnabled, defaultDiscountFormula: $defaultDiscountFormula, unit: $unit, serialTracking: $serialTracking, serialUseExpiry: $serialUseExpiry, bundleComponents: $bundleComponents, variantGroupId: $variantGroupId, variantValues: $variantValues, variantGroup: $variantGroup, variants: $variants, variantSort: $variantSort, isSellable: $isSellable, units: $units, barcodes: $barcodes)';
}


}

/// @nodoc
abstract mixin class _$ProductCopyWith<$Res> implements $ProductCopyWith<$Res> {
  factory _$ProductCopyWith(_Product value, $Res Function(_Product) _then) = __$ProductCopyWithImpl;
@override @useResult
$Res call({
 String id, String name, String? sku, String? barcode,@JsonKey(name: 'unit_id') String unitId,@JsonKey(name: 'sell_price') num? sellPrice,@JsonKey(unknownEnumValue: JsonKey.nullForUndefinedEnumValue) ProductType? type, Category? category,@JsonKey(name: 'image') FileRef? image,@JsonKey(name: 'tax_id') String? taxId, ProductTax? tax,@JsonKey(name: 'is_active') bool? isActive,@JsonKey(name: 'category_id') String? categoryId,@JsonKey(name: 'merek_id') String? merekId,@JsonKey(name: 'wholesale_enabled') bool wholesaleEnabled,@JsonKey(name: 'default_discount_formula') String? defaultDiscountFormula, ProductUnit? unit,@JsonKey(name: 'serial_tracking', unknownEnumValue: JsonKey.nullForUndefinedEnumValue) SerialTracking? serialTracking,@JsonKey(name: 'serial_use_expiry') bool serialUseExpiry,@JsonKey(name: 'bundle_components') List<BundleRecipeRow>? bundleComponents,@JsonKey(name: 'variant_group_id', includeIfNull: false) String? variantGroupId,@JsonKey(name: 'variant_values', includeIfNull: false) List<String>? variantValues,@JsonKey(name: 'variant_group', includeIfNull: false) VariantGroupRef? variantGroup,@JsonKey(includeIfNull: false) List<Product>? variants,@JsonKey(name: 'variant_sort', includeIfNull: false) int? variantSort,@JsonKey(name: 'is_sellable', includeIfNull: false) bool? isSellable,@JsonKey(includeIfNull: false) List<ProductOtherUnit>? units,@JsonKey(includeIfNull: false) List<ProductBarcode>? barcodes
});


@override $CategoryCopyWith<$Res>? get category;@override $FileRefCopyWith<$Res>? get image;@override $ProductTaxCopyWith<$Res>? get tax;@override $ProductUnitCopyWith<$Res>? get unit;@override $VariantGroupRefCopyWith<$Res>? get variantGroup;

}
/// @nodoc
class __$ProductCopyWithImpl<$Res>
    implements _$ProductCopyWith<$Res> {
  __$ProductCopyWithImpl(this._self, this._then);

  final _Product _self;
  final $Res Function(_Product) _then;

/// Create a copy of Product
/// with the given fields replaced by the non-null parameter values.
@override @pragma('vm:prefer-inline') $Res call({Object? id = null,Object? name = null,Object? sku = freezed,Object? barcode = freezed,Object? unitId = null,Object? sellPrice = freezed,Object? type = freezed,Object? category = freezed,Object? image = freezed,Object? taxId = freezed,Object? tax = freezed,Object? isActive = freezed,Object? categoryId = freezed,Object? merekId = freezed,Object? wholesaleEnabled = null,Object? defaultDiscountFormula = freezed,Object? unit = freezed,Object? serialTracking = freezed,Object? serialUseExpiry = null,Object? bundleComponents = freezed,Object? variantGroupId = freezed,Object? variantValues = freezed,Object? variantGroup = freezed,Object? variants = freezed,Object? variantSort = freezed,Object? isSellable = freezed,Object? units = freezed,Object? barcodes = freezed,}) {
  return _then(_Product(
id: null == id ? _self.id : id // ignore: cast_nullable_to_non_nullable
as String,name: null == name ? _self.name : name // ignore: cast_nullable_to_non_nullable
as String,sku: freezed == sku ? _self.sku : sku // ignore: cast_nullable_to_non_nullable
as String?,barcode: freezed == barcode ? _self.barcode : barcode // ignore: cast_nullable_to_non_nullable
as String?,unitId: null == unitId ? _self.unitId : unitId // ignore: cast_nullable_to_non_nullable
as String,sellPrice: freezed == sellPrice ? _self.sellPrice : sellPrice // ignore: cast_nullable_to_non_nullable
as num?,type: freezed == type ? _self.type : type // ignore: cast_nullable_to_non_nullable
as ProductType?,category: freezed == category ? _self.category : category // ignore: cast_nullable_to_non_nullable
as Category?,image: freezed == image ? _self.image : image // ignore: cast_nullable_to_non_nullable
as FileRef?,taxId: freezed == taxId ? _self.taxId : taxId // ignore: cast_nullable_to_non_nullable
as String?,tax: freezed == tax ? _self.tax : tax // ignore: cast_nullable_to_non_nullable
as ProductTax?,isActive: freezed == isActive ? _self.isActive : isActive // ignore: cast_nullable_to_non_nullable
as bool?,categoryId: freezed == categoryId ? _self.categoryId : categoryId // ignore: cast_nullable_to_non_nullable
as String?,merekId: freezed == merekId ? _self.merekId : merekId // ignore: cast_nullable_to_non_nullable
as String?,wholesaleEnabled: null == wholesaleEnabled ? _self.wholesaleEnabled : wholesaleEnabled // ignore: cast_nullable_to_non_nullable
as bool,defaultDiscountFormula: freezed == defaultDiscountFormula ? _self.defaultDiscountFormula : defaultDiscountFormula // ignore: cast_nullable_to_non_nullable
as String?,unit: freezed == unit ? _self.unit : unit // ignore: cast_nullable_to_non_nullable
as ProductUnit?,serialTracking: freezed == serialTracking ? _self.serialTracking : serialTracking // ignore: cast_nullable_to_non_nullable
as SerialTracking?,serialUseExpiry: null == serialUseExpiry ? _self.serialUseExpiry : serialUseExpiry // ignore: cast_nullable_to_non_nullable
as bool,bundleComponents: freezed == bundleComponents ? _self._bundleComponents : bundleComponents // ignore: cast_nullable_to_non_nullable
as List<BundleRecipeRow>?,variantGroupId: freezed == variantGroupId ? _self.variantGroupId : variantGroupId // ignore: cast_nullable_to_non_nullable
as String?,variantValues: freezed == variantValues ? _self._variantValues : variantValues // ignore: cast_nullable_to_non_nullable
as List<String>?,variantGroup: freezed == variantGroup ? _self.variantGroup : variantGroup // ignore: cast_nullable_to_non_nullable
as VariantGroupRef?,variants: freezed == variants ? _self._variants : variants // ignore: cast_nullable_to_non_nullable
as List<Product>?,variantSort: freezed == variantSort ? _self.variantSort : variantSort // ignore: cast_nullable_to_non_nullable
as int?,isSellable: freezed == isSellable ? _self.isSellable : isSellable // ignore: cast_nullable_to_non_nullable
as bool?,units: freezed == units ? _self._units : units // ignore: cast_nullable_to_non_nullable
as List<ProductOtherUnit>?,barcodes: freezed == barcodes ? _self._barcodes : barcodes // ignore: cast_nullable_to_non_nullable
as List<ProductBarcode>?,
  ));
}

/// Create a copy of Product
/// with the given fields replaced by the non-null parameter values.
@override
@pragma('vm:prefer-inline')
$CategoryCopyWith<$Res>? get category {
    if (_self.category == null) {
    return null;
  }

  return $CategoryCopyWith<$Res>(_self.category!, (value) {
    return _then(_self.copyWith(category: value));
  });
}/// Create a copy of Product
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
}/// Create a copy of Product
/// with the given fields replaced by the non-null parameter values.
@override
@pragma('vm:prefer-inline')
$ProductTaxCopyWith<$Res>? get tax {
    if (_self.tax == null) {
    return null;
  }

  return $ProductTaxCopyWith<$Res>(_self.tax!, (value) {
    return _then(_self.copyWith(tax: value));
  });
}/// Create a copy of Product
/// with the given fields replaced by the non-null parameter values.
@override
@pragma('vm:prefer-inline')
$ProductUnitCopyWith<$Res>? get unit {
    if (_self.unit == null) {
    return null;
  }

  return $ProductUnitCopyWith<$Res>(_self.unit!, (value) {
    return _then(_self.copyWith(unit: value));
  });
}/// Create a copy of Product
/// with the given fields replaced by the non-null parameter values.
@override
@pragma('vm:prefer-inline')
$VariantGroupRefCopyWith<$Res>? get variantGroup {
    if (_self.variantGroup == null) {
    return null;
  }

  return $VariantGroupRefCopyWith<$Res>(_self.variantGroup!, (value) {
    return _then(_self.copyWith(variantGroup: value));
  });
}
}

// dart format on
