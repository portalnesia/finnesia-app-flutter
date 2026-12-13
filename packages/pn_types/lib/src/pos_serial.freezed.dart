// GENERATED CODE - DO NOT MODIFY BY HAND
// coverage:ignore-file
// ignore_for_file: type=lint, type=warning, deprecated_member_use, deprecated_member_use_from_same_package
// ignore_for_file: unused_element, deprecated_member_use, deprecated_member_use_from_same_package, use_function_type_syntax_for_parameters, unnecessary_const, avoid_init_to_null, invalid_override_different_default_values_named, prefer_expression_function_bodies, annotate_overrides, invalid_annotation_target, unnecessary_question_mark

part of 'pos_serial.dart';

// **************************************************************************
// FreezedGenerator
// **************************************************************************

// GENERATED CODE - DO NOT MODIFY BY HAND
// dart format off
T _$identity<T>(T value) => value;

/// @nodoc
mixin _$POSSerialNumber {

@JsonKey(name: 'serial_number_id') String get serialNumberId;@JsonKey(name: 'product_id') String get productId; String get number;@JsonKey(unknownEnumValue: JsonKey.nullForUndefinedEnumValue) SerialTracking? get kind; num get quantity;@JsonKey(name: 'expiry_date') String? get expiryDate; String? get note;
/// Create a copy of POSSerialNumber
/// with the given fields replaced by the non-null parameter values.
@JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
$POSSerialNumberCopyWith<POSSerialNumber> get copyWith => _$POSSerialNumberCopyWithImpl<POSSerialNumber>(this as POSSerialNumber, _$identity);

  /// Serializes this POSSerialNumber to a JSON map.
  Map<String, dynamic> toJson();


@override
bool operator ==(Object other) {
  final _this = this as POSSerialNumber;
  return identical(this, other) || (other.runtimeType == runtimeType&&other is POSSerialNumber&&(identical(other.serialNumberId, _this.serialNumberId) || other.serialNumberId == _this.serialNumberId)&&(identical(other.productId, _this.productId) || other.productId == _this.productId)&&(identical(other.number, _this.number) || other.number == _this.number)&&(identical(other.kind, _this.kind) || other.kind == _this.kind)&&(identical(other.quantity, _this.quantity) || other.quantity == _this.quantity)&&(identical(other.expiryDate, _this.expiryDate) || other.expiryDate == _this.expiryDate)&&(identical(other.note, _this.note) || other.note == _this.note));
}

@JsonKey(includeFromJson: false, includeToJson: false)
@override
int get hashCode {
  final _this = this as POSSerialNumber;
  return Object.hash(runtimeType,_this.serialNumberId,_this.productId,_this.number,_this.kind,_this.quantity,_this.expiryDate,_this.note);
}

@override
String toString() {
  final _this = this as POSSerialNumber;
  return 'POSSerialNumber(serialNumberId: ${_this.serialNumberId}, productId: ${_this.productId}, number: ${_this.number}, kind: ${_this.kind}, quantity: ${_this.quantity}, expiryDate: ${_this.expiryDate}, note: ${_this.note})';
}


}

/// @nodoc
abstract mixin class $POSSerialNumberCopyWith<$Res>  {
  factory $POSSerialNumberCopyWith(POSSerialNumber value, $Res Function(POSSerialNumber) _then) = _$POSSerialNumberCopyWithImpl;
@useResult
$Res call({
@JsonKey(name: 'serial_number_id') String serialNumberId,@JsonKey(name: 'product_id') String productId, String number,@JsonKey(unknownEnumValue: JsonKey.nullForUndefinedEnumValue) SerialTracking? kind, num quantity,@JsonKey(name: 'expiry_date') String? expiryDate, String? note
});




}
/// @nodoc
class _$POSSerialNumberCopyWithImpl<$Res>
    implements $POSSerialNumberCopyWith<$Res> {
  _$POSSerialNumberCopyWithImpl(this._self, this._then);

  final POSSerialNumber _self;
  final $Res Function(POSSerialNumber) _then;

/// Create a copy of POSSerialNumber
/// with the given fields replaced by the non-null parameter values.
@pragma('vm:prefer-inline') @override $Res call({Object? serialNumberId = null,Object? productId = null,Object? number = null,Object? kind = freezed,Object? quantity = null,Object? expiryDate = freezed,Object? note = freezed,}) {
  return _then(POSSerialNumber(
serialNumberId: null == serialNumberId ? _self.serialNumberId : serialNumberId // ignore: cast_nullable_to_non_nullable
as String,productId: null == productId ? _self.productId : productId // ignore: cast_nullable_to_non_nullable
as String,number: null == number ? _self.number : number // ignore: cast_nullable_to_non_nullable
as String,kind: freezed == kind ? _self.kind : kind // ignore: cast_nullable_to_non_nullable
as SerialTracking?,quantity: null == quantity ? _self.quantity : quantity // ignore: cast_nullable_to_non_nullable
as num,expiryDate: freezed == expiryDate ? _self.expiryDate : expiryDate // ignore: cast_nullable_to_non_nullable
as String?,note: freezed == note ? _self.note : note // ignore: cast_nullable_to_non_nullable
as String?,
  ));
}

}


