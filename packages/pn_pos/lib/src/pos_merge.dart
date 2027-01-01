/*
 * Copyright (c) Portalnesia - All Rights Reserved
 * Unauthorized copying of this file, via any medium is strictly prohibited
 * Proprietary and confidential
 * Written by Putu Aditya <aditya@portalnesia.com>
 */

import 'package:pn_types/src/pos_promotion.dart';

import 'pos_addon.dart';
import 'pos_bundle_serial.dart';
import 'pos_cart.dart';
import 'pos_hold.dart';
import 'pos_serial.dart';

/// Longest memo a merged basket may carry.
///
/// Two memos joined as `target / source` can outgrow what the cashier ever typed, and the memo is
/// sent as `notes` of the checkout. The monorepo's `POSCheckoutDTO.notes` carries no length
/// validation (the column is `text`), so this is the till's own ceiling rather than the server's:
/// long enough that no real memo is cut, short enough that a basket merged many times cannot grow
/// without bound. The web twin (`pos-merge.ts`) has to use the same figure.
const int maxMergedMemoLength = 500;

bool _hasFlatDiscount(CartLine line) => (line.discountAmount ?? 0) > 0;

bool _discountPartsFold(CartLine a, CartLine b) {
  if (hasPricingParts(a) || hasPricingParts(b)) {
    final ia = a.initialDiscount?.formula ?? '';
    final ib = b.initialDiscount?.formula ?? '';
    if (ia != ib || ia.contains('#')) return false;
    return (a.initialDiscountOverridden ?? false) ==
        (b.initialDiscountOverridden ?? false);
  }
  final fa = a.discountFormula ?? '';
  final fb = b.discountFormula ?? '';
  if (fa.isEmpty && fb.isEmpty) return true;
  return fa == fb && !fa.contains('#');
}

bool _sameDiscounts(CartLine a, CartLine b) =>
    _discountPartsFold(a, b) &&
    !_hasFlatDiscount(a) &&
    !_hasFlatDiscount(b) &&
    (a.discountPercent ?? 0) == (b.discountPercent ?? 0);

// Add-ons in the order two menus with the same picks agree on, whatever order they were picked in.
// `List.sort` is not stable while the source's `Array.sort` is, so equal keys keep their order by
// index.
List<CartLine> _byAddonKey(List<CartLine> addons) {
  if (addons.length < 2) return addons;
  final keyed = [
    for (final (i, l) in addons.indexed) (index: i, key: addonKey(l), line: l),
  ]..sort((a, b) {
      final byKey = a.key.compareTo(b.key);
      return byKey != 0 ? byKey : a.index - b.index;
    });
  return [for (final e in keyed) e.line];
}

bool _addonsFold(List<CartLine> a, List<CartLine> b) {
  final others = _byAddonKey(b);
  return _byAddonKey(a)
      .indexed
      .every((entry) => _sameDiscounts(entry.$2, others[entry.$1]));
}

/// Whether [b] can be added into [a] as one more of the same row (`plan/gabung-nota` K4).
///
/// Same product **and** unit (with the same content), no note on either, no flat discount on either,
/// the same percent discount, and the same salesperson (`''` counts as none, as in JavaScript). A
/// noted line is a specific order and a flat discount belongs to one row's quantity
/// (dividing it back out later would invent or lose rupiah), so neither is ever folded; a
/// differently-owned line likewise, or the merged row would book two salespeople's goods to one.
///
/// A line that carries a formula folds only with a line carrying the same one, and never when it
/// has a rupiah step (#): that step is for the whole line, like a flat discount. A priced or
/// promoted line folds by its parts, not by its formula: the promotions come from the quantity
/// and are worked out again once the lines are joined. The starting discount has to be the same
/// and changed (or not) by the cashier alike, and a rupiah step in it is for the whole line.
///
/// [addonsA] and [addonsB] are the add-ons of each, left out for lines that have none: two menus
/// join only with the same picks, and only when every add-on of one could join its counterpart
/// too. An add-on never joins on its own; it goes where its menu goes. Neither does a line charged
/// by a worker: it is billed as they wrote it, and marked paid by its own line.
bool canFoldLines(
  CartLine a,
  CartLine b, {
  List<CartLine> addonsA = const [],
  List<CartLine> addonsB = const [],
}) =>
    !isAddonLine(a) &&
    !isAddonLine(b) &&
    a.charge == null &&
    b.charge == null &&
    a.product.id == b.product.id &&
    a.product.unitId == b.product.unitId &&
    sameLineUnit(a, b) &&
    a.note == null &&
    b.note == null &&
    (a.salesId ?? '') == (b.salesId ?? '') &&
    _sameDiscounts(a, b) &&
    menuConfigKey(a, addonsA) == menuConfigKey(b, addonsB) &&
    _addonsFold(addonsA, addonsB);

