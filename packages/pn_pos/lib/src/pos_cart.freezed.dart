// GENERATED CODE - DO NOT MODIFY BY HAND
// coverage:ignore-file
// ignore_for_file: type=lint, type=warning, deprecated_member_use, deprecated_member_use_from_same_package
// ignore_for_file: unused_element, deprecated_member_use, deprecated_member_use_from_same_package, use_function_type_syntax_for_parameters, unnecessary_const, avoid_init_to_null, invalid_override_different_default_values_named, prefer_expression_function_bodies, annotate_overrides, invalid_annotation_target, unnecessary_question_mark

part of 'pos_cart.dart';

// **************************************************************************
// FreezedGenerator
// **************************************************************************

// GENERATED CODE - DO NOT MODIFY BY HAND
// dart format off
T _$identity<T>(T value) => value;

/// @nodoc
mixin _$AppliedLinePromo {
  @JsonKey(name: 'promotion_id')
  String get promotionId;
  String get name;

  /// The step placed on this line ("10", "#15000").
  String get formula;
  int get sequence;
  @JsonKey(name: 'discount_amount')
  num get discountAmount;

  /// false: the line gets no starting discount, no cashier discount and no share of the bill
  /// discount.
  @JsonKey(name: 'allow_other_discounts')
  bool get allowOtherDiscounts;

  /// Create a copy of AppliedLinePromo
  /// with the given fields replaced by the non-null parameter values.
  @JsonKey(includeFromJson: false, includeToJson: false)
  @pragma('vm:prefer-inline')
  $AppliedLinePromoCopyWith<AppliedLinePromo> get copyWith =>
      _$AppliedLinePromoCopyWithImpl<AppliedLinePromo>(
          this as AppliedLinePromo, _$identity);

  /// Serializes this AppliedLinePromo to a JSON map.
  Map<String, dynamic> toJson();

  @override
  bool operator ==(Object other) {
    final _this = this as AppliedLinePromo;
    return identical(this, other) ||
        (other.runtimeType == runtimeType &&
            other is AppliedLinePromo &&
            (identical(other.promotionId, _this.promotionId) ||
                other.promotionId == _this.promotionId) &&
            (identical(other.name, _this.name) || other.name == _this.name) &&
            (identical(other.formula, _this.formula) ||
                other.formula == _this.formula) &&
            (identical(other.sequence, _this.sequence) ||
                other.sequence == _this.sequence) &&
            (identical(other.discountAmount, _this.discountAmount) ||
                other.discountAmount == _this.discountAmount) &&
            (identical(other.allowOtherDiscounts, _this.allowOtherDiscounts) ||
                other.allowOtherDiscounts == _this.allowOtherDiscounts));
  }

  @JsonKey(includeFromJson: false, includeToJson: false)
  @override
  int get hashCode {
    final _this = this as AppliedLinePromo;
    return Object.hash(
        runtimeType,
        _this.promotionId,
        _this.name,
        _this.formula,
        _this.sequence,
        _this.discountAmount,
        _this.allowOtherDiscounts);
  }

  @override
  String toString() {
    final _this = this as AppliedLinePromo;
    return 'AppliedLinePromo(promotionId: ${_this.promotionId}, name: ${_this.name}, formula: ${_this.formula}, sequence: ${_this.sequence}, discountAmount: ${_this.discountAmount}, allowOtherDiscounts: ${_this.allowOtherDiscounts})';
  }
}

/// @nodoc
abstract mixin class $AppliedLinePromoCopyWith<$Res> {
  factory $AppliedLinePromoCopyWith(
          AppliedLinePromo value, $Res Function(AppliedLinePromo) _then) =
      _$AppliedLinePromoCopyWithImpl;
  @useResult
  $Res call(
      {@JsonKey(name: 'promotion_id') String promotionId,
      String name,
      String formula,
      int sequence,
      @JsonKey(name: 'discount_amount') num discountAmount,
      @JsonKey(name: 'allow_other_discounts') bool allowOtherDiscounts});
}

/// @nodoc
class _$AppliedLinePromoCopyWithImpl<$Res>
    implements $AppliedLinePromoCopyWith<$Res> {
  _$AppliedLinePromoCopyWithImpl(this._self, this._then);

  final AppliedLinePromo _self;
  final $Res Function(AppliedLinePromo) _then;

  /// Create a copy of AppliedLinePromo
  /// with the given fields replaced by the non-null parameter values.
  @pragma('vm:prefer-inline')
  @override
  $Res call({
    Object? promotionId = null,
    Object? name = null,
    Object? formula = null,
    Object? sequence = null,
    Object? discountAmount = null,
    Object? allowOtherDiscounts = null,
  }) {
    return _then(AppliedLinePromo(
      promotionId: null == promotionId
          ? _self.promotionId
          : promotionId // ignore: cast_nullable_to_non_nullable
              as String,
      name: null == name
          ? _self.name
          : name // ignore: cast_nullable_to_non_nullable
              as String,
      formula: null == formula
          ? _self.formula
          : formula // ignore: cast_nullable_to_non_nullable
              as String,
      sequence: null == sequence
          ? _self.sequence
          : sequence // ignore: cast_nullable_to_non_nullable
              as int,
      discountAmount: null == discountAmount
          ? _self.discountAmount
          : discountAmount // ignore: cast_nullable_to_non_nullable
              as num,
      allowOtherDiscounts: null == allowOtherDiscounts
          ? _self.allowOtherDiscounts
          : allowOtherDiscounts // ignore: cast_nullable_to_non_nullable
              as bool,
    ));
  }
}

