/*
 * Copyright (c) Portalnesia - All Rights Reserved
 * Unauthorized copying of this file, via any medium is strictly prohibited
 * Proprietary and confidential
 * Written by Putu Aditya <aditya@portalnesia.com>
 */

import 'dart:convert';

import 'package:flutter_test/flutter_test.dart';
import 'package:pn_pos/src/pos_till_cache.dart';
import 'package:pn_pos/src/pos_till_cache_fake.dart';
import 'package:pn_types/src/category.dart';
import 'package:pn_types/src/product.dart';
import 'package:pn_types/src/api/api_error.dart';
import 'package:pn_types/src/api/client.dart';
import 'package:pn_types/src/api/transport.dart';
import 'package:pn_types/src/api/transport_fake.dart';
import 'package:pn_types/src/native/analytics_fake.dart';
import 'package:pos/state/loadable.dart';
import 'package:pos/state/paged_loadable.dart';
import 'package:pos/till/catalog_controller.dart';
import 'package:pos/till/till_copy.dart';

// Written new. The product grid holds three queries and a debounced value in one component, and
// the scan lookup lives in the page; there is no object to port. The behaviours are: one page of
// 50 that scrolls, the server does the searching, stock is one request for the whole grid, and a
// scan asks the server for the exact code.

const _json = {'content-type': 'application/json'};

TransportResponse page(List<Map<String, Object?>> items, {String? next}) =>
    TransportResponse(
      status: 200,
      headers: _json,
      body: jsonEncode({
        'data': items,
        'meta': {'next_cursor': next},
      }),
    );

TransportResponse ok(Object? data) => TransportResponse(
  status: 200,
  headers: _json,
  body: jsonEncode({'data': data}),
);

Map<String, Object?> productJson(
  String id, {
  String? sku,
  String? barcode,
  bool? active,
}) => {
  'id': id,
  'name': 'Produk $id',
  'unit_id': 'unit_1',
  'sell_price': 10000,
  'sku': sku,
  'barcode': barcode,
  'is_active': active,
};

/// The row of a variant group, as the server answers it for the grid.
Map<String, Object?> variantRow({bool? smallActive}) {
  final small = {
    ...productJson('v_s', active: smallActive),
    'name': 'Kopi Small',
  };
  return {
    ...small,
    'variant_group': {
      'id': 'vg',
      'name': 'Es Susu Gula Aren',
      'options': [
        {
          'name': 'Ukuran',
          'values': ['Small', 'Large'],
        },
      ],
    },
    'variants': [
      small,
      {...productJson('v_l'), 'name': 'Kopi Large'},
    ],
  };
}

/// What opening the catalogue reads, in the order it reads it.
void opening(
  FakeApiTransport transport, {
  List<Map<String, Object?>>? products,
  String? next,
}) {
  transport.respond(
    ok([
      {'id': 'cat_1', 'name': 'Minuman'},
    ]),
  );
  transport.respond(page(products ?? [productJson('a')], next: next));
  transport.respond(ok({'a': 5}));
}

Uri uriOf(TransportRequest request) => Uri.parse(request.path);

({
  CatalogController catalog,
  FakeApiTransport transport,
  FakeAnalytics analytics,
})
rig({Duration debounce = const Duration(milliseconds: 20)}) {
  final transport = FakeApiTransport();
  final analytics = FakeAnalytics();
  final catalog = CatalogController(
    client: ApiClient(transport: transport, language: () => 'id'),
    outletId: 'out_1',
    debounce: debounce,
    analytics: analytics,
  );
  addTearDown(catalog.dispose);
  return (catalog: catalog, transport: transport, analytics: analytics);
}

Future<void> settle([int ms = 60]) =>
    Future<void>.delayed(Duration(milliseconds: ms));

List<TransportRequest> productRequests(FakeApiTransport t) =>
    t.requests.where((r) => uriOf(r).path == '/api/v1/products').toList();