/// Adds [incoming] to [target]: rows that fold ([canFoldLines]) have their quantities added into
/// the row already there; any other line is appended with a fresh id.
///
/// Order: the target's rows first, then the new ones in the order of the source. A line that folds
/// keeps the target's id. The fresh id for the rest matters: two baskets each hold a `line_1`, and
/// putting both in one cart would otherwise give two rows one id. Neither input is changed.
List<CartLine> mergeLines(List<CartLine> target, List<CartLine> incoming) =>
    mergeLinesTracked(target, incoming).lines;

/// [mergeLines], also saying which line each incoming line ended up in (incoming id → merged id).
///
/// A menu brings its add-ons: onto the add-ons of the menu it joins, or right behind it. A visit
/// charge both baskets hold is billed once: the target's line stays and the other is dropped.
({List<CartLine> lines, Map<String, String> idMap}) mergeLinesTracked(
  List<CartLine> target,
  List<CartLine> incoming,
) {
  final merged = [...target];
  final idMap = <String, String>{};
  final hostAddons = addonsByMenu(merged);
  final incomingAddons = addonsByMenu(incoming);
  // Units the add-ons already in [merged] gain, applied once at the end. An add-on's quantity
  // decides nothing above, so nothing reads the older figure meanwhile.
  final gained = <String, num>{};
  for (final line in incoming) {
    // Handled with its menu.
    if (idMap.containsKey(line.addon?.parentId)) continue;
    final addons = incomingAddons[line.id] ?? const <CartLine>[];
    final charge = line.charge;
    final same = charge == null
        ? null
        : merged.where((l) => l.charge?.id == charge.id).firstOrNull;
    if (same != null) {
      for (final l in [line, ...addons]) {
        idMap[l.id] = same.id;
      }
      continue;
    }
    final at = merged.indexWhere(
      (m) => canFoldLines(
        m,
        line,
        addonsA: hostAddons[m.id] ?? const [],
        addonsB: addons,
      ),
    );
    if (at == -1) {
      final id = newLineId();
      merged.add(line.copyWith(id: id));
      idMap[line.id] = id;
      final moved = [
        for (final l in addons)
          l.copyWith(
            id: idMap[l.id] = newLineId(),
            addon: l.addon?.copyWith(parentId: id),
          ),
      ];
      merged.addAll(moved);
      if (moved.isNotEmpty) hostAddons[id] = moved;
    } else {
      final host = merged[at] = _fold(merged[at], line);
      idMap[line.id] = host.id;
      final hosts = _byAddonKey(hostAddons[host.id] ?? const []);
      for (final (i, l) in _byAddonKey(addons).indexed) {
        final id = idMap[l.id] = hosts[i].id;
        gained[id] = (gained[id] ?? 0) + l.qty;
      }
    }
  }
  return (
    lines: [
      for (final l in merged)
        if (gained[l.id] case final units?)
          l.copyWith(qty: l.qty + units)
        else
          l,
    ],
    idMap: idMap,
  );
}

