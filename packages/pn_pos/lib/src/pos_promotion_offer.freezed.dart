// GENERATED CODE - DO NOT MODIFY BY HAND
// coverage:ignore-file
// ignore_for_file: type=lint, type=warning, deprecated_member_use, deprecated_member_use_from_same_package
// ignore_for_file: unused_element, deprecated_member_use, deprecated_member_use_from_same_package, use_function_type_syntax_for_parameters, unnecessary_const, avoid_init_to_null, invalid_override_different_default_values_named, prefer_expression_function_bodies, annotate_overrides, invalid_annotation_target, unnecessary_question_mark

part of 'pos_promotion_offer.dart';

// **************************************************************************
// FreezedGenerator
// **************************************************************************

// GENERATED CODE - DO NOT MODIFY BY HAND
// dart format off
T _$identity<T>(T value) => value;
PromotionOfferReason _$PromotionOfferReasonFromJson(Map<String, dynamic> json) {
  switch (json['code']) {
    case 'MIN_QTY':
      return PromotionOfferMinQty.fromJson(json);
    case 'MIN_AMOUNT':
      return PromotionOfferMinAmount.fromJson(json);
    case 'NOT_COMBINABLE':
      return PromotionOfferNotCombinable.fromJson(json);
    case 'ALL_NOT_COMBINABLE':
      return PromotionOfferAllNotCombinable.fromJson(json);
    case 'OTHER_LINE':
      return PromotionOfferOtherLine.fromJson(json);
    case 'NOT_APPLIED':
      return PromotionOfferNotApplied.fromJson(json);

    default:
      throw CheckedFromJsonException(json, 'code', 'PromotionOfferReason',
          'Invalid union type "${json['code']}"!');
  }
}

/// @nodoc
mixin _$PromotionOfferReason {
  /// Serializes this PromotionOfferReason to a JSON map.
  Map<String, dynamic> toJson();

  @override
  bool operator ==(Object other) {
    return identical(this, other) ||
        (other.runtimeType == runtimeType && other is PromotionOfferReason);
  }

  @JsonKey(includeFromJson: false, includeToJson: false)
  @override
  int get hashCode => runtimeType.hashCode;

  @override
  String toString() {
    return 'PromotionOfferReason()';
  }
}

/// @nodoc
class $PromotionOfferReasonCopyWith<$Res> {
  $PromotionOfferReasonCopyWith(
      PromotionOfferReason _, $Res Function(PromotionOfferReason) __);
}

/// Adds pattern-matching-related methods to [PromotionOfferReason].
extension PromotionOfferReasonPatterns on PromotionOfferReason {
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
    TResult Function(PromotionOfferMinQty value)? minQty,
    TResult Function(PromotionOfferMinAmount value)? minAmount,
    TResult Function(PromotionOfferNotCombinable value)? notCombinable,
    TResult Function(PromotionOfferAllNotCombinable value)? allNotCombinable,
    TResult Function(PromotionOfferOtherLine value)? otherLine,
    TResult Function(PromotionOfferNotApplied value)? notApplied,
    required TResult orElse(),
  }) {
    final _that = this;
    switch (_that) {
      case PromotionOfferMinQty() when minQty != null:
        return minQty(_that);
      case PromotionOfferMinAmount() when minAmount != null:
        return minAmount(_that);
      case PromotionOfferNotCombinable() when notCombinable != null:
        return notCombinable(_that);
      case PromotionOfferAllNotCombinable() when allNotCombinable != null:
        return allNotCombinable(_that);
      case PromotionOfferOtherLine() when otherLine != null:
        return otherLine(_that);
      case PromotionOfferNotApplied() when notApplied != null:
        return notApplied(_that);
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
    required TResult Function(PromotionOfferMinQty value) minQty,
    required TResult Function(PromotionOfferMinAmount value) minAmount,
    required TResult Function(PromotionOfferNotCombinable value) notCombinable,
    required TResult Function(PromotionOfferAllNotCombinable value)
        allNotCombinable,
    required TResult Function(PromotionOfferOtherLine value) otherLine,
    required TResult Function(PromotionOfferNotApplied value) notApplied,
  }) {
    final _that = this;
    switch (_that) {
      case PromotionOfferMinQty():
        return minQty(_that);
      case PromotionOfferMinAmount():
        return minAmount(_that);
      case PromotionOfferNotCombinable():
        return notCombinable(_that);
      case PromotionOfferAllNotCombinable():
        return allNotCombinable(_that);
      case PromotionOfferOtherLine():
        return otherLine(_that);
      case PromotionOfferNotApplied():
        return notApplied(_that);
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
    TResult? Function(PromotionOfferMinQty value)? minQty,
    TResult? Function(PromotionOfferMinAmount value)? minAmount,
    TResult? Function(PromotionOfferNotCombinable value)? notCombinable,
    TResult? Function(PromotionOfferAllNotCombinable value)? allNotCombinable,
    TResult? Function(PromotionOfferOtherLine value)? otherLine,
    TResult? Function(PromotionOfferNotApplied value)? notApplied,
  }) {
    final _that = this;
    switch (_that) {
      case PromotionOfferMinQty() when minQty != null:
        return minQty(_that);
      case PromotionOfferMinAmount() when minAmount != null:
        return minAmount(_that);
      case PromotionOfferNotCombinable() when notCombinable != null:
        return notCombinable(_that);
      case PromotionOfferAllNotCombinable() when allNotCombinable != null:
        return allNotCombinable(_that);
      case PromotionOfferOtherLine() when otherLine != null:
        return otherLine(_that);
      case PromotionOfferNotApplied() when notApplied != null:
        return notApplied(_that);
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
    TResult Function(num need, num have,
            @JsonKey(name: 'product_ids') List<String> productIds)?
        minQty,
    TResult Function(num need, num have)? minAmount,
    TResult Function(@JsonKey(name: 'promotion_name') String promotionName)?
        notCombinable,
    TResult Function()? allNotCombinable,
    TResult Function()? otherLine,
    TResult Function()? notApplied,
    required TResult orElse(),
  }) {
    final _that = this;
    switch (_that) {
      case PromotionOfferMinQty() when minQty != null:
        return minQty(_that.need, _that.have, _that.productIds);
      case PromotionOfferMinAmount() when minAmount != null:
        return minAmount(_that.need, _that.have);
      case PromotionOfferNotCombinable() when notCombinable != null:
        return notCombinable(_that.promotionName);
      case PromotionOfferAllNotCombinable() when allNotCombinable != null:
        return allNotCombinable();
      case PromotionOfferOtherLine() when otherLine != null:
        return otherLine();
      case PromotionOfferNotApplied() when notApplied != null:
        return notApplied();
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
    required TResult Function(num need, num have,
            @JsonKey(name: 'product_ids') List<String> productIds)
        minQty,
    required TResult Function(num need, num have) minAmount,
    required TResult Function(
            @JsonKey(name: 'promotion_name') String promotionName)
        notCombinable,
    required TResult Function() allNotCombinable,
    required TResult Function() otherLine,
    required TResult Function() notApplied,
  }) {
    final _that = this;
    switch (_that) {
      case PromotionOfferMinQty():
        return minQty(_that.need, _that.have, _that.productIds);
      case PromotionOfferMinAmount():
        return minAmount(_that.need, _that.have);
      case PromotionOfferNotCombinable():
        return notCombinable(_that.promotionName);
      case PromotionOfferAllNotCombinable():
        return allNotCombinable();
      case PromotionOfferOtherLine():
        return otherLine();
      case PromotionOfferNotApplied():
        return notApplied();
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
    TResult? Function(num need, num have,
            @JsonKey(name: 'product_ids') List<String> productIds)?
        minQty,
    TResult? Function(num need, num have)? minAmount,
    TResult? Function(@JsonKey(name: 'promotion_name') String promotionName)?
        notCombinable,
    TResult? Function()? allNotCombinable,
    TResult? Function()? otherLine,
    TResult? Function()? notApplied,
  }) {
    final _that = this;
    switch (_that) {
      case PromotionOfferMinQty() when minQty != null:
        return minQty(_that.need, _that.have, _that.productIds);
      case PromotionOfferMinAmount() when minAmount != null:
        return minAmount(_that.need, _that.have);
      case PromotionOfferNotCombinable() when notCombinable != null:
        return notCombinable(_that.promotionName);
      case PromotionOfferAllNotCombinable() when allNotCombinable != null:
        return allNotCombinable();
      case PromotionOfferOtherLine() when otherLine != null:
        return otherLine();
      case PromotionOfferNotApplied() when notApplied != null:
        return notApplied();
      case _:
        return null;
    }
  }
}

