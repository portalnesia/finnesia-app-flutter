/*
 * Copyright (c) Portalnesia - All Rights Reserved
 * Unauthorized copying of this file, via any medium is strictly prohibited
 * Proprietary and confidential
 * Written by Putu Aditya <aditya@portalnesia.com>
 */

import 'package:flutter/foundation.dart';
import 'package:pn_types/src/api/api_error.dart';
import 'package:pn_types/src/api/transport.dart';

/// A till screen's refresh of everything it shows. Answers whether every part was read; a part
/// that failed has already been reported by the screen.
typedef TillRefreshRun = Future<bool> Function();

/// When the till's data is read again: the refresh button beside the shift detail, and the app
/// coming back to the front.
///
/// The work is the till screen's ([attach]), because the screen owns what is read. This decides
/// when it runs, from above the screens: the button lives in the shell around the shift gate and
/// the return to the front is seen by the app, neither of which can see the till's state.
///
/// One refresh at a time. The button always runs one; the return to the front only when
/// [autoAfter] has passed since the last refresh that read everything (the till opening counts as
/// one), so switching apps for a moment does not reload a till that is current.
class TillRefresh extends ChangeNotifier {
  TillRefresh({
    required this._now,
    this.autoAfter = const Duration(minutes: 30),
  });

  final DateTime Function() _now;

  /// How long after the last refresh that read everything the return to the front refreshes.
  final Duration autoAfter;

  TillRefreshRun? _run;
  bool _isRefreshing = false;
  DateTime? _lastSucceededAt;
  bool _disposed = false;

  /// A till is open, so there is something to refresh.
  bool get isAvailable => _run != null;

  /// A refresh is on its way; the button spins and takes no second tap.
  bool get isRefreshing => _isRefreshing;

  /// A till screen came up: its first reads count as a refresh that worked.
  void attach(TillRefreshRun run) {
    _run = run;
    _lastSucceededAt = _now();
    _notify();
  }

  /// The till screen [run] belongs to is going. A newer screen's refresh stays.
  void detach(TillRefreshRun run) {
    if (_run != run) return;
    _run = null;
    _notify();
  }

  /// The button: refreshes now, unless one is already running.
  Future<void> refresh() => _start();

  /// The app came back to the front: refreshes only when [autoAfter] has passed since the last
  /// refresh that read everything.
  Future<void> refreshIfStale() {
    final last = _lastSucceededAt;
    if (last != null && _now().difference(last) < autoAfter) {
      return Future.value();
    }
    return _start();
  }

  Future<void> _start() async {
    final run = _run;
    if (run == null || _isRefreshing) return;
    _isRefreshing = true;
    _notify();
    try {
      final ok = await run();
      if (ok) _lastSucceededAt = _now();
    } finally {
      _isRefreshing = false;
      _notify();
    }
  }

  void _notify() {
    if (!_disposed) notifyListeners();
  }

  @override
  void dispose() {
    _disposed = true;
    super.dispose();
  }
}

/// Whether a failed read is worth telling the cashier that the till keeps its last data: no
/// answer at all, or a server that answered with an error.
///
/// A 403 or a 404 is not: it is an answer (a role without that list, a server without that
/// endpoint), the same at every refresh, and the till already behaves as it always did without
/// that list.
bool isReportableRefreshFailure(Object? error) => switch (error) {
  TransportException() => true,
  ApiError(:final status) => status != 403 && status != 404,
  _ => false,
};
