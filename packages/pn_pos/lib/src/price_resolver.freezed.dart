// GENERATED CODE - DO NOT MODIFY BY HAND
// coverage:ignore-file
// ignore_for_file: type=lint, type=warning, deprecated_member_use, deprecated_member_use_from_same_package
// ignore_for_file: unused_element, deprecated_member_use, deprecated_member_use_from_same_package, use_function_type_syntax_for_parameters, unnecessary_const, avoid_init_to_null, invalid_override_different_default_values_named, prefer_expression_function_bodies, annotate_overrides, invalid_annotation_target, unnecessary_question_mark

part of 'price_resolver.dart';

// **************************************************************************
// FreezedGenerator
// **************************************************************************

// GENERATED CODE - DO NOT MODIFY BY HAND
// dart format off
T _$identity<T>(T value) => value;

/// @nodoc
mixin _$PriceQuoteInput {
  String get productId;
  num get quantity;
  num get sellPrice;
  bool get wholesaleEnabled;
  String? get productDiscountFormula;
  String? get customerDiscountFormula;
  String get priceCategoryId;
  String get discountCategoryId;
  String get generalCategoryId;

  /// The transaction's sales channel, already the id of Langsung when none was picked. ''
  /// only takes the adjustments made for every channel.
  String get salesChannelId;

  /// The unit of the line; '' is the product's own.
  String get unitId;

  /// How many own units one unit of the line holds (0 reads as 1). A line that keeps another
  /// content than the product has now comes with an empty [unitId] and its own [unitFactor]: the
  /// unit's prices are for the content of now.
  num get unitFactor;

  /// The price the product sets for that unit; null for none.
  num? get unitSellPrice;

  /// Create a copy of PriceQuoteInput
  /// with the given fields replaced by the non-null parameter values.
  @JsonKey(includeFromJson: false, includeToJson: false)
  @pragma('vm:prefer-inline')
  $PriceQuoteInputCopyWith<PriceQuoteInput> get copyWith =>
      _$PriceQuoteInputCopyWithImpl<PriceQuoteInput>(
          this as PriceQuoteInput, _$identity);

  @override
  bool operator ==(Object other) {
    final _this = this as PriceQuoteInput;
    return identical(this, other) ||
        (other.runtimeType == runtimeType &&
            other is PriceQuoteInput &&
            (identical(other.productId, _this.productId) ||
                other.productId == _this.productId) &&
            (identical(other.quantity, _this.quantity) ||
                other.quantity == _this.quantity) &&
            (identical(other.sellPrice, _this.sellPrice) ||
                other.sellPrice == _this.sellPrice) &&
            (identical(other.wholesaleEnabled, _this.wholesaleEnabled) ||
                other.wholesaleEnabled == _this.wholesaleEnabled) &&
            (identical(other.productDiscountFormula,
                    _this.productDiscountFormula) ||
                other.productDiscountFormula == _this.productDiscountFormula) &&
            (identical(other.customerDiscountFormula,
                    _this.customerDiscountFormula) ||
                other.customerDiscountFormula ==
                    _this.customerDiscountFormula) &&
            (identical(other.priceCategoryId, _this.priceCategoryId) ||
                other.priceCategoryId == _this.priceCategoryId) &&
            (identical(other.discountCategoryId, _this.discountCategoryId) ||
                other.discountCategoryId == _this.discountCategoryId) &&
            (identical(other.generalCategoryId, _this.generalCategoryId) ||
                other.generalCategoryId == _this.generalCategoryId) &&
            (identical(other.salesChannelId, _this.salesChannelId) ||
                other.salesChannelId == _this.salesChannelId) &&
            (identical(other.unitId, _this.unitId) ||
                other.unitId == _this.unitId) &&
            (identical(other.unitFactor, _this.unitFactor) ||
                other.unitFactor == _this.unitFactor) &&
            (identical(other.unitSellPrice, _this.unitSellPrice) ||
                other.unitSellPrice == _this.unitSellPrice));
  }

  @override
  int get hashCode {
    final _this = this as PriceQuoteInput;
    return Object.hash(
        runtimeType,
        _this.productId,
        _this.quantity,
        _this.sellPrice,
        _this.wholesaleEnabled,
        _this.productDiscountFormula,
        _this.customerDiscountFormula,
        _this.priceCategoryId,
        _this.discountCategoryId,
        _this.generalCategoryId,
        _this.salesChannelId,
        _this.unitId,
        _this.unitFactor,
        _this.unitSellPrice);
  }

  @override
  String toString() {
    final _this = this as PriceQuoteInput;
    return 'PriceQuoteInput(productId: ${_this.productId}, quantity: ${_this.quantity}, sellPrice: ${_this.sellPrice}, wholesaleEnabled: ${_this.wholesaleEnabled}, productDiscountFormula: ${_this.productDiscountFormula}, customerDiscountFormula: ${_this.customerDiscountFormula}, priceCategoryId: ${_this.priceCategoryId}, discountCategoryId: ${_this.discountCategoryId}, generalCategoryId: ${_this.generalCategoryId}, salesChannelId: ${_this.salesChannelId}, unitId: ${_this.unitId}, unitFactor: ${_this.unitFactor}, unitSellPrice: ${_this.unitSellPrice})';
  }
}