/// @nodoc
@JsonSerializable()
class PromotionOfferMinQty implements PromotionOfferReason {
  const PromotionOfferMinQty(
      {required this.need,
      required this.have,
      @JsonKey(name: 'product_ids') required List<String> productIds,
      String? $type})
      : _productIds = productIds,
        $type = $type ?? 'MIN_QTY';
  factory PromotionOfferMinQty.fromJson(Map<String, dynamic> json) =>
      _$PromotionOfferMinQtyFromJson(json);

  final num need;
  final num have;
  final List<String> _productIds;
  @JsonKey(name: 'product_ids')
  List<String> get productIds {
    if (_productIds is EqualUnmodifiableListView) return _productIds;
    // ignore: implicit_dynamic_type
    return EqualUnmodifiableListView(_productIds);
  }

  @JsonKey(name: 'code')
  final String $type;

  /// Create a copy of PromotionOfferReason
  /// with the given fields replaced by the non-null parameter values.
  @JsonKey(includeFromJson: false, includeToJson: false)
  @pragma('vm:prefer-inline')
  $PromotionOfferMinQtyCopyWith<PromotionOfferMinQty> get copyWith =>
      _$PromotionOfferMinQtyCopyWithImpl<PromotionOfferMinQty>(
          this, _$identity);

  @override
  Map<String, dynamic> toJson() {
    return _$PromotionOfferMinQtyToJson(
      this,
    );
  }

  @override
  bool operator ==(Object other) {
    return identical(this, other) ||
        (other.runtimeType == runtimeType &&
            other is PromotionOfferMinQty &&
            (identical(other.need, need) || other.need == need) &&
            (identical(other.have, have) || other.have == have) &&
            const DeepCollectionEquality()
                .equals(other.productIds, _productIds));
  }

  @JsonKey(includeFromJson: false, includeToJson: false)
  @override
  int get hashCode {
    return Object.hash(runtimeType, need, have,
        const DeepCollectionEquality().hash(_productIds));
  }

  @override
  String toString() {
    return 'PromotionOfferReason.minQty(need: $need, have: $have, productIds: $productIds)';
  }
}

/// @nodoc
abstract mixin class $PromotionOfferMinQtyCopyWith<$Res>
    implements $PromotionOfferReasonCopyWith<$Res> {
  factory $PromotionOfferMinQtyCopyWith(PromotionOfferMinQty value,
          $Res Function(PromotionOfferMinQty) _then) =
      _$PromotionOfferMinQtyCopyWithImpl;
  @useResult
  $Res call(
      {num need,
      num have,
      @JsonKey(name: 'product_ids') List<String> productIds});
}

/// @nodoc
class _$PromotionOfferMinQtyCopyWithImpl<$Res>
    implements $PromotionOfferMinQtyCopyWith<$Res> {
  _$PromotionOfferMinQtyCopyWithImpl(this._self, this._then);

  final PromotionOfferMinQty _self;
  final $Res Function(PromotionOfferMinQty) _then;

  /// Create a copy of PromotionOfferReason
  /// with the given fields replaced by the non-null parameter values.
  @pragma('vm:prefer-inline')
  $Res call({
    Object? need = null,
    Object? have = null,
    Object? productIds = null,
  }) {
    return _then(PromotionOfferMinQty(
      need: null == need
          ? _self.need
          : need // ignore: cast_nullable_to_non_nullable
              as num,
      have: null == have
          ? _self.have
          : have // ignore: cast_nullable_to_non_nullable
              as num,
      productIds: null == productIds
          ? _self._productIds
          : productIds // ignore: cast_nullable_to_non_nullable
              as List<String>,
    ));
  }
}

