// GENERATED CODE - DO NOT MODIFY BY HAND
// coverage:ignore-file
// ignore_for_file: type=lint, type=warning, deprecated_member_use, deprecated_member_use_from_same_package
// ignore_for_file: unused_element, deprecated_member_use, deprecated_member_use_from_same_package, use_function_type_syntax_for_parameters, unnecessary_const, avoid_init_to_null, invalid_override_different_default_values_named, prefer_expression_function_bodies, annotate_overrides, invalid_annotation_target, unnecessary_question_mark

part of 'pos_addon.dart';

// **************************************************************************
// FreezedGenerator
// **************************************************************************

// GENERATED CODE - DO NOT MODIFY BY HAND
// dart format off
T _$identity<T>(T value) => value;

/// @nodoc
mixin _$SelectionIssue {
  String get groupId;
  SelectionIssueCode get code;
  int get need;
  int get have;

  /// Create a copy of SelectionIssue
  /// with the given fields replaced by the non-null parameter values.
  @JsonKey(includeFromJson: false, includeToJson: false)
  @pragma('vm:prefer-inline')
  $SelectionIssueCopyWith<SelectionIssue> get copyWith =>
      _$SelectionIssueCopyWithImpl<SelectionIssue>(
          this as SelectionIssue, _$identity);

  @override
  bool operator ==(Object other) {
    final _this = this as SelectionIssue;
    return identical(this, other) ||
        (other.runtimeType == runtimeType &&
            other is SelectionIssue &&
            (identical(other.groupId, _this.groupId) ||
                other.groupId == _this.groupId) &&
            (identical(other.code, _this.code) || other.code == _this.code) &&
            (identical(other.need, _this.need) || other.need == _this.need) &&
            (identical(other.have, _this.have) || other.have == _this.have));
  }

  @override
  int get hashCode {
    final _this = this as SelectionIssue;
    return Object.hash(
        runtimeType, _this.groupId, _this.code, _this.need, _this.have);
  }

  @override
  String toString() {
    final _this = this as SelectionIssue;
    return 'SelectionIssue(groupId: ${_this.groupId}, code: ${_this.code}, need: ${_this.need}, have: ${_this.have})';
  }
}

/// @nodoc
abstract mixin class $SelectionIssueCopyWith<$Res> {
  factory $SelectionIssueCopyWith(
          SelectionIssue value, $Res Function(SelectionIssue) _then) =
      _$SelectionIssueCopyWithImpl;
  @useResult
  $Res call({String groupId, SelectionIssueCode code, int need, int have});
}

/// @nodoc
class _$SelectionIssueCopyWithImpl<$Res>
    implements $SelectionIssueCopyWith<$Res> {
  _$SelectionIssueCopyWithImpl(this._self, this._then);

  final SelectionIssue _self;
  final $Res Function(SelectionIssue) _then;

  /// Create a copy of SelectionIssue
  /// with the given fields replaced by the non-null parameter values.
  @pragma('vm:prefer-inline')
  @override
  $Res call({
    Object? groupId = null,
    Object? code = null,
    Object? need = null,
    Object? have = null,
  }) {
    return _then(SelectionIssue(
      groupId: null == groupId
          ? _self.groupId
          : groupId // ignore: cast_nullable_to_non_nullable
              as String,
      code: null == code
          ? _self.code
          : code // ignore: cast_nullable_to_non_nullable
              as SelectionIssueCode,
      need: null == need
          ? _self.need
          : need // ignore: cast_nullable_to_non_nullable
              as int,
      have: null == have
          ? _self.have
          : have // ignore: cast_nullable_to_non_nullable
              as int,
    ));
  }
}

