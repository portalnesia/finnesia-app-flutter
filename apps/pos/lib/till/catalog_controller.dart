/*
 * Copyright (c) Portalnesia - All Rights Reserved
 * Unauthorized copying of this file, via any medium is strictly prohibited
 * Proprietary and confidential
 * Written by Putu Aditya <aditya@portalnesia.com>
 */

import 'dart:async';

import 'package:flutter/foundation.dart' show ChangeNotifier;
import 'package:pn_pos/src/pos_cart.dart';
import 'package:pn_pos/src/pos_till_cache.dart';
import 'package:pn_pos/src/pos_variant.dart';
import 'package:pn_types/src/api/client.dart';
import 'package:pn_types/src/api/endpoints/master.dart';
import 'package:pn_types/src/api/endpoints/pos.dart';
import 'package:pn_types/src/api/endpoints/products.dart';
import 'package:pn_types/src/api/page.dart';
import 'package:pn_types/src/api/transport.dart';
import 'package:pn_types/src/category.dart';
import 'package:pn_types/src/native/analytics_port.dart';
import 'package:pn_types/src/product.dart';
import 'package:pos/state/loadable.dart';
import 'package:pos/state/paged_loadable.dart';
import 'package:pos/till/till_copy.dart';

/// One page of the grid. The server does the searching and the paging, so a shop with more
/// products than fit on a screen still shows all of them.
const _pageSize = 50;

/// What both the grid and its copy list. Raw materials and packaging exist as products but are never
/// rung up; a variant group is one row, put together by the server before the page is cut, so its
/// variants cannot end up on two pages. A server from before variants ignores that key and answers
/// every product on a row of its own.
const _soldRows = {
  'sellable': 'true',
  'is_active': 'true',
  'collapse_variants': 'true',
};

/// How many products the copy kept for an offline till holds: one request of its own, apart from
/// the grid's page, and the most the server's product list accepts (a bigger `page_size` is
/// answered with 25). Measured 2026-12-13: the median company has about 50 sellable products and
/// one has more than 500, so this keeps the whole catalogue of nearly every shop.
const _copySize = 500;

/// The parts of the grid that can be the copy kept on the tablet.
enum _CopiedPart { categories, products, stock }

/// What the till sells from: the categories, the products (searched, filtered, paged) and the
/// stock of the outlet.
///
/// The three reads are separate [Loadable]s and not one, because they fail separately and the
/// screen shows them separately: a stock count that could not be read must not take the grid
/// with it, and a grid that could not be read must not look like an empty shop. This controller
/// itself only announces the two things the cashier picks, the search text and the category.
class CatalogController extends ChangeNotifier {
  CatalogController({
    required this.client,
    required this.outletId,
    required this._analytics,
    this.debounce = const Duration(milliseconds: 300),
    this.copy,
  });

  final ApiClient client;
  final AnalyticsPort _analytics;

  /// The outlet this till sells from. Stock is per warehouse, and the outlet picks it.
  final String outletId;

  /// How long the search text has to sit still before the server is asked. The tablet's keyboard
  /// types a letter at a time, and a request per letter is what N+1 looks like from the UI.
  final Duration debounce;

  /// The copy of the first screen kept on the tablet: shown while the first answers are out, and
  /// instead of them when the server cannot be reached. Null: no copy, as before.
  final TillCopy? copy;

  late final categories = Loadable<List<Category>>(
    () => _orCopy(
      _CopiedPart.categories,
      // A category can opt out of the till's strip the same way a product opts out of the grid:
      // raw materials and back-office groupings are not things a cashier sells.
      () => MasterApi.categoriesList(
        client,
        query: {'pos_visible': 'true', 'page_size': 50},
      ),
      copied: (kept) => kept.categories,
      keep: (value) => copy?.keep(categories: value),
    ),
  );

  late final products = PagedLoadable<Product>(_readProducts);

  /// One request for the whole grid: product id to quantity on hand. A count fetched per card
  /// would be N+1 by construction, and the grid redraws on every keystroke.
  late final stock = Loadable<Map<String, num>>(
    () => _orCopy(
      _CopiedPart.stock,
      () => PosApi.stock(client, query: {'outlet_id': outletId}),
      copied: (kept) => kept.stock,
      keep: (value) => copy?.keep(stock: value),
    ),
  );

  /// When each part on screen that is the copy, for want of a connection, was read.
  final _copiedAt = <_CopiedPart, DateTime>{};

  /// Why the last read of each part fell back to the copy, for [refreshProducts] and
  /// [refreshStock] to report: the copy on screen is not the refresh the cashier asked for.
  final _fellBack = <_CopiedPart, Object>{};

