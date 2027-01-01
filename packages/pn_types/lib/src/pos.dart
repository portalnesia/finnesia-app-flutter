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
import 'pos_promotion.dart';
import 'pos_serial.dart';
import 'product.dart';

part 'pos.freezed.dart';
part 'pos.g.dart';

// How a payment was taken is a plain string everywhere: `POSTenderMethod = string` in
// `finnesia-monorepo/packages/types/src/pos.ts`. The methods are the company's own list
// (`PaymentMethod` in `master_data.dart`): a built-in one is recorded by its code (`CASH`,
// `TRANSFER`, ...) and one the company added by its id. A sale or a queued payment can
// also carry a code the till no longer offers (`GIRO`), so nothing that reads a method may
// refuse a value it does not know.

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
/// `valueField: 'wire'`: without it `POSSale.fromJson` reads the Dart name (`voided`) and
/// throws on the real `VOID`. It was left off until a JSON class used this enum
/// (`api-client/README.md` §4.1); [POSSale] is that class.
@JsonEnum(valueField: 'wire')
enum POSSaleStatus {
  posted('POSTED'),
  voided('VOID');

  const POSSaleStatus(this.wire);

  /// The exact string the API sends and expects.
  final String wire;

  /// Returns `null` for a wire value this enum does not know. The server only ever sends
  /// these two today, so an unknown value means the API moved ahead of this client.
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
/// Ported from `POSSalePayment` in `pos.ts`. [method] is the code as recorded: a built-in
/// code, the id of a method the company added, or a retired `GIRO`, printed as it is when
/// nothing names it.
@freezed
abstract class POSSalePayment with _$POSSalePayment {
  const factory POSSalePayment({
    required String id,
    required String method,

    /// The method's name as the server resolved it. Absent from an older server: the label
    /// then falls back to the till's own words (`posMethodLabel` in `pn_pos`).
    @JsonKey(name: 'method_name') String? methodName,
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

    /// The product's own unit and its other ones: what tells a line sold in another unit, and
    /// names that unit when the line comes without it.
    @JsonKey(name: 'unit_id', includeIfNull: false) String? unitId,
    @JsonKey(includeIfNull: false) List<ProductOtherUnit>? units,
    @JsonKey(includeIfNull: false) String? sku,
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

    // The add-on fields: null, and left out of the JSON, on a line of an older server or a
    // receipt queued by an older build.

    /// The menu line this add-on was sold with; null on every other line.
    @JsonKey(name: 'parent_item_id', includeIfNull: false) String? parentItemId,

    /// The 1-based place of the line on the invoice; 0 on lines older than the field.
    @JsonKey(name: 'line_order', includeIfNull: false) int? lineOrder,

    /// Which kitchen ticket an add-on line prints on; null on every other line.
    @JsonKey(
      name: 'addon_ticket_mode',
      includeIfNull: false,
      unknownEnumValue: AddonTicketMode.menu,
    )
    AddonTicketMode? addonTicketMode,

    /// The text choices of a menu sold at the till.
    @JsonKey(name: 'menu_choices', includeIfNull: false)
    List<MenuChoice>? menuChoices,

    // The unit [quantity] and [price] count. Null, and left out of the JSON, on a receipt queued
    // by an older build.
    @JsonKey(name: 'unit_id', includeIfNull: false) String? unitId,

    /// How many of the product's own unit one [unitId] held at the sale.
    @JsonKey(name: 'unit_factor', includeIfNull: false) num? unitFactor,
    @JsonKey(includeIfNull: false) ProductUnit? unit,

    /// The salesperson the line is booked to (Komisi Sales); null while the add-on is off, and on
    /// a receipt queued by an older build.
    @JsonKey(includeIfNull: false) NamedRef? sales,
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

    /// The salesperson of the whole bill; null while Komisi Sales is off.
    @JsonKey(includeIfNull: false) NamedRef? sales,

    /// Null when the endpoint did not load it.
    @JsonKey(includeIfNull: false) NamedRef? customer,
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

    /// The activity item the sale was paid for. Only the single-sale endpoint answers it.
    @JsonKey(name: 'activity_item', includeIfNull: false)
    POSSaleActivityItem? activityItem,

    /// Why the server took the sale without linking it to its activity item (an error key).
    /// Null when there was no link to make, or it was made.
    @JsonKey(name: 'activity_link_warning', includeIfNull: false)
    String? activityLinkWarning,
    @JsonKey(name: 'branch_id', includeIfNull: false) String? branchId,

    /// Null on the system channel, and when the endpoint did not load it.
    @JsonKey(name: 'sales_channel', includeIfNull: false)
    NamedRef? salesChannel,
  }) = _POSSale;

