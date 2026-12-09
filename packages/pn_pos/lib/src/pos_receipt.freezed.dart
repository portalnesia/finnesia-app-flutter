// GENERATED CODE - DO NOT MODIFY BY HAND
// coverage:ignore-file
// ignore_for_file: type=lint, type=warning, deprecated_member_use, deprecated_member_use_from_same_package
// ignore_for_file: unused_element, deprecated_member_use, deprecated_member_use_from_same_package, use_function_type_syntax_for_parameters, unnecessary_const, avoid_init_to_null, invalid_override_different_default_values_named, prefer_expression_function_bodies, annotate_overrides, invalid_annotation_target, unnecessary_question_mark

part of 'pos_receipt.dart';

// **************************************************************************
// FreezedGenerator
// **************************************************************************

// GENERATED CODE - DO NOT MODIFY BY HAND
// dart format off
T _$identity<T>(T value) => value;

/// @nodoc
mixin _$ReceiptDiscountRow {
  num get amount;

  /// Create a copy of ReceiptDiscountRow
  /// with the given fields replaced by the non-null parameter values.
  @JsonKey(includeFromJson: false, includeToJson: false)
  @pragma('vm:prefer-inline')
  $ReceiptDiscountRowCopyWith<ReceiptDiscountRow> get copyWith =>
      _$ReceiptDiscountRowCopyWithImpl<ReceiptDiscountRow>(
          this as ReceiptDiscountRow, _$identity);

  @override
  bool operator ==(Object other) {
    final _this = this as ReceiptDiscountRow;
    return identical(this, other) ||
        (other.runtimeType == runtimeType &&
            other is ReceiptDiscountRow &&
            (identical(other.amount, _this.amount) ||
                other.amount == _this.amount));
  }

  @override
  int get hashCode {
    final _this = this as ReceiptDiscountRow;
    return Object.hash(runtimeType, _this.amount);
  }

  @override
  String toString() {
    final _this = this as ReceiptDiscountRow;
    return 'ReceiptDiscountRow(amount: ${_this.amount})';
  }
}

/// @nodoc
abstract mixin class $ReceiptDiscountRowCopyWith<$Res> {
  factory $ReceiptDiscountRowCopyWith(
          ReceiptDiscountRow value, $Res Function(ReceiptDiscountRow) _then) =
      _$ReceiptDiscountRowCopyWithImpl;
  @useResult
  $Res call({num amount});
}

/// @nodoc
class _$ReceiptDiscountRowCopyWithImpl<$Res>
    implements $ReceiptDiscountRowCopyWith<$Res> {
  _$ReceiptDiscountRowCopyWithImpl(this._self, this._then);

  final ReceiptDiscountRow _self;
  final $Res Function(ReceiptDiscountRow) _then;

  /// Create a copy of ReceiptDiscountRow
  /// with the given fields replaced by the non-null parameter values.
  @pragma('vm:prefer-inline')
  @override
  $Res call({
    Object? amount = null,
  }) {
    return _then(_self.copyWith(
      amount: null == amount
          ? _self.amount
          : amount // ignore: cast_nullable_to_non_nullable
              as num,
    ));
  }
}

/// Adds pattern-matching-related methods to [ReceiptDiscountRow].
extension ReceiptDiscountRowPatterns on ReceiptDiscountRow {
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
    TResult Function(ReceiptPromotionRow value)? promotion,
    TResult Function(ReceiptInitialDiscountRow value)? initial,
    TResult Function(ReceiptManualDiscountRow value)? manual,
    required TResult orElse(),
  }) {
    final _that = this;
    switch (_that) {
      case ReceiptPromotionRow() when promotion != null:
        return promotion(_that);
      case ReceiptInitialDiscountRow() when initial != null:
        return initial(_that);
      case ReceiptManualDiscountRow() when manual != null:
        return manual(_that);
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
    required TResult Function(ReceiptPromotionRow value) promotion,
    required TResult Function(ReceiptInitialDiscountRow value) initial,
    required TResult Function(ReceiptManualDiscountRow value) manual,
  }) {
    final _that = this;
    switch (_that) {
      case ReceiptPromotionRow():
        return promotion(_that);
      case ReceiptInitialDiscountRow():
        return initial(_that);
      case ReceiptManualDiscountRow():
        return manual(_that);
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
    TResult? Function(ReceiptPromotionRow value)? promotion,
    TResult? Function(ReceiptInitialDiscountRow value)? initial,
    TResult? Function(ReceiptManualDiscountRow value)? manual,
  }) {
    final _that = this;
    switch (_that) {
      case ReceiptPromotionRow() when promotion != null:
        return promotion(_that);
      case ReceiptInitialDiscountRow() when initial != null:
        return initial(_that);
      case ReceiptManualDiscountRow() when manual != null:
        return manual(_that);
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
    TResult Function(String name, num amount)? promotion,
    TResult Function(POSInitialDiscountSource? source, String label,
            String text, num amount)?
        initial,
    TResult Function(String? percent, num amount)? manual,
    required TResult orElse(),
  }) {
    final _that = this;
    switch (_that) {
      case ReceiptPromotionRow() when promotion != null:
        return promotion(_that.name, _that.amount);
      case ReceiptInitialDiscountRow() when initial != null:
        return initial(_that.source, _that.label, _that.text, _that.amount);
      case ReceiptManualDiscountRow() when manual != null:
        return manual(_that.percent, _that.amount);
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
    required TResult Function(String name, num amount) promotion,
    required TResult Function(POSInitialDiscountSource? source, String label,
            String text, num amount)
        initial,
    required TResult Function(String? percent, num amount) manual,
  }) {
    final _that = this;
    switch (_that) {
      case ReceiptPromotionRow():
        return promotion(_that.name, _that.amount);
      case ReceiptInitialDiscountRow():
        return initial(_that.source, _that.label, _that.text, _that.amount);
      case ReceiptManualDiscountRow():
        return manual(_that.percent, _that.amount);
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
    TResult? Function(String name, num amount)? promotion,
    TResult? Function(POSInitialDiscountSource? source, String label,
            String text, num amount)?
        initial,
    TResult? Function(String? percent, num amount)? manual,
  }) {
    final _that = this;
    switch (_that) {
      case ReceiptPromotionRow() when promotion != null:
        return promotion(_that.name, _that.amount);
      case ReceiptInitialDiscountRow() when initial != null:
        return initial(_that.source, _that.label, _that.text, _that.amount);
      case ReceiptManualDiscountRow() when manual != null:
        return manual(_that.percent, _that.amount);
      case _:
        return null;
    }
  }
}

