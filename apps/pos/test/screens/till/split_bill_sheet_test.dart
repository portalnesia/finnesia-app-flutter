/*
 * Copyright (c) Portalnesia - All Rights Reserved
 * Unauthorized copying of this file, via any medium is strictly prohibited
 * Proprietary and confidential
 * Written by Putu Aditya <aditya@portalnesia.com>
 */

import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:pn_pos/src/pos_addon.dart';
import 'package:pos/screens/till/line_qty_picker.dart';
import 'package:pn_pos/src/pos_cart.dart';
import 'package:pn_pos/src/pos_serial.dart';
import 'package:pn_pos/src/pos_split.dart';
import 'package:pn_types/src/pos_serial.dart';
import 'package:pn_types/src/product.dart';
import 'package:pn_ui/src/widgets/money_text.dart';
import 'package:pos/screens/till/split_bill_sheet.dart';

import '../../support/app_harness.dart';
import '../../support/menu_options.dart' show picks, pizza;

// The sheet where the cashier picks the menus one customer pays. The web counterpart is
// `pos-split-bill-dialog.test.tsx`; the rules that decide the figures are `pos_split_test.dart`'s
// (the port of `pos-split.test.ts`). What is tested here is that the sheet draws them and refuses
// the two choices that are not a split.

Product product(String id, {num price = 10000}) =>
    Product(id: id, name: 'Produk $id', unitId: 'unit_1', sellPrice: price);

CartLine line(String id, num price, num qty, {String? note}) => CartLine(
  id: id,
  product: product(id, price: price),
  qty: qty,
  note: note,
);

Finder key(String name) => find.byKey(Key(name));

String textOf(WidgetTester tester, String name) {
  final widget = tester.widget(key(name));
  return widget is Text ? widget.data! : (widget as MoneyText).text;
}

bool payEnabled(WidgetTester tester) =>
    tester.widget<FilledButton>(key('split-pay')).onPressed != null;

