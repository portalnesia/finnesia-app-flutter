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
import 'package:pn_types/src/api/endpoints/features.dart';
import 'package:pn_types/src/api/transport.dart';
import 'package:pn_types/src/api/transport_fake.dart';
import 'package:pn_types/src/pos.dart';
import 'package:pos/l10n/app_localizations.dart';
import 'package:pos/screens/till/activity_picker_sheet.dart';
import 'package:pos/till/activity_items_controller.dart';

import '../../support/app_harness.dart';

final l10n = lookupL10n(const Locale('id'));

const _json = {'content-type': 'application/json'};

Map<String, Object?> item(
  String id, {
  String? customer = 'Budi Santoso',
  String? code = 'PLG-1',
  String? time = '09:00',
  String status = 'planned',
  int sales = 0,
  int? charges,
  bool? paid,
}) => {
  'id': id,
  'type_name': 'Servis',
  'activity_date': '2026-12-23',
  'time': time,
  'status': status,
  'customer': customer == null
      ? null
      : {'id': 'cus_$id', 'code': code, 'name': customer},
  'sales': null,
  'staff_name': 'Ayu',
  'sale_count': sales,
  'charge_count': ?charges,
  'paid': ?paid,
};

TransportResponse page(List<Map<String, Object?>> items, {String? next}) =>
    TransportResponse(
      status: 200,
      headers: _json,
      body: jsonEncode({
        'data': {'enabled': true, 'items': items},
        'meta': {'unpaid_count': 1, 'next_cursor': next},
      }),
    );

class Opened {
  Opened(this.transport);
  final FakeApiTransport transport;
  final picked = <POSActivityItem>[];
}

Future<Opened> open(
  WidgetTester tester,
  FakeApiTransport transport, {
  String selectedId = '',
  Size size = const Size(1280, 800),
  double textScale = 1,
  bool settle = true,
  Listenable? changes,
}) async {
  await tester.useSize(size);
  final client = ApiClient(transport: transport, language: () => 'id');
  final controller = ActivityItemsController(
    api: client,
    outletId: 'out_1',
    copy: null,
    loadFeatures: () => FeaturesApi.company.call(client),
    now: () => DateTime(2026, 12, 23, 10),
    changes: changes,
  );
  addTearDown(controller.dispose);
  final opened = Opened(transport);
  await tester.pumpWidget(
    harness(
      Scaffold(
        body: Builder(
          builder: (context) => TextButton(
            onPressed: () async {
              final picked = await showActivityPickerSheet(
                context,
                controller: controller,
                selectedId: selectedId,
              );
              if (picked != null) opened.picked.add(picked.item);
            },
            child: const Text('open'),
          ),
        ),
      ),
      textScale: textScale,
    ),
  );
  await tester.tap(find.text('open'));
  if (settle) {
    await tester.pumpAndSettle();
  } else {
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 400));
  }
  return opened;
}

