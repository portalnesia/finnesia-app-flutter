/*
 * Copyright (c) Portalnesia - All Rights Reserved
 * Unauthorized copying of this file, via any medium is strictly prohibited
 * Proprietary and confidential
 * Written by Putu Aditya <aditya@portalnesia.com>
 */

import 'package:flutter/material.dart';
import 'package:pn_types/src/pos_shift.dart';
import 'package:pn_ui/src/theme/app_theme.dart';
import 'package:pn_ui/src/theme/tokens.dart';
import 'package:pos/app/app_scope.dart';
import 'package:pos/l10n/app_localizations.dart';
import 'package:pos/screens/common/amount_entry.dart';
import 'package:pos/screens/shift/shift_forms_section.dart';
import 'package:pos/shift/shift_forms_controller.dart';
import 'package:pos/shift/submit_problem.dart';
import 'package:pos/state/shift_controller.dart';

/// Where a shift is opened: the cash in the drawer, entered on the on-screen keypad so the
/// tablet's keyboard never has to open over it.
class OpenShiftPanel extends StatefulWidget {
  const OpenShiftPanel({super.key, required this.controller});

  final ShiftController controller;

  @override
  State<OpenShiftPanel> createState() => _OpenShiftPanelState();
}

class _OpenShiftPanelState extends State<OpenShiftPanel> {
  var _amount = 0;
  ShiftFormsController? _forms;

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    _forms ??= ShiftFormsController(
      AppScope.of(context).client,
      ShiftStage.open,
    )..load();
  }

  @override
  void dispose() {
    _forms?.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final l10n = L10n.of(context);
    final theme = Theme.of(context).textTheme;

    final forms = _forms!;

    return ListenableBuilder(
      listenable: Listenable.merge([widget.controller, forms]),
      builder: (context, _) {
        final isOpening = widget.controller.isOpening;
        final problem = widget.controller.openProblem;
        return Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          mainAxisSize: MainAxisSize.min,
          children: [
            Semantics(
              header: true,
              child: Text(l10n.shiftRequiredTitle, style: theme.headlineMedium),
            ),
            const SizedBox(height: 8),
            Text(l10n.shiftRequiredDesc, style: theme.bodyMedium),
            const SizedBox(height: 24),
            AmountEntry(
              label: l10n.shiftOpeningCashLabel,
              onChanged: (next) {
                _amount = next;
                widget.controller.openingCashEdited();
              },
              backspaceLabel: l10n.shiftKeypadBackspace,
              enabled: !isOpening,
              errorText: problem?.fieldErrors['opening_cash'],
            ),
            AbsorbPointer(
              absorbing: isOpening,
              child: ShiftFormsSection(forms: forms),
            ),
            const SizedBox(height: 16),
            ShiftFormsProblem(forms: forms),
            _Problem(problem),
            SizedBox(
              height: PnTouch.primary,
              child: FilledButton(
                onPressed: isOpening || !forms.isReady
                    ? null
                    : () => widget.controller.open(_amount, forms: forms),
                child: Text(
                  isOpening ? l10n.shiftOpening : l10n.shiftOpenButton,
                ),
              ),
            ),
          ],
        );
      },
    );
  }
}

/// Why the last attempt did not open a shift. Nothing when there is nothing to say.
class _Problem extends StatelessWidget {
  const _Problem(this.problem);

  final SubmitProblem? problem;

  @override
  Widget build(BuildContext context) {
    final shown = problem;
    // A refusal that stands entirely under the amount is already said there.
    if (shown == null || !shown.showsMessage) return const SizedBox.shrink();
    // The server's own sentence when it refused; ours when there was no answer to quote, or an
    // answer that may have opened it anyway (only a refusal is the server's to explain).
    final unavailable = L10n.of(context).shiftOpenUnavailable;
    final message = shown.mayHaveSucceeded
        ? unavailable
        : (shown.message ?? unavailable);
    return Padding(
      padding: const EdgeInsets.only(bottom: 16),
      child: Semantics(
        liveRegion: true,
        child: Text(
          message,
          style: Theme.of(context).textTheme.bodyMedium!
              .copyWith(color: context.pn.errorText),
        ),
      ),
    );
  }
}