  factory POSSale.fromJson(Map<String, dynamic> json) =>
      _$POSSaleFromJson(json);
}

/// The activity item a sale was paid for, as the sale detail names it.
@freezed
abstract class POSSaleActivityItem with _$POSSaleActivityItem {
  const factory POSSaleActivityItem({
    required String id,
    @JsonKey(name: 'type_name') required String typeName,

    /// `YYYY-MM-DD`.
    @JsonKey(name: 'activity_date') required String activityDate,

    /// `HH:MM`, null when the item was planned without a time.
    String? time,
    @JsonKey(name: 'staff_name') @Default('') String staffName,
  }) = _POSSaleActivityItem;

  factory POSSaleActivityItem.fromJson(Map<String, dynamic> json) =>
      _$POSSaleActivityItemFromJson(json);
}

/// Where an activity item stands. `requested` and `cancelled` are never offered to a till: the
/// checkout refuses to link them.
@JsonEnum(valueField: 'wire')
enum POSActivityItemStatus {
  planned('planned'),
  running('running'),
  done('done'),
  noShow('no_show');

  const POSActivityItemStatus(this.wire);

  final String wire;
}

/// The customer of an activity item, as the till's picker shows them.
@freezed
abstract class POSActivityCustomer with _$POSActivityCustomer {
  const factory POSActivityCustomer({
    required String id,
    String? code,
    required String name,
  }) = _POSActivityCustomer;

  factory POSActivityCustomer.fromJson(Map<String, dynamic> json) =>
      _$POSActivityCustomerFromJson(json);
}

/// One activity item of a day, as a cashier sees it (`GET /pos/activity-items`).
///
/// `POSActivityItem` in `apps/api/internal/dto/pos_activity_item.go`. It carries no note, address
/// or form answer: the cashier holds no role of the activity type.
@freezed
abstract class POSActivityItem with _$POSActivityItem {
  const POSActivityItem._();

  const factory POSActivityItem({
    required String id,
    @JsonKey(name: 'type_name') required String typeName,

    /// `YYYY-MM-DD`.
    @JsonKey(name: 'activity_date') required String activityDate,

    /// `HH:MM`, null when the item was planned without a time.
    String? time,

    /// A status this build does not know reads as `null`.
    @JsonKey(unknownEnumValue: JsonKey.nullForUndefinedEnumValue)
    POSActivityItemStatus? status,
    POSActivityCustomer? customer,
    NamedRef? sales,
    @JsonKey(name: 'staff_name') @Default('') String staffName,

    /// Null when the item serves every outlet of the branch.
    @JsonKey(name: 'outlet_id') String? outletId,
    @JsonKey(name: 'outlet_name') String? outletName,

    /// The sales linked to the item, voided ones left out.
    @JsonKey(name: 'sale_count') @Default(0) int saleCount,

    /// The lines its workers billed that nobody has paid. 0 from a server without them.
    @JsonKey(name: 'charge_count') @Default(0) int chargeCount,

    /// The server's own answer; null from one that only counts sales. Read [isPaid].
    bool? paid,
  }) = _POSActivityItem;

  /// Whether nothing is left to pay on the item.
  bool get isPaid => paid ?? saleCount > 0;

  factory POSActivityItem.fromJson(Map<String, dynamic> json) =>
      _$POSActivityItemFromJson(json);
}

/// One line a worker billed on an activity item, not paid yet.
@freezed
abstract class POSVisitLine with _$POSVisitLine {
  @JsonSerializable(explicitToJson: true)
  const factory POSVisitLine({
    @JsonKey(name: 'charge_id') required String chargeId,

    /// As the till's own catalogue lists it for the outlet.
    required Product product,

    /// As the worker wrote it, fractions included.
    required num quantity,

    /// The unit [quantity] counts, and what one held when the line was written. Only sent to a
    /// device that asks with `?units=1`, and absent for the product's own unit.
    @JsonKey(name: 'unit_id', includeIfNull: false) String? unitId,
    @JsonKey(name: 'unit_factor', includeIfNull: false) num? unitFactor,
    String? note,
    NamedRef? sales,
  }) = _POSVisitLine;

