// GENERATED CODE - DO NOT MODIFY BY HAND
// coverage:ignore-file
// ignore_for_file: type=lint, type=warning, deprecated_member_use, deprecated_member_use_from_same_package
// ignore_for_file: unused_element, deprecated_member_use, deprecated_member_use_from_same_package, use_function_type_syntax_for_parameters, unnecessary_const, avoid_init_to_null, invalid_override_different_default_values_named, prefer_expression_function_bodies, annotate_overrides, invalid_annotation_target, unnecessary_question_mark

part of 'pos_pricing_cache.dart';

// **************************************************************************
// FreezedGenerator
// **************************************************************************

// GENERATED CODE - DO NOT MODIFY BY HAND
// dart format off
T _$identity<T>(T value) => value;

/// @nodoc
mixin _$PricingSnapshot {
  POSPromotionSyncResponse? get promotions;
  POSPriceAdjustmentSyncResponse? get priceAdjustments;

  /// Create a copy of PricingSnapshot
  /// with the given fields replaced by the non-null parameter values.
  @JsonKey(includeFromJson: false, includeToJson: false)
  @pragma('vm:prefer-inline')
  $PricingSnapshotCopyWith<PricingSnapshot> get copyWith =>
      _$PricingSnapshotCopyWithImpl<PricingSnapshot>(
          this as PricingSnapshot, _$identity);

  @override
  bool operator ==(Object other) {
    final _this = this as PricingSnapshot;
    return identical(this, other) ||
        (other.runtimeType == runtimeType &&
            other is PricingSnapshot &&
            (identical(other.promotions, _this.promotions) ||
                other.promotions == _this.promotions) &&
            (identical(other.priceAdjustments, _this.priceAdjustments) ||
                other.priceAdjustments == _this.priceAdjustments));
  }

  @override
  int get hashCode {
    final _this = this as PricingSnapshot;
    return Object.hash(runtimeType, _this.promotions, _this.priceAdjustments);
  }

  @override
  String toString() {
    final _this = this as PricingSnapshot;
    return 'PricingSnapshot(promotions: ${_this.promotions}, priceAdjustments: ${_this.priceAdjustments})';
  }
}

/// @nodoc
abstract mixin class $PricingSnapshotCopyWith<$Res> {
  factory $PricingSnapshotCopyWith(
          PricingSnapshot value, $Res Function(PricingSnapshot) _then) =
      _$PricingSnapshotCopyWithImpl;
  @useResult
  $Res call(
      {POSPromotionSyncResponse? promotions,
      POSPriceAdjustmentSyncResponse? priceAdjustments});

  $POSPromotionSyncResponseCopyWith<$Res>? get promotions;
  $POSPriceAdjustmentSyncResponseCopyWith<$Res>? get priceAdjustments;
}

/// @nodoc
class _$PricingSnapshotCopyWithImpl<$Res>
    implements $PricingSnapshotCopyWith<$Res> {
  _$PricingSnapshotCopyWithImpl(this._self, this._then);

  final PricingSnapshot _self;
  final $Res Function(PricingSnapshot) _then;

  /// Create a copy of PricingSnapshot
  /// with the given fields replaced by the non-null parameter values.
  @pragma('vm:prefer-inline')
  @override
  $Res call({
    Object? promotions = freezed,
    Object? priceAdjustments = freezed,
  }) {
    return _then(PricingSnapshot(
      promotions: freezed == promotions
          ? _self.promotions
          : promotions // ignore: cast_nullable_to_non_nullable
              as POSPromotionSyncResponse?,
      priceAdjustments: freezed == priceAdjustments
          ? _self.priceAdjustments
          : priceAdjustments // ignore: cast_nullable_to_non_nullable
              as POSPriceAdjustmentSyncResponse?,
    ));
  }

  /// Create a copy of PricingSnapshot
  /// with the given fields replaced by the non-null parameter values.
  @override
  @pragma('vm:prefer-inline')
  $POSPromotionSyncResponseCopyWith<$Res>? get promotions {
    if (_self.promotions == null) {
      return null;
    }

    return $POSPromotionSyncResponseCopyWith<$Res>(_self.promotions!, (value) {
      return _then(_self.copyWith(promotions: value));
    });
  }

  /// Create a copy of PricingSnapshot
  /// with the given fields replaced by the non-null parameter values.
  @override
  @pragma('vm:prefer-inline')
  $POSPriceAdjustmentSyncResponseCopyWith<$Res>? get priceAdjustments {
    if (_self.priceAdjustments == null) {
      return null;
    }

    return $POSPriceAdjustmentSyncResponseCopyWith<$Res>(
        _self.priceAdjustments!, (value) {
      return _then(_self.copyWith(priceAdjustments: value));
    });
  }
}

