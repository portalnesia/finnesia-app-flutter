/*
 * Copyright (c) Portalnesia - All Rights Reserved
 * Unauthorized copying of this file, via any medium is strictly prohibited
 * Proprietary and confidential
 * Written by Putu Aditya <aditya@portalnesia.com>
 */

import 'package:pn_pos/src/pos_till_cache.dart';
import 'package:pn_types/src/category.dart';
import 'package:pn_types/src/master_data.dart';
import 'package:pn_types/src/pos.dart';
import 'package:pn_types/src/product.dart';

/// One till screen's handle on the copy of its first screen ([TillCache]).
///
/// The store is read once for every part of the till (the catalogue, the customers, the
/// settings), and the copy in memory follows every answer kept since, so a part that falls back
/// to the copy gets the latest answer this till saw, not the one it opened with.
class TillCopy {
  TillCopy({
    required this.store,
    required this.companyId,
    required this.outletId,
    required this._now,
  });

  /// Null when the app runs without the copy: nothing is read or kept.
  final TillCacheStore? store;
  final String companyId;
  final String outletId;
  final DateTime Function() _now;

  Future<void>? _loaded;

  /// What was kept in this session, laid over what the store had.
  TillCache _kept = const TillCache();
  bool _closed = false;

  bool get _usable => store != null && companyId.isNotEmpty;

  /// Whether [keep] would keep anything: a read made only to be kept is not worth making
  /// otherwise.
  bool get canKeep => _usable && !_closed;

  /// The copy as this till knows it: the store's, with what was kept since on top.
  Future<TillCache> read() async {
    await (_loaded ??= _readStore());
    return _kept;
  }

  Future<void> _readStore() async {
    final store = this.store;
    if (store == null || !_usable) return;
    final stored = await store.read(companyId, outletId);
    // A part kept while the read was out is newer than the stored one.
    _kept = stored.withParts(_kept);
  }

  /// [contact] without what identifies the person: the tablet is shared, and nothing offline reads
  /// these.
  static Contact _withoutIdentity(Contact contact) =>
      contact.copyWith(birthDate: null, gender: null, identityNumber: null);

  /// Keeps the parts given, stamped now, in memory and in the store. Never throws (the store's
  /// contract); nothing once [close]d.
  Future<void> keep({
    List<Category>? categories,
    List<Product>? products,
    Map<String, num>? stock,
    List<Contact>? customers,
    Contact? defaultCustomer,
    POSPreferences? preferences,
    bool? salesCommission,
    List<Contact>? salesPeople,
    bool? activitySchedule,
  }) async {
    final store = this.store;
    if (store == null || !_usable || _closed) return;
    final at = _now();
    TillCachePart<T>? part<T>(T? value) =>
        value == null ? null : TillCachePart(value: value, savedAt: at);
    final parts = TillCache(
      categories: part(categories),
      products: part(products),
      stock: part(stock),
      customers: part(customers?.map(_withoutIdentity).toList()),
      defaultCustomer: part(
        defaultCustomer == null ? null : _withoutIdentity(defaultCustomer),
      ),
      preferences: part(preferences),
      salesCommission: part(salesCommission),
      salesPeople: part(salesPeople?.map(_withoutIdentity).toList()),
      activitySchedule: part(activitySchedule),
    );
    _kept = _kept.withParts(parts);
    await store.write(companyId, outletId, parts);
  }

  /// The till is gone: a device reset may clear the store after it, and an answer that arrives
  /// late must not put the tenant's data back.
  void close() => _closed = true;
}