/// @nodoc
abstract mixin class $PriceQuoteInputCopyWith<$Res> {
  factory $PriceQuoteInputCopyWith(
          PriceQuoteInput value, $Res Function(PriceQuoteInput) _then) =
      _$PriceQuoteInputCopyWithImpl;
  @useResult
  $Res call(
      {String productId,
      num quantity,
      num sellPrice,
      bool wholesaleEnabled,
      String? productDiscountFormula,
      String? customerDiscountFormula,
      String priceCategoryId,
      String discountCategoryId,
      String generalCategoryId,
      String salesChannelId,
      String unitId,
      num unitFactor,
      num? unitSellPrice});
}

/// @nodoc
class _$PriceQuoteInputCopyWithImpl<$Res>
    implements $PriceQuoteInputCopyWith<$Res> {
  _$PriceQuoteInputCopyWithImpl(this._self, this._then);

  final PriceQuoteInput _self;
  final $Res Function(PriceQuoteInput) _then;

  /// Create a copy of PriceQuoteInput
  /// with the given fields replaced by the non-null parameter values.
  @pragma('vm:prefer-inline')
  @override
  $Res call({
    Object? productId = null,
    Object? quantity = null,
    Object? sellPrice = null,
    Object? wholesaleEnabled = null,
    Object? productDiscountFormula = freezed,
    Object? customerDiscountFormula = freezed,
    Object? priceCategoryId = null,
    Object? discountCategoryId = null,
    Object? generalCategoryId = null,
    Object? salesChannelId = null,
    Object? unitId = null,
    Object? unitFactor = null,
    Object? unitSellPrice = freezed,
  }) {
    return _then(PriceQuoteInput(
      productId: null == productId
          ? _self.productId
          : productId // ignore: cast_nullable_to_non_nullable
              as String,
      quantity: null == quantity
          ? _self.quantity
          : quantity // ignore: cast_nullable_to_non_nullable
              as num,
      sellPrice: null == sellPrice
          ? _self.sellPrice
          : sellPrice // ignore: cast_nullable_to_non_nullable
              as num,
      wholesaleEnabled: null == wholesaleEnabled
          ? _self.wholesaleEnabled
          : wholesaleEnabled // ignore: cast_nullable_to_non_nullable
              as bool,
      productDiscountFormula: freezed == productDiscountFormula
          ? _self.productDiscountFormula
          : productDiscountFormula // ignore: cast_nullable_to_non_nullable
              as String?,
      customerDiscountFormula: freezed == customerDiscountFormula
          ? _self.customerDiscountFormula
          : customerDiscountFormula // ignore: cast_nullable_to_non_nullable
              as String?,
      priceCategoryId: null == priceCategoryId
          ? _self.priceCategoryId
          : priceCategoryId // ignore: cast_nullable_to_non_nullable
              as String,
      discountCategoryId: null == discountCategoryId
          ? _self.discountCategoryId
          : discountCategoryId // ignore: cast_nullable_to_non_nullable
              as String,
      generalCategoryId: null == generalCategoryId
          ? _self.generalCategoryId
          : generalCategoryId // ignore: cast_nullable_to_non_nullable
              as String,
      salesChannelId: null == salesChannelId
          ? _self.salesChannelId
          : salesChannelId // ignore: cast_nullable_to_non_nullable
              as String,
      unitId: null == unitId
          ? _self.unitId
          : unitId // ignore: cast_nullable_to_non_nullable
              as String,
      unitFactor: null == unitFactor
          ? _self.unitFactor
          : unitFactor // ignore: cast_nullable_to_non_nullable
              as num,
      unitSellPrice: freezed == unitSellPrice
          ? _self.unitSellPrice
          : unitSellPrice // ignore: cast_nullable_to_non_nullable
              as num?,
    ));
  }
}

