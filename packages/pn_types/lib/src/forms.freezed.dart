// GENERATED CODE - DO NOT MODIFY BY HAND
// coverage:ignore-file
// ignore_for_file: type=lint, type=warning, deprecated_member_use, deprecated_member_use_from_same_package
// ignore_for_file: unused_element, deprecated_member_use, deprecated_member_use_from_same_package, use_function_type_syntax_for_parameters, unnecessary_const, avoid_init_to_null, invalid_override_different_default_values_named, prefer_expression_function_bodies, annotate_overrides, invalid_annotation_target, unnecessary_question_mark

part of 'forms.dart';

// **************************************************************************
// FreezedGenerator
// **************************************************************************

// GENERATED CODE - DO NOT MODIFY BY HAND
// dart format off
T _$identity<T>(T value) => value;

/// @nodoc
mixin _$FormFieldOption {

 String get value; String get label;
/// Create a copy of FormFieldOption
/// with the given fields replaced by the non-null parameter values.
@JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
$FormFieldOptionCopyWith<FormFieldOption> get copyWith => _$FormFieldOptionCopyWithImpl<FormFieldOption>(this as FormFieldOption, _$identity);

  /// Serializes this FormFieldOption to a JSON map.
  Map<String, dynamic> toJson();


@override
bool operator ==(Object other) {
  final _this = this as FormFieldOption;
  return identical(this, other) || (other.runtimeType == runtimeType&&other is FormFieldOption&&(identical(other.value, _this.value) || other.value == _this.value)&&(identical(other.label, _this.label) || other.label == _this.label));
}

@JsonKey(includeFromJson: false, includeToJson: false)
@override
int get hashCode {
  final _this = this as FormFieldOption;
  return Object.hash(runtimeType,_this.value,_this.label);
}

@override
String toString() {
  final _this = this as FormFieldOption;
  return 'FormFieldOption(value: ${_this.value}, label: ${_this.label})';
}


}

/// @nodoc
abstract mixin class $FormFieldOptionCopyWith<$Res>  {
  factory $FormFieldOptionCopyWith(FormFieldOption value, $Res Function(FormFieldOption) _then) = _$FormFieldOptionCopyWithImpl;
@useResult
$Res call({
 String value, String label
});




}
/// @nodoc
class _$FormFieldOptionCopyWithImpl<$Res>
    implements $FormFieldOptionCopyWith<$Res> {
  _$FormFieldOptionCopyWithImpl(this._self, this._then);

  final FormFieldOption _self;
  final $Res Function(FormFieldOption) _then;

/// Create a copy of FormFieldOption
/// with the given fields replaced by the non-null parameter values.
@pragma('vm:prefer-inline') @override $Res call({Object? value = null,Object? label = null,}) {
  return _then(FormFieldOption(
value: null == value ? _self.value : value // ignore: cast_nullable_to_non_nullable
as String,label: null == label ? _self.label : label // ignore: cast_nullable_to_non_nullable
as String,
  ));
}

}


