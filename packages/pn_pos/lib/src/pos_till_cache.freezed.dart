// GENERATED CODE - DO NOT MODIFY BY HAND
// coverage:ignore-file
// ignore_for_file: type=lint, type=warning, deprecated_member_use, deprecated_member_use_from_same_package
// ignore_for_file: unused_element, deprecated_member_use, deprecated_member_use_from_same_package, use_function_type_syntax_for_parameters, unnecessary_const, avoid_init_to_null, invalid_override_different_default_values_named, prefer_expression_function_bodies, annotate_overrides, invalid_annotation_target, unnecessary_question_mark

part of 'pos_till_cache.dart';

// **************************************************************************
// FreezedGenerator
// **************************************************************************

// GENERATED CODE - DO NOT MODIFY BY HAND
// dart format off
T _$identity<T>(T value) => value;

/// @nodoc
mixin _$TillCachePart<T> {
  T get value;
  DateTime get savedAt;

  /// Create a copy of TillCachePart
  /// with the given fields replaced by the non-null parameter values.
  @JsonKey(includeFromJson: false, includeToJson: false)
  @pragma('vm:prefer-inline')
  $TillCachePartCopyWith<T, TillCachePart<T>> get copyWith =>
      _$TillCachePartCopyWithImpl<T, TillCachePart<T>>(
          this as TillCachePart<T>, _$identity);

  @override
  bool operator ==(Object other) {
    final _this = this as TillCachePart<T>;
    return identical(this, other) ||
        (other.runtimeType == runtimeType &&
            other is TillCachePart<T> &&
            const DeepCollectionEquality().equals(other.value, _this.value) &&
            (identical(other.savedAt, _this.savedAt) ||
                other.savedAt == _this.savedAt));
  }

  @override
  int get hashCode {
    final _this = this as TillCachePart<T>;
    return Object.hash(runtimeType,
        const DeepCollectionEquality().hash(_this.value), _this.savedAt);
  }

  @override
  String toString() {
    final _this = this as TillCachePart<T>;
    return 'TillCachePart<$T>(value: ${_this.value}, savedAt: ${_this.savedAt})';
  }
}

/// @nodoc
abstract mixin class $TillCachePartCopyWith<T, $Res> {
  factory $TillCachePartCopyWith(
          TillCachePart<T> value, $Res Function(TillCachePart<T>) _then) =
      _$TillCachePartCopyWithImpl;
  @useResult
  $Res call({T value, DateTime savedAt});
}

/// @nodoc
class _$TillCachePartCopyWithImpl<T, $Res>
    implements $TillCachePartCopyWith<T, $Res> {
  _$TillCachePartCopyWithImpl(this._self, this._then);

  final TillCachePart<T> _self;
  final $Res Function(TillCachePart<T>) _then;

  /// Create a copy of TillCachePart
  /// with the given fields replaced by the non-null parameter values.
  @pragma('vm:prefer-inline')
  @override
  $Res call({
    Object? value = freezed,
    Object? savedAt = null,
  }) {
    return _then(TillCachePart(
      value: freezed == value
          ? _self.value
          : value // ignore: cast_nullable_to_non_nullable
              as T,
      savedAt: null == savedAt
          ? _self.savedAt
          : savedAt // ignore: cast_nullable_to_non_nullable
              as DateTime,
    ));
  }
}

