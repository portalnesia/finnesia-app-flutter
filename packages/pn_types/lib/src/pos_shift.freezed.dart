// GENERATED CODE - DO NOT MODIFY BY HAND
// coverage:ignore-file
// ignore_for_file: type=lint, type=warning, deprecated_member_use, deprecated_member_use_from_same_package
// ignore_for_file: unused_element, deprecated_member_use, deprecated_member_use_from_same_package, use_function_type_syntax_for_parameters, unnecessary_const, avoid_init_to_null, invalid_override_different_default_values_named, prefer_expression_function_bodies, annotate_overrides, invalid_annotation_target, unnecessary_question_mark

part of 'pos_shift.dart';

// **************************************************************************
// FreezedGenerator
// **************************************************************************

// GENERATED CODE - DO NOT MODIFY BY HAND
// dart format off
T _$identity<T>(T value) => value;

/// @nodoc
mixin _$NonCashTenderLine {

 String get method;/// The method's name as the server resolved it; absent from an older server.
@JsonKey(name: 'method_name') String? get methodName; String? get reference; num get amount;@JsonKey(name: 'sale_number') String get saleNumber;
/// Create a copy of NonCashTenderLine
/// with the given fields replaced by the non-null parameter values.
@JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
$NonCashTenderLineCopyWith<NonCashTenderLine> get copyWith => _$NonCashTenderLineCopyWithImpl<NonCashTenderLine>(this as NonCashTenderLine, _$identity);

  /// Serializes this NonCashTenderLine to a JSON map.
  Map<String, dynamic> toJson();


@override
bool operator ==(Object other) {
  final _this = this as NonCashTenderLine;
  return identical(this, other) || (other.runtimeType == runtimeType&&other is NonCashTenderLine&&(identical(other.method, _this.method) || other.method == _this.method)&&(identical(other.methodName, _this.methodName) || other.methodName == _this.methodName)&&(identical(other.reference, _this.reference) || other.reference == _this.reference)&&(identical(other.amount, _this.amount) || other.amount == _this.amount)&&(identical(other.saleNumber, _this.saleNumber) || other.saleNumber == _this.saleNumber));
}

@JsonKey(includeFromJson: false, includeToJson: false)
@override
int get hashCode {
  final _this = this as NonCashTenderLine;
  return Object.hash(runtimeType,_this.method,_this.methodName,_this.reference,_this.amount,_this.saleNumber);
}

@override
String toString() {
  final _this = this as NonCashTenderLine;
  return 'NonCashTenderLine(method: ${_this.method}, methodName: ${_this.methodName}, reference: ${_this.reference}, amount: ${_this.amount}, saleNumber: ${_this.saleNumber})';
}


}

/// @nodoc
abstract mixin class $NonCashTenderLineCopyWith<$Res>  {
  factory $NonCashTenderLineCopyWith(NonCashTenderLine value, $Res Function(NonCashTenderLine) _then) = _$NonCashTenderLineCopyWithImpl;
@useResult
$Res call({
 String method,@JsonKey(name: 'method_name') String? methodName, String? reference, num amount,@JsonKey(name: 'sale_number') String saleNumber
});




}
/// @nodoc
class _$NonCashTenderLineCopyWithImpl<$Res>
    implements $NonCashTenderLineCopyWith<$Res> {
  _$NonCashTenderLineCopyWithImpl(this._self, this._then);

  final NonCashTenderLine _self;
  final $Res Function(NonCashTenderLine) _then;

/// Create a copy of NonCashTenderLine
/// with the given fields replaced by the non-null parameter values.
@pragma('vm:prefer-inline') @override $Res call({Object? method = null,Object? methodName = freezed,Object? reference = freezed,Object? amount = null,Object? saleNumber = null,}) {
  return _then(NonCashTenderLine(
method: null == method ? _self.method : method // ignore: cast_nullable_to_non_nullable
as String,methodName: freezed == methodName ? _self.methodName : methodName // ignore: cast_nullable_to_non_nullable
as String?,reference: freezed == reference ? _self.reference : reference // ignore: cast_nullable_to_non_nullable
as String?,amount: null == amount ? _self.amount : amount // ignore: cast_nullable_to_non_nullable
as num,saleNumber: null == saleNumber ? _self.saleNumber : saleNumber // ignore: cast_nullable_to_non_nullable
as String,
  ));
}

}


