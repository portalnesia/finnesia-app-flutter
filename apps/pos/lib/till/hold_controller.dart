/*
 * Copyright (c) Portalnesia - All Rights Reserved
 * Unauthorized copying of this file, via any medium is strictly prohibited
 * Proprietary and confidential
 * Written by Putu Aditya <aditya@portalnesia.com>
 */

import 'dart:async';

import 'package:flutter/foundation.dart';
import 'package:pn_pos/src/datetime.dart';
import 'package:pn_pos/src/pos_addon.dart';
import 'package:pn_pos/src/pos_bundle_recipe.dart';
import 'package:pn_pos/src/pos_bundle_serial.dart';
import 'package:pn_pos/src/pos_cart.dart';
import 'package:pn_pos/src/pos_hold.dart';
import 'package:pn_pos/src/pos_hold_store.dart';
import 'package:pn_pos/src/pos_merge.dart';
import 'package:pn_pos/src/pos_promotion.dart';
import 'package:pn_pos/src/pos_sales.dart';
import 'package:pn_pos/src/pos_serial.dart';
import 'package:pn_pos/src/pos_split.dart';
import 'package:pn_pos/src/pos_transaction_detail.dart';
import 'package:pn_pos/src/pos_visit_charge.dart';
import 'package:pn_types/src/native/analytics_port.dart';
import 'package:pn_types/src/product.dart';
import 'package:pos/till/cart_controller.dart';
import 'package:pos/till/transaction_detail_controller.dart';

/// What holding the basket came to.
enum HoldOutcome {
  /// Parked, and the till is clear for the next customer.
  held,

  /// The till was empty.
  nothingToHold,

  /// The store did not keep it, so it is still on the till.
  notStored,
}

/// What resuming a basket came to.
enum ResumeOutcome {
  resumed,

  /// The basket on the till could not be parked first, so nothing was changed.
  currentNotStored,
}

/// What merging a held basket into the till came to.
enum MergeOutcome {
  merged,

  /// The till was empty: there is nothing to merge into (resuming the basket is the way).
  cartEmpty,

  /// The basket is gone from the queue, or it is the one on the till.
  sourceMissing,

  /// The store did not keep the result, so the till and the queue are as they were.
  notStored,

  /// An IMEI is in both baskets ([HoldController.serialConflicts]): one phone would be sold
  /// twice, so nothing was changed.
  serialConflict,
}

/// What moving lines to another held basket came to.
enum MoveOutcome {
  moved,

  /// Nothing was picked, or the till was empty.
  nothingSelected,

  /// The basket to move into is gone from the queue, or it is the one on the till.
  targetMissing,

  /// The store did not keep the result, so the till and the queue are as they were.
  notStored,

  /// An IMEI that would move is already in the basket it would move into
  /// ([HoldController.serialConflicts]); nothing was changed.
  serialConflict,
}

/// How a move ended, with what the toast says: how many pieces went and where.
typedef MoveResult = ({MoveOutcome outcome, num pieces, String targetLabel});

/// Parks baskets and takes them back: the till's side of `pos-hold`.
///
/// The queue itself is `pn_pos`'s (`holdOrder`, `updateHeldOrder`, ...); this joins it to the cart
/// and the detail on screen, and remembers which held basket, if any, the cart is a resumed copy
/// of.
class HoldController extends ChangeNotifier {
  HoldController({
    required this.store,
    required this.outletId,
    required this.cart,
    required this.detail,
    required this._analytics,
    required this.cashierId,
    this.now = DateTime.now,
    this.serialRecipes,
    this.currentProducts,
  }) {
    cart.addListener(_onCartChanged);
  }

  final HoldOrderStore store;
  final String outletId;
  final CartController cart;
  final TransactionDetailController detail;
  final AnalyticsPort _analytics;
  final String? cashierId;
  final DateTime Function() now;

  /// What the last serial sync says about which products take numbers (`plan/nomor-seri`); null,
  /// or returning null, while the add-on is off or nothing was synced yet. A held basket keeps
  /// the products as they were when it was held; brought onto the till (resumed or merged in) its
  /// lines take numbers the way the products do now.
  final SerialRecipes? Function()? serialRecipes;

