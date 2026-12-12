/*
 * Copyright (c) Portalnesia - All Rights Reserved
 * Unauthorized copying of this file, via any medium is strictly prohibited
 * Proprietary and confidential
 * Written by Putu Aditya <aditya@portalnesia.com>
 */

/// Customer prices and promotions on the till's cart, worked out on the device so the till keeps
/// selling offline.
///
/// Ported from `finnesia-monorepo/packages/shared/src/pos/pos-promotion.ts`
/// (`plan/promo-diskon/README.md`). Pure: the till feeds it the synced adjustments and
/// promotions, the device's own date and clock, and the cart; it answers the priced lines, the
/// transaction promotions and the figures the cart shows and posts. The server takes the result
/// as sent and only re-checks it, so every rule here mirrors the server's (the engines
/// themselves are shared with it through the discount fixture).
library;

import 'dart:math' show max, min;

import 'package:pn_types/src/pos.dart';
import 'package:pn_types/src/pos_promotion.dart';

import 'discount_formula.dart';
import 'permissions.dart';
import 'pos_bundle_serial.dart';
import 'pos_calculations.dart';
import 'pos_cart.dart';
import 'pos_serial.dart';
import 'pos_split.dart';
import 'price_resolver.dart';
import 'promotion_engine.dart';

/// "Lepas promo": taking a promotion off a line or off the sale.
bool canOverridePromotion(Permissions permissions) =>
    permissions.can('promotion.override');

/// Changing or removing a line's starting discount.
bool canOverrideInitialDiscount(Permissions permissions) =>
    permissions.can('sales.initial_discount.override');

/// The checkout DTO's own limit on the override log.
const maxDiscountOverrides = 50;

/// The synced adjustments of the outlet's branch, ready for the resolver.
final class CartPricing {
  const CartPricing({
    required this.generalCategoryId,
    required this.categoryNames,
    required this.priceRows,
    required this.discountRows,
  });

  final String generalCategoryId;
  final Map<String, String> categoryNames;
  final List<POSPriceCandidate> priceRows;
  final List<POSPriceCandidate> discountRows;
}

/// The customer's side of pricing; an empty category reads as Umum.
final class PricingCustomer {
  const PricingCustomer({
    this.priceCategoryId = '',
    this.discountCategoryId = '',
    this.defaultDiscountFormula,
  });

  final String priceCategoryId;
  final String discountCategoryId;
  final String? defaultDiscountFormula;
}

/// Where and when promotions are evaluated, and what the cashier picked or took off.
final class PromotionContext {
  const PromotionContext({
    required this.date,
    required this.clock,
    required this.branchId,
    required this.outletId,
    required this.taxEnabled,
    required this.taxInclusive,
    this.manualPromotionIds = const [],
    this.excludedPromotionIds = const [],
  });

  /// The device's date and clock: a promotion with hours is the till's own business.
  final String date;
  final String clock;
  final String branchId;
  final String outletId;
  final bool taxEnabled;
  final bool taxInclusive;
  final List<String> manualPromotionIds;
  final List<String> excludedPromotionIds;
}

final class CartPromotionResult {
  const CartPromotionResult({
    required this.lines,
    required this.transactionPromotions,
    required this.manualPromotions,
  });

  final List<CartLine> lines;
  final List<AppliedTransactionPromo> transactionPromotions;

  /// Hand-picked promotions that apply here and now, picked or not ("Promo Transaksi").
  final List<POSPromotionRule> manualPromotions;
}

/// The adjustments as the cart reads them; null while the add-on is off or nothing was synced.
CartPricing? cartPricingFromSync(POSPriceAdjustmentSyncResponse? r) {
  if (r == null || !r.enabled) return null;
  return CartPricing(
    generalCategoryId: r.generalCategoryId,
    categoryNames: {for (final c in r.salesCategories) c.id: c.name},
    priceRows: r.priceRows,
    discountRows: r.discountRows,
  );
}

String _canonicalOrEmpty(String? text) {
  try {
    return normalizeDiscountFormula(text ?? '');
  } on DiscountFormulaException {
    return '';
  }
}

String? _tryCompose(List<String> promo, String manual) {
  try {
    return composeDiscountFormula(promo, manual);
  } on DiscountFormulaException {
    return null;
  }
}

CartLine _withoutPricing(CartLine line) => line.copyWith(
      unitPrice: null,
      priceSource: null,
      initialDiscount: null,
      initialDiscountOverridden: null,
    );

bool _hasPricing(CartLine l) =>
    l.unitPrice != null ||
    l.priceSource != null ||
    l.initialDiscount != null ||
    l.initialDiscountOverridden != null;

