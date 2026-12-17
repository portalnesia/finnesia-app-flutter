/*
 * Copyright (c) Portalnesia - All Rights Reserved
 * Unauthorized copying of this file, via any medium is strictly prohibited
 * Proprietary and confidential
 * Written by Putu Aditya <aditya@portalnesia.com>
 */

import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:pn_types/src/api/page.dart';
import 'package:pn_types/src/api/transport.dart';
import 'package:pos/screens/common/paged_list.dart';
import 'package:pos/state/paged_loadable.dart';

import '../../support/app_harness.dart';

const _listKey = Key('paged-test-list');

Widget _pane(PagedLoadable<String> source) => harness(
  Scaffold(
    body: PagedListPane<String>(
      source: source,
      failedTitle: 'Could not load rows',
      emptyTitle: 'No rows',
      moreFailedLabel: 'Could not load more rows',
      listKey: _listKey,
      header: const Text('Pinned section'),
      itemBuilder: (_, row) => Text(row),
    ),
  ),
);

void main() {
  testWidgets('places the header before rows in the same list', (tester) async {
    final source = PagedLoadable<String>(
      (cursor) async => cursor == null
          ? const CursorPage(items: ['First row'], nextCursor: 'next')
          : const CursorPage(items: ['Next row']),
    );
    addTearDown(source.dispose);
    await source.load();
    await tester.pumpWidget(_pane(source));
    await tester.pumpAndSettle();

    final list = find.byKey(_listKey);
    final header = find.descendant(
      of: list,
      matching: find.text('Pinned section'),
    );
    final first = find.descendant(of: list, matching: find.text('First row'));
    expect(tester.getTopLeft(header).dy, lessThan(tester.getTopLeft(first).dy));

    await source.loadMore();
    await tester.pumpAndSettle();
    expect(
      find.descendant(of: list, matching: find.text('Next row')),
      findsOneWidget,
    );
    expect(header, findsOneWidget);
  });

  testWidgets('keeps the header while rows fail or come back empty', (
    tester,
  ) async {
    var attempt = 0;
    final source = PagedLoadable<String>((_) async {
      if (attempt++ == 0) throw TransportException('Offline');
      return const CursorPage(items: []);
    });
    addTearDown(source.dispose);
    await source.load();
    await tester.pumpWidget(_pane(source));
    await tester.pumpAndSettle();

    final list = find.byKey(_listKey);
    final header = find.descendant(
      of: list,
      matching: find.text('Pinned section'),
    );
    expect(header, findsOneWidget);
    expect(find.text('Could not load rows'), findsOneWidget);

    await tester.tap(find.text('Coba lagi'));
    await tester.pumpAndSettle();
    expect(header, findsOneWidget);
    expect(find.text('No rows'), findsOneWidget);
  });
}
