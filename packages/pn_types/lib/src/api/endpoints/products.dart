/*
 * Copyright (c) Portalnesia - All Rights Reserved
 * Unauthorized copying of this file, via any medium is strictly prohibited
 * Proprietary and confidential
 * Written by Putu Aditya <aditya@portalnesia.com>
 */

import '../../product.dart';
import '../endpoint.dart';
import '../parsers.dart';

/// `finnesia-monorepo/packages/shared/src/api/all-endpoints/products.ts`
abstract final class ProductsApi {
  // Paged: the catalog is scrolled, and a shop can have more products than one page.
  static final list = PagedEndpoint<Product>(
    '/api/v1/products',
    parseList(Product.fromJson),
  );

  // One product with its numbering: the till reads a scanned number's owner, or a bundle's
  // recipe before the first serial sync, without keeping the answer.
  static final get = ReadEndpointP<ById, Product>(
    (p) => '/api/v1/products/${Uri.encodeComponent(p.id)}',
    parseObject(Product.fromJson),
  );

  // The product and unit behind a scanned or typed `?code=`: a barcode, or else the SKU. An
  // unknown code is a 404.
  static final byCode = ReadEndpoint<ProductCodeMatch>(
    '/api/v1/products/by-code',
    parseObject(ProductCodeMatch.fromJson),
  );
}
