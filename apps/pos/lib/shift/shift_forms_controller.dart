/*
 * Copyright (c) Portalnesia - All Rights Reserved
 * Unauthorized copying of this file, via any medium is strictly prohibited
 * Proprietary and confidential
 * Written by Putu Aditya <aditya@portalnesia.com>
 */

import 'package:flutter/foundation.dart';
import 'package:pn_pos/src/pos_form_entry.dart';
import 'package:pn_types/src/api/api_error.dart';
import 'package:pn_types/src/api/client.dart';
import 'package:pn_types/src/api/endpoints/pos.dart';
import 'package:pn_types/src/pos_shift.dart';
import 'package:pos/forms/form_entry_controller.dart';
import 'package:pos/state/loadable.dart';

/// One form of the shift, being filled in.
class ShiftFormEntry extends FormEntryController {
  ShiftFormEntry(super.client, this.form)
    : super(fields: askedShiftFields(form), fieldsOff: form.fieldsOff);

  final POSShiftForm form;

  /// An optional form with no answer at all was skipped, and is not sent.
  bool get isSkipped => !form.required && payload.isEmpty;

  bool get hasProblem => missing.isNotEmpty || refused.isNotEmpty;

  /// Takes the answers of [before], an earlier version of this form. Only of the fields that did
  /// not change: an answer may not fit a changed one (an option that is gone).
  void takeOver(ShiftFormEntry before) {
    for (final field in fields) {
      if (!before.values.containsKey(field.key)) continue;
      if (before.fields.contains(field)) {
        values[field.key] = before.values[field.key];
      }
    }
    refused = before.refused;
  }

  /// A skipped form misses nothing; one that was started has to be complete, as on the web.
  @override
  bool check() {
    final isComplete = super.check();
    if (isComplete || !isSkipped) return isComplete;
    missing = {};
    notifyListeners();
    return true;
  }
}

/// The forms filled while a shift is opened or closed, sent in the same request as the shift.
class ShiftFormsController extends ChangeNotifier {
  ShiftFormsController(this._client, this.stage, {this.isOverride = false}) {
    _forms = Loadable(_read)..addListener(notifyListeners);
  }

  final ApiClient _client;
  final ShiftStage stage;

  /// The drawer is another cashier's. Whoever closes it for them may not know the answers, so no
  /// form is required, as on the server.
  final bool isOverride;

  late final Loadable<List<ShiftFormEntry>> _forms;
  bool _disposed = false;

  /// The forms of the last [collect], in the order they were sent: a refusal names them by it.
  List<ShiftFormEntry> _sent = const [];

  LoadState<List<ShiftFormEntry>> get state => _forms.state;

  List<ShiftFormEntry> get entries => switch (state) {
    Ready(:final data) => data,
    _ => const [],
  };

  /// Whether the shift may be sent. Not before the forms are known, nor without a connection,
  /// which the shift needs too. A server that answered with an error does not hold it: it refuses
  /// the shift itself when a required form is missing, and its fault must not keep a shop shut.
  bool get isReady => switch (state) {
    Ready() => true,
    Failed(:final error) => error is ApiError,
    Loading() => false,
  };

  /// The names of the forms with an answer missing or refused.
  List<String> get withProblems => [
    for (final entry in entries)
      if (entry.hasProblem) entry.form.name,
  ];

  /// Reads the forms, or reads them again. The answers of a form that did not change are kept.
  Future<void> load() => _reading(_forms.load);

  /// Runs [read], then lets go of the entries it replaced.
  Future<void> _reading(Future<void> Function() read) async {
    final before = entries;
    await read();
    // Disposed meanwhile: [dispose] has taken care of them.
    if (_disposed) return;
    final kept = entries.toSet();
    for (final entry in before) {
      if (!kept.contains(entry)) _drop(entry);
    }
  }

  Future<List<ShiftFormEntry>> _read() async {
    final List<POSShiftForm> forms;
    try {
      forms = await PosApi.shiftForms(_client, query: {'stage': stage.wire});
    } on ApiError catch (failure) {
      // A server older than the forms: the shift opens and closes as it always did. By status
      // alone, as on the web: nothing else on this address answers 404.
      if (failure.status == 404 || failure.status == 405) return const [];
      rethrow;
    }
    if (_disposed) return const [];
    return [
      for (final form in forms)
        // One this cashier may not fill is not asked of them, nor required.
        if (form.canFill)
          _entryOf(isOverride ? form.copyWith(required: false) : form),
    ];
  }

  /// The entry for [form]: the one on screen while the form is unchanged, else a new one that
  /// takes over what was filled in.
  ShiftFormEntry _entryOf(POSShiftForm form) {
    final shown = entries
        .where((entry) => entry.form.templateId == form.templateId)
        .firstOrNull;
    if (shown != null && shown.form == form) return shown;
    final entry = ShiftFormEntry(_client, form);
    if (shown != null) entry.takeOver(shown);
    return entry..addListener(notifyListeners);
  }

  /// Marks what is missing on every form at once. True when nothing is.
  bool check() {
    var isComplete = true;
    for (final entry in entries) {
      if (!entry.check()) isComplete = false;
    }
    return isComplete;
  }

  /// The filled forms, to send with the shift. Null when there are none.
  List<POSShiftFormAnswers>? collect() {
    _sent = [
      for (final entry in entries)
        if (!entry.isSkipped) entry,
    ];
    if (_sent.isEmpty) return null;
    return [
      for (final ShiftFormEntry(:form, :payload) in _sent)
        POSShiftFormAnswers(
          templateId: form.templateId,
          versionId: form.versionId,
          values: payload,
        ),
    ];
  }

  /// The server fields of the forms last sent, `forms.<i>.values.<key>`.
  List<String> get paths => [
    for (final (i, entry) in _sent.indexed)
      for (final path in entry.paths) 'forms.$i.$path',
  ];

  /// Puts the server's messages under the answers they are about, then reads the forms again: one
  /// may have been added or changed since this screen read them, and be why the shift was refused.
  /// What was filled in stays, also when they cannot be read.
  Future<void> refused(ApiError failure) async {
    if (_disposed) return;
    final errors = apiFieldErrors(failure);
    for (final (i, entry) in _sent.indexed) {
      final prefix = 'forms.$i.';
      entry.showRefused({
        for (final MapEntry(:key, :value) in errors.entries)
          if (key.startsWith('${prefix}values.'))
            key.substring(prefix.length): value,
      });
    }
    await _reading(_forms.refresh);
  }

  void _drop(ShiftFormEntry entry) => entry
    ..removeListener(notifyListeners)
    ..dispose();

  @override
  void dispose() {
    _disposed = true;
    entries.forEach(_drop);
    _forms
      ..removeListener(notifyListeners)
      ..dispose();
    super.dispose();
  }
}
