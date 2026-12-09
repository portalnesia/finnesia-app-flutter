/*
 * Copyright (c) Portalnesia - All Rights Reserved
 * Unauthorized copying of this file, via any medium is strictly prohibited
 * Proprietary and confidential
 * Written by Putu Aditya <aditya@portalnesia.com>
 */

import 'dart:async';

import 'package:flutter/foundation.dart';
import 'package:pn_pos/src/pos_pricing_cache.dart';
import 'package:pn_types/src/api/api_error.dart';
import 'package:pn_types/src/pos_promotion.dart';

/// Keeps the till's promotions and price adjustments current (`plan/promo-diskon`, contract §3).
///
/// The cached answer is used at once, so a till opened offline prices as it did last time; the
/// server is asked when the till opens and every [interval]. The web app also asks when the
/// browser says the connection is back; the till has no such event, so while the last ask could
/// not reach the server it asks every [retryInterval] instead, and returns to [interval] as soon
/// as one gets through. A server that answers with an error has been reached.
class PricingSync extends ChangeNotifier {
  PricingSync({
    required this.store,
    required this.companyId,
    required this.outletId,
    required this.fetchPromotions,
    required this.fetchPriceAdjustments,
    this.interval = const Duration(minutes: 5),
    this.retryInterval = const Duration(minutes: 1),
    this.onReached,
  });

  /// Called after every ask that reached the server (an error answer included). The till has no
  /// "online" event; this is its sign the connection works, and what could not be read offline
  /// (the customer's pricing) is read again on it, as the web reads it again when the browser
  /// comes back online.
  final void Function()? onReached;

  final PricingCacheStore store;
  final String companyId;
  final String outletId;
  final Future<POSPromotionSyncResponse> Function() fetchPromotions;
  final Future<POSPriceAdjustmentSyncResponse> Function() fetchPriceAdjustments;
  final Duration interval;
  final Duration retryInterval;

  PricingSnapshot _snapshot = const PricingSnapshot();
  Timer? _timer;
  Future<void>? _inFlight;
  bool _disposed = false;

  /// What the till prices with right now.
  PricingSnapshot get snapshot => _snapshot;

  /// Reads the cache, then asks the server, and keeps asking on its own timer. Safe to call
  /// once; a till that is not paired to an outlet asks nothing.
  Future<void> start() async {
    if (_disposed || companyId.isEmpty || outletId.isEmpty) return;
    _apply(await store.read(companyId, outletId));
    await sync();
  }

  /// One ask, shared with any other already on its way. Nothing once disposed.
  Future<void> sync() {
    if (_disposed) return Future.value();
    final running = _inFlight;
    if (running != null) return running;
    return _inFlight = _run().whenComplete(() => _inFlight = null);
  }

  Future<void> _run() async {
    var reached = true;
    Future<T> marked<T>(Future<T> Function() fetch) async {
      try {
        return await fetch();
      } on ApiError {
        // The server answered, even if with a 404 or a 403 (a server without promotions, a role
        // without them): asking again in a minute would get the same answer all shift.
        rethrow;
      } on Object {
        // No answer at all: the network. The one case asked about sooner.
        reached = false;
        rethrow;
      }
    }

    final next = await syncPricing(
      store,
      companyId: companyId,
      outletId: outletId,
      fetchPromotions: () => marked(fetchPromotions),
      fetchPriceAdjustments: () => marked(fetchPriceAdjustments),
      // The till may be gone by the time the answers arrive, and a device reset clears the cache
      // after it: a disposed sync writes nothing.
      stillWanted: () => !_disposed,
    );
    if (_disposed) return;
    _apply(next);
    _timer?.cancel();
    _timer = Timer(reached ? interval : retryInterval, sync);
    if (reached) onReached?.call();
  }

  void _apply(PricingSnapshot next) {
    if (_disposed || next == _snapshot) return;
    _snapshot = next;
    notifyListeners();
  }

  @override
  void dispose() {
    if (_disposed) return;
    _disposed = true;
    _timer?.cancel();
    super.dispose();
  }
}