/// Adds pattern-matching-related methods to [PriceQuoteInput].
extension PriceQuoteInputPatterns on PriceQuoteInput {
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
    TResult Function(_PriceQuoteInput value)? $default, {
    required TResult orElse(),
  }) {
    final _that = this;
    switch (_that) {
      case _PriceQuoteInput() when $default != null:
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
    TResult Function(_PriceQuoteInput value) $default,
  ) {
    final _that = this;
    switch (_that) {
      case _PriceQuoteInput():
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
    TResult? Function(_PriceQuoteInput value)? $default,
  ) {
    final _that = this;
    switch (_that) {
      case _PriceQuoteInput() when $default != null:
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
            String productId,
            num quantity,
            num sellPrice,
            bool wholesaleEnabled,
            String? productDiscountFormula,
            String? customerDiscountFormula,
            String priceCategoryId,
            String discountCategoryId,
            String generalCategoryId,
            String salesChannelId,
            String unitId,
            num unitFactor,
            num? unitSellPrice)?
        $default, {
    required TResult orElse(),
  }) {
    final _that = this;
    switch (_that) {
      case _PriceQuoteInput() when $default != null:
        return $default(
            _that.productId,
            _that.quantity,
            _that.sellPrice,
            _that.wholesaleEnabled,
            _that.productDiscountFormula,
            _that.customerDiscountFormula,
            _that.priceCategoryId,
            _that.discountCategoryId,
            _that.generalCategoryId,
            _that.salesChannelId,
            _that.unitId,
            _that.unitFactor,
            _that.unitSellPrice);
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
            String productId,
            num quantity,
            num sellPrice,
            bool wholesaleEnabled,
            String? productDiscountFormula,
            String? customerDiscountFormula,
            String priceCategoryId,
            String discountCategoryId,
            String generalCategoryId,
            String salesChannelId,
            String unitId,
            num unitFactor,
            num? unitSellPrice)
        $default,
  ) {
    final _that = this;
    switch (_that) {
      case _PriceQuoteInput():
        return $default(
            _that.productId,
            _that.quantity,
            _that.sellPrice,
            _that.wholesaleEnabled,
            _that.productDiscountFormula,
            _that.customerDiscountFormula,
            _that.priceCategoryId,
            _that.discountCategoryId,
            _that.generalCategoryId,
            _that.salesChannelId,
            _that.unitId,
            _that.unitFactor,
            _that.unitSellPrice);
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
            String productId,
            num quantity,
            num sellPrice,
            bool wholesaleEnabled,
            String? productDiscountFormula,
            String? customerDiscountFormula,
            String priceCategoryId,
            String discountCategoryId,
            String generalCategoryId,
            String salesChannelId,
            String unitId,
            num unitFactor,
            num? unitSellPrice)?
        $default,
  ) {
    final _that = this;
    switch (_that) {
      case _PriceQuoteInput() when $default != null:
        return $default(
            _that.productId,
            _that.quantity,
            _that.sellPrice,
            _that.wholesaleEnabled,
            _that.productDiscountFormula,
            _that.customerDiscountFormula,
            _that.priceCategoryId,
            _that.discountCategoryId,
            _that.generalCategoryId,
            _that.salesChannelId,
            _that.unitId,
            _that.unitFactor,
            _that.unitSellPrice);
      case _:
        return null;
    }
  }
}

/// @nodoc

class _PriceQuoteInput implements PriceQuoteInput {
  const _PriceQuoteInput(
      {required this.productId,
      required this.quantity,
      required this.sellPrice,
      required this.wholesaleEnabled,
      this.productDiscountFormula,
      this.customerDiscountFormula,
      required this.priceCategoryId,
      required this.discountCategoryId,
      required this.generalCategoryId,
      required this.salesChannelId,
      this.unitId = '',
      this.unitFactor = 1,
      this.unitSellPrice});

  @override
  final String productId;
  @override
  final num quantity;
  @override
  final num sellPrice;
  @override
  final bool wholesaleEnabled;
  @override
  final String? productDiscountFormula;
  @override
  final String? customerDiscountFormula;
  @override
  final String priceCategoryId;
  @override
  final String discountCategoryId;
  @override
  final String generalCategoryId;

  /// The transaction's sales channel, already the id of Langsung when none was picked. ''
  /// only takes the adjustments made for every channel.
  @override
  final String salesChannelId;

  /// The unit of the line; '' is the product's own.
  @override
  @JsonKey()
  final String unitId;

  /// How many own units one unit of the line holds (0 reads as 1). A line that keeps another
  /// content than the product has now comes with an empty [unitId] and its own [unitFactor]: the
  /// unit's prices are for the content of now.
  @override
  @JsonKey()
  final num unitFactor;

  /// The price the product sets for that unit; null for none.
  @override
  final num? unitSellPrice;

  /// Create a copy of PriceQuoteInput
  /// with the given fields replaced by the non-null parameter values.
  @override
  @JsonKey(includeFromJson: false, includeToJson: false)
  @pragma('vm:prefer-inline')
  _$PriceQuoteInputCopyWith<_PriceQuoteInput> get copyWith =>
      __$PriceQuoteInputCopyWithImpl<_PriceQuoteInput>(this, _$identity);

  @override
  bool operator ==(Object other) {
    return identical(this, other) ||
        (other.runtimeType == runtimeType &&
            other is _PriceQuoteInput &&
            (identical(other.productId, productId) ||
                other.productId == productId) &&
            (identical(other.quantity, quantity) ||
                other.quantity == quantity) &&
            (identical(other.sellPrice, sellPrice) ||
                other.sellPrice == sellPrice) &&
            (identical(other.wholesaleEnabled, wholesaleEnabled) ||
                other.wholesaleEnabled == wholesaleEnabled) &&
            (identical(other.productDiscountFormula, productDiscountFormula) ||
                other.productDiscountFormula == productDiscountFormula) &&
            (identical(
                    other.customerDiscountFormula, customerDiscountFormula) ||
                other.customerDiscountFormula == customerDiscountFormula) &&
            (identical(other.priceCategoryId, priceCategoryId) ||
                other.priceCategoryId == priceCategoryId) &&
            (identical(other.discountCategoryId, discountCategoryId) ||
                other.discountCategoryId == discountCategoryId) &&
            (identical(other.generalCategoryId, generalCategoryId) ||
                other.generalCategoryId == generalCategoryId) &&
            (identical(other.salesChannelId, salesChannelId) ||
                other.salesChannelId == salesChannelId) &&
            (identical(other.unitId, unitId) || other.unitId == unitId) &&
            (identical(other.unitFactor, unitFactor) ||
                other.unitFactor == unitFactor) &&
            (identical(other.unitSellPrice, unitSellPrice) ||
                other.unitSellPrice == unitSellPrice));
  }

  @override
  int get hashCode {
    return Object.hash(
        runtimeType,
        productId,
        quantity,
        sellPrice,
        wholesaleEnabled,
        productDiscountFormula,
        customerDiscountFormula,
        priceCategoryId,
        discountCategoryId,
        generalCategoryId,
        salesChannelId,
        unitId,
        unitFactor,
        unitSellPrice);
  }

  @override
  String toString() {
    return 'PriceQuoteInput(productId: $productId, quantity: $quantity, sellPrice: $sellPrice, wholesaleEnabled: $wholesaleEnabled, productDiscountFormula: $productDiscountFormula, customerDiscountFormula: $customerDiscountFormula, priceCategoryId: $priceCategoryId, discountCategoryId: $discountCategoryId, generalCategoryId: $generalCategoryId, salesChannelId: $salesChannelId, unitId: $unitId, unitFactor: $unitFactor, unitSellPrice: $unitSellPrice)';
  }
}

/// @nodoc
abstract mixin class _$PriceQuoteInputCopyWith<$Res>
    implements $PriceQuoteInputCopyWith<$Res> {
  factory _$PriceQuoteInputCopyWith(
          _PriceQuoteInput value, $Res Function(_PriceQuoteInput) _then) =
      __$PriceQuoteInputCopyWithImpl;
  @override
  @useResult
  $Res call(
      {String productId,
      num quantity,
      num sellPrice,
      bool wholesaleEnabled,
      String? productDiscountFormula,
      String? customerDiscountFormula,
      String priceCategoryId,
      String discountCategoryId,
      String generalCategoryId,
      String salesChannelId,
      String unitId,
      num unitFactor,
      num? unitSellPrice});
}

/// @nodoc
class __$PriceQuoteInputCopyWithImpl<$Res>
    implements _$PriceQuoteInputCopyWith<$Res> {
  __$PriceQuoteInputCopyWithImpl(this._self, this._then);

  final _PriceQuoteInput _self;
  final $Res Function(_PriceQuoteInput) _then;

  /// Create a copy of PriceQuoteInput
  /// with the given fields replaced by the non-null parameter values.
  @override
  @pragma('vm:prefer-inline')
  $Res call({
    Object? productId = null,
    Object? quantity = null,
    Object? sellPrice = null,
    Object? wholesaleEnabled = null,
    Object? productDiscountFormula = freezed,
    Object? customerDiscountFormula = freezed,
    Object? priceCategoryId = null,
    Object? discountCategoryId = null,
    Object? generalCategoryId = null,
    Object? salesChannelId = null,
    Object? unitId = null,
    Object? unitFactor = null,
    Object? unitSellPrice = freezed,
  }) {
    return _then(_PriceQuoteInput(
      productId: null == productId
          ? _self.productId
          : productId // ignore: cast_nullable_to_non_nullable
              as String,
      quantity: null == quantity
          ? _self.quantity
          : quantity // ignore: cast_nullable_to_non_nullable
              as num,
      sellPrice: null == sellPrice
          ? _self.sellPrice
          : sellPrice // ignore: cast_nullable_to_non_nullable
              as num,
      wholesaleEnabled: null == wholesaleEnabled
          ? _self.wholesaleEnabled
          : wholesaleEnabled // ignore: cast_nullable_to_non_nullable
              as bool,
      productDiscountFormula: freezed == productDiscountFormula
          ? _self.productDiscountFormula
          : productDiscountFormula // ignore: cast_nullable_to_non_nullable
              as String?,
      customerDiscountFormula: freezed == customerDiscountFormula
          ? _self.customerDiscountFormula
          : customerDiscountFormula // ignore: cast_nullable_to_non_nullable
              as String?,
      priceCategoryId: null == priceCategoryId
          ? _self.priceCategoryId
          : priceCategoryId // ignore: cast_nullable_to_non_nullable
              as String,
      discountCategoryId: null == discountCategoryId
          ? _self.discountCategoryId
          : discountCategoryId // ignore: cast_nullable_to_non_nullable
              as String,
      generalCategoryId: null == generalCategoryId
          ? _self.generalCategoryId
          : generalCategoryId // ignore: cast_nullable_to_non_nullable
              as String,
      salesChannelId: null == salesChannelId
          ? _self.salesChannelId
          : salesChannelId // ignore: cast_nullable_to_non_nullable
              as String,
      unitId: null == unitId
          ? _self.unitId
          : unitId // ignore: cast_nullable_to_non_nullable
              as String,
      unitFactor: null == unitFactor
          ? _self.unitFactor
          : unitFactor // ignore: cast_nullable_to_non_nullable
              as num,
      unitSellPrice: freezed == unitSellPrice
          ? _self.unitSellPrice
          : unitSellPrice // ignore: cast_nullable_to_non_nullable
              as num?,
    ));
  }
}

/// @nodoc
mixin _$PriceQuote {
  num get price;
  PriceSource get priceSource;
  String? get adjustmentId;
  String? get adjustmentNumber;
  num? get minPrice;
  String? get discountFormula;
  POSInitialDiscountSource? get discountSource;

  /// Of the starting-discount row, not of the price row.
  String get categoryId;

  /// Of the starting-discount row, not of the price row; '' = every channel.
  String get salesChannelId;

  /// Create a copy of PriceQuote
  /// with the given fields replaced by the non-null parameter values.
  @JsonKey(includeFromJson: false, includeToJson: false)
  @pragma('vm:prefer-inline')
  $PriceQuoteCopyWith<PriceQuote> get copyWith =>
      _$PriceQuoteCopyWithImpl<PriceQuote>(this as PriceQuote, _$identity);

  @override
  bool operator ==(Object other) {
    final _this = this as PriceQuote;
    return identical(this, other) ||
        (other.runtimeType == runtimeType &&
            other is PriceQuote &&
            (identical(other.price, _this.price) ||
                other.price == _this.price) &&
            (identical(other.priceSource, _this.priceSource) ||
                other.priceSource == _this.priceSource) &&
            (identical(other.adjustmentId, _this.adjustmentId) ||
                other.adjustmentId == _this.adjustmentId) &&
            (identical(other.adjustmentNumber, _this.adjustmentNumber) ||
                other.adjustmentNumber == _this.adjustmentNumber) &&
            (identical(other.minPrice, _this.minPrice) ||
                other.minPrice == _this.minPrice) &&
            (identical(other.discountFormula, _this.discountFormula) ||
                other.discountFormula == _this.discountFormula) &&
            (identical(other.discountSource, _this.discountSource) ||
                other.discountSource == _this.discountSource) &&
            (identical(other.categoryId, _this.categoryId) ||
                other.categoryId == _this.categoryId) &&
            (identical(other.salesChannelId, _this.salesChannelId) ||
                other.salesChannelId == _this.salesChannelId));
  }

  @override
  int get hashCode {
    final _this = this as PriceQuote;
    return Object.hash(
        runtimeType,
        _this.price,
        _this.priceSource,
        _this.adjustmentId,
        _this.adjustmentNumber,
        _this.minPrice,
        _this.discountFormula,
        _this.discountSource,
        _this.categoryId,
        _this.salesChannelId);
  }

  @override
  String toString() {
    final _this = this as PriceQuote;
    return 'PriceQuote(price: ${_this.price}, priceSource: ${_this.priceSource}, adjustmentId: ${_this.adjustmentId}, adjustmentNumber: ${_this.adjustmentNumber}, minPrice: ${_this.minPrice}, discountFormula: ${_this.discountFormula}, discountSource: ${_this.discountSource}, categoryId: ${_this.categoryId}, salesChannelId: ${_this.salesChannelId})';
  }
}

/// @nodoc
abstract mixin class $PriceQuoteCopyWith<$Res> {
  factory $PriceQuoteCopyWith(
          PriceQuote value, $Res Function(PriceQuote) _then) =
      _$PriceQuoteCopyWithImpl;
  @useResult
  $Res call(
      {num price,
      PriceSource priceSource,
      String? adjustmentId,
      String? adjustmentNumber,
      num? minPrice,
      String? discountFormula,
      POSInitialDiscountSource? discountSource,
      String categoryId,
      String salesChannelId});
}

/// @nodoc
class _$PriceQuoteCopyWithImpl<$Res> implements $PriceQuoteCopyWith<$Res> {
  _$PriceQuoteCopyWithImpl(this._self, this._then);

  final PriceQuote _self;
  final $Res Function(PriceQuote) _then;

  /// Create a copy of PriceQuote
  /// with the given fields replaced by the non-null parameter values.
  @pragma('vm:prefer-inline')
  @override
  $Res call({
    Object? price = null,
    Object? priceSource = null,
    Object? adjustmentId = freezed,
    Object? adjustmentNumber = freezed,
    Object? minPrice = freezed,
    Object? discountFormula = freezed,
    Object? discountSource = freezed,
    Object? categoryId = null,
    Object? salesChannelId = null,
  }) {
    return _then(PriceQuote(
      price: null == price
          ? _self.price
          : price // ignore: cast_nullable_to_non_nullable
              as num,
      priceSource: null == priceSource
          ? _self.priceSource
          : priceSource // ignore: cast_nullable_to_non_nullable
              as PriceSource,
      adjustmentId: freezed == adjustmentId
          ? _self.adjustmentId
          : adjustmentId // ignore: cast_nullable_to_non_nullable
              as String?,
      adjustmentNumber: freezed == adjustmentNumber
          ? _self.adjustmentNumber
          : adjustmentNumber // ignore: cast_nullable_to_non_nullable
              as String?,
      minPrice: freezed == minPrice
          ? _self.minPrice
          : minPrice // ignore: cast_nullable_to_non_nullable
              as num?,
      discountFormula: freezed == discountFormula
          ? _self.discountFormula
          : discountFormula // ignore: cast_nullable_to_non_nullable
              as String?,
      discountSource: freezed == discountSource
          ? _self.discountSource
          : discountSource // ignore: cast_nullable_to_non_nullable
              as POSInitialDiscountSource?,
      categoryId: null == categoryId
          ? _self.categoryId
          : categoryId // ignore: cast_nullable_to_non_nullable
              as String,
      salesChannelId: null == salesChannelId
          ? _self.salesChannelId
          : salesChannelId // ignore: cast_nullable_to_non_nullable
              as String,
    ));
  }
}

/// Adds pattern-matching-related methods to [PriceQuote].
extension PriceQuotePatterns on PriceQuote {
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
    TResult Function(_PriceQuote value)? $default, {
    required TResult orElse(),
  }) {
    final _that = this;
    switch (_that) {
      case _PriceQuote() when $default != null:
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
    TResult Function(_PriceQuote value) $default,
  ) {
    final _that = this;
    switch (_that) {
      case _PriceQuote():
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
    TResult? Function(_PriceQuote value)? $default,
  ) {
    final _that = this;
    switch (_that) {
      case _PriceQuote() when $default != null:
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
            num price,
            PriceSource priceSource,
            String? adjustmentId,
            String? adjustmentNumber,
            num? minPrice,
            String? discountFormula,
            POSInitialDiscountSource? discountSource,
            String categoryId,
            String salesChannelId)?
        $default, {
    required TResult orElse(),
  }) {
    final _that = this;
    switch (_that) {
      case _PriceQuote() when $default != null:
        return $default(
            _that.price,
            _that.priceSource,
            _that.adjustmentId,
            _that.adjustmentNumber,
            _that.minPrice,
            _that.discountFormula,
            _that.discountSource,
            _that.categoryId,
            _that.salesChannelId);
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
            num price,
            PriceSource priceSource,
            String? adjustmentId,
            String? adjustmentNumber,
            num? minPrice,
            String? discountFormula,
            POSInitialDiscountSource? discountSource,
            String categoryId,
            String salesChannelId)
        $default,
  ) {
    final _that = this;
    switch (_that) {
      case _PriceQuote():
        return $default(
            _that.price,
            _that.priceSource,
            _that.adjustmentId,
            _that.adjustmentNumber,
            _that.minPrice,
            _that.discountFormula,
            _that.discountSource,
            _that.categoryId,
            _that.salesChannelId);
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
            num price,
            PriceSource priceSource,
            String? adjustmentId,
            String? adjustmentNumber,
            num? minPrice,
            String? discountFormula,
            POSInitialDiscountSource? discountSource,
            String categoryId,
            String salesChannelId)?
        $default,
  ) {
    final _that = this;
    switch (_that) {
      case _PriceQuote() when $default != null:
        return $default(
            _that.price,
            _that.priceSource,
            _that.adjustmentId,
            _that.adjustmentNumber,
            _that.minPrice,
            _that.discountFormula,
            _that.discountSource,
            _that.categoryId,
            _that.salesChannelId);
      case _:
        return null;
    }
  }
}

/// @nodoc

class _PriceQuote implements PriceQuote {
  const _PriceQuote(
      {required this.price,
      required this.priceSource,
      this.adjustmentId,
      this.adjustmentNumber,
      this.minPrice,
      this.discountFormula,
      this.discountSource,
      this.categoryId = '',
      this.salesChannelId = ''});

  @override
  final num price;
  @override
  final PriceSource priceSource;
  @override
  final String? adjustmentId;
  @override
  final String? adjustmentNumber;
  @override
  final num? minPrice;
  @override
  final String? discountFormula;
  @override
  final POSInitialDiscountSource? discountSource;

  /// Of the starting-discount row, not of the price row.
  @override
  @JsonKey()
  final String categoryId;

  /// Of the starting-discount row, not of the price row; '' = every channel.
  @override
  @JsonKey()
  final String salesChannelId;

  /// Create a copy of PriceQuote
  /// with the given fields replaced by the non-null parameter values.
  @override
  @JsonKey(includeFromJson: false, includeToJson: false)
  @pragma('vm:prefer-inline')
  _$PriceQuoteCopyWith<_PriceQuote> get copyWith =>
      __$PriceQuoteCopyWithImpl<_PriceQuote>(this, _$identity);

  @override
  bool operator ==(Object other) {
    return identical(this, other) ||
        (other.runtimeType == runtimeType &&
            other is _PriceQuote &&
            (identical(other.price, price) || other.price == price) &&
            (identical(other.priceSource, priceSource) ||
                other.priceSource == priceSource) &&
            (identical(other.adjustmentId, adjustmentId) ||
                other.adjustmentId == adjustmentId) &&
            (identical(other.adjustmentNumber, adjustmentNumber) ||
                other.adjustmentNumber == adjustmentNumber) &&
            (identical(other.minPrice, minPrice) ||
                other.minPrice == minPrice) &&
            (identical(other.discountFormula, discountFormula) ||
                other.discountFormula == discountFormula) &&
            (identical(other.discountSource, discountSource) ||
                other.discountSource == discountSource) &&
            (identical(other.categoryId, categoryId) ||
                other.categoryId == categoryId) &&
            (identical(other.salesChannelId, salesChannelId) ||
                other.salesChannelId == salesChannelId));
  }

  @override
  int get hashCode {
    return Object.hash(
        runtimeType,
        price,
        priceSource,
        adjustmentId,
        adjustmentNumber,
        minPrice,
        discountFormula,
        discountSource,
        categoryId,
        salesChannelId);
  }

  @override
  String toString() {
    return 'PriceQuote(price: $price, priceSource: $priceSource, adjustmentId: $adjustmentId, adjustmentNumber: $adjustmentNumber, minPrice: $minPrice, discountFormula: $discountFormula, discountSource: $discountSource, categoryId: $categoryId, salesChannelId: $salesChannelId)';
  }
}

/// @nodoc
abstract mixin class _$PriceQuoteCopyWith<$Res>
    implements $PriceQuoteCopyWith<$Res> {
  factory _$PriceQuoteCopyWith(
          _PriceQuote value, $Res Function(_PriceQuote) _then) =
      __$PriceQuoteCopyWithImpl;
  @override
  @useResult
  $Res call(
      {num price,
      PriceSource priceSource,
      String? adjustmentId,
      String? adjustmentNumber,
      num? minPrice,
      String? discountFormula,
      POSInitialDiscountSource? discountSource,
      String categoryId,
      String salesChannelId});
}

/// @nodoc
class __$PriceQuoteCopyWithImpl<$Res> implements _$PriceQuoteCopyWith<$Res> {
  __$PriceQuoteCopyWithImpl(this._self, this._then);

  final _PriceQuote _self;
  final $Res Function(_PriceQuote) _then;

  /// Create a copy of PriceQuote
  /// with the given fields replaced by the non-null parameter values.
  @override
  @pragma('vm:prefer-inline')
  $Res call({
    Object? price = null,
    Object? priceSource = null,
    Object? adjustmentId = freezed,
    Object? adjustmentNumber = freezed,
    Object? minPrice = freezed,
    Object? discountFormula = freezed,
    Object? discountSource = freezed,
    Object? categoryId = null,
    Object? salesChannelId = null,
  }) {
    return _then(_PriceQuote(
      price: null == price
          ? _self.price
          : price // ignore: cast_nullable_to_non_nullable
              as num,
      priceSource: null == priceSource
          ? _self.priceSource
          : priceSource // ignore: cast_nullable_to_non_nullable
              as PriceSource,
      adjustmentId: freezed == adjustmentId
          ? _self.adjustmentId
          : adjustmentId // ignore: cast_nullable_to_non_nullable
              as String?,
      adjustmentNumber: freezed == adjustmentNumber
          ? _self.adjustmentNumber
          : adjustmentNumber // ignore: cast_nullable_to_non_nullable
              as String?,
      minPrice: freezed == minPrice
          ? _self.minPrice
          : minPrice // ignore: cast_nullable_to_non_nullable
              as num?,
      discountFormula: freezed == discountFormula
          ? _self.discountFormula
          : discountFormula // ignore: cast_nullable_to_non_nullable
              as String?,
      discountSource: freezed == discountSource
          ? _self.discountSource
          : discountSource // ignore: cast_nullable_to_non_nullable
              as POSInitialDiscountSource?,
      categoryId: null == categoryId
          ? _self.categoryId
          : categoryId // ignore: cast_nullable_to_non_nullable
              as String,
      salesChannelId: null == salesChannelId
          ? _self.salesChannelId
          : salesChannelId // ignore: cast_nullable_to_non_nullable
              as String,
    ));
  }
}

// dart format on
