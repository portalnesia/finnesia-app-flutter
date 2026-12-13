/*
 * Copyright (c) Portalnesia - All Rights Reserved
 * Unauthorized copying of this file, via any medium is strictly prohibited
 * Proprietary and confidential
 * Written by Putu Aditya <aditya@portalnesia.com>
 */

import 'package:pn_pos/src/pos_method_label.dart';
import 'package:pn_pos/src/pos_tender.dart';
import 'package:pn_types/src/master_data.dart';
import 'package:test/test.dart';

// Oracle port of `finnesia-monorepo/apps/web/src/lib/pos-method-label.test.ts`.
// Inputs and expectations copied unchanged. 11 cases, plus 2 added below (blank stored name,
// equal sort order).
String builtin(String code) => 'Bawaan $code';

void main() {
  group('posMethodLabel', () {
    test('prefers the name the server resolved', () {
      expect(
        posMethodLabel('01JPM', 'Dompet Toko', builtinLabel: builtin),
        equals('Dompet Toko'),
      );
    });

    test('trims the server name and ignores a blank one', () {
      expect(
        posMethodLabel('CASH', '  ', builtinLabel: builtin),
        equals('Bawaan CASH'),
      );
    });

    test('uses the built-in translation for a built-in code without a name',
        () {
      for (final code in [
        'CASH',
        'TRANSFER',
        'EDC',
        'QRIS',
        'GIRO',
        'KOMPLIMEN'
      ]) {
        expect(
          posMethodLabel(code, null, builtinLabel: builtin),
          equals('Bawaan $code'),
        );
      }
    });

    test(
        'uses the stored method list for an added method that has no name yet (offline sale)',
        () {
      expect(
        posMethodLabel(
          '01JPM',
          null,
          builtinLabel: builtin,
          knownNames: const {'01JPM': 'Dompet Toko'},
        ),
        equals('Dompet Toko'),
      );
    });

    test('falls back to the raw code when nothing names the method', () {
      expect(
        posMethodLabel('01JPM', null, builtinLabel: builtin),
        equals('01JPM'),
      );
      expect(
        posMethodLabel('01JPM', null,
            builtinLabel: builtin, knownNames: const {}),
        equals('01JPM'),
      );
    });

    test('does not let a stored name override a built-in label', () {
      expect(
        posMethodLabel(
          'CASH',
          null,
          builtinLabel: builtin,
          knownNames: const {'CASH': 'Lain'},
        ),
        equals('Bawaan CASH'),
      );
    });

    // Not in the oracle, which trims the stored name the same way: a blank name in the
    // stored list must not print an empty label.
    test('ignores a blank stored name and prints the code', () {
      expect(
        posMethodLabel(
          '01JPM',
          null,
          builtinLabel: builtin,
          knownNames: const {'01JPM': '   '},
        ),
        equals('01JPM'),
      );
    });
  });

  group('methodNamesOf', () {
    test('maps code to name', () {
      expect(
        methodNamesOf(const [
          TenderMethodOption(code: 'CASH', name: 'Tunai'),
          TenderMethodOption(code: '01JPM', name: 'OVO'),
        ]),
        equals({'CASH': 'Tunai', '01JPM': 'OVO'}),
      );
    });
  });

  group('builtinTenderOptions', () {
    test(
        'is the till list from before methods were dynamic, labelled by the translation',
        () {
      expect(
        builtinTenderOptions(builtin),
        equals(const [
          TenderMethodOption(code: 'CASH', name: 'Bawaan CASH'),
          TenderMethodOption(code: 'TRANSFER', name: 'Bawaan TRANSFER'),
          TenderMethodOption(code: 'EDC', name: 'Bawaan EDC'),
          TenderMethodOption(code: 'QRIS', name: 'Bawaan QRIS'),
          TenderMethodOption(code: 'KOMPLIMEN', name: 'Bawaan KOMPLIMEN'),
        ]),
      );
    });
  });

  group('tillMethodOptions', () {
    PaymentMethod m(
      String code, {
      bool isActive = true,
      bool showInPos = true,
      int sortOrder = 1,
    }) =>
        PaymentMethod(
          id: code,
          code: code,
          name: 'N-$code',
          isActive: isActive,
          showInPos: showInPos,
          sortOrder: sortOrder,
        );

    test('keeps active methods ticked for the till, in sort order', () {
      final out = tillMethodOptions([
        m('B', sortOrder: 3),
        m('A', sortOrder: 1),
        m('C', sortOrder: 2),
      ]);
      expect(out.map((o) => o.code).toList(), equals(['A', 'C', 'B']));
    });

    test(
        'drops an inactive method and one hidden from the till, whatever the server sent',
        () {
      final out = tillMethodOptions([
        m('A'),
        m('OFF', isActive: false),
        m('BO', showInPos: false),
      ]);
      expect(out.map((o) => o.code).toList(), equals(['A']));
    });

    // Not in the oracle, where `Array.prototype.sort` is stable by specification. Dart's
    // `List.sort` is not, so two methods with the same order must keep the server's order
    // rather than swap between loads.
    test('keeps the server order for methods with the same sort order', () {
      final codes = [for (var i = 0; i < 40; i++) 'M$i'];
      final out =
          tillMethodOptions([for (final c in codes) m(c, sortOrder: 5)]);
      expect(out.map((o) => o.code).toList(), equals(codes));
    });

    test('maps to code and name only', () {
      expect(
        tillMethodOptions([m('A')]),
        equals(const [TenderMethodOption(code: 'A', name: 'N-A')]),
      );
    });
  });
}
