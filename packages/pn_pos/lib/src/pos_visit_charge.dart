/*
 * Copyright (c) Portalnesia - All Rights Reserved
 * Unauthorized copying of this file, via any medium is strictly prohibited
 * Proprietary and confidential
 * Written by Putu Aditya <aditya@portalnesia.com>
 */

/// The charges a worker wrote for a visit (Jadwal Kegiatan), as cart lines.
///
/// Ported from `finnesia-monorepo/packages/shared/src/pos/pos-visit-charge.ts`, with the same test
/// cases on both sides.
///
/// The worker decides what is billed and the cashier takes the payment, so a charged line stays one
/// line: it never folds with another, it is split whole, and its quantity, note and removal are
/// closed to a cashier without `pos.visit_charge.update`. The price is the product's, like any
/// other line.
///
/// Taking a charge off the cart and deleting it are two things. Emptying the cart or taking the
/// visit off the sale only leaves the charge unpaid; removing its line deletes it, which the
/// checkout is told.
library;

import 'package:pn_types/src/pos.dart';

import 'js_compat.dart';
import 'permissions.dart';
import 'pos_addon.dart';
import 'pos_bundle_serial.dart';
import 'pos_cart.dart';
import 'pos_hold.dart';
import 'pos_pending_sale.dart';

/// Changing or removing what a worker billed, at the till.
bool canEditVisitCharge(Permissions permissions) =>
    permissions.can('pos.visit_charge.update');

/// The unpaid charges of a visit as cart lines; the salesperson of a line only while Komisi Sales
/// is on.
List<CartLine> visitChargeLines(
  String itemId,
  List<POSVisitLine> lines, {
  bool salesOn = false,
}) =>
    [
      for (final l in lines)
        if (cartUnitFields(
          l.product,
          CartUnit(unitId: l.unitId ?? '', factor: l.unitFactor ?? 0),
        )
            case final sold)
          CartLine(
            id: newLineId(),
            product: l.product,
            // The worker's as it is: half an hour of work is 0.5, not one.
            qty: l.quantity,
            unitId: sold.unitId,
            unitFactor: sold.unitFactor,
            note: normalizeNote(l.note),
            salesId: salesOn ? orAbsent(l.sales?.id) : null,
            salesName: salesOn ? orAbsent(l.sales?.name) : null,
            charge: CartCharge(id: l.chargeId, itemId: itemId),
          ),
    ];

/// Sells a charged line with the content its unit has now. The unit and the quantity are the
/// worker's and stay, so numbers over the new content go from the last one back.
List<CartLine> takeChargeContent(List<CartLine> lines, String lineId) =>
    followMenus([
      for (final l in lines)
        if (l.id == lineId && l.charge != null) _withContentOfNow(l) else l,
    ]);

CartLine _withContentOfNow(CartLine line) {
  final stale = staleLineUnit(line);
  if (stale is! StaleContent) return line;
  final sold = cartUnitFields(
    line.product,
    CartUnit(unitId: lineUnit(line).unitId, factor: stale.factor),
  );
  final next = line.copyWith(
    unitId: sold.unitId,
    unitFactor: sold.unitFactor,
    unitPrice: null,
    priceSource: null,
  );
  final serials = next.serials;
  return serials == null
      ? next
      : next.copyWith(serials: trimSerials(serials, lineBaseQty(next)));
}

/// Whether the quantity, the note, the add-ons and the removal of a line are closed to this
/// cashier.
bool chargeLocked(CartLine line, {required bool mayEdit}) =>
    line.charge != null && !mayEdit;

/// Whether the cart holds a charge of the visit.
bool hasVisitCharges(List<CartLine> lines, String itemId) =>
    lines.any((l) => l.charge?.itemId == itemId);

/// The cart without the charges of a visit taken off the sale. They stay unpaid.
List<CartLine> withoutVisitCharges(List<CartLine> lines, String itemId) =>
    followMenus([
      for (final l in lines)
        if (l.charge?.itemId != itemId) l,
    ]);

/// The held basket that already carries the visit's charges, so picking the visit opens it instead
/// of billing twice.
HeldOrder? heldWithVisit(List<HeldOrder> orders, String itemId) =>
    orders.where((o) => hasVisitCharges(o.lines, itemId)).firstOrNull;

/// The visit charges the queued [sales] pay or remove. The server still answers them as unpaid
/// until the queue is sent, so a visit picked again must leave them out or they are billed twice.
///
/// The queue holds only sales not sent yet or refused: a sent one leaves it, its warnings kept apart
/// (`SerialWarningStore`), so the server's answer stands for its charges.
Set<String> queuedChargeIds(List<PendingSale> sales) => {
      for (final sale in sales) ...{
        for (final item in sale.payload.items)
          if (orAbsent(item.activityChargeId) case final id?) id,
        ...?sale.payload.removedChargeIds,
      },
    };

