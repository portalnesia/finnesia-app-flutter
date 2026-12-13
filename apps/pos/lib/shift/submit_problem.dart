/*
 * Copyright (c) Portalnesia - All Rights Reserved
 * Unauthorized copying of this file, via any medium is strictly prohibited
 * Proprietary and confidential
 * Written by Putu Aditya <aditya@portalnesia.com>
 */

import 'package:pn_types/src/api/api_error.dart';

/// Why a write to the server did not work, as far as the screen can tell the cashier.
///
/// [message] is the server's own sentence when it refused (a refusal is the server's to explain).
/// [mayHaveSucceeded] is true when the answer was not a plain no: the write may have been made
/// anyway, and the cashier must not be told it was not (`plan/ui/findings.md` F34).
///
/// [fieldErrors] is the server's message per form field (`error.details[].field`), shown under that
/// field. [placedOnFields] says every part of the refusal stands under a field of the form, so the
/// form's own message would only repeat it.
final class SubmitProblem {
  const SubmitProblem({
    this.message,
    required this.mayHaveSucceeded,
    this.fieldErrors = const {},
    this.placedOnFields = false,
  });

  /// No answer at all: the connection dropped, and nothing is known.
  const SubmitProblem.noAnswer() : this(mayHaveSucceeded: true);

  /// What the server answered instead of a yes. [fields] are the server field names the form
  /// shows a message under.
  ///
  /// Only a 4xx is a refusal. A 5xx may have committed before it failed, and a 2xx that could not
  /// be read means the write was made: neither is "no", and neither is about a field.
  factory SubmitProblem.answered(
    ApiError failure, {
    Iterable<String> fields = const [],
  }) {
    final isRefusal = failure.status >= 400 && failure.status < 500;
    final fieldErrors = isRefusal
        ? apiFieldErrors(failure)
        : const <String, String>{};
    return SubmitProblem(
      message: failure.message,
      mayHaveSucceeded: !isRefusal,
      fieldErrors: fieldErrors,
      placedOnFields:
          fieldErrors.isNotEmpty && !hasUnplacedDetails(failure, fields),
    );
  }

  final String? message;
  final bool mayHaveSucceeded;
  final Map<String, String> fieldErrors;
  final bool placedOnFields;

  /// Whether the form's own message is shown: everything except a refusal that stands entirely
  /// under its fields.
  bool get showsMessage => !placedOnFields;

  /// The same problem once the cashier has edited [field]: they are already fixing what it said.
  SubmitProblem withoutField(String field) {
    if (!fieldErrors.containsKey(field)) return this;
    return SubmitProblem(
      message: message,
      mayHaveSucceeded: mayHaveSucceeded,
      fieldErrors: Map.of(fieldErrors)..remove(field),
      placedOnFields: placedOnFields,
    );
  }
}
