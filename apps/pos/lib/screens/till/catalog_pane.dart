/*
 * Copyright (c) Portalnesia - All Rights Reserved
 * Unauthorized copying of this file, via any medium is strictly prohibited
 * Proprietary and confidential
 * Written by Putu Aditya <aditya@portalnesia.com>
 */

import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:pn_pos/src/format.dart';
import 'package:pn_pos/src/pos_promotion.dart';
import 'package:pn_pos/src/pos_variant.dart';
import 'package:pn_types/src/file_ref.dart';
import 'package:pn_types/src/product.dart';
import 'package:pn_ui/src/theme/app_theme.dart';
import 'package:pn_ui/src/theme/palette.dart';
import 'package:pn_ui/src/theme/tokens.dart';
import 'package:pn_ui/src/widgets/money_text.dart';
import 'package:pn_ui/src/widgets/state_view.dart';
import 'package:pos/l10n/app_localizations.dart';
import 'package:pos/preferences/app_preferences.dart';
import 'package:pos/state/loadable.dart';
import 'package:pos/till/catalog_controller.dart';

/// The categories and the products: a grid of cards, or one row per product.
///
/// A grid by default: a cashier picks goods hundreds of times a shift, and the same product
/// sits in the same place every time, which is a muscle memory a scrolling list cannot give.
/// The list is the same goods in the same order, for a catalogue too big to scan as tiles.
///
/// It listens to the catalogue's own parts and not to the cart, so adding an item does not
/// rebuild it (`plan/ui/README.md` §3.2). [viewMode] is a value, not a listenable: the till
/// screen rebuilds this pane when the cashier toggles it.
class CatalogPane extends StatelessWidget {
  const CatalogPane({
    super.key,
    required this.catalog,
    required this.onPick,
    required this.viewMode,
    this.onCreateProduct,
    this.serverBase,
    this.pricing,
    this.stripAction,
  });

  final CatalogController catalog;
  final ValueChanged<Product> onPick;

  /// Drawn at the end of the category strip, outside what scrolls. For a narrow screen, where
  /// the row of the search field has no room for it.
  final Widget? stripAction;

