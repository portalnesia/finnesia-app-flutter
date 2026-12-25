/*
 * Copyright (c) Portalnesia - All Rights Reserved
 * Unauthorized copying of this file, via any medium is strictly prohibited
 * Proprietary and confidential
 * Written by Putu Aditya <aditya@portalnesia.com>
 */

import 'package:pn_types/src/api/client.dart';
import 'package:pn_types/src/api/endpoints/realtime.dart';
import 'package:pn_types/src/native/realtime_socket_port.dart';
import 'package:pn_types/src/session.dart';
import 'package:pos/realtime/realtime_client.dart';
import 'package:pos/session/session_holder.dart';

const _bookingRefresh = 'booking:refresh';
const _menuRefresh = 'menu:refresh';
const _visitsCount = 'pos_visits';

/// Says when the outlet's bookings and visits have to be read again.
///
/// An event names what changed and never carries it, so an event missed while the socket was down
/// is made up for by reading once when it opens. While a cashier is signed in the socket follows
/// their session: the server ties one to the other.
class RealtimeFeed {
  RealtimeFeed({
    required ApiClient client,
    required this._session,
    required RealtimeSocketPort socket,
    required this.onBookingsChanged,
    required this.onVisitsChanged,
  }) {
    _client = RealtimeClient(
      getTicket: () => RealtimeApi.ticket(client, null),
      socket: socket,
      baseUrl: () => _session.current?.baseUrl ?? '',
      onEvent: _onEvent,
      onStatus: _onStatus,
    );
    _unsubscribe = _session.subscribe((_) => _follow());
  }

  final SessionHolder _session;
  final void Function() onBookingsChanged;
  final void Function() onVisitsChanged;

  late final RealtimeClient _client;
  late final void Function() _unsubscribe;

  bool _started = false;
  bool _paused = false;

  /// The session the socket belongs to; null while there is none to open.
  String? _token;

  /// Everything was read since the socket was last asked for.
  bool _caughtUp = false;

  /// From here on the socket is open whenever a cashier is signed in.
  void start() {
    _started = true;
    _follow();
  }

  /// The app went behind: the server's push notification takes over, and a booking must not sound
  /// twice.
  void pause() {
    _paused = true;
    _follow();
  }

  /// The app is in front again: reads everything, over a socket that is opened if it has to be.
  void resume() {
    _paused = false;
    _follow();
    if (_token == null) return;
    if (_client.isOpen) {
      _readAll();
      return;
    }
    _caughtUp = false;
    _client
      ..start()
      ..wake();
  }

  void _follow() {
    final token = _started && !_paused ? _tokenOf(_session.current) : null;
    if (token == _token) return;
    _token = token;
    _client.stop();
    if (token == null) return;
    _caughtUp = false;
    _client.start();
  }

  static String? _tokenOf(PosSession? session) {
    if (session == null ||
        session.sessionToken.isEmpty ||
        session.companyId.isEmpty ||
        session.outletId.isEmpty ||
        session.deviceRevoked) {
      return null;
    }
    return session.sessionToken;
  }

  void _onStatus(RealtimeStatus status) {
    switch (status) {
      case RealtimeStatus.open:
        _readAll();
      // No socket to wait for: read once anyway, and again when it does open.
      case RealtimeStatus.reconnecting when !_caughtUp:
        _readAll();
      case RealtimeStatus.reconnecting:
      case RealtimeStatus.connecting:
      case RealtimeStatus.closed:
    }
  }

  void _readAll() {
    _caughtUp = true;
    onBookingsChanged();
    onVisitsChanged();
  }

  void _onEvent(String event, Object? data) {
    // The socket belongs to the person, who may work for more companies than this till's.
    if (data is! Map || data['company_id'] != _session.current?.companyId) {
      return;
    }
    if (event == _bookingRefresh) onBookingsChanged();
    if (event == _menuRefresh && data['count'] == _visitsCount) {
      onVisitsChanged();
    }
  }

  void dispose() {
    _unsubscribe();
    _token = null;
    _client.stop();
  }
}