  /// When the oldest part on screen that is the copy was read, or null when everything on screen
  /// came from the server. The copy shown while the first answers are out does not count: it is
  /// replaced a moment later, and only a till that could not reach the server has anything to
  /// point out.
  DateTime? get copySavedAt {
    if (_copiedAt.isEmpty) return null;
    return _copiedAt.values.reduce((a, b) => a.isBefore(b) ? a : b);
  }

  Future<CursorPage<Product>> _readProducts(String? cursor) {
    // Read now: the cashier may type on while the answer is out.
    final search = _applied;
    final categoryId = _categoryId;
    Future<CursorPage<Product>> ask() => ProductsApi.list(
      client,
      cursor: cursor,
      query: {
        if (search.isNotEmpty) 'q': search,
        'category_id': ?categoryId,
        ..._soldRows,
        'page_size': _pageSize,
      },
    );
    // A next page has no copy: the copy is searched and filtered whole, in one page.
    if (cursor != null) return ask();
    return _orCopy(
      _CopiedPart.products,
      ask,
      copied: (kept) {
        final stored = kept.products;
        if (stored == null) return null;
        return TillCachePart(
          value: CursorPage<Product>(
            items: filterCachedProducts(
              stored.value,
              query: search,
              categoryId: categoryId,
            ),
          ),
          savedAt: stored.savedAt,
        );
      },
      // The grid's page is not the copy: the copy has its own read ([_keepProductCopy]).
      keep: (_) => null,
    );
  }

  Future<void>? _keepingProducts;

  /// Reads up to [_copySize] sellable products in one request and keeps them as the copy. Called
  /// once the grid has its answer, so the first screen never waits for it; one at a time.
  ///
  /// A failure keeps the copy from before and says nothing: the grid on screen came from the
  /// server, and the copy is only for a later start without a connection.
  Future<void> _keepProductCopy() {
    final copy = this.copy;
    if (copy == null || !copy.canKeep || _disposed) return Future.value();
    return _keepingProducts ??= _readProductCopy(copy)
        .whenComplete(() => _keepingProducts = null);
  }

  Future<void> _readProductCopy(TillCopy copy) async {
    final CursorPage<Product> page;
    try {
      page = await ProductsApi.list(
        client,
        query: {..._soldRows, 'page_size': _copySize},
      );
    } on Object catch (error) {
      // See above: the copy from before stays. A bug stays loud.
      if (!isServerOrNetworkFailure(error)) rethrow;
      return;
    }
    await copy.keep(products: page.items);
  }

  /// The grid's first read reached the server (not the copy, not a failure).
  bool get _gridFromServer =>
      products.state is Ready<PagedItems<Product>> &&
      !_copiedAt.containsKey(_CopiedPart.products);

  /// [fetch]'s answer, kept as the copy by [keep]; or, when the server cannot be reached, the
  /// copy from [copied], marked as such. A server error is not hidden behind the copy: it is an
  /// answer, and the screen shows it as before.
  Future<T> _orCopy<T>(
    _CopiedPart part,
    Future<T> Function() fetch, {
    required TillCachePart<T>? Function(TillCache kept) copied,
    required Future<void>? Function(T value) keep,
  }) async {
    final T value;
    try {
      value = await fetch();
    } on TransportException catch (error) {
      final copy = this.copy;
      final kept = copy == null ? null : copied(await copy.read());
      if (kept == null) rethrow;
      _fellBack[part] = error;
      _markCopied(part, kept.savedAt);
      return kept.value;
    }
    _fellBack.remove(part);
    _markCopied(part, null);
    // Not awaited: the store's contract swallows a failed write, and the grid should not wait
    // for the disk.
    unawaited(keep(value));
    return value;
  }

  void _markCopied(_CopiedPart part, DateTime? savedAt) {
    final before = copySavedAt;
    if (savedAt == null) {
      _copiedAt.remove(part);
    } else {
      _copiedAt[part] = savedAt;
    }
    if (!_disposed && copySavedAt != before) notifyListeners();
  }

  /// Shows the copy while the first answers are out. The search and the category are empty when
  /// the till opens, so the kept first screen is what the grid would show.
  Future<void> _showCopy() async {
    final copy = this.copy;
    if (copy == null) return;
    final kept = await copy.read();
    if (_disposed) return;
    if (kept.categories case final part?) categories.seed(part.value);
    if (kept.products case final part?
        when _applied.isEmpty && _categoryId == null) {
      // One page of it, as the grid's answer will be: the copy holds up to [_copySize], and a
      // grid that shrinks from hundreds to fifty when the answer lands jumps under the cashier.
      products.seed(part.value.take(_pageSize).toList());
    }
    if (kept.stock case final part?) stock.seed(part.value);
  }