/// Adds pattern-matching-related methods to [SelectionIssue].
extension SelectionIssuePatterns on SelectionIssue {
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
    TResult Function(_SelectionIssue value)? $default, {
    required TResult orElse(),
  }) {
    final _that = this;
    switch (_that) {
      case _SelectionIssue() when $default != null:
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
    TResult Function(_SelectionIssue value) $default,
  ) {
    final _that = this;
    switch (_that) {
      case _SelectionIssue():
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
    TResult? Function(_SelectionIssue value)? $default,
  ) {
    final _that = this;
    switch (_that) {
      case _SelectionIssue() when $default != null:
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
            String groupId, SelectionIssueCode code, int need, int have)?
        $default, {
    required TResult orElse(),
  }) {
    final _that = this;
    switch (_that) {
      case _SelectionIssue() when $default != null:
        return $default(_that.groupId, _that.code, _that.need, _that.have);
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
            String groupId, SelectionIssueCode code, int need, int have)
        $default,
  ) {
    final _that = this;
    switch (_that) {
      case _SelectionIssue():
        return $default(_that.groupId, _that.code, _that.need, _that.have);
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
            String groupId, SelectionIssueCode code, int need, int have)?
        $default,
  ) {
    final _that = this;
    switch (_that) {
      case _SelectionIssue() when $default != null:
        return $default(_that.groupId, _that.code, _that.need, _that.have);
      case _:
        return null;
    }
  }
}

/// @nodoc

class _SelectionIssue implements SelectionIssue {
  const _SelectionIssue(
      {required this.groupId,
      required this.code,
      required this.need,
      required this.have});

  @override
  final String groupId;
  @override
  final SelectionIssueCode code;
  @override
  final int need;
  @override
  final int have;

  /// Create a copy of SelectionIssue
  /// with the given fields replaced by the non-null parameter values.
  @override
  @JsonKey(includeFromJson: false, includeToJson: false)
  @pragma('vm:prefer-inline')
  _$SelectionIssueCopyWith<_SelectionIssue> get copyWith =>
      __$SelectionIssueCopyWithImpl<_SelectionIssue>(this, _$identity);

  @override
  bool operator ==(Object other) {
    return identical(this, other) ||
        (other.runtimeType == runtimeType &&
            other is _SelectionIssue &&
            (identical(other.groupId, groupId) || other.groupId == groupId) &&
            (identical(other.code, code) || other.code == code) &&
            (identical(other.need, need) || other.need == need) &&
            (identical(other.have, have) || other.have == have));
  }

  @override
  int get hashCode {
    return Object.hash(runtimeType, groupId, code, need, have);
  }

  @override
  String toString() {
    return 'SelectionIssue(groupId: $groupId, code: $code, need: $need, have: $have)';
  }
}

/// @nodoc
abstract mixin class _$SelectionIssueCopyWith<$Res>
    implements $SelectionIssueCopyWith<$Res> {
  factory _$SelectionIssueCopyWith(
          _SelectionIssue value, $Res Function(_SelectionIssue) _then) =
      __$SelectionIssueCopyWithImpl;
  @override
  @useResult
  $Res call({String groupId, SelectionIssueCode code, int need, int have});
}

/// @nodoc
class __$SelectionIssueCopyWithImpl<$Res>
    implements _$SelectionIssueCopyWith<$Res> {
  __$SelectionIssueCopyWithImpl(this._self, this._then);

  final _SelectionIssue _self;
  final $Res Function(_SelectionIssue) _then;

  /// Create a copy of SelectionIssue
  /// with the given fields replaced by the non-null parameter values.
  @override
  @pragma('vm:prefer-inline')
  $Res call({
    Object? groupId = null,
    Object? code = null,
    Object? need = null,
    Object? have = null,
  }) {
    return _then(_SelectionIssue(
      groupId: null == groupId
          ? _self.groupId
          : groupId // ignore: cast_nullable_to_non_nullable
              as String,
      code: null == code
          ? _self.code
          : code // ignore: cast_nullable_to_non_nullable
              as SelectionIssueCode,
      need: null == need
          ? _self.need
          : need // ignore: cast_nullable_to_non_nullable
              as int,
      have: null == have
          ? _self.have
          : have // ignore: cast_nullable_to_non_nullable
              as int,
    ));
  }
}

// dart format on
