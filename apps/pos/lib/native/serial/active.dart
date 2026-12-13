/*
 * Copyright (c) Portalnesia - All Rights Reserved
 * Unauthorized copying of this file, via any medium is strictly prohibited
 * Proprietary and confidential
 * Written by Putu Aditya <aditya@portalnesia.com>
 */

import 'package:pn_pos/src/pos_serial_cache_store.dart';
import 'package:pn_pos/src/pos_serial_warning_store.dart';
import 'package:pos/native/db/active.dart';
import 'package:pos/native/serial/serial_cache_sqlite.dart';
import 'package:pos/native/serial/serial_warning_sqlite.dart';

/// Where the numbers on hand live: the app's SQLite database.
SerialCacheStore get serialCacheStore => _serialCacheStore;
SerialCacheStore _serialCacheStore = SqliteSerialCacheStore(openAppDbOnce);

/// Where the numbers dropped from queued sales live: the app's SQLite database.
SerialWarningStore get serialWarningStore => _serialWarningStore;
SerialWarningStore _serialWarningStore = SqliteSerialWarningStore(
  openAppDbOnce,
);

/// Replaces the implementations. Called by a test with a fake; not by the app
/// (`.claude/rules/native-ports.md` §2.4).
void setSerialCacheStore(SerialCacheStore impl) => _serialCacheStore = impl;
void setSerialWarningStore(SerialWarningStore impl) =>
    _serialWarningStore = impl;
