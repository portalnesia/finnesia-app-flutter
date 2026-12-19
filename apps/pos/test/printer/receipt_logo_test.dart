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
import 'package:pn_types/src/api/client.dart';
import 'package:pn_types/src/api/transport.dart';
import 'package:pn_types/src/api/transport_fake.dart';
import 'package:pn_types/src/native/store_fake.dart';
import 'package:pn_types/src/pos.dart';
import 'package:pos/printer/printer_service.dart';
import 'package:pos/printer/receipt_logo.dart';

// The receipt logo on the tablet: read from the server when the till opens, refreshes or the paper
// width changes, kept per company and outlet, and only ever read from that copy at print time
// (`plan/logo-struk-pos/SPEC.md` §7). A logo that cannot be had never holds a ticket back.

const _json = {'content-type': 'application/json'};

TransportResponse ok(Object? data) => TransportResponse(
  status: 200,
  headers: _json,
  body: jsonEncode({'data': data}),
);

TransportResponse notFound() => TransportResponse(
  status: 404,
  headers: _json,
  body: jsonEncode({'error': 'not found'}),
);

final at = DateTime.utc(2026, 12, 19, 9);
const escposBytes = [0x1b, 0x61, 0x01, 0x1d, 0x76, 0x30];
const pngBytes = [0x89, 0x50, 0x4e, 0x47];

Map<String, Object?> logoJson({int columns = 32, String version = 'v1'}) => {
  'version': version,
  'columns': columns,
  'width': 256,
  'height': 128,
  'escpos': base64Encode(escposBytes),
  'png': base64Encode(pngBytes),
};

POSReceiptLogo logoOf(Map<String, Object?> json) =>
    POSReceiptLogo.fromJson(json);

PrinterFormatSettings format({int columns = 32, bool printLogo = true}) => (
  columns: columns,
  autoCutter: false,
  tearFeedLines: 6,
  printLogo: printLogo,
);

typedef Rig = ({
  ReceiptLogoKeeper keeper,
  FakeApiTransport transport,
  FakeTillCacheStore cache,
  FakeStorePort store,
});

Rig rig({
  ({String companyId, String outletId})? place = (
    companyId: 'co_1',
    outletId: 'out_1',
  ),
  int columns = 32,
  bool printLogo = true,
  bool withCache = true,
}) {
  final transport = FakeApiTransport();
  final cache = FakeTillCacheStore();
  final store = FakeStorePort({
    printerFormatSettingsKey: jsonEncode({
      'columns': columns,
      'autoCutter': false,
      'tearFeedLines': 6,
      'printLogo': printLogo,
    }),
  });
  return (
    keeper: ReceiptLogoKeeper(
      client: ApiClient(transport: transport, language: () => 'id'),
      cache: withCache ? cache : null,
      place: () => place,
      store: store,
      now: () => at,
    ),
    transport: transport,
    cache: cache,
    store: store,
  );
}

