// GENERATED CODE - DO NOT MODIFY BY HAND
// coverage:ignore-file
// ignore_for_file: type=lint, type=warning, deprecated_member_use, deprecated_member_use_from_same_package
// ignore_for_file: unused_element, deprecated_member_use, deprecated_member_use_from_same_package, use_function_type_syntax_for_parameters, unnecessary_const, avoid_init_to_null, invalid_override_different_default_values_named, prefer_expression_function_bodies, annotate_overrides, invalid_annotation_target, unnecessary_question_mark

part of 'pos_serial.dart';

// **************************************************************************
// FreezedGenerator
// **************************************************************************

// GENERATED CODE - DO NOT MODIFY BY HAND
// dart format off
T _$identity<T>(T value) => value;

/// @nodoc
mixin _$CartSerial {
  String get number;

  /// Always 1 for a UNIQUE number. A number read without one counts one unit, as the source's
  /// `positive(undefined)` does.
  num get quantity;
  String? get expiryDate;
  String? get serialNumberId;

  /// Typed or scanned offline and not in the device's cache: the server decides when the sale
  /// is sent. Only ever `true` or absent.
  bool? get unseen;

  /// Create a copy of CartSerial
  /// with the given fields replaced by the non-null parameter values.
  @JsonKey(includeFromJson: false, includeToJson: false)
  @pragma('vm:prefer-inline')
  $CartSerialCopyWith<CartSerial> get copyWith =>
      _$CartSerialCopyWithImpl<CartSerial>(this as CartSerial, _$identity);

  /// Serializes this CartSerial to a JSON map.
  Map<String, dynamic> toJson();

  @override
  bool operator ==(Object other) {
    final _this = this as CartSerial;
    return identical(this, other) ||
        (other.runtimeType == runtimeType &&
            other is CartSerial &&
            (identical(other.number, _this.number) ||
                other.number == _this.number) &&
            (identical(other.quantity, _this.quantity) ||
                other.quantity == _this.quantity) &&
            (identical(other.expiryDate, _this.expiryDate) ||
                other.expiryDate == _this.expiryDate) &&
            (identical(other.serialNumberId, _this.serialNumberId) ||
                other.serialNumberId == _this.serialNumberId) &&
            (identical(other.unseen, _this.unseen) ||
                other.unseen == _this.unseen));
  }

  @JsonKey(includeFromJson: false, includeToJson: false)
  @override
  int get hashCode {
    final _this = this as CartSerial;
    return Object.hash(runtimeType, _this.number, _this.quantity,
        _this.expiryDate, _this.serialNumberId, _this.unseen);
  }

  @override
  String toString() {
    final _this = this as CartSerial;
    return 'CartSerial(number: ${_this.number}, quantity: ${_this.quantity}, expiryDate: ${_this.expiryDate}, serialNumberId: ${_this.serialNumberId}, unseen: ${_this.unseen})';
  }
}

/// @nodoc
abstract mixin class $CartSerialCopyWith<$Res> {
  factory $CartSerialCopyWith(
          CartSerial value, $Res Function(CartSerial) _then) =
      _$CartSerialCopyWithImpl;
  @useResult
  $Res call(
      {String number,
      num quantity,
      String? expiryDate,
      String? serialNumberId,
      bool? unseen});
}

/// @nodoc
class _$CartSerialCopyWithImpl<$Res> implements $CartSerialCopyWith<$Res> {
  _$CartSerialCopyWithImpl(this._self, this._then);

  final CartSerial _self;
  final $Res Function(CartSerial) _then;

  /// Create a copy of CartSerial
  /// with the given fields replaced by the non-null parameter values.
  @pragma('vm:prefer-inline')
  @override
  $Res call({
    Object? number = null,
    Object? quantity = null,
    Object? expiryDate = freezed,
    Object? serialNumberId = freezed,
    Object? unseen = freezed,
  }) {
    return _then(CartSerial(
      number: null == number
          ? _self.number
          : number // ignore: cast_nullable_to_non_nullable
              as String,
      quantity: null == quantity
          ? _self.quantity
          : quantity // ignore: cast_nullable_to_non_nullable
              as num,
      expiryDate: freezed == expiryDate
          ? _self.expiryDate
          : expiryDate // ignore: cast_nullable_to_non_nullable
              as String?,
      serialNumberId: freezed == serialNumberId
          ? _self.serialNumberId
          : serialNumberId // ignore: cast_nullable_to_non_nullable
              as String?,
      unseen: freezed == unseen
          ? _self.unseen
          : unseen // ignore: cast_nullable_to_non_nullable
              as bool?,
    ));
  }
}

