/*
 * Copyright (c) Portalnesia - All Rights Reserved
 * Unauthorized copying of this file, via any medium is strictly prohibited
 * Proprietary and confidential
 * Written by Putu Aditya <aditya@portalnesia.com>
 */

import 'package:pn_types/src/api/api_error.dart';
import 'package:pn_types/src/api/transport.dart';
import 'package:pos/shift/submit_problem.dart';

/// What came of adding a customer or a product from the till.
///
/// Sealed, so the screen must name all four. [QuickCreateInvalid] is separate from
/// [QuickCreateRejected] because nothing was sent: the cashier is told what to fix without a round
/// trip that the server would refuse anyway.
sealed class QuickCreateOutcome<T> {
  const QuickCreateOutcome();
}

/// It exists now.
final class QuickCreateOk<T> extends QuickCreateOutcome<T> {
  const QuickCreateOk(this.created);

  final T created;
}

/// Nothing was sent: the name was empty once trimmed.
final class QuickCreateInvalid<T> extends QuickCreateOutcome<T> {
  const QuickCreateInvalid();
}

/// The server refused it, and [message] is its own sentence about why.
///
/// [fieldErrors] and [placedOnFields] mean what they mean on [SubmitProblem]: the server's message
/// per form field, and whether all of the refusal stands under the form's fields.
final class QuickCreateRejected<T> extends QuickCreateOutcome<T> {
  const QuickCreateRejected(
    this.message, {
    this.fieldErrors = const {},
    this.placedOnFields = false,
  });

  final String message;
  final Map<String, String> fieldErrors;
  final bool placedOnFields;
}

/// No answer at all. A different situation from a refusal, and the screen words it differently.
final class QuickCreateUnavailable<T> extends QuickCreateOutcome<T> {
  const QuickCreateUnavailable();
}

/// Sends one create at a time, and reads its failure the way the till words it.
///
/// While one is in flight another call gets **the same future** and sends nothing, as
/// `CheckoutService.submit` does: the form is disabled while saving, so a second call could only
/// come from a caller that skipped that, and creating a second customer or product is not
/// something to do on its behalf.
final class QuickCreateRunner<T> {
  Future<QuickCreateOutcome<T>>? _inFlight;

  ///
  /// [fields] are the server field names the form shows a message under.
  Future<QuickCreateOutcome<T>> run(
    Future<T> Function() send, {
    Iterable<String> fields = const [],
  }) {
    final running = _inFlight;
    if (running != null) return running;
    return _inFlight = _send(send, fields).whenComplete(() => _inFlight = null);
  }

  Future<QuickCreateOutcome<T>> _send(
    Future<T> Function() send,
    Iterable<String> fields,
  ) async {
    try {
      return QuickCreateOk(await send());
    } on ApiError catch (failure) {
      // Read the way every form reads a failure: only a 4xx is a refusal. A 5xx may have
      // committed, and a 2xx that could not be read means it exists: neither is a sentence to
      // show as the server's.
      final problem = SubmitProblem.answered(failure, fields: fields);
      if (problem.mayHaveSucceeded) return const QuickCreateUnavailable();
      return QuickCreateRejected(
        failure.message,
        fieldErrors: problem.fieldErrors,
        placedOnFields: problem.placedOnFields,
      );
    } on TransportException {
      return const QuickCreateUnavailable();
    }
  }
}

/// What a quick-create form shows for [outcome], in the shape every form shows a failed save.
///
/// Null when there is nothing to show: it was created, or nothing was sent ([QuickCreateInvalid]
/// is the form's own fields to say).
SubmitProblem? submitProblemOf<T>(QuickCreateOutcome<T> outcome) =>
    switch (outcome) {
      QuickCreateRejected(
        :final message,
        :final fieldErrors,
        :final placedOnFields,
      ) =>
        SubmitProblem(
          message: message,
          mayHaveSucceeded: false,
          fieldErrors: fieldErrors,
          placedOnFields: placedOnFields,
        ),
      QuickCreateUnavailable() => const SubmitProblem.noAnswer(),
      QuickCreateOk() || QuickCreateInvalid() => null,
    };

/// `x || undefined` for an optional field the cashier left alone: empty means absent, and the
/// server validates these `omitempty`.
String? orAbsent(String value) {
  final trimmed = value.trim();
  return trimmed.isEmpty ? null : trimmed;
}
