/*
 * Copyright (c) Portalnesia - All Rights Reserved
 * Unauthorized copying of this file, via any medium is strictly prohibited
 * Proprietary and confidential
 * Written by Putu Aditya <aditya@portalnesia.com>
 */

import 'dart:async';

import 'package:fake_async/fake_async.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:pn_types/src/addon.dart';
import 'package:pn_types/src/api/api_error.dart';
import 'package:pn_types/src/api/transport.dart';
import 'package:pos/native/menu_options/menu_options_cache_fake.dart';
import 'package:pos/till/menu_options_sync.dart';

import '../support/menu_options.dart';

// The rhythm is `PricingSync`'s (`pricing_sync_test.dart`): the copy on the tablet at once, the
// server when the till opens, every five minutes, and every minute while it cannot be reached.

const minute = Duration(minutes: 1);

void main() {
  late FakeMenuOptionsCacheStore store;
  late int asked;
  late Object? failure;

  setUp(() {
    store = FakeMenuOptionsCacheStore();
    asked = 0;
    failure = null;
  });

  MenuOptionsSync rig({String outletId = 'out_1'}) => MenuOptionsSync(
    store: store,
    companyId: 'co_1',
    outletId: outletId,
    fetch: () async {
      asked++;
      if (failure case final f?) throw f;
      return menuOptions;
    },
  );

  test('nothing is offered until something was loaded', () {
    expect(rig().options, isNull);
  });

  test('takes the answer, keeps it on the tablet, and tells listeners', () {
    fakeAsync((async) {
      final sync = rig();
      var told = 0;
      sync.addListener(() => told++);

      sync.start();
      async.flushMicrotasks();

      expect(sync.options, menuOptions);
      expect(told, 1);
      expect(store.writes, 1);
      sync.dispose();
    });
  });

  test('offline it offers what was loaded last, for this outlet only', () {
    fakeAsync((async) {
      store.write('co_1', 'out_1', menuOptions);
      failure = TransportException('offline');
      final here = rig()..start();
      final elsewhere = rig(outletId: 'out_2')..start();
      async.flushMicrotasks();

      expect(here.options, menuOptions);
      expect(here.isUsingStored, isTrue);
      expect(elsewhere.options, isNull);
      here.dispose();
      elsewhere.dispose();
    });
  });

  test('a copy that cannot be read or written costs only the copy', () {
    fakeAsync((async) {
      store
        ..failRead = true
        ..failWrite = true;
      final sync = rig()..start();
      async.flushMicrotasks();

      expect(sync.options, menuOptions);
      sync.dispose();
    });
  });

  // A server from before add-ons answers 404, and a role without them 403: the till sells as it
  // always did, says nothing about it, and does not ask every minute.
  for (final status in [403, 404]) {
    test('a $status leaves the till without add-ons, in silence', () {
      fakeAsync((async) {
        failure = ApiError('no', status: status);
        final sync = rig()..start();
        async.flushMicrotasks();

        expect(sync.options, isNull);
        expect(sync.lastFailure, isNull);
        async.elapse(minute * 4);
        expect(asked, 1);
        async.elapse(minute);
        expect(asked, 2);
        sync.dispose();
      });
    });
  }

  test('an answer of another shape is not taken over the copy', () {
    fakeAsync((async) {
      store.write('co_1', 'out_1', menuOptions);
      failure = TypeError();
      final sync = rig()..start();
      async.flushMicrotasks();

      expect(sync.options, menuOptions);
      sync.dispose();
    });
  });

  test('asks every minute while it cannot be reached, every five after', () {
    fakeAsync((async) {
      failure = TransportException('offline');
      final sync = rig()..start();
      async.flushMicrotasks();
      async.elapse(minute);
      expect(asked, 2);

      failure = null;
      async.elapse(minute);
      expect(asked, 3);
      expect(sync.isUsingStored, isFalse);
      async.elapse(minute * 4);
      expect(asked, 3);
      async.elapse(minute);
      expect(asked, 4);
      sync.dispose();
    });
  });

  test('an answer after it was disposed is not put back on the tablet', () {
    fakeAsync((async) {
      final answer = Completer<POSMenuOptionsResponse>();
      final sync = MenuOptionsSync(
        store: store,
        companyId: 'co_1',
        outletId: 'out_1',
        fetch: () => answer.future,
      )..start();
      async.flushMicrotasks();
      sync.dispose();

      answer.complete(menuOptions);
      async.elapse(minute * 30);

      expect(store.writes, 0);
    });
  });

  test('a till that is not paired to an outlet asks nothing', () {
    fakeAsync((async) {
      final sync = rig(outletId: '')..start();
      async.elapse(minute * 10);
      expect(asked, 0);
      sync.dispose();
    });
  });
}
