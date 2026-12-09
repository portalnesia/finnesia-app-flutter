/*
 * Copyright (c) Portalnesia - All Rights Reserved
 * Unauthorized copying of this file, via any medium is strictly prohibited
 * Proprietary and confidential
 * Written by Putu Aditya <aditya@portalnesia.com>
 */

// Port of `packages/ui/src/molecules/discount-formula-text.test.ts`, reading the same shared
// fixture sections (`parse_typed`, `format`, `readable`).
import 'package:pn_pos/src/discount_formula_text.dart';
import 'package:test/test.dart';

import 'discount_fixture.dart';

/// `canonical` text, or `error:<code>`: one string so a fixture row compares in one expect.
String typed(String input, String locale) =>
    switch (parseTypedDiscountFormula(input, locale)) {
      TypedDiscountFormulaParsed(:final canonical) => canonical,
      TypedDiscountFormulaRejected(:final code) => 'error:${code.wire}',
    };

void main() {
  final fixture = readDiscountFixture();

  group('fixture: parse_typed', () {
    final cases = fixture['parse_typed'] as List<Object?>;
    test('has cases', () => expect(cases, isNotEmpty));
    for (final raw in cases) {
      final c = raw! as Map<String, Object?>;
      final input = c['input']! as String;
      final locale = c['locale']! as String;
      final error = c['error'] as String?;
      final want = error != null ? 'error:$error' : c['canonical']! as String;
      test('reads "$input" in $locale as $want', () {
        expect(typed(input, locale), want);
      });
    }
  });

  group('fixture: readable', () {
    final cases = fixture['readable'] as List<Object?>;
    test('has cases', () => expect(cases, isNotEmpty));
    for (final raw in cases) {
      final c = raw! as Map<String, Object?>;
      test('writes "${c['canonical']}" in ${c['locale']} as "${c['text']}"',
          () {
        expect(
          formatDiscountFormulaReadable(
            c['canonical']! as String,
            c['locale']! as String,
            c['currency_prefix']! as String,
          ),
          c['text'],
        );
      });
    }

    // A formula that cannot be read is returned as stored, never hidden from the receipt.
    test('returns an unreadable value unchanged', () {
      expect(formatDiscountFormulaReadable('2*3', 'id-ID', 'Rp '), '2*3');
    });
  });

  group('fixture: format', () {
    final cases = fixture['format'] as List<Object?>;
    test('has cases', () => expect(cases, isNotEmpty));
    for (final raw in cases) {
      final c = raw! as Map<String, Object?>;
      test('writes "${c['canonical']}" in ${c['locale']} as "${c['display']}"',
          () {
        expect(
          formatDiscountFormula(
            c['canonical']! as String,
            c['locale']! as String,
          ),
          c['display'],
        );
      });
    }
  });

  group('parseTypedDiscountFormula', () {
    test('reads what formatDiscountFormula writes, in both locales', () {
      for (final locale in ['id-ID', 'en-US']) {
        for (final canonical in [
          '2.5+#1500',
          '#1250000.75',
          '10+5',
          '0.1234+#0.5',
        ]) {
          expect(
            typed(formatDiscountFormula(canonical, locale), locale),
            canonical,
          );
        }
      }
    });

    test('rejects a thousands group that is not three digits', () {
      expect(typed('#1.5000', 'id-ID'), 'error:invalid_number');
      expect(typed('#1234.567', 'id-ID'), 'error:invalid_number');
      expect(typed('#1,500,00', 'en-US'), 'error:invalid_number');
    });

    test('rejects a separator in the decimals or a second decimal separator',
        () {
      for (final input in ['#1,5.00', '#1,5,0', '5,', ',5']) {
        expect(typed(input, 'id-ID'), 'error:invalid_number', reason: input);
      }
    });

    test('does not count typed thousands separators toward the length', () {
      final text = List.filled(8, '#1.000.000.000').join('+');
      expect(text.length, greaterThan(100));
      expect(typed(text, 'id-ID'), List.filled(8, '#1000000000').join('+'));
    });

    test('still refuses 101 characters once the separators are gone', () {
      final digits = '1${'0' * 100}';
      final grouped =
          '#${digits.replaceAllMapped(RegExp(r'\B(?=(\d{3})+(?!\d))'), (_) => '.')}';
      expect(typed(grouped, 'id-ID'), 'error:too_long');
    });

    test('accepts exactly ten steps and 100 percent', () {
      expect(
        typed('100+1+1+1+1+1+1+1+1+1', 'id-ID'),
        '100+1+1+1+1+1+1+1+1+1',
      );
    });

    test('falls back to id-ID for a locale that is not a real tag', () {
      expect(typed('2,5', '1,000.00'), '2.5');
    });
  });

  group('formatDiscountFormula', () {
    test('leaves text that is not canonical as it is', () {
      expect(formatDiscountFormula('2*3', 'id-ID'), '2*3');
    });

    test('writes the canonical form without spaces', () {
      expect(formatDiscountFormula(' 2 + #1500 ', 'id-ID'), '2+#1.500');
    });
  });
}
