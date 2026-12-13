/*
 * Copyright (c) Portalnesia - All Rights Reserved
 * Unauthorized copying of this file, via any medium is strictly prohibited
 * Proprietary and confidential
 * Written by Putu Aditya <aditya@portalnesia.com>
 */

import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:pn_types/src/file_ref.dart';
import 'package:pn_types/src/product.dart';
import 'package:pn_ui/src/theme/app_theme.dart';
import 'package:pos/l10n/app_localizations.dart';
import 'package:pos/screens/till/catalog_pane.dart';

import '../../support/app_harness.dart';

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
}) => Product(
  id: 'p1',
  name: name,
  unitId: 'u1',
  sellPrice: sellPrice,
  image: image,
);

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
            product: p,
            stockKnown: false,
            stock: null,
            onPick: (_) {},
            serverBase: serverBase,
            price: price,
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
}
