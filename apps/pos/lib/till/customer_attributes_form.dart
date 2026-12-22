/*
 * Copyright (c) Portalnesia - All Rights Reserved
 * Unauthorized copying of this file, via any medium is strictly prohibited
 * Proprietary and confidential
 * Written by Putu Aditya <aditya@portalnesia.com>
 */

import 'package:flutter/foundation.dart';
import 'package:pn_pos/src/pos_customer_attributes.dart';
import 'package:pn_types/src/api/client.dart';
import 'package:pn_types/src/api/endpoints/pos.dart';
import 'package:pn_types/src/forms.dart';
import 'package:pos/state/loadable.dart';

/// The contact attributes of the new-customer form: the fields asked, what was answered, and
/// what is wrong with each answer, by the server's path (`values.<key>`).
class CustomerAttributesForm extends ChangeNotifier {
  CustomerAttributesForm(this.client);

  final ApiClient client;

  /// Empty without an active template, while loading, and when the definition cannot be read:
  /// the form then saves as before and the server says what is missing, as on the web.
  List<FormFieldDef> fields = const [];
  Map<String, String> fieldsOff = const {};
  bool loading = false;

  /// The answers, by field key. A table's answer is a list of rows, each such a map.
  final Map<String, Object?> values = {};

  /// Paths left empty that are required.
  Set<String> missing = {};

  /// The server's message for each path it refused, rows counted as on screen.
  Map<String, String> refused = {};

  bool _disposed = false;

  Future<void> load() async {
    loading = true;
    notifyListeners();
    try {
      final definition = await PosApi.customerAttributes(client);
      fields = askedCustomerAttributes(definition);
      fieldsOff = definition?.fieldsOff ?? const {};
    } on Object catch (error) {
      if (!isServerOrNetworkFailure(error)) rethrow;
    } finally {
      loading = false;
      if (!_disposed) notifyListeners();
    }
  }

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
    missing = missingCustomerAttributes(
      fields,
      values,
      fieldsOff: fieldsOff,
    ).toSet();
    refused = {};
    notifyListeners();
    return missing.isEmpty;
  }

  Map<String, Object?> get payload => customerAttributesPayload(fields, values);

  /// The paths the server may name, for [showRefused] and to know a refusal stands on a field.
  List<String> get paths => customerAttributePaths(fields, values);

  void showRefused(Map<String, String> byPath) {
    refused = {
      for (final MapEntry(:key, :value) in byPath.entries)
        customerAttributeScreenPath(key, fields, values): value,
    };
    notifyListeners();
  }

  @override
  void dispose() {
    _disposed = true;
    super.dispose();
  }
}
