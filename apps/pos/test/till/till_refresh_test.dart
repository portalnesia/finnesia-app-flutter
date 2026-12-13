/*
 * Copyright (c) Portalnesia - All Rights Reserved
 * Unauthorized copying of this file, via any medium is strictly prohibited
 * Proprietary and confidential
 * Written by Putu Aditya <aditya@portalnesia.com>
 */

import 'dart:async';

import 'package:flutter_test/flutter_test.dart';
import 'package:pn_types/src/api/api_error.dart';
import 'package:pn_types/src/api/transport.dart';
import 'package:pos/till/till_refresh.dart';

// One refresh of everything the till shows, started by the button beside the shift detail or by
// the app coming back to the front. The till screen does the work; this decides when it runs.

/// A till screen's refresh that the test finishes by hand.
class Runner {
  var runs = 0;
  Completer<bool>? _pending;

  Future<bool> call() {
    runs++;
    return (_pending = Completer<bool>()).future;
  }

  void finish({bool ok = true}) => _pending!.complete(ok);
}

void main() {
  late DateTime now;
  late TillRefresh refresh;

  setUp(() {
    now = DateTime.utc(2026, 12, 13, 8);
    refresh = TillRefresh(now: () => now);
    addTearDown(refresh.dispose);
  });

  group('the button', () {
    test('does nothing while no till is open to refresh', () async {
      expect(refresh.isAvailable, isFalse);

      await refresh.refresh();

      expect(refresh.isRefreshing, isFalse);
    });

    test('runs the till refresh, and says so while it runs', () async {
      final run = Runner();
      refresh.attach(run.call);
      var notified = 0;
      refresh.addListener(() => notified++);

      final done = refresh.refresh();
      expect(refresh.isRefreshing, isTrue);
      run.finish();
      await done;

      expect(run.runs, 1);
      expect(refresh.isRefreshing, isFalse);
      expect(notified, 2);
    });

    // A second tap while the first is out must not start the same reads twice.
    test('does not run twice at once', () async {
      final run = Runner();
      refresh.attach(run.call);

      final first = refresh.refresh();
      await refresh.refresh();
      run.finish();
      await first;

      expect(run.runs, 1);
    });

    // The pause is for the app coming back to the front, never for the cashier's own tap.
    test('is never held back by the pause', () async {
      final run = Runner();
      refresh.attach(run.call);
      now = now.add(const Duration(minutes: 1));

      final done = refresh.refresh();
      run.finish();
      await done;
      final again = refresh.refresh();
      run.finish();
      await again;

      expect(run.runs, 2);
    });

    test(
      'lets a bug in the refresh through, and is ready again after it',
      () async {
        refresh.attach(() async => throw StateError('bug'));

        await expectLater(refresh.refresh(), throwsStateError);

        expect(refresh.isRefreshing, isFalse);
      },
    );
  });

  group('the app coming back to the front', () {
    test('does nothing within 30 minutes of the till opening', () async {
      final run = Runner();
      refresh.attach(run.call);

      now = now.add(const Duration(minutes: 29, seconds: 59));
      await refresh.refreshIfStale();

      expect(run.runs, 0);
    });

    test('refreshes once 30 minutes have passed', () async {
      final run = Runner();
      refresh.attach(run.call);

      now = now.add(const Duration(minutes: 30));
      final done = refresh.refreshIfStale();
      run.finish();
      await done;

      expect(run.runs, 1);
    });

    test(
      'counts from the last refresh that worked, the button\'s too',
      () async {
        final run = Runner();
        refresh.attach(run.call);
        now = now.add(const Duration(minutes: 20));
        final manual = refresh.refresh();
        run.finish();
        await manual;

        now = now.add(const Duration(minutes: 29));
        await refresh.refreshIfStale();
        expect(run.runs, 1);

        now = now.add(const Duration(minutes: 1));
        final auto = refresh.refreshIfStale();
        run.finish();
        await auto;
        expect(run.runs, 2);
      },
    );

    // A refresh that left something unread is not the last one that worked: the next return to
    // the front tries again.
    test('does not count a refresh that failed', () async {
      final run = Runner();
      refresh.attach(run.call);
      now = now.add(const Duration(minutes: 20));
      final manual = refresh.refresh();
      run.finish(ok: false);
      await manual;

      now = now.add(const Duration(minutes: 10));
      final auto = refresh.refreshIfStale();
      run.finish();
      await auto;

      expect(run.runs, 2);
    });

    test('does not start a second one while one runs', () async {
      final run = Runner();
      refresh.attach(run.call);
      now = now.add(const Duration(hours: 1));

      final first = refresh.refresh();
      await refresh.refreshIfStale();
      run.finish();
      await first;

      expect(run.runs, 1);
    });

    test('does nothing while no till is open', () async {
      now = now.add(const Duration(hours: 1));

      await refresh.refreshIfStale();

      expect(refresh.isRefreshing, isFalse);
    });
  });

  group('the till that leaves', () {
    test('takes its refresh with it', () async {
      final run = Runner();
      refresh.attach(run.call);
      refresh.detach(run.call);

      await refresh.refresh();

      expect(run.runs, 0);
      expect(refresh.isAvailable, isFalse);
    });

    // A new till screen attached before the old one was disposed: the old one's leaving must not
    // take the new one's refresh away.
    test('does not take a newer till\'s refresh', () async {
      final old = Runner();
      final fresh = Runner();
      refresh.attach(old.call);
      refresh.attach(fresh.call);

      refresh.detach(old.call);

      expect(refresh.isAvailable, isTrue);
    });

    test('a refresh still out when it leaves ends quietly', () async {
      final run = Runner();
      refresh.attach(run.call);
      final done = refresh.refresh();

      refresh.detach(run.call);
      run.finish();
      await done;

      expect(refresh.isRefreshing, isFalse);
    });
  });

  group('isReportableRefreshFailure', () {
    test('no answer, or a server error, is worth telling the cashier', () {
      expect(isReportableRefreshFailure(TransportException('offline')), isTrue);
      expect(isReportableRefreshFailure(ApiError('down', status: 503)), isTrue);
      expect(isReportableRefreshFailure(ApiError('busy', status: 429)), isTrue);
    });

    // A 403 or a 404 is an answer: the role or the server has no such list, and it will say the
    // same at every refresh.
    test('a list this cashier or this server does not have is not', () {
      expect(isReportableRefreshFailure(ApiError('no', status: 403)), isFalse);
      expect(
        isReportableRefreshFailure(ApiError('gone', status: 404)),
        isFalse,
      );
    });

    test('nothing to report is not a failure', () {
      expect(isReportableRefreshFailure(null), isFalse);
    });
  });
}
