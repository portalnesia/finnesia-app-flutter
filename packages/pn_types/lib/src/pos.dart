/*
 * Copyright (c) Portalnesia - All Rights Reserved
 * Unauthorized copying of this file, via any medium is strictly prohibited
 * Proprietary and confidential
 * Written by Putu Aditya <aditya@portalnesia.com>
 */

// ignore_for_file: invalid_annotation_target (freezed reads json_serializable's options from the factory constructor, which is the pattern its docs prescribe)

import 'package:freezed_annotation/freezed_annotation.dart';

import 'category.dart';
import 'pos_promotion.dart';
import 'pos_serial.dart';

part 'pos.freezed.dart';
part 'pos.g.dart';

/// How a payment was taken.
///
/// Ported from `finnesia-monorepo/packages/types/src/pos.ts`:
/// `export type POSTenderMethod = 'CASH' | 'TRANSFER' | 'EDC' | 'QRIS' | 'KOMPLIMEN'`.
///
/// GIRO was removed and EDC/KOMPLIMEN added on 2026-09-09. A shift closed before
/// that date can still carry a GIRO tender, which is why the *report* side reads a
/// plain string instead of this enum — see `POSTenderLine` in `pos.dart`. Anywhere
/// that offers a choice must use this enum, so a removed method cannot be recorded
/// again.
///
/// `valueField: 'wire'` makes json_serializable read and write [wire]. Without it the
/// generated map uses the Dart *name* (`cash`), and every response carrying a tender
/// throws on the real `CASH`.
@JsonEnum(valueField: 'wire')
enum POSTenderMethod {
  cash('CASH'),
  transfer('TRANSFER'),
  edc('EDC'),
  qris('QRIS'),

  /// A free give-away, not money received. Settles into an expense account instead
  /// of cash/bank.
  komplimen('KOMPLIMEN');

  const POSTenderMethod(this.wire);

  /// The exact string the API sends and expects.
  final String wire;

  /// Returns `null` for a wire value this enum does not know, which is the honest
  /// answer for historical rows: a GIRO tender from before 2026-09-09 is real data
  /// that must still render, but it is not a choice the till may offer again.
  static POSTenderMethod? tryParse(String wire) {
    for (final m in POSTenderMethod.values) {
      if (m.wire == wire) return m;
    }
    return null;
  }
}

/// Whether a posted sale still stands or has been reversed.
///
/// Ported from `POSSale['status']` in `packages/types/src/pos.ts`:
/// `export type POSSaleStatus = 'POSTED' | 'VOID'`.
///
/// An enum rather than a plain string even though the receipt makes a single comparison
/// against it. A voided sale that fails to print its "DIBATALKAN" marker looks exactly
/// like a valid one on paper, and a mistyped string literal compares unequal in silence —
/// the compiler catches the typo here instead.
///
/// `valueField: 'wire'`, as on `POSTenderMethod`: without it `POSSale.fromJson` reads the
/// Dart name (`voided`) and throws on the real `VOID`. It was left off until a JSON class
/// used this enum (`api-client/README.md` §4.1); [POSSale] is that class.
@JsonEnum(valueField: 'wire')
enum POSSaleStatus {
  posted('POSTED'),
  voided('VOID');

  const POSSaleStatus(this.wire);

  /// The exact string the API sends and expects.
  final String wire;

  /// Returns `null` for a wire value this enum does not know, matching
  /// [POSTenderMethod.tryParse]. The server only ever sends these two today, so an
  /// unknown value means the API moved ahead of this client.
  static POSSaleStatus? tryParse(String wire) {
    for (final s in POSSaleStatus.values) {
      if (s.wire == wire) return s;
    }
    return null;
  }
}

/// A related person or record the API preloads as `{ id, name? }`: a shift's or sale's
/// cashier, a cash movement's creator.
///
/// Ported from the inline `cashier?: { id: string; name?: string }` in
/// `packages/types/src/pos.ts`. `name` is nullable because the source declares it optional:
/// a cashier whose profile carries no name is real (`menu-page.tsx` falls back to the email).
@freezed
abstract class NamedRef with _$NamedRef {
  const factory NamedRef({required String id, String? name}) = _NamedRef;