/// @nodoc
@JsonSerializable()
class PromotionOfferMinAmount implements PromotionOfferReason {
  const PromotionOfferMinAmount(
      {required this.need, required this.have, String? $type})
      : $type = $type ?? 'MIN_AMOUNT';
  factory PromotionOfferMinAmount.fromJson(Map<String, dynamic> json) =>
      _$PromotionOfferMinAmountFromJson(json);

  final num need;
  final num have;

  @JsonKey(name: 'code')
  final String $type;

  /// Create a copy of PromotionOfferReason
  /// with the given fields replaced by the non-null parameter values.
  @JsonKey(includeFromJson: false, includeToJson: false)
  @pragma('vm:prefer-inline')
  $PromotionOfferMinAmountCopyWith<PromotionOfferMinAmount> get copyWith =>
      _$PromotionOfferMinAmountCopyWithImpl<PromotionOfferMinAmount>(
          this, _$identity);

  @override
  Map<String, dynamic> toJson() {
    return _$PromotionOfferMinAmountToJson(
      this,
    );
  }

  @override
  bool operator ==(Object other) {
    return identical(this, other) ||
        (other.runtimeType == runtimeType &&
            other is PromotionOfferMinAmount &&
            (identical(other.need, need) || other.need == need) &&
            (identical(other.have, have) || other.have == have));
  }

  @JsonKey(includeFromJson: false, includeToJson: false)
  @override
  int get hashCode {
    return Object.hash(runtimeType, need, have);
  }

  @override
  String toString() {
    return 'PromotionOfferReason.minAmount(need: $need, have: $have)';
  }
}

/// @nodoc
abstract mixin class $PromotionOfferMinAmountCopyWith<$Res>
    implements $PromotionOfferReasonCopyWith<$Res> {
  factory $PromotionOfferMinAmountCopyWith(PromotionOfferMinAmount value,
          $Res Function(PromotionOfferMinAmount) _then) =
      _$PromotionOfferMinAmountCopyWithImpl;
  @useResult
  $Res call({num need, num have});
}

/// @nodoc
class _$PromotionOfferMinAmountCopyWithImpl<$Res>
    implements $PromotionOfferMinAmountCopyWith<$Res> {
  _$PromotionOfferMinAmountCopyWithImpl(this._self, this._then);

  final PromotionOfferMinAmount _self;
  final $Res Function(PromotionOfferMinAmount) _then;

  /// Create a copy of PromotionOfferReason
  /// with the given fields replaced by the non-null parameter values.
  @pragma('vm:prefer-inline')
  $Res call({
    Object? need = null,
    Object? have = null,
  }) {
    return _then(PromotionOfferMinAmount(
      need: null == need
          ? _self.need
          : need // ignore: cast_nullable_to_non_nullable
              as num,
      have: null == have
          ? _self.have
          : have // ignore: cast_nullable_to_non_nullable
              as num,
    ));
  }
}

/// @nodoc
@JsonSerializable()
class PromotionOfferNotCombinable implements PromotionOfferReason {
  const PromotionOfferNotCombinable(
      {@JsonKey(name: 'promotion_name') required this.promotionName,
      String? $type})
      : $type = $type ?? 'NOT_COMBINABLE';
  factory PromotionOfferNotCombinable.fromJson(Map<String, dynamic> json) =>
      _$PromotionOfferNotCombinableFromJson(json);

  @JsonKey(name: 'promotion_name')
  final String promotionName;

  @JsonKey(name: 'code')
  final String $type;

  /// Create a copy of PromotionOfferReason
  /// with the given fields replaced by the non-null parameter values.
  @JsonKey(includeFromJson: false, includeToJson: false)
  @pragma('vm:prefer-inline')
  $PromotionOfferNotCombinableCopyWith<PromotionOfferNotCombinable>
      get copyWith => _$PromotionOfferNotCombinableCopyWithImpl<
          PromotionOfferNotCombinable>(this, _$identity);

  @override
  Map<String, dynamic> toJson() {
    return _$PromotionOfferNotCombinableToJson(
      this,
    );
  }

  @override
  bool operator ==(Object other) {
    return identical(this, other) ||
        (other.runtimeType == runtimeType &&
            other is PromotionOfferNotCombinable &&
            (identical(other.promotionName, promotionName) ||
                other.promotionName == promotionName));
  }

  @JsonKey(includeFromJson: false, includeToJson: false)
  @override
  int get hashCode {
    return Object.hash(runtimeType, promotionName);
  }

  @override
  String toString() {
    return 'PromotionOfferReason.notCombinable(promotionName: $promotionName)';
  }
}

/// @nodoc
abstract mixin class $PromotionOfferNotCombinableCopyWith<$Res>
    implements $PromotionOfferReasonCopyWith<$Res> {
  factory $PromotionOfferNotCombinableCopyWith(
          PromotionOfferNotCombinable value,
          $Res Function(PromotionOfferNotCombinable) _then) =
      _$PromotionOfferNotCombinableCopyWithImpl;
  @useResult
  $Res call({@JsonKey(name: 'promotion_name') String promotionName});
}

/// @nodoc
class _$PromotionOfferNotCombinableCopyWithImpl<$Res>
    implements $PromotionOfferNotCombinableCopyWith<$Res> {
  _$PromotionOfferNotCombinableCopyWithImpl(this._self, this._then);

  final PromotionOfferNotCombinable _self;
  final $Res Function(PromotionOfferNotCombinable) _then;

  /// Create a copy of PromotionOfferReason
  /// with the given fields replaced by the non-null parameter values.
  @pragma('vm:prefer-inline')
  $Res call({
    Object? promotionName = null,
  }) {
    return _then(PromotionOfferNotCombinable(
      promotionName: null == promotionName
          ? _self.promotionName
          : promotionName // ignore: cast_nullable_to_non_nullable
              as String,
    ));
  }
}

