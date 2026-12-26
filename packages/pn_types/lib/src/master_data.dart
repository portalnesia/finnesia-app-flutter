/*
 * Copyright (c) Portalnesia - All Rights Reserved
 * Unauthorized copying of this file, via any medium is strictly prohibited
 * Proprietary and confidential
 * Written by Putu Aditya <aditya@portalnesia.com>
 */

// ignore_for_file: invalid_annotation_target (freezed reads json_serializable's options from the factory constructor, which is the pattern its docs prescribe)

import 'package:freezed_annotation/freezed_annotation.dart';

part 'master_data.freezed.dart';
part 'master_data.g.dart';

/// Whose record a contact is.
///
/// Ported from `ContactType` in `finnesia-monorepo/packages/types/src/master-data.ts`. The
/// till only ever creates and lists [customer]; the other two exist because the endpoint
/// returns them and the enum must be able to name what it reads.
@JsonEnum(valueField: 'wire')
enum ContactType {
  customer('CUSTOMER'),
  supplier('SUPPLIER'),
  sales('SALES');

  const ContactType(this.wire);

  /// The exact string the API sends and expects.
  final String wire;
}

/// A customer, as the till's picker reads it.
///
/// Ported from `Contact` in `master-data.ts`, partially (`project.md` §2.2): the fields the
/// picker labels a row with. The record also carries credit limit, tax number, three
/// addresses and the receivable/payable accounts, none of which a cashier sees. Every
/// nullable field is `string | null` in the source, and the API sends an explicit `null`.
@freezed
abstract class Contact with _$Contact {
  const factory Contact({
    required String id,
    required String name,

    /// The customer's number at the company; null on a contact without one.
    String? code,

    /// A type this build does not know reads as `null`, like `ProductType`.
    @JsonKey(unknownEnumValue: JsonKey.nullForUndefinedEnumValue)
    ContactType? type,
    @JsonKey(name: 'company_name') String? companyName,
    String? email,
    String? phone,

    /// Harga & Diskon Pelanggan: the customer's price and discount categories; null is Umum.
    @JsonKey(name: 'price_category_id') String? priceCategoryId,
    @JsonKey(name: 'discount_category_id') String? discountCategoryId,

    /// The customer's starting discount, as a canonical formula such as "10+5".
    @JsonKey(name: 'default_discount_formula') String? defaultDiscountFormula,

    /// Whether the contact may still be picked. Absent reads true: a cached or older
    /// record without the flag must not hide a person the server still offers.
    @JsonKey(name: 'is_active') @Default(true) bool isActive,

    /// `YYYY-MM-DD`.
    @JsonKey(name: 'birth_date') String? birthDate,

    /// The wire value (`male`, `female`); the till only shows it.
    String? gender,
    @JsonKey(name: 'identity_number') String? identityNumber,
  }) = _Contact;

  factory Contact.fromJson(Map<String, dynamic> json) =>
      _$ContactFromJson(json);
}

/// A unit of measure, as the till's quick-add product form offers it.
///
/// Ported from `Unit` in `finnesia-monorepo/packages/types/src/master-data.ts`, only the fields
/// the picker reads: the conversion tree (`base_unit_id`, `conversion_ratio`, children) belongs
/// to the master-data screens, which the till does not have.
@freezed
abstract class Unit with _$Unit {
  const factory Unit({
    required String id,
    required String name,
    required String symbol,
  }) = _Unit;

  factory Unit.fromJson(Map<String, dynamic> json) => _$UnitFromJson(json);
}

/// One of the company's payment methods, as the till's payment buttons read it.
///
/// Ported from `PaymentMethod` in `finnesia-monorepo/packages/types/src/master-data.ts`,
/// partially: the accounts, the backoffice flag and the timestamps belong to the setup screen,
/// not to the till. [code] is what a payment records: the built-in code (`CASH`, `TRANSFER`,
/// ...) or, for a method the company added, its id. [name] is always filled; a built-in
/// method carries the server's translation.
///
/// The flags and the order default rather than throw: the till asks for its own list already
/// filtered (`show_in=pos&active_only=true`), so a row that leaves one out is still a method
/// it may offer, and a till must not lose its payment buttons over a field it barely reads.
@freezed
abstract class PaymentMethod with _$PaymentMethod {
  const factory PaymentMethod({
    required String id,
    required String code,
    required String name,
    @JsonKey(name: 'is_builtin') @Default(false) bool isBuiltin,
    @JsonKey(name: 'show_in_pos') @Default(true) bool showInPos,
    @JsonKey(name: 'is_active') @Default(true) bool isActive,
    @JsonKey(name: 'sort_order') @Default(0) int sortOrder,
  }) = _PaymentMethod;

  factory PaymentMethod.fromJson(Map<String, dynamic> json) =>
      _$PaymentMethodFromJson(json);
}

/// One account in the chart of accounts, as the cash-movement dialog's picker labels it.
///
/// Ported from `ChartOfAccount` in `master-data.ts`, partially: the picker shows
/// `code - name` and returns the id. Type, normal balance, balances and the tree relations
/// are the ledger's, not the till's.
@freezed
abstract class ChartOfAccount with _$ChartOfAccount {
  const factory ChartOfAccount({
    required String id,
    required String code,
    required String name,
  }) = _ChartOfAccount;

  factory ChartOfAccount.fromJson(Map<String, dynamic> json) =>
      _$ChartOfAccountFromJson(json);
}
