/*
 * Copyright (c) Portalnesia - All Rights Reserved
 * Unauthorized copying of this file, via any medium is strictly prohibited
 * Proprietary and confidential
 * Written by Putu Aditya <aditya@portalnesia.com>
 */

import 'dart:async';
import 'dart:convert';
import 'dart:math';

import 'package:pn_types/src/api/api_error.dart';
import 'package:pn_types/src/native/realtime_socket_port.dart';

/// The only close code that must not reconnect: the session behind the socket was revoked, and no
/// new ticket would be issued for it. Every other end is a lost connection.
const _sessionRevokedCode = 4401;

const _namespace = '/app';
const _path = '/api/v1/realtime/ws';

// The server's reconnect window (`apps/web/src/lib/realtime/constants.ts`).
const _minDelay = Duration(seconds: 1);
const _maxDelay = Duration(seconds: 30);

/// A connection held this long proves the network is back, so the next outage starts over from
/// [_minDelay]. Not on open: a server that accepts and drops would be met every second.
const _stableAfter = Duration(seconds: 10);

enum RealtimeStatus { connecting, open, reconnecting, closed }

/// The socket address on the server at [baseUrl], path prefix kept.
///
/// The ticket goes in the query because that is where the server reads it, for the browser's sake.
/// It is written by hand: `Uri` would turn a space into `+`, and the ticket must arrive as issued.
Uri realtimeUri(String baseUrl, String ticket) {
  final base = Uri.parse(baseUrl.replaceFirst(RegExp(r'/+$'), ''));
  final scheme = base.scheme == 'https' ? 'wss' : 'ws';
  return Uri.parse(
    '${base.replace(scheme: scheme)}$_path'
    '?namespace=${Uri.encodeComponent(_namespace)}'
    '&ticket=${Uri.encodeComponent(ticket)}',
  );
}

/// Keeps one socket to the server open for as long as it is running.
///
/// Ported from `finnesia-monorepo/apps/web/src/lib/realtime/realtime-client.ts`. The browser's
/// `online` event has no counterpart here: [wake] is called when the app comes to the front, and
/// the backoff covers the rest.
class RealtimeClient {
  RealtimeClient({
    required this.getTicket,
    required this.socket,
    required this.baseUrl,
    required this.onEvent,
    required this.onStatus,
    double Function()? random,
  }) : _random = random ?? Random().nextDouble;

  /// Resolves a single-use ticket; may throw.
  final Future<String> Function() getTicket;
  final RealtimeSocketPort socket;

  /// The host pairing locked, read for each connection.
  final String Function() baseUrl;
  final void Function(String event, Object? data) onEvent;

  /// Told of changes only, never of the same status twice in a row.
  final void Function(RealtimeStatus status) onStatus;
  final double Function() _random;

  RealtimeStatus _status = RealtimeStatus.closed;
  RealtimeSocket? _active;

  /// Attempts already made for the current outage, so the backoff has something to grow from.
  int _attempt = 0;
  Timer? _retryTimer;
  Timer? _stableTimer;

  /// Bumped by every start and stop. A connection compares it after each wait and gives up when it
  /// changed: it belongs to a run that was stopped, and its socket would have no owner.
  int _run = 0;

  bool get isOpen => _status == RealtimeStatus.open;

  void start() {
    if (_status != RealtimeStatus.closed) return;
    _run++;
    _attempt = 0;
    unawaited(_connect());
  }

  void stop() {
    if (_status == RealtimeStatus.closed) return;
    final active = _active;
    _end();
    if (active != null) unawaited(active.close());
  }

  /// Connects now instead of sitting out the wait it is in.
  void wake() {
    if (_retryTimer == null) return;
    _retryTimer?.cancel();
    _retryTimer = null;
    unawaited(_connect());
  }

  void _end() {
    _run++;
    _retryTimer?.cancel();
    _retryTimer = null;
    _stableTimer?.cancel();
    _stableTimer = null;
    _active = null;
    _announce(RealtimeStatus.closed);
  }

  void _announce(RealtimeStatus status) {
    if (_status == status) return;
    _status = status;
    onStatus(status);
  }

  Future<void> _connect() async {
    final run = _run;
    _announce(RealtimeStatus.connecting);
    final RealtimeSocket opened;
    try {
      final ticket = await getTicket();
      if (run != _run) return;
      opened = await socket.open(realtimeUri(baseUrl(), ticket));
    } on Object catch (error) {
      // Whatever went wrong, the till works without the socket, so it is only tried again. The
      // error is not logged: it can carry the address, and the address carries the ticket.
      if (run != _run) return;
      if (_isFinal(error)) {
        _end();
      } else {
        _scheduleRetry();
      }
      return;
    }
    if (run != _run) {
      unawaited(opened.close());
      return;
    }
    _hold(opened, run);
  }

  /// Whether no ticket will ever come: the session is gone, or the server is older than the socket.
  bool _isFinal(Object error) =>
      (error is ApiError && error.status == 401) ||
      ApiError.isEndpointMissing(error);

  void _hold(RealtimeSocket opened, int run) {
    _active = opened;
    _stableTimer = Timer(_stableAfter, () => _attempt = 0);
    opened.messages.listen(
      (text) {
        if (run == _run) _receive(text);
      },
      onDone: () {
        if (run == _run) _lost(opened.closeCode);
      },
    );
    _announce(RealtimeStatus.open);
  }

  void _receive(String text) {
    final Object? message;
    try {
      message = jsonDecode(text);
    } on FormatException {
      return;
    }
    if (message case {'event': final String event}) {
      onEvent(event, message['data']);
    }
  }

  void _lost(int? code) {
    if (code == _sessionRevokedCode) {
      _end();
      return;
    }
    _active = null;
    _stableTimer?.cancel();
    _stableTimer = null;
    _scheduleRetry();
  }

  /// Exponential backoff. The jitter keeps a server restart from being met by every till at once.
  void _scheduleRetry() {
    // Past this the delay is the longest one anyway, and the shift must not grow without end.
    final steps = min(_attempt, 5);
    final wait =
        _minDelay.inMilliseconds * (1 << steps) +
        (_random() * _minDelay.inMilliseconds).round();
    _attempt++;
    _retryTimer = Timer(
      Duration(milliseconds: min(wait, _maxDelay.inMilliseconds)),
      () {
        _retryTimer = null;
        unawaited(_connect());
      },
    );
    _announce(RealtimeStatus.reconnecting);
  }
}
