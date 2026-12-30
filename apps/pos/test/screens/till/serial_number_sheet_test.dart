/*
 * Copyright (c) Portalnesia - All Rights Reserved
 * Unauthorized copying of this file, via any medium is strictly prohibited
 * Proprietary and confidential
 * Written by Putu Aditya <aditya@portalnesia.com>
 */

import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:pn_pos/src/pos_bundle_serial.dart';
import 'package:pn_pos/src/pos_cart.dart';
import 'package:pn_pos/src/pos_serial.dart';
import 'package:pn_types/src/pos_serial.dart';
import 'package:pn_types/src/product.dart';
import 'package:pn_ui/src/theme/tokens.dart';
import 'package:pos/screens/till/serial_number_sheet.dart';

import '../../support/app_harness.dart';

// The number dialog of a till line. The web counterpart is `pos-serial-dialog.tsx` over
// `serial-number-dialog.tsx` (mode out); the rules that decide what is offered and refused are
// `pos_serial_cart_test.dart`'s. What is tested here is the shape (a dialog on a wide window, a
// sheet on a phone that keeps the field and Simpan above the keyboard) and that it draws and
// returns what those rules answer.

const today = '2026-12-12';

Product phone() => const Product(
  id: 'p1',
  name: 'HP Samsung A15',
  unitId: 'unit_1',
  sellPrice: 2000000,
  serialTracking: SerialTracking.unique,
);

Product lot() => const Product(
  id: 'p2',
  name: 'Susu UHT',
  unitId: 'unit_1',
  sellPrice: 15000,
  serialTracking: SerialTracking.batch,
);

POSSerialNumber imei(String number, {String productId = 'p1'}) =>
    POSSerialNumber(
      serialNumberId: 'sn-$number',
      productId: productId,
      number: number,
      kind: SerialTracking.unique,
      quantity: 1,
    );

POSSerialNumber batchLot(String number, num qty, {String? expiry}) =>
    POSSerialNumber(
      serialNumberId: 'sn-$number',
      productId: 'p2',
      number: number,
      kind: SerialTracking.batch,
      quantity: qty,
      expiryDate: expiry,
    );

CartLine phoneLine({num qty = 2, List<CartSerial>? serials}) =>
    CartLine(id: 'l1', product: phone(), qty: qty, serials: serials);

CartLine lotLine({num qty = 5, List<CartSerial>? serials}) =>
    CartLine(id: 'l2', product: lot(), qty: qty, serials: serials);

Finder key(String name) => find.byKey(Key(name));

/// What the dialog resolved to, once it is closed.
class Result {
  List<CartSerial>? value;
  bool closed = false;
}

Future<Result> open(
  WidgetTester tester, {
  required Size size,
  required CartLine line,
  List<POSSerialNumber> numbers = const [],
  List<TakenSerial> taken = const [],
  List<CartLine> others = const [],
  Future<List<POSSerialNumber>> Function(String)? lookup,
  CartLine? sold,
  double textScale = 1,
}) async {
  await tester.useSize(size);
  final result = Result();
  await tester.pumpWidget(
    harness(
      Builder(
        builder: (context) => Scaffold(
          body: Center(
            child: FilledButton(
              key: const Key('open'),
              onPressed: () async {
                result.value = await showSerialNumberDialog(
                  context,
                  line: line,
                  lines: [line, ...others],
                  taken: taken,
                  numbers: numbers,
                  lookup: lookup,
                  today: today,
                  sold: sold,
                );
                result.closed = true;
              },
              child: const Text('open'),
            ),
          ),
        ),
      ),
      textScale: textScale,
    ),
  );
  await tester.tap(key('open'));
  await tester.pumpAndSettle();
  return result;
}

Future<void> typeNumber(WidgetTester tester, String number) async {
  await tester.enterText(key('serial-number-field'), number);
  await tester.tap(key('serial-add'));
  await tester.pumpAndSettle();
}

String counter(WidgetTester tester) =>
    tester.widget<Text>(key('serial-counter')).data!;

