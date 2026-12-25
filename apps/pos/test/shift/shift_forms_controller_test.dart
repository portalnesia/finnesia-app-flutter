/*
 * Copyright (c) Portalnesia - All Rights Reserved
 * Unauthorized copying of this file, via any medium is strictly prohibited
 * Proprietary and confidential
 * Written by Putu Aditya <aditya@portalnesia.com>
 */

import 'dart:convert';

import 'package:flutter_test/flutter_test.dart';
import 'package:pn_types/src/api/api_error.dart';
import 'package:pn_types/src/api/client.dart';
import 'package:pn_types/src/api/transport.dart';
import 'package:pn_types/src/api/transport_fake.dart';
import 'package:pn_types/src/pos_shift.dart';
import 'package:pos/shift/shift_forms_controller.dart';
import 'package:pos/state/loadable.dart';

// The forms filled while a shift is opened or closed: what is asked, what holds the shift, what is
// sent, and where a refusal lands.

const _json = {'content-type': 'application/json'};

TransportResponse ok(Object? data) => TransportResponse(
  status: 200,
  headers: _json,
  body: jsonEncode({'data': data}),
);

TransportResponse status(int code, {String? key}) => TransportResponse(
  status: code,
  headers: _json,
  body: jsonEncode({
    'error': {'message': 'x', 'key': ?key},
  }),
);

Map<String, Object?> field(
  String key, {
  String type = 'text',
  bool required = false,
}) => {'key': key, 'label': key, 'type': type, 'required': required};

Map<String, Object?> form(
  String id, {
  bool required = false,
  bool canFill = true,
  String version = 'v1',
  List<Map<String, Object?>>? fields,
}) => {
  'template_id': id,
  'version_id': version,
  'name': 'Form $id',
  'required': required,
  'can_fill': canFill,
  'fields_off': <String, String>{},
  'fields': fields ?? [field('a', required: true), field('b')],
};

({ShiftFormsController forms, FakeApiTransport transport}) rig() {
  final transport = FakeApiTransport();
  final forms = ShiftFormsController(
    ApiClient(transport: transport, language: () => 'id'),
    ShiftStage.open,
  );
  addTearDown(forms.dispose);
  return (forms: forms, transport: transport);
}

Future<ShiftFormsController> loaded(
  List<Map<String, Object?>> list, {
  int reads = 1,
}) async {
  final (:forms, :transport) = rig();
  for (var i = 0; i < reads; i++) {
    transport.respond(ok(list));
  }
  await forms.load();
  return forms;
}

void fill(ShiftFormEntry entry, String key, Object? value) =>
    entry.answer(entry.values, key, 'values.$key', value);

ApiError refusal(Map<String, String> details) => ApiError(
  'Ditolak',
  status: 422,
  errorData: ApiErrorTypes(
    details: [
      for (final MapEntry(key: field, value: message) in details.entries)
        ApiErrorDetail(field: field, message: message),
    ],
  ),
);

