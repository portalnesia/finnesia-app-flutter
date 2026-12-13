/*
 * Copyright (c) Portalnesia - All Rights Reserved
 * Unauthorized copying of this file, via any medium is strictly prohibited
 * Proprietary and confidential
 * Written by Putu Aditya <aditya@portalnesia.com>
 */

import 'package:flutter/foundation.dart';
import 'package:pn_pos/src/pos_method_label.dart';
import 'package:pn_pos/src/pos_payment_method_cache.dart';
import 'package:pn_pos/src/pos_tender.dart';
import 'package:pn_types/src/master_data.dart';
import 'package:pos/till/till_refresh.dart';

/// The query the till asks the method list with: active methods ticked for the till, one page
/// (the endpoint's page holds at most 50, more buttons than a till shows).
const tillPaymentMethodsQuery = <String, Object?>{
  'show_in': 'pos',
  'active_only': true,
  'page_size': 50,
};

/// The company's payment methods for the till, as this device last knew them.
///
/// Loaded when the till opens, at the same moment as the promotions and price adjustments: the
/// stored list first, so a till started offline has its buttons at once, then the server's,
/// which is stored for the next start ([syncTillMethods]). The payment screen reads [options];
/// receipts, the shift report and the sale detail read [names], for a payment the server sent
/// without a name.
///
/// Null [options] means this device never loaded a list: the payment screen then offers the
/// five methods the server has always accepted (`builtinTenderOptions`).
class TenderMethods extends ChangeNotifier {
  TenderMethods({
    required this.store,
    required this.companyId,
    required this.fetch,
  });

  /// Null when the app runs without the cache (a test that boots without one): nothing is
  /// loaded, since a fetch would take an answer the fake transport queued for another request.
  final PaymentMethodCacheStore? store;
  final String companyId;
  final Future<List<PaymentMethod>> Function() fetch;

  List<TenderMethodOption>? _options;
  Future<void>? _inFlight;
  bool _disposed = false;

  /// The till's buttons in order, or null when no list was ever loaded on this device.
  List<TenderMethodOption>? get options => _options;

  /// Code to name of [options], for [posMethodLabel]'s `knownNames`.
  Map<String, String> get names =>
      methodNamesOf(_options ?? const <TenderMethodOption>[]);

  /// Reads the stored list, then asks the server. One load at a time: a second call joins the
  /// first. Never throws for a failed fetch.
  Future<void> load() {
    if (_disposed) return Future.value();
    final running = _inFlight;
    if (running != null) return running;
    return _inFlight = _run().whenComplete(() => _inFlight = null);
  }

  Future<void> _run() async {
    final store = this.store;
    if (store == null || companyId.isEmpty) return;
    final cached = await store.read(companyId);
    _apply(cached);
    Object? failed;
    final next = await syncTillMethods(
      store,
      companyId: companyId,
      cached: cached,
      fetch: () async {
        try {
          return await fetch();
        } on Object catch (error) {
          if (isReportableRefreshFailure(error)) failed = error;
          rethrow;
        }
      },
      // A reset may have cleared the cache while the answer was on its way.
      stillWanted: () => !_disposed,
    );
    _lastFailure = failed;
    _apply(next);
  }

  Object? _lastFailure;

  /// Why the last load kept the stored list (no answer, or a server error), or null when the
  /// server's list came in. A 404 (a server without the list) is an answer, not a failure.
  Object? get lastFailure => _lastFailure;

  void _apply(List<TenderMethodOption>? next) {
    if (_disposed || next == null || listEquals(next, _options)) return;
    _options = List.unmodifiable(next);
    notifyListeners();
  }

  @override
  void dispose() {
    _disposed = true;
    super.dispose();
  }
}
