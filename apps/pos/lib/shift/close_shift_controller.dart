/*
 * Copyright (c) Portalnesia - All Rights Reserved
 * Unauthorized copying of this file, via any medium is strictly prohibited
 * Proprietary and confidential
 * Written by Putu Aditya <aditya@portalnesia.com>
 */

import 'package:flutter/foundation.dart';
import 'package:pn_pos/src/pos_shift.dart';
import 'package:pn_types/src/api/api_error.dart';
import 'package:pn_types/src/api/client.dart';
import 'package:pn_types/src/api/endpoints/pos.dart';
import 'package:pn_types/src/api/transport.dart';
import 'package:pn_types/src/native/analytics_port.dart';
import 'package:pn_types/src/pos_shift.dart';
import 'package:pos/shift/shift_forms_controller.dart';
import 'package:pos/shift/submit_problem.dart';

/// The state behind closing a drawer: what was counted, the note, and the act of closing.
class CloseShiftController extends ChangeNotifier {
  CloseShiftController({
    required this._client,
    required this.summary,
    required this.isOverride,
    required this._analytics,
    this.forms,
  });

  final ApiClient _client;
  final AnalyticsPort _analytics;

  /// What the drawer is counted against.
  final ShiftSummaryResponse summary;

  /// The drawer is another cashier's, closed through `pos.shift.override`.
  final bool isOverride;

  /// The forms sent with the close. Null: none are asked.
  final ShiftFormsController? forms;

  num countedCash = 0;
  String notes = '';

  void setCountedCash(num value) {
    countedCash = value;
    _edited('counted_cash');
  }

  void setNotes(String value) {
    notes = value;
    _edited('notes');
  }

  void _edited(String field) {
    problem = problem?.withoutField(field);
    notifyListeners();
  }

  /// Whether a close has been tried: the note is called missing only from then on, so the screen
  /// does not open in red over a drawer that has not been counted yet.
  bool showErrors = false;

  /// The rule needs a note and there is none, once a close has been tried.
  bool get noteMissing => showErrors && !close.canClose;

  /// The server's message for each field it refused, by its JSON name.
  Map<String, String> get fieldErrors => problem?.fieldErrors ?? const {};

  /// The rule (`shiftCloseState`), applied to what is entered now.
  ShiftCloseState get close => shiftCloseState(
    expectedCash: summary.expectedCash,
    countedCash: countedCash,
    notes: notes,
    isOverride: isOverride,
  );

  bool isClosed = false;
  SubmitProblem? problem;

  bool isClosing = false;

  /// Closes the drawer with what is entered now.
  ///
  /// When the rule does not allow it nothing is sent, and [noteMissing] turns on: a drawer closed
  /// on a count nobody explained is not something to send. A required answer of [forms] left empty
  /// holds it the same way, and both are named in one press.
  Future<void> submit() async {
    // Asked again while one is on its way, it does nothing: a double tap must not close twice.
    if (isClosing) return;
    final isFilled = forms?.check() ?? true;
    if (!close.canClose || !isFilled) {
      showErrors = true;
      notifyListeners();
      return;
    }
    final note = notes.trim();
    isClosing = true;
    problem = null;
    notifyListeners();
    try {
      await PosApi.shiftsClose(
        _client,
        (id: summary.shiftId),
        CloseShiftDTO(
          countedCash: countedCash,
          notes: note.isEmpty ? null : note,
          forms: forms?.collect(),
        ),
      );
      isClosed = true;
      await _analytics.logEvent('tenant_shift_close');
    } on ApiError catch (failure) {
      problem = SubmitProblem.answered(
        failure,
        fields: ['counted_cash', 'notes', ...?forms?.paths],
      );
      if (!problem!.mayHaveSucceeded) await forms?.refused(failure);
    } on TransportException {
      problem = const SubmitProblem.noAnswer();
    } finally {
      isClosing = false;
    }
    notifyListeners();
  }
}
