/*
 * Copyright (c) Portalnesia - All Rights Reserved
 * Unauthorized copying of this file, via any medium is strictly prohibited
 * Proprietary and confidential
 * Written by Putu Aditya <aditya@portalnesia.com>
 */

import 'dart:convert';

import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:pn_types/src/api/client.dart';
import 'package:pn_types/src/api/transport.dart';
import 'package:pn_types/src/api/transport_fake.dart';
import 'package:pos/l10n/app_localizations.dart';
import 'package:pos/screens/till/customer_picker_dialog.dart';
import 'package:pos/till/transaction_detail_controller.dart';

import '../../support/app_harness.dart';

// The required contact attributes of the till's new-customer form, drawn from the server's
// definition (`use-contact-attributes.ts`, `form-entry-fields.tsx`).

final l10n = lookupL10n(const Locale('id'));

const _json = {'content-type': 'application/json'};

TransportResponse ok(Object? data, [Map<String, Object?>? meta]) =>
    TransportResponse(
      status: 200,
      headers: _json,
      body: jsonEncode({'data': data, 'meta': ?meta}),
    );

Map<String, Object?> field(
  String key,
  String type, {
  String? label,
  bool required = true,
  List<String> options = const [],
  Map<String, Object?> config = const {},
}) => {
  'key': key,
  'label': label ?? key,
  'type': type,
  'required': required,
  'help': '',
  'options': [
    for (final option in options) {'value': option, 'label': 'Opsi $option'},
  ],
  'config': config,
};

Map<String, Object?> definition(List<Map<String, Object?>> fields) => {
  'template_id': 't1',
  'template_version_id': 'v1',
  'name': 'Data pelanggan',
  'fields': fields,
  'fields_off': <String, String>{},
};

typedef Opened = ({
  FakeApiTransport transport,
  TransactionDetailController controller,
});

/// The new-customer form over a list with nobody in it, its definition answered by [attributes].
Future<Opened> openForm(
  WidgetTester tester,
  Object? attributes, {
  Size size = const Size(1280, 800),
  double textScale = 1,
  bool failDefinition = false,
  int definitionStatus = 200,
}) async {
  await tester.useSize(size);
  final transport = FakeApiTransport()
    ..respond(ok(<Object?>[], {'next_cursor': null}));
  final controller = TransactionDetailController(
    client: ApiClient(transport: transport, language: () => 'id'),
    outletId: 'out_1',
    debounce: Duration.zero,
  );
  addTearDown(controller.dispose);
  await controller.open();
  if (failDefinition) {
    transport.fail(TransportException('offline'));
  } else if (definitionStatus != 200) {
    transport.respond(
      TransportResponse(
        status: definitionStatus,
        headers: _json,
        body: jsonEncode({
          'error': {'key': 'endpoint_not_found', 'message': 'x'},
        }),
      ),
    );
  } else {
    transport.respond(ok(attributes));
  }
  await tester.pumpWidget(
    harness(
      Scaffold(
        body: Builder(
          builder: (context) => TextButton(
            onPressed: () =>
                showCustomerPickerDialog(context, controller: controller),
            child: const Text('open'),
          ),
        ),
      ),
      textScale: textScale,
    ),
  );
  await tester.tap(find.text('open'));
  await tester.pumpAndSettle();
  await tester.tap(find.byKey(const Key('add-customer')));
  await tester.pumpAndSettle();
  await tester.enterText(find.byKey(const Key('new-customer-name')), 'Sari');
  return (transport: transport, controller: controller);
}

Finder attribute(String path) => find.byKey(Key('attribute-$path'));

Future<void> tapShown(WidgetTester tester, Finder finder) async {
  await tester.ensureVisible(finder);
  await tester.pumpAndSettle();
  await tester.tap(finder);
  await tester.pumpAndSettle();
}

Future<void> typeIn(WidgetTester tester, String path, String text) async {
  await tester.ensureVisible(attribute(path));
  await tester.enterText(attribute(path), text);
  await tester.pumpAndSettle();
}

Future<void> save(WidgetTester tester) =>
    tapShown(tester, find.byKey(const Key('save-customer')));

Map<String, Object?> posted(FakeApiTransport transport) => jsonDecode(
  transport.requests.singleWhere((r) => r.method.wire == 'POST').body!,
) as Map<String, Object?>;

bool nothingPosted(FakeApiTransport transport) =>
    transport.requests.every((r) => r.method.wire != 'POST');