/// Prices every line from the synced adjustments: its unit price and its starting discount. A
/// starting discount the cashier changed or removed stays as they left it. The line's unit is
/// the product's own on the till, so its quantity is what the tiers are compared with.
///
/// [pricing] is null while customer pricing is off; [customer] is null for a walk-in sale.
List<CartLine> priceCart(
  List<CartLine> lines, {
  required String date,
  CartPricing? pricing,
  PricingCustomer? customer,
}) {
  if (pricing == null) {
    return [for (final l in lines) _hasPricing(l) ? _withoutPricing(l) : l];
  }
  final priceRows = effectiveCandidates(pricing.priceRows, date);
  final discountRows = effectiveCandidates(pricing.discountRows, date);
  return [
    for (final line in lines)
      _priceLine(line, pricing, customer, priceRows, discountRows),
  ];
}

CartLine _priceLine(
  CartLine line,
  CartPricing pricing,
  PricingCustomer? customer,
  List<POSPriceCandidate> priceRows,
  List<POSPriceCandidate> discountRows,
) {
  final p = line.product;
  List<POSPriceCandidate> forProduct(List<POSPriceCandidate> rows) => [
        for (final r in rows)
          if (r.productId == p.id) r,
      ];
  final quote = resolvePrice(
    PriceQuoteInput(
      productId: p.id,
      quantity: line.qty,
      sellPrice: p.sellPrice ?? 0,
      wholesaleEnabled: p.wholesaleEnabled,
      productDiscountFormula: p.defaultDiscountFormula,
      customerDiscountFormula: customer?.defaultDiscountFormula,
      priceCategoryId: customer?.priceCategoryId ?? '',
      discountCategoryId: customer?.discountCategoryId ?? '',
      generalCategoryId: pricing.generalCategoryId,
    ),
    forProduct(priceRows),
    forProduct(discountRows),
  );
  final priced = line.copyWith(
    unitPrice: quote.price,
    priceSource: quote.priceSource,
  );
  if (line.initialDiscountOverridden == true) return priced;
  final formula = _canonicalOrEmpty(quote.discountFormula);
  final source = quote.discountSource;
  if (formula.isEmpty || source == null) {
    return priced.copyWith(initialDiscount: null);
  }
  // The category's name is copied so a reprint still names it after the master changes.
  final discountCategory = customer?.discountCategoryId ?? '';
  final categoryId = discountCategory.isNotEmpty
      ? discountCategory
      : pricing.generalCategoryId;
  final label = source == POSInitialDiscountSource.adjustment
      ? (pricing.categoryNames[categoryId] ?? '')
      : '';
  return priced.copyWith(
    initialDiscount: LineInitialDiscount(
      formula: formula,
      source: source,
      label: label,
    ),
  );
}

/// The cashier's own step as a formula step: a percent "p" or a whole-line amount "#n".
String cashierStep(CartLine line) {
  final percent = line.discountPercent;
  if (percent != null && percent > 0) {
    return formatDiscountNumber(percent.toDouble());
  }
  final amount = line.discountAmount;
  if (amount != null && amount > 0) {
    return '#${formatDiscountNumber(amount.toDouble())}';
  }
  return '';
}

/// The non-promotion part of a line: the starting discount, then the cashier's step. A chain
/// too long to carry keeps the starting discount alone.
String lineManualFormula(CartLine line) {
  final initial = line.initialDiscount?.formula ?? '';
  return _tryCompose(
          initial.isEmpty ? const [] : [initial], cashierStep(line)) ??
      _canonicalOrEmpty(initial);
}

/// Whether [r]'s schedule holds at the till, at the device's date and clock, at this branch and
/// outlet. Shared with the offers list, which must leave out what the cart cannot use.
bool promotionScheduleApplies(POSPromotionRule r, PromotionContext ctx) =>
    promoScheduleMatches(
      promoScheduleFromSync(r.schedule),
      date: ctx.date,
      clock: ctx.clock,
      channel: channelPos,
      branchId: ctx.branchId,
      outletId: ctx.outletId,
    );

CartLine _withoutPromotions(CartLine line) => line.copyWith(
      promotions: null,
      excludesHeaderDiscount: null,
      discountFormula: null,
    );

