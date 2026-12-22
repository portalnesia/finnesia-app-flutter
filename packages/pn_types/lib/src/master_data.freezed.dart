// GENERATED CODE - DO NOT MODIFY BY HAND
// coverage:ignore-file
// ignore_for_file: type=lint, type=warning, deprecated_member_use, deprecated_member_use_from_same_package
// ignore_for_file: unused_element, deprecated_member_use, deprecated_member_use_from_same_package, use_function_type_syntax_for_parameters, unnecessary_const, avoid_init_to_null, invalid_override_different_default_values_named, prefer_expression_function_bodies, annotate_overrides, invalid_annotation_target, unnecessary_question_mark

part of 'master_data.dart';

// **************************************************************************
// FreezedGenerator
// **************************************************************************

// GENERATED CODE - DO NOT MODIFY BY HAND
// dart format off
T _$identity<T>(T value) => value;

/// @nodoc
mixin _$Contact {

 String get id; String get name;/// The customer's number at the company; null on a contact without one.
 String? get code;/// A type this build does not know reads as `null`, like `ProductType`.
@JsonKey(unknownEnumValue: JsonKey.nullForUndefinedEnumValue) ContactType? get type;@JsonKey(name: 'company_name') String? get companyName; String? get email; String? get phone;/// Harga & Diskon Pelanggan: the customer's price and discount categories; null is Umum.
@JsonKey(name: 'price_category_id') String? get priceCategoryId;@JsonKey(name: 'discount_category_id') String? get discountCategoryId;/// The customer's starting discount, as a canonical formula such as "10+5".
@JsonKey(name: 'default_discount_formula') String? get defaultDiscountFormula;/// Whether the contact may still be picked. Absent reads true: a cached or older
/// record without the flag must not hide a person the server still offers.
@JsonKey(name: 'is_active') bool get isActive;/// `YYYY-MM-DD`.
@JsonKey(name: 'birth_date') String? get birthDate;/// The wire value (`male`, `female`); the till only shows it.
 String? get gender;@JsonKey(name: 'identity_number') String? get identityNumber;
/// Create a copy of Contact
/// with the given fields replaced by the non-null parameter values.
@JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
$ContactCopyWith<Contact> get copyWith => _$ContactCopyWithImpl<Contact>(this as Contact, _$identity);

  /// Serializes this Contact to a JSON map.
  Map<String, dynamic> toJson();


@override
bool operator ==(Object other) {
  final _this = this as Contact;
  return identical(this, other) || (other.runtimeType == runtimeType&&other is Contact&&(identical(other.id, _this.id) || other.id == _this.id)&&(identical(other.name, _this.name) || other.name == _this.name)&&(identical(other.code, _this.code) || other.code == _this.code)&&(identical(other.type, _this.type) || other.type == _this.type)&&(identical(other.companyName, _this.companyName) || other.companyName == _this.companyName)&&(identical(other.email, _this.email) || other.email == _this.email)&&(identical(other.phone, _this.phone) || other.phone == _this.phone)&&(identical(other.priceCategoryId, _this.priceCategoryId) || other.priceCategoryId == _this.priceCategoryId)&&(identical(other.discountCategoryId, _this.discountCategoryId) || other.discountCategoryId == _this.discountCategoryId)&&(identical(other.defaultDiscountFormula, _this.defaultDiscountFormula) || other.defaultDiscountFormula == _this.defaultDiscountFormula)&&(identical(other.isActive, _this.isActive) || other.isActive == _this.isActive)&&(identical(other.birthDate, _this.birthDate) || other.birthDate == _this.birthDate)&&(identical(other.gender, _this.gender) || other.gender == _this.gender)&&(identical(other.identityNumber, _this.identityNumber) || other.identityNumber == _this.identityNumber));
}

@JsonKey(includeFromJson: false, includeToJson: false)
@override
int get hashCode {
  final _this = this as Contact;
  return Object.hash(runtimeType,_this.id,_this.name,_this.code,_this.type,_this.companyName,_this.email,_this.phone,_this.priceCategoryId,_this.discountCategoryId,_this.defaultDiscountFormula,_this.isActive,_this.birthDate,_this.gender,_this.identityNumber);
}

@override
String toString() {
  final _this = this as Contact;
  return 'Contact(id: ${_this.id}, name: ${_this.name}, code: ${_this.code}, type: ${_this.type}, companyName: ${_this.companyName}, email: ${_this.email}, phone: ${_this.phone}, priceCategoryId: ${_this.priceCategoryId}, discountCategoryId: ${_this.discountCategoryId}, defaultDiscountFormula: ${_this.defaultDiscountFormula}, isActive: ${_this.isActive}, birthDate: ${_this.birthDate}, gender: ${_this.gender}, identityNumber: ${_this.identityNumber})';
}


}

