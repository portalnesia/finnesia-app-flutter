/*
 * Copyright (c) Portalnesia - All Rights Reserved
 * Unauthorized copying of this file, via any medium is strictly prohibited
 * Proprietary and confidential
 * Written by Putu Aditya <aditya@portalnesia.com>
 */

import 'dart:async';

import 'package:fake_async/fake_async.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:pn_types/src/api/api_error.dart';
import 'package:pn_types/src/api/transport.dart';
import 'package:pn_types/src/file_ref.dart';
import 'package:pn_types/src/pos.dart';
import 'package:pn_types/src/product.dart';
import 'package:pos/native/catalog/catalog_store.dart';
import 'package:pos/native/catalog/catalog_store_fake.dart';
import 'package:pos/till/catalog_sync.dart';

const minute = Duration(minutes: 1);
final now = DateTime.utc(2026, 12, 31, 9);
final before = DateTime.utc(2026, 12, 30, 9);

Product product(String id) => Product(id: id, name: id, unitId: 'pcs');

void main() {
  late FakeCatalogStore store;
  late List<({String? version, String? after})> asked;

  /// What each request is answered with, by its place; past the end the last one is repeated.
  late List<FutureOr<POSCatalogResponse> Function()> answers;

  setUp(() {
    store = FakeCatalogStore();
    asked = [];
    answers = [];
  });

  CatalogSync rig({String companyId = 'co_1', bool stored = true}) {
    final sync = CatalogSync(
      store: stored ? store : null,
      companyId: companyId,
      now: () => now,
      ask: ({version, after}) async {
        asked.add((version: version, after: after));
        final place = asked.length - 1;
        return answers[place < answers.length ? place : answers.length - 1]();
      },
    );
    addTearDown(sync.dispose);
    return sync;
  }

  Future<void> keep(String version, List<Product> products) => store.write(
    'co_1',
    CatalogCopy(version: version, savedAt: before, products: products),
  );

  POSCatalogResponse page(String version, List<String> ids, {String? next}) =>
      POSCatalogResponse(
        version: version,
        products: [for (final id in ids) product(id)],
        next: next,
      );

  List<String> idsOf(CatalogSync sync) => [for (final p in sync.products) p.id];

  test('reads every page, and keeps the version of the first', () async {
    // A change made while the pages are read is then taken in by the next read.
    answers = [
      () => page('v1', ['a', 'b'], next: 'b'),
      () => page('v2', ['c'], next: 'c'),
      () => page('v2', ['d']),
    ];
    final sync = rig();

    await sync.start();

    expect(idsOf(sync), ['a', 'b', 'c', 'd']);
    expect(asked, [
      (version: null, after: null),
      (version: null, after: 'b'),
      (version: null, after: 'c'),
    ]);
    final kept = (await store.read('co_1'))!;
    expect(kept.version, 'v1');
    expect(kept.savedAt, now);
    expect(kept.products, sync.products);
  });

  test('the copy on the device is there before the server answers', () async {
    await keep('v1', [product('a')]);
    final answer = Completer<POSCatalogResponse>();
    answers = [() => answer.future];
    final sync = rig();

    final starting = sync.start();
    expect((await sync.copy())?.products, [product('a')]);
    expect(idsOf(sync), ['a']);

    answer.complete(page('v2', ['b']));
    await starting;
    expect(asked.first.version, 'v1');
    expect(idsOf(sync), ['b']);
  });

  test('an unchanged catalogue is not written again, only confirmed', () async {
    await keep('v1', [product('a')]);
    answers = [() => const POSCatalogResponse(version: 'v1', unchanged: true)];
    final sync = rig();

    await sync.start();

    expect(idsOf(sync), ['a']);
    expect(store.writes, 1);
    expect((await sync.copy())?.savedAt, now);
    expect((await store.read('co_1'))?.savedAt, now);
  });

  test('a page that points at itself ends the read', () async {
    answers = [
      () => page('v1', ['a'], next: 'a'),
      () => page('v1', ['b'], next: 'a'),
    ];
    final sync = rig();

    await sync.start();

    expect(idsOf(sync), ['a', 'b']);
    expect(asked, hasLength(2));
  });

  test('the picture is not kept: its link expires', () async {
    answers = [
      () => POSCatalogResponse(
        version: 'v1',
        products: [
          product('a').copyWith(
            image: const FileRef(id: 'f', url: 'https://x/static/a?signature='),
          ),
        ],
      ),
    ];
    final sync = rig();

    await sync.start();

    expect(sync.products.single.image, isNull);
  });

  for (final (name, failure) in [
    ('no connection', TransportException('offline') as Object),
    // The answer of a server from before this read.
    ('a server without the read', ApiError('Not Found', status: 404)),
    ('a server error', ApiError('boom', status: 500)),
  ]) {
    test('$name keeps the copy, also halfway through the pages', () async {
      await keep('v1', [product('a')]);
      answers = [
        () => page('v2', ['b'], next: 'b'),
        () => throw failure,
      ];
      final sync = rig();

      await sync.start();

      expect(idsOf(sync), ['a']);
      expect((await store.read('co_1'))!.version, 'v1');
    });
  }

  test('asks every five minutes, and every minute while offline', () {
    fakeAsync((async) {
      Object? failure = TransportException('offline');
      answers = [
        () {
          if (failure case final f?) throw f;
          return const POSCatalogResponse(version: 'v1', unchanged: true);
        },
      ];
      final sync = rig();
      unawaited(sync.start());
      async.flushMicrotasks();
      expect(asked, hasLength(1));

      async.elapse(minute);
      expect(asked, hasLength(2));

      // Reached, and refused: the same answer all shift, so not asked sooner.
      failure = ApiError('Not Found', status: 404);
      async.elapse(minute);
      expect(asked, hasLength(3));
      async.elapse(minute * 4);
      expect(asked, hasLength(3));
      async.elapse(minute);
      expect(asked, hasLength(4));

      sync.dispose();
      async.elapse(minute * 30);
      expect(asked, hasLength(4));
    });
  });

  test('one read at a time', () async {
    final answer = Completer<POSCatalogResponse>();
    answers = [() => answer.future];
    final sync = rig();
    final starting = sync.start();
    await sync.copy();
    final again = sync.sync();
    answer.complete(page('v1', ['a']));
    await (starting, again).wait;

    expect(asked, hasLength(1));
  });

  test('a till that closed meanwhile writes nothing', () async {
    final answer = Completer<POSCatalogResponse>();
    answers = [() => answer.future];
    final sync = rig();
    final starting = sync.start();
    await sync.copy();
    await Future<void>.delayed(Duration.zero);

    sync.dispose();
    answer.complete(page('v1', ['a']));
    await starting;

    expect(store.writes, 0);
  });

  test('without a store the catalogue is held for the session', () async {
    answers = [
      () => page('v1', ['a']),
    ];
    final sync = rig(stored: false);

    await sync.start();

    expect(idsOf(sync), ['a']);
  });

  test('without a company nothing is asked', () async {
    final sync = rig(companyId: '');

    await sync.start();

    expect(asked, isEmpty);
    expect(await sync.copy(), isNull);
  });
}
