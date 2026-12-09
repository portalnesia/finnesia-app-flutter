/*
 * Copyright (c) Portalnesia - All Rights Reserved
 * Unauthorized copying of this file, via any medium is strictly prohibited
 * Proprietary and confidential
 * Written by Putu Aditya <aditya@portalnesia.com>
 */

import 'dart:convert';
import 'dart:io';

/// The shared `discount-cases.json`, copied byte for byte from
/// `finnesia-monorepo/packages/shared/fixtures/` (`plan/promo-diskon/README.md`).
///
/// Read relative to the package root, which is where `dart test` runs.
Map<String, Object?> readDiscountFixture() =>
    jsonDecode(File('test/fixtures/discount-cases.json').readAsStringSync())
        as Map<String, Object?>;

/// Money compares with the tolerance the fixture states.
const discountTolerance = 1e-6;