/// @nodoc
abstract mixin class $ContactCopyWith<$Res>  {
  factory $ContactCopyWith(Contact value, $Res Function(Contact) _then) = _$ContactCopyWithImpl;
@useResult
$Res call({
 String id, String name, String? code,@JsonKey(unknownEnumValue: JsonKey.nullForUndefinedEnumValue) ContactType? type,@JsonKey(name: 'company_name') String? companyName, String? email, String? phone,@JsonKey(name: 'price_category_id') String? priceCategoryId,@JsonKey(name: 'discount_category_id') String? discountCategoryId,@JsonKey(name: 'default_discount_formula') String? defaultDiscountFormula,@JsonKey(name: 'is_active') bool isActive,@JsonKey(name: 'birth_date') String? birthDate, String? gender,@JsonKey(name: 'identity_number') String? identityNumber
});




}
/// @nodoc
class _$ContactCopyWithImpl<$Res>
    implements $ContactCopyWith<$Res> {
  _$ContactCopyWithImpl(this._self, this._then);

  final Contact _self;
  final $Res Function(Contact) _then;

/// Create a copy of Contact
/// with the given fields replaced by the non-null parameter values.
@pragma('vm:prefer-inline') @override $Res call({Object? id = null,Object? name = null,Object? code = freezed,Object? type = freezed,Object? companyName = freezed,Object? email = freezed,Object? phone = freezed,Object? priceCategoryId = freezed,Object? discountCategoryId = freezed,Object? defaultDiscountFormula = freezed,Object? isActive = null,Object? birthDate = freezed,Object? gender = freezed,Object? identityNumber = freezed,}) {
  return _then(Contact(
id: null == id ? _self.id : id // ignore: cast_nullable_to_non_nullable
as String,name: null == name ? _self.name : name // ignore: cast_nullable_to_non_nullable
as String,code: freezed == code ? _self.code : code // ignore: cast_nullable_to_non_nullable
as String?,type: freezed == type ? _self.type : type // ignore: cast_nullable_to_non_nullable
as ContactType?,companyName: freezed == companyName ? _self.companyName : companyName // ignore: cast_nullable_to_non_nullable
as String?,email: freezed == email ? _self.email : email // ignore: cast_nullable_to_non_nullable
as String?,phone: freezed == phone ? _self.phone : phone // ignore: cast_nullable_to_non_nullable
as String?,priceCategoryId: freezed == priceCategoryId ? _self.priceCategoryId : priceCategoryId // ignore: cast_nullable_to_non_nullable
as String?,discountCategoryId: freezed == discountCategoryId ? _self.discountCategoryId : discountCategoryId // ignore: cast_nullable_to_non_nullable
as String?,defaultDiscountFormula: freezed == defaultDiscountFormula ? _self.defaultDiscountFormula : defaultDiscountFormula // ignore: cast_nullable_to_non_nullable
as String?,isActive: null == isActive ? _self.isActive : isActive // ignore: cast_nullable_to_non_nullable
as bool,birthDate: freezed == birthDate ? _self.birthDate : birthDate // ignore: cast_nullable_to_non_nullable
as String?,gender: freezed == gender ? _self.gender : gender // ignore: cast_nullable_to_non_nullable
as String?,identityNumber: freezed == identityNumber ? _self.identityNumber : identityNumber // ignore: cast_nullable_to_non_nullable
as String?,
  ));
}

}