  factory POSVisitLine.fromJson(Map<String, dynamic> json) =>
      _$POSVisitLineFromJson(json);
}

/// A billed line this outlet cannot sell now: it stays unpaid, and the cashier is told its name.
@freezed
abstract class POSVisitUnavailable with _$POSVisitUnavailable {
  const factory POSVisitUnavailable({
    @JsonKey(name: 'charge_id') required String chargeId,
    @JsonKey(name: 'product_name') @Default('') String productName,
  }) = _POSVisitUnavailable;

  factory POSVisitUnavailable.fromJson(Map<String, dynamic> json) =>
      _$POSVisitUnavailableFromJson(json);
}

/// One activity item with what is left to pay on it (`GET /pos/activity-items/:id`).
@freezed
abstract class POSActivityItemCharges with _$POSActivityItemCharges {
  @JsonSerializable(explicitToJson: true)
  const factory POSActivityItemCharges({
    required POSActivityItem item,
    @Default(<POSVisitLine>[]) List<POSVisitLine> lines,
    @Default(<POSVisitUnavailable>[]) List<POSVisitUnavailable> unavailable,
  }) = _POSActivityItemCharges;

  factory POSActivityItemCharges.fromJson(Map<String, dynamic> json) =>
      _$POSActivityItemChargesFromJson(json);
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

    /// How many of the product's own unit one [unitId] holds. Sent only for another unit than the
    /// product's own; the server refuses the sale when its own content differs.
    @JsonKey(name: 'unit_factor') num? unitFactor,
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

    /// This line's own salesperson (Komisi Sales). Absent: the line follows the bill's
    /// `sales_id`. Before [serialNumbers], so a line without numbers keeps the payload it had.
    @JsonKey(name: 'sales_id') String? salesId,

    /// The numbers sold on the line. Null: the key is not written (a product without numbers,
    /// or the add-on off). `[]`: written, so the server knows the till knows numbers and the
    /// line has none. Only the add-on fields come after it: the payload of a line without numbers
    /// must stay what it was.
    @JsonKey(name: 'serial_numbers')
    List<POSSerialAssignmentInput>? serialNumbers,

    /// The 1-based place in `items` of the menu this add-on belongs to. Only on an add-on, and
    /// so is [addonTicketMode], the kitchen ticket it prints on.
    @JsonKey(name: 'parent_line_no') int? parentLineNo,
    @JsonKey(name: 'addon_ticket_mode', unknownEnumValue: AddonTicketMode.menu)
    AddonTicketMode? addonTicketMode,

    /// The text choices of a menu, at most 30.
    @JsonKey(name: 'menu_choices') List<MenuChoice>? menuChoices,

    /// The worker's bill this line pays. Absent on a line the cashier rang up.
    @JsonKey(name: 'activity_charge_id') String? activityChargeId,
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

    /// The sales channel of the cart. Absent: the outlet's default channel, else Langsung (an
    /// older device never sends it).
    @JsonKey(name: 'sales_channel_id') String? salesChannelId,

    /// The salesperson of the whole bill (Komisi Sales). Absent: no salesperson. Ignored
    /// while the add-on is off, so the till leaves the key off then.
    @JsonKey(name: 'sales_id') String? salesId,

    /// The activity item the sale is paid for; the server links the sale to it. Absent: none.
    @JsonKey(name: 'activity_item_id') String? activityItemId,

    /// The workers' bills a cashier with the right took off the sale for good. Absent: none.
    @JsonKey(name: 'removed_charge_ids') List<String>? removedChargeIds,

    /// The transaction promotions, in order; the server works out their amounts.
    List<POSAppliedPromotionInput>? promotions,

