/*
 * Copyright (c) Portalnesia - All Rights Reserved
 * Unauthorized copying of this file, via any medium is strictly prohibited
 * Proprietary and confidential
 * Written by Putu Aditya <aditya@portalnesia.com>
 */

import 'dart:convert';

import 'package:pn_pos/src/pos_pricing_cache.dart';
import 'package:pn_types/src/pos_promotion.dart';
import 'package:sqflite/sqflite.dart';

/// The synced promotions and price adjustments, in SQLite: one row per company and outlet, each
/// half kept as the server's JSON. SQLite rather than preferences because a till that lost its
/// cache while offline would sell at the wrong price until the network came back.
class SqlitePricingCacheStore implements PricingCacheStore {
  SqlitePricingCacheStore(this._open);

  final Future<Database> Function() _open;

  static const _table = 'pricing_cache';

  /// Called by `openAppDatabase` on create and on the upgrade to version 2.
  static Future<void> createTable(DatabaseExecutor db) => db.execute('''
    CREATE TABLE IF NOT EXISTS $_table (
      company_id TEXT NOT NULL,
      outlet_id TEXT NOT NULL,
      promotions TEXT,
      price_adjustments TEXT,
      PRIMARY KEY (company_id, outlet_id)
    )
  ''');

  /// A failure is swallowed like [write]'s: the reset that calls this has already cleared the
  /// session, and a cache left behind is not read by any other tenant (rows are keyed by
  /// company).
  @override
  Future<void> clearAll() async {
    try {
      final db = await _open();
      await db.delete(_table);
    } on Object {
      // See above: never taken down by the cache.
    }
  }

  /// An unreadable database or row reads as no cache: the cart then prices from the product, as
  /// it did before the add-ons, rather than taking the till down.
  @override
  Future<PricingSnapshot> read(String companyId, String outletId) async {
    try {
      final db = await _open();
      final rows = await db.query(
        _table,
        where: 'company_id = ? AND outlet_id = ?',
        whereArgs: [companyId, outletId],
        limit: 1,
      );
      if (rows.isEmpty) return const PricingSnapshot();
      final row = rows.first;
      return PricingSnapshot(
        promotions: _decode(
          row['promotions'],
          POSPromotionSyncResponse.fromJson,
        ),
        priceAdjustments: _decode(
          row['price_adjustments'],
          POSPriceAdjustmentSyncResponse.fromJson,
        ),
      );
    } on Object {
      // The port's contract: unreadable looks empty. Nothing a cashier could do differs.
      return const PricingSnapshot();
    }
  }

  /// A failed write is swallowed (the port's contract): the snapshot in memory still prices
  /// this session, and the next sync writes again.
  @override
  Future<void> write(
    String companyId,
    String outletId,
    PricingSnapshot snap,
  ) async {
    try {
      final db = await _open();
      final key = [companyId, outletId];
      if (snap.promotions == null && snap.priceAdjustments == null) {
        await db.delete(
          _table,
          where: 'company_id = ? AND outlet_id = ?',
          whereArgs: key,
        );
        return;
      }
      await db.insert(_table, {
        'company_id': companyId,
        'outlet_id': outletId,
        'promotions': _encode(snap.promotions),
        'price_adjustments': _encode(snap.priceAdjustments),
      }, conflictAlgorithm: ConflictAlgorithm.replace);
    } on Object {
      // See above: a cache that could not be written is not worth interrupting a sale for.
    }
  }
}

String? _encode(Object? value) => value == null ? null : jsonEncode(value);

T? _decode<T>(Object? text, T Function(Map<String, dynamic>) fromJson) {
  if (text is! String) return null;
  try {
    return fromJson(jsonDecode(text) as Map<String, dynamic>);
  } on Object {
    // One half unreadable costs that half only.
    return null;
  }
}
