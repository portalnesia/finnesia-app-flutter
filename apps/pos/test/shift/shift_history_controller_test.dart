/*
 * Copyright (c) Portalnesia - All Rights Reserved
 * Unauthorized copying of this file, via any medium is strictly prohibited
 * Proprietary and confidential
 * Written by Putu Aditya <aditya@portalnesia.com>
 */

import 'dart:convert';

import 'package:flutter_test/flutter_test.dart';
import 'package:pn_types/src/api/client.dart';
import 'package:pn_types/src/api/transport.dart';
import 'package:pn_types/src/api/transport_fake.dart';
import 'package:pn_types/src/pos_shift.dart';
import 'package:pos/shift/shift_history_controller.dart';
import 'package:pos/state/loadable.dart';

// Written new. `pos-shifts-page.tsx` is a table with five filters and its own paging; what is kept
// is what it asks the server (the outlet, the status, a cursor) and that every filter is the
// server's: narrowing the page already downloaded would hide the rows that match on any page but
// the first.

const _json = {'content-type': 'application/json'};

TransportResponse page(List<Map<String, Object?>> items, {String? next}) =>
    TransportResponse(
      status: 200,
      headers: _json,
      body: jsonEncode({
        'data': items,
        'meta': {'next_cursor': next},
      }),
    );

Map<String, Object?> shiftJson(String id, {String status = 'CLOSED'}) => {
  'id': id,
  'number': 'SH-$id',
  'cashier_id': 'u1',
  'outlet_id': 'out_1',
  'opened_at': '2026-09-20T01:00:00Z',
  'opening_cash': 100000,
  'total_sales': 250000,
  'total_transactions': 4,
  'status': status,
};

({ShiftHistoryController controller, FakeApiTransport transport}) rig({
  String outletId = 'out_1',
}) {
  final transport = FakeApiTransport();
  final controller = ShiftHistoryController(
    client: ApiClient(transport: transport, language: () => 'id'),
    outletId: outletId,
  );
  addTearDown(controller.dispose);
  return (controller: controller, transport: transport);
}

Uri uriOf(TransportRequest request) => Uri.parse(request.path);

List<String> idsOf(ShiftHistoryController controller) =>
    switch (controller.shifts.state) {
      Ready(:final data) => [for (final s in data.items) s.id],
      _ => throw StateError('not ready: ${controller.shifts.state}'),
    };