/// Adds pattern-matching-related methods to [NonCashTenderLine].
extension NonCashTenderLinePatterns on NonCashTenderLine {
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

@optionalTypeArgs TResult maybeMap<TResult extends Object?>(TResult Function( _NonCashTenderLine value)?  $default,{required TResult orElse(),}){
final _that = this;
switch (_that) {
case _NonCashTenderLine() when $default != null:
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

@optionalTypeArgs TResult map<TResult extends Object?>(TResult Function( _NonCashTenderLine value)  $default,){
final _that = this;
switch (_that) {
case _NonCashTenderLine():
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

@optionalTypeArgs TResult? mapOrNull<TResult extends Object?>(TResult? Function( _NonCashTenderLine value)?  $default,){
final _that = this;
switch (_that) {
case _NonCashTenderLine() when $default != null:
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

@optionalTypeArgs TResult maybeWhen<TResult extends Object?>(TResult Function( String method, @JsonKey(name: 'method_name')  String? methodName,  String? reference,  num amount, @JsonKey(name: 'sale_number')  String saleNumber)?  $default,{required TResult orElse(),}) {final _that = this;
switch (_that) {
case _NonCashTenderLine() when $default != null:
return $default(_that.method,_that.methodName,_that.reference,_that.amount,_that.saleNumber);case _:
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

@optionalTypeArgs TResult when<TResult extends Object?>(TResult Function( String method, @JsonKey(name: 'method_name')  String? methodName,  String? reference,  num amount, @JsonKey(name: 'sale_number')  String saleNumber)  $default,) {final _that = this;
switch (_that) {
case _NonCashTenderLine():
return $default(_that.method,_that.methodName,_that.reference,_that.amount,_that.saleNumber);case _:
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

@optionalTypeArgs TResult? whenOrNull<TResult extends Object?>(TResult? Function( String method, @JsonKey(name: 'method_name')  String? methodName,  String? reference,  num amount, @JsonKey(name: 'sale_number')  String saleNumber)?  $default,) {final _that = this;
switch (_that) {
case _NonCashTenderLine() when $default != null:
return $default(_that.method,_that.methodName,_that.reference,_that.amount,_that.saleNumber);case _:
  return null;

}
}

}

/// @nodoc
@JsonSerializable()

class _NonCashTenderLine implements NonCashTenderLine {
  const _NonCashTenderLine({required this.method, @JsonKey(name: 'method_name') this.methodName, this.reference, required this.amount, @JsonKey(name: 'sale_number') required this.saleNumber});
  factory _NonCashTenderLine.fromJson(Map<String, dynamic> json) => _$NonCashTenderLineFromJson(json);

@override final  String method;
/// The method's name as the server resolved it; absent from an older server.
@override@JsonKey(name: 'method_name') final  String? methodName;
@override final  String? reference;
@override final  num amount;
@override@JsonKey(name: 'sale_number') final  String saleNumber;

/// Create a copy of NonCashTenderLine
/// with the given fields replaced by the non-null parameter values.
@override @JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
_$NonCashTenderLineCopyWith<_NonCashTenderLine> get copyWith => __$NonCashTenderLineCopyWithImpl<_NonCashTenderLine>(this, _$identity);

@override
Map<String, dynamic> toJson() {
  return _$NonCashTenderLineToJson(this, );
}

@override
bool operator ==(Object other) {
    return identical(this, other) || (other.runtimeType == runtimeType&&other is _NonCashTenderLine&&(identical(other.method, method) || other.method == method)&&(identical(other.methodName, methodName) || other.methodName == methodName)&&(identical(other.reference, reference) || other.reference == reference)&&(identical(other.amount, amount) || other.amount == amount)&&(identical(other.saleNumber, saleNumber) || other.saleNumber == saleNumber));
}

@JsonKey(includeFromJson: false, includeToJson: false)
@override
int get hashCode {
    return Object.hash(runtimeType,method,methodName,reference,amount,saleNumber);
}

@override
String toString() {
    return 'NonCashTenderLine(method: $method, methodName: $methodName, reference: $reference, amount: $amount, saleNumber: $saleNumber)';
}


}

/// @nodoc
abstract mixin class _$NonCashTenderLineCopyWith<$Res> implements $NonCashTenderLineCopyWith<$Res> {
  factory _$NonCashTenderLineCopyWith(_NonCashTenderLine value, $Res Function(_NonCashTenderLine) _then) = __$NonCashTenderLineCopyWithImpl;
@override @useResult
$Res call({
 String method,@JsonKey(name: 'method_name') String? methodName, String? reference, num amount,@JsonKey(name: 'sale_number') String saleNumber
});




}
/// @nodoc
class __$NonCashTenderLineCopyWithImpl<$Res>
    implements _$NonCashTenderLineCopyWith<$Res> {
  __$NonCashTenderLineCopyWithImpl(this._self, this._then);

  final _NonCashTenderLine _self;
  final $Res Function(_NonCashTenderLine) _then;

/// Create a copy of NonCashTenderLine
/// with the given fields replaced by the non-null parameter values.
@override @pragma('vm:prefer-inline') $Res call({Object? method = null,Object? methodName = freezed,Object? reference = freezed,Object? amount = null,Object? saleNumber = null,}) {
  return _then(_NonCashTenderLine(
method: null == method ? _self.method : method // ignore: cast_nullable_to_non_nullable
as String,methodName: freezed == methodName ? _self.methodName : methodName // ignore: cast_nullable_to_non_nullable
as String?,reference: freezed == reference ? _self.reference : reference // ignore: cast_nullable_to_non_nullable
as String?,amount: null == amount ? _self.amount : amount // ignore: cast_nullable_to_non_nullable
as num,saleNumber: null == saleNumber ? _self.saleNumber : saleNumber // ignore: cast_nullable_to_non_nullable
as String,
  ));
}


}


/// @nodoc
mixin _$ProductSalesLine {

@JsonKey(name: 'product_id') String get productId;@JsonKey(name: 'product_name') String get productName;@JsonKey(name: 'unit_id') String get unitId;@JsonKey(name: 'unit_name') String get unitName;/// 1 on the row in the product's own unit. On any other row it is what one unit held at the
/// sale, in the product's own unit.
@JsonKey(name: 'unit_factor') num get unitFactor; num get quantity;@JsonKey(name: 'unit_price') num get unitPrice; num get total;
/// Create a copy of ProductSalesLine
/// with the given fields replaced by the non-null parameter values.
@JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
$ProductSalesLineCopyWith<ProductSalesLine> get copyWith => _$ProductSalesLineCopyWithImpl<ProductSalesLine>(this as ProductSalesLine, _$identity);

  /// Serializes this ProductSalesLine to a JSON map.
  Map<String, dynamic> toJson();


@override
bool operator ==(Object other) {
  final _this = this as ProductSalesLine;
  return identical(this, other) || (other.runtimeType == runtimeType&&other is ProductSalesLine&&(identical(other.productId, _this.productId) || other.productId == _this.productId)&&(identical(other.productName, _this.productName) || other.productName == _this.productName)&&(identical(other.unitId, _this.unitId) || other.unitId == _this.unitId)&&(identical(other.unitName, _this.unitName) || other.unitName == _this.unitName)&&(identical(other.unitFactor, _this.unitFactor) || other.unitFactor == _this.unitFactor)&&(identical(other.quantity, _this.quantity) || other.quantity == _this.quantity)&&(identical(other.unitPrice, _this.unitPrice) || other.unitPrice == _this.unitPrice)&&(identical(other.total, _this.total) || other.total == _this.total));
}

@JsonKey(includeFromJson: false, includeToJson: false)
@override
int get hashCode {
  final _this = this as ProductSalesLine;
  return Object.hash(runtimeType,_this.productId,_this.productName,_this.unitId,_this.unitName,_this.unitFactor,_this.quantity,_this.unitPrice,_this.total);
}

@override
String toString() {
  final _this = this as ProductSalesLine;
  return 'ProductSalesLine(productId: ${_this.productId}, productName: ${_this.productName}, unitId: ${_this.unitId}, unitName: ${_this.unitName}, unitFactor: ${_this.unitFactor}, quantity: ${_this.quantity}, unitPrice: ${_this.unitPrice}, total: ${_this.total})';
}


}

/// @nodoc
abstract mixin class $ProductSalesLineCopyWith<$Res>  {
  factory $ProductSalesLineCopyWith(ProductSalesLine value, $Res Function(ProductSalesLine) _then) = _$ProductSalesLineCopyWithImpl;
@useResult
$Res call({
@JsonKey(name: 'product_id') String productId,@JsonKey(name: 'product_name') String productName,@JsonKey(name: 'unit_id') String unitId,@JsonKey(name: 'unit_name') String unitName,@JsonKey(name: 'unit_factor') num unitFactor, num quantity,@JsonKey(name: 'unit_price') num unitPrice, num total
});




}
/// @nodoc
class _$ProductSalesLineCopyWithImpl<$Res>
    implements $ProductSalesLineCopyWith<$Res> {
  _$ProductSalesLineCopyWithImpl(this._self, this._then);

  final ProductSalesLine _self;
  final $Res Function(ProductSalesLine) _then;

/// Create a copy of ProductSalesLine
/// with the given fields replaced by the non-null parameter values.
@pragma('vm:prefer-inline') @override $Res call({Object? productId = null,Object? productName = null,Object? unitId = null,Object? unitName = null,Object? unitFactor = null,Object? quantity = null,Object? unitPrice = null,Object? total = null,}) {
  return _then(ProductSalesLine(
productId: null == productId ? _self.productId : productId // ignore: cast_nullable_to_non_nullable
as String,productName: null == productName ? _self.productName : productName // ignore: cast_nullable_to_non_nullable
as String,unitId: null == unitId ? _self.unitId : unitId // ignore: cast_nullable_to_non_nullable
as String,unitName: null == unitName ? _self.unitName : unitName // ignore: cast_nullable_to_non_nullable
as String,unitFactor: null == unitFactor ? _self.unitFactor : unitFactor // ignore: cast_nullable_to_non_nullable
as num,quantity: null == quantity ? _self.quantity : quantity // ignore: cast_nullable_to_non_nullable
as num,unitPrice: null == unitPrice ? _self.unitPrice : unitPrice // ignore: cast_nullable_to_non_nullable
as num,total: null == total ? _self.total : total // ignore: cast_nullable_to_non_nullable
as num,
  ));
}

}


/// Adds pattern-matching-related methods to [ProductSalesLine].
extension ProductSalesLinePatterns on ProductSalesLine {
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

@optionalTypeArgs TResult maybeMap<TResult extends Object?>(TResult Function( _ProductSalesLine value)?  $default,{required TResult orElse(),}){
final _that = this;
switch (_that) {
case _ProductSalesLine() when $default != null:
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

@optionalTypeArgs TResult map<TResult extends Object?>(TResult Function( _ProductSalesLine value)  $default,){
final _that = this;
switch (_that) {
case _ProductSalesLine():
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

@optionalTypeArgs TResult? mapOrNull<TResult extends Object?>(TResult? Function( _ProductSalesLine value)?  $default,){
final _that = this;
switch (_that) {
case _ProductSalesLine() when $default != null:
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

@optionalTypeArgs TResult maybeWhen<TResult extends Object?>(TResult Function(@JsonKey(name: 'product_id')  String productId, @JsonKey(name: 'product_name')  String productName, @JsonKey(name: 'unit_id')  String unitId, @JsonKey(name: 'unit_name')  String unitName, @JsonKey(name: 'unit_factor')  num unitFactor,  num quantity, @JsonKey(name: 'unit_price')  num unitPrice,  num total)?  $default,{required TResult orElse(),}) {final _that = this;
switch (_that) {
case _ProductSalesLine() when $default != null:
return $default(_that.productId,_that.productName,_that.unitId,_that.unitName,_that.unitFactor,_that.quantity,_that.unitPrice,_that.total);case _:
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

@optionalTypeArgs TResult when<TResult extends Object?>(TResult Function(@JsonKey(name: 'product_id')  String productId, @JsonKey(name: 'product_name')  String productName, @JsonKey(name: 'unit_id')  String unitId, @JsonKey(name: 'unit_name')  String unitName, @JsonKey(name: 'unit_factor')  num unitFactor,  num quantity, @JsonKey(name: 'unit_price')  num unitPrice,  num total)  $default,) {final _that = this;
switch (_that) {
case _ProductSalesLine():
return $default(_that.productId,_that.productName,_that.unitId,_that.unitName,_that.unitFactor,_that.quantity,_that.unitPrice,_that.total);case _:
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

@optionalTypeArgs TResult? whenOrNull<TResult extends Object?>(TResult? Function(@JsonKey(name: 'product_id')  String productId, @JsonKey(name: 'product_name')  String productName, @JsonKey(name: 'unit_id')  String unitId, @JsonKey(name: 'unit_name')  String unitName, @JsonKey(name: 'unit_factor')  num unitFactor,  num quantity, @JsonKey(name: 'unit_price')  num unitPrice,  num total)?  $default,) {final _that = this;
switch (_that) {
case _ProductSalesLine() when $default != null:
return $default(_that.productId,_that.productName,_that.unitId,_that.unitName,_that.unitFactor,_that.quantity,_that.unitPrice,_that.total);case _:
  return null;

}
}

}

/// @nodoc
@JsonSerializable()

class _ProductSalesLine implements ProductSalesLine {
  const _ProductSalesLine({@JsonKey(name: 'product_id') required this.productId, @JsonKey(name: 'product_name') required this.productName, @JsonKey(name: 'unit_id') this.unitId = '', @JsonKey(name: 'unit_name') this.unitName = '', @JsonKey(name: 'unit_factor') this.unitFactor = 1, required this.quantity, @JsonKey(name: 'unit_price') required this.unitPrice, required this.total});
  factory _ProductSalesLine.fromJson(Map<String, dynamic> json) => _$ProductSalesLineFromJson(json);

@override@JsonKey(name: 'product_id') final  String productId;
@override@JsonKey(name: 'product_name') final  String productName;
@override@JsonKey(name: 'unit_id') final  String unitId;
@override@JsonKey(name: 'unit_name') final  String unitName;
/// 1 on the row in the product's own unit. On any other row it is what one unit held at the
/// sale, in the product's own unit.
@override@JsonKey(name: 'unit_factor') final  num unitFactor;
@override final  num quantity;
@override@JsonKey(name: 'unit_price') final  num unitPrice;
@override final  num total;

/// Create a copy of ProductSalesLine
/// with the given fields replaced by the non-null parameter values.
@override @JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
_$ProductSalesLineCopyWith<_ProductSalesLine> get copyWith => __$ProductSalesLineCopyWithImpl<_ProductSalesLine>(this, _$identity);

@override
Map<String, dynamic> toJson() {
  return _$ProductSalesLineToJson(this, );
}

@override
bool operator ==(Object other) {
    return identical(this, other) || (other.runtimeType == runtimeType&&other is _ProductSalesLine&&(identical(other.productId, productId) || other.productId == productId)&&(identical(other.productName, productName) || other.productName == productName)&&(identical(other.unitId, unitId) || other.unitId == unitId)&&(identical(other.unitName, unitName) || other.unitName == unitName)&&(identical(other.unitFactor, unitFactor) || other.unitFactor == unitFactor)&&(identical(other.quantity, quantity) || other.quantity == quantity)&&(identical(other.unitPrice, unitPrice) || other.unitPrice == unitPrice)&&(identical(other.total, total) || other.total == total));
}

@JsonKey(includeFromJson: false, includeToJson: false)
@override
int get hashCode {
    return Object.hash(runtimeType,productId,productName,unitId,unitName,unitFactor,quantity,unitPrice,total);
}

@override
String toString() {
    return 'ProductSalesLine(productId: $productId, productName: $productName, unitId: $unitId, unitName: $unitName, unitFactor: $unitFactor, quantity: $quantity, unitPrice: $unitPrice, total: $total)';
}


}

/// @nodoc
abstract mixin class _$ProductSalesLineCopyWith<$Res> implements $ProductSalesLineCopyWith<$Res> {
  factory _$ProductSalesLineCopyWith(_ProductSalesLine value, $Res Function(_ProductSalesLine) _then) = __$ProductSalesLineCopyWithImpl;
@override @useResult
$Res call({
@JsonKey(name: 'product_id') String productId,@JsonKey(name: 'product_name') String productName,@JsonKey(name: 'unit_id') String unitId,@JsonKey(name: 'unit_name') String unitName,@JsonKey(name: 'unit_factor') num unitFactor, num quantity,@JsonKey(name: 'unit_price') num unitPrice, num total
});




}
/// @nodoc
class __$ProductSalesLineCopyWithImpl<$Res>
    implements _$ProductSalesLineCopyWith<$Res> {
  __$ProductSalesLineCopyWithImpl(this._self, this._then);

  final _ProductSalesLine _self;
  final $Res Function(_ProductSalesLine) _then;

/// Create a copy of ProductSalesLine
/// with the given fields replaced by the non-null parameter values.
@override @pragma('vm:prefer-inline') $Res call({Object? productId = null,Object? productName = null,Object? unitId = null,Object? unitName = null,Object? unitFactor = null,Object? quantity = null,Object? unitPrice = null,Object? total = null,}) {
  return _then(_ProductSalesLine(
productId: null == productId ? _self.productId : productId // ignore: cast_nullable_to_non_nullable
as String,productName: null == productName ? _self.productName : productName // ignore: cast_nullable_to_non_nullable
as String,unitId: null == unitId ? _self.unitId : unitId // ignore: cast_nullable_to_non_nullable
as String,unitName: null == unitName ? _self.unitName : unitName // ignore: cast_nullable_to_non_nullable
as String,unitFactor: null == unitFactor ? _self.unitFactor : unitFactor // ignore: cast_nullable_to_non_nullable
as num,quantity: null == quantity ? _self.quantity : quantity // ignore: cast_nullable_to_non_nullable
as num,unitPrice: null == unitPrice ? _self.unitPrice : unitPrice // ignore: cast_nullable_to_non_nullable
as num,total: null == total ? _self.total : total // ignore: cast_nullable_to_non_nullable
as num,
  ));
}


}


/// @nodoc
mixin _$ShiftSummaryResponse {

@JsonKey(name: 'shift_id') String get shiftId; String get number;/// An unknown value reads as `null`, the way `ProductType` does: a newer API must not
/// take the closing screen down. `null` is treated as "not open", so no close action
/// is offered for a shift whose state this build cannot read.
@JsonKey(unknownEnumValue: JsonKey.nullForUndefinedEnumValue) ShiftStatus? get status;@JsonKey(name: 'outlet_id') String get outletId;@JsonKey(name: 'cashier_id') String get cashierId;@JsonKey(name: 'cashier_name') String? get cashierName;@JsonKey(name: 'outlet_name') String? get outletName;@JsonKey(name: 'opened_at') String get openedAt;@JsonKey(name: 'closed_at') String? get closedAt; String? get notes;@JsonKey(name: 'total_transactions') int get totalTransactions;@JsonKey(name: 'total_sales') num get totalSales;@JsonKey(name: 'opening_cash') num get openingCash;@JsonKey(name: 'expected_cash') num get expectedCash;@JsonKey(name: 'counted_cash') num? get countedCash;@JsonKey(name: 'cash_variance') num? get cashVariance;@JsonKey(name: 'cash_in') num get cashIn;@JsonKey(name: 'cash_out') num get cashOut;@JsonKey(name: 'cash_drop') num get cashDrop;@JsonKey(name: 'sales_by_method') Map<String, num> get salesByMethod;/// Code to name for every key of [salesByMethod], as the server resolved them. Null from
/// an older server, which the label falls back from.
@JsonKey(name: 'method_names') Map<String, String>? get methodNames;@JsonKey(name: 'non_cash_tenders') List<NonCashTenderLine> get nonCashTenders;@JsonKey(name: 'product_sales') List<ProductSalesLine> get productSales;
/// Create a copy of ShiftSummaryResponse
/// with the given fields replaced by the non-null parameter values.
@JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
$ShiftSummaryResponseCopyWith<ShiftSummaryResponse> get copyWith => _$ShiftSummaryResponseCopyWithImpl<ShiftSummaryResponse>(this as ShiftSummaryResponse, _$identity);

  /// Serializes this ShiftSummaryResponse to a JSON map.
  Map<String, dynamic> toJson();


@override
bool operator ==(Object other) {
  final _this = this as ShiftSummaryResponse;
  return identical(this, other) || (other.runtimeType == runtimeType&&other is ShiftSummaryResponse&&(identical(other.shiftId, _this.shiftId) || other.shiftId == _this.shiftId)&&(identical(other.number, _this.number) || other.number == _this.number)&&(identical(other.status, _this.status) || other.status == _this.status)&&(identical(other.outletId, _this.outletId) || other.outletId == _this.outletId)&&(identical(other.cashierId, _this.cashierId) || other.cashierId == _this.cashierId)&&(identical(other.cashierName, _this.cashierName) || other.cashierName == _this.cashierName)&&(identical(other.outletName, _this.outletName) || other.outletName == _this.outletName)&&(identical(other.openedAt, _this.openedAt) || other.openedAt == _this.openedAt)&&(identical(other.closedAt, _this.closedAt) || other.closedAt == _this.closedAt)&&(identical(other.notes, _this.notes) || other.notes == _this.notes)&&(identical(other.totalTransactions, _this.totalTransactions) || other.totalTransactions == _this.totalTransactions)&&(identical(other.totalSales, _this.totalSales) || other.totalSales == _this.totalSales)&&(identical(other.openingCash, _this.openingCash) || other.openingCash == _this.openingCash)&&(identical(other.expectedCash, _this.expectedCash) || other.expectedCash == _this.expectedCash)&&(identical(other.countedCash, _this.countedCash) || other.countedCash == _this.countedCash)&&(identical(other.cashVariance, _this.cashVariance) || other.cashVariance == _this.cashVariance)&&(identical(other.cashIn, _this.cashIn) || other.cashIn == _this.cashIn)&&(identical(other.cashOut, _this.cashOut) || other.cashOut == _this.cashOut)&&(identical(other.cashDrop, _this.cashDrop) || other.cashDrop == _this.cashDrop)&&const DeepCollectionEquality().equals(other.salesByMethod, _this.salesByMethod)&&const DeepCollectionEquality().equals(other.methodNames, _this.methodNames)&&const DeepCollectionEquality().equals(other.nonCashTenders, _this.nonCashTenders)&&const DeepCollectionEquality().equals(other.productSales, _this.productSales));
}

@JsonKey(includeFromJson: false, includeToJson: false)
@override
int get hashCode {
  final _this = this as ShiftSummaryResponse;
  return Object.hashAll([runtimeType,_this.shiftId,_this.number,_this.status,_this.outletId,_this.cashierId,_this.cashierName,_this.outletName,_this.openedAt,_this.closedAt,_this.notes,_this.totalTransactions,_this.totalSales,_this.openingCash,_this.expectedCash,_this.countedCash,_this.cashVariance,_this.cashIn,_this.cashOut,_this.cashDrop,const DeepCollectionEquality().hash(_this.salesByMethod),const DeepCollectionEquality().hash(_this.methodNames),const DeepCollectionEquality().hash(_this.nonCashTenders),const DeepCollectionEquality().hash(_this.productSales)]);
}

@override
String toString() {
  final _this = this as ShiftSummaryResponse;
  return 'ShiftSummaryResponse(shiftId: ${_this.shiftId}, number: ${_this.number}, status: ${_this.status}, outletId: ${_this.outletId}, cashierId: ${_this.cashierId}, cashierName: ${_this.cashierName}, outletName: ${_this.outletName}, openedAt: ${_this.openedAt}, closedAt: ${_this.closedAt}, notes: ${_this.notes}, totalTransactions: ${_this.totalTransactions}, totalSales: ${_this.totalSales}, openingCash: ${_this.openingCash}, expectedCash: ${_this.expectedCash}, countedCash: ${_this.countedCash}, cashVariance: ${_this.cashVariance}, cashIn: ${_this.cashIn}, cashOut: ${_this.cashOut}, cashDrop: ${_this.cashDrop}, salesByMethod: ${_this.salesByMethod}, methodNames: ${_this.methodNames}, nonCashTenders: ${_this.nonCashTenders}, productSales: ${_this.productSales})';
}


}

/// @nodoc
abstract mixin class $ShiftSummaryResponseCopyWith<$Res>  {
  factory $ShiftSummaryResponseCopyWith(ShiftSummaryResponse value, $Res Function(ShiftSummaryResponse) _then) = _$ShiftSummaryResponseCopyWithImpl;
@useResult
$Res call({
@JsonKey(name: 'shift_id') String shiftId, String number,@JsonKey(unknownEnumValue: JsonKey.nullForUndefinedEnumValue) ShiftStatus? status,@JsonKey(name: 'outlet_id') String outletId,@JsonKey(name: 'cashier_id') String cashierId,@JsonKey(name: 'cashier_name') String? cashierName,@JsonKey(name: 'outlet_name') String? outletName,@JsonKey(name: 'opened_at') String openedAt,@JsonKey(name: 'closed_at') String? closedAt, String? notes,@JsonKey(name: 'total_transactions') int totalTransactions,@JsonKey(name: 'total_sales') num totalSales,@JsonKey(name: 'opening_cash') num openingCash,@JsonKey(name: 'expected_cash') num expectedCash,@JsonKey(name: 'counted_cash') num? countedCash,@JsonKey(name: 'cash_variance') num? cashVariance,@JsonKey(name: 'cash_in') num cashIn,@JsonKey(name: 'cash_out') num cashOut,@JsonKey(name: 'cash_drop') num cashDrop,@JsonKey(name: 'sales_by_method') Map<String, num> salesByMethod,@JsonKey(name: 'method_names') Map<String, String>? methodNames,@JsonKey(name: 'non_cash_tenders') List<NonCashTenderLine> nonCashTenders,@JsonKey(name: 'product_sales') List<ProductSalesLine> productSales
});




}
/// @nodoc
class _$ShiftSummaryResponseCopyWithImpl<$Res>
    implements $ShiftSummaryResponseCopyWith<$Res> {
  _$ShiftSummaryResponseCopyWithImpl(this._self, this._then);

  final ShiftSummaryResponse _self;
  final $Res Function(ShiftSummaryResponse) _then;

/// Create a copy of ShiftSummaryResponse
/// with the given fields replaced by the non-null parameter values.
@pragma('vm:prefer-inline') @override $Res call({Object? shiftId = null,Object? number = null,Object? status = freezed,Object? outletId = null,Object? cashierId = null,Object? cashierName = freezed,Object? outletName = freezed,Object? openedAt = null,Object? closedAt = freezed,Object? notes = freezed,Object? totalTransactions = null,Object? totalSales = null,Object? openingCash = null,Object? expectedCash = null,Object? countedCash = freezed,Object? cashVariance = freezed,Object? cashIn = null,Object? cashOut = null,Object? cashDrop = null,Object? salesByMethod = null,Object? methodNames = freezed,Object? nonCashTenders = null,Object? productSales = null,}) {
  return _then(ShiftSummaryResponse(
shiftId: null == shiftId ? _self.shiftId : shiftId // ignore: cast_nullable_to_non_nullable
as String,number: null == number ? _self.number : number // ignore: cast_nullable_to_non_nullable
as String,status: freezed == status ? _self.status : status // ignore: cast_nullable_to_non_nullable
as ShiftStatus?,outletId: null == outletId ? _self.outletId : outletId // ignore: cast_nullable_to_non_nullable
as String,cashierId: null == cashierId ? _self.cashierId : cashierId // ignore: cast_nullable_to_non_nullable
as String,cashierName: freezed == cashierName ? _self.cashierName : cashierName // ignore: cast_nullable_to_non_nullable
as String?,outletName: freezed == outletName ? _self.outletName : outletName // ignore: cast_nullable_to_non_nullable
as String?,openedAt: null == openedAt ? _self.openedAt : openedAt // ignore: cast_nullable_to_non_nullable
as String,closedAt: freezed == closedAt ? _self.closedAt : closedAt // ignore: cast_nullable_to_non_nullable
as String?,notes: freezed == notes ? _self.notes : notes // ignore: cast_nullable_to_non_nullable
as String?,totalTransactions: null == totalTransactions ? _self.totalTransactions : totalTransactions // ignore: cast_nullable_to_non_nullable
as int,totalSales: null == totalSales ? _self.totalSales : totalSales // ignore: cast_nullable_to_non_nullable
as num,openingCash: null == openingCash ? _self.openingCash : openingCash // ignore: cast_nullable_to_non_nullable
as num,expectedCash: null == expectedCash ? _self.expectedCash : expectedCash // ignore: cast_nullable_to_non_nullable
as num,countedCash: freezed == countedCash ? _self.countedCash : countedCash // ignore: cast_nullable_to_non_nullable
as num?,cashVariance: freezed == cashVariance ? _self.cashVariance : cashVariance // ignore: cast_nullable_to_non_nullable
as num?,cashIn: null == cashIn ? _self.cashIn : cashIn // ignore: cast_nullable_to_non_nullable
as num,cashOut: null == cashOut ? _self.cashOut : cashOut // ignore: cast_nullable_to_non_nullable
as num,cashDrop: null == cashDrop ? _self.cashDrop : cashDrop // ignore: cast_nullable_to_non_nullable
as num,salesByMethod: null == salesByMethod ? _self.salesByMethod : salesByMethod // ignore: cast_nullable_to_non_nullable
as Map<String, num>,methodNames: freezed == methodNames ? _self.methodNames : methodNames // ignore: cast_nullable_to_non_nullable
as Map<String, String>?,nonCashTenders: null == nonCashTenders ? _self.nonCashTenders : nonCashTenders // ignore: cast_nullable_to_non_nullable
as List<NonCashTenderLine>,productSales: null == productSales ? _self.productSales : productSales // ignore: cast_nullable_to_non_nullable
as List<ProductSalesLine>,
  ));
}

}


/// Adds pattern-matching-related methods to [ShiftSummaryResponse].
extension ShiftSummaryResponsePatterns on ShiftSummaryResponse {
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

@optionalTypeArgs TResult maybeMap<TResult extends Object?>(TResult Function( _ShiftSummaryResponse value)?  $default,{required TResult orElse(),}){
final _that = this;
switch (_that) {
case _ShiftSummaryResponse() when $default != null:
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

@optionalTypeArgs TResult map<TResult extends Object?>(TResult Function( _ShiftSummaryResponse value)  $default,){
final _that = this;
switch (_that) {
case _ShiftSummaryResponse():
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

@optionalTypeArgs TResult? mapOrNull<TResult extends Object?>(TResult? Function( _ShiftSummaryResponse value)?  $default,){
final _that = this;
switch (_that) {
case _ShiftSummaryResponse() when $default != null:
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

@optionalTypeArgs TResult maybeWhen<TResult extends Object?>(TResult Function(@JsonKey(name: 'shift_id')  String shiftId,  String number, @JsonKey(unknownEnumValue: JsonKey.nullForUndefinedEnumValue)  ShiftStatus? status, @JsonKey(name: 'outlet_id')  String outletId, @JsonKey(name: 'cashier_id')  String cashierId, @JsonKey(name: 'cashier_name')  String? cashierName, @JsonKey(name: 'outlet_name')  String? outletName, @JsonKey(name: 'opened_at')  String openedAt, @JsonKey(name: 'closed_at')  String? closedAt,  String? notes, @JsonKey(name: 'total_transactions')  int totalTransactions, @JsonKey(name: 'total_sales')  num totalSales, @JsonKey(name: 'opening_cash')  num openingCash, @JsonKey(name: 'expected_cash')  num expectedCash, @JsonKey(name: 'counted_cash')  num? countedCash, @JsonKey(name: 'cash_variance')  num? cashVariance, @JsonKey(name: 'cash_in')  num cashIn, @JsonKey(name: 'cash_out')  num cashOut, @JsonKey(name: 'cash_drop')  num cashDrop, @JsonKey(name: 'sales_by_method')  Map<String, num> salesByMethod, @JsonKey(name: 'method_names')  Map<String, String>? methodNames, @JsonKey(name: 'non_cash_tenders')  List<NonCashTenderLine> nonCashTenders, @JsonKey(name: 'product_sales')  List<ProductSalesLine> productSales)?  $default,{required TResult orElse(),}) {final _that = this;
switch (_that) {
case _ShiftSummaryResponse() when $default != null:
return $default(_that.shiftId,_that.number,_that.status,_that.outletId,_that.cashierId,_that.cashierName,_that.outletName,_that.openedAt,_that.closedAt,_that.notes,_that.totalTransactions,_that.totalSales,_that.openingCash,_that.expectedCash,_that.countedCash,_that.cashVariance,_that.cashIn,_that.cashOut,_that.cashDrop,_that.salesByMethod,_that.methodNames,_that.nonCashTenders,_that.productSales);case _:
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

@optionalTypeArgs TResult when<TResult extends Object?>(TResult Function(@JsonKey(name: 'shift_id')  String shiftId,  String number, @JsonKey(unknownEnumValue: JsonKey.nullForUndefinedEnumValue)  ShiftStatus? status, @JsonKey(name: 'outlet_id')  String outletId, @JsonKey(name: 'cashier_id')  String cashierId, @JsonKey(name: 'cashier_name')  String? cashierName, @JsonKey(name: 'outlet_name')  String? outletName, @JsonKey(name: 'opened_at')  String openedAt, @JsonKey(name: 'closed_at')  String? closedAt,  String? notes, @JsonKey(name: 'total_transactions')  int totalTransactions, @JsonKey(name: 'total_sales')  num totalSales, @JsonKey(name: 'opening_cash')  num openingCash, @JsonKey(name: 'expected_cash')  num expectedCash, @JsonKey(name: 'counted_cash')  num? countedCash, @JsonKey(name: 'cash_variance')  num? cashVariance, @JsonKey(name: 'cash_in')  num cashIn, @JsonKey(name: 'cash_out')  num cashOut, @JsonKey(name: 'cash_drop')  num cashDrop, @JsonKey(name: 'sales_by_method')  Map<String, num> salesByMethod, @JsonKey(name: 'method_names')  Map<String, String>? methodNames, @JsonKey(name: 'non_cash_tenders')  List<NonCashTenderLine> nonCashTenders, @JsonKey(name: 'product_sales')  List<ProductSalesLine> productSales)  $default,) {final _that = this;
switch (_that) {
case _ShiftSummaryResponse():
return $default(_that.shiftId,_that.number,_that.status,_that.outletId,_that.cashierId,_that.cashierName,_that.outletName,_that.openedAt,_that.closedAt,_that.notes,_that.totalTransactions,_that.totalSales,_that.openingCash,_that.expectedCash,_that.countedCash,_that.cashVariance,_that.cashIn,_that.cashOut,_that.cashDrop,_that.salesByMethod,_that.methodNames,_that.nonCashTenders,_that.productSales);case _:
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

@optionalTypeArgs TResult? whenOrNull<TResult extends Object?>(TResult? Function(@JsonKey(name: 'shift_id')  String shiftId,  String number, @JsonKey(unknownEnumValue: JsonKey.nullForUndefinedEnumValue)  ShiftStatus? status, @JsonKey(name: 'outlet_id')  String outletId, @JsonKey(name: 'cashier_id')  String cashierId, @JsonKey(name: 'cashier_name')  String? cashierName, @JsonKey(name: 'outlet_name')  String? outletName, @JsonKey(name: 'opened_at')  String openedAt, @JsonKey(name: 'closed_at')  String? closedAt,  String? notes, @JsonKey(name: 'total_transactions')  int totalTransactions, @JsonKey(name: 'total_sales')  num totalSales, @JsonKey(name: 'opening_cash')  num openingCash, @JsonKey(name: 'expected_cash')  num expectedCash, @JsonKey(name: 'counted_cash')  num? countedCash, @JsonKey(name: 'cash_variance')  num? cashVariance, @JsonKey(name: 'cash_in')  num cashIn, @JsonKey(name: 'cash_out')  num cashOut, @JsonKey(name: 'cash_drop')  num cashDrop, @JsonKey(name: 'sales_by_method')  Map<String, num> salesByMethod, @JsonKey(name: 'method_names')  Map<String, String>? methodNames, @JsonKey(name: 'non_cash_tenders')  List<NonCashTenderLine> nonCashTenders, @JsonKey(name: 'product_sales')  List<ProductSalesLine> productSales)?  $default,) {final _that = this;
switch (_that) {
case _ShiftSummaryResponse() when $default != null:
return $default(_that.shiftId,_that.number,_that.status,_that.outletId,_that.cashierId,_that.cashierName,_that.outletName,_that.openedAt,_that.closedAt,_that.notes,_that.totalTransactions,_that.totalSales,_that.openingCash,_that.expectedCash,_that.countedCash,_that.cashVariance,_that.cashIn,_that.cashOut,_that.cashDrop,_that.salesByMethod,_that.methodNames,_that.nonCashTenders,_that.productSales);case _:
  return null;

}
}

}

/// @nodoc
@JsonSerializable()

class _ShiftSummaryResponse implements ShiftSummaryResponse {
  const _ShiftSummaryResponse({@JsonKey(name: 'shift_id') required this.shiftId, required this.number, @JsonKey(unknownEnumValue: JsonKey.nullForUndefinedEnumValue) this.status, @JsonKey(name: 'outlet_id') required this.outletId, @JsonKey(name: 'cashier_id') required this.cashierId, @JsonKey(name: 'cashier_name') this.cashierName, @JsonKey(name: 'outlet_name') this.outletName, @JsonKey(name: 'opened_at') required this.openedAt, @JsonKey(name: 'closed_at') this.closedAt, this.notes, @JsonKey(name: 'total_transactions') required this.totalTransactions, @JsonKey(name: 'total_sales') required this.totalSales, @JsonKey(name: 'opening_cash') required this.openingCash, @JsonKey(name: 'expected_cash') required this.expectedCash, @JsonKey(name: 'counted_cash') this.countedCash, @JsonKey(name: 'cash_variance') this.cashVariance, @JsonKey(name: 'cash_in') required this.cashIn, @JsonKey(name: 'cash_out') required this.cashOut, @JsonKey(name: 'cash_drop') required this.cashDrop, @JsonKey(name: 'sales_by_method')  Map<String, num> salesByMethod = const <String, num>{}, @JsonKey(name: 'method_names')  Map<String, String>? methodNames, @JsonKey(name: 'non_cash_tenders')  List<NonCashTenderLine> nonCashTenders = const <NonCashTenderLine>[], @JsonKey(name: 'product_sales')  List<ProductSalesLine> productSales = const <ProductSalesLine>[]}): _salesByMethod = salesByMethod,_methodNames = methodNames,_nonCashTenders = nonCashTenders,_productSales = productSales;
  factory _ShiftSummaryResponse.fromJson(Map<String, dynamic> json) => _$ShiftSummaryResponseFromJson(json);

@override@JsonKey(name: 'shift_id') final  String shiftId;
@override final  String number;
/// An unknown value reads as `null`, the way `ProductType` does: a newer API must not
/// take the closing screen down. `null` is treated as "not open", so no close action
/// is offered for a shift whose state this build cannot read.
@override@JsonKey(unknownEnumValue: JsonKey.nullForUndefinedEnumValue) final  ShiftStatus? status;
@override@JsonKey(name: 'outlet_id') final  String outletId;
@override@JsonKey(name: 'cashier_id') final  String cashierId;
@override@JsonKey(name: 'cashier_name') final  String? cashierName;
@override@JsonKey(name: 'outlet_name') final  String? outletName;
@override@JsonKey(name: 'opened_at') final  String openedAt;
@override@JsonKey(name: 'closed_at') final  String? closedAt;
@override final  String? notes;
@override@JsonKey(name: 'total_transactions') final  int totalTransactions;
@override@JsonKey(name: 'total_sales') final  num totalSales;
@override@JsonKey(name: 'opening_cash') final  num openingCash;
@override@JsonKey(name: 'expected_cash') final  num expectedCash;
@override@JsonKey(name: 'counted_cash') final  num? countedCash;
@override@JsonKey(name: 'cash_variance') final  num? cashVariance;
@override@JsonKey(name: 'cash_in') final  num cashIn;
@override@JsonKey(name: 'cash_out') final  num cashOut;
@override@JsonKey(name: 'cash_drop') final  num cashDrop;
 final  Map<String, num> _salesByMethod;
@override@JsonKey(name: 'sales_by_method') Map<String, num> get salesByMethod {
  if (_salesByMethod is EqualUnmodifiableMapView) return _salesByMethod;
  // ignore: implicit_dynamic_type
  return EqualUnmodifiableMapView(_salesByMethod);
}

/// Code to name for every key of [salesByMethod], as the server resolved them. Null from
/// an older server, which the label falls back from.
 final  Map<String, String>? _methodNames;
/// Code to name for every key of [salesByMethod], as the server resolved them. Null from
/// an older server, which the label falls back from.
@override@JsonKey(name: 'method_names') Map<String, String>? get methodNames {
  final value = _methodNames;
  if (value == null) return null;
  if (_methodNames is EqualUnmodifiableMapView) return _methodNames;
  // ignore: implicit_dynamic_type
  return EqualUnmodifiableMapView(value);
}

 final  List<NonCashTenderLine> _nonCashTenders;
@override@JsonKey(name: 'non_cash_tenders') List<NonCashTenderLine> get nonCashTenders {
  if (_nonCashTenders is EqualUnmodifiableListView) return _nonCashTenders;
  // ignore: implicit_dynamic_type
  return EqualUnmodifiableListView(_nonCashTenders);
}

 final  List<ProductSalesLine> _productSales;
@override@JsonKey(name: 'product_sales') List<ProductSalesLine> get productSales {
  if (_productSales is EqualUnmodifiableListView) return _productSales;
  // ignore: implicit_dynamic_type
  return EqualUnmodifiableListView(_productSales);
}


/// Create a copy of ShiftSummaryResponse
/// with the given fields replaced by the non-null parameter values.
@override @JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
_$ShiftSummaryResponseCopyWith<_ShiftSummaryResponse> get copyWith => __$ShiftSummaryResponseCopyWithImpl<_ShiftSummaryResponse>(this, _$identity);

@override
Map<String, dynamic> toJson() {
  return _$ShiftSummaryResponseToJson(this, );
}

@override
bool operator ==(Object other) {
    return identical(this, other) || (other.runtimeType == runtimeType&&other is _ShiftSummaryResponse&&(identical(other.shiftId, shiftId) || other.shiftId == shiftId)&&(identical(other.number, number) || other.number == number)&&(identical(other.status, status) || other.status == status)&&(identical(other.outletId, outletId) || other.outletId == outletId)&&(identical(other.cashierId, cashierId) || other.cashierId == cashierId)&&(identical(other.cashierName, cashierName) || other.cashierName == cashierName)&&(identical(other.outletName, outletName) || other.outletName == outletName)&&(identical(other.openedAt, openedAt) || other.openedAt == openedAt)&&(identical(other.closedAt, closedAt) || other.closedAt == closedAt)&&(identical(other.notes, notes) || other.notes == notes)&&(identical(other.totalTransactions, totalTransactions) || other.totalTransactions == totalTransactions)&&(identical(other.totalSales, totalSales) || other.totalSales == totalSales)&&(identical(other.openingCash, openingCash) || other.openingCash == openingCash)&&(identical(other.expectedCash, expectedCash) || other.expectedCash == expectedCash)&&(identical(other.countedCash, countedCash) || other.countedCash == countedCash)&&(identical(other.cashVariance, cashVariance) || other.cashVariance == cashVariance)&&(identical(other.cashIn, cashIn) || other.cashIn == cashIn)&&(identical(other.cashOut, cashOut) || other.cashOut == cashOut)&&(identical(other.cashDrop, cashDrop) || other.cashDrop == cashDrop)&&const DeepCollectionEquality().equals(other.salesByMethod, _salesByMethod)&&const DeepCollectionEquality().equals(other.methodNames, _methodNames)&&const DeepCollectionEquality().equals(other.nonCashTenders, _nonCashTenders)&&const DeepCollectionEquality().equals(other.productSales, _productSales));
}

@JsonKey(includeFromJson: false, includeToJson: false)
@override
int get hashCode {
    return Object.hashAll([runtimeType,shiftId,number,status,outletId,cashierId,cashierName,outletName,openedAt,closedAt,notes,totalTransactions,totalSales,openingCash,expectedCash,countedCash,cashVariance,cashIn,cashOut,cashDrop,const DeepCollectionEquality().hash(_salesByMethod),const DeepCollectionEquality().hash(_methodNames),const DeepCollectionEquality().hash(_nonCashTenders),const DeepCollectionEquality().hash(_productSales)]);
}

@override
String toString() {
    return 'ShiftSummaryResponse(shiftId: $shiftId, number: $number, status: $status, outletId: $outletId, cashierId: $cashierId, cashierName: $cashierName, outletName: $outletName, openedAt: $openedAt, closedAt: $closedAt, notes: $notes, totalTransactions: $totalTransactions, totalSales: $totalSales, openingCash: $openingCash, expectedCash: $expectedCash, countedCash: $countedCash, cashVariance: $cashVariance, cashIn: $cashIn, cashOut: $cashOut, cashDrop: $cashDrop, salesByMethod: $salesByMethod, methodNames: $methodNames, nonCashTenders: $nonCashTenders, productSales: $productSales)';
}


}

/// @nodoc
abstract mixin class _$ShiftSummaryResponseCopyWith<$Res> implements $ShiftSummaryResponseCopyWith<$Res> {
  factory _$ShiftSummaryResponseCopyWith(_ShiftSummaryResponse value, $Res Function(_ShiftSummaryResponse) _then) = __$ShiftSummaryResponseCopyWithImpl;
@override @useResult
$Res call({
@JsonKey(name: 'shift_id') String shiftId, String number,@JsonKey(unknownEnumValue: JsonKey.nullForUndefinedEnumValue) ShiftStatus? status,@JsonKey(name: 'outlet_id') String outletId,@JsonKey(name: 'cashier_id') String cashierId,@JsonKey(name: 'cashier_name') String? cashierName,@JsonKey(name: 'outlet_name') String? outletName,@JsonKey(name: 'opened_at') String openedAt,@JsonKey(name: 'closed_at') String? closedAt, String? notes,@JsonKey(name: 'total_transactions') int totalTransactions,@JsonKey(name: 'total_sales') num totalSales,@JsonKey(name: 'opening_cash') num openingCash,@JsonKey(name: 'expected_cash') num expectedCash,@JsonKey(name: 'counted_cash') num? countedCash,@JsonKey(name: 'cash_variance') num? cashVariance,@JsonKey(name: 'cash_in') num cashIn,@JsonKey(name: 'cash_out') num cashOut,@JsonKey(name: 'cash_drop') num cashDrop,@JsonKey(name: 'sales_by_method') Map<String, num> salesByMethod,@JsonKey(name: 'method_names') Map<String, String>? methodNames,@JsonKey(name: 'non_cash_tenders') List<NonCashTenderLine> nonCashTenders,@JsonKey(name: 'product_sales') List<ProductSalesLine> productSales
});




}
/// @nodoc
class __$ShiftSummaryResponseCopyWithImpl<$Res>
    implements _$ShiftSummaryResponseCopyWith<$Res> {
  __$ShiftSummaryResponseCopyWithImpl(this._self, this._then);

  final _ShiftSummaryResponse _self;
  final $Res Function(_ShiftSummaryResponse) _then;

/// Create a copy of ShiftSummaryResponse
/// with the given fields replaced by the non-null parameter values.
@override @pragma('vm:prefer-inline') $Res call({Object? shiftId = null,Object? number = null,Object? status = freezed,Object? outletId = null,Object? cashierId = null,Object? cashierName = freezed,Object? outletName = freezed,Object? openedAt = null,Object? closedAt = freezed,Object? notes = freezed,Object? totalTransactions = null,Object? totalSales = null,Object? openingCash = null,Object? expectedCash = null,Object? countedCash = freezed,Object? cashVariance = freezed,Object? cashIn = null,Object? cashOut = null,Object? cashDrop = null,Object? salesByMethod = null,Object? methodNames = freezed,Object? nonCashTenders = null,Object? productSales = null,}) {
  return _then(_ShiftSummaryResponse(
shiftId: null == shiftId ? _self.shiftId : shiftId // ignore: cast_nullable_to_non_nullable
as String,number: null == number ? _self.number : number // ignore: cast_nullable_to_non_nullable
as String,status: freezed == status ? _self.status : status // ignore: cast_nullable_to_non_nullable
as ShiftStatus?,outletId: null == outletId ? _self.outletId : outletId // ignore: cast_nullable_to_non_nullable
as String,cashierId: null == cashierId ? _self.cashierId : cashierId // ignore: cast_nullable_to_non_nullable
as String,cashierName: freezed == cashierName ? _self.cashierName : cashierName // ignore: cast_nullable_to_non_nullable
as String?,outletName: freezed == outletName ? _self.outletName : outletName // ignore: cast_nullable_to_non_nullable
as String?,openedAt: null == openedAt ? _self.openedAt : openedAt // ignore: cast_nullable_to_non_nullable
as String,closedAt: freezed == closedAt ? _self.closedAt : closedAt // ignore: cast_nullable_to_non_nullable
as String?,notes: freezed == notes ? _self.notes : notes // ignore: cast_nullable_to_non_nullable
as String?,totalTransactions: null == totalTransactions ? _self.totalTransactions : totalTransactions // ignore: cast_nullable_to_non_nullable
as int,totalSales: null == totalSales ? _self.totalSales : totalSales // ignore: cast_nullable_to_non_nullable
as num,openingCash: null == openingCash ? _self.openingCash : openingCash // ignore: cast_nullable_to_non_nullable
as num,expectedCash: null == expectedCash ? _self.expectedCash : expectedCash // ignore: cast_nullable_to_non_nullable
as num,countedCash: freezed == countedCash ? _self.countedCash : countedCash // ignore: cast_nullable_to_non_nullable
as num?,cashVariance: freezed == cashVariance ? _self.cashVariance : cashVariance // ignore: cast_nullable_to_non_nullable
as num?,cashIn: null == cashIn ? _self.cashIn : cashIn // ignore: cast_nullable_to_non_nullable
as num,cashOut: null == cashOut ? _self.cashOut : cashOut // ignore: cast_nullable_to_non_nullable
as num,cashDrop: null == cashDrop ? _self.cashDrop : cashDrop // ignore: cast_nullable_to_non_nullable
as num,salesByMethod: null == salesByMethod ? _self._salesByMethod : salesByMethod // ignore: cast_nullable_to_non_nullable
as Map<String, num>,methodNames: freezed == methodNames ? _self._methodNames : methodNames // ignore: cast_nullable_to_non_nullable
as Map<String, String>?,nonCashTenders: null == nonCashTenders ? _self._nonCashTenders : nonCashTenders // ignore: cast_nullable_to_non_nullable
as List<NonCashTenderLine>,productSales: null == productSales ? _self._productSales : productSales // ignore: cast_nullable_to_non_nullable
as List<ProductSalesLine>,
  ));
}


}


/// @nodoc
mixin _$POSCashMovement {

 String get id;@JsonKey(name: 'shift_id') String get shiftId; CashMovementType get type; num get amount; String get reason;@JsonKey(name: 'created_at') String get createdAt; NamedRef? get creator; NamedRef? get product;
/// Create a copy of POSCashMovement
/// with the given fields replaced by the non-null parameter values.
@JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
$POSCashMovementCopyWith<POSCashMovement> get copyWith => _$POSCashMovementCopyWithImpl<POSCashMovement>(this as POSCashMovement, _$identity);

  /// Serializes this POSCashMovement to a JSON map.
  Map<String, dynamic> toJson();


@override
bool operator ==(Object other) {
  final _this = this as POSCashMovement;
  return identical(this, other) || (other.runtimeType == runtimeType&&other is POSCashMovement&&(identical(other.id, _this.id) || other.id == _this.id)&&(identical(other.shiftId, _this.shiftId) || other.shiftId == _this.shiftId)&&(identical(other.type, _this.type) || other.type == _this.type)&&(identical(other.amount, _this.amount) || other.amount == _this.amount)&&(identical(other.reason, _this.reason) || other.reason == _this.reason)&&(identical(other.createdAt, _this.createdAt) || other.createdAt == _this.createdAt)&&(identical(other.creator, _this.creator) || other.creator == _this.creator)&&(identical(other.product, _this.product) || other.product == _this.product));
}

@JsonKey(includeFromJson: false, includeToJson: false)
@override
int get hashCode {
  final _this = this as POSCashMovement;
  return Object.hash(runtimeType,_this.id,_this.shiftId,_this.type,_this.amount,_this.reason,_this.createdAt,_this.creator,_this.product);
}

@override
String toString() {
  final _this = this as POSCashMovement;
  return 'POSCashMovement(id: ${_this.id}, shiftId: ${_this.shiftId}, type: ${_this.type}, amount: ${_this.amount}, reason: ${_this.reason}, createdAt: ${_this.createdAt}, creator: ${_this.creator}, product: ${_this.product})';
}


}

/// @nodoc
abstract mixin class $POSCashMovementCopyWith<$Res>  {
  factory $POSCashMovementCopyWith(POSCashMovement value, $Res Function(POSCashMovement) _then) = _$POSCashMovementCopyWithImpl;
@useResult
$Res call({
 String id,@JsonKey(name: 'shift_id') String shiftId, CashMovementType type, num amount, String reason,@JsonKey(name: 'created_at') String createdAt, NamedRef? creator, NamedRef? product
});


$NamedRefCopyWith<$Res>? get creator;$NamedRefCopyWith<$Res>? get product;

}
/// @nodoc
class _$POSCashMovementCopyWithImpl<$Res>
    implements $POSCashMovementCopyWith<$Res> {
  _$POSCashMovementCopyWithImpl(this._self, this._then);

  final POSCashMovement _self;
  final $Res Function(POSCashMovement) _then;

/// Create a copy of POSCashMovement
/// with the given fields replaced by the non-null parameter values.
@pragma('vm:prefer-inline') @override $Res call({Object? id = null,Object? shiftId = null,Object? type = null,Object? amount = null,Object? reason = null,Object? createdAt = null,Object? creator = freezed,Object? product = freezed,}) {
  return _then(POSCashMovement(
id: null == id ? _self.id : id // ignore: cast_nullable_to_non_nullable
as String,shiftId: null == shiftId ? _self.shiftId : shiftId // ignore: cast_nullable_to_non_nullable
as String,type: null == type ? _self.type : type // ignore: cast_nullable_to_non_nullable
as CashMovementType,amount: null == amount ? _self.amount : amount // ignore: cast_nullable_to_non_nullable
as num,reason: null == reason ? _self.reason : reason // ignore: cast_nullable_to_non_nullable
as String,createdAt: null == createdAt ? _self.createdAt : createdAt // ignore: cast_nullable_to_non_nullable
as String,creator: freezed == creator ? _self.creator : creator // ignore: cast_nullable_to_non_nullable
as NamedRef?,product: freezed == product ? _self.product : product // ignore: cast_nullable_to_non_nullable
as NamedRef?,
  ));
}
/// Create a copy of POSCashMovement
/// with the given fields replaced by the non-null parameter values.
@override
@pragma('vm:prefer-inline')
$NamedRefCopyWith<$Res>? get creator {
    if (_self.creator == null) {
    return null;
  }

  return $NamedRefCopyWith<$Res>(_self.creator!, (value) {
    return _then(_self.copyWith(creator: value));
  });
}/// Create a copy of POSCashMovement
/// with the given fields replaced by the non-null parameter values.
@override
@pragma('vm:prefer-inline')
$NamedRefCopyWith<$Res>? get product {
    if (_self.product == null) {
    return null;
  }

  return $NamedRefCopyWith<$Res>(_self.product!, (value) {
    return _then(_self.copyWith(product: value));
  });
}
}


/// Adds pattern-matching-related methods to [POSCashMovement].
extension POSCashMovementPatterns on POSCashMovement {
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

@optionalTypeArgs TResult maybeMap<TResult extends Object?>(TResult Function( _POSCashMovement value)?  $default,{required TResult orElse(),}){
final _that = this;
switch (_that) {
case _POSCashMovement() when $default != null:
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

@optionalTypeArgs TResult map<TResult extends Object?>(TResult Function( _POSCashMovement value)  $default,){
final _that = this;
switch (_that) {
case _POSCashMovement():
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

@optionalTypeArgs TResult? mapOrNull<TResult extends Object?>(TResult? Function( _POSCashMovement value)?  $default,){
final _that = this;
switch (_that) {
case _POSCashMovement() when $default != null:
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

@optionalTypeArgs TResult maybeWhen<TResult extends Object?>(TResult Function( String id, @JsonKey(name: 'shift_id')  String shiftId,  CashMovementType type,  num amount,  String reason, @JsonKey(name: 'created_at')  String createdAt,  NamedRef? creator,  NamedRef? product)?  $default,{required TResult orElse(),}) {final _that = this;
switch (_that) {
case _POSCashMovement() when $default != null:
return $default(_that.id,_that.shiftId,_that.type,_that.amount,_that.reason,_that.createdAt,_that.creator,_that.product);case _:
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

@optionalTypeArgs TResult when<TResult extends Object?>(TResult Function( String id, @JsonKey(name: 'shift_id')  String shiftId,  CashMovementType type,  num amount,  String reason, @JsonKey(name: 'created_at')  String createdAt,  NamedRef? creator,  NamedRef? product)  $default,) {final _that = this;
switch (_that) {
case _POSCashMovement():
return $default(_that.id,_that.shiftId,_that.type,_that.amount,_that.reason,_that.createdAt,_that.creator,_that.product);case _:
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

@optionalTypeArgs TResult? whenOrNull<TResult extends Object?>(TResult? Function( String id, @JsonKey(name: 'shift_id')  String shiftId,  CashMovementType type,  num amount,  String reason, @JsonKey(name: 'created_at')  String createdAt,  NamedRef? creator,  NamedRef? product)?  $default,) {final _that = this;
switch (_that) {
case _POSCashMovement() when $default != null:
return $default(_that.id,_that.shiftId,_that.type,_that.amount,_that.reason,_that.createdAt,_that.creator,_that.product);case _:
  return null;

}
}

}

/// @nodoc
@JsonSerializable()

class _POSCashMovement implements POSCashMovement {
  const _POSCashMovement({required this.id, @JsonKey(name: 'shift_id') required this.shiftId, required this.type, required this.amount, required this.reason, @JsonKey(name: 'created_at') required this.createdAt, this.creator, this.product});
  factory _POSCashMovement.fromJson(Map<String, dynamic> json) => _$POSCashMovementFromJson(json);

@override final  String id;
@override@JsonKey(name: 'shift_id') final  String shiftId;
@override final  CashMovementType type;
@override final  num amount;
@override final  String reason;
@override@JsonKey(name: 'created_at') final  String createdAt;
@override final  NamedRef? creator;
@override final  NamedRef? product;

/// Create a copy of POSCashMovement
/// with the given fields replaced by the non-null parameter values.
@override @JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
_$POSCashMovementCopyWith<_POSCashMovement> get copyWith => __$POSCashMovementCopyWithImpl<_POSCashMovement>(this, _$identity);

@override
Map<String, dynamic> toJson() {
  return _$POSCashMovementToJson(this, );
}

@override
bool operator ==(Object other) {
    return identical(this, other) || (other.runtimeType == runtimeType&&other is _POSCashMovement&&(identical(other.id, id) || other.id == id)&&(identical(other.shiftId, shiftId) || other.shiftId == shiftId)&&(identical(other.type, type) || other.type == type)&&(identical(other.amount, amount) || other.amount == amount)&&(identical(other.reason, reason) || other.reason == reason)&&(identical(other.createdAt, createdAt) || other.createdAt == createdAt)&&(identical(other.creator, creator) || other.creator == creator)&&(identical(other.product, product) || other.product == product));
}

@JsonKey(includeFromJson: false, includeToJson: false)
@override
int get hashCode {
    return Object.hash(runtimeType,id,shiftId,type,amount,reason,createdAt,creator,product);
}

@override
String toString() {
    return 'POSCashMovement(id: $id, shiftId: $shiftId, type: $type, amount: $amount, reason: $reason, createdAt: $createdAt, creator: $creator, product: $product)';
}


}

/// @nodoc
abstract mixin class _$POSCashMovementCopyWith<$Res> implements $POSCashMovementCopyWith<$Res> {
  factory _$POSCashMovementCopyWith(_POSCashMovement value, $Res Function(_POSCashMovement) _then) = __$POSCashMovementCopyWithImpl;
@override @useResult
$Res call({
 String id,@JsonKey(name: 'shift_id') String shiftId, CashMovementType type, num amount, String reason,@JsonKey(name: 'created_at') String createdAt, NamedRef? creator, NamedRef? product
});


@override $NamedRefCopyWith<$Res>? get creator;@override $NamedRefCopyWith<$Res>? get product;

}
/// @nodoc
class __$POSCashMovementCopyWithImpl<$Res>
    implements _$POSCashMovementCopyWith<$Res> {
  __$POSCashMovementCopyWithImpl(this._self, this._then);

  final _POSCashMovement _self;
  final $Res Function(_POSCashMovement) _then;

/// Create a copy of POSCashMovement
/// with the given fields replaced by the non-null parameter values.
@override @pragma('vm:prefer-inline') $Res call({Object? id = null,Object? shiftId = null,Object? type = null,Object? amount = null,Object? reason = null,Object? createdAt = null,Object? creator = freezed,Object? product = freezed,}) {
  return _then(_POSCashMovement(
id: null == id ? _self.id : id // ignore: cast_nullable_to_non_nullable
as String,shiftId: null == shiftId ? _self.shiftId : shiftId // ignore: cast_nullable_to_non_nullable
as String,type: null == type ? _self.type : type // ignore: cast_nullable_to_non_nullable
as CashMovementType,amount: null == amount ? _self.amount : amount // ignore: cast_nullable_to_non_nullable
as num,reason: null == reason ? _self.reason : reason // ignore: cast_nullable_to_non_nullable
as String,createdAt: null == createdAt ? _self.createdAt : createdAt // ignore: cast_nullable_to_non_nullable
as String,creator: freezed == creator ? _self.creator : creator // ignore: cast_nullable_to_non_nullable
as NamedRef?,product: freezed == product ? _self.product : product // ignore: cast_nullable_to_non_nullable
as NamedRef?,
  ));
}

/// Create a copy of POSCashMovement
/// with the given fields replaced by the non-null parameter values.
@override
@pragma('vm:prefer-inline')
$NamedRefCopyWith<$Res>? get creator {
    if (_self.creator == null) {
    return null;
  }

  return $NamedRefCopyWith<$Res>(_self.creator!, (value) {
    return _then(_self.copyWith(creator: value));
  });
}/// Create a copy of POSCashMovement
/// with the given fields replaced by the non-null parameter values.
@override
@pragma('vm:prefer-inline')
$NamedRefCopyWith<$Res>? get product {
    if (_self.product == null) {
    return null;
  }

  return $NamedRefCopyWith<$Res>(_self.product!, (value) {
    return _then(_self.copyWith(product: value));
  });
}
}


/// @nodoc
mixin _$CashMovementDTO {

 CashMovementType get type; num get amount; String get reason;@JsonKey(name: 'account_id') String? get accountId;@JsonKey(name: 'product_id') String? get productId;
/// Create a copy of CashMovementDTO
/// with the given fields replaced by the non-null parameter values.
@JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
$CashMovementDTOCopyWith<CashMovementDTO> get copyWith => _$CashMovementDTOCopyWithImpl<CashMovementDTO>(this as CashMovementDTO, _$identity);

  /// Serializes this CashMovementDTO to a JSON map.
  Map<String, dynamic> toJson();


@override
bool operator ==(Object other) {
  final _this = this as CashMovementDTO;
  return identical(this, other) || (other.runtimeType == runtimeType&&other is CashMovementDTO&&(identical(other.type, _this.type) || other.type == _this.type)&&(identical(other.amount, _this.amount) || other.amount == _this.amount)&&(identical(other.reason, _this.reason) || other.reason == _this.reason)&&(identical(other.accountId, _this.accountId) || other.accountId == _this.accountId)&&(identical(other.productId, _this.productId) || other.productId == _this.productId));
}

@JsonKey(includeFromJson: false, includeToJson: false)
@override
int get hashCode {
  final _this = this as CashMovementDTO;
  return Object.hash(runtimeType,_this.type,_this.amount,_this.reason,_this.accountId,_this.productId);
}

@override
String toString() {
  final _this = this as CashMovementDTO;
  return 'CashMovementDTO(type: ${_this.type}, amount: ${_this.amount}, reason: ${_this.reason}, accountId: ${_this.accountId}, productId: ${_this.productId})';
}


}

/// @nodoc
abstract mixin class $CashMovementDTOCopyWith<$Res>  {
  factory $CashMovementDTOCopyWith(CashMovementDTO value, $Res Function(CashMovementDTO) _then) = _$CashMovementDTOCopyWithImpl;
@useResult
$Res call({
 CashMovementType type, num amount, String reason,@JsonKey(name: 'account_id') String? accountId,@JsonKey(name: 'product_id') String? productId
});




}
/// @nodoc
class _$CashMovementDTOCopyWithImpl<$Res>
    implements $CashMovementDTOCopyWith<$Res> {
  _$CashMovementDTOCopyWithImpl(this._self, this._then);

  final CashMovementDTO _self;
  final $Res Function(CashMovementDTO) _then;

/// Create a copy of CashMovementDTO
/// with the given fields replaced by the non-null parameter values.
@pragma('vm:prefer-inline') @override $Res call({Object? type = null,Object? amount = null,Object? reason = null,Object? accountId = freezed,Object? productId = freezed,}) {
  return _then(CashMovementDTO(
type: null == type ? _self.type : type // ignore: cast_nullable_to_non_nullable
as CashMovementType,amount: null == amount ? _self.amount : amount // ignore: cast_nullable_to_non_nullable
as num,reason: null == reason ? _self.reason : reason // ignore: cast_nullable_to_non_nullable
as String,accountId: freezed == accountId ? _self.accountId : accountId // ignore: cast_nullable_to_non_nullable
as String?,productId: freezed == productId ? _self.productId : productId // ignore: cast_nullable_to_non_nullable
as String?,
  ));
}

}


/// Adds pattern-matching-related methods to [CashMovementDTO].
extension CashMovementDTOPatterns on CashMovementDTO {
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

@optionalTypeArgs TResult maybeMap<TResult extends Object?>(TResult Function( _CashMovementDTO value)?  $default,{required TResult orElse(),}){
final _that = this;
switch (_that) {
case _CashMovementDTO() when $default != null:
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

@optionalTypeArgs TResult map<TResult extends Object?>(TResult Function( _CashMovementDTO value)  $default,){
final _that = this;
switch (_that) {
case _CashMovementDTO():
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

@optionalTypeArgs TResult? mapOrNull<TResult extends Object?>(TResult? Function( _CashMovementDTO value)?  $default,){
final _that = this;
switch (_that) {
case _CashMovementDTO() when $default != null:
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

@optionalTypeArgs TResult maybeWhen<TResult extends Object?>(TResult Function( CashMovementType type,  num amount,  String reason, @JsonKey(name: 'account_id')  String? accountId, @JsonKey(name: 'product_id')  String? productId)?  $default,{required TResult orElse(),}) {final _that = this;
switch (_that) {
case _CashMovementDTO() when $default != null:
return $default(_that.type,_that.amount,_that.reason,_that.accountId,_that.productId);case _:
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

@optionalTypeArgs TResult when<TResult extends Object?>(TResult Function( CashMovementType type,  num amount,  String reason, @JsonKey(name: 'account_id')  String? accountId, @JsonKey(name: 'product_id')  String? productId)  $default,) {final _that = this;
switch (_that) {
case _CashMovementDTO():
return $default(_that.type,_that.amount,_that.reason,_that.accountId,_that.productId);case _:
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

@optionalTypeArgs TResult? whenOrNull<TResult extends Object?>(TResult? Function( CashMovementType type,  num amount,  String reason, @JsonKey(name: 'account_id')  String? accountId, @JsonKey(name: 'product_id')  String? productId)?  $default,) {final _that = this;
switch (_that) {
case _CashMovementDTO() when $default != null:
return $default(_that.type,_that.amount,_that.reason,_that.accountId,_that.productId);case _:
  return null;

}
}

}

/// @nodoc

@JsonSerializable(includeIfNull: false)
class _CashMovementDTO implements CashMovementDTO {
  const _CashMovementDTO({required this.type, required this.amount, required this.reason, @JsonKey(name: 'account_id') this.accountId, @JsonKey(name: 'product_id') this.productId});
  factory _CashMovementDTO.fromJson(Map<String, dynamic> json) => _$CashMovementDTOFromJson(json);

@override final  CashMovementType type;
@override final  num amount;
@override final  String reason;
@override@JsonKey(name: 'account_id') final  String? accountId;
@override@JsonKey(name: 'product_id') final  String? productId;

/// Create a copy of CashMovementDTO
/// with the given fields replaced by the non-null parameter values.
@override @JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
_$CashMovementDTOCopyWith<_CashMovementDTO> get copyWith => __$CashMovementDTOCopyWithImpl<_CashMovementDTO>(this, _$identity);

@override
Map<String, dynamic> toJson() {
  return _$CashMovementDTOToJson(this, );
}

@override
bool operator ==(Object other) {
    return identical(this, other) || (other.runtimeType == runtimeType&&other is _CashMovementDTO&&(identical(other.type, type) || other.type == type)&&(identical(other.amount, amount) || other.amount == amount)&&(identical(other.reason, reason) || other.reason == reason)&&(identical(other.accountId, accountId) || other.accountId == accountId)&&(identical(other.productId, productId) || other.productId == productId));
}

@JsonKey(includeFromJson: false, includeToJson: false)
@override
int get hashCode {
    return Object.hash(runtimeType,type,amount,reason,accountId,productId);
}

@override
String toString() {
    return 'CashMovementDTO(type: $type, amount: $amount, reason: $reason, accountId: $accountId, productId: $productId)';
}


}

/// @nodoc
abstract mixin class _$CashMovementDTOCopyWith<$Res> implements $CashMovementDTOCopyWith<$Res> {
  factory _$CashMovementDTOCopyWith(_CashMovementDTO value, $Res Function(_CashMovementDTO) _then) = __$CashMovementDTOCopyWithImpl;
@override @useResult
$Res call({
 CashMovementType type, num amount, String reason,@JsonKey(name: 'account_id') String? accountId,@JsonKey(name: 'product_id') String? productId
});




}
/// @nodoc
class __$CashMovementDTOCopyWithImpl<$Res>
    implements _$CashMovementDTOCopyWith<$Res> {
  __$CashMovementDTOCopyWithImpl(this._self, this._then);

  final _CashMovementDTO _self;
  final $Res Function(_CashMovementDTO) _then;

/// Create a copy of CashMovementDTO
/// with the given fields replaced by the non-null parameter values.
@override @pragma('vm:prefer-inline') $Res call({Object? type = null,Object? amount = null,Object? reason = null,Object? accountId = freezed,Object? productId = freezed,}) {
  return _then(_CashMovementDTO(
type: null == type ? _self.type : type // ignore: cast_nullable_to_non_nullable
as CashMovementType,amount: null == amount ? _self.amount : amount // ignore: cast_nullable_to_non_nullable
as num,reason: null == reason ? _self.reason : reason // ignore: cast_nullable_to_non_nullable
as String,accountId: freezed == accountId ? _self.accountId : accountId // ignore: cast_nullable_to_non_nullable
as String?,productId: freezed == productId ? _self.productId : productId // ignore: cast_nullable_to_non_nullable
as String?,
  ));
}


}


/// @nodoc
mixin _$POSShiftForm {

@JsonKey(name: 'template_id') String get templateId;@JsonKey(name: 'version_id') String get versionId; String get name;/// The shift is held until this form is filled.
 bool get required; List<FormFieldDef> get fields;/// The fields (`<key>`, or `<table>.<column>`) whose add-on is off, with the add-on.
@JsonKey(name: 'fields_off') Map<String, String> get fieldsOff;/// Whether this cashier's role may fill it. One they may not is never required of them.
@JsonKey(name: 'can_fill') bool get canFill;
/// Create a copy of POSShiftForm
/// with the given fields replaced by the non-null parameter values.
@JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
$POSShiftFormCopyWith<POSShiftForm> get copyWith => _$POSShiftFormCopyWithImpl<POSShiftForm>(this as POSShiftForm, _$identity);

  /// Serializes this POSShiftForm to a JSON map.
  Map<String, dynamic> toJson();


@override
bool operator ==(Object other) {
  final _this = this as POSShiftForm;
  return identical(this, other) || (other.runtimeType == runtimeType&&other is POSShiftForm&&(identical(other.templateId, _this.templateId) || other.templateId == _this.templateId)&&(identical(other.versionId, _this.versionId) || other.versionId == _this.versionId)&&(identical(other.name, _this.name) || other.name == _this.name)&&(identical(other.required, _this.required) || other.required == _this.required)&&const DeepCollectionEquality().equals(other.fields, _this.fields)&&const DeepCollectionEquality().equals(other.fieldsOff, _this.fieldsOff)&&(identical(other.canFill, _this.canFill) || other.canFill == _this.canFill));
}

@JsonKey(includeFromJson: false, includeToJson: false)
@override
int get hashCode {
  final _this = this as POSShiftForm;
  return Object.hash(runtimeType,_this.templateId,_this.versionId,_this.name,_this.required,const DeepCollectionEquality().hash(_this.fields),const DeepCollectionEquality().hash(_this.fieldsOff),_this.canFill);
}

@override
String toString() {
  final _this = this as POSShiftForm;
  return 'POSShiftForm(templateId: ${_this.templateId}, versionId: ${_this.versionId}, name: ${_this.name}, required: ${_this.required}, fields: ${_this.fields}, fieldsOff: ${_this.fieldsOff}, canFill: ${_this.canFill})';
}


}

/// @nodoc
abstract mixin class $POSShiftFormCopyWith<$Res>  {
  factory $POSShiftFormCopyWith(POSShiftForm value, $Res Function(POSShiftForm) _then) = _$POSShiftFormCopyWithImpl;
@useResult
$Res call({
@JsonKey(name: 'template_id') String templateId,@JsonKey(name: 'version_id') String versionId, String name, bool required, List<FormFieldDef> fields,@JsonKey(name: 'fields_off') Map<String, String> fieldsOff,@JsonKey(name: 'can_fill') bool canFill
});




}
/// @nodoc
class _$POSShiftFormCopyWithImpl<$Res>
    implements $POSShiftFormCopyWith<$Res> {
  _$POSShiftFormCopyWithImpl(this._self, this._then);

  final POSShiftForm _self;
  final $Res Function(POSShiftForm) _then;

/// Create a copy of POSShiftForm
/// with the given fields replaced by the non-null parameter values.
@pragma('vm:prefer-inline') @override $Res call({Object? templateId = null,Object? versionId = null,Object? name = null,Object? required = null,Object? fields = null,Object? fieldsOff = null,Object? canFill = null,}) {
  return _then(POSShiftForm(
templateId: null == templateId ? _self.templateId : templateId // ignore: cast_nullable_to_non_nullable
as String,versionId: null == versionId ? _self.versionId : versionId // ignore: cast_nullable_to_non_nullable
as String,name: null == name ? _self.name : name // ignore: cast_nullable_to_non_nullable
as String,required: null == required ? _self.required : required // ignore: cast_nullable_to_non_nullable
as bool,fields: null == fields ? _self.fields : fields // ignore: cast_nullable_to_non_nullable
as List<FormFieldDef>,fieldsOff: null == fieldsOff ? _self.fieldsOff : fieldsOff // ignore: cast_nullable_to_non_nullable
as Map<String, String>,canFill: null == canFill ? _self.canFill : canFill // ignore: cast_nullable_to_non_nullable
as bool,
  ));
}

}


/// Adds pattern-matching-related methods to [POSShiftForm].
extension POSShiftFormPatterns on POSShiftForm {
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

@optionalTypeArgs TResult maybeMap<TResult extends Object?>(TResult Function( _POSShiftForm value)?  $default,{required TResult orElse(),}){
final _that = this;
switch (_that) {
case _POSShiftForm() when $default != null:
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

@optionalTypeArgs TResult map<TResult extends Object?>(TResult Function( _POSShiftForm value)  $default,){
final _that = this;
switch (_that) {
case _POSShiftForm():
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

@optionalTypeArgs TResult? mapOrNull<TResult extends Object?>(TResult? Function( _POSShiftForm value)?  $default,){
final _that = this;
switch (_that) {
case _POSShiftForm() when $default != null:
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

@optionalTypeArgs TResult maybeWhen<TResult extends Object?>(TResult Function(@JsonKey(name: 'template_id')  String templateId, @JsonKey(name: 'version_id')  String versionId,  String name,  bool required,  List<FormFieldDef> fields, @JsonKey(name: 'fields_off')  Map<String, String> fieldsOff, @JsonKey(name: 'can_fill')  bool canFill)?  $default,{required TResult orElse(),}) {final _that = this;
switch (_that) {
case _POSShiftForm() when $default != null:
return $default(_that.templateId,_that.versionId,_that.name,_that.required,_that.fields,_that.fieldsOff,_that.canFill);case _:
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

@optionalTypeArgs TResult when<TResult extends Object?>(TResult Function(@JsonKey(name: 'template_id')  String templateId, @JsonKey(name: 'version_id')  String versionId,  String name,  bool required,  List<FormFieldDef> fields, @JsonKey(name: 'fields_off')  Map<String, String> fieldsOff, @JsonKey(name: 'can_fill')  bool canFill)  $default,) {final _that = this;
switch (_that) {
case _POSShiftForm():
return $default(_that.templateId,_that.versionId,_that.name,_that.required,_that.fields,_that.fieldsOff,_that.canFill);case _:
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

@optionalTypeArgs TResult? whenOrNull<TResult extends Object?>(TResult? Function(@JsonKey(name: 'template_id')  String templateId, @JsonKey(name: 'version_id')  String versionId,  String name,  bool required,  List<FormFieldDef> fields, @JsonKey(name: 'fields_off')  Map<String, String> fieldsOff, @JsonKey(name: 'can_fill')  bool canFill)?  $default,) {final _that = this;
switch (_that) {
case _POSShiftForm() when $default != null:
return $default(_that.templateId,_that.versionId,_that.name,_that.required,_that.fields,_that.fieldsOff,_that.canFill);case _:
  return null;

}
}

}

/// @nodoc

@JsonSerializable(explicitToJson: true)
class _POSShiftForm implements POSShiftForm {
  const _POSShiftForm({@JsonKey(name: 'template_id') required this.templateId, @JsonKey(name: 'version_id') required this.versionId, required this.name, this.required = false,  List<FormFieldDef> fields = const <FormFieldDef>[], @JsonKey(name: 'fields_off')  Map<String, String> fieldsOff = const <String, String>{}, @JsonKey(name: 'can_fill') this.canFill = false}): _fields = fields,_fieldsOff = fieldsOff;
  factory _POSShiftForm.fromJson(Map<String, dynamic> json) => _$POSShiftFormFromJson(json);

@override@JsonKey(name: 'template_id') final  String templateId;
@override@JsonKey(name: 'version_id') final  String versionId;
@override final  String name;
/// The shift is held until this form is filled.
@override@JsonKey() final  bool required;
 final  List<FormFieldDef> _fields;
@override@JsonKey() List<FormFieldDef> get fields {
  if (_fields is EqualUnmodifiableListView) return _fields;
  // ignore: implicit_dynamic_type
  return EqualUnmodifiableListView(_fields);
}

/// The fields (`<key>`, or `<table>.<column>`) whose add-on is off, with the add-on.
 final  Map<String, String> _fieldsOff;
/// The fields (`<key>`, or `<table>.<column>`) whose add-on is off, with the add-on.
@override@JsonKey(name: 'fields_off') Map<String, String> get fieldsOff {
  if (_fieldsOff is EqualUnmodifiableMapView) return _fieldsOff;
  // ignore: implicit_dynamic_type
  return EqualUnmodifiableMapView(_fieldsOff);
}

/// Whether this cashier's role may fill it. One they may not is never required of them.
@override@JsonKey(name: 'can_fill') final  bool canFill;

/// Create a copy of POSShiftForm
/// with the given fields replaced by the non-null parameter values.
@override @JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
_$POSShiftFormCopyWith<_POSShiftForm> get copyWith => __$POSShiftFormCopyWithImpl<_POSShiftForm>(this, _$identity);

@override
Map<String, dynamic> toJson() {
  return _$POSShiftFormToJson(this, );
}

@override
bool operator ==(Object other) {
    return identical(this, other) || (other.runtimeType == runtimeType&&other is _POSShiftForm&&(identical(other.templateId, templateId) || other.templateId == templateId)&&(identical(other.versionId, versionId) || other.versionId == versionId)&&(identical(other.name, name) || other.name == name)&&(identical(other.required, required) || other.required == required)&&const DeepCollectionEquality().equals(other.fields, _fields)&&const DeepCollectionEquality().equals(other.fieldsOff, _fieldsOff)&&(identical(other.canFill, canFill) || other.canFill == canFill));
}

@JsonKey(includeFromJson: false, includeToJson: false)
@override
int get hashCode {
    return Object.hash(runtimeType,templateId,versionId,name,required,const DeepCollectionEquality().hash(_fields),const DeepCollectionEquality().hash(_fieldsOff),canFill);
}

@override
String toString() {
    return 'POSShiftForm(templateId: $templateId, versionId: $versionId, name: $name, required: $required, fields: $fields, fieldsOff: $fieldsOff, canFill: $canFill)';
}


}

/// @nodoc
abstract mixin class _$POSShiftFormCopyWith<$Res> implements $POSShiftFormCopyWith<$Res> {
  factory _$POSShiftFormCopyWith(_POSShiftForm value, $Res Function(_POSShiftForm) _then) = __$POSShiftFormCopyWithImpl;
@override @useResult
$Res call({
@JsonKey(name: 'template_id') String templateId,@JsonKey(name: 'version_id') String versionId, String name, bool required, List<FormFieldDef> fields,@JsonKey(name: 'fields_off') Map<String, String> fieldsOff,@JsonKey(name: 'can_fill') bool canFill
});




}
/// @nodoc
class __$POSShiftFormCopyWithImpl<$Res>
    implements _$POSShiftFormCopyWith<$Res> {
  __$POSShiftFormCopyWithImpl(this._self, this._then);

  final _POSShiftForm _self;
  final $Res Function(_POSShiftForm) _then;

/// Create a copy of POSShiftForm
/// with the given fields replaced by the non-null parameter values.
@override @pragma('vm:prefer-inline') $Res call({Object? templateId = null,Object? versionId = null,Object? name = null,Object? required = null,Object? fields = null,Object? fieldsOff = null,Object? canFill = null,}) {
  return _then(_POSShiftForm(
templateId: null == templateId ? _self.templateId : templateId // ignore: cast_nullable_to_non_nullable
as String,versionId: null == versionId ? _self.versionId : versionId // ignore: cast_nullable_to_non_nullable
as String,name: null == name ? _self.name : name // ignore: cast_nullable_to_non_nullable
as String,required: null == required ? _self.required : required // ignore: cast_nullable_to_non_nullable
as bool,fields: null == fields ? _self._fields : fields // ignore: cast_nullable_to_non_nullable
as List<FormFieldDef>,fieldsOff: null == fieldsOff ? _self._fieldsOff : fieldsOff // ignore: cast_nullable_to_non_nullable
as Map<String, String>,canFill: null == canFill ? _self.canFill : canFill // ignore: cast_nullable_to_non_nullable
as bool,
  ));
}


}


/// @nodoc
mixin _$POSShiftFormAnswers {

@JsonKey(name: 'template_id') String get templateId;@JsonKey(name: 'version_id') String get versionId;/// By field key, unanswered fields left out (`formEntryPayload` in `pn_pos`).
 Map<String, Object?> get values;
/// Create a copy of POSShiftFormAnswers
/// with the given fields replaced by the non-null parameter values.
@JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
$POSShiftFormAnswersCopyWith<POSShiftFormAnswers> get copyWith => _$POSShiftFormAnswersCopyWithImpl<POSShiftFormAnswers>(this as POSShiftFormAnswers, _$identity);

  /// Serializes this POSShiftFormAnswers to a JSON map.
  Map<String, dynamic> toJson();


@override
bool operator ==(Object other) {
  final _this = this as POSShiftFormAnswers;
  return identical(this, other) || (other.runtimeType == runtimeType&&other is POSShiftFormAnswers&&(identical(other.templateId, _this.templateId) || other.templateId == _this.templateId)&&(identical(other.versionId, _this.versionId) || other.versionId == _this.versionId)&&const DeepCollectionEquality().equals(other.values, _this.values));
}

@JsonKey(includeFromJson: false, includeToJson: false)
@override
int get hashCode {
  final _this = this as POSShiftFormAnswers;
  return Object.hash(runtimeType,_this.templateId,_this.versionId,const DeepCollectionEquality().hash(_this.values));
}

@override
String toString() {
  final _this = this as POSShiftFormAnswers;
  return 'POSShiftFormAnswers(templateId: ${_this.templateId}, versionId: ${_this.versionId}, values: ${_this.values})';
}


}

/// @nodoc
abstract mixin class $POSShiftFormAnswersCopyWith<$Res>  {
  factory $POSShiftFormAnswersCopyWith(POSShiftFormAnswers value, $Res Function(POSShiftFormAnswers) _then) = _$POSShiftFormAnswersCopyWithImpl;
@useResult
$Res call({
@JsonKey(name: 'template_id') String templateId,@JsonKey(name: 'version_id') String versionId, Map<String, Object?> values
});




}
/// @nodoc
class _$POSShiftFormAnswersCopyWithImpl<$Res>
    implements $POSShiftFormAnswersCopyWith<$Res> {
  _$POSShiftFormAnswersCopyWithImpl(this._self, this._then);

  final POSShiftFormAnswers _self;
  final $Res Function(POSShiftFormAnswers) _then;

/// Create a copy of POSShiftFormAnswers
/// with the given fields replaced by the non-null parameter values.
@pragma('vm:prefer-inline') @override $Res call({Object? templateId = null,Object? versionId = null,Object? values = null,}) {
  return _then(POSShiftFormAnswers(
templateId: null == templateId ? _self.templateId : templateId // ignore: cast_nullable_to_non_nullable
as String,versionId: null == versionId ? _self.versionId : versionId // ignore: cast_nullable_to_non_nullable
as String,values: null == values ? _self.values : values // ignore: cast_nullable_to_non_nullable
as Map<String, Object?>,
  ));
}

}


/// Adds pattern-matching-related methods to [POSShiftFormAnswers].
extension POSShiftFormAnswersPatterns on POSShiftFormAnswers {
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

@optionalTypeArgs TResult maybeMap<TResult extends Object?>(TResult Function( _POSShiftFormAnswers value)?  $default,{required TResult orElse(),}){
final _that = this;
switch (_that) {
case _POSShiftFormAnswers() when $default != null:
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

@optionalTypeArgs TResult map<TResult extends Object?>(TResult Function( _POSShiftFormAnswers value)  $default,){
final _that = this;
switch (_that) {
case _POSShiftFormAnswers():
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

@optionalTypeArgs TResult? mapOrNull<TResult extends Object?>(TResult? Function( _POSShiftFormAnswers value)?  $default,){
final _that = this;
switch (_that) {
case _POSShiftFormAnswers() when $default != null:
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

@optionalTypeArgs TResult maybeWhen<TResult extends Object?>(TResult Function(@JsonKey(name: 'template_id')  String templateId, @JsonKey(name: 'version_id')  String versionId,  Map<String, Object?> values)?  $default,{required TResult orElse(),}) {final _that = this;
switch (_that) {
case _POSShiftFormAnswers() when $default != null:
return $default(_that.templateId,_that.versionId,_that.values);case _:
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

@optionalTypeArgs TResult when<TResult extends Object?>(TResult Function(@JsonKey(name: 'template_id')  String templateId, @JsonKey(name: 'version_id')  String versionId,  Map<String, Object?> values)  $default,) {final _that = this;
switch (_that) {
case _POSShiftFormAnswers():
return $default(_that.templateId,_that.versionId,_that.values);case _:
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

@optionalTypeArgs TResult? whenOrNull<TResult extends Object?>(TResult? Function(@JsonKey(name: 'template_id')  String templateId, @JsonKey(name: 'version_id')  String versionId,  Map<String, Object?> values)?  $default,) {final _that = this;
switch (_that) {
case _POSShiftFormAnswers() when $default != null:
return $default(_that.templateId,_that.versionId,_that.values);case _:
  return null;

}
}

}

/// @nodoc
@JsonSerializable()

class _POSShiftFormAnswers implements POSShiftFormAnswers {
  const _POSShiftFormAnswers({@JsonKey(name: 'template_id') required this.templateId, @JsonKey(name: 'version_id') required this.versionId, required  Map<String, Object?> values}): _values = values;
  factory _POSShiftFormAnswers.fromJson(Map<String, dynamic> json) => _$POSShiftFormAnswersFromJson(json);

@override@JsonKey(name: 'template_id') final  String templateId;
@override@JsonKey(name: 'version_id') final  String versionId;
/// By field key, unanswered fields left out (`formEntryPayload` in `pn_pos`).
 final  Map<String, Object?> _values;
/// By field key, unanswered fields left out (`formEntryPayload` in `pn_pos`).
@override Map<String, Object?> get values {
  if (_values is EqualUnmodifiableMapView) return _values;
  // ignore: implicit_dynamic_type
  return EqualUnmodifiableMapView(_values);
}


/// Create a copy of POSShiftFormAnswers
/// with the given fields replaced by the non-null parameter values.
@override @JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
_$POSShiftFormAnswersCopyWith<_POSShiftFormAnswers> get copyWith => __$POSShiftFormAnswersCopyWithImpl<_POSShiftFormAnswers>(this, _$identity);

@override
Map<String, dynamic> toJson() {
  return _$POSShiftFormAnswersToJson(this, );
}

@override
bool operator ==(Object other) {
    return identical(this, other) || (other.runtimeType == runtimeType&&other is _POSShiftFormAnswers&&(identical(other.templateId, templateId) || other.templateId == templateId)&&(identical(other.versionId, versionId) || other.versionId == versionId)&&const DeepCollectionEquality().equals(other.values, _values));
}

@JsonKey(includeFromJson: false, includeToJson: false)
@override
int get hashCode {
    return Object.hash(runtimeType,templateId,versionId,const DeepCollectionEquality().hash(_values));
}

@override
String toString() {
    return 'POSShiftFormAnswers(templateId: $templateId, versionId: $versionId, values: $values)';
}


}

/// @nodoc
abstract mixin class _$POSShiftFormAnswersCopyWith<$Res> implements $POSShiftFormAnswersCopyWith<$Res> {
  factory _$POSShiftFormAnswersCopyWith(_POSShiftFormAnswers value, $Res Function(_POSShiftFormAnswers) _then) = __$POSShiftFormAnswersCopyWithImpl;
@override @useResult
$Res call({
@JsonKey(name: 'template_id') String templateId,@JsonKey(name: 'version_id') String versionId, Map<String, Object?> values
});




}
/// @nodoc
class __$POSShiftFormAnswersCopyWithImpl<$Res>
    implements _$POSShiftFormAnswersCopyWith<$Res> {
  __$POSShiftFormAnswersCopyWithImpl(this._self, this._then);

  final _POSShiftFormAnswers _self;
  final $Res Function(_POSShiftFormAnswers) _then;

/// Create a copy of POSShiftFormAnswers
/// with the given fields replaced by the non-null parameter values.
@override @pragma('vm:prefer-inline') $Res call({Object? templateId = null,Object? versionId = null,Object? values = null,}) {
  return _then(_POSShiftFormAnswers(
templateId: null == templateId ? _self.templateId : templateId // ignore: cast_nullable_to_non_nullable
as String,versionId: null == versionId ? _self.versionId : versionId // ignore: cast_nullable_to_non_nullable
as String,values: null == values ? _self._values : values // ignore: cast_nullable_to_non_nullable
as Map<String, Object?>,
  ));
}


}


/// @nodoc
mixin _$OpenShiftDTO {

@JsonKey(name: 'outlet_id') String get outletId;@JsonKey(name: 'opening_cash') num get openingCash;@JsonKey(name: 'warehouse_id') String? get warehouseId; String? get notes;@JsonKey(name: 'supports_unit_discount') bool get supportsUnitDiscount; List<POSShiftFormAnswers>? get forms;/// Tells the server this app can fill the shift forms, so it may hold the shift for a required
/// one. Always sent.
@JsonKey(name: 'forms_supported') bool get formsSupported;
/// Create a copy of OpenShiftDTO
/// with the given fields replaced by the non-null parameter values.
@JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
$OpenShiftDTOCopyWith<OpenShiftDTO> get copyWith => _$OpenShiftDTOCopyWithImpl<OpenShiftDTO>(this as OpenShiftDTO, _$identity);

  /// Serializes this OpenShiftDTO to a JSON map.
  Map<String, dynamic> toJson();


@override
bool operator ==(Object other) {
  final _this = this as OpenShiftDTO;
  return identical(this, other) || (other.runtimeType == runtimeType&&other is OpenShiftDTO&&(identical(other.outletId, _this.outletId) || other.outletId == _this.outletId)&&(identical(other.openingCash, _this.openingCash) || other.openingCash == _this.openingCash)&&(identical(other.warehouseId, _this.warehouseId) || other.warehouseId == _this.warehouseId)&&(identical(other.notes, _this.notes) || other.notes == _this.notes)&&(identical(other.supportsUnitDiscount, _this.supportsUnitDiscount) || other.supportsUnitDiscount == _this.supportsUnitDiscount)&&const DeepCollectionEquality().equals(other.forms, _this.forms)&&(identical(other.formsSupported, _this.formsSupported) || other.formsSupported == _this.formsSupported));
}

@JsonKey(includeFromJson: false, includeToJson: false)
@override
int get hashCode {
  final _this = this as OpenShiftDTO;
  return Object.hash(runtimeType,_this.outletId,_this.openingCash,_this.warehouseId,_this.notes,_this.supportsUnitDiscount,const DeepCollectionEquality().hash(_this.forms),_this.formsSupported);
}

@override
String toString() {
  final _this = this as OpenShiftDTO;
  return 'OpenShiftDTO(outletId: ${_this.outletId}, openingCash: ${_this.openingCash}, warehouseId: ${_this.warehouseId}, notes: ${_this.notes}, supportsUnitDiscount: ${_this.supportsUnitDiscount}, forms: ${_this.forms}, formsSupported: ${_this.formsSupported})';
}


}

/// @nodoc
abstract mixin class $OpenShiftDTOCopyWith<$Res>  {
  factory $OpenShiftDTOCopyWith(OpenShiftDTO value, $Res Function(OpenShiftDTO) _then) = _$OpenShiftDTOCopyWithImpl;
@useResult
$Res call({
@JsonKey(name: 'outlet_id') String outletId,@JsonKey(name: 'opening_cash') num openingCash,@JsonKey(name: 'warehouse_id') String? warehouseId, String? notes,@JsonKey(name: 'supports_unit_discount') bool supportsUnitDiscount, List<POSShiftFormAnswers>? forms,@JsonKey(name: 'forms_supported') bool formsSupported
});




}
/// @nodoc
class _$OpenShiftDTOCopyWithImpl<$Res>
    implements $OpenShiftDTOCopyWith<$Res> {
  _$OpenShiftDTOCopyWithImpl(this._self, this._then);

  final OpenShiftDTO _self;
  final $Res Function(OpenShiftDTO) _then;

/// Create a copy of OpenShiftDTO
/// with the given fields replaced by the non-null parameter values.
@pragma('vm:prefer-inline') @override $Res call({Object? outletId = null,Object? openingCash = null,Object? warehouseId = freezed,Object? notes = freezed,Object? supportsUnitDiscount = null,Object? forms = freezed,Object? formsSupported = null,}) {
  return _then(OpenShiftDTO(
outletId: null == outletId ? _self.outletId : outletId // ignore: cast_nullable_to_non_nullable
as String,openingCash: null == openingCash ? _self.openingCash : openingCash // ignore: cast_nullable_to_non_nullable
as num,warehouseId: freezed == warehouseId ? _self.warehouseId : warehouseId // ignore: cast_nullable_to_non_nullable
as String?,notes: freezed == notes ? _self.notes : notes // ignore: cast_nullable_to_non_nullable
as String?,supportsUnitDiscount: null == supportsUnitDiscount ? _self.supportsUnitDiscount : supportsUnitDiscount // ignore: cast_nullable_to_non_nullable
as bool,forms: freezed == forms ? _self.forms : forms // ignore: cast_nullable_to_non_nullable
as List<POSShiftFormAnswers>?,formsSupported: null == formsSupported ? _self.formsSupported : formsSupported // ignore: cast_nullable_to_non_nullable
as bool,
  ));
}

}


/// Adds pattern-matching-related methods to [OpenShiftDTO].
extension OpenShiftDTOPatterns on OpenShiftDTO {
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

@optionalTypeArgs TResult maybeMap<TResult extends Object?>(TResult Function( _OpenShiftDTO value)?  $default,{required TResult orElse(),}){
final _that = this;
switch (_that) {
case _OpenShiftDTO() when $default != null:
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

@optionalTypeArgs TResult map<TResult extends Object?>(TResult Function( _OpenShiftDTO value)  $default,){
final _that = this;
switch (_that) {
case _OpenShiftDTO():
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

@optionalTypeArgs TResult? mapOrNull<TResult extends Object?>(TResult? Function( _OpenShiftDTO value)?  $default,){
final _that = this;
switch (_that) {
case _OpenShiftDTO() when $default != null:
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

@optionalTypeArgs TResult maybeWhen<TResult extends Object?>(TResult Function(@JsonKey(name: 'outlet_id')  String outletId, @JsonKey(name: 'opening_cash')  num openingCash, @JsonKey(name: 'warehouse_id')  String? warehouseId,  String? notes, @JsonKey(name: 'supports_unit_discount')  bool supportsUnitDiscount,  List<POSShiftFormAnswers>? forms, @JsonKey(name: 'forms_supported')  bool formsSupported)?  $default,{required TResult orElse(),}) {final _that = this;
switch (_that) {
case _OpenShiftDTO() when $default != null:
return $default(_that.outletId,_that.openingCash,_that.warehouseId,_that.notes,_that.supportsUnitDiscount,_that.forms,_that.formsSupported);case _:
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

@optionalTypeArgs TResult when<TResult extends Object?>(TResult Function(@JsonKey(name: 'outlet_id')  String outletId, @JsonKey(name: 'opening_cash')  num openingCash, @JsonKey(name: 'warehouse_id')  String? warehouseId,  String? notes, @JsonKey(name: 'supports_unit_discount')  bool supportsUnitDiscount,  List<POSShiftFormAnswers>? forms, @JsonKey(name: 'forms_supported')  bool formsSupported)  $default,) {final _that = this;
switch (_that) {
case _OpenShiftDTO():
return $default(_that.outletId,_that.openingCash,_that.warehouseId,_that.notes,_that.supportsUnitDiscount,_that.forms,_that.formsSupported);case _:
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

@optionalTypeArgs TResult? whenOrNull<TResult extends Object?>(TResult? Function(@JsonKey(name: 'outlet_id')  String outletId, @JsonKey(name: 'opening_cash')  num openingCash, @JsonKey(name: 'warehouse_id')  String? warehouseId,  String? notes, @JsonKey(name: 'supports_unit_discount')  bool supportsUnitDiscount,  List<POSShiftFormAnswers>? forms, @JsonKey(name: 'forms_supported')  bool formsSupported)?  $default,) {final _that = this;
switch (_that) {
case _OpenShiftDTO() when $default != null:
return $default(_that.outletId,_that.openingCash,_that.warehouseId,_that.notes,_that.supportsUnitDiscount,_that.forms,_that.formsSupported);case _:
  return null;

}
}

}

/// @nodoc

@JsonSerializable(includeIfNull: false, explicitToJson: true)
class _OpenShiftDTO implements OpenShiftDTO {
  const _OpenShiftDTO({@JsonKey(name: 'outlet_id') required this.outletId, @JsonKey(name: 'opening_cash') required this.openingCash, @JsonKey(name: 'warehouse_id') this.warehouseId, this.notes, @JsonKey(name: 'supports_unit_discount') this.supportsUnitDiscount = true,  List<POSShiftFormAnswers>? forms, @JsonKey(name: 'forms_supported') this.formsSupported = true}): _forms = forms;
  factory _OpenShiftDTO.fromJson(Map<String, dynamic> json) => _$OpenShiftDTOFromJson(json);

@override@JsonKey(name: 'outlet_id') final  String outletId;
@override@JsonKey(name: 'opening_cash') final  num openingCash;
@override@JsonKey(name: 'warehouse_id') final  String? warehouseId;
@override final  String? notes;
@override@JsonKey(name: 'supports_unit_discount') final  bool supportsUnitDiscount;
 final  List<POSShiftFormAnswers>? _forms;
@override List<POSShiftFormAnswers>? get forms {
  final value = _forms;
  if (value == null) return null;
  if (_forms is EqualUnmodifiableListView) return _forms;
  // ignore: implicit_dynamic_type
  return EqualUnmodifiableListView(value);
}

/// Tells the server this app can fill the shift forms, so it may hold the shift for a required
/// one. Always sent.
@override@JsonKey(name: 'forms_supported') final  bool formsSupported;

/// Create a copy of OpenShiftDTO
/// with the given fields replaced by the non-null parameter values.
@override @JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
_$OpenShiftDTOCopyWith<_OpenShiftDTO> get copyWith => __$OpenShiftDTOCopyWithImpl<_OpenShiftDTO>(this, _$identity);

@override
Map<String, dynamic> toJson() {
  return _$OpenShiftDTOToJson(this, );
}

@override
bool operator ==(Object other) {
    return identical(this, other) || (other.runtimeType == runtimeType&&other is _OpenShiftDTO&&(identical(other.outletId, outletId) || other.outletId == outletId)&&(identical(other.openingCash, openingCash) || other.openingCash == openingCash)&&(identical(other.warehouseId, warehouseId) || other.warehouseId == warehouseId)&&(identical(other.notes, notes) || other.notes == notes)&&(identical(other.supportsUnitDiscount, supportsUnitDiscount) || other.supportsUnitDiscount == supportsUnitDiscount)&&const DeepCollectionEquality().equals(other.forms, _forms)&&(identical(other.formsSupported, formsSupported) || other.formsSupported == formsSupported));
}

@JsonKey(includeFromJson: false, includeToJson: false)
@override
int get hashCode {
    return Object.hash(runtimeType,outletId,openingCash,warehouseId,notes,supportsUnitDiscount,const DeepCollectionEquality().hash(_forms),formsSupported);
}

@override
String toString() {
    return 'OpenShiftDTO(outletId: $outletId, openingCash: $openingCash, warehouseId: $warehouseId, notes: $notes, supportsUnitDiscount: $supportsUnitDiscount, forms: $forms, formsSupported: $formsSupported)';
}


}

/// @nodoc
abstract mixin class _$OpenShiftDTOCopyWith<$Res> implements $OpenShiftDTOCopyWith<$Res> {
  factory _$OpenShiftDTOCopyWith(_OpenShiftDTO value, $Res Function(_OpenShiftDTO) _then) = __$OpenShiftDTOCopyWithImpl;
@override @useResult
$Res call({
@JsonKey(name: 'outlet_id') String outletId,@JsonKey(name: 'opening_cash') num openingCash,@JsonKey(name: 'warehouse_id') String? warehouseId, String? notes,@JsonKey(name: 'supports_unit_discount') bool supportsUnitDiscount, List<POSShiftFormAnswers>? forms,@JsonKey(name: 'forms_supported') bool formsSupported
});




}
/// @nodoc
class __$OpenShiftDTOCopyWithImpl<$Res>
    implements _$OpenShiftDTOCopyWith<$Res> {
  __$OpenShiftDTOCopyWithImpl(this._self, this._then);

  final _OpenShiftDTO _self;
  final $Res Function(_OpenShiftDTO) _then;

/// Create a copy of OpenShiftDTO
/// with the given fields replaced by the non-null parameter values.
@override @pragma('vm:prefer-inline') $Res call({Object? outletId = null,Object? openingCash = null,Object? warehouseId = freezed,Object? notes = freezed,Object? supportsUnitDiscount = null,Object? forms = freezed,Object? formsSupported = null,}) {
  return _then(_OpenShiftDTO(
outletId: null == outletId ? _self.outletId : outletId // ignore: cast_nullable_to_non_nullable
as String,openingCash: null == openingCash ? _self.openingCash : openingCash // ignore: cast_nullable_to_non_nullable
as num,warehouseId: freezed == warehouseId ? _self.warehouseId : warehouseId // ignore: cast_nullable_to_non_nullable
as String?,notes: freezed == notes ? _self.notes : notes // ignore: cast_nullable_to_non_nullable
as String?,supportsUnitDiscount: null == supportsUnitDiscount ? _self.supportsUnitDiscount : supportsUnitDiscount // ignore: cast_nullable_to_non_nullable
as bool,forms: freezed == forms ? _self._forms : forms // ignore: cast_nullable_to_non_nullable
as List<POSShiftFormAnswers>?,formsSupported: null == formsSupported ? _self.formsSupported : formsSupported // ignore: cast_nullable_to_non_nullable
as bool,
  ));
}


}


/// @nodoc
mixin _$CloseShiftDTO {

@JsonKey(name: 'counted_cash') num get countedCash; String? get notes; List<POSShiftFormAnswers>? get forms;/// See [OpenShiftDTO.formsSupported].
@JsonKey(name: 'forms_supported') bool get formsSupported;
/// Create a copy of CloseShiftDTO
/// with the given fields replaced by the non-null parameter values.
@JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
$CloseShiftDTOCopyWith<CloseShiftDTO> get copyWith => _$CloseShiftDTOCopyWithImpl<CloseShiftDTO>(this as CloseShiftDTO, _$identity);

  /// Serializes this CloseShiftDTO to a JSON map.
  Map<String, dynamic> toJson();


@override
bool operator ==(Object other) {
  final _this = this as CloseShiftDTO;
  return identical(this, other) || (other.runtimeType == runtimeType&&other is CloseShiftDTO&&(identical(other.countedCash, _this.countedCash) || other.countedCash == _this.countedCash)&&(identical(other.notes, _this.notes) || other.notes == _this.notes)&&const DeepCollectionEquality().equals(other.forms, _this.forms)&&(identical(other.formsSupported, _this.formsSupported) || other.formsSupported == _this.formsSupported));
}

@JsonKey(includeFromJson: false, includeToJson: false)
@override
int get hashCode {
  final _this = this as CloseShiftDTO;
  return Object.hash(runtimeType,_this.countedCash,_this.notes,const DeepCollectionEquality().hash(_this.forms),_this.formsSupported);
}

@override
String toString() {
  final _this = this as CloseShiftDTO;
  return 'CloseShiftDTO(countedCash: ${_this.countedCash}, notes: ${_this.notes}, forms: ${_this.forms}, formsSupported: ${_this.formsSupported})';
}


}

/// @nodoc
abstract mixin class $CloseShiftDTOCopyWith<$Res>  {
  factory $CloseShiftDTOCopyWith(CloseShiftDTO value, $Res Function(CloseShiftDTO) _then) = _$CloseShiftDTOCopyWithImpl;
@useResult
$Res call({
@JsonKey(name: 'counted_cash') num countedCash, String? notes, List<POSShiftFormAnswers>? forms,@JsonKey(name: 'forms_supported') bool formsSupported
});




}
/// @nodoc
class _$CloseShiftDTOCopyWithImpl<$Res>
    implements $CloseShiftDTOCopyWith<$Res> {
  _$CloseShiftDTOCopyWithImpl(this._self, this._then);

  final CloseShiftDTO _self;
  final $Res Function(CloseShiftDTO) _then;

/// Create a copy of CloseShiftDTO
/// with the given fields replaced by the non-null parameter values.
@pragma('vm:prefer-inline') @override $Res call({Object? countedCash = null,Object? notes = freezed,Object? forms = freezed,Object? formsSupported = null,}) {
  return _then(CloseShiftDTO(
countedCash: null == countedCash ? _self.countedCash : countedCash // ignore: cast_nullable_to_non_nullable
as num,notes: freezed == notes ? _self.notes : notes // ignore: cast_nullable_to_non_nullable
as String?,forms: freezed == forms ? _self.forms : forms // ignore: cast_nullable_to_non_nullable
as List<POSShiftFormAnswers>?,formsSupported: null == formsSupported ? _self.formsSupported : formsSupported // ignore: cast_nullable_to_non_nullable
as bool,
  ));
}

}


/// Adds pattern-matching-related methods to [CloseShiftDTO].
extension CloseShiftDTOPatterns on CloseShiftDTO {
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

@optionalTypeArgs TResult maybeMap<TResult extends Object?>(TResult Function( _CloseShiftDTO value)?  $default,{required TResult orElse(),}){
final _that = this;
switch (_that) {
case _CloseShiftDTO() when $default != null:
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

@optionalTypeArgs TResult map<TResult extends Object?>(TResult Function( _CloseShiftDTO value)  $default,){
final _that = this;
switch (_that) {
case _CloseShiftDTO():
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

@optionalTypeArgs TResult? mapOrNull<TResult extends Object?>(TResult? Function( _CloseShiftDTO value)?  $default,){
final _that = this;
switch (_that) {
case _CloseShiftDTO() when $default != null:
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

@optionalTypeArgs TResult maybeWhen<TResult extends Object?>(TResult Function(@JsonKey(name: 'counted_cash')  num countedCash,  String? notes,  List<POSShiftFormAnswers>? forms, @JsonKey(name: 'forms_supported')  bool formsSupported)?  $default,{required TResult orElse(),}) {final _that = this;
switch (_that) {
case _CloseShiftDTO() when $default != null:
return $default(_that.countedCash,_that.notes,_that.forms,_that.formsSupported);case _:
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

@optionalTypeArgs TResult when<TResult extends Object?>(TResult Function(@JsonKey(name: 'counted_cash')  num countedCash,  String? notes,  List<POSShiftFormAnswers>? forms, @JsonKey(name: 'forms_supported')  bool formsSupported)  $default,) {final _that = this;
switch (_that) {
case _CloseShiftDTO():
return $default(_that.countedCash,_that.notes,_that.forms,_that.formsSupported);case _:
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

@optionalTypeArgs TResult? whenOrNull<TResult extends Object?>(TResult? Function(@JsonKey(name: 'counted_cash')  num countedCash,  String? notes,  List<POSShiftFormAnswers>? forms, @JsonKey(name: 'forms_supported')  bool formsSupported)?  $default,) {final _that = this;
switch (_that) {
case _CloseShiftDTO() when $default != null:
return $default(_that.countedCash,_that.notes,_that.forms,_that.formsSupported);case _:
  return null;

}
}

}

/// @nodoc

@JsonSerializable(includeIfNull: false, explicitToJson: true)
class _CloseShiftDTO implements CloseShiftDTO {
  const _CloseShiftDTO({@JsonKey(name: 'counted_cash') required this.countedCash, this.notes,  List<POSShiftFormAnswers>? forms, @JsonKey(name: 'forms_supported') this.formsSupported = true}): _forms = forms;
  factory _CloseShiftDTO.fromJson(Map<String, dynamic> json) => _$CloseShiftDTOFromJson(json);

@override@JsonKey(name: 'counted_cash') final  num countedCash;
@override final  String? notes;
 final  List<POSShiftFormAnswers>? _forms;
@override List<POSShiftFormAnswers>? get forms {
  final value = _forms;
  if (value == null) return null;
  if (_forms is EqualUnmodifiableListView) return _forms;
  // ignore: implicit_dynamic_type
  return EqualUnmodifiableListView(value);
}

/// See [OpenShiftDTO.formsSupported].
@override@JsonKey(name: 'forms_supported') final  bool formsSupported;

/// Create a copy of CloseShiftDTO
/// with the given fields replaced by the non-null parameter values.
@override @JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
_$CloseShiftDTOCopyWith<_CloseShiftDTO> get copyWith => __$CloseShiftDTOCopyWithImpl<_CloseShiftDTO>(this, _$identity);

@override
Map<String, dynamic> toJson() {
  return _$CloseShiftDTOToJson(this, );
}

@override
bool operator ==(Object other) {
    return identical(this, other) || (other.runtimeType == runtimeType&&other is _CloseShiftDTO&&(identical(other.countedCash, countedCash) || other.countedCash == countedCash)&&(identical(other.notes, notes) || other.notes == notes)&&const DeepCollectionEquality().equals(other.forms, _forms)&&(identical(other.formsSupported, formsSupported) || other.formsSupported == formsSupported));
}

@JsonKey(includeFromJson: false, includeToJson: false)
@override
int get hashCode {
    return Object.hash(runtimeType,countedCash,notes,const DeepCollectionEquality().hash(_forms),formsSupported);
}

@override
String toString() {
    return 'CloseShiftDTO(countedCash: $countedCash, notes: $notes, forms: $forms, formsSupported: $formsSupported)';
}


}

/// @nodoc
abstract mixin class _$CloseShiftDTOCopyWith<$Res> implements $CloseShiftDTOCopyWith<$Res> {
  factory _$CloseShiftDTOCopyWith(_CloseShiftDTO value, $Res Function(_CloseShiftDTO) _then) = __$CloseShiftDTOCopyWithImpl;
@override @useResult
$Res call({
@JsonKey(name: 'counted_cash') num countedCash, String? notes, List<POSShiftFormAnswers>? forms,@JsonKey(name: 'forms_supported') bool formsSupported
});




}
/// @nodoc
class __$CloseShiftDTOCopyWithImpl<$Res>
    implements _$CloseShiftDTOCopyWith<$Res> {
  __$CloseShiftDTOCopyWithImpl(this._self, this._then);

  final _CloseShiftDTO _self;
  final $Res Function(_CloseShiftDTO) _then;

/// Create a copy of CloseShiftDTO
/// with the given fields replaced by the non-null parameter values.
@override @pragma('vm:prefer-inline') $Res call({Object? countedCash = null,Object? notes = freezed,Object? forms = freezed,Object? formsSupported = null,}) {
  return _then(_CloseShiftDTO(
countedCash: null == countedCash ? _self.countedCash : countedCash // ignore: cast_nullable_to_non_nullable
as num,notes: freezed == notes ? _self.notes : notes // ignore: cast_nullable_to_non_nullable
as String?,forms: freezed == forms ? _self._forms : forms // ignore: cast_nullable_to_non_nullable
as List<POSShiftFormAnswers>?,formsSupported: null == formsSupported ? _self.formsSupported : formsSupported // ignore: cast_nullable_to_non_nullable
as bool,
  ));
}


}


/// @nodoc
mixin _$POSShift {

 String get id; String get number;@JsonKey(name: 'cashier_id') String get cashierId;@JsonKey(name: 'outlet_id') String get outletId;@JsonKey(name: 'opened_at') String get openedAt;@JsonKey(name: 'opening_cash') num get openingCash;@JsonKey(name: 'total_sales') num get totalSales;@JsonKey(name: 'total_transactions') int get totalTransactions;/// Whether the drawer is still counting. Only the history list needs it (the active shift is
/// open by definition), and a value this build does not know reads as `null`, like
/// [ShiftSummaryResponse.status]: one row from a newer API must not take the whole list down.
@JsonKey(unknownEnumValue: JsonKey.nullForUndefinedEnumValue) ShiftStatus? get status;@JsonKey(name: 'closed_at') String? get closedAt; NamedRef? get cashier;/// The warehouse the shift sells from; the serial number sync asks for its stock.
@JsonKey(name: 'warehouse_id') String? get warehouseId;
/// Create a copy of POSShift
/// with the given fields replaced by the non-null parameter values.
@JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
$POSShiftCopyWith<POSShift> get copyWith => _$POSShiftCopyWithImpl<POSShift>(this as POSShift, _$identity);

  /// Serializes this POSShift to a JSON map.
  Map<String, dynamic> toJson();


@override
bool operator ==(Object other) {
  final _this = this as POSShift;
  return identical(this, other) || (other.runtimeType == runtimeType&&other is POSShift&&(identical(other.id, _this.id) || other.id == _this.id)&&(identical(other.number, _this.number) || other.number == _this.number)&&(identical(other.cashierId, _this.cashierId) || other.cashierId == _this.cashierId)&&(identical(other.outletId, _this.outletId) || other.outletId == _this.outletId)&&(identical(other.openedAt, _this.openedAt) || other.openedAt == _this.openedAt)&&(identical(other.openingCash, _this.openingCash) || other.openingCash == _this.openingCash)&&(identical(other.totalSales, _this.totalSales) || other.totalSales == _this.totalSales)&&(identical(other.totalTransactions, _this.totalTransactions) || other.totalTransactions == _this.totalTransactions)&&(identical(other.status, _this.status) || other.status == _this.status)&&(identical(other.closedAt, _this.closedAt) || other.closedAt == _this.closedAt)&&(identical(other.cashier, _this.cashier) || other.cashier == _this.cashier)&&(identical(other.warehouseId, _this.warehouseId) || other.warehouseId == _this.warehouseId));
}

@JsonKey(includeFromJson: false, includeToJson: false)
@override
int get hashCode {
  final _this = this as POSShift;
  return Object.hash(runtimeType,_this.id,_this.number,_this.cashierId,_this.outletId,_this.openedAt,_this.openingCash,_this.totalSales,_this.totalTransactions,_this.status,_this.closedAt,_this.cashier,_this.warehouseId);
}

@override
String toString() {
  final _this = this as POSShift;
  return 'POSShift(id: ${_this.id}, number: ${_this.number}, cashierId: ${_this.cashierId}, outletId: ${_this.outletId}, openedAt: ${_this.openedAt}, openingCash: ${_this.openingCash}, totalSales: ${_this.totalSales}, totalTransactions: ${_this.totalTransactions}, status: ${_this.status}, closedAt: ${_this.closedAt}, cashier: ${_this.cashier}, warehouseId: ${_this.warehouseId})';
}


}

/// @nodoc
abstract mixin class $POSShiftCopyWith<$Res>  {
  factory $POSShiftCopyWith(POSShift value, $Res Function(POSShift) _then) = _$POSShiftCopyWithImpl;
@useResult
$Res call({
 String id, String number,@JsonKey(name: 'cashier_id') String cashierId,@JsonKey(name: 'outlet_id') String outletId,@JsonKey(name: 'opened_at') String openedAt,@JsonKey(name: 'opening_cash') num openingCash,@JsonKey(name: 'total_sales') num totalSales,@JsonKey(name: 'total_transactions') int totalTransactions,@JsonKey(unknownEnumValue: JsonKey.nullForUndefinedEnumValue) ShiftStatus? status,@JsonKey(name: 'closed_at') String? closedAt, NamedRef? cashier,@JsonKey(name: 'warehouse_id') String? warehouseId
});


$NamedRefCopyWith<$Res>? get cashier;

}
/// @nodoc
class _$POSShiftCopyWithImpl<$Res>
    implements $POSShiftCopyWith<$Res> {
  _$POSShiftCopyWithImpl(this._self, this._then);

  final POSShift _self;
  final $Res Function(POSShift) _then;

/// Create a copy of POSShift
/// with the given fields replaced by the non-null parameter values.
@pragma('vm:prefer-inline') @override $Res call({Object? id = null,Object? number = null,Object? cashierId = null,Object? outletId = null,Object? openedAt = null,Object? openingCash = null,Object? totalSales = null,Object? totalTransactions = null,Object? status = freezed,Object? closedAt = freezed,Object? cashier = freezed,Object? warehouseId = freezed,}) {
  return _then(POSShift(
id: null == id ? _self.id : id // ignore: cast_nullable_to_non_nullable
as String,number: null == number ? _self.number : number // ignore: cast_nullable_to_non_nullable
as String,cashierId: null == cashierId ? _self.cashierId : cashierId // ignore: cast_nullable_to_non_nullable
as String,outletId: null == outletId ? _self.outletId : outletId // ignore: cast_nullable_to_non_nullable
as String,openedAt: null == openedAt ? _self.openedAt : openedAt // ignore: cast_nullable_to_non_nullable
as String,openingCash: null == openingCash ? _self.openingCash : openingCash // ignore: cast_nullable_to_non_nullable
as num,totalSales: null == totalSales ? _self.totalSales : totalSales // ignore: cast_nullable_to_non_nullable
as num,totalTransactions: null == totalTransactions ? _self.totalTransactions : totalTransactions // ignore: cast_nullable_to_non_nullable
as int,status: freezed == status ? _self.status : status // ignore: cast_nullable_to_non_nullable
as ShiftStatus?,closedAt: freezed == closedAt ? _self.closedAt : closedAt // ignore: cast_nullable_to_non_nullable
as String?,cashier: freezed == cashier ? _self.cashier : cashier // ignore: cast_nullable_to_non_nullable
as NamedRef?,warehouseId: freezed == warehouseId ? _self.warehouseId : warehouseId // ignore: cast_nullable_to_non_nullable
as String?,
  ));
}
/// Create a copy of POSShift
/// with the given fields replaced by the non-null parameter values.
@override
@pragma('vm:prefer-inline')
$NamedRefCopyWith<$Res>? get cashier {
    if (_self.cashier == null) {
    return null;
  }

  return $NamedRefCopyWith<$Res>(_self.cashier!, (value) {
    return _then(_self.copyWith(cashier: value));
  });
}
}


/// Adds pattern-matching-related methods to [POSShift].
extension POSShiftPatterns on POSShift {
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

@optionalTypeArgs TResult maybeMap<TResult extends Object?>(TResult Function( _POSShift value)?  $default,{required TResult orElse(),}){
final _that = this;
switch (_that) {
case _POSShift() when $default != null:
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

@optionalTypeArgs TResult map<TResult extends Object?>(TResult Function( _POSShift value)  $default,){
final _that = this;
switch (_that) {
case _POSShift():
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

@optionalTypeArgs TResult? mapOrNull<TResult extends Object?>(TResult? Function( _POSShift value)?  $default,){
final _that = this;
switch (_that) {
case _POSShift() when $default != null:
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

@optionalTypeArgs TResult maybeWhen<TResult extends Object?>(TResult Function( String id,  String number, @JsonKey(name: 'cashier_id')  String cashierId, @JsonKey(name: 'outlet_id')  String outletId, @JsonKey(name: 'opened_at')  String openedAt, @JsonKey(name: 'opening_cash')  num openingCash, @JsonKey(name: 'total_sales')  num totalSales, @JsonKey(name: 'total_transactions')  int totalTransactions, @JsonKey(unknownEnumValue: JsonKey.nullForUndefinedEnumValue)  ShiftStatus? status, @JsonKey(name: 'closed_at')  String? closedAt,  NamedRef? cashier, @JsonKey(name: 'warehouse_id')  String? warehouseId)?  $default,{required TResult orElse(),}) {final _that = this;
switch (_that) {
case _POSShift() when $default != null:
return $default(_that.id,_that.number,_that.cashierId,_that.outletId,_that.openedAt,_that.openingCash,_that.totalSales,_that.totalTransactions,_that.status,_that.closedAt,_that.cashier,_that.warehouseId);case _:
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

@optionalTypeArgs TResult when<TResult extends Object?>(TResult Function( String id,  String number, @JsonKey(name: 'cashier_id')  String cashierId, @JsonKey(name: 'outlet_id')  String outletId, @JsonKey(name: 'opened_at')  String openedAt, @JsonKey(name: 'opening_cash')  num openingCash, @JsonKey(name: 'total_sales')  num totalSales, @JsonKey(name: 'total_transactions')  int totalTransactions, @JsonKey(unknownEnumValue: JsonKey.nullForUndefinedEnumValue)  ShiftStatus? status, @JsonKey(name: 'closed_at')  String? closedAt,  NamedRef? cashier, @JsonKey(name: 'warehouse_id')  String? warehouseId)  $default,) {final _that = this;
switch (_that) {
case _POSShift():
return $default(_that.id,_that.number,_that.cashierId,_that.outletId,_that.openedAt,_that.openingCash,_that.totalSales,_that.totalTransactions,_that.status,_that.closedAt,_that.cashier,_that.warehouseId);case _:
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

@optionalTypeArgs TResult? whenOrNull<TResult extends Object?>(TResult? Function( String id,  String number, @JsonKey(name: 'cashier_id')  String cashierId, @JsonKey(name: 'outlet_id')  String outletId, @JsonKey(name: 'opened_at')  String openedAt, @JsonKey(name: 'opening_cash')  num openingCash, @JsonKey(name: 'total_sales')  num totalSales, @JsonKey(name: 'total_transactions')  int totalTransactions, @JsonKey(unknownEnumValue: JsonKey.nullForUndefinedEnumValue)  ShiftStatus? status, @JsonKey(name: 'closed_at')  String? closedAt,  NamedRef? cashier, @JsonKey(name: 'warehouse_id')  String? warehouseId)?  $default,) {final _that = this;
switch (_that) {
case _POSShift() when $default != null:
return $default(_that.id,_that.number,_that.cashierId,_that.outletId,_that.openedAt,_that.openingCash,_that.totalSales,_that.totalTransactions,_that.status,_that.closedAt,_that.cashier,_that.warehouseId);case _:
  return null;

}
}

}

/// @nodoc
@JsonSerializable()

class _POSShift implements POSShift {
  const _POSShift({required this.id, required this.number, @JsonKey(name: 'cashier_id') required this.cashierId, @JsonKey(name: 'outlet_id') required this.outletId, @JsonKey(name: 'opened_at') required this.openedAt, @JsonKey(name: 'opening_cash') required this.openingCash, @JsonKey(name: 'total_sales') required this.totalSales, @JsonKey(name: 'total_transactions') required this.totalTransactions, @JsonKey(unknownEnumValue: JsonKey.nullForUndefinedEnumValue) this.status, @JsonKey(name: 'closed_at') this.closedAt, this.cashier, @JsonKey(name: 'warehouse_id') this.warehouseId});
  factory _POSShift.fromJson(Map<String, dynamic> json) => _$POSShiftFromJson(json);

@override final  String id;
@override final  String number;
@override@JsonKey(name: 'cashier_id') final  String cashierId;
@override@JsonKey(name: 'outlet_id') final  String outletId;
@override@JsonKey(name: 'opened_at') final  String openedAt;
@override@JsonKey(name: 'opening_cash') final  num openingCash;
@override@JsonKey(name: 'total_sales') final  num totalSales;
@override@JsonKey(name: 'total_transactions') final  int totalTransactions;
/// Whether the drawer is still counting. Only the history list needs it (the active shift is
/// open by definition), and a value this build does not know reads as `null`, like
/// [ShiftSummaryResponse.status]: one row from a newer API must not take the whole list down.
@override@JsonKey(unknownEnumValue: JsonKey.nullForUndefinedEnumValue) final  ShiftStatus? status;
@override@JsonKey(name: 'closed_at') final  String? closedAt;
@override final  NamedRef? cashier;
/// The warehouse the shift sells from; the serial number sync asks for its stock.
@override@JsonKey(name: 'warehouse_id') final  String? warehouseId;

/// Create a copy of POSShift
/// with the given fields replaced by the non-null parameter values.
@override @JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
_$POSShiftCopyWith<_POSShift> get copyWith => __$POSShiftCopyWithImpl<_POSShift>(this, _$identity);

@override
Map<String, dynamic> toJson() {
  return _$POSShiftToJson(this, );
}

@override
bool operator ==(Object other) {
    return identical(this, other) || (other.runtimeType == runtimeType&&other is _POSShift&&(identical(other.id, id) || other.id == id)&&(identical(other.number, number) || other.number == number)&&(identical(other.cashierId, cashierId) || other.cashierId == cashierId)&&(identical(other.outletId, outletId) || other.outletId == outletId)&&(identical(other.openedAt, openedAt) || other.openedAt == openedAt)&&(identical(other.openingCash, openingCash) || other.openingCash == openingCash)&&(identical(other.totalSales, totalSales) || other.totalSales == totalSales)&&(identical(other.totalTransactions, totalTransactions) || other.totalTransactions == totalTransactions)&&(identical(other.status, status) || other.status == status)&&(identical(other.closedAt, closedAt) || other.closedAt == closedAt)&&(identical(other.cashier, cashier) || other.cashier == cashier)&&(identical(other.warehouseId, warehouseId) || other.warehouseId == warehouseId));
}

@JsonKey(includeFromJson: false, includeToJson: false)
@override
int get hashCode {
    return Object.hash(runtimeType,id,number,cashierId,outletId,openedAt,openingCash,totalSales,totalTransactions,status,closedAt,cashier,warehouseId);
}

@override
String toString() {
    return 'POSShift(id: $id, number: $number, cashierId: $cashierId, outletId: $outletId, openedAt: $openedAt, openingCash: $openingCash, totalSales: $totalSales, totalTransactions: $totalTransactions, status: $status, closedAt: $closedAt, cashier: $cashier, warehouseId: $warehouseId)';
}


}

/// @nodoc
abstract mixin class _$POSShiftCopyWith<$Res> implements $POSShiftCopyWith<$Res> {
  factory _$POSShiftCopyWith(_POSShift value, $Res Function(_POSShift) _then) = __$POSShiftCopyWithImpl;
@override @useResult
$Res call({
 String id, String number,@JsonKey(name: 'cashier_id') String cashierId,@JsonKey(name: 'outlet_id') String outletId,@JsonKey(name: 'opened_at') String openedAt,@JsonKey(name: 'opening_cash') num openingCash,@JsonKey(name: 'total_sales') num totalSales,@JsonKey(name: 'total_transactions') int totalTransactions,@JsonKey(unknownEnumValue: JsonKey.nullForUndefinedEnumValue) ShiftStatus? status,@JsonKey(name: 'closed_at') String? closedAt, NamedRef? cashier,@JsonKey(name: 'warehouse_id') String? warehouseId
});


@override $NamedRefCopyWith<$Res>? get cashier;

}
/// @nodoc
class __$POSShiftCopyWithImpl<$Res>
    implements _$POSShiftCopyWith<$Res> {
  __$POSShiftCopyWithImpl(this._self, this._then);

  final _POSShift _self;
  final $Res Function(_POSShift) _then;

/// Create a copy of POSShift
/// with the given fields replaced by the non-null parameter values.
@override @pragma('vm:prefer-inline') $Res call({Object? id = null,Object? number = null,Object? cashierId = null,Object? outletId = null,Object? openedAt = null,Object? openingCash = null,Object? totalSales = null,Object? totalTransactions = null,Object? status = freezed,Object? closedAt = freezed,Object? cashier = freezed,Object? warehouseId = freezed,}) {
  return _then(_POSShift(
id: null == id ? _self.id : id // ignore: cast_nullable_to_non_nullable
as String,number: null == number ? _self.number : number // ignore: cast_nullable_to_non_nullable
as String,cashierId: null == cashierId ? _self.cashierId : cashierId // ignore: cast_nullable_to_non_nullable
as String,outletId: null == outletId ? _self.outletId : outletId // ignore: cast_nullable_to_non_nullable
as String,openedAt: null == openedAt ? _self.openedAt : openedAt // ignore: cast_nullable_to_non_nullable
as String,openingCash: null == openingCash ? _self.openingCash : openingCash // ignore: cast_nullable_to_non_nullable
as num,totalSales: null == totalSales ? _self.totalSales : totalSales // ignore: cast_nullable_to_non_nullable
as num,totalTransactions: null == totalTransactions ? _self.totalTransactions : totalTransactions // ignore: cast_nullable_to_non_nullable
as int,status: freezed == status ? _self.status : status // ignore: cast_nullable_to_non_nullable
as ShiftStatus?,closedAt: freezed == closedAt ? _self.closedAt : closedAt // ignore: cast_nullable_to_non_nullable
as String?,cashier: freezed == cashier ? _self.cashier : cashier // ignore: cast_nullable_to_non_nullable
as NamedRef?,warehouseId: freezed == warehouseId ? _self.warehouseId : warehouseId // ignore: cast_nullable_to_non_nullable
as String?,
  ));
}

/// Create a copy of POSShift
/// with the given fields replaced by the non-null parameter values.
@override
@pragma('vm:prefer-inline')
$NamedRefCopyWith<$Res>? get cashier {
    if (_self.cashier == null) {
    return null;
  }

  return $NamedRefCopyWith<$Res>(_self.cashier!, (value) {
    return _then(_self.copyWith(cashier: value));
  });
}
}


/// @nodoc
mixin _$POSShiftCashier {

 String get id; String get name;
/// Create a copy of POSShiftCashier
/// with the given fields replaced by the non-null parameter values.
@JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
$POSShiftCashierCopyWith<POSShiftCashier> get copyWith => _$POSShiftCashierCopyWithImpl<POSShiftCashier>(this as POSShiftCashier, _$identity);

  /// Serializes this POSShiftCashier to a JSON map.
  Map<String, dynamic> toJson();


@override
bool operator ==(Object other) {
  final _this = this as POSShiftCashier;
  return identical(this, other) || (other.runtimeType == runtimeType&&other is POSShiftCashier&&(identical(other.id, _this.id) || other.id == _this.id)&&(identical(other.name, _this.name) || other.name == _this.name));
}

@JsonKey(includeFromJson: false, includeToJson: false)
@override
int get hashCode {
  final _this = this as POSShiftCashier;
  return Object.hash(runtimeType,_this.id,_this.name);
}

@override
String toString() {
  final _this = this as POSShiftCashier;
  return 'POSShiftCashier(id: ${_this.id}, name: ${_this.name})';
}


}

/// @nodoc
abstract mixin class $POSShiftCashierCopyWith<$Res>  {
  factory $POSShiftCashierCopyWith(POSShiftCashier value, $Res Function(POSShiftCashier) _then) = _$POSShiftCashierCopyWithImpl;
@useResult
$Res call({
 String id, String name
});




}
/// @nodoc
class _$POSShiftCashierCopyWithImpl<$Res>
    implements $POSShiftCashierCopyWith<$Res> {
  _$POSShiftCashierCopyWithImpl(this._self, this._then);

  final POSShiftCashier _self;
  final $Res Function(POSShiftCashier) _then;

/// Create a copy of POSShiftCashier
/// with the given fields replaced by the non-null parameter values.
@pragma('vm:prefer-inline') @override $Res call({Object? id = null,Object? name = null,}) {
  return _then(POSShiftCashier(
id: null == id ? _self.id : id // ignore: cast_nullable_to_non_nullable
as String,name: null == name ? _self.name : name // ignore: cast_nullable_to_non_nullable
as String,
  ));
}

}


/// Adds pattern-matching-related methods to [POSShiftCashier].
extension POSShiftCashierPatterns on POSShiftCashier {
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

@optionalTypeArgs TResult maybeMap<TResult extends Object?>(TResult Function( _POSShiftCashier value)?  $default,{required TResult orElse(),}){
final _that = this;
switch (_that) {
case _POSShiftCashier() when $default != null:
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

@optionalTypeArgs TResult map<TResult extends Object?>(TResult Function( _POSShiftCashier value)  $default,){
final _that = this;
switch (_that) {
case _POSShiftCashier():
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

@optionalTypeArgs TResult? mapOrNull<TResult extends Object?>(TResult? Function( _POSShiftCashier value)?  $default,){
final _that = this;
switch (_that) {
case _POSShiftCashier() when $default != null:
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

@optionalTypeArgs TResult maybeWhen<TResult extends Object?>(TResult Function( String id,  String name)?  $default,{required TResult orElse(),}) {final _that = this;
switch (_that) {
case _POSShiftCashier() when $default != null:
return $default(_that.id,_that.name);case _:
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

@optionalTypeArgs TResult when<TResult extends Object?>(TResult Function( String id,  String name)  $default,) {final _that = this;
switch (_that) {
case _POSShiftCashier():
return $default(_that.id,_that.name);case _:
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

@optionalTypeArgs TResult? whenOrNull<TResult extends Object?>(TResult? Function( String id,  String name)?  $default,) {final _that = this;
switch (_that) {
case _POSShiftCashier() when $default != null:
return $default(_that.id,_that.name);case _:
  return null;

}
}

}

/// @nodoc
@JsonSerializable()

class _POSShiftCashier implements POSShiftCashier {
  const _POSShiftCashier({required this.id, required this.name});
  factory _POSShiftCashier.fromJson(Map<String, dynamic> json) => _$POSShiftCashierFromJson(json);

@override final  String id;
@override final  String name;

/// Create a copy of POSShiftCashier
/// with the given fields replaced by the non-null parameter values.
@override @JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
_$POSShiftCashierCopyWith<_POSShiftCashier> get copyWith => __$POSShiftCashierCopyWithImpl<_POSShiftCashier>(this, _$identity);

@override
Map<String, dynamic> toJson() {
  return _$POSShiftCashierToJson(this, );
}

@override
bool operator ==(Object other) {
    return identical(this, other) || (other.runtimeType == runtimeType&&other is _POSShiftCashier&&(identical(other.id, id) || other.id == id)&&(identical(other.name, name) || other.name == name));
}

@JsonKey(includeFromJson: false, includeToJson: false)
@override
int get hashCode {
    return Object.hash(runtimeType,id,name);
}

@override
String toString() {
    return 'POSShiftCashier(id: $id, name: $name)';
}


}

/// @nodoc
abstract mixin class _$POSShiftCashierCopyWith<$Res> implements $POSShiftCashierCopyWith<$Res> {
  factory _$POSShiftCashierCopyWith(_POSShiftCashier value, $Res Function(_POSShiftCashier) _then) = __$POSShiftCashierCopyWithImpl;
@override @useResult
$Res call({
 String id, String name
});




}
/// @nodoc
class __$POSShiftCashierCopyWithImpl<$Res>
    implements _$POSShiftCashierCopyWith<$Res> {
  __$POSShiftCashierCopyWithImpl(this._self, this._then);

  final _POSShiftCashier _self;
  final $Res Function(_POSShiftCashier) _then;

/// Create a copy of POSShiftCashier
/// with the given fields replaced by the non-null parameter values.
@override @pragma('vm:prefer-inline') $Res call({Object? id = null,Object? name = null,}) {
  return _then(_POSShiftCashier(
id: null == id ? _self.id : id // ignore: cast_nullable_to_non_nullable
as String,name: null == name ? _self.name : name // ignore: cast_nullable_to_non_nullable
as String,
  ));
}


}

// dart format on
