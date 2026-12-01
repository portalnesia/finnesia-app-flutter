/*
 * Copyright (c) Portalnesia - All Rights Reserved
 * Unauthorized copying of this file, via any medium is strictly prohibited
 * Proprietary and confidential
 * Written by Putu Aditya <aditya@portalnesia.com>
 */

import 'dart:convert';

import 'package:flutter_test/flutter_test.dart';
import 'package:pn_pos/src/pos_escpos_format.dart' show defaultTearFeedLines;
import 'package:pn_types/src/native/store_fake.dart';
import 'package:pos/printer/printer_service.dart';

void main() {
  group('printer format settings', () {
    test('uses legacy-safe defaults when no settings exist', () async {
      expect(
        await readPrinterFormatSettings(FakeStorePort()),
        defaultPrinterFormatSettings,
      );
    });

    test('defaults the tear margin to the formatter default', () {
      expect(defaultPrinterFormatSettings.tearFeedLines, defaultTearFeedLines);
      expect(printerTearFeedOptions, contains(defaultTearFeedLines));
    });

    test(
      'saves and reads columns, the auto-cutter and the tear margin',
      () async {
        final store = FakeStorePort();
        const settings = (columns: 48, autoCutter: true, tearFeedLines: 10);

        await savePrinterFormatSettings(settings, store);

        expect(jsonDecode(store.values[printerFormatSettingsKey]!), {
          'columns': 48,
          'autoCutter': true,
          'tearFeedLines': 10,
        });
        expect(await readPrinterFormatSettings(store), settings);
      },
    );

    test(
      'reads settings saved before the tear margin existed with the default',
      () async {
        expect(
          await readPrinterFormatSettings(
            FakeStorePort({
              printerFormatSettingsKey: '{"columns": 48, "autoCutter": false}',
            }),
          ),
          (columns: 48, autoCutter: false, tearFeedLines: defaultTearFeedLines),
        );
      },
    );

    test('falls back safely for malformed or unsupported stored values', () async {
      for (final raw in ['not json', '[]']) {
        expect(
          await readPrinterFormatSettings(
            FakeStorePort({printerFormatSettingsKey: raw}),
          ),
          defaultPrinterFormatSettings,
          reason: raw,
        );
      }
      expect(
        await readPrinterFormatSettings(
          FakeStorePort({
            printerFormatSettingsKey: '{"columns": 49, "autoCutter": true}',
          }),
        ),
        (columns: 32, autoCutter: true, tearFeedLines: defaultTearFeedLines),
      );
      expect(
        await readPrinterFormatSettings(
          FakeStorePort({
            printerFormatSettingsKey: '{"columns": 48, "autoCutter": "true"}',
          }),
        ),
        (columns: 48, autoCutter: false, tearFeedLines: defaultTearFeedLines),
      );
      for (final tear in ['7', '"6"', '0', '-1', '6.5']) {
        expect(
          await readPrinterFormatSettings(
            FakeStorePort({
              printerFormatSettingsKey:
                  '{"columns": 40, "autoCutter": false, "tearFeedLines": $tear}',
            }),
          ),
          (columns: 40, autoCutter: false, tearFeedLines: defaultTearFeedLines),
          reason: tear,
        );
      }
    });

    test(
      'rejects a width that is not one of the supported paper profiles',
      () async {
        await expectLater(
          savePrinterFormatSettings((
            columns: 49,
            autoCutter: false,
            tearFeedLines: defaultTearFeedLines,
          ), FakeStorePort()),
          throwsArgumentError,
        );
      },
    );

    test(
      'rejects a tear margin that is not one of the offered lengths',
      () async {
        final store = FakeStorePort();
        await expectLater(
          savePrinterFormatSettings((
            columns: 32,
            autoCutter: false,
            tearFeedLines: 7,
          ), store),
          throwsArgumentError,
        );
        expect(store.values, isNot(contains(printerFormatSettingsKey)));
      },
    );
  });
}
