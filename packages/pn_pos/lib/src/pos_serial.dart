/*
 * Copyright (c) Portalnesia - All Rights Reserved
 * Unauthorized copying of this file, via any medium is strictly prohibited
 * Proprietary and confidential
 * Written by Putu Aditya <aditya@portalnesia.com>
 */

// Serial and production numbers in the till's cart, as pure functions over cart lines. The cart,
// merge, split and receipt modules call these; nothing here reads storage or the network.
//
// Two kinds of number. UNIQUE: one number is one unit (an IMEI), so a line's quantity follows its
// numbers. BATCH: one production number covers many units, so the line's quantity is free and the
// numbers only say which lot the units came from. A line may hold fewer numbers than units (the
// company does not require them, or the cashier has not filled them yet), never more.
//
// Numbers count the product's own unit: a box of 40 phones takes 40. A line in another unit
// therefore holds its quantity still, and only a line in the own unit follows its IMEIs.
//
// Ported from `finnesia-monorepo/packages/shared/src/pos/pos-serial.ts`. A cart line carries its
// numbers itself (`CartLine.serials`), so the source's `SerialCartLine` is `CartLine` here.

// ignore_for_file: invalid_annotation_target (freezed reads json_serializable's options from the factory constructor, which is the pattern its docs prescribe)

import 'dart:math' show max, min;

import 'package:freezed_annotation/freezed_annotation.dart';
import 'package:pn_types/src/pos_serial.dart';
import 'package:pn_types/src/product.dart';

import 'format.dart';
import 'pos_addon.dart';
import 'pos_cart.dart';

part 'pos_serial.freezed.dart';
part 'pos_serial.g.dart';

/// One number on a cart line. [expiryDate] is `YYYY-MM-DD`.
///
/// JSON because a held basket keeps it inside its stored lines. The keys are the source's
/// (`expiryDate`, not `expiry_date`): it is the till's own shape, the same one the shared fixture
/// spells. A field that is not set is written as null (`includeIfNull: false` needs a newer
/// language version than this package's); it reads back the same.
@freezed
abstract class CartSerial with _$CartSerial {
  const factory CartSerial({
    required String number,

    /// Always 1 for a UNIQUE number. A number read without one counts one unit, as the source's
    /// `positive(undefined)` does.
    @Default(1) num quantity,
    String? expiryDate,
    String? serialNumberId,

    /// Typed or scanned offline and not in the device's cache: the server decides when the sale
    /// is sent. Only ever `true` or absent.
    bool? unseen,
  }) = _CartSerial;

  factory CartSerial.fromJson(Map<String, dynamic> json) =>
      _$CartSerialFromJson(json);
}

/// A number held elsewhere on this device (another basket, a held order), with how many units of
/// it.
@freezed
abstract class TakenSerial with _$TakenSerial {
  const factory TakenSerial({
    required String productId,
    required String number,
    required num quantity,
  }) = _TakenSerial;
}

/// Why a number could not go on a line. [wire] is the source's code.
enum SerialErrorCode {
  empty('serial_empty'),
  productNotTracked('serial_product_not_tracked'),
  duplicate('serial_duplicate'),
  countExceeds('serial_count_exceeds'),
  lineNotFound('serial_line_not_found');

  const SerialErrorCode(this.wire);

  final String wire;
}

/// Where an IMEI refused as a duplicate already is: on this cart, or in a held basket.
enum SerialHeldWhere { cart, held }

/// What [addSerialToLine] and [addSerialToCart] came to.
@freezed
sealed class AddSerialResult with _$AddSerialResult {
  const factory AddSerialResult.ok(List<CartLine> lines) = AddSerialOk;
  const factory AddSerialResult.failed({
    required SerialErrorCode code,
    required String number,
    SerialHeldWhere? where,
  }) = AddSerialFailed;
}

/// Numbers compare without the spaces a scanner appends and without letter case, as the server
/// compares them. Dart's `trim()` also strips U+0085, which JavaScript keeps; a scanner does not
/// send it, so it is recorded and not handled (as in `pos_checkout.dart`).
String serialKey(String number) => number.trim().toLowerCase();

