/*
 * Copyright (c) Portalnesia - All Rights Reserved
 * Unauthorized copying of this file, via any medium is strictly prohibited
 * Proprietary and confidential
 * Written by Putu Aditya <aditya@portalnesia.com>
 */

import 'dart:convert';

import 'package:pn_pos/src/pos_serial_cache.dart';
import 'package:pn_pos/src/pos_serial_cache_store.dart';
import 'package:pn_types/src/pos_serial.dart';
import 'package:sqflite/sqflite.dart';

/// The numbers on hand where the outlet sells from, in SQLite: one row per company and outlet,
/// each list kept as the server's JSON. SQLite rather than preferences because a till that lost
/// its list while offline could no longer check a number until the network came back.
class SqliteSerialCacheStore implements SerialCacheStore {
  SqliteSerialCacheStore(this._open);

  final Future<Database> Function() _open;

  static const _table = 'serial_cache';

  /// Called by `openAppDatabase` on create and on the upgrade to version 3.
  ///
  /// `products` and `bundles` are null until an answer carried them; `required` is null until
  /// the setting was read, otherwise 0 or 1.
  static Future<void> createTable(DatabaseExecutor db) => db.execute('''
    CREATE TABLE IF NOT EXISTS $_table (
      company_id TEXT NOT NULL,
      outlet_id TEXT NOT NULL,
      warehouse_id TEXT,
      synced_at TEXT NOT NULL,
      numbers TEXT NOT NULL,
      products TEXT,
      bundles TEXT,
      required INTEGER,
      PRIMARY KEY (company_id, outlet_id)
    )
  ''');

  /// A failure is swallowed like [write]'s: the reset that calls this has already cleared the
  /// session, and a list left behind is not read by another tenant (rows are keyed by company).
  @override
  Future<void> clearAll() async {
    try {
      final db = await _open();
      await db.delete(_table);
    } on Object {
      // See above: never taken down by the cache.
    }
  }

  /// An unreadable database or row reads as no list: the till then sells without numbers rather
  /// than going down.
  @override
  Future<SerialCache?> read(String companyId, String outletId) async {
    try {
      final db = await _open();
      final rows = await db.query(
        _table,
        where: 'company_id = ? AND outlet_id = ?',
        whereArgs: [companyId, outletId],
        limit: 1,
      );
      if (rows.isEmpty) return null;
      final row = rows.first;
      final required = row['required'];
      return SerialCache(
        numbers: _list(row['numbers'], POSSerialNumber.fromJson)!,
        syncedAt: row['synced_at']! as String,
        warehouseId: row['warehouse_id'] as String?,
        products: _list(row['products'], POSSerialProduct.fromJson),
        bundles: _list(row['bundles'], POSSerialBundle.fromJson),
        required: required is int ? required != 0 : null,
      );
    } on Object {
      // The port's contract: unreadable looks like no list.
      return null;
    }
  }

  /// A failed write is swallowed (the port's contract): the list in memory still serves this
  /// session, and the next sync writes again. A null list removes the row.
  @override
  Future<void> write(
    String companyId,
    String outletId,
    SerialCache? cache,
  ) async {
    try {
      final db = await _open();
      if (cache == null) {
        await db.delete(
          _table,
          where: 'company_id = ? AND outlet_id = ?',
          whereArgs: [companyId, outletId],
        );
        return;
      }
      await db.insert(_table, {
        'company_id': companyId,
        'outlet_id': outletId,
        'warehouse_id': cache.warehouseId,
        'synced_at': cache.syncedAt,
        'numbers': jsonEncode([for (final n in cache.numbers) n.toJson()]),
        'products': _encode(cache.products?.map((p) => p.toJson())),
        'bundles': _encode(cache.bundles?.map((b) => b.toJson())),
        'required': cache.required == null ? null : (cache.required! ? 1 : 0),
      }, conflictAlgorithm: ConflictAlgorithm.replace);
    } on Object {
      // See above: a cache that could not be written is not worth interrupting a sale for.
    }
  }
}

String? _encode(Iterable<Object?>? list) =>
    list == null ? null : jsonEncode(list.toList());

/// Null for a column that is null; a column that is not a JSON list throws, and [read] turns that
/// into no list at all (a half-readable list would let a number pass that is not on hand).
List<T>? _list<T>(Object? text, T Function(Map<String, dynamic>) fromJson) {
  if (text is! String) return null;
  return [
    for (final e in jsonDecode(text) as List<Object?>)
      fromJson(e! as Map<String, dynamic>),
  ];
}