/// @nodoc

class ReceiptPromotionRow implements ReceiptDiscountRow {
  const ReceiptPromotionRow({required this.name, required this.amount});

  final String name;
  @override
  final num amount;

  /// Create a copy of ReceiptDiscountRow
  /// with the given fields replaced by the non-null parameter values.
  @override
  @JsonKey(includeFromJson: false, includeToJson: false)
  @pragma('vm:prefer-inline')
  $ReceiptPromotionRowCopyWith<ReceiptPromotionRow> get copyWith =>
      _$ReceiptPromotionRowCopyWithImpl<ReceiptPromotionRow>(this, _$identity);

  @override
  bool operator ==(Object other) {
    return identical(this, other) ||
        (other.runtimeType == runtimeType &&
            other is ReceiptPromotionRow &&
            (identical(other.name, name) || other.name == name) &&
            (identical(other.amount, amount) || other.amount == amount));
  }

  @override
  int get hashCode {
    return Object.hash(runtimeType, name, amount);
  }

  @override
  String toString() {
    return 'ReceiptDiscountRow.promotion(name: $name, amount: $amount)';
  }
}

/// @nodoc
abstract mixin class $ReceiptPromotionRowCopyWith<$Res>
    implements $ReceiptDiscountRowCopyWith<$Res> {
  factory $ReceiptPromotionRowCopyWith(
          ReceiptPromotionRow value, $Res Function(ReceiptPromotionRow) _then) =
      _$ReceiptPromotionRowCopyWithImpl;
  @override
  @useResult
  $Res call({String name, num amount});
}

/// @nodoc
class _$ReceiptPromotionRowCopyWithImpl<$Res>
    implements $ReceiptPromotionRowCopyWith<$Res> {
  _$ReceiptPromotionRowCopyWithImpl(this._self, this._then);

  final ReceiptPromotionRow _self;
  final $Res Function(ReceiptPromotionRow) _then;

  /// Create a copy of ReceiptDiscountRow
  /// with the given fields replaced by the non-null parameter values.
  @override
  @pragma('vm:prefer-inline')
  $Res call({
    Object? name = null,
    Object? amount = null,
  }) {
    return _then(ReceiptPromotionRow(
      name: null == name
          ? _self.name
          : name // ignore: cast_nullable_to_non_nullable
              as String,
      amount: null == amount
          ? _self.amount
          : amount // ignore: cast_nullable_to_non_nullable
              as num,
    ));
  }
}

/// @nodoc

class ReceiptInitialDiscountRow implements ReceiptDiscountRow {
  const ReceiptInitialDiscountRow(
      {required this.source,
      required this.label,
      required this.text,
      required this.amount});

  final POSInitialDiscountSource? source;
  final String label;
  final String text;
  @override
  final num amount;

  /// Create a copy of ReceiptDiscountRow
  /// with the given fields replaced by the non-null parameter values.
  @override
  @JsonKey(includeFromJson: false, includeToJson: false)
  @pragma('vm:prefer-inline')
  $ReceiptInitialDiscountRowCopyWith<ReceiptInitialDiscountRow> get copyWith =>
      _$ReceiptInitialDiscountRowCopyWithImpl<ReceiptInitialDiscountRow>(
          this, _$identity);

