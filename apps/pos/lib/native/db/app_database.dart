/*
 * Copyright (c) Portalnesia - All Rights Reserved
 * Unauthorized copying of this file, via any medium is strictly prohibited
 * Proprietary and confidential
 * Written by Putu Aditya <aditya@portalnesia.com>
 */

import 'dart:io';

import 'package:path_provider/path_provider.dart';
import 'package:pos/native/catalog/catalog_store_sqlite.dart';
import 'package:pos/native/hold/hold_sqlite.dart';
import 'package:pos/native/menu_options/menu_options_cache_sqlite.dart';
import 'package:pos/native/payment_method/payment_method_cache_sqlite.dart';
import 'package:pos/native/pricing/pricing_cache_sqlite.dart';
import 'package:pos/native/queue/pending_sale_sqlite.dart';
import 'package:pos/native/serial/serial_cache_sqlite.dart';
import 'package:pos/native/serial/serial_warning_sqlite.dart';
import 'package:pos/native/till_cache/till_cache_sqlite.dart';
import 'package:sqflite/sqflite.dart';
import 'package:sqflite_common_ffi/sqflite_ffi.dart';

/// The one SQLite database of the app.
///
/// SQLite and not `shared_preferences`, for the reason `project.md` §5 gives: what lives here is a
/// sale in progress, and preferences can be cleared by the system. Each store that keeps its data
/// here creates its own table in [_create] and does not open a database of its own.
///
/// **Every schema change is an `onUpgrade` step** ([_upgrade]) with a test that opens a file of
/// the previous version with data in it: released tablets hold files whose queue is money that
/// was already taken. Version 1 had no migration because nothing had been released yet.
///
/// **Where the file goes is one rule for every platform: the application support directory.** That
/// is where the other plugins already keep their files on Windows
/// (`%APPDATA%\<company>\<product>\`, taken from `Runner.rc`), so this file lives beside the
/// session and the preferences and follows them if the app is renamed. On Android that directory
/// is inside the app's private storage, like `shared_prefs/` where the session and the preferences
/// are kept; `allowBackup` is off, so none of it leaves the device.
///
/// The factory is `sqflite`'s on Android, and `sqflite_common_ffi`'s on Windows, because `sqflite`
/// itself has no Windows implementation. Windows is not a supported target yet
/// (`.claude/rules/windows.md`); this only makes the store work there.
///
/// [factory], [windows] and [supportDirectory] are for tests: they pass SQLite through FFI, say
/// which platform to behave as, and give a directory of their own. [path] is for tests that want
/// SQLite in memory.
Future<Database> openAppDatabase({
  DatabaseFactory? factory,
  String? path,
  bool? windows,
  Future<Directory> Function()? supportDirectory,
}) async {
  var opener = factory;
  if (opener == null) {
    if (windows ?? Platform.isWindows) {
      sqfliteFfiInit();
      opener = databaseFactoryFfi;
    } else {
      // Named, not the global `databaseFactory`: that one is only set when the plugin has
      // registered, and throws a StateError before it has.
      opener = databaseFactorySqflitePlugin;
    }
  }
  return opener.openDatabase(
    path ?? await _fileInSupportDirectory(supportDirectory),
    options: OpenDatabaseOptions(
      version: _version,
      onCreate: (db, version) => _create(db),
      onUpgrade: _upgrade,
    ),
  );
}

Future<String> _fileInSupportDirectory(
  Future<Directory> Function()? supportDirectory,
) async {
  final directory =
      await (supportDirectory ?? getApplicationSupportDirectory)();
  // The plugin creates it, and a test's directory may not exist yet: opening a file in a folder
  // that is not there fails in a way that reads like a corrupt database.
  await directory.create(recursive: true);
  return '${directory.path}/finnesia_pos.db';
}

/// Bumped with every migration. Version 1 is the held orders and the pending-sale queue;
/// version 2 adds the promotions and price adjustments cache (`plan/promo-diskon`);
/// version 3 adds the serial number cache and the dropped-number notes (`plan/nomor-seri`);
/// version 4 adds the till's last loaded payment methods; version 5 adds the copy of the till's
/// first screen (categories, products, stock, customers, settings); version 6 adds the shift
/// gate's last answer per cashier, for a till that opens without a connection; version 7 adds the
/// add-on groups the till last loaded (`plan/addon-varian-menu`); version 8 adds why a queued sale
/// was taken without its activity item; version 9 adds the whole catalogue, for scanning without a
/// connection.
const _version = 9;

Future<void> _create(Database db) async {
  await SqliteHoldOrderStore.createTable(db);
  await SqlitePendingSaleStore.createTable(db);
  await SqlitePricingCacheStore.createTable(db);
  await _createSerialTables(db);
  await SqlitePaymentMethodCacheStore.createTable(db);
  await SqliteTillCacheStore.createTable(db);
  await SqliteTillCacheStore.createShiftTable(db);
  await SqliteMenuOptionsCacheStore.createTable(db);
  await SqliteSerialWarningStore.addActivityLinkColumn(db);
  await SqliteCatalogStore.createTables(db);
}

/// Released tablets hold version 1 files with sales in them, so a new table or column arrives as an
/// upgrade that only adds: nothing already stored is touched.
Future<void> _upgrade(Database db, int from, int to) async {
  if (from < 2) await SqlitePricingCacheStore.createTable(db);
  if (from < 3) await _createSerialTables(db);
  if (from < 4) await SqlitePaymentMethodCacheStore.createTable(db);
  if (from < 5) await SqliteTillCacheStore.createTable(db);
  if (from < 6) await SqliteTillCacheStore.createShiftTable(db);
  if (from < 7) await SqliteMenuOptionsCacheStore.createTable(db);
  if (from < 8) await SqliteSerialWarningStore.addActivityLinkColumn(db);
  if (from < 9) await SqliteCatalogStore.createTables(db);
}

/// Version 3's tables, one place for [_create] and [_upgrade] so they cannot drift apart.
Future<void> _createSerialTables(Database db) async {
  await SqliteSerialCacheStore.createTable(db);
  await SqliteSerialWarningStore.createTable(db);
}
