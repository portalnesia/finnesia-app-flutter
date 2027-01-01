/*
 * Copyright (c) Portalnesia - All Rights Reserved
 * Unauthorized copying of this file, via any medium is strictly prohibited
 * Proprietary and confidential
 * Written by Putu Aditya <aditya@portalnesia.com>
 */

/// What a printed receipt lists.
///
/// Ported from `apps/web/src/lib/pos-receipt.ts` in `finnesia-monorepo`.
///
/// The lines live on the sale's invoice, not on the sale: `pos_sales` has no items table,
/// and `POSSale` carries no `Items` field. The receipt used to read `sale.items` — a field
/// the server never sends — so `?? []` swallowed it and every receipt printed a header, a
/// total, and no goods at all. It then printed `product_id`, so the first thing a fixed
/// receipt would have shown the customer was a ULID.
library;

import 'dart:collection' show UnmodifiableListView;
import 'dart:math' show max;

import 'package:freezed_annotation/freezed_annotation.dart';
import 'package:pn_types/src/addon.dart';
import 'package:pn_types/src/category.dart';
import 'package:pn_types/src/pos.dart';
import 'package:pn_types/src/pos_promotion.dart';
import 'package:pn_types/src/pos_serial.dart';

import 'discount_formula.dart';
import 'discount_formula_text.dart';
import 'format.dart' show formatCount, posCurrencyPrefix, posNumberLocale;
import 'js_compat.dart';
import 'pos_bundle_serial.dart';
import 'pos_calculations.dart';
import 'pos_cart.dart';
import 'pos_promotion.dart';
import 'pos_serial.dart';

part 'pos_receipt.freezed.dart';

/// One discount under a receipt line, in the words the customer reads: a promotion by its name,
/// the starting discount by where it came from, the cashier's own step as "Diskon" (with its
/// percent when it is one). Never the formula (T29).
///
/// Ported from `ReceiptDiscountRow` in `apps/web/src/lib/pos-receipt.ts`. The words themselves
/// are the caller's: `pn_pos` has no language context (`.claude/rules/style.md` §7).
@freezed
sealed class ReceiptDiscountRow with _$ReceiptDiscountRow {
  const factory ReceiptDiscountRow.promotion({
    required String name,
    required num amount,
  }) = ReceiptPromotionRow;

  /// [source] is null for a source this build does not know; [label] is the sales category's
  /// name for ADJUSTMENT, empty otherwise; [text] the starting discount in words ("5%",
  /// "5% + 2%", "Rp 1.000").
  const factory ReceiptDiscountRow.initial({
    required POSInitialDiscountSource? source,
    required String label,
    required String text,
    required num amount,
  }) = ReceiptInitialDiscountRow;

  /// [percent] is set only when the cashier's step is a single percent ("2", "12.5").
  const factory ReceiptDiscountRow.manual({
    String? percent,
    required num amount,
  }) = ReceiptManualDiscountRow;
}

/// One line of a sale's invoice, reduced to what a receipt reads.
///
/// A record rather than a ported class: [posReceiptLines] is the only thing that consumes
/// it, the fields are never serialized, and the real wire type belongs to the API layer
/// that will declare the whole invoice payload in one place. Declaring a partial
/// `SalesInvoiceItem` class here would create a second, thinner definition of a wire type
/// that already has an owner.
typedef InvoiceItem = ({
  /// The line's own id, carried through so a caller can key rows by it.
  String id,

  /// The related product's name, when the invoice was loaded with the relation.
  String? productName,

  /// Free text for a line typed by hand. May be empty.
  String? description,
  num quantity,
  num price,
  num? discountPercent,
  num? discountAmount,

  /// `line_subtotal` from the server: the line after its discount, before tax.
  num lineSubtotal,

  /// `line_total` from the server: what the customer actually pays for this line.
  num lineTotal,

  /// The related product's category, when the invoice was loaded with the relation. Used by
  /// `pos_print_category.dart` for kitchen/bar tickets; the customer receipt ignores it.
  Category? category,

  /// Free text the cashier typed for the kitchen ("tidak pedas"); `null` when the line has
  /// none. Blank is read as none by [posReceiptLines] and `pos_print_category.dart`.
  String? note,

  /// `discount_formula`: the canonical tiered discount; null or empty on an old line.
  String? discountFormula,

  /// `manual_discount_formula`: the starting discount then the cashier's step. The server
  /// stores it NULL on a line without promotions.
  String? manualDiscountFormula,

  /// The line's promotion trail, in any order; [posReceiptLines] sorts it.
  List<SalesInvoicePromotion>? promotions,
  String? initialDiscountFormula,
  POSInitialDiscountSource? initialDiscountSource,
  String? initialDiscountLabel,

  /// The serial or production numbers sold on the line, as the receipt prints them: a number of
  /// the line's own product has no product name ([invoiceItemOf] drops it), a bundle
  /// component's keeps it. Null or empty on a line without numbers.
  List<POSSerialAssignment>? serials,

  /// The unit sold when it is not the product's own ([itemSoldUnit]).
  SoldUnit? soldUnit,
});

