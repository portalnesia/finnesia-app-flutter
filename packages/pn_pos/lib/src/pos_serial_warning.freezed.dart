// GENERATED CODE - DO NOT MODIFY BY HAND
// coverage:ignore-file
// ignore_for_file: type=lint, type=warning, deprecated_member_use, deprecated_member_use_from_same_package
// ignore_for_file: unused_element, deprecated_member_use, deprecated_member_use_from_same_package, use_function_type_syntax_for_parameters, unnecessary_const, avoid_init_to_null, invalid_override_different_default_values_named, prefer_expression_function_bodies, annotate_overrides, invalid_annotation_target, unnecessary_question_mark

part of 'pos_serial_warning.dart';

// **************************************************************************
// FreezedGenerator
// **************************************************************************

// GENERATED CODE - DO NOT MODIFY BY HAND
// dart format off
T _$identity<T>(T value) => value;

/// @nodoc
mixin _$SerialWarningEntry {
  @JsonKey(name: 'company_id')
  String get companyId;
  @JsonKey(name: 'client_ref')
  String get clientRef;

  /// The posted sale, as the server answered it; null when the answer did not name it.
  @JsonKey(name: 'sale_id')
  String? get saleId;
  @JsonKey(name: 'sale_number')
  String? get saleNumber;

  /// When the money was taken (the queued sale's `paid_at`).
  @JsonKey(name: 'paid_at')
  String get paidAt;

  /// The goods' name of each item, in item order: a warning names its line by place.
  @JsonKey(name: 'item_names')
  List<String> get itemNames;

  /// Empty when only the activity link was dropped.
  List<POSSerialWarning> get warnings;

  /// The error key of the activity link the server did not make; null when it made it or there
  /// was none to make.
  @JsonKey(name: 'activity_link_warning')
  String? get activityLinkWarning;

  /// Create a copy of SerialWarningEntry
  /// with the given fields replaced by the non-null parameter values.
  @JsonKey(includeFromJson: false, includeToJson: false)
  @pragma('vm:prefer-inline')
  $SerialWarningEntryCopyWith<SerialWarningEntry> get copyWith =>
      _$SerialWarningEntryCopyWithImpl<SerialWarningEntry>(
          this as SerialWarningEntry, _$identity);

  /// Serializes this SerialWarningEntry to a JSON map.
  Map<String, dynamic> toJson();

  @override
  bool operator ==(Object other) {
    final _this = this as SerialWarningEntry;
    return identical(this, other) ||
        (other.runtimeType == runtimeType &&
            other is SerialWarningEntry &&
            (identical(other.companyId, _this.companyId) ||
                other.companyId == _this.companyId) &&
            (identical(other.clientRef, _this.clientRef) ||
                other.clientRef == _this.clientRef) &&
            (identical(other.saleId, _this.saleId) ||
                other.saleId == _this.saleId) &&
            (identical(other.saleNumber, _this.saleNumber) ||
                other.saleNumber == _this.saleNumber) &&
            (identical(other.paidAt, _this.paidAt) ||
                other.paidAt == _this.paidAt) &&
            const DeepCollectionEquality()
                .equals(other.itemNames, _this.itemNames) &&
            const DeepCollectionEquality()
                .equals(other.warnings, _this.warnings) &&
            (identical(other.activityLinkWarning, _this.activityLinkWarning) ||
                other.activityLinkWarning == _this.activityLinkWarning));
  }

  @JsonKey(includeFromJson: false, includeToJson: false)
  @override
  int get hashCode {
    final _this = this as SerialWarningEntry;
    return Object.hash(
        runtimeType,
        _this.companyId,
        _this.clientRef,
        _this.saleId,
        _this.saleNumber,
        _this.paidAt,
        const DeepCollectionEquality().hash(_this.itemNames),
        const DeepCollectionEquality().hash(_this.warnings),
        _this.activityLinkWarning);
  }

  @override
  String toString() {
    final _this = this as SerialWarningEntry;
    return 'SerialWarningEntry(companyId: ${_this.companyId}, clientRef: ${_this.clientRef}, saleId: ${_this.saleId}, saleNumber: ${_this.saleNumber}, paidAt: ${_this.paidAt}, itemNames: ${_this.itemNames}, warnings: ${_this.warnings}, activityLinkWarning: ${_this.activityLinkWarning})';
  }
}