  /// The products as the till knows them now (its copy of the catalogue). A held basket brought onto
  /// the till shows at once when a unit it was sold in holds something else by now; null leaves its
  /// units as they were held.
  final List<Product> Function()? currentProducts;

  /// The IMEIs that refused the last merge or move ([MergeOutcome.serialConflict],
  /// [MoveOutcome.serialConflict]), as the incoming side spells them.
  List<String> get serialConflicts => _serialConflicts;
  List<String> _serialConflicts = const [];

  /// The numbers the other held baskets of this outlet keep, so the cart on the till is not
  /// offered or given them again. Not the resumed basket's: its numbers are the cart's own.
  List<TakenSerial> get takenSerials =>
      heldTakenSerials(_orders, outletId, exceptId: _resumed?.id);

  /// [held] lines taking numbers the way their products do now, a bundle's components included.
  List<CartLine> withCurrentSerials(List<CartLine> held) {
    final recipes = serialRecipes?.call();
    return recipes == null ? held : refreshHeldSerials(held, recipes);
  }

  // The lines of a held basket as they come onto the till: with the numbers and units of now.
  List<CartLine> _freshHeldLines(List<CartLine> held) {
    final lines = withCurrentSerials(held);
    final products = currentProducts?.call();
    return products == null ? lines : refreshLineUnits(lines, products);
  }

  /// An empty cart can never legitimately be "the resumed basket": whether it emptied by
  /// "Clear" or by removing the last line one at a time, forgetting the link is what stops a
  /// later, unrelated hold from overwriting that basket's slot.
  void _onCartChanged() {
    if (cart.lines.isNotEmpty || _resumed == null) return;
    _resumed = null;
    notifyListeners();
  }

  @override
  void dispose() {
    cart.removeListener(_onCartChanged);
    super.dispose();
  }

  List<HeldOrder> _orders = const [];

  /// The held basket the cart on screen is a resumed copy of, if it is one. Holding the cart again
  /// updates this slot instead of adding a second basket with a re-typed name.
  HeldOrder? _resumed;

  /// The name of the resumed basket, or null when the cart is a fresh one.
  String? get resumedLabel => _resumed?.label;

  /// The name the basket on the till is held under when nobody types one.
  String get defaultLabel => _resumed?.label ?? _timeLabel();

  /// The baskets of this outlet that are waiting, latest first. Not the one on the till: it is
  /// already resumed, and listing it would let a tap reload its stale pre-edit snapshot over
  /// whatever has changed since.
  List<HeldOrder> get waiting => [
    for (final o in _orders)
      if (o.id != _resumed?.id) o,
  ];

  /// How many are waiting: the number the till shows beside "Held".
  int get count => waiting.length;

  /// Reads the queue again. A store that cannot be read has nothing in it (the port's contract).
  Future<void> refresh() async {
    _orders = await listHeldOrders(store, outletId);
    notifyListeners();
  }

  /// Parks what is on the till under [label], or under the time when there is none.
  ///
  /// The till is cleared only once the basket is **known to be stored**. The store swallows a
  /// failed write (a parked basket must never interrupt a sale), so a write that did not happen
  /// looks exactly like one that did, and clearing the cart on faith would lose the customer's
  /// goods. Reading it back costs one read, and a basket that is not there stays where it is.
  Future<HoldOutcome> hold({String label = ''}) async {
    if (cart.lines.isEmpty) return HoldOutcome.nothingToHold;
    // A resumed basket keeps the name it was given: holding it again must not ask twice.
    final named = label.trim();
    final name = named.isNotEmpty ? named : defaultLabel;
    if (!await _saveCurrent(name)) return HoldOutcome.notStored;
    cart.clear();
    detail.reset();
    await refresh();
    await _analytics.logEvent('tenant_basket_held');
    return HoldOutcome.held;
  }

