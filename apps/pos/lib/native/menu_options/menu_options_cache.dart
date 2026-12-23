/*
 * Copyright (c) Portalnesia - All Rights Reserved
 * Unauthorized copying of this file, via any medium is strictly prohibited
 * Proprietary and confidential
 * Written by Putu Aditya <aditya@portalnesia.com>
 */

import 'package:pn_types/src/addon.dart';

/// Where the add-on groups the till last loaded are kept, per company and outlet, so a menu still
/// offers them without a connection.
///
/// An implementation never throws: storage that cannot be read looks empty, and the till then
/// rings a menu up with one tap, without add-ons.
abstract interface class MenuOptionsCacheStore {
  Future<POSMenuOptionsResponse?> read(String companyId, String outletId);

  Future<void> write(
    String companyId,
    String outletId,
    POSMenuOptionsResponse options,
  );

  /// Every company's and outlet's copy, for a device reset.
  Future<void> clearAll();
}
