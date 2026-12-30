/*
 * Copyright (c) Portalnesia - All Rights Reserved
 * Unauthorized copying of this file, via any medium is strictly prohibited
 * Proprietary and confidential
 * Written by Putu Aditya <aditya@portalnesia.com>
 */

/// The product and the unit a scanned or typed code stands for, looked up on the device.
///
/// Ported from `finnesia-monorepo/packages/shared/src/pos/pos-code.ts` and, for the forms of a
/// barcode, `packages/shared/src/utils/barcode.ts`; the cases are the `find` part of the shared
/// `cart_units.json`.
library;

import 'package:pn_types/src/product.dart';

/// What a code stands for. [unitFactor] is how many of the product's own unit one [unitId] holds.
typedef CodeMatch = ({Product product, String unitId, num unitFactor});

final _thirteenDigits = RegExp(r'^[0-9]{13}$');

/// Whether the code is 13 digits ending in the right check digit.
bool isValidEan13(String code) {
  if (!_thirteenDigits.hasMatch(code)) return false;
  var sum = 0;
  for (var i = 0; i < 12; i++) {
    sum += int.parse(code[i]) * (i.isOdd ? 3 : 1);
  }
  return (10 - sum % 10) % 10 == int.parse(code[12]);
}

/// The forms of a code that name the same barcode, the given one first, trimmed and in lower case. A
/// UPC-A is the EAN-13 with a leading zero, and scanners differ in which of the two they send. Empty
/// for a blank code.
List<String> barcodeForms(String code) {
  final form = _lower(code);
  if (form.isEmpty) return const [];
  if (form.length == 12 && isValidEan13('0$form')) return [form, '0$form'];
  if (form.startsWith('0') && isValidEan13(form)) {
    return [form, form.substring(1)];
  }
  return [form];
}

String _lower(String? code) => (code ?? '').trim().toLowerCase();

// Null for a unit the product is not sold in.
num? _contentOf(Product product, String unitId) => unitId == product.unitId
    ? 1
    : product.units?.where((u) => u.unitId == unitId).firstOrNull?.quantity;

CodeMatch _own(Product product) =>
    (product: product, unitId: product.unitId, unitFactor: 1);

/// The product and unit [code] stands for, in the order the server looks
/// (`GET /products/by-code`): the barcodes, the barcode field of a product that has no row for that
/// code, then the SKU. The whole code has to match; null when nothing does.
CodeMatch? findByCode(List<Product> products, String code) {
  final forms = barcodeForms(code);
  if (forms.isEmpty) return null;
  for (final form in forms) {
    for (final product in products) {
      for (final b in product.barcodes ?? const <ProductBarcode>[]) {
        if (_lower(b.barcode) != form) continue;
        final content = _contentOf(product, b.unitId);
        if (content != null) {
          return (product: product, unitId: b.unitId, unitFactor: content);
        }
      }
    }
  }

  // Several products may share an old barcode; the server answers with the first by id.
  Product? twin;
  for (final p in products) {
    final old = _lower(p.barcode);
    if (!forms.contains(old)) continue;
    if (p.barcodes?.any((b) => _lower(b.barcode) == old) ?? false) continue;
    if (twin == null || p.id.compareTo(twin.id) < 0) twin = p;
  }
  if (twin != null) return _own(twin);

  final typed = code.trim();
  for (final sku in [typed, typed.toUpperCase(), typed.toLowerCase()]) {
    final hit = products.where((p) => p.sku == sku).firstOrNull;
    if (hit != null) return _own(hit);
  }
  final hit =
      products.where((p) => _lower(p.sku) == typed.toLowerCase()).firstOrNull;
  return hit == null ? null : _own(hit);
}