/// Lands the promotions on the cart and composes every line's formula: promotions, then the
/// starting discount, then the cashier's step.
///
/// [rules] is null while the promotions add-on is off. Only promotions whose schedule holds at
/// the device's date and clock, at the till, at this branch and outlet, are used; a hand-picked
/// one only once it is picked, and one the cashier took off never. A line holding a promotion
/// that allows no other discount loses its starting discount and the cashier's step, and the
/// bill discount skips it.
CartPromotionResult applyCartPromotions(
  List<CartLine> lines,
  List<POSPromotionRule>? rules,
  PromotionContext ctx,
) {
  final base = [for (final l in lines) _withoutPromotions(l)];
  final excluded = ctx.excludedPromotionIds.toSet();
  final live = [
    for (final r in rules ?? const <POSPromotionRule>[])
      if (!excluded.contains(r.id) && promotionScheduleApplies(r, ctx)) r,
  ];
  final picked = ctx.manualPromotionIds.toSet();
  final used = [
    for (final r in live)
      if (!r.isManual || picked.contains(r.id)) r,
  ];
  final allowOthers = {for (final r in used) r.id: r.allowOtherDiscounts};
  final engineRules = [for (final r in used) promoRuleFromSync(r)];

  PromoResult evaluate(Set<String> stripped) => evaluatePromotions(
        [
          for (final l in base)
            PromoLine(
              key: l.id,
              productId: l.product.id,
              categoryId: l.product.categoryId ?? '',
              brandId: l.product.merekId ?? '',
              quantity: l.qty,
              price: linePrice(l),
              baseRatio: l.product.unit?.conversionRatio ?? 1,
              manualFormula:
                  stripped.contains(l.id) ? '' : lineManualFormula(l),
              taxRate: ctx.taxEnabled ? (l.product.tax?.rate ?? 0) : 0,
            ),
        ],
        engineRules,
        taxInclusive: ctx.taxEnabled && ctx.taxInclusive,
      );
  Set<String> exclusiveOf(PromoResult result) => {
        for (final r in result.lines)
          if (r.applied.any((a) => allowOthers[a.promotionId] == false)) r.key,
      };

  // A line held by an exclusive promotion counts toward amount conditions without its other
  // discounts, since it will not carry them. Stripping can change which promotions land, so
  // the evaluation runs again until the stripped lines settle (a few rounds at most).
  var stripped = <String>{};
  var result = engineRules.isNotEmpty ? evaluate(stripped) : null;
  for (var round = 0; result != null && round < 3; round++) {
    final next = exclusiveOf(result);
    if (next.length == stripped.length && next.containsAll(stripped)) break;
    stripped = next;
    result = evaluate(stripped);
  }
  final exclusive = result != null ? exclusiveOf(result) : const <String>{};

  return CartPromotionResult(
    lines: [
      for (var i = 0; i < base.length; i++)
        _landLine(
          base[i],
          result?.lines[i].applied ?? const [],
          exclusive.contains(base[i].id),
          allowOthers,
        ),
    ],
    // A transaction promotion that allows no other discount keeps the cashier's bill discount
    // off the sale (summarizeCart); the lines keep their own discounts, since the promotion is
    // measured on them.
    transactionPromotions: [
      for (final a in result?.transaction ?? const <PromoApplied>[])
        AppliedTransactionPromo(
          promotionId: a.promotionId,
          name: a.name,
          formula: a.formula,
          sequence: a.sequence,
          discountAmount: a.discountAmount,
          allowOtherDiscounts:
              allowOthers[a.promotionId] == false ? false : null,
        ),
    ],
    manualPromotions: [
      for (final r in live)
        if (r.isManual) r,
    ],
  );
}

CartLine _landLine(
  CartLine line,
  List<PromoApplied> applied,
  bool isExclusive,
  Map<String, bool> allowOthers,
) {
  var next = line;
  if (isExclusive) {
    next = next.copyWith(
      initialDiscount: null,
      initialDiscountOverridden: null,
      discountPercent: null,
      discountAmount: null,
      excludesHeaderDiscount: true,
    );
  }
  if (applied.isNotEmpty) {
    next = next.copyWith(
      promotions: [
        for (final a in applied)
          AppliedLinePromo(
            promotionId: a.promotionId,
            name: a.name,
            formula: a.formula,
            sequence: a.sequence,
            discountAmount: a.discountAmount,
            allowOtherDiscounts: allowOthers[a.promotionId] ?? true,
          ),
      ],
    );
  }
  if (applied.isEmpty && next.initialDiscount == null) return next;
  final promoFormulas = [for (final a in applied) a.formula];
  final formula = _tryCompose(promoFormulas, lineManualFormula(next)) ??
      _tryCompose(promoFormulas, '');
  return formula != null && formula.isNotEmpty
      ? next.copyWith(discountFormula: formula)
      : next;
}

/// The lines as the cashier entered them, for anything that becomes the basket again: the cart
/// after a change on another line, a held basket, the rest of a split bill or of a move, a merged
/// basket. Port of `cartInputLines` in `pos-promotion.ts`.
///
/// [applyCartPromotions] strips the starting discount (and whether the cashier changed or removed
/// it) and the cashier's step off a line an exclusive promotion holds. That is right for what is
/// shown, posted and printed, and wrong as the basket's own state: written back, the removed
/// starting discount would be priced again and the step lost once the promotion stops holding the
/// line (a quantity lowered, another hour). So every line marked as held gets those four fields
/// back from the line of [inputs] with the same id; a field that line does not have stays off.
/// Any other line, and any other field, stays as evaluated.
List<CartLine> cartInputLines(
  List<CartLine> evaluated,
  List<CartLine> inputs,
) {
  final byId = {for (final l in inputs) l.id: l};
  return [
    for (final l in evaluated)
      if (l.excludesHeaderDiscount == true && byId[l.id] != null)
        l.copyWith(
          initialDiscount: byId[l.id]!.initialDiscount,
          initialDiscountOverridden: byId[l.id]!.initialDiscountOverridden,
          discountPercent: byId[l.id]!.discountPercent,
          discountAmount: byId[l.id]!.discountAmount,
        )
      else
        l,
  ];
}