  /// Writes what is on the till to the queue, and says whether it is there afterwards.
  ///
  /// A resumed basket updates its own slot; a fresh one, or one whose slot vanished from under it
  /// (dropped elsewhere while it was open), becomes a new entry.
  Future<bool> _saveCurrent(String name) async {
    final draft = _draft(name);
    final resumed = _resumed;
    final saved =
        (resumed == null
            ? null
            : await updateHeldOrder(store, resumed.id, draft, now: now())) ??
        await holdOrder(store, draft, now: now());
    return (await store.readAll()).any((o) => o.id == saved.id);
  }

  /// The time in the tablet's zone, which is what a cashier calls a basket when they have not
  /// named it: "the one I parked at half past twelve".
  String _timeLabel() =>
      formatDateTime(now().toIso8601String()).split(', ').last;

  /// What is on the till as a basket. [lines] and [header] stand in for the cart's own when the
  /// till is about to change to them (what is left after a move).
  ///
  /// The lines are kept as entered ([CartController.inputLines]), and so is the bill discount
  /// ([CartController.billDiscount], never what it comes to): a basket resumed after an exclusive
  /// promotion has gone, or with other lines, must get back what the cashier changed or typed on
  /// its lines and on the bill. What it comes to is worked out whenever the basket is on the till.
  HeldOrderDraft _draft(
    String label, {
    List<CartLine>? lines,
    CartPromotionHeader? header,
  }) {
    final d = detail.detail;
    // A percent is kept as the percent and a flat amount as the amount, the same split the web
    // till writes.
    final bill = cart.billDiscount;
    final percent = bill.percent ?? 0;
    final held = heldSales(d);
    final activity = heldActivityItem(d);
    return HeldOrderDraft(
      label: label,
      outletId: outletId,
      cashierId: cashierId,
      customerId: d.customerId.isEmpty ? null : d.customerId,
      customerPriceCategoryId: _orNull(d.customerPriceCategoryId),
      customerDiscountCategoryId: _orNull(d.customerDiscountCategoryId),
      customerDiscountFormula: _orNull(d.customerDiscountFormula ?? ''),
      // Only while a customer is attached and named, as the web's `heldCustomerName`.
      customerName: d.customerId.isEmpty ? null : _orNull(d.customerName ?? ''),
      customerMemo: _orNull(d.customerMemo),
      tableNumber: _orNull(d.tableNumber),
      queueNumber: _orNull(d.queueNumber),
      // Only when picked, so a basket on the outlet's default stays on whatever default the
      // outlet has when it is resumed.
      salesChannelId: heldSalesChannel(d),
      salesId: held.salesId,
      salesName: held.salesName,
      activityItemId: activity.id,
      activityItemLabel: activity.label,
      removedChargeIds: cart.removedChargeIds,
      headerDiscount: percent > 0 ? 0 : bill.amount ?? 0,
      headerDiscountPercent: percent > 0 ? percent : null,
      lines: lines ?? cart.inputLines.toList(),
      promotionHeader: header ?? cart.promotionHeader,
    );
  }

  /// Throws a basket away, from the list. Dropping the one on the till forgets the link and leaves
  /// the cart as it is: it is now a fresh basket.
  Future<void> drop(HeldOrder order) async {
    await dropHeldOrder(store, order.id);
    if (_resumed?.id == order.id) _resumed = null;
    await refresh();
    await _analytics.logEvent('tenant_basket_discarded');
  }

  /// The cart was paid for: a resumed basket is finally removed from the queue.
  Future<void> paid() async {
    final resumed = _resumed;
    if (resumed == null) return;
    _resumed = null;
    await dropHeldOrder(store, resumed.id);
    await refresh();
  }

  /// One part of a split bill was paid and the rest is still on the till: a resumed basket is
  /// rewritten with what is left, under its own name, instead of being dropped (which [paid] does
  /// for a bill that is paid whole).
  ///
  /// A cart that was not resumed has no slot, and nothing is written. A slot that vanished from
  /// under the cart (dropped elsewhere) is forgotten; the cart stays as it is.
  Future<void> keepRemaining() async {
    final resumed = _resumed;
    if (resumed == null) return;
    final kept = await updateHeldOrder(
      store,
      resumed.id,
      _draft(resumed.label),
      now: now(),
    );
    if (kept == null) _resumed = null;
    await refresh();
  }

