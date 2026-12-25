/*
 * Copyright (c) Portalnesia - All Rights Reserved
 * Unauthorized copying of this file, via any medium is strictly prohibited
 * Proprietary and confidential
 * Written by Putu Aditya <aditya@portalnesia.com>
 */

import 'dart:math' as math;

import 'package:freezed_annotation/freezed_annotation.dart';

import 'pos_bundle_serial.dart';
import 'pos_cart.dart';
import 'pos_hold_store.dart';
import 'pos_serial.dart';

part 'pos_hold.freezed.dart';

/// A basket the cashier parked, waiting to be paid for.
///
/// Ported from `HeldOrder` in
/// `finnesia-monorepo/packages/shared/src/pos/pos-hold.ts`.
///
/// `freezed` rather than hand-written: ten fields, compared in tests, copied when the
/// basket is updated (`copyWith` is exactly what `updateHeldOrder` does), and serialized by
/// the SQLite store in `apps/pos`. That is all three of the questions
/// `.claude/rules/patterns.md` §2a.5 asks before reaching for codegen.
@freezed
abstract class HeldOrder with _$HeldOrder {
  const factory HeldOrder({
    required String id,
    required String label,
    required String outletId,

    /// The cashier who held the basket. Older baskets can have no owner.
    String? cashierId,

    /// The bill's salesperson when the basket was held (Komisi Sales). Null on a basket
    /// held before salespeople. [salesName] names them without a second read.
    String? salesId,
    String? salesName,
    String? customerId,

    /// The customer's pricing when the basket was held: their price category, discount category
    /// and default discount formula. A basket resumed offline cannot read the customer again, and
    /// without these it would price as Umum. Null on a basket held before customer pricing.
    String? customerPriceCategoryId,
    String? customerDiscountCategoryId,
    String? customerDiscountFormula,

    /// The name of [customerId] when the basket was held, so its bill names the customer and
    /// the resumed basket shows them without a read (KONTRAK-POS-FLUTTER §12). Null on a basket
    /// held before it was kept, or while the name was not known yet.
    String? customerName,
    String? customerMemo,
    String? tableNumber,
    String? queueNumber,

    /// The sales channel the cashier picked for the basket. Absent is the outlet's default
    /// channel, which is also how a basket held before channels reads.
    String? salesChannelId,

    /// The activity item the basket is paid for, and the text the cart shows for it. Null on a
    /// basket without one, or held before activity items.
    String? activityItemId,
    String? activityItemLabel,

    /// Visit charges the cashier removed (`pos.visit_charge.update`); the checkout deletes them.
    /// Empty on a basket without any, or held before charges.
    @Default(<String>[]) List<String> removedChargeIds,

    /// Flat bill discount. Baskets held before the percent option only have this field.
    required num headerDiscount,

    /// Percent bill discount; when present it replaces the flat amount.
    num? headerDiscountPercent,
    required List<CartLine> lines,

    /// What was picked, taken off and logged for promotions. The lines keep their parts apart
    /// (cashier step, starting discount and whether it was changed) next to the promotions
    /// worked out when the basket was held; resuming works the promotions out again for the hour
    /// it is resumed at. Empty on a basket held before promotions.
    @Default(CartPromotionHeader()) CartPromotionHeader promotionHeader,

    /// ISO-8601, and the sort key. A `String` rather than a `DateTime` because that is what
    /// the source stores and what `localeCompare` orders on — see [listHeldOrders] for why
    /// the comparison is done as text.
    required String heldAt,
  }) = _HeldOrder;
}

