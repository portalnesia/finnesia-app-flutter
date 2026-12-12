// GENERATED CODE - DO NOT MODIFY BY HAND
// coverage:ignore-file
// ignore_for_file: type=lint, type=warning, deprecated_member_use, deprecated_member_use_from_same_package
// ignore_for_file: unused_element, deprecated_member_use, deprecated_member_use_from_same_package, use_function_type_syntax_for_parameters, unnecessary_const, avoid_init_to_null, invalid_override_different_default_values_named, prefer_expression_function_bodies, annotate_overrides, invalid_annotation_target, unnecessary_question_mark

part of 'pos_bundle_serial.dart';

// **************************************************************************
// FreezedGenerator
// **************************************************************************

// GENERATED CODE - DO NOT MODIFY BY HAND
// dart format off
T _$identity<T>(T value) => value;

/// @nodoc
mixin _$BundleSerialComponent {
  String get productId;
  String get name;
  SerialTracking get tracking;

  /// Units of the component in one bundle.
  num get perUnit;

  /// Create a copy of BundleSerialComponent
  /// with the given fields replaced by the non-null parameter values.
  @JsonKey(includeFromJson: false, includeToJson: false)
  @pragma('vm:prefer-inline')
  $BundleSerialComponentCopyWith<BundleSerialComponent> get copyWith =>
      _$BundleSerialComponentCopyWithImpl<BundleSerialComponent>(
          this as BundleSerialComponent, _$identity);

  /// Serializes this BundleSerialComponent to a JSON map.
  Map<String, dynamic> toJson();

  @override
  bool operator ==(Object other) {
    final _this = this as BundleSerialComponent;
    return identical(this, other) ||
        (other.runtimeType == runtimeType &&
            other is BundleSerialComponent &&
            (identical(other.productId, _this.productId) ||
                other.productId == _this.productId) &&
            (identical(other.name, _this.name) || other.name == _this.name) &&
            (identical(other.tracking, _this.tracking) ||
                other.tracking == _this.tracking) &&
            (identical(other.perUnit, _this.perUnit) ||
                other.perUnit == _this.perUnit));
  }

  @JsonKey(includeFromJson: false, includeToJson: false)
  @override
  int get hashCode {
    final _this = this as BundleSerialComponent;
    return Object.hash(runtimeType, _this.productId, _this.name, _this.tracking,
        _this.perUnit);
  }

  @override
  String toString() {
    final _this = this as BundleSerialComponent;
    return 'BundleSerialComponent(productId: ${_this.productId}, name: ${_this.name}, tracking: ${_this.tracking}, perUnit: ${_this.perUnit})';
  }
}

/// @nodoc
abstract mixin class $BundleSerialComponentCopyWith<$Res> {
  factory $BundleSerialComponentCopyWith(BundleSerialComponent value,
          $Res Function(BundleSerialComponent) _then) =
      _$BundleSerialComponentCopyWithImpl;
  @useResult
  $Res call(
      {String productId, String name, SerialTracking tracking, num perUnit});
}

/// @nodoc
class _$BundleSerialComponentCopyWithImpl<$Res>
    implements $BundleSerialComponentCopyWith<$Res> {
  _$BundleSerialComponentCopyWithImpl(this._self, this._then);

  final BundleSerialComponent _self;
  final $Res Function(BundleSerialComponent) _then;

  /// Create a copy of BundleSerialComponent
  /// with the given fields replaced by the non-null parameter values.
  @pragma('vm:prefer-inline')
  @override
  $Res call({
    Object? productId = null,
    Object? name = null,
    Object? tracking = null,
    Object? perUnit = null,
  }) {
    return _then(BundleSerialComponent(
      productId: null == productId
          ? _self.productId
          : productId // ignore: cast_nullable_to_non_nullable
              as String,
      name: null == name
          ? _self.name
          : name // ignore: cast_nullable_to_non_nullable
              as String,
      tracking: null == tracking
          ? _self.tracking
          : tracking // ignore: cast_nullable_to_non_nullable
              as SerialTracking,
      perUnit: null == perUnit
          ? _self.perUnit
          : perUnit // ignore: cast_nullable_to_non_nullable
              as num,
    ));
  }
}

