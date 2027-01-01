/*
 * Copyright (c) Portalnesia - All Rights Reserved
 * Unauthorized copying of this file, via any medium is strictly prohibited
 * Proprietary and confidential
 * Written by Putu Aditya <aditya@portalnesia.com>
 */

import 'dart:math' show max, min;

import 'package:pn_types/src/pos.dart';
import 'package:pn_types/src/pos_serial.dart';

import 'discount_formula.dart' show lineDiscount;
import 'pos_addon.dart';
import 'pos_bundle_serial.dart';
import 'pos_calculations.dart';
import 'pos_cart.dart';
import 'pos_serial.dart';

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
/// count as 0, and ids that are not in [lines] are dropped. An add-on is not picked: it goes with
/// its menu, so it is not in the result. A line charged by a worker is paid whole: any pick takes
/// all of it, a fraction of a unit included.
SplitSelection normalizeSelection(
  List<CartLine> lines,
  SplitSelection selection,
) {
  final out = <String, num>{};
  for (final line in menuLines(lines)) {
    final raw = selection[line.id];
    final picked = raw != null && raw.isFinite ? raw : 0;
    out[line.id] = line.charge == null
        ? min(line.qty, max(0, picked.floor()))
        : (picked > 0 ? line.qty : 0);
  }
  return out;
}

/// Whether a bill can be shared at all: two parts need two units, and a line charged by a worker is
/// one part whatever its quantity.
bool canSplitCart(List<CartLine> lines) =>
    menuLines(lines)
        .fold<num>(0, (sum, l) => sum + (l.charge == null ? l.qty : 1)) >=
    2;

// The units of every line that move with the menus picked. An add-on moves with its menu: all of it
// when the menu moves whole, so no unit is left behind without one, else its share per menu.
SplitSelection _movedUnits(List<CartLine> lines, SplitSelection chosen) {
  final menuQty = {for (final l in menuLines(lines)) l.id: l.qty};
  return {
    for (final l in lines)
      l.id: switch (l.addon) {
        null => chosen[l.id] ?? 0,
        final addon => switch (chosen[addon.parentId] ?? 0) {
            final menus when menus == menuQty[addon.parentId] => l.qty,
            final menus => min(l.qty, addon.perUnit * menus),
          },
      },
  };
}

/// The lines picked by [selection] and what stays, with a flat line discount divided between
/// the two so no rupiah is lost or invented.
///
/// Shared by [planSplit] (a part to pay) and by moving lines to another held basket: both cut a
/// cart the same way. A line picked whole moves whole, a line picked in part is cut into two
/// lines that keep its id (the cashier is still looking at the same row; the caller gives the
/// moved half a fresh id if it needs one), and a percent line discount follows the units as it is.
///
/// A line moved in part divides its numbers too: each side carries only its own ([picks] says
/// which, see [SerialPicks]).
///
/// The add-ons of a menu are cut as the menu is, so each side keeps them right behind it. Their ids
/// stay too, like the menu's.
({List<CartLine> picked, List<CartLine> remaining}) splitLines(
  List<CartLine> lines,
  SplitSelection selection, [
  SerialPicks picks = const {},
]) {
  final chosen = _movedUnits(lines, normalizeSelection(lines, selection));
  final picked = <CartLine>[];
  final remaining = <CartLine>[];
  final divided = _splitSerialsOf(lines, chosen, picks);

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
    final cut = _cutLine(line, q);
    final serials = divided[line.id];
    final parts =
        line.componentSerials == null ? null : splitBundleSerials(line, q);
    picked.add(
      cut.picked.copyWith(
        serials: serials == null ? cut.picked.serials : serials.picked,
        componentSerials:
            parts == null ? cut.picked.componentSerials : parts.picked,
      ),
    );
    remaining.add(
      cut.remaining.copyWith(
        serials: serials == null ? cut.remaining.serials : serials.remaining,
        componentSerials:
            parts == null ? cut.remaining.componentSerials : parts.remaining,
      ),
    );
  }
  return (picked: picked, remaining: remaining);
}

/// Which numbers move with the units picked, per line id: the IMEIs the cashier ticked on a
/// UNIQUE line, or the units per production number on a BATCH line. A line without a pick moves
/// its last numbers, as does a pick that does not fit the units moved.
typedef SerialPicks = Map<String, SerialPick>;

