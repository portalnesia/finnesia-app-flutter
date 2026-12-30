/*
 * Copyright (c) Portalnesia - All Rights Reserved
 * Unauthorized copying of this file, via any medium is strictly prohibited
 * Proprietary and confidential
 * Written by Putu Aditya <aditya@portalnesia.com>
 */

import 'dart:async';

import 'package:flutter/foundation.dart' show ChangeNotifier;

/// Where a code came from: read by a scanner, typed and ended with Enter, or seen by the camera.
enum ScanSource { scanner, typed, camera }

/// What became of a code, in the words the cashier reads.
class ScanOutcome {
  const ScanOutcome.accepted(this.message) : isRefused = false;
  const ScanOutcome.refused(this.message) : isRefused = true;

  final String message;
  final bool isRefused;
}

class _Job<A> {
  _Job(this.code, this.source);

  final String code;
  final ScanSource source;
  final done = Completer<ScanOutcome?>();
  FutureOr<A> Function()? answer;
}

/// The one line every scanned code waits in, wherever it was scanned. The codes are looked up as
/// they come in, but land on the cart one by one in the order they were scanned.
///
/// Ported from `usePOSScan` in `finnesia-monorepo/apps/web/src/components/pos/use-pos-scan.ts`.
class ScanQueue<A> extends ChangeNotifier {
  ScanQueue({
    required this._find,
    required this._apply,
    required this._isPaused,
  });

  /// Reads what a code stands for. It must not depend on the cart.
  final Future<A> Function(String code) _find;

  /// Puts the answer on the cart; null when there is nothing to say about it. Never runs twice at
  /// once.
  final Future<ScanOutcome?> Function(String code, ScanSource source, A answer)
  _apply;

  /// Whether a dialog that works on the cart is open. The codes wait until it closes, which the
  /// owner tells with [wake].
  final bool Function() _isPaused;

  final _jobs = <_Job<A>>[];
  bool _busy = false;
  bool _disposed = false;

  /// How many codes have not landed yet.
  int get pending => _jobs.length;

  /// Puts [code] in the line. Answers null when it landed without a word, or never will: the till
  /// it was scanned for is gone.
  Future<ScanOutcome?> scan(String code, ScanSource source) {
    final job = _Job<A>(code, source);
    _jobs.add(job);
    notifyListeners();
    _find(code).then(
      (value) => _answered(job, () => value),
      onError: (Object error, StackTrace stack) =>
          _answered(job, () => Error.throwWithStackTrace(error, stack)),
    );
    return job.done.future;
  }

  void _answered(_Job<A> job, FutureOr<A> Function() answer) {
    job.answer = answer;
    wake();
  }

  /// Lands the next code if it may. Called when the dialog that held the line has closed.
  void wake() {
    if (_disposed || _busy || _jobs.isEmpty || _isPaused()) return;
    final job = _jobs.first;
    final answer = job.answer;
    if (answer == null) return;
    _busy = true;
    unawaited(_land(job, answer));
  }

  Future<void> _land(_Job<A> job, FutureOr<A> Function() answer) async {
    ScanOutcome? outcome;
    (Object, StackTrace)? failed;
    try {
      outcome = await _apply(job.code, job.source, await answer());
    } on Object catch (error, stack) {
      // Handed to whoever scanned the code; the codes after it still land.
      failed = (error, stack);
    }
    _busy = false;
    if (_disposed) return;
    _jobs.remove(job);
    if (failed case (final error, final stack)) {
      job.done.completeError(error, stack);
    } else {
      job.done.complete(outcome);
    }
    notifyListeners();
    wake();
  }

  @override
  void dispose() {
    _disposed = true;
    for (final job in _jobs) {
      job.done.complete(null);
    }
    _jobs.clear();
    super.dispose();
  }
}
