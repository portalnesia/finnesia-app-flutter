/*
 * Copyright (c) Portalnesia - All Rights Reserved
 * Unauthorized copying of this file, via any medium is strictly prohibited
 * Proprietary and confidential
 * Written by Putu Aditya <aditya@portalnesia.com>
 */

/// The promotion engine, the same as the server's `shared.EvaluatePromotions` and
/// `shared.PromoScheduleMatches`.
///
/// Ported from `finnesia-monorepo/packages/shared/src/pos/promotion-engine.ts`
/// (`plan/promo-diskon/README.md`). It is pure: it reads the lines of one transaction and the
/// promotions live for it and says which promotion lands on which line and what each one takes
/// off. The cashier runs it offline and the server only re-checks the result, so every rule,
/// order and rounding here follows the Go engine; the `promotions` cases of the shared discount
/// fixture are read by all three test suites.
library;

import 'dart:math' as math;

import 'package:pn_types/src/pos_promotion.dart';

import 'discount_formula.dart';

const channelPos = 'POS';
const channelSales = 'SALES';
const conditionItemQty = 'ITEM_QTY';
const conditionTransactionAmount = 'TRANSACTION_AMOUNT';
const resultItemDiscount = 'ITEM_DISCOUNT';
const resultTransactionDiscount = 'TRANSACTION_DISCOUNT';
const _scopeAll = 'ALL';

// Float slack the server uses when it compares quantities and amounts.
const _epsilon = 1e-9;

// ---------------------------------------------------------------------------------------------
// Engine types.

/// The items a promotion's condition or result looks at. [scope] is ALL (every item except the
/// exclusions) or SELECTED (an item must match every kind that has targets). [categories]
/// already include their descendants.
final class PromoTargetSet {
  const PromoTargetSet({
    required this.scope,
    required this.products,
    required this.categories,
    required this.brands,
    required this.exProducts,
    required this.exCategories,
    required this.exBrands,
  });

  final String scope;
  final Set<String> products;
  final Set<String> categories;
  final Set<String> brands;
  final Set<String> exProducts;
  final Set<String> exCategories;
  final Set<String> exBrands;

  // Exclusions always win; ALL takes every other item; SELECTED needs the item in every kind
  // that has targets, and at least one kind filled. An add-on is reached only by its own product
  // in a SELECTED set: "every item" and a category or brand mean what is ordered, not its toppings.
  bool matches(PromoLine l) {
    if (l.isAddon && (scope == _scopeAll || !products.contains(l.productId))) {
      return false;
    }
    if (exProducts.contains(l.productId) ||
        exCategories.contains(l.categoryId) ||
        exBrands.contains(l.brandId)) {
      return false;
    }
    if (scope == _scopeAll) return true;
    var filled = false;
    for (final (set, id) in [
      (products, l.productId),
      (categories, l.categoryId),
      (brands, l.brandId),
    ]) {
      if (set.isEmpty) continue;
      filled = true;
      if (!set.contains(id)) return false;
    }
    return filled;
  }
}

/// A promotion ready for the engine.
final class PromoRule {
  const PromoRule({
    required this.id,
    required this.code,
    required this.name,
    required this.priority,
    required this.isStackable,
    required this.allowOtherDiscounts,
    required this.isManual,
    required this.conditionType,
    required this.minQty,
    required this.minAmount,
    required this.isMultiple,
    required this.resultType,
    required this.formula,
    required this.maxDiscountedQty,
    required this.condition,
    required this.result,
  });

  final String id;
  final String code;
  final String name;
  final int priority;
  final bool isStackable;
  final bool allowOtherDiscounts;

  /// A promotion the user picked by hand (condition NONE, or OTHER).
  final bool isManual;
  final String conditionType;

  /// 0 when the condition does not use it.
  final num minQty;

  /// 0 when the condition does not use it.
  final num minAmount;
  final bool isMultiple;
  final String resultType;

  /// The canonical discount formula of the promotion.
  final String formula;

  /// 0 when there is no cap.
  final num maxDiscountedQty;
  final PromoTargetSet condition;
  final PromoTargetSet result;