/// The kind of number a product carries; null for none (or one this build does not know).
SerialTracking? productTracking(Product product) => product.serialTracking;

/// How many units of the line the numbers cover.
num serialsFilled(List<CartSerial>? serials) {
  num sum = 0;
  for (final s in serials ?? const <CartSerial>[]) {
    sum += s.quantity;
  }
  return sum;
}

// The serial as it is stored: trimmed number, a UNIQUE quantity of 1, and only the fields that are
// set, so two equal serials compare equal however they were built.
CartSerial _cleanSerial(CartSerial serial, SerialTracking tracking) =>
    CartSerial(
      number: serial.number.trim(),
      quantity:
          tracking == SerialTracking.unique ? 1 : _positive(serial.quantity),
      expiryDate: (serial.expiryDate ?? '').isEmpty ? null : serial.expiryDate,
      serialNumberId:
          (serial.serialNumberId ?? '').isEmpty ? null : serial.serialNumberId,
      unseen: serial.unseen == true ? true : null,
    );

num _positive(num value) => value.isFinite && value > 0 ? value : 1;

/// The numbers of lines (a held basket, another cart), for the duplicate check of another basket.
List<TakenSerial> takenSerials(List<CartLine> lines) => [
      for (final l in lines)
        if (productTracking(l.product) != null)
          for (final s in l.serials ?? const <CartSerial>[])
            TakenSerial(
              productId: l.product.id,
              number: s.number,
              quantity: s.quantity,
            ),
    ];

// Where a UNIQUE number already is on this device: a line of this cart other than the one it goes
// to is the same as the same line, since an IMEI is one unit whichever line holds it.
SerialHeldWhere? _uniqueHeldAt(
  List<CartLine> lines,
  String productId,
  String key,
  List<TakenSerial> taken,
) {
  for (final l in lines) {
    if (l.product.id != productId) continue;
    if ((l.serials ?? const <CartSerial>[])
        .any((s) => serialKey(s.number) == key)) {
      return SerialHeldWhere.cart;
    }
  }
  if (taken
      .any((t) => t.productId == productId && serialKey(t.number) == key)) {
    return SerialHeldWhere.held;
  }
  return null;
}

// Puts a number on one line. [grow]: the number brings its own units (a scan); otherwise it is
// given to units the line already has (the dialog). A UNIQUE line always grows to the number of
// its IMEIs, except one a worker charged: its units are theirs. No number ever adds a box to a line
// in another unit.
AddSerialResult _placeSerial(
  List<CartLine> lines,
  CartLine target,
  CartSerial input,
  List<TakenSerial> taken, {
  required bool grow,
}) {
  final tracking = productTracking(target.product);
  final typed = input.number.trim();
  if (typed.isEmpty) {
    return const AddSerialResult.failed(
      code: SerialErrorCode.empty,
      number: '',
    );
  }
  if (tracking == null) {
    return AddSerialResult.failed(
      code: SerialErrorCode.productNotTracked,
      number: typed,
    );
  }
  final serial = _cleanSerial(input, tracking);
  final key = serialKey(serial.number);
  final current = target.serials ?? const <CartSerial>[];
  final filled = serialsFilled(current);

  if (tracking == SerialTracking.unique) {
    final where = _uniqueHeldAt(lines, target.product.id, key, taken);
    if (where != null) {
      return AddSerialResult.failed(
        code: SerialErrorCode.duplicate,
        number: typed,
        where: where,
      );
    }
  }
  final isOwn = lineUnit(target).isOwn;
  final fixedUnits = !isOwn ||
      (tracking == SerialTracking.unique ? target.charge != null : !grow);
  if (fixedUnits && filled + serial.quantity > lineBaseQty(target)) {
    return AddSerialResult.failed(
      code: SerialErrorCode.countExceeds,
      number: typed,
    );
  }

  final existing = tracking == SerialTracking.batch
      ? current.indexWhere((s) => serialKey(s.number) == key)
      : -1;
  final serials = existing >= 0
      ? [
          for (var i = 0; i < current.length; i++)
            i == existing
                ? current[i].copyWith(
                    quantity: current[i].quantity + serial.quantity,
                  )
                : current[i],
        ]
      : [...current, serial];
  final qty = isOwn && (tracking == SerialTracking.unique || grow)
      ? max(target.qty, filled + serial.quantity)
      : target.qty;
  return AddSerialResult.ok(
    followMenus([
      for (final l in lines)
        l.id == target.id ? l.copyWith(qty: qty, serials: serials) : l,
    ]),
  );
}

