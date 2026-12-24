/*
 * Copyright (c) Portalnesia - All Rights Reserved
 * Unauthorized copying of this file, via any medium is strictly prohibited
 * Proprietary and confidential
 * Written by Putu Aditya <aditya@portalnesia.com>
 */

import 'dart:convert';

import 'package:pn_pos/src/pos_serial_warning.dart';
import 'package:pn_pos/src/pos_serial_warning_store.dart';
import 'package:pn_types/src/pos_serial.dart';
import 'package:sqflite/sqflite.dart';

/// What the server dropped from queued sales (numbers, the link to an activity item), in SQLite (`pos_serial_warnings`). Kept apart from
/// `pending_sales` so the money queue and its counters are not touched.
class SqliteSerialWarningStore implements SerialWarningStore {
  SqliteSerialWarningStore(this._open);

  final Future<Database> Function() _open;

  static const _table = 'pos_serial_warnings';

  /// Called by `openAppDatabase` on create and on the upgrade to version 3. `position` keeps the
  /// order the entries were kept in.
  static Future<void> createTable(DatabaseExecutor db) => db.execute('''
    CREATE TABLE IF NOT EXISTS $_table (
      position INTEGER PRIMARY KEY AUTOINCREMENT,
      company_id TEXT NOT NULL,
      client_ref TEXT NOT NULL,
      sale_id TEXT,
      sale_number TEXT,
      paid_at TEXT NOT NULL,
      item_names TEXT NOT NULL,
      warnings TEXT NOT NULL,
      UNIQUE (company_id, client_ref)
    )
  ''');

  /// Called by `openAppDatabase` after [createTable] on create, and on the upgrade to version 8.
  /// Null on a sale that kept its activity link or never had one.
  ///
  /// Nothing when the column is there: an older app opened in between lowers the version of the file
  /// and leaves the column, and a failed upgrade would lock the held orders and the queue away.
  static Future<void> addActivityLinkColumn(DatabaseExecutor db) async {
    final columns = await db.rawQuery('PRAGMA table_info($_table)');
    if (columns.any((c) => c['name'] == 'activity_link_warning')) return;
    await db.execute(
      'ALTER TABLE $_table ADD COLUMN activity_link_warning TEXT',
    );
  }

  /// A row that cannot be read is left out and the rest returned; an unreadable database reads as
  /// empty (the port's contract).
  @override
  Future<List<SerialWarningEntry>> readAll(String companyId) async {
    try {
      final db = await _open();
      final rows = await db.query(
        _table,
        where: 'company_id = ?',
        whereArgs: [companyId],
        orderBy: 'position',
      );
      return [for (final row in rows) ?_tryRead(row)];
    } on Object {
      return const [];
    }
  }

  /// A failed write is swallowed: the sale is already posted, only the note to the cashier is
  /// lost. Replacing takes a new position, so it reads as the latest.
  @override
  Future<void> put(SerialWarningEntry entry) async {
    try {
      final db = await _open();
      await db.insert(_table, {
        'company_id': entry.companyId,
        'client_ref': entry.clientRef,
        'sale_id': entry.saleId,
        'sale_number': entry.saleNumber,
        'paid_at': entry.paidAt,
        'item_names': jsonEncode(entry.itemNames),
        'warnings': jsonEncode([for (final w in entry.warnings) w.toJson()]),
        'activity_link_warning': entry.activityLinkWarning,
      }, conflictAlgorithm: ConflictAlgorithm.replace);
    } on Object {
      // See above.
    }
  }

  @override
  Future<void> remove(String companyId, String clientRef) async {
    try {
      final db = await _open();
      await db.delete(
        _table,
        where: 'company_id = ? AND client_ref = ?',
        whereArgs: [companyId, clientRef],
      );
    } on Object {
      // The entry shows again next time; nothing else is affected.
    }
  }

  @override
  Future<void> clearAll() async {
    try {
      final db = await _open();
      await db.delete(_table);
    } on Object {
      // Like the other caches: a reset is not stopped by it.
    }
  }
}

SerialWarningEntry? _tryRead(Map<String, Object?> row) {
  try {
    return SerialWarningEntry(
      companyId: row['company_id']! as String,
      clientRef: row['client_ref']! as String,
      saleId: row['sale_id'] as String?,
      saleNumber: row['sale_number'] as String?,
      paidAt: row['paid_at']! as String,
      itemNames: [
        for (final n
            in jsonDecode(row['item_names']! as String) as List<Object?>)
          n! as String,
      ],
      warnings: [
        for (final w in jsonDecode(row['warnings']! as String) as List<Object?>)
          POSSerialWarning.fromJson(w! as Map<String, dynamic>),
      ],
      activityLinkWarning: row['activity_link_warning'] as String?,
    );
  } on Object {
    return null;
  }
}
