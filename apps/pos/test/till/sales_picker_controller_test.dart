/*
 * Copyright (c) Portalnesia - All Rights Reserved
 * Unauthorized copying of this file, via any medium is strictly prohibited
 * Proprietary and confidential
 * Written by Putu Aditya <aditya@portalnesia.com>
 */

import 'dart:convert';

import 'package:flutter_test/flutter_test.dart';
import 'package:pn_pos/src/pos_till_cache_fake.dart';
import 'package:pn_types/src/api/client.dart';
import 'package:pn_types/src/api/transport.dart';
import 'package:pn_types/src/api/transport_fake.dart';
import 'package:pn_types/src/master_data.dart';
import 'package:pos/state/loadable.dart';
import 'package:pos/till/sales_picker_controller.dart';
import 'package:pos/till/till_copy.dart';

// The salesperson picker (K4/K5): one page via `searchContacts` with `type: SALES`,
// debounced like the cashier search, inactive people hidden, a stale answer ignored,
// the first page kept for the offline till, and offline answers from that copy.

const _json = {'content-type': 'application/json'};

final settledAt = DateTime.utc(2026, 12, 16, 9);

TransportResponse ok(Object? data) => TransportResponse(
  status: 200,
  headers: _json,
  body: jsonEncode({'data': data}),
);

TransportResponse fails(int status) => TransportResponse(
  status: status,
  headers: _json,
  body: jsonEncode({'message': 'server refused'}),
);

Map<String, Object?> person(
  String id,
  String name, {
  bool active = true,
  String? phone,
}) => {
  'id': id,
  'name': name,
  'type': 'SALES',
  'is_active': active,
  'phone': phone,
};

Uri uriOf(TransportRequest request) => Uri.parse(request.path);

List<String> namesOf(SalesPickerController picker) => switch (picker.state) {
  Ready(:final data) => [for (final c in data) c.name],
  _ => const [],
};

typedef Rig = ({
  SalesPickerController picker,
  FakeApiTransport transport,
  FakeTillCacheStore store,
});

Rig rig({
  Duration debounce = const Duration(milliseconds: 20),
  TillCopy? copy,
}) {
  final transport = FakeApiTransport();
  final store = FakeTillCacheStore();
  final picker = SalesPickerController(
    client: ApiClient(transport: transport, language: () => 'id'),
    debounce: debounce,
    copy:
        copy ??
        TillCopy(
          store: store,
          companyId: 'comp_1',
          outletId: 'out_1',
          now: () => settledAt,
        ),
  );
  addTearDown(picker.dispose);
  return (picker: picker, transport: transport, store: store);
}

Future<void> settle([int ms = 60]) =>
    Future<void>.delayed(Duration(milliseconds: ms));