void main() {
  group('reading the history', () {
    test('asks for the shifts of the paired outlet, newest first as the server '
        'gives them', () async {
      final (:controller, :transport) = rig();
      transport.respond(page([shiftJson('b'), shiftJson('a')]));
      transport.respond(page([]));

      await controller.load();

      final asked = uriOf(transport.requests.first);
      expect(asked.path, '/api/v1/pos/shifts');
      expect(asked.queryParameters['outlet_id'], 'out_1');
      expect(asked.queryParameters['page_size'], '25');
      // Every status until the cashier narrows it.
      expect(asked.queryParameters.containsKey('status'), isFalse);
      expect(idsOf(controller), ['b', 'a']);
    });

    test(
      'with no outlet asks for nothing, rather than for every outlet',
      () async {
        final (:controller, :transport) = rig(outletId: '');

        await controller.load();

        // The server would answer with other outlets' shifts, which is worse than showing none.
        expect(transport.requests, isEmpty);
        expect(idsOf(controller), isEmpty);
      },
    );

    test('asks for the next page with the cursor of the one before', () async {
      final (:controller, :transport) = rig();
      transport.respond(page([shiftJson('b')], next: 'cur_2'));
      transport.respond(page([]));
      transport.respond(page([shiftJson('a')]));

      await controller.load();
      await controller.shifts.loadMore();

      expect(
        uriOf(transport.requests.last).queryParameters['next_cursor'],
        'cur_2',
      );
      expect(idsOf(controller), ['b', 'a']);
    });
  });

  group('narrowing it', () {
    test(
      'a status is the server\'s to filter, and starts again from the top',
      () async {
        final (:controller, :transport) = rig();
        transport.respond(
          page([shiftJson('b', status: 'OPEN')], next: 'cur_2'),
        );
        transport.respond(page([]));
        transport.respond(page([shiftJson('a')]));

        await controller.load();
        await controller.setFilter(ShiftHistoryFilter.closed);

        final asked = uriOf(transport.requests.last);
        expect(asked.queryParameters['status'], 'CLOSED');
        // A cursor points into the result the old filter made.
        expect(asked.queryParameters.containsKey('next_cursor'), isFalse);
        expect(idsOf(controller), ['a']);
      },
    );

    test('back to all drops the status again', () async {
      final (:controller, :transport) = rig();
      transport.respond(page([shiftJson('a')]));
      transport.respond(page([]));
      transport.respond(page([shiftJson('a')]));
      transport.respond(page([shiftJson('b'), shiftJson('a')]));

      await controller.load();
      await controller.setFilter(ShiftHistoryFilter.open);
      await controller.setFilter(ShiftHistoryFilter.all);

      expect(
        uriOf(transport.requests.last).queryParameters.containsKey('status'),
        isFalse,
      );
      expect(idsOf(controller), ['b', 'a']);
    });

    test('the same filter again reads nothing', () async {
      final (:controller, :transport) = rig();
      transport.respond(page([shiftJson('a')]));
      transport.respond(page([]));

      await controller.load();
      await controller.setFilter(ShiftHistoryFilter.all);

      expect(transport.requests, hasLength(2));
    });
  });

  group('cashier filter and open shifts', () {
    test('sends cashier_id and resets the cursor', () async {
      final (:controller, :transport) = rig();
      transport.respond(page([shiftJson('a')], next: 'cur_2'));
      transport.respond(page([]));
      transport.respond(page([shiftJson('b')]));
      transport.respond(page([shiftJson('c')]));

      await controller.load();
      await controller.shifts.loadMore();
      await controller.setCashier('cashier-1');

      final asked = uriOf(transport.requests.last);
      expect(asked.queryParameters['cashier_id'], 'cashier-1');
      expect(asked.queryParameters.containsKey('next_cursor'), isFalse);
      expect(controller.cashierId, 'cashier-1');
    });

    test('loads open shifts separately without cashier filter', () async {
      final (:controller, :transport) = rig();
      transport.respond(page([]));
      transport.respond(page([shiftJson('a')]));
      transport.respond(page([shiftJson('open', status: 'OPEN')]));

      await controller.setCashier('cashier-1');
      await controller.load();

      expect(transport.requests, hasLength(3));
      expect(
        uriOf(transport.requests[1]).queryParameters['cashier_id'],
        'cashier-1',
      );
      final panel = uriOf(transport.requests.last);
      expect(panel.queryParameters['outlet_id'], 'out_1');
      expect(panel.queryParameters['status'], 'OPEN');
      expect(panel.queryParameters['page_size'], '50');
      expect(panel.queryParameters.containsKey('cashier_id'), isFalse);
      expect(controller.openShifts.state, isA<Ready<Object>>());
    });

    test(
      'clearing the cashier omits the filter from the next request',
      () async {
        final (:controller, :transport) = rig();
        transport.respond(page([]));
        transport.respond(page([]));

        await controller.setCashier('cashier-1');
        await controller.setCashier('');

        expect(
          uriOf(transport.requests.last).queryParameters,
          isNot(contains('cashier_id')),
        );
      },
    );
  });

  group('search and dates', () {
    testWidgets('what is typed is asked once the typing stops, from the top', (
      tester,
    ) async {
      final (:controller, :transport) = rig();
      transport.respond(page([shiftJson('b')], next: 'cur_2'));
      transport.respond(page([]));
      transport.respond(page([shiftJson('a')]));
      await controller.load();

      controller.setSearch('sh');
      controller.setSearch(' sh-a ');
      await tester.pump(const Duration(milliseconds: 299));
      expect(transport.requests, hasLength(2));
      await tester.pump(const Duration(milliseconds: 1));

      expect(transport.requests, hasLength(3));
      final asked = uriOf(transport.requests.last).queryParameters;
      expect(asked['q'], 'sh-a');
      expect(asked['outlet_id'], 'out_1');
      expect(asked.containsKey('next_cursor'), isFalse);
      expect(idsOf(controller), ['a']);

      // Spaces around the same words are the same search.
      controller.setSearch('sh-a');
      await tester.pump(const Duration(milliseconds: 300));
      expect(transport.requests, hasLength(3));
    });

    testWidgets('an answer to an older search is dropped', (tester) async {
      final (:controller, :transport) = rig();
      transport.respond(page([]));
      transport.respond(page([]));
      await controller.load();

      transport.hold();
      controller.setSearch('a');
      await tester.pump(const Duration(milliseconds: 300));
      transport.respond(page([shiftJson('new')]));
      controller.setSearch('ab');
      await tester.pump(const Duration(milliseconds: 300));
      transport.release(page([shiftJson('old')]));
      await tester.pump();

      expect(idsOf(controller), ['new']);
    });

    testWidgets('left while a search waits, it asks nothing', (tester) async {
      final transport = FakeApiTransport();
      final controller = ShiftHistoryController(
        client: ApiClient(transport: transport, language: () => 'id'),
        outletId: 'out_1',
      );
      controller.setSearch('a');
      controller.dispose();
      await tester.pump(const Duration(milliseconds: 300));

      expect(transport.requests, isEmpty);
    });

    test('both days are the server\'s to filter, and can be dropped', () async {
      final (:controller, :transport) = rig();
      transport.respond(page([shiftJson('b')]));
      transport.respond(page([shiftJson('a')]));

      await controller.setDates((from: '2026-12-01', to: '2026-12-05'));
      var asked = uriOf(transport.requests.last).queryParameters;
      expect(asked['date_from'], '2026-12-01');
      expect(asked['date_to'], '2026-12-05');

      // The same days again read nothing.
      await controller.setDates((from: '2026-12-01', to: '2026-12-05'));
      expect(transport.requests, hasLength(1));

      await controller.setDates(null);
      asked = uriOf(transport.requests.last).queryParameters;
      expect(asked, isNot(contains('date_from')));
      expect(asked, isNot(contains('date_to')));
      expect(controller.dates, isNull);
    });

    testWidgets('the open shifts are never narrowed by either', (tester) async {
      final (:controller, :transport) = rig();
      for (var i = 0; i < 4; i++) {
        transport.respond(page([]));
      }
      controller.setSearch('ayu');
      await tester.pump(const Duration(milliseconds: 300));
      await controller.setDates((from: '2026-12-01', to: '2026-12-01'));
      await controller.load();

      final list = uriOf(transport.requests[2]).queryParameters;
      expect(list['q'], 'ayu');
      expect(list['date_from'], '2026-12-01');
      expect(uriOf(transport.requests.last).queryParameters, {
        'outlet_id': 'out_1',
        'status': 'OPEN',
        'page_size': '50',
      });
    });

    testWidgets('says whether anything narrows the list', (tester) async {
      final (:controller, :transport) = rig();
      for (var i = 0; i < 8; i++) {
        transport.respond(page([]));
      }
      expect(controller.narrowed, isFalse);

      await controller.setFilter(ShiftHistoryFilter.open);
      expect(controller.narrowed, isTrue);
      await controller.setFilter(ShiftHistoryFilter.all);
      expect(controller.narrowed, isFalse);

      await controller.setCashier('u1');
      expect(controller.narrowed, isTrue);
      await controller.setCashier('');

      await controller.setDates((from: '2026-12-01', to: '2026-12-01'));
      expect(controller.narrowed, isTrue);
      await controller.setDates(null);

      controller.setSearch('a');
      await tester.pump(const Duration(milliseconds: 300));
      expect(controller.narrowed, isTrue);
      controller.setSearch('  ');
      await tester.pump(const Duration(milliseconds: 300));
      expect(controller.narrowed, isFalse);
    });
  });

  testWidgets('cashier search debounces and keeps selected label', (
    tester,
  ) async {
    final (:controller, :transport) = rig();
    transport.respond(
      TransportResponse(
        status: 200,
        headers: _json,
        body: '{"data":[{"id":"u1","name":"Putu"}]}',
      ),
    );

    final search = ShiftCashierSearch(client: controller.client);
    addTearDown(search.dispose);
    search.setQuery('p');
    search.setQuery('pu');
    await tester.pump(const Duration(milliseconds: 300));

    expect(transport.requests, hasLength(1));
    expect(uriOf(transport.requests.single).queryParameters['q'], 'pu');
    search.select((id: 'u1', name: 'Putu'));
    transport.respond(page([]));
    search.setQuery('');
    await tester.pump(const Duration(milliseconds: 300));
    expect(uriOf(transport.requests.last).queryParameters, {'page_size': '50'});
    expect(search.picked?.name, 'Putu');
  });

  testWidgets('ignores a response overtaken during the debounce', (
    tester,
  ) async {
    final (:controller, :transport) = rig();
    final search = ShiftCashierSearch(client: controller.client);
    addTearDown(search.dispose);
    transport.hold();
    transport.respond(
      page([
        {'id': 'u2', 'name': 'New'},
      ]),
    );

    search.setQuery('old');
    await tester.pump(const Duration(milliseconds: 300));
    search.setQuery('new');
    transport.release(
      page([
        {'id': 'u1', 'name': 'Old'},
      ]),
    );
    await tester.pump();

    expect(search.state, isA<Loading<List<POSShiftCashier>>>());
    await tester.pump(const Duration(milliseconds: 300));
    expect(
      (search.state as Ready<List<POSShiftCashier>>).data.single.name,
      'New',
    );
  });

  testWidgets('a transport failure can be retried', (tester) async {
    final (:controller, :transport) = rig();
    final search = ShiftCashierSearch(client: controller.client);
    addTearDown(search.dispose);
    transport.fail(TransportException('Offline'));
    transport.respond(page([]));

    search.setQuery('pu');
    await tester.pump(const Duration(milliseconds: 300));
    expect(search.state, isA<Failed<List<POSShiftCashier>>>());

    search.setQuery('pu');
    await tester.pump(const Duration(milliseconds: 300));
    expect((search.state as Ready<List<POSShiftCashier>>).data, isEmpty);
  });
}