  /// How the products are drawn: cards in a grid, or rows in a list.
  final ProductViewMode viewMode;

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
      if (stripAction case final action?)
        Row(
          children: [
            Expanded(child: _CategoryStrip(catalog: catalog)),
            Padding(
              padding: const EdgeInsets.only(left: 8, right: 12),
              child: action,
            ),
          ],
        )
      else
        _CategoryStrip(catalog: catalog),
      Expanded(
        child: _Grid(
          catalog: catalog,
          onPick: onPick,
          onCreateProduct: onCreateProduct,
          serverBase: serverBase,
          pricing: pricing,
          viewMode: viewMode,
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

/// The products area: cards or rows, under the category strip. Named for the default mode;
/// it owns both, because the stock, the pricing and the paging are the same either way.
class _Grid extends StatelessWidget {
  const _Grid({
    required this.catalog,
    required this.onPick,
    required this.onCreateProduct,
    required this.serverBase,
    required this.pricing,
    required this.viewMode,
  });

  final CatalogController catalog;
  final ValueChanged<Product> onPick;
  final ValueChanged<String>? onCreateProduct;
  final String? serverBase;
  final ValueListenable<PriceCartContext?>? pricing;
  final ProductViewMode viewMode;

  @override
  Widget build(BuildContext context) {
    final l10n = L10n.of(context);
    return ListenableBuilder(
      listenable: Listenable.merge([catalog.products, catalog.stock]),
      builder: (context, _) {
        return switch (catalog.products.state) {
          // A placeholder in the shape about to arrive: muted blocks where the cards (or
          // rows) will be, so the screen settling does not jump. Plain boxes, no animation:
          // the generic loading state is a spinner, and a spinner the size of the catalogue
          // tells the cashier nothing about what is coming.
          Loading() => Semantics(
            label: l10n.commonLoading,
            child: _skeleton(context),
          ),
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

  /// Boxes in the muted colour of the photo fallback, sized like what is coming: tiles for
  /// the grid, full-width bars for the list. Keyed, so a test can tell the two apart.
  Widget _skeleton(BuildContext context) {
    final pn = context.pn;
    final muted = pn.surfaceMuted;
    return switch (viewMode) {
      ProductViewMode.grid => GridView.builder(
        key: const Key('product-grid-skeleton'),
        padding: const EdgeInsets.all(12),
        gridDelegate: const SliverGridDelegateWithMaxCrossAxisExtent(
          maxCrossAxisExtent: 190,
          mainAxisExtent: 240,
          mainAxisSpacing: 8,
          crossAxisSpacing: 8,
        ),
        itemCount: 12,
        itemBuilder: (context, _) => ClipRRect(
          borderRadius: BorderRadius.circular(PnRadius.surface),
          child: ColoredBox(color: muted),
        ),
      ),
      ProductViewMode.list => ListView.builder(
        key: const Key('product-list-skeleton'),
        padding: const EdgeInsets.all(12),
        itemCount: 12,
        itemBuilder: (context, _) => Padding(
          padding: const EdgeInsets.only(bottom: 8),
          child: ClipRRect(
            borderRadius: BorderRadius.circular(PnRadius.surface),
            child: ColoredBox(color: muted, child: const SizedBox(height: 64)),
          ),
        ),
      ),
    };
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
          // Missing from the copy on the device does not mean the shop has no such product.
          final create = catalog.productsFromCopy ? null : onCreateProduct;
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
        ? _draw(products, stock, const {})
        : ValueListenableBuilder<PriceCartContext?>(
            valueListenable: pricing,
            // Priced once per build of the page, with one index of the rows, not per card.
            builder: (context, ctx, _) => _draw(
              products,
              stock,
              ctx == null
                  ? const {}
                  : productUnitPrices(sellableRows(products), ctx),
            ),
          );
  }

  /// The products in the mode the cashier picked. The stock and the prices are computed the
  /// same either way; only the drawing differs.
  Widget _draw(
    List<Product> products,
    Map<String, num>? stock,
    Map<String, num> prices,
  ) => switch (viewMode) {
    ProductViewMode.grid => _grid(products, stock, prices),
    ProductViewMode.list => _list(products, stock, prices),
  };

  /// What the tile of [product] shows, a card of variants or one product alike: the price a line of
  /// one would take ([prices], else the selling price), and the selling price it is compared with.
  static ({VariantCard card, num basePrice}) _tile(
    Product product,
    Map<String, num>? stock,
    Map<String, num> prices,
  ) {
    num sellPrice(Product p) => p.sellPrice ?? 0;
    return (
      card: variantCard(product, (p) => prices[p.id] ?? sellPrice(p), stock),
      basePrice: variantCard(product, sellPrice).price,
    );
  }

  /// Near the end of either drawing, ask for the next page. The controller ignores it when
  /// there is none, or one is already on its way.
  Widget _paged(Widget child) => NotificationListener<ScrollNotification>(
    onNotification: (notification) {
      if (notification.metrics.extentAfter < 600) catalog.loadMore();
      return false;
    },
    child: child,
  );

  Widget _grid(
    List<Product> products,
    Map<String, num>? stock,
    Map<String, num> prices,
  ) {
    return _paged(
      GridView.builder(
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
        itemBuilder: (context, i) {
          final (:card, :basePrice) = _tile(products[i], stock, prices);
          return ProductCard(
            card: card,
            basePrice: basePrice,
            onPick: () => onPick(products[i]),
            serverBase: serverBase,
          );
        },
      ),
    );
  }

  Widget _list(
    List<Product> products,
    Map<String, num>? stock,
    Map<String, num> prices,
  ) {
    return _paged(
      ListView.builder(
        padding: const EdgeInsets.all(12),
        itemCount: products.length,
        itemBuilder: (context, i) {
          final (:card, :basePrice) = _tile(products[i], stock, prices);
          return Padding(
            padding: const EdgeInsets.only(bottom: 8),
            child: ProductRow(
              card: card,
              basePrice: basePrice,
              onPick: () => onPick(products[i]),
              serverBase: serverBase,
            ),
          );
        },
      ),
    );
  }
}

/// One product, or one group of variants: its name, its price, and what is left of it when it is
/// counted.
class ProductCard extends StatelessWidget {
  const ProductCard({
    super.key,
    required this.card,
    required this.basePrice,
    required this.onPick,
    this.serverBase,
  });

  /// What is shown. Its price is what one of it costs the cart's customer on the cart's channel;
  /// its quantity is null when there is nothing to say of the stock.
  final VariantCard card;

  /// The selling price, struck through when it is not the price shown.
  final num basePrice;

  /// The paired server the photo's signed path is resolved against ([FileRef.renderableUrlOn]).
  final String? serverBase;

  final VoidCallback onPick;

  @override
  Widget build(BuildContext context) {
    final l10n = L10n.of(context);
    final theme = Theme.of(context).textTheme;
    final pn = context.pn;
    final badge = _stockBadge(card.quantity, l10n);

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
        onTap: onPick,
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
                child: AspectRatio(
                  aspectRatio: 1,
                  child: _productPhoto(card.image, serverBase, pn),
                ),
              ),
              // Small on purpose: every pixel of gap here is a pixel the name and the price do
              // not get.
              const SizedBox(height: 4),
              Row(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Expanded(
                    child: Text(
                      card.name,
                      // Two lines and no more: the name must not push the price off the tile.
                      maxLines: 2,
                      overflow: TextOverflow.ellipsis,
                      style: theme.titleSmall,
                    ),
                  ),
                  if (badge != null) ...[
                    const SizedBox(width: 6),
                    Text(
                      badge.label,
                      style: theme.labelMedium!.copyWith(
                        // The word carries the meaning; the colour only helps.
                        color: badge.out ? pn.errorText : pn.inkMuted,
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
                child: _productPrice(
                  card: card,
                  basePrice: basePrice,
                  l10n: l10n,
                  theme: theme,
                  pn: pn,
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

/// The price a line of one would take, and the selling price struck through before it when the
/// two differ, as the web grid does. Both in the one row the price already had: the tile keeps
/// its 240, and the struck price is small and muted so the price charged is what is read. Shared
/// by the card and the row, so the two drawings cannot disagree about what a product costs.
///
/// Variants that do not all cost the same say "mulai" before the lowest price.
Widget _productPrice({
  required VariantCard card,
  required num basePrice,
  required L10n l10n,
  required TextTheme theme,
  required PnPalette pn,
}) {
  final charged = MoneyText(
    formatCurrency(card.price),
    style: theme.titleMedium,
  );
  if (card.price == basePrice && !card.priceVaries) return charged;
  return Row(
    mainAxisSize: MainAxisSize.min,
    crossAxisAlignment: CrossAxisAlignment.baseline,
    textBaseline: TextBaseline.alphabetic,
    children: [
      if (card.price != basePrice) ...[
        Semantics(
          label: l10n.tillGridBasePrice,
          child: Text(
            formatCurrency(basePrice),
            maxLines: 1,
            style: theme.bodySmall!.copyWith(
              color: pn.inkMuted,
              decoration: TextDecoration.lineThrough,
            ),
          ),
        ),
        const SizedBox(width: 6),
      ],
      if (card.priceVaries) ...[
        Text(
          l10n.tillGridPriceFrom,
          maxLines: 1,
          style: theme.bodySmall!.copyWith(color: pn.inkMuted),
        ),
        const SizedBox(width: 4),
      ],
      charged,
    ],
  );
}

/// The product's own photo, or an icon in its place.
///
/// Most products in a small shop have no photo at all, and a catalogue where four tiles in
/// five are an empty square is worse than one that says "no picture" once, the same way
/// everywhere. The web app draws a `Package` icon here (`pos-product-grid.tsx:185-196`).
Widget _productPhoto(FileRef? image, String? serverBase, PnPalette pn) {
  final fallback = ColoredBox(
    color: pn.surfaceMuted,
    child: Center(
      child: Icon(Icons.inventory_2_outlined, size: 32, color: pn.inkMuted),
    ),
  );
  final url = image?.renderableUrlOn(serverBase);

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

/// What the stock badge says, when there is one. Only counted goods have one: INVENTORY
/// always does, and a BUNDLE only once the API has computed a quantity for it. A service
/// shows nothing at all, and so does every product while the stock has not been read
/// ([variantCard]).
({String label, bool out})? _stockBadge(num? quantity, L10n l10n) =>
    quantity == null
    ? null
    : (
        label: quantity <= 0 ? l10n.tillOutOfStock : '$quantity',
        out: quantity <= 0,
      );

/// One product as a row: a small photo, the name, what is left of it, and its price. The list
/// twin of [ProductCard], with the same parameters and the same behaviour: the whole row is
/// the tap target, and it picks the product the card would.
class ProductRow extends StatelessWidget {
  const ProductRow({
    super.key,
    required this.card,
    required this.basePrice,
    required this.onPick,
    this.serverBase,
  });

  /// What is shown. Its price is what one of it costs the cart's customer on the cart's channel;
  /// its quantity is null when there is nothing to say of the stock.
  final VariantCard card;

  /// The selling price, struck through when it is not the price shown.
  final num basePrice;

  /// The paired server the photo's signed path is resolved against ([FileRef.renderableUrlOn]).
  final String? serverBase;

  final VoidCallback onPick;

  @override
  Widget build(BuildContext context) {
    final l10n = L10n.of(context);
    final theme = Theme.of(context).textTheme;
    final pn = context.pn;
    final badge = _stockBadge(card.quantity, l10n);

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
        onTap: onPick,
        // At least the thumbnail and its padding, and taller when large text needs it.
        child: ConstrainedBox(
          constraints: const BoxConstraints(minHeight: 64),
          child: Padding(
            padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 8),
            child: LayoutBuilder(
              builder: (context, box) => Row(
                children: [
                  SizedBox.square(
                    dimension: 48,
                    child: ClipRRect(
                      borderRadius: BorderRadius.circular(PnRadius.control),
                      child: _productPhoto(card.image, serverBase, pn),
                    ),
                  ),
                  const SizedBox(width: 12),
                  Expanded(
                    child: Column(
                      mainAxisSize: MainAxisSize.min,
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          card.name,
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                          style: theme.titleSmall,
                        ),
                        if (badge != null)
                          Text(
                            badge.label,
                            style: theme.labelMedium!.copyWith(
                              color: badge.out ? pn.errorText : pn.inkMuted,
                            ),
                          ),
                      ],
                    ),
                  ),
                  const SizedBox(width: 12),
                  // As wide as the price is, so it ends at the row's edge and the name has the
                  // rest. Past half of what the photo leaves it scales down rather than
                  // overflow, as the card does: a price in millions at a large text size is
                  // still a price.
                  ConstrainedBox(
                    constraints: BoxConstraints(
                      maxWidth: (box.maxWidth - 48 - 2 * 12) / 2,
                    ),
                    child: FittedBox(
                      fit: BoxFit.scaleDown,
                      alignment: Alignment.centerRight,
                      child: _productPrice(
                        card: card,
                        basePrice: basePrice,
                        l10n: l10n,
                        theme: theme,
                        pn: pn,
                      ),
                    ),
                  ),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }
}
