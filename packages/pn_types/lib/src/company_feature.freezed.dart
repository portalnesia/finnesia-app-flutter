// GENERATED CODE - DO NOT MODIFY BY HAND
// coverage:ignore-file
// ignore_for_file: type=lint, type=warning, deprecated_member_use, deprecated_member_use_from_same_package
// ignore_for_file: unused_element, deprecated_member_use, deprecated_member_use_from_same_package, use_function_type_syntax_for_parameters, unnecessary_const, avoid_init_to_null, invalid_override_different_default_values_named, prefer_expression_function_bodies, annotate_overrides, invalid_annotation_target, unnecessary_question_mark

part of 'company_feature.dart';

// **************************************************************************
// FreezedGenerator
// **************************************************************************

// GENERATED CODE - DO NOT MODIFY BY HAND
// dart format off
T _$identity<T>(T value) => value;

/// @nodoc
mixin _$CompanyFeature {

@JsonKey(name: 'feature_id') String get featureId;@JsonKey(name: 'is_active') bool get isActive;@JsonKey(name: 'expired_at') DateTime? get expiredAt;
/// Create a copy of CompanyFeature
/// with the given fields replaced by the non-null parameter values.
@JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
$CompanyFeatureCopyWith<CompanyFeature> get copyWith => _$CompanyFeatureCopyWithImpl<CompanyFeature>(this as CompanyFeature, _$identity);

  /// Serializes this CompanyFeature to a JSON map.
  Map<String, dynamic> toJson();


@override
bool operator ==(Object other) {
  final _this = this as CompanyFeature;
  return identical(this, other) || (other.runtimeType == runtimeType&&other is CompanyFeature&&(identical(other.featureId, _this.featureId) || other.featureId == _this.featureId)&&(identical(other.isActive, _this.isActive) || other.isActive == _this.isActive)&&(identical(other.expiredAt, _this.expiredAt) || other.expiredAt == _this.expiredAt));
}

@JsonKey(includeFromJson: false, includeToJson: false)
@override
int get hashCode {
  final _this = this as CompanyFeature;
  return Object.hash(runtimeType,_this.featureId,_this.isActive,_this.expiredAt);
}

@override
String toString() {
  final _this = this as CompanyFeature;
  return 'CompanyFeature(featureId: ${_this.featureId}, isActive: ${_this.isActive}, expiredAt: ${_this.expiredAt})';
}


}

/// @nodoc
abstract mixin class $CompanyFeatureCopyWith<$Res>  {
  factory $CompanyFeatureCopyWith(CompanyFeature value, $Res Function(CompanyFeature) _then) = _$CompanyFeatureCopyWithImpl;
@useResult
$Res call({
@JsonKey(name: 'feature_id') String featureId,@JsonKey(name: 'is_active') bool isActive,@JsonKey(name: 'expired_at') DateTime? expiredAt
});




}
/// @nodoc
class _$CompanyFeatureCopyWithImpl<$Res>
    implements $CompanyFeatureCopyWith<$Res> {
  _$CompanyFeatureCopyWithImpl(this._self, this._then);

  final CompanyFeature _self;
  final $Res Function(CompanyFeature) _then;

/// Create a copy of CompanyFeature
/// with the given fields replaced by the non-null parameter values.
@pragma('vm:prefer-inline') @override $Res call({Object? featureId = null,Object? isActive = null,Object? expiredAt = freezed,}) {
  return _then(CompanyFeature(
featureId: null == featureId ? _self.featureId : featureId // ignore: cast_nullable_to_non_nullable
as String,isActive: null == isActive ? _self.isActive : isActive // ignore: cast_nullable_to_non_nullable
as bool,expiredAt: freezed == expiredAt ? _self.expiredAt : expiredAt // ignore: cast_nullable_to_non_nullable
as DateTime?,
  ));
}

}


