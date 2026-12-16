/*
 * Copyright (c) Portalnesia - All Rights Reserved
 * Unauthorized copying of this file, via any medium is strictly prohibited
 * Proprietary and confidential
 * Written by Putu Aditya <aditya@portalnesia.com>
 */

import 'dart:async';

import 'package:flutter/foundation.dart';
import 'package:pn_pos/src/feature_active.dart';
import 'package:pn_types/src/api/api_error.dart';
import 'package:pn_types/src/api/client.dart';
import 'package:pn_types/src/api/endpoints/features.dart';
import 'package:pn_types/src/api/transport.dart';
import 'package:pos/till/till_copy.dart';

/// The sales commission add-on, read once when the till opens (Komisi Sales §C.3).
///
/// One request per till opening, kept as the `salesCommission` part of the till copy, and
/// offered to the till as [isOn]: the sales fields and the checkout read it, so it must be
/// a listenable and not a value fetched per render or per line.
///
/// A read that fails (no connection, or an answer this build cannot read) answers what was
/// kept before; when nothing was ever kept it answers off. Off is the safe side: without
/// the sales fields a sale still works, and the server treats a bill without a salesperson
/// as before, while on-without-knowing would show fields the company may not have bought.
class SalesCommissionFeature extends ChangeNotifier {
  SalesCommissionFeature({required this.api, required this.copy});

  final ApiClient api;

  /// The till copy the status is kept in, and read back from when the server does not
  /// answer. Null: nothing is kept, so a failed read answers off.
  final TillCopy? copy;

  /// Whether the add-on is on, as last read (or as kept). Off until a first read answers.
  final ValueNotifier<bool> isOn = ValueNotifier<bool>(false);

  /// Reads the company's add-ons once, keeps the answer, and answers it.
  ///
  /// [now] is injected because an expiry is compared against it (`isFeatureActive`); the
  /// clock is the caller's to give, so a test's verdict never depends on the machine's.
  Future<bool> read({required DateTime now}) async {
    final bool on;
    try {
      final features = await FeaturesApi.company.call(api);
      on = isFeatureActive(features, salesCommissionFeature, now: now);
    } on Object catch (error) {
      // A bug stays loud; a read that never got a usable answer falls back: no connection
      // (`TransportException`), a refusal, or an answer this build cannot read (the client
      // wraps a bad payload as an `ApiError` naming the server).
      if (error is! TransportException && error is! ApiError) rethrow;
      return _kept();
    }
    if (copy case final copy?) unawaited(copy.keep(salesCommission: on));
    if (isOn.value != on) isOn.value = on;
    return on;
  }

  /// What was kept for this till, or off when nothing was.
  Future<bool> _kept() async {
    final kept = (await copy?.read())?.salesCommission?.value ?? false;
    if (isOn.value != kept) isOn.value = kept;
    return kept;
  }

  @override
  void dispose() {
    isOn.dispose();
    super.dispose();
  }
}

/// The frozen contract's one-shot form (KONTRAK-SALES §2): read the status through a
/// [SalesCommissionFeature] and answer it. The till holds the feature for its
/// [SalesCommissionFeature.isOn] listenable; this is the same read without one.
Future<bool> readSalesCommission(
  ApiClient api,
  TillCopy? cache, {
  required DateTime now,
}) async {
  final feature = SalesCommissionFeature(api: api, copy: cache);
  try {
    return await feature.read(now: now);
  } finally {
    feature.dispose();
  }
}
