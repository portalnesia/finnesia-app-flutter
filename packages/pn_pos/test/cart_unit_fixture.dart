/*
 * Copyright (c) Portalnesia - All Rights Reserved
 * Unauthorized copying of this file, via any medium is strictly prohibited
 * Proprietary and confidential
 * Written by Putu Aditya <aditya@portalnesia.com>
 */

import 'dart:convert';
import 'dart:io';

import 'package:pn_pos/src/pos_addon.dart';
import 'package:pn_pos/src/pos_bundle_serial.dart';
import 'package:pn_pos/src/pos_cart.dart';
import 'package:pn_pos/src/pos_merge.dart';
import 'package:pn_pos/src/pos_promotion.dart';
import 'package:pn_pos/src/pos_serial.dart';
import 'package:pn_pos/src/pos_split.dart';
import 'package:pn_pos/src/price_resolver.dart';
import 'package:pn_types/src/product.dart';

typedef Json = Map<String, Object?>;

/// The shared `cart_units.json`, copied byte for byte (LF) from
/// `finnesia-monorepo/packages/shared/fixtures/`.
///
/// Read relative to the package root, which is where `dart test` runs.
Json readUnitFixture() =>
    jsonDecode(File('test/fixtures/cart_units.json').readAsStringSync())
        as Json;

List<Json> _objects(Object? raw) =>
    [for (final v in (raw as List?) ?? const []) v as Json];

/// The products codes are looked up in; the fixture leaves their names out.
List<Product> unitCatalog(Json fixture) => [
      for (final p in _objects(fixture['catalog']))
        Product.fromJson({'name': p['id'], ...p}),
    ];

Product unitProduct(Json fixture, Object? key) =>
    Product.fromJson((fixture['products']! as Json)[key]! as Json);

CartUnit? _unitOf(Object? raw) => raw == null
    ? null
    : CartUnit(
        unitId: (raw as List)[0] as String,
        factor: raw[1] as num,
      );

CartSerial _serialOf(Object? raw) => CartSerial(
      number: (raw! as List)[0] as String,
      quantity: (raw as List)[1] as num,
    );

List<CartSerial> _serialsOf(Object? raw) =>
    [for (final s in raw! as List) _serialOf(s)];

List<CartMenuChoice> _choicesOf(Object? raw) => [
      for (final name in raw! as List)
        CartMenuChoice(
          groupId: 'g',
          group: 'Suhu',
          optionId: name as String,
          name: name,
          quantity: 1,
        ),
    ];

/// The fixture's rows as cart lines; a key a row leaves out is null.
List<CartLine> unitCart(Json fixture, Object? rows) => [
      for (final r in _objects(rows))
        CartLine(
          id: r['id']! as String,
          product: unitProduct(fixture, r['product']),
          qty: r['qty']! as num,
          unitId: r['unit_id'] as String?,
          unitFactor: r['unit_factor'] as num?,
          serials: r['serials'] == null ? null : _serialsOf(r['serials']),
          menuChoices: r['choices'] == null ? null : _choicesOf(r['choices']),
          charge: r['charge'] == null
              ? null
              : CartCharge(id: r['charge']! as String, itemId: 'item'),
          unitPrice: r['unit_price'] as num?,
          // The fixture writes a source of the web's own ("CATEGORY"); any one stands for "priced".
          priceSource:
              r['price_source'] == null ? null : PriceSource.adjustment,
          discountPercent: r['discount_percent'] as num?,
        ),
    ];

// Names the lines the action created new1, new2, ... as the fixture does.
List<CartLine> _named(List<CartLine> lines, List<CartLine> before) {
  final known = {for (final l in before) l.id};
  var n = 0;
  return [
    for (final l in lines)
      known.contains(l.id) ? l : l.copyWith(id: 'new${++n}'),
  ];
}

/// What one case's action comes to, in the shape [expectedUnitResult] gives its expectation.
Object runUnitCase(Json fixture, Json c) {
  final lines = unitCart(fixture, c['lines']);
  final action = c['action']! as Json;
  final line = action['line'] as String? ?? '';
  Object cart(List<CartLine> next) => {'lines': _named(next, lines)};
  Object serial(AddSerialResult result) => switch (result) {
        AddSerialOk(lines: final next) => cart(next),
        AddSerialFailed(:final code) => {'refused': code.wire},
      };
  Product product() => unitProduct(fixture, action['product']);

  switch (action['type']) {
    case 'add':
      return cart(addToCart(lines, product(), _unitOf(action['unit'])));
    case 'add_menu':
      return cart(
        addMenuToCart(
          lines,
          product(),
          (addons: const [], choices: _choicesOf(action['choices'])),
          action['qty']! as num,
          unit: _unitOf(action['unit']),
        ),
      );
    case 'set_unit':
      return cart(setLineUnit(lines, line, _unitOf(action['unit'])!));
    case 'set_qty':
      return cart(setLineQty(lines, line, action['qty']! as num));
    case 'set_serials':
      return cart(setLineSerials(lines, line, _serialsOf(action['serials'])));
    case 'add_serial':
      return serial(addSerialToLine(lines, line, _serialOf(action['serial'])));
    case 'scan_serial':
      return serial(
        addSerialToCart(lines, product(), _serialOf(action['serial'])),
      );
    case 'remove_serial':
      return cart(
        removeSerialFromLine(lines, line, action['number']! as String),
      );
    case 'merge':
      return cart(mergeLines(lines, unitCart(fixture, action['incoming'])));
    case 'split':
      final numbers = (action['numbers'] as Json?) ?? const {};
      final result = splitLines(
        lines,
        (action['qty']! as Json).cast<String, num>(),
        {
          for (final e in numbers.entries)
            e.key: SerialPick(numbers: (e.value! as List).cast<String>()),
        },
      );
      return {'picked': result.picked, 'remaining': result.remaining};
    case 'gate':
      final gate = serialPayGate(serialView(lines), required: true);
      List<Object> rows(List<SerialGateLine> list) => [
            for (final l in list) [l.lineId, l.filled, l.quantity],
          ];
      return {'missing': rows(gate.missing), 'exceeds': rows(gate.exceeds)};
    case 'payload':
      // As text: the order of the keys and the spelling of the numbers are part of it.
      return {
        'payload': [
          for (final l in lines)
            jsonEncode(posCheckoutItem(l, taxEnabled: false)),
        ],
      };
    case 'stale':
      return {
        'stale': [
          for (final l in lines)
            switch (staleLineUnit(l)) {
              null => null,
              StaleContent(:final factor) => {
                  'kind': 'content',
                  'factor': factor,
                },
              StaleRemoved() => {'kind': 'removed'},
            },
        ],
      };
    case 'refresh':
      return cart(refreshLineUnits(lines, [product()]));
    case final type:
      throw StateError('unknown action $type');
  }
}

Object expectedUnitResult(Json fixture, Json c) {
  final expected = c['expect']! as Json;
  return {
    for (final MapEntry(:key, :value) in expected.entries)
      key: switch (key) {
        'lines' || 'picked' || 'remaining' => unitCart(fixture, value),
        'payload' => [for (final p in value! as List) jsonEncode(p)],
        _ => value,
      },
  };
}
