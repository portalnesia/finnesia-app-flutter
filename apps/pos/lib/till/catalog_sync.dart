/*
 * Copyright (c) Portalnesia - All Rights Reserved
 * Unauthorized copying of this file, via any medium is strictly prohibited
 * Proprietary and confidential
 * Written by Putu Aditya <aditya@portalnesia.com>
 */

import 'dart:async';

import 'package:flutter/foundation.dart';
import 'package:pn_types/src/api/transport.dart';
import 'package:pn_types/src/pos.dart';
import 'package:pn_types/src/product.dart';
import 'package:pos/native/catalog/catalog_store.dart';
import 'package:pos/state/loadable.dart';

/// Every product the company sells, kept on the device for the moments the server cannot answer.
///
/// Ported from `usePOSCatalog` and `readCatalogPages` of the web till. The rhythm is
/// `PricingSync`'s: the copy on the device at once, then the server when the till opens, every
/// [interval], and every [retryInterval] while it cannot be reached.
class CatalogSync extends ChangeNotifier {
  CatalogSync({
    required this.store,
    required this.companyId,
    required this.ask,
    required this._now,
    this.interval = const Duration(minutes: 5),
    this.retryInterval = const Duration(minutes: 1),
  });

  /// Null when the app keeps no copy: the catalogue is then held for this session only.
  final CatalogStore? store;
  final String companyId;
  final Future<POSCatalogResponse> Function({String? version, String? after})
  ask;
  final DateTime Function() _now;
  final Duration interval;
  final Duration retryInterval;

  CatalogCopy? _copy;
  Future<void>? _stored;
  Future<void>? _inFlight;
  Timer? _timer;
  bool _disposed = false;

  /// The catalogue as this device knows it now; empty until there is one.
  List<Product> get products => _copy?.products ?? const [];

  /// The catalogue once the device's storage has been looked at, or null when there is none.
  Future<CatalogCopy?> copy() async {
    await (_stored ??= _readStore());
    return _copy;
  }

  Future<void> _readStore() async {
    final store = this.store;
    if (store == null || companyId.isEmpty) return;
    final kept = await store.read(companyId);
    if (kept == null || _copy != null || _disposed) return;
    _hold(kept);
  }

  /// Reads the copy on the device, then asks the server, and keeps asking on its own timer.
  Future<void> start() => sync();

  /// One read of the server, shared with any other on its way. Nothing once disposed.
  Future<void> sync() {
    if (_disposed || companyId.isEmpty) return Future.value();
    return _inFlight ??= _run().whenComplete(() => _inFlight = null);
  }

  Future<void> _run() async {
    var reached = true;
    try {
      await _readServer(await copy());
    } on TransportException {
      reached = false;
    } on Object catch (error) {
      // The copy in use stays, also when the server is from before this read.
      if (!isServerOrNetworkFailure(error)) rethrow;
    } finally {
      _timer?.cancel();
      if (!_disposed) _timer = Timer(reached ? interval : retryInterval, sync);
    }
  }

  Future<void> _readServer(CatalogCopy? held) async {
    if (_disposed) return;
    final first = await ask(version: held?.version);
    if (_disposed || first.version.isEmpty) return;
    if (first.unchanged) {
      if (held == null) return;
      final at = _now();
      _hold(
        CatalogCopy(
          version: held.version,
          savedAt: at,
          products: held.products,
        ),
      );
      await store?.confirm(companyId, at);
      return;
    }
    final products = [...first.products.map(_kept)];
    var after = first.next;
    // One request after another: each page names where the next one starts.
    while (after != null && after.isNotEmpty) {
      final page = await ask(version: held?.version, after: after);
      if (_disposed) return;
      products.addAll(page.products.map(_kept));
      // A page that points at itself would be asked for again for ever.
      after = page.next == after ? null : page.next;
    }
    // The version of the first page: a change made while reading gives another version, so the
    // next read takes it in.
    final next = CatalogCopy(
      version: first.version,
      savedAt: _now(),
      products: products,
    );
    _hold(next);
    await store?.write(companyId, next);
  }

  /// Without the picture: its link expires.
  static Product _kept(Product product) =>
      product.image == null ? product : product.copyWith(image: null);

  void _hold(CatalogCopy next) {
    _copy = next;
    notifyListeners();
  }

  @override
  void dispose() {
    if (_disposed) return;
    _disposed = true;
    _timer?.cancel();
    super.dispose();
  }
}