/// Adds pattern-matching-related methods to [AppliedLinePromo].
extension AppliedLinePromoPatterns on AppliedLinePromo {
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
    TResult Function(_AppliedLinePromo value)? $default, {
    required TResult orElse(),
  }) {
    final _that = this;
    switch (_that) {
      case _AppliedLinePromo() when $default != null:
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
    TResult Function(_AppliedLinePromo value) $default,
  ) {
    final _that = this;
    switch (_that) {
      case _AppliedLinePromo():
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
    TResult? Function(_AppliedLinePromo value)? $default,
  ) {
    final _that = this;
    switch (_that) {
      case _AppliedLinePromo() when $default != null:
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
            @JsonKey(name: 'promotion_id') String promotionId,
            String name,
            String formula,
            int sequence,
            @JsonKey(name: 'discount_amount') num discountAmount,
            @JsonKey(name: 'allow_other_discounts') bool allowOtherDiscounts)?
        $default, {
    required TResult orElse(),
  }) {
    final _that = this;
    switch (_that) {
      case _AppliedLinePromo() when $default != null:
        return $default(_that.promotionId, _that.name, _that.formula,
            _that.sequence, _that.discountAmount, _that.allowOtherDiscounts);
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
            @JsonKey(name: 'promotion_id') String promotionId,
            String name,
            String formula,
            int sequence,
            @JsonKey(name: 'discount_amount') num discountAmount,
            @JsonKey(name: 'allow_other_discounts') bool allowOtherDiscounts)
        $default,
  ) {
    final _that = this;
    switch (_that) {
      case _AppliedLinePromo():
        return $default(_that.promotionId, _that.name, _that.formula,
            _that.sequence, _that.discountAmount, _that.allowOtherDiscounts);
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
            @JsonKey(name: 'promotion_id') String promotionId,
            String name,
            String formula,
            int sequence,
            @JsonKey(name: 'discount_amount') num discountAmount,
            @JsonKey(name: 'allow_other_discounts') bool allowOtherDiscounts)?
        $default,
  ) {
    final _that = this;
    switch (_that) {
      case _AppliedLinePromo() when $default != null:
        return $default(_that.promotionId, _that.name, _that.formula,
            _that.sequence, _that.discountAmount, _that.allowOtherDiscounts);
      case _:
        return null;
    }
  }
}

/// @nodoc
@JsonSerializable()
class _AppliedLinePromo implements AppliedLinePromo {
  const _AppliedLinePromo(
      {@JsonKey(name: 'promotion_id') required this.promotionId,
      required this.name,
      required this.formula,
      required this.sequence,
      @JsonKey(name: 'discount_amount') required this.discountAmount,
      @JsonKey(name: 'allow_other_discounts')
      required this.allowOtherDiscounts});
  factory _AppliedLinePromo.fromJson(Map<String, dynamic> json) =>
      _$AppliedLinePromoFromJson(json);

  @override
  @JsonKey(name: 'promotion_id')
  final String promotionId;
  @override
  final String name;

  /// The step placed on this line ("10", "#15000").
  @override
  final String formula;
  @override
  final int sequence;
  @override
  @JsonKey(name: 'discount_amount')
  final num discountAmount;

  /// false: the line gets no starting discount, no cashier discount and no share of the bill
  /// discount.
  @override
  @JsonKey(name: 'allow_other_discounts')
  final bool allowOtherDiscounts;

  /// Create a copy of AppliedLinePromo
  /// with the given fields replaced by the non-null parameter values.
  @override
  @JsonKey(includeFromJson: false, includeToJson: false)
  @pragma('vm:prefer-inline')
  _$AppliedLinePromoCopyWith<_AppliedLinePromo> get copyWith =>
      __$AppliedLinePromoCopyWithImpl<_AppliedLinePromo>(this, _$identity);

  @override
  Map<String, dynamic> toJson() {
    return _$AppliedLinePromoToJson(
      this,
    );
  }

  @override
  bool operator ==(Object other) {
    return identical(this, other) ||
        (other.runtimeType == runtimeType &&
            other is _AppliedLinePromo &&
            (identical(other.promotionId, promotionId) ||
                other.promotionId == promotionId) &&
            (identical(other.name, name) || other.name == name) &&
            (identical(other.formula, formula) || other.formula == formula) &&
            (identical(other.sequence, sequence) ||
                other.sequence == sequence) &&
            (identical(other.discountAmount, discountAmount) ||
                other.discountAmount == discountAmount) &&
            (identical(other.allowOtherDiscounts, allowOtherDiscounts) ||
                other.allowOtherDiscounts == allowOtherDiscounts));
  }

  @JsonKey(includeFromJson: false, includeToJson: false)
  @override
  int get hashCode {
    return Object.hash(runtimeType, promotionId, name, formula, sequence,
        discountAmount, allowOtherDiscounts);
  }

  @override
  String toString() {
    return 'AppliedLinePromo(promotionId: $promotionId, name: $name, formula: $formula, sequence: $sequence, discountAmount: $discountAmount, allowOtherDiscounts: $allowOtherDiscounts)';
  }
}

/// @nodoc
abstract mixin class _$AppliedLinePromoCopyWith<$Res>
    implements $AppliedLinePromoCopyWith<$Res> {
  factory _$AppliedLinePromoCopyWith(
          _AppliedLinePromo value, $Res Function(_AppliedLinePromo) _then) =
      __$AppliedLinePromoCopyWithImpl;
  @override
  @useResult
  $Res call(
      {@JsonKey(name: 'promotion_id') String promotionId,
      String name,
      String formula,
      int sequence,
      @JsonKey(name: 'discount_amount') num discountAmount,
      @JsonKey(name: 'allow_other_discounts') bool allowOtherDiscounts});
}

/// @nodoc
class __$AppliedLinePromoCopyWithImpl<$Res>
    implements _$AppliedLinePromoCopyWith<$Res> {
  __$AppliedLinePromoCopyWithImpl(this._self, this._then);

  final _AppliedLinePromo _self;
  final $Res Function(_AppliedLinePromo) _then;

  /// Create a copy of AppliedLinePromo
  /// with the given fields replaced by the non-null parameter values.
  @override
  @pragma('vm:prefer-inline')
  $Res call({
    Object? promotionId = null,
    Object? name = null,
    Object? formula = null,
    Object? sequence = null,
    Object? discountAmount = null,
    Object? allowOtherDiscounts = null,
  }) {
    return _then(_AppliedLinePromo(
      promotionId: null == promotionId
          ? _self.promotionId
          : promotionId // ignore: cast_nullable_to_non_nullable
              as String,
      name: null == name
          ? _self.name
          : name // ignore: cast_nullable_to_non_nullable
              as String,
      formula: null == formula
          ? _self.formula
          : formula // ignore: cast_nullable_to_non_nullable
              as String,
      sequence: null == sequence
          ? _self.sequence
          : sequence // ignore: cast_nullable_to_non_nullable
              as int,
      discountAmount: null == discountAmount
          ? _self.discountAmount
          : discountAmount // ignore: cast_nullable_to_non_nullable
              as num,
      allowOtherDiscounts: null == allowOtherDiscounts
          ? _self.allowOtherDiscounts
          : allowOtherDiscounts // ignore: cast_nullable_to_non_nullable
              as bool,
    ));
  }
}

/// @nodoc
mixin _$LineInitialDiscount {
  String get formula;
  POSInitialDiscountSource get source;
  String get label;

  /// Create a copy of LineInitialDiscount
  /// with the given fields replaced by the non-null parameter values.
  @JsonKey(includeFromJson: false, includeToJson: false)
  @pragma('vm:prefer-inline')
  $LineInitialDiscountCopyWith<LineInitialDiscount> get copyWith =>
      _$LineInitialDiscountCopyWithImpl<LineInitialDiscount>(
          this as LineInitialDiscount, _$identity);

  /// Serializes this LineInitialDiscount to a JSON map.
  Map<String, dynamic> toJson();

  @override
  bool operator ==(Object other) {
    final _this = this as LineInitialDiscount;
    return identical(this, other) ||
        (other.runtimeType == runtimeType &&
            other is LineInitialDiscount &&
            (identical(other.formula, _this.formula) ||
                other.formula == _this.formula) &&
            (identical(other.source, _this.source) ||
                other.source == _this.source) &&
            (identical(other.label, _this.label) ||
                other.label == _this.label));
  }

  @JsonKey(includeFromJson: false, includeToJson: false)
  @override
  int get hashCode {
    final _this = this as LineInitialDiscount;
    return Object.hash(runtimeType, _this.formula, _this.source, _this.label);
  }

  @override
  String toString() {
    final _this = this as LineInitialDiscount;
    return 'LineInitialDiscount(formula: ${_this.formula}, source: ${_this.source}, label: ${_this.label})';
  }
}

/// @nodoc
abstract mixin class $LineInitialDiscountCopyWith<$Res> {
  factory $LineInitialDiscountCopyWith(
          LineInitialDiscount value, $Res Function(LineInitialDiscount) _then) =
      _$LineInitialDiscountCopyWithImpl;
  @useResult
  $Res call({String formula, POSInitialDiscountSource source, String label});
}

/// @nodoc
class _$LineInitialDiscountCopyWithImpl<$Res>
    implements $LineInitialDiscountCopyWith<$Res> {
  _$LineInitialDiscountCopyWithImpl(this._self, this._then);

  final LineInitialDiscount _self;
  final $Res Function(LineInitialDiscount) _then;

  /// Create a copy of LineInitialDiscount
  /// with the given fields replaced by the non-null parameter values.
  @pragma('vm:prefer-inline')
  @override
  $Res call({
    Object? formula = null,
    Object? source = null,
    Object? label = null,
  }) {
    return _then(LineInitialDiscount(
      formula: null == formula
          ? _self.formula
          : formula // ignore: cast_nullable_to_non_nullable
              as String,
      source: null == source
          ? _self.source
          : source // ignore: cast_nullable_to_non_nullable
              as POSInitialDiscountSource,
      label: null == label
          ? _self.label
          : label // ignore: cast_nullable_to_non_nullable
              as String,
    ));
  }
}

/// Adds pattern-matching-related methods to [LineInitialDiscount].
extension LineInitialDiscountPatterns on LineInitialDiscount {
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
    TResult Function(_LineInitialDiscount value)? $default, {
    required TResult orElse(),
  }) {
    final _that = this;
    switch (_that) {
      case _LineInitialDiscount() when $default != null:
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
    TResult Function(_LineInitialDiscount value) $default,
  ) {
    final _that = this;
    switch (_that) {
      case _LineInitialDiscount():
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
    TResult? Function(_LineInitialDiscount value)? $default,
  ) {
    final _that = this;
    switch (_that) {
      case _LineInitialDiscount() when $default != null:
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
            String formula, POSInitialDiscountSource source, String label)?
        $default, {
    required TResult orElse(),
  }) {
    final _that = this;
    switch (_that) {
      case _LineInitialDiscount() when $default != null:
        return $default(_that.formula, _that.source, _that.label);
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
            String formula, POSInitialDiscountSource source, String label)
        $default,
  ) {
    final _that = this;
    switch (_that) {
      case _LineInitialDiscount():
        return $default(_that.formula, _that.source, _that.label);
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
            String formula, POSInitialDiscountSource source, String label)?
        $default,
  ) {
    final _that = this;
    switch (_that) {
      case _LineInitialDiscount() when $default != null:
        return $default(_that.formula, _that.source, _that.label);
      case _:
        return null;
    }
  }
}

/// @nodoc
@JsonSerializable()
class _LineInitialDiscount implements LineInitialDiscount {
  const _LineInitialDiscount(
      {required this.formula, required this.source, required this.label});
  factory _LineInitialDiscount.fromJson(Map<String, dynamic> json) =>
      _$LineInitialDiscountFromJson(json);

  @override
  final String formula;
  @override
  final POSInitialDiscountSource source;
  @override
  final String label;

  /// Create a copy of LineInitialDiscount
  /// with the given fields replaced by the non-null parameter values.
  @override
  @JsonKey(includeFromJson: false, includeToJson: false)
  @pragma('vm:prefer-inline')
  _$LineInitialDiscountCopyWith<_LineInitialDiscount> get copyWith =>
      __$LineInitialDiscountCopyWithImpl<_LineInitialDiscount>(
          this, _$identity);

  @override
  Map<String, dynamic> toJson() {
    return _$LineInitialDiscountToJson(
      this,
    );
  }

  @override
  bool operator ==(Object other) {
    return identical(this, other) ||
        (other.runtimeType == runtimeType &&
            other is _LineInitialDiscount &&
            (identical(other.formula, formula) || other.formula == formula) &&
            (identical(other.source, source) || other.source == source) &&
            (identical(other.label, label) || other.label == label));
  }

  @JsonKey(includeFromJson: false, includeToJson: false)
  @override
  int get hashCode {
    return Object.hash(runtimeType, formula, source, label);
  }

  @override
  String toString() {
    return 'LineInitialDiscount(formula: $formula, source: $source, label: $label)';
  }
}

/// @nodoc
abstract mixin class _$LineInitialDiscountCopyWith<$Res>
    implements $LineInitialDiscountCopyWith<$Res> {
  factory _$LineInitialDiscountCopyWith(_LineInitialDiscount value,
          $Res Function(_LineInitialDiscount) _then) =
      __$LineInitialDiscountCopyWithImpl;
  @override
  @useResult
  $Res call({String formula, POSInitialDiscountSource source, String label});
}

/// @nodoc
class __$LineInitialDiscountCopyWithImpl<$Res>
    implements _$LineInitialDiscountCopyWith<$Res> {
  __$LineInitialDiscountCopyWithImpl(this._self, this._then);

  final _LineInitialDiscount _self;
  final $Res Function(_LineInitialDiscount) _then;

  /// Create a copy of LineInitialDiscount
  /// with the given fields replaced by the non-null parameter values.
  @override
  @pragma('vm:prefer-inline')
  $Res call({
    Object? formula = null,
    Object? source = null,
    Object? label = null,
  }) {
    return _then(_LineInitialDiscount(
      formula: null == formula
          ? _self.formula
          : formula // ignore: cast_nullable_to_non_nullable
              as String,
      source: null == source
          ? _self.source
          : source // ignore: cast_nullable_to_non_nullable
              as POSInitialDiscountSource,
      label: null == label
          ? _self.label
          : label // ignore: cast_nullable_to_non_nullable
              as String,
    ));
  }
}

/// @nodoc
mixin _$CartDiscountOverride {
  POSDiscountOverrideKind get kind;
  @JsonKey(name: 'line_id')
  String? get lineId;
  @JsonKey(name: 'promotion_id')
  String? get promotionId;
  String? get before;
  String? get after;

  /// Create a copy of CartDiscountOverride
  /// with the given fields replaced by the non-null parameter values.
  @JsonKey(includeFromJson: false, includeToJson: false)
  @pragma('vm:prefer-inline')
  $CartDiscountOverrideCopyWith<CartDiscountOverride> get copyWith =>
      _$CartDiscountOverrideCopyWithImpl<CartDiscountOverride>(
          this as CartDiscountOverride, _$identity);

  /// Serializes this CartDiscountOverride to a JSON map.
  Map<String, dynamic> toJson();

  @override
  bool operator ==(Object other) {
    final _this = this as CartDiscountOverride;
    return identical(this, other) ||
        (other.runtimeType == runtimeType &&
            other is CartDiscountOverride &&
            (identical(other.kind, _this.kind) || other.kind == _this.kind) &&
            (identical(other.lineId, _this.lineId) ||
                other.lineId == _this.lineId) &&
            (identical(other.promotionId, _this.promotionId) ||
                other.promotionId == _this.promotionId) &&
            (identical(other.before, _this.before) ||
                other.before == _this.before) &&
            (identical(other.after, _this.after) ||
                other.after == _this.after));
  }

  @JsonKey(includeFromJson: false, includeToJson: false)
  @override
  int get hashCode {
    final _this = this as CartDiscountOverride;
    return Object.hash(runtimeType, _this.kind, _this.lineId, _this.promotionId,
        _this.before, _this.after);
  }

  @override
  String toString() {
    final _this = this as CartDiscountOverride;
    return 'CartDiscountOverride(kind: ${_this.kind}, lineId: ${_this.lineId}, promotionId: ${_this.promotionId}, before: ${_this.before}, after: ${_this.after})';
  }
}

/// @nodoc
abstract mixin class $CartDiscountOverrideCopyWith<$Res> {
  factory $CartDiscountOverrideCopyWith(CartDiscountOverride value,
          $Res Function(CartDiscountOverride) _then) =
      _$CartDiscountOverrideCopyWithImpl;
  @useResult
  $Res call(
      {POSDiscountOverrideKind kind,
      @JsonKey(name: 'line_id') String? lineId,
      @JsonKey(name: 'promotion_id') String? promotionId,
      String? before,
      String? after});
}

/// @nodoc
class _$CartDiscountOverrideCopyWithImpl<$Res>
    implements $CartDiscountOverrideCopyWith<$Res> {
  _$CartDiscountOverrideCopyWithImpl(this._self, this._then);

  final CartDiscountOverride _self;
  final $Res Function(CartDiscountOverride) _then;

  /// Create a copy of CartDiscountOverride
  /// with the given fields replaced by the non-null parameter values.
  @pragma('vm:prefer-inline')
  @override
  $Res call({
    Object? kind = null,
    Object? lineId = freezed,
    Object? promotionId = freezed,
    Object? before = freezed,
    Object? after = freezed,
  }) {
    return _then(CartDiscountOverride(
      kind: null == kind
          ? _self.kind
          : kind // ignore: cast_nullable_to_non_nullable
              as POSDiscountOverrideKind,
      lineId: freezed == lineId
          ? _self.lineId
          : lineId // ignore: cast_nullable_to_non_nullable
              as String?,
      promotionId: freezed == promotionId
          ? _self.promotionId
          : promotionId // ignore: cast_nullable_to_non_nullable
              as String?,
      before: freezed == before
          ? _self.before
          : before // ignore: cast_nullable_to_non_nullable
              as String?,
      after: freezed == after
          ? _self.after
          : after // ignore: cast_nullable_to_non_nullable
              as String?,
    ));
  }
}

/// Adds pattern-matching-related methods to [CartDiscountOverride].
extension CartDiscountOverridePatterns on CartDiscountOverride {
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
    TResult Function(_CartDiscountOverride value)? $default, {
    required TResult orElse(),
  }) {
    final _that = this;
    switch (_that) {
      case _CartDiscountOverride() when $default != null:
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
    TResult Function(_CartDiscountOverride value) $default,
  ) {
    final _that = this;
    switch (_that) {
      case _CartDiscountOverride():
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
    TResult? Function(_CartDiscountOverride value)? $default,
  ) {
    final _that = this;
    switch (_that) {
      case _CartDiscountOverride() when $default != null:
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
            POSDiscountOverrideKind kind,
            @JsonKey(name: 'line_id') String? lineId,
            @JsonKey(name: 'promotion_id') String? promotionId,
            String? before,
            String? after)?
        $default, {
    required TResult orElse(),
  }) {
    final _that = this;
    switch (_that) {
      case _CartDiscountOverride() when $default != null:
        return $default(_that.kind, _that.lineId, _that.promotionId,
            _that.before, _that.after);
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
            POSDiscountOverrideKind kind,
            @JsonKey(name: 'line_id') String? lineId,
            @JsonKey(name: 'promotion_id') String? promotionId,
            String? before,
            String? after)
        $default,
  ) {
    final _that = this;
    switch (_that) {
      case _CartDiscountOverride():
        return $default(_that.kind, _that.lineId, _that.promotionId,
            _that.before, _that.after);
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
            POSDiscountOverrideKind kind,
            @JsonKey(name: 'line_id') String? lineId,
            @JsonKey(name: 'promotion_id') String? promotionId,
            String? before,
            String? after)?
        $default,
  ) {
    final _that = this;
    switch (_that) {
      case _CartDiscountOverride() when $default != null:
        return $default(_that.kind, _that.lineId, _that.promotionId,
            _that.before, _that.after);
      case _:
        return null;
    }
  }
}

/// @nodoc
@JsonSerializable()
class _CartDiscountOverride implements CartDiscountOverride {
  const _CartDiscountOverride(
      {required this.kind,
      @JsonKey(name: 'line_id') this.lineId,
      @JsonKey(name: 'promotion_id') this.promotionId,
      this.before,
      this.after});
  factory _CartDiscountOverride.fromJson(Map<String, dynamic> json) =>
      _$CartDiscountOverrideFromJson(json);

  @override
  final POSDiscountOverrideKind kind;
  @override
  @JsonKey(name: 'line_id')
  final String? lineId;
  @override
  @JsonKey(name: 'promotion_id')
  final String? promotionId;
  @override
  final String? before;
  @override
  final String? after;

  /// Create a copy of CartDiscountOverride
  /// with the given fields replaced by the non-null parameter values.
  @override
  @JsonKey(includeFromJson: false, includeToJson: false)
  @pragma('vm:prefer-inline')
  _$CartDiscountOverrideCopyWith<_CartDiscountOverride> get copyWith =>
      __$CartDiscountOverrideCopyWithImpl<_CartDiscountOverride>(
          this, _$identity);

  @override
  Map<String, dynamic> toJson() {
    return _$CartDiscountOverrideToJson(
      this,
    );
  }

  @override
  bool operator ==(Object other) {
    return identical(this, other) ||
        (other.runtimeType == runtimeType &&
            other is _CartDiscountOverride &&
            (identical(other.kind, kind) || other.kind == kind) &&
            (identical(other.lineId, lineId) || other.lineId == lineId) &&
            (identical(other.promotionId, promotionId) ||
                other.promotionId == promotionId) &&
            (identical(other.before, before) || other.before == before) &&
            (identical(other.after, after) || other.after == after));
  }

  @JsonKey(includeFromJson: false, includeToJson: false)
  @override
  int get hashCode {
    return Object.hash(runtimeType, kind, lineId, promotionId, before, after);
  }

  @override
  String toString() {
    return 'CartDiscountOverride(kind: $kind, lineId: $lineId, promotionId: $promotionId, before: $before, after: $after)';
  }
}

/// @nodoc
abstract mixin class _$CartDiscountOverrideCopyWith<$Res>
    implements $CartDiscountOverrideCopyWith<$Res> {
  factory _$CartDiscountOverrideCopyWith(_CartDiscountOverride value,
          $Res Function(_CartDiscountOverride) _then) =
      __$CartDiscountOverrideCopyWithImpl;
  @override
  @useResult
  $Res call(
      {POSDiscountOverrideKind kind,
      @JsonKey(name: 'line_id') String? lineId,
      @JsonKey(name: 'promotion_id') String? promotionId,
      String? before,
      String? after});
}

/// @nodoc
class __$CartDiscountOverrideCopyWithImpl<$Res>
    implements _$CartDiscountOverrideCopyWith<$Res> {
  __$CartDiscountOverrideCopyWithImpl(this._self, this._then);

  final _CartDiscountOverride _self;
  final $Res Function(_CartDiscountOverride) _then;

  /// Create a copy of CartDiscountOverride
  /// with the given fields replaced by the non-null parameter values.
  @override
  @pragma('vm:prefer-inline')
  $Res call({
    Object? kind = null,
    Object? lineId = freezed,
    Object? promotionId = freezed,
    Object? before = freezed,
    Object? after = freezed,
  }) {
    return _then(_CartDiscountOverride(
      kind: null == kind
          ? _self.kind
          : kind // ignore: cast_nullable_to_non_nullable
              as POSDiscountOverrideKind,
      lineId: freezed == lineId
          ? _self.lineId
          : lineId // ignore: cast_nullable_to_non_nullable
              as String?,
      promotionId: freezed == promotionId
          ? _self.promotionId
          : promotionId // ignore: cast_nullable_to_non_nullable
              as String?,
      before: freezed == before
          ? _self.before
          : before // ignore: cast_nullable_to_non_nullable
              as String?,
      after: freezed == after
          ? _self.after
          : after // ignore: cast_nullable_to_non_nullable
              as String?,
    ));
  }
}

/// @nodoc
mixin _$CartPromotionHeader {
  /// Hand-picked promotions ("Promo Transaksi" → Gunakan).
  List<String> get manualPromotionIds;

  /// Promotions the cashier took off; they stay off for the whole basket.
  List<String> get excludedPromotionIds;
  List<CartDiscountOverride> get discountOverrides;

  /// Create a copy of CartPromotionHeader
  /// with the given fields replaced by the non-null parameter values.
  @JsonKey(includeFromJson: false, includeToJson: false)
  @pragma('vm:prefer-inline')
  $CartPromotionHeaderCopyWith<CartPromotionHeader> get copyWith =>
      _$CartPromotionHeaderCopyWithImpl<CartPromotionHeader>(
          this as CartPromotionHeader, _$identity);

  @override
  bool operator ==(Object other) {
    final _this = this as CartPromotionHeader;
    return identical(this, other) ||
        (other.runtimeType == runtimeType &&
            other is CartPromotionHeader &&
            const DeepCollectionEquality()
                .equals(other.manualPromotionIds, _this.manualPromotionIds) &&
            const DeepCollectionEquality().equals(
                other.excludedPromotionIds, _this.excludedPromotionIds) &&
            const DeepCollectionEquality()
                .equals(other.discountOverrides, _this.discountOverrides));
  }

  @override
  int get hashCode {
    final _this = this as CartPromotionHeader;
    return Object.hash(
        runtimeType,
        const DeepCollectionEquality().hash(_this.manualPromotionIds),
        const DeepCollectionEquality().hash(_this.excludedPromotionIds),
        const DeepCollectionEquality().hash(_this.discountOverrides));
  }

  @override
  String toString() {
    final _this = this as CartPromotionHeader;
    return 'CartPromotionHeader(manualPromotionIds: ${_this.manualPromotionIds}, excludedPromotionIds: ${_this.excludedPromotionIds}, discountOverrides: ${_this.discountOverrides})';
  }
}

/// @nodoc
abstract mixin class $CartPromotionHeaderCopyWith<$Res> {
  factory $CartPromotionHeaderCopyWith(
          CartPromotionHeader value, $Res Function(CartPromotionHeader) _then) =
      _$CartPromotionHeaderCopyWithImpl;
  @useResult
  $Res call(
      {List<String> manualPromotionIds,
      List<String> excludedPromotionIds,
      List<CartDiscountOverride> discountOverrides});
}

/// @nodoc
class _$CartPromotionHeaderCopyWithImpl<$Res>
    implements $CartPromotionHeaderCopyWith<$Res> {
  _$CartPromotionHeaderCopyWithImpl(this._self, this._then);

  final CartPromotionHeader _self;
  final $Res Function(CartPromotionHeader) _then;

  /// Create a copy of CartPromotionHeader
  /// with the given fields replaced by the non-null parameter values.
  @pragma('vm:prefer-inline')
  @override
  $Res call({
    Object? manualPromotionIds = null,
    Object? excludedPromotionIds = null,
    Object? discountOverrides = null,
  }) {
    return _then(CartPromotionHeader(
      manualPromotionIds: null == manualPromotionIds
          ? _self.manualPromotionIds
          : manualPromotionIds // ignore: cast_nullable_to_non_nullable
              as List<String>,
      excludedPromotionIds: null == excludedPromotionIds
          ? _self.excludedPromotionIds
          : excludedPromotionIds // ignore: cast_nullable_to_non_nullable
              as List<String>,
      discountOverrides: null == discountOverrides
          ? _self.discountOverrides
          : discountOverrides // ignore: cast_nullable_to_non_nullable
              as List<CartDiscountOverride>,
    ));
  }
}

/// Adds pattern-matching-related methods to [CartPromotionHeader].
extension CartPromotionHeaderPatterns on CartPromotionHeader {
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
    TResult Function(_CartPromotionHeader value)? $default, {
    required TResult orElse(),
  }) {
    final _that = this;
    switch (_that) {
      case _CartPromotionHeader() when $default != null:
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
    TResult Function(_CartPromotionHeader value) $default,
  ) {
    final _that = this;
    switch (_that) {
      case _CartPromotionHeader():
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
    TResult? Function(_CartPromotionHeader value)? $default,
  ) {
    final _that = this;
    switch (_that) {
      case _CartPromotionHeader() when $default != null:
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
            List<String> manualPromotionIds,
            List<String> excludedPromotionIds,
            List<CartDiscountOverride> discountOverrides)?
        $default, {
    required TResult orElse(),
  }) {
    final _that = this;
    switch (_that) {
      case _CartPromotionHeader() when $default != null:
        return $default(_that.manualPromotionIds, _that.excludedPromotionIds,
            _that.discountOverrides);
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
            List<String> manualPromotionIds,
            List<String> excludedPromotionIds,
            List<CartDiscountOverride> discountOverrides)
        $default,
  ) {
    final _that = this;
    switch (_that) {
      case _CartPromotionHeader():
        return $default(_that.manualPromotionIds, _that.excludedPromotionIds,
            _that.discountOverrides);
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
            List<String> manualPromotionIds,
            List<String> excludedPromotionIds,
            List<CartDiscountOverride> discountOverrides)?
        $default,
  ) {
    final _that = this;
    switch (_that) {
      case _CartPromotionHeader() when $default != null:
        return $default(_that.manualPromotionIds, _that.excludedPromotionIds,
            _that.discountOverrides);
      case _:
        return null;
    }
  }
}

/// @nodoc

class _CartPromotionHeader implements CartPromotionHeader {
  const _CartPromotionHeader(
      {List<String> manualPromotionIds = const <String>[],
      List<String> excludedPromotionIds = const <String>[],
      List<CartDiscountOverride> discountOverrides =
          const <CartDiscountOverride>[]})
      : _manualPromotionIds = manualPromotionIds,
        _excludedPromotionIds = excludedPromotionIds,
        _discountOverrides = discountOverrides;

  /// Hand-picked promotions ("Promo Transaksi" → Gunakan).
  final List<String> _manualPromotionIds;

  /// Hand-picked promotions ("Promo Transaksi" → Gunakan).
  @override
  @JsonKey()
  List<String> get manualPromotionIds {
    if (_manualPromotionIds is EqualUnmodifiableListView)
      return _manualPromotionIds;
    // ignore: implicit_dynamic_type
    return EqualUnmodifiableListView(_manualPromotionIds);
  }

  /// Promotions the cashier took off; they stay off for the whole basket.
  final List<String> _excludedPromotionIds;

  /// Promotions the cashier took off; they stay off for the whole basket.
  @override
  @JsonKey()
  List<String> get excludedPromotionIds {
    if (_excludedPromotionIds is EqualUnmodifiableListView)
      return _excludedPromotionIds;
    // ignore: implicit_dynamic_type
    return EqualUnmodifiableListView(_excludedPromotionIds);
  }

  final List<CartDiscountOverride> _discountOverrides;
  @override
  @JsonKey()
  List<CartDiscountOverride> get discountOverrides {
    if (_discountOverrides is EqualUnmodifiableListView)
      return _discountOverrides;
    // ignore: implicit_dynamic_type
    return EqualUnmodifiableListView(_discountOverrides);
  }

  /// Create a copy of CartPromotionHeader
  /// with the given fields replaced by the non-null parameter values.
  @override
  @JsonKey(includeFromJson: false, includeToJson: false)
  @pragma('vm:prefer-inline')
  _$CartPromotionHeaderCopyWith<_CartPromotionHeader> get copyWith =>
      __$CartPromotionHeaderCopyWithImpl<_CartPromotionHeader>(
          this, _$identity);

  @override
  bool operator ==(Object other) {
    return identical(this, other) ||
        (other.runtimeType == runtimeType &&
            other is _CartPromotionHeader &&
            const DeepCollectionEquality()
                .equals(other.manualPromotionIds, _manualPromotionIds) &&
            const DeepCollectionEquality()
                .equals(other.excludedPromotionIds, _excludedPromotionIds) &&
            const DeepCollectionEquality()
                .equals(other.discountOverrides, _discountOverrides));
  }

  @override
  int get hashCode {
    return Object.hash(
        runtimeType,
        const DeepCollectionEquality().hash(_manualPromotionIds),
        const DeepCollectionEquality().hash(_excludedPromotionIds),
        const DeepCollectionEquality().hash(_discountOverrides));
  }

  @override
  String toString() {
    return 'CartPromotionHeader(manualPromotionIds: $manualPromotionIds, excludedPromotionIds: $excludedPromotionIds, discountOverrides: $discountOverrides)';
  }
}

/// @nodoc
abstract mixin class _$CartPromotionHeaderCopyWith<$Res>
    implements $CartPromotionHeaderCopyWith<$Res> {
  factory _$CartPromotionHeaderCopyWith(_CartPromotionHeader value,
          $Res Function(_CartPromotionHeader) _then) =
      __$CartPromotionHeaderCopyWithImpl;
  @override
  @useResult
  $Res call(
      {List<String> manualPromotionIds,
      List<String> excludedPromotionIds,
      List<CartDiscountOverride> discountOverrides});
}

/// @nodoc
class __$CartPromotionHeaderCopyWithImpl<$Res>
    implements _$CartPromotionHeaderCopyWith<$Res> {
  __$CartPromotionHeaderCopyWithImpl(this._self, this._then);

  final _CartPromotionHeader _self;
  final $Res Function(_CartPromotionHeader) _then;

  /// Create a copy of CartPromotionHeader
  /// with the given fields replaced by the non-null parameter values.
  @override
  @pragma('vm:prefer-inline')
  $Res call({
    Object? manualPromotionIds = null,
    Object? excludedPromotionIds = null,
    Object? discountOverrides = null,
  }) {
    return _then(_CartPromotionHeader(
      manualPromotionIds: null == manualPromotionIds
          ? _self._manualPromotionIds
          : manualPromotionIds // ignore: cast_nullable_to_non_nullable
              as List<String>,
      excludedPromotionIds: null == excludedPromotionIds
          ? _self._excludedPromotionIds
          : excludedPromotionIds // ignore: cast_nullable_to_non_nullable
              as List<String>,
      discountOverrides: null == discountOverrides
          ? _self._discountOverrides
          : discountOverrides // ignore: cast_nullable_to_non_nullable
              as List<CartDiscountOverride>,
    ));
  }
}

/// @nodoc
mixin _$AppliedTransactionPromo {
  @JsonKey(name: 'promotion_id')
  String get promotionId;
  String get name;
  String get formula;
  int get sequence;
  @JsonKey(name: 'discount_amount')
  num get discountAmount;

  /// false: the promotion allows no other discount, so the cashier's bill discount is not
  /// given beside it (`summarizeCart`). Null when it allows them, so such a promotion is equal
  /// to one built before this field. Never sent: the checkout sends a promotion by id and
  /// formula only (`posCheckoutHeader`). JSON writes a null rather than leaving the key out
  /// (`includeIfNull: false` needs a newer language version than this package's).
  @JsonKey(name: 'allow_other_discounts')
  bool? get allowOtherDiscounts;

  /// Create a copy of AppliedTransactionPromo
  /// with the given fields replaced by the non-null parameter values.
  @JsonKey(includeFromJson: false, includeToJson: false)
  @pragma('vm:prefer-inline')
  $AppliedTransactionPromoCopyWith<AppliedTransactionPromo> get copyWith =>
      _$AppliedTransactionPromoCopyWithImpl<AppliedTransactionPromo>(
          this as AppliedTransactionPromo, _$identity);

  /// Serializes this AppliedTransactionPromo to a JSON map.
  Map<String, dynamic> toJson();

  @override
  bool operator ==(Object other) {
    final _this = this as AppliedTransactionPromo;
    return identical(this, other) ||
        (other.runtimeType == runtimeType &&
            other is AppliedTransactionPromo &&
            (identical(other.promotionId, _this.promotionId) ||
                other.promotionId == _this.promotionId) &&
            (identical(other.name, _this.name) || other.name == _this.name) &&
            (identical(other.formula, _this.formula) ||
                other.formula == _this.formula) &&
            (identical(other.sequence, _this.sequence) ||
                other.sequence == _this.sequence) &&
            (identical(other.discountAmount, _this.discountAmount) ||
                other.discountAmount == _this.discountAmount) &&
            (identical(other.allowOtherDiscounts, _this.allowOtherDiscounts) ||
                other.allowOtherDiscounts == _this.allowOtherDiscounts));
  }

  @JsonKey(includeFromJson: false, includeToJson: false)
  @override
  int get hashCode {
    final _this = this as AppliedTransactionPromo;
    return Object.hash(
        runtimeType,
        _this.promotionId,
        _this.name,
        _this.formula,
        _this.sequence,
        _this.discountAmount,
        _this.allowOtherDiscounts);
  }

  @override
  String toString() {
    final _this = this as AppliedTransactionPromo;
    return 'AppliedTransactionPromo(promotionId: ${_this.promotionId}, name: ${_this.name}, formula: ${_this.formula}, sequence: ${_this.sequence}, discountAmount: ${_this.discountAmount}, allowOtherDiscounts: ${_this.allowOtherDiscounts})';
  }
}

/// @nodoc
abstract mixin class $AppliedTransactionPromoCopyWith<$Res> {
  factory $AppliedTransactionPromoCopyWith(AppliedTransactionPromo value,
          $Res Function(AppliedTransactionPromo) _then) =
      _$AppliedTransactionPromoCopyWithImpl;
  @useResult
  $Res call(
      {@JsonKey(name: 'promotion_id') String promotionId,
      String name,
      String formula,
      int sequence,
      @JsonKey(name: 'discount_amount') num discountAmount,
      @JsonKey(name: 'allow_other_discounts') bool? allowOtherDiscounts});
}

/// @nodoc
class _$AppliedTransactionPromoCopyWithImpl<$Res>
    implements $AppliedTransactionPromoCopyWith<$Res> {
  _$AppliedTransactionPromoCopyWithImpl(this._self, this._then);

  final AppliedTransactionPromo _self;
  final $Res Function(AppliedTransactionPromo) _then;

  /// Create a copy of AppliedTransactionPromo
  /// with the given fields replaced by the non-null parameter values.
  @pragma('vm:prefer-inline')
  @override
  $Res call({
    Object? promotionId = null,
    Object? name = null,
    Object? formula = null,
    Object? sequence = null,
    Object? discountAmount = null,
    Object? allowOtherDiscounts = freezed,
  }) {
    return _then(AppliedTransactionPromo(
      promotionId: null == promotionId
          ? _self.promotionId
          : promotionId // ignore: cast_nullable_to_non_nullable
              as String,
      name: null == name
          ? _self.name
          : name // ignore: cast_nullable_to_non_nullable
              as String,
      formula: null == formula
          ? _self.formula
          : formula // ignore: cast_nullable_to_non_nullable
              as String,
      sequence: null == sequence
          ? _self.sequence
          : sequence // ignore: cast_nullable_to_non_nullable
              as int,
      discountAmount: null == discountAmount
          ? _self.discountAmount
          : discountAmount // ignore: cast_nullable_to_non_nullable
              as num,
      allowOtherDiscounts: freezed == allowOtherDiscounts
          ? _self.allowOtherDiscounts
          : allowOtherDiscounts // ignore: cast_nullable_to_non_nullable
              as bool?,
    ));
  }
}

/// Adds pattern-matching-related methods to [AppliedTransactionPromo].
extension AppliedTransactionPromoPatterns on AppliedTransactionPromo {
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
    TResult Function(_AppliedTransactionPromo value)? $default, {
    required TResult orElse(),
  }) {
    final _that = this;
    switch (_that) {
      case _AppliedTransactionPromo() when $default != null:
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
    TResult Function(_AppliedTransactionPromo value) $default,
  ) {
    final _that = this;
    switch (_that) {
      case _AppliedTransactionPromo():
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
    TResult? Function(_AppliedTransactionPromo value)? $default,
  ) {
    final _that = this;
    switch (_that) {
      case _AppliedTransactionPromo() when $default != null:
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
            @JsonKey(name: 'promotion_id') String promotionId,
            String name,
            String formula,
            int sequence,
            @JsonKey(name: 'discount_amount') num discountAmount,
            @JsonKey(name: 'allow_other_discounts') bool? allowOtherDiscounts)?
        $default, {
    required TResult orElse(),
  }) {
    final _that = this;
    switch (_that) {
      case _AppliedTransactionPromo() when $default != null:
        return $default(_that.promotionId, _that.name, _that.formula,
            _that.sequence, _that.discountAmount, _that.allowOtherDiscounts);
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
            @JsonKey(name: 'promotion_id') String promotionId,
            String name,
            String formula,
            int sequence,
            @JsonKey(name: 'discount_amount') num discountAmount,
            @JsonKey(name: 'allow_other_discounts') bool? allowOtherDiscounts)
        $default,
  ) {
    final _that = this;
    switch (_that) {
      case _AppliedTransactionPromo():
        return $default(_that.promotionId, _that.name, _that.formula,
            _that.sequence, _that.discountAmount, _that.allowOtherDiscounts);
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
            @JsonKey(name: 'promotion_id') String promotionId,
            String name,
            String formula,
            int sequence,
            @JsonKey(name: 'discount_amount') num discountAmount,
            @JsonKey(name: 'allow_other_discounts') bool? allowOtherDiscounts)?
        $default,
  ) {
    final _that = this;
    switch (_that) {
      case _AppliedTransactionPromo() when $default != null:
        return $default(_that.promotionId, _that.name, _that.formula,
            _that.sequence, _that.discountAmount, _that.allowOtherDiscounts);
      case _:
        return null;
    }
  }
}

/// @nodoc
@JsonSerializable()
class _AppliedTransactionPromo implements AppliedTransactionPromo {
  const _AppliedTransactionPromo(
      {@JsonKey(name: 'promotion_id') required this.promotionId,
      required this.name,
      required this.formula,
      required this.sequence,
      @JsonKey(name: 'discount_amount') required this.discountAmount,
      @JsonKey(name: 'allow_other_discounts') this.allowOtherDiscounts});
  factory _AppliedTransactionPromo.fromJson(Map<String, dynamic> json) =>
      _$AppliedTransactionPromoFromJson(json);

  @override
  @JsonKey(name: 'promotion_id')
  final String promotionId;
  @override
  final String name;
  @override
  final String formula;
  @override
  final int sequence;
  @override
  @JsonKey(name: 'discount_amount')
  final num discountAmount;

  /// false: the promotion allows no other discount, so the cashier's bill discount is not
  /// given beside it (`summarizeCart`). Null when it allows them, so such a promotion is equal
  /// to one built before this field. Never sent: the checkout sends a promotion by id and
  /// formula only (`posCheckoutHeader`). JSON writes a null rather than leaving the key out
  /// (`includeIfNull: false` needs a newer language version than this package's).
  @override
  @JsonKey(name: 'allow_other_discounts')
  final bool? allowOtherDiscounts;

  /// Create a copy of AppliedTransactionPromo
  /// with the given fields replaced by the non-null parameter values.
  @override
  @JsonKey(includeFromJson: false, includeToJson: false)
  @pragma('vm:prefer-inline')
  _$AppliedTransactionPromoCopyWith<_AppliedTransactionPromo> get copyWith =>
      __$AppliedTransactionPromoCopyWithImpl<_AppliedTransactionPromo>(
          this, _$identity);

  @override
  Map<String, dynamic> toJson() {
    return _$AppliedTransactionPromoToJson(
      this,
    );
  }

  @override
  bool operator ==(Object other) {
    return identical(this, other) ||
        (other.runtimeType == runtimeType &&
            other is _AppliedTransactionPromo &&
            (identical(other.promotionId, promotionId) ||
                other.promotionId == promotionId) &&
            (identical(other.name, name) || other.name == name) &&
            (identical(other.formula, formula) || other.formula == formula) &&
            (identical(other.sequence, sequence) ||
                other.sequence == sequence) &&
            (identical(other.discountAmount, discountAmount) ||
                other.discountAmount == discountAmount) &&
            (identical(other.allowOtherDiscounts, allowOtherDiscounts) ||
                other.allowOtherDiscounts == allowOtherDiscounts));
  }

  @JsonKey(includeFromJson: false, includeToJson: false)
  @override
  int get hashCode {
    return Object.hash(runtimeType, promotionId, name, formula, sequence,
        discountAmount, allowOtherDiscounts);
  }

  @override
  String toString() {
    return 'AppliedTransactionPromo(promotionId: $promotionId, name: $name, formula: $formula, sequence: $sequence, discountAmount: $discountAmount, allowOtherDiscounts: $allowOtherDiscounts)';
  }
}

/// @nodoc
abstract mixin class _$AppliedTransactionPromoCopyWith<$Res>
    implements $AppliedTransactionPromoCopyWith<$Res> {
  factory _$AppliedTransactionPromoCopyWith(_AppliedTransactionPromo value,
          $Res Function(_AppliedTransactionPromo) _then) =
      __$AppliedTransactionPromoCopyWithImpl;
  @override
  @useResult
  $Res call(
      {@JsonKey(name: 'promotion_id') String promotionId,
      String name,
      String formula,
      int sequence,
      @JsonKey(name: 'discount_amount') num discountAmount,
      @JsonKey(name: 'allow_other_discounts') bool? allowOtherDiscounts});
}

/// @nodoc
class __$AppliedTransactionPromoCopyWithImpl<$Res>
    implements _$AppliedTransactionPromoCopyWith<$Res> {
  __$AppliedTransactionPromoCopyWithImpl(this._self, this._then);

  final _AppliedTransactionPromo _self;
  final $Res Function(_AppliedTransactionPromo) _then;

  /// Create a copy of AppliedTransactionPromo
  /// with the given fields replaced by the non-null parameter values.
  @override
  @pragma('vm:prefer-inline')
  $Res call({
    Object? promotionId = null,
    Object? name = null,
    Object? formula = null,
    Object? sequence = null,
    Object? discountAmount = null,
    Object? allowOtherDiscounts = freezed,
  }) {
    return _then(_AppliedTransactionPromo(
      promotionId: null == promotionId
          ? _self.promotionId
          : promotionId // ignore: cast_nullable_to_non_nullable
              as String,
      name: null == name
          ? _self.name
          : name // ignore: cast_nullable_to_non_nullable
              as String,
      formula: null == formula
          ? _self.formula
          : formula // ignore: cast_nullable_to_non_nullable
              as String,
      sequence: null == sequence
          ? _self.sequence
          : sequence // ignore: cast_nullable_to_non_nullable
              as int,
      discountAmount: null == discountAmount
          ? _self.discountAmount
          : discountAmount // ignore: cast_nullable_to_non_nullable
              as num,
      allowOtherDiscounts: freezed == allowOtherDiscounts
          ? _self.allowOtherDiscounts
          : allowOtherDiscounts // ignore: cast_nullable_to_non_nullable
              as bool?,
    ));
  }
}

/// @nodoc
mixin _$CartAddon {
  /// The line id of its menu.
  @JsonKey(name: 'parent_id')
  String get parentId;
  @JsonKey(name: 'group_id')
  String get groupId;
  @JsonKey(name: 'option_id')
  String get optionId;

  /// How many of it one menu gets.
  @JsonKey(name: 'per_unit')
  int get perUnit;

  /// The option's special price, 0 included. Null: the add-on sells at its product's price.
  @JsonKey(name: 'fixed_price')
  num? get fixedPrice;

  /// The kitchen ticket it prints on: its menu's, or its own category's.
  @JsonKey(name: 'ticket_mode', unknownEnumValue: AddonTicketMode.menu)
  AddonTicketMode get ticketMode;

  /// Create a copy of CartAddon
  /// with the given fields replaced by the non-null parameter values.
  @JsonKey(includeFromJson: false, includeToJson: false)
  @pragma('vm:prefer-inline')
  $CartAddonCopyWith<CartAddon> get copyWith =>
      _$CartAddonCopyWithImpl<CartAddon>(this as CartAddon, _$identity);

  /// Serializes this CartAddon to a JSON map.
  Map<String, dynamic> toJson();

  @override
  bool operator ==(Object other) {
    final _this = this as CartAddon;
    return identical(this, other) ||
        (other.runtimeType == runtimeType &&
            other is CartAddon &&
            (identical(other.parentId, _this.parentId) ||
                other.parentId == _this.parentId) &&
            (identical(other.groupId, _this.groupId) ||
                other.groupId == _this.groupId) &&
            (identical(other.optionId, _this.optionId) ||
                other.optionId == _this.optionId) &&
            (identical(other.perUnit, _this.perUnit) ||
                other.perUnit == _this.perUnit) &&
            (identical(other.fixedPrice, _this.fixedPrice) ||
                other.fixedPrice == _this.fixedPrice) &&
            (identical(other.ticketMode, _this.ticketMode) ||
                other.ticketMode == _this.ticketMode));
  }

  @JsonKey(includeFromJson: false, includeToJson: false)
  @override
  int get hashCode {
    final _this = this as CartAddon;
    return Object.hash(runtimeType, _this.parentId, _this.groupId,
        _this.optionId, _this.perUnit, _this.fixedPrice, _this.ticketMode);
  }

  @override
  String toString() {
    final _this = this as CartAddon;
    return 'CartAddon(parentId: ${_this.parentId}, groupId: ${_this.groupId}, optionId: ${_this.optionId}, perUnit: ${_this.perUnit}, fixedPrice: ${_this.fixedPrice}, ticketMode: ${_this.ticketMode})';
  }
}

/// @nodoc
abstract mixin class $CartAddonCopyWith<$Res> {
  factory $CartAddonCopyWith(CartAddon value, $Res Function(CartAddon) _then) =
      _$CartAddonCopyWithImpl;
  @useResult
  $Res call(
      {@JsonKey(name: 'parent_id') String parentId,
      @JsonKey(name: 'group_id') String groupId,
      @JsonKey(name: 'option_id') String optionId,
      @JsonKey(name: 'per_unit') int perUnit,
      @JsonKey(name: 'fixed_price') num? fixedPrice,
      @JsonKey(name: 'ticket_mode', unknownEnumValue: AddonTicketMode.menu)
      AddonTicketMode ticketMode});
}

/// @nodoc
class _$CartAddonCopyWithImpl<$Res> implements $CartAddonCopyWith<$Res> {
  _$CartAddonCopyWithImpl(this._self, this._then);

  final CartAddon _self;
  final $Res Function(CartAddon) _then;

  /// Create a copy of CartAddon
  /// with the given fields replaced by the non-null parameter values.
  @pragma('vm:prefer-inline')
  @override
  $Res call({
    Object? parentId = null,
    Object? groupId = null,
    Object? optionId = null,
    Object? perUnit = null,
    Object? fixedPrice = freezed,
    Object? ticketMode = null,
  }) {
    return _then(CartAddon(
      parentId: null == parentId
          ? _self.parentId
          : parentId // ignore: cast_nullable_to_non_nullable
              as String,
      groupId: null == groupId
          ? _self.groupId
          : groupId // ignore: cast_nullable_to_non_nullable
              as String,
      optionId: null == optionId
          ? _self.optionId
          : optionId // ignore: cast_nullable_to_non_nullable
              as String,
      perUnit: null == perUnit
          ? _self.perUnit
          : perUnit // ignore: cast_nullable_to_non_nullable
              as int,
      fixedPrice: freezed == fixedPrice
          ? _self.fixedPrice
          : fixedPrice // ignore: cast_nullable_to_non_nullable
              as num?,
      ticketMode: null == ticketMode
          ? _self.ticketMode
          : ticketMode // ignore: cast_nullable_to_non_nullable
              as AddonTicketMode,
    ));
  }
}

/// Adds pattern-matching-related methods to [CartAddon].
extension CartAddonPatterns on CartAddon {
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
    TResult Function(_CartAddon value)? $default, {
    required TResult orElse(),
  }) {
    final _that = this;
    switch (_that) {
      case _CartAddon() when $default != null:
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
    TResult Function(_CartAddon value) $default,
  ) {
    final _that = this;
    switch (_that) {
      case _CartAddon():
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
    TResult? Function(_CartAddon value)? $default,
  ) {
    final _that = this;
    switch (_that) {
      case _CartAddon() when $default != null:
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
            @JsonKey(name: 'parent_id') String parentId,
            @JsonKey(name: 'group_id') String groupId,
            @JsonKey(name: 'option_id') String optionId,
            @JsonKey(name: 'per_unit') int perUnit,
            @JsonKey(name: 'fixed_price') num? fixedPrice,
            @JsonKey(
                name: 'ticket_mode', unknownEnumValue: AddonTicketMode.menu)
            AddonTicketMode ticketMode)?
        $default, {
    required TResult orElse(),
  }) {
    final _that = this;
    switch (_that) {
      case _CartAddon() when $default != null:
        return $default(_that.parentId, _that.groupId, _that.optionId,
            _that.perUnit, _that.fixedPrice, _that.ticketMode);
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
            @JsonKey(name: 'parent_id') String parentId,
            @JsonKey(name: 'group_id') String groupId,
            @JsonKey(name: 'option_id') String optionId,
            @JsonKey(name: 'per_unit') int perUnit,
            @JsonKey(name: 'fixed_price') num? fixedPrice,
            @JsonKey(
                name: 'ticket_mode', unknownEnumValue: AddonTicketMode.menu)
            AddonTicketMode ticketMode)
        $default,
  ) {
    final _that = this;
    switch (_that) {
      case _CartAddon():
        return $default(_that.parentId, _that.groupId, _that.optionId,
            _that.perUnit, _that.fixedPrice, _that.ticketMode);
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
            @JsonKey(name: 'parent_id') String parentId,
            @JsonKey(name: 'group_id') String groupId,
            @JsonKey(name: 'option_id') String optionId,
            @JsonKey(name: 'per_unit') int perUnit,
            @JsonKey(name: 'fixed_price') num? fixedPrice,
            @JsonKey(
                name: 'ticket_mode', unknownEnumValue: AddonTicketMode.menu)
            AddonTicketMode ticketMode)?
        $default,
  ) {
    final _that = this;
    switch (_that) {
      case _CartAddon() when $default != null:
        return $default(_that.parentId, _that.groupId, _that.optionId,
            _that.perUnit, _that.fixedPrice, _that.ticketMode);
      case _:
        return null;
    }
  }
}

/// @nodoc
@JsonSerializable()
class _CartAddon implements CartAddon {
  const _CartAddon(
      {@JsonKey(name: 'parent_id') required this.parentId,
      @JsonKey(name: 'group_id') required this.groupId,
      @JsonKey(name: 'option_id') required this.optionId,
      @JsonKey(name: 'per_unit') required this.perUnit,
      @JsonKey(name: 'fixed_price') this.fixedPrice,
      @JsonKey(name: 'ticket_mode', unknownEnumValue: AddonTicketMode.menu)
      this.ticketMode = AddonTicketMode.menu});
  factory _CartAddon.fromJson(Map<String, dynamic> json) =>
      _$CartAddonFromJson(json);

  /// The line id of its menu.
  @override
  @JsonKey(name: 'parent_id')
  final String parentId;
  @override
  @JsonKey(name: 'group_id')
  final String groupId;
  @override
  @JsonKey(name: 'option_id')
  final String optionId;

  /// How many of it one menu gets.
  @override
  @JsonKey(name: 'per_unit')
  final int perUnit;

  /// The option's special price, 0 included. Null: the add-on sells at its product's price.
  @override
  @JsonKey(name: 'fixed_price')
  final num? fixedPrice;

  /// The kitchen ticket it prints on: its menu's, or its own category's.
  @override
  @JsonKey(name: 'ticket_mode', unknownEnumValue: AddonTicketMode.menu)
  final AddonTicketMode ticketMode;

  /// Create a copy of CartAddon
  /// with the given fields replaced by the non-null parameter values.
  @override
  @JsonKey(includeFromJson: false, includeToJson: false)
  @pragma('vm:prefer-inline')
  _$CartAddonCopyWith<_CartAddon> get copyWith =>
      __$CartAddonCopyWithImpl<_CartAddon>(this, _$identity);

  @override
  Map<String, dynamic> toJson() {
    return _$CartAddonToJson(
      this,
    );
  }

  @override
  bool operator ==(Object other) {
    return identical(this, other) ||
        (other.runtimeType == runtimeType &&
            other is _CartAddon &&
            (identical(other.parentId, parentId) ||
                other.parentId == parentId) &&
            (identical(other.groupId, groupId) || other.groupId == groupId) &&
            (identical(other.optionId, optionId) ||
                other.optionId == optionId) &&
            (identical(other.perUnit, perUnit) || other.perUnit == perUnit) &&
            (identical(other.fixedPrice, fixedPrice) ||
                other.fixedPrice == fixedPrice) &&
            (identical(other.ticketMode, ticketMode) ||
                other.ticketMode == ticketMode));
  }

  @JsonKey(includeFromJson: false, includeToJson: false)
  @override
  int get hashCode {
    return Object.hash(runtimeType, parentId, groupId, optionId, perUnit,
        fixedPrice, ticketMode);
  }

  @override
  String toString() {
    return 'CartAddon(parentId: $parentId, groupId: $groupId, optionId: $optionId, perUnit: $perUnit, fixedPrice: $fixedPrice, ticketMode: $ticketMode)';
  }
}

/// @nodoc
abstract mixin class _$CartAddonCopyWith<$Res>
    implements $CartAddonCopyWith<$Res> {
  factory _$CartAddonCopyWith(
          _CartAddon value, $Res Function(_CartAddon) _then) =
      __$CartAddonCopyWithImpl;
  @override
  @useResult
  $Res call(
      {@JsonKey(name: 'parent_id') String parentId,
      @JsonKey(name: 'group_id') String groupId,
      @JsonKey(name: 'option_id') String optionId,
      @JsonKey(name: 'per_unit') int perUnit,
      @JsonKey(name: 'fixed_price') num? fixedPrice,
      @JsonKey(name: 'ticket_mode', unknownEnumValue: AddonTicketMode.menu)
      AddonTicketMode ticketMode});
}

/// @nodoc
class __$CartAddonCopyWithImpl<$Res> implements _$CartAddonCopyWith<$Res> {
  __$CartAddonCopyWithImpl(this._self, this._then);

  final _CartAddon _self;
  final $Res Function(_CartAddon) _then;

  /// Create a copy of CartAddon
  /// with the given fields replaced by the non-null parameter values.
  @override
  @pragma('vm:prefer-inline')
  $Res call({
    Object? parentId = null,
    Object? groupId = null,
    Object? optionId = null,
    Object? perUnit = null,
    Object? fixedPrice = freezed,
    Object? ticketMode = null,
  }) {
    return _then(_CartAddon(
      parentId: null == parentId
          ? _self.parentId
          : parentId // ignore: cast_nullable_to_non_nullable
              as String,
      groupId: null == groupId
          ? _self.groupId
          : groupId // ignore: cast_nullable_to_non_nullable
              as String,
      optionId: null == optionId
          ? _self.optionId
          : optionId // ignore: cast_nullable_to_non_nullable
              as String,
      perUnit: null == perUnit
          ? _self.perUnit
          : perUnit // ignore: cast_nullable_to_non_nullable
              as int,
      fixedPrice: freezed == fixedPrice
          ? _self.fixedPrice
          : fixedPrice // ignore: cast_nullable_to_non_nullable
              as num?,
      ticketMode: null == ticketMode
          ? _self.ticketMode
          : ticketMode // ignore: cast_nullable_to_non_nullable
              as AddonTicketMode,
    ));
  }
}

/// @nodoc
mixin _$CartMenuChoice {
  @JsonKey(name: 'group_id')
  String get groupId;
  String get group;

  /// Empty on a basket stored without it.
  @JsonKey(name: 'option_id', defaultValue: '')
  String get optionId;
  String get name;

  /// Per menu.
  num get quantity;

  /// Create a copy of CartMenuChoice
  /// with the given fields replaced by the non-null parameter values.
  @JsonKey(includeFromJson: false, includeToJson: false)
  @pragma('vm:prefer-inline')
  $CartMenuChoiceCopyWith<CartMenuChoice> get copyWith =>
      _$CartMenuChoiceCopyWithImpl<CartMenuChoice>(
          this as CartMenuChoice, _$identity);

  /// Serializes this CartMenuChoice to a JSON map.
  Map<String, dynamic> toJson();

  @override
  bool operator ==(Object other) {
    final _this = this as CartMenuChoice;
    return identical(this, other) ||
        (other.runtimeType == runtimeType &&
            other is CartMenuChoice &&
            (identical(other.groupId, _this.groupId) ||
                other.groupId == _this.groupId) &&
            (identical(other.group, _this.group) ||
                other.group == _this.group) &&
            (identical(other.optionId, _this.optionId) ||
                other.optionId == _this.optionId) &&
            (identical(other.name, _this.name) || other.name == _this.name) &&
            (identical(other.quantity, _this.quantity) ||
                other.quantity == _this.quantity));
  }

  @JsonKey(includeFromJson: false, includeToJson: false)
  @override
  int get hashCode {
    final _this = this as CartMenuChoice;
    return Object.hash(runtimeType, _this.groupId, _this.group, _this.optionId,
        _this.name, _this.quantity);
  }

  @override
  String toString() {
    final _this = this as CartMenuChoice;
    return 'CartMenuChoice(groupId: ${_this.groupId}, group: ${_this.group}, optionId: ${_this.optionId}, name: ${_this.name}, quantity: ${_this.quantity})';
  }
}

/// @nodoc
abstract mixin class $CartMenuChoiceCopyWith<$Res> {
  factory $CartMenuChoiceCopyWith(
          CartMenuChoice value, $Res Function(CartMenuChoice) _then) =
      _$CartMenuChoiceCopyWithImpl;
  @useResult
  $Res call(
      {@JsonKey(name: 'group_id') String groupId,
      String group,
      @JsonKey(name: 'option_id', defaultValue: '') String optionId,
      String name,
      num quantity});
}

/// @nodoc
class _$CartMenuChoiceCopyWithImpl<$Res>
    implements $CartMenuChoiceCopyWith<$Res> {
  _$CartMenuChoiceCopyWithImpl(this._self, this._then);

  final CartMenuChoice _self;
  final $Res Function(CartMenuChoice) _then;

  /// Create a copy of CartMenuChoice
  /// with the given fields replaced by the non-null parameter values.
  @pragma('vm:prefer-inline')
  @override
  $Res call({
    Object? groupId = null,
    Object? group = null,
    Object? optionId = null,
    Object? name = null,
    Object? quantity = null,
  }) {
    return _then(CartMenuChoice(
      groupId: null == groupId
          ? _self.groupId
          : groupId // ignore: cast_nullable_to_non_nullable
              as String,
      group: null == group
          ? _self.group
          : group // ignore: cast_nullable_to_non_nullable
              as String,
      optionId: null == optionId
          ? _self.optionId
          : optionId // ignore: cast_nullable_to_non_nullable
              as String,
      name: null == name
          ? _self.name
          : name // ignore: cast_nullable_to_non_nullable
              as String,
      quantity: null == quantity
          ? _self.quantity
          : quantity // ignore: cast_nullable_to_non_nullable
              as num,
    ));
  }
}

/// Adds pattern-matching-related methods to [CartMenuChoice].
extension CartMenuChoicePatterns on CartMenuChoice {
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
    TResult Function(_CartMenuChoice value)? $default, {
    required TResult orElse(),
  }) {
    final _that = this;
    switch (_that) {
      case _CartMenuChoice() when $default != null:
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
    TResult Function(_CartMenuChoice value) $default,
  ) {
    final _that = this;
    switch (_that) {
      case _CartMenuChoice():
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
    TResult? Function(_CartMenuChoice value)? $default,
  ) {
    final _that = this;
    switch (_that) {
      case _CartMenuChoice() when $default != null:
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
            @JsonKey(name: 'group_id') String groupId,
            String group,
            @JsonKey(name: 'option_id', defaultValue: '') String optionId,
            String name,
            num quantity)?
        $default, {
    required TResult orElse(),
  }) {
    final _that = this;
    switch (_that) {
      case _CartMenuChoice() when $default != null:
        return $default(_that.groupId, _that.group, _that.optionId, _that.name,
            _that.quantity);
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
            @JsonKey(name: 'group_id') String groupId,
            String group,
            @JsonKey(name: 'option_id', defaultValue: '') String optionId,
            String name,
            num quantity)
        $default,
  ) {
    final _that = this;
    switch (_that) {
      case _CartMenuChoice():
        return $default(_that.groupId, _that.group, _that.optionId, _that.name,
            _that.quantity);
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
            @JsonKey(name: 'group_id') String groupId,
            String group,
            @JsonKey(name: 'option_id', defaultValue: '') String optionId,
            String name,
            num quantity)?
        $default,
  ) {
    final _that = this;
    switch (_that) {
      case _CartMenuChoice() when $default != null:
        return $default(_that.groupId, _that.group, _that.optionId, _that.name,
            _that.quantity);
      case _:
        return null;
    }
  }
}

/// @nodoc
@JsonSerializable()
class _CartMenuChoice implements CartMenuChoice {
  const _CartMenuChoice(
      {@JsonKey(name: 'group_id') required this.groupId,
      required this.group,
      @JsonKey(name: 'option_id', defaultValue: '') required this.optionId,
      required this.name,
      required this.quantity});
  factory _CartMenuChoice.fromJson(Map<String, dynamic> json) =>
      _$CartMenuChoiceFromJson(json);

  @override
  @JsonKey(name: 'group_id')
  final String groupId;
  @override
  final String group;

  /// Empty on a basket stored without it.
  @override
  @JsonKey(name: 'option_id', defaultValue: '')
  final String optionId;
  @override
  final String name;

  /// Per menu.
  @override
  final num quantity;

  /// Create a copy of CartMenuChoice
  /// with the given fields replaced by the non-null parameter values.
  @override
  @JsonKey(includeFromJson: false, includeToJson: false)
  @pragma('vm:prefer-inline')
  _$CartMenuChoiceCopyWith<_CartMenuChoice> get copyWith =>
      __$CartMenuChoiceCopyWithImpl<_CartMenuChoice>(this, _$identity);

  @override
  Map<String, dynamic> toJson() {
    return _$CartMenuChoiceToJson(
      this,
    );
  }

  @override
  bool operator ==(Object other) {
    return identical(this, other) ||
        (other.runtimeType == runtimeType &&
            other is _CartMenuChoice &&
            (identical(other.groupId, groupId) || other.groupId == groupId) &&
            (identical(other.group, group) || other.group == group) &&
            (identical(other.optionId, optionId) ||
                other.optionId == optionId) &&
            (identical(other.name, name) || other.name == name) &&
            (identical(other.quantity, quantity) ||
                other.quantity == quantity));
  }

  @JsonKey(includeFromJson: false, includeToJson: false)
  @override
  int get hashCode {
    return Object.hash(runtimeType, groupId, group, optionId, name, quantity);
  }

  @override
  String toString() {
    return 'CartMenuChoice(groupId: $groupId, group: $group, optionId: $optionId, name: $name, quantity: $quantity)';
  }
}

/// @nodoc
abstract mixin class _$CartMenuChoiceCopyWith<$Res>
    implements $CartMenuChoiceCopyWith<$Res> {
  factory _$CartMenuChoiceCopyWith(
          _CartMenuChoice value, $Res Function(_CartMenuChoice) _then) =
      __$CartMenuChoiceCopyWithImpl;
  @override
  @useResult
  $Res call(
      {@JsonKey(name: 'group_id') String groupId,
      String group,
      @JsonKey(name: 'option_id', defaultValue: '') String optionId,
      String name,
      num quantity});
}

/// @nodoc
class __$CartMenuChoiceCopyWithImpl<$Res>
    implements _$CartMenuChoiceCopyWith<$Res> {
  __$CartMenuChoiceCopyWithImpl(this._self, this._then);

  final _CartMenuChoice _self;
  final $Res Function(_CartMenuChoice) _then;

  /// Create a copy of CartMenuChoice
  /// with the given fields replaced by the non-null parameter values.
  @override
  @pragma('vm:prefer-inline')
  $Res call({
    Object? groupId = null,
    Object? group = null,
    Object? optionId = null,
    Object? name = null,
    Object? quantity = null,
  }) {
    return _then(_CartMenuChoice(
      groupId: null == groupId
          ? _self.groupId
          : groupId // ignore: cast_nullable_to_non_nullable
              as String,
      group: null == group
          ? _self.group
          : group // ignore: cast_nullable_to_non_nullable
              as String,
      optionId: null == optionId
          ? _self.optionId
          : optionId // ignore: cast_nullable_to_non_nullable
              as String,
      name: null == name
          ? _self.name
          : name // ignore: cast_nullable_to_non_nullable
              as String,
      quantity: null == quantity
          ? _self.quantity
          : quantity // ignore: cast_nullable_to_non_nullable
              as num,
    ));
  }
}

/// @nodoc
mixin _$CartCharge {
  String get id;

  /// The activity item the charge belongs to.
  @JsonKey(name: 'item_id')
  String get itemId;

  /// Create a copy of CartCharge
  /// with the given fields replaced by the non-null parameter values.
  @JsonKey(includeFromJson: false, includeToJson: false)
  @pragma('vm:prefer-inline')
  $CartChargeCopyWith<CartCharge> get copyWith =>
      _$CartChargeCopyWithImpl<CartCharge>(this as CartCharge, _$identity);

  /// Serializes this CartCharge to a JSON map.
  Map<String, dynamic> toJson();

  @override
  bool operator ==(Object other) {
    final _this = this as CartCharge;
    return identical(this, other) ||
        (other.runtimeType == runtimeType &&
            other is CartCharge &&
            (identical(other.id, _this.id) || other.id == _this.id) &&
            (identical(other.itemId, _this.itemId) ||
                other.itemId == _this.itemId));
  }

  @JsonKey(includeFromJson: false, includeToJson: false)
  @override
  int get hashCode {
    final _this = this as CartCharge;
    return Object.hash(runtimeType, _this.id, _this.itemId);
  }

  @override
  String toString() {
    final _this = this as CartCharge;
    return 'CartCharge(id: ${_this.id}, itemId: ${_this.itemId})';
  }
}

/// @nodoc
abstract mixin class $CartChargeCopyWith<$Res> {
  factory $CartChargeCopyWith(
          CartCharge value, $Res Function(CartCharge) _then) =
      _$CartChargeCopyWithImpl;
  @useResult
  $Res call({String id, @JsonKey(name: 'item_id') String itemId});
}

/// @nodoc
class _$CartChargeCopyWithImpl<$Res> implements $CartChargeCopyWith<$Res> {
  _$CartChargeCopyWithImpl(this._self, this._then);

  final CartCharge _self;
  final $Res Function(CartCharge) _then;

  /// Create a copy of CartCharge
  /// with the given fields replaced by the non-null parameter values.
  @pragma('vm:prefer-inline')
  @override
  $Res call({
    Object? id = null,
    Object? itemId = null,
  }) {
    return _then(CartCharge(
      id: null == id
          ? _self.id
          : id // ignore: cast_nullable_to_non_nullable
              as String,
      itemId: null == itemId
          ? _self.itemId
          : itemId // ignore: cast_nullable_to_non_nullable
              as String,
    ));
  }
}

/// Adds pattern-matching-related methods to [CartCharge].
extension CartChargePatterns on CartCharge {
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
    TResult Function(_CartCharge value)? $default, {
    required TResult orElse(),
  }) {
    final _that = this;
    switch (_that) {
      case _CartCharge() when $default != null:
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
    TResult Function(_CartCharge value) $default,
  ) {
    final _that = this;
    switch (_that) {
      case _CartCharge():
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
    TResult? Function(_CartCharge value)? $default,
  ) {
    final _that = this;
    switch (_that) {
      case _CartCharge() when $default != null:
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
    TResult Function(String id, @JsonKey(name: 'item_id') String itemId)?
        $default, {
    required TResult orElse(),
  }) {
    final _that = this;
    switch (_that) {
      case _CartCharge() when $default != null:
        return $default(_that.id, _that.itemId);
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
    TResult Function(String id, @JsonKey(name: 'item_id') String itemId)
        $default,
  ) {
    final _that = this;
    switch (_that) {
      case _CartCharge():
        return $default(_that.id, _that.itemId);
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
    TResult? Function(String id, @JsonKey(name: 'item_id') String itemId)?
        $default,
  ) {
    final _that = this;
    switch (_that) {
      case _CartCharge() when $default != null:
        return $default(_that.id, _that.itemId);
      case _:
        return null;
    }
  }
}

/// @nodoc
@JsonSerializable()
class _CartCharge implements CartCharge {
  const _CartCharge(
      {required this.id, @JsonKey(name: 'item_id') required this.itemId});
  factory _CartCharge.fromJson(Map<String, dynamic> json) =>
      _$CartChargeFromJson(json);

  @override
  final String id;

  /// The activity item the charge belongs to.
  @override
  @JsonKey(name: 'item_id')
  final String itemId;

  /// Create a copy of CartCharge
  /// with the given fields replaced by the non-null parameter values.
  @override
  @JsonKey(includeFromJson: false, includeToJson: false)
  @pragma('vm:prefer-inline')
  _$CartChargeCopyWith<_CartCharge> get copyWith =>
      __$CartChargeCopyWithImpl<_CartCharge>(this, _$identity);

  @override
  Map<String, dynamic> toJson() {
    return _$CartChargeToJson(
      this,
    );
  }

  @override
  bool operator ==(Object other) {
    return identical(this, other) ||
        (other.runtimeType == runtimeType &&
            other is _CartCharge &&
            (identical(other.id, id) || other.id == id) &&
            (identical(other.itemId, itemId) || other.itemId == itemId));
  }

  @JsonKey(includeFromJson: false, includeToJson: false)
  @override
  int get hashCode {
    return Object.hash(runtimeType, id, itemId);
  }

  @override
  String toString() {
    return 'CartCharge(id: $id, itemId: $itemId)';
  }
}

/// @nodoc
abstract mixin class _$CartChargeCopyWith<$Res>
    implements $CartChargeCopyWith<$Res> {
  factory _$CartChargeCopyWith(
          _CartCharge value, $Res Function(_CartCharge) _then) =
      __$CartChargeCopyWithImpl;
  @override
  @useResult
  $Res call({String id, @JsonKey(name: 'item_id') String itemId});
}

/// @nodoc
class __$CartChargeCopyWithImpl<$Res> implements _$CartChargeCopyWith<$Res> {
  __$CartChargeCopyWithImpl(this._self, this._then);

  final _CartCharge _self;
  final $Res Function(_CartCharge) _then;

  /// Create a copy of CartCharge
  /// with the given fields replaced by the non-null parameter values.
  @override
  @pragma('vm:prefer-inline')
  $Res call({
    Object? id = null,
    Object? itemId = null,
  }) {
    return _then(_CartCharge(
      id: null == id
          ? _self.id
          : id // ignore: cast_nullable_to_non_nullable
              as String,
      itemId: null == itemId
          ? _self.itemId
          : itemId // ignore: cast_nullable_to_non_nullable
              as String,
    ));
  }
}

/// @nodoc
mixin _$CartLine {
  String get id;
  Product get product;
  num get qty;

  /// The unit [qty] and [unitPrice] are in. Null is the product's own, as on every line stored
  /// before a product had other units.
  String? get unitId;

  /// How many own units one [unitId] holds. Null takes it from the product's units.
  num? get unitFactor;

  /// Canonical tiered formula. On a line with promotions or a starting discount it is composed
  /// from them and the cashier's step (promotions, starting discount, cashier) and never edited
  /// directly. A line without either keeps the old fields below and no formula.
  String? get discountFormula;

  /// The cashier's own step: a percentage **or** a flat amount for the whole line, never both.
  /// See [CartDiscount].
  num? get discountPercent;
  num? get discountAmount;

  /// The price per unit of the line from the synced adjustments; null while customer pricing is
  /// off.
  num? get unitPrice;
  PriceSource? get priceSource;
  LineInitialDiscount? get initialDiscount;

  /// The cashier changed or removed the starting discount; pricing again keeps their choice.
  bool? get initialDiscountOverridden;
  List<AppliedLinePromo>? get promotions;

  /// Holds a promotion that allows no other discount: the cashier's bill discount skips the
  /// line.
  bool? get excludesHeaderDiscount;

  /// Free text for the kitchen or the bar ("tidak pedas"); never merges with other taps.
  String? get note;

  /// The salesperson of this line alone (Komisi Sales). Absent (null): the line goes to
  /// the bill's salesperson. [salesName] rides along so the till can name them without a
  /// second read. Null on a line stored before salespeople existed.
  String? get salesId;
  String? get salesName;

  /// The serial (IMEI) or production numbers of a numbered product, at most one per unit.
  /// Null on a product without numbers and on lines stored before numbers existed.
  List<CartSerial>? get serials;

  /// The numbered components of a bundle, read from its recipe when it was rung up, so the till
  /// can count them offline. Null on any other line and on a bundle without numbered
  /// components.
  List<BundleSerialComponent>? get bundleComponents;

  /// The numbers of a bundle's components, per component product id.
  Map<String, List<CartSerial>>? get componentSerials;

  /// Set on an add-on: the menu it belongs to. Null on every other line, and on a line stored
  /// before add-ons existed.
  CartAddon? get addon;

  /// The text choices of a menu. Null when none was picked.
  List<CartMenuChoice>? get menuChoices;

  /// Set on a line a worker charged for a visit. Null on every other line.
  CartCharge? get charge;

  /// Create a copy of CartLine
  /// with the given fields replaced by the non-null parameter values.
  @JsonKey(includeFromJson: false, includeToJson: false)
  @pragma('vm:prefer-inline')
  $CartLineCopyWith<CartLine> get copyWith =>
      _$CartLineCopyWithImpl<CartLine>(this as CartLine, _$identity);

  @override
  bool operator ==(Object other) {
    final _this = this as CartLine;
    return identical(this, other) ||
        (other.runtimeType == runtimeType &&
            other is CartLine &&
            (identical(other.id, _this.id) || other.id == _this.id) &&
            (identical(other.product, _this.product) ||
                other.product == _this.product) &&
            (identical(other.qty, _this.qty) || other.qty == _this.qty) &&
            (identical(other.unitId, _this.unitId) ||
                other.unitId == _this.unitId) &&
            (identical(other.unitFactor, _this.unitFactor) ||
                other.unitFactor == _this.unitFactor) &&
            (identical(other.discountFormula, _this.discountFormula) ||
                other.discountFormula == _this.discountFormula) &&
            (identical(other.discountPercent, _this.discountPercent) ||
                other.discountPercent == _this.discountPercent) &&
            (identical(other.discountAmount, _this.discountAmount) ||
                other.discountAmount == _this.discountAmount) &&
            (identical(other.unitPrice, _this.unitPrice) ||
                other.unitPrice == _this.unitPrice) &&
            (identical(other.priceSource, _this.priceSource) ||
                other.priceSource == _this.priceSource) &&
            (identical(other.initialDiscount, _this.initialDiscount) ||
                other.initialDiscount == _this.initialDiscount) &&
            (identical(other.initialDiscountOverridden,
                    _this.initialDiscountOverridden) ||
                other.initialDiscountOverridden ==
                    _this.initialDiscountOverridden) &&
            const DeepCollectionEquality()
                .equals(other.promotions, _this.promotions) &&
            (identical(other.excludesHeaderDiscount,
                    _this.excludesHeaderDiscount) ||
                other.excludesHeaderDiscount == _this.excludesHeaderDiscount) &&
            (identical(other.note, _this.note) || other.note == _this.note) &&
            (identical(other.salesId, _this.salesId) ||
                other.salesId == _this.salesId) &&
            (identical(other.salesName, _this.salesName) ||
                other.salesName == _this.salesName) &&
            const DeepCollectionEquality()
                .equals(other.serials, _this.serials) &&
            const DeepCollectionEquality()
                .equals(other.bundleComponents, _this.bundleComponents) &&
            const DeepCollectionEquality()
                .equals(other.componentSerials, _this.componentSerials) &&
            (identical(other.addon, _this.addon) ||
                other.addon == _this.addon) &&
            const DeepCollectionEquality()
                .equals(other.menuChoices, _this.menuChoices) &&
            (identical(other.charge, _this.charge) ||
                other.charge == _this.charge));
  }

  @override
  int get hashCode {
    final _this = this as CartLine;
    return Object.hashAll([
      runtimeType,
      _this.id,
      _this.product,
      _this.qty,
      _this.unitId,
      _this.unitFactor,
      _this.discountFormula,
      _this.discountPercent,
      _this.discountAmount,
      _this.unitPrice,
      _this.priceSource,
      _this.initialDiscount,
      _this.initialDiscountOverridden,
      const DeepCollectionEquality().hash(_this.promotions),
      _this.excludesHeaderDiscount,
      _this.note,
      _this.salesId,
      _this.salesName,
      const DeepCollectionEquality().hash(_this.serials),
      const DeepCollectionEquality().hash(_this.bundleComponents),
      const DeepCollectionEquality().hash(_this.componentSerials),
      _this.addon,
      const DeepCollectionEquality().hash(_this.menuChoices),
      _this.charge
    ]);
  }

  @override
  String toString() {
    final _this = this as CartLine;
    return 'CartLine(id: ${_this.id}, product: ${_this.product}, qty: ${_this.qty}, unitId: ${_this.unitId}, unitFactor: ${_this.unitFactor}, discountFormula: ${_this.discountFormula}, discountPercent: ${_this.discountPercent}, discountAmount: ${_this.discountAmount}, unitPrice: ${_this.unitPrice}, priceSource: ${_this.priceSource}, initialDiscount: ${_this.initialDiscount}, initialDiscountOverridden: ${_this.initialDiscountOverridden}, promotions: ${_this.promotions}, excludesHeaderDiscount: ${_this.excludesHeaderDiscount}, note: ${_this.note}, salesId: ${_this.salesId}, salesName: ${_this.salesName}, serials: ${_this.serials}, bundleComponents: ${_this.bundleComponents}, componentSerials: ${_this.componentSerials}, addon: ${_this.addon}, menuChoices: ${_this.menuChoices}, charge: ${_this.charge})';
  }
}

/// @nodoc
abstract mixin class $CartLineCopyWith<$Res> {
  factory $CartLineCopyWith(CartLine value, $Res Function(CartLine) _then) =
      _$CartLineCopyWithImpl;
  @useResult
  $Res call(
      {String id,
      Product product,
      num qty,
      String? unitId,
      num? unitFactor,
      String? discountFormula,
      num? discountPercent,
      num? discountAmount,
      num? unitPrice,
      PriceSource? priceSource,
      LineInitialDiscount? initialDiscount,
      bool? initialDiscountOverridden,
      List<AppliedLinePromo>? promotions,
      bool? excludesHeaderDiscount,
      String? note,
      String? salesId,
      String? salesName,
      List<CartSerial>? serials,
      List<BundleSerialComponent>? bundleComponents,
      Map<String, List<CartSerial>>? componentSerials,
      CartAddon? addon,
      List<CartMenuChoice>? menuChoices,
      CartCharge? charge});

  $ProductCopyWith<$Res> get product;
  $LineInitialDiscountCopyWith<$Res>? get initialDiscount;
  $CartAddonCopyWith<$Res>? get addon;
  $CartChargeCopyWith<$Res>? get charge;
}

/// @nodoc
class _$CartLineCopyWithImpl<$Res> implements $CartLineCopyWith<$Res> {
  _$CartLineCopyWithImpl(this._self, this._then);

  final CartLine _self;
  final $Res Function(CartLine) _then;

  /// Create a copy of CartLine
  /// with the given fields replaced by the non-null parameter values.
  @pragma('vm:prefer-inline')
  @override
  $Res call({
    Object? id = null,
    Object? product = null,
    Object? qty = null,
    Object? unitId = freezed,
    Object? unitFactor = freezed,
    Object? discountFormula = freezed,
    Object? discountPercent = freezed,
    Object? discountAmount = freezed,
    Object? unitPrice = freezed,
    Object? priceSource = freezed,
    Object? initialDiscount = freezed,
    Object? initialDiscountOverridden = freezed,
    Object? promotions = freezed,
    Object? excludesHeaderDiscount = freezed,
    Object? note = freezed,
    Object? salesId = freezed,
    Object? salesName = freezed,
    Object? serials = freezed,
    Object? bundleComponents = freezed,
    Object? componentSerials = freezed,
    Object? addon = freezed,
    Object? menuChoices = freezed,
    Object? charge = freezed,
  }) {
    return _then(CartLine(
      id: null == id
          ? _self.id
          : id // ignore: cast_nullable_to_non_nullable
              as String,
      product: null == product
          ? _self.product
          : product // ignore: cast_nullable_to_non_nullable
              as Product,
      qty: null == qty
          ? _self.qty
          : qty // ignore: cast_nullable_to_non_nullable
              as num,
      unitId: freezed == unitId
          ? _self.unitId
          : unitId // ignore: cast_nullable_to_non_nullable
              as String?,
      unitFactor: freezed == unitFactor
          ? _self.unitFactor
          : unitFactor // ignore: cast_nullable_to_non_nullable
              as num?,
      discountFormula: freezed == discountFormula
          ? _self.discountFormula
          : discountFormula // ignore: cast_nullable_to_non_nullable
              as String?,
      discountPercent: freezed == discountPercent
          ? _self.discountPercent
          : discountPercent // ignore: cast_nullable_to_non_nullable
              as num?,
      discountAmount: freezed == discountAmount
          ? _self.discountAmount
          : discountAmount // ignore: cast_nullable_to_non_nullable
              as num?,
      unitPrice: freezed == unitPrice
          ? _self.unitPrice
          : unitPrice // ignore: cast_nullable_to_non_nullable
              as num?,
      priceSource: freezed == priceSource
          ? _self.priceSource
          : priceSource // ignore: cast_nullable_to_non_nullable
              as PriceSource?,
      initialDiscount: freezed == initialDiscount
          ? _self.initialDiscount
          : initialDiscount // ignore: cast_nullable_to_non_nullable
              as LineInitialDiscount?,
      initialDiscountOverridden: freezed == initialDiscountOverridden
          ? _self.initialDiscountOverridden
          : initialDiscountOverridden // ignore: cast_nullable_to_non_nullable
              as bool?,
      promotions: freezed == promotions
          ? _self.promotions
          : promotions // ignore: cast_nullable_to_non_nullable
              as List<AppliedLinePromo>?,
      excludesHeaderDiscount: freezed == excludesHeaderDiscount
          ? _self.excludesHeaderDiscount
          : excludesHeaderDiscount // ignore: cast_nullable_to_non_nullable
              as bool?,
      note: freezed == note
          ? _self.note
          : note // ignore: cast_nullable_to_non_nullable
              as String?,
      salesId: freezed == salesId
          ? _self.salesId
          : salesId // ignore: cast_nullable_to_non_nullable
              as String?,
      salesName: freezed == salesName
          ? _self.salesName
          : salesName // ignore: cast_nullable_to_non_nullable
              as String?,
      serials: freezed == serials
          ? _self.serials
          : serials // ignore: cast_nullable_to_non_nullable
              as List<CartSerial>?,
      bundleComponents: freezed == bundleComponents
          ? _self.bundleComponents
          : bundleComponents // ignore: cast_nullable_to_non_nullable
              as List<BundleSerialComponent>?,
      componentSerials: freezed == componentSerials
          ? _self.componentSerials
          : componentSerials // ignore: cast_nullable_to_non_nullable
              as Map<String, List<CartSerial>>?,
      addon: freezed == addon
          ? _self.addon
          : addon // ignore: cast_nullable_to_non_nullable
              as CartAddon?,
      menuChoices: freezed == menuChoices
          ? _self.menuChoices
          : menuChoices // ignore: cast_nullable_to_non_nullable
              as List<CartMenuChoice>?,
      charge: freezed == charge
          ? _self.charge
          : charge // ignore: cast_nullable_to_non_nullable
              as CartCharge?,
    ));
  }

  /// Create a copy of CartLine
  /// with the given fields replaced by the non-null parameter values.
  @override
  @pragma('vm:prefer-inline')
  $ProductCopyWith<$Res> get product {
    return $ProductCopyWith<$Res>(_self.product, (value) {
      return _then(_self.copyWith(product: value));
    });
  }

  /// Create a copy of CartLine
  /// with the given fields replaced by the non-null parameter values.
  @override
  @pragma('vm:prefer-inline')
  $LineInitialDiscountCopyWith<$Res>? get initialDiscount {
    if (_self.initialDiscount == null) {
      return null;
    }

    return $LineInitialDiscountCopyWith<$Res>(_self.initialDiscount!, (value) {
      return _then(_self.copyWith(initialDiscount: value));
    });
  }

  /// Create a copy of CartLine
  /// with the given fields replaced by the non-null parameter values.
  @override
  @pragma('vm:prefer-inline')
  $CartAddonCopyWith<$Res>? get addon {
    if (_self.addon == null) {
      return null;
    }

    return $CartAddonCopyWith<$Res>(_self.addon!, (value) {
      return _then(_self.copyWith(addon: value));
    });
  }

  /// Create a copy of CartLine
  /// with the given fields replaced by the non-null parameter values.
  @override
  @pragma('vm:prefer-inline')
  $CartChargeCopyWith<$Res>? get charge {
    if (_self.charge == null) {
      return null;
    }

    return $CartChargeCopyWith<$Res>(_self.charge!, (value) {
      return _then(_self.copyWith(charge: value));
    });
  }
}

/// Adds pattern-matching-related methods to [CartLine].
extension CartLinePatterns on CartLine {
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
    TResult Function(_CartLine value)? $default, {
    required TResult orElse(),
  }) {
    final _that = this;
    switch (_that) {
      case _CartLine() when $default != null:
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
    TResult Function(_CartLine value) $default,
  ) {
    final _that = this;
    switch (_that) {
      case _CartLine():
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
    TResult? Function(_CartLine value)? $default,
  ) {
    final _that = this;
    switch (_that) {
      case _CartLine() when $default != null:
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
            String id,
            Product product,
            num qty,
            String? unitId,
            num? unitFactor,
            String? discountFormula,
            num? discountPercent,
            num? discountAmount,
            num? unitPrice,
            PriceSource? priceSource,
            LineInitialDiscount? initialDiscount,
            bool? initialDiscountOverridden,
            List<AppliedLinePromo>? promotions,
            bool? excludesHeaderDiscount,
            String? note,
            String? salesId,
            String? salesName,
            List<CartSerial>? serials,
            List<BundleSerialComponent>? bundleComponents,
            Map<String, List<CartSerial>>? componentSerials,
            CartAddon? addon,
            List<CartMenuChoice>? menuChoices,
            CartCharge? charge)?
        $default, {
    required TResult orElse(),
  }) {
    final _that = this;
    switch (_that) {
      case _CartLine() when $default != null:
        return $default(
            _that.id,
            _that.product,
            _that.qty,
            _that.unitId,
            _that.unitFactor,
            _that.discountFormula,
            _that.discountPercent,
            _that.discountAmount,
            _that.unitPrice,
            _that.priceSource,
            _that.initialDiscount,
            _that.initialDiscountOverridden,
            _that.promotions,
            _that.excludesHeaderDiscount,
            _that.note,
            _that.salesId,
            _that.salesName,
            _that.serials,
            _that.bundleComponents,
            _that.componentSerials,
            _that.addon,
            _that.menuChoices,
            _that.charge);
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
            String id,
            Product product,
            num qty,
            String? unitId,
            num? unitFactor,
            String? discountFormula,
            num? discountPercent,
            num? discountAmount,
            num? unitPrice,
            PriceSource? priceSource,
            LineInitialDiscount? initialDiscount,
            bool? initialDiscountOverridden,
            List<AppliedLinePromo>? promotions,
            bool? excludesHeaderDiscount,
            String? note,
            String? salesId,
            String? salesName,
            List<CartSerial>? serials,
            List<BundleSerialComponent>? bundleComponents,
            Map<String, List<CartSerial>>? componentSerials,
            CartAddon? addon,
            List<CartMenuChoice>? menuChoices,
            CartCharge? charge)
        $default,
  ) {
    final _that = this;
    switch (_that) {
      case _CartLine():
        return $default(
            _that.id,
            _that.product,
            _that.qty,
            _that.unitId,
            _that.unitFactor,
            _that.discountFormula,
            _that.discountPercent,
            _that.discountAmount,
            _that.unitPrice,
            _that.priceSource,
            _that.initialDiscount,
            _that.initialDiscountOverridden,
            _that.promotions,
            _that.excludesHeaderDiscount,
            _that.note,
            _that.salesId,
            _that.salesName,
            _that.serials,
            _that.bundleComponents,
            _that.componentSerials,
            _that.addon,
            _that.menuChoices,
            _that.charge);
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
            String id,
            Product product,
            num qty,
            String? unitId,
            num? unitFactor,
            String? discountFormula,
            num? discountPercent,
            num? discountAmount,
            num? unitPrice,
            PriceSource? priceSource,
            LineInitialDiscount? initialDiscount,
            bool? initialDiscountOverridden,
            List<AppliedLinePromo>? promotions,
            bool? excludesHeaderDiscount,
            String? note,
            String? salesId,
            String? salesName,
            List<CartSerial>? serials,
            List<BundleSerialComponent>? bundleComponents,
            Map<String, List<CartSerial>>? componentSerials,
            CartAddon? addon,
            List<CartMenuChoice>? menuChoices,
            CartCharge? charge)?
        $default,
  ) {
    final _that = this;
    switch (_that) {
      case _CartLine() when $default != null:
        return $default(
            _that.id,
            _that.product,
            _that.qty,
            _that.unitId,
            _that.unitFactor,
            _that.discountFormula,
            _that.discountPercent,
            _that.discountAmount,
            _that.unitPrice,
            _that.priceSource,
            _that.initialDiscount,
            _that.initialDiscountOverridden,
            _that.promotions,
            _that.excludesHeaderDiscount,
            _that.note,
            _that.salesId,
            _that.salesName,
            _that.serials,
            _that.bundleComponents,
            _that.componentSerials,
            _that.addon,
            _that.menuChoices,
            _that.charge);
      case _:
        return null;
    }
  }
}

/// @nodoc

class _CartLine implements CartLine {
  const _CartLine(
      {required this.id,
      required this.product,
      required this.qty,
      this.unitId,
      this.unitFactor,
      this.discountFormula,
      this.discountPercent,
      this.discountAmount,
      this.unitPrice,
      this.priceSource,
      this.initialDiscount,
      this.initialDiscountOverridden,
      List<AppliedLinePromo>? promotions,
      this.excludesHeaderDiscount,
      this.note,
      this.salesId,
      this.salesName,
      List<CartSerial>? serials,
      List<BundleSerialComponent>? bundleComponents,
      Map<String, List<CartSerial>>? componentSerials,
      this.addon,
      List<CartMenuChoice>? menuChoices,
      this.charge})
      : _promotions = promotions,
        _serials = serials,
        _bundleComponents = bundleComponents,
        _componentSerials = componentSerials,
        _menuChoices = menuChoices;

  @override
  final String id;
  @override
  final Product product;
  @override
  final num qty;

  /// The unit [qty] and [unitPrice] are in. Null is the product's own, as on every line stored
  /// before a product had other units.
  @override
  final String? unitId;

  /// How many own units one [unitId] holds. Null takes it from the product's units.
  @override
  final num? unitFactor;

  /// Canonical tiered formula. On a line with promotions or a starting discount it is composed
  /// from them and the cashier's step (promotions, starting discount, cashier) and never edited
  /// directly. A line without either keeps the old fields below and no formula.
  @override
  final String? discountFormula;

  /// The cashier's own step: a percentage **or** a flat amount for the whole line, never both.
  /// See [CartDiscount].
  @override
  final num? discountPercent;
  @override
  final num? discountAmount;

  /// The price per unit of the line from the synced adjustments; null while customer pricing is
  /// off.
  @override
  final num? unitPrice;
  @override
  final PriceSource? priceSource;
  @override
  final LineInitialDiscount? initialDiscount;

  /// The cashier changed or removed the starting discount; pricing again keeps their choice.
  @override
  final bool? initialDiscountOverridden;
  final List<AppliedLinePromo>? _promotions;
  @override
  List<AppliedLinePromo>? get promotions {
    final value = _promotions;
    if (value == null) return null;
    if (_promotions is EqualUnmodifiableListView) return _promotions;
    // ignore: implicit_dynamic_type
    return EqualUnmodifiableListView(value);
  }

  /// Holds a promotion that allows no other discount: the cashier's bill discount skips the
  /// line.
  @override
  final bool? excludesHeaderDiscount;

  /// Free text for the kitchen or the bar ("tidak pedas"); never merges with other taps.
  @override
  final String? note;

  /// The salesperson of this line alone (Komisi Sales). Absent (null): the line goes to
  /// the bill's salesperson. [salesName] rides along so the till can name them without a
  /// second read. Null on a line stored before salespeople existed.
  @override
  final String? salesId;
  @override
  final String? salesName;

  /// The serial (IMEI) or production numbers of a numbered product, at most one per unit.
  /// Null on a product without numbers and on lines stored before numbers existed.
  final List<CartSerial>? _serials;

  /// The serial (IMEI) or production numbers of a numbered product, at most one per unit.
  /// Null on a product without numbers and on lines stored before numbers existed.
  @override
  List<CartSerial>? get serials {
    final value = _serials;
    if (value == null) return null;
    if (_serials is EqualUnmodifiableListView) return _serials;
    // ignore: implicit_dynamic_type
    return EqualUnmodifiableListView(value);
  }

  /// The numbered components of a bundle, read from its recipe when it was rung up, so the till
  /// can count them offline. Null on any other line and on a bundle without numbered
  /// components.
  final List<BundleSerialComponent>? _bundleComponents;

  /// The numbered components of a bundle, read from its recipe when it was rung up, so the till
  /// can count them offline. Null on any other line and on a bundle without numbered
  /// components.
  @override
  List<BundleSerialComponent>? get bundleComponents {
    final value = _bundleComponents;
    if (value == null) return null;
    if (_bundleComponents is EqualUnmodifiableListView)
      return _bundleComponents;
    // ignore: implicit_dynamic_type
    return EqualUnmodifiableListView(value);
  }

  /// The numbers of a bundle's components, per component product id.
  final Map<String, List<CartSerial>>? _componentSerials;

  /// The numbers of a bundle's components, per component product id.
  @override
  Map<String, List<CartSerial>>? get componentSerials {
    final value = _componentSerials;
    if (value == null) return null;
    if (_componentSerials is EqualUnmodifiableMapView) return _componentSerials;
    // ignore: implicit_dynamic_type
    return EqualUnmodifiableMapView(value);
  }

  /// Set on an add-on: the menu it belongs to. Null on every other line, and on a line stored
  /// before add-ons existed.
  @override
  final CartAddon? addon;

  /// The text choices of a menu. Null when none was picked.
  final List<CartMenuChoice>? _menuChoices;

  /// The text choices of a menu. Null when none was picked.
  @override
  List<CartMenuChoice>? get menuChoices {
    final value = _menuChoices;
    if (value == null) return null;
    if (_menuChoices is EqualUnmodifiableListView) return _menuChoices;
    // ignore: implicit_dynamic_type
    return EqualUnmodifiableListView(value);
  }

  /// Set on a line a worker charged for a visit. Null on every other line.
  @override
  final CartCharge? charge;

  /// Create a copy of CartLine
  /// with the given fields replaced by the non-null parameter values.
  @override
  @JsonKey(includeFromJson: false, includeToJson: false)
  @pragma('vm:prefer-inline')
  _$CartLineCopyWith<_CartLine> get copyWith =>
      __$CartLineCopyWithImpl<_CartLine>(this, _$identity);

  @override
  bool operator ==(Object other) {
    return identical(this, other) ||
        (other.runtimeType == runtimeType &&
            other is _CartLine &&
            (identical(other.id, id) || other.id == id) &&
            (identical(other.product, product) || other.product == product) &&
            (identical(other.qty, qty) || other.qty == qty) &&
            (identical(other.unitId, unitId) || other.unitId == unitId) &&
            (identical(other.unitFactor, unitFactor) ||
                other.unitFactor == unitFactor) &&
            (identical(other.discountFormula, discountFormula) ||
                other.discountFormula == discountFormula) &&
            (identical(other.discountPercent, discountPercent) ||
                other.discountPercent == discountPercent) &&
            (identical(other.discountAmount, discountAmount) ||
                other.discountAmount == discountAmount) &&
            (identical(other.unitPrice, unitPrice) ||
                other.unitPrice == unitPrice) &&
            (identical(other.priceSource, priceSource) ||
                other.priceSource == priceSource) &&
            (identical(other.initialDiscount, initialDiscount) ||
                other.initialDiscount == initialDiscount) &&
            (identical(other.initialDiscountOverridden,
                    initialDiscountOverridden) ||
                other.initialDiscountOverridden == initialDiscountOverridden) &&
            const DeepCollectionEquality()
                .equals(other.promotions, _promotions) &&
            (identical(other.excludesHeaderDiscount, excludesHeaderDiscount) ||
                other.excludesHeaderDiscount == excludesHeaderDiscount) &&
            (identical(other.note, note) || other.note == note) &&
            (identical(other.salesId, salesId) || other.salesId == salesId) &&
            (identical(other.salesName, salesName) ||
                other.salesName == salesName) &&
            const DeepCollectionEquality().equals(other.serials, _serials) &&
            const DeepCollectionEquality()
                .equals(other.bundleComponents, _bundleComponents) &&
            const DeepCollectionEquality()
                .equals(other.componentSerials, _componentSerials) &&
            (identical(other.addon, addon) || other.addon == addon) &&
            const DeepCollectionEquality()
                .equals(other.menuChoices, _menuChoices) &&
            (identical(other.charge, charge) || other.charge == charge));
  }

  @override
  int get hashCode {
    return Object.hashAll([
      runtimeType,
      id,
      product,
      qty,
      unitId,
      unitFactor,
      discountFormula,
      discountPercent,
      discountAmount,
      unitPrice,
      priceSource,
      initialDiscount,
      initialDiscountOverridden,
      const DeepCollectionEquality().hash(_promotions),
      excludesHeaderDiscount,
      note,
      salesId,
      salesName,
      const DeepCollectionEquality().hash(_serials),
      const DeepCollectionEquality().hash(_bundleComponents),
      const DeepCollectionEquality().hash(_componentSerials),
      addon,
      const DeepCollectionEquality().hash(_menuChoices),
      charge
    ]);
  }

  @override
  String toString() {
    return 'CartLine(id: $id, product: $product, qty: $qty, unitId: $unitId, unitFactor: $unitFactor, discountFormula: $discountFormula, discountPercent: $discountPercent, discountAmount: $discountAmount, unitPrice: $unitPrice, priceSource: $priceSource, initialDiscount: $initialDiscount, initialDiscountOverridden: $initialDiscountOverridden, promotions: $promotions, excludesHeaderDiscount: $excludesHeaderDiscount, note: $note, salesId: $salesId, salesName: $salesName, serials: $serials, bundleComponents: $bundleComponents, componentSerials: $componentSerials, addon: $addon, menuChoices: $menuChoices, charge: $charge)';
  }
}

/// @nodoc
abstract mixin class _$CartLineCopyWith<$Res>
    implements $CartLineCopyWith<$Res> {
  factory _$CartLineCopyWith(_CartLine value, $Res Function(_CartLine) _then) =
      __$CartLineCopyWithImpl;
  @override
  @useResult
  $Res call(
      {String id,
      Product product,
      num qty,
      String? unitId,
      num? unitFactor,
      String? discountFormula,
      num? discountPercent,
      num? discountAmount,
      num? unitPrice,
      PriceSource? priceSource,
      LineInitialDiscount? initialDiscount,
      bool? initialDiscountOverridden,
      List<AppliedLinePromo>? promotions,
      bool? excludesHeaderDiscount,
      String? note,
      String? salesId,
      String? salesName,
      List<CartSerial>? serials,
      List<BundleSerialComponent>? bundleComponents,
      Map<String, List<CartSerial>>? componentSerials,
      CartAddon? addon,
      List<CartMenuChoice>? menuChoices,
      CartCharge? charge});

  @override
  $ProductCopyWith<$Res> get product;
  @override
  $LineInitialDiscountCopyWith<$Res>? get initialDiscount;
  @override
  $CartAddonCopyWith<$Res>? get addon;
  @override
  $CartChargeCopyWith<$Res>? get charge;
}

/// @nodoc
class __$CartLineCopyWithImpl<$Res> implements _$CartLineCopyWith<$Res> {
  __$CartLineCopyWithImpl(this._self, this._then);

  final _CartLine _self;
  final $Res Function(_CartLine) _then;

  /// Create a copy of CartLine
  /// with the given fields replaced by the non-null parameter values.
  @override
  @pragma('vm:prefer-inline')
  $Res call({
    Object? id = null,
    Object? product = null,
    Object? qty = null,
    Object? unitId = freezed,
    Object? unitFactor = freezed,
    Object? discountFormula = freezed,
    Object? discountPercent = freezed,
    Object? discountAmount = freezed,
    Object? unitPrice = freezed,
    Object? priceSource = freezed,
    Object? initialDiscount = freezed,
    Object? initialDiscountOverridden = freezed,
    Object? promotions = freezed,
    Object? excludesHeaderDiscount = freezed,
    Object? note = freezed,
    Object? salesId = freezed,
    Object? salesName = freezed,
    Object? serials = freezed,
    Object? bundleComponents = freezed,
    Object? componentSerials = freezed,
    Object? addon = freezed,
    Object? menuChoices = freezed,
    Object? charge = freezed,
  }) {
    return _then(_CartLine(
      id: null == id
          ? _self.id
          : id // ignore: cast_nullable_to_non_nullable
              as String,
      product: null == product
          ? _self.product
          : product // ignore: cast_nullable_to_non_nullable
              as Product,
      qty: null == qty
          ? _self.qty
          : qty // ignore: cast_nullable_to_non_nullable
              as num,
      unitId: freezed == unitId
          ? _self.unitId
          : unitId // ignore: cast_nullable_to_non_nullable
              as String?,
      unitFactor: freezed == unitFactor
          ? _self.unitFactor
          : unitFactor // ignore: cast_nullable_to_non_nullable
              as num?,
      discountFormula: freezed == discountFormula
          ? _self.discountFormula
          : discountFormula // ignore: cast_nullable_to_non_nullable
              as String?,
      discountPercent: freezed == discountPercent
          ? _self.discountPercent
          : discountPercent // ignore: cast_nullable_to_non_nullable
              as num?,
      discountAmount: freezed == discountAmount
          ? _self.discountAmount
          : discountAmount // ignore: cast_nullable_to_non_nullable
              as num?,
      unitPrice: freezed == unitPrice
          ? _self.unitPrice
          : unitPrice // ignore: cast_nullable_to_non_nullable
              as num?,
      priceSource: freezed == priceSource
          ? _self.priceSource
          : priceSource // ignore: cast_nullable_to_non_nullable
              as PriceSource?,
      initialDiscount: freezed == initialDiscount
          ? _self.initialDiscount
          : initialDiscount // ignore: cast_nullable_to_non_nullable
              as LineInitialDiscount?,
      initialDiscountOverridden: freezed == initialDiscountOverridden
          ? _self.initialDiscountOverridden
          : initialDiscountOverridden // ignore: cast_nullable_to_non_nullable
              as bool?,
      promotions: freezed == promotions
          ? _self._promotions
          : promotions // ignore: cast_nullable_to_non_nullable
              as List<AppliedLinePromo>?,
      excludesHeaderDiscount: freezed == excludesHeaderDiscount
          ? _self.excludesHeaderDiscount
          : excludesHeaderDiscount // ignore: cast_nullable_to_non_nullable
              as bool?,
      note: freezed == note
          ? _self.note
          : note // ignore: cast_nullable_to_non_nullable
              as String?,
      salesId: freezed == salesId
          ? _self.salesId
          : salesId // ignore: cast_nullable_to_non_nullable
              as String?,
      salesName: freezed == salesName
          ? _self.salesName
          : salesName // ignore: cast_nullable_to_non_nullable
              as String?,
      serials: freezed == serials
          ? _self._serials
          : serials // ignore: cast_nullable_to_non_nullable
              as List<CartSerial>?,
      bundleComponents: freezed == bundleComponents
          ? _self._bundleComponents
          : bundleComponents // ignore: cast_nullable_to_non_nullable
              as List<BundleSerialComponent>?,
      componentSerials: freezed == componentSerials
          ? _self._componentSerials
          : componentSerials // ignore: cast_nullable_to_non_nullable
              as Map<String, List<CartSerial>>?,
      addon: freezed == addon
          ? _self.addon
          : addon // ignore: cast_nullable_to_non_nullable
              as CartAddon?,
      menuChoices: freezed == menuChoices
          ? _self._menuChoices
          : menuChoices // ignore: cast_nullable_to_non_nullable
              as List<CartMenuChoice>?,
      charge: freezed == charge
          ? _self.charge
          : charge // ignore: cast_nullable_to_non_nullable
              as CartCharge?,
    ));
  }

  /// Create a copy of CartLine
  /// with the given fields replaced by the non-null parameter values.
  @override
  @pragma('vm:prefer-inline')
  $ProductCopyWith<$Res> get product {
    return $ProductCopyWith<$Res>(_self.product, (value) {
      return _then(_self.copyWith(product: value));
    });
  }

  /// Create a copy of CartLine
  /// with the given fields replaced by the non-null parameter values.
  @override
  @pragma('vm:prefer-inline')
  $LineInitialDiscountCopyWith<$Res>? get initialDiscount {
    if (_self.initialDiscount == null) {
      return null;
    }

    return $LineInitialDiscountCopyWith<$Res>(_self.initialDiscount!, (value) {
      return _then(_self.copyWith(initialDiscount: value));
    });
  }

  /// Create a copy of CartLine
  /// with the given fields replaced by the non-null parameter values.
  @override
  @pragma('vm:prefer-inline')
  $CartAddonCopyWith<$Res>? get addon {
    if (_self.addon == null) {
      return null;
    }

    return $CartAddonCopyWith<$Res>(_self.addon!, (value) {
      return _then(_self.copyWith(addon: value));
    });
  }

  /// Create a copy of CartLine
  /// with the given fields replaced by the non-null parameter values.
  @override
  @pragma('vm:prefer-inline')
  $CartChargeCopyWith<$Res>? get charge {
    if (_self.charge == null) {
      return null;
    }

    return $CartChargeCopyWith<$Res>(_self.charge!, (value) {
      return _then(_self.copyWith(charge: value));
    });
  }
}

/// @nodoc
mixin _$CartUnit {
  String get unitId;
  num get factor;

  /// Create a copy of CartUnit
  /// with the given fields replaced by the non-null parameter values.
  @JsonKey(includeFromJson: false, includeToJson: false)
  @pragma('vm:prefer-inline')
  $CartUnitCopyWith<CartUnit> get copyWith =>
      _$CartUnitCopyWithImpl<CartUnit>(this as CartUnit, _$identity);

  @override
  bool operator ==(Object other) {
    final _this = this as CartUnit;
    return identical(this, other) ||
        (other.runtimeType == runtimeType &&
            other is CartUnit &&
            (identical(other.unitId, _this.unitId) ||
                other.unitId == _this.unitId) &&
            (identical(other.factor, _this.factor) ||
                other.factor == _this.factor));
  }

  @override
  int get hashCode {
    final _this = this as CartUnit;
    return Object.hash(runtimeType, _this.unitId, _this.factor);
  }

  @override
  String toString() {
    final _this = this as CartUnit;
    return 'CartUnit(unitId: ${_this.unitId}, factor: ${_this.factor})';
  }
}

/// @nodoc
abstract mixin class $CartUnitCopyWith<$Res> {
  factory $CartUnitCopyWith(CartUnit value, $Res Function(CartUnit) _then) =
      _$CartUnitCopyWithImpl;
  @useResult
  $Res call({String unitId, num factor});
}

/// @nodoc
class _$CartUnitCopyWithImpl<$Res> implements $CartUnitCopyWith<$Res> {
  _$CartUnitCopyWithImpl(this._self, this._then);

  final CartUnit _self;
  final $Res Function(CartUnit) _then;

  /// Create a copy of CartUnit
  /// with the given fields replaced by the non-null parameter values.
  @pragma('vm:prefer-inline')
  @override
  $Res call({
    Object? unitId = null,
    Object? factor = null,
  }) {
    return _then(CartUnit(
      unitId: null == unitId
          ? _self.unitId
          : unitId // ignore: cast_nullable_to_non_nullable
              as String,
      factor: null == factor
          ? _self.factor
          : factor // ignore: cast_nullable_to_non_nullable
              as num,
    ));
  }
}

/// Adds pattern-matching-related methods to [CartUnit].
extension CartUnitPatterns on CartUnit {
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
    TResult Function(_CartUnit value)? $default, {
    required TResult orElse(),
  }) {
    final _that = this;
    switch (_that) {
      case _CartUnit() when $default != null:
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
    TResult Function(_CartUnit value) $default,
  ) {
    final _that = this;
    switch (_that) {
      case _CartUnit():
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
    TResult? Function(_CartUnit value)? $default,
  ) {
    final _that = this;
    switch (_that) {
      case _CartUnit() when $default != null:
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
    TResult Function(String unitId, num factor)? $default, {
    required TResult orElse(),
  }) {
    final _that = this;
    switch (_that) {
      case _CartUnit() when $default != null:
        return $default(_that.unitId, _that.factor);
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
    TResult Function(String unitId, num factor) $default,
  ) {
    final _that = this;
    switch (_that) {
      case _CartUnit():
        return $default(_that.unitId, _that.factor);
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
    TResult? Function(String unitId, num factor)? $default,
  ) {
    final _that = this;
    switch (_that) {
      case _CartUnit() when $default != null:
        return $default(_that.unitId, _that.factor);
      case _:
        return null;
    }
  }
}

/// @nodoc

class _CartUnit implements CartUnit {
  const _CartUnit({required this.unitId, required this.factor});

  @override
  final String unitId;
  @override
  final num factor;

  /// Create a copy of CartUnit
  /// with the given fields replaced by the non-null parameter values.
  @override
  @JsonKey(includeFromJson: false, includeToJson: false)
  @pragma('vm:prefer-inline')
  _$CartUnitCopyWith<_CartUnit> get copyWith =>
      __$CartUnitCopyWithImpl<_CartUnit>(this, _$identity);

  @override
  bool operator ==(Object other) {
    return identical(this, other) ||
        (other.runtimeType == runtimeType &&
            other is _CartUnit &&
            (identical(other.unitId, unitId) || other.unitId == unitId) &&
            (identical(other.factor, factor) || other.factor == factor));
  }

  @override
  int get hashCode {
    return Object.hash(runtimeType, unitId, factor);
  }

  @override
  String toString() {
    return 'CartUnit(unitId: $unitId, factor: $factor)';
  }
}

/// @nodoc
abstract mixin class _$CartUnitCopyWith<$Res>
    implements $CartUnitCopyWith<$Res> {
  factory _$CartUnitCopyWith(_CartUnit value, $Res Function(_CartUnit) _then) =
      __$CartUnitCopyWithImpl;
  @override
  @useResult
  $Res call({String unitId, num factor});
}

/// @nodoc
class __$CartUnitCopyWithImpl<$Res> implements _$CartUnitCopyWith<$Res> {
  __$CartUnitCopyWithImpl(this._self, this._then);

  final _CartUnit _self;
  final $Res Function(_CartUnit) _then;

  /// Create a copy of CartUnit
  /// with the given fields replaced by the non-null parameter values.
  @override
  @pragma('vm:prefer-inline')
  $Res call({
    Object? unitId = null,
    Object? factor = null,
  }) {
    return _then(_CartUnit(
      unitId: null == unitId
          ? _self.unitId
          : unitId // ignore: cast_nullable_to_non_nullable
              as String,
      factor: null == factor
          ? _self.factor
          : factor // ignore: cast_nullable_to_non_nullable
              as num,
    ));
  }
}

/// @nodoc
mixin _$StaleLineUnit {
  @override
  bool operator ==(Object other) {
    return identical(this, other) ||
        (other.runtimeType == runtimeType && other is StaleLineUnit);
  }

  @override
  int get hashCode => runtimeType.hashCode;

  @override
  String toString() {
    return 'StaleLineUnit()';
  }
}

/// @nodoc
class $StaleLineUnitCopyWith<$Res> {
  $StaleLineUnitCopyWith(StaleLineUnit _, $Res Function(StaleLineUnit) __);
}

/// Adds pattern-matching-related methods to [StaleLineUnit].
extension StaleLineUnitPatterns on StaleLineUnit {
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
  TResult maybeMap<TResult extends Object?>({
    TResult Function(StaleContent value)? content,
    TResult Function(StaleRemoved value)? removed,
    required TResult orElse(),
  }) {
    final _that = this;
    switch (_that) {
      case StaleContent() when content != null:
        return content(_that);
      case StaleRemoved() when removed != null:
        return removed(_that);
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
  TResult map<TResult extends Object?>({
    required TResult Function(StaleContent value) content,
    required TResult Function(StaleRemoved value) removed,
  }) {
    final _that = this;
    switch (_that) {
      case StaleContent():
        return content(_that);
      case StaleRemoved():
        return removed(_that);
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
  TResult? mapOrNull<TResult extends Object?>({
    TResult? Function(StaleContent value)? content,
    TResult? Function(StaleRemoved value)? removed,
  }) {
    final _that = this;
    switch (_that) {
      case StaleContent() when content != null:
        return content(_that);
      case StaleRemoved() when removed != null:
        return removed(_that);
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
  TResult maybeWhen<TResult extends Object?>({
    TResult Function(num factor)? content,
    TResult Function()? removed,
    required TResult orElse(),
  }) {
    final _that = this;
    switch (_that) {
      case StaleContent() when content != null:
        return content(_that.factor);
      case StaleRemoved() when removed != null:
        return removed();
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
  TResult when<TResult extends Object?>({
    required TResult Function(num factor) content,
    required TResult Function() removed,
  }) {
    final _that = this;
    switch (_that) {
      case StaleContent():
        return content(_that.factor);
      case StaleRemoved():
        return removed();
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
  TResult? whenOrNull<TResult extends Object?>({
    TResult? Function(num factor)? content,
    TResult? Function()? removed,
  }) {
    final _that = this;
    switch (_that) {
      case StaleContent() when content != null:
        return content(_that.factor);
      case StaleRemoved() when removed != null:
        return removed();
      case _:
        return null;
    }
  }
}

/// @nodoc

class StaleContent implements StaleLineUnit {
  const StaleContent(this.factor);

  final num factor;

  /// Create a copy of StaleLineUnit
  /// with the given fields replaced by the non-null parameter values.
  @JsonKey(includeFromJson: false, includeToJson: false)
  @pragma('vm:prefer-inline')
  $StaleContentCopyWith<StaleContent> get copyWith =>
      _$StaleContentCopyWithImpl<StaleContent>(this, _$identity);

  @override
  bool operator ==(Object other) {
    return identical(this, other) ||
        (other.runtimeType == runtimeType &&
            other is StaleContent &&
            (identical(other.factor, factor) || other.factor == factor));
  }

  @override
  int get hashCode {
    return Object.hash(runtimeType, factor);
  }

  @override
  String toString() {
    return 'StaleLineUnit.content(factor: $factor)';
  }
}

/// @nodoc
abstract mixin class $StaleContentCopyWith<$Res>
    implements $StaleLineUnitCopyWith<$Res> {
  factory $StaleContentCopyWith(
          StaleContent value, $Res Function(StaleContent) _then) =
      _$StaleContentCopyWithImpl;
  @useResult
  $Res call({num factor});
}

/// @nodoc
class _$StaleContentCopyWithImpl<$Res> implements $StaleContentCopyWith<$Res> {
  _$StaleContentCopyWithImpl(this._self, this._then);

  final StaleContent _self;
  final $Res Function(StaleContent) _then;

  /// Create a copy of StaleLineUnit
  /// with the given fields replaced by the non-null parameter values.
  @pragma('vm:prefer-inline')
  $Res call({
    Object? factor = null,
  }) {
    return _then(StaleContent(
      null == factor
          ? _self.factor
          : factor // ignore: cast_nullable_to_non_nullable
              as num,
    ));
  }
}

/// @nodoc

class StaleRemoved implements StaleLineUnit {
  const StaleRemoved();

  @override
  bool operator ==(Object other) {
    return identical(this, other) ||
        (other.runtimeType == runtimeType && other is StaleRemoved);
  }

  @override
  int get hashCode => runtimeType.hashCode;

  @override
  String toString() {
    return 'StaleLineUnit.removed()';
  }
}

/// @nodoc
mixin _$BillDiscount {
  num? get amount;
  num? get percent;

  /// Create a copy of BillDiscount
  /// with the given fields replaced by the non-null parameter values.
  @JsonKey(includeFromJson: false, includeToJson: false)
  @pragma('vm:prefer-inline')
  $BillDiscountCopyWith<BillDiscount> get copyWith =>
      _$BillDiscountCopyWithImpl<BillDiscount>(
          this as BillDiscount, _$identity);

  @override
  bool operator ==(Object other) {
    final _this = this as BillDiscount;
    return identical(this, other) ||
        (other.runtimeType == runtimeType &&
            other is BillDiscount &&
            (identical(other.amount, _this.amount) ||
                other.amount == _this.amount) &&
            (identical(other.percent, _this.percent) ||
                other.percent == _this.percent));
  }

  @override
  int get hashCode {
    final _this = this as BillDiscount;
    return Object.hash(runtimeType, _this.amount, _this.percent);
  }

  @override
  String toString() {
    final _this = this as BillDiscount;
    return 'BillDiscount(amount: ${_this.amount}, percent: ${_this.percent})';
  }
}

/// @nodoc
abstract mixin class $BillDiscountCopyWith<$Res> {
  factory $BillDiscountCopyWith(
          BillDiscount value, $Res Function(BillDiscount) _then) =
      _$BillDiscountCopyWithImpl;
  @useResult
  $Res call({num? amount, num? percent});
}

/// @nodoc
class _$BillDiscountCopyWithImpl<$Res> implements $BillDiscountCopyWith<$Res> {
  _$BillDiscountCopyWithImpl(this._self, this._then);

  final BillDiscount _self;
  final $Res Function(BillDiscount) _then;

  /// Create a copy of BillDiscount
  /// with the given fields replaced by the non-null parameter values.
  @pragma('vm:prefer-inline')
  @override
  $Res call({
    Object? amount = freezed,
    Object? percent = freezed,
  }) {
    return _then(BillDiscount(
      amount: freezed == amount
          ? _self.amount
          : amount // ignore: cast_nullable_to_non_nullable
              as num?,
      percent: freezed == percent
          ? _self.percent
          : percent // ignore: cast_nullable_to_non_nullable
              as num?,
    ));
  }
}

/// Adds pattern-matching-related methods to [BillDiscount].
extension BillDiscountPatterns on BillDiscount {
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
    TResult Function(_BillDiscount value)? $default, {
    required TResult orElse(),
  }) {
    final _that = this;
    switch (_that) {
      case _BillDiscount() when $default != null:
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
    TResult Function(_BillDiscount value) $default,
  ) {
    final _that = this;
    switch (_that) {
      case _BillDiscount():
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
    TResult? Function(_BillDiscount value)? $default,
  ) {
    final _that = this;
    switch (_that) {
      case _BillDiscount() when $default != null:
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
    TResult Function(num? amount, num? percent)? $default, {
    required TResult orElse(),
  }) {
    final _that = this;
    switch (_that) {
      case _BillDiscount() when $default != null:
        return $default(_that.amount, _that.percent);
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
    TResult Function(num? amount, num? percent) $default,
  ) {
    final _that = this;
    switch (_that) {
      case _BillDiscount():
        return $default(_that.amount, _that.percent);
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
    TResult? Function(num? amount, num? percent)? $default,
  ) {
    final _that = this;
    switch (_that) {
      case _BillDiscount() when $default != null:
        return $default(_that.amount, _that.percent);
      case _:
        return null;
    }
  }
}

/// @nodoc

class _BillDiscount implements BillDiscount {
  const _BillDiscount({this.amount, this.percent});

  @override
  final num? amount;
  @override
  final num? percent;

  /// Create a copy of BillDiscount
  /// with the given fields replaced by the non-null parameter values.
  @override
  @JsonKey(includeFromJson: false, includeToJson: false)
  @pragma('vm:prefer-inline')
  _$BillDiscountCopyWith<_BillDiscount> get copyWith =>
      __$BillDiscountCopyWithImpl<_BillDiscount>(this, _$identity);

  @override
  bool operator ==(Object other) {
    return identical(this, other) ||
        (other.runtimeType == runtimeType &&
            other is _BillDiscount &&
            (identical(other.amount, amount) || other.amount == amount) &&
            (identical(other.percent, percent) || other.percent == percent));
  }

  @override
  int get hashCode {
    return Object.hash(runtimeType, amount, percent);
  }

  @override
  String toString() {
    return 'BillDiscount(amount: $amount, percent: $percent)';
  }
}

/// @nodoc
abstract mixin class _$BillDiscountCopyWith<$Res>
    implements $BillDiscountCopyWith<$Res> {
  factory _$BillDiscountCopyWith(
          _BillDiscount value, $Res Function(_BillDiscount) _then) =
      __$BillDiscountCopyWithImpl;
  @override
  @useResult
  $Res call({num? amount, num? percent});
}

/// @nodoc
class __$BillDiscountCopyWithImpl<$Res>
    implements _$BillDiscountCopyWith<$Res> {
  __$BillDiscountCopyWithImpl(this._self, this._then);

  final _BillDiscount _self;
  final $Res Function(_BillDiscount) _then;

  /// Create a copy of BillDiscount
  /// with the given fields replaced by the non-null parameter values.
  @override
  @pragma('vm:prefer-inline')
  $Res call({
    Object? amount = freezed,
    Object? percent = freezed,
  }) {
    return _then(_BillDiscount(
      amount: freezed == amount
          ? _self.amount
          : amount // ignore: cast_nullable_to_non_nullable
              as num?,
      percent: freezed == percent
          ? _self.percent
          : percent // ignore: cast_nullable_to_non_nullable
              as num?,
    ));
  }
}

// dart format on
