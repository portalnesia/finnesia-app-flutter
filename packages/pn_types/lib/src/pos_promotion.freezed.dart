// GENERATED CODE - DO NOT MODIFY BY HAND
// coverage:ignore-file
// ignore_for_file: type=lint, type=warning, deprecated_member_use, deprecated_member_use_from_same_package
// ignore_for_file: unused_element, deprecated_member_use, deprecated_member_use_from_same_package, use_function_type_syntax_for_parameters, unnecessary_const, avoid_init_to_null, invalid_override_different_default_values_named, prefer_expression_function_bodies, annotate_overrides, invalid_annotation_target, unnecessary_question_mark

part of 'pos_promotion.dart';

// **************************************************************************
// FreezedGenerator
// **************************************************************************

// GENERATED CODE - DO NOT MODIFY BY HAND
// dart format off
T _$identity<T>(T value) => value;

/// @nodoc
mixin _$POSPromotionTargets {

/// `ALL` or `SELECTED`.
 String get scope; List<String> get products;/// Already holds every descendant of a named category.
 List<String> get categories; List<String> get brands;@JsonKey(name: 'ex_products') List<String> get exProducts;@JsonKey(name: 'ex_categories') List<String> get exCategories;@JsonKey(name: 'ex_brands') List<String> get exBrands;
/// Create a copy of POSPromotionTargets
/// with the given fields replaced by the non-null parameter values.
@JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
$POSPromotionTargetsCopyWith<POSPromotionTargets> get copyWith => _$POSPromotionTargetsCopyWithImpl<POSPromotionTargets>(this as POSPromotionTargets, _$identity);

  /// Serializes this POSPromotionTargets to a JSON map.
  Map<String, dynamic> toJson();


@override
bool operator ==(Object other) {
  final _this = this as POSPromotionTargets;
  return identical(this, other) || (other.runtimeType == runtimeType&&other is POSPromotionTargets&&(identical(other.scope, _this.scope) || other.scope == _this.scope)&&const DeepCollectionEquality().equals(other.products, _this.products)&&const DeepCollectionEquality().equals(other.categories, _this.categories)&&const DeepCollectionEquality().equals(other.brands, _this.brands)&&const DeepCollectionEquality().equals(other.exProducts, _this.exProducts)&&const DeepCollectionEquality().equals(other.exCategories, _this.exCategories)&&const DeepCollectionEquality().equals(other.exBrands, _this.exBrands));
}

@JsonKey(includeFromJson: false, includeToJson: false)
@override
int get hashCode {
  final _this = this as POSPromotionTargets;
  return Object.hash(runtimeType,_this.scope,const DeepCollectionEquality().hash(_this.products),const DeepCollectionEquality().hash(_this.categories),const DeepCollectionEquality().hash(_this.brands),const DeepCollectionEquality().hash(_this.exProducts),const DeepCollectionEquality().hash(_this.exCategories),const DeepCollectionEquality().hash(_this.exBrands));
}

@override
String toString() {
  final _this = this as POSPromotionTargets;
  return 'POSPromotionTargets(scope: ${_this.scope}, products: ${_this.products}, categories: ${_this.categories}, brands: ${_this.brands}, exProducts: ${_this.exProducts}, exCategories: ${_this.exCategories}, exBrands: ${_this.exBrands})';
}


}

/// @nodoc
abstract mixin class $POSPromotionTargetsCopyWith<$Res>  {
  factory $POSPromotionTargetsCopyWith(POSPromotionTargets value, $Res Function(POSPromotionTargets) _then) = _$POSPromotionTargetsCopyWithImpl;
@useResult
$Res call({
 String scope, List<String> products, List<String> categories, List<String> brands,@JsonKey(name: 'ex_products') List<String> exProducts,@JsonKey(name: 'ex_categories') List<String> exCategories,@JsonKey(name: 'ex_brands') List<String> exBrands
});




}
/// @nodoc
class _$POSPromotionTargetsCopyWithImpl<$Res>
    implements $POSPromotionTargetsCopyWith<$Res> {
  _$POSPromotionTargetsCopyWithImpl(this._self, this._then);

  final POSPromotionTargets _self;
  final $Res Function(POSPromotionTargets) _then;

/// Create a copy of POSPromotionTargets
/// with the given fields replaced by the non-null parameter values.
@pragma('vm:prefer-inline') @override $Res call({Object? scope = null,Object? products = null,Object? categories = null,Object? brands = null,Object? exProducts = null,Object? exCategories = null,Object? exBrands = null,}) {
  return _then(POSPromotionTargets(
scope: null == scope ? _self.scope : scope // ignore: cast_nullable_to_non_nullable
as String,products: null == products ? _self.products : products // ignore: cast_nullable_to_non_nullable
as List<String>,categories: null == categories ? _self.categories : categories // ignore: cast_nullable_to_non_nullable
as List<String>,brands: null == brands ? _self.brands : brands // ignore: cast_nullable_to_non_nullable
as List<String>,exProducts: null == exProducts ? _self.exProducts : exProducts // ignore: cast_nullable_to_non_nullable
as List<String>,exCategories: null == exCategories ? _self.exCategories : exCategories // ignore: cast_nullable_to_non_nullable
as List<String>,exBrands: null == exBrands ? _self.exBrands : exBrands // ignore: cast_nullable_to_non_nullable
as List<String>,
  ));
}

}


