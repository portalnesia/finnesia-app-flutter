/*
 * Copyright (c) Portalnesia - All Rights Reserved
 * Unauthorized copying of this file, via any medium is strictly prohibited
 * Proprietary and confidential
 * Written by Putu Aditya <aditya@portalnesia.com>
 */

import 'dart:async';

import 'package:flutter/foundation.dart';
import 'package:pn_pos/src/pos_bundle_recipe.dart';
import 'package:pn_pos/src/pos_serial_cache.dart';
import 'package:pn_pos/src/pos_serial_cache_store.dart';
import 'package:pn_types/src/api/api_error.dart';
import 'package:pn_types/src/pos_serial.dart';
import 'package:pos/till/till_refresh.dart';

/// Keeps the serial and production numbers on hand where the shift sells from current on the
/// device (`plan/nomor-seri`, KONTRAK-POS-FLUTTER §4.4), after [PricingSync].
///
/// The stored list is used at once, so a till opened offline picks and checks numbers from what it
/// read last. The server is asked when the till opens, when the shift's warehouse changes
/// ([setWarehouse]), after a sale went through ([refresh]: the till's own checkout and the offline
/// queue), and every [interval]; while the last ask could not reach the server, every
/// [retryInterval] instead (the till has no "online" event).
///
/// The add-on is on while a list is kept ([enabled], `serialNumbersEnabled`): before the first
/// answer and after the server said it is off there is none.
class SerialSync extends ChangeNotifier {
  SerialSync({
    required this.store,
    required this.companyId,
    required this.outletId,
    String? warehouseId,
    required this.fetch,
    this.fetchRequired,
    this.fetchLookup,
    this.interval = const Duration(minutes: 5),
    this.retryInterval = const Duration(minutes: 1),
  }) : _warehouseId = _orNull(warehouseId);

  final SerialCacheStore store;
  final String companyId;
  final String outletId;

  /// `GET /pos/serial-numbers` with [query] (the place, and `since` for a delta).
  final Future<POSSerialSyncResponse> Function(Map<String, Object?> query)
  fetch;

  /// `restriction.serial_number.required` read again (`MasterApi.preferences`). None: the setting
  /// stays as stored.
  final Future<bool> Function()? fetchRequired;

  /// `GET /pos/serial-numbers/lookup` with [query] (the place and `code`). None: nothing is found
  /// online.
  final Future<List<POSSerialNumber>> Function(Map<String, Object?> query)?
  fetchLookup;

  final Duration interval;
  final Duration retryInterval;

  String? _warehouseId;
  SerialCache? _cache;
  SerialRecipes? _recipes;
  Timer? _timer;
  Future<void>? _inFlight;
  bool _again = false;
  bool _started = false;
  bool _disposed = false;

  /// The list in use: of the shift's warehouse, or of one not known.
  SerialCache? get cache => _cache;

  /// Numbers are in use at this till.
  bool get enabled => serialNumbersEnabled(_cache);

  /// A sale must carry all its numbers: only while [enabled], and only when the setting was read.
  bool get required => serialNumbersRequired(_cache);

  /// The numbers on hand.
  List<POSSerialNumber> get numbers => _cache?.numbers ?? const [];

  /// Which products and bundle components take numbers; null before the first answer.
  SerialRecipes? get recipes => _recipes;

  /// The warehouse the shift sells from, or null when not known.
  String? get warehouseId => _warehouseId;

  Object? _lastFailure;

  /// Why the last ask kept the list in use (no answer, or a server error), or null when it got
  /// through. A 403 or a 404 is an answer, not a failure.
  Object? get lastFailure => _lastFailure;

  /// Reads the stored list, then asks the server, and keeps asking on its own timer. A till that
  /// is not paired to an outlet asks nothing.
  Future<void> start() async {
    if (_disposed || _started || companyId.isEmpty || outletId.isEmpty) {
      return;
    }
    _started = true;
    await _readStored();
    await sync();
  }

  /// The shift's warehouse changed (another shift opened): a list of the old one is dropped at once
  /// and the new one read whole. The same warehouse only asks again.
  Future<void> setWarehouse(String? warehouseId) async {
    final next = _orNull(warehouseId);
    if (_disposed) return;
    if (next == _warehouseId) return sync();
    _warehouseId = next;
    if (!_started) return;
    await _readStored();
    await sync();
  }

  /// Asks again now: a sale went through, and its numbers left the stock. A read already on its
  /// way may have left before the sale, so one more follows it.
  Future<void> refresh() => sync();

  /// One ask. A call while one is out is answered by a second ask right after it.
  Future<void> sync() {
    if (_disposed || !_started) return Future.value();
    final running = _inFlight;
    if (running != null) {
      _again = true;
      return running;
    }
    return _inFlight = _run().whenComplete(() {
      _inFlight = null;
      if (_again && !_disposed) {
        _again = false;
        unawaited(sync());
      }
    });
  }

  /// The numbers the server has for [code] where the shift sells from. Throws when the request
  /// fails; empty when nobody can ask.
  Future<List<POSSerialNumber>> lookup(String code) async {
    final ask = fetchLookup;
    if (ask == null) return const [];
    return ask({...serialPlace(outletId, _warehouseId), 'code': code.trim()});
  }

  Future<void> _readStored() async {
    final stored = await readSerialCache(
      store,
      companyId,
      outletId,
      _warehouseId,
    );
    _apply(stored);
  }

  Future<void> _run() async {
    final warehouseId = _warehouseId;
    // Still the read the till wants: not disposed, and the shift did not move meanwhile.
    bool wanted() => !_disposed && warehouseId == _warehouseId;
    var reached = true;
    try {
      final next = await runSerialSync(
        store,
        companyId: companyId,
        outletId: outletId,
        warehouseId: warehouseId,
        fetch: (since) async {
          try {
            return await fetch({
              ...serialPlace(outletId, warehouseId),
              'since': ?since,
            });
          } on ApiError {
            // The server answered, if with an error: asking again in a minute gets the same.
            rethrow;
          } on Object {
            // No answer at all: the network, the one case asked about sooner.
            reached = false;
            rethrow;
          }
        },
        fetchRequired: fetchRequired,
        stillWanted: wanted,
      );
      if (wanted()) _apply(next);
      _lastFailure = null;
    } on Object catch (error) {
      // Offline or a failed call: the list in use stays, as the web keeps its stored one.
      _lastFailure = isReportableRefreshFailure(error) ? error : null;
    }
    if (_disposed) return;
    _timer?.cancel();
    _timer = Timer(reached ? interval : retryInterval, sync);
  }

  void _apply(SerialCache? next) {
    if (_disposed || next == _cache) return;
    _cache = next;
    _recipes = serialRecipesOf(next);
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

String? _orNull(String? id) => (id == null || id.isEmpty) ? null : id;
