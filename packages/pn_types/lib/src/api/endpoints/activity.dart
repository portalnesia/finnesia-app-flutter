/*
 * Copyright (c) Portalnesia - All Rights Reserved
 * Unauthorized copying of this file, via any medium is strictly prohibited
 * Proprietary and confidential
 * Written by Putu Aditya <aditya@portalnesia.com>
 */

import '../endpoint.dart';
import '../http_method.dart';
import '../parsers.dart';

/// One activity item under its type, which its address names.
typedef ActivityItemRef = ({String typeId, String id});

String _itemPath(ActivityItemRef p) =>
    '/api/v1/activity-schedule/schedule/${Uri.encodeComponent(p.typeId)}'
    '/items/${Uri.encodeComponent(p.id)}';

/// `finnesia-monorepo/packages/shared/src/api/all-endpoints/activity.ts`, only what the till's
/// booking panel calls. Both answer with the whole item; the panel reads its own list again.
abstract final class ActivityApi {
  // No body: the address says it all.
  static final confirm = WriteEndpointP<ActivityItemRef, void, void>(
    HttpMethod.post,
    (p) => '${_itemPath(p)}/confirm',
    parseNothing,
    (_) => null,
  );

  // The request is the reason, which the server requires.
  static final reject = WriteEndpointP<ActivityItemRef, String, void>(
    HttpMethod.post,
    (p) => '${_itemPath(p)}/reject',
    parseNothing,
    (reason) => {'reason': reason},
  );
}
