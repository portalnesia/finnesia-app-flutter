/*
 * Copyright (c) Portalnesia - All Rights Reserved
 * Unauthorized copying of this file, via any medium is strictly prohibited
 * Proprietary and confidential
 * Written by Putu Aditya <aditya@portalnesia.com>
 */

import 'dart:async';

import 'package:pn_pos/src/pos_receipt_logo.dart';
import 'package:pn_pos/src/pos_till_cache.dart';
import 'package:pn_types/src/api/client.dart';
import 'package:pn_types/src/api/endpoints/pos.dart';
import 'package:pn_types/src/native/store_port.dart';
import 'package:pn_types/src/pos.dart';
import 'package:pos/printer/printer_service.dart';
import 'package:pos/state/loadable.dart';

/// Where a print gets the company's receipt logo from.
abstract interface class ReceiptLogoSource {
  /// The logo for a ticket printed now with [format], or null for a ticket without one. Never
  /// waits for the network and never throws: a logo that cannot be had is no reason to hold a
  /// ticket back.
  Future<PrintLogo?> forPrint(PrinterFormatSettings format);
}

/// The paired company and outlet, whose copy holds the logo.
typedef ReceiptLogoPlace = ({String companyId, String outletId});

/// The receipt logo on the tablet (`plan/logo-struk-pos/SPEC.md` §7 in `finnesia-monorepo`).
///
/// The server turns the picture into printer dots for one paper width; [refresh] asks for the
/// width this device prints on and keeps the answer in the till's copy ([TillCache.receiptLogo]),
/// per company and outlet, so a device reset clears it with the rest. A print only reads that copy
/// ([forPrint]): the bill is printed offline, and the receipt must not wait on a slow line.
///
/// The till asks when it opens and when it refreshes, the printer settings ask when the paper width
/// changes, and a print that finds nothing kept, or the dots of another width, asks for the next
/// ticket. An older server (404) or no connection keeps what was kept; nothing kept means no logo.
class ReceiptLogoKeeper implements ReceiptLogoSource {
  ReceiptLogoKeeper({
    required this._client,
    required this._cache,
    required this._place,
    required this._store,
    required this._now,
  });

  final ApiClient _client;

  /// Null when the app runs without the till's copy: nothing is kept, and tickets have no logo.
  final TillCacheStore? _cache;
  final ReceiptLogoPlace? Function() _place;
  final StorePort _store;
  final DateTime Function() _now;

  /// The kept part as last read or written, and whose it is: the store is read once, not once per
  /// ticket, since a read brings the whole copy of the till with it.
  String? _memoKey;
  TillCachePart<POSReceiptLogo?>? _memo;

  Future<void>? _reading;

  /// The refresh under way, or a done future when none is: for a caller (a test) that has to see
  /// the background read through.
  Future<void> get refreshing => _reading ?? Future<void>.value();

  /// Asks the server for the logo at this device's paper width and keeps the answer, "no logo"
  /// included. Never throws for a server or a connection that fails; one request at a time.
  Future<void> refresh() =>
      _reading ??= _refresh().whenComplete(() => _reading = null);

  Future<void> _refresh() async {
    final cache = _cache;
    final place = _place();
    if (cache == null || place == null) return;
    final PrinterFormatSettings format;
    try {
      format = await readPrinterFormatSettings(_store);
    } on StoreException {
      return;
    }
    if (!format.printLogo) return;
    final POSReceiptLogo? logo;
    try {
      logo = await PosApi.settingsReceiptLogo(
        _client,
        query: {'columns': format.columns},
      );
    } on Object catch (error) {
      if (!isServerOrNetworkFailure(error)) rethrow;
      return;
    }
    // The tablet was released or paired elsewhere while the answer was out: it is not theirs.
    if (_place() != place) return;
    final part = TillCachePart(value: logo, savedAt: _now());
    _memoKey = _keyOf(place);
    _memo = part;
    await cache.write(
      place.companyId,
      place.outletId,
      TillCache(receiptLogo: part),
    );
  }

  @override
  Future<PrintLogo?> forPrint(PrinterFormatSettings format) async {
    if (!format.printLogo) return null;
    final cache = _cache;
    final place = _place();
    if (cache == null || place == null) return null;
    final key = _keyOf(place);
    if (_memoKey != key) {
      final kept = (await cache.read(
        place.companyId,
        place.outletId,
      )).receiptLogo;
      // A refresh that landed while the store was being read is newer.
      if (_memoKey != key) {
        _memoKey = key;
        _memo = kept;
      }
    }
    switch (pickReceiptLogo(_memo, columns: format.columns)) {
      case ReceiptLogoReady(:final logo):
        return logo;
      case ReceiptLogoNone():
        return null;
      case ReceiptLogoFetch():
        unawaited(refresh());
        return null;
    }
  }

  static String _keyOf(ReceiptLogoPlace place) =>
      '${place.companyId}/${place.outletId}';
}
