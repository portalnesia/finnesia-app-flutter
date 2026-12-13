/*
 * Copyright (c) Portalnesia - All Rights Reserved
 * Unauthorized copying of this file, via any medium is strictly prohibited
 * Proprietary and confidential
 * Written by Putu Aditya <aditya@portalnesia.com>
 */

import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:pn_pos/src/format.dart';
import 'package:pn_pos/src/pos_product_stock.dart';
import 'package:pn_pos/src/pos_promotion.dart';
import 'package:pn_types/src/product.dart';
import 'package:pn_ui/src/theme/app_theme.dart';
import 'package:pn_ui/src/theme/palette.dart';
import 'package:pn_ui/src/theme/tokens.dart';
import 'package:pn_ui/src/widgets/money_text.dart';
import 'package:pn_ui/src/widgets/state_view.dart';
import 'package:pos/l10n/app_localizations.dart';
import 'package:pos/state/loadable.dart';
import 'package:pos/till/catalog_controller.dart';

/// The categories and the products, as a grid.
///
/// A grid and not a list: a cashier picks goods hundreds of times a shift, and the same product
/// sits in the same place every time, which is a muscle memory a scrolling list cannot give.
///
/// It listens to the catalogue's own parts and not to the cart, so adding an item does not
/// rebuild it (`plan/ui/README.md` §3.2).
class CatalogPane extends StatelessWidget {
  const CatalogPane({
    super.key,
    required this.catalog,
    required this.onPick,
    this.onCreateProduct,
    this.serverBase,
    this.pricing,
  });

  final CatalogController catalog;
  final ValueChanged<Product> onPick;

  /// What the cards are priced for: the day, the customer and the channel of the cart
  /// (`CartController.gridPricing`). It changes only when one of those does, not when a line is
  /// added, so the grid still does not follow the cart. Null, or a null value, shows the selling
  /// price.
  final ValueListenable<PriceCartContext?>? pricing;

  /// The server this device is paired with: product photos come signed as `/static/...` paths,
  /// which the web loads from its own origin and the till from here.
  final String? serverBase;

  /// Offered when a search finds nothing, with what was typed as the new product's name. Null for
  /// anyone without the permission to add products from the till.
  final ValueChanged<String>? onCreateProduct;

  @override
  Widget build(BuildContext context) => Column(
    children: [
      _CategoryStrip(catalog: catalog),
      Expanded(
        child: _Grid(
          catalog: catalog,
          onPick: onPick,
          onCreateProduct: onCreateProduct,
          serverBase: serverBase,
          pricing: pricing,
        ),
      ),
    ],
  );
}

/// A horizontal strip rather than a select: a shop's categories are few and reached for
/// constantly, and a dropdown hides them behind an extra tap.
class _CategoryStrip extends StatelessWidget {
  const _CategoryStrip({required this.catalog});

  final CatalogController catalog;

  @override
  Widget build(BuildContext context) {
    final l10n = L10n.of(context);
    return ListenableBuilder(
      listenable: Listenable.merge([catalog, catalog.categories]),
      builder: (context, _) {
        // Categories that could not be read leave "all" alone rather than an error strip: the
        // grid is the point of the screen, and it still works without them.
        final categories = switch (catalog.categories.state) {
          Ready(:final data) => data,
          _ => const [],
        };
        return SizedBox(
          height: PnTouch.min + 8,
          child: ListView(
            scrollDirection: Axis.horizontal,
            padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 4),
            children: [
              _Chip(
                label: l10n.tillCategoryAll,
                selected: catalog.categoryId == null,
                onSelected: () => catalog.selectCategory(null),
              ),
              for (final category in categories)
                _Chip(
                  label: category.name,
                  selected: catalog.categoryId == category.id,
                  onSelected: () => catalog.selectCategory(category.id),
                ),
            ],
          ),
        );
      },
    );
  }
}

class _Chip extends StatelessWidget {
  const _Chip({
    required this.label,
    required this.selected,
    required this.onSelected,
  });

  final String label;
  final bool selected;
  final VoidCallback onSelected;

  @override
  Widget build(BuildContext context) {
    final pn = context.pn;
    return Padding(
      padding: const EdgeInsets.only(right: 8),
      child: ChoiceChip(
        label: Text(label),
        selected: selected,
        showCheckmark: false,
        // The one amber on this screen besides nothing else: the chosen category. Not a pill.
        selectedColor: pn.accent,
        labelStyle: TextStyle(color: selected ? pn.onAccent : pn.ink),
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(PnRadius.control),
          side: BorderSide(color: selected ? pn.accent : pn.outline),
        ),
        onSelected: (_) => onSelected(),
      ),
    );
  }
}