/// @nodoc
@JsonSerializable()
class PromotionOfferAllNotCombinable implements PromotionOfferReason {
  const PromotionOfferAllNotCombinable({String? $type})
      : $type = $type ?? 'ALL_NOT_COMBINABLE';
  factory PromotionOfferAllNotCombinable.fromJson(Map<String, dynamic> json) =>
      _$PromotionOfferAllNotCombinableFromJson(json);

  @JsonKey(name: 'code')
  final String $type;

  @override
  Map<String, dynamic> toJson() {
    return _$PromotionOfferAllNotCombinableToJson(
      this,
    );
  }

  @override
  bool operator ==(Object other) {
    return identical(this, other) ||
        (other.runtimeType == runtimeType &&
            other is PromotionOfferAllNotCombinable);
  }

  @JsonKey(includeFromJson: false, includeToJson: false)
  @override
  int get hashCode => runtimeType.hashCode;

  @override
  String toString() {
    return 'PromotionOfferReason.allNotCombinable()';
  }
}

/// @nodoc
@JsonSerializable()
class PromotionOfferOtherLine implements PromotionOfferReason {
  const PromotionOfferOtherLine({String? $type})
      : $type = $type ?? 'OTHER_LINE';
  factory PromotionOfferOtherLine.fromJson(Map<String, dynamic> json) =>
      _$PromotionOfferOtherLineFromJson(json);

  @JsonKey(name: 'code')
  final String $type;

  @override
  Map<String, dynamic> toJson() {
    return _$PromotionOfferOtherLineToJson(
      this,
    );
  }

  @override
  bool operator ==(Object other) {
    return identical(this, other) ||
        (other.runtimeType == runtimeType && other is PromotionOfferOtherLine);
  }

  @JsonKey(includeFromJson: false, includeToJson: false)
  @override
  int get hashCode => runtimeType.hashCode;

  @override
  String toString() {
    return 'PromotionOfferReason.otherLine()';
  }
}

/// @nodoc
@JsonSerializable()
class PromotionOfferNotApplied implements PromotionOfferReason {
  const PromotionOfferNotApplied({String? $type})
      : $type = $type ?? 'NOT_APPLIED';
  factory PromotionOfferNotApplied.fromJson(Map<String, dynamic> json) =>
      _$PromotionOfferNotAppliedFromJson(json);

  @JsonKey(name: 'code')
  final String $type;

  @override
  Map<String, dynamic> toJson() {
    return _$PromotionOfferNotAppliedToJson(
      this,
    );
  }

  @override
  bool operator ==(Object other) {
    return identical(this, other) ||
        (other.runtimeType == runtimeType && other is PromotionOfferNotApplied);
  }

  @JsonKey(includeFromJson: false, includeToJson: false)
  @override
  int get hashCode => runtimeType.hashCode;

  @override
  String toString() {
    return 'PromotionOfferReason.notApplied()';
  }
}

/// @nodoc
mixin _$PromotionOffer {
  @JsonKey(name: 'promotion_id')
  String get promotionId;
  String get name;
  @JsonKey(name: 'condition_note')
  String? get conditionNote;
  PromotionOfferStatus get status;

  /// Null for [PromotionOfferStatus.applied] and [PromotionOfferStatus.available].
  PromotionOfferReason? get reason;

  /// Create a copy of PromotionOffer
  /// with the given fields replaced by the non-null parameter values.
  @JsonKey(includeFromJson: false, includeToJson: false)
  @pragma('vm:prefer-inline')
  $PromotionOfferCopyWith<PromotionOffer> get copyWith =>
      _$PromotionOfferCopyWithImpl<PromotionOffer>(
          this as PromotionOffer, _$identity);

  /// Serializes this PromotionOffer to a JSON map.
  Map<String, dynamic> toJson();

  @override
  bool operator ==(Object other) {
    final _this = this as PromotionOffer;
    return identical(this, other) ||
        (other.runtimeType == runtimeType &&
            other is PromotionOffer &&
            (identical(other.promotionId, _this.promotionId) ||
                other.promotionId == _this.promotionId) &&
            (identical(other.name, _this.name) || other.name == _this.name) &&
            (identical(other.conditionNote, _this.conditionNote) ||
                other.conditionNote == _this.conditionNote) &&
            (identical(other.status, _this.status) ||
                other.status == _this.status) &&
            (identical(other.reason, _this.reason) ||
                other.reason == _this.reason));
  }

  @JsonKey(includeFromJson: false, includeToJson: false)
  @override
  int get hashCode {
    final _this = this as PromotionOffer;
    return Object.hash(runtimeType, _this.promotionId, _this.name,
        _this.conditionNote, _this.status, _this.reason);
  }

  @override
  String toString() {
    final _this = this as PromotionOffer;
    return 'PromotionOffer(promotionId: ${_this.promotionId}, name: ${_this.name}, conditionNote: ${_this.conditionNote}, status: ${_this.status}, reason: ${_this.reason})';
  }
}

/// @nodoc
abstract mixin class $PromotionOfferCopyWith<$Res> {
  factory $PromotionOfferCopyWith(
          PromotionOffer value, $Res Function(PromotionOffer) _then) =
      _$PromotionOfferCopyWithImpl;
  @useResult
  $Res call(
      {@JsonKey(name: 'promotion_id') String promotionId,
      String name,
      @JsonKey(name: 'condition_note') String? conditionNote,
      PromotionOfferStatus status,
      PromotionOfferReason? reason});

  $PromotionOfferReasonCopyWith<$Res>? get reason;
}

