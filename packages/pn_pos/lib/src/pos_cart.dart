/*
 * Copyright (c) Portalnesia - All Rights Reserved
 * Unauthorized copying of this file, via any medium is strictly prohibited
 * Proprietary and confidential
 * Written by Putu Aditya <aditya@portalnesia.com>
 */

import 'dart:math' show max, min;

import 'package:freezed_annotation/freezed_annotation.dart';
import 'package:pn_types/src/addon.dart';
import 'package:pn_types/src/pos_promotion.dart';
import 'package:pn_types/src/pos_serial.dart';
import 'package:pn_types/src/product.dart';

import 'pos_addon.dart';
import 'pos_bundle_serial.dart';
import 'pos_serial.dart';
import 'price_resolver.dart';

part 'pos_cart.freezed.dart';
part 'pos_cart.g.dart';

/// A promotion landed on a cart line, with what it takes off the line.
///
/// JSON because a held basket and the offline queue keep it (`plan/promo-diskon/README.md`).
@freezed
abstract class AppliedLinePromo with _$AppliedLinePromo {
  const factory AppliedLinePromo({
    @JsonKey(name: 'promotion_id') required String promotionId,
    required String name,

    /// The step placed on this line ("10", "#15000").
    required String formula,
    required int sequence,
    @JsonKey(name: 'discount_amount') required num discountAmount,

    /// false: the line gets no starting discount, no cashier discount and no share of the bill
    /// discount.
    @JsonKey(name: 'allow_other_discounts') required bool allowOtherDiscounts,
  }) = _AppliedLinePromo;

  factory AppliedLinePromo.fromJson(Map<String, dynamic> json) =>
      _$AppliedLinePromoFromJson(json);
}

/// The starting discount a line got from the back office: the customer's sales category, the
/// customer's or the product's default. [label] is the sales category's name for ADJUSTMENT, ""
/// otherwise.
@freezed
abstract class LineInitialDiscount with _$LineInitialDiscount {
  const factory LineInitialDiscount({
    required String formula,
    required POSInitialDiscountSource source,
    required String label,
  }) = _LineInitialDiscount;

  factory LineInitialDiscount.fromJson(Map<String, dynamic> json) =>
      _$LineInitialDiscountFromJson(json);
}

/// A promotion taken off, or a starting discount changed or removed, at the till. [lineId] names
/// the cart line (null for a transaction promotion); the checkout turns it into a line number.
@freezed
abstract class CartDiscountOverride with _$CartDiscountOverride {
  const factory CartDiscountOverride({
    required POSDiscountOverrideKind kind,
    @JsonKey(name: 'line_id') String? lineId,
    @JsonKey(name: 'promotion_id') String? promotionId,
    String? before,
    String? after,
  }) = _CartDiscountOverride;

  factory CartDiscountOverride.fromJson(Map<String, dynamic> json) =>
      _$CartDiscountOverrideFromJson(json);
}

/// The promotion state of a basket that is not a line: what was picked, taken off and logged.
@freezed
abstract class CartPromotionHeader with _$CartPromotionHeader {
  const factory CartPromotionHeader({
    /// Hand-picked promotions ("Promo Transaksi" → Gunakan).
    @Default(<String>[]) List<String> manualPromotionIds,

    /// Promotions the cashier took off; they stay off for the whole basket.
    @Default(<String>[]) List<String> excludedPromotionIds,
    @Default(<CartDiscountOverride>[])
    List<CartDiscountOverride> discountOverrides,
  }) = _CartPromotionHeader;
}

/// A promotion on the whole transaction, taken off before the cashier's bill discount.
@freezed
abstract class AppliedTransactionPromo with _$AppliedTransactionPromo {
  const factory AppliedTransactionPromo({
    @JsonKey(name: 'promotion_id') required String promotionId,
    required String name,
    required String formula,
    required int sequence,
    @JsonKey(name: 'discount_amount') required num discountAmount,

    /// false: the promotion allows no other discount, so the cashier's bill discount is not
    /// given beside it (`summarizeCart`). Null when it allows them, so such a promotion is equal
    /// to one built before this field. Never sent: the checkout sends a promotion by id and
    /// formula only (`posCheckoutHeader`). JSON writes a null rather than leaving the key out
    /// (`includeIfNull: false` needs a newer language version than this package's).
    @JsonKey(name: 'allow_other_discounts') bool? allowOtherDiscounts,
  }) = _AppliedTransactionPromo;

