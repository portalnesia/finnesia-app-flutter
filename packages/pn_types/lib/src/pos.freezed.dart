// GENERATED CODE - DO NOT MODIFY BY HAND
// coverage:ignore-file
// ignore_for_file: type=lint, type=warning, deprecated_member_use, deprecated_member_use_from_same_package
// ignore_for_file: unused_element, deprecated_member_use, deprecated_member_use_from_same_package, use_function_type_syntax_for_parameters, unnecessary_const, avoid_init_to_null, invalid_override_different_default_values_named, prefer_expression_function_bodies, annotate_overrides, invalid_annotation_target, unnecessary_question_mark

part of 'pos.dart';

// **************************************************************************
// FreezedGenerator
// **************************************************************************

// GENERATED CODE - DO NOT MODIFY BY HAND
// dart format off
T _$identity<T>(T value) => value;

/// @nodoc
mixin _$NamedRef {

 String get id; String? get name;
/// Create a copy of NamedRef
/// with the given fields replaced by the non-null parameter values.
@JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
$NamedRefCopyWith<NamedRef> get copyWith => _$NamedRefCopyWithImpl<NamedRef>(this as NamedRef, _$identity);

  /// Serializes this NamedRef to a JSON map.
  Map<String, dynamic> toJson();


@override
bool operator ==(Object other) {
  final _this = this as NamedRef;
  return identical(this, other) || (other.runtimeType == runtimeType&&other is NamedRef&&(identical(other.id, _this.id) || other.id == _this.id)&&(identical(other.name, _this.name) || other.name == _this.name));
}

@JsonKey(includeFromJson: false, includeToJson: false)
@override
int get hashCode {
  final _this = this as NamedRef;
  return Object.hash(runtimeType,_this.id,_this.name);
}

@override
String toString() {
  final _this = this as NamedRef;
  return 'NamedRef(id: ${_this.id}, name: ${_this.name})';
}


}

/// @nodoc
abstract mixin class $NamedRefCopyWith<$Res>  {
  factory $NamedRefCopyWith(NamedRef value, $Res Function(NamedRef) _then) = _$NamedRefCopyWithImpl;
@useResult
$Res call({
 String id, String? name
});




}
/// @nodoc
class _$NamedRefCopyWithImpl<$Res>
    implements $NamedRefCopyWith<$Res> {
  _$NamedRefCopyWithImpl(this._self, this._then);

  final NamedRef _self;
  final $Res Function(NamedRef) _then;

/// Create a copy of NamedRef
/// with the given fields replaced by the non-null parameter values.
@pragma('vm:prefer-inline') @override $Res call({Object? id = null,Object? name = freezed,}) {
  return _then(NamedRef(
id: null == id ? _self.id : id // ignore: cast_nullable_to_non_nullable
as String,name: freezed == name ? _self.name : name // ignore: cast_nullable_to_non_nullable
as String?,
  ));
}

}


/// Adds pattern-matching-related methods to [NamedRef].
extension NamedRefPatterns on NamedRef {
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

@optionalTypeArgs TResult maybeMap<TResult extends Object?>(TResult Function( _NamedRef value)?  $default,{required TResult orElse(),}){
final _that = this;
switch (_that) {
case _NamedRef() when $default != null:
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

@optionalTypeArgs TResult map<TResult extends Object?>(TResult Function( _NamedRef value)  $default,){
final _that = this;
switch (_that) {
case _NamedRef():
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

@optionalTypeArgs TResult? mapOrNull<TResult extends Object?>(TResult? Function( _NamedRef value)?  $default,){
final _that = this;
switch (_that) {
case _NamedRef() when $default != null:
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

@optionalTypeArgs TResult maybeWhen<TResult extends Object?>(TResult Function( String id,  String? name)?  $default,{required TResult orElse(),}) {final _that = this;
switch (_that) {
case _NamedRef() when $default != null:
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

@optionalTypeArgs TResult when<TResult extends Object?>(TResult Function( String id,  String? name)  $default,) {final _that = this;
switch (_that) {
case _NamedRef():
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

@optionalTypeArgs TResult? whenOrNull<TResult extends Object?>(TResult? Function( String id,  String? name)?  $default,) {final _that = this;
switch (_that) {
case _NamedRef() when $default != null:
return $default(_that.id,_that.name);case _:
  return null;

}
}

}

/// @nodoc
@JsonSerializable()

class _NamedRef implements NamedRef {
  const _NamedRef({required this.id, this.name});
  factory _NamedRef.fromJson(Map<String, dynamic> json) => _$NamedRefFromJson(json);

@override final  String id;
@override final  String? name;

/// Create a copy of NamedRef
/// with the given fields replaced by the non-null parameter values.
@override @JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
_$NamedRefCopyWith<_NamedRef> get copyWith => __$NamedRefCopyWithImpl<_NamedRef>(this, _$identity);

@override
Map<String, dynamic> toJson() {
  return _$NamedRefToJson(this, );
}

@override
bool operator ==(Object other) {
    return identical(this, other) || (other.runtimeType == runtimeType&&other is _NamedRef&&(identical(other.id, id) || other.id == id)&&(identical(other.name, name) || other.name == name));
}

@JsonKey(includeFromJson: false, includeToJson: false)
@override
int get hashCode {
    return Object.hash(runtimeType,id,name);
}

@override
String toString() {
    return 'NamedRef(id: $id, name: $name)';
}


}

/// @nodoc
abstract mixin class _$NamedRefCopyWith<$Res> implements $NamedRefCopyWith<$Res> {
  factory _$NamedRefCopyWith(_NamedRef value, $Res Function(_NamedRef) _then) = __$NamedRefCopyWithImpl;
@override @useResult
$Res call({
 String id, String? name
});




}
/// @nodoc
class __$NamedRefCopyWithImpl<$Res>
    implements _$NamedRefCopyWith<$Res> {
  __$NamedRefCopyWithImpl(this._self, this._then);

  final _NamedRef _self;
  final $Res Function(_NamedRef) _then;

/// Create a copy of NamedRef
/// with the given fields replaced by the non-null parameter values.
@override @pragma('vm:prefer-inline') $Res call({Object? id = null,Object? name = freezed,}) {
  return _then(_NamedRef(
id: null == id ? _self.id : id // ignore: cast_nullable_to_non_nullable
as String,name: freezed == name ? _self.name : name // ignore: cast_nullable_to_non_nullable
as String?,
  ));
}


}


/// @nodoc
mixin _$POSSalePayment {

 String get id; String get method;/// The method's name as the server resolved it. Absent from an older server: the label
/// then falls back to the till's own words (`posMethodLabel` in `pn_pos`).
@JsonKey(name: 'method_name') String? get methodName; num get amount; String? get reference;
/// Create a copy of POSSalePayment
/// with the given fields replaced by the non-null parameter values.
@JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
$POSSalePaymentCopyWith<POSSalePayment> get copyWith => _$POSSalePaymentCopyWithImpl<POSSalePayment>(this as POSSalePayment, _$identity);

  /// Serializes this POSSalePayment to a JSON map.
  Map<String, dynamic> toJson();


@override
bool operator ==(Object other) {
  final _this = this as POSSalePayment;
  return identical(this, other) || (other.runtimeType == runtimeType&&other is POSSalePayment&&(identical(other.id, _this.id) || other.id == _this.id)&&(identical(other.method, _this.method) || other.method == _this.method)&&(identical(other.methodName, _this.methodName) || other.methodName == _this.methodName)&&(identical(other.amount, _this.amount) || other.amount == _this.amount)&&(identical(other.reference, _this.reference) || other.reference == _this.reference));
}

@JsonKey(includeFromJson: false, includeToJson: false)
@override
int get hashCode {
  final _this = this as POSSalePayment;
  return Object.hash(runtimeType,_this.id,_this.method,_this.methodName,_this.amount,_this.reference);
}

@override
String toString() {
  final _this = this as POSSalePayment;
  return 'POSSalePayment(id: ${_this.id}, method: ${_this.method}, methodName: ${_this.methodName}, amount: ${_this.amount}, reference: ${_this.reference})';
}


}

/// @nodoc
abstract mixin class $POSSalePaymentCopyWith<$Res>  {
  factory $POSSalePaymentCopyWith(POSSalePayment value, $Res Function(POSSalePayment) _then) = _$POSSalePaymentCopyWithImpl;
@useResult
$Res call({
 String id, String method,@JsonKey(name: 'method_name') String? methodName, num amount, String? reference
});




}
/// @nodoc
class _$POSSalePaymentCopyWithImpl<$Res>
    implements $POSSalePaymentCopyWith<$Res> {
  _$POSSalePaymentCopyWithImpl(this._self, this._then);

  final POSSalePayment _self;
  final $Res Function(POSSalePayment) _then;

/// Create a copy of POSSalePayment
/// with the given fields replaced by the non-null parameter values.
@pragma('vm:prefer-inline') @override $Res call({Object? id = null,Object? method = null,Object? methodName = freezed,Object? amount = null,Object? reference = freezed,}) {
  return _then(POSSalePayment(
id: null == id ? _self.id : id // ignore: cast_nullable_to_non_nullable
as String,method: null == method ? _self.method : method // ignore: cast_nullable_to_non_nullable
as String,methodName: freezed == methodName ? _self.methodName : methodName // ignore: cast_nullable_to_non_nullable
as String?,amount: null == amount ? _self.amount : amount // ignore: cast_nullable_to_non_nullable
as num,reference: freezed == reference ? _self.reference : reference // ignore: cast_nullable_to_non_nullable
as String?,
  ));
}

}


/// Adds pattern-matching-related methods to [POSSalePayment].
extension POSSalePaymentPatterns on POSSalePayment {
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

@optionalTypeArgs TResult maybeMap<TResult extends Object?>(TResult Function( _POSSalePayment value)?  $default,{required TResult orElse(),}){
final _that = this;
switch (_that) {
case _POSSalePayment() when $default != null:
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

@optionalTypeArgs TResult map<TResult extends Object?>(TResult Function( _POSSalePayment value)  $default,){
final _that = this;
switch (_that) {
case _POSSalePayment():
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

@optionalTypeArgs TResult? mapOrNull<TResult extends Object?>(TResult? Function( _POSSalePayment value)?  $default,){
final _that = this;
switch (_that) {
case _POSSalePayment() when $default != null:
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

@optionalTypeArgs TResult maybeWhen<TResult extends Object?>(TResult Function( String id,  String method, @JsonKey(name: 'method_name')  String? methodName,  num amount,  String? reference)?  $default,{required TResult orElse(),}) {final _that = this;
switch (_that) {
case _POSSalePayment() when $default != null:
return $default(_that.id,_that.method,_that.methodName,_that.amount,_that.reference);case _:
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

@optionalTypeArgs TResult when<TResult extends Object?>(TResult Function( String id,  String method, @JsonKey(name: 'method_name')  String? methodName,  num amount,  String? reference)  $default,) {final _that = this;
switch (_that) {
case _POSSalePayment():
return $default(_that.id,_that.method,_that.methodName,_that.amount,_that.reference);case _:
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

@optionalTypeArgs TResult? whenOrNull<TResult extends Object?>(TResult? Function( String id,  String method, @JsonKey(name: 'method_name')  String? methodName,  num amount,  String? reference)?  $default,) {final _that = this;
switch (_that) {
case _POSSalePayment() when $default != null:
return $default(_that.id,_that.method,_that.methodName,_that.amount,_that.reference);case _:
  return null;

}
}

}

/// @nodoc
@JsonSerializable()

class _POSSalePayment implements POSSalePayment {
  const _POSSalePayment({required this.id, required this.method, @JsonKey(name: 'method_name') this.methodName, required this.amount, this.reference});
  factory _POSSalePayment.fromJson(Map<String, dynamic> json) => _$POSSalePaymentFromJson(json);

@override final  String id;
@override final  String method;
/// The method's name as the server resolved it. Absent from an older server: the label
/// then falls back to the till's own words (`posMethodLabel` in `pn_pos`).
@override@JsonKey(name: 'method_name') final  String? methodName;
@override final  num amount;
@override final  String? reference;

/// Create a copy of POSSalePayment
/// with the given fields replaced by the non-null parameter values.
@override @JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
_$POSSalePaymentCopyWith<_POSSalePayment> get copyWith => __$POSSalePaymentCopyWithImpl<_POSSalePayment>(this, _$identity);

@override
Map<String, dynamic> toJson() {
  return _$POSSalePaymentToJson(this, );
}

@override
bool operator ==(Object other) {
    return identical(this, other) || (other.runtimeType == runtimeType&&other is _POSSalePayment&&(identical(other.id, id) || other.id == id)&&(identical(other.method, method) || other.method == method)&&(identical(other.methodName, methodName) || other.methodName == methodName)&&(identical(other.amount, amount) || other.amount == amount)&&(identical(other.reference, reference) || other.reference == reference));
}

@JsonKey(includeFromJson: false, includeToJson: false)
@override
int get hashCode {
    return Object.hash(runtimeType,id,method,methodName,amount,reference);
}

@override
String toString() {
    return 'POSSalePayment(id: $id, method: $method, methodName: $methodName, amount: $amount, reference: $reference)';
}


}

/// @nodoc
abstract mixin class _$POSSalePaymentCopyWith<$Res> implements $POSSalePaymentCopyWith<$Res> {
  factory _$POSSalePaymentCopyWith(_POSSalePayment value, $Res Function(_POSSalePayment) _then) = __$POSSalePaymentCopyWithImpl;
@override @useResult
$Res call({
 String id, String method,@JsonKey(name: 'method_name') String? methodName, num amount, String? reference
});




}
/// @nodoc
class __$POSSalePaymentCopyWithImpl<$Res>
    implements _$POSSalePaymentCopyWith<$Res> {
  __$POSSalePaymentCopyWithImpl(this._self, this._then);

  final _POSSalePayment _self;
  final $Res Function(_POSSalePayment) _then;

/// Create a copy of POSSalePayment
/// with the given fields replaced by the non-null parameter values.
@override @pragma('vm:prefer-inline') $Res call({Object? id = null,Object? method = null,Object? methodName = freezed,Object? amount = null,Object? reference = freezed,}) {
  return _then(_POSSalePayment(
id: null == id ? _self.id : id // ignore: cast_nullable_to_non_nullable
as String,method: null == method ? _self.method : method // ignore: cast_nullable_to_non_nullable
as String,methodName: freezed == methodName ? _self.methodName : methodName // ignore: cast_nullable_to_non_nullable
as String?,amount: null == amount ? _self.amount : amount // ignore: cast_nullable_to_non_nullable
as num,reference: freezed == reference ? _self.reference : reference // ignore: cast_nullable_to_non_nullable
as String?,
  ));
}


}


/// @nodoc
mixin _$SalesInvoiceItemProduct {

 String get id; String? get name;@JsonKey(includeIfNull: false) Category? get category;/// The product's own unit and its other ones: what tells a line sold in another unit, and
/// names that unit when the line comes without it.
@JsonKey(name: 'unit_id', includeIfNull: false) String? get unitId;@JsonKey(includeIfNull: false) List<ProductOtherUnit>? get units;@JsonKey(includeIfNull: false) String? get sku;
/// Create a copy of SalesInvoiceItemProduct
/// with the given fields replaced by the non-null parameter values.
@JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
$SalesInvoiceItemProductCopyWith<SalesInvoiceItemProduct> get copyWith => _$SalesInvoiceItemProductCopyWithImpl<SalesInvoiceItemProduct>(this as SalesInvoiceItemProduct, _$identity);

  /// Serializes this SalesInvoiceItemProduct to a JSON map.
  Map<String, dynamic> toJson();


@override
bool operator ==(Object other) {
  final _this = this as SalesInvoiceItemProduct;
  return identical(this, other) || (other.runtimeType == runtimeType&&other is SalesInvoiceItemProduct&&(identical(other.id, _this.id) || other.id == _this.id)&&(identical(other.name, _this.name) || other.name == _this.name)&&(identical(other.category, _this.category) || other.category == _this.category)&&(identical(other.unitId, _this.unitId) || other.unitId == _this.unitId)&&const DeepCollectionEquality().equals(other.units, _this.units)&&(identical(other.sku, _this.sku) || other.sku == _this.sku));
}

@JsonKey(includeFromJson: false, includeToJson: false)
@override
int get hashCode {
  final _this = this as SalesInvoiceItemProduct;
  return Object.hash(runtimeType,_this.id,_this.name,_this.category,_this.unitId,const DeepCollectionEquality().hash(_this.units),_this.sku);
}

@override
String toString() {
  final _this = this as SalesInvoiceItemProduct;
  return 'SalesInvoiceItemProduct(id: ${_this.id}, name: ${_this.name}, category: ${_this.category}, unitId: ${_this.unitId}, units: ${_this.units}, sku: ${_this.sku})';
}


}

/// @nodoc
abstract mixin class $SalesInvoiceItemProductCopyWith<$Res>  {
  factory $SalesInvoiceItemProductCopyWith(SalesInvoiceItemProduct value, $Res Function(SalesInvoiceItemProduct) _then) = _$SalesInvoiceItemProductCopyWithImpl;
@useResult
$Res call({
 String id, String? name,@JsonKey(includeIfNull: false) Category? category,@JsonKey(name: 'unit_id', includeIfNull: false) String? unitId,@JsonKey(includeIfNull: false) List<ProductOtherUnit>? units,@JsonKey(includeIfNull: false) String? sku
});


$CategoryCopyWith<$Res>? get category;

}
/// @nodoc
class _$SalesInvoiceItemProductCopyWithImpl<$Res>
    implements $SalesInvoiceItemProductCopyWith<$Res> {
  _$SalesInvoiceItemProductCopyWithImpl(this._self, this._then);

  final SalesInvoiceItemProduct _self;
  final $Res Function(SalesInvoiceItemProduct) _then;

/// Create a copy of SalesInvoiceItemProduct
/// with the given fields replaced by the non-null parameter values.
@pragma('vm:prefer-inline') @override $Res call({Object? id = null,Object? name = freezed,Object? category = freezed,Object? unitId = freezed,Object? units = freezed,Object? sku = freezed,}) {
  return _then(SalesInvoiceItemProduct(
id: null == id ? _self.id : id // ignore: cast_nullable_to_non_nullable
as String,name: freezed == name ? _self.name : name // ignore: cast_nullable_to_non_nullable
as String?,category: freezed == category ? _self.category : category // ignore: cast_nullable_to_non_nullable
as Category?,unitId: freezed == unitId ? _self.unitId : unitId // ignore: cast_nullable_to_non_nullable
as String?,units: freezed == units ? _self.units : units // ignore: cast_nullable_to_non_nullable
as List<ProductOtherUnit>?,sku: freezed == sku ? _self.sku : sku // ignore: cast_nullable_to_non_nullable
as String?,
  ));
}
/// Create a copy of SalesInvoiceItemProduct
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
}
}


/// Adds pattern-matching-related methods to [SalesInvoiceItemProduct].
extension SalesInvoiceItemProductPatterns on SalesInvoiceItemProduct {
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

@optionalTypeArgs TResult maybeMap<TResult extends Object?>(TResult Function( _SalesInvoiceItemProduct value)?  $default,{required TResult orElse(),}){
final _that = this;
switch (_that) {
case _SalesInvoiceItemProduct() when $default != null:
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

@optionalTypeArgs TResult map<TResult extends Object?>(TResult Function( _SalesInvoiceItemProduct value)  $default,){
final _that = this;
switch (_that) {
case _SalesInvoiceItemProduct():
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

@optionalTypeArgs TResult? mapOrNull<TResult extends Object?>(TResult? Function( _SalesInvoiceItemProduct value)?  $default,){
final _that = this;
switch (_that) {
case _SalesInvoiceItemProduct() when $default != null:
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

@optionalTypeArgs TResult maybeWhen<TResult extends Object?>(TResult Function( String id,  String? name, @JsonKey(includeIfNull: false)  Category? category, @JsonKey(name: 'unit_id', includeIfNull: false)  String? unitId, @JsonKey(includeIfNull: false)  List<ProductOtherUnit>? units, @JsonKey(includeIfNull: false)  String? sku)?  $default,{required TResult orElse(),}) {final _that = this;
switch (_that) {
case _SalesInvoiceItemProduct() when $default != null:
return $default(_that.id,_that.name,_that.category,_that.unitId,_that.units,_that.sku);case _:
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

@optionalTypeArgs TResult when<TResult extends Object?>(TResult Function( String id,  String? name, @JsonKey(includeIfNull: false)  Category? category, @JsonKey(name: 'unit_id', includeIfNull: false)  String? unitId, @JsonKey(includeIfNull: false)  List<ProductOtherUnit>? units, @JsonKey(includeIfNull: false)  String? sku)  $default,) {final _that = this;
switch (_that) {
case _SalesInvoiceItemProduct():
return $default(_that.id,_that.name,_that.category,_that.unitId,_that.units,_that.sku);case _:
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

@optionalTypeArgs TResult? whenOrNull<TResult extends Object?>(TResult? Function( String id,  String? name, @JsonKey(includeIfNull: false)  Category? category, @JsonKey(name: 'unit_id', includeIfNull: false)  String? unitId, @JsonKey(includeIfNull: false)  List<ProductOtherUnit>? units, @JsonKey(includeIfNull: false)  String? sku)?  $default,) {final _that = this;
switch (_that) {
case _SalesInvoiceItemProduct() when $default != null:
return $default(_that.id,_that.name,_that.category,_that.unitId,_that.units,_that.sku);case _:
  return null;

}
}

}

/// @nodoc

@JsonSerializable(explicitToJson: true)
class _SalesInvoiceItemProduct implements SalesInvoiceItemProduct {
  const _SalesInvoiceItemProduct({required this.id, this.name, @JsonKey(includeIfNull: false) this.category, @JsonKey(name: 'unit_id', includeIfNull: false) this.unitId, @JsonKey(includeIfNull: false)  List<ProductOtherUnit>? units, @JsonKey(includeIfNull: false) this.sku}): _units = units;
  factory _SalesInvoiceItemProduct.fromJson(Map<String, dynamic> json) => _$SalesInvoiceItemProductFromJson(json);

@override final  String id;
@override final  String? name;
@override@JsonKey(includeIfNull: false) final  Category? category;
/// The product's own unit and its other ones: what tells a line sold in another unit, and
/// names that unit when the line comes without it.
@override@JsonKey(name: 'unit_id', includeIfNull: false) final  String? unitId;
 final  List<ProductOtherUnit>? _units;
@override@JsonKey(includeIfNull: false) List<ProductOtherUnit>? get units {
  final value = _units;
  if (value == null) return null;
  if (_units is EqualUnmodifiableListView) return _units;
  // ignore: implicit_dynamic_type
  return EqualUnmodifiableListView(value);
}

@override@JsonKey(includeIfNull: false) final  String? sku;

/// Create a copy of SalesInvoiceItemProduct
/// with the given fields replaced by the non-null parameter values.
@override @JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
_$SalesInvoiceItemProductCopyWith<_SalesInvoiceItemProduct> get copyWith => __$SalesInvoiceItemProductCopyWithImpl<_SalesInvoiceItemProduct>(this, _$identity);

@override
Map<String, dynamic> toJson() {
  return _$SalesInvoiceItemProductToJson(this, );
}

@override
bool operator ==(Object other) {
    return identical(this, other) || (other.runtimeType == runtimeType&&other is _SalesInvoiceItemProduct&&(identical(other.id, id) || other.id == id)&&(identical(other.name, name) || other.name == name)&&(identical(other.category, category) || other.category == category)&&(identical(other.unitId, unitId) || other.unitId == unitId)&&const DeepCollectionEquality().equals(other.units, _units)&&(identical(other.sku, sku) || other.sku == sku));
}

@JsonKey(includeFromJson: false, includeToJson: false)
@override
int get hashCode {
    return Object.hash(runtimeType,id,name,category,unitId,const DeepCollectionEquality().hash(_units),sku);
}

@override
String toString() {
    return 'SalesInvoiceItemProduct(id: $id, name: $name, category: $category, unitId: $unitId, units: $units, sku: $sku)';
}


}

/// @nodoc
abstract mixin class _$SalesInvoiceItemProductCopyWith<$Res> implements $SalesInvoiceItemProductCopyWith<$Res> {
  factory _$SalesInvoiceItemProductCopyWith(_SalesInvoiceItemProduct value, $Res Function(_SalesInvoiceItemProduct) _then) = __$SalesInvoiceItemProductCopyWithImpl;
@override @useResult
$Res call({
 String id, String? name,@JsonKey(includeIfNull: false) Category? category,@JsonKey(name: 'unit_id', includeIfNull: false) String? unitId,@JsonKey(includeIfNull: false) List<ProductOtherUnit>? units,@JsonKey(includeIfNull: false) String? sku
});


@override $CategoryCopyWith<$Res>? get category;

}
/// @nodoc
class __$SalesInvoiceItemProductCopyWithImpl<$Res>
    implements _$SalesInvoiceItemProductCopyWith<$Res> {
  __$SalesInvoiceItemProductCopyWithImpl(this._self, this._then);

  final _SalesInvoiceItemProduct _self;
  final $Res Function(_SalesInvoiceItemProduct) _then;

/// Create a copy of SalesInvoiceItemProduct
/// with the given fields replaced by the non-null parameter values.
@override @pragma('vm:prefer-inline') $Res call({Object? id = null,Object? name = freezed,Object? category = freezed,Object? unitId = freezed,Object? units = freezed,Object? sku = freezed,}) {
  return _then(_SalesInvoiceItemProduct(
id: null == id ? _self.id : id // ignore: cast_nullable_to_non_nullable
as String,name: freezed == name ? _self.name : name // ignore: cast_nullable_to_non_nullable
as String?,category: freezed == category ? _self.category : category // ignore: cast_nullable_to_non_nullable
as Category?,unitId: freezed == unitId ? _self.unitId : unitId // ignore: cast_nullable_to_non_nullable
as String?,units: freezed == units ? _self._units : units // ignore: cast_nullable_to_non_nullable
as List<ProductOtherUnit>?,sku: freezed == sku ? _self.sku : sku // ignore: cast_nullable_to_non_nullable
as String?,
  ));
}

/// Create a copy of SalesInvoiceItemProduct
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
}
}


/// @nodoc
mixin _$SalesInvoicePromotion {

 String get id;@JsonKey(name: 'invoice_item_id') String? get invoiceItemId;@JsonKey(name: 'promotion_id') String get promotionId;@JsonKey(name: 'promotion_name') String get promotionName; int get sequence; String get formula;@JsonKey(name: 'discount_amount') num get discountAmount;
/// Create a copy of SalesInvoicePromotion
/// with the given fields replaced by the non-null parameter values.
@JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
$SalesInvoicePromotionCopyWith<SalesInvoicePromotion> get copyWith => _$SalesInvoicePromotionCopyWithImpl<SalesInvoicePromotion>(this as SalesInvoicePromotion, _$identity);

  /// Serializes this SalesInvoicePromotion to a JSON map.
  Map<String, dynamic> toJson();


@override
bool operator ==(Object other) {
  final _this = this as SalesInvoicePromotion;
  return identical(this, other) || (other.runtimeType == runtimeType&&other is SalesInvoicePromotion&&(identical(other.id, _this.id) || other.id == _this.id)&&(identical(other.invoiceItemId, _this.invoiceItemId) || other.invoiceItemId == _this.invoiceItemId)&&(identical(other.promotionId, _this.promotionId) || other.promotionId == _this.promotionId)&&(identical(other.promotionName, _this.promotionName) || other.promotionName == _this.promotionName)&&(identical(other.sequence, _this.sequence) || other.sequence == _this.sequence)&&(identical(other.formula, _this.formula) || other.formula == _this.formula)&&(identical(other.discountAmount, _this.discountAmount) || other.discountAmount == _this.discountAmount));
}

@JsonKey(includeFromJson: false, includeToJson: false)
@override
int get hashCode {
  final _this = this as SalesInvoicePromotion;
  return Object.hash(runtimeType,_this.id,_this.invoiceItemId,_this.promotionId,_this.promotionName,_this.sequence,_this.formula,_this.discountAmount);
}

@override
String toString() {
  final _this = this as SalesInvoicePromotion;
  return 'SalesInvoicePromotion(id: ${_this.id}, invoiceItemId: ${_this.invoiceItemId}, promotionId: ${_this.promotionId}, promotionName: ${_this.promotionName}, sequence: ${_this.sequence}, formula: ${_this.formula}, discountAmount: ${_this.discountAmount})';
}


}

/// @nodoc
abstract mixin class $SalesInvoicePromotionCopyWith<$Res>  {
  factory $SalesInvoicePromotionCopyWith(SalesInvoicePromotion value, $Res Function(SalesInvoicePromotion) _then) = _$SalesInvoicePromotionCopyWithImpl;
@useResult
$Res call({
 String id,@JsonKey(name: 'invoice_item_id') String? invoiceItemId,@JsonKey(name: 'promotion_id') String promotionId,@JsonKey(name: 'promotion_name') String promotionName, int sequence, String formula,@JsonKey(name: 'discount_amount') num discountAmount
});




}
/// @nodoc
class _$SalesInvoicePromotionCopyWithImpl<$Res>
    implements $SalesInvoicePromotionCopyWith<$Res> {
  _$SalesInvoicePromotionCopyWithImpl(this._self, this._then);

  final SalesInvoicePromotion _self;
  final $Res Function(SalesInvoicePromotion) _then;

/// Create a copy of SalesInvoicePromotion
/// with the given fields replaced by the non-null parameter values.
@pragma('vm:prefer-inline') @override $Res call({Object? id = null,Object? invoiceItemId = freezed,Object? promotionId = null,Object? promotionName = null,Object? sequence = null,Object? formula = null,Object? discountAmount = null,}) {
  return _then(SalesInvoicePromotion(
id: null == id ? _self.id : id // ignore: cast_nullable_to_non_nullable
as String,invoiceItemId: freezed == invoiceItemId ? _self.invoiceItemId : invoiceItemId // ignore: cast_nullable_to_non_nullable
as String?,promotionId: null == promotionId ? _self.promotionId : promotionId // ignore: cast_nullable_to_non_nullable
as String,promotionName: null == promotionName ? _self.promotionName : promotionName // ignore: cast_nullable_to_non_nullable
as String,sequence: null == sequence ? _self.sequence : sequence // ignore: cast_nullable_to_non_nullable
as int,formula: null == formula ? _self.formula : formula // ignore: cast_nullable_to_non_nullable
as String,discountAmount: null == discountAmount ? _self.discountAmount : discountAmount // ignore: cast_nullable_to_non_nullable
as num,
  ));
}

}


/// Adds pattern-matching-related methods to [SalesInvoicePromotion].
extension SalesInvoicePromotionPatterns on SalesInvoicePromotion {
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

@optionalTypeArgs TResult maybeMap<TResult extends Object?>(TResult Function( _SalesInvoicePromotion value)?  $default,{required TResult orElse(),}){
final _that = this;
switch (_that) {
case _SalesInvoicePromotion() when $default != null:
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

@optionalTypeArgs TResult map<TResult extends Object?>(TResult Function( _SalesInvoicePromotion value)  $default,){
final _that = this;
switch (_that) {
case _SalesInvoicePromotion():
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

@optionalTypeArgs TResult? mapOrNull<TResult extends Object?>(TResult? Function( _SalesInvoicePromotion value)?  $default,){
final _that = this;
switch (_that) {
case _SalesInvoicePromotion() when $default != null:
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

@optionalTypeArgs TResult maybeWhen<TResult extends Object?>(TResult Function( String id, @JsonKey(name: 'invoice_item_id')  String? invoiceItemId, @JsonKey(name: 'promotion_id')  String promotionId, @JsonKey(name: 'promotion_name')  String promotionName,  int sequence,  String formula, @JsonKey(name: 'discount_amount')  num discountAmount)?  $default,{required TResult orElse(),}) {final _that = this;
switch (_that) {
case _SalesInvoicePromotion() when $default != null:
return $default(_that.id,_that.invoiceItemId,_that.promotionId,_that.promotionName,_that.sequence,_that.formula,_that.discountAmount);case _:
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

@optionalTypeArgs TResult when<TResult extends Object?>(TResult Function( String id, @JsonKey(name: 'invoice_item_id')  String? invoiceItemId, @JsonKey(name: 'promotion_id')  String promotionId, @JsonKey(name: 'promotion_name')  String promotionName,  int sequence,  String formula, @JsonKey(name: 'discount_amount')  num discountAmount)  $default,) {final _that = this;
switch (_that) {
case _SalesInvoicePromotion():
return $default(_that.id,_that.invoiceItemId,_that.promotionId,_that.promotionName,_that.sequence,_that.formula,_that.discountAmount);case _:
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

@optionalTypeArgs TResult? whenOrNull<TResult extends Object?>(TResult? Function( String id, @JsonKey(name: 'invoice_item_id')  String? invoiceItemId, @JsonKey(name: 'promotion_id')  String promotionId, @JsonKey(name: 'promotion_name')  String promotionName,  int sequence,  String formula, @JsonKey(name: 'discount_amount')  num discountAmount)?  $default,) {final _that = this;
switch (_that) {
case _SalesInvoicePromotion() when $default != null:
return $default(_that.id,_that.invoiceItemId,_that.promotionId,_that.promotionName,_that.sequence,_that.formula,_that.discountAmount);case _:
  return null;

}
}

}

/// @nodoc
@JsonSerializable()

class _SalesInvoicePromotion implements SalesInvoicePromotion {
  const _SalesInvoicePromotion({required this.id, @JsonKey(name: 'invoice_item_id') this.invoiceItemId, @JsonKey(name: 'promotion_id') required this.promotionId, @JsonKey(name: 'promotion_name') required this.promotionName, required this.sequence, required this.formula, @JsonKey(name: 'discount_amount') required this.discountAmount});
  factory _SalesInvoicePromotion.fromJson(Map<String, dynamic> json) => _$SalesInvoicePromotionFromJson(json);

@override final  String id;
@override@JsonKey(name: 'invoice_item_id') final  String? invoiceItemId;
@override@JsonKey(name: 'promotion_id') final  String promotionId;
@override@JsonKey(name: 'promotion_name') final  String promotionName;
@override final  int sequence;
@override final  String formula;
@override@JsonKey(name: 'discount_amount') final  num discountAmount;

/// Create a copy of SalesInvoicePromotion
/// with the given fields replaced by the non-null parameter values.
@override @JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
_$SalesInvoicePromotionCopyWith<_SalesInvoicePromotion> get copyWith => __$SalesInvoicePromotionCopyWithImpl<_SalesInvoicePromotion>(this, _$identity);

@override
Map<String, dynamic> toJson() {
  return _$SalesInvoicePromotionToJson(this, );
}

@override
bool operator ==(Object other) {
    return identical(this, other) || (other.runtimeType == runtimeType&&other is _SalesInvoicePromotion&&(identical(other.id, id) || other.id == id)&&(identical(other.invoiceItemId, invoiceItemId) || other.invoiceItemId == invoiceItemId)&&(identical(other.promotionId, promotionId) || other.promotionId == promotionId)&&(identical(other.promotionName, promotionName) || other.promotionName == promotionName)&&(identical(other.sequence, sequence) || other.sequence == sequence)&&(identical(other.formula, formula) || other.formula == formula)&&(identical(other.discountAmount, discountAmount) || other.discountAmount == discountAmount));
}

@JsonKey(includeFromJson: false, includeToJson: false)
@override
int get hashCode {
    return Object.hash(runtimeType,id,invoiceItemId,promotionId,promotionName,sequence,formula,discountAmount);
}

@override
String toString() {
    return 'SalesInvoicePromotion(id: $id, invoiceItemId: $invoiceItemId, promotionId: $promotionId, promotionName: $promotionName, sequence: $sequence, formula: $formula, discountAmount: $discountAmount)';
}


}

/// @nodoc
abstract mixin class _$SalesInvoicePromotionCopyWith<$Res> implements $SalesInvoicePromotionCopyWith<$Res> {
  factory _$SalesInvoicePromotionCopyWith(_SalesInvoicePromotion value, $Res Function(_SalesInvoicePromotion) _then) = __$SalesInvoicePromotionCopyWithImpl;
@override @useResult
$Res call({
 String id,@JsonKey(name: 'invoice_item_id') String? invoiceItemId,@JsonKey(name: 'promotion_id') String promotionId,@JsonKey(name: 'promotion_name') String promotionName, int sequence, String formula,@JsonKey(name: 'discount_amount') num discountAmount
});




}
/// @nodoc
class __$SalesInvoicePromotionCopyWithImpl<$Res>
    implements _$SalesInvoicePromotionCopyWith<$Res> {
  __$SalesInvoicePromotionCopyWithImpl(this._self, this._then);

  final _SalesInvoicePromotion _self;
  final $Res Function(_SalesInvoicePromotion) _then;

/// Create a copy of SalesInvoicePromotion
/// with the given fields replaced by the non-null parameter values.
@override @pragma('vm:prefer-inline') $Res call({Object? id = null,Object? invoiceItemId = freezed,Object? promotionId = null,Object? promotionName = null,Object? sequence = null,Object? formula = null,Object? discountAmount = null,}) {
  return _then(_SalesInvoicePromotion(
id: null == id ? _self.id : id // ignore: cast_nullable_to_non_nullable
as String,invoiceItemId: freezed == invoiceItemId ? _self.invoiceItemId : invoiceItemId // ignore: cast_nullable_to_non_nullable
as String?,promotionId: null == promotionId ? _self.promotionId : promotionId // ignore: cast_nullable_to_non_nullable
as String,promotionName: null == promotionName ? _self.promotionName : promotionName // ignore: cast_nullable_to_non_nullable
as String,sequence: null == sequence ? _self.sequence : sequence // ignore: cast_nullable_to_non_nullable
as int,formula: null == formula ? _self.formula : formula // ignore: cast_nullable_to_non_nullable
as String,discountAmount: null == discountAmount ? _self.discountAmount : discountAmount // ignore: cast_nullable_to_non_nullable
as num,
  ));
}


}


/// @nodoc
mixin _$SalesInvoiceItem {

 String get id; num get quantity; num get price;@JsonKey(name: 'discount_percent', includeIfNull: false) num? get discountPercent;@JsonKey(name: 'discount_amount', includeIfNull: false) num? get discountAmount;@JsonKey(name: 'tax_id', includeIfNull: false) String? get taxId;@JsonKey(name: 'tax_rate') num get taxRate;@JsonKey(name: 'is_tax_inclusive') bool get isTaxInclusive;@JsonKey(name: 'line_subtotal') num get lineSubtotal;@JsonKey(name: 'line_tax') num get lineTax;@JsonKey(name: 'line_total') num get lineTotal; String? get description;/// What the cashier typed for the kitchen ("tidak pedas"); `null` on every line that is
/// not a POS line. Left out of the JSON when null, so a queued receipt of an older shape
/// reads back unchanged.
@JsonKey(includeIfNull: false) String? get note; SalesInvoiceItemProduct? get product;/// Canonical tiered discount ("10+5", "2+#500"); empty or null follows [discountPercent] /
/// [discountAmount].
@JsonKey(name: 'discount_formula', includeIfNull: false) String? get discountFormula;/// The starting discount then the cashier's step. The server stores it NULL on a line
/// without promotions; the whole formula is then in [discountFormula].
@JsonKey(name: 'manual_discount_formula', includeIfNull: false) String? get manualDiscountFormula;/// The promotions on this line, in the order they apply.
@JsonKey(includeIfNull: false) List<SalesInvoicePromotion>? get promotions;/// The starting discount the till put on the line (canonical); part of
/// [manualDiscountFormula].
@JsonKey(name: 'initial_discount_formula', includeIfNull: false) String? get initialDiscountFormula;/// A source this build does not know reads as null rather than failing the whole sale.
@JsonKey(name: 'initial_discount_source', includeIfNull: false, unknownEnumValue: JsonKey.nullForUndefinedEnumValue) POSInitialDiscountSource? get initialDiscountSource;/// The name the receipt shows for the starting discount (the sales category's, for
/// ADJUSTMENT), as it read at the sale.
@JsonKey(name: 'initial_discount_label', includeIfNull: false) String? get initialDiscountLabel;/// The line holds a promotion that allows no other discount: the bill discount skipped it.
@JsonKey(name: 'excludes_header_discount', includeIfNull: false) bool? get excludesHeaderDiscount;/// The serial or batch numbers sold on the line; a bundle line carries those of its
/// components. Absent on a line without numbers, and left out of the JSON then, so a line
/// without numbers and a receipt queued by an older build read and write exactly as before.
@JsonKey(name: 'serial_numbers', includeIfNull: false) List<POSSerialAssignment>? get serialNumbers;/// The menu line this add-on was sold with; null on every other line.
@JsonKey(name: 'parent_item_id', includeIfNull: false) String? get parentItemId;/// The 1-based place of the line on the invoice; 0 on lines older than the field.
@JsonKey(name: 'line_order', includeIfNull: false) int? get lineOrder;/// Which kitchen ticket an add-on line prints on; null on every other line.
@JsonKey(name: 'addon_ticket_mode', includeIfNull: false, unknownEnumValue: AddonTicketMode.menu) AddonTicketMode? get addonTicketMode;/// The text choices of a menu sold at the till.
@JsonKey(name: 'menu_choices', includeIfNull: false) List<MenuChoice>? get menuChoices;@JsonKey(name: 'unit_id', includeIfNull: false) String? get unitId;/// How many of the product's own unit one [unitId] held at the sale.
@JsonKey(name: 'unit_factor', includeIfNull: false) num? get unitFactor;@JsonKey(includeIfNull: false) ProductUnit? get unit;/// The salesperson the line is booked to (Komisi Sales); null while the add-on is off, and on
/// a receipt queued by an older build.
@JsonKey(includeIfNull: false) NamedRef? get sales;
/// Create a copy of SalesInvoiceItem
/// with the given fields replaced by the non-null parameter values.
@JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
$SalesInvoiceItemCopyWith<SalesInvoiceItem> get copyWith => _$SalesInvoiceItemCopyWithImpl<SalesInvoiceItem>(this as SalesInvoiceItem, _$identity);

  /// Serializes this SalesInvoiceItem to a JSON map.
  Map<String, dynamic> toJson();


@override
bool operator ==(Object other) {
  final _this = this as SalesInvoiceItem;
  return identical(this, other) || (other.runtimeType == runtimeType&&other is SalesInvoiceItem&&(identical(other.id, _this.id) || other.id == _this.id)&&(identical(other.quantity, _this.quantity) || other.quantity == _this.quantity)&&(identical(other.price, _this.price) || other.price == _this.price)&&(identical(other.discountPercent, _this.discountPercent) || other.discountPercent == _this.discountPercent)&&(identical(other.discountAmount, _this.discountAmount) || other.discountAmount == _this.discountAmount)&&(identical(other.taxId, _this.taxId) || other.taxId == _this.taxId)&&(identical(other.taxRate, _this.taxRate) || other.taxRate == _this.taxRate)&&(identical(other.isTaxInclusive, _this.isTaxInclusive) || other.isTaxInclusive == _this.isTaxInclusive)&&(identical(other.lineSubtotal, _this.lineSubtotal) || other.lineSubtotal == _this.lineSubtotal)&&(identical(other.lineTax, _this.lineTax) || other.lineTax == _this.lineTax)&&(identical(other.lineTotal, _this.lineTotal) || other.lineTotal == _this.lineTotal)&&(identical(other.description, _this.description) || other.description == _this.description)&&(identical(other.note, _this.note) || other.note == _this.note)&&(identical(other.product, _this.product) || other.product == _this.product)&&(identical(other.discountFormula, _this.discountFormula) || other.discountFormula == _this.discountFormula)&&(identical(other.manualDiscountFormula, _this.manualDiscountFormula) || other.manualDiscountFormula == _this.manualDiscountFormula)&&const DeepCollectionEquality().equals(other.promotions, _this.promotions)&&(identical(other.initialDiscountFormula, _this.initialDiscountFormula) || other.initialDiscountFormula == _this.initialDiscountFormula)&&(identical(other.initialDiscountSource, _this.initialDiscountSource) || other.initialDiscountSource == _this.initialDiscountSource)&&(identical(other.initialDiscountLabel, _this.initialDiscountLabel) || other.initialDiscountLabel == _this.initialDiscountLabel)&&(identical(other.excludesHeaderDiscount, _this.excludesHeaderDiscount) || other.excludesHeaderDiscount == _this.excludesHeaderDiscount)&&const DeepCollectionEquality().equals(other.serialNumbers, _this.serialNumbers)&&(identical(other.parentItemId, _this.parentItemId) || other.parentItemId == _this.parentItemId)&&(identical(other.lineOrder, _this.lineOrder) || other.lineOrder == _this.lineOrder)&&(identical(other.addonTicketMode, _this.addonTicketMode) || other.addonTicketMode == _this.addonTicketMode)&&const DeepCollectionEquality().equals(other.menuChoices, _this.menuChoices)&&(identical(other.unitId, _this.unitId) || other.unitId == _this.unitId)&&(identical(other.unitFactor, _this.unitFactor) || other.unitFactor == _this.unitFactor)&&(identical(other.unit, _this.unit) || other.unit == _this.unit)&&(identical(other.sales, _this.sales) || other.sales == _this.sales));
}

@JsonKey(includeFromJson: false, includeToJson: false)
@override
int get hashCode {
  final _this = this as SalesInvoiceItem;
  return Object.hashAll([runtimeType,_this.id,_this.quantity,_this.price,_this.discountPercent,_this.discountAmount,_this.taxId,_this.taxRate,_this.isTaxInclusive,_this.lineSubtotal,_this.lineTax,_this.lineTotal,_this.description,_this.note,_this.product,_this.discountFormula,_this.manualDiscountFormula,const DeepCollectionEquality().hash(_this.promotions),_this.initialDiscountFormula,_this.initialDiscountSource,_this.initialDiscountLabel,_this.excludesHeaderDiscount,const DeepCollectionEquality().hash(_this.serialNumbers),_this.parentItemId,_this.lineOrder,_this.addonTicketMode,const DeepCollectionEquality().hash(_this.menuChoices),_this.unitId,_this.unitFactor,_this.unit,_this.sales]);
}

@override
String toString() {
  final _this = this as SalesInvoiceItem;
  return 'SalesInvoiceItem(id: ${_this.id}, quantity: ${_this.quantity}, price: ${_this.price}, discountPercent: ${_this.discountPercent}, discountAmount: ${_this.discountAmount}, taxId: ${_this.taxId}, taxRate: ${_this.taxRate}, isTaxInclusive: ${_this.isTaxInclusive}, lineSubtotal: ${_this.lineSubtotal}, lineTax: ${_this.lineTax}, lineTotal: ${_this.lineTotal}, description: ${_this.description}, note: ${_this.note}, product: ${_this.product}, discountFormula: ${_this.discountFormula}, manualDiscountFormula: ${_this.manualDiscountFormula}, promotions: ${_this.promotions}, initialDiscountFormula: ${_this.initialDiscountFormula}, initialDiscountSource: ${_this.initialDiscountSource}, initialDiscountLabel: ${_this.initialDiscountLabel}, excludesHeaderDiscount: ${_this.excludesHeaderDiscount}, serialNumbers: ${_this.serialNumbers}, parentItemId: ${_this.parentItemId}, lineOrder: ${_this.lineOrder}, addonTicketMode: ${_this.addonTicketMode}, menuChoices: ${_this.menuChoices}, unitId: ${_this.unitId}, unitFactor: ${_this.unitFactor}, unit: ${_this.unit}, sales: ${_this.sales})';
}


}

/// @nodoc
abstract mixin class $SalesInvoiceItemCopyWith<$Res>  {
  factory $SalesInvoiceItemCopyWith(SalesInvoiceItem value, $Res Function(SalesInvoiceItem) _then) = _$SalesInvoiceItemCopyWithImpl;
@useResult
$Res call({
 String id, num quantity, num price,@JsonKey(name: 'discount_percent', includeIfNull: false) num? discountPercent,@JsonKey(name: 'discount_amount', includeIfNull: false) num? discountAmount,@JsonKey(name: 'tax_id', includeIfNull: false) String? taxId,@JsonKey(name: 'tax_rate') num taxRate,@JsonKey(name: 'is_tax_inclusive') bool isTaxInclusive,@JsonKey(name: 'line_subtotal') num lineSubtotal,@JsonKey(name: 'line_tax') num lineTax,@JsonKey(name: 'line_total') num lineTotal, String? description,@JsonKey(includeIfNull: false) String? note, SalesInvoiceItemProduct? product,@JsonKey(name: 'discount_formula', includeIfNull: false) String? discountFormula,@JsonKey(name: 'manual_discount_formula', includeIfNull: false) String? manualDiscountFormula,@JsonKey(includeIfNull: false) List<SalesInvoicePromotion>? promotions,@JsonKey(name: 'initial_discount_formula', includeIfNull: false) String? initialDiscountFormula,@JsonKey(name: 'initial_discount_source', includeIfNull: false, unknownEnumValue: JsonKey.nullForUndefinedEnumValue) POSInitialDiscountSource? initialDiscountSource,@JsonKey(name: 'initial_discount_label', includeIfNull: false) String? initialDiscountLabel,@JsonKey(name: 'excludes_header_discount', includeIfNull: false) bool? excludesHeaderDiscount,@JsonKey(name: 'serial_numbers', includeIfNull: false) List<POSSerialAssignment>? serialNumbers,@JsonKey(name: 'parent_item_id', includeIfNull: false) String? parentItemId,@JsonKey(name: 'line_order', includeIfNull: false) int? lineOrder,@JsonKey(name: 'addon_ticket_mode', includeIfNull: false, unknownEnumValue: AddonTicketMode.menu) AddonTicketMode? addonTicketMode,@JsonKey(name: 'menu_choices', includeIfNull: false) List<MenuChoice>? menuChoices,@JsonKey(name: 'unit_id', includeIfNull: false) String? unitId,@JsonKey(name: 'unit_factor', includeIfNull: false) num? unitFactor,@JsonKey(includeIfNull: false) ProductUnit? unit,@JsonKey(includeIfNull: false) NamedRef? sales
});


$SalesInvoiceItemProductCopyWith<$Res>? get product;$ProductUnitCopyWith<$Res>? get unit;$NamedRefCopyWith<$Res>? get sales;

}
/// @nodoc
class _$SalesInvoiceItemCopyWithImpl<$Res>
    implements $SalesInvoiceItemCopyWith<$Res> {
  _$SalesInvoiceItemCopyWithImpl(this._self, this._then);

  final SalesInvoiceItem _self;
  final $Res Function(SalesInvoiceItem) _then;

/// Create a copy of SalesInvoiceItem
/// with the given fields replaced by the non-null parameter values.
@pragma('vm:prefer-inline') @override $Res call({Object? id = null,Object? quantity = null,Object? price = null,Object? discountPercent = freezed,Object? discountAmount = freezed,Object? taxId = freezed,Object? taxRate = null,Object? isTaxInclusive = null,Object? lineSubtotal = null,Object? lineTax = null,Object? lineTotal = null,Object? description = freezed,Object? note = freezed,Object? product = freezed,Object? discountFormula = freezed,Object? manualDiscountFormula = freezed,Object? promotions = freezed,Object? initialDiscountFormula = freezed,Object? initialDiscountSource = freezed,Object? initialDiscountLabel = freezed,Object? excludesHeaderDiscount = freezed,Object? serialNumbers = freezed,Object? parentItemId = freezed,Object? lineOrder = freezed,Object? addonTicketMode = freezed,Object? menuChoices = freezed,Object? unitId = freezed,Object? unitFactor = freezed,Object? unit = freezed,Object? sales = freezed,}) {
  return _then(SalesInvoiceItem(
id: null == id ? _self.id : id // ignore: cast_nullable_to_non_nullable
as String,quantity: null == quantity ? _self.quantity : quantity // ignore: cast_nullable_to_non_nullable
as num,price: null == price ? _self.price : price // ignore: cast_nullable_to_non_nullable
as num,discountPercent: freezed == discountPercent ? _self.discountPercent : discountPercent // ignore: cast_nullable_to_non_nullable
as num?,discountAmount: freezed == discountAmount ? _self.discountAmount : discountAmount // ignore: cast_nullable_to_non_nullable
as num?,taxId: freezed == taxId ? _self.taxId : taxId // ignore: cast_nullable_to_non_nullable
as String?,taxRate: null == taxRate ? _self.taxRate : taxRate // ignore: cast_nullable_to_non_nullable
as num,isTaxInclusive: null == isTaxInclusive ? _self.isTaxInclusive : isTaxInclusive // ignore: cast_nullable_to_non_nullable
as bool,lineSubtotal: null == lineSubtotal ? _self.lineSubtotal : lineSubtotal // ignore: cast_nullable_to_non_nullable
as num,lineTax: null == lineTax ? _self.lineTax : lineTax // ignore: cast_nullable_to_non_nullable
as num,lineTotal: null == lineTotal ? _self.lineTotal : lineTotal // ignore: cast_nullable_to_non_nullable
as num,description: freezed == description ? _self.description : description // ignore: cast_nullable_to_non_nullable
as String?,note: freezed == note ? _self.note : note // ignore: cast_nullable_to_non_nullable
as String?,product: freezed == product ? _self.product : product // ignore: cast_nullable_to_non_nullable
as SalesInvoiceItemProduct?,discountFormula: freezed == discountFormula ? _self.discountFormula : discountFormula // ignore: cast_nullable_to_non_nullable
as String?,manualDiscountFormula: freezed == manualDiscountFormula ? _self.manualDiscountFormula : manualDiscountFormula // ignore: cast_nullable_to_non_nullable
as String?,promotions: freezed == promotions ? _self.promotions : promotions // ignore: cast_nullable_to_non_nullable
as List<SalesInvoicePromotion>?,initialDiscountFormula: freezed == initialDiscountFormula ? _self.initialDiscountFormula : initialDiscountFormula // ignore: cast_nullable_to_non_nullable
as String?,initialDiscountSource: freezed == initialDiscountSource ? _self.initialDiscountSource : initialDiscountSource // ignore: cast_nullable_to_non_nullable
as POSInitialDiscountSource?,initialDiscountLabel: freezed == initialDiscountLabel ? _self.initialDiscountLabel : initialDiscountLabel // ignore: cast_nullable_to_non_nullable
as String?,excludesHeaderDiscount: freezed == excludesHeaderDiscount ? _self.excludesHeaderDiscount : excludesHeaderDiscount // ignore: cast_nullable_to_non_nullable
as bool?,serialNumbers: freezed == serialNumbers ? _self.serialNumbers : serialNumbers // ignore: cast_nullable_to_non_nullable
as List<POSSerialAssignment>?,parentItemId: freezed == parentItemId ? _self.parentItemId : parentItemId // ignore: cast_nullable_to_non_nullable
as String?,lineOrder: freezed == lineOrder ? _self.lineOrder : lineOrder // ignore: cast_nullable_to_non_nullable
as int?,addonTicketMode: freezed == addonTicketMode ? _self.addonTicketMode : addonTicketMode // ignore: cast_nullable_to_non_nullable
as AddonTicketMode?,menuChoices: freezed == menuChoices ? _self.menuChoices : menuChoices // ignore: cast_nullable_to_non_nullable
as List<MenuChoice>?,unitId: freezed == unitId ? _self.unitId : unitId // ignore: cast_nullable_to_non_nullable
as String?,unitFactor: freezed == unitFactor ? _self.unitFactor : unitFactor // ignore: cast_nullable_to_non_nullable
as num?,unit: freezed == unit ? _self.unit : unit // ignore: cast_nullable_to_non_nullable
as ProductUnit?,sales: freezed == sales ? _self.sales : sales // ignore: cast_nullable_to_non_nullable
as NamedRef?,
  ));
}
/// Create a copy of SalesInvoiceItem
/// with the given fields replaced by the non-null parameter values.
@override
@pragma('vm:prefer-inline')
$SalesInvoiceItemProductCopyWith<$Res>? get product {
    if (_self.product == null) {
    return null;
  }

  return $SalesInvoiceItemProductCopyWith<$Res>(_self.product!, (value) {
    return _then(_self.copyWith(product: value));
  });
}/// Create a copy of SalesInvoiceItem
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
}/// Create a copy of SalesInvoiceItem
/// with the given fields replaced by the non-null parameter values.
@override
@pragma('vm:prefer-inline')
$NamedRefCopyWith<$Res>? get sales {
    if (_self.sales == null) {
    return null;
  }

  return $NamedRefCopyWith<$Res>(_self.sales!, (value) {
    return _then(_self.copyWith(sales: value));
  });
}
}


/// Adds pattern-matching-related methods to [SalesInvoiceItem].
extension SalesInvoiceItemPatterns on SalesInvoiceItem {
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

@optionalTypeArgs TResult maybeMap<TResult extends Object?>(TResult Function( _SalesInvoiceItem value)?  $default,{required TResult orElse(),}){
final _that = this;
switch (_that) {
case _SalesInvoiceItem() when $default != null:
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

@optionalTypeArgs TResult map<TResult extends Object?>(TResult Function( _SalesInvoiceItem value)  $default,){
final _that = this;
switch (_that) {
case _SalesInvoiceItem():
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

@optionalTypeArgs TResult? mapOrNull<TResult extends Object?>(TResult? Function( _SalesInvoiceItem value)?  $default,){
final _that = this;
switch (_that) {
case _SalesInvoiceItem() when $default != null:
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

@optionalTypeArgs TResult maybeWhen<TResult extends Object?>(TResult Function( String id,  num quantity,  num price, @JsonKey(name: 'discount_percent', includeIfNull: false)  num? discountPercent, @JsonKey(name: 'discount_amount', includeIfNull: false)  num? discountAmount, @JsonKey(name: 'tax_id', includeIfNull: false)  String? taxId, @JsonKey(name: 'tax_rate')  num taxRate, @JsonKey(name: 'is_tax_inclusive')  bool isTaxInclusive, @JsonKey(name: 'line_subtotal')  num lineSubtotal, @JsonKey(name: 'line_tax')  num lineTax, @JsonKey(name: 'line_total')  num lineTotal,  String? description, @JsonKey(includeIfNull: false)  String? note,  SalesInvoiceItemProduct? product, @JsonKey(name: 'discount_formula', includeIfNull: false)  String? discountFormula, @JsonKey(name: 'manual_discount_formula', includeIfNull: false)  String? manualDiscountFormula, @JsonKey(includeIfNull: false)  List<SalesInvoicePromotion>? promotions, @JsonKey(name: 'initial_discount_formula', includeIfNull: false)  String? initialDiscountFormula, @JsonKey(name: 'initial_discount_source', includeIfNull: false, unknownEnumValue: JsonKey.nullForUndefinedEnumValue)  POSInitialDiscountSource? initialDiscountSource, @JsonKey(name: 'initial_discount_label', includeIfNull: false)  String? initialDiscountLabel, @JsonKey(name: 'excludes_header_discount', includeIfNull: false)  bool? excludesHeaderDiscount, @JsonKey(name: 'serial_numbers', includeIfNull: false)  List<POSSerialAssignment>? serialNumbers, @JsonKey(name: 'parent_item_id', includeIfNull: false)  String? parentItemId, @JsonKey(name: 'line_order', includeIfNull: false)  int? lineOrder, @JsonKey(name: 'addon_ticket_mode', includeIfNull: false, unknownEnumValue: AddonTicketMode.menu)  AddonTicketMode? addonTicketMode, @JsonKey(name: 'menu_choices', includeIfNull: false)  List<MenuChoice>? menuChoices, @JsonKey(name: 'unit_id', includeIfNull: false)  String? unitId, @JsonKey(name: 'unit_factor', includeIfNull: false)  num? unitFactor, @JsonKey(includeIfNull: false)  ProductUnit? unit, @JsonKey(includeIfNull: false)  NamedRef? sales)?  $default,{required TResult orElse(),}) {final _that = this;
switch (_that) {
case _SalesInvoiceItem() when $default != null:
return $default(_that.id,_that.quantity,_that.price,_that.discountPercent,_that.discountAmount,_that.taxId,_that.taxRate,_that.isTaxInclusive,_that.lineSubtotal,_that.lineTax,_that.lineTotal,_that.description,_that.note,_that.product,_that.discountFormula,_that.manualDiscountFormula,_that.promotions,_that.initialDiscountFormula,_that.initialDiscountSource,_that.initialDiscountLabel,_that.excludesHeaderDiscount,_that.serialNumbers,_that.parentItemId,_that.lineOrder,_that.addonTicketMode,_that.menuChoices,_that.unitId,_that.unitFactor,_that.unit,_that.sales);case _:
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

@optionalTypeArgs TResult when<TResult extends Object?>(TResult Function( String id,  num quantity,  num price, @JsonKey(name: 'discount_percent', includeIfNull: false)  num? discountPercent, @JsonKey(name: 'discount_amount', includeIfNull: false)  num? discountAmount, @JsonKey(name: 'tax_id', includeIfNull: false)  String? taxId, @JsonKey(name: 'tax_rate')  num taxRate, @JsonKey(name: 'is_tax_inclusive')  bool isTaxInclusive, @JsonKey(name: 'line_subtotal')  num lineSubtotal, @JsonKey(name: 'line_tax')  num lineTax, @JsonKey(name: 'line_total')  num lineTotal,  String? description, @JsonKey(includeIfNull: false)  String? note,  SalesInvoiceItemProduct? product, @JsonKey(name: 'discount_formula', includeIfNull: false)  String? discountFormula, @JsonKey(name: 'manual_discount_formula', includeIfNull: false)  String? manualDiscountFormula, @JsonKey(includeIfNull: false)  List<SalesInvoicePromotion>? promotions, @JsonKey(name: 'initial_discount_formula', includeIfNull: false)  String? initialDiscountFormula, @JsonKey(name: 'initial_discount_source', includeIfNull: false, unknownEnumValue: JsonKey.nullForUndefinedEnumValue)  POSInitialDiscountSource? initialDiscountSource, @JsonKey(name: 'initial_discount_label', includeIfNull: false)  String? initialDiscountLabel, @JsonKey(name: 'excludes_header_discount', includeIfNull: false)  bool? excludesHeaderDiscount, @JsonKey(name: 'serial_numbers', includeIfNull: false)  List<POSSerialAssignment>? serialNumbers, @JsonKey(name: 'parent_item_id', includeIfNull: false)  String? parentItemId, @JsonKey(name: 'line_order', includeIfNull: false)  int? lineOrder, @JsonKey(name: 'addon_ticket_mode', includeIfNull: false, unknownEnumValue: AddonTicketMode.menu)  AddonTicketMode? addonTicketMode, @JsonKey(name: 'menu_choices', includeIfNull: false)  List<MenuChoice>? menuChoices, @JsonKey(name: 'unit_id', includeIfNull: false)  String? unitId, @JsonKey(name: 'unit_factor', includeIfNull: false)  num? unitFactor, @JsonKey(includeIfNull: false)  ProductUnit? unit, @JsonKey(includeIfNull: false)  NamedRef? sales)  $default,) {final _that = this;
switch (_that) {
case _SalesInvoiceItem():
return $default(_that.id,_that.quantity,_that.price,_that.discountPercent,_that.discountAmount,_that.taxId,_that.taxRate,_that.isTaxInclusive,_that.lineSubtotal,_that.lineTax,_that.lineTotal,_that.description,_that.note,_that.product,_that.discountFormula,_that.manualDiscountFormula,_that.promotions,_that.initialDiscountFormula,_that.initialDiscountSource,_that.initialDiscountLabel,_that.excludesHeaderDiscount,_that.serialNumbers,_that.parentItemId,_that.lineOrder,_that.addonTicketMode,_that.menuChoices,_that.unitId,_that.unitFactor,_that.unit,_that.sales);case _:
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

@optionalTypeArgs TResult? whenOrNull<TResult extends Object?>(TResult? Function( String id,  num quantity,  num price, @JsonKey(name: 'discount_percent', includeIfNull: false)  num? discountPercent, @JsonKey(name: 'discount_amount', includeIfNull: false)  num? discountAmount, @JsonKey(name: 'tax_id', includeIfNull: false)  String? taxId, @JsonKey(name: 'tax_rate')  num taxRate, @JsonKey(name: 'is_tax_inclusive')  bool isTaxInclusive, @JsonKey(name: 'line_subtotal')  num lineSubtotal, @JsonKey(name: 'line_tax')  num lineTax, @JsonKey(name: 'line_total')  num lineTotal,  String? description, @JsonKey(includeIfNull: false)  String? note,  SalesInvoiceItemProduct? product, @JsonKey(name: 'discount_formula', includeIfNull: false)  String? discountFormula, @JsonKey(name: 'manual_discount_formula', includeIfNull: false)  String? manualDiscountFormula, @JsonKey(includeIfNull: false)  List<SalesInvoicePromotion>? promotions, @JsonKey(name: 'initial_discount_formula', includeIfNull: false)  String? initialDiscountFormula, @JsonKey(name: 'initial_discount_source', includeIfNull: false, unknownEnumValue: JsonKey.nullForUndefinedEnumValue)  POSInitialDiscountSource? initialDiscountSource, @JsonKey(name: 'initial_discount_label', includeIfNull: false)  String? initialDiscountLabel, @JsonKey(name: 'excludes_header_discount', includeIfNull: false)  bool? excludesHeaderDiscount, @JsonKey(name: 'serial_numbers', includeIfNull: false)  List<POSSerialAssignment>? serialNumbers, @JsonKey(name: 'parent_item_id', includeIfNull: false)  String? parentItemId, @JsonKey(name: 'line_order', includeIfNull: false)  int? lineOrder, @JsonKey(name: 'addon_ticket_mode', includeIfNull: false, unknownEnumValue: AddonTicketMode.menu)  AddonTicketMode? addonTicketMode, @JsonKey(name: 'menu_choices', includeIfNull: false)  List<MenuChoice>? menuChoices, @JsonKey(name: 'unit_id', includeIfNull: false)  String? unitId, @JsonKey(name: 'unit_factor', includeIfNull: false)  num? unitFactor, @JsonKey(includeIfNull: false)  ProductUnit? unit, @JsonKey(includeIfNull: false)  NamedRef? sales)?  $default,) {final _that = this;
switch (_that) {
case _SalesInvoiceItem() when $default != null:
return $default(_that.id,_that.quantity,_that.price,_that.discountPercent,_that.discountAmount,_that.taxId,_that.taxRate,_that.isTaxInclusive,_that.lineSubtotal,_that.lineTax,_that.lineTotal,_that.description,_that.note,_that.product,_that.discountFormula,_that.manualDiscountFormula,_that.promotions,_that.initialDiscountFormula,_that.initialDiscountSource,_that.initialDiscountLabel,_that.excludesHeaderDiscount,_that.serialNumbers,_that.parentItemId,_that.lineOrder,_that.addonTicketMode,_that.menuChoices,_that.unitId,_that.unitFactor,_that.unit,_that.sales);case _:
  return null;

}
}

}

/// @nodoc

@JsonSerializable(explicitToJson: true)
class _SalesInvoiceItem implements SalesInvoiceItem {
  const _SalesInvoiceItem({required this.id, required this.quantity, required this.price, @JsonKey(name: 'discount_percent', includeIfNull: false) this.discountPercent, @JsonKey(name: 'discount_amount', includeIfNull: false) this.discountAmount, @JsonKey(name: 'tax_id', includeIfNull: false) this.taxId, @JsonKey(name: 'tax_rate') this.taxRate = 0, @JsonKey(name: 'is_tax_inclusive') this.isTaxInclusive = false, @JsonKey(name: 'line_subtotal') required this.lineSubtotal, @JsonKey(name: 'line_tax') this.lineTax = 0, @JsonKey(name: 'line_total') required this.lineTotal, this.description, @JsonKey(includeIfNull: false) this.note, this.product, @JsonKey(name: 'discount_formula', includeIfNull: false) this.discountFormula, @JsonKey(name: 'manual_discount_formula', includeIfNull: false) this.manualDiscountFormula, @JsonKey(includeIfNull: false)  List<SalesInvoicePromotion>? promotions, @JsonKey(name: 'initial_discount_formula', includeIfNull: false) this.initialDiscountFormula, @JsonKey(name: 'initial_discount_source', includeIfNull: false, unknownEnumValue: JsonKey.nullForUndefinedEnumValue) this.initialDiscountSource, @JsonKey(name: 'initial_discount_label', includeIfNull: false) this.initialDiscountLabel, @JsonKey(name: 'excludes_header_discount', includeIfNull: false) this.excludesHeaderDiscount, @JsonKey(name: 'serial_numbers', includeIfNull: false)  List<POSSerialAssignment>? serialNumbers, @JsonKey(name: 'parent_item_id', includeIfNull: false) this.parentItemId, @JsonKey(name: 'line_order', includeIfNull: false) this.lineOrder, @JsonKey(name: 'addon_ticket_mode', includeIfNull: false, unknownEnumValue: AddonTicketMode.menu) this.addonTicketMode, @JsonKey(name: 'menu_choices', includeIfNull: false)  List<MenuChoice>? menuChoices, @JsonKey(name: 'unit_id', includeIfNull: false) this.unitId, @JsonKey(name: 'unit_factor', includeIfNull: false) this.unitFactor, @JsonKey(includeIfNull: false) this.unit, @JsonKey(includeIfNull: false) this.sales}): _promotions = promotions,_serialNumbers = serialNumbers,_menuChoices = menuChoices;
  factory _SalesInvoiceItem.fromJson(Map<String, dynamic> json) => _$SalesInvoiceItemFromJson(json);

@override final  String id;
@override final  num quantity;
@override final  num price;
@override@JsonKey(name: 'discount_percent', includeIfNull: false) final  num? discountPercent;
@override@JsonKey(name: 'discount_amount', includeIfNull: false) final  num? discountAmount;
@override@JsonKey(name: 'tax_id', includeIfNull: false) final  String? taxId;
@override@JsonKey(name: 'tax_rate') final  num taxRate;
@override@JsonKey(name: 'is_tax_inclusive') final  bool isTaxInclusive;
@override@JsonKey(name: 'line_subtotal') final  num lineSubtotal;
@override@JsonKey(name: 'line_tax') final  num lineTax;
@override@JsonKey(name: 'line_total') final  num lineTotal;
@override final  String? description;
/// What the cashier typed for the kitchen ("tidak pedas"); `null` on every line that is
/// not a POS line. Left out of the JSON when null, so a queued receipt of an older shape
/// reads back unchanged.
@override@JsonKey(includeIfNull: false) final  String? note;
@override final  SalesInvoiceItemProduct? product;
/// Canonical tiered discount ("10+5", "2+#500"); empty or null follows [discountPercent] /
/// [discountAmount].
@override@JsonKey(name: 'discount_formula', includeIfNull: false) final  String? discountFormula;
/// The starting discount then the cashier's step. The server stores it NULL on a line
/// without promotions; the whole formula is then in [discountFormula].
@override@JsonKey(name: 'manual_discount_formula', includeIfNull: false) final  String? manualDiscountFormula;
/// The promotions on this line, in the order they apply.
 final  List<SalesInvoicePromotion>? _promotions;
/// The promotions on this line, in the order they apply.
@override@JsonKey(includeIfNull: false) List<SalesInvoicePromotion>? get promotions {
  final value = _promotions;
  if (value == null) return null;
  if (_promotions is EqualUnmodifiableListView) return _promotions;
  // ignore: implicit_dynamic_type
  return EqualUnmodifiableListView(value);
}

/// The starting discount the till put on the line (canonical); part of
/// [manualDiscountFormula].
@override@JsonKey(name: 'initial_discount_formula', includeIfNull: false) final  String? initialDiscountFormula;
/// A source this build does not know reads as null rather than failing the whole sale.
@override@JsonKey(name: 'initial_discount_source', includeIfNull: false, unknownEnumValue: JsonKey.nullForUndefinedEnumValue) final  POSInitialDiscountSource? initialDiscountSource;
/// The name the receipt shows for the starting discount (the sales category's, for
/// ADJUSTMENT), as it read at the sale.
@override@JsonKey(name: 'initial_discount_label', includeIfNull: false) final  String? initialDiscountLabel;
/// The line holds a promotion that allows no other discount: the bill discount skipped it.
@override@JsonKey(name: 'excludes_header_discount', includeIfNull: false) final  bool? excludesHeaderDiscount;
/// The serial or batch numbers sold on the line; a bundle line carries those of its
/// components. Absent on a line without numbers, and left out of the JSON then, so a line
/// without numbers and a receipt queued by an older build read and write exactly as before.
 final  List<POSSerialAssignment>? _serialNumbers;
/// The serial or batch numbers sold on the line; a bundle line carries those of its
/// components. Absent on a line without numbers, and left out of the JSON then, so a line
/// without numbers and a receipt queued by an older build read and write exactly as before.
@override@JsonKey(name: 'serial_numbers', includeIfNull: false) List<POSSerialAssignment>? get serialNumbers {
  final value = _serialNumbers;
  if (value == null) return null;
  if (_serialNumbers is EqualUnmodifiableListView) return _serialNumbers;
  // ignore: implicit_dynamic_type
  return EqualUnmodifiableListView(value);
}

/// The menu line this add-on was sold with; null on every other line.
@override@JsonKey(name: 'parent_item_id', includeIfNull: false) final  String? parentItemId;
/// The 1-based place of the line on the invoice; 0 on lines older than the field.
@override@JsonKey(name: 'line_order', includeIfNull: false) final  int? lineOrder;
/// Which kitchen ticket an add-on line prints on; null on every other line.
@override@JsonKey(name: 'addon_ticket_mode', includeIfNull: false, unknownEnumValue: AddonTicketMode.menu) final  AddonTicketMode? addonTicketMode;
/// The text choices of a menu sold at the till.
 final  List<MenuChoice>? _menuChoices;
/// The text choices of a menu sold at the till.
@override@JsonKey(name: 'menu_choices', includeIfNull: false) List<MenuChoice>? get menuChoices {
  final value = _menuChoices;
  if (value == null) return null;
  if (_menuChoices is EqualUnmodifiableListView) return _menuChoices;
  // ignore: implicit_dynamic_type
  return EqualUnmodifiableListView(value);
}

@override@JsonKey(name: 'unit_id', includeIfNull: false) final  String? unitId;
/// How many of the product's own unit one [unitId] held at the sale.
@override@JsonKey(name: 'unit_factor', includeIfNull: false) final  num? unitFactor;
@override@JsonKey(includeIfNull: false) final  ProductUnit? unit;
/// The salesperson the line is booked to (Komisi Sales); null while the add-on is off, and on
/// a receipt queued by an older build.
@override@JsonKey(includeIfNull: false) final  NamedRef? sales;

/// Create a copy of SalesInvoiceItem
/// with the given fields replaced by the non-null parameter values.
@override @JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
_$SalesInvoiceItemCopyWith<_SalesInvoiceItem> get copyWith => __$SalesInvoiceItemCopyWithImpl<_SalesInvoiceItem>(this, _$identity);

@override
Map<String, dynamic> toJson() {
  return _$SalesInvoiceItemToJson(this, );
}

@override
bool operator ==(Object other) {
    return identical(this, other) || (other.runtimeType == runtimeType&&other is _SalesInvoiceItem&&(identical(other.id, id) || other.id == id)&&(identical(other.quantity, quantity) || other.quantity == quantity)&&(identical(other.price, price) || other.price == price)&&(identical(other.discountPercent, discountPercent) || other.discountPercent == discountPercent)&&(identical(other.discountAmount, discountAmount) || other.discountAmount == discountAmount)&&(identical(other.taxId, taxId) || other.taxId == taxId)&&(identical(other.taxRate, taxRate) || other.taxRate == taxRate)&&(identical(other.isTaxInclusive, isTaxInclusive) || other.isTaxInclusive == isTaxInclusive)&&(identical(other.lineSubtotal, lineSubtotal) || other.lineSubtotal == lineSubtotal)&&(identical(other.lineTax, lineTax) || other.lineTax == lineTax)&&(identical(other.lineTotal, lineTotal) || other.lineTotal == lineTotal)&&(identical(other.description, description) || other.description == description)&&(identical(other.note, note) || other.note == note)&&(identical(other.product, product) || other.product == product)&&(identical(other.discountFormula, discountFormula) || other.discountFormula == discountFormula)&&(identical(other.manualDiscountFormula, manualDiscountFormula) || other.manualDiscountFormula == manualDiscountFormula)&&const DeepCollectionEquality().equals(other.promotions, _promotions)&&(identical(other.initialDiscountFormula, initialDiscountFormula) || other.initialDiscountFormula == initialDiscountFormula)&&(identical(other.initialDiscountSource, initialDiscountSource) || other.initialDiscountSource == initialDiscountSource)&&(identical(other.initialDiscountLabel, initialDiscountLabel) || other.initialDiscountLabel == initialDiscountLabel)&&(identical(other.excludesHeaderDiscount, excludesHeaderDiscount) || other.excludesHeaderDiscount == excludesHeaderDiscount)&&const DeepCollectionEquality().equals(other.serialNumbers, _serialNumbers)&&(identical(other.parentItemId, parentItemId) || other.parentItemId == parentItemId)&&(identical(other.lineOrder, lineOrder) || other.lineOrder == lineOrder)&&(identical(other.addonTicketMode, addonTicketMode) || other.addonTicketMode == addonTicketMode)&&const DeepCollectionEquality().equals(other.menuChoices, _menuChoices)&&(identical(other.unitId, unitId) || other.unitId == unitId)&&(identical(other.unitFactor, unitFactor) || other.unitFactor == unitFactor)&&(identical(other.unit, unit) || other.unit == unit)&&(identical(other.sales, sales) || other.sales == sales));
}

@JsonKey(includeFromJson: false, includeToJson: false)
@override
int get hashCode {
    return Object.hashAll([runtimeType,id,quantity,price,discountPercent,discountAmount,taxId,taxRate,isTaxInclusive,lineSubtotal,lineTax,lineTotal,description,note,product,discountFormula,manualDiscountFormula,const DeepCollectionEquality().hash(_promotions),initialDiscountFormula,initialDiscountSource,initialDiscountLabel,excludesHeaderDiscount,const DeepCollectionEquality().hash(_serialNumbers),parentItemId,lineOrder,addonTicketMode,const DeepCollectionEquality().hash(_menuChoices),unitId,unitFactor,unit,sales]);
}

@override
String toString() {
    return 'SalesInvoiceItem(id: $id, quantity: $quantity, price: $price, discountPercent: $discountPercent, discountAmount: $discountAmount, taxId: $taxId, taxRate: $taxRate, isTaxInclusive: $isTaxInclusive, lineSubtotal: $lineSubtotal, lineTax: $lineTax, lineTotal: $lineTotal, description: $description, note: $note, product: $product, discountFormula: $discountFormula, manualDiscountFormula: $manualDiscountFormula, promotions: $promotions, initialDiscountFormula: $initialDiscountFormula, initialDiscountSource: $initialDiscountSource, initialDiscountLabel: $initialDiscountLabel, excludesHeaderDiscount: $excludesHeaderDiscount, serialNumbers: $serialNumbers, parentItemId: $parentItemId, lineOrder: $lineOrder, addonTicketMode: $addonTicketMode, menuChoices: $menuChoices, unitId: $unitId, unitFactor: $unitFactor, unit: $unit, sales: $sales)';
}


}

/// @nodoc
abstract mixin class _$SalesInvoiceItemCopyWith<$Res> implements $SalesInvoiceItemCopyWith<$Res> {
  factory _$SalesInvoiceItemCopyWith(_SalesInvoiceItem value, $Res Function(_SalesInvoiceItem) _then) = __$SalesInvoiceItemCopyWithImpl;
@override @useResult
$Res call({
 String id, num quantity, num price,@JsonKey(name: 'discount_percent', includeIfNull: false) num? discountPercent,@JsonKey(name: 'discount_amount', includeIfNull: false) num? discountAmount,@JsonKey(name: 'tax_id', includeIfNull: false) String? taxId,@JsonKey(name: 'tax_rate') num taxRate,@JsonKey(name: 'is_tax_inclusive') bool isTaxInclusive,@JsonKey(name: 'line_subtotal') num lineSubtotal,@JsonKey(name: 'line_tax') num lineTax,@JsonKey(name: 'line_total') num lineTotal, String? description,@JsonKey(includeIfNull: false) String? note, SalesInvoiceItemProduct? product,@JsonKey(name: 'discount_formula', includeIfNull: false) String? discountFormula,@JsonKey(name: 'manual_discount_formula', includeIfNull: false) String? manualDiscountFormula,@JsonKey(includeIfNull: false) List<SalesInvoicePromotion>? promotions,@JsonKey(name: 'initial_discount_formula', includeIfNull: false) String? initialDiscountFormula,@JsonKey(name: 'initial_discount_source', includeIfNull: false, unknownEnumValue: JsonKey.nullForUndefinedEnumValue) POSInitialDiscountSource? initialDiscountSource,@JsonKey(name: 'initial_discount_label', includeIfNull: false) String? initialDiscountLabel,@JsonKey(name: 'excludes_header_discount', includeIfNull: false) bool? excludesHeaderDiscount,@JsonKey(name: 'serial_numbers', includeIfNull: false) List<POSSerialAssignment>? serialNumbers,@JsonKey(name: 'parent_item_id', includeIfNull: false) String? parentItemId,@JsonKey(name: 'line_order', includeIfNull: false) int? lineOrder,@JsonKey(name: 'addon_ticket_mode', includeIfNull: false, unknownEnumValue: AddonTicketMode.menu) AddonTicketMode? addonTicketMode,@JsonKey(name: 'menu_choices', includeIfNull: false) List<MenuChoice>? menuChoices,@JsonKey(name: 'unit_id', includeIfNull: false) String? unitId,@JsonKey(name: 'unit_factor', includeIfNull: false) num? unitFactor,@JsonKey(includeIfNull: false) ProductUnit? unit,@JsonKey(includeIfNull: false) NamedRef? sales
});


@override $SalesInvoiceItemProductCopyWith<$Res>? get product;@override $ProductUnitCopyWith<$Res>? get unit;@override $NamedRefCopyWith<$Res>? get sales;

}
/// @nodoc
class __$SalesInvoiceItemCopyWithImpl<$Res>
    implements _$SalesInvoiceItemCopyWith<$Res> {
  __$SalesInvoiceItemCopyWithImpl(this._self, this._then);

  final _SalesInvoiceItem _self;
  final $Res Function(_SalesInvoiceItem) _then;

/// Create a copy of SalesInvoiceItem
/// with the given fields replaced by the non-null parameter values.
@override @pragma('vm:prefer-inline') $Res call({Object? id = null,Object? quantity = null,Object? price = null,Object? discountPercent = freezed,Object? discountAmount = freezed,Object? taxId = freezed,Object? taxRate = null,Object? isTaxInclusive = null,Object? lineSubtotal = null,Object? lineTax = null,Object? lineTotal = null,Object? description = freezed,Object? note = freezed,Object? product = freezed,Object? discountFormula = freezed,Object? manualDiscountFormula = freezed,Object? promotions = freezed,Object? initialDiscountFormula = freezed,Object? initialDiscountSource = freezed,Object? initialDiscountLabel = freezed,Object? excludesHeaderDiscount = freezed,Object? serialNumbers = freezed,Object? parentItemId = freezed,Object? lineOrder = freezed,Object? addonTicketMode = freezed,Object? menuChoices = freezed,Object? unitId = freezed,Object? unitFactor = freezed,Object? unit = freezed,Object? sales = freezed,}) {
  return _then(_SalesInvoiceItem(
id: null == id ? _self.id : id // ignore: cast_nullable_to_non_nullable
as String,quantity: null == quantity ? _self.quantity : quantity // ignore: cast_nullable_to_non_nullable
as num,price: null == price ? _self.price : price // ignore: cast_nullable_to_non_nullable
as num,discountPercent: freezed == discountPercent ? _self.discountPercent : discountPercent // ignore: cast_nullable_to_non_nullable
as num?,discountAmount: freezed == discountAmount ? _self.discountAmount : discountAmount // ignore: cast_nullable_to_non_nullable
as num?,taxId: freezed == taxId ? _self.taxId : taxId // ignore: cast_nullable_to_non_nullable
as String?,taxRate: null == taxRate ? _self.taxRate : taxRate // ignore: cast_nullable_to_non_nullable
as num,isTaxInclusive: null == isTaxInclusive ? _self.isTaxInclusive : isTaxInclusive // ignore: cast_nullable_to_non_nullable
as bool,lineSubtotal: null == lineSubtotal ? _self.lineSubtotal : lineSubtotal // ignore: cast_nullable_to_non_nullable
as num,lineTax: null == lineTax ? _self.lineTax : lineTax // ignore: cast_nullable_to_non_nullable
as num,lineTotal: null == lineTotal ? _self.lineTotal : lineTotal // ignore: cast_nullable_to_non_nullable
as num,description: freezed == description ? _self.description : description // ignore: cast_nullable_to_non_nullable
as String?,note: freezed == note ? _self.note : note // ignore: cast_nullable_to_non_nullable
as String?,product: freezed == product ? _self.product : product // ignore: cast_nullable_to_non_nullable
as SalesInvoiceItemProduct?,discountFormula: freezed == discountFormula ? _self.discountFormula : discountFormula // ignore: cast_nullable_to_non_nullable
as String?,manualDiscountFormula: freezed == manualDiscountFormula ? _self.manualDiscountFormula : manualDiscountFormula // ignore: cast_nullable_to_non_nullable
as String?,promotions: freezed == promotions ? _self._promotions : promotions // ignore: cast_nullable_to_non_nullable
as List<SalesInvoicePromotion>?,initialDiscountFormula: freezed == initialDiscountFormula ? _self.initialDiscountFormula : initialDiscountFormula // ignore: cast_nullable_to_non_nullable
as String?,initialDiscountSource: freezed == initialDiscountSource ? _self.initialDiscountSource : initialDiscountSource // ignore: cast_nullable_to_non_nullable
as POSInitialDiscountSource?,initialDiscountLabel: freezed == initialDiscountLabel ? _self.initialDiscountLabel : initialDiscountLabel // ignore: cast_nullable_to_non_nullable
as String?,excludesHeaderDiscount: freezed == excludesHeaderDiscount ? _self.excludesHeaderDiscount : excludesHeaderDiscount // ignore: cast_nullable_to_non_nullable
as bool?,serialNumbers: freezed == serialNumbers ? _self._serialNumbers : serialNumbers // ignore: cast_nullable_to_non_nullable
as List<POSSerialAssignment>?,parentItemId: freezed == parentItemId ? _self.parentItemId : parentItemId // ignore: cast_nullable_to_non_nullable
as String?,lineOrder: freezed == lineOrder ? _self.lineOrder : lineOrder // ignore: cast_nullable_to_non_nullable
as int?,addonTicketMode: freezed == addonTicketMode ? _self.addonTicketMode : addonTicketMode // ignore: cast_nullable_to_non_nullable
as AddonTicketMode?,menuChoices: freezed == menuChoices ? _self._menuChoices : menuChoices // ignore: cast_nullable_to_non_nullable
as List<MenuChoice>?,unitId: freezed == unitId ? _self.unitId : unitId // ignore: cast_nullable_to_non_nullable
as String?,unitFactor: freezed == unitFactor ? _self.unitFactor : unitFactor // ignore: cast_nullable_to_non_nullable
as num?,unit: freezed == unit ? _self.unit : unit // ignore: cast_nullable_to_non_nullable
as ProductUnit?,sales: freezed == sales ? _self.sales : sales // ignore: cast_nullable_to_non_nullable
as NamedRef?,
  ));
}

/// Create a copy of SalesInvoiceItem
/// with the given fields replaced by the non-null parameter values.
@override
@pragma('vm:prefer-inline')
$SalesInvoiceItemProductCopyWith<$Res>? get product {
    if (_self.product == null) {
    return null;
  }

  return $SalesInvoiceItemProductCopyWith<$Res>(_self.product!, (value) {
    return _then(_self.copyWith(product: value));
  });
}/// Create a copy of SalesInvoiceItem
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
}/// Create a copy of SalesInvoiceItem
/// with the given fields replaced by the non-null parameter values.
@override
@pragma('vm:prefer-inline')
$NamedRefCopyWith<$Res>? get sales {
    if (_self.sales == null) {
    return null;
  }

  return $NamedRefCopyWith<$Res>(_self.sales!, (value) {
    return _then(_self.copyWith(sales: value));
  });
}
}


/// @nodoc
mixin _$SalesInvoice {

 List<SalesInvoiceItem> get items;/// What the transaction promotions took off; part of the sale's `discount_amount`. Null on a
/// sale from before promotions, and left out of the JSON then.
@JsonKey(name: 'promotion_discount_amount', includeIfNull: false) num? get promotionDiscountAmount;/// The transaction promotions (the ones on no line), in their order.
@JsonKey(includeIfNull: false) List<SalesInvoicePromotion>? get promotions;/// The salesperson of the whole bill; null while Komisi Sales is off.
@JsonKey(includeIfNull: false) NamedRef? get sales;/// Null when the endpoint did not load it.
@JsonKey(includeIfNull: false) NamedRef? get customer;
/// Create a copy of SalesInvoice
/// with the given fields replaced by the non-null parameter values.
@JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
$SalesInvoiceCopyWith<SalesInvoice> get copyWith => _$SalesInvoiceCopyWithImpl<SalesInvoice>(this as SalesInvoice, _$identity);

  /// Serializes this SalesInvoice to a JSON map.
  Map<String, dynamic> toJson();


@override
bool operator ==(Object other) {
  final _this = this as SalesInvoice;
  return identical(this, other) || (other.runtimeType == runtimeType&&other is SalesInvoice&&const DeepCollectionEquality().equals(other.items, _this.items)&&(identical(other.promotionDiscountAmount, _this.promotionDiscountAmount) || other.promotionDiscountAmount == _this.promotionDiscountAmount)&&const DeepCollectionEquality().equals(other.promotions, _this.promotions)&&(identical(other.sales, _this.sales) || other.sales == _this.sales)&&(identical(other.customer, _this.customer) || other.customer == _this.customer));
}

@JsonKey(includeFromJson: false, includeToJson: false)
@override
int get hashCode {
  final _this = this as SalesInvoice;
  return Object.hash(runtimeType,const DeepCollectionEquality().hash(_this.items),_this.promotionDiscountAmount,const DeepCollectionEquality().hash(_this.promotions),_this.sales,_this.customer);
}

@override
String toString() {
  final _this = this as SalesInvoice;
  return 'SalesInvoice(items: ${_this.items}, promotionDiscountAmount: ${_this.promotionDiscountAmount}, promotions: ${_this.promotions}, sales: ${_this.sales}, customer: ${_this.customer})';
}


}

/// @nodoc
abstract mixin class $SalesInvoiceCopyWith<$Res>  {
  factory $SalesInvoiceCopyWith(SalesInvoice value, $Res Function(SalesInvoice) _then) = _$SalesInvoiceCopyWithImpl;
@useResult
$Res call({
 List<SalesInvoiceItem> items,@JsonKey(name: 'promotion_discount_amount', includeIfNull: false) num? promotionDiscountAmount,@JsonKey(includeIfNull: false) List<SalesInvoicePromotion>? promotions,@JsonKey(includeIfNull: false) NamedRef? sales,@JsonKey(includeIfNull: false) NamedRef? customer
});


$NamedRefCopyWith<$Res>? get sales;$NamedRefCopyWith<$Res>? get customer;

}
/// @nodoc
class _$SalesInvoiceCopyWithImpl<$Res>
    implements $SalesInvoiceCopyWith<$Res> {
  _$SalesInvoiceCopyWithImpl(this._self, this._then);

  final SalesInvoice _self;
  final $Res Function(SalesInvoice) _then;

/// Create a copy of SalesInvoice
/// with the given fields replaced by the non-null parameter values.
@pragma('vm:prefer-inline') @override $Res call({Object? items = null,Object? promotionDiscountAmount = freezed,Object? promotions = freezed,Object? sales = freezed,Object? customer = freezed,}) {
  return _then(SalesInvoice(
items: null == items ? _self.items : items // ignore: cast_nullable_to_non_nullable
as List<SalesInvoiceItem>,promotionDiscountAmount: freezed == promotionDiscountAmount ? _self.promotionDiscountAmount : promotionDiscountAmount // ignore: cast_nullable_to_non_nullable
as num?,promotions: freezed == promotions ? _self.promotions : promotions // ignore: cast_nullable_to_non_nullable
as List<SalesInvoicePromotion>?,sales: freezed == sales ? _self.sales : sales // ignore: cast_nullable_to_non_nullable
as NamedRef?,customer: freezed == customer ? _self.customer : customer // ignore: cast_nullable_to_non_nullable
as NamedRef?,
  ));
}
/// Create a copy of SalesInvoice
/// with the given fields replaced by the non-null parameter values.
@override
@pragma('vm:prefer-inline')
$NamedRefCopyWith<$Res>? get sales {
    if (_self.sales == null) {
    return null;
  }

  return $NamedRefCopyWith<$Res>(_self.sales!, (value) {
    return _then(_self.copyWith(sales: value));
  });
}/// Create a copy of SalesInvoice
/// with the given fields replaced by the non-null parameter values.
@override
@pragma('vm:prefer-inline')
$NamedRefCopyWith<$Res>? get customer {
    if (_self.customer == null) {
    return null;
  }

  return $NamedRefCopyWith<$Res>(_self.customer!, (value) {
    return _then(_self.copyWith(customer: value));
  });
}
}


/// Adds pattern-matching-related methods to [SalesInvoice].
extension SalesInvoicePatterns on SalesInvoice {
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

@optionalTypeArgs TResult maybeMap<TResult extends Object?>(TResult Function( _SalesInvoice value)?  $default,{required TResult orElse(),}){
final _that = this;
switch (_that) {
case _SalesInvoice() when $default != null:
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

@optionalTypeArgs TResult map<TResult extends Object?>(TResult Function( _SalesInvoice value)  $default,){
final _that = this;
switch (_that) {
case _SalesInvoice():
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

@optionalTypeArgs TResult? mapOrNull<TResult extends Object?>(TResult? Function( _SalesInvoice value)?  $default,){
final _that = this;
switch (_that) {
case _SalesInvoice() when $default != null:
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

@optionalTypeArgs TResult maybeWhen<TResult extends Object?>(TResult Function( List<SalesInvoiceItem> items, @JsonKey(name: 'promotion_discount_amount', includeIfNull: false)  num? promotionDiscountAmount, @JsonKey(includeIfNull: false)  List<SalesInvoicePromotion>? promotions, @JsonKey(includeIfNull: false)  NamedRef? sales, @JsonKey(includeIfNull: false)  NamedRef? customer)?  $default,{required TResult orElse(),}) {final _that = this;
switch (_that) {
case _SalesInvoice() when $default != null:
return $default(_that.items,_that.promotionDiscountAmount,_that.promotions,_that.sales,_that.customer);case _:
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

@optionalTypeArgs TResult when<TResult extends Object?>(TResult Function( List<SalesInvoiceItem> items, @JsonKey(name: 'promotion_discount_amount', includeIfNull: false)  num? promotionDiscountAmount, @JsonKey(includeIfNull: false)  List<SalesInvoicePromotion>? promotions, @JsonKey(includeIfNull: false)  NamedRef? sales, @JsonKey(includeIfNull: false)  NamedRef? customer)  $default,) {final _that = this;
switch (_that) {
case _SalesInvoice():
return $default(_that.items,_that.promotionDiscountAmount,_that.promotions,_that.sales,_that.customer);case _:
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

@optionalTypeArgs TResult? whenOrNull<TResult extends Object?>(TResult? Function( List<SalesInvoiceItem> items, @JsonKey(name: 'promotion_discount_amount', includeIfNull: false)  num? promotionDiscountAmount, @JsonKey(includeIfNull: false)  List<SalesInvoicePromotion>? promotions, @JsonKey(includeIfNull: false)  NamedRef? sales, @JsonKey(includeIfNull: false)  NamedRef? customer)?  $default,) {final _that = this;
switch (_that) {
case _SalesInvoice() when $default != null:
return $default(_that.items,_that.promotionDiscountAmount,_that.promotions,_that.sales,_that.customer);case _:
  return null;

}
}

}

/// @nodoc

@JsonSerializable(explicitToJson: true)
class _SalesInvoice implements SalesInvoice {
  const _SalesInvoice({ List<SalesInvoiceItem> items = const <SalesInvoiceItem>[], @JsonKey(name: 'promotion_discount_amount', includeIfNull: false) this.promotionDiscountAmount, @JsonKey(includeIfNull: false)  List<SalesInvoicePromotion>? promotions, @JsonKey(includeIfNull: false) this.sales, @JsonKey(includeIfNull: false) this.customer}): _items = items,_promotions = promotions;
  factory _SalesInvoice.fromJson(Map<String, dynamic> json) => _$SalesInvoiceFromJson(json);

 final  List<SalesInvoiceItem> _items;
@override@JsonKey() List<SalesInvoiceItem> get items {
  if (_items is EqualUnmodifiableListView) return _items;
  // ignore: implicit_dynamic_type
  return EqualUnmodifiableListView(_items);
}

/// What the transaction promotions took off; part of the sale's `discount_amount`. Null on a
/// sale from before promotions, and left out of the JSON then.
@override@JsonKey(name: 'promotion_discount_amount', includeIfNull: false) final  num? promotionDiscountAmount;
/// The transaction promotions (the ones on no line), in their order.
 final  List<SalesInvoicePromotion>? _promotions;
/// The transaction promotions (the ones on no line), in their order.
@override@JsonKey(includeIfNull: false) List<SalesInvoicePromotion>? get promotions {
  final value = _promotions;
  if (value == null) return null;
  if (_promotions is EqualUnmodifiableListView) return _promotions;
  // ignore: implicit_dynamic_type
  return EqualUnmodifiableListView(value);
}

/// The salesperson of the whole bill; null while Komisi Sales is off.
@override@JsonKey(includeIfNull: false) final  NamedRef? sales;
/// Null when the endpoint did not load it.
@override@JsonKey(includeIfNull: false) final  NamedRef? customer;

/// Create a copy of SalesInvoice
/// with the given fields replaced by the non-null parameter values.
@override @JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
_$SalesInvoiceCopyWith<_SalesInvoice> get copyWith => __$SalesInvoiceCopyWithImpl<_SalesInvoice>(this, _$identity);

@override
Map<String, dynamic> toJson() {
  return _$SalesInvoiceToJson(this, );
}

@override
bool operator ==(Object other) {
    return identical(this, other) || (other.runtimeType == runtimeType&&other is _SalesInvoice&&const DeepCollectionEquality().equals(other.items, _items)&&(identical(other.promotionDiscountAmount, promotionDiscountAmount) || other.promotionDiscountAmount == promotionDiscountAmount)&&const DeepCollectionEquality().equals(other.promotions, _promotions)&&(identical(other.sales, sales) || other.sales == sales)&&(identical(other.customer, customer) || other.customer == customer));
}

@JsonKey(includeFromJson: false, includeToJson: false)
@override
int get hashCode {
    return Object.hash(runtimeType,const DeepCollectionEquality().hash(_items),promotionDiscountAmount,const DeepCollectionEquality().hash(_promotions),sales,customer);
}

@override
String toString() {
    return 'SalesInvoice(items: $items, promotionDiscountAmount: $promotionDiscountAmount, promotions: $promotions, sales: $sales, customer: $customer)';
}


}

/// @nodoc
abstract mixin class _$SalesInvoiceCopyWith<$Res> implements $SalesInvoiceCopyWith<$Res> {
  factory _$SalesInvoiceCopyWith(_SalesInvoice value, $Res Function(_SalesInvoice) _then) = __$SalesInvoiceCopyWithImpl;
@override @useResult
$Res call({
 List<SalesInvoiceItem> items,@JsonKey(name: 'promotion_discount_amount', includeIfNull: false) num? promotionDiscountAmount,@JsonKey(includeIfNull: false) List<SalesInvoicePromotion>? promotions,@JsonKey(includeIfNull: false) NamedRef? sales,@JsonKey(includeIfNull: false) NamedRef? customer
});


@override $NamedRefCopyWith<$Res>? get sales;@override $NamedRefCopyWith<$Res>? get customer;

}
/// @nodoc
class __$SalesInvoiceCopyWithImpl<$Res>
    implements _$SalesInvoiceCopyWith<$Res> {
  __$SalesInvoiceCopyWithImpl(this._self, this._then);

  final _SalesInvoice _self;
  final $Res Function(_SalesInvoice) _then;

/// Create a copy of SalesInvoice
/// with the given fields replaced by the non-null parameter values.
@override @pragma('vm:prefer-inline') $Res call({Object? items = null,Object? promotionDiscountAmount = freezed,Object? promotions = freezed,Object? sales = freezed,Object? customer = freezed,}) {
  return _then(_SalesInvoice(
items: null == items ? _self._items : items // ignore: cast_nullable_to_non_nullable
as List<SalesInvoiceItem>,promotionDiscountAmount: freezed == promotionDiscountAmount ? _self.promotionDiscountAmount : promotionDiscountAmount // ignore: cast_nullable_to_non_nullable
as num?,promotions: freezed == promotions ? _self._promotions : promotions // ignore: cast_nullable_to_non_nullable
as List<SalesInvoicePromotion>?,sales: freezed == sales ? _self.sales : sales // ignore: cast_nullable_to_non_nullable
as NamedRef?,customer: freezed == customer ? _self.customer : customer // ignore: cast_nullable_to_non_nullable
as NamedRef?,
  ));
}

/// Create a copy of SalesInvoice
/// with the given fields replaced by the non-null parameter values.
@override
@pragma('vm:prefer-inline')
$NamedRefCopyWith<$Res>? get sales {
    if (_self.sales == null) {
    return null;
  }

  return $NamedRefCopyWith<$Res>(_self.sales!, (value) {
    return _then(_self.copyWith(sales: value));
  });
}/// Create a copy of SalesInvoice
/// with the given fields replaced by the non-null parameter values.
@override
@pragma('vm:prefer-inline')
$NamedRefCopyWith<$Res>? get customer {
    if (_self.customer == null) {
    return null;
  }

  return $NamedRefCopyWith<$Res>(_self.customer!, (value) {
    return _then(_self.copyWith(customer: value));
  });
}
}


/// @nodoc
mixin _$POSSale {

 String get id; String get number;@JsonKey(name: 'shift_id') String get shiftId;@JsonKey(name: 'outlet_id') String get outletId;@JsonKey(name: 'cashier_id') String get cashierId;@JsonKey(name: 'transaction_date') String get transactionDate; num get subtotal;@JsonKey(name: 'discount_amount') num get discountAmount;/// The percentage the whole-bill discount was, 0 when it was a flat amount (or the row
/// predates the option). [discountAmount] is what it came to.
@JsonKey(name: 'discount_percent') num get discountPercent;@JsonKey(name: 'tax_amount') num get taxAmount;@JsonKey(name: 'grand_total') num get grandTotal;@JsonKey(name: 'tendered_amount') num get tenderedAmount;@JsonKey(name: 'change_amount') num get changeAmount;/// A status this build does not know reads as `null`, like `ProductType`: a newer API
/// must not take the transaction list down over one row.
@JsonKey(unknownEnumValue: JsonKey.nullForUndefinedEnumValue) POSSaleStatus? get status;@JsonKey(name: 'created_at') String get createdAt;/// Shared transaction identity with web analytics; absent in older cached rows.
@JsonKey(name: 'invoice_id') String? get invoiceId;@JsonKey(name: 'client_ref') String? get clientRef;@JsonKey(name: 'paid_at') String? get paidAt; String? get notes;@JsonKey(name: 'table_number') String? get tableNumber;@JsonKey(name: 'queue_number') String? get queueNumber; List<POSSalePayment>? get payments; SalesInvoice? get invoice; NamedRef? get cashier;/// The numbers the server dropped from this sale (a queued sale, or the add-on switched
/// off). Null when none were.
@JsonKey(name: 'serial_warnings', includeIfNull: false) List<POSSerialWarning>? get serialWarnings;/// The activity item the sale was paid for. Only the single-sale endpoint answers it.
@JsonKey(name: 'activity_item', includeIfNull: false) POSSaleActivityItem? get activityItem;/// Why the server took the sale without linking it to its activity item (an error key).
/// Null when there was no link to make, or it was made.
@JsonKey(name: 'activity_link_warning', includeIfNull: false) String? get activityLinkWarning;@JsonKey(name: 'branch_id', includeIfNull: false) String? get branchId;/// Null on the system channel, and when the endpoint did not load it.
@JsonKey(name: 'sales_channel', includeIfNull: false) NamedRef? get salesChannel;
/// Create a copy of POSSale
/// with the given fields replaced by the non-null parameter values.
@JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
$POSSaleCopyWith<POSSale> get copyWith => _$POSSaleCopyWithImpl<POSSale>(this as POSSale, _$identity);

  /// Serializes this POSSale to a JSON map.
  Map<String, dynamic> toJson();


@override
bool operator ==(Object other) {
  final _this = this as POSSale;
  return identical(this, other) || (other.runtimeType == runtimeType&&other is POSSale&&(identical(other.id, _this.id) || other.id == _this.id)&&(identical(other.number, _this.number) || other.number == _this.number)&&(identical(other.shiftId, _this.shiftId) || other.shiftId == _this.shiftId)&&(identical(other.outletId, _this.outletId) || other.outletId == _this.outletId)&&(identical(other.cashierId, _this.cashierId) || other.cashierId == _this.cashierId)&&(identical(other.transactionDate, _this.transactionDate) || other.transactionDate == _this.transactionDate)&&(identical(other.subtotal, _this.subtotal) || other.subtotal == _this.subtotal)&&(identical(other.discountAmount, _this.discountAmount) || other.discountAmount == _this.discountAmount)&&(identical(other.discountPercent, _this.discountPercent) || other.discountPercent == _this.discountPercent)&&(identical(other.taxAmount, _this.taxAmount) || other.taxAmount == _this.taxAmount)&&(identical(other.grandTotal, _this.grandTotal) || other.grandTotal == _this.grandTotal)&&(identical(other.tenderedAmount, _this.tenderedAmount) || other.tenderedAmount == _this.tenderedAmount)&&(identical(other.changeAmount, _this.changeAmount) || other.changeAmount == _this.changeAmount)&&(identical(other.status, _this.status) || other.status == _this.status)&&(identical(other.createdAt, _this.createdAt) || other.createdAt == _this.createdAt)&&(identical(other.invoiceId, _this.invoiceId) || other.invoiceId == _this.invoiceId)&&(identical(other.clientRef, _this.clientRef) || other.clientRef == _this.clientRef)&&(identical(other.paidAt, _this.paidAt) || other.paidAt == _this.paidAt)&&(identical(other.notes, _this.notes) || other.notes == _this.notes)&&(identical(other.tableNumber, _this.tableNumber) || other.tableNumber == _this.tableNumber)&&(identical(other.queueNumber, _this.queueNumber) || other.queueNumber == _this.queueNumber)&&const DeepCollectionEquality().equals(other.payments, _this.payments)&&(identical(other.invoice, _this.invoice) || other.invoice == _this.invoice)&&(identical(other.cashier, _this.cashier) || other.cashier == _this.cashier)&&const DeepCollectionEquality().equals(other.serialWarnings, _this.serialWarnings)&&(identical(other.activityItem, _this.activityItem) || other.activityItem == _this.activityItem)&&(identical(other.activityLinkWarning, _this.activityLinkWarning) || other.activityLinkWarning == _this.activityLinkWarning)&&(identical(other.branchId, _this.branchId) || other.branchId == _this.branchId)&&(identical(other.salesChannel, _this.salesChannel) || other.salesChannel == _this.salesChannel));
}

@JsonKey(includeFromJson: false, includeToJson: false)
@override
int get hashCode {
  final _this = this as POSSale;
  return Object.hashAll([runtimeType,_this.id,_this.number,_this.shiftId,_this.outletId,_this.cashierId,_this.transactionDate,_this.subtotal,_this.discountAmount,_this.discountPercent,_this.taxAmount,_this.grandTotal,_this.tenderedAmount,_this.changeAmount,_this.status,_this.createdAt,_this.invoiceId,_this.clientRef,_this.paidAt,_this.notes,_this.tableNumber,_this.queueNumber,const DeepCollectionEquality().hash(_this.payments),_this.invoice,_this.cashier,const DeepCollectionEquality().hash(_this.serialWarnings),_this.activityItem,_this.activityLinkWarning,_this.branchId,_this.salesChannel]);
}

@override
String toString() {
  final _this = this as POSSale;
  return 'POSSale(id: ${_this.id}, number: ${_this.number}, shiftId: ${_this.shiftId}, outletId: ${_this.outletId}, cashierId: ${_this.cashierId}, transactionDate: ${_this.transactionDate}, subtotal: ${_this.subtotal}, discountAmount: ${_this.discountAmount}, discountPercent: ${_this.discountPercent}, taxAmount: ${_this.taxAmount}, grandTotal: ${_this.grandTotal}, tenderedAmount: ${_this.tenderedAmount}, changeAmount: ${_this.changeAmount}, status: ${_this.status}, createdAt: ${_this.createdAt}, invoiceId: ${_this.invoiceId}, clientRef: ${_this.clientRef}, paidAt: ${_this.paidAt}, notes: ${_this.notes}, tableNumber: ${_this.tableNumber}, queueNumber: ${_this.queueNumber}, payments: ${_this.payments}, invoice: ${_this.invoice}, cashier: ${_this.cashier}, serialWarnings: ${_this.serialWarnings}, activityItem: ${_this.activityItem}, activityLinkWarning: ${_this.activityLinkWarning}, branchId: ${_this.branchId}, salesChannel: ${_this.salesChannel})';
}


}

/// @nodoc
abstract mixin class $POSSaleCopyWith<$Res>  {
  factory $POSSaleCopyWith(POSSale value, $Res Function(POSSale) _then) = _$POSSaleCopyWithImpl;
@useResult
$Res call({
 String id, String number,@JsonKey(name: 'shift_id') String shiftId,@JsonKey(name: 'outlet_id') String outletId,@JsonKey(name: 'cashier_id') String cashierId,@JsonKey(name: 'transaction_date') String transactionDate, num subtotal,@JsonKey(name: 'discount_amount') num discountAmount,@JsonKey(name: 'discount_percent') num discountPercent,@JsonKey(name: 'tax_amount') num taxAmount,@JsonKey(name: 'grand_total') num grandTotal,@JsonKey(name: 'tendered_amount') num tenderedAmount,@JsonKey(name: 'change_amount') num changeAmount,@JsonKey(unknownEnumValue: JsonKey.nullForUndefinedEnumValue) POSSaleStatus? status,@JsonKey(name: 'created_at') String createdAt,@JsonKey(name: 'invoice_id') String? invoiceId,@JsonKey(name: 'client_ref') String? clientRef,@JsonKey(name: 'paid_at') String? paidAt, String? notes,@JsonKey(name: 'table_number') String? tableNumber,@JsonKey(name: 'queue_number') String? queueNumber, List<POSSalePayment>? payments, SalesInvoice? invoice, NamedRef? cashier,@JsonKey(name: 'serial_warnings', includeIfNull: false) List<POSSerialWarning>? serialWarnings,@JsonKey(name: 'activity_item', includeIfNull: false) POSSaleActivityItem? activityItem,@JsonKey(name: 'activity_link_warning', includeIfNull: false) String? activityLinkWarning,@JsonKey(name: 'branch_id', includeIfNull: false) String? branchId,@JsonKey(name: 'sales_channel', includeIfNull: false) NamedRef? salesChannel
});


$SalesInvoiceCopyWith<$Res>? get invoice;$NamedRefCopyWith<$Res>? get cashier;$POSSaleActivityItemCopyWith<$Res>? get activityItem;$NamedRefCopyWith<$Res>? get salesChannel;

}
/// @nodoc
class _$POSSaleCopyWithImpl<$Res>
    implements $POSSaleCopyWith<$Res> {
  _$POSSaleCopyWithImpl(this._self, this._then);

  final POSSale _self;
  final $Res Function(POSSale) _then;

/// Create a copy of POSSale
/// with the given fields replaced by the non-null parameter values.
@pragma('vm:prefer-inline') @override $Res call({Object? id = null,Object? number = null,Object? shiftId = null,Object? outletId = null,Object? cashierId = null,Object? transactionDate = null,Object? subtotal = null,Object? discountAmount = null,Object? discountPercent = null,Object? taxAmount = null,Object? grandTotal = null,Object? tenderedAmount = null,Object? changeAmount = null,Object? status = freezed,Object? createdAt = null,Object? invoiceId = freezed,Object? clientRef = freezed,Object? paidAt = freezed,Object? notes = freezed,Object? tableNumber = freezed,Object? queueNumber = freezed,Object? payments = freezed,Object? invoice = freezed,Object? cashier = freezed,Object? serialWarnings = freezed,Object? activityItem = freezed,Object? activityLinkWarning = freezed,Object? branchId = freezed,Object? salesChannel = freezed,}) {
  return _then(POSSale(
id: null == id ? _self.id : id // ignore: cast_nullable_to_non_nullable
as String,number: null == number ? _self.number : number // ignore: cast_nullable_to_non_nullable
as String,shiftId: null == shiftId ? _self.shiftId : shiftId // ignore: cast_nullable_to_non_nullable
as String,outletId: null == outletId ? _self.outletId : outletId // ignore: cast_nullable_to_non_nullable
as String,cashierId: null == cashierId ? _self.cashierId : cashierId // ignore: cast_nullable_to_non_nullable
as String,transactionDate: null == transactionDate ? _self.transactionDate : transactionDate // ignore: cast_nullable_to_non_nullable
as String,subtotal: null == subtotal ? _self.subtotal : subtotal // ignore: cast_nullable_to_non_nullable
as num,discountAmount: null == discountAmount ? _self.discountAmount : discountAmount // ignore: cast_nullable_to_non_nullable
as num,discountPercent: null == discountPercent ? _self.discountPercent : discountPercent // ignore: cast_nullable_to_non_nullable
as num,taxAmount: null == taxAmount ? _self.taxAmount : taxAmount // ignore: cast_nullable_to_non_nullable
as num,grandTotal: null == grandTotal ? _self.grandTotal : grandTotal // ignore: cast_nullable_to_non_nullable
as num,tenderedAmount: null == tenderedAmount ? _self.tenderedAmount : tenderedAmount // ignore: cast_nullable_to_non_nullable
as num,changeAmount: null == changeAmount ? _self.changeAmount : changeAmount // ignore: cast_nullable_to_non_nullable
as num,status: freezed == status ? _self.status : status // ignore: cast_nullable_to_non_nullable
as POSSaleStatus?,createdAt: null == createdAt ? _self.createdAt : createdAt // ignore: cast_nullable_to_non_nullable
as String,invoiceId: freezed == invoiceId ? _self.invoiceId : invoiceId // ignore: cast_nullable_to_non_nullable
as String?,clientRef: freezed == clientRef ? _self.clientRef : clientRef // ignore: cast_nullable_to_non_nullable
as String?,paidAt: freezed == paidAt ? _self.paidAt : paidAt // ignore: cast_nullable_to_non_nullable
as String?,notes: freezed == notes ? _self.notes : notes // ignore: cast_nullable_to_non_nullable
as String?,tableNumber: freezed == tableNumber ? _self.tableNumber : tableNumber // ignore: cast_nullable_to_non_nullable
as String?,queueNumber: freezed == queueNumber ? _self.queueNumber : queueNumber // ignore: cast_nullable_to_non_nullable
as String?,payments: freezed == payments ? _self.payments : payments // ignore: cast_nullable_to_non_nullable
as List<POSSalePayment>?,invoice: freezed == invoice ? _self.invoice : invoice // ignore: cast_nullable_to_non_nullable
as SalesInvoice?,cashier: freezed == cashier ? _self.cashier : cashier // ignore: cast_nullable_to_non_nullable
as NamedRef?,serialWarnings: freezed == serialWarnings ? _self.serialWarnings : serialWarnings // ignore: cast_nullable_to_non_nullable
as List<POSSerialWarning>?,activityItem: freezed == activityItem ? _self.activityItem : activityItem // ignore: cast_nullable_to_non_nullable
as POSSaleActivityItem?,activityLinkWarning: freezed == activityLinkWarning ? _self.activityLinkWarning : activityLinkWarning // ignore: cast_nullable_to_non_nullable
as String?,branchId: freezed == branchId ? _self.branchId : branchId // ignore: cast_nullable_to_non_nullable
as String?,salesChannel: freezed == salesChannel ? _self.salesChannel : salesChannel // ignore: cast_nullable_to_non_nullable
as NamedRef?,
  ));
}
/// Create a copy of POSSale
/// with the given fields replaced by the non-null parameter values.
@override
@pragma('vm:prefer-inline')
$SalesInvoiceCopyWith<$Res>? get invoice {
    if (_self.invoice == null) {
    return null;
  }

  return $SalesInvoiceCopyWith<$Res>(_self.invoice!, (value) {
    return _then(_self.copyWith(invoice: value));
  });
}/// Create a copy of POSSale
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
}/// Create a copy of POSSale
/// with the given fields replaced by the non-null parameter values.
@override
@pragma('vm:prefer-inline')
$POSSaleActivityItemCopyWith<$Res>? get activityItem {
    if (_self.activityItem == null) {
    return null;
  }

  return $POSSaleActivityItemCopyWith<$Res>(_self.activityItem!, (value) {
    return _then(_self.copyWith(activityItem: value));
  });
}/// Create a copy of POSSale
/// with the given fields replaced by the non-null parameter values.
@override
@pragma('vm:prefer-inline')
$NamedRefCopyWith<$Res>? get salesChannel {
    if (_self.salesChannel == null) {
    return null;
  }

  return $NamedRefCopyWith<$Res>(_self.salesChannel!, (value) {
    return _then(_self.copyWith(salesChannel: value));
  });
}
}


/// Adds pattern-matching-related methods to [POSSale].
extension POSSalePatterns on POSSale {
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

@optionalTypeArgs TResult maybeMap<TResult extends Object?>(TResult Function( _POSSale value)?  $default,{required TResult orElse(),}){
final _that = this;
switch (_that) {
case _POSSale() when $default != null:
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

@optionalTypeArgs TResult map<TResult extends Object?>(TResult Function( _POSSale value)  $default,){
final _that = this;
switch (_that) {
case _POSSale():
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

@optionalTypeArgs TResult? mapOrNull<TResult extends Object?>(TResult? Function( _POSSale value)?  $default,){
final _that = this;
switch (_that) {
case _POSSale() when $default != null:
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

@optionalTypeArgs TResult maybeWhen<TResult extends Object?>(TResult Function( String id,  String number, @JsonKey(name: 'shift_id')  String shiftId, @JsonKey(name: 'outlet_id')  String outletId, @JsonKey(name: 'cashier_id')  String cashierId, @JsonKey(name: 'transaction_date')  String transactionDate,  num subtotal, @JsonKey(name: 'discount_amount')  num discountAmount, @JsonKey(name: 'discount_percent')  num discountPercent, @JsonKey(name: 'tax_amount')  num taxAmount, @JsonKey(name: 'grand_total')  num grandTotal, @JsonKey(name: 'tendered_amount')  num tenderedAmount, @JsonKey(name: 'change_amount')  num changeAmount, @JsonKey(unknownEnumValue: JsonKey.nullForUndefinedEnumValue)  POSSaleStatus? status, @JsonKey(name: 'created_at')  String createdAt, @JsonKey(name: 'invoice_id')  String? invoiceId, @JsonKey(name: 'client_ref')  String? clientRef, @JsonKey(name: 'paid_at')  String? paidAt,  String? notes, @JsonKey(name: 'table_number')  String? tableNumber, @JsonKey(name: 'queue_number')  String? queueNumber,  List<POSSalePayment>? payments,  SalesInvoice? invoice,  NamedRef? cashier, @JsonKey(name: 'serial_warnings', includeIfNull: false)  List<POSSerialWarning>? serialWarnings, @JsonKey(name: 'activity_item', includeIfNull: false)  POSSaleActivityItem? activityItem, @JsonKey(name: 'activity_link_warning', includeIfNull: false)  String? activityLinkWarning, @JsonKey(name: 'branch_id', includeIfNull: false)  String? branchId, @JsonKey(name: 'sales_channel', includeIfNull: false)  NamedRef? salesChannel)?  $default,{required TResult orElse(),}) {final _that = this;
switch (_that) {
case _POSSale() when $default != null:
return $default(_that.id,_that.number,_that.shiftId,_that.outletId,_that.cashierId,_that.transactionDate,_that.subtotal,_that.discountAmount,_that.discountPercent,_that.taxAmount,_that.grandTotal,_that.tenderedAmount,_that.changeAmount,_that.status,_that.createdAt,_that.invoiceId,_that.clientRef,_that.paidAt,_that.notes,_that.tableNumber,_that.queueNumber,_that.payments,_that.invoice,_that.cashier,_that.serialWarnings,_that.activityItem,_that.activityLinkWarning,_that.branchId,_that.salesChannel);case _:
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

@optionalTypeArgs TResult when<TResult extends Object?>(TResult Function( String id,  String number, @JsonKey(name: 'shift_id')  String shiftId, @JsonKey(name: 'outlet_id')  String outletId, @JsonKey(name: 'cashier_id')  String cashierId, @JsonKey(name: 'transaction_date')  String transactionDate,  num subtotal, @JsonKey(name: 'discount_amount')  num discountAmount, @JsonKey(name: 'discount_percent')  num discountPercent, @JsonKey(name: 'tax_amount')  num taxAmount, @JsonKey(name: 'grand_total')  num grandTotal, @JsonKey(name: 'tendered_amount')  num tenderedAmount, @JsonKey(name: 'change_amount')  num changeAmount, @JsonKey(unknownEnumValue: JsonKey.nullForUndefinedEnumValue)  POSSaleStatus? status, @JsonKey(name: 'created_at')  String createdAt, @JsonKey(name: 'invoice_id')  String? invoiceId, @JsonKey(name: 'client_ref')  String? clientRef, @JsonKey(name: 'paid_at')  String? paidAt,  String? notes, @JsonKey(name: 'table_number')  String? tableNumber, @JsonKey(name: 'queue_number')  String? queueNumber,  List<POSSalePayment>? payments,  SalesInvoice? invoice,  NamedRef? cashier, @JsonKey(name: 'serial_warnings', includeIfNull: false)  List<POSSerialWarning>? serialWarnings, @JsonKey(name: 'activity_item', includeIfNull: false)  POSSaleActivityItem? activityItem, @JsonKey(name: 'activity_link_warning', includeIfNull: false)  String? activityLinkWarning, @JsonKey(name: 'branch_id', includeIfNull: false)  String? branchId, @JsonKey(name: 'sales_channel', includeIfNull: false)  NamedRef? salesChannel)  $default,) {final _that = this;
switch (_that) {
case _POSSale():
return $default(_that.id,_that.number,_that.shiftId,_that.outletId,_that.cashierId,_that.transactionDate,_that.subtotal,_that.discountAmount,_that.discountPercent,_that.taxAmount,_that.grandTotal,_that.tenderedAmount,_that.changeAmount,_that.status,_that.createdAt,_that.invoiceId,_that.clientRef,_that.paidAt,_that.notes,_that.tableNumber,_that.queueNumber,_that.payments,_that.invoice,_that.cashier,_that.serialWarnings,_that.activityItem,_that.activityLinkWarning,_that.branchId,_that.salesChannel);case _:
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

@optionalTypeArgs TResult? whenOrNull<TResult extends Object?>(TResult? Function( String id,  String number, @JsonKey(name: 'shift_id')  String shiftId, @JsonKey(name: 'outlet_id')  String outletId, @JsonKey(name: 'cashier_id')  String cashierId, @JsonKey(name: 'transaction_date')  String transactionDate,  num subtotal, @JsonKey(name: 'discount_amount')  num discountAmount, @JsonKey(name: 'discount_percent')  num discountPercent, @JsonKey(name: 'tax_amount')  num taxAmount, @JsonKey(name: 'grand_total')  num grandTotal, @JsonKey(name: 'tendered_amount')  num tenderedAmount, @JsonKey(name: 'change_amount')  num changeAmount, @JsonKey(unknownEnumValue: JsonKey.nullForUndefinedEnumValue)  POSSaleStatus? status, @JsonKey(name: 'created_at')  String createdAt, @JsonKey(name: 'invoice_id')  String? invoiceId, @JsonKey(name: 'client_ref')  String? clientRef, @JsonKey(name: 'paid_at')  String? paidAt,  String? notes, @JsonKey(name: 'table_number')  String? tableNumber, @JsonKey(name: 'queue_number')  String? queueNumber,  List<POSSalePayment>? payments,  SalesInvoice? invoice,  NamedRef? cashier, @JsonKey(name: 'serial_warnings', includeIfNull: false)  List<POSSerialWarning>? serialWarnings, @JsonKey(name: 'activity_item', includeIfNull: false)  POSSaleActivityItem? activityItem, @JsonKey(name: 'activity_link_warning', includeIfNull: false)  String? activityLinkWarning, @JsonKey(name: 'branch_id', includeIfNull: false)  String? branchId, @JsonKey(name: 'sales_channel', includeIfNull: false)  NamedRef? salesChannel)?  $default,) {final _that = this;
switch (_that) {
case _POSSale() when $default != null:
return $default(_that.id,_that.number,_that.shiftId,_that.outletId,_that.cashierId,_that.transactionDate,_that.subtotal,_that.discountAmount,_that.discountPercent,_that.taxAmount,_that.grandTotal,_that.tenderedAmount,_that.changeAmount,_that.status,_that.createdAt,_that.invoiceId,_that.clientRef,_that.paidAt,_that.notes,_that.tableNumber,_that.queueNumber,_that.payments,_that.invoice,_that.cashier,_that.serialWarnings,_that.activityItem,_that.activityLinkWarning,_that.branchId,_that.salesChannel);case _:
  return null;

}
}

}

/// @nodoc
@JsonSerializable()

class _POSSale implements POSSale {
  const _POSSale({required this.id, required this.number, @JsonKey(name: 'shift_id') required this.shiftId, @JsonKey(name: 'outlet_id') required this.outletId, @JsonKey(name: 'cashier_id') required this.cashierId, @JsonKey(name: 'transaction_date') required this.transactionDate, required this.subtotal, @JsonKey(name: 'discount_amount') required this.discountAmount, @JsonKey(name: 'discount_percent') this.discountPercent = 0, @JsonKey(name: 'tax_amount') required this.taxAmount, @JsonKey(name: 'grand_total') required this.grandTotal, @JsonKey(name: 'tendered_amount') required this.tenderedAmount, @JsonKey(name: 'change_amount') required this.changeAmount, @JsonKey(unknownEnumValue: JsonKey.nullForUndefinedEnumValue) this.status, @JsonKey(name: 'created_at') required this.createdAt, @JsonKey(name: 'invoice_id') this.invoiceId, @JsonKey(name: 'client_ref') this.clientRef, @JsonKey(name: 'paid_at') this.paidAt, this.notes, @JsonKey(name: 'table_number') this.tableNumber, @JsonKey(name: 'queue_number') this.queueNumber,  List<POSSalePayment>? payments, this.invoice, this.cashier, @JsonKey(name: 'serial_warnings', includeIfNull: false)  List<POSSerialWarning>? serialWarnings, @JsonKey(name: 'activity_item', includeIfNull: false) this.activityItem, @JsonKey(name: 'activity_link_warning', includeIfNull: false) this.activityLinkWarning, @JsonKey(name: 'branch_id', includeIfNull: false) this.branchId, @JsonKey(name: 'sales_channel', includeIfNull: false) this.salesChannel}): _payments = payments,_serialWarnings = serialWarnings;
  factory _POSSale.fromJson(Map<String, dynamic> json) => _$POSSaleFromJson(json);

@override final  String id;
@override final  String number;
@override@JsonKey(name: 'shift_id') final  String shiftId;
@override@JsonKey(name: 'outlet_id') final  String outletId;
@override@JsonKey(name: 'cashier_id') final  String cashierId;
@override@JsonKey(name: 'transaction_date') final  String transactionDate;
@override final  num subtotal;
@override@JsonKey(name: 'discount_amount') final  num discountAmount;
/// The percentage the whole-bill discount was, 0 when it was a flat amount (or the row
/// predates the option). [discountAmount] is what it came to.
@override@JsonKey(name: 'discount_percent') final  num discountPercent;
@override@JsonKey(name: 'tax_amount') final  num taxAmount;
@override@JsonKey(name: 'grand_total') final  num grandTotal;
@override@JsonKey(name: 'tendered_amount') final  num tenderedAmount;
@override@JsonKey(name: 'change_amount') final  num changeAmount;
/// A status this build does not know reads as `null`, like `ProductType`: a newer API
/// must not take the transaction list down over one row.
@override@JsonKey(unknownEnumValue: JsonKey.nullForUndefinedEnumValue) final  POSSaleStatus? status;
@override@JsonKey(name: 'created_at') final  String createdAt;
/// Shared transaction identity with web analytics; absent in older cached rows.
@override@JsonKey(name: 'invoice_id') final  String? invoiceId;
@override@JsonKey(name: 'client_ref') final  String? clientRef;
@override@JsonKey(name: 'paid_at') final  String? paidAt;
@override final  String? notes;
@override@JsonKey(name: 'table_number') final  String? tableNumber;
@override@JsonKey(name: 'queue_number') final  String? queueNumber;
 final  List<POSSalePayment>? _payments;
@override List<POSSalePayment>? get payments {
  final value = _payments;
  if (value == null) return null;
  if (_payments is EqualUnmodifiableListView) return _payments;
  // ignore: implicit_dynamic_type
  return EqualUnmodifiableListView(value);
}

@override final  SalesInvoice? invoice;
@override final  NamedRef? cashier;
/// The numbers the server dropped from this sale (a queued sale, or the add-on switched
/// off). Null when none were.
 final  List<POSSerialWarning>? _serialWarnings;
/// The numbers the server dropped from this sale (a queued sale, or the add-on switched
/// off). Null when none were.
@override@JsonKey(name: 'serial_warnings', includeIfNull: false) List<POSSerialWarning>? get serialWarnings {
  final value = _serialWarnings;
  if (value == null) return null;
  if (_serialWarnings is EqualUnmodifiableListView) return _serialWarnings;
  // ignore: implicit_dynamic_type
  return EqualUnmodifiableListView(value);
}

/// The activity item the sale was paid for. Only the single-sale endpoint answers it.
@override@JsonKey(name: 'activity_item', includeIfNull: false) final  POSSaleActivityItem? activityItem;
/// Why the server took the sale without linking it to its activity item (an error key).
/// Null when there was no link to make, or it was made.
@override@JsonKey(name: 'activity_link_warning', includeIfNull: false) final  String? activityLinkWarning;
@override@JsonKey(name: 'branch_id', includeIfNull: false) final  String? branchId;
/// Null on the system channel, and when the endpoint did not load it.
@override@JsonKey(name: 'sales_channel', includeIfNull: false) final  NamedRef? salesChannel;

/// Create a copy of POSSale
/// with the given fields replaced by the non-null parameter values.
@override @JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
_$POSSaleCopyWith<_POSSale> get copyWith => __$POSSaleCopyWithImpl<_POSSale>(this, _$identity);

@override
Map<String, dynamic> toJson() {
  return _$POSSaleToJson(this, );
}

@override
bool operator ==(Object other) {
    return identical(this, other) || (other.runtimeType == runtimeType&&other is _POSSale&&(identical(other.id, id) || other.id == id)&&(identical(other.number, number) || other.number == number)&&(identical(other.shiftId, shiftId) || other.shiftId == shiftId)&&(identical(other.outletId, outletId) || other.outletId == outletId)&&(identical(other.cashierId, cashierId) || other.cashierId == cashierId)&&(identical(other.transactionDate, transactionDate) || other.transactionDate == transactionDate)&&(identical(other.subtotal, subtotal) || other.subtotal == subtotal)&&(identical(other.discountAmount, discountAmount) || other.discountAmount == discountAmount)&&(identical(other.discountPercent, discountPercent) || other.discountPercent == discountPercent)&&(identical(other.taxAmount, taxAmount) || other.taxAmount == taxAmount)&&(identical(other.grandTotal, grandTotal) || other.grandTotal == grandTotal)&&(identical(other.tenderedAmount, tenderedAmount) || other.tenderedAmount == tenderedAmount)&&(identical(other.changeAmount, changeAmount) || other.changeAmount == changeAmount)&&(identical(other.status, status) || other.status == status)&&(identical(other.createdAt, createdAt) || other.createdAt == createdAt)&&(identical(other.invoiceId, invoiceId) || other.invoiceId == invoiceId)&&(identical(other.clientRef, clientRef) || other.clientRef == clientRef)&&(identical(other.paidAt, paidAt) || other.paidAt == paidAt)&&(identical(other.notes, notes) || other.notes == notes)&&(identical(other.tableNumber, tableNumber) || other.tableNumber == tableNumber)&&(identical(other.queueNumber, queueNumber) || other.queueNumber == queueNumber)&&const DeepCollectionEquality().equals(other.payments, _payments)&&(identical(other.invoice, invoice) || other.invoice == invoice)&&(identical(other.cashier, cashier) || other.cashier == cashier)&&const DeepCollectionEquality().equals(other.serialWarnings, _serialWarnings)&&(identical(other.activityItem, activityItem) || other.activityItem == activityItem)&&(identical(other.activityLinkWarning, activityLinkWarning) || other.activityLinkWarning == activityLinkWarning)&&(identical(other.branchId, branchId) || other.branchId == branchId)&&(identical(other.salesChannel, salesChannel) || other.salesChannel == salesChannel));
}

@JsonKey(includeFromJson: false, includeToJson: false)
@override
int get hashCode {
    return Object.hashAll([runtimeType,id,number,shiftId,outletId,cashierId,transactionDate,subtotal,discountAmount,discountPercent,taxAmount,grandTotal,tenderedAmount,changeAmount,status,createdAt,invoiceId,clientRef,paidAt,notes,tableNumber,queueNumber,const DeepCollectionEquality().hash(_payments),invoice,cashier,const DeepCollectionEquality().hash(_serialWarnings),activityItem,activityLinkWarning,branchId,salesChannel]);
}

@override
String toString() {
    return 'POSSale(id: $id, number: $number, shiftId: $shiftId, outletId: $outletId, cashierId: $cashierId, transactionDate: $transactionDate, subtotal: $subtotal, discountAmount: $discountAmount, discountPercent: $discountPercent, taxAmount: $taxAmount, grandTotal: $grandTotal, tenderedAmount: $tenderedAmount, changeAmount: $changeAmount, status: $status, createdAt: $createdAt, invoiceId: $invoiceId, clientRef: $clientRef, paidAt: $paidAt, notes: $notes, tableNumber: $tableNumber, queueNumber: $queueNumber, payments: $payments, invoice: $invoice, cashier: $cashier, serialWarnings: $serialWarnings, activityItem: $activityItem, activityLinkWarning: $activityLinkWarning, branchId: $branchId, salesChannel: $salesChannel)';
}


}

/// @nodoc
abstract mixin class _$POSSaleCopyWith<$Res> implements $POSSaleCopyWith<$Res> {
  factory _$POSSaleCopyWith(_POSSale value, $Res Function(_POSSale) _then) = __$POSSaleCopyWithImpl;
@override @useResult
$Res call({
 String id, String number,@JsonKey(name: 'shift_id') String shiftId,@JsonKey(name: 'outlet_id') String outletId,@JsonKey(name: 'cashier_id') String cashierId,@JsonKey(name: 'transaction_date') String transactionDate, num subtotal,@JsonKey(name: 'discount_amount') num discountAmount,@JsonKey(name: 'discount_percent') num discountPercent,@JsonKey(name: 'tax_amount') num taxAmount,@JsonKey(name: 'grand_total') num grandTotal,@JsonKey(name: 'tendered_amount') num tenderedAmount,@JsonKey(name: 'change_amount') num changeAmount,@JsonKey(unknownEnumValue: JsonKey.nullForUndefinedEnumValue) POSSaleStatus? status,@JsonKey(name: 'created_at') String createdAt,@JsonKey(name: 'invoice_id') String? invoiceId,@JsonKey(name: 'client_ref') String? clientRef,@JsonKey(name: 'paid_at') String? paidAt, String? notes,@JsonKey(name: 'table_number') String? tableNumber,@JsonKey(name: 'queue_number') String? queueNumber, List<POSSalePayment>? payments, SalesInvoice? invoice, NamedRef? cashier,@JsonKey(name: 'serial_warnings', includeIfNull: false) List<POSSerialWarning>? serialWarnings,@JsonKey(name: 'activity_item', includeIfNull: false) POSSaleActivityItem? activityItem,@JsonKey(name: 'activity_link_warning', includeIfNull: false) String? activityLinkWarning,@JsonKey(name: 'branch_id', includeIfNull: false) String? branchId,@JsonKey(name: 'sales_channel', includeIfNull: false) NamedRef? salesChannel
});


@override $SalesInvoiceCopyWith<$Res>? get invoice;@override $NamedRefCopyWith<$Res>? get cashier;@override $POSSaleActivityItemCopyWith<$Res>? get activityItem;@override $NamedRefCopyWith<$Res>? get salesChannel;

}
/// @nodoc
class __$POSSaleCopyWithImpl<$Res>
    implements _$POSSaleCopyWith<$Res> {
  __$POSSaleCopyWithImpl(this._self, this._then);

  final _POSSale _self;
  final $Res Function(_POSSale) _then;

/// Create a copy of POSSale
/// with the given fields replaced by the non-null parameter values.
@override @pragma('vm:prefer-inline') $Res call({Object? id = null,Object? number = null,Object? shiftId = null,Object? outletId = null,Object? cashierId = null,Object? transactionDate = null,Object? subtotal = null,Object? discountAmount = null,Object? discountPercent = null,Object? taxAmount = null,Object? grandTotal = null,Object? tenderedAmount = null,Object? changeAmount = null,Object? status = freezed,Object? createdAt = null,Object? invoiceId = freezed,Object? clientRef = freezed,Object? paidAt = freezed,Object? notes = freezed,Object? tableNumber = freezed,Object? queueNumber = freezed,Object? payments = freezed,Object? invoice = freezed,Object? cashier = freezed,Object? serialWarnings = freezed,Object? activityItem = freezed,Object? activityLinkWarning = freezed,Object? branchId = freezed,Object? salesChannel = freezed,}) {
  return _then(_POSSale(
id: null == id ? _self.id : id // ignore: cast_nullable_to_non_nullable
as String,number: null == number ? _self.number : number // ignore: cast_nullable_to_non_nullable
as String,shiftId: null == shiftId ? _self.shiftId : shiftId // ignore: cast_nullable_to_non_nullable
as String,outletId: null == outletId ? _self.outletId : outletId // ignore: cast_nullable_to_non_nullable
as String,cashierId: null == cashierId ? _self.cashierId : cashierId // ignore: cast_nullable_to_non_nullable
as String,transactionDate: null == transactionDate ? _self.transactionDate : transactionDate // ignore: cast_nullable_to_non_nullable
as String,subtotal: null == subtotal ? _self.subtotal : subtotal // ignore: cast_nullable_to_non_nullable
as num,discountAmount: null == discountAmount ? _self.discountAmount : discountAmount // ignore: cast_nullable_to_non_nullable
as num,discountPercent: null == discountPercent ? _self.discountPercent : discountPercent // ignore: cast_nullable_to_non_nullable
as num,taxAmount: null == taxAmount ? _self.taxAmount : taxAmount // ignore: cast_nullable_to_non_nullable
as num,grandTotal: null == grandTotal ? _self.grandTotal : grandTotal // ignore: cast_nullable_to_non_nullable
as num,tenderedAmount: null == tenderedAmount ? _self.tenderedAmount : tenderedAmount // ignore: cast_nullable_to_non_nullable
as num,changeAmount: null == changeAmount ? _self.changeAmount : changeAmount // ignore: cast_nullable_to_non_nullable
as num,status: freezed == status ? _self.status : status // ignore: cast_nullable_to_non_nullable
as POSSaleStatus?,createdAt: null == createdAt ? _self.createdAt : createdAt // ignore: cast_nullable_to_non_nullable
as String,invoiceId: freezed == invoiceId ? _self.invoiceId : invoiceId // ignore: cast_nullable_to_non_nullable
as String?,clientRef: freezed == clientRef ? _self.clientRef : clientRef // ignore: cast_nullable_to_non_nullable
as String?,paidAt: freezed == paidAt ? _self.paidAt : paidAt // ignore: cast_nullable_to_non_nullable
as String?,notes: freezed == notes ? _self.notes : notes // ignore: cast_nullable_to_non_nullable
as String?,tableNumber: freezed == tableNumber ? _self.tableNumber : tableNumber // ignore: cast_nullable_to_non_nullable
as String?,queueNumber: freezed == queueNumber ? _self.queueNumber : queueNumber // ignore: cast_nullable_to_non_nullable
as String?,payments: freezed == payments ? _self._payments : payments // ignore: cast_nullable_to_non_nullable
as List<POSSalePayment>?,invoice: freezed == invoice ? _self.invoice : invoice // ignore: cast_nullable_to_non_nullable
as SalesInvoice?,cashier: freezed == cashier ? _self.cashier : cashier // ignore: cast_nullable_to_non_nullable
as NamedRef?,serialWarnings: freezed == serialWarnings ? _self._serialWarnings : serialWarnings // ignore: cast_nullable_to_non_nullable
as List<POSSerialWarning>?,activityItem: freezed == activityItem ? _self.activityItem : activityItem // ignore: cast_nullable_to_non_nullable
as POSSaleActivityItem?,activityLinkWarning: freezed == activityLinkWarning ? _self.activityLinkWarning : activityLinkWarning // ignore: cast_nullable_to_non_nullable
as String?,branchId: freezed == branchId ? _self.branchId : branchId // ignore: cast_nullable_to_non_nullable
as String?,salesChannel: freezed == salesChannel ? _self.salesChannel : salesChannel // ignore: cast_nullable_to_non_nullable
as NamedRef?,
  ));
}

/// Create a copy of POSSale
/// with the given fields replaced by the non-null parameter values.
@override
@pragma('vm:prefer-inline')
$SalesInvoiceCopyWith<$Res>? get invoice {
    if (_self.invoice == null) {
    return null;
  }

  return $SalesInvoiceCopyWith<$Res>(_self.invoice!, (value) {
    return _then(_self.copyWith(invoice: value));
  });
}/// Create a copy of POSSale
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
}/// Create a copy of POSSale
/// with the given fields replaced by the non-null parameter values.
@override
@pragma('vm:prefer-inline')
$POSSaleActivityItemCopyWith<$Res>? get activityItem {
    if (_self.activityItem == null) {
    return null;
  }

  return $POSSaleActivityItemCopyWith<$Res>(_self.activityItem!, (value) {
    return _then(_self.copyWith(activityItem: value));
  });
}/// Create a copy of POSSale
/// with the given fields replaced by the non-null parameter values.
@override
@pragma('vm:prefer-inline')
$NamedRefCopyWith<$Res>? get salesChannel {
    if (_self.salesChannel == null) {
    return null;
  }

  return $NamedRefCopyWith<$Res>(_self.salesChannel!, (value) {
    return _then(_self.copyWith(salesChannel: value));
  });
}
}


/// @nodoc
mixin _$POSSaleActivityItem {

 String get id;@JsonKey(name: 'type_name') String get typeName;/// `YYYY-MM-DD`.
@JsonKey(name: 'activity_date') String get activityDate;/// `HH:MM`, null when the item was planned without a time.
 String? get time;@JsonKey(name: 'staff_name') String get staffName;
/// Create a copy of POSSaleActivityItem
/// with the given fields replaced by the non-null parameter values.
@JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
$POSSaleActivityItemCopyWith<POSSaleActivityItem> get copyWith => _$POSSaleActivityItemCopyWithImpl<POSSaleActivityItem>(this as POSSaleActivityItem, _$identity);

  /// Serializes this POSSaleActivityItem to a JSON map.
  Map<String, dynamic> toJson();


@override
bool operator ==(Object other) {
  final _this = this as POSSaleActivityItem;
  return identical(this, other) || (other.runtimeType == runtimeType&&other is POSSaleActivityItem&&(identical(other.id, _this.id) || other.id == _this.id)&&(identical(other.typeName, _this.typeName) || other.typeName == _this.typeName)&&(identical(other.activityDate, _this.activityDate) || other.activityDate == _this.activityDate)&&(identical(other.time, _this.time) || other.time == _this.time)&&(identical(other.staffName, _this.staffName) || other.staffName == _this.staffName));
}

@JsonKey(includeFromJson: false, includeToJson: false)
@override
int get hashCode {
  final _this = this as POSSaleActivityItem;
  return Object.hash(runtimeType,_this.id,_this.typeName,_this.activityDate,_this.time,_this.staffName);
}

@override
String toString() {
  final _this = this as POSSaleActivityItem;
  return 'POSSaleActivityItem(id: ${_this.id}, typeName: ${_this.typeName}, activityDate: ${_this.activityDate}, time: ${_this.time}, staffName: ${_this.staffName})';
}


}

/// @nodoc
abstract mixin class $POSSaleActivityItemCopyWith<$Res>  {
  factory $POSSaleActivityItemCopyWith(POSSaleActivityItem value, $Res Function(POSSaleActivityItem) _then) = _$POSSaleActivityItemCopyWithImpl;
@useResult
$Res call({
 String id,@JsonKey(name: 'type_name') String typeName,@JsonKey(name: 'activity_date') String activityDate, String? time,@JsonKey(name: 'staff_name') String staffName
});




}
/// @nodoc
class _$POSSaleActivityItemCopyWithImpl<$Res>
    implements $POSSaleActivityItemCopyWith<$Res> {
  _$POSSaleActivityItemCopyWithImpl(this._self, this._then);

  final POSSaleActivityItem _self;
  final $Res Function(POSSaleActivityItem) _then;

/// Create a copy of POSSaleActivityItem
/// with the given fields replaced by the non-null parameter values.
@pragma('vm:prefer-inline') @override $Res call({Object? id = null,Object? typeName = null,Object? activityDate = null,Object? time = freezed,Object? staffName = null,}) {
  return _then(POSSaleActivityItem(
id: null == id ? _self.id : id // ignore: cast_nullable_to_non_nullable
as String,typeName: null == typeName ? _self.typeName : typeName // ignore: cast_nullable_to_non_nullable
as String,activityDate: null == activityDate ? _self.activityDate : activityDate // ignore: cast_nullable_to_non_nullable
as String,time: freezed == time ? _self.time : time // ignore: cast_nullable_to_non_nullable
as String?,staffName: null == staffName ? _self.staffName : staffName // ignore: cast_nullable_to_non_nullable
as String,
  ));
}

}


/// Adds pattern-matching-related methods to [POSSaleActivityItem].
extension POSSaleActivityItemPatterns on POSSaleActivityItem {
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

@optionalTypeArgs TResult maybeMap<TResult extends Object?>(TResult Function( _POSSaleActivityItem value)?  $default,{required TResult orElse(),}){
final _that = this;
switch (_that) {
case _POSSaleActivityItem() when $default != null:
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

@optionalTypeArgs TResult map<TResult extends Object?>(TResult Function( _POSSaleActivityItem value)  $default,){
final _that = this;
switch (_that) {
case _POSSaleActivityItem():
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

@optionalTypeArgs TResult? mapOrNull<TResult extends Object?>(TResult? Function( _POSSaleActivityItem value)?  $default,){
final _that = this;
switch (_that) {
case _POSSaleActivityItem() when $default != null:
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

@optionalTypeArgs TResult maybeWhen<TResult extends Object?>(TResult Function( String id, @JsonKey(name: 'type_name')  String typeName, @JsonKey(name: 'activity_date')  String activityDate,  String? time, @JsonKey(name: 'staff_name')  String staffName)?  $default,{required TResult orElse(),}) {final _that = this;
switch (_that) {
case _POSSaleActivityItem() when $default != null:
return $default(_that.id,_that.typeName,_that.activityDate,_that.time,_that.staffName);case _:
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

@optionalTypeArgs TResult when<TResult extends Object?>(TResult Function( String id, @JsonKey(name: 'type_name')  String typeName, @JsonKey(name: 'activity_date')  String activityDate,  String? time, @JsonKey(name: 'staff_name')  String staffName)  $default,) {final _that = this;
switch (_that) {
case _POSSaleActivityItem():
return $default(_that.id,_that.typeName,_that.activityDate,_that.time,_that.staffName);case _:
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

@optionalTypeArgs TResult? whenOrNull<TResult extends Object?>(TResult? Function( String id, @JsonKey(name: 'type_name')  String typeName, @JsonKey(name: 'activity_date')  String activityDate,  String? time, @JsonKey(name: 'staff_name')  String staffName)?  $default,) {final _that = this;
switch (_that) {
case _POSSaleActivityItem() when $default != null:
return $default(_that.id,_that.typeName,_that.activityDate,_that.time,_that.staffName);case _:
  return null;

}
}

}

/// @nodoc
@JsonSerializable()

class _POSSaleActivityItem implements POSSaleActivityItem {
  const _POSSaleActivityItem({required this.id, @JsonKey(name: 'type_name') required this.typeName, @JsonKey(name: 'activity_date') required this.activityDate, this.time, @JsonKey(name: 'staff_name') this.staffName = ''});
  factory _POSSaleActivityItem.fromJson(Map<String, dynamic> json) => _$POSSaleActivityItemFromJson(json);

@override final  String id;
@override@JsonKey(name: 'type_name') final  String typeName;
/// `YYYY-MM-DD`.
@override@JsonKey(name: 'activity_date') final  String activityDate;
/// `HH:MM`, null when the item was planned without a time.
@override final  String? time;
@override@JsonKey(name: 'staff_name') final  String staffName;

/// Create a copy of POSSaleActivityItem
/// with the given fields replaced by the non-null parameter values.
@override @JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
_$POSSaleActivityItemCopyWith<_POSSaleActivityItem> get copyWith => __$POSSaleActivityItemCopyWithImpl<_POSSaleActivityItem>(this, _$identity);

@override
Map<String, dynamic> toJson() {
  return _$POSSaleActivityItemToJson(this, );
}

@override
bool operator ==(Object other) {
    return identical(this, other) || (other.runtimeType == runtimeType&&other is _POSSaleActivityItem&&(identical(other.id, id) || other.id == id)&&(identical(other.typeName, typeName) || other.typeName == typeName)&&(identical(other.activityDate, activityDate) || other.activityDate == activityDate)&&(identical(other.time, time) || other.time == time)&&(identical(other.staffName, staffName) || other.staffName == staffName));
}

@JsonKey(includeFromJson: false, includeToJson: false)
@override
int get hashCode {
    return Object.hash(runtimeType,id,typeName,activityDate,time,staffName);
}

@override
String toString() {
    return 'POSSaleActivityItem(id: $id, typeName: $typeName, activityDate: $activityDate, time: $time, staffName: $staffName)';
}


}

/// @nodoc
abstract mixin class _$POSSaleActivityItemCopyWith<$Res> implements $POSSaleActivityItemCopyWith<$Res> {
  factory _$POSSaleActivityItemCopyWith(_POSSaleActivityItem value, $Res Function(_POSSaleActivityItem) _then) = __$POSSaleActivityItemCopyWithImpl;
@override @useResult
$Res call({
 String id,@JsonKey(name: 'type_name') String typeName,@JsonKey(name: 'activity_date') String activityDate, String? time,@JsonKey(name: 'staff_name') String staffName
});




}
/// @nodoc
class __$POSSaleActivityItemCopyWithImpl<$Res>
    implements _$POSSaleActivityItemCopyWith<$Res> {
  __$POSSaleActivityItemCopyWithImpl(this._self, this._then);

  final _POSSaleActivityItem _self;
  final $Res Function(_POSSaleActivityItem) _then;

/// Create a copy of POSSaleActivityItem
/// with the given fields replaced by the non-null parameter values.
@override @pragma('vm:prefer-inline') $Res call({Object? id = null,Object? typeName = null,Object? activityDate = null,Object? time = freezed,Object? staffName = null,}) {
  return _then(_POSSaleActivityItem(
id: null == id ? _self.id : id // ignore: cast_nullable_to_non_nullable
as String,typeName: null == typeName ? _self.typeName : typeName // ignore: cast_nullable_to_non_nullable
as String,activityDate: null == activityDate ? _self.activityDate : activityDate // ignore: cast_nullable_to_non_nullable
as String,time: freezed == time ? _self.time : time // ignore: cast_nullable_to_non_nullable
as String?,staffName: null == staffName ? _self.staffName : staffName // ignore: cast_nullable_to_non_nullable
as String,
  ));
}


}


/// @nodoc
mixin _$POSActivityCustomer {

 String get id; String? get code; String get name;
/// Create a copy of POSActivityCustomer
/// with the given fields replaced by the non-null parameter values.
@JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
$POSActivityCustomerCopyWith<POSActivityCustomer> get copyWith => _$POSActivityCustomerCopyWithImpl<POSActivityCustomer>(this as POSActivityCustomer, _$identity);

  /// Serializes this POSActivityCustomer to a JSON map.
  Map<String, dynamic> toJson();


@override
bool operator ==(Object other) {
  final _this = this as POSActivityCustomer;
  return identical(this, other) || (other.runtimeType == runtimeType&&other is POSActivityCustomer&&(identical(other.id, _this.id) || other.id == _this.id)&&(identical(other.code, _this.code) || other.code == _this.code)&&(identical(other.name, _this.name) || other.name == _this.name));
}

@JsonKey(includeFromJson: false, includeToJson: false)
@override
int get hashCode {
  final _this = this as POSActivityCustomer;
  return Object.hash(runtimeType,_this.id,_this.code,_this.name);
}

@override
String toString() {
  final _this = this as POSActivityCustomer;
  return 'POSActivityCustomer(id: ${_this.id}, code: ${_this.code}, name: ${_this.name})';
}


}

/// @nodoc
abstract mixin class $POSActivityCustomerCopyWith<$Res>  {
  factory $POSActivityCustomerCopyWith(POSActivityCustomer value, $Res Function(POSActivityCustomer) _then) = _$POSActivityCustomerCopyWithImpl;
@useResult
$Res call({
 String id, String? code, String name
});




}
/// @nodoc
class _$POSActivityCustomerCopyWithImpl<$Res>
    implements $POSActivityCustomerCopyWith<$Res> {
  _$POSActivityCustomerCopyWithImpl(this._self, this._then);

  final POSActivityCustomer _self;
  final $Res Function(POSActivityCustomer) _then;

/// Create a copy of POSActivityCustomer
/// with the given fields replaced by the non-null parameter values.
@pragma('vm:prefer-inline') @override $Res call({Object? id = null,Object? code = freezed,Object? name = null,}) {
  return _then(POSActivityCustomer(
id: null == id ? _self.id : id // ignore: cast_nullable_to_non_nullable
as String,code: freezed == code ? _self.code : code // ignore: cast_nullable_to_non_nullable
as String?,name: null == name ? _self.name : name // ignore: cast_nullable_to_non_nullable
as String,
  ));
}

}


/// Adds pattern-matching-related methods to [POSActivityCustomer].
extension POSActivityCustomerPatterns on POSActivityCustomer {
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

@optionalTypeArgs TResult maybeMap<TResult extends Object?>(TResult Function( _POSActivityCustomer value)?  $default,{required TResult orElse(),}){
final _that = this;
switch (_that) {
case _POSActivityCustomer() when $default != null:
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

@optionalTypeArgs TResult map<TResult extends Object?>(TResult Function( _POSActivityCustomer value)  $default,){
final _that = this;
switch (_that) {
case _POSActivityCustomer():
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

@optionalTypeArgs TResult? mapOrNull<TResult extends Object?>(TResult? Function( _POSActivityCustomer value)?  $default,){
final _that = this;
switch (_that) {
case _POSActivityCustomer() when $default != null:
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

@optionalTypeArgs TResult maybeWhen<TResult extends Object?>(TResult Function( String id,  String? code,  String name)?  $default,{required TResult orElse(),}) {final _that = this;
switch (_that) {
case _POSActivityCustomer() when $default != null:
return $default(_that.id,_that.code,_that.name);case _:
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

@optionalTypeArgs TResult when<TResult extends Object?>(TResult Function( String id,  String? code,  String name)  $default,) {final _that = this;
switch (_that) {
case _POSActivityCustomer():
return $default(_that.id,_that.code,_that.name);case _:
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

@optionalTypeArgs TResult? whenOrNull<TResult extends Object?>(TResult? Function( String id,  String? code,  String name)?  $default,) {final _that = this;
switch (_that) {
case _POSActivityCustomer() when $default != null:
return $default(_that.id,_that.code,_that.name);case _:
  return null;

}
}

}

/// @nodoc
@JsonSerializable()

class _POSActivityCustomer implements POSActivityCustomer {
  const _POSActivityCustomer({required this.id, this.code, required this.name});
  factory _POSActivityCustomer.fromJson(Map<String, dynamic> json) => _$POSActivityCustomerFromJson(json);

@override final  String id;
@override final  String? code;
@override final  String name;

/// Create a copy of POSActivityCustomer
/// with the given fields replaced by the non-null parameter values.
@override @JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
_$POSActivityCustomerCopyWith<_POSActivityCustomer> get copyWith => __$POSActivityCustomerCopyWithImpl<_POSActivityCustomer>(this, _$identity);

@override
Map<String, dynamic> toJson() {
  return _$POSActivityCustomerToJson(this, );
}

@override
bool operator ==(Object other) {
    return identical(this, other) || (other.runtimeType == runtimeType&&other is _POSActivityCustomer&&(identical(other.id, id) || other.id == id)&&(identical(other.code, code) || other.code == code)&&(identical(other.name, name) || other.name == name));
}

@JsonKey(includeFromJson: false, includeToJson: false)
@override
int get hashCode {
    return Object.hash(runtimeType,id,code,name);
}

@override
String toString() {
    return 'POSActivityCustomer(id: $id, code: $code, name: $name)';
}


}

/// @nodoc
abstract mixin class _$POSActivityCustomerCopyWith<$Res> implements $POSActivityCustomerCopyWith<$Res> {
  factory _$POSActivityCustomerCopyWith(_POSActivityCustomer value, $Res Function(_POSActivityCustomer) _then) = __$POSActivityCustomerCopyWithImpl;
@override @useResult
$Res call({
 String id, String? code, String name
});




}
/// @nodoc
class __$POSActivityCustomerCopyWithImpl<$Res>
    implements _$POSActivityCustomerCopyWith<$Res> {
  __$POSActivityCustomerCopyWithImpl(this._self, this._then);

  final _POSActivityCustomer _self;
  final $Res Function(_POSActivityCustomer) _then;

/// Create a copy of POSActivityCustomer
/// with the given fields replaced by the non-null parameter values.
@override @pragma('vm:prefer-inline') $Res call({Object? id = null,Object? code = freezed,Object? name = null,}) {
  return _then(_POSActivityCustomer(
id: null == id ? _self.id : id // ignore: cast_nullable_to_non_nullable
as String,code: freezed == code ? _self.code : code // ignore: cast_nullable_to_non_nullable
as String?,name: null == name ? _self.name : name // ignore: cast_nullable_to_non_nullable
as String,
  ));
}


}


/// @nodoc
mixin _$POSActivityItem {

 String get id;@JsonKey(name: 'type_name') String get typeName;/// `YYYY-MM-DD`.
@JsonKey(name: 'activity_date') String get activityDate;/// `HH:MM`, null when the item was planned without a time.
 String? get time;/// A status this build does not know reads as `null`.
@JsonKey(unknownEnumValue: JsonKey.nullForUndefinedEnumValue) POSActivityItemStatus? get status; POSActivityCustomer? get customer; NamedRef? get sales;@JsonKey(name: 'staff_name') String get staffName;/// Null when the item serves every outlet of the branch.
@JsonKey(name: 'outlet_id') String? get outletId;@JsonKey(name: 'outlet_name') String? get outletName;/// The sales linked to the item, voided ones left out.
@JsonKey(name: 'sale_count') int get saleCount;/// The lines its workers billed that nobody has paid. 0 from a server without them.
@JsonKey(name: 'charge_count') int get chargeCount;/// The server's own answer; null from one that only counts sales. Read [isPaid].
 bool? get paid;
/// Create a copy of POSActivityItem
/// with the given fields replaced by the non-null parameter values.
@JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
$POSActivityItemCopyWith<POSActivityItem> get copyWith => _$POSActivityItemCopyWithImpl<POSActivityItem>(this as POSActivityItem, _$identity);

  /// Serializes this POSActivityItem to a JSON map.
  Map<String, dynamic> toJson();


@override
bool operator ==(Object other) {
  final _this = this as POSActivityItem;
  return identical(this, other) || (other.runtimeType == runtimeType&&other is POSActivityItem&&(identical(other.id, _this.id) || other.id == _this.id)&&(identical(other.typeName, _this.typeName) || other.typeName == _this.typeName)&&(identical(other.activityDate, _this.activityDate) || other.activityDate == _this.activityDate)&&(identical(other.time, _this.time) || other.time == _this.time)&&(identical(other.status, _this.status) || other.status == _this.status)&&(identical(other.customer, _this.customer) || other.customer == _this.customer)&&(identical(other.sales, _this.sales) || other.sales == _this.sales)&&(identical(other.staffName, _this.staffName) || other.staffName == _this.staffName)&&(identical(other.outletId, _this.outletId) || other.outletId == _this.outletId)&&(identical(other.outletName, _this.outletName) || other.outletName == _this.outletName)&&(identical(other.saleCount, _this.saleCount) || other.saleCount == _this.saleCount)&&(identical(other.chargeCount, _this.chargeCount) || other.chargeCount == _this.chargeCount)&&(identical(other.paid, _this.paid) || other.paid == _this.paid));
}

@JsonKey(includeFromJson: false, includeToJson: false)
@override
int get hashCode {
  final _this = this as POSActivityItem;
  return Object.hash(runtimeType,_this.id,_this.typeName,_this.activityDate,_this.time,_this.status,_this.customer,_this.sales,_this.staffName,_this.outletId,_this.outletName,_this.saleCount,_this.chargeCount,_this.paid);
}

@override
String toString() {
  final _this = this as POSActivityItem;
  return 'POSActivityItem(id: ${_this.id}, typeName: ${_this.typeName}, activityDate: ${_this.activityDate}, time: ${_this.time}, status: ${_this.status}, customer: ${_this.customer}, sales: ${_this.sales}, staffName: ${_this.staffName}, outletId: ${_this.outletId}, outletName: ${_this.outletName}, saleCount: ${_this.saleCount}, chargeCount: ${_this.chargeCount}, paid: ${_this.paid})';
}


}

/// @nodoc
abstract mixin class $POSActivityItemCopyWith<$Res>  {
  factory $POSActivityItemCopyWith(POSActivityItem value, $Res Function(POSActivityItem) _then) = _$POSActivityItemCopyWithImpl;
@useResult
$Res call({
 String id,@JsonKey(name: 'type_name') String typeName,@JsonKey(name: 'activity_date') String activityDate, String? time,@JsonKey(unknownEnumValue: JsonKey.nullForUndefinedEnumValue) POSActivityItemStatus? status, POSActivityCustomer? customer, NamedRef? sales,@JsonKey(name: 'staff_name') String staffName,@JsonKey(name: 'outlet_id') String? outletId,@JsonKey(name: 'outlet_name') String? outletName,@JsonKey(name: 'sale_count') int saleCount,@JsonKey(name: 'charge_count') int chargeCount, bool? paid
});


$POSActivityCustomerCopyWith<$Res>? get customer;$NamedRefCopyWith<$Res>? get sales;

}
/// @nodoc
class _$POSActivityItemCopyWithImpl<$Res>
    implements $POSActivityItemCopyWith<$Res> {
  _$POSActivityItemCopyWithImpl(this._self, this._then);

  final POSActivityItem _self;
  final $Res Function(POSActivityItem) _then;

/// Create a copy of POSActivityItem
/// with the given fields replaced by the non-null parameter values.
@pragma('vm:prefer-inline') @override $Res call({Object? id = null,Object? typeName = null,Object? activityDate = null,Object? time = freezed,Object? status = freezed,Object? customer = freezed,Object? sales = freezed,Object? staffName = null,Object? outletId = freezed,Object? outletName = freezed,Object? saleCount = null,Object? chargeCount = null,Object? paid = freezed,}) {
  return _then(POSActivityItem(
id: null == id ? _self.id : id // ignore: cast_nullable_to_non_nullable
as String,typeName: null == typeName ? _self.typeName : typeName // ignore: cast_nullable_to_non_nullable
as String,activityDate: null == activityDate ? _self.activityDate : activityDate // ignore: cast_nullable_to_non_nullable
as String,time: freezed == time ? _self.time : time // ignore: cast_nullable_to_non_nullable
as String?,status: freezed == status ? _self.status : status // ignore: cast_nullable_to_non_nullable
as POSActivityItemStatus?,customer: freezed == customer ? _self.customer : customer // ignore: cast_nullable_to_non_nullable
as POSActivityCustomer?,sales: freezed == sales ? _self.sales : sales // ignore: cast_nullable_to_non_nullable
as NamedRef?,staffName: null == staffName ? _self.staffName : staffName // ignore: cast_nullable_to_non_nullable
as String,outletId: freezed == outletId ? _self.outletId : outletId // ignore: cast_nullable_to_non_nullable
as String?,outletName: freezed == outletName ? _self.outletName : outletName // ignore: cast_nullable_to_non_nullable
as String?,saleCount: null == saleCount ? _self.saleCount : saleCount // ignore: cast_nullable_to_non_nullable
as int,chargeCount: null == chargeCount ? _self.chargeCount : chargeCount // ignore: cast_nullable_to_non_nullable
as int,paid: freezed == paid ? _self.paid : paid // ignore: cast_nullable_to_non_nullable
as bool?,
  ));
}
/// Create a copy of POSActivityItem
/// with the given fields replaced by the non-null parameter values.
@override
@pragma('vm:prefer-inline')
$POSActivityCustomerCopyWith<$Res>? get customer {
    if (_self.customer == null) {
    return null;
  }

  return $POSActivityCustomerCopyWith<$Res>(_self.customer!, (value) {
    return _then(_self.copyWith(customer: value));
  });
}/// Create a copy of POSActivityItem
/// with the given fields replaced by the non-null parameter values.
@override
@pragma('vm:prefer-inline')
$NamedRefCopyWith<$Res>? get sales {
    if (_self.sales == null) {
    return null;
  }

  return $NamedRefCopyWith<$Res>(_self.sales!, (value) {
    return _then(_self.copyWith(sales: value));
  });
}
}


/// Adds pattern-matching-related methods to [POSActivityItem].
extension POSActivityItemPatterns on POSActivityItem {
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

@optionalTypeArgs TResult maybeMap<TResult extends Object?>(TResult Function( _POSActivityItem value)?  $default,{required TResult orElse(),}){
final _that = this;
switch (_that) {
case _POSActivityItem() when $default != null:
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

@optionalTypeArgs TResult map<TResult extends Object?>(TResult Function( _POSActivityItem value)  $default,){
final _that = this;
switch (_that) {
case _POSActivityItem():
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

@optionalTypeArgs TResult? mapOrNull<TResult extends Object?>(TResult? Function( _POSActivityItem value)?  $default,){
final _that = this;
switch (_that) {
case _POSActivityItem() when $default != null:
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

@optionalTypeArgs TResult maybeWhen<TResult extends Object?>(TResult Function( String id, @JsonKey(name: 'type_name')  String typeName, @JsonKey(name: 'activity_date')  String activityDate,  String? time, @JsonKey(unknownEnumValue: JsonKey.nullForUndefinedEnumValue)  POSActivityItemStatus? status,  POSActivityCustomer? customer,  NamedRef? sales, @JsonKey(name: 'staff_name')  String staffName, @JsonKey(name: 'outlet_id')  String? outletId, @JsonKey(name: 'outlet_name')  String? outletName, @JsonKey(name: 'sale_count')  int saleCount, @JsonKey(name: 'charge_count')  int chargeCount,  bool? paid)?  $default,{required TResult orElse(),}) {final _that = this;
switch (_that) {
case _POSActivityItem() when $default != null:
return $default(_that.id,_that.typeName,_that.activityDate,_that.time,_that.status,_that.customer,_that.sales,_that.staffName,_that.outletId,_that.outletName,_that.saleCount,_that.chargeCount,_that.paid);case _:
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

@optionalTypeArgs TResult when<TResult extends Object?>(TResult Function( String id, @JsonKey(name: 'type_name')  String typeName, @JsonKey(name: 'activity_date')  String activityDate,  String? time, @JsonKey(unknownEnumValue: JsonKey.nullForUndefinedEnumValue)  POSActivityItemStatus? status,  POSActivityCustomer? customer,  NamedRef? sales, @JsonKey(name: 'staff_name')  String staffName, @JsonKey(name: 'outlet_id')  String? outletId, @JsonKey(name: 'outlet_name')  String? outletName, @JsonKey(name: 'sale_count')  int saleCount, @JsonKey(name: 'charge_count')  int chargeCount,  bool? paid)  $default,) {final _that = this;
switch (_that) {
case _POSActivityItem():
return $default(_that.id,_that.typeName,_that.activityDate,_that.time,_that.status,_that.customer,_that.sales,_that.staffName,_that.outletId,_that.outletName,_that.saleCount,_that.chargeCount,_that.paid);case _:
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

@optionalTypeArgs TResult? whenOrNull<TResult extends Object?>(TResult? Function( String id, @JsonKey(name: 'type_name')  String typeName, @JsonKey(name: 'activity_date')  String activityDate,  String? time, @JsonKey(unknownEnumValue: JsonKey.nullForUndefinedEnumValue)  POSActivityItemStatus? status,  POSActivityCustomer? customer,  NamedRef? sales, @JsonKey(name: 'staff_name')  String staffName, @JsonKey(name: 'outlet_id')  String? outletId, @JsonKey(name: 'outlet_name')  String? outletName, @JsonKey(name: 'sale_count')  int saleCount, @JsonKey(name: 'charge_count')  int chargeCount,  bool? paid)?  $default,) {final _that = this;
switch (_that) {
case _POSActivityItem() when $default != null:
return $default(_that.id,_that.typeName,_that.activityDate,_that.time,_that.status,_that.customer,_that.sales,_that.staffName,_that.outletId,_that.outletName,_that.saleCount,_that.chargeCount,_that.paid);case _:
  return null;

}
}

}

/// @nodoc
@JsonSerializable()

class _POSActivityItem extends POSActivityItem {
  const _POSActivityItem({required this.id, @JsonKey(name: 'type_name') required this.typeName, @JsonKey(name: 'activity_date') required this.activityDate, this.time, @JsonKey(unknownEnumValue: JsonKey.nullForUndefinedEnumValue) this.status, this.customer, this.sales, @JsonKey(name: 'staff_name') this.staffName = '', @JsonKey(name: 'outlet_id') this.outletId, @JsonKey(name: 'outlet_name') this.outletName, @JsonKey(name: 'sale_count') this.saleCount = 0, @JsonKey(name: 'charge_count') this.chargeCount = 0, this.paid}): super._();
  factory _POSActivityItem.fromJson(Map<String, dynamic> json) => _$POSActivityItemFromJson(json);

@override final  String id;
@override@JsonKey(name: 'type_name') final  String typeName;
/// `YYYY-MM-DD`.
@override@JsonKey(name: 'activity_date') final  String activityDate;
/// `HH:MM`, null when the item was planned without a time.
@override final  String? time;
/// A status this build does not know reads as `null`.
@override@JsonKey(unknownEnumValue: JsonKey.nullForUndefinedEnumValue) final  POSActivityItemStatus? status;
@override final  POSActivityCustomer? customer;
@override final  NamedRef? sales;
@override@JsonKey(name: 'staff_name') final  String staffName;
/// Null when the item serves every outlet of the branch.
@override@JsonKey(name: 'outlet_id') final  String? outletId;
@override@JsonKey(name: 'outlet_name') final  String? outletName;
/// The sales linked to the item, voided ones left out.
@override@JsonKey(name: 'sale_count') final  int saleCount;
/// The lines its workers billed that nobody has paid. 0 from a server without them.
@override@JsonKey(name: 'charge_count') final  int chargeCount;
/// The server's own answer; null from one that only counts sales. Read [isPaid].
@override final  bool? paid;

/// Create a copy of POSActivityItem
/// with the given fields replaced by the non-null parameter values.
@override @JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
_$POSActivityItemCopyWith<_POSActivityItem> get copyWith => __$POSActivityItemCopyWithImpl<_POSActivityItem>(this, _$identity);

@override
Map<String, dynamic> toJson() {
  return _$POSActivityItemToJson(this, );
}

@override
bool operator ==(Object other) {
    return identical(this, other) || (other.runtimeType == runtimeType&&other is _POSActivityItem&&(identical(other.id, id) || other.id == id)&&(identical(other.typeName, typeName) || other.typeName == typeName)&&(identical(other.activityDate, activityDate) || other.activityDate == activityDate)&&(identical(other.time, time) || other.time == time)&&(identical(other.status, status) || other.status == status)&&(identical(other.customer, customer) || other.customer == customer)&&(identical(other.sales, sales) || other.sales == sales)&&(identical(other.staffName, staffName) || other.staffName == staffName)&&(identical(other.outletId, outletId) || other.outletId == outletId)&&(identical(other.outletName, outletName) || other.outletName == outletName)&&(identical(other.saleCount, saleCount) || other.saleCount == saleCount)&&(identical(other.chargeCount, chargeCount) || other.chargeCount == chargeCount)&&(identical(other.paid, paid) || other.paid == paid));
}

@JsonKey(includeFromJson: false, includeToJson: false)
@override
int get hashCode {
    return Object.hash(runtimeType,id,typeName,activityDate,time,status,customer,sales,staffName,outletId,outletName,saleCount,chargeCount,paid);
}

@override
String toString() {
    return 'POSActivityItem(id: $id, typeName: $typeName, activityDate: $activityDate, time: $time, status: $status, customer: $customer, sales: $sales, staffName: $staffName, outletId: $outletId, outletName: $outletName, saleCount: $saleCount, chargeCount: $chargeCount, paid: $paid)';
}


}

/// @nodoc
abstract mixin class _$POSActivityItemCopyWith<$Res> implements $POSActivityItemCopyWith<$Res> {
  factory _$POSActivityItemCopyWith(_POSActivityItem value, $Res Function(_POSActivityItem) _then) = __$POSActivityItemCopyWithImpl;
@override @useResult
$Res call({
 String id,@JsonKey(name: 'type_name') String typeName,@JsonKey(name: 'activity_date') String activityDate, String? time,@JsonKey(unknownEnumValue: JsonKey.nullForUndefinedEnumValue) POSActivityItemStatus? status, POSActivityCustomer? customer, NamedRef? sales,@JsonKey(name: 'staff_name') String staffName,@JsonKey(name: 'outlet_id') String? outletId,@JsonKey(name: 'outlet_name') String? outletName,@JsonKey(name: 'sale_count') int saleCount,@JsonKey(name: 'charge_count') int chargeCount, bool? paid
});


@override $POSActivityCustomerCopyWith<$Res>? get customer;@override $NamedRefCopyWith<$Res>? get sales;

}
/// @nodoc
class __$POSActivityItemCopyWithImpl<$Res>
    implements _$POSActivityItemCopyWith<$Res> {
  __$POSActivityItemCopyWithImpl(this._self, this._then);

  final _POSActivityItem _self;
  final $Res Function(_POSActivityItem) _then;

/// Create a copy of POSActivityItem
/// with the given fields replaced by the non-null parameter values.
@override @pragma('vm:prefer-inline') $Res call({Object? id = null,Object? typeName = null,Object? activityDate = null,Object? time = freezed,Object? status = freezed,Object? customer = freezed,Object? sales = freezed,Object? staffName = null,Object? outletId = freezed,Object? outletName = freezed,Object? saleCount = null,Object? chargeCount = null,Object? paid = freezed,}) {
  return _then(_POSActivityItem(
id: null == id ? _self.id : id // ignore: cast_nullable_to_non_nullable
as String,typeName: null == typeName ? _self.typeName : typeName // ignore: cast_nullable_to_non_nullable
as String,activityDate: null == activityDate ? _self.activityDate : activityDate // ignore: cast_nullable_to_non_nullable
as String,time: freezed == time ? _self.time : time // ignore: cast_nullable_to_non_nullable
as String?,status: freezed == status ? _self.status : status // ignore: cast_nullable_to_non_nullable
as POSActivityItemStatus?,customer: freezed == customer ? _self.customer : customer // ignore: cast_nullable_to_non_nullable
as POSActivityCustomer?,sales: freezed == sales ? _self.sales : sales // ignore: cast_nullable_to_non_nullable
as NamedRef?,staffName: null == staffName ? _self.staffName : staffName // ignore: cast_nullable_to_non_nullable
as String,outletId: freezed == outletId ? _self.outletId : outletId // ignore: cast_nullable_to_non_nullable
as String?,outletName: freezed == outletName ? _self.outletName : outletName // ignore: cast_nullable_to_non_nullable
as String?,saleCount: null == saleCount ? _self.saleCount : saleCount // ignore: cast_nullable_to_non_nullable
as int,chargeCount: null == chargeCount ? _self.chargeCount : chargeCount // ignore: cast_nullable_to_non_nullable
as int,paid: freezed == paid ? _self.paid : paid // ignore: cast_nullable_to_non_nullable
as bool?,
  ));
}

/// Create a copy of POSActivityItem
/// with the given fields replaced by the non-null parameter values.
@override
@pragma('vm:prefer-inline')
$POSActivityCustomerCopyWith<$Res>? get customer {
    if (_self.customer == null) {
    return null;
  }

  return $POSActivityCustomerCopyWith<$Res>(_self.customer!, (value) {
    return _then(_self.copyWith(customer: value));
  });
}/// Create a copy of POSActivityItem
/// with the given fields replaced by the non-null parameter values.
@override
@pragma('vm:prefer-inline')
$NamedRefCopyWith<$Res>? get sales {
    if (_self.sales == null) {
    return null;
  }

  return $NamedRefCopyWith<$Res>(_self.sales!, (value) {
    return _then(_self.copyWith(sales: value));
  });
}
}


/// @nodoc
mixin _$POSVisitLine {

@JsonKey(name: 'charge_id') String get chargeId;/// As the till's own catalogue lists it for the outlet.
 Product get product;/// As the worker wrote it, fractions included.
 num get quantity;/// The unit [quantity] counts, and what one held when the line was written. Only sent to a
/// device that asks with `?units=1`, and absent for the product's own unit.
@JsonKey(name: 'unit_id', includeIfNull: false) String? get unitId;@JsonKey(name: 'unit_factor', includeIfNull: false) num? get unitFactor; String? get note; NamedRef? get sales;
/// Create a copy of POSVisitLine
/// with the given fields replaced by the non-null parameter values.
@JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
$POSVisitLineCopyWith<POSVisitLine> get copyWith => _$POSVisitLineCopyWithImpl<POSVisitLine>(this as POSVisitLine, _$identity);

  /// Serializes this POSVisitLine to a JSON map.
  Map<String, dynamic> toJson();


@override
bool operator ==(Object other) {
  final _this = this as POSVisitLine;
  return identical(this, other) || (other.runtimeType == runtimeType&&other is POSVisitLine&&(identical(other.chargeId, _this.chargeId) || other.chargeId == _this.chargeId)&&(identical(other.product, _this.product) || other.product == _this.product)&&(identical(other.quantity, _this.quantity) || other.quantity == _this.quantity)&&(identical(other.unitId, _this.unitId) || other.unitId == _this.unitId)&&(identical(other.unitFactor, _this.unitFactor) || other.unitFactor == _this.unitFactor)&&(identical(other.note, _this.note) || other.note == _this.note)&&(identical(other.sales, _this.sales) || other.sales == _this.sales));
}

@JsonKey(includeFromJson: false, includeToJson: false)
@override
int get hashCode {
  final _this = this as POSVisitLine;
  return Object.hash(runtimeType,_this.chargeId,_this.product,_this.quantity,_this.unitId,_this.unitFactor,_this.note,_this.sales);
}

@override
String toString() {
  final _this = this as POSVisitLine;
  return 'POSVisitLine(chargeId: ${_this.chargeId}, product: ${_this.product}, quantity: ${_this.quantity}, unitId: ${_this.unitId}, unitFactor: ${_this.unitFactor}, note: ${_this.note}, sales: ${_this.sales})';
}


}

/// @nodoc
abstract mixin class $POSVisitLineCopyWith<$Res>  {
  factory $POSVisitLineCopyWith(POSVisitLine value, $Res Function(POSVisitLine) _then) = _$POSVisitLineCopyWithImpl;
@useResult
$Res call({
@JsonKey(name: 'charge_id') String chargeId, Product product, num quantity,@JsonKey(name: 'unit_id', includeIfNull: false) String? unitId,@JsonKey(name: 'unit_factor', includeIfNull: false) num? unitFactor, String? note, NamedRef? sales
});


$ProductCopyWith<$Res> get product;$NamedRefCopyWith<$Res>? get sales;

}
/// @nodoc
class _$POSVisitLineCopyWithImpl<$Res>
    implements $POSVisitLineCopyWith<$Res> {
  _$POSVisitLineCopyWithImpl(this._self, this._then);

  final POSVisitLine _self;
  final $Res Function(POSVisitLine) _then;

/// Create a copy of POSVisitLine
/// with the given fields replaced by the non-null parameter values.
@pragma('vm:prefer-inline') @override $Res call({Object? chargeId = null,Object? product = null,Object? quantity = null,Object? unitId = freezed,Object? unitFactor = freezed,Object? note = freezed,Object? sales = freezed,}) {
  return _then(POSVisitLine(
chargeId: null == chargeId ? _self.chargeId : chargeId // ignore: cast_nullable_to_non_nullable
as String,product: null == product ? _self.product : product // ignore: cast_nullable_to_non_nullable
as Product,quantity: null == quantity ? _self.quantity : quantity // ignore: cast_nullable_to_non_nullable
as num,unitId: freezed == unitId ? _self.unitId : unitId // ignore: cast_nullable_to_non_nullable
as String?,unitFactor: freezed == unitFactor ? _self.unitFactor : unitFactor // ignore: cast_nullable_to_non_nullable
as num?,note: freezed == note ? _self.note : note // ignore: cast_nullable_to_non_nullable
as String?,sales: freezed == sales ? _self.sales : sales // ignore: cast_nullable_to_non_nullable
as NamedRef?,
  ));
}
/// Create a copy of POSVisitLine
/// with the given fields replaced by the non-null parameter values.
@override
@pragma('vm:prefer-inline')
$ProductCopyWith<$Res> get product {
  
  return $ProductCopyWith<$Res>(_self.product, (value) {
    return _then(_self.copyWith(product: value));
  });
}/// Create a copy of POSVisitLine
/// with the given fields replaced by the non-null parameter values.
@override
@pragma('vm:prefer-inline')
$NamedRefCopyWith<$Res>? get sales {
    if (_self.sales == null) {
    return null;
  }

  return $NamedRefCopyWith<$Res>(_self.sales!, (value) {
    return _then(_self.copyWith(sales: value));
  });
}
}


/// Adds pattern-matching-related methods to [POSVisitLine].
extension POSVisitLinePatterns on POSVisitLine {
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

@optionalTypeArgs TResult maybeMap<TResult extends Object?>(TResult Function( _POSVisitLine value)?  $default,{required TResult orElse(),}){
final _that = this;
switch (_that) {
case _POSVisitLine() when $default != null:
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

@optionalTypeArgs TResult map<TResult extends Object?>(TResult Function( _POSVisitLine value)  $default,){
final _that = this;
switch (_that) {
case _POSVisitLine():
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

@optionalTypeArgs TResult? mapOrNull<TResult extends Object?>(TResult? Function( _POSVisitLine value)?  $default,){
final _that = this;
switch (_that) {
case _POSVisitLine() when $default != null:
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

@optionalTypeArgs TResult maybeWhen<TResult extends Object?>(TResult Function(@JsonKey(name: 'charge_id')  String chargeId,  Product product,  num quantity, @JsonKey(name: 'unit_id', includeIfNull: false)  String? unitId, @JsonKey(name: 'unit_factor', includeIfNull: false)  num? unitFactor,  String? note,  NamedRef? sales)?  $default,{required TResult orElse(),}) {final _that = this;
switch (_that) {
case _POSVisitLine() when $default != null:
return $default(_that.chargeId,_that.product,_that.quantity,_that.unitId,_that.unitFactor,_that.note,_that.sales);case _:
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

@optionalTypeArgs TResult when<TResult extends Object?>(TResult Function(@JsonKey(name: 'charge_id')  String chargeId,  Product product,  num quantity, @JsonKey(name: 'unit_id', includeIfNull: false)  String? unitId, @JsonKey(name: 'unit_factor', includeIfNull: false)  num? unitFactor,  String? note,  NamedRef? sales)  $default,) {final _that = this;
switch (_that) {
case _POSVisitLine():
return $default(_that.chargeId,_that.product,_that.quantity,_that.unitId,_that.unitFactor,_that.note,_that.sales);case _:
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

@optionalTypeArgs TResult? whenOrNull<TResult extends Object?>(TResult? Function(@JsonKey(name: 'charge_id')  String chargeId,  Product product,  num quantity, @JsonKey(name: 'unit_id', includeIfNull: false)  String? unitId, @JsonKey(name: 'unit_factor', includeIfNull: false)  num? unitFactor,  String? note,  NamedRef? sales)?  $default,) {final _that = this;
switch (_that) {
case _POSVisitLine() when $default != null:
return $default(_that.chargeId,_that.product,_that.quantity,_that.unitId,_that.unitFactor,_that.note,_that.sales);case _:
  return null;

}
}

}

/// @nodoc

@JsonSerializable(explicitToJson: true)
class _POSVisitLine implements POSVisitLine {
  const _POSVisitLine({@JsonKey(name: 'charge_id') required this.chargeId, required this.product, required this.quantity, @JsonKey(name: 'unit_id', includeIfNull: false) this.unitId, @JsonKey(name: 'unit_factor', includeIfNull: false) this.unitFactor, this.note, this.sales});
  factory _POSVisitLine.fromJson(Map<String, dynamic> json) => _$POSVisitLineFromJson(json);

@override@JsonKey(name: 'charge_id') final  String chargeId;
/// As the till's own catalogue lists it for the outlet.
@override final  Product product;
/// As the worker wrote it, fractions included.
@override final  num quantity;
/// The unit [quantity] counts, and what one held when the line was written. Only sent to a
/// device that asks with `?units=1`, and absent for the product's own unit.
@override@JsonKey(name: 'unit_id', includeIfNull: false) final  String? unitId;
@override@JsonKey(name: 'unit_factor', includeIfNull: false) final  num? unitFactor;
@override final  String? note;
@override final  NamedRef? sales;

/// Create a copy of POSVisitLine
/// with the given fields replaced by the non-null parameter values.
@override @JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
_$POSVisitLineCopyWith<_POSVisitLine> get copyWith => __$POSVisitLineCopyWithImpl<_POSVisitLine>(this, _$identity);

@override
Map<String, dynamic> toJson() {
  return _$POSVisitLineToJson(this, );
}

@override
bool operator ==(Object other) {
    return identical(this, other) || (other.runtimeType == runtimeType&&other is _POSVisitLine&&(identical(other.chargeId, chargeId) || other.chargeId == chargeId)&&(identical(other.product, product) || other.product == product)&&(identical(other.quantity, quantity) || other.quantity == quantity)&&(identical(other.unitId, unitId) || other.unitId == unitId)&&(identical(other.unitFactor, unitFactor) || other.unitFactor == unitFactor)&&(identical(other.note, note) || other.note == note)&&(identical(other.sales, sales) || other.sales == sales));
}

@JsonKey(includeFromJson: false, includeToJson: false)
@override
int get hashCode {
    return Object.hash(runtimeType,chargeId,product,quantity,unitId,unitFactor,note,sales);
}

@override
String toString() {
    return 'POSVisitLine(chargeId: $chargeId, product: $product, quantity: $quantity, unitId: $unitId, unitFactor: $unitFactor, note: $note, sales: $sales)';
}


}

/// @nodoc
abstract mixin class _$POSVisitLineCopyWith<$Res> implements $POSVisitLineCopyWith<$Res> {
  factory _$POSVisitLineCopyWith(_POSVisitLine value, $Res Function(_POSVisitLine) _then) = __$POSVisitLineCopyWithImpl;
@override @useResult
$Res call({
@JsonKey(name: 'charge_id') String chargeId, Product product, num quantity,@JsonKey(name: 'unit_id', includeIfNull: false) String? unitId,@JsonKey(name: 'unit_factor', includeIfNull: false) num? unitFactor, String? note, NamedRef? sales
});


@override $ProductCopyWith<$Res> get product;@override $NamedRefCopyWith<$Res>? get sales;

}
/// @nodoc
class __$POSVisitLineCopyWithImpl<$Res>
    implements _$POSVisitLineCopyWith<$Res> {
  __$POSVisitLineCopyWithImpl(this._self, this._then);

  final _POSVisitLine _self;
  final $Res Function(_POSVisitLine) _then;

/// Create a copy of POSVisitLine
/// with the given fields replaced by the non-null parameter values.
@override @pragma('vm:prefer-inline') $Res call({Object? chargeId = null,Object? product = null,Object? quantity = null,Object? unitId = freezed,Object? unitFactor = freezed,Object? note = freezed,Object? sales = freezed,}) {
  return _then(_POSVisitLine(
chargeId: null == chargeId ? _self.chargeId : chargeId // ignore: cast_nullable_to_non_nullable
as String,product: null == product ? _self.product : product // ignore: cast_nullable_to_non_nullable
as Product,quantity: null == quantity ? _self.quantity : quantity // ignore: cast_nullable_to_non_nullable
as num,unitId: freezed == unitId ? _self.unitId : unitId // ignore: cast_nullable_to_non_nullable
as String?,unitFactor: freezed == unitFactor ? _self.unitFactor : unitFactor // ignore: cast_nullable_to_non_nullable
as num?,note: freezed == note ? _self.note : note // ignore: cast_nullable_to_non_nullable
as String?,sales: freezed == sales ? _self.sales : sales // ignore: cast_nullable_to_non_nullable
as NamedRef?,
  ));
}

/// Create a copy of POSVisitLine
/// with the given fields replaced by the non-null parameter values.
@override
@pragma('vm:prefer-inline')
$ProductCopyWith<$Res> get product {
  
  return $ProductCopyWith<$Res>(_self.product, (value) {
    return _then(_self.copyWith(product: value));
  });
}/// Create a copy of POSVisitLine
/// with the given fields replaced by the non-null parameter values.
@override
@pragma('vm:prefer-inline')
$NamedRefCopyWith<$Res>? get sales {
    if (_self.sales == null) {
    return null;
  }

  return $NamedRefCopyWith<$Res>(_self.sales!, (value) {
    return _then(_self.copyWith(sales: value));
  });
}
}


/// @nodoc
mixin _$POSVisitUnavailable {

@JsonKey(name: 'charge_id') String get chargeId;@JsonKey(name: 'product_name') String get productName;
/// Create a copy of POSVisitUnavailable
/// with the given fields replaced by the non-null parameter values.
@JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
$POSVisitUnavailableCopyWith<POSVisitUnavailable> get copyWith => _$POSVisitUnavailableCopyWithImpl<POSVisitUnavailable>(this as POSVisitUnavailable, _$identity);

  /// Serializes this POSVisitUnavailable to a JSON map.
  Map<String, dynamic> toJson();


@override
bool operator ==(Object other) {
  final _this = this as POSVisitUnavailable;
  return identical(this, other) || (other.runtimeType == runtimeType&&other is POSVisitUnavailable&&(identical(other.chargeId, _this.chargeId) || other.chargeId == _this.chargeId)&&(identical(other.productName, _this.productName) || other.productName == _this.productName));
}

@JsonKey(includeFromJson: false, includeToJson: false)
@override
int get hashCode {
  final _this = this as POSVisitUnavailable;
  return Object.hash(runtimeType,_this.chargeId,_this.productName);
}

@override
String toString() {
  final _this = this as POSVisitUnavailable;
  return 'POSVisitUnavailable(chargeId: ${_this.chargeId}, productName: ${_this.productName})';
}


}

/// @nodoc
abstract mixin class $POSVisitUnavailableCopyWith<$Res>  {
  factory $POSVisitUnavailableCopyWith(POSVisitUnavailable value, $Res Function(POSVisitUnavailable) _then) = _$POSVisitUnavailableCopyWithImpl;
@useResult
$Res call({
@JsonKey(name: 'charge_id') String chargeId,@JsonKey(name: 'product_name') String productName
});




}
/// @nodoc
class _$POSVisitUnavailableCopyWithImpl<$Res>
    implements $POSVisitUnavailableCopyWith<$Res> {
  _$POSVisitUnavailableCopyWithImpl(this._self, this._then);

  final POSVisitUnavailable _self;
  final $Res Function(POSVisitUnavailable) _then;

/// Create a copy of POSVisitUnavailable
/// with the given fields replaced by the non-null parameter values.
@pragma('vm:prefer-inline') @override $Res call({Object? chargeId = null,Object? productName = null,}) {
  return _then(POSVisitUnavailable(
chargeId: null == chargeId ? _self.chargeId : chargeId // ignore: cast_nullable_to_non_nullable
as String,productName: null == productName ? _self.productName : productName // ignore: cast_nullable_to_non_nullable
as String,
  ));
}

}


/// Adds pattern-matching-related methods to [POSVisitUnavailable].
extension POSVisitUnavailablePatterns on POSVisitUnavailable {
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

@optionalTypeArgs TResult maybeMap<TResult extends Object?>(TResult Function( _POSVisitUnavailable value)?  $default,{required TResult orElse(),}){
final _that = this;
switch (_that) {
case _POSVisitUnavailable() when $default != null:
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

@optionalTypeArgs TResult map<TResult extends Object?>(TResult Function( _POSVisitUnavailable value)  $default,){
final _that = this;
switch (_that) {
case _POSVisitUnavailable():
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

@optionalTypeArgs TResult? mapOrNull<TResult extends Object?>(TResult? Function( _POSVisitUnavailable value)?  $default,){
final _that = this;
switch (_that) {
case _POSVisitUnavailable() when $default != null:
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

@optionalTypeArgs TResult maybeWhen<TResult extends Object?>(TResult Function(@JsonKey(name: 'charge_id')  String chargeId, @JsonKey(name: 'product_name')  String productName)?  $default,{required TResult orElse(),}) {final _that = this;
switch (_that) {
case _POSVisitUnavailable() when $default != null:
return $default(_that.chargeId,_that.productName);case _:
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

@optionalTypeArgs TResult when<TResult extends Object?>(TResult Function(@JsonKey(name: 'charge_id')  String chargeId, @JsonKey(name: 'product_name')  String productName)  $default,) {final _that = this;
switch (_that) {
case _POSVisitUnavailable():
return $default(_that.chargeId,_that.productName);case _:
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

@optionalTypeArgs TResult? whenOrNull<TResult extends Object?>(TResult? Function(@JsonKey(name: 'charge_id')  String chargeId, @JsonKey(name: 'product_name')  String productName)?  $default,) {final _that = this;
switch (_that) {
case _POSVisitUnavailable() when $default != null:
return $default(_that.chargeId,_that.productName);case _:
  return null;

}
}

}

/// @nodoc
@JsonSerializable()

class _POSVisitUnavailable implements POSVisitUnavailable {
  const _POSVisitUnavailable({@JsonKey(name: 'charge_id') required this.chargeId, @JsonKey(name: 'product_name') this.productName = ''});
  factory _POSVisitUnavailable.fromJson(Map<String, dynamic> json) => _$POSVisitUnavailableFromJson(json);

@override@JsonKey(name: 'charge_id') final  String chargeId;
@override@JsonKey(name: 'product_name') final  String productName;

/// Create a copy of POSVisitUnavailable
/// with the given fields replaced by the non-null parameter values.
@override @JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
_$POSVisitUnavailableCopyWith<_POSVisitUnavailable> get copyWith => __$POSVisitUnavailableCopyWithImpl<_POSVisitUnavailable>(this, _$identity);

@override
Map<String, dynamic> toJson() {
  return _$POSVisitUnavailableToJson(this, );
}

@override
bool operator ==(Object other) {
    return identical(this, other) || (other.runtimeType == runtimeType&&other is _POSVisitUnavailable&&(identical(other.chargeId, chargeId) || other.chargeId == chargeId)&&(identical(other.productName, productName) || other.productName == productName));
}

@JsonKey(includeFromJson: false, includeToJson: false)
@override
int get hashCode {
    return Object.hash(runtimeType,chargeId,productName);
}

@override
String toString() {
    return 'POSVisitUnavailable(chargeId: $chargeId, productName: $productName)';
}


}

/// @nodoc
abstract mixin class _$POSVisitUnavailableCopyWith<$Res> implements $POSVisitUnavailableCopyWith<$Res> {
  factory _$POSVisitUnavailableCopyWith(_POSVisitUnavailable value, $Res Function(_POSVisitUnavailable) _then) = __$POSVisitUnavailableCopyWithImpl;
@override @useResult
$Res call({
@JsonKey(name: 'charge_id') String chargeId,@JsonKey(name: 'product_name') String productName
});




}
/// @nodoc
class __$POSVisitUnavailableCopyWithImpl<$Res>
    implements _$POSVisitUnavailableCopyWith<$Res> {
  __$POSVisitUnavailableCopyWithImpl(this._self, this._then);

  final _POSVisitUnavailable _self;
  final $Res Function(_POSVisitUnavailable) _then;

/// Create a copy of POSVisitUnavailable
/// with the given fields replaced by the non-null parameter values.
@override @pragma('vm:prefer-inline') $Res call({Object? chargeId = null,Object? productName = null,}) {
  return _then(_POSVisitUnavailable(
chargeId: null == chargeId ? _self.chargeId : chargeId // ignore: cast_nullable_to_non_nullable
as String,productName: null == productName ? _self.productName : productName // ignore: cast_nullable_to_non_nullable
as String,
  ));
}


}


/// @nodoc
mixin _$POSActivityItemCharges {

 POSActivityItem get item; List<POSVisitLine> get lines; List<POSVisitUnavailable> get unavailable;
/// Create a copy of POSActivityItemCharges
/// with the given fields replaced by the non-null parameter values.
@JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
$POSActivityItemChargesCopyWith<POSActivityItemCharges> get copyWith => _$POSActivityItemChargesCopyWithImpl<POSActivityItemCharges>(this as POSActivityItemCharges, _$identity);

  /// Serializes this POSActivityItemCharges to a JSON map.
  Map<String, dynamic> toJson();


@override
bool operator ==(Object other) {
  final _this = this as POSActivityItemCharges;
  return identical(this, other) || (other.runtimeType == runtimeType&&other is POSActivityItemCharges&&(identical(other.item, _this.item) || other.item == _this.item)&&const DeepCollectionEquality().equals(other.lines, _this.lines)&&const DeepCollectionEquality().equals(other.unavailable, _this.unavailable));
}

@JsonKey(includeFromJson: false, includeToJson: false)
@override
int get hashCode {
  final _this = this as POSActivityItemCharges;
  return Object.hash(runtimeType,_this.item,const DeepCollectionEquality().hash(_this.lines),const DeepCollectionEquality().hash(_this.unavailable));
}

@override
String toString() {
  final _this = this as POSActivityItemCharges;
  return 'POSActivityItemCharges(item: ${_this.item}, lines: ${_this.lines}, unavailable: ${_this.unavailable})';
}


}

/// @nodoc
abstract mixin class $POSActivityItemChargesCopyWith<$Res>  {
  factory $POSActivityItemChargesCopyWith(POSActivityItemCharges value, $Res Function(POSActivityItemCharges) _then) = _$POSActivityItemChargesCopyWithImpl;
@useResult
$Res call({
 POSActivityItem item, List<POSVisitLine> lines, List<POSVisitUnavailable> unavailable
});


$POSActivityItemCopyWith<$Res> get item;

}
/// @nodoc
class _$POSActivityItemChargesCopyWithImpl<$Res>
    implements $POSActivityItemChargesCopyWith<$Res> {
  _$POSActivityItemChargesCopyWithImpl(this._self, this._then);

  final POSActivityItemCharges _self;
  final $Res Function(POSActivityItemCharges) _then;

/// Create a copy of POSActivityItemCharges
/// with the given fields replaced by the non-null parameter values.
@pragma('vm:prefer-inline') @override $Res call({Object? item = null,Object? lines = null,Object? unavailable = null,}) {
  return _then(POSActivityItemCharges(
item: null == item ? _self.item : item // ignore: cast_nullable_to_non_nullable
as POSActivityItem,lines: null == lines ? _self.lines : lines // ignore: cast_nullable_to_non_nullable
as List<POSVisitLine>,unavailable: null == unavailable ? _self.unavailable : unavailable // ignore: cast_nullable_to_non_nullable
as List<POSVisitUnavailable>,
  ));
}
/// Create a copy of POSActivityItemCharges
/// with the given fields replaced by the non-null parameter values.
@override
@pragma('vm:prefer-inline')
$POSActivityItemCopyWith<$Res> get item {
  
  return $POSActivityItemCopyWith<$Res>(_self.item, (value) {
    return _then(_self.copyWith(item: value));
  });
}
}


/// Adds pattern-matching-related methods to [POSActivityItemCharges].
extension POSActivityItemChargesPatterns on POSActivityItemCharges {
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

@optionalTypeArgs TResult maybeMap<TResult extends Object?>(TResult Function( _POSActivityItemCharges value)?  $default,{required TResult orElse(),}){
final _that = this;
switch (_that) {
case _POSActivityItemCharges() when $default != null:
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

@optionalTypeArgs TResult map<TResult extends Object?>(TResult Function( _POSActivityItemCharges value)  $default,){
final _that = this;
switch (_that) {
case _POSActivityItemCharges():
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

@optionalTypeArgs TResult? mapOrNull<TResult extends Object?>(TResult? Function( _POSActivityItemCharges value)?  $default,){
final _that = this;
switch (_that) {
case _POSActivityItemCharges() when $default != null:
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

@optionalTypeArgs TResult maybeWhen<TResult extends Object?>(TResult Function( POSActivityItem item,  List<POSVisitLine> lines,  List<POSVisitUnavailable> unavailable)?  $default,{required TResult orElse(),}) {final _that = this;
switch (_that) {
case _POSActivityItemCharges() when $default != null:
return $default(_that.item,_that.lines,_that.unavailable);case _:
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

@optionalTypeArgs TResult when<TResult extends Object?>(TResult Function( POSActivityItem item,  List<POSVisitLine> lines,  List<POSVisitUnavailable> unavailable)  $default,) {final _that = this;
switch (_that) {
case _POSActivityItemCharges():
return $default(_that.item,_that.lines,_that.unavailable);case _:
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

@optionalTypeArgs TResult? whenOrNull<TResult extends Object?>(TResult? Function( POSActivityItem item,  List<POSVisitLine> lines,  List<POSVisitUnavailable> unavailable)?  $default,) {final _that = this;
switch (_that) {
case _POSActivityItemCharges() when $default != null:
return $default(_that.item,_that.lines,_that.unavailable);case _:
  return null;

}
}

}

/// @nodoc

@JsonSerializable(explicitToJson: true)
class _POSActivityItemCharges implements POSActivityItemCharges {
  const _POSActivityItemCharges({required this.item,  List<POSVisitLine> lines = const <POSVisitLine>[],  List<POSVisitUnavailable> unavailable = const <POSVisitUnavailable>[]}): _lines = lines,_unavailable = unavailable;
  factory _POSActivityItemCharges.fromJson(Map<String, dynamic> json) => _$POSActivityItemChargesFromJson(json);

@override final  POSActivityItem item;
 final  List<POSVisitLine> _lines;
@override@JsonKey() List<POSVisitLine> get lines {
  if (_lines is EqualUnmodifiableListView) return _lines;
  // ignore: implicit_dynamic_type
  return EqualUnmodifiableListView(_lines);
}

 final  List<POSVisitUnavailable> _unavailable;
@override@JsonKey() List<POSVisitUnavailable> get unavailable {
  if (_unavailable is EqualUnmodifiableListView) return _unavailable;
  // ignore: implicit_dynamic_type
  return EqualUnmodifiableListView(_unavailable);
}


/// Create a copy of POSActivityItemCharges
/// with the given fields replaced by the non-null parameter values.
@override @JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
_$POSActivityItemChargesCopyWith<_POSActivityItemCharges> get copyWith => __$POSActivityItemChargesCopyWithImpl<_POSActivityItemCharges>(this, _$identity);

@override
Map<String, dynamic> toJson() {
  return _$POSActivityItemChargesToJson(this, );
}

@override
bool operator ==(Object other) {
    return identical(this, other) || (other.runtimeType == runtimeType&&other is _POSActivityItemCharges&&(identical(other.item, item) || other.item == item)&&const DeepCollectionEquality().equals(other.lines, _lines)&&const DeepCollectionEquality().equals(other.unavailable, _unavailable));
}

@JsonKey(includeFromJson: false, includeToJson: false)
@override
int get hashCode {
    return Object.hash(runtimeType,item,const DeepCollectionEquality().hash(_lines),const DeepCollectionEquality().hash(_unavailable));
}

@override
String toString() {
    return 'POSActivityItemCharges(item: $item, lines: $lines, unavailable: $unavailable)';
}


}

/// @nodoc
abstract mixin class _$POSActivityItemChargesCopyWith<$Res> implements $POSActivityItemChargesCopyWith<$Res> {
  factory _$POSActivityItemChargesCopyWith(_POSActivityItemCharges value, $Res Function(_POSActivityItemCharges) _then) = __$POSActivityItemChargesCopyWithImpl;
@override @useResult
$Res call({
 POSActivityItem item, List<POSVisitLine> lines, List<POSVisitUnavailable> unavailable
});


@override $POSActivityItemCopyWith<$Res> get item;

}
/// @nodoc
class __$POSActivityItemChargesCopyWithImpl<$Res>
    implements _$POSActivityItemChargesCopyWith<$Res> {
  __$POSActivityItemChargesCopyWithImpl(this._self, this._then);

  final _POSActivityItemCharges _self;
  final $Res Function(_POSActivityItemCharges) _then;

/// Create a copy of POSActivityItemCharges
/// with the given fields replaced by the non-null parameter values.
@override @pragma('vm:prefer-inline') $Res call({Object? item = null,Object? lines = null,Object? unavailable = null,}) {
  return _then(_POSActivityItemCharges(
item: null == item ? _self.item : item // ignore: cast_nullable_to_non_nullable
as POSActivityItem,lines: null == lines ? _self._lines : lines // ignore: cast_nullable_to_non_nullable
as List<POSVisitLine>,unavailable: null == unavailable ? _self._unavailable : unavailable // ignore: cast_nullable_to_non_nullable
as List<POSVisitUnavailable>,
  ));
}

/// Create a copy of POSActivityItemCharges
/// with the given fields replaced by the non-null parameter values.
@override
@pragma('vm:prefer-inline')
$POSActivityItemCopyWith<$Res> get item {
  
  return $POSActivityItemCopyWith<$Res>(_self.item, (value) {
    return _then(_self.copyWith(item: value));
  });
}
}


/// @nodoc
mixin _$POSCheckoutItemDTO {

@JsonKey(name: 'product_id') String get productId;@JsonKey(name: 'unit_id') String get unitId;/// How many of the product's own unit one [unitId] holds. Sent only for another unit than the
/// product's own; the server refuses the sale when its own content differs.
@JsonKey(name: 'unit_factor') num? get unitFactor; num get quantity; num get price;@JsonKey(name: 'tax_id') String? get taxId;/// Canonical tiered formula ("10+5", "2+#500"). Replaces the percent and amount below when
/// set.
@JsonKey(name: 'discount_formula') String? get discountFormula;@JsonKey(name: 'discount_percent') num? get discountPercent;@JsonKey(name: 'discount_amount') num? get discountAmount;/// Free text for the kitchen, at most 200 characters; the server stores blank as none.
 String? get note;/// The non-promotion part of the line discount: the starting discount, then the cashier's
/// own step. Sent with [promotions] (or alone on a line with a starting discount): the
/// server then prices the line from the promotion formulas followed by this, and ignores
/// the three fields above. A line with neither keeps the old payload.
@JsonKey(name: 'manual_discount_formula') String? get manualDiscountFormula;/// The line promotions, in the order they apply.
 List<POSAppliedPromotionInput>? get promotions;/// The starting discount alone (canonical), where it came from and the name the receipt
/// shows.
@JsonKey(name: 'initial_discount_formula') String? get initialDiscountFormula;@JsonKey(name: 'initial_discount_source') POSInitialDiscountSource? get initialDiscountSource;@JsonKey(name: 'initial_discount_label') String? get initialDiscountLabel;/// The line holds a promotion that does not allow other discounts: the bill discount skips
/// it.
@JsonKey(name: 'excludes_header_discount') bool? get excludesHeaderDiscount;/// This line's own salesperson (Komisi Sales). Absent: the line follows the bill's
/// `sales_id`. Before [serialNumbers], so a line without numbers keeps the payload it had.
@JsonKey(name: 'sales_id') String? get salesId;/// The numbers sold on the line. Null: the key is not written (a product without numbers,
/// or the add-on off). `[]`: written, so the server knows the till knows numbers and the
/// line has none. Only the add-on fields come after it: the payload of a line without numbers
/// must stay what it was.
@JsonKey(name: 'serial_numbers') List<POSSerialAssignmentInput>? get serialNumbers;/// The 1-based place in `items` of the menu this add-on belongs to. Only on an add-on, and
/// so is [addonTicketMode], the kitchen ticket it prints on.
@JsonKey(name: 'parent_line_no') int? get parentLineNo;@JsonKey(name: 'addon_ticket_mode', unknownEnumValue: AddonTicketMode.menu) AddonTicketMode? get addonTicketMode;/// The text choices of a menu, at most 30.
@JsonKey(name: 'menu_choices') List<MenuChoice>? get menuChoices;/// The worker's bill this line pays. Absent on a line the cashier rang up.
@JsonKey(name: 'activity_charge_id') String? get activityChargeId;
/// Create a copy of POSCheckoutItemDTO
/// with the given fields replaced by the non-null parameter values.
@JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
$POSCheckoutItemDTOCopyWith<POSCheckoutItemDTO> get copyWith => _$POSCheckoutItemDTOCopyWithImpl<POSCheckoutItemDTO>(this as POSCheckoutItemDTO, _$identity);

  /// Serializes this POSCheckoutItemDTO to a JSON map.
  Map<String, dynamic> toJson();


@override
bool operator ==(Object other) {
  final _this = this as POSCheckoutItemDTO;
  return identical(this, other) || (other.runtimeType == runtimeType&&other is POSCheckoutItemDTO&&(identical(other.productId, _this.productId) || other.productId == _this.productId)&&(identical(other.unitId, _this.unitId) || other.unitId == _this.unitId)&&(identical(other.unitFactor, _this.unitFactor) || other.unitFactor == _this.unitFactor)&&(identical(other.quantity, _this.quantity) || other.quantity == _this.quantity)&&(identical(other.price, _this.price) || other.price == _this.price)&&(identical(other.taxId, _this.taxId) || other.taxId == _this.taxId)&&(identical(other.discountFormula, _this.discountFormula) || other.discountFormula == _this.discountFormula)&&(identical(other.discountPercent, _this.discountPercent) || other.discountPercent == _this.discountPercent)&&(identical(other.discountAmount, _this.discountAmount) || other.discountAmount == _this.discountAmount)&&(identical(other.note, _this.note) || other.note == _this.note)&&(identical(other.manualDiscountFormula, _this.manualDiscountFormula) || other.manualDiscountFormula == _this.manualDiscountFormula)&&const DeepCollectionEquality().equals(other.promotions, _this.promotions)&&(identical(other.initialDiscountFormula, _this.initialDiscountFormula) || other.initialDiscountFormula == _this.initialDiscountFormula)&&(identical(other.initialDiscountSource, _this.initialDiscountSource) || other.initialDiscountSource == _this.initialDiscountSource)&&(identical(other.initialDiscountLabel, _this.initialDiscountLabel) || other.initialDiscountLabel == _this.initialDiscountLabel)&&(identical(other.excludesHeaderDiscount, _this.excludesHeaderDiscount) || other.excludesHeaderDiscount == _this.excludesHeaderDiscount)&&(identical(other.salesId, _this.salesId) || other.salesId == _this.salesId)&&const DeepCollectionEquality().equals(other.serialNumbers, _this.serialNumbers)&&(identical(other.parentLineNo, _this.parentLineNo) || other.parentLineNo == _this.parentLineNo)&&(identical(other.addonTicketMode, _this.addonTicketMode) || other.addonTicketMode == _this.addonTicketMode)&&const DeepCollectionEquality().equals(other.menuChoices, _this.menuChoices)&&(identical(other.activityChargeId, _this.activityChargeId) || other.activityChargeId == _this.activityChargeId));
}

@JsonKey(includeFromJson: false, includeToJson: false)
@override
int get hashCode {
  final _this = this as POSCheckoutItemDTO;
  return Object.hashAll([runtimeType,_this.productId,_this.unitId,_this.unitFactor,_this.quantity,_this.price,_this.taxId,_this.discountFormula,_this.discountPercent,_this.discountAmount,_this.note,_this.manualDiscountFormula,const DeepCollectionEquality().hash(_this.promotions),_this.initialDiscountFormula,_this.initialDiscountSource,_this.initialDiscountLabel,_this.excludesHeaderDiscount,_this.salesId,const DeepCollectionEquality().hash(_this.serialNumbers),_this.parentLineNo,_this.addonTicketMode,const DeepCollectionEquality().hash(_this.menuChoices),_this.activityChargeId]);
}

@override
String toString() {
  final _this = this as POSCheckoutItemDTO;
  return 'POSCheckoutItemDTO(productId: ${_this.productId}, unitId: ${_this.unitId}, unitFactor: ${_this.unitFactor}, quantity: ${_this.quantity}, price: ${_this.price}, taxId: ${_this.taxId}, discountFormula: ${_this.discountFormula}, discountPercent: ${_this.discountPercent}, discountAmount: ${_this.discountAmount}, note: ${_this.note}, manualDiscountFormula: ${_this.manualDiscountFormula}, promotions: ${_this.promotions}, initialDiscountFormula: ${_this.initialDiscountFormula}, initialDiscountSource: ${_this.initialDiscountSource}, initialDiscountLabel: ${_this.initialDiscountLabel}, excludesHeaderDiscount: ${_this.excludesHeaderDiscount}, salesId: ${_this.salesId}, serialNumbers: ${_this.serialNumbers}, parentLineNo: ${_this.parentLineNo}, addonTicketMode: ${_this.addonTicketMode}, menuChoices: ${_this.menuChoices}, activityChargeId: ${_this.activityChargeId})';
}


}

/// @nodoc
abstract mixin class $POSCheckoutItemDTOCopyWith<$Res>  {
  factory $POSCheckoutItemDTOCopyWith(POSCheckoutItemDTO value, $Res Function(POSCheckoutItemDTO) _then) = _$POSCheckoutItemDTOCopyWithImpl;
@useResult
$Res call({
@JsonKey(name: 'product_id') String productId,@JsonKey(name: 'unit_id') String unitId,@JsonKey(name: 'unit_factor') num? unitFactor, num quantity, num price,@JsonKey(name: 'tax_id') String? taxId,@JsonKey(name: 'discount_formula') String? discountFormula,@JsonKey(name: 'discount_percent') num? discountPercent,@JsonKey(name: 'discount_amount') num? discountAmount, String? note,@JsonKey(name: 'manual_discount_formula') String? manualDiscountFormula, List<POSAppliedPromotionInput>? promotions,@JsonKey(name: 'initial_discount_formula') String? initialDiscountFormula,@JsonKey(name: 'initial_discount_source') POSInitialDiscountSource? initialDiscountSource,@JsonKey(name: 'initial_discount_label') String? initialDiscountLabel,@JsonKey(name: 'excludes_header_discount') bool? excludesHeaderDiscount,@JsonKey(name: 'sales_id') String? salesId,@JsonKey(name: 'serial_numbers') List<POSSerialAssignmentInput>? serialNumbers,@JsonKey(name: 'parent_line_no') int? parentLineNo,@JsonKey(name: 'addon_ticket_mode', unknownEnumValue: AddonTicketMode.menu) AddonTicketMode? addonTicketMode,@JsonKey(name: 'menu_choices') List<MenuChoice>? menuChoices,@JsonKey(name: 'activity_charge_id') String? activityChargeId
});




}
/// @nodoc
class _$POSCheckoutItemDTOCopyWithImpl<$Res>
    implements $POSCheckoutItemDTOCopyWith<$Res> {
  _$POSCheckoutItemDTOCopyWithImpl(this._self, this._then);

  final POSCheckoutItemDTO _self;
  final $Res Function(POSCheckoutItemDTO) _then;

/// Create a copy of POSCheckoutItemDTO
/// with the given fields replaced by the non-null parameter values.
@pragma('vm:prefer-inline') @override $Res call({Object? productId = null,Object? unitId = null,Object? unitFactor = freezed,Object? quantity = null,Object? price = null,Object? taxId = freezed,Object? discountFormula = freezed,Object? discountPercent = freezed,Object? discountAmount = freezed,Object? note = freezed,Object? manualDiscountFormula = freezed,Object? promotions = freezed,Object? initialDiscountFormula = freezed,Object? initialDiscountSource = freezed,Object? initialDiscountLabel = freezed,Object? excludesHeaderDiscount = freezed,Object? salesId = freezed,Object? serialNumbers = freezed,Object? parentLineNo = freezed,Object? addonTicketMode = freezed,Object? menuChoices = freezed,Object? activityChargeId = freezed,}) {
  return _then(POSCheckoutItemDTO(
productId: null == productId ? _self.productId : productId // ignore: cast_nullable_to_non_nullable
as String,unitId: null == unitId ? _self.unitId : unitId // ignore: cast_nullable_to_non_nullable
as String,unitFactor: freezed == unitFactor ? _self.unitFactor : unitFactor // ignore: cast_nullable_to_non_nullable
as num?,quantity: null == quantity ? _self.quantity : quantity // ignore: cast_nullable_to_non_nullable
as num,price: null == price ? _self.price : price // ignore: cast_nullable_to_non_nullable
as num,taxId: freezed == taxId ? _self.taxId : taxId // ignore: cast_nullable_to_non_nullable
as String?,discountFormula: freezed == discountFormula ? _self.discountFormula : discountFormula // ignore: cast_nullable_to_non_nullable
as String?,discountPercent: freezed == discountPercent ? _self.discountPercent : discountPercent // ignore: cast_nullable_to_non_nullable
as num?,discountAmount: freezed == discountAmount ? _self.discountAmount : discountAmount // ignore: cast_nullable_to_non_nullable
as num?,note: freezed == note ? _self.note : note // ignore: cast_nullable_to_non_nullable
as String?,manualDiscountFormula: freezed == manualDiscountFormula ? _self.manualDiscountFormula : manualDiscountFormula // ignore: cast_nullable_to_non_nullable
as String?,promotions: freezed == promotions ? _self.promotions : promotions // ignore: cast_nullable_to_non_nullable
as List<POSAppliedPromotionInput>?,initialDiscountFormula: freezed == initialDiscountFormula ? _self.initialDiscountFormula : initialDiscountFormula // ignore: cast_nullable_to_non_nullable
as String?,initialDiscountSource: freezed == initialDiscountSource ? _self.initialDiscountSource : initialDiscountSource // ignore: cast_nullable_to_non_nullable
as POSInitialDiscountSource?,initialDiscountLabel: freezed == initialDiscountLabel ? _self.initialDiscountLabel : initialDiscountLabel // ignore: cast_nullable_to_non_nullable
as String?,excludesHeaderDiscount: freezed == excludesHeaderDiscount ? _self.excludesHeaderDiscount : excludesHeaderDiscount // ignore: cast_nullable_to_non_nullable
as bool?,salesId: freezed == salesId ? _self.salesId : salesId // ignore: cast_nullable_to_non_nullable
as String?,serialNumbers: freezed == serialNumbers ? _self.serialNumbers : serialNumbers // ignore: cast_nullable_to_non_nullable
as List<POSSerialAssignmentInput>?,parentLineNo: freezed == parentLineNo ? _self.parentLineNo : parentLineNo // ignore: cast_nullable_to_non_nullable
as int?,addonTicketMode: freezed == addonTicketMode ? _self.addonTicketMode : addonTicketMode // ignore: cast_nullable_to_non_nullable
as AddonTicketMode?,menuChoices: freezed == menuChoices ? _self.menuChoices : menuChoices // ignore: cast_nullable_to_non_nullable
as List<MenuChoice>?,activityChargeId: freezed == activityChargeId ? _self.activityChargeId : activityChargeId // ignore: cast_nullable_to_non_nullable
as String?,
  ));
}

}


/// Adds pattern-matching-related methods to [POSCheckoutItemDTO].
extension POSCheckoutItemDTOPatterns on POSCheckoutItemDTO {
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

@optionalTypeArgs TResult maybeMap<TResult extends Object?>(TResult Function( _POSCheckoutItemDTO value)?  $default,{required TResult orElse(),}){
final _that = this;
switch (_that) {
case _POSCheckoutItemDTO() when $default != null:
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

@optionalTypeArgs TResult map<TResult extends Object?>(TResult Function( _POSCheckoutItemDTO value)  $default,){
final _that = this;
switch (_that) {
case _POSCheckoutItemDTO():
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

@optionalTypeArgs TResult? mapOrNull<TResult extends Object?>(TResult? Function( _POSCheckoutItemDTO value)?  $default,){
final _that = this;
switch (_that) {
case _POSCheckoutItemDTO() when $default != null:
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

@optionalTypeArgs TResult maybeWhen<TResult extends Object?>(TResult Function(@JsonKey(name: 'product_id')  String productId, @JsonKey(name: 'unit_id')  String unitId, @JsonKey(name: 'unit_factor')  num? unitFactor,  num quantity,  num price, @JsonKey(name: 'tax_id')  String? taxId, @JsonKey(name: 'discount_formula')  String? discountFormula, @JsonKey(name: 'discount_percent')  num? discountPercent, @JsonKey(name: 'discount_amount')  num? discountAmount,  String? note, @JsonKey(name: 'manual_discount_formula')  String? manualDiscountFormula,  List<POSAppliedPromotionInput>? promotions, @JsonKey(name: 'initial_discount_formula')  String? initialDiscountFormula, @JsonKey(name: 'initial_discount_source')  POSInitialDiscountSource? initialDiscountSource, @JsonKey(name: 'initial_discount_label')  String? initialDiscountLabel, @JsonKey(name: 'excludes_header_discount')  bool? excludesHeaderDiscount, @JsonKey(name: 'sales_id')  String? salesId, @JsonKey(name: 'serial_numbers')  List<POSSerialAssignmentInput>? serialNumbers, @JsonKey(name: 'parent_line_no')  int? parentLineNo, @JsonKey(name: 'addon_ticket_mode', unknownEnumValue: AddonTicketMode.menu)  AddonTicketMode? addonTicketMode, @JsonKey(name: 'menu_choices')  List<MenuChoice>? menuChoices, @JsonKey(name: 'activity_charge_id')  String? activityChargeId)?  $default,{required TResult orElse(),}) {final _that = this;
switch (_that) {
case _POSCheckoutItemDTO() when $default != null:
return $default(_that.productId,_that.unitId,_that.unitFactor,_that.quantity,_that.price,_that.taxId,_that.discountFormula,_that.discountPercent,_that.discountAmount,_that.note,_that.manualDiscountFormula,_that.promotions,_that.initialDiscountFormula,_that.initialDiscountSource,_that.initialDiscountLabel,_that.excludesHeaderDiscount,_that.salesId,_that.serialNumbers,_that.parentLineNo,_that.addonTicketMode,_that.menuChoices,_that.activityChargeId);case _:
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

@optionalTypeArgs TResult when<TResult extends Object?>(TResult Function(@JsonKey(name: 'product_id')  String productId, @JsonKey(name: 'unit_id')  String unitId, @JsonKey(name: 'unit_factor')  num? unitFactor,  num quantity,  num price, @JsonKey(name: 'tax_id')  String? taxId, @JsonKey(name: 'discount_formula')  String? discountFormula, @JsonKey(name: 'discount_percent')  num? discountPercent, @JsonKey(name: 'discount_amount')  num? discountAmount,  String? note, @JsonKey(name: 'manual_discount_formula')  String? manualDiscountFormula,  List<POSAppliedPromotionInput>? promotions, @JsonKey(name: 'initial_discount_formula')  String? initialDiscountFormula, @JsonKey(name: 'initial_discount_source')  POSInitialDiscountSource? initialDiscountSource, @JsonKey(name: 'initial_discount_label')  String? initialDiscountLabel, @JsonKey(name: 'excludes_header_discount')  bool? excludesHeaderDiscount, @JsonKey(name: 'sales_id')  String? salesId, @JsonKey(name: 'serial_numbers')  List<POSSerialAssignmentInput>? serialNumbers, @JsonKey(name: 'parent_line_no')  int? parentLineNo, @JsonKey(name: 'addon_ticket_mode', unknownEnumValue: AddonTicketMode.menu)  AddonTicketMode? addonTicketMode, @JsonKey(name: 'menu_choices')  List<MenuChoice>? menuChoices, @JsonKey(name: 'activity_charge_id')  String? activityChargeId)  $default,) {final _that = this;
switch (_that) {
case _POSCheckoutItemDTO():
return $default(_that.productId,_that.unitId,_that.unitFactor,_that.quantity,_that.price,_that.taxId,_that.discountFormula,_that.discountPercent,_that.discountAmount,_that.note,_that.manualDiscountFormula,_that.promotions,_that.initialDiscountFormula,_that.initialDiscountSource,_that.initialDiscountLabel,_that.excludesHeaderDiscount,_that.salesId,_that.serialNumbers,_that.parentLineNo,_that.addonTicketMode,_that.menuChoices,_that.activityChargeId);case _:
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

@optionalTypeArgs TResult? whenOrNull<TResult extends Object?>(TResult? Function(@JsonKey(name: 'product_id')  String productId, @JsonKey(name: 'unit_id')  String unitId, @JsonKey(name: 'unit_factor')  num? unitFactor,  num quantity,  num price, @JsonKey(name: 'tax_id')  String? taxId, @JsonKey(name: 'discount_formula')  String? discountFormula, @JsonKey(name: 'discount_percent')  num? discountPercent, @JsonKey(name: 'discount_amount')  num? discountAmount,  String? note, @JsonKey(name: 'manual_discount_formula')  String? manualDiscountFormula,  List<POSAppliedPromotionInput>? promotions, @JsonKey(name: 'initial_discount_formula')  String? initialDiscountFormula, @JsonKey(name: 'initial_discount_source')  POSInitialDiscountSource? initialDiscountSource, @JsonKey(name: 'initial_discount_label')  String? initialDiscountLabel, @JsonKey(name: 'excludes_header_discount')  bool? excludesHeaderDiscount, @JsonKey(name: 'sales_id')  String? salesId, @JsonKey(name: 'serial_numbers')  List<POSSerialAssignmentInput>? serialNumbers, @JsonKey(name: 'parent_line_no')  int? parentLineNo, @JsonKey(name: 'addon_ticket_mode', unknownEnumValue: AddonTicketMode.menu)  AddonTicketMode? addonTicketMode, @JsonKey(name: 'menu_choices')  List<MenuChoice>? menuChoices, @JsonKey(name: 'activity_charge_id')  String? activityChargeId)?  $default,) {final _that = this;
switch (_that) {
case _POSCheckoutItemDTO() when $default != null:
return $default(_that.productId,_that.unitId,_that.unitFactor,_that.quantity,_that.price,_that.taxId,_that.discountFormula,_that.discountPercent,_that.discountAmount,_that.note,_that.manualDiscountFormula,_that.promotions,_that.initialDiscountFormula,_that.initialDiscountSource,_that.initialDiscountLabel,_that.excludesHeaderDiscount,_that.salesId,_that.serialNumbers,_that.parentLineNo,_that.addonTicketMode,_that.menuChoices,_that.activityChargeId);case _:
  return null;

}
}

}

/// @nodoc

@JsonSerializable(includeIfNull: false, explicitToJson: true)
class _POSCheckoutItemDTO implements POSCheckoutItemDTO {
  const _POSCheckoutItemDTO({@JsonKey(name: 'product_id') required this.productId, @JsonKey(name: 'unit_id') required this.unitId, @JsonKey(name: 'unit_factor') this.unitFactor, required this.quantity, required this.price, @JsonKey(name: 'tax_id') this.taxId, @JsonKey(name: 'discount_formula') this.discountFormula, @JsonKey(name: 'discount_percent') this.discountPercent, @JsonKey(name: 'discount_amount') this.discountAmount, this.note, @JsonKey(name: 'manual_discount_formula') this.manualDiscountFormula,  List<POSAppliedPromotionInput>? promotions, @JsonKey(name: 'initial_discount_formula') this.initialDiscountFormula, @JsonKey(name: 'initial_discount_source') this.initialDiscountSource, @JsonKey(name: 'initial_discount_label') this.initialDiscountLabel, @JsonKey(name: 'excludes_header_discount') this.excludesHeaderDiscount, @JsonKey(name: 'sales_id') this.salesId, @JsonKey(name: 'serial_numbers')  List<POSSerialAssignmentInput>? serialNumbers, @JsonKey(name: 'parent_line_no') this.parentLineNo, @JsonKey(name: 'addon_ticket_mode', unknownEnumValue: AddonTicketMode.menu) this.addonTicketMode, @JsonKey(name: 'menu_choices')  List<MenuChoice>? menuChoices, @JsonKey(name: 'activity_charge_id') this.activityChargeId}): _promotions = promotions,_serialNumbers = serialNumbers,_menuChoices = menuChoices;
  factory _POSCheckoutItemDTO.fromJson(Map<String, dynamic> json) => _$POSCheckoutItemDTOFromJson(json);

@override@JsonKey(name: 'product_id') final  String productId;
@override@JsonKey(name: 'unit_id') final  String unitId;
/// How many of the product's own unit one [unitId] holds. Sent only for another unit than the
/// product's own; the server refuses the sale when its own content differs.
@override@JsonKey(name: 'unit_factor') final  num? unitFactor;
@override final  num quantity;
@override final  num price;
@override@JsonKey(name: 'tax_id') final  String? taxId;
/// Canonical tiered formula ("10+5", "2+#500"). Replaces the percent and amount below when
/// set.
@override@JsonKey(name: 'discount_formula') final  String? discountFormula;
@override@JsonKey(name: 'discount_percent') final  num? discountPercent;
@override@JsonKey(name: 'discount_amount') final  num? discountAmount;
/// Free text for the kitchen, at most 200 characters; the server stores blank as none.
@override final  String? note;
/// The non-promotion part of the line discount: the starting discount, then the cashier's
/// own step. Sent with [promotions] (or alone on a line with a starting discount): the
/// server then prices the line from the promotion formulas followed by this, and ignores
/// the three fields above. A line with neither keeps the old payload.
@override@JsonKey(name: 'manual_discount_formula') final  String? manualDiscountFormula;
/// The line promotions, in the order they apply.
 final  List<POSAppliedPromotionInput>? _promotions;
/// The line promotions, in the order they apply.
@override List<POSAppliedPromotionInput>? get promotions {
  final value = _promotions;
  if (value == null) return null;
  if (_promotions is EqualUnmodifiableListView) return _promotions;
  // ignore: implicit_dynamic_type
  return EqualUnmodifiableListView(value);
}

/// The starting discount alone (canonical), where it came from and the name the receipt
/// shows.
@override@JsonKey(name: 'initial_discount_formula') final  String? initialDiscountFormula;
@override@JsonKey(name: 'initial_discount_source') final  POSInitialDiscountSource? initialDiscountSource;
@override@JsonKey(name: 'initial_discount_label') final  String? initialDiscountLabel;
/// The line holds a promotion that does not allow other discounts: the bill discount skips
/// it.
@override@JsonKey(name: 'excludes_header_discount') final  bool? excludesHeaderDiscount;
/// This line's own salesperson (Komisi Sales). Absent: the line follows the bill's
/// `sales_id`. Before [serialNumbers], so a line without numbers keeps the payload it had.
@override@JsonKey(name: 'sales_id') final  String? salesId;
/// The numbers sold on the line. Null: the key is not written (a product without numbers,
/// or the add-on off). `[]`: written, so the server knows the till knows numbers and the
/// line has none. Only the add-on fields come after it: the payload of a line without numbers
/// must stay what it was.
 final  List<POSSerialAssignmentInput>? _serialNumbers;
/// The numbers sold on the line. Null: the key is not written (a product without numbers,
/// or the add-on off). `[]`: written, so the server knows the till knows numbers and the
/// line has none. Only the add-on fields come after it: the payload of a line without numbers
/// must stay what it was.
@override@JsonKey(name: 'serial_numbers') List<POSSerialAssignmentInput>? get serialNumbers {
  final value = _serialNumbers;
  if (value == null) return null;
  if (_serialNumbers is EqualUnmodifiableListView) return _serialNumbers;
  // ignore: implicit_dynamic_type
  return EqualUnmodifiableListView(value);
}

/// The 1-based place in `items` of the menu this add-on belongs to. Only on an add-on, and
/// so is [addonTicketMode], the kitchen ticket it prints on.
@override@JsonKey(name: 'parent_line_no') final  int? parentLineNo;
@override@JsonKey(name: 'addon_ticket_mode', unknownEnumValue: AddonTicketMode.menu) final  AddonTicketMode? addonTicketMode;
/// The text choices of a menu, at most 30.
 final  List<MenuChoice>? _menuChoices;
/// The text choices of a menu, at most 30.
@override@JsonKey(name: 'menu_choices') List<MenuChoice>? get menuChoices {
  final value = _menuChoices;
  if (value == null) return null;
  if (_menuChoices is EqualUnmodifiableListView) return _menuChoices;
  // ignore: implicit_dynamic_type
  return EqualUnmodifiableListView(value);
}

/// The worker's bill this line pays. Absent on a line the cashier rang up.
@override@JsonKey(name: 'activity_charge_id') final  String? activityChargeId;

/// Create a copy of POSCheckoutItemDTO
/// with the given fields replaced by the non-null parameter values.
@override @JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
_$POSCheckoutItemDTOCopyWith<_POSCheckoutItemDTO> get copyWith => __$POSCheckoutItemDTOCopyWithImpl<_POSCheckoutItemDTO>(this, _$identity);

@override
Map<String, dynamic> toJson() {
  return _$POSCheckoutItemDTOToJson(this, );
}

@override
bool operator ==(Object other) {
    return identical(this, other) || (other.runtimeType == runtimeType&&other is _POSCheckoutItemDTO&&(identical(other.productId, productId) || other.productId == productId)&&(identical(other.unitId, unitId) || other.unitId == unitId)&&(identical(other.unitFactor, unitFactor) || other.unitFactor == unitFactor)&&(identical(other.quantity, quantity) || other.quantity == quantity)&&(identical(other.price, price) || other.price == price)&&(identical(other.taxId, taxId) || other.taxId == taxId)&&(identical(other.discountFormula, discountFormula) || other.discountFormula == discountFormula)&&(identical(other.discountPercent, discountPercent) || other.discountPercent == discountPercent)&&(identical(other.discountAmount, discountAmount) || other.discountAmount == discountAmount)&&(identical(other.note, note) || other.note == note)&&(identical(other.manualDiscountFormula, manualDiscountFormula) || other.manualDiscountFormula == manualDiscountFormula)&&const DeepCollectionEquality().equals(other.promotions, _promotions)&&(identical(other.initialDiscountFormula, initialDiscountFormula) || other.initialDiscountFormula == initialDiscountFormula)&&(identical(other.initialDiscountSource, initialDiscountSource) || other.initialDiscountSource == initialDiscountSource)&&(identical(other.initialDiscountLabel, initialDiscountLabel) || other.initialDiscountLabel == initialDiscountLabel)&&(identical(other.excludesHeaderDiscount, excludesHeaderDiscount) || other.excludesHeaderDiscount == excludesHeaderDiscount)&&(identical(other.salesId, salesId) || other.salesId == salesId)&&const DeepCollectionEquality().equals(other.serialNumbers, _serialNumbers)&&(identical(other.parentLineNo, parentLineNo) || other.parentLineNo == parentLineNo)&&(identical(other.addonTicketMode, addonTicketMode) || other.addonTicketMode == addonTicketMode)&&const DeepCollectionEquality().equals(other.menuChoices, _menuChoices)&&(identical(other.activityChargeId, activityChargeId) || other.activityChargeId == activityChargeId));
}

@JsonKey(includeFromJson: false, includeToJson: false)
@override
int get hashCode {
    return Object.hashAll([runtimeType,productId,unitId,unitFactor,quantity,price,taxId,discountFormula,discountPercent,discountAmount,note,manualDiscountFormula,const DeepCollectionEquality().hash(_promotions),initialDiscountFormula,initialDiscountSource,initialDiscountLabel,excludesHeaderDiscount,salesId,const DeepCollectionEquality().hash(_serialNumbers),parentLineNo,addonTicketMode,const DeepCollectionEquality().hash(_menuChoices),activityChargeId]);
}

@override
String toString() {
    return 'POSCheckoutItemDTO(productId: $productId, unitId: $unitId, unitFactor: $unitFactor, quantity: $quantity, price: $price, taxId: $taxId, discountFormula: $discountFormula, discountPercent: $discountPercent, discountAmount: $discountAmount, note: $note, manualDiscountFormula: $manualDiscountFormula, promotions: $promotions, initialDiscountFormula: $initialDiscountFormula, initialDiscountSource: $initialDiscountSource, initialDiscountLabel: $initialDiscountLabel, excludesHeaderDiscount: $excludesHeaderDiscount, salesId: $salesId, serialNumbers: $serialNumbers, parentLineNo: $parentLineNo, addonTicketMode: $addonTicketMode, menuChoices: $menuChoices, activityChargeId: $activityChargeId)';
}


}

/// @nodoc
abstract mixin class _$POSCheckoutItemDTOCopyWith<$Res> implements $POSCheckoutItemDTOCopyWith<$Res> {
  factory _$POSCheckoutItemDTOCopyWith(_POSCheckoutItemDTO value, $Res Function(_POSCheckoutItemDTO) _then) = __$POSCheckoutItemDTOCopyWithImpl;
@override @useResult
$Res call({
@JsonKey(name: 'product_id') String productId,@JsonKey(name: 'unit_id') String unitId,@JsonKey(name: 'unit_factor') num? unitFactor, num quantity, num price,@JsonKey(name: 'tax_id') String? taxId,@JsonKey(name: 'discount_formula') String? discountFormula,@JsonKey(name: 'discount_percent') num? discountPercent,@JsonKey(name: 'discount_amount') num? discountAmount, String? note,@JsonKey(name: 'manual_discount_formula') String? manualDiscountFormula, List<POSAppliedPromotionInput>? promotions,@JsonKey(name: 'initial_discount_formula') String? initialDiscountFormula,@JsonKey(name: 'initial_discount_source') POSInitialDiscountSource? initialDiscountSource,@JsonKey(name: 'initial_discount_label') String? initialDiscountLabel,@JsonKey(name: 'excludes_header_discount') bool? excludesHeaderDiscount,@JsonKey(name: 'sales_id') String? salesId,@JsonKey(name: 'serial_numbers') List<POSSerialAssignmentInput>? serialNumbers,@JsonKey(name: 'parent_line_no') int? parentLineNo,@JsonKey(name: 'addon_ticket_mode', unknownEnumValue: AddonTicketMode.menu) AddonTicketMode? addonTicketMode,@JsonKey(name: 'menu_choices') List<MenuChoice>? menuChoices,@JsonKey(name: 'activity_charge_id') String? activityChargeId
});




}
/// @nodoc
class __$POSCheckoutItemDTOCopyWithImpl<$Res>
    implements _$POSCheckoutItemDTOCopyWith<$Res> {
  __$POSCheckoutItemDTOCopyWithImpl(this._self, this._then);

  final _POSCheckoutItemDTO _self;
  final $Res Function(_POSCheckoutItemDTO) _then;

/// Create a copy of POSCheckoutItemDTO
/// with the given fields replaced by the non-null parameter values.
@override @pragma('vm:prefer-inline') $Res call({Object? productId = null,Object? unitId = null,Object? unitFactor = freezed,Object? quantity = null,Object? price = null,Object? taxId = freezed,Object? discountFormula = freezed,Object? discountPercent = freezed,Object? discountAmount = freezed,Object? note = freezed,Object? manualDiscountFormula = freezed,Object? promotions = freezed,Object? initialDiscountFormula = freezed,Object? initialDiscountSource = freezed,Object? initialDiscountLabel = freezed,Object? excludesHeaderDiscount = freezed,Object? salesId = freezed,Object? serialNumbers = freezed,Object? parentLineNo = freezed,Object? addonTicketMode = freezed,Object? menuChoices = freezed,Object? activityChargeId = freezed,}) {
  return _then(_POSCheckoutItemDTO(
productId: null == productId ? _self.productId : productId // ignore: cast_nullable_to_non_nullable
as String,unitId: null == unitId ? _self.unitId : unitId // ignore: cast_nullable_to_non_nullable
as String,unitFactor: freezed == unitFactor ? _self.unitFactor : unitFactor // ignore: cast_nullable_to_non_nullable
as num?,quantity: null == quantity ? _self.quantity : quantity // ignore: cast_nullable_to_non_nullable
as num,price: null == price ? _self.price : price // ignore: cast_nullable_to_non_nullable
as num,taxId: freezed == taxId ? _self.taxId : taxId // ignore: cast_nullable_to_non_nullable
as String?,discountFormula: freezed == discountFormula ? _self.discountFormula : discountFormula // ignore: cast_nullable_to_non_nullable
as String?,discountPercent: freezed == discountPercent ? _self.discountPercent : discountPercent // ignore: cast_nullable_to_non_nullable
as num?,discountAmount: freezed == discountAmount ? _self.discountAmount : discountAmount // ignore: cast_nullable_to_non_nullable
as num?,note: freezed == note ? _self.note : note // ignore: cast_nullable_to_non_nullable
as String?,manualDiscountFormula: freezed == manualDiscountFormula ? _self.manualDiscountFormula : manualDiscountFormula // ignore: cast_nullable_to_non_nullable
as String?,promotions: freezed == promotions ? _self._promotions : promotions // ignore: cast_nullable_to_non_nullable
as List<POSAppliedPromotionInput>?,initialDiscountFormula: freezed == initialDiscountFormula ? _self.initialDiscountFormula : initialDiscountFormula // ignore: cast_nullable_to_non_nullable
as String?,initialDiscountSource: freezed == initialDiscountSource ? _self.initialDiscountSource : initialDiscountSource // ignore: cast_nullable_to_non_nullable
as POSInitialDiscountSource?,initialDiscountLabel: freezed == initialDiscountLabel ? _self.initialDiscountLabel : initialDiscountLabel // ignore: cast_nullable_to_non_nullable
as String?,excludesHeaderDiscount: freezed == excludesHeaderDiscount ? _self.excludesHeaderDiscount : excludesHeaderDiscount // ignore: cast_nullable_to_non_nullable
as bool?,salesId: freezed == salesId ? _self.salesId : salesId // ignore: cast_nullable_to_non_nullable
as String?,serialNumbers: freezed == serialNumbers ? _self._serialNumbers : serialNumbers // ignore: cast_nullable_to_non_nullable
as List<POSSerialAssignmentInput>?,parentLineNo: freezed == parentLineNo ? _self.parentLineNo : parentLineNo // ignore: cast_nullable_to_non_nullable
as int?,addonTicketMode: freezed == addonTicketMode ? _self.addonTicketMode : addonTicketMode // ignore: cast_nullable_to_non_nullable
as AddonTicketMode?,menuChoices: freezed == menuChoices ? _self._menuChoices : menuChoices // ignore: cast_nullable_to_non_nullable
as List<MenuChoice>?,activityChargeId: freezed == activityChargeId ? _self.activityChargeId : activityChargeId // ignore: cast_nullable_to_non_nullable
as String?,
  ));
}


}


/// @nodoc
mixin _$POSCheckoutDTO {

@JsonKey(name: 'outlet_id') String get outletId;@JsonKey(name: 'transaction_date') String get transactionDate; List<POSCheckoutItemDTO> get items; List<POSTenderDTO> get payments;/// Omitted when the company runs without shifts: the server reuses the caller's open
/// shift at the outlet, or opens one.
@JsonKey(name: 'shift_id') String? get shiftId;@JsonKey(name: 'customer_id') String? get customerId;@JsonKey(name: 'discount_amount') num? get discountAmount;/// 0-100. When above 0 the server computes the discount itself from subtotal + tax and
/// ignores [discountAmount].
@JsonKey(name: 'discount_percent') num? get discountPercent; String? get notes;@JsonKey(name: 'table_number') String? get tableNumber;@JsonKey(name: 'queue_number') String? get queueNumber;@JsonKey(name: 'client_ref') String? get clientRef;@JsonKey(name: 'paid_at') String? get paidAt;/// The sales channel of the cart. Absent: the outlet's default channel, else Langsung (an
/// older device never sends it).
@JsonKey(name: 'sales_channel_id') String? get salesChannelId;/// The salesperson of the whole bill (Komisi Sales). Absent: no salesperson. Ignored
/// while the add-on is off, so the till leaves the key off then.
@JsonKey(name: 'sales_id') String? get salesId;/// The activity item the sale is paid for; the server links the sale to it. Absent: none.
@JsonKey(name: 'activity_item_id') String? get activityItemId;/// The workers' bills a cashier with the right took off the sale for good. Absent: none.
@JsonKey(name: 'removed_charge_ids') List<String>? get removedChargeIds;/// The transaction promotions, in order; the server works out their amounts.
 List<POSAppliedPromotionInput>? get promotions;/// Promotions taken off and starting discounts changed at the till, for the sale's activity
/// log (at most 50).
@JsonKey(name: 'discount_overrides') List<POSDiscountOverride>? get discountOverrides;/// True only when the offline queue sends the sale again and it carries something the server
/// may drop (numbers, a salesperson, an activity item or its bills): the money is taken, so what the server
/// cannot take is dropped and reported instead of refusing the sale. Null (never false)
/// otherwise, so the key stays off the wire.
@JsonKey(name: 'from_queue') bool? get fromQueue;
/// Create a copy of POSCheckoutDTO
/// with the given fields replaced by the non-null parameter values.
@JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
$POSCheckoutDTOCopyWith<POSCheckoutDTO> get copyWith => _$POSCheckoutDTOCopyWithImpl<POSCheckoutDTO>(this as POSCheckoutDTO, _$identity);

  /// Serializes this POSCheckoutDTO to a JSON map.
  Map<String, dynamic> toJson();


@override
bool operator ==(Object other) {
  final _this = this as POSCheckoutDTO;
  return identical(this, other) || (other.runtimeType == runtimeType&&other is POSCheckoutDTO&&(identical(other.outletId, _this.outletId) || other.outletId == _this.outletId)&&(identical(other.transactionDate, _this.transactionDate) || other.transactionDate == _this.transactionDate)&&const DeepCollectionEquality().equals(other.items, _this.items)&&const DeepCollectionEquality().equals(other.payments, _this.payments)&&(identical(other.shiftId, _this.shiftId) || other.shiftId == _this.shiftId)&&(identical(other.customerId, _this.customerId) || other.customerId == _this.customerId)&&(identical(other.discountAmount, _this.discountAmount) || other.discountAmount == _this.discountAmount)&&(identical(other.discountPercent, _this.discountPercent) || other.discountPercent == _this.discountPercent)&&(identical(other.notes, _this.notes) || other.notes == _this.notes)&&(identical(other.tableNumber, _this.tableNumber) || other.tableNumber == _this.tableNumber)&&(identical(other.queueNumber, _this.queueNumber) || other.queueNumber == _this.queueNumber)&&(identical(other.clientRef, _this.clientRef) || other.clientRef == _this.clientRef)&&(identical(other.paidAt, _this.paidAt) || other.paidAt == _this.paidAt)&&(identical(other.salesChannelId, _this.salesChannelId) || other.salesChannelId == _this.salesChannelId)&&(identical(other.salesId, _this.salesId) || other.salesId == _this.salesId)&&(identical(other.activityItemId, _this.activityItemId) || other.activityItemId == _this.activityItemId)&&const DeepCollectionEquality().equals(other.removedChargeIds, _this.removedChargeIds)&&const DeepCollectionEquality().equals(other.promotions, _this.promotions)&&const DeepCollectionEquality().equals(other.discountOverrides, _this.discountOverrides)&&(identical(other.fromQueue, _this.fromQueue) || other.fromQueue == _this.fromQueue));
}

@JsonKey(includeFromJson: false, includeToJson: false)
@override
int get hashCode {
  final _this = this as POSCheckoutDTO;
  return Object.hashAll([runtimeType,_this.outletId,_this.transactionDate,const DeepCollectionEquality().hash(_this.items),const DeepCollectionEquality().hash(_this.payments),_this.shiftId,_this.customerId,_this.discountAmount,_this.discountPercent,_this.notes,_this.tableNumber,_this.queueNumber,_this.clientRef,_this.paidAt,_this.salesChannelId,_this.salesId,_this.activityItemId,const DeepCollectionEquality().hash(_this.removedChargeIds),const DeepCollectionEquality().hash(_this.promotions),const DeepCollectionEquality().hash(_this.discountOverrides),_this.fromQueue]);
}

@override
String toString() {
  final _this = this as POSCheckoutDTO;
  return 'POSCheckoutDTO(outletId: ${_this.outletId}, transactionDate: ${_this.transactionDate}, items: ${_this.items}, payments: ${_this.payments}, shiftId: ${_this.shiftId}, customerId: ${_this.customerId}, discountAmount: ${_this.discountAmount}, discountPercent: ${_this.discountPercent}, notes: ${_this.notes}, tableNumber: ${_this.tableNumber}, queueNumber: ${_this.queueNumber}, clientRef: ${_this.clientRef}, paidAt: ${_this.paidAt}, salesChannelId: ${_this.salesChannelId}, salesId: ${_this.salesId}, activityItemId: ${_this.activityItemId}, removedChargeIds: ${_this.removedChargeIds}, promotions: ${_this.promotions}, discountOverrides: ${_this.discountOverrides}, fromQueue: ${_this.fromQueue})';
}


}

/// @nodoc
abstract mixin class $POSCheckoutDTOCopyWith<$Res>  {
  factory $POSCheckoutDTOCopyWith(POSCheckoutDTO value, $Res Function(POSCheckoutDTO) _then) = _$POSCheckoutDTOCopyWithImpl;
@useResult
$Res call({
@JsonKey(name: 'outlet_id') String outletId,@JsonKey(name: 'transaction_date') String transactionDate, List<POSCheckoutItemDTO> items, List<POSTenderDTO> payments,@JsonKey(name: 'shift_id') String? shiftId,@JsonKey(name: 'customer_id') String? customerId,@JsonKey(name: 'discount_amount') num? discountAmount,@JsonKey(name: 'discount_percent') num? discountPercent, String? notes,@JsonKey(name: 'table_number') String? tableNumber,@JsonKey(name: 'queue_number') String? queueNumber,@JsonKey(name: 'client_ref') String? clientRef,@JsonKey(name: 'paid_at') String? paidAt,@JsonKey(name: 'sales_channel_id') String? salesChannelId,@JsonKey(name: 'sales_id') String? salesId,@JsonKey(name: 'activity_item_id') String? activityItemId,@JsonKey(name: 'removed_charge_ids') List<String>? removedChargeIds, List<POSAppliedPromotionInput>? promotions,@JsonKey(name: 'discount_overrides') List<POSDiscountOverride>? discountOverrides,@JsonKey(name: 'from_queue') bool? fromQueue
});




}
/// @nodoc
class _$POSCheckoutDTOCopyWithImpl<$Res>
    implements $POSCheckoutDTOCopyWith<$Res> {
  _$POSCheckoutDTOCopyWithImpl(this._self, this._then);

  final POSCheckoutDTO _self;
  final $Res Function(POSCheckoutDTO) _then;

/// Create a copy of POSCheckoutDTO
/// with the given fields replaced by the non-null parameter values.
@pragma('vm:prefer-inline') @override $Res call({Object? outletId = null,Object? transactionDate = null,Object? items = null,Object? payments = null,Object? shiftId = freezed,Object? customerId = freezed,Object? discountAmount = freezed,Object? discountPercent = freezed,Object? notes = freezed,Object? tableNumber = freezed,Object? queueNumber = freezed,Object? clientRef = freezed,Object? paidAt = freezed,Object? salesChannelId = freezed,Object? salesId = freezed,Object? activityItemId = freezed,Object? removedChargeIds = freezed,Object? promotions = freezed,Object? discountOverrides = freezed,Object? fromQueue = freezed,}) {
  return _then(POSCheckoutDTO(
outletId: null == outletId ? _self.outletId : outletId // ignore: cast_nullable_to_non_nullable
as String,transactionDate: null == transactionDate ? _self.transactionDate : transactionDate // ignore: cast_nullable_to_non_nullable
as String,items: null == items ? _self.items : items // ignore: cast_nullable_to_non_nullable
as List<POSCheckoutItemDTO>,payments: null == payments ? _self.payments : payments // ignore: cast_nullable_to_non_nullable
as List<POSTenderDTO>,shiftId: freezed == shiftId ? _self.shiftId : shiftId // ignore: cast_nullable_to_non_nullable
as String?,customerId: freezed == customerId ? _self.customerId : customerId // ignore: cast_nullable_to_non_nullable
as String?,discountAmount: freezed == discountAmount ? _self.discountAmount : discountAmount // ignore: cast_nullable_to_non_nullable
as num?,discountPercent: freezed == discountPercent ? _self.discountPercent : discountPercent // ignore: cast_nullable_to_non_nullable
as num?,notes: freezed == notes ? _self.notes : notes // ignore: cast_nullable_to_non_nullable
as String?,tableNumber: freezed == tableNumber ? _self.tableNumber : tableNumber // ignore: cast_nullable_to_non_nullable
as String?,queueNumber: freezed == queueNumber ? _self.queueNumber : queueNumber // ignore: cast_nullable_to_non_nullable
as String?,clientRef: freezed == clientRef ? _self.clientRef : clientRef // ignore: cast_nullable_to_non_nullable
as String?,paidAt: freezed == paidAt ? _self.paidAt : paidAt // ignore: cast_nullable_to_non_nullable
as String?,salesChannelId: freezed == salesChannelId ? _self.salesChannelId : salesChannelId // ignore: cast_nullable_to_non_nullable
as String?,salesId: freezed == salesId ? _self.salesId : salesId // ignore: cast_nullable_to_non_nullable
as String?,activityItemId: freezed == activityItemId ? _self.activityItemId : activityItemId // ignore: cast_nullable_to_non_nullable
as String?,removedChargeIds: freezed == removedChargeIds ? _self.removedChargeIds : removedChargeIds // ignore: cast_nullable_to_non_nullable
as List<String>?,promotions: freezed == promotions ? _self.promotions : promotions // ignore: cast_nullable_to_non_nullable
as List<POSAppliedPromotionInput>?,discountOverrides: freezed == discountOverrides ? _self.discountOverrides : discountOverrides // ignore: cast_nullable_to_non_nullable
as List<POSDiscountOverride>?,fromQueue: freezed == fromQueue ? _self.fromQueue : fromQueue // ignore: cast_nullable_to_non_nullable
as bool?,
  ));
}

}


/// Adds pattern-matching-related methods to [POSCheckoutDTO].
extension POSCheckoutDTOPatterns on POSCheckoutDTO {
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

@optionalTypeArgs TResult maybeMap<TResult extends Object?>(TResult Function( _POSCheckoutDTO value)?  $default,{required TResult orElse(),}){
final _that = this;
switch (_that) {
case _POSCheckoutDTO() when $default != null:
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

@optionalTypeArgs TResult map<TResult extends Object?>(TResult Function( _POSCheckoutDTO value)  $default,){
final _that = this;
switch (_that) {
case _POSCheckoutDTO():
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

@optionalTypeArgs TResult? mapOrNull<TResult extends Object?>(TResult? Function( _POSCheckoutDTO value)?  $default,){
final _that = this;
switch (_that) {
case _POSCheckoutDTO() when $default != null:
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

@optionalTypeArgs TResult maybeWhen<TResult extends Object?>(TResult Function(@JsonKey(name: 'outlet_id')  String outletId, @JsonKey(name: 'transaction_date')  String transactionDate,  List<POSCheckoutItemDTO> items,  List<POSTenderDTO> payments, @JsonKey(name: 'shift_id')  String? shiftId, @JsonKey(name: 'customer_id')  String? customerId, @JsonKey(name: 'discount_amount')  num? discountAmount, @JsonKey(name: 'discount_percent')  num? discountPercent,  String? notes, @JsonKey(name: 'table_number')  String? tableNumber, @JsonKey(name: 'queue_number')  String? queueNumber, @JsonKey(name: 'client_ref')  String? clientRef, @JsonKey(name: 'paid_at')  String? paidAt, @JsonKey(name: 'sales_channel_id')  String? salesChannelId, @JsonKey(name: 'sales_id')  String? salesId, @JsonKey(name: 'activity_item_id')  String? activityItemId, @JsonKey(name: 'removed_charge_ids')  List<String>? removedChargeIds,  List<POSAppliedPromotionInput>? promotions, @JsonKey(name: 'discount_overrides')  List<POSDiscountOverride>? discountOverrides, @JsonKey(name: 'from_queue')  bool? fromQueue)?  $default,{required TResult orElse(),}) {final _that = this;
switch (_that) {
case _POSCheckoutDTO() when $default != null:
return $default(_that.outletId,_that.transactionDate,_that.items,_that.payments,_that.shiftId,_that.customerId,_that.discountAmount,_that.discountPercent,_that.notes,_that.tableNumber,_that.queueNumber,_that.clientRef,_that.paidAt,_that.salesChannelId,_that.salesId,_that.activityItemId,_that.removedChargeIds,_that.promotions,_that.discountOverrides,_that.fromQueue);case _:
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

@optionalTypeArgs TResult when<TResult extends Object?>(TResult Function(@JsonKey(name: 'outlet_id')  String outletId, @JsonKey(name: 'transaction_date')  String transactionDate,  List<POSCheckoutItemDTO> items,  List<POSTenderDTO> payments, @JsonKey(name: 'shift_id')  String? shiftId, @JsonKey(name: 'customer_id')  String? customerId, @JsonKey(name: 'discount_amount')  num? discountAmount, @JsonKey(name: 'discount_percent')  num? discountPercent,  String? notes, @JsonKey(name: 'table_number')  String? tableNumber, @JsonKey(name: 'queue_number')  String? queueNumber, @JsonKey(name: 'client_ref')  String? clientRef, @JsonKey(name: 'paid_at')  String? paidAt, @JsonKey(name: 'sales_channel_id')  String? salesChannelId, @JsonKey(name: 'sales_id')  String? salesId, @JsonKey(name: 'activity_item_id')  String? activityItemId, @JsonKey(name: 'removed_charge_ids')  List<String>? removedChargeIds,  List<POSAppliedPromotionInput>? promotions, @JsonKey(name: 'discount_overrides')  List<POSDiscountOverride>? discountOverrides, @JsonKey(name: 'from_queue')  bool? fromQueue)  $default,) {final _that = this;
switch (_that) {
case _POSCheckoutDTO():
return $default(_that.outletId,_that.transactionDate,_that.items,_that.payments,_that.shiftId,_that.customerId,_that.discountAmount,_that.discountPercent,_that.notes,_that.tableNumber,_that.queueNumber,_that.clientRef,_that.paidAt,_that.salesChannelId,_that.salesId,_that.activityItemId,_that.removedChargeIds,_that.promotions,_that.discountOverrides,_that.fromQueue);case _:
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

@optionalTypeArgs TResult? whenOrNull<TResult extends Object?>(TResult? Function(@JsonKey(name: 'outlet_id')  String outletId, @JsonKey(name: 'transaction_date')  String transactionDate,  List<POSCheckoutItemDTO> items,  List<POSTenderDTO> payments, @JsonKey(name: 'shift_id')  String? shiftId, @JsonKey(name: 'customer_id')  String? customerId, @JsonKey(name: 'discount_amount')  num? discountAmount, @JsonKey(name: 'discount_percent')  num? discountPercent,  String? notes, @JsonKey(name: 'table_number')  String? tableNumber, @JsonKey(name: 'queue_number')  String? queueNumber, @JsonKey(name: 'client_ref')  String? clientRef, @JsonKey(name: 'paid_at')  String? paidAt, @JsonKey(name: 'sales_channel_id')  String? salesChannelId, @JsonKey(name: 'sales_id')  String? salesId, @JsonKey(name: 'activity_item_id')  String? activityItemId, @JsonKey(name: 'removed_charge_ids')  List<String>? removedChargeIds,  List<POSAppliedPromotionInput>? promotions, @JsonKey(name: 'discount_overrides')  List<POSDiscountOverride>? discountOverrides, @JsonKey(name: 'from_queue')  bool? fromQueue)?  $default,) {final _that = this;
switch (_that) {
case _POSCheckoutDTO() when $default != null:
return $default(_that.outletId,_that.transactionDate,_that.items,_that.payments,_that.shiftId,_that.customerId,_that.discountAmount,_that.discountPercent,_that.notes,_that.tableNumber,_that.queueNumber,_that.clientRef,_that.paidAt,_that.salesChannelId,_that.salesId,_that.activityItemId,_that.removedChargeIds,_that.promotions,_that.discountOverrides,_that.fromQueue);case _:
  return null;

}
}

}

/// @nodoc

@JsonSerializable(includeIfNull: false, explicitToJson: true)
class _POSCheckoutDTO implements POSCheckoutDTO {
  const _POSCheckoutDTO({@JsonKey(name: 'outlet_id') required this.outletId, @JsonKey(name: 'transaction_date') required this.transactionDate, required  List<POSCheckoutItemDTO> items, required  List<POSTenderDTO> payments, @JsonKey(name: 'shift_id') this.shiftId, @JsonKey(name: 'customer_id') this.customerId, @JsonKey(name: 'discount_amount') this.discountAmount, @JsonKey(name: 'discount_percent') this.discountPercent, this.notes, @JsonKey(name: 'table_number') this.tableNumber, @JsonKey(name: 'queue_number') this.queueNumber, @JsonKey(name: 'client_ref') this.clientRef, @JsonKey(name: 'paid_at') this.paidAt, @JsonKey(name: 'sales_channel_id') this.salesChannelId, @JsonKey(name: 'sales_id') this.salesId, @JsonKey(name: 'activity_item_id') this.activityItemId, @JsonKey(name: 'removed_charge_ids')  List<String>? removedChargeIds,  List<POSAppliedPromotionInput>? promotions, @JsonKey(name: 'discount_overrides')  List<POSDiscountOverride>? discountOverrides, @JsonKey(name: 'from_queue') this.fromQueue}): _items = items,_payments = payments,_removedChargeIds = removedChargeIds,_promotions = promotions,_discountOverrides = discountOverrides;
  factory _POSCheckoutDTO.fromJson(Map<String, dynamic> json) => _$POSCheckoutDTOFromJson(json);

@override@JsonKey(name: 'outlet_id') final  String outletId;
@override@JsonKey(name: 'transaction_date') final  String transactionDate;
 final  List<POSCheckoutItemDTO> _items;
@override List<POSCheckoutItemDTO> get items {
  if (_items is EqualUnmodifiableListView) return _items;
  // ignore: implicit_dynamic_type
  return EqualUnmodifiableListView(_items);
}

 final  List<POSTenderDTO> _payments;
@override List<POSTenderDTO> get payments {
  if (_payments is EqualUnmodifiableListView) return _payments;
  // ignore: implicit_dynamic_type
  return EqualUnmodifiableListView(_payments);
}

/// Omitted when the company runs without shifts: the server reuses the caller's open
/// shift at the outlet, or opens one.
@override@JsonKey(name: 'shift_id') final  String? shiftId;
@override@JsonKey(name: 'customer_id') final  String? customerId;
@override@JsonKey(name: 'discount_amount') final  num? discountAmount;
/// 0-100. When above 0 the server computes the discount itself from subtotal + tax and
/// ignores [discountAmount].
@override@JsonKey(name: 'discount_percent') final  num? discountPercent;
@override final  String? notes;
@override@JsonKey(name: 'table_number') final  String? tableNumber;
@override@JsonKey(name: 'queue_number') final  String? queueNumber;
@override@JsonKey(name: 'client_ref') final  String? clientRef;
@override@JsonKey(name: 'paid_at') final  String? paidAt;
/// The sales channel of the cart. Absent: the outlet's default channel, else Langsung (an
/// older device never sends it).
@override@JsonKey(name: 'sales_channel_id') final  String? salesChannelId;
/// The salesperson of the whole bill (Komisi Sales). Absent: no salesperson. Ignored
/// while the add-on is off, so the till leaves the key off then.
@override@JsonKey(name: 'sales_id') final  String? salesId;
/// The activity item the sale is paid for; the server links the sale to it. Absent: none.
@override@JsonKey(name: 'activity_item_id') final  String? activityItemId;
/// The workers' bills a cashier with the right took off the sale for good. Absent: none.
 final  List<String>? _removedChargeIds;
/// The workers' bills a cashier with the right took off the sale for good. Absent: none.
@override@JsonKey(name: 'removed_charge_ids') List<String>? get removedChargeIds {
  final value = _removedChargeIds;
  if (value == null) return null;
  if (_removedChargeIds is EqualUnmodifiableListView) return _removedChargeIds;
  // ignore: implicit_dynamic_type
  return EqualUnmodifiableListView(value);
}

/// The transaction promotions, in order; the server works out their amounts.
 final  List<POSAppliedPromotionInput>? _promotions;
/// The transaction promotions, in order; the server works out their amounts.
@override List<POSAppliedPromotionInput>? get promotions {
  final value = _promotions;
  if (value == null) return null;
  if (_promotions is EqualUnmodifiableListView) return _promotions;
  // ignore: implicit_dynamic_type
  return EqualUnmodifiableListView(value);
}

/// Promotions taken off and starting discounts changed at the till, for the sale's activity
/// log (at most 50).
 final  List<POSDiscountOverride>? _discountOverrides;
/// Promotions taken off and starting discounts changed at the till, for the sale's activity
/// log (at most 50).
@override@JsonKey(name: 'discount_overrides') List<POSDiscountOverride>? get discountOverrides {
  final value = _discountOverrides;
  if (value == null) return null;
  if (_discountOverrides is EqualUnmodifiableListView) return _discountOverrides;
  // ignore: implicit_dynamic_type
  return EqualUnmodifiableListView(value);
}

/// True only when the offline queue sends the sale again and it carries something the server
/// may drop (numbers, a salesperson, an activity item or its bills): the money is taken, so what the server
/// cannot take is dropped and reported instead of refusing the sale. Null (never false)
/// otherwise, so the key stays off the wire.
@override@JsonKey(name: 'from_queue') final  bool? fromQueue;

/// Create a copy of POSCheckoutDTO
/// with the given fields replaced by the non-null parameter values.
@override @JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
_$POSCheckoutDTOCopyWith<_POSCheckoutDTO> get copyWith => __$POSCheckoutDTOCopyWithImpl<_POSCheckoutDTO>(this, _$identity);

@override
Map<String, dynamic> toJson() {
  return _$POSCheckoutDTOToJson(this, );
}

@override
bool operator ==(Object other) {
    return identical(this, other) || (other.runtimeType == runtimeType&&other is _POSCheckoutDTO&&(identical(other.outletId, outletId) || other.outletId == outletId)&&(identical(other.transactionDate, transactionDate) || other.transactionDate == transactionDate)&&const DeepCollectionEquality().equals(other.items, _items)&&const DeepCollectionEquality().equals(other.payments, _payments)&&(identical(other.shiftId, shiftId) || other.shiftId == shiftId)&&(identical(other.customerId, customerId) || other.customerId == customerId)&&(identical(other.discountAmount, discountAmount) || other.discountAmount == discountAmount)&&(identical(other.discountPercent, discountPercent) || other.discountPercent == discountPercent)&&(identical(other.notes, notes) || other.notes == notes)&&(identical(other.tableNumber, tableNumber) || other.tableNumber == tableNumber)&&(identical(other.queueNumber, queueNumber) || other.queueNumber == queueNumber)&&(identical(other.clientRef, clientRef) || other.clientRef == clientRef)&&(identical(other.paidAt, paidAt) || other.paidAt == paidAt)&&(identical(other.salesChannelId, salesChannelId) || other.salesChannelId == salesChannelId)&&(identical(other.salesId, salesId) || other.salesId == salesId)&&(identical(other.activityItemId, activityItemId) || other.activityItemId == activityItemId)&&const DeepCollectionEquality().equals(other.removedChargeIds, _removedChargeIds)&&const DeepCollectionEquality().equals(other.promotions, _promotions)&&const DeepCollectionEquality().equals(other.discountOverrides, _discountOverrides)&&(identical(other.fromQueue, fromQueue) || other.fromQueue == fromQueue));
}

@JsonKey(includeFromJson: false, includeToJson: false)
@override
int get hashCode {
    return Object.hashAll([runtimeType,outletId,transactionDate,const DeepCollectionEquality().hash(_items),const DeepCollectionEquality().hash(_payments),shiftId,customerId,discountAmount,discountPercent,notes,tableNumber,queueNumber,clientRef,paidAt,salesChannelId,salesId,activityItemId,const DeepCollectionEquality().hash(_removedChargeIds),const DeepCollectionEquality().hash(_promotions),const DeepCollectionEquality().hash(_discountOverrides),fromQueue]);
}

@override
String toString() {
    return 'POSCheckoutDTO(outletId: $outletId, transactionDate: $transactionDate, items: $items, payments: $payments, shiftId: $shiftId, customerId: $customerId, discountAmount: $discountAmount, discountPercent: $discountPercent, notes: $notes, tableNumber: $tableNumber, queueNumber: $queueNumber, clientRef: $clientRef, paidAt: $paidAt, salesChannelId: $salesChannelId, salesId: $salesId, activityItemId: $activityItemId, removedChargeIds: $removedChargeIds, promotions: $promotions, discountOverrides: $discountOverrides, fromQueue: $fromQueue)';
}


}

/// @nodoc
abstract mixin class _$POSCheckoutDTOCopyWith<$Res> implements $POSCheckoutDTOCopyWith<$Res> {
  factory _$POSCheckoutDTOCopyWith(_POSCheckoutDTO value, $Res Function(_POSCheckoutDTO) _then) = __$POSCheckoutDTOCopyWithImpl;
@override @useResult
$Res call({
@JsonKey(name: 'outlet_id') String outletId,@JsonKey(name: 'transaction_date') String transactionDate, List<POSCheckoutItemDTO> items, List<POSTenderDTO> payments,@JsonKey(name: 'shift_id') String? shiftId,@JsonKey(name: 'customer_id') String? customerId,@JsonKey(name: 'discount_amount') num? discountAmount,@JsonKey(name: 'discount_percent') num? discountPercent, String? notes,@JsonKey(name: 'table_number') String? tableNumber,@JsonKey(name: 'queue_number') String? queueNumber,@JsonKey(name: 'client_ref') String? clientRef,@JsonKey(name: 'paid_at') String? paidAt,@JsonKey(name: 'sales_channel_id') String? salesChannelId,@JsonKey(name: 'sales_id') String? salesId,@JsonKey(name: 'activity_item_id') String? activityItemId,@JsonKey(name: 'removed_charge_ids') List<String>? removedChargeIds, List<POSAppliedPromotionInput>? promotions,@JsonKey(name: 'discount_overrides') List<POSDiscountOverride>? discountOverrides,@JsonKey(name: 'from_queue') bool? fromQueue
});




}
/// @nodoc
class __$POSCheckoutDTOCopyWithImpl<$Res>
    implements _$POSCheckoutDTOCopyWith<$Res> {
  __$POSCheckoutDTOCopyWithImpl(this._self, this._then);

  final _POSCheckoutDTO _self;
  final $Res Function(_POSCheckoutDTO) _then;

/// Create a copy of POSCheckoutDTO
/// with the given fields replaced by the non-null parameter values.
@override @pragma('vm:prefer-inline') $Res call({Object? outletId = null,Object? transactionDate = null,Object? items = null,Object? payments = null,Object? shiftId = freezed,Object? customerId = freezed,Object? discountAmount = freezed,Object? discountPercent = freezed,Object? notes = freezed,Object? tableNumber = freezed,Object? queueNumber = freezed,Object? clientRef = freezed,Object? paidAt = freezed,Object? salesChannelId = freezed,Object? salesId = freezed,Object? activityItemId = freezed,Object? removedChargeIds = freezed,Object? promotions = freezed,Object? discountOverrides = freezed,Object? fromQueue = freezed,}) {
  return _then(_POSCheckoutDTO(
outletId: null == outletId ? _self.outletId : outletId // ignore: cast_nullable_to_non_nullable
as String,transactionDate: null == transactionDate ? _self.transactionDate : transactionDate // ignore: cast_nullable_to_non_nullable
as String,items: null == items ? _self._items : items // ignore: cast_nullable_to_non_nullable
as List<POSCheckoutItemDTO>,payments: null == payments ? _self._payments : payments // ignore: cast_nullable_to_non_nullable
as List<POSTenderDTO>,shiftId: freezed == shiftId ? _self.shiftId : shiftId // ignore: cast_nullable_to_non_nullable
as String?,customerId: freezed == customerId ? _self.customerId : customerId // ignore: cast_nullable_to_non_nullable
as String?,discountAmount: freezed == discountAmount ? _self.discountAmount : discountAmount // ignore: cast_nullable_to_non_nullable
as num?,discountPercent: freezed == discountPercent ? _self.discountPercent : discountPercent // ignore: cast_nullable_to_non_nullable
as num?,notes: freezed == notes ? _self.notes : notes // ignore: cast_nullable_to_non_nullable
as String?,tableNumber: freezed == tableNumber ? _self.tableNumber : tableNumber // ignore: cast_nullable_to_non_nullable
as String?,queueNumber: freezed == queueNumber ? _self.queueNumber : queueNumber // ignore: cast_nullable_to_non_nullable
as String?,clientRef: freezed == clientRef ? _self.clientRef : clientRef // ignore: cast_nullable_to_non_nullable
as String?,paidAt: freezed == paidAt ? _self.paidAt : paidAt // ignore: cast_nullable_to_non_nullable
as String?,salesChannelId: freezed == salesChannelId ? _self.salesChannelId : salesChannelId // ignore: cast_nullable_to_non_nullable
as String?,salesId: freezed == salesId ? _self.salesId : salesId // ignore: cast_nullable_to_non_nullable
as String?,activityItemId: freezed == activityItemId ? _self.activityItemId : activityItemId // ignore: cast_nullable_to_non_nullable
as String?,removedChargeIds: freezed == removedChargeIds ? _self._removedChargeIds : removedChargeIds // ignore: cast_nullable_to_non_nullable
as List<String>?,promotions: freezed == promotions ? _self._promotions : promotions // ignore: cast_nullable_to_non_nullable
as List<POSAppliedPromotionInput>?,discountOverrides: freezed == discountOverrides ? _self._discountOverrides : discountOverrides // ignore: cast_nullable_to_non_nullable
as List<POSDiscountOverride>?,fromQueue: freezed == fromQueue ? _self.fromQueue : fromQueue // ignore: cast_nullable_to_non_nullable
as bool?,
  ));
}


}


/// @nodoc
mixin _$POSPreferences {

@JsonKey(name: 'require_shift') bool get requireShift;@JsonKey(name: 'tax_enabled') bool get taxEnabled;@JsonKey(name: 'price_includes_tax') bool get priceIncludesTax;@JsonKey(name: 'show_table_number') bool get showTableNumber;@JsonKey(name: 'show_queue_number') bool get showQueueNumber;@JsonKey(name: 'queue_number_auto') bool get queueNumberAuto;@JsonKey(name: 'show_product_sales_summary') bool get showProductSalesSummary;/// Set once the company has a drawer account: a cash movement then has to name the
/// other side of its journal (`cash-movement-dialog.tsx`).
@JsonKey(name: 'cash_account_id') String? get cashAccountId;/// The walk-in customer the company nominates, or null when it has none.
///
/// The server owns what the sale is attributed to: when the till sends no customer it falls
/// back to this, and refuses the sale with `pos_customer_required` when this is empty too
/// (`pos_service.go:1506-1513`). The till reads it so the cashier can **see** who the sale
/// is for, rather than being shown "no customer" for a sale that has one.
@JsonKey(name: 'default_customer_id') String? get defaultCustomerId;@JsonKey(name: 'receipt_footer_text') String? get receiptFooterText;/// The names under a receipt's title where its layout does not choose its own. A server that
/// does not know the setting yet prints the outlet, as a choice this build cannot read does.
@JsonKey(name: 'receipt_name_mode', unknownEnumValue: POSReceiptNameMode.outlet) POSReceiptNameMode get receiptNameMode;/// The company's additions to the receipt, by place; empty is the standard receipt.
@JsonKey(name: 'receipt_layouts', fromJson: _readLayouts) List<POSReceiptLayout> get receiptLayouts;
/// Create a copy of POSPreferences
/// with the given fields replaced by the non-null parameter values.
@JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
$POSPreferencesCopyWith<POSPreferences> get copyWith => _$POSPreferencesCopyWithImpl<POSPreferences>(this as POSPreferences, _$identity);

  /// Serializes this POSPreferences to a JSON map.
  Map<String, dynamic> toJson();


@override
bool operator ==(Object other) {
  final _this = this as POSPreferences;
  return identical(this, other) || (other.runtimeType == runtimeType&&other is POSPreferences&&(identical(other.requireShift, _this.requireShift) || other.requireShift == _this.requireShift)&&(identical(other.taxEnabled, _this.taxEnabled) || other.taxEnabled == _this.taxEnabled)&&(identical(other.priceIncludesTax, _this.priceIncludesTax) || other.priceIncludesTax == _this.priceIncludesTax)&&(identical(other.showTableNumber, _this.showTableNumber) || other.showTableNumber == _this.showTableNumber)&&(identical(other.showQueueNumber, _this.showQueueNumber) || other.showQueueNumber == _this.showQueueNumber)&&(identical(other.queueNumberAuto, _this.queueNumberAuto) || other.queueNumberAuto == _this.queueNumberAuto)&&(identical(other.showProductSalesSummary, _this.showProductSalesSummary) || other.showProductSalesSummary == _this.showProductSalesSummary)&&(identical(other.cashAccountId, _this.cashAccountId) || other.cashAccountId == _this.cashAccountId)&&(identical(other.defaultCustomerId, _this.defaultCustomerId) || other.defaultCustomerId == _this.defaultCustomerId)&&(identical(other.receiptFooterText, _this.receiptFooterText) || other.receiptFooterText == _this.receiptFooterText)&&(identical(other.receiptNameMode, _this.receiptNameMode) || other.receiptNameMode == _this.receiptNameMode)&&const DeepCollectionEquality().equals(other.receiptLayouts, _this.receiptLayouts));
}

@JsonKey(includeFromJson: false, includeToJson: false)
@override
int get hashCode {
  final _this = this as POSPreferences;
  return Object.hash(runtimeType,_this.requireShift,_this.taxEnabled,_this.priceIncludesTax,_this.showTableNumber,_this.showQueueNumber,_this.queueNumberAuto,_this.showProductSalesSummary,_this.cashAccountId,_this.defaultCustomerId,_this.receiptFooterText,_this.receiptNameMode,const DeepCollectionEquality().hash(_this.receiptLayouts));
}

@override
String toString() {
  final _this = this as POSPreferences;
  return 'POSPreferences(requireShift: ${_this.requireShift}, taxEnabled: ${_this.taxEnabled}, priceIncludesTax: ${_this.priceIncludesTax}, showTableNumber: ${_this.showTableNumber}, showQueueNumber: ${_this.showQueueNumber}, queueNumberAuto: ${_this.queueNumberAuto}, showProductSalesSummary: ${_this.showProductSalesSummary}, cashAccountId: ${_this.cashAccountId}, defaultCustomerId: ${_this.defaultCustomerId}, receiptFooterText: ${_this.receiptFooterText}, receiptNameMode: ${_this.receiptNameMode}, receiptLayouts: ${_this.receiptLayouts})';
}


}

/// @nodoc
abstract mixin class $POSPreferencesCopyWith<$Res>  {
  factory $POSPreferencesCopyWith(POSPreferences value, $Res Function(POSPreferences) _then) = _$POSPreferencesCopyWithImpl;
@useResult
$Res call({
@JsonKey(name: 'require_shift') bool requireShift,@JsonKey(name: 'tax_enabled') bool taxEnabled,@JsonKey(name: 'price_includes_tax') bool priceIncludesTax,@JsonKey(name: 'show_table_number') bool showTableNumber,@JsonKey(name: 'show_queue_number') bool showQueueNumber,@JsonKey(name: 'queue_number_auto') bool queueNumberAuto,@JsonKey(name: 'show_product_sales_summary') bool showProductSalesSummary,@JsonKey(name: 'cash_account_id') String? cashAccountId,@JsonKey(name: 'default_customer_id') String? defaultCustomerId,@JsonKey(name: 'receipt_footer_text') String? receiptFooterText,@JsonKey(name: 'receipt_name_mode', unknownEnumValue: POSReceiptNameMode.outlet) POSReceiptNameMode receiptNameMode,@JsonKey(name: 'receipt_layouts', fromJson: _readLayouts) List<POSReceiptLayout> receiptLayouts
});




}
/// @nodoc
class _$POSPreferencesCopyWithImpl<$Res>
    implements $POSPreferencesCopyWith<$Res> {
  _$POSPreferencesCopyWithImpl(this._self, this._then);

  final POSPreferences _self;
  final $Res Function(POSPreferences) _then;

/// Create a copy of POSPreferences
/// with the given fields replaced by the non-null parameter values.
@pragma('vm:prefer-inline') @override $Res call({Object? requireShift = null,Object? taxEnabled = null,Object? priceIncludesTax = null,Object? showTableNumber = null,Object? showQueueNumber = null,Object? queueNumberAuto = null,Object? showProductSalesSummary = null,Object? cashAccountId = freezed,Object? defaultCustomerId = freezed,Object? receiptFooterText = freezed,Object? receiptNameMode = null,Object? receiptLayouts = null,}) {
  return _then(POSPreferences(
requireShift: null == requireShift ? _self.requireShift : requireShift // ignore: cast_nullable_to_non_nullable
as bool,taxEnabled: null == taxEnabled ? _self.taxEnabled : taxEnabled // ignore: cast_nullable_to_non_nullable
as bool,priceIncludesTax: null == priceIncludesTax ? _self.priceIncludesTax : priceIncludesTax // ignore: cast_nullable_to_non_nullable
as bool,showTableNumber: null == showTableNumber ? _self.showTableNumber : showTableNumber // ignore: cast_nullable_to_non_nullable
as bool,showQueueNumber: null == showQueueNumber ? _self.showQueueNumber : showQueueNumber // ignore: cast_nullable_to_non_nullable
as bool,queueNumberAuto: null == queueNumberAuto ? _self.queueNumberAuto : queueNumberAuto // ignore: cast_nullable_to_non_nullable
as bool,showProductSalesSummary: null == showProductSalesSummary ? _self.showProductSalesSummary : showProductSalesSummary // ignore: cast_nullable_to_non_nullable
as bool,cashAccountId: freezed == cashAccountId ? _self.cashAccountId : cashAccountId // ignore: cast_nullable_to_non_nullable
as String?,defaultCustomerId: freezed == defaultCustomerId ? _self.defaultCustomerId : defaultCustomerId // ignore: cast_nullable_to_non_nullable
as String?,receiptFooterText: freezed == receiptFooterText ? _self.receiptFooterText : receiptFooterText // ignore: cast_nullable_to_non_nullable
as String?,receiptNameMode: null == receiptNameMode ? _self.receiptNameMode : receiptNameMode // ignore: cast_nullable_to_non_nullable
as POSReceiptNameMode,receiptLayouts: null == receiptLayouts ? _self.receiptLayouts : receiptLayouts // ignore: cast_nullable_to_non_nullable
as List<POSReceiptLayout>,
  ));
}

}


/// Adds pattern-matching-related methods to [POSPreferences].
extension POSPreferencesPatterns on POSPreferences {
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

@optionalTypeArgs TResult maybeMap<TResult extends Object?>(TResult Function( _POSPreferences value)?  $default,{required TResult orElse(),}){
final _that = this;
switch (_that) {
case _POSPreferences() when $default != null:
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

@optionalTypeArgs TResult map<TResult extends Object?>(TResult Function( _POSPreferences value)  $default,){
final _that = this;
switch (_that) {
case _POSPreferences():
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

@optionalTypeArgs TResult? mapOrNull<TResult extends Object?>(TResult? Function( _POSPreferences value)?  $default,){
final _that = this;
switch (_that) {
case _POSPreferences() when $default != null:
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

@optionalTypeArgs TResult maybeWhen<TResult extends Object?>(TResult Function(@JsonKey(name: 'require_shift')  bool requireShift, @JsonKey(name: 'tax_enabled')  bool taxEnabled, @JsonKey(name: 'price_includes_tax')  bool priceIncludesTax, @JsonKey(name: 'show_table_number')  bool showTableNumber, @JsonKey(name: 'show_queue_number')  bool showQueueNumber, @JsonKey(name: 'queue_number_auto')  bool queueNumberAuto, @JsonKey(name: 'show_product_sales_summary')  bool showProductSalesSummary, @JsonKey(name: 'cash_account_id')  String? cashAccountId, @JsonKey(name: 'default_customer_id')  String? defaultCustomerId, @JsonKey(name: 'receipt_footer_text')  String? receiptFooterText, @JsonKey(name: 'receipt_name_mode', unknownEnumValue: POSReceiptNameMode.outlet)  POSReceiptNameMode receiptNameMode, @JsonKey(name: 'receipt_layouts', fromJson: _readLayouts)  List<POSReceiptLayout> receiptLayouts)?  $default,{required TResult orElse(),}) {final _that = this;
switch (_that) {
case _POSPreferences() when $default != null:
return $default(_that.requireShift,_that.taxEnabled,_that.priceIncludesTax,_that.showTableNumber,_that.showQueueNumber,_that.queueNumberAuto,_that.showProductSalesSummary,_that.cashAccountId,_that.defaultCustomerId,_that.receiptFooterText,_that.receiptNameMode,_that.receiptLayouts);case _:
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

@optionalTypeArgs TResult when<TResult extends Object?>(TResult Function(@JsonKey(name: 'require_shift')  bool requireShift, @JsonKey(name: 'tax_enabled')  bool taxEnabled, @JsonKey(name: 'price_includes_tax')  bool priceIncludesTax, @JsonKey(name: 'show_table_number')  bool showTableNumber, @JsonKey(name: 'show_queue_number')  bool showQueueNumber, @JsonKey(name: 'queue_number_auto')  bool queueNumberAuto, @JsonKey(name: 'show_product_sales_summary')  bool showProductSalesSummary, @JsonKey(name: 'cash_account_id')  String? cashAccountId, @JsonKey(name: 'default_customer_id')  String? defaultCustomerId, @JsonKey(name: 'receipt_footer_text')  String? receiptFooterText, @JsonKey(name: 'receipt_name_mode', unknownEnumValue: POSReceiptNameMode.outlet)  POSReceiptNameMode receiptNameMode, @JsonKey(name: 'receipt_layouts', fromJson: _readLayouts)  List<POSReceiptLayout> receiptLayouts)  $default,) {final _that = this;
switch (_that) {
case _POSPreferences():
return $default(_that.requireShift,_that.taxEnabled,_that.priceIncludesTax,_that.showTableNumber,_that.showQueueNumber,_that.queueNumberAuto,_that.showProductSalesSummary,_that.cashAccountId,_that.defaultCustomerId,_that.receiptFooterText,_that.receiptNameMode,_that.receiptLayouts);case _:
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

@optionalTypeArgs TResult? whenOrNull<TResult extends Object?>(TResult? Function(@JsonKey(name: 'require_shift')  bool requireShift, @JsonKey(name: 'tax_enabled')  bool taxEnabled, @JsonKey(name: 'price_includes_tax')  bool priceIncludesTax, @JsonKey(name: 'show_table_number')  bool showTableNumber, @JsonKey(name: 'show_queue_number')  bool showQueueNumber, @JsonKey(name: 'queue_number_auto')  bool queueNumberAuto, @JsonKey(name: 'show_product_sales_summary')  bool showProductSalesSummary, @JsonKey(name: 'cash_account_id')  String? cashAccountId, @JsonKey(name: 'default_customer_id')  String? defaultCustomerId, @JsonKey(name: 'receipt_footer_text')  String? receiptFooterText, @JsonKey(name: 'receipt_name_mode', unknownEnumValue: POSReceiptNameMode.outlet)  POSReceiptNameMode receiptNameMode, @JsonKey(name: 'receipt_layouts', fromJson: _readLayouts)  List<POSReceiptLayout> receiptLayouts)?  $default,) {final _that = this;
switch (_that) {
case _POSPreferences() when $default != null:
return $default(_that.requireShift,_that.taxEnabled,_that.priceIncludesTax,_that.showTableNumber,_that.showQueueNumber,_that.queueNumberAuto,_that.showProductSalesSummary,_that.cashAccountId,_that.defaultCustomerId,_that.receiptFooterText,_that.receiptNameMode,_that.receiptLayouts);case _:
  return null;

}
}

}

/// @nodoc

@JsonSerializable(explicitToJson: true)
class _POSPreferences implements POSPreferences {
  const _POSPreferences({@JsonKey(name: 'require_shift') required this.requireShift, @JsonKey(name: 'tax_enabled') this.taxEnabled = false, @JsonKey(name: 'price_includes_tax') this.priceIncludesTax = false, @JsonKey(name: 'show_table_number') this.showTableNumber = false, @JsonKey(name: 'show_queue_number') this.showQueueNumber = false, @JsonKey(name: 'queue_number_auto') this.queueNumberAuto = false, @JsonKey(name: 'show_product_sales_summary') this.showProductSalesSummary = false, @JsonKey(name: 'cash_account_id') this.cashAccountId, @JsonKey(name: 'default_customer_id') this.defaultCustomerId, @JsonKey(name: 'receipt_footer_text') this.receiptFooterText, @JsonKey(name: 'receipt_name_mode', unknownEnumValue: POSReceiptNameMode.outlet) this.receiptNameMode = POSReceiptNameMode.outlet, @JsonKey(name: 'receipt_layouts', fromJson: _readLayouts)  List<POSReceiptLayout> receiptLayouts = const <POSReceiptLayout>[]}): _receiptLayouts = receiptLayouts;
  factory _POSPreferences.fromJson(Map<String, dynamic> json) => _$POSPreferencesFromJson(json);

@override@JsonKey(name: 'require_shift') final  bool requireShift;
@override@JsonKey(name: 'tax_enabled') final  bool taxEnabled;
@override@JsonKey(name: 'price_includes_tax') final  bool priceIncludesTax;
@override@JsonKey(name: 'show_table_number') final  bool showTableNumber;
@override@JsonKey(name: 'show_queue_number') final  bool showQueueNumber;
@override@JsonKey(name: 'queue_number_auto') final  bool queueNumberAuto;
@override@JsonKey(name: 'show_product_sales_summary') final  bool showProductSalesSummary;
/// Set once the company has a drawer account: a cash movement then has to name the
/// other side of its journal (`cash-movement-dialog.tsx`).
@override@JsonKey(name: 'cash_account_id') final  String? cashAccountId;
/// The walk-in customer the company nominates, or null when it has none.
///
/// The server owns what the sale is attributed to: when the till sends no customer it falls
/// back to this, and refuses the sale with `pos_customer_required` when this is empty too
/// (`pos_service.go:1506-1513`). The till reads it so the cashier can **see** who the sale
/// is for, rather than being shown "no customer" for a sale that has one.
@override@JsonKey(name: 'default_customer_id') final  String? defaultCustomerId;
@override@JsonKey(name: 'receipt_footer_text') final  String? receiptFooterText;
/// The names under a receipt's title where its layout does not choose its own. A server that
/// does not know the setting yet prints the outlet, as a choice this build cannot read does.
@override@JsonKey(name: 'receipt_name_mode', unknownEnumValue: POSReceiptNameMode.outlet) final  POSReceiptNameMode receiptNameMode;
/// The company's additions to the receipt, by place; empty is the standard receipt.
 final  List<POSReceiptLayout> _receiptLayouts;
/// The company's additions to the receipt, by place; empty is the standard receipt.
@override@JsonKey(name: 'receipt_layouts', fromJson: _readLayouts) List<POSReceiptLayout> get receiptLayouts {
  if (_receiptLayouts is EqualUnmodifiableListView) return _receiptLayouts;
  // ignore: implicit_dynamic_type
  return EqualUnmodifiableListView(_receiptLayouts);
}


/// Create a copy of POSPreferences
/// with the given fields replaced by the non-null parameter values.
@override @JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
_$POSPreferencesCopyWith<_POSPreferences> get copyWith => __$POSPreferencesCopyWithImpl<_POSPreferences>(this, _$identity);

@override
Map<String, dynamic> toJson() {
  return _$POSPreferencesToJson(this, );
}

@override
bool operator ==(Object other) {
    return identical(this, other) || (other.runtimeType == runtimeType&&other is _POSPreferences&&(identical(other.requireShift, requireShift) || other.requireShift == requireShift)&&(identical(other.taxEnabled, taxEnabled) || other.taxEnabled == taxEnabled)&&(identical(other.priceIncludesTax, priceIncludesTax) || other.priceIncludesTax == priceIncludesTax)&&(identical(other.showTableNumber, showTableNumber) || other.showTableNumber == showTableNumber)&&(identical(other.showQueueNumber, showQueueNumber) || other.showQueueNumber == showQueueNumber)&&(identical(other.queueNumberAuto, queueNumberAuto) || other.queueNumberAuto == queueNumberAuto)&&(identical(other.showProductSalesSummary, showProductSalesSummary) || other.showProductSalesSummary == showProductSalesSummary)&&(identical(other.cashAccountId, cashAccountId) || other.cashAccountId == cashAccountId)&&(identical(other.defaultCustomerId, defaultCustomerId) || other.defaultCustomerId == defaultCustomerId)&&(identical(other.receiptFooterText, receiptFooterText) || other.receiptFooterText == receiptFooterText)&&(identical(other.receiptNameMode, receiptNameMode) || other.receiptNameMode == receiptNameMode)&&const DeepCollectionEquality().equals(other.receiptLayouts, _receiptLayouts));
}

@JsonKey(includeFromJson: false, includeToJson: false)
@override
int get hashCode {
    return Object.hash(runtimeType,requireShift,taxEnabled,priceIncludesTax,showTableNumber,showQueueNumber,queueNumberAuto,showProductSalesSummary,cashAccountId,defaultCustomerId,receiptFooterText,receiptNameMode,const DeepCollectionEquality().hash(_receiptLayouts));
}

@override
String toString() {
    return 'POSPreferences(requireShift: $requireShift, taxEnabled: $taxEnabled, priceIncludesTax: $priceIncludesTax, showTableNumber: $showTableNumber, showQueueNumber: $showQueueNumber, queueNumberAuto: $queueNumberAuto, showProductSalesSummary: $showProductSalesSummary, cashAccountId: $cashAccountId, defaultCustomerId: $defaultCustomerId, receiptFooterText: $receiptFooterText, receiptNameMode: $receiptNameMode, receiptLayouts: $receiptLayouts)';
}


}

/// @nodoc
abstract mixin class _$POSPreferencesCopyWith<$Res> implements $POSPreferencesCopyWith<$Res> {
  factory _$POSPreferencesCopyWith(_POSPreferences value, $Res Function(_POSPreferences) _then) = __$POSPreferencesCopyWithImpl;
@override @useResult
$Res call({
@JsonKey(name: 'require_shift') bool requireShift,@JsonKey(name: 'tax_enabled') bool taxEnabled,@JsonKey(name: 'price_includes_tax') bool priceIncludesTax,@JsonKey(name: 'show_table_number') bool showTableNumber,@JsonKey(name: 'show_queue_number') bool showQueueNumber,@JsonKey(name: 'queue_number_auto') bool queueNumberAuto,@JsonKey(name: 'show_product_sales_summary') bool showProductSalesSummary,@JsonKey(name: 'cash_account_id') String? cashAccountId,@JsonKey(name: 'default_customer_id') String? defaultCustomerId,@JsonKey(name: 'receipt_footer_text') String? receiptFooterText,@JsonKey(name: 'receipt_name_mode', unknownEnumValue: POSReceiptNameMode.outlet) POSReceiptNameMode receiptNameMode,@JsonKey(name: 'receipt_layouts', fromJson: _readLayouts) List<POSReceiptLayout> receiptLayouts
});




}
/// @nodoc
class __$POSPreferencesCopyWithImpl<$Res>
    implements _$POSPreferencesCopyWith<$Res> {
  __$POSPreferencesCopyWithImpl(this._self, this._then);

  final _POSPreferences _self;
  final $Res Function(_POSPreferences) _then;

/// Create a copy of POSPreferences
/// with the given fields replaced by the non-null parameter values.
@override @pragma('vm:prefer-inline') $Res call({Object? requireShift = null,Object? taxEnabled = null,Object? priceIncludesTax = null,Object? showTableNumber = null,Object? showQueueNumber = null,Object? queueNumberAuto = null,Object? showProductSalesSummary = null,Object? cashAccountId = freezed,Object? defaultCustomerId = freezed,Object? receiptFooterText = freezed,Object? receiptNameMode = null,Object? receiptLayouts = null,}) {
  return _then(_POSPreferences(
requireShift: null == requireShift ? _self.requireShift : requireShift // ignore: cast_nullable_to_non_nullable
as bool,taxEnabled: null == taxEnabled ? _self.taxEnabled : taxEnabled // ignore: cast_nullable_to_non_nullable
as bool,priceIncludesTax: null == priceIncludesTax ? _self.priceIncludesTax : priceIncludesTax // ignore: cast_nullable_to_non_nullable
as bool,showTableNumber: null == showTableNumber ? _self.showTableNumber : showTableNumber // ignore: cast_nullable_to_non_nullable
as bool,showQueueNumber: null == showQueueNumber ? _self.showQueueNumber : showQueueNumber // ignore: cast_nullable_to_non_nullable
as bool,queueNumberAuto: null == queueNumberAuto ? _self.queueNumberAuto : queueNumberAuto // ignore: cast_nullable_to_non_nullable
as bool,showProductSalesSummary: null == showProductSalesSummary ? _self.showProductSalesSummary : showProductSalesSummary // ignore: cast_nullable_to_non_nullable
as bool,cashAccountId: freezed == cashAccountId ? _self.cashAccountId : cashAccountId // ignore: cast_nullable_to_non_nullable
as String?,defaultCustomerId: freezed == defaultCustomerId ? _self.defaultCustomerId : defaultCustomerId // ignore: cast_nullable_to_non_nullable
as String?,receiptFooterText: freezed == receiptFooterText ? _self.receiptFooterText : receiptFooterText // ignore: cast_nullable_to_non_nullable
as String?,receiptNameMode: null == receiptNameMode ? _self.receiptNameMode : receiptNameMode // ignore: cast_nullable_to_non_nullable
as POSReceiptNameMode,receiptLayouts: null == receiptLayouts ? _self._receiptLayouts : receiptLayouts // ignore: cast_nullable_to_non_nullable
as List<POSReceiptLayout>,
  ));
}


}


/// @nodoc
mixin _$POSReceiptRow {

 POSReceiptSlot get slot; String get text;@JsonKey(unknownEnumValue: POSReceiptAlign.left) POSReceiptAlign get align; bool get bold;
/// Create a copy of POSReceiptRow
/// with the given fields replaced by the non-null parameter values.
@JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
$POSReceiptRowCopyWith<POSReceiptRow> get copyWith => _$POSReceiptRowCopyWithImpl<POSReceiptRow>(this as POSReceiptRow, _$identity);

  /// Serializes this POSReceiptRow to a JSON map.
  Map<String, dynamic> toJson();


@override
bool operator ==(Object other) {
  final _this = this as POSReceiptRow;
  return identical(this, other) || (other.runtimeType == runtimeType&&other is POSReceiptRow&&(identical(other.slot, _this.slot) || other.slot == _this.slot)&&(identical(other.text, _this.text) || other.text == _this.text)&&(identical(other.align, _this.align) || other.align == _this.align)&&(identical(other.bold, _this.bold) || other.bold == _this.bold));
}

@JsonKey(includeFromJson: false, includeToJson: false)
@override
int get hashCode {
  final _this = this as POSReceiptRow;
  return Object.hash(runtimeType,_this.slot,_this.text,_this.align,_this.bold);
}

@override
String toString() {
  final _this = this as POSReceiptRow;
  return 'POSReceiptRow(slot: ${_this.slot}, text: ${_this.text}, align: ${_this.align}, bold: ${_this.bold})';
}


}

/// @nodoc
abstract mixin class $POSReceiptRowCopyWith<$Res>  {
  factory $POSReceiptRowCopyWith(POSReceiptRow value, $Res Function(POSReceiptRow) _then) = _$POSReceiptRowCopyWithImpl;
@useResult
$Res call({
 POSReceiptSlot slot, String text,@JsonKey(unknownEnumValue: POSReceiptAlign.left) POSReceiptAlign align, bool bold
});




}
/// @nodoc
class _$POSReceiptRowCopyWithImpl<$Res>
    implements $POSReceiptRowCopyWith<$Res> {
  _$POSReceiptRowCopyWithImpl(this._self, this._then);

  final POSReceiptRow _self;
  final $Res Function(POSReceiptRow) _then;

/// Create a copy of POSReceiptRow
/// with the given fields replaced by the non-null parameter values.
@pragma('vm:prefer-inline') @override $Res call({Object? slot = null,Object? text = null,Object? align = null,Object? bold = null,}) {
  return _then(POSReceiptRow(
slot: null == slot ? _self.slot : slot // ignore: cast_nullable_to_non_nullable
as POSReceiptSlot,text: null == text ? _self.text : text // ignore: cast_nullable_to_non_nullable
as String,align: null == align ? _self.align : align // ignore: cast_nullable_to_non_nullable
as POSReceiptAlign,bold: null == bold ? _self.bold : bold // ignore: cast_nullable_to_non_nullable
as bool,
  ));
}

}


/// Adds pattern-matching-related methods to [POSReceiptRow].
extension POSReceiptRowPatterns on POSReceiptRow {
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

@optionalTypeArgs TResult maybeMap<TResult extends Object?>(TResult Function( _POSReceiptRow value)?  $default,{required TResult orElse(),}){
final _that = this;
switch (_that) {
case _POSReceiptRow() when $default != null:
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

@optionalTypeArgs TResult map<TResult extends Object?>(TResult Function( _POSReceiptRow value)  $default,){
final _that = this;
switch (_that) {
case _POSReceiptRow():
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

@optionalTypeArgs TResult? mapOrNull<TResult extends Object?>(TResult? Function( _POSReceiptRow value)?  $default,){
final _that = this;
switch (_that) {
case _POSReceiptRow() when $default != null:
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

@optionalTypeArgs TResult maybeWhen<TResult extends Object?>(TResult Function( POSReceiptSlot slot,  String text, @JsonKey(unknownEnumValue: POSReceiptAlign.left)  POSReceiptAlign align,  bool bold)?  $default,{required TResult orElse(),}) {final _that = this;
switch (_that) {
case _POSReceiptRow() when $default != null:
return $default(_that.slot,_that.text,_that.align,_that.bold);case _:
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

@optionalTypeArgs TResult when<TResult extends Object?>(TResult Function( POSReceiptSlot slot,  String text, @JsonKey(unknownEnumValue: POSReceiptAlign.left)  POSReceiptAlign align,  bool bold)  $default,) {final _that = this;
switch (_that) {
case _POSReceiptRow():
return $default(_that.slot,_that.text,_that.align,_that.bold);case _:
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

@optionalTypeArgs TResult? whenOrNull<TResult extends Object?>(TResult? Function( POSReceiptSlot slot,  String text, @JsonKey(unknownEnumValue: POSReceiptAlign.left)  POSReceiptAlign align,  bool bold)?  $default,) {final _that = this;
switch (_that) {
case _POSReceiptRow() when $default != null:
return $default(_that.slot,_that.text,_that.align,_that.bold);case _:
  return null;

}
}

}

/// @nodoc
@JsonSerializable()

class _POSReceiptRow implements POSReceiptRow {
  const _POSReceiptRow({required this.slot, required this.text, @JsonKey(unknownEnumValue: POSReceiptAlign.left) this.align = POSReceiptAlign.left, this.bold = false});
  factory _POSReceiptRow.fromJson(Map<String, dynamic> json) => _$POSReceiptRowFromJson(json);

@override final  POSReceiptSlot slot;
@override final  String text;
@override@JsonKey(unknownEnumValue: POSReceiptAlign.left) final  POSReceiptAlign align;
@override@JsonKey() final  bool bold;

/// Create a copy of POSReceiptRow
/// with the given fields replaced by the non-null parameter values.
@override @JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
_$POSReceiptRowCopyWith<_POSReceiptRow> get copyWith => __$POSReceiptRowCopyWithImpl<_POSReceiptRow>(this, _$identity);

@override
Map<String, dynamic> toJson() {
  return _$POSReceiptRowToJson(this, );
}

@override
bool operator ==(Object other) {
    return identical(this, other) || (other.runtimeType == runtimeType&&other is _POSReceiptRow&&(identical(other.slot, slot) || other.slot == slot)&&(identical(other.text, text) || other.text == text)&&(identical(other.align, align) || other.align == align)&&(identical(other.bold, bold) || other.bold == bold));
}

@JsonKey(includeFromJson: false, includeToJson: false)
@override
int get hashCode {
    return Object.hash(runtimeType,slot,text,align,bold);
}

@override
String toString() {
    return 'POSReceiptRow(slot: $slot, text: $text, align: $align, bold: $bold)';
}


}

/// @nodoc
abstract mixin class _$POSReceiptRowCopyWith<$Res> implements $POSReceiptRowCopyWith<$Res> {
  factory _$POSReceiptRowCopyWith(_POSReceiptRow value, $Res Function(_POSReceiptRow) _then) = __$POSReceiptRowCopyWithImpl;
@override @useResult
$Res call({
 POSReceiptSlot slot, String text,@JsonKey(unknownEnumValue: POSReceiptAlign.left) POSReceiptAlign align, bool bold
});




}
/// @nodoc
class __$POSReceiptRowCopyWithImpl<$Res>
    implements _$POSReceiptRowCopyWith<$Res> {
  __$POSReceiptRowCopyWithImpl(this._self, this._then);

  final _POSReceiptRow _self;
  final $Res Function(_POSReceiptRow) _then;

/// Create a copy of POSReceiptRow
/// with the given fields replaced by the non-null parameter values.
@override @pragma('vm:prefer-inline') $Res call({Object? slot = null,Object? text = null,Object? align = null,Object? bold = null,}) {
  return _then(_POSReceiptRow(
slot: null == slot ? _self.slot : slot // ignore: cast_nullable_to_non_nullable
as POSReceiptSlot,text: null == text ? _self.text : text // ignore: cast_nullable_to_non_nullable
as String,align: null == align ? _self.align : align // ignore: cast_nullable_to_non_nullable
as POSReceiptAlign,bold: null == bold ? _self.bold : bold // ignore: cast_nullable_to_non_nullable
as bool,
  ));
}


}


/// @nodoc
mixin _$POSReceiptLayout {

 String get id; String get name;@JsonKey(name: 'branch_ids') List<String> get branchIds;@JsonKey(name: 'outlet_ids') List<String> get outletIds;@JsonKey(fromJson: _readParts) List<POSReceiptPart> get hidden;/// The names printed at these places; null follows [POSPreferences.receiptNameMode].
@JsonKey(name: 'name_mode', includeIfNull: false, fromJson: _readNameMode) POSReceiptNameMode? get nameMode;@JsonKey(fromJson: _readRows) List<POSReceiptRow> get rows;
/// Create a copy of POSReceiptLayout
/// with the given fields replaced by the non-null parameter values.
@JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
$POSReceiptLayoutCopyWith<POSReceiptLayout> get copyWith => _$POSReceiptLayoutCopyWithImpl<POSReceiptLayout>(this as POSReceiptLayout, _$identity);

  /// Serializes this POSReceiptLayout to a JSON map.
  Map<String, dynamic> toJson();


@override
bool operator ==(Object other) {
  final _this = this as POSReceiptLayout;
  return identical(this, other) || (other.runtimeType == runtimeType&&other is POSReceiptLayout&&(identical(other.id, _this.id) || other.id == _this.id)&&(identical(other.name, _this.name) || other.name == _this.name)&&const DeepCollectionEquality().equals(other.branchIds, _this.branchIds)&&const DeepCollectionEquality().equals(other.outletIds, _this.outletIds)&&const DeepCollectionEquality().equals(other.hidden, _this.hidden)&&(identical(other.nameMode, _this.nameMode) || other.nameMode == _this.nameMode)&&const DeepCollectionEquality().equals(other.rows, _this.rows));
}

@JsonKey(includeFromJson: false, includeToJson: false)
@override
int get hashCode {
  final _this = this as POSReceiptLayout;
  return Object.hash(runtimeType,_this.id,_this.name,const DeepCollectionEquality().hash(_this.branchIds),const DeepCollectionEquality().hash(_this.outletIds),const DeepCollectionEquality().hash(_this.hidden),_this.nameMode,const DeepCollectionEquality().hash(_this.rows));
}

@override
String toString() {
  final _this = this as POSReceiptLayout;
  return 'POSReceiptLayout(id: ${_this.id}, name: ${_this.name}, branchIds: ${_this.branchIds}, outletIds: ${_this.outletIds}, hidden: ${_this.hidden}, nameMode: ${_this.nameMode}, rows: ${_this.rows})';
}


}

/// @nodoc
abstract mixin class $POSReceiptLayoutCopyWith<$Res>  {
  factory $POSReceiptLayoutCopyWith(POSReceiptLayout value, $Res Function(POSReceiptLayout) _then) = _$POSReceiptLayoutCopyWithImpl;
@useResult
$Res call({
 String id, String name,@JsonKey(name: 'branch_ids') List<String> branchIds,@JsonKey(name: 'outlet_ids') List<String> outletIds,@JsonKey(fromJson: _readParts) List<POSReceiptPart> hidden,@JsonKey(name: 'name_mode', includeIfNull: false, fromJson: _readNameMode) POSReceiptNameMode? nameMode,@JsonKey(fromJson: _readRows) List<POSReceiptRow> rows
});




}
/// @nodoc
class _$POSReceiptLayoutCopyWithImpl<$Res>
    implements $POSReceiptLayoutCopyWith<$Res> {
  _$POSReceiptLayoutCopyWithImpl(this._self, this._then);

  final POSReceiptLayout _self;
  final $Res Function(POSReceiptLayout) _then;

/// Create a copy of POSReceiptLayout
/// with the given fields replaced by the non-null parameter values.
@pragma('vm:prefer-inline') @override $Res call({Object? id = null,Object? name = null,Object? branchIds = null,Object? outletIds = null,Object? hidden = null,Object? nameMode = freezed,Object? rows = null,}) {
  return _then(POSReceiptLayout(
id: null == id ? _self.id : id // ignore: cast_nullable_to_non_nullable
as String,name: null == name ? _self.name : name // ignore: cast_nullable_to_non_nullable
as String,branchIds: null == branchIds ? _self.branchIds : branchIds // ignore: cast_nullable_to_non_nullable
as List<String>,outletIds: null == outletIds ? _self.outletIds : outletIds // ignore: cast_nullable_to_non_nullable
as List<String>,hidden: null == hidden ? _self.hidden : hidden // ignore: cast_nullable_to_non_nullable
as List<POSReceiptPart>,nameMode: freezed == nameMode ? _self.nameMode : nameMode // ignore: cast_nullable_to_non_nullable
as POSReceiptNameMode?,rows: null == rows ? _self.rows : rows // ignore: cast_nullable_to_non_nullable
as List<POSReceiptRow>,
  ));
}

}


/// Adds pattern-matching-related methods to [POSReceiptLayout].
extension POSReceiptLayoutPatterns on POSReceiptLayout {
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

@optionalTypeArgs TResult maybeMap<TResult extends Object?>(TResult Function( _POSReceiptLayout value)?  $default,{required TResult orElse(),}){
final _that = this;
switch (_that) {
case _POSReceiptLayout() when $default != null:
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

@optionalTypeArgs TResult map<TResult extends Object?>(TResult Function( _POSReceiptLayout value)  $default,){
final _that = this;
switch (_that) {
case _POSReceiptLayout():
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

@optionalTypeArgs TResult? mapOrNull<TResult extends Object?>(TResult? Function( _POSReceiptLayout value)?  $default,){
final _that = this;
switch (_that) {
case _POSReceiptLayout() when $default != null:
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

@optionalTypeArgs TResult maybeWhen<TResult extends Object?>(TResult Function( String id,  String name, @JsonKey(name: 'branch_ids')  List<String> branchIds, @JsonKey(name: 'outlet_ids')  List<String> outletIds, @JsonKey(fromJson: _readParts)  List<POSReceiptPart> hidden, @JsonKey(name: 'name_mode', includeIfNull: false, fromJson: _readNameMode)  POSReceiptNameMode? nameMode, @JsonKey(fromJson: _readRows)  List<POSReceiptRow> rows)?  $default,{required TResult orElse(),}) {final _that = this;
switch (_that) {
case _POSReceiptLayout() when $default != null:
return $default(_that.id,_that.name,_that.branchIds,_that.outletIds,_that.hidden,_that.nameMode,_that.rows);case _:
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

@optionalTypeArgs TResult when<TResult extends Object?>(TResult Function( String id,  String name, @JsonKey(name: 'branch_ids')  List<String> branchIds, @JsonKey(name: 'outlet_ids')  List<String> outletIds, @JsonKey(fromJson: _readParts)  List<POSReceiptPart> hidden, @JsonKey(name: 'name_mode', includeIfNull: false, fromJson: _readNameMode)  POSReceiptNameMode? nameMode, @JsonKey(fromJson: _readRows)  List<POSReceiptRow> rows)  $default,) {final _that = this;
switch (_that) {
case _POSReceiptLayout():
return $default(_that.id,_that.name,_that.branchIds,_that.outletIds,_that.hidden,_that.nameMode,_that.rows);case _:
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

@optionalTypeArgs TResult? whenOrNull<TResult extends Object?>(TResult? Function( String id,  String name, @JsonKey(name: 'branch_ids')  List<String> branchIds, @JsonKey(name: 'outlet_ids')  List<String> outletIds, @JsonKey(fromJson: _readParts)  List<POSReceiptPart> hidden, @JsonKey(name: 'name_mode', includeIfNull: false, fromJson: _readNameMode)  POSReceiptNameMode? nameMode, @JsonKey(fromJson: _readRows)  List<POSReceiptRow> rows)?  $default,) {final _that = this;
switch (_that) {
case _POSReceiptLayout() when $default != null:
return $default(_that.id,_that.name,_that.branchIds,_that.outletIds,_that.hidden,_that.nameMode,_that.rows);case _:
  return null;

}
}

}

/// @nodoc

@JsonSerializable(explicitToJson: true)
class _POSReceiptLayout implements POSReceiptLayout {
  const _POSReceiptLayout({this.id = '', this.name = '', @JsonKey(name: 'branch_ids')  List<String> branchIds = const <String>[], @JsonKey(name: 'outlet_ids')  List<String> outletIds = const <String>[], @JsonKey(fromJson: _readParts)  List<POSReceiptPart> hidden = const <POSReceiptPart>[], @JsonKey(name: 'name_mode', includeIfNull: false, fromJson: _readNameMode) this.nameMode, @JsonKey(fromJson: _readRows)  List<POSReceiptRow> rows = const <POSReceiptRow>[]}): _branchIds = branchIds,_outletIds = outletIds,_hidden = hidden,_rows = rows;
  factory _POSReceiptLayout.fromJson(Map<String, dynamic> json) => _$POSReceiptLayoutFromJson(json);

@override@JsonKey() final  String id;
@override@JsonKey() final  String name;
 final  List<String> _branchIds;
@override@JsonKey(name: 'branch_ids') List<String> get branchIds {
  if (_branchIds is EqualUnmodifiableListView) return _branchIds;
  // ignore: implicit_dynamic_type
  return EqualUnmodifiableListView(_branchIds);
}

 final  List<String> _outletIds;
@override@JsonKey(name: 'outlet_ids') List<String> get outletIds {
  if (_outletIds is EqualUnmodifiableListView) return _outletIds;
  // ignore: implicit_dynamic_type
  return EqualUnmodifiableListView(_outletIds);
}

 final  List<POSReceiptPart> _hidden;
@override@JsonKey(fromJson: _readParts) List<POSReceiptPart> get hidden {
  if (_hidden is EqualUnmodifiableListView) return _hidden;
  // ignore: implicit_dynamic_type
  return EqualUnmodifiableListView(_hidden);
}

/// The names printed at these places; null follows [POSPreferences.receiptNameMode].
@override@JsonKey(name: 'name_mode', includeIfNull: false, fromJson: _readNameMode) final  POSReceiptNameMode? nameMode;
 final  List<POSReceiptRow> _rows;
@override@JsonKey(fromJson: _readRows) List<POSReceiptRow> get rows {
  if (_rows is EqualUnmodifiableListView) return _rows;
  // ignore: implicit_dynamic_type
  return EqualUnmodifiableListView(_rows);
}


/// Create a copy of POSReceiptLayout
/// with the given fields replaced by the non-null parameter values.
@override @JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
_$POSReceiptLayoutCopyWith<_POSReceiptLayout> get copyWith => __$POSReceiptLayoutCopyWithImpl<_POSReceiptLayout>(this, _$identity);

@override
Map<String, dynamic> toJson() {
  return _$POSReceiptLayoutToJson(this, );
}

@override
bool operator ==(Object other) {
    return identical(this, other) || (other.runtimeType == runtimeType&&other is _POSReceiptLayout&&(identical(other.id, id) || other.id == id)&&(identical(other.name, name) || other.name == name)&&const DeepCollectionEquality().equals(other.branchIds, _branchIds)&&const DeepCollectionEquality().equals(other.outletIds, _outletIds)&&const DeepCollectionEquality().equals(other.hidden, _hidden)&&(identical(other.nameMode, nameMode) || other.nameMode == nameMode)&&const DeepCollectionEquality().equals(other.rows, _rows));
}

@JsonKey(includeFromJson: false, includeToJson: false)
@override
int get hashCode {
    return Object.hash(runtimeType,id,name,const DeepCollectionEquality().hash(_branchIds),const DeepCollectionEquality().hash(_outletIds),const DeepCollectionEquality().hash(_hidden),nameMode,const DeepCollectionEquality().hash(_rows));
}

@override
String toString() {
    return 'POSReceiptLayout(id: $id, name: $name, branchIds: $branchIds, outletIds: $outletIds, hidden: $hidden, nameMode: $nameMode, rows: $rows)';
}


}

/// @nodoc
abstract mixin class _$POSReceiptLayoutCopyWith<$Res> implements $POSReceiptLayoutCopyWith<$Res> {
  factory _$POSReceiptLayoutCopyWith(_POSReceiptLayout value, $Res Function(_POSReceiptLayout) _then) = __$POSReceiptLayoutCopyWithImpl;
@override @useResult
$Res call({
 String id, String name,@JsonKey(name: 'branch_ids') List<String> branchIds,@JsonKey(name: 'outlet_ids') List<String> outletIds,@JsonKey(fromJson: _readParts) List<POSReceiptPart> hidden,@JsonKey(name: 'name_mode', includeIfNull: false, fromJson: _readNameMode) POSReceiptNameMode? nameMode,@JsonKey(fromJson: _readRows) List<POSReceiptRow> rows
});




}
/// @nodoc
class __$POSReceiptLayoutCopyWithImpl<$Res>
    implements _$POSReceiptLayoutCopyWith<$Res> {
  __$POSReceiptLayoutCopyWithImpl(this._self, this._then);

  final _POSReceiptLayout _self;
  final $Res Function(_POSReceiptLayout) _then;

/// Create a copy of POSReceiptLayout
/// with the given fields replaced by the non-null parameter values.
@override @pragma('vm:prefer-inline') $Res call({Object? id = null,Object? name = null,Object? branchIds = null,Object? outletIds = null,Object? hidden = null,Object? nameMode = freezed,Object? rows = null,}) {
  return _then(_POSReceiptLayout(
id: null == id ? _self.id : id // ignore: cast_nullable_to_non_nullable
as String,name: null == name ? _self.name : name // ignore: cast_nullable_to_non_nullable
as String,branchIds: null == branchIds ? _self._branchIds : branchIds // ignore: cast_nullable_to_non_nullable
as List<String>,outletIds: null == outletIds ? _self._outletIds : outletIds // ignore: cast_nullable_to_non_nullable
as List<String>,hidden: null == hidden ? _self._hidden : hidden // ignore: cast_nullable_to_non_nullable
as List<POSReceiptPart>,nameMode: freezed == nameMode ? _self.nameMode : nameMode // ignore: cast_nullable_to_non_nullable
as POSReceiptNameMode?,rows: null == rows ? _self._rows : rows // ignore: cast_nullable_to_non_nullable
as List<POSReceiptRow>,
  ));
}


}


/// @nodoc
mixin _$POSReceiptLogo {

 String get version; int get columns; int get width; int get height; String get escpos; String get png;
/// Create a copy of POSReceiptLogo
/// with the given fields replaced by the non-null parameter values.
@JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
$POSReceiptLogoCopyWith<POSReceiptLogo> get copyWith => _$POSReceiptLogoCopyWithImpl<POSReceiptLogo>(this as POSReceiptLogo, _$identity);

  /// Serializes this POSReceiptLogo to a JSON map.
  Map<String, dynamic> toJson();


@override
bool operator ==(Object other) {
  final _this = this as POSReceiptLogo;
  return identical(this, other) || (other.runtimeType == runtimeType&&other is POSReceiptLogo&&(identical(other.version, _this.version) || other.version == _this.version)&&(identical(other.columns, _this.columns) || other.columns == _this.columns)&&(identical(other.width, _this.width) || other.width == _this.width)&&(identical(other.height, _this.height) || other.height == _this.height)&&(identical(other.escpos, _this.escpos) || other.escpos == _this.escpos)&&(identical(other.png, _this.png) || other.png == _this.png));
}

@JsonKey(includeFromJson: false, includeToJson: false)
@override
int get hashCode {
  final _this = this as POSReceiptLogo;
  return Object.hash(runtimeType,_this.version,_this.columns,_this.width,_this.height,_this.escpos,_this.png);
}

@override
String toString() {
  final _this = this as POSReceiptLogo;
  return 'POSReceiptLogo(version: ${_this.version}, columns: ${_this.columns}, width: ${_this.width}, height: ${_this.height}, escpos: ${_this.escpos}, png: ${_this.png})';
}


}

/// @nodoc
abstract mixin class $POSReceiptLogoCopyWith<$Res>  {
  factory $POSReceiptLogoCopyWith(POSReceiptLogo value, $Res Function(POSReceiptLogo) _then) = _$POSReceiptLogoCopyWithImpl;
@useResult
$Res call({
 String version, int columns, int width, int height, String escpos, String png
});




}
/// @nodoc
class _$POSReceiptLogoCopyWithImpl<$Res>
    implements $POSReceiptLogoCopyWith<$Res> {
  _$POSReceiptLogoCopyWithImpl(this._self, this._then);

  final POSReceiptLogo _self;
  final $Res Function(POSReceiptLogo) _then;

/// Create a copy of POSReceiptLogo
/// with the given fields replaced by the non-null parameter values.
@pragma('vm:prefer-inline') @override $Res call({Object? version = null,Object? columns = null,Object? width = null,Object? height = null,Object? escpos = null,Object? png = null,}) {
  return _then(POSReceiptLogo(
version: null == version ? _self.version : version // ignore: cast_nullable_to_non_nullable
as String,columns: null == columns ? _self.columns : columns // ignore: cast_nullable_to_non_nullable
as int,width: null == width ? _self.width : width // ignore: cast_nullable_to_non_nullable
as int,height: null == height ? _self.height : height // ignore: cast_nullable_to_non_nullable
as int,escpos: null == escpos ? _self.escpos : escpos // ignore: cast_nullable_to_non_nullable
as String,png: null == png ? _self.png : png // ignore: cast_nullable_to_non_nullable
as String,
  ));
}

}


/// Adds pattern-matching-related methods to [POSReceiptLogo].
extension POSReceiptLogoPatterns on POSReceiptLogo {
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

@optionalTypeArgs TResult maybeMap<TResult extends Object?>(TResult Function( _POSReceiptLogo value)?  $default,{required TResult orElse(),}){
final _that = this;
switch (_that) {
case _POSReceiptLogo() when $default != null:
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

@optionalTypeArgs TResult map<TResult extends Object?>(TResult Function( _POSReceiptLogo value)  $default,){
final _that = this;
switch (_that) {
case _POSReceiptLogo():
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

@optionalTypeArgs TResult? mapOrNull<TResult extends Object?>(TResult? Function( _POSReceiptLogo value)?  $default,){
final _that = this;
switch (_that) {
case _POSReceiptLogo() when $default != null:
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

@optionalTypeArgs TResult maybeWhen<TResult extends Object?>(TResult Function( String version,  int columns,  int width,  int height,  String escpos,  String png)?  $default,{required TResult orElse(),}) {final _that = this;
switch (_that) {
case _POSReceiptLogo() when $default != null:
return $default(_that.version,_that.columns,_that.width,_that.height,_that.escpos,_that.png);case _:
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

@optionalTypeArgs TResult when<TResult extends Object?>(TResult Function( String version,  int columns,  int width,  int height,  String escpos,  String png)  $default,) {final _that = this;
switch (_that) {
case _POSReceiptLogo():
return $default(_that.version,_that.columns,_that.width,_that.height,_that.escpos,_that.png);case _:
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

@optionalTypeArgs TResult? whenOrNull<TResult extends Object?>(TResult? Function( String version,  int columns,  int width,  int height,  String escpos,  String png)?  $default,) {final _that = this;
switch (_that) {
case _POSReceiptLogo() when $default != null:
return $default(_that.version,_that.columns,_that.width,_that.height,_that.escpos,_that.png);case _:
  return null;

}
}

}

/// @nodoc
@JsonSerializable()

class _POSReceiptLogo implements POSReceiptLogo {
  const _POSReceiptLogo({required this.version, required this.columns, required this.width, required this.height, required this.escpos, required this.png});
  factory _POSReceiptLogo.fromJson(Map<String, dynamic> json) => _$POSReceiptLogoFromJson(json);

@override final  String version;
@override final  int columns;
@override final  int width;
@override final  int height;
@override final  String escpos;
@override final  String png;

/// Create a copy of POSReceiptLogo
/// with the given fields replaced by the non-null parameter values.
@override @JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
_$POSReceiptLogoCopyWith<_POSReceiptLogo> get copyWith => __$POSReceiptLogoCopyWithImpl<_POSReceiptLogo>(this, _$identity);

@override
Map<String, dynamic> toJson() {
  return _$POSReceiptLogoToJson(this, );
}

@override
bool operator ==(Object other) {
    return identical(this, other) || (other.runtimeType == runtimeType&&other is _POSReceiptLogo&&(identical(other.version, version) || other.version == version)&&(identical(other.columns, columns) || other.columns == columns)&&(identical(other.width, width) || other.width == width)&&(identical(other.height, height) || other.height == height)&&(identical(other.escpos, escpos) || other.escpos == escpos)&&(identical(other.png, png) || other.png == png));
}

@JsonKey(includeFromJson: false, includeToJson: false)
@override
int get hashCode {
    return Object.hash(runtimeType,version,columns,width,height,escpos,png);
}

@override
String toString() {
    return 'POSReceiptLogo(version: $version, columns: $columns, width: $width, height: $height, escpos: $escpos, png: $png)';
}


}

/// @nodoc
abstract mixin class _$POSReceiptLogoCopyWith<$Res> implements $POSReceiptLogoCopyWith<$Res> {
  factory _$POSReceiptLogoCopyWith(_POSReceiptLogo value, $Res Function(_POSReceiptLogo) _then) = __$POSReceiptLogoCopyWithImpl;
@override @useResult
$Res call({
 String version, int columns, int width, int height, String escpos, String png
});




}
/// @nodoc
class __$POSReceiptLogoCopyWithImpl<$Res>
    implements _$POSReceiptLogoCopyWith<$Res> {
  __$POSReceiptLogoCopyWithImpl(this._self, this._then);

  final _POSReceiptLogo _self;
  final $Res Function(_POSReceiptLogo) _then;

/// Create a copy of POSReceiptLogo
/// with the given fields replaced by the non-null parameter values.
@override @pragma('vm:prefer-inline') $Res call({Object? version = null,Object? columns = null,Object? width = null,Object? height = null,Object? escpos = null,Object? png = null,}) {
  return _then(_POSReceiptLogo(
version: null == version ? _self.version : version // ignore: cast_nullable_to_non_nullable
as String,columns: null == columns ? _self.columns : columns // ignore: cast_nullable_to_non_nullable
as int,width: null == width ? _self.width : width // ignore: cast_nullable_to_non_nullable
as int,height: null == height ? _self.height : height // ignore: cast_nullable_to_non_nullable
as int,escpos: null == escpos ? _self.escpos : escpos // ignore: cast_nullable_to_non_nullable
as String,png: null == png ? _self.png : png // ignore: cast_nullable_to_non_nullable
as String,
  ));
}


}


/// @nodoc
mixin _$POSTenderDTO {

/// The method's code, sent as it is: the server accepts every code it ever offered, so
/// a sale queued on an older list still goes through.
 String get method; num get amount;/// Required for every non-cash method: the money landed in a specific account.
@JsonKey(name: 'account_id') String? get accountId; String? get reference;
/// Create a copy of POSTenderDTO
/// with the given fields replaced by the non-null parameter values.
@JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
$POSTenderDTOCopyWith<POSTenderDTO> get copyWith => _$POSTenderDTOCopyWithImpl<POSTenderDTO>(this as POSTenderDTO, _$identity);

  /// Serializes this POSTenderDTO to a JSON map.
  Map<String, dynamic> toJson();


@override
bool operator ==(Object other) {
  final _this = this as POSTenderDTO;
  return identical(this, other) || (other.runtimeType == runtimeType&&other is POSTenderDTO&&(identical(other.method, _this.method) || other.method == _this.method)&&(identical(other.amount, _this.amount) || other.amount == _this.amount)&&(identical(other.accountId, _this.accountId) || other.accountId == _this.accountId)&&(identical(other.reference, _this.reference) || other.reference == _this.reference));
}

@JsonKey(includeFromJson: false, includeToJson: false)
@override
int get hashCode {
  final _this = this as POSTenderDTO;
  return Object.hash(runtimeType,_this.method,_this.amount,_this.accountId,_this.reference);
}

@override
String toString() {
  final _this = this as POSTenderDTO;
  return 'POSTenderDTO(method: ${_this.method}, amount: ${_this.amount}, accountId: ${_this.accountId}, reference: ${_this.reference})';
}


}

/// @nodoc
abstract mixin class $POSTenderDTOCopyWith<$Res>  {
  factory $POSTenderDTOCopyWith(POSTenderDTO value, $Res Function(POSTenderDTO) _then) = _$POSTenderDTOCopyWithImpl;
@useResult
$Res call({
 String method, num amount,@JsonKey(name: 'account_id') String? accountId, String? reference
});




}
/// @nodoc
class _$POSTenderDTOCopyWithImpl<$Res>
    implements $POSTenderDTOCopyWith<$Res> {
  _$POSTenderDTOCopyWithImpl(this._self, this._then);

  final POSTenderDTO _self;
  final $Res Function(POSTenderDTO) _then;

/// Create a copy of POSTenderDTO
/// with the given fields replaced by the non-null parameter values.
@pragma('vm:prefer-inline') @override $Res call({Object? method = null,Object? amount = null,Object? accountId = freezed,Object? reference = freezed,}) {
  return _then(POSTenderDTO(
method: null == method ? _self.method : method // ignore: cast_nullable_to_non_nullable
as String,amount: null == amount ? _self.amount : amount // ignore: cast_nullable_to_non_nullable
as num,accountId: freezed == accountId ? _self.accountId : accountId // ignore: cast_nullable_to_non_nullable
as String?,reference: freezed == reference ? _self.reference : reference // ignore: cast_nullable_to_non_nullable
as String?,
  ));
}

}


/// Adds pattern-matching-related methods to [POSTenderDTO].
extension POSTenderDTOPatterns on POSTenderDTO {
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

@optionalTypeArgs TResult maybeMap<TResult extends Object?>(TResult Function( _POSTenderDTO value)?  $default,{required TResult orElse(),}){
final _that = this;
switch (_that) {
case _POSTenderDTO() when $default != null:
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

@optionalTypeArgs TResult map<TResult extends Object?>(TResult Function( _POSTenderDTO value)  $default,){
final _that = this;
switch (_that) {
case _POSTenderDTO():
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

@optionalTypeArgs TResult? mapOrNull<TResult extends Object?>(TResult? Function( _POSTenderDTO value)?  $default,){
final _that = this;
switch (_that) {
case _POSTenderDTO() when $default != null:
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

@optionalTypeArgs TResult maybeWhen<TResult extends Object?>(TResult Function( String method,  num amount, @JsonKey(name: 'account_id')  String? accountId,  String? reference)?  $default,{required TResult orElse(),}) {final _that = this;
switch (_that) {
case _POSTenderDTO() when $default != null:
return $default(_that.method,_that.amount,_that.accountId,_that.reference);case _:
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

@optionalTypeArgs TResult when<TResult extends Object?>(TResult Function( String method,  num amount, @JsonKey(name: 'account_id')  String? accountId,  String? reference)  $default,) {final _that = this;
switch (_that) {
case _POSTenderDTO():
return $default(_that.method,_that.amount,_that.accountId,_that.reference);case _:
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

@optionalTypeArgs TResult? whenOrNull<TResult extends Object?>(TResult? Function( String method,  num amount, @JsonKey(name: 'account_id')  String? accountId,  String? reference)?  $default,) {final _that = this;
switch (_that) {
case _POSTenderDTO() when $default != null:
return $default(_that.method,_that.amount,_that.accountId,_that.reference);case _:
  return null;

}
}

}

/// @nodoc

@JsonSerializable(includeIfNull: false)
class _POSTenderDTO implements POSTenderDTO {
  const _POSTenderDTO({required this.method, required this.amount, @JsonKey(name: 'account_id') this.accountId, this.reference});
  factory _POSTenderDTO.fromJson(Map<String, dynamic> json) => _$POSTenderDTOFromJson(json);

/// The method's code, sent as it is: the server accepts every code it ever offered, so
/// a sale queued on an older list still goes through.
@override final  String method;
@override final  num amount;
/// Required for every non-cash method: the money landed in a specific account.
@override@JsonKey(name: 'account_id') final  String? accountId;
@override final  String? reference;

/// Create a copy of POSTenderDTO
/// with the given fields replaced by the non-null parameter values.
@override @JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
_$POSTenderDTOCopyWith<_POSTenderDTO> get copyWith => __$POSTenderDTOCopyWithImpl<_POSTenderDTO>(this, _$identity);

@override
Map<String, dynamic> toJson() {
  return _$POSTenderDTOToJson(this, );
}

@override
bool operator ==(Object other) {
    return identical(this, other) || (other.runtimeType == runtimeType&&other is _POSTenderDTO&&(identical(other.method, method) || other.method == method)&&(identical(other.amount, amount) || other.amount == amount)&&(identical(other.accountId, accountId) || other.accountId == accountId)&&(identical(other.reference, reference) || other.reference == reference));
}

@JsonKey(includeFromJson: false, includeToJson: false)
@override
int get hashCode {
    return Object.hash(runtimeType,method,amount,accountId,reference);
}

@override
String toString() {
    return 'POSTenderDTO(method: $method, amount: $amount, accountId: $accountId, reference: $reference)';
}


}

/// @nodoc
abstract mixin class _$POSTenderDTOCopyWith<$Res> implements $POSTenderDTOCopyWith<$Res> {
  factory _$POSTenderDTOCopyWith(_POSTenderDTO value, $Res Function(_POSTenderDTO) _then) = __$POSTenderDTOCopyWithImpl;
@override @useResult
$Res call({
 String method, num amount,@JsonKey(name: 'account_id') String? accountId, String? reference
});




}
/// @nodoc
class __$POSTenderDTOCopyWithImpl<$Res>
    implements _$POSTenderDTOCopyWith<$Res> {
  __$POSTenderDTOCopyWithImpl(this._self, this._then);

  final _POSTenderDTO _self;
  final $Res Function(_POSTenderDTO) _then;

/// Create a copy of POSTenderDTO
/// with the given fields replaced by the non-null parameter values.
@override @pragma('vm:prefer-inline') $Res call({Object? method = null,Object? amount = null,Object? accountId = freezed,Object? reference = freezed,}) {
  return _then(_POSTenderDTO(
method: null == method ? _self.method : method // ignore: cast_nullable_to_non_nullable
as String,amount: null == amount ? _self.amount : amount // ignore: cast_nullable_to_non_nullable
as num,accountId: freezed == accountId ? _self.accountId : accountId // ignore: cast_nullable_to_non_nullable
as String?,reference: freezed == reference ? _self.reference : reference // ignore: cast_nullable_to_non_nullable
as String?,
  ));
}


}


/// @nodoc
mixin _$POSQuickCustomerDTO {

 String get name; String? get phone; String? get email;/// The answers to the company's contact attributes by field key
/// (`formEntryPayload` in `pn_pos`). Null when none were asked or given.
 Map<String, Object?>? get attributes;
/// Create a copy of POSQuickCustomerDTO
/// with the given fields replaced by the non-null parameter values.
@JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
$POSQuickCustomerDTOCopyWith<POSQuickCustomerDTO> get copyWith => _$POSQuickCustomerDTOCopyWithImpl<POSQuickCustomerDTO>(this as POSQuickCustomerDTO, _$identity);

  /// Serializes this POSQuickCustomerDTO to a JSON map.
  Map<String, dynamic> toJson();


@override
bool operator ==(Object other) {
  final _this = this as POSQuickCustomerDTO;
  return identical(this, other) || (other.runtimeType == runtimeType&&other is POSQuickCustomerDTO&&(identical(other.name, _this.name) || other.name == _this.name)&&(identical(other.phone, _this.phone) || other.phone == _this.phone)&&(identical(other.email, _this.email) || other.email == _this.email)&&const DeepCollectionEquality().equals(other.attributes, _this.attributes));
}

@JsonKey(includeFromJson: false, includeToJson: false)
@override
int get hashCode {
  final _this = this as POSQuickCustomerDTO;
  return Object.hash(runtimeType,_this.name,_this.phone,_this.email,const DeepCollectionEquality().hash(_this.attributes));
}

@override
String toString() {
  final _this = this as POSQuickCustomerDTO;
  return 'POSQuickCustomerDTO(name: ${_this.name}, phone: ${_this.phone}, email: ${_this.email}, attributes: ${_this.attributes})';
}


}

/// @nodoc
abstract mixin class $POSQuickCustomerDTOCopyWith<$Res>  {
  factory $POSQuickCustomerDTOCopyWith(POSQuickCustomerDTO value, $Res Function(POSQuickCustomerDTO) _then) = _$POSQuickCustomerDTOCopyWithImpl;
@useResult
$Res call({
 String name, String? phone, String? email, Map<String, Object?>? attributes
});




}
/// @nodoc
class _$POSQuickCustomerDTOCopyWithImpl<$Res>
    implements $POSQuickCustomerDTOCopyWith<$Res> {
  _$POSQuickCustomerDTOCopyWithImpl(this._self, this._then);

  final POSQuickCustomerDTO _self;
  final $Res Function(POSQuickCustomerDTO) _then;

/// Create a copy of POSQuickCustomerDTO
/// with the given fields replaced by the non-null parameter values.
@pragma('vm:prefer-inline') @override $Res call({Object? name = null,Object? phone = freezed,Object? email = freezed,Object? attributes = freezed,}) {
  return _then(POSQuickCustomerDTO(
name: null == name ? _self.name : name // ignore: cast_nullable_to_non_nullable
as String,phone: freezed == phone ? _self.phone : phone // ignore: cast_nullable_to_non_nullable
as String?,email: freezed == email ? _self.email : email // ignore: cast_nullable_to_non_nullable
as String?,attributes: freezed == attributes ? _self.attributes : attributes // ignore: cast_nullable_to_non_nullable
as Map<String, Object?>?,
  ));
}

}


/// Adds pattern-matching-related methods to [POSQuickCustomerDTO].
extension POSQuickCustomerDTOPatterns on POSQuickCustomerDTO {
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

@optionalTypeArgs TResult maybeMap<TResult extends Object?>(TResult Function( _POSQuickCustomerDTO value)?  $default,{required TResult orElse(),}){
final _that = this;
switch (_that) {
case _POSQuickCustomerDTO() when $default != null:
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

@optionalTypeArgs TResult map<TResult extends Object?>(TResult Function( _POSQuickCustomerDTO value)  $default,){
final _that = this;
switch (_that) {
case _POSQuickCustomerDTO():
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

@optionalTypeArgs TResult? mapOrNull<TResult extends Object?>(TResult? Function( _POSQuickCustomerDTO value)?  $default,){
final _that = this;
switch (_that) {
case _POSQuickCustomerDTO() when $default != null:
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

@optionalTypeArgs TResult maybeWhen<TResult extends Object?>(TResult Function( String name,  String? phone,  String? email,  Map<String, Object?>? attributes)?  $default,{required TResult orElse(),}) {final _that = this;
switch (_that) {
case _POSQuickCustomerDTO() when $default != null:
return $default(_that.name,_that.phone,_that.email,_that.attributes);case _:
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

@optionalTypeArgs TResult when<TResult extends Object?>(TResult Function( String name,  String? phone,  String? email,  Map<String, Object?>? attributes)  $default,) {final _that = this;
switch (_that) {
case _POSQuickCustomerDTO():
return $default(_that.name,_that.phone,_that.email,_that.attributes);case _:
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

@optionalTypeArgs TResult? whenOrNull<TResult extends Object?>(TResult? Function( String name,  String? phone,  String? email,  Map<String, Object?>? attributes)?  $default,) {final _that = this;
switch (_that) {
case _POSQuickCustomerDTO() when $default != null:
return $default(_that.name,_that.phone,_that.email,_that.attributes);case _:
  return null;

}
}

}

/// @nodoc

@JsonSerializable(includeIfNull: false)
class _POSQuickCustomerDTO implements POSQuickCustomerDTO {
  const _POSQuickCustomerDTO({required this.name, this.phone, this.email,  Map<String, Object?>? attributes}): _attributes = attributes;
  factory _POSQuickCustomerDTO.fromJson(Map<String, dynamic> json) => _$POSQuickCustomerDTOFromJson(json);

@override final  String name;
@override final  String? phone;
@override final  String? email;
/// The answers to the company's contact attributes by field key
/// (`formEntryPayload` in `pn_pos`). Null when none were asked or given.
 final  Map<String, Object?>? _attributes;
/// The answers to the company's contact attributes by field key
/// (`formEntryPayload` in `pn_pos`). Null when none were asked or given.
@override Map<String, Object?>? get attributes {
  final value = _attributes;
  if (value == null) return null;
  if (_attributes is EqualUnmodifiableMapView) return _attributes;
  // ignore: implicit_dynamic_type
  return EqualUnmodifiableMapView(value);
}


/// Create a copy of POSQuickCustomerDTO
/// with the given fields replaced by the non-null parameter values.
@override @JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
_$POSQuickCustomerDTOCopyWith<_POSQuickCustomerDTO> get copyWith => __$POSQuickCustomerDTOCopyWithImpl<_POSQuickCustomerDTO>(this, _$identity);

@override
Map<String, dynamic> toJson() {
  return _$POSQuickCustomerDTOToJson(this, );
}

@override
bool operator ==(Object other) {
    return identical(this, other) || (other.runtimeType == runtimeType&&other is _POSQuickCustomerDTO&&(identical(other.name, name) || other.name == name)&&(identical(other.phone, phone) || other.phone == phone)&&(identical(other.email, email) || other.email == email)&&const DeepCollectionEquality().equals(other.attributes, _attributes));
}

@JsonKey(includeFromJson: false, includeToJson: false)
@override
int get hashCode {
    return Object.hash(runtimeType,name,phone,email,const DeepCollectionEquality().hash(_attributes));
}

@override
String toString() {
    return 'POSQuickCustomerDTO(name: $name, phone: $phone, email: $email, attributes: $attributes)';
}


}

/// @nodoc
abstract mixin class _$POSQuickCustomerDTOCopyWith<$Res> implements $POSQuickCustomerDTOCopyWith<$Res> {
  factory _$POSQuickCustomerDTOCopyWith(_POSQuickCustomerDTO value, $Res Function(_POSQuickCustomerDTO) _then) = __$POSQuickCustomerDTOCopyWithImpl;
@override @useResult
$Res call({
 String name, String? phone, String? email, Map<String, Object?>? attributes
});




}
/// @nodoc
class __$POSQuickCustomerDTOCopyWithImpl<$Res>
    implements _$POSQuickCustomerDTOCopyWith<$Res> {
  __$POSQuickCustomerDTOCopyWithImpl(this._self, this._then);

  final _POSQuickCustomerDTO _self;
  final $Res Function(_POSQuickCustomerDTO) _then;

/// Create a copy of POSQuickCustomerDTO
/// with the given fields replaced by the non-null parameter values.
@override @pragma('vm:prefer-inline') $Res call({Object? name = null,Object? phone = freezed,Object? email = freezed,Object? attributes = freezed,}) {
  return _then(_POSQuickCustomerDTO(
name: null == name ? _self.name : name // ignore: cast_nullable_to_non_nullable
as String,phone: freezed == phone ? _self.phone : phone // ignore: cast_nullable_to_non_nullable
as String?,email: freezed == email ? _self.email : email // ignore: cast_nullable_to_non_nullable
as String?,attributes: freezed == attributes ? _self._attributes : attributes // ignore: cast_nullable_to_non_nullable
as Map<String, Object?>?,
  ));
}


}


/// @nodoc
mixin _$POSQuickProductDTO {

 String get name;@JsonKey(name: 'sell_price') num get sellPrice;@JsonKey(name: 'unit_id') String? get unitId;/// Of the product's own unit. Null when the cashier left it empty.
 String? get barcode;
/// Create a copy of POSQuickProductDTO
/// with the given fields replaced by the non-null parameter values.
@JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
$POSQuickProductDTOCopyWith<POSQuickProductDTO> get copyWith => _$POSQuickProductDTOCopyWithImpl<POSQuickProductDTO>(this as POSQuickProductDTO, _$identity);

  /// Serializes this POSQuickProductDTO to a JSON map.
  Map<String, dynamic> toJson();


@override
bool operator ==(Object other) {
  final _this = this as POSQuickProductDTO;
  return identical(this, other) || (other.runtimeType == runtimeType&&other is POSQuickProductDTO&&(identical(other.name, _this.name) || other.name == _this.name)&&(identical(other.sellPrice, _this.sellPrice) || other.sellPrice == _this.sellPrice)&&(identical(other.unitId, _this.unitId) || other.unitId == _this.unitId)&&(identical(other.barcode, _this.barcode) || other.barcode == _this.barcode));
}

@JsonKey(includeFromJson: false, includeToJson: false)
@override
int get hashCode {
  final _this = this as POSQuickProductDTO;
  return Object.hash(runtimeType,_this.name,_this.sellPrice,_this.unitId,_this.barcode);
}

@override
String toString() {
  final _this = this as POSQuickProductDTO;
  return 'POSQuickProductDTO(name: ${_this.name}, sellPrice: ${_this.sellPrice}, unitId: ${_this.unitId}, barcode: ${_this.barcode})';
}


}

/// @nodoc
abstract mixin class $POSQuickProductDTOCopyWith<$Res>  {
  factory $POSQuickProductDTOCopyWith(POSQuickProductDTO value, $Res Function(POSQuickProductDTO) _then) = _$POSQuickProductDTOCopyWithImpl;
@useResult
$Res call({
 String name,@JsonKey(name: 'sell_price') num sellPrice,@JsonKey(name: 'unit_id') String? unitId, String? barcode
});




}
/// @nodoc
class _$POSQuickProductDTOCopyWithImpl<$Res>
    implements $POSQuickProductDTOCopyWith<$Res> {
  _$POSQuickProductDTOCopyWithImpl(this._self, this._then);

  final POSQuickProductDTO _self;
  final $Res Function(POSQuickProductDTO) _then;

/// Create a copy of POSQuickProductDTO
/// with the given fields replaced by the non-null parameter values.
@pragma('vm:prefer-inline') @override $Res call({Object? name = null,Object? sellPrice = null,Object? unitId = freezed,Object? barcode = freezed,}) {
  return _then(POSQuickProductDTO(
name: null == name ? _self.name : name // ignore: cast_nullable_to_non_nullable
as String,sellPrice: null == sellPrice ? _self.sellPrice : sellPrice // ignore: cast_nullable_to_non_nullable
as num,unitId: freezed == unitId ? _self.unitId : unitId // ignore: cast_nullable_to_non_nullable
as String?,barcode: freezed == barcode ? _self.barcode : barcode // ignore: cast_nullable_to_non_nullable
as String?,
  ));
}

}


/// Adds pattern-matching-related methods to [POSQuickProductDTO].
extension POSQuickProductDTOPatterns on POSQuickProductDTO {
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

@optionalTypeArgs TResult maybeMap<TResult extends Object?>(TResult Function( _POSQuickProductDTO value)?  $default,{required TResult orElse(),}){
final _that = this;
switch (_that) {
case _POSQuickProductDTO() when $default != null:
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

@optionalTypeArgs TResult map<TResult extends Object?>(TResult Function( _POSQuickProductDTO value)  $default,){
final _that = this;
switch (_that) {
case _POSQuickProductDTO():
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

@optionalTypeArgs TResult? mapOrNull<TResult extends Object?>(TResult? Function( _POSQuickProductDTO value)?  $default,){
final _that = this;
switch (_that) {
case _POSQuickProductDTO() when $default != null:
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

@optionalTypeArgs TResult maybeWhen<TResult extends Object?>(TResult Function( String name, @JsonKey(name: 'sell_price')  num sellPrice, @JsonKey(name: 'unit_id')  String? unitId,  String? barcode)?  $default,{required TResult orElse(),}) {final _that = this;
switch (_that) {
case _POSQuickProductDTO() when $default != null:
return $default(_that.name,_that.sellPrice,_that.unitId,_that.barcode);case _:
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

@optionalTypeArgs TResult when<TResult extends Object?>(TResult Function( String name, @JsonKey(name: 'sell_price')  num sellPrice, @JsonKey(name: 'unit_id')  String? unitId,  String? barcode)  $default,) {final _that = this;
switch (_that) {
case _POSQuickProductDTO():
return $default(_that.name,_that.sellPrice,_that.unitId,_that.barcode);case _:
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

@optionalTypeArgs TResult? whenOrNull<TResult extends Object?>(TResult? Function( String name, @JsonKey(name: 'sell_price')  num sellPrice, @JsonKey(name: 'unit_id')  String? unitId,  String? barcode)?  $default,) {final _that = this;
switch (_that) {
case _POSQuickProductDTO() when $default != null:
return $default(_that.name,_that.sellPrice,_that.unitId,_that.barcode);case _:
  return null;

}
}

}

/// @nodoc

@JsonSerializable(includeIfNull: false)
class _POSQuickProductDTO implements POSQuickProductDTO {
  const _POSQuickProductDTO({required this.name, @JsonKey(name: 'sell_price') required this.sellPrice, @JsonKey(name: 'unit_id') this.unitId, this.barcode});
  factory _POSQuickProductDTO.fromJson(Map<String, dynamic> json) => _$POSQuickProductDTOFromJson(json);

@override final  String name;
@override@JsonKey(name: 'sell_price') final  num sellPrice;
@override@JsonKey(name: 'unit_id') final  String? unitId;
/// Of the product's own unit. Null when the cashier left it empty.
@override final  String? barcode;

/// Create a copy of POSQuickProductDTO
/// with the given fields replaced by the non-null parameter values.
@override @JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
_$POSQuickProductDTOCopyWith<_POSQuickProductDTO> get copyWith => __$POSQuickProductDTOCopyWithImpl<_POSQuickProductDTO>(this, _$identity);

@override
Map<String, dynamic> toJson() {
  return _$POSQuickProductDTOToJson(this, );
}

@override
bool operator ==(Object other) {
    return identical(this, other) || (other.runtimeType == runtimeType&&other is _POSQuickProductDTO&&(identical(other.name, name) || other.name == name)&&(identical(other.sellPrice, sellPrice) || other.sellPrice == sellPrice)&&(identical(other.unitId, unitId) || other.unitId == unitId)&&(identical(other.barcode, barcode) || other.barcode == barcode));
}

@JsonKey(includeFromJson: false, includeToJson: false)
@override
int get hashCode {
    return Object.hash(runtimeType,name,sellPrice,unitId,barcode);
}

@override
String toString() {
    return 'POSQuickProductDTO(name: $name, sellPrice: $sellPrice, unitId: $unitId, barcode: $barcode)';
}


}

/// @nodoc
abstract mixin class _$POSQuickProductDTOCopyWith<$Res> implements $POSQuickProductDTOCopyWith<$Res> {
  factory _$POSQuickProductDTOCopyWith(_POSQuickProductDTO value, $Res Function(_POSQuickProductDTO) _then) = __$POSQuickProductDTOCopyWithImpl;
@override @useResult
$Res call({
 String name,@JsonKey(name: 'sell_price') num sellPrice,@JsonKey(name: 'unit_id') String? unitId, String? barcode
});




}
/// @nodoc
class __$POSQuickProductDTOCopyWithImpl<$Res>
    implements _$POSQuickProductDTOCopyWith<$Res> {
  __$POSQuickProductDTOCopyWithImpl(this._self, this._then);

  final _POSQuickProductDTO _self;
  final $Res Function(_POSQuickProductDTO) _then;

/// Create a copy of POSQuickProductDTO
/// with the given fields replaced by the non-null parameter values.
@override @pragma('vm:prefer-inline') $Res call({Object? name = null,Object? sellPrice = null,Object? unitId = freezed,Object? barcode = freezed,}) {
  return _then(_POSQuickProductDTO(
name: null == name ? _self.name : name // ignore: cast_nullable_to_non_nullable
as String,sellPrice: null == sellPrice ? _self.sellPrice : sellPrice // ignore: cast_nullable_to_non_nullable
as num,unitId: freezed == unitId ? _self.unitId : unitId // ignore: cast_nullable_to_non_nullable
as String?,barcode: freezed == barcode ? _self.barcode : barcode // ignore: cast_nullable_to_non_nullable
as String?,
  ));
}


}


/// @nodoc
mixin _$POSCatalogResponse {

/// Keep the version of the first page: it is read before the products, so a change made while
/// the pages are read gives another version on the next read.
 String get version;/// True when the version sent is still the current one; [products] is then empty.
 bool get unchanged; List<Product> get products;/// The `after` of the next page, null on the last one.
 String? get next;@JsonKey(name: 'synced_at') String get syncedAt;
/// Create a copy of POSCatalogResponse
/// with the given fields replaced by the non-null parameter values.
@JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
$POSCatalogResponseCopyWith<POSCatalogResponse> get copyWith => _$POSCatalogResponseCopyWithImpl<POSCatalogResponse>(this as POSCatalogResponse, _$identity);

  /// Serializes this POSCatalogResponse to a JSON map.
  Map<String, dynamic> toJson();


@override
bool operator ==(Object other) {
  final _this = this as POSCatalogResponse;
  return identical(this, other) || (other.runtimeType == runtimeType&&other is POSCatalogResponse&&(identical(other.version, _this.version) || other.version == _this.version)&&(identical(other.unchanged, _this.unchanged) || other.unchanged == _this.unchanged)&&const DeepCollectionEquality().equals(other.products, _this.products)&&(identical(other.next, _this.next) || other.next == _this.next)&&(identical(other.syncedAt, _this.syncedAt) || other.syncedAt == _this.syncedAt));
}

@JsonKey(includeFromJson: false, includeToJson: false)
@override
int get hashCode {
  final _this = this as POSCatalogResponse;
  return Object.hash(runtimeType,_this.version,_this.unchanged,const DeepCollectionEquality().hash(_this.products),_this.next,_this.syncedAt);
}

@override
String toString() {
  final _this = this as POSCatalogResponse;
  return 'POSCatalogResponse(version: ${_this.version}, unchanged: ${_this.unchanged}, products: ${_this.products}, next: ${_this.next}, syncedAt: ${_this.syncedAt})';
}


}

/// @nodoc
abstract mixin class $POSCatalogResponseCopyWith<$Res>  {
  factory $POSCatalogResponseCopyWith(POSCatalogResponse value, $Res Function(POSCatalogResponse) _then) = _$POSCatalogResponseCopyWithImpl;
@useResult
$Res call({
 String version, bool unchanged, List<Product> products, String? next,@JsonKey(name: 'synced_at') String syncedAt
});




}
/// @nodoc
class _$POSCatalogResponseCopyWithImpl<$Res>
    implements $POSCatalogResponseCopyWith<$Res> {
  _$POSCatalogResponseCopyWithImpl(this._self, this._then);

  final POSCatalogResponse _self;
  final $Res Function(POSCatalogResponse) _then;

/// Create a copy of POSCatalogResponse
/// with the given fields replaced by the non-null parameter values.
@pragma('vm:prefer-inline') @override $Res call({Object? version = null,Object? unchanged = null,Object? products = null,Object? next = freezed,Object? syncedAt = null,}) {
  return _then(POSCatalogResponse(
version: null == version ? _self.version : version // ignore: cast_nullable_to_non_nullable
as String,unchanged: null == unchanged ? _self.unchanged : unchanged // ignore: cast_nullable_to_non_nullable
as bool,products: null == products ? _self.products : products // ignore: cast_nullable_to_non_nullable
as List<Product>,next: freezed == next ? _self.next : next // ignore: cast_nullable_to_non_nullable
as String?,syncedAt: null == syncedAt ? _self.syncedAt : syncedAt // ignore: cast_nullable_to_non_nullable
as String,
  ));
}

}


/// Adds pattern-matching-related methods to [POSCatalogResponse].
extension POSCatalogResponsePatterns on POSCatalogResponse {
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

@optionalTypeArgs TResult maybeMap<TResult extends Object?>(TResult Function( _POSCatalogResponse value)?  $default,{required TResult orElse(),}){
final _that = this;
switch (_that) {
case _POSCatalogResponse() when $default != null:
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

@optionalTypeArgs TResult map<TResult extends Object?>(TResult Function( _POSCatalogResponse value)  $default,){
final _that = this;
switch (_that) {
case _POSCatalogResponse():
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

@optionalTypeArgs TResult? mapOrNull<TResult extends Object?>(TResult? Function( _POSCatalogResponse value)?  $default,){
final _that = this;
switch (_that) {
case _POSCatalogResponse() when $default != null:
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

@optionalTypeArgs TResult maybeWhen<TResult extends Object?>(TResult Function( String version,  bool unchanged,  List<Product> products,  String? next, @JsonKey(name: 'synced_at')  String syncedAt)?  $default,{required TResult orElse(),}) {final _that = this;
switch (_that) {
case _POSCatalogResponse() when $default != null:
return $default(_that.version,_that.unchanged,_that.products,_that.next,_that.syncedAt);case _:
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

@optionalTypeArgs TResult when<TResult extends Object?>(TResult Function( String version,  bool unchanged,  List<Product> products,  String? next, @JsonKey(name: 'synced_at')  String syncedAt)  $default,) {final _that = this;
switch (_that) {
case _POSCatalogResponse():
return $default(_that.version,_that.unchanged,_that.products,_that.next,_that.syncedAt);case _:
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

@optionalTypeArgs TResult? whenOrNull<TResult extends Object?>(TResult? Function( String version,  bool unchanged,  List<Product> products,  String? next, @JsonKey(name: 'synced_at')  String syncedAt)?  $default,) {final _that = this;
switch (_that) {
case _POSCatalogResponse() when $default != null:
return $default(_that.version,_that.unchanged,_that.products,_that.next,_that.syncedAt);case _:
  return null;

}
}

}

/// @nodoc

@JsonSerializable(explicitToJson: true)
class _POSCatalogResponse implements POSCatalogResponse {
  const _POSCatalogResponse({this.version = '', this.unchanged = false,  List<Product> products = const <Product>[], this.next, @JsonKey(name: 'synced_at') this.syncedAt = ''}): _products = products;
  factory _POSCatalogResponse.fromJson(Map<String, dynamic> json) => _$POSCatalogResponseFromJson(json);

/// Keep the version of the first page: it is read before the products, so a change made while
/// the pages are read gives another version on the next read.
@override@JsonKey() final  String version;
/// True when the version sent is still the current one; [products] is then empty.
@override@JsonKey() final  bool unchanged;
 final  List<Product> _products;
@override@JsonKey() List<Product> get products {
  if (_products is EqualUnmodifiableListView) return _products;
  // ignore: implicit_dynamic_type
  return EqualUnmodifiableListView(_products);
}

/// The `after` of the next page, null on the last one.
@override final  String? next;
@override@JsonKey(name: 'synced_at') final  String syncedAt;

/// Create a copy of POSCatalogResponse
/// with the given fields replaced by the non-null parameter values.
@override @JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
_$POSCatalogResponseCopyWith<_POSCatalogResponse> get copyWith => __$POSCatalogResponseCopyWithImpl<_POSCatalogResponse>(this, _$identity);

@override
Map<String, dynamic> toJson() {
  return _$POSCatalogResponseToJson(this, );
}

@override
bool operator ==(Object other) {
    return identical(this, other) || (other.runtimeType == runtimeType&&other is _POSCatalogResponse&&(identical(other.version, version) || other.version == version)&&(identical(other.unchanged, unchanged) || other.unchanged == unchanged)&&const DeepCollectionEquality().equals(other.products, _products)&&(identical(other.next, next) || other.next == next)&&(identical(other.syncedAt, syncedAt) || other.syncedAt == syncedAt));
}

@JsonKey(includeFromJson: false, includeToJson: false)
@override
int get hashCode {
    return Object.hash(runtimeType,version,unchanged,const DeepCollectionEquality().hash(_products),next,syncedAt);
}

@override
String toString() {
    return 'POSCatalogResponse(version: $version, unchanged: $unchanged, products: $products, next: $next, syncedAt: $syncedAt)';
}


}

/// @nodoc
abstract mixin class _$POSCatalogResponseCopyWith<$Res> implements $POSCatalogResponseCopyWith<$Res> {
  factory _$POSCatalogResponseCopyWith(_POSCatalogResponse value, $Res Function(_POSCatalogResponse) _then) = __$POSCatalogResponseCopyWithImpl;
@override @useResult
$Res call({
 String version, bool unchanged, List<Product> products, String? next,@JsonKey(name: 'synced_at') String syncedAt
});




}
/// @nodoc
class __$POSCatalogResponseCopyWithImpl<$Res>
    implements _$POSCatalogResponseCopyWith<$Res> {
  __$POSCatalogResponseCopyWithImpl(this._self, this._then);

  final _POSCatalogResponse _self;
  final $Res Function(_POSCatalogResponse) _then;

/// Create a copy of POSCatalogResponse
/// with the given fields replaced by the non-null parameter values.
@override @pragma('vm:prefer-inline') $Res call({Object? version = null,Object? unchanged = null,Object? products = null,Object? next = freezed,Object? syncedAt = null,}) {
  return _then(_POSCatalogResponse(
version: null == version ? _self.version : version // ignore: cast_nullable_to_non_nullable
as String,unchanged: null == unchanged ? _self.unchanged : unchanged // ignore: cast_nullable_to_non_nullable
as bool,products: null == products ? _self._products : products // ignore: cast_nullable_to_non_nullable
as List<Product>,next: freezed == next ? _self.next : next // ignore: cast_nullable_to_non_nullable
as String?,syncedAt: null == syncedAt ? _self.syncedAt : syncedAt // ignore: cast_nullable_to_non_nullable
as String,
  ));
}


}

// dart format on
