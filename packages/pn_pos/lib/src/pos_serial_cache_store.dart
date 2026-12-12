/*
 * Copyright (c) Portalnesia - All Rights Reserved
 * Unauthorized copying of this file, via any medium is strictly prohibited
 * Proprietary and confidential
 * Written by Putu Aditya <aditya@portalnesia.com>
 */

import 'pos_serial_cache.dart';

/// Where the last synced [SerialCache] of a company and outlet is kept.
///
/// SQLite in the app (table `serial_cache`, one row per company and outlet, `native/serial/`).
/// Like the pricing cache it must not take the till down: an unreadable store reads as no list
/// (null) and a failed write is swallowed, because a till that cannot see the cache still sells,
/// without numbers.
abstract interface class SerialCacheStore {
  Future<SerialCache?> read(String companyId, String outletId);

  /// Replaces the list; null removes it (the add-on is off).
  Future<void> write(String companyId, String outletId, SerialCache? cache);

  /// Removes every company's and outlet's list: a device reset, which must not leave a tenant's
  /// stock numbers on the tablet.
  Future<void> clearAll();
}