  PromoRule _withFormula(String formula) => PromoRule(
        id: id,
        code: code,
        name: name,
        priority: priority,
        isStackable: isStackable,
        allowOtherDiscounts: allowOtherDiscounts,
        isManual: isManual,
        conditionType: conditionType,
        minQty: minQty,
        minAmount: minAmount,
        isMultiple: isMultiple,
        resultType: resultType,
        formula: formula,
        maxDiscountedQty: maxDiscountedQty,
        condition: condition,
        result: result,
      );
}

/// One line of the transaction. [baseRatio] is how many base units one unit of the line holds
/// (0 or less reads as 1); [taxRate] is 0 for a line without tax.
final class PromoLine {
  const PromoLine({
    required this.key,
    required this.productId,
    this.categoryId = '',
    this.brandId = '',
    required this.quantity,
    required this.price,
    this.baseRatio = 1,
    this.unitFactor = 1,
    this.manualFormula = '',
    this.taxRate = 0,
    this.isAddon = false,
  });

  final String key;
  final String productId;
  final String categoryId;
  final String brandId;
  final num quantity;
  final num price;
  final num baseRatio;

  /// How many of the product's own units one unit of the line holds, what a per-unit step of
  /// [manualFormula] counts. 0 or less reads as 1.
  final num unitFactor;

  /// The discount the user typed on the line, canonical, or "".
  final String manualFormula;
  final num taxRate;

  /// An add-on of a menu. Only a promotion that names its product reaches it, as condition or as
  /// result; amounts count it like any line.
  final bool isAddon;
}

/// One promotion landed on a line or on the whole transaction.
final class PromoApplied {
  const PromoApplied({
    required this.promotionId,
    required this.name,
    required this.formula,
    required this.sequence,
    required this.discountAmount,
  });

  final String promotionId;
  final String name;
  final String formula;
  final int sequence;
  final double discountAmount;

  PromoApplied _withAmount(double amount) => PromoApplied(
        promotionId: promotionId,
        name: name,
        formula: formula,
        sequence: sequence,
        discountAmount: amount,
      );
}

/// What became of one line: its promotions and the whole formula (promotions, then manual).
final class PromoLineResult {
  const PromoLineResult({
    required this.key,
    required this.applied,
    required this.formula,
  });

  final String key;
  final List<PromoApplied> applied;
  final String formula;
}

/// The outcome for the whole transaction. [lines] are in the order of the input.
final class PromoResult {
  const PromoResult({
    required this.lines,
    required this.transaction,
    required this.transactionDiscount,
  });

  final List<PromoLineResult> lines;
  final List<PromoApplied> transaction;
  final double transactionDiscount;
}

// ---------------------------------------------------------------------------------------------
// Sync payload to engine types.

PromoTargetSet _targetSetFromSync(POSPromotionTargets t) => PromoTargetSet(
      scope: t.scope,
      products: t.products.toSet(),
      categories: t.categories.toSet(),
      brands: t.brands.toSet(),
      exProducts: t.exProducts.toSet(),
      exCategories: t.exCategories.toSet(),
      exBrands: t.exBrands.toSet(),
    );

/// A synced promotion as the engine reads it. A field the payload leaves out reads as zero.
PromoRule promoRuleFromSync(POSPromotionRule r) => PromoRule(
      id: r.id,
      code: r.code,
      name: r.name,
      priority: r.priority,
      isStackable: r.isStackable,
      allowOtherDiscounts: r.allowOtherDiscounts,
      isManual: r.isManual,
      conditionType: r.conditionType,
      minQty: r.minQty,
      minAmount: r.minAmount,
      isMultiple: r.isMultiple,
      resultType: r.resultType,
      formula: r.formula,
      maxDiscountedQty: r.maxDiscountedQty,
      condition: _targetSetFromSync(r.condition),
      result: _targetSetFromSync(r.result),
    );

// ---------------------------------------------------------------------------------------------
// Evaluation.

// A line while the engine works through the rules: the promotion steps it holds so far, in the
// order they landed.
final class _LineState {
  _LineState(this.line, this.inputIndex) {
    final ratio = line.baseRatio > 0 ? line.baseRatio : 1;
    if (line.quantity > 0) {
      baseUnits = (line.quantity * ratio).toDouble();
      basePrice = (line.price / ratio).toDouble();
    }
  }

