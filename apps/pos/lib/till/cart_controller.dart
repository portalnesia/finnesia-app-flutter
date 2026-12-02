/*
 * Copyright (c) Portalnesia - All Rights Reserved
 * Unauthorized copying of this file, via any medium is strictly prohibited
 * Proprietary and confidential
 * Written by Putu Aditya <aditya@portalnesia.com>
 */

import 'dart:async';
import 'dart:collection';
import 'dart:math' show max;

import 'package:flutter/foundation.dart';
import 'package:pn_pos/src/pos_calculations.dart';
import 'package:pn_pos/src/pos_cart.dart';
import 'package:pn_pos/src/pos_cart.dart' as pos_cart;
import 'package:pn_pos/src/pos_split.dart';
import 'package:pn_types/src/native/analytics_port.dart';
import 'package:pn_types/src/pos.dart';
import 'package:pn_types/src/product.dart';

/// The basket on the till.
///
/// Every change is a call to the pure functions of `pn_pos` (`addToCart`, `setLineQty`,
/// `removeLine`); this only holds the list, says when it changed, and remembers one more thing:
/// the line that was just removed, so a slipped thumb costs a tap and not a re-scan
/// (`plan/ui/README.md` §3.5).
class CartController extends ChangeNotifier {
  CartController({required this._analytics, this._preferences});

  final AnalyticsPort _analytics;
  final POSPreferences? _preferences;

  List<CartLine> _lines = const [];

  // The last removal only, with the place it sat. One level, on purpose: a cashier who removed
  // three lines by mistake is looking at the cart, and the line they meant is the last one.
  ({CartLine line, int index})? _removed;

  /// A view that cannot be changed from outside, so the only way to alter the basket is through
  /// the methods below, which is where listeners are told.
  List<CartLine> get lines => UnmodifiableListView(_lines);

  /// How many pieces, not how many rows: two of one product is two.
  num get itemCount => _lines.fold<num>(0, (sum, line) => sum + line.qty);

  /// The lines are priced at `sell_price`, and a product with none counts as free, as
  /// `pos-page.tsx` does (`p.sell_price ?? 0`): the server is what refuses a sale it cannot price.
  CartTotals get totals => totalsOfLines(_lines, preferences: _preferences);

  bool get canUndoRemove => _removed != null;

  BillDiscount _billDiscount = const BillDiscount();

  /// The whole-bill discount the cashier typed: a percentage or a flat amount, never both.
  BillDiscount get billDiscount => _billDiscount;

  /// What [billDiscount] comes to against the cart total after line discounts and line tax,
  /// the figure the flat amount has always been taken from. A percent is rounded to a whole
  /// rupiah as the server rounds it, so the total shown is the total posted.
  ResolvedBillDiscount get resolvedBillDiscount =>
      resolveBillDiscount(_billDiscount, totals.grandTotal);

  /// What the customer pays: the cart total less the bill discount. Tax is not reduced.
  num get payable => max(0, totals.grandTotal - resolvedBillDiscount.amount);

  /// What the bill discount comes to against [lines] instead of the cart on screen: the figure a
  /// basket is stored with when its lines are about to change (a flat amount cannot exceed what is
  /// left to pay, a percent is kept as the percent).
  ResolvedBillDiscount resolvedBillDiscountFor(List<CartLine> lines) =>
      resolveBillDiscount(
        _billDiscount,
        totalsOfLines(lines, preferences: _preferences).grandTotal,
      );

  /// A split bill needs two units or more to have two parts: one piece cannot be shared.
  bool get canSplit => itemCount >= 2;

  /// One part of a split bill was paid: the cart keeps only what is left, and the bill discount
  /// that is left with it.
  ///
  /// The lines keep their ids (the cashier is still looking at the same rows), and a removal
  /// remembered from before is forgotten: the basket it belonged to has changed under it.
  void applyPaidPart(SplitPlan plan) {
    _lines = List.of(plan.remainingLines);
    _billDiscount = pos_cart.setBillDiscount(plan.remainingDiscount);
    _removed = null;
    notifyListeners();
  }

