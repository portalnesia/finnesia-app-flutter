/*
 * Copyright (c) Portalnesia - All Rights Reserved
 * Unauthorized copying of this file, via any medium is strictly prohibited
 * Proprietary and confidential
 * Written by Putu Aditya <aditya@portalnesia.com>
 */

import 'pos_till_cache.dart';

/// In-memory [TillCacheStore] for tests, in `lib/` so `apps/pos` can use it too
/// (`.claude/rules/native-ports.md` §2.3).
class FakeTillCacheStore implements TillCacheStore {
  final _copies = <String, TillCache>{};

  /// When true, [read] answers nothing kept, as an unreadable store must.
  bool failRead = false;

  /// When true, [write] and [clearAll] do nothing, as a store that cannot write must.
  bool failWrite = false;

  int reads = 0;
  int writes = 0;
  int clears = 0;

  @override
  Future<TillCache> read(String companyId, String outletId) async {
    reads++;
    if (failRead) return const TillCache();
    return _copies['$companyId/$outletId'] ?? const TillCache();
  }

  @override
  Future<void> write(String companyId, String outletId, TillCache parts) async {
    writes++;
    if (failWrite) return;
    final key = '$companyId/$outletId';
    _copies[key] = (_copies[key] ?? const TillCache()).withParts(parts);
  }

  @override
  Future<void> clearAll() async {
    clears++;
    if (failWrite) return;
    _copies.clear();
  }
}
