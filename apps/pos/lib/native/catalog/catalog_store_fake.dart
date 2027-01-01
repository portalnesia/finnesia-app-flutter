/*
 * Copyright (c) Portalnesia - All Rights Reserved
 * Unauthorized copying of this file, via any medium is strictly prohibited
 * Proprietary and confidential
 * Written by Putu Aditya <aditya@portalnesia.com>
 */

import 'package:pos/native/catalog/catalog_store.dart';

/// In-memory [CatalogStore] for tests.
class FakeCatalogStore implements CatalogStore {
  final _stored = <String, CatalogCopy>{};

  int writes = 0;
  int clears = 0;

  @override
  Future<CatalogCopy?> read(String companyId) async => _stored[companyId];

  @override
  Future<void> write(String companyId, CatalogCopy copy) async {
    writes++;
    _stored[companyId] = copy;
  }

  @override
  Future<void> confirm(String companyId, DateTime savedAt) async {
    if (_stored[companyId] case final copy?) {
      _stored[companyId] = CatalogCopy(
        version: copy.version,
        savedAt: savedAt,
        products: copy.products,
      );
    }
  }

  @override
  Future<void> clearAll() async {
    clears++;
    _stored.clear();
  }
}
