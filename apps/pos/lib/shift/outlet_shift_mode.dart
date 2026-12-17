/*
 * Copyright (c) Portalnesia - All Rights Reserved
 * Unauthorized copying of this file, via any medium is strictly prohibited
 * Proprietary and confidential
 * Written by Putu Aditya <aditya@portalnesia.com>
 */

import 'package:pn_types/src/api/client.dart';
import 'package:pn_types/src/api/endpoints/tenant.dart';
import 'package:pn_types/src/tenant.dart';

/// How the outlet keeps its shifts, or null when the server names no mode (one older than the
/// setting). A read that failed is thrown, not answered null: closing a shift clears held
/// baskets by this answer, and "not known" must not be taken for "one shared drawer".
Future<OutletShiftMode?> readOutletShiftMode(
  ApiClient client,
  String outletId,
) async {
  if (outletId.isEmpty) return null;
  final outlet = await TenantApi.outletsGet(client, (id: outletId));
  return outlet.shiftMode;
}
