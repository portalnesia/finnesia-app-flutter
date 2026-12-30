/*
 * Copyright (c) Portalnesia - All Rights Reserved
 * Unauthorized copying of this file, via any medium is strictly prohibited
 * Proprietary and confidential
 * Written by Putu Aditya <aditya@portalnesia.com>
 */

import 'dart:async';

import 'package:flutter_test/flutter_test.dart';
import 'package:pos/till/scan_queue.dart';

/// A queue whose codes are answered, and applied, when a test says so.
class Line {
  final asked = <String, Completer<String>>{};
  final applied = <(String, ScanSource, String)>[];
  Future<ScanOutcome?> Function(String code) land = (code) async =>
      ScanOutcome.accepted('ok $code');
  var paused = false;

  late final queue = ScanQueue<String>(
    find: (code) => (asked[code] ??= Completer()).future,
    apply: (code, source, answer) {
      applied.add((code, source, answer));
      return land(code);
    },
    isPaused: () => paused,
  );

  void answer(String code) => asked[code]!.complete('answer $code');

  List<String> get landed => [for (final (code, _, _) in applied) code];
}

void main() {
  test('every code is asked at once and lands in the order scanned', () async {
    final line = Line();
    for (final code in ['1', '2', '3']) {
      unawaited(line.queue.scan(code, ScanSource.scanner));
    }
    expect(line.asked.keys, ['1', '2', '3']);
    expect(line.queue.pending, 3);

    line.answer('3');
    line.answer('2');
    await pumpEventQueue();
    expect(line.landed, isEmpty);

    line.answer('1');
    await pumpEventQueue();
    expect(line.applied, [
      ('1', ScanSource.scanner, 'answer 1'),
      ('2', ScanSource.scanner, 'answer 2'),
      ('3', ScanSource.scanner, 'answer 3'),
    ]);
    expect(line.queue.pending, 0);
  });

  test('two codes never land at the same time', () async {
    final line = Line();
    final gate = Completer<ScanOutcome?>();
    line.land = (_) => gate.future;
    unawaited(line.queue.scan('1', ScanSource.scanner));
    unawaited(line.queue.scan('2', ScanSource.scanner));
    line.answer('1');
    line.answer('2');
    await pumpEventQueue();
    expect(line.landed, ['1']);

    gate.complete(null);
    await pumpEventQueue();
    expect(line.landed, ['1', '2']);
  });

  test('the caller of a code gets what became of that code', () async {
    final line = Line();
    line.land = (code) async => code == '2'
        ? const ScanOutcome.refused('no')
        : const ScanOutcome.accepted('yes');
    final first = line.queue.scan('1', ScanSource.camera);
    final second = line.queue.scan('2', ScanSource.typed);
    line.answer('1');
    line.answer('2');

    expect((await first)?.isRefused, isFalse);
    expect((await second)?.isRefused, isTrue);
    expect((await second)?.message, 'no');
  });

  test('waits while a dialog is open and goes on when told', () async {
    final line = Line()..paused = true;
    unawaited(line.queue.scan('1', ScanSource.scanner));
    line.answer('1');
    await pumpEventQueue();
    expect(line.landed, isEmpty);

    line.paused = false;
    line.queue.wake();
    await pumpEventQueue();
    expect(line.landed, ['1']);
  });

  test('a code that opens a dialog holds the ones after it', () async {
    final line = Line();
    line.land = (code) async {
      line.paused = true;
      return null;
    };
    unawaited(line.queue.scan('1', ScanSource.scanner));
    unawaited(line.queue.scan('2', ScanSource.scanner));
    line.answer('1');
    line.answer('2');
    await pumpEventQueue();

    expect(line.landed, ['1']);
    expect(line.queue.pending, 1);
  });

  test('an error reaches the caller and does not stop the line', () async {
    final line = Line();
    final broken = line.queue.scan('1', ScanSource.scanner);
    final next = line.queue.scan('2', ScanSource.scanner);
    final failed = expectLater(broken, throwsStateError);
    line.asked['1']!.completeError(StateError('bug'));
    line.answer('2');

    await failed;
    expect((await next)?.message, 'ok 2');
  });

  test('tells its listeners when the count changes', () async {
    final line = Line();
    final counts = <int>[];
    line.queue.addListener(() => counts.add(line.queue.pending));
    unawaited(line.queue.scan('1', ScanSource.scanner));
    line.answer('1');
    await pumpEventQueue();

    expect(counts, [1, 0]);
  });

  test('a till that is gone lands nothing', () async {
    final line = Line();
    final waiting = line.queue.scan('1', ScanSource.scanner);
    line.queue.dispose();
    line.answer('1');

    expect(await waiting, isNull);
    expect(line.landed, isEmpty);
  });
}
