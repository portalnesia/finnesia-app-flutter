/*
 * Copyright (c) Portalnesia - All Rights Reserved
 * Unauthorized copying of this file, via any medium is strictly prohibited
 * Proprietary and confidential
 * Written by Putu Aditya <aditya@portalnesia.com>
 */

import 'package:pn_types/src/product.dart';

/// The products the company sells, as this device last read them.
class CatalogCopy {
  const CatalogCopy({
    required this.version,
    required this.savedAt,
    required this.products,
  });

  /// The server's name for this state of the catalogue, sent back to ask whether it changed.
  final String version;

  /// When the server last answered that this is the catalogue.
  final DateTime savedAt;

  /// Active and for sale, one row per product (a variant included).
  final List<Product> products;
}

/// Where the whole catalogue is kept, per company, so a scanned code is found without a connection.
///
/// An implementation never throws: storage that cannot be read looks empty, and the till then sells
/// what the server answers. The catalogue can hold many thousands of products, so neither [read]
/// nor [write] may hold up the screen for the whole of it.
abstract interface class CatalogStore {
  Future<CatalogCopy?> read(String companyId);

  /// Replaces the copy whole; a write that fails leaves the one before.
  Future<void> write(String companyId, CatalogCopy copy);

  /// Marks the copy as still current at [savedAt], without writing its products again. Nothing
  /// where there is no copy.
  Future<void> confirm(String companyId, DateTime savedAt);

  /// Every company's copy, for a device reset. A [write] still under way leaves nothing after it.
  Future<void> clearAll();
}