/// Adds pattern-matching-related methods to [POSSerialNumber].
extension POSSerialNumberPatterns on POSSerialNumber {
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

@optionalTypeArgs TResult maybeMap<TResult extends Object?>(TResult Function( _POSSerialNumber value)?  $default,{required TResult orElse(),}){
final _that = this;
switch (_that) {
case _POSSerialNumber() when $default != null:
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

@optionalTypeArgs TResult map<TResult extends Object?>(TResult Function( _POSSerialNumber value)  $default,){
final _that = this;
switch (_that) {
case _POSSerialNumber():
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

@optionalTypeArgs TResult? mapOrNull<TResult extends Object?>(TResult? Function( _POSSerialNumber value)?  $default,){
final _that = this;
switch (_that) {
case _POSSerialNumber() when $default != null:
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

@optionalTypeArgs TResult maybeWhen<TResult extends Object?>(TResult Function(@JsonKey(name: 'serial_number_id')  String serialNumberId, @JsonKey(name: 'product_id')  String productId,  String number, @JsonKey(unknownEnumValue: JsonKey.nullForUndefinedEnumValue)  SerialTracking? kind,  num quantity, @JsonKey(name: 'expiry_date')  String? expiryDate,  String? note)?  $default,{required TResult orElse(),}) {final _that = this;
switch (_that) {
case _POSSerialNumber() when $default != null:
return $default(_that.serialNumberId,_that.productId,_that.number,_that.kind,_that.quantity,_that.expiryDate,_that.note);case _:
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

@optionalTypeArgs TResult when<TResult extends Object?>(TResult Function(@JsonKey(name: 'serial_number_id')  String serialNumberId, @JsonKey(name: 'product_id')  String productId,  String number, @JsonKey(unknownEnumValue: JsonKey.nullForUndefinedEnumValue)  SerialTracking? kind,  num quantity, @JsonKey(name: 'expiry_date')  String? expiryDate,  String? note)  $default,) {final _that = this;
switch (_that) {
case _POSSerialNumber():
return $default(_that.serialNumberId,_that.productId,_that.number,_that.kind,_that.quantity,_that.expiryDate,_that.note);case _:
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

@optionalTypeArgs TResult? whenOrNull<TResult extends Object?>(TResult? Function(@JsonKey(name: 'serial_number_id')  String serialNumberId, @JsonKey(name: 'product_id')  String productId,  String number, @JsonKey(unknownEnumValue: JsonKey.nullForUndefinedEnumValue)  SerialTracking? kind,  num quantity, @JsonKey(name: 'expiry_date')  String? expiryDate,  String? note)?  $default,) {final _that = this;
switch (_that) {
case _POSSerialNumber() when $default != null:
return $default(_that.serialNumberId,_that.productId,_that.number,_that.kind,_that.quantity,_that.expiryDate,_that.note);case _:
  return null;

}
}

}

/// @nodoc
@JsonSerializable()

class _POSSerialNumber implements POSSerialNumber {
  const _POSSerialNumber({@JsonKey(name: 'serial_number_id') required this.serialNumberId, @JsonKey(name: 'product_id') required this.productId, required this.number, @JsonKey(unknownEnumValue: JsonKey.nullForUndefinedEnumValue) this.kind, required this.quantity, @JsonKey(name: 'expiry_date') this.expiryDate, this.note});
  factory _POSSerialNumber.fromJson(Map<String, dynamic> json) => _$POSSerialNumberFromJson(json);

@override@JsonKey(name: 'serial_number_id') final  String serialNumberId;
@override@JsonKey(name: 'product_id') final  String productId;
@override final  String number;
@override@JsonKey(unknownEnumValue: JsonKey.nullForUndefinedEnumValue) final  SerialTracking? kind;
@override final  num quantity;
@override@JsonKey(name: 'expiry_date') final  String? expiryDate;
@override final  String? note;

/// Create a copy of POSSerialNumber
/// with the given fields replaced by the non-null parameter values.
@override @JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
_$POSSerialNumberCopyWith<_POSSerialNumber> get copyWith => __$POSSerialNumberCopyWithImpl<_POSSerialNumber>(this, _$identity);

@override
Map<String, dynamic> toJson() {
  return _$POSSerialNumberToJson(this, );
}

@override
bool operator ==(Object other) {
    return identical(this, other) || (other.runtimeType == runtimeType&&other is _POSSerialNumber&&(identical(other.serialNumberId, serialNumberId) || other.serialNumberId == serialNumberId)&&(identical(other.productId, productId) || other.productId == productId)&&(identical(other.number, number) || other.number == number)&&(identical(other.kind, kind) || other.kind == kind)&&(identical(other.quantity, quantity) || other.quantity == quantity)&&(identical(other.expiryDate, expiryDate) || other.expiryDate == expiryDate)&&(identical(other.note, note) || other.note == note));
}

@JsonKey(includeFromJson: false, includeToJson: false)
@override
int get hashCode {
    return Object.hash(runtimeType,serialNumberId,productId,number,kind,quantity,expiryDate,note);
}

@override
String toString() {
    return 'POSSerialNumber(serialNumberId: $serialNumberId, productId: $productId, number: $number, kind: $kind, quantity: $quantity, expiryDate: $expiryDate, note: $note)';
}


}

/// @nodoc
abstract mixin class _$POSSerialNumberCopyWith<$Res> implements $POSSerialNumberCopyWith<$Res> {
  factory _$POSSerialNumberCopyWith(_POSSerialNumber value, $Res Function(_POSSerialNumber) _then) = __$POSSerialNumberCopyWithImpl;
@override @useResult
$Res call({
@JsonKey(name: 'serial_number_id') String serialNumberId,@JsonKey(name: 'product_id') String productId, String number,@JsonKey(unknownEnumValue: JsonKey.nullForUndefinedEnumValue) SerialTracking? kind, num quantity,@JsonKey(name: 'expiry_date') String? expiryDate, String? note
});




}
/// @nodoc
class __$POSSerialNumberCopyWithImpl<$Res>
    implements _$POSSerialNumberCopyWith<$Res> {
  __$POSSerialNumberCopyWithImpl(this._self, this._then);

  final _POSSerialNumber _self;
  final $Res Function(_POSSerialNumber) _then;

/// Create a copy of POSSerialNumber
/// with the given fields replaced by the non-null parameter values.
@override @pragma('vm:prefer-inline') $Res call({Object? serialNumberId = null,Object? productId = null,Object? number = null,Object? kind = freezed,Object? quantity = null,Object? expiryDate = freezed,Object? note = freezed,}) {
  return _then(_POSSerialNumber(
serialNumberId: null == serialNumberId ? _self.serialNumberId : serialNumberId // ignore: cast_nullable_to_non_nullable
as String,productId: null == productId ? _self.productId : productId // ignore: cast_nullable_to_non_nullable
as String,number: null == number ? _self.number : number // ignore: cast_nullable_to_non_nullable
as String,kind: freezed == kind ? _self.kind : kind // ignore: cast_nullable_to_non_nullable
as SerialTracking?,quantity: null == quantity ? _self.quantity : quantity // ignore: cast_nullable_to_non_nullable
as num,expiryDate: freezed == expiryDate ? _self.expiryDate : expiryDate // ignore: cast_nullable_to_non_nullable
as String?,note: freezed == note ? _self.note : note // ignore: cast_nullable_to_non_nullable
as String?,
  ));
}


}


/// @nodoc
mixin _$POSSerialProduct {

@JsonKey(name: 'product_id') String get productId;@JsonKey(name: 'serial_tracking', unknownEnumValue: JsonKey.nullForUndefinedEnumValue) SerialTracking? get serialTracking;
/// Create a copy of POSSerialProduct
/// with the given fields replaced by the non-null parameter values.
@JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
$POSSerialProductCopyWith<POSSerialProduct> get copyWith => _$POSSerialProductCopyWithImpl<POSSerialProduct>(this as POSSerialProduct, _$identity);

  /// Serializes this POSSerialProduct to a JSON map.
  Map<String, dynamic> toJson();


@override
bool operator ==(Object other) {
  final _this = this as POSSerialProduct;
  return identical(this, other) || (other.runtimeType == runtimeType&&other is POSSerialProduct&&(identical(other.productId, _this.productId) || other.productId == _this.productId)&&(identical(other.serialTracking, _this.serialTracking) || other.serialTracking == _this.serialTracking));
}

@JsonKey(includeFromJson: false, includeToJson: false)
@override
int get hashCode {
  final _this = this as POSSerialProduct;
  return Object.hash(runtimeType,_this.productId,_this.serialTracking);
}

@override
String toString() {
  final _this = this as POSSerialProduct;
  return 'POSSerialProduct(productId: ${_this.productId}, serialTracking: ${_this.serialTracking})';
}


}

/// @nodoc
abstract mixin class $POSSerialProductCopyWith<$Res>  {
  factory $POSSerialProductCopyWith(POSSerialProduct value, $Res Function(POSSerialProduct) _then) = _$POSSerialProductCopyWithImpl;
@useResult
$Res call({
@JsonKey(name: 'product_id') String productId,@JsonKey(name: 'serial_tracking', unknownEnumValue: JsonKey.nullForUndefinedEnumValue) SerialTracking? serialTracking
});




}
/// @nodoc
class _$POSSerialProductCopyWithImpl<$Res>
    implements $POSSerialProductCopyWith<$Res> {
  _$POSSerialProductCopyWithImpl(this._self, this._then);

  final POSSerialProduct _self;
  final $Res Function(POSSerialProduct) _then;

/// Create a copy of POSSerialProduct
/// with the given fields replaced by the non-null parameter values.
@pragma('vm:prefer-inline') @override $Res call({Object? productId = null,Object? serialTracking = freezed,}) {
  return _then(POSSerialProduct(
productId: null == productId ? _self.productId : productId // ignore: cast_nullable_to_non_nullable
as String,serialTracking: freezed == serialTracking ? _self.serialTracking : serialTracking // ignore: cast_nullable_to_non_nullable
as SerialTracking?,
  ));
}

}


/// Adds pattern-matching-related methods to [POSSerialProduct].
extension POSSerialProductPatterns on POSSerialProduct {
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

@optionalTypeArgs TResult maybeMap<TResult extends Object?>(TResult Function( _POSSerialProduct value)?  $default,{required TResult orElse(),}){
final _that = this;
switch (_that) {
case _POSSerialProduct() when $default != null:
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

@optionalTypeArgs TResult map<TResult extends Object?>(TResult Function( _POSSerialProduct value)  $default,){
final _that = this;
switch (_that) {
case _POSSerialProduct():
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

@optionalTypeArgs TResult? mapOrNull<TResult extends Object?>(TResult? Function( _POSSerialProduct value)?  $default,){
final _that = this;
switch (_that) {
case _POSSerialProduct() when $default != null:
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

@optionalTypeArgs TResult maybeWhen<TResult extends Object?>(TResult Function(@JsonKey(name: 'product_id')  String productId, @JsonKey(name: 'serial_tracking', unknownEnumValue: JsonKey.nullForUndefinedEnumValue)  SerialTracking? serialTracking)?  $default,{required TResult orElse(),}) {final _that = this;
switch (_that) {
case _POSSerialProduct() when $default != null:
return $default(_that.productId,_that.serialTracking);case _:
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

@optionalTypeArgs TResult when<TResult extends Object?>(TResult Function(@JsonKey(name: 'product_id')  String productId, @JsonKey(name: 'serial_tracking', unknownEnumValue: JsonKey.nullForUndefinedEnumValue)  SerialTracking? serialTracking)  $default,) {final _that = this;
switch (_that) {
case _POSSerialProduct():
return $default(_that.productId,_that.serialTracking);case _:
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

@optionalTypeArgs TResult? whenOrNull<TResult extends Object?>(TResult? Function(@JsonKey(name: 'product_id')  String productId, @JsonKey(name: 'serial_tracking', unknownEnumValue: JsonKey.nullForUndefinedEnumValue)  SerialTracking? serialTracking)?  $default,) {final _that = this;
switch (_that) {
case _POSSerialProduct() when $default != null:
return $default(_that.productId,_that.serialTracking);case _:
  return null;

}
}

}

/// @nodoc
@JsonSerializable()

class _POSSerialProduct implements POSSerialProduct {
  const _POSSerialProduct({@JsonKey(name: 'product_id') required this.productId, @JsonKey(name: 'serial_tracking', unknownEnumValue: JsonKey.nullForUndefinedEnumValue) this.serialTracking});
  factory _POSSerialProduct.fromJson(Map<String, dynamic> json) => _$POSSerialProductFromJson(json);

@override@JsonKey(name: 'product_id') final  String productId;
@override@JsonKey(name: 'serial_tracking', unknownEnumValue: JsonKey.nullForUndefinedEnumValue) final  SerialTracking? serialTracking;

/// Create a copy of POSSerialProduct
/// with the given fields replaced by the non-null parameter values.
@override @JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
_$POSSerialProductCopyWith<_POSSerialProduct> get copyWith => __$POSSerialProductCopyWithImpl<_POSSerialProduct>(this, _$identity);

@override
Map<String, dynamic> toJson() {
  return _$POSSerialProductToJson(this, );
}

@override
bool operator ==(Object other) {
    return identical(this, other) || (other.runtimeType == runtimeType&&other is _POSSerialProduct&&(identical(other.productId, productId) || other.productId == productId)&&(identical(other.serialTracking, serialTracking) || other.serialTracking == serialTracking));
}

@JsonKey(includeFromJson: false, includeToJson: false)
@override
int get hashCode {
    return Object.hash(runtimeType,productId,serialTracking);
}

@override
String toString() {
    return 'POSSerialProduct(productId: $productId, serialTracking: $serialTracking)';
}


}

/// @nodoc
abstract mixin class _$POSSerialProductCopyWith<$Res> implements $POSSerialProductCopyWith<$Res> {
  factory _$POSSerialProductCopyWith(_POSSerialProduct value, $Res Function(_POSSerialProduct) _then) = __$POSSerialProductCopyWithImpl;
@override @useResult
$Res call({
@JsonKey(name: 'product_id') String productId,@JsonKey(name: 'serial_tracking', unknownEnumValue: JsonKey.nullForUndefinedEnumValue) SerialTracking? serialTracking
});




}
/// @nodoc
class __$POSSerialProductCopyWithImpl<$Res>
    implements _$POSSerialProductCopyWith<$Res> {
  __$POSSerialProductCopyWithImpl(this._self, this._then);

  final _POSSerialProduct _self;
  final $Res Function(_POSSerialProduct) _then;

/// Create a copy of POSSerialProduct
/// with the given fields replaced by the non-null parameter values.
@override @pragma('vm:prefer-inline') $Res call({Object? productId = null,Object? serialTracking = freezed,}) {
  return _then(_POSSerialProduct(
productId: null == productId ? _self.productId : productId // ignore: cast_nullable_to_non_nullable
as String,serialTracking: freezed == serialTracking ? _self.serialTracking : serialTracking // ignore: cast_nullable_to_non_nullable
as SerialTracking?,
  ));
}


}


/// @nodoc
mixin _$POSSerialBundleComponent {

@JsonKey(name: 'product_id') String get productId; String get name;@JsonKey(name: 'serial_tracking', unknownEnumValue: JsonKey.nullForUndefinedEnumValue) SerialTracking? get serialTracking; num get quantity;
/// Create a copy of POSSerialBundleComponent
/// with the given fields replaced by the non-null parameter values.
@JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
$POSSerialBundleComponentCopyWith<POSSerialBundleComponent> get copyWith => _$POSSerialBundleComponentCopyWithImpl<POSSerialBundleComponent>(this as POSSerialBundleComponent, _$identity);

  /// Serializes this POSSerialBundleComponent to a JSON map.
  Map<String, dynamic> toJson();


@override
bool operator ==(Object other) {
  final _this = this as POSSerialBundleComponent;
  return identical(this, other) || (other.runtimeType == runtimeType&&other is POSSerialBundleComponent&&(identical(other.productId, _this.productId) || other.productId == _this.productId)&&(identical(other.name, _this.name) || other.name == _this.name)&&(identical(other.serialTracking, _this.serialTracking) || other.serialTracking == _this.serialTracking)&&(identical(other.quantity, _this.quantity) || other.quantity == _this.quantity));
}

@JsonKey(includeFromJson: false, includeToJson: false)
@override
int get hashCode {
  final _this = this as POSSerialBundleComponent;
  return Object.hash(runtimeType,_this.productId,_this.name,_this.serialTracking,_this.quantity);
}

@override
String toString() {
  final _this = this as POSSerialBundleComponent;
  return 'POSSerialBundleComponent(productId: ${_this.productId}, name: ${_this.name}, serialTracking: ${_this.serialTracking}, quantity: ${_this.quantity})';
}


}

/// @nodoc
abstract mixin class $POSSerialBundleComponentCopyWith<$Res>  {
  factory $POSSerialBundleComponentCopyWith(POSSerialBundleComponent value, $Res Function(POSSerialBundleComponent) _then) = _$POSSerialBundleComponentCopyWithImpl;
@useResult
$Res call({
@JsonKey(name: 'product_id') String productId, String name,@JsonKey(name: 'serial_tracking', unknownEnumValue: JsonKey.nullForUndefinedEnumValue) SerialTracking? serialTracking, num quantity
});




}
/// @nodoc
class _$POSSerialBundleComponentCopyWithImpl<$Res>
    implements $POSSerialBundleComponentCopyWith<$Res> {
  _$POSSerialBundleComponentCopyWithImpl(this._self, this._then);

  final POSSerialBundleComponent _self;
  final $Res Function(POSSerialBundleComponent) _then;

/// Create a copy of POSSerialBundleComponent
/// with the given fields replaced by the non-null parameter values.
@pragma('vm:prefer-inline') @override $Res call({Object? productId = null,Object? name = null,Object? serialTracking = freezed,Object? quantity = null,}) {
  return _then(POSSerialBundleComponent(
productId: null == productId ? _self.productId : productId // ignore: cast_nullable_to_non_nullable
as String,name: null == name ? _self.name : name // ignore: cast_nullable_to_non_nullable
as String,serialTracking: freezed == serialTracking ? _self.serialTracking : serialTracking // ignore: cast_nullable_to_non_nullable
as SerialTracking?,quantity: null == quantity ? _self.quantity : quantity // ignore: cast_nullable_to_non_nullable
as num,
  ));
}

}


/// Adds pattern-matching-related methods to [POSSerialBundleComponent].
extension POSSerialBundleComponentPatterns on POSSerialBundleComponent {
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

@optionalTypeArgs TResult maybeMap<TResult extends Object?>(TResult Function( _POSSerialBundleComponent value)?  $default,{required TResult orElse(),}){
final _that = this;
switch (_that) {
case _POSSerialBundleComponent() when $default != null:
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

@optionalTypeArgs TResult map<TResult extends Object?>(TResult Function( _POSSerialBundleComponent value)  $default,){
final _that = this;
switch (_that) {
case _POSSerialBundleComponent():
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

@optionalTypeArgs TResult? mapOrNull<TResult extends Object?>(TResult? Function( _POSSerialBundleComponent value)?  $default,){
final _that = this;
switch (_that) {
case _POSSerialBundleComponent() when $default != null:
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

@optionalTypeArgs TResult maybeWhen<TResult extends Object?>(TResult Function(@JsonKey(name: 'product_id')  String productId,  String name, @JsonKey(name: 'serial_tracking', unknownEnumValue: JsonKey.nullForUndefinedEnumValue)  SerialTracking? serialTracking,  num quantity)?  $default,{required TResult orElse(),}) {final _that = this;
switch (_that) {
case _POSSerialBundleComponent() when $default != null:
return $default(_that.productId,_that.name,_that.serialTracking,_that.quantity);case _:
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

@optionalTypeArgs TResult when<TResult extends Object?>(TResult Function(@JsonKey(name: 'product_id')  String productId,  String name, @JsonKey(name: 'serial_tracking', unknownEnumValue: JsonKey.nullForUndefinedEnumValue)  SerialTracking? serialTracking,  num quantity)  $default,) {final _that = this;
switch (_that) {
case _POSSerialBundleComponent():
return $default(_that.productId,_that.name,_that.serialTracking,_that.quantity);case _:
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

@optionalTypeArgs TResult? whenOrNull<TResult extends Object?>(TResult? Function(@JsonKey(name: 'product_id')  String productId,  String name, @JsonKey(name: 'serial_tracking', unknownEnumValue: JsonKey.nullForUndefinedEnumValue)  SerialTracking? serialTracking,  num quantity)?  $default,) {final _that = this;
switch (_that) {
case _POSSerialBundleComponent() when $default != null:
return $default(_that.productId,_that.name,_that.serialTracking,_that.quantity);case _:
  return null;

}
}

}

/// @nodoc
@JsonSerializable()

class _POSSerialBundleComponent implements POSSerialBundleComponent {
  const _POSSerialBundleComponent({@JsonKey(name: 'product_id') required this.productId, this.name = '', @JsonKey(name: 'serial_tracking', unknownEnumValue: JsonKey.nullForUndefinedEnumValue) this.serialTracking, required this.quantity});
  factory _POSSerialBundleComponent.fromJson(Map<String, dynamic> json) => _$POSSerialBundleComponentFromJson(json);

@override@JsonKey(name: 'product_id') final  String productId;
@override@JsonKey() final  String name;
@override@JsonKey(name: 'serial_tracking', unknownEnumValue: JsonKey.nullForUndefinedEnumValue) final  SerialTracking? serialTracking;
@override final  num quantity;

/// Create a copy of POSSerialBundleComponent
/// with the given fields replaced by the non-null parameter values.
@override @JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
_$POSSerialBundleComponentCopyWith<_POSSerialBundleComponent> get copyWith => __$POSSerialBundleComponentCopyWithImpl<_POSSerialBundleComponent>(this, _$identity);

@override
Map<String, dynamic> toJson() {
  return _$POSSerialBundleComponentToJson(this, );
}

@override
bool operator ==(Object other) {
    return identical(this, other) || (other.runtimeType == runtimeType&&other is _POSSerialBundleComponent&&(identical(other.productId, productId) || other.productId == productId)&&(identical(other.name, name) || other.name == name)&&(identical(other.serialTracking, serialTracking) || other.serialTracking == serialTracking)&&(identical(other.quantity, quantity) || other.quantity == quantity));
}

@JsonKey(includeFromJson: false, includeToJson: false)
@override
int get hashCode {
    return Object.hash(runtimeType,productId,name,serialTracking,quantity);
}

@override
String toString() {
    return 'POSSerialBundleComponent(productId: $productId, name: $name, serialTracking: $serialTracking, quantity: $quantity)';
}


}

/// @nodoc
abstract mixin class _$POSSerialBundleComponentCopyWith<$Res> implements $POSSerialBundleComponentCopyWith<$Res> {
  factory _$POSSerialBundleComponentCopyWith(_POSSerialBundleComponent value, $Res Function(_POSSerialBundleComponent) _then) = __$POSSerialBundleComponentCopyWithImpl;
@override @useResult
$Res call({
@JsonKey(name: 'product_id') String productId, String name,@JsonKey(name: 'serial_tracking', unknownEnumValue: JsonKey.nullForUndefinedEnumValue) SerialTracking? serialTracking, num quantity
});




}
/// @nodoc
class __$POSSerialBundleComponentCopyWithImpl<$Res>
    implements _$POSSerialBundleComponentCopyWith<$Res> {
  __$POSSerialBundleComponentCopyWithImpl(this._self, this._then);

  final _POSSerialBundleComponent _self;
  final $Res Function(_POSSerialBundleComponent) _then;

/// Create a copy of POSSerialBundleComponent
/// with the given fields replaced by the non-null parameter values.
@override @pragma('vm:prefer-inline') $Res call({Object? productId = null,Object? name = null,Object? serialTracking = freezed,Object? quantity = null,}) {
  return _then(_POSSerialBundleComponent(
productId: null == productId ? _self.productId : productId // ignore: cast_nullable_to_non_nullable
as String,name: null == name ? _self.name : name // ignore: cast_nullable_to_non_nullable
as String,serialTracking: freezed == serialTracking ? _self.serialTracking : serialTracking // ignore: cast_nullable_to_non_nullable
as SerialTracking?,quantity: null == quantity ? _self.quantity : quantity // ignore: cast_nullable_to_non_nullable
as num,
  ));
}


}


/// @nodoc
mixin _$POSSerialBundle {

@JsonKey(name: 'product_id') String get productId; List<POSSerialBundleComponent> get components;
/// Create a copy of POSSerialBundle
/// with the given fields replaced by the non-null parameter values.
@JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
$POSSerialBundleCopyWith<POSSerialBundle> get copyWith => _$POSSerialBundleCopyWithImpl<POSSerialBundle>(this as POSSerialBundle, _$identity);

  /// Serializes this POSSerialBundle to a JSON map.
  Map<String, dynamic> toJson();


@override
bool operator ==(Object other) {
  final _this = this as POSSerialBundle;
  return identical(this, other) || (other.runtimeType == runtimeType&&other is POSSerialBundle&&(identical(other.productId, _this.productId) || other.productId == _this.productId)&&const DeepCollectionEquality().equals(other.components, _this.components));
}

@JsonKey(includeFromJson: false, includeToJson: false)
@override
int get hashCode {
  final _this = this as POSSerialBundle;
  return Object.hash(runtimeType,_this.productId,const DeepCollectionEquality().hash(_this.components));
}

@override
String toString() {
  final _this = this as POSSerialBundle;
  return 'POSSerialBundle(productId: ${_this.productId}, components: ${_this.components})';
}


}

/// @nodoc
abstract mixin class $POSSerialBundleCopyWith<$Res>  {
  factory $POSSerialBundleCopyWith(POSSerialBundle value, $Res Function(POSSerialBundle) _then) = _$POSSerialBundleCopyWithImpl;
@useResult
$Res call({
@JsonKey(name: 'product_id') String productId, List<POSSerialBundleComponent> components
});




}
/// @nodoc
class _$POSSerialBundleCopyWithImpl<$Res>
    implements $POSSerialBundleCopyWith<$Res> {
  _$POSSerialBundleCopyWithImpl(this._self, this._then);

  final POSSerialBundle _self;
  final $Res Function(POSSerialBundle) _then;

/// Create a copy of POSSerialBundle
/// with the given fields replaced by the non-null parameter values.
@pragma('vm:prefer-inline') @override $Res call({Object? productId = null,Object? components = null,}) {
  return _then(POSSerialBundle(
productId: null == productId ? _self.productId : productId // ignore: cast_nullable_to_non_nullable
as String,components: null == components ? _self.components : components // ignore: cast_nullable_to_non_nullable
as List<POSSerialBundleComponent>,
  ));
}

}


/// Adds pattern-matching-related methods to [POSSerialBundle].
extension POSSerialBundlePatterns on POSSerialBundle {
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

@optionalTypeArgs TResult maybeMap<TResult extends Object?>(TResult Function( _POSSerialBundle value)?  $default,{required TResult orElse(),}){
final _that = this;
switch (_that) {
case _POSSerialBundle() when $default != null:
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

@optionalTypeArgs TResult map<TResult extends Object?>(TResult Function( _POSSerialBundle value)  $default,){
final _that = this;
switch (_that) {
case _POSSerialBundle():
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

@optionalTypeArgs TResult? mapOrNull<TResult extends Object?>(TResult? Function( _POSSerialBundle value)?  $default,){
final _that = this;
switch (_that) {
case _POSSerialBundle() when $default != null:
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

@optionalTypeArgs TResult maybeWhen<TResult extends Object?>(TResult Function(@JsonKey(name: 'product_id')  String productId,  List<POSSerialBundleComponent> components)?  $default,{required TResult orElse(),}) {final _that = this;
switch (_that) {
case _POSSerialBundle() when $default != null:
return $default(_that.productId,_that.components);case _:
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

@optionalTypeArgs TResult when<TResult extends Object?>(TResult Function(@JsonKey(name: 'product_id')  String productId,  List<POSSerialBundleComponent> components)  $default,) {final _that = this;
switch (_that) {
case _POSSerialBundle():
return $default(_that.productId,_that.components);case _:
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

@optionalTypeArgs TResult? whenOrNull<TResult extends Object?>(TResult? Function(@JsonKey(name: 'product_id')  String productId,  List<POSSerialBundleComponent> components)?  $default,) {final _that = this;
switch (_that) {
case _POSSerialBundle() when $default != null:
return $default(_that.productId,_that.components);case _:
  return null;

}
}

}

/// @nodoc

@JsonSerializable(explicitToJson: true)
class _POSSerialBundle implements POSSerialBundle {
  const _POSSerialBundle({@JsonKey(name: 'product_id') required this.productId,  List<POSSerialBundleComponent> components = const <POSSerialBundleComponent>[]}): _components = components;
  factory _POSSerialBundle.fromJson(Map<String, dynamic> json) => _$POSSerialBundleFromJson(json);

@override@JsonKey(name: 'product_id') final  String productId;
 final  List<POSSerialBundleComponent> _components;
@override@JsonKey() List<POSSerialBundleComponent> get components {
  if (_components is EqualUnmodifiableListView) return _components;
  // ignore: implicit_dynamic_type
  return EqualUnmodifiableListView(_components);
}


/// Create a copy of POSSerialBundle
/// with the given fields replaced by the non-null parameter values.
@override @JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
_$POSSerialBundleCopyWith<_POSSerialBundle> get copyWith => __$POSSerialBundleCopyWithImpl<_POSSerialBundle>(this, _$identity);

@override
Map<String, dynamic> toJson() {
  return _$POSSerialBundleToJson(this, );
}

@override
bool operator ==(Object other) {
    return identical(this, other) || (other.runtimeType == runtimeType&&other is _POSSerialBundle&&(identical(other.productId, productId) || other.productId == productId)&&const DeepCollectionEquality().equals(other.components, _components));
}

@JsonKey(includeFromJson: false, includeToJson: false)
@override
int get hashCode {
    return Object.hash(runtimeType,productId,const DeepCollectionEquality().hash(_components));
}

@override
String toString() {
    return 'POSSerialBundle(productId: $productId, components: $components)';
}


}

/// @nodoc
abstract mixin class _$POSSerialBundleCopyWith<$Res> implements $POSSerialBundleCopyWith<$Res> {
  factory _$POSSerialBundleCopyWith(_POSSerialBundle value, $Res Function(_POSSerialBundle) _then) = __$POSSerialBundleCopyWithImpl;
@override @useResult
$Res call({
@JsonKey(name: 'product_id') String productId, List<POSSerialBundleComponent> components
});




}
/// @nodoc
class __$POSSerialBundleCopyWithImpl<$Res>
    implements _$POSSerialBundleCopyWith<$Res> {
  __$POSSerialBundleCopyWithImpl(this._self, this._then);

  final _POSSerialBundle _self;
  final $Res Function(_POSSerialBundle) _then;

/// Create a copy of POSSerialBundle
/// with the given fields replaced by the non-null parameter values.
@override @pragma('vm:prefer-inline') $Res call({Object? productId = null,Object? components = null,}) {
  return _then(_POSSerialBundle(
productId: null == productId ? _self.productId : productId // ignore: cast_nullable_to_non_nullable
as String,components: null == components ? _self._components : components // ignore: cast_nullable_to_non_nullable
as List<POSSerialBundleComponent>,
  ));
}


}


/// @nodoc
mixin _$POSSerialSyncResponse {

/// false while the add-on is off: the lists are empty and the till drops its cache.
 bool get enabled;/// The warehouse the list is about (the one asked for, or the outlet's default).
@JsonKey(name: 'warehouse_id') String get warehouseId;@JsonKey(name: 'serial_numbers') List<POSSerialNumber> get serialNumbers;@JsonKey(name: 'removed_ids') List<String> get removedIds; List<POSSerialProduct> get products; List<POSSerialBundle> get bundles;/// RFC3339; the `since` of the next read.
@JsonKey(name: 'synced_at') String get syncedAt;
/// Create a copy of POSSerialSyncResponse
/// with the given fields replaced by the non-null parameter values.
@JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
$POSSerialSyncResponseCopyWith<POSSerialSyncResponse> get copyWith => _$POSSerialSyncResponseCopyWithImpl<POSSerialSyncResponse>(this as POSSerialSyncResponse, _$identity);

  /// Serializes this POSSerialSyncResponse to a JSON map.
  Map<String, dynamic> toJson();


@override
bool operator ==(Object other) {
  final _this = this as POSSerialSyncResponse;
  return identical(this, other) || (other.runtimeType == runtimeType&&other is POSSerialSyncResponse&&(identical(other.enabled, _this.enabled) || other.enabled == _this.enabled)&&(identical(other.warehouseId, _this.warehouseId) || other.warehouseId == _this.warehouseId)&&const DeepCollectionEquality().equals(other.serialNumbers, _this.serialNumbers)&&const DeepCollectionEquality().equals(other.removedIds, _this.removedIds)&&const DeepCollectionEquality().equals(other.products, _this.products)&&const DeepCollectionEquality().equals(other.bundles, _this.bundles)&&(identical(other.syncedAt, _this.syncedAt) || other.syncedAt == _this.syncedAt));
}

@JsonKey(includeFromJson: false, includeToJson: false)
@override
int get hashCode {
  final _this = this as POSSerialSyncResponse;
  return Object.hash(runtimeType,_this.enabled,_this.warehouseId,const DeepCollectionEquality().hash(_this.serialNumbers),const DeepCollectionEquality().hash(_this.removedIds),const DeepCollectionEquality().hash(_this.products),const DeepCollectionEquality().hash(_this.bundles),_this.syncedAt);
}

@override
String toString() {
  final _this = this as POSSerialSyncResponse;
  return 'POSSerialSyncResponse(enabled: ${_this.enabled}, warehouseId: ${_this.warehouseId}, serialNumbers: ${_this.serialNumbers}, removedIds: ${_this.removedIds}, products: ${_this.products}, bundles: ${_this.bundles}, syncedAt: ${_this.syncedAt})';
}


}

/// @nodoc
abstract mixin class $POSSerialSyncResponseCopyWith<$Res>  {
  factory $POSSerialSyncResponseCopyWith(POSSerialSyncResponse value, $Res Function(POSSerialSyncResponse) _then) = _$POSSerialSyncResponseCopyWithImpl;
@useResult
$Res call({
 bool enabled,@JsonKey(name: 'warehouse_id') String warehouseId,@JsonKey(name: 'serial_numbers') List<POSSerialNumber> serialNumbers,@JsonKey(name: 'removed_ids') List<String> removedIds, List<POSSerialProduct> products, List<POSSerialBundle> bundles,@JsonKey(name: 'synced_at') String syncedAt
});




}
/// @nodoc
class _$POSSerialSyncResponseCopyWithImpl<$Res>
    implements $POSSerialSyncResponseCopyWith<$Res> {
  _$POSSerialSyncResponseCopyWithImpl(this._self, this._then);

  final POSSerialSyncResponse _self;
  final $Res Function(POSSerialSyncResponse) _then;

/// Create a copy of POSSerialSyncResponse
/// with the given fields replaced by the non-null parameter values.
@pragma('vm:prefer-inline') @override $Res call({Object? enabled = null,Object? warehouseId = null,Object? serialNumbers = null,Object? removedIds = null,Object? products = null,Object? bundles = null,Object? syncedAt = null,}) {
  return _then(POSSerialSyncResponse(
enabled: null == enabled ? _self.enabled : enabled // ignore: cast_nullable_to_non_nullable
as bool,warehouseId: null == warehouseId ? _self.warehouseId : warehouseId // ignore: cast_nullable_to_non_nullable
as String,serialNumbers: null == serialNumbers ? _self.serialNumbers : serialNumbers // ignore: cast_nullable_to_non_nullable
as List<POSSerialNumber>,removedIds: null == removedIds ? _self.removedIds : removedIds // ignore: cast_nullable_to_non_nullable
as List<String>,products: null == products ? _self.products : products // ignore: cast_nullable_to_non_nullable
as List<POSSerialProduct>,bundles: null == bundles ? _self.bundles : bundles // ignore: cast_nullable_to_non_nullable
as List<POSSerialBundle>,syncedAt: null == syncedAt ? _self.syncedAt : syncedAt // ignore: cast_nullable_to_non_nullable
as String,
  ));
}

}


/// Adds pattern-matching-related methods to [POSSerialSyncResponse].
extension POSSerialSyncResponsePatterns on POSSerialSyncResponse {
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

@optionalTypeArgs TResult maybeMap<TResult extends Object?>(TResult Function( _POSSerialSyncResponse value)?  $default,{required TResult orElse(),}){
final _that = this;
switch (_that) {
case _POSSerialSyncResponse() when $default != null:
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

@optionalTypeArgs TResult map<TResult extends Object?>(TResult Function( _POSSerialSyncResponse value)  $default,){
final _that = this;
switch (_that) {
case _POSSerialSyncResponse():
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

@optionalTypeArgs TResult? mapOrNull<TResult extends Object?>(TResult? Function( _POSSerialSyncResponse value)?  $default,){
final _that = this;
switch (_that) {
case _POSSerialSyncResponse() when $default != null:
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

@optionalTypeArgs TResult maybeWhen<TResult extends Object?>(TResult Function( bool enabled, @JsonKey(name: 'warehouse_id')  String warehouseId, @JsonKey(name: 'serial_numbers')  List<POSSerialNumber> serialNumbers, @JsonKey(name: 'removed_ids')  List<String> removedIds,  List<POSSerialProduct> products,  List<POSSerialBundle> bundles, @JsonKey(name: 'synced_at')  String syncedAt)?  $default,{required TResult orElse(),}) {final _that = this;
switch (_that) {
case _POSSerialSyncResponse() when $default != null:
return $default(_that.enabled,_that.warehouseId,_that.serialNumbers,_that.removedIds,_that.products,_that.bundles,_that.syncedAt);case _:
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

@optionalTypeArgs TResult when<TResult extends Object?>(TResult Function( bool enabled, @JsonKey(name: 'warehouse_id')  String warehouseId, @JsonKey(name: 'serial_numbers')  List<POSSerialNumber> serialNumbers, @JsonKey(name: 'removed_ids')  List<String> removedIds,  List<POSSerialProduct> products,  List<POSSerialBundle> bundles, @JsonKey(name: 'synced_at')  String syncedAt)  $default,) {final _that = this;
switch (_that) {
case _POSSerialSyncResponse():
return $default(_that.enabled,_that.warehouseId,_that.serialNumbers,_that.removedIds,_that.products,_that.bundles,_that.syncedAt);case _:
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

@optionalTypeArgs TResult? whenOrNull<TResult extends Object?>(TResult? Function( bool enabled, @JsonKey(name: 'warehouse_id')  String warehouseId, @JsonKey(name: 'serial_numbers')  List<POSSerialNumber> serialNumbers, @JsonKey(name: 'removed_ids')  List<String> removedIds,  List<POSSerialProduct> products,  List<POSSerialBundle> bundles, @JsonKey(name: 'synced_at')  String syncedAt)?  $default,) {final _that = this;
switch (_that) {
case _POSSerialSyncResponse() when $default != null:
return $default(_that.enabled,_that.warehouseId,_that.serialNumbers,_that.removedIds,_that.products,_that.bundles,_that.syncedAt);case _:
  return null;

}
}

}

/// @nodoc

@JsonSerializable(explicitToJson: true)
class _POSSerialSyncResponse implements POSSerialSyncResponse {
  const _POSSerialSyncResponse({this.enabled = false, @JsonKey(name: 'warehouse_id') this.warehouseId = '', @JsonKey(name: 'serial_numbers')  List<POSSerialNumber> serialNumbers = const <POSSerialNumber>[], @JsonKey(name: 'removed_ids')  List<String> removedIds = const <String>[],  List<POSSerialProduct> products = const <POSSerialProduct>[],  List<POSSerialBundle> bundles = const <POSSerialBundle>[], @JsonKey(name: 'synced_at') this.syncedAt = ''}): _serialNumbers = serialNumbers,_removedIds = removedIds,_products = products,_bundles = bundles;
  factory _POSSerialSyncResponse.fromJson(Map<String, dynamic> json) => _$POSSerialSyncResponseFromJson(json);

/// false while the add-on is off: the lists are empty and the till drops its cache.
@override@JsonKey() final  bool enabled;
/// The warehouse the list is about (the one asked for, or the outlet's default).
@override@JsonKey(name: 'warehouse_id') final  String warehouseId;
 final  List<POSSerialNumber> _serialNumbers;
@override@JsonKey(name: 'serial_numbers') List<POSSerialNumber> get serialNumbers {
  if (_serialNumbers is EqualUnmodifiableListView) return _serialNumbers;
  // ignore: implicit_dynamic_type
  return EqualUnmodifiableListView(_serialNumbers);
}

 final  List<String> _removedIds;
@override@JsonKey(name: 'removed_ids') List<String> get removedIds {
  if (_removedIds is EqualUnmodifiableListView) return _removedIds;
  // ignore: implicit_dynamic_type
  return EqualUnmodifiableListView(_removedIds);
}

 final  List<POSSerialProduct> _products;
@override@JsonKey() List<POSSerialProduct> get products {
  if (_products is EqualUnmodifiableListView) return _products;
  // ignore: implicit_dynamic_type
  return EqualUnmodifiableListView(_products);
}

 final  List<POSSerialBundle> _bundles;
@override@JsonKey() List<POSSerialBundle> get bundles {
  if (_bundles is EqualUnmodifiableListView) return _bundles;
  // ignore: implicit_dynamic_type
  return EqualUnmodifiableListView(_bundles);
}

/// RFC3339; the `since` of the next read.
@override@JsonKey(name: 'synced_at') final  String syncedAt;

/// Create a copy of POSSerialSyncResponse
/// with the given fields replaced by the non-null parameter values.
@override @JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
_$POSSerialSyncResponseCopyWith<_POSSerialSyncResponse> get copyWith => __$POSSerialSyncResponseCopyWithImpl<_POSSerialSyncResponse>(this, _$identity);

@override
Map<String, dynamic> toJson() {
  return _$POSSerialSyncResponseToJson(this, );
}

@override
bool operator ==(Object other) {
    return identical(this, other) || (other.runtimeType == runtimeType&&other is _POSSerialSyncResponse&&(identical(other.enabled, enabled) || other.enabled == enabled)&&(identical(other.warehouseId, warehouseId) || other.warehouseId == warehouseId)&&const DeepCollectionEquality().equals(other.serialNumbers, _serialNumbers)&&const DeepCollectionEquality().equals(other.removedIds, _removedIds)&&const DeepCollectionEquality().equals(other.products, _products)&&const DeepCollectionEquality().equals(other.bundles, _bundles)&&(identical(other.syncedAt, syncedAt) || other.syncedAt == syncedAt));
}

@JsonKey(includeFromJson: false, includeToJson: false)
@override
int get hashCode {
    return Object.hash(runtimeType,enabled,warehouseId,const DeepCollectionEquality().hash(_serialNumbers),const DeepCollectionEquality().hash(_removedIds),const DeepCollectionEquality().hash(_products),const DeepCollectionEquality().hash(_bundles),syncedAt);
}

@override
String toString() {
    return 'POSSerialSyncResponse(enabled: $enabled, warehouseId: $warehouseId, serialNumbers: $serialNumbers, removedIds: $removedIds, products: $products, bundles: $bundles, syncedAt: $syncedAt)';
}


}

/// @nodoc
abstract mixin class _$POSSerialSyncResponseCopyWith<$Res> implements $POSSerialSyncResponseCopyWith<$Res> {
  factory _$POSSerialSyncResponseCopyWith(_POSSerialSyncResponse value, $Res Function(_POSSerialSyncResponse) _then) = __$POSSerialSyncResponseCopyWithImpl;
@override @useResult
$Res call({
 bool enabled,@JsonKey(name: 'warehouse_id') String warehouseId,@JsonKey(name: 'serial_numbers') List<POSSerialNumber> serialNumbers,@JsonKey(name: 'removed_ids') List<String> removedIds, List<POSSerialProduct> products, List<POSSerialBundle> bundles,@JsonKey(name: 'synced_at') String syncedAt
});




}
/// @nodoc
class __$POSSerialSyncResponseCopyWithImpl<$Res>
    implements _$POSSerialSyncResponseCopyWith<$Res> {
  __$POSSerialSyncResponseCopyWithImpl(this._self, this._then);

  final _POSSerialSyncResponse _self;
  final $Res Function(_POSSerialSyncResponse) _then;

/// Create a copy of POSSerialSyncResponse
/// with the given fields replaced by the non-null parameter values.
@override @pragma('vm:prefer-inline') $Res call({Object? enabled = null,Object? warehouseId = null,Object? serialNumbers = null,Object? removedIds = null,Object? products = null,Object? bundles = null,Object? syncedAt = null,}) {
  return _then(_POSSerialSyncResponse(
enabled: null == enabled ? _self.enabled : enabled // ignore: cast_nullable_to_non_nullable
as bool,warehouseId: null == warehouseId ? _self.warehouseId : warehouseId // ignore: cast_nullable_to_non_nullable
as String,serialNumbers: null == serialNumbers ? _self._serialNumbers : serialNumbers // ignore: cast_nullable_to_non_nullable
as List<POSSerialNumber>,removedIds: null == removedIds ? _self._removedIds : removedIds // ignore: cast_nullable_to_non_nullable
as List<String>,products: null == products ? _self._products : products // ignore: cast_nullable_to_non_nullable
as List<POSSerialProduct>,bundles: null == bundles ? _self._bundles : bundles // ignore: cast_nullable_to_non_nullable
as List<POSSerialBundle>,syncedAt: null == syncedAt ? _self.syncedAt : syncedAt // ignore: cast_nullable_to_non_nullable
as String,
  ));
}


}


/// @nodoc
mixin _$POSSerialWarning {

@JsonKey(name: 'line_no') int get lineNo;@JsonKey(name: 'product_id') String get productId; String get number; String get code;
/// Create a copy of POSSerialWarning
/// with the given fields replaced by the non-null parameter values.
@JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
$POSSerialWarningCopyWith<POSSerialWarning> get copyWith => _$POSSerialWarningCopyWithImpl<POSSerialWarning>(this as POSSerialWarning, _$identity);

  /// Serializes this POSSerialWarning to a JSON map.
  Map<String, dynamic> toJson();


@override
bool operator ==(Object other) {
  final _this = this as POSSerialWarning;
  return identical(this, other) || (other.runtimeType == runtimeType&&other is POSSerialWarning&&(identical(other.lineNo, _this.lineNo) || other.lineNo == _this.lineNo)&&(identical(other.productId, _this.productId) || other.productId == _this.productId)&&(identical(other.number, _this.number) || other.number == _this.number)&&(identical(other.code, _this.code) || other.code == _this.code));
}

@JsonKey(includeFromJson: false, includeToJson: false)
@override
int get hashCode {
  final _this = this as POSSerialWarning;
  return Object.hash(runtimeType,_this.lineNo,_this.productId,_this.number,_this.code);
}

@override
String toString() {
  final _this = this as POSSerialWarning;
  return 'POSSerialWarning(lineNo: ${_this.lineNo}, productId: ${_this.productId}, number: ${_this.number}, code: ${_this.code})';
}


}

/// @nodoc
abstract mixin class $POSSerialWarningCopyWith<$Res>  {
  factory $POSSerialWarningCopyWith(POSSerialWarning value, $Res Function(POSSerialWarning) _then) = _$POSSerialWarningCopyWithImpl;
@useResult
$Res call({
@JsonKey(name: 'line_no') int lineNo,@JsonKey(name: 'product_id') String productId, String number, String code
});




}
/// @nodoc
class _$POSSerialWarningCopyWithImpl<$Res>
    implements $POSSerialWarningCopyWith<$Res> {
  _$POSSerialWarningCopyWithImpl(this._self, this._then);

  final POSSerialWarning _self;
  final $Res Function(POSSerialWarning) _then;

/// Create a copy of POSSerialWarning
/// with the given fields replaced by the non-null parameter values.
@pragma('vm:prefer-inline') @override $Res call({Object? lineNo = null,Object? productId = null,Object? number = null,Object? code = null,}) {
  return _then(POSSerialWarning(
lineNo: null == lineNo ? _self.lineNo : lineNo // ignore: cast_nullable_to_non_nullable
as int,productId: null == productId ? _self.productId : productId // ignore: cast_nullable_to_non_nullable
as String,number: null == number ? _self.number : number // ignore: cast_nullable_to_non_nullable
as String,code: null == code ? _self.code : code // ignore: cast_nullable_to_non_nullable
as String,
  ));
}

}


/// Adds pattern-matching-related methods to [POSSerialWarning].
extension POSSerialWarningPatterns on POSSerialWarning {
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

@optionalTypeArgs TResult maybeMap<TResult extends Object?>(TResult Function( _POSSerialWarning value)?  $default,{required TResult orElse(),}){
final _that = this;
switch (_that) {
case _POSSerialWarning() when $default != null:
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

@optionalTypeArgs TResult map<TResult extends Object?>(TResult Function( _POSSerialWarning value)  $default,){
final _that = this;
switch (_that) {
case _POSSerialWarning():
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

@optionalTypeArgs TResult? mapOrNull<TResult extends Object?>(TResult? Function( _POSSerialWarning value)?  $default,){
final _that = this;
switch (_that) {
case _POSSerialWarning() when $default != null:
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

@optionalTypeArgs TResult maybeWhen<TResult extends Object?>(TResult Function(@JsonKey(name: 'line_no')  int lineNo, @JsonKey(name: 'product_id')  String productId,  String number,  String code)?  $default,{required TResult orElse(),}) {final _that = this;
switch (_that) {
case _POSSerialWarning() when $default != null:
return $default(_that.lineNo,_that.productId,_that.number,_that.code);case _:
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

@optionalTypeArgs TResult when<TResult extends Object?>(TResult Function(@JsonKey(name: 'line_no')  int lineNo, @JsonKey(name: 'product_id')  String productId,  String number,  String code)  $default,) {final _that = this;
switch (_that) {
case _POSSerialWarning():
return $default(_that.lineNo,_that.productId,_that.number,_that.code);case _:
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

@optionalTypeArgs TResult? whenOrNull<TResult extends Object?>(TResult? Function(@JsonKey(name: 'line_no')  int lineNo, @JsonKey(name: 'product_id')  String productId,  String number,  String code)?  $default,) {final _that = this;
switch (_that) {
case _POSSerialWarning() when $default != null:
return $default(_that.lineNo,_that.productId,_that.number,_that.code);case _:
  return null;

}
}

}

/// @nodoc
@JsonSerializable()

class _POSSerialWarning implements POSSerialWarning {
  const _POSSerialWarning({@JsonKey(name: 'line_no') required this.lineNo, @JsonKey(name: 'product_id') this.productId = '', required this.number, required this.code});
  factory _POSSerialWarning.fromJson(Map<String, dynamic> json) => _$POSSerialWarningFromJson(json);

@override@JsonKey(name: 'line_no') final  int lineNo;
@override@JsonKey(name: 'product_id') final  String productId;
@override final  String number;
@override final  String code;

/// Create a copy of POSSerialWarning
/// with the given fields replaced by the non-null parameter values.
@override @JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
_$POSSerialWarningCopyWith<_POSSerialWarning> get copyWith => __$POSSerialWarningCopyWithImpl<_POSSerialWarning>(this, _$identity);

@override
Map<String, dynamic> toJson() {
  return _$POSSerialWarningToJson(this, );
}

@override
bool operator ==(Object other) {
    return identical(this, other) || (other.runtimeType == runtimeType&&other is _POSSerialWarning&&(identical(other.lineNo, lineNo) || other.lineNo == lineNo)&&(identical(other.productId, productId) || other.productId == productId)&&(identical(other.number, number) || other.number == number)&&(identical(other.code, code) || other.code == code));
}

@JsonKey(includeFromJson: false, includeToJson: false)
@override
int get hashCode {
    return Object.hash(runtimeType,lineNo,productId,number,code);
}

@override
String toString() {
    return 'POSSerialWarning(lineNo: $lineNo, productId: $productId, number: $number, code: $code)';
}


}

/// @nodoc
abstract mixin class _$POSSerialWarningCopyWith<$Res> implements $POSSerialWarningCopyWith<$Res> {
  factory _$POSSerialWarningCopyWith(_POSSerialWarning value, $Res Function(_POSSerialWarning) _then) = __$POSSerialWarningCopyWithImpl;
@override @useResult
$Res call({
@JsonKey(name: 'line_no') int lineNo,@JsonKey(name: 'product_id') String productId, String number, String code
});




}
/// @nodoc
class __$POSSerialWarningCopyWithImpl<$Res>
    implements _$POSSerialWarningCopyWith<$Res> {
  __$POSSerialWarningCopyWithImpl(this._self, this._then);

  final _POSSerialWarning _self;
  final $Res Function(_POSSerialWarning) _then;

/// Create a copy of POSSerialWarning
/// with the given fields replaced by the non-null parameter values.
@override @pragma('vm:prefer-inline') $Res call({Object? lineNo = null,Object? productId = null,Object? number = null,Object? code = null,}) {
  return _then(_POSSerialWarning(
lineNo: null == lineNo ? _self.lineNo : lineNo // ignore: cast_nullable_to_non_nullable
as int,productId: null == productId ? _self.productId : productId // ignore: cast_nullable_to_non_nullable
as String,number: null == number ? _self.number : number // ignore: cast_nullable_to_non_nullable
as String,code: null == code ? _self.code : code // ignore: cast_nullable_to_non_nullable
as String,
  ));
}


}


/// @nodoc
mixin _$POSSerialAssignmentInput {

 String get number; num? get quantity;
/// Create a copy of POSSerialAssignmentInput
/// with the given fields replaced by the non-null parameter values.
@JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
$POSSerialAssignmentInputCopyWith<POSSerialAssignmentInput> get copyWith => _$POSSerialAssignmentInputCopyWithImpl<POSSerialAssignmentInput>(this as POSSerialAssignmentInput, _$identity);

  /// Serializes this POSSerialAssignmentInput to a JSON map.
  Map<String, dynamic> toJson();


@override
bool operator ==(Object other) {
  final _this = this as POSSerialAssignmentInput;
  return identical(this, other) || (other.runtimeType == runtimeType&&other is POSSerialAssignmentInput&&(identical(other.number, _this.number) || other.number == _this.number)&&(identical(other.quantity, _this.quantity) || other.quantity == _this.quantity));
}

@JsonKey(includeFromJson: false, includeToJson: false)
@override
int get hashCode {
  final _this = this as POSSerialAssignmentInput;
  return Object.hash(runtimeType,_this.number,_this.quantity);
}

@override
String toString() {
  final _this = this as POSSerialAssignmentInput;
  return 'POSSerialAssignmentInput(number: ${_this.number}, quantity: ${_this.quantity})';
}


}

/// @nodoc
abstract mixin class $POSSerialAssignmentInputCopyWith<$Res>  {
  factory $POSSerialAssignmentInputCopyWith(POSSerialAssignmentInput value, $Res Function(POSSerialAssignmentInput) _then) = _$POSSerialAssignmentInputCopyWithImpl;
@useResult
$Res call({
 String number, num? quantity
});




}
/// @nodoc
class _$POSSerialAssignmentInputCopyWithImpl<$Res>
    implements $POSSerialAssignmentInputCopyWith<$Res> {
  _$POSSerialAssignmentInputCopyWithImpl(this._self, this._then);

  final POSSerialAssignmentInput _self;
  final $Res Function(POSSerialAssignmentInput) _then;

/// Create a copy of POSSerialAssignmentInput
/// with the given fields replaced by the non-null parameter values.
@pragma('vm:prefer-inline') @override $Res call({Object? number = null,Object? quantity = freezed,}) {
  return _then(POSSerialAssignmentInput(
number: null == number ? _self.number : number // ignore: cast_nullable_to_non_nullable
as String,quantity: freezed == quantity ? _self.quantity : quantity // ignore: cast_nullable_to_non_nullable
as num?,
  ));
}

}


/// Adds pattern-matching-related methods to [POSSerialAssignmentInput].
extension POSSerialAssignmentInputPatterns on POSSerialAssignmentInput {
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

@optionalTypeArgs TResult maybeMap<TResult extends Object?>(TResult Function( _POSSerialAssignmentInput value)?  $default,{required TResult orElse(),}){
final _that = this;
switch (_that) {
case _POSSerialAssignmentInput() when $default != null:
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

@optionalTypeArgs TResult map<TResult extends Object?>(TResult Function( _POSSerialAssignmentInput value)  $default,){
final _that = this;
switch (_that) {
case _POSSerialAssignmentInput():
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

@optionalTypeArgs TResult? mapOrNull<TResult extends Object?>(TResult? Function( _POSSerialAssignmentInput value)?  $default,){
final _that = this;
switch (_that) {
case _POSSerialAssignmentInput() when $default != null:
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

@optionalTypeArgs TResult maybeWhen<TResult extends Object?>(TResult Function( String number,  num? quantity)?  $default,{required TResult orElse(),}) {final _that = this;
switch (_that) {
case _POSSerialAssignmentInput() when $default != null:
return $default(_that.number,_that.quantity);case _:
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

@optionalTypeArgs TResult when<TResult extends Object?>(TResult Function( String number,  num? quantity)  $default,) {final _that = this;
switch (_that) {
case _POSSerialAssignmentInput():
return $default(_that.number,_that.quantity);case _:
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

@optionalTypeArgs TResult? whenOrNull<TResult extends Object?>(TResult? Function( String number,  num? quantity)?  $default,) {final _that = this;
switch (_that) {
case _POSSerialAssignmentInput() when $default != null:
return $default(_that.number,_that.quantity);case _:
  return null;

}
}

}

/// @nodoc

@JsonSerializable(includeIfNull: false)
class _POSSerialAssignmentInput implements POSSerialAssignmentInput {
  const _POSSerialAssignmentInput({required this.number, this.quantity});
  factory _POSSerialAssignmentInput.fromJson(Map<String, dynamic> json) => _$POSSerialAssignmentInputFromJson(json);

@override final  String number;
@override final  num? quantity;

/// Create a copy of POSSerialAssignmentInput
/// with the given fields replaced by the non-null parameter values.
@override @JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
_$POSSerialAssignmentInputCopyWith<_POSSerialAssignmentInput> get copyWith => __$POSSerialAssignmentInputCopyWithImpl<_POSSerialAssignmentInput>(this, _$identity);

@override
Map<String, dynamic> toJson() {
  return _$POSSerialAssignmentInputToJson(this, );
}

@override
bool operator ==(Object other) {
    return identical(this, other) || (other.runtimeType == runtimeType&&other is _POSSerialAssignmentInput&&(identical(other.number, number) || other.number == number)&&(identical(other.quantity, quantity) || other.quantity == quantity));
}

@JsonKey(includeFromJson: false, includeToJson: false)
@override
int get hashCode {
    return Object.hash(runtimeType,number,quantity);
}

@override
String toString() {
    return 'POSSerialAssignmentInput(number: $number, quantity: $quantity)';
}


}

/// @nodoc
abstract mixin class _$POSSerialAssignmentInputCopyWith<$Res> implements $POSSerialAssignmentInputCopyWith<$Res> {
  factory _$POSSerialAssignmentInputCopyWith(_POSSerialAssignmentInput value, $Res Function(_POSSerialAssignmentInput) _then) = __$POSSerialAssignmentInputCopyWithImpl;
@override @useResult
$Res call({
 String number, num? quantity
});




}
/// @nodoc
class __$POSSerialAssignmentInputCopyWithImpl<$Res>
    implements _$POSSerialAssignmentInputCopyWith<$Res> {
  __$POSSerialAssignmentInputCopyWithImpl(this._self, this._then);

  final _POSSerialAssignmentInput _self;
  final $Res Function(_POSSerialAssignmentInput) _then;

/// Create a copy of POSSerialAssignmentInput
/// with the given fields replaced by the non-null parameter values.
@override @pragma('vm:prefer-inline') $Res call({Object? number = null,Object? quantity = freezed,}) {
  return _then(_POSSerialAssignmentInput(
number: null == number ? _self.number : number // ignore: cast_nullable_to_non_nullable
as String,quantity: freezed == quantity ? _self.quantity : quantity // ignore: cast_nullable_to_non_nullable
as num?,
  ));
}


}


/// @nodoc
mixin _$POSSerialAssignment {

@JsonKey(name: 'serial_number_id') String? get serialNumberId; String get number;/// Empty on the wire for a number not stored yet; that reads as `null`.
@JsonKey(unknownEnumValue: JsonKey.nullForUndefinedEnumValue) SerialTracking? get kind; num get quantity;@JsonKey(name: 'expiry_date') String? get expiryDate; String? get note;@JsonKey(name: 'filling_id') String? get fillingId;@JsonKey(name: 'product_id') String? get productId;@JsonKey(name: 'product_name') String? get productName;
/// Create a copy of POSSerialAssignment
/// with the given fields replaced by the non-null parameter values.
@JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
$POSSerialAssignmentCopyWith<POSSerialAssignment> get copyWith => _$POSSerialAssignmentCopyWithImpl<POSSerialAssignment>(this as POSSerialAssignment, _$identity);

  /// Serializes this POSSerialAssignment to a JSON map.
  Map<String, dynamic> toJson();


@override
bool operator ==(Object other) {
  final _this = this as POSSerialAssignment;
  return identical(this, other) || (other.runtimeType == runtimeType&&other is POSSerialAssignment&&(identical(other.serialNumberId, _this.serialNumberId) || other.serialNumberId == _this.serialNumberId)&&(identical(other.number, _this.number) || other.number == _this.number)&&(identical(other.kind, _this.kind) || other.kind == _this.kind)&&(identical(other.quantity, _this.quantity) || other.quantity == _this.quantity)&&(identical(other.expiryDate, _this.expiryDate) || other.expiryDate == _this.expiryDate)&&(identical(other.note, _this.note) || other.note == _this.note)&&(identical(other.fillingId, _this.fillingId) || other.fillingId == _this.fillingId)&&(identical(other.productId, _this.productId) || other.productId == _this.productId)&&(identical(other.productName, _this.productName) || other.productName == _this.productName));
}

@JsonKey(includeFromJson: false, includeToJson: false)
@override
int get hashCode {
  final _this = this as POSSerialAssignment;
  return Object.hash(runtimeType,_this.serialNumberId,_this.number,_this.kind,_this.quantity,_this.expiryDate,_this.note,_this.fillingId,_this.productId,_this.productName);
}

@override
String toString() {
  final _this = this as POSSerialAssignment;
  return 'POSSerialAssignment(serialNumberId: ${_this.serialNumberId}, number: ${_this.number}, kind: ${_this.kind}, quantity: ${_this.quantity}, expiryDate: ${_this.expiryDate}, note: ${_this.note}, fillingId: ${_this.fillingId}, productId: ${_this.productId}, productName: ${_this.productName})';
}


}

/// @nodoc
abstract mixin class $POSSerialAssignmentCopyWith<$Res>  {
  factory $POSSerialAssignmentCopyWith(POSSerialAssignment value, $Res Function(POSSerialAssignment) _then) = _$POSSerialAssignmentCopyWithImpl;
@useResult
$Res call({
@JsonKey(name: 'serial_number_id') String? serialNumberId, String number,@JsonKey(unknownEnumValue: JsonKey.nullForUndefinedEnumValue) SerialTracking? kind, num quantity,@JsonKey(name: 'expiry_date') String? expiryDate, String? note,@JsonKey(name: 'filling_id') String? fillingId,@JsonKey(name: 'product_id') String? productId,@JsonKey(name: 'product_name') String? productName
});




}
/// @nodoc
class _$POSSerialAssignmentCopyWithImpl<$Res>
    implements $POSSerialAssignmentCopyWith<$Res> {
  _$POSSerialAssignmentCopyWithImpl(this._self, this._then);

  final POSSerialAssignment _self;
  final $Res Function(POSSerialAssignment) _then;

/// Create a copy of POSSerialAssignment
/// with the given fields replaced by the non-null parameter values.
@pragma('vm:prefer-inline') @override $Res call({Object? serialNumberId = freezed,Object? number = null,Object? kind = freezed,Object? quantity = null,Object? expiryDate = freezed,Object? note = freezed,Object? fillingId = freezed,Object? productId = freezed,Object? productName = freezed,}) {
  return _then(POSSerialAssignment(
serialNumberId: freezed == serialNumberId ? _self.serialNumberId : serialNumberId // ignore: cast_nullable_to_non_nullable
as String?,number: null == number ? _self.number : number // ignore: cast_nullable_to_non_nullable
as String,kind: freezed == kind ? _self.kind : kind // ignore: cast_nullable_to_non_nullable
as SerialTracking?,quantity: null == quantity ? _self.quantity : quantity // ignore: cast_nullable_to_non_nullable
as num,expiryDate: freezed == expiryDate ? _self.expiryDate : expiryDate // ignore: cast_nullable_to_non_nullable
as String?,note: freezed == note ? _self.note : note // ignore: cast_nullable_to_non_nullable
as String?,fillingId: freezed == fillingId ? _self.fillingId : fillingId // ignore: cast_nullable_to_non_nullable
as String?,productId: freezed == productId ? _self.productId : productId // ignore: cast_nullable_to_non_nullable
as String?,productName: freezed == productName ? _self.productName : productName // ignore: cast_nullable_to_non_nullable
as String?,
  ));
}

}


/// Adds pattern-matching-related methods to [POSSerialAssignment].
extension POSSerialAssignmentPatterns on POSSerialAssignment {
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

@optionalTypeArgs TResult maybeMap<TResult extends Object?>(TResult Function( _POSSerialAssignment value)?  $default,{required TResult orElse(),}){
final _that = this;
switch (_that) {
case _POSSerialAssignment() when $default != null:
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

@optionalTypeArgs TResult map<TResult extends Object?>(TResult Function( _POSSerialAssignment value)  $default,){
final _that = this;
switch (_that) {
case _POSSerialAssignment():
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

@optionalTypeArgs TResult? mapOrNull<TResult extends Object?>(TResult? Function( _POSSerialAssignment value)?  $default,){
final _that = this;
switch (_that) {
case _POSSerialAssignment() when $default != null:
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

@optionalTypeArgs TResult maybeWhen<TResult extends Object?>(TResult Function(@JsonKey(name: 'serial_number_id')  String? serialNumberId,  String number, @JsonKey(unknownEnumValue: JsonKey.nullForUndefinedEnumValue)  SerialTracking? kind,  num quantity, @JsonKey(name: 'expiry_date')  String? expiryDate,  String? note, @JsonKey(name: 'filling_id')  String? fillingId, @JsonKey(name: 'product_id')  String? productId, @JsonKey(name: 'product_name')  String? productName)?  $default,{required TResult orElse(),}) {final _that = this;
switch (_that) {
case _POSSerialAssignment() when $default != null:
return $default(_that.serialNumberId,_that.number,_that.kind,_that.quantity,_that.expiryDate,_that.note,_that.fillingId,_that.productId,_that.productName);case _:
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

@optionalTypeArgs TResult when<TResult extends Object?>(TResult Function(@JsonKey(name: 'serial_number_id')  String? serialNumberId,  String number, @JsonKey(unknownEnumValue: JsonKey.nullForUndefinedEnumValue)  SerialTracking? kind,  num quantity, @JsonKey(name: 'expiry_date')  String? expiryDate,  String? note, @JsonKey(name: 'filling_id')  String? fillingId, @JsonKey(name: 'product_id')  String? productId, @JsonKey(name: 'product_name')  String? productName)  $default,) {final _that = this;
switch (_that) {
case _POSSerialAssignment():
return $default(_that.serialNumberId,_that.number,_that.kind,_that.quantity,_that.expiryDate,_that.note,_that.fillingId,_that.productId,_that.productName);case _:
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

@optionalTypeArgs TResult? whenOrNull<TResult extends Object?>(TResult? Function(@JsonKey(name: 'serial_number_id')  String? serialNumberId,  String number, @JsonKey(unknownEnumValue: JsonKey.nullForUndefinedEnumValue)  SerialTracking? kind,  num quantity, @JsonKey(name: 'expiry_date')  String? expiryDate,  String? note, @JsonKey(name: 'filling_id')  String? fillingId, @JsonKey(name: 'product_id')  String? productId, @JsonKey(name: 'product_name')  String? productName)?  $default,) {final _that = this;
switch (_that) {
case _POSSerialAssignment() when $default != null:
return $default(_that.serialNumberId,_that.number,_that.kind,_that.quantity,_that.expiryDate,_that.note,_that.fillingId,_that.productId,_that.productName);case _:
  return null;

}
}

}

/// @nodoc
@JsonSerializable()

class _POSSerialAssignment implements POSSerialAssignment {
  const _POSSerialAssignment({@JsonKey(name: 'serial_number_id') this.serialNumberId, required this.number, @JsonKey(unknownEnumValue: JsonKey.nullForUndefinedEnumValue) this.kind, this.quantity = 1, @JsonKey(name: 'expiry_date') this.expiryDate, this.note, @JsonKey(name: 'filling_id') this.fillingId, @JsonKey(name: 'product_id') this.productId, @JsonKey(name: 'product_name') this.productName});
  factory _POSSerialAssignment.fromJson(Map<String, dynamic> json) => _$POSSerialAssignmentFromJson(json);

@override@JsonKey(name: 'serial_number_id') final  String? serialNumberId;
@override final  String number;
/// Empty on the wire for a number not stored yet; that reads as `null`.
@override@JsonKey(unknownEnumValue: JsonKey.nullForUndefinedEnumValue) final  SerialTracking? kind;
@override@JsonKey() final  num quantity;
@override@JsonKey(name: 'expiry_date') final  String? expiryDate;
@override final  String? note;
@override@JsonKey(name: 'filling_id') final  String? fillingId;
@override@JsonKey(name: 'product_id') final  String? productId;
@override@JsonKey(name: 'product_name') final  String? productName;

/// Create a copy of POSSerialAssignment
/// with the given fields replaced by the non-null parameter values.
@override @JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
_$POSSerialAssignmentCopyWith<_POSSerialAssignment> get copyWith => __$POSSerialAssignmentCopyWithImpl<_POSSerialAssignment>(this, _$identity);

@override
Map<String, dynamic> toJson() {
  return _$POSSerialAssignmentToJson(this, );
}

@override
bool operator ==(Object other) {
    return identical(this, other) || (other.runtimeType == runtimeType&&other is _POSSerialAssignment&&(identical(other.serialNumberId, serialNumberId) || other.serialNumberId == serialNumberId)&&(identical(other.number, number) || other.number == number)&&(identical(other.kind, kind) || other.kind == kind)&&(identical(other.quantity, quantity) || other.quantity == quantity)&&(identical(other.expiryDate, expiryDate) || other.expiryDate == expiryDate)&&(identical(other.note, note) || other.note == note)&&(identical(other.fillingId, fillingId) || other.fillingId == fillingId)&&(identical(other.productId, productId) || other.productId == productId)&&(identical(other.productName, productName) || other.productName == productName));
}

@JsonKey(includeFromJson: false, includeToJson: false)
@override
int get hashCode {
    return Object.hash(runtimeType,serialNumberId,number,kind,quantity,expiryDate,note,fillingId,productId,productName);
}

@override
String toString() {
    return 'POSSerialAssignment(serialNumberId: $serialNumberId, number: $number, kind: $kind, quantity: $quantity, expiryDate: $expiryDate, note: $note, fillingId: $fillingId, productId: $productId, productName: $productName)';
}


}

/// @nodoc
abstract mixin class _$POSSerialAssignmentCopyWith<$Res> implements $POSSerialAssignmentCopyWith<$Res> {
  factory _$POSSerialAssignmentCopyWith(_POSSerialAssignment value, $Res Function(_POSSerialAssignment) _then) = __$POSSerialAssignmentCopyWithImpl;
@override @useResult
$Res call({
@JsonKey(name: 'serial_number_id') String? serialNumberId, String number,@JsonKey(unknownEnumValue: JsonKey.nullForUndefinedEnumValue) SerialTracking? kind, num quantity,@JsonKey(name: 'expiry_date') String? expiryDate, String? note,@JsonKey(name: 'filling_id') String? fillingId,@JsonKey(name: 'product_id') String? productId,@JsonKey(name: 'product_name') String? productName
});




}
/// @nodoc
class __$POSSerialAssignmentCopyWithImpl<$Res>
    implements _$POSSerialAssignmentCopyWith<$Res> {
  __$POSSerialAssignmentCopyWithImpl(this._self, this._then);

  final _POSSerialAssignment _self;
  final $Res Function(_POSSerialAssignment) _then;

/// Create a copy of POSSerialAssignment
/// with the given fields replaced by the non-null parameter values.
@override @pragma('vm:prefer-inline') $Res call({Object? serialNumberId = freezed,Object? number = null,Object? kind = freezed,Object? quantity = null,Object? expiryDate = freezed,Object? note = freezed,Object? fillingId = freezed,Object? productId = freezed,Object? productName = freezed,}) {
  return _then(_POSSerialAssignment(
serialNumberId: freezed == serialNumberId ? _self.serialNumberId : serialNumberId // ignore: cast_nullable_to_non_nullable
as String?,number: null == number ? _self.number : number // ignore: cast_nullable_to_non_nullable
as String,kind: freezed == kind ? _self.kind : kind // ignore: cast_nullable_to_non_nullable
as SerialTracking?,quantity: null == quantity ? _self.quantity : quantity // ignore: cast_nullable_to_non_nullable
as num,expiryDate: freezed == expiryDate ? _self.expiryDate : expiryDate // ignore: cast_nullable_to_non_nullable
as String?,note: freezed == note ? _self.note : note // ignore: cast_nullable_to_non_nullable
as String?,fillingId: freezed == fillingId ? _self.fillingId : fillingId // ignore: cast_nullable_to_non_nullable
as String?,productId: freezed == productId ? _self.productId : productId // ignore: cast_nullable_to_non_nullable
as String?,productName: freezed == productName ? _self.productName : productName // ignore: cast_nullable_to_non_nullable
as String?,
  ));
}


}


/// @nodoc
mixin _$SerialNumberRestriction {

 bool? get required;
/// Create a copy of SerialNumberRestriction
/// with the given fields replaced by the non-null parameter values.
@JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
$SerialNumberRestrictionCopyWith<SerialNumberRestriction> get copyWith => _$SerialNumberRestrictionCopyWithImpl<SerialNumberRestriction>(this as SerialNumberRestriction, _$identity);

  /// Serializes this SerialNumberRestriction to a JSON map.
  Map<String, dynamic> toJson();


@override
bool operator ==(Object other) {
  final _this = this as SerialNumberRestriction;
  return identical(this, other) || (other.runtimeType == runtimeType&&other is SerialNumberRestriction&&(identical(other.required, _this.required) || other.required == _this.required));
}

@JsonKey(includeFromJson: false, includeToJson: false)
@override
int get hashCode {
  final _this = this as SerialNumberRestriction;
  return Object.hash(runtimeType,_this.required);
}

@override
String toString() {
  final _this = this as SerialNumberRestriction;
  return 'SerialNumberRestriction(required: ${_this.required})';
}


}

/// @nodoc
abstract mixin class $SerialNumberRestrictionCopyWith<$Res>  {
  factory $SerialNumberRestrictionCopyWith(SerialNumberRestriction value, $Res Function(SerialNumberRestriction) _then) = _$SerialNumberRestrictionCopyWithImpl;
@useResult
$Res call({
 bool? required
});




}
/// @nodoc
class _$SerialNumberRestrictionCopyWithImpl<$Res>
    implements $SerialNumberRestrictionCopyWith<$Res> {
  _$SerialNumberRestrictionCopyWithImpl(this._self, this._then);

  final SerialNumberRestriction _self;
  final $Res Function(SerialNumberRestriction) _then;

/// Create a copy of SerialNumberRestriction
/// with the given fields replaced by the non-null parameter values.
@pragma('vm:prefer-inline') @override $Res call({Object? required = freezed,}) {
  return _then(SerialNumberRestriction(
required: freezed == required ? _self.required : required // ignore: cast_nullable_to_non_nullable
as bool?,
  ));
}

}


/// Adds pattern-matching-related methods to [SerialNumberRestriction].
extension SerialNumberRestrictionPatterns on SerialNumberRestriction {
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

@optionalTypeArgs TResult maybeMap<TResult extends Object?>(TResult Function( _SerialNumberRestriction value)?  $default,{required TResult orElse(),}){
final _that = this;
switch (_that) {
case _SerialNumberRestriction() when $default != null:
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

@optionalTypeArgs TResult map<TResult extends Object?>(TResult Function( _SerialNumberRestriction value)  $default,){
final _that = this;
switch (_that) {
case _SerialNumberRestriction():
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

@optionalTypeArgs TResult? mapOrNull<TResult extends Object?>(TResult? Function( _SerialNumberRestriction value)?  $default,){
final _that = this;
switch (_that) {
case _SerialNumberRestriction() when $default != null:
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

@optionalTypeArgs TResult maybeWhen<TResult extends Object?>(TResult Function( bool? required)?  $default,{required TResult orElse(),}) {final _that = this;
switch (_that) {
case _SerialNumberRestriction() when $default != null:
return $default(_that.required);case _:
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

@optionalTypeArgs TResult when<TResult extends Object?>(TResult Function( bool? required)  $default,) {final _that = this;
switch (_that) {
case _SerialNumberRestriction():
return $default(_that.required);case _:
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

@optionalTypeArgs TResult? whenOrNull<TResult extends Object?>(TResult? Function( bool? required)?  $default,) {final _that = this;
switch (_that) {
case _SerialNumberRestriction() when $default != null:
return $default(_that.required);case _:
  return null;

}
}

}

/// @nodoc
@JsonSerializable()

class _SerialNumberRestriction implements SerialNumberRestriction {
  const _SerialNumberRestriction({this.required});
  factory _SerialNumberRestriction.fromJson(Map<String, dynamic> json) => _$SerialNumberRestrictionFromJson(json);

@override final  bool? required;

/// Create a copy of SerialNumberRestriction
/// with the given fields replaced by the non-null parameter values.
@override @JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
_$SerialNumberRestrictionCopyWith<_SerialNumberRestriction> get copyWith => __$SerialNumberRestrictionCopyWithImpl<_SerialNumberRestriction>(this, _$identity);

@override
Map<String, dynamic> toJson() {
  return _$SerialNumberRestrictionToJson(this, );
}

@override
bool operator ==(Object other) {
    return identical(this, other) || (other.runtimeType == runtimeType&&other is _SerialNumberRestriction&&(identical(other.required, required) || other.required == required));
}

@JsonKey(includeFromJson: false, includeToJson: false)
@override
int get hashCode {
    return Object.hash(runtimeType,required);
}

@override
String toString() {
    return 'SerialNumberRestriction(required: $required)';
}


}

/// @nodoc
abstract mixin class _$SerialNumberRestrictionCopyWith<$Res> implements $SerialNumberRestrictionCopyWith<$Res> {
  factory _$SerialNumberRestrictionCopyWith(_SerialNumberRestriction value, $Res Function(_SerialNumberRestriction) _then) = __$SerialNumberRestrictionCopyWithImpl;
@override @useResult
$Res call({
 bool? required
});




}
/// @nodoc
class __$SerialNumberRestrictionCopyWithImpl<$Res>
    implements _$SerialNumberRestrictionCopyWith<$Res> {
  __$SerialNumberRestrictionCopyWithImpl(this._self, this._then);

  final _SerialNumberRestriction _self;
  final $Res Function(_SerialNumberRestriction) _then;

/// Create a copy of SerialNumberRestriction
/// with the given fields replaced by the non-null parameter values.
@override @pragma('vm:prefer-inline') $Res call({Object? required = freezed,}) {
  return _then(_SerialNumberRestriction(
required: freezed == required ? _self.required : required // ignore: cast_nullable_to_non_nullable
as bool?,
  ));
}


}


/// @nodoc
mixin _$RestrictionPreference {

@JsonKey(name: 'serial_number') SerialNumberRestriction get serialNumber;
/// Create a copy of RestrictionPreference
/// with the given fields replaced by the non-null parameter values.
@JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
$RestrictionPreferenceCopyWith<RestrictionPreference> get copyWith => _$RestrictionPreferenceCopyWithImpl<RestrictionPreference>(this as RestrictionPreference, _$identity);

  /// Serializes this RestrictionPreference to a JSON map.
  Map<String, dynamic> toJson();


@override
bool operator ==(Object other) {
  final _this = this as RestrictionPreference;
  return identical(this, other) || (other.runtimeType == runtimeType&&other is RestrictionPreference&&(identical(other.serialNumber, _this.serialNumber) || other.serialNumber == _this.serialNumber));
}

@JsonKey(includeFromJson: false, includeToJson: false)
@override
int get hashCode {
  final _this = this as RestrictionPreference;
  return Object.hash(runtimeType,_this.serialNumber);
}

@override
String toString() {
  final _this = this as RestrictionPreference;
  return 'RestrictionPreference(serialNumber: ${_this.serialNumber})';
}


}

/// @nodoc
abstract mixin class $RestrictionPreferenceCopyWith<$Res>  {
  factory $RestrictionPreferenceCopyWith(RestrictionPreference value, $Res Function(RestrictionPreference) _then) = _$RestrictionPreferenceCopyWithImpl;
@useResult
$Res call({
@JsonKey(name: 'serial_number') SerialNumberRestriction serialNumber
});


$SerialNumberRestrictionCopyWith<$Res> get serialNumber;

}
/// @nodoc
class _$RestrictionPreferenceCopyWithImpl<$Res>
    implements $RestrictionPreferenceCopyWith<$Res> {
  _$RestrictionPreferenceCopyWithImpl(this._self, this._then);

  final RestrictionPreference _self;
  final $Res Function(RestrictionPreference) _then;

/// Create a copy of RestrictionPreference
/// with the given fields replaced by the non-null parameter values.
@pragma('vm:prefer-inline') @override $Res call({Object? serialNumber = null,}) {
  return _then(RestrictionPreference(
serialNumber: null == serialNumber ? _self.serialNumber : serialNumber // ignore: cast_nullable_to_non_nullable
as SerialNumberRestriction,
  ));
}
/// Create a copy of RestrictionPreference
/// with the given fields replaced by the non-null parameter values.
@override
@pragma('vm:prefer-inline')
$SerialNumberRestrictionCopyWith<$Res> get serialNumber {
  
  return $SerialNumberRestrictionCopyWith<$Res>(_self.serialNumber, (value) {
    return _then(_self.copyWith(serialNumber: value));
  });
}
}


/// Adds pattern-matching-related methods to [RestrictionPreference].
extension RestrictionPreferencePatterns on RestrictionPreference {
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

@optionalTypeArgs TResult maybeMap<TResult extends Object?>(TResult Function( _RestrictionPreference value)?  $default,{required TResult orElse(),}){
final _that = this;
switch (_that) {
case _RestrictionPreference() when $default != null:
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

@optionalTypeArgs TResult map<TResult extends Object?>(TResult Function( _RestrictionPreference value)  $default,){
final _that = this;
switch (_that) {
case _RestrictionPreference():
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

@optionalTypeArgs TResult? mapOrNull<TResult extends Object?>(TResult? Function( _RestrictionPreference value)?  $default,){
final _that = this;
switch (_that) {
case _RestrictionPreference() when $default != null:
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

@optionalTypeArgs TResult maybeWhen<TResult extends Object?>(TResult Function(@JsonKey(name: 'serial_number')  SerialNumberRestriction serialNumber)?  $default,{required TResult orElse(),}) {final _that = this;
switch (_that) {
case _RestrictionPreference() when $default != null:
return $default(_that.serialNumber);case _:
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

@optionalTypeArgs TResult when<TResult extends Object?>(TResult Function(@JsonKey(name: 'serial_number')  SerialNumberRestriction serialNumber)  $default,) {final _that = this;
switch (_that) {
case _RestrictionPreference():
return $default(_that.serialNumber);case _:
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

@optionalTypeArgs TResult? whenOrNull<TResult extends Object?>(TResult? Function(@JsonKey(name: 'serial_number')  SerialNumberRestriction serialNumber)?  $default,) {final _that = this;
switch (_that) {
case _RestrictionPreference() when $default != null:
return $default(_that.serialNumber);case _:
  return null;

}
}

}

/// @nodoc
@JsonSerializable()

class _RestrictionPreference implements RestrictionPreference {
  const _RestrictionPreference({@JsonKey(name: 'serial_number') this.serialNumber = const SerialNumberRestriction()});
  factory _RestrictionPreference.fromJson(Map<String, dynamic> json) => _$RestrictionPreferenceFromJson(json);

@override@JsonKey(name: 'serial_number') final  SerialNumberRestriction serialNumber;

/// Create a copy of RestrictionPreference
/// with the given fields replaced by the non-null parameter values.
@override @JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
_$RestrictionPreferenceCopyWith<_RestrictionPreference> get copyWith => __$RestrictionPreferenceCopyWithImpl<_RestrictionPreference>(this, _$identity);

@override
Map<String, dynamic> toJson() {
  return _$RestrictionPreferenceToJson(this, );
}

@override
bool operator ==(Object other) {
    return identical(this, other) || (other.runtimeType == runtimeType&&other is _RestrictionPreference&&(identical(other.serialNumber, serialNumber) || other.serialNumber == serialNumber));
}

@JsonKey(includeFromJson: false, includeToJson: false)
@override
int get hashCode {
    return Object.hash(runtimeType,serialNumber);
}

@override
String toString() {
    return 'RestrictionPreference(serialNumber: $serialNumber)';
}


}

/// @nodoc
abstract mixin class _$RestrictionPreferenceCopyWith<$Res> implements $RestrictionPreferenceCopyWith<$Res> {
  factory _$RestrictionPreferenceCopyWith(_RestrictionPreference value, $Res Function(_RestrictionPreference) _then) = __$RestrictionPreferenceCopyWithImpl;
@override @useResult
$Res call({
@JsonKey(name: 'serial_number') SerialNumberRestriction serialNumber
});


@override $SerialNumberRestrictionCopyWith<$Res> get serialNumber;

}
/// @nodoc
class __$RestrictionPreferenceCopyWithImpl<$Res>
    implements _$RestrictionPreferenceCopyWith<$Res> {
  __$RestrictionPreferenceCopyWithImpl(this._self, this._then);

  final _RestrictionPreference _self;
  final $Res Function(_RestrictionPreference) _then;

/// Create a copy of RestrictionPreference
/// with the given fields replaced by the non-null parameter values.
@override @pragma('vm:prefer-inline') $Res call({Object? serialNumber = null,}) {
  return _then(_RestrictionPreference(
serialNumber: null == serialNumber ? _self.serialNumber : serialNumber // ignore: cast_nullable_to_non_nullable
as SerialNumberRestriction,
  ));
}

/// Create a copy of RestrictionPreference
/// with the given fields replaced by the non-null parameter values.
@override
@pragma('vm:prefer-inline')
$SerialNumberRestrictionCopyWith<$Res> get serialNumber {
  
  return $SerialNumberRestrictionCopyWith<$Res>(_self.serialNumber, (value) {
    return _then(_self.copyWith(serialNumber: value));
  });
}
}


/// @nodoc
mixin _$CompanyPreference {

 RestrictionPreference get restriction;
/// Create a copy of CompanyPreference
/// with the given fields replaced by the non-null parameter values.
@JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
$CompanyPreferenceCopyWith<CompanyPreference> get copyWith => _$CompanyPreferenceCopyWithImpl<CompanyPreference>(this as CompanyPreference, _$identity);

  /// Serializes this CompanyPreference to a JSON map.
  Map<String, dynamic> toJson();


@override
bool operator ==(Object other) {
  final _this = this as CompanyPreference;
  return identical(this, other) || (other.runtimeType == runtimeType&&other is CompanyPreference&&(identical(other.restriction, _this.restriction) || other.restriction == _this.restriction));
}

@JsonKey(includeFromJson: false, includeToJson: false)
@override
int get hashCode {
  final _this = this as CompanyPreference;
  return Object.hash(runtimeType,_this.restriction);
}

@override
String toString() {
  final _this = this as CompanyPreference;
  return 'CompanyPreference(restriction: ${_this.restriction})';
}


}

/// @nodoc
abstract mixin class $CompanyPreferenceCopyWith<$Res>  {
  factory $CompanyPreferenceCopyWith(CompanyPreference value, $Res Function(CompanyPreference) _then) = _$CompanyPreferenceCopyWithImpl;
@useResult
$Res call({
 RestrictionPreference restriction
});


$RestrictionPreferenceCopyWith<$Res> get restriction;

}
/// @nodoc
class _$CompanyPreferenceCopyWithImpl<$Res>
    implements $CompanyPreferenceCopyWith<$Res> {
  _$CompanyPreferenceCopyWithImpl(this._self, this._then);

  final CompanyPreference _self;
  final $Res Function(CompanyPreference) _then;

/// Create a copy of CompanyPreference
/// with the given fields replaced by the non-null parameter values.
@pragma('vm:prefer-inline') @override $Res call({Object? restriction = null,}) {
  return _then(CompanyPreference(
restriction: null == restriction ? _self.restriction : restriction // ignore: cast_nullable_to_non_nullable
as RestrictionPreference,
  ));
}
/// Create a copy of CompanyPreference
/// with the given fields replaced by the non-null parameter values.
@override
@pragma('vm:prefer-inline')
$RestrictionPreferenceCopyWith<$Res> get restriction {
  
  return $RestrictionPreferenceCopyWith<$Res>(_self.restriction, (value) {
    return _then(_self.copyWith(restriction: value));
  });
}
}


/// Adds pattern-matching-related methods to [CompanyPreference].
extension CompanyPreferencePatterns on CompanyPreference {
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

@optionalTypeArgs TResult maybeMap<TResult extends Object?>(TResult Function( _CompanyPreference value)?  $default,{required TResult orElse(),}){
final _that = this;
switch (_that) {
case _CompanyPreference() when $default != null:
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

@optionalTypeArgs TResult map<TResult extends Object?>(TResult Function( _CompanyPreference value)  $default,){
final _that = this;
switch (_that) {
case _CompanyPreference():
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

@optionalTypeArgs TResult? mapOrNull<TResult extends Object?>(TResult? Function( _CompanyPreference value)?  $default,){
final _that = this;
switch (_that) {
case _CompanyPreference() when $default != null:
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

@optionalTypeArgs TResult maybeWhen<TResult extends Object?>(TResult Function( RestrictionPreference restriction)?  $default,{required TResult orElse(),}) {final _that = this;
switch (_that) {
case _CompanyPreference() when $default != null:
return $default(_that.restriction);case _:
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

@optionalTypeArgs TResult when<TResult extends Object?>(TResult Function( RestrictionPreference restriction)  $default,) {final _that = this;
switch (_that) {
case _CompanyPreference():
return $default(_that.restriction);case _:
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

@optionalTypeArgs TResult? whenOrNull<TResult extends Object?>(TResult? Function( RestrictionPreference restriction)?  $default,) {final _that = this;
switch (_that) {
case _CompanyPreference() when $default != null:
return $default(_that.restriction);case _:
  return null;

}
}

}

/// @nodoc
@JsonSerializable()

class _CompanyPreference implements CompanyPreference {
  const _CompanyPreference({this.restriction = const RestrictionPreference()});
  factory _CompanyPreference.fromJson(Map<String, dynamic> json) => _$CompanyPreferenceFromJson(json);

@override@JsonKey() final  RestrictionPreference restriction;

/// Create a copy of CompanyPreference
/// with the given fields replaced by the non-null parameter values.
@override @JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
_$CompanyPreferenceCopyWith<_CompanyPreference> get copyWith => __$CompanyPreferenceCopyWithImpl<_CompanyPreference>(this, _$identity);

@override
Map<String, dynamic> toJson() {
  return _$CompanyPreferenceToJson(this, );
}

@override
bool operator ==(Object other) {
    return identical(this, other) || (other.runtimeType == runtimeType&&other is _CompanyPreference&&(identical(other.restriction, restriction) || other.restriction == restriction));
}

@JsonKey(includeFromJson: false, includeToJson: false)
@override
int get hashCode {
    return Object.hash(runtimeType,restriction);
}

@override
String toString() {
    return 'CompanyPreference(restriction: $restriction)';
}


}

/// @nodoc
abstract mixin class _$CompanyPreferenceCopyWith<$Res> implements $CompanyPreferenceCopyWith<$Res> {
  factory _$CompanyPreferenceCopyWith(_CompanyPreference value, $Res Function(_CompanyPreference) _then) = __$CompanyPreferenceCopyWithImpl;
@override @useResult
$Res call({
 RestrictionPreference restriction
});


@override $RestrictionPreferenceCopyWith<$Res> get restriction;

}
/// @nodoc
class __$CompanyPreferenceCopyWithImpl<$Res>
    implements _$CompanyPreferenceCopyWith<$Res> {
  __$CompanyPreferenceCopyWithImpl(this._self, this._then);

  final _CompanyPreference _self;
  final $Res Function(_CompanyPreference) _then;

/// Create a copy of CompanyPreference
/// with the given fields replaced by the non-null parameter values.
@override @pragma('vm:prefer-inline') $Res call({Object? restriction = null,}) {
  return _then(_CompanyPreference(
restriction: null == restriction ? _self.restriction : restriction // ignore: cast_nullable_to_non_nullable
as RestrictionPreference,
  ));
}

/// Create a copy of CompanyPreference
/// with the given fields replaced by the non-null parameter values.
@override
@pragma('vm:prefer-inline')
$RestrictionPreferenceCopyWith<$Res> get restriction {
  
  return $RestrictionPreferenceCopyWith<$Res>(_self.restriction, (value) {
    return _then(_self.copyWith(restriction: value));
  });
}
}

// dart format on