  factory NamedRef.fromJson(Map<String, dynamic> json) =>
      _$NamedRefFromJson(json);
}

/// One payment on a recorded sale.
///
/// Ported from `POSSalePayment` in `pos.ts`. [method] is a plain string, not
/// [POSTenderMethod]: the source types it as the enum, but a sale from before 2026-09-09
/// can carry `GIRO`, and the receipt must print it as it is (`NonCashTenderLine` in the same
/// file says so). Anywhere that offers a choice uses the enum.
@freezed
abstract class POSSalePayment with _$POSSalePayment {
  const factory POSSalePayment({
    required String id,
    required String method,
    required num amount,
    String? reference,
  }) = _POSSalePayment;

  factory POSSalePayment.fromJson(Map<String, dynamic> json) =>
      _$POSSalePaymentFromJson(json);
}

/// The product on an invoice line: its name for the receipt, its category for the kitchen ticket.
///
/// Not the whole `Product`: a full `Product.fromJson` would fail the sale over a catalogue field
/// neither reads. `explicitToJson` for the same reason as [SalesInvoiceItem]: the offline queue
/// writes the line back out, category and parent included.
@freezed
abstract class SalesInvoiceItemProduct with _$SalesInvoiceItemProduct {
  @JsonSerializable(explicitToJson: true)
  const factory SalesInvoiceItemProduct({
    required String id,
    String? name,
    @JsonKey(includeIfNull: false) Category? category,
  }) = _SalesInvoiceItemProduct;

  factory SalesInvoiceItemProduct.fromJson(Map<String, dynamic> json) =>
      _$SalesInvoiceItemProductFromJson(json);
}

/// One promotion a sale took off: on a line ([invoiceItemId] set) or on the whole transaction
/// (null).
///
/// Ported from `SalesInvoicePromotion` in `packages/types/src/promotion.ts`. The receipt prints
/// [promotionName] and [discountAmount]; [formula] is kept so the trail round-trips, and is never
/// shown (T29). `invoice_id` is left out: nothing on the till reads it.
@freezed
abstract class SalesInvoicePromotion with _$SalesInvoicePromotion {
  const factory SalesInvoicePromotion({
    required String id,
    @JsonKey(name: 'invoice_item_id') String? invoiceItemId,
    @JsonKey(name: 'promotion_id') required String promotionId,
    @JsonKey(name: 'promotion_name') required String promotionName,
    required int sequence,
    required String formula,
    @JsonKey(name: 'discount_amount') required num discountAmount,
  }) = _SalesInvoicePromotion;

  factory SalesInvoicePromotion.fromJson(Map<String, dynamic> json) =>
      _$SalesInvoicePromotionFromJson(json);
}

