/*
 * Copyright (c) Portalnesia - All Rights Reserved
 * Unauthorized copying of this file, via any medium is strictly prohibited
 * Proprietary and confidential
 * Written by Putu Aditya <aditya@portalnesia.com>
 */

import 'package:pn_pos/src/feature_active.dart';
import 'package:pn_types/src/company_feature.dart';
import 'package:test/test.dart';

// Oracle port of `finnesia-monorepo/apps/web/src/lib/feature-active.test.ts` @ 7b014eb6,
// restricted to what the frozen contract ports: featureIdOf, findCompanyFeature, isFeatureActive.
// (featureState/featurePurgeAt/isFeatureShown are not in KONTRAK-SALES §2; the SPEC counts the
// TS file at 19 `it(` cases but only these three functions are frozen for G0 — see lane report.)
//
// `now` is injected per native-ports.md §5 because the TS reads Date.now() itself; here the
// expiry cases pass a fixed now, which is the same behaviour with the clock made explicit.

final _now = DateTime.utc(2026, 12, 16);

CompanyFeature record({
  String? featureId,
  bool isActive = true,
  DateTime? expiredAt,
}) =>
    CompanyFeature(
      featureId: featureId ?? 'feat_purchases',
      isActive: isActive,
      expiredAt: expiredAt,
    );

void main() {
  group('featureIdOf', () {
    test('keeps a full id and prefixes a short key', () {
      expect(featureIdOf('feat_purchases'), 'feat_purchases');
      expect(featureIdOf('purchases'), 'feat_purchases');
      expect(featureIdOf('feat_document_tracking'), 'feat_document_tracking');
      expect(salesCommissionFeature, 'feat_sales_commission');
    });
  });

  group('a plugin is found by its id only', () {
    test('finds it by the full id or the short key', () {
      expect(findCompanyFeature([record()], 'feat_purchases'), record());
      expect(findCompanyFeature([record()], 'purchases'), record());
    });

    test('does not find it by a different id that shares the short key', () {
      // TS guards against matching by feature.category ('purchases'): a record whose id is
      // not 'feat_purchases' must not be found by the short key, whatever it is labelled.
      // CompanyFeature carries no category field, so this is the same guard in Dart terms.
      final other = record(featureId: 'feat_purchases_extra', isActive: false);
      expect(findCompanyFeature([other], 'purchases'), isNull);
      // Not found means "no record", which reads as active: nothing switches it off.
      expect(isFeatureActive([other], 'purchases', now: _now), isTrue);
    });
  });

  group('isFeatureActive reads is_active', () {
    test('is false when the record is switched off', () {
      expect(
        isFeatureActive([record(isActive: false)], 'feat_purchases', now: _now),
        isFalse,
      );
    });

    test('is false when the expiry has passed', () {
      final expired = record(expiredAt: DateTime.utc(2000, 1, 1));
      expect(isFeatureActive([expired], 'feat_purchases', now: _now), isFalse);
    });

    test('is true while the expiry is still ahead', () {
      final future = record(expiredAt: DateTime.utc(2999, 1, 1));
      expect(isFeatureActive([future], 'feat_purchases', now: _now), isTrue);
    });
  });

  group('isFeatureActive treats a missing record as active', () {
    test('is true when the feature list is empty', () {
      // Free modules are not in company_features at all. Absence is not a verdict.
      expect(isFeatureActive(const [], 'purchases', now: _now), isTrue);
    });

    test('is true when the list has unrelated records only', () {
      final others = [record(featureId: 'feat_pos')];
      expect(isFeatureActive(others, 'accounting', now: _now), isTrue);
    });

    test('is true when the list was never read', () {
      expect(isFeatureActive(null, 'purchases', now: _now), isTrue);
    });
  });
}
