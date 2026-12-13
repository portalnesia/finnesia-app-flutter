/*
 * Copyright (c) Portalnesia - All Rights Reserved
 * Unauthorized copying of this file, via any medium is strictly prohibited
 * Proprietary and confidential
 * Written by Putu Aditya <aditya@portalnesia.com>
 */

import 'package:flutter/material.dart';
import 'package:pn_pos/src/shift_gate.dart';
import 'package:pn_pos/src/shift_leave_reminder.dart';
import 'package:pn_types/src/pos.dart';
import 'package:pn_types/src/pos_shift.dart';
import 'package:pn_ui/src/theme/app_theme.dart';
import 'package:pn_ui/src/widgets/state_view.dart';
import 'package:pos/app/app_scope.dart';
import 'package:pos/l10n/app_localizations.dart';
import 'package:pos/screens/shift/open_shift_notice_panels.dart';
import 'package:pos/screens/shift/open_shift_panel.dart';
import 'package:pos/state/loadable.dart';
import 'package:pos/state/shift_controller.dart';
import 'package:pos/till/cart_parking.dart';

/// S4: the screen between a signed-in cashier and the till.
///
/// It reads whether the cashier may sell, and shows the reason when they may not. [till] is what
/// it shows when they may.
///
/// The [ShiftController] belongs to this screen, so signing out (which replaces the screen) also
/// forgets which shift the cashier chose to continue. That is the point: a decision kept past the
/// cashier who made it would silently resume yesterday's shift (`plan/ui/findings.md` F6).
class ShiftGateScreen extends StatefulWidget {
  const ShiftGateScreen({super.key, required this.till});

  /// The shift is the one the cashier is working in, or null when the company runs without
  /// shifts. The preferences come with it: the gate already read them, and the till branches on
  /// them.
  final Widget Function(
    BuildContext context,
    POSShift? shift,
    POSPreferences? preferences,
  )
  till;

  @override
  State<ShiftGateScreen> createState() => _ShiftGateScreenState();
}