void main() {
  group('opening the catalogue', () {
    test(
      'reads the categories, the first page and the stock, once each',
      () async {
        final (:catalog, :transport, analytics: _) = rig();
        opening(transport);

        await catalog.load();

        expect(transport.requests, hasLength(3));
        expect(
          transport.requests.map((r) => uriOf(r).path),
          unorderedEquals([
            '/api/v1/master/categories',
            '/api/v1/products',
            '/api/v1/pos/stock',
          ]),
        );
      },
    );

    test('asks only for what is sold, fifty at a time', () async {
      final (:catalog, :transport, analytics: _) = rig();
      opening(transport);

      await catalog.load();

      final query = uriOf(productRequests(transport).single).queryParameters;
      expect(query['sellable'], 'true');
      expect(query['is_active'], 'true');
      expect(query['page_size'], '50');
      // One row per variant group, put together before the page is cut.
      expect(query['collapse_variants'], 'true');
      expect(query.containsKey('q'), isFalse);
      expect(query.containsKey('category_id'), isFalse);
    });

    test('a card stays while one of its variants is sold', () async {
      final (:catalog, :transport, analytics: _) = rig();
      opening(
        transport,
        products: [
          variantRow(smallActive: false),
          productJson('b', active: false),
        ],
      );

      await catalog.load();

      expect(catalog.sellable.map((p) => p.id), ['v_s']);
    });

    test('shows only the categories a till shows', () async {
      final (:catalog, :transport, analytics: _) = rig();
      opening(transport);

      await catalog.load();

      final request = transport.requests.singleWhere(
        (r) => uriOf(r).path == '/api/v1/master/categories',
      );
      expect(uriOf(request).queryParameters['pos_visible'], 'true');
    });

    test('asks the stock of the outlet it sells from', () async {
      final (:catalog, :transport, analytics: _) = rig();
      opening(transport);

      await catalog.load();

      final request = transport.requests.singleWhere(
        (r) => uriOf(r).path == '/api/v1/pos/stock',
      );
      expect(uriOf(request).queryParameters['outlet_id'], 'out_1');
    });

    test('has the answers to hand once they are in', () async {
      final (:catalog, :transport, analytics: _) = rig();
      opening(transport);

      await catalog.load();

      expect(catalog.sellable.map((p) => p.id), ['a']);
      expect(catalog.categories.state, isA<Ready<List<dynamic>>>());
      expect(catalog.stock.state, isA<Ready<Map<String, num>>>());
    });

    test(
      'a catalogue that could not be read says so, and is not empty',
      () async {
        final (:catalog, :transport, analytics: _) = rig();
        transport.respond(ok([]));
        transport.respond(
          TransportResponse(
            status: 500,
            headers: _json,
            body: '{"error":{"message":"boom"}}',
          ),
        );
        transport.respond(ok({}));

        await catalog.load();

        // "No products" would read to a cashier as "we do not sell this".
        expect(catalog.products.state, isA<Failed<PagedItems<Object?>>>());
      },
    );

    test('a failed stock read does not take the products with it', () async {
      final (:catalog, :transport, analytics: _) = rig();
      transport.respond(ok([]));
      transport.respond(page([productJson('a')]));
      transport.respond(
        TransportResponse(
          status: 500,
          headers: _json,
          body: '{"error":{"message":"boom"}}',
        ),
      );

      await catalog.load();

      expect(catalog.sellable, hasLength(1));
      expect(catalog.stock.state, isA<Failed<Map<String, num>>>());
    });
  });

  group('a deactivated product', () {
    test('is listed by the server and not shown', () async {
      final (:catalog, :transport, analytics: _) = rig();
      opening(
        transport,
        products: [
          productJson('a'),
          productJson('b', active: false),
          productJson('c', active: true),
        ],
      );

      await catalog.load();

      expect(catalog.sellable.map((p) => p.id), ['a', 'c']);
    });
  });

  group('scrolling on', () {
    test('asks for the page after the last one, and appends', () async {
      final (:catalog, :transport, analytics: _) = rig();
      opening(transport, next: 'cur_2');
      await catalog.load();
      transport.respond(page([productJson('b')]));

      await catalog.loadMore();

      final asked = uriOf(productRequests(transport).last).queryParameters;
      expect(asked['next_cursor'], 'cur_2');
      expect(catalog.sellable.map((p) => p.id), ['a', 'b']);
    });

    test('has no page to ask for at the end', () async {
      final (:catalog, :transport, analytics: _) = rig();
      opening(transport);
      await catalog.load();

      await catalog.loadMore();

      expect(productRequests(transport), hasLength(1));
    });
  });

  group('choosing a category', () {
    test(
      'starts the products again from the first page, for that category',
      () async {
        final (:catalog, :transport, analytics: _) = rig();
        opening(transport, next: 'cur_2');
        await catalog.load();
        transport.respond(page([productJson('z')]));

        await catalog.selectCategory('cat_1');

        final asked = uriOf(productRequests(transport).last).queryParameters;
        expect(asked['category_id'], 'cat_1');
        expect(asked.containsKey('next_cursor'), isFalse);
        expect(catalog.sellable.map((p) => p.id), ['z']);
        expect(catalog.categoryId, 'cat_1');
      },
    );

    test('does not read the categories or the stock again', () async {
      final (:catalog, :transport, analytics: _) = rig();
      opening(transport);
      await catalog.load();
      transport.respond(page([]));

      await catalog.selectCategory('cat_1');

      expect(transport.requests, hasLength(4));
    });

    test('is a no-op when it is already the one chosen', () async {
      final (:catalog, :transport, analytics: _) = rig();
      opening(transport);
      await catalog.load();
      transport.respond(page([]));
      await catalog.selectCategory('cat_1');

      await catalog.selectCategory('cat_1');

      expect(transport.requests, hasLength(4));
    });

    test('going back to all drops the filter', () async {
      final (:catalog, :transport, analytics: _) = rig();
      opening(transport);
      await catalog.load();
      transport.respond(page([]));
      await catalog.selectCategory('cat_1');
      transport.respond(page([productJson('a')]));

      await catalog.selectCategory(null);

      final asked = uriOf(productRequests(transport).last).queryParameters;
      expect(asked.containsKey('category_id'), isFalse);
    });

    test('logs category_selected, but not for a no-op re-selection', () async {
      final (:catalog, :transport, :analytics) = rig();
      opening(transport);
      await catalog.load();
      transport.respond(page([]));

      await catalog.selectCategory('cat_1');
      await catalog.selectCategory('cat_1');

      expect(analytics.logged.map((e) => e.$1), ['tenant_category_selected']);
      expect(analytics.logged.single.$2, {'category_id': 'cat_1'});
    });

    test('logs category_selected with "all" for the cleared filter', () async {
      final (:catalog, :transport, :analytics) = rig();
      opening(transport);
      await catalog.load();
      transport.respond(page([]));
      await catalog.selectCategory('cat_1');
      transport.respond(page([productJson('a')]));

      await catalog.selectCategory(null);

      expect(analytics.logged.last.$2, {'category_id': 'all'});
    });
  });

  group('searching', () {
    test('many keystrokes are one request, for the last text', () async {
      final (:catalog, :transport, analytics: _) = rig();
      opening(transport);
      await catalog.load();
      transport.respond(page([productJson('k')]));

      catalog.setSearch('k');
      catalog.setSearch('ki');
      catalog.setSearch('kit');
      await settle();

      expect(productRequests(transport), hasLength(2));
      expect(
        uriOf(productRequests(transport).last).queryParameters['q'],
        'kit',
      );
    });

    test('is remembered at once, while the request waits', () async {
      final (:catalog, :transport, analytics: _) = rig();
      opening(transport);
      await catalog.load();
      transport.respond(page([]));

      catalog.setSearch('kit');

      expect(catalog.search, 'kit');
      expect(productRequests(transport), hasLength(1));
      await settle();
    });

    test('starts from the first page, whatever was scrolled to', () async {
      final (:catalog, :transport, analytics: _) = rig();
      opening(transport, next: 'cur_2');
      await catalog.load();
      transport.respond(page([]));

      catalog.setSearch('kit');
      await settle();

      final asked = uriOf(productRequests(transport).last).queryParameters;
      expect(asked.containsKey('next_cursor'), isFalse);
    });

    test('a space is not a new search', () async {
      final (:catalog, :transport, analytics: _) = rig();
      opening(transport);
      await catalog.load();
      transport.respond(page([]));
      catalog.setSearch('kit');
      await settle();

      catalog.setSearch('kit ');
      await settle();

      expect(productRequests(transport), hasLength(2));
    });

    test('clearing it goes back to everything', () async {
      final (:catalog, :transport, analytics: _) = rig();
      opening(transport);
      await catalog.load();
      transport.respond(page([]));
      catalog.setSearch('kit');
      await settle();
      transport.respond(page([productJson('a')]));

      catalog.setSearch('');
      await settle();

      final asked = uriOf(productRequests(transport).last).queryParameters;
      expect(asked.containsKey('q'), isFalse);
    });

    test(
      'a screen that is gone does not send the request that was waiting',
      () async {
        final transport = FakeApiTransport();
        final catalog = CatalogController(
          client: ApiClient(transport: transport, language: () => 'id'),
          outletId: 'out_1',
          debounce: const Duration(milliseconds: 20),
          analytics: FakeAnalytics(),
        );
        opening(transport);
        await catalog.load();

        catalog.setSearch('kit');
        catalog.dispose();
        await settle();

        expect(productRequests(transport), hasLength(1));
      },
    );
  });

  group('finding a code', () {
    test('asks the server for it, and rings up the exact match', () async {
      final (:catalog, :transport, analytics: _) = rig();
      transport.respond(page([productJson('a', sku: 'ABC-1')]));

      final found = await catalog.findByCode('ABC-1');

      expect(found?.id, 'a');
      final asked = uriOf(transport.requests.single).queryParameters;
      expect(asked['q'], 'ABC-1');
      expect(asked['sellable'], 'true');
      expect(asked['is_active'], 'true');
      expect(asked['page_size'], '5');
      // A code names one variant: a card would answer with another product of its group.
      expect(asked.containsKey('collapse_variants'), isFalse);
    });

    test(
      'matches a barcode, whatever its case or the whitespace round it',
      () async {
        final (:catalog, :transport, analytics: _) = rig();
        transport.respond(page([productJson('a', barcode: 'abc123')]));

        final found = await catalog.findByCode('  ABC123\n');

        expect(found?.id, 'a');
      },
    );

    test(
      'a near miss is not a match, or the till sells the wrong thing',
      () async {
        final (:catalog, :transport, analytics: _) = rig();
        // The server searches with LIKE, so it answers a partial code with a product.
        transport.respond(page([productJson('a', sku: 'ABC-12')]));

        final found = await catalog.findByCode('ABC-1');

        expect(found, isNull);
      },
    );

    test('a blank code asks nothing', () async {
      final (:catalog, :transport, analytics: _) = rig();

      final found = await catalog.findByCode('   ');

      expect(found, isNull);
      expect(transport.requests, isEmpty);
    });

    test('a deactivated product does not ring up', () async {
      final (:catalog, :transport, analytics: _) = rig();
      transport.respond(page([productJson('a', sku: 'ABC-1', active: false)]));

      final found = await catalog.findByCode('ABC-1');

      expect(found, isNull);
    });

    test('a failure is the screen\'s to report, not an empty answer', () async {
      final (:catalog, :transport, analytics: _) = rig();
      transport.respond(
        TransportResponse(
          status: 500,
          headers: _json,
          body: '{"error":{"message":"boom"}}',
        ),
      );

      await expectLater(catalog.findByCode('ABC-1'), throwsA(isA<ApiError>()));
    });

    test('does not disturb the grid on screen', () async {
      final (:catalog, :transport, analytics: _) = rig();
      opening(transport);
      await catalog.load();
      transport.respond(page([]));

      await catalog.findByCode('ABC-1');

      expect(catalog.sellable.map((p) => p.id), ['a']);
      expect(productRequests(transport), hasLength(2));
    });
  });

  // The refresh button and the return to the front read the catalogue again in the background:
  // the search and the category the cashier is in stay, and the grid stays on screen.
  group('refreshing', () {
    test('reads again with the search and category in use', () async {
      final (:catalog, :transport, analytics: _) = rig();
      opening(transport);
      await catalog.load();
      transport.respond(page([productJson('b')]));
      await catalog.selectCategory('cat_1');
      catalog.setSearch('kop');
      transport.respond(page([productJson('b')]));
      await settle();

      transport
        ..respond(ok([]))
        ..respond(page([productJson('c')]));
      expect(await catalog.refreshProducts(), isNull);

      final asked = uriOf(productRequests(transport).last).queryParameters;
      expect(asked['q'], 'kop');
      expect(asked['category_id'], 'cat_1');
      expect(catalog.sellable.map((p) => p.id), ['c']);
    });

    test('keeps the grid when it fails, and answers why', () async {
      final (:catalog, :transport, analytics: _) = rig();
      opening(transport);
      await catalog.load();

      transport
        ..respond(ok([]))
        ..respond(
          TransportResponse(
            status: 503,
            headers: _json,
            body: '{"error":{"message":"down"}}',
          ),
        );
      final failure = await catalog.refreshProducts();

      expect(failure, isA<ApiError>());
      expect(catalog.sellable.map((p) => p.id), ['a']);
    });

    test('reads the stock alone, after a sale', () async {
      final (:catalog, :transport, analytics: _) = rig();
      opening(transport);
      await catalog.load();

      transport.respond(ok({'a': 4}));
      expect(await catalog.refreshStock(), isNull);

      expect(transport.requests.last.path, startsWith('/api/v1/pos/stock'));
      expect((catalog.stock.state as Ready<Map<String, num>>).data, {'a': 4});
    });

    test('a stock that could not be read again keeps the last count', () async {
      final (:catalog, :transport, analytics: _) = rig();
      opening(transport);
      await catalog.load();

      transport.fail(TransportException('offline'));
      expect(await catalog.refreshStock(), isA<TransportException>());

      expect((catalog.stock.state as Ready<Map<String, num>>).data, {'a': 5});
    });
  });

  // The copy kept on the tablet: shown first, replaced by the server, and filtered by search
  // and category while the server cannot be reached.
  group('the copy kept on the tablet', () {
    test(
      'every answer of the first screen is kept, with when it came',
      () async {
        final (:catalog, :transport, :cache) = cachedRig();
        opening(transport);
        transport.respond(page([productJson('a'), productJson('b')]));

        await catalog.load();
        await settle(10);

        final kept = await cache.read('comp_1', 'out_1');
        expect(kept.categories?.value.single.name, 'Minuman');
        // The products kept are the separate read of the copy, not the grid's page.
        expect(kept.products?.value.map((p) => p.id), ['a', 'b']);
        expect(kept.stock?.value, {'a': 5});
        expect(kept.products?.savedAt, savedNow);
      },
    );

    // The grid stays one page of 50; the products kept for an offline till are one request of
    // 500 of their own, the most the server's list takes, so search and the category strip
    // offline find more than the first screen.
    test(
      'the products kept are one read of 500, apart from the grid',
      () async {
        final (:catalog, :transport, cache: _) = cachedRig();
        opening(transport);
        transport.respond(page([productJson('a')]));

        await catalog.load();
        await settle(10);

        final asked = [
          for (final request in productRequests(transport))
            uriOf(request).queryParameters,
        ];
        expect(asked, hasLength(2));
        expect(asked.first['page_size'], '50');
        expect(asked.last, {
          'sellable': 'true',
          'is_active': 'true',
          'collapse_variants': 'true',
          'page_size': '500',
        });
      },
    );

    // Asked only once the grid has its answers: the copy is for a later start without a
    // connection, and must not slow the first screen down.
    test('waits for the grid before reading the copy', () async {
      final (:catalog, :transport, cache: _) = cachedRig();
      transport
        ..hold()
        ..hold()
        ..hold()
        ..respond(page([productJson('a')]));

      final loading = catalog.load();
      await settle(10);
      expect(productRequests(transport), hasLength(1));

      transport
        ..release(ok([]))
        ..release(page([productJson('a')]))
        ..release(ok({}));
      await loading;
      await settle(10);

      expect(productRequests(transport), hasLength(2));
    });

    test('a refresh that read the grid reads the copy again', () async {
      final (:catalog, :transport, :cache) = cachedRig();
      opening(transport);
      transport.respond(page([productJson('a')]));
      await catalog.load();
      await settle(10);

      transport
        ..respond(ok([]))
        ..respond(page([productJson('a')]))
        ..respond(page([productJson('a'), productJson('n')]));
      expect(await catalog.refreshProducts(), isNull);
      await settle(10);

      final kept = await cache.read('comp_1', 'out_1');
      expect(kept.products?.value.map((p) => p.id), ['a', 'n']);
    });

    test('no copy is read when the grid could not reach the server', () async {
      final (:catalog, :transport, :cache) = cachedRig();
      await keep(cache, products: [productJson('a')]);
      for (var i = 0; i < 3; i++) {
        transport.fail(TransportException('offline'));
      }

      await catalog.load();
      await settle(10);

      expect(transport.requests, hasLength(3));
    });

    test('a copy read that fails keeps the copy from before', () async {
      final (:catalog, :transport, :cache) = cachedRig();
      await keep(cache, products: [productJson('old')]);
      opening(transport);
      transport.fail(TransportException('offline'));

      await catalog.load();
      await settle(10);

      final kept = await cache.read('comp_1', 'out_1');
      expect(kept.products?.value.map((p) => p.id), ['old']);
    });

    test('without a store to keep it in, no copy is read', () async {
      final (:catalog, :transport, analytics: _) = rig();
      opening(transport);

      await catalog.load();
      await settle(10);

      expect(transport.requests, hasLength(3));
    });

    // Only the first screen is the copy: a searched or filtered page is not what the till opens
    // with, and keeping it would replace the copy with a handful of products.
    test('a searched or filtered page is not kept', () async {
      final (:catalog, :transport, :cache) = cachedRig();
      opening(transport);
      transport.respond(page([productJson('a')]));
      await catalog.load();
      await settle(10);

      transport.respond(page([productJson('z')]));
      await catalog.selectCategory('cat_1');
      await settle(10);

      final kept = await cache.read('comp_1', 'out_1');
      expect(kept.products?.value.map((p) => p.id), ['a']);
    });

    test(
      'shows no more than one page of the copy while the grid is read',
      () async {
        final (:catalog, :transport, :cache) = cachedRig();
        await keep(
          cache,
          products: [for (var i = 0; i < 120; i++) productJson('p$i')],
        );
        transport
          ..hold()
          ..hold()
          ..hold();

        final loading = catalog.load();
        await settle(10);
        expect(catalog.sellable, hasLength(50));

        for (var i = 0; i < 3; i++) {
          transport.release(
            TransportResponse(status: 503, headers: _json, body: '{}'),
          );
        }
        await loading;
      },
    );

    test(
      'offline, search finds a product past the first page of the copy',
      () async {
        final (:catalog, :transport, :cache) = cachedRig();
        await keep(
          cache,
          products: [
            for (var i = 0; i < 120; i++)
              {...productJson('p$i'), 'name': 'Barang $i'},
          ],
        );
        for (var i = 0; i < 3; i++) {
          transport.fail(TransportException('offline'));
        }
        await catalog.load();
        expect(catalog.sellable, hasLength(120));

        transport.fail(TransportException('offline'));
        catalog.setSearch('barang 110');
        await settle();

        expect(catalog.sellable.map((p) => p.id), ['p110']);
      },
    );

    test('is shown at once, and the answer replaces it', () async {
      final (:catalog, :transport, :cache) = cachedRig();
      await keep(cache, products: [productJson('old')]);
      transport.hold();
      transport.hold();
      transport.hold();

      final loading = catalog.load();
      await settle(10);
      expect(catalog.sellable.map((p) => p.id), ['old']);
      // The copy is what the till opened with, not a failure: nothing to point out yet.
      expect(catalog.copySavedAt, isNull);

      transport
        ..release(ok([]))
        ..release(page([productJson('new')]))
        ..release(ok({}))
        // The copy's own read, once the grid has its answer.
        ..respond(page([productJson('new')]));
      await loading;

      expect(catalog.sellable.map((p) => p.id), ['new']);
    });

    test(
      'stays on screen when the server cannot be reached, and says from when',
      () async {
        final (:catalog, :transport, :cache) = cachedRig();
        await keep(cache, products: [productJson('a')], stock: {'a': 3});
        transport
          ..fail(TransportException('offline'))
          ..fail(TransportException('offline'))
          ..fail(TransportException('offline'));

        await catalog.load();

        expect(catalog.sellable.map((p) => p.id), ['a']);
        expect((catalog.stock.state as Ready<Map<String, num>>).data, {'a': 3});
        expect(catalog.categories.state, isA<Ready<List<Object>>>());
        expect(catalog.copySavedAt, keptAt);
      },
    );

    test('search and category filter the copy while offline', () async {
      final (:catalog, :transport, :cache) = cachedRig();
      await keep(
        cache,
        products: [
          {...productJson('a'), 'name': 'Kopi', 'category_id': 'cat_1'},
          {...productJson('b'), 'name': 'Teh', 'category_id': 'cat_1'},
          {...productJson('c'), 'name': 'Roti', 'category_id': 'cat_2'},
        ],
      );
      for (var i = 0; i < 3; i++) {
        transport.fail(TransportException('offline'));
      }
      await catalog.load();

      transport.fail(TransportException('offline'));
      await catalog.selectCategory('cat_1');
      expect(catalog.sellable.map((p) => p.id), ['a', 'b']);

      transport.fail(TransportException('offline'));
      catalog.setSearch('teh');
      await settle();
      expect(catalog.sellable.map((p) => p.id), ['b']);
    });

    test('a card of variants is found offline by a variant and by its '
        'group', () async {
      final (:catalog, :transport, :cache) = cachedRig();
      await keep(cache, products: [variantRow(), productJson('z')]);
      for (var i = 0; i < 3; i++) {
        transport.fail(TransportException('offline'));
      }
      await catalog.load();
      expect(catalog.sellable.map((p) => p.id), ['v_s', 'z']);

      for (final typed in ['large', 'susu gula']) {
        transport.fail(TransportException('offline'));
        catalog.setSearch(typed);
        await settle();
        expect(catalog.sellable.single.variants, hasLength(2), reason: typed);
      }
    });

    test('the answer that comes back clears the "from when"', () async {
      final (:catalog, :transport, :cache) = cachedRig();
      await keep(cache, products: [productJson('a')], stock: {'a': 3});
      for (var i = 0; i < 3; i++) {
        transport.fail(TransportException('offline'));
      }
      await catalog.load();

      transport
        ..respond(ok([]))
        ..respond(page([productJson('a')]))
        // The copy's own read, after a refresh that reached the server.
        ..respond(page([productJson('a')]));
      expect(await catalog.refreshProducts(), isNull);
      await settle(10);
      transport.respond(ok({'a': 2}));
      expect(await catalog.refreshStock(), isNull);

      expect(catalog.copySavedAt, isNull);
    });

    // The refresh is what the cashier asked for; the copy shown instead is not "it worked".
    test('a refresh that fell back to the copy still answers why', () async {
      final (:catalog, :transport, :cache) = cachedRig();
      await keep(cache, products: [productJson('a')], stock: {'a': 3});
      opening(transport);
      transport.respond(page([productJson('a')]));
      await catalog.load();
      await settle(10);

      transport
        ..fail(TransportException('offline'))
        ..fail(TransportException('offline'));
      final failure = await catalog.refreshProducts();

      expect(failure, isA<TransportException>());
      expect(catalog.sellable.map((p) => p.id), ['a']);
    });

    // A server error is an answer, not a dropped line: the copy is for no connection.
    test(
      'a server error is shown as before, not hidden behind the copy',
      () async {
        final (:catalog, :transport, :cache) = cachedRig();
        await keep(cache, products: [productJson('a')]);
        transport
          ..respond(ok([]))
          ..respond(
            TransportResponse(
              status: 500,
              headers: _json,
              body: '{"error":{"message":"boom"}}',
            ),
          )
          ..respond(ok({}));

        await catalog.load();

        expect(catalog.products.state, isA<Failed<PagedItems<Object>>>());
      },
    );

    test('no copy and no connection fails as it always did', () async {
      final (:catalog, :transport, cache: _) = cachedRig();
      for (var i = 0; i < 3; i++) {
        transport.fail(TransportException('offline'));
      }

      await catalog.load();

      expect(catalog.products.state, isA<Failed<PagedItems<Object>>>());
      expect(catalog.copySavedAt, isNull);
    });
  });
}

