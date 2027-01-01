/*
 * Copyright (c) Portalnesia - All Rights Reserved
 * Unauthorized copying of this file, via any medium is strictly prohibited
 * Proprietary and confidential
 * Written by Putu Aditya <aditya@portalnesia.com>
 */

// ignore_for_file: invalid_annotation_target (freezed reads json_serializable's options from the factory constructor, which is the pattern its docs prescribe)

import 'package:freezed_annotation/freezed_annotation.dart';
import 'package:pn_types/src/pos.dart';
import 'package:pn_types/src/tenant.dart';

import 'js_compat.dart';
import 'pos_bill.dart';
import 'pos_calculations.dart';
import 'pos_cart.dart';
import 'pos_checkout.dart';
import 'pos_promotion.dart';
import 'pos_tender.dart';

part 'pos_pending_sale.freezed.dart';
part 'pos_pending_sale.g.dart';

/// Where a queued sale stands.
///
/// Ported from `PendingSaleStatus` in
/// `finnesia-monorepo/apps/web/src/lib/pos-offline-queue.ts`.
///
/// An enum with a wire value rather than a plain string: the value is stored in a `TEXT` column and filtered on by a query, so a rename of
/// the Dart case must not silently change what the database holds. [tryParse] answers `null`
/// for a value it does not know — deliberately **not** a default, because a row whose status
/// is unreadable is a row this app cannot act on, and the queue's contract is to throw rather
/// than to treat it as pending (`plan/offline-queue/README.md` §4.1).
enum PendingSaleStatus {
  /// Not known to be recorded on the server. The drain loop sends these, in order.
  pending('pending'),

  /// The server understood the request and refused it. Replaying it verbatim can only fail
  /// again, so it waits for the cashier to retry or discard it.
  failed('failed');

  const PendingSaleStatus(this.wire);

  /// The exact string the database holds.
  final String wire;

  /// Returns `null` for a value this build does not know.
  static PendingSaleStatus? tryParse(String wire) {
    for (final s in PendingSaleStatus.values) {
      if (s.wire == wire) return s;
    }
    return null;
  }
}

@freezed
abstract class PendingShiftScope with _$PendingShiftScope {
  const factory PendingShiftScope({
    required String shiftId,
    required String cashierId,
  }) = _PendingShiftScope;
}

PendingShiftScope? pendingShiftScope(
  OutletShiftMode? mode,
  String? shiftId,
  String? cashierId,
) =>
    mode == OutletShiftMode.perCashier &&
            shiftId != null &&
            shiftId.isNotEmpty &&
            cashierId != null &&
            cashierId.isNotEmpty
        ? PendingShiftScope(shiftId: shiftId, cashierId: cashierId)
        : null;

/// One payment as the temporary receipt prints it.
///
/// **Not a type of its own.** `payload.payments` already holds the same list in the shape the
/// receipt formatter reads (`method`, `amount`), so the receipt carries no second copy: two
/// copies can disagree about how much money changed hands.
///
/// ## What the receipt holds that the payload does not
///
/// The payload is what the server is asked to record. The printed proof also needs the outlet's
/// and the cashier's **names** and the goods' **names**, none of which is a checkout field. See
/// `plan/offline-queue/README.md` §4.2.
///
/// The goods are [SalesInvoiceItem] — the wire type `pn_types` already owns, and the one
/// `invoiceItemsOf` already maps into what the formatter reads. So the
/// printed bytes for a queued sale come from the same code path as for a recorded one, rather
/// than from a second receipt builder that would drift from it.
@freezed
abstract class PendingSaleReceipt with _$PendingSaleReceipt {
  @JsonSerializable(explicitToJson: true)
  const factory PendingSaleReceipt({
    /// Null when the outlet's name was not known at the till. Printed only when present,
    /// matching `formatReceiptEscPos`.
    String? outletName,
    String? cashierName,
    required num subtotal,

    /// The whole sale's discount, as the server's `discount_amount` holds it: the transaction
    /// promotions plus the cashier's bill discount. The receipt splits it again
    /// (`posReceiptBill`). An entry queued before promotions holds the bill discount alone, which
    /// is the same figure.
    required num discountAmount,

    /// The percentage the bill discount was, 0 for a flat amount. A receipt queued by an
    /// older build has none, which reads as 0.
    @Default(0) num discountPercent,
    required num taxAmount,
    required num grandTotal,
    required num tenderedAmount,
    required num changeAmount,
    required List<SalesInvoiceItem> items,

    /// What the transaction promotions took off; null on a sale without them and on an entry
    /// queued by an older build, whose JSON has no such key.
    num? promotionDiscountAmount,

    /// The transaction promotions, by name, in their order, for the temporary receipt.
    List<SalesInvoicePromotion>? promotions,

    /// The customer the cashier picked, for the queue to list. Null when nobody was picked.
    String? customerName,

    /// Who the server will book the sale to, for a receipt layout: the customer picked, else the
    /// company's default one. Null when its name was never read.
    String? soldToName,
    String? salesChannelName,
  }) = _PendingSaleReceipt;

