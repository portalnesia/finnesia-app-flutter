/*
 * Copyright (c) Portalnesia - All Rights Reserved
 * Unauthorized copying of this file, via any medium is strictly prohibited
 * Proprietary and confidential
 * Written by Putu Aditya <aditya@portalnesia.com>
 */

import 'package:pn_types/src/api/api_error.dart';
import 'package:pn_types/src/api/client.dart';
import 'package:pn_types/src/api/endpoints/tenant.dart';
import 'package:pn_types/src/api/transport.dart';
import 'package:pn_types/src/tenant.dart';

Future<OutletShiftMode?> readOutletShiftMode(
  ApiClient client,
  String outletId,
) async {
  if (outletId.isEmpty) return null;
  try {
    final outlet = await TenantApi.outletsGet(client, (id: outletId));
    return outlet.shiftMode;
  } on ApiError {
    return null;
  } on TransportException {
    return null;
  }
}
