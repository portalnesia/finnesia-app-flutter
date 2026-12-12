// GENERATED CODE - DO NOT MODIFY BY HAND
// coverage:ignore-file
// ignore_for_file: type=lint, type=warning, deprecated_member_use, deprecated_member_use_from_same_package
// ignore_for_file: unused_element, deprecated_member_use, deprecated_member_use_from_same_package, use_function_type_syntax_for_parameters, unnecessary_const, avoid_init_to_null, invalid_override_different_default_values_named, prefer_expression_function_bodies, annotate_overrides, invalid_annotation_target, unnecessary_question_mark

part of 'pos_tender.dart';

// **************************************************************************
// FreezedGenerator
// **************************************************************************

// GENERATED CODE - DO NOT MODIFY BY HAND
// dart format off
T _$identity<T>(T value) => value;

/// @nodoc
mixin _$TenderMethodOption {
  String get code;
  String get name;

  /// Create a copy of TenderMethodOption
  /// with the given fields replaced by the non-null parameter values.
  @JsonKey(includeFromJson: false, includeToJson: false)
  @pragma('vm:prefer-inline')
  $TenderMethodOptionCopyWith<TenderMethodOption> get copyWith =>
      _$TenderMethodOptionCopyWithImpl<TenderMethodOption>(
          this as TenderMethodOption, _$identity);

  /// Serializes this TenderMethodOption to a JSON map.
  Map<String, dynamic> toJson();

  @override
  bool operator ==(Object other) {
    final _this = this as TenderMethodOption;
    return identical(this, other) ||
        (other.runtimeType == runtimeType &&
            other is TenderMethodOption &&
            (identical(other.code, _this.code) || other.code == _this.code) &&
            (identical(other.name, _this.name) || other.name == _this.name));
  }

  @JsonKey(includeFromJson: false, includeToJson: false)
  @override
  int get hashCode {
    final _this = this as TenderMethodOption;
    return Object.hash(runtimeType, _this.code, _this.name);
  }

  @override
  String toString() {
    final _this = this as TenderMethodOption;
    return 'TenderMethodOption(code: ${_this.code}, name: ${_this.name})';
  }
}

/// @nodoc
abstract mixin class $TenderMethodOptionCopyWith<$Res> {
  factory $TenderMethodOptionCopyWith(
          TenderMethodOption value, $Res Function(TenderMethodOption) _then) =
      _$TenderMethodOptionCopyWithImpl;
  @useResult
  $Res call({String code, String name});
}

/// @nodoc
class _$TenderMethodOptionCopyWithImpl<$Res>
    implements $TenderMethodOptionCopyWith<$Res> {
  _$TenderMethodOptionCopyWithImpl(this._self, this._then);

  final TenderMethodOption _self;
  final $Res Function(TenderMethodOption) _then;

  /// Create a copy of TenderMethodOption
  /// with the given fields replaced by the non-null parameter values.
  @pragma('vm:prefer-inline')
  @override
  $Res call({
    Object? code = null,
    Object? name = null,
  }) {
    return _then(TenderMethodOption(
      code: null == code
          ? _self.code
          : code // ignore: cast_nullable_to_non_nullable
              as String,
      name: null == name
          ? _self.name
          : name // ignore: cast_nullable_to_non_nullable
              as String,
    ));
  }
}

