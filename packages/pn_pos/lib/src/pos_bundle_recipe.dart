/*
 * Copyright (c) Portalnesia - All Rights Reserved
 * Unauthorized copying of this file, via any medium is strictly prohibited
 * Proprietary and confidential
 * Written by Putu Aditya <aditya@portalnesia.com>
 */

// Which lines of the till take numbers. The product list the till reads does not carry a bundle's
// recipe, so the serial sync carries, on every read, the products numbered now and every bundle
// reaching one, flattened to its numbered leaves by the server the way the checkout expands it.
// Kept with the numbers on the device, they are as fresh as the numbers are (the same rhythm:
// shift opened, after a sale, every five minutes) and work offline.
//
// Ported from `finnesia-monorepo/apps/web/src/components/pos/pos-bundle-recipe.ts`.

import 'package:freezed_annotation/freezed_annotation.dart';
import 'package:pn_types/src/pos_serial.dart';
import 'package:pn_types/src/product.dart';

import 'pos_addon.dart';
import 'pos_bundle_serial.dart';
import 'pos_cart.dart';
import 'pos_serial_cache.dart';

part 'pos_bundle_recipe.freezed.dart';

/// What the last serial sync said about products: their kind of number, and the bundles' numbered
/// leaves.
@freezed
abstract class SerialRecipes with _$SerialRecipes {
  const factory SerialRecipes({
    required Map<String, SerialTracking> tracking,
    required Map<String, List<BundleSerialComponent>> bundles,
  }) = _SerialRecipes;
}

/// The recipes the stored sync carries; null while none answered with them (nothing synced yet).
/// A product or component of a kind this build does not know is left out, as if not numbered.
SerialRecipes? serialRecipesOf(SerialCache? cache) {
  final products = cache?.products;
  if (products == null) return null;
  return SerialRecipes(
    tracking: {
      for (final p in products)
        if (p.serialTracking case final tracking?) p.productId: tracking,
    },
    bundles: {
      for (final b in cache?.bundles ?? const <POSSerialBundle>[])
        b.productId: [
          for (final c in b.components)
            if (c.serialTracking case final tracking?)
              BundleSerialComponent(
                productId: c.productId,
                name: c.name,
                tracking: tracking,
                perUnit: c.quantity,
              ),
        ],
    },
  );
}

/// The numbered components of a bundle as the last sync knows them (empty for none); null when
/// unknown.
List<BundleSerialComponent>? readBundleComponents(
  SerialRecipes? recipes,
  String productId,
) {
  if (recipes == null) return null;
  return recipes.bundles[productId] ?? const [];
}

/// The numbered components of a product: empty for anything but a bundle, the synced recipe when
/// there is one, otherwise (no sync answered yet) the recipe read through [fetchRecipe] (`GET
/// /products/:id` `bundle_components`), kept nowhere so the next tap asks again. Null when it
/// cannot be read (offline before the first sync).
Future<List<BundleSerialComponent>?> loadBundleComponents(
  SerialRecipes? recipes,
  Product product,
  Future<List<BundleRecipeRow>?> Function(String productId) fetchRecipe,
) async {
  if (product.type != ProductType.bundle) return const [];
  final known = readBundleComponents(recipes, product.id);
  if (known != null) return known;
  try {
    return bundleComponentsFromRecipe(await fetchRecipe(product.id));
  } on Object {
    // Offline or a failed call: the line still goes in, and the till says the recipe is unknown
    // (`serialBundleRecipeUnknown`).
    return null;
  }
}

bool _sameComponents(
  List<BundleSerialComponent> a,
  List<BundleSerialComponent> b,
) {
  if (a.length != b.length) return false;
  for (var i = 0; i < a.length; i++) {
    if (a[i] != b[i]) return false;
  }
  return true;
}

/// A held basket brought up to what the products carry now: each line's kind of number, and each
/// bundle's numbered components (the numbers of a component no longer in it are dropped). A line
/// whose product is no longer numbered keeps its numbers, which are then neither checked nor
/// sent. The same list (identical) when nothing changed.
List<CartLine> refreshHeldSerials(List<CartLine> lines, SerialRecipes recipes) {
  var changed = false;
  final next = <CartLine>[];
  for (final l in lines) {
    final refreshed = _refreshLine(l, recipes);
    if (!identical(refreshed, l)) changed = true;
    next.add(refreshed);
  }
  return changed ? next : lines;
}

CartLine _refreshLine(CartLine l, SerialRecipes recipes) {
  // An add-on is sold without numbers (`addMenuToCart`): bringing its kind of number back would
  // put the numbers in the checkout and mark a line no dialog can fill.
  if (isAddonLine(l)) return l;
  if (l.product.type == ProductType.bundle) {
    final comps =
        recipes.bundles[l.product.id] ?? const <BundleSerialComponent>[];
    final current = l.bundleComponents;
    if (current != null && _sameComponents(current, comps)) return l;
    final keep = {for (final c in comps) c.productId};
    final serials = l.componentSerials;
    return l.copyWith(
      bundleComponents: comps,
      componentSerials: serials == null
          ? null
          : {
              for (final e in serials.entries)
                if (keep.contains(e.key)) e.key: e.value,
            },
    );
  }
  final tracking = recipes.tracking[l.product.id];
  if (l.product.serialTracking == tracking) return l;
  return l.copyWith(product: l.product.copyWith(serialTracking: tracking));
}

/// The lines of one bundle that have no components yet, given them; an add-on takes no numbers, so
/// it gets none. The same list (identical) when none changed.
List<CartLine> attachBundleComponents(
  List<CartLine> lines,
  String productId,
  List<BundleSerialComponent> components,
) {
  var changed = false;
  final next = <CartLine>[];
  for (final l in lines) {
    if (l.product.id != productId ||
        l.bundleComponents != null ||
        isAddonLine(l)) {
      next.add(l);
      continue;
    }
    changed = true;
    next.add(l.copyWith(bundleComponents: components));
  }
  return changed ? next : lines;
}
