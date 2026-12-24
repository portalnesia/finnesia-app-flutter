/*
 * Copyright (c) Portalnesia - All Rights Reserved
 * Unauthorized copying of this file, via any medium is strictly prohibited
 * Proprietary and confidential
 * Written by Putu Aditya <aditya@portalnesia.com>
 */

import 'package:pn_types/src/addon.dart';
import 'package:pos/native/menu_options/menu_options_cache.dart';

/// In-memory [MenuOptionsCacheStore] for tests.
class FakeMenuOptionsCacheStore implements MenuOptionsCacheStore {
  final _stored = <String, POSMenuOptionsResponse>{};

  /// When true, [read] answers nothing, as an unreadable store must.
  bool failRead = false;

  /// When true, [write] does nothing, as a store that cannot write must.
  bool failWrite = false;

  int writes = 0;
  int clears = 0;

  @override
  Future<POSMenuOptionsResponse?> read(
    String companyId,
    String outletId,
  ) async => failRead ? null : _stored['$companyId/$outletId'];

  @override
  Future<void> write(
    String companyId,
    String outletId,
    POSMenuOptionsResponse options,
  ) async {
    writes++;
    if (failWrite) return;
    _stored['$companyId/$outletId'] = options;
  }

  @override
  Future<void> clearAll() async {
    clears++;
    if (failWrite) return;
    _stored.clear();
  }
}
