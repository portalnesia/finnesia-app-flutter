/*
 * Copyright (c) Portalnesia - All Rights Reserved
 * Unauthorized copying of this file, via any medium is strictly prohibited
 * Proprietary and confidential
 * Written by Putu Aditya <aditya@portalnesia.com>
 */

import 'dart:math' as math;

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:pn_pos/src/datetime.dart';
import 'package:pn_pos/src/pos_cart.dart';
import 'package:pn_pos/src/pos_receipt.dart'
    show cartLineUnitName, countWithUnit;
import 'package:pn_pos/src/pos_serial.dart';
import 'package:pn_pos/src/pos_serial_cart.dart';
import 'package:pn_types/src/pos_serial.dart';
import 'package:pn_ui/src/layout/window_class.dart';
import 'package:pn_ui/src/theme/app_theme.dart';
import 'package:pn_ui/src/theme/tokens.dart';
import 'package:pos/l10n/app_localizations.dart';
import 'package:pos/screens/common/serial_warnings.dart'
    show formatSerialCount, formatSerialCountInput;
import 'package:pos/screens/till/pos_sheet.dart';

/// Opens the number dialog of one till line: pick from the numbers on hand, or scan or type an
/// IMEI or production number into it. Resolves to the numbers the line is to hold, or null when
/// the cashier closed it without saving (`pos-serial-dialog.tsx`, mode `out` of
/// `serial-number-dialog.tsx`).
///
/// A dialog on a window that holds the catalogue and the cart side by side, a sheet on a phone
/// (`till_screen.dart` makes the same split for the cart). One body, two wrappers.
///
/// [line] is the line being filled; for a bundle component it is the `serialView` line of that
/// component, and [title] names the component and its bundle. [lines] is the whole cart (as
/// `serialView`), [taken] the numbers of the held baskets and [numbers] the numbers on hand where
/// the shift sells from, from the device's cache. [lookup] asks the server for a number the cache
/// does not hold; null (offline), or a lookup that fails on the way, takes an unknown number marked
/// unseen for the server to decide when the sale is sent.
///
/// [sold] is the line as the cart sells it. [line] counts the product's own unit, so only this one
/// can say "2 Dus = 80 Bungkus"; null, or a line in the own unit, says nothing.
Future<List<CartSerial>?> showSerialNumberDialog(
  BuildContext context, {
  required CartLine line,
  required List<CartLine> lines,
  required List<TakenSerial> taken,
  required List<POSSerialNumber> numbers,
  Future<List<POSSerialNumber>> Function(String code)? lookup,
  String? title,
  String? today,
  CartLine? sold,
}) {
  Widget body(BuildContext _) => SerialNumberSheet(
    line: line,
    sold: sold,
    lines: lines,
    taken: taken,
    numbers: numbers,
    lookup: lookup,
    title: title,
    today: today ?? localToday(),
  );
  if (context.windowClass == WindowClass.compact) {
    return showPosSheet<List<CartSerial>>(
      context,
      heightFactor: 0.9,
      // The sheet is not lifted by the keyboard on its own: its own bottom edge is taken in, so
      // the number field and Simpan stay above the keys and only the list gives way.
      builder: (context) => Padding(
        padding: EdgeInsets.only(
          bottom: MediaQuery.viewInsetsOf(context).bottom,
        ),
        child: body(context),
      ),
    );
  }
  return showDialog<List<CartSerial>>(
    context: context,
    builder: (context) => Dialog(
      key: const Key('serial-dialog'),
      // A fixed width, like the customer picker: a dialog that follows its content changes size
      // as numbers are added and removed.
      child: ConstrainedBox(
        constraints: const BoxConstraints(
          maxWidth: PnDialog.width,
          maxHeight: 640,
        ),
        child: body(context),
      ),
    ),
  );
}

/// The body of the number dialog, for a dialog or a sheet. Pops the numbers on Simpan.
class SerialNumberSheet extends StatefulWidget {
  const SerialNumberSheet({
    super.key,
    required this.line,
    required this.lines,
    required this.taken,
    required this.numbers,
    required this.today,
    this.lookup,
    this.title,
    this.sold,
  });

  final CartLine line;