void main() {
  testWidgets('lists customer and code, then time, type, staff and status', (
    tester,
  ) async {
    await open(
      tester,
      FakeApiTransport()..respond(
        page([
          item('a'),
          item('b', customer: null, time: null, status: 'no_show', sales: 1),
        ]),
      ),
    );

    expect(find.text(l10n.visitsTitle), findsOneWidget);
    expect(find.text('Budi Santoso · PLG-1'), findsOneWidget);
    expect(find.text('09.00 · Servis · Ayu'), findsOneWidget);
    expect(find.text(l10n.visitStatusPlanned), findsOneWidget);
    expect(find.text(l10n.visitNoCustomer), findsOneWidget);
    expect(find.text('${l10n.visitNoTime} · Servis · Ayu'), findsOneWidget);
    expect(
      find.text('${l10n.visitStatusNoShow} · ${l10n.visitBilled}'),
      findsOneWidget,
    );
  });

  testWidgets('names the outlet, only of a visit that has one', (tester) async {
    await open(
      tester,
      FakeApiTransport()..respond(
        page([
          {...item('a'), 'outlet_id': 'o1', 'outlet_name': 'Teuku Umar'},
          {...item('b'), 'outlet_id': null, 'outlet_name': null},
        ]),
      ),
    );

    expect(find.text('09.00 · Servis · Ayu · Teuku Umar'), findsOneWidget);
    expect(find.text('09.00 · Servis · Ayu'), findsOneWidget);
  });

  testWidgets('says how many charges wait, and whether a visit is paid', (
    tester,
  ) async {
    await open(
      tester,
      FakeApiTransport()..respond(
        page([
          // Billed again after its first sale: not paid, whatever the sales say.
          item('a', sales: 1, charges: 3, paid: false),
          item('b', paid: true),
          item('c', status: 'running'),
        ]),
      ),
    );

    expect(find.text('3 tagihan belum dibayar'), findsOneWidget);
    expect(find.text(l10n.visitStatusPlanned), findsOneWidget);
    expect(
      find.text('${l10n.visitStatusPlanned} · Sudah dibayar'),
      findsOneWidget,
    );
    expect(find.text(l10n.visitStatusRunning), findsOneWidget);
  });

  testWidgets('marks the chosen item, and a billed item can still be chosen', (
    tester,
  ) async {
    final opened = await open(
      tester,
      FakeApiTransport()
        ..respond(page([item('a', sales: 2), item('b', customer: 'Sari')])),
      selectedId: 'b',
    );

    final chosen = find.byKey(const Key('activity-b'));
    expect(tester.widget<ListTile>(chosen).selected, isTrue);
    expect(
      find.descendant(of: chosen, matching: find.byIcon(Icons.check)),
      findsOneWidget,
    );

    await tester.tap(find.byKey(const Key('activity-a')));
    await tester.pumpAndSettle();

    expect(opened.picked.single.id, 'a');
  });

  testWidgets('searches on the server after a pause in typing', (tester) async {
    final opened = await open(
      tester,
      FakeApiTransport()
        ..respond(page([item('a')]))
        ..respond(page([item('b', customer: 'Sari')])),
    );

    await tester.enterText(find.byKey(const Key('activity-search')), 'sar');
    await tester.pump(const Duration(milliseconds: 100));
    expect(opened.transport.requests, hasLength(1));

    await tester.pump(const Duration(milliseconds: 300));
    await tester.pumpAndSettle();

    expect(opened.transport.requests.last.path, contains('q=sar'));
    expect(find.byKey(const Key('activity-b')), findsOneWidget);
  });

  testWidgets('reads the next page near the end of the list', (tester) async {
    final opened = await open(
      tester,
      FakeApiTransport()
        ..respond(page([item('a')], next: 'cur_2'))
        ..respond(page([item('b', customer: 'Sari')])),
    );

    await tester.drag(
      find.byKey(const Key('activity-a')),
      const Offset(0, -50),
    );
    await tester.pumpAndSettle();

    expect(opened.transport.requests.last.path, contains('next_cursor=cur_2'));
    expect(find.byKey(const Key('activity-b')), findsOneWidget);
  });

  testWidgets('says there are no visits, and no match when searching', (
    tester,
  ) async {
    await open(
      tester,
      FakeApiTransport()
        ..respond(page([]))
        ..respond(page([])),
    );
    expect(find.text(l10n.visitsEmpty), findsOneWidget);

    await tester.enterText(find.byKey(const Key('activity-search')), 'zz');
    await tester.pump(const Duration(milliseconds: 300));
    await tester.pumpAndSettle();

    expect(find.text(l10n.visitsNoMatch), findsOneWidget);
  });

  testWidgets('a failed read says so and can be tried again', (tester) async {
    await open(
      tester,
      FakeApiTransport()
        ..fail(TransportException('offline'))
        ..respond(page([item('a')])),
    );
    expect(find.text(l10n.visitsLoadFailed), findsOneWidget);

    await tester.tap(find.text(l10n.commonRetry));
    await tester.pumpAndSettle();

    expect(find.byKey(const Key('activity-a')), findsOneWidget);
  });

  testWidgets('shows that it is loading while the answer is out', (
    tester,
  ) async {
    final transport = FakeApiTransport()..hold();
    await open(tester, transport, settle: false);

    expect(find.byType(CircularProgressIndicator), findsOneWidget);

    transport.release(page([item('a')]));
    await tester.pumpAndSettle();
    expect(find.byKey(const Key('activity-a')), findsOneWidget);
  });

  group('while it is open', () {
    late ValueNotifier<int> changes;

    setUp(() {
      changes = ValueNotifier(0);
      addTearDown(changes.dispose);
    });

    testWidgets('a change is read in behind the list, which stays', (
      tester,
    ) async {
      final transport = FakeApiTransport()..respond(page([item('a')]));
      await open(tester, transport, changes: changes);

      transport.hold();
      changes.value++;
      await tester.pump();
      expect(find.byKey(const Key('activity-a')), findsOneWidget);
      expect(find.byType(CircularProgressIndicator), findsNothing);

      transport.release(page([item('b', customer: 'Sari'), item('a')]));
      await tester.pumpAndSettle();

      expect(transport.requests, hasLength(2));
      expect(find.byKey(const Key('activity-b')), findsOneWidget);
      expect(find.byKey(const Key('activity-a')), findsOneWidget);
    });

    testWidgets('keeps the search and the day', (tester) async {
      final transport = FakeApiTransport()
        ..respond(page([item('a')]))
        ..respond(page([item('b', customer: 'Sari')]))
        ..respond(page([item('c', customer: 'Sari Dewi')]));
      await open(tester, transport, changes: changes);
      await tester.enterText(find.byKey(const Key('activity-search')), 'sar');
      await tester.pump(const Duration(milliseconds: 300));
      await tester.pumpAndSettle();
      final searched = transport.requests.last.path;

      changes.value++;
      await tester.pumpAndSettle();

      expect(transport.requests, hasLength(3));
      expect(transport.requests.last.path, searched);
      expect(find.text('sar'), findsOneWidget);
      expect(find.byKey(const Key('activity-c')), findsOneWidget);
    });

    testWidgets('keeps the place in a list of more than one page', (
      tester,
    ) async {
      List<Map<String, Object?>> rows(int from, int to) => [
        for (var i = from; i < to; i++) item('v$i'),
      ];
      final transport = FakeApiTransport()
        ..respond(page(rows(0, 20), next: 'cur_2'))
        ..respond(page(rows(20, 40)))
        ..respond(page(rows(0, 20), next: 'cur_2'))
        ..respond(page([...rows(20, 39), item('v39', status: 'done')]));
      await open(tester, transport, changes: changes);
      await tester.scrollUntilVisible(
        find.byKey(const Key('activity-v39')),
        400,
        scrollable: find.byType(Scrollable).last,
      );
      await tester.pumpAndSettle();
      final place = tester.getTopLeft(find.byKey(const Key('activity-v39')));

      changes.value++;
      await tester.pumpAndSettle();

      expect(transport.requests, hasLength(4));
      expect(tester.getTopLeft(find.byKey(const Key('activity-v39'))), place);
      expect(find.text(l10n.visitStatusDone), findsOneWidget);
    });

    testWidgets('a read that fails leaves the list as it was', (tester) async {
      final transport = FakeApiTransport()
        ..respond(page([item('a')]))
        ..fail(TransportException('offline'));
      await open(tester, transport, changes: changes);

      changes.value++;
      await tester.pumpAndSettle();

      expect(find.byKey(const Key('activity-a')), findsOneWidget);
      expect(find.text(l10n.visitsLoadFailed), findsNothing);
    });

    testWidgets('a list that could not be read is tried again', (tester) async {
      final transport = FakeApiTransport()
        ..fail(TransportException('offline'))
        ..respond(page([item('a')]));
      await open(tester, transport, changes: changes);

      changes.value++;
      await tester.pumpAndSettle();

      expect(find.byKey(const Key('activity-a')), findsOneWidget);
    });

    testWidgets('nothing is read once it is closed', (tester) async {
      final transport = FakeApiTransport()..respond(page([item('a')]));
      await open(tester, transport, changes: changes);
      await tester.tap(find.byTooltip(l10n.commonClose));
      await tester.pumpAndSettle();

      changes.value++;
      await tester.pumpAndSettle();

      expect(transport.requests, hasLength(1));
    });
  });

  for (final size in const [Size(360, 800), Size(800, 1280), Size(1280, 800)]) {
    testWidgets('fits at ${size.width}x${size.height} with large text', (
      tester,
    ) async {
      await open(
        tester,
        FakeApiTransport()..respond(
          page([
            item(
              'a',
              customer: 'Raden Mas Haryo Kusumawardhana Adiningrat',
              code: 'PLG-2026-000123',
              status: 'running',
              sales: 1,
            ),
          ]),
        ),
        size: size,
        textScale: 2,
      );

      expect(tester.takeException(), isNull);
      expect(find.byKey(const Key('activity-a')), findsOneWidget);
    });
  }
}
