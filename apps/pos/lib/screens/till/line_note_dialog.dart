/*
 * Copyright (c) Portalnesia - All Rights Reserved
 * Unauthorized copying of this file, via any medium is strictly prohibited
 * Proprietary and confidential
 * Written by Putu Aditya <aditya@portalnesia.com>
 */

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:pn_pos/src/pos_cart.dart';
import 'package:pn_ui/src/theme/tokens.dart';
import 'package:pos/l10n/app_localizations.dart';

/// Asks for the note on one basket line ("tidak pedas"). Resolves to the text typed (possibly
/// empty, which clears the note), or null when the cashier changed their mind.
///
/// [initial] is the note the line already has. The field takes focus as the dialog opens, so the
/// cashier can type straight away.
Future<String?> showLineNoteDialog(
  BuildContext context, {
  required String productName,
  String initial = '',
}) => showDialog<String>(
  context: context,
  builder: (context) =>
      _LineNoteDialog(productName: productName, initial: initial),
);

class _LineNoteDialog extends StatefulWidget {
  const _LineNoteDialog({required this.productName, required this.initial});

  final String productName;
  final String initial;

  @override
  State<_LineNoteDialog> createState() => _LineNoteDialogState();
}

class _LineNoteDialogState extends State<_LineNoteDialog> {
  late final _note = TextEditingController(text: widget.initial);

  @override
  void dispose() {
    _note.dispose();
    super.dispose();
  }

  void _save() => Navigator.of(context).pop(_note.text);

  @override
  Widget build(BuildContext context) {
    final l10n = L10n.of(context);
    return AlertDialog(
      constraints: PnDialog.form,
      title: Text(l10n.tillLineNote),
      content: TextField(
        key: const Key('line-note-field'),
        controller: _note,
        autofocus: true,
        textCapitalization: TextCapitalization.sentences,
        textInputAction: TextInputAction.done,
        // The limit the checkout takes; the server rejects a longer note.
        maxLength: maxLineNoteLength,
        inputFormatters: [LengthLimitingTextInputFormatter(maxLineNoteLength)],
        decoration: InputDecoration(
          labelText: l10n.tillLineNoteLabel,
          hintText: l10n.tillLineNoteHint,
          helperText: widget.productName,
        ),
        onSubmitted: (_) => _save(),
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
