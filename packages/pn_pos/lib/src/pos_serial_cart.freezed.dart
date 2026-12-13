// GENERATED CODE - DO NOT MODIFY BY HAND
// coverage:ignore-file
// ignore_for_file: type=lint, type=warning, deprecated_member_use, deprecated_member_use_from_same_package
// ignore_for_file: unused_element, deprecated_member_use, deprecated_member_use_from_same_package, use_function_type_syntax_for_parameters, unnecessary_const, avoid_init_to_null, invalid_override_different_default_values_named, prefer_expression_function_bodies, annotate_overrides, invalid_annotation_target, unnecessary_question_mark

part of 'pos_serial_cart.dart';

// **************************************************************************
// FreezedGenerator
// **************************************************************************

// GENERATED CODE - DO NOT MODIFY BY HAND
// dart format off
T _$identity<T>(T value) => value;

/// @nodoc
mixin _$SerialDialogRow {
  String get number;

  /// Always 1 for a serial number (kind UNIQUE).
  num get quantity;
  String? get expiryDate;
  String? get note;

  /// What the warehouse still holds of it.
  num? get available;

  /// Past its expiry date: still allowed out, marked so nobody takes it by accident.
  bool? get expired;

  /// Typed or scanned while offline and not in the device's stock list yet.
  bool? get unseen;

  /// Create a copy of SerialDialogRow
  /// with the given fields replaced by the non-null parameter values.
  @JsonKey(includeFromJson: false, includeToJson: false)
  @pragma('vm:prefer-inline')
  $SerialDialogRowCopyWith<SerialDialogRow> get copyWith =>
      _$SerialDialogRowCopyWithImpl<SerialDialogRow>(
          this as SerialDialogRow, _$identity);

  @override
  bool operator ==(Object other) {
    final _this = this as SerialDialogRow;
    return identical(this, other) ||
        (other.runtimeType == runtimeType &&
            other is SerialDialogRow &&
            (identical(other.number, _this.number) ||
                other.number == _this.number) &&
            (identical(other.quantity, _this.quantity) ||
                other.quantity == _this.quantity) &&
            (identical(other.expiryDate, _this.expiryDate) ||
                other.expiryDate == _this.expiryDate) &&
            (identical(other.note, _this.note) || other.note == _this.note) &&
            (identical(other.available, _this.available) ||
                other.available == _this.available) &&
            (identical(other.expired, _this.expired) ||
                other.expired == _this.expired) &&
            (identical(other.unseen, _this.unseen) ||
                other.unseen == _this.unseen));
  }

  @override
  int get hashCode {
    final _this = this as SerialDialogRow;
    return Object.hash(
        runtimeType,
        _this.number,
        _this.quantity,
        _this.expiryDate,
        _this.note,
        _this.available,
        _this.expired,
        _this.unseen);
  }

  @override
  String toString() {
    final _this = this as SerialDialogRow;
    return 'SerialDialogRow(number: ${_this.number}, quantity: ${_this.quantity}, expiryDate: ${_this.expiryDate}, note: ${_this.note}, available: ${_this.available}, expired: ${_this.expired}, unseen: ${_this.unseen})';
  }
}

/// @nodoc
abstract mixin class $SerialDialogRowCopyWith<$Res> {
  factory $SerialDialogRowCopyWith(
          SerialDialogRow value, $Res Function(SerialDialogRow) _then) =
      _$SerialDialogRowCopyWithImpl;
  @useResult
  $Res call(
      {String number,
      num quantity,
      String? expiryDate,
      String? note,
      num? available,
      bool? expired,
      bool? unseen});
}

/// @nodoc
class _$SerialDialogRowCopyWithImpl<$Res>
    implements $SerialDialogRowCopyWith<$Res> {
  _$SerialDialogRowCopyWithImpl(this._self, this._then);

  final SerialDialogRow _self;
  final $Res Function(SerialDialogRow) _then;

  /// Create a copy of SerialDialogRow
  /// with the given fields replaced by the non-null parameter values.
  @pragma('vm:prefer-inline')
  @override
  $Res call({
    Object? number = null,
    Object? quantity = null,
    Object? expiryDate = freezed,
    Object? note = freezed,
    Object? available = freezed,
    Object? expired = freezed,
    Object? unseen = freezed,
  }) {
    return _then(SerialDialogRow(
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
      note: freezed == note
          ? _self.note
          : note // ignore: cast_nullable_to_non_nullable
              as String?,
      available: freezed == available
          ? _self.available
          : available // ignore: cast_nullable_to_non_nullable
              as num?,
      expired: freezed == expired
          ? _self.expired
          : expired // ignore: cast_nullable_to_non_nullable
              as bool?,
      unseen: freezed == unseen
          ? _self.unseen
          : unseen // ignore: cast_nullable_to_non_nullable
              as bool?,
    ));
  }
}