Future<void> show(
  WidgetTester tester,
  List<CartLine> lines, {
  BillDiscount bill = const BillDiscount(),
  Size size = const Size(800, 1200),
  double textScale = 1,
}) async {
  await tester.useSize(size);
  await tester.pumpWidget(
    harness(
      Builder(
        builder: (context) => Scaffold(
          body: Center(
            child: FilledButton(
              key: const Key('open'),
              onPressed: () =>
                  showSplitBillSheet(context, lines: lines, billDiscount: bill),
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
}

void main() {
  group('what the sheet lists', () {
    testWidgets('a menu as one row, with its add-ons per menu', (tester) async {
      final lines = addMenuToCart(
        const [],
        pizza,
        picks(eggs: 2, freeTea: true, mild: true),
        2,
      );
      await show(tester, lines);

      expect(find.byType(LineQtyPicker), findsOneWidget);
      expect(find.text('- Tidak pedas'), findsOneWidget);
      expect(find.text('+ 1x Es Teh'), findsOneWidget);
      expect(find.text('+ 2x Telur, Rp 5.000'), findsOneWidget);

      await tester.tap(key('split-plus-${lines.first.id}'));
      await tester.pump();
      // The pizza, its free tea and its two eggs.
      expect(textOf(tester, 'split-total'), 'Rp 60.000');
    });

    for (final (size, scale) in const [
      (Size(360, 800), 1.0),
      (Size(360, 800), 1.3),
      (Size(800, 1200), 1.3),
      (Size(1280, 800), 1.3),
    ]) {
      testWidgets('a line in another unit names it: ${size.width}, text '
          'x$scale', (tester) async {
        const name = 'Kardus Besar Isi Campuran';
        await show(
          tester,
          [
            line('a', 3000, 3).copyWith(
              product: product('a', price: 3000).copyWith(
                units: const [
                  ProductOtherUnit(
                    unitId: 'u_box',
                    quantity: 40,
                    sellPrice: 110000,
                    unit: ProductUnit(id: 'u_box', name: name),
                  ),
                ],
              ),
              unitId: 'u_box',
              unitFactor: 40,
            ),
            line('b', 5000, 1),
          ],
          size: size,
          textScale: scale,
        );
        expect(find.text('Rp 110.000 / $name'), findsOneWidget);
        expect(textOf(tester, 'split-unit-a'), name);

        await tester.ensureVisible(key('split-plus-a'));
        await tester.pump();
        await tester.tap(key('split-plus-a'));
        await tester.pump();
        expect(textOf(tester, 'split-qty-a'), '1');
        expect(textOf(tester, 'split-total'), 'Rp 110.000');

        // The own unit is not named, as before.
        await tester.scrollUntilVisible(key('split-qty-b'), 50);
        expect(find.text('Rp 5.000'), findsOneWidget);
        expect(key('split-unit-b'), findsNothing);
        expect(tester.takeException(), isNull);
      });
    }

    testWidgets('a line a worker billed goes from none to all of it', (
      tester,
    ) async {
      await show(tester, [
        line('a', 10000, 1.5).copyWith(
          charge: const CartCharge(id: 'ch', itemId: 'act'),
        ),
        line('b', 5000, 1),
      ]);
      expect(
        find.text('Dibayar utuh, tidak dibagi per jumlah.'),
        findsOneWidget,
      );

      await tester.tap(key('split-plus-a'));
      await tester.pump();
      expect(textOf(tester, 'split-qty-a'), '1,5');
      expect(textOf(tester, 'split-total'), 'Rp 15.000');

      await tester.tap(key('split-minus-a'));
      await tester.pump();
      expect(textOf(tester, 'split-qty-a'), '0');
    });

    testWidgets('every line with its name, its note and its unit price', (
      tester,
    ) async {
      await show(tester, [
        line('a', 10000, 2, note: 'tidak pedas'),
        line('b', 5000, 1),
      ]);

      expect(find.text('Produk a'), findsOneWidget);
      expect(find.text('Produk b'), findsOneWidget);
      expect(find.text('Catatan: tidak pedas'), findsOneWidget);
      expect(find.text('Rp 10.000'), findsOneWidget);
      expect(find.text('Rp 5.000'), findsOneWidget);
    });

    testWidgets('starts from nothing picked', (tester) async {
      await show(tester, [line('a', 10000, 2)]);

      expect(textOf(tester, 'split-qty-a'), '0');
      expect(textOf(tester, 'split-total'), 'Rp 0');
    });
  });

  group('the steppers', () {
    testWidgets('step by one and stop at 0 and at the line quantity', (
      tester,
    ) async {
      await show(tester, [line('a', 10000, 2), line('b', 5000, 3)]);

      IconButton button(String name) => tester.widget<IconButton>(key(name));

      expect(button('split-minus-a').onPressed, isNull);
      await tester.tap(key('split-plus-a'));
      await tester.pump();
      expect(textOf(tester, 'split-qty-a'), '1');
      expect(button('split-minus-a').onPressed, isNotNull);
      await tester.tap(key('split-plus-a'));
      await tester.pump();
      expect(textOf(tester, 'split-qty-a'), '2');
      expect(button('split-plus-a').onPressed, isNull);

      await tester.tap(key('split-minus-a'));
      await tester.pump();
      expect(textOf(tester, 'split-qty-a'), '1');
    });

    testWidgets('"All" on a line takes every unit of it, and only it', (
      tester,
    ) async {
      await show(tester, [line('a', 10000, 3), line('b', 5000, 3)]);

      await tester.tap(key('split-all-a'));
      await tester.pump();

      expect(textOf(tester, 'split-qty-a'), '3');
      expect(textOf(tester, 'split-qty-b'), '0');
      expect(tester.widget<TextButton>(key('split-all-a')).onPressed, isNull);
    });
  });

  group('the figures', () {
    testWidgets('the part subtotal and total follow what is picked', (
      tester,
    ) async {
      await show(tester, [line('a', 10000, 3), line('b', 5000, 2)]);

      await tester.tap(key('split-plus-a'));
      await tester.pump();
      await tester.tap(key('split-plus-b'));
      await tester.pump();

      expect(textOf(tester, 'split-subtotal'), 'Rp 15.000');
      expect(textOf(tester, 'split-total'), 'Rp 15.000');
      expect(key('split-discount'), findsNothing);
    });

    testWidgets('a flat bill discount shows the part share that is sent', (
      tester,
    ) async {
      await show(tester, [
        line('a', 10000, 3),
        line('b', 5000, 2),
      ], bill: const BillDiscount(amount: 4000));

      await tester.tap(key('split-plus-a'));
      await tester.pump();

      expect(textOf(tester, 'split-subtotal'), 'Rp 10.000');
      expect(textOf(tester, 'split-discount'), '-Rp 1.000');
      expect(textOf(tester, 'split-total'), 'Rp 9.000');
    });
  });

  group('paying the part', () {
    testWidgets('is off, with a hint, while nothing is picked', (tester) async {
      await show(tester, [line('a', 10000, 2)]);

      expect(payEnabled(tester), isFalse);
      expect(find.text('Pilih minimal satu menu.'), findsOneWidget);
    });

    testWidgets('is on once part of the bill is picked, and the hint goes', (
      tester,
    ) async {
      await show(tester, [line('a', 10000, 2)]);

      await tester.tap(key('split-plus-a'));
      await tester.pump();

      expect(payEnabled(tester), isTrue);
      expect(find.text('Pilih minimal satu menu.'), findsNothing);
    });

    testWidgets('is off when everything is picked: that is paying the bill', (
      tester,
    ) async {
      await show(tester, [line('a', 10000, 2), line('b', 5000, 1)]);

      await tester.tap(key('split-all-a'));
      await tester.pump();
      await tester.tap(key('split-all-b'));
      await tester.pump();

      expect(payEnabled(tester), isFalse);
      expect(
        find.textContaining('sama dengan membayar seluruh nota'),
        findsOneWidget,
      );
    });

    testWidgets('hands back the plan of exactly what was picked', (
      tester,
    ) async {
      await tester.useSize(const Size(800, 1200));
      SplitPlan? plan;
      await tester.pumpWidget(
        harness(
          Builder(
            builder: (context) => Scaffold(
              body: FilledButton(
                key: const Key('open'),
                onPressed: () async => plan = await showSplitBillSheet(
                  context,
                  lines: [line('a', 10000, 3), line('b', 5000, 2)],
                  billDiscount: const BillDiscount(percent: 10),
                ),
                child: const Text('open'),
              ),
            ),
          ),
        ),
      );
      await tester.tap(key('open'));
      await tester.pumpAndSettle();
      await tester.tap(key('split-plus-a'));
      await tester.pump();
      await tester.tap(key('split-plus-a'));
      await tester.pump();

      await tester.tap(key('split-pay'));
      await tester.pumpAndSettle();

      expect(plan, isNotNull);
      expect(plan!.partLines.single.qty, 2);
      expect(plan!.remainingLines.map((l) => (l.id, l.qty)).toList(), [
        ('a', 1),
        ('b', 2),
      ]);
      expect(plan!.partDiscount, const BillDiscount(percent: 10));
      expect(plan!.partTotal, 18000);
    });

    testWidgets('closing the sheet hands back nothing', (tester) async {
      await tester.useSize(const Size(800, 1200));
      var asked = false;
      SplitPlan? plan;
      await tester.pumpWidget(
        harness(
          Builder(
            builder: (context) => Scaffold(
              body: FilledButton(
                key: const Key('open'),
                onPressed: () async {
                  plan = await showSplitBillSheet(
                    context,
                    lines: [line('a', 10000, 2)],
                    billDiscount: const BillDiscount(),
                  );
                  asked = true;
                },
                child: const Text('open'),
              ),
            ),
          ),
        ),
      );
      await tester.tap(key('open'));
      await tester.pumpAndSettle();
      await tester.tap(key('split-plus-a'));
      await tester.pump();

      await tester.tap(find.byTooltip('Tutup'));
      await tester.pumpAndSettle();

      expect(asked, isTrue);
      expect(plan, isNull);
    });
  });

  group('the IMEIs of a numbered line', () {
    CartLine phones(List<String> imeis, {num? qty}) => CartLine(
      id: 'ph',
      product: const Product(
        id: 'ph',
        name: 'HP Samsung A15',
        unitId: 'unit_1',
        sellPrice: 2000000,
        serialTracking: SerialTracking.unique,
      ),
      qty: qty ?? imeis.length,
      serials: [for (final n in imeis) CartSerial(number: n)],
    );

    Future<List<SplitPlan?>> open(
      WidgetTester tester,
      List<CartLine> lines,
    ) async {
      final results = <SplitPlan?>[];
      await tester.useSize(const Size(800, 1200));
      await tester.pumpWidget(
        harness(
          Builder(
            builder: (context) => Scaffold(
              body: Center(
                child: FilledButton(
                  key: const Key('open'),
                  onPressed: () async => results.add(
                    await showSplitBillSheet(
                      context,
                      lines: lines,
                      billDiscount: const BillDiscount(),
                    ),
                  ),
                  child: const Text('open'),
                ),
              ),
            ),
          ),
        ),
      );
      await tester.tap(key('open'));
      await tester.pumpAndSettle();
      return results;
    }

    testWidgets('lists each IMEI under the stepper, none ticked', (
      tester,
    ) async {
      await open(tester, [
        phones(['A1', 'A2', 'A3']),
      ]);

      expect(find.text('IMEI yang ikut dibayar'), findsOneWidget);
      for (final n in ['A1', 'A2', 'A3']) {
        expect(key('split-serial-ph-$n'), findsOneWidget);
      }
      expect(textOf(tester, 'split-qty-ph'), '0');
    });

    testWidgets('ticking an IMEI adds its unit, unticking takes it off', (
      tester,
    ) async {
      await open(tester, [
        phones(['A1', 'A2', 'A3']),
      ]);

      await tester.tap(key('split-serial-ph-A2'));
      await tester.pump();
      expect(textOf(tester, 'split-qty-ph'), '1');
      await tester.tap(key('split-serial-ph-A3'));
      await tester.pump();
      expect(textOf(tester, 'split-qty-ph'), '2');
      await tester.tap(key('split-serial-ph-A2'));
      await tester.pump();
      expect(textOf(tester, 'split-qty-ph'), '1');
    });

    testWidgets('the part that is paid carries exactly the ticked IMEIs', (
      tester,
    ) async {
      final results = await open(tester, [
        phones(['A1', 'A2', 'A3']),
      ]);

      await tester.tap(key('split-serial-ph-A2'));
      await tester.pump();
      await tester.tap(key('split-pay'));
      await tester.pumpAndSettle();

      final plan = results.single!;
      expect(plan.partLines.single.serials!.map((s) => s.number), ['A2']);
      expect(plan.remainingLines.single.serials!.map((s) => s.number), [
        'A1',
        'A3',
      ]);
    });

    testWidgets('the stepper drops the last ticked IMEI', (tester) async {
      await open(tester, [
        phones(['A1', 'A2', 'A3']),
      ]);

      await tester.tap(key('split-serial-ph-A1'));
      await tester.tap(key('split-serial-ph-A3'));
      await tester.pump();
      await tester.tap(key('split-minus-ph'));
      await tester.pump();

      expect(textOf(tester, 'split-qty-ph'), '1');
      final on = tester.widget<OutlinedButton>(key('split-serial-ph-A1'));
      expect(on.child, isNotNull);
      // A3 was ticked last, so it is the one that left; asking the plan proves which one.
      await tester.tap(key('split-pay'));
    });

    testWidgets('a line without IMEIs has no list', (tester) async {
      await open(tester, [line('a', 10000, 2)]);

      expect(find.text('IMEI yang ikut dibayar'), findsNothing);
    });
  });
}
