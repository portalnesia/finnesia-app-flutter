// GENERATED CODE - DO NOT MODIFY BY HAND
// coverage:ignore-file
// ignore_for_file: type=lint, type=warning, deprecated_member_use, deprecated_member_use_from_same_package
// ignore_for_file: unused_element, deprecated_member_use, deprecated_member_use_from_same_package, use_function_type_syntax_for_parameters, unnecessary_const, avoid_init_to_null, invalid_override_different_default_values_named, prefer_expression_function_bodies, annotate_overrides, invalid_annotation_target, unnecessary_question_mark

part of 'pos_bundle_recipe.dart';

// **************************************************************************
// FreezedGenerator
// **************************************************************************

// GENERATED CODE - DO NOT MODIFY BY HAND
// dart format off
T _$identity<T>(T value) => value;

/// @nodoc
mixin _$SerialRecipes {
  Map<String, SerialTracking> get tracking;
  Map<String, List<BundleSerialComponent>> get bundles;

  /// Create a copy of SerialRecipes
  /// with the given fields replaced by the non-null parameter values.
  @JsonKey(includeFromJson: false, includeToJson: false)
  @pragma('vm:prefer-inline')
  $SerialRecipesCopyWith<SerialRecipes> get copyWith =>
      _$SerialRecipesCopyWithImpl<SerialRecipes>(
          this as SerialRecipes, _$identity);

  @override
  bool operator ==(Object other) {
    final _this = this as SerialRecipes;
    return identical(this, other) ||
        (other.runtimeType == runtimeType &&
            other is SerialRecipes &&
            const DeepCollectionEquality()
                .equals(other.tracking, _this.tracking) &&
            const DeepCollectionEquality()
                .equals(other.bundles, _this.bundles));
  }

  @override
  int get hashCode {
    final _this = this as SerialRecipes;
    return Object.hash(
        runtimeType,
        const DeepCollectionEquality().hash(_this.tracking),
        const DeepCollectionEquality().hash(_this.bundles));
  }

  @override
  String toString() {
    final _this = this as SerialRecipes;
    return 'SerialRecipes(tracking: ${_this.tracking}, bundles: ${_this.bundles})';
  }
}

/// @nodoc
abstract mixin class $SerialRecipesCopyWith<$Res> {
  factory $SerialRecipesCopyWith(
          SerialRecipes value, $Res Function(SerialRecipes) _then) =
      _$SerialRecipesCopyWithImpl;
  @useResult
  $Res call(
      {Map<String, SerialTracking> tracking,
      Map<String, List<BundleSerialComponent>> bundles});
}

/// @nodoc
class _$SerialRecipesCopyWithImpl<$Res>
    implements $SerialRecipesCopyWith<$Res> {
  _$SerialRecipesCopyWithImpl(this._self, this._then);

  final SerialRecipes _self;
  final $Res Function(SerialRecipes) _then;

  /// Create a copy of SerialRecipes
  /// with the given fields replaced by the non-null parameter values.
  @pragma('vm:prefer-inline')
  @override
  $Res call({
    Object? tracking = null,
    Object? bundles = null,
  }) {
    return _then(SerialRecipes(
      tracking: null == tracking
          ? _self.tracking
          : tracking // ignore: cast_nullable_to_non_nullable
              as Map<String, SerialTracking>,
      bundles: null == bundles
          ? _self.bundles
          : bundles // ignore: cast_nullable_to_non_nullable
              as Map<String, List<BundleSerialComponent>>,
    ));
  }
}

/// Adds pattern-matching-related methods to [SerialRecipes].
extension SerialRecipesPatterns on SerialRecipes {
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

