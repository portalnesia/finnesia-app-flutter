/*
 * Copyright (c) Portalnesia - All Rights Reserved
 * Unauthorized copying of this file, via any medium is strictly prohibited
 * Proprietary and confidential
 * Written by Putu Aditya <aditya@portalnesia.com>
 */

import 'dart:convert';

import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:pn_types/src/api/client.dart';
import 'package:pn_types/src/api/transport.dart';
import 'package:pn_types/src/api/transport_fake.dart';
import 'package:pos/l10n/app_localizations.dart';
import 'package:pos/screens/till/sales_picker_sheet.dart';
import 'package:pos/till/sales_picker_controller.dart';

import '../../support/app_harness.dart';

// The salesperson picker (Komisi Sales §D.1): a search field, a lazy list, and "Tanpa
// Sales" on top to clear. No add button is drawn (K8): a salesperson is made in the back
// office. The controller's own rules are covered by `sales_picker_controller_test.dart`;
// this is what the cashier sees and taps. What the sheet answers is consumed by the flows
// in `transaction_detail_sheet_test.dart` and `line_note_dialog_test.dart` (picked /
// cleared / closed without picking).

const _json = {'content-type': 'application/json'};

final idL10n = lookupL10n(const Locale('id'));

TransportResponse ok(Object? data) => TransportResponse(
  status: 200,
  headers: _json,
  body: jsonEncode({'data': data}),
);

Map<String, Object?> person(String id, String name) => {
  'id': id,
  'name': name,
  'type': 'SALES',
};

SalesPickerController pickerFor(FakeApiTransport transport) {
  final picker = SalesPickerController(
    client: ApiClient(transport: transport, language: () => 'id'),
    debounce: Duration.zero,
  );
  addTearDown(picker.dispose);
  return picker;
}

/// Opens the sheet over [picker] and hands back a way to read its answer: the answer is
/// in the returned future, which completes when the sheet closes.
Future<Future<SalesPickerResult?>> openPicker(
  WidgetTester tester,
  SalesPickerController picker, {
  String? selectedId,
  String? noneLabel,
}) async {
  late Future<SalesPickerResult?> opened;
  await tester.useSize(const Size(1000, 1400));
  await tester.pumpWidget(
    harness(
      Scaffold(
        body: Builder(
          builder: (context) => TextButton(
            key: const Key('open-picker'),
            onPressed: () {
              opened = showSalesPickerSheet(
                context,
                picker: picker,
                selectedId: selectedId,
                noneLabel: noneLabel,
              );
            },
            child: const Text('open'),
          ),
        ),
      ),
    ),
  );
  await tester.tap(find.byKey(const Key('open-picker')));
  await tester.pumpAndSettle();
  return opened;
}

