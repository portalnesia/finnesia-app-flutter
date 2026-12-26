/*
 * Copyright (c) Portalnesia - All Rights Reserved
 * Unauthorized copying of this file, via any medium is strictly prohibited
 * Proprietary and confidential
 * Written by Putu Aditya <aditya@portalnesia.com>
 */

import 'package:flutter_test/flutter_test.dart';
import 'package:pn_types/src/native/preferences_fake.dart';
import 'package:pn_types/src/native/push_messaging_fake.dart';
import 'package:pn_types/src/native/push_messaging_port.dart';
import 'package:pn_types/src/native/realtime_socket_fake.dart';
import 'package:pos/booking/booking_chime.dart';
import 'package:pos/bootstrap.dart';
import 'package:pos/native/sound/sound_fake.dart';
import 'package:pos/native/sound/sound_port.dart';

import '../support/boot_rig.dart';
import '../support/routed_http.dart';

const _ticketPath = '/api/v1/realtime/ticket';
const _inboxPath = '/api/v1/pos/booking-inbox';

Map<String, Object?> _inbox(List<String> ids) => {
  'enabled': true,
  'waiting_count': ids.length,
  'items': [
    for (final id in ids)
      {
        'id': id,
        'type_id': 't1',
        'type_name': 'Potong rambut',
        'branch_id': 'b1',
        'branch_name': 'Denpasar',
        'status': 'requested',
        'name': 'Sari',
        'date': '2026-12-27',
        'start': '10:00',
      },
  ],
};

void main() {
  late RoutedHttp http;
  late FakeRealtimeSockets sockets;

  setUp(() {
    http = RoutedHttp();
    sockets = FakeRealtimeSockets();
  });

  /// Boots with a cashier signed in, and [reads] answers of the inbox queued.
  Future<AppServices> boot({
    required int reads,
    int tickets = 0,
    bool realtime = true,
    PushMessagingPort? push,
    SoundPort? sound,
    BookingChimeSettings? chime,
  }) async {
    for (var i = 0; i < reads; i++) {
      http.respond(_inboxPath, ok(_inbox(['b$i'])));
    }
    for (var i = 0; i < tickets; i++) {
      http.respond(_ticketPath, ok({'ticket': 't$i', 'expires_in': 30}));
    }
    final rig = Rig(storedSession(paired))
      ..realtimeSocket = realtime ? sockets : null
      ..pushMessaging = push
      ..sound = sound
      ..chimeSettings = chime;
    final result = await rig.bootWith(http: http);
    final services = (result as BootReady).services;
    addTearDown(services.dispose);
    return services;
  }

  test('a started app reads the bookings and the visits again', () async {
    final services = await boot(reads: 1, tickets: 1);
    var visits = 0;
    services.visitsChanged.addListener(() => visits++);
    await pumpEventQueue();
    expect(http.calls, isEmpty);

    services.startRealtime();
    await pumpEventQueue();

    expect(services.bookingInbox.items.single.id, 'b0');
    expect(visits, 1);
  });

  test('an event reads the bookings again', () async {
    final services = await boot(reads: 2, tickets: 1);
    services.startRealtime();
    await pumpEventQueue();

    sockets.sockets.single.receive(
      '{"event":"booking:refresh","data":{"company_id":"comp_1"}}',
    );
    await pumpEventQueue();

    expect(services.bookingInbox.items.single.id, 'b1');
  });

  test('the refresh button reads them while the socket cannot open', () async {
    sockets.failNext(5);
    final services = await boot(reads: 2, tickets: 1);
    services.startRealtime();
    await pumpEventQueue();
    expect(services.bookingInbox.items.single.id, 'b0');

    services.refreshBookings();
    await pumpEventQueue();

    expect(services.bookingInbox.items.single.id, 'b1');
  });

  test(
    'a new booking rings once, and the wiring is what connects it',
    () async {
      final sound = FakeSound();
      final services = await boot(
        reads: 1,
        tickets: 1,
        sound: sound,
        chime: BookingChimeSettings(FakePreferences()),
      );
      services.startRealtime();
      await pumpEventQueue();

      expect(services.bookingChime, isNotNull);
      expect(sound.played, hasLength(1));
      expect(services.bookingInbox.fresh, isEmpty);
    },
  );

  test('signing out closes the socket and takes the names away', () async {
    final services = await boot(reads: 1, tickets: 1);
    services.startRealtime();
    await pumpEventQueue();

    await services.session.clearToken();
    await services.bookingInbox.refresh();

    expect(sockets.sockets.single.closedByApp, isTrue);
    expect(services.bookingInbox.items, isEmpty);
    expect(http.count(_inboxPath), 1);
  });

  test('going behind closes the socket, coming back reads again', () async {
    final services = await boot(reads: 2, tickets: 2);
    services.startRealtime();
    await pumpEventQueue();

    services.onBackground();
    await pumpEventQueue();
    expect(sockets.sockets.single.closedByApp, isTrue);

    services.onForeground();
    await pumpEventQueue();

    expect(sockets.sockets, hasLength(2));
    expect(services.bookingInbox.items.single.id, 'b1');
  });

  test('a push about a booking reads the bookings, another does not', () async {
    final push = FakePushMessaging();
    addTearDown(push.dispose);
    final services = await boot(reads: 1, realtime: false, push: push);
    await services.pushController!.start();

    push.emitForegroundMessage(
      PushMessage(data: const {'notification_id': 'n1', 'type': 'sale.paid'}),
    );
    await pumpEventQueue();
    expect(http.count(_inboxPath), 0);

    push.emitForegroundMessage(
      PushMessage(
        data: const {'notification_id': 'n2', 'type': 'booking.till'},
      ),
    );
    await pumpEventQueue();

    expect(services.bookingInbox.items.single.id, 'b0');
  });

  test('without a socket nothing is asked for', () async {
    final services = await boot(reads: 0, realtime: false);

    services
      ..startRealtime()
      ..refreshBookings()
      ..onBackground()
      ..onForeground();
    await pumpEventQueue();

    expect(http.calls, isEmpty);
  });
}
