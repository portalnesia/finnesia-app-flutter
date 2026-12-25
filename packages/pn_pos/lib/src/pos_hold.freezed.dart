// GENERATED CODE - DO NOT MODIFY BY HAND
// coverage:ignore-file
// ignore_for_file: type=lint, type=warning, deprecated_member_use, deprecated_member_use_from_same_package
// ignore_for_file: unused_element, deprecated_member_use, deprecated_member_use_from_same_package, use_function_type_syntax_for_parameters, unnecessary_const, avoid_init_to_null, invalid_override_different_default_values_named, prefer_expression_function_bodies, annotate_overrides, invalid_annotation_target, unnecessary_question_mark

part of 'pos_hold.dart';

// **************************************************************************
// FreezedGenerator
// **************************************************************************

// GENERATED CODE - DO NOT MODIFY BY HAND
// dart format off
T _$identity<T>(T value) => value;

/// @nodoc
mixin _$HeldOrder {
  String get id;
  String get label;
  String get outletId;

  /// The cashier who held the basket. Older baskets can have no owner.
  String? get cashierId;

  /// The bill's salesperson when the basket was held (Komisi Sales). Null on a basket
  /// held before salespeople. [salesName] names them without a second read.
  String? get salesId;
  String? get salesName;
  String? get customerId;

  /// The customer's pricing when the basket was held: their price category, discount category
  /// and default discount formula. A basket resumed offline cannot read the customer again, and
  /// without these it would price as Umum. Null on a basket held before customer pricing.
  String? get customerPriceCategoryId;
  String? get customerDiscountCategoryId;
  String? get customerDiscountFormula;

  /// The name of [customerId] when the basket was held, so its bill names the customer and
  /// the resumed basket shows them without a read (KONTRAK-POS-FLUTTER §12). Null on a basket
  /// held before it was kept, or while the name was not known yet.
  String? get customerName;
  String? get customerMemo;
  String? get tableNumber;
  String? get queueNumber;

  /// The sales channel the cashier picked for the basket. Absent is the outlet's default
  /// channel, which is also how a basket held before channels reads.
  String? get salesChannelId;

  /// The activity item the basket is paid for, and the text the cart shows for it. Null on a
  /// basket without one, or held before activity items.
  String? get activityItemId;
  String? get activityItemLabel;

  /// Visit charges the cashier removed (`pos.visit_charge.update`); the checkout deletes them.
  /// Empty on a basket without any, or held before charges.
  List<String> get removedChargeIds;

  /// Flat bill discount. Baskets held before the percent option only have this field.
  num get headerDiscount;

  /// Percent bill discount; when present it replaces the flat amount.
  num? get headerDiscountPercent;
  List<CartLine> get lines;

  /// What was picked, taken off and logged for promotions. The lines keep their parts apart
  /// (cashier step, starting discount and whether it was changed) next to the promotions
  /// worked out when the basket was held; resuming works the promotions out again for the hour
  /// it is resumed at. Empty on a basket held before promotions.
  CartPromotionHeader get promotionHeader;

  /// ISO-8601, and the sort key. A `String` rather than a `DateTime` because that is what
  /// the source stores and what `localeCompare` orders on — see [listHeldOrders] for why
  /// the comparison is done as text.
  String get heldAt;

  /// Create a copy of HeldOrder
  /// with the given fields replaced by the non-null parameter values.
  @JsonKey(includeFromJson: false, includeToJson: false)
  @pragma('vm:prefer-inline')
  $HeldOrderCopyWith<HeldOrder> get copyWith =>
      _$HeldOrderCopyWithImpl<HeldOrder>(this as HeldOrder, _$identity);

  @override
  bool operator ==(Object other) {
    final _this = this as HeldOrder;
    return identical(this, other) ||
        (other.runtimeType == runtimeType &&
            other is HeldOrder &&
            (identical(other.id, _this.id) || other.id == _this.id) &&
            (identical(other.label, _this.label) ||
                other.label == _this.label) &&
            (identical(other.outletId, _this.outletId) ||
                other.outletId == _this.outletId) &&
            (identical(other.cashierId, _this.cashierId) ||
                other.cashierId == _this.cashierId) &&
            (identical(other.salesId, _this.salesId) ||
                other.salesId == _this.salesId) &&
            (identical(other.salesName, _this.salesName) ||
                other.salesName == _this.salesName) &&
            (identical(other.customerId, _this.customerId) ||
                other.customerId == _this.customerId) &&
            (identical(other.customerPriceCategoryId, _this.customerPriceCategoryId) ||
                other.customerPriceCategoryId ==
                    _this.customerPriceCategoryId) &&
            (identical(other.customerDiscountCategoryId,
                    _this.customerDiscountCategoryId) ||
                other.customerDiscountCategoryId ==
                    _this.customerDiscountCategoryId) &&
            (identical(other.customerDiscountFormula,
                    _this.customerDiscountFormula) ||
                other.customerDiscountFormula ==
                    _this.customerDiscountFormula) &&
            (identical(other.customerName, _this.customerName) ||
                other.customerName == _this.customerName) &&
            (identical(other.customerMemo, _this.customerMemo) ||
                other.customerMemo == _this.customerMemo) &&
            (identical(other.tableNumber, _this.tableNumber) ||
                other.tableNumber == _this.tableNumber) &&
            (identical(other.queueNumber, _this.queueNumber) ||
                other.queueNumber == _this.queueNumber) &&
            (identical(other.salesChannelId, _this.salesChannelId) ||
                other.salesChannelId == _this.salesChannelId) &&
            (identical(other.activityItemId, _this.activityItemId) ||
                other.activityItemId == _this.activityItemId) &&
            (identical(other.activityItemLabel, _this.activityItemLabel) ||
                other.activityItemLabel == _this.activityItemLabel) &&
            const DeepCollectionEquality()
                .equals(other.removedChargeIds, _this.removedChargeIds) &&
            (identical(other.headerDiscount, _this.headerDiscount) ||
                other.headerDiscount == _this.headerDiscount) &&
            (identical(other.headerDiscountPercent, _this.headerDiscountPercent) ||
                other.headerDiscountPercent == _this.headerDiscountPercent) &&
            const DeepCollectionEquality().equals(other.lines, _this.lines) &&
            (identical(other.promotionHeader, _this.promotionHeader) ||
                other.promotionHeader == _this.promotionHeader) &&
            (identical(other.heldAt, _this.heldAt) ||
                other.heldAt == _this.heldAt));
  }

  @override
  int get hashCode {
    final _this = this as HeldOrder;
    return Object.hashAll([
      runtimeType,
      _this.id,
      _this.label,
      _this.outletId,
      _this.cashierId,
      _this.salesId,
      _this.salesName,
      _this.customerId,
      _this.customerPriceCategoryId,
      _this.customerDiscountCategoryId,
      _this.customerDiscountFormula,
      _this.customerName,
      _this.customerMemo,
      _this.tableNumber,
      _this.queueNumber,
      _this.salesChannelId,
      _this.activityItemId,
      _this.activityItemLabel,
      const DeepCollectionEquality().hash(_this.removedChargeIds),
      _this.headerDiscount,
      _this.headerDiscountPercent,
      const DeepCollectionEquality().hash(_this.lines),
      _this.promotionHeader,
      _this.heldAt
    ]);
  }

  @override
  String toString() {
    final _this = this as HeldOrder;
    return 'HeldOrder(id: ${_this.id}, label: ${_this.label}, outletId: ${_this.outletId}, cashierId: ${_this.cashierId}, salesId: ${_this.salesId}, salesName: ${_this.salesName}, customerId: ${_this.customerId}, customerPriceCategoryId: ${_this.customerPriceCategoryId}, customerDiscountCategoryId: ${_this.customerDiscountCategoryId}, customerDiscountFormula: ${_this.customerDiscountFormula}, customerName: ${_this.customerName}, customerMemo: ${_this.customerMemo}, tableNumber: ${_this.tableNumber}, queueNumber: ${_this.queueNumber}, salesChannelId: ${_this.salesChannelId}, activityItemId: ${_this.activityItemId}, activityItemLabel: ${_this.activityItemLabel}, removedChargeIds: ${_this.removedChargeIds}, headerDiscount: ${_this.headerDiscount}, headerDiscountPercent: ${_this.headerDiscountPercent}, lines: ${_this.lines}, promotionHeader: ${_this.promotionHeader}, heldAt: ${_this.heldAt})';
  }
}