/// One line of the goods a sale sold.
///
/// Ported from `SalesInvoiceItem` in `packages/types/src/sales.ts`, partially: what the receipt,
/// the sale detail and the kitchen ticket read.
///
/// `explicitToJson`: without it [product] stays a `NamedRef` instance rather than a map, and
/// `jsonEncode` on the result fails with "not a subtype of `Map<String, dynamic>`". Nothing in
/// the app encoded this type until the offline queue did — a sale only ever arrives from the
/// server, so it was decoded and never written (`plan/offline-queue/README.md` §4.2).
@freezed
abstract class SalesInvoiceItem with _$SalesInvoiceItem {
  @JsonSerializable(explicitToJson: true)
  const factory SalesInvoiceItem({
    required String id,
    required num quantity,
    required num price,
    @JsonKey(name: 'discount_percent', includeIfNull: false)
    num? discountPercent,
    @JsonKey(name: 'discount_amount', includeIfNull: false) num? discountAmount,
    @JsonKey(name: 'tax_id', includeIfNull: false) String? taxId,
    @JsonKey(name: 'tax_rate') @Default(0) num taxRate,
    @JsonKey(name: 'is_tax_inclusive') @Default(false) bool isTaxInclusive,
    @JsonKey(name: 'line_subtotal') required num lineSubtotal,
    @JsonKey(name: 'line_tax') @Default(0) num lineTax,
    @JsonKey(name: 'line_total') required num lineTotal,
    String? description,

    /// What the cashier typed for the kitchen ("tidak pedas"); `null` on every line that is
    /// not a POS line. Left out of the JSON when null, so a queued receipt of an older shape
    /// reads back unchanged.
    @JsonKey(includeIfNull: false) String? note,
    SalesInvoiceItemProduct? product,

    // The promotion fields below are all nullable and left out of the JSON when null, so a line
    // without promotions, and a receipt queued by an older build, read and write exactly as
    // before.

    /// Canonical tiered discount ("10+5", "2+#500"); empty or null follows [discountPercent] /
    /// [discountAmount].
    @JsonKey(name: 'discount_formula', includeIfNull: false)
    String? discountFormula,

    /// The starting discount then the cashier's step. The server stores it NULL on a line
    /// without promotions; the whole formula is then in [discountFormula].
    @JsonKey(name: 'manual_discount_formula', includeIfNull: false)
    String? manualDiscountFormula,

    /// The promotions on this line, in the order they apply.
    @JsonKey(includeIfNull: false) List<SalesInvoicePromotion>? promotions,

    /// The starting discount the till put on the line (canonical); part of
    /// [manualDiscountFormula].
    @JsonKey(name: 'initial_discount_formula', includeIfNull: false)
    String? initialDiscountFormula,

    /// A source this build does not know reads as null rather than failing the whole sale.
    @JsonKey(
      name: 'initial_discount_source',
      includeIfNull: false,
      unknownEnumValue: JsonKey.nullForUndefinedEnumValue,
    )
    POSInitialDiscountSource? initialDiscountSource,

    /// The name the receipt shows for the starting discount (the sales category's, for
    /// ADJUSTMENT), as it read at the sale.
    @JsonKey(name: 'initial_discount_label', includeIfNull: false)
    String? initialDiscountLabel,

    /// The line holds a promotion that allows no other discount: the bill discount skipped it.
    @JsonKey(name: 'excludes_header_discount', includeIfNull: false)
    bool? excludesHeaderDiscount,

    /// The serial or batch numbers sold on the line; a bundle line carries those of its
    /// components. Absent on a line without numbers, and left out of the JSON then, so a line
    /// without numbers and a receipt queued by an older build read and write exactly as before.
    @JsonKey(name: 'serial_numbers', includeIfNull: false)
    List<POSSerialAssignment>? serialNumbers,
  }) = _SalesInvoiceItem;

  factory SalesInvoiceItem.fromJson(Map<String, dynamic> json) =>
      _$SalesInvoiceItemFromJson(json);
}

/// The invoice a sale posted, which is where its goods live: `pos_sales` has no lines of its own.
///
/// Ported from `SalesInvoice`, keeping [items] and the transaction promotions.
///
/// `explicitToJson` for the same reason as [SalesInvoiceItem]: without it [items] stays a list of
/// live objects, and the map is not yet JSON.
@freezed
abstract class SalesInvoice with _$SalesInvoice {
  @JsonSerializable(explicitToJson: true)
  const factory SalesInvoice({
    // A Go nil slice marshals to `null`, and a sale with none must still open.
    @Default(<SalesInvoiceItem>[]) List<SalesInvoiceItem> items,

    /// What the transaction promotions took off; part of the sale's `discount_amount`. Null on a
    /// sale from before promotions, and left out of the JSON then.
    @JsonKey(name: 'promotion_discount_amount', includeIfNull: false)
    num? promotionDiscountAmount,

    /// The transaction promotions (the ones on no line), in their order.
    @JsonKey(includeIfNull: false) List<SalesInvoicePromotion>? promotions,
  }) = _SalesInvoice;

  factory SalesInvoice.fromJson(Map<String, dynamic> json) =>
      _$SalesInvoiceFromJson(json);
}