/// Gives a number to a line from the number dialog. UNIQUE: refused when the IMEI is on any line
/// of the cart or in [taken] (held baskets on this device); the line's quantity rises to its IMEI
/// count. BATCH: the same production number on the line adds up; the numbers may not cover more
/// units than the line has. Neither input is changed.
AddSerialResult addSerialToLine(
  List<CartLine> lines,
  String lineId,
  CartSerial serial, {
  List<TakenSerial> taken = const [],
}) {
  final target = lines.where((l) => l.id == lineId).firstOrNull;
  if (target == null) {
    return AddSerialResult.failed(
      code: SerialErrorCode.lineNotFound,
      number: serial.number.trim(),
    );
  }
  return _placeSerial(lines, target, serial, taken, grow: false);
}

/// A scanned number for a product: it lands on the product's line without a note (a noted line is
/// a specific order, as in `addToCart`), or starts one. It fills a unit that has no number yet
/// before it adds a unit, so a tapped phone followed by its IMEI scan stays one phone. Never an
/// add-on, nor a menu with picks: the scanned unit was not ordered with them. A line a worker
/// charged takes the number for a unit still without one (it is that unit being handed over), and
/// never grows. Nor does a box: it takes the number while it has a unit without one, and after that
/// the number is a unit of its own next to the box.
AddSerialResult addSerialToCart(
  List<CartLine> lines,
  Product product,
  CartSerial serial, {
  List<TakenSerial> taken = const [],
}) {
  final withAddons = addonsByMenu(lines);
  bool hasRoom(CartLine l) =>
      serialsFilled(l.serials) + _positive(serial.quantity) <= lineBaseQty(l);
  final waiting = lines
      .where(
        (l) => l.charge != null && l.product.id == product.id && hasRoom(l),
      )
      .firstOrNull;
  final plain = [
    for (final l in lines)
      if (l.product.id == product.id &&
          l.charge == null &&
          !isAddonLine(l) &&
          (l.menuChoices ?? const []).isEmpty &&
          !withAddons.containsKey(l.id) &&
          (l.note ?? '').isEmpty)
        l,
  ];
  final own = plain.where((l) => lineUnit(l).isOwn).firstOrNull;
  final host = waiting ??
      plain
          .where(
            (l) => (identical(l, own) || !lineUnit(l).isOwn) && hasRoom(l),
          )
          .firstOrNull ??
      own;
  if (host != null) {
    return _placeSerial(lines, host, serial, taken, grow: true);
  }
  final fresh =
      CartLine(id: newLineId(), product: product, qty: 0, serials: const []);
  return _placeSerial([...lines, fresh], fresh, serial, taken, grow: true);
}

/// Takes a number off a line. A UNIQUE number takes its unit with it (the quantity stepper is off
/// for such a line, so this is how the cashier sells one fewer); the line goes when no unit is
/// left. A BATCH number only stops naming its units, as does any number of a line charged by a
/// worker or of a line in another unit.
List<CartLine> removeSerialFromLine(
  List<CartLine> lines,
  String lineId,
  String number,
) {
  final key = serialKey(number);
  final out = <CartLine>[];
  for (final l in lines) {
    final serials = l.serials ?? const <CartSerial>[];
    final index = l.id == lineId
        ? serials.indexWhere((s) => serialKey(s.number) == key)
        : -1;
    if (index < 0) {
      out.add(l);
      continue;
    }
    final kept = [
      for (var i = 0; i < serials.length; i++)
        if (i != index) serials[i],
    ];
    if (productTracking(l.product) == SerialTracking.unique &&
        l.charge == null &&
        lineUnit(l).isOwn) {
      final qty = l.qty - 1;
      if (qty > 0) out.add(l.copyWith(qty: qty, serials: kept));
      continue;
    }
    out.add(l.copyWith(serials: kept));
  }
  return followMenus(out);
}