/// @nodoc
abstract mixin class $HeldOrderCopyWith<$Res> {
  factory $HeldOrderCopyWith(HeldOrder value, $Res Function(HeldOrder) _then) =
      _$HeldOrderCopyWithImpl;
  @useResult
  $Res call(
      {String id,
      String label,
      String outletId,
      String? cashierId,
      String? salesId,
      String? salesName,
      String? customerId,
      String? customerPriceCategoryId,
      String? customerDiscountCategoryId,
      String? customerDiscountFormula,
      String? customerName,
      String? customerMemo,
      String? tableNumber,
      String? queueNumber,
      String? salesChannelId,
      String? activityItemId,
      String? activityItemLabel,
      List<String> removedChargeIds,
      num headerDiscount,
      num? headerDiscountPercent,
      List<CartLine> lines,
      CartPromotionHeader promotionHeader,
      String heldAt});

  $CartPromotionHeaderCopyWith<$Res> get promotionHeader;
}

/// @nodoc
class _$HeldOrderCopyWithImpl<$Res> implements $HeldOrderCopyWith<$Res> {
  _$HeldOrderCopyWithImpl(this._self, this._then);

  final HeldOrder _self;
  final $Res Function(HeldOrder) _then;

  /// Create a copy of HeldOrder
  /// with the given fields replaced by the non-null parameter values.
  @pragma('vm:prefer-inline')
  @override
  $Res call({
    Object? id = null,
    Object? label = null,
    Object? outletId = null,
    Object? cashierId = freezed,
    Object? salesId = freezed,
    Object? salesName = freezed,
    Object? customerId = freezed,
    Object? customerPriceCategoryId = freezed,
    Object? customerDiscountCategoryId = freezed,
    Object? customerDiscountFormula = freezed,
    Object? customerName = freezed,
    Object? customerMemo = freezed,
    Object? tableNumber = freezed,
    Object? queueNumber = freezed,
    Object? salesChannelId = freezed,
    Object? activityItemId = freezed,
    Object? activityItemLabel = freezed,
    Object? removedChargeIds = null,
    Object? headerDiscount = null,
    Object? headerDiscountPercent = freezed,
    Object? lines = null,
    Object? promotionHeader = null,
    Object? heldAt = null,
  }) {
    return _then(HeldOrder(
      id: null == id
          ? _self.id
          : id // ignore: cast_nullable_to_non_nullable
              as String,
      label: null == label
          ? _self.label
          : label // ignore: cast_nullable_to_non_nullable
              as String,
      outletId: null == outletId
          ? _self.outletId
          : outletId // ignore: cast_nullable_to_non_nullable
              as String,
      cashierId: freezed == cashierId
          ? _self.cashierId
          : cashierId // ignore: cast_nullable_to_non_nullable
              as String?,
      salesId: freezed == salesId
          ? _self.salesId
          : salesId // ignore: cast_nullable_to_non_nullable
              as String?,
      salesName: freezed == salesName
          ? _self.salesName
          : salesName // ignore: cast_nullable_to_non_nullable
              as String?,
      customerId: freezed == customerId
          ? _self.customerId
          : customerId // ignore: cast_nullable_to_non_nullable
              as String?,
      customerPriceCategoryId: freezed == customerPriceCategoryId
          ? _self.customerPriceCategoryId
          : customerPriceCategoryId // ignore: cast_nullable_to_non_nullable
              as String?,
      customerDiscountCategoryId: freezed == customerDiscountCategoryId
          ? _self.customerDiscountCategoryId
          : customerDiscountCategoryId // ignore: cast_nullable_to_non_nullable
              as String?,
      customerDiscountFormula: freezed == customerDiscountFormula
          ? _self.customerDiscountFormula
          : customerDiscountFormula // ignore: cast_nullable_to_non_nullable
              as String?,
      customerName: freezed == customerName
          ? _self.customerName
          : customerName // ignore: cast_nullable_to_non_nullable
              as String?,
      customerMemo: freezed == customerMemo
          ? _self.customerMemo
          : customerMemo // ignore: cast_nullable_to_non_nullable
              as String?,
      tableNumber: freezed == tableNumber
          ? _self.tableNumber
          : tableNumber // ignore: cast_nullable_to_non_nullable
              as String?,
      queueNumber: freezed == queueNumber
          ? _self.queueNumber
          : queueNumber // ignore: cast_nullable_to_non_nullable
              as String?,
      salesChannelId: freezed == salesChannelId
          ? _self.salesChannelId
          : salesChannelId // ignore: cast_nullable_to_non_nullable
              as String?,
      activityItemId: freezed == activityItemId
          ? _self.activityItemId
          : activityItemId // ignore: cast_nullable_to_non_nullable
              as String?,
      activityItemLabel: freezed == activityItemLabel
          ? _self.activityItemLabel
          : activityItemLabel // ignore: cast_nullable_to_non_nullable
              as String?,
      removedChargeIds: null == removedChargeIds
          ? _self.removedChargeIds
          : removedChargeIds // ignore: cast_nullable_to_non_nullable
              as List<String>,
      headerDiscount: null == headerDiscount
          ? _self.headerDiscount
          : headerDiscount // ignore: cast_nullable_to_non_nullable
              as num,
      headerDiscountPercent: freezed == headerDiscountPercent
          ? _self.headerDiscountPercent
          : headerDiscountPercent // ignore: cast_nullable_to_non_nullable
              as num?,
      lines: null == lines
          ? _self.lines
          : lines // ignore: cast_nullable_to_non_nullable
              as List<CartLine>,
      promotionHeader: null == promotionHeader
          ? _self.promotionHeader
          : promotionHeader // ignore: cast_nullable_to_non_nullable
              as CartPromotionHeader,
      heldAt: null == heldAt
          ? _self.heldAt
          : heldAt // ignore: cast_nullable_to_non_nullable
              as String,
    ));
  }

  /// Create a copy of HeldOrder
  /// with the given fields replaced by the non-null parameter values.
  @override
  @pragma('vm:prefer-inline')
  $CartPromotionHeaderCopyWith<$Res> get promotionHeader {
    return $CartPromotionHeaderCopyWith<$Res>(_self.promotionHeader, (value) {
      return _then(_self.copyWith(promotionHeader: value));
    });
  }
}