/// A sale the server recorded.
///
/// Ported from `POSSale` in `pos.ts`, partially: what the change screen, the shift's
/// transaction list, the sale detail and a receipt read. Not carried yet: `outlet`, and the
/// company/branch/warehouse ids.
///
/// [payments] is `null` when the endpoint did not preload them, which is not the same
/// answer as "no payments". So is [invoice]: only the single-sale endpoint loads it, and a
/// sale from the list has none to show.
@freezed
abstract class POSSale with _$POSSale {
  const factory POSSale({
    required String id,
    required String number,
    @JsonKey(name: 'shift_id') required String shiftId,
    @JsonKey(name: 'outlet_id') required String outletId,
    @JsonKey(name: 'cashier_id') required String cashierId,
    @JsonKey(name: 'transaction_date') required String transactionDate,
    required num subtotal,
    @JsonKey(name: 'discount_amount') required num discountAmount,

    /// The percentage the whole-bill discount was, 0 when it was a flat amount (or the row
    /// predates the option). [discountAmount] is what it came to.
    @JsonKey(name: 'discount_percent') @Default(0) num discountPercent,
    @JsonKey(name: 'tax_amount') required num taxAmount,
    @JsonKey(name: 'grand_total') required num grandTotal,
    @JsonKey(name: 'tendered_amount') required num tenderedAmount,
    @JsonKey(name: 'change_amount') required num changeAmount,

    /// A status this build does not know reads as `null`, like `ProductType`: a newer API
    /// must not take the transaction list down over one row.
    @JsonKey(unknownEnumValue: JsonKey.nullForUndefinedEnumValue)
    POSSaleStatus? status,
    @JsonKey(name: 'created_at') required String createdAt,

    /// Shared transaction identity with web analytics; absent in older cached rows.
    @JsonKey(name: 'invoice_id') String? invoiceId,
    @JsonKey(name: 'client_ref') String? clientRef,
    @JsonKey(name: 'paid_at') String? paidAt,
    String? notes,
    @JsonKey(name: 'table_number') String? tableNumber,
    @JsonKey(name: 'queue_number') String? queueNumber,
    List<POSSalePayment>? payments,
    SalesInvoice? invoice,
    NamedRef? cashier,

    /// The numbers the server dropped from this sale (a queued sale, or the add-on switched
    /// off). Null when none were.
    @JsonKey(name: 'serial_warnings', includeIfNull: false)
    List<POSSerialWarning>? serialWarnings,
  }) = _POSSale;

  factory POSSale.fromJson(Map<String, dynamic> json) =>
      _$POSSaleFromJson(json);
}

/// One line of the checkout payload.
///
/// Ported from `POSCheckoutItemDTO` in `pos.ts`, without `tax_id` and `description`: the till
/// sets neither. `includeIfNull: false`, because TypeScript drops an `undefined` field when
/// it serializes and the server validates the optional ones (see [POSCheckoutDTO]).
@freezed
abstract class POSCheckoutItemDTO with _$POSCheckoutItemDTO {
  @JsonSerializable(includeIfNull: false, explicitToJson: true)
  const factory POSCheckoutItemDTO({
    @JsonKey(name: 'product_id') required String productId,
    @JsonKey(name: 'unit_id') required String unitId,
    required num quantity,
    required num price,
    @JsonKey(name: 'tax_id') String? taxId,

    /// Canonical tiered formula ("10+5", "2+#500"). Replaces the percent and amount below when
    /// set.
    @JsonKey(name: 'discount_formula') String? discountFormula,
    @JsonKey(name: 'discount_percent') num? discountPercent,
    @JsonKey(name: 'discount_amount') num? discountAmount,

    /// Free text for the kitchen, at most 200 characters; the server stores blank as none.
    String? note,

    /// The non-promotion part of the line discount: the starting discount, then the cashier's
    /// own step. Sent with [promotions] (or alone on a line with a starting discount): the
    /// server then prices the line from the promotion formulas followed by this, and ignores
    /// the three fields above. A line with neither keeps the old payload.
    @JsonKey(name: 'manual_discount_formula') String? manualDiscountFormula,

    /// The line promotions, in the order they apply.
    List<POSAppliedPromotionInput>? promotions,

    /// The starting discount alone (canonical), where it came from and the name the receipt
    /// shows.
    @JsonKey(name: 'initial_discount_formula') String? initialDiscountFormula,
    @JsonKey(name: 'initial_discount_source')
    POSInitialDiscountSource? initialDiscountSource,
    @JsonKey(name: 'initial_discount_label') String? initialDiscountLabel,

    /// The line holds a promotion that does not allow other discounts: the bill discount skips
    /// it.
    @JsonKey(name: 'excludes_header_discount') bool? excludesHeaderDiscount,

    /// The numbers sold on the line. Null: the key is not written (a product without numbers,
    /// or the add-on off). `[]`: written, so the server knows the till knows numbers and the
    /// line has none. Keep it the last field: the payload of a line without numbers must stay
    /// what it was.
    @JsonKey(name: 'serial_numbers')
    List<POSSerialAssignmentInput>? serialNumbers,
  }) = _POSCheckoutItemDTO;

