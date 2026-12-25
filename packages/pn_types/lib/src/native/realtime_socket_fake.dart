/*
 * Copyright (c) Portalnesia - All Rights Reserved
 * Unauthorized copying of this file, via any medium is strictly prohibited
 * Proprietary and confidential
 * Written by Putu Aditya <aditya@portalnesia.com>
 */

import 'dart:async';

import 'realtime_socket_port.dart';

/// A [RealtimeSocketPort] for tests: records every address and hands out sockets the test drives.
class FakeRealtimeSockets implements RealtimeSocketPort {
  /// Every address asked for, in order, the failed ones included.
  final opened = <Uri>[];

  /// The sockets that did open, in order.
  final sockets = <FakeRealtimeSocket>[];

  var _failures = 0;

  /// Makes the next [open] fail, or the next [times].
  void failNext([int times = 1]) => _failures += times;

  @override
  Future<RealtimeSocket> open(Uri uri) async {
    opened.add(uri);
    if (_failures > 0) {
      _failures--;
      throw RealtimeSocketException();
    }
    final socket = FakeRealtimeSocket();
    sockets.add(socket);
    return socket;
  }
}

class FakeRealtimeSocket implements RealtimeSocket {
  final _messages = StreamController<String>();

  /// The app closed this socket itself.
  bool closedByApp = false;

  int? _closeCode;

  @override
  Stream<String> get messages => _messages.stream;

  @override
  int? get closeCode => _closeCode;

  /// Delivers a text frame as the server would.
  void receive(String text) => _messages.add(text);

  /// Ends the connection from the other side; null is a connection that broke.
  void closeFromServer([int? code]) {
    _closeCode = code;
    unawaited(_messages.close());
  }

  @override
  Future<void> close() async {
    closedByApp = true;
    if (!_messages.isClosed) unawaited(_messages.close());
  }
}