  final PromoLine line;
  final int inputIndex;
  final formulas = <String>[];
  final applied = <PromoApplied>[];

  // Holds a promotion that does not combine with others.
  var holdsSolo = false;
  var baseUnits = 0.0;
  var basePrice = 0.0;
}

// How many base units of one line a capped result covers.
typedef _UnitPick = ({_LineState st, double units});

String? _tryCompose(List<String> promoFormulas, String manual) {
  try {
    return composeDiscountFormula(promoFormulas, manual);
  } on DiscountFormulaException {
    return null;
  }
}

DiscountFormula _mustParse(String text) =>
    switch (parsePromotionFormula(text)) {
      DiscountFormulaParsed(:final formula) => formula,
      DiscountFormulaRejected() => DiscountFormula.empty,
    };

/// Applies [rules] to [lines]. [taxInclusive] says the line totals already hold their tax.
///
/// One greedy pass over the rules in a fixed order: each rule checks its condition against the
/// transaction as the rules before it left it, then lands its result.
PromoResult evaluatePromotions(
  List<PromoLine> lines,
  List<PromoRule> rules, {
  required bool taxInclusive,
}) {
  final states = [
    for (var i = 0; i < lines.length; i++) _LineState(lines[i], i)
  ];
  final e = _PromoEval(states, taxInclusive: taxInclusive);
  for (final r in _orderPromoRules(rules)) {
    e.apply(r);
  }

  final resultLines = [
    for (final st in states)
      () {
        // Only the manual part can be broken here, since every promotion step was checked as
        // it landed; the caller refuses a broken manual formula itself.
        final formula = _tryCompose(st.formulas, st.line.manualFormula) ??
            st.line.manualFormula;
        final amounts = linePromotionAmounts(
          st.line.quantity * st.line.price,
          st.formulas,
        );
        return PromoLineResult(
          key: st.line.key,
          applied: [
            for (var j = 0; j < st.applied.length; j++)
              st.applied[j]._withAmount(j < amounts.length ? amounts[j] : 0),
          ],
          formula: formula,
        );
      }(),
  ];
  var transactionDiscount = 0.0;
  for (final a in e.transaction) {
    transactionDiscount += a.discountAmount;
  }
  return PromoResult(
    lines: resultLines,
    transaction: e.transaction,
    transactionDiscount: roundMoney2(transactionDiscount),
  );
}

bool _isManualCondition(String t) =>
    t != conditionItemQty && t != conditionTransactionAmount;

int _conditionRank(PromoRule r) => switch (r.conditionType) {
      conditionItemQty => 0,
      conditionTransactionAmount => 1,
      _ => 2,
    };

// The order promotions are tried in: higher priority first, then quantity conditions, then
// amount conditions with the largest minimum first, then the ones a person picked by hand, then
// code. A rule that cannot land at all (a hand-picked kind nobody picked, a formula that does
// not parse) is dropped here.
List<PromoRule> _orderPromoRules(List<PromoRule> rules) {
  final out = <PromoRule>[];
  for (final r in rules) {
    if (_isManualCondition(r.conditionType) && !r.isManual) continue;
    final parsed = parsePromotionFormula(r.formula);
    if (parsed is! DiscountFormulaParsed || parsed.formula.steps.isEmpty) {
      continue;
    }
    out.add(r._withFormula(serverCanonicalDiscountFormula(parsed.formula)));
  }
  int compare(PromoRule a, PromoRule b) {
    if (a.priority != b.priority) return b.priority.compareTo(a.priority);
    final ra = _conditionRank(a);
    final rb = _conditionRank(b);
    if (ra != rb) return ra.compareTo(rb);
    if (ra == 1 && a.minAmount != b.minAmount) {
      return b.minAmount.compareTo(a.minAmount);
    }
    return a.code.compareTo(b.code);
  }

  // `List.sort` is not stable, and the order of rules with the same key decides which lands
  // first; Go uses sort.SliceStable. Breaking ties on the input index makes it stable.
  final indexed = [for (var i = 0; i < out.length; i++) (i, out[i])]
    ..sort((a, b) {
      final c = compare(a.$2, b.$2);
      return c != 0 ? c : a.$1.compareTo(b.$1);
    });
  return [for (final (_, r) in indexed) r];
}