/// Adds pattern-matching-related methods to [PricingSnapshot].
extension PricingSnapshotPatterns on PricingSnapshot {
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
    TResult Function(_PricingSnapshot value)? $default, {
    required TResult orElse(),
  }) {
    final _that = this;
    switch (_that) {
      case _PricingSnapshot() when $default != null:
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
    TResult Function(_PricingSnapshot value) $default,
  ) {
    final _that = this;
    switch (_that) {
      case _PricingSnapshot():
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
    TResult? Function(_PricingSnapshot value)? $default,
  ) {
    final _that = this;
    switch (_that) {
      case _PricingSnapshot() when $default != null:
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
    TResult Function(POSPromotionSyncResponse? promotions,
            POSPriceAdjustmentSyncResponse? priceAdjustments)?
        $default, {
    required TResult orElse(),
  }) {
    final _that = this;
    switch (_that) {
      case _PricingSnapshot() when $default != null:
        return $default(_that.promotions, _that.priceAdjustments);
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
    TResult Function(POSPromotionSyncResponse? promotions,
            POSPriceAdjustmentSyncResponse? priceAdjustments)
        $default,
  ) {
    final _that = this;
    switch (_that) {
      case _PricingSnapshot():
        return $default(_that.promotions, _that.priceAdjustments);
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
    TResult? Function(POSPromotionSyncResponse? promotions,
            POSPriceAdjustmentSyncResponse? priceAdjustments)?
        $default,
  ) {
    final _that = this;
    switch (_that) {
      case _PricingSnapshot() when $default != null:
        return $default(_that.promotions, _that.priceAdjustments);
      case _:
        return null;
    }
  }
}

/// @nodoc

class _PricingSnapshot implements PricingSnapshot {
  const _PricingSnapshot({this.promotions, this.priceAdjustments});

  @override
  final POSPromotionSyncResponse? promotions;
  @override
  final POSPriceAdjustmentSyncResponse? priceAdjustments;

  /// Create a copy of PricingSnapshot
  /// with the given fields replaced by the non-null parameter values.
  @override
  @JsonKey(includeFromJson: false, includeToJson: false)
  @pragma('vm:prefer-inline')
  _$PricingSnapshotCopyWith<_PricingSnapshot> get copyWith =>
      __$PricingSnapshotCopyWithImpl<_PricingSnapshot>(this, _$identity);

  @override
  bool operator ==(Object other) {
    return identical(this, other) ||
        (other.runtimeType == runtimeType &&
            other is _PricingSnapshot &&
            (identical(other.promotions, promotions) ||
                other.promotions == promotions) &&
            (identical(other.priceAdjustments, priceAdjustments) ||
                other.priceAdjustments == priceAdjustments));
  }

  @override
  int get hashCode {
    return Object.hash(runtimeType, promotions, priceAdjustments);
  }

  @override
  String toString() {
    return 'PricingSnapshot(promotions: $promotions, priceAdjustments: $priceAdjustments)';
  }
}

/// @nodoc
abstract mixin class _$PricingSnapshotCopyWith<$Res>
    implements $PricingSnapshotCopyWith<$Res> {
  factory _$PricingSnapshotCopyWith(
          _PricingSnapshot value, $Res Function(_PricingSnapshot) _then) =
      __$PricingSnapshotCopyWithImpl;
  @override
  @useResult
  $Res call(
      {POSPromotionSyncResponse? promotions,
      POSPriceAdjustmentSyncResponse? priceAdjustments});

  @override
  $POSPromotionSyncResponseCopyWith<$Res>? get promotions;
  @override
  $POSPriceAdjustmentSyncResponseCopyWith<$Res>? get priceAdjustments;
}

/// @nodoc
class __$PricingSnapshotCopyWithImpl<$Res>
    implements _$PricingSnapshotCopyWith<$Res> {
  __$PricingSnapshotCopyWithImpl(this._self, this._then);

  final _PricingSnapshot _self;
  final $Res Function(_PricingSnapshot) _then;

  /// Create a copy of PricingSnapshot
  /// with the given fields replaced by the non-null parameter values.
  @override
  @pragma('vm:prefer-inline')
  $Res call({
    Object? promotions = freezed,
    Object? priceAdjustments = freezed,
  }) {
    return _then(_PricingSnapshot(
      promotions: freezed == promotions
          ? _self.promotions
          : promotions // ignore: cast_nullable_to_non_nullable
              as POSPromotionSyncResponse?,
      priceAdjustments: freezed == priceAdjustments
          ? _self.priceAdjustments
          : priceAdjustments // ignore: cast_nullable_to_non_nullable
              as POSPriceAdjustmentSyncResponse?,
    ));
  }

  /// Create a copy of PricingSnapshot
  /// with the given fields replaced by the non-null parameter values.
  @override
  @pragma('vm:prefer-inline')
  $POSPromotionSyncResponseCopyWith<$Res>? get promotions {
    if (_self.promotions == null) {
      return null;
    }

    return $POSPromotionSyncResponseCopyWith<$Res>(_self.promotions!, (value) {
      return _then(_self.copyWith(promotions: value));
    });
  }

  /// Create a copy of PricingSnapshot
  /// with the given fields replaced by the non-null parameter values.
  @override
  @pragma('vm:prefer-inline')
  $POSPriceAdjustmentSyncResponseCopyWith<$Res>? get priceAdjustments {
    if (_self.priceAdjustments == null) {
      return null;
    }

    return $POSPriceAdjustmentSyncResponseCopyWith<$Res>(
        _self.priceAdjustments!, (value) {
      return _then(_self.copyWith(priceAdjustments: value));
    });
  }
}

// dart format on
