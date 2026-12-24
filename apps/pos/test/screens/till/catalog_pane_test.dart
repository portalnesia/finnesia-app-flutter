/*
 * Copyright (c) Portalnesia - All Rights Reserved
 * Unauthorized copying of this file, via any medium is strictly prohibited
 * Proprietary and confidential
 * Written by Putu Aditya <aditya@portalnesia.com>
 */

import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:pn_pos/src/pos_promotion.dart';
import 'package:pn_pos/src/pos_variant.dart';
import 'package:pn_types/src/api/client.dart';
import 'package:pn_types/src/api/transport.dart';
import 'package:pn_types/src/file_ref.dart';
import 'package:pn_types/src/native/analytics_fake.dart';
import 'package:pn_types/src/pos_promotion.dart';
import 'package:pn_types/src/product.dart';
import 'package:pn_ui/src/theme/app_theme.dart';
import 'package:pn_ui/src/theme/tokens.dart';
import 'package:pos/l10n/app_localizations.dart';
import 'package:pos/preferences/app_preferences.dart';
import 'package:pos/screens/till/catalog_pane.dart';
import 'package:pos/till/catalog_controller.dart';

import '../../support/app_harness.dart';
import '../../support/menu_options.dart' show coffeeSizes;

// The catalogue tile. A cashier picks goods hundreds of times a shift, so what the tile does
// with a photo that is not there, with a photo that is wide, and with a long name at a large
// text size is what these tests are about: a tile that overflows puts a yellow stripe across
// the grid the cashier is reaching into.

const attached = FileRef(
  id: 'f1',
  name: 'teh.png',
  status: 'attached',
  url: 'https://cdn.example.com/teh.png',
);

final l10n = lookupL10n(const Locale('id'));

/// The tile's own box: 156.8 wide at a five-column 816px catalogue, 240 tall.
const tile = Size(156.8, 240);

Product product({
  String name = 'Teh Botol Sosro 450ml',
  FileRef? image,
  num sellPrice = 15000,
  ProductType type = ProductType.inventory,
}) => Product(
  id: 'p1',
  name: name,
  unitId: 'u1',
  sellPrice: sellPrice,
  image: image,
  type: type,
);

/// A transport that answers nothing: the pane tests drive the controller's loaded state
/// directly, so no request is ever made.
class _NeverTransport implements ApiTransport {
  @override
  Future<TransportResponse> send(TransportRequest request) =>
      throw StateError('no request expected');
}

CatalogController catalogWith(List<Product> items) {
  final catalog = CatalogController(
    client: ApiClient(transport: _NeverTransport(), language: () => 'id'),
    outletId: 'out_1',
    analytics: FakeAnalytics(),
  );
  catalog.products.seed(items);
  catalog.stock.seed(const {'p1': 5});
  return catalog;
}

/// What the pane works out for [p], priced at [price] when the cart gives one.
VariantCard cardOf(Product p, Map<String, num>? stock, num? price) =>
    variantCard(p, (p) => price ?? p.sellPrice ?? 0, stock);

Future<void> pumpRow(
  WidgetTester tester,
  Product p, {
  required ValueChanged<Product> onPick,
  bool stockKnown = true,
  num? stock = 5,
  double textScale = 1,
  num? price,
  double width = 600,
}) async {
  await tester.pumpWidget(
    harness(
      Center(
        child: SizedBox(
          width: width,
          child: ProductRow(
            card: cardOf(p, stockKnown ? {'p1': ?stock} : null, price),
            basePrice: p.sellPrice ?? 0,
            onPick: () => onPick(p),
          ),
        ),
      ),
      textScale: textScale,
    ),
  );
  await tester.pump();
}

Future<void> pumpCard(
  WidgetTester tester,
  Product p, {
  double textScale = 1,
  Size size = tile,
  String? serverBase,
  num? price,
}) async {
  await tester.pumpWidget(
    harness(
      Center(
        child: SizedBox(
          width: size.width,
          height: size.height,
          child: ProductCard(
            card: cardOf(p, null, price),
            basePrice: p.sellPrice ?? 0,
            onPick: () {},
            serverBase: serverBase,
          ),
        ),
      ),
      textScale: textScale,
    ),
  );
  await tester.pump();
}

Finder get photo => find.byWidgetPredicate(
  (widget) => widget is AspectRatio && widget.aspectRatio == 1,
  description: 'the square product photo',
);

