/*
 * Copyright (c) Portalnesia - All Rights Reserved
 * Unauthorized copying of this file, via any medium is strictly prohibited
 * Proprietary and confidential
 * Written by Putu Aditya <aditya@portalnesia.com>
 */

// Port of `packages/shared/src/pos/discount-formula.test.ts`. The fixture cases come from the
// shared `discount-cases.json` that the Go and TypeScript engines read too, so the three cannot
// drift apart. Cases specific to this module sit below the fixture blocks.
import 'package:pn_pos/src/discount_formula.dart';
import 'package:test/test.dart';

import 'discount_fixture.dart';

DiscountFormula mustParse(String text) => switch (parseDiscountFormula(text)) {
      DiscountFormulaParsed(:final formula) => formula,
      DiscountFormulaRejected(:final code) => throw StateError(
          '"$text" did not parse: ${code.wire}',
        ),
    };

DiscountFormulaErrorCode? rejection(String text) =>
    switch (parseDiscountFormula(text)) {
      DiscountFormulaParsed() => null,
      DiscountFormulaRejected(:final code) => code,
    };

/// The wire code a call refused with, `'no error'`, or `'other error'` for anything else.
String errorCode(Object? Function() run) {
  try {
    run();
    return 'no error';
  } on DiscountFormulaException catch (e) {
    return e.code.wire;
  } on Object {
    return 'other error';
  }
}