  factory AppliedTransactionPromo.fromJson(Map<String, dynamic> json) =>
      _$AppliedTransactionPromoFromJson(json);
}

/// What makes a line an add-on of a menu; the rules it lives by are in `pos_addon.dart`.
///
/// JSON because a held basket keeps it. A ticket mode this build does not know reads as the menu's
/// ticket, so a basket a newer build held still opens.
@freezed
abstract class CartAddon with _$CartAddon {
  const factory CartAddon({
    /// The line id of its menu.
    @JsonKey(name: 'parent_id') required String parentId,
    @JsonKey(name: 'group_id') required String groupId,
    @JsonKey(name: 'option_id') required String optionId,

    /// How many of it one menu gets.
    @JsonKey(name: 'per_unit') required int perUnit,

    /// The option's special price, 0 included. Null: the add-on sells at its product's price.
    @JsonKey(name: 'fixed_price') num? fixedPrice,

    /// The kitchen ticket it prints on: its menu's, or its own category's.
    @JsonKey(name: 'ticket_mode', unknownEnumValue: AddonTicketMode.menu)
    @Default(AddonTicketMode.menu)
    AddonTicketMode ticketMode,
  }) = _CartAddon;

  factory CartAddon.fromJson(Map<String, dynamic> json) =>
      _$CartAddonFromJson(json);
}

/// A choice of a menu with no price and no stock ("Tidak pedas"), named as it was when picked.
///
/// JSON because a held basket keeps it.
@freezed
abstract class CartMenuChoice with _$CartMenuChoice {
  const factory CartMenuChoice({
    @JsonKey(name: 'group_id') required String groupId,
    required String group,

    /// Empty on a basket stored without it.
    @JsonKey(name: 'option_id', defaultValue: '') required String optionId,
    required String name,

    /// Per menu.
    required num quantity,
  }) = _CartMenuChoice;

  factory CartMenuChoice.fromJson(Map<String, dynamic> json) =>
      _$CartMenuChoiceFromJson(json);
}

/// Ties a line to the charge a worker wrote for a visit; the rules it lives by are in
/// `pos_visit_charge.dart`. JSON because a held basket keeps it.
@freezed
abstract class CartCharge with _$CartCharge {
  const factory CartCharge({
    required String id,

    /// The activity item the charge belongs to.
    @JsonKey(name: 'item_id') required String itemId,
  }) = _CartCharge;

  factory CartCharge.fromJson(Map<String, dynamic> json) =>
      _$CartChargeFromJson(json);
}

