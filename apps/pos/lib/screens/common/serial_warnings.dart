/*
 * Copyright (c) Portalnesia - All Rights Reserved
 * Unauthorized copying of this file, via any medium is strictly prohibited
 * Proprietary and confidential
 * Written by Putu Aditya <aditya@portalnesia.com>
 */

import 'package:flutter/material.dart';
import 'package:intl/intl.dart';
import 'package:pn_pos/src/format.dart' show posNumberLocale;
import 'package:pn_pos/src/pos_serial_warning.dart';
import 'package:pn_pos/src/pos_serial_warning_store.dart';
import 'package:pn_ui/src/theme/app_theme.dart';
import 'package:pos/l10n/app_localizations.dart';

/// Where the screens that tell about dropped numbers find them: the queue screen, the sales of a
/// shift and a sale's detail all read the same store, and none of them is built by the screen that
/// knows it (the queue screen is pushed from four places).
///
/// The till puts one above its navigator once, with the store and the company of the session.
/// Absent, a screen shows no notes: a build without the add-on has nothing to tell.
class SerialWarningsScope extends InheritedWidget {
  const SerialWarningsScope({
    super.key,
    required this.store,
    required this.companyId,
    required super.child,
  });

  final SerialWarningStore store;
  final String companyId;

  static SerialWarningsScope? maybeOf(BuildContext context) =>
      context.dependOnInheritedWidgetOfExactType<SerialWarningsScope>();

  @override
  bool updateShouldNotify(SerialWarningsScope oldWidget) =>
      store != oldWidget.store || companyId != oldWidget.companyId;
}

// The till's number locale, as `discount_input.dart` reads it: the web's `formatCount` writes in
// the company's number locale (`id-ID` by default), not in the cashier's language.
final _count = NumberFormat.decimalPattern(posNumberLocale);
final _countInput = NumberFormat.decimalPattern(posNumberLocale)
  ..turnOffGrouping();

/// A quantity in a sentence about serial or production numbers (`formatCount` of the web):
/// `1,5`, `1.200`.
String formatSerialCount(num value) => _count.format(value);

/// A quantity put in a field the cashier types into: the decimal comma without thousands
/// separators, so the field reads back what it shows (`1200`, `2,5`).
String formatSerialCountInput(num value) => _countInput.format(value);

/// The words for why the server dropped a number (`reasonKey` of `pos-serial-warnings.tsx`).
String serialReasonText(L10n l10n, String code) =>
    switch (serialWarningReason(code)) {
      SerialWarningReason.notAvailable => l10n.serialReasonNotAvailable,
      SerialWarningReason.featureOff => l10n.serialReasonFeatureOff,
      SerialWarningReason.duplicate => l10n.serialReasonDuplicate,
      SerialWarningReason.other => l10n.serialReasonOther,
    };

/// One row per number the server dropped, with its goods and why, and what to do next.
class SerialWarningRows extends StatelessWidget {
  const SerialWarningRows({super.key, required this.entry});

  final SerialWarningEntry entry;

  @override
  Widget build(BuildContext context) {
    final l10n = L10n.of(context);
    final theme = Theme.of(context).textTheme;
    final error = Theme.of(context).colorScheme.error;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        for (final w in entry.warnings)
          Padding(
            padding: const EdgeInsets.only(bottom: 2),
            child: Text(
              l10n.serialWarningRow(
                serialWarningItemName(entry, w) ??
                    l10n.serialWarningLine('${w.lineNo}'),
                w.number,
                serialReasonText(l10n, w.code),
              ),
              style: theme.bodyMedium!.copyWith(color: error),
            ),
          ),
        const SizedBox(height: 4),
        Text(
          l10n.serialWarnedHint,
          style: theme.bodySmall!.copyWith(color: context.pn.inkMuted),
        ),
      ],
    );
  }
}