/// A held order before it has an id and a timestamp.
///
/// The source types this as `Omit<HeldOrder, 'id' | 'heldAt'>`. TypeScript's `Omit` has no
/// Dart equivalent, so it is a type of its own. That is the honest translation: `id` and
/// `heldAt` are assigned by [holdOrder], and a caller cannot supply them by accident.
@freezed
abstract class HeldOrderDraft with _$HeldOrderDraft {
  const factory HeldOrderDraft({
    required String label,
    required String outletId,

    /// The cashier who held the basket, if the session identifies one.
    String? cashierId,

    /// The bill's salesperson; see [HeldOrder.salesId].
    String? salesId,
    String? salesName,
    String? customerId,

    /// The customer's pricing when the basket was held: their price category, discount category
    /// and default discount formula. A basket resumed offline cannot read the customer again, and
    /// without these it would price as Umum. Null on a basket held before customer pricing.
    String? customerPriceCategoryId,
    String? customerDiscountCategoryId,
    String? customerDiscountFormula,

    /// The name of [customerId]; see [HeldOrder.customerName].
    String? customerName,
    String? customerMemo,
    String? tableNumber,
    String? queueNumber,

    /// The picked sales channel; see [HeldOrder.salesChannelId].
    String? salesChannelId,

    /// The activity item the basket is paid for, and the text the cart shows for it. Null on a
    /// basket without one, or held before activity items.
    String? activityItemId,
    String? activityItemLabel,

    /// Visit charges the cashier removed (`pos.visit_charge.update`); the checkout deletes them.
    /// Empty on a basket without any, or held before charges.
    @Default(<String>[]) List<String> removedChargeIds,

    /// Flat bill discount. Baskets held before the percent option only have this field.
    required num headerDiscount,

    /// Percent bill discount; when present it replaces the flat amount.
    num? headerDiscountPercent,
    required List<CartLine> lines,

    /// What was picked, taken off and logged for promotions. The lines keep their parts apart
    /// (cashier step, starting discount and whether it was changed) next to the promotions
    /// worked out when the basket was held; resuming works the promotions out again for the hour
    /// it is resumed at. Empty on a basket held before promotions.
    @Default(CartPromotionHeader()) CartPromotionHeader promotionHeader,
  }) = _HeldOrderDraft;
}

/// Reads the bill discount back from either shape: a basket parked before the percent option
/// carries only the plain number.
BillDiscount heldBillDiscount(HeldOrder order) => setBillDiscount(
      BillDiscount(
          percent: order.headerDiscountPercent, amount: order.headerDiscount),
    );

/// Source's `Math.random().toString(36).slice(2, 8)` — six base-36 characters.
///
/// Only has to make an id unique within one till's queue, which the timestamp alone cannot
/// do: two baskets parked in the same millisecond would collide. The source reached for
/// `Date.now()` alone and had to add this suffix for the same reason.
final _random = math.Random();

String newHeldOrderId() {
  final suffix = _random.nextInt(2176782336).toRadixString(36).padLeft(6, '0');
  return 'hold_${DateTime.now().millisecondsSinceEpoch}_${suffix.substring(0, 6)}';
}

/// Every basket held at [outletId], most recently held first.
///
/// Held orders belong to the store they were rung up at. Resuming a basket at another
/// outlet would post it against the wrong stock and the wrong drawer.
///
/// ## Ordering, and the one place this port had to work harder than the source
///
/// The source sorts with `b.heldAt.localeCompare(a.heldAt)`. That relies on
/// `Array.prototype.sort` being **stable**, which JavaScript has guaranteed since ES2019:
/// baskets with identical timestamps keep their insertion order.
///
/// **Dart's `List.sort` is not stable.** Verified by running it — with forty equal keys the
/// order came back scrambled. So the sort here carries the original index as a tie-breaker,
/// which reproduces exactly what a stable sort does, instead of depending on unspecified
/// behaviour.
///
/// That tie-break is reachable in production, not theoretical: `heldAt` has millisecond
/// precision, and a cashier tapping two baskets into the queue quickly lands both in the
/// same millisecond. Without it the list order would flicker between reads.
///
/// `localeCompare` was verified to agree with plain codepoint comparison on ISO-8601
/// timestamps (zero mismatches over every pair of a sample set), so `compareTo` is a
/// faithful replacement and no locale handling is needed.
Future<List<HeldOrder>> listHeldOrders(
    HoldOrderStore store, String outletId) async {
  final all = await store.readAll();
  final matching = all.where((o) => o.outletId == outletId).toList();

  // Decorate with the index so equal timestamps fall back to insertion order, then sort
  // descending by heldAt.
  final indexed = [
    for (var i = 0; i < matching.length; i++) (index: i, order: matching[i]),
  ];
  indexed.sort((a, b) {
    final byTime = b.order.heldAt.compareTo(a.order.heldAt);
    return byTime != 0 ? byTime : a.index.compareTo(b.index);
  });
  return [for (final e in indexed) e.order];
}