/// One row of the cart the cashier is building.
///
/// Ported from `CartLine` in `finnesia-monorepo/packages/shared/src/pos/pos-cart.ts`.
///
/// The source has **two different types called `CartLine`** — `pos-calculations.ts`
/// exports one with no `id` and no product, this file's is the cart row. TypeScript keeps
/// them apart by module; Dart has a single namespace, so only one can keep the name. The
/// cart row keeps it because it is a real entity the whole flow passes around, while the
/// maths line is a transient argument; the maths side is named `CartMathLine`.
///
/// `freezed` rather than a hand-written class: every mutator below is a spread with one
/// field changed (`{ ...l, qty: l.qty + 1 }`), which is exactly `copyWith`.
/// `.claude/rules/patterns.md` §2a.2.
@freezed
abstract class CartLine with _$CartLine {
  const factory CartLine({
    required String id,
    required Product product,
    required num qty,

    /// The unit [qty] and [unitPrice] are in. Null is the product's own, as on every line stored
    /// before a product had other units.
    String? unitId,

    /// How many own units one [unitId] holds. Null takes it from the product's units.
    num? unitFactor,

    /// Canonical tiered formula. On a line with promotions or a starting discount it is composed
    /// from them and the cashier's step (promotions, starting discount, cashier) and never edited
    /// directly. A line without either keeps the old fields below and no formula.
    String? discountFormula,

    /// The cashier's own step: a percentage **or** a flat amount for the whole line, never both.
    /// See [CartDiscount].
    num? discountPercent,
    num? discountAmount,

    /// The price per unit of the line from the synced adjustments; null while customer pricing is
    /// off.
    num? unitPrice,
    PriceSource? priceSource,
    LineInitialDiscount? initialDiscount,

    /// The cashier changed or removed the starting discount; pricing again keeps their choice.
    bool? initialDiscountOverridden,
    List<AppliedLinePromo>? promotions,

    /// Holds a promotion that allows no other discount: the cashier's bill discount skips the
    /// line.
    bool? excludesHeaderDiscount,

    /// Free text for the kitchen or the bar ("tidak pedas"); never merges with other taps.
    String? note,

    /// The salesperson of this line alone (Komisi Sales). Absent (null): the line goes to
    /// the bill's salesperson. [salesName] rides along so the till can name them without a
    /// second read. Null on a line stored before salespeople existed.
    String? salesId,
    String? salesName,

    /// The serial (IMEI) or production numbers of a numbered product, at most one per unit.
    /// Null on a product without numbers and on lines stored before numbers existed.
    List<CartSerial>? serials,

    /// The numbered components of a bundle, read from its recipe when it was rung up, so the till
    /// can count them offline. Null on any other line and on a bundle without numbered
    /// components.
    List<BundleSerialComponent>? bundleComponents,

    /// The numbers of a bundle's components, per component product id.
    Map<String, List<CartSerial>>? componentSerials,

    /// Set on an add-on: the menu it belongs to. Null on every other line, and on a line stored
    /// before add-ons existed.
    CartAddon? addon,

    /// The text choices of a menu. Null when none was picked.
    List<CartMenuChoice>? menuChoices,

    /// Set on a line a worker charged for a visit. Null on every other line.
    CartCharge? charge,
  }) = _CartLine;
}

/// Same limit as the checkout DTO; the server rejects anything longer.
const int maxLineNoteLength = 200;

/// Blank means "no note". The cut is a safety net: the dialog already limits the field.
String? normalizeNote(String? value) {
  var trimmed = (value ?? '').trim();
  if (trimmed.length > maxLineNoteLength) {
    trimmed = trimmed.substring(0, maxLineNoteLength).trim();
  }
  return trimmed.isEmpty ? null : trimmed;
}

/// Sets or clears a row's note. An add-on takes none: the note is the menu's.
List<CartLine> setLineNote(List<CartLine> lines, String lineId, String? note) {
  final next = normalizeNote(note);
  return [
    for (final line in lines)
      if (line.id == lineId && !isAddonLine(line))
        line.copyWith(note: next)
      else
        line,
  ];
}

// The line a change to the whole menu is asked for: an add-on answers to its menu's id only.
String _menuId(CartLine line) => line.addon?.parentId ?? line.id;

/// Sets a row's own salesperson, or clears it when [id] is null or `''`, so the line
/// follows the bill's salesperson again. An empty name behind a real id clears the name
/// too: a stale name must never sit next to a different salesperson's id. The add-ons of a menu
/// are booked to the same person, and have none of their own.
///
/// Ported from `setLineSales` in `pos-cart.ts` @ 7b014eb6, where `''` is falsy.
List<CartLine> setLineSales(
  List<CartLine> lines,
  String lineId, {
  String? id,
  String? name,
}) {
  final hasId = id != null && id.isNotEmpty;
  return [
    for (final line in lines)
      if (_menuId(line) == lineId)
        line.copyWith(
          salesId: hasId ? id : null,
          salesName: hasId && name != null && name.isNotEmpty ? name : null,
        )
      else
        line,
  ];
}

/// A line id has to be unique within the cart on screen **and** among the lines of every basket
/// that can be put into it (resumed, merged, moved). A bare counter was not: it restarts at 0
/// after a restart, while a basket held yesterday keeps its `line_1`, so resuming it and then
/// scanning an item produced two rows with one id (changing one quantity changed both).
///
/// The time part is what survives a restart; the counter is what separates two ids made in the
/// same millisecond (a barcode gun adds several products inside one, and the duplicate keys
/// rendered them as one row).
int _sequence = 0;

String newLineId() =>
    'line_${DateTime.now().millisecondsSinceEpoch.toRadixString(36)}_${++_sequence}';