  /// A queue entry for [draft] under [id]. `heldAt` is a placeholder: `replaceHeldOrders` stamps
  /// everything it puts.
  HeldOrder _entry(String id, HeldOrderDraft draft) => HeldOrder(
    id: id,
    label: draft.label,
    outletId: draft.outletId,
    cashierId: draft.cashierId,
    customerId: draft.customerId,
    customerPriceCategoryId: draft.customerPriceCategoryId,
    customerDiscountCategoryId: draft.customerDiscountCategoryId,
    customerDiscountFormula: draft.customerDiscountFormula,
    customerName: draft.customerName,
    customerMemo: draft.customerMemo,
    tableNumber: draft.tableNumber,
    queueNumber: draft.queueNumber,
    salesChannelId: draft.salesChannelId,
    salesId: draft.salesId,
    salesName: draft.salesName,
    activityItemId: draft.activityItemId,
    activityItemLabel: draft.activityItemLabel,
    removedChargeIds: draft.removedChargeIds,
    headerDiscount: draft.headerDiscount,
    headerDiscountPercent: draft.headerDiscountPercent,
    lines: draft.lines,
    promotionHeader: draft.promotionHeader,
    heldAt: '',
  );

  /// What merging [source] into the till would drop, for the confirmation: the source's bill
  /// discount and a customer that would be replaced. The till's own values are kept.
  MergedHeader previewMerge(HeldOrder source) =>
      mergeHeldHeader(_draft(resumedLabel ?? ''), source);

  /// Merges the held basket [source] into the basket on the till (`plan/gabung-nota` §3.1).
  ///
  /// The till's basket is the one that stays: its lines are joined with the source's, its header
  /// is filled in from the source where empty, and the source disappears from the queue. All in
  /// **one write** of the queue, which also makes the till a stored basket (a fresh till gets a
  /// new slot, named by the time; a resumed one updates its own). Merging only in memory would let
  /// a restart lose the lines of a source that is already out of the queue.
  ///
  /// As with [hold], the till is changed only once the queue is **known** to hold the result.
  Future<MergeOutcome> merge(HeldOrder source) async {
    if (cart.lines.isEmpty) return MergeOutcome.cartEmpty;
    final resumed = _resumed;
    if (source.id == resumed?.id) return MergeOutcome.sourceMissing;
    // The stored copy, not the row the list was drawn from: it may have been dropped or changed
    // since.
    final stored = (await store.readAll())
        .where((o) => o.id == source.id)
        .firstOrNull;
    if (stored == null) return MergeOutcome.sourceMissing;

    final sourceLines = _freshHeldLines(stored.lines);
    // One IMEI in both baskets would be one phone sold twice: the merge is refused, naming it.
    final conflicts = basketSerialConflicts(
      serialView(cart.inputLines.toList()),
      serialView(sourceLines),
    );
    if (conflicts.isNotEmpty) {
      _serialConflicts = conflicts;
      return MergeOutcome.serialConflict;
    }

    final merged = mergeHeldHeader(_draft(resumed?.label ?? ''), stored);
    // A source on another salesperson: its lines take the source's as their own
    // before joining, so the commission stays with who sold them. A line with
    // its own salesperson is untouched by the stamp. Header is the target's
    // (`mergeHeldHeader`); `cashierId` is never touched by stamping.
    final stampedSource =
        (stored.salesId != null && stored.salesId!.isNotEmpty) &&
            stored.salesId != detail.detail.salesId
        ? stampHeaderSales(
            sourceLines,
            salesId: stored.salesId,
            salesName: stored.salesName,
          )
        : sourceLines;
    // Lines fold by their parts; the source's promotion picks and override log follow its lines,
    // and the joined basket's promotions are worked out again before it is stored, keeping what
    // was entered on each line.
    final joined = mergeLinesTracked(cart.inputLines.toList(), stampedSource);
    final promotionHeader = mergePromotionHeader(
      cart.promotionHeader,
      stored.promotionHeader,
      joined.idMap,
    );
    final lines = cartInputLines(
      cart.evaluate(joined.lines, promotionHeader).lines,
      joined.lines,
    );
    // A charge one basket removed and the other still bills is billed.
    final removals = pendingRemovals(merged.header.removedChargeIds, lines);
    final target = _entry(
      resumed?.id ?? newHeldOrderId(),
      merged.header.copyWith(
        label: resumed?.label ?? _timeLabel(),
        lines: lines,
        promotionHeader: promotionHeader,
        removedChargeIds: removals,
      ),
    );

    await replaceHeldOrders(
      store,
      put: [target],
      drop: [stored.id],
      now: now(),
    );
    final after = await store.readAll();
    final saved = after.where((o) => o.id == target.id).firstOrNull;
    if (saved == null || after.any((o) => o.id == stored.id)) {
      return MergeOutcome.notStored;
    }

    cart.setLines(
      lines,
      promotionHeader: promotionHeader,
      removedChargeIds: removals,
    );
    final header = merged.header;
    final activity = activityFromHeld(
      header.activityItemId,
      header.activityItemLabel,
    );
    if ((header.customerId ?? '') != detail.detail.customerId) {
      // Not awaited: the name is for the row, and the basket is usable without it.
      unawaited(
        detail.restore(
          TransactionDetail(
            customerId: header.customerId ?? '',
            customerPriceCategoryId: header.customerPriceCategoryId ?? '',
            customerDiscountCategoryId: header.customerDiscountCategoryId ?? '',
            customerDiscountFormula: header.customerDiscountFormula,
            customerName: header.customerName,
            customerMemo: header.customerMemo ?? '',
            tableNumber: header.tableNumber ?? '',
            queueNumber: header.queueNumber ?? '',
            // The kept basket's channel ([mergeHeldHeader]): the till's own.
            salesChannelId: header.salesChannelId ?? '',
            // The kept basket's salesperson ([mergeHeldHeader]): the till's own.
            salesId: header.salesId ?? '',
            salesName: header.salesName,
            activityItemId: activity.id,
            activityItemLabel: activity.label,
          ),
        ),
      );
    } else {
      detail
        ..setMemo(header.customerMemo ?? '')
        ..setTableNumber(header.tableNumber ?? '')
        ..setQueueNumber(header.queueNumber ?? '')
        ..setSalesChannel(header.salesChannelId ?? '')
        ..setSales(header.salesId, header.salesName)
        ..setActivityItem(activity.id, activity.label);
    }
    _resumed = saved;
    await refresh();
    await _analytics.logEvent('tenant_basket_merged');
    return MergeOutcome.merged;
  }

