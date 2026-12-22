/*
 * Copyright (c) Portalnesia - All Rights Reserved
 * Unauthorized copying of this file, via any medium is strictly prohibited
 * Proprietary and confidential
 * Written by Putu Aditya <aditya@portalnesia.com>
 */

import 'package:pn_pos/src/pos_customer_attributes.dart';
import 'package:pn_types/src/forms.dart';
import 'package:test/test.dart';

// Oracle: `apps/web/src/lib/form-entry.test.ts` (finnesia-monorepo), the cases of a new entry:
// `entryValuesPayload`, `missingRequired`, `remapServerPath` and the fields whose add-on is off.
// Editing (`entryValuesPatch`, `stateFromValues`) and diagrams are not ported: the till only adds
// customers, and a diagram cannot be a contact attribute.

FormFieldDef f(
  String key,
  FormFieldType? type, {
  bool required = false,
  FormFieldConfig config = const FormFieldConfig(),
}) =>
    FormFieldDef(
      key: key,
      label: key,
      type: type,
      required: required,
      config: config,
    );

FormFieldDef table(
  String key,
  List<FormFieldDef> columns, {
  bool required = false,
}) =>
    f(
      key,
      FormFieldType.table,
      required: required,
      config: FormFieldConfig(columns: columns),
    );

const other = FormFieldConfig(allowOther: true);