/// How many charges of a visit a held basket settles, by the name it is held under.
typedef HeldCharges = ({String label, int count});

/// What [billableVisitLines] came to.
typedef BillableVisitLines = ({
  List<POSVisitLine> lines,

  /// How many are paid or removed by a sale still waiting to be sent ([queuedChargeIds]).
  int queued,

  /// How many each held basket bills or removed: that basket settles them.
  List<HeldCharges> held,
});

/// The unpaid charges of a visit this device has not billed yet, and where the rest of them are.
BillableVisitLines billableVisitLines(
  List<POSVisitLine> lines,
  List<HeldOrder> heldOrders,
  Set<String> queued,
) {
  final basketOf = <String, int>{};
  for (final (at, order) in heldOrders.indexed) {
    for (final id in [
      for (final l in order.lines)
        if (l.charge case final charge?) charge.id,
      ...order.removedChargeIds,
    ]) {
      basketOf.putIfAbsent(id, () => at);
    }
  }
  final out = <POSVisitLine>[];
  final counts = <int, int>{};
  var inQueue = 0;
  for (final line in lines) {
    final basket = basketOf[line.chargeId];
    if (queued.contains(line.chargeId)) {
      inQueue++;
    } else if (basket != null) {
      counts[basket] = (counts[basket] ?? 0) + 1;
    } else {
      out.add(line);
    }
  }
  return (
    lines: out,
    queued: inQueue,
    held: [
      for (final e in counts.entries)
        (label: heldOrders[e.key].label, count: e.value),
    ],
  );
}

/// The same visit picked again: its charges as the worker has them now ([fresh], from
/// [visitChargeLines]). A charge already on the cart keeps its line, with its discount, its add-ons
/// and the numbers that still fit, and drops its price when the unit is another one; a new one goes
/// last; one that is gone leaves. Other lines are untouched.
List<CartLine> refreshVisitCharges(
  List<CartLine> lines,
  String itemId,
  List<CartLine> fresh,
) {
  final byCharge = {for (final l in fresh) l.charge?.id: l};
  final kept = <String>{};
  final out = <CartLine>[];
  for (final line in lines) {
    final charge = line.charge;
    if (charge == null || charge.itemId != itemId) {
      out.add(line);
      continue;
    }
    final now = byCharge[charge.id];
    if (now == null ||
        now.product.id != line.product.id ||
        !kept.add(charge.id)) {
      continue;
    }
    final next = line.copyWith(
      product: now.product,
      qty: now.qty,
      unitId: now.unitId,
      unitFactor: now.unitFactor,
      note: now.note,
      salesId: now.salesId,
      salesName: now.salesName,
      componentSerials: trimComponentSerials(line, now.qty),
    );
    final sameUnit = sameLineUnit(line, next);
    final serials = line.serials;
    out.add(
      next.copyWith(
        unitPrice: sameUnit ? next.unitPrice : null,
        priceSource: sameUnit ? next.priceSource : null,
        serials:
            serials == null ? null : trimSerials(serials, lineBaseQty(next)),
      ),
    );
  }
  return followMenus([
    ...out,
    for (final l in fresh)
      if (!kept.contains(l.charge?.id)) l,
  ]);
}

/// The removed charges that are not on the cart: one that came back is billed, not deleted.
List<String> pendingRemovals(List<String> removed, List<CartLine> lines) {
  final onCart = {for (final l in lines) l.charge?.id};
  return [
    for (final id in removed.toSet())
      if (!onCart.contains(id)) id,
  ];
}

/// The removed charges after the cashier edited the cart from [before] to [after]. Not for
/// emptying the cart.
List<String> removedCharges(
  List<String> removed,
  List<CartLine> before,
  List<CartLine> after,
) =>
    pendingRemovals([
      ...removed,
      for (final l in before)
        if (l.charge case final charge?) charge.id,
    ], after);

/// The charges on the cart that belong to visits other than the one the sale names (merged
/// baskets), per visit.
List<({String itemId, int count})> foreignVisitCharges(
  List<CartLine> lines,
  String itemId,
) {
  final counts = <String, int>{};
  for (final l in lines) {
    final charge = l.charge;
    if (charge == null || charge.itemId == itemId) continue;
    counts[charge.itemId] = (counts[charge.itemId] ?? 0) + 1;
  }
  return [for (final e in counts.entries) (itemId: e.key, count: e.value)];
}