/// Adds pattern-matching-related methods to [POSPromotionTargets].
extension POSPromotionTargetsPatterns on POSPromotionTargets {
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

@optionalTypeArgs TResult maybeMap<TResult extends Object?>(TResult Function( _POSPromotionTargets value)?  $default,{required TResult orElse(),}){
final _that = this;
switch (_that) {
case _POSPromotionTargets() when $default != null:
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

@optionalTypeArgs TResult map<TResult extends Object?>(TResult Function( _POSPromotionTargets value)  $default,){
final _that = this;
switch (_that) {
case _POSPromotionTargets():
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

@optionalTypeArgs TResult? mapOrNull<TResult extends Object?>(TResult? Function( _POSPromotionTargets value)?  $default,){
final _that = this;
switch (_that) {
case _POSPromotionTargets() when $default != null:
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

@optionalTypeArgs TResult maybeWhen<TResult extends Object?>(TResult Function( String scope,  List<String> products,  List<String> categories,  List<String> brands, @JsonKey(name: 'ex_products')  List<String> exProducts, @JsonKey(name: 'ex_categories')  List<String> exCategories, @JsonKey(name: 'ex_brands')  List<String> exBrands)?  $default,{required TResult orElse(),}) {final _that = this;
switch (_that) {
case _POSPromotionTargets() when $default != null:
return $default(_that.scope,_that.products,_that.categories,_that.brands,_that.exProducts,_that.exCategories,_that.exBrands);case _:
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

@optionalTypeArgs TResult when<TResult extends Object?>(TResult Function( String scope,  List<String> products,  List<String> categories,  List<String> brands, @JsonKey(name: 'ex_products')  List<String> exProducts, @JsonKey(name: 'ex_categories')  List<String> exCategories, @JsonKey(name: 'ex_brands')  List<String> exBrands)  $default,) {final _that = this;
switch (_that) {
case _POSPromotionTargets():
return $default(_that.scope,_that.products,_that.categories,_that.brands,_that.exProducts,_that.exCategories,_that.exBrands);case _:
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

@optionalTypeArgs TResult? whenOrNull<TResult extends Object?>(TResult? Function( String scope,  List<String> products,  List<String> categories,  List<String> brands, @JsonKey(name: 'ex_products')  List<String> exProducts, @JsonKey(name: 'ex_categories')  List<String> exCategories, @JsonKey(name: 'ex_brands')  List<String> exBrands)?  $default,) {final _that = this;
switch (_that) {
case _POSPromotionTargets() when $default != null:
return $default(_that.scope,_that.products,_that.categories,_that.brands,_that.exProducts,_that.exCategories,_that.exBrands);case _:
  return null;

}
}

}

/// @nodoc
@JsonSerializable()

class _POSPromotionTargets implements POSPromotionTargets {
  const _POSPromotionTargets({this.scope = '',  List<String> products = const <String>[],  List<String> categories = const <String>[],  List<String> brands = const <String>[], @JsonKey(name: 'ex_products')  List<String> exProducts = const <String>[], @JsonKey(name: 'ex_categories')  List<String> exCategories = const <String>[], @JsonKey(name: 'ex_brands')  List<String> exBrands = const <String>[]}): _products = products,_categories = categories,_brands = brands,_exProducts = exProducts,_exCategories = exCategories,_exBrands = exBrands;
  factory _POSPromotionTargets.fromJson(Map<String, dynamic> json) => _$POSPromotionTargetsFromJson(json);

/// `ALL` or `SELECTED`.
@override@JsonKey() final  String scope;
 final  List<String> _products;
@override@JsonKey() List<String> get products {
  if (_products is EqualUnmodifiableListView) return _products;
  // ignore: implicit_dynamic_type
  return EqualUnmodifiableListView(_products);
}

/// Already holds every descendant of a named category.
 final  List<String> _categories;
/// Already holds every descendant of a named category.
@override@JsonKey() List<String> get categories {
  if (_categories is EqualUnmodifiableListView) return _categories;
  // ignore: implicit_dynamic_type
  return EqualUnmodifiableListView(_categories);
}

 final  List<String> _brands;
@override@JsonKey() List<String> get brands {
  if (_brands is EqualUnmodifiableListView) return _brands;
  // ignore: implicit_dynamic_type
  return EqualUnmodifiableListView(_brands);
}

 final  List<String> _exProducts;
@override@JsonKey(name: 'ex_products') List<String> get exProducts {
  if (_exProducts is EqualUnmodifiableListView) return _exProducts;
  // ignore: implicit_dynamic_type
  return EqualUnmodifiableListView(_exProducts);
}

 final  List<String> _exCategories;
@override@JsonKey(name: 'ex_categories') List<String> get exCategories {
  if (_exCategories is EqualUnmodifiableListView) return _exCategories;
  // ignore: implicit_dynamic_type
  return EqualUnmodifiableListView(_exCategories);
}

 final  List<String> _exBrands;
@override@JsonKey(name: 'ex_brands') List<String> get exBrands {
  if (_exBrands is EqualUnmodifiableListView) return _exBrands;
  // ignore: implicit_dynamic_type
  return EqualUnmodifiableListView(_exBrands);
}


/// Create a copy of POSPromotionTargets
/// with the given fields replaced by the non-null parameter values.
@override @JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
_$POSPromotionTargetsCopyWith<_POSPromotionTargets> get copyWith => __$POSPromotionTargetsCopyWithImpl<_POSPromotionTargets>(this, _$identity);

@override
Map<String, dynamic> toJson() {
  return _$POSPromotionTargetsToJson(this, );
}

@override
bool operator ==(Object other) {
    return identical(this, other) || (other.runtimeType == runtimeType&&other is _POSPromotionTargets&&(identical(other.scope, scope) || other.scope == scope)&&const DeepCollectionEquality().equals(other.products, _products)&&const DeepCollectionEquality().equals(other.categories, _categories)&&const DeepCollectionEquality().equals(other.brands, _brands)&&const DeepCollectionEquality().equals(other.exProducts, _exProducts)&&const DeepCollectionEquality().equals(other.exCategories, _exCategories)&&const DeepCollectionEquality().equals(other.exBrands, _exBrands));
}

@JsonKey(includeFromJson: false, includeToJson: false)
@override
int get hashCode {
    return Object.hash(runtimeType,scope,const DeepCollectionEquality().hash(_products),const DeepCollectionEquality().hash(_categories),const DeepCollectionEquality().hash(_brands),const DeepCollectionEquality().hash(_exProducts),const DeepCollectionEquality().hash(_exCategories),const DeepCollectionEquality().hash(_exBrands));
}

@override
String toString() {
    return 'POSPromotionTargets(scope: $scope, products: $products, categories: $categories, brands: $brands, exProducts: $exProducts, exCategories: $exCategories, exBrands: $exBrands)';
}


}

/// @nodoc
abstract mixin class _$POSPromotionTargetsCopyWith<$Res> implements $POSPromotionTargetsCopyWith<$Res> {
  factory _$POSPromotionTargetsCopyWith(_POSPromotionTargets value, $Res Function(_POSPromotionTargets) _then) = __$POSPromotionTargetsCopyWithImpl;
@override @useResult
$Res call({
 String scope, List<String> products, List<String> categories, List<String> brands,@JsonKey(name: 'ex_products') List<String> exProducts,@JsonKey(name: 'ex_categories') List<String> exCategories,@JsonKey(name: 'ex_brands') List<String> exBrands
});




}
/// @nodoc
class __$POSPromotionTargetsCopyWithImpl<$Res>
    implements _$POSPromotionTargetsCopyWith<$Res> {
  __$POSPromotionTargetsCopyWithImpl(this._self, this._then);

  final _POSPromotionTargets _self;
  final $Res Function(_POSPromotionTargets) _then;

/// Create a copy of POSPromotionTargets
/// with the given fields replaced by the non-null parameter values.
@override @pragma('vm:prefer-inline') $Res call({Object? scope = null,Object? products = null,Object? categories = null,Object? brands = null,Object? exProducts = null,Object? exCategories = null,Object? exBrands = null,}) {
  return _then(_POSPromotionTargets(
scope: null == scope ? _self.scope : scope // ignore: cast_nullable_to_non_nullable
as String,products: null == products ? _self._products : products // ignore: cast_nullable_to_non_nullable
as List<String>,categories: null == categories ? _self._categories : categories // ignore: cast_nullable_to_non_nullable
as List<String>,brands: null == brands ? _self._brands : brands // ignore: cast_nullable_to_non_nullable
as List<String>,exProducts: null == exProducts ? _self._exProducts : exProducts // ignore: cast_nullable_to_non_nullable
as List<String>,exCategories: null == exCategories ? _self._exCategories : exCategories // ignore: cast_nullable_to_non_nullable
as List<String>,exBrands: null == exBrands ? _self._exBrands : exBrands // ignore: cast_nullable_to_non_nullable
as List<String>,
  ));
}


}


/// @nodoc
mixin _$POSPromotionMonthDayRange {

 int get from; int get to;
/// Create a copy of POSPromotionMonthDayRange
/// with the given fields replaced by the non-null parameter values.
@JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
$POSPromotionMonthDayRangeCopyWith<POSPromotionMonthDayRange> get copyWith => _$POSPromotionMonthDayRangeCopyWithImpl<POSPromotionMonthDayRange>(this as POSPromotionMonthDayRange, _$identity);

  /// Serializes this POSPromotionMonthDayRange to a JSON map.
  Map<String, dynamic> toJson();


@override
bool operator ==(Object other) {
  final _this = this as POSPromotionMonthDayRange;
  return identical(this, other) || (other.runtimeType == runtimeType&&other is POSPromotionMonthDayRange&&(identical(other.from, _this.from) || other.from == _this.from)&&(identical(other.to, _this.to) || other.to == _this.to));
}

@JsonKey(includeFromJson: false, includeToJson: false)
@override
int get hashCode {
  final _this = this as POSPromotionMonthDayRange;
  return Object.hash(runtimeType,_this.from,_this.to);
}

@override
String toString() {
  final _this = this as POSPromotionMonthDayRange;
  return 'POSPromotionMonthDayRange(from: ${_this.from}, to: ${_this.to})';
}


}

/// @nodoc
abstract mixin class $POSPromotionMonthDayRangeCopyWith<$Res>  {
  factory $POSPromotionMonthDayRangeCopyWith(POSPromotionMonthDayRange value, $Res Function(POSPromotionMonthDayRange) _then) = _$POSPromotionMonthDayRangeCopyWithImpl;
@useResult
$Res call({
 int from, int to
});




}
/// @nodoc
class _$POSPromotionMonthDayRangeCopyWithImpl<$Res>
    implements $POSPromotionMonthDayRangeCopyWith<$Res> {
  _$POSPromotionMonthDayRangeCopyWithImpl(this._self, this._then);

  final POSPromotionMonthDayRange _self;
  final $Res Function(POSPromotionMonthDayRange) _then;

/// Create a copy of POSPromotionMonthDayRange
/// with the given fields replaced by the non-null parameter values.
@pragma('vm:prefer-inline') @override $Res call({Object? from = null,Object? to = null,}) {
  return _then(POSPromotionMonthDayRange(
from: null == from ? _self.from : from // ignore: cast_nullable_to_non_nullable
as int,to: null == to ? _self.to : to // ignore: cast_nullable_to_non_nullable
as int,
  ));
}

}


/// Adds pattern-matching-related methods to [POSPromotionMonthDayRange].
extension POSPromotionMonthDayRangePatterns on POSPromotionMonthDayRange {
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

@optionalTypeArgs TResult maybeMap<TResult extends Object?>(TResult Function( _POSPromotionMonthDayRange value)?  $default,{required TResult orElse(),}){
final _that = this;
switch (_that) {
case _POSPromotionMonthDayRange() when $default != null:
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

@optionalTypeArgs TResult map<TResult extends Object?>(TResult Function( _POSPromotionMonthDayRange value)  $default,){
final _that = this;
switch (_that) {
case _POSPromotionMonthDayRange():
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

@optionalTypeArgs TResult? mapOrNull<TResult extends Object?>(TResult? Function( _POSPromotionMonthDayRange value)?  $default,){
final _that = this;
switch (_that) {
case _POSPromotionMonthDayRange() when $default != null:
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

@optionalTypeArgs TResult maybeWhen<TResult extends Object?>(TResult Function( int from,  int to)?  $default,{required TResult orElse(),}) {final _that = this;
switch (_that) {
case _POSPromotionMonthDayRange() when $default != null:
return $default(_that.from,_that.to);case _:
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

@optionalTypeArgs TResult when<TResult extends Object?>(TResult Function( int from,  int to)  $default,) {final _that = this;
switch (_that) {
case _POSPromotionMonthDayRange():
return $default(_that.from,_that.to);case _:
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

@optionalTypeArgs TResult? whenOrNull<TResult extends Object?>(TResult? Function( int from,  int to)?  $default,) {final _that = this;
switch (_that) {
case _POSPromotionMonthDayRange() when $default != null:
return $default(_that.from,_that.to);case _:
  return null;

}
}

}

/// @nodoc
@JsonSerializable()

class _POSPromotionMonthDayRange implements POSPromotionMonthDayRange {
  const _POSPromotionMonthDayRange({required this.from, required this.to});
  factory _POSPromotionMonthDayRange.fromJson(Map<String, dynamic> json) => _$POSPromotionMonthDayRangeFromJson(json);

@override final  int from;
@override final  int to;

/// Create a copy of POSPromotionMonthDayRange
/// with the given fields replaced by the non-null parameter values.
@override @JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
_$POSPromotionMonthDayRangeCopyWith<_POSPromotionMonthDayRange> get copyWith => __$POSPromotionMonthDayRangeCopyWithImpl<_POSPromotionMonthDayRange>(this, _$identity);

@override
Map<String, dynamic> toJson() {
  return _$POSPromotionMonthDayRangeToJson(this, );
}

@override
bool operator ==(Object other) {
    return identical(this, other) || (other.runtimeType == runtimeType&&other is _POSPromotionMonthDayRange&&(identical(other.from, from) || other.from == from)&&(identical(other.to, to) || other.to == to));
}

@JsonKey(includeFromJson: false, includeToJson: false)
@override
int get hashCode {
    return Object.hash(runtimeType,from,to);
}

@override
String toString() {
    return 'POSPromotionMonthDayRange(from: $from, to: $to)';
}


}

/// @nodoc
abstract mixin class _$POSPromotionMonthDayRangeCopyWith<$Res> implements $POSPromotionMonthDayRangeCopyWith<$Res> {
  factory _$POSPromotionMonthDayRangeCopyWith(_POSPromotionMonthDayRange value, $Res Function(_POSPromotionMonthDayRange) _then) = __$POSPromotionMonthDayRangeCopyWithImpl;
@override @useResult
$Res call({
 int from, int to
});




}
/// @nodoc
class __$POSPromotionMonthDayRangeCopyWithImpl<$Res>
    implements _$POSPromotionMonthDayRangeCopyWith<$Res> {
  __$POSPromotionMonthDayRangeCopyWithImpl(this._self, this._then);

  final _POSPromotionMonthDayRange _self;
  final $Res Function(_POSPromotionMonthDayRange) _then;

/// Create a copy of POSPromotionMonthDayRange
/// with the given fields replaced by the non-null parameter values.
@override @pragma('vm:prefer-inline') $Res call({Object? from = null,Object? to = null,}) {
  return _then(_POSPromotionMonthDayRange(
from: null == from ? _self.from : from // ignore: cast_nullable_to_non_nullable
as int,to: null == to ? _self.to : to // ignore: cast_nullable_to_non_nullable
as int,
  ));
}


}


/// @nodoc
mixin _$POSPromotionSchedule {

/// YYYY-MM-DD
@JsonKey(name: 'start_at') String? get startAt;/// YYYY-MM-DD
@JsonKey(name: 'end_at') String? get endAt;/// ISO weekdays, 1 Monday to 7 Sunday.
@JsonKey(name: 'days_of_week') List<int> get daysOfWeek;@JsonKey(name: 'month_day_ranges') List<POSPromotionMonthDayRange> get monthDayRanges;/// HH:MM or HH:MM:SS; from after to runs past midnight. Only the till knows the hour.
@JsonKey(name: 'time_from') String? get timeFrom;@JsonKey(name: 'time_to') String? get timeTo;@JsonKey(name: 'channel_pos') bool get channelPos;@JsonKey(name: 'channel_sales') bool get channelSales;@JsonKey(name: 'branch_ids') List<String> get branchIds;@JsonKey(name: 'outlet_ids') List<String> get outletIds;/// The sales channels (Saluran Penjualan) the promotion is limited to; empty or absent is
/// every channel. Only sent with `?sales_channels=1`.
@JsonKey(name: 'sales_channel_ids') List<String> get salesChannelIds;
/// Create a copy of POSPromotionSchedule
/// with the given fields replaced by the non-null parameter values.
@JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
$POSPromotionScheduleCopyWith<POSPromotionSchedule> get copyWith => _$POSPromotionScheduleCopyWithImpl<POSPromotionSchedule>(this as POSPromotionSchedule, _$identity);

  /// Serializes this POSPromotionSchedule to a JSON map.
  Map<String, dynamic> toJson();


@override
bool operator ==(Object other) {
  final _this = this as POSPromotionSchedule;
  return identical(this, other) || (other.runtimeType == runtimeType&&other is POSPromotionSchedule&&(identical(other.startAt, _this.startAt) || other.startAt == _this.startAt)&&(identical(other.endAt, _this.endAt) || other.endAt == _this.endAt)&&const DeepCollectionEquality().equals(other.daysOfWeek, _this.daysOfWeek)&&const DeepCollectionEquality().equals(other.monthDayRanges, _this.monthDayRanges)&&(identical(other.timeFrom, _this.timeFrom) || other.timeFrom == _this.timeFrom)&&(identical(other.timeTo, _this.timeTo) || other.timeTo == _this.timeTo)&&(identical(other.channelPos, _this.channelPos) || other.channelPos == _this.channelPos)&&(identical(other.channelSales, _this.channelSales) || other.channelSales == _this.channelSales)&&const DeepCollectionEquality().equals(other.branchIds, _this.branchIds)&&const DeepCollectionEquality().equals(other.outletIds, _this.outletIds)&&const DeepCollectionEquality().equals(other.salesChannelIds, _this.salesChannelIds));
}

@JsonKey(includeFromJson: false, includeToJson: false)
@override
int get hashCode {
  final _this = this as POSPromotionSchedule;
  return Object.hash(runtimeType,_this.startAt,_this.endAt,const DeepCollectionEquality().hash(_this.daysOfWeek),const DeepCollectionEquality().hash(_this.monthDayRanges),_this.timeFrom,_this.timeTo,_this.channelPos,_this.channelSales,const DeepCollectionEquality().hash(_this.branchIds),const DeepCollectionEquality().hash(_this.outletIds),const DeepCollectionEquality().hash(_this.salesChannelIds));
}

@override
String toString() {
  final _this = this as POSPromotionSchedule;
  return 'POSPromotionSchedule(startAt: ${_this.startAt}, endAt: ${_this.endAt}, daysOfWeek: ${_this.daysOfWeek}, monthDayRanges: ${_this.monthDayRanges}, timeFrom: ${_this.timeFrom}, timeTo: ${_this.timeTo}, channelPos: ${_this.channelPos}, channelSales: ${_this.channelSales}, branchIds: ${_this.branchIds}, outletIds: ${_this.outletIds}, salesChannelIds: ${_this.salesChannelIds})';
}


}

/// @nodoc
abstract mixin class $POSPromotionScheduleCopyWith<$Res>  {
  factory $POSPromotionScheduleCopyWith(POSPromotionSchedule value, $Res Function(POSPromotionSchedule) _then) = _$POSPromotionScheduleCopyWithImpl;
@useResult
$Res call({
@JsonKey(name: 'start_at') String? startAt,@JsonKey(name: 'end_at') String? endAt,@JsonKey(name: 'days_of_week') List<int> daysOfWeek,@JsonKey(name: 'month_day_ranges') List<POSPromotionMonthDayRange> monthDayRanges,@JsonKey(name: 'time_from') String? timeFrom,@JsonKey(name: 'time_to') String? timeTo,@JsonKey(name: 'channel_pos') bool channelPos,@JsonKey(name: 'channel_sales') bool channelSales,@JsonKey(name: 'branch_ids') List<String> branchIds,@JsonKey(name: 'outlet_ids') List<String> outletIds,@JsonKey(name: 'sales_channel_ids') List<String> salesChannelIds
});




}
/// @nodoc
class _$POSPromotionScheduleCopyWithImpl<$Res>
    implements $POSPromotionScheduleCopyWith<$Res> {
  _$POSPromotionScheduleCopyWithImpl(this._self, this._then);

  final POSPromotionSchedule _self;
  final $Res Function(POSPromotionSchedule) _then;

/// Create a copy of POSPromotionSchedule
/// with the given fields replaced by the non-null parameter values.
@pragma('vm:prefer-inline') @override $Res call({Object? startAt = freezed,Object? endAt = freezed,Object? daysOfWeek = null,Object? monthDayRanges = null,Object? timeFrom = freezed,Object? timeTo = freezed,Object? channelPos = null,Object? channelSales = null,Object? branchIds = null,Object? outletIds = null,Object? salesChannelIds = null,}) {
  return _then(POSPromotionSchedule(
startAt: freezed == startAt ? _self.startAt : startAt // ignore: cast_nullable_to_non_nullable
as String?,endAt: freezed == endAt ? _self.endAt : endAt // ignore: cast_nullable_to_non_nullable
as String?,daysOfWeek: null == daysOfWeek ? _self.daysOfWeek : daysOfWeek // ignore: cast_nullable_to_non_nullable
as List<int>,monthDayRanges: null == monthDayRanges ? _self.monthDayRanges : monthDayRanges // ignore: cast_nullable_to_non_nullable
as List<POSPromotionMonthDayRange>,timeFrom: freezed == timeFrom ? _self.timeFrom : timeFrom // ignore: cast_nullable_to_non_nullable
as String?,timeTo: freezed == timeTo ? _self.timeTo : timeTo // ignore: cast_nullable_to_non_nullable
as String?,channelPos: null == channelPos ? _self.channelPos : channelPos // ignore: cast_nullable_to_non_nullable
as bool,channelSales: null == channelSales ? _self.channelSales : channelSales // ignore: cast_nullable_to_non_nullable
as bool,branchIds: null == branchIds ? _self.branchIds : branchIds // ignore: cast_nullable_to_non_nullable
as List<String>,outletIds: null == outletIds ? _self.outletIds : outletIds // ignore: cast_nullable_to_non_nullable
as List<String>,salesChannelIds: null == salesChannelIds ? _self.salesChannelIds : salesChannelIds // ignore: cast_nullable_to_non_nullable
as List<String>,
  ));
}

}


/// Adds pattern-matching-related methods to [POSPromotionSchedule].
extension POSPromotionSchedulePatterns on POSPromotionSchedule {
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

@optionalTypeArgs TResult maybeMap<TResult extends Object?>(TResult Function( _POSPromotionSchedule value)?  $default,{required TResult orElse(),}){
final _that = this;
switch (_that) {
case _POSPromotionSchedule() when $default != null:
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

@optionalTypeArgs TResult map<TResult extends Object?>(TResult Function( _POSPromotionSchedule value)  $default,){
final _that = this;
switch (_that) {
case _POSPromotionSchedule():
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

@optionalTypeArgs TResult? mapOrNull<TResult extends Object?>(TResult? Function( _POSPromotionSchedule value)?  $default,){
final _that = this;
switch (_that) {
case _POSPromotionSchedule() when $default != null:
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

@optionalTypeArgs TResult maybeWhen<TResult extends Object?>(TResult Function(@JsonKey(name: 'start_at')  String? startAt, @JsonKey(name: 'end_at')  String? endAt, @JsonKey(name: 'days_of_week')  List<int> daysOfWeek, @JsonKey(name: 'month_day_ranges')  List<POSPromotionMonthDayRange> monthDayRanges, @JsonKey(name: 'time_from')  String? timeFrom, @JsonKey(name: 'time_to')  String? timeTo, @JsonKey(name: 'channel_pos')  bool channelPos, @JsonKey(name: 'channel_sales')  bool channelSales, @JsonKey(name: 'branch_ids')  List<String> branchIds, @JsonKey(name: 'outlet_ids')  List<String> outletIds, @JsonKey(name: 'sales_channel_ids')  List<String> salesChannelIds)?  $default,{required TResult orElse(),}) {final _that = this;
switch (_that) {
case _POSPromotionSchedule() when $default != null:
return $default(_that.startAt,_that.endAt,_that.daysOfWeek,_that.monthDayRanges,_that.timeFrom,_that.timeTo,_that.channelPos,_that.channelSales,_that.branchIds,_that.outletIds,_that.salesChannelIds);case _:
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

@optionalTypeArgs TResult when<TResult extends Object?>(TResult Function(@JsonKey(name: 'start_at')  String? startAt, @JsonKey(name: 'end_at')  String? endAt, @JsonKey(name: 'days_of_week')  List<int> daysOfWeek, @JsonKey(name: 'month_day_ranges')  List<POSPromotionMonthDayRange> monthDayRanges, @JsonKey(name: 'time_from')  String? timeFrom, @JsonKey(name: 'time_to')  String? timeTo, @JsonKey(name: 'channel_pos')  bool channelPos, @JsonKey(name: 'channel_sales')  bool channelSales, @JsonKey(name: 'branch_ids')  List<String> branchIds, @JsonKey(name: 'outlet_ids')  List<String> outletIds, @JsonKey(name: 'sales_channel_ids')  List<String> salesChannelIds)  $default,) {final _that = this;
switch (_that) {
case _POSPromotionSchedule():
return $default(_that.startAt,_that.endAt,_that.daysOfWeek,_that.monthDayRanges,_that.timeFrom,_that.timeTo,_that.channelPos,_that.channelSales,_that.branchIds,_that.outletIds,_that.salesChannelIds);case _:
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

@optionalTypeArgs TResult? whenOrNull<TResult extends Object?>(TResult? Function(@JsonKey(name: 'start_at')  String? startAt, @JsonKey(name: 'end_at')  String? endAt, @JsonKey(name: 'days_of_week')  List<int> daysOfWeek, @JsonKey(name: 'month_day_ranges')  List<POSPromotionMonthDayRange> monthDayRanges, @JsonKey(name: 'time_from')  String? timeFrom, @JsonKey(name: 'time_to')  String? timeTo, @JsonKey(name: 'channel_pos')  bool channelPos, @JsonKey(name: 'channel_sales')  bool channelSales, @JsonKey(name: 'branch_ids')  List<String> branchIds, @JsonKey(name: 'outlet_ids')  List<String> outletIds, @JsonKey(name: 'sales_channel_ids')  List<String> salesChannelIds)?  $default,) {final _that = this;
switch (_that) {
case _POSPromotionSchedule() when $default != null:
return $default(_that.startAt,_that.endAt,_that.daysOfWeek,_that.monthDayRanges,_that.timeFrom,_that.timeTo,_that.channelPos,_that.channelSales,_that.branchIds,_that.outletIds,_that.salesChannelIds);case _:
  return null;

}
}

}

/// @nodoc
@JsonSerializable()

class _POSPromotionSchedule implements POSPromotionSchedule {
  const _POSPromotionSchedule({@JsonKey(name: 'start_at') this.startAt, @JsonKey(name: 'end_at') this.endAt, @JsonKey(name: 'days_of_week')  List<int> daysOfWeek = const <int>[], @JsonKey(name: 'month_day_ranges')  List<POSPromotionMonthDayRange> monthDayRanges = const <POSPromotionMonthDayRange>[], @JsonKey(name: 'time_from') this.timeFrom, @JsonKey(name: 'time_to') this.timeTo, @JsonKey(name: 'channel_pos') this.channelPos = false, @JsonKey(name: 'channel_sales') this.channelSales = false, @JsonKey(name: 'branch_ids')  List<String> branchIds = const <String>[], @JsonKey(name: 'outlet_ids')  List<String> outletIds = const <String>[], @JsonKey(name: 'sales_channel_ids')  List<String> salesChannelIds = const <String>[]}): _daysOfWeek = daysOfWeek,_monthDayRanges = monthDayRanges,_branchIds = branchIds,_outletIds = outletIds,_salesChannelIds = salesChannelIds;
  factory _POSPromotionSchedule.fromJson(Map<String, dynamic> json) => _$POSPromotionScheduleFromJson(json);

/// YYYY-MM-DD
@override@JsonKey(name: 'start_at') final  String? startAt;
/// YYYY-MM-DD
@override@JsonKey(name: 'end_at') final  String? endAt;
/// ISO weekdays, 1 Monday to 7 Sunday.
 final  List<int> _daysOfWeek;
/// ISO weekdays, 1 Monday to 7 Sunday.
@override@JsonKey(name: 'days_of_week') List<int> get daysOfWeek {
  if (_daysOfWeek is EqualUnmodifiableListView) return _daysOfWeek;
  // ignore: implicit_dynamic_type
  return EqualUnmodifiableListView(_daysOfWeek);
}

 final  List<POSPromotionMonthDayRange> _monthDayRanges;
@override@JsonKey(name: 'month_day_ranges') List<POSPromotionMonthDayRange> get monthDayRanges {
  if (_monthDayRanges is EqualUnmodifiableListView) return _monthDayRanges;
  // ignore: implicit_dynamic_type
  return EqualUnmodifiableListView(_monthDayRanges);
}

/// HH:MM or HH:MM:SS; from after to runs past midnight. Only the till knows the hour.
@override@JsonKey(name: 'time_from') final  String? timeFrom;
@override@JsonKey(name: 'time_to') final  String? timeTo;
@override@JsonKey(name: 'channel_pos') final  bool channelPos;
@override@JsonKey(name: 'channel_sales') final  bool channelSales;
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

/// The sales channels (Saluran Penjualan) the promotion is limited to; empty or absent is
/// every channel. Only sent with `?sales_channels=1`.
 final  List<String> _salesChannelIds;
/// The sales channels (Saluran Penjualan) the promotion is limited to; empty or absent is
/// every channel. Only sent with `?sales_channels=1`.
@override@JsonKey(name: 'sales_channel_ids') List<String> get salesChannelIds {
  if (_salesChannelIds is EqualUnmodifiableListView) return _salesChannelIds;
  // ignore: implicit_dynamic_type
  return EqualUnmodifiableListView(_salesChannelIds);
}


/// Create a copy of POSPromotionSchedule
/// with the given fields replaced by the non-null parameter values.
@override @JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
_$POSPromotionScheduleCopyWith<_POSPromotionSchedule> get copyWith => __$POSPromotionScheduleCopyWithImpl<_POSPromotionSchedule>(this, _$identity);

@override
Map<String, dynamic> toJson() {
  return _$POSPromotionScheduleToJson(this, );
}

@override
bool operator ==(Object other) {
    return identical(this, other) || (other.runtimeType == runtimeType&&other is _POSPromotionSchedule&&(identical(other.startAt, startAt) || other.startAt == startAt)&&(identical(other.endAt, endAt) || other.endAt == endAt)&&const DeepCollectionEquality().equals(other.daysOfWeek, _daysOfWeek)&&const DeepCollectionEquality().equals(other.monthDayRanges, _monthDayRanges)&&(identical(other.timeFrom, timeFrom) || other.timeFrom == timeFrom)&&(identical(other.timeTo, timeTo) || other.timeTo == timeTo)&&(identical(other.channelPos, channelPos) || other.channelPos == channelPos)&&(identical(other.channelSales, channelSales) || other.channelSales == channelSales)&&const DeepCollectionEquality().equals(other.branchIds, _branchIds)&&const DeepCollectionEquality().equals(other.outletIds, _outletIds)&&const DeepCollectionEquality().equals(other.salesChannelIds, _salesChannelIds));
}

@JsonKey(includeFromJson: false, includeToJson: false)
@override
int get hashCode {
    return Object.hash(runtimeType,startAt,endAt,const DeepCollectionEquality().hash(_daysOfWeek),const DeepCollectionEquality().hash(_monthDayRanges),timeFrom,timeTo,channelPos,channelSales,const DeepCollectionEquality().hash(_branchIds),const DeepCollectionEquality().hash(_outletIds),const DeepCollectionEquality().hash(_salesChannelIds));
}

@override
String toString() {
    return 'POSPromotionSchedule(startAt: $startAt, endAt: $endAt, daysOfWeek: $daysOfWeek, monthDayRanges: $monthDayRanges, timeFrom: $timeFrom, timeTo: $timeTo, channelPos: $channelPos, channelSales: $channelSales, branchIds: $branchIds, outletIds: $outletIds, salesChannelIds: $salesChannelIds)';
}


}

/// @nodoc
abstract mixin class _$POSPromotionScheduleCopyWith<$Res> implements $POSPromotionScheduleCopyWith<$Res> {
  factory _$POSPromotionScheduleCopyWith(_POSPromotionSchedule value, $Res Function(_POSPromotionSchedule) _then) = __$POSPromotionScheduleCopyWithImpl;
@override @useResult
$Res call({
@JsonKey(name: 'start_at') String? startAt,@JsonKey(name: 'end_at') String? endAt,@JsonKey(name: 'days_of_week') List<int> daysOfWeek,@JsonKey(name: 'month_day_ranges') List<POSPromotionMonthDayRange> monthDayRanges,@JsonKey(name: 'time_from') String? timeFrom,@JsonKey(name: 'time_to') String? timeTo,@JsonKey(name: 'channel_pos') bool channelPos,@JsonKey(name: 'channel_sales') bool channelSales,@JsonKey(name: 'branch_ids') List<String> branchIds,@JsonKey(name: 'outlet_ids') List<String> outletIds,@JsonKey(name: 'sales_channel_ids') List<String> salesChannelIds
});




}
/// @nodoc
class __$POSPromotionScheduleCopyWithImpl<$Res>
    implements _$POSPromotionScheduleCopyWith<$Res> {
  __$POSPromotionScheduleCopyWithImpl(this._self, this._then);

  final _POSPromotionSchedule _self;
  final $Res Function(_POSPromotionSchedule) _then;

/// Create a copy of POSPromotionSchedule
/// with the given fields replaced by the non-null parameter values.
@override @pragma('vm:prefer-inline') $Res call({Object? startAt = freezed,Object? endAt = freezed,Object? daysOfWeek = null,Object? monthDayRanges = null,Object? timeFrom = freezed,Object? timeTo = freezed,Object? channelPos = null,Object? channelSales = null,Object? branchIds = null,Object? outletIds = null,Object? salesChannelIds = null,}) {
  return _then(_POSPromotionSchedule(
startAt: freezed == startAt ? _self.startAt : startAt // ignore: cast_nullable_to_non_nullable
as String?,endAt: freezed == endAt ? _self.endAt : endAt // ignore: cast_nullable_to_non_nullable
as String?,daysOfWeek: null == daysOfWeek ? _self._daysOfWeek : daysOfWeek // ignore: cast_nullable_to_non_nullable
as List<int>,monthDayRanges: null == monthDayRanges ? _self._monthDayRanges : monthDayRanges // ignore: cast_nullable_to_non_nullable
as List<POSPromotionMonthDayRange>,timeFrom: freezed == timeFrom ? _self.timeFrom : timeFrom // ignore: cast_nullable_to_non_nullable
as String?,timeTo: freezed == timeTo ? _self.timeTo : timeTo // ignore: cast_nullable_to_non_nullable
as String?,channelPos: null == channelPos ? _self.channelPos : channelPos // ignore: cast_nullable_to_non_nullable
as bool,channelSales: null == channelSales ? _self.channelSales : channelSales // ignore: cast_nullable_to_non_nullable
as bool,branchIds: null == branchIds ? _self._branchIds : branchIds // ignore: cast_nullable_to_non_nullable
as List<String>,outletIds: null == outletIds ? _self._outletIds : outletIds // ignore: cast_nullable_to_non_nullable
as List<String>,salesChannelIds: null == salesChannelIds ? _self._salesChannelIds : salesChannelIds // ignore: cast_nullable_to_non_nullable
as List<String>,
  ));
}


}


/// @nodoc
mixin _$POSPromotionRule {

 String get id; String get code; String get name;/// Higher first.
 int get priority;@JsonKey(name: 'is_stackable') bool get isStackable;/// Missing reads as true, as the web reads it (`allow_other_discounts !== false`): a server
/// that does not send the flag must not lock every promoted line against other discounts.
@JsonKey(name: 'allow_other_discounts') bool get allowOtherDiscounts;/// A promotion the cashier picks by hand ("Promo Transaksi"); [conditionNote] tells what to
/// check.
@JsonKey(name: 'is_manual') bool get isManual;@JsonKey(name: 'condition_type') String get conditionType;@JsonKey(name: 'condition_note') String? get conditionNote;@JsonKey(name: 'min_qty') num get minQty;@JsonKey(name: 'min_amount') num get minAmount;@JsonKey(name: 'is_multiple') bool get isMultiple;@JsonKey(name: 'result_type') String get resultType;/// Canonical step formula ("100", "10", "#5000").
 String get formula;@JsonKey(name: 'max_discounted_qty') num get maxDiscountedQty; POSPromotionTargets get condition; POSPromotionTargets get result; POSPromotionSchedule get schedule;
/// Create a copy of POSPromotionRule
/// with the given fields replaced by the non-null parameter values.
@JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
$POSPromotionRuleCopyWith<POSPromotionRule> get copyWith => _$POSPromotionRuleCopyWithImpl<POSPromotionRule>(this as POSPromotionRule, _$identity);

  /// Serializes this POSPromotionRule to a JSON map.
  Map<String, dynamic> toJson();


@override
bool operator ==(Object other) {
  final _this = this as POSPromotionRule;
  return identical(this, other) || (other.runtimeType == runtimeType&&other is POSPromotionRule&&(identical(other.id, _this.id) || other.id == _this.id)&&(identical(other.code, _this.code) || other.code == _this.code)&&(identical(other.name, _this.name) || other.name == _this.name)&&(identical(other.priority, _this.priority) || other.priority == _this.priority)&&(identical(other.isStackable, _this.isStackable) || other.isStackable == _this.isStackable)&&(identical(other.allowOtherDiscounts, _this.allowOtherDiscounts) || other.allowOtherDiscounts == _this.allowOtherDiscounts)&&(identical(other.isManual, _this.isManual) || other.isManual == _this.isManual)&&(identical(other.conditionType, _this.conditionType) || other.conditionType == _this.conditionType)&&(identical(other.conditionNote, _this.conditionNote) || other.conditionNote == _this.conditionNote)&&(identical(other.minQty, _this.minQty) || other.minQty == _this.minQty)&&(identical(other.minAmount, _this.minAmount) || other.minAmount == _this.minAmount)&&(identical(other.isMultiple, _this.isMultiple) || other.isMultiple == _this.isMultiple)&&(identical(other.resultType, _this.resultType) || other.resultType == _this.resultType)&&(identical(other.formula, _this.formula) || other.formula == _this.formula)&&(identical(other.maxDiscountedQty, _this.maxDiscountedQty) || other.maxDiscountedQty == _this.maxDiscountedQty)&&(identical(other.condition, _this.condition) || other.condition == _this.condition)&&(identical(other.result, _this.result) || other.result == _this.result)&&(identical(other.schedule, _this.schedule) || other.schedule == _this.schedule));
}

@JsonKey(includeFromJson: false, includeToJson: false)
@override
int get hashCode {
  final _this = this as POSPromotionRule;
  return Object.hash(runtimeType,_this.id,_this.code,_this.name,_this.priority,_this.isStackable,_this.allowOtherDiscounts,_this.isManual,_this.conditionType,_this.conditionNote,_this.minQty,_this.minAmount,_this.isMultiple,_this.resultType,_this.formula,_this.maxDiscountedQty,_this.condition,_this.result,_this.schedule);
}

@override
String toString() {
  final _this = this as POSPromotionRule;
  return 'POSPromotionRule(id: ${_this.id}, code: ${_this.code}, name: ${_this.name}, priority: ${_this.priority}, isStackable: ${_this.isStackable}, allowOtherDiscounts: ${_this.allowOtherDiscounts}, isManual: ${_this.isManual}, conditionType: ${_this.conditionType}, conditionNote: ${_this.conditionNote}, minQty: ${_this.minQty}, minAmount: ${_this.minAmount}, isMultiple: ${_this.isMultiple}, resultType: ${_this.resultType}, formula: ${_this.formula}, maxDiscountedQty: ${_this.maxDiscountedQty}, condition: ${_this.condition}, result: ${_this.result}, schedule: ${_this.schedule})';
}


}

/// @nodoc
abstract mixin class $POSPromotionRuleCopyWith<$Res>  {
  factory $POSPromotionRuleCopyWith(POSPromotionRule value, $Res Function(POSPromotionRule) _then) = _$POSPromotionRuleCopyWithImpl;
@useResult
$Res call({
 String id, String code, String name, int priority,@JsonKey(name: 'is_stackable') bool isStackable,@JsonKey(name: 'allow_other_discounts') bool allowOtherDiscounts,@JsonKey(name: 'is_manual') bool isManual,@JsonKey(name: 'condition_type') String conditionType,@JsonKey(name: 'condition_note') String? conditionNote,@JsonKey(name: 'min_qty') num minQty,@JsonKey(name: 'min_amount') num minAmount,@JsonKey(name: 'is_multiple') bool isMultiple,@JsonKey(name: 'result_type') String resultType, String formula,@JsonKey(name: 'max_discounted_qty') num maxDiscountedQty, POSPromotionTargets condition, POSPromotionTargets result, POSPromotionSchedule schedule
});


$POSPromotionTargetsCopyWith<$Res> get condition;$POSPromotionTargetsCopyWith<$Res> get result;$POSPromotionScheduleCopyWith<$Res> get schedule;

}
/// @nodoc
class _$POSPromotionRuleCopyWithImpl<$Res>
    implements $POSPromotionRuleCopyWith<$Res> {
  _$POSPromotionRuleCopyWithImpl(this._self, this._then);

  final POSPromotionRule _self;
  final $Res Function(POSPromotionRule) _then;

/// Create a copy of POSPromotionRule
/// with the given fields replaced by the non-null parameter values.
@pragma('vm:prefer-inline') @override $Res call({Object? id = null,Object? code = null,Object? name = null,Object? priority = null,Object? isStackable = null,Object? allowOtherDiscounts = null,Object? isManual = null,Object? conditionType = null,Object? conditionNote = freezed,Object? minQty = null,Object? minAmount = null,Object? isMultiple = null,Object? resultType = null,Object? formula = null,Object? maxDiscountedQty = null,Object? condition = null,Object? result = null,Object? schedule = null,}) {
  return _then(POSPromotionRule(
id: null == id ? _self.id : id // ignore: cast_nullable_to_non_nullable
as String,code: null == code ? _self.code : code // ignore: cast_nullable_to_non_nullable
as String,name: null == name ? _self.name : name // ignore: cast_nullable_to_non_nullable
as String,priority: null == priority ? _self.priority : priority // ignore: cast_nullable_to_non_nullable
as int,isStackable: null == isStackable ? _self.isStackable : isStackable // ignore: cast_nullable_to_non_nullable
as bool,allowOtherDiscounts: null == allowOtherDiscounts ? _self.allowOtherDiscounts : allowOtherDiscounts // ignore: cast_nullable_to_non_nullable
as bool,isManual: null == isManual ? _self.isManual : isManual // ignore: cast_nullable_to_non_nullable
as bool,conditionType: null == conditionType ? _self.conditionType : conditionType // ignore: cast_nullable_to_non_nullable
as String,conditionNote: freezed == conditionNote ? _self.conditionNote : conditionNote // ignore: cast_nullable_to_non_nullable
as String?,minQty: null == minQty ? _self.minQty : minQty // ignore: cast_nullable_to_non_nullable
as num,minAmount: null == minAmount ? _self.minAmount : minAmount // ignore: cast_nullable_to_non_nullable
as num,isMultiple: null == isMultiple ? _self.isMultiple : isMultiple // ignore: cast_nullable_to_non_nullable
as bool,resultType: null == resultType ? _self.resultType : resultType // ignore: cast_nullable_to_non_nullable
as String,formula: null == formula ? _self.formula : formula // ignore: cast_nullable_to_non_nullable
as String,maxDiscountedQty: null == maxDiscountedQty ? _self.maxDiscountedQty : maxDiscountedQty // ignore: cast_nullable_to_non_nullable
as num,condition: null == condition ? _self.condition : condition // ignore: cast_nullable_to_non_nullable
as POSPromotionTargets,result: null == result ? _self.result : result // ignore: cast_nullable_to_non_nullable
as POSPromotionTargets,schedule: null == schedule ? _self.schedule : schedule // ignore: cast_nullable_to_non_nullable
as POSPromotionSchedule,
  ));
}
/// Create a copy of POSPromotionRule
/// with the given fields replaced by the non-null parameter values.
@override
@pragma('vm:prefer-inline')
$POSPromotionTargetsCopyWith<$Res> get condition {
  
  return $POSPromotionTargetsCopyWith<$Res>(_self.condition, (value) {
    return _then(_self.copyWith(condition: value));
  });
}/// Create a copy of POSPromotionRule
/// with the given fields replaced by the non-null parameter values.
@override
@pragma('vm:prefer-inline')
$POSPromotionTargetsCopyWith<$Res> get result {
  
  return $POSPromotionTargetsCopyWith<$Res>(_self.result, (value) {
    return _then(_self.copyWith(result: value));
  });
}/// Create a copy of POSPromotionRule
/// with the given fields replaced by the non-null parameter values.
@override
@pragma('vm:prefer-inline')
$POSPromotionScheduleCopyWith<$Res> get schedule {
  
  return $POSPromotionScheduleCopyWith<$Res>(_self.schedule, (value) {
    return _then(_self.copyWith(schedule: value));
  });
}
}


/// Adds pattern-matching-related methods to [POSPromotionRule].
extension POSPromotionRulePatterns on POSPromotionRule {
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

@optionalTypeArgs TResult maybeMap<TResult extends Object?>(TResult Function( _POSPromotionRule value)?  $default,{required TResult orElse(),}){
final _that = this;
switch (_that) {
case _POSPromotionRule() when $default != null:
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

@optionalTypeArgs TResult map<TResult extends Object?>(TResult Function( _POSPromotionRule value)  $default,){
final _that = this;
switch (_that) {
case _POSPromotionRule():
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

@optionalTypeArgs TResult? mapOrNull<TResult extends Object?>(TResult? Function( _POSPromotionRule value)?  $default,){
final _that = this;
switch (_that) {
case _POSPromotionRule() when $default != null:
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

@optionalTypeArgs TResult maybeWhen<TResult extends Object?>(TResult Function( String id,  String code,  String name,  int priority, @JsonKey(name: 'is_stackable')  bool isStackable, @JsonKey(name: 'allow_other_discounts')  bool allowOtherDiscounts, @JsonKey(name: 'is_manual')  bool isManual, @JsonKey(name: 'condition_type')  String conditionType, @JsonKey(name: 'condition_note')  String? conditionNote, @JsonKey(name: 'min_qty')  num minQty, @JsonKey(name: 'min_amount')  num minAmount, @JsonKey(name: 'is_multiple')  bool isMultiple, @JsonKey(name: 'result_type')  String resultType,  String formula, @JsonKey(name: 'max_discounted_qty')  num maxDiscountedQty,  POSPromotionTargets condition,  POSPromotionTargets result,  POSPromotionSchedule schedule)?  $default,{required TResult orElse(),}) {final _that = this;
switch (_that) {
case _POSPromotionRule() when $default != null:
return $default(_that.id,_that.code,_that.name,_that.priority,_that.isStackable,_that.allowOtherDiscounts,_that.isManual,_that.conditionType,_that.conditionNote,_that.minQty,_that.minAmount,_that.isMultiple,_that.resultType,_that.formula,_that.maxDiscountedQty,_that.condition,_that.result,_that.schedule);case _:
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

@optionalTypeArgs TResult when<TResult extends Object?>(TResult Function( String id,  String code,  String name,  int priority, @JsonKey(name: 'is_stackable')  bool isStackable, @JsonKey(name: 'allow_other_discounts')  bool allowOtherDiscounts, @JsonKey(name: 'is_manual')  bool isManual, @JsonKey(name: 'condition_type')  String conditionType, @JsonKey(name: 'condition_note')  String? conditionNote, @JsonKey(name: 'min_qty')  num minQty, @JsonKey(name: 'min_amount')  num minAmount, @JsonKey(name: 'is_multiple')  bool isMultiple, @JsonKey(name: 'result_type')  String resultType,  String formula, @JsonKey(name: 'max_discounted_qty')  num maxDiscountedQty,  POSPromotionTargets condition,  POSPromotionTargets result,  POSPromotionSchedule schedule)  $default,) {final _that = this;
switch (_that) {
case _POSPromotionRule():
return $default(_that.id,_that.code,_that.name,_that.priority,_that.isStackable,_that.allowOtherDiscounts,_that.isManual,_that.conditionType,_that.conditionNote,_that.minQty,_that.minAmount,_that.isMultiple,_that.resultType,_that.formula,_that.maxDiscountedQty,_that.condition,_that.result,_that.schedule);case _:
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

@optionalTypeArgs TResult? whenOrNull<TResult extends Object?>(TResult? Function( String id,  String code,  String name,  int priority, @JsonKey(name: 'is_stackable')  bool isStackable, @JsonKey(name: 'allow_other_discounts')  bool allowOtherDiscounts, @JsonKey(name: 'is_manual')  bool isManual, @JsonKey(name: 'condition_type')  String conditionType, @JsonKey(name: 'condition_note')  String? conditionNote, @JsonKey(name: 'min_qty')  num minQty, @JsonKey(name: 'min_amount')  num minAmount, @JsonKey(name: 'is_multiple')  bool isMultiple, @JsonKey(name: 'result_type')  String resultType,  String formula, @JsonKey(name: 'max_discounted_qty')  num maxDiscountedQty,  POSPromotionTargets condition,  POSPromotionTargets result,  POSPromotionSchedule schedule)?  $default,) {final _that = this;
switch (_that) {
case _POSPromotionRule() when $default != null:
return $default(_that.id,_that.code,_that.name,_that.priority,_that.isStackable,_that.allowOtherDiscounts,_that.isManual,_that.conditionType,_that.conditionNote,_that.minQty,_that.minAmount,_that.isMultiple,_that.resultType,_that.formula,_that.maxDiscountedQty,_that.condition,_that.result,_that.schedule);case _:
  return null;

}
}

}

/// @nodoc
@JsonSerializable()

class _POSPromotionRule implements POSPromotionRule {
  const _POSPromotionRule({this.id = '', this.code = '', this.name = '', this.priority = 0, @JsonKey(name: 'is_stackable') this.isStackable = false, @JsonKey(name: 'allow_other_discounts') this.allowOtherDiscounts = true, @JsonKey(name: 'is_manual') this.isManual = false, @JsonKey(name: 'condition_type') this.conditionType = '', @JsonKey(name: 'condition_note') this.conditionNote, @JsonKey(name: 'min_qty') this.minQty = 0, @JsonKey(name: 'min_amount') this.minAmount = 0, @JsonKey(name: 'is_multiple') this.isMultiple = false, @JsonKey(name: 'result_type') this.resultType = '', this.formula = '', @JsonKey(name: 'max_discounted_qty') this.maxDiscountedQty = 0, this.condition = const POSPromotionTargets(), this.result = const POSPromotionTargets(), this.schedule = const POSPromotionSchedule()});
  factory _POSPromotionRule.fromJson(Map<String, dynamic> json) => _$POSPromotionRuleFromJson(json);

@override@JsonKey() final  String id;
@override@JsonKey() final  String code;
@override@JsonKey() final  String name;
/// Higher first.
@override@JsonKey() final  int priority;
@override@JsonKey(name: 'is_stackable') final  bool isStackable;
/// Missing reads as true, as the web reads it (`allow_other_discounts !== false`): a server
/// that does not send the flag must not lock every promoted line against other discounts.
@override@JsonKey(name: 'allow_other_discounts') final  bool allowOtherDiscounts;
/// A promotion the cashier picks by hand ("Promo Transaksi"); [conditionNote] tells what to
/// check.
@override@JsonKey(name: 'is_manual') final  bool isManual;
@override@JsonKey(name: 'condition_type') final  String conditionType;
@override@JsonKey(name: 'condition_note') final  String? conditionNote;
@override@JsonKey(name: 'min_qty') final  num minQty;
@override@JsonKey(name: 'min_amount') final  num minAmount;
@override@JsonKey(name: 'is_multiple') final  bool isMultiple;
@override@JsonKey(name: 'result_type') final  String resultType;
/// Canonical step formula ("100", "10", "#5000").
@override@JsonKey() final  String formula;
@override@JsonKey(name: 'max_discounted_qty') final  num maxDiscountedQty;
@override@JsonKey() final  POSPromotionTargets condition;
@override@JsonKey() final  POSPromotionTargets result;
@override@JsonKey() final  POSPromotionSchedule schedule;

/// Create a copy of POSPromotionRule
/// with the given fields replaced by the non-null parameter values.
@override @JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
_$POSPromotionRuleCopyWith<_POSPromotionRule> get copyWith => __$POSPromotionRuleCopyWithImpl<_POSPromotionRule>(this, _$identity);

@override
Map<String, dynamic> toJson() {
  return _$POSPromotionRuleToJson(this, );
}

@override
bool operator ==(Object other) {
    return identical(this, other) || (other.runtimeType == runtimeType&&other is _POSPromotionRule&&(identical(other.id, id) || other.id == id)&&(identical(other.code, code) || other.code == code)&&(identical(other.name, name) || other.name == name)&&(identical(other.priority, priority) || other.priority == priority)&&(identical(other.isStackable, isStackable) || other.isStackable == isStackable)&&(identical(other.allowOtherDiscounts, allowOtherDiscounts) || other.allowOtherDiscounts == allowOtherDiscounts)&&(identical(other.isManual, isManual) || other.isManual == isManual)&&(identical(other.conditionType, conditionType) || other.conditionType == conditionType)&&(identical(other.conditionNote, conditionNote) || other.conditionNote == conditionNote)&&(identical(other.minQty, minQty) || other.minQty == minQty)&&(identical(other.minAmount, minAmount) || other.minAmount == minAmount)&&(identical(other.isMultiple, isMultiple) || other.isMultiple == isMultiple)&&(identical(other.resultType, resultType) || other.resultType == resultType)&&(identical(other.formula, formula) || other.formula == formula)&&(identical(other.maxDiscountedQty, maxDiscountedQty) || other.maxDiscountedQty == maxDiscountedQty)&&(identical(other.condition, condition) || other.condition == condition)&&(identical(other.result, result) || other.result == result)&&(identical(other.schedule, schedule) || other.schedule == schedule));
}

@JsonKey(includeFromJson: false, includeToJson: false)
@override
int get hashCode {
    return Object.hash(runtimeType,id,code,name,priority,isStackable,allowOtherDiscounts,isManual,conditionType,conditionNote,minQty,minAmount,isMultiple,resultType,formula,maxDiscountedQty,condition,result,schedule);
}

@override
String toString() {
    return 'POSPromotionRule(id: $id, code: $code, name: $name, priority: $priority, isStackable: $isStackable, allowOtherDiscounts: $allowOtherDiscounts, isManual: $isManual, conditionType: $conditionType, conditionNote: $conditionNote, minQty: $minQty, minAmount: $minAmount, isMultiple: $isMultiple, resultType: $resultType, formula: $formula, maxDiscountedQty: $maxDiscountedQty, condition: $condition, result: $result, schedule: $schedule)';
}


}

/// @nodoc
abstract mixin class _$POSPromotionRuleCopyWith<$Res> implements $POSPromotionRuleCopyWith<$Res> {
  factory _$POSPromotionRuleCopyWith(_POSPromotionRule value, $Res Function(_POSPromotionRule) _then) = __$POSPromotionRuleCopyWithImpl;
@override @useResult
$Res call({
 String id, String code, String name, int priority,@JsonKey(name: 'is_stackable') bool isStackable,@JsonKey(name: 'allow_other_discounts') bool allowOtherDiscounts,@JsonKey(name: 'is_manual') bool isManual,@JsonKey(name: 'condition_type') String conditionType,@JsonKey(name: 'condition_note') String? conditionNote,@JsonKey(name: 'min_qty') num minQty,@JsonKey(name: 'min_amount') num minAmount,@JsonKey(name: 'is_multiple') bool isMultiple,@JsonKey(name: 'result_type') String resultType, String formula,@JsonKey(name: 'max_discounted_qty') num maxDiscountedQty, POSPromotionTargets condition, POSPromotionTargets result, POSPromotionSchedule schedule
});


@override $POSPromotionTargetsCopyWith<$Res> get condition;@override $POSPromotionTargetsCopyWith<$Res> get result;@override $POSPromotionScheduleCopyWith<$Res> get schedule;

}
/// @nodoc
class __$POSPromotionRuleCopyWithImpl<$Res>
    implements _$POSPromotionRuleCopyWith<$Res> {
  __$POSPromotionRuleCopyWithImpl(this._self, this._then);

  final _POSPromotionRule _self;
  final $Res Function(_POSPromotionRule) _then;

/// Create a copy of POSPromotionRule
/// with the given fields replaced by the non-null parameter values.
@override @pragma('vm:prefer-inline') $Res call({Object? id = null,Object? code = null,Object? name = null,Object? priority = null,Object? isStackable = null,Object? allowOtherDiscounts = null,Object? isManual = null,Object? conditionType = null,Object? conditionNote = freezed,Object? minQty = null,Object? minAmount = null,Object? isMultiple = null,Object? resultType = null,Object? formula = null,Object? maxDiscountedQty = null,Object? condition = null,Object? result = null,Object? schedule = null,}) {
  return _then(_POSPromotionRule(
id: null == id ? _self.id : id // ignore: cast_nullable_to_non_nullable
as String,code: null == code ? _self.code : code // ignore: cast_nullable_to_non_nullable
as String,name: null == name ? _self.name : name // ignore: cast_nullable_to_non_nullable
as String,priority: null == priority ? _self.priority : priority // ignore: cast_nullable_to_non_nullable
as int,isStackable: null == isStackable ? _self.isStackable : isStackable // ignore: cast_nullable_to_non_nullable
as bool,allowOtherDiscounts: null == allowOtherDiscounts ? _self.allowOtherDiscounts : allowOtherDiscounts // ignore: cast_nullable_to_non_nullable
as bool,isManual: null == isManual ? _self.isManual : isManual // ignore: cast_nullable_to_non_nullable
as bool,conditionType: null == conditionType ? _self.conditionType : conditionType // ignore: cast_nullable_to_non_nullable
as String,conditionNote: freezed == conditionNote ? _self.conditionNote : conditionNote // ignore: cast_nullable_to_non_nullable
as String?,minQty: null == minQty ? _self.minQty : minQty // ignore: cast_nullable_to_non_nullable
as num,minAmount: null == minAmount ? _self.minAmount : minAmount // ignore: cast_nullable_to_non_nullable
as num,isMultiple: null == isMultiple ? _self.isMultiple : isMultiple // ignore: cast_nullable_to_non_nullable
as bool,resultType: null == resultType ? _self.resultType : resultType // ignore: cast_nullable_to_non_nullable
as String,formula: null == formula ? _self.formula : formula // ignore: cast_nullable_to_non_nullable
as String,maxDiscountedQty: null == maxDiscountedQty ? _self.maxDiscountedQty : maxDiscountedQty // ignore: cast_nullable_to_non_nullable
as num,condition: null == condition ? _self.condition : condition // ignore: cast_nullable_to_non_nullable
as POSPromotionTargets,result: null == result ? _self.result : result // ignore: cast_nullable_to_non_nullable
as POSPromotionTargets,schedule: null == schedule ? _self.schedule : schedule // ignore: cast_nullable_to_non_nullable
as POSPromotionSchedule,
  ));
}

/// Create a copy of POSPromotionRule
/// with the given fields replaced by the non-null parameter values.
@override
@pragma('vm:prefer-inline')
$POSPromotionTargetsCopyWith<$Res> get condition {
  
  return $POSPromotionTargetsCopyWith<$Res>(_self.condition, (value) {
    return _then(_self.copyWith(condition: value));
  });
}/// Create a copy of POSPromotionRule
/// with the given fields replaced by the non-null parameter values.
@override
@pragma('vm:prefer-inline')
$POSPromotionTargetsCopyWith<$Res> get result {
  
  return $POSPromotionTargetsCopyWith<$Res>(_self.result, (value) {
    return _then(_self.copyWith(result: value));
  });
}/// Create a copy of POSPromotionRule
/// with the given fields replaced by the non-null parameter values.
@override
@pragma('vm:prefer-inline')
$POSPromotionScheduleCopyWith<$Res> get schedule {
  
  return $POSPromotionScheduleCopyWith<$Res>(_self.schedule, (value) {
    return _then(_self.copyWith(schedule: value));
  });
}
}


/// @nodoc
mixin _$POSPromotionSyncResponse {

/// false while the promotions add-on is off: the list is empty and the device clears its
/// cache.
 bool get enabled;/// RFC3339
@JsonKey(name: 'synced_at') String get syncedAt;@JsonKey(name: 'branch_id') String get branchId;@JsonKey(name: 'outlet_id') String get outletId; List<POSPromotionRule> get promotions;
/// Create a copy of POSPromotionSyncResponse
/// with the given fields replaced by the non-null parameter values.
@JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
$POSPromotionSyncResponseCopyWith<POSPromotionSyncResponse> get copyWith => _$POSPromotionSyncResponseCopyWithImpl<POSPromotionSyncResponse>(this as POSPromotionSyncResponse, _$identity);

  /// Serializes this POSPromotionSyncResponse to a JSON map.
  Map<String, dynamic> toJson();


@override
bool operator ==(Object other) {
  final _this = this as POSPromotionSyncResponse;
  return identical(this, other) || (other.runtimeType == runtimeType&&other is POSPromotionSyncResponse&&(identical(other.enabled, _this.enabled) || other.enabled == _this.enabled)&&(identical(other.syncedAt, _this.syncedAt) || other.syncedAt == _this.syncedAt)&&(identical(other.branchId, _this.branchId) || other.branchId == _this.branchId)&&(identical(other.outletId, _this.outletId) || other.outletId == _this.outletId)&&const DeepCollectionEquality().equals(other.promotions, _this.promotions));
}

@JsonKey(includeFromJson: false, includeToJson: false)
@override
int get hashCode {
  final _this = this as POSPromotionSyncResponse;
  return Object.hash(runtimeType,_this.enabled,_this.syncedAt,_this.branchId,_this.outletId,const DeepCollectionEquality().hash(_this.promotions));
}

@override
String toString() {
  final _this = this as POSPromotionSyncResponse;
  return 'POSPromotionSyncResponse(enabled: ${_this.enabled}, syncedAt: ${_this.syncedAt}, branchId: ${_this.branchId}, outletId: ${_this.outletId}, promotions: ${_this.promotions})';
}


}

/// @nodoc
abstract mixin class $POSPromotionSyncResponseCopyWith<$Res>  {
  factory $POSPromotionSyncResponseCopyWith(POSPromotionSyncResponse value, $Res Function(POSPromotionSyncResponse) _then) = _$POSPromotionSyncResponseCopyWithImpl;
@useResult
$Res call({
 bool enabled,@JsonKey(name: 'synced_at') String syncedAt,@JsonKey(name: 'branch_id') String branchId,@JsonKey(name: 'outlet_id') String outletId, List<POSPromotionRule> promotions
});




}
/// @nodoc
class _$POSPromotionSyncResponseCopyWithImpl<$Res>
    implements $POSPromotionSyncResponseCopyWith<$Res> {
  _$POSPromotionSyncResponseCopyWithImpl(this._self, this._then);

  final POSPromotionSyncResponse _self;
  final $Res Function(POSPromotionSyncResponse) _then;

/// Create a copy of POSPromotionSyncResponse
/// with the given fields replaced by the non-null parameter values.
@pragma('vm:prefer-inline') @override $Res call({Object? enabled = null,Object? syncedAt = null,Object? branchId = null,Object? outletId = null,Object? promotions = null,}) {
  return _then(POSPromotionSyncResponse(
enabled: null == enabled ? _self.enabled : enabled // ignore: cast_nullable_to_non_nullable
as bool,syncedAt: null == syncedAt ? _self.syncedAt : syncedAt // ignore: cast_nullable_to_non_nullable
as String,branchId: null == branchId ? _self.branchId : branchId // ignore: cast_nullable_to_non_nullable
as String,outletId: null == outletId ? _self.outletId : outletId // ignore: cast_nullable_to_non_nullable
as String,promotions: null == promotions ? _self.promotions : promotions // ignore: cast_nullable_to_non_nullable
as List<POSPromotionRule>,
  ));
}

}


/// Adds pattern-matching-related methods to [POSPromotionSyncResponse].
extension POSPromotionSyncResponsePatterns on POSPromotionSyncResponse {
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

@optionalTypeArgs TResult maybeMap<TResult extends Object?>(TResult Function( _POSPromotionSyncResponse value)?  $default,{required TResult orElse(),}){
final _that = this;
switch (_that) {
case _POSPromotionSyncResponse() when $default != null:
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

@optionalTypeArgs TResult map<TResult extends Object?>(TResult Function( _POSPromotionSyncResponse value)  $default,){
final _that = this;
switch (_that) {
case _POSPromotionSyncResponse():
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

@optionalTypeArgs TResult? mapOrNull<TResult extends Object?>(TResult? Function( _POSPromotionSyncResponse value)?  $default,){
final _that = this;
switch (_that) {
case _POSPromotionSyncResponse() when $default != null:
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

@optionalTypeArgs TResult maybeWhen<TResult extends Object?>(TResult Function( bool enabled, @JsonKey(name: 'synced_at')  String syncedAt, @JsonKey(name: 'branch_id')  String branchId, @JsonKey(name: 'outlet_id')  String outletId,  List<POSPromotionRule> promotions)?  $default,{required TResult orElse(),}) {final _that = this;
switch (_that) {
case _POSPromotionSyncResponse() when $default != null:
return $default(_that.enabled,_that.syncedAt,_that.branchId,_that.outletId,_that.promotions);case _:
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

@optionalTypeArgs TResult when<TResult extends Object?>(TResult Function( bool enabled, @JsonKey(name: 'synced_at')  String syncedAt, @JsonKey(name: 'branch_id')  String branchId, @JsonKey(name: 'outlet_id')  String outletId,  List<POSPromotionRule> promotions)  $default,) {final _that = this;
switch (_that) {
case _POSPromotionSyncResponse():
return $default(_that.enabled,_that.syncedAt,_that.branchId,_that.outletId,_that.promotions);case _:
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

@optionalTypeArgs TResult? whenOrNull<TResult extends Object?>(TResult? Function( bool enabled, @JsonKey(name: 'synced_at')  String syncedAt, @JsonKey(name: 'branch_id')  String branchId, @JsonKey(name: 'outlet_id')  String outletId,  List<POSPromotionRule> promotions)?  $default,) {final _that = this;
switch (_that) {
case _POSPromotionSyncResponse() when $default != null:
return $default(_that.enabled,_that.syncedAt,_that.branchId,_that.outletId,_that.promotions);case _:
  return null;

}
}

}

/// @nodoc
@JsonSerializable()

class _POSPromotionSyncResponse implements POSPromotionSyncResponse {
  const _POSPromotionSyncResponse({this.enabled = false, @JsonKey(name: 'synced_at') this.syncedAt = '', @JsonKey(name: 'branch_id') this.branchId = '', @JsonKey(name: 'outlet_id') this.outletId = '',  List<POSPromotionRule> promotions = const <POSPromotionRule>[]}): _promotions = promotions;
  factory _POSPromotionSyncResponse.fromJson(Map<String, dynamic> json) => _$POSPromotionSyncResponseFromJson(json);

/// false while the promotions add-on is off: the list is empty and the device clears its
/// cache.
@override@JsonKey() final  bool enabled;
/// RFC3339
@override@JsonKey(name: 'synced_at') final  String syncedAt;
@override@JsonKey(name: 'branch_id') final  String branchId;
@override@JsonKey(name: 'outlet_id') final  String outletId;
 final  List<POSPromotionRule> _promotions;
@override@JsonKey() List<POSPromotionRule> get promotions {
  if (_promotions is EqualUnmodifiableListView) return _promotions;
  // ignore: implicit_dynamic_type
  return EqualUnmodifiableListView(_promotions);
}


/// Create a copy of POSPromotionSyncResponse
/// with the given fields replaced by the non-null parameter values.
@override @JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
_$POSPromotionSyncResponseCopyWith<_POSPromotionSyncResponse> get copyWith => __$POSPromotionSyncResponseCopyWithImpl<_POSPromotionSyncResponse>(this, _$identity);

@override
Map<String, dynamic> toJson() {
  return _$POSPromotionSyncResponseToJson(this, );
}

@override
bool operator ==(Object other) {
    return identical(this, other) || (other.runtimeType == runtimeType&&other is _POSPromotionSyncResponse&&(identical(other.enabled, enabled) || other.enabled == enabled)&&(identical(other.syncedAt, syncedAt) || other.syncedAt == syncedAt)&&(identical(other.branchId, branchId) || other.branchId == branchId)&&(identical(other.outletId, outletId) || other.outletId == outletId)&&const DeepCollectionEquality().equals(other.promotions, _promotions));
}

@JsonKey(includeFromJson: false, includeToJson: false)
@override
int get hashCode {
    return Object.hash(runtimeType,enabled,syncedAt,branchId,outletId,const DeepCollectionEquality().hash(_promotions));
}

@override
String toString() {
    return 'POSPromotionSyncResponse(enabled: $enabled, syncedAt: $syncedAt, branchId: $branchId, outletId: $outletId, promotions: $promotions)';
}


}

/// @nodoc
abstract mixin class _$POSPromotionSyncResponseCopyWith<$Res> implements $POSPromotionSyncResponseCopyWith<$Res> {
  factory _$POSPromotionSyncResponseCopyWith(_POSPromotionSyncResponse value, $Res Function(_POSPromotionSyncResponse) _then) = __$POSPromotionSyncResponseCopyWithImpl;
@override @useResult
$Res call({
 bool enabled,@JsonKey(name: 'synced_at') String syncedAt,@JsonKey(name: 'branch_id') String branchId,@JsonKey(name: 'outlet_id') String outletId, List<POSPromotionRule> promotions
});




}
/// @nodoc
class __$POSPromotionSyncResponseCopyWithImpl<$Res>
    implements _$POSPromotionSyncResponseCopyWith<$Res> {
  __$POSPromotionSyncResponseCopyWithImpl(this._self, this._then);

  final _POSPromotionSyncResponse _self;
  final $Res Function(_POSPromotionSyncResponse) _then;

/// Create a copy of POSPromotionSyncResponse
/// with the given fields replaced by the non-null parameter values.
@override @pragma('vm:prefer-inline') $Res call({Object? enabled = null,Object? syncedAt = null,Object? branchId = null,Object? outletId = null,Object? promotions = null,}) {
  return _then(_POSPromotionSyncResponse(
enabled: null == enabled ? _self.enabled : enabled // ignore: cast_nullable_to_non_nullable
as bool,syncedAt: null == syncedAt ? _self.syncedAt : syncedAt // ignore: cast_nullable_to_non_nullable
as String,branchId: null == branchId ? _self.branchId : branchId // ignore: cast_nullable_to_non_nullable
as String,outletId: null == outletId ? _self.outletId : outletId // ignore: cast_nullable_to_non_nullable
as String,promotions: null == promotions ? _self._promotions : promotions // ignore: cast_nullable_to_non_nullable
as List<POSPromotionRule>,
  ));
}


}


/// @nodoc
mixin _$POSPriceCandidate {

@JsonKey(name: 'category_id') String get categoryId;@JsonKey(name: 'adjustment_id') String get adjustmentId; String get number;/// YYYY-MM-DD; the device keeps rows effective on or before the sale's date.
@JsonKey(name: 'effective_date') String get effectiveDate;/// RFC3339Nano, UTC.
@JsonKey(name: 'created_at') String get createdAt;@JsonKey(name: 'product_id') String get productId;/// null is the base tier; m applies above m (wholesale).
@JsonKey(name: 'min_qty') num? get minQty; num? get price;@JsonKey(name: 'min_price') num? get minPrice;/// Canonical step formula on a discount row.
@JsonKey(name: 'discount_formula') String? get discountFormula;/// The sales channel the row is limited to; null or absent is every channel. Only sent to a
/// device that asks with `?sales_channels=1`; without it the rows of a channel are left out.
@JsonKey(name: 'sales_channel_id') String? get salesChannelId;/// The unit the row prices; null or absent is the product's own. Only sent to a device that
/// asks with `?units=1`.
@JsonKey(name: 'unit_id', includeIfNull: false) String? get unitId;
/// Create a copy of POSPriceCandidate
/// with the given fields replaced by the non-null parameter values.
@JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
$POSPriceCandidateCopyWith<POSPriceCandidate> get copyWith => _$POSPriceCandidateCopyWithImpl<POSPriceCandidate>(this as POSPriceCandidate, _$identity);

  /// Serializes this POSPriceCandidate to a JSON map.
  Map<String, dynamic> toJson();


@override
bool operator ==(Object other) {
  final _this = this as POSPriceCandidate;
  return identical(this, other) || (other.runtimeType == runtimeType&&other is POSPriceCandidate&&(identical(other.categoryId, _this.categoryId) || other.categoryId == _this.categoryId)&&(identical(other.adjustmentId, _this.adjustmentId) || other.adjustmentId == _this.adjustmentId)&&(identical(other.number, _this.number) || other.number == _this.number)&&(identical(other.effectiveDate, _this.effectiveDate) || other.effectiveDate == _this.effectiveDate)&&(identical(other.createdAt, _this.createdAt) || other.createdAt == _this.createdAt)&&(identical(other.productId, _this.productId) || other.productId == _this.productId)&&(identical(other.minQty, _this.minQty) || other.minQty == _this.minQty)&&(identical(other.price, _this.price) || other.price == _this.price)&&(identical(other.minPrice, _this.minPrice) || other.minPrice == _this.minPrice)&&(identical(other.discountFormula, _this.discountFormula) || other.discountFormula == _this.discountFormula)&&(identical(other.salesChannelId, _this.salesChannelId) || other.salesChannelId == _this.salesChannelId)&&(identical(other.unitId, _this.unitId) || other.unitId == _this.unitId));
}

@JsonKey(includeFromJson: false, includeToJson: false)
@override
int get hashCode {
  final _this = this as POSPriceCandidate;
  return Object.hash(runtimeType,_this.categoryId,_this.adjustmentId,_this.number,_this.effectiveDate,_this.createdAt,_this.productId,_this.minQty,_this.price,_this.minPrice,_this.discountFormula,_this.salesChannelId,_this.unitId);
}

@override
String toString() {
  final _this = this as POSPriceCandidate;
  return 'POSPriceCandidate(categoryId: ${_this.categoryId}, adjustmentId: ${_this.adjustmentId}, number: ${_this.number}, effectiveDate: ${_this.effectiveDate}, createdAt: ${_this.createdAt}, productId: ${_this.productId}, minQty: ${_this.minQty}, price: ${_this.price}, minPrice: ${_this.minPrice}, discountFormula: ${_this.discountFormula}, salesChannelId: ${_this.salesChannelId}, unitId: ${_this.unitId})';
}


}

/// @nodoc
abstract mixin class $POSPriceCandidateCopyWith<$Res>  {
  factory $POSPriceCandidateCopyWith(POSPriceCandidate value, $Res Function(POSPriceCandidate) _then) = _$POSPriceCandidateCopyWithImpl;
@useResult
$Res call({
@JsonKey(name: 'category_id') String categoryId,@JsonKey(name: 'adjustment_id') String adjustmentId, String number,@JsonKey(name: 'effective_date') String effectiveDate,@JsonKey(name: 'created_at') String createdAt,@JsonKey(name: 'product_id') String productId,@JsonKey(name: 'min_qty') num? minQty, num? price,@JsonKey(name: 'min_price') num? minPrice,@JsonKey(name: 'discount_formula') String? discountFormula,@JsonKey(name: 'sales_channel_id') String? salesChannelId,@JsonKey(name: 'unit_id', includeIfNull: false) String? unitId
});




}
/// @nodoc
class _$POSPriceCandidateCopyWithImpl<$Res>
    implements $POSPriceCandidateCopyWith<$Res> {
  _$POSPriceCandidateCopyWithImpl(this._self, this._then);

  final POSPriceCandidate _self;
  final $Res Function(POSPriceCandidate) _then;

/// Create a copy of POSPriceCandidate
/// with the given fields replaced by the non-null parameter values.
@pragma('vm:prefer-inline') @override $Res call({Object? categoryId = null,Object? adjustmentId = null,Object? number = null,Object? effectiveDate = null,Object? createdAt = null,Object? productId = null,Object? minQty = freezed,Object? price = freezed,Object? minPrice = freezed,Object? discountFormula = freezed,Object? salesChannelId = freezed,Object? unitId = freezed,}) {
  return _then(POSPriceCandidate(
categoryId: null == categoryId ? _self.categoryId : categoryId // ignore: cast_nullable_to_non_nullable
as String,adjustmentId: null == adjustmentId ? _self.adjustmentId : adjustmentId // ignore: cast_nullable_to_non_nullable
as String,number: null == number ? _self.number : number // ignore: cast_nullable_to_non_nullable
as String,effectiveDate: null == effectiveDate ? _self.effectiveDate : effectiveDate // ignore: cast_nullable_to_non_nullable
as String,createdAt: null == createdAt ? _self.createdAt : createdAt // ignore: cast_nullable_to_non_nullable
as String,productId: null == productId ? _self.productId : productId // ignore: cast_nullable_to_non_nullable
as String,minQty: freezed == minQty ? _self.minQty : minQty // ignore: cast_nullable_to_non_nullable
as num?,price: freezed == price ? _self.price : price // ignore: cast_nullable_to_non_nullable
as num?,minPrice: freezed == minPrice ? _self.minPrice : minPrice // ignore: cast_nullable_to_non_nullable
as num?,discountFormula: freezed == discountFormula ? _self.discountFormula : discountFormula // ignore: cast_nullable_to_non_nullable
as String?,salesChannelId: freezed == salesChannelId ? _self.salesChannelId : salesChannelId // ignore: cast_nullable_to_non_nullable
as String?,unitId: freezed == unitId ? _self.unitId : unitId // ignore: cast_nullable_to_non_nullable
as String?,
  ));
}

}


/// Adds pattern-matching-related methods to [POSPriceCandidate].
extension POSPriceCandidatePatterns on POSPriceCandidate {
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

@optionalTypeArgs TResult maybeMap<TResult extends Object?>(TResult Function( _POSPriceCandidate value)?  $default,{required TResult orElse(),}){
final _that = this;
switch (_that) {
case _POSPriceCandidate() when $default != null:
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

@optionalTypeArgs TResult map<TResult extends Object?>(TResult Function( _POSPriceCandidate value)  $default,){
final _that = this;
switch (_that) {
case _POSPriceCandidate():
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

@optionalTypeArgs TResult? mapOrNull<TResult extends Object?>(TResult? Function( _POSPriceCandidate value)?  $default,){
final _that = this;
switch (_that) {
case _POSPriceCandidate() when $default != null:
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

@optionalTypeArgs TResult maybeWhen<TResult extends Object?>(TResult Function(@JsonKey(name: 'category_id')  String categoryId, @JsonKey(name: 'adjustment_id')  String adjustmentId,  String number, @JsonKey(name: 'effective_date')  String effectiveDate, @JsonKey(name: 'created_at')  String createdAt, @JsonKey(name: 'product_id')  String productId, @JsonKey(name: 'min_qty')  num? minQty,  num? price, @JsonKey(name: 'min_price')  num? minPrice, @JsonKey(name: 'discount_formula')  String? discountFormula, @JsonKey(name: 'sales_channel_id')  String? salesChannelId, @JsonKey(name: 'unit_id', includeIfNull: false)  String? unitId)?  $default,{required TResult orElse(),}) {final _that = this;
switch (_that) {
case _POSPriceCandidate() when $default != null:
return $default(_that.categoryId,_that.adjustmentId,_that.number,_that.effectiveDate,_that.createdAt,_that.productId,_that.minQty,_that.price,_that.minPrice,_that.discountFormula,_that.salesChannelId,_that.unitId);case _:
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

@optionalTypeArgs TResult when<TResult extends Object?>(TResult Function(@JsonKey(name: 'category_id')  String categoryId, @JsonKey(name: 'adjustment_id')  String adjustmentId,  String number, @JsonKey(name: 'effective_date')  String effectiveDate, @JsonKey(name: 'created_at')  String createdAt, @JsonKey(name: 'product_id')  String productId, @JsonKey(name: 'min_qty')  num? minQty,  num? price, @JsonKey(name: 'min_price')  num? minPrice, @JsonKey(name: 'discount_formula')  String? discountFormula, @JsonKey(name: 'sales_channel_id')  String? salesChannelId, @JsonKey(name: 'unit_id', includeIfNull: false)  String? unitId)  $default,) {final _that = this;
switch (_that) {
case _POSPriceCandidate():
return $default(_that.categoryId,_that.adjustmentId,_that.number,_that.effectiveDate,_that.createdAt,_that.productId,_that.minQty,_that.price,_that.minPrice,_that.discountFormula,_that.salesChannelId,_that.unitId);case _:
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

@optionalTypeArgs TResult? whenOrNull<TResult extends Object?>(TResult? Function(@JsonKey(name: 'category_id')  String categoryId, @JsonKey(name: 'adjustment_id')  String adjustmentId,  String number, @JsonKey(name: 'effective_date')  String effectiveDate, @JsonKey(name: 'created_at')  String createdAt, @JsonKey(name: 'product_id')  String productId, @JsonKey(name: 'min_qty')  num? minQty,  num? price, @JsonKey(name: 'min_price')  num? minPrice, @JsonKey(name: 'discount_formula')  String? discountFormula, @JsonKey(name: 'sales_channel_id')  String? salesChannelId, @JsonKey(name: 'unit_id', includeIfNull: false)  String? unitId)?  $default,) {final _that = this;
switch (_that) {
case _POSPriceCandidate() when $default != null:
return $default(_that.categoryId,_that.adjustmentId,_that.number,_that.effectiveDate,_that.createdAt,_that.productId,_that.minQty,_that.price,_that.minPrice,_that.discountFormula,_that.salesChannelId,_that.unitId);case _:
  return null;

}
}

}

/// @nodoc
@JsonSerializable()

class _POSPriceCandidate implements POSPriceCandidate {
  const _POSPriceCandidate({@JsonKey(name: 'category_id') this.categoryId = '', @JsonKey(name: 'adjustment_id') this.adjustmentId = '', this.number = '', @JsonKey(name: 'effective_date') this.effectiveDate = '', @JsonKey(name: 'created_at') this.createdAt = '', @JsonKey(name: 'product_id') this.productId = '', @JsonKey(name: 'min_qty') this.minQty, this.price, @JsonKey(name: 'min_price') this.minPrice, @JsonKey(name: 'discount_formula') this.discountFormula, @JsonKey(name: 'sales_channel_id') this.salesChannelId, @JsonKey(name: 'unit_id', includeIfNull: false) this.unitId});
  factory _POSPriceCandidate.fromJson(Map<String, dynamic> json) => _$POSPriceCandidateFromJson(json);

@override@JsonKey(name: 'category_id') final  String categoryId;
@override@JsonKey(name: 'adjustment_id') final  String adjustmentId;
@override@JsonKey() final  String number;
/// YYYY-MM-DD; the device keeps rows effective on or before the sale's date.
@override@JsonKey(name: 'effective_date') final  String effectiveDate;
/// RFC3339Nano, UTC.
@override@JsonKey(name: 'created_at') final  String createdAt;
@override@JsonKey(name: 'product_id') final  String productId;
/// null is the base tier; m applies above m (wholesale).
@override@JsonKey(name: 'min_qty') final  num? minQty;
@override final  num? price;
@override@JsonKey(name: 'min_price') final  num? minPrice;
/// Canonical step formula on a discount row.
@override@JsonKey(name: 'discount_formula') final  String? discountFormula;
/// The sales channel the row is limited to; null or absent is every channel. Only sent to a
/// device that asks with `?sales_channels=1`; without it the rows of a channel are left out.
@override@JsonKey(name: 'sales_channel_id') final  String? salesChannelId;
/// The unit the row prices; null or absent is the product's own. Only sent to a device that
/// asks with `?units=1`.
@override@JsonKey(name: 'unit_id', includeIfNull: false) final  String? unitId;

/// Create a copy of POSPriceCandidate
/// with the given fields replaced by the non-null parameter values.
@override @JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
_$POSPriceCandidateCopyWith<_POSPriceCandidate> get copyWith => __$POSPriceCandidateCopyWithImpl<_POSPriceCandidate>(this, _$identity);

@override
Map<String, dynamic> toJson() {
  return _$POSPriceCandidateToJson(this, );
}

@override
bool operator ==(Object other) {
    return identical(this, other) || (other.runtimeType == runtimeType&&other is _POSPriceCandidate&&(identical(other.categoryId, categoryId) || other.categoryId == categoryId)&&(identical(other.adjustmentId, adjustmentId) || other.adjustmentId == adjustmentId)&&(identical(other.number, number) || other.number == number)&&(identical(other.effectiveDate, effectiveDate) || other.effectiveDate == effectiveDate)&&(identical(other.createdAt, createdAt) || other.createdAt == createdAt)&&(identical(other.productId, productId) || other.productId == productId)&&(identical(other.minQty, minQty) || other.minQty == minQty)&&(identical(other.price, price) || other.price == price)&&(identical(other.minPrice, minPrice) || other.minPrice == minPrice)&&(identical(other.discountFormula, discountFormula) || other.discountFormula == discountFormula)&&(identical(other.salesChannelId, salesChannelId) || other.salesChannelId == salesChannelId)&&(identical(other.unitId, unitId) || other.unitId == unitId));
}

@JsonKey(includeFromJson: false, includeToJson: false)
@override
int get hashCode {
    return Object.hash(runtimeType,categoryId,adjustmentId,number,effectiveDate,createdAt,productId,minQty,price,minPrice,discountFormula,salesChannelId,unitId);
}

@override
String toString() {
    return 'POSPriceCandidate(categoryId: $categoryId, adjustmentId: $adjustmentId, number: $number, effectiveDate: $effectiveDate, createdAt: $createdAt, productId: $productId, minQty: $minQty, price: $price, minPrice: $minPrice, discountFormula: $discountFormula, salesChannelId: $salesChannelId, unitId: $unitId)';
}


}

/// @nodoc
abstract mixin class _$POSPriceCandidateCopyWith<$Res> implements $POSPriceCandidateCopyWith<$Res> {
  factory _$POSPriceCandidateCopyWith(_POSPriceCandidate value, $Res Function(_POSPriceCandidate) _then) = __$POSPriceCandidateCopyWithImpl;
@override @useResult
$Res call({
@JsonKey(name: 'category_id') String categoryId,@JsonKey(name: 'adjustment_id') String adjustmentId, String number,@JsonKey(name: 'effective_date') String effectiveDate,@JsonKey(name: 'created_at') String createdAt,@JsonKey(name: 'product_id') String productId,@JsonKey(name: 'min_qty') num? minQty, num? price,@JsonKey(name: 'min_price') num? minPrice,@JsonKey(name: 'discount_formula') String? discountFormula,@JsonKey(name: 'sales_channel_id') String? salesChannelId,@JsonKey(name: 'unit_id', includeIfNull: false) String? unitId
});




}
/// @nodoc
class __$POSPriceCandidateCopyWithImpl<$Res>
    implements _$POSPriceCandidateCopyWith<$Res> {
  __$POSPriceCandidateCopyWithImpl(this._self, this._then);

  final _POSPriceCandidate _self;
  final $Res Function(_POSPriceCandidate) _then;

/// Create a copy of POSPriceCandidate
/// with the given fields replaced by the non-null parameter values.
@override @pragma('vm:prefer-inline') $Res call({Object? categoryId = null,Object? adjustmentId = null,Object? number = null,Object? effectiveDate = null,Object? createdAt = null,Object? productId = null,Object? minQty = freezed,Object? price = freezed,Object? minPrice = freezed,Object? discountFormula = freezed,Object? salesChannelId = freezed,Object? unitId = freezed,}) {
  return _then(_POSPriceCandidate(
categoryId: null == categoryId ? _self.categoryId : categoryId // ignore: cast_nullable_to_non_nullable
as String,adjustmentId: null == adjustmentId ? _self.adjustmentId : adjustmentId // ignore: cast_nullable_to_non_nullable
as String,number: null == number ? _self.number : number // ignore: cast_nullable_to_non_nullable
as String,effectiveDate: null == effectiveDate ? _self.effectiveDate : effectiveDate // ignore: cast_nullable_to_non_nullable
as String,createdAt: null == createdAt ? _self.createdAt : createdAt // ignore: cast_nullable_to_non_nullable
as String,productId: null == productId ? _self.productId : productId // ignore: cast_nullable_to_non_nullable
as String,minQty: freezed == minQty ? _self.minQty : minQty // ignore: cast_nullable_to_non_nullable
as num?,price: freezed == price ? _self.price : price // ignore: cast_nullable_to_non_nullable
as num?,minPrice: freezed == minPrice ? _self.minPrice : minPrice // ignore: cast_nullable_to_non_nullable
as num?,discountFormula: freezed == discountFormula ? _self.discountFormula : discountFormula // ignore: cast_nullable_to_non_nullable
as String?,salesChannelId: freezed == salesChannelId ? _self.salesChannelId : salesChannelId // ignore: cast_nullable_to_non_nullable
as String?,unitId: freezed == unitId ? _self.unitId : unitId // ignore: cast_nullable_to_non_nullable
as String?,
  ));
}


}


/// @nodoc
mixin _$POSSalesCategoryItem {

 String get id; String get name;
/// Create a copy of POSSalesCategoryItem
/// with the given fields replaced by the non-null parameter values.
@JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
$POSSalesCategoryItemCopyWith<POSSalesCategoryItem> get copyWith => _$POSSalesCategoryItemCopyWithImpl<POSSalesCategoryItem>(this as POSSalesCategoryItem, _$identity);

  /// Serializes this POSSalesCategoryItem to a JSON map.
  Map<String, dynamic> toJson();


@override
bool operator ==(Object other) {
  final _this = this as POSSalesCategoryItem;
  return identical(this, other) || (other.runtimeType == runtimeType&&other is POSSalesCategoryItem&&(identical(other.id, _this.id) || other.id == _this.id)&&(identical(other.name, _this.name) || other.name == _this.name));
}

@JsonKey(includeFromJson: false, includeToJson: false)
@override
int get hashCode {
  final _this = this as POSSalesCategoryItem;
  return Object.hash(runtimeType,_this.id,_this.name);
}

@override
String toString() {
  final _this = this as POSSalesCategoryItem;
  return 'POSSalesCategoryItem(id: ${_this.id}, name: ${_this.name})';
}


}

/// @nodoc
abstract mixin class $POSSalesCategoryItemCopyWith<$Res>  {
  factory $POSSalesCategoryItemCopyWith(POSSalesCategoryItem value, $Res Function(POSSalesCategoryItem) _then) = _$POSSalesCategoryItemCopyWithImpl;
@useResult
$Res call({
 String id, String name
});




}
/// @nodoc
class _$POSSalesCategoryItemCopyWithImpl<$Res>
    implements $POSSalesCategoryItemCopyWith<$Res> {
  _$POSSalesCategoryItemCopyWithImpl(this._self, this._then);

  final POSSalesCategoryItem _self;
  final $Res Function(POSSalesCategoryItem) _then;

/// Create a copy of POSSalesCategoryItem
/// with the given fields replaced by the non-null parameter values.
@pragma('vm:prefer-inline') @override $Res call({Object? id = null,Object? name = null,}) {
  return _then(POSSalesCategoryItem(
id: null == id ? _self.id : id // ignore: cast_nullable_to_non_nullable
as String,name: null == name ? _self.name : name // ignore: cast_nullable_to_non_nullable
as String,
  ));
}

}


/// Adds pattern-matching-related methods to [POSSalesCategoryItem].
extension POSSalesCategoryItemPatterns on POSSalesCategoryItem {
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

@optionalTypeArgs TResult maybeMap<TResult extends Object?>(TResult Function( _POSSalesCategoryItem value)?  $default,{required TResult orElse(),}){
final _that = this;
switch (_that) {
case _POSSalesCategoryItem() when $default != null:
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

@optionalTypeArgs TResult map<TResult extends Object?>(TResult Function( _POSSalesCategoryItem value)  $default,){
final _that = this;
switch (_that) {
case _POSSalesCategoryItem():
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

@optionalTypeArgs TResult? mapOrNull<TResult extends Object?>(TResult? Function( _POSSalesCategoryItem value)?  $default,){
final _that = this;
switch (_that) {
case _POSSalesCategoryItem() when $default != null:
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
case _POSSalesCategoryItem() when $default != null:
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
case _POSSalesCategoryItem():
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
case _POSSalesCategoryItem() when $default != null:
return $default(_that.id,_that.name);case _:
  return null;

}
}

}

/// @nodoc
@JsonSerializable()

class _POSSalesCategoryItem implements POSSalesCategoryItem {
  const _POSSalesCategoryItem({required this.id, this.name = ''});
  factory _POSSalesCategoryItem.fromJson(Map<String, dynamic> json) => _$POSSalesCategoryItemFromJson(json);

@override final  String id;
@override@JsonKey() final  String name;

/// Create a copy of POSSalesCategoryItem
/// with the given fields replaced by the non-null parameter values.
@override @JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
_$POSSalesCategoryItemCopyWith<_POSSalesCategoryItem> get copyWith => __$POSSalesCategoryItemCopyWithImpl<_POSSalesCategoryItem>(this, _$identity);

@override
Map<String, dynamic> toJson() {
  return _$POSSalesCategoryItemToJson(this, );
}

@override
bool operator ==(Object other) {
    return identical(this, other) || (other.runtimeType == runtimeType&&other is _POSSalesCategoryItem&&(identical(other.id, id) || other.id == id)&&(identical(other.name, name) || other.name == name));
}

@JsonKey(includeFromJson: false, includeToJson: false)
@override
int get hashCode {
    return Object.hash(runtimeType,id,name);
}

@override
String toString() {
    return 'POSSalesCategoryItem(id: $id, name: $name)';
}


}

/// @nodoc
abstract mixin class _$POSSalesCategoryItemCopyWith<$Res> implements $POSSalesCategoryItemCopyWith<$Res> {
  factory _$POSSalesCategoryItemCopyWith(_POSSalesCategoryItem value, $Res Function(_POSSalesCategoryItem) _then) = __$POSSalesCategoryItemCopyWithImpl;
@override @useResult
$Res call({
 String id, String name
});




}
/// @nodoc
class __$POSSalesCategoryItemCopyWithImpl<$Res>
    implements _$POSSalesCategoryItemCopyWith<$Res> {
  __$POSSalesCategoryItemCopyWithImpl(this._self, this._then);

  final _POSSalesCategoryItem _self;
  final $Res Function(_POSSalesCategoryItem) _then;

/// Create a copy of POSSalesCategoryItem
/// with the given fields replaced by the non-null parameter values.
@override @pragma('vm:prefer-inline') $Res call({Object? id = null,Object? name = null,}) {
  return _then(_POSSalesCategoryItem(
id: null == id ? _self.id : id // ignore: cast_nullable_to_non_nullable
as String,name: null == name ? _self.name : name // ignore: cast_nullable_to_non_nullable
as String,
  ));
}


}


/// @nodoc
mixin _$POSSalesChannelItem {

 String get id; String get name;@JsonKey(name: 'is_system') bool get isSystem;
/// Create a copy of POSSalesChannelItem
/// with the given fields replaced by the non-null parameter values.
@JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
$POSSalesChannelItemCopyWith<POSSalesChannelItem> get copyWith => _$POSSalesChannelItemCopyWithImpl<POSSalesChannelItem>(this as POSSalesChannelItem, _$identity);

  /// Serializes this POSSalesChannelItem to a JSON map.
  Map<String, dynamic> toJson();


@override
bool operator ==(Object other) {
  final _this = this as POSSalesChannelItem;
  return identical(this, other) || (other.runtimeType == runtimeType&&other is POSSalesChannelItem&&(identical(other.id, _this.id) || other.id == _this.id)&&(identical(other.name, _this.name) || other.name == _this.name)&&(identical(other.isSystem, _this.isSystem) || other.isSystem == _this.isSystem));
}

@JsonKey(includeFromJson: false, includeToJson: false)
@override
int get hashCode {
  final _this = this as POSSalesChannelItem;
  return Object.hash(runtimeType,_this.id,_this.name,_this.isSystem);
}

@override
String toString() {
  final _this = this as POSSalesChannelItem;
  return 'POSSalesChannelItem(id: ${_this.id}, name: ${_this.name}, isSystem: ${_this.isSystem})';
}


}

/// @nodoc
abstract mixin class $POSSalesChannelItemCopyWith<$Res>  {
  factory $POSSalesChannelItemCopyWith(POSSalesChannelItem value, $Res Function(POSSalesChannelItem) _then) = _$POSSalesChannelItemCopyWithImpl;
@useResult
$Res call({
 String id, String name,@JsonKey(name: 'is_system') bool isSystem
});




}
/// @nodoc
class _$POSSalesChannelItemCopyWithImpl<$Res>
    implements $POSSalesChannelItemCopyWith<$Res> {
  _$POSSalesChannelItemCopyWithImpl(this._self, this._then);

  final POSSalesChannelItem _self;
  final $Res Function(POSSalesChannelItem) _then;

/// Create a copy of POSSalesChannelItem
/// with the given fields replaced by the non-null parameter values.
@pragma('vm:prefer-inline') @override $Res call({Object? id = null,Object? name = null,Object? isSystem = null,}) {
  return _then(POSSalesChannelItem(
id: null == id ? _self.id : id // ignore: cast_nullable_to_non_nullable
as String,name: null == name ? _self.name : name // ignore: cast_nullable_to_non_nullable
as String,isSystem: null == isSystem ? _self.isSystem : isSystem // ignore: cast_nullable_to_non_nullable
as bool,
  ));
}

}


/// Adds pattern-matching-related methods to [POSSalesChannelItem].
extension POSSalesChannelItemPatterns on POSSalesChannelItem {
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

@optionalTypeArgs TResult maybeMap<TResult extends Object?>(TResult Function( _POSSalesChannelItem value)?  $default,{required TResult orElse(),}){
final _that = this;
switch (_that) {
case _POSSalesChannelItem() when $default != null:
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

@optionalTypeArgs TResult map<TResult extends Object?>(TResult Function( _POSSalesChannelItem value)  $default,){
final _that = this;
switch (_that) {
case _POSSalesChannelItem():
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

@optionalTypeArgs TResult? mapOrNull<TResult extends Object?>(TResult? Function( _POSSalesChannelItem value)?  $default,){
final _that = this;
switch (_that) {
case _POSSalesChannelItem() when $default != null:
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

@optionalTypeArgs TResult maybeWhen<TResult extends Object?>(TResult Function( String id,  String name, @JsonKey(name: 'is_system')  bool isSystem)?  $default,{required TResult orElse(),}) {final _that = this;
switch (_that) {
case _POSSalesChannelItem() when $default != null:
return $default(_that.id,_that.name,_that.isSystem);case _:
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

@optionalTypeArgs TResult when<TResult extends Object?>(TResult Function( String id,  String name, @JsonKey(name: 'is_system')  bool isSystem)  $default,) {final _that = this;
switch (_that) {
case _POSSalesChannelItem():
return $default(_that.id,_that.name,_that.isSystem);case _:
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

@optionalTypeArgs TResult? whenOrNull<TResult extends Object?>(TResult? Function( String id,  String name, @JsonKey(name: 'is_system')  bool isSystem)?  $default,) {final _that = this;
switch (_that) {
case _POSSalesChannelItem() when $default != null:
return $default(_that.id,_that.name,_that.isSystem);case _:
  return null;

}
}

}

/// @nodoc
@JsonSerializable()

class _POSSalesChannelItem implements POSSalesChannelItem {
  const _POSSalesChannelItem({required this.id, this.name = '', @JsonKey(name: 'is_system') this.isSystem = false});
  factory _POSSalesChannelItem.fromJson(Map<String, dynamic> json) => _$POSSalesChannelItemFromJson(json);

@override final  String id;
@override@JsonKey() final  String name;
@override@JsonKey(name: 'is_system') final  bool isSystem;

/// Create a copy of POSSalesChannelItem
/// with the given fields replaced by the non-null parameter values.
@override @JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
_$POSSalesChannelItemCopyWith<_POSSalesChannelItem> get copyWith => __$POSSalesChannelItemCopyWithImpl<_POSSalesChannelItem>(this, _$identity);

@override
Map<String, dynamic> toJson() {
  return _$POSSalesChannelItemToJson(this, );
}

@override
bool operator ==(Object other) {
    return identical(this, other) || (other.runtimeType == runtimeType&&other is _POSSalesChannelItem&&(identical(other.id, id) || other.id == id)&&(identical(other.name, name) || other.name == name)&&(identical(other.isSystem, isSystem) || other.isSystem == isSystem));
}

@JsonKey(includeFromJson: false, includeToJson: false)
@override
int get hashCode {
    return Object.hash(runtimeType,id,name,isSystem);
}

@override
String toString() {
    return 'POSSalesChannelItem(id: $id, name: $name, isSystem: $isSystem)';
}


}

/// @nodoc
abstract mixin class _$POSSalesChannelItemCopyWith<$Res> implements $POSSalesChannelItemCopyWith<$Res> {
  factory _$POSSalesChannelItemCopyWith(_POSSalesChannelItem value, $Res Function(_POSSalesChannelItem) _then) = __$POSSalesChannelItemCopyWithImpl;
@override @useResult
$Res call({
 String id, String name,@JsonKey(name: 'is_system') bool isSystem
});




}
/// @nodoc
class __$POSSalesChannelItemCopyWithImpl<$Res>
    implements _$POSSalesChannelItemCopyWith<$Res> {
  __$POSSalesChannelItemCopyWithImpl(this._self, this._then);

  final _POSSalesChannelItem _self;
  final $Res Function(_POSSalesChannelItem) _then;

/// Create a copy of POSSalesChannelItem
/// with the given fields replaced by the non-null parameter values.
@override @pragma('vm:prefer-inline') $Res call({Object? id = null,Object? name = null,Object? isSystem = null,}) {
  return _then(_POSSalesChannelItem(
id: null == id ? _self.id : id // ignore: cast_nullable_to_non_nullable
as String,name: null == name ? _self.name : name // ignore: cast_nullable_to_non_nullable
as String,isSystem: null == isSystem ? _self.isSystem : isSystem // ignore: cast_nullable_to_non_nullable
as bool,
  ));
}


}


/// @nodoc
mixin _$POSPriceAdjustmentSyncResponse {

/// false while the customer pricing add-on is off: every list is empty.
 bool get enabled;@JsonKey(name: 'synced_at') String get syncedAt;@JsonKey(name: 'branch_id') String get branchId;/// The company's "Umum" sales category: a customer without a category, or no customer.
@JsonKey(name: 'general_category_id') String get generalCategoryId;@JsonKey(name: 'sales_categories') List<POSSalesCategoryItem> get salesCategories;@JsonKey(name: 'price_rows') List<POSPriceCandidate> get priceRows;@JsonKey(name: 'discount_rows') List<POSPriceCandidate> get discountRows;/// The company's live sales channels; only with `?sales_channels=1`.
@JsonKey(name: 'sales_channels') List<POSSalesChannelItem> get salesChannels;/// The outlet's default channel, else the id of Langsung; only with `?sales_channels=1`.
@JsonKey(name: 'default_sales_channel_id') String get defaultSalesChannelId;
/// Create a copy of POSPriceAdjustmentSyncResponse
/// with the given fields replaced by the non-null parameter values.
@JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
$POSPriceAdjustmentSyncResponseCopyWith<POSPriceAdjustmentSyncResponse> get copyWith => _$POSPriceAdjustmentSyncResponseCopyWithImpl<POSPriceAdjustmentSyncResponse>(this as POSPriceAdjustmentSyncResponse, _$identity);

  /// Serializes this POSPriceAdjustmentSyncResponse to a JSON map.
  Map<String, dynamic> toJson();


@override
bool operator ==(Object other) {
  final _this = this as POSPriceAdjustmentSyncResponse;
  return identical(this, other) || (other.runtimeType == runtimeType&&other is POSPriceAdjustmentSyncResponse&&(identical(other.enabled, _this.enabled) || other.enabled == _this.enabled)&&(identical(other.syncedAt, _this.syncedAt) || other.syncedAt == _this.syncedAt)&&(identical(other.branchId, _this.branchId) || other.branchId == _this.branchId)&&(identical(other.generalCategoryId, _this.generalCategoryId) || other.generalCategoryId == _this.generalCategoryId)&&const DeepCollectionEquality().equals(other.salesCategories, _this.salesCategories)&&const DeepCollectionEquality().equals(other.priceRows, _this.priceRows)&&const DeepCollectionEquality().equals(other.discountRows, _this.discountRows)&&const DeepCollectionEquality().equals(other.salesChannels, _this.salesChannels)&&(identical(other.defaultSalesChannelId, _this.defaultSalesChannelId) || other.defaultSalesChannelId == _this.defaultSalesChannelId));
}

@JsonKey(includeFromJson: false, includeToJson: false)
@override
int get hashCode {
  final _this = this as POSPriceAdjustmentSyncResponse;
  return Object.hash(runtimeType,_this.enabled,_this.syncedAt,_this.branchId,_this.generalCategoryId,const DeepCollectionEquality().hash(_this.salesCategories),const DeepCollectionEquality().hash(_this.priceRows),const DeepCollectionEquality().hash(_this.discountRows),const DeepCollectionEquality().hash(_this.salesChannels),_this.defaultSalesChannelId);
}

@override
String toString() {
  final _this = this as POSPriceAdjustmentSyncResponse;
  return 'POSPriceAdjustmentSyncResponse(enabled: ${_this.enabled}, syncedAt: ${_this.syncedAt}, branchId: ${_this.branchId}, generalCategoryId: ${_this.generalCategoryId}, salesCategories: ${_this.salesCategories}, priceRows: ${_this.priceRows}, discountRows: ${_this.discountRows}, salesChannels: ${_this.salesChannels}, defaultSalesChannelId: ${_this.defaultSalesChannelId})';
}


}

/// @nodoc
abstract mixin class $POSPriceAdjustmentSyncResponseCopyWith<$Res>  {
  factory $POSPriceAdjustmentSyncResponseCopyWith(POSPriceAdjustmentSyncResponse value, $Res Function(POSPriceAdjustmentSyncResponse) _then) = _$POSPriceAdjustmentSyncResponseCopyWithImpl;
@useResult
$Res call({
 bool enabled,@JsonKey(name: 'synced_at') String syncedAt,@JsonKey(name: 'branch_id') String branchId,@JsonKey(name: 'general_category_id') String generalCategoryId,@JsonKey(name: 'sales_categories') List<POSSalesCategoryItem> salesCategories,@JsonKey(name: 'price_rows') List<POSPriceCandidate> priceRows,@JsonKey(name: 'discount_rows') List<POSPriceCandidate> discountRows,@JsonKey(name: 'sales_channels') List<POSSalesChannelItem> salesChannels,@JsonKey(name: 'default_sales_channel_id') String defaultSalesChannelId
});




}
/// @nodoc
class _$POSPriceAdjustmentSyncResponseCopyWithImpl<$Res>
    implements $POSPriceAdjustmentSyncResponseCopyWith<$Res> {
  _$POSPriceAdjustmentSyncResponseCopyWithImpl(this._self, this._then);

  final POSPriceAdjustmentSyncResponse _self;
  final $Res Function(POSPriceAdjustmentSyncResponse) _then;

/// Create a copy of POSPriceAdjustmentSyncResponse
/// with the given fields replaced by the non-null parameter values.
@pragma('vm:prefer-inline') @override $Res call({Object? enabled = null,Object? syncedAt = null,Object? branchId = null,Object? generalCategoryId = null,Object? salesCategories = null,Object? priceRows = null,Object? discountRows = null,Object? salesChannels = null,Object? defaultSalesChannelId = null,}) {
  return _then(POSPriceAdjustmentSyncResponse(
enabled: null == enabled ? _self.enabled : enabled // ignore: cast_nullable_to_non_nullable
as bool,syncedAt: null == syncedAt ? _self.syncedAt : syncedAt // ignore: cast_nullable_to_non_nullable
as String,branchId: null == branchId ? _self.branchId : branchId // ignore: cast_nullable_to_non_nullable
as String,generalCategoryId: null == generalCategoryId ? _self.generalCategoryId : generalCategoryId // ignore: cast_nullable_to_non_nullable
as String,salesCategories: null == salesCategories ? _self.salesCategories : salesCategories // ignore: cast_nullable_to_non_nullable
as List<POSSalesCategoryItem>,priceRows: null == priceRows ? _self.priceRows : priceRows // ignore: cast_nullable_to_non_nullable
as List<POSPriceCandidate>,discountRows: null == discountRows ? _self.discountRows : discountRows // ignore: cast_nullable_to_non_nullable
as List<POSPriceCandidate>,salesChannels: null == salesChannels ? _self.salesChannels : salesChannels // ignore: cast_nullable_to_non_nullable
as List<POSSalesChannelItem>,defaultSalesChannelId: null == defaultSalesChannelId ? _self.defaultSalesChannelId : defaultSalesChannelId // ignore: cast_nullable_to_non_nullable
as String,
  ));
}

}


/// Adds pattern-matching-related methods to [POSPriceAdjustmentSyncResponse].
extension POSPriceAdjustmentSyncResponsePatterns on POSPriceAdjustmentSyncResponse {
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

@optionalTypeArgs TResult maybeMap<TResult extends Object?>(TResult Function( _POSPriceAdjustmentSyncResponse value)?  $default,{required TResult orElse(),}){
final _that = this;
switch (_that) {
case _POSPriceAdjustmentSyncResponse() when $default != null:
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

@optionalTypeArgs TResult map<TResult extends Object?>(TResult Function( _POSPriceAdjustmentSyncResponse value)  $default,){
final _that = this;
switch (_that) {
case _POSPriceAdjustmentSyncResponse():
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

@optionalTypeArgs TResult? mapOrNull<TResult extends Object?>(TResult? Function( _POSPriceAdjustmentSyncResponse value)?  $default,){
final _that = this;
switch (_that) {
case _POSPriceAdjustmentSyncResponse() when $default != null:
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

@optionalTypeArgs TResult maybeWhen<TResult extends Object?>(TResult Function( bool enabled, @JsonKey(name: 'synced_at')  String syncedAt, @JsonKey(name: 'branch_id')  String branchId, @JsonKey(name: 'general_category_id')  String generalCategoryId, @JsonKey(name: 'sales_categories')  List<POSSalesCategoryItem> salesCategories, @JsonKey(name: 'price_rows')  List<POSPriceCandidate> priceRows, @JsonKey(name: 'discount_rows')  List<POSPriceCandidate> discountRows, @JsonKey(name: 'sales_channels')  List<POSSalesChannelItem> salesChannels, @JsonKey(name: 'default_sales_channel_id')  String defaultSalesChannelId)?  $default,{required TResult orElse(),}) {final _that = this;
switch (_that) {
case _POSPriceAdjustmentSyncResponse() when $default != null:
return $default(_that.enabled,_that.syncedAt,_that.branchId,_that.generalCategoryId,_that.salesCategories,_that.priceRows,_that.discountRows,_that.salesChannels,_that.defaultSalesChannelId);case _:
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

@optionalTypeArgs TResult when<TResult extends Object?>(TResult Function( bool enabled, @JsonKey(name: 'synced_at')  String syncedAt, @JsonKey(name: 'branch_id')  String branchId, @JsonKey(name: 'general_category_id')  String generalCategoryId, @JsonKey(name: 'sales_categories')  List<POSSalesCategoryItem> salesCategories, @JsonKey(name: 'price_rows')  List<POSPriceCandidate> priceRows, @JsonKey(name: 'discount_rows')  List<POSPriceCandidate> discountRows, @JsonKey(name: 'sales_channels')  List<POSSalesChannelItem> salesChannels, @JsonKey(name: 'default_sales_channel_id')  String defaultSalesChannelId)  $default,) {final _that = this;
switch (_that) {
case _POSPriceAdjustmentSyncResponse():
return $default(_that.enabled,_that.syncedAt,_that.branchId,_that.generalCategoryId,_that.salesCategories,_that.priceRows,_that.discountRows,_that.salesChannels,_that.defaultSalesChannelId);case _:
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

@optionalTypeArgs TResult? whenOrNull<TResult extends Object?>(TResult? Function( bool enabled, @JsonKey(name: 'synced_at')  String syncedAt, @JsonKey(name: 'branch_id')  String branchId, @JsonKey(name: 'general_category_id')  String generalCategoryId, @JsonKey(name: 'sales_categories')  List<POSSalesCategoryItem> salesCategories, @JsonKey(name: 'price_rows')  List<POSPriceCandidate> priceRows, @JsonKey(name: 'discount_rows')  List<POSPriceCandidate> discountRows, @JsonKey(name: 'sales_channels')  List<POSSalesChannelItem> salesChannels, @JsonKey(name: 'default_sales_channel_id')  String defaultSalesChannelId)?  $default,) {final _that = this;
switch (_that) {
case _POSPriceAdjustmentSyncResponse() when $default != null:
return $default(_that.enabled,_that.syncedAt,_that.branchId,_that.generalCategoryId,_that.salesCategories,_that.priceRows,_that.discountRows,_that.salesChannels,_that.defaultSalesChannelId);case _:
  return null;

}
}

}

/// @nodoc
@JsonSerializable()

class _POSPriceAdjustmentSyncResponse implements POSPriceAdjustmentSyncResponse {
  const _POSPriceAdjustmentSyncResponse({this.enabled = false, @JsonKey(name: 'synced_at') this.syncedAt = '', @JsonKey(name: 'branch_id') this.branchId = '', @JsonKey(name: 'general_category_id') this.generalCategoryId = '', @JsonKey(name: 'sales_categories')  List<POSSalesCategoryItem> salesCategories = const <POSSalesCategoryItem>[], @JsonKey(name: 'price_rows')  List<POSPriceCandidate> priceRows = const <POSPriceCandidate>[], @JsonKey(name: 'discount_rows')  List<POSPriceCandidate> discountRows = const <POSPriceCandidate>[], @JsonKey(name: 'sales_channels')  List<POSSalesChannelItem> salesChannels = const <POSSalesChannelItem>[], @JsonKey(name: 'default_sales_channel_id') this.defaultSalesChannelId = ''}): _salesCategories = salesCategories,_priceRows = priceRows,_discountRows = discountRows,_salesChannels = salesChannels;
  factory _POSPriceAdjustmentSyncResponse.fromJson(Map<String, dynamic> json) => _$POSPriceAdjustmentSyncResponseFromJson(json);

/// false while the customer pricing add-on is off: every list is empty.
@override@JsonKey() final  bool enabled;
@override@JsonKey(name: 'synced_at') final  String syncedAt;
@override@JsonKey(name: 'branch_id') final  String branchId;
/// The company's "Umum" sales category: a customer without a category, or no customer.
@override@JsonKey(name: 'general_category_id') final  String generalCategoryId;
 final  List<POSSalesCategoryItem> _salesCategories;
@override@JsonKey(name: 'sales_categories') List<POSSalesCategoryItem> get salesCategories {
  if (_salesCategories is EqualUnmodifiableListView) return _salesCategories;
  // ignore: implicit_dynamic_type
  return EqualUnmodifiableListView(_salesCategories);
}

 final  List<POSPriceCandidate> _priceRows;
@override@JsonKey(name: 'price_rows') List<POSPriceCandidate> get priceRows {
  if (_priceRows is EqualUnmodifiableListView) return _priceRows;
  // ignore: implicit_dynamic_type
  return EqualUnmodifiableListView(_priceRows);
}

 final  List<POSPriceCandidate> _discountRows;
@override@JsonKey(name: 'discount_rows') List<POSPriceCandidate> get discountRows {
  if (_discountRows is EqualUnmodifiableListView) return _discountRows;
  // ignore: implicit_dynamic_type
  return EqualUnmodifiableListView(_discountRows);
}

/// The company's live sales channels; only with `?sales_channels=1`.
 final  List<POSSalesChannelItem> _salesChannels;
/// The company's live sales channels; only with `?sales_channels=1`.
@override@JsonKey(name: 'sales_channels') List<POSSalesChannelItem> get salesChannels {
  if (_salesChannels is EqualUnmodifiableListView) return _salesChannels;
  // ignore: implicit_dynamic_type
  return EqualUnmodifiableListView(_salesChannels);
}

/// The outlet's default channel, else the id of Langsung; only with `?sales_channels=1`.
@override@JsonKey(name: 'default_sales_channel_id') final  String defaultSalesChannelId;

/// Create a copy of POSPriceAdjustmentSyncResponse
/// with the given fields replaced by the non-null parameter values.
@override @JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
_$POSPriceAdjustmentSyncResponseCopyWith<_POSPriceAdjustmentSyncResponse> get copyWith => __$POSPriceAdjustmentSyncResponseCopyWithImpl<_POSPriceAdjustmentSyncResponse>(this, _$identity);

@override
Map<String, dynamic> toJson() {
  return _$POSPriceAdjustmentSyncResponseToJson(this, );
}

@override
bool operator ==(Object other) {
    return identical(this, other) || (other.runtimeType == runtimeType&&other is _POSPriceAdjustmentSyncResponse&&(identical(other.enabled, enabled) || other.enabled == enabled)&&(identical(other.syncedAt, syncedAt) || other.syncedAt == syncedAt)&&(identical(other.branchId, branchId) || other.branchId == branchId)&&(identical(other.generalCategoryId, generalCategoryId) || other.generalCategoryId == generalCategoryId)&&const DeepCollectionEquality().equals(other.salesCategories, _salesCategories)&&const DeepCollectionEquality().equals(other.priceRows, _priceRows)&&const DeepCollectionEquality().equals(other.discountRows, _discountRows)&&const DeepCollectionEquality().equals(other.salesChannels, _salesChannels)&&(identical(other.defaultSalesChannelId, defaultSalesChannelId) || other.defaultSalesChannelId == defaultSalesChannelId));
}

@JsonKey(includeFromJson: false, includeToJson: false)
@override
int get hashCode {
    return Object.hash(runtimeType,enabled,syncedAt,branchId,generalCategoryId,const DeepCollectionEquality().hash(_salesCategories),const DeepCollectionEquality().hash(_priceRows),const DeepCollectionEquality().hash(_discountRows),const DeepCollectionEquality().hash(_salesChannels),defaultSalesChannelId);
}

@override
String toString() {
    return 'POSPriceAdjustmentSyncResponse(enabled: $enabled, syncedAt: $syncedAt, branchId: $branchId, generalCategoryId: $generalCategoryId, salesCategories: $salesCategories, priceRows: $priceRows, discountRows: $discountRows, salesChannels: $salesChannels, defaultSalesChannelId: $defaultSalesChannelId)';
}


}

/// @nodoc
abstract mixin class _$POSPriceAdjustmentSyncResponseCopyWith<$Res> implements $POSPriceAdjustmentSyncResponseCopyWith<$Res> {
  factory _$POSPriceAdjustmentSyncResponseCopyWith(_POSPriceAdjustmentSyncResponse value, $Res Function(_POSPriceAdjustmentSyncResponse) _then) = __$POSPriceAdjustmentSyncResponseCopyWithImpl;
@override @useResult
$Res call({
 bool enabled,@JsonKey(name: 'synced_at') String syncedAt,@JsonKey(name: 'branch_id') String branchId,@JsonKey(name: 'general_category_id') String generalCategoryId,@JsonKey(name: 'sales_categories') List<POSSalesCategoryItem> salesCategories,@JsonKey(name: 'price_rows') List<POSPriceCandidate> priceRows,@JsonKey(name: 'discount_rows') List<POSPriceCandidate> discountRows,@JsonKey(name: 'sales_channels') List<POSSalesChannelItem> salesChannels,@JsonKey(name: 'default_sales_channel_id') String defaultSalesChannelId
});




}
/// @nodoc
class __$POSPriceAdjustmentSyncResponseCopyWithImpl<$Res>
    implements _$POSPriceAdjustmentSyncResponseCopyWith<$Res> {
  __$POSPriceAdjustmentSyncResponseCopyWithImpl(this._self, this._then);

  final _POSPriceAdjustmentSyncResponse _self;
  final $Res Function(_POSPriceAdjustmentSyncResponse) _then;

/// Create a copy of POSPriceAdjustmentSyncResponse
/// with the given fields replaced by the non-null parameter values.
@override @pragma('vm:prefer-inline') $Res call({Object? enabled = null,Object? syncedAt = null,Object? branchId = null,Object? generalCategoryId = null,Object? salesCategories = null,Object? priceRows = null,Object? discountRows = null,Object? salesChannels = null,Object? defaultSalesChannelId = null,}) {
  return _then(_POSPriceAdjustmentSyncResponse(
enabled: null == enabled ? _self.enabled : enabled // ignore: cast_nullable_to_non_nullable
as bool,syncedAt: null == syncedAt ? _self.syncedAt : syncedAt // ignore: cast_nullable_to_non_nullable
as String,branchId: null == branchId ? _self.branchId : branchId // ignore: cast_nullable_to_non_nullable
as String,generalCategoryId: null == generalCategoryId ? _self.generalCategoryId : generalCategoryId // ignore: cast_nullable_to_non_nullable
as String,salesCategories: null == salesCategories ? _self._salesCategories : salesCategories // ignore: cast_nullable_to_non_nullable
as List<POSSalesCategoryItem>,priceRows: null == priceRows ? _self._priceRows : priceRows // ignore: cast_nullable_to_non_nullable
as List<POSPriceCandidate>,discountRows: null == discountRows ? _self._discountRows : discountRows // ignore: cast_nullable_to_non_nullable
as List<POSPriceCandidate>,salesChannels: null == salesChannels ? _self._salesChannels : salesChannels // ignore: cast_nullable_to_non_nullable
as List<POSSalesChannelItem>,defaultSalesChannelId: null == defaultSalesChannelId ? _self.defaultSalesChannelId : defaultSalesChannelId // ignore: cast_nullable_to_non_nullable
as String,
  ));
}


}


/// @nodoc
mixin _$POSDiscountOverride {

 POSDiscountOverrideKind get kind;/// 1-based checkout line; null for a transaction promotion. Required for INITIAL_DISCOUNT.
@JsonKey(name: 'line_no') int? get lineNo;/// Required for PROMOTION.
@JsonKey(name: 'promotion_id') String? get promotionId; String? get before;/// null when the discount was removed.
 String? get after;
/// Create a copy of POSDiscountOverride
/// with the given fields replaced by the non-null parameter values.
@JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
$POSDiscountOverrideCopyWith<POSDiscountOverride> get copyWith => _$POSDiscountOverrideCopyWithImpl<POSDiscountOverride>(this as POSDiscountOverride, _$identity);

  /// Serializes this POSDiscountOverride to a JSON map.
  Map<String, dynamic> toJson();


@override
bool operator ==(Object other) {
  final _this = this as POSDiscountOverride;
  return identical(this, other) || (other.runtimeType == runtimeType&&other is POSDiscountOverride&&(identical(other.kind, _this.kind) || other.kind == _this.kind)&&(identical(other.lineNo, _this.lineNo) || other.lineNo == _this.lineNo)&&(identical(other.promotionId, _this.promotionId) || other.promotionId == _this.promotionId)&&(identical(other.before, _this.before) || other.before == _this.before)&&(identical(other.after, _this.after) || other.after == _this.after));
}

@JsonKey(includeFromJson: false, includeToJson: false)
@override
int get hashCode {
  final _this = this as POSDiscountOverride;
  return Object.hash(runtimeType,_this.kind,_this.lineNo,_this.promotionId,_this.before,_this.after);
}

@override
String toString() {
  final _this = this as POSDiscountOverride;
  return 'POSDiscountOverride(kind: ${_this.kind}, lineNo: ${_this.lineNo}, promotionId: ${_this.promotionId}, before: ${_this.before}, after: ${_this.after})';
}


}

/// @nodoc
abstract mixin class $POSDiscountOverrideCopyWith<$Res>  {
  factory $POSDiscountOverrideCopyWith(POSDiscountOverride value, $Res Function(POSDiscountOverride) _then) = _$POSDiscountOverrideCopyWithImpl;
@useResult
$Res call({
 POSDiscountOverrideKind kind,@JsonKey(name: 'line_no') int? lineNo,@JsonKey(name: 'promotion_id') String? promotionId, String? before, String? after
});




}
/// @nodoc
class _$POSDiscountOverrideCopyWithImpl<$Res>
    implements $POSDiscountOverrideCopyWith<$Res> {
  _$POSDiscountOverrideCopyWithImpl(this._self, this._then);

  final POSDiscountOverride _self;
  final $Res Function(POSDiscountOverride) _then;

/// Create a copy of POSDiscountOverride
/// with the given fields replaced by the non-null parameter values.
@pragma('vm:prefer-inline') @override $Res call({Object? kind = null,Object? lineNo = freezed,Object? promotionId = freezed,Object? before = freezed,Object? after = freezed,}) {
  return _then(POSDiscountOverride(
kind: null == kind ? _self.kind : kind // ignore: cast_nullable_to_non_nullable
as POSDiscountOverrideKind,lineNo: freezed == lineNo ? _self.lineNo : lineNo // ignore: cast_nullable_to_non_nullable
as int?,promotionId: freezed == promotionId ? _self.promotionId : promotionId // ignore: cast_nullable_to_non_nullable
as String?,before: freezed == before ? _self.before : before // ignore: cast_nullable_to_non_nullable
as String?,after: freezed == after ? _self.after : after // ignore: cast_nullable_to_non_nullable
as String?,
  ));
}

}


/// Adds pattern-matching-related methods to [POSDiscountOverride].
extension POSDiscountOverridePatterns on POSDiscountOverride {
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

@optionalTypeArgs TResult maybeMap<TResult extends Object?>(TResult Function( _POSDiscountOverride value)?  $default,{required TResult orElse(),}){
final _that = this;
switch (_that) {
case _POSDiscountOverride() when $default != null:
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

@optionalTypeArgs TResult map<TResult extends Object?>(TResult Function( _POSDiscountOverride value)  $default,){
final _that = this;
switch (_that) {
case _POSDiscountOverride():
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

@optionalTypeArgs TResult? mapOrNull<TResult extends Object?>(TResult? Function( _POSDiscountOverride value)?  $default,){
final _that = this;
switch (_that) {
case _POSDiscountOverride() when $default != null:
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

@optionalTypeArgs TResult maybeWhen<TResult extends Object?>(TResult Function( POSDiscountOverrideKind kind, @JsonKey(name: 'line_no')  int? lineNo, @JsonKey(name: 'promotion_id')  String? promotionId,  String? before,  String? after)?  $default,{required TResult orElse(),}) {final _that = this;
switch (_that) {
case _POSDiscountOverride() when $default != null:
return $default(_that.kind,_that.lineNo,_that.promotionId,_that.before,_that.after);case _:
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

@optionalTypeArgs TResult when<TResult extends Object?>(TResult Function( POSDiscountOverrideKind kind, @JsonKey(name: 'line_no')  int? lineNo, @JsonKey(name: 'promotion_id')  String? promotionId,  String? before,  String? after)  $default,) {final _that = this;
switch (_that) {
case _POSDiscountOverride():
return $default(_that.kind,_that.lineNo,_that.promotionId,_that.before,_that.after);case _:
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

@optionalTypeArgs TResult? whenOrNull<TResult extends Object?>(TResult? Function( POSDiscountOverrideKind kind, @JsonKey(name: 'line_no')  int? lineNo, @JsonKey(name: 'promotion_id')  String? promotionId,  String? before,  String? after)?  $default,) {final _that = this;
switch (_that) {
case _POSDiscountOverride() when $default != null:
return $default(_that.kind,_that.lineNo,_that.promotionId,_that.before,_that.after);case _:
  return null;

}
}

}

/// @nodoc
@JsonSerializable()

class _POSDiscountOverride implements POSDiscountOverride {
  const _POSDiscountOverride({required this.kind, @JsonKey(name: 'line_no') this.lineNo, @JsonKey(name: 'promotion_id') this.promotionId, this.before, this.after});
  factory _POSDiscountOverride.fromJson(Map<String, dynamic> json) => _$POSDiscountOverrideFromJson(json);

@override final  POSDiscountOverrideKind kind;
/// 1-based checkout line; null for a transaction promotion. Required for INITIAL_DISCOUNT.
@override@JsonKey(name: 'line_no') final  int? lineNo;
/// Required for PROMOTION.
@override@JsonKey(name: 'promotion_id') final  String? promotionId;
@override final  String? before;
/// null when the discount was removed.
@override final  String? after;

/// Create a copy of POSDiscountOverride
/// with the given fields replaced by the non-null parameter values.
@override @JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
_$POSDiscountOverrideCopyWith<_POSDiscountOverride> get copyWith => __$POSDiscountOverrideCopyWithImpl<_POSDiscountOverride>(this, _$identity);

@override
Map<String, dynamic> toJson() {
  return _$POSDiscountOverrideToJson(this, );
}

@override
bool operator ==(Object other) {
    return identical(this, other) || (other.runtimeType == runtimeType&&other is _POSDiscountOverride&&(identical(other.kind, kind) || other.kind == kind)&&(identical(other.lineNo, lineNo) || other.lineNo == lineNo)&&(identical(other.promotionId, promotionId) || other.promotionId == promotionId)&&(identical(other.before, before) || other.before == before)&&(identical(other.after, after) || other.after == after));
}

@JsonKey(includeFromJson: false, includeToJson: false)
@override
int get hashCode {
    return Object.hash(runtimeType,kind,lineNo,promotionId,before,after);
}

@override
String toString() {
    return 'POSDiscountOverride(kind: $kind, lineNo: $lineNo, promotionId: $promotionId, before: $before, after: $after)';
}


}

/// @nodoc
abstract mixin class _$POSDiscountOverrideCopyWith<$Res> implements $POSDiscountOverrideCopyWith<$Res> {
  factory _$POSDiscountOverrideCopyWith(_POSDiscountOverride value, $Res Function(_POSDiscountOverride) _then) = __$POSDiscountOverrideCopyWithImpl;
@override @useResult
$Res call({
 POSDiscountOverrideKind kind,@JsonKey(name: 'line_no') int? lineNo,@JsonKey(name: 'promotion_id') String? promotionId, String? before, String? after
});




}
/// @nodoc
class __$POSDiscountOverrideCopyWithImpl<$Res>
    implements _$POSDiscountOverrideCopyWith<$Res> {
  __$POSDiscountOverrideCopyWithImpl(this._self, this._then);

  final _POSDiscountOverride _self;
  final $Res Function(_POSDiscountOverride) _then;

/// Create a copy of POSDiscountOverride
/// with the given fields replaced by the non-null parameter values.
@override @pragma('vm:prefer-inline') $Res call({Object? kind = null,Object? lineNo = freezed,Object? promotionId = freezed,Object? before = freezed,Object? after = freezed,}) {
  return _then(_POSDiscountOverride(
kind: null == kind ? _self.kind : kind // ignore: cast_nullable_to_non_nullable
as POSDiscountOverrideKind,lineNo: freezed == lineNo ? _self.lineNo : lineNo // ignore: cast_nullable_to_non_nullable
as int?,promotionId: freezed == promotionId ? _self.promotionId : promotionId // ignore: cast_nullable_to_non_nullable
as String?,before: freezed == before ? _self.before : before // ignore: cast_nullable_to_non_nullable
as String?,after: freezed == after ? _self.after : after // ignore: cast_nullable_to_non_nullable
as String?,
  ));
}


}


/// @nodoc
mixin _$POSAppliedPromotionInput {

@JsonKey(name: 'promotion_id') String get promotionId; String get formula;/// On a transaction promotion only: what the till took off with it (the engine reads only the
/// items without a promotion that combines with no other). The server posts it, capped between
/// 0 and what the formula takes off the whole sale; left out (a line promotion, or a sale queued
/// before this field), the server works it out on the whole sale.
@JsonKey(includeIfNull: false) num? get amount;
/// Create a copy of POSAppliedPromotionInput
/// with the given fields replaced by the non-null parameter values.
@JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
$POSAppliedPromotionInputCopyWith<POSAppliedPromotionInput> get copyWith => _$POSAppliedPromotionInputCopyWithImpl<POSAppliedPromotionInput>(this as POSAppliedPromotionInput, _$identity);

  /// Serializes this POSAppliedPromotionInput to a JSON map.
  Map<String, dynamic> toJson();


@override
bool operator ==(Object other) {
  final _this = this as POSAppliedPromotionInput;
  return identical(this, other) || (other.runtimeType == runtimeType&&other is POSAppliedPromotionInput&&(identical(other.promotionId, _this.promotionId) || other.promotionId == _this.promotionId)&&(identical(other.formula, _this.formula) || other.formula == _this.formula)&&(identical(other.amount, _this.amount) || other.amount == _this.amount));
}

@JsonKey(includeFromJson: false, includeToJson: false)
@override
int get hashCode {
  final _this = this as POSAppliedPromotionInput;
  return Object.hash(runtimeType,_this.promotionId,_this.formula,_this.amount);
}

@override
String toString() {
  final _this = this as POSAppliedPromotionInput;
  return 'POSAppliedPromotionInput(promotionId: ${_this.promotionId}, formula: ${_this.formula}, amount: ${_this.amount})';
}


}

/// @nodoc
abstract mixin class $POSAppliedPromotionInputCopyWith<$Res>  {
  factory $POSAppliedPromotionInputCopyWith(POSAppliedPromotionInput value, $Res Function(POSAppliedPromotionInput) _then) = _$POSAppliedPromotionInputCopyWithImpl;
@useResult
$Res call({
@JsonKey(name: 'promotion_id') String promotionId, String formula,@JsonKey(includeIfNull: false) num? amount
});




}
/// @nodoc
class _$POSAppliedPromotionInputCopyWithImpl<$Res>
    implements $POSAppliedPromotionInputCopyWith<$Res> {
  _$POSAppliedPromotionInputCopyWithImpl(this._self, this._then);

  final POSAppliedPromotionInput _self;
  final $Res Function(POSAppliedPromotionInput) _then;

/// Create a copy of POSAppliedPromotionInput
/// with the given fields replaced by the non-null parameter values.
@pragma('vm:prefer-inline') @override $Res call({Object? promotionId = null,Object? formula = null,Object? amount = freezed,}) {
  return _then(POSAppliedPromotionInput(
promotionId: null == promotionId ? _self.promotionId : promotionId // ignore: cast_nullable_to_non_nullable
as String,formula: null == formula ? _self.formula : formula // ignore: cast_nullable_to_non_nullable
as String,amount: freezed == amount ? _self.amount : amount // ignore: cast_nullable_to_non_nullable
as num?,
  ));
}

}


/// Adds pattern-matching-related methods to [POSAppliedPromotionInput].
extension POSAppliedPromotionInputPatterns on POSAppliedPromotionInput {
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

@optionalTypeArgs TResult maybeMap<TResult extends Object?>(TResult Function( _POSAppliedPromotionInput value)?  $default,{required TResult orElse(),}){
final _that = this;
switch (_that) {
case _POSAppliedPromotionInput() when $default != null:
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

@optionalTypeArgs TResult map<TResult extends Object?>(TResult Function( _POSAppliedPromotionInput value)  $default,){
final _that = this;
switch (_that) {
case _POSAppliedPromotionInput():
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

@optionalTypeArgs TResult? mapOrNull<TResult extends Object?>(TResult? Function( _POSAppliedPromotionInput value)?  $default,){
final _that = this;
switch (_that) {
case _POSAppliedPromotionInput() when $default != null:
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

@optionalTypeArgs TResult maybeWhen<TResult extends Object?>(TResult Function(@JsonKey(name: 'promotion_id')  String promotionId,  String formula, @JsonKey(includeIfNull: false)  num? amount)?  $default,{required TResult orElse(),}) {final _that = this;
switch (_that) {
case _POSAppliedPromotionInput() when $default != null:
return $default(_that.promotionId,_that.formula,_that.amount);case _:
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

@optionalTypeArgs TResult when<TResult extends Object?>(TResult Function(@JsonKey(name: 'promotion_id')  String promotionId,  String formula, @JsonKey(includeIfNull: false)  num? amount)  $default,) {final _that = this;
switch (_that) {
case _POSAppliedPromotionInput():
return $default(_that.promotionId,_that.formula,_that.amount);case _:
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

@optionalTypeArgs TResult? whenOrNull<TResult extends Object?>(TResult? Function(@JsonKey(name: 'promotion_id')  String promotionId,  String formula, @JsonKey(includeIfNull: false)  num? amount)?  $default,) {final _that = this;
switch (_that) {
case _POSAppliedPromotionInput() when $default != null:
return $default(_that.promotionId,_that.formula,_that.amount);case _:
  return null;

}
}

}

/// @nodoc
@JsonSerializable()

class _POSAppliedPromotionInput implements POSAppliedPromotionInput {
  const _POSAppliedPromotionInput({@JsonKey(name: 'promotion_id') required this.promotionId, required this.formula, @JsonKey(includeIfNull: false) this.amount});
  factory _POSAppliedPromotionInput.fromJson(Map<String, dynamic> json) => _$POSAppliedPromotionInputFromJson(json);

@override@JsonKey(name: 'promotion_id') final  String promotionId;
@override final  String formula;
/// On a transaction promotion only: what the till took off with it (the engine reads only the
/// items without a promotion that combines with no other). The server posts it, capped between
/// 0 and what the formula takes off the whole sale; left out (a line promotion, or a sale queued
/// before this field), the server works it out on the whole sale.
@override@JsonKey(includeIfNull: false) final  num? amount;

/// Create a copy of POSAppliedPromotionInput
/// with the given fields replaced by the non-null parameter values.
@override @JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
_$POSAppliedPromotionInputCopyWith<_POSAppliedPromotionInput> get copyWith => __$POSAppliedPromotionInputCopyWithImpl<_POSAppliedPromotionInput>(this, _$identity);

@override
Map<String, dynamic> toJson() {
  return _$POSAppliedPromotionInputToJson(this, );
}

@override
bool operator ==(Object other) {
    return identical(this, other) || (other.runtimeType == runtimeType&&other is _POSAppliedPromotionInput&&(identical(other.promotionId, promotionId) || other.promotionId == promotionId)&&(identical(other.formula, formula) || other.formula == formula)&&(identical(other.amount, amount) || other.amount == amount));
}

@JsonKey(includeFromJson: false, includeToJson: false)
@override
int get hashCode {
    return Object.hash(runtimeType,promotionId,formula,amount);
}

@override
String toString() {
    return 'POSAppliedPromotionInput(promotionId: $promotionId, formula: $formula, amount: $amount)';
}


}

/// @nodoc
abstract mixin class _$POSAppliedPromotionInputCopyWith<$Res> implements $POSAppliedPromotionInputCopyWith<$Res> {
  factory _$POSAppliedPromotionInputCopyWith(_POSAppliedPromotionInput value, $Res Function(_POSAppliedPromotionInput) _then) = __$POSAppliedPromotionInputCopyWithImpl;
@override @useResult
$Res call({
@JsonKey(name: 'promotion_id') String promotionId, String formula,@JsonKey(includeIfNull: false) num? amount
});




}
/// @nodoc
class __$POSAppliedPromotionInputCopyWithImpl<$Res>
    implements _$POSAppliedPromotionInputCopyWith<$Res> {
  __$POSAppliedPromotionInputCopyWithImpl(this._self, this._then);

  final _POSAppliedPromotionInput _self;
  final $Res Function(_POSAppliedPromotionInput) _then;

/// Create a copy of POSAppliedPromotionInput
/// with the given fields replaced by the non-null parameter values.
@override @pragma('vm:prefer-inline') $Res call({Object? promotionId = null,Object? formula = null,Object? amount = freezed,}) {
  return _then(_POSAppliedPromotionInput(
promotionId: null == promotionId ? _self.promotionId : promotionId // ignore: cast_nullable_to_non_nullable
as String,formula: null == formula ? _self.formula : formula // ignore: cast_nullable_to_non_nullable
as String,amount: freezed == amount ? _self.amount : amount // ignore: cast_nullable_to_non_nullable
as num?,
  ));
}


}

// dart format on
