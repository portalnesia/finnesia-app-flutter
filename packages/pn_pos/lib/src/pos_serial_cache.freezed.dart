// GENERATED CODE - DO NOT MODIFY BY HAND
// coverage:ignore-file
// ignore_for_file: type=lint, type=warning, deprecated_member_use, deprecated_member_use_from_same_package
// ignore_for_file: unused_element, deprecated_member_use, deprecated_member_use_from_same_package, use_function_type_syntax_for_parameters, unnecessary_const, avoid_init_to_null, invalid_override_different_default_values_named, prefer_expression_function_bodies, annotate_overrides, invalid_annotation_target, unnecessary_question_mark

part of 'pos_serial_cache.dart';

// **************************************************************************
// FreezedGenerator
// **************************************************************************

// GENERATED CODE - DO NOT MODIFY BY HAND
// dart format off
T _$identity<T>(T value) => value;

/// @nodoc
mixin _$SerialCache {
  List<POSSerialNumber> get numbers;

  /// The server's clock at that read: the `since` of the next one.
  @JsonKey(name: 'synced_at')
  String get syncedAt;

  /// The warehouse the list is about. The checkout takes numbers from the shift's warehouse, so
  /// a list of another one is useless. Null: not known.
  @JsonKey(name: 'warehouse_id')
  String? get warehouseId;

  /// The products numbered now and the bundles reaching them, whole from the latest answer
  /// (`pos_bundle_recipe.dart`). Null: no answer carried them yet.
  List<POSSerialProduct>? get products;
  List<POSSerialBundle>? get bundles;

  /// `restriction.serial_number.required` as last read. Null: never read, which is "not
  /// required".
  bool? get required;

  /// Create a copy of SerialCache
  /// with the given fields replaced by the non-null parameter values.
  @JsonKey(includeFromJson: false, includeToJson: false)
  @pragma('vm:prefer-inline')
  $SerialCacheCopyWith<SerialCache> get copyWith =>
      _$SerialCacheCopyWithImpl<SerialCache>(this as SerialCache, _$identity);

  /// Serializes this SerialCache to a JSON map.
  Map<String, dynamic> toJson();

  @override
  bool operator ==(Object other) {
    final _this = this as SerialCache;
    return identical(this, other) ||
        (other.runtimeType == runtimeType &&
            other is SerialCache &&
            const DeepCollectionEquality()
                .equals(other.numbers, _this.numbers) &&
            (identical(other.syncedAt, _this.syncedAt) ||
                other.syncedAt == _this.syncedAt) &&
            (identical(other.warehouseId, _this.warehouseId) ||
                other.warehouseId == _this.warehouseId) &&
            const DeepCollectionEquality()
                .equals(other.products, _this.products) &&
            const DeepCollectionEquality()
                .equals(other.bundles, _this.bundles) &&
            (identical(other.required, _this.required) ||
                other.required == _this.required));
  }

  @JsonKey(includeFromJson: false, includeToJson: false)
  @override
  int get hashCode {
    final _this = this as SerialCache;
    return Object.hash(
        runtimeType,
        const DeepCollectionEquality().hash(_this.numbers),
        _this.syncedAt,
        _this.warehouseId,
        const DeepCollectionEquality().hash(_this.products),
        const DeepCollectionEquality().hash(_this.bundles),
        _this.required);
  }

  @override
  String toString() {
    final _this = this as SerialCache;
    return 'SerialCache(numbers: ${_this.numbers}, syncedAt: ${_this.syncedAt}, warehouseId: ${_this.warehouseId}, products: ${_this.products}, bundles: ${_this.bundles}, required: ${_this.required})';
  }
}

/// @nodoc
abstract mixin class $SerialCacheCopyWith<$Res> {
  factory $SerialCacheCopyWith(
          SerialCache value, $Res Function(SerialCache) _then) =
      _$SerialCacheCopyWithImpl;
  @useResult
  $Res call(
      {List<POSSerialNumber> numbers,
      @JsonKey(name: 'synced_at') String syncedAt,
      @JsonKey(name: 'warehouse_id') String? warehouseId,
      List<POSSerialProduct>? products,
      List<POSSerialBundle>? bundles,
      bool? required});
}

/// @nodoc
class _$SerialCacheCopyWithImpl<$Res> implements $SerialCacheCopyWith<$Res> {
  _$SerialCacheCopyWithImpl(this._self, this._then);

  final SerialCache _self;
  final $Res Function(SerialCache) _then;