  factory PendingSaleReceipt.fromJson(Map<String, dynamic> json) =>
      _$PendingSaleReceiptFromJson(json);
}

/// A sale the till has taken money for and the server has not confirmed.
///
/// Ported from `PendingSale` in `finnesia-monorepo/apps/web/src/lib/pos-offline-queue.ts`,
/// with the storage reshaped: the web app keeps one JSON blob per company in
/// `localStorage`, and this keeps one row per sale in SQLite
/// (`plan/offline-queue/README.md` §4.2). The fields are the same ones, plus the ones the
/// web app had no room for.
///
/// ## What is **not** in [payload]
///
/// [clientRef], [paidAt] and [shiftId] live in their own columns and are stamped onto the
/// payload only on the way out ([toCheckoutPayload]). Writing them twice would mean two
/// values that can disagree, and the one the server dedupes on is the one that must not.
///
/// ## Why `freezed` and `json_serializable`
///
/// All three questions `.claude/rules/patterns.md` §2a.5 asks: it is **compared** (a test
/// asserts a retry changed one field), **copied** (`copyWith` on mark-failed and retry), and
/// **serialized** (the store keeps it as JSON text). Hand-writing that is what §2a forbids.
@freezed
abstract class PendingSale with _$PendingSale {
  // `explicitToJson`: without it `payload` and `receipt` stay objects, and `jsonEncode` — which
  // is what the store does with this — would fail on them.
  @JsonSerializable(explicitToJson: true)
  const factory PendingSale({
    /// The idempotency key. The server looks a sale up by `(company, client_ref)` before
    /// creating one, which is what makes a retry safe. Unique in the database, not just in
    /// this list.
    required String clientRef,

    /// The tenant. Carried per row rather than taken from the session at send time: the
    /// queue outlives a sign-out, and a device re-paired to another tenant must not post the
    /// previous one's sales.
    required String companyId,
    required String outletId,

    /// **Who typed it**, not who sends it. The server attributes the sale to whoever is
    /// authenticated at send time and does not accept this field, so it is the only record
    /// of the cashier who actually took the money (`plan/offline-queue/findings.md` F4).
    required String cashierId,

    /// The shift the sale was rung up under, or null when the company runs without shifts.
    String? shiftId,
    required PendingSaleStatus status,

    /// The server's own sentence when it refused, so the panel can show what to fix.
    String? error,

    /// The tablet's clock when the money was taken, RFC 3339. Sent on retries only: the
    /// first attempt leaves it to the server, because a tablet clock more than five minutes
    /// ahead is refused outright (`findings.md` F2, README D-Q5).
    required String paidAt,

    /// When the entry was written, RFC 3339.
    required String createdAt,

    /// How many times a send has failed without a definite answer. Shown in the panel so a
    /// sale that keeps failing is visible rather than silently retrying forever.
    @Default(0) int attempts,

    /// The checkout payload, without the three fields above. See the class doc.
    required POSCheckoutDTO payload,

    /// What the temporary receipt prints. See [PendingSaleReceipt].
    required PendingSaleReceipt receipt,
  }) = _PendingSale;

