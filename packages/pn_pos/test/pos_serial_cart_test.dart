/*
 * Copyright (c) Portalnesia - All Rights Reserved
 * Unauthorized copying of this file, via any medium is strictly prohibited
 * Proprietary and confidential
 * Written by Putu Aditya <aditya@portalnesia.com>
 */

import 'package:pn_pos/src/pos_bundle_serial.dart';
import 'package:pn_pos/src/pos_cart.dart';
import 'package:pn_pos/src/pos_serial.dart';
import 'package:pn_pos/src/pos_serial_cart.dart';
import 'package:pn_pos/src/pos_split.dart';
import 'package:pn_types/src/pos_serial.dart';
import 'package:pn_types/src/product.dart';
import 'package:test/test.dart';

// Ported from `finnesia-monorepo/apps/web/src/components/pos/pos-serial-cart.test.ts`. Inputs and
// expectations unchanged; `toMatchObject` is a field check, `toEqual` an equality of the freezed
// row (a field the source leaves undefined is null here).

const phone = Product(
  id: 'phone',
  name: 'Samsung A15',
  sellPrice: 1000,
  unitId: 'u',
  serialTracking: SerialTracking.unique,
);
const milk = Product(
  id: 'milk',
  name: 'Susu',
  sellPrice: 1000,
  unitId: 'u',
  serialTracking: SerialTracking.batch,
);
const today = '2026-12-09';

POSSerialNumber n(
  String id,
  String number, {
  String productId = 'phone',
  SerialTracking kind = SerialTracking.unique,
  num quantity = 1,
  String? expiryDate,
}) =>
    POSSerialNumber(
      serialNumberId: id,
      productId: productId,
      number: number,
      kind: kind,
      quantity: quantity,
      expiryDate: expiryDate,
    );

final numbers = [
  n('s1', 'IMEI-1'),
  n('s2', 'IMEI-2'),
  n('s3', 'IMEI-3'),
  n('l1', 'LOT-LATE',
      productId: 'milk',
      kind: SerialTracking.batch,
      quantity: 10,
      expiryDate: '2027-06-30'),
  n('l2', 'LOT-SOON',
      productId: 'milk',
      kind: SerialTracking.batch,
      quantity: 2,
      expiryDate: '2027-01-31'),
  n('l3', 'LOT-OLD',
      productId: 'milk',
      kind: SerialTracking.batch,
      quantity: 5,
      expiryDate: '2026-11-30'),
];

CartSerial s(
  String number, [
  num quantity = 1,
  String? expiryDate,
  String? serialNumberId,
]) =>
    CartSerial(
      number: number,
      quantity: quantity,
      expiryDate: expiryDate,
      serialNumberId: serialNumberId,
    );

