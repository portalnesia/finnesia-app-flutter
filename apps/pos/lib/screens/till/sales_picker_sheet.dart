/*
 * Copyright (c) Portalnesia - All Rights Reserved
 * Unauthorized copying of this file, via any medium is strictly prohibited
 * Proprietary and confidential
 * Written by Putu Aditya <aditya@portalnesia.com>
 */

import 'dart:async';

import 'package:flutter/material.dart';
import 'package:pn_pos/src/pos_transaction_detail.dart';
import 'package:pn_types/src/api/transport.dart';
import 'package:pn_ui/src/theme/app_theme.dart';
import 'package:pn_ui/src/widgets/state_view.dart';
import 'package:pos/l10n/app_localizations.dart';
import 'package:pos/screens/till/pos_sheet.dart';
import 'package:pos/state/loadable.dart';
import 'package:pos/till/sales_picker_controller.dart';

/// What picking a salesperson answers: the person, or nobody (the way to clear one).
///
/// Sealed, not two nullable fields: a pick is a person or the absence of one, and the
/// caller reads it with one `switch` instead of testing an id it was never handed.
sealed class SalesPickerResult {
  const SalesPickerResult();
}

/// The salesperson the cashier tapped.
final class SalesPicked extends SalesPickerResult {
  const SalesPicked({required this.id, required this.name});

  final String id;
  final String name;

  @override
  bool operator ==(Object other) =>
      other is SalesPicked && other.id == id && other.name == name;

  @override
  int get hashCode => Object.hash(id, name);
}

/// "Tanpa Sales": the cashier asked for no salesperson on this sale or line.
final class SalesCleared extends SalesPickerResult {
  const SalesCleared();

  @override
  bool operator ==(Object other) => other is SalesCleared;

  @override
  int get hashCode => runtimeType.hashCode;
}

/// The words this sheet needs, handed in by a caller that has them (`style.md` §7.1):
/// a reusable widget does not read a translation of its own.
class SalesPickerLabels {
  const SalesPickerLabels({
    required this.title,
    required this.searchHint,
    required this.noneLabel,
    required this.emptyText,
    required this.loadingText,
    required this.closeLabel,
    required this.retryLabel,
    required this.failedText,
    required this.offlineText,
  });

  final String title;
  final String searchHint;
  final String noneLabel;
  final String emptyText;
  final String loadingText;
  final String closeLabel;
  final String retryLabel;
  final String failedText;

  /// Why there is nobody to pick offline: the list was never read on this tablet.
  final String offlineText;
}

SalesPickerLabels salesPickerLabelsOf(
  L10n l10n, {
  String? noneLabel,
}) => SalesPickerLabels(
  title: l10n.salesPerson,
  searchHint: l10n.salesPersonSearch,
  noneLabel: noneLabel ?? l10n.noSalesPerson,
  emptyText: l10n.salesPersonEmpty,
  loadingText: l10n.commonLoading,
  closeLabel: l10n.commonClose,
  retryLabel: l10n.commonRetry,
  // No salesperson-specific failed sentence exists in the dictionary; the generic one
  // is what every other failed read uses when it has no wording of its own (the
  // customer picker's does, and says so in its own key).
  failedText: l10n.commonLoadFailed,
  offlineText: l10n.salesPersonOffline,
);

/// Picks the salesperson for a sale or a line, in a sheet of its own.
///
/// A separate surface, like the customer picker: drawn in the sheet that calls it, the
/// list would push every field under it off the screen. There is no add button (K8): a
/// salesperson is created in the back office, and a till button the server never lets
/// this device use would be worse than none (R-26).
///
/// [SalesPicked] or [SalesCleared] when the cashier chose, null when they closed it
/// without choosing: closing leaves the salesperson as it was. Shown as a sheet (the
/// detail's own shape) and the caller turns its answer into its own setter.
///
/// [selectedId] is the salesperson there now, ticked in the list; null or empty ticks the
/// empty choice. [noneLabel] names that choice where it means something else than nobody: on
/// a line it goes back to the bill's salesperson.
Future<SalesPickerResult?> showSalesPickerSheet(
  BuildContext context, {
  required SalesPickerController picker,
  required String? selectedId,
  String? noneLabel,
}) async {
  final l10n = L10n.of(context);
  final result = await showPosSheet<SalesPickerResult>(
    context,
    heightFactor: 0.9,
    builder: (context) => SalesPickerSheetBody(
      picker: picker,
      labels: salesPickerLabelsOf(l10n, noneLabel: noneLabel),
      onPick: (result) => Navigator.of(context).pop(result),
      selectedId: selectedId,
    ),
  );
  // The next opening lists everyone, not whatever this one was searching for.
  if (picker.search.isNotEmpty) picker.setQuery('');
  return result;
}

class SalesPickerSheetBody extends StatefulWidget {
  const SalesPickerSheetBody({
    super.key,
    required this.picker,
    required this.labels,
    required this.onPick,
    this.selectedId,
  });

