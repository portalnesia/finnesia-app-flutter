/*
 * Copyright (c) Portalnesia - All Rights Reserved
 * Unauthorized copying of this file, via any medium is strictly prohibited
 * Proprietary and confidential
 * Written by Putu Aditya <aditya@portalnesia.com>
 */

import 'dart:convert';
import 'dart:io';

import 'package:pn_pos/src/pos_bundle_serial.dart';
import 'package:pn_pos/src/pos_cart.dart';
import 'package:pn_pos/src/pos_serial.dart';
import 'package:pn_types/src/pos_serial.dart';
import 'package:pn_types/src/product.dart';

/// The shared `serial-cases.json`, copied byte for byte (LF) from
/// `finnesia-monorepo/packages/shared/fixtures/` (`plan/nomor-seri/README.md`).
///
/// Read relative to the package root, which is where `dart test` runs.
Map<String, Object?> readSerialFixture() =>
    jsonDecode(File('test/fixtures/serial-cases.json').readAsStringSync())
        as Map<String, Object?>;

/// The cases of one section of the fixture.
List<Map<String, Object?>> serialCases(
  Map<String, Object?> fixture,
  String section,
) =>
    [for (final c in fixture[section]! as List) c as Map<String, Object?>];

/// A fixture product, with the unit and price the TypeScript runner gives every product.
Product serialFixtureProduct(Map<String, Object?> fixture, String key) {
  final p = (fixture['products']! as Map)[key] as Map<String, Object?>?;
  if (p == null) throw StateError('fixture product $key is missing');
  final tracking = p['serial_tracking'] as String?;
  final type = p['type'] as String?;
  return Product(
    id: p['id']! as String,
    name: p['name']! as String,
    unitId: 'u1',
    sellPrice: 1000,
    type: type == null ? null : ProductType.tryParse(type),
    serialTracking: tracking == null ? null : SerialTracking.tryParse(tracking),
    serialUseExpiry: p['serial_use_expiry'] as bool? ?? false,
  );
}

List<CartSerial> serialsOf(Object? raw) => [
      for (final s in (raw as List?) ?? const [])
        CartSerial.fromJson(s as Map<String, Object?>),
    ];

/// A fixture line as the cart keeps it.
CartLine serialFixtureLine(
  Map<String, Object?> fixture,
  Map<String, Object?> l,
) {
  final components = l['bundle_components'] as List?;
  final componentSerials = l['component_serials'] as Map?;
  return CartLine(
    id: l['id']! as String,
    product: serialFixtureProduct(fixture, l['product']! as String),
    qty: l['qty']! as num,
    serials: serialsOf(l['serials']),
    note: l['note'] as String?,
    bundleComponents: components == null
        ? null
        : [
            for (final c in components)
              BundleSerialComponent.fromJson(c as Map<String, Object?>),
          ],
    componentSerials: componentSerials == null
        ? null
        : {
            for (final e in componentSerials.entries)
              e.key as String: serialsOf(e.value),
          },
  );
}