/// Adds pattern-matching-related methods to [HeldOrder].
extension HeldOrderPatterns on HeldOrder {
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
    TResult Function(_HeldOrder value)? $default, {
    required TResult orElse(),
  }) {
    final _that = this;
    switch (_that) {
      case _HeldOrder() when $default != null:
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
    TResult Function(_HeldOrder value) $default,
  ) {
    final _that = this;
    switch (_that) {
      case _HeldOrder():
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
    TResult? Function(_HeldOrder value)? $default,
  ) {
    final _that = this;
    switch (_that) {
      case _HeldOrder() when $default != null:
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
            String label,
            String outletId,
            String? cashierId,
            String? salesId,
            String? salesName,
            String? customerId,
            String? customerPriceCategoryId,
            String? customerDiscountCategoryId,
            String? customerDiscountFormula,
            String? customerName,
            String? customerMemo,
            String? tableNumber,
            String? queueNumber,
            String? salesChannelId,
            String? activityItemId,
            String? activityItemLabel,
            List<String> removedChargeIds,
            num headerDiscount,
            num? headerDiscountPercent,
            List<CartLine> lines,
            CartPromotionHeader promotionHeader,
            String heldAt)?
        $default, {
    required TResult orElse(),
  }) {
    final _that = this;
    switch (_that) {
      case _HeldOrder() when $default != null:
        return $default(
            _that.id,
            _that.label,
            _that.outletId,
            _that.cashierId,
            _that.salesId,
            _that.salesName,
            _that.customerId,
            _that.customerPriceCategoryId,
            _that.customerDiscountCategoryId,
            _that.customerDiscountFormula,
            _that.customerName,
            _that.customerMemo,
            _that.tableNumber,
            _that.queueNumber,
            _that.salesChannelId,
            _that.activityItemId,
            _that.activityItemLabel,
            _that.removedChargeIds,
            _that.headerDiscount,
            _that.headerDiscountPercent,
            _that.lines,
            _that.promotionHeader,
            _that.heldAt);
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
            String label,
            String outletId,
            String? cashierId,
            String? salesId,
            String? salesName,
            String? customerId,
            String? customerPriceCategoryId,
            String? customerDiscountCategoryId,
            String? customerDiscountFormula,
            String? customerName,
            String? customerMemo,
            String? tableNumber,
            String? queueNumber,
            String? salesChannelId,
            String? activityItemId,
            String? activityItemLabel,
            List<String> removedChargeIds,
            num headerDiscount,
            num? headerDiscountPercent,
            List<CartLine> lines,
            CartPromotionHeader promotionHeader,
            String heldAt)
        $default,
  ) {
    final _that = this;
    switch (_that) {
      case _HeldOrder():
        return $default(
            _that.id,
            _that.label,
            _that.outletId,
            _that.cashierId,
            _that.salesId,
            _that.salesName,
            _that.customerId,
            _that.customerPriceCategoryId,
            _that.customerDiscountCategoryId,
            _that.customerDiscountFormula,
            _that.customerName,
            _that.customerMemo,
            _that.tableNumber,
            _that.queueNumber,
            _that.salesChannelId,
            _that.activityItemId,
            _that.activityItemLabel,
            _that.removedChargeIds,
            _that.headerDiscount,
            _that.headerDiscountPercent,
            _that.lines,
            _that.promotionHeader,
            _that.heldAt);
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
            String label,
            String outletId,
            String? cashierId,
            String? salesId,
            String? salesName,
            String? customerId,
            String? customerPriceCategoryId,
            String? customerDiscountCategoryId,
            String? customerDiscountFormula,
            String? customerName,
            String? customerMemo,
            String? tableNumber,
            String? queueNumber,
            String? salesChannelId,
            String? activityItemId,
            String? activityItemLabel,
            List<String> removedChargeIds,
            num headerDiscount,
            num? headerDiscountPercent,
            List<CartLine> lines,
            CartPromotionHeader promotionHeader,
            String heldAt)?
        $default,
  ) {
    final _that = this;
    switch (_that) {
      case _HeldOrder() when $default != null:
        return $default(
            _that.id,
            _that.label,
            _that.outletId,
            _that.cashierId,
            _that.salesId,
            _that.salesName,
            _that.customerId,
            _that.customerPriceCategoryId,
            _that.customerDiscountCategoryId,
            _that.customerDiscountFormula,
            _that.customerName,
            _that.customerMemo,
            _that.tableNumber,
            _that.queueNumber,
            _that.salesChannelId,
            _that.activityItemId,
            _that.activityItemLabel,
            _that.removedChargeIds,
            _that.headerDiscount,
            _that.headerDiscountPercent,
            _that.lines,
            _that.promotionHeader,
            _that.heldAt);
      case _:
        return null;
    }
  }
}

/// @nodoc

class _HeldOrder implements HeldOrder {
  const _HeldOrder(
      {required this.id,
      required this.label,
      required this.outletId,
      this.cashierId,
      this.salesId,
      this.salesName,
      this.customerId,
      this.customerPriceCategoryId,
      this.customerDiscountCategoryId,
      this.customerDiscountFormula,
      this.customerName,
      this.customerMemo,
      this.tableNumber,
      this.queueNumber,
      this.salesChannelId,
      this.activityItemId,
      this.activityItemLabel,
      List<String> removedChargeIds = const <String>[],
      required this.headerDiscount,
      this.headerDiscountPercent,
      required List<CartLine> lines,
      this.promotionHeader = const CartPromotionHeader(),
      required this.heldAt})
      : _removedChargeIds = removedChargeIds,
        _lines = lines;

  @override
  final String id;
  @override
  final String label;
  @override
  final String outletId;

  /// The cashier who held the basket. Older baskets can have no owner.
  @override
  final String? cashierId;

  /// The bill's salesperson when the basket was held (Komisi Sales). Null on a basket
  /// held before salespeople. [salesName] names them without a second read.
  @override
  final String? salesId;
  @override
  final String? salesName;
  @override
  final String? customerId;

  /// The customer's pricing when the basket was held: their price category, discount category
  /// and default discount formula. A basket resumed offline cannot read the customer again, and
  /// without these it would price as Umum. Null on a basket held before customer pricing.
  @override
  final String? customerPriceCategoryId;
  @override
  final String? customerDiscountCategoryId;
  @override
  final String? customerDiscountFormula;

  /// The name of [customerId] when the basket was held, so its bill names the customer and
  /// the resumed basket shows them without a read (KONTRAK-POS-FLUTTER §12). Null on a basket
  /// held before it was kept, or while the name was not known yet.
  @override
  final String? customerName;
  @override
  final String? customerMemo;
  @override
  final String? tableNumber;
  @override
  final String? queueNumber;

  /// The sales channel the cashier picked for the basket. Absent is the outlet's default
  /// channel, which is also how a basket held before channels reads.
  @override
  final String? salesChannelId;

  /// The activity item the basket is paid for, and the text the cart shows for it. Null on a
  /// basket without one, or held before activity items.
  @override
  final String? activityItemId;
  @override
  final String? activityItemLabel;

  /// Visit charges the cashier removed (`pos.visit_charge.update`); the checkout deletes them.
  /// Empty on a basket without any, or held before charges.
  final List<String> _removedChargeIds;

  /// Visit charges the cashier removed (`pos.visit_charge.update`); the checkout deletes them.
  /// Empty on a basket without any, or held before charges.
  @override
  @JsonKey()
  List<String> get removedChargeIds {
    if (_removedChargeIds is EqualUnmodifiableListView)
      return _removedChargeIds;
    // ignore: implicit_dynamic_type
    return EqualUnmodifiableListView(_removedChargeIds);
  }

  /// Flat bill discount. Baskets held before the percent option only have this field.
  @override
  final num headerDiscount;

  /// Percent bill discount; when present it replaces the flat amount.
  @override
  final num? headerDiscountPercent;
  final List<CartLine> _lines;
  @override
  List<CartLine> get lines {
    if (_lines is EqualUnmodifiableListView) return _lines;
    // ignore: implicit_dynamic_type
    return EqualUnmodifiableListView(_lines);
  }

  /// What was picked, taken off and logged for promotions. The lines keep their parts apart
  /// (cashier step, starting discount and whether it was changed) next to the promotions
  /// worked out when the basket was held; resuming works the promotions out again for the hour
  /// it is resumed at. Empty on a basket held before promotions.
  @override
  @JsonKey()
  final CartPromotionHeader promotionHeader;

  /// ISO-8601, and the sort key. A `String` rather than a `DateTime` because that is what
  /// the source stores and what `localeCompare` orders on — see [listHeldOrders] for why
  /// the comparison is done as text.
  @override
  final String heldAt;

  /// Create a copy of HeldOrder
  /// with the given fields replaced by the non-null parameter values.
  @override
  @JsonKey(includeFromJson: false, includeToJson: false)
  @pragma('vm:prefer-inline')
  _$HeldOrderCopyWith<_HeldOrder> get copyWith =>
      __$HeldOrderCopyWithImpl<_HeldOrder>(this, _$identity);

  @override
  bool operator ==(Object other) {
    return identical(this, other) ||
        (other.runtimeType == runtimeType &&
            other is _HeldOrder &&
            (identical(other.id, id) || other.id == id) &&
            (identical(other.label, label) || other.label == label) &&
            (identical(other.outletId, outletId) ||
                other.outletId == outletId) &&
            (identical(other.cashierId, cashierId) ||
                other.cashierId == cashierId) &&
            (identical(other.salesId, salesId) || other.salesId == salesId) &&
            (identical(other.salesName, salesName) ||
                other.salesName == salesName) &&
            (identical(other.customerId, customerId) ||
                other.customerId == customerId) &&
            (identical(
                    other.customerPriceCategoryId, customerPriceCategoryId) ||
                other.customerPriceCategoryId == customerPriceCategoryId) &&
            (identical(other.customerDiscountCategoryId,
                    customerDiscountCategoryId) ||
                other.customerDiscountCategoryId ==
                    customerDiscountCategoryId) &&
            (identical(
                    other.customerDiscountFormula, customerDiscountFormula) ||
                other.customerDiscountFormula == customerDiscountFormula) &&
            (identical(other.customerName, customerName) ||
                other.customerName == customerName) &&
            (identical(other.customerMemo, customerMemo) ||
                other.customerMemo == customerMemo) &&
            (identical(other.tableNumber, tableNumber) ||
                other.tableNumber == tableNumber) &&
            (identical(other.queueNumber, queueNumber) ||
                other.queueNumber == queueNumber) &&
            (identical(other.salesChannelId, salesChannelId) ||
                other.salesChannelId == salesChannelId) &&
            (identical(other.activityItemId, activityItemId) ||
                other.activityItemId == activityItemId) &&
            (identical(other.activityItemLabel, activityItemLabel) ||
                other.activityItemLabel == activityItemLabel) &&
            const DeepCollectionEquality()
                .equals(other.removedChargeIds, _removedChargeIds) &&
            (identical(other.headerDiscount, headerDiscount) ||
                other.headerDiscount == headerDiscount) &&
            (identical(other.headerDiscountPercent, headerDiscountPercent) ||
                other.headerDiscountPercent == headerDiscountPercent) &&
            const DeepCollectionEquality().equals(other.lines, _lines) &&
            (identical(other.promotionHeader, promotionHeader) ||
                other.promotionHeader == promotionHeader) &&
            (identical(other.heldAt, heldAt) || other.heldAt == heldAt));
  }

  @override
  int get hashCode {
    return Object.hashAll([
      runtimeType,
      id,
      label,
      outletId,
      cashierId,
      salesId,
      salesName,
      customerId,
      customerPriceCategoryId,
      customerDiscountCategoryId,
      customerDiscountFormula,
      customerName,
      customerMemo,
      tableNumber,
      queueNumber,
      salesChannelId,
      activityItemId,
      activityItemLabel,
      const DeepCollectionEquality().hash(_removedChargeIds),
      headerDiscount,
      headerDiscountPercent,
      const DeepCollectionEquality().hash(_lines),
      promotionHeader,
      heldAt
    ]);
  }

  @override
  String toString() {
    return 'HeldOrder(id: $id, label: $label, outletId: $outletId, cashierId: $cashierId, salesId: $salesId, salesName: $salesName, customerId: $customerId, customerPriceCategoryId: $customerPriceCategoryId, customerDiscountCategoryId: $customerDiscountCategoryId, customerDiscountFormula: $customerDiscountFormula, customerName: $customerName, customerMemo: $customerMemo, tableNumber: $tableNumber, queueNumber: $queueNumber, salesChannelId: $salesChannelId, activityItemId: $activityItemId, activityItemLabel: $activityItemLabel, removedChargeIds: $removedChargeIds, headerDiscount: $headerDiscount, headerDiscountPercent: $headerDiscountPercent, lines: $lines, promotionHeader: $promotionHeader, heldAt: $heldAt)';
  }
}

/// @nodoc
abstract mixin class _$HeldOrderCopyWith<$Res>
    implements $HeldOrderCopyWith<$Res> {
  factory _$HeldOrderCopyWith(
          _HeldOrder value, $Res Function(_HeldOrder) _then) =
      __$HeldOrderCopyWithImpl;
  @override
  @useResult
  $Res call(
      {String id,
      String label,
      String outletId,
      String? cashierId,
      String? salesId,
      String? salesName,
      String? customerId,
      String? customerPriceCategoryId,
      String? customerDiscountCategoryId,
      String? customerDiscountFormula,
      String? customerName,
      String? customerMemo,
      String? tableNumber,
      String? queueNumber,
      String? salesChannelId,
      String? activityItemId,
      String? activityItemLabel,
      List<String> removedChargeIds,
      num headerDiscount,
      num? headerDiscountPercent,
      List<CartLine> lines,
      CartPromotionHeader promotionHeader,
      String heldAt});

  @override
  $CartPromotionHeaderCopyWith<$Res> get promotionHeader;
}

/// @nodoc
class __$HeldOrderCopyWithImpl<$Res> implements _$HeldOrderCopyWith<$Res> {
  __$HeldOrderCopyWithImpl(this._self, this._then);

  final _HeldOrder _self;
  final $Res Function(_HeldOrder) _then;

  /// Create a copy of HeldOrder
  /// with the given fields replaced by the non-null parameter values.
  @override
  @pragma('vm:prefer-inline')
  $Res call({
    Object? id = null,
    Object? label = null,
    Object? outletId = null,
    Object? cashierId = freezed,
    Object? salesId = freezed,
    Object? salesName = freezed,
    Object? customerId = freezed,
    Object? customerPriceCategoryId = freezed,
    Object? customerDiscountCategoryId = freezed,
    Object? customerDiscountFormula = freezed,
    Object? customerName = freezed,
    Object? customerMemo = freezed,
    Object? tableNumber = freezed,
    Object? queueNumber = freezed,
    Object? salesChannelId = freezed,
    Object? activityItemId = freezed,
    Object? activityItemLabel = freezed,
    Object? removedChargeIds = null,
    Object? headerDiscount = null,
    Object? headerDiscountPercent = freezed,
    Object? lines = null,
    Object? promotionHeader = null,
    Object? heldAt = null,
  }) {
    return _then(_HeldOrder(
      id: null == id
          ? _self.id
          : id // ignore: cast_nullable_to_non_nullable
              as String,
      label: null == label
          ? _self.label
          : label // ignore: cast_nullable_to_non_nullable
              as String,
      outletId: null == outletId
          ? _self.outletId
          : outletId // ignore: cast_nullable_to_non_nullable
              as String,
      cashierId: freezed == cashierId
          ? _self.cashierId
          : cashierId // ignore: cast_nullable_to_non_nullable
              as String?,
      salesId: freezed == salesId
          ? _self.salesId
          : salesId // ignore: cast_nullable_to_non_nullable
              as String?,
      salesName: freezed == salesName
          ? _self.salesName
          : salesName // ignore: cast_nullable_to_non_nullable
              as String?,
      customerId: freezed == customerId
          ? _self.customerId
          : customerId // ignore: cast_nullable_to_non_nullable
              as String?,
      customerPriceCategoryId: freezed == customerPriceCategoryId
          ? _self.customerPriceCategoryId
          : customerPriceCategoryId // ignore: cast_nullable_to_non_nullable
              as String?,
      customerDiscountCategoryId: freezed == customerDiscountCategoryId
          ? _self.customerDiscountCategoryId
          : customerDiscountCategoryId // ignore: cast_nullable_to_non_nullable
              as String?,
      customerDiscountFormula: freezed == customerDiscountFormula
          ? _self.customerDiscountFormula
          : customerDiscountFormula // ignore: cast_nullable_to_non_nullable
              as String?,
      customerName: freezed == customerName
          ? _self.customerName
          : customerName // ignore: cast_nullable_to_non_nullable
              as String?,
      customerMemo: freezed == customerMemo
          ? _self.customerMemo
          : customerMemo // ignore: cast_nullable_to_non_nullable
              as String?,
      tableNumber: freezed == tableNumber
          ? _self.tableNumber
          : tableNumber // ignore: cast_nullable_to_non_nullable
              as String?,
      queueNumber: freezed == queueNumber
          ? _self.queueNumber
          : queueNumber // ignore: cast_nullable_to_non_nullable
              as String?,
      salesChannelId: freezed == salesChannelId
          ? _self.salesChannelId
          : salesChannelId // ignore: cast_nullable_to_non_nullable
              as String?,
      activityItemId: freezed == activityItemId
          ? _self.activityItemId
          : activityItemId // ignore: cast_nullable_to_non_nullable
              as String?,
      activityItemLabel: freezed == activityItemLabel
          ? _self.activityItemLabel
          : activityItemLabel // ignore: cast_nullable_to_non_nullable
              as String?,
      removedChargeIds: null == removedChargeIds
          ? _self._removedChargeIds
          : removedChargeIds // ignore: cast_nullable_to_non_nullable
              as List<String>,
      headerDiscount: null == headerDiscount
          ? _self.headerDiscount
          : headerDiscount // ignore: cast_nullable_to_non_nullable
              as num,
      headerDiscountPercent: freezed == headerDiscountPercent
          ? _self.headerDiscountPercent
          : headerDiscountPercent // ignore: cast_nullable_to_non_nullable
              as num?,
      lines: null == lines
          ? _self._lines
          : lines // ignore: cast_nullable_to_non_nullable
              as List<CartLine>,
      promotionHeader: null == promotionHeader
          ? _self.promotionHeader
          : promotionHeader // ignore: cast_nullable_to_non_nullable
              as CartPromotionHeader,
      heldAt: null == heldAt
          ? _self.heldAt
          : heldAt // ignore: cast_nullable_to_non_nullable
              as String,
    ));
  }

  /// Create a copy of HeldOrder
  /// with the given fields replaced by the non-null parameter values.
  @override
  @pragma('vm:prefer-inline')
  $CartPromotionHeaderCopyWith<$Res> get promotionHeader {
    return $CartPromotionHeaderCopyWith<$Res>(_self.promotionHeader, (value) {
      return _then(_self.copyWith(promotionHeader: value));
    });
  }
}

/// @nodoc
mixin _$HeldOrderDraft {
  String get label;
  String get outletId;

  /// The cashier who held the basket, if the session identifies one.
  String? get cashierId;

  /// The bill's salesperson; see [HeldOrder.salesId].
  String? get salesId;
  String? get salesName;
  String? get customerId;

  /// The customer's pricing when the basket was held: their price category, discount category
  /// and default discount formula. A basket resumed offline cannot read the customer again, and
  /// without these it would price as Umum. Null on a basket held before customer pricing.
  String? get customerPriceCategoryId;
  String? get customerDiscountCategoryId;
  String? get customerDiscountFormula;

  /// The name of [customerId]; see [HeldOrder.customerName].
  String? get customerName;
  String? get customerMemo;
  String? get tableNumber;
  String? get queueNumber;

  /// The picked sales channel; see [HeldOrder.salesChannelId].
  String? get salesChannelId;

  /// The activity item the basket is paid for, and the text the cart shows for it. Null on a
  /// basket without one, or held before activity items.
  String? get activityItemId;
  String? get activityItemLabel;

  /// Visit charges the cashier removed (`pos.visit_charge.update`); the checkout deletes them.
  /// Empty on a basket without any, or held before charges.
  List<String> get removedChargeIds;

  /// Flat bill discount. Baskets held before the percent option only have this field.
  num get headerDiscount;

  /// Percent bill discount; when present it replaces the flat amount.
  num? get headerDiscountPercent;
  List<CartLine> get lines;

  /// What was picked, taken off and logged for promotions. The lines keep their parts apart
  /// (cashier step, starting discount and whether it was changed) next to the promotions
  /// worked out when the basket was held; resuming works the promotions out again for the hour
  /// it is resumed at. Empty on a basket held before promotions.
  CartPromotionHeader get promotionHeader;

  /// Create a copy of HeldOrderDraft
  /// with the given fields replaced by the non-null parameter values.
  @JsonKey(includeFromJson: false, includeToJson: false)
  @pragma('vm:prefer-inline')
  $HeldOrderDraftCopyWith<HeldOrderDraft> get copyWith =>
      _$HeldOrderDraftCopyWithImpl<HeldOrderDraft>(
          this as HeldOrderDraft, _$identity);

  @override
  bool operator ==(Object other) {
    final _this = this as HeldOrderDraft;
    return identical(this, other) ||
        (other.runtimeType == runtimeType &&
            other is HeldOrderDraft &&
            (identical(other.label, _this.label) ||
                other.label == _this.label) &&
            (identical(other.outletId, _this.outletId) ||
                other.outletId == _this.outletId) &&
            (identical(other.cashierId, _this.cashierId) ||
                other.cashierId == _this.cashierId) &&
            (identical(other.salesId, _this.salesId) ||
                other.salesId == _this.salesId) &&
            (identical(other.salesName, _this.salesName) ||
                other.salesName == _this.salesName) &&
            (identical(other.customerId, _this.customerId) ||
                other.customerId == _this.customerId) &&
            (identical(other.customerPriceCategoryId, _this.customerPriceCategoryId) ||
                other.customerPriceCategoryId ==
                    _this.customerPriceCategoryId) &&
            (identical(other.customerDiscountCategoryId,
                    _this.customerDiscountCategoryId) ||
                other.customerDiscountCategoryId ==
                    _this.customerDiscountCategoryId) &&
            (identical(other.customerDiscountFormula,
                    _this.customerDiscountFormula) ||
                other.customerDiscountFormula ==
                    _this.customerDiscountFormula) &&
            (identical(other.customerName, _this.customerName) ||
                other.customerName == _this.customerName) &&
            (identical(other.customerMemo, _this.customerMemo) ||
                other.customerMemo == _this.customerMemo) &&
            (identical(other.tableNumber, _this.tableNumber) ||
                other.tableNumber == _this.tableNumber) &&
            (identical(other.queueNumber, _this.queueNumber) ||
                other.queueNumber == _this.queueNumber) &&
            (identical(other.salesChannelId, _this.salesChannelId) ||
                other.salesChannelId == _this.salesChannelId) &&
            (identical(other.activityItemId, _this.activityItemId) ||
                other.activityItemId == _this.activityItemId) &&
            (identical(other.activityItemLabel, _this.activityItemLabel) ||
                other.activityItemLabel == _this.activityItemLabel) &&
            const DeepCollectionEquality()
                .equals(other.removedChargeIds, _this.removedChargeIds) &&
            (identical(other.headerDiscount, _this.headerDiscount) ||
                other.headerDiscount == _this.headerDiscount) &&
            (identical(
                    other.headerDiscountPercent, _this.headerDiscountPercent) ||
                other.headerDiscountPercent == _this.headerDiscountPercent) &&
            const DeepCollectionEquality().equals(other.lines, _this.lines) &&
            (identical(other.promotionHeader, _this.promotionHeader) ||
                other.promotionHeader == _this.promotionHeader));
  }

  @override
  int get hashCode {
    final _this = this as HeldOrderDraft;
    return Object.hashAll([
      runtimeType,
      _this.label,
      _this.outletId,
      _this.cashierId,
      _this.salesId,
      _this.salesName,
      _this.customerId,
      _this.customerPriceCategoryId,
      _this.customerDiscountCategoryId,
      _this.customerDiscountFormula,
      _this.customerName,
      _this.customerMemo,
      _this.tableNumber,
      _this.queueNumber,
      _this.salesChannelId,
      _this.activityItemId,
      _this.activityItemLabel,
      const DeepCollectionEquality().hash(_this.removedChargeIds),
      _this.headerDiscount,
      _this.headerDiscountPercent,
      const DeepCollectionEquality().hash(_this.lines),
      _this.promotionHeader
    ]);
  }

  @override
  String toString() {
    final _this = this as HeldOrderDraft;
    return 'HeldOrderDraft(label: ${_this.label}, outletId: ${_this.outletId}, cashierId: ${_this.cashierId}, salesId: ${_this.salesId}, salesName: ${_this.salesName}, customerId: ${_this.customerId}, customerPriceCategoryId: ${_this.customerPriceCategoryId}, customerDiscountCategoryId: ${_this.customerDiscountCategoryId}, customerDiscountFormula: ${_this.customerDiscountFormula}, customerName: ${_this.customerName}, customerMemo: ${_this.customerMemo}, tableNumber: ${_this.tableNumber}, queueNumber: ${_this.queueNumber}, salesChannelId: ${_this.salesChannelId}, activityItemId: ${_this.activityItemId}, activityItemLabel: ${_this.activityItemLabel}, removedChargeIds: ${_this.removedChargeIds}, headerDiscount: ${_this.headerDiscount}, headerDiscountPercent: ${_this.headerDiscountPercent}, lines: ${_this.lines}, promotionHeader: ${_this.promotionHeader})';
  }
}

/// @nodoc
abstract mixin class $HeldOrderDraftCopyWith<$Res> {
  factory $HeldOrderDraftCopyWith(
          HeldOrderDraft value, $Res Function(HeldOrderDraft) _then) =
      _$HeldOrderDraftCopyWithImpl;
  @useResult
  $Res call(
      {String label,
      String outletId,
      String? cashierId,
      String? salesId,
      String? salesName,
      String? customerId,
      String? customerPriceCategoryId,
      String? customerDiscountCategoryId,
      String? customerDiscountFormula,
      String? customerName,
      String? customerMemo,
      String? tableNumber,
      String? queueNumber,
      String? salesChannelId,
      String? activityItemId,
      String? activityItemLabel,
      List<String> removedChargeIds,
      num headerDiscount,
      num? headerDiscountPercent,
      List<CartLine> lines,
      CartPromotionHeader promotionHeader});

  $CartPromotionHeaderCopyWith<$Res> get promotionHeader;
}

/// @nodoc
class _$HeldOrderDraftCopyWithImpl<$Res>
    implements $HeldOrderDraftCopyWith<$Res> {
  _$HeldOrderDraftCopyWithImpl(this._self, this._then);

  final HeldOrderDraft _self;
  final $Res Function(HeldOrderDraft) _then;

  /// Create a copy of HeldOrderDraft
  /// with the given fields replaced by the non-null parameter values.
  @pragma('vm:prefer-inline')
  @override
  $Res call({
    Object? label = null,
    Object? outletId = null,
    Object? cashierId = freezed,
    Object? salesId = freezed,
    Object? salesName = freezed,
    Object? customerId = freezed,
    Object? customerPriceCategoryId = freezed,
    Object? customerDiscountCategoryId = freezed,
    Object? customerDiscountFormula = freezed,
    Object? customerName = freezed,
    Object? customerMemo = freezed,
    Object? tableNumber = freezed,
    Object? queueNumber = freezed,
    Object? salesChannelId = freezed,
    Object? activityItemId = freezed,
    Object? activityItemLabel = freezed,
    Object? removedChargeIds = null,
    Object? headerDiscount = null,
    Object? headerDiscountPercent = freezed,
    Object? lines = null,
    Object? promotionHeader = null,
  }) {
    return _then(HeldOrderDraft(
      label: null == label
          ? _self.label
          : label // ignore: cast_nullable_to_non_nullable
              as String,
      outletId: null == outletId
          ? _self.outletId
          : outletId // ignore: cast_nullable_to_non_nullable
              as String,
      cashierId: freezed == cashierId
          ? _self.cashierId
          : cashierId // ignore: cast_nullable_to_non_nullable
              as String?,
      salesId: freezed == salesId
          ? _self.salesId
          : salesId // ignore: cast_nullable_to_non_nullable
              as String?,
      salesName: freezed == salesName
          ? _self.salesName
          : salesName // ignore: cast_nullable_to_non_nullable
              as String?,
      customerId: freezed == customerId
          ? _self.customerId
          : customerId // ignore: cast_nullable_to_non_nullable
              as String?,
      customerPriceCategoryId: freezed == customerPriceCategoryId
          ? _self.customerPriceCategoryId
          : customerPriceCategoryId // ignore: cast_nullable_to_non_nullable
              as String?,
      customerDiscountCategoryId: freezed == customerDiscountCategoryId
          ? _self.customerDiscountCategoryId
          : customerDiscountCategoryId // ignore: cast_nullable_to_non_nullable
              as String?,
      customerDiscountFormula: freezed == customerDiscountFormula
          ? _self.customerDiscountFormula
          : customerDiscountFormula // ignore: cast_nullable_to_non_nullable
              as String?,
      customerName: freezed == customerName
          ? _self.customerName
          : customerName // ignore: cast_nullable_to_non_nullable
              as String?,
      customerMemo: freezed == customerMemo
          ? _self.customerMemo
          : customerMemo // ignore: cast_nullable_to_non_nullable
              as String?,
      tableNumber: freezed == tableNumber
          ? _self.tableNumber
          : tableNumber // ignore: cast_nullable_to_non_nullable
              as String?,
      queueNumber: freezed == queueNumber
          ? _self.queueNumber
          : queueNumber // ignore: cast_nullable_to_non_nullable
              as String?,
      salesChannelId: freezed == salesChannelId
          ? _self.salesChannelId
          : salesChannelId // ignore: cast_nullable_to_non_nullable
              as String?,
      activityItemId: freezed == activityItemId
          ? _self.activityItemId
          : activityItemId // ignore: cast_nullable_to_non_nullable
              as String?,
      activityItemLabel: freezed == activityItemLabel
          ? _self.activityItemLabel
          : activityItemLabel // ignore: cast_nullable_to_non_nullable
              as String?,
      removedChargeIds: null == removedChargeIds
          ? _self.removedChargeIds
          : removedChargeIds // ignore: cast_nullable_to_non_nullable
              as List<String>,
      headerDiscount: null == headerDiscount
          ? _self.headerDiscount
          : headerDiscount // ignore: cast_nullable_to_non_nullable
              as num,
      headerDiscountPercent: freezed == headerDiscountPercent
          ? _self.headerDiscountPercent
          : headerDiscountPercent // ignore: cast_nullable_to_non_nullable
              as num?,
      lines: null == lines
          ? _self.lines
          : lines // ignore: cast_nullable_to_non_nullable
              as List<CartLine>,
      promotionHeader: null == promotionHeader
          ? _self.promotionHeader
          : promotionHeader // ignore: cast_nullable_to_non_nullable
              as CartPromotionHeader,
    ));
  }

  /// Create a copy of HeldOrderDraft
  /// with the given fields replaced by the non-null parameter values.
  @override
  @pragma('vm:prefer-inline')
  $CartPromotionHeaderCopyWith<$Res> get promotionHeader {
    return $CartPromotionHeaderCopyWith<$Res>(_self.promotionHeader, (value) {
      return _then(_self.copyWith(promotionHeader: value));
    });
  }
}

/// Adds pattern-matching-related methods to [HeldOrderDraft].
extension HeldOrderDraftPatterns on HeldOrderDraft {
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
    TResult Function(_HeldOrderDraft value)? $default, {
    required TResult orElse(),
  }) {
    final _that = this;
    switch (_that) {
      case _HeldOrderDraft() when $default != null:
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
    TResult Function(_HeldOrderDraft value) $default,
  ) {
    final _that = this;
    switch (_that) {
      case _HeldOrderDraft():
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
    TResult? Function(_HeldOrderDraft value)? $default,
  ) {
    final _that = this;
    switch (_that) {
      case _HeldOrderDraft() when $default != null:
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
            String label,
            String outletId,
            String? cashierId,
            String? salesId,
            String? salesName,
            String? customerId,
            String? customerPriceCategoryId,
            String? customerDiscountCategoryId,
            String? customerDiscountFormula,
            String? customerName,
            String? customerMemo,
            String? tableNumber,
            String? queueNumber,
            String? salesChannelId,
            String? activityItemId,
            String? activityItemLabel,
            List<String> removedChargeIds,
            num headerDiscount,
            num? headerDiscountPercent,
            List<CartLine> lines,
            CartPromotionHeader promotionHeader)?
        $default, {
    required TResult orElse(),
  }) {
    final _that = this;
    switch (_that) {
      case _HeldOrderDraft() when $default != null:
        return $default(
            _that.label,
            _that.outletId,
            _that.cashierId,
            _that.salesId,
            _that.salesName,
            _that.customerId,
            _that.customerPriceCategoryId,
            _that.customerDiscountCategoryId,
            _that.customerDiscountFormula,
            _that.customerName,
            _that.customerMemo,
            _that.tableNumber,
            _that.queueNumber,
            _that.salesChannelId,
            _that.activityItemId,
            _that.activityItemLabel,
            _that.removedChargeIds,
            _that.headerDiscount,
            _that.headerDiscountPercent,
            _that.lines,
            _that.promotionHeader);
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
            String label,
            String outletId,
            String? cashierId,
            String? salesId,
            String? salesName,
            String? customerId,
            String? customerPriceCategoryId,
            String? customerDiscountCategoryId,
            String? customerDiscountFormula,
            String? customerName,
            String? customerMemo,
            String? tableNumber,
            String? queueNumber,
            String? salesChannelId,
            String? activityItemId,
            String? activityItemLabel,
            List<String> removedChargeIds,
            num headerDiscount,
            num? headerDiscountPercent,
            List<CartLine> lines,
            CartPromotionHeader promotionHeader)
        $default,
  ) {
    final _that = this;
    switch (_that) {
      case _HeldOrderDraft():
        return $default(
            _that.label,
            _that.outletId,
            _that.cashierId,
            _that.salesId,
            _that.salesName,
            _that.customerId,
            _that.customerPriceCategoryId,
            _that.customerDiscountCategoryId,
            _that.customerDiscountFormula,
            _that.customerName,
            _that.customerMemo,
            _that.tableNumber,
            _that.queueNumber,
            _that.salesChannelId,
            _that.activityItemId,
            _that.activityItemLabel,
            _that.removedChargeIds,
            _that.headerDiscount,
            _that.headerDiscountPercent,
            _that.lines,
            _that.promotionHeader);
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
            String label,
            String outletId,
            String? cashierId,
            String? salesId,
            String? salesName,
            String? customerId,
            String? customerPriceCategoryId,
            String? customerDiscountCategoryId,
            String? customerDiscountFormula,
            String? customerName,
            String? customerMemo,
            String? tableNumber,
            String? queueNumber,
            String? salesChannelId,
            String? activityItemId,
            String? activityItemLabel,
            List<String> removedChargeIds,
            num headerDiscount,
            num? headerDiscountPercent,
            List<CartLine> lines,
            CartPromotionHeader promotionHeader)?
        $default,
  ) {
    final _that = this;
    switch (_that) {
      case _HeldOrderDraft() when $default != null:
        return $default(
            _that.label,
            _that.outletId,
            _that.cashierId,
            _that.salesId,
            _that.salesName,
            _that.customerId,
            _that.customerPriceCategoryId,
            _that.customerDiscountCategoryId,
            _that.customerDiscountFormula,
            _that.customerName,
            _that.customerMemo,
            _that.tableNumber,
            _that.queueNumber,
            _that.salesChannelId,
            _that.activityItemId,
            _that.activityItemLabel,
            _that.removedChargeIds,
            _that.headerDiscount,
            _that.headerDiscountPercent,
            _that.lines,
            _that.promotionHeader);
      case _:
        return null;
    }
  }
}

/// @nodoc

class _HeldOrderDraft implements HeldOrderDraft {
  const _HeldOrderDraft(
      {required this.label,
      required this.outletId,
      this.cashierId,
      this.salesId,
      this.salesName,
      this.customerId,
      this.customerPriceCategoryId,
      this.customerDiscountCategoryId,
      this.customerDiscountFormula,
      this.customerName,
      this.customerMemo,
      this.tableNumber,
      this.queueNumber,
      this.salesChannelId,
      this.activityItemId,
      this.activityItemLabel,
      List<String> removedChargeIds = const <String>[],
      required this.headerDiscount,
      this.headerDiscountPercent,
      required List<CartLine> lines,
      this.promotionHeader = const CartPromotionHeader()})
      : _removedChargeIds = removedChargeIds,
        _lines = lines;

  @override
  final String label;
  @override
  final String outletId;

  /// The cashier who held the basket, if the session identifies one.
  @override
  final String? cashierId;

  /// The bill's salesperson; see [HeldOrder.salesId].
  @override
  final String? salesId;
  @override
  final String? salesName;
  @override
  final String? customerId;

  /// The customer's pricing when the basket was held: their price category, discount category
  /// and default discount formula. A basket resumed offline cannot read the customer again, and
  /// without these it would price as Umum. Null on a basket held before customer pricing.
  @override
  final String? customerPriceCategoryId;
  @override
  final String? customerDiscountCategoryId;
  @override
  final String? customerDiscountFormula;

  /// The name of [customerId]; see [HeldOrder.customerName].
  @override
  final String? customerName;
  @override
  final String? customerMemo;
  @override
  final String? tableNumber;
  @override
  final String? queueNumber;

  /// The picked sales channel; see [HeldOrder.salesChannelId].
  @override
  final String? salesChannelId;

  /// The activity item the basket is paid for, and the text the cart shows for it. Null on a
  /// basket without one, or held before activity items.
  @override
  final String? activityItemId;
  @override
  final String? activityItemLabel;

  /// Visit charges the cashier removed (`pos.visit_charge.update`); the checkout deletes them.
  /// Empty on a basket without any, or held before charges.
  final List<String> _removedChargeIds;

  /// Visit charges the cashier removed (`pos.visit_charge.update`); the checkout deletes them.
  /// Empty on a basket without any, or held before charges.
  @override
  @JsonKey()
  List<String> get removedChargeIds {
    if (_removedChargeIds is EqualUnmodifiableListView)
      return _removedChargeIds;
    // ignore: implicit_dynamic_type
    return EqualUnmodifiableListView(_removedChargeIds);
  }

  /// Flat bill discount. Baskets held before the percent option only have this field.
  @override
  final num headerDiscount;

  /// Percent bill discount; when present it replaces the flat amount.
  @override
  final num? headerDiscountPercent;
  final List<CartLine> _lines;
  @override
  List<CartLine> get lines {
    if (_lines is EqualUnmodifiableListView) return _lines;
    // ignore: implicit_dynamic_type
    return EqualUnmodifiableListView(_lines);
  }

  /// What was picked, taken off and logged for promotions. The lines keep their parts apart
  /// (cashier step, starting discount and whether it was changed) next to the promotions
  /// worked out when the basket was held; resuming works the promotions out again for the hour
  /// it is resumed at. Empty on a basket held before promotions.
  @override
  @JsonKey()
  final CartPromotionHeader promotionHeader;

  /// Create a copy of HeldOrderDraft
  /// with the given fields replaced by the non-null parameter values.
  @override
  @JsonKey(includeFromJson: false, includeToJson: false)
  @pragma('vm:prefer-inline')
  _$HeldOrderDraftCopyWith<_HeldOrderDraft> get copyWith =>
      __$HeldOrderDraftCopyWithImpl<_HeldOrderDraft>(this, _$identity);

  @override
  bool operator ==(Object other) {
    return identical(this, other) ||
        (other.runtimeType == runtimeType &&
            other is _HeldOrderDraft &&
            (identical(other.label, label) || other.label == label) &&
            (identical(other.outletId, outletId) ||
                other.outletId == outletId) &&
            (identical(other.cashierId, cashierId) ||
                other.cashierId == cashierId) &&
            (identical(other.salesId, salesId) || other.salesId == salesId) &&
            (identical(other.salesName, salesName) ||
                other.salesName == salesName) &&
            (identical(other.customerId, customerId) ||
                other.customerId == customerId) &&
            (identical(
                    other.customerPriceCategoryId, customerPriceCategoryId) ||
                other.customerPriceCategoryId == customerPriceCategoryId) &&
            (identical(other.customerDiscountCategoryId,
                    customerDiscountCategoryId) ||
                other.customerDiscountCategoryId ==
                    customerDiscountCategoryId) &&
            (identical(
                    other.customerDiscountFormula, customerDiscountFormula) ||
                other.customerDiscountFormula == customerDiscountFormula) &&
            (identical(other.customerName, customerName) ||
                other.customerName == customerName) &&
            (identical(other.customerMemo, customerMemo) ||
                other.customerMemo == customerMemo) &&
            (identical(other.tableNumber, tableNumber) ||
                other.tableNumber == tableNumber) &&
            (identical(other.queueNumber, queueNumber) ||
                other.queueNumber == queueNumber) &&
            (identical(other.salesChannelId, salesChannelId) ||
                other.salesChannelId == salesChannelId) &&
            (identical(other.activityItemId, activityItemId) ||
                other.activityItemId == activityItemId) &&
            (identical(other.activityItemLabel, activityItemLabel) ||
                other.activityItemLabel == activityItemLabel) &&
            const DeepCollectionEquality()
                .equals(other.removedChargeIds, _removedChargeIds) &&
            (identical(other.headerDiscount, headerDiscount) ||
                other.headerDiscount == headerDiscount) &&
            (identical(other.headerDiscountPercent, headerDiscountPercent) ||
                other.headerDiscountPercent == headerDiscountPercent) &&
            const DeepCollectionEquality().equals(other.lines, _lines) &&
            (identical(other.promotionHeader, promotionHeader) ||
                other.promotionHeader == promotionHeader));
  }

  @override
  int get hashCode {
    return Object.hashAll([
      runtimeType,
      label,
      outletId,
      cashierId,
      salesId,
      salesName,
      customerId,
      customerPriceCategoryId,
      customerDiscountCategoryId,
      customerDiscountFormula,
      customerName,
      customerMemo,
      tableNumber,
      queueNumber,
      salesChannelId,
      activityItemId,
      activityItemLabel,
      const DeepCollectionEquality().hash(_removedChargeIds),
      headerDiscount,
      headerDiscountPercent,
      const DeepCollectionEquality().hash(_lines),
      promotionHeader
    ]);
  }

  @override
  String toString() {
    return 'HeldOrderDraft(label: $label, outletId: $outletId, cashierId: $cashierId, salesId: $salesId, salesName: $salesName, customerId: $customerId, customerPriceCategoryId: $customerPriceCategoryId, customerDiscountCategoryId: $customerDiscountCategoryId, customerDiscountFormula: $customerDiscountFormula, customerName: $customerName, customerMemo: $customerMemo, tableNumber: $tableNumber, queueNumber: $queueNumber, salesChannelId: $salesChannelId, activityItemId: $activityItemId, activityItemLabel: $activityItemLabel, removedChargeIds: $removedChargeIds, headerDiscount: $headerDiscount, headerDiscountPercent: $headerDiscountPercent, lines: $lines, promotionHeader: $promotionHeader)';
  }
}

/// @nodoc
abstract mixin class _$HeldOrderDraftCopyWith<$Res>
    implements $HeldOrderDraftCopyWith<$Res> {
  factory _$HeldOrderDraftCopyWith(
          _HeldOrderDraft value, $Res Function(_HeldOrderDraft) _then) =
      __$HeldOrderDraftCopyWithImpl;
  @override
  @useResult
  $Res call(
      {String label,
      String outletId,
      String? cashierId,
      String? salesId,
      String? salesName,
      String? customerId,
      String? customerPriceCategoryId,
      String? customerDiscountCategoryId,
      String? customerDiscountFormula,
      String? customerName,
      String? customerMemo,
      String? tableNumber,
      String? queueNumber,
      String? salesChannelId,
      String? activityItemId,
      String? activityItemLabel,
      List<String> removedChargeIds,
      num headerDiscount,
      num? headerDiscountPercent,
      List<CartLine> lines,
      CartPromotionHeader promotionHeader});

  @override
  $CartPromotionHeaderCopyWith<$Res> get promotionHeader;
}

/// @nodoc
class __$HeldOrderDraftCopyWithImpl<$Res>
    implements _$HeldOrderDraftCopyWith<$Res> {
  __$HeldOrderDraftCopyWithImpl(this._self, this._then);

  final _HeldOrderDraft _self;
  final $Res Function(_HeldOrderDraft) _then;

  /// Create a copy of HeldOrderDraft
  /// with the given fields replaced by the non-null parameter values.
  @override
  @pragma('vm:prefer-inline')
  $Res call({
    Object? label = null,
    Object? outletId = null,
    Object? cashierId = freezed,
    Object? salesId = freezed,
    Object? salesName = freezed,
    Object? customerId = freezed,
    Object? customerPriceCategoryId = freezed,
    Object? customerDiscountCategoryId = freezed,
    Object? customerDiscountFormula = freezed,
    Object? customerName = freezed,
    Object? customerMemo = freezed,
    Object? tableNumber = freezed,
    Object? queueNumber = freezed,
    Object? salesChannelId = freezed,
    Object? activityItemId = freezed,
    Object? activityItemLabel = freezed,
    Object? removedChargeIds = null,
    Object? headerDiscount = null,
    Object? headerDiscountPercent = freezed,
    Object? lines = null,
    Object? promotionHeader = null,
  }) {
    return _then(_HeldOrderDraft(
      label: null == label
          ? _self.label
          : label // ignore: cast_nullable_to_non_nullable
              as String,
      outletId: null == outletId
          ? _self.outletId
          : outletId // ignore: cast_nullable_to_non_nullable
              as String,
      cashierId: freezed == cashierId
          ? _self.cashierId
          : cashierId // ignore: cast_nullable_to_non_nullable
              as String?,
      salesId: freezed == salesId
          ? _self.salesId
          : salesId // ignore: cast_nullable_to_non_nullable
              as String?,
      salesName: freezed == salesName
          ? _self.salesName
          : salesName // ignore: cast_nullable_to_non_nullable
              as String?,
      customerId: freezed == customerId
          ? _self.customerId
          : customerId // ignore: cast_nullable_to_non_nullable
              as String?,
      customerPriceCategoryId: freezed == customerPriceCategoryId
          ? _self.customerPriceCategoryId
          : customerPriceCategoryId // ignore: cast_nullable_to_non_nullable
              as String?,
      customerDiscountCategoryId: freezed == customerDiscountCategoryId
          ? _self.customerDiscountCategoryId
          : customerDiscountCategoryId // ignore: cast_nullable_to_non_nullable
              as String?,
      customerDiscountFormula: freezed == customerDiscountFormula
          ? _self.customerDiscountFormula
          : customerDiscountFormula // ignore: cast_nullable_to_non_nullable
              as String?,
      customerName: freezed == customerName
          ? _self.customerName
          : customerName // ignore: cast_nullable_to_non_nullable
              as String?,
      customerMemo: freezed == customerMemo
          ? _self.customerMemo
          : customerMemo // ignore: cast_nullable_to_non_nullable
              as String?,
      tableNumber: freezed == tableNumber
          ? _self.tableNumber
          : tableNumber // ignore: cast_nullable_to_non_nullable
              as String?,
      queueNumber: freezed == queueNumber
          ? _self.queueNumber
          : queueNumber // ignore: cast_nullable_to_non_nullable
              as String?,
      salesChannelId: freezed == salesChannelId
          ? _self.salesChannelId
          : salesChannelId // ignore: cast_nullable_to_non_nullable
              as String?,
      activityItemId: freezed == activityItemId
          ? _self.activityItemId
          : activityItemId // ignore: cast_nullable_to_non_nullable
              as String?,
      activityItemLabel: freezed == activityItemLabel
          ? _self.activityItemLabel
          : activityItemLabel // ignore: cast_nullable_to_non_nullable
              as String?,
      removedChargeIds: null == removedChargeIds
          ? _self._removedChargeIds
          : removedChargeIds // ignore: cast_nullable_to_non_nullable
              as List<String>,
      headerDiscount: null == headerDiscount
          ? _self.headerDiscount
          : headerDiscount // ignore: cast_nullable_to_non_nullable
              as num,
      headerDiscountPercent: freezed == headerDiscountPercent
          ? _self.headerDiscountPercent
          : headerDiscountPercent // ignore: cast_nullable_to_non_nullable
              as num?,
      lines: null == lines
          ? _self._lines
          : lines // ignore: cast_nullable_to_non_nullable
              as List<CartLine>,
      promotionHeader: null == promotionHeader
          ? _self.promotionHeader
          : promotionHeader // ignore: cast_nullable_to_non_nullable
              as CartPromotionHeader,
    ));
  }

  /// Create a copy of HeldOrderDraft
  /// with the given fields replaced by the non-null parameter values.
  @override
  @pragma('vm:prefer-inline')
  $CartPromotionHeaderCopyWith<$Res> get promotionHeader {
    return $CartPromotionHeaderCopyWith<$Res>(_self.promotionHeader, (value) {
      return _then(_self.copyWith(promotionHeader: value));
    });
  }
}

// dart format on