/// Adds pattern-matching-related methods to [CartSerial].
extension CartSerialPatterns on CartSerial {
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
    TResult Function(_CartSerial value)? $default, {
    required TResult orElse(),
  }) {
    final _that = this;
    switch (_that) {
      case _CartSerial() when $default != null:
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
    TResult Function(_CartSerial value) $default,
  ) {
    final _that = this;
    switch (_that) {
      case _CartSerial():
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
    TResult? Function(_CartSerial value)? $default,
  ) {
    final _that = this;
    switch (_that) {
      case _CartSerial() when $default != null:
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
    TResult Function(String number, num quantity, String? expiryDate,
            String? serialNumberId, bool? unseen)?
        $default, {
    required TResult orElse(),
  }) {
    final _that = this;
    switch (_that) {
      case _CartSerial() when $default != null:
        return $default(_that.number, _that.quantity, _that.expiryDate,
            _that.serialNumberId, _that.unseen);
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
    TResult Function(String number, num quantity, String? expiryDate,
            String? serialNumberId, bool? unseen)
        $default,
  ) {
    final _that = this;
    switch (_that) {
      case _CartSerial():
        return $default(_that.number, _that.quantity, _that.expiryDate,
            _that.serialNumberId, _that.unseen);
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
    TResult? Function(String number, num quantity, String? expiryDate,
            String? serialNumberId, bool? unseen)?
        $default,
  ) {
    final _that = this;
    switch (_that) {
      case _CartSerial() when $default != null:
        return $default(_that.number, _that.quantity, _that.expiryDate,
            _that.serialNumberId, _that.unseen);
      case _:
        return null;
    }
  }
}

/// @nodoc
@JsonSerializable()
class _CartSerial implements CartSerial {
  const _CartSerial(
      {required this.number,
      this.quantity = 1,
      this.expiryDate,
      this.serialNumberId,
      this.unseen});
  factory _CartSerial.fromJson(Map<String, dynamic> json) =>
      _$CartSerialFromJson(json);

  @override
  final String number;

  /// Always 1 for a UNIQUE number. A number read without one counts one unit, as the source's
  /// `positive(undefined)` does.
  @override
  @JsonKey()
  final num quantity;
  @override
  final String? expiryDate;
  @override
  final String? serialNumberId;

  /// Typed or scanned offline and not in the device's cache: the server decides when the sale
  /// is sent. Only ever `true` or absent.
  @override
  final bool? unseen;

  /// Create a copy of CartSerial
  /// with the given fields replaced by the non-null parameter values.
  @override
  @JsonKey(includeFromJson: false, includeToJson: false)
  @pragma('vm:prefer-inline')
  _$CartSerialCopyWith<_CartSerial> get copyWith =>
      __$CartSerialCopyWithImpl<_CartSerial>(this, _$identity);

  @override
  Map<String, dynamic> toJson() {
    return _$CartSerialToJson(
      this,
    );
  }

  @override
  bool operator ==(Object other) {
    return identical(this, other) ||
        (other.runtimeType == runtimeType &&
            other is _CartSerial &&
            (identical(other.number, number) || other.number == number) &&
            (identical(other.quantity, quantity) ||
                other.quantity == quantity) &&
            (identical(other.expiryDate, expiryDate) ||
                other.expiryDate == expiryDate) &&
            (identical(other.serialNumberId, serialNumberId) ||
                other.serialNumberId == serialNumberId) &&
            (identical(other.unseen, unseen) || other.unseen == unseen));
  }

  @JsonKey(includeFromJson: false, includeToJson: false)
  @override
  int get hashCode {
    return Object.hash(
        runtimeType, number, quantity, expiryDate, serialNumberId, unseen);
  }

  @override
  String toString() {
    return 'CartSerial(number: $number, quantity: $quantity, expiryDate: $expiryDate, serialNumberId: $serialNumberId, unseen: $unseen)';
  }
}

/// @nodoc
abstract mixin class _$CartSerialCopyWith<$Res>
    implements $CartSerialCopyWith<$Res> {
  factory _$CartSerialCopyWith(
          _CartSerial value, $Res Function(_CartSerial) _then) =
      __$CartSerialCopyWithImpl;
  @override
  @useResult
  $Res call(
      {String number,
      num quantity,
      String? expiryDate,
      String? serialNumberId,
      bool? unseen});
}

/// @nodoc
class __$CartSerialCopyWithImpl<$Res> implements _$CartSerialCopyWith<$Res> {
  __$CartSerialCopyWithImpl(this._self, this._then);

  final _CartSerial _self;
  final $Res Function(_CartSerial) _then;

  /// Create a copy of CartSerial
  /// with the given fields replaced by the non-null parameter values.
  @override
  @pragma('vm:prefer-inline')
  $Res call({
    Object? number = null,
    Object? quantity = null,
    Object? expiryDate = freezed,
    Object? serialNumberId = freezed,
    Object? unseen = freezed,
  }) {
    return _then(_CartSerial(
      number: null == number
          ? _self.number
          : number // ignore: cast_nullable_to_non_nullable
              as String,
      quantity: null == quantity
          ? _self.quantity
          : quantity // ignore: cast_nullable_to_non_nullable
              as num,
      expiryDate: freezed == expiryDate
          ? _self.expiryDate
          : expiryDate // ignore: cast_nullable_to_non_nullable
              as String?,
      serialNumberId: freezed == serialNumberId
          ? _self.serialNumberId
          : serialNumberId // ignore: cast_nullable_to_non_nullable
              as String?,
      unseen: freezed == unseen
          ? _self.unseen
          : unseen // ignore: cast_nullable_to_non_nullable
              as bool?,
    ));
  }
}

/// @nodoc
mixin _$TakenSerial {
  String get productId;
  String get number;
  num get quantity;

  /// Create a copy of TakenSerial
  /// with the given fields replaced by the non-null parameter values.
  @JsonKey(includeFromJson: false, includeToJson: false)
  @pragma('vm:prefer-inline')
  $TakenSerialCopyWith<TakenSerial> get copyWith =>
      _$TakenSerialCopyWithImpl<TakenSerial>(this as TakenSerial, _$identity);

  @override
  bool operator ==(Object other) {
    final _this = this as TakenSerial;
    return identical(this, other) ||
        (other.runtimeType == runtimeType &&
            other is TakenSerial &&
            (identical(other.productId, _this.productId) ||
                other.productId == _this.productId) &&
            (identical(other.number, _this.number) ||
                other.number == _this.number) &&
            (identical(other.quantity, _this.quantity) ||
                other.quantity == _this.quantity));
  }

  @override
  int get hashCode {
    final _this = this as TakenSerial;
    return Object.hash(
        runtimeType, _this.productId, _this.number, _this.quantity);
  }

  @override
  String toString() {
    final _this = this as TakenSerial;
    return 'TakenSerial(productId: ${_this.productId}, number: ${_this.number}, quantity: ${_this.quantity})';
  }
}

/// @nodoc
abstract mixin class $TakenSerialCopyWith<$Res> {
  factory $TakenSerialCopyWith(
          TakenSerial value, $Res Function(TakenSerial) _then) =
      _$TakenSerialCopyWithImpl;
  @useResult
  $Res call({String productId, String number, num quantity});
}

/// @nodoc
class _$TakenSerialCopyWithImpl<$Res> implements $TakenSerialCopyWith<$Res> {
  _$TakenSerialCopyWithImpl(this._self, this._then);

  final TakenSerial _self;
  final $Res Function(TakenSerial) _then;

  /// Create a copy of TakenSerial
  /// with the given fields replaced by the non-null parameter values.
  @pragma('vm:prefer-inline')
  @override
  $Res call({
    Object? productId = null,
    Object? number = null,
    Object? quantity = null,
  }) {
    return _then(TakenSerial(
      productId: null == productId
          ? _self.productId
          : productId // ignore: cast_nullable_to_non_nullable
              as String,
      number: null == number
          ? _self.number
          : number // ignore: cast_nullable_to_non_nullable
              as String,
      quantity: null == quantity
          ? _self.quantity
          : quantity // ignore: cast_nullable_to_non_nullable
              as num,
    ));
  }
}

/// Adds pattern-matching-related methods to [TakenSerial].
extension TakenSerialPatterns on TakenSerial {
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
    TResult Function(_TakenSerial value)? $default, {
    required TResult orElse(),
  }) {
    final _that = this;
    switch (_that) {
      case _TakenSerial() when $default != null:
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
    TResult Function(_TakenSerial value) $default,
  ) {
    final _that = this;
    switch (_that) {
      case _TakenSerial():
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
    TResult? Function(_TakenSerial value)? $default,
  ) {
    final _that = this;
    switch (_that) {
      case _TakenSerial() when $default != null:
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
    TResult Function(String productId, String number, num quantity)? $default, {
    required TResult orElse(),
  }) {
    final _that = this;
    switch (_that) {
      case _TakenSerial() when $default != null:
        return $default(_that.productId, _that.number, _that.quantity);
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
    TResult Function(String productId, String number, num quantity) $default,
  ) {
    final _that = this;
    switch (_that) {
      case _TakenSerial():
        return $default(_that.productId, _that.number, _that.quantity);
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
    TResult? Function(String productId, String number, num quantity)? $default,
  ) {
    final _that = this;
    switch (_that) {
      case _TakenSerial() when $default != null:
        return $default(_that.productId, _that.number, _that.quantity);
      case _:
        return null;
    }
  }
}

/// @nodoc

class _TakenSerial implements TakenSerial {
  const _TakenSerial(
      {required this.productId, required this.number, required this.quantity});

  @override
  final String productId;
  @override
  final String number;
  @override
  final num quantity;

  /// Create a copy of TakenSerial
  /// with the given fields replaced by the non-null parameter values.
  @override
  @JsonKey(includeFromJson: false, includeToJson: false)
  @pragma('vm:prefer-inline')
  _$TakenSerialCopyWith<_TakenSerial> get copyWith =>
      __$TakenSerialCopyWithImpl<_TakenSerial>(this, _$identity);

  @override
  bool operator ==(Object other) {
    return identical(this, other) ||
        (other.runtimeType == runtimeType &&
            other is _TakenSerial &&
            (identical(other.productId, productId) ||
                other.productId == productId) &&
            (identical(other.number, number) || other.number == number) &&
            (identical(other.quantity, quantity) ||
                other.quantity == quantity));
  }

  @override
  int get hashCode {
    return Object.hash(runtimeType, productId, number, quantity);
  }

  @override
  String toString() {
    return 'TakenSerial(productId: $productId, number: $number, quantity: $quantity)';
  }
}

/// @nodoc
abstract mixin class _$TakenSerialCopyWith<$Res>
    implements $TakenSerialCopyWith<$Res> {
  factory _$TakenSerialCopyWith(
          _TakenSerial value, $Res Function(_TakenSerial) _then) =
      __$TakenSerialCopyWithImpl;
  @override
  @useResult
  $Res call({String productId, String number, num quantity});
}

/// @nodoc
class __$TakenSerialCopyWithImpl<$Res> implements _$TakenSerialCopyWith<$Res> {
  __$TakenSerialCopyWithImpl(this._self, this._then);

  final _TakenSerial _self;
  final $Res Function(_TakenSerial) _then;

  /// Create a copy of TakenSerial
  /// with the given fields replaced by the non-null parameter values.
  @override
  @pragma('vm:prefer-inline')
  $Res call({
    Object? productId = null,
    Object? number = null,
    Object? quantity = null,
  }) {
    return _then(_TakenSerial(
      productId: null == productId
          ? _self.productId
          : productId // ignore: cast_nullable_to_non_nullable
              as String,
      number: null == number
          ? _self.number
          : number // ignore: cast_nullable_to_non_nullable
              as String,
      quantity: null == quantity
          ? _self.quantity
          : quantity // ignore: cast_nullable_to_non_nullable
              as num,
    ));
  }
}

/// @nodoc
mixin _$AddSerialResult {
  @override
  bool operator ==(Object other) {
    return identical(this, other) ||
        (other.runtimeType == runtimeType && other is AddSerialResult);
  }

  @override
  int get hashCode => runtimeType.hashCode;

  @override
  String toString() {
    return 'AddSerialResult()';
  }
}

/// @nodoc
class $AddSerialResultCopyWith<$Res> {
  $AddSerialResultCopyWith(
      AddSerialResult _, $Res Function(AddSerialResult) __);
}

/// Adds pattern-matching-related methods to [AddSerialResult].
extension AddSerialResultPatterns on AddSerialResult {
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
    TResult Function(AddSerialOk value)? ok,
    TResult Function(AddSerialFailed value)? failed,
    required TResult orElse(),
  }) {
    final _that = this;
    switch (_that) {
      case AddSerialOk() when ok != null:
        return ok(_that);
      case AddSerialFailed() when failed != null:
        return failed(_that);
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
    required TResult Function(AddSerialOk value) ok,
    required TResult Function(AddSerialFailed value) failed,
  }) {
    final _that = this;
    switch (_that) {
      case AddSerialOk():
        return ok(_that);
      case AddSerialFailed():
        return failed(_that);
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
    TResult? Function(AddSerialOk value)? ok,
    TResult? Function(AddSerialFailed value)? failed,
  }) {
    final _that = this;
    switch (_that) {
      case AddSerialOk() when ok != null:
        return ok(_that);
      case AddSerialFailed() when failed != null:
        return failed(_that);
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
    TResult Function(List<CartLine> lines)? ok,
    TResult Function(
            SerialErrorCode code, String number, SerialHeldWhere? where)?
        failed,
    required TResult orElse(),
  }) {
    final _that = this;
    switch (_that) {
      case AddSerialOk() when ok != null:
        return ok(_that.lines);
      case AddSerialFailed() when failed != null:
        return failed(_that.code, _that.number, _that.where);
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
    required TResult Function(List<CartLine> lines) ok,
    required TResult Function(
            SerialErrorCode code, String number, SerialHeldWhere? where)
        failed,
  }) {
    final _that = this;
    switch (_that) {
      case AddSerialOk():
        return ok(_that.lines);
      case AddSerialFailed():
        return failed(_that.code, _that.number, _that.where);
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
    TResult? Function(List<CartLine> lines)? ok,
    TResult? Function(
            SerialErrorCode code, String number, SerialHeldWhere? where)?
        failed,
  }) {
    final _that = this;
    switch (_that) {
      case AddSerialOk() when ok != null:
        return ok(_that.lines);
      case AddSerialFailed() when failed != null:
        return failed(_that.code, _that.number, _that.where);
      case _:
        return null;
    }
  }
}

/// @nodoc

class AddSerialOk implements AddSerialResult {
  const AddSerialOk(List<CartLine> lines) : _lines = lines;

  final List<CartLine> _lines;
  List<CartLine> get lines {
    if (_lines is EqualUnmodifiableListView) return _lines;
    // ignore: implicit_dynamic_type
    return EqualUnmodifiableListView(_lines);
  }

  /// Create a copy of AddSerialResult
  /// with the given fields replaced by the non-null parameter values.
  @JsonKey(includeFromJson: false, includeToJson: false)
  @pragma('vm:prefer-inline')
  $AddSerialOkCopyWith<AddSerialOk> get copyWith =>
      _$AddSerialOkCopyWithImpl<AddSerialOk>(this, _$identity);

  @override
  bool operator ==(Object other) {
    return identical(this, other) ||
        (other.runtimeType == runtimeType &&
            other is AddSerialOk &&
            const DeepCollectionEquality().equals(other.lines, _lines));
  }

  @override
  int get hashCode {
    return Object.hash(
        runtimeType, const DeepCollectionEquality().hash(_lines));
  }

  @override
  String toString() {
    return 'AddSerialResult.ok(lines: $lines)';
  }
}

/// @nodoc
abstract mixin class $AddSerialOkCopyWith<$Res>
    implements $AddSerialResultCopyWith<$Res> {
  factory $AddSerialOkCopyWith(
          AddSerialOk value, $Res Function(AddSerialOk) _then) =
      _$AddSerialOkCopyWithImpl;
  @useResult
  $Res call({List<CartLine> lines});
}

/// @nodoc
class _$AddSerialOkCopyWithImpl<$Res> implements $AddSerialOkCopyWith<$Res> {
  _$AddSerialOkCopyWithImpl(this._self, this._then);

  final AddSerialOk _self;
  final $Res Function(AddSerialOk) _then;

  /// Create a copy of AddSerialResult
  /// with the given fields replaced by the non-null parameter values.
  @pragma('vm:prefer-inline')
  $Res call({
    Object? lines = null,
  }) {
    return _then(AddSerialOk(
      null == lines
          ? _self._lines
          : lines // ignore: cast_nullable_to_non_nullable
              as List<CartLine>,
    ));
  }
}

/// @nodoc

class AddSerialFailed implements AddSerialResult {
  const AddSerialFailed({required this.code, required this.number, this.where});

  final SerialErrorCode code;
  final String number;
  final SerialHeldWhere? where;

  /// Create a copy of AddSerialResult
  /// with the given fields replaced by the non-null parameter values.
  @JsonKey(includeFromJson: false, includeToJson: false)
  @pragma('vm:prefer-inline')
  $AddSerialFailedCopyWith<AddSerialFailed> get copyWith =>
      _$AddSerialFailedCopyWithImpl<AddSerialFailed>(this, _$identity);

  @override
  bool operator ==(Object other) {
    return identical(this, other) ||
        (other.runtimeType == runtimeType &&
            other is AddSerialFailed &&
            (identical(other.code, code) || other.code == code) &&
            (identical(other.number, number) || other.number == number) &&
            (identical(other.where, where) || other.where == where));
  }

  @override
  int get hashCode {
    return Object.hash(runtimeType, code, number, where);
  }

  @override
  String toString() {
    return 'AddSerialResult.failed(code: $code, number: $number, where: $where)';
  }
}

/// @nodoc
abstract mixin class $AddSerialFailedCopyWith<$Res>
    implements $AddSerialResultCopyWith<$Res> {
  factory $AddSerialFailedCopyWith(
          AddSerialFailed value, $Res Function(AddSerialFailed) _then) =
      _$AddSerialFailedCopyWithImpl;
  @useResult
  $Res call({SerialErrorCode code, String number, SerialHeldWhere? where});
}

/// @nodoc
class _$AddSerialFailedCopyWithImpl<$Res>
    implements $AddSerialFailedCopyWith<$Res> {
  _$AddSerialFailedCopyWithImpl(this._self, this._then);

  final AddSerialFailed _self;
  final $Res Function(AddSerialFailed) _then;

  /// Create a copy of AddSerialResult
  /// with the given fields replaced by the non-null parameter values.
  @pragma('vm:prefer-inline')
  $Res call({
    Object? code = null,
    Object? number = null,
    Object? where = freezed,
  }) {
    return _then(AddSerialFailed(
      code: null == code
          ? _self.code
          : code // ignore: cast_nullable_to_non_nullable
              as SerialErrorCode,
      number: null == number
          ? _self.number
          : number // ignore: cast_nullable_to_non_nullable
              as String,
      where: freezed == where
          ? _self.where
          : where // ignore: cast_nullable_to_non_nullable
              as SerialHeldWhere?,
    ));
  }
}

/// @nodoc
mixin _$SplitSerialResult {
  @override
  bool operator ==(Object other) {
    return identical(this, other) ||
        (other.runtimeType == runtimeType && other is SplitSerialResult);
  }

  @override
  int get hashCode => runtimeType.hashCode;

  @override
  String toString() {
    return 'SplitSerialResult()';
  }
}

/// @nodoc
class $SplitSerialResultCopyWith<$Res> {
  $SplitSerialResultCopyWith(
      SplitSerialResult _, $Res Function(SplitSerialResult) __);
}

/// Adds pattern-matching-related methods to [SplitSerialResult].
extension SplitSerialResultPatterns on SplitSerialResult {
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
    TResult Function(SplitSerialOk value)? ok,
    TResult Function(SplitSerialFailed value)? failed,
    required TResult orElse(),
  }) {
    final _that = this;
    switch (_that) {
      case SplitSerialOk() when ok != null:
        return ok(_that);
      case SplitSerialFailed() when failed != null:
        return failed(_that);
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
    required TResult Function(SplitSerialOk value) ok,
    required TResult Function(SplitSerialFailed value) failed,
  }) {
    final _that = this;
    switch (_that) {
      case SplitSerialOk():
        return ok(_that);
      case SplitSerialFailed():
        return failed(_that);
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
    TResult? Function(SplitSerialOk value)? ok,
    TResult? Function(SplitSerialFailed value)? failed,
  }) {
    final _that = this;
    switch (_that) {
      case SplitSerialOk() when ok != null:
        return ok(_that);
      case SplitSerialFailed() when failed != null:
        return failed(_that);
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
    TResult Function(List<CartSerial> picked, List<CartSerial> remaining)? ok,
    TResult Function(SplitSerialError code)? failed,
    required TResult orElse(),
  }) {
    final _that = this;
    switch (_that) {
      case SplitSerialOk() when ok != null:
        return ok(_that.picked, _that.remaining);
      case SplitSerialFailed() when failed != null:
        return failed(_that.code);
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
    required TResult Function(
            List<CartSerial> picked, List<CartSerial> remaining)
        ok,
    required TResult Function(SplitSerialError code) failed,
  }) {
    final _that = this;
    switch (_that) {
      case SplitSerialOk():
        return ok(_that.picked, _that.remaining);
      case SplitSerialFailed():
        return failed(_that.code);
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
    TResult? Function(List<CartSerial> picked, List<CartSerial> remaining)? ok,
    TResult? Function(SplitSerialError code)? failed,
  }) {
    final _that = this;
    switch (_that) {
      case SplitSerialOk() when ok != null:
        return ok(_that.picked, _that.remaining);
      case SplitSerialFailed() when failed != null:
        return failed(_that.code);
      case _:
        return null;
    }
  }
}

/// @nodoc

class SplitSerialOk implements SplitSerialResult {
  const SplitSerialOk(
      {required List<CartSerial> picked, required List<CartSerial> remaining})
      : _picked = picked,
        _remaining = remaining;

  final List<CartSerial> _picked;
  List<CartSerial> get picked {
    if (_picked is EqualUnmodifiableListView) return _picked;
    // ignore: implicit_dynamic_type
    return EqualUnmodifiableListView(_picked);
  }

  final List<CartSerial> _remaining;
  List<CartSerial> get remaining {
    if (_remaining is EqualUnmodifiableListView) return _remaining;
    // ignore: implicit_dynamic_type
    return EqualUnmodifiableListView(_remaining);
  }

  /// Create a copy of SplitSerialResult
  /// with the given fields replaced by the non-null parameter values.
  @JsonKey(includeFromJson: false, includeToJson: false)
  @pragma('vm:prefer-inline')
  $SplitSerialOkCopyWith<SplitSerialOk> get copyWith =>
      _$SplitSerialOkCopyWithImpl<SplitSerialOk>(this, _$identity);

  @override
  bool operator ==(Object other) {
    return identical(this, other) ||
        (other.runtimeType == runtimeType &&
            other is SplitSerialOk &&
            const DeepCollectionEquality().equals(other.picked, _picked) &&
            const DeepCollectionEquality().equals(other.remaining, _remaining));
  }

  @override
  int get hashCode {
    return Object.hash(
        runtimeType,
        const DeepCollectionEquality().hash(_picked),
        const DeepCollectionEquality().hash(_remaining));
  }

  @override
  String toString() {
    return 'SplitSerialResult.ok(picked: $picked, remaining: $remaining)';
  }
}

/// @nodoc
abstract mixin class $SplitSerialOkCopyWith<$Res>
    implements $SplitSerialResultCopyWith<$Res> {
  factory $SplitSerialOkCopyWith(
          SplitSerialOk value, $Res Function(SplitSerialOk) _then) =
      _$SplitSerialOkCopyWithImpl;
  @useResult
  $Res call({List<CartSerial> picked, List<CartSerial> remaining});
}

/// @nodoc
class _$SplitSerialOkCopyWithImpl<$Res>
    implements $SplitSerialOkCopyWith<$Res> {
  _$SplitSerialOkCopyWithImpl(this._self, this._then);

  final SplitSerialOk _self;
  final $Res Function(SplitSerialOk) _then;

  /// Create a copy of SplitSerialResult
  /// with the given fields replaced by the non-null parameter values.
  @pragma('vm:prefer-inline')
  $Res call({
    Object? picked = null,
    Object? remaining = null,
  }) {
    return _then(SplitSerialOk(
      picked: null == picked
          ? _self._picked
          : picked // ignore: cast_nullable_to_non_nullable
              as List<CartSerial>,
      remaining: null == remaining
          ? _self._remaining
          : remaining // ignore: cast_nullable_to_non_nullable
              as List<CartSerial>,
    ));
  }
}

/// @nodoc

class SplitSerialFailed implements SplitSerialResult {
  const SplitSerialFailed(this.code);

  final SplitSerialError code;

  /// Create a copy of SplitSerialResult
  /// with the given fields replaced by the non-null parameter values.
  @JsonKey(includeFromJson: false, includeToJson: false)
  @pragma('vm:prefer-inline')
  $SplitSerialFailedCopyWith<SplitSerialFailed> get copyWith =>
      _$SplitSerialFailedCopyWithImpl<SplitSerialFailed>(this, _$identity);

  @override
  bool operator ==(Object other) {
    return identical(this, other) ||
        (other.runtimeType == runtimeType &&
            other is SplitSerialFailed &&
            (identical(other.code, code) || other.code == code));
  }

  @override
  int get hashCode {
    return Object.hash(runtimeType, code);
  }

  @override
  String toString() {
    return 'SplitSerialResult.failed(code: $code)';
  }
}

/// @nodoc
abstract mixin class $SplitSerialFailedCopyWith<$Res>
    implements $SplitSerialResultCopyWith<$Res> {
  factory $SplitSerialFailedCopyWith(
          SplitSerialFailed value, $Res Function(SplitSerialFailed) _then) =
      _$SplitSerialFailedCopyWithImpl;
  @useResult
  $Res call({SplitSerialError code});
}

/// @nodoc
class _$SplitSerialFailedCopyWithImpl<$Res>
    implements $SplitSerialFailedCopyWith<$Res> {
  _$SplitSerialFailedCopyWithImpl(this._self, this._then);

  final SplitSerialFailed _self;
  final $Res Function(SplitSerialFailed) _then;

  /// Create a copy of SplitSerialResult
  /// with the given fields replaced by the non-null parameter values.
  @pragma('vm:prefer-inline')
  $Res call({
    Object? code = null,
  }) {
    return _then(SplitSerialFailed(
      null == code
          ? _self.code
          : code // ignore: cast_nullable_to_non_nullable
              as SplitSerialError,
    ));
  }
}

/// @nodoc
mixin _$SerialPick {
  List<String>? get numbers;
  Map<String, num>? get quantities;

  /// Create a copy of SerialPick
  /// with the given fields replaced by the non-null parameter values.
  @JsonKey(includeFromJson: false, includeToJson: false)
  @pragma('vm:prefer-inline')
  $SerialPickCopyWith<SerialPick> get copyWith =>
      _$SerialPickCopyWithImpl<SerialPick>(this as SerialPick, _$identity);

  @override
  bool operator ==(Object other) {
    final _this = this as SerialPick;
    return identical(this, other) ||
        (other.runtimeType == runtimeType &&
            other is SerialPick &&
            const DeepCollectionEquality()
                .equals(other.numbers, _this.numbers) &&
            const DeepCollectionEquality()
                .equals(other.quantities, _this.quantities));
  }

  @override
  int get hashCode {
    final _this = this as SerialPick;
    return Object.hash(
        runtimeType,
        const DeepCollectionEquality().hash(_this.numbers),
        const DeepCollectionEquality().hash(_this.quantities));
  }

  @override
  String toString() {
    final _this = this as SerialPick;
    return 'SerialPick(numbers: ${_this.numbers}, quantities: ${_this.quantities})';
  }
}

/// @nodoc
abstract mixin class $SerialPickCopyWith<$Res> {
  factory $SerialPickCopyWith(
          SerialPick value, $Res Function(SerialPick) _then) =
      _$SerialPickCopyWithImpl;
  @useResult
  $Res call({List<String>? numbers, Map<String, num>? quantities});
}

/// @nodoc
class _$SerialPickCopyWithImpl<$Res> implements $SerialPickCopyWith<$Res> {
  _$SerialPickCopyWithImpl(this._self, this._then);

  final SerialPick _self;
  final $Res Function(SerialPick) _then;

  /// Create a copy of SerialPick
  /// with the given fields replaced by the non-null parameter values.
  @pragma('vm:prefer-inline')
  @override
  $Res call({
    Object? numbers = freezed,
    Object? quantities = freezed,
  }) {
    return _then(SerialPick(
      numbers: freezed == numbers
          ? _self.numbers
          : numbers // ignore: cast_nullable_to_non_nullable
              as List<String>?,
      quantities: freezed == quantities
          ? _self.quantities
          : quantities // ignore: cast_nullable_to_non_nullable
              as Map<String, num>?,
    ));
  }
}

/// Adds pattern-matching-related methods to [SerialPick].
extension SerialPickPatterns on SerialPick {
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
    TResult Function(_SerialPick value)? $default, {
    required TResult orElse(),
  }) {
    final _that = this;
    switch (_that) {
      case _SerialPick() when $default != null:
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
    TResult Function(_SerialPick value) $default,
  ) {
    final _that = this;
    switch (_that) {
      case _SerialPick():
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
    TResult? Function(_SerialPick value)? $default,
  ) {
    final _that = this;
    switch (_that) {
      case _SerialPick() when $default != null:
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
    TResult Function(List<String>? numbers, Map<String, num>? quantities)?
        $default, {
    required TResult orElse(),
  }) {
    final _that = this;
    switch (_that) {
      case _SerialPick() when $default != null:
        return $default(_that.numbers, _that.quantities);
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
    TResult Function(List<String>? numbers, Map<String, num>? quantities)
        $default,
  ) {
    final _that = this;
    switch (_that) {
      case _SerialPick():
        return $default(_that.numbers, _that.quantities);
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
    TResult? Function(List<String>? numbers, Map<String, num>? quantities)?
        $default,
  ) {
    final _that = this;
    switch (_that) {
      case _SerialPick() when $default != null:
        return $default(_that.numbers, _that.quantities);
      case _:
        return null;
    }
  }
}

/// @nodoc

class _SerialPick implements SerialPick {
  const _SerialPick({List<String>? numbers, Map<String, num>? quantities})
      : _numbers = numbers,
        _quantities = quantities;

  final List<String>? _numbers;
  @override
  List<String>? get numbers {
    final value = _numbers;
    if (value == null) return null;
    if (_numbers is EqualUnmodifiableListView) return _numbers;
    // ignore: implicit_dynamic_type
    return EqualUnmodifiableListView(value);
  }

  final Map<String, num>? _quantities;
  @override
  Map<String, num>? get quantities {
    final value = _quantities;
    if (value == null) return null;
    if (_quantities is EqualUnmodifiableMapView) return _quantities;
    // ignore: implicit_dynamic_type
    return EqualUnmodifiableMapView(value);
  }

  /// Create a copy of SerialPick
  /// with the given fields replaced by the non-null parameter values.
  @override
  @JsonKey(includeFromJson: false, includeToJson: false)
  @pragma('vm:prefer-inline')
  _$SerialPickCopyWith<_SerialPick> get copyWith =>
      __$SerialPickCopyWithImpl<_SerialPick>(this, _$identity);

  @override
  bool operator ==(Object other) {
    return identical(this, other) ||
        (other.runtimeType == runtimeType &&
            other is _SerialPick &&
            const DeepCollectionEquality().equals(other.numbers, _numbers) &&
            const DeepCollectionEquality()
                .equals(other.quantities, _quantities));
  }

  @override
  int get hashCode {
    return Object.hash(
        runtimeType,
        const DeepCollectionEquality().hash(_numbers),
        const DeepCollectionEquality().hash(_quantities));
  }

  @override
  String toString() {
    return 'SerialPick(numbers: $numbers, quantities: $quantities)';
  }
}

/// @nodoc
abstract mixin class _$SerialPickCopyWith<$Res>
    implements $SerialPickCopyWith<$Res> {
  factory _$SerialPickCopyWith(
          _SerialPick value, $Res Function(_SerialPick) _then) =
      __$SerialPickCopyWithImpl;
  @override
  @useResult
  $Res call({List<String>? numbers, Map<String, num>? quantities});
}

/// @nodoc
class __$SerialPickCopyWithImpl<$Res> implements _$SerialPickCopyWith<$Res> {
  __$SerialPickCopyWithImpl(this._self, this._then);

  final _SerialPick _self;
  final $Res Function(_SerialPick) _then;

  /// Create a copy of SerialPick
  /// with the given fields replaced by the non-null parameter values.
  @override
  @pragma('vm:prefer-inline')
  $Res call({
    Object? numbers = freezed,
    Object? quantities = freezed,
  }) {
    return _then(_SerialPick(
      numbers: freezed == numbers
          ? _self._numbers
          : numbers // ignore: cast_nullable_to_non_nullable
              as List<String>?,
      quantities: freezed == quantities
          ? _self._quantities
          : quantities // ignore: cast_nullable_to_non_nullable
              as Map<String, num>?,
    ));
  }
}

/// @nodoc
mixin _$SerialGateLine {
  String get lineId;
  String get productName;
  num get filled;
  num get quantity;

  /// Create a copy of SerialGateLine
  /// with the given fields replaced by the non-null parameter values.
  @JsonKey(includeFromJson: false, includeToJson: false)
  @pragma('vm:prefer-inline')
  $SerialGateLineCopyWith<SerialGateLine> get copyWith =>
      _$SerialGateLineCopyWithImpl<SerialGateLine>(
          this as SerialGateLine, _$identity);

  /// Serializes this SerialGateLine to a JSON map.
  Map<String, dynamic> toJson();

  @override
  bool operator ==(Object other) {
    final _this = this as SerialGateLine;
    return identical(this, other) ||
        (other.runtimeType == runtimeType &&
            other is SerialGateLine &&
            (identical(other.lineId, _this.lineId) ||
                other.lineId == _this.lineId) &&
            (identical(other.productName, _this.productName) ||
                other.productName == _this.productName) &&
            (identical(other.filled, _this.filled) ||
                other.filled == _this.filled) &&
            (identical(other.quantity, _this.quantity) ||
                other.quantity == _this.quantity));
  }

  @JsonKey(includeFromJson: false, includeToJson: false)
  @override
  int get hashCode {
    final _this = this as SerialGateLine;
    return Object.hash(runtimeType, _this.lineId, _this.productName,
        _this.filled, _this.quantity);
  }

  @override
  String toString() {
    final _this = this as SerialGateLine;
    return 'SerialGateLine(lineId: ${_this.lineId}, productName: ${_this.productName}, filled: ${_this.filled}, quantity: ${_this.quantity})';
  }
}

/// @nodoc
abstract mixin class $SerialGateLineCopyWith<$Res> {
  factory $SerialGateLineCopyWith(
          SerialGateLine value, $Res Function(SerialGateLine) _then) =
      _$SerialGateLineCopyWithImpl;
  @useResult
  $Res call({String lineId, String productName, num filled, num quantity});
}

/// @nodoc
class _$SerialGateLineCopyWithImpl<$Res>
    implements $SerialGateLineCopyWith<$Res> {
  _$SerialGateLineCopyWithImpl(this._self, this._then);

  final SerialGateLine _self;
  final $Res Function(SerialGateLine) _then;

  /// Create a copy of SerialGateLine
  /// with the given fields replaced by the non-null parameter values.
  @pragma('vm:prefer-inline')
  @override
  $Res call({
    Object? lineId = null,
    Object? productName = null,
    Object? filled = null,
    Object? quantity = null,
  }) {
    return _then(SerialGateLine(
      lineId: null == lineId
          ? _self.lineId
          : lineId // ignore: cast_nullable_to_non_nullable
              as String,
      productName: null == productName
          ? _self.productName
          : productName // ignore: cast_nullable_to_non_nullable
              as String,
      filled: null == filled
          ? _self.filled
          : filled // ignore: cast_nullable_to_non_nullable
              as num,
      quantity: null == quantity
          ? _self.quantity
          : quantity // ignore: cast_nullable_to_non_nullable
              as num,
    ));
  }
}

/// Adds pattern-matching-related methods to [SerialGateLine].
extension SerialGateLinePatterns on SerialGateLine {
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
    TResult Function(_SerialGateLine value)? $default, {
    required TResult orElse(),
  }) {
    final _that = this;
    switch (_that) {
      case _SerialGateLine() when $default != null:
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
    TResult Function(_SerialGateLine value) $default,
  ) {
    final _that = this;
    switch (_that) {
      case _SerialGateLine():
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
    TResult? Function(_SerialGateLine value)? $default,
  ) {
    final _that = this;
    switch (_that) {
      case _SerialGateLine() when $default != null:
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
            String lineId, String productName, num filled, num quantity)?
        $default, {
    required TResult orElse(),
  }) {
    final _that = this;
    switch (_that) {
      case _SerialGateLine() when $default != null:
        return $default(
            _that.lineId, _that.productName, _that.filled, _that.quantity);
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
            String lineId, String productName, num filled, num quantity)
        $default,
  ) {
    final _that = this;
    switch (_that) {
      case _SerialGateLine():
        return $default(
            _that.lineId, _that.productName, _that.filled, _that.quantity);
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
            String lineId, String productName, num filled, num quantity)?
        $default,
  ) {
    final _that = this;
    switch (_that) {
      case _SerialGateLine() when $default != null:
        return $default(
            _that.lineId, _that.productName, _that.filled, _that.quantity);
      case _:
        return null;
    }
  }
}

/// @nodoc
@JsonSerializable()
class _SerialGateLine implements SerialGateLine {
  const _SerialGateLine(
      {required this.lineId,
      required this.productName,
      required this.filled,
      required this.quantity});
  factory _SerialGateLine.fromJson(Map<String, dynamic> json) =>
      _$SerialGateLineFromJson(json);

  @override
  final String lineId;
  @override
  final String productName;
  @override
  final num filled;
  @override
  final num quantity;

  /// Create a copy of SerialGateLine
  /// with the given fields replaced by the non-null parameter values.
  @override
  @JsonKey(includeFromJson: false, includeToJson: false)
  @pragma('vm:prefer-inline')
  _$SerialGateLineCopyWith<_SerialGateLine> get copyWith =>
      __$SerialGateLineCopyWithImpl<_SerialGateLine>(this, _$identity);

  @override
  Map<String, dynamic> toJson() {
    return _$SerialGateLineToJson(
      this,
    );
  }

  @override
  bool operator ==(Object other) {
    return identical(this, other) ||
        (other.runtimeType == runtimeType &&
            other is _SerialGateLine &&
            (identical(other.lineId, lineId) || other.lineId == lineId) &&
            (identical(other.productName, productName) ||
                other.productName == productName) &&
            (identical(other.filled, filled) || other.filled == filled) &&
            (identical(other.quantity, quantity) ||
                other.quantity == quantity));
  }

  @JsonKey(includeFromJson: false, includeToJson: false)
  @override
  int get hashCode {
    return Object.hash(runtimeType, lineId, productName, filled, quantity);
  }

  @override
  String toString() {
    return 'SerialGateLine(lineId: $lineId, productName: $productName, filled: $filled, quantity: $quantity)';
  }
}

/// @nodoc
abstract mixin class _$SerialGateLineCopyWith<$Res>
    implements $SerialGateLineCopyWith<$Res> {
  factory _$SerialGateLineCopyWith(
          _SerialGateLine value, $Res Function(_SerialGateLine) _then) =
      __$SerialGateLineCopyWithImpl;
  @override
  @useResult
  $Res call({String lineId, String productName, num filled, num quantity});
}

/// @nodoc
class __$SerialGateLineCopyWithImpl<$Res>
    implements _$SerialGateLineCopyWith<$Res> {
  __$SerialGateLineCopyWithImpl(this._self, this._then);

  final _SerialGateLine _self;
  final $Res Function(_SerialGateLine) _then;

  /// Create a copy of SerialGateLine
  /// with the given fields replaced by the non-null parameter values.
  @override
  @pragma('vm:prefer-inline')
  $Res call({
    Object? lineId = null,
    Object? productName = null,
    Object? filled = null,
    Object? quantity = null,
  }) {
    return _then(_SerialGateLine(
      lineId: null == lineId
          ? _self.lineId
          : lineId // ignore: cast_nullable_to_non_nullable
              as String,
      productName: null == productName
          ? _self.productName
          : productName // ignore: cast_nullable_to_non_nullable
              as String,
      filled: null == filled
          ? _self.filled
          : filled // ignore: cast_nullable_to_non_nullable
              as num,
      quantity: null == quantity
          ? _self.quantity
          : quantity // ignore: cast_nullable_to_non_nullable
              as num,
    ));
  }
}

/// @nodoc
mixin _$SerialPayGateResult {
  bool get ok;
  List<SerialGateLine> get missing;
  List<SerialGateLine> get exceeds;

  /// Create a copy of SerialPayGateResult
  /// with the given fields replaced by the non-null parameter values.
  @JsonKey(includeFromJson: false, includeToJson: false)
  @pragma('vm:prefer-inline')
  $SerialPayGateResultCopyWith<SerialPayGateResult> get copyWith =>
      _$SerialPayGateResultCopyWithImpl<SerialPayGateResult>(
          this as SerialPayGateResult, _$identity);

  @override
  bool operator ==(Object other) {
    final _this = this as SerialPayGateResult;
    return identical(this, other) ||
        (other.runtimeType == runtimeType &&
            other is SerialPayGateResult &&
            (identical(other.ok, _this.ok) || other.ok == _this.ok) &&
            const DeepCollectionEquality()
                .equals(other.missing, _this.missing) &&
            const DeepCollectionEquality()
                .equals(other.exceeds, _this.exceeds));
  }

  @override
  int get hashCode {
    final _this = this as SerialPayGateResult;
    return Object.hash(
        runtimeType,
        _this.ok,
        const DeepCollectionEquality().hash(_this.missing),
        const DeepCollectionEquality().hash(_this.exceeds));
  }

  @override
  String toString() {
    final _this = this as SerialPayGateResult;
    return 'SerialPayGateResult(ok: ${_this.ok}, missing: ${_this.missing}, exceeds: ${_this.exceeds})';
  }
}

/// @nodoc
abstract mixin class $SerialPayGateResultCopyWith<$Res> {
  factory $SerialPayGateResultCopyWith(
          SerialPayGateResult value, $Res Function(SerialPayGateResult) _then) =
      _$SerialPayGateResultCopyWithImpl;
  @useResult
  $Res call(
      {bool ok, List<SerialGateLine> missing, List<SerialGateLine> exceeds});
}

/// @nodoc
class _$SerialPayGateResultCopyWithImpl<$Res>
    implements $SerialPayGateResultCopyWith<$Res> {
  _$SerialPayGateResultCopyWithImpl(this._self, this._then);

  final SerialPayGateResult _self;
  final $Res Function(SerialPayGateResult) _then;

  /// Create a copy of SerialPayGateResult
  /// with the given fields replaced by the non-null parameter values.
  @pragma('vm:prefer-inline')
  @override
  $Res call({
    Object? ok = null,
    Object? missing = null,
    Object? exceeds = null,
  }) {
    return _then(SerialPayGateResult(
      ok: null == ok
          ? _self.ok
          : ok // ignore: cast_nullable_to_non_nullable
              as bool,
      missing: null == missing
          ? _self.missing
          : missing // ignore: cast_nullable_to_non_nullable
              as List<SerialGateLine>,
      exceeds: null == exceeds
          ? _self.exceeds
          : exceeds // ignore: cast_nullable_to_non_nullable
              as List<SerialGateLine>,
    ));
  }
}

/// Adds pattern-matching-related methods to [SerialPayGateResult].
extension SerialPayGateResultPatterns on SerialPayGateResult {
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
    TResult Function(_SerialPayGateResult value)? $default, {
    required TResult orElse(),
  }) {
    final _that = this;
    switch (_that) {
      case _SerialPayGateResult() when $default != null:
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
    TResult Function(_SerialPayGateResult value) $default,
  ) {
    final _that = this;
    switch (_that) {
      case _SerialPayGateResult():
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
    TResult? Function(_SerialPayGateResult value)? $default,
  ) {
    final _that = this;
    switch (_that) {
      case _SerialPayGateResult() when $default != null:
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
    TResult Function(bool ok, List<SerialGateLine> missing,
            List<SerialGateLine> exceeds)?
        $default, {
    required TResult orElse(),
  }) {
    final _that = this;
    switch (_that) {
      case _SerialPayGateResult() when $default != null:
        return $default(_that.ok, _that.missing, _that.exceeds);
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
            bool ok, List<SerialGateLine> missing, List<SerialGateLine> exceeds)
        $default,
  ) {
    final _that = this;
    switch (_that) {
      case _SerialPayGateResult():
        return $default(_that.ok, _that.missing, _that.exceeds);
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
    TResult? Function(bool ok, List<SerialGateLine> missing,
            List<SerialGateLine> exceeds)?
        $default,
  ) {
    final _that = this;
    switch (_that) {
      case _SerialPayGateResult() when $default != null:
        return $default(_that.ok, _that.missing, _that.exceeds);
      case _:
        return null;
    }
  }
}

/// @nodoc

class _SerialPayGateResult implements SerialPayGateResult {
  const _SerialPayGateResult(
      {required this.ok,
      required List<SerialGateLine> missing,
      required List<SerialGateLine> exceeds})
      : _missing = missing,
        _exceeds = exceeds;

  @override
  final bool ok;
  final List<SerialGateLine> _missing;
  @override
  List<SerialGateLine> get missing {
    if (_missing is EqualUnmodifiableListView) return _missing;
    // ignore: implicit_dynamic_type
    return EqualUnmodifiableListView(_missing);
  }

  final List<SerialGateLine> _exceeds;
  @override
  List<SerialGateLine> get exceeds {
    if (_exceeds is EqualUnmodifiableListView) return _exceeds;
    // ignore: implicit_dynamic_type
    return EqualUnmodifiableListView(_exceeds);
  }

  /// Create a copy of SerialPayGateResult
  /// with the given fields replaced by the non-null parameter values.
  @override
  @JsonKey(includeFromJson: false, includeToJson: false)
  @pragma('vm:prefer-inline')
  _$SerialPayGateResultCopyWith<_SerialPayGateResult> get copyWith =>
      __$SerialPayGateResultCopyWithImpl<_SerialPayGateResult>(
          this, _$identity);

  @override
  bool operator ==(Object other) {
    return identical(this, other) ||
        (other.runtimeType == runtimeType &&
            other is _SerialPayGateResult &&
            (identical(other.ok, ok) || other.ok == ok) &&
            const DeepCollectionEquality().equals(other.missing, _missing) &&
            const DeepCollectionEquality().equals(other.exceeds, _exceeds));
  }

  @override
  int get hashCode {
    return Object.hash(
        runtimeType,
        ok,
        const DeepCollectionEquality().hash(_missing),
        const DeepCollectionEquality().hash(_exceeds));
  }

  @override
  String toString() {
    return 'SerialPayGateResult(ok: $ok, missing: $missing, exceeds: $exceeds)';
  }
}

/// @nodoc
abstract mixin class _$SerialPayGateResultCopyWith<$Res>
    implements $SerialPayGateResultCopyWith<$Res> {
  factory _$SerialPayGateResultCopyWith(_SerialPayGateResult value,
          $Res Function(_SerialPayGateResult) _then) =
      __$SerialPayGateResultCopyWithImpl;
  @override
  @useResult
  $Res call(
      {bool ok, List<SerialGateLine> missing, List<SerialGateLine> exceeds});
}

/// @nodoc
class __$SerialPayGateResultCopyWithImpl<$Res>
    implements _$SerialPayGateResultCopyWith<$Res> {
  __$SerialPayGateResultCopyWithImpl(this._self, this._then);

  final _SerialPayGateResult _self;
  final $Res Function(_SerialPayGateResult) _then;

  /// Create a copy of SerialPayGateResult
  /// with the given fields replaced by the non-null parameter values.
  @override
  @pragma('vm:prefer-inline')
  $Res call({
    Object? ok = null,
    Object? missing = null,
    Object? exceeds = null,
  }) {
    return _then(_SerialPayGateResult(
      ok: null == ok
          ? _self.ok
          : ok // ignore: cast_nullable_to_non_nullable
              as bool,
      missing: null == missing
          ? _self._missing
          : missing // ignore: cast_nullable_to_non_nullable
              as List<SerialGateLine>,
      exceeds: null == exceeds
          ? _self._exceeds
          : exceeds // ignore: cast_nullable_to_non_nullable
              as List<SerialGateLine>,
    ));
  }
}

// dart format on