void main() {
  final fixture = readDiscountFixture();

  group('fixture: parse_canonical', () {
    final cases = fixture['parse_canonical'] as List<Object?>;
    test('has cases', () => expect(cases, isNotEmpty));
    for (final raw in cases) {
      final c = raw! as Map<String, Object?>;
      final input = c['input']! as String;
      final error = c['error'] as String?;
      if (error != null) {
        test('rejects "$input" with $error', () {
          expect(rejection(input)?.wire, error);
        });
      } else {
        test('reads "$input" as "${c['canonical']}"', () {
          expect(canonicalDiscountFormula(mustParse(input)), c['canonical']);
        });
      }
    }
  });

  group('fixture: apply', () {
    final cases = fixture['apply'] as List<Object?>;
    test('has cases', () => expect(cases, isNotEmpty));
    for (final raw in cases) {
      final c = raw! as Map<String, Object?>;
      final units = c['units'] as num? ?? 0;
      test('"${c['formula']}" on ${c['gross']} for $units leaves ${c['net']}',
          () {
        final result = applyDiscountFormula(
          mustParse(c['formula']! as String),
          c['gross']! as num,
          units,
        );
        expect(result.net, closeTo(c['net']! as num, discountTolerance));
        expect(
          result.discount,
          closeTo(c['discount']! as num, discountTolerance),
        );
      });
    }
  });

  group('fixture: legacy', () {
    final cases = fixture['legacy'] as List<Object?>;
    test('has cases', () => expect(cases, isNotEmpty));
    for (final raw in cases) {
      final c = raw! as Map<String, Object?>;
      test(
        '${c['discount_percent']}% / ${c['discount_amount']} is "${c['formula']}"',
        () {
          expect(
            legacyDiscountFormula(
              c['discount_percent']! as num,
              c['discount_amount']! as num,
            ),
            c['formula'],
          );
        },
      );
    }
  });

  group('applyDiscountFormula', () {
    test('never takes a rupiah step below zero', () {
      final r = applyDiscountFormula(mustParse('#500+#500'), 700, 0);
      expect((r.net, r.discount), (0, 700));
    });

    test('takes nothing off when the formula has no steps', () {
      final r = applyDiscountFormula(DiscountFormula.empty, 1000, 1);
      expect((r.net, r.discount), (1000, 0));
    });
  });

  group('canonicalDiscountFormula', () {
    test('writes at most four decimals without trailing zeros', () {
      expect(
        canonicalDiscountFormula(
          const DiscountFormula([
            DiscountStep(amount: 12.5, isNominal: false),
            DiscountStep(amount: 1500, isNominal: true),
            DiscountStep(amount: 0.1234, isNominal: false),
          ]),
        ),
        '12.5+#1500+0.1234',
      );
    });
  });

  group('lineDiscount', () {
    test('uses the formula and ignores the old percent and amount', () {
      expect(
        lineDiscount(
          gross: 30000,
          units: 3,
          discountFormula: '2+#500+5',
          discountPercent: 50,
          discountAmount: 9,
        ),
        closeTo(2545, 1e-6),
      );
    });

    test(
      'keeps the old rule when the formula is empty: percent wins over amount',
      () {
        expect(
          lineDiscount(
            gross: 1000,
            units: 1,
            discountFormula: '',
            discountPercent: 10,
            discountAmount: 500,
          ),
          100,
        );
        expect(
          lineDiscount(
              gross: 1000, units: 1, discountPercent: 0, discountAmount: 500),
          500,
        );
        expect(lineDiscount(gross: 1000, units: 1), 0);
      },
    );

    test('treats a blank formula as empty', () {
      expect(
        lineDiscount(
            gross: 1000, units: 1, discountFormula: '  ', discountAmount: 300),
        300,
      );
    });

    test('takes nothing off when the formula cannot be read', () {
      // Callers validate before saving; a bad formula reaching the arithmetic must not fall
      // back to the old fields, which the formula was meant to replace.
      expect(
        lineDiscount(
            gross: 1000, units: 1, discountFormula: '2*3', discountPercent: 10),
        0,
      );
    });

    test('keeps an old amount larger than the line as is, like the server', () {
      expect(lineDiscount(gross: 1000, units: 1, discountAmount: 1500), 1500);
    });
  });

  group('normalizeDiscountFormula: fixture parse_canonical', () {
    for (final raw in fixture['parse_canonical'] as List<Object?>) {
      final c = raw! as Map<String, Object?>;
      final input = c['input']! as String;
      final error = c['error'] as String?;
      if (error != null) {
        test('refuses "$input" with $error', () {
          expect(errorCode(() => normalizeDiscountFormula(input)), error);
        });
      } else {
        test('writes "$input" as "${c['canonical']}"', () {
          expect(normalizeDiscountFormula(input), c['canonical']);
        });
      }
    }
  });

  group('normalizeDiscountFormula', () {
    test('trims trailing zeros and leading zeros', () {
      const cases = {
        '2.50': '2.5',
        '#1500.00': '#1500',
        '#1500.7500': '#1500.75',
        '100': '100',
        '100.0000': '100',
        '0.0001': '0.0001',
        '#0.0001': '#0.0001',
        '012': '12',
        '#10000000': '#10000000',
      };
      cases.forEach((input, want) {
        expect(normalizeDiscountFormula(input), want, reason: input);
      });
    });

    test('gives "" for an empty or blank formula, and ignores spaces', () {
      expect(normalizeDiscountFormula(''), '');
      expect(normalizeDiscountFormula('   '), '');
      expect(normalizeDiscountFormula(' 10 + 5 '), '10+5');
    });

    test('checks length first, then each step, the step count last', () {
      final cases = <(String, String)>[
        ('*${'1+' * 50}', 'too_long'),
        (' #${'1' * 99} ', 'no error'),
        ('#${'1' * 100}', 'too_long'),
        ('${'1+' * 10}0', 'percent_out_of_range'),
        ('${'1+' * 10}#0', 'amount_out_of_range'),
        ('${'1+' * 10}1', 'too_many_steps'),
        ('2*3+0', 'invalid_step'),
        ('0+2*3', 'percent_out_of_range'),
        ('#+5', 'empty_step'),
        ('#1.2.3', 'invalid_number'),
        ('#1500,', 'invalid_number'),
        ('##500', 'invalid_step'),
        ('\t2 +\t#500 ', 'no error'),
      ];
      for (final (input, want) in cases) {
        expect(
          errorCode(() => normalizeDiscountFormula(input)),
          want,
          reason: input,
        );
      }
    });

    test('names the code in the error message', () {
      expect(
        () => normalizeDiscountFormula('0'),
        throwsA(
          isA<DiscountFormulaException>().having(
            (e) => e.toString(),
            'message',
            contains('percent_out_of_range'),
          ),
        ),
      );
    });

    test('writes a very large nominal step in full digits, as the server does',
        () {
      // Go prints the shortest digits that read back to the value, never an exponent.
      final out = normalizeDiscountFormula('#${'1' * 25}');
      expect(out, '#1111111111111111100000000');
      expect(out, isNot(contains('e')));
    });
  });

  group('composeDiscountFormula', () {
    final cases = <(String, List<String>, String, String)>[
      ('promotion then manual', ['10'], '5', '10+5'),
      ('several promotions then manual', ['10', '#500'], '2.50', '10+#500+2.5'),
      ('a promotion that is itself a chain', ['10+5'], '3', '10+5+3'),
      ('no manual part', ['10'], '', '10'),
      ('only manual', [], '#1500', '#1500'),
      (
        'blank pieces are skipped and spaces ignored',
        [' ', '10 '],
        ' 5 ',
        '10+5'
      ),
      ('nothing at all is no discount', [], '', ''),
    ];
    for (final (name, promos, manual, want) in cases) {
      test(name, () {
        final got = composeDiscountFormula(promos, manual);
        expect(got, want);
        expect(normalizeDiscountFormula(got), got);
      });
    }

    test('refuses more than 10 steps or 100 characters with the same codes',
        () {
      const tooManyPromos = ['1', '2', '3', '4', '5', '6', '7', '8', '9', '10'];
      expect(
        errorCode(() => composeDiscountFormula(tooManyPromos, '5')),
        'too_many_steps',
      );
      expect(
        composeDiscountFormula(tooManyPromos, ''),
        '1+2+3+4+5+6+7+8+9+10',
      );
      // Seven steps of 15 characters is 111 with the separators.
      final long = List.filled(6, '#999999999.9999');
      expect(
        errorCode(() => composeDiscountFormula(long, '#999999999.9999')),
        'too_long',
      );
    });

    test('refuses a broken piece', () {
      expect(errorCode(() => composeDiscountFormula(['10'], 'abc')),
          'invalid_step');
      expect(
        errorCode(() => composeDiscountFormula(['150'], '')),
        'percent_out_of_range',
      );
    });
  });

  group('linePromotionAmounts', () {
    test('works each promotion on what the one before left', () {
      final got = linePromotionAmounts(10000, ['10', '5']);
      expect(got, hasLength(2));
      expect(got[0], closeTo(1000, discountTolerance));
      expect(got[1], closeTo(450, discountTolerance));
    });

    test(
        'counts a chained formula as one promotion, a nominal step stops at zero',
        () {
      final got = linePromotionAmounts(3000, ['10+#500', '#5000']);
      expect(got[0], closeTo(800, discountTolerance));
      expect(got[1], closeTo(2200, discountTolerance));
    });

    test('takes nothing off for a broken formula', () {
      final got = linePromotionAmounts(1000, ['abc', '10']);
      expect(got[0], 0);
      expect(got[1], closeTo(100, discountTolerance));
    });

    test('does not round', () {
      expect(
        linePromotionAmounts(1000, ['33.3333'])[0],
        1000 - 1000 * (1 - 33.3333 / 100),
      );
    });

    test('is empty without promotions', () {
      expect(linePromotionAmounts(1000, []), isEmpty);
    });
  });

  group('transactionPromotionAmounts', () {
    test(
        'rounds each promotion to 2 decimals and starts the next from the rounded rest',
        () {
      final got = transactionPromotionAmounts(105450.555, ['#10000', '3']);
      expect(got, hasLength(2));
      expect(got[0], closeTo(10000, discountTolerance));
      // 3% of 95450.555 = 2863.51665
      expect(got[1], closeTo(2863.52, discountTolerance));
    });

    test('takes nothing off a zero basis', () {
      expect(transactionPromotionAmounts(0, ['10'])[0], 0);
    });

    test('rounds to cents', () {
      // 50% of 0.05 is 0.025: half a cent rounds up.
      expect(transactionPromotionAmounts(0.05, ['50'])[0], 0.03);
    });

    test('leaves a broken formula at zero without touching the running basis',
        () {
      expect(transactionPromotionAmounts(1000, ['abc', '10']), [0, 100]);
    });
  });

  group('roundHalfAwayFromZero', () {
    test('rounds a half away from zero on both signs, as Go math.Round does',
        () {
      expect(roundHalfAwayFromZero(2.5), 3);
      expect(roundHalfAwayFromZero(-2.5), -3);
      expect(roundHalfAwayFromZero(-0.5), -1);
      expect(roundHalfAwayFromZero(2.4), 2);
      expect(roundHalfAwayFromZero(-2.4), -2);
    });
  });

  group('parseDiscountFormula', () {
    test('reads percent and rupiah steps in typed order', () {
      expect(mustParse('2.5+#1500').steps, const [
        DiscountStep(amount: 2.5, isNominal: false),
        DiscountStep(amount: 1500, isNominal: true),
      ]);
      expect(mustParse('@500').steps, const [
        DiscountStep(amount: 500, isNominal: false, isPerUnit: true),
      ]);
    });

    test('refuses a step off every unit in a promotion', () {
      expect(
        parsePromotionFormula('10+@500'),
        isA<DiscountFormulaRejected>().having(
          (r) => r.code,
          'code',
          DiscountFormulaErrorCode.invalidStep,
        ),
      );
      expect(parsePromotionFormula('10+#500'), isA<DiscountFormulaParsed>());
    });

    test('treats an empty or blank formula as no discount', () {
      expect(mustParse('').steps, isEmpty);
      expect(mustParse('   ').steps, isEmpty);
    });

    test('accepts exactly 100 percent and exactly 10 steps', () {
      expect(mustParse('100').steps, hasLength(1));
      expect(mustParse('1+1+1+1+1+1+1+1+1+1').steps, hasLength(10));
    });

    test('accepts exactly 100 characters and rejects 101', () {
      final hundred = '#${'1' * 99}';
      expect(rejection(hundred), isNull);
      expect(rejection('${hundred}1'), DiscountFormulaErrorCode.tooLong);
    });

    test('does not count spaces toward the length', () {
      expect(rejection('${' ' * 50}#${'1' * 99}'), isNull);
    });

    test('reports the first bad step from the left', () {
      expect(rejection('abc+'), DiscountFormulaErrorCode.invalidStep);
      expect(rejection('+abc'), DiscountFormulaErrorCode.emptyStep);
      expect(rejection('101+#0'), DiscountFormulaErrorCode.percentOutOfRange);
    });

    test('checks every step before counting them', () {
      expect(
        rejection('1+1+1+1+1+1+1+1+1+1+0'),
        DiscountFormulaErrorCode.percentOutOfRange,
      );
    });

    test('rejects a number without digits before or after the point', () {
      for (final text in ['.5', '5.', '#.', '1.2.3']) {
        expect(
          rejection(text),
          DiscountFormulaErrorCode.invalidNumber,
          reason: text,
        );
      }
    });

    test('drops leading zeros from the canonical text', () {
      expect(canonicalDiscountFormula(mustParse('007+#0500.10')), '7+#500.1');
    });
  });
}
