/*
 * Copyright (c) Portalnesia - All Rights Reserved
 * Unauthorized copying of this file, via any medium is strictly prohibited
 * Proprietary and confidential
 * Written by Putu Aditya <aditya@portalnesia.com>
 */

import 'package:fake_async/fake_async.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:pn_types/src/api/api_error.dart';
import 'package:pn_types/src/api/transport.dart';
import 'package:pn_types/src/native/realtime_socket_fake.dart';
import 'package:pos/realtime/realtime_client.dart';

void main() {
  late FakeRealtimeSockets port;
  late List<RealtimeStatus> statuses;
  late List<(String, Object?)> events;
  late List<Object> ticketFailures;
  late int tickets;

  RealtimeClient build() => RealtimeClient(
    getTicket: () async {
      tickets++;
      if (ticketFailures.isNotEmpty) throw ticketFailures.removeAt(0);
      return 'tkt=$tickets';
    },
    socket: port,
    baseUrl: () => 'https://erp.example/',
    onEvent: (event, data) => events.add((event, data)),
    onStatus: statuses.add,
    // No jitter, so the backoff is exact.
    random: () => 0,
  );

  setUp(() {
    port = FakeRealtimeSockets();
    statuses = [];
    events = [];
    ticketFailures = [];
    tickets = 0;
  });

  void run(void Function(FakeAsync async, RealtimeClient client) body) {
    fakeAsync((async) {
      final client = build();
      body(async, client);
      client.stop();
      async.flushMicrotasks();
      expect(async.pendingTimers, isEmpty);
    });
  }

  group('the address', () {
    test('keeps the host and path of the server and encodes the ticket', () {
      expect(
        realtimeUri('https://erp.example/kantor/', 'a b&c').toString(),
        'wss://erp.example/kantor/api/v1/realtime/ws'
        '?namespace=%2Fapp&ticket=a%20b%26c',
      );
      expect(
        realtimeUri('http://10.0.2.2:4000', 't').toString(),
        startsWith('ws://10.0.2.2:4000/api/v1/realtime/ws?'),
      );
    });
  });

  test('opens with a ticket and hands over the events', () {
    run((async, client) {
      client.start();
      async.flushMicrotasks();

      expect(port.opened.single.queryParameters['ticket'], 'tkt=1');
      expect(statuses, [RealtimeStatus.connecting, RealtimeStatus.open]);
      expect(client.isOpen, isTrue);

      port.sockets.single
        ..receive('{"event":"booking:refresh","data":{"company_id":"c1"}}')
        ..receive('not json')
        ..receive('{"data":1}')
        ..receive('[]')
        ..receive('{"event":7}');
      async.flushMicrotasks();

      final (event, data) = events.single;
      expect(event, 'booking:refresh');
      expect(data, {'company_id': 'c1'});
    });
  });

  test('start twice opens one socket', () {
    run((async, client) {
      client
        ..start()
        ..start();
      async.flushMicrotasks();

      expect(port.opened, hasLength(1));
    });
  });

  test('comes back with a new ticket, waiting longer each time', () {
    run((async, client) {
      port.failNext(3);
      client.start();
      async.flushMicrotasks();
      expect(port.opened, hasLength(1));

      for (final (seconds, attempts) in [(1, 2), (2, 3), (4, 4)]) {
        async.elapse(Duration(seconds: seconds, milliseconds: -1));
        expect(port.opened, hasLength(attempts - 1));
        async.elapse(const Duration(milliseconds: 1));
        expect(port.opened, hasLength(attempts));
      }
      expect(client.isOpen, isTrue);
      expect(port.opened.last.queryParameters['ticket'], 'tkt=4');
    });
  });

  test('never waits more than thirty seconds', () {
    run((async, client) {
      port.failNext(100);
      client.start();
      async.elapse(const Duration(minutes: 5));
      final before = port.opened.length;

      async.elapse(const Duration(seconds: 30));

      expect(port.opened, hasLength(before + 1));
    });
  });

  test('adds jitter, so tills do not come back at the same instant', () {
    fakeAsync((async) {
      port.failNext();
      final client = RealtimeClient(
        getTicket: () async => 't',
        socket: port,
        baseUrl: () => 'https://erp.example',
        onEvent: (_, _) {},
        onStatus: (_) {},
        random: () => 0.5,
      )..start();

      async.elapse(const Duration(milliseconds: 1499));
      expect(port.opened, hasLength(1));
      async.elapse(const Duration(milliseconds: 1));
      expect(port.opened, hasLength(2));
      client.stop();
    });
  });

  test('a connection that held starts over from the shortest wait', () {
    run((async, client) {
      port.failNext(3);
      client.start();
      async.elapse(const Duration(seconds: 7));
      expect(client.isOpen, isTrue);

      async.elapse(const Duration(seconds: 10));
      port.sockets.last.closeFromServer(1006);
      async.flushMicrotasks();
      expect(client.isOpen, isFalse);
      expect(statuses.last, RealtimeStatus.reconnecting);

      async.elapse(const Duration(seconds: 1));
      expect(port.sockets, hasLength(2));
    });
  });

  test('a connection that drops at once keeps waiting longer', () {
    run((async, client) {
      client.start();
      async.flushMicrotasks();
      port.sockets.last.closeFromServer();
      async.elapse(const Duration(seconds: 1));
      expect(port.sockets, hasLength(2));

      port.sockets.last.closeFromServer();
      async.elapse(const Duration(seconds: 1));
      expect(port.sockets, hasLength(2));
      async.elapse(const Duration(seconds: 1));
      expect(port.sockets, hasLength(3));
    });
  });

  group('stops for good', () {
    test('when the server revoked the session', () {
      run((async, client) {
        client.start();
        async.flushMicrotasks();

        port.sockets.single.closeFromServer(4401);
        async.elapse(const Duration(minutes: 5));

        expect(port.opened, hasLength(1));
        expect(tickets, 1);
        expect(statuses.last, RealtimeStatus.closed);
      });
    });

    test('when no ticket will ever be issued', () {
      for (final failure in [
        ApiError('signed out', status: 401),
        ApiError(
          'old server',
          status: 404,
          errorData: const ApiErrorTypes(key: 'endpoint_not_found'),
        ),
      ]) {
        tickets = 0;
        run((async, client) {
          ticketFailures.add(failure);
          client.start();
          async.elapse(const Duration(minutes: 5));

          expect(tickets, 1);
          expect(port.opened, isEmpty);
          expect(statuses.last, RealtimeStatus.closed);
        });
      }
    });

    test('and start tries again after that', () {
      run((async, client) {
        ticketFailures.add(ApiError('signed out', status: 401));
        client.start();
        async.flushMicrotasks();

        client.start();
        async.flushMicrotasks();

        expect(client.isOpen, isTrue);
      });
    });
  });

  test('an expired session or a refused ticket is only a lost connection', () {
    for (final code in [4408, 1008]) {
      port = FakeRealtimeSockets();
      run((async, client) {
        client.start();
        async.flushMicrotasks();
        port.sockets.single.closeFromServer(code);
        async.elapse(const Duration(seconds: 1));

        expect(port.sockets, hasLength(2), reason: '$code');
      });
    }
  });

  test('a ticket that could not be fetched is tried again', () {
    run((async, client) {
      ticketFailures
        ..add(TransportException('offline'))
        ..add(ApiError('busy', status: 500));
      client.start();
      async.elapse(const Duration(seconds: 3));

      expect(tickets, 3);
      expect(client.isOpen, isTrue);
    });
  });

  group('stop', () {
    test('closes the socket and hears nothing more', () {
      run((async, client) {
        client.start();
        async.flushMicrotasks();
        final socket = port.sockets.single;

        client.stop();
        socket.closeFromServer(1001);
        async.elapse(const Duration(minutes: 1));

        expect(socket.closedByApp, isTrue);
        expect(port.opened, hasLength(1));
        expect(statuses.last, RealtimeStatus.closed);
      });
    });

    test('while a ticket is on its way opens nothing', () {
      run((async, client) {
        client
          ..start()
          ..stop();
        async.elapse(const Duration(minutes: 1));

        expect(port.opened, isEmpty);
      });
    });

    test('then start leaves only the new socket', () {
      run((async, client) {
        client
          ..start()
          ..stop()
          ..start();
        async.flushMicrotasks();

        expect(port.sockets.where((s) => !s.closedByApp), hasLength(1));
        expect(client.isOpen, isTrue);
      });
    });
  });

  test('wake skips the rest of the wait', () {
    run((async, client) {
      port.failNext(3);
      client.start();
      async.elapse(const Duration(seconds: 3));
      expect(port.opened, hasLength(3));

      client.wake();
      async.flushMicrotasks();

      expect(client.isOpen, isTrue);
    });
  });
}
