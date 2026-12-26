/*
 * Copyright (c) Portalnesia - All Rights Reserved
 * Unauthorized copying of this file, via any medium is strictly prohibited
 * Proprietary and confidential
 * Written by Putu Aditya <aditya@portalnesia.com>
 */

import 'package:pn_types/src/native/realtime_socket_port.dart';
import 'package:pos/native/realtime/realtime_socket_channel.dart';

RealtimeSocketPort get realtimeSocket => _realtimeSocket;
RealtimeSocketPort _realtimeSocket = ChannelRealtimeSockets();

/// Replaces the implementation. Called by a test with a fake; not by the app
/// (`.claude/rules/native-ports.md` §2.4).
void setRealtimeSocket(RealtimeSocketPort impl) => _realtimeSocket = impl;