// Every fixed step multiplied by n, kept to the four decimals a formula holds.
DiscountFormula _scaleNominalSteps(DiscountFormula f, num n) =>
    DiscountFormula([
      for (final s in f.steps)
        s.isNominal
            ? DiscountStep(
                amount: roundHalfAwayFromZero(s.amount * n * 10000) / 10000,
                isNominal: true,
              )
            : s,
    ]);

final class _PromoEval {
  _PromoEval(this.states, {required this.taxInclusive});

  final List<_LineState> states;
  final bool taxInclusive;
  final transaction = <PromoApplied>[];

  // Set once a transaction promotion that does not combine has landed.
  var _transactionSolo = false;

  // What the line shows on the receipt right now: its promotions and manual part taken off, tax
  // included.
  double _lineTotal(_LineState st) {
    final gross = (st.line.quantity * st.line.price).toDouble();
    if (gross <= 0) return 0;
    var net = gross;
    final composed = _tryCompose(st.formulas, st.line.manualFormula);
    if (composed != null) {
      final parsed = parseDiscountFormula(composed);
      if (parsed is DiscountFormulaParsed) {
        final factor = st.line.unitFactor > 0 ? st.line.unitFactor : 1;
        net = applyDiscountFormula(
          parsed.formula,
          gross,
          st.line.quantity * factor,
        ).net;
      }
    }
    if (!taxInclusive && st.line.taxRate > 0) net *= 1 + st.line.taxRate / 100;
    return net;
  }

  // The receipt total before the discount on the whole document. Transaction promotions are
  // part of that discount, so an amount condition is measured here, before any of them.
  double _linesTotal() {
    var total = 0.0;
    for (final st in states) {
      total += _lineTotal(st);
    }
    return total;
  }

  // What the next transaction promotion works on: the receipt total of the lines that do not hold
  // a promotion that combines with no other (a transaction promotion does not reach those), as the
  // lines stand when it is tried, after the transaction promotions already landed, so they apply
  // one after another. With every line held it is 0 and the promotion does not land.
  double _transactionBasis() {
    var total = 0.0;
    for (final st in states) {
      if (!st.holdsSolo) total += _lineTotal(st);
    }
    for (final a in transaction) {
      total -= a.discountAmount;
    }
    return total;
  }

  void apply(PromoRule r) {
    final isItem = r.resultType == resultItemDiscount;
    if (!isItem && r.resultType != resultTransactionDiscount) return;
    if (!isItem &&
        (_transactionSolo || (!r.isStackable && transaction.isNotEmpty))) {
      return;
    }

    var targets = <_LineState>[];
    if (isItem) {
      targets = _resultLines(r);
      if (targets.isEmpty) return;
    }

    final hit = _conditionMultiple(r, targets);
    if (hit == null) return;

    if (!isItem) {
      _landTransaction(r, hit.k);
      return;
    }
    _landItems(r, hit.k, targets, hit.picks);
  }

  // The lines this rule may land on: they match the result items, and neither the rule nor a
  // promotion the line already holds forbids combining. A line the rule would push past what a
  // formula can carry is left out, so the rule's units go to the next line instead.
  List<_LineState> _resultLines(PromoRule r) => [
        for (final st in states)
          if (st.baseUnits > 0 &&
              st.line.price > 0 &&
              r.result.matches(st.line) &&
              !st.holdsSolo &&
              (r.isStackable || st.applied.isEmpty) &&
              // The step count and length do not depend on the amount, so the rule's own formula
              // stands in for whatever step it ends up placing here.
              _tryCompose([...st.formulas, r.formula], st.line.manualFormula) !=
                  null)
            st,
      ];

