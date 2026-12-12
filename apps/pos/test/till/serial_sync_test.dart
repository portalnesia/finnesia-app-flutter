/*
 * Copyright (c) Portalnesia - All Rights Reserved
 * Unauthorized copying of this file, via any medium is strictly prohibited
 * Proprietary and confidential
 * Written by Putu Aditya <aditya@portalnesia.com>
 */

import 'dart:async';

import 'package:fake_async/fake_async.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:pn_pos/src/pos_serial_cache.dart';
import 'package:pn_pos/src/pos_serial_cache_fake.dart';
import 'package:pn_types/src/api/api_error.dart';
import 'package:pn_types/src/api/transport.dart';
import 'package:pn_types/src/pos_serial.dart';
import 'package:pos/till/serial_sync.dart';

// Written new, after `PricingSync` (KONTRAK-POS-FLUTTER §4.4). The rhythm is the web hook's
// (`use-pos-serial-sync.ts`): read the stored list at once, ask when the till or a shift opens,
// after a sale went through (here or from the queue), every five minutes, and every minute while
// the server cannot be reached (the till has no "online" event). What a read does to the list is
// `runSerialSync` of `pn_pos`, tested there; here only that the till calls it right.

const minute = Duration(minutes: 1);

POSSerialNumber imei(String id, String number, {num quantity = 1}) =>
    POSSerialNumber(
      serialNumberId: id,
      productId: 'p_hp',
      number: number,
      kind: SerialTracking.unique,
      quantity: quantity,
    );

POSSerialSyncResponse answer({
  List<POSSerialNumber> numbers = const [],
  List<String> removed = const [],
  String warehouseId = 'wh_1',
  String syncedAt = '2026-12-12T03:00:00Z',
  bool enabled = true,
}) => POSSerialSyncResponse(
  enabled: enabled,
  warehouseId: warehouseId,
  serialNumbers: numbers,
  removedIds: removed,
  syncedAt: syncedAt,
);