    /// Promotions taken off and starting discounts changed at the till, for the sale's activity
    /// log (at most 50).
    @JsonKey(name: 'discount_overrides')
    List<POSDiscountOverride>? discountOverrides,

    /// True only when the offline queue sends the sale again and it carries something the server
    /// may drop (numbers, a salesperson, an activity item or its bills): the money is taken, so what the server
    /// cannot take is dropped and reported instead of refusing the sale. Null (never false)
    /// otherwise, so the key stays off the wire.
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
  @JsonSerializable(explicitToJson: true)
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

    /// The names under a receipt's title where its layout does not choose its own. A server that
    /// does not know the setting yet prints the outlet, as a choice this build cannot read does.
    @JsonKey(
      name: 'receipt_name_mode',
      unknownEnumValue: POSReceiptNameMode.outlet,
    )
    @Default(POSReceiptNameMode.outlet)
    POSReceiptNameMode receiptNameMode,

    /// The company's additions to the receipt, by place; empty is the standard receipt.
    @JsonKey(name: 'receipt_layouts', fromJson: _readLayouts)
    @Default(<POSReceiptLayout>[])
    List<POSReceiptLayout> receiptLayouts,
  }) = _POSPreferences;

  factory POSPreferences.fromJson(Map<String, dynamic> json) =>
      _$POSPreferencesFromJson(json);
}

/// A part of the receipt a layout may hide. Every other part is the till's own and cannot be.
@JsonEnum(valueField: 'wire')
enum POSReceiptPart {
  outlet('outlet'),
  cashier('cashier'),
  table('table'),
  queue('queue'),
  itemNote('item_note');

  const POSReceiptPart(this.wire);

  final String wire;
}

/// Where a layout's row is printed: after the sale's header, under each item, or after the payment.
@JsonEnum(valueField: 'wire')
enum POSReceiptSlot {
  top('top'),
  item('item'),
  bottom('bottom');

  const POSReceiptSlot(this.wire);

  final String wire;
}

@JsonEnum(valueField: 'wire')
enum POSReceiptAlign {
  left('left'),
  center('center'),
  right('right');

  const POSReceiptAlign(this.wire);

  final String wire;
}

/// Which names stand under a receipt's title.
@JsonEnum(valueField: 'wire')
enum POSReceiptNameMode {
  outlet('OUTLET'),
  company('COMPANY'),
  both('BOTH');

  const POSReceiptNameMode(this.wire);

  final String wire;
}

/// One extra row of a receipt: [text] with placeholders such as `{sales}`.
@freezed
abstract class POSReceiptRow with _$POSReceiptRow {
  const factory POSReceiptRow({
    required POSReceiptSlot slot,
    required String text,
    @JsonKey(unknownEnumValue: POSReceiptAlign.left)
    @Default(POSReceiptAlign.left)
    POSReceiptAlign align,
    @Default(false) bool bold,
  }) = _POSReceiptRow;

  factory POSReceiptRow.fromJson(Map<String, dynamic> json) =>
      _$POSReceiptRowFromJson(json);
}

/// What a company changes on the receipt at some of its places; no place named is every place.
///
/// The parts that cannot be changed are not in it: a locked part added to the till later prints
/// on receipts already customized.
@freezed
abstract class POSReceiptLayout with _$POSReceiptLayout {
  @JsonSerializable(explicitToJson: true)
  const factory POSReceiptLayout({
    @Default('') String id,
    @Default('') String name,
    @JsonKey(name: 'branch_ids') @Default(<String>[]) List<String> branchIds,
    @JsonKey(name: 'outlet_ids') @Default(<String>[]) List<String> outletIds,
    @JsonKey(fromJson: _readParts)
    @Default(<POSReceiptPart>[])
    List<POSReceiptPart> hidden,

    /// The names printed at these places; null follows [POSPreferences.receiptNameMode].
    @JsonKey(name: 'name_mode', includeIfNull: false, fromJson: _readNameMode)
    POSReceiptNameMode? nameMode,
    @JsonKey(fromJson: _readRows)
    @Default(<POSReceiptRow>[])
    List<POSReceiptRow> rows,
  }) = _POSReceiptLayout;

  factory POSReceiptLayout.fromJson(Map<String, dynamic> json) =>
      _$POSReceiptLayoutFromJson(json);
}

