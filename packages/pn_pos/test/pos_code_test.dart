/*
 * Copyright (c) Portalnesia - All Rights Reserved
 * Unauthorized copying of this file, via any medium is strictly prohibited
 * Proprietary and confidential
 * Written by Putu Aditya <aditya@portalnesia.com>
 */

import 'package:pn_pos/src/pos_code.dart';
import 'package:pn_types/src/product.dart';
import 'package:test/test.dart';

import 'cart_unit_fixture.dart';

// Port of `packages/shared/src/pos/pos-code.test.ts` and of the reading half of
// `packages/shared/src/utils/barcode.test.ts`: the till never makes a barcode.
void main() {
  final fixture = readUnitFixture();
  final catalog = unitCatalog(fixture);

  group('findByCode', () {
    final cases = [for (final c in fixture['find']! as List) c as Json];
    test('reads every case of the fixture', () => expect(cases, hasLength(10)));
    for (final c in cases) {
      test(c['name'], () {
        final hit = findByCode(catalog, c['code']! as String);
        expect(
          hit == null ? null : [hit.product.id, hit.unitId, hit.unitFactor],
          c['expect'],
        );
      });
    }

    test('hands over the product of the list', () {
      final hit = findByCode(catalog, 'KP-01');
      expect(identical(hit?.product, catalog[0]), isTrue);
    });

    test(
        'finds a SKU written in mixed case, which has no other form to be found by',
        () {
      const mixed = [
        Product(id: 'p', name: 'p', sku: 'Kp-Mix', unitId: 'pcs'),
      ];
      expect(findByCode(mixed, 'KP-MIX')?.product.id, 'p');
    });

    test('finds nothing for a blank code, a product without a code included',
        () {
      const bare = [Product(id: 'p', name: 'p', sku: '', unitId: 'pcs')];
      expect(findByCode(bare, '  '), isNull);
    });
  });

  group('isValidEan13', () {
    test('accepts codes whose check digit is known to be right', () {
      for (final code in [
        '4006381333931',
        '5901234123457',
        '9780306406157',
        '0036000291452',
      ]) {
        expect(isValidEan13(code), isTrue, reason: code);
      }
    });

    test(
        'refuses a wrong check digit, another length and anything that is not a digit',
        () {
      for (final code in [
        '4006381333932',
        '400638133393',
        '40063813339310',
        '400638133393a',
        '',
        ' 4006381333931',
      ]) {
        expect(isValidEan13(code), isFalse, reason: code);
      }
    });
  });

  group('barcodeForms', () {
    test('names a UPC-A and its EAN-13 as one barcode, the given form first',
        () {
      expect(barcodeForms('036000291452'), ['036000291452', '0036000291452']);
      expect(barcodeForms('0036000291452'), ['0036000291452', '036000291452']);
    });

    test(
        'leaves a code with a wrong check digit or no leading zero with one form',
        () {
      expect(barcodeForms('036000291453'), ['036000291453']);
      expect(barcodeForms('0036000291453'), ['0036000291453']);
      expect(barcodeForms('4006381333931'), ['4006381333931']);
    });

    test('trims, lowers the case and gives nothing for a blank code', () {
      expect(barcodeForms('  DUS-01 '), ['dus-01']);
      expect(barcodeForms('   '), isEmpty);
    });
  });
}
