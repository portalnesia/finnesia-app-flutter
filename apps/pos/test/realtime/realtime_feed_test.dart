/*
 * Copyright (c) Portalnesia - All Rights Reserved
 * Unauthorized copying of this file, via any medium is strictly prohibited
 * Proprietary and confidential
 * Written by Putu Aditya <aditya@portalnesia.com>
 */

import 'dart:convert';

import 'package:flutter_test/flutter_test.dart';
import 'package:pn_types/src/api/client.dart';
import 'package:pn_types/src/api/transport.dart';
import 'package:pn_types/src/api/transport_fake.dart';
import 'package:pn_types/src/native/realtime_socket_fake.dart';
import 'package:pn_types/src/native/store_fake.dart';
import 'package:pn_types/src/session.dart';
import 'package:pos/realtime/realtime_feed.dart';
import 'package:pos/session/session_holder.dart';

const _signedIn = PosSession(
  baseUrl: 'https://erp.example',
  companyId: 'comp_1',
  outletId: 'out_1',
  sessionToken: 'tok_1',
);

void main() {
  late FakeApiTransport transport;
  late FakeRealtimeSockets port;
  late SessionHolder session;
  late RealtimeFeed feed;
  late int bookings;
  late int visits;

  setUp(() async {
    transport = FakeApiTransport();
    port = FakeRealtimeSockets();
    session = SessionHolder(FakeStorePort());
    bookings = 0;
    visits = 0;
    feed = RealtimeFeed(
      client: ApiClient(transport: transport, language: () => 'id'),
      session: session,
      socket: port,
      onBookingsChanged: () => bookings++,
      onVisitsChanged: () => visits++,
    );
    await session.save(_signedIn);
  });

  tearDown(() => feed.dispose());

  void allowTickets(int count) {
    for (var i = 0; i < count; i++) {
      transport.respond(
        TransportResponse(
          status: 200,
          headers: const {'content-type': 'application/json'},
          body: '{"data":{"ticket":"t$i","expires_in":30}}',
        ),
      );
    }
  }

  Future<void> send(String event, Object? data) async {
    port.sockets.last.receive(jsonEncode({'event': event, 'data': data}));
    await pumpEventQueue();
  }

  test(
    'connects once started, and reads everything again on each open',
    () async {
      allowTickets(1);
      await pumpEventQueue();
      expect(port.opened, isEmpty);

      feed.start();
      await pumpEventQueue();

      expect(port.opened.single.host, 'erp.example');
      expect((bookings, visits), (1, 1));
    },
  );

  test('passes on what changed for this company, and nothing else', () async {
    allowTickets(1);
    feed.start();
    await pumpEventQueue();
    bookings = visits = 0;

    await send('booking:refresh', {'company_id': 'comp_1'});
    expect((bookings, visits), (1, 0));
    await send('menu:refresh', {'company_id': 'comp_1', 'count': 'pos_visits'});
    expect((bookings, visits), (1, 1));

    await send('booking:refresh', {'company_id': 'comp_2'});
    await send('menu:refresh', {'company_id': 'comp_2', 'count': 'pos_visits'});
    await send('menu:refresh', {'company_id': 'comp_1', 'count': 'tracking'});
    await send('notification:refresh', {'company_ids': null});
    await send('booking:refresh', null);
    expect((bookings, visits), (1, 1));
  });

  test('reads once when the first connection fails', () async {
    transport.fail(TransportException('offline'));

    feed.start();
    await pumpEventQueue();

    expect(port.opened, isEmpty);
    expect((bookings, visits), (1, 1));
  });

  test('connects nobody until a cashier is signed in at an outlet', () async {
    await session.clearToken();
    feed.start();
    await session.save(_signedIn.copyWith(outletId: ''));
    await session.save(_signedIn.copyWith(deviceRevoked: true));
    await pumpEventQueue();
    expect(transport.requests, isEmpty);

    allowTickets(1);
    await session.save(_signedIn);
    await pumpEventQueue();

    expect(port.sockets, hasLength(1));
  });

  test('signing out closes the socket', () async {
    allowTickets(1);
    feed.start();
    await pumpEventQueue();

    await session.clearToken();
    await pumpEventQueue();

    expect(port.sockets.single.closedByApp, isTrue);
  });

  test(
    'a renewed session gets its own socket, a new profile does not',
    () async {
      allowTickets(2);
      feed.start();
      await pumpEventQueue();

      await session.save(_signedIn.copyWith(user: const SessionUser(id: 'u1')));
      await pumpEventQueue();
      expect(port.sockets, hasLength(1));

      await session.save(_signedIn.copyWith(sessionToken: 'tok_2'));
      await pumpEventQueue();
      expect(port.sockets, hasLength(2));
      expect(port.sockets.first.closedByApp, isTrue);
      expect(port.sockets.last.closedByApp, isFalse);
    },
  );

  group('leaving and coming back', () {
    test('closes the socket behind, and opens and reads in front', () async {
      allowTickets(2);
      feed.start();
      await pumpEventQueue();

      feed.pause();
      await pumpEventQueue();
      expect(port.sockets.single.closedByApp, isTrue);
      bookings = visits = 0;

      feed.resume();
      await pumpEventQueue();

      expect(port.sockets, hasLength(2));
      expect((bookings, visits), (1, 1));
    });

    test('reads at once when the socket never closed', () async {
      allowTickets(1);
      feed.start();
      await pumpEventQueue();
      bookings = visits = 0;

      feed.resume();

      expect((bookings, visits), (1, 1));
      expect(port.opened, hasLength(1));
    });

    test('tries again after the server ended the session', () async {
      allowTickets(2);
      feed.start();
      await pumpEventQueue();
      port.sockets.single.closeFromServer(4401);
      await pumpEventQueue();

      feed.resume();
      await pumpEventQueue();

      expect(port.sockets, hasLength(2));
    });

    test('does nothing before start or while signed out', () async {
      feed.resume();
      await session.clearToken();
      feed
        ..start()
        ..resume();
      await pumpEventQueue();

      expect(transport.requests, isEmpty);
      expect((bookings, visits), (0, 0));
    });
  });

  test('dispose closes the socket and stops following the session', () async {
    allowTickets(1);
    feed.start();
    await pumpEventQueue();

    feed.dispose();
    await session.save(_signedIn.copyWith(sessionToken: 'tok_2'));
    await pumpEventQueue();

    expect(port.sockets.single.closedByApp, isTrue);
    expect(transport.requests, hasLength(1));
  });
}
