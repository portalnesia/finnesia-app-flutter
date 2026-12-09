/*
 * Copyright (c) Portalnesia - All Rights Reserved
 * Unauthorized copying of this file, via any medium is strictly prohibited
 * Proprietary and confidential
 * Written by Putu Aditya <aditya@portalnesia.com>
 */

/// Tiered line discount as a person types and reads it, in the company's number format.
///
/// Ported from `finnesia-monorepo/packages/ui/src/molecules/discount-formula-text.ts`
/// (`plan/promo-diskon/README.md`).
///
/// The stored (canonical) form has no thousands separator and "." as the decimal point:
/// "2.5+#1500". On screen it follows the locale: "2,5+#1.500" in id-ID, "2.5+#1,500" in en-US.
/// Only these two families exist, so a separator is never ambiguous: in id-ID a "." can only
/// group thousands, and it must then be followed by groups of exactly three digits ("2.5" is an
/// error, not two and a half).
///
/// The till never asks for a typed formula (the cashier types Rp or %, T28); what it needs is
/// [formatDiscountFormulaReadable], so a customer and a cashier never see the "#" syntax (T29).
/// The parser stays because the readable writer is built on it and the shared fixture checks
/// both.
library;

import 'discount_formula.dart';

/// What [parseTypedDiscountFormula] read: canonical text, or the first reason it could not.
sealed class TypedDiscountFormulaResult {
  const TypedDiscountFormulaResult();
}

final class TypedDiscountFormulaParsed extends TypedDiscountFormulaResult {
  const TypedDiscountFormulaParsed(this.canonical);

  final String canonical;
}

final class TypedDiscountFormulaRejected extends TypedDiscountFormulaResult {
  const TypedDiscountFormulaRejected(this.code);

  final DiscountFormulaErrorCode code;
}

typedef _Separators = ({String decimal, String? group});

/// The canonical form, where no grouping is allowed.
const _Separators _canonical = (decimal: '.', group: null);

/// The two number families the company setting offers. The source asks `Intl.NumberFormat`,
/// which falls back to id-ID for a tag it cannot read; here anything that is not English is
/// id-ID, which is the same answer for every locale the app ships.
({String decimal, String group}) localeSeparators(String locale) =>
    locale.toLowerCase().startsWith('en')
        ? (decimal: '.', group: ',')
        : (decimal: ',', group: '.');

final _whitespace = RegExp(r'\s+');
final _stepBody = RegExp(r'^[0-9.,]+$');
final _leadingZeros = RegExp(r'^0+(?=\d)');
final _trailingZeros = RegExp(r'0+$');

// The number as canonical text ("1500.75"), or null when it is not written in this format.
String? _canonicalNumber(String body, _Separators seps) {
  final dec = RegExp.escape(seps.decimal);
  final group = seps.group;
  final intPattern = group == null
      ? r'\d+'
      : '(?:\\d{1,3}(?:${RegExp.escape(group)}\\d{3})+|\\d+)';
  final match = RegExp('^($intPattern)(?:$dec(\\d{1,4}))?\$').firstMatch(body);
  if (match == null) return null;
  final whole = match.group(1)!; // group 1 always takes part in a match
  final intDigits = (group == null ? whole : whole.split(group).join(''))
      .replaceFirst(_leadingZeros, '');
  final fraction = (match.group(2) ?? '').replaceFirst(_trailingZeros, '');
  return fraction.isEmpty ? intDigits : '$intDigits.$fraction';
}

