/*
 * Copyright (c) Portalnesia - All Rights Reserved
 * Unauthorized copying of this file, via any medium is strictly prohibited
 * Proprietary and confidential
 * Written by Putu Aditya <aditya@portalnesia.com>
 */

// The contact attributes a cashier fills in when adding a customer: which fields are asked, what
// is still missing, and the payload.
//
// Ported from `entryValuesPayload`, `missingRequired` and `remapServerPath` in
// `finnesia-monorepo/apps/web/src/lib/form-entry.ts`, and the `requiredOnly` rules of
// `use-contact-attributes.ts`. Editing a stored entry and diagrams stay behind: the till only adds
// customers, and a diagram cannot be a contact attribute.
//
// What the form holds per field key, by type:
//
// - text, textarea, date (`YYYY-MM-DD`), time (`HH:MM`): a String
// - number: a num, null while empty
// - checkbox: a bool, null while untouched
// - select: a String, or `{'value': otherFormValue, 'other': typed}`
// - multiselect: a List<String>
// - catalog: an id or a Map with an `id`, or a list of them
// - file: a list of ids or of Maps with an `id`
// - table: a List of rows, each a Map by column key

import 'package:pn_types/src/forms.dart';

/// The value of a select answered with typed text. `OTHER_VALUE` in the source.
const otherFormValue = '__other__';

/// The answer to one field, or null when there is none. `cleanValue` in the source.
Object? _clean(FormFieldDef field, Object? value) {
  switch (field.type) {
    case FormFieldType.text:
    case FormFieldType.textarea:
    case FormFieldType.date:
    case FormFieldType.time:
      return _text(value);
    case FormFieldType.number:
      return value is num && value.isFinite ? value : null;
    case FormFieldType.checkbox:
      return value is bool ? value : null;
    case FormFieldType.select:
      if (value is! Map) return _text(value);
      if (value['value'] != otherFormValue) return _text(value['value']);
      final other = _text(value['other']);
      return other == null ? null : {'value': otherFormValue, 'other': other};
    case FormFieldType.multiselect:
      return _filledList([
        if (value is List)
          for (final v in value)
            if (v is String && v.isNotEmpty) v,
      ]);
    case FormFieldType.catalog:
      return value is List ? _filledList(value.map(_id)) : _id(value);
    case FormFieldType.file:
      return value is List ? _filledList(value.map(_id)) : null;
    case FormFieldType.table:
      return _filledList([
        for (final row in _rows(value)) _row(field, row),
      ]);
    case FormFieldType.section:
    case FormFieldType.diagram:
    case null:
      return null;
  }
}

String? _text(Object? value) {
  if (value is! String) return null;
  final trimmed = value.trim();
  return trimmed.isEmpty ? null : trimmed;
}

String? _id(Object? value) {
  final id = value is Map ? value['id'] : value;
  return id is String ? id : null;
}

List<Object>? _filledList(Iterable<Object?> values) {
  final filled = values.nonNulls.toList();
  return filled.isEmpty ? null : filled;
}

List<Map<Object?, Object?>> _rows(Object? value) => [
      if (value is List)
        for (final row in value) row is Map ? row : const {},
    ];

/// A row with only its answered columns; null when none is.
Map<String, Object?>? _row(FormFieldDef table, Map<Object?, Object?> row) {
  final cleaned = <String, Object?>{
    for (final column in table.config.columns)
      if (_clean(column, row[column.key]) case final value?) column.key: value,
  };
  return cleaned.isEmpty ? null : cleaned;
}

/// Whether the till can put [field] on its form: not a heading, a diagram, or a type this build does
/// not know.
bool _canAsk(FormFieldDef field) => switch (field.type) {
      null || FormFieldType.section || FormFieldType.diagram => false,
      _ => true,
    };

/// The fields a cashier is asked: only the required ones, without headings and without a field
/// whose add-on is off (the server takes no answer for it). None without a template.
///
/// A field the till cannot draw is not asked either; the server's refusal then says what is
/// missing.
List<FormFieldDef> askedCustomerAttributes(
  ContactAttributesDefinition? definition,
) =>
    [
      if (definition != null)
        for (final field in definition.fields)
          if (field.required &&
              _canAsk(field) &&
              !definition.fieldsOff.containsKey(field.key))
            field,
    ];

/// The answers as `POSQuickCustomerDTO.attributes`, unanswered fields left out. Empty means the
/// key stays off the request.
Map<String, Object?> customerAttributesPayload(
  List<FormFieldDef> fields,
  Map<String, Object?> state,
) =>
    {
      for (final field in fields)
        if (_clean(field, state[field.key]) case final value?) field.key: value,
    };

/// The required fields still empty, by the path the server uses: `values.<key>`, or
/// `values.<table>.<row>.<column>` with the row as it stands on the screen.
///
/// A required file is left to the server unless [filesRequired], as on the web till.
List<String> missingCustomerAttributes(
  List<FormFieldDef> fields,
  Map<String, Object?> state, {
  Map<String, String> fieldsOff = const {},
  bool filesRequired = false,
}) {
  final paths = <String>[];
  for (final field in fields) {
    if (!_canAsk(field) || fieldsOff.containsKey(field.key)) {
      continue;
    }
    if (field.type != FormFieldType.table) {
      if (!field.required) continue;
      if (field.type == FormFieldType.file && !filesRequired) continue;
      final answer = _clean(field, state[field.key]);
      // An unticked required box is a statement not agreed to.
      if (answer == null || answer == false) paths.add('values.${field.key}');
      continue;
    }
    final columns = [
      for (final c in field.config.columns)
        if (!fieldsOff.containsKey('${field.key}.${c.key}')) c,
    ];
    if (columns.isEmpty && field.config.columns.isNotEmpty) continue;
    final rows = _rows(state[field.key]);
    if (field.required && _clean(field, rows) == null) {
      paths.add('values.${field.key}');
      continue;
    }
    for (final (i, row) in rows.indexed) {
      if (_row(field, row) == null) continue;
      for (final column in columns) {
        if (column.required && _clean(column, row[column.key]) == null) {
          paths.add('values.${field.key}.$i.${column.key}');
        }
      }
    }
  }
  return paths;
}

/// A server path with its row counted as on the screen. Empty rows are not sent, so the server
/// counts only the filled ones. Any other path comes back as it is.
String customerAttributeScreenPath(
  String path,
  List<FormFieldDef> fields,
  Map<String, Object?> state,
) {
  final parts = path.split('.');
  if (parts.length != 4 || parts.first != 'values') return path;
  final sent = int.tryParse(parts[2]);
  final table = fields
      .where((f) => f.key == parts[1] && f.type == FormFieldType.table)
      .firstOrNull;
  if (sent == null || table == null) return path;
  final filled = [
    for (final (i, row) in _rows(state[table.key]).indexed)
      if (_row(table, row) != null) i,
  ];
  if (sent < 0 || sent >= filled.length) return path;
  return 'values.${table.key}.${filled[sent]}.${parts[3]}';
}

/// Every path the server may name for [fields], so a save error on one of them is known to have a
/// place on the form. Rows are counted as sent; see [customerAttributeScreenPath].
List<String> customerAttributePaths(
  List<FormFieldDef> fields,
  Map<String, Object?> state,
) =>
    [
      for (final field in fields) ...[
        'values.${field.key}',
        if (field.type == FormFieldType.table)
          for (var i = 0; i < _rows(state[field.key]).length; i++)
            for (final column in field.config.columns)
              'values.${field.key}.$i.${column.key}',
      ],
    ];