void main() {
  group('reading them', () {
    test(
      'asks for its stage, and leaves out what this cashier may not fill',
      () async {
        final (:forms, :transport) = rig();
        transport.respond(
          ok([form('t1'), form('t2', required: true, canFill: false)]),
        );

        await forms.load();

        expect(
          transport.requests.single.path,
          '/api/v1/pos/shift-forms?stage=open',
        );
        expect(forms.entries.map((e) => e.form.templateId), ['t1']);
        expect(forms.check(), isTrue);
      },
    );

    for (final code in const [404, 405]) {
      test(
        'a server without them ($code) has none, and holds nothing',
        () async {
          final (:forms, :transport) = rig();
          transport.respond(status(code, key: 'some_key'));

          await forms.load();

          expect(forms.entries, isEmpty);
          expect(forms.isReady, isTrue);
          expect(forms.check(), isTrue);
          expect(forms.collect(), isNull);
        },
      );
    }

    test('no answer at all holds the shift until read again', () async {
      final (:forms, :transport) = rig();
      expect(forms.isReady, isFalse);
      transport.fail(TransportException('down'));
      await forms.load();
      expect(forms.state, isA<Failed<List<ShiftFormEntry>>>());
      expect(forms.isReady, isFalse);

      transport.respond(ok([form('t1')]));
      await forms.load();
      expect(forms.isReady, isTrue);
      expect(forms.entries, hasLength(1));
    });

    // The server names a required form itself; a till must not stay shut over its error.
    test('a server error does not hold the shift', () async {
      final (:forms, :transport) = rig();
      transport.respond(status(500));

      await forms.load();

      expect(forms.state, isA<Failed<List<ShiftFormEntry>>>());
      expect(forms.isReady, isTrue);
    });
  });

  group('what holds the shift, and what is sent', () {
    test(
      'a required form holds until its required fields are filled',
      () async {
        final forms = await loaded([form('t1', required: true)]);

        expect(forms.check(), isFalse);
        expect(forms.entries.single.missing, {'values.a'});
        expect(forms.withProblems, ['Form t1']);

        fill(forms.entries.single, 'a', ' ya ');
        expect(forms.withProblems, isEmpty);
        expect(forms.check(), isTrue);
        expect(forms.collect()!.map((a) => a.toJson()), [
          {
            'template_id': 't1',
            'version_id': 'v1',
            'values': {'a': 'ya'},
          },
        ]);
      },
    );

    test('an optional form left empty is skipped and not sent', () async {
      final forms = await loaded([form('t1')]);

      expect(forms.check(), isTrue);
      expect(forms.collect(), isNull);
    });

    test('an optional form that was started must be complete', () async {
      final forms = await loaded([form('t1')]);
      fill(forms.entries.single, 'b', 'x');

      expect(forms.check(), isFalse);

      fill(forms.entries.single, 'b', '');
      expect(forms.check(), isTrue);
      expect(forms.entries.single.missing, isEmpty);
    });

    // Nothing on it can be filled on a tablet: it is sent empty, so the shop still opens.
    test('a required form of files only is sent, and holds nothing', () async {
      final forms = await loaded([
        form(
          't1',
          required: true,
          fields: [field('foto', type: 'file', required: true)],
        ),
      ]);

      expect(forms.check(), isTrue);
      expect(forms.collect()!.single.values, isEmpty);
    });

    test('checks every form in the same press', () async {
      final forms = await loaded([
        form('t1', required: true),
        form('t2', required: true),
      ]);

      forms.check();

      expect(forms.withProblems, ['Form t1', 'Form t2']);
    });
  });

  group('a refusal', () {
    test(
      'lands on the form it was sent for, counting only the sent ones',
      () async {
        final forms = await loaded([
          form('t1'),
          form('t2', required: true),
        ], reads: 2);
        fill(forms.entries.last, 'a', 'x');
        final sent = forms.collect();
        expect(sent, hasLength(1));

        expect(forms.paths, ['forms.0.values.a', 'forms.0.values.b']);
        await forms.refused(refusal({'forms.0.values.a': 'Salah'}));

        expect(forms.entries.first.refused, isEmpty);
        expect(forms.entries.last.refused, {'values.a': 'Salah'});
        expect(forms.withProblems, ['Form t2']);
        expect(forms.entries.last.values['a'], 'x');
      },
    );

    test('about anything reads the forms again, keeping the answers', () async {
      final (:forms, :transport) = rig();
      transport.respond(ok([form('t1', required: true)]));
      await forms.load();
      fill(forms.entries.single, 'a', 'x');
      transport.respond(ok([form('t1', required: true), form('t2')]));

      await forms.refused(refusal({'notes': 'Wajib'}));

      expect(forms.entries.map((e) => e.form.templateId), ['t1', 't2']);
      expect(forms.entries.first.values, {'a': 'x'});
      expect(forms.withProblems, isEmpty);
    });

    test(
      'keeps the forms and answers when they cannot be read again',
      () async {
        final (:forms, :transport) = rig();
        transport.respond(ok([form('t1', required: true)]));
        await forms.load();
        fill(forms.entries.single, 'a', 'x');
        transport.fail(TransportException('down'));

        await forms.refused(refusal({}));

        expect(forms.isReady, isTrue);
        expect(forms.entries.single.values, {'a': 'x'});
      },
    );

    // An option that is gone, say, must not come back as the answer.
    test('a form changed meanwhile keeps the answers of its unchanged fields, '
        'and what the server said', () async {
      final (:forms, :transport) = rig();
      transport.respond(ok([form('t1', required: true)]));
      await forms.load();
      fill(forms.entries.single, 'a', 'x');
      fill(forms.entries.single, 'b', 'y');
      forms.collect();
      transport.respond(
        ok([
          form(
            't1',
            version: 'v2',
            required: true,
            fields: [
              field('a', required: true),
              field('b', type: 'number'),
            ],
          ),
        ]),
      );

      await forms.refused(refusal({'forms.0.values.a': 'Salah'}));

      final entry = forms.entries.single;
      expect(entry.form.versionId, 'v2');
      expect(entry.values, {'a': 'x'});
      expect(entry.refused, {'values.a': 'Salah'});
    });
  });
}
