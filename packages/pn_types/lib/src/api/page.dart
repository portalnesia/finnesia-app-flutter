/*
 * Copyright (c) Portalnesia - All Rights Reserved
 * Unauthorized copying of this file, via any medium is strictly prohibited
 * Proprietary and confidential
 * Written by Putu Aditya <aditya@portalnesia.com>
 */

import '../pos.dart';

/// One page of a list, and where the next one starts.
///
/// Named for what it is because `Page` is already a Flutter class, and this package's
/// consumers import both.
class CursorPage<T> {
  const CursorPage({required this.items, this.nextCursor});

  final List<T> items;

  /// The cursor to send back for the next page, or `null` when this is the last one.
  final String? nextCursor;
}

/// One page of a day's activity items (`GET /pos/activity-items`).
class ActivityItemPage extends CursorPage<POSActivityItem> {
  const ActivityItemPage({
    required super.items,
    super.nextCursor,
    required this.enabled,
    required this.unpaidCount,
  });

  /// False while the activity schedule add-on is off: the till hides the button.
  final bool enabled;

  /// The items of the whole day without a sale, not only those of this page.
  final int unpaidCount;
}
