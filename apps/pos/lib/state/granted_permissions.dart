/*
 * Copyright (c) Portalnesia - All Rights Reserved
 * Unauthorized copying of this file, via any medium is strictly prohibited
 * Proprietary and confidential
 * Written by Putu Aditya <aditya@portalnesia.com>
 */

import 'package:flutter/foundation.dart';
import 'package:pn_pos/src/permissions.dart';
import 'package:pn_types/src/api/api_error.dart';
import 'package:pn_types/src/api/client.dart';
import 'package:pn_types/src/api/endpoints/team.dart';
import 'package:pn_types/src/api/transport.dart';
import 'package:pn_types/src/tenant.dart';

/// What the server allows the cashier signed in, read once for a screen that draws buttons from
/// it.
///
/// **Nothing is allowed until the answer is in, and nothing when it could not be read.** A button
/// that appears late is better than one the server refuses with a 403, or, for what the server
/// cannot check (a receipt printed again), one that should not have been there. That is the
/// direction `Permissions.can` already takes.
class GrantedPermissions extends ChangeNotifier {
  GrantedPermissions({required this.client, required this.membership});

  final ApiClient client;

  /// The cashier's membership in the paired company (`resolvePermissionViewer`).
  final UserCompany? membership;

  List<String>? _granted;
  bool _disposed = false;

  Permissions get permissions =>
      Permissions.of(membership: membership, granted: _granted);

  /// Reads what the server allows this cashier, unless they own the company and need no asking.
  Future<void> load() async {
    if (permissions.isOwner) return;
    try {
      _granted = await TeamApi.permissionsMy(client);
    } on ApiError {
      // Left as "nothing granted": the screen still works, and the buttons stay away.
      return;
    } on TransportException {
      // Same: no answer means nothing extra, and the safe direction is to withhold it.
      return;
    }
    if (_disposed) return;
    notifyListeners();
  }

  @override
  void dispose() {
    _disposed = true;
    super.dispose();
  }
}
