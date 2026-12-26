/*
 * Copyright (c) Portalnesia - All Rights Reserved
 * Unauthorized copying of this file, via any medium is strictly prohibited
 * Proprietary and confidential
 * Written by Putu Aditya <aditya@portalnesia.com>
 */

import 'dart:async';

import 'package:pn_pos/src/pos_pending_sale_store.dart';
import 'package:pn_pos/src/pos_transaction_detail.dart';
import 'package:pn_pos/src/pos_visit_charge.dart';
import 'package:pn_types/src/pos.dart';
import 'package:pos/till/cart_controller.dart';
import 'package:pos/till/hold_controller.dart';
import 'package:pos/till/transaction_detail_controller.dart';

/// What putting a visit on the sale came to, for the cashier's notice.
class VisitPlaced {
  const VisitPlaced({
    this.stored = true,
    this.heldAs,
    this.opened,
    this.unavailable = const [],
    this.queued = 0,
    this.held = const [],
  });

  /// False: the basket on the till could not be held, so nothing was changed.
  final bool stored;

  /// The name the basket that was on the till is now held under.
  final String? heldAs;

  /// The name of the held basket that already billed the visit, now on the till.
  final String? opened;

  /// The products this outlet cannot sell now, by name; their charges stay unpaid.
  final List<String> unavailable;

  /// How many charges were left out because a sale still waiting to be sent settles them.
  final int queued;

  /// How many were left out because other held baskets settle them, by basket.
  final List<HeldCharges> held;
}

/// Puts a picked visit on the till, with the charges its workers wrote (`placeVisit` of
/// `pos-cart-page.tsx`).
///
/// The worker decides what is billed: a visit with charges fills the cart, and a basket already
/// there is held first. A visit without any is only named on the sale, as it was before charges.
class VisitBilling {
  VisitBilling({
    required this.cart,
    required this.detail,
    required this.hold,
    required this.queue,
    this.onPlaced,
  });

  final CartController cart;
  final TransactionDetailController detail;
  final HoldController hold;
  final PendingSaleStore queue;

  /// Charges were put on the cart: the till finishes what the cart cannot do on its own.
  final void Function()? onPlaced;

  /// Whether the charges of [item] have to be read before it goes on the sale. One whose charges are
  /// on the cart is read even when the list shows none left: they may have been paid elsewhere.
  bool needsRead(POSActivityItem item) =>
      item.chargeCount > 0 || hasVisitCharges(cart.inputLines, item.id);

  /// Puts [visit] on the sale. [read] is what it still has to pay; null when nothing was read.
  /// [salesOn] is whether Komisi Sales is on at this till.
  Future<VisitPlaced> place(
    ActivityItemForSale visit,
    POSActivityItemCharges? read, {
    required bool salesOn,
  }) async {
    final itemId = visit.itemId;
    final unavailable = {
      for (final u in read?.unavailable ?? const <POSVisitUnavailable>[])
        u.productName,
    }.toList();
    final answered = read?.lines ?? const <POSVisitLine>[];
    final queued = answered.isEmpty
        ? const <String>{}
        : await _chargesInQueue();
    await hold.refresh();
    final billable = billableVisitLines(answered, hold.waiting, queued);
    final fresh = hold.withCurrentSerials(
      visitChargeLines(itemId, billable.lines, salesOn: salesOn),
    );

    final named = detail.detail.activityItemId == itemId;
    final onCart = hasVisitCharges(cart.inputLines, itemId);
    final waiting = heldWithVisit(hold.waiting, itemId);
    // Everything still to pay is in held baskets: open the one with the visit's lines.
    if (waiting != null &&
        !onCart &&
        fresh.isEmpty &&
        billable.held.isNotEmpty) {
      final outcome = await hold.resume(waiting);
      return VisitPlaced(
        stored: outcome == ResumeOutcome.resumed,
        opened: waiting.label,
        unavailable: unavailable,
        queued: billable.queued,
        held: [
          for (final h in billable.held)
            if (h.label != waiting.label) h,
        ],
      );
    }

    String? heldAs;
    if (named || onCart) {
      if (read != null) cart.placeVisitCharges(itemId, fresh);
    } else if (fresh.isEmpty) {
      // The sale names one visit, so the charges of the one it replaces go with it.
      releaseVisit(cart, detail, detail.detail.activityItemId);
    } else {
      if (cart.lines.isNotEmpty) {
        final name = hold.defaultLabel;
        if (await hold.hold(label: name) == HoldOutcome.notStored) {
          return const VisitPlaced(stored: false);
        }
        heldAs = name;
      }
      cart.placeVisitCharges(itemId, fresh);
    }
    // A merged sale keeps the visit and the customer it names.
    if (named || !onCart || detail.detail.activityItemId.isEmpty) {
      // Not awaited: the customer's pricing follows, and the basket is usable without it.
      unawaited(detail.pickActivityItem(visit, salesOn: salesOn));
    }
    if (fresh.isNotEmpty) onPlaced?.call();
    return VisitPlaced(
      heldAs: heldAs,
      unavailable: unavailable,
      queued: billable.queued,
      held: billable.held,
    );
  }

  Future<Set<String>> _chargesInQueue() async {
    try {
      return queuedChargeIds(await queue.readAll());
    } on PendingSaleStoreException {
      // The queue says so itself, on every screen that shows it. The server still refuses a charge
      // it has seen paid, so this must not keep the visit off the till.
      return const {};
    }
  }
}

/// Takes the visit [itemId] off the sale: its charges leave the cart and stay unpaid, and the sale no
/// longer names it when it was the one. The customer and salesperson it brought stay. Answers whether
/// charges left the cart.
bool releaseVisit(
  CartController cart,
  TransactionDetailController detail,
  String itemId,
) {
  if (itemId.isEmpty) return false;
  final released = cart.releaseVisitCharges(itemId);
  if (itemId == detail.detail.activityItemId) {
    cart.forgetRemovedCharges();
    detail.removeActivityItem();
  }
  return released;
}
