/*
 * Copyright (c) Portalnesia - All Rights Reserved
 * Unauthorized copying of this file, via any medium is strictly prohibited
 * Proprietary and confidential
 * Written by Putu Aditya <aditya@portalnesia.com>
 */

// How the till's cart meets the numbers on hand: what the number dialog offers a line, how a typed
// or scanned number is checked, and the production numbers filled in as units are added. Pure
// functions over the cart and the device's cached numbers; the till and the dialog call them.
//
// Ported from `finnesia-monorepo/apps/web/src/components/pos/pos-serial-cart.ts`. The dialog's row
// and option types (`SerialDialogRow`, `SerialPickOption` of
// `packages/ui/src/composites/serial-number-dialog.tsx`) come along, so the dialog widget reads
// what these functions answer.

import 'dart:math' show max, min;

import 'package:freezed_annotation/freezed_annotation.dart';
import 'package:pn_types/src/pos_serial.dart';

import 'pos_bundle_serial.dart';
import 'pos_cart.dart';
import 'pos_serial.dart';
import 'pos_serial_cache.dart';

part 'pos_serial_cart.freezed.dart';

/// One number listed in the number dialog.
@freezed
abstract class SerialDialogRow with _$SerialDialogRow {
  const factory SerialDialogRow({
    required String number,

    /// Always 1 for a serial number (kind UNIQUE).
    required num quantity,
    String? expiryDate,
    String? note,

    /// What the warehouse still holds of it.
    num? available,

    /// Past its expiry date: still allowed out, marked so nobody takes it by accident.
    bool? expired,

    /// Typed or scanned while offline and not in the device's stock list yet.
    bool? unseen,
  }) = _SerialDialogRow;
}

/// A number the dialog offers to pick, from the numbers on hand.
@freezed
abstract class SerialPickOption with _$SerialPickOption {
  const factory SerialPickOption({
    /// Stable id of the option: the serial number id, else the number.
    required String value,
    required String number,

    /// What is left of it for this line.
    required num quantity,
    String? expiryDate,
    String? note,
    bool? expired,
    bool? unseen,
  }) = _SerialPickOption;
}

/// Why a typed or scanned number was not taken.
enum SerialResolveReason {
  /// The IMEI is on another line of this cart.
  cart,

  /// The IMEI is in a held basket on this device.
  held,

  /// Not on hand, and the device is online (or the server did not know it either).
  notAvailable,
}

/// What [resolveSerialNumber] came to.
@freezed
sealed class SerialResolve with _$SerialResolve {
  const factory SerialResolve.ok(SerialDialogRow row) = SerialResolveOk;
  const factory SerialResolve.refused(SerialResolveReason reason) =
      SerialResolveRefused;
}

// What of each number of a product the other lines of the cart and the held baskets already hold.
Map<String, num> _usedElsewhere(
  List<CartLine> lines,
  String lineId,
  String productId,
  List<TakenSerial> taken,
) {
  final used = <String, num>{};
  void add(String number, num quantity) {
    final key = serialKey(number);
    used[key] = (used[key] ?? 0) + quantity;
  }

  for (final l in lines) {
    if (l.id == lineId || l.product.id != productId) continue;
    for (final s in l.serials ?? const <CartSerial>[]) {
      add(s.number, s.quantity);
    }
  }
  for (final t in taken) {
    if (t.productId == productId) add(t.number, t.quantity);
  }
  return used;
}

// Whether a lot's expiry date has passed on the device's date (`YYYY-MM-DD`; a lot dated today is
// still good).
bool _expiredOn(String? expiry, String today) =>
    expiry != null &&
    expiry.isNotEmpty &&
    serialDateOnly(expiry).compareTo(today) < 0;

/// The numbers the dialog of one line offers: the product's numbers on hand at the outlet, less
/// what the rest of the cart and the held baskets already hold. An IMEI held elsewhere is not
/// offered at all; a lot is offered with what is left of it.
///
/// For a bundle component pass the `serialView` lines, so the component line and the plain lines
/// of the same product count against each other.
List<SerialPickOption> serialOptionsFor(
  CartLine line,
  List<CartLine> lines,
  List<POSSerialNumber> numbers,
  List<TakenSerial> taken,
  String today,
) {
  final used = _usedElsewhere(lines, line.id, line.product.id, taken);
  return [
    for (final lot in cachedLotsOf(numbers, line.product.id))
      if (lot.quantity - (used[serialKey(lot.number)] ?? 0) > 0)
        SerialPickOption(
          value: lot.serialNumberId ?? lot.number,
          number: lot.number,
          quantity: lot.quantity - (used[serialKey(lot.number)] ?? 0),
          expiryDate: lot.expiryDate,
          expired: _expiredOn(lot.expiryDate, today),
        ),
  ];
}

