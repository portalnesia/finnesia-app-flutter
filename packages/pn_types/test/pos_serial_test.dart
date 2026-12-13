/*
 * Copyright (c) Portalnesia - All Rights Reserved
 * Unauthorized copying of this file, via any medium is strictly prohibited
 * Proprietary and confidential
 * Written by Putu Aditya <aditya@portalnesia.com>
 */

import 'dart:convert';

import 'package:pn_types/src/pos_serial.dart';
import 'package:test/test.dart';

// The wire shapes below are `apps/api/internal/dto/pos.go` (`POSSerialSyncResponse` and the
// types it holds) and `dto/serial_number.go` (`SerialAssignmentResponse`), run through
// `jsonDecode` the way the transport hands them over.
Map<String, dynamic> obj(String json) =>
    jsonDecode(json) as Map<String, dynamic>;

void main() {
  group('SerialTracking', () {
    test('reads and writes the wire strings', () {
      expect(SerialTracking.unique.wire, 'UNIQUE');
      expect(SerialTracking.batch.wire, 'BATCH');
      expect(SerialTracking.tryParse('UNIQUE'), SerialTracking.unique);
      expect(SerialTracking.tryParse('BATCH'), SerialTracking.batch);
    });

    test('answers null for a value this build does not know', () {
      expect(SerialTracking.tryParse('LOT'), isNull);
      expect(SerialTracking.tryParse(''), isNull);
    });
  });

  group('POSSerialSyncResponse', () {
    const wire = '''
{"enabled":true,"warehouse_id":"wh1",
 "serial_numbers":[
  {"serial_number_id":"sn1","product_id":"p1","number":"356789012345672","kind":"UNIQUE",
   "quantity":1,"expiry_date":null,"note":null},
  {"serial_number_id":"sn2","product_id":"p2","number":"LOT-2412","kind":"BATCH",
   "quantity":8.5,"expiry_date":"2027-01-31","note":"rak A"}],
 "removed_ids":["sn9"],
 "products":[{"product_id":"p1","serial_tracking":"UNIQUE"}],
 "bundles":[{"product_id":"b1","components":[
   {"product_id":"p1","name":"HP Samsung A15","serial_tracking":"UNIQUE","quantity":1},
   {"product_id":"p2","name":"Kopi","serial_tracking":"BATCH","quantity":2.5}]}],
 "synced_at":"2026-12-12T03:00:00Z"}''';

    test('reads a full answer as the server sends it', () {
      final r = POSSerialSyncResponse.fromJson(obj(wire));

      expect(r.enabled, isTrue);
      expect(r.warehouseId, 'wh1');
      expect(r.syncedAt, '2026-12-12T03:00:00Z');
      expect(r.removedIds, ['sn9']);

      final imei = r.serialNumbers[0];
      expect(imei.serialNumberId, 'sn1');
      expect(imei.productId, 'p1');
      expect(imei.number, '356789012345672');
      expect(imei.kind, SerialTracking.unique);
      expect(imei.quantity, 1);
      expect(imei.expiryDate, isNull);
      expect(imei.note, isNull);

      final lot = r.serialNumbers[1];
      expect(lot.kind, SerialTracking.batch);
      expect(lot.quantity, 8.5);
      expect(lot.expiryDate, '2027-01-31');
      expect(lot.note, 'rak A');

      expect(r.products.single.productId, 'p1');
      expect(r.products.single.serialTracking, SerialTracking.unique);

      final bundle = r.bundles.single;
      expect(bundle.productId, 'b1');
      expect(bundle.components, hasLength(2));
      expect(bundle.components[0].name, 'HP Samsung A15');
      expect(bundle.components[0].serialTracking, SerialTracking.unique);
      expect(bundle.components[1].quantity, 2.5);
    });

    test('reads the add-on off answer, whose lists are empty or null', () {
      // A Go nil slice marshals to `null`, so an answer with nothing in it may carry either.
      final off = POSSerialSyncResponse.fromJson(
        obj(
          '{"enabled":false,"warehouse_id":"","serial_numbers":[],"removed_ids":null,'
          '"products":null,"bundles":[],"synced_at":"2026-12-12T03:00:00Z"}',
        ),
      );

      expect(off.enabled, isFalse);
      expect(off.serialNumbers, isEmpty);
      expect(off.removedIds, isEmpty);
      expect(off.products, isEmpty);
      expect(off.bundles, isEmpty);
    });

    test('a product of a tracking this build does not know reads as null', () {
      final r = POSSerialSyncResponse.fromJson(
        obj(
          '{"enabled":true,"products":[{"product_id":"p","serial_tracking":"LOT"}]}',
        ),
      );

      expect(r.products.single.serialTracking, isNull);
    });

    test('survives a full encode and decode', () {
      final r = POSSerialSyncResponse.fromJson(obj(wire));

      final again = POSSerialSyncResponse.fromJson(
        jsonDecode(jsonEncode(r.toJson())) as Map<String, dynamic>,
      );

      expect(again, r);
    });
  });

  group('POSSerialNumber (lookup)', () {
    test('reads a list entry on its own', () {
      final n = POSSerialNumber.fromJson(
        obj(
          '{"serial_number_id":"sn1","product_id":"p1","number":"A1","kind":"UNIQUE",'
          '"quantity":1,"expiry_date":null,"note":null}',
        ),
      );

      expect(n.number, 'A1');
      expect(n.kind, SerialTracking.unique);
    });
  });

  group('POSSerialWarning', () {
    test('reads the numbers the server dropped, and why', () {
      final w = POSSerialWarning.fromJson(
        obj(
          '{"line_no":1,"product_id":"p1","number":"IMEI-2","code":"serial_not_available"}',
        ),
      );

      expect(w.lineNo, 1);
      expect(w.productId, 'p1');
      expect(w.number, 'IMEI-2');
      expect(w.code, 'serial_not_available');
    });
  });

  group('POSSerialAssignmentInput', () {
    test('a serial number writes the number alone', () {
      expect(const POSSerialAssignmentInput(number: 'A1').toJson(), {
        'number': 'A1',
      });
    });

    test('a batch number writes its quantity, and never an expiry date', () {
      final json = const POSSerialAssignmentInput(
        number: 'LOT-1',
        quantity: 2,
      ).toJson();

      expect(json, {'number': 'LOT-1', 'quantity': 2});
      expect(json.containsKey('expiry_date'), isFalse);
    });
  });

  group('POSSerialAssignment', () {
    test('reads a number of a sold line, with the product that owns it', () {
      final a = POSSerialAssignment.fromJson(
        obj(
          '{"serial_number_id":"sn1","number":"356789012345672","kind":"UNIQUE",'
          '"quantity":1,"expiry_date":null,"note":null,"filling_id":null,'
          '"product_id":"p1","product_name":"HP Samsung A15"}',
        ),
      );

      expect(a.serialNumberId, 'sn1');
      expect(a.number, '356789012345672');
      expect(a.kind, SerialTracking.unique);
      expect(a.quantity, 1);
      expect(a.productId, 'p1');
      expect(a.productName, 'HP Samsung A15');
    });

    test('reads a number the server sent without owner or id', () {
      // An older server, and a number not stored yet, leave these out.
      final a = POSSerialAssignment.fromJson(
        obj(
          '{"number":"LOT-1","kind":"","quantity":2.5,"expiry_date":"2027-01-31"}',
        ),
      );

      expect(a.serialNumberId, isNull);
      expect(a.kind, isNull);
      expect(a.quantity, 2.5);
      expect(a.expiryDate, '2027-01-31');
      expect(a.productId, isNull);
      expect(a.productName, isNull);
    });

    test('survives a full encode and decode', () {
      const a = POSSerialAssignment(
        serialNumberId: 'sn1',
        number: 'LOT-1',
        kind: SerialTracking.batch,
        quantity: 2,
        expiryDate: '2027-01-31',
        productId: 'p2',
        productName: 'Kopi',
      );

      expect(
        POSSerialAssignment.fromJson(
          jsonDecode(jsonEncode(a.toJson())) as Map<String, dynamic>,
        ),
        a,
      );
    });
  });

  group('CompanyPreference', () {
    test('reads the serial number setting out of the restriction block', () {
      final off = CompanyPreference.fromJson(
        obj(
          '{"id":"x","restriction":{"db_access_level":"UNLIMITED",'
          '"serial_number":{"required":false}}}',
        ),
      );
      final on = CompanyPreference.fromJson(
        obj('{"restriction":{"serial_number":{"required":true}}}'),
      );

      expect(off.restriction.serialNumber.required, isFalse);
      expect(off.serialNumberRequired, isFalse);
      expect(on.serialNumberRequired, isTrue);
    });

    test(
      'a key that was never saved reads as required, the way the server does',
      () {
        expect(
          CompanyPreference.fromJson(
            obj('{"restriction":{"serial_number":{}}}'),
          ).serialNumberRequired,
          isTrue,
        );
        expect(
          CompanyPreference.fromJson(
            obj('{"restriction":{}}'),
          ).serialNumberRequired,
          isTrue,
        );
        expect(
          CompanyPreference.fromJson(obj('{}')).serialNumberRequired,
          isTrue,
        );
      },
    );
  });
}
