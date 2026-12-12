/*
 * Copyright (c) Portalnesia - All Rights Reserved
 * Unauthorized copying of this file, via any medium is strictly prohibited
 * Proprietary and confidential
 * Written by Putu Aditya <aditya@portalnesia.com>
 */

import 'dart:async';

import 'package:fake_async/fake_async.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:pn_pos/src/pos_pricing_cache.dart';
import 'package:pn_pos/src/pos_pricing_cache_fake.dart';
import 'package:pn_types/src/api/api_error.dart';
import 'package:pn_types/src/api/transport.dart';
import 'package:pn_types/src/pos_promotion.dart';
import 'package:pos/till/pricing_sync.dart';

// Written new: `use-pos-pricing-sync.ts` is a React hook on a browser timer. What is kept is the
// rhythm: read the cache at once, ask the server when the till opens, every five minutes, and
// again when the connection is back (here: every minute while the server could not be reached,
// since the till has no "online" event to listen to).
//
// Time is faked (review 18): the intervals are the real five minutes and one minute, and no test
// waits on a wall clock.

const promos = POSPromotionSyncResponse(
  enabled: true,
  promotions: [POSPromotionRule(id: 'prm_1')],
);

const minute = Duration(minutes: 1);

void main() {
  late FakePricingCacheStore store;
  late int asked;

  /// What the promotions call throws, or null for an answer.
  late Object? failure;

  setUp(() {
    store = FakePricingCacheStore();
    asked = 0;
    failure = null;
  });

  PricingSync rig({void Function()? onReached}) => PricingSync(
    store: store,
    companyId: 'co_1',
    outletId: 'out_1',
    fetchPromotions: () async {
      asked++;
      if (failure case final f?) throw f;
      return promos;
    },
    fetchPriceAdjustments: () async => const POSPriceAdjustmentSyncResponse(),
    onReached: onReached,
  );

  // The till has no "online" event; an ask that got through is the sign the connection is back,
  // and what failed to load offline (the customer's pricing) is read again on it.
  group('telling the till the server was reached', () {
    test('only on an ask that got through, an error answer included', () {
      fakeAsync((async) {
        var reached = 0;
        failure = TransportException('offline');
        final sync = rig(onReached: () => reached++);
        sync.start();
        async.flushMicrotasks();
        expect(reached, 0);

        failure = ApiError('Forbidden', status: 403);
        async.elapse(minute);
        expect(reached, 1);

        failure = null;
        async.elapse(minute * 5);
        expect(reached, 2);
        sync.dispose();
      });
    });

    test('not once disposed', () {
      fakeAsync((async) {
        var reached = 0;
        final answer = Completer<POSPromotionSyncResponse>();
        final sync = PricingSync(
          store: store,
          companyId: 'co_1',
          outletId: 'out_1',
          fetchPromotions: () => answer.future,
          fetchPriceAdjustments: () async =>
              const POSPriceAdjustmentSyncResponse(),
          onReached: () => reached++,
        );
        sync.start();
        async.flushMicrotasks();
        sync.dispose();
        answer.complete(promos);
        async.flushMicrotasks();
        expect(reached, 0);
      });
    });
  });

  test('starts from the cache before the server answers', () {
    fakeAsync((async) {
      store.write('co_1', 'out_1', const PricingSnapshot(promotions: promos));
      failure = TransportException('offline');
      final sync = rig();
      sync.start();
      async.flushMicrotasks();

      expect(sync.snapshot.promotions, promos);
      sync.dispose();
    });
  });

  test('takes the server answer and tells listeners', () {
    fakeAsync((async) {
      final sync = rig();
      var told = 0;
      sync.addListener(() => told++);
      sync.start();
      async.flushMicrotasks();

      expect(sync.snapshot.promotions, promos);
      expect(told, greaterThan(0));
      sync.dispose();
    });
  });

  test('asks again every five minutes, not sooner', () {
    fakeAsync((async) {
      final sync = rig();
      sync.start();
      async.flushMicrotasks();
      expect(asked, 1);

      async.elapse(minute * 4);
      expect(asked, 1);
      async.elapse(minute);
      expect(asked, 2);
      sync.dispose();
    });
  });

  test('asks every minute while the server cannot be reached, and every five after', () {
    fakeAsync((async) {
      failure = TransportException('offline');
      final sync = rig();
      sync.start();
      async.flushMicrotasks();
      async.elapse(minute);
      expect(asked, 2);

      failure = null;
      async.elapse(minute);
      expect(asked, 3);
      expect(sync.snapshot.promotions, promos);
      async.elapse(minute * 4);
      expect(asked, 3);
      sync.dispose();
    });
  });

  // Review 9: a 404 or 403 (a server that predates promotions, or a role without them) is an
  // answer. Asking every minute would only get the same answer, for the whole shift.
  for (final status in [403, 404]) {
    test('a $status reached the server: the next ask is five minutes away', () {
      fakeAsync((async) {
        failure = ApiError('Not found', status: status);
        final sync = rig();
        sync.start();
        async.flushMicrotasks();

        async.elapse(minute * 4);
        expect(asked, 1);
        async.elapse(minute);
        expect(asked, 2);
        sync.dispose();
      });
    });
  }

  test('an answer that arrives after it was disposed is not written to the '
      'cache', () {
    // A device reset clears the cache after the till is gone; a sync still on the wire must not
    // put the tenant's promotions back on the tablet.
    fakeAsync((async) {
      final answer = Completer<POSPromotionSyncResponse>();
      final sync = PricingSync(
        store: store,
        companyId: 'co_1',
        outletId: 'out_1',
        fetchPromotions: () => answer.future,
        fetchPriceAdjustments: () async =>
            const POSPriceAdjustmentSyncResponse(),
      );
      sync.start();
      async.flushMicrotasks();
      sync.dispose();
      store.clearAll();

      answer.complete(promos);
      async.flushMicrotasks();

      expect(store.writes, 0);
      async.elapse(minute * 30);
      expect(store.writes, 0);
    });
  });

  test('a disposed sync asks nothing more, even from start', () {
    fakeAsync((async) {
      final sync = rig()..dispose();
      sync.start();
      async.flushMicrotasks();
      expect(asked, 0);
    });
  });

  test('stops asking once disposed', () {
    fakeAsync((async) {
      final sync = rig();
      sync.start();
      async.flushMicrotasks();
      sync.dispose();

      async.elapse(minute * 30);
      expect(asked, 1);
    });
  });

  // A failed ask used to fall back to the cache in silence. The till now says it is pricing from
  // the last lists it read, once, and not again at every five-minute ask that fails too.
  group('telling the till it prices from the last lists', () {
    test('says so when an ask could not be answered, and why', () {
      fakeAsync((async) {
        failure = TransportException('offline');
        final sync = rig();
        var told = 0;
        sync.addListener(() => told++);

        sync.start();
        async.flushMicrotasks();

        expect(sync.isUsingStored, isTrue);
        expect(sync.lastFailure, isA<TransportException>());
        expect(told, greaterThan(0));
        sync.dispose();
      });
    });

    test('a server error counts too', () {
      fakeAsync((async) {
        failure = ApiError('down', status: 503);
        final sync = rig();

        sync.start();
        async.flushMicrotasks();

        expect(sync.isUsingStored, isTrue);
        sync.dispose();
      });
    });

    // A role or a server without promotions answers the same every time: the till prices as it
    // always did without them, and there is nothing to point out.
    for (final status in [403, 404]) {
      test('a $status is not a failure to point out', () {
        fakeAsync((async) {
          failure = ApiError('no', status: status);
          final sync = rig();

          sync.start();
          async.flushMicrotasks();

          expect(sync.isUsingStored, isFalse);
          expect(sync.lastFailure, isNull);
          sync.dispose();
        });
      });
    }

    test('stays said, without telling again, while the asks keep failing', () {
      fakeAsync((async) {
        failure = TransportException('offline');
        final sync = rig();
        sync.start();
        async.flushMicrotasks();
        var flips = 0;
        var was = sync.isUsingStored;
        sync.addListener(() {
          if (sync.isUsingStored != was) flips++;
          was = sync.isUsingStored;
        });

        async.elapse(minute * 10);

        expect(asked, greaterThan(5));
        expect(sync.isUsingStored, isTrue);
        expect(flips, 0);
        sync.dispose();
      });
    });

    test('is over once an ask gets through', () {
      fakeAsync((async) {
        failure = TransportException('offline');
        final sync = rig();
        sync.start();
        async.flushMicrotasks();

        failure = null;
        async.elapse(minute);

        expect(sync.isUsingStored, isFalse);
        expect(sync.lastFailure, isNull);
        sync.dispose();
      });
    });
  });
}
