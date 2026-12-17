/*
 * Copyright (c) Portalnesia - All Rights Reserved
 * Unauthorized copying of this file, via any medium is strictly prohibited
 * Proprietary and confidential
 * Written by Putu Aditya <aditya@portalnesia.com>
 */

import 'dart:convert';

import 'package:flutter_test/flutter_test.dart';
import 'package:pn_pos/src/pos_till_cache.dart';
import 'package:pn_pos/src/pos_till_cache_fake.dart';
import 'package:pn_types/src/api/client.dart';
import 'package:pn_types/src/api/transport.dart';
import 'package:pn_types/src/api/transport_fake.dart';
import 'package:pos/till/sales_commission_feature.dart';
import 'package:pos/till/till_copy.dart';

// K2: the add-on status is read once when the till opens, kept as a part, and a failed read
// falls back to what was kept (or off, when nothing was ever kept). The add-on is opt-in, so
// only an explicit active record turns it on: a server that does not know it yet sends none.

final now = DateTime.utc(2026, 12, 16, 9);
final keptAt = DateTime.utc(2026, 12, 15, 9);

const _json = {'content-type': 'application/json'};

TransportResponse ok(Object? data) => TransportResponse(
  status: 200,
  headers: _json,
  body: jsonEncode({'data': data}),
);

Map<String, Object?> record({
  String id = 'feat_sales_commission',
  bool active = true,
  String? expiredAt,
}) => {'feature_id': id, 'is_active': active, 'expired_at': expiredAt};

typedef Rig = ({
  SalesCommissionFeature feature,
  FakeApiTransport transport,
  FakeTillCacheStore store,
});

Future<Rig> rig({bool? kept}) async {
  final transport = FakeApiTransport();
  final store = FakeTillCacheStore();
  if (kept != null) {
    // What a previous till kept, written to the store the copy reads.
    await store.write(
      'comp_1',
      'out_1',
      TillCache(
        salesCommission: TillCachePart(value: kept, savedAt: keptAt),
      ),
    );
  }
  final feature = SalesCommissionFeature(
    api: ApiClient(transport: transport, language: () => 'id'),
    copy: TillCopy(
      store: store,
      companyId: 'comp_1',
      outletId: 'out_1',
      now: () => keptAt,
    ),
  );
  addTearDown(feature.dispose);
  return (feature: feature, transport: transport, store: store);
}

void main() {
  test('an active add-on reads on and is kept', () async {
    final r = await rig();
    r.transport.respond(ok([record(active: true)]));

    expect(await r.feature.read(now: now), isTrue);
    expect(r.feature.isOn.value, isTrue);
    expect(
      (await r.store.read('comp_1', 'out_1')).salesCommission?.value,
      isTrue,
    );
    expect(r.transport.requests.single.path, '/api/v1/company-features');
  });

  test('an inactive add-on reads off and is kept off', () async {
    final r = await rig();
    r.transport.respond(ok([record(active: false)]));

    expect(await r.feature.read(now: now), isFalse);
    expect(r.feature.isOn.value, isFalse);
    expect(
      (await r.store.read('comp_1', 'out_1')).salesCommission?.value,
      isFalse,
    );
  });

  test('an expired add-on reads off', () async {
    final r = await rig();
    r.transport.respond(
      ok([
        record(
          expiredAt: now.subtract(const Duration(days: 1)).toIso8601String(),
        ),
      ]),
    );

    expect(await r.feature.read(now: now), isFalse);
  });

  // A server older than the add-on names no record of it, and drops the `sales_id` a
  // checkout sends: showing the fields there would lose every pick without a word.
  test('a server with no record of the add-on reads off', () async {
    final r = await rig(kept: true);
    r.transport.respond(ok([record(id: 'feat_other')]));

    expect(await r.feature.read(now: now), isFalse);
    expect(r.feature.isOn.value, isFalse);
    expect(
      (await r.store.read('comp_1', 'out_1')).salesCommission?.value,
      isFalse,
    );
  });

  test(
    'what was kept stands in while the first answer is on its way',
    () async {
      final r = await rig(kept: true);
      r.transport.hold();

      final reading = r.feature.read(now: now);
      await Future<void>.delayed(const Duration(milliseconds: 10));
      expect(r.feature.isOn.value, isTrue);

      r.transport.release(ok([record(active: false)]));
      expect(await reading, isFalse);
      expect(r.feature.isOn.value, isFalse);
    },
  );

  test(
    'says why the last read failed, and forgets it once one works',
    () async {
      final r = await rig(kept: true);
      r.transport.fail(TransportException('offline'));
      r.transport.respond(ok([record()]));

      await r.feature.read(now: now);
      expect(r.feature.lastFailure, isA<TransportException>());
      await r.feature.read(now: now);
      expect(r.feature.lastFailure, isNull);
    },
  );

  test('a failed read answers what was kept', () async {
    final r = await rig(kept: true);
    r.transport.fail(TransportException('offline'));

    expect(await r.feature.read(now: now), isTrue);
    expect(r.feature.isOn.value, isTrue);
    expect(
      (await r.store.read('comp_1', 'out_1')).salesCommission?.value,
      isTrue,
    );
  });

  test('a failed read with an off status kept answers off', () async {
    final r = await rig(kept: false);
    r.transport.fail(TransportException('offline'));

    expect(await r.feature.read(now: now), isFalse);
  });

  // The safe default (K2): never read, no connection: no sales UI, and a sale still works.
  test('a failed read with nothing kept reads off', () async {
    final r = await rig();
    r.transport.fail(TransportException('offline'));

    expect(await r.feature.read(now: now), isFalse);
    expect(r.feature.isOn.value, isFalse);
  });

  test('an unparsable answer falls back like a failed read', () async {
    final r = await rig(kept: true);
    r.transport.respond(ok({'not': 'a list'}));

    expect(await r.feature.read(now: now), isTrue);
  });

  test('listeners hear a changed status, and only a changed one', () async {
    final r = await rig();
    var heard = 0;
    r.feature.isOn.addListener(() => heard++);
    r.transport.respond(ok([record(active: true)]));
    r.transport.respond(ok([record(active: true)]));
    r.transport.respond(ok([record(active: false)]));

    await r.feature.read(now: now);
    await r.feature.read(now: now);
    await r.feature.read(now: now);

    expect(heard, 2);
    expect(r.feature.isOn.value, isFalse);
  });
}
