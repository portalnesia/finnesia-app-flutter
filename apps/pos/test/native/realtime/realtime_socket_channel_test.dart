/*
 * Copyright (c) Portalnesia - All Rights Reserved
 * Unauthorized copying of this file, via any medium is strictly prohibited
 * Proprietary and confidential
 * Written by Putu Aditya <aditya@portalnesia.com>
 */

import 'dart:async';

import 'package:flutter_test/flutter_test.dart';
import 'package:pn_types/src/native/realtime_socket_port.dart';
import 'package:pos/native/realtime/realtime_socket_channel.dart';
import 'package:web_socket_channel/web_socket_channel.dart';

final _uri = Uri.parse('wss://erp.example/api/v1/realtime/ws?ticket=secret');

class _Channel implements WebSocketChannel {
  final incoming = StreamController<dynamic>();
  final _ready = Completer<void>();
  bool closed = false;

  void accept() => _ready.complete();
  void refuse(Object error) => _ready.completeError(error);

  @override
  int? closeCode;

  @override
  String? get closeReason => null;

  @override
  String? get protocol => null;

  @override
  Future<void> get ready => _ready.future;

  @override
  Stream<dynamic> get stream => incoming.stream;

  @override
  late final WebSocketSink sink = _Sink(this);

  @override
  Object? noSuchMethod(Invocation invocation) => super.noSuchMethod(invocation);
}

class _Sink implements WebSocketSink {
  _Sink(this._channel);

  final _Channel _channel;

  @override
  Future<void> close([int? closeCode, String? closeReason]) async {
    _channel.closed = true;
  }

  @override
  Object? noSuchMethod(Invocation invocation) => super.noSuchMethod(invocation);
}

void main() {
  late _Channel channel;
  late Uri asked;

  RealtimeSocketPort port() => ChannelRealtimeSockets(
    connect: (uri) {
      asked = uri;
      return channel;
    },
  );

  setUp(() => channel = _Channel());

  test('opens once the server accepted, and passes text on', () async {
    final opening = port().open(_uri);
    channel.accept();
    final socket = await opening;
    final seen = <String>[];
    final done = socket.messages.listen(seen.add).asFuture<void>();

    channel.incoming
      ..add('a')
      ..add([1, 2])
      ..add('b');
    channel.closeCode = 4401;
    await channel.incoming.close();
    await done;

    expect(asked, _uri);
    expect(seen, ['a', 'b']);
    expect(socket.closeCode, 4401);
  });

  test('a connection that breaks only ends', () async {
    channel.accept();
    final socket = await port().open(_uri);
    final done = socket.messages.listen((_) {}).asFuture<void>();

    channel.incoming.addError(StateError('reset by peer'));
    await channel.incoming.close();

    await expectLater(done, completes);
    expect(socket.closeCode, isNull);
  });

  test('a refusal does not repeat the address, which has the ticket', () async {
    final opening = port().open(_uri);
    channel.refuse(WebSocketChannelException('refused $_uri'));

    await expectLater(
      opening,
      throwsA(
        isA<RealtimeSocketException>().having(
          (e) => '$e',
          'text',
          isNot(contains('secret')),
        ),
      ),
    );
  });

  test('close closes the connection', () async {
    channel.accept();
    final socket = await port().open(_uri);

    await socket.close();

    expect(channel.closed, isTrue);
  });
}
