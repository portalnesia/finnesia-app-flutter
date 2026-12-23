/*
 * Copyright (c) Portalnesia - All Rights Reserved
 * Unauthorized copying of this file, via any medium is strictly prohibited
 * Proprietary and confidential
 * Written by Putu Aditya <aditya@portalnesia.com>
 */

/// Tiered line discount, mirroring the server's `shared.ParseDiscountFormula`.
///
/// Ported from `finnesia-monorepo/packages/shared/src/pos/discount-formula.ts`
/// (`plan/promo-diskon/README.md`).
///
/// A formula is a chain of steps joined by "+", where "+" means "then", not "add": "2+3+5" takes
/// 2%, then 3% of what is left, then 5% of that. A step is a percent (a bare number in (0, 100])
/// or a rupiah cut off the line total ("#" followed by a number above 0) or off every unit ("@"
/// followed by a number above 0). Steps apply left to right with no rounding, and a rupiah step
/// never takes the line below zero.
///
/// This module only reads the canonical form that the server, the database and the API carry:
/// no thousands separator, "." as the decimal point, at most four decimals.
library;

import 'dart:math';

import 'js_compat.dart';

/// Why a formula was refused. [wire] is the code the server and the web app use.
enum DiscountFormulaErrorCode {
  tooLong('too_long'),
  emptyStep('empty_step'),
  invalidStep('invalid_step'),
  invalidNumber('invalid_number'),
  percentOutOfRange('percent_out_of_range'),
  amountOutOfRange('amount_out_of_range'),
  tooManySteps('too_many_steps');

  const DiscountFormulaErrorCode(this.wire);

  final String wire;
}

/// Characters, spaces not counted. The server's column holds 120 so the stored text always fits.
const discountFormulaMaxLength = 100;
const discountFormulaMaxSteps = 10;

/// One step: rupiah off the line total ("#500") when [isNominal], rupiah off every unit ("@500")
/// when [isPerUnit], a percent otherwise. The two flags are never both set.
final class DiscountStep {
  const DiscountStep({
    required this.amount,
    required this.isNominal,
    this.isPerUnit = false,
  });

  final double amount;
  final bool isNominal;
  final bool isPerUnit;

  /// What the step starts with in a formula: "#", "@" or nothing for a percent.
  String get prefix => isNominal
      ? '#'
      : isPerUnit
          ? '@'
          : '';

  @override
  bool operator ==(Object other) =>
      other is DiscountStep &&
      other.amount == amount &&
      other.isNominal == isNominal &&
      other.isPerUnit == isPerUnit;

  @override
  int get hashCode => Object.hash(amount, isNominal, isPerUnit);

  @override
  String toString() => '$prefix$amount';
}

final class DiscountFormula {
  const DiscountFormula(this.steps);

  static const empty = DiscountFormula([]);

  final List<DiscountStep> steps;
}

/// What [parseDiscountFormula] read: a formula, or the first reason it could not.
sealed class DiscountFormulaParseResult {
  const DiscountFormulaParseResult();
}

final class DiscountFormulaParsed extends DiscountFormulaParseResult {
  const DiscountFormulaParsed(this.formula);

  final DiscountFormula formula;
}

final class DiscountFormulaRejected extends DiscountFormulaParseResult {
  const DiscountFormulaRejected(this.code);

  final DiscountFormulaErrorCode code;
}

// Digits, an optional point and one to four decimals. Commas are accepted by the step shape
// check below only so that "2,5" reports a bad number rather than a bad step.
final _canonicalNumber = RegExp(r'^\d+(\.\d{1,4})?$');
final _stepBody = RegExp(r'^[0-9.,]+$');
final _whitespace = RegExp(r'\s+');

/// Reads a canonical formula. Empty or blank text is valid and means no discount.
DiscountFormulaParseResult parseDiscountFormula(String text) {
  final compact = text.replaceAll(_whitespace, '');
  if (compact.isEmpty)
    return const DiscountFormulaParsed(DiscountFormula.empty);
  if (compact.length > discountFormulaMaxLength) {
    return const DiscountFormulaRejected(DiscountFormulaErrorCode.tooLong);
  }

  final steps = <DiscountStep>[];
  for (final raw in compact.split('+')) {
    final isNominal = raw.startsWith('#');
    final isPerUnit = raw.startsWith('@');
    final isRupiah = isNominal || isPerUnit;
    final body = isRupiah ? raw.substring(1) : raw;
    final refused = _refuseStep(body, isRupiah);
    if (refused != null) return DiscountFormulaRejected(refused);
    steps.add(
      DiscountStep(
        amount: double.parse(body),
        isNominal: isNominal,
        isPerUnit: isPerUnit,
      ),
    );
  }
  if (steps.length > discountFormulaMaxSteps) {
    return const DiscountFormulaRejected(DiscountFormulaErrorCode.tooManySteps);
  }
  return DiscountFormulaParsed(DiscountFormula(steps));
}