  @optionalTypeArgs
  TResult maybeMap<TResult extends Object?>(
    TResult Function(_SerialRecipes value)? $default, {
    required TResult orElse(),
  }) {
    final _that = this;
    switch (_that) {
      case _SerialRecipes() when $default != null:
        return $default(_that);
      case _:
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

  @optionalTypeArgs
  TResult map<TResult extends Object?>(
    TResult Function(_SerialRecipes value) $default,
  ) {
    final _that = this;
    switch (_that) {
      case _SerialRecipes():
        return $default(_that);
      case _:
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

  @optionalTypeArgs
  TResult? mapOrNull<TResult extends Object?>(
    TResult? Function(_SerialRecipes value)? $default,
  ) {
    final _that = this;
    switch (_that) {
      case _SerialRecipes() when $default != null:
        return $default(_that);
      case _:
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

  @optionalTypeArgs
  TResult maybeWhen<TResult extends Object?>(
    TResult Function(Map<String, SerialTracking> tracking,
            Map<String, List<BundleSerialComponent>> bundles)?
        $default, {
    required TResult orElse(),
  }) {
    final _that = this;
    switch (_that) {
      case _SerialRecipes() when $default != null:
        return $default(_that.tracking, _that.bundles);
      case _:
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

  @optionalTypeArgs
  TResult when<TResult extends Object?>(
    TResult Function(Map<String, SerialTracking> tracking,
            Map<String, List<BundleSerialComponent>> bundles)
        $default,
  ) {
    final _that = this;
    switch (_that) {
      case _SerialRecipes():
        return $default(_that.tracking, _that.bundles);
      case _:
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

  @optionalTypeArgs
  TResult? whenOrNull<TResult extends Object?>(
    TResult? Function(Map<String, SerialTracking> tracking,
            Map<String, List<BundleSerialComponent>> bundles)?
        $default,
  ) {
    final _that = this;
    switch (_that) {
      case _SerialRecipes() when $default != null:
        return $default(_that.tracking, _that.bundles);
      case _:
        return null;
    }
  }
}

/// @nodoc

class _SerialRecipes implements SerialRecipes {
  const _SerialRecipes(
      {required Map<String, SerialTracking> tracking,
      required Map<String, List<BundleSerialComponent>> bundles})
      : _tracking = tracking,
        _bundles = bundles;

  final Map<String, SerialTracking> _tracking;
  @override
  Map<String, SerialTracking> get tracking {
    if (_tracking is EqualUnmodifiableMapView) return _tracking;
    // ignore: implicit_dynamic_type
    return EqualUnmodifiableMapView(_tracking);
  }

  final Map<String, List<BundleSerialComponent>> _bundles;
  @override
  Map<String, List<BundleSerialComponent>> get bundles {
    if (_bundles is EqualUnmodifiableMapView) return _bundles;
    // ignore: implicit_dynamic_type
    return EqualUnmodifiableMapView(_bundles);
  }

  /// Create a copy of SerialRecipes
  /// with the given fields replaced by the non-null parameter values.
  @override
  @JsonKey(includeFromJson: false, includeToJson: false)
  @pragma('vm:prefer-inline')
  _$SerialRecipesCopyWith<_SerialRecipes> get copyWith =>
      __$SerialRecipesCopyWithImpl<_SerialRecipes>(this, _$identity);

  @override
  bool operator ==(Object other) {
    return identical(this, other) ||
        (other.runtimeType == runtimeType &&
            other is _SerialRecipes &&
            const DeepCollectionEquality().equals(other.tracking, _tracking) &&
            const DeepCollectionEquality().equals(other.bundles, _bundles));
  }

  @override
  int get hashCode {
    return Object.hash(
        runtimeType,
        const DeepCollectionEquality().hash(_tracking),
        const DeepCollectionEquality().hash(_bundles));
  }

  @override
  String toString() {
    return 'SerialRecipes(tracking: $tracking, bundles: $bundles)';
  }
}

/// @nodoc
abstract mixin class _$SerialRecipesCopyWith<$Res>
    implements $SerialRecipesCopyWith<$Res> {
  factory _$SerialRecipesCopyWith(
          _SerialRecipes value, $Res Function(_SerialRecipes) _then) =
      __$SerialRecipesCopyWithImpl;
  @override
  @useResult
  $Res call(
      {Map<String, SerialTracking> tracking,
      Map<String, List<BundleSerialComponent>> bundles});
}

/// @nodoc
class __$SerialRecipesCopyWithImpl<$Res>
    implements _$SerialRecipesCopyWith<$Res> {
  __$SerialRecipesCopyWithImpl(this._self, this._then);

  final _SerialRecipes _self;
  final $Res Function(_SerialRecipes) _then;

  /// Create a copy of SerialRecipes
  /// with the given fields replaced by the non-null parameter values.
  @override
  @pragma('vm:prefer-inline')
  $Res call({
    Object? tracking = null,
    Object? bundles = null,
  }) {
    return _then(_SerialRecipes(
      tracking: null == tracking
          ? _self._tracking
          : tracking // ignore: cast_nullable_to_non_nullable
              as Map<String, SerialTracking>,
      bundles: null == bundles
          ? _self._bundles
          : bundles // ignore: cast_nullable_to_non_nullable
              as Map<String, List<BundleSerialComponent>>,
    ));
  }
}

// dart format on