/// The cart's figures. See [summarizeCart].
final class CartSummary {
  const CartSummary({
    required this.totals,
    required this.promotionDiscount,
    required this.billBasis,
    required this.bill,
    required this.grandTotal,
    required this.allLinesExclusive,
    this.billLockedBy,
    this.billAmountCap,
    this.billCapped = false,
  });

  final CartTotals totals;

  /// What the transaction promotions take off.
  final num promotionDiscount;

  /// What a percent bill discount is taken from: lines not held by an exclusive promotion.
  final num billBasis;
  final ResolvedBillDiscount bill;
  final num grandTotal;

  /// Every line is held by an exclusive promotion: no bill discount can be given.
  final bool allLinesExclusive;

  /// The name of a transaction promotion on the sale that allows no other discount: the bill
  /// discount is closed while it is on, like a line an exclusive promotion holds. Null without
  /// one.
  final String? billLockedBy;

  /// The most a flat bill discount can be while some lines, not all, are held by an exclusive
  /// promotion: what the other lines come to (never more than what the transaction promotions
  /// leave). Null otherwise, when a flat amount is only capped at what the promotions leave.
  final num? billAmountCap;

  /// The flat amount entered was cut to [billAmountCap].
  final bool billCapped;

  /// What [resolveCartBill] reads off this summary.
  CartBillFigures get figures => (
        totals: totals,
        promotionDiscount: promotionDiscount,
        billBasis: billBasis,
        allLinesExclusive: allLinesExclusive,
        billLockedBy: billLockedBy,
        billAmountCap: billAmountCap,
      );
}

/// What [resolveCartBill] reads off a cart's figures (`CartBillFigures` in the source).
typedef CartBillFigures = ({
  CartTotals totals,
  num promotionDiscount,
  num billBasis,
  bool allLinesExclusive,
  String? billLockedBy,
  num? billAmountCap,
});

/// What a bill discount comes to on a cart: the one entered ([summarizeCart]) or a draft the
/// cashier is typing, worked out the same way. Port of `resolveCartBill` in `pos-promotion.ts`.
///
/// - Nothing while every line is held by an exclusive promotion or a transaction promotion that
///   allows no other discount is on the sale.
/// - A percent of the lines not held by an exclusive promotion (billBasis), before the
///   transaction promotions.
/// - A flat amount, with some lines held, capped at billAmountCap: it is shared only over the
///   other lines, so it cannot be more than they come to ([capped] says it was cut). Without
///   held lines it is capped at what the transaction promotions leave, as it always was.
({ResolvedBillDiscount bill, bool capped}) resolveCartBill(
  CartBillFigures figures,
  BillDiscount discount,
) {
  if (figures.allLinesExclusive || figures.billLockedBy != null) {
    return (bill: (amount: 0, percent: 0), capped: false);
  }
  final percent = discount.percent;
  if (percent != null && percent != 0) {
    return (
      bill: resolveBillDiscount(
          BillDiscount(percent: percent), figures.billBasis),
      capped: false,
    );
  }
  final cap = figures.billAmountCap;
  if (cap != null) {
    return (
      bill: resolveBillDiscount(BillDiscount(amount: discount.amount), cap),
      capped: (discount.amount ?? 0) > cap,
    );
  }
  final afterPromotions =
      max(0, figures.totals.grandTotal - figures.promotionDiscount);
  return (
    bill: resolveBillDiscount(
      BillDiscount(amount: discount.amount),
      afterPromotions,
    ),
    capped: false,
  );
}