void main() {
  group('a line sold in another unit', () {
    CartLine boxes(String box, String base) => CartLine(
      id: 'l1',
      product: phone().copyWith(
        unit: ProductUnit(id: 'unit_1', name: base),
        units: [
          ProductOtherUnit(
            unitId: 'u_box',
            quantity: 40,
            unit: ProductUnit(id: 'u_box', name: box),
          ),
        ],
      ),
      qty: 2,
      unitId: 'u_box',
      unitFactor: 40,
    );

    for (final (name, size) in const [
      ('phone', Size(360, 800)),
      ('tablet portrait', Size(800, 1280)),
      ('tablet landscape', Size(1280, 800)),
    ]) {
      testWidgets('says what it comes to in the own unit: $name', (
        tester,
      ) async {
        final sold = boxes('Dus', 'Bungkus');
        await open(
          tester,
          size: size,
          line: serialView([sold]).single,
          sold: sold,
        );

        expect(find.text('2 Dus = 80 Bungkus'), findsOneWidget);
        expect(counter(tester), 'Terisi 0 dari 80');
      });

      testWidgets('fits long unit names in large text: $name', (tester) async {
        final sold = boxes(
          'Kardus Besar Isi Campuran',
          'Bungkus Plastik Kecil',
        );
        await open(
          tester,
          size: size,
          line: serialView([sold]).single,
          sold: sold,
          textScale: 1.3,
        );

        expect(tester.takeException(), isNull);
        expect(key('serial-unit'), findsOneWidget);
      });
    }

    testWidgets('in its own unit says nothing of it', (tester) async {
      final own = phoneLine();
      await open(
        tester,
        size: const Size(1280, 800),
        line: serialView([own]).single,
        sold: own,
      );

      expect(key('serial-unit'), findsNothing);
    });
  });

  group('where it opens', () {
    testWidgets('a dialog of a fixed width on a wide window', (tester) async {
      await open(tester, size: const Size(1280, 800), line: phoneLine());

      expect(key('serial-dialog'), findsOneWidget);
      expect(find.byType(BottomSheet), findsNothing);
      // Fixed, not the width of its content: the same at one number and at ten.
      final width = tester.getSize(find.byType(SerialNumberSheet)).width;
      expect(width, 560);
      await typeNumber(tester, 'IMEI-1');
      expect(tester.getSize(find.byType(SerialNumberSheet)).width, width);
    });

    testWidgets('narrows on a window narrower than the dialog', (tester) async {
      await open(tester, size: const Size(900, 700), line: phoneLine());

      expect(
        tester.getSize(find.byType(SerialNumberSheet)).width,
        lessThanOrEqualTo(560),
      );
      expect(key('serial-dialog'), findsOneWidget);
    });

    testWidgets('a sheet on a phone', (tester) async {
      await open(tester, size: const Size(400, 800), line: phoneLine());

      expect(find.byType(BottomSheet), findsOneWidget);
      expect(key('serial-dialog'), findsNothing);
      expect(find.byType(SerialNumberSheet), findsOneWidget);
    });

    testWidgets('puts the cursor in the number field', (tester) async {
      await open(tester, size: const Size(1280, 800), line: phoneLine());

      final field = tester.widget<EditableText>(
        find.descendant(
          of: key('serial-number-field'),
          matching: find.byType(EditableText),
        ),
      );
      expect(field.focusNode.hasFocus, isTrue);
    });
  });

  group('with the keyboard open on a phone', () {
    testWidgets('the number field and Simpan stay above the keys', (
      tester,
    ) async {
      await open(
        tester,
        size: const Size(400, 800),
        line: phoneLine(qty: 3),
        numbers: [for (var i = 0; i < 12; i++) imei('3567890123456$i')],
      );
      tester.view.viewInsets = const FakeViewPadding(bottom: 300);
      addTearDown(tester.view.resetViewInsets);
      await tester.pumpAndSettle();

      const keysTop = 800.0 - 300;
      expect(
        tester.getRect(key('serial-number-field')).bottom,
        lessThan(keysTop),
      );
      expect(
        tester.getRect(key('serial-save')).bottom,
        lessThanOrEqualTo(keysTop),
      );
      expect(tester.getRect(key('serial-save')).top, greaterThan(0));
    });

    testWidgets(
      'the controls beside each other are as tall as a touch target',
      (tester) async {
        await open(tester, size: const Size(400, 800), line: phoneLine());

        expect(tester.getSize(key('serial-add')).height, PnTouch.primary);
        expect(tester.getSize(key('serial-save')).height, PnTouch.primary);
        expect(tester.getSize(key('serial-cancel')).height, PnTouch.primary);
        expect(
          tester.getSize(key('serial-number-field')).height,
          PnTouch.primary,
        );
      },
    );
  });

  group('an IMEI line', () {
    testWidgets('lists what the line holds and counts it', (tester) async {
      await open(
        tester,
        size: const Size(1280, 800),
        line: phoneLine(serials: const [CartSerial(number: 'A1')]),
        numbers: [imei('A1'), imei('A2')],
      );

      expect(key('serial-row-A1'), findsOneWidget);
      expect(counter(tester), 'Terisi 1 dari 2');
      // A1 is listed already, so it is not offered a second time; A2 is.
      expect(key('serial-option-A1'), findsNothing);
      expect(key('serial-option-A2'), findsOneWidget);
    });

    testWidgets('picking an option adds it and Simpan returns the numbers', (
      tester,
    ) async {
      final result = await open(
        tester,
        size: const Size(1280, 800),
        line: phoneLine(),
        numbers: [imei('A1'), imei('A2')],
      );

      await tester.tap(key('serial-option-A2'));
      await tester.pumpAndSettle();
      expect(counter(tester), 'Terisi 1 dari 2');
      await tester.tap(key('serial-save'));
      await tester.pumpAndSettle();

      expect(result.value?.map((s) => s.number), ['A2']);
      expect(result.value?.single.serialNumberId, 'sn-A2');
    });

    testWidgets('closing without Simpan resolves to null', (tester) async {
      final result = await open(
        tester,
        size: const Size(1280, 800),
        line: phoneLine(),
        numbers: [imei('A1')],
      );

      await tester.tap(key('serial-option-A1'));
      await tester.pumpAndSettle();
      await tester.tap(key('serial-cancel'));
      await tester.pumpAndSettle();

      expect(result.closed, isTrue);
      expect(result.value, isNull);
    });

    testWidgets('a typed number on hand is taken, the field is emptied', (
      tester,
    ) async {
      await open(
        tester,
        size: const Size(1280, 800),
        line: phoneLine(),
        numbers: [imei('A1')],
      );

      await typeNumber(tester, 'a1');

      expect(key('serial-row-A1'), findsOneWidget);
      expect(
        tester.widget<TextField>(key('serial-number-field')).controller!.text,
        '',
      );
    });

    testWidgets('an IMEI of another line of the cart is refused, naming it', (
      tester,
    ) async {
      await open(
        tester,
        size: const Size(1280, 800),
        line: phoneLine(),
        numbers: [imei('A1')],
        others: [
          CartLine(
            id: 'l9',
            product: phone(),
            qty: 1,
            serials: const [CartSerial(number: 'A1')],
          ),
        ],
      );

      await typeNumber(tester, 'A1');

      expect(
        tester.widget<Text>(key('serial-message')).data,
        'Nomor A1 sudah ada di keranjang ini.',
      );
      expect(key('serial-row-A1'), findsNothing);
    });

    testWidgets('an IMEI in a held basket is refused with that reason', (
      tester,
    ) async {
      await open(
        tester,
        size: const Size(1280, 800),
        line: phoneLine(),
        numbers: [imei('A1')],
        taken: const [TakenSerial(productId: 'p1', number: 'A1', quantity: 1)],
      );

      await typeNumber(tester, 'A1');

      expect(
        tester.widget<Text>(key('serial-message')).data,
        contains('transaksi yang ditahan'),
      );
    });

    testWidgets('a number the server does not know is refused while online', (
      tester,
    ) async {
      await open(
        tester,
        size: const Size(1280, 800),
        line: phoneLine(),
        lookup: (_) async => const [],
      );

      await typeNumber(tester, 'ZZ9');

      expect(
        tester.widget<Text>(key('serial-message')).data,
        startsWith('Nomor ZZ9 tidak ada di stok outlet ini'),
      );
    });

    testWidgets('a number the server finds is taken', (tester) async {
      await open(
        tester,
        size: const Size(1280, 800),
        line: phoneLine(),
        lookup: (code) async => [imei(code)],
      );

      await typeNumber(tester, 'NEW1');

      expect(key('serial-row-NEW1'), findsOneWidget);
    });

    testWidgets('offline, an unknown number is taken marked unseen', (
      tester,
    ) async {
      final result = await open(
        tester,
        size: const Size(1280, 800),
        line: phoneLine(),
      );

      await typeNumber(tester, 'X7');

      expect(find.textContaining('Belum terlihat di stok perangkat'), findsOne);
      await tester.tap(key('serial-save'));
      await tester.pumpAndSettle();
      expect(result.value?.single.unseen, isTrue);
    });

    testWidgets(
      'a lookup that fails on the way is taken like an offline scan',
      (tester) async {
        await open(
          tester,
          size: const Size(1280, 800),
          line: phoneLine(),
          lookup: (_) async => throw Exception('connection dropped'),
        );

        await typeNumber(tester, 'X7');

        expect(key('serial-row-X7'), findsOneWidget);
      },
    );

    testWidgets('more numbers than units is refused and nothing is added', (
      tester,
    ) async {
      await open(
        tester,
        size: const Size(1280, 800),
        line: phoneLine(qty: 1, serials: const [CartSerial(number: 'A1')]),
        numbers: [imei('A1'), imei('A2')],
      );

      await tester.tap(key('serial-option-A2'));
      await tester.pumpAndSettle();

      expect(
        tester.widget<Text>(key('serial-message')).data,
        'Nomor A2 melebihi jumlah barang di baris ini.',
      );
      expect(key('serial-row-A2'), findsNothing);
    });

    testWidgets('the same IMEI typed twice is listed once, with the reason', (
      tester,
    ) async {
      await open(
        tester,
        size: const Size(1280, 800),
        line: phoneLine(),
        numbers: [imei('A1')],
      );

      await typeNumber(tester, 'A1');
      await typeNumber(tester, 'a1');

      expect(counter(tester), 'Terisi 1 dari 2');
      expect(
        tester.widget<Text>(key('serial-message')).data,
        'Nomor A1 sudah ada di keranjang ini.',
      );
    });

    testWidgets('removing a number takes it off the list', (tester) async {
      await open(
        tester,
        size: const Size(1280, 800),
        line: phoneLine(serials: const [CartSerial(number: 'A1')]),
        numbers: [imei('A1')],
      );

      await tester.tap(key('serial-remove-A1'));
      await tester.pumpAndSettle();

      expect(key('serial-row-A1'), findsNothing);
      expect(key('serial-empty'), findsOneWidget);
      expect(find.byTooltip('Hapus nomor A1'), findsNothing);
    });

    testWidgets('the search narrows what is offered', (tester) async {
      await open(
        tester,
        size: const Size(1280, 800),
        line: phoneLine(),
        numbers: [imei('AAA1'), imei('BBB2')],
      );

      await tester.enterText(key('serial-search'), 'bbb');
      await tester.pump();

      expect(key('serial-option-AAA1'), findsNothing);
      expect(key('serial-option-BBB2'), findsOneWidget);

      await tester.enterText(key('serial-search'), 'nothing');
      await tester.pump();
      expect(key('serial-search-empty'), findsOneWidget);
    });

    testWidgets('has no autofill button', (tester) async {
      await open(tester, size: const Size(1280, 800), line: phoneLine());

      expect(key('serial-autofill'), findsNothing);
    });
  });

  group('a production number line', () {
    testWidgets('a lot is offered with what is left of it and its expiry', (
      tester,
    ) async {
      await open(
        tester,
        size: const Size(1280, 800),
        line: lotLine(),
        numbers: [batchLot('LOT-1', 8, expiry: '2027-01-31')],
      );

      expect(find.text('Sisa 8 · 31-01-2027'), findsOneWidget);
    });

    testWidgets('picking a lot takes the units still open, at most its stock', (
      tester,
    ) async {
      await open(
        tester,
        size: const Size(1280, 800),
        line: lotLine(qty: 5),
        numbers: [batchLot('LOT-1', 3), batchLot('LOT-2', 8)],
      );

      await tester.tap(key('serial-option-LOT-1'));
      await tester.pumpAndSettle();
      expect(counter(tester), 'Terisi 3 dari 5');
      await tester.tap(key('serial-option-LOT-2'));
      await tester.pumpAndSettle();
      expect(counter(tester), 'Terisi 5 dari 5');
    });

    testWidgets('a lot past its date is marked expired but can be taken', (
      tester,
    ) async {
      await open(
        tester,
        size: const Size(1280, 800),
        line: lotLine(qty: 1),
        numbers: [batchLot('OLD', 4, expiry: '2026-01-01')],
      );

      expect(find.textContaining('Kedaluwarsa'), findsOneWidget);
      await tester.tap(key('serial-option-OLD'));
      await tester.pumpAndSettle();
      expect(key('serial-row-OLD'), findsOneWidget);
    });

    testWidgets('the quantity of a lot is edited in its row', (tester) async {
      final result = await open(
        tester,
        size: const Size(1280, 800),
        line: lotLine(qty: 5),
        numbers: [batchLot('LOT-1', 8)],
      );

      await tester.tap(key('serial-option-LOT-1'));
      await tester.pumpAndSettle();
      await tester.enterText(key('serial-qty-LOT-1'), '2');
      await tester.pump();
      expect(counter(tester), 'Terisi 2 dari 5');
      await tester.tap(key('serial-save'));
      await tester.pumpAndSettle();

      expect(result.value?.single.quantity, 2);
    });

    testWidgets('a lot left at 0 cannot be saved, and says which', (
      tester,
    ) async {
      await open(
        tester,
        size: const Size(1280, 800),
        line: lotLine(qty: 5),
        numbers: [batchLot('LOT-1', 8)],
      );

      await tester.tap(key('serial-option-LOT-1'));
      await tester.pumpAndSettle();
      await tester.enterText(key('serial-qty-LOT-1'), '0');
      await tester.pump();

      expect(
        tester.widget<Text>(key('serial-zero')).data,
        'Kuantitas nomor LOT-1 masih 0. Isi jumlahnya, atau hapus nomornya.',
      );
      expect(tester.widget<FilledButton>(key('serial-save')).onPressed, isNull);
    });

    testWidgets('autofill takes the nearest expiry first', (tester) async {
      await open(
        tester,
        size: const Size(1280, 800),
        line: lotLine(qty: 4),
        numbers: [
          batchLot('LATE', 10, expiry: '2027-06-30'),
          batchLot('SOON', 3, expiry: '2027-01-31'),
        ],
      );

      await tester.tap(key('serial-autofill'));
      await tester.pumpAndSettle();

      expect(key('serial-row-SOON'), findsOneWidget);
      expect(key('serial-row-LATE'), findsOneWidget);
      expect(counter(tester), 'Terisi 4 dari 4');
    });

    testWidgets('autofill that cannot cover the line says how far it got', (
      tester,
    ) async {
      await open(
        tester,
        size: const Size(1280, 800),
        line: lotLine(qty: 5),
        numbers: [batchLot('ONLY', 2)],
      );

      await tester.tap(key('serial-autofill'));
      await tester.pumpAndSettle();

      expect(
        tester.widget<Text>(key('serial-message')).data,
        startsWith(
          'Stok nomor produksi Susu UHT di perangkat hanya cukup '
          'untuk 2 dari 5.',
        ),
      );
    });
  });

  // KONTRAK-POS-FLUTTER §10: figures in the dialog are written as the web's `formatCount` writes
  // them, in the number locale of the till (`posNumberLocale`), not as JavaScript's `toString`.
  group('figures', () {
    testWidgets('a part of a unit and thousands read the Indonesian way', (
      tester,
    ) async {
      await open(
        tester,
        size: const Size(1280, 800),
        line: lotLine(qty: 2.5),
        numbers: [batchLot('LOT-1', 1500.5)],
      );

      expect(counter(tester), 'Terisi 0 dari 2,5');
      expect(
        find.descendant(
          of: key('serial-option-LOT-1'),
          matching: find.textContaining('1.500,5'),
        ),
        findsOneWidget,
      );

      await tester.tap(key('serial-autofill'));
      await tester.pumpAndSettle();
      expect(counter(tester), 'Terisi 2,5 dari 2,5');
      // The field is typed into, so it carries no thousands separator to misread.
      expect(
        tester
            .widget<EditableText>(
              find.descendant(
                of: key('serial-qty-LOT-1'),
                matching: find.byType(EditableText),
              ),
            )
            .controller
            .text,
        '2,5',
      );
    });

    testWidgets('a lot of a thousand or more is typed without separators', (
      tester,
    ) async {
      await open(
        tester,
        size: const Size(1280, 800),
        line: lotLine(qty: 1200),
        numbers: [batchLot('LOT-1', 5000)],
      );

      await tester.tap(key('serial-autofill'));
      await tester.pumpAndSettle();

      expect(counter(tester), 'Terisi 1.200 dari 1.200');
      expect(
        tester
            .widget<EditableText>(
              find.descendant(
                of: key('serial-qty-LOT-1'),
                matching: find.byType(EditableText),
              ),
            )
            .controller
            .text,
        '1200',
      );
    });
  });
}
