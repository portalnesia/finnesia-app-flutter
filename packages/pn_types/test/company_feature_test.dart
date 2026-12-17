/*
 * Copyright (c) Portalnesia - All Rights Reserved
 * Unauthorized copying of this file, via any medium is strictly prohibited
 * Proprietary and confidential
 * Written by Putu Aditya <aditya@portalnesia.com>
 */

import 'dart:convert';

import 'package:pn_types/src/api/endpoints/features.dart';
import 'package:pn_types/src/company_feature.dart';
import 'package:test/test.dart';

CompanyFeature parse(String json) =>
    CompanyFeature.fromJson(jsonDecode(json) as Map<String, dynamic>);

void main() {
  group('CompanyFeature wire format', () {
    test(
      'reads feature_id, is_active and expired_at as the API sends them',
      () {
        final f = parse(
          '{"feature_id":"feat_sales_commission","is_active":true,'
          '"expired_at":"2027-01-01T00:00:00Z"}',
        );
        expect(f.featureId, 'feat_sales_commission');
        expect(f.isActive, isTrue);
        expect(f.expiredAt, DateTime.utc(2027, 1, 1));
      },
    );

    test('is_active absent reads as true, so an older record stays usable', () {
      expect(parse('{"feature_id":"feat_x"}').isActive, isTrue);
    });

    test('expired_at absent reads as null', () {
      expect(parse('{"feature_id":"feat_x"}').expiredAt, isNull);
    });

    test('writes the fields back under their wire names', () {
      final json = CompanyFeature(
        featureId: 'feat_sales_commission',
        isActive: false,
        expiredAt: DateTime.utc(2000, 1, 1),
      ).toJson();
      expect(json['feature_id'], 'feat_sales_commission');
      expect(json['is_active'], isFalse);
      expect(json['expired_at'], '2000-01-01T00:00:00.000Z');
    });
  });

  group('FeaturesApi.company parser', () {
    test('null data reads as an empty list (Go nil slice)', () {
      expect(FeaturesApi.company.parse(null), isEmpty);
    });

    test('a list of records parses in order', () {
      final parsed = FeaturesApi.company.parse([
        {'feature_id': 'feat_a', 'is_active': true},
        {'feature_id': 'feat_sales_commission', 'is_active': false},
      ]);
      expect(parsed.map((f) => f.featureId), [
        'feat_a',
        'feat_sales_commission',
      ]);
      expect(parsed[1].isActive, isFalse);
      expect(parsed[0].isActive, isTrue);
    });
  });
}
