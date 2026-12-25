/*
 * Copyright (c) Portalnesia - All Rights Reserved
 * Unauthorized copying of this file, via any medium is strictly prohibited
 * Proprietary and confidential
 * Written by Putu Aditya <aditya@portalnesia.com>
 */

import 'package:pn_types/src/native/realtime_socket_port.dart';
import 'package:web_socket_channel/io.dart';
import 'package:web_socket_channel/web_socket_channel.dart';

/// How long a connection may take to open before the client's backoff tries another.
const _connectTimeout = Duration(seconds: 10);

/// A tablet that lost its Wi-Fi keeps a socket that looks open and never speaks again. A ping
/// without an answer ends it, and the client reconnects.
const _pingInterval = Duration(seconds: 30);

WebSocketChannel _connectIo(Uri uri) => IOWebSocketChannel.connect(
  uri,
  connectTimeout: _connectTimeout,
  pingInterval: _pingInterval,
);

/// [RealtimeSocketPort] over `web_socket_channel`.
///
/// Nothing here logs a failure: the library's messages can hold the address, and the address
/// holds the ticket.
class ChannelRealtimeSockets implements RealtimeSocketPort {
  ChannelRealtimeSockets({WebSocketChannel Function(Uri uri)? connect})
    : _connect = connect ?? _connectIo;

  final WebSocketChannel Function(Uri uri) _connect;

  @override
  Future<RealtimeSocket> open(Uri uri) async {
    try {
      final channel = _connect(uri);
      await channel.ready;
      return _ChannelSocket(channel);
    } on Exception catch (failure) {
      throw RealtimeSocketException(cause: failure);
    }
  }
}

class _ChannelSocket implements RealtimeSocket {
  _ChannelSocket(this._channel);

  final WebSocketChannel _channel;

  // The server speaks JSON text only.
  @override
  late final Stream<String> messages = _channel.stream
      .where((frame) => frame is String)
      .cast<String>()
      // A break is told by the end that follows it.
      .handleError((Object _) {});

  @override
  int? get closeCode => _channel.closeCode;

  @override
  Future<void> close() => _channel.sink.close();
}