  factory POSCheckoutItemDTO.fromJson(Map<String, dynamic> json) =>
      _$POSCheckoutItemDTOFromJson(json);
}

/// What `POST /pos/sales/checkout` takes.
///
/// Ported from `POSCheckoutDTO` in `pos.ts`. An optional field the cashier did not set must
/// not be on the wire at all: `customer_id: ''` is a customer that does not exist, and the
/// checkout is refused after the money has been taken (`pos-checkout.ts` says so). Building
/// the DTO from the till's state, and turning an empty string into an absent field, is
/// `buildCheckoutPayload` in `pn_pos`; this class only refuses to write a `null`.
///
/// [clientRef] is what makes a retried checkout idempotent: the server looks a sale up by it
/// before creating one (`pos_service.go`, "Idempotency by client_ref").
@freezed
abstract class POSCheckoutDTO with _$POSCheckoutDTO {
  // `explicitToJson`: without it `items` and `payments` stay lists of objects, and the
  // map a caller gets is not yet JSON.
  @JsonSerializable(includeIfNull: false, explicitToJson: true)
  const factory POSCheckoutDTO({
    @JsonKey(name: 'outlet_id') required String outletId,
    @JsonKey(name: 'transaction_date') required String transactionDate,
    required List<POSCheckoutItemDTO> items,
    required List<POSTenderDTO> payments,

    /// Omitted when the company runs without shifts: the server reuses the caller's open
    /// shift at the outlet, or opens one.
    @JsonKey(name: 'shift_id') String? shiftId,
    @JsonKey(name: 'customer_id') String? customerId,
    @JsonKey(name: 'discount_amount') num? discountAmount,

    /// 0-100. When above 0 the server computes the discount itself from subtotal + tax and
    /// ignores [discountAmount].
    @JsonKey(name: 'discount_percent') num? discountPercent,
    String? notes,
    @JsonKey(name: 'table_number') String? tableNumber,
    @JsonKey(name: 'queue_number') String? queueNumber,
    @JsonKey(name: 'client_ref') String? clientRef,
    @JsonKey(name: 'paid_at') String? paidAt,

    /// The transaction promotions, in order; the server works out their amounts.
    List<POSAppliedPromotionInput>? promotions,

    /// Promotions taken off and starting discounts changed at the till, for the sale's activity
    /// log (at most 50).
    @JsonKey(name: 'discount_overrides')
    List<POSDiscountOverride>? discountOverrides,

    /// True only when the offline queue sends the sale again and a line carries numbers: the
    /// money is taken, so a number the server cannot take is dropped and reported instead of
    /// refusing the sale. Null (never false) otherwise, so the key stays off the wire.
    @JsonKey(name: 'from_queue') bool? fromQueue,
  }) = _POSCheckoutDTO;

  factory POSCheckoutDTO.fromJson(Map<String, dynamic> json) =>
      _$POSCheckoutDTOFromJson(json);
}