class _ShiftGateScreenState extends State<ShiftGateScreen> {
  ShiftController? _controller;
  ValueNotifier<int>? _shiftClosed;
  ValueNotifier<POSShift?>? _activeShift;
  ValueNotifier<POSShift?>? _leaveReminder;
  ValueNotifier<DateTime?>? _keptAt;
  ValueNotifier<int>? _shiftRecheck;
  ValueNotifier<int>? _shiftRejected;

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    if (_controller != null) return;
    final services = AppScope.of(context);
    final session = services.session.current;
    final controller = ShiftController(
      client: services.client,
      outletId: session?.outletId ?? '',
      userId: session?.user?.id,
      analytics: services.analytics,
      // The last answer, kept per cashier, opens the till when the server cannot be reached.
      copyStore: services.tillCacheStore,
      companyId: session?.companyId ?? '',
      now: services.loginDeps.now,
      // The shift turned out to be gone: the till keeps its basket as a held basket before it
      // gives way to the shift screen.
      onShiftEnded: services.cartParking.park,
    );
    _controller = controller;
    // Told every time the controller has something new to report, so the shell above this gate
    // — which cannot see `controller` itself — knows whether there is a shift to show a detail
    // of. Registered before `load()`, so the first answer is reported too.
    _activeShift = services.activeShift;
    _leaveReminder = services.shiftLeaveReminder;
    _keptAt = services.shiftKeptAt;
    controller.addListener(_reportActiveShift);
    controller.load();
    // A shift closed from inside the app: the drawer this gate let the cashier into no longer
    // exists, and the till would keep selling into it. Reading again answers with the open form.
    _shiftClosed = services.shiftClosed..addListener(_onShiftClosed);
    // The till reached the server again: a gate standing on the kept copy reads the shift again,
    // and a shift closed elsewhere meanwhile sends the cashier to the shift screen.
    _shiftRecheck = services.shiftRecheck..addListener(_onShiftRecheck);
    // The server refused a sale because the shift is gone: read it again whatever the gate stands
    // on, so the till gives way the same way.
    _shiftRejected = services.shiftRejected..addListener(_onShiftRejected);
  }

  void _onShiftRejected() => _controller?.confirmShift();

  void _onShiftClosed() => _controller?.load();

  void _onShiftRecheck() => _controller?.recheck();

  void _reportActiveShift() {
    final controller = _controller;
    final shift = controller?.activeShift;
    _activeShift?.value = shift;
    _keptAt?.value = controller?.keptAt;
    // The app's exit paths remind the cashier of this shift before letting them go. Whether the
    // shift was resumed does not matter: a shift left at the "already open" panel is still an
    // open drawer.
    final remind =
        controller != null &&
        shouldWarnOnLeave(
          requireShift: controller.preferences?.requireShift ?? true,
          shiftStateKnown: controller.state is Ready<ShiftContext>,
          shiftId: shift?.id,
          shiftOwnerId: shift?.cashierId,
          currentUserId: controller.userId,
        );
    _leaveReminder?.value = remind ? shift : null;
  }

  @override
  void dispose() {
    _shiftClosed?.removeListener(_onShiftClosed);
    _shiftRecheck?.removeListener(_onShiftRecheck);
    _shiftRejected?.removeListener(_onShiftRejected);
    _controller?.removeListener(_reportActiveShift);
    // The shift this gate reported is not cleared here. Dispose runs while the framework tears
    // the tree down, and the screens still mounted listen to those notifiers, so a write now
    // marks them dirty while the tree is locked and throws. The services clear them when the
    // session signs out, which is what removes this gate.
    _controller?.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final controller = _controller!;
    return ListenableBuilder(
      listenable: controller,
      builder: (context, _) {
        final l10n = L10n.of(context);
        final state = controller.state;
        if (state is Failed<ShiftContext>) {
          return Scaffold(
            body: StateView(
              // The server's own sentence when it refused, the gate's own when nobody answered.
              // A refusal is the server's to explain: 402 SUBSCRIPTION_EXPIRED is the one a
              // cashier will meet here, and "check the connection and try again" would send them
              // to check a router for something only the owner can fix. The Menu already reads a
              // failed load this way, so this is the gate agreeing with its sibling rather than a
              // rule of its own.
              title: failedReadText(state.error, l10n.shiftLoadFailed),
              actionLabel: l10n.commonRetry,
              onAction: controller.load,
            ),
          );
        }
        // The till was selling on the kept copy and the server, reached again, no longer has that
        // shift open: said above whichever panel the cashier is sent to, until they act on it.
        final notice = controller.shiftEndedElsewhere
            ? switch (controller.cartParked) {
                CartParkOutcome.held => l10n.shiftEndedElsewhereCartHeld,
                CartParkOutcome.notStored =>
                  l10n.shiftEndedElsewhereCartNotStored,
                _ => l10n.shiftEndedElsewhere,
              }
            : null;
        // `resolveShiftGate` answers alreadyOpen and heldByOther only for a shift that exists (the
        // first returns shiftRequired when there is none, the second reads its cashier), so the
        // `!` below cannot be null.
        return switch (controller.gate) {
          ShiftGateState.cart => widget.till(
            context,
            controller.activeShift,
            controller.preferences,
          ),
          ShiftGateState.shiftRequired => _Centered(
            notice: notice,
            child: OpenShiftPanel(controller: controller),
          ),
          ShiftGateState.alreadyOpen => _Centered(
            notice: notice,
            child: AlreadyOpenPanel(
              shift: controller.activeShift!,
              onContinue: controller.resume,
            ),
          ),
          ShiftGateState.heldByOther => _Centered(
            notice: notice,
            child: HeldByOtherPanel(shift: controller.activeShift!),
          ),
          ShiftGateState.loading => Scaffold(
            body: StateView.loading(label: l10n.commonLoading),
          ),
        };
      },
    );
  }
}

/// One column in the middle of the screen, the same at every width: each panel here is a title,
/// a sentence and one action, and two columns would be a layout for the sake of a layout.
class _Centered extends StatelessWidget {
  const _Centered({required this.child, this.notice});

  final Widget child;

  /// A sentence above the panel about why the cashier is here, or null.
  final String? notice;

  @override
  Widget build(BuildContext context) {
    final shown = notice;
    return Scaffold(
      body: SafeArea(
        child: Center(
          child: SingleChildScrollView(
            padding: const EdgeInsets.all(32),
            child: ConstrainedBox(
              constraints: const BoxConstraints(maxWidth: 440),
              child: shown == null
                  ? child
                  : Column(
                      mainAxisSize: MainAxisSize.min,
                      crossAxisAlignment: CrossAxisAlignment.stretch,
                      children: [
                        Semantics(
                          liveRegion: true,
                          child: Text(
                            shown,
                            style: Theme.of(context).textTheme.bodyMedium!
                                .copyWith(color: context.pn.errorText),
                          ),
                        ),
                        const SizedBox(height: 24),
                        child,
                      ],
                    ),
            ),
          ),
        ),
      ),
    );
  }
}