/// The cart's figures. The cashier's bill discount ([resolveCartBill]) leaves out the lines held
/// by an exclusive promotion: a percent is taken from the other lines, before the transaction
/// promotions, and a flat amount is capped at what they come to. A transaction promotion that
/// allows no other discount, or every line held, closes it: the till then neither counts nor
/// sends one, while the cashier's entry stays on the cart and comes back once the promotion is
/// off. The server works it out the same way. Without promotions or excluded lines this is
/// exactly the old figure.
CartSummary summarizeCart(
  List<CartLine> lines,
  List<AppliedTransactionPromo> transactionPromotions,
  BillDiscount billDiscount,
  POSPreferences? preferences,
) {
  final inputs = [
    for (final l in lines) toCartMathLine(l, preferences: preferences),
  ];
  final totals = calcCartTotals(inputs);
  num billBasis = 0;
  for (var i = 0; i < lines.length; i++) {
    if (lines[i].excludesHeaderDiscount != true) {
      billBasis += calcLineTotal(inputs[i]);
    }
  }
  num promotionDiscount = 0;
  for (final p in transactionPromotions) {
    promotionDiscount += p.discountAmount;
  }
  final afterPromotions = max(0, totals.grandTotal - promotionDiscount);
  final allLinesExclusive =
      lines.isNotEmpty && lines.every((l) => l.excludesHeaderDiscount == true);
  String? billLockedBy;
  for (final p in transactionPromotions) {
    if (p.allowOtherDiscounts == false) {
      billLockedBy = p.name;
      break;
    }
  }
  final someExclusive =
      !allLinesExclusive && lines.any((l) => l.excludesHeaderDiscount == true);
  // Rounded to the cent, as the server rounds its own basis, so a cut amount is the same on both.
  final billAmountCap = someExclusive && billLockedBy == null
      ? min(roundMoney2(billBasis), afterPromotions)
      : null;
  final resolved = resolveCartBill(
    (
      totals: totals,
      promotionDiscount: promotionDiscount,
      billBasis: billBasis,
      allLinesExclusive: allLinesExclusive,
      billLockedBy: billLockedBy,
      billAmountCap: billAmountCap,
    ),
    billDiscount,
  );
  final bill = resolved.bill;
  return CartSummary(
    totals: totals,
    promotionDiscount: promotionDiscount,
    billBasis: billBasis,
    bill: bill,
    grandTotal: max(0, afterPromotions - bill.amount),
    allLinesExclusive: allLinesExclusive,
    billLockedBy: billLockedBy,
    billAmountCap: billAmountCap,
    billCapped: resolved.capped,
  );
}

/// What is left to pay before the bill discount: the cart total less the transaction promotions.
/// A flat bill discount must stay below it (`KONTRAK-POS-FLUTTER.md` §9.1).
num billDiscountCeiling(CartSummary summary) =>
    max(0, summary.totals.grandTotal - summary.promotionDiscount);

/// Whether [draft] would bring the sale to zero or below, which the server refuses
/// (`pos_discount_exceeds_total`, `pos_total_must_be_positive`). The dialog refuses it rather
/// than trimming it: a free sale is paid with Komplimen, not with a 100% discount.
///
/// A percent of 100 or more is refused outright; a smaller one when what it takes off the lines
/// no exclusive promotion holds leaves nothing of [billDiscountCeiling]; an amount when it reaches
/// the ceiling, or, with some lines held ([CartSummary.billAmountCap]), when what is left of it
/// after the cut to the cap does. With every line held by an exclusive promotion there is no
/// basis at all, and any discount is refused. While a transaction promotion that allows no other
/// discount is on, a draft takes nothing off ([resolveCartBill]), as on the web. An empty draft
/// is never refused.
bool billDiscountTooLarge(BillDiscount draft, CartSummary summary) {
  final percent = draft.percent ?? 0;
  final amount = draft.amount ?? 0;
  if (percent <= 0 && amount <= 0) return false;
  if (summary.allLinesExclusive) return true;
  final ceiling = billDiscountCeiling(summary);
  num off(BillDiscount d) => resolveCartBill(summary.figures, d).bill.amount;
  if (percent > 0) {
    if (percent >= 100) return true;
    return ceiling - off(BillDiscount(percent: percent)) <= 0;
  }
  // With some lines held a flat amount above the cap is cut to it rather than refused (the cap
  // says why); only what is left after the cut decides.
  if (summary.billAmountCap != null) {
    return ceiling - off(BillDiscount(amount: amount)) <= 0;
  }
  return amount >= ceiling;
}

/// Whether a line goes to the server with its promotion and starting-discount parts.
bool sendsDiscountParts(CartLine line) =>
    (line.promotions?.isNotEmpty ?? false) || line.initialDiscount != null;

/// One checkout line. A line without promotions and without a starting discount is sent exactly
/// as before (same keys), so an older server and the offline queue read it as they always did;
/// only its price may come from the adjustments. A line with either sends its parts: the server
/// then rebuilds the formula from the promotions and the manual part.
///
/// The numbers go last (`serial_numbers` is the DTO's last field), and only for a numbered product
/// or a numbered bundle: every other line keeps the payload an older server already reads, key for
/// key. [serials] false (the add-on is off) sends no numbers at all, not even those a basket held
/// while it was on still carries: the server refuses numbers while the add-on is off
/// (`serial_feature_off`), and the cashier could not remove them from a cart that no longer shows
/// them.
POSCheckoutItemDTO posCheckoutItem(
  CartLine line, {
  required bool taxEnabled,
  bool serials = true,
}) {
  final note = line.note;
  final head = POSCheckoutItemDTO(
    productId: line.product.id,
    unitId: line.product.unitId,
    quantity: line.qty,
    price: linePrice(line),
    note: note == null || note.isEmpty ? null : note,
    taxId: taxEnabled ? line.product.taxId : null,
    // A bundle sends its components' numbers on its own line.
    serialNumbers: serials
        ? bundleCheckoutPayload(line) ?? serialCheckoutPayload(line)
        : null,
  );
  if (!sendsDiscountParts(line)) {
    final formula = line.discountFormula;
    return formula != null && formula.isNotEmpty
        ? head.copyWith(discountFormula: formula)
        : head.copyWith(
            discountPercent: line.discountPercent,
            discountAmount: line.discountAmount,
          );
  }
  final manual =
      line.excludesHeaderDiscount == true ? '' : lineManualFormula(line);
  final promotions = [
    for (final p in line.promotions ?? const <AppliedLinePromo>[])
      POSAppliedPromotionInput(promotionId: p.promotionId, formula: p.formula),
  ];
  final initial = line.initialDiscount;
  final label = initial?.label ?? '';
  return head.copyWith(
    discountFormula: line.discountFormula,
    manualDiscountFormula: manual.isEmpty ? null : manual,
    promotions: promotions.isEmpty ? null : promotions,
    initialDiscountFormula: initial?.formula,
    initialDiscountSource: initial?.source,
    initialDiscountLabel: label.isEmpty ? null : label,
    excludesHeaderDiscount: line.excludesHeaderDiscount == true,
  );
}

