/*
 * Copyright (c) Portalnesia - All Rights Reserved
 * Unauthorized copying of this file, via any medium is strictly prohibited
 * Proprietary and confidential
 * Written by Putu Aditya <aditya@portalnesia.com>
 */

import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:pn_pos/src/datetime.dart';
import 'package:pn_pos/src/pos_form_entry.dart';
import 'package:pn_types/src/api/endpoints/forms.dart';
import 'package:pn_types/src/forms.dart';
import 'package:pn_ui/src/theme/app_theme.dart';
import 'package:pn_ui/src/theme/tokens.dart';
import 'package:pos/forms/form_entry_controller.dart';
import 'package:pos/l10n/app_localizations.dart';
import 'package:pos/screens/common/paged_list.dart';
import 'package:pos/state/paged_loadable.dart';

const _maxRows = 50;

/// The fields of a form, drawn from the server's definition (`form-entry-fields.tsx` on the web).
class FormEntryFields extends StatelessWidget {
  const FormEntryFields({super.key, required this.form, required this.webOnly});

  final FormEntryController form;

  /// Said in place of a field the till has no control for (a file, a diagram).
  final String webOnly;

  @override
  Widget build(BuildContext context) => ListenableBuilder(
    listenable: form,
    builder: (context, _) => Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        for (final field in form.fields) ...[
          const SizedBox(height: 12),
          if (field.type == FormFieldType.table)
            _TableField(form: form, field: field, webOnly: webOnly)
          else
            _FormField(
              form: form,
              field: field,
              holder: form.values,
              path: 'values.${field.key}',
              webOnly: webOnly,
            ),
        ],
      ],
    ),
  );
}

String _label(L10n l10n, FormFieldDef field) =>
    field.required ? l10n.attributeRequiredLabel(field.label) : field.label;

String? _errorAt(L10n l10n, FormEntryController form, String path) =>
    form.refused[path] ??
    (form.missing.contains(path) ? l10n.attributeRequired : null);

InputDecoration _decoration(
  L10n l10n,
  FormEntryController form,
  FormFieldDef field,
  String path,
) => InputDecoration(
  labelText: _label(l10n, field),
  helperText: field.help.isEmpty ? null : field.help,
  helperMaxLines: 3,
  errorText: _errorAt(l10n, form, path),
  errorMaxLines: 3,
);

/// One field that is not a table: a form field, or a column of a table row.
class _FormField extends StatelessWidget {
  const _FormField({
    required this.form,
    required this.field,
    required this.holder,
    required this.path,
    required this.webOnly,
  });

  final FormEntryController form;
  final FormFieldDef field;
  final Map<String, Object?> holder;
  final String path;
  final String webOnly;

  void _answer(Object? value) => form.answer(holder, field.key, path, value);

