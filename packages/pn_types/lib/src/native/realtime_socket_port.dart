/*
 * Copyright (c) Portalnesia - All Rights Reserved
 * Unauthorized copying of this file, via any medium is strictly prohibited
 * Proprietary and confidential
 * Written by Putu Aditya <aditya@portalnesia.com>
 */

/// Opens the server's websocket.
///
/// Pure types: no plugin or socket library import may appear here
/// (`.claude/rules/native-ports.md` §2.1).
abstract interface class RealtimeSocketPort {
  /// Completes once the server has accepted the connection. Throws [RealtimeSocketException] when
  /// it could not be opened.
  Future<RealtimeSocket> open(Uri uri);
}

/// One open connection.
abstract interface class RealtimeSocket {
  /// The text frames, for one listener. Ends when the connection does, and never with an error:
  /// a connection that broke has simply ended.
  Stream<String> get messages;

  /// Why the connection ended, once [messages] is done. Null when it broke without a close frame.
  int? get closeCode;

  Future<void> close();
}

/// The socket could not be opened.
class RealtimeSocketException implements Exception {
  RealtimeSocketException({this.cause});

  /// Whatever the platform threw, for a debugger. Never printed: it can carry the address, and the
  /// address carries the ticket.
  final Object? cause;

  @override
  String toString() => 'RealtimeSocketException: the connection could not open';
}
