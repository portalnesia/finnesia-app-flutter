/*
 * Copyright (c) Portalnesia - All Rights Reserved
 * Unauthorized copying of this file, via any medium is strictly prohibited
 * Proprietary and confidential
 * Written by Putu Aditya <aditya@portalnesia.com>
 */

// The numbers of a bundle line at the till. A bundle sells its components, so its numbers belong
// to the components that carry numbers: one list per component, needed for recipe quantity x
// bundles. The checkout sends them as one flat list on the bundle line; the server gives each
// number to the component that holds it.
//
// Most checks do not need to know about bundles: serialView turns a numbered bundle into one line
// per component, and the plain number helpers (pay gate, duplicates, number dialog) work on those.
//
// Ported from `finnesia-monorepo/packages/shared/src/pos/pos-bundle-serial.ts`.

// ignore_for_file: invalid_annotation_target (freezed reads json_serializable's options from the factory constructor, which is the pattern its docs prescribe)

import 'dart:math' show max, min;

import 'package:freezed_annotation/freezed_annotation.dart';
import 'package:pn_types/src/pos_serial.dart';
import 'package:pn_types/src/product.dart';

import 'pos_cart.dart';
import 'pos_serial.dart';

part 'pos_bundle_serial.freezed.dart';
part 'pos_bundle_serial.g.dart';

/// A numbered component of a bundle, as the line keeps it so the till can count it offline.
///
/// JSON (the source's keys) because a held basket keeps it inside its stored lines.
@freezed
abstract class BundleSerialComponent with _$BundleSerialComponent {
  const factory BundleSerialComponent({
    required String productId,
    required String name,
    required SerialTracking tracking,

    /// Units of the component in one bundle.
    required num perUnit,
  }) = _BundleSerialComponent;

  factory BundleSerialComponent.fromJson(Map<String, dynamic> json) =>
      _$BundleSerialComponentFromJson(json);
}

/// The numbers of a bundle line, per component product id.
typedef ComponentSerials = Map<String, List<CartSerial>>;

// BundleRecipeRow / BundleRecipeProduct (the recipe rows of `GET /products/:id`
// `bundle_components`) come from `pn_types` `product.dart`.

const _separator = '::';

/// The numbered components of a bundle recipe, which the server already flattens to the leaves of
/// nested bundles. Like the checkout's expansion (`bundle_expander.go` Expand), only stocked leaves
/// count and a product listed twice is one component.
List<BundleSerialComponent> bundleComponentsFromRecipe(
  List<BundleRecipeRow>? rows,
) {
  final out = <BundleSerialComponent>[];
  for (final r in rows ?? const <BundleRecipeRow>[]) {
    final tracking = r.product?.serialTracking;
    final quantity = r.quantity ?? 0;
    // `Number(r.quantity) || 0`: NaN counts as none.
    final perUnit = quantity.isNaN ? 0 : quantity;
    if (r.type != ProductType.inventory || tracking == null || perUnit <= 0) {
      continue;
    }
    final at = out.indexWhere((c) => c.productId == r.productId);
    if (at >= 0) {
      out[at] = out[at].copyWith(perUnit: out[at].perUnit + perUnit);
    } else {
      final name = r.product?.name;
      out.add(
        BundleSerialComponent(
          productId: r.productId,
          name: name ?? r.productId,
          tracking: tracking,
          perUnit: perUnit,
        ),
      );
    }
  }
  return out;
}

/// Whether a line is a bundle with at least one numbered component.
bool numberedBundle(CartLine line) => (line.bundleComponents?.length ?? 0) > 0;

/// The id [serialView] gives one component of a bundle line.
String bundleSerialLineId(String lineId, String productId) =>
    '$lineId$_separator$productId';

/// The bundle line and component behind a [serialView] id; null for an ordinary line.
({String lineId, String productId})? componentOfSerialLineId(String id) {
  final at = id.lastIndexOf(_separator);
  if (at < 0) return null;
  return (
    lineId: id.substring(0, at),
    productId: id.substring(at + _separator.length),
  );
}

/// One component of a bundle line as an ordinary numbered line: "Paket HP · HP", recipe x
/// bundles.
CartLine componentLine(CartLine line, BundleSerialComponent c) => CartLine(
      id: bundleSerialLineId(line.id, c.productId),
      product: Product(
        id: c.productId,
        name: '${line.product.name} · ${c.name}',
        unitId: line.product.unitId,
        serialTracking: c.tracking,
      ),
      qty: c.perUnit * line.qty,
      serials: line.componentSerials?[c.productId] ?? const [],
    );