/// A unit other than the product's own: its name, null when it is not known, and how many of the
/// own unit one of it holds.
typedef SoldUnit = ({String? name, num factor});

/// The lines of one sale with what ties its menus and add-ons together, for [posReceiptLines] and
/// `receiptLinesWithCategory`. Built by [invoiceItemsOf].
///
/// The ties live on the list rather than on [InvoiceItem]: they only mean something among the lines
/// of one sale. Everything on the way to a receipt or a ticket takes this type and not a
/// `List<InvoiceItem>`: a copy made with `map` or `toList` lost the ties, and must not compile as
/// a sale's lines.
final class InvoiceItems extends UnmodifiableListView<InvoiceItem> {
  /// Lines known to have no add-ons.
  InvoiceItems.plain(super.source)
      : _menus = const {},
        _addons = const {},
        _ticketModes = const {},
        _choices = const {},
        _sold = const {};

  InvoiceItems._(
    super.source, {
    required Map<String, InvoiceItem> menus,
    required Map<String, List<InvoiceItem>> addons,
    required Map<String, AddonTicketMode> ticketModes,
    required Map<String, List<MenuChoice>> choices,
    required Map<String, SalesInvoiceItem> sold,
  })  : _menus = menus,
        _addons = addons,
        _ticketModes = ticketModes,
        _choices = choices,
        _sold = sold;

  // All by line id.
  final Map<String, InvoiceItem> _menus;
  final Map<String, List<InvoiceItem>> _addons;
  final Map<String, AddonTicketMode> _ticketModes;
  final Map<String, List<MenuChoice>> _choices;
  final Map<String, SalesInvoiceItem> _sold;

  /// The menu [item] is an add-on of; null for any other line, and for an add-on whose menu is not
  /// in the sale any more (a corrected invoice), which is a line like any other.
  InvoiceItem? menuOf(InvoiceItem item) => _menus[item.id];

  /// The add-ons of a menu, in the order of the sale.
  List<InvoiceItem> addonsOf(InvoiceItem item) => _addons[item.id] ?? const [];

  /// The kitchen ticket an add-on goes to; its menu's when the sale does not say.
  AddonTicketMode ticketModeOf(InvoiceItem item) =>
      _ticketModes[item.id] ?? AddonTicketMode.menu;

  /// The text choices of a menu, quantities per menu.
  List<MenuChoice> choicesOf(InvoiceItem item) => _choices[item.id] ?? const [];

  /// The lines as sold, in the order of the sale, for what only a receipt layout prints: the
  /// salesperson, the code and the category. Empty for [InvoiceItems.plain].
  Iterable<SalesInvoiceItem> get soldLines => _sold.values;

  SalesInvoiceItem? soldLine(String lineId) => _sold[lineId];
}

/// The lines of a sale in the shape a receipt reads ([invoiceItemOf]), add-ons tied to their menus.
///
/// In the order the sale was rung up when the server says it (`line_order`); a sale recorded before
/// that field keeps the order it came in.
InvoiceItems invoiceItemsOf(Iterable<SalesInvoiceItem> items) {
  // `List.sort` is not stable, so lines without a different order keep the one they came in.
  final ordered = [...items.indexed]..sort((a, b) {
      final byOrder = (a.$2.lineOrder ?? 0).compareTo(b.$2.lineOrder ?? 0);
      return byOrder != 0 ? byOrder : a.$1 - b.$1;
    });
  final lines = [
    for (final (_, i) in ordered) (stored: i, item: invoiceItemOf(i)),
  ];
  final menuLines = {
    for (final l in lines)
      if (orAbsent(l.stored.parentItemId) == null) l.item.id: l.item,
  };
  final menus = <String, InvoiceItem>{};
  final addons = <String, List<InvoiceItem>>{};
  final ticketModes = <String, AddonTicketMode>{};
  final choices = <String, List<MenuChoice>>{};
  for (final (:stored, :item) in lines) {
    if (stored.menuChoices case final picked? when picked.isNotEmpty) {
      choices[item.id] = picked;
    }
    final menu = menuLines[stored.parentItemId];
    if (menu == null) continue;
    menus[item.id] = menu;
    (addons[menu.id] ??= []).add(item);
    if (stored.addonTicketMode case final mode?) ticketModes[item.id] = mode;
  }
  return InvoiceItems._(
    [for (final l in lines) l.item],
    menus: menus,
    addons: addons,
    ticketModes: ticketModes,
    choices: choices,
    sold: {for (final l in lines) l.item.id: l.stored},
  );
}

