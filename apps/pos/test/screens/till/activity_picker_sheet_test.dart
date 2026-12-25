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
}) async {
  await tester.useSize(size);
  final client = ApiClient(transport: transport, language: () => 'id');
  final controller = ActivityItemsController(
    api: client,
    outletId: 'out_1',
    copy: null,
    loadFeatures: () => FeaturesApi.company.call(client),
    now: () => DateTime(2026, 12, 23, 10),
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
