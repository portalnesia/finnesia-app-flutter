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
import 'package:pn_types/src/native/store_fake.dart';
import 'package:pn_types/src/native/store_port.dart';
import 'package:pn_types/src/pos.dart';
import 'package:pos/printer/receipt_layouts.dart';

// The receipt layouts on the tablet (`plan/struk-kustom/KONTRAK.md` §6 in `finnesia-monorepo`):
// the last settings read decide, per company, online or not.

const everywhere = POSReceiptLayout(id: 'all');
const ofBranch = POSReceiptLayout(id: 'branch', branchIds: ['b1']);
const ofOutlet = POSReceiptLayout(id: 'outlet', outletIds: ['out_1']);

POSPreferences settings(List<POSReceiptLayout> layouts) =>
    POSPreferences(requireShift: true, receiptLayouts: layouts);

TransportResponse outlet({String? branchId}) => TransportResponse(
  status: 200,
  headers: const {'content-type': 'application/json'},
  body: jsonEncode({
    'data': {'id': 'out_1', 'name': 'Pusat', 'branch_id': ?branchId},
  }),
);

class Rig {
  final transport = FakeApiTransport();
  final cache = FakeTillCacheStore();
  final store = FakeStorePort();
  ({String companyId, String outletId})? place = (
    companyId: 'co_1',
    outletId: 'out_1',
  );

  /// A new keeper over the same tablet: the app opened again.
  ReceiptLayoutKeeper open() => ReceiptLayoutKeeper(
    client: ApiClient(transport: transport, language: () => 'id'),
    cache: cache,
    place: () => place,
    store: store,
    now: () => DateTime.utc(2027),
  );
}

Future<String?> picked(
  ReceiptLayoutKeeper keeper, {
  String outletId = 'out_1',
  String? branchId,
  POSPreferences? read,
}) async => (await keeper.forPrint(
  outletId: outletId,
  branchId: branchId,
  read: read,
))?.id;

void main() {
  test('nothing ever read is the standard receipt', () async {
    final r = Rig();
    expect(await picked(r.open()), isNull);
    expect(r.transport.requests, isEmpty);
  });

  test('a till opened offline prints the layout kept earlier', () async {
    final r = Rig();
    await r.open().keep(settings([everywhere, ofOutlet]));

    final offline = r.open();
    expect(await picked(offline), 'outlet');
    expect(await picked(offline, outletId: 'out_9'), 'all');
    expect(r.transport.requests, isEmpty);
  });

  test('another company on the same tablet gets its own', () async {
    final r = Rig();
    final keeper = r.open();
    await keeper.keep(settings([everywhere]));
    r.place = (companyId: 'co_2', outletId: 'out_1');
    expect(await picked(keeper), isNull);
    r.place = null;
    expect(await picked(keeper), isNull);
  });

  test('settings read for the print win and are kept', () async {
    final r = Rig();
    final keeper = r.open();
    await keeper.keep(settings([everywhere]));

    expect(await picked(keeper, read: settings([ofOutlet])), 'outlet');
    expect(await picked(keeper), 'outlet');
    expect(await picked(r.open()), 'outlet');
  });

  test('layouts taken away in the settings are gone from the copy', () async {
    final r = Rig();
    final keeper = r.open();
    await keeper.keep(settings([everywhere]));
    expect(await picked(keeper, read: settings(const [])), isNull);
    expect(await picked(r.open()), isNull);
  });

  test('the same settings again are not written again', () async {
    final r = Rig();
    final keeper = r.open();
    await keeper.keep(settings([everywhere]));
    final writes = r.cache.writes;
    await keeper.keep(settings([everywhere]));
    expect(r.cache.writes, writes);
  });

  group('the branch of the outlet', () {
    test('is asked only when a layout names a branch', () async {
      final r = Rig();
      await r.open().keep(settings([everywhere, ofOutlet]));
      expect(r.transport.requests, isEmpty);

      r.transport.respond(outlet(branchId: 'b1'));
      await r.open().keep(settings([everywhere, ofBranch]));
      expect(r.transport.requests, hasLength(1));
    });

    test('is kept for a bill printed offline later', () async {
      final r = Rig();
      r.transport.respond(outlet(branchId: 'b1'));
      await r.open().keep(settings([everywhere, ofBranch]));

      expect(await picked(r.open()), 'branch');
      // Another outlet's sale is not in this outlet's branch for all the till knows.
      expect(await picked(r.open(), outletId: 'out_9'), 'all');
      expect(r.transport.requests, hasLength(1));
    });

    test('a recorded sale says its own', () async {
      final r = Rig();
      r.transport.respond(outlet(branchId: 'b1'));
      final keeper = r.open();
      await keeper.keep(settings([everywhere, ofBranch]));
      expect(await picked(keeper, branchId: 'b2'), 'all');
      expect(await picked(keeper, branchId: ''), 'branch');
    });

    test('a failed read keeps the branch known before', () async {
      final r = Rig();
      r.transport.respond(outlet(branchId: 'b1'));
      await r.open().keep(settings([ofBranch]));
      r.transport.fail(TransportException('offline'));
      await r.open().keep(settings([ofBranch]));
      expect(await picked(r.open()), 'branch');
    });

    test('an unreadable store is an unknown branch, not a failure', () async {
      final r = Rig();
      await r.open().keep(settings([everywhere]));
      r.store.failNext(StoreException('unreadable'));
      expect(await picked(r.open()), 'all');
    });
  });
}