/// One row of the receipt.
///
/// [discount] comes from the discount the cashier entered. A price gap is not reliable here:
/// on an inclusive-tax line the gap is the tax carved out of the price, not a discount.
typedef ReceiptLine = ({
  String id,
  String name,
  num quantity,

  /// The name of the unit sold, when it is not the product's own; null otherwise.
  String? unit,
  num price,
  num discount,

  /// The tiered discount as words for the customer ("2,5% + Rp 1.500"); null for a line stored
  /// without one. Never the "#" syntax (T29).
  String? discountDetail,

  /// Promotions, starting discount and cashier step, one row each, on a line the till sent with
  /// promotions or a starting discount; null on an old-style line, which reports [discount].
  List<ReceiptDiscountRow>? discountRows,

  /// Quantity times the printed price (tax inside it on a tax-inclusive line), before any
  /// discount: what a printed slip shows at the right of the line, with the discount rows under
  /// it taking it down to the line's share of the printed subtotal.
  num gross,

  /// `line_total` from the server: after the discount, tax included. The sale history shows it.
  num total,

  /// Trimmed note, or `null` when the line has none.
  String? note,

  /// The numbers printed under the line ([receiptSerialRows]); null when it has none.
  List<POSSerialAssignment>? serials,

  /// An add-on, printed under the menu row before it.
  bool isAddon,

  /// The text choices printed under a menu, quantities per menu; empty when it has none.
  List<MenuChoice> choices,
});

/// The words of the number rows; [component] heads a bundle component's numbers ("Komponen").
/// Without it a bundle's numbers print as on any other line.
///
/// Ported from `ReceiptSerialLabels` in `pos-receipt.ts`.
class ReceiptSerialLabels extends SerialReceiptLabels {
  const ReceiptSerialLabels({
    required super.serial,
    required super.batch,
    required super.expiry,
    this.component,
  });

  /// Before a component's name: "Komponen".
  final String? component;
}

/// The rows printed under a receipt line for its numbers. A bundle line's numbers come under the
/// name of their component ("Komponen: HP A15"), one indent step further; a number whose
/// component is not known is printed as on any other line. The heading is not wrapped, as the
/// line's own name is not.
///
/// Ported from `receiptSerialRows` in `pos-receipt.ts`.
List<String> receiptSerialRows(
  List<POSSerialAssignment> serials,
  ReceiptSerialLabels labels,
  int columns, {
  String indent = '  ',
}) {
  final component = labels.component;
  // The source's truthiness: an empty word or name heads nothing.
  String? nameOf(POSSerialAssignment s) {
    final name = s.productName;
    return component == null ||
            component.isEmpty ||
            name == null ||
            name.isEmpty
        ? null
        : name;
  }

  final rows = <String>[];
  var i = 0;
  while (i < serials.length) {
    final name = nameOf(serials[i]);
    var j = i + 1;
    while (j < serials.length && nameOf(serials[j]) == name) {
      j++;
    }
    final group = serials.sublist(i, j);
    if (name != null) {
      rows.add('$indent$component: $name');
      rows.addAll(
          serialReceiptRows(group, labels, columns, indent: '$indent  '));
    } else {
      rows.addAll(serialReceiptRows(group, labels, columns, indent: indent));
    }
    i = j;
  }
  return rows;
}

