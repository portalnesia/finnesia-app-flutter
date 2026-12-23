/*
 * Copyright (c) Portalnesia - All Rights Reserved
 * Unauthorized copying of this file, via any medium is strictly prohibited
 * Proprietary and confidential
 * Written by Putu Aditya <aditya@portalnesia.com>
 */

// ignore_for_file: invalid_annotation_target (freezed reads json_serializable's options from the factory constructor, which is the pattern its docs prescribe)

/// The add-on groups of a menu (Grup Add-on) and the group of a variant (Grup Varian), as the till
/// syncs and sells them.
///
/// Ported from `finnesia-monorepo/packages/types/src/addon.ts`, without the DTOs of the
/// backoffice forms.
library;

import 'package:freezed_annotation/freezed_annotation.dart';

import 'file_ref.dart';
import 'product.dart';

part 'addon.freezed.dart';
part 'addon.g.dart';

/// Which kitchen ticket an add-on prints on: its menu's, or its own category's.
///
/// A mode this build does not know reads as [menu] wherever it is parsed: an add-on on its menu's
/// ticket reaches the kitchen, one on no ticket does not.
@JsonEnum(valueField: 'wire')
enum AddonTicketMode {
  menu('MENU'),
  ownCategory('OWN_CATEGORY');

  const AddonTicketMode(this.wire);

  /// The exact string the API sends and expects.
  final String wire;
}

/// One choice of an add-on group: a product, sold as a line of its own, or a plain text.
@freezed
abstract class AddonOption with _$AddonOption {
  @JsonSerializable(explicitToJson: true)
  const factory AddonOption({
    required String id,
    @JsonKey(name: 'addon_group_id') @Default('') String addonGroupId,
    @JsonKey(name: 'product_id') String? productId,

    /// The text of a text choice; null on a product choice. One with a price or ingredients of its
    /// own comes with a [productId] as well: the product it is sold through.
    String? name,

    /// The special price; null follows the product's price, 0 is free.
    num? price,
    @JsonKey(name: 'sort_order') @Default(0) int sortOrder,
    @JsonKey(name: 'is_active') @Default(true) bool isActive,

    /// Null on a text choice, and in the till's menu options: look it up in
    /// [POSMenuOptionsResponse.products].
    Product? product,
  }) = _AddonOption;

  factory AddonOption.fromJson(Map<String, dynamic> json) =>
      _$AddonOptionFromJson(json);
}

/// A set of choices the cashier picks from when a menu is sold.
@freezed
abstract class AddonGroup with _$AddonGroup {
  @JsonSerializable(explicitToJson: true)
  const factory AddonGroup({
    required String id,
    @JsonKey(name: 'company_id') @Default('') String companyId,
    required String name,
    @JsonKey(name: 'min_select') @Default(0) int minSelect,

    /// Null is no upper limit.
    @JsonKey(name: 'max_select') int? maxSelect,

    /// One choice may be picked more than once; the limits then count the quantity.
    @JsonKey(name: 'allow_quantity') @Default(false) bool allowQuantity,
    @JsonKey(name: 'ticket_mode', unknownEnumValue: AddonTicketMode.menu)
    @Default(AddonTicketMode.menu)
    AddonTicketMode ticketMode,
    @JsonKey(name: 'is_active') @Default(true) bool isActive,
    @Default(<AddonOption>[]) List<AddonOption> options,

    /// How many products offer the group.
    @JsonKey(name: 'product_count') @Default(0) int productCount,
    @JsonKey(name: 'created_at') @Default('') String createdAt,
    @JsonKey(name: 'updated_at') @Default('') String updatedAt,
  }) = _AddonGroup;

  factory AddonGroup.fromJson(Map<String, dynamic> json) =>
      _$AddonGroupFromJson(json);
}

/// One kind a menu varies by ("Ukuran") with its values in order.
@freezed
abstract class VariantOption with _$VariantOption {
  const factory VariantOption({
    @Default('') String name,
    @Default(<String>[]) List<String> values,
  }) = _VariantOption;

  factory VariantOption.fromJson(Map<String, dynamic> json) =>
      _$VariantOptionFromJson(json);
}

/// The group of a variant as its product carries it: what the till's card and panel show.
@freezed
abstract class VariantGroupRef with _$VariantGroupRef {
  @JsonSerializable(explicitToJson: true)
  const factory VariantGroupRef({
    @Default('') String id,
    @Default('') String name,
    FileRef? image,
    @Default(<VariantOption>[]) List<VariantOption> options,
  }) = _VariantGroupRef;

  factory VariantGroupRef.fromJson(Map<String, dynamic> json) =>
      _$VariantGroupRefFromJson(json);
}

/// A text choice on a sold menu, by name as it read at the sale. [quantity] is per menu.
///
/// [optionId] goes only from the till to the server, which finds by it what the choice does to the
/// menu's ingredients. A sale queued without it is still sent, as a text only.
@freezed
abstract class MenuChoice with _$MenuChoice {
  const factory MenuChoice({
    @Default('') String group,
    @Default('') String name,
    @Default(1) num quantity,
    @JsonKey(name: 'option_id', includeIfNull: false) String? optionId,
  }) = _MenuChoice;

  factory MenuChoice.fromJson(Map<String, dynamic> json) =>
      _$MenuChoiceFromJson(json);
}

/// `GET /api/v1/pos/menu-options?outlet_id=`: what a till keeps to offer add-ons offline. Active
/// data only.
///
/// A Go nil slice or map marshals to `null`, so every field reads `null` as empty.
@freezed
abstract class POSMenuOptionsResponse with _$POSMenuOptionsResponse {
  @JsonSerializable(explicitToJson: true)
  const factory POSMenuOptionsResponse({
    @Default(<AddonGroup>[]) List<AddonGroup> groups,

    /// The products of the options, each once, including ones not for sale on their own.
    @Default(<Product>[]) List<Product> products,

    /// The groups each menu offers, in order, by product id. A variant's are its group's first,
    /// then its own.
    @JsonKey(name: 'product_groups')
    @Default(<String, List<String>>{})
    Map<String, List<String>> productGroups,
  }) = _POSMenuOptionsResponse;

  factory POSMenuOptionsResponse.fromJson(Map<String, dynamic> json) =>
      _$POSMenuOptionsResponseFromJson(json);
}