/// Adds pattern-matching-related methods to [FormFieldOption].
extension FormFieldOptionPatterns on FormFieldOption {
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

@optionalTypeArgs TResult maybeMap<TResult extends Object?>(TResult Function( _FormFieldOption value)?  $default,{required TResult orElse(),}){
final _that = this;
switch (_that) {
case _FormFieldOption() when $default != null:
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

@optionalTypeArgs TResult map<TResult extends Object?>(TResult Function( _FormFieldOption value)  $default,){
final _that = this;
switch (_that) {
case _FormFieldOption():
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

@optionalTypeArgs TResult? mapOrNull<TResult extends Object?>(TResult? Function( _FormFieldOption value)?  $default,){
final _that = this;
switch (_that) {
case _FormFieldOption() when $default != null:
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

@optionalTypeArgs TResult maybeWhen<TResult extends Object?>(TResult Function( String value,  String label)?  $default,{required TResult orElse(),}) {final _that = this;
switch (_that) {
case _FormFieldOption() when $default != null:
return $default(_that.value,_that.label);case _:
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

@optionalTypeArgs TResult when<TResult extends Object?>(TResult Function( String value,  String label)  $default,) {final _that = this;
switch (_that) {
case _FormFieldOption():
return $default(_that.value,_that.label);case _:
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

@optionalTypeArgs TResult? whenOrNull<TResult extends Object?>(TResult? Function( String value,  String label)?  $default,) {final _that = this;
switch (_that) {
case _FormFieldOption() when $default != null:
return $default(_that.value,_that.label);case _:
  return null;

}
}

}

/// @nodoc
@JsonSerializable()

class _FormFieldOption implements FormFieldOption {
  const _FormFieldOption({required this.value, required this.label});
  factory _FormFieldOption.fromJson(Map<String, dynamic> json) => _$FormFieldOptionFromJson(json);

@override final  String value;
@override final  String label;

/// Create a copy of FormFieldOption
/// with the given fields replaced by the non-null parameter values.
@override @JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
_$FormFieldOptionCopyWith<_FormFieldOption> get copyWith => __$FormFieldOptionCopyWithImpl<_FormFieldOption>(this, _$identity);

@override
Map<String, dynamic> toJson() {
  return _$FormFieldOptionToJson(this, );
}

@override
bool operator ==(Object other) {
    return identical(this, other) || (other.runtimeType == runtimeType&&other is _FormFieldOption&&(identical(other.value, value) || other.value == value)&&(identical(other.label, label) || other.label == label));
}

@JsonKey(includeFromJson: false, includeToJson: false)
@override
int get hashCode {
    return Object.hash(runtimeType,value,label);
}

@override
String toString() {
    return 'FormFieldOption(value: $value, label: $label)';
}


}

/// @nodoc
abstract mixin class _$FormFieldOptionCopyWith<$Res> implements $FormFieldOptionCopyWith<$Res> {
  factory _$FormFieldOptionCopyWith(_FormFieldOption value, $Res Function(_FormFieldOption) _then) = __$FormFieldOptionCopyWithImpl;
@override @useResult
$Res call({
 String value, String label
});




}
/// @nodoc
class __$FormFieldOptionCopyWithImpl<$Res>
    implements _$FormFieldOptionCopyWith<$Res> {
  __$FormFieldOptionCopyWithImpl(this._self, this._then);

  final _FormFieldOption _self;
  final $Res Function(_FormFieldOption) _then;

/// Create a copy of FormFieldOption
/// with the given fields replaced by the non-null parameter values.
@override @pragma('vm:prefer-inline') $Res call({Object? value = null,Object? label = null,}) {
  return _then(_FormFieldOption(
value: null == value ? _self.value : value // ignore: cast_nullable_to_non_nullable
as String,label: null == label ? _self.label : label // ignore: cast_nullable_to_non_nullable
as String,
  ));
}


}


/// @nodoc
mixin _$FormFieldConfig {

 num? get min; num? get max;/// Null is any precision.
 int? get decimals; String get unit;/// A select that also takes a typed answer, sent as `{value, other}`.
@JsonKey(name: 'allow_other') bool get allowOther;@JsonKey(name: 'catalog_id') String get catalogId; bool get multiple;/// The columns of a table field.
 List<FormFieldDef> get columns;
/// Create a copy of FormFieldConfig
/// with the given fields replaced by the non-null parameter values.
@JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
$FormFieldConfigCopyWith<FormFieldConfig> get copyWith => _$FormFieldConfigCopyWithImpl<FormFieldConfig>(this as FormFieldConfig, _$identity);

  /// Serializes this FormFieldConfig to a JSON map.
  Map<String, dynamic> toJson();


@override
bool operator ==(Object other) {
  final _this = this as FormFieldConfig;
  return identical(this, other) || (other.runtimeType == runtimeType&&other is FormFieldConfig&&(identical(other.min, _this.min) || other.min == _this.min)&&(identical(other.max, _this.max) || other.max == _this.max)&&(identical(other.decimals, _this.decimals) || other.decimals == _this.decimals)&&(identical(other.unit, _this.unit) || other.unit == _this.unit)&&(identical(other.allowOther, _this.allowOther) || other.allowOther == _this.allowOther)&&(identical(other.catalogId, _this.catalogId) || other.catalogId == _this.catalogId)&&(identical(other.multiple, _this.multiple) || other.multiple == _this.multiple)&&const DeepCollectionEquality().equals(other.columns, _this.columns));
}

@JsonKey(includeFromJson: false, includeToJson: false)
@override
int get hashCode {
  final _this = this as FormFieldConfig;
  return Object.hash(runtimeType,_this.min,_this.max,_this.decimals,_this.unit,_this.allowOther,_this.catalogId,_this.multiple,const DeepCollectionEquality().hash(_this.columns));
}

@override
String toString() {
  final _this = this as FormFieldConfig;
  return 'FormFieldConfig(min: ${_this.min}, max: ${_this.max}, decimals: ${_this.decimals}, unit: ${_this.unit}, allowOther: ${_this.allowOther}, catalogId: ${_this.catalogId}, multiple: ${_this.multiple}, columns: ${_this.columns})';
}


}

/// @nodoc
abstract mixin class $FormFieldConfigCopyWith<$Res>  {
  factory $FormFieldConfigCopyWith(FormFieldConfig value, $Res Function(FormFieldConfig) _then) = _$FormFieldConfigCopyWithImpl;
@useResult
$Res call({
 num? min, num? max, int? decimals, String unit,@JsonKey(name: 'allow_other') bool allowOther,@JsonKey(name: 'catalog_id') String catalogId, bool multiple, List<FormFieldDef> columns
});




}
/// @nodoc
class _$FormFieldConfigCopyWithImpl<$Res>
    implements $FormFieldConfigCopyWith<$Res> {
  _$FormFieldConfigCopyWithImpl(this._self, this._then);

  final FormFieldConfig _self;
  final $Res Function(FormFieldConfig) _then;

/// Create a copy of FormFieldConfig
/// with the given fields replaced by the non-null parameter values.
@pragma('vm:prefer-inline') @override $Res call({Object? min = freezed,Object? max = freezed,Object? decimals = freezed,Object? unit = null,Object? allowOther = null,Object? catalogId = null,Object? multiple = null,Object? columns = null,}) {
  return _then(FormFieldConfig(
min: freezed == min ? _self.min : min // ignore: cast_nullable_to_non_nullable
as num?,max: freezed == max ? _self.max : max // ignore: cast_nullable_to_non_nullable
as num?,decimals: freezed == decimals ? _self.decimals : decimals // ignore: cast_nullable_to_non_nullable
as int?,unit: null == unit ? _self.unit : unit // ignore: cast_nullable_to_non_nullable
as String,allowOther: null == allowOther ? _self.allowOther : allowOther // ignore: cast_nullable_to_non_nullable
as bool,catalogId: null == catalogId ? _self.catalogId : catalogId // ignore: cast_nullable_to_non_nullable
as String,multiple: null == multiple ? _self.multiple : multiple // ignore: cast_nullable_to_non_nullable
as bool,columns: null == columns ? _self.columns : columns // ignore: cast_nullable_to_non_nullable
as List<FormFieldDef>,
  ));
}

}


/// Adds pattern-matching-related methods to [FormFieldConfig].
extension FormFieldConfigPatterns on FormFieldConfig {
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

@optionalTypeArgs TResult maybeMap<TResult extends Object?>(TResult Function( _FormFieldConfig value)?  $default,{required TResult orElse(),}){
final _that = this;
switch (_that) {
case _FormFieldConfig() when $default != null:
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

@optionalTypeArgs TResult map<TResult extends Object?>(TResult Function( _FormFieldConfig value)  $default,){
final _that = this;
switch (_that) {
case _FormFieldConfig():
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

@optionalTypeArgs TResult? mapOrNull<TResult extends Object?>(TResult? Function( _FormFieldConfig value)?  $default,){
final _that = this;
switch (_that) {
case _FormFieldConfig() when $default != null:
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

@optionalTypeArgs TResult maybeWhen<TResult extends Object?>(TResult Function( num? min,  num? max,  int? decimals,  String unit, @JsonKey(name: 'allow_other')  bool allowOther, @JsonKey(name: 'catalog_id')  String catalogId,  bool multiple,  List<FormFieldDef> columns)?  $default,{required TResult orElse(),}) {final _that = this;
switch (_that) {
case _FormFieldConfig() when $default != null:
return $default(_that.min,_that.max,_that.decimals,_that.unit,_that.allowOther,_that.catalogId,_that.multiple,_that.columns);case _:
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

@optionalTypeArgs TResult when<TResult extends Object?>(TResult Function( num? min,  num? max,  int? decimals,  String unit, @JsonKey(name: 'allow_other')  bool allowOther, @JsonKey(name: 'catalog_id')  String catalogId,  bool multiple,  List<FormFieldDef> columns)  $default,) {final _that = this;
switch (_that) {
case _FormFieldConfig():
return $default(_that.min,_that.max,_that.decimals,_that.unit,_that.allowOther,_that.catalogId,_that.multiple,_that.columns);case _:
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

@optionalTypeArgs TResult? whenOrNull<TResult extends Object?>(TResult? Function( num? min,  num? max,  int? decimals,  String unit, @JsonKey(name: 'allow_other')  bool allowOther, @JsonKey(name: 'catalog_id')  String catalogId,  bool multiple,  List<FormFieldDef> columns)?  $default,) {final _that = this;
switch (_that) {
case _FormFieldConfig() when $default != null:
return $default(_that.min,_that.max,_that.decimals,_that.unit,_that.allowOther,_that.catalogId,_that.multiple,_that.columns);case _:
  return null;

}
}

}

/// @nodoc

@JsonSerializable(explicitToJson: true)
class _FormFieldConfig implements FormFieldConfig {
  const _FormFieldConfig({this.min, this.max, this.decimals, this.unit = '', @JsonKey(name: 'allow_other') this.allowOther = false, @JsonKey(name: 'catalog_id') this.catalogId = '', this.multiple = false,  List<FormFieldDef> columns = const <FormFieldDef>[]}): _columns = columns;
  factory _FormFieldConfig.fromJson(Map<String, dynamic> json) => _$FormFieldConfigFromJson(json);

@override final  num? min;
@override final  num? max;
/// Null is any precision.
@override final  int? decimals;
@override@JsonKey() final  String unit;
/// A select that also takes a typed answer, sent as `{value, other}`.
@override@JsonKey(name: 'allow_other') final  bool allowOther;
@override@JsonKey(name: 'catalog_id') final  String catalogId;
@override@JsonKey() final  bool multiple;
/// The columns of a table field.
 final  List<FormFieldDef> _columns;
/// The columns of a table field.
@override@JsonKey() List<FormFieldDef> get columns {
  if (_columns is EqualUnmodifiableListView) return _columns;
  // ignore: implicit_dynamic_type
  return EqualUnmodifiableListView(_columns);
}


/// Create a copy of FormFieldConfig
/// with the given fields replaced by the non-null parameter values.
@override @JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
_$FormFieldConfigCopyWith<_FormFieldConfig> get copyWith => __$FormFieldConfigCopyWithImpl<_FormFieldConfig>(this, _$identity);

@override
Map<String, dynamic> toJson() {
  return _$FormFieldConfigToJson(this, );
}

@override
bool operator ==(Object other) {
    return identical(this, other) || (other.runtimeType == runtimeType&&other is _FormFieldConfig&&(identical(other.min, min) || other.min == min)&&(identical(other.max, max) || other.max == max)&&(identical(other.decimals, decimals) || other.decimals == decimals)&&(identical(other.unit, unit) || other.unit == unit)&&(identical(other.allowOther, allowOther) || other.allowOther == allowOther)&&(identical(other.catalogId, catalogId) || other.catalogId == catalogId)&&(identical(other.multiple, multiple) || other.multiple == multiple)&&const DeepCollectionEquality().equals(other.columns, _columns));
}

@JsonKey(includeFromJson: false, includeToJson: false)
@override
int get hashCode {
    return Object.hash(runtimeType,min,max,decimals,unit,allowOther,catalogId,multiple,const DeepCollectionEquality().hash(_columns));
}

@override
String toString() {
    return 'FormFieldConfig(min: $min, max: $max, decimals: $decimals, unit: $unit, allowOther: $allowOther, catalogId: $catalogId, multiple: $multiple, columns: $columns)';
}


}

/// @nodoc
abstract mixin class _$FormFieldConfigCopyWith<$Res> implements $FormFieldConfigCopyWith<$Res> {
  factory _$FormFieldConfigCopyWith(_FormFieldConfig value, $Res Function(_FormFieldConfig) _then) = __$FormFieldConfigCopyWithImpl;
@override @useResult
$Res call({
 num? min, num? max, int? decimals, String unit,@JsonKey(name: 'allow_other') bool allowOther,@JsonKey(name: 'catalog_id') String catalogId, bool multiple, List<FormFieldDef> columns
});




}
/// @nodoc
class __$FormFieldConfigCopyWithImpl<$Res>
    implements _$FormFieldConfigCopyWith<$Res> {
  __$FormFieldConfigCopyWithImpl(this._self, this._then);

  final _FormFieldConfig _self;
  final $Res Function(_FormFieldConfig) _then;

/// Create a copy of FormFieldConfig
/// with the given fields replaced by the non-null parameter values.
@override @pragma('vm:prefer-inline') $Res call({Object? min = freezed,Object? max = freezed,Object? decimals = freezed,Object? unit = null,Object? allowOther = null,Object? catalogId = null,Object? multiple = null,Object? columns = null,}) {
  return _then(_FormFieldConfig(
min: freezed == min ? _self.min : min // ignore: cast_nullable_to_non_nullable
as num?,max: freezed == max ? _self.max : max // ignore: cast_nullable_to_non_nullable
as num?,decimals: freezed == decimals ? _self.decimals : decimals // ignore: cast_nullable_to_non_nullable
as int?,unit: null == unit ? _self.unit : unit // ignore: cast_nullable_to_non_nullable
as String,allowOther: null == allowOther ? _self.allowOther : allowOther // ignore: cast_nullable_to_non_nullable
as bool,catalogId: null == catalogId ? _self.catalogId : catalogId // ignore: cast_nullable_to_non_nullable
as String,multiple: null == multiple ? _self.multiple : multiple // ignore: cast_nullable_to_non_nullable
as bool,columns: null == columns ? _self._columns : columns // ignore: cast_nullable_to_non_nullable
as List<FormFieldDef>,
  ));
}


}


/// @nodoc
mixin _$FormFieldDef {

 String get key; String get label;/// A type this build does not know reads as `null`.
@JsonKey(unknownEnumValue: JsonKey.nullForUndefinedEnumValue) FormFieldType? get type; bool get required; String get help; List<FormFieldOption> get options; FormFieldConfig get config;
/// Create a copy of FormFieldDef
/// with the given fields replaced by the non-null parameter values.
@JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
$FormFieldDefCopyWith<FormFieldDef> get copyWith => _$FormFieldDefCopyWithImpl<FormFieldDef>(this as FormFieldDef, _$identity);

  /// Serializes this FormFieldDef to a JSON map.
  Map<String, dynamic> toJson();


@override
bool operator ==(Object other) {
  final _this = this as FormFieldDef;
  return identical(this, other) || (other.runtimeType == runtimeType&&other is FormFieldDef&&(identical(other.key, _this.key) || other.key == _this.key)&&(identical(other.label, _this.label) || other.label == _this.label)&&(identical(other.type, _this.type) || other.type == _this.type)&&(identical(other.required, _this.required) || other.required == _this.required)&&(identical(other.help, _this.help) || other.help == _this.help)&&const DeepCollectionEquality().equals(other.options, _this.options)&&(identical(other.config, _this.config) || other.config == _this.config));
}

@JsonKey(includeFromJson: false, includeToJson: false)
@override
int get hashCode {
  final _this = this as FormFieldDef;
  return Object.hash(runtimeType,_this.key,_this.label,_this.type,_this.required,_this.help,const DeepCollectionEquality().hash(_this.options),_this.config);
}

@override
String toString() {
  final _this = this as FormFieldDef;
  return 'FormFieldDef(key: ${_this.key}, label: ${_this.label}, type: ${_this.type}, required: ${_this.required}, help: ${_this.help}, options: ${_this.options}, config: ${_this.config})';
}


}

/// @nodoc
abstract mixin class $FormFieldDefCopyWith<$Res>  {
  factory $FormFieldDefCopyWith(FormFieldDef value, $Res Function(FormFieldDef) _then) = _$FormFieldDefCopyWithImpl;
@useResult
$Res call({
 String key, String label,@JsonKey(unknownEnumValue: JsonKey.nullForUndefinedEnumValue) FormFieldType? type, bool required, String help, List<FormFieldOption> options, FormFieldConfig config
});


$FormFieldConfigCopyWith<$Res> get config;

}
/// @nodoc
class _$FormFieldDefCopyWithImpl<$Res>
    implements $FormFieldDefCopyWith<$Res> {
  _$FormFieldDefCopyWithImpl(this._self, this._then);

  final FormFieldDef _self;
  final $Res Function(FormFieldDef) _then;

/// Create a copy of FormFieldDef
/// with the given fields replaced by the non-null parameter values.
@pragma('vm:prefer-inline') @override $Res call({Object? key = null,Object? label = null,Object? type = freezed,Object? required = null,Object? help = null,Object? options = null,Object? config = null,}) {
  return _then(FormFieldDef(
key: null == key ? _self.key : key // ignore: cast_nullable_to_non_nullable
as String,label: null == label ? _self.label : label // ignore: cast_nullable_to_non_nullable
as String,type: freezed == type ? _self.type : type // ignore: cast_nullable_to_non_nullable
as FormFieldType?,required: null == required ? _self.required : required // ignore: cast_nullable_to_non_nullable
as bool,help: null == help ? _self.help : help // ignore: cast_nullable_to_non_nullable
as String,options: null == options ? _self.options : options // ignore: cast_nullable_to_non_nullable
as List<FormFieldOption>,config: null == config ? _self.config : config // ignore: cast_nullable_to_non_nullable
as FormFieldConfig,
  ));
}
/// Create a copy of FormFieldDef
/// with the given fields replaced by the non-null parameter values.
@override
@pragma('vm:prefer-inline')
$FormFieldConfigCopyWith<$Res> get config {
  
  return $FormFieldConfigCopyWith<$Res>(_self.config, (value) {
    return _then(_self.copyWith(config: value));
  });
}
}


/// Adds pattern-matching-related methods to [FormFieldDef].
extension FormFieldDefPatterns on FormFieldDef {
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

@optionalTypeArgs TResult maybeMap<TResult extends Object?>(TResult Function( _FormFieldDef value)?  $default,{required TResult orElse(),}){
final _that = this;
switch (_that) {
case _FormFieldDef() when $default != null:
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

@optionalTypeArgs TResult map<TResult extends Object?>(TResult Function( _FormFieldDef value)  $default,){
final _that = this;
switch (_that) {
case _FormFieldDef():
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

@optionalTypeArgs TResult? mapOrNull<TResult extends Object?>(TResult? Function( _FormFieldDef value)?  $default,){
final _that = this;
switch (_that) {
case _FormFieldDef() when $default != null:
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

@optionalTypeArgs TResult maybeWhen<TResult extends Object?>(TResult Function( String key,  String label, @JsonKey(unknownEnumValue: JsonKey.nullForUndefinedEnumValue)  FormFieldType? type,  bool required,  String help,  List<FormFieldOption> options,  FormFieldConfig config)?  $default,{required TResult orElse(),}) {final _that = this;
switch (_that) {
case _FormFieldDef() when $default != null:
return $default(_that.key,_that.label,_that.type,_that.required,_that.help,_that.options,_that.config);case _:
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

@optionalTypeArgs TResult when<TResult extends Object?>(TResult Function( String key,  String label, @JsonKey(unknownEnumValue: JsonKey.nullForUndefinedEnumValue)  FormFieldType? type,  bool required,  String help,  List<FormFieldOption> options,  FormFieldConfig config)  $default,) {final _that = this;
switch (_that) {
case _FormFieldDef():
return $default(_that.key,_that.label,_that.type,_that.required,_that.help,_that.options,_that.config);case _:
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

@optionalTypeArgs TResult? whenOrNull<TResult extends Object?>(TResult? Function( String key,  String label, @JsonKey(unknownEnumValue: JsonKey.nullForUndefinedEnumValue)  FormFieldType? type,  bool required,  String help,  List<FormFieldOption> options,  FormFieldConfig config)?  $default,) {final _that = this;
switch (_that) {
case _FormFieldDef() when $default != null:
return $default(_that.key,_that.label,_that.type,_that.required,_that.help,_that.options,_that.config);case _:
  return null;

}
}

}

/// @nodoc

@JsonSerializable(explicitToJson: true)
class _FormFieldDef implements FormFieldDef {
  const _FormFieldDef({required this.key, required this.label, @JsonKey(unknownEnumValue: JsonKey.nullForUndefinedEnumValue) this.type, this.required = false, this.help = '',  List<FormFieldOption> options = const <FormFieldOption>[], this.config = const FormFieldConfig()}): _options = options;
  factory _FormFieldDef.fromJson(Map<String, dynamic> json) => _$FormFieldDefFromJson(json);

@override final  String key;
@override final  String label;
/// A type this build does not know reads as `null`.
@override@JsonKey(unknownEnumValue: JsonKey.nullForUndefinedEnumValue) final  FormFieldType? type;
@override@JsonKey() final  bool required;
@override@JsonKey() final  String help;
 final  List<FormFieldOption> _options;
@override@JsonKey() List<FormFieldOption> get options {
  if (_options is EqualUnmodifiableListView) return _options;
  // ignore: implicit_dynamic_type
  return EqualUnmodifiableListView(_options);
}

@override@JsonKey() final  FormFieldConfig config;

/// Create a copy of FormFieldDef
/// with the given fields replaced by the non-null parameter values.
@override @JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
_$FormFieldDefCopyWith<_FormFieldDef> get copyWith => __$FormFieldDefCopyWithImpl<_FormFieldDef>(this, _$identity);

@override
Map<String, dynamic> toJson() {
  return _$FormFieldDefToJson(this, );
}

@override
bool operator ==(Object other) {
    return identical(this, other) || (other.runtimeType == runtimeType&&other is _FormFieldDef&&(identical(other.key, key) || other.key == key)&&(identical(other.label, label) || other.label == label)&&(identical(other.type, type) || other.type == type)&&(identical(other.required, required) || other.required == required)&&(identical(other.help, help) || other.help == help)&&const DeepCollectionEquality().equals(other.options, _options)&&(identical(other.config, config) || other.config == config));
}

@JsonKey(includeFromJson: false, includeToJson: false)
@override
int get hashCode {
    return Object.hash(runtimeType,key,label,type,required,help,const DeepCollectionEquality().hash(_options),config);
}

@override
String toString() {
    return 'FormFieldDef(key: $key, label: $label, type: $type, required: $required, help: $help, options: $options, config: $config)';
}


}

/// @nodoc
abstract mixin class _$FormFieldDefCopyWith<$Res> implements $FormFieldDefCopyWith<$Res> {
  factory _$FormFieldDefCopyWith(_FormFieldDef value, $Res Function(_FormFieldDef) _then) = __$FormFieldDefCopyWithImpl;
@override @useResult
$Res call({
 String key, String label,@JsonKey(unknownEnumValue: JsonKey.nullForUndefinedEnumValue) FormFieldType? type, bool required, String help, List<FormFieldOption> options, FormFieldConfig config
});


@override $FormFieldConfigCopyWith<$Res> get config;

}
/// @nodoc
class __$FormFieldDefCopyWithImpl<$Res>
    implements _$FormFieldDefCopyWith<$Res> {
  __$FormFieldDefCopyWithImpl(this._self, this._then);

  final _FormFieldDef _self;
  final $Res Function(_FormFieldDef) _then;

/// Create a copy of FormFieldDef
/// with the given fields replaced by the non-null parameter values.
@override @pragma('vm:prefer-inline') $Res call({Object? key = null,Object? label = null,Object? type = freezed,Object? required = null,Object? help = null,Object? options = null,Object? config = null,}) {
  return _then(_FormFieldDef(
key: null == key ? _self.key : key // ignore: cast_nullable_to_non_nullable
as String,label: null == label ? _self.label : label // ignore: cast_nullable_to_non_nullable
as String,type: freezed == type ? _self.type : type // ignore: cast_nullable_to_non_nullable
as FormFieldType?,required: null == required ? _self.required : required // ignore: cast_nullable_to_non_nullable
as bool,help: null == help ? _self.help : help // ignore: cast_nullable_to_non_nullable
as String,options: null == options ? _self._options : options // ignore: cast_nullable_to_non_nullable
as List<FormFieldOption>,config: null == config ? _self.config : config // ignore: cast_nullable_to_non_nullable
as FormFieldConfig,
  ));
}

/// Create a copy of FormFieldDef
/// with the given fields replaced by the non-null parameter values.
@override
@pragma('vm:prefer-inline')
$FormFieldConfigCopyWith<$Res> get config {
  
  return $FormFieldConfigCopyWith<$Res>(_self.config, (value) {
    return _then(_self.copyWith(config: value));
  });
}
}


/// @nodoc
mixin _$FormCatalogItem {

 String get id; String get code; String get name;
/// Create a copy of FormCatalogItem
/// with the given fields replaced by the non-null parameter values.
@JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
$FormCatalogItemCopyWith<FormCatalogItem> get copyWith => _$FormCatalogItemCopyWithImpl<FormCatalogItem>(this as FormCatalogItem, _$identity);

  /// Serializes this FormCatalogItem to a JSON map.
  Map<String, dynamic> toJson();


@override
bool operator ==(Object other) {
  final _this = this as FormCatalogItem;
  return identical(this, other) || (other.runtimeType == runtimeType&&other is FormCatalogItem&&(identical(other.id, _this.id) || other.id == _this.id)&&(identical(other.code, _this.code) || other.code == _this.code)&&(identical(other.name, _this.name) || other.name == _this.name));
}

@JsonKey(includeFromJson: false, includeToJson: false)
@override
int get hashCode {
  final _this = this as FormCatalogItem;
  return Object.hash(runtimeType,_this.id,_this.code,_this.name);
}

@override
String toString() {
  final _this = this as FormCatalogItem;
  return 'FormCatalogItem(id: ${_this.id}, code: ${_this.code}, name: ${_this.name})';
}


}

/// @nodoc
abstract mixin class $FormCatalogItemCopyWith<$Res>  {
  factory $FormCatalogItemCopyWith(FormCatalogItem value, $Res Function(FormCatalogItem) _then) = _$FormCatalogItemCopyWithImpl;
@useResult
$Res call({
 String id, String code, String name
});




}
/// @nodoc
class _$FormCatalogItemCopyWithImpl<$Res>
    implements $FormCatalogItemCopyWith<$Res> {
  _$FormCatalogItemCopyWithImpl(this._self, this._then);

  final FormCatalogItem _self;
  final $Res Function(FormCatalogItem) _then;

/// Create a copy of FormCatalogItem
/// with the given fields replaced by the non-null parameter values.
@pragma('vm:prefer-inline') @override $Res call({Object? id = null,Object? code = null,Object? name = null,}) {
  return _then(FormCatalogItem(
id: null == id ? _self.id : id // ignore: cast_nullable_to_non_nullable
as String,code: null == code ? _self.code : code // ignore: cast_nullable_to_non_nullable
as String,name: null == name ? _self.name : name // ignore: cast_nullable_to_non_nullable
as String,
  ));
}

}


/// Adds pattern-matching-related methods to [FormCatalogItem].
extension FormCatalogItemPatterns on FormCatalogItem {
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

@optionalTypeArgs TResult maybeMap<TResult extends Object?>(TResult Function( _FormCatalogItem value)?  $default,{required TResult orElse(),}){
final _that = this;
switch (_that) {
case _FormCatalogItem() when $default != null:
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

@optionalTypeArgs TResult map<TResult extends Object?>(TResult Function( _FormCatalogItem value)  $default,){
final _that = this;
switch (_that) {
case _FormCatalogItem():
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

@optionalTypeArgs TResult? mapOrNull<TResult extends Object?>(TResult? Function( _FormCatalogItem value)?  $default,){
final _that = this;
switch (_that) {
case _FormCatalogItem() when $default != null:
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
case _FormCatalogItem() when $default != null:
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
case _FormCatalogItem():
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
case _FormCatalogItem() when $default != null:
return $default(_that.id,_that.code,_that.name);case _:
  return null;

}
}

}

/// @nodoc
@JsonSerializable()

class _FormCatalogItem implements FormCatalogItem {
  const _FormCatalogItem({required this.id, this.code = '', this.name = ''});
  factory _FormCatalogItem.fromJson(Map<String, dynamic> json) => _$FormCatalogItemFromJson(json);

@override final  String id;
@override@JsonKey() final  String code;
@override@JsonKey() final  String name;

/// Create a copy of FormCatalogItem
/// with the given fields replaced by the non-null parameter values.
@override @JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
_$FormCatalogItemCopyWith<_FormCatalogItem> get copyWith => __$FormCatalogItemCopyWithImpl<_FormCatalogItem>(this, _$identity);

@override
Map<String, dynamic> toJson() {
  return _$FormCatalogItemToJson(this, );
}

@override
bool operator ==(Object other) {
    return identical(this, other) || (other.runtimeType == runtimeType&&other is _FormCatalogItem&&(identical(other.id, id) || other.id == id)&&(identical(other.code, code) || other.code == code)&&(identical(other.name, name) || other.name == name));
}

@JsonKey(includeFromJson: false, includeToJson: false)
@override
int get hashCode {
    return Object.hash(runtimeType,id,code,name);
}

@override
String toString() {
    return 'FormCatalogItem(id: $id, code: $code, name: $name)';
}


}

/// @nodoc
abstract mixin class _$FormCatalogItemCopyWith<$Res> implements $FormCatalogItemCopyWith<$Res> {
  factory _$FormCatalogItemCopyWith(_FormCatalogItem value, $Res Function(_FormCatalogItem) _then) = __$FormCatalogItemCopyWithImpl;
@override @useResult
$Res call({
 String id, String code, String name
});




}
/// @nodoc
class __$FormCatalogItemCopyWithImpl<$Res>
    implements _$FormCatalogItemCopyWith<$Res> {
  __$FormCatalogItemCopyWithImpl(this._self, this._then);

  final _FormCatalogItem _self;
  final $Res Function(_FormCatalogItem) _then;

/// Create a copy of FormCatalogItem
/// with the given fields replaced by the non-null parameter values.
@override @pragma('vm:prefer-inline') $Res call({Object? id = null,Object? code = null,Object? name = null,}) {
  return _then(_FormCatalogItem(
id: null == id ? _self.id : id // ignore: cast_nullable_to_non_nullable
as String,code: null == code ? _self.code : code // ignore: cast_nullable_to_non_nullable
as String,name: null == name ? _self.name : name // ignore: cast_nullable_to_non_nullable
as String,
  ));
}


}


/// @nodoc
mixin _$ContactAttributesDefinition {

@JsonKey(name: 'template_id') String get templateId;@JsonKey(name: 'template_version_id') String get templateVersionId; String get name; List<FormFieldDef> get fields;/// The fields (`<key>`, or `<table>.<column>`) whose add-on is off, with the add-on: the
/// server takes no answer for them.
@JsonKey(name: 'fields_off') Map<String, String> get fieldsOff;
/// Create a copy of ContactAttributesDefinition
/// with the given fields replaced by the non-null parameter values.
@JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
$ContactAttributesDefinitionCopyWith<ContactAttributesDefinition> get copyWith => _$ContactAttributesDefinitionCopyWithImpl<ContactAttributesDefinition>(this as ContactAttributesDefinition, _$identity);

  /// Serializes this ContactAttributesDefinition to a JSON map.
  Map<String, dynamic> toJson();


@override
bool operator ==(Object other) {
  final _this = this as ContactAttributesDefinition;
  return identical(this, other) || (other.runtimeType == runtimeType&&other is ContactAttributesDefinition&&(identical(other.templateId, _this.templateId) || other.templateId == _this.templateId)&&(identical(other.templateVersionId, _this.templateVersionId) || other.templateVersionId == _this.templateVersionId)&&(identical(other.name, _this.name) || other.name == _this.name)&&const DeepCollectionEquality().equals(other.fields, _this.fields)&&const DeepCollectionEquality().equals(other.fieldsOff, _this.fieldsOff));
}

@JsonKey(includeFromJson: false, includeToJson: false)
@override
int get hashCode {
  final _this = this as ContactAttributesDefinition;
  return Object.hash(runtimeType,_this.templateId,_this.templateVersionId,_this.name,const DeepCollectionEquality().hash(_this.fields),const DeepCollectionEquality().hash(_this.fieldsOff));
}

@override
String toString() {
  final _this = this as ContactAttributesDefinition;
  return 'ContactAttributesDefinition(templateId: ${_this.templateId}, templateVersionId: ${_this.templateVersionId}, name: ${_this.name}, fields: ${_this.fields}, fieldsOff: ${_this.fieldsOff})';
}


}

/// @nodoc
abstract mixin class $ContactAttributesDefinitionCopyWith<$Res>  {
  factory $ContactAttributesDefinitionCopyWith(ContactAttributesDefinition value, $Res Function(ContactAttributesDefinition) _then) = _$ContactAttributesDefinitionCopyWithImpl;
@useResult
$Res call({
@JsonKey(name: 'template_id') String templateId,@JsonKey(name: 'template_version_id') String templateVersionId, String name, List<FormFieldDef> fields,@JsonKey(name: 'fields_off') Map<String, String> fieldsOff
});




}
/// @nodoc
class _$ContactAttributesDefinitionCopyWithImpl<$Res>
    implements $ContactAttributesDefinitionCopyWith<$Res> {
  _$ContactAttributesDefinitionCopyWithImpl(this._self, this._then);

  final ContactAttributesDefinition _self;
  final $Res Function(ContactAttributesDefinition) _then;

/// Create a copy of ContactAttributesDefinition
/// with the given fields replaced by the non-null parameter values.
@pragma('vm:prefer-inline') @override $Res call({Object? templateId = null,Object? templateVersionId = null,Object? name = null,Object? fields = null,Object? fieldsOff = null,}) {
  return _then(ContactAttributesDefinition(
templateId: null == templateId ? _self.templateId : templateId // ignore: cast_nullable_to_non_nullable
as String,templateVersionId: null == templateVersionId ? _self.templateVersionId : templateVersionId // ignore: cast_nullable_to_non_nullable
as String,name: null == name ? _self.name : name // ignore: cast_nullable_to_non_nullable
as String,fields: null == fields ? _self.fields : fields // ignore: cast_nullable_to_non_nullable
as List<FormFieldDef>,fieldsOff: null == fieldsOff ? _self.fieldsOff : fieldsOff // ignore: cast_nullable_to_non_nullable
as Map<String, String>,
  ));
}

}


/// Adds pattern-matching-related methods to [ContactAttributesDefinition].
extension ContactAttributesDefinitionPatterns on ContactAttributesDefinition {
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

@optionalTypeArgs TResult maybeMap<TResult extends Object?>(TResult Function( _ContactAttributesDefinition value)?  $default,{required TResult orElse(),}){
final _that = this;
switch (_that) {
case _ContactAttributesDefinition() when $default != null:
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

@optionalTypeArgs TResult map<TResult extends Object?>(TResult Function( _ContactAttributesDefinition value)  $default,){
final _that = this;
switch (_that) {
case _ContactAttributesDefinition():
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

@optionalTypeArgs TResult? mapOrNull<TResult extends Object?>(TResult? Function( _ContactAttributesDefinition value)?  $default,){
final _that = this;
switch (_that) {
case _ContactAttributesDefinition() when $default != null:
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

@optionalTypeArgs TResult maybeWhen<TResult extends Object?>(TResult Function(@JsonKey(name: 'template_id')  String templateId, @JsonKey(name: 'template_version_id')  String templateVersionId,  String name,  List<FormFieldDef> fields, @JsonKey(name: 'fields_off')  Map<String, String> fieldsOff)?  $default,{required TResult orElse(),}) {final _that = this;
switch (_that) {
case _ContactAttributesDefinition() when $default != null:
return $default(_that.templateId,_that.templateVersionId,_that.name,_that.fields,_that.fieldsOff);case _:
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

@optionalTypeArgs TResult when<TResult extends Object?>(TResult Function(@JsonKey(name: 'template_id')  String templateId, @JsonKey(name: 'template_version_id')  String templateVersionId,  String name,  List<FormFieldDef> fields, @JsonKey(name: 'fields_off')  Map<String, String> fieldsOff)  $default,) {final _that = this;
switch (_that) {
case _ContactAttributesDefinition():
return $default(_that.templateId,_that.templateVersionId,_that.name,_that.fields,_that.fieldsOff);case _:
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

@optionalTypeArgs TResult? whenOrNull<TResult extends Object?>(TResult? Function(@JsonKey(name: 'template_id')  String templateId, @JsonKey(name: 'template_version_id')  String templateVersionId,  String name,  List<FormFieldDef> fields, @JsonKey(name: 'fields_off')  Map<String, String> fieldsOff)?  $default,) {final _that = this;
switch (_that) {
case _ContactAttributesDefinition() when $default != null:
return $default(_that.templateId,_that.templateVersionId,_that.name,_that.fields,_that.fieldsOff);case _:
  return null;

}
}

}

/// @nodoc

@JsonSerializable(explicitToJson: true)
class _ContactAttributesDefinition implements ContactAttributesDefinition {
  const _ContactAttributesDefinition({@JsonKey(name: 'template_id') required this.templateId, @JsonKey(name: 'template_version_id') required this.templateVersionId, required this.name,  List<FormFieldDef> fields = const <FormFieldDef>[], @JsonKey(name: 'fields_off')  Map<String, String> fieldsOff = const <String, String>{}}): _fields = fields,_fieldsOff = fieldsOff;
  factory _ContactAttributesDefinition.fromJson(Map<String, dynamic> json) => _$ContactAttributesDefinitionFromJson(json);

@override@JsonKey(name: 'template_id') final  String templateId;
@override@JsonKey(name: 'template_version_id') final  String templateVersionId;
@override final  String name;
 final  List<FormFieldDef> _fields;
@override@JsonKey() List<FormFieldDef> get fields {
  if (_fields is EqualUnmodifiableListView) return _fields;
  // ignore: implicit_dynamic_type
  return EqualUnmodifiableListView(_fields);
}

/// The fields (`<key>`, or `<table>.<column>`) whose add-on is off, with the add-on: the
/// server takes no answer for them.
 final  Map<String, String> _fieldsOff;
/// The fields (`<key>`, or `<table>.<column>`) whose add-on is off, with the add-on: the
/// server takes no answer for them.
@override@JsonKey(name: 'fields_off') Map<String, String> get fieldsOff {
  if (_fieldsOff is EqualUnmodifiableMapView) return _fieldsOff;
  // ignore: implicit_dynamic_type
  return EqualUnmodifiableMapView(_fieldsOff);
}


/// Create a copy of ContactAttributesDefinition
/// with the given fields replaced by the non-null parameter values.
@override @JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
_$ContactAttributesDefinitionCopyWith<_ContactAttributesDefinition> get copyWith => __$ContactAttributesDefinitionCopyWithImpl<_ContactAttributesDefinition>(this, _$identity);

@override
Map<String, dynamic> toJson() {
  return _$ContactAttributesDefinitionToJson(this, );
}

@override
bool operator ==(Object other) {
    return identical(this, other) || (other.runtimeType == runtimeType&&other is _ContactAttributesDefinition&&(identical(other.templateId, templateId) || other.templateId == templateId)&&(identical(other.templateVersionId, templateVersionId) || other.templateVersionId == templateVersionId)&&(identical(other.name, name) || other.name == name)&&const DeepCollectionEquality().equals(other.fields, _fields)&&const DeepCollectionEquality().equals(other.fieldsOff, _fieldsOff));
}

@JsonKey(includeFromJson: false, includeToJson: false)
@override
int get hashCode {
    return Object.hash(runtimeType,templateId,templateVersionId,name,const DeepCollectionEquality().hash(_fields),const DeepCollectionEquality().hash(_fieldsOff));
}

@override
String toString() {
    return 'ContactAttributesDefinition(templateId: $templateId, templateVersionId: $templateVersionId, name: $name, fields: $fields, fieldsOff: $fieldsOff)';
}


}

/// @nodoc
abstract mixin class _$ContactAttributesDefinitionCopyWith<$Res> implements $ContactAttributesDefinitionCopyWith<$Res> {
  factory _$ContactAttributesDefinitionCopyWith(_ContactAttributesDefinition value, $Res Function(_ContactAttributesDefinition) _then) = __$ContactAttributesDefinitionCopyWithImpl;
@override @useResult
$Res call({
@JsonKey(name: 'template_id') String templateId,@JsonKey(name: 'template_version_id') String templateVersionId, String name, List<FormFieldDef> fields,@JsonKey(name: 'fields_off') Map<String, String> fieldsOff
});




}
/// @nodoc
class __$ContactAttributesDefinitionCopyWithImpl<$Res>
    implements _$ContactAttributesDefinitionCopyWith<$Res> {
  __$ContactAttributesDefinitionCopyWithImpl(this._self, this._then);

  final _ContactAttributesDefinition _self;
  final $Res Function(_ContactAttributesDefinition) _then;

/// Create a copy of ContactAttributesDefinition
/// with the given fields replaced by the non-null parameter values.
@override @pragma('vm:prefer-inline') $Res call({Object? templateId = null,Object? templateVersionId = null,Object? name = null,Object? fields = null,Object? fieldsOff = null,}) {
  return _then(_ContactAttributesDefinition(
templateId: null == templateId ? _self.templateId : templateId // ignore: cast_nullable_to_non_nullable
as String,templateVersionId: null == templateVersionId ? _self.templateVersionId : templateVersionId // ignore: cast_nullable_to_non_nullable
as String,name: null == name ? _self.name : name // ignore: cast_nullable_to_non_nullable
as String,fields: null == fields ? _self._fields : fields // ignore: cast_nullable_to_non_nullable
as List<FormFieldDef>,fieldsOff: null == fieldsOff ? _self._fieldsOff : fieldsOff // ignore: cast_nullable_to_non_nullable
as Map<String, String>,
  ));
}


}

// dart format on