DiscountFormulaErrorCode? _refuseStep(String body, bool isRupiah) {
  if (body.isEmpty) return DiscountFormulaErrorCode.emptyStep;
  if (!_stepBody.hasMatch(body)) return DiscountFormulaErrorCode.invalidStep;
  if (!_canonicalNumber.hasMatch(body)) {
    return DiscountFormulaErrorCode.invalidNumber;
  }
  final amount = double.parse(body);
  if (isRupiah) {
    return amount > 0 ? null : DiscountFormulaErrorCode.amountOutOfRange;
  }
  return amount > 0 && amount <= 100
      ? null
      : DiscountFormulaErrorCode.percentOutOfRange;
}

/// [parseDiscountFormula] for a promotion, which already takes "#" per unit it covers and so has
/// no step off every unit: "@500" is refused there, as the server refuses it.
DiscountFormulaParseResult parsePromotionFormula(String text) {
  final parsed = parseDiscountFormula(text);
  if (parsed is DiscountFormulaParsed &&
      parsed.formula.steps.any((s) => s.isPerUnit)) {
    return const DiscountFormulaRejected(DiscountFormulaErrorCode.invalidStep);
  }
  return parsed;
}

/// Applies the steps to the line's gross (quantity x price). No rounding. [units] is what a "@"
/// step counts: the quantity in the product's own unit.
({double net, double discount}) applyDiscountFormula(
  DiscountFormula formula,
  num gross,
  num units,
) {
  var net = gross.toDouble();
  for (final step in formula.steps) {
    if (step.isNominal) {
      net = max(0, net - step.amount);
    } else if (step.isPerUnit) {
      net = max(0, net - step.amount * units);
    } else {
      net = net * (1 - step.amount / 100);
    }
  }
  return (net: net, discount: gross - net);
}

/// The formula an old line means. Old lines carry a percent and an amount; a percent above zero
/// wins over the amount, exactly as the server resolves them, so "10" and not "10+#5000".
String legacyDiscountFormula(num percent, num amount) {
  if (percent > 0) return _canonicalNumberText(percent.toDouble());
  if (amount > 0) return '#${_canonicalNumberText(amount.toDouble())}';
  return '';
}

/// The discount taken off one line. A formula, when present, replaces the old percent and
/// amount. A formula that cannot be read takes nothing off instead of falling back to the old
/// fields: callers validate before saving, and the server treats it the same way.
///
/// Without a formula this is the old rule, unchanged: a percent above zero wins, otherwise the
/// amount as entered (not capped; callers clamp the net at zero).
///
/// [units] is what a "@" step counts: the quantity in the product's own unit.
double lineDiscount({
  required num gross,
  required num units,
  String? discountFormula,
  num? discountPercent,
  num? discountAmount,
}) {
  if (discountFormula != null && discountFormula.trim().isNotEmpty) {
    return switch (parseDiscountFormula(discountFormula)) {
      DiscountFormulaParsed(:final formula) => applyDiscountFormula(
          formula,
          gross,
          units,
        ).discount,
      DiscountFormulaRejected() => 0,
    };
  }
  final percent = discountPercent ?? 0;
  return percent > 0
      ? gross * (percent / 100)
      : (discountAmount ?? 0).toDouble();
}

// ---------------------------------------------------------------------------------------------
// Composing a line formula and what each promotion takes off. These mirror the server's
// NormalizeDiscountFormula, ComposeDiscountFormula, LinePromotionAmounts and
// TransactionPromotionAmounts, so the cashier computes offline what the server will store.

/// The refusal [normalizeDiscountFormula] and [composeDiscountFormula] throw; [code] is the
/// parser's.
final class DiscountFormulaException implements Exception {
  const DiscountFormulaException(this.code);

  final DiscountFormulaErrorCode code;

  @override
  String toString() => 'invalid discount formula: ${code.wire}';
}