  /// [line] as the cart sells it, to name its unit.
  final CartLine? sold;
  final List<CartLine> lines;
  final List<TakenSerial> taken;
  final List<POSSerialNumber> numbers;
  final Future<List<POSSerialNumber>> Function(String code)? lookup;
  final String? title;

  /// The device's date, `YYYY-MM-DD`: a lot dated before it is marked expired.
  final String today;

  @override
  State<SerialNumberSheet> createState() => _SerialNumberSheetState();
}

/// What the line under the number field says: a refusal (error) or an informing note.
class _Note {
  const _Note(this.text, {required this.error});

  final String text;
  final bool error;
}

class _SerialNumberSheetState extends State<SerialNumberSheet> {
  final _draft = TextEditingController();
  final _search = TextEditingController();
  final _focus = FocusNode();

  late final List<SerialPickOption> _allOptions = serialOptionsFor(
    widget.line,
    widget.lines,
    widget.numbers,
    widget.taken,
    widget.today,
  );
  late List<SerialDialogRow> _rows = serialRowsOf(widget.line, _allOptions);
  _Note? _note;
  bool _busy = false;

  bool get _isBatch =>
      productTracking(widget.line.product) == SerialTracking.batch;
  num get _quantity => widget.line.qty;
  num get _filled => _rows.fold<num>(0, (sum, r) => sum + r.quantity);
  bool get _over => _filled > _quantity;
  SerialDialogRow? get _emptyLot =>
      _isBatch ? _rows.where((r) => !(r.quantity > 0)).firstOrNull : null;

  @override
  void dispose() {
    _draft.dispose();
    _search.dispose();
    _focus.dispose();
    super.dispose();
  }

  void _fail(String text) => setState(() => _note = _Note(text, error: true));

  /// Adds one row, refusing what breaks a rule: an IMEI listed twice, or more units than the line.
  bool _add(SerialDialogRow row) {
    final l10n = L10n.of(context);
    final number = row.number.trim();
    if (number.isEmpty) return false;
    final at = _rows.indexWhere(
      (r) => serialKey(r.number) == serialKey(number),
    );
    final qty = _isBatch && row.quantity > 0 ? row.quantity : 1;
    if (at >= 0 && !_isBatch) {
      _fail(l10n.serialDuplicateCart(number));
      return false;
    }
    if (_filled + qty > _quantity) {
      _fail(l10n.serialCountExceeds(number));
      return false;
    }
    setState(() {
      _note = null;
      _rows = at >= 0
          ? [
              for (final (i, r) in _rows.indexed)
                i == at ? r.copyWith(quantity: r.quantity + qty) : r,
            ]
          : [..._rows, row.copyWith(number: number, quantity: qty)];
    });
    return true;
  }

  /// A scanned or typed lot takes the units still open, at most what the warehouse holds.
  SerialDialogRow _fitLot(SerialDialogRow row) => !_isBatch
      ? row
      : row.copyWith(
          quantity: math.max(
            1,
            math.min(_quantity - _filled, row.available ?? double.infinity),
          ),
        );

  Future<void> _submit() async {
    final number = _draft.text.trim();
    if (number.isEmpty || _busy) return;
    final l10n = L10n.of(context);
    final line = widget.line;
    final key = serialKey(number);
    final cached = widget.numbers.any(
      (n) => n.productId == line.product.id && serialKey(n.number) == key,
    );
    var offline = widget.lookup == null;
    POSSerialNumber? online;
    if (!offline && !cached) {
      setState(() => _busy = true);
      try {
        final found = await widget.lookup!(number);
        online = found.where((n) => n.productId == line.product.id).firstOrNull;
      } on Object {
        // The lookup failed on the way (the connection dropped): the number is taken as an
        // offline scan, for the server to decide when the sale is sent.
        offline = true;
      } finally {
        if (mounted) setState(() => _busy = false);
      }
      if (!mounted) return;
    }
    final result = resolveSerialNumber(
      number: number,
      line: line,
      lines: widget.lines,
      numbers: widget.numbers,
      taken: widget.taken,
      today: widget.today,
      offline: offline,
      online: online,
    );
    switch (result) {
      case SerialResolveRefused(:final reason):
        _fail(switch (reason) {
          SerialResolveReason.cart => l10n.serialDuplicateCart(number),
          SerialResolveReason.held => l10n.serialDuplicateHeld(number),
          SerialResolveReason.notAvailable => l10n.serialNotAvailable(number),
        });
      case SerialResolveOk(:final row):
        if (!_add(_fitLot(row))) return;
        _draft.clear();
        _focus.requestFocus();
    }
  }

