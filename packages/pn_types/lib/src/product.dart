/*
 * Copyright (c) Portalnesia - All Rights Reserved
 * Unauthorized copying of this file, via any medium is strictly prohibited
 * Proprietary and confidential
 * Written by Putu Aditya <aditya@portalnesia.com>
 */

// ignore_for_file: invalid_annotation_target (freezed reads json_serializable's options from the factory constructor, which is the pattern its docs prescribe)

import 'package:freezed_annotation/freezed_annotation.dart';

import 'addon.dart';
import 'category.dart';
import 'file_ref.dart';
import 'pos_serial.dart';

part 'product.freezed.dart';
part 'product.g.dart';

/// What kind of thing a product is, which decides whether it can run out.
///
/// Ported from `export type ProductType = 'INVENTORY' | 'NON_INVENTORY' | 'BUNDLE'`
/// in `finnesia-monorepo/packages/types/src/product.ts`.
///
/// A hand-written enum with a [wire] value and a `tryParse`, rather than `freezed`,
/// because the wire strings differ from the Dart names and the parser has to answer
/// honestly for a value it does not know. `.claude/rules/patterns.md` §2a.4 lists
/// "enum dengan nilai wire" as something codegen does not produce.
///
/// `valueField: 'wire'` makes json_serializable read and write [wire] instead of the
/// Dart name — see `POSSaleStatus`.
@JsonEnum(valueField: 'wire')
enum ProductType {
  /// Stocked and counted. An absent entry in the stock map means zero.
  inventory('INVENTORY'),

  /// A service. It has no stock to run out of, so it never shows a stock badge.
  nonInventory('NON_INVENTORY'),

  /// Assembled from other products at sale time. Owns no stock of its own.
  bundle('BUNDLE');

  const ProductType(this.wire);

  /// The exact string the API sends and expects.
  final String wire;

  /// Returns `null` for a wire value this enum does not know.
  ///
  /// Same shape as `POSSaleStatus.tryParse`: a catalogue from a newer API must not
  /// crash the till just because it carries a product type this build has not heard of.
  static ProductType? tryParse(String wire) {
    for (final t in ProductType.values) {
      if (t.wire == wire) return t;
    }
    return null;
  }
}

/// The tax relation the POS needs to price a product offline.
///
/// The catalogue API returns the linked tax with each product; only its identity and rate are
/// needed here, so the rest of the tax master record stays in the web model.
@freezed
abstract class ProductTax with _$ProductTax {
  const factory ProductTax({required String id, required num rate}) =
      _ProductTax;

  factory ProductTax.fromJson(Map<String, dynamic> json) =>
      _$ProductTaxFromJson(json);
}

/// The leaf product of a recipe row, only what the till reads: its identity and its numbering.
@freezed
abstract class BundleRecipeProduct with _$BundleRecipeProduct {
  const factory BundleRecipeProduct({
    String? id,
    String? name,
    @JsonKey(
      name: 'serial_tracking',
      unknownEnumValue: JsonKey.nullForUndefinedEnumValue,
    )
    SerialTracking? serialTracking,
  }) = _BundleRecipeProduct;

  factory BundleRecipeProduct.fromJson(Map<String, dynamic> json) =>
      _$BundleRecipeProductFromJson(json);
}

/// One leaf row of a bundle's recipe (`BundleRecipeRow` in `packages/types/src/product.ts`),
/// without the costs, the unit and the rest of the leaf product.
@freezed
abstract class BundleRecipeRow with _$BundleRecipeRow {
  @JsonSerializable(explicitToJson: true)
  const factory BundleRecipeRow({
    @JsonKey(name: 'product_id') required String productId,
    @JsonKey(unknownEnumValue: JsonKey.nullForUndefinedEnumValue)
    ProductType? type,

    /// Recipe quantity per one bundle, in the leaf's unit; absent for a service leaf.
    num? quantity,
    BundleRecipeProduct? product,
  }) = _BundleRecipeRow;

  factory BundleRecipeRow.fromJson(Map<String, dynamic> json) =>
      _$BundleRecipeRowFromJson(json);
}