  /// Moves lines from the till to another held basket of this outlet, or to a new one named
  /// [newLabel] (the time when blank) when [targetId] is null (`plan/gabung-nota` §3.2).
  ///
  /// [selection] is units per line id, as for a split bill. The moved lines are added to the
  /// target the way a merge adds them, with their override log and the promotions taken off them
  /// ([movePromotionHeader]). What is left stays on the till; the bill discount does not follow the
  /// lines and stays as entered, on the till and in its slot (what it comes to on what is left is
  /// worked out on the till). Everything is **one write**: the target, and the till's own slot
  /// (rewritten with what is left, or dropped when nothing is left, in which case the till is
  /// emptied).
  /// A fresh till has no slot to write.
  ///
  /// Like [merge], the till is changed only once the queue is known to hold the result.
  Future<MoveResult> moveLines(
    SplitSelection selection, {
    String? targetId,
    String newLabel = '',
    SerialPicks picks = const {},
  }) async {
    MoveResult refused(MoveOutcome outcome, [String targetLabel = '']) =>
        (outcome: outcome, pieces: 0, targetLabel: targetLabel);

    if (cart.lines.isEmpty) return refused(MoveOutcome.nothingSelected);
    // The IMEIs the cashier ticked move with their units.
    final divided = splitLines(cart.inputLines.toList(), selection, picks);
    if (divided.picked.isEmpty) return refused(MoveOutcome.nothingSelected);

    final resumed = _resumed;
    if (targetId != null && targetId == resumed?.id) {
      return refused(MoveOutcome.targetMissing);
    }
    HeldOrder? existing;
    if (targetId != null) {
      existing = (await store.readAll())
          .where((o) => o.id == targetId && o.outletId == outletId)
          .firstOrNull;
      if (existing == null) return refused(MoveOutcome.targetMissing);
      final conflicts = basketSerialConflicts(
        serialView(existing.lines),
        serialView(divided.picked),
      );
      if (conflicts.isNotEmpty) {
        _serialConflicts = conflicts;
        return refused(MoveOutcome.serialConflict, existing.label);
      }
    }

    // The destination keeps its own salesperson: lines that followed the till's
    // take it as theirs before joining. Header and `cashierId` of the target
    // are never touched by stamping. A new basket carries the till's sales
    // header instead, with the lines unstamped.
    final picked =
        existing != null && detail.detail.salesId != (existing.salesId ?? '')
        ? stampHeaderSales(
            divided.picked,
            salesId: detail.detail.salesId,
            salesName: detail.detail.salesName,
          )
        : divided.picked;
    final joined = mergeLinesTracked(existing?.lines ?? const [], picked);
    final moved = joined.lines;
    final remaining = divided.remaining;
    // The override log and the promotions taken off the moved lines follow them, as in a merge.
    final headers = movePromotionHeader(
      source: cart.promotionHeader,
      target: existing?.promotionHeader ?? const CartPromotionHeader(),
      staying: {for (final l in remaining) l.id},
      idMap: joined.idMap,
    );
    final named = newLabel.trim();
    final newHeld = heldSales(detail.detail);
    // A basket that exists keeps its own channel, and the moved lines are priced on it once it is
    // on the till; a new one carries on on the till's. Neither takes the till's activity item: it
    // stays with the sale on the till, since one item would otherwise be on two baskets. Unless
    // charges of that item move into a basket that names none: it has to say whose they are.
    final item = detail.detail.activityItemId;
    final visit = item.isNotEmpty && hasVisitCharges(picked, item)
        ? heldActivityItem(detail.detail)
        : (id: null, label: null);
    // The removed charges stay with the till's basket, and leave with its last line.
    final removals = remaining.isEmpty
        ? cart.removedChargeIds
        : const <String>[];
    final target = existing != null
        ? _withVisit(existing, visit).copyWith(
            lines: moved,
            promotionHeader: headers.target,
            removedChargeIds: pendingRemovals([
              ...existing.removedChargeIds,
              ...removals,
            ], moved),
          )
        : _entry(
            newHeldOrderId(),
            HeldOrderDraft(
              label: named.isNotEmpty ? named : _timeLabel(),
              outletId: outletId,
              cashierId: cashierId,
              salesId: newHeld.salesId,
              salesName: newHeld.salesName,
              salesChannelId: heldSalesChannel(detail.detail),
              activityItemId: visit.id,
              activityItemLabel: visit.label,
              removedChargeIds: removals,
              headerDiscount: 0,
              lines: moved,
              promotionHeader: headers.target,
            ),
          );

    final put = [target];
    final drop = <String>[];
    HeldOrder? leftBehind;
    if (resumed != null) {
      if (remaining.isEmpty) {
        drop.add(resumed.id);
      } else {
        leftBehind = _entry(
          resumed.id,
          _draft(resumed.label, lines: remaining, header: headers.left),
        );
        put.add(leftBehind);
      }
    }

    await replaceHeldOrders(store, put: put, drop: drop, now: now());
    final after = {for (final o in await store.readAll()) o.id: o};
    final landed =
        after[target.id]?.lines.length == moved.length &&
        drop.every((id) => !after.containsKey(id)) &&
        (leftBehind == null ||
            after[leftBehind.id]?.lines.length == remaining.length);
    if (!landed) return refused(MoveOutcome.notStored);

    cart.setLines(remaining, promotionHeader: headers.left);
    if (remaining.isEmpty) {
      detail.reset();
      _resumed = null;
    } else if (leftBehind != null) {
      _resumed = after[leftBehind.id];
    }
    await refresh();
    await _analytics.logEvent('tenant_basket_lines_moved');
    return (
      outcome: MoveOutcome.moved,
      pieces: cartItemCount(divided.picked),
      targetLabel: target.label,
    );
  }