  factory PendingSale.fromJson(Map<String, dynamic> json) =>
      _$PendingSaleFromJson(json);
}

/// How a queued sale reads on the tablet, next to what is sent for it.
extension PendingSalePayments on PendingSale {
  /// The payments as the server will record them: without the change ([settledTenders]).
  List<POSTenderDTO> get recordedPayments =>
      settledTenders(payload.payments, receipt.grandTotal);
}

/// The checkout payload to post for [sale].
///
/// Ported from `toCheckoutPayload` in
/// `finnesia-monorepo/apps/web/src/hooks/use-pos-sync.ts`.
///
/// The payload is built by **replacing** the three fields that live in columns rather than by
/// merging them in, so the row's own values are always the ones that go out. `client_ref` and
/// `paid_at` are what the server dedupes on; a stale copy inside the stored JSON would be a
/// second source of truth for the one value that must not be wrong.
///
/// ## `shift_id`
///
/// Sent **only when it is the shift that is open now**. A sale rung up against a shift that
/// has since closed cannot be posted to it — the server refuses to write into a closed
/// financial period — so dropping the id lets `resolveCheckoutShift` attach the sale to the
/// shift that is open now, opening one if the company runs without shifts. Keeping a stale id
/// is what used to fail these syncs permanently (`findings.md` F3).
///
/// ## Why the optional strings go through [orAbsent]
///
/// The source writes `if (sale.customer_id) payload.customer_id = ...`, and JavaScript treats
/// `''` as falsy (`.claude/rules/patterns.md` §1.1). The DTO writes a `''` as `''`, and
/// `customer_id: ''` is a customer that does not exist — the checkout is refused **after** the
/// money has been taken. `buildCheckoutPayload` closes that door on the way in; this closes it
/// on the way out, for an entry written by an older build.
///
/// `discount_amount` is **not** passed through it: the source checks `!== undefined`, so a
/// zero discount is a stated discount and is sent. The two checks differ on purpose.
///
/// ## `from_queue`
///
/// Only this sender says so, and only for a sale that carries serial numbers (a line with the
/// `serial_numbers` key, an empty list included), a salesperson (header or any line), an activity
/// item (the link is dropped and said in `activity_link_warning`) or a visit charge it pays or
/// removes (one another till took meanwhile is said there too): the server then drops a number it cannot take instead of refusing a sale whose goods
/// already left the shop, reports it in `serial_warnings`, and books a salesperson it no
/// longer knows or has since deactivated instead of refusing the sale. Any other sale
/// posts exactly as before, without the key (null, never false). `''` never counts: an
/// older entry may carry it, and the header is dropped by [orAbsent] below.
POSCheckoutDTO toCheckoutPayload(PendingSale sale, {String? openShiftId}) {
  final payload = sale.payload;
  final shiftId = sale.shiftId;
  final numbered = payload.items.any((i) => i.serialNumbers != null);
  final hasSales = orAbsent(payload.salesId) != null ||
      payload.items.any((i) => i.salesId != null && i.salesId!.isNotEmpty);
  final activityItemId = orAbsent(payload.activityItemId);
  final hasVisit = activityItemId != null ||
      (payload.removedChargeIds ?? const []).isNotEmpty ||
      payload.items.any((i) => orAbsent(i.activityChargeId) != null);
  return payload.copyWith(
    clientRef: sale.clientRef,
    paidAt: sale.paidAt,
    shiftId: shiftId != null && shiftId == openShiftId ? shiftId : null,
    customerId: orAbsent(payload.customerId),
    salesId: orAbsent(payload.salesId),
    tableNumber: orAbsent(payload.tableNumber),
    queueNumber: orAbsent(payload.queueNumber),
    notes: orAbsent(payload.notes),
    activityItemId: activityItemId,
    fromQueue: numbered || hasSales || hasVisit ? true : null,
  );
}

