/*
 * Copyright (c) Portalnesia - All Rights Reserved
 * Unauthorized copying of this file, via any medium is strictly prohibited
 * Proprietary and confidential
 * Written by Putu Aditya <aditya@portalnesia.com>
 */

import 'dart:convert';

import 'package:flutter/foundation.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:pn_pos/src/pos_till_cache.dart';
import 'package:pn_pos/src/pos_till_cache_fake.dart';
import 'package:pn_types/src/api/client.dart';
import 'package:pn_types/src/api/endpoints/features.dart';
import 'package:pn_types/src/api/transport.dart';
import 'package:pn_types/src/api/transport_fake.dart';
import 'package:pos/till/activity_items_controller.dart';
import 'package:pos/till/till_copy.dart';

const _json = {'content-type': 'application/json'};

TransportResponse _ok(Object? data, [Map<String, Object?>? meta]) =>
    TransportResponse(
      status: 200,
      headers: _json,
      body: jsonEncode({'data': data, 'meta': ?meta}),
    );

TransportResponse features({bool active = true}) => _ok([
  {
    'feature_id': 'feat_activity_schedule',
    'is_active': active,
    'expired_at': null,
  },
]);

TransportResponse page({bool enabled = true, int unpaid = 0, String? next}) =>
    _ok(
      {'enabled': enabled, 'items': null},
      {'unpaid_count': unpaid, 'next_cursor': next},
    );

/// What a server from before the list of visits answers to its address.
TransportResponse noSuchAddress([int status = 404]) => TransportResponse(
  status: status,
  headers: _json,
  body: jsonEncode({
    'error': {'code': 101, 'key': 'endpoint_not_found', 'message': 'x'},
  }),
);

({ActivityItemsController controller, FakeApiTransport transport}) rig({
  TillCacheStore? store,
  Listenable? changes,
}) {
  final transport = FakeApiTransport();
  final client = ApiClient(transport: transport, language: () => 'id');
  final controller = ActivityItemsController(
    api: client,
    outletId: 'out_1',
    copy: TillCopy(
      store: store,
      companyId: 'comp_1',
      outletId: 'out_1',
      now: () => _at,
    ),
    loadFeatures: () => FeaturesApi.company.call(client),
    // Early morning: the day asked for is the device's, not UTC's.
    now: () => DateTime(2026, 12, 23, 0, 30),
    changes: changes,
  );
  addTearDown(controller.dispose);
  return (controller: controller, transport: transport);
}

final _at = DateTime(2026, 12, 23);

Future<FakeTillCacheStore> keeping(bool on) async {
  final store = FakeTillCacheStore();
  await store.write(
    'comp_1',
    'out_1',
    TillCache(
      activitySchedule: TillCachePart(value: on, savedAt: _at),
    ),
  );
  return store;
}