/// Dates compare as `YYYY-MM-DD` text; a timestamp is cut to its date (JavaScript `slice(0, 10)`).
String serialDateOnly(String? value) {
  final text = value ?? '';
  return text.length > 10 ? text.substring(0, 10) : text;
}

/// The order "Isi otomatis" takes lots in: the nearest expiry first, lots without an expiry after
/// every dated lot still good, and lots already past their date last (they may still be sold, but
/// never ahead of a good one). A lot expiring today is still good. Ties keep the number order.
///
/// Dart's `List.sort` is not stable while the source's `Array.sort` is, so a full tie (same
/// number) falls back to the input order.
List<CartSerial> sortLotsForAutofill(List<CartSerial> lots, String today) {
  final day = serialDateOnly(today);
  (int, String) rank(CartSerial lot) {
    final expiry = serialDateOnly(lot.expiryDate);
    if (expiry.isEmpty) return (1, '');
    return expiry.compareTo(day) < 0 ? (2, expiry) : (0, expiry);
  }

  final indexed = [
    for (var i = 0; i < lots.length; i++) (index: i, lot: lots[i]),
  ];
  indexed.sort((a, b) {
    final (ra, ea) = rank(a.lot);
    final (rb, eb) = rank(b.lot);
    if (ra != rb) return ra - rb;
    if (ea != eb) return ea.compareTo(eb);
    final byNumber = serialKey(a.lot.number).compareTo(serialKey(b.lot.number));
    return byNumber != 0 ? byNumber : a.index - b.index;
  });
  return [for (final e in indexed) e.lot];
}

/// Fills the units of a BATCH line that have no number yet from the lots on hand (`quantity` =
/// what the warehouse holds), in [sortLotsForAutofill] order. What every line of this cart and
/// [taken] (held baskets) already hold of a lot is not offered again. Numbers already on the line
/// stay; a lot it already holds grows. `short` is how many units no lot could cover.
({List<CartLine> lines, num short}) autofillBatchLine(
  List<CartLine> lines,
  String lineId,
  List<CartSerial> lots,
  String today, {
  List<TakenSerial> taken = const [],
}) {
  final target = lines.where((l) => l.id == lineId).firstOrNull;
  if (target == null ||
      productTracking(target.product) != SerialTracking.batch) {
    return (lines: lines, short: 0);
  }
  final productId = target.product.id;
  final used = <String, num>{};
  void use(String number, num quantity) {
    final key = serialKey(number);
    used[key] = (used[key] ?? 0) + quantity;
  }

  for (final l in lines) {
    if (l.product.id != productId) continue;
    for (final s in l.serials ?? const <CartSerial>[]) {
      use(s.number, s.quantity);
    }
  }
  for (final t in taken) {
    if (t.productId == productId) use(t.number, t.quantity);
  }

  var need = lineBaseQty(target) - serialsFilled(target.serials);
  final serials = [...?target.serials];
  for (final lot in sortLotsForAutofill(lots, today)) {
    if (need <= 0) break;
    final free = lot.quantity - (used[serialKey(lot.number)] ?? 0);
    if (free <= 0) continue;
    final take = min(free, need);
    need -= take;
    use(lot.number, take);
    final at =
        serials.indexWhere((s) => serialKey(s.number) == serialKey(lot.number));
    if (at >= 0) {
      serials[at] = serials[at].copyWith(quantity: serials[at].quantity + take);
    } else {
      serials.add(
        _cleanSerial(
          lot.copyWith(quantity: take, unseen: null),
          SerialTracking.batch,
        ),
      );
    }
  }
  return (
    lines: [
      for (final l in lines) l.id == lineId ? l.copyWith(serials: serials) : l,
    ],
    short: max(0, need),
  );
}