/// The numbers the held baskets of [outletId] already hold, so the cart cannot sell the same IMEI a
/// second time from this device. [exceptId] leaves out the basket on screen: its numbers are the
/// cart's own. The numbers travel inside the stored lines, so a basket held before numbers existed
/// simply has none.
///
/// Ported from `heldTakenSerials` in `pos-hold.ts`, which reads storage itself; here it works on
/// the baskets the caller already holds (`HoldController`), so it reads nothing.
List<TakenSerial> heldTakenSerials(
  List<HeldOrder> orders,
  String outletId, {
  String? exceptId,
}) =>
    takenSerials(
      serialView([
        for (final o in orders)
          if (o.outletId == outletId && o.id != exceptId) ...o.lines,
      ]),
    );

/// Parks a basket and returns it, with its new id and timestamp.
///
/// A held order never reaches the server: it is not a sale until it is paid for, and posting
/// an unpaid basket would create a document nobody asked for. Keeping it on the device also
/// means the queue survives a restart, which is the whole point — the customer who went back
/// for their wallet should not cost the shop the basket.
///
/// [now] is injectable because `heldAt` is the sort key: leaving it to `DateTime.now()` would
/// make every ordering test depend on how fast the machine is. `.claude/rules/native-ports.md`
/// §5.
Future<HeldOrder> holdOrder(
  HoldOrderStore store,
  HeldOrderDraft draft, {
  DateTime? now,
}) async {
  final held = HeldOrder(
    id: newHeldOrderId(),
    label: draft.label,
    outletId: draft.outletId,
    cashierId: draft.cashierId,
    salesId: draft.salesId,
    salesName: draft.salesName,
    customerId: draft.customerId,
    customerPriceCategoryId: draft.customerPriceCategoryId,
    customerDiscountCategoryId: draft.customerDiscountCategoryId,
    customerDiscountFormula: draft.customerDiscountFormula,
    customerName: draft.customerName,
    customerMemo: draft.customerMemo,
    tableNumber: draft.tableNumber,
    queueNumber: draft.queueNumber,
    salesChannelId: draft.salesChannelId,
    activityItemId: draft.activityItemId,
    activityItemLabel: draft.activityItemLabel,
    removedChargeIds: draft.removedChargeIds,
    headerDiscount: draft.headerDiscount,
    headerDiscountPercent: draft.headerDiscountPercent,
    lines: draft.lines,
    promotionHeader: draft.promotionHeader,
    heldAt: (now ?? DateTime.now()).toUtc().toIso8601String(),
  );
  await store.writeAll([...await store.readAll(), held]);
  return held;
}

/// Removes one basket. Unknown ids are ignored.
Future<void> dropHeldOrder(HoldOrderStore store, String id) async {
  await store
      .writeAll((await store.readAll()).where((o) => o.id != id).toList());
}

/// Clears baskets that would otherwise outlive the shift that held them.
/// A drawer per cashier also clears legacy baskets without an owner at [outletId].
Future<void> clearHeldOrders(
  HoldOrderStore store,
  String outletId, {
  String? cashierId,
}) async {
  final scoped = cashierId != null && cashierId.isNotEmpty;
  final orders = await store.readAll();
  final remaining = orders.where((order) {
    if (order.outletId != outletId) return true;
    final owner = order.cashierId;
    return scoped && owner != null && owner.isNotEmpty && owner != cashierId;
  });
  await store.writeAll(remaining.toList());
}

