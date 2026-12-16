/*
 * Copyright (c) Portalnesia - All Rights Reserved
 * Unauthorized copying of this file, via any medium is strictly prohibited
 * Proprietary and confidential
 * Written by Putu Aditya <aditya@portalnesia.com>
 */

import '../../company_feature.dart';
import '../endpoint.dart';
import '../parsers.dart';

/// `finnesia-monorepo/packages/shared/src/api/all-endpoints/features.ts`
abstract final class FeaturesApi {
  // Null when the company holds no add-on records: a Go nil slice marshals to `null`,
  // which still has to read as "none listed", like `shiftsCashMovements`.
  static final company = ReadEndpoint<List<CompanyFeature>>(
    '/api/v1/company-features',
    (data) => data == null
        ? <CompanyFeature>[]
        : parseList(CompanyFeature.fromJson)(data),
  );
}