/// The sale-level promotion fields: the transaction promotions and the override log, each line
/// named by its place in the posted lines. Empty parts are null, so a sale without promotions
/// posts exactly as before. An override made on a line that is not in the sale (removed since, or
/// left in the other part of a split bill) is dropped, whatever its kind: sent without its line it
/// would read as one on the whole sale. One on the whole sale goes with every part, but a starting
/// discount change without a line is dropped: it is always about one line. The log keeps
/// the most recent entries the server accepts.
({
  List<POSAppliedPromotionInput>? promotions,
  List<POSDiscountOverride>? discountOverrides,
}) posCheckoutHeader(
  List<CartLine> lines,
  List<AppliedTransactionPromo> transactionPromotions,
  List<CartDiscountOverride> overrides,
) {
  final lineNo = <String, int>{};
  for (var i = 0; i < lines.length; i++) {
    lineNo.putIfAbsent(lines[i].id, () => i + 1);
  }
  final mapped = <POSDiscountOverride>[];
  for (final o in overrides) {
    final id = o.lineId;
    final no = id == null ? null : lineNo[id];
    if (id != null && no == null) continue;
    // A starting discount is always about one line.
    if (o.kind == POSDiscountOverrideKind.initialDiscount && no == null) {
      continue;
    }
    mapped.add(
      POSDiscountOverride(
        kind: o.kind,
        lineNo: no,
        promotionId: o.promotionId,
        before: o.before,
        after: o.after,
      ),
    );
  }
  return (
    promotions: transactionPromotions.isEmpty
        ? null
        : [
            for (final p in transactionPromotions)
              // amount is what the till took off with the promotion: the server posts it (never
              // more than the formula takes off the whole sale), so the sale matches the receipt
              // the customer was given.
              POSAppliedPromotionInput(
                promotionId: p.promotionId,
                formula: p.formula,
                amount: p.discountAmount,
              ),
          ],
    discountOverrides: mapped.isEmpty
        ? null
        : mapped.sublist(max(0, mapped.length - maxDiscountOverrides)),
  );
}

/// "Gunakan" on a cancelled starting discount: the line [lineId] is priced again as if it had
/// never been changed ([priceCart] gives back its own starting discount), and every starting
/// discount entry the log holds for it goes, so the sale posts as before.
({List<CartLine> lines, List<CartDiscountOverride> overrides})
    restoreInitialDiscount(
  List<CartLine> lines,
  List<CartDiscountOverride> overrides,
  String lineId,
) =>
        (
          lines: [
            for (final l in lines)
              if (l.id == lineId)
                l.copyWith(
                  initialDiscountOverridden: null,
                  initialDiscount: null,
                )
              else
                l,
          ],
          overrides: [
            for (final o in overrides)
              if (o.kind != POSDiscountOverrideKind.initialDiscount ||
                  o.lineId != lineId)
                o,
          ],
        );

/// Changes ([formula]) or removes (null) the starting discount of one line. The source and label
/// stay, so the receipt still says where it came from; pricing again keeps the cashier's choice.
({List<CartLine> lines, CartDiscountOverride? override})
    overrideInitialDiscount(
  List<CartLine> lines,
  String lineId,
  String? formula,
) {
  final target = lines.where((l) => l.id == lineId).firstOrNull;
  if (target == null) return (lines: [...lines], override: null);
  final before = target.initialDiscount?.formula;
  final canonical = formula == null ? '' : _canonicalOrEmpty(formula);
  final after = canonical.isEmpty ? null : canonical;
  final current = target.initialDiscount;
  final replaced = after == null
      ? null
      : LineInitialDiscount(
          formula: after,
          source: current?.source ?? POSInitialDiscountSource.product,
          label: current?.label ?? '',
        );
  return (
    lines: [
      for (final l in lines)
        if (l.id == lineId)
          l.copyWith(initialDiscountOverridden: true, initialDiscount: replaced)
        else
          l,
    ],
    override: CartDiscountOverride(
      kind: POSDiscountOverrideKind.initialDiscount,
      lineId: lineId,
      before: before,
      after: after,
    ),
  );
}