/// Adds one [unit] of a product to the cart (its own unit when left out), bumping the existing row
/// instead of stacking a duplicate. Each unit, and each content of a unit, is a line of its own.
///
/// Returns a new list; the list it was given is left untouched. The source's React state
/// relied on that, and the port keeps it — a mutating version would make every caller's
/// change tracking depend on aliasing.
List<CartLine> addToCart(
  List<CartLine> lines,
  Product product, [
  CartUnit? unit,
]) {
  final sold = cartUnitFields(product, unit);
  final added = CartLine(
    id: newLineId(),
    product: product,
    qty: 1,
    unitId: sold.unitId,
    unitFactor: sold.unitFactor,
  );
  // A tap only ever lands on a line that carries no note. A noted line is a specific
  // order ("tidak pedas"); folding a plain tap into it would hand the kitchen the wrong
  // dish. The same goes for a line with its own salesperson: a plain tap belongs to the
  // bill's, so it opens a line instead. `''` counts as no salesperson (JS falsy). An add-on
  // belongs to its menu, and a menu with add-ons or text choices is not the plain one tapped. A
  // line charged by a worker is billed as they wrote it.
  final withAddons = addonsByMenu(lines);
  final existing = lines
      .where(
        (l) =>
            l.product.id == product.id &&
            sameLineUnit(l, added) &&
            l.charge == null &&
            !isAddonLine(l) &&
            (l.menuChoices ?? const []).isEmpty &&
            !withAddons.containsKey(l.id) &&
            l.note == null &&
            (l.salesId == null || l.salesId!.isEmpty),
      )
      .firstOrNull;
  if (existing == null) return [...lines, added];
  return [
    for (final line in lines)
      if (line.id == existing.id) line.copyWith(qty: line.qty + 1) else line,
  ];
}

/// Sets a row's quantity, always landing on a positive whole number.
///
/// A bare number input hands back 0 when cleared, a negative when the minus key is hit,
/// and NaN while the field is empty. All three used to reach the payload: NaN turned the
/// grand total into NaN and froze the pay button, and a zero-quantity line was posted to
/// the server as a real sale line. Removing a line is the delete button's job, not a side
/// effect of typing 0.
///
/// The finiteness check comes **before** `floor()` on purpose: `floor()` throws on
/// infinity and NaN, so the guard is what makes those two inputs safe rather than an
/// extra tidy-up.
///
/// Numbers follow the quantity. An IMEI is a unit, so a line never drops below its IMEIs (removing
/// an IMEI is how a phone leaves the cart). A production lot only names units, so a BATCH line
/// that goes down gives up units from its last lot first, and never ends with more lot units than
/// units. A bundle's components follow the bundles: fewer bundles keep only the numbers that
/// still fit. Numbers count the product's own unit, so a box line keeps as many boxes as its IMEIs
/// need.
///
/// The add-ons of a menu follow it; an add-on has no quantity of its own to set.
List<CartLine> setLineQty(List<CartLine> lines, String lineId, num qty) {
  final safe = qty.isFinite ? max(1, qty.floor()) : 1;
  return followMenus([
    for (final line in lines)
      if (line.id == lineId && !isAddonLine(line))
        _withQty(line, safe)
      else
        line,
  ]);
}

CartLine _withQty(CartLine line, num qty) {
  if (line.componentSerials != null) {
    return line.copyWith(
      qty: qty,
      componentSerials: trimComponentSerials(line, qty),
    );
  }
  final serials = line.serials;
  if (serials == null || serials.isEmpty) return line.copyWith(qty: qty);
  if (line.product.serialTracking == SerialTracking.unique) {
    return line.copyWith(
      qty: max(qty, unitsHolding(serials.length, lineUnit(line).factor)),
    );
  }
  final next = line.copyWith(qty: qty);
  return next.copyWith(serials: trimSerials(serials, lineBaseQty(next)));
}

