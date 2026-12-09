/*
 * Copyright (c) Portalnesia - All Rights Reserved
 * Unauthorized copying of this file, via any medium is strictly prohibited
 * Proprietary and confidential
 * Written by Putu Aditya <aditya@portalnesia.com>
 */

/// The promotions and price adjustments the till prices with, kept for offline use.
///
/// Written new for `KONTRAK-POS-FLUTTER.md` §3 (`plan/promo-diskon/README.md`): the till takes
/// both lists when it opens, every few minutes and when the network comes back, keeps the last
/// answer per company and outlet, and prices from that answer while offline. An add-on the
/// server reports as switched off (`enabled: false`) clears its half, so the cart behaves
/// exactly as before the add-on.
library;

import 'package:freezed_annotation/freezed_annotation.dart';
import 'package:pn_types/src/pos_promotion.dart';

part 'pos_pricing_cache.freezed.dart';

/// What the till prices with right now. A null half is "off or never synced": the cart then
/// prices from `sell_price` and lands no promotion.
@freezed
abstract class PricingSnapshot with _$PricingSnapshot {
  const factory PricingSnapshot({
    POSPromotionSyncResponse? promotions,
    POSPriceAdjustmentSyncResponse? priceAdjustments,
  }) = _PricingSnapshot;
}

/// Where the last synced [PricingSnapshot] of a company and outlet is kept.
///
/// SQLite in the app (`native/pricing/`). Like the hold queue it must not take the till down:
/// an unreadable store reads as an empty snapshot and a failed write is swallowed, because a
/// cart that cannot see the cache still sells at the product's own price.
abstract interface class PricingCacheStore {
  Future<PricingSnapshot> read(String companyId, String outletId);

  /// Replaces the snapshot; an empty one removes it.
  Future<void> write(String companyId, String outletId, PricingSnapshot snap);

  /// Removes every company's and outlet's snapshot: a device reset, which must not leave a
  /// tenant's promotions and customer prices on the tablet.
  Future<void> clearAll();
}

/// Takes both lists from the server and answers what the till should price with.
///
/// Each half stands alone: one that could not be read (offline, a 5xx) keeps the cached answer,
/// one the server reports switched off is dropped, one that came back is kept and cached. Never
/// throws for a failed fetch — the cart has to keep selling.
///
/// [stillWanted] is asked once the answers are in, right before the cache is written: false (the
/// till that asked is gone, and a device reset may have cleared the cache meanwhile) writes
/// nothing, so a slow answer cannot put a tenant's prices back on a released tablet.
Future<PricingSnapshot> syncPricing(
  PricingCacheStore store, {
  required String companyId,
  required String outletId,
  required Future<POSPromotionSyncResponse> Function() fetchPromotions,
  required Future<POSPriceAdjustmentSyncResponse> Function()
      fetchPriceAdjustments,
  bool Function()? stillWanted,
}) async {
  final cached = await store.read(companyId, outletId);
  final (promotions, priceAdjustments) = await (
    _fetchOr(fetchPromotions, cached.promotions),
    _fetchOr(fetchPriceAdjustments, cached.priceAdjustments),
  ).wait;
  final next = PricingSnapshot(
    promotions: promotions?.enabled == true ? promotions : null,
    priceAdjustments:
        priceAdjustments?.enabled == true ? priceAdjustments : null,
  );
  if (next != cached && (stillWanted?.call() ?? true)) {
    await store.write(companyId, outletId, next);
  }
  return next;
}

// The fresh answer, or [fallback] when it could not be had.
Future<T?> _fetchOr<T>(Future<T> Function() fetch, T? fallback) async {
  try {
    return await fetch();
  } on Object {
    // A failed fetch is the offline case the cache exists for; the caller retries on its own
    // timer, so there is nothing to report here.
    return fallback;
  }
}
