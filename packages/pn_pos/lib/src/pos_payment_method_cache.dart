/*
 * Copyright (c) Portalnesia - All Rights Reserved
 * Unauthorized copying of this file, via any medium is strictly prohibited
 * Proprietary and confidential
 * Written by Putu Aditya <aditya@portalnesia.com>
 */

/// The till's payment methods as last loaded, per company, kept for offline use.
///
/// The Dart side of `finnesia-monorepo/apps/web/src/lib/pos-payment-methods-cache.ts`
/// (localStorage there, SQLite behind this port here) and of the refresh in
/// `use-pos-payment-methods.ts`. A till that is offline, or started offline, keeps its
/// buttons, and can name a method the company added on a sale not synced yet. Reading is
/// never blocked by age.
library;

import 'package:pn_types/src/master_data.dart';

import 'pos_method_label.dart';
import 'pos_tender.dart';

/// Where the last loaded method list of a company is kept.
///
/// SQLite in the app (`native/payment_method/`). Like the pricing cache it must not take the
/// till down: an unreadable store reads as nothing stored (null) and a failed write is
/// swallowed, because a till that cannot see the cache still takes payment with the methods
/// the server has always accepted.
abstract interface class PaymentMethodCacheStore {
  /// The stored list, or null when this device never stored one for [companyId]. An empty
  /// list is a real answer (every method hidden from the till), not "nothing stored".
  Future<List<TenderMethodOption>?> read(String companyId);

  /// Replaces the company's list.
  Future<void> write(String companyId, List<TenderMethodOption> methods);

  /// Removes every company's list: a device reset, which must not leave a tenant's methods
  /// on the tablet.
  Future<void> clearAll();
}

/// Asks the server for the till's methods and answers what the till should offer.
///
/// [cached] is what the caller already read from [store] (and is showing meanwhile). A fresh
/// answer is reduced to the till's methods ([tillMethodOptions]) and stored when it differs.
/// No answer (offline, or a server too old to have the endpoint) keeps [cached], which is
/// null when nothing was ever stored: the caller then offers [builtinTenderOptions]. Never
/// throws for a failed fetch — the cashier has to keep taking payment.
///
/// [stillWanted] is asked right before the write: false (the till that asked is gone, and a
/// device reset may have cleared the cache meanwhile) writes nothing.
Future<List<TenderMethodOption>?> syncTillMethods(
  PaymentMethodCacheStore store, {
  required String companyId,
  required List<TenderMethodOption>? cached,
  required Future<List<PaymentMethod>> Function() fetch,
  bool Function()? stillWanted,
}) async {
  final List<PaymentMethod> answer;
  try {
    answer = await fetch();
  } on Object {
    // The offline case the cache exists for; the caller asks again on its own schedule, so
    // there is nothing to report here.
    return cached;
  }
  final fresh = tillMethodOptions(answer);
  if (!_sameOptions(fresh, cached) && (stillWanted?.call() ?? true)) {
    await store.write(companyId, fresh);
  }
  return fresh;
}

bool _sameOptions(List<TenderMethodOption> a, List<TenderMethodOption>? b) {
  if (b == null || a.length != b.length) return false;
  for (var i = 0; i < a.length; i++) {
    if (a[i] != b[i]) return false;
  }
  return true;
}