/// The lots that still fit [qty] units, taken away from the last one back.
List<CartSerial> trimSerials(List<CartSerial> serials, num qty) {
  var over = serialsFilled(serials) - qty;
  if (over <= 0) return serials;
  final out = [...serials];
  for (var i = out.length - 1; i >= 0 && over > 0; i--) {
    final take = min(out[i].quantity, over);
    out[i] = out[i].copyWith(quantity: out[i].quantity - take);
    over -= take;
  }
  return [
    for (final s in out)
      if (s.quantity > 0) s,
  ];
}

/// Puts the numbers chosen in the number dialog on a line, replacing what it had. On a UNIQUE line
/// an IMEI is a unit: one removed takes its unit with it (the quantity stepper is off for such a
/// line, so this is how a phone leaves the cart), and the line goes with its last unit. The line
/// never has fewer units than IMEIs. A BATCH line keeps its quantity, and so does a line charged by
/// a worker, whose units are not the numbers' to change, and a line in another unit: an IMEI is one
/// of the phones in a box, not the box. Neither input is changed.
List<CartLine> setLineSerials(
  List<CartLine> lines,
  String lineId,
  List<CartSerial> serials,
) {
  final out = <CartLine>[];
  for (final l in lines) {
    if (l.id != lineId) {
      out.add(l);
      continue;
    }
    var qty = l.qty;
    if (l.product.serialTracking == SerialTracking.unique &&
        l.charge == null &&
        lineUnit(l).isOwn) {
      final kept = {for (final s in serials) serialKey(s.number)};
      final removed = (l.serials ?? const <CartSerial>[])
          .where((s) => !kept.contains(serialKey(s.number)))
          .length;
      qty = max(serials.length, l.qty - removed);
      if (qty <= 0) continue;
    }
    out.add(l.copyWith(qty: qty, serials: [...serials]));
  }
  return followMenus(out);
}

/// Whether a line went through pricing or promotions. Such a line is handled by its parts (the
/// cashier's step and the starting discount); its promotions and formula are worked out again.
bool hasPricingParts(CartLine line) =>
    line.unitPrice != null ||
    line.priceSource != null ||
    line.initialDiscount != null ||
    line.initialDiscountOverridden != null ||
    line.promotions != null ||
    line.excludesHeaderDiscount != null;

/// A unit to sell a product in: how many of the product's own unit one of it holds, 1 for the own
/// unit.
@freezed
abstract class CartUnit with _$CartUnit {
  const factory CartUnit({required String unitId, required num factor}) =
      _CartUnit;
}

/// The unit of a line, see [lineUnit]. [unit] is null when the product no longer has it.
typedef LineUnit = ({String unitId, num factor, ProductUnit? unit, bool isOwn});

// The content a line keeps, 0 for none.
num _keptContent(CartLine line) {
  final kept = line.unitFactor ?? 0;
  return kept > 0 ? roundPrice(kept) : 0;
}

// Only the own unit holds exactly 1 (the server refuses it on any other), so a line that keeps
// anything else was added before the product's own unit was replaced.
bool _ownUnitReplaced(Product product, CartLine line) {
  final kept = _keptContent(line);
  return (line.unitId ?? '').isNotEmpty &&
      kept > 0 &&
      (line.unitId == product.unitId) != (kept == 1);
}

ProductOtherUnit? _otherUnit(Product product, String unitId) =>
    product.units?.where((u) => u.unitId == unitId).firstOrNull;

/// The unit of a line, the own unit named too. The content is the one the line was sold with, and
/// only a line that keeps none reads the product's. A line sold by the box is still that box after
/// the box became the product's own unit.
LineUnit lineUnit(CartLine line) {
  final product = line.product;
  final unitId = line.unitId ?? '';
  if (unitId.isEmpty || unitId == product.unitId) {
    final replaced = _ownUnitReplaced(product, line);
    return (
      unitId: product.unitId,
      factor: replaced ? line.unitFactor! : 1,
      unit: product.unit,
      isOwn: !replaced,
    );
  }
  final now = _otherUnit(product, unitId);
  return (
    unitId: unitId,
    factor: _keptContent(line) > 0 ? line.unitFactor! : (now?.quantity ?? 1),
    unit: now?.unit,
    isOwn: false,
  );
}

/// Whether two lines are sold in the same unit with the same content.
bool sameLineUnit(CartLine a, CartLine b) {
  final ua = lineUnit(a);
  final ub = lineUnit(b);
  return ua.unitId == ub.unitId &&
      roundPrice(ua.factor) == roundPrice(ub.factor);
}