/// The unit of a sale line when it is not the product's own, and what one of it holds. The name comes
/// from the product's units on a sale read without it, and is unknown when neither has it. A line
/// kept with a content was sold in another unit even if that unit became the product's own later.
///
/// Ported from `itemSoldUnit` in `pos-receipt.ts`.
SoldUnit? itemSoldUnit(SalesInvoiceItem item) {
  final stored = item.unitFactor ?? 1;
  final factor = stored > 0 ? stored : 1;
  final ownId = orAbsent(item.product?.unitId);
  final unitId = orAbsent(item.unitId);
  if (factor == 1 && (ownId == null || unitId == null || unitId == ownId)) {
    return null;
  }
  final listed = item.product?.units?.where((u) => u.unitId == item.unitId);
  return (
    name:
        orAbsent(item.unit?.name) ?? orAbsent(listed?.firstOrNull?.unit?.name),
    factor: factor,
  );
}

/// The name of a cart line's unit when it is not the product's own; null too when the product lost
/// that unit.
///
/// Ported from `cartLineUnitName` in `pos-receipt.ts`.
String? cartLineUnitName(CartLine line) {
  final unit = lineUnit(line);
  return unit.isOwn ? null : orAbsent(unit.unit?.name);
}

/// "2", or "2 Dus" for a line in another unit.
String countWithUnit(num quantity, String? unit) =>
    unit == null ? formatCount(quantity) : '${formatCount(quantity)} $unit';

/// Builds the receipt rows for a sale.
///
/// [invoiceItems] is `sale.invoice?.items`; pass `null` or an empty list for a sale whose
/// invoice was not loaded. A sale from the list endpoint carries no invoice relation, and
/// the receipt must render empty rather than throw on the way to the printer.
///
/// [fallbackName] covers a product deleted since the sale. It is passed in rather than
/// chosen here because it is a translated string — `.claude/rules/style.md` §7.1: a reusable
/// piece of logic must not reach for a translation itself, and `pn_pos` has no language
/// context by design.
///
/// ## The name chain, and why it is not `??`
///
/// The source is `item.product?.name || item.description || fallbackName`. JavaScript's `||`
/// treats `''` as absent, so an empty product name falls through to the description and then
/// to the fallback. **Dart's `??` only treats `null` as absent**, so a literal port would let
/// an empty name win and print a blank line on the customer's receipt.
///
/// Verified against the running source: `product.name = ''` yields the fallback there, and
/// so does `description = ''`. A product whose name was cleared in the catalogue is enough
/// to reach it. Hence [firstNonEmpty].
///
/// Note the chain does **not** trim: `'   '` is truthy in JavaScript and passes through
/// unchanged, and that is preserved. Trimming here would be a behaviour change the oracle
/// does not sanction, and the whitespace-only name would have to be rejected upstream first
/// (`.claude/rules/cross-repo.md` §4).
///
/// Every add-on comes right behind its menu.
List<ReceiptLine> posReceiptLines({
  required InvoiceItems? invoiceItems,
  required String fallbackName,
}) {
  final items = invoiceItems ?? InvoiceItems.plain(const []);
  return [
    for (final item in items)
      if (items.menuOf(item) == null) ...[
        _receiptLine(item, fallbackName, choices: items.choicesOf(item)),
        for (final addon in items.addonsOf(item))
          _receiptLine(addon, fallbackName, isAddon: true),
      ],
  ];
}

ReceiptLine _receiptLine(
  InvoiceItem item,
  String fallbackName, {
  bool isAddon = false,
  List<MenuChoice> choices = const [],
}) {
  final rows = _discountRows(item);
  return (
    id: item.id,
    // A product relation is the normal case; description covers a line typed by hand,
    // and the caller's translated fallback covers a product deleted since the sale.
    name: firstNonEmpty([item.productName, item.description, fallbackName]),
    quantity: item.quantity,
    unit: item.soldUnit?.name,
    price: item.price,
    // A line told part by part reports nothing here: the rows already say it all.
    discount: rows == null ? _receiptDiscount(item) : 0,
    discountDetail: rows == null ? _lineDetail(item) : null,
    discountRows: rows,
    gross: item.quantity * item.price,
    total: item.lineTotal,
    note: trimmedNote(item.note),
    serials:
        item.serials == null || item.serials!.isEmpty ? null : item.serials,
    isAddon: isAddon,
    choices: choices,
  );
}