const saved = {'id': 'c9', 'name': 'Sari', 'type': 'CUSTOMER'};

void main() {
  testWidgets('asks the definition each time, and only the required fields', (
    tester,
  ) async {
    final r = await openForm(
      tester,
      definition([
        field('nik', 'text', label: 'NIK'),
        field('hobi', 'text', label: 'Hobi', required: false),
        field('judul', 'section', label: 'Bagian'),
      ]),
    );

    expect(r.transport.requests.last.path, '/api/v1/pos/customers/attributes');
    expect(find.text(l10n.attributesTitle), findsOneWidget);
    expect(find.text(l10n.attributeRequiredLabel('NIK')), findsOneWidget);
    expect(find.textContaining('Hobi'), findsNothing);
    expect(find.text('Bagian'), findsNothing);
  });

  testWidgets('without a template the form asks what it always did', (
    tester,
  ) async {
    final r = await openForm(tester, null);
    expect(find.text(l10n.attributesTitle), findsNothing);

    r.transport.respond(ok(saved));
    await save(tester);

    expect(posted(r.transport), {'name': 'Sari'});
  });

  // GET on an address the older server only has for POST answers 405.
  for (final status in const [404, 405]) {
    testWidgets('a server without the attributes ($status) saves the customer '
        'as before', (tester) async {
      final r = await openForm(tester, null, definitionStatus: status);
      r.transport.respond(ok(saved));
      expect(find.text(l10n.attributesTitle), findsNothing);

      await save(tester);

      expect(posted(r.transport), isNot(contains('attributes')));
      expect(r.controller.detail.customerId, 'c9');
    });
  }

  testWidgets('a definition that cannot be read leaves the server to refuse', (
    tester,
  ) async {
    final r = await openForm(tester, null, failDefinition: true);
    r.transport.respond(
      TransportResponse(
        status: 422,
        headers: _json,
        body: jsonEncode({
          'error': {
            'message': 'NIK wajib diisi',
            'details': [
              {'field': 'values.nik', 'message': 'NIK wajib diisi'},
            ],
          },
        }),
      ),
    );

    await save(tester);

    expect(find.text('NIK wajib diisi'), findsOneWidget);
    expect(find.byKey(const Key('customer-picker')), findsOneWidget);
  });

  testWidgets('an empty required attribute is marked, nothing is sent and the '
      'form stays', (tester) async {
    final r = await openForm(
      tester,
      definition([field('nik', 'text', label: 'NIK')]),
    );

    await save(tester);

    expect(find.text(l10n.attributeRequired), findsOneWidget);
    expect(nothingPosted(r.transport), isTrue);
    expect(find.byKey(const Key('customer-picker')), findsOneWidget);

    await typeIn(tester, 'values.nik', '5101');
    expect(find.text(l10n.attributeRequired), findsNothing);
    r.transport.respond(ok(saved));
    await save(tester);

    expect(posted(r.transport), {
      'name': 'Sari',
      'attributes': {'nik': '5101'},
    });
    expect(find.byKey(const Key('customer-picker')), findsNothing);
  });

  testWidgets(
    'a refusal about an attribute stands under it, and the form stays',
    (tester) async {
      final r = await openForm(
        tester,
        definition([field('nik', 'text', label: 'NIK')]),
      );
      await typeIn(tester, 'values.nik', '1');
      r.transport.respond(
        TransportResponse(
          status: 422,
          headers: _json,
          body: jsonEncode({
            'error': {
              'message': 'Periksa isian',
              'details': [
                {'field': 'values.nik', 'message': 'NIK sudah dipakai'},
              ],
            },
          }),
        ),
      );

      await save(tester);

      expect(
        find.descendant(
          of: attribute('values.nik'),
          matching: find.text('NIK sudah dipakai'),
        ),
        findsOneWidget,
      );
      expect(find.text('Periksa isian'), findsNothing);
      expect(find.byKey(const Key('customer-picker')), findsOneWidget);
    },
  );

  testWidgets('number, date, time and textarea are sent as their values', (
    tester,
  ) async {
    final r = await openForm(
      tester,
      definition([
        field('berat', 'number', config: {'decimals': 1, 'unit': 'kg'}),
        field('lahir', 'date'),
        field('jam', 'time'),
        field('catatan', 'textarea'),
      ]),
    );
    expect(find.text('kg'), findsOneWidget);

    await typeIn(tester, 'values.berat', '61,5');
    await typeIn(tester, 'values.berat', '61,55');
    await typeIn(tester, 'values.catatan', 'Alergi debu');
    final ok0 = MaterialLocalizations.of(
      tester.element(attribute('values.lahir')),
    ).okButtonLabel;
    final today = DateTime.now();
    await tapShown(tester, attribute('values.lahir'));
    await tester.tap(find.text('15'));
    await tester.tap(find.text(ok0));
    await tester.pumpAndSettle();
    await tapShown(tester, attribute('values.jam'));
    await tester.tap(find.text(ok0));
    await tester.pumpAndSettle();
    r.transport.respond(ok(saved));
    await save(tester);

    final sent = posted(r.transport)['attributes']! as Map<String, Object?>;
    final month = today.month.toString().padLeft(2, '0');
    expect(sent['berat'], 61.5);
    expect(sent['lahir'], '${today.year}-$month-15');
    expect(sent['jam'], matches(RegExp(r'^\d\d:\d\d$')));
    expect(sent['catatan'], 'Alergi debu');
  });

  // The server's rule (`ValidateFormValues`): no `decimals` is any precision, and only a `min` of
  // zero or more rules out a negative.
  for (final (config, typed, sent, decimal, signed) in [
    (<String, Object?>{}, '-18,375', -18.375, true, true),
    ({'decimals': null, 'min': null}, '4.5', 4.5, true, true),
    ({'decimals': 0}, '-18,5', null, false, true),
    ({'decimals': 0, 'min': 0}, '7', 7, false, false),
    ({'decimals': 2, 'min': -5}, '-1,25', -1.25, true, true),
    ({'decimals': 2}, '1,255', null, true, true),
    ({'min': 0}, '-1', null, true, false),
    ({'min': 1}, '2,', 2, true, false),
  ]) {
    testWidgets('a number with $config takes "$typed" as $sent', (
      tester,
    ) async {
      final r = await openForm(
        tester,
        definition([field('suhu', 'number', config: config)]),
      );
      await typeIn(tester, 'values.suhu', typed);

      final input = tester.widget<TextField>(
        find.descendant(
          of: attribute('values.suhu'),
          matching: find.byType(TextField),
        ),
      );
      expect(
        input.keyboardType,
        TextInputType.numberWithOptions(decimal: decimal, signed: signed),
      );
      if (sent == null) {
        expect(input.controller!.text, isEmpty);
        return;
      }
      r.transport.respond(ok(saved));
      await save(tester);
      expect(posted(r.transport)['attributes'], {'suhu': sent});
    });
  }

  testWidgets('select with other, multiselect and checkbox', (tester) async {
    final r = await openForm(
      tester,
      definition([
        field(
          'asal',
          'select',
          options: ['a', 'b'],
          config: {'allow_other': true},
        ),
        field('minat', 'multiselect', options: ['x', 'y']),
        field('setuju', 'checkbox', label: 'Setuju dihubungi'),
      ]),
    );

    await tapShown(tester, attribute('values.asal'));
    await tester.tap(find.text(l10n.attributeOtherOption).last);
    await tester.pumpAndSettle();
    await typeIn(tester, 'values.asal.other', 'Teman');
    await tapShown(tester, find.text('Opsi y'));
    await tapShown(
      tester,
      find.text(l10n.attributeRequiredLabel('Setuju dihubungi')),
    );
    r.transport.respond(ok(saved));
    await save(tester);

    expect(posted(r.transport)['attributes'], {
      'asal': {'value': '__other__', 'other': 'Teman'},
      'minat': ['y'],
      'setuju': true,
    });
  });

  testWidgets('a catalog field searches the server and sends the picked id', (
    tester,
  ) async {
    final r = await openForm(
      tester,
      definition([
        field('obat', 'catalog', label: 'Obat', config: {'catalog_id': 'cat1'}),
      ]),
    );
    r.transport.respond(
      ok(
        [
          {'id': 'i1', 'code': 'A01', 'name': 'Paracetamol'},
        ],
        {'next_cursor': null},
      ),
    );

    await tapShown(tester, attribute('values.obat'));
    expect(
      r.transport.requests.last.path,
      '/api/v1/forms/catalogs/cat1/items?is_active=true&page_size=50',
    );
    r.transport.respond(ok(<Object?>[], {'next_cursor': null}));
    await tester.enterText(find.byKey(const Key('catalog-search')), 'zz');
    await tester.pump(const Duration(milliseconds: 300));
    await tester.pumpAndSettle();
    expect(r.transport.requests.last.path, contains('q=zz'));
    expect(find.text(l10n.attributeCatalogEmpty), findsOneWidget);
    r.transport.respond(
      ok(
        [
          {'id': 'i1', 'code': 'A01', 'name': 'Paracetamol'},
        ],
        {'next_cursor': null},
      ),
    );
    await tester.enterText(find.byKey(const Key('catalog-search')), 'para');
    await tester.pump(const Duration(milliseconds: 300));
    await tester.pumpAndSettle();
    await tester.tap(find.byKey(const Key('catalog-item-i1')));
    await tester.pumpAndSettle();

    expect(find.text('A01 Paracetamol'), findsOneWidget);
    r.transport.respond(ok(saved));
    await save(tester);

    expect(posted(r.transport)['attributes'], {'obat': 'i1'});
  });

  testWidgets('a catalog of several rows lists each once and can drop one', (
    tester,
  ) async {
    final r = await openForm(
      tester,
      definition([
        field(
          'obat',
          'catalog',
          config: {'catalog_id': 'cat1', 'multiple': true},
        ),
      ]),
    );
    Future<void> pick(String id) async {
      r.transport.respond(
        ok(
          [
            {'id': 'i1', 'code': 'A01', 'name': 'Paracetamol'},
            {'id': 'i2', 'code': 'A02', 'name': 'Ibuprofen'},
          ],
          {'next_cursor': null},
        ),
      );
      await tapShown(tester, find.text(l10n.attributeCatalogPlaceholder));
      await tester.tap(find.byKey(Key('catalog-item-$id')));
      await tester.pumpAndSettle();
    }

    await pick('i1');
    await pick('i2');
    await pick('i1');
    expect(find.text('A01 Paracetamol'), findsOneWidget);
    await tapShown(
      tester,
      find.descendant(
        of: find.widgetWithText(ListTile, 'A01 Paracetamol'),
        matching: find.byType(IconButton),
      ),
    );
    r.transport.respond(ok(saved));
    await save(tester);

    expect(posted(r.transport)['attributes'], {
      'obat': ['i2'],
    });
  });

  testWidgets('a table adds and removes rows, and marks a required cell', (
    tester,
  ) async {
    final r = await openForm(
      tester,
      definition([
        field(
          'anak',
          'table',
          label: 'Anak',
          config: {
            'columns': [
              field('nama', 'text', label: 'Nama'),
              field('umur', 'number', label: 'Umur', required: false),
            ],
          },
        ),
      ]),
    );
    final add = find.byKey(const Key('attribute-add-values.anak'));

    await tapShown(tester, add);
    await tapShown(tester, add);
    await typeIn(tester, 'values.anak.1.umur', '4');
    await save(tester);

    expect(
      find.descendant(
        of: attribute('values.anak.1.nama'),
        matching: find.text(l10n.attributeRequired),
      ),
      findsOneWidget,
    );
    expect(nothingPosted(r.transport), isTrue);

    await tapShown(
      tester,
      find.byKey(const Key('attribute-remove-values.anak.0')),
    );
    await typeIn(tester, 'values.anak.0.nama', 'Adi');
    r.transport.respond(ok(saved));
    await save(tester);

    expect(posted(r.transport)['attributes'], {
      'anak': [
        {'nama': 'Adi', 'umur': 4},
      ],
    });
  });

  testWidgets('a file field says to add the customer on the web, with no '
      'control', (tester) async {
    await openForm(tester, definition([field('ktp', 'file', label: 'KTP')]));

    expect(find.text(l10n.attributeRequiredLabel('KTP')), findsOneWidget);
    expect(find.text(l10n.attributeFileOnWeb), findsOneWidget);
    expect(attribute('values.ktp'), findsNothing);
  });

  for (final size in const [Size(360, 800), Size(800, 1280), Size(1280, 800)]) {
    testWidgets('fits at ${size.width}x${size.height} with large text', (
      tester,
    ) async {
      await openForm(
        tester,
        definition([
          field('nik', 'text', label: 'Nomor induk kependudukan sesuai KTP'),
          field('asal', 'select', options: ['a']),
          field('obat', 'catalog', config: {'catalog_id': 'cat1'}),
          field(
            'anak',
            'table',
            config: {
              'columns': [field('nama', 'text', label: 'Nama lengkap anak')],
            },
          ),
          field('ktp', 'file'),
        ]),
        size: size,
        textScale: 1.6,
      );
      await tapShown(
        tester,
        find.byKey(const Key('attribute-add-values.anak')),
      );

      expect(tester.takeException(), isNull);
    });
  }
}