  void _pick(SerialPickOption option) {
    final row = SerialDialogRow(
      number: option.number,
      quantity: 1,
      expiryDate: option.expiryDate,
      note: option.note,
      available: option.quantity,
      expired: option.expired,
      unseen: option.unseen,
    );
    _add(_fitLot(row));
  }

  void _autofill() {
    final l10n = L10n.of(context);
    final filled = autofillRows(
      _rows,
      widget.line,
      widget.lines,
      widget.numbers,
      widget.taken,
      widget.today,
    );
    setState(() {
      _rows = filled.rows;
      _note = filled.short > 0
          ? _Note(
              l10n.serialAutofillShort(
                widget.line.product.name,
                formatSerialCount(_quantity - filled.short),
                formatSerialCount(_quantity),
              ),
              error: false,
            )
          : null;
    });
  }

  void _remove(int index) => setState(() {
    _rows = [
      for (final (i, r) in _rows.indexed)
        if (i != index) r,
    ];
    _note = null;
  });

  void _setQuantity(int index, String text) {
    final q = num.tryParse(text.replaceAll(',', '.'));
    setState(() {
      _rows = [
        for (final (i, r) in _rows.indexed)
          i == index
              ? r.copyWith(quantity: q != null && q.isFinite && q > 0 ? q : 0)
              : r,
      ];
    });
  }

  void _save() =>
      Navigator.of(context)
          .pop(cartSerialsOf(_rows, widget.numbers, widget.line.product.id));

  /// "2 Dus = 80 Bungkus", null for a line in the product's own unit.
  String? _unitText(L10n l10n) {
    final sold = widget.sold;
    final unit = sold == null ? null : cartLineUnitName(sold);
    final base = sold?.product.unit?.name ?? '';
    return sold == null || unit == null || base.isEmpty
        ? null
        : l10n.unitCount(
            countWithUnit(sold.qty, unit),
            countWithUnit(lineBaseQty(sold), base),
          );
  }

