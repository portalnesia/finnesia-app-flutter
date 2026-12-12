/*
 * Copyright (c) Portalnesia - All Rights Reserved
 * Unauthorized copying of this file, via any medium is strictly prohibited
 * Proprietary and confidential
 * Written by Putu Aditya <aditya@portalnesia.com>
 */

import 'pos_serial_warning.dart';
import 'pos_serial_warning_store.dart';

/// In-memory [SerialWarningStore] for tests, in `lib/` so `apps/pos` can use it too
/// (`.claude/rules/native-ports.md` §2.3).
class FakeSerialWarningStore implements SerialWarningStore {
  final _entries = <SerialWarningEntry>[];

  /// When true, [readAll] answers empty, as an unreadable store must.
  bool failRead = false;

  /// When true, writes do nothing, as a store that cannot write must.
  bool failWrite = false;

  int reads = 0;
  int puts = 0;
  int removes = 0;
  int clears = 0;

  @override
  Future<List<SerialWarningEntry>> readAll(String companyId) async {
    reads++;
    if (failRead) return const [];
    return [
      for (final e in _entries)
        if (e.companyId == companyId) e,
    ];
  }

  @override
  Future<void> put(SerialWarningEntry entry) async {
    puts++;
    if (failWrite) return;
    final at = _entries.indexWhere(
      (e) => e.companyId == entry.companyId && e.clientRef == entry.clientRef,
    );
    if (at >= 0) {
      _entries[at] = entry;
    } else {
      _entries.add(entry);
    }
  }

  @override
  Future<void> remove(String companyId, String clientRef) async {
    removes++;
    if (failWrite) return;
    _entries.removeWhere(
      (e) => e.companyId == companyId && e.clientRef == clientRef,
    );
  }

  @override
  Future<void> clearAll() async {
    clears++;
    if (failWrite) return;
    _entries.clear();
  }
}