  String _search = '';
  // The trimmed text the products on screen were asked for. Apart from [_search] so that a
  // trailing space, which changes the field and nothing else, is not a new request.
  String _applied = '';
  String? _categoryId;
  Timer? _debounceTimer;
  bool _disposed = false;

  /// What is in the search field, as typed.
  String get search => _search;

  /// The category the grid is limited to, or null for all of them.
  String? get categoryId => _categoryId;

  /// The rows the cashier may pick from. A deactivated product must not be sold from the till
  /// (`pos-product-grid.tsx`); a card of variants goes by its variants, not by the one that stands
  /// for it. To look a product up by its id, read them through [sellableRows].
  List<Product> get sellable => switch (products.state) {
    Ready(:final data) =>
      data.items.where((p) => isVariantCard(p) || p.isActive != false).toList(),
    _ => const [],
  };

  /// Reads everything the grid shows, together, one request each, with the copy kept on the
  /// tablet on screen until the answers are in. Then, when the grid reached the server, the
  /// products are read again for the copy, in the background.
  Future<void> load() async {
    final loading = Future.wait([
      categories.load(),
      products.load(),
      stock.load(),
    ]);
    unawaited(_showCopy());
    await loading;
    if (_gridFromServer) unawaited(_keepProductCopy());
  }

  /// Reads the categories and the grid again in the background, for the search and the category
  /// in use, keeping both on screen meanwhile. Answers why it failed (null when it worked); an
  /// answer replaced by the copy for want of a connection is a failure too.
  Future<Object?> refreshProducts() async {
    final (categoriesFailed, productsFailed) = await (
      _refreshPart(_CopiedPart.categories, categories.refresh),
      _refreshPart(_CopiedPart.products, products.refresh),
    ).wait;
    // Not awaited: the refresh is done when the grid is, and the copy follows in the background.
    if (productsFailed == null) unawaited(_keepProductCopy());
    return categoriesFailed ?? productsFailed;
  }

  /// Reads the stock again (after a sale, and on a refresh), keeping the counts on screen
  /// meanwhile. Answers why it failed, as [refreshProducts] does.
  Future<Object?> refreshStock() =>
      _refreshPart(_CopiedPart.stock, stock.refresh);

  Future<Object?> _refreshPart(
    _CopiedPart part,
    Future<Object?> Function() refresh,
  ) async {
    _fellBack.remove(part);
    final failed = await refresh();
    return failed ?? _fellBack[part];
  }

  Future<void> loadMore() => products.loadMore();

  /// Limits the grid to [id], or to everything when it is null. Starts again from the first
  /// page: the cursor of one list is meaningless in another.
  Future<void> selectCategory(String? id) {
    if (id == _categoryId) return Future.value();
    _categoryId = id;
    notifyListeners();
    unawaited(
      _analytics.logEvent(
        'tenant_category_selected',
        parameters: {'category_id': id ?? 'all'},
      ),
    );
    return products.load();
  }

  /// Records what the cashier typed now, and asks the server once they stop.
  void setSearch(String text) {
    _search = text;
    notifyListeners();
    _debounceTimer?.cancel();
    _debounceTimer = Timer(debounce, () {
      final wanted = text.trim();
      if (_disposed || wanted == _applied) return;
      _applied = wanted;
      products.load();
    });
  }

  /// The product whose sku or barcode is exactly [code], or null when there is none.
  ///
  /// It asks the server rather than reading the grid, which is one page: a shop with a bigger
  /// catalogue would get "not found" for a product sitting on the shelf. The server search is a
  /// `LIKE`, so it also answers with near misses, and only an exact code may ring up: a scanner
  /// sends the whole code and nothing else, and a partial match would sell the wrong thing. It asks
  /// for the products themselves, not one row per variant group: the code names the variant.
  ///
  /// A failure is thrown, for the screen to word. It is not an empty answer, which would tell a
  /// cashier the product does not exist.
  Future<Product?> findByCode(String code) async {
    final wanted = code.trim();
    if (wanted.isEmpty) return null;
    final page = await ProductsApi.list(
      client,
      query: {
        'q': wanted,
        'sellable': 'true',
        'is_active': 'true',
        'page_size': 5,
      },
    );
    return findProductByCode(
      page.items.where((p) => p.isActive != false).toList(),
      wanted,
    );
  }

  @override
  void dispose() {
    _disposed = true;
    _debounceTimer?.cancel();
    categories.dispose();
    products.dispose();
    stock.dispose();
    super.dispose();
  }
}
