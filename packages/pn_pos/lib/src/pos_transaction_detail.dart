/*
 * Copyright (c) Portalnesia - All Rights Reserved
 * Unauthorized copying of this file, via any medium is strictly prohibited
 * Proprietary and confidential
 * Written by Putu Aditya <aditya@portalnesia.com>
 */

import 'package:freezed_annotation/freezed_annotation.dart';
import 'package:pn_types/src/master_data.dart';
import 'package:pn_types/src/pos.dart' show POSActivityItem;

import 'js_compat.dart' show orAbsent;
import 'pos_promotion.dart' show CartPricing, PricingCustomer;

part 'pos_transaction_detail.freezed.dart';

/// Everything about the sale that is not a line item: who it is for, and what the kitchen or
/// the floor needs to know about it.
///
/// Four plain strings and one nullable name. **Not** a nullable
/// pair, and **not** an enum: `''` is the source's "nothing here", and the reason it is a
/// string rather than `null` is that the cashier types into these fields one character at a
/// time.
///
/// `freezed` for the three questions `.claude/rules/patterns.md` §2a.5 asks. It is **copied**
/// on every keystroke (`copyWith`), **compared** (a test asserts a detail that changed one
/// field is a different detail, which is how the screen knows to rebuild), and the empty value
/// is a default rather than a hand-written constant. It is **not** serialized: nothing here
/// reaches the wire, because `buildCheckoutPayload` takes the four strings and owns the rule
/// about which of them may be sent (`pn_pos/src/pos_checkout.dart`).
@freezed
abstract class TransactionDetail with _$TransactionDetail {
  const factory TransactionDetail({
    /// The picked customer, or `''` for none. The source's `customerId: ''`.
    @Default('') String customerId,

    /// The name behind [customerId], carried along so the cart's summary row can name the
    /// customer without a second lookup.
    ///
    /// Null and `''` are not the same answer, and the source says why: a row that stayed silent
    /// for an id it holds would read "no detail yet" for a sale that has a customer on it. The
    /// till never attaches an id without a name today (see [shownCustomerName]), so null is what
    /// this carries in practice; the distinction is kept because it is the source's, and because
    /// the held-basket path in C7 is what will produce the other one.
    String? customerName,

    /// The free note that prints on the receipt, not the customer's own record.
    @Default('') String customerMemo,

    /// Only shown when the outlet asks for it (`POSPreferences.showTableNumber`).
    @Default('') String tableNumber,

    /// Only shown when the outlet asks for it (`POSPreferences.showQueueNumber`).
    @Default('') String queueNumber,

    /// The customer's sales categories and own discount, read from the contact when it is
    /// picked, so the till can price for them offline (`plan/promo-diskon`). `''` is Umum.
    @Default('') String customerPriceCategoryId,
    @Default('') String customerDiscountCategoryId,
    String? customerDiscountFormula,

    /// The sales channel the cashier picked. `''` is the outlet's default channel, which is
    /// where every sale starts and how a basket held before channels reads;
    /// [effectiveSalesChannelId] resolves it. The customer does not carry it: picking another
    /// customer keeps the channel ([withCustomerOf]).
    @Default('') String salesChannelId,

    /// The salesperson of the whole bill (Komisi Sales); `''` is none. Lines without one
    /// of their own are booked to them. [salesName] is carried like [customerName], so the
    /// summary row names them without a second read.
    @Default('') String salesId,
    String? salesName,

    /// The activity item the sale is paid for; `''` is none. [activityItemLabel] is the text the
    /// cart shows for it, null when only the id is known.
    @Default('') String activityItemId,
    String? activityItemLabel,
  }) = _TransactionDetail;

  const TransactionDetail._();

  /// The customer [contact] as a picker row: its id, name and pricing.
  factory TransactionDetail.fromContact(Contact contact) => TransactionDetail(
        customerId: contact.id,
        customerName: contact.name,
        customerPriceCategoryId: contact.priceCategoryId ?? '',
        customerDiscountCategoryId: contact.discountCategoryId ?? '',
        customerDiscountFormula: contact.defaultDiscountFormula,
      );

  /// What the price resolver needs of the customer; a walk-in sale prices as Umum.
  PricingCustomer get pricingCustomer => PricingCustomer(
        priceCategoryId: customerPriceCategoryId,
        discountCategoryId: customerDiscountCategoryId,
        defaultDiscountFormula: customerDiscountFormula,
      );

  /// Nothing filled in. What a fresh transaction starts from, and what `resetCart` writes back.
  static const empty = TransactionDetail();