/// Adds pattern-matching-related methods to [BundleSerialComponent].
extension BundleSerialComponentPatterns on BundleSerialComponent {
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
    TResult Function(_BundleSerialComponent value)? $default, {
    required TResult orElse(),
  }) {
    final _that = this;
    switch (_that) {
      case _BundleSerialComponent() when $default != null:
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
    TResult Function(_BundleSerialComponent value) $default,
  ) {
    final _that = this;
    switch (_that) {
      case _BundleSerialComponent():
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
    TResult? Function(_BundleSerialComponent value)? $default,
  ) {
    final _that = this;
    switch (_that) {
      case _BundleSerialComponent() when $default != null:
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
    TResult Function(String productId, String name, SerialTracking tracking,
            num perUnit)?
        $default, {
    required TResult orElse(),
  }) {
    final _that = this;
    switch (_that) {
      case _BundleSerialComponent() when $default != null:
        return $default(
            _that.productId, _that.name, _that.tracking, _that.perUnit);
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
    TResult Function(
            String productId, String name, SerialTracking tracking, num perUnit)
        $default,
  ) {
    final _that = this;
    switch (_that) {
      case _BundleSerialComponent():
        return $default(
            _that.productId, _that.name, _that.tracking, _that.perUnit);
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
    TResult? Function(String productId, String name, SerialTracking tracking,
            num perUnit)?
        $default,
  ) {
    final _that = this;
    switch (_that) {
      case _BundleSerialComponent() when $default != null:
        return $default(
            _that.productId, _that.name, _that.tracking, _that.perUnit);
      case _:
        return null;
    }
  }
}

/// @nodoc
@JsonSerializable()
class _BundleSerialComponent implements BundleSerialComponent {
  const _BundleSerialComponent(
      {required this.productId,
      required this.name,
      required this.tracking,
      required this.perUnit});
  factory _BundleSerialComponent.fromJson(Map<String, dynamic> json) =>
      _$BundleSerialComponentFromJson(json);

  @override
  final String productId;
  @override
  final String name;
  @override
  final SerialTracking tracking;

  /// Units of the component in one bundle.
  @override
  final num perUnit;

  /// Create a copy of BundleSerialComponent
  /// with the given fields replaced by the non-null parameter values.
  @override
  @JsonKey(includeFromJson: false, includeToJson: false)
  @pragma('vm:prefer-inline')
  _$BundleSerialComponentCopyWith<_BundleSerialComponent> get copyWith =>
      __$BundleSerialComponentCopyWithImpl<_BundleSerialComponent>(
          this, _$identity);

  @override
  Map<String, dynamic> toJson() {
    return _$BundleSerialComponentToJson(
      this,
    );
  }

  @override
  bool operator ==(Object other) {
    return identical(this, other) ||
        (other.runtimeType == runtimeType &&
            other is _BundleSerialComponent &&
            (identical(other.productId, productId) ||
                other.productId == productId) &&
            (identical(other.name, name) || other.name == name) &&
            (identical(other.tracking, tracking) ||
                other.tracking == tracking) &&
            (identical(other.perUnit, perUnit) || other.perUnit == perUnit));
  }

  @JsonKey(includeFromJson: false, includeToJson: false)
  @override
  int get hashCode {
    return Object.hash(runtimeType, productId, name, tracking, perUnit);
  }

  @override
  String toString() {
    return 'BundleSerialComponent(productId: $productId, name: $name, tracking: $tracking, perUnit: $perUnit)';
  }
}

/// @nodoc
abstract mixin class _$BundleSerialComponentCopyWith<$Res>
    implements $BundleSerialComponentCopyWith<$Res> {
  factory _$BundleSerialComponentCopyWith(_BundleSerialComponent value,
          $Res Function(_BundleSerialComponent) _then) =
      __$BundleSerialComponentCopyWithImpl;
  @override
  @useResult
  $Res call(
      {String productId, String name, SerialTracking tracking, num perUnit});
}

/// @nodoc
class __$BundleSerialComponentCopyWithImpl<$Res>
    implements _$BundleSerialComponentCopyWith<$Res> {
  __$BundleSerialComponentCopyWithImpl(this._self, this._then);

  final _BundleSerialComponent _self;
  final $Res Function(_BundleSerialComponent) _then;

  /// Create a copy of BundleSerialComponent
  /// with the given fields replaced by the non-null parameter values.
  @override
  @pragma('vm:prefer-inline')
  $Res call({
    Object? productId = null,
    Object? name = null,
    Object? tracking = null,
    Object? perUnit = null,
  }) {
    return _then(_BundleSerialComponent(
      productId: null == productId
          ? _self.productId
          : productId // ignore: cast_nullable_to_non_nullable
              as String,
      name: null == name
          ? _self.name
          : name // ignore: cast_nullable_to_non_nullable
              as String,
      tracking: null == tracking
          ? _self.tracking
          : tracking // ignore: cast_nullable_to_non_nullable
              as SerialTracking,
      perUnit: null == perUnit
          ? _self.perUnit
          : perUnit // ignore: cast_nullable_to_non_nullable
              as num,
    ));
  }
}

// dart format on
