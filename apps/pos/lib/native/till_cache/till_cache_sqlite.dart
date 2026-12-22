/*
 * Copyright (c) Portalnesia - All Rights Reserved
 * Unauthorized copying of this file, via any medium is strictly prohibited
 * Proprietary and confidential
 * Written by Putu Aditya <aditya@portalnesia.com>
 */

import 'dart:convert';

import 'package:pn_pos/src/pos_till_cache.dart';
import 'package:pn_types/src/category.dart';
import 'package:pn_types/src/master_data.dart';
import 'package:pn_types/src/pos.dart';
import 'package:pn_types/src/pos_shift.dart';
import 'package:pn_types/src/product.dart';
import 'package:sqflite/sqflite.dart';

/// The copy of the till's first screen, in SQLite: one row per company, outlet and part, the part
/// kept as JSON with when it was read. One row per part so the reads that fill it, which answer
/// apart, each replace their own row without reading the others first.
class SqliteTillCacheStore implements TillCacheStore {
  SqliteTillCacheStore(this._open);

  final Future<Database> Function() _open;

  static const _table = 'till_cache';

  /// Called by `openAppDatabase` on create and on the upgrade to version 5.
  static Future<void> createTable(DatabaseExecutor db) => db.execute('''
    CREATE TABLE IF NOT EXISTS $_table (
      company_id TEXT NOT NULL,
      outlet_id TEXT NOT NULL,
      part TEXT NOT NULL,
      saved_at TEXT NOT NULL,
      payload TEXT NOT NULL,
      PRIMARY KEY (company_id, outlet_id, part)
    )
  ''');

  /// An unreadable database reads as nothing kept, and an unreadable row as that part not kept:
  /// the till then shows what the server answers, as it did before there was a copy.
  @override
  Future<TillCache> read(String companyId, String outletId) async {
    final List<Map<String, Object?>> rows;
    try {
      final db = await _open();
      rows = await db.query(
        _table,
        where: 'company_id = ? AND outlet_id = ?',
        whereArgs: [companyId, outletId],
      );
    } on Object {
      // The port's contract: unreadable looks like nothing kept.
      return const TillCache();
    }
    var cache = const TillCache();
    for (final row in rows) {
      cache = _withRow(cache, row);
    }
    return cache;
  }

  /// One batch for every part given, so a write is one commit. A failure is swallowed (the
  /// port's contract): the till still shows what it read, and the next read writes again.
  @override
  Future<void> write(String companyId, String outletId, TillCache parts) async {
    final rows = _rowsOf(parts);
    if (rows.isEmpty) return;
    try {
      final db = await _open();
      final batch = db.batch();
      for (final (part, savedAt, payload) in rows) {
        batch.insert(_table, {
          'company_id': companyId,
          'outlet_id': outletId,
          'part': part,
          'saved_at': savedAt.toUtc().toIso8601String(),
          'payload': payload,
        }, conflictAlgorithm: ConflictAlgorithm.replace);
      }
      await batch.commit(noResult: true);
    } on Object {
      // See above: a copy that could not be kept is not worth interrupting a sale for.
    }
  }

  static const _shiftTable = 'shift_gate_cache';

  /// Called by `openAppDatabase` on create and on the upgrade to version 6. One row per company,
  /// outlet and cashier: each cashier's gate opens on their own last answer, never another's.
  static Future<void> createShiftTable(DatabaseExecutor db) => db.execute('''
    CREATE TABLE IF NOT EXISTS $_shiftTable (
      company_id TEXT NOT NULL,
      outlet_id TEXT NOT NULL,
      cashier_id TEXT NOT NULL,
      saved_at TEXT NOT NULL,
      shift TEXT,
      preferences TEXT NOT NULL,
      PRIMARY KEY (company_id, outlet_id, cashier_id)
    )
  ''');

  /// Unreadable (the database or the row) reads as nothing kept: the gate then asks for a
  /// connection, as it did before there was a copy.
  @override
  Future<KeptShiftContext?> readShiftContext(
    String companyId,
    String outletId,
    String cashierId,
  ) async {
    try {
      final db = await _open();
      final rows = await db.query(
        _shiftTable,
        where: 'company_id = ? AND outlet_id = ? AND cashier_id = ?',
        whereArgs: [companyId, outletId, cashierId],
      );
      if (rows.isEmpty) return null;
      return _shiftContextOf(rows.single);
    } on Object {
      // The port's contract: unreadable looks like nothing kept.
      return null;
    }
  }

  /// A failure is swallowed (the port's contract): the gate has its answer, and the next read
  /// writes again.
  @override
  Future<void> writeShiftContext(
    String companyId,
    String outletId,
    String cashierId,
    KeptShiftContext context,
  ) async {
    try {
      final db = await _open();
      await db.insert(_shiftTable, {
        'company_id': companyId,
        'outlet_id': outletId,
        'cashier_id': cashierId,
        'saved_at': context.savedAt.toUtc().toIso8601String(),
        'shift': switch (context.shift) {
          final shift? => jsonEncode(shift),
          null => null,
        },
        'preferences': jsonEncode(context.preferences),
      }, conflictAlgorithm: ConflictAlgorithm.replace);
    } on Object {
      // See above: a context that could not be kept is not worth interrupting the gate for.
    }
  }

