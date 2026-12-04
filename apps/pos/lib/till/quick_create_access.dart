/*
 * Copyright (c) Portalnesia - All Rights Reserved
 * Unauthorized copying of this file, via any medium is strictly prohibited
 * Proprietary and confidential
 * Written by Putu Aditya <aditya@portalnesia.com>
 */

import 'package:pn_pos/src/pos_quick_create.dart';
import 'package:pos/state/granted_permissions.dart';

/// Whether the till offers "New product" and "Add customer" to the cashier signed in.
///
/// The rule is `canQuickAddProduct` / `canQuickAddCustomer` in `pn_pos`; the read that feeds it
/// is [GrantedPermissions]. Asked once, when the till opens: the answer belongs to the session,
/// and the buttons are drawn from it for the whole shift. Nothing is offered until the answer is
/// in (R-26).
class QuickCreateAccess extends GrantedPermissions {
  QuickCreateAccess({required super.client, required super.membership});

  bool get canAddProduct => canQuickAddProduct(permissions);

  bool get canAddCustomer => canQuickAddCustomer(permissions);
}
