/*
 * Copyright (c) Portalnesia - All Rights Reserved
 * Unauthorized copying of this file, via any medium is strictly prohibited
 * Proprietary and confidential
 * Written by Putu Aditya <aditya@portalnesia.com>
 */

import 'dart:convert';

import 'package:flutter_test/flutter_test.dart';
import 'package:pn_types/src/api/api_error.dart';
import 'package:pn_types/src/api/client.dart';
import 'package:pn_types/src/api/transport.dart';
import 'package:pn_types/src/api/transport_fake.dart';
import 'package:pos/booking/booking_inbox_controller.dart';

const _json = {'content-type': 'application/json'};

Map<String, Object?> row(
  String id, {
  String status = 'requested',
  bool overdue = false,
}) => {
  'id': id,
  'type_id': 'type_$id',
  'type_name': 'Potong rambut',
  'branch_id': 'b1',
  'branch_name': 'Denpasar',
  'status': status,
  'auto_confirmed': status == 'planned',
  'name': 'Sari',
  'phone': '0812',
  'note': null,
  'staff_name': null,
  'staff_chosen': false,
  'date': '2026-12-27',
  'start': '10:00',
  'end': '10:30',
  'timezone': 'Asia/Makassar',
  'created_at': '2026-12-26T01:00:00Z',
  'overdue': overdue,
  'can_answer': true,
};

TransportResponse inbox(
  List<Map<String, Object?>> rows, {
  bool enabled = true,
  int? waiting,
}) => TransportResponse(
  status: 200,
  headers: _json,
  body: jsonEncode({
    'data': {
      'enabled': enabled,
      'items': rows,
      'waiting_count':
          waiting ?? rows.where((r) => r['status'] == 'requested').length,
    },
  }),
);

TransportResponse refusal(int status, String key) => TransportResponse(
  status: status,
  headers: _json,
  body: jsonEncode({
    'error': {'code': 101, 'key': key, 'message': 'x'},
  }),
);

final answered = TransportResponse(
  status: 200,
  headers: _json,
  body: '{"data":{}}',
);