/// A line the till sent with promotions or a starting discount is told part by part, in the
/// order the parts were applied: each promotion (its amount is stored), then the starting
/// discount, then the cashier's step, each taken from what the part before it left. Null for a
/// line with neither, which keeps the old single discount row.
List<ReceiptDiscountRow>? _discountRows(InvoiceItem item) {
  // A copy: the caller's list is not ours to reorder. `List.sort` is not stable, but the
  // sequence is unique per line, so order among equals never arises.
  final promotions = [...?item.promotions]
    ..sort((a, b) => a.sequence.compareTo(b.sequence));
  final initialText = item.initialDiscountFormula?.trim() ?? '';
  if (promotions.isEmpty && initialText.isEmpty) return null;

  final rows = <ReceiptDiscountRow>[];
  num running = item.quantity * item.price;
  for (final p in promotions) {
    rows.add(
      ReceiptDiscountRow.promotion(
        name: p.promotionName,
        amount: p.discountAmount,
      ),
    );
    running -= p.discountAmount;
  }
  final initial = _parsedOrNull(initialText);
  if (initial != null && initial.steps.isNotEmpty) {
    final off = applyDiscountFormula(initial, running, _pieces(item)).discount;
    rows.add(
      ReceiptDiscountRow.initial(
        source: item.initialDiscountSource,
        label: item.initialDiscountLabel ?? '',
        text: readableDiscountFormula(initialText),
        amount: off,
      ),
    );
    running -= off;
  }
  final cashier = _cashierRow(item, promotions.isEmpty, initial, running);
  if (cashier != null) rows.add(cashier);
  return rows;
}

// An "@500" step counts the product's own unit: 40 times on a box of 40.
num _pieces(InvoiceItem item) => item.quantity * (item.soldUnit?.factor ?? 1);

/// The cashier's own step: the manual part less the starting discount's leading steps. A line
/// without promotions is stored with the manual part NULL and the whole formula in
/// `discount_formula`, which then starts with the starting discount's steps the same way.
ReceiptDiscountRow? _cashierRow(
  InvoiceItem item,
  bool hasNoPromotions,
  DiscountFormula? initial,
  num running,
) {
  final manual = _parsedOrNull(item.manualDiscountFormula) ??
      (hasNoPromotions ? _parsedOrNull(item.discountFormula) : null);
  final steps = manual?.steps.skip(initial?.steps.length ?? 0).toList() ??
      const <DiscountStep>[];
  if (steps.isEmpty) return null;
  final off = applyDiscountFormula(
    DiscountFormula(steps),
    running,
    _pieces(item),
  ).discount;
  final single = steps.length == 1 && steps.first.prefix.isEmpty;
  return ReceiptDiscountRow.manual(
    percent: single ? formatDiscountPercent(steps.first.amount) : null,
    amount: off,
  );
}

/// The formula in [text], or null when it is blank or cannot be read: a receipt prints what it
/// can rather than failing over one bad stored value.
DiscountFormula? _parsedOrNull(String? text) {
  final trimmed = text?.trim() ?? '';
  if (trimmed.isEmpty) return null;
  return switch (parseDiscountFormula(trimmed)) {
    DiscountFormulaParsed(:final formula) => formula,
    DiscountFormulaRejected() => null,
  };
}

/// A discount formula in words ("5% + Rp 500"), written the way [formatCurrency] writes the
/// amounts beside it. Used by the receipt and by the till's own line.
String readableDiscountFormula(String canonical) =>
    formatDiscountFormulaReadable(
      canonical,
      posNumberLocale,
      posCurrencyPrefix,
    );

num _receiptDiscount(InvoiceItem item) {
  final percent = item.discountPercent;
  final discount = percent != null && percent != 0 && !percent.isNaN
      ? item.quantity * item.price * (percent / 100)
      : item.discountAmount ?? 0;
  // `max` matches JavaScript for NaN and keeps a negative discount from printing as a gain.
  return max(0, discount);
}

/// A recorded line, reduced to what the receipt reads. Shared by every receipt (screen, paper,
/// temporary), so none of them can read a line differently.
InvoiceItem invoiceItemOf(SalesInvoiceItem item) => (
      id: item.id,
      productName: item.product?.name,
      description: item.description,
      quantity: item.quantity,
      price: item.price,
      discountPercent: item.discountPercent,
      discountAmount: item.discountAmount,
      lineSubtotal: item.lineSubtotal,
      lineTotal: item.lineTotal,
      // The customer receipt ignores the category; the kitchen ticket groups by it.
      category: item.product?.category,
      // What the cashier typed for the kitchen; blank is read as none downstream.
      note: item.note,
      discountFormula: item.discountFormula,
      manualDiscountFormula: item.manualDiscountFormula,
      promotions: item.promotions,
      initialDiscountFormula: item.initialDiscountFormula,
      initialDiscountSource: item.initialDiscountSource,
      initialDiscountLabel: item.initialDiscountLabel,
      serials: _ownedSerials(item),
      soldUnit: itemSoldUnit(item),
    );