  @override
  Widget build(BuildContext context) {
    final l10n = L10n.of(context);
    final key = Key('attribute-$path');
    final decoration = _decoration(l10n, form, field, path);
    final value = holder[field.key];

    switch (field.type) {
      case FormFieldType.text:
      case FormFieldType.textarea:
        final long = field.type == FormFieldType.textarea;
        return TextFormField(
          key: key,
          initialValue: value as String?,
          minLines: long ? 3 : 1,
          maxLines: long ? 6 : 1,
          inputFormatters: [
            LengthLimitingTextInputFormatter(long ? 10000 : 500),
          ],
          decoration: decoration,
          onChanged: _answer,
        );
      case FormFieldType.number:
        // As the server reads the settings: no `decimals` is any precision, and a negative is
        // ruled out only by a `min` of zero or more. The range itself is the server's to refuse.
        final FormFieldConfig(:decimals, :min) = field.config;
        final hasDecimals = decimals == null || decimals > 0;
        final negative = min == null || min < 0;
        final allowed = RegExp(
          '^${negative ? '-?' : ''}\\d*'
          '${hasDecimals ? '([.,]\\d{0,${decimals ?? ''}})?' : ''}\$',
        );
        return TextFormField(
          key: key,
          initialValue: value?.toString(),
          keyboardType: TextInputType.numberWithOptions(
            decimal: hasDecimals,
            signed: negative,
          ),
          inputFormatters: [
            TextInputFormatter.withFunction(
              (before, after) => allowed.hasMatch(after.text) ? after : before,
            ),
          ],
          decoration: decoration.copyWith(
            suffixText: field.config.unit.isEmpty ? null : field.config.unit,
          ),
          onChanged: (text) => _answer(num.tryParse(text.replaceAll(',', '.'))),
        );
      case FormFieldType.date:
        final picked = DateTime.tryParse(value as String? ?? '');
        return _PickedField(
          key: key,
          decoration: decoration,
          text: value == null ? null : formatDateOnly(value),
          icon: Icons.calendar_today_outlined,
          onClear: value == null ? null : () => _answer(null),
          onTap: () async {
            final day = await showDatePicker(
              context: context,
              initialDate: picked ?? DateTime.now(),
              firstDate: DateTime(1900),
              lastDate: DateTime(2100, 12, 31),
            );
            if (day != null) {
              _answer('${day.year}-${_two(day.month)}-${_two(day.day)}');
            }
          },
        );
      case FormFieldType.time:
        final parts = (value as String?)?.split(':');
        return _PickedField(
          key: key,
          decoration: decoration,
          text: value,
          icon: Icons.arrow_drop_down,
          onClear: value == null ? null : () => _answer(null),
          onTap: () async {
            final time = await showTimePicker(
              context: context,
              initialTime: parts == null
                  ? TimeOfDay.now()
                  : TimeOfDay(
                      hour: int.parse(parts[0]),
                      minute: int.parse(parts[1]),
                    ),
              builder: (context, child) => MediaQuery(
                data: MediaQuery.of(context)
                    .copyWith(alwaysUse24HourFormat: true),
                child: child ?? const SizedBox.shrink(),
              ),
            );
            if (time != null) {
              _answer('${_two(time.hour)}:${_two(time.minute)}');
            }
          },
        );
      case FormFieldType.select:
        final chosen = value is Map ? value['value'] as String? : value;
        return Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            DropdownButtonFormField<String>(
              key: key,
              initialValue: chosen as String?,
              isExpanded: true,
              decoration: decoration,
              hint: Text(l10n.attributeSelectPlaceholder),
              items: [
                for (final option in field.options)
                  DropdownMenuItem(
                    value: option.value,
                    child: Text(option.label, overflow: TextOverflow.ellipsis),
                  ),
                if (field.config.allowOther)
                  DropdownMenuItem(
                    value: otherFormValue,
                    child: Text(l10n.attributeOtherOption),
                  ),
              ],
              onChanged: (next) => _answer(
                next == otherFormValue
                    ? {'value': otherFormValue, 'other': ''}
                    : next,
              ),
            ),
            if (chosen == otherFormValue) ...[
              const SizedBox(height: 8),
              TextFormField(
                key: Key('attribute-$path.other'),
                initialValue: value is Map ? value['other'] as String? : null,
                inputFormatters: [LengthLimitingTextInputFormatter(500)],
                decoration: InputDecoration(
                  labelText: l10n.attributeOtherPlaceholder,
                ),
                onChanged: (text) =>
                    _answer({'value': otherFormValue, 'other': text}),
              ),
            ],
          ],
        );
      case FormFieldType.multiselect:
        final ticked = value as List<String>? ?? const [];
        return InputDecorator(
          key: key,
          decoration: decoration,
          child: Column(
            children: [
              for (final option in field.options)
                CheckboxListTile(
                  contentPadding: EdgeInsets.zero,
                  controlAffinity: ListTileControlAffinity.leading,
                  title: Text(option.label),
                  value: ticked.contains(option.value),
                  onChanged: (on) => _answer([
                    for (final other in field.options)
                      if (other.value == option.value
                          ? on ?? false
                          : ticked.contains(other.value))
                        other.value,
                  ]),
                ),
            ],
          ),
        );
      case FormFieldType.checkbox:
        final error = _errorAt(l10n, form, path);
        return Column(
          key: key,
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            SwitchListTile.adaptive(
              contentPadding: EdgeInsets.zero,
              title: Text(_label(l10n, field)),
              subtitle: field.help.isEmpty ? null : Text(field.help),
              value: value as bool? ?? false,
              onChanged: _answer,
            ),
            if (error != null) _ErrorText(error),
          ],
        );
      case FormFieldType.catalog:
        return _CatalogField(
          key: key,
          form: form,
          field: field,
          decoration: decoration,
          value: value,
          onChanged: _answer,
        );
      case FormFieldType.section:
        return Semantics(
          header: true,
          child: Text(
            field.label,
            style: Theme.of(context).textTheme.titleSmall,
          ),
        );
      // No control for these on the till: said in words, with none that does nothing.
      case FormFieldType.file:
      case FormFieldType.diagram:
      case null:
        final error = _errorAt(l10n, form, path);
        return Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Text(_label(l10n, field)),
            const SizedBox(height: 4),
            Text(
              webOnly,
              style: Theme.of(context).textTheme.bodyMedium!
                  .copyWith(color: context.pn.inkMuted),
            ),
            if (error != null) _ErrorText(error),
          ],
        );
      // Drawn by [_TableField]; a table holds no table.
      case FormFieldType.table:
        return const SizedBox.shrink();
    }
  }
}

