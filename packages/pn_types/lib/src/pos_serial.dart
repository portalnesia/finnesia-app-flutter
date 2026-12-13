/*
 * Copyright (c) Portalnesia - All Rights Reserved
 * Unauthorized copying of this file, via any medium is strictly prohibited
 * Proprietary and confidential
 * Written by Putu Aditya <aditya@portalnesia.com>
 */

// ignore_for_file: invalid_annotation_target (freezed reads json_serializable's options from the factory constructor, which is the pattern its docs prescribe)

import 'package:freezed_annotation/freezed_annotation.dart';

part 'pos_serial.freezed.dart';
part 'pos_serial.g.dart';

/// How a product carries numbers: one IMEI per unit, or a production lot with a quantity.
///
/// Ported from `SerialTracking` in `finnesia-monorepo/packages/types/src/serial-number.ts`. A
/// hand-written enum with a [wire] value and a `tryParse`, the shape of `ProductType`: a value
/// this build does not know must read as `null`, not take the catalogue or the sync down.
@JsonEnum(valueField: 'wire')
enum SerialTracking {
  /// One number per unit (an IMEI). Quantity of the line is the count of numbers.
  unique('UNIQUE'),

  /// A production lot: one number covers a quantity, with an optional expiry date.
  batch('BATCH');

  const SerialTracking(this.wire);

  /// The exact string the API sends.
  final String wire;

  /// Returns `null` for a wire value this enum does not know (an empty kind included).
  static SerialTracking? tryParse(String wire) {
    for (final t in SerialTracking.values) {
      if (t.wire == wire) return t;
    }
    return null;
  }
}

/// A number on hand in a warehouse, as the till caches it.
///
/// `POSSerialNumber` in `apps/api/internal/dto/pos.go`. [quantity] is what the warehouse
/// holds of it (1 for a serial number). [expiryDate] is `YYYY-MM-DD`.
@freezed
abstract class POSSerialNumber with _$POSSerialNumber {
  const factory POSSerialNumber({
    @JsonKey(name: 'serial_number_id') required String serialNumberId,
    @JsonKey(name: 'product_id') required String productId,
    required String number,
    @JsonKey(unknownEnumValue: JsonKey.nullForUndefinedEnumValue)
    SerialTracking? kind,
    required num quantity,
    @JsonKey(name: 'expiry_date') String? expiryDate,
    String? note,
  }) = _POSSerialNumber;

  factory POSSerialNumber.fromJson(Map<String, dynamic> json) =>
      _$POSSerialNumberFromJson(json);
}

/// A product that carries numbers now.
@freezed
abstract class POSSerialProduct with _$POSSerialProduct {
  const factory POSSerialProduct({
    @JsonKey(name: 'product_id') required String productId,
    @JsonKey(
      name: 'serial_tracking',
      unknownEnumValue: JsonKey.nullForUndefinedEnumValue,
    )
    SerialTracking? serialTracking,
  }) = _POSSerialProduct;

  factory POSSerialProduct.fromJson(Map<String, dynamic> json) =>
      _$POSSerialProductFromJson(json);
}

/// One numbered leaf of a bundle. [quantity] is its units in one bundle, already flattened
/// through nested bundles.
@freezed
abstract class POSSerialBundleComponent with _$POSSerialBundleComponent {
  const factory POSSerialBundleComponent({
    @JsonKey(name: 'product_id') required String productId,
    @Default('') String name,
    @JsonKey(
      name: 'serial_tracking',
      unknownEnumValue: JsonKey.nullForUndefinedEnumValue,
    )
    SerialTracking? serialTracking,
    required num quantity,
  }) = _POSSerialBundleComponent;

  factory POSSerialBundleComponent.fromJson(Map<String, dynamic> json) =>
      _$POSSerialBundleComponentFromJson(json);
}

/// A bundle whose recipe reaches numbered products. One that is not listed has no numbered
/// component.
///
/// `explicitToJson`: the cache writes this as JSON text, and without it [components] stays a
/// list of live objects.
@freezed
abstract class POSSerialBundle with _$POSSerialBundle {
  @JsonSerializable(explicitToJson: true)
  const factory POSSerialBundle({
    @JsonKey(name: 'product_id') required String productId,
    @Default(<POSSerialBundleComponent>[])
    List<POSSerialBundleComponent> components,
  }) = _POSSerialBundle;

  factory POSSerialBundle.fromJson(Map<String, dynamic> json) =>
      _$POSSerialBundleFromJson(json);
}