/// A line's numbers for the receipt. The server names the product of every number; only a number
/// of another product than the line's (a bundle's component) keeps that name, so the receipt
/// heads it "Komponen: …" while the line's own numbers print as on any other line.
///
/// Ported from `ownedSerials` in `pos-receipt.ts`; the line's product id is its product
/// relation's here, the only place this wire type carries it.
List<POSSerialAssignment>? _ownedSerials(SalesInvoiceItem item) {
  final numbers = item.serialNumbers;
  if (numbers == null) return null;
  final productId = item.product?.id;
  return [
    for (final n in numbers)
      n.productId != null && n.productId != '' && n.productId != productId
          ? n
          : n.copyWith(productName: null),
  ];
}

/// A cart line in the shape the server stores a sale line, so the cart, an offline receipt and a
/// posted receipt all tell discounts the same way ([posReceiptLines]).
///
/// Ported from `cartReceiptItem` in `pos-receipt.ts`, with the line's money from
/// [calcLineAmounts] (subtotal, tax and total apart, as the server stores them) rather than the
/// source's total-only shortcut. A line without promotions and without a starting discount is
/// written exactly as before: its old percent/amount fields and none of the new keys, so a
/// queued receipt of either shape reads the same.
///
/// [serials] false while the serial number add-on is off: the sale sends no numbers
/// (`posCheckoutItem`), so the paper prints none either.
///
/// [sales] is who the line will be booked to ([cartReceiptFigures] works it out); null while the
/// commission add-on is off.
SalesInvoiceItem cartReceiptItem(
  CartLine line, {
  POSPreferences? preferences,
  bool serials = true,
  NamedRef? sales,
}) {
  final amounts = calcLineAmounts(
    toCartMathLine(line, preferences: preferences),
  );
  final taxEnabled = preferences?.taxEnabled == true;
  final unit = lineUnit(line);
  final head = SalesInvoiceItem(
    // A line id is unique within one cart and never leaves the device (`pos_cart.dart`), which
    // is all a receipt row needs.
    id: line.id,
    quantity: line.qty,
    price: linePrice(line),
    taxId: taxEnabled ? line.product.taxId : null,
    taxRate: taxEnabled ? line.product.tax?.rate ?? 0 : 0,
    isTaxInclusive: taxEnabled && preferences?.priceIncludesTax == true,
    lineSubtotal: amounts.lineSubtotal,
    lineTax: amounts.lineTax,
    lineTotal: amounts.lineTotal,
    note: line.note,
    // The category too, so a queued sale can still print its kitchen tickets.
    product: SalesInvoiceItemProduct(
      id: line.product.id,
      name: line.product.name,
      category: line.product.category,
      unitId: unit.isOwn ? null : line.product.unitId,
      sku: orAbsent(line.product.sku),
    ),
    sales: sales,
    // Only another unit is written, so a queued receipt in the own unit stays as it always was.
    unitId: unit.isOwn ? null : unit.unitId,
    unitFactor: unit.isOwn ? null : unit.factor,
    unit: unit.isOwn ? null : unit.unit,
    serialNumbers: serials ? _cartReceiptSerials(line) : null,
    // The cart's line ids stand in for the invoice's, so the menu's id is the add-on's parent.
    parentItemId: line.addon?.parentId,
    addonTicketMode: line.addon?.ticketMode,
    menuChoices: line.menuChoices == null || line.menuChoices!.isEmpty
        ? null
        : [
            for (final c in line.menuChoices!)
              MenuChoice(group: c.group, name: c.name, quantity: c.quantity),
          ],
  );
  if (!sendsDiscountParts(line)) {
    final formula = line.discountFormula ?? '';
    return head.copyWith(
      discountFormula: formula.isEmpty ? null : formula,
      discountPercent: line.discountPercent,
      discountAmount: line.discountAmount,
    );
  }
  return _withDiscountParts(head, line);
}

