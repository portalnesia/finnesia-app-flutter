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
import 'package:pn_types/src/api/endpoints/pos.dart';
import 'package:pn_types/src/api/page.dart';
import 'package:pn_types/src/api/transport.dart';
import 'package:pn_types/src/company_feature.dart';
import 'package:pos/till/till_copy.dart';

const activityScheduleFeature = 'feat_activity_schedule';

/// Whether the till offers the outlet's visits of today, how many are unpaid, and the pages the
/// picker lists (`use-pos-activity-items.ts`).
///
/// The button is offered while the company has the add-on, unless the server answers that it is
/// off. A read that fails keeps what was shown, or what [copy] kept from an earlier day when
/// nothing was read yet, so an offline till keeps its button and the picker says why it is empty.
class ActivityItemsController extends ChangeNotifier {
  ActivityItemsController({
    required this.api,
    required this.outletId,
    required this.copy,
    required this.loadFeatures,
    required this.now,
  });

  final ApiClient api;
  final String outletId;

  /// Where the add-on's status is kept. Null: a till opened offline shows no button.
  final TillCopy? copy;
  final Future<List<CompanyFeature>> Function() loadFeatures;

  /// The device's clock: the day listed is the one the cashier is living in.
  final DateTime Function() now;

  bool _addOn = false;

  /// The server has answered once, so what was kept before it has nothing left to say.
  bool _answered = false;
  bool _serverOff = false;
  int _unpaidCount = 0;
  int _reads = 0;
  bool _disposed = false;

  bool get isOn => _addOn && !_serverOff && outletId.isNotEmpty;
  int get unpaidCount => isOn ? _unpaidCount : 0;

  String get _today {
    final day = now();
    String two(int n) => n.toString().padLeft(2, '0');
    return '${day.year}-${two(day.month)}-${two(day.day)}';
  }

  /// Reads the add-on, then the unpaid count. Never fails for a read without an answer.
  Future<void> refresh() async {
    if (!_answered) unawaited(_showKept());
    try {
      final features = await loadFeatures();
      if (_disposed) return;
      final at = now();
      _answered = true;
      _addOn =
          findCompanyFeature(features, activityScheduleFeature) != null &&
          isFeatureActive(features, activityScheduleFeature, now: at);
      if (copy case final copy?) unawaited(copy.keep(activitySchedule: _addOn));
      notifyListeners();
    } on Object catch (error) {
      if (error is! TransportException && error is! ApiError) rethrow;
      if (!_answered) await _showKept();
      return;
    }
    await refreshCount();
  }

  Future<void> _showKept() async {
    final kept = (await copy?.read())?.activitySchedule?.value ?? false;
    if (_disposed || _answered || _addOn == kept) return;
    _addOn = kept;
    notifyListeners();
  }

  /// Reads the unpaid count again, for a sale that may have paid a visit. One row is enough: the
  /// count comes with the page.
  Future<void> refreshCount() async {
    if (_disposed || !_addOn || outletId.isEmpty) return;
    try {
      await _read({'page_size': 1});
    } on Object catch (error) {
      if (error is! TransportException && error is! ApiError) rethrow;
    }
  }

  /// One page of today's items matching [search], from [cursor].
  Future<ActivityItemPage> readPage(String search, String? cursor) {
    final query = search.trim();
    return _read({if (query.isNotEmpty) 'q': query}, cursor: cursor);
  }

  Future<ActivityItemPage> _read(
    Map<String, Object?> query, {
    String? cursor,
  }) async {
    final read = ++_reads;
    final page = await PosApi.activityItems(
      api,
      cursor: cursor,
      query: {'outlet_id': outletId, 'date': _today, ...query},
    );
    // An older read that arrives late must not undo a newer count.
    if (!_disposed && read == _reads) {
      _serverOff = !page.enabled;
      _unpaidCount = page.unpaidCount;
      notifyListeners();
    }
    return page;
  }

  @override
  void dispose() {
    _disposed = true;
    super.dispose();
  }
}