  /// Both tables in one batch, so a reset leaves neither half behind. A failure is swallowed
  /// like [write]'s: the reset that calls this has already cleared the session, and rows are
  /// keyed by company, so no other tenant reads them.
  @override
  Future<void> clearAll() async {
    try {
      final db = await _open();
      final batch = db.batch()
        ..delete(_table)
        ..delete(_shiftTable);
      await batch.commit(noResult: true);
    } on Object {
      // See above: never taken down by the copy.
    }
  }
}

/// The context [row] holds. Throws when it cannot be read; the caller reads that as nothing kept.
KeptShiftContext _shiftContextOf(Map<String, Object?> row) {
  final savedAt = DateTime.parse('${row['saved_at']}');
  final shift = row['shift'];
  return KeptShiftContext(
    shift: shift is String ? POSShift.fromJson(_map(jsonDecode(shift))) : null,
    preferences: POSPreferences.fromJson(
      _map(jsonDecode(row['preferences'] as String)),
    ),
    savedAt: savedAt,
  );
}

const _categories = 'categories';
const _products = 'products';
const _stock = 'stock';
const _customers = 'customers';
const _defaultCustomer = 'default_customer';
const _preferences = 'preferences';
const _salesCommission = 'sales_commission';
const _salesPeople = 'sales_people';
const _activitySchedule = 'activity_schedule';
const _receiptLogo = 'receipt_logo';

List<(String, DateTime, String)> _rowsOf(TillCache parts) => [
  if (parts.categories case final p?)
    (_categories, p.savedAt, jsonEncode(p.value)),
  if (parts.products case final p?) (_products, p.savedAt, jsonEncode(p.value)),
  if (parts.stock case final p?) (_stock, p.savedAt, jsonEncode(p.value)),
  if (parts.customers case final p?)
    (_customers, p.savedAt, jsonEncode(p.value)),
  if (parts.defaultCustomer case final p?)
    (_defaultCustomer, p.savedAt, jsonEncode(p.value)),
  if (parts.preferences case final p?)
    (_preferences, p.savedAt, jsonEncode(p.value)),
  if (parts.salesCommission case final p?)
    (_salesCommission, p.savedAt, jsonEncode(p.value)),
  if (parts.salesPeople case final p?)
    (_salesPeople, p.savedAt, jsonEncode(p.value)),
  if (parts.activitySchedule case final p?)
    (_activitySchedule, p.savedAt, jsonEncode(p.value)),
  // A null logo is kept as JSON `null`: the server said there is none.
  if (parts.receiptLogo case final p?)
    (_receiptLogo, p.savedAt, jsonEncode(p.value)),
];

/// [cache] with the part [row] holds, or unchanged when the row cannot be read: a part another
/// build wrote, or a payload that is not what this build expects.
TillCache _withRow(TillCache cache, Map<String, Object?> row) {
  final savedAt = DateTime.tryParse('${row['saved_at']}');
  final text = row['payload'];
  if (savedAt == null || text is! String) return cache;
  try {
    final json = jsonDecode(text);
    TillCachePart<T> part<T>(T value) =>
        TillCachePart(value: value, savedAt: savedAt);
    return switch (row['part']) {
      _categories => cache.copyWith(
        categories: part(_list(json, Category.fromJson)),
      ),
      _products => cache.copyWith(
        products: part(_list(json, Product.fromJson)),
      ),
      _stock => cache.copyWith(stock: part(_stockOf(json))),
      _customers => cache.copyWith(
        customers: part(_list(json, Contact.fromJson)),
      ),
      _defaultCustomer => cache.copyWith(
        defaultCustomer: part(Contact.fromJson(_map(json))),
      ),
      _preferences => cache.copyWith(
        preferences: part(POSPreferences.fromJson(_map(json))),
      ),
      _salesCommission => cache.copyWith(salesCommission: part(json as bool)),
      _salesPeople => cache.copyWith(
        salesPeople: part(_list(json, Contact.fromJson)),
      ),
      _activitySchedule => cache.copyWith(activitySchedule: part(json as bool)),
      _receiptLogo => cache.copyWith(
        receiptLogo: part<POSReceiptLogo?>(
          json == null ? null : POSReceiptLogo.fromJson(_map(json)),
        ),
      ),
      _ => cache,
    };
  } on Object {
    // One unreadable part is left out alone; the others still show.
    return cache;
  }
}

List<T> _list<T>(Object? json, T Function(Map<String, dynamic>) read) => [
  for (final item in json as List) read(_map(item)),
];

Map<String, dynamic> _map(Object? json) => json as Map<String, dynamic>;

Map<String, num> _stockOf(Object? json) => {
  for (final MapEntry(:key, :value) in _map(json).entries) key: value as num,
};
