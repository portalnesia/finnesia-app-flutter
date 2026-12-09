/*
 * Copyright (c) Portalnesia - All Rights Reserved
 * Unauthorized copying of this file, via any medium is strictly prohibited
 * Proprietary and confidential
 * Written by Putu Aditya <aditya@portalnesia.com>
 */

import 'pos_pricing_cache.dart';

/// In-memory [PricingCacheStore] for tests, in `lib/` so `apps/pos` can use it too
/// (`.claude/rules/native-ports.md` §2.3).
class FakePricingCacheStore implements PricingCacheStore {
  final _snapshots = <String, PricingSnapshot>{};

  /// When true, [read] answers an empty snapshot, as an unreadable store must.
  bool failRead = false;

  /// When true, [write] does nothing, as a store that cannot write must.
  bool failWrite = false;

  int reads = 0;
  int writes = 0;
  int clears = 0;

  @override
  Future<PricingSnapshot> read(String companyId, String outletId) async {
    reads++;
    if (failRead) return const PricingSnapshot();
    return _snapshots['$companyId/$outletId'] ?? const PricingSnapshot();
  }

  @override
  Future<void> write(
    String companyId,
    String outletId,
    PricingSnapshot snap,
  ) async {
    writes++;
    if (failWrite) return;
    _snapshots['$companyId/$outletId'] = snap;
  }

  @override
  Future<void> clearAll() async {
    clears++;
    if (failWrite) return;
    _snapshots.clear();
  }
}