/// A number typed or scanned in a line's dialog. An IMEI already elsewhere in the cart or in a held
/// basket is refused with where it is. A number on hand is taken with what is left of it. A number
/// the device has not seen is taken only while [offline], marked unseen: the server decides when
/// the sale is sent. [online] is the server's answer for this number while connected (null: not on
/// hand, or not asked).
SerialResolve resolveSerialNumber({
  required String number,
  required CartLine line,
  required List<CartLine> lines,
  required List<POSSerialNumber> numbers,
  required List<TakenSerial> taken,
  required String today,
  required bool offline,
  POSSerialNumber? online,
}) {
  final key = serialKey(number);
  final productId = line.product.id;
  if (productTracking(line.product) == SerialTracking.unique) {
    final inCart = lines.any(
      (l) =>
          l.id != line.id &&
          l.product.id == productId &&
          (l.serials ?? const <CartSerial>[])
              .any((s) => serialKey(s.number) == key),
    );
    if (inCart) return const SerialResolve.refused(SerialResolveReason.cart);
    if (taken
        .any((t) => t.productId == productId && serialKey(t.number) == key)) {
      return const SerialResolve.refused(SerialResolveReason.held);
    }
  }
  final option = serialOptionsFor(line, lines, numbers, taken, today)
      .where((o) => serialKey(o.number) == key)
      .firstOrNull;
  if (option != null) return SerialResolve.ok(_rowOfOption(option));
  if (online != null && online.productId == productId) {
    final expiry =
        online.expiryDate == null ? null : serialDateOnly(online.expiryDate);
    return SerialResolve.ok(
      SerialDialogRow(
        number: online.number,
        quantity: 1,
        expiryDate: expiry,
        available: online.quantity,
        expired: _expiredOn(expiry, today),
      ),
    );
  }
  if (offline && key.isNotEmpty) {
    return SerialResolve.ok(
      SerialDialogRow(number: number.trim(), quantity: 1, unseen: true),
    );
  }
  return const SerialResolve.refused(SerialResolveReason.notAvailable);
}

SerialDialogRow _rowOfOption(SerialPickOption o) => SerialDialogRow(
      number: o.number,
      quantity: 1,
      expiryDate: o.expiryDate,
      available: o.quantity,
      expired: o.expired,
    );

/// A line's numbers as the dialog lists them.
List<SerialDialogRow> serialRowsOf(
  CartLine line,
  List<SerialPickOption> options,
) =>
    [
      for (final s in line.serials ?? const <CartSerial>[])
        SerialDialogRow(
          number: s.number,
          quantity: s.quantity,
          expiryDate: s.expiryDate,
          available: options
              .where((o) => serialKey(o.number) == serialKey(s.number))
              .firstOrNull
              ?.quantity,
          unseen: s.unseen,
        ),
    ];

/// The dialog's rows back as the cart keeps them, with the number id of each number on hand.
List<CartSerial> cartSerialsOf(
  List<SerialDialogRow> rows,
  List<POSSerialNumber> numbers,
  String productId,
) =>
    [
      for (final r in rows) _cartSerialOf(r, numbers, productId),
    ];

CartSerial _cartSerialOf(
  SerialDialogRow r,
  List<POSSerialNumber> numbers,
  String productId,
) {
  final known = numbers
      .where(
        (n) =>
            n.productId == productId &&
            serialKey(n.number) == serialKey(r.number),
      )
      .firstOrNull;
  final expiry = r.expiryDate;
  return CartSerial(
    number: r.number.trim(),
    quantity: r.quantity,
    expiryDate:
        expiry == null || expiry.isEmpty ? null : serialDateOnly(expiry),
    serialNumberId: known?.serialNumberId,
    unseen: r.unseen == true && known == null ? true : null,
  );
}

/// A BATCH line (or a bundle's BATCH component) the autofill could not fill: [filled] units of it
/// have a number. [line] is the `serialView` line, so a component is named "Bundel · Komponen".
typedef SerialAutofillShort = ({CartLine line, num filled});

/// Fills the production numbers of BATCH lines that just gained units (a tap, a plus, a new line),
/// nearest expiry first from the numbers on hand. Lines that did not grow keep what the cashier
/// chose. Returns the lines (identical to [after] when nothing was filled) and those left short,
/// for a note to the cashier (`serialAutofillShort`).
({List<CartLine> lines, List<SerialAutofillShort> short})
    autofillGrownBatchLines(
  List<CartLine> before,
  List<CartLine> after,
  List<POSSerialNumber> numbers,
  List<TakenSerial> taken,
  String today,
) {
  // A bundle's production-number components fill the same way as a production line: each is one
  // line of serialView, so a lot held by a plain line and by a component is never offered twice.
  var view = serialView(after);
  final short = <SerialAutofillShort>[];
  final was = {for (final l in serialView(before)) l.id: l.qty};
  final filledIds = <String>{};
  for (final l in serialView(after)) {
    if (productTracking(l.product) != SerialTracking.batch) continue;
    if (l.qty <= (was[l.id] ?? 0) || serialsFilled(l.serials) >= l.qty) {
      continue;
    }
    final result = autofillBatchLine(
      view,
      l.id,
      cachedLotsOf(numbers, l.product.id),
      today,
      taken: taken,
    );
    view = result.lines;
    filledIds.add(l.id);
    final filled = view.where((x) => x.id == l.id).firstOrNull;
    if (result.short > 0 && filled != null) {
      short.add((line: filled, filled: filled.qty - result.short));
    }
  }
  if (filledIds.isEmpty) return (lines: after, short: short);
  final byId = {for (final v in view) v.id: v};
  return (
    lines: [for (final l in after) _withFilled(l, byId, filledIds)],
    short: short,
  );
}