/// The numbers that stop two lines of a UNIQUE product from being one line: an IMEI on both sides
/// is one unit sold twice, so fold callers refuse the fold and name these (as [b] spells them). A
/// BATCH lot on both sides is not a conflict: its units add up.
List<String> serialFoldConflicts(CartLine a, CartLine b) {
  if (productTracking(a.product) != SerialTracking.unique ||
      a.product.id != b.product.id) {
    return const [];
  }
  final keys = {
    for (final s in a.serials ?? const <CartSerial>[]) serialKey(s.number),
  };
  return [
    for (final s in b.serials ?? const <CartSerial>[])
      if (keys.contains(serialKey(s.number))) s.number,
  ];
}

/// The numbers of two folded lines: [b]'s follow [a]'s, a lot on both sides adds up under [a]'s
/// entry.
List<CartSerial> foldSerials(List<CartSerial> a, List<CartSerial> b) {
  final out = [...a];
  for (final s in b) {
    final at =
        out.indexWhere((o) => serialKey(o.number) == serialKey(s.number));
    if (at >= 0) {
      out[at] = out[at].copyWith(quantity: out[at].quantity + s.quantity);
    } else {
      out.add(s);
    }
  }
  return out;
}

/// The IMEIs found in both baskets of a merge (Gabung Nota), as the incoming basket spells them.
/// Any one refuses the whole merge, whether or not the lines would fold: the merged sale would
/// sell the same unit twice.
List<String> basketSerialConflicts(
  List<CartLine> target,
  List<CartLine> incoming,
) {
  final keys = <String>{
    for (final l in target)
      if (productTracking(l.product) == SerialTracking.unique)
        for (final s in l.serials ?? const <CartSerial>[])
          '${l.product.id}\u0000${serialKey(s.number)}',
  };
  return [
    for (final l in incoming)
      if (productTracking(l.product) == SerialTracking.unique)
        for (final s in l.serials ?? const <CartSerial>[])
          if (keys.contains('${l.product.id}\u0000${serialKey(s.number)}'))
            s.number,
  ];
}

/// Why a pick of numbers does not fit the units that move. [wire] is the source's code.
enum SplitSerialError {
  pickCount('serial_pick_count'),
  pickUnknown('serial_pick_unknown');

  const SplitSerialError(this.wire);

  final String wire;
}

/// What [splitLineSerials] came to.
@freezed
sealed class SplitSerialResult with _$SplitSerialResult {
  const factory SplitSerialResult.ok({
    required List<CartSerial> picked,
    required List<CartSerial> remaining,
  }) = SplitSerialOk;
  const factory SplitSerialResult.failed(SplitSerialError code) =
      SplitSerialFailed;
}

/// The numbers the cashier chose to move with one line: the IMEIs ticked on a UNIQUE line
/// ([numbers]), or the units per production number on a BATCH line ([quantities]). Both absent:
/// the numbers move from the end of the line.
@freezed
abstract class SerialPick with _$SerialPick {
  const factory SerialPick({
    List<String>? numbers,
    Map<String, num>? quantities,
  }) = _SerialPick;
}