void main() {
  group('customerAttributesPayload', () {
    test('drops empty answers of optional fields and trims text', () {
      final fields = [
        f('a', FormFieldType.text),
        f('b', FormFieldType.text),
        f('c', FormFieldType.multiselect),
        f('d', FormFieldType.number),
      ];
      expect(
        customerAttributesPayload(
          fields,
          {'a': '  halo  ', 'b': '   ', 'c': <String>[], 'd': null},
        ),
        {'a': 'halo'},
      );
    });

    test('keeps zero, and sends a checkbox only once it was touched', () {
      final fields = [
        f('n', FormFieldType.number),
        f('k', FormFieldType.checkbox),
        f('j', FormFieldType.checkbox),
      ];
      expect(
        customerAttributesPayload(fields, {'n': 0, 'k': false}),
        {'n': 0, 'k': false},
      );
    });

    test('sends catalog picks as ids and file picks as ids', () {
      final fields = [
        f('one', FormFieldType.catalog),
        f(
          'many',
          FormFieldType.catalog,
          config: const FormFieldConfig(multiple: true),
        ),
        f('files', FormFieldType.file),
      ];
      expect(
        customerAttributesPayload(fields, {
          'one': {'id': 'i1', 'code': 'A', 'name': 'a'},
          'many': [
            {'id': 'i2', 'code': 'B', 'name': 'b'},
            {'id': 'i3', 'code': 'C', 'name': 'c'},
          ],
          'files': [
            {'id': 'f1', 'name': 'x.pdf'},
            'f2',
          ],
        }),
        {
          'one': 'i1',
          'many': ['i2', 'i3'],
          'files': ['f1', 'f2'],
        },
      );
    });

    test('keeps a typed "other" answer and drops one left blank', () {
      final fields = [
        f('a', FormFieldType.select, config: other),
        f('b', FormFieldType.select, config: other),
        f('c', FormFieldType.select),
      ];
      expect(
        customerAttributesPayload(fields, {
          'a': {'value': otherFormValue, 'other': ' Malam '},
          'b': {'value': otherFormValue, 'other': '  '},
          'c': 'pagi',
        }),
        {
          'a': {'value': otherFormValue, 'other': 'Malam'},
          'c': 'pagi',
        },
      );
    });

    test('cleans table rows by their columns and drops rows with nothing in',
        () {
      final fields = [
        table('obat', [
          f('nama', FormFieldType.text),
          f('jml', FormFieldType.number),
          f('dx', FormFieldType.catalog),
        ]),
      ];
      expect(
        customerAttributesPayload(fields, {
          'obat': [
            {
              'nama': ' A ',
              'jml': 2,
              'dx': {'id': 'i1', 'code': 'X', 'name': 'x'},
            },
            <String, Object?>{},
            {'nama': '', 'jml': null},
            {'jml': 0},
          ],
        }),
        {
          'obat': [
            {'nama': 'A', 'jml': 2, 'dx': 'i1'},
            {'jml': 0},
          ],
        },
      );
    });

    test('sends the picked options as they are, without the empty ones', () {
      expect(
        customerAttributesPayload(
          [f('m', FormFieldType.multiselect)],
          {
            'm': ['a ', '', 'b'],
          },
        ),
        {
          'm': ['a ', 'b'],
        },
      );
    });

    test('ignores a key no field has and never sends a section', () {
      expect(
        customerAttributesPayload(
          [f('s', FormFieldType.section)],
          {'s': 'x', 'ghost': 'y'},
        ),
        isEmpty,
      );
    });
  });

  group('missingCustomerAttributes', () {
    test('flags a required field left empty, with the server path', () {
      expect(
        missingCustomerAttributes(
          [
            f('a', FormFieldType.text, required: true),
            f('b', FormFieldType.text),
          ],
          {},
        ),
        ['values.a'],
      );
    });

    test('counts zero as an answer and an unticked required checkbox as none',
        () {
      expect(
        missingCustomerAttributes(
          [
            f('n', FormFieldType.number, required: true),
            f('k', FormFieldType.checkbox, required: true),
          ],
          {'n': 0, 'k': false},
        ),
        ['values.k'],
      );
    });

    test('wants the typed text of an "other" answer', () {
      expect(
        missingCustomerAttributes(
          [f('a', FormFieldType.select, required: true, config: other)],
          {
            'a': {'value': otherFormValue, 'other': ' '},
          },
        ),
        ['values.a'],
      );
    });

    test('wants a file only when told to', () {
      final fields = [f('f', FormFieldType.file, required: true)];
      expect(
        missingCustomerAttributes(fields, {}, filesRequired: true),
        ['values.f'],
      );
      expect(missingCustomerAttributes(fields, {}), isEmpty);
    });

    test('wants a row in a required table and the required columns of each row',
        () {
      final fields = [
        table(
          'obat',
          [
            f('nama', FormFieldType.text, required: true),
            f('jml', FormFieldType.number),
          ],
          required: true,
        ),
      ];
      expect(missingCustomerAttributes(fields, {}), ['values.obat']);
      expect(
        missingCustomerAttributes(fields, {
          'obat': [
            {'nama': 'A'},
            {'jml': 1},
          ],
        }),
        ['values.obat.1.nama'],
      );
    });

    // `false` in a required column is an answer in the source, unlike the box of a whole field.
    test('takes an unticked box in a required column as an answer', () {
      expect(
        missingCustomerAttributes(
          [
            table('t', [f('k', FormFieldType.checkbox, required: true)]),
          ],
          {
            't': [
              {'k': false},
            ],
          },
        ),
        isEmpty,
      );
    });

    test('does not ask for a diagram: the till cannot draw one', () {
      expect(
        missingCustomerAttributes(
          [f('d', FormFieldType.diagram, required: true)],
          {},
        ),
        isEmpty,
      );
    });

    test('skips sections', () {
      expect(
        missingCustomerAttributes(
          [f('s', FormFieldType.section, required: true)],
          {},
        ),
        isEmpty,
      );
    });

    test('asks for neither a locked field nor a locked column', () {
      final note = f('note', FormFieldType.text, required: true);
      final fields = [
        f('dx', FormFieldType.catalog, required: true),
        note,
        table(
          'rows',
          [f('item', FormFieldType.catalog, required: true), note],
          required: true,
        ),
      ];
      final state = {
        'rows': [
          {'note': 'a'},
        ],
      };
      expect(
        missingCustomerAttributes(fields, state),
        ['values.dx', 'values.note', 'values.rows.0.item'],
      );
      expect(
        missingCustomerAttributes(
          fields,
          state,
          fieldsOff: {'dx': 'feat_clinic', 'rows.item': 'feat_clinic'},
        ),
        ['values.note'],
      );
    });

    test('does not ask for a table whose every column is locked', () {
      final fields = [
        table(
          'rows',
          [f('item', FormFieldType.catalog, required: true)],
          required: true,
        ),
      ];
      expect(
        missingCustomerAttributes(
          fields,
          {},
          fieldsOff: {'rows.item': 'feat_clinic'},
        ),
        isEmpty,
      );
      expect(missingCustomerAttributes(fields, {}), ['values.rows']);
    });
  });

  group('customerAttributeScreenPath', () {
    final fields = [
      table('obat', [f('nama', FormFieldType.text)]),
    ];

    test('turns a row of the sent list back into the row on the screen', () {
      final state = {
        'obat': [
          <String, Object?>{},
          {'nama': 'A'},
          {'nama': ''},
          {'nama': 'B'},
        ],
      };
      expect(
        customerAttributeScreenPath('values.obat.0.nama', fields, state),
        'values.obat.1.nama',
      );
      expect(
        customerAttributeScreenPath('values.obat.1.nama', fields, state),
        'values.obat.3.nama',
      );
    });

    test('leaves any other path alone', () {
      for (final path in ['values.a', 'name', 'values.obat']) {
        expect(
          customerAttributeScreenPath(path, fields, {
            'obat': [<String, Object?>{}],
          }),
          path,
        );
      }
    });
  });

  // Oracle: `use-contact-attributes.ts` with `requiredOnly`.
  group('askedCustomerAttributes', () {
    test('only the required fields that take an answer', () {
      final asked = askedCustomerAttributes(
        ContactAttributesDefinition(
          templateId: 't',
          templateVersionId: 'v',
          name: 'Pasien',
          fields: [
            f('s', FormFieldType.section, required: true),
            f('a', FormFieldType.text, required: true),
            f('b', FormFieldType.text),
            f('dx', FormFieldType.catalog, required: true),
          ],
          fieldsOff: const {'dx': 'feat_clinic'},
        ),
      );
      expect([for (final field in asked) field.key], ['a']);
    });

    test('none without a template', () {
      expect(askedCustomerAttributes(null), isEmpty);
    });

    // It cannot be drawn, so asking for it would lock the form; the server refuses the save and
    // its sentence is shown.
    test('not a field of a kind this build does not know', () {
      final asked = askedCustomerAttributes(
        ContactAttributesDefinition(
          templateId: 't',
          templateVersionId: 'v',
          name: 'Pasien',
          fields: [f('x', null, required: true)],
        ),
      );
      expect(asked, isEmpty);
    });
  });

  group('customerAttributePaths', () {
    test('every path the server may name for the asked fields', () {
      final fields = [
        f('a', FormFieldType.text),
        table('t', [f('x', FormFieldType.text), f('y', FormFieldType.text)]),
      ];
      expect(
        customerAttributePaths(fields, {
          't': [
            {'x': '1'},
          ],
        }),
        ['values.a', 'values.t', 'values.t.0.x', 'values.t.0.y'],
      );
    });
  });
}