/// @nodoc
abstract mixin class $SerialWarningEntryCopyWith<$Res> {
  factory $SerialWarningEntryCopyWith(
          SerialWarningEntry value, $Res Function(SerialWarningEntry) _then) =
      _$SerialWarningEntryCopyWithImpl;
  @useResult
  $Res call(
      {@JsonKey(name: 'company_id') String companyId,
      @JsonKey(name: 'client_ref') String clientRef,
      @JsonKey(name: 'sale_id') String? saleId,
      @JsonKey(name: 'sale_number') String? saleNumber,
      @JsonKey(name: 'paid_at') String paidAt,
      @JsonKey(name: 'item_names') List<String> itemNames,
      List<POSSerialWarning> warnings,
      @JsonKey(name: 'activity_link_warning') String? activityLinkWarning});
}

/// @nodoc
class _$SerialWarningEntryCopyWithImpl<$Res>
    implements $SerialWarningEntryCopyWith<$Res> {
  _$SerialWarningEntryCopyWithImpl(this._self, this._then);

  final SerialWarningEntry _self;
  final $Res Function(SerialWarningEntry) _then;

  /// Create a copy of SerialWarningEntry
  /// with the given fields replaced by the non-null parameter values.
  @pragma('vm:prefer-inline')
  @override
  $Res call({
    Object? companyId = null,
    Object? clientRef = null,
    Object? saleId = freezed,
    Object? saleNumber = freezed,
    Object? paidAt = null,
    Object? itemNames = null,
    Object? warnings = null,
    Object? activityLinkWarning = freezed,
  }) {
    return _then(SerialWarningEntry(
      companyId: null == companyId
          ? _self.companyId
          : companyId // ignore: cast_nullable_to_non_nullable
              as String,
      clientRef: null == clientRef
          ? _self.clientRef
          : clientRef // ignore: cast_nullable_to_non_nullable
              as String,
      saleId: freezed == saleId
          ? _self.saleId
          : saleId // ignore: cast_nullable_to_non_nullable
              as String?,
      saleNumber: freezed == saleNumber
          ? _self.saleNumber
          : saleNumber // ignore: cast_nullable_to_non_nullable
              as String?,
      paidAt: null == paidAt
          ? _self.paidAt
          : paidAt // ignore: cast_nullable_to_non_nullable
              as String,
      itemNames: null == itemNames
          ? _self.itemNames
          : itemNames // ignore: cast_nullable_to_non_nullable
              as List<String>,
      warnings: null == warnings
          ? _self.warnings
          : warnings // ignore: cast_nullable_to_non_nullable
              as List<POSSerialWarning>,
      activityLinkWarning: freezed == activityLinkWarning
          ? _self.activityLinkWarning
          : activityLinkWarning // ignore: cast_nullable_to_non_nullable
              as String?,
    ));
  }
}