  /// Puts [lines] on the till as they are: the ids stay (the cashier is looking at these rows) and
  /// the bill discount stays with the cart, as a flat amount is clamped to the total when it is
  /// paid. Used when merging another basket in and when lines move out to another one.
  ///
  /// An empty list is an empty till, so the discount goes with it.
  void setLines(List<CartLine> lines) {
    _lines = List.of(lines);
    if (_lines.isEmpty) _billDiscount = const BillDiscount();
    _removed = null;
    notifyListeners();
  }

  void setBillDiscount(BillDiscount discount) {
    _billDiscount = pos_cart.setBillDiscount(discount);
    notifyListeners();
  }

  /// Takes a whole basket in place of the one there: what a resumed held basket is.
  ///
  /// The lines get ids of this controller's own. The ones they arrive with come from `addToCart`'s
  /// counter, which starts again at 1 after a restart, so a basket held yesterday would hand its
  /// `line_1` to a cart whose next scan is also `line_1`, and the two would render as one row.
  void replaceAll(
    List<CartLine> lines, {
    BillDiscount billDiscount = const BillDiscount(),
  }) {
    _billDiscount = pos_cart.setBillDiscount(billDiscount);
    _lines = [
      for (final line in lines)
        line.copyWith(id: 'resumed_${++_resumedSequence}'),
    ];
    _removed = null;
    notifyListeners();
  }

  int _resumedSequence = 0;

  void add(Product product) {
    _lines = addToCart(_lines, product);
    notifyListeners();
    unawaited(_analytics.logEvent('tenant_item_added_to_cart'));
  }

  void setQty(String lineId, num qty) {
    if (!_lines.any((line) => line.id == lineId)) return;
    _lines = setLineQty(_lines, lineId, qty);
    notifyListeners();
  }

  void setLineNote(String lineId, String? note) {
    if (!_lines.any((line) => line.id == lineId)) return;
    _lines = pos_cart.setLineNote(_lines, lineId, note);
    notifyListeners();
  }

  /// Percent or amount, never both: the server applies the amount when it is present and ignores
  /// the percentage, so the other kind is cleared.
  void setLineDiscount(String lineId, CartDiscount discount) {
    if (!_lines.any((line) => line.id == lineId)) return;
    _lines = pos_cart.setLineDiscount(_lines, lineId, discount);
    notifyListeners();
  }

  void remove(String lineId) {
    final index = _lines.indexWhere((line) => line.id == lineId);
    if (index < 0) return;
    _removed = (line: _lines[index], index: index);
    _lines = removeLine(_lines, lineId);
    notifyListeners();
    unawaited(_analytics.logEvent('tenant_item_removed_from_cart'));
  }

  /// Puts back the line that was removed last, where it was (or at the end, if the cart is
  /// shorter now). Does nothing when there is nothing to put back.
  void undoRemove() {
    final removed = _removed;
    if (removed == null) return;
    _removed = null;

    // Only a line that carries the same note: a noted line is a specific order, and folding it
    // into a plain one (or the other way round) would hand the kitchen the wrong dish.
    final same = _lines
        .where(
          (line) =>
              line.product.id == removed.line.product.id &&
              line.note == removed.line.note,
        )
        .firstOrNull;
    if (same != null) {
      // The product was rung up again in the meantime. A second row for one product would
      // print twice on the receipt, so the quantities are joined into the row that is there.
      _lines = setLineQty(_lines, same.id, same.qty + removed.line.qty);
    } else {
      final at = removed.index.clamp(0, _lines.length);
      _lines = [..._lines.take(at), removed.line, ..._lines.skip(at)];
    }
    notifyListeners();
  }

  /// Empties the basket. The screen asks first, so there is no undo for this one.
  void clear() {
    final hadLines = _lines.isNotEmpty;
    if (!hadLines && _billDiscount == const BillDiscount()) return;
    _lines = const [];
    _billDiscount = const BillDiscount();
    _removed = null;
    notifyListeners();
    if (hadLines) unawaited(_analytics.logEvent('tenant_cart_cleared'));
  }
}