  @override
  Widget build(BuildContext context) {
    final l10n = L10n.of(context);
    final theme = Theme.of(context).textTheme;
    final pn = context.pn;
    final error = Theme.of(context).colorScheme.error;
    final emptyLot = _emptyLot;
    final unitText = _unitText(l10n);
    final query = serialKey(_search.text);
    final listed = {for (final r in _rows) serialKey(r.number)};
    final options = [
      for (final o in _allOptions)
        if (query.isEmpty || serialKey(o.number).contains(query))
          if (_isBatch || !listed.contains(serialKey(o.number))) o,
    ];
    final counterColor = _over
        ? error
        : _filled == _quantity
        ? null
        : pn.inkMuted;

    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        PosSheetHeader(
          title:
              widget.title ?? l10n.serialDialogTitle(widget.line.product.name),
        ),
        if (unitText != null)
          Padding(
            padding: const EdgeInsets.fromLTRB(16, 12, 16, 0),
            child: Text(
              unitText,
              key: const Key('serial-unit'),
              style: theme.bodyMedium!.copyWith(color: pn.inkMuted),
            ),
          ),
        Padding(
          padding: const EdgeInsets.fromLTRB(16, 12, 16, 0),
          child: Semantics(
            liveRegion: true,
            child: Text(
              l10n.serialCounter(
                formatSerialCount(_filled),
                formatSerialCount(_quantity),
              ),
              key: const Key('serial-counter'),
              style: theme.titleSmall!.copyWith(color: counterColor),
            ),
          ),
        ),
        if (emptyLot != null)
          Padding(
            padding: const EdgeInsets.fromLTRB(16, 4, 16, 0),
            child: Text(
              l10n.serialZeroQuantity(emptyLot.number),
              key: const Key('serial-zero'),
              style: theme.bodySmall!.copyWith(color: error),
            ),
          ),
        Padding(
          padding: const EdgeInsets.fromLTRB(16, 12, 16, 0),
          child: Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Expanded(
                child: ConstrainedBox(
                  constraints: const BoxConstraints(minHeight: PnTouch.primary),
                  child: TextField(
                    key: const Key('serial-number-field'),
                    controller: _draft,
                    focusNode: _focus,
                    autofocus: true,
                    autocorrect: false,
                    enableSuggestions: false,
                    maxLength: 100,
                    inputFormatters: [LengthLimitingTextInputFormatter(100)],
                    textInputAction: TextInputAction.done,
                    // A scanner types the number and an Enter: the field stays for the next scan.
                    onSubmitted: (_) => _submit(),
                    decoration: InputDecoration(
                      hintText: l10n.serialNumberHint,
                      counterText: '',
                    ),
                  ),
                ),
              ),
              const SizedBox(width: 8),
              SizedBox(
                height: PnTouch.primary,
                child: OutlinedButton(
                  key: const Key('serial-add'),
                  onPressed: _busy ? null : _submit,
                  child: Text(l10n.serialAdd),
                ),
              ),
            ],
          ),
        ),
        if (_note case final note?)
          Padding(
            padding: const EdgeInsets.fromLTRB(16, 8, 16, 0),
            child: Semantics(
              liveRegion: true,
              child: Text(
                note.text,
                key: const Key('serial-message'),
                style: theme.bodySmall!.copyWith(
                  color: note.error ? error : pn.inkMuted,
                ),
              ),
            ),
          ),
        const SizedBox(height: 8),
        Expanded(
          child: ListView(
            padding: const EdgeInsets.symmetric(horizontal: 16),
            children: [
              if (_rows.isEmpty)
                Padding(
                  padding: const EdgeInsets.symmetric(vertical: 16),
                  child: Text(
                    l10n.serialEmpty,
                    key: const Key('serial-empty'),
                    textAlign: TextAlign.center,
                    style: theme.bodyMedium!.copyWith(color: pn.inkMuted),
                  ),
                ),
              for (final (i, row) in _rows.indexed)
                _SelectedRow(
                  key: ValueKey('row-${serialKey(row.number)}'),
                  row: row,
                  isBatch: _isBatch,
                  onQuantity: (text) => _setQuantity(i, text),
                  onRemove: () => _remove(i),
                ),
              if (_allOptions.isNotEmpty) ...[
                const SizedBox(height: 16),
                Semantics(
                  header: true,
                  child: Text(l10n.serialPick, style: theme.titleSmall),
                ),
                const SizedBox(height: 8),
                ConstrainedBox(
                  constraints: const BoxConstraints(minHeight: PnTouch.primary),
                  child: TextField(
                    key: const Key('serial-search'),
                    controller: _search,
                    onChanged: (_) => setState(() {}),
                    decoration: InputDecoration(
                      hintText: l10n.serialSearchPlaceholder,
                      prefixIcon: const Icon(Icons.search),
                    ),
                  ),
                ),
                if (options.isEmpty)
                  Padding(
                    padding: const EdgeInsets.symmetric(vertical: 16),
                    child: Text(
                      l10n.serialSearchEmpty,
                      key: const Key('serial-search-empty'),
                      textAlign: TextAlign.center,
                      style: theme.bodyMedium!.copyWith(color: pn.inkMuted),
                    ),
                  ),
                for (final option in options)
                  _OptionTile(option: option, onTap: () => _pick(option)),
              ],
            ],
          ),
        ),
        DecoratedBox(
          decoration: BoxDecoration(
            border: Border(top: BorderSide(color: pn.border)),
          ),
          child: Padding(
            padding: const EdgeInsets.fromLTRB(16, 12, 16, 12),
            // With large letters the three do not fit in a row: the first goes above the others.
            child: OverflowBar(
              alignment: _isBatch
                  ? MainAxisAlignment.spaceBetween
                  : MainAxisAlignment.end,
              overflowAlignment: OverflowBarAlignment.end,
              overflowSpacing: 8,
              children: [
                if (_isBatch)
                  SizedBox(
                    height: PnTouch.primary,
                    child: OutlinedButton(
                      key: const Key('serial-autofill'),
                      onPressed: _autofill,
                      child: Text(l10n.serialAutofill),
                    ),
                  ),
                Row(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    SizedBox(
                      height: PnTouch.primary,
                      child: TextButton(
                        key: const Key('serial-cancel'),
                        onPressed: () => Navigator.of(context).pop(),
                        child: Text(l10n.serialCancel),
                      ),
                    ),
                    const SizedBox(width: 8),
                    SizedBox(
                      height: PnTouch.primary,
                      child: FilledButton(
                        key: const Key('serial-save'),
                        onPressed: _over || emptyLot != null || _busy
                            ? null
                            : _save,
                        child: Text(l10n.serialSave),
                      ),
                    ),
                  ],
                ),
              ],
            ),
          ),
        ),
      ],
    );
  }
}

