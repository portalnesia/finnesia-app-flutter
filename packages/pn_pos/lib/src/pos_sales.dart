/*
 * Copyright (c) Portalnesia - All Rights Reserved
 * Unauthorized copying of this file, via any medium is strictly prohibited
 * Proprietary and confidential
 * Written by Putu Aditya <aditya@portalnesia.com>
 */

import 'js_compat.dart';
import 'pos_cart.dart';

/// Whether a salesperson id counts as present. `''` is absent everywhere sales are
/// compared: JavaScript treats it as falsy (`a || b`), and Dart's `??` would let it win
/// (`.claude/rules/patterns.md` §1.1).
bool _hasSales(String? id) => id != null && id.isNotEmpty;

/// Lines without a salesperson of their own take the bill's as theirs, so they keep it
/// when they leave their basket. Lines with one, and every line when the bill has none,
/// are returned as they are — the same list, untouched.
///
/// Ported from `stampHeaderSales` in `finnesia-monorepo/packages/shared/src/pos/pos-sales.ts`
/// @ 7b014eb6; the header travels as two named params instead of one object.
List<CartLine> stampHeaderSales(
  List<CartLine> lines, {
  String? salesId,
  String? salesName,
}) {
  if (!_hasSales(salesId)) return lines;
  return [
    for (final l in lines)
      _hasSales(l.salesId)
          ? l
          : l.copyWith(salesId: salesId, salesName: salesName),
  ];
}

/// The salesperson a line is booked to: its own, else the bill's, else none.
///
/// Ported from `effectiveLineSales` in the same file. The name falls back only with a
/// non-empty id, because a name behind an empty id would name nobody (`orAbsent` drops
/// the id, and a stray name would then sit next to no salesperson).
({String? id, String? name}) effectiveLineSales(
  CartLine line, {
  String? salesId,
  String? salesName,
}) {
  if (_hasSales(line.salesId)) return (id: line.salesId, name: line.salesName);
  final headerId = orAbsent(salesId);
  if (headerId == null) return (id: null, name: null);
  return (id: headerId, name: salesName);
}