/// A number written the way the server writes a step: the shortest digits that read back to the
/// value, in plain notation even past 1e21 where Dart and JavaScript switch to an exponent.
String formatDiscountNumber(double value) {
  final text = jsNumber(value);
  final exp = text.indexOf('e');
  if (exp < 0) return text;
  final negative = text.startsWith('-');
  final mantissa = text.substring(negative ? 1 : 0, exp);
  final power = int.parse(text.substring(exp + 1));
  final point = mantissa.indexOf('.');
  final digits = point < 0
      ? mantissa
      : mantissa.substring(0, point) + mantissa.substring(point + 1);
  // Where the decimal point lands, counted from the first digit.
  final at = (point < 0 ? mantissa.length : point) + power;
  final String out;
  if (at <= 0) {
    out = '0.${'0' * -at}$digits';
  } else if (at >= digits.length) {
    out = digits + '0' * (at - digits.length);
  } else {
    out = '${digits.substring(0, at)}.${digits.substring(at)}';
  }
  return (negative ? '-' : '') + out;
}

/// The canonical text exactly as the server prints it. [canonicalDiscountFormula] rounds to four
/// decimals instead, which reads the same for every value below 1e21 that a formula can hold.
String serverCanonicalDiscountFormula(DiscountFormula formula) => formula.steps
    .map((s) => '${s.prefix}${formatDiscountNumber(s.amount)}')
    .join('+');

/// Validates a formula and returns its canonical text; "" when it is empty or blank. Throws a
/// [DiscountFormulaException] carrying the same code the server would refuse it with.
String normalizeDiscountFormula(String text) =>
    switch (parseDiscountFormula(text)) {
      DiscountFormulaParsed(:final formula) => serverCanonicalDiscountFormula(
          formula,
        ),
      DiscountFormulaRejected(:final code) => throw DiscountFormulaException(
          code,
        ),
    };

/// Rounds half away from zero, as the server's `math.Round` does. Dart's `roundToDouble` already
/// does exactly that (unlike JavaScript's `Math.round`, which rounds -0.5 up), and returns NaN
/// for NaN instead of throwing like `round()`.
double roundHalfAwayFromZero(num value) => value.toDouble().roundToDouble();

/// Money kept to cents, half away from zero.
double roundMoney2(num value) => roundHalfAwayFromZero(value * 100) / 100;

/// Joins the promotion formulas of a line and then the manual one into one canonical formula.
/// Throws a [DiscountFormulaException] when the chain is more than 100 characters or 10 steps,
/// which is what a line can carry, or when a piece cannot be read. "" is a line with no discount.
String composeDiscountFormula(List<String> promoFormulas, String manual) =>
    normalizeDiscountFormula(
      [
        for (final piece in [...promoFormulas, manual])
          if (piece.trim().isNotEmpty) piece.trim(),
      ].join('+'),
    );

/// What each promotion of a line takes off, in order, starting from gross (quantity x price): the
/// second promotion works on what the first left. Nothing is rounded, the same as the line
/// formula itself; a formula that cannot be read, or that takes an amount off every unit, takes
/// nothing off.
List<double> linePromotionAmounts(num gross, List<String> promoFormulas) {
  var running = gross.toDouble();
  return [
    for (final text in promoFormulas)
      switch (parsePromotionFormula(text)) {
        DiscountFormulaParsed(:final formula) => () {
            final applied = applyDiscountFormula(formula, running, 0);
            running = applied.net;
            return applied.discount;
          }(),
        DiscountFormulaRejected() => 0.0,
      },
  ];
}

/// What each transaction promotion takes off, in order, starting from basis (the subtotal plus
/// tax before any discount on the whole document). Each amount is rounded to cents and the next
/// promotion starts from what is left after it.
List<double> transactionPromotionAmounts(num basis, List<String> formulas) {
  var running = basis.toDouble();
  return [
    for (final text in formulas)
      switch (parsePromotionFormula(text)) {
        DiscountFormulaParsed(:final formula) => () {
            final amount = roundMoney2(
              applyDiscountFormula(formula, running, 0).discount,
            );
            running -= amount;
            return amount;
          }(),
        DiscountFormulaRejected() => 0.0,
      },
  ];
}

// Four decimals is the most the canonical form carries, so rounding there only removes float
// noise; the trailing zeros and a bare point go, as in "1500.0000" -> "1500".
final _trailingZeros = RegExp(r'\.?0+$');

String _canonicalNumberText(double value) =>
    value.toStringAsFixed(4).replaceFirst(_trailingZeros, '');

/// Writes the canonical text: "2.5+#1500". No steps gives "".
String canonicalDiscountFormula(DiscountFormula formula) => formula.steps
    .map((s) => '${s.prefix}${_canonicalNumberText(s.amount)}')
    .join('+');