/// A number the line holds now: its marks, and how to take it off, or (a lot) how many of it.
class _SelectedRow extends StatelessWidget {
  const _SelectedRow({
    super.key,
    required this.row,
    required this.isBatch,
    required this.onQuantity,
    required this.onRemove,
  });

  final SerialDialogRow row;
  final bool isBatch;
  final ValueChanged<String> onQuantity;
  final VoidCallback onRemove;

  @override
  Widget build(BuildContext context) {
    final l10n = L10n.of(context);
    final theme = Theme.of(context).textTheme;
    final pn = context.pn;
    final muted = theme.bodySmall!.copyWith(color: pn.inkMuted);
    final details = [
      if (row.expiryDate case final date? when date.isNotEmpty)
        formatSerialExpiry(date),
      if (row.available case final available?)
        l10n.serialAvailable(formatSerialCount(available)),
      if (row.expired == true) l10n.serialExpired,
      if (row.unseen == true) l10n.serialUnseen,
    ];
    return DecoratedBox(
      decoration: BoxDecoration(
        border: Border(bottom: BorderSide(color: pn.border)),
      ),
      child: ConstrainedBox(
        constraints: const BoxConstraints(minHeight: PnTouch.primary),
        child: Row(
          children: [
            Expanded(
              child: Padding(
                padding: const EdgeInsets.symmetric(vertical: 8),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      row.number,
                      key: Key('serial-row-${row.number}'),
                      style: theme.titleSmall,
                    ),
                    if (details.isNotEmpty)
                      Text(details.join(' · '), style: muted),
                  ],
                ),
              ),
            ),
            if (isBatch) ...[
              ConstrainedBox(
                constraints: const BoxConstraints(
                  minWidth: 96,
                  maxWidth: 96,
                  minHeight: PnTouch.min,
                ),
                child: TextFormField(
                  key: Key('serial-qty-${row.number}'),
                  initialValue: formatSerialCountInput(row.quantity),
                  keyboardType: const TextInputType.numberWithOptions(
                    decimal: true,
                  ),
                  textAlign: TextAlign.end,
                  onChanged: onQuantity,
                  decoration: InputDecoration(
                    isDense: true,
                    hintText: l10n.serialQuantity,
                    errorText: row.quantity > 0 ? null : '',
                    errorStyle: const TextStyle(height: 0, fontSize: 0),
                  ),
                ),
              ),
              const SizedBox(width: 4),
            ],
            IconButton(
              key: Key('serial-remove-${row.number}'),
              tooltip: l10n.serialRemove(row.number),
              icon: const Icon(Icons.delete_outline),
              onPressed: onRemove,
            ),
          ],
        ),
      ),
    );
  }
}

/// A number on hand that the cashier can take with one tap.
class _OptionTile extends StatelessWidget {
  const _OptionTile({required this.option, required this.onTap});

  final SerialPickOption option;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final l10n = L10n.of(context);
    final theme = Theme.of(context).textTheme;
    final pn = context.pn;
    final details = [
      l10n.serialAvailable(formatSerialCount(option.quantity)),
      if (option.expiryDate case final date? when date.isNotEmpty)
        formatSerialExpiry(date),
      if (option.expired == true) l10n.serialExpired,
    ];
    return InkWell(
      key: Key('serial-option-${option.number}'),
      onTap: onTap,
      child: ConstrainedBox(
        constraints: const BoxConstraints(minHeight: PnTouch.primary),
        child: Align(
          alignment: Alignment.centerLeft,
          child: Padding(
            padding: const EdgeInsets.symmetric(vertical: 8),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(option.number, style: theme.titleSmall),
                Text(
                  details.join(' · '),
                  style: theme.bodySmall!.copyWith(color: pn.inkMuted),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
