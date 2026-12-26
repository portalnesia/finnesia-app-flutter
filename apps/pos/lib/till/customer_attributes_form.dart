/*
 * Copyright (c) Portalnesia - All Rights Reserved
 * Unauthorized copying of this file, via any medium is strictly prohibited
 * Proprietary and confidential
 * Written by Putu Aditya <aditya@portalnesia.com>
 */

import 'package:pn_pos/src/pos_form_entry.dart';
import 'package:pn_types/src/api/endpoints/pos.dart';
import 'package:pos/forms/form_entry_controller.dart';
import 'package:pos/state/loadable.dart';

/// The contact attributes of the new-customer form.
///
/// No fields without an active template, while loading, and when the definition cannot be read:
/// the form then saves as before and the server says what is missing, as on the web.
class CustomerAttributesForm extends FormEntryController {
  CustomerAttributesForm(super.client);

  bool loading = false;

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

  @override
  void dispose() {
    _disposed = true;
    super.dispose();
  }
}