/// The quantity of a line in the product's own unit as the server counts it: what the serial and
/// production numbers of the line are held to.
num lineBaseQty(CartLine line) {
  final unit = lineUnit(line);
  return unit.isOwn ? line.qty : baseQuantity(line.qty, unit.factor);
}

/// The unit fields of a line: none for the product's own unit. Another unit is named even with a
/// content of 1, which only a unit from before the own one was replaced has: dropped, it would sell
/// the new one.
({String? unitId, num? unitFactor}) cartUnitFields(
  Product product,
  CartUnit? unit,
) =>
    unit == null ||
            unit.unitId.isEmpty ||
            unit.unitId == product.unitId ||
            !(unit.factor > 0)
        ? (unitId: null, unitFactor: null)
        : (unitId: unit.unitId, unitFactor: unit.factor);

/// The fewest units of [factor] that hold [count] numbers; a box is never opened to sell part of
/// it.
int unitsHolding(num count, num factor) {
  final units = (count / factor).ceil();
  // The division may land just above a whole number (0.3 / 0.1).
  return units > 1 && baseQuantity(units - 1, factor) >= count
      ? units - 1
      : units;
}

/// Sells a line in another unit. The quantity stays, and so does the cashier's discount; the price
/// is worked out again. A line with IMEIs goes up to hold them all, and production numbers over the
/// new quantity go from the last one back. The line is not joined with one that is now the same. An
/// add-on and a line charged by a worker keep their unit, and a bundle only ever takes the
/// product's own.
List<CartLine> setLineUnit(
  List<CartLine> lines,
  String lineId,
  CartUnit unit,
) =>
    followMenus([
      for (final l in lines)
        if (l.id != lineId || isAddonLine(l) || l.charge != null)
          l
        else
          _withUnit(l, unit),
    ]);

CartLine _withUnit(CartLine line, CartUnit unit) {
  final sold = cartUnitFields(line.product, unit);
  final next = line.copyWith(
    unitId: sold.unitId,
    unitFactor: sold.unitFactor,
    unitPrice: null,
    priceSource: null,
  );
  if (sameLineUnit(line, next)) return line;
  final isBundle =
      line.bundleComponents != null || line.product.type == ProductType.bundle;
  if (isBundle && !lineUnit(next).isOwn) return line;
  final serials = line.serials;
  if (serials == null || serials.isEmpty) return next;
  // The numbers counted an own unit that is no more: held to the new one they would multiply the
  // sale.
  if (_ownUnitReplaced(line.product, line)) {
    return next.copyWith(serials: const []);
  }
  if (line.product.serialTracking == SerialTracking.unique) {
    final holding = unitsHolding(serials.length, lineUnit(next).factor);
    return next.copyWith(qty: max(line.qty, holding));
  }
  return next.copyWith(serials: trimSerials(serials, lineBaseQty(next)));
}

/// A unit a product is sold in. [sellPrice] null: the price follows the own unit's times the
/// content ([factor]).
typedef UnitForSale = ({
  String unitId,
  String name,
  num factor,
  num? sellPrice,
});

/// The units a product is sold in, its own first. A bundle is sold in its own unit only.
List<UnitForSale> unitsForSale(Product product) {
  final own = (
    unitId: product.unitId,
    name: product.unit?.name ?? '',
    factor: 1,
    sellPrice: product.sellPrice,
  );
  if (product.type == ProductType.bundle) return [own];
  // `List.sort` is not stable while the source's `Array.sort` is, so an equal sort falls back to the
  // place in the list.
  final others = [...(product.units ?? const <ProductOtherUnit>[]).indexed]
    ..sort((a, b) {
      final bySort = a.$2.sort.compareTo(b.$2.sort);
      return bySort != 0 ? bySort : a.$1 - b.$1;
    });
  return [
    own,
    for (final (_, u) in others)
      (
        unitId: u.unitId,
        name: u.unit?.name ?? '',
        factor: u.quantity,
        sellPrice: u.sellPrice,
      ),
  ];
}