  final SalesPickerController picker;
  final SalesPickerLabels labels;
  final ValueChanged<SalesPickerResult> onPick;

  /// The salesperson already on the sale or line, ticked in the list.
  final String? selectedId;

  @override
  State<SalesPickerSheetBody> createState() => _SalesPickerSheetBodyState();
}

class _SalesPickerSheetBodyState extends State<SalesPickerSheetBody> {
  late final _search = TextEditingController(text: widget.picker.search);

  @override
  void initState() {
    super.initState();
    // Not awaited: the sheet draws its own loading state, and a bug it rethrows stays loud.
    unawaited(widget.picker.open());
  }

  @override
  void dispose() {
    _search.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final pn = context.pn;
    final labels = widget.labels;
    final picker = widget.picker;
    final selectedId = widget.selectedId ?? '';
    final none = selectedId.isEmpty;

    // Without the inset the last rows would sit behind the keyboard while searching.
    return Padding(
      padding: EdgeInsets.only(bottom: MediaQuery.viewInsetsOf(context).bottom),
      child: ListenableBuilder(
        listenable: picker,
        builder: (context, _) => Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            PosSheetHeader(title: labels.title),
            Padding(
              padding: const EdgeInsets.fromLTRB(16, 12, 16, 8),
              child: TextField(
                key: const Key('sales-search'),
                controller: _search,
                textInputAction: TextInputAction.search,
                decoration: InputDecoration(
                  hintText: labels.searchHint,
                  prefixIcon: const Icon(Icons.search),
                ),
                onChanged: picker.setQuery,
              ),
            ),
            // The empty choice, always on top: it is the one that does not depend on what the
            // server answered, so it stays reachable offline and empty.
            ListTile(
              key: const Key('sales-none'),
              leading: Icon(
                Icons.person_off_outlined,
                color: none
                    ? Theme.of(context).colorScheme.primary
                    : pn.inkMuted,
              ),
              title: Text(labels.noneLabel),
              selected: none,
              trailing: none ? const Icon(Icons.check) : null,
              onTap: () => widget.onPick(const SalesCleared()),
            ),
            const Divider(height: 1),
            Expanded(
              child: _Results(
                picker: picker,
                labels: labels,
                selectedId: selectedId,
                onPick: widget.onPick,
              ),
            ),
          ],
        ),
      ),
    );
  }
}

/// What the picker's read is showing: the salespeople, still loading, or why there are none.
class _Results extends StatelessWidget {
  const _Results({
    required this.picker,
    required this.labels,
    required this.selectedId,
    required this.onPick,
  });

  final SalesPickerController picker;
  final SalesPickerLabels labels;
  final String selectedId;
  final ValueChanged<SalesPickerResult> onPick;

  @override
  Widget build(BuildContext context) {
    final pn = context.pn;
    final theme = Theme.of(context).textTheme;

    return switch (picker.state) {
      Loading() => Center(
        key: const Key('sales-loading'),
        child: Padding(
          padding: const EdgeInsets.all(24),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              const CircularProgressIndicator(),
              const SizedBox(height: 16),
              Text(labels.loadingText, style: theme.bodyLarge),
            ],
          ),
        ),
      ),
      Failed(:final error) => StateView(
        key: const Key('sales-failed'),
        title: error is TransportException
            ? labels.offlineText
            : failedReadText(error, labels.failedText),
        actionLabel: labels.retryLabel,
        onAction: () => unawaited(picker.retry()),
      ),
      Ready(:final data) when data.isEmpty => Center(
        child: Text(
          labels.emptyText,
          textAlign: TextAlign.center,
          style: theme.bodyMedium!.copyWith(color: pn.inkMuted),
        ),
      ),
      // Built as it scrolls: a page is up to fifty rows, and a tablet draws a dozen.
      Ready(:final data) => ListView.separated(
        key: const Key('sales-list'),
        itemCount: data.length,
        separatorBuilder: (_, _) => Divider(height: 1, color: pn.border),
        itemBuilder: (context, index) {
          final row = data[index];
          final isCurrent = row.id == selectedId;
          return ListTile(
            key: ValueKey('sales-${row.id}'),
            title: Text(row.name, maxLines: 1, overflow: TextOverflow.ellipsis),
            subtitle: (row.code ?? '').isEmpty ? null : Text(row.code!),
            selected: isCurrent,
            trailing: isCurrent ? const Icon(Icons.check) : null,
            onTap: () => onPick(SalesPicked(id: row.id, name: row.name)),
          );
        },
      ),
    };
  }
}

/// What [detail] carries as a salesperson, for a caller that ticks the current one.
({String? id, String? name}) billSalesOf(TransactionDetail detail) => (
  id: detail.salesId.isEmpty ? null : detail.salesId,
  name: detail.salesName,
);
