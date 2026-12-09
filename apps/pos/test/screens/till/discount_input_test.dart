/*
 * Copyright (c) Portalnesia - All Rights Reserved
 * Unauthorized copying of this file, via any medium is strictly prohibited
 * Proprietary and confidential
 * Written by Putu Aditya <aditya@portalnesia.com>
 */

import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:pos/screens/till/discount_input.dart';

// The parser and the display every discount field shares. The same table runs on the web
// (`number-format.test.ts`); the fields themselves are covered in `cart_pane_test.dart`.

TextEditingValue typed(
  TextInputFormatter formatter,
  String before,
  String after,
  int cursor,
) => formatter.formatEditUpdate(
  TextEditingValue(
    text: before,
    selection: TextSelection.collapsed(offset: before.length),
  ),
  TextEditingValue(
    text: after,
    selection: TextSelection.collapsed(offset: cursor),
  ),
);

void main() {
  // A percent field reads a dot as the decimal point while there is no comma: the iOS keypad of
  // a US region and the Windows numpad have only the dot.
  group('a percent field', () {
    for (final (text, value, shown) in const [
      ('1.5', 1.5, '1,5'),
      ('1,5', 1.5, '1,5'),
      ('12.345', 12.34, '12,34'),
      ('1.2.3', 1.23, '1,23'),
      // The fraction stays as typed, cut to two decimals, as the web's `formatTypedNumber`.
      ('1.500', 1.5, '1,50'),
      ('1.500,5', 1500.5, '1500,5'),
      ('10', 10, '10'),
      ('', 0, ''),
      ('.5', 0.5, '0,5'),
      ('0.5', 0.5, '0,5'),
      // Leading zeros go, so "00.5" is "0,5" and never "00,5".
      ('00.5', 0.5, '0,5'),
      ('007', 7, '7'),
      ('100.00', 100, '100,00'),
      ('12.5%', 12.5, '12,5'),
    ]) {
      test('"$text" is $value, shown "$shown"', () {
        final read = readTypedDiscount(text, percent: true);
        expect(read.value, value);
        expect(read.display, shown);
        expect(parseDiscountInput(text, percent: true), value);
      });
    }

    test('"1", ".", "5" typed one by one shows "1,5" and is 1,5', () {
      var shown = '';
      for (final key in const ['1', '.', '5']) {
        final next = '$shown$key';
        shown = typed(percentInputFormatter, shown, next, next.length).text;
      }
      expect(shown, '1,5');
      expect(parseDiscountInput(shown, percent: true), 1.5);
    });

    test('what a percent field shows never holds a dot', () {
      for (final text in const [
        '1.5',
        '1.500',
        '1.500,5',
        '12.345',
        '1.2.3',
        '1000000',
        'Rp 1.500,00',
        '15000,25',
      ]) {
        expect(
          readTypedDiscount(text, percent: true).display,
          isNot(contains('.')),
          reason: text,
        );
        expect(
          typed(percentInputFormatter, '', text, text.length).text,
          isNot(contains('.')),
          reason: text,
        );
      }
    });

    test('the dot typed last becomes the comma it stands for', () {
      final value = typed(percentInputFormatter, '1', '1.', 2);
      expect(value.text, '1,');
      expect(value.selection, const TextSelection.collapsed(offset: 2));
    });

    // Not grouped: a "1.000" on screen would read as 1,000 at the next keystroke.
    test('a long number is not grouped, so the next digit adds to it', () {
      var value = typed(percentInputFormatter, '100', '1000', 4);
      expect(value.text, '1000');
      value = typed(percentInputFormatter, value.text, '${value.text}0', 5);
      expect(value.text, '10000');
      expect(parseDiscountInput(value.text, percent: true), 10000);
    });
  });

  group('an amount field', () {
    for (final (text, value, shown) in const [
      ('1.5', 15, '15'),
      ('1.500', 1500, '1.500'),
      ('1,5', 1.5, '1,5'),
      ('12,34567', 12.34, '12,34'),
      ('1.2.3', 123, '123'),
      ('Rp 1.500,00', 1500, '1.500,00'),
      ('', 0, ''),
    ]) {
      test('"$text" is $value, shown "$shown"', () {
        final read = readTypedDiscount(text);
        expect(read.value, value);
        expect(read.display, shown);
        expect(parseDiscountInput(text), value);
      });
    }
  });

  // What a field shows once it loses focus, as the web's `CurrencyInput` blur.
  group('tidied when the field is left', () {
    for (final (text, percent, shown) in const [
      ('1,50', true, '1,5'),
      ('12,', true, '12'),
      ('100,00', true, '100'),
      ('00,5', true, '0,5'),
      ('0,5', true, '0,5'),
      ('12.5%', true, '12,5'),
      ('1500,5', true, '1500,5'),
      ('0', true, ''),
      ('', true, ''),
      ('1.500,50', false, '1.500,5'),
      ('12,', false, '12'),
      ('1500', false, '1.500'),
      ('Rp 1.500,00', false, '1.500'),
      ('', false, ''),
    ]) {
      test('${percent ? '%' : 'Rp'} "$text" becomes "$shown"', () {
        expect(tidyDiscountInput(text, percent: percent), shown);
      });
    }
  });

  group('the cursor', () {
    for (final (name, formatter) in [
      ('amount', discountInputFormatter),
      ('percent', percentInputFormatter),
    ]) {
      test(
        '$name: an edit in the middle that needs no regrouping keeps it',
        () {
          // "1,5" with a 2 typed after the 1: "12,5", cursor after the 2.
          final value = typed(formatter, '1,5', '12,5', 2);
          expect(value.text, '12,5');
          expect(value.selection, const TextSelection.collapsed(offset: 2));
        },
      );
    }

    test('amount: regrouping puts it at the end', () {
      // "1.500" with a 0 typed after the 1: "10.500" -> "10.500"; then one more: regrouped.
      final value = typed(discountInputFormatter, '1.500', '1.5000', 6);
      expect(value.text, '15.000');
      expect(value.selection, const TextSelection.collapsed(offset: 6));
    });

    test('amount: regrouping from the middle still ends at the end', () {
      final value = typed(discountInputFormatter, '1.500', '91.500', 1);
      expect(value.text, '91.500');
      expect(value.selection, const TextSelection.collapsed(offset: 1));
      final regrouped = typed(discountInputFormatter, '500', '9500', 1);
      expect(regrouped.text, '9.500');
      expect(regrouped.selection, const TextSelection.collapsed(offset: 5));
    });
  });
}