/// @nodoc
class _$PromotionOfferCopyWithImpl<$Res>
    implements $PromotionOfferCopyWith<$Res> {
  _$PromotionOfferCopyWithImpl(this._self, this._then);

  final PromotionOffer _self;
  final $Res Function(PromotionOffer) _then;

  /// Create a copy of PromotionOffer
  /// with the given fields replaced by the non-null parameter values.
  @pragma('vm:prefer-inline')
  @override
  $Res call({
    Object? promotionId = null,
    Object? name = null,
    Object? conditionNote = freezed,
    Object? status = null,
    Object? reason = freezed,
  }) {
    return _then(PromotionOffer(
      promotionId: null == promotionId
          ? _self.promotionId
          : promotionId // ignore: cast_nullable_to_non_nullable
              as String,
      name: null == name
          ? _self.name
          : name // ignore: cast_nullable_to_non_nullable
              as String,
      conditionNote: freezed == conditionNote
          ? _self.conditionNote
          : conditionNote // ignore: cast_nullable_to_non_nullable
              as String?,
      status: null == status
          ? _self.status
          : status // ignore: cast_nullable_to_non_nullable
              as PromotionOfferStatus,
      reason: freezed == reason
          ? _self.reason
          : reason // ignore: cast_nullable_to_non_nullable
              as PromotionOfferReason?,
    ));
  }

  /// Create a copy of PromotionOffer
  /// with the given fields replaced by the non-null parameter values.
  @override
  @pragma('vm:prefer-inline')
  $PromotionOfferReasonCopyWith<$Res>? get reason {
    if (_self.reason == null) {
      return null;
    }

    return $PromotionOfferReasonCopyWith<$Res>(_self.reason!, (value) {
      return _then(_self.copyWith(reason: value));
    });
  }
}