// [line] added into [host]. The numbers go with their units: an IMEI on both sides is refused
// before a merge gets here (`basketSerialConflicts`); a lot on both sides adds up.
CartLine _fold(CartLine host, CartLine line) {
  final serials = host.serials != null || line.serials != null
      ? foldSerials(host.serials ?? const [], line.serials ?? const [])
      : null;
  final componentSerials =
      host.componentSerials != null || line.componentSerials != null
          ? foldComponentSerials(host.componentSerials, line.componentSerials)
          : null;
  return host.copyWith(
    qty: host.qty + line.qty,
    serials: serials,
    componentSerials: componentSerials,
    bundleComponents: host.bundleComponents ?? line.bundleComponents,
  );
}

/// [overrides] without an entry that is equal in every field to one before it. Two logs joined can
/// hold the same entry twice (a line moved in part has its entries on both sides, and moving it
/// back joins them): the sale is logged once.
List<CartDiscountOverride> _withoutRepeats(
  Iterable<CartDiscountOverride> overrides,
) =>
    overrides.toSet().toList();

/// The promotion state of a merged basket: the promotions picked or taken off in either basket
/// stay so, and the source's override log follows its lines to where they were merged, without an
/// entry the target already holds.
CartPromotionHeader mergePromotionHeader(
  CartPromotionHeader target,
  CartPromotionHeader source,
  Map<String, String> idMap,
) =>
    CartPromotionHeader(
      manualPromotionIds: {
        ...target.manualPromotionIds,
        ...source.manualPromotionIds,
      }.toList(),
      excludedPromotionIds: {
        ...target.excludedPromotionIds,
        ...source.excludedPromotionIds,
      }.toList(),
      discountOverrides: _withoutRepeats([
        ...target.discountOverrides,
        for (final o in source.discountOverrides)
          o.lineId == null
              ? o
              : o.copyWith(lineId: idMap[o.lineId] ?? o.lineId),
      ]),
    );

/// The promotion state of both baskets when lines move from the basket [source] belongs to into
/// another ([target], empty for a new basket), the way [mergePromotionHeader] follows a merge.
///
/// [idMap] is what [mergeLinesTracked] says of the moved lines (moved id → id in the basket moved
/// into); [staying] are the ids of the lines left behind, a line moved in part among them.
///
/// The override log entries of a moved line go with it, under its new id, and so do the
/// promotions taken off it (an id of [source]'s taken-off promotions that a promotion entry on the
/// line names). What stays keeps every entry that is still
/// about one of its own lines, and the ones on the whole sale; an entry of a line moved whole is
/// gone from it. A line moved in part has its entries on both sides. The picks of hand-picked
/// promotions and the promotions taken off stay with [source]'s basket: they are its own choices.
({CartPromotionHeader target, CartPromotionHeader left}) movePromotionHeader({
  required CartPromotionHeader source,
  CartPromotionHeader target = const CartPromotionHeader(),
  required Set<String> staying,
  required Map<String, String> idMap,
}) {
  bool moved(CartDiscountOverride o) =>
      o.lineId != null && idMap.containsKey(o.lineId);
  final carried = [
    for (final o in source.discountOverrides)
      if (moved(o)) o.copyWith(lineId: idMap[o.lineId]),
  ];
  return (
    target: target.copyWith(
      excludedPromotionIds: {
        ...target.excludedPromotionIds,
        for (final o in carried)
          if (o.kind == POSDiscountOverrideKind.promotion &&
              source.excludedPromotionIds.contains(o.promotionId))
            o.promotionId!,
      }.toList(),
      discountOverrides: _withoutRepeats([
        ...target.discountOverrides,
        ...carried,
      ]),
    ),
    left: source.copyWith(
      discountOverrides: [
        for (final o in source.discountOverrides)
          if (!moved(o) || staying.contains(o.lineId)) o,
      ],
    ),
  );
}

/// What merging the header of one basket into another came to.
class MergedHeader {
  const MergedHeader({
    required this.header,
    required this.droppedDiscount,
    required this.customerReplaced,
  });

