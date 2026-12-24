/*
 * Copyright (c) Portalnesia - All Rights Reserved
 * Unauthorized copying of this file, via any medium is strictly prohibited
 * Proprietary and confidential
 * Written by Putu Aditya <aditya@portalnesia.com>
 */

import 'dart:convert';

import 'package:pn_types/src/addon.dart';
import 'package:pos/native/menu_options/menu_options_cache.dart';
import 'package:sqflite/sqflite.dart';

/// The add-on groups the till last loaded, in SQLite: one row per company and outlet, kept as the
/// server's JSON. SQLite for the reason [SqlitePricingCacheStore] is: a till that lost its copy
/// while offline would sell every menu without the add-ons its guests order.
class SqliteMenuOptionsCacheStore implements MenuOptionsCacheStore {
  SqliteMenuOptionsCacheStore(this._open);

  final Future<Database> Function() _open;

  static const _table = 'menu_options_cache';

  /// Called by `openAppDatabase` on create and on the upgrade to version 7.
  static Future<void> createTable(DatabaseExecutor db) => db.execute('''
    CREATE TABLE IF NOT EXISTS $_table (
      company_id TEXT NOT NULL,
      outlet_id TEXT NOT NULL,
      options TEXT NOT NULL,
      PRIMARY KEY (company_id, outlet_id)
    )
  ''');

  @override
  Future<POSMenuOptionsResponse?> read(
    String companyId,
    String outletId,
  ) async {
    try {
      final db = await _open();
      final rows = await db.query(
        _table,
        where: 'company_id = ? AND outlet_id = ?',
        whereArgs: [companyId, outletId],
        limit: 1,
      );
      if (rows.isEmpty) return null;
      return POSMenuOptionsResponse.fromJson(
        jsonDecode(rows.first['options']! as String) as Map<String, dynamic>,
      );
    } on Object {
      // The port's contract: unreadable looks empty. Nothing a cashier could do differs.
      return null;
    }
  }

  @override
  Future<void> write(
    String companyId,
    String outletId,
    POSMenuOptionsResponse options,
  ) async {
    try {
      final db = await _open();
      await db.insert(_table, {
        'company_id': companyId,
        'outlet_id': outletId,
        'options': jsonEncode(options),
      }, conflictAlgorithm: ConflictAlgorithm.replace);
    } on Object {
      // The groups in memory still serve this session, and the next sync writes again.
    }
  }

  @override
  Future<void> clearAll() async {
    try {
      final db = await _open();
      await db.delete(_table);
    } on Object {
      // The reset that calls this has already cleared the session, and rows are keyed by
      // company: no other tenant reads what is left.
    }
  }
}