/// What changed about the unit of a line since it was added.
@freezed
sealed class StaleLineUnit with _$StaleLineUnit {
  /// The unit holds [factor] own units now.
  const factory StaleLineUnit.content(num factor) = StaleContent;

  /// The product is no longer sold in it.
  const factory StaleLineUnit.removed() = StaleRemoved;
}

/// What changed about the unit of a line since it was added; null for nothing.
StaleLineUnit? staleLineUnit(CartLine line) {
  final unit = lineUnit(line);
  if (unit.isOwn) return null;
  if (unit.unitId == line.product.unitId) return const StaleLineUnit.content(1);
  final now = _otherUnit(line.product, unit.unitId);
  if (now == null) return const StaleLineUnit.removed();
  return roundPrice(now.quantity) == roundPrice(unit.factor)
      ? null
      : StaleLineUnit.content(now.quantity);
}

/// The lines with the units their products have now; the content a line was sold with stays
/// ([staleLineUnit]). When the product's own unit was replaced, every line names the unit it was
/// sold in, and the selling price comes along: it is the price of the own unit.
List<CartLine> refreshLineUnits(List<CartLine> lines, List<Product> products) {
  final byId = {for (final p in products) p.id: p};
  return [
    for (final l in lines)
      if (byId[l.product.id] case final now?) _withUnitsOf(l, now) else l,
  ];
}

CartLine _withUnitsOf(CartLine line, Product now) {
  final product = line.product.copyWith(
    unitId: now.unitId,
    unit: now.unit,
    units: now.units,
  );
  if (line.product.unitId.isEmpty || line.product.unitId == now.unitId) {
    return line.copyWith(product: product);
  }
  final sold = lineUnit(line);
  return line.copyWith(
    unitId: sold.unitId,
    unitFactor: sold.factor,
    product: product.copyWith(sellPrice: now.sellPrice),
  );
}

/// The unit of a line as pricing reads it: '' prices from the own unit, its rows and its selling
/// price times [factor] (1 for the own unit). [sellPrice] is the price the product sets for the
/// unit, null for none.
typedef PricedUnit = ({String unitId, num factor, num? sellPrice});

/// The unit of a line, the same as the server reads it. A line that keeps another content than the
/// unit has now, or whose unit the product no longer has, is priced from the own unit: the unit's
/// selling price and adjustments are for its content of now. A line from before the own unit was
/// replaced is priced by what its unit is now, since the price of the own unit is for the new one.
///
/// Read from [product], which is the line's own except when a price is asked for another one.
PricedUnit pricedUnit(Product product, CartLine line) {
  final unitId = line.unitId ?? '';
  if (unitId.isEmpty || unitId == product.unitId) {
    return (unitId: '', factor: 1, sellPrice: null);
  }
  final kept = _keptContent(line);
  final unit = _otherUnit(product, unitId);
  if (unit != null &&
      (kept == 0 ||
          kept == roundPrice(unit.quantity) ||
          _ownUnitReplaced(product, line))) {
    return (
      unitId: unit.unitId,
      factor: unit.quantity,
      sellPrice: unit.sellPrice,
    );
  }
  return (
    unitId: '',
    factor: kept > 0 ? line.unitFactor! : 1,
    sellPrice: null,
  );
}

/// The quantity of a line in the product's own unit, what an amount per unit ("@500") counts.
num lineOwnUnits(CartLine line) =>
    line.qty * pricedUnit(line.product, line).factor;

/// The price a line is sold at: an add-on's special price (0 included), else the one the synced
/// adjustments resolved, else the product's own for the unit of the line.
num linePrice(CartLine line) {
  final set = line.addon?.fixedPrice ?? line.unitPrice;
  if (set != null) return set;
  final unit = pricedUnit(line.product, line);
  return unit.sellPrice ?? unitPrice(line.product.sellPrice ?? 0, unit.factor);
}

/// Takes a row out, with its add-ons. An add-on does not go on its own: it is changed with its
/// menu's picks (`replaceMenuSelection`).
List<CartLine> removeLine(List<CartLine> lines, String lineId) =>
    lines.where((l) => _menuId(l) != lineId).toList();