/// Whether a failed send is **final**: the server understood the request and refused it.
///
/// Ported from `isFinalError` in `use-pos-sync.ts`.
///
/// A 4xx is validation, stock or a closed period: replaying it verbatim can only fail again,
/// so the sale is parked as `failed` for the cashier to retry or discard. Anything else — no
/// answer, a 5xx, or a 2xx this app could not read — may have been recorded, so the sale stays
/// `pending` and the next pass tries again.
///
/// A status rather than an `ApiError` because the caller in `apps/pos` translates its own
/// failure types into one number, and because the rule is about the number: a 4xx means the
/// same thing whichever endpoint answered.
bool isFinalError(int status) => status >= 400 && status < 500;

/// Builds the queue entry for a sale the till has just taken money for.
///
/// Step 1 of `plan/offline-queue/README.md` §3: the till confirms payment, and **before**
/// anything is sent the sale is written down. The web app has no equivalent — it keeps a sale
/// only after a send failed, which loses one when the app dies mid-request.
///
/// ## Why this is one function rather than two (payload + receipt)
///
/// The payload is what the server is asked to record; the receipt is what the customer is
/// handed. They are built from **the same** lines and the same payments in the same call,
/// because building them apart is how the printed slip and the recorded sale start to disagree
/// about what was sold.
///
/// ## What it deliberately does not do
///
/// It does not write anything and it does not send anything: the store's `enqueue` and the
/// transport are the caller's. It also does not choose `clientRef` — the ref is
/// `CheckoutService`'s, because only it knows whether this basket has already been sent under
/// one.
///
/// [now] is injected rather than read from the clock: it becomes `paid_at`, which the server
/// validates against its own clock (`findings.md` F2), so a test that used the wall clock would
/// produce a different sale every time it ran.
///
/// The four optional strings are **nullable**, matching `TransactionDetail` at the till, and an
/// empty or absent one is left out of the payload by `buildCheckoutPayload`: `customer_id: ''`
/// is a customer that does not exist, and the checkout is refused **after** the money has been
/// taken (`pos_checkout.dart`).
PendingSale buildPendingSale({
  required String clientRef,
  required String companyId,
  required String outletId,
  required String cashierId,
  required String? shiftId,
  required String transactionDate,
  required List<CartLine> lines,
  required List<POSTenderDTO> payments,
  required num discountAmount,

  /// The whole-bill discount percentage, 0 when it is a flat [discountAmount]. A percent wins
  /// and is turned into rupiah by [resolveBillDiscount], rounded as the server rounds it, so the
  /// temporary receipt shows the figure the sale will post for.
  num discountPercent = 0,
  POSPreferences? preferences,
  String? customerId,
  String? notes,
  String? tableNumber,
  String? queueNumber,
  String? outletName,
  String? cashierName,
  String? customerName,

  /// The name the receipt gives the customer; see [PendingSaleReceipt.soldToName].
  String? soldToName,
  String? salesChannelName,
  DateTime? now,

  /// The transaction promotions the cart landed, in order; queued so the replay posts them.
  List<AppliedTransactionPromo> transactionPromotions = const [],

  /// Promotions taken off and starting discounts changed at the till; queued for the same
  /// reason.
  List<CartDiscountOverride> discountOverrides = const [],

  /// Whether the serial number add-on is on at this till; see `buildCheckoutPayload`. The numbers
  /// are queued inside the payload's lines, so the replay posts them.
  bool serials = true,

  /// The cart's sales channel; see `buildCheckoutPayload`. Queued inside the payload, so the
  /// replay posts the channel the sale was rung up on.
  String salesChannelId = '',

  /// The bill's salesperson; see `buildCheckoutPayload`. Queued inside the payload, so the
  /// replay posts the sale it was rung up with.
  String? salesId,

  /// Their name, for the temporary receipt.
  String? salesName,

  /// Whether the sales commission add-on is on at this till; see `buildCheckoutPayload`.
  bool salesCommission = false,

  /// The activity item on the sale; see `buildCheckoutPayload`. Queued inside the payload, so the
  /// replay links the sale to it.
  String? activityItemId,

  /// The visit charges the cashier removed; see `buildCheckoutPayload`. Queued like the item, so
  /// the replay deletes them.
  List<String> removedChargeIds = const [],
}) {
  final at = (now ?? DateTime.now()).toUtc().toIso8601String();
  final tendered = _tendered(payments);
  // The figures the cart shows, from the same function (`summarizeCart`): the transaction
  // promotions come off first, the cashier's bill discount after them (a percent from the lines
  // no exclusive promotion holds, a flat amount capped at what is left), and no bill discount at
  // all when every line is exclusive. The bill discount comes off the total exactly as the
  // server computes it (`pos_service.go:1395`); the receipt has to show the figure the customer
  // will be charged, so it comes from the same maths rather than a second formula.
  final summary = summarizeCart(
    lines,
    transactionPromotions,
    BillDiscount(percent: discountPercent, amount: discountAmount),
    preferences,
  );
  final bill = summary.bill;
  final payable = summary.grandTotal;
  // The slip's figures from the same summary, by the function the bill uses too
  // (`cartReceiptFigures`): what was sold, what came off and what is owed print alike on both.
  final figures = cartReceiptFigures(
    lines: lines,
    transactionPromotions: transactionPromotions,
    summary: summary,
    preferences: preferences,
    serials: serials,
    salesCommission: salesCommission,
    salesId: salesId,
    salesName: salesName,
  );

  return PendingSale(
    clientRef: clientRef,
    companyId: companyId,
    outletId: outletId,
    cashierId: cashierId,
    shiftId: shiftId,
    status: PendingSaleStatus.pending,
    paidAt: at,
    createdAt: at,
    // `shiftId` is passed to `buildCheckoutPayload` as null on purpose: it lives in its own
    // column, and `toCheckoutPayload` stamps the column's value onto the payload on the way
    // out. Two copies could disagree about the shift the sale landed in.
    payload: buildCheckoutPayload(
      shiftId: null,
      outletId: outletId,
      customerId: customerId ?? '',
      notes: notes ?? '',
      tableNumber: tableNumber ?? '',
      queueNumber: queueNumber ?? '',
      // What the summary resolved, not what was asked: a flat discount above what the
      // promotions leave is capped, and an all-exclusive basket sends none.
      discountAmount: bill.amount,
      discountPercent: bill.percent,
      transactionDate: transactionDate,
      lines: lines,
      payments: payments,
      preferences: preferences,
      transactionPromotions: transactionPromotions,
      discountOverrides: discountOverrides,
      serials: serials,
      salesChannelId: salesChannelId,
      salesId: salesId,
      salesCommission: salesCommission,
      activityItemId: activityItemId,
      removedChargeIds: removedChargeIds,
    ),
    receipt: PendingSaleReceipt(
      outletName: outletName,
      cashierName: cashierName,
      subtotal: figures.subtotal,
      discountAmount: figures.discountAmount,
      discountPercent: figures.discountPercent,
      taxAmount: figures.taxAmount,
      grandTotal: figures.grandTotal,
      // Across every payment, not the cash row: a split bill's change is still the drawer's.
      tenderedAmount: tendered,
      changeAmount: calcChange(tendered, payable),
      // The goods, with their names. A sale that has not been sent has no server record to
      // print from, so this copy is the only proof the customer gets (README D-Q3).
      items: figures.items,
      promotionDiscountAmount: figures.promotionDiscountAmount,
      promotions: figures.promotions,
      customerName: orAbsent(customerName),
      soldToName: orAbsent(soldToName),
      salesChannelName: orAbsent(salesChannelName),
    ),
  );
}

/// What the customer handed over, across every payment.
num _tendered(List<POSTenderDTO> payments) {
  num total = 0;
  for (final payment in payments) {
    total += payment.amount.isFinite ? payment.amount : 0;
  }
  return total;
}
