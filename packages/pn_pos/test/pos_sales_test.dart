/*
 * Copyright (c) Portalnesia - All Rights Reserved
 * Unauthorized copying of this file, via any medium is strictly prohibited
 * Proprietary and confidential
 * Written by Putu Aditya <aditya@portalnesia.com>
 */

import 'package:pn_pos/src/pos_cart.dart';
import 'package:pn_pos/src/pos_sales.dart';
import 'package:pn_types/src/product.dart';
import 'package:test/test.dart';

// Oracle port of `finnesia-monorepo/packages/shared/src/pos/pos-sales.test.ts` @ 7b014eb6.
// 7 cases. Inputs and expectations unchanged; only syntax changed.

Product _product(String id) =>
    Product(id: 'p_$id', name: id, unitId: 'unit_1', sellPrice: 1000);

CartLine _line(String id, {String? salesId, String? salesName}) => CartLine(
      id: id,
      product: _product(id),
      qty: 1,
      salesId: salesId,
      salesName: salesName,
    );

void main() {
  group('stampHeaderSales', () {
    test('gives the bill salesperson to lines without one', () {
      final out = stampHeaderSales(
        [_line('a'), _line('b')],
        salesId: 'sls_a',
        salesName: 'Ayu',
      );
      expect(
        out.map((l) => [l.salesId, l.salesName]).toList(),
        [
          ['sls_a', 'Ayu'],
          ['sls_a', 'Ayu'],
        ],
      );
    });

    test("keeps a line's own salesperson", () {
      final own = _line('a', salesId: 'sls_b', salesName: 'Bayu');
      final out = stampHeaderSales(
        [own, _line('b')],
        salesId: 'sls_a',
        salesName: 'Ayu',
      );
      expect(out[0], own);
      expect(out[1].salesId, 'sls_a');
    });

    test('with an empty header returns the lines unchanged', () {
      final lines = [
        _line('a'),
        _line('b', salesId: 'sls_b', salesName: 'Bayu'),
      ];
      expect(identical(stampHeaderSales(lines), lines), isTrue);
      expect(
        identical(stampHeaderSales(lines, salesId: '', salesName: 'x'), lines),
        isTrue,
      );
    });

    test('does not change its input', () {
      final a = _line('a');
      stampHeaderSales([a], salesId: 'sls_a', salesName: 'Ayu');
      expect(a.salesId, isNull);
    });
  });

  group('effectiveLineSales', () {
    test('falls back to the bill', () {
      expect(
        effectiveLineSales(_line('a'), salesId: 'sls_bill'),
        (id: 'sls_bill', name: null),
      );
      expect(
        effectiveLineSales(
          _line('a', salesId: 'sls_own', salesName: 'Occurs'),
          salesId: 'sls_bill',
        ),
        (id: 'sls_own', name: 'Occurs'),
      );
      expect(
        effectiveLineSales(_line('a'), salesId: ''),
        (id: null, name: null),
      );
    });
  });

  group('addToCart', () {
    test('does not fold a tap into a line with its own salesperson', () {
      final own = _line('a', salesId: 'sls_b', salesName: 'Bayu');
      final tapped = addToCart([own], own.product);
      expect(tapped, hasLength(2));
      expect(tapped[0], own);
      expect(tapped[1].salesId, isNull);
      // A plain line still takes the tap.
      expect(addToCart([_line('b')], _line('b').product)[0].qty, 2);
    });
  });

  group('setLineSales', () {
    test('sets and clears the salesperson of one line', () {
      final lines = [_line('a'), _line('b')];
      final set = setLineSales(lines, 'a', id: 'sls_a', name: 'Ayu');
      expect(set[0].salesId, 'sls_a');
      expect(set[0].salesName, 'Ayu');
      expect(set[1], lines[1]);
      final cleared = setLineSales(set, 'a', id: '');
      expect(cleared[0].salesId, isNull);
      expect(cleared[0].salesName, isNull);
    });
  });
}