TypedDiscountFormulaResult _parseWith(String text, _Separators seps) {
  final compact = text.replaceAll(_whitespace, '');
  if (compact.isEmpty) return const TypedDiscountFormulaParsed('');
  // The limit is on what reaches the server, so thousands separators do not count: a formula
  // the server would accept must not be refused here just because it was typed with grouping.
  final group = seps.group;
  final ungrouped = group == null ? compact : compact.split(group).join('');
  if (ungrouped.length > discountFormulaMaxLength) {
    return const TypedDiscountFormulaRejected(DiscountFormulaErrorCode.tooLong);
  }

  final steps = <String>[];
  for (final raw in compact.split('+')) {
    final isNominal = raw.startsWith('#');
    final body = isNominal ? raw.substring(1) : raw;
    if (body.isEmpty) {
      return const TypedDiscountFormulaRejected(
        DiscountFormulaErrorCode.emptyStep,
      );
    }
    // Digits and both separators make a step that looks like a number; anything else ("5%",
    // "-5", "##500", "2*3") is not a step at all.
    if (!_stepBody.hasMatch(body)) {
      return const TypedDiscountFormulaRejected(
        DiscountFormulaErrorCode.invalidStep,
      );
    }
    final number = _canonicalNumber(body, seps);
    if (number == null) {
      return const TypedDiscountFormulaRejected(
        DiscountFormulaErrorCode.invalidNumber,
      );
    }
    final range = _refuseRange(double.parse(number), isNominal);
    if (range != null) return TypedDiscountFormulaRejected(range);
    steps.add('${isNominal ? '#' : ''}$number');
  }
  if (steps.length > discountFormulaMaxSteps) {
    return const TypedDiscountFormulaRejected(
      DiscountFormulaErrorCode.tooManySteps,
    );
  }
  return TypedDiscountFormulaParsed(steps.join('+'));
}

DiscountFormulaErrorCode? _refuseRange(double amount, bool isNominal) {
  if (isNominal) {
    return amount > 0 ? null : DiscountFormulaErrorCode.amountOutOfRange;
  }
  return amount > 0 && amount <= 100
      ? null
      : DiscountFormulaErrorCode.percentOutOfRange;
}

/// Reads a formula typed in the locale's number format and returns its canonical text.
/// Spaces are ignored; empty text is valid and means no discount (canonical "").
TypedDiscountFormulaResult parseTypedDiscountFormula(
  String text,
  String locale,
) {
  final seps = localeSeparators(locale);
  return _parseWith(text, (decimal: seps.decimal, group: seps.group));
}

final _thousands = RegExp(r'\B(?=(\d{3})+(?!\d))');

String _groupThousands(String digits, String group) =>
    digits.replaceAllMapped(_thousands, (_) => group);

/// Each canonical step as (isNominal, number in the locale's format), or null when [canonical]
/// is not a valid canonical formula.
List<(bool, String)>? _localSteps(String canonical, String locale) {
  final parsed = _parseWith(canonical, _canonical);
  if (parsed is! TypedDiscountFormulaParsed) return null;
  if (parsed.canonical.isEmpty) return const [];
  final seps = localeSeparators(locale);
  return [
    for (final step in parsed.canonical.split('+'))
      () {
        final isNominal = step.startsWith('#');
        final parts = (isNominal ? step.substring(1) : step).split('.');
        final fraction = parts.length > 1 ? '${seps.decimal}${parts[1]}' : '';
        return (isNominal, _groupThousands(parts[0], seps.group) + fraction);
      }(),
  ];
}

/// Writes a canonical formula in the locale's number format, with thousands grouped.
/// Text that is not a valid canonical formula is returned unchanged, so a bad stored value is
/// still shown rather than hidden.
String formatDiscountFormula(String canonical, String locale) =>
    _localSteps(canonical, locale)
        ?.map((s) => '${s.$1 ? '#' : ''}${s.$2}')
        .join('+') ??
    canonical;

/// Writes a canonical formula as plain words for a customer: steps joined by " + ", a percent
/// step as "2,5%" and a rupiah step with the caller's currency prefix ("Rp 1.500"), numbers in
/// the locale's format. The "#" syntax never reaches the customer. Text that is not a valid
/// canonical formula is returned unchanged.
String formatDiscountFormulaReadable(
  String canonical,
  String locale,
  String currencyPrefix,
) =>
    _localSteps(
      canonical,
      locale,
    )?.map((s) => s.$1 ? '$currencyPrefix${s.$2}' : '${s.$2}%').join(' + ') ??
    canonical;
