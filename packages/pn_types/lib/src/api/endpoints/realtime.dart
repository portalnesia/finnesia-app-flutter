/*
 * Copyright (c) Portalnesia - All Rights Reserved
 * Unauthorized copying of this file, via any medium is strictly prohibited
 * Proprietary and confidential
 * Written by Putu Aditya <aditya@portalnesia.com>
 */

import '../endpoint.dart';
import '../http_method.dart';

String _ticket(Object? data) =>
    (data as Map<String, dynamic>)['ticket'] as String;

/// `finnesia-monorepo/packages/shared/src/api/all-endpoints/realtime.ts`
abstract final class RealtimeApi {
  /// A single-use ticket that opens one socket within seconds. A credential: it is never logged.
  static final ticket = WriteEndpoint<void, String>(
    HttpMethod.post,
    '/api/v1/realtime/ticket',
    _ticket,
    (_) => null,
  );
}