/// Adds pattern-matching-related methods to [TenderMethodOption].
extension TenderMethodOptionPatterns on TenderMethodOption {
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
    TResult Function(_TenderMethodOption value)? $default, {
    required TResult orElse(),
  }) {
    final _that = this;
    switch (_that) {
      case _TenderMethodOption() when $default != null:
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
    TResult Function(_TenderMethodOption value) $default,
  ) {
    final _that = this;
    switch (_that) {
      case _TenderMethodOption():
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
    TResult? Function(_TenderMethodOption value)? $default,
  ) {
    final _that = this;
    switch (_that) {
      case _TenderMethodOption() when $default != null:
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
    TResult Function(String code, String name)? $default, {
    required TResult orElse(),
  }) {
    final _that = this;
    switch (_that) {
      case _TenderMethodOption() when $default != null:
        return $default(_that.code, _that.name);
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
    TResult Function(String code, String name) $default,
  ) {
    final _that = this;
    switch (_that) {
      case _TenderMethodOption():
        return $default(_that.code, _that.name);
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
    TResult? Function(String code, String name)? $default,
  ) {
    final _that = this;
    switch (_that) {
      case _TenderMethodOption() when $default != null:
        return $default(_that.code, _that.name);
      case _:
        return null;
    }
  }
}

/// @nodoc
@JsonSerializable()
class _TenderMethodOption implements TenderMethodOption {
  const _TenderMethodOption({required this.code, required this.name});
  factory _TenderMethodOption.fromJson(Map<String, dynamic> json) =>
      _$TenderMethodOptionFromJson(json);

  @override
  final String code;
  @override
  final String name;

  /// Create a copy of TenderMethodOption
  /// with the given fields replaced by the non-null parameter values.
  @override
  @JsonKey(includeFromJson: false, includeToJson: false)
  @pragma('vm:prefer-inline')
  _$TenderMethodOptionCopyWith<_TenderMethodOption> get copyWith =>
      __$TenderMethodOptionCopyWithImpl<_TenderMethodOption>(this, _$identity);

  @override
  Map<String, dynamic> toJson() {
    return _$TenderMethodOptionToJson(
      this,
    );
  }

  @override
  bool operator ==(Object other) {
    return identical(this, other) ||
        (other.runtimeType == runtimeType &&
            other is _TenderMethodOption &&
            (identical(other.code, code) || other.code == code) &&
            (identical(other.name, name) || other.name == name));
  }

  @JsonKey(includeFromJson: false, includeToJson: false)
  @override
  int get hashCode {
    return Object.hash(runtimeType, code, name);
  }

  @override
  String toString() {
    return 'TenderMethodOption(code: $code, name: $name)';
  }
}

/// @nodoc
abstract mixin class _$TenderMethodOptionCopyWith<$Res>
    implements $TenderMethodOptionCopyWith<$Res> {
  factory _$TenderMethodOptionCopyWith(
          _TenderMethodOption value, $Res Function(_TenderMethodOption) _then) =
      __$TenderMethodOptionCopyWithImpl;
  @override
  @useResult
  $Res call({String code, String name});
}

/// @nodoc
class __$TenderMethodOptionCopyWithImpl<$Res>
    implements _$TenderMethodOptionCopyWith<$Res> {
  __$TenderMethodOptionCopyWithImpl(this._self, this._then);

  final _TenderMethodOption _self;
  final $Res Function(_TenderMethodOption) _then;

  /// Create a copy of TenderMethodOption
  /// with the given fields replaced by the non-null parameter values.
  @override
  @pragma('vm:prefer-inline')
  $Res call({
    Object? code = null,
    Object? name = null,
  }) {
    return _then(_TenderMethodOption(
      code: null == code
          ? _self.code
          : code // ignore: cast_nullable_to_non_nullable
              as String,
      name: null == name
          ? _self.name
          : name // ignore: cast_nullable_to_non_nullable
              as String,
    ));
  }
}

/// @nodoc
mixin _$TenderDraft {
  String get id;
  String get method;
  num get amount;
  String? get reference;

  /// Create a copy of TenderDraft
  /// with the given fields replaced by the non-null parameter values.
  @JsonKey(includeFromJson: false, includeToJson: false)
  @pragma('vm:prefer-inline')
  $TenderDraftCopyWith<TenderDraft> get copyWith =>
      _$TenderDraftCopyWithImpl<TenderDraft>(this as TenderDraft, _$identity);

  @override
  bool operator ==(Object other) {
    final _this = this as TenderDraft;
    return identical(this, other) ||
        (other.runtimeType == runtimeType &&
            other is TenderDraft &&
            (identical(other.id, _this.id) || other.id == _this.id) &&
            (identical(other.method, _this.method) ||
                other.method == _this.method) &&
            (identical(other.amount, _this.amount) ||
                other.amount == _this.amount) &&
            (identical(other.reference, _this.reference) ||
                other.reference == _this.reference));
  }

  @override
  int get hashCode {
    final _this = this as TenderDraft;
    return Object.hash(
        runtimeType, _this.id, _this.method, _this.amount, _this.reference);
  }

  @override
  String toString() {
    final _this = this as TenderDraft;
    return 'TenderDraft(id: ${_this.id}, method: ${_this.method}, amount: ${_this.amount}, reference: ${_this.reference})';
  }
}

/// @nodoc
abstract mixin class $TenderDraftCopyWith<$Res> {
  factory $TenderDraftCopyWith(
          TenderDraft value, $Res Function(TenderDraft) _then) =
      _$TenderDraftCopyWithImpl;
  @useResult
  $Res call({String id, String method, num amount, String? reference});
}

/// @nodoc
class _$TenderDraftCopyWithImpl<$Res> implements $TenderDraftCopyWith<$Res> {
  _$TenderDraftCopyWithImpl(this._self, this._then);

  final TenderDraft _self;
  final $Res Function(TenderDraft) _then;

  /// Create a copy of TenderDraft
  /// with the given fields replaced by the non-null parameter values.
  @pragma('vm:prefer-inline')
  @override
  $Res call({
    Object? id = null,
    Object? method = null,
    Object? amount = null,
    Object? reference = freezed,
  }) {
    return _then(TenderDraft(
      id: null == id
          ? _self.id
          : id // ignore: cast_nullable_to_non_nullable
              as String,
      method: null == method
          ? _self.method
          : method // ignore: cast_nullable_to_non_nullable
              as String,
      amount: null == amount
          ? _self.amount
          : amount // ignore: cast_nullable_to_non_nullable
              as num,
      reference: freezed == reference
          ? _self.reference
          : reference // ignore: cast_nullable_to_non_nullable
              as String?,
    ));
  }
}

/// Adds pattern-matching-related methods to [TenderDraft].
extension TenderDraftPatterns on TenderDraft {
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
    TResult Function(_TenderDraft value)? $default, {
    required TResult orElse(),
  }) {
    final _that = this;
    switch (_that) {
      case _TenderDraft() when $default != null:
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
    TResult Function(_TenderDraft value) $default,
  ) {
    final _that = this;
    switch (_that) {
      case _TenderDraft():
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
    TResult? Function(_TenderDraft value)? $default,
  ) {
    final _that = this;
    switch (_that) {
      case _TenderDraft() when $default != null:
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
    TResult Function(String id, String method, num amount, String? reference)?
        $default, {
    required TResult orElse(),
  }) {
    final _that = this;
    switch (_that) {
      case _TenderDraft() when $default != null:
        return $default(_that.id, _that.method, _that.amount, _that.reference);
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
    TResult Function(String id, String method, num amount, String? reference)
        $default,
  ) {
    final _that = this;
    switch (_that) {
      case _TenderDraft():
        return $default(_that.id, _that.method, _that.amount, _that.reference);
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
    TResult? Function(String id, String method, num amount, String? reference)?
        $default,
  ) {
    final _that = this;
    switch (_that) {
      case _TenderDraft() when $default != null:
        return $default(_that.id, _that.method, _that.amount, _that.reference);
      case _:
        return null;
    }
  }
}

/// @nodoc

class _TenderDraft implements TenderDraft {
  const _TenderDraft(
      {required this.id,
      required this.method,
      required this.amount,
      this.reference});

  @override
  final String id;
  @override
  final String method;
  @override
  final num amount;
  @override
  final String? reference;

  /// Create a copy of TenderDraft
  /// with the given fields replaced by the non-null parameter values.
  @override
  @JsonKey(includeFromJson: false, includeToJson: false)
  @pragma('vm:prefer-inline')
  _$TenderDraftCopyWith<_TenderDraft> get copyWith =>
      __$TenderDraftCopyWithImpl<_TenderDraft>(this, _$identity);

  @override
  bool operator ==(Object other) {
    return identical(this, other) ||
        (other.runtimeType == runtimeType &&
            other is _TenderDraft &&
            (identical(other.id, id) || other.id == id) &&
            (identical(other.method, method) || other.method == method) &&
            (identical(other.amount, amount) || other.amount == amount) &&
            (identical(other.reference, reference) ||
                other.reference == reference));
  }

  @override
  int get hashCode {
    return Object.hash(runtimeType, id, method, amount, reference);
  }

  @override
  String toString() {
    return 'TenderDraft(id: $id, method: $method, amount: $amount, reference: $reference)';
  }
}

/// @nodoc
abstract mixin class _$TenderDraftCopyWith<$Res>
    implements $TenderDraftCopyWith<$Res> {
  factory _$TenderDraftCopyWith(
          _TenderDraft value, $Res Function(_TenderDraft) _then) =
      __$TenderDraftCopyWithImpl;
  @override
  @useResult
  $Res call({String id, String method, num amount, String? reference});
}

/// @nodoc
class __$TenderDraftCopyWithImpl<$Res> implements _$TenderDraftCopyWith<$Res> {
  __$TenderDraftCopyWithImpl(this._self, this._then);

  final _TenderDraft _self;
  final $Res Function(_TenderDraft) _then;

  /// Create a copy of TenderDraft
  /// with the given fields replaced by the non-null parameter values.
  @override
  @pragma('vm:prefer-inline')
  $Res call({
    Object? id = null,
    Object? method = null,
    Object? amount = null,
    Object? reference = freezed,
  }) {
    return _then(_TenderDraft(
      id: null == id
          ? _self.id
          : id // ignore: cast_nullable_to_non_nullable
              as String,
      method: null == method
          ? _self.method
          : method // ignore: cast_nullable_to_non_nullable
              as String,
      amount: null == amount
          ? _self.amount
          : amount // ignore: cast_nullable_to_non_nullable
              as num,
      reference: freezed == reference
          ? _self.reference
          : reference // ignore: cast_nullable_to_non_nullable
              as String?,
    ));
  }
}

/// @nodoc
mixin _$TenderSummary {
  num get paid;
  num get remaining;
  num get change;

  /// Create a copy of TenderSummary
  /// with the given fields replaced by the non-null parameter values.
  @JsonKey(includeFromJson: false, includeToJson: false)
  @pragma('vm:prefer-inline')
  $TenderSummaryCopyWith<TenderSummary> get copyWith =>
      _$TenderSummaryCopyWithImpl<TenderSummary>(
          this as TenderSummary, _$identity);

  @override
  bool operator ==(Object other) {
    final _this = this as TenderSummary;
    return identical(this, other) ||
        (other.runtimeType == runtimeType &&
            other is TenderSummary &&
            (identical(other.paid, _this.paid) || other.paid == _this.paid) &&
            (identical(other.remaining, _this.remaining) ||
                other.remaining == _this.remaining) &&
            (identical(other.change, _this.change) ||
                other.change == _this.change));
  }

  @override
  int get hashCode {
    final _this = this as TenderSummary;
    return Object.hash(runtimeType, _this.paid, _this.remaining, _this.change);
  }

  @override
  String toString() {
    final _this = this as TenderSummary;
    return 'TenderSummary(paid: ${_this.paid}, remaining: ${_this.remaining}, change: ${_this.change})';
  }
}

/// @nodoc
abstract mixin class $TenderSummaryCopyWith<$Res> {
  factory $TenderSummaryCopyWith(
          TenderSummary value, $Res Function(TenderSummary) _then) =
      _$TenderSummaryCopyWithImpl;
  @useResult
  $Res call({num paid, num remaining, num change});
}

/// @nodoc
class _$TenderSummaryCopyWithImpl<$Res>
    implements $TenderSummaryCopyWith<$Res> {
  _$TenderSummaryCopyWithImpl(this._self, this._then);

  final TenderSummary _self;
  final $Res Function(TenderSummary) _then;

  /// Create a copy of TenderSummary
  /// with the given fields replaced by the non-null parameter values.
  @pragma('vm:prefer-inline')
  @override
  $Res call({
    Object? paid = null,
    Object? remaining = null,
    Object? change = null,
  }) {
    return _then(TenderSummary(
      paid: null == paid
          ? _self.paid
          : paid // ignore: cast_nullable_to_non_nullable
              as num,
      remaining: null == remaining
          ? _self.remaining
          : remaining // ignore: cast_nullable_to_non_nullable
              as num,
      change: null == change
          ? _self.change
          : change // ignore: cast_nullable_to_non_nullable
              as num,
    ));
  }
}

/// Adds pattern-matching-related methods to [TenderSummary].
extension TenderSummaryPatterns on TenderSummary {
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
    TResult Function(_TenderSummary value)? $default, {
    required TResult orElse(),
  }) {
    final _that = this;
    switch (_that) {
      case _TenderSummary() when $default != null:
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
    TResult Function(_TenderSummary value) $default,
  ) {
    final _that = this;
    switch (_that) {
      case _TenderSummary():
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
    TResult? Function(_TenderSummary value)? $default,
  ) {
    final _that = this;
    switch (_that) {
      case _TenderSummary() when $default != null:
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
    TResult Function(num paid, num remaining, num change)? $default, {
    required TResult orElse(),
  }) {
    final _that = this;
    switch (_that) {
      case _TenderSummary() when $default != null:
        return $default(_that.paid, _that.remaining, _that.change);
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
    TResult Function(num paid, num remaining, num change) $default,
  ) {
    final _that = this;
    switch (_that) {
      case _TenderSummary():
        return $default(_that.paid, _that.remaining, _that.change);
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
    TResult? Function(num paid, num remaining, num change)? $default,
  ) {
    final _that = this;
    switch (_that) {
      case _TenderSummary() when $default != null:
        return $default(_that.paid, _that.remaining, _that.change);
      case _:
        return null;
    }
  }
}

/// @nodoc

class _TenderSummary implements TenderSummary {
  const _TenderSummary(
      {required this.paid, required this.remaining, required this.change});

  @override
  final num paid;
  @override
  final num remaining;
  @override
  final num change;

  /// Create a copy of TenderSummary
  /// with the given fields replaced by the non-null parameter values.
  @override
  @JsonKey(includeFromJson: false, includeToJson: false)
  @pragma('vm:prefer-inline')
  _$TenderSummaryCopyWith<_TenderSummary> get copyWith =>
      __$TenderSummaryCopyWithImpl<_TenderSummary>(this, _$identity);

  @override
  bool operator ==(Object other) {
    return identical(this, other) ||
        (other.runtimeType == runtimeType &&
            other is _TenderSummary &&
            (identical(other.paid, paid) || other.paid == paid) &&
            (identical(other.remaining, remaining) ||
                other.remaining == remaining) &&
            (identical(other.change, change) || other.change == change));
  }

  @override
  int get hashCode {
    return Object.hash(runtimeType, paid, remaining, change);
  }

  @override
  String toString() {
    return 'TenderSummary(paid: $paid, remaining: $remaining, change: $change)';
  }
}

/// @nodoc
abstract mixin class _$TenderSummaryCopyWith<$Res>
    implements $TenderSummaryCopyWith<$Res> {
  factory _$TenderSummaryCopyWith(
          _TenderSummary value, $Res Function(_TenderSummary) _then) =
      __$TenderSummaryCopyWithImpl;
  @override
  @useResult
  $Res call({num paid, num remaining, num change});
}

/// @nodoc
class __$TenderSummaryCopyWithImpl<$Res>
    implements _$TenderSummaryCopyWith<$Res> {
  __$TenderSummaryCopyWithImpl(this._self, this._then);

  final _TenderSummary _self;
  final $Res Function(_TenderSummary) _then;

  /// Create a copy of TenderSummary
  /// with the given fields replaced by the non-null parameter values.
  @override
  @pragma('vm:prefer-inline')
  $Res call({
    Object? paid = null,
    Object? remaining = null,
    Object? change = null,
  }) {
    return _then(_TenderSummary(
      paid: null == paid
          ? _self.paid
          : paid // ignore: cast_nullable_to_non_nullable
              as num,
      remaining: null == remaining
          ? _self.remaining
          : remaining // ignore: cast_nullable_to_non_nullable
              as num,
      change: null == change
          ? _self.change
          : change // ignore: cast_nullable_to_non_nullable
              as num,
    ));
  }
}

/// @nodoc
mixin _$TenderBuildResult {
  @override
  bool operator ==(Object other) {
    return identical(this, other) ||
        (other.runtimeType == runtimeType && other is TenderBuildResult);
  }

  @override
  int get hashCode => runtimeType.hashCode;

  @override
  String toString() {
    return 'TenderBuildResult()';
  }
}

/// @nodoc
class $TenderBuildResultCopyWith<$Res> {
  $TenderBuildResultCopyWith(
      TenderBuildResult _, $Res Function(TenderBuildResult) __);
}

/// Adds pattern-matching-related methods to [TenderBuildResult].
extension TenderBuildResultPatterns on TenderBuildResult {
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
    TResult Function(TenderBuildOk value)? ok,
    TResult Function(TenderBuildFailed value)? failed,
    required TResult orElse(),
  }) {
    final _that = this;
    switch (_that) {
      case TenderBuildOk() when ok != null:
        return ok(_that);
      case TenderBuildFailed() when failed != null:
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
    required TResult Function(TenderBuildOk value) ok,
    required TResult Function(TenderBuildFailed value) failed,
  }) {
    final _that = this;
    switch (_that) {
      case TenderBuildOk():
        return ok(_that);
      case TenderBuildFailed():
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
    TResult? Function(TenderBuildOk value)? ok,
    TResult? Function(TenderBuildFailed value)? failed,
  }) {
    final _that = this;
    switch (_that) {
      case TenderBuildOk() when ok != null:
        return ok(_that);
      case TenderBuildFailed() when failed != null:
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
    TResult Function(List<POSTenderDTO> tenders)? ok,
    TResult Function(TenderProblem problem)? failed,
    required TResult orElse(),
  }) {
    final _that = this;
    switch (_that) {
      case TenderBuildOk() when ok != null:
        return ok(_that.tenders);
      case TenderBuildFailed() when failed != null:
        return failed(_that.problem);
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
    required TResult Function(List<POSTenderDTO> tenders) ok,
    required TResult Function(TenderProblem problem) failed,
  }) {
    final _that = this;
    switch (_that) {
      case TenderBuildOk():
        return ok(_that.tenders);
      case TenderBuildFailed():
        return failed(_that.problem);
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
    TResult? Function(List<POSTenderDTO> tenders)? ok,
    TResult? Function(TenderProblem problem)? failed,
  }) {
    final _that = this;
    switch (_that) {
      case TenderBuildOk() when ok != null:
        return ok(_that.tenders);
      case TenderBuildFailed() when failed != null:
        return failed(_that.problem);
      case _:
        return null;
    }
  }
}

/// @nodoc

class TenderBuildOk implements TenderBuildResult {
  const TenderBuildOk(List<POSTenderDTO> tenders) : _tenders = tenders;

  final List<POSTenderDTO> _tenders;
  List<POSTenderDTO> get tenders {
    if (_tenders is EqualUnmodifiableListView) return _tenders;
    // ignore: implicit_dynamic_type
    return EqualUnmodifiableListView(_tenders);
  }

  /// Create a copy of TenderBuildResult
  /// with the given fields replaced by the non-null parameter values.
  @JsonKey(includeFromJson: false, includeToJson: false)
  @pragma('vm:prefer-inline')
  $TenderBuildOkCopyWith<TenderBuildOk> get copyWith =>
      _$TenderBuildOkCopyWithImpl<TenderBuildOk>(this, _$identity);

  @override
  bool operator ==(Object other) {
    return identical(this, other) ||
        (other.runtimeType == runtimeType &&
            other is TenderBuildOk &&
            const DeepCollectionEquality().equals(other.tenders, _tenders));
  }

  @override
  int get hashCode {
    return Object.hash(
        runtimeType, const DeepCollectionEquality().hash(_tenders));
  }

  @override
  String toString() {
    return 'TenderBuildResult.ok(tenders: $tenders)';
  }
}

/// @nodoc
abstract mixin class $TenderBuildOkCopyWith<$Res>
    implements $TenderBuildResultCopyWith<$Res> {
  factory $TenderBuildOkCopyWith(
          TenderBuildOk value, $Res Function(TenderBuildOk) _then) =
      _$TenderBuildOkCopyWithImpl;
  @useResult
  $Res call({List<POSTenderDTO> tenders});
}

/// @nodoc
class _$TenderBuildOkCopyWithImpl<$Res>
    implements $TenderBuildOkCopyWith<$Res> {
  _$TenderBuildOkCopyWithImpl(this._self, this._then);

  final TenderBuildOk _self;
  final $Res Function(TenderBuildOk) _then;

  /// Create a copy of TenderBuildResult
  /// with the given fields replaced by the non-null parameter values.
  @pragma('vm:prefer-inline')
  $Res call({
    Object? tenders = null,
  }) {
    return _then(TenderBuildOk(
      null == tenders
          ? _self._tenders
          : tenders // ignore: cast_nullable_to_non_nullable
              as List<POSTenderDTO>,
    ));
  }
}

/// @nodoc

class TenderBuildFailed implements TenderBuildResult {
  const TenderBuildFailed(this.problem);

  final TenderProblem problem;

  /// Create a copy of TenderBuildResult
  /// with the given fields replaced by the non-null parameter values.
  @JsonKey(includeFromJson: false, includeToJson: false)
  @pragma('vm:prefer-inline')
  $TenderBuildFailedCopyWith<TenderBuildFailed> get copyWith =>
      _$TenderBuildFailedCopyWithImpl<TenderBuildFailed>(this, _$identity);

  @override
  bool operator ==(Object other) {
    return identical(this, other) ||
        (other.runtimeType == runtimeType &&
            other is TenderBuildFailed &&
            (identical(other.problem, problem) || other.problem == problem));
  }

  @override
  int get hashCode {
    return Object.hash(runtimeType, problem);
  }

  @override
  String toString() {
    return 'TenderBuildResult.failed(problem: $problem)';
  }
}

/// @nodoc
abstract mixin class $TenderBuildFailedCopyWith<$Res>
    implements $TenderBuildResultCopyWith<$Res> {
  factory $TenderBuildFailedCopyWith(
          TenderBuildFailed value, $Res Function(TenderBuildFailed) _then) =
      _$TenderBuildFailedCopyWithImpl;
  @useResult
  $Res call({TenderProblem problem});
}

/// @nodoc
class _$TenderBuildFailedCopyWithImpl<$Res>
    implements $TenderBuildFailedCopyWith<$Res> {
  _$TenderBuildFailedCopyWithImpl(this._self, this._then);

  final TenderBuildFailed _self;
  final $Res Function(TenderBuildFailed) _then;

  /// Create a copy of TenderBuildResult
  /// with the given fields replaced by the non-null parameter values.
  @pragma('vm:prefer-inline')
  $Res call({
    Object? problem = null,
  }) {
    return _then(TenderBuildFailed(
      null == problem
          ? _self.problem
          : problem // ignore: cast_nullable_to_non_nullable
              as TenderProblem,
    ));
  }
}

// dart format on
