/*
 * Copyright (c) Portalnesia - All Rights Reserved
 * Unauthorized copying of this file, via any medium is strictly prohibited
 * Proprietary and confidential
 * Written by Putu Aditya <aditya@portalnesia.com>
 */

import 'dart:async';

import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:pn_pos/src/pos_cart.dart';
import 'package:pn_ui/src/theme/app_theme.dart';
import 'package:pn_ui/src/theme/tokens.dart';
import 'package:pos/l10n/app_localizations.dart';
import 'package:pos/screens/till/sales_picker_sheet.dart';
import 'package:pos/till/sales_picker_controller.dart';

/// What saving the note dialog does to a line's salesperson, beside the note itself.
///
/// Sealed, not a nullable pair: leaving it alone, naming one, and clearing it are three
/// different answers, and the caller must not guess which one a missing id means.
sealed class LineSalesChange {
  const LineSalesChange();
}

/// The salesperson stays as it is on the line.
final class LineSalesUnchanged extends LineSalesChange {
  const LineSalesUnchanged();

  @override
  bool operator ==(Object other) => other is LineSalesUnchanged;

  @override
  int get hashCode => runtimeType.hashCode;
}

/// The cashier named this salesperson for the line.
final class LineSalesPicked extends LineSalesChange {
  const LineSalesPicked({required this.id, required this.name});

  final String id;
  final String name;

  @override
  bool operator ==(Object other) =>
      other is LineSalesPicked && other.id == id && other.name == name;

  @override
  int get hashCode => Object.hash(id, name);
}

/// The cashier cleared the line's salesperson: the line follows the bill again.
final class LineSalesCleared extends LineSalesChange {
  const LineSalesCleared();

  @override
  bool operator ==(Object other) => other is LineSalesCleared;

  @override
  int get hashCode => runtimeType.hashCode;
}

/// What the note dialog answers on save: the note typed (possibly empty, which clears
/// it) and what happened to the line's salesperson. Null when the cashier changed
/// their mind, and then neither is applied.
class LineNoteResult {
  const LineNoteResult({required this.note, required this.sales});

  final String note;
  final LineSalesChange sales;

  @override
  bool operator ==(Object other) =>
      other is LineNoteResult && other.note == note && other.sales == sales;

  @override
  int get hashCode => Object.hash(note, sales);
}

/// Asks for the note on one basket line ("tidak pedas"), and, while the sales
/// commission add-on is on, for the line's own salesperson.
///
/// [initial] is the note the line already has; the field takes focus as the dialog
/// opens, so the cashier can type straight away. Without the add-on ([salesOn] off or
/// absent) the dialog is only the note field, exactly as it was.
///
/// The salesperson field names who the line is booked to now: its own, or that it
/// follows the bill's. Tapping it opens the picker and the dialog stays open behind
/// it, so a note half typed is not lost to a salesperson. Saving applies note and
/// salesperson together; cancelling applies neither.
///
/// With [noteLockedReason] the note can be read but not changed (a line a worker billed), and the
/// reason stands under it; the salesperson stays open.
Future<LineNoteResult?> showLineNoteDialog(
  BuildContext context, {
  required String productName,
  String initial = '',
  ValueListenable<bool>? salesOn,
  SalesPickerController? salesPicker,
  ({String? id, String? name})? currentLineSales,
  ({String? id, String? name})? billSales,
  String? noteLockedReason,
}) => showDialog<LineNoteResult>(
  context: context,
  builder: (context) => _LineNoteDialog(
    productName: productName,
    initial: initial,
    salesOn: salesOn,
    salesPicker: salesPicker,
    currentLineSales: currentLineSales,
    billSales: billSales,
    noteLockedReason: noteLockedReason,
  ),
);

class _LineNoteDialog extends StatefulWidget {
  const _LineNoteDialog({
    required this.productName,
    required this.initial,
    this.salesOn,
    this.salesPicker,
    this.currentLineSales,
    this.billSales,
    this.noteLockedReason,
  });

  final String productName;
  final String initial;
  final ValueListenable<bool>? salesOn;
  final SalesPickerController? salesPicker;
  final ({String? id, String? name})? currentLineSales;
  final ({String? id, String? name})? billSales;
  final String? noteLockedReason;

  @override
  State<_LineNoteDialog> createState() => _LineNoteDialogState();
}

class _LineNoteDialogState extends State<_LineNoteDialog> {
  late final _note = TextEditingController(text: widget.initial);
  ({String? id, String? name})? _picked;

  @override
  void dispose() {
    _note.dispose();
    super.dispose();
  }