/// The company's POS settings the till branches on.
///
/// Ported from `POSPreferences` in `pos.ts`, partially: the flags and text the till, the
/// cash-movement dialog and the print buttons read. Every optional flag is "off by default"
/// in the source, which is what `@Default(false)` says. [requireShift] is required: it is
/// the one flag whose absence would change what the till does.
@freezed
abstract class POSPreferences with _$POSPreferences {
  const factory POSPreferences({
    @JsonKey(name: 'require_shift') required bool requireShift,
    @JsonKey(name: 'tax_enabled') @Default(false) bool taxEnabled,
    @JsonKey(name: 'price_includes_tax') @Default(false) bool priceIncludesTax,
    @JsonKey(name: 'show_table_number') @Default(false) bool showTableNumber,
    @JsonKey(name: 'show_queue_number') @Default(false) bool showQueueNumber,
    @JsonKey(name: 'queue_number_auto') @Default(false) bool queueNumberAuto,
    @JsonKey(name: 'show_product_sales_summary')
    @Default(false)
    bool showProductSalesSummary,

    /// Set once the company has a drawer account: a cash movement then has to name the
    /// other side of its journal (`cash-movement-dialog.tsx`).
    @JsonKey(name: 'cash_account_id') String? cashAccountId,

    /// The walk-in customer the company nominates, or null when it has none.
    ///
    /// The server owns what the sale is attributed to: when the till sends no customer it falls
    /// back to this, and refuses the sale with `pos_customer_required` when this is empty too
    /// (`pos_service.go:1506-1513`). The till reads it so the cashier can **see** who the sale
    /// is for, rather than being shown "no customer" for a sale that has one.
    @JsonKey(name: 'default_customer_id') String? defaultCustomerId,
    @JsonKey(name: 'receipt_footer_text') String? receiptFooterText,
  }) = _POSPreferences;

  factory POSPreferences.fromJson(Map<String, dynamic> json) =>
      _$POSPreferencesFromJson(json);
}

/// One payment row as the checkout payload carries it.
///
/// Ported from `POSTenderDTO` in `packages/types/src/pos.ts`. `accountId` is
/// deliberately absent from the construction path in `pn_pos`: the account comes from
/// POS preferences, not from the cashier.
@freezed
abstract class POSTenderDTO with _$POSTenderDTO {
  // `includeIfNull: false`: cash carries neither `account_id` nor `reference`, and a `null`
  // for either is not "absent" to the server's `omitempty,ulid` validation.
  @JsonSerializable(includeIfNull: false)
  const factory POSTenderDTO({
    required POSTenderMethod method,
    required num amount,

    /// Required for every non-cash method: the money landed in a specific account.
    @JsonKey(name: 'account_id') String? accountId,
    String? reference,
  }) = _POSTenderDTO;

  factory POSTenderDTO.fromJson(Map<String, dynamic> json) =>
      _$POSTenderDTOFromJson(json);
}

/// What `POST /pos/customers` takes: the customer a cashier adds from the till.
///
/// `POSQuickCustomerDTO` in the server (`dto/pos.go`): who they are and how to reach them, the
/// three things a cashier can ask across the counter. Terms, accounts and addresses stay on the
/// contact page. Empty fields are left out, not sent as `null`: the server validates them
/// `omitempty`.
@freezed
abstract class POSQuickCustomerDTO with _$POSQuickCustomerDTO {
  @JsonSerializable(includeIfNull: false)
  const factory POSQuickCustomerDTO({
    required String name,
    String? phone,
    String? email,
  }) = _POSQuickCustomerDTO;

  factory POSQuickCustomerDTO.fromJson(Map<String, dynamic> json) =>
      _$POSQuickCustomerDTOFromJson(json);
}

/// What `POST /pos/products` takes: the product a cashier adds from the till so a sale is not
/// held up waiting for the master data.
///
/// `POSQuickProductDTO` in the server (`dto/pos.go`). Only what a sale needs. An absent
/// [unitId] means PCS, which the server creates when the company has none; the product is saved
/// without stock tracking (`NON_INVENTORY`).
@freezed
abstract class POSQuickProductDTO with _$POSQuickProductDTO {
  @JsonSerializable(includeIfNull: false)
  const factory POSQuickProductDTO({
    required String name,
    @JsonKey(name: 'sell_price') required num sellPrice,
    @JsonKey(name: 'unit_id') String? unitId,
  }) = _POSQuickProductDTO;

  factory POSQuickProductDTO.fromJson(Map<String, dynamic> json) =>
      _$POSQuickProductDTOFromJson(json);
}