void main() {
  late FakeApiTransport transport;
  late BookingInboxController controller;
  late String outlet;
  late int notified;

  setUp(() {
    transport = FakeApiTransport();
    outlet = 'out_1';
    notified = 0;
    controller = BookingInboxController(
      api: ApiClient(transport: transport, language: () => 'id'),
      outletId: () => outlet,
    )..addListener(() => notified++);
  });

  tearDown(() => controller.dispose());

  List<String> ids() => [for (final item in controller.items) item.id];

  group('reading', () {
    test('is off and empty before the first answer', () {
      expect(controller.enabled, isFalse);
      expect(controller.items, isEmpty);
      expect(controller.waitingCount, 0);
      expect(controller.fresh, isEmpty);
    });

    test('shows the outlet bookings and the count of the server', () async {
      transport.respond(inbox([row('a')], waiting: 120));

      await controller.refresh();

      expect(controller.enabled, isTrue);
      expect(ids(), ['a']);
      expect(controller.waitingCount, 120);
      expect(notified, 1);
      expect(
        transport.requests.single.path,
        '/api/v1/pos/booking-inbox?outlet_id=out_1',
      );
    });

    test('asks for nothing while no outlet is signed in', () async {
      outlet = '';

      await controller.refresh();

      expect(transport.requests, isEmpty);
    });

    test('keeps what was shown when a read has no answer', () async {
      transport
        ..respond(inbox([row('a')]))
        ..fail(TransportException('offline'))
        ..respond(refusal(500, 'server_error'));

      await controller.refresh();
      await controller.refresh();
      await controller.refresh();

      expect(controller.enabled, isTrue);
      expect(ids(), ['a']);
    });

    test(
      'a server without the list, or a cashier without the right, turns it off',
      () async {
        for (final answer in [
          refusal(404, 'endpoint_not_found'),
          refusal(403, 'forbidden'),
        ]) {
          transport
            ..respond(inbox([row('a')]))
            ..respond(answer);
          await controller.refresh();
          expect(controller.enabled, isTrue);

          await controller.refresh();

          expect(controller.enabled, isFalse);
          expect(controller.items, isEmpty);
          expect(controller.waitingCount, 0);
        }
      },
    );

    test(
      'any number of refreshes during a read make one more read, after it',
      () async {
        transport
          ..hold()
          ..respond(inbox([row('b')]));

        final first = controller.refresh();
        final more = [for (var i = 0; i < 5; i++) controller.refresh()];
        await pumpEventQueue();
        expect(transport.requests, hasLength(1));
        transport.release(inbox([row('a')]));
        await Future.wait([first, ...more]);

        expect(transport.requests, hasLength(2));
        expect(ids(), ['b']);
      },
    );

    test('a read that ends after sign-out shows nothing', () async {
      transport.hold();
      final read = controller.refresh();
      await pumpEventQueue();

      controller.clear();
      transport.release(inbox([row('a')]));
      await read;

      expect(controller.enabled, isFalse);
      expect(controller.items, isEmpty);
      expect(controller.fresh, isEmpty);
    });

    test('an answer after dispose is dropped', () async {
      final late = BookingInboxController(
        api: ApiClient(transport: transport, language: () => 'id'),
        outletId: () => 'out_1',
      );
      transport.hold();
      final read = late.refresh();
      await pumpEventQueue();

      late.dispose();
      transport.release(inbox([row('a')]));

      await expectLater(read, completes);
    });
  });

  group('fresh', () {
    test('names each booking once, until it is cleared', () async {
      transport
        ..respond(inbox([row('a')]))
        ..respond(inbox([row('b'), row('a')]))
        ..respond(inbox([row('b'), row('a')]));

      await controller.refresh();
      expect(controller.fresh, {'a'});

      // Nobody announced `a` yet, so it waits together with `b`.
      await controller.refresh();
      expect(controller.fresh, {'a', 'b'});

      controller.clearFresh();
      await controller.refresh();
      expect(controller.fresh, isEmpty);
    });

    test('leaves an overdue booking out, for good', () async {
      transport
        ..respond(inbox([row('a', overdue: true)]))
        ..respond(inbox([row('a')]));

      await controller.refresh();
      await controller.refresh();

      expect(controller.fresh, isEmpty);
    });

    test('has a booking the type confirmed by itself', () async {
      transport.respond(inbox([row('a', status: 'planned')]));

      await controller.refresh();

      expect(controller.fresh, {'a'});
      expect(controller.waitingCount, 0);
    });

    test('does not name a booking again for the next cashier', () async {
      transport
        ..respond(inbox([row('a')]))
        ..respond(inbox([row('a')]));
      await controller.refresh();
      controller.clearFresh();

      controller.clear();
      await controller.refresh();

      expect(ids(), ['a']);
      expect(controller.fresh, isEmpty);
    });
  });

  group('answering', () {
    test('confirm takes the booking off at once, then reads again', () async {
      transport.respond(inbox([row('a'), row('b')]));
      await controller.refresh();
      transport
        ..respond(answered)
        ..hold();

      await controller.confirm('a');

      expect(
        transport.requests[1].path,
        '/api/v1/activity-schedule/schedule/type_a/items/a/confirm',
      );
      expect(ids(), ['b']);
      expect(controller.waitingCount, 1);

      transport.release(inbox([row('b')]));
      await pumpEventQueue();
      expect(transport.requests, hasLength(3));
      expect(ids(), ['b']);
    });

    test('reject sends the reason', () async {
      transport.respond(inbox([row('a')]));
      await controller.refresh();
      transport
        ..respond(answered)
        ..respond(inbox([]));

      await controller.reject('a', 'Penuh');
      await pumpEventQueue();

      expect(transport.requests[1].path, endsWith('/type_a/items/a/reject'));
      expect(jsonDecode(transport.requests[1].body!), {'reason': 'Penuh'});
      expect(controller.items, isEmpty);
    });

    test('a refusal reaches the caller and the list is read again', () async {
      transport.respond(inbox([row('a')]));
      await controller.refresh();
      transport
        ..respond(refusal(409, 'activity_item_not_requested'))
        ..respond(inbox([]));

      await expectLater(
        controller.confirm('a'),
        throwsA(isA<ApiError>().having((e) => e.status, 'status', 409)),
      );
      await pumpEventQueue();

      expect(controller.items, isEmpty);
    });

    test('without a connection the booking stays', () async {
      transport.respond(inbox([row('a')]));
      await controller.refresh();
      transport
        ..fail(TransportException('offline'))
        ..fail(TransportException('offline'));

      await expectLater(
        controller.confirm('a'),
        throwsA(isA<TransportException>()),
      );
      await pumpEventQueue();

      expect(ids(), ['a']);
      expect(controller.waitingCount, 1);
    });

    test(
      'a read from before the answer does not bring the booking back',
      () async {
        transport.respond(inbox([row('a')]));
        await controller.refresh();
        transport
          ..hold()
          ..respond(answered)
          ..respond(inbox([]));
        final old = controller.refresh();
        await pumpEventQueue();

        final seen = <List<String>>[];
        controller.addListener(() => seen.add(ids()));
        await controller.confirm('a');
        transport.release(inbox([row('a')]));
        await old;
        await pumpEventQueue();

        expect(seen, everyElement(isEmpty));
        expect(controller.items, isEmpty);
      },
    );

    test('still asks the server about a booking that left the list', () async {
      transport
        ..respond(inbox([row('a')]))
        ..respond(inbox([]))
        ..respond(refusal(409, 'activity_item_not_requested'))
        ..respond(inbox([]));
      await controller.refresh();
      await controller.refresh();

      await expectLater(controller.confirm('a'), throwsA(isA<ApiError>()));
    });
  });
}