List<POSReceiptLayout> _readLayouts(Object? json) =>
    _readable(json, POSReceiptLayout.fromJson);

List<POSReceiptRow> _readRows(Object? json) =>
    _readable(json, POSReceiptRow.fromJson);

List<POSReceiptPart> _readParts(Object? json) => [
  if (json is List)
    for (final part in POSReceiptPart.values)
      if (json.contains(part.wire)) part,
];

/// Empty and absent both follow the company's setting; a choice this build cannot read does not, it
/// is the outlet, so the two tills print the same.
POSReceiptNameMode? _readNameMode(Object? json) => json == null || json == ''
    ? null
    : POSReceiptNameMode.values.where((m) => m.wire == json).firstOrNull ??
          POSReceiptNameMode.outlet;

/// The entries of [json] this build can read. One it cannot (a newer server's) is left out alone:
/// a receipt setting must never keep the till from opening.
List<T> _readable<T extends Object>(
  Object? json,
  T Function(Map<String, dynamic>) read,
) {
  T? readOrNull(Object? entry) {
    if (entry is! Map<String, dynamic>) return null;
    try {
      return read(entry);
    } on Object {
      return null;
    }
  }

  return [
    if (json is List)
      for (final entry in json) ?readOrNull(entry),
  ];
}

/// The company's receipt logo already turned into printer dots for one paper width.
///
/// Ported from `POSReceiptLogo` in `packages/types/src/pos.ts`. [escpos] is the complete command
/// (centring included) to paste after the ticket start; [png] is the same 1-bit picture, one pixel
/// per dot, for the Windows driver route. Both are base64. [version] changes whenever the file, the
/// columns or the server's renderer change.
@freezed
abstract class POSReceiptLogo with _$POSReceiptLogo {
  const factory POSReceiptLogo({
    required String version,
    required int columns,
    required int width,
    required int height,
    required String escpos,
    required String png,
  }) = _POSReceiptLogo;

  factory POSReceiptLogo.fromJson(Map<String, dynamic> json) =>
      _$POSReceiptLogoFromJson(json);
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
    /// The method's code, sent as it is: the server accepts every code it ever offered, so
    /// a sale queued on an older list still goes through.
    required String method,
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
/// `POSQuickCustomerDTO` in the server (`dto/pos.go`): who they are, how to reach them, and the
/// contact attributes the company made required. Terms, accounts and addresses stay on the
/// contact page. Empty fields are left out, not sent as `null`: the server validates them
/// `omitempty`.
@freezed
abstract class POSQuickCustomerDTO with _$POSQuickCustomerDTO {
  @JsonSerializable(includeIfNull: false)
  const factory POSQuickCustomerDTO({
    required String name,
    String? phone,
    String? email,

    /// The answers to the company's contact attributes by field key
    /// (`formEntryPayload` in `pn_pos`). Null when none were asked or given.
    Map<String, Object?>? attributes,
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

    /// Of the product's own unit. Null when the cashier left it empty.
    String? barcode,
  }) = _POSQuickProductDTO;

  factory POSQuickProductDTO.fromJson(Map<String, dynamic> json) =>
      _$POSQuickProductDTOFromJson(json);
}

/// One page of the products a till keeps to find a scanned code offline
/// (`GET /pos/catalog?version=&after=`): rows of the product list that are active and for sale, in
/// id order.
@freezed
abstract class POSCatalogResponse with _$POSCatalogResponse {
  @JsonSerializable(explicitToJson: true)
  const factory POSCatalogResponse({
    /// Keep the version of the first page: it is read before the products, so a change made while
    /// the pages are read gives another version on the next read.
    @Default('') String version,

    /// True when the version sent is still the current one; [products] is then empty.
    @Default(false) bool unchanged,
    @Default(<Product>[]) List<Product> products,

    /// The `after` of the next page, null on the last one.
    String? next,
    @JsonKey(name: 'synced_at') @Default('') String syncedAt,
  }) = _POSCatalogResponse;

  factory POSCatalogResponse.fromJson(Map<String, dynamic> json) =>
      _$POSCatalogResponseFromJson(json);
}