void main() {
  test('the first page is read with type SALES and no query', () async {
    final r = rig();
    r.transport.respond(ok([person('s_1', 'Sari'), person('s_2', 'Tono')]));

    await r.picker.open();

    expect(namesOf(r.picker), ['Sari', 'Tono']);
    final query = uriOf(r.transport.requests.single).queryParameters;
    expect(query['type'], 'SALES');
    expect(query.containsKey('q'), isFalse);
  });

  test('a person who is no longer active is hidden from the picker', () async {
    final r = rig();
    r.transport.respond(
      ok([person('s_1', 'Sari'), person('s_2', 'Dulu', active: false)]),
    );

    await r.picker.open();

    expect(namesOf(r.picker), ['Sari']);
  });

  test('typing asks once, for the last text', () async {
    final r = rig();
    r.transport.respond(ok([person('s_1', 'Sari')]));

    r.picker.setQuery('s');
    r.picker.setQuery('sa');
    r.picker.setQuery('sar');
    await settle();

    expect(r.transport.requests, hasLength(1));
    expect(uriOf(r.transport.requests.single).queryParameters['q'], 'sar');
    expect(namesOf(r.picker), ['Sari']);
  });

  test('the first page is kept, a searched page is not', () async {
    final store = FakeTillCacheStore();
    final copy = TillCopy(
      store: store,
      companyId: 'comp_1',
      outletId: 'out_1',
      now: () => settledAt,
    );
    final r = rig(copy: copy);
    r.transport.respond(ok([person('s_1', 'Sari')]));
    r.transport.respond(ok([person('s_2', 'Tono')]));

    await r.picker.open();
    r.picker.setQuery('ton');
    await settle();

    expect(
      (await store.read('comp_1', 'out_1')).salesPeople?.value.map((c) => c.id),
      ['s_1'],
    );
  });

  test('offline, the kept first page answers the search', () async {
    final store = FakeTillCacheStore();
    final copy = TillCopy(
      store: store,
      companyId: 'comp_1',
      outletId: 'out_1',
      now: () => settledAt,
    );
    await copy.keep(
      salesPeople: const [
        Contact(
          id: 's_1',
          name: 'Sari',
          type: ContactType.sales,
          phone: '0811',
        ),
        Contact(
          id: 's_2',
          name: 'Tono',
          type: ContactType.sales,
          phone: '0822',
        ),
        Contact(
          id: 's_3',
          name: 'Lama',
          type: ContactType.sales,
          isActive: false,
        ),
      ],
    );
    final r = rig(copy: copy);
    r.transport.fail(TransportException('offline'));

    r.picker.setQuery('ton');
    await settle();

    expect(namesOf(r.picker), ['Tono']);
  });

  group('the list kept for the offline till', () {
    TransportResponse page(List<Map<String, Object?>> people, {String? next}) =>
        TransportResponse(
          status: 200,
          headers: _json,
          body: jsonEncode({
            'data': people,
            'meta': {'next_cursor': next},
          }),
        );

    TillCopy copyOf(FakeTillCacheStore store, {String company = 'comp_1'}) =>
        TillCopy(
          store: store,
          companyId: company,
          outletId: 'out_1',
          now: () => settledAt,
        );

    test('is every page, of those still active, by name only', () async {
      final store = FakeTillCacheStore();
      final r = rig(copy: copyOf(store));
      r.transport
        ..respond(page([person('s_1', 'Sari', phone: '0811')], next: 'c2'))
        ..respond(
          page([
            person('s_2', 'Dulu', active: false),
            person('s_3', 'Tono'),
          ], next: 'c3'),
        )
        ..respond(page([person('s_4', 'Wati')]));

      await r.picker.open();
      expect(namesOf(r.picker), ['Sari']);
      await settle();

      expect(
        [
          for (final request in r.transport.requests)
            uriOf(request).queryParameters['next_cursor'],
        ],
        [null, 'c2', 'c3'],
      );
      expect((await store.read('comp_1', 'out_1')).salesPeople?.value, const [
        Contact(id: 's_1', name: 'Sari', type: ContactType.sales),
        Contact(id: 's_3', name: 'Tono', type: ContactType.sales),
        Contact(id: 's_4', name: 'Wati', type: ContactType.sales),
      ]);

      // The till opened again, offline: somebody of the last page is there to pick.
      final offline = rig(copy: copyOf(store));
      offline.transport.fail(TransportException('offline'));
      offline.picker.setQuery('wat');
      await settle();
      expect(namesOf(offline.picker), ['Wati']);
    });

    test('stays whole when a later page cannot be read', () async {
      final store = FakeTillCacheStore();
      final copy = copyOf(store);
      await copy.keep(
        salesPeople: const [
          Contact(id: 's_1', name: 'Sari', type: ContactType.sales),
          Contact(id: 's_4', name: 'Wati', type: ContactType.sales),
        ],
      );
      final r = rig(copy: copy);
      r.transport
        ..respond(page([person('s_1', 'Sari')], next: 'c2'))
        ..fail(TransportException('offline'));

      await r.picker.open();
      await settle();

      expect((await copy.read()).salesPeople?.value.map((c) => c.name), [
        'Sari',
        'Wati',
      ]);
    });

    test('is not followed for ever by a cursor that does not move', () async {
      final r = rig();
      r.transport
        ..respond(page([person('s_1', 'Sari')], next: 'c2'))
        ..respond(page([person('s_2', 'Tono')], next: 'c2'));

      await r.picker.open();
      await settle();

      expect(r.transport.requests, hasLength(2));
    });

    test('is another company\'s no more', () async {
      final store = FakeTillCacheStore();
      await copyOf(store).keep(
        salesPeople: const [
          Contact(id: 's_1', name: 'Sari', type: ContactType.sales),
        ],
      );
      final r = rig(copy: copyOf(store, company: 'comp_2'));
      r.transport.fail(TransportException('offline'));

      await r.picker.open();

      expect(r.picker.state, isA<Failed<List<Contact>>>());
    });

    test('gives way to the server the next time the picker opens', () async {
      final store = FakeTillCacheStore();
      final copy = copyOf(store);
      await copy.keep(
        salesPeople: const [
          Contact(id: 's_1', name: 'Sari', type: ContactType.sales),
        ],
      );
      final r = rig(copy: copy);
      r.transport
        ..fail(TransportException('offline'))
        ..respond(page([person('s_2', 'Tono')]));

      await r.picker.open();
      expect(namesOf(r.picker), ['Sari']);
      await r.picker.open();
      expect(namesOf(r.picker), ['Tono']);
      await r.picker.open();
      expect(r.transport.requests, hasLength(2));
    });
  });

  test('an answer overtaken by a newer search does not land', () async {
    final r = rig();
    r.transport.hold();
    r.transport.respond(ok([person('s_2', 'Baru')]));

    r.picker.setQuery('old');
    await settle();
    r.picker.setQuery('new');
    await settle();
    // The second request already answered; now the first one lands.
    r.transport.release(ok([person('s_1', 'Lama')]));
    await settle();

    expect(namesOf(r.picker), ['Baru']);
  });

  test('a server refusal is shown, not answered from the copy', () async {
    final store = FakeTillCacheStore();
    final copy = TillCopy(
      store: store,
      companyId: 'comp_1',
      outletId: 'out_1',
      now: () => settledAt,
    );
    await copy.keep(
      salesPeople: const [
        Contact(id: 's_1', name: 'Sari', type: ContactType.sales),
      ],
    );
    final r = rig(copy: copy);
    r.transport.respond(fails(400));

    r.picker.setQuery('sar');
    await settle();

    expect(r.picker.state, isA<Failed<List<Contact>>>());
  });

  test('a failed first read can be tried again from the field', () async {
    final r = rig();
    r.transport.fail(TransportException('offline'));
    r.transport.respond(ok([person('s_1', 'Sari')]));

    r.picker.setQuery('sar');
    await settle();
    expect(r.picker.state, isA<Failed<List<Contact>>>());

    r.picker.setQuery('sar');
    await settle();

    expect(namesOf(r.picker), ['Sari']);
  });

  // The retry button used to ask `open()`, which does nothing once a page has been read.
  test(
    'retry asks again for the text in the field after a failed search',
    () async {
      final r = rig();
      r.transport.respond(ok([person('s_1', 'Sari')]));
      r.transport.respond(fails(500));
      r.transport.hold();

      await r.picker.open();
      r.picker.setQuery('ton');
      await settle();
      expect(r.picker.state, isA<Failed<List<Contact>>>());

      final retried = r.picker.retry();
      await settle();
      expect(r.picker.state, isA<Loading<List<Contact>>>());
      r.transport.release(ok([person('s_2', 'Tono')]));
      await retried;

      expect(namesOf(r.picker), ['Tono']);
      expect(uriOf(r.transport.requests.last).queryParameters['q'], 'ton');
    },
  );

  test('retry asks once, for text typed since the search failed', () async {
    final r = rig();
    r.transport.respond(ok([person('s_1', 'Sari')]));
    r.transport.respond(fails(500));
    r.transport.respond(ok([person('s_2', 'Tono')]));

    await r.picker.open();
    r.picker.setQuery('tan');
    await settle();
    r.picker.setQuery('ton');
    await r.picker.retry();
    await settle();

    expect(namesOf(r.picker), ['Tono']);
    expect(r.transport.requests, hasLength(3));
    expect(uriOf(r.transport.requests.last).queryParameters['q'], 'ton');
  });

  test('clearing the field while a search is out drops that search', () async {
    final r = rig();
    r.transport.respond(ok([person('s_1', 'Sari'), person('s_2', 'Budi')]));
    r.transport.hold();
    r.transport.respond(ok([person('s_1', 'Sari'), person('s_2', 'Budi')]));

    await r.picker.open();
    r.picker.setQuery('bud');
    await settle();
    r.picker.setQuery('');
    await settle();
    r.transport.release(ok([person('s_2', 'Budi')]));
    await settle();

    expect(namesOf(r.picker), ['Sari', 'Budi']);
  });

  test('a refresh brings a new salesperson, and keeps the page', () async {
    final r = rig();
    r.transport.respond(ok([person('s_1', 'Sari')]));
    r.transport.respond(ok([person('s_1', 'Sari'), person('s_9', 'Baru')]));

    await r.picker.open();
    expect(await r.picker.refresh(), isNull);
    await settle();

    expect(namesOf(r.picker), ['Sari', 'Baru']);
    expect(
      (await r.store.read(
        'comp_1',
        'out_1',
      )).salesPeople?.value.map((c) => c.id),
      ['s_1', 's_9'],
    );
  });

  test('a refresh that fails keeps the rows and says why', () async {
    final r = rig();
    r.transport.respond(ok([person('s_1', 'Sari')]));
    r.transport.respond(fails(500));

    await r.picker.open();
    expect(await r.picker.refresh(), isNotNull);

    expect(namesOf(r.picker), ['Sari']);
  });

  test('a refresh answered from the copy is reported as failed', () async {
    final r = rig();
    r.transport.respond(ok([person('s_1', 'Sari')]));
    r.transport.fail(TransportException('offline'));

    await r.picker.open();
    await settle();

    expect(await r.picker.refresh(), isA<TransportException>());
    expect(namesOf(r.picker), ['Sari']);
  });

  test('opening twice reads once, like the customer picker', () async {
    final r = rig();
    r.transport.respond(ok([person('s_1', 'Sari')]));

    await r.picker.open();
    await r.picker.open();

    expect(r.transport.requests, hasLength(1));
    expect(namesOf(r.picker), ['Sari']);
  });
}
