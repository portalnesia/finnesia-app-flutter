/*
 * Copyright (c) Portalnesia - All Rights Reserved
 * Unauthorized copying of this file, via any medium is strictly prohibited
 * Proprietary and confidential
 * Written by Putu Aditya <aditya@portalnesia.com>
 */

import 'package:pos/native/catalog/catalog_store.dart';
import 'package:pos/native/catalog/catalog_store_sqlite.dart';
import 'package:pos/native/db/active.dart';

/// Where the whole catalogue lives: the app's SQLite database.
CatalogStore get catalogStore => _catalogStore;
CatalogStore _catalogStore = SqliteCatalogStore(openAppDbOnce);

/// Replaces the implementation. Called by a test with a fake; not by the app
/// (`.claude/rules/native-ports.md` §2.4).
void setCatalogStore(CatalogStore impl) => _catalogStore = impl;