/// The numbers of a cart line in the shape a posted line returns them, so an offline receipt and
/// an unpaid bill print them the way the posted sale will. A number's note is never printed.
/// Null for a line without numbers, which then writes no `serial_numbers` key.
///
/// Ported from `cartReceiptSerials` in `pos-receipt.ts`.
List<POSSerialAssignment>? _cartReceiptSerials(CartLine line) {
  if (numberedBundle(line)) {
    final numbers = [
      for (final c in line.bundleComponents!)
        for (final s
            in line.componentSerials?[c.productId] ?? const <CartSerial>[])
          POSSerialAssignment(
            serialNumberId: s.serialNumberId,
            number: s.number,
            kind: c.tracking,
            quantity: s.quantity,
            expiryDate: s.expiryDate,
            productId: c.productId,
            productName: c.name,
          ),
    ];
    return numbers.isEmpty ? null : numbers;
  }
  final kind = productTracking(line.product);
  final serials = line.serials;
  if (kind == null || serials == null || serials.isEmpty) return null;
  return [
    for (final s in serials)
      POSSerialAssignment(
        serialNumberId: s.serialNumberId,
        number: s.number,
        kind: kind,
        quantity: s.quantity,
        expiryDate: s.expiryDate,
      ),
  ];
}

SalesInvoiceItem _withDiscountParts(SalesInvoiceItem head, CartLine line) {
  final exclusive = line.excludesHeaderDiscount == true;
  // An exclusive line has no manual part: the server keeps neither the starting discount nor the
  // cashier's step on it (`posCheckoutItem`).
  final manual = exclusive ? '' : lineManualFormula(line);
  final initial = line.initialDiscount;
  final label = initial?.label ?? '';
  final promotions = [
    for (final p in line.promotions ?? const <AppliedLinePromo>[])
      SalesInvoicePromotion(
        id: '${line.id}_${p.sequence}',
        invoiceItemId: line.id,
        promotionId: p.promotionId,
        promotionName: p.name,
        sequence: p.sequence,
        formula: p.formula,
        discountAmount: p.discountAmount,
      ),
  ];
  return head.copyWith(
    discountFormula: line.discountFormula,
    manualDiscountFormula: manual.isEmpty ? null : manual,
    promotions: promotions.isEmpty ? null : promotions,
    initialDiscountFormula: initial?.formula,
    initialDiscountSource: initial?.source,
    initialDiscountLabel: label.isEmpty ? null : label,
    excludesHeaderDiscount: exclusive,
  );
}

/// The discounts on the whole sale: [promotions] are the transaction promotions by name, in
/// their order; [manualDiscount] the cashier's own bill discount.
typedef ReceiptBill = ({
  List<({String name, num amount})> promotions,
  num manualDiscount,
});

/// The discounts on the whole sale: named transaction promotions first, then the cashier's bill
/// discount, which is the sale's `discount_amount` less what the promotions took.
///
/// Ported from `posReceiptBill` in `pos-receipt.ts`. [promotionDiscountAmount] is the invoice's
/// stored total; a sale without it (older, or built on the till) sums the promotions instead.
/// A promotion that belongs to a line is told under that line, not here.
ReceiptBill posReceiptBill({
  required num discountAmount,
  required num? promotionDiscountAmount,
  required List<SalesInvoicePromotion>? promotions,
}) {
  final trail = [
    for (final p in promotions ?? const <SalesInvoicePromotion>[])
      if (p.invoiceItemId == null || p.invoiceItemId == '') p,
  ]..sort((a, b) => a.sequence.compareTo(b.sequence));
  final named = [
    for (final p in trail) (name: p.promotionName, amount: p.discountAmount),
  ];
  final promotionTotal =
      promotionDiscountAmount ?? named.fold<num>(0, (sum, p) => sum + p.amount);
  return (
    promotions: named,
    manualDiscount: max(0, discountAmount - promotionTotal),
  );
}

String? _lineDetail(InvoiceItem item) {
  final canonical = item.discountFormula?.trim() ?? '';
  return canonical.isEmpty ? null : readableDiscountFormula(canonical);
}

/// A note with its surrounding whitespace removed, or `null` when nothing is left.
String? trimmedNote(String? note) {
  final trimmed = note?.trim() ?? '';
  return trimmed.isEmpty ? null : trimmed;
}

/// "10" and "12.5", never "10.0000": the column stores four decimals the customer should
/// not see.
String formatDiscountPercent(num percent) {
  final rounded = (percent * 100).round() / 100;
  return rounded == rounded.truncateToDouble()
      ? rounded.toInt().toString()
      : rounded.toString();
}