  // Whether the condition holds and how many times (k), together with the units a capped result
  // would cover for that k. Units that receive a capped result do not count toward the
  // condition of the same rule: a free third coffee does not help buy the two that earn it.
  ({int k, List<_UnitPick>? picks})? _conditionMultiple(
    PromoRule r,
    List<_LineState> targets,
  ) {
    final ct = r.conditionType;
    if (ct != conditionItemQty && ct != conditionTransactionAmount) {
      // A condition a person vouched for when picking the promotion.
      return (k: 1, picks: _pickUnits(r, targets, 1));
    }

    var measure = 0.0;
    final num threshold;
    if (ct == conditionItemQty) {
      threshold = r.minQty;
      for (final st in states) {
        if (st.baseUnits > 0 && r.condition.matches(st.line)) {
          measure += st.baseUnits;
        }
      }
    } else {
      threshold = r.minAmount;
      measure = _linesTotal();
    }
    if (threshold <= 0 || measure < threshold) return null;

    final kMax = r.isMultiple ? (measure / threshold + _epsilon).floor() : 1;
    final capped = r.resultType == resultItemDiscount && r.maxDiscountedQty > 0;
    for (var k = kMax; k >= 1; k--) {
      final picks = _pickUnits(r, targets, k);
      var portion = 0.0;
      if (capped && picks != null) {
        for (final p in picks) {
          if (ct == conditionItemQty) {
            if (r.condition.matches(p.st.line)) portion += p.units;
          } else {
            portion += _lineTotal(p.st) * p.units / p.st.baseUnits;
          }
        }
      }
      if (measure - portion >= k * threshold - _epsilon) {
        return (k: k, picks: picks);
      }
    }
    return null;
  }

  // The units a result covers. Without a cap every target line is covered whole; with one, the
  // cheapest base units go first and ties keep the line order.
  List<_UnitPick>? _pickUnits(PromoRule r, List<_LineState> targets, int k) {
    if (targets.isEmpty) return null;
    if (r.maxDiscountedQty <= 0) {
      return [for (final st in targets) (st: st, units: st.baseUnits)];
    }
    // Ties are broken on the input index, so the unstable `List.sort` gives one answer.
    final sorted = [...targets]..sort((a, b) {
        final c = a.basePrice.compareTo(b.basePrice);
        return c != 0 ? c : a.inputIndex.compareTo(b.inputIndex);
      });
    var remaining = (r.maxDiscountedQty * k).toDouble();
    final picks = <_UnitPick>[];
    for (final st in sorted) {
      if (remaining <= _epsilon) break;
      final units = math.min(remaining, st.baseUnits);
      picks.add((st: st, units: units));
      remaining -= units;
    }
    return picks;
  }

  void _landItems(
    PromoRule r,
    int k,
    List<_LineState> targets,
    List<_UnitPick>? given,
  ) {
    final picks = given ?? _pickUnits(r, targets, k) ?? const [];
    final f = _mustParse(r.formula);
    for (final p in picks) {
      final st = p.st;
      final step = _stepFor(st, f, p.units);
      if (step == null || step.isEmpty) continue;
      if (_tryCompose([...st.formulas, step], st.line.manualFormula) == null) {
        continue;
      }
      st.formulas.add(step);
      st.applied.add(
        PromoApplied(
          promotionId: r.id,
          name: r.name,
          formula: step,
          sequence: st.formulas.length,
          discountAmount: 0,
        ),
      );
      if (!r.isStackable) st.holdsSolo = true;
    }
  }

  // The step a promotion places on a line for [units] of it; null when it takes nothing off.
  String? _stepFor(_LineState st, DiscountFormula f, double units) {
    // The line as the promotions before this one left it.
    var running = (st.line.quantity * st.line.price).toDouble();
    if (st.formulas.isNotEmpty) {
      final before = parseDiscountFormula(st.formulas.join('+'));
      if (before is DiscountFormulaParsed) {
        running = applyDiscountFormula(before.formula, running, 0).net;
      }
    }
    if (units >= st.baseUnits - _epsilon) {
      // A line the promotions before it already made free has nothing left to take off: the
      // promotion skips it rather than sit on it at zero (and is not on the sale at all when
      // every line it would cover is skipped).
      if (running <= 0) return null;
      // The whole line: nominal steps are per base unit, and "#" on a line is the line total.
      return serverCanonicalDiscountFormula(
          _scaleNominalSteps(f, st.baseUnits));
    }
    // Part of the line: what the promotion takes off that share of the line, as it stands after
    // the promotions before it, becomes one fixed step.
    final share = running * units / st.baseUnits;
    final off = roundMoney2(
      applyDiscountFormula(_scaleNominalSteps(f, units), share, 0).discount,
    );
    if (off <= 0) return null;
    return '#${formatDiscountNumber(off)}';
  }

