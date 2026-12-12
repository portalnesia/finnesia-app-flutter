/*
 * Copyright (c) Portalnesia - All Rights Reserved
 * Unauthorized copying of this file, via any medium is strictly prohibited
 * Proprietary and confidential
 * Written by Putu Aditya <aditya@portalnesia.com>
 */

import 'dart:convert';
import 'dart:io';

/// The shared `pos-bill-discount-cases.json`, copied byte for byte (LF, sha1
/// `2f0a766b6d149863a3f2f53384a41dc27fd33898`) from `finnesia-monorepo/packages/shared/fixtures/`
/// (`plan/promo-diskon/README.md`).
///
/// Read relative to the package root, which is where `dart test` runs.
Map<String, Object?> readBillDiscountFixture() => jsonDecode(
      File('test/fixtures/pos-bill-discount-cases.json').readAsStringSync(),
    ) as Map<String, Object?>;

/// The cases of the fixture.
List<Map<String, Object?>> billDiscountCases(Map<String, Object?> fixture) =>
    [for (final c in fixture['cases']! as List) c as Map<String, Object?>];