/// Adds pattern-matching-related methods to [CompanyFeature].
extension CompanyFeaturePatterns on CompanyFeature {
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

@optionalTypeArgs TResult maybeMap<TResult extends Object?>(TResult Function( _CompanyFeature value)?  $default,{required TResult orElse(),}){
final _that = this;
switch (_that) {
case _CompanyFeature() when $default != null:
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

@optionalTypeArgs TResult map<TResult extends Object?>(TResult Function( _CompanyFeature value)  $default,){
final _that = this;
switch (_that) {
case _CompanyFeature():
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

@optionalTypeArgs TResult? mapOrNull<TResult extends Object?>(TResult? Function( _CompanyFeature value)?  $default,){
final _that = this;
switch (_that) {
case _CompanyFeature() when $default != null:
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

@optionalTypeArgs TResult maybeWhen<TResult extends Object?>(TResult Function(@JsonKey(name: 'feature_id')  String featureId, @JsonKey(name: 'is_active')  bool isActive, @JsonKey(name: 'expired_at')  DateTime? expiredAt)?  $default,{required TResult orElse(),}) {final _that = this;
switch (_that) {
case _CompanyFeature() when $default != null:
return $default(_that.featureId,_that.isActive,_that.expiredAt);case _:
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

@optionalTypeArgs TResult when<TResult extends Object?>(TResult Function(@JsonKey(name: 'feature_id')  String featureId, @JsonKey(name: 'is_active')  bool isActive, @JsonKey(name: 'expired_at')  DateTime? expiredAt)  $default,) {final _that = this;
switch (_that) {
case _CompanyFeature():
return $default(_that.featureId,_that.isActive,_that.expiredAt);case _:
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

@optionalTypeArgs TResult? whenOrNull<TResult extends Object?>(TResult? Function(@JsonKey(name: 'feature_id')  String featureId, @JsonKey(name: 'is_active')  bool isActive, @JsonKey(name: 'expired_at')  DateTime? expiredAt)?  $default,) {final _that = this;
switch (_that) {
case _CompanyFeature() when $default != null:
return $default(_that.featureId,_that.isActive,_that.expiredAt);case _:
  return null;

}
}

}

/// @nodoc
@JsonSerializable()

class _CompanyFeature implements CompanyFeature {
  const _CompanyFeature({@JsonKey(name: 'feature_id') required this.featureId, @JsonKey(name: 'is_active') this.isActive = true, @JsonKey(name: 'expired_at') this.expiredAt});
  factory _CompanyFeature.fromJson(Map<String, dynamic> json) => _$CompanyFeatureFromJson(json);

@override@JsonKey(name: 'feature_id') final  String featureId;
@override@JsonKey(name: 'is_active') final  bool isActive;
@override@JsonKey(name: 'expired_at') final  DateTime? expiredAt;

/// Create a copy of CompanyFeature
/// with the given fields replaced by the non-null parameter values.
@override @JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
_$CompanyFeatureCopyWith<_CompanyFeature> get copyWith => __$CompanyFeatureCopyWithImpl<_CompanyFeature>(this, _$identity);

@override
Map<String, dynamic> toJson() {
  return _$CompanyFeatureToJson(this, );
}

@override
bool operator ==(Object other) {
    return identical(this, other) || (other.runtimeType == runtimeType&&other is _CompanyFeature&&(identical(other.featureId, featureId) || other.featureId == featureId)&&(identical(other.isActive, isActive) || other.isActive == isActive)&&(identical(other.expiredAt, expiredAt) || other.expiredAt == expiredAt));
}

@JsonKey(includeFromJson: false, includeToJson: false)
@override
int get hashCode {
    return Object.hash(runtimeType,featureId,isActive,expiredAt);
}

@override
String toString() {
    return 'CompanyFeature(featureId: $featureId, isActive: $isActive, expiredAt: $expiredAt)';
}


}

/// @nodoc
abstract mixin class _$CompanyFeatureCopyWith<$Res> implements $CompanyFeatureCopyWith<$Res> {
  factory _$CompanyFeatureCopyWith(_CompanyFeature value, $Res Function(_CompanyFeature) _then) = __$CompanyFeatureCopyWithImpl;
@override @useResult
$Res call({
@JsonKey(name: 'feature_id') String featureId,@JsonKey(name: 'is_active') bool isActive,@JsonKey(name: 'expired_at') DateTime? expiredAt
});




}
/// @nodoc
class __$CompanyFeatureCopyWithImpl<$Res>
    implements _$CompanyFeatureCopyWith<$Res> {
  __$CompanyFeatureCopyWithImpl(this._self, this._then);

  final _CompanyFeature _self;
  final $Res Function(_CompanyFeature) _then;

/// Create a copy of CompanyFeature
/// with the given fields replaced by the non-null parameter values.
@override @pragma('vm:prefer-inline') $Res call({Object? featureId = null,Object? isActive = null,Object? expiredAt = freezed,}) {
  return _then(_CompanyFeature(
featureId: null == featureId ? _self.featureId : featureId // ignore: cast_nullable_to_non_nullable
as String,isActive: null == isActive ? _self.isActive : isActive // ignore: cast_nullable_to_non_nullable
as bool,expiredAt: freezed == expiredAt ? _self.expiredAt : expiredAt // ignore: cast_nullable_to_non_nullable
as DateTime?,
  ));
}


}

// dart format on