/// The product fields the POS actually reads.
///
/// Ported from `finnesia-monorepo/packages/types/src/product.ts`, which declares the
/// full catalogue record — 40+ fields including the Accurate account mapping and the
/// bundle graph. `.claude/rules/project.md` §2.2 says to port **partially**: only what
/// POS uses. This carries that subset and grows as modules need more.
///
/// | Field | Read by |
/// | ----- | ------- |
/// | [id] | `addToCart` line identity, checkout payload |
/// | [name] | cart row, kitchen ticket |
/// | [sku], [barcode], [barcodes] | `findByCode` |
/// | [unitId], [sellPrice] | checkout payload |
/// | [unit], [units] | the units a line can be sold in (`unitsForSale`) |
/// | [type] | `resolveProductStockBadge` |
/// | [category] | kitchen/bar ticket grouping (`topLevelCategory`) |
/// | [image] | the catalogue tile's photo (`renderableUrl`, else the fallback icon) |
/// | [isActive] | the catalogue grid (a deactivated product is listed but not sold) |
///
/// `fromJson` reads exactly these fields and ignores the rest of the record. That is a
/// read model, not a lossy copy: a later screen that needs another field adds it here,
/// and `product_test.dart` fails until the wire name is right.
///
/// The product's unit as a promotion counts it: one sold unit holds [conversionRatio] base
/// units (a box of 12). The engine reads 0 or less as 1.
@freezed
abstract class ProductUnit with _$ProductUnit {
  const factory ProductUnit({
    String? id,
    @JsonKey(includeIfNull: false) String? name,
    @JsonKey(includeIfNull: false) String? symbol,
    @JsonKey(name: 'conversion_ratio') @Default(1) num conversionRatio,
  }) = _ProductUnit;

  factory ProductUnit.fromJson(Map<String, dynamic> json) =>
      _$ProductUnitFromJson(json);
}

/// A unit besides the product's own `unit_id` that the product is sold in.
///
/// `ProductUnit` in `packages/types/src/product.ts`; that name is taken here by the unit record
/// itself.
@freezed
abstract class ProductOtherUnit with _$ProductOtherUnit {
  @JsonSerializable(explicitToJson: true)
  const factory ProductOtherUnit({
    @JsonKey(name: 'unit_id') required String unitId,

    /// How many of the product's own unit one of this unit holds.
    @Default(0) num quantity,

    /// Null: the price follows the product's own price times [quantity].
    @JsonKey(name: 'sell_price') num? sellPrice,
    @Default(0) int sort,
    @JsonKey(includeIfNull: false) ProductUnit? unit,
  }) = _ProductOtherUnit;

  factory ProductOtherUnit.fromJson(Map<String, dynamic> json) =>
      _$ProductOtherUnitFromJson(json);
}

/// One barcode of a product, for its own unit or for one of its [Product.units].
@freezed
abstract class ProductBarcode with _$ProductBarcode {
  const factory ProductBarcode({
    @JsonKey(name: 'unit_id') required String unitId,
    required String barcode,
  }) = _ProductBarcode;

  factory ProductBarcode.fromJson(Map<String, dynamic> json) =>
      _$ProductBarcodeFromJson(json);
}

/// `GET /products/by-code`: the product and the unit a scanned or typed code stands for.
@freezed
abstract class ProductCodeMatch with _$ProductCodeMatch {
  const factory ProductCodeMatch({
    /// Shaped like a row of the product list. It can be inactive or not for sale.
    required Product product,
    @JsonKey(name: 'unit_id') required String unitId,

    /// How many of the product's own unit one [unitId] holds.
    @JsonKey(name: 'unit_factor') required num unitFactor,

    /// The barcode as stored; null when the code is the product's SKU.
    String? barcode,
  }) = _ProductCodeMatch;

  factory ProductCodeMatch.fromJson(Map<String, dynamic> json) =>
      _$ProductCodeMatchFromJson(json);
}

