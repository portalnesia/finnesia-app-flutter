// GENERATED CODE - DO NOT MODIFY BY HAND
// coverage:ignore-file
// ignore_for_file: type=lint, type=warning, deprecated_member_use, deprecated_member_use_from_same_package
// ignore_for_file: unused_element, deprecated_member_use, deprecated_member_use_from_same_package, use_function_type_syntax_for_parameters, unnecessary_const, avoid_init_to_null, invalid_override_different_default_values_named, prefer_expression_function_bodies, annotate_overrides, invalid_annotation_target, unnecessary_question_mark

part of 'pos_transaction_detail.dart';

// **************************************************************************
// FreezedGenerator
// **************************************************************************

// GENERATED CODE - DO NOT MODIFY BY HAND
// dart format off
T _$identity<T>(T value) => value;

/// @nodoc
mixin _$TransactionDetail {
  /// The picked customer, or `''` for none. The source's `customerId: ''`.
  String get customerId;

  /// The name behind [customerId], carried along so the cart's summary row can name the
  /// customer without a second lookup.
  ///
  /// Null and `''` are not the same answer, and the source says why: a row that stayed silent
  /// for an id it holds would read "no detail yet" for a sale that has a customer on it. The
  /// till never attaches an id without a name today (see [shownCustomerName]), so null is what
  /// this carries in practice; the distinction is kept because it is the source's, and because
  /// the held-basket path in C7 is what will produce the other one.
  String? get customerName;

  /// The free note that prints on the receipt, not the customer's own record.
  String get customerMemo;

  /// Only shown when the outlet asks for it (`POSPreferences.showTableNumber`).
  String get tableNumber;

  /// Only shown when the outlet asks for it (`POSPreferences.showQueueNumber`).
  String get queueNumber;

  /// The customer's sales categories and own discount, read from the contact when it is
  /// picked, so the till can price for them offline (`plan/promo-diskon`). `''` is Umum.
  String get customerPriceCategoryId;
  String get customerDiscountCategoryId;
  String? get customerDiscountFormula;

  /// The sales channel the cashier picked. `''` is the outlet's default channel, which is
  /// where every sale starts and how a basket held before channels reads;
  /// [effectiveSalesChannelId] resolves it. The customer does not carry it: picking another
  /// customer keeps the channel ([withCustomerOf]).
  String get salesChannelId;

  /// The salesperson of the whole bill (Komisi Sales); `''` is none. Lines without one
  /// of their own are booked to them. [salesName] is carried like [customerName], so the
  /// summary row names them without a second read.
  String get salesId;
  String? get salesName;

  /// Create a copy of TransactionDetail
  /// with the given fields replaced by the non-null parameter values.
  @JsonKey(includeFromJson: false, includeToJson: false)
  @pragma('vm:prefer-inline')
  $TransactionDetailCopyWith<TransactionDetail> get copyWith =>
      _$TransactionDetailCopyWithImpl<TransactionDetail>(
          this as TransactionDetail, _$identity);

  @override
  bool operator ==(Object other) {
    final _this = this as TransactionDetail;
    return identical(this, other) ||
        (other.runtimeType == runtimeType &&
            other is TransactionDetail &&
            (identical(other.customerId, _this.customerId) ||
                other.customerId == _this.customerId) &&
            (identical(other.customerName, _this.customerName) ||
                other.customerName == _this.customerName) &&
            (identical(other.customerMemo, _this.customerMemo) ||
                other.customerMemo == _this.customerMemo) &&
            (identical(other.tableNumber, _this.tableNumber) ||
                other.tableNumber == _this.tableNumber) &&
            (identical(other.queueNumber, _this.queueNumber) ||
                other.queueNumber == _this.queueNumber) &&
            (identical(other.customerPriceCategoryId,
                    _this.customerPriceCategoryId) ||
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
            (identical(other.salesChannelId, _this.salesChannelId) ||
                other.salesChannelId == _this.salesChannelId) &&
            (identical(other.salesId, _this.salesId) ||
                other.salesId == _this.salesId) &&
            (identical(other.salesName, _this.salesName) ||
                other.salesName == _this.salesName));
  }

  @override
  int get hashCode {
    final _this = this as TransactionDetail;
    return Object.hash(
        runtimeType,
        _this.customerId,
        _this.customerName,
        _this.customerMemo,
        _this.tableNumber,
        _this.queueNumber,
        _this.customerPriceCategoryId,
        _this.customerDiscountCategoryId,
        _this.customerDiscountFormula,
        _this.salesChannelId,
        _this.salesId,
        _this.salesName);
  }

  @override
  String toString() {
    final _this = this as TransactionDetail;
    return 'TransactionDetail(customerId: ${_this.customerId}, customerName: ${_this.customerName}, customerMemo: ${_this.customerMemo}, tableNumber: ${_this.tableNumber}, queueNumber: ${_this.queueNumber}, customerPriceCategoryId: ${_this.customerPriceCategoryId}, customerDiscountCategoryId: ${_this.customerDiscountCategoryId}, customerDiscountFormula: ${_this.customerDiscountFormula}, salesChannelId: ${_this.salesChannelId}, salesId: ${_this.salesId}, salesName: ${_this.salesName})';
  }
}

/// @nodoc
abstract mixin class $TransactionDetailCopyWith<$Res> {
  factory $TransactionDetailCopyWith(
          TransactionDetail value, $Res Function(TransactionDetail) _then) =
      _$TransactionDetailCopyWithImpl;
  @useResult
  $Res call(
      {String customerId,
      String? customerName,
      String customerMemo,
      String tableNumber,
      String queueNumber,
      String customerPriceCategoryId,
      String customerDiscountCategoryId,
      String? customerDiscountFormula,
      String salesChannelId,
      String salesId,
      String? salesName});
}

/// @nodoc
class _$TransactionDetailCopyWithImpl<$Res>
    implements $TransactionDetailCopyWith<$Res> {
  _$TransactionDetailCopyWithImpl(this._self, this._then);

  final TransactionDetail _self;
  final $Res Function(TransactionDetail) _then;

  /// Create a copy of TransactionDetail
  /// with the given fields replaced by the non-null parameter values.
  @pragma('vm:prefer-inline')
  @override
  $Res call({
    Object? customerId = null,
    Object? customerName = freezed,
    Object? customerMemo = null,
    Object? tableNumber = null,
    Object? queueNumber = null,
    Object? customerPriceCategoryId = null,
    Object? customerDiscountCategoryId = null,
    Object? customerDiscountFormula = freezed,
    Object? salesChannelId = null,
    Object? salesId = null,
    Object? salesName = freezed,
  }) {
    return _then(TransactionDetail(
      customerId: null == customerId
          ? _self.customerId
          : customerId // ignore: cast_nullable_to_non_nullable
              as String,
      customerName: freezed == customerName
          ? _self.customerName
          : customerName // ignore: cast_nullable_to_non_nullable
              as String?,
      customerMemo: null == customerMemo
          ? _self.customerMemo
          : customerMemo // ignore: cast_nullable_to_non_nullable
              as String,
      tableNumber: null == tableNumber
          ? _self.tableNumber
          : tableNumber // ignore: cast_nullable_to_non_nullable
              as String,
      queueNumber: null == queueNumber
          ? _self.queueNumber
          : queueNumber // ignore: cast_nullable_to_non_nullable
              as String,
      customerPriceCategoryId: null == customerPriceCategoryId
          ? _self.customerPriceCategoryId
          : customerPriceCategoryId // ignore: cast_nullable_to_non_nullable
              as String,
      customerDiscountCategoryId: null == customerDiscountCategoryId
          ? _self.customerDiscountCategoryId
          : customerDiscountCategoryId // ignore: cast_nullable_to_non_nullable
              as String,
      customerDiscountFormula: freezed == customerDiscountFormula
          ? _self.customerDiscountFormula
          : customerDiscountFormula // ignore: cast_nullable_to_non_nullable
              as String?,
      salesChannelId: null == salesChannelId
          ? _self.salesChannelId
          : salesChannelId // ignore: cast_nullable_to_non_nullable
              as String,
      salesId: null == salesId
          ? _self.salesId
          : salesId // ignore: cast_nullable_to_non_nullable
              as String,
      salesName: freezed == salesName
          ? _self.salesName
          : salesName // ignore: cast_nullable_to_non_nullable
              as String?,
    ));
  }
}

/// Adds pattern-matching-related methods to [TransactionDetail].
extension TransactionDetailPatterns on TransactionDetail {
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
    TResult Function(_TransactionDetail value)? $default, {
    required TResult orElse(),
  }) {
    final _that = this;
    switch (_that) {
      case _TransactionDetail() when $default != null:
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
    TResult Function(_TransactionDetail value) $default,
  ) {
    final _that = this;
    switch (_that) {
      case _TransactionDetail():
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
    TResult? Function(_TransactionDetail value)? $default,
  ) {
    final _that = this;
    switch (_that) {
      case _TransactionDetail() when $default != null:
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
            String customerId,
            String? customerName,
            String customerMemo,
            String tableNumber,
            String queueNumber,
            String customerPriceCategoryId,
            String customerDiscountCategoryId,
            String? customerDiscountFormula,
            String salesChannelId,
            String salesId,
            String? salesName)?
        $default, {
    required TResult orElse(),
  }) {
    final _that = this;
    switch (_that) {
      case _TransactionDetail() when $default != null:
        return $default(
            _that.customerId,
            _that.customerName,
            _that.customerMemo,
            _that.tableNumber,
            _that.queueNumber,
            _that.customerPriceCategoryId,
            _that.customerDiscountCategoryId,
            _that.customerDiscountFormula,
            _that.salesChannelId,
            _that.salesId,
            _that.salesName);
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
            String customerId,
            String? customerName,
            String customerMemo,
            String tableNumber,
            String queueNumber,
            String customerPriceCategoryId,
            String customerDiscountCategoryId,
            String? customerDiscountFormula,
            String salesChannelId,
            String salesId,
            String? salesName)
        $default,
  ) {
    final _that = this;
    switch (_that) {
      case _TransactionDetail():
        return $default(
            _that.customerId,
            _that.customerName,
            _that.customerMemo,
            _that.tableNumber,
            _that.queueNumber,
            _that.customerPriceCategoryId,
            _that.customerDiscountCategoryId,
            _that.customerDiscountFormula,
            _that.salesChannelId,
            _that.salesId,
            _that.salesName);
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
            String customerId,
            String? customerName,
            String customerMemo,
            String tableNumber,
            String queueNumber,
            String customerPriceCategoryId,
            String customerDiscountCategoryId,
            String? customerDiscountFormula,
            String salesChannelId,
            String salesId,
            String? salesName)?
        $default,
  ) {
    final _that = this;
    switch (_that) {
      case _TransactionDetail() when $default != null:
        return $default(
            _that.customerId,
            _that.customerName,
            _that.customerMemo,
            _that.tableNumber,
            _that.queueNumber,
            _that.customerPriceCategoryId,
            _that.customerDiscountCategoryId,
            _that.customerDiscountFormula,
            _that.salesChannelId,
            _that.salesId,
            _that.salesName);
      case _:
        return null;
    }
  }
}

/// @nodoc

class _TransactionDetail extends TransactionDetail {
  const _TransactionDetail(
      {this.customerId = '',
      this.customerName,
      this.customerMemo = '',
      this.tableNumber = '',
      this.queueNumber = '',
      this.customerPriceCategoryId = '',
      this.customerDiscountCategoryId = '',
      this.customerDiscountFormula,
      this.salesChannelId = '',
      this.salesId = '',
      this.salesName})
      : super._();

  /// The picked customer, or `''` for none. The source's `customerId: ''`.
  @override
  @JsonKey()
  final String customerId;

  /// The name behind [customerId], carried along so the cart's summary row can name the
  /// customer without a second lookup.
  ///
  /// Null and `''` are not the same answer, and the source says why: a row that stayed silent
  /// for an id it holds would read "no detail yet" for a sale that has a customer on it. The
  /// till never attaches an id without a name today (see [shownCustomerName]), so null is what
  /// this carries in practice; the distinction is kept because it is the source's, and because
  /// the held-basket path in C7 is what will produce the other one.
  @override
  final String? customerName;

  /// The free note that prints on the receipt, not the customer's own record.
  @override
  @JsonKey()
  final String customerMemo;

  /// Only shown when the outlet asks for it (`POSPreferences.showTableNumber`).
  @override
  @JsonKey()
  final String tableNumber;

  /// Only shown when the outlet asks for it (`POSPreferences.showQueueNumber`).
  @override
  @JsonKey()
  final String queueNumber;

  /// The customer's sales categories and own discount, read from the contact when it is
  /// picked, so the till can price for them offline (`plan/promo-diskon`). `''` is Umum.
  @override
  @JsonKey()
  final String customerPriceCategoryId;
  @override
  @JsonKey()
  final String customerDiscountCategoryId;
  @override
  final String? customerDiscountFormula;

  /// The sales channel the cashier picked. `''` is the outlet's default channel, which is
  /// where every sale starts and how a basket held before channels reads;
  /// [effectiveSalesChannelId] resolves it. The customer does not carry it: picking another
  /// customer keeps the channel ([withCustomerOf]).
  @override
  @JsonKey()
  final String salesChannelId;

  /// The salesperson of the whole bill (Komisi Sales); `''` is none. Lines without one
  /// of their own are booked to them. [salesName] is carried like [customerName], so the
  /// summary row names them without a second read.
  @override
  @JsonKey()
  final String salesId;
  @override
  final String? salesName;

  /// Create a copy of TransactionDetail
  /// with the given fields replaced by the non-null parameter values.
  @override
  @JsonKey(includeFromJson: false, includeToJson: false)
  @pragma('vm:prefer-inline')
  _$TransactionDetailCopyWith<_TransactionDetail> get copyWith =>
      __$TransactionDetailCopyWithImpl<_TransactionDetail>(this, _$identity);

  @override
  bool operator ==(Object other) {
    return identical(this, other) ||
        (other.runtimeType == runtimeType &&
            other is _TransactionDetail &&
            (identical(other.customerId, customerId) ||
                other.customerId == customerId) &&
            (identical(other.customerName, customerName) ||
                other.customerName == customerName) &&
            (identical(other.customerMemo, customerMemo) ||
                other.customerMemo == customerMemo) &&
            (identical(other.tableNumber, tableNumber) ||
                other.tableNumber == tableNumber) &&
            (identical(other.queueNumber, queueNumber) ||
                other.queueNumber == queueNumber) &&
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
            (identical(other.salesChannelId, salesChannelId) ||
                other.salesChannelId == salesChannelId) &&
            (identical(other.salesId, salesId) || other.salesId == salesId) &&
            (identical(other.salesName, salesName) ||
                other.salesName == salesName));
  }

  @override
  int get hashCode {
    return Object.hash(
        runtimeType,
        customerId,
        customerName,
        customerMemo,
        tableNumber,
        queueNumber,
        customerPriceCategoryId,
        customerDiscountCategoryId,
        customerDiscountFormula,
        salesChannelId,
        salesId,
        salesName);
  }

  @override
  String toString() {
    return 'TransactionDetail(customerId: $customerId, customerName: $customerName, customerMemo: $customerMemo, tableNumber: $tableNumber, queueNumber: $queueNumber, customerPriceCategoryId: $customerPriceCategoryId, customerDiscountCategoryId: $customerDiscountCategoryId, customerDiscountFormula: $customerDiscountFormula, salesChannelId: $salesChannelId, salesId: $salesId, salesName: $salesName)';
  }
}

/// @nodoc
abstract mixin class _$TransactionDetailCopyWith<$Res>
    implements $TransactionDetailCopyWith<$Res> {
  factory _$TransactionDetailCopyWith(
          _TransactionDetail value, $Res Function(_TransactionDetail) _then) =
      __$TransactionDetailCopyWithImpl;
  @override
  @useResult
  $Res call(
      {String customerId,
      String? customerName,
      String customerMemo,
      String tableNumber,
      String queueNumber,
      String customerPriceCategoryId,
      String customerDiscountCategoryId,
      String? customerDiscountFormula,
      String salesChannelId,
      String salesId,
      String? salesName});
}

/// @nodoc
class __$TransactionDetailCopyWithImpl<$Res>
    implements _$TransactionDetailCopyWith<$Res> {
  __$TransactionDetailCopyWithImpl(this._self, this._then);

  final _TransactionDetail _self;
  final $Res Function(_TransactionDetail) _then;

  /// Create a copy of TransactionDetail
  /// with the given fields replaced by the non-null parameter values.
  @override
  @pragma('vm:prefer-inline')
  $Res call({
    Object? customerId = null,
    Object? customerName = freezed,
    Object? customerMemo = null,
    Object? tableNumber = null,
    Object? queueNumber = null,
    Object? customerPriceCategoryId = null,
    Object? customerDiscountCategoryId = null,
    Object? customerDiscountFormula = freezed,
    Object? salesChannelId = null,
    Object? salesId = null,
    Object? salesName = freezed,
  }) {
    return _then(_TransactionDetail(
      customerId: null == customerId
          ? _self.customerId
          : customerId // ignore: cast_nullable_to_non_nullable
              as String,
      customerName: freezed == customerName
          ? _self.customerName
          : customerName // ignore: cast_nullable_to_non_nullable
              as String?,
      customerMemo: null == customerMemo
          ? _self.customerMemo
          : customerMemo // ignore: cast_nullable_to_non_nullable
              as String,
      tableNumber: null == tableNumber
          ? _self.tableNumber
          : tableNumber // ignore: cast_nullable_to_non_nullable
              as String,
      queueNumber: null == queueNumber
          ? _self.queueNumber
          : queueNumber // ignore: cast_nullable_to_non_nullable
              as String,
      customerPriceCategoryId: null == customerPriceCategoryId
          ? _self.customerPriceCategoryId
          : customerPriceCategoryId // ignore: cast_nullable_to_non_nullable
              as String,
      customerDiscountCategoryId: null == customerDiscountCategoryId
          ? _self.customerDiscountCategoryId
          : customerDiscountCategoryId // ignore: cast_nullable_to_non_nullable
              as String,
      customerDiscountFormula: freezed == customerDiscountFormula
          ? _self.customerDiscountFormula
          : customerDiscountFormula // ignore: cast_nullable_to_non_nullable
              as String?,
      salesChannelId: null == salesChannelId
          ? _self.salesChannelId
          : salesChannelId // ignore: cast_nullable_to_non_nullable
              as String,
      salesId: null == salesId
          ? _self.salesId
          : salesId // ignore: cast_nullable_to_non_nullable
              as String,
      salesName: freezed == salesName
          ? _self.salesName
          : salesName // ignore: cast_nullable_to_non_nullable
              as String?,
    ));
  }
}

// dart format on