/// Divides a line's numbers when [move] units leave it (Pecah Nota, moving lines to a held
/// basket). Neither side may end with more numbers than units, so at most `qty - move` numbers
/// stay. [move] counts the product's own unit: 40 for one box of 40.
///
/// UNIQUE: the cashier picks the IMEIs that move ([SerialPick.numbers]); units without an IMEI may
/// move without one. BATCH: [SerialPick.quantities] per number when the cashier chose; otherwise
/// units are taken from the last number back. Both sides keep the line's order.
SplitSerialResult splitLineSerials(
  CartLine line,
  num move, [
  SerialPick pick = const SerialPick(),
]) {
  final tracking = productTracking(line.product);
  final serials = line.serials ?? const <CartSerial>[];
  if (tracking == null) {
    return const SplitSerialResult.ok(picked: [], remaining: []);
  }
  final unfilled = lineBaseQty(line) - serialsFilled(serials);

  if (tracking == SerialTracking.unique) {
    final chosen = {
      for (final n in pick.numbers ?? const <String>[]) serialKey(n)
    };
    for (final key in chosen) {
      if (!serials.any((s) => serialKey(s.number) == key)) {
        return const SplitSerialResult.failed(SplitSerialError.pickUnknown);
      }
    }
    // An IMEI cannot be cut, so of a content with decimals only the whole units have to be covered.
    if (chosen.length > move || move.floor() - chosen.length > unfilled) {
      return const SplitSerialResult.failed(SplitSerialError.pickCount);
    }
    return SplitSerialResult.ok(
      picked: [
        for (final s in serials)
          if (chosen.contains(serialKey(s.number))) s,
      ],
      remaining: [
        for (final s in serials)
          if (!chosen.contains(serialKey(s.number))) s,
      ],
    );
  }

  final take = <String, num>{};
  final quantities = pick.quantities;
  if (quantities != null) {
    num sum = 0;
    for (final entry in quantities.entries) {
      final key = serialKey(entry.key);
      final held = serials.where((s) => serialKey(s.number) == key).firstOrNull;
      if (held == null) {
        return const SplitSerialResult.failed(SplitSerialError.pickUnknown);
      }
      final raw = entry.value;
      final q = raw.isFinite && raw > 0 ? raw : 0;
      if (q > held.quantity) {
        return const SplitSerialResult.failed(SplitSerialError.pickCount);
      }
      take[key] = q;
      sum += q;
    }
    if (sum > move || move - sum > unfilled) {
      return const SplitSerialResult.failed(SplitSerialError.pickCount);
    }
  } else {
    var left = move;
    for (var i = serials.length - 1; i >= 0 && left > 0; i--) {
      final q = min(serials[i].quantity, left);
      take[serialKey(serials[i].number)] = q;
      left -= q;
    }
  }

  final picked = <CartSerial>[];
  final remaining = <CartSerial>[];
  for (final s in serials) {
    final q = take[serialKey(s.number)] ?? 0;
    if (q > 0) picked.add(s.copyWith(quantity: q));
    if (s.quantity - q > 0) remaining.add(s.copyWith(quantity: s.quantity - q));
  }
  return SplitSerialResult.ok(picked: picked, remaining: remaining);
}

/// One numbered line the pay gate names.
@freezed
abstract class SerialGateLine with _$SerialGateLine {
  const factory SerialGateLine({
    required String lineId,
    required String productName,
    required num filled,
    required num quantity,
  }) = _SerialGateLine;

  factory SerialGateLine.fromJson(Map<String, dynamic> json) =>
      _$SerialGateLineFromJson(json);
}

/// What [serialPayGate] came to.
@freezed
abstract class SerialPayGateResult with _$SerialPayGateResult {
  const factory SerialPayGateResult({
    required bool ok,
    required List<SerialGateLine> missing,
    required List<SerialGateLine> exceeds,
  }) = _SerialPayGateResult;
}

/// Whether the cart may be paid, as far as numbers go. `missing`: numbered lines with fewer
/// numbers than units; they block only when the company requires numbers, otherwise the till
/// marks them. `exceeds`: more numbers than units, which the server always refuses, so it always
/// blocks.
///
/// Pass the lines through `serialView` first, so a bundle is checked per component.
SerialPayGateResult serialPayGate(
  List<CartLine> lines, {
  required bool required,
}) {
  final missing = <SerialGateLine>[];
  final exceeds = <SerialGateLine>[];
  for (final l in lines) {
    // An add-on is sold without a number: no dialog could ask the cashier for one.
    if (productTracking(l.product) == null || isAddonLine(l)) continue;
    final filled = serialsFilled(l.serials);
    final quantity = lineBaseQty(l);
    final row = SerialGateLine(
      lineId: l.id,
      productName: l.product.name,
      filled: filled,
      quantity: quantity,
    );
    if (filled < quantity) {
      missing.add(row);
    } else if (filled > quantity) {
      exceeds.add(row);
    }
  }
  return SerialPayGateResult(
    ok: exceeds.isEmpty && (!required || missing.isEmpty),
    missing: missing,
    exceeds: exceeds,
  );
}