void main() {
  group('the sheet', () {
    testWidgets('lists the salespeople with Tanpa Sales on top', (
      tester,
    ) async {
      final transport = FakeApiTransport()
        ..respond(ok([person('s_1', 'Sari'), person('s_2', 'Tono')]));
      final picker = pickerFor(transport);

      await openPicker(tester, picker);

      expect(find.byKey(const Key('sales-search')), findsOneWidget);
      expect(find.byKey(const Key('sales-none')), findsOneWidget);
      expect(find.byKey(const ValueKey('sales-s_1')), findsOneWidget);
      expect(find.byKey(const ValueKey('sales-s_2')), findsOneWidget);
      expect(
        tester.getTopLeft(find.byKey(const ValueKey('sales-s_1'))).dy,
        greaterThan(tester.getTopLeft(find.byKey(const Key('sales-none'))).dy),
      );
    });

    Finder tickOf(Key key) => find.descendant(
      of: find.byKey(key),
      matching: find.byIcon(Icons.check),
    );

    testWidgets('ticks the salesperson already chosen, not Tanpa Sales', (
      tester,
    ) async {
      final transport = FakeApiTransport()
        ..respond(ok([person('s_1', 'Sari'), person('s_2', 'Tono')]));

      await openPicker(tester, pickerFor(transport), selectedId: 's_2');

      expect(tickOf(const ValueKey('sales-s_2')), findsOneWidget);
      expect(tickOf(const ValueKey('sales-s_1')), findsNothing);
      expect(tickOf(const Key('sales-none')), findsNothing);
    });

    testWidgets('shows the code under the name, when there is one', (
      tester,
    ) async {
      final transport = FakeApiTransport()
        ..respond(
          ok([
            {...person('s_1', 'Sari'), 'code': 'SLS-01'},
            person('s_2', 'Tono'),
          ]),
        );

      await openPicker(tester, pickerFor(transport));

      expect(
        find.descendant(
          of: find.byKey(const ValueKey('sales-s_1')),
          matching: find.text('SLS-01'),
        ),
        findsOneWidget,
      );
      expect(
        tester
            .widget<ListTile>(find.byKey(const ValueKey('sales-s_2')))
            .subtitle,
        isNull,
      );
    });

    testWidgets('ticks Tanpa Sales when nobody is chosen', (tester) async {
      final transport = FakeApiTransport()
        ..respond(ok([person('s_1', 'Sari')]));

      await openPicker(tester, pickerFor(transport), selectedId: '');

      expect(tickOf(const Key('sales-none')), findsOneWidget);
      expect(tickOf(const ValueKey('sales-s_1')), findsNothing);
    });

    testWidgets('names the empty choice in the caller\'s words', (
      tester,
    ) async {
      final transport = FakeApiTransport()
        ..respond(ok([person('s_1', 'Sari')]));

      await openPicker(tester, pickerFor(transport), noneLabel: 'Ikut nota');

      expect(find.text('Ikut nota'), findsOneWidget);
      expect(find.text(idL10n.noSalesPerson), findsNothing);
    });

    testWidgets('a failed search can be retried from the button', (
      tester,
    ) async {
      final transport = FakeApiTransport()
        ..respond(ok([person('s_1', 'Sari')]))
        ..fail(TransportException('offline'))
        ..respond(ok([person('s_2', 'Tono')]));

      await openPicker(tester, pickerFor(transport));
      await tester.enterText(find.byKey(const Key('sales-search')), 'ton');
      await tester.pumpAndSettle();
      await tester.tap(find.text(idL10n.commonRetry));
      await tester.pumpAndSettle();

      expect(find.byKey(const ValueKey('sales-s_2')), findsOneWidget);
    });

    testWidgets('the next opening lists everyone again', (tester) async {
      final transport = FakeApiTransport()
        ..respond(ok([person('s_1', 'Sari'), person('s_2', 'Tono')]))
        ..respond(ok([person('s_2', 'Tono')]))
        ..respond(ok([person('s_1', 'Sari'), person('s_2', 'Tono')]));
      final picker = pickerFor(transport);

      await openPicker(tester, picker);
      await tester.enterText(find.byKey(const Key('sales-search')), 'ton');
      await tester.pumpAndSettle();
      await tester.tap(find.byKey(const ValueKey('sales-s_2')));
      await tester.pumpAndSettle();
      await tester.tap(find.byKey(const Key('open-picker')));
      await tester.pumpAndSettle();

      expect(
        tester
            .widget<TextField>(find.byKey(const Key('sales-search')))
            .controller!
            .text,
        isEmpty,
      );
      expect(find.byKey(const ValueKey('sales-s_1')), findsOneWidget);
    });

    testWidgets('the last row clears the keyboard', (tester) async {
      final transport = FakeApiTransport()
        ..respond(
          ok([for (var i = 0; i < 40; i++) person('s_$i', 'Sales $i')]),
        );
      tester.view.viewInsets = const FakeViewPadding(bottom: 500);
      addTearDown(tester.view.resetViewInsets);

      await openPicker(tester, pickerFor(transport));

      expect(
        tester.getBottomLeft(find.byKey(const Key('sales-list'))).dy,
        lessThanOrEqualTo(900),
      );
    });

    testWidgets('picks the tapped salesperson', (tester) async {
      final transport = FakeApiTransport()
        ..respond(ok([person('s_1', 'Sari'), person('s_2', 'Tono')]));
      final picker = pickerFor(transport);

      final opened = await openPicker(tester, picker);
      await tester.tap(find.byKey(const ValueKey('sales-s_2')));
      await tester.pumpAndSettle();

      expect(await opened, const SalesPicked(id: 's_2', name: 'Tono'));
      expect(find.byKey(const Key('sales-search')), findsNothing);
    });

    testWidgets('Tanpa Sales answers cleared', (tester) async {
      final transport = FakeApiTransport()
        ..respond(ok([person('s_1', 'Sari')]));
      final picker = pickerFor(transport);

      final opened = await openPicker(tester, picker);
      await tester.tap(find.byKey(const Key('sales-none')));
      await tester.pumpAndSettle();

      expect(await opened, const SalesCleared());
      expect(find.byKey(const Key('sales-search')), findsNothing);
    });

    testWidgets('closing without picking answers null', (tester) async {
      final transport = FakeApiTransport()
        ..respond(ok([person('s_1', 'Sari')]));
      final picker = pickerFor(transport);

      final opened = await openPicker(tester, picker);
      await tester.tap(find.byTooltip(idL10n.commonClose));
      await tester.pumpAndSettle();

      expect(await opened, isNull);
      expect(find.byKey(const Key('sales-search')), findsNothing);
    });

    testWidgets('says so when nobody matches, still offering Tanpa Sales', (
      tester,
    ) async {
      final transport = FakeApiTransport()..respond(ok(const []));
      final picker = pickerFor(transport);

      await openPicker(tester, picker);

      expect(find.text(idL10n.salesPersonEmpty), findsOneWidget);
      expect(find.byKey(const Key('sales-none')), findsOneWidget);
    });

    testWidgets('offline with no list kept says why, not that nobody matches', (
      tester,
    ) async {
      final transport = FakeApiTransport()..fail(TransportException('offline'));

      await openPicker(tester, pickerFor(transport));

      expect(
        find.text(
          'Daftar sales belum bisa dimuat karena sedang offline. Sambungkan ke internet, lalu coba lagi.',
        ),
        findsOneWidget,
      );
      expect(find.text(idL10n.salesPersonEmpty), findsNothing);
      expect(find.byKey(const Key('sales-none')), findsOneWidget);
    });

    testWidgets('a failed read is not an empty list, and can be retried', (
      tester,
    ) async {
      final transport = FakeApiTransport()
        ..fail(TransportException('offline'))
        ..respond(ok([person('s_1', 'Sari')]));
      final picker = pickerFor(transport);

      await openPicker(tester, picker);

      expect(find.text(idL10n.salesPersonEmpty), findsNothing);
      expect(find.byKey(const Key('sales-failed')), findsOneWidget);
      expect(find.text(idL10n.commonRetry), findsOneWidget);

      await tester.tap(find.text(idL10n.commonRetry));
      await tester.pumpAndSettle();

      expect(find.byKey(const ValueKey('sales-s_1')), findsOneWidget);
    });

    testWidgets('typing searches', (tester) async {
      final transport = FakeApiTransport()
        ..respond(ok([person('s_1', 'Sari'), person('s_2', 'Tono')]))
        ..respond(ok([person('s_2', 'Tono')]));
      final picker = pickerFor(transport);

      await openPicker(tester, picker);
      await tester.enterText(find.byKey(const Key('sales-search')), 'ton');
      await tester.pumpAndSettle();

      expect(find.byKey(const ValueKey('sales-s_2')), findsOneWidget);
      expect(find.byKey(const ValueKey('sales-s_1')), findsNothing);
    });

    testWidgets('builds only the rows in view, however many there are', (
      tester,
    ) async {
      final transport = FakeApiTransport()
        ..respond(
          ok([for (var i = 0; i < 60; i++) person('s_$i', 'Sales $i')]),
        );
      final picker = pickerFor(transport);

      await openPicker(tester, picker);

      expect(find.byKey(const ValueKey('sales-s_0')), findsOneWidget);
      expect(find.byKey(const ValueKey('sales-s_59')), findsNothing);

      await tester.scrollUntilVisible(
        find.byKey(const ValueKey('sales-s_59')),
        200,
        scrollable: find.descendant(
          of: find.byKey(const Key('sales-list')),
          matching: find.byType(Scrollable),
        ),
      );
      expect(find.byKey(const ValueKey('sales-s_59')), findsOneWidget);
    });

    testWidgets(
      'no add button: a salesperson is made in the back office (K8)',
      (tester) async {
        final transport = FakeApiTransport()
          ..respond(ok([person('s_1', 'Sari')]));
        final picker = pickerFor(transport);

        await openPicker(tester, picker);

        expect(find.byKey(const Key('add-salesperson')), findsNothing);
        expect(find.byKey(const Key('sales-new')), findsNothing);
      },
    );

    testWidgets('shows the loading state while the first page is on its way', (
      tester,
    ) async {
      final transport = FakeApiTransport()..hold();
      final picker = pickerFor(transport);

      await tester.useSize(const Size(1000, 1400));
      await tester.pumpWidget(
        harness(
          Scaffold(
            body: Builder(
              builder: (context) => TextButton(
                key: const Key('open-picker'),
                onPressed: () => showSalesPickerSheet(
                  context,
                  picker: picker,
                  selectedId: null,
                ),
                child: const Text('open'),
              ),
            ),
          ),
        ),
      );
      await tester.tap(find.byKey(const Key('open-picker')));
      // One frame, not settle: the spinner never settles while the answer is out.
      await tester.pump();
      await tester.pump();

      expect(find.byKey(const Key('sales-loading')), findsOneWidget);
      transport.release(ok([person('s_1', 'Sari')]));
      await tester.pumpAndSettle();
      expect(find.byKey(const ValueKey('sales-s_1')), findsOneWidget);
    });
  });
}
