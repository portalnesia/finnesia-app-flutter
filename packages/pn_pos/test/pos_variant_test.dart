/*
 * Copyright (c) Portalnesia - All Rights Reserved
 * Unauthorized copying of this file, via any medium is strictly prohibited
 * Proprietary and confidential
 * Written by Putu Aditya <aditya@portalnesia.com>
 */

import 'dart:convert';
import 'dart:io';

import 'package:pn_pos/src/pos_variant.dart';
import 'package:pn_types/src/addon.dart';
import 'package:pn_types/src/file_ref.dart';
import 'package:pn_types/src/product.dart';
import 'package:test/test.dart';

import 'menu_addon_fixture.dart' show Json, jsonList, onlyKeys;

// Port of `packages/shared/src/pos/pos-variant.test.ts`: the shared cases of
// menu-variant-cases.json, then what holds for any set of combinations a shop may sell. The file is
// copied byte for byte from `finnesia-monorepo/packages/shared/fixtures/`.

/// Every section with the keys its cases may have: a section or a field added in the monorepo must
/// be read here, not skipped.
const _sections = <String, Set<String>>{
  'rows_read': {'name', 'row', 'variants', 'card', 'sellable'},
  'card': {'name', 'row', 'prices', 'stock', 'expected'},
  'picks': {'name', 'group', 'variants', 'initial', 'steps'},
  'values': {'name', 'group', 'variants', 'picks', 'expected'},
};

Json _readFixture() {
  final fixture = jsonDecode(
    File('test/fixtures/menu-variant-cases.json').readAsStringSync(),
  ) as Json;
  onlyKeys(
    fixture,
    {
      'comment',
      'products',
      'groups',
      'rows',
      'sellable_rows',
      ..._sections.keys,
    },
    'menu-variant-cases.json',
  );
  for (final MapEntry(key: section, value: keys) in _sections.entries) {
    for (final c in jsonList(fixture[section])) {
      onlyKeys(c, keys, '$section: ${c['name']}');
    }
  }
  return fixture;
}

final Json _fixture = _readFixture();

Json _entry(String section, String key) =>
    (_fixture[section]! as Json)[key]! as Json;

List<String> _strings(Object? raw) => (raw! as List<Object?>).cast<String>();

FileRef? _picture(Object? url) => url == null
    ? null
    : FileRef(id: url as String, status: 'attached', url: url);

Product _product(String key) {
  final p = _entry('products', key);
  onlyKeys(
    p,
    {'name', 'price', 'values', 'type', 'active', 'image'},
    'product $key',
  );
  final values = p['values'];
  final type = p['type'] ?? 'INVENTORY';
  return Product(
    id: key,
    name: p['name']! as String,
    unitId: 'u',
    type: ProductType.values.firstWhere((t) => t.wire == type),
    sellPrice: p['price']! as num,
    isActive: p['active'] as bool? ?? true,
    variantValues: values == null ? null : _strings(values),
    image: _picture(p['image']),
  );
}

List<VariantOption> _options(String group) => [
      for (final o in jsonList(_entry('groups', group)['options']))
        VariantOption.fromJson(o),
    ];

Product _row(String key) {
  final r = _entry('rows', key);
  onlyKeys(r, {'product', 'group', 'variants'}, 'row $key');
  final group = r['group'] as String?;
  final variants = r['variants'];
  return _product(r['product']! as String).copyWith(
    variantGroup: group == null
        ? null
        : VariantGroupRef(
            id: group,
            name: _entry('groups', group)['name']! as String,
            image: _picture(_entry('groups', group)['image']),
            options: _options(group),
          ),
    variants:
        variants == null ? null : _strings(variants).map(_product).toList(),
  );
}

List<String> _ids(List<Product> products) => [for (final p in products) p.id];

num _sellPrice(Product p) => p.sellPrice!;