class _Grid extends StatelessWidget {
  const _Grid({
    required this.catalog,
    required this.onPick,
    required this.onCreateProduct,
    required this.serverBase,
    required this.pricing,
  });

  final CatalogController catalog;
  final ValueChanged<Product> onPick;
  final ValueChanged<String>? onCreateProduct;
  final String? serverBase;
  final ValueListenable<PriceCartContext?>? pricing;

  @override
  Widget build(BuildContext context) {
    final l10n = L10n.of(context);
    return ListenableBuilder(
      listenable: Listenable.merge([catalog.products, catalog.stock]),
      builder: (context, _) {
        return switch (catalog.products.state) {
          Loading() => StateView.loading(label: l10n.commonLoading),
          // A failed catalogue is not "no products": that would read to a cashier as "we do not
          // sell this", and on a tablet that decides whether they call someone. The server's own
          // sentence when it refused; this screen's when nobody answered.
          Failed(:final error) => StateView(
            title: failedReadText(error, l10n.tillCatalogLoadFailed),
            actionLabel: l10n.commonRetry,
            onAction: catalog.products.load,
          ),
          Ready() => _products(context, l10n),
        };
      },
    );
  }

  Widget _products(BuildContext context, L10n l10n) {
    final products = catalog.sellable;
    if (products.isEmpty) {
      // The miss is where the shortcut belongs: the cashier just typed the name of the product
      // the customer is holding, so that text becomes the new product's name. Listens to the
      // catalogue here only, so typing does not rebuild a grid full of cards.
      return ListenableBuilder(
        listenable: catalog,
        builder: (context, _) {
          final searched = catalog.search.trim();
          final create = onCreateProduct;
          final canCreate = create != null && searched.isNotEmpty;
          return StateView(
            title: l10n.tillNoProducts,
            description: l10n.tillNoProductsDesc,
            actionLabel: canCreate ? l10n.quickProductAddNamed(searched) : null,
            onAction: canCreate ? () => create(searched) : null,
          );
        },
      );
    }
    // Null when the stock could not be read (or has not been yet): the cards then say nothing of
    // it, because "Habis" for goods that are on the shelf sends customers away.
    final stock = switch (catalog.stock.state) {
      Ready(:final data) => data,
      _ => null,
    };

    final pricing = this.pricing;
    return pricing == null
        ? _grid(products, stock, const {})
        : ValueListenableBuilder<PriceCartContext?>(
            valueListenable: pricing,
            // Priced once per build of the page, with one index of the rows, not per card.
            builder: (context, ctx, _) => _grid(
              products,
              stock,
              ctx == null ? const {} : productUnitPrices(products, ctx),
            ),
          );
  }

  Widget _grid(
    List<Product> products,
    Map<String, num>? stock,
    Map<String, num> prices,
  ) {
    return NotificationListener<ScrollNotification>(
      onNotification: (notification) {
        // Near the end, ask for the next page. The controller ignores it when there is none, or
        // one is already on its way.
        if (notification.metrics.extentAfter < 600) catalog.loadMore();
        return false;
      },
      child: GridView.builder(
        padding: const EdgeInsets.all(12),
        gridDelegate: const SliverGridDelegateWithMaxCrossAxisExtent(
          maxCrossAxisExtent: 190,
          // A tile is photo + name + price, not name + price. 240 is the smallest multiple of 8
          // that holds a square photo across a five-column catalogue (816 wide, tile 156.8,
          // minus the card's own padding 10: photo 137) plus a footer that still fits at a
          // text scale of 1.3. Rounded down, the price row would be cut off.
          mainAxisExtent: 240,
          mainAxisSpacing: 8,
          crossAxisSpacing: 8,
        ),
        itemCount: products.length,
        itemBuilder: (context, i) => ProductCard(
          product: products[i],
          stockKnown: stock != null,
          stock: stock?[products[i].id],
          onPick: onPick,
          serverBase: serverBase,
          price: prices[products[i].id],
        ),
      ),
    );
  }
}

/// One product: its name, its price, and what is left of it when it is counted.
class ProductCard extends StatelessWidget {
  const ProductCard({
    super.key,
    required this.product,
    required this.stockKnown,
    required this.stock,
    required this.onPick,
    this.serverBase,
    this.price,
  });

  final Product product;

  /// What one of it costs the cart's customer on the cart's channel. Absent, the selling price.
  final num? price;

  /// The paired server the photo's signed path is resolved against ([FileRef.renderableUrlOn]).
  final String? serverBase;

  /// Whether the stock was read at all. Without it there is no badge, not a badge saying zero.
  final bool stockKnown;

