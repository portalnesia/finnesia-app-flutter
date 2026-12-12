/*
 * Copyright (c) Portalnesia - All Rights Reserved
 * Unauthorized copying of this file, via any medium is strictly prohibited
 * Proprietary and confidential
 * Written by Putu Aditya <aditya@portalnesia.com>
 */

import 'dart:convert';

import 'package:pn_pos/src/pos_payment_method_cache.dart';
import 'package:pn_pos/src/pos_tender.dart';
import 'package:sqflite/sqflite.dart';

/// The till's last loaded payment methods, in SQLite: one row per company, the list kept as
/// JSON in the order the till shows it. SQLite for the reason the pricing cache gives: a till
/// that lost its list while offline would show buttons the company switched off.
class SqlitePaymentMethodCacheStore implements PaymentMethodCacheStore {
  SqlitePaymentMethodCacheStore(this._open);

  final Future<Database> Function() _open;

  static const _table = 'payment_method_cache';

  /// Called by `openAppDatabase` on create and on the upgrade to version 4.
  static Future<void> createTable(DatabaseExecutor db) => db.execute('''
    CREATE TABLE IF NOT EXISTS $_table (
      company_id TEXT NOT NULL PRIMARY KEY,
      methods TEXT NOT NULL
    )
  ''');

  /// An unreadable database or row reads as nothing stored: the till then offers the methods
  /// the server has always accepted, rather than no way to take money.
  @override
  Future<List<TenderMethodOption>?> read(String companyId) async {
    try {
      final db = await _open();
      final rows = await db.query(
        _table,
        where: 'company_id = ?',
        whereArgs: [companyId],
        limit: 1,
      );
      if (rows.isEmpty) return null;
      return _decode(rows.first['methods']);
    } on Object {
      // The port's contract: unreadable looks like nothing stored.
      return null;
    }
  }

  /// A failed write is swallowed (the port's contract): the list in memory still serves this
  /// session, and the next load writes again.
  @override
  Future<void> write(String companyId, List<TenderMethodOption> methods) async {
    try {
      final db = await _open();
      await db.insert(_table, {
        'company_id': companyId,
        'methods': jsonEncode([for (final m in methods) m.toJson()]),
      }, conflictAlgorithm: ConflictAlgorithm.replace);
    } on Object {
      // See above: a cache that could not be written is not worth interrupting a sale for.
    }
  }

  /// A failure is swallowed like [write]'s: the reset that calls this has already cleared the
  /// session, and rows are keyed by company, so no other tenant reads them.
  @override
  Future<void> clearAll() async {
    try {
      final db = await _open();
      await db.delete(_table);
    } on Object {
      // See above: never taken down by the cache.
    }
  }
}

List<TenderMethodOption>? _decode(Object? text) {
  if (text is! String) return null;
  try {
    final list = jsonDecode(text);
    if (list is! List) return null;
    return [
      for (final m in list)
        TenderMethodOption.fromJson(m as Map<String, dynamic>),
    ];
  } on Object {
    // A row that is not a list of methods is no list at all: half a list would hide buttons.
    return null;
  }
}