  @override
  bool operator ==(Object other) {
    return identical(this, other) ||
        (other.runtimeType == runtimeType &&
            other is ReceiptInitialDiscountRow &&
            (identical(other.source, source) || other.source == source) &&
            (identical(other.label, label) || other.label == label) &&
            (identical(other.text, text) || other.text == text) &&
            (identical(other.amount, amount) || other.amount == amount));
  }

  @override
  int get hashCode {
    return Object.hash(runtimeType, source, label, text, amount);
  }

  @override
  String toString() {
    return 'ReceiptDiscountRow.initial(source: $source, label: $label, text: $text, amount: $amount)';
  }
}

/// @nodoc
abstract mixin class $ReceiptInitialDiscountRowCopyWith<$Res>
    implements $ReceiptDiscountRowCopyWith<$Res> {
  factory $ReceiptInitialDiscountRowCopyWith(ReceiptInitialDiscountRow value,
          $Res Function(ReceiptInitialDiscountRow) _then) =
      _$ReceiptInitialDiscountRowCopyWithImpl;
  @override
  @useResult
  $Res call(
      {POSInitialDiscountSource? source,
      String label,
      String text,
      num amount});
}

/// @nodoc
class _$ReceiptInitialDiscountRowCopyWithImpl<$Res>
    implements $ReceiptInitialDiscountRowCopyWith<$Res> {
  _$ReceiptInitialDiscountRowCopyWithImpl(this._self, this._then);

  final ReceiptInitialDiscountRow _self;
  final $Res Function(ReceiptInitialDiscountRow) _then;

  /// Create a copy of ReceiptDiscountRow
  /// with the given fields replaced by the non-null parameter values.
  @override
  @pragma('vm:prefer-inline')
  $Res call({
    Object? source = freezed,
    Object? label = null,
    Object? text = null,
    Object? amount = null,
  }) {
    return _then(ReceiptInitialDiscountRow(
      source: freezed == source
          ? _self.source
          : source // ignore: cast_nullable_to_non_nullable
              as POSInitialDiscountSource?,
      label: null == label
          ? _self.label
          : label // ignore: cast_nullable_to_non_nullable
              as String,
      text: null == text
          ? _self.text
          : text // ignore: cast_nullable_to_non_nullable
              as String,
      amount: null == amount
          ? _self.amount
          : amount // ignore: cast_nullable_to_non_nullable
              as num,
    ));
  }
}

/// @nodoc

class ReceiptManualDiscountRow implements ReceiptDiscountRow {
  const ReceiptManualDiscountRow({this.percent, required this.amount});

  final String? percent;
  @override
  final num amount;

  /// Create a copy of ReceiptDiscountRow
  /// with the given fields replaced by the non-null parameter values.
  @override
  @JsonKey(includeFromJson: false, includeToJson: false)
  @pragma('vm:prefer-inline')
  $ReceiptManualDiscountRowCopyWith<ReceiptManualDiscountRow> get copyWith =>
      _$ReceiptManualDiscountRowCopyWithImpl<ReceiptManualDiscountRow>(
          this, _$identity);

  @override
  bool operator ==(Object other) {
    return identical(this, other) ||
        (other.runtimeType == runtimeType &&
            other is ReceiptManualDiscountRow &&
            (identical(other.percent, percent) || other.percent == percent) &&
            (identical(other.amount, amount) || other.amount == amount));
  }

  @override
  int get hashCode {
    return Object.hash(runtimeType, percent, amount);
  }

  @override
  String toString() {
    return 'ReceiptDiscountRow.manual(percent: $percent, amount: $amount)';
  }
}

/// @nodoc
abstract mixin class $ReceiptManualDiscountRowCopyWith<$Res>
    implements $ReceiptDiscountRowCopyWith<$Res> {
  factory $ReceiptManualDiscountRowCopyWith(ReceiptManualDiscountRow value,
          $Res Function(ReceiptManualDiscountRow) _then) =
      _$ReceiptManualDiscountRowCopyWithImpl;
  @override
  @useResult
  $Res call({String? percent, num amount});
}

/// @nodoc
class _$ReceiptManualDiscountRowCopyWithImpl<$Res>
    implements $ReceiptManualDiscountRowCopyWith<$Res> {
  _$ReceiptManualDiscountRowCopyWithImpl(this._self, this._then);

  final ReceiptManualDiscountRow _self;
  final $Res Function(ReceiptManualDiscountRow) _then;

  /// Create a copy of ReceiptDiscountRow
  /// with the given fields replaced by the non-null parameter values.
  @override
  @pragma('vm:prefer-inline')
  $Res call({
    Object? percent = freezed,
    Object? amount = null,
  }) {
    return _then(ReceiptManualDiscountRow(
      percent: freezed == percent
          ? _self.percent
          : percent // ignore: cast_nullable_to_non_nullable
              as String?,
      amount: null == amount
          ? _self.amount
          : amount // ignore: cast_nullable_to_non_nullable
              as num,
    ));
  }
}

// dart format on