// A numbered line in the product's own unit, a box of 40 as 40. It names no unit any more, or the
// number helpers would count its content a second time.
CartLine _ownUnitLine(CartLine line) =>
    productTracking(line.product) == null || lineUnit(line).isOwn
        ? line
        : line.copyWith(
            qty: lineBaseQty(line),
            unitId: null,
            unitFactor: null,
          );

/// The lines as the number checks see them: a numbered bundle becomes one line per component, and a
/// numbered line in another unit counts the product's own. Only for reading numbers: its qty is not
/// the line's, so nothing but `serials` may be copied back to the cart.
List<CartLine> serialView(List<CartLine> lines) => [
      for (final l in lines)
        if (numberedBundle(l))
          for (final c in l.bundleComponents!) componentLine(l, c)
        else
          _ownUnitLine(l),
    ];

/// One component's numbers replaced; a component left with none is dropped. The bundle count
/// stays.
List<CartLine> setComponentSerials(
  List<CartLine> lines,
  String lineId,
  String productId,
  List<CartSerial> serials,
) =>
    [
      for (final l in lines)
        if (l.id != lineId)
          l
        else
          l.copyWith(componentSerials: _withComponent(l, productId, serials)),
    ];

// A replaced component keeps its place among the others, as a key set on a JavaScript object does.
ComponentSerials _withComponent(
  CartLine line,
  String productId,
  List<CartSerial> serials,
) {
  final next = <String, List<CartSerial>>{...?line.componentSerials};
  if (serials.isEmpty) {
    next.remove(productId);
  } else {
    next[productId] = [...serials];
  }
  return next;
}

/// The `serial_numbers` of a bundle line: every component's numbers in one list, a lot with its
/// units. Null for a line that is not a numbered bundle, so the caller falls back to the line's
/// own.
List<POSSerialAssignmentInput>? bundleCheckoutPayload(CartLine line) {
  if (!numberedBundle(line)) return null;
  return [
    for (final c in line.bundleComponents!)
      for (final s
          in line.componentSerials?[c.productId] ?? const <CartSerial>[])
        c.tracking == SerialTracking.unique
            ? POSSerialAssignmentInput(number: s.number)
            : POSSerialAssignmentInput(number: s.number, quantity: s.quantity),
  ];
}

/// The component numbers that still fit [qty] bundles: IMEIs from the first, lots trimmed from
/// the last.
ComponentSerials? trimComponentSerials(CartLine line, num qty) {
  final current = line.componentSerials;
  if (current == null) return null;
  final out = <String, List<CartSerial>>{};
  for (final c in line.bundleComponents ?? const <BundleSerialComponent>[]) {
    final list = current[c.productId];
    if (list == null) continue;
    final room = c.perUnit * qty;
    var over = serialsFilled(list) - room;
    final kept = [...list];
    for (var i = kept.length - 1; i >= 0 && over > 0; i--) {
      final take = min(kept[i].quantity, over);
      kept[i] = kept[i].copyWith(quantity: kept[i].quantity - take);
      over -= take;
    }
    final left = [
      for (final s in kept)
        if (s.quantity > 0) s,
    ];
    if (left.isNotEmpty) out[c.productId] = left;
  }
  return out;
}

/// Two bundle lines folded into one: per component, [b]'s numbers follow [a]'s and a shared lot
/// adds up.
ComponentSerials foldComponentSerials(
    ComponentSerials? a, ComponentSerials? b) {
  final ids = {...?a?.keys, ...?b?.keys};
  return {
    for (final id in ids)
      id: foldSerials(a?[id] ?? const [], b?[id] ?? const []),
  };
}

/// A bundle line's numbers divided when [move] bundles leave it: each component gives up its last
/// numbers.
({ComponentSerials picked, ComponentSerials remaining}) splitBundleSerials(
  CartLine line,
  num move,
) {
  final picked = <String, List<CartSerial>>{};
  final remaining = <String, List<CartSerial>>{};
  for (final c in line.bundleComponents ?? const <BundleSerialComponent>[]) {
    final pseudo = componentLine(line, c);
    final serials = pseudo.serials ?? const <CartSerial>[];
    if (serials.isEmpty) continue;
    final units = c.perUnit * move;
    // `slice(Math.max(0, length - units))`: JavaScript truncates a fractional start.
    final start = max(0, serials.length - units).truncate();
    final pick = c.tracking == SerialTracking.unique
        ? SerialPick(numbers: [for (final s in serials.skip(start)) s.number])
        : const SerialPick();
    switch (splitLineSerials(pseudo, units, pick)) {
      case SplitSerialOk(picked: final p, remaining: final r):
        if (p.isNotEmpty) picked[c.productId] = p;
        if (r.isNotEmpty) remaining[c.productId] = r;
      case SplitSerialFailed():
        remaining[c.productId] = [...serials];
    }
  }
  return (picked: picked, remaining: remaining);
}
