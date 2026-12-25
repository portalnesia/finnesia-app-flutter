/*
 * Copyright (c) Portalnesia - All Rights Reserved
 * Unauthorized copying of this file, via any medium is strictly prohibited
 * Proprietary and confidential
 * Written by Putu Aditya <aditya@portalnesia.com>
 */

import 'package:pn_types/src/native/realtime_socket_fake.dart';
import 'package:pn_types/src/native/realtime_socket_port.dart';
import 'package:test/test.dart';

final _uri = Uri.parse('wss://erp.example/api/v1/realtime/ws?ticket=secret');

void main() {
  group('FakeRealtimeSockets', () {
    test(
      'records what was opened and delivers what the server sends',
      () async {
        final port = FakeRealtimeSockets();

        final socket = await port.open(_uri);
        final seen = <String>[];
        final done = socket.messages.listen(seen.add).asFuture<void>();
        port.sockets.single
          ..receive('a')
          ..closeFromServer(4401);
        await done;

        expect(port.opened, [_uri]);
        expect(seen, ['a']);
        expect(socket.closeCode, 4401);
      },
    );

    test('fails on request, then opens again', () async {
      final port = FakeRealtimeSockets()..failNext();

      await expectLater(
        port.open(_uri),
        throwsA(isA<RealtimeSocketException>()),
      );
      await port.open(_uri);

      expect(port.opened, hasLength(2));
      expect(port.sockets, hasLength(1));
    });
  });

  test('the failure never says which address, because it holds the ticket', () {
    final failure = RealtimeSocketException(cause: 'refused $_uri');

    expect('$failure', isNot(contains('secret')));
  });
}