final savedNow = DateTime.utc(2026, 12, 13, 9);
final keptAt = DateTime.utc(2026, 12, 12, 17);

({
  CatalogController catalog,
  FakeApiTransport transport,
  FakeTillCacheStore cache,
})
cachedRig() {
  final transport = FakeApiTransport();
  final cache = FakeTillCacheStore();
  final catalog = CatalogController(
    client: ApiClient(transport: transport, language: () => 'id'),
    outletId: 'out_1',
    debounce: const Duration(milliseconds: 20),
    analytics: FakeAnalytics(),
    copy: TillCopy(
      store: cache,
      companyId: 'comp_1',
      outletId: 'out_1',
      now: () => savedNow,
    ),
  );
  addTearDown(catalog.dispose);
  return (catalog: catalog, transport: transport, cache: cache);
}

/// What an earlier session kept: [products] as the API sends them.
Future<void> keep(
  FakeTillCacheStore cache, {
  List<Map<String, Object?>> products = const [],
  Map<String, num> stock = const {},
}) => cache.write(
  'comp_1',
  'out_1',
  TillCache(
    categories: TillCachePart(
      value: const [Category(id: 'cat_1', name: 'Minuman')],
      savedAt: keptAt,
    ),
    products: TillCachePart(
      value: [for (final p in products) Product.fromJson(p)],
      savedAt: keptAt,
    ),
    stock: TillCachePart(value: stock, savedAt: keptAt),
  ),
);
