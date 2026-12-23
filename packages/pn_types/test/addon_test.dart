/*
 * Copyright (c) Portalnesia - All Rights Reserved
 * Unauthorized copying of this file, via any medium is strictly prohibited
 * Proprietary and confidential
 * Written by Putu Aditya <aditya@portalnesia.com>
 */

import 'dart:convert';

import 'package:pn_types/src/addon.dart';
import 'package:test/test.dart';

// The wire shapes are `packages/types/src/addon.ts` and `apps/api/internal/dto/pos_menu_options.go`,
// run through `jsonDecode` the way the transport hands them over.
Map<String, dynamic> obj(String json) =>
    jsonDecode(json) as Map<String, dynamic>;

AddonTicketMode modeOf(String wire) => AddonGroup.fromJson(
  obj('{"id":"g","name":"G","ticket_mode":$wire}'),
).ticketMode;

void main() {
  group('AddonTicketMode', () {
    test('reads and writes the wire strings', () {
      expect(modeOf('"MENU"'), AddonTicketMode.menu);
      expect(modeOf('"OWN_CATEGORY"'), AddonTicketMode.ownCategory);
      expect(AddonTicketMode.ownCategory.wire, 'OWN_CATEGORY');
      expect(
        const AddonGroup(
          id: 'g',
          name: 'G',
          ticketMode: AddonTicketMode.ownCategory,
        ).toJson()['ticket_mode'],
        'OWN_CATEGORY',
      );
    });

    test('reads a mode this build does not know, empty or null as MENU', () {
      expect(modeOf('"BAR"'), AddonTicketMode.menu);
      expect(modeOf('""'), AddonTicketMode.menu);
      expect(modeOf('null'), AddonTicketMode.menu);
    });
  });

  group('MenuChoice', () {
    test('writes group, name and quantity in that order', () {
      const choice = MenuChoice(group: 'Es', name: 'Es batu', quantity: 2);

      expect(
        jsonEncode(choice.toJson()),
        '{"group":"Es","name":"Es batu","quantity":2}',
      );
      expect(MenuChoice.fromJson(choice.toJson()), choice);
    });

    test('names its option last, and reads a choice stored without one', () {
      final choice = MenuChoice.fromJson(
        obj('{"group":"Gula","name":"Less sugar","option_id":"o-less"}'),
      );

      expect(choice.optionId, 'o-less');
      expect(
        jsonEncode(choice.toJson()),
        '{"group":"Gula","name":"Less sugar","quantity":1,"option_id":"o-less"}',
      );
      expect(
        MenuChoice.fromJson(obj('{"group":"Gula","name":"Normal"}')).optionId,
        isNull,
      );
    });

    test('reads an absent quantity as 1', () {
      expect(MenuChoice.fromJson(obj('{"name":"Sedang"}')).quantity, 1);
    });
  });

  group('POSMenuOptionsResponse', () {
    const wire = '''
{"groups":[
  {"id":"g1","company_id":"c1","name":"Tambahan","min_select":0,"max_select":null,
   "allow_quantity":true,"ticket_mode":"OWN_CATEGORY","is_active":true,"product_count":3,
   "created_at":"2026-12-22T01:00:00Z","updated_at":"2026-12-22T02:00:00Z",
   "options":[
    {"id":"o1","addon_group_id":"g1","product_id":"p1","name":null,"price":0,"sort_order":1,
     "is_active":true,"product":null},
    {"id":"o2","addon_group_id":"g1","product_id":null,"name":"Tidak pedas","price":null,
     "sort_order":2,"is_active":false,"product":null}]}],
 "products":[{"id":"p1","name":"Telur","unit_id":"u1","sell_price":10000}],
 "product_groups":{"m1":["g1","g2"]},
 "a_field_of_a_newer_server":1}''';

    test('reads a full answer as the server sends it', () {
      final r = POSMenuOptionsResponse.fromJson(obj(wire));

      final group = r.groups.single;
      expect(
        [group.id, group.companyId, group.name, group.minSelect],
        ['g1', 'c1', 'Tambahan', 0],
      );
      expect(group.maxSelect, isNull);
      expect(group.allowQuantity, isTrue);
      expect(group.ticketMode, AddonTicketMode.ownCategory);
      expect(group.isActive, isTrue);
      expect(group.productCount, 3);
      expect(group.createdAt, '2026-12-22T01:00:00Z');
      expect(group.updatedAt, '2026-12-22T02:00:00Z');

      final [egg, mild] = group.options;
      expect(
        [egg.id, egg.addonGroupId, egg.productId, egg.name, egg.sortOrder],
        ['o1', 'g1', 'p1', null, 1],
      );
      // 0 is free and null follows the product's price: the two must not be mixed up.
      expect(egg.price, 0);
      expect(mild.price, isNull);
      expect([mild.productId, mild.name], [null, 'Tidak pedas']);
      expect(mild.isActive, isFalse);

      expect(r.products.single.sellPrice, 10000);
      expect(r.productGroups, {
        'm1': ['g1', 'g2'],
      });
    });

    test('goes through the cache as text unchanged', () {
      final r = POSMenuOptionsResponse.fromJson(obj(wire));

      expect(POSMenuOptionsResponse.fromJson(obj(jsonEncode(r.toJson()))), r);
    });

    test('leaves out the variant groups an earlier build kept', () {
      final r = POSMenuOptionsResponse.fromJson(obj('{"variant_groups":[]}'));

      expect(r, const POSMenuOptionsResponse());
      expect(r.toJson().keys, ['groups', 'products', 'product_groups']);
    });

    test('reads nil lists, and an older server without them, as empty', () {
      final nil = POSMenuOptionsResponse.fromJson(
        obj('{"groups":null,"products":null,"product_groups":null}'),
      );

      expect(nil, const POSMenuOptionsResponse());
      expect(POSMenuOptionsResponse.fromJson(obj('{}')), nil);
      expect(nil.groups, isEmpty);
      expect(nil.productGroups, isEmpty);
    });
  });
}