/// A discount the cashier typed on a cart row: a percentage or a flat amount.
///
/// Modelled as a closed union rather than two nullable fields, because the invariant is
/// the whole point: **a line carries one or the other, never both.** The backend applies
/// `discount_amount` when it is set and only falls back to `discount_percent` otherwise,
/// so a line carrying both silently loses the percentage. Two nullable fields would let a
/// caller pass both and discover the loss at reconciliation; this shape makes it
/// unrepresentable. `.claude/rules/patterns.md` §2a.3.
///
/// Hand-written rather than `freezed`: it is never compared, copied, or serialized, only
/// matched on. §2a.5.
sealed class CartDiscount {
  const CartDiscount();
}

final class CartDiscountPercent extends CartDiscount {
  const CartDiscountPercent(this.percent);
  final num percent;
}

final class CartDiscountAmount extends CartDiscount {
  const CartDiscountAmount(this.amount);
  final num amount;
}

/// Sets a row's discount, clearing whichever kind it was not given.
///
/// Switching from "10%" to "5.000 off" is a replacement, not an addition — which is also
/// what the cashier means by typing the second one.
List<CartLine> setLineDiscount(
  List<CartLine> lines,
  String lineId,
  CartDiscount discount,
) {
  final (num percent, num amount) = switch (discount) {
    CartDiscountPercent(:final percent) => (_clampDiscountPercent(percent), 0),
    CartDiscountAmount(:final amount) => (0, _clampMoney(amount)),
  };
  return [
    for (final line in lines)
      if (line.id == lineId)
        line.copyWith(
          discountPercent: amount > 0 ? null : (percent != 0 ? percent : null),
          discountAmount: amount != 0 ? amount : null,
        )
      else
        line,
  ];
}

/// Clamps a percentage into 0..100.
///
/// Non-nullable, unlike the source's `number | undefined`. The source had to accept
/// `undefined` because its discount object carried two optional fields; [CartDiscount] is
/// a closed union, so a caller cannot reach here without a number. Accepting null anyway
/// would be a branch no test could ever execute.
num _clampDiscountPercent(num value) {
  if (!value.isFinite) return 0;
  return min(100, max(0, value));
}

/// Never negative, never NaN. Infinity collapses to 0 rather than staying infinite, which
/// is what the source's `Number.isFinite` guard did.
num _clampMoney(num value) {
  if (!value.isFinite) return 0;
  return max(0, value);
}

/// A whole-bill discount cannot exceed the bill; the server rejects a negative total and
/// there is no such thing as a sale that pays the customer.
num clampHeaderDiscount(num discount, num linesTotal) =>
    min(_clampMoney(discount), max(0, linesTotal));

/// The whole-bill discount: a percentage **or** a flat amount, never both. The field the
/// cashier touches replaces the other, see [setBillDiscount].
@freezed
abstract class BillDiscount with _$BillDiscount {
  const factory BillDiscount({num? amount, num? percent}) = _BillDiscount;
}

/// What a [BillDiscount] comes to against a base.
typedef ResolvedBillDiscount = ({num amount, num percent});

/// Normalises a bill discount so at most one of the two modes is set.
BillDiscount setBillDiscount(BillDiscount next) {
  final percent = _clampDiscountPercent(next.percent ?? 0);
  final amount = _clampMoney(next.amount ?? 0);
  if (percent > 0) return BillDiscount(percent: percent);
  if (amount > 0) return BillDiscount(amount: amount);
  return const BillDiscount();
}

/// [base] is the cart total after line discounts and line tax, the figure the flat amount has
/// always been taken from. The server recomputes a percentage from subtotal + tax, which is
/// the same figure, so the till and the posted sale agree.
ResolvedBillDiscount resolveBillDiscount(BillDiscount discount, num base) {
  final safeBase = base.isFinite ? max(0, base) : 0;
  final percent = _clampDiscountPercent(discount.percent ?? 0);
  // Rounded to a whole rupiah, as the server rounds it: the total shown and the total
  // posted must match exactly, or an exact cash payment falls short by a fraction.
  // `num.round()` and JS `Math.round` agree for non-negative values (half rounds up).
  if (percent > 0) {
    return (amount: (safeBase * percent / 100).round(), percent: percent);
  }
  return (
    amount: clampHeaderDiscount(discount.amount ?? 0, safeBase),
    percent: 0,
  );
}