String _two(int number) => number.toString().padLeft(2, '0');

class _ErrorText extends StatelessWidget {
  const _ErrorText(this.text);

  final String text;

  @override
  Widget build(BuildContext context) => Padding(
    padding: const EdgeInsets.only(top: 4),
    child: Semantics(
      liveRegion: true,
      child: Text(
        text,
        style: Theme.of(context).textTheme.bodySmall!
            .copyWith(color: context.pn.errorText),
      ),
    ),
  );
}

/// A field filled from a picker: tapping it opens the picker.
class _PickedField extends StatelessWidget {
  const _PickedField({
    super.key,
    required this.decoration,
    required this.text,
    required this.icon,
    required this.onTap,
    this.onClear,
  });

  final InputDecoration decoration;
  final String? text;
  final IconData icon;
  final VoidCallback onTap;
  final VoidCallback? onClear;

  @override
  Widget build(BuildContext context) {
    final l10n = L10n.of(context);
    return InkWell(
      onTap: onTap,
      child: InputDecorator(
        isEmpty: text == null,
        decoration: decoration.copyWith(
          suffixIcon: onClear == null
              ? Icon(icon)
              : IconButton(
                  onPressed: onClear,
                  tooltip: l10n.commonClear,
                  icon: const Icon(Icons.clear),
                ),
        ),
        child: text == null ? null : Text(text!),
      ),
    );
  }
}

String _itemText(Object? value) => value is Map
    ? [
        value['code'],
        value['name'],
      ].whereType<String>().where((part) => part.isNotEmpty).join(' ')
    : '';

/// One or more rows of a catalog, each kept as the `{id, code, name}` the server snapshots.
class _CatalogField extends StatelessWidget {
  const _CatalogField({
    super.key,
    required this.form,
    required this.field,
    required this.decoration,
    required this.value,
    required this.onChanged,
  });

  final FormEntryController form;
  final FormFieldDef field;
  final InputDecoration decoration;
  final Object? value;
  final ValueChanged<Object?> onChanged;

  Future<void> _pick(BuildContext context) async {
    final item = await showDialog<FormCatalogItem>(
      context: context,
      builder: (context) => _CatalogDialog(form: form, field: field),
    );
    if (item == null) return;
    final picked = {'id': item.id, 'code': item.code, 'name': item.name};
    if (!field.config.multiple) return onChanged(picked);
    final rows = value as List<Object?>? ?? const [];
    if (rows.any((row) => row is Map && row['id'] == item.id)) return;
    onChanged([...rows, picked]);
  }

  @override
  Widget build(BuildContext context) {
    final l10n = L10n.of(context);
    if (!field.config.multiple) {
      return _PickedField(
        decoration: decoration.copyWith(
          hintText: l10n.attributeCatalogPlaceholder,
        ),
        text: value == null ? null : _itemText(value),
        icon: Icons.arrow_drop_down,
        onClear: value == null ? null : () => onChanged(null),
        onTap: () => _pick(context),
      );
    }
    final rows = value as List<Object?>? ?? const [];
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        _PickedField(
          decoration: decoration.copyWith(
            hintText: l10n.attributeCatalogPlaceholder,
          ),
          text: null,
          icon: Icons.arrow_drop_down,
          onTap: () => _pick(context),
        ),
        for (final row in rows)
          ListTile(
            contentPadding: EdgeInsets.zero,
            title: Text(_itemText(row)),
            trailing: IconButton(
              tooltip: l10n.commonClear,
              onPressed: () => onChanged([
                for (final other in rows)
                  if (!identical(other, row)) other,
              ]),
              icon: const Icon(Icons.close),
            ),
          ),
      ],
    );
  }
}

/// Searches a catalog on the server, a page at a time.
class _CatalogDialog extends StatefulWidget {
  const _CatalogDialog({required this.form, required this.field});

  final FormEntryController form;
  final FormFieldDef field;

  @override
  State<_CatalogDialog> createState() => _CatalogDialogState();
}

class _CatalogDialogState extends State<_CatalogDialog> {
  static const _debounce = Duration(milliseconds: 300);

