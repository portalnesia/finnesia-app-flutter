/*
 * Copyright (c) Portalnesia - All Rights Reserved
 * Unauthorized copying of this file, via any medium is strictly prohibited
 * Proprietary and confidential
 * Written by Putu Aditya <aditya@portalnesia.com>
 */

import 'package:flutter/services.dart';
import 'package:flutter/widgets.dart';
import 'package:intl/intl.dart';
import 'package:pn_pos/src/format.dart' show posNumberLocale;

/// Every discount field reads typed text the way the web's `CurrencyInput` does
/// (`formatTypedNumber` in `packages/ui/src/molecules/number-format.ts`), in the till's own
/// number locale ([posNumberLocale], id-ID): one parser and one display for all of them.
///
/// Only the digits and the decimal comma count. A "." is a thousands separator (a percent field
/// reads it as the decimal point while there is no comma, see [readTypedDiscount]), and a space, "Rp",
/// a minus or a letter pasted in with the number is dropped, so "Rp 1.500,00" reads as 1500 and
/// "1.500" as one thousand five hundred, never one and a half.
///
/// Two decimals at most, as `maxFractionDigits: 2`. What goes past that is cut, not refused: a
/// pasted "12,34567" reads as "12,34". The limit is not cosmetic. A discount formula holds four
/// decimals at most, and a longer number fails to compose: a starting discount changed to it was
/// removed and logged as removed, and a cashier step on a promoted line was dropped without a word.
const _maxFractionDigits = 2;

final _numbers = NumberFormat.decimalPattern(posNumberLocale);

String get _decimal => _numbers.symbols.DECIMAL_SEP;

/// Typed text as the field shows it and as the number it stands for.
typedef TypedDiscount = ({String display, num value});

/// Reads [raw] as the web's `formatTypedNumber` does: the integer part regrouped, the decimal
/// separator and the fraction kept as typed, so "12," survives the keystroke that typed it.
///
/// A [percent] field reads a "." as the decimal point while the text has no comma, since the iOS
/// keypad of a US region and the Windows numpad have only the dot: "1.5" is 1,5 and "1.2.3" is
/// 1,23. With a comma the dots go, as in an amount field ("1.500,5" is 1500,5). A percent is not
/// grouped either: a "1.000" on screen would read as 1,000 at the next keystroke.
TypedDiscount readTypedDiscount(String raw, {bool percent = false}) {
  final decimal = _decimal;
  var text = raw.trim();
  if (percent && !text.contains(decimal)) {
    final dot = text.indexOf('.');
    if (dot >= 0) text = text.replaceRange(dot, dot + 1, decimal);
  }
  final kept = text.split('').where((ch) {
    final unit = ch.codeUnitAt(0);
    return (unit >= 0x30 && unit <= 0x39) || ch == decimal;
  }).join();
  final sep = kept.indexOf(decimal);
  final hasSeparator = sep >= 0;
  final intRaw = hasSeparator ? kept.substring(0, sep) : kept;
  var fraction = hasSeparator
      ? kept.substring(sep + 1).replaceAll(decimal, '')
      : '';
  if (fraction.length > _maxFractionDigits) {
    fraction = fraction.substring(0, _maxFractionDigits);
  }
  final intDigits = intRaw.replaceFirst(RegExp(r'^0+(?=\d)'), '');
  if (intDigits.isEmpty && !hasSeparator) return (display: '', value: 0);

  // `num.parse`, not `int.parse`: a pasted run of digits past 64 bits reads as a double instead
  // of throwing in the middle of a keystroke.
  final whole = num.parse(intDigits.isEmpty ? '0' : intDigits);
  final integer = percent
      ? (intDigits.isEmpty ? '0' : intDigits)
      : _numbers.format(whole);
  final display = integer + (hasSeparator ? '$decimal$fraction' : '');
  final value = num.parse(
    '${intDigits.isEmpty ? '0' : intDigits}.${fraction.isEmpty ? '0' : fraction}',
  );
  return (display: display, value: value);
}

/// The number typed in a discount field; empty or unreadable text is zero.
num parseDiscountInput(String text, {bool percent = false}) =>
    readTypedDiscount(text, percent: percent).value;

/// A stored discount as its field opens: grouped, up to two decimals, and empty for none (the
/// web's `formatLocaleNumber`).
String formatDiscountInput(num? value) {
  if (value == null || value <= 0 || !value.isFinite) return '';
  final format = NumberFormat.decimalPattern(posNumberLocale)
    ..maximumFractionDigits = _maxFractionDigits
    ..minimumFractionDigits = 0;
  return format.format(value);
}

/// What a field shows once the cashier leaves it, as the web's `CurrencyInput` blur
/// (`formatLocaleNumber` of the parsed number): "1,50" is "1,5", "12," is "12", "100,00" is "100".
/// Empty or zero stays empty. A [percent] is never grouped, for the reason [readTypedDiscount] gives.
String tidyDiscountInput(String text, {bool percent = false}) {
  final value = parseDiscountInput(text, percent: percent);
  if (!percent) return formatDiscountInput(value);
  final shown = formatDiscountInput(value);
  return shown.replaceAll(_numbers.symbols.GROUP_SEP, '');
}

/// Tidies [controller] each time [focus] is lost, see [tidyDiscountInput]. [percent] is read at
/// that moment, since a field flips between Rp and %.
void tidyOnBlur(
  FocusNode focus,
  TextEditingController controller,
  bool Function() percent,
) {
  focus.addListener(() {
    if (focus.hasFocus) return;
    final tidy = tidyDiscountInput(controller.text, percent: percent());
    if (tidy == controller.text) return;
    controller.value = TextEditingValue(
      text: tidy,
      selection: TextSelection.collapsed(offset: tidy.length),
    );
  });
}

/// Keeps a discount field as [readTypedDiscount] shows it while the cashier types, with the
/// cursor at the end: regrouping shifts the text under it.
final TextInputFormatter discountInputFormatter = _formatter(percent: false);

/// [discountInputFormatter] for a percent field: a dot is the decimal point while there is no
/// comma (see [readTypedDiscount]).
final TextInputFormatter percentInputFormatter = _formatter(percent: true);

TextInputFormatter _formatter({required bool percent}) =>
    TextInputFormatter.withFunction((oldValue, newValue) {
      final display = readTypedDiscount(
        newValue.text,
        percent: percent,
      ).display;
      if (display == newValue.text) return newValue;
      return TextEditingValue(
        text: display,
        selection: TextSelection.collapsed(offset: display.length),
      );
    });

/// Selects the whole figure each time [focus] lands on the field, as the web's `CurrencyInput`
/// `selectOnFocus`: what the cashier types replaces the old discount instead of joining it.
///
/// Done after the frame, so it also wins over a tap that put the cursor where it landed.
void selectAllOnFocus(FocusNode focus, TextEditingController controller) {
  focus.addListener(() {
    if (!focus.hasFocus) return;
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (!focus.hasFocus) return;
      controller.selection = TextSelection(
        baseOffset: 0,
        extentOffset: controller.text.length,
      );
    });
    WidgetsBinding.instance.ensureVisualUpdate();
  });
}