/// Adds pattern-matching-related methods to [PromotionOffer].
extension PromotionOfferPatterns on PromotionOffer {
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
    TResult Function(_PromotionOffer value)? $default, {
    required TResult orElse(),
  }) {
    final _that = this;
    switch (_that) {
      case _PromotionOffer() when $default != null:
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
    TResult Function(_PromotionOffer value) $default,
  ) {
    final _that = this;
    switch (_that) {
      case _PromotionOffer():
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
    TResult? Function(_PromotionOffer value)? $default,
  ) {
    final _that = this;
    switch (_that) {
      case _PromotionOffer() when $default != null:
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
            @JsonKey(name: 'condition_note') String? conditionNote,
            PromotionOfferStatus status,
            PromotionOfferReason? reason)?
        $default, {
    required TResult orElse(),
  }) {
    final _that = this;
    switch (_that) {
      case _PromotionOffer() when $default != null:
        return $default(_that.promotionId, _that.name, _that.conditionNote,
            _that.status, _that.reason);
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
            @JsonKey(name: 'condition_note') String? conditionNote,
            PromotionOfferStatus status,
            PromotionOfferReason? reason)
        $default,
  ) {
    final _that = this;
    switch (_that) {
      case _PromotionOffer():
        return $default(_that.promotionId, _that.name, _that.conditionNote,
            _that.status, _that.reason);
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
            @JsonKey(name: 'condition_note') String? conditionNote,
            PromotionOfferStatus status,
            PromotionOfferReason? reason)?
        $default,
  ) {
    final _that = this;
    switch (_that) {
      case _PromotionOffer() when $default != null:
        return $default(_that.promotionId, _that.name, _that.conditionNote,
            _that.status, _that.reason);
      case _:
        return null;
    }
  }
}

/// @nodoc
@JsonSerializable()
class _PromotionOffer implements PromotionOffer {
  const _PromotionOffer(
      {@JsonKey(name: 'promotion_id') required this.promotionId,
      required this.name,
      @JsonKey(name: 'condition_note') this.conditionNote,
      required this.status,
      this.reason});
  factory _PromotionOffer.fromJson(Map<String, dynamic> json) =>
      _$PromotionOfferFromJson(json);

  @override
  @JsonKey(name: 'promotion_id')
  final String promotionId;
  @override
  final String name;
  @override
  @JsonKey(name: 'condition_note')
  final String? conditionNote;
  @override
  final PromotionOfferStatus status;

  /// Null for [PromotionOfferStatus.applied] and [PromotionOfferStatus.available].
  @override
  final PromotionOfferReason? reason;

  /// Create a copy of PromotionOffer
  /// with the given fields replaced by the non-null parameter values.
  @override
  @JsonKey(includeFromJson: false, includeToJson: false)
  @pragma('vm:prefer-inline')
  _$PromotionOfferCopyWith<_PromotionOffer> get copyWith =>
      __$PromotionOfferCopyWithImpl<_PromotionOffer>(this, _$identity);

  @override
  Map<String, dynamic> toJson() {
    return _$PromotionOfferToJson(
      this,
    );
  }

  @override
  bool operator ==(Object other) {
    return identical(this, other) ||
        (other.runtimeType == runtimeType &&
            other is _PromotionOffer &&
            (identical(other.promotionId, promotionId) ||
                other.promotionId == promotionId) &&
            (identical(other.name, name) || other.name == name) &&
            (identical(other.conditionNote, conditionNote) ||
                other.conditionNote == conditionNote) &&
            (identical(other.status, status) || other.status == status) &&
            (identical(other.reason, reason) || other.reason == reason));
  }

  @JsonKey(includeFromJson: false, includeToJson: false)
  @override
  int get hashCode {
    return Object.hash(
        runtimeType, promotionId, name, conditionNote, status, reason);
  }

  @override
  String toString() {
    return 'PromotionOffer(promotionId: $promotionId, name: $name, conditionNote: $conditionNote, status: $status, reason: $reason)';
  }
}

/// @nodoc
abstract mixin class _$PromotionOfferCopyWith<$Res>
    implements $PromotionOfferCopyWith<$Res> {
  factory _$PromotionOfferCopyWith(
          _PromotionOffer value, $Res Function(_PromotionOffer) _then) =
      __$PromotionOfferCopyWithImpl;
  @override
  @useResult
  $Res call(
      {@JsonKey(name: 'promotion_id') String promotionId,
      String name,
      @JsonKey(name: 'condition_note') String? conditionNote,
      PromotionOfferStatus status,
      PromotionOfferReason? reason});

  @override
  $PromotionOfferReasonCopyWith<$Res>? get reason;
}

/// @nodoc
class __$PromotionOfferCopyWithImpl<$Res>
    implements _$PromotionOfferCopyWith<$Res> {
  __$PromotionOfferCopyWithImpl(this._self, this._then);

  final _PromotionOffer _self;
  final $Res Function(_PromotionOffer) _then;

  /// Create a copy of PromotionOffer
  /// with the given fields replaced by the non-null parameter values.
  @override
  @pragma('vm:prefer-inline')
  $Res call({
    Object? promotionId = null,
    Object? name = null,
    Object? conditionNote = freezed,
    Object? status = null,
    Object? reason = freezed,
  }) {
    return _then(_PromotionOffer(
      promotionId: null == promotionId
          ? _self.promotionId
          : promotionId // ignore: cast_nullable_to_non_nullable
              as String,
      name: null == name
          ? _self.name
          : name // ignore: cast_nullable_to_non_nullable
              as String,
      conditionNote: freezed == conditionNote
          ? _self.conditionNote
          : conditionNote // ignore: cast_nullable_to_non_nullable
              as String?,
      status: null == status
          ? _self.status
          : status // ignore: cast_nullable_to_non_nullable
              as PromotionOfferStatus,
      reason: freezed == reason
          ? _self.reason
          : reason // ignore: cast_nullable_to_non_nullable
              as PromotionOfferReason?,
    ));
  }

  /// Create a copy of PromotionOffer
  /// with the given fields replaced by the non-null parameter values.
  @override
  @pragma('vm:prefer-inline')
  $PromotionOfferReasonCopyWith<$Res>? get reason {
    if (_self.reason == null) {
      return null;
    }

    return $PromotionOfferReasonCopyWith<$Res>(_self.reason!, (value) {
      return _then(_self.copyWith(reason: value));
    });
  }
}

/// @nodoc
mixin _$PromotionOffers {
  /// Promotions on the whole transaction; empty while the cart is.
  List<PromotionOffer> get transaction;

  /// By line id: the line promotions whose result covers the line's item. A line without any
  /// is left out.
  Map<String, List<PromotionOffer>> get lines;

  /// Every hand-picked promotion, line or transaction, as the Promo Transaksi list shows it.
  /// APPLIED only once it takes something off somewhere; a picked one that lands nowhere is not
  /// in use.
  List<PromotionOffer> get manual;

  /// Create a copy of PromotionOffers
  /// with the given fields replaced by the non-null parameter values.
  @JsonKey(includeFromJson: false, includeToJson: false)
  @pragma('vm:prefer-inline')
  $PromotionOffersCopyWith<PromotionOffers> get copyWith =>
      _$PromotionOffersCopyWithImpl<PromotionOffers>(
          this as PromotionOffers, _$identity);

  /// Serializes this PromotionOffers to a JSON map.
  Map<String, dynamic> toJson();

  @override
  bool operator ==(Object other) {
    final _this = this as PromotionOffers;
    return identical(this, other) ||
        (other.runtimeType == runtimeType &&
            other is PromotionOffers &&
            const DeepCollectionEquality()
                .equals(other.transaction, _this.transaction) &&
            const DeepCollectionEquality().equals(other.lines, _this.lines) &&
            const DeepCollectionEquality().equals(other.manual, _this.manual));
  }

  @JsonKey(includeFromJson: false, includeToJson: false)
  @override
  int get hashCode {
    final _this = this as PromotionOffers;
    return Object.hash(
        runtimeType,
        const DeepCollectionEquality().hash(_this.transaction),
        const DeepCollectionEquality().hash(_this.lines),
        const DeepCollectionEquality().hash(_this.manual));
  }

  @override
  String toString() {
    final _this = this as PromotionOffers;
    return 'PromotionOffers(transaction: ${_this.transaction}, lines: ${_this.lines}, manual: ${_this.manual})';
  }
}

/// @nodoc
abstract mixin class $PromotionOffersCopyWith<$Res> {
  factory $PromotionOffersCopyWith(
          PromotionOffers value, $Res Function(PromotionOffers) _then) =
      _$PromotionOffersCopyWithImpl;
  @useResult
  $Res call(
      {List<PromotionOffer> transaction,
      Map<String, List<PromotionOffer>> lines,
      List<PromotionOffer> manual});
}

/// @nodoc
class _$PromotionOffersCopyWithImpl<$Res>
    implements $PromotionOffersCopyWith<$Res> {
  _$PromotionOffersCopyWithImpl(this._self, this._then);

  final PromotionOffers _self;
  final $Res Function(PromotionOffers) _then;

  /// Create a copy of PromotionOffers
  /// with the given fields replaced by the non-null parameter values.
  @pragma('vm:prefer-inline')
  @override
  $Res call({
    Object? transaction = null,
    Object? lines = null,
    Object? manual = null,
  }) {
    return _then(PromotionOffers(
      transaction: null == transaction
          ? _self.transaction
          : transaction // ignore: cast_nullable_to_non_nullable
              as List<PromotionOffer>,
      lines: null == lines
          ? _self.lines
          : lines // ignore: cast_nullable_to_non_nullable
              as Map<String, List<PromotionOffer>>,
      manual: null == manual
          ? _self.manual
          : manual // ignore: cast_nullable_to_non_nullable
              as List<PromotionOffer>,
    ));
  }
}

/// Adds pattern-matching-related methods to [PromotionOffers].
extension PromotionOffersPatterns on PromotionOffers {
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
    TResult Function(_PromotionOffers value)? $default, {
    required TResult orElse(),
  }) {
    final _that = this;
    switch (_that) {
      case _PromotionOffers() when $default != null:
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
    TResult Function(_PromotionOffers value) $default,
  ) {
    final _that = this;
    switch (_that) {
      case _PromotionOffers():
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
    TResult? Function(_PromotionOffers value)? $default,
  ) {
    final _that = this;
    switch (_that) {
      case _PromotionOffers() when $default != null:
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
            List<PromotionOffer> transaction,
            Map<String, List<PromotionOffer>> lines,
            List<PromotionOffer> manual)?
        $default, {
    required TResult orElse(),
  }) {
    final _that = this;
    switch (_that) {
      case _PromotionOffers() when $default != null:
        return $default(_that.transaction, _that.lines, _that.manual);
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
            List<PromotionOffer> transaction,
            Map<String, List<PromotionOffer>> lines,
            List<PromotionOffer> manual)
        $default,
  ) {
    final _that = this;
    switch (_that) {
      case _PromotionOffers():
        return $default(_that.transaction, _that.lines, _that.manual);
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
            List<PromotionOffer> transaction,
            Map<String, List<PromotionOffer>> lines,
            List<PromotionOffer> manual)?
        $default,
  ) {
    final _that = this;
    switch (_that) {
      case _PromotionOffers() when $default != null:
        return $default(_that.transaction, _that.lines, _that.manual);
      case _:
        return null;
    }
  }
}

/// @nodoc
@JsonSerializable()
class _PromotionOffers implements PromotionOffers {
  const _PromotionOffers(
      {List<PromotionOffer> transaction = const <PromotionOffer>[],
      Map<String, List<PromotionOffer>> lines =
          const <String, List<PromotionOffer>>{},
      List<PromotionOffer> manual = const <PromotionOffer>[]})
      : _transaction = transaction,
        _lines = lines,
        _manual = manual;
  factory _PromotionOffers.fromJson(Map<String, dynamic> json) =>
      _$PromotionOffersFromJson(json);

  /// Promotions on the whole transaction; empty while the cart is.
  final List<PromotionOffer> _transaction;

  /// Promotions on the whole transaction; empty while the cart is.
  @override
  @JsonKey()
  List<PromotionOffer> get transaction {
    if (_transaction is EqualUnmodifiableListView) return _transaction;
    // ignore: implicit_dynamic_type
    return EqualUnmodifiableListView(_transaction);
  }

  /// By line id: the line promotions whose result covers the line's item. A line without any
  /// is left out.
  final Map<String, List<PromotionOffer>> _lines;

  /// By line id: the line promotions whose result covers the line's item. A line without any
  /// is left out.
  @override
  @JsonKey()
  Map<String, List<PromotionOffer>> get lines {
    if (_lines is EqualUnmodifiableMapView) return _lines;
    // ignore: implicit_dynamic_type
    return EqualUnmodifiableMapView(_lines);
  }

  /// Every hand-picked promotion, line or transaction, as the Promo Transaksi list shows it.
  /// APPLIED only once it takes something off somewhere; a picked one that lands nowhere is not
  /// in use.
  final List<PromotionOffer> _manual;

  /// Every hand-picked promotion, line or transaction, as the Promo Transaksi list shows it.
  /// APPLIED only once it takes something off somewhere; a picked one that lands nowhere is not
  /// in use.
  @override
  @JsonKey()
  List<PromotionOffer> get manual {
    if (_manual is EqualUnmodifiableListView) return _manual;
    // ignore: implicit_dynamic_type
    return EqualUnmodifiableListView(_manual);
  }

  /// Create a copy of PromotionOffers
  /// with the given fields replaced by the non-null parameter values.
  @override
  @JsonKey(includeFromJson: false, includeToJson: false)
  @pragma('vm:prefer-inline')
  _$PromotionOffersCopyWith<_PromotionOffers> get copyWith =>
      __$PromotionOffersCopyWithImpl<_PromotionOffers>(this, _$identity);

  @override
  Map<String, dynamic> toJson() {
    return _$PromotionOffersToJson(
      this,
    );
  }

  @override
  bool operator ==(Object other) {
    return identical(this, other) ||
        (other.runtimeType == runtimeType &&
            other is _PromotionOffers &&
            const DeepCollectionEquality()
                .equals(other.transaction, _transaction) &&
            const DeepCollectionEquality().equals(other.lines, _lines) &&
            const DeepCollectionEquality().equals(other.manual, _manual));
  }

  @JsonKey(includeFromJson: false, includeToJson: false)
  @override
  int get hashCode {
    return Object.hash(
        runtimeType,
        const DeepCollectionEquality().hash(_transaction),
        const DeepCollectionEquality().hash(_lines),
        const DeepCollectionEquality().hash(_manual));
  }

  @override
  String toString() {
    return 'PromotionOffers(transaction: $transaction, lines: $lines, manual: $manual)';
  }
}

/// @nodoc
abstract mixin class _$PromotionOffersCopyWith<$Res>
    implements $PromotionOffersCopyWith<$Res> {
  factory _$PromotionOffersCopyWith(
          _PromotionOffers value, $Res Function(_PromotionOffers) _then) =
      __$PromotionOffersCopyWithImpl;
  @override
  @useResult
  $Res call(
      {List<PromotionOffer> transaction,
      Map<String, List<PromotionOffer>> lines,
      List<PromotionOffer> manual});
}

/// @nodoc
class __$PromotionOffersCopyWithImpl<$Res>
    implements _$PromotionOffersCopyWith<$Res> {
  __$PromotionOffersCopyWithImpl(this._self, this._then);

  final _PromotionOffers _self;
  final $Res Function(_PromotionOffers) _then;

  /// Create a copy of PromotionOffers
  /// with the given fields replaced by the non-null parameter values.
  @override
  @pragma('vm:prefer-inline')
  $Res call({
    Object? transaction = null,
    Object? lines = null,
    Object? manual = null,
  }) {
    return _then(_PromotionOffers(
      transaction: null == transaction
          ? _self._transaction
          : transaction // ignore: cast_nullable_to_non_nullable
              as List<PromotionOffer>,
      lines: null == lines
          ? _self._lines
          : lines // ignore: cast_nullable_to_non_nullable
              as Map<String, List<PromotionOffer>>,
      manual: null == manual
          ? _self._manual
          : manual // ignore: cast_nullable_to_non_nullable
              as List<PromotionOffer>,
    ));
  }
}

/// @nodoc
mixin _$DiscountMark {
  @JsonKey(name: 'in_use')
  bool get inUse;
  bool get offer;

  /// Create a copy of DiscountMark
  /// with the given fields replaced by the non-null parameter values.
  @JsonKey(includeFromJson: false, includeToJson: false)
  @pragma('vm:prefer-inline')
  $DiscountMarkCopyWith<DiscountMark> get copyWith =>
      _$DiscountMarkCopyWithImpl<DiscountMark>(
          this as DiscountMark, _$identity);

  /// Serializes this DiscountMark to a JSON map.
  Map<String, dynamic> toJson();

  @override
  bool operator ==(Object other) {
    final _this = this as DiscountMark;
    return identical(this, other) ||
        (other.runtimeType == runtimeType &&
            other is DiscountMark &&
            (identical(other.inUse, _this.inUse) ||
                other.inUse == _this.inUse) &&
            (identical(other.offer, _this.offer) ||
                other.offer == _this.offer));
  }

  @JsonKey(includeFromJson: false, includeToJson: false)
  @override
  int get hashCode {
    final _this = this as DiscountMark;
    return Object.hash(runtimeType, _this.inUse, _this.offer);
  }

  @override
  String toString() {
    final _this = this as DiscountMark;
    return 'DiscountMark(inUse: ${_this.inUse}, offer: ${_this.offer})';
  }
}

/// @nodoc
abstract mixin class $DiscountMarkCopyWith<$Res> {
  factory $DiscountMarkCopyWith(
          DiscountMark value, $Res Function(DiscountMark) _then) =
      _$DiscountMarkCopyWithImpl;
  @useResult
  $Res call({@JsonKey(name: 'in_use') bool inUse, bool offer});
}

/// @nodoc
class _$DiscountMarkCopyWithImpl<$Res> implements $DiscountMarkCopyWith<$Res> {
  _$DiscountMarkCopyWithImpl(this._self, this._then);

  final DiscountMark _self;
  final $Res Function(DiscountMark) _then;

  /// Create a copy of DiscountMark
  /// with the given fields replaced by the non-null parameter values.
  @pragma('vm:prefer-inline')
  @override
  $Res call({
    Object? inUse = null,
    Object? offer = null,
  }) {
    return _then(DiscountMark(
      inUse: null == inUse
          ? _self.inUse
          : inUse // ignore: cast_nullable_to_non_nullable
              as bool,
      offer: null == offer
          ? _self.offer
          : offer // ignore: cast_nullable_to_non_nullable
              as bool,
    ));
  }
}

/// Adds pattern-matching-related methods to [DiscountMark].
extension DiscountMarkPatterns on DiscountMark {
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
    TResult Function(_DiscountMark value)? $default, {
    required TResult orElse(),
  }) {
    final _that = this;
    switch (_that) {
      case _DiscountMark() when $default != null:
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
    TResult Function(_DiscountMark value) $default,
  ) {
    final _that = this;
    switch (_that) {
      case _DiscountMark():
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
    TResult? Function(_DiscountMark value)? $default,
  ) {
    final _that = this;
    switch (_that) {
      case _DiscountMark() when $default != null:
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
    TResult Function(@JsonKey(name: 'in_use') bool inUse, bool offer)?
        $default, {
    required TResult orElse(),
  }) {
    final _that = this;
    switch (_that) {
      case _DiscountMark() when $default != null:
        return $default(_that.inUse, _that.offer);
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
    TResult Function(@JsonKey(name: 'in_use') bool inUse, bool offer) $default,
  ) {
    final _that = this;
    switch (_that) {
      case _DiscountMark():
        return $default(_that.inUse, _that.offer);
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
    TResult? Function(@JsonKey(name: 'in_use') bool inUse, bool offer)?
        $default,
  ) {
    final _that = this;
    switch (_that) {
      case _DiscountMark() when $default != null:
        return $default(_that.inUse, _that.offer);
      case _:
        return null;
    }
  }
}

/// @nodoc
@JsonSerializable()
class _DiscountMark extends DiscountMark {
  const _DiscountMark(
      {@JsonKey(name: 'in_use') required this.inUse, required this.offer})
      : super._();
  factory _DiscountMark.fromJson(Map<String, dynamic> json) =>
      _$DiscountMarkFromJson(json);

  @override
  @JsonKey(name: 'in_use')
  final bool inUse;
  @override
  final bool offer;

  /// Create a copy of DiscountMark
  /// with the given fields replaced by the non-null parameter values.
  @override
  @JsonKey(includeFromJson: false, includeToJson: false)
  @pragma('vm:prefer-inline')
  _$DiscountMarkCopyWith<_DiscountMark> get copyWith =>
      __$DiscountMarkCopyWithImpl<_DiscountMark>(this, _$identity);

  @override
  Map<String, dynamic> toJson() {
    return _$DiscountMarkToJson(
      this,
    );
  }

  @override
  bool operator ==(Object other) {
    return identical(this, other) ||
        (other.runtimeType == runtimeType &&
            other is _DiscountMark &&
            (identical(other.inUse, inUse) || other.inUse == inUse) &&
            (identical(other.offer, offer) || other.offer == offer));
  }

  @JsonKey(includeFromJson: false, includeToJson: false)
  @override
  int get hashCode {
    return Object.hash(runtimeType, inUse, offer);
  }

  @override
  String toString() {
    return 'DiscountMark(inUse: $inUse, offer: $offer)';
  }
}

/// @nodoc
abstract mixin class _$DiscountMarkCopyWith<$Res>
    implements $DiscountMarkCopyWith<$Res> {
  factory _$DiscountMarkCopyWith(
          _DiscountMark value, $Res Function(_DiscountMark) _then) =
      __$DiscountMarkCopyWithImpl;
  @override
  @useResult
  $Res call({@JsonKey(name: 'in_use') bool inUse, bool offer});
}

/// @nodoc
class __$DiscountMarkCopyWithImpl<$Res>
    implements _$DiscountMarkCopyWith<$Res> {
  __$DiscountMarkCopyWithImpl(this._self, this._then);

  final _DiscountMark _self;
  final $Res Function(_DiscountMark) _then;

  /// Create a copy of DiscountMark
  /// with the given fields replaced by the non-null parameter values.
  @override
  @pragma('vm:prefer-inline')
  $Res call({
    Object? inUse = null,
    Object? offer = null,
  }) {
    return _then(_DiscountMark(
      inUse: null == inUse
          ? _self.inUse
          : inUse // ignore: cast_nullable_to_non_nullable
              as bool,
      offer: null == offer
          ? _self.offer
          : offer // ignore: cast_nullable_to_non_nullable
              as bool,
    ));
  }
}

// dart format on