/// "Lepas promo": the override entry for taking a promotion off a line or off the transaction.
CartDiscountOverride promotionOverride(
  String promotionId,
  String formula, {
  String? lineId,
}) =>
    CartDiscountOverride(
      kind: POSDiscountOverrideKind.promotion,
      lineId: lineId,
      promotionId: promotionId,
      before: formula,
    );

/// "Gunakan" on a cancelled promotion: it is no longer taken off, and every promotion entry the
/// log holds for it (on a line or on the sale) goes, so the sale posts as if it had never been
/// taken off. A hand-picked one is picked again: taking it off unpicked it, and it could only be
/// taken off while it was picked (`restorePromotionHeader` of the web).
CartPromotionHeader restorePromotionHeader(
  CartPromotionHeader header,
  String promotionId,
  List<POSPromotionRule>? rules,
) {
  final manual = (rules ?? const <POSPromotionRule>[])
      .any((r) => r.id == promotionId && r.isManual);
  return header.copyWith(
    manualPromotionIds: [
      ...header.manualPromotionIds,
      if (manual && !header.manualPromotionIds.contains(promotionId))
        promotionId,
    ],
    excludedPromotionIds: [
      for (final id in header.excludedPromotionIds)
        if (id != promotionId) id,
    ],
    discountOverrides: [
      for (final o in header.discountOverrides)
        if (o.kind != POSDiscountOverrideKind.promotion ||
            o.promotionId != promotionId)
          o,
    ],
  );
}

/// The cancelled promotions of a basket that can be used again ([releasedPromotions]).
class ReleasedPromotions {
  const ReleasedPromotions({
    this.transaction = const [],
    this.lines = const {},
  });

  /// Transaction promotions taken off, in the order they were taken off.
  final List<POSPromotionRule> transaction;

  /// By line id: the line promotions taken off that the line would hold, or that were taken off
  /// it.
  final Map<String, List<POSPromotionRule>> lines;
}

const _resultTransactionDiscount = 'TRANSACTION_DISCOUNT';

/// The promotions cancelled ("Batalkan") on this basket that can be used again
/// (`releasedPromotions` of the web). The synced rule names them, so one that no longer applies is
/// still named; an id the rules do not have (deleted, add-on off) is not offered, since it could
/// not apply again anyway. A transaction promotion is one whose result is a transaction discount.
///
/// A line promotion is offered on every line that would hold it were it not taken off ([evaluate]
/// is asked once, with every one taken off used again), and on the line it was taken off, whose
/// log entry says so even when the line no longer reaches it. [evaluate] is not asked while no
/// line promotion was taken off.
ReleasedPromotions releasedPromotions(
  List<POSPromotionRule>? rules,
  CartPromotionHeader header,
  CartPromotionResult Function(CartPromotionHeader header) evaluate,
) {
  final byId = {for (final r in rules ?? const <POSPromotionRule>[]) r.id: r};
  final excluded = [
    for (final id in header.excludedPromotionIds)
      if (byId.containsKey(id)) id,
  ];
  bool isTransaction(String id) =>
      byId[id]!.resultType == _resultTransactionDiscount;
  final transaction = [
    for (final id in excluded)
      if (isTransaction(id)) byId[id]!,
  ];
  final lineIds = {
    for (final id in excluded)
      if (!isTransaction(id)) id,
  };
  if (lineIds.isEmpty) return ReleasedPromotions(transaction: transaction);

  final unreleased = evaluate(
    lineIds.fold(
      header,
      (h, id) => restorePromotionHeader(h, id, rules),
    ),
  );
  final takenOffLine = <String, Set<String>>{};
  for (final o in header.discountOverrides) {
    final lineId = o.lineId;
    final id = o.promotionId;
    if (o.kind != POSDiscountOverrideKind.promotion ||
        lineId == null ||
        id == null ||
        !lineIds.contains(id)) {
      continue;
    }
    (takenOffLine[lineId] ??= {}).add(id);
  }
  final lines = <String, List<POSPromotionRule>>{};
  for (final line in unreleased.lines) {
    final ids = {
      for (final p in line.promotions ?? const <AppliedLinePromo>[])
        if (lineIds.contains(p.promotionId)) p.promotionId,
      ...?takenOffLine[line.id],
    };
    if (ids.isEmpty) continue;
    // In the order the cashier took them off, the same on every line.
    lines[line.id] = [
      for (final id in lineIds)
        if (ids.contains(id)) byId[id]!,
    ];
  }
  return ReleasedPromotions(transaction: transaction, lines: lines);
}

