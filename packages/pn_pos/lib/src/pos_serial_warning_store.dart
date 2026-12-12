/*
 * Copyright (c) Portalnesia - All Rights Reserved
 * Unauthorized copying of this file, via any medium is strictly prohibited
 * Proprietary and confidential
 * Written by Putu Aditya <aditya@portalnesia.com>
 */

import 'pos_serial_warning.dart';

/// Where the numbers dropped from queued sales are kept ([SerialWarningEntry]).
///
/// SQLite in the app (table `pos_serial_warnings`, `native/serial/`). Like the pricing and serial
/// caches it must not take the till down: an unreadable store reads as empty and a failed write is
/// swallowed. The sale itself is already posted; what is lost is only the note to the cashier.
abstract interface class SerialWarningStore {
  /// The entries of one company, in the order they were kept.
  Future<List<SerialWarningEntry>> readAll(String companyId);

  /// Keeps [entry], replacing one of the same company and `client_ref`.
  Future<void> put(SerialWarningEntry entry);

  /// The cashier dismissed it. An unknown ref is ignored.
  Future<void> remove(String companyId, String clientRef);

  /// Removes every company's entries: a device reset.
  Future<void> clearAll();
}
