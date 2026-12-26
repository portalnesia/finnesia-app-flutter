/*
 * Copyright (c) Portalnesia - All Rights Reserved
 * Unauthorized copying of this file, via any medium is strictly prohibited
 * Proprietary and confidential
 * Written by Putu Aditya <aditya@portalnesia.com>
 */

import 'package:flutter/material.dart';
import 'package:pn_types/src/pos_shift.dart';
import 'package:pn_ui/src/theme/app_theme.dart';
import 'package:pos/l10n/app_localizations.dart';
import 'package:pos/screens/common/form_entry_fields.dart';
import 'package:pos/shift/shift_forms_controller.dart';
import 'package:pos/state/loadable.dart';

/// The forms filled with a shift, under its cash. Nothing when there are none.
class ShiftFormsSection extends StatelessWidget {
  const ShiftFormsSection({super.key, required this.forms});

  final ShiftFormsController forms;

  @override
  Widget build(BuildContext context) => ListenableBuilder(
    listenable: forms,
    builder: (context, _) {
      final l10n = L10n.of(context);
      return switch (forms.state) {
        Loading() => Padding(
          padding: const EdgeInsets.only(top: 24),
          child: Text(l10n.commonLoading),
        ),
        Failed(:final error) => Padding(
          padding: const EdgeInsets.only(top: 24),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Semantics(
                liveRegion: true,
                child: Text(
                  failedReadText(error, l10n.shiftFormsLoadFailed),
                  style: Theme.of(context).textTheme.bodyMedium!
                      .copyWith(color: context.pn.errorText),
                ),
              ),
              const SizedBox(height: 8),
              OutlinedButton(
                onPressed: forms.load,
                child: Text(l10n.commonRetry),
              ),
            ],
          ),
        ),
        Ready(:final data) => Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            for (final entry in data)
              _ShiftForm(key: ObjectKey(entry), entry: entry),
          ],
        ),
      };
    },
  );
}

class _ShiftForm extends StatelessWidget {
  const _ShiftForm({super.key, required this.entry});

  final ShiftFormEntry entry;

  @override
  Widget build(BuildContext context) {
    final l10n = L10n.of(context);
    final theme = Theme.of(context).textTheme;
    final POSShiftForm(:name, :required) = entry.form;
    return Padding(
      padding: const EdgeInsets.only(top: 24),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Semantics(
            header: true,
            child: Text(
              required ? l10n.attributeRequiredLabel(name) : name,
              style: theme.titleMedium,
            ),
          ),
          if (!required) ...[
            const SizedBox(height: 4),
            Text(
              l10n.shiftFormOptional,
              style: theme.bodyMedium!.copyWith(color: context.pn.inkMuted),
            ),
          ],
          FormEntryFields(form: entry, webOnly: l10n.shiftFormWebOnly),
        ],
      ),
    );
  }
}

/// Said by the button: which forms have an answer to look at again, since a long one leaves it out
/// of view.
class ShiftFormsProblem extends StatelessWidget {
  const ShiftFormsProblem({super.key, required this.forms});

  final ShiftFormsController forms;

  @override
  Widget build(BuildContext context) => ListenableBuilder(
    listenable: forms,
    builder: (context, _) {
      final names = forms.withProblems;
      if (names.isEmpty) return const SizedBox.shrink();
      return Padding(
        padding: const EdgeInsets.only(bottom: 12),
        child: Semantics(
          liveRegion: true,
          child: Text(
            L10n.of(context).shiftFormsCheck(names.join(', ')),
            style: Theme.of(context).textTheme.bodyMedium!
                .copyWith(color: context.pn.errorText),
          ),
        ),
      );
    },
  );
}