  /// What the summary row shows for the customer, or null when no customer is attached.
  ///
  /// An empty string is a customer whose name is not known yet, and it is deliberately **not**
  /// the same as null. Nothing in the till produces that today: the picker always sends the name
  /// it has, and the one path that carries an id without one (a basket resumed from the held
  /// list, where the source resolves the name back from the picker's own list) belongs to C7,
  /// which is blocked by G2. The rule is kept rather than collapsed to `customerName`, because
  /// collapsing it is exactly the change C7 would have to undo.
  String? get shownCustomerName =>
      customerId.isEmpty ? null : (customerName ?? '');

  /// The table number to show, or null when there is none.
  ///
  /// **Not trimmed, matching the source.** `detail.tableNumber &&` in JavaScript is true for a
  /// string of spaces, so the source shows them. Trimming belongs to `buildCheckoutPayload`,
  /// which answers a different question (what the server is sent) and trims there.
  String? get shownTableNumber => tableNumber.isEmpty ? null : tableNumber;

  /// The queue number to show, or null when there is none. Not trimmed, as
  /// [shownTableNumber].
  String? get shownQueueNumber => queueNumber.isEmpty ? null : queueNumber;

  /// The note to show, or null when there is none. Not trimmed, as [shownTableNumber].
  String? get shownMemo => customerMemo.isEmpty ? null : customerMemo;

  /// Whether the summary row has anything to say. When it does not, the row offers to add a
  /// detail instead of showing one.
  bool get hasAnything =>
      customerId.isNotEmpty ||
      tableNumber.isNotEmpty ||
      queueNumber.isNotEmpty ||
      customerMemo.isNotEmpty;

  /// What the summary row prints for the customer and for the note, after the owner's rule
  /// about where the note goes (2026-09-21).
  ///
  /// The note is folded into the customer's parentheses for the company's **default** customer,
  /// and stands on its own row for any other. The default is a shared walk-in record ("UMUM"),
  /// so the note is what tells one of its sales from another; a customer the cashier picked by
  /// name is already identified by that name, and hanging the note off it reads as part of the
  /// name.
  ///
  /// Either way the note is printed **once**: folded, or on its own, never both and never
  /// neither. It is folded only when there is a name to fold it into, because folding it into
  /// nothing would drop it.
  ///
  /// **`''` is not a name.** An id whose name is not known yet ([shownCustomerName] is `''`)
  /// must not fold, or the row would read `" (meja 4)"` as if the note were the customer. The
  /// source's own guard is `detail.customerName &&`, and `''` is falsy in JavaScript
  /// (`.claude/rules/patterns.md` §1.1).
  ///
  /// Nothing here is trimmed, matching [shownMemo] and the source's `detail.notes &&`.
  ({String? customer, String? memo}) summaryTexts({
    required bool isDefaultCustomer,
  }) {
    final name = shownCustomerName;
    final memo = shownMemo;
    final foldable = name != null && name.isNotEmpty;
    if (isDefaultCustomer && foldable && memo != null) {
      return (customer: '$name ($memo)', memo: null);
    }
    return (customer: name, memo: memo);
  }

  /// Puts the customer of [picked] on the sale, with its pricing: another customer's categories
  /// never stay behind on a sale that changed hands.
  ///
  /// The name comes with it, null when the picker does not know the id, so a stale name can
  /// never sit next to a different customer's id. This is the only way to change the customer:
  /// a setter that took the id and name alone would leave the old customer's pricing behind.
  TransactionDetail withCustomerOf(TransactionDetail picked) => copyWith(
        customerId: picked.customerId,
        customerName: picked.customerName,
        customerPriceCategoryId: picked.customerPriceCategoryId,
        customerDiscountCategoryId: picked.customerDiscountCategoryId,
        customerDiscountFormula: picked.customerDiscountFormula,
      );

  /// Puts an activity item on the sale: its customer replaces the one on the sale (the default
  /// customer included, with the pricing that came with it), and its salesperson is taken while
  /// Komisi Sales is on ([salesOn]). An item that names no customer leaves the sale's own.
  ///
  /// The new customer prices as Umum until their contact is read: the item does not carry it.
  TransactionDetail withActivityItem(
    ActivityItemForSale item, {
    required bool salesOn,
  }) {
    var next = copyWith(
      activityItemId: item.itemId,
      activityItemLabel: item.label,
    );
    if (item.customer case final customer?) {
      next = next.withCustomerOf(
        TransactionDetail(
          customerId: customer.id,
          customerName: customer.name,
        ),
      );
    }
    if (item.sales case final sales? when salesOn) {
      next = next.copyWith(salesId: sales.id, salesName: sales.name);
    }
    return next;
  }

