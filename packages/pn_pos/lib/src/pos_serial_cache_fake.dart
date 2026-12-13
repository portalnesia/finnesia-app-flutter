/*
 * Copyright (c) Portalnesia - All Rights Reserved
 * Unauthorized copying of this file, via any medium is strictly prohibited
 * Proprietary and confidential
 * Written by Putu Aditya <aditya@portalnesia.com>
 */

import 'pos_serial_cache.dart';
import 'pos_serial_cache_store.dart';

/// In-memory [SerialCacheStore] for tests, in `lib/` so `apps/pos` can use it too
/// (`.claude/rules/native-ports.md` §2.3).
class FakeSerialCacheStore implements SerialCacheStore {
  final _caches = <String, SerialCache>{};

  /// When true, [read] answers no list, as an unreadable store must.
  bool failRead = false;

  /// When true, writes do nothing, as a store that cannot write must.
  bool failWrite = false;

  int reads = 0;
  int writes = 0;
  int clears = 0;

  @override
  Future<SerialCache?> read(String companyId, String outletId) async {
    reads++;
    if (failRead) return null;
    return _caches['$companyId/$outletId'];
  }

  @override
  Future<void> write(
    String companyId,
    String outletId,
    SerialCache? cache,
  ) async {
    writes++;
    if (failWrite) return;
    if (cache == null) {
      _caches.remove('$companyId/$outletId');
    } else {
      _caches['$companyId/$outletId'] = cache;
    }
  }

  @override
  Future<void> clearAll() async {
    clears++;
    if (failWrite) return;
    _caches.clear();
  }
}