  /// What [order] comes to on this till now, as resuming it would show it: its lines priced for
  /// the customer it was held with and on its own sales channel, its promotions and its bill
  /// discount. The list's figure and the basket's bill both read this, so they print the total
  /// the till will ask for.
  ({
    List<CartLine> lines,
    List<AppliedTransactionPromo> transactionPromotions,
    CartSummary summary,
  })
  summarize(HeldOrder order) => cart.summarizeBasket(
    order.lines,
    billDiscount: heldBillDiscount(order),
    header: order.promotionHeader,
    customer: heldTransactionDetail(order).pricingCustomer,
    salesChannelId: order.salesChannelId ?? '',
  );

  /// The customer named on [order]'s bill: the name it was held with; for a basket held before
  /// names were kept, the name this till already knows for that customer (the one on the till,
  /// or the company's default). Never a request: the bill prints offline. Null for a basket
  /// without a customer or one this till cannot name.
  String? billCustomerName(HeldOrder order) {
    final id = order.customerId ?? '';
    if (id.isEmpty) return null;
    final stored = _orNull(order.customerName ?? '');
    if (stored != null) return stored;
    final live = detail.detail;
    if (live.customerId == id) return _orNull(live.customerName ?? '');
    if (detail.defaultCustomerId == id) {
      return _orNull(detail.defaultCustomerName ?? '');
    }
    return null;
  }