/// Adds pattern-matching-related methods to [TillCachePart].
extension TillCachePartPatterns<T> on TillCachePart<T> {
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
    TResult Function(_TillCachePart<T> value)? $default, {
    required TResult orElse(),
  }) {
    final _that = this;
    switch (_that) {
      case _TillCachePart() when $default != null:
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
    TResult Function(_TillCachePart<T> value) $default,
  ) {
    final _that = this;
    switch (_that) {
      case _TillCachePart():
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
    TResult? Function(_TillCachePart<T> value)? $default,
  ) {
    final _that = this;
    switch (_that) {
      case _TillCachePart() when $default != null:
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
    TResult Function(T value, DateTime savedAt)? $default, {
    required TResult orElse(),
  }) {
    final _that = this;
    switch (_that) {
      case _TillCachePart() when $default != null:
        return $default(_that.value, _that.savedAt);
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
    TResult Function(T value, DateTime savedAt) $default,
  ) {
    final _that = this;
    switch (_that) {
      case _TillCachePart():
        return $default(_that.value, _that.savedAt);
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
    TResult? Function(T value, DateTime savedAt)? $default,
  ) {
    final _that = this;
    switch (_that) {
      case _TillCachePart() when $default != null:
        return $default(_that.value, _that.savedAt);
      case _:
        return null;
    }
  }
}

/// @nodoc

class _TillCachePart<T> implements TillCachePart<T> {
  const _TillCachePart({required this.value, required this.savedAt});

  @override
  final T value;
  @override
  final DateTime savedAt;

  /// Create a copy of TillCachePart
  /// with the given fields replaced by the non-null parameter values.
  @override
  @JsonKey(includeFromJson: false, includeToJson: false)
  @pragma('vm:prefer-inline')
  _$TillCachePartCopyWith<T, _TillCachePart<T>> get copyWith =>
      __$TillCachePartCopyWithImpl<T, _TillCachePart<T>>(this, _$identity);

  @override
  bool operator ==(Object other) {
    return identical(this, other) ||
        (other.runtimeType == runtimeType &&
            other is _TillCachePart<T> &&
            const DeepCollectionEquality().equals(other.value, value) &&
            (identical(other.savedAt, savedAt) || other.savedAt == savedAt));
  }

  @override
  int get hashCode {
    return Object.hash(
        runtimeType, const DeepCollectionEquality().hash(value), savedAt);
  }

  @override
  String toString() {
    return 'TillCachePart<$T>(value: $value, savedAt: $savedAt)';
  }
}

/// @nodoc
abstract mixin class _$TillCachePartCopyWith<T, $Res>
    implements $TillCachePartCopyWith<T, $Res> {
  factory _$TillCachePartCopyWith(
          _TillCachePart<T> value, $Res Function(_TillCachePart<T>) _then) =
      __$TillCachePartCopyWithImpl;
  @override
  @useResult
  $Res call({T value, DateTime savedAt});
}

/// @nodoc
class __$TillCachePartCopyWithImpl<T, $Res>
    implements _$TillCachePartCopyWith<T, $Res> {
  __$TillCachePartCopyWithImpl(this._self, this._then);

  final _TillCachePart<T> _self;
  final $Res Function(_TillCachePart<T>) _then;

  /// Create a copy of TillCachePart
  /// with the given fields replaced by the non-null parameter values.
  @override
  @pragma('vm:prefer-inline')
  $Res call({
    Object? value = freezed,
    Object? savedAt = null,
  }) {
    return _then(_TillCachePart<T>(
      value: freezed == value
          ? _self.value
          : value // ignore: cast_nullable_to_non_nullable
              as T,
      savedAt: null == savedAt
          ? _self.savedAt
          : savedAt // ignore: cast_nullable_to_non_nullable
              as DateTime,
    ));
  }
}

/// @nodoc
mixin _$TillCache {
  TillCachePart<List<Category>>? get categories;

  /// Up to 500 rows of what is sold, read apart from the grid: no search, no category. A variant
  /// group is one row (`pos_variant.dart`); a copy from before variants has none.
  TillCachePart<List<Product>>? get products;
  TillCachePart<Map<String, num>>? get stock;

  /// The customer picker's first page: no search.
  TillCachePart<List<Contact>>? get customers;
  TillCachePart<Contact>? get defaultCustomer;
  TillCachePart<POSPreferences>? get preferences;

  /// Whether the sales commission add-on was on when last read. Absent is "never read":
  /// the till then treats it as off, so no sales UI shows before a first read answers.
  TillCachePart<bool>? get salesCommission;

  /// The sales picker's first page: no search, filtered offline like [customers].
  TillCachePart<List<Contact>>? get salesPeople;

  /// Whether the activity schedule add-on was on when last read, as [salesCommission]: a till
  /// opened offline keeps its visits button.
  TillCachePart<bool>? get activitySchedule;

  /// The receipt logo as the server last answered it, for one paper width
  /// (`pickReceiptLogo`). A kept null is the server saying there is no logo, which replaces a
  /// logo kept before; an absent part is "never read".
  TillCachePart<POSReceiptLogo?>? get receiptLogo;

  /// Create a copy of TillCache
  /// with the given fields replaced by the non-null parameter values.
  @JsonKey(includeFromJson: false, includeToJson: false)
  @pragma('vm:prefer-inline')
  $TillCacheCopyWith<TillCache> get copyWith =>
      _$TillCacheCopyWithImpl<TillCache>(this as TillCache, _$identity);

  @override
  bool operator ==(Object other) {
    final _this = this as TillCache;
    return identical(this, other) ||
        (other.runtimeType == runtimeType &&
            other is TillCache &&
            (identical(other.categories, _this.categories) ||
                other.categories == _this.categories) &&
            (identical(other.products, _this.products) ||
                other.products == _this.products) &&
            (identical(other.stock, _this.stock) ||
                other.stock == _this.stock) &&
            (identical(other.customers, _this.customers) ||
                other.customers == _this.customers) &&
            (identical(other.defaultCustomer, _this.defaultCustomer) ||
                other.defaultCustomer == _this.defaultCustomer) &&
            (identical(other.preferences, _this.preferences) ||
                other.preferences == _this.preferences) &&
            (identical(other.salesCommission, _this.salesCommission) ||
                other.salesCommission == _this.salesCommission) &&
            (identical(other.salesPeople, _this.salesPeople) ||
                other.salesPeople == _this.salesPeople) &&
            (identical(other.activitySchedule, _this.activitySchedule) ||
                other.activitySchedule == _this.activitySchedule) &&
            (identical(other.receiptLogo, _this.receiptLogo) ||
                other.receiptLogo == _this.receiptLogo));
  }

  @override
  int get hashCode {
    final _this = this as TillCache;
    return Object.hash(
        runtimeType,
        _this.categories,
        _this.products,
        _this.stock,
        _this.customers,
        _this.defaultCustomer,
        _this.preferences,
        _this.salesCommission,
        _this.salesPeople,
        _this.activitySchedule,
        _this.receiptLogo);
  }

  @override
  String toString() {
    final _this = this as TillCache;
    return 'TillCache(categories: ${_this.categories}, products: ${_this.products}, stock: ${_this.stock}, customers: ${_this.customers}, defaultCustomer: ${_this.defaultCustomer}, preferences: ${_this.preferences}, salesCommission: ${_this.salesCommission}, salesPeople: ${_this.salesPeople}, activitySchedule: ${_this.activitySchedule}, receiptLogo: ${_this.receiptLogo})';
  }
}

/// @nodoc
abstract mixin class $TillCacheCopyWith<$Res> {
  factory $TillCacheCopyWith(TillCache value, $Res Function(TillCache) _then) =
      _$TillCacheCopyWithImpl;
  @useResult
  $Res call(
      {TillCachePart<List<Category>>? categories,
      TillCachePart<List<Product>>? products,
      TillCachePart<Map<String, num>>? stock,
      TillCachePart<List<Contact>>? customers,
      TillCachePart<Contact>? defaultCustomer,
      TillCachePart<POSPreferences>? preferences,
      TillCachePart<bool>? salesCommission,
      TillCachePart<List<Contact>>? salesPeople,
      TillCachePart<bool>? activitySchedule,
      TillCachePart<POSReceiptLogo?>? receiptLogo});

  $TillCachePartCopyWith<List<Category>, $Res>? get categories;
  $TillCachePartCopyWith<List<Product>, $Res>? get products;
  $TillCachePartCopyWith<Map<String, num>, $Res>? get stock;
  $TillCachePartCopyWith<List<Contact>, $Res>? get customers;
  $TillCachePartCopyWith<Contact, $Res>? get defaultCustomer;
  $TillCachePartCopyWith<POSPreferences, $Res>? get preferences;
  $TillCachePartCopyWith<bool, $Res>? get salesCommission;
  $TillCachePartCopyWith<List<Contact>, $Res>? get salesPeople;
  $TillCachePartCopyWith<bool, $Res>? get activitySchedule;
  $TillCachePartCopyWith<POSReceiptLogo?, $Res>? get receiptLogo;
}

/// @nodoc
class _$TillCacheCopyWithImpl<$Res> implements $TillCacheCopyWith<$Res> {
  _$TillCacheCopyWithImpl(this._self, this._then);

  final TillCache _self;
  final $Res Function(TillCache) _then;

  /// Create a copy of TillCache
  /// with the given fields replaced by the non-null parameter values.
  @pragma('vm:prefer-inline')
  @override
  $Res call({
    Object? categories = freezed,
    Object? products = freezed,
    Object? stock = freezed,
    Object? customers = freezed,
    Object? defaultCustomer = freezed,
    Object? preferences = freezed,
    Object? salesCommission = freezed,
    Object? salesPeople = freezed,
    Object? activitySchedule = freezed,
    Object? receiptLogo = freezed,
  }) {
    return _then(TillCache(
      categories: freezed == categories
          ? _self.categories
          : categories // ignore: cast_nullable_to_non_nullable
              as TillCachePart<List<Category>>?,
      products: freezed == products
          ? _self.products
          : products // ignore: cast_nullable_to_non_nullable
              as TillCachePart<List<Product>>?,
      stock: freezed == stock
          ? _self.stock
          : stock // ignore: cast_nullable_to_non_nullable
              as TillCachePart<Map<String, num>>?,
      customers: freezed == customers
          ? _self.customers
          : customers // ignore: cast_nullable_to_non_nullable
              as TillCachePart<List<Contact>>?,
      defaultCustomer: freezed == defaultCustomer
          ? _self.defaultCustomer
          : defaultCustomer // ignore: cast_nullable_to_non_nullable
              as TillCachePart<Contact>?,
      preferences: freezed == preferences
          ? _self.preferences
          : preferences // ignore: cast_nullable_to_non_nullable
              as TillCachePart<POSPreferences>?,
      salesCommission: freezed == salesCommission
          ? _self.salesCommission
          : salesCommission // ignore: cast_nullable_to_non_nullable
              as TillCachePart<bool>?,
      salesPeople: freezed == salesPeople
          ? _self.salesPeople
          : salesPeople // ignore: cast_nullable_to_non_nullable
              as TillCachePart<List<Contact>>?,
      activitySchedule: freezed == activitySchedule
          ? _self.activitySchedule
          : activitySchedule // ignore: cast_nullable_to_non_nullable
              as TillCachePart<bool>?,
      receiptLogo: freezed == receiptLogo
          ? _self.receiptLogo
          : receiptLogo // ignore: cast_nullable_to_non_nullable
              as TillCachePart<POSReceiptLogo?>?,
    ));
  }

  /// Create a copy of TillCache
  /// with the given fields replaced by the non-null parameter values.
  @override
  @pragma('vm:prefer-inline')
  $TillCachePartCopyWith<List<Category>, $Res>? get categories {
    if (_self.categories == null) {
      return null;
    }

    return $TillCachePartCopyWith<List<Category>, $Res>(_self.categories!,
        (value) {
      return _then(_self.copyWith(categories: value));
    });
  }

  /// Create a copy of TillCache
  /// with the given fields replaced by the non-null parameter values.
  @override
  @pragma('vm:prefer-inline')
  $TillCachePartCopyWith<List<Product>, $Res>? get products {
    if (_self.products == null) {
      return null;
    }

    return $TillCachePartCopyWith<List<Product>, $Res>(_self.products!,
        (value) {
      return _then(_self.copyWith(products: value));
    });
  }

  /// Create a copy of TillCache
  /// with the given fields replaced by the non-null parameter values.
  @override
  @pragma('vm:prefer-inline')
  $TillCachePartCopyWith<Map<String, num>, $Res>? get stock {
    if (_self.stock == null) {
      return null;
    }

    return $TillCachePartCopyWith<Map<String, num>, $Res>(_self.stock!,
        (value) {
      return _then(_self.copyWith(stock: value));
    });
  }

  /// Create a copy of TillCache
  /// with the given fields replaced by the non-null parameter values.
  @override
  @pragma('vm:prefer-inline')
  $TillCachePartCopyWith<List<Contact>, $Res>? get customers {
    if (_self.customers == null) {
      return null;
    }

    return $TillCachePartCopyWith<List<Contact>, $Res>(_self.customers!,
        (value) {
      return _then(_self.copyWith(customers: value));
    });
  }

  /// Create a copy of TillCache
  /// with the given fields replaced by the non-null parameter values.
  @override
  @pragma('vm:prefer-inline')
  $TillCachePartCopyWith<Contact, $Res>? get defaultCustomer {
    if (_self.defaultCustomer == null) {
      return null;
    }

    return $TillCachePartCopyWith<Contact, $Res>(_self.defaultCustomer!,
        (value) {
      return _then(_self.copyWith(defaultCustomer: value));
    });
  }

  /// Create a copy of TillCache
  /// with the given fields replaced by the non-null parameter values.
  @override
  @pragma('vm:prefer-inline')
  $TillCachePartCopyWith<POSPreferences, $Res>? get preferences {
    if (_self.preferences == null) {
      return null;
    }

    return $TillCachePartCopyWith<POSPreferences, $Res>(_self.preferences!,
        (value) {
      return _then(_self.copyWith(preferences: value));
    });
  }

  /// Create a copy of TillCache
  /// with the given fields replaced by the non-null parameter values.
  @override
  @pragma('vm:prefer-inline')
  $TillCachePartCopyWith<bool, $Res>? get salesCommission {
    if (_self.salesCommission == null) {
      return null;
    }

    return $TillCachePartCopyWith<bool, $Res>(_self.salesCommission!, (value) {
      return _then(_self.copyWith(salesCommission: value));
    });
  }

  /// Create a copy of TillCache
  /// with the given fields replaced by the non-null parameter values.
  @override
  @pragma('vm:prefer-inline')
  $TillCachePartCopyWith<List<Contact>, $Res>? get salesPeople {
    if (_self.salesPeople == null) {
      return null;
    }

    return $TillCachePartCopyWith<List<Contact>, $Res>(_self.salesPeople!,
        (value) {
      return _then(_self.copyWith(salesPeople: value));
    });
  }

  /// Create a copy of TillCache
  /// with the given fields replaced by the non-null parameter values.
  @override
  @pragma('vm:prefer-inline')
  $TillCachePartCopyWith<bool, $Res>? get activitySchedule {
    if (_self.activitySchedule == null) {
      return null;
    }

    return $TillCachePartCopyWith<bool, $Res>(_self.activitySchedule!, (value) {
      return _then(_self.copyWith(activitySchedule: value));
    });
  }

  /// Create a copy of TillCache
  /// with the given fields replaced by the non-null parameter values.
  @override
  @pragma('vm:prefer-inline')
  $TillCachePartCopyWith<POSReceiptLogo?, $Res>? get receiptLogo {
    if (_self.receiptLogo == null) {
      return null;
    }

    return $TillCachePartCopyWith<POSReceiptLogo?, $Res>(_self.receiptLogo!,
        (value) {
      return _then(_self.copyWith(receiptLogo: value));
    });
  }
}

/// Adds pattern-matching-related methods to [TillCache].
extension TillCachePatterns on TillCache {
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
    TResult Function(_TillCache value)? $default, {
    required TResult orElse(),
  }) {
    final _that = this;
    switch (_that) {
      case _TillCache() when $default != null:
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
    TResult Function(_TillCache value) $default,
  ) {
    final _that = this;
    switch (_that) {
      case _TillCache():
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
    TResult? Function(_TillCache value)? $default,
  ) {
    final _that = this;
    switch (_that) {
      case _TillCache() when $default != null:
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
            TillCachePart<List<Category>>? categories,
            TillCachePart<List<Product>>? products,
            TillCachePart<Map<String, num>>? stock,
            TillCachePart<List<Contact>>? customers,
            TillCachePart<Contact>? defaultCustomer,
            TillCachePart<POSPreferences>? preferences,
            TillCachePart<bool>? salesCommission,
            TillCachePart<List<Contact>>? salesPeople,
            TillCachePart<bool>? activitySchedule,
            TillCachePart<POSReceiptLogo?>? receiptLogo)?
        $default, {
    required TResult orElse(),
  }) {
    final _that = this;
    switch (_that) {
      case _TillCache() when $default != null:
        return $default(
            _that.categories,
            _that.products,
            _that.stock,
            _that.customers,
            _that.defaultCustomer,
            _that.preferences,
            _that.salesCommission,
            _that.salesPeople,
            _that.activitySchedule,
            _that.receiptLogo);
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
            TillCachePart<List<Category>>? categories,
            TillCachePart<List<Product>>? products,
            TillCachePart<Map<String, num>>? stock,
            TillCachePart<List<Contact>>? customers,
            TillCachePart<Contact>? defaultCustomer,
            TillCachePart<POSPreferences>? preferences,
            TillCachePart<bool>? salesCommission,
            TillCachePart<List<Contact>>? salesPeople,
            TillCachePart<bool>? activitySchedule,
            TillCachePart<POSReceiptLogo?>? receiptLogo)
        $default,
  ) {
    final _that = this;
    switch (_that) {
      case _TillCache():
        return $default(
            _that.categories,
            _that.products,
            _that.stock,
            _that.customers,
            _that.defaultCustomer,
            _that.preferences,
            _that.salesCommission,
            _that.salesPeople,
            _that.activitySchedule,
            _that.receiptLogo);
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
            TillCachePart<List<Category>>? categories,
            TillCachePart<List<Product>>? products,
            TillCachePart<Map<String, num>>? stock,
            TillCachePart<List<Contact>>? customers,
            TillCachePart<Contact>? defaultCustomer,
            TillCachePart<POSPreferences>? preferences,
            TillCachePart<bool>? salesCommission,
            TillCachePart<List<Contact>>? salesPeople,
            TillCachePart<bool>? activitySchedule,
            TillCachePart<POSReceiptLogo?>? receiptLogo)?
        $default,
  ) {
    final _that = this;
    switch (_that) {
      case _TillCache() when $default != null:
        return $default(
            _that.categories,
            _that.products,
            _that.stock,
            _that.customers,
            _that.defaultCustomer,
            _that.preferences,
            _that.salesCommission,
            _that.salesPeople,
            _that.activitySchedule,
            _that.receiptLogo);
      case _:
        return null;
    }
  }
}

/// @nodoc

class _TillCache extends TillCache {
  const _TillCache(
      {this.categories,
      this.products,
      this.stock,
      this.customers,
      this.defaultCustomer,
      this.preferences,
      this.salesCommission,
      this.salesPeople,
      this.activitySchedule,
      this.receiptLogo})
      : super._();

  @override
  final TillCachePart<List<Category>>? categories;

  /// Up to 500 rows of what is sold, read apart from the grid: no search, no category. A variant
  /// group is one row (`pos_variant.dart`); a copy from before variants has none.
  @override
  final TillCachePart<List<Product>>? products;
  @override
  final TillCachePart<Map<String, num>>? stock;

  /// The customer picker's first page: no search.
  @override
  final TillCachePart<List<Contact>>? customers;
  @override
  final TillCachePart<Contact>? defaultCustomer;
  @override
  final TillCachePart<POSPreferences>? preferences;

  /// Whether the sales commission add-on was on when last read. Absent is "never read":
  /// the till then treats it as off, so no sales UI shows before a first read answers.
  @override
  final TillCachePart<bool>? salesCommission;

  /// The sales picker's first page: no search, filtered offline like [customers].
  @override
  final TillCachePart<List<Contact>>? salesPeople;

  /// Whether the activity schedule add-on was on when last read, as [salesCommission]: a till
  /// opened offline keeps its visits button.
  @override
  final TillCachePart<bool>? activitySchedule;

  /// The receipt logo as the server last answered it, for one paper width
  /// (`pickReceiptLogo`). A kept null is the server saying there is no logo, which replaces a
  /// logo kept before; an absent part is "never read".
  @override
  final TillCachePart<POSReceiptLogo?>? receiptLogo;

  /// Create a copy of TillCache
  /// with the given fields replaced by the non-null parameter values.
  @override
  @JsonKey(includeFromJson: false, includeToJson: false)
  @pragma('vm:prefer-inline')
  _$TillCacheCopyWith<_TillCache> get copyWith =>
      __$TillCacheCopyWithImpl<_TillCache>(this, _$identity);

  @override
  bool operator ==(Object other) {
    return identical(this, other) ||
        (other.runtimeType == runtimeType &&
            other is _TillCache &&
            (identical(other.categories, categories) ||
                other.categories == categories) &&
            (identical(other.products, products) ||
                other.products == products) &&
            (identical(other.stock, stock) || other.stock == stock) &&
            (identical(other.customers, customers) ||
                other.customers == customers) &&
            (identical(other.defaultCustomer, defaultCustomer) ||
                other.defaultCustomer == defaultCustomer) &&
            (identical(other.preferences, preferences) ||
                other.preferences == preferences) &&
            (identical(other.salesCommission, salesCommission) ||
                other.salesCommission == salesCommission) &&
            (identical(other.salesPeople, salesPeople) ||
                other.salesPeople == salesPeople) &&
            (identical(other.activitySchedule, activitySchedule) ||
                other.activitySchedule == activitySchedule) &&
            (identical(other.receiptLogo, receiptLogo) ||
                other.receiptLogo == receiptLogo));
  }

  @override
  int get hashCode {
    return Object.hash(
        runtimeType,
        categories,
        products,
        stock,
        customers,
        defaultCustomer,
        preferences,
        salesCommission,
        salesPeople,
        activitySchedule,
        receiptLogo);
  }

  @override
  String toString() {
    return 'TillCache(categories: $categories, products: $products, stock: $stock, customers: $customers, defaultCustomer: $defaultCustomer, preferences: $preferences, salesCommission: $salesCommission, salesPeople: $salesPeople, activitySchedule: $activitySchedule, receiptLogo: $receiptLogo)';
  }
}

/// @nodoc
abstract mixin class _$TillCacheCopyWith<$Res>
    implements $TillCacheCopyWith<$Res> {
  factory _$TillCacheCopyWith(
          _TillCache value, $Res Function(_TillCache) _then) =
      __$TillCacheCopyWithImpl;
  @override
  @useResult
  $Res call(
      {TillCachePart<List<Category>>? categories,
      TillCachePart<List<Product>>? products,
      TillCachePart<Map<String, num>>? stock,
      TillCachePart<List<Contact>>? customers,
      TillCachePart<Contact>? defaultCustomer,
      TillCachePart<POSPreferences>? preferences,
      TillCachePart<bool>? salesCommission,
      TillCachePart<List<Contact>>? salesPeople,
      TillCachePart<bool>? activitySchedule,
      TillCachePart<POSReceiptLogo?>? receiptLogo});

  @override
  $TillCachePartCopyWith<List<Category>, $Res>? get categories;
  @override
  $TillCachePartCopyWith<List<Product>, $Res>? get products;
  @override
  $TillCachePartCopyWith<Map<String, num>, $Res>? get stock;
  @override
  $TillCachePartCopyWith<List<Contact>, $Res>? get customers;
  @override
  $TillCachePartCopyWith<Contact, $Res>? get defaultCustomer;
  @override
  $TillCachePartCopyWith<POSPreferences, $Res>? get preferences;
  @override
  $TillCachePartCopyWith<bool, $Res>? get salesCommission;
  @override
  $TillCachePartCopyWith<List<Contact>, $Res>? get salesPeople;
  @override
  $TillCachePartCopyWith<bool, $Res>? get activitySchedule;
  @override
  $TillCachePartCopyWith<POSReceiptLogo?, $Res>? get receiptLogo;
}

/// @nodoc
class __$TillCacheCopyWithImpl<$Res> implements _$TillCacheCopyWith<$Res> {
  __$TillCacheCopyWithImpl(this._self, this._then);

  final _TillCache _self;
  final $Res Function(_TillCache) _then;

  /// Create a copy of TillCache
  /// with the given fields replaced by the non-null parameter values.
  @override
  @pragma('vm:prefer-inline')
  $Res call({
    Object? categories = freezed,
    Object? products = freezed,
    Object? stock = freezed,
    Object? customers = freezed,
    Object? defaultCustomer = freezed,
    Object? preferences = freezed,
    Object? salesCommission = freezed,
    Object? salesPeople = freezed,
    Object? activitySchedule = freezed,
    Object? receiptLogo = freezed,
  }) {
    return _then(_TillCache(
      categories: freezed == categories
          ? _self.categories
          : categories // ignore: cast_nullable_to_non_nullable
              as TillCachePart<List<Category>>?,
      products: freezed == products
          ? _self.products
          : products // ignore: cast_nullable_to_non_nullable
              as TillCachePart<List<Product>>?,
      stock: freezed == stock
          ? _self.stock
          : stock // ignore: cast_nullable_to_non_nullable
              as TillCachePart<Map<String, num>>?,
      customers: freezed == customers
          ? _self.customers
          : customers // ignore: cast_nullable_to_non_nullable
              as TillCachePart<List<Contact>>?,
      defaultCustomer: freezed == defaultCustomer
          ? _self.defaultCustomer
          : defaultCustomer // ignore: cast_nullable_to_non_nullable
              as TillCachePart<Contact>?,
      preferences: freezed == preferences
          ? _self.preferences
          : preferences // ignore: cast_nullable_to_non_nullable
              as TillCachePart<POSPreferences>?,
      salesCommission: freezed == salesCommission
          ? _self.salesCommission
          : salesCommission // ignore: cast_nullable_to_non_nullable
              as TillCachePart<bool>?,
      salesPeople: freezed == salesPeople
          ? _self.salesPeople
          : salesPeople // ignore: cast_nullable_to_non_nullable
              as TillCachePart<List<Contact>>?,
      activitySchedule: freezed == activitySchedule
          ? _self.activitySchedule
          : activitySchedule // ignore: cast_nullable_to_non_nullable
              as TillCachePart<bool>?,
      receiptLogo: freezed == receiptLogo
          ? _self.receiptLogo
          : receiptLogo // ignore: cast_nullable_to_non_nullable
              as TillCachePart<POSReceiptLogo?>?,
    ));
  }

  /// Create a copy of TillCache
  /// with the given fields replaced by the non-null parameter values.
  @override
  @pragma('vm:prefer-inline')
  $TillCachePartCopyWith<List<Category>, $Res>? get categories {
    if (_self.categories == null) {
      return null;
    }

    return $TillCachePartCopyWith<List<Category>, $Res>(_self.categories!,
        (value) {
      return _then(_self.copyWith(categories: value));
    });
  }

  /// Create a copy of TillCache
  /// with the given fields replaced by the non-null parameter values.
  @override
  @pragma('vm:prefer-inline')
  $TillCachePartCopyWith<List<Product>, $Res>? get products {
    if (_self.products == null) {
      return null;
    }

    return $TillCachePartCopyWith<List<Product>, $Res>(_self.products!,
        (value) {
      return _then(_self.copyWith(products: value));
    });
  }

  /// Create a copy of TillCache
  /// with the given fields replaced by the non-null parameter values.
  @override
  @pragma('vm:prefer-inline')
  $TillCachePartCopyWith<Map<String, num>, $Res>? get stock {
    if (_self.stock == null) {
      return null;
    }

    return $TillCachePartCopyWith<Map<String, num>, $Res>(_self.stock!,
        (value) {
      return _then(_self.copyWith(stock: value));
    });
  }

  /// Create a copy of TillCache
  /// with the given fields replaced by the non-null parameter values.
  @override
  @pragma('vm:prefer-inline')
  $TillCachePartCopyWith<List<Contact>, $Res>? get customers {
    if (_self.customers == null) {
      return null;
    }

    return $TillCachePartCopyWith<List<Contact>, $Res>(_self.customers!,
        (value) {
      return _then(_self.copyWith(customers: value));
    });
  }

  /// Create a copy of TillCache
  /// with the given fields replaced by the non-null parameter values.
  @override
  @pragma('vm:prefer-inline')
  $TillCachePartCopyWith<Contact, $Res>? get defaultCustomer {
    if (_self.defaultCustomer == null) {
      return null;
    }

    return $TillCachePartCopyWith<Contact, $Res>(_self.defaultCustomer!,
        (value) {
      return _then(_self.copyWith(defaultCustomer: value));
    });
  }

  /// Create a copy of TillCache
  /// with the given fields replaced by the non-null parameter values.
  @override
  @pragma('vm:prefer-inline')
  $TillCachePartCopyWith<POSPreferences, $Res>? get preferences {
    if (_self.preferences == null) {
      return null;
    }

    return $TillCachePartCopyWith<POSPreferences, $Res>(_self.preferences!,
        (value) {
      return _then(_self.copyWith(preferences: value));
    });
  }

  /// Create a copy of TillCache
  /// with the given fields replaced by the non-null parameter values.
  @override
  @pragma('vm:prefer-inline')
  $TillCachePartCopyWith<bool, $Res>? get salesCommission {
    if (_self.salesCommission == null) {
      return null;
    }

    return $TillCachePartCopyWith<bool, $Res>(_self.salesCommission!, (value) {
      return _then(_self.copyWith(salesCommission: value));
    });
  }

  /// Create a copy of TillCache
  /// with the given fields replaced by the non-null parameter values.
  @override
  @pragma('vm:prefer-inline')
  $TillCachePartCopyWith<List<Contact>, $Res>? get salesPeople {
    if (_self.salesPeople == null) {
      return null;
    }

    return $TillCachePartCopyWith<List<Contact>, $Res>(_self.salesPeople!,
        (value) {
      return _then(_self.copyWith(salesPeople: value));
    });
  }

  /// Create a copy of TillCache
  /// with the given fields replaced by the non-null parameter values.
  @override
  @pragma('vm:prefer-inline')
  $TillCachePartCopyWith<bool, $Res>? get activitySchedule {
    if (_self.activitySchedule == null) {
      return null;
    }

    return $TillCachePartCopyWith<bool, $Res>(_self.activitySchedule!, (value) {
      return _then(_self.copyWith(activitySchedule: value));
    });
  }

  /// Create a copy of TillCache
  /// with the given fields replaced by the non-null parameter values.
  @override
  @pragma('vm:prefer-inline')
  $TillCachePartCopyWith<POSReceiptLogo?, $Res>? get receiptLogo {
    if (_self.receiptLogo == null) {
      return null;
    }

    return $TillCachePartCopyWith<POSReceiptLogo?, $Res>(_self.receiptLogo!,
        (value) {
      return _then(_self.copyWith(receiptLogo: value));
    });
  }
}

/// @nodoc
mixin _$KeptShiftContext {
  POSShift? get shift;
  POSPreferences get preferences;
  DateTime get savedAt;

  /// Create a copy of KeptShiftContext
  /// with the given fields replaced by the non-null parameter values.
  @JsonKey(includeFromJson: false, includeToJson: false)
  @pragma('vm:prefer-inline')
  $KeptShiftContextCopyWith<KeptShiftContext> get copyWith =>
      _$KeptShiftContextCopyWithImpl<KeptShiftContext>(
          this as KeptShiftContext, _$identity);

  @override
  bool operator ==(Object other) {
    final _this = this as KeptShiftContext;
    return identical(this, other) ||
        (other.runtimeType == runtimeType &&
            other is KeptShiftContext &&
            (identical(other.shift, _this.shift) ||
                other.shift == _this.shift) &&
            (identical(other.preferences, _this.preferences) ||
                other.preferences == _this.preferences) &&
            (identical(other.savedAt, _this.savedAt) ||
                other.savedAt == _this.savedAt));
  }

  @override
  int get hashCode {
    final _this = this as KeptShiftContext;
    return Object.hash(
        runtimeType, _this.shift, _this.preferences, _this.savedAt);
  }

  @override
  String toString() {
    final _this = this as KeptShiftContext;
    return 'KeptShiftContext(shift: ${_this.shift}, preferences: ${_this.preferences}, savedAt: ${_this.savedAt})';
  }
}

/// @nodoc
abstract mixin class $KeptShiftContextCopyWith<$Res> {
  factory $KeptShiftContextCopyWith(
          KeptShiftContext value, $Res Function(KeptShiftContext) _then) =
      _$KeptShiftContextCopyWithImpl;
  @useResult
  $Res call({POSShift? shift, POSPreferences preferences, DateTime savedAt});

  $POSShiftCopyWith<$Res>? get shift;
  $POSPreferencesCopyWith<$Res> get preferences;
}

/// @nodoc
class _$KeptShiftContextCopyWithImpl<$Res>
    implements $KeptShiftContextCopyWith<$Res> {
  _$KeptShiftContextCopyWithImpl(this._self, this._then);

  final KeptShiftContext _self;
  final $Res Function(KeptShiftContext) _then;

  /// Create a copy of KeptShiftContext
  /// with the given fields replaced by the non-null parameter values.
  @pragma('vm:prefer-inline')
  @override
  $Res call({
    Object? shift = freezed,
    Object? preferences = null,
    Object? savedAt = null,
  }) {
    return _then(KeptShiftContext(
      shift: freezed == shift
          ? _self.shift
          : shift // ignore: cast_nullable_to_non_nullable
              as POSShift?,
      preferences: null == preferences
          ? _self.preferences
          : preferences // ignore: cast_nullable_to_non_nullable
              as POSPreferences,
      savedAt: null == savedAt
          ? _self.savedAt
          : savedAt // ignore: cast_nullable_to_non_nullable
              as DateTime,
    ));
  }

  /// Create a copy of KeptShiftContext
  /// with the given fields replaced by the non-null parameter values.
  @override
  @pragma('vm:prefer-inline')
  $POSShiftCopyWith<$Res>? get shift {
    if (_self.shift == null) {
      return null;
    }

    return $POSShiftCopyWith<$Res>(_self.shift!, (value) {
      return _then(_self.copyWith(shift: value));
    });
  }

  /// Create a copy of KeptShiftContext
  /// with the given fields replaced by the non-null parameter values.
  @override
  @pragma('vm:prefer-inline')
  $POSPreferencesCopyWith<$Res> get preferences {
    return $POSPreferencesCopyWith<$Res>(_self.preferences, (value) {
      return _then(_self.copyWith(preferences: value));
    });
  }
}

/// Adds pattern-matching-related methods to [KeptShiftContext].
extension KeptShiftContextPatterns on KeptShiftContext {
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
    TResult Function(_KeptShiftContext value)? $default, {
    required TResult orElse(),
  }) {
    final _that = this;
    switch (_that) {
      case _KeptShiftContext() when $default != null:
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
    TResult Function(_KeptShiftContext value) $default,
  ) {
    final _that = this;
    switch (_that) {
      case _KeptShiftContext():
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
    TResult? Function(_KeptShiftContext value)? $default,
  ) {
    final _that = this;
    switch (_that) {
      case _KeptShiftContext() when $default != null:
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
            POSShift? shift, POSPreferences preferences, DateTime savedAt)?
        $default, {
    required TResult orElse(),
  }) {
    final _that = this;
    switch (_that) {
      case _KeptShiftContext() when $default != null:
        return $default(_that.shift, _that.preferences, _that.savedAt);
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
            POSShift? shift, POSPreferences preferences, DateTime savedAt)
        $default,
  ) {
    final _that = this;
    switch (_that) {
      case _KeptShiftContext():
        return $default(_that.shift, _that.preferences, _that.savedAt);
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
            POSShift? shift, POSPreferences preferences, DateTime savedAt)?
        $default,
  ) {
    final _that = this;
    switch (_that) {
      case _KeptShiftContext() when $default != null:
        return $default(_that.shift, _that.preferences, _that.savedAt);
      case _:
        return null;
    }
  }
}

/// @nodoc

class _KeptShiftContext implements KeptShiftContext {
  const _KeptShiftContext(
      {this.shift, required this.preferences, required this.savedAt});

  @override
  final POSShift? shift;
  @override
  final POSPreferences preferences;
  @override
  final DateTime savedAt;

  /// Create a copy of KeptShiftContext
  /// with the given fields replaced by the non-null parameter values.
  @override
  @JsonKey(includeFromJson: false, includeToJson: false)
  @pragma('vm:prefer-inline')
  _$KeptShiftContextCopyWith<_KeptShiftContext> get copyWith =>
      __$KeptShiftContextCopyWithImpl<_KeptShiftContext>(this, _$identity);

  @override
  bool operator ==(Object other) {
    return identical(this, other) ||
        (other.runtimeType == runtimeType &&
            other is _KeptShiftContext &&
            (identical(other.shift, shift) || other.shift == shift) &&
            (identical(other.preferences, preferences) ||
                other.preferences == preferences) &&
            (identical(other.savedAt, savedAt) || other.savedAt == savedAt));
  }

  @override
  int get hashCode {
    return Object.hash(runtimeType, shift, preferences, savedAt);
  }

  @override
  String toString() {
    return 'KeptShiftContext(shift: $shift, preferences: $preferences, savedAt: $savedAt)';
  }
}

/// @nodoc
abstract mixin class _$KeptShiftContextCopyWith<$Res>
    implements $KeptShiftContextCopyWith<$Res> {
  factory _$KeptShiftContextCopyWith(
          _KeptShiftContext value, $Res Function(_KeptShiftContext) _then) =
      __$KeptShiftContextCopyWithImpl;
  @override
  @useResult
  $Res call({POSShift? shift, POSPreferences preferences, DateTime savedAt});

  @override
  $POSShiftCopyWith<$Res>? get shift;
  @override
  $POSPreferencesCopyWith<$Res> get preferences;
}

/// @nodoc
class __$KeptShiftContextCopyWithImpl<$Res>
    implements _$KeptShiftContextCopyWith<$Res> {
  __$KeptShiftContextCopyWithImpl(this._self, this._then);

  final _KeptShiftContext _self;
  final $Res Function(_KeptShiftContext) _then;

  /// Create a copy of KeptShiftContext
  /// with the given fields replaced by the non-null parameter values.
  @override
  @pragma('vm:prefer-inline')
  $Res call({
    Object? shift = freezed,
    Object? preferences = null,
    Object? savedAt = null,
  }) {
    return _then(_KeptShiftContext(
      shift: freezed == shift
          ? _self.shift
          : shift // ignore: cast_nullable_to_non_nullable
              as POSShift?,
      preferences: null == preferences
          ? _self.preferences
          : preferences // ignore: cast_nullable_to_non_nullable
              as POSPreferences,
      savedAt: null == savedAt
          ? _self.savedAt
          : savedAt // ignore: cast_nullable_to_non_nullable
              as DateTime,
    ));
  }

  /// Create a copy of KeptShiftContext
  /// with the given fields replaced by the non-null parameter values.
  @override
  @pragma('vm:prefer-inline')
  $POSShiftCopyWith<$Res>? get shift {
    if (_self.shift == null) {
      return null;
    }

    return $POSShiftCopyWith<$Res>(_self.shift!, (value) {
      return _then(_self.copyWith(shift: value));
    });
  }

  /// Create a copy of KeptShiftContext
  /// with the given fields replaced by the non-null parameter values.
  @override
  @pragma('vm:prefer-inline')
  $POSPreferencesCopyWith<$Res> get preferences {
    return $POSPreferencesCopyWith<$Res>(_self.preferences, (value) {
      return _then(_self.copyWith(preferences: value));
    });
  }
}

// dart format on