/// Adds pattern-matching-related methods to [SerialWarningEntry].
extension SerialWarningEntryPatterns on SerialWarningEntry {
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
    TResult Function(_SerialWarningEntry value)? $default, {
    required TResult orElse(),
  }) {
    final _that = this;
    switch (_that) {
      case _SerialWarningEntry() when $default != null:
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
    TResult Function(_SerialWarningEntry value) $default,
  ) {
    final _that = this;
    switch (_that) {
      case _SerialWarningEntry():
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
    TResult? Function(_SerialWarningEntry value)? $default,
  ) {
    final _that = this;
    switch (_that) {
      case _SerialWarningEntry() when $default != null:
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
            @JsonKey(name: 'company_id') String companyId,
            @JsonKey(name: 'client_ref') String clientRef,
            @JsonKey(name: 'sale_id') String? saleId,
            @JsonKey(name: 'sale_number') String? saleNumber,
            @JsonKey(name: 'paid_at') String paidAt,
            @JsonKey(name: 'item_names') List<String> itemNames,
            List<POSSerialWarning> warnings,
            @JsonKey(name: 'activity_link_warning')
            String? activityLinkWarning)?
        $default, {
    required TResult orElse(),
  }) {
    final _that = this;
    switch (_that) {
      case _SerialWarningEntry() when $default != null:
        return $default(
            _that.companyId,
            _that.clientRef,
            _that.saleId,
            _that.saleNumber,
            _that.paidAt,
            _that.itemNames,
            _that.warnings,
            _that.activityLinkWarning);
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
            @JsonKey(name: 'company_id') String companyId,
            @JsonKey(name: 'client_ref') String clientRef,
            @JsonKey(name: 'sale_id') String? saleId,
            @JsonKey(name: 'sale_number') String? saleNumber,
            @JsonKey(name: 'paid_at') String paidAt,
            @JsonKey(name: 'item_names') List<String> itemNames,
            List<POSSerialWarning> warnings,
            @JsonKey(name: 'activity_link_warning') String? activityLinkWarning)
        $default,
  ) {
    final _that = this;
    switch (_that) {
      case _SerialWarningEntry():
        return $default(
            _that.companyId,
            _that.clientRef,
            _that.saleId,
            _that.saleNumber,
            _that.paidAt,
            _that.itemNames,
            _that.warnings,
            _that.activityLinkWarning);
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
            @JsonKey(name: 'company_id') String companyId,
            @JsonKey(name: 'client_ref') String clientRef,
            @JsonKey(name: 'sale_id') String? saleId,
            @JsonKey(name: 'sale_number') String? saleNumber,
            @JsonKey(name: 'paid_at') String paidAt,
            @JsonKey(name: 'item_names') List<String> itemNames,
            List<POSSerialWarning> warnings,
            @JsonKey(name: 'activity_link_warning')
            String? activityLinkWarning)?
        $default,
  ) {
    final _that = this;
    switch (_that) {
      case _SerialWarningEntry() when $default != null:
        return $default(
            _that.companyId,
            _that.clientRef,
            _that.saleId,
            _that.saleNumber,
            _that.paidAt,
            _that.itemNames,
            _that.warnings,
            _that.activityLinkWarning);
      case _:
        return null;
    }
  }
}

/// @nodoc

@JsonSerializable(explicitToJson: true)
class _SerialWarningEntry implements SerialWarningEntry {
  const _SerialWarningEntry(
      {@JsonKey(name: 'company_id') required this.companyId,
      @JsonKey(name: 'client_ref') required this.clientRef,
      @JsonKey(name: 'sale_id') this.saleId,
      @JsonKey(name: 'sale_number') this.saleNumber,
      @JsonKey(name: 'paid_at') required this.paidAt,
      @JsonKey(name: 'item_names') List<String> itemNames = const <String>[],
      required List<POSSerialWarning> warnings,
      @JsonKey(name: 'activity_link_warning') this.activityLinkWarning})
      : _itemNames = itemNames,
        _warnings = warnings;
  factory _SerialWarningEntry.fromJson(Map<String, dynamic> json) =>
      _$SerialWarningEntryFromJson(json);

  @override
  @JsonKey(name: 'company_id')
  final String companyId;
  @override
  @JsonKey(name: 'client_ref')
  final String clientRef;

  /// The posted sale, as the server answered it; null when the answer did not name it.
  @override
  @JsonKey(name: 'sale_id')
  final String? saleId;
  @override
  @JsonKey(name: 'sale_number')
  final String? saleNumber;

  /// When the money was taken (the queued sale's `paid_at`).
  @override
  @JsonKey(name: 'paid_at')
  final String paidAt;

  /// The goods' name of each item, in item order: a warning names its line by place.
  final List<String> _itemNames;

  /// The goods' name of each item, in item order: a warning names its line by place.
  @override
  @JsonKey(name: 'item_names')
  List<String> get itemNames {
    if (_itemNames is EqualUnmodifiableListView) return _itemNames;
    // ignore: implicit_dynamic_type
    return EqualUnmodifiableListView(_itemNames);
  }

  /// Empty when only the activity link was dropped.
  final List<POSSerialWarning> _warnings;

  /// Empty when only the activity link was dropped.
  @override
  List<POSSerialWarning> get warnings {
    if (_warnings is EqualUnmodifiableListView) return _warnings;
    // ignore: implicit_dynamic_type
    return EqualUnmodifiableListView(_warnings);
  }

  /// The error key of the activity link the server did not make; null when it made it or there
  /// was none to make.
  @override
  @JsonKey(name: 'activity_link_warning')
  final String? activityLinkWarning;

  /// Create a copy of SerialWarningEntry
  /// with the given fields replaced by the non-null parameter values.
  @override
  @JsonKey(includeFromJson: false, includeToJson: false)
  @pragma('vm:prefer-inline')
  _$SerialWarningEntryCopyWith<_SerialWarningEntry> get copyWith =>
      __$SerialWarningEntryCopyWithImpl<_SerialWarningEntry>(this, _$identity);

  @override
  Map<String, dynamic> toJson() {
    return _$SerialWarningEntryToJson(
      this,
    );
  }

  @override
  bool operator ==(Object other) {
    return identical(this, other) ||
        (other.runtimeType == runtimeType &&
            other is _SerialWarningEntry &&
            (identical(other.companyId, companyId) ||
                other.companyId == companyId) &&
            (identical(other.clientRef, clientRef) ||
                other.clientRef == clientRef) &&
            (identical(other.saleId, saleId) || other.saleId == saleId) &&
            (identical(other.saleNumber, saleNumber) ||
                other.saleNumber == saleNumber) &&
            (identical(other.paidAt, paidAt) || other.paidAt == paidAt) &&
            const DeepCollectionEquality()
                .equals(other.itemNames, _itemNames) &&
            const DeepCollectionEquality().equals(other.warnings, _warnings) &&
            (identical(other.activityLinkWarning, activityLinkWarning) ||
                other.activityLinkWarning == activityLinkWarning));
  }

  @JsonKey(includeFromJson: false, includeToJson: false)
  @override
  int get hashCode {
    return Object.hash(
        runtimeType,
        companyId,
        clientRef,
        saleId,
        saleNumber,
        paidAt,
        const DeepCollectionEquality().hash(_itemNames),
        const DeepCollectionEquality().hash(_warnings),
        activityLinkWarning);
  }

  @override
  String toString() {
    return 'SerialWarningEntry(companyId: $companyId, clientRef: $clientRef, saleId: $saleId, saleNumber: $saleNumber, paidAt: $paidAt, itemNames: $itemNames, warnings: $warnings, activityLinkWarning: $activityLinkWarning)';
  }
}

/// @nodoc
abstract mixin class _$SerialWarningEntryCopyWith<$Res>
    implements $SerialWarningEntryCopyWith<$Res> {
  factory _$SerialWarningEntryCopyWith(
          _SerialWarningEntry value, $Res Function(_SerialWarningEntry) _then) =
      __$SerialWarningEntryCopyWithImpl;
  @override
  @useResult
  $Res call(
      {@JsonKey(name: 'company_id') String companyId,
      @JsonKey(name: 'client_ref') String clientRef,
      @JsonKey(name: 'sale_id') String? saleId,
      @JsonKey(name: 'sale_number') String? saleNumber,
      @JsonKey(name: 'paid_at') String paidAt,
      @JsonKey(name: 'item_names') List<String> itemNames,
      List<POSSerialWarning> warnings,
      @JsonKey(name: 'activity_link_warning') String? activityLinkWarning});
}

/// @nodoc
class __$SerialWarningEntryCopyWithImpl<$Res>
    implements _$SerialWarningEntryCopyWith<$Res> {
  __$SerialWarningEntryCopyWithImpl(this._self, this._then);

  final _SerialWarningEntry _self;
  final $Res Function(_SerialWarningEntry) _then;

  /// Create a copy of SerialWarningEntry
  /// with the given fields replaced by the non-null parameter values.
  @override
  @pragma('vm:prefer-inline')
  $Res call({
    Object? companyId = null,
    Object? clientRef = null,
    Object? saleId = freezed,
    Object? saleNumber = freezed,
    Object? paidAt = null,
    Object? itemNames = null,
    Object? warnings = null,
    Object? activityLinkWarning = freezed,
  }) {
    return _then(_SerialWarningEntry(
      companyId: null == companyId
          ? _self.companyId
          : companyId // ignore: cast_nullable_to_non_nullable
              as String,
      clientRef: null == clientRef
          ? _self.clientRef
          : clientRef // ignore: cast_nullable_to_non_nullable
              as String,
      saleId: freezed == saleId
          ? _self.saleId
          : saleId // ignore: cast_nullable_to_non_nullable
              as String?,
      saleNumber: freezed == saleNumber
          ? _self.saleNumber
          : saleNumber // ignore: cast_nullable_to_non_nullable
              as String?,
      paidAt: null == paidAt
          ? _self.paidAt
          : paidAt // ignore: cast_nullable_to_non_nullable
              as String,
      itemNames: null == itemNames
          ? _self._itemNames
          : itemNames // ignore: cast_nullable_to_non_nullable
              as List<String>,
      warnings: null == warnings
          ? _self._warnings
          : warnings // ignore: cast_nullable_to_non_nullable
              as List<POSSerialWarning>,
      activityLinkWarning: freezed == activityLinkWarning
          ? _self.activityLinkWarning
          : activityLinkWarning // ignore: cast_nullable_to_non_nullable
              as String?,
    ));
  }
}

// dart format on
