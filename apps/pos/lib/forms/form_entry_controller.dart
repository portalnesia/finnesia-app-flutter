/*
 * Copyright (c) Portalnesia - All Rights Reserved
 * Unauthorized copying of this file, via any medium is strictly prohibited
 * Proprietary and confidential
 * Written by Putu Aditya <aditya@portalnesia.com>
 */

import 'package:flutter/foundation.dart';
import 'package:pn_pos/src/pos_form_entry.dart';
import 'package:pn_types/src/api/client.dart';
import 'package:pn_types/src/forms.dart';

/// One form being filled in: the fields asked, what was answered, and what is wrong with each
/// answer, by the server's path (`values.<key>`). Drawn by `FormEntryFields`.
class FormEntryController extends ChangeNotifier {
  FormEntryController(
    this.client, {
    this.fields = const [],
    this.fieldsOff = const {},
  });

  /// What a catalog field searches with.
  final ApiClient client;

  List<FormFieldDef> fields;

  /// The fields (`<key>`, or `<table>.<column>`) whose add-on is off.
  Map<String, String> fieldsOff;

  /// The answers, by field key. A table's answer is a list of rows, each such a map.
  final Map<String, Object?> values = {};

  /// Paths left empty that are required.
  Set<String> missing = {};

  /// The server's message for each path it refused, rows counted as on screen.
  Map<String, String> refused = {};

  /// [holder] is [values], or the row of a table that [path] points into.
  void answer(
    Map<String, Object?> holder,
    String key,
    String path,
    Object? value,
  ) {
    holder[key] = value;
    final table = path.split('.').take(2).join('.');
    for (final at in [path, table]) {
      missing.remove(at);
      refused.remove(at);
    }
    notifyListeners();
  }

  List<Map<String, Object?>> rows(String key) =>
      values[key] as List<Map<String, Object?>>? ?? const [];

  void addRow(String key) => _setRows(key, [...rows(key), {}]);

  void removeRow(String key, int index) =>
      _setRows(key, [...rows(key)]..removeAt(index));

  void _setRows(String key, List<Map<String, Object?>> next) {
    values[key] = next;
    // The errors of this table name rows by position, which has just changed.
    final prefix = 'values.$key';
    bool ofTable(String path) => path == prefix || path.startsWith('$prefix.');
    missing.removeWhere(ofTable);
    refused.removeWhere((path, _) => ofTable(path));
    notifyListeners();
  }

  /// Marks the required answers still empty. True when there are none.
  bool check() {
    missing = missingFormAnswers(fields, values, fieldsOff: fieldsOff).toSet();
    refused = {};
    notifyListeners();
    return missing.isEmpty;
  }

  Map<String, Object?> get payload => formEntryPayload(fields, values);

  /// The paths the server may name, for [showRefused] and to know a refusal stands on a field.
  List<String> get paths => formEntryPaths(fields, values);

  void showRefused(Map<String, String> byPath) {
    refused = {
      for (final MapEntry(:key, :value) in byPath.entries)
        formEntryScreenPath(key, fields, values): value,
    };
    notifyListeners();
  }
}