/// The `serial_numbers` of one checkout item. A product without numbers sends no key (null), so the
/// payload is the one an older server already reads; a numbered line sends its list, empty when it
/// has none, which tells the server this till knows numbers. UNIQUE sends the number only (the
/// quantity is 1); BATCH adds the quantity. The expiry is not sent: the lot already has one on the
/// server.
List<POSSerialAssignmentInput>? serialCheckoutPayload(CartLine line) {
  final tracking = productTracking(line.product);
  if (tracking == null) return null;
  return [
    for (final s in line.serials ?? const <CartSerial>[])
      tracking == SerialTracking.unique
          ? POSSerialAssignmentInput(number: s.number)
          : POSSerialAssignmentInput(number: s.number, quantity: s.quantity),
  ];
}

final _isoDate = RegExp(r'^(\d{4})-(\d{2})-(\d{2})');

/// `YYYY-MM-DD` (or a timestamp) as `DD-MM-YYYY`, the form printed on a receipt. Anything else is
/// returned as it is.
String formatSerialExpiry(String value) {
  final m = _isoDate.firstMatch(value);
  return m == null ? value : '${m[3]}-${m[2]}-${m[1]}';
}

/// The words of the number rows of a receipt, translated by the caller.
class SerialReceiptLabels {
  const SerialReceiptLabels({
    required this.serial,
    required this.batch,
    required this.expiry,
  });

  /// Prefix of a UNIQUE number: "SN".
  final String serial;

  /// Prefix of a BATCH number: "No. Produksi".
  final String batch;

  /// Before the expiry date: "ED".
  final String expiry;
}

// Greedy wrap over tokens, the same rule as the printer's word wrap (wrapText of the escpos
// module): a token that does not fit starts a new row, a token wider than a row is cut. Tokens
// rather than words, so "(ED 31-12-2027)" moves to the next row whole instead of leaving "(ED"
// behind. Lengths are UTF-16 code units in both languages.
List<String> _wrapTokens(
  List<String> tokens,
  int width,
  String firstPrefix,
  String restPrefix,
) {
  final rows = <String>[];
  var prefix = firstPrefix;
  var current = '';
  int room() => max(1, width - prefix.length);
  void flush() {
    rows.add(prefix + current);
    current = '';
    prefix = restPrefix;
  }

  for (var token in tokens.where((t) => t.isNotEmpty)) {
    if (current.isNotEmpty && current.length + 1 + token.length <= room()) {
      current += ' $token';
      continue;
    }
    if (current.isNotEmpty) flush();
    while (token.length > room()) {
      final size = room();
      current = token.substring(0, size);
      token = token.substring(size);
      flush();
    }
    current = token;
  }
  if (current.isNotEmpty) flush();
  return rows;
}

/// The rows printed under a receipt line, in the place of the line note: one number per row,
/// wrapped to the paper's [columns] under [indent]. UNIQUE: "SN: 356789012345678" (the number's
/// note is not printed). BATCH: "No. Produksi: LOT-2412 x2 (ED 31-12-2027)", the expiry only when
/// it has one. A kind this build does not know prints as a lot, as the source's `!== 'UNIQUE'`
/// does. The labels come translated from the caller.
List<String> serialReceiptRows(
  List<POSSerialAssignment> serials,
  SerialReceiptLabels labels,
  int columns, {
  String indent = '  ',
}) {
  final rows = <String>[];
  for (final s in serials) {
    final unique = s.kind == SerialTracking.unique;
    final label = unique ? labels.serial : labels.batch;
    final tokens = [...'$label:'.split(RegExp(r'\s+')), s.number];
    if (!unique) {
      tokens.add('x${formatCount(s.quantity)}');
      final expiry = s.expiryDate;
      if (expiry != null && expiry.isNotEmpty) {
        tokens.add('(${labels.expiry} ${formatSerialExpiry(expiry)})');
      }
    }
    rows.addAll(_wrapTokens(tokens, columns, indent, indent));
  }
  return rows;
}