// Divides the numbers of the lines that move in part. Lines moved whole or not at all keep theirs.
Map<String, ({List<CartSerial> picked, List<CartSerial> remaining})>
    _splitSerialsOf(
  List<CartLine> lines,
  SplitSelection chosen,
  SerialPicks picks,
) {
  final out =
      <String, ({List<CartSerial> picked, List<CartSerial> remaining})>{};
  for (final l in lines) {
    final q = chosen[l.id] ?? 0;
    final serials = l.serials;
    if (q == 0 ||
        q == l.qty ||
        serials == null ||
        serials.isEmpty ||
        productTracking(l.product) == null) {
      continue;
    }
    final pick = picks[l.id];
    // Numbers count the product's own unit: 40 for one box of 40.
    final move = lineBaseQty(l.copyWith(qty: q));
    var result = pick == null ? null : splitLineSerials(l, move, pick);
    if (result is! SplitSerialOk) {
      result = splitLineSerials(l, move, _defaultPick(l, move.floor()));
    }
    if (result case SplitSerialOk(:final picked, :final remaining)) {
      out[l.id] = (picked: picked, remaining: remaining);
    }
  }
  return out;
}

// The last IMEIs of a UNIQUE line, as many as move (BATCH takes from the last lot on its own).
SerialPick _defaultPick(CartLine line, int move) {
  if (productTracking(line.product) != SerialTracking.unique) {
    return const SerialPick();
  }
  final serials = line.serials ?? const <CartSerial>[];
  final start = max(0, serials.length - move);
  return SerialPick(numbers: [for (final s in serials.skip(start)) s.number]);
}

// One line cut into [q] units and the rest, with what is for the whole line shared by units.
({CartLine picked, CartLine remaining}) _cutLine(CartLine line, num q) {
  // A priced or promoted line is split by its parts: the cashier's step as on a plain line, the
  // starting discount on both sides. Its promotions and the formula built from them depend on
  // the quantity, so both sides drop them and the caller works them out again.
  if (hasPricingParts(line)) {
    return _shareFlat(
      line.copyWith(
        promotions: null,
        discountFormula: null,
        excludesHeaderDiscount: null,
      ),
      q,
      line.discountAmount ?? 0,
    );
  }
  final formula = line.discountFormula;
  // A formula without a step off the line total follows the units: a percent does, and so does an
  // amount off every unit. With one, the whole-line
  // discount it comes to is shared like a flat discount and the formula is dropped on both
  // sides.
  if (formula != null && formula.isNotEmpty) {
    if (!formula.contains('#')) {
      return (
        picked: line.copyWith(qty: q),
        remaining: line.copyWith(qty: line.qty - q),
      );
    }
    return _shareFlat(
      line.copyWith(discountFormula: null, discountPercent: null),
      q,
      lineDiscount(
        gross: line.qty * linePrice(line),
        units: lineOwnUnits(line),
        discountFormula: formula,
      ),
    );
  }
  return _shareFlat(line, q, line.discountAmount ?? 0);
}

// The part takes `round(amount * q / n)` and the rest keeps what is left: no rupiah is lost or
// invented.
({CartLine picked, CartLine remaining}) _shareFlat(
  CartLine line,
  num q,
  num amount,
) {
  final partAmount = amount > 0 ? (amount * q / line.qty).round() : 0;
  final restAmount = max(0, amount - partAmount);
  return (
    picked: line.copyWith(
      qty: q,
      discountAmount: partAmount == 0 ? null : partAmount,
    ),
    remaining: line.copyWith(
      qty: line.qty - q,
      discountAmount: restAmount == 0 ? null : restAmount,
    ),
  );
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

  /// The numbers the cashier chose to move with the part; see [splitLines].
  SerialPicks picks = const {},
}) {
  final divided = splitLines(lines, selection, picks);
  final partLines = divided.picked;
  final remainingLines = divided.remaining;
  // Items as the cashier counts them: add-ons are not picked and not counted.
  final selectedQty = normalizeSelection(lines, selection)
      .values
      .fold<num>(0, (sum, q) => sum + q);
  final totalQty = cartItemCount(lines);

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