  String _search = '';
  Timer? _timer;
  late final _items = PagedLoadable<FormCatalogItem>(
    (cursor) => FormsApi.catalogItems(
      widget.form.client,
      (id: widget.field.config.catalogId),
      cursor: cursor,
      query: {
        'is_active': 'true',
        'page_size': 50,
        if (_search.isNotEmpty) 'q': _search,
      },
    ),
  );

  @override
  void initState() {
    super.initState();
    unawaited(_items.load());
  }

  void _onSearch(String text) {
    _timer?.cancel();
    _timer = Timer(_debounce, () {
      final wanted = text.trim();
      if (wanted == _search) return;
      setState(() => _search = wanted);
      unawaited(_items.load());
    });
  }

  @override
  void dispose() {
    _timer?.cancel();
    _items.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final l10n = L10n.of(context);
    return Dialog(
      child: ConstrainedBox(
        constraints: const BoxConstraints(
          maxWidth: PnDialog.width,
          maxHeight: 560,
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Row(
              children: [
                const SizedBox(width: 16),
                Expanded(
                  child: Text(
                    widget.field.label,
                    style: Theme.of(context).textTheme.titleMedium,
                  ),
                ),
                IconButton(
                  onPressed: () => Navigator.of(context).pop(),
                  tooltip: l10n.commonClose,
                  icon: const Icon(Icons.close),
                ),
                const SizedBox(width: 4),
              ],
            ),
            Padding(
              padding: const EdgeInsets.fromLTRB(16, 4, 16, 8),
              child: TextField(
                key: const Key('catalog-search'),
                textInputAction: TextInputAction.search,
                decoration: InputDecoration(
                  hintText: l10n.attributeCatalogSearch,
                  prefixIcon: const Icon(Icons.search),
                ),
                onChanged: _onSearch,
              ),
            ),
            Expanded(
              child: PagedListPane<FormCatalogItem>(
                source: _items,
                failedTitle: l10n.attributeCatalogFailed,
                emptyTitle: l10n.attributeCatalogEmpty,
                moreFailedLabel: l10n.shiftDetailMoreFailed,
                itemBuilder: (context, item) => ListTile(
                  key: Key('catalog-item-${item.id}'),
                  title: Text(item.name),
                  subtitle: item.code.isEmpty ? null : Text(item.code),
                  onTap: () => Navigator.of(context).pop(item),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

/// A table, one bordered block per row so that its columns fit a phone.
class _TableField extends StatelessWidget {
  const _TableField({
    required this.form,
    required this.field,
    required this.webOnly,
  });

  final FormEntryController form;
  final FormFieldDef field;
  final String webOnly;

  @override
  Widget build(BuildContext context) {
    final l10n = L10n.of(context);
    final rows = form.rows(field.key);
    final path = 'values.${field.key}';
    final error = _errorAt(l10n, form, path);
    final columns = [
      for (final column in field.config.columns)
        if (!form.fieldsOff.containsKey('${field.key}.${column.key}')) column,
    ];
    return Column(
      key: Key('attribute-$path'),
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Text(_label(l10n, field)),
        if (field.help.isNotEmpty)
          Text(field.help, style: Theme.of(context).textTheme.bodySmall),
        for (final (i, row) in rows.indexed)
          Container(
            key: ObjectKey(row),
            margin: const EdgeInsets.only(top: 8),
            padding: const EdgeInsets.fromLTRB(12, 4, 4, 12),
            decoration: BoxDecoration(
              border: Border.all(color: context.pn.border),
              borderRadius: BorderRadius.circular(8),
            ),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                Align(
                  alignment: Alignment.centerRight,
                  child: IconButton(
                    key: Key('attribute-remove-$path.$i'),
                    tooltip: l10n.attributeRemoveRow,
                    onPressed: () => form.removeRow(field.key, i),
                    icon: const Icon(Icons.delete_outline),
                  ),
                ),
                for (final column in columns)
                  Padding(
                    padding: const EdgeInsets.only(right: 8, top: 8),
                    child: _FormField(
                      form: form,
                      field: column,
                      holder: row,
                      path: '$path.$i.${column.key}',
                      webOnly: webOnly,
                    ),
                  ),
              ],
            ),
          ),
        if (error != null) _ErrorText(error),
        const SizedBox(height: 8),
        Align(
          alignment: Alignment.centerLeft,
          child: TextButton.icon(
            key: Key('attribute-add-$path'),
            onPressed: rows.length >= _maxRows
                ? null
                : () => form.addRow(field.key),
            icon: const Icon(Icons.add),
            label: Text(l10n.attributeAddRow),
          ),
        ),
      ],
    );
  }
}
