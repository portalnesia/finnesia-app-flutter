/*
 * Copyright (c) Portalnesia - All Rights Reserved
 * Unauthorized copying of this file, via any medium is strictly prohibited
 * Proprietary and confidential
 * Written by Putu Aditya <aditya@portalnesia.com>
 */

import 'dart:math' show max, min;

import 'package:pn_types/src/pos.dart';

import 'pos_calculations.dart';
import 'pos_cart.dart';

/// Units chosen per cart line, keyed by line id.
typedef SplitSelection = Map<String, num>;

/// Splits a cart into the part one customer pays now and what stays for the next.
///
/// Ported from `finnesia-monorepo/packages/shared/src/pos/pos-split.ts` (`SplitPlan`).
class SplitPlan {
  const SplitPlan({
    required this.partLines,
    required this.remainingLines,
    required this.selectedQty,
    required this.isEmpty,
    required this.isAll,
    required this.partBase,
    required this.partDiscount,
    required this.partDiscountAmount,
    required this.partTotal,
    required this.remainingDiscount,
  });

  /// The lines of the sale that is paid now, with the quantity picked from each line.
  final List<CartLine> partLines;

  /// What stays in the cart for the next payer.
  final List<CartLine> remainingLines;

  final num selectedQty;

  /// Nothing picked: there is no part to pay.
  final bool isEmpty;

  /// Every unit picked: that is a normal payment, not a split.
  final bool isAll;

  /// The part's total before the bill discount (after line discounts and tax).
  final num partBase;

  /// The bill discount to send with the part: the same percent, or its flat share.
  final BillDiscount partDiscount;

  /// The part's discount in whole rupiah, equal to what the server will take off.
  final num partDiscountAmount;

  final num partTotal;

  /// What is left of the bill discount for the remaining cart.
  final BillDiscount remainingDiscount;
}

/// Whole units only, never above what the line holds. Lines the selection does not mention
/// count as 0, and ids that are not in [lines] are dropped.
SplitSelection normalizeSelection(
  List<CartLine> lines,
  SplitSelection selection,
) {
  final out = <String, num>{};
  for (final line in lines) {
    final raw = selection[line.id];
    final q = raw != null && raw.isFinite ? raw.floor() : 0;
    out[line.id] = min(line.qty, max(0, q));
  }
  return out;
}

/// The lines picked by [selection] and what stays, with a flat line discount divided between
/// the two so no rupiah is lost or invented.
///
/// Shared by [planSplit] (a part to pay) and by moving lines to another held basket: both cut a
/// cart the same way. A line picked whole moves whole, a line picked in part is cut into two
/// lines that keep its id (the cashier is still looking at the same row; the caller gives the
/// moved half a fresh id if it needs one), and a percent line discount follows the units as it is.
({List<CartLine> picked, List<CartLine> remaining}) splitLines(
  List<CartLine> lines,
  SplitSelection selection,
) {
  final chosen = normalizeSelection(lines, selection);
  final picked = <CartLine>[];
  final remaining = <CartLine>[];

  for (final line in lines) {
    final q = chosen[line.id] ?? 0;
    if (q == 0) {
      remaining.add(line);
      continue;
    }
    if (q == line.qty) {
      picked.add(line);
      continue;
    }
    final amount = line.discountAmount ?? 0;
    final partAmount = amount > 0 ? (amount * q / line.qty).round() : 0;
    final restAmount = max(0, amount - partAmount);
    picked.add(
      line.copyWith(
          qty: q, discountAmount: partAmount == 0 ? null : partAmount),
    );
    remaining.add(
      line.copyWith(
        qty: line.qty - q,
        discountAmount: restAmount == 0 ? null : restAmount,
      ),
    );
  }
  return (picked: picked, remaining: remaining);
}

num _sumBase(List<CartLine> lines, POSPreferences? preferences) =>
    totalsOfLines(lines, preferences: preferences).grandTotal;

/// Splits a cart into the part one customer pays now and what stays for the next.
///
/// A line's flat discount is for the whole line, so the part takes `round(amount * q / n)` and
/// the remaining line keeps the rest: no rupiah is lost or invented. A percent line discount
/// follows the units as it is.
///
/// The bill discount follows the same rule at bill level. A percent goes to the part as the same
/// percent (the server recomputes it from the part's own lines). A flat amount is first clamped
/// to the cart total, as the till always did, then shared by value:
/// `share = round(flat * partBase / cartBase)`, and the cart keeps `flat - share`.
SplitPlan planSplit(
  List<CartLine> lines,
  SplitSelection selection,
  BillDiscount billDiscount, {
  POSPreferences? preferences,
}) {
  final divided = splitLines(lines, selection);
  final partLines = divided.picked;
  final remainingLines = divided.remaining;
  final picked = normalizeSelection(lines, selection);
  num selectedQty = 0;
  num totalQty = 0;
  for (final line in lines) {
    selectedQty += picked[line.id] ?? 0;
    totalQty += line.qty;
  }

  final partBase = _sumBase(partLines, preferences);
  final cartBase = _sumBase(lines, preferences);
  final resolved = resolveBillDiscount(billDiscount, cartBase);

  var partDiscount = const BillDiscount();
  var remainingDiscount = const BillDiscount();
  num partDiscountAmount = 0;
  if (resolved.percent > 0) {
    partDiscount = BillDiscount(percent: resolved.percent);
    remainingDiscount = BillDiscount(percent: resolved.percent);
    partDiscountAmount = resolveBillDiscount(partDiscount, partBase).amount;
  } else if (resolved.amount > 0 && cartBase > 0) {
    final share = min(
      (resolved.amount * partBase / cartBase).round(),
      max(0, partBase.floor()),
    );
    final rest = max(0, resolved.amount - share);
    partDiscountAmount = share;
    if (share > 0) partDiscount = BillDiscount(amount: share);
    if (rest > 0) remainingDiscount = BillDiscount(amount: rest);
  }

  return SplitPlan(
    partLines: partLines,
    remainingLines: remainingLines,
    selectedQty: selectedQty,
    isEmpty: selectedQty == 0,
    isAll: totalQty > 0 && selectedQty == totalQty,
    partBase: partBase,
    partDiscount: partDiscount,
    partDiscountAmount: partDiscountAmount,
    partTotal: max(0, partBase - partDiscountAmount),
    remainingDiscount: remainingDiscount,
  );
}