void main() {
  test('a till opened offline shows what was kept', () async {
    final r = rig(store: await keeping(true));
    r.transport.fail(TransportException('offline'));

    await r.controller.refresh();

    expect(r.controller.isOn, isTrue);
    expect(r.controller.unpaidCount, 0);
  });

  test('a till opened offline that never read the add-on stays off', () async {
    final r = rig(store: FakeTillCacheStore());
    r.transport.fail(TransportException('offline'));

    await r.controller.refresh();

    expect(r.controller.isOn, isFalse);
  });

  test('the answer replaces what was kept, and is kept in turn', () async {
    final store = await keeping(true);
    final r = rig(store: store);
    r.transport.respond(features(active: false));

    await r.controller.refresh();
    await pumpEventQueue();

    expect(r.controller.isOn, isFalse);
    final kept = await store.read('comp_1', 'out_1');
    expect(kept.activitySchedule?.value, isFalse);
  });

  test('is off until the company is known to have the add-on', () async {
    final r = rig();
    expect(r.controller.isOn, isFalse);

    r.transport.respond(features(active: false));
    await r.controller.refresh();

    expect(r.controller.isOn, isFalse);
    // Nothing to count: the activity items are not asked for.
    expect(r.transport.requests, hasLength(1));
  });

  // Without the marker the server gives a charge in another unit back as pieces.
  test(
    'asks for the charges of a visit in the units they were written in',
    () async {
      final r = rig();
      r.transport.respond(
        _ok({
          'item': {
            'id': 'act_1',
            'type_name': 'Servis',
            'activity_date': '2026-12-23',
          },
          'lines': <Object>[],
          'unavailable': <Object>[],
        }),
      );

      await r.controller.readCharges('act_1');

      expect(
        r.transport.requests.single.path,
        '/api/v1/pos/activity-items/act_1?outlet_id=out_1&units=1',
      );
    },
  );

  test('reads the unpaid count of the device day, one row of it', () async {
    final r = rig();
    r.transport
      ..respond(features())
      ..respond(page(unpaid: 3));

    await r.controller.refresh();

    expect(r.controller.isOn, isTrue);
    expect(r.controller.unpaidCount, 3);
    expect(
      r.transport.requests.last.path,
      '/api/v1/pos/activity-items?outlet_id=out_1&date=2026-12-23&page_size=1',
    );
  });

  test('a change told by the server reads the count again', () async {
    final changes = ValueNotifier(0);
    addTearDown(changes.dispose);
    final r = rig(changes: changes);

    // Nothing is offered yet, so there is nothing to count.
    changes.value++;
    await pumpEventQueue();
    expect(r.transport.requests, isEmpty);

    r.transport
      ..respond(features())
      ..respond(page(unpaid: 1))
      ..respond(page(unpaid: 2));
    await r.controller.refresh();
    changes.value++;
    await pumpEventQueue();

    expect(r.controller.unpaidCount, 2);
  });

  test('is off when the server answers that it is not enabled', () async {
    final r = rig();
    r.transport
      ..respond(features())
      ..respond(page(enabled: false));

    await r.controller.refresh();

    expect(r.controller.isOn, isFalse);
  });

  test('keeps the button and the count when a later read fails', () async {
    final r = rig();
    r.transport
      ..respond(features())
      ..respond(page(unpaid: 2))
      ..fail(TransportException('offline'))
      ..fail(TransportException('offline'));

    await r.controller.refresh();
    await r.controller.refresh();

    expect(r.controller.isOn, isTrue);
    expect(r.controller.unpaidCount, 2);
  });

  test('an older read that arrives late does not undo a newer count', () async {
    final r = rig();
    r.transport
      ..respond(features())
      ..respond(page(unpaid: 3));
    await r.controller.refresh();

    r.transport
      ..hold()
      ..respond(page(unpaid: 1));
    final late = r.controller.refreshCount();
    await r.controller.refreshCount();
    r.transport.release(page(unpaid: 3));
    await late;

    expect(r.controller.unpaidCount, 1);
  });

  test('keeps the button when the count alone cannot be read', () async {
    final r = rig();
    r.transport
      ..respond(features())
      ..fail(TransportException('offline'));

    await r.controller.refresh();

    expect(r.controller.isOn, isTrue);
    expect(r.controller.unpaidCount, 0);
  });

  group('a server from before the list of visits', () {
    test('never shows the button, though the company has the add-on', () async {
      final store = FakeTillCacheStore();
      final r = rig(store: store);
      final shown = <bool>[];
      r.controller.addListener(() => shown.add(r.controller.isOn));
      r.transport
        ..respond(features())
        ..respond(noSuchAddress());

      await r.controller.refresh();
      await pumpEventQueue();

      expect(r.controller.isOn, isFalse);
      expect(shown, isNot(contains(true)));
      // Nor when the till is next opened offline.
      final kept = await store.read('comp_1', 'out_1');
      expect(kept.activitySchedule?.value, isFalse);
    });

    test('shows the button at the next refresh once it is updated', () async {
      final store = FakeTillCacheStore();
      final r = rig(store: store);
      r.transport
        ..respond(features())
        ..respond(noSuchAddress())
        ..respond(features())
        ..respond(page(unpaid: 2));

      await r.controller.refresh();
      await r.controller.refresh();
      await pumpEventQueue();

      expect(r.controller.isOn, isTrue);
      expect(r.controller.unpaidCount, 2);
      final kept = await store.read('comp_1', 'out_1');
      expect(kept.activitySchedule?.value, isTrue);
    });

    test('takes away a button that was kept from before', () async {
      final r = rig(store: await keeping(true));
      r.transport
        ..respond(features())
        ..respond(noSuchAddress());

      await r.controller.refresh();

      expect(r.controller.isOn, isFalse);
    });
  });

  test('a refusal about a record is not a missing address', () async {
    final r = rig();
    r.transport
      ..respond(features())
      ..respond(
        TransportResponse(
          status: 404,
          headers: _json,
          body: jsonEncode({
            'error': {'key': 'outlet_not_found', 'message': 'x'},
          }),
        ),
      );

    await r.controller.refresh();

    expect(r.controller.isOn, isTrue);
  });

  test('counting again after a sale does not read the add-on again', () async {
    final r = rig();
    r.transport
      ..respond(features())
      ..respond(page(unpaid: 2))
      ..respond(page(unpaid: 1));
    await r.controller.refresh();

    await r.controller.refreshCount();

    expect(r.controller.unpaidCount, 1);
    expect(r.transport.requests, hasLength(3));
  });

  test('there is nothing to count without the add-on', () async {
    final r = rig();

    await r.controller.refreshCount();

    expect(r.transport.requests, isEmpty);
  });

  test('a page read for the picker updates the count', () async {
    final r = rig();
    r.transport
      ..respond(features())
      ..respond(page(unpaid: 2))
      ..respond(page(unpaid: 5, next: 'cur_2'));
    await r.controller.refresh();

    final next = await r.controller.readPage(' budi ', 'cur_1');

    expect(next.nextCursor, 'cur_2');
    expect(r.controller.unpaidCount, 5);
    expect(
      r.transport.requests.last.path,
      '/api/v1/pos/activity-items?outlet_id=out_1&date=2026-12-23&q=budi'
      '&next_cursor=cur_1',
    );
  });
}
