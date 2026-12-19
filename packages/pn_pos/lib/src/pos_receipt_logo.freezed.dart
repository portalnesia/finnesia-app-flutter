// GENERATED CODE - DO NOT MODIFY BY HAND
// coverage:ignore-file
// ignore_for_file: type=lint, type=warning, deprecated_member_use, deprecated_member_use_from_same_package
// ignore_for_file: unused_element, deprecated_member_use, deprecated_member_use_from_same_package, use_function_type_syntax_for_parameters, unnecessary_const, avoid_init_to_null, invalid_override_different_default_values_named, prefer_expression_function_bodies, annotate_overrides, invalid_annotation_target, unnecessary_question_mark

part of 'pos_receipt_logo.dart';

// **************************************************************************
// FreezedGenerator
// **************************************************************************

// GENERATED CODE - DO NOT MODIFY BY HAND
// dart format off
T _$identity<T>(T value) => value;

/// @nodoc
mixin _$ReceiptLogoPick {
  @override
  bool operator ==(Object other) {
    return identical(this, other) ||
        (other.runtimeType == runtimeType && other is ReceiptLogoPick);
  }

  @override
  int get hashCode => runtimeType.hashCode;

  @override
  String toString() {
    return 'ReceiptLogoPick()';
  }
}

/// @nodoc
class $ReceiptLogoPickCopyWith<$Res> {
  $ReceiptLogoPickCopyWith(
      ReceiptLogoPick _, $Res Function(ReceiptLogoPick) __);
}

/// Adds pattern-matching-related methods to [ReceiptLogoPick].
extension ReceiptLogoPickPatterns on ReceiptLogoPick {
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
    TResult Function(ReceiptLogoReady value)? ready,
    TResult Function(ReceiptLogoNone value)? none,
    TResult Function(ReceiptLogoFetch value)? fetch,
    required TResult orElse(),
  }) {
    final _that = this;
    switch (_that) {
      case ReceiptLogoReady() when ready != null:
        return ready(_that);
      case ReceiptLogoNone() when none != null:
        return none(_that);
      case ReceiptLogoFetch() when fetch != null:
        return fetch(_that);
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
    required TResult Function(ReceiptLogoReady value) ready,
    required TResult Function(ReceiptLogoNone value) none,
    required TResult Function(ReceiptLogoFetch value) fetch,
  }) {
    final _that = this;
    switch (_that) {
      case ReceiptLogoReady():
        return ready(_that);
      case ReceiptLogoNone():
        return none(_that);
      case ReceiptLogoFetch():
        return fetch(_that);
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
    TResult? Function(ReceiptLogoReady value)? ready,
    TResult? Function(ReceiptLogoNone value)? none,
    TResult? Function(ReceiptLogoFetch value)? fetch,
  }) {
    final _that = this;
    switch (_that) {
      case ReceiptLogoReady() when ready != null:
        return ready(_that);
      case ReceiptLogoNone() when none != null:
        return none(_that);
      case ReceiptLogoFetch() when fetch != null:
        return fetch(_that);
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
    TResult Function(PrintLogo logo)? ready,
    TResult Function()? none,
    TResult Function()? fetch,
    required TResult orElse(),
  }) {
    final _that = this;
    switch (_that) {
      case ReceiptLogoReady() when ready != null:
        return ready(_that.logo);
      case ReceiptLogoNone() when none != null:
        return none();
      case ReceiptLogoFetch() when fetch != null:
        return fetch();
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
    required TResult Function(PrintLogo logo) ready,
    required TResult Function() none,
    required TResult Function() fetch,
  }) {
    final _that = this;
    switch (_that) {
      case ReceiptLogoReady():
        return ready(_that.logo);
      case ReceiptLogoNone():
        return none();
      case ReceiptLogoFetch():
        return fetch();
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
    TResult? Function(PrintLogo logo)? ready,
    TResult? Function()? none,
    TResult? Function()? fetch,
  }) {
    final _that = this;
    switch (_that) {
      case ReceiptLogoReady() when ready != null:
        return ready(_that.logo);
      case ReceiptLogoNone() when none != null:
        return none();
      case ReceiptLogoFetch() when fetch != null:
        return fetch();
      case _:
        return null;
    }
  }
}

/// @nodoc

class ReceiptLogoReady implements ReceiptLogoPick {
  const ReceiptLogoReady(this.logo);

  final PrintLogo logo;

  /// Create a copy of ReceiptLogoPick
  /// with the given fields replaced by the non-null parameter values.
  @JsonKey(includeFromJson: false, includeToJson: false)
  @pragma('vm:prefer-inline')
  $ReceiptLogoReadyCopyWith<ReceiptLogoReady> get copyWith =>
      _$ReceiptLogoReadyCopyWithImpl<ReceiptLogoReady>(this, _$identity);

  @override
  bool operator ==(Object other) {
    return identical(this, other) ||
        (other.runtimeType == runtimeType &&
            other is ReceiptLogoReady &&
            (identical(other.logo, logo) || other.logo == logo));
  }

  @override
  int get hashCode {
    return Object.hash(runtimeType, logo);
  }

  @override
  String toString() {
    return 'ReceiptLogoPick.ready(logo: $logo)';
  }
}

/// @nodoc
abstract mixin class $ReceiptLogoReadyCopyWith<$Res>
    implements $ReceiptLogoPickCopyWith<$Res> {
  factory $ReceiptLogoReadyCopyWith(
          ReceiptLogoReady value, $Res Function(ReceiptLogoReady) _then) =
      _$ReceiptLogoReadyCopyWithImpl;
  @useResult
  $Res call({PrintLogo logo});
}

/// @nodoc
class _$ReceiptLogoReadyCopyWithImpl<$Res>
    implements $ReceiptLogoReadyCopyWith<$Res> {
  _$ReceiptLogoReadyCopyWithImpl(this._self, this._then);

  final ReceiptLogoReady _self;
  final $Res Function(ReceiptLogoReady) _then;

  /// Create a copy of ReceiptLogoPick
  /// with the given fields replaced by the non-null parameter values.
  @pragma('vm:prefer-inline')
  $Res call({
    Object? logo = null,
  }) {
    return _then(ReceiptLogoReady(
      null == logo
          ? _self.logo
          : logo // ignore: cast_nullable_to_non_nullable
              as PrintLogo,
    ));
  }
}

/// @nodoc

class ReceiptLogoNone implements ReceiptLogoPick {
  const ReceiptLogoNone();

  @override
  bool operator ==(Object other) {
    return identical(this, other) ||
        (other.runtimeType == runtimeType && other is ReceiptLogoNone);
  }

  @override
  int get hashCode => runtimeType.hashCode;

  @override
  String toString() {
    return 'ReceiptLogoPick.none()';
  }
}

/// @nodoc

class ReceiptLogoFetch implements ReceiptLogoPick {
  const ReceiptLogoFetch();

  @override
  bool operator ==(Object other) {
    return identical(this, other) ||
        (other.runtimeType == runtimeType && other is ReceiptLogoFetch);
  }

  @override
  int get hashCode => runtimeType.hashCode;

  @override
  String toString() {
    return 'ReceiptLogoPick.fetch()';
  }
}

// dart format on
