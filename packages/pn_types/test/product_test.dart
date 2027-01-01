/*
 * Copyright (c) Portalnesia - All Rights Reserved
 * Unauthorized copying of this file, via any medium is strictly prohibited
 * Proprietary and confidential
 * Written by Putu Aditya <aditya@portalnesia.com>
 */

import 'dart:convert';

import 'package:pn_types/src/category.dart';
import 'package:pn_types/src/pos_serial.dart';
import 'package:pn_types/src/product.dart';
import 'package:test/test.dart';

// Inputs are wire JSON run through `jsonDecode`, never built from the enums — see the
// note in `pos_test.dart`.
Product parse(String json) =>
    Product.fromJson(jsonDecode(json) as Map<String, dynamic>);

void main() {
  group('Product.fromJson', () {
    test('reads the snake_case wire fields', () {
      final p = parse('''
        {"id":"p1","name":"Kopi","sku":"K-1","barcode":"899","unit_id":"u1",
         "sell_price":15000,"type":"INVENTORY"}''');

      expect(p.id, 'p1');
      expect(p.name, 'Kopi');
      expect(p.sku, 'K-1');
      expect(p.barcode, '899');
      expect(p.unitId, 'u1');
      expect(p.sellPrice, 15000);
      expect(p.type, ProductType.inventory);
    });

    test('reads the wire value of every ProductType', () {
      for (final t in ProductType.values) {
        final p = parse(
          '{"id":"p","name":"n","unit_id":"u","type":"${t.wire}"}',
        );
        expect(p.type, t);
      }
      expect(
        parse(
          '{"id":"p","name":"n","unit_id":"u","type":"NON_INVENTORY"}',
        ).type,
        ProductType.nonInventory,
      );
    });

    test('accepts int and double sell_price', () {
      expect(
        parse('{"id":"p","name":"n","unit_id":"u","sell_price":10}').sellPrice,
        10,
      );
      expect(
        parse(
          '{"id":"p","name":"n","unit_id":"u","sell_price":10.5}',
        ).sellPrice,
        10.5,
      );
    });

    // The list endpoint still returns deactivated products, and the till must not sell them
    // (`product-grid.tsx`). Absent means active: older rows predate the field.
    test('says whether a product is active, and assumes so when not told', () {
      expect(
        parse('{"id":"p","name":"n","unit_id":"u","is_active":false}').isActive,
        isFalse,
      );
      expect(
        parse('{"id":"p","name":"n","unit_id":"u","is_active":true}').isActive,
        isTrue,
      );
      expect(parse('{"id":"p","name":"n","unit_id":"u"}').isActive, isNull);
    });

    test('ignores wire fields this build does not model', () {
      // The API sends the whole 40+ field catalogue record.
      final p = parse(
        '''
        {"id":"p","name":"n","unit_id":"u","accurate_account":"x","bundle_items":[1,2]}''',
      );
      expect(p.id, 'p');
    });

    test('leaves optional fields null when absent', () {
      final p = parse('{"id":"p","name":"n","unit_id":"u"}');
      expect(p.sku, isNull);
      expect(p.barcode, isNull);
      expect(p.sellPrice, isNull);
      expect(p.type, isNull);
      expect(p.category, isNull);
    });

    test('reads an unknown product type as null instead of throwing', () {
      // A catalogue from a newer API must not crash the till (`ProductType.tryParse`).
      expect(
        parse('{"id":"p","name":"n","unit_id":"u","type":"SUBSCRIPTION"}').type,
        isNull,
      );
    });

    test('reads a nested category with its one-level parent', () {
      final p = parse('''
        {"id":"p","name":"n","unit_id":"u",
         "category":{"id":"c2","name":"Es","parent_id":"c1",
                     "parent":{"id":"c1","name":"Minuman"}}}''');

      expect(p.category?.id, 'c2');
      expect(p.category?.parentId, 'c1');
      expect(p.category?.parent, const Category(id: 'c1', name: 'Minuman'));
    });

    test('rejects a payload without the required id', () {
      expect(
        () => parse('{"name":"n","unit_id":"u"}'),
        throwsA(isA<TypeError>()),
      );
    });

    // The catalogue ships the photo as a file reference, so the tile can ask whether it is
    // attached before it renders anything.
    test('reads the product image as a file reference', () {
      final p = parse(
        '{"id":"p","name":"n","unit_id":"u","image":{"id":"file_9",'
        '"name":"kopi.png","size_bytes":99,"content_type":"image/png",'
        '"status":"attached","url":"https://cdn.example/kopi.png",'
        '"created_at":"2026-01-01T00:00:00Z"}}',
      );

      expect(p.image?.id, 'file_9');
      expect(p.image?.url, 'https://cdn.example/kopi.png');
      expect(p.image?.renderableUrl, 'https://cdn.example/kopi.png');
    });

    test('reads a pending image as nothing to render', () {
      final p = parse(
        '{"id":"p","name":"n","unit_id":"u","image":{"id":"f","status":"pending",'
        '"url":"https://cdn.example/kopi.png"}}',
      );

      expect(p.image, isNotNull);
      expect(p.image?.renderableUrl, isNull);
    });

    test('leaves the image null when the catalogue row has none', () {
      final p = parse('{"id":"p","name":"n","unit_id":"u"}');

      expect(p.image, isNull);
    });

    test('rejects a payload without unit_id', () {
      // unit_id, not unitId: the camelCase spelling must not be accepted.
      expect(
        () => parse('{"id":"p","name":"n","unitId":"u"}'),
        throwsA(isA<TypeError>()),
      );
    });

    test('reads tax_id and the linked tax rate', () {
      final p = parse('''
        {"id":"p1","name":"Kopi","unit_id":"u1","sell_price":10000,
         "tax_id":"tax_1","tax":{"id":"tax_1","name":"PPN","rate":11}}''');

      final wire = jsonEncode(p);
      expect(wire, contains('"tax_id":"tax_1"'));
      expect(wire, contains('"rate":11'));
    });
    test('reads what promotions and customer prices key on', () {
      final p = parse(
        '''
        {"id":"p1","name":"Kopi","unit_id":"u1","sell_price":10000,
         "category_id":"cat1","merek_id":"m1","wholesale_enabled":true,
         "default_discount_formula":"5+2","unit":{"id":"u1","conversion_ratio":12}}''',
      );

      expect(p.categoryId, 'cat1');
      expect(p.merekId, 'm1');
      expect(p.wholesaleEnabled, isTrue);
      expect(p.defaultDiscountFormula, '5+2');
      expect(p.unit?.conversionRatio, 12);
      // A held basket and the offline queue store the product as JSON; the fields come back.
      expect(
        Product.fromJson(jsonDecode(jsonEncode(p)) as Map<String, dynamic>),
        p,
      );
    });

    group('bundle recipe', () {
      test('reads bundle_components as GET /products/:id sends them', () {
        final p = parse('''
          {"id":"b1","name":"Paket HP","unit_id":"u","type":"BUNDLE",
           "bundle_components":[
            {"product_id":"p1","type":"INVENTORY","quantity":1,
             "product":{"id":"p1","name":"HP Samsung A15","unit_id":"u","serial_tracking":"UNIQUE"},
             "unit":{"id":"u","symbol":"PCS"},"last_purchase_cost":1000,"current_cost":900,"total":900},
            {"product_id":"p2","type":"NON_INVENTORY","quantity":2.5,
             "product":{"id":"p2","name":"Jasa","unit_id":"u"}},
            {"product_id":"p3","type":"INVENTORY"}]}''');

        final rows = p.bundleComponents!;
        expect(rows, hasLength(3));
        expect(rows[0].productId, 'p1');
        expect(rows[0].type, ProductType.inventory);
        expect(rows[0].quantity, 1);
        expect(rows[0].product?.id, 'p1');
        expect(rows[0].product?.name, 'HP Samsung A15');
        expect(rows[0].product?.serialTracking, SerialTracking.unique);
        expect(rows[1].type, ProductType.nonInventory);
        expect(rows[1].quantity, 2.5);
        expect(rows[1].product?.serialTracking, isNull);
        expect(rows[2].quantity, isNull);
        expect(rows[2].product, isNull);
      });

      test('a product without the key, or with null, has no recipe', () {
        expect(
          parse('{"id":"p","name":"n","unit_id":"u"}').bundleComponents,
          isNull,
        );
        expect(
          parse(
            '{"id":"p","name":"n","unit_id":"u","bundle_components":null}',
          ).bundleComponents,
          isNull,
        );
      });

      test('an unknown row type or tracking reads as null', () {
        final p = parse(
          '{"id":"b","name":"n","unit_id":"u","bundle_components":['
          '{"product_id":"p","type":"GADGET","quantity":1,'
          '"product":{"id":"p","name":"x","serial_tracking":"LOT"}}]}',
        );

        expect(p.bundleComponents!.single.type, isNull);
        expect(p.bundleComponents!.single.product?.serialTracking, isNull);
      });

      test('survives the encode a held basket does', () {
        final p = parse(
          '{"id":"b","name":"n","unit_id":"u","bundle_components":['
          '{"product_id":"p","type":"INVENTORY","quantity":2,'
          '"product":{"id":"p","name":"x","serial_tracking":"BATCH"}}]}',
        );

        expect(
          Product.fromJson(jsonDecode(jsonEncode(p)) as Map<String, dynamic>),
          p,
        );
      });
    });

    group('serial tracking', () {
      test('reads the tracking and the expiry flag of a numbered product', () {
        final unique = parse(
          '{"id":"p","name":"n","unit_id":"u","serial_tracking":"UNIQUE"}',
        );
        final batch = parse(
          '{"id":"p","name":"n","unit_id":"u","serial_tracking":"BATCH",'
          '"serial_use_expiry":true}',
        );

        expect(unique.serialTracking, SerialTracking.unique);
        expect(unique.serialUseExpiry, isFalse);
        expect(batch.serialTracking, SerialTracking.batch);
        expect(batch.serialUseExpiry, isTrue);
      });

      test('a product without them is not numbered', () {
        final p = parse('{"id":"p","name":"n","unit_id":"u"}');
        final nulled = parse(
          '{"id":"p","name":"n","unit_id":"u","serial_tracking":null}',
        );

        expect(p.serialTracking, isNull);
        expect(p.serialUseExpiry, isFalse);
        expect(nulled.serialTracking, isNull);
      });

      test(
        'a tracking this build does not know reads as null, not a failure',
        () {
          final p = parse(
            '{"id":"p","name":"n","unit_id":"u","serial_tracking":"LOT"}',
          );

          expect(p.serialTracking, isNull);
        },
      );

      test('survives the full encode and decode a held basket does', () {
        final p = parse(
          '{"id":"p","name":"n","unit_id":"u","serial_tracking":"BATCH",'
          '"serial_use_expiry":true}',
        );

        final json = jsonDecode(jsonEncode(p)) as Map<String, dynamic>;
        expect(json['serial_tracking'], 'BATCH');
        expect(Product.fromJson(json), p);
      });
    });

    group('variants', () {
      const row = """
        {"id":"p_s","name":"Kopi Small","unit_id":"u","variant_group_id":"vg",
         "variant_values":["Small","Hot"],"variant_sort":1,
         "variant_group":{"id":"vg","name":"Kopi","image":null,
           "options":[{"name":"Ukuran","values":["Small","Large"]},
                      {"name":"Suhu","values":["Hot","Ice"]}]},
         "variants":[
           {"id":"p_s","name":"Kopi Small","unit_id":"u","sell_price":18000,
            "variant_group_id":"vg","variant_values":["Small","Hot"]},
           {"id":"p_l","name":"Kopi Large","unit_id":"u","sell_price":25000,
            "variant_group_id":"vg","variant_values":["Large","Ice"]}]}""";

      test('reads a row that stands for its group', () {
        final p = parse(row);

        expect(p.variantGroupId, 'vg');
        expect(p.variantValues, ['Small', 'Hot']);
        expect(p.variantGroup!.name, 'Kopi');
        expect(p.variantGroup!.image, isNull);
        expect(p.variantGroup!.options.map((o) => o.name), ['Ukuran', 'Suhu']);
        expect(p.variantGroup!.options.last.values, ['Hot', 'Ice']);
        expect(p.variants!.map((v) => v.id), ['p_s', 'p_l']);
        expect(p.variants!.last.sellPrice, 25000);
        expect(p.variants!.last.variants, isNull);
      });

      test('goes through the offline copy as text unchanged', () {
        final p = parse(row);

        expect(
          Product.fromJson(jsonDecode(jsonEncode(p)) as Map<String, dynamic>),
          p,
        );
      });

      // Held baskets, the queue and the copy of a shop without variants must read the same in an
      // older build and byte for byte in this one.
      test('writes no key of them for an ordinary product', () {
        const none = '{"id":"p","name":"n","unit_id":"u"}';
        const nulled =
            '{"id":"p","name":"n","unit_id":"u","variant_group":null,'
            '"variants":null,"variant_group_id":null,"variant_values":null}';

        expect(parse(nulled), parse(none));
        expect(
          parse(nulled).toJson().keys.where((k) => k.startsWith('variant')),
          isEmpty,
        );
      });
    });

    group('other units and barcodes', () {
      const row = '''
        {"id":"p","name":"Mie Goreng","unit_id":"bks","sell_price":3000,
         "is_sellable":true,"variant_sort":2,
         "unit":{"id":"bks","company_id":"c","name":"Bungkus","symbol":"bks"},
         "units":[
           {"id":"pu1","company_id":"c","product_id":"p","unit_id":"dus","quantity":40,
            "sell_price":110000,"sort":1,"unit":{"id":"dus","name":"Dus","symbol":"dus"}},
           {"id":"pu2","unit_id":"rtg","quantity":10,"sell_price":null,"sort":0}],
         "barcodes":[
           {"id":"b1","product_id":"p","unit_id":"bks","barcode":"899","sort":0},
           {"id":"b2","product_id":"p","unit_id":"dus","barcode":"DUS-1","sort":1}]}''';

      test('reads them as the product list sends them', () {
        final p = parse(row);

        expect(p.unit?.name, 'Bungkus');
        expect(p.unit?.symbol, 'bks');
        expect(p.unit?.conversionRatio, 1);
        expect(p.units!.map((u) => u.unitId), ['dus', 'rtg']);
        expect(p.units!.first.quantity, 40);
        expect(p.units!.first.sellPrice, 110000);
        expect(p.units!.first.sort, 1);
        expect(p.units!.first.unit?.name, 'Dus');
        expect(p.units!.last.sellPrice, isNull);
        expect(p.units!.last.unit, isNull);
        expect(p.barcodes, const [
          ProductBarcode(unitId: 'bks', barcode: '899'),
          ProductBarcode(unitId: 'dus', barcode: 'DUS-1'),
        ]);
        expect(p.isSellable, isTrue);
        expect(p.variantSort, 2);
      });

      test('go through a held basket or the offline copy unchanged', () {
        final p = parse(row);

        expect(
          Product.fromJson(jsonDecode(jsonEncode(p)) as Map<String, dynamic>),
          p,
        );
      });

      // Baskets and copies written before units must read back as they were, and a product
      // without them must be written with the keys it always had.
      test('a product without them reads as none and writes no key', () {
        final p = parse(
          '{"id":"p","name":"n","unit_id":"u","unit":{"id":"u","conversion_ratio":12}}',
        );

        expect(p.units, isNull);
        expect(p.barcodes, isNull);
        expect(p.isSellable, isNull);
        expect(p.variantSort, isNull);
        final json = jsonDecode(jsonEncode(p)) as Map<String, dynamic>;
        for (final key in ['units', 'barcodes', 'is_sellable']) {
          expect(json.containsKey(key), isFalse, reason: key);
        }
        expect(json['unit'], {'id': 'u', 'conversion_ratio': 12});
        expect(
          parse(
            '{"id":"p","name":"n","unit_id":"u","units":null,"barcodes":null}',
          ),
          parse('{"id":"p","name":"n","unit_id":"u"}'),
        );
      });
    });

    group('ProductCodeMatch', () {
      ProductCodeMatch match(String json) =>
          ProductCodeMatch.fromJson(jsonDecode(json) as Map<String, dynamic>);

      test('reads the product and the unit a barcode stands for', () {
        final m = match(
          '{"product":{"id":"p","name":"Mie","unit_id":"bks","is_active":false},'
          '"unit_id":"dus","unit_factor":40,"barcode":"DUS-1"}',
        );

        expect(m.product.id, 'p');
        expect(m.product.isActive, isFalse);
        expect(m.unitId, 'dus');
        expect(m.unitFactor, 40);
        expect(m.barcode, 'DUS-1');
      });

      test('has no barcode when the code is a SKU', () {
        final m = match(
          '{"product":{"id":"p","name":"Mie","unit_id":"bks"},'
          '"unit_id":"bks","unit_factor":1,"barcode":null}',
        );

        expect(m.barcode, isNull);
      });
    });

    test('reads a product without those fields as no pricing data', () {
      final p = parse('{"id":"p1","name":"Kopi","unit_id":"u1"}');
      expect(p.categoryId, isNull);
      expect(p.merekId, isNull);
      expect(p.wholesaleEnabled, isFalse);
      expect(p.defaultDiscountFormula, isNull);
      expect(p.unit, isNull);
    });
  });
}