/// Updates a basket in place, keeping its id. Returns `null` if it no longer exists.
///
/// Resuming a basket to edit it and holding it again must update the same basket, not spawn
/// a second one with a re-typed label — the cashier already named it once. `heldAt` is
/// bumped so the just-touched basket resurfaces at the top of the list, same as a fresh hold
/// does.
///
/// The `null` return (storage untouched) is for the case where the basket was dropped from
/// under it — e.g. "Buang" clicked on it while it was open in the till — so the caller can
/// fall back to creating a fresh one instead of silently losing the edit.
///
/// `null` rather than an exception because the source returns `null` and because "the basket
/// is gone" is an ordinary state a caller must handle, not a failure. It is the same shape as
/// `findProductByCode` returning `null` in `pos_cart.dart`.
Future<HeldOrder?> updateHeldOrder(
  HoldOrderStore store,
  String id,
  HeldOrderDraft draft, {
  DateTime? now,
}) async {
  final all = await store.readAll();
  final idx = all.indexWhere((o) => o.id == id);
  if (idx == -1) return null;
  final updated = HeldOrder(
    id: id,
    label: draft.label,
    outletId: draft.outletId,
    cashierId: draft.cashierId,
    salesId: draft.salesId,
    salesName: draft.salesName,
    customerId: draft.customerId,
    customerPriceCategoryId: draft.customerPriceCategoryId,
    customerDiscountCategoryId: draft.customerDiscountCategoryId,
    customerDiscountFormula: draft.customerDiscountFormula,
    customerName: draft.customerName,
    customerMemo: draft.customerMemo,
    tableNumber: draft.tableNumber,
    queueNumber: draft.queueNumber,
    salesChannelId: draft.salesChannelId,
    activityItemId: draft.activityItemId,
    activityItemLabel: draft.activityItemLabel,
    removedChargeIds: draft.removedChargeIds,
    headerDiscount: draft.headerDiscount,
    headerDiscountPercent: draft.headerDiscountPercent,
    lines: draft.lines,
    promotionHeader: draft.promotionHeader,
    heldAt: (now ?? DateTime.now()).toUtc().toIso8601String(),
  );
  final next = [...all];
  next[idx] = updated;
  await store.writeAll(next);
  return updated;
}

/// Updates, adds and drops baskets in **one** read and **one** write.
///
/// Merging two baskets or moving lines between them changes two slots at once. Doing it as two
/// separate writes leaves a window (a restart, a failed second write) where the lines exist in
/// both baskets or in neither; one write of the whole list has no such window.
///
/// A [put] basket whose id is already stored replaces it in place; one that is not is appended.
/// `heldAt` of everything put is renewed, so the touched baskets surface at the top as
/// [updateHeldOrder] does. An id in [drop] is removed, and wins over the same id in [put]. Returns
/// what was put, as stored. Like every write of the port it does not throw when the store cannot
/// write: the caller reads the queue back to learn whether it landed.
Future<List<HeldOrder>> replaceHeldOrders(
  HoldOrderStore store, {
  required List<HeldOrder> put,
  required List<String> drop,
  DateTime? now,
}) async {
  final stamp = (now ?? DateTime.now()).toUtc().toIso8601String();
  final stamped = [for (final o in put) o.copyWith(heldAt: stamp)];
  final byId = {for (final o in stamped) o.id: o};
  final dropped = drop.toSet();

  final next = <HeldOrder>[];
  final placed = <String>{};
  for (final existing in await store.readAll()) {
    if (dropped.contains(existing.id)) continue;
    final replacement = byId[existing.id];
    next.add(replacement ?? existing);
    if (replacement != null) placed.add(existing.id);
  }
  for (final o in stamped) {
    if (!placed.contains(o.id) && !dropped.contains(o.id)) next.add(o);
  }
  await store.writeAll(next);
  return stamped;
}

final _plainNumber = RegExp(r'^[0-9]+$');

/// The queue number to offer a fresh cart, given the server's next number and the numbers the
/// held baskets of this till already carry.
///
/// The server counts only sales that were paid, and a held basket never reaches it, so right
/// after a basket holding number 3 is parked the server still answers 3: the next customer would
/// be handed the same number, and both sales would be posted under it. Only plain numbers take
/// part, the same rule the server's own counter applies; anything else is passed through as it
/// is. Null while the server has given no number.
String? suggestQueueNumber(String? serverNext, Iterable<String?> heldNumbers) {
  if (serverNext == null || serverNext.isEmpty) return null;
  if (!_plainNumber.hasMatch(serverNext)) return serverNext;
  var next = int.parse(serverNext);
  for (final number in heldNumbers) {
    if (number == null || !_plainNumber.hasMatch(number)) continue;
    final after = int.parse(number) + 1;
    if (after > next) next = after;
  }
  return '$next';
}
