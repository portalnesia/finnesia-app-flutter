/*
 * Copyright (c) Portalnesia - All Rights Reserved
 * Unauthorized copying of this file, via any medium is strictly prohibited
 * Proprietary and confidential
 * Written by Putu Aditya <aditya@portalnesia.com>
 */

import '../../forms.dart';
import '../endpoint.dart';
import '../parsers.dart';

/// The Forms add-on reads the till makes (`all-endpoints/forms.ts`).
abstract final class FormsApi {
  // Query: `q`, `is_active`, `page_size` (at most 50).
  static final catalogItems = PagedEndpointP<ById, FormCatalogItem>(
    (p) => '/api/v1/forms/catalogs/${p.id}/items',
    parseList(FormCatalogItem.fromJson),
  );
}
