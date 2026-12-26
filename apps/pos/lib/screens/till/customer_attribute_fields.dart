/*
 * Copyright (c) Portalnesia - All Rights Reserved
 * Unauthorized copying of this file, via any medium is strictly prohibited
 * Proprietary and confidential
 * Written by Putu Aditya <aditya@portalnesia.com>
 */

import 'package:flutter/material.dart';
import 'package:pos/l10n/app_localizations.dart';
import 'package:pos/screens/common/form_entry_fields.dart';
import 'package:pos/till/customer_attributes_form.dart';

/// The attribute fields of the new-customer form, under their own title.
class CustomerAttributeFields extends StatelessWidget {
  const CustomerAttributeFields({super.key, required this.form});

  final CustomerAttributesForm form;

  @override
  Widget build(BuildContext context) => ListenableBuilder(
    listenable: form,
    builder: (context, _) {
      final l10n = L10n.of(context);
      if (form.loading) {
        return Padding(
          padding: const EdgeInsets.only(top: 12),
          child: Text(l10n.commonLoading),
        );
      }
      if (form.fields.isEmpty) return const SizedBox.shrink();
      return Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          const SizedBox(height: 16),
          Semantics(
            header: true,
            child: Text(
              l10n.attributesTitle,
              style: Theme.of(context).textTheme.titleSmall,
            ),
          ),
          FormEntryFields(form: form, webOnly: l10n.attributeFileOnWeb),
        ],
      );
    },
  );
}
