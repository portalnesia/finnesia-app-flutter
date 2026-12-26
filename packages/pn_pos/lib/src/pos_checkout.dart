/*
 * Copyright (c) Portalnesia - All Rights Reserved
 * Unauthorized copying of this file, via any medium is strictly prohibited
 * Proprietary and confidential
 * Written by Putu Aditya <aditya@portalnesia.com>
 */

import 'package:pn_types/src/pos.dart';

import 'js_compat.dart';
import 'pos_cart.dart';
import 'pos_promotion.dart';

/// Turns what is on the till screen into the payload `pos.sales.checkout` takes.
///
/// A function of its own for one reason that is not style: an optional field sent as
/// an empty string is not "absent" to the API. `customer_id: ''` is a customer that does not
/// exist, `table_number: ''` is a table nobody named, and the checkout is refused **after**
/// the cashier has taken the money. That rule is worth a test, and a test needs a function.
///
/// The JavaScript it replaces is `x || undefined`, and the two differ in ways that decide
/// whether a field is sent:
///
/// | Field | Source | Here |
/// | ----- | ------ | ---- |
/// | [shiftId], [customerId] | `x \|\| undefined`: `''` and `null` are absent, `'  '` is sent | `null` or empty is absent, **not trimmed** |
/// | [notes], [tableNumber], [queueNumber] | `x.trim() \|\| undefined` | trimmed, then empty is absent |
/// | [discountAmount] | `x \|\| undefined`: `0` and `NaN` are absent | `0` or NaN is absent |
///
/// `trim()` is not the same in the two languages for one code point: Dart also strips U+0085
/// (next line) and JavaScript does not. A cashier cannot type it and a scanner does not send
/// it, so it is recorded (`provenance.md`) and not handled.
///
/// There is no `client_ref` here, and the source has none either. The server looks a sale up
/// by it before creating one, which is what makes a retry safe, so it is not a field to fill in
/// casually: `CheckoutService` in `apps/pos` chooses it, per basket, and stamps it on the way
/// out.
POSCheckoutDTO buildCheckoutPayload({
  /// Null when the company runs without shifts; the server then owns the shift.
  required String? shiftId,
  required String outletId,
  required String customerId,
  required String notes,
  required String tableNumber,
  required String queueNumber,
  required num discountAmount,

  /// The whole-bill discount percentage, 0 when the discount was a flat amount. When above 0
  /// it is what goes on the wire and [discountAmount] is left off: the server computes the
  /// amount itself from subtotal + tax and ignores the one it is sent, so the till's figure
  /// is only a preview.
  num discountPercent = 0,

  /// The calendar date the till is running in, already resolved by the caller.
  required String transactionDate,
  required List<CartLine> lines,

  /// Built and validated by `buildPOSTenders`, which owns the tender rules.
  required List<POSTenderDTO> payments,
  POSPreferences? preferences,

  /// The transaction promotions the cart landed, in order (`applyCartPromotions`).
  List<AppliedTransactionPromo> transactionPromotions = const [],

  /// Promotions taken off and starting discounts changed at the till.
  List<CartDiscountOverride> discountOverrides = const [],

  /// Whether the serial number add-on is on at this till (`SerialSync.enabled`). False sends no
  /// `serial_numbers` key on any line; see `posCheckoutItem`.
  bool serials = true,

  /// The cart's sales channel (`effectiveSalesChannelId`); '' while customer pricing is off or
  /// the sync carries no channels, which sends no channel and leaves the outlet's default to the
  /// server.
  String salesChannelId = '',

  /// The bill's salesperson (`TransactionDetail.salesId`). Sent only while the commission
  /// add-on is on and the id is not empty; null or `''` sends no `sales_id` key, as a
  /// sale without one always did.
  String? salesId,

  /// Whether the sales commission add-on is on at this till. False sends no `sales_id`
  /// on the header or any line; see `posCheckoutItem`.
  bool salesCommission = false,

  /// The activity item on the sale (`TransactionDetail.activityItemId`); null or `''` sends no
  /// key, as a sale without one always did.
  String? activityItemId,

  /// The visit charges the cashier removed (`CartController.removedChargeIds`); none sends no key.
  List<String> removedChargeIds = const [],
}) {
  final hasPercent = discountPercent > 0;
  final header = posCheckoutHeader(
    lines,
    transactionPromotions,
    discountOverrides,
  );
  return POSCheckoutDTO(
    shiftId: orAbsent(shiftId),
    outletId: outletId,
    customerId: orAbsent(customerId),
    transactionDate: transactionDate,
    discountAmount: hasPercent || discountAmount == 0 || discountAmount.isNaN
        ? null
        : discountAmount,
    discountPercent: hasPercent ? discountPercent : null,
    tableNumber: orAbsent(tableNumber.trim()),
    queueNumber: orAbsent(queueNumber.trim()),
    notes: orAbsent(notes.trim()),
    salesChannelId: orAbsent(salesChannelId),
    salesId: salesCommission ? orAbsent(salesId) : null,
    activityItemId: orAbsent(activityItemId),
    removedChargeIds: removedChargeIds.isEmpty ? null : removedChargeIds,
    // A plain line goes exactly as before; a priced or promoted one by its parts, an add-on with
    // the line of its menu.
    items: posCheckoutItems(
      lines,
      taxEnabled: preferences?.taxEnabled == true,
      serials: serials,
      salesCommission: salesCommission,
    ),
    payments: payments,
    promotions: header.promotions,
    discountOverrides: header.discountOverrides,
  );
}