  void _landTransaction(PromoRule r, int k) {
    final f = _mustParse(r.formula);
    var formula = r.formula;
    if (r.isMultiple &&
        k > 1 &&
        f.steps.length == 1 &&
        f.steps.first.isNominal) {
      formula = serverCanonicalDiscountFormula(_scaleNominalSteps(f, k));
    }
    final amounts = transactionPromotionAmounts(_transactionBasis(), [formula]);
    final amount = amounts.isEmpty ? 0.0 : amounts.first;
    if (amount <= 0) return;
    transaction.add(
      PromoApplied(
        promotionId: r.id,
        name: r.name,
        formula: formula,
        sequence: transaction.length + 1,
        discountAmount: amount,
      ),
    );
    if (!r.isStackable) _transactionSolo = true;
  }
}

// ---------------------------------------------------------------------------------------------
// Schedule.

/// When and where a promotion applies. [startAt] and [endAt] are YYYY-MM-DD, "" for no limit;
/// [timeFrom] and [timeTo] are "" or HH:MM[:SS]; empty [branchIds] and [outletIds] mean
/// everywhere. [salesChannelIds] are the sales channels (Saluran Penjualan) the promotion is
/// limited to, empty for every channel; they are not [channelPos]/[channelSales], which say
/// whether the cashier or the back office may use it.
final class PromoSchedule {
  const PromoSchedule({
    required this.startAt,
    required this.endAt,
    required this.daysOfWeek,
    required this.monthDayRanges,
    required this.timeFrom,
    required this.timeTo,
    required this.channelPos,
    required this.channelSales,
    required this.branchIds,
    required this.outletIds,
    required this.salesChannelIds,
  });

  final String startAt;
  final String endAt;
  final List<int> daysOfWeek;
  final List<({int from, int to})> monthDayRanges;
  final String timeFrom;
  final String timeTo;
  final bool channelPos;
  final bool channelSales;
  final List<String> branchIds;
  final List<String> outletIds;
  final List<String> salesChannelIds;
}

/// A synced schedule as [promoScheduleMatches] reads it: null dates and hours are no limit, and
/// an absent channel list (a server that does not send it) is every channel.
PromoSchedule promoScheduleFromSync(POSPromotionSchedule s) => PromoSchedule(
      startAt: s.startAt ?? '',
      endAt: s.endAt ?? '',
      daysOfWeek: List.unmodifiable(s.daysOfWeek),
      monthDayRanges: [
        for (final r in s.monthDayRanges) (from: r.from, to: r.to)
      ],
      timeFrom: s.timeFrom ?? '',
      timeTo: s.timeTo ?? '',
      channelPos: s.channelPos,
      channelSales: s.channelSales,
      branchIds: List.unmodifiable(s.branchIds),
      outletIds: List.unmodifiable(s.outletIds),
      salesChannelIds: List.unmodifiable(s.salesChannelIds),
    );

bool _isLeapYear(int year) =>
    year % 4 == 0 && (year % 100 != 0 || year % 400 == 0);

int _daysInMonth(int year, int month) {
  if (month == 2) return _isLeapYear(year) ? 29 : 28;
  return const [4, 6, 9, 11].contains(month) ? 30 : 31;
}

final _dateOnly = RegExp(r'^(\d{4})-(\d{2})-(\d{2})$');

// A YYYY-MM-DD that names a real day, read as strictly as the server's
// time.Parse(time.DateOnly).
({int year, int month, int day})? _parseDateOnly(String text) {
  final m = _dateOnly.firstMatch(text);
  if (m == null) return null;
  final year = int.parse(m.group(1)!);
  final month = int.parse(m.group(2)!);
  final day = int.parse(m.group(3)!);
  if (month < 1 || month > 12 || day < 1 || day > _daysInMonth(year, month)) {
    return null;
  }
  return (year: year, month: month, day: day);
}

// The YYYY-MM-DD of a stored date, which may arrive with a time attached.
String _promoDatePart(String text) {
  final s = text.trim();
  return s.length > 10 ? s.substring(0, 10) : s;
}