// [line] with the numbers the autofill gave it (or its components).
CartLine _withFilled(
  CartLine line,
  Map<String, CartLine> byId,
  Set<String> filledIds,
) {
  if (!numberedBundle(line)) {
    final v = byId[line.id];
    return v != null && filledIds.contains(line.id)
        ? line.copyWith(serials: v.serials)
        : line;
  }
  var out = line;
  for (final c in line.bundleComponents!) {
    final id = bundleSerialLineId(line.id, c.productId);
    final serials = byId[id]?.serials ?? const <CartSerial>[];
    if (filledIds.contains(id) && serials.isNotEmpty) {
      out = setComponentSerials([out], out.id, c.productId, serials).single;
    }
  }
  return out;
}

// The IMEIs [qty] units of a line stand for, whole: 80 for two boxes of 40.
int _imeisOf(CartLine line, num qty) =>
    lineBaseQty(line.copyWith(qty: max(0, qty))).floor();

// The units of a UNIQUE line that have no IMEI yet, in the product's own unit.
int _unfilledOf(CartLine line) =>
    max(0, _imeisOf(line, line.qty) - (line.serials?.length ?? 0));

/// The IMEIs that move with [qty] units of a UNIQUE line (Pecah Nota, Pindah barang), from what
/// the cashier ticked. Fewer units than ticks drops the last ticked; more units than the ticks and
/// the line's units without an IMEI can cover ticks more IMEIs, from the end of the line but [skip].
/// A box counts for every piece in it.
List<String> fitUniquePick(
  CartLine line,
  num qty,
  List<String> picked, [
  String? skip,
]) {
  final serials = line.serials ?? const <CartSerial>[];
  final moved = _imeisOf(line, qty);
  final out = picked.take(moved).toList();
  var need = moved - out.length - _unfilledOf(line);
  for (var i = serials.length - 1; i >= 0 && need > 0; i--) {
    final number = serials[i].number;
    if (number == skip || out.any((p) => serialKey(p) == serialKey(number))) {
      continue;
    }
    out.add(number);
    need--;
  }
  return out;
}

/// Ticks or unticks one IMEI: the unit count follows it, and the units without an IMEI already
/// picked stay picked. On a line sold by the box the boxes stay whole: a tick moves as many boxes as
/// the ticks need and fills them up, and an unticked IMEI is swapped for another while there is one.
({num qty, List<String> numbers}) toggleUniquePick(
  CartLine line,
  num qty,
  List<String> picked,
  String number,
) {
  final unfilled = _unfilledOf(line);
  final extra = min(max(0, _imeisOf(line, qty) - picked.length), unfilled);
  final key = serialKey(number);
  final spelled = (line.serials ?? const <CartSerial>[])
          .where((s) => serialKey(s.number) == key)
          .firstOrNull
          ?.number ??
      number.trim();
  final unticked = picked.any((p) => serialKey(p) == key);
  final numbers = unticked
      ? [
          for (final p in picked)
            if (serialKey(p) != key) p,
        ]
      : [...picked, spelled];
  final unit = lineUnit(line);
  if (unit.isOwn) return (qty: numbers.length + extra, numbers: numbers);

  if (!unticked) {
    final boxes = max(qty, unitsHolding(numbers.length + extra, unit.factor));
    return (qty: boxes, numbers: fitUniquePick(line, boxes, numbers));
  }
  final swapped = fitUniquePick(line, qty, numbers, spelled);
  if (swapped.length + unfilled >= _imeisOf(line, qty)) {
    return (qty: qty, numbers: swapped);
  }
  return (
    qty: qty - 1,
    numbers: fitUniquePick(line, qty - 1, numbers, spelled),
  );
}

/// The autofill of the dialog: the units the rows do not cover yet, from the numbers on hand,
/// after what the rest of the cart and the held baskets hold. The rows already listed stay.
({List<SerialDialogRow> rows, num short}) autofillRows(
  List<SerialDialogRow> rows,
  CartLine line,
  List<CartLine> lines,
  List<POSSerialNumber> numbers,
  List<TakenSerial> taken,
  String today,
) {
  final draft =
      line.copyWith(serials: cartSerialsOf(rows, numbers, line.product.id));
  final others = [
    for (final l in lines)
      if (l.id != line.id) l,
  ];
  final result = autofillBatchLine(
    [...others, draft],
    line.id,
    cachedLotsOf(numbers, line.product.id),
    today,
    taken: taken,
  );
  final filled =
      result.lines.where((l) => l.id == line.id).firstOrNull ?? draft;
  final options = serialOptionsFor(filled, result.lines, numbers, taken, today);
  return (rows: serialRowsOf(filled, options), short: result.short);
}