void main() {
  group('menu-variant-cases: rows of the product list', () {
    for (final c in jsonList(_fixture['rows_read'])) {
      test(c['name'], () {
        final row = _row(c['row']! as String);
        expect(_ids(variantsOf(row)), c['variants']);
        expect(isVariantCard(row), c['card']);
        expect(_ids(sellableRows([row])), c['sellable']);
      });
    }

    test('flattens a whole page in its order', () {
      final page = _fixture['sellable_rows']! as Json;
      expect(
        _ids(sellableRows(_strings(page['rows']).map(_row).toList())),
        page['expected'],
      );
    });
  });

  group('menu-variant-cases: the card', () {
    for (final c in jsonList(_fixture['card'])) {
      test(c['name'], () {
        final prices = c['prices'] as Json?;
        final card = variantCard(
          _row(c['row']! as String),
          (p) => prices?[p.id] as num? ?? _sellPrice(p),
          (c['stock'] as Json?)?.cast<String, num>(),
        );
        expect(
          {
            'name': card.name,
            'image': card.image?.url,
            'price': card.price,
            'price_varies': card.priceVaries,
            'quantity': card.quantity,
          },
          c['expected'],
        );
      });
    }

    test('reads an ordinary product as itself', () {
      expect(
        variantCard(_row('teh'), _sellPrice, const {'teh': 3}),
        (
          name: 'Es Teh',
          image: null,
          price: 6000,
          priceVaries: false,
          quantity: 3,
        ),
      );
    });

    // A picture still being uploaded has an address and nothing behind it yet.
    test('passes over a picture that cannot be drawn yet', () {
      final row = _row('kopi-foto');
      final pending = row.copyWith(
        variantGroup: row.variantGroup!.copyWith(
          image: const FileRef(id: 'f', status: 'pending', url: 'https://x/y'),
        ),
      );
      expect(
        variantCard(pending, _sellPrice).image?.url,
        'https://cdn.test/kopi-m.png',
      );
    });

    test('counts nothing for a product of a kind this build does not know', () {
      final odd = _product('teh').copyWith(type: null);
      expect(variantCard(odd, _sellPrice, const {'teh': 3}).quantity, isNull);
    });
  });

  group('menu-variant-cases: picking', () {
    for (final c in jsonList(_fixture['picks'])) {
      test(c['name'], () {
        final options = _options(c['group']! as String);
        final variants = _strings(c['variants']).map(_product).toList();
        Json state(VariantPicks picks) => {
              'picks': picks,
              'missing': missingKinds(options, picks),
              'variant': variantFor(variants, picks)?.id,
            };
        var picks = initialPicks(options, variants);
        expect(state(picks), c['initial']);
        for (final step in jsonList(c['steps'])) {
          final before = [...picks];
          final next = pickValue(
            options,
            variants,
            picks,
            step['kind']! as int,
            step['value']! as String,
          );
          expect(picks, before);
          expect({...step, ...state(next)}, step);
          picks = next;
        }
      });
    }
  });

  group('menu-variant-cases: the values of each kind', () {
    for (final c in jsonList(_fixture['values'])) {
      test(c['name'], () {
        final options = _options(c['group']! as String);
        final variants = _strings(c['variants']).map(_product).toList();
        final picks = (c['picks']! as List<Object?>).cast<String?>();
        expect(
          [
            for (var kind = 0; kind < options.length; kind++)
              [
                for (final value in kindValues(options, variants, kind))
                  {
                    'value': value,
                    'available': valueAvailable(variants, picks, kind, value),
                    'open': valueOpen(variants, picks, kind, value),
                    'with': _ids(variantsWith(variants, picks, kind, value)),
                  },
              ],
          ],
          c['expected'],
        );
      });
    }
  });

  group('any set of combinations', () {
    const options = [
      VariantOption(name: 'K0', values: ['a', 'b', 'c']),
      VariantOption(name: 'K1', values: ['d', 'e', 'f']),
      VariantOption(name: 'K2', values: ['g', 'h', 'i']),
    ];
    final every = [
      for (final a in options[0].values)
        for (final b in options[1].values)
          for (final c in options[2].values) [a, b, c],
    ];
    var seed = 7;
    int random(int below) {
      seed = (seed * 48271) % 2147483647;
      return seed % below;
    }

    test(
        'never gets stuck: every variant can be reached through open values, '
        'from any picks', () {
      for (var round = 0; round < 300; round++) {
        final sold = every.where((_) => random(5) == 0).toList();
        if (sold.isEmpty) continue;
        final variants = [
          for (final values in sold)
            Product(
              id: values.join(),
              name: values.join(),
              unitId: 'u',
              isActive: true,
              variantValues: values,
            ),
        ];
        var picks = initialPicks(options, variants);
        for (var step = 0; step < 12; step++) {
          final kind = random(3);
          final open = kindValues(options, variants, kind)
              .where((v) => valueOpen(variants, picks, kind, v))
              .toList();
          final value = open[random(open.length)];
          picks = pickValue(options, variants, picks, kind, value);
          // What was tapped is picked, what is picked is sold together, and complete picks are a
          // variant.
          expect(picks[kind], value);
          expect(
            variants.any(
              (v) => [
                for (var i = 0; i < 3; i++)
                  picks[i] == null || v.variantValues![i] == picks[i],
              ].every((same) => same),
            ),
            isTrue,
          );
          expect(
            variantFor(variants, picks) != null,
            missingKinds(options, picks).isEmpty,
          );
          // An earlier pick is never taken back by a later one.
          final target = variants[random(variants.length)];
          var reached = picks;
          for (final (i, v) in target.variantValues!.indexed) {
            expect(valueOpen(variants, reached, i, v), isTrue);
            reached = pickValue(options, variants, reached, i, v);
          }
          expect(variantFor(variants, reached)?.id, target.id);
        }
      }
    });
  });
}