void main() {
  group('serialOptionsFor', () {
    test('leaves out the IMEIs another line or a held basket holds', () {
      final lines = [
        const CartLine(id: 'a', product: phone, qty: 1, serials: []),
        CartLine(
          id: 'b',
          product: phone,
          qty: 1,
          note: 'kado',
          serials: [s('imei-1')],
        ),
      ];
      final options = serialOptionsFor(
        lines[0],
        lines,
        numbers,
        const [TakenSerial(productId: 'phone', number: 'IMEI-2', quantity: 1)],
        today,
      );
      expect([for (final o in options) o.number], ['IMEI-3']);
    });

    test('offers what is left of a lot and marks one past its date', () {
      final lines = [
        const CartLine(id: 'a', product: milk, qty: 1),
        CartLine(
          id: 'b',
          product: milk,
          qty: 3,
          note: 'x',
          serials: [s('LOT-LATE', 3)],
        ),
      ];
      final options =
          serialOptionsFor(lines[0], lines, numbers, const [], today);
      expect(
        [for (final o in options) (o.number, o.quantity, o.expired)],
        [('LOT-LATE', 7, false), ('LOT-SOON', 2, false), ('LOT-OLD', 5, true)],
      );
    });
  });

  group('resolveSerialNumber', () {
    const line = CartLine(id: 'a', product: phone, qty: 1, serials: []);

    SerialResolve resolve(
      String number, {
      List<CartLine> lines = const [line],
      List<TakenSerial> taken = const [],
      bool offline = false,
      POSSerialNumber? online,
    }) =>
        resolveSerialNumber(
          number: number,
          line: line,
          lines: lines,
          numbers: numbers,
          taken: taken,
          today: today,
          offline: offline,
          online: online,
        );

    test('takes a number on hand, whatever its case', () {
      expect(
        resolve(' imei-2 '),
        const SerialResolve.ok(
          SerialDialogRow(
            number: 'IMEI-2',
            quantity: 1,
            available: 1,
            expired: false,
          ),
        ),
      );
    });

    test('says where an IMEI already is', () {
      final other = CartLine(
        id: 'b',
        product: phone,
        qty: 1,
        note: 'x',
        serials: [s('IMEI-1')],
      );
      expect(
        resolve('IMEI-1', lines: [line, other]),
        const SerialResolve.refused(SerialResolveReason.cart),
      );
      expect(
        resolve(
          'imei-3',
          taken: const [
            TakenSerial(productId: 'phone', number: 'IMEI-3', quantity: 1),
          ],
        ),
        const SerialResolve.refused(SerialResolveReason.held),
      );
    });

    test(
        'takes the server answer while online, and refuses a number nobody holds',
        () {
      final ok = resolve('NEW-9', online: n('s9', 'NEW-9'));
      expect(ok, isA<SerialResolveOk>());
      expect((ok as SerialResolveOk).row.number, 'NEW-9');
      expect(
        resolve('NEW-9', online: n('s9', 'NEW-9', productId: 'other')),
        const SerialResolve.refused(SerialResolveReason.notAvailable),
      );
      expect(
        resolve('NEW-9'),
        const SerialResolve.refused(SerialResolveReason.notAvailable),
      );
    });

    test('takes an unknown number offline, marked unseen', () {
      expect(
        resolve(' NEW-9 ', offline: true),
        const SerialResolve.ok(
          SerialDialogRow(number: 'NEW-9', quantity: 1, unseen: true),
        ),
      );
    });
  });

  group('cartSerialsOf', () {
    test(
        'keeps the number id of a number on hand and the unseen mark of one that is not',
        () {
      expect(
        cartSerialsOf(
          const [
            SerialDialogRow(number: 'IMEI-1', quantity: 1),
            SerialDialogRow(number: 'NEW-9', quantity: 1, unseen: true),
          ],
          numbers,
          'phone',
        ),
        const [
          CartSerial(number: 'IMEI-1', quantity: 1, serialNumberId: 's1'),
          CartSerial(number: 'NEW-9', quantity: 1, unseen: true),
        ],
      );
    });
  });

  group('autofillGrownBatchLines', () {
    test(
        'fills the new units of a production line, nearest expiry first, and leaves other lines alone',
        () {
      final before = [
        CartLine(id: 'm', product: milk, qty: 1, serials: [s('LOT-SOON')]),
      ];
      final after = [
        CartLine(id: 'm', product: milk, qty: 4, serials: [s('LOT-SOON')]),
        const CartLine(id: 'p', product: phone, qty: 1),
      ];
      final r =
          autofillGrownBatchLines(before, after, numbers, const [], today);
      expect(r.lines[0].serials, [
        s('LOT-SOON', 2),
        s('LOT-LATE', 2, '2027-06-30', 'l1'),
      ]);
      expect(r.lines[1], after[1]);
      expect(r.short, isEmpty);
    });

    test('says how far the numbers on hand went', () {
      final r = autofillGrownBatchLines(
        const [],
        const [CartLine(id: 'm', product: milk, qty: 20)],
        numbers,
        const [],
        today,
      );
      expect([for (final x in r.short) x.filled], [17]);
    });

    test(
        "fills a bundle's production-number component when the bundle is added or grows",
        () {
      const comps = [
        BundleSerialComponent(
          productId: 'phone',
          name: 'HP',
          tracking: SerialTracking.unique,
          perUnit: 1,
        ),
        BundleSerialComponent(
          productId: 'milk',
          name: 'Susu',
          tracking: SerialTracking.batch,
          perUnit: 2,
        ),
      ];
      const paket =
          Product(id: 'paket', name: 'Paket', sellPrice: 1000, unitId: 'u');
      // Added: the components came with the recipe, nothing was there before.
      final added = autofillGrownBatchLines(
        const [],
        const [
          CartLine(id: 'b', product: paket, qty: 1, bundleComponents: comps),
        ],
        numbers,
        const [],
        today,
      );
      expect(added.lines[0].componentSerials, {
        'milk': [s('LOT-SOON', 2, '2027-01-31', 'l2')],
      });
      // Grown to 2 bundles: two more units, and the lot a plain milk line holds is not offered
      // twice.
      final before = [
        ...added.lines,
        CartLine(id: 'm', product: milk, qty: 1, serials: [s('LOT-LATE', 9)]),
      ];
      final after = [
        for (final l in before) l.id == 'b' ? l.copyWith(qty: 2) : l,
      ];
      final grown =
          autofillGrownBatchLines(before, after, numbers, const [], today);
      expect(grown.lines[0].componentSerials!['milk'], [
        s('LOT-SOON', 2, '2027-01-31', 'l2'),
        s('LOT-LATE', 1, '2027-06-30', 'l1'),
        // An expired lot comes last, only when nothing else is left.
        s('LOT-OLD', 1, '2026-11-30', 'l3'),
      ]);
      expect(grown.short, isEmpty);
      // Five bundles need ten; the lots hold 17 and the plain line keeps 9, so only 8 can go in
      // and the cashier hears how far it went.
      final more = autofillGrownBatchLines(
        grown.lines,
        [for (final l in grown.lines) l.id == 'b' ? l.copyWith(qty: 5) : l],
        numbers,
        const [],
        today,
      );
      expect(
        [for (final x in more.short) (x.line.product.name, x.filled)],
        [('Paket · Susu', 8)],
      );
    });

    test('does nothing for a line that went down', () {
      final before = [
        const CartLine(id: 'm', product: milk, qty: 3, serials: []),
      ];
      final after = [
        const CartLine(id: 'm', product: milk, qty: 2, serials: []),
      ];
      expect(
        identical(
          autofillGrownBatchLines(before, after, numbers, const [], today)
              .lines,
          after,
        ),
        isTrue,
      );
    });
  });

  group('picking IMEIs in Pecah Nota and Pindah barang', () {
    final line = CartLine(
      id: 'p',
      product: phone,
      qty: 4,
      serials: [s('A1'), s('A2'), s('A3')],
    );

    test(
        'fits the ticked IMEIs to a new unit count: fewer drops the last ticked, more ticks from the end',
        () {
      expect(fitUniquePick(line, 1, ['A1', 'A3']), ['A1']);
      // One unit has no IMEI, so 2 units can be A1 and that unit.
      expect(fitUniquePick(line, 2, ['A1']), ['A1']);
      expect(fitUniquePick(line, 3, ['A1']), ['A1', 'A3']);
      expect(fitUniquePick(line, 0, ['A1']), isEmpty);
    });

    test(
        'moves the unit count with a ticked IMEI, keeping the units without one already picked',
        () {
      // Records compare lists by identity, so each field is checked on its own.
      void check(
        ({num qty, List<String> numbers}) got,
        num qty,
        List<String> numbers,
      ) {
        expect(got.qty, qty);
        expect(got.numbers, numbers);
      }

      check(toggleUniquePick(line, 0, const [], 'A2'), 1, ['A2']);
      check(toggleUniquePick(line, 2, ['A2'], 'A3'), 3, ['A2', 'A3']);
      check(toggleUniquePick(line, 3, ['A2', 'A3'], 'a2'), 2, ['A3']);
    });
  });

  group('autofillRows', () {
    test('fills the rows the dialog does not cover yet, after the held baskets',
        () {
      const line = CartLine(id: 'm', product: milk, qty: 3);
      final r = autofillRows(
        const [],
        line,
        const [line],
        numbers,
        const [TakenSerial(productId: 'milk', number: 'LOT-SOON', quantity: 2)],
        today,
      );
      expect([for (final row in r.rows) (row.number, row.quantity)],
          [('LOT-LATE', 3)]);
      expect(r.short, 0);
    });
  });

  group('numbers of a line sold by the box', () {
    final phones = CartLine(
      id: 'p',
      product: phone,
      qty: 2,
      unitId: 'dus',
      unitFactor: 2,
      serials: [s('A1'), s('A2'), s('A3'), s('A4')],
    );
    CartLine milkBox(num content, {List<CartSerial>? serials}) => CartLine(
          id: 'm',
          product: milk,
          qty: 1,
          unitId: 'dus',
          unitFactor: content,
          serials: serials,
        );

    test('the pay gate counts the pieces of a box, not the boxes', () {
      final short = phones.copyWith(serials: [s('A1'), s('A2')]);
      expect(serialPayGate([phones], required: true).ok, isTrue);
      expect(serialPayGate([short], required: true).missing, const [
        SerialGateLine(
          lineId: 'p',
          productName: 'Samsung A15',
          filled: 2,
          quantity: 4,
        ),
      ]);
    });

    test(
        'fills a box of a production product to its content and leaves the box as it is',
        () {
      final r = autofillGrownBatchLines(
        const [],
        [milkBox(4)],
        numbers,
        const [],
        today,
      );
      final line = r.lines.single;
      expect((line.qty, line.unitId, line.unitFactor), (1, 'dus', 4));
      expect(
        [for (final s in line.serials!) (s.number, s.quantity)],
        [('LOT-SOON', 2), ('LOT-LATE', 2)],
      );
      expect(r.short, isEmpty);
    });

    test(
        'fills the rest when a line of pieces becomes a line of boxes, and counts what is short in pieces',
        () {
      final held = [s('LOT-SOON')];
      final before = CartLine(id: 'm', product: milk, qty: 1, serials: held);
      final r = autofillGrownBatchLines(
        [before],
        [milkBox(20, serials: held)],
        numbers,
        const [],
        today,
      );
      expect(serialsFilled(r.lines.single.serials), 17);
      expect(r.lines.single.qty, 1);
      expect([for (final x in r.short) (x.filled, x.line.qty)], [(17, 20)]);
    });

    test('fills the dialog of a box to its content', () {
      final line = milkBox(4);
      final r = autofillRows(const [], line, [line], numbers, const [], today);
      expect(
        [for (final row in r.rows) (row.number, row.quantity)],
        [('LOT-SOON', 2), ('LOT-LATE', 2)],
      );
      expect(r.short, 0);
    });

    test('ticks a whole box of IMEIs per box moved', () {
      expect(fitUniquePick(phones, 1, const []), ['A4', 'A3']);
      expect(fitUniquePick(phones, 1, const ['A1']), ['A1', 'A4']);
      expect(fitUniquePick(phones, 1, const ['A1', 'A2', 'A3']), ['A1', 'A2']);
      // Two of the four phones have no IMEI yet: a box can be those.
      final half = phones.copyWith(serials: [s('A1'), s('A2')]);
      expect(fitUniquePick(half, 1, const []), isEmpty);
    });

    test('moves boxes with a ticked IMEI, and swaps an unticked one', () {
      void check(num qty, List<String> picked, String number, num wantQty,
          List<String> want) {
        final got = toggleUniquePick(phones, qty, picked, number);
        expect(got.qty, wantQty);
        expect(got.numbers, want);
      }

      check(0, const [], 'a1', 1, ['A1', 'A4']);
      check(1, const ['A1', 'A4'], 'A4', 1, ['A1', 'A3']);
      check(1, const ['A1', 'A3'], 'A2', 2, ['A1', 'A3', 'A2', 'A4']);
      // Nothing is left to swap with, so a box fewer moves.
      check(2, const ['A1', 'A3', 'A2', 'A4'], 'A3', 1, ['A1', 'A2']);
    });

    test('always hands over a pick the split takes', () {
      num qty = 0;
      var picked = <String>[];
      for (final number in ['A2', 'A4', 'A1', 'A3', 'A2', 'A2']) {
        final next = toggleUniquePick(phones, qty, picked, number);
        qty = next.qty;
        picked = next.numbers;
        final moved = splitLines(
          [phones],
          {'p': qty},
          {'p': SerialPick(numbers: picked)},
        ).picked.firstOrNull?.serials;
        expect(
          [for (final s in moved ?? const <CartSerial>[]) s.number],
          unorderedEquals(picked),
        );
        expect(picked, hasLength(qty * 2));
      }
    });
  });
}
