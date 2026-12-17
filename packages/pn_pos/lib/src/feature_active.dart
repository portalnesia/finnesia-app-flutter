/*
 * Copyright (c) Portalnesia - All Rights Reserved
 * Unauthorized copying of this file, via any medium is strictly prohibited
 * Proprietary and confidential
 * Written by Putu Aditya <aditya@portalnesia.com>
 */

import 'package:pn_types/src/company_feature.dart';

/// The sales commission add-on's id, as the server holds it.
const String salesCommissionFeature = 'feat_sales_commission';

/// The id of a plugin named by its full id ("feat_purchases") or by the short key the
/// sidebar runs use ("purchases"), which is the id without its prefix.
///
/// Ported from `featureIdOf` in `finnesia-monorepo/apps/web/src/lib/feature-active.ts` @ 7b014eb6.
String featureIdOf(String key) => key.startsWith('feat_') ? key : 'feat_$key';

/// The company's record of one plugin, found by its id and nothing else.
///
/// Ported from `findCompanyFeature` in the same file: the `code` is a catalogue label that
/// groups plugins, so it never finds one.
CompanyFeature? findCompanyFeature(
  List<CompanyFeature>? features,
  String key,
) {
  if (features == null) return null;
  final id = featureIdOf(key);
  for (final f in features) {
    if (f.featureId == id) return f;
  }
  return null;
}

/// Whether an addon is usable for the active company.
///
/// Ported from `isFeatureActive` in the same file, with [now] injected: a missing record
/// means ACTIVE, because free and always-on modules never appear in `company_features` at
/// all, so reading absence as "off" would hide every free module from every tenant.
bool isFeatureActive(
  List<CompanyFeature>? features,
  String code, {
  required DateTime now,
}) {
  final record = findCompanyFeature(features, code);
  if (record == null) return true;
  if (!record.isActive) return false;
  final expiry = record.expiredAt;
  // An expiry in the past switches it off; expiry exactly at `now` is not yet past,
  // matching `expiry < Date.now()` in the source.
  if (expiry != null && expiry.isBefore(now)) return false;
  return true;
}