/// Adds pattern-matching-related methods to [Contact].
extension ContactPatterns on Contact {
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

@optionalTypeArgs TResult maybeMap<TResult extends Object?>(TResult Function( _Contact value)?  $default,{required TResult orElse(),}){
final _that = this;
switch (_that) {
case _Contact() when $default != null:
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

@optionalTypeArgs TResult map<TResult extends Object?>(TResult Function( _Contact value)  $default,){
final _that = this;
switch (_that) {
case _Contact():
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

@optionalTypeArgs TResult? mapOrNull<TResult extends Object?>(TResult? Function( _Contact value)?  $default,){
final _that = this;
switch (_that) {
case _Contact() when $default != null:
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

@optionalTypeArgs TResult maybeWhen<TResult extends Object?>(TResult Function( String id,  String name,  String? code, @JsonKey(unknownEnumValue: JsonKey.nullForUndefinedEnumValue)  ContactType? type, @JsonKey(name: 'company_name')  String? companyName,  String? email,  String? phone, @JsonKey(name: 'price_category_id')  String? priceCategoryId, @JsonKey(name: 'discount_category_id')  String? discountCategoryId, @JsonKey(name: 'default_discount_formula')  String? defaultDiscountFormula, @JsonKey(name: 'is_active')  bool isActive, @JsonKey(name: 'birth_date')  String? birthDate,  String? gender, @JsonKey(name: 'identity_number')  String? identityNumber)?  $default,{required TResult orElse(),}) {final _that = this;
switch (_that) {
case _Contact() when $default != null:
return $default(_that.id,_that.name,_that.code,_that.type,_that.companyName,_that.email,_that.phone,_that.priceCategoryId,_that.discountCategoryId,_that.defaultDiscountFormula,_that.isActive,_that.birthDate,_that.gender,_that.identityNumber);case _:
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

@optionalTypeArgs TResult when<TResult extends Object?>(TResult Function( String id,  String name,  String? code, @JsonKey(unknownEnumValue: JsonKey.nullForUndefinedEnumValue)  ContactType? type, @JsonKey(name: 'company_name')  String? companyName,  String? email,  String? phone, @JsonKey(name: 'price_category_id')  String? priceCategoryId, @JsonKey(name: 'discount_category_id')  String? discountCategoryId, @JsonKey(name: 'default_discount_formula')  String? defaultDiscountFormula, @JsonKey(name: 'is_active')  bool isActive, @JsonKey(name: 'birth_date')  String? birthDate,  String? gender, @JsonKey(name: 'identity_number')  String? identityNumber)  $default,) {final _that = this;
switch (_that) {
case _Contact():
return $default(_that.id,_that.name,_that.code,_that.type,_that.companyName,_that.email,_that.phone,_that.priceCategoryId,_that.discountCategoryId,_that.defaultDiscountFormula,_that.isActive,_that.birthDate,_that.gender,_that.identityNumber);case _:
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

@optionalTypeArgs TResult? whenOrNull<TResult extends Object?>(TResult? Function( String id,  String name,  String? code, @JsonKey(unknownEnumValue: JsonKey.nullForUndefinedEnumValue)  ContactType? type, @JsonKey(name: 'company_name')  String? companyName,  String? email,  String? phone, @JsonKey(name: 'price_category_id')  String? priceCategoryId, @JsonKey(name: 'discount_category_id')  String? discountCategoryId, @JsonKey(name: 'default_discount_formula')  String? defaultDiscountFormula, @JsonKey(name: 'is_active')  bool isActive, @JsonKey(name: 'birth_date')  String? birthDate,  String? gender, @JsonKey(name: 'identity_number')  String? identityNumber)?  $default,) {final _that = this;
switch (_that) {
case _Contact() when $default != null:
return $default(_that.id,_that.name,_that.code,_that.type,_that.companyName,_that.email,_that.phone,_that.priceCategoryId,_that.discountCategoryId,_that.defaultDiscountFormula,_that.isActive,_that.birthDate,_that.gender,_that.identityNumber);case _:
  return null;

}
}

}

/// @nodoc
@JsonSerializable()

class _Contact implements Contact {
  const _Contact({required this.id, required this.name, this.code, @JsonKey(unknownEnumValue: JsonKey.nullForUndefinedEnumValue) this.type, @JsonKey(name: 'company_name') this.companyName, this.email, this.phone, @JsonKey(name: 'price_category_id') this.priceCategoryId, @JsonKey(name: 'discount_category_id') this.discountCategoryId, @JsonKey(name: 'default_discount_formula') this.defaultDiscountFormula, @JsonKey(name: 'is_active') this.isActive = true, @JsonKey(name: 'birth_date') this.birthDate, this.gender, @JsonKey(name: 'identity_number') this.identityNumber});
  factory _Contact.fromJson(Map<String, dynamic> json) => _$ContactFromJson(json);

@override final  String id;
@override final  String name;
/// The customer's number at the company; null on a contact without one.
@override final  String? code;
/// A type this build does not know reads as `null`, like `ProductType`.
@override@JsonKey(unknownEnumValue: JsonKey.nullForUndefinedEnumValue) final  ContactType? type;
@override@JsonKey(name: 'company_name') final  String? companyName;
@override final  String? email;
@override final  String? phone;
/// Harga & Diskon Pelanggan: the customer's price and discount categories; null is Umum.
@override@JsonKey(name: 'price_category_id') final  String? priceCategoryId;
@override@JsonKey(name: 'discount_category_id') final  String? discountCategoryId;
/// The customer's starting discount, as a canonical formula such as "10+5".
@override@JsonKey(name: 'default_discount_formula') final  String? defaultDiscountFormula;
/// Whether the contact may still be picked. Absent reads true: a cached or older
/// record without the flag must not hide a person the server still offers.
@override@JsonKey(name: 'is_active') final  bool isActive;
/// `YYYY-MM-DD`.
@override@JsonKey(name: 'birth_date') final  String? birthDate;
/// The wire value (`male`, `female`); the till only shows it.
@override final  String? gender;
@override@JsonKey(name: 'identity_number') final  String? identityNumber;

/// Create a copy of Contact
/// with the given fields replaced by the non-null parameter values.
@override @JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
_$ContactCopyWith<_Contact> get copyWith => __$ContactCopyWithImpl<_Contact>(this, _$identity);

@override
Map<String, dynamic> toJson() {
  return _$ContactToJson(this, );
}

@override
bool operator ==(Object other) {
    return identical(this, other) || (other.runtimeType == runtimeType&&other is _Contact&&(identical(other.id, id) || other.id == id)&&(identical(other.name, name) || other.name == name)&&(identical(other.code, code) || other.code == code)&&(identical(other.type, type) || other.type == type)&&(identical(other.companyName, companyName) || other.companyName == companyName)&&(identical(other.email, email) || other.email == email)&&(identical(other.phone, phone) || other.phone == phone)&&(identical(other.priceCategoryId, priceCategoryId) || other.priceCategoryId == priceCategoryId)&&(identical(other.discountCategoryId, discountCategoryId) || other.discountCategoryId == discountCategoryId)&&(identical(other.defaultDiscountFormula, defaultDiscountFormula) || other.defaultDiscountFormula == defaultDiscountFormula)&&(identical(other.isActive, isActive) || other.isActive == isActive)&&(identical(other.birthDate, birthDate) || other.birthDate == birthDate)&&(identical(other.gender, gender) || other.gender == gender)&&(identical(other.identityNumber, identityNumber) || other.identityNumber == identityNumber));
}

@JsonKey(includeFromJson: false, includeToJson: false)
@override
int get hashCode {
    return Object.hash(runtimeType,id,name,code,type,companyName,email,phone,priceCategoryId,discountCategoryId,defaultDiscountFormula,isActive,birthDate,gender,identityNumber);
}

@override
String toString() {
    return 'Contact(id: $id, name: $name, code: $code, type: $type, companyName: $companyName, email: $email, phone: $phone, priceCategoryId: $priceCategoryId, discountCategoryId: $discountCategoryId, defaultDiscountFormula: $defaultDiscountFormula, isActive: $isActive, birthDate: $birthDate, gender: $gender, identityNumber: $identityNumber)';
}


}

/// @nodoc
abstract mixin class _$ContactCopyWith<$Res> implements $ContactCopyWith<$Res> {
  factory _$ContactCopyWith(_Contact value, $Res Function(_Contact) _then) = __$ContactCopyWithImpl;
@override @useResult
$Res call({
 String id, String name, String? code,@JsonKey(unknownEnumValue: JsonKey.nullForUndefinedEnumValue) ContactType? type,@JsonKey(name: 'company_name') String? companyName, String? email, String? phone,@JsonKey(name: 'price_category_id') String? priceCategoryId,@JsonKey(name: 'discount_category_id') String? discountCategoryId,@JsonKey(name: 'default_discount_formula') String? defaultDiscountFormula,@JsonKey(name: 'is_active') bool isActive,@JsonKey(name: 'birth_date') String? birthDate, String? gender,@JsonKey(name: 'identity_number') String? identityNumber
});




}
/// @nodoc
class __$ContactCopyWithImpl<$Res>
    implements _$ContactCopyWith<$Res> {
  __$ContactCopyWithImpl(this._self, this._then);

  final _Contact _self;
  final $Res Function(_Contact) _then;

/// Create a copy of Contact
/// with the given fields replaced by the non-null parameter values.
@override @pragma('vm:prefer-inline') $Res call({Object? id = null,Object? name = null,Object? code = freezed,Object? type = freezed,Object? companyName = freezed,Object? email = freezed,Object? phone = freezed,Object? priceCategoryId = freezed,Object? discountCategoryId = freezed,Object? defaultDiscountFormula = freezed,Object? isActive = null,Object? birthDate = freezed,Object? gender = freezed,Object? identityNumber = freezed,}) {
  return _then(_Contact(
id: null == id ? _self.id : id // ignore: cast_nullable_to_non_nullable
as String,name: null == name ? _self.name : name // ignore: cast_nullable_to_non_nullable
as String,code: freezed == code ? _self.code : code // ignore: cast_nullable_to_non_nullable
as String?,type: freezed == type ? _self.type : type // ignore: cast_nullable_to_non_nullable
as ContactType?,companyName: freezed == companyName ? _self.companyName : companyName // ignore: cast_nullable_to_non_nullable
as String?,email: freezed == email ? _self.email : email // ignore: cast_nullable_to_non_nullable
as String?,phone: freezed == phone ? _self.phone : phone // ignore: cast_nullable_to_non_nullable
as String?,priceCategoryId: freezed == priceCategoryId ? _self.priceCategoryId : priceCategoryId // ignore: cast_nullable_to_non_nullable
as String?,discountCategoryId: freezed == discountCategoryId ? _self.discountCategoryId : discountCategoryId // ignore: cast_nullable_to_non_nullable
as String?,defaultDiscountFormula: freezed == defaultDiscountFormula ? _self.defaultDiscountFormula : defaultDiscountFormula // ignore: cast_nullable_to_non_nullable
as String?,isActive: null == isActive ? _self.isActive : isActive // ignore: cast_nullable_to_non_nullable
as bool,birthDate: freezed == birthDate ? _self.birthDate : birthDate // ignore: cast_nullable_to_non_nullable
as String?,gender: freezed == gender ? _self.gender : gender // ignore: cast_nullable_to_non_nullable
as String?,identityNumber: freezed == identityNumber ? _self.identityNumber : identityNumber // ignore: cast_nullable_to_non_nullable
as String?,
  ));
}


}


/// @nodoc
mixin _$Unit {

 String get id; String get name; String get symbol;
/// Create a copy of Unit
/// with the given fields replaced by the non-null parameter values.
@JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
$UnitCopyWith<Unit> get copyWith => _$UnitCopyWithImpl<Unit>(this as Unit, _$identity);

  /// Serializes this Unit to a JSON map.
  Map<String, dynamic> toJson();


@override
bool operator ==(Object other) {
  final _this = this as Unit;
  return identical(this, other) || (other.runtimeType == runtimeType&&other is Unit&&(identical(other.id, _this.id) || other.id == _this.id)&&(identical(other.name, _this.name) || other.name == _this.name)&&(identical(other.symbol, _this.symbol) || other.symbol == _this.symbol));
}

@JsonKey(includeFromJson: false, includeToJson: false)
@override
int get hashCode {
  final _this = this as Unit;
  return Object.hash(runtimeType,_this.id,_this.name,_this.symbol);
}

@override
String toString() {
  final _this = this as Unit;
  return 'Unit(id: ${_this.id}, name: ${_this.name}, symbol: ${_this.symbol})';
}


}

/// @nodoc
abstract mixin class $UnitCopyWith<$Res>  {
  factory $UnitCopyWith(Unit value, $Res Function(Unit) _then) = _$UnitCopyWithImpl;
@useResult
$Res call({
 String id, String name, String symbol
});




}
/// @nodoc
class _$UnitCopyWithImpl<$Res>
    implements $UnitCopyWith<$Res> {
  _$UnitCopyWithImpl(this._self, this._then);

  final Unit _self;
  final $Res Function(Unit) _then;

/// Create a copy of Unit
/// with the given fields replaced by the non-null parameter values.
@pragma('vm:prefer-inline') @override $Res call({Object? id = null,Object? name = null,Object? symbol = null,}) {
  return _then(Unit(
id: null == id ? _self.id : id // ignore: cast_nullable_to_non_nullable
as String,name: null == name ? _self.name : name // ignore: cast_nullable_to_non_nullable
as String,symbol: null == symbol ? _self.symbol : symbol // ignore: cast_nullable_to_non_nullable
as String,
  ));
}

}


/// Adds pattern-matching-related methods to [Unit].
extension UnitPatterns on Unit {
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

@optionalTypeArgs TResult maybeMap<TResult extends Object?>(TResult Function( _Unit value)?  $default,{required TResult orElse(),}){
final _that = this;
switch (_that) {
case _Unit() when $default != null:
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

@optionalTypeArgs TResult map<TResult extends Object?>(TResult Function( _Unit value)  $default,){
final _that = this;
switch (_that) {
case _Unit():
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

@optionalTypeArgs TResult? mapOrNull<TResult extends Object?>(TResult? Function( _Unit value)?  $default,){
final _that = this;
switch (_that) {
case _Unit() when $default != null:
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

@optionalTypeArgs TResult maybeWhen<TResult extends Object?>(TResult Function( String id,  String name,  String symbol)?  $default,{required TResult orElse(),}) {final _that = this;
switch (_that) {
case _Unit() when $default != null:
return $default(_that.id,_that.name,_that.symbol);case _:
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

@optionalTypeArgs TResult when<TResult extends Object?>(TResult Function( String id,  String name,  String symbol)  $default,) {final _that = this;
switch (_that) {
case _Unit():
return $default(_that.id,_that.name,_that.symbol);case _:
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

@optionalTypeArgs TResult? whenOrNull<TResult extends Object?>(TResult? Function( String id,  String name,  String symbol)?  $default,) {final _that = this;
switch (_that) {
case _Unit() when $default != null:
return $default(_that.id,_that.name,_that.symbol);case _:
  return null;

}
}

}

/// @nodoc
@JsonSerializable()

class _Unit implements Unit {
  const _Unit({required this.id, required this.name, required this.symbol});
  factory _Unit.fromJson(Map<String, dynamic> json) => _$UnitFromJson(json);

@override final  String id;
@override final  String name;
@override final  String symbol;

/// Create a copy of Unit
/// with the given fields replaced by the non-null parameter values.
@override @JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
_$UnitCopyWith<_Unit> get copyWith => __$UnitCopyWithImpl<_Unit>(this, _$identity);

@override
Map<String, dynamic> toJson() {
  return _$UnitToJson(this, );
}

@override
bool operator ==(Object other) {
    return identical(this, other) || (other.runtimeType == runtimeType&&other is _Unit&&(identical(other.id, id) || other.id == id)&&(identical(other.name, name) || other.name == name)&&(identical(other.symbol, symbol) || other.symbol == symbol));
}

@JsonKey(includeFromJson: false, includeToJson: false)
@override
int get hashCode {
    return Object.hash(runtimeType,id,name,symbol);
}

@override
String toString() {
    return 'Unit(id: $id, name: $name, symbol: $symbol)';
}


}

/// @nodoc
abstract mixin class _$UnitCopyWith<$Res> implements $UnitCopyWith<$Res> {
  factory _$UnitCopyWith(_Unit value, $Res Function(_Unit) _then) = __$UnitCopyWithImpl;
@override @useResult
$Res call({
 String id, String name, String symbol
});




}
/// @nodoc
class __$UnitCopyWithImpl<$Res>
    implements _$UnitCopyWith<$Res> {
  __$UnitCopyWithImpl(this._self, this._then);

  final _Unit _self;
  final $Res Function(_Unit) _then;

/// Create a copy of Unit
/// with the given fields replaced by the non-null parameter values.
@override @pragma('vm:prefer-inline') $Res call({Object? id = null,Object? name = null,Object? symbol = null,}) {
  return _then(_Unit(
id: null == id ? _self.id : id // ignore: cast_nullable_to_non_nullable
as String,name: null == name ? _self.name : name // ignore: cast_nullable_to_non_nullable
as String,symbol: null == symbol ? _self.symbol : symbol // ignore: cast_nullable_to_non_nullable
as String,
  ));
}


}


/// @nodoc
mixin _$PaymentMethod {

 String get id; String get code; String get name;@JsonKey(name: 'is_builtin') bool get isBuiltin;@JsonKey(name: 'show_in_pos') bool get showInPos;@JsonKey(name: 'is_active') bool get isActive;@JsonKey(name: 'sort_order') int get sortOrder;
/// Create a copy of PaymentMethod
/// with the given fields replaced by the non-null parameter values.
@JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
$PaymentMethodCopyWith<PaymentMethod> get copyWith => _$PaymentMethodCopyWithImpl<PaymentMethod>(this as PaymentMethod, _$identity);

  /// Serializes this PaymentMethod to a JSON map.
  Map<String, dynamic> toJson();


@override
bool operator ==(Object other) {
  final _this = this as PaymentMethod;
  return identical(this, other) || (other.runtimeType == runtimeType&&other is PaymentMethod&&(identical(other.id, _this.id) || other.id == _this.id)&&(identical(other.code, _this.code) || other.code == _this.code)&&(identical(other.name, _this.name) || other.name == _this.name)&&(identical(other.isBuiltin, _this.isBuiltin) || other.isBuiltin == _this.isBuiltin)&&(identical(other.showInPos, _this.showInPos) || other.showInPos == _this.showInPos)&&(identical(other.isActive, _this.isActive) || other.isActive == _this.isActive)&&(identical(other.sortOrder, _this.sortOrder) || other.sortOrder == _this.sortOrder));
}

@JsonKey(includeFromJson: false, includeToJson: false)
@override
int get hashCode {
  final _this = this as PaymentMethod;
  return Object.hash(runtimeType,_this.id,_this.code,_this.name,_this.isBuiltin,_this.showInPos,_this.isActive,_this.sortOrder);
}

@override
String toString() {
  final _this = this as PaymentMethod;
  return 'PaymentMethod(id: ${_this.id}, code: ${_this.code}, name: ${_this.name}, isBuiltin: ${_this.isBuiltin}, showInPos: ${_this.showInPos}, isActive: ${_this.isActive}, sortOrder: ${_this.sortOrder})';
}


}

/// @nodoc
abstract mixin class $PaymentMethodCopyWith<$Res>  {
  factory $PaymentMethodCopyWith(PaymentMethod value, $Res Function(PaymentMethod) _then) = _$PaymentMethodCopyWithImpl;
@useResult
$Res call({
 String id, String code, String name,@JsonKey(name: 'is_builtin') bool isBuiltin,@JsonKey(name: 'show_in_pos') bool showInPos,@JsonKey(name: 'is_active') bool isActive,@JsonKey(name: 'sort_order') int sortOrder
});




}
/// @nodoc
class _$PaymentMethodCopyWithImpl<$Res>
    implements $PaymentMethodCopyWith<$Res> {
  _$PaymentMethodCopyWithImpl(this._self, this._then);

  final PaymentMethod _self;
  final $Res Function(PaymentMethod) _then;

/// Create a copy of PaymentMethod
/// with the given fields replaced by the non-null parameter values.
@pragma('vm:prefer-inline') @override $Res call({Object? id = null,Object? code = null,Object? name = null,Object? isBuiltin = null,Object? showInPos = null,Object? isActive = null,Object? sortOrder = null,}) {
  return _then(PaymentMethod(
id: null == id ? _self.id : id // ignore: cast_nullable_to_non_nullable
as String,code: null == code ? _self.code : code // ignore: cast_nullable_to_non_nullable
as String,name: null == name ? _self.name : name // ignore: cast_nullable_to_non_nullable
as String,isBuiltin: null == isBuiltin ? _self.isBuiltin : isBuiltin // ignore: cast_nullable_to_non_nullable
as bool,showInPos: null == showInPos ? _self.showInPos : showInPos // ignore: cast_nullable_to_non_nullable
as bool,isActive: null == isActive ? _self.isActive : isActive // ignore: cast_nullable_to_non_nullable
as bool,sortOrder: null == sortOrder ? _self.sortOrder : sortOrder // ignore: cast_nullable_to_non_nullable
as int,
  ));
}

}


/// Adds pattern-matching-related methods to [PaymentMethod].
extension PaymentMethodPatterns on PaymentMethod {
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

@optionalTypeArgs TResult maybeMap<TResult extends Object?>(TResult Function( _PaymentMethod value)?  $default,{required TResult orElse(),}){
final _that = this;
switch (_that) {
case _PaymentMethod() when $default != null:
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

@optionalTypeArgs TResult map<TResult extends Object?>(TResult Function( _PaymentMethod value)  $default,){
final _that = this;
switch (_that) {
case _PaymentMethod():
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

@optionalTypeArgs TResult? mapOrNull<TResult extends Object?>(TResult? Function( _PaymentMethod value)?  $default,){
final _that = this;
switch (_that) {
case _PaymentMethod() when $default != null:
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

@optionalTypeArgs TResult maybeWhen<TResult extends Object?>(TResult Function( String id,  String code,  String name, @JsonKey(name: 'is_builtin')  bool isBuiltin, @JsonKey(name: 'show_in_pos')  bool showInPos, @JsonKey(name: 'is_active')  bool isActive, @JsonKey(name: 'sort_order')  int sortOrder)?  $default,{required TResult orElse(),}) {final _that = this;
switch (_that) {
case _PaymentMethod() when $default != null:
return $default(_that.id,_that.code,_that.name,_that.isBuiltin,_that.showInPos,_that.isActive,_that.sortOrder);case _:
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

@optionalTypeArgs TResult when<TResult extends Object?>(TResult Function( String id,  String code,  String name, @JsonKey(name: 'is_builtin')  bool isBuiltin, @JsonKey(name: 'show_in_pos')  bool showInPos, @JsonKey(name: 'is_active')  bool isActive, @JsonKey(name: 'sort_order')  int sortOrder)  $default,) {final _that = this;
switch (_that) {
case _PaymentMethod():
return $default(_that.id,_that.code,_that.name,_that.isBuiltin,_that.showInPos,_that.isActive,_that.sortOrder);case _:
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

@optionalTypeArgs TResult? whenOrNull<TResult extends Object?>(TResult? Function( String id,  String code,  String name, @JsonKey(name: 'is_builtin')  bool isBuiltin, @JsonKey(name: 'show_in_pos')  bool showInPos, @JsonKey(name: 'is_active')  bool isActive, @JsonKey(name: 'sort_order')  int sortOrder)?  $default,) {final _that = this;
switch (_that) {
case _PaymentMethod() when $default != null:
return $default(_that.id,_that.code,_that.name,_that.isBuiltin,_that.showInPos,_that.isActive,_that.sortOrder);case _:
  return null;

}
}

}

/// @nodoc
@JsonSerializable()

class _PaymentMethod implements PaymentMethod {
  const _PaymentMethod({required this.id, required this.code, required this.name, @JsonKey(name: 'is_builtin') this.isBuiltin = false, @JsonKey(name: 'show_in_pos') this.showInPos = true, @JsonKey(name: 'is_active') this.isActive = true, @JsonKey(name: 'sort_order') this.sortOrder = 0});
  factory _PaymentMethod.fromJson(Map<String, dynamic> json) => _$PaymentMethodFromJson(json);

@override final  String id;
@override final  String code;
@override final  String name;
@override@JsonKey(name: 'is_builtin') final  bool isBuiltin;
@override@JsonKey(name: 'show_in_pos') final  bool showInPos;
@override@JsonKey(name: 'is_active') final  bool isActive;
@override@JsonKey(name: 'sort_order') final  int sortOrder;

/// Create a copy of PaymentMethod
/// with the given fields replaced by the non-null parameter values.
@override @JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
_$PaymentMethodCopyWith<_PaymentMethod> get copyWith => __$PaymentMethodCopyWithImpl<_PaymentMethod>(this, _$identity);

@override
Map<String, dynamic> toJson() {
  return _$PaymentMethodToJson(this, );
}

@override
bool operator ==(Object other) {
    return identical(this, other) || (other.runtimeType == runtimeType&&other is _PaymentMethod&&(identical(other.id, id) || other.id == id)&&(identical(other.code, code) || other.code == code)&&(identical(other.name, name) || other.name == name)&&(identical(other.isBuiltin, isBuiltin) || other.isBuiltin == isBuiltin)&&(identical(other.showInPos, showInPos) || other.showInPos == showInPos)&&(identical(other.isActive, isActive) || other.isActive == isActive)&&(identical(other.sortOrder, sortOrder) || other.sortOrder == sortOrder));
}

@JsonKey(includeFromJson: false, includeToJson: false)
@override
int get hashCode {
    return Object.hash(runtimeType,id,code,name,isBuiltin,showInPos,isActive,sortOrder);
}

@override
String toString() {
    return 'PaymentMethod(id: $id, code: $code, name: $name, isBuiltin: $isBuiltin, showInPos: $showInPos, isActive: $isActive, sortOrder: $sortOrder)';
}


}

/// @nodoc
abstract mixin class _$PaymentMethodCopyWith<$Res> implements $PaymentMethodCopyWith<$Res> {
  factory _$PaymentMethodCopyWith(_PaymentMethod value, $Res Function(_PaymentMethod) _then) = __$PaymentMethodCopyWithImpl;
@override @useResult
$Res call({
 String id, String code, String name,@JsonKey(name: 'is_builtin') bool isBuiltin,@JsonKey(name: 'show_in_pos') bool showInPos,@JsonKey(name: 'is_active') bool isActive,@JsonKey(name: 'sort_order') int sortOrder
});




}
/// @nodoc
class __$PaymentMethodCopyWithImpl<$Res>
    implements _$PaymentMethodCopyWith<$Res> {
  __$PaymentMethodCopyWithImpl(this._self, this._then);

  final _PaymentMethod _self;
  final $Res Function(_PaymentMethod) _then;

/// Create a copy of PaymentMethod
/// with the given fields replaced by the non-null parameter values.
@override @pragma('vm:prefer-inline') $Res call({Object? id = null,Object? code = null,Object? name = null,Object? isBuiltin = null,Object? showInPos = null,Object? isActive = null,Object? sortOrder = null,}) {
  return _then(_PaymentMethod(
id: null == id ? _self.id : id // ignore: cast_nullable_to_non_nullable
as String,code: null == code ? _self.code : code // ignore: cast_nullable_to_non_nullable
as String,name: null == name ? _self.name : name // ignore: cast_nullable_to_non_nullable
as String,isBuiltin: null == isBuiltin ? _self.isBuiltin : isBuiltin // ignore: cast_nullable_to_non_nullable
as bool,showInPos: null == showInPos ? _self.showInPos : showInPos // ignore: cast_nullable_to_non_nullable
as bool,isActive: null == isActive ? _self.isActive : isActive // ignore: cast_nullable_to_non_nullable
as bool,sortOrder: null == sortOrder ? _self.sortOrder : sortOrder // ignore: cast_nullable_to_non_nullable
as int,
  ));
}


}


/// @nodoc
mixin _$ChartOfAccount {

 String get id; String get code; String get name;
/// Create a copy of ChartOfAccount
/// with the given fields replaced by the non-null parameter values.
@JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
$ChartOfAccountCopyWith<ChartOfAccount> get copyWith => _$ChartOfAccountCopyWithImpl<ChartOfAccount>(this as ChartOfAccount, _$identity);

  /// Serializes this ChartOfAccount to a JSON map.
  Map<String, dynamic> toJson();


@override
bool operator ==(Object other) {
  final _this = this as ChartOfAccount;
  return identical(this, other) || (other.runtimeType == runtimeType&&other is ChartOfAccount&&(identical(other.id, _this.id) || other.id == _this.id)&&(identical(other.code, _this.code) || other.code == _this.code)&&(identical(other.name, _this.name) || other.name == _this.name));
}

@JsonKey(includeFromJson: false, includeToJson: false)
@override
int get hashCode {
  final _this = this as ChartOfAccount;
  return Object.hash(runtimeType,_this.id,_this.code,_this.name);
}

@override
String toString() {
  final _this = this as ChartOfAccount;
  return 'ChartOfAccount(id: ${_this.id}, code: ${_this.code}, name: ${_this.name})';
}


}

/// @nodoc
abstract mixin class $ChartOfAccountCopyWith<$Res>  {
  factory $ChartOfAccountCopyWith(ChartOfAccount value, $Res Function(ChartOfAccount) _then) = _$ChartOfAccountCopyWithImpl;
@useResult
$Res call({
 String id, String code, String name
});




}
/// @nodoc
class _$ChartOfAccountCopyWithImpl<$Res>
    implements $ChartOfAccountCopyWith<$Res> {
  _$ChartOfAccountCopyWithImpl(this._self, this._then);

  final ChartOfAccount _self;
  final $Res Function(ChartOfAccount) _then;

/// Create a copy of ChartOfAccount
/// with the given fields replaced by the non-null parameter values.
@pragma('vm:prefer-inline') @override $Res call({Object? id = null,Object? code = null,Object? name = null,}) {
  return _then(ChartOfAccount(
id: null == id ? _self.id : id // ignore: cast_nullable_to_non_nullable
as String,code: null == code ? _self.code : code // ignore: cast_nullable_to_non_nullable
as String,name: null == name ? _self.name : name // ignore: cast_nullable_to_non_nullable
as String,
  ));
}

}


/// Adds pattern-matching-related methods to [ChartOfAccount].
extension ChartOfAccountPatterns on ChartOfAccount {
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

@optionalTypeArgs TResult maybeMap<TResult extends Object?>(TResult Function( _ChartOfAccount value)?  $default,{required TResult orElse(),}){
final _that = this;
switch (_that) {
case _ChartOfAccount() when $default != null:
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

@optionalTypeArgs TResult map<TResult extends Object?>(TResult Function( _ChartOfAccount value)  $default,){
final _that = this;
switch (_that) {
case _ChartOfAccount():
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

@optionalTypeArgs TResult? mapOrNull<TResult extends Object?>(TResult? Function( _ChartOfAccount value)?  $default,){
final _that = this;
switch (_that) {
case _ChartOfAccount() when $default != null:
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

@optionalTypeArgs TResult maybeWhen<TResult extends Object?>(TResult Function( String id,  String code,  String name)?  $default,{required TResult orElse(),}) {final _that = this;
switch (_that) {
case _ChartOfAccount() when $default != null:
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

@optionalTypeArgs TResult when<TResult extends Object?>(TResult Function( String id,  String code,  String name)  $default,) {final _that = this;
switch (_that) {
case _ChartOfAccount():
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

@optionalTypeArgs TResult? whenOrNull<TResult extends Object?>(TResult? Function( String id,  String code,  String name)?  $default,) {final _that = this;
switch (_that) {
case _ChartOfAccount() when $default != null:
return $default(_that.id,_that.code,_that.name);case _:
  return null;

}
}

}

/// @nodoc
@JsonSerializable()

class _ChartOfAccount implements ChartOfAccount {
  const _ChartOfAccount({required this.id, required this.code, required this.name});
  factory _ChartOfAccount.fromJson(Map<String, dynamic> json) => _$ChartOfAccountFromJson(json);

@override final  String id;
@override final  String code;
@override final  String name;

/// Create a copy of ChartOfAccount
/// with the given fields replaced by the non-null parameter values.
@override @JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
_$ChartOfAccountCopyWith<_ChartOfAccount> get copyWith => __$ChartOfAccountCopyWithImpl<_ChartOfAccount>(this, _$identity);

@override
Map<String, dynamic> toJson() {
  return _$ChartOfAccountToJson(this, );
}

@override
bool operator ==(Object other) {
    return identical(this, other) || (other.runtimeType == runtimeType&&other is _ChartOfAccount&&(identical(other.id, id) || other.id == id)&&(identical(other.code, code) || other.code == code)&&(identical(other.name, name) || other.name == name));
}

@JsonKey(includeFromJson: false, includeToJson: false)
@override
int get hashCode {
    return Object.hash(runtimeType,id,code,name);
}

@override
String toString() {
    return 'ChartOfAccount(id: $id, code: $code, name: $name)';
}


}

/// @nodoc
abstract mixin class _$ChartOfAccountCopyWith<$Res> implements $ChartOfAccountCopyWith<$Res> {
  factory _$ChartOfAccountCopyWith(_ChartOfAccount value, $Res Function(_ChartOfAccount) _then) = __$ChartOfAccountCopyWithImpl;
@override @useResult
$Res call({
 String id, String code, String name
});




}
/// @nodoc
class __$ChartOfAccountCopyWithImpl<$Res>
    implements _$ChartOfAccountCopyWith<$Res> {
  __$ChartOfAccountCopyWithImpl(this._self, this._then);

  final _ChartOfAccount _self;
  final $Res Function(_ChartOfAccount) _then;

/// Create a copy of ChartOfAccount
/// with the given fields replaced by the non-null parameter values.
@override @pragma('vm:prefer-inline') $Res call({Object? id = null,Object? code = null,Object? name = null,}) {
  return _then(_ChartOfAccount(
id: null == id ? _self.id : id // ignore: cast_nullable_to_non_nullable
as String,code: null == code ? _self.code : code // ignore: cast_nullable_to_non_nullable
as String,name: null == name ? _self.name : name // ignore: cast_nullable_to_non_nullable
as String,
  ));
}


}

// dart format on