  /// Takes the activity item off the sale; the customer and salesperson it brought stay.
  TransactionDetail withoutActivityItem() =>
      copyWith(activityItemId: '', activityItemLabel: null);
}

/// What the till takes from an activity item it was picked from. Ported from
/// `ActivityItemForSale` in `pos-transaction-detail.ts`.
@freezed
abstract class ActivityItemForSale with _$ActivityItemForSale {
  const factory ActivityItemForSale({
    required String itemId,

    /// Type, date and time in one line, already in the cashier's language.
    required String label,
    ({String id, String name})? customer,
    ({String id, String? name})? sales,
  }) = _ActivityItemForSale;

  /// [row] of the picker. The caller words the date and time, since this package has no locale;
  /// an empty or absent part leaves the label.
  factory ActivityItemForSale.of(
    POSActivityItem row, {
    required String dateText,
    String? timeText,
  }) {
    final customer = row.customer;
    final sales = row.sales;
    return ActivityItemForSale(
      itemId: row.id,
      label: [
        for (final part in [row.typeName, dateText, timeText])
          if (part != null && part.isNotEmpty) part,
      ].join(' · '),
      customer:
          customer == null ? null : (id: customer.id, name: customer.name),
      sales: sales == null ? null : (id: sales.id, name: sales.name),
    );
  }
}

/// The channel the cart is priced and sold on: the one picked, else the outlet's default from
/// the sync. `''` while customer pricing is off (or the sync carries no channels): the cart then
/// prices with the rows made for every channel and the sale sends no channel, as before.
String effectiveSalesChannelId(
  TransactionDetail detail,
  CartPricing? pricing,
) {
  if (pricing == null) return '';
  return detail.salesChannelId.isNotEmpty
      ? detail.salesChannelId
      : pricing.defaultSalesChannelId;
}

/// The name the cart header marks the sale with: the channel's while it is not the outlet's
/// default, `''` on the default (where every sale starts, so a mark there would be noise) and
/// while customer pricing is off. A channel the sync no longer names is `''` too, rather than a
/// bare id.
String nonDefaultSalesChannelName(
  TransactionDetail detail,
  CartPricing? pricing,
) {
  final id = effectiveSalesChannelId(detail, pricing);
  if (pricing == null || id.isEmpty || id == pricing.defaultSalesChannelId) {
    return '';
  }
  return pricing.channelNames[id] ?? '';
}

/// The channel in the shape a held basket stores it: only when picked, so absent reads as the
/// outlet default.
String? heldSalesChannel(TransactionDetail detail) =>
    detail.salesChannelId.isEmpty ? null : detail.salesChannelId;

/// The bill's salesperson in the shape a held basket stores it: only while one is picked,
/// with the name left out when it is not known (or empty), so a basket held before
/// salespeople reads as having none.
///
/// Ported from `heldSales` in `pos-transaction-detail.ts` @ 7b014eb6. A name behind an
/// empty id is not a salesperson.
({String? salesId, String? salesName}) heldSales(TransactionDetail detail) {
  if (detail.salesId.isEmpty) return (salesId: null, salesName: null);
  final name = detail.salesName;
  return (
    salesId: detail.salesId,
    salesName: (name == null || name.isEmpty) ? null : name,
  );
}

/// The activity item in the shape a held basket stores it: only while one is on the sale, with
/// the label left out when it is not known. Ported from `heldActivityItem`.
({String? id, String? label}) heldActivityItem(TransactionDetail detail) {
  if (detail.activityItemId.isEmpty) return (id: null, label: null);
  return (
    id: detail.activityItemId,
    label: orAbsent(detail.activityItemLabel),
  );
}

/// What a resumed basket puts back on the sale; a basket held before activity items has none, and
/// a label with no id is no item. Ported from `activityFromHeld`.
({String id, String? label}) activityFromHeld(String? id, String? label) =>
    id == null || id.isEmpty ? (id: '', label: null) : (id: id, label: label);

/// Whether the transaction detail shows the channel picker, and whether the cashier may change
/// it: shown only with customer pricing on and more than one channel to choose from; locked on
/// the channel the sale has without `sales.sales_channel.override` (owners pass any permission
/// check).
({bool show, bool locked}) salesChannelPicker(
  CartPricing? pricing, {
  required bool canOverride,
}) {
  final show = pricing != null && pricing.salesChannels.length > 1;
  return (show: show, locked: !show || !canOverride);
}