  /// The quantity on hand. Null with [stockKnown] means the product has no entry, which for
  /// counted goods is zero.
  final num? stock;
  final ValueChanged<Product> onPick;

  @override
  Widget build(BuildContext context) {
    final l10n = L10n.of(context);
    final theme = Theme.of(context).textTheme;
    final pn = context.pn;
    final type = product.type;
    // Only counted goods show a badge: INVENTORY always does, and a BUNDLE only once the API has
    // computed a quantity for it. A service shows nothing at all.
    final quantity = type == null || !stockKnown
        ? null
        : resolveProductStockBadge(type, stock).quantity;

    return Material(
      color: pn.surface,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(PnRadius.surface),
        side: BorderSide(color: pn.border),
      ),
      child: InkWell(
        customBorder: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(PnRadius.surface),
        ),
        onTap: () => onPick(product),
        child: Padding(
          padding: const EdgeInsets.all(10),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              // Square, but the first thing to give way: the tile's height is fixed and a
              // two-line name at text 1.3 plus a price can need more than the rest of the tile
              // has left. `Flexible` loose lets the photo shrink to whatever square fits, and
              // the weight against the `Spacer` below means the leftover goes to the gap, not
              // to the photo, so the price stays at the bottom of the tile.
              Flexible(
                flex: 100,
                child: AspectRatio(aspectRatio: 1, child: _photo(context, pn)),
              ),
              // Small on purpose: every pixel of gap here is a pixel the name and the price do
              // not get.
              const SizedBox(height: 4),
              Row(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Expanded(
                    child: Text(
                      product.name,
                      // Two lines and no more: the name must not push the price off the tile.
                      maxLines: 2,
                      overflow: TextOverflow.ellipsis,
                      style: theme.titleSmall,
                    ),
                  ),
                  if (quantity != null) ...[
                    const SizedBox(width: 6),
                    Text(
                      quantity <= 0 ? l10n.tillOutOfStock : '$quantity',
                      style: theme.labelMedium!.copyWith(
                        // The word carries the meaning; the colour only helps.
                        color: quantity <= 0 ? pn.errorText : pn.inkMuted,
                      ),
                    ),
                  ],
                ],
              ),
              const Spacer(),
              // Scale down rather than overflow: a price in millions at a large text size is
              // still a price, and losing it costs the cashier the tile
              // (`till_screen.dart:584-585` does the same for the total).
              FittedBox(
                fit: BoxFit.scaleDown,
                alignment: Alignment.centerLeft,
                child: _price(l10n, theme, pn),
              ),
            ],
          ),
        ),
      ),
    );
  }

  /// The price a line of one would take, and the selling price struck through before it when the
  /// two differ, as the web grid does. Both in the one row the price already had: the tile keeps
  /// its 240, and the struck price is small and muted so the price charged is what is read.
  Widget _price(L10n l10n, TextTheme theme, PnPalette pn) {
    final sellPrice = product.sellPrice ?? 0;
    final shown = price ?? sellPrice;
    final charged = MoneyText(formatCurrency(shown), style: theme.titleMedium);
    if (shown == sellPrice) return charged;
    return Row(
      mainAxisSize: MainAxisSize.min,
      crossAxisAlignment: CrossAxisAlignment.baseline,
      textBaseline: TextBaseline.alphabetic,
      children: [
        Semantics(
          label: l10n.tillGridBasePrice,
          child: Text(
            formatCurrency(sellPrice),
            maxLines: 1,
            style: theme.bodySmall!.copyWith(
              color: pn.inkMuted,
              decoration: TextDecoration.lineThrough,
            ),
          ),
        ),
        const SizedBox(width: 6),
        charged,
      ],
    );
  }

  /// The product's own photo, or an icon in its place.
  ///
  /// Most products in a small shop have no photo at all, and a catalogue where four tiles in
  /// five are an empty square is worse than one that says "no picture" once, the same way
  /// everywhere. The web app draws a `Package` icon here (`pos-product-grid.tsx:185-196`).
  Widget _photo(BuildContext context, PnPalette pn) {
    final fallback = ColoredBox(
      color: pn.surfaceMuted,
      child: Center(
        child: Icon(Icons.inventory_2_outlined, size: 32, color: pn.inkMuted),
      ),
    );
    final url = product.image?.renderableUrlOn(serverBase);

    // `cover`, not `contain`: a product photo of any ratio fills the square and loses its edges,
    // rather than the goods shrinking to a stamp in the middle of an empty tile.
    return url == null
        ? fallback
        : Image.network(
            url,
            fit: BoxFit.cover,
            // The same icon, so a photo that cannot be fetched leaves the grid the way it was
            // drawn rather than with a hole in it.
            errorBuilder: (_, _, _) => fallback,
          );
  }
}