/// A split of a cart with prices or promotions; see [repricedSplit].
final class PromotionSplitPlan extends SplitPlan {
  const PromotionSplitPlan({
    required super.partLines,
    required super.remainingLines,
    required super.selectedQty,
    required super.isEmpty,
    required super.isAll,
    required super.partBase,
    required super.partDiscount,
    required super.partDiscountAmount,
    required super.partTotal,
    required super.remainingDiscount,
    required this.partTransactionPromotions,
    required this.remainingTransactionPromotions,
  });

  final List<AppliedTransactionPromo> partTransactionPromotions;
  final List<AppliedTransactionPromo> remainingTransactionPromotions;
}

/// Pecah Nota for a cart with prices or promotions: the part and the rest are each a cart of
/// their own, so [evaluate] works their promotions out again before the figures are taken. The
/// bill discount is the one the cashier entered, even when it comes to nothing on the whole cart
/// (every line held by an exclusive promotion): a percent goes to both sides as the same percent,
/// and what it comes to on the part is the part's own figure (lines an exclusive promotion holds
/// are not in its basis); a flat amount, as entered, is shared by value,
/// `min(round(amount * partBase / cartBase), floor(partBase), amount)`, the part gets what it can
/// bear of that share, and the rest keeps the amount less what the part got, even when no line left
/// can bear it. When the whole cart comes to nothing the part gets none and the rest keeps the
/// amount entered.
///
/// [lines] is the basket as entered ([cartInputLines]): a part evaluated from lines an exclusive
/// promotion had stripped would price a starting discount the cashier removed again. The part is
/// evaluated, for the sale; the rest keeps what was entered, for the till.
PromotionSplitPlan repricedSplit(
  List<CartLine> lines,
  SplitSelection selection,
  BillDiscount billDiscount,
  POSPreferences? preferences,
  CartPromotionResult Function(List<CartLine> lines) evaluate, {
  /// The numbers the cashier chose to move with the part; see [splitLines].
  SerialPicks picks = const {},
}) {
  final split = splitLines(lines, selection, picks);
  final part = evaluate(split.picked);
  final rest = evaluate(split.remaining);
  final whole = evaluate(lines);
  final chosen = normalizeSelection(lines, selection);
  num selectedQty = 0;
  num totalQty = 0;
  for (final l in lines) {
    selectedQty += chosen[l.id] ?? 0;
    totalQty += l.qty;
  }

  CartSummary summary(CartPromotionResult r, BillDiscount bill) =>
      summarizeCart(r.lines, r.transactionPromotions, bill, preferences);
  final partBase = summary(part, const BillDiscount()).grandTotal;
  final cartBase = summary(whole, const BillDiscount()).grandTotal;
  // What the cashier entered, not what it comes to on the whole cart: a cart whose every line an
  // exclusive promotion holds comes to none, and a part without those lines is owed it.
  final entered = setBillDiscount(billDiscount);
  final percent = entered.percent ?? 0;
  // A flat amount as entered, never capped: what each side comes to caps it there, and the rest
  // keeps what the part did not take.
  final amount = entered.amount ?? 0;

  var partDiscount = const BillDiscount();
  var remainingDiscount = const BillDiscount();
  num partDiscountAmount = 0;
  if (percent > 0) {
    partDiscount = BillDiscount(percent: percent);
    remainingDiscount = BillDiscount(percent: percent);
    partDiscountAmount = summary(part, partDiscount).bill.amount;
  } else if (amount > 0 && cartBase <= 0) {
    // A cart that comes to nothing has nothing to share by: the part gets none, and the rest
    // keeps all of what was entered.
    remainingDiscount = entered;
  } else if (amount > 0) {
    // Never more than the amount itself: a part can be worth more than the whole cart when a
    // transaction promotion holds only on the whole cart.
    final byValue = min(
      min((amount * partBase / cartBase).round(), max(0, partBase.floor())),
      amount,
    );
    // The part's share as the part itself can bear it.
    final share = byValue > 0
        ? summary(part, BillDiscount(amount: byValue)).bill.amount
        : 0;
    partDiscountAmount = share;
    if (share > 0) partDiscount = BillDiscount(amount: share);
    remainingDiscount = setBillDiscount(BillDiscount(amount: amount - share));
  }

  return PromotionSplitPlan(
    partLines: part.lines,
    // What stays is the till's basket, not a sale: it keeps what the cashier entered.
    remainingLines: cartInputLines(rest.lines, split.remaining),
    selectedQty: selectedQty,
    isEmpty: selectedQty == 0,
    isAll: totalQty > 0 && selectedQty == totalQty,
    partBase: partBase,
    partDiscount: partDiscount,
    partDiscountAmount: partDiscountAmount,
    partTotal: max(0, partBase - partDiscountAmount),
    remainingDiscount: remainingDiscount,
    partTransactionPromotions: part.transactionPromotions,
    remainingTransactionPromotions: rest.transactionPromotions,
  );
}