void main() {
  late FakeSerialCacheStore store;
  late List<Map<String, Object?>> asked;
  late List<POSSerialSyncResponse> answers;

  /// What the next read throws instead of answering, or null.
  late Object? failure;

  setUp(() {
    store = FakeSerialCacheStore();
    asked = [];
    answers = [];
    failure = null;
  });

  SerialSync rig({
    String? warehouseId = 'wh_1',
    Future<bool> Function()? fetchRequired,
    Future<List<POSSerialNumber>> Function(Map<String, Object?> query)?
    fetchLookup,
  }) => SerialSync(
    store: store,
    companyId: 'co_1',
    outletId: 'out_1',
    warehouseId: warehouseId,
    fetch: (query) async {
      asked.add(query);
      if (failure case final f?) throw f;
      return answers.isEmpty ? answer() : answers.removeAt(0);
    },
    fetchRequired: fetchRequired,
    fetchLookup: fetchLookup,
  );

  test('the stored list is in use before the server answers', () {
    fakeAsync((async) {
      store.write(
        'co_1',
        'out_1',
        SerialCache(
          numbers: [imei('s1', 'IMEI-1')],
          syncedAt: '2026-12-12T01:00:00Z',
          warehouseId: 'wh_1',
        ),
      );
      failure = TransportException('offline');
      final sync = rig();
      sync.start();
      async.flushMicrotasks();

      expect(sync.enabled, isTrue);
      expect(sync.numbers.map((n) => n.number), ['IMEI-1']);
      sync.dispose();
    });
  });

  test('never synced is off: no list, nothing required', () {
    fakeAsync((async) {
      failure = TransportException('offline');
      final sync = rig();
      sync.start();
      async.flushMicrotasks();

      expect(sync.enabled, isFalse);
      expect(sync.required, isFalse);
      expect(sync.numbers, isEmpty);
      sync.dispose();
    });
  });

  test(
    'asks for the outlet and the shift warehouse, then only for what changed',
    () {
      fakeAsync((async) {
        answers = [
          answer(numbers: [imei('s1', 'IMEI-1'), imei('s2', 'IMEI-2')]),
          answer(removed: ['s1'], syncedAt: '2026-12-12T03:05:00Z'),
        ];
        final sync = rig();
        var told = 0;
        sync.addListener(() => told++);
        sync.start();
        async.flushMicrotasks();

        expect(asked.first, {'outlet_id': 'out_1', 'warehouse_id': 'wh_1'});
        expect(sync.numbers.map((n) => n.number), ['IMEI-1', 'IMEI-2']);
        expect(told, greaterThan(0));

        async.elapse(minute * 5);
        expect(asked[1], {
          'outlet_id': 'out_1',
          'warehouse_id': 'wh_1',
          'since': '2026-12-12T03:00:00Z',
        });
        expect(sync.numbers.map((n) => n.number), ['IMEI-2']);
        sync.dispose();
      });
    },
  );

  test('without a shift warehouse only the outlet is named', () {
    fakeAsync((async) {
      final sync = rig(warehouseId: null);
      sync.start();
      async.flushMicrotasks();

      expect(asked.single, {'outlet_id': 'out_1'});
      sync.dispose();
    });
  });

  test('another warehouse reads the whole list again, not from where the old one left off', () {
    fakeAsync((async) {
      answers = [
        answer(numbers: [imei('s1', 'IMEI-1')]),
        answer(numbers: [imei('s9', 'IMEI-9')], warehouseId: 'wh_2'),
      ];
      final sync = rig();
      sync.start();
      async.flushMicrotasks();

      sync.setWarehouse('wh_2');
      async.flushMicrotasks();

      expect(asked[1], {'outlet_id': 'out_1', 'warehouse_id': 'wh_2'});
      expect(sync.numbers.map((n) => n.number), ['IMEI-9']);
      sync.dispose();
    });
  });

  test('a list of the old warehouse is not offered once the shift moved', () {
    fakeAsync((async) {
      answers = [
        answer(numbers: [imei('s1', 'IMEI-1')]),
      ];
      final sync = rig();
      sync.start();
      async.flushMicrotasks();

      failure = TransportException('offline');
      sync.setWarehouse('wh_2');
      async.flushMicrotasks();

      expect(sync.numbers, isEmpty);
      expect(sync.enabled, isFalse);
      sync.dispose();
    });
  });

  test('the add-on switched off empties the list and the store', () {
    fakeAsync((async) {
      answers = [
        answer(numbers: [imei('s1', 'IMEI-1')]),
        answer(enabled: false),
      ];
      final sync = rig();
      sync.start();
      async.flushMicrotasks();
      expect(sync.enabled, isTrue);

      sync.refresh();
      async.flushMicrotasks();

      expect(sync.enabled, isFalse);
      expect(sync.numbers, isEmpty);
      expect(store.read('co_1', 'out_1'), completion(isNull));
      async.flushMicrotasks();
      sync.dispose();
    });
  });

  test('a failed read keeps the list, and asks every minute until one gets through', () {
    fakeAsync((async) {
      answers = [
        answer(numbers: [imei('s1', 'IMEI-1')]),
      ];
      final sync = rig();
      sync.start();
      async.flushMicrotasks();
      expect(asked, hasLength(1));

      failure = TransportException('offline');
      async.elapse(minute * 5);
      expect(asked, hasLength(2));
      expect(sync.numbers.map((n) => n.number), ['IMEI-1']);

      async.elapse(minute);
      expect(asked, hasLength(3));

      failure = null;
      async.elapse(minute);
      expect(asked, hasLength(4));
      async.elapse(minute * 4);
      expect(asked, hasLength(4));
      async.elapse(minute);
      expect(asked, hasLength(5));
      sync.dispose();
    });
  });

  test(
    'an error answer reached the server: the next ask is five minutes away',
    () {
      fakeAsync((async) {
        failure = ApiError('Forbidden', status: 403);
        final sync = rig();
        sync.start();
        async.flushMicrotasks();

        async.elapse(minute * 4);
        expect(asked, hasLength(1));
        async.elapse(minute);
        expect(asked, hasLength(2));
        sync.dispose();
      });
    },
  );

  test('refresh asks again at once (after a sale, after the queue sent)', () {
    fakeAsync((async) {
      final sync = rig();
      sync.start();
      async.flushMicrotasks();
      expect(asked, hasLength(1));

      sync.refresh();
      async.flushMicrotasks();
      expect(asked, hasLength(2));
      sync.dispose();
    });
  });

  test('a refresh while a read is out asks once more after it, not never', () {
    fakeAsync((async) {
      final held = Completer<POSSerialSyncResponse>();
      var calls = 0;
      final sync = SerialSync(
        store: store,
        companyId: 'co_1',
        outletId: 'out_1',
        fetch: (_) {
          calls++;
          return calls == 1 ? held.future : Future.value(answer());
        },
      );
      sync.start();
      async.flushMicrotasks();
      sync.refresh();
      sync.refresh();
      async.flushMicrotasks();
      expect(calls, 1);

      held.complete(answer());
      async.flushMicrotasks();
      expect(calls, 2);
      sync.dispose();
    });
  });

  group('numbers required', () {
    test('read with the list', () {
      fakeAsync((async) {
        final sync = rig(fetchRequired: () async => true);
        sync.start();
        async.flushMicrotasks();
        expect(sync.required, isTrue);
        sync.dispose();
      });
    });

    test('a failed read keeps what was read before', () {
      fakeAsync((async) {
        var fail = false;
        final sync = rig(
          fetchRequired: () async {
            if (fail) throw TransportException('offline');
            return true;
          },
        );
        sync.start();
        async.flushMicrotasks();
        fail = true;
        sync.refresh();
        async.flushMicrotasks();
        expect(sync.required, isTrue);
        sync.dispose();
      });
    });

    test('only while the add-on is on', () {
      fakeAsync((async) {
        answers = [answer(enabled: false)];
        final sync = rig(fetchRequired: () async => true);
        sync.start();
        async.flushMicrotasks();
        expect(sync.required, isFalse);
        sync.dispose();
      });
    });
  });

  test('a lookup names the place and the trimmed code', () {
    fakeAsync((async) {
      Map<String, Object?>? query;
      final sync = rig(
        fetchLookup: (q) async {
          query = q;
          return [imei('s1', 'IMEI-1')];
        },
      );
      List<POSSerialNumber>? found;
      sync.lookup(' IMEI-1 ').then((v) => found = v);
      async.flushMicrotasks();

      expect(query, {
        'outlet_id': 'out_1',
        'warehouse_id': 'wh_1',
        'code': 'IMEI-1',
      });
      expect(found!.single.number, 'IMEI-1');
      sync.dispose();
    });
  });

  test('an answer after it was disposed is not written', () {
    fakeAsync((async) {
      final held = Completer<POSSerialSyncResponse>();
      final sync = SerialSync(
        store: store,
        companyId: 'co_1',
        outletId: 'out_1',
        fetch: (_) => held.future,
      );
      sync.start();
      async.flushMicrotasks();
      sync.dispose();
      held.complete(answer(numbers: [imei('s1', 'IMEI-1')]));
      async.flushMicrotasks();

      expect(store.writes, 0);
      async.elapse(minute * 30);
      expect(store.writes, 0);
    });
  });

  test('stops asking once disposed', () {
    fakeAsync((async) {
      final sync = rig();
      sync.start();
      async.flushMicrotasks();
      sync.dispose();
      async.elapse(minute * 30);
      expect(asked, hasLength(1));
    });
  });

  test('a till not paired to an outlet asks nothing', () {
    fakeAsync((async) {
      final sync = SerialSync(
        store: store,
        companyId: 'co_1',
        outletId: '',
        fetch: (query) async {
          asked.add(query);
          return answer();
        },
      );
      sync.start();
      async.flushMicrotasks();
      expect(asked, isEmpty);
      sync.dispose();
    });
  });

  // The till's refresh says which lists it could not read again; the numbers are one of them.
  group('the last failure', () {
    test('is why the last ask could not bring the list in', () {
      fakeAsync((async) {
        failure = TransportException('offline');
        final sync = rig();

        sync.start();
        async.flushMicrotasks();

        expect(sync.lastFailure, isA<TransportException>());
        sync.dispose();
      });
    });

    test('is cleared by an ask that gets through', () {
      fakeAsync((async) {
        failure = ApiError('down', status: 503);
        final sync = rig();
        sync.start();
        async.flushMicrotasks();
        expect(sync.lastFailure, isA<ApiError>());

        failure = null;
        sync.sync();
        async.flushMicrotasks();

        expect(sync.lastFailure, isNull);
        sync.dispose();
      });
    });

    test('a 403 is an answer, not a failure', () {
      fakeAsync((async) {
        failure = ApiError('no', status: 403);
        final sync = rig();

        sync.start();
        async.flushMicrotasks();

        expect(sync.lastFailure, isNull);
        sync.dispose();
      });
    });
  });
}
