/*
 * Copyright (c) Portalnesia - All Rights Reserved
 * Unauthorized copying of this file, via any medium is strictly prohibited
 * Proprietary and confidential
 * Written by Putu Aditya <aditya@portalnesia.com>
 */

import 'dart:convert';

import 'package:pn_pos/src/js_compat.dart';
import 'package:pn_pos/src/pos_receipt_layout.dart';
import 'package:pn_pos/src/pos_till_cache.dart';
import 'package:pn_types/src/api/client.dart';
import 'package:pn_types/src/api/endpoints/tenant.dart';
import 'package:pn_types/src/native/store_port.dart';
import 'package:pn_types/src/pos.dart';
import 'package:pos/printer/receipt_logo.dart' show ReceiptLogoPlace;
import 'package:pos/state/loadable.dart';

/// Where a print gets what the company's settings put on its slips: the layout and the footer.
abstract interface class ReceiptLayoutSource {
  /// The layout of a receipt or bill of [outletId], or null for the standard one. Never waits for
  /// the network and never throws, as the logo's source.
  ///
  /// [branchId] is the sale's own when the server said it. [read] is the settings just read for
  /// this print, which win over the kept ones; null when they could not be read.
  Future<POSReceiptLayout?> forPrint({
    required String outletId,
    String? branchId,
    POSPreferences? read,
  });

  /// The settings kept on the tablet, for what every slip takes from them whether or not a layout
  /// applies: the footer, and the names under the title. Null when they were never read. Never waits
  /// for the network and never throws.
  Future<POSPreferences?> kept();
}

/// The receipt layouts and footer on the tablet (`plan/struk-kustom/KONTRAK.md` §6 in `finnesia-monorepo`).
///
/// They come with the till's settings, so they live in the same kept part
/// ([TillCache.preferences]), per company and outlet: a device reset clears them with the rest, and
/// a till that is offline from the moment it opens still prints the company's own receipt. Nothing
/// kept is the standard receipt.
class ReceiptLayoutKeeper implements ReceiptLayoutSource {
  ReceiptLayoutKeeper({
    required this._client,
    required this._cache,
    required this._place,
    required this._store,
    required this._now,
  });

  final ApiClient _client;

  /// Null when the app runs without the till's copy: the layouts last only while it is open.
  final TillCacheStore? _cache;
  final ReceiptLogoPlace? Function() _place;
  final StorePort _store;
  final DateTime Function() _now;

  /// The settings as last read or kept, and whose they are: reading the store brings the whole copy
  /// of the till with it, so it is not read for every ticket.
  ReceiptLogoPlace? _memoPlace;
  POSPreferences? _memo;

  /// Takes over the layouts and footer of settings just read, and asks for the outlet's branch when one of
  /// them names a branch. Never throws for a server or a connection that fails.
  Future<void> keep(POSPreferences preferences) async {
    final place = _place();
    if (place == null) return;
    await _remember(place, preferences);
    if (preferences.receiptLayouts.every((l) => l.branchIds.isEmpty)) return;
    final String? branchId;
    try {
      branchId = (await TenantApi.outletsGet(_client, (
        id: place.outletId,
      ))).branchId;
    } on Object catch (error) {
      if (!isServerOrNetworkFailure(error)) rethrow;
      return;
    }
    if (orAbsent(branchId) == null || _place() != place) return;
    try {
      await _store.write(
        outletBranchKey,
        jsonEncode({'outlet_id': place.outletId, 'branch_id': branchId}),
      );
    } on StoreException {
      return;
    }
  }

  Future<void> _remember(
    ReceiptLogoPlace place,
    POSPreferences preferences,
  ) async {
    if (_memoPlace == place && _memo == preferences) return;
    _memoPlace = place;
    _memo = preferences;
    await _cache?.write(
      place.companyId,
      place.outletId,
      TillCache(
        preferences: TillCachePart(value: preferences, savedAt: _now()),
      ),
    );
  }

  @override
  Future<POSReceiptLayout?> forPrint({
    required String outletId,
    String? branchId,
    POSPreferences? read,
  }) async {
    final place = _place();
    if (place == null) return null;
    if (read != null) await _remember(place, read);
    final layouts = (await _settingsOf(place))?.receiptLayouts;
    if (layouts == null || layouts.isEmpty) return null;
    return pickReceiptLayout(
      layouts,
      outletId: outletId,
      branchId: orAbsent(branchId) ?? await _keptBranch(outletId),
    );
  }

  @override
  Future<POSPreferences?> kept() async {
    final place = _place();
    return place == null ? null : _settingsOf(place);
  }

  Future<POSPreferences?> _settingsOf(ReceiptLogoPlace place) async {
    if (_memoPlace == place) return _memo;
    final kept = (await _cache?.read(
      place.companyId,
      place.outletId,
    ))?.preferences?.value;
    // Settings that landed while the store was being read are newer.
    if (_memoPlace != place) {
      _memoPlace = place;
      _memo = kept;
    }
    return _memo;
  }

  Future<String?> _keptBranch(String outletId) async {
    try {
      final raw = await _store.read(outletBranchKey);
      if (raw == null) return null;
      final kept = jsonDecode(raw);
      if (kept is! Map<String, dynamic> || kept['outlet_id'] != outletId) {
        return null;
      }
      final branchId = kept['branch_id'];
      return branchId is String ? branchId : null;
    } on StoreException {
      return null;
    } on FormatException {
      return null;
    }
  }
}

/// Where the outlet's branch is kept, with the outlet it belongs to: a tablet paired to another
/// outlet must not print by this one's branch.
const outletBranchKey = 'outlet_branch';