  /// The target with its empty fields filled in from the source. Its lines and label are the
  /// target's, untouched: the caller sets the merged lines.
  final HeldOrderDraft header;

  /// The source's bill discount, which is not carried over (the target's is used). Empty when the
  /// source had none. The confirmation names it, so the cashier is not surprised by a lower
  /// discount.
  final BillDiscount droppedDiscount;

  /// The source had a customer and the target had another one: the source's is gone from the
  /// merged basket.
  final bool customerReplaced;
}

String? _filled(String? value) {
  final trimmed = (value ?? '').trim();
  return trimmed.isEmpty ? null : trimmed;
}

/// Merges the header of [source] into [target] (`plan/gabung-nota` K2, K3).
///
/// The merged basket is the target's. A field the target left empty (customer, table, queue
/// number) is filled from the source; one it already has is kept. The sales channel is always the
/// target's, never filled from the source. The memo is the one field both
/// can fill: when they differ it becomes `target / source`, cut to [maxMergedMemoLength]. The bill
/// discount is the target's and the source's is reported in [MergedHeader.droppedDiscount].
MergedHeader mergeHeldHeader(HeldOrderDraft target, HeldOrder source) {
  final targetCustomer = _filled(target.customerId);
  final sourceCustomer = _filled(source.customerId);

  final targetMemo = _filled(target.customerMemo);
  final sourceMemo = _filled(source.customerMemo);
  String? memo;
  if (targetMemo == null) {
    memo = sourceMemo;
  } else if (sourceMemo == null || sourceMemo == targetMemo) {
    memo = targetMemo;
  } else {
    memo = '$targetMemo / $sourceMemo';
    if (memo.length > maxMergedMemoLength) {
      memo = memo.substring(0, maxMergedMemoLength);
    }
  }

  final keptCustomer = targetCustomer ?? sourceCustomer;
  final targetItem = _filled(target.activityItemId);
  return MergedHeader(
    // The pricing and the name travel with the customer they belong to.
    header: (targetCustomer == null && sourceCustomer != null
            ? target.copyWith(
                customerPriceCategoryId: source.customerPriceCategoryId,
                customerDiscountCategoryId: source.customerDiscountCategoryId,
                customerDiscountFormula: source.customerDiscountFormula,
              )
            : target)
        .copyWith(
      customerId: keptCustomer,
      // No customer kept, no name: a stray one would name nobody on the bill.
      customerName: keptCustomer == null
          ? null
          : (targetCustomer == null
              ? source.customerName
              : target.customerName),
      customerMemo: memo,
      tableNumber: _filled(target.tableNumber) ?? _filled(source.tableNumber),
      queueNumber: _filled(target.queueNumber) ?? _filled(source.queueNumber),
      // The kept basket's channel prices the merged one. A kept basket on the outlet's default
      // (no channel stored) stays there: the source's channel does not fill it in.
      salesChannelId: _filled(target.salesChannelId),
      // Always the target's salesperson, like the channel: the source's lines that name
      // another salesperson were stamped by the caller, so the merged bill keeps its own.
      // No salesperson on the target, no name: a stray one would name nobody.
      salesId: _filled(target.salesId),
      salesName: _filled(target.salesId) == null ? null : target.salesName,
      // One sale is paid for one activity item: the target's wins, the source's fills a target
      // without one. The label goes with its id.
      activityItemId: targetItem ?? _filled(source.activityItemId),
      activityItemLabel: targetItem == null
          ? (_filled(source.activityItemId) == null
              ? null
              : source.activityItemLabel)
          : target.activityItemLabel,
      removedChargeIds: {
        ...target.removedChargeIds,
        ...source.removedChargeIds,
      }.toList(),
    ),
    droppedDiscount: heldBillDiscount(source),
    customerReplaced: sourceCustomer != null &&
        targetCustomer != null &&
        sourceCustomer != targetCustomer,
  );
}
