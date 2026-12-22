/*
 * Copyright (c) Portalnesia - All Rights Reserved
 * Unauthorized copying of this file, via any medium is strictly prohibited
 * Proprietary and confidential
 * Written by Putu Aditya <aditya@portalnesia.com>
 */

import 'dart:convert';

import 'package:pn_types/src/forms.dart';
import 'package:test/test.dart';

Map<String, dynamic> obj(String json) =>
    jsonDecode(json) as Map<String, dynamic>;

void main() {
  group('FormCatalogItem', () {
    // `ReferenceCatalogItem` in `apps/api/internal/model/forms.go`: what the till shows and
    // stores is the id, code and name.
    test('reads the id, code and name, ignoring the rest', () {
      final item = FormCatalogItem.fromJson(
        obj(
          '{"id":"i1","catalog_id":"c1","code":"A01","name":"Paracetamol",'
          '"parent_id":null,"is_active":true}',
        ),
      );
      expect((item.id, item.code, item.name), ('i1', 'A01', 'Paracetamol'));
      expect(item.toJson(), {'id': 'i1', 'code': 'A01', 'name': 'Paracetamol'});
    });
  });

  group('FormFieldDef', () {
    // `FormFieldDef` in `apps/api/internal/model/forms.go`: a Go nil slice marshals to null.
    test('reads what Go writes, null lists as empty', () {
      final f = FormFieldDef.fromJson(
        obj(
          '{"key":"kg","label":"Berat","type":"number","required":false,"help":"",'
          '"width":"half","options":null,"config":{"min":0,"max":300.5,'
          '"decimals":1,"unit":"kg","allow_other":false,"catalog_id":"",'
          '"multiple":false,"columns":null}}',
        ),
      );
      expect(f.type, FormFieldType.number);
      expect(f.options, isEmpty);
      expect(f.config.max, 300.5);
      expect(f.config.decimals, 1);
      expect(f.config.unit, 'kg');
      expect(f.config.columns, isEmpty);
    });

    test('reads a table with its columns', () {
      final f = FormFieldDef.fromJson(
        obj(
          '{"key":"obat","label":"Obat","type":"table","required":true,'
          '"config":{"columns":[{"key":"nama","label":"Nama","type":"text",'
          '"required":true}]}}',
        ),
      );
      expect(f.config.columns.single.key, 'nama');
      expect(f.config.columns.single.required, isTrue);
    });

    test('a type this build does not know reads as null', () {
      final f = FormFieldDef.fromJson(
        obj('{"key":"x","label":"X","type":"signature","required":true}'),
      );
      expect(f.type, isNull);
      expect(f.required, isTrue);
    });
  });
}
