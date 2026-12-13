/*
 * Copyright (c) Portalnesia - All Rights Reserved
 * Unauthorized copying of this file, via any medium is strictly prohibited
 * Proprietary and confidential
 * Written by Putu Aditya <aditya@portalnesia.com>
 */

import 'package:pn_pos/src/pos_till_cache.dart';
import 'package:pos/native/db/active.dart';
import 'package:pos/native/till_cache/till_cache_sqlite.dart';

/// Where the copy of the till's first screen lives: the app's SQLite database.
TillCacheStore get tillCacheStore => _tillCacheStore;
TillCacheStore _tillCacheStore = SqliteTillCacheStore(openAppDbOnce);

/// Replaces the implementation. Called by a test with a fake; not by the app
/// (`.claude/rules/native-ports.md` §2.4).
void setTillCacheStore(TillCacheStore impl) => _tillCacheStore = impl;