/// camelCase in Dart, snake_case on the wire (`@JsonKey(name:)`). This is a domain object,
/// not a payload shape — unlike `CartMathLine` in `pn_pos`, which mirrors the JSON the
/// backend accepts and therefore keeps the wire spelling. `.claude/rules/style.md` §3.1.
@freezed
abstract class Product with _$Product {
  const factory Product({
    required String id,
    required String name,
    String? sku,
    String? barcode,
    @JsonKey(name: 'unit_id') required String unitId,

    /// Nullable because the source's only read site treats it as possibly absent: the
    /// checkout payload writes `l.product.sell_price ?? 0`
    /// (`apps/web/src/pages/pos/pos-cart-page.tsx`). The TypeScript type declares it
    /// non-optional, so that `?? 0` is the observed contract and it wins.
    @JsonKey(name: 'sell_price') num? sellPrice,

    /// What kind of thing this is. Drives the stock badge and whether it can run out.
    /// A type this build does not know reads as `null`, matching
    /// [ProductType.tryParse]: a newer catalogue must not crash the till.
    @JsonKey(unknownEnumValue: JsonKey.nullForUndefinedEnumValue)
    ProductType? type,

    /// The product's own category, which may be nested one level. `topLevelCategory`
    /// rolls a sub-category up to its parent for kitchen/bar tickets.
    Category? category,

    /// The catalogue photo, as a file reference: the tile renders it only when
    /// [FileRef.renderableUrl] is non-null, and falls back to an icon otherwise.
    @JsonKey(name: 'image') FileRef? image,

    /// The tax selected on the product. The tax id is posted on checkout; [tax]
    /// supplies its rate while a sale is priced on-device.
    @JsonKey(name: 'tax_id') String? taxId,
    ProductTax? tax,

    /// Null on rows that predate the field, which the till reads as active
    /// (`p.is_active !== false`).
    @JsonKey(name: 'is_active') bool? isActive,

    /// What promotions target (`plan/promo-diskon/README.md`): the category and brand ids,
    /// read as they come rather than from [category], which a slim payload may leave out.
    @JsonKey(name: 'category_id') String? categoryId,
    @JsonKey(name: 'merek_id') String? merekId,

    /// Quantity-tier prices of a price adjustment apply to this product.
    @JsonKey(name: 'wholesale_enabled') @Default(false) bool wholesaleEnabled,

    /// The starting discount of this product, as a canonical formula such as "10+5".
    @JsonKey(name: 'default_discount_formula') String? defaultDiscountFormula,

    /// The product's unit, for how many base units one sold unit holds.
    ProductUnit? unit,

    /// Whether the product carries numbers (IMEI or production lot) and which kind; null when
    /// it carries none. A tracking this build does not know reads as null too.
    @JsonKey(
      name: 'serial_tracking',
      unknownEnumValue: JsonKey.nullForUndefinedEnumValue,
    )
    SerialTracking? serialTracking,

    /// A lot of this product carries an expiry date.
    @JsonKey(name: 'serial_use_expiry') @Default(false) bool serialUseExpiry,

    /// The recipe of a BUNDLE, flattened to its leaves. Only `GET /products/:id` sends it, and
    /// only for bundles; the list endpoint never does. Null when absent.
    @JsonKey(name: 'bundle_components') List<BundleRecipeRow>? bundleComponents,

    /// The variant group this product is a variant of, and its value for each kind of the group in
    /// the order of the group's options. Null on any other product.
    ///
    /// These four are left out of the JSON when null, so a held basket and the offline copy of a
    /// shop without variants are written as they were before variants.
    @JsonKey(name: 'variant_group_id', includeIfNull: false)
    String? variantGroupId,
    @JsonKey(name: 'variant_values', includeIfNull: false)
    List<String>? variantValues,

    /// The group itself: on the detail read, and on a row of the list that stands for the group
    /// (`collapse_variants`).
    @JsonKey(name: 'variant_group', includeIfNull: false)
    VariantGroupRef? variantGroup,

    /// Only on such a row: every variant of the group on offer, itself included, in order.
    /// `pos_variant.dart` in `pn_pos` reads them.
    @JsonKey(includeIfNull: false) List<Product>? variants,

    /// The place of a variant in its group.
    @JsonKey(name: 'variant_sort', includeIfNull: false) int? variantSort,

    /// False on a product kept only to be bought or used up. Null on rows that predate the
    /// field, which sell.
    @JsonKey(name: 'is_sellable', includeIfNull: false) bool? isSellable,

    /// The other units the product is sold in. Null when it only has [unitId].
    @JsonKey(includeIfNull: false) List<ProductOtherUnit>? units,

    /// The barcodes of every unit, in order. Null when there is none, and on a copy kept from
    /// before units, whose only barcode is [barcode].
    @JsonKey(includeIfNull: false) List<ProductBarcode>? barcodes,
  }) = _Product;

  factory Product.fromJson(Map<String, dynamic> json) =>
      _$ProductFromJson(json);
}