final _clock = RegExp(r'^(\d{1,2}):(\d{2})(?::(\d{2})(?:[.,]\d+)?)?$');

// HH:MM or HH:MM:SS as HH:MM:SS so times compare as text; "" when blank or unreadable. The hour
// may be one digit and seconds may carry a fraction, as the server's time.Parse allows.
String _promoClock(String text) {
  final s = text.trim();
  if (s.isEmpty) return '';
  final m = _clock.firstMatch(s);
  if (m == null) return '';
  final hour = int.parse(m.group(1)!);
  final minute = int.parse(m.group(2)!);
  final second = m.group(3) == null ? 0 : int.parse(m.group(3)!);
  if (hour > 23 || minute > 59 || second > 59) return '';
  String two(int n) => '$n'.padLeft(2, '0');
  return '${two(hour)}:${two(minute)}:${two(second)}';
}

/// Whether a promotion with schedule [s] applies on [date] (YYYY-MM-DD) at [clock] ("" for a
/// back-office document, which has no hour) in [channel] (POS or SALES) at the given branch and
/// outlet, for a transaction sold on [salesChannelId].
///
/// Every limit that is set has to hold. A promotion with hours only applies at the cashier, so a
/// document without a clock never matches it; hours with from after to run past midnight, and
/// both ends are included. A day range that runs past the end of the month stops at the month's
/// last day.
///
/// The caller resolves [salesChannelId] before asking: a transaction that names no channel, and
/// every transaction while the customer pricing add-on is off, is the company's Langsung. The
/// engine only compares ids, so "" never matches a promotion limited to channels.
bool promoScheduleMatches(
  PromoSchedule s, {
  required String date,
  required String clock,
  required String channel,
  required String branchId,
  required String outletId,
  required String salesChannelId,
}) {
  final open = switch (channel) {
    channelPos => s.channelPos,
    channelSales => s.channelSales,
    _ => false,
  };
  if (!open) return false;
  final day = _parseDateOnly(date);
  if (day == null) return false;
  if (!_dayMatches(s, date, day)) return false;
  if (!_hourMatches(s, clock, channel)) return false;
  if (s.branchIds.isNotEmpty && !s.branchIds.contains(branchId)) return false;
  if (s.outletIds.isNotEmpty &&
      (outletId.isEmpty || !s.outletIds.contains(outletId))) {
    return false;
  }
  if (s.salesChannelIds.isNotEmpty &&
      (salesChannelId.isEmpty || !s.salesChannelIds.contains(salesChannelId))) {
    return false;
  }
  return true;
}

bool _dayMatches(
  PromoSchedule s,
  String date,
  ({int year, int month, int day}) day,
) {
  final start = _promoDatePart(s.startAt);
  if (start.isNotEmpty && date.compareTo(start) < 0) return false;
  final end = _promoDatePart(s.endAt);
  if (end.isNotEmpty && date.compareTo(end) > 0) return false;
  // ISO weekday, Monday 1 to Sunday 7: what DateTime.weekday already is.
  final weekday = DateTime.utc(day.year, day.month, day.day).weekday;
  if (s.daysOfWeek.isNotEmpty && !s.daysOfWeek.contains(weekday)) return false;
  if (s.monthDayRanges.isEmpty) return true;
  final lastDay = _daysInMonth(day.year, day.month);
  return s.monthDayRanges.any(
    (r) => day.day >= r.from && day.day <= (r.to < lastDay ? r.to : lastDay),
  );
}

bool _hourMatches(PromoSchedule s, String clock, String channel) {
  final from = _promoClock(s.timeFrom);
  final to = _promoClock(s.timeTo);
  if (from.isEmpty && to.isEmpty) return true;
  final now = _promoClock(clock);
  if (now.isEmpty || channel != channelPos) return false;
  if (from.isNotEmpty && to.isNotEmpty && from.compareTo(to) > 0) {
    return !(now.compareTo(from) < 0 && now.compareTo(to) > 0);
  }
  if (from.isNotEmpty && now.compareTo(from) < 0) return false;
  if (to.isNotEmpty && now.compareTo(to) > 0) return false;
  return true;
}