void main() {
  group('ProductCard photo', () {
    testWidgets('is a square filling the tile width', (tester) async {
      await pumpCard(tester, product(image: attached));

      expect(photo, findsOneWidget);
      expect(tester.getSize(photo), const Size(136.8, 136.8));
    });

    // `cover`, not `contain`: a product photo of any ratio fills the box and loses its edges,
    // rather than shrinking the goods to a stamp in the middle of an empty tile.
    testWidgets('covers the square rather than fitting inside it', (
      tester,
    ) async {
      await pumpCard(tester, product(image: attached));

      expect(tester.widget<Image>(find.byType(Image)).fit, BoxFit.cover);
    });

    testWidgets('renders the file that is attached', (tester) async {
      await pumpCard(tester, product(image: attached));

      expect(
        tester.widget<Image>(find.byType(Image)).image,
        isA<NetworkImage>().having(
          (image) => image.url,
          'url',
          'https://cdn.example.com/teh.png',
        ),
      );
    });

    // What the API actually sends: a signed path that the web page loads from its own origin.
    // Handed to Image.network as it is, it fails, and the fallback icon hides the failure.
    testWidgets('loads a photo signed as a path from the paired server', (
      tester,
    ) async {
      await pumpCard(
        tester,
        product(
          image: const FileRef(
            id: 'f1',
            status: 'attached',
            url: '/static/p/teh.png?signature=s&expired=1',
          ),
        ),
        serverBase: 'https://erp.perusahaan.com',
      );

      expect(
        tester.widget<Image>(find.byType(Image)).image,
        isA<NetworkImage>().having(
          (image) => image.url,
          'url',
          'https://erp.perusahaan.com/static/p/teh.png?signature=s&expired=1',
        ),
      );
    });

    // No photo at all: the icon, not an empty hole where the product should be.
    testWidgets('falls back to an icon when the product has no image', (
      tester,
    ) async {
      await pumpCard(tester, product());

      expect(find.byType(Image), findsNothing);
      expect(find.byIcon(Icons.inventory_2_outlined), findsOneWidget);
      expect(photo, findsOneWidget);
    });

    // A file the API still holds in `detached` is not a photo yet, and fetching it would only
    // produce an error to catch.
    testWidgets('falls back to an icon when the image is not attached', (
      tester,
    ) async {
      await pumpCard(
        tester,
        product(
          image: const FileRef(
            id: 'f1',
            name: 'teh.png',
            status: 'detached',
            url: 'https://cdn.example.com/teh.png',
          ),
        ),
      );

      expect(find.byType(Image), findsNothing);
      expect(find.byIcon(Icons.inventory_2_outlined), findsOneWidget);
    });

    testWidgets('falls back to an icon when the image fails to load', (
      tester,
    ) async {
      await pumpCard(tester, product(image: attached));

      expect(find.byIcon(Icons.inventory_2_outlined), findsOneWidget);
    });
  });

  // SPEC §B.1: the card shows what a line of one would cost the customer on the cart's channel,
  // with the selling price struck through beside it when the two differ.
  group('ProductCard price', () {
    Finder struck() => find.byWidgetPredicate(
      (w) => w is Text && w.style?.decoration == TextDecoration.lineThrough,
      description: 'a struck-through price',
    );

    testWidgets('shows the price it is given and strikes the selling price', (
      tester,
    ) async {
      await pumpCard(tester, product(), price: 12000);

      expect(find.text('Rp 12.000'), findsOneWidget);
      expect(struck(), findsOneWidget);
      final base = tester.widget<Text>(struck());
      expect(base.data, 'Rp 15.000');
      final shown = tester.widget<Text>(find.text('Rp 12.000'));
      expect(base.style!.fontSize, lessThan(shown.style!.fontSize!));
      final context = tester.element(struck());
      expect(base.style!.color, context.pn.inkMuted);
    });

    testWidgets('names the struck price for a screen reader', (tester) async {
      final handle = tester.ensureSemantics();
      await pumpCard(tester, product(), price: 12000);

      expect(
        find.bySemanticsLabel(RegExp(l10n.tillGridBasePrice)),
        findsOneWidget,
      );
      handle.dispose();
    });

    testWidgets('strikes nothing when the price is the selling price', (
      tester,
    ) async {
      await pumpCard(tester, product(), price: 15000);

      expect(find.text('Rp 15.000'), findsOneWidget);
      expect(struck(), findsNothing);
    });

    testWidgets('shows the selling price when it is given none', (
      tester,
    ) async {
      await pumpCard(tester, product());

      expect(find.text('Rp 15.000'), findsOneWidget);
      expect(struck(), findsNothing);
    });

    testWidgets('fits a tile at text 1.3 with a price in millions', (
      tester,
    ) async {
      await pumpCard(
        tester,
        product(
          name: 'Teh Botol Sosro 450ml Kemasan Isi 6 Botol',
          image: attached,
          sellPrice: 15000000,
        ),
        price: 12500000,
        textScale: 1.3,
      );

      expect(tester.takeException(), isNull);
      expect(find.text('Rp 12.500.000'), findsOneWidget);
      expect(find.text('Rp 15.000.000'), findsOneWidget);
      final card = tester.getRect(find.byType(ProductCard));
      expect(
        tester.getRect(find.text('Rp 12.500.000')).right,
        lessThanOrEqualTo(card.right),
      );
    });
  });

  group('ProductCard fits its tile', () {
    // A name and a price that cannot both fit at 1.3 is the case the tile has to survive: a
    // cashier on a tablet with large system text is not an edge case.
    testWidgets('no overflow at text scale 1.3 with a long name', (
      tester,
    ) async {
      await pumpCard(
        tester,
        product(
          name: 'Teh Botol Sosro 450ml Kemasan C prevailing Isi 6 Botol',
          image: attached,
        ),
        textScale: 1.3,
      );

      expect(tester.takeException(), isNull);
    });

    testWidgets('no overflow at text scale 1.3 without a photo', (
      tester,
    ) async {
      await pumpCard(
        tester,
        product(name: 'Teh Botol Sosro 450ml Kemasan prevailing Isi 6 Botol'),
        textScale: 1.3,
      );

      expect(tester.takeException(), isNull);
    });

    // A price long enough that it cannot fit at 1.0 either: it shrinks rather than overflows.
    testWidgets('no overflow with a very large price', (tester) async {
      await pumpCard(
        tester,
        product(name: 'Paket组件', image: attached, sellPrice: 123456789),
        textScale: 1.3,
      );

      expect(tester.takeException(), isNull);
    });
  });

  group('ProductRow', () {
    testWidgets('shows name, thumbnail, stock badge and price', (tester) async {
      await pumpRow(tester, product(image: attached), onPick: (_) {});

      final name = tester.widget<Text>(find.text('Teh Botol Sosro 450ml'));
      expect(name.maxLines, 1);
      expect(find.byType(Image), findsOneWidget);
      expect(tester.getSize(find.byType(Image)), const Size(48, 48));
      expect(find.text('5'), findsOneWidget);
      expect(find.text('Rp 15.000'), findsOneWidget);
    });

    // The price sits at the right edge at every width, and the name has all the room it leaves.
    for (final width in const [336.0, 600.0, 816.0]) {
      testWidgets(
        'a ${width.round()} row keeps the price right and the name wide',
        (tester) async {
          await pumpRow(
            tester,
            product(
              name:
                  'Teh Botol Sosro 450ml Kemasan Isi 6 Botol panjang sekali '
                  'untuk satu baris yang lebar sekalipun tetap terpotong',
            ),
            onPick: (_) {},
            width: width,
          );
          final r = tester.getRect(find.byType(ProductRow));
          final price = tester.getRect(find.text('Rp 15.000'));
          final name = tester.getRect(find.textContaining('Teh Botol'));

          expect(r.right - price.right, moreOrLessEquals(10, epsilon: 0.5));
          expect(price.left - name.right, moreOrLessEquals(12, epsilon: 0.5));
        },
      );
    }

    testWidgets('a price too long for the row leaves the name half of it', (
      tester,
    ) async {
      await pumpRow(
        tester,
        product(name: 'Teh Botol Sosro 450ml Kemasan', sellPrice: 1500000000),
        onPick: (_) {},
        price: 1250000000,
        width: 336,
      );

      expect(tester.takeException(), isNull);
      expect(
        tester.getSize(find.textContaining('Teh Botol')).width,
        greaterThan(100),
      );
    });

    testWidgets('grows with the text instead of cutting it off', (
      tester,
    ) async {
      await pumpRow(tester, product(), onPick: (_) {});
      expect(tester.getSize(find.byType(ProductRow)).height, 64);

      await pumpRow(tester, product(), onPick: (_) {}, textScale: 2);
      expect(tester.takeException(), isNull);
      expect(tester.getSize(find.byType(ProductRow)).height, greaterThan(64));
    });

    testWidgets('tapping the row picks the product', (tester) async {
      final picked = <Product>[];
      final p = product();
      await pumpRow(tester, p, onPick: picked.add);

      await tester.tap(find.text('Teh Botol Sosro 450ml'));
      await tester.pump();

      expect(picked, [p]);
    });

    testWidgets(
      'without a photo the fallback icon shows and the row still picks',
      (tester) async {
        final picked = <Product>[];
        final p = product();
        await pumpRow(tester, p, onPick: picked.add);

        expect(find.byType(Image), findsNothing);
        expect(find.byIcon(Icons.inventory_2_outlined), findsOneWidget);

        await tester.tap(find.byIcon(Icons.inventory_2_outlined));
        await tester.pump();

        expect(picked, [p]);
      },
    );

    testWidgets('a promo price strikes the selling price, named for a reader', (
      tester,
    ) async {
      final handle = tester.ensureSemantics();
      await pumpRow(tester, product(), onPick: (_) {}, price: 12000);

      expect(find.text('Rp 12.000'), findsOneWidget);
      expect(find.text('Rp 15.000'), findsOneWidget);
      expect(
        find.bySemanticsLabel(RegExp(l10n.tillGridBasePrice)),
        findsOneWidget,
      );
      handle.dispose();
    });

    testWidgets('says nothing of stock when it was not read', (tester) async {
      await pumpRow(
        tester,
        product(),
        onPick: (_) {},
        stockKnown: false,
        stock: null,
      );

      expect(find.text('Habis'), findsNothing);
      expect(find.text('0'), findsNothing);
    });

    testWidgets('says Habis for a counted product with nothing left', (
      tester,
    ) async {
      await pumpRow(tester, product(), onPick: (_) {}, stock: 0);

      expect(find.text(l10n.tillOutOfStock), findsOneWidget);
    });

    testWidgets('no overflow at text 1.3 with a long name and a large price', (
      tester,
    ) async {
      await pumpRow(
        tester,
        product(
          name: 'Teh Botol Sosro 450ml Kemasan Isi 6 Botol prevailing panjang sekali',
          sellPrice: 15000000,
        ),
        onPick: (_) {},
        price: 12500000,
        textScale: 1.3,
      );

      expect(tester.takeException(), isNull);
      expect(find.text('Rp 12.500.000'), findsOneWidget);
    });
  });

  group('CatalogPane mode', () {
    Future<void> pumpPane(
      WidgetTester tester,
      ProductViewMode mode, {
      bool loading = false,
    }) async {
      await tester.pumpWidget(
        harness(
          // The category strip's chips need a Material ancestor, as the till's Scaffold gives.
          Scaffold(
            body: SizedBox(
              width: 800,
              height: 600,
              child: CatalogPane(
                catalog: loading
                    ? CatalogController(
                        client: ApiClient(
                          transport: _NeverTransport(),
                          language: () => 'id',
                        ),
                        outletId: 'out_1',
                        analytics: FakeAnalytics(),
                      )
                    : catalogWith([product()]),
                onPick: (_) {},
                viewMode: mode,
              ),
            ),
          ),
        ),
      );
      await tester.pump();
    }

    testWidgets('grid mode shows cards and no rows', (tester) async {
      await pumpPane(tester, ProductViewMode.grid);

      expect(find.byType(ProductCard), findsWidgets);
      expect(find.byType(ProductRow), findsNothing);
    });

    testWidgets('list mode shows rows and no cards', (tester) async {
      await pumpPane(tester, ProductViewMode.list);

      expect(find.byType(ProductRow), findsOneWidget);
      expect(find.byType(ProductCard), findsNothing);
    });

    testWidgets('loading in grid mode shows the grid skeleton', (tester) async {
      await pumpPane(tester, ProductViewMode.grid, loading: true);

      expect(find.byKey(const Key('product-grid-skeleton')), findsOneWidget);
      expect(find.byKey(const Key('product-list-skeleton')), findsNothing);
    });

    testWidgets('loading in list mode shows the list skeleton', (tester) async {
      await pumpPane(tester, ProductViewMode.list, loading: true);

      expect(find.byKey(const Key('product-list-skeleton')), findsOneWidget);
      expect(find.bySemanticsLabel(l10n.commonLoading), findsOneWidget);
      expect(find.byKey(const Key('product-grid-skeleton')), findsNothing);
    });
  });

  group('a card of variants', () {
    const largePhoto = FileRef(
      id: 'f2',
      status: 'attached',
      url: 'https://cdn.example.com/large.png',
    );
    final [small, large] = coffeeSizes.variants!;
    final row = coffeeSizes.copyWith(
      variants: [
        small,
        large.copyWith(image: largePhoto),
      ],
    );

    Future<List<Product>> pumpPane(
      WidgetTester tester,
      ProductViewMode mode,
      List<Product> items, {
      Map<String, num>? stock,
      PriceCartContext? pricing,
      double width = 800,
      double textScale = 1,
    }) async {
      final picked = <Product>[];
      final catalog = CatalogController(
        client: ApiClient(transport: _NeverTransport(), language: () => 'id'),
        outletId: 'out_1',
        analytics: FakeAnalytics(),
      )..products.seed(items);
      if (stock != null) catalog.stock.seed(stock);
      final prices = ValueNotifier(pricing);
      addTearDown(prices.dispose);
      await tester.pumpWidget(
        harness(
          Scaffold(
            body: SizedBox(
              width: width,
              height: 600,
              child: CatalogPane(
                catalog: catalog,
                onPick: picked.add,
                viewMode: mode,
                pricing: prices,
              ),
            ),
          ),
          textScale: textScale,
        ),
      );
      await tester.pump();
      return picked;
    }

    for (final (mode, tile) in [
      (ProductViewMode.grid, ProductCard),
      (ProductViewMode.list, ProductRow),
    ]) {
      testWidgets('is one with the group\'s name, lowest price and stock '
          'together (${mode.name})', (tester) async {
        final picked = await pumpPane(
          tester,
          mode,
          [row, product(name: 'Donat')],
          stock: {'kopi_s': 0, 'kopi_l': 4, 'p1': 1},
        );

        Finder inCard(Finder what) => find.descendant(
          of: find.ancestor(of: find.text('Kopi'), matching: find.byType(tile)),
          matching: what,
        );
        expect(find.byType(tile), findsNWidgets(2));
        expect(inCard(find.text('Rp 18.000')), findsOneWidget);
        expect(inCard(find.text('mulai')), findsOneWidget);
        expect(inCard(find.text('4')), findsOneWidget);
        expect(find.text('Habis'), findsNothing);
        expect(find.textContaining('Small'), findsNothing);
        // No picture of its own: the first variant that has one.
        expect(
          tester.widget<Image>(inCard(find.byType(Image))).image,
          isA<NetworkImage>().having((i) => i.url, 'url', largePhoto.url),
        );
        // An ordinary product has one price.
        expect(find.text('mulai'), findsOneWidget);

        await tester.tap(find.text('Kopi'));
        expect(picked, [row]);
      });
    }

    testWidgets('is sold out only when every variant is, and says "mulai" '
        'only when the prices differ', (tester) async {
      await pumpPane(
        tester,
        ProductViewMode.grid,
        [
          row.copyWith(variants: [small, large.copyWith(sellPrice: 18000)]),
        ],
        stock: {'kopi_s': 0},
      );

      expect(find.text('Habis'), findsOneWidget);
      expect(find.text('mulai'), findsNothing);
      expect(find.text('Rp 18.000'), findsOneWidget);
    });

    testWidgets('says nothing of stock before it is read', (tester) async {
      await pumpPane(tester, ProductViewMode.grid, [row]);

      expect(find.text('Habis'), findsNothing);
    });

    testWidgets('prices every variant the way the cart does', (tester) async {
      await pumpPane(
        tester,
        ProductViewMode.grid,
        [row],
        pricing: PriceCartContext(
          date: '2026-12-23',
          pricing: cartPricingFromSync(
            const POSPriceAdjustmentSyncResponse(
              enabled: true,
              generalCategoryId: 'umum',
              salesCategories: [POSSalesCategoryItem(id: 'umum', name: 'Umum')],
              priceRows: [
                POSPriceCandidate(
                  categoryId: 'umum',
                  productId: 'kopi_l',
                  price: 15000,
                ),
              ],
            ),
          ),
        ),
      );

      expect(find.text('Rp 15.000'), findsOneWidget);
      final base = tester.widget<Text>(find.text('Rp 18.000'));
      expect(base.style?.decoration, TextDecoration.lineThrough);
    });

    for (final mode in ProductViewMode.values) {
      testWidgets('fits a phone with large text (${mode.name})', (
        tester,
      ) async {
        await pumpPane(
          tester,
          mode,
          [
            row.copyWith(
              variantGroup: row.variantGroup!.copyWith(
                name: 'Es Kopi Susu Gula Aren Spesial Musim Hujan',
              ),
              variants: [
                small.copyWith(sellPrice: 12500000),
                large.copyWith(sellPrice: 15000000),
              ],
            ),
          ],
          stock: {'kopi_s': 120},
          width: 360,
          textScale: 1.3,
        );

        expect(tester.takeException(), isNull);
        expect(find.text('Rp 12.500.000'), findsOneWidget);
      });
    }
  });

  // The list row's fixed height is the touch target contract: PnTouch.min at minimum.
  testWidgets('ProductRow is at least PnTouch.min tall', (tester) async {
    await pumpRow(tester, product(), onPick: (_) {}, textScale: 1.3);

    expect(
      tester.getSize(find.byType(ProductRow)).height,
      greaterThanOrEqualTo(PnTouch.min),
    );
  });
}