  /// Create a copy of SerialCache
  /// with the given fields replaced by the non-null parameter values.
  @pragma('vm:prefer-inline')
  @override
  $Res call({
    Object? numbers = null,
    Object? syncedAt = null,
    Object? warehouseId = freezed,
    Object? products = freezed,
    Object? bundles = freezed,
    Object? required = freezed,
  }) {
    return _then(SerialCache(
      numbers: null == numbers
          ? _self.numbers
          : numbers // ignore: cast_nullable_to_non_nullable
              as List<POSSerialNumber>,
      syncedAt: null == syncedAt
          ? _self.syncedAt
          : syncedAt // ignore: cast_nullable_to_non_nullable
              as String,
      warehouseId: freezed == warehouseId
          ? _self.warehouseId
          : warehouseId // ignore: cast_nullable_to_non_nullable
              as String?,
      products: freezed == products
          ? _self.products
          : products // ignore: cast_nullable_to_non_nullable
              as List<POSSerialProduct>?,
      bundles: freezed == bundles
          ? _self.bundles
          : bundles // ignore: cast_nullable_to_non_nullable
              as List<POSSerialBundle>?,
      required: freezed == required
          ? _self.required
          : required // ignore: cast_nullable_to_non_nullable
              as bool?,
    ));
  }
}