  /// Puts [order] on the till.
  ///
  /// It stays in the queue: it is only removed once it is paid for.
  ///
  /// The basket already on the till is parked first, not discarded: resuming must never be the
  /// reason a cashier loses a sale they were halfway through. When it cannot be parked nothing is
  /// changed.
  Future<ResumeOutcome> resume(HeldOrder order) async {
    if (cart.lines.isNotEmpty && !await _saveCurrent(defaultLabel)) {
      return ResumeOutcome.currentNotStored;
    }
    // The promotions are worked out again for the hour the basket is resumed at.
    cart.replaceAll(
      _freshHeldLines(order.lines),
      billDiscount: heldBillDiscount(order),
      promotionHeader: order.promotionHeader,
      removedChargeIds: order.removedChargeIds,
    );
    // Not awaited: the name is for the row, and the basket is usable without it.
    detail.restore(heldTransactionDetail(order));
    _resumed = order;
    await refresh();
    await _analytics.logEvent('tenant_basket_resumed');
    return ResumeOutcome.resumed;
  }
}

/// The sale detail [order] was held with, as resuming it puts it back: with the pricing it was
/// held with, since offline the customer cannot be read again and the basket must not fall back
/// to Umum prices. Its bill, printed without resuming it, is priced from the same.
TransactionDetail heldTransactionDetail(HeldOrder order) {
  final activity = activityFromHeld(
    order.activityItemId,
    order.activityItemLabel,
  );
  return TransactionDetail(
    customerId: order.customerId ?? '',
    customerPriceCategoryId: order.customerPriceCategoryId ?? '',
    customerDiscountCategoryId: order.customerDiscountCategoryId ?? '',
    customerDiscountFormula: order.customerDiscountFormula,
    customerName: order.customerName,
    customerMemo: order.customerMemo ?? '',
    tableNumber: order.tableNumber ?? '',
    queueNumber: order.queueNumber ?? '',
    // A basket held before channels has none: it reads as the outlet's default.
    salesChannelId: order.salesChannelId ?? '',
    // Held before salespeople, or without one: none.
    salesId: order.salesId ?? '',
    salesName: order.salesId != null && order.salesId!.isNotEmpty
        ? order.salesName
        : null,
    activityItemId: activity.id,
    activityItemLabel: activity.label,
  );
}

/// [order] paid for [visit], unless it already names one.
HeldOrder _withVisit(HeldOrder order, ({String? id, String? label}) visit) =>
    (order.activityItemId ?? '').isNotEmpty
    ? order
    : order.copyWith(activityItemId: visit.id, activityItemLabel: visit.label);

String? _orNull(String text) {
  final trimmed = text.trim();
  return trimmed.isEmpty ? null : trimmed;
}