  /// The salesperson the line is booked to in this dialog: the pick made here, else
  /// the one the line already has.
  ({String? id, String? name}) get _shown =>
      _picked ?? widget.currentLineSales ?? (id: null, name: null);

  LineSalesChange get _change => switch (_picked) {
    null => const LineSalesUnchanged(),
    (:final id, :final name) when id != null && id.isNotEmpty =>
      LineSalesPicked(id: id, name: name ?? ''),
    _ => const LineSalesCleared(),
  };

  /// What a line without a salesperson of its own means: the bill's, named when there is one.
  String _followsBill(L10n l10n) {
    final name = widget.billSales?.name ?? '';
    return name.isEmpty ? l10n.lineSalesNone : l10n.lineSalesFollowsBill(name);
  }

  Future<void> _openPicker() async {
    final picker = widget.salesPicker;
    if (picker == null) return;
    final picked = await showSalesPickerSheet(
      context,
      picker: picker,
      selectedId: _shown.id,
      noneLabel: _followsBill(L10n.of(context)),
    );
    if (!mounted) return;
    switch (picked) {
      case SalesPicked(:final id, :final name):
        setState(() => _picked = (id: id, name: name));
      case SalesCleared():
        setState(() => _picked = (id: null, name: null));
      case null:
        break;
    }
  }

  void _save() =>
      Navigator.of(context)
          .pop(LineNoteResult(note: _note.text, sales: _change));

  @override
  Widget build(BuildContext context) {
    final l10n = L10n.of(context);
    final pn = context.pn;
    final theme = Theme.of(context).textTheme;
    final salesOn = widget.salesOn?.value ?? false;
    final shown = _shown;
    final ownId = shown.id;
    final ownName = shown.name;
    final hasOwn = (ownId ?? '').isNotEmpty;
    final followsBill = hasOwn ? null : _followsBill(l10n);

    return AlertDialog(
      constraints: PnDialog.form,
      title: Text(salesOn ? l10n.lineNoteAndSales : l10n.tillLineNote),
      content: Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          TextField(
            key: const Key('line-note-field'),
            controller: _note,
            autofocus: widget.noteLockedReason == null,
            readOnly: widget.noteLockedReason != null,
            textCapitalization: TextCapitalization.sentences,
            textInputAction: TextInputAction.done,
            // The limit the checkout takes; the server rejects a longer note.
            maxLength: maxLineNoteLength,
            inputFormatters: [
              LengthLimitingTextInputFormatter(maxLineNoteLength),
            ],
            decoration: InputDecoration(
              labelText: l10n.tillLineNoteLabel,
              hintText: l10n.tillLineNoteHint,
              helperText: switch (widget.noteLockedReason) {
                null => widget.productName,
                final reason => '${widget.productName}\n$reason',
              },
              helperMaxLines: 4,
            ),
            onSubmitted: (_) => _save(),
          ),
          if (salesOn) ...[
            const SizedBox(height: 16),
            Text(l10n.salesPerson, style: theme.labelLarge),
            const SizedBox(height: 8),
            // The field the note field's twin: one tap target that opens the picker,
            // naming who the line is booked to. Its words are the bill's when the line
            // has none of its own, which is what an unset salesperson means.
            Material(
              color: pn.surfaceMuted,
              clipBehavior: Clip.antiAlias,
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(PnRadius.control),
                side: BorderSide(color: pn.border),
              ),
              child: InkWell(
                key: const Key('line-sales-field'),
                onTap: widget.salesPicker == null ? null : _openPicker,
                child: ConstrainedBox(
                  constraints: const BoxConstraints(minHeight: PnTouch.primary),
                  child: Row(
                    children: [
                      const SizedBox(width: 12),
                      Expanded(
                        child: Text(
                          followsBill ??
                              (ownName == null || ownName.isEmpty
                                  ? l10n.salesPerson
                                  : ownName),
                          style: hasOwn
                              ? theme.titleSmall
                              : theme.bodyMedium!.copyWith(color: pn.inkMuted),
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                        ),
                      ),
                      Icon(Icons.arrow_drop_down, color: pn.inkMuted),
                      const SizedBox(width: 8),
                    ],
                  ),
                ),
              ),
            ),
          ],
        ],
      ),
      actions: [
        TextButton(
          onPressed: () => Navigator.of(context).pop(),
          child: Text(l10n.commonCancel),
        ),
        FilledButton(
          key: const Key('line-note-save'),
          onPressed: _save,
          child: Text(l10n.commonSave),
        ),
      ],
    );
  }
}