/// Adds pattern-matching-related methods to [SerialCache].
extension SerialCachePatterns on SerialCache {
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
    TResult Function(_SerialCache value)? $default, {
    required TResult orElse(),
  }) {
    final _that = this;
    switch (_that) {
      case _SerialCache() when $default != null:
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
    TResult Function(_SerialCache value) $default,
  ) {
    final _that = this;
    switch (_that) {
      case _SerialCache():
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
    TResult? Function(_SerialCache value)? $default,
  ) {
    final _that = this;
    switch (_that) {
      case _SerialCache() when $default != null:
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
    TResult Function(
            List<POSSerialNumber> numbers,
            @JsonKey(name: 'synced_at') String syncedAt,
            @JsonKey(name: 'warehouse_id') String? warehouseId,
            List<POSSerialProduct>? products,
            List<POSSerialBundle>? bundles,
            bool? required)?
        $default, {
    required TResult orElse(),
  }) {
    final _that = this;
    switch (_that) {
      case _SerialCache() when $default != null:
        return $default(_that.numbers, _that.syncedAt, _that.warehouseId,
            _that.products, _that.bundles, _that.required);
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
            List<POSSerialNumber> numbers,
            @JsonKey(name: 'synced_at') String syncedAt,
            @JsonKey(name: 'warehouse_id') String? warehouseId,
            List<POSSerialProduct>? products,
            List<POSSerialBundle>? bundles,
            bool? required)
        $default,
  ) {
    final _that = this;
    switch (_that) {
      case _SerialCache():
        return $default(_that.numbers, _that.syncedAt, _that.warehouseId,
            _that.products, _that.bundles, _that.required);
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
    TResult? Function(
            List<POSSerialNumber> numbers,
            @JsonKey(name: 'synced_at') String syncedAt,
            @JsonKey(name: 'warehouse_id') String? warehouseId,
            List<POSSerialProduct>? products,
            List<POSSerialBundle>? bundles,
            bool? required)?
        $default,
  ) {
    final _that = this;
    switch (_that) {
      case _SerialCache() when $default != null:
        return $default(_that.numbers, _that.syncedAt, _that.warehouseId,
            _that.products, _that.bundles, _that.required);
      case _:
        return null;
    }
  }
}

/// @nodoc

@JsonSerializable(explicitToJson: true)
class _SerialCache implements SerialCache {
  const _SerialCache(
      {required List<POSSerialNumber> numbers,
      @JsonKey(name: 'synced_at') required this.syncedAt,
      @JsonKey(name: 'warehouse_id') this.warehouseId,
      List<POSSerialProduct>? products,
      List<POSSerialBundle>? bundles,
      this.required})
      : _numbers = numbers,
        _products = products,
        _bundles = bundles;
  factory _SerialCache.fromJson(Map<String, dynamic> json) =>
      _$SerialCacheFromJson(json);

  final List<POSSerialNumber> _numbers;
  @override
  List<POSSerialNumber> get numbers {
    if (_numbers is EqualUnmodifiableListView) return _numbers;
    // ignore: implicit_dynamic_type
    return EqualUnmodifiableListView(_numbers);
  }

  /// The server's clock at that read: the `since` of the next one.
  @override
  @JsonKey(name: 'synced_at')
  final String syncedAt;

  /// The warehouse the list is about. The checkout takes numbers from the shift's warehouse, so
  /// a list of another one is useless. Null: not known.
  @override
  @JsonKey(name: 'warehouse_id')
  final String? warehouseId;

  /// The products numbered now and the bundles reaching them, whole from the latest answer
  /// (`pos_bundle_recipe.dart`). Null: no answer carried them yet.
  final List<POSSerialProduct>? _products;

  /// The products numbered now and the bundles reaching them, whole from the latest answer
  /// (`pos_bundle_recipe.dart`). Null: no answer carried them yet.
  @override
  List<POSSerialProduct>? get products {
    final value = _products;
    if (value == null) return null;
    if (_products is EqualUnmodifiableListView) return _products;
    // ignore: implicit_dynamic_type
    return EqualUnmodifiableListView(value);
  }

  final List<POSSerialBundle>? _bundles;
  @override
  List<POSSerialBundle>? get bundles {
    final value = _bundles;
    if (value == null) return null;
    if (_bundles is EqualUnmodifiableListView) return _bundles;
    // ignore: implicit_dynamic_type
    return EqualUnmodifiableListView(value);
  }

  /// `restriction.serial_number.required` as last read. Null: never read, which is "not
  /// required".
  @override
  final bool? required;

  /// Create a copy of SerialCache
  /// with the given fields replaced by the non-null parameter values.
  @override
  @JsonKey(includeFromJson: false, includeToJson: false)
  @pragma('vm:prefer-inline')
  _$SerialCacheCopyWith<_SerialCache> get copyWith =>
      __$SerialCacheCopyWithImpl<_SerialCache>(this, _$identity);

  @override
  Map<String, dynamic> toJson() {
    return _$SerialCacheToJson(
      this,
    );
  }

  @override
  bool operator ==(Object other) {
    return identical(this, other) ||
        (other.runtimeType == runtimeType &&
            other is _SerialCache &&
            const DeepCollectionEquality().equals(other.numbers, _numbers) &&
            (identical(other.syncedAt, syncedAt) ||
                other.syncedAt == syncedAt) &&
            (identical(other.warehouseId, warehouseId) ||
                other.warehouseId == warehouseId) &&
            const DeepCollectionEquality().equals(other.products, _products) &&
            const DeepCollectionEquality().equals(other.bundles, _bundles) &&
            (identical(other.required, required) ||
                other.required == required));
  }

  @JsonKey(includeFromJson: false, includeToJson: false)
  @override
  int get hashCode {
    return Object.hash(
        runtimeType,
        const DeepCollectionEquality().hash(_numbers),
        syncedAt,
        warehouseId,
        const DeepCollectionEquality().hash(_products),
        const DeepCollectionEquality().hash(_bundles),
        required);
  }

  @override
  String toString() {
    return 'SerialCache(numbers: $numbers, syncedAt: $syncedAt, warehouseId: $warehouseId, products: $products, bundles: $bundles, required: $required)';
  }
}

/// @nodoc
abstract mixin class _$SerialCacheCopyWith<$Res>
    implements $SerialCacheCopyWith<$Res> {
  factory _$SerialCacheCopyWith(
          _SerialCache value, $Res Function(_SerialCache) _then) =
      __$SerialCacheCopyWithImpl;
  @override
  @useResult
  $Res call(
      {List<POSSerialNumber> numbers,
      @JsonKey(name: 'synced_at') String syncedAt,
      @JsonKey(name: 'warehouse_id') String? warehouseId,
      List<POSSerialProduct>? products,
      List<POSSerialBundle>? bundles,
      bool? required});
}

/// @nodoc
class __$SerialCacheCopyWithImpl<$Res> implements _$SerialCacheCopyWith<$Res> {
  __$SerialCacheCopyWithImpl(this._self, this._then);

  final _SerialCache _self;
  final $Res Function(_SerialCache) _then;

  /// Create a copy of SerialCache
  /// with the given fields replaced by the non-null parameter values.
  @override
  @pragma('vm:prefer-inline')
  $Res call({
    Object? numbers = null,
    Object? syncedAt = null,
    Object? warehouseId = freezed,
    Object? products = freezed,
    Object? bundles = freezed,
    Object? required = freezed,
  }) {
    return _then(_SerialCache(
      numbers: null == numbers
          ? _self._numbers
          : numbers // ignore: cast_nullable_to_non_nullable
              as List<POSSerialNumber>,
      syncedAt: null == syncedAt
          ? _self.syncedAt
          : syncedAt // ignore: cast_nullable_to_non_nullable
              as String,
      warehouseId: freezed == warehouseId
          ? _self.warehouseId
          : warehouseId // ignore: cast_nullable_to_non_nullable
              as String?,
      products: freezed == products
          ? _self._products
          : products // ignore: cast_nullable_to_non_nullable
              as List<POSSerialProduct>?,
      bundles: freezed == bundles
          ? _self._bundles
          : bundles // ignore: cast_nullable_to_non_nullable
              as List<POSSerialBundle>?,
      required: freezed == required
          ? _self.required
          : required // ignore: cast_nullable_to_non_nullable
              as bool?,
    ));
  }
}

// dart format on