/// `GET /api/v1/pos/serial-numbers?outlet_id=&warehouse_id=&since=`
///
/// `POSSerialSyncResponse` in `apps/api/internal/dto/pos.go`. [serialNumbers] and
/// [removedIds] are a delta when `since` was sent and whole otherwise; [products] and
/// [bundles] are whole on every read. A Go nil slice marshals to `null`, so every list reads
/// `null` as empty.
@freezed
abstract class POSSerialSyncResponse with _$POSSerialSyncResponse {
  @JsonSerializable(explicitToJson: true)
  const factory POSSerialSyncResponse({
    /// false while the add-on is off: the lists are empty and the till drops its cache.
    @Default(false) bool enabled,

    /// The warehouse the list is about (the one asked for, or the outlet's default).
    @JsonKey(name: 'warehouse_id') @Default('') String warehouseId,
    @JsonKey(name: 'serial_numbers')
    @Default(<POSSerialNumber>[])
    List<POSSerialNumber> serialNumbers,
    @JsonKey(name: 'removed_ids') @Default(<String>[]) List<String> removedIds,
    @Default(<POSSerialProduct>[]) List<POSSerialProduct> products,
    @Default(<POSSerialBundle>[]) List<POSSerialBundle> bundles,

    /// RFC3339; the `since` of the next read.
    @JsonKey(name: 'synced_at') @Default('') String syncedAt,
  }) = _POSSerialSyncResponse;

  factory POSSerialSyncResponse.fromJson(Map<String, dynamic> json) =>
      _$POSSerialSyncResponseFromJson(json);
}

/// A number the server dropped from a sale it accepted (a queued sale, or the add-on switched
/// off), and why. [code] is the error key the number would have been refused with; [lineNo] is
/// the checkout line, 1-based.
@freezed
abstract class POSSerialWarning with _$POSSerialWarning {
  const factory POSSerialWarning({
    @JsonKey(name: 'line_no') required int lineNo,
    @JsonKey(name: 'product_id') @Default('') String productId,
    required String number,
    required String code,
  }) = _POSSerialWarning;

  factory POSSerialWarning.fromJson(Map<String, dynamic> json) =>
      _$POSSerialWarningFromJson(json);
}

/// A number on a checkout line (`SerialAssignmentDTO`): [quantity] only for a lot. The expiry
/// date is never sent; the server has it from the stock.
@freezed
abstract class POSSerialAssignmentInput with _$POSSerialAssignmentInput {
  @JsonSerializable(includeIfNull: false)
  const factory POSSerialAssignmentInput({
    required String number,
    num? quantity,
  }) = _POSSerialAssignmentInput;

  factory POSSerialAssignmentInput.fromJson(Map<String, dynamic> json) =>
      _$POSSerialAssignmentInputFromJson(json);
}

/// A number sold on an invoice line, as the sale answers it: `SerialAssignmentResponse` plus
/// the product that owns it (`POSSerialAssignmentResponse`). On a bundle line the owner is the
/// component. [productId] and [productName] are absent from an older server and from a number
/// built from the cart.
@freezed
abstract class POSSerialAssignment with _$POSSerialAssignment {
  const factory POSSerialAssignment({
    @JsonKey(name: 'serial_number_id') String? serialNumberId,
    required String number,

    /// Empty on the wire for a number not stored yet; that reads as `null`.
    @JsonKey(unknownEnumValue: JsonKey.nullForUndefinedEnumValue)
    SerialTracking? kind,
    @Default(1) num quantity,
    @JsonKey(name: 'expiry_date') String? expiryDate,
    String? note,
    @JsonKey(name: 'filling_id') String? fillingId,
    @JsonKey(name: 'product_id') String? productId,
    @JsonKey(name: 'product_name') String? productName,
  }) = _POSSerialAssignment;

  factory POSSerialAssignment.fromJson(Map<String, dynamic> json) =>
      _$POSSerialAssignmentFromJson(json);
}

/// Whether a switch is on is not an answer the till gets from sync, so the one setting it reads
/// off the company preferences is here: `restriction.serial_number.required`.
@freezed
abstract class SerialNumberRestriction with _$SerialNumberRestriction {
  const factory SerialNumberRestriction({bool? required}) =
      _SerialNumberRestriction;

  factory SerialNumberRestriction.fromJson(Map<String, dynamic> json) =>
      _$SerialNumberRestrictionFromJson(json);
}

/// The restriction block of the company preferences, partially: only the serial number
/// switch. The rest of the block is the backoffice's.
@freezed
abstract class RestrictionPreference with _$RestrictionPreference {
  const factory RestrictionPreference({
    @JsonKey(name: 'serial_number')
    @Default(SerialNumberRestriction())
    SerialNumberRestriction serialNumber,
  }) = _RestrictionPreference;

  factory RestrictionPreference.fromJson(Map<String, dynamic> json) =>
      _$RestrictionPreferenceFromJson(json);
}

/// `GET /api/v1/master/preferences`, partially: what the till needs of it.
@freezed
abstract class CompanyPreference with _$CompanyPreference {
  const factory CompanyPreference({
    @Default(RestrictionPreference()) RestrictionPreference restriction,
  }) = _CompanyPreference;

  factory CompanyPreference.fromJson(Map<String, dynamic> json) =>
      _$CompanyPreferenceFromJson(json);
}

extension CompanyPreferenceSerial on CompanyPreference {
  /// Whether a line of a numbered product must carry all its numbers before the sale. A key
  /// that was never saved reads true, the way the server reads it
  /// (`RestrictionPreferences.SerialNumberRequired`); only an explicit false turns it off.
  bool get serialNumberRequired => restriction.serialNumber.required != false;
}