void main() {
  group('refresh', () {
    test('reads the logo for the saved paper width and keeps it', () async {
      final r = rig(columns: 42);
      r.transport.respond(ok(logoJson(columns: 42)));

      await r.keeper.refresh();

      expect(
        r.transport.requests.single.path,
        '/api/v1/pos/settings/receipt-logo?columns=42',
      );
      final kept = (await r.cache.read('co_1', 'out_1')).receiptLogo;
      expect(kept?.value, logoOf(logoJson(columns: 42)));
      expect(kept?.savedAt, at);
    });

    // The company chose no logo, or turned it off: that answer replaces the logo kept before.
    test('keeps "no logo" over the logo kept before', () async {
      final r = rig();
      await r.cache.write(
        'co_1',
        'out_1',
        TillCache(
          receiptLogo: TillCachePart(value: logoOf(logoJson()), savedAt: at),
        ),
      );
      r.transport.respond(ok(null));

      await r.keeper.refresh();

      final kept = (await r.cache.read('co_1', 'out_1')).receiptLogo;
      expect(kept, isNotNull);
      expect(kept!.value, isNull);
    });

    // An older server has no such endpoint, and a till offline cannot ask: the logo kept before
    // stays, and nothing is thrown at the screen that asked.
    test(
      'an older server or no connection keeps the logo kept before',
      () async {
        for (final fail in [
          (FakeApiTransport t) => t.respond(notFound()),
          (FakeApiTransport t) => t.fail(TransportException('offline')),
        ]) {
          final r = rig();
          await r.cache.write(
            'co_1',
            'out_1',
            TillCache(
              receiptLogo: TillCachePart(
                value: logoOf(logoJson()),
                savedAt: at,
              ),
            ),
          );
          fail(r.transport);

          await r.keeper.refresh();

          expect(
            (await r.cache.read('co_1', 'out_1')).receiptLogo?.value,
            logoOf(logoJson()),
          );
        }
      },
    );

    test('asks nothing when this printer prints without a logo', () async {
      final r = rig(printLogo: false);

      await r.keeper.refresh();

      expect(r.transport.requests, isEmpty);
    });

    test('asks nothing when the tablet is not paired', () async {
      final r = rig(place: null);

      await r.keeper.refresh();

      expect(r.transport.requests, isEmpty);
    });

    test('asks nothing when the app runs without the copy', () async {
      final r = rig(withCache: false);

      await r.keeper.refresh();

      expect(r.transport.requests, isEmpty);
    });

    // The till opening and a print finding the wrong width can both ask at once: one request.
    test('two refreshes at once send one request', () async {
      final r = rig();
      r.transport.hold();

      final first = r.keeper.refresh();
      final second = r.keeper.refresh();
      await Future<void>.delayed(Duration.zero);
      r.transport.release(ok(logoJson()));
      await Future.wait([first, second]);

      expect(r.transport.requests, hasLength(1));
    });
  });

  group('forPrint', () {
    test(
      'the kept logo for this paper width, decoded, without asking',
      () async {
        final r = rig();
        await r.cache.write(
          'co_1',
          'out_1',
          TillCache(
            receiptLogo: TillCachePart(value: logoOf(logoJson()), savedAt: at),
          ),
        );

        final logo = await r.keeper.forPrint(format());

        expect(logo?.escpos, escposBytes);
        expect(logo?.png, pngBytes);
        expect(logo?.width, 256);
        expect(r.transport.requests, isEmpty);
      },
    );

    test('no logo when this printer prints without one', () async {
      final r = rig();
      await r.cache.write(
        'co_1',
        'out_1',
        TillCache(
          receiptLogo: TillCachePart(value: logoOf(logoJson()), savedAt: at),
        ),
      );

      expect(await r.keeper.forPrint(format(printLogo: false)), isNull);
      expect(r.transport.requests, isEmpty);
    });

    test(
      'no logo, and nothing asked, when the server said there is none',
      () async {
        final r = rig();
        await r.cache.write(
          'co_1',
          'out_1',
          TillCache(receiptLogo: TillCachePart(value: null, savedAt: at)),
        );

        expect(await r.keeper.forPrint(format()), isNull);
        expect(r.transport.requests, isEmpty);
      },
    );

    // The paper width changed since the logo was read: this ticket prints without one, and the
    // right one is read in the background for the next.
    test(
      'a logo kept for another width: none now, the right one read after',
      () async {
        final r = rig(columns: 48);
        await r.cache.write(
          'co_1',
          'out_1',
          TillCache(
            receiptLogo: TillCachePart(value: logoOf(logoJson()), savedAt: at),
          ),
        );
        r.transport.respond(ok(logoJson(columns: 48)));

        expect(await r.keeper.forPrint(format(columns: 48)), isNull);
        await r.keeper.refreshing;

        expect(
          r.transport.requests.single.path,
          '/api/v1/pos/settings/receipt-logo?columns=48',
        );
        expect(
          (await r.keeper.forPrint(format(columns: 48)))?.escpos,
          escposBytes,
        );
      },
    );

    test('nothing kept yet: none now, read after', () async {
      final r = rig();
      r.transport.respond(ok(logoJson()));

      expect(await r.keeper.forPrint(format()), isNull);
      await r.keeper.refreshing;

      expect(r.transport.requests, hasLength(1));
      expect((await r.keeper.forPrint(format()))?.png, pngBytes);
    });

    // Offline, the ticket still prints, without a logo, and the cashier sees no error.
    test('nothing kept and no connection: none, and nothing thrown', () async {
      final r = rig();
      r.transport.fail(TransportException('offline'));

      expect(await r.keeper.forPrint(format()), isNull);
      await r.keeper.refreshing;

      expect((await r.cache.read('co_1', 'out_1')).receiptLogo, isNull);
    });

    test('another outlet\'s logo is not this one\'s', () async {
      final r = rig();
      await r.cache.write(
        'co_1',
        'out_2',
        TillCache(
          receiptLogo: TillCachePart(value: logoOf(logoJson()), savedAt: at),
        ),
      );
      r.transport.respond(ok(null));

      expect(await r.keeper.forPrint(format()), isNull);
    });

    test('a tablet that is not paired prints without a logo', () async {
      final r = rig(place: null);

      expect(await r.keeper.forPrint(format()), isNull);
      expect(r.transport.requests, isEmpty);
    });

    // A print reads the kept copy once, not once per ticket: the copy is held in memory after the
    // first read, and every answer kept since lands there too (`optimization.md`).
    test('reads the store once for many prints', () async {
      final r = rig();
      await r.cache.write(
        'co_1',
        'out_1',
        TillCache(
          receiptLogo: TillCachePart(value: logoOf(logoJson()), savedAt: at),
        ),
      );
      final readsBefore = r.cache.reads;

      for (var i = 0; i < 5; i++) {
        expect(await r.keeper.forPrint(format()), isNotNull);
      }

      expect(r.cache.reads - readsBefore, 1);
    });

    test(
      'a logo read after the first print is the one the next print uses',
      () async {
        final r = rig();
        await r.cache.write(
          'co_1',
          'out_1',
          TillCache(
            receiptLogo: TillCachePart(value: logoOf(logoJson()), savedAt: at),
          ),
        );
        expect(await r.keeper.forPrint(format()), isNotNull);
        r.transport.respond(ok(null));

        await r.keeper.refresh();

        expect(await r.keeper.forPrint(format()), isNull);
      },
    );
  });
}
