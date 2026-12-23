/*
 * Copyright (c) Portalnesia - All Rights Reserved
 * Unauthorized copying of this file, via any medium is strictly prohibited
 * Proprietary and confidential
 * Written by Putu Aditya <aditya@portalnesia.com>
 */

import 'package:pos/native/db/active.dart';
import 'package:pos/native/menu_options/menu_options_cache.dart';
import 'package:pos/native/menu_options/menu_options_cache_sqlite.dart';

/// Where the add-on groups the till last loaded live: the app's SQLite database.
MenuOptionsCacheStore get menuOptionsCacheStore => _menuOptionsCacheStore;
MenuOptionsCacheStore _menuOptionsCacheStore = SqliteMenuOptionsCacheStore(
  openAppDbOnce,
);

/// Replaces the implementation. Called by a test with a fake; not by the app
/// (`.claude/rules/native-ports.md` §2.4).
void setMenuOptionsCacheStore(MenuOptionsCacheStore impl) =>
    _menuOptionsCacheStore = impl;
