/*
 * Copyright (c) Portalnesia - All Rights Reserved
 * Unauthorized copying of this file, via any medium is strictly prohibited
 * Proprietary and confidential
 * Written by Putu Aditya <aditya@portalnesia.com>
 */

// ignore_for_file: invalid_annotation_target (freezed reads json_serializable's options from the factory constructor, which is the pattern its docs prescribe)

import 'package:freezed_annotation/freezed_annotation.dart';

part 'company_feature.freezed.dart';
part 'company_feature.g.dart';

/// One add-on as the company holds it, as `GET /api/v1/company-features` sends it.
///
/// Ported from `CompanyFeature` in `finnesia-monorepo/packages/types/src/feature.ts` @ 7b014eb6,
/// trimmed to what `isFeatureActive` reads: the id and the two fields that decide whether the
/// add-on is usable. The catalogue category (`feature.category`) is not ported: nothing in the
/// till reads it, and matching by it is the bug the source guards against.
@freezed
abstract class CompanyFeature with _$CompanyFeature {
  const factory CompanyFeature({
    @JsonKey(name: 'feature_id') required String featureId,
    @JsonKey(name: 'is_active') @Default(true) bool isActive,
    @JsonKey(name: 'expired_at') DateTime? expiredAt,
  }) = _CompanyFeature;

  factory CompanyFeature.fromJson(Map<String, dynamic> json) =>
      _$CompanyFeatureFromJson(json);
}
