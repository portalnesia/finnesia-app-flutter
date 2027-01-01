/*
 * Copyright (c) Portalnesia - All Rights Reserved
 * Unauthorized copying of this file, via any medium is strictly prohibited
 * Proprietary and confidential
 * Written by Putu Aditya <aditya@portalnesia.com>
 */

import 'dart:convert';

import 'package:pn_types/src/product.dart';
import 'package:pos/native/catalog/catalog_store.dart';
import 'package:sqflite/sqflite.dart';

/// How many products are read, or turned into rows, before the screen gets a turn.
const _group = 200;

/// The catalogue in SQLite: one row per product, kept as the server's JSON (all of it in one row
/// would pass what Android reads of a row), and one row per company with the version.
class SqliteCatalogStore implements CatalogStore {
  SqliteCatalogStore(this._open);

  final Future<Database> Function() _open;

  static const _products = 'catalog_products';
  static const _versions = 'catalog_versions';

  /// Called by `openAppDatabase` on create and on the upgrade to version 9.
  static Future<void> createTables(DatabaseExecutor db) async {
    await db.execute('''
      CREATE TABLE IF NOT EXISTS $_products (
        company_id TEXT NOT NULL,
        product_id TEXT NOT NULL,
        payload TEXT NOT NULL,
        PRIMARY KEY (company_id, product_id)
      ) WITHOUT ROWID
    ''');
    await db.execute('''
      CREATE TABLE IF NOT EXISTS $_versions (
        company_id TEXT NOT NULL PRIMARY KEY,
        version TEXT NOT NULL,
        saved_at TEXT NOT NULL
      )
    ''');
  }

  @override
  Future<CatalogCopy?> read(String companyId) async {
    try {
      final db = await _open();
      final kept = await db.query(
        _versions,
        where: 'company_id = ?',
        whereArgs: [companyId],
      );
      if (kept.isEmpty) return null;
      final products = <Product>[];
      var last = '';
      while (true) {
        // One group per turn of the event loop, each found by the primary key: the read of a big
        // catalogue is spread over many frames.
        final rows = await db.query(
          _products,
          columns: ['product_id', 'payload'],
          where: 'company_id = ? AND product_id > ?',
          whereArgs: [companyId, last],
          orderBy: 'product_id',
          limit: _group,
        );
        for (final row in rows) {
          products.add(
            Product.fromJson(
              jsonDecode(row['payload']! as String) as Map<String, dynamic>,
            ),
          );
        }
        if (rows.length < _group) break;
        last = rows.last['product_id']! as String;
        await _nextTurn();
      }
      return CatalogCopy(
        version: kept.single['version']! as String,
        savedAt: DateTime.parse(kept.single['saved_at']! as String),
        products: products,
      );
    } on Object {
      // The port's contract: unreadable looks empty. That includes a copy with one bad row, whose
      // version would keep the server from sending the product again.
      return null;
    }
  }

  @override
  Future<void> write(String companyId, CatalogCopy copy) async {
    final clears = _clears;
    try {
      final db = await _open();
      final payloads = <String>[];
      for (final (i, product) in copy.products.indexed) {
        if (i > 0 && i % _group == 0) await _nextTurn();
        payloads.add(jsonEncode(product));
      }
      // One transaction, so the till never reads half of a catalogue.
      await db.transaction((txn) async {
        // Asked inside the transaction: from here on a reset waits for it, and empties it after.
        if (_clears != clears) return;
        await txn.delete(
          _products,
          where: 'company_id = ?',
          whereArgs: [companyId],
        );
        for (var from = 0; from < payloads.length; from += _group) {
          final batch = txn.batch();
          for (var i = from; i < from + _group && i < payloads.length; i++) {
            batch.insert(_products, {
              'company_id': companyId,
              'product_id': copy.products[i].id,
              'payload': payloads[i],
            }, conflictAlgorithm: ConflictAlgorithm.replace);
          }
          await batch.commit(noResult: true);
        }
        await txn.insert(_versions, {
          'company_id': companyId,
          'version': copy.version,
          'saved_at': copy.savedAt.toUtc().toIso8601String(),
        }, conflictAlgorithm: ConflictAlgorithm.replace);
      });
    } on Object {
      // The till finds codes in memory for this session, and the next change writes again.
    }
  }

  static Future<void> _nextTurn() => Future<void>.delayed(Duration.zero);

  @override
  Future<void> confirm(String companyId, DateTime savedAt) async {
    try {
      final db = await _open();
      await db.update(
        _versions,
        {'saved_at': savedAt.toUtc().toIso8601String()},
        where: 'company_id = ?',
        whereArgs: [companyId],
      );
    } on Object {
      // The copy reads as older than it is, until the next time it is confirmed.
    }
  }

  /// How often the store was emptied, for a write to see that it began before the last time.
  int _clears = 0;

  @override
  Future<void> clearAll() async {
    _clears++;
    try {
      final db = await _open();
      final batch = db.batch()
        ..delete(_products)
        ..delete(_versions);
      await batch.commit(noResult: true);
    } on Object {
      // The reset that calls this has already cleared the session, and rows are keyed by
      // company: no other tenant reads what is left.
    }
  }
}