/// Adds pattern-matching-related methods to [SerialDialogRow].
extension SerialDialogRowPatterns on SerialDialogRow {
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
    TResult Function(_SerialDialogRow value)? $default, {
    required TResult orElse(),
  }) {
    final _that = this;
    switch (_that) {
      case _SerialDialogRow() when $default != null:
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
    TResult Function(_SerialDialogRow value) $default,
  ) {
    final _that = this;
    switch (_that) {
      case _SerialDialogRow():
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
    TResult? Function(_SerialDialogRow value)? $default,
  ) {
    final _that = this;
    switch (_that) {
      case _SerialDialogRow() when $default != null:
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
            String? note, num? available, bool? expired, bool? unseen)?
        $default, {
    required TResult orElse(),
  }) {
    final _that = this;
    switch (_that) {
      case _SerialDialogRow() when $default != null:
        return $default(_that.number, _that.quantity, _that.expiryDate,
            _that.note, _that.available, _that.expired, _that.unseen);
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
            String? note, num? available, bool? expired, bool? unseen)
        $default,
  ) {
    final _that = this;
    switch (_that) {
      case _SerialDialogRow():
        return $default(_that.number, _that.quantity, _that.expiryDate,
            _that.note, _that.available, _that.expired, _that.unseen);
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
            String? note, num? available, bool? expired, bool? unseen)?
        $default,
  ) {
    final _that = this;
    switch (_that) {
      case _SerialDialogRow() when $default != null:
        return $default(_that.number, _that.quantity, _that.expiryDate,
            _that.note, _that.available, _that.expired, _that.unseen);
      case _:
        return null;
    }
  }
}

/// @nodoc

class _SerialDialogRow implements SerialDialogRow {
  const _SerialDialogRow(
      {required this.number,
      required this.quantity,
      this.expiryDate,
      this.note,
      this.available,
      this.expired,
      this.unseen});

  @override
  final String number;

  /// Always 1 for a serial number (kind UNIQUE).
  @override
  final num quantity;
  @override
  final String? expiryDate;
  @override
  final String? note;

  /// What the warehouse still holds of it.
  @override
  final num? available;

  /// Past its expiry date: still allowed out, marked so nobody takes it by accident.
  @override
  final bool? expired;

  /// Typed or scanned while offline and not in the device's stock list yet.
  @override
  final bool? unseen;

  /// Create a copy of SerialDialogRow
  /// with the given fields replaced by the non-null parameter values.
  @override
  @JsonKey(includeFromJson: false, includeToJson: false)
  @pragma('vm:prefer-inline')
  _$SerialDialogRowCopyWith<_SerialDialogRow> get copyWith =>
      __$SerialDialogRowCopyWithImpl<_SerialDialogRow>(this, _$identity);

  @override
  bool operator ==(Object other) {
    return identical(this, other) ||
        (other.runtimeType == runtimeType &&
            other is _SerialDialogRow &&
            (identical(other.number, number) || other.number == number) &&
            (identical(other.quantity, quantity) ||
                other.quantity == quantity) &&
            (identical(other.expiryDate, expiryDate) ||
                other.expiryDate == expiryDate) &&
            (identical(other.note, note) || other.note == note) &&
            (identical(other.available, available) ||
                other.available == available) &&
            (identical(other.expired, expired) || other.expired == expired) &&
            (identical(other.unseen, unseen) || other.unseen == unseen));
  }

  @override
  int get hashCode {
    return Object.hash(runtimeType, number, quantity, expiryDate, note,
        available, expired, unseen);
  }

  @override
  String toString() {
    return 'SerialDialogRow(number: $number, quantity: $quantity, expiryDate: $expiryDate, note: $note, available: $available, expired: $expired, unseen: $unseen)';
  }
}

/// @nodoc
abstract mixin class _$SerialDialogRowCopyWith<$Res>
    implements $SerialDialogRowCopyWith<$Res> {
  factory _$SerialDialogRowCopyWith(
          _SerialDialogRow value, $Res Function(_SerialDialogRow) _then) =
      __$SerialDialogRowCopyWithImpl;
  @override
  @useResult
  $Res call(
      {String number,
      num quantity,
      String? expiryDate,
      String? note,
      num? available,
      bool? expired,
      bool? unseen});
}

/// @nodoc
class __$SerialDialogRowCopyWithImpl<$Res>
    implements _$SerialDialogRowCopyWith<$Res> {
  __$SerialDialogRowCopyWithImpl(this._self, this._then);

  final _SerialDialogRow _self;
  final $Res Function(_SerialDialogRow) _then;

  /// Create a copy of SerialDialogRow
  /// with the given fields replaced by the non-null parameter values.
  @override
  @pragma('vm:prefer-inline')
  $Res call({
    Object? number = null,
    Object? quantity = null,
    Object? expiryDate = freezed,
    Object? note = freezed,
    Object? available = freezed,
    Object? expired = freezed,
    Object? unseen = freezed,
  }) {
    return _then(_SerialDialogRow(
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
      note: freezed == note
          ? _self.note
          : note // ignore: cast_nullable_to_non_nullable
              as String?,
      available: freezed == available
          ? _self.available
          : available // ignore: cast_nullable_to_non_nullable
              as num?,
      expired: freezed == expired
          ? _self.expired
          : expired // ignore: cast_nullable_to_non_nullable
              as bool?,
      unseen: freezed == unseen
          ? _self.unseen
          : unseen // ignore: cast_nullable_to_non_nullable
              as bool?,
    ));
  }
}

/// @nodoc
mixin _$SerialPickOption {
  /// Stable id of the option: the serial number id, else the number.
  String get value;
  String get number;

  /// What is left of it for this line.
  num get quantity;
  String? get expiryDate;
  String? get note;
  bool? get expired;
  bool? get unseen;

  /// Create a copy of SerialPickOption
  /// with the given fields replaced by the non-null parameter values.
  @JsonKey(includeFromJson: false, includeToJson: false)
  @pragma('vm:prefer-inline')
  $SerialPickOptionCopyWith<SerialPickOption> get copyWith =>
      _$SerialPickOptionCopyWithImpl<SerialPickOption>(
          this as SerialPickOption, _$identity);

  @override
  bool operator ==(Object other) {
    final _this = this as SerialPickOption;
    return identical(this, other) ||
        (other.runtimeType == runtimeType &&
            other is SerialPickOption &&
            (identical(other.value, _this.value) ||
                other.value == _this.value) &&
            (identical(other.number, _this.number) ||
                other.number == _this.number) &&
            (identical(other.quantity, _this.quantity) ||
                other.quantity == _this.quantity) &&
            (identical(other.expiryDate, _this.expiryDate) ||
                other.expiryDate == _this.expiryDate) &&
            (identical(other.note, _this.note) || other.note == _this.note) &&
            (identical(other.expired, _this.expired) ||
                other.expired == _this.expired) &&
            (identical(other.unseen, _this.unseen) ||
                other.unseen == _this.unseen));
  }

  @override
  int get hashCode {
    final _this = this as SerialPickOption;
    return Object.hash(runtimeType, _this.value, _this.number, _this.quantity,
        _this.expiryDate, _this.note, _this.expired, _this.unseen);
  }

  @override
  String toString() {
    final _this = this as SerialPickOption;
    return 'SerialPickOption(value: ${_this.value}, number: ${_this.number}, quantity: ${_this.quantity}, expiryDate: ${_this.expiryDate}, note: ${_this.note}, expired: ${_this.expired}, unseen: ${_this.unseen})';
  }
}

/// @nodoc
abstract mixin class $SerialPickOptionCopyWith<$Res> {
  factory $SerialPickOptionCopyWith(
          SerialPickOption value, $Res Function(SerialPickOption) _then) =
      _$SerialPickOptionCopyWithImpl;
  @useResult
  $Res call(
      {String value,
      String number,
      num quantity,
      String? expiryDate,
      String? note,
      bool? expired,
      bool? unseen});
}

/// @nodoc
class _$SerialPickOptionCopyWithImpl<$Res>
    implements $SerialPickOptionCopyWith<$Res> {
  _$SerialPickOptionCopyWithImpl(this._self, this._then);

  final SerialPickOption _self;
  final $Res Function(SerialPickOption) _then;

  /// Create a copy of SerialPickOption
  /// with the given fields replaced by the non-null parameter values.
  @pragma('vm:prefer-inline')
  @override
  $Res call({
    Object? value = null,
    Object? number = null,
    Object? quantity = null,
    Object? expiryDate = freezed,
    Object? note = freezed,
    Object? expired = freezed,
    Object? unseen = freezed,
  }) {
    return _then(SerialPickOption(
      value: null == value
          ? _self.value
          : value // ignore: cast_nullable_to_non_nullable
              as String,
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
      note: freezed == note
          ? _self.note
          : note // ignore: cast_nullable_to_non_nullable
              as String?,
      expired: freezed == expired
          ? _self.expired
          : expired // ignore: cast_nullable_to_non_nullable
              as bool?,
      unseen: freezed == unseen
          ? _self.unseen
          : unseen // ignore: cast_nullable_to_non_nullable
              as bool?,
    ));
  }
}

/// Adds pattern-matching-related methods to [SerialPickOption].
extension SerialPickOptionPatterns on SerialPickOption {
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
    TResult Function(_SerialPickOption value)? $default, {
    required TResult orElse(),
  }) {
    final _that = this;
    switch (_that) {
      case _SerialPickOption() when $default != null:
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
    TResult Function(_SerialPickOption value) $default,
  ) {
    final _that = this;
    switch (_that) {
      case _SerialPickOption():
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
    TResult? Function(_SerialPickOption value)? $default,
  ) {
    final _that = this;
    switch (_that) {
      case _SerialPickOption() when $default != null:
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
    TResult Function(String value, String number, num quantity,
            String? expiryDate, String? note, bool? expired, bool? unseen)?
        $default, {
    required TResult orElse(),
  }) {
    final _that = this;
    switch (_that) {
      case _SerialPickOption() when $default != null:
        return $default(_that.value, _that.number, _that.quantity,
            _that.expiryDate, _that.note, _that.expired, _that.unseen);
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
    TResult Function(String value, String number, num quantity,
            String? expiryDate, String? note, bool? expired, bool? unseen)
        $default,
  ) {
    final _that = this;
    switch (_that) {
      case _SerialPickOption():
        return $default(_that.value, _that.number, _that.quantity,
            _that.expiryDate, _that.note, _that.expired, _that.unseen);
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
    TResult? Function(String value, String number, num quantity,
            String? expiryDate, String? note, bool? expired, bool? unseen)?
        $default,
  ) {
    final _that = this;
    switch (_that) {
      case _SerialPickOption() when $default != null:
        return $default(_that.value, _that.number, _that.quantity,
            _that.expiryDate, _that.note, _that.expired, _that.unseen);
      case _:
        return null;
    }
  }
}

/// @nodoc

class _SerialPickOption implements SerialPickOption {
  const _SerialPickOption(
      {required this.value,
      required this.number,
      required this.quantity,
      this.expiryDate,
      this.note,
      this.expired,
      this.unseen});

  /// Stable id of the option: the serial number id, else the number.
  @override
  final String value;
  @override
  final String number;

  /// What is left of it for this line.
  @override
  final num quantity;
  @override
  final String? expiryDate;
  @override
  final String? note;
  @override
  final bool? expired;
  @override
  final bool? unseen;

  /// Create a copy of SerialPickOption
  /// with the given fields replaced by the non-null parameter values.
  @override
  @JsonKey(includeFromJson: false, includeToJson: false)
  @pragma('vm:prefer-inline')
  _$SerialPickOptionCopyWith<_SerialPickOption> get copyWith =>
      __$SerialPickOptionCopyWithImpl<_SerialPickOption>(this, _$identity);

  @override
  bool operator ==(Object other) {
    return identical(this, other) ||
        (other.runtimeType == runtimeType &&
            other is _SerialPickOption &&
            (identical(other.value, value) || other.value == value) &&
            (identical(other.number, number) || other.number == number) &&
            (identical(other.quantity, quantity) ||
                other.quantity == quantity) &&
            (identical(other.expiryDate, expiryDate) ||
                other.expiryDate == expiryDate) &&
            (identical(other.note, note) || other.note == note) &&
            (identical(other.expired, expired) || other.expired == expired) &&
            (identical(other.unseen, unseen) || other.unseen == unseen));
  }

  @override
  int get hashCode {
    return Object.hash(runtimeType, value, number, quantity, expiryDate, note,
        expired, unseen);
  }

  @override
  String toString() {
    return 'SerialPickOption(value: $value, number: $number, quantity: $quantity, expiryDate: $expiryDate, note: $note, expired: $expired, unseen: $unseen)';
  }
}

/// @nodoc
abstract mixin class _$SerialPickOptionCopyWith<$Res>
    implements $SerialPickOptionCopyWith<$Res> {
  factory _$SerialPickOptionCopyWith(
          _SerialPickOption value, $Res Function(_SerialPickOption) _then) =
      __$SerialPickOptionCopyWithImpl;
  @override
  @useResult
  $Res call(
      {String value,
      String number,
      num quantity,
      String? expiryDate,
      String? note,
      bool? expired,
      bool? unseen});
}

/// @nodoc
class __$SerialPickOptionCopyWithImpl<$Res>
    implements _$SerialPickOptionCopyWith<$Res> {
  __$SerialPickOptionCopyWithImpl(this._self, this._then);

  final _SerialPickOption _self;
  final $Res Function(_SerialPickOption) _then;

  /// Create a copy of SerialPickOption
  /// with the given fields replaced by the non-null parameter values.
  @override
  @pragma('vm:prefer-inline')
  $Res call({
    Object? value = null,
    Object? number = null,
    Object? quantity = null,
    Object? expiryDate = freezed,
    Object? note = freezed,
    Object? expired = freezed,
    Object? unseen = freezed,
  }) {
    return _then(_SerialPickOption(
      value: null == value
          ? _self.value
          : value // ignore: cast_nullable_to_non_nullable
              as String,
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
      note: freezed == note
          ? _self.note
          : note // ignore: cast_nullable_to_non_nullable
              as String?,
      expired: freezed == expired
          ? _self.expired
          : expired // ignore: cast_nullable_to_non_nullable
              as bool?,
      unseen: freezed == unseen
          ? _self.unseen
          : unseen // ignore: cast_nullable_to_non_nullable
              as bool?,
    ));
  }
}

/// @nodoc
mixin _$SerialResolve {
  @override
  bool operator ==(Object other) {
    return identical(this, other) ||
        (other.runtimeType == runtimeType && other is SerialResolve);
  }

  @override
  int get hashCode => runtimeType.hashCode;

  @override
  String toString() {
    return 'SerialResolve()';
  }
}

/// @nodoc
class $SerialResolveCopyWith<$Res> {
  $SerialResolveCopyWith(SerialResolve _, $Res Function(SerialResolve) __);
}

/// Adds pattern-matching-related methods to [SerialResolve].
extension SerialResolvePatterns on SerialResolve {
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
    TResult Function(SerialResolveOk value)? ok,
    TResult Function(SerialResolveRefused value)? refused,
    required TResult orElse(),
  }) {
    final _that = this;
    switch (_that) {
      case SerialResolveOk() when ok != null:
        return ok(_that);
      case SerialResolveRefused() when refused != null:
        return refused(_that);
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
    required TResult Function(SerialResolveOk value) ok,
    required TResult Function(SerialResolveRefused value) refused,
  }) {
    final _that = this;
    switch (_that) {
      case SerialResolveOk():
        return ok(_that);
      case SerialResolveRefused():
        return refused(_that);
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
    TResult? Function(SerialResolveOk value)? ok,
    TResult? Function(SerialResolveRefused value)? refused,
  }) {
    final _that = this;
    switch (_that) {
      case SerialResolveOk() when ok != null:
        return ok(_that);
      case SerialResolveRefused() when refused != null:
        return refused(_that);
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
    TResult Function(SerialDialogRow row)? ok,
    TResult Function(SerialResolveReason reason)? refused,
    required TResult orElse(),
  }) {
    final _that = this;
    switch (_that) {
      case SerialResolveOk() when ok != null:
        return ok(_that.row);
      case SerialResolveRefused() when refused != null:
        return refused(_that.reason);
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
    required TResult Function(SerialDialogRow row) ok,
    required TResult Function(SerialResolveReason reason) refused,
  }) {
    final _that = this;
    switch (_that) {
      case SerialResolveOk():
        return ok(_that.row);
      case SerialResolveRefused():
        return refused(_that.reason);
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
    TResult? Function(SerialDialogRow row)? ok,
    TResult? Function(SerialResolveReason reason)? refused,
  }) {
    final _that = this;
    switch (_that) {
      case SerialResolveOk() when ok != null:
        return ok(_that.row);
      case SerialResolveRefused() when refused != null:
        return refused(_that.reason);
      case _:
        return null;
    }
  }
}

/// @nodoc

class SerialResolveOk implements SerialResolve {
  const SerialResolveOk(this.row);

  final SerialDialogRow row;

  /// Create a copy of SerialResolve
  /// with the given fields replaced by the non-null parameter values.
  @JsonKey(includeFromJson: false, includeToJson: false)
  @pragma('vm:prefer-inline')
  $SerialResolveOkCopyWith<SerialResolveOk> get copyWith =>
      _$SerialResolveOkCopyWithImpl<SerialResolveOk>(this, _$identity);

  @override
  bool operator ==(Object other) {
    return identical(this, other) ||
        (other.runtimeType == runtimeType &&
            other is SerialResolveOk &&
            (identical(other.row, row) || other.row == row));
  }

  @override
  int get hashCode {
    return Object.hash(runtimeType, row);
  }

  @override
  String toString() {
    return 'SerialResolve.ok(row: $row)';
  }
}

/// @nodoc
abstract mixin class $SerialResolveOkCopyWith<$Res>
    implements $SerialResolveCopyWith<$Res> {
  factory $SerialResolveOkCopyWith(
          SerialResolveOk value, $Res Function(SerialResolveOk) _then) =
      _$SerialResolveOkCopyWithImpl;
  @useResult
  $Res call({SerialDialogRow row});

  $SerialDialogRowCopyWith<$Res> get row;
}

/// @nodoc
class _$SerialResolveOkCopyWithImpl<$Res>
    implements $SerialResolveOkCopyWith<$Res> {
  _$SerialResolveOkCopyWithImpl(this._self, this._then);

  final SerialResolveOk _self;
  final $Res Function(SerialResolveOk) _then;

  /// Create a copy of SerialResolve
  /// with the given fields replaced by the non-null parameter values.
  @pragma('vm:prefer-inline')
  $Res call({
    Object? row = null,
  }) {
    return _then(SerialResolveOk(
      null == row
          ? _self.row
          : row // ignore: cast_nullable_to_non_nullable
              as SerialDialogRow,
    ));
  }

  /// Create a copy of SerialResolve
  /// with the given fields replaced by the non-null parameter values.
  @override
  @pragma('vm:prefer-inline')
  $SerialDialogRowCopyWith<$Res> get row {
    return $SerialDialogRowCopyWith<$Res>(_self.row, (value) {
      return _then(_self.copyWith(row: value));
    });
  }
}

/// @nodoc

class SerialResolveRefused implements SerialResolve {
  const SerialResolveRefused(this.reason);

  final SerialResolveReason reason;

  /// Create a copy of SerialResolve
  /// with the given fields replaced by the non-null parameter values.
  @JsonKey(includeFromJson: false, includeToJson: false)
  @pragma('vm:prefer-inline')
  $SerialResolveRefusedCopyWith<SerialResolveRefused> get copyWith =>
      _$SerialResolveRefusedCopyWithImpl<SerialResolveRefused>(
          this, _$identity);

  @override
  bool operator ==(Object other) {
    return identical(this, other) ||
        (other.runtimeType == runtimeType &&
            other is SerialResolveRefused &&
            (identical(other.reason, reason) || other.reason == reason));
  }

  @override
  int get hashCode {
    return Object.hash(runtimeType, reason);
  }

  @override
  String toString() {
    return 'SerialResolve.refused(reason: $reason)';
  }
}

/// @nodoc
abstract mixin class $SerialResolveRefusedCopyWith<$Res>
    implements $SerialResolveCopyWith<$Res> {
  factory $SerialResolveRefusedCopyWith(SerialResolveRefused value,
          $Res Function(SerialResolveRefused) _then) =
      _$SerialResolveRefusedCopyWithImpl;
  @useResult
  $Res call({SerialResolveReason reason});
}

/// @nodoc
class _$SerialResolveRefusedCopyWithImpl<$Res>
    implements $SerialResolveRefusedCopyWith<$Res> {
  _$SerialResolveRefusedCopyWithImpl(this._self, this._then);

  final SerialResolveRefused _self;
  final $Res Function(SerialResolveRefused) _then;

  /// Create a copy of SerialResolve
  /// with the given fields replaced by the non-null parameter values.
  @pragma('vm:prefer-inline')
  $Res call({
    Object? reason = null,
  }) {
    return _then(SerialResolveRefused(
      null == reason
          ? _self.reason
          : reason // ignore: cast_nullable_to_non_nullable
              as SerialResolveReason,
    ));
  }
}

// dart format on
