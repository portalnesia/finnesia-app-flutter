/*
 * Copyright (c) Portalnesia - All Rights Reserved
 * Unauthorized copying of this file, via any medium is strictly prohibited
 * Proprietary and confidential
 * Written by Putu Aditya <aditya@portalnesia.com>
 */

import 'pos_payment_method_cache.dart';
import 'pos_tender.dart';

/// In-memory [PaymentMethodCacheStore] for tests, in `lib/` so `apps/pos` can use it too
/// (`.claude/rules/native-ports.md` §2.3).
class FakePaymentMethodCacheStore implements PaymentMethodCacheStore {
  final _lists = <String, List<TenderMethodOption>>{};

  /// When true, [read] answers nothing stored, as an unreadable store must.
  bool failRead = false;

  /// When true, [write] and [clearAll] do nothing, as a store that cannot write must.
  bool failWrite = false;

  int reads = 0;
  int writes = 0;
  int clears = 0;

  @override
  Future<List<TenderMethodOption>?> read(String companyId) async {
    reads++;
    if (failRead) return null;
    return _lists[companyId];
  }

  @override
  Future<void> write(String companyId, List<TenderMethodOption> methods) async {
    writes++;
    if (failWrite) return;
    _lists[companyId] = List.unmodifiable(methods);
  }

  @override
  Future<void> clearAll() async {
    clears++;
    if (failWrite) return;
    _lists.clear();
  }
}
