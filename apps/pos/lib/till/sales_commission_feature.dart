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
import 'package:pn_types/src/company_feature.dart';
import 'package:pos/till/till_copy.dart';

/// The sales commission add-on, read when the till opens and again with the till's refresh
/// (Komisi Sales §C.3).
///
/// One request per read, kept as the `salesCommission` part of the till copy, and
/// offered to the till as [isOn]: the sales fields and the checkout read it, so it must be
/// a listenable and not a value fetched per render or per line.
///
/// A read that fails (no connection, or an answer this build cannot read) answers what was
/// kept before; when nothing was ever kept it answers off. Off is the safe side: without
/// the sales fields a sale still works, and the server treats a bill without a salesperson
/// as before, while on-without-knowing would show fields the company may not have bought.
///
/// The add-on is opt-in, so it is on only when the server names an active record of it. The
/// general rule (`isFeatureActive`: no record means active) is for modules that are always on.
/// A server older than the add-on sends no record of it and drops the `sales_id` of a
/// checkout, so reading that as "on" would lose every pick without a word.
class SalesCommissionFeature extends ChangeNotifier {
  SalesCommissionFeature({required this.api, required this.copy, this._load});

  final ApiClient api;

  /// Reads the company's add-ons, when the caller shares that read with another.
  final Future<List<CompanyFeature>> Function()? _load;

  /// The till copy the status is kept in, and read back from when the server does not
  /// answer. Null: nothing is kept, so a failed read answers off.
  final TillCopy? copy;

  /// Whether the add-on is on, as last read (or as kept). Off until a first read answers.
  final ValueNotifier<bool> isOn = ValueNotifier<bool>(false);

  /// Why the last read got no answer, or null when it did. For the till's refresh, which names
  /// the parts it could not read.
  Object? get lastFailure => _lastFailure;
  Object? _lastFailure;

  /// The server has answered once, so what was kept before it has nothing left to say.
  bool _answered = false;
  bool _disposed = false;

  /// Reads the company's add-ons, keeps the answer, and answers it. Until the first answer is
  /// in, [isOn] says what was kept, so a slow connection does not hide the fields meanwhile.
  ///
  /// [now] is injected because an expiry is compared against it (`isFeatureActive`); the
  /// clock is the caller's to give, so a test's verdict never depends on the machine's.
  Future<bool> read({required DateTime now}) async {
    if (!_answered) unawaited(_showKept());
    final bool on;
    try {
      final features = await (_load ?? () => FeaturesApi.company.call(api))();
      on =
          findCompanyFeature(features, salesCommissionFeature) != null &&
          isFeatureActive(features, salesCommissionFeature, now: now);
    } on Object catch (error) {
      // A bug stays loud; a read that never got a usable answer falls back: no connection
      // (`TransportException`), a refusal, or an answer this build cannot read (the client
      // wraps a bad payload as an `ApiError` naming the server).
      if (error is! TransportException && error is! ApiError) rethrow;
      _lastFailure = error;
      return _kept();
    }
    _answered = true;
    _lastFailure = null;
    if (copy case final copy?) unawaited(copy.keep(salesCommission: on));
    _show(on);
    return on;
  }

  Future<void> _showKept() async {
    final kept = await _readKept();
    if (!_answered) _show(kept);
  }

  /// What was kept for this till, or off when nothing was.
  Future<bool> _kept() async {
    final kept = await _readKept();
    _show(kept);
    return kept;
  }

  Future<bool> _readKept() async =>
      (await copy?.read())?.salesCommission?.value ?? false;

  void _show(bool on) {
    if (_disposed || isOn.value == on) return;
    isOn.value = on;
  }

  @override
  void dispose() {
    _disposed = true;
    isOn.dispose();
    super.dispose();
  }
}
