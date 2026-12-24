/*
 * Copyright (c) Portalnesia - All Rights Reserved
 * Unauthorized copying of this file, via any medium is strictly prohibited
 * Proprietary and confidential
 * Written by Putu Aditya <aditya@portalnesia.com>
 */

import 'dart:async';

import 'package:flutter/foundation.dart';
import 'package:pn_types/src/addon.dart';
import 'package:pn_types/src/api/api_error.dart';
import 'package:pos/native/menu_options/menu_options_cache.dart';
import 'package:pos/till/till_refresh.dart';

/// Keeps the add-on groups each menu offers current (`plan/addon-varian-menu`), in the rhythm of
/// `PricingSync`: the copy on the tablet at once, the server when the till opens and every
/// [interval], and every [retryInterval] while it cannot be reached.
class MenuOptionsSync extends ChangeNotifier {
  MenuOptionsSync({
    required this.store,
    required this.companyId,
    required this.outletId,
    required this.fetch,
    this.interval = const Duration(minutes: 5),
    this.retryInterval = const Duration(minutes: 1),
  });

  final MenuOptionsCacheStore store;
  final String companyId;
  final String outletId;
  final Future<POSMenuOptionsResponse> Function() fetch;
  final Duration interval;
  final Duration retryInterval;

  POSMenuOptionsResponse? _options;
  Object? _lastFailure;
  Timer? _timer;
  Future<void>? _inFlight;
  bool _disposed = false;

  /// What the till offers right now. Null until something was loaded: every menu is then rung up
  /// with one tap, without add-ons, as on a server from before them.
  POSMenuOptionsResponse? get options => _options;

  /// Why the last ask brought nothing in, or null when it did. A 403 or a 404 is an answer, not a
  /// failure ([isReportableRefreshFailure]).
  Object? get lastFailure => _lastFailure;

  /// The last ask failed, so the till offers what it loaded before. Listeners are told when this
  /// changes, not at every ask.
  bool get isUsingStored => _lastFailure != null;

  /// Reads the copy, then asks the server, and keeps asking on its own timer. A till that is not
  /// paired to an outlet asks nothing.
  Future<void> start() async {
    if (_disposed || companyId.isEmpty || outletId.isEmpty) return;
    final kept = await store.read(companyId, outletId);
    if (_disposed) return;
    if (kept != null) {
      _options = kept;
      notifyListeners();
    }
    await sync();
  }

  /// One ask, shared with any other already on its way. Nothing once disposed.
  Future<void> sync() {
    if (_disposed) return Future.value();
    return _inFlight ??= _run().whenComplete(() => _inFlight = null);
  }

  Future<void> _run() async {
    final wasUsingStored = isUsingStored;
    var reached = true;
    POSMenuOptionsResponse? answer;
    try {
      answer = await fetch();
      _lastFailure = null;
    } on ApiError catch (error) {
      _lastFailure = isReportableRefreshFailure(error) ? error : null;
    } on Object catch (error) {
      // No answer, or one of another shape: the network is the case worth asking about sooner.
      reached = false;
      _lastFailure = error;
    }
    // The till may be gone by now, and a device reset clears the copy after it: a disposed sync
    // writes nothing.
    if (_disposed) return;
    final changed = answer != null && answer != _options;
    if (changed) {
      _options = answer;
      unawaited(store.write(companyId, outletId, answer));
    }
    if (changed || isUsingStored != wasUsingStored) notifyListeners();
    _timer?.cancel();
    _timer = Timer(reached ? interval : retryInterval, sync);
  }

  @override
  void dispose() {
    if (_disposed) return;
    _disposed = true;
    _timer?.cancel();
    super.dispose();
  }
}
