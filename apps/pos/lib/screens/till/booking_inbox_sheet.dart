/*
 * Copyright (c) Portalnesia - All Rights Reserved
 * Unauthorized copying of this file, via any medium is strictly prohibited
 * Proprietary and confidential
 * Written by Putu Aditya <aditya@portalnesia.com>
 */

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:pn_pos/src/datetime.dart';
import 'package:pn_types/src/api/api_error.dart';
import 'package:pn_types/src/booking.dart';
import 'package:pn_ui/src/theme/app_theme.dart';
import 'package:pn_ui/src/theme/tokens.dart';
import 'package:pn_ui/src/widgets/state_view.dart';
import 'package:pn_ui/src/widgets/top_notice.dart';
import 'package:pos/booking/booking_inbox_controller.dart';
import 'package:pos/l10n/app_localizations.dart';
import 'package:pos/screens/till/activity_picker_sheet.dart';
import 'package:pos/screens/till/pos_sheet.dart';
import 'package:pos/state/loadable.dart' show isServerOrNetworkFailure;

/// The online bookings of the outlet's branch: the ones waiting for an answer first, then the ones
/// that were just taken without one. Every cashier may look; the buttons are only on a booking the
/// cashier may answer.
///
/// It follows [inbox] while it is open, so a booking answered on another device leaves the list.
Future<void> showBookingInboxSheet(
  BuildContext context, {
  required BookingInboxController inbox,
}) => showPosSheet<void>(
  context,
  heightFactor: 0.9,
  builder: (_) => _BookingInboxBody(inbox: inbox),
);

/// When [row] is, in the branch's own clock: "28/12/2026, 10.00 - 10.30".
String bookingWhenText(BookingInboxRow row) {
  final start = visitTimeText(row.start) ?? row.start;
  final end = visitTimeText(row.end);
  final time = end == null ? start : '$start - $end';
  return '${formatDateOnly(row.date)}, $time';
}

/// Why an answer was not taken: the server's own sentence when it refused, and otherwise that
/// nobody knows yet, since the answer may have arrived.
String _failureText(L10n l10n, Object error) =>
    error is ApiError &&
        error.status >= 400 &&
        error.status < 500 &&
        error.message.isNotEmpty
    ? error.message
    : l10n.bookingAnswerNoReply;

class _BookingInboxBody extends StatefulWidget {
  const _BookingInboxBody({required this.inbox});

  final BookingInboxController inbox;

  @override
  State<_BookingInboxBody> createState() => _BookingInboxBodyState();
}

class _BookingInboxBodyState extends State<_BookingInboxBody> {
  /// The bookings whose confirmation is on its way.
  final _confirming = <String>{};

  Future<void> _confirm(BookingInboxRow row) async {
    if (!_confirming.add(row.id)) return;
    setState(() {});
    final l10n = L10n.of(context);
    String said;
    try {
      await widget.inbox.confirm(row.id);
      said = l10n.bookingConfirmed(row.name);
    } on Object catch (error) {
      if (!isServerOrNetworkFailure(error)) rethrow;
      said = _failureText(l10n, error);
    } finally {
      _confirming.remove(row.id);
      if (mounted) setState(() {});
    }
    if (mounted) showTopNotice(context, message: said);
  }

  Future<void> _reject(BookingInboxRow row) async {
    final rejected = await showDialog<bool>(
      context: context,
      builder: (_) => _RejectDialog(inbox: widget.inbox, row: row),
    );
    if (rejected != true || !mounted) return;
    showTopNotice(context, message: L10n.of(context).bookingRejected(row.name));
  }

  @override
  Widget build(BuildContext context) {
    final l10n = L10n.of(context);
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        PosSheetHeader(title: l10n.bookingInboxTitle),
        Expanded(
          child: ListenableBuilder(
            listenable: widget.inbox,
            builder: (context, _) => _list(context, l10n),
          ),
        ),
      ],
    );
  }

  Widget _list(BuildContext context, L10n l10n) {
    final waiting = <BookingInboxRow>[];
    final taken = <BookingInboxRow>[];
    for (final row in widget.inbox.items) {
      (row.isWaiting ? waiting : taken).add(row);
    }
    if (waiting.isEmpty && taken.isEmpty) {
      return StateView(
        title: l10n.bookingEmpty,
        description: l10n.bookingEmptyDesc,
      );
    }
    final muted = Theme.of(context).textTheme.bodyMedium!
        .copyWith(color: context.pn.inkMuted);
    final hidden = widget.inbox.waitingCount - waiting.length;
    final children = [
      if (waiting.isNotEmpty) ...[
        _SectionTitle(l10n.bookingWaitingSection(widget.inbox.waitingCount)),
        if (!waiting.any((row) => row.canAnswer))
          Text(l10n.bookingViewOnly, style: muted),
        for (final row in waiting) _tile(row),
        if (hidden > 0)
          Padding(
            padding: const EdgeInsets.only(top: 12),
            child: Text(l10n.bookingMoreWaiting(hidden), style: muted),
          ),
      ],
      if (taken.isNotEmpty) ...[
        _SectionTitle(l10n.bookingConfirmedSection),
        for (final row in taken) _tile(row),
      ],
    ];
    return RefreshIndicator(
      onRefresh: widget.inbox.refresh,
      child: ListView.builder(
        physics: const AlwaysScrollableScrollPhysics(),
        padding: const EdgeInsets.fromLTRB(16, 0, 16, 16),
        itemCount: children.length,
        itemBuilder: (context, index) => children[index],
      ),
    );
  }

  Widget _tile(BookingInboxRow row) => _BookingTile(
    key: Key('booking-${row.id}'),
    row: row,
    confirming: _confirming.contains(row.id),
    onConfirm: () => _confirm(row),
    onReject: () => _reject(row),
  );
}

class _SectionTitle extends StatelessWidget {
  const _SectionTitle(this.text);

  final String text;

  @override
  Widget build(BuildContext context) => Padding(
    padding: const EdgeInsets.only(top: 16, bottom: 4),
    child: Semantics(
      header: true,
      child: Text(text, style: Theme.of(context).textTheme.titleSmall),
    ),
  );
}

class _BookingTile extends StatelessWidget {
  const _BookingTile({
    super.key,
    required this.row,
    required this.confirming,
    required this.onConfirm,
    required this.onReject,
  });

  final BookingInboxRow row;
  final bool confirming;
  final VoidCallback onConfirm;
  final VoidCallback onReject;

  @override
  Widget build(BuildContext context) {
    final l10n = L10n.of(context);
    final pn = context.pn;
    final theme = Theme.of(context).textTheme;
    final staff = row.staffName ?? '';
    final note = row.note?.trim() ?? '';
    final outlet = row.outletName ?? '';
    return DecoratedBox(
      decoration: BoxDecoration(
        border: Border(bottom: BorderSide(color: pn.border)),
      ),
      child: Padding(
        padding: const EdgeInsets.symmetric(vertical: 12),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Text(row.typeName, style: theme.titleMedium),
            Text(bookingWhenText(row), style: theme.bodyLarge),
            const SizedBox(height: 4),
            Text(
              [
                row.name,
                row.phone,
              ].where((part) => part.isNotEmpty).join(' · '),
              style: theme.bodyMedium,
            ),
            if (staff.isNotEmpty)
              Text(
                row.staffChosen
                    ? l10n.bookingStaff(staff)
                    : l10n.bookingStaffAssigned(staff),
                style: theme.bodyMedium,
              ),
            if (outlet.isNotEmpty)
              Text(l10n.bookingOutlet(outlet), style: theme.bodyMedium),
            if (note.isNotEmpty)
              Text(l10n.bookingNote(note), style: theme.bodyMedium),
            if (row.overdue)
              Text(
                l10n.bookingOverdue,
                style: theme.bodyMedium!.copyWith(color: pn.errorText),
              ),
            if (row.isWaiting && row.canAnswer) ...[
              const SizedBox(height: 12),
              // Side by side, or one under the other where a large text size leaves no room.
              OverflowBar(
                alignment: MainAxisAlignment.end,
                overflowAlignment: OverflowBarAlignment.end,
                spacing: 8,
                overflowSpacing: 8,
                children: [
                  OutlinedButton(
                    key: Key('booking-reject-${row.id}'),
                    style: _buttonSize,
                    onPressed: confirming ? null : onReject,
                    child: Text(l10n.bookingReject),
                  ),
                  FilledButton(
                    key: Key('booking-confirm-${row.id}'),
                    style: _buttonSize,
                    onPressed: confirming ? null : onConfirm,
                    child: Text(l10n.bookingConfirm),
                  ),
                ],
              ),
            ],
          ],
        ),
      ),
    );
  }

  /// Wide enough that the two are not mistaken for each other by a thumb.
  static const _buttonSize = ButtonStyle(
    minimumSize: WidgetStatePropertyAll(Size(120, PnTouch.min)),
  );
}

/// Asks why, and sends the refusal itself: what was typed is still there when it did not work.
class _RejectDialog extends StatefulWidget {
  const _RejectDialog({required this.inbox, required this.row});

  final BookingInboxController inbox;
  final BookingInboxRow row;

  @override
  State<_RejectDialog> createState() => _RejectDialogState();
}

class _RejectDialogState extends State<_RejectDialog> {
  /// The server's limit (`RejectActivityItemDTO`).
  static const _maxReason = 2000;

  final _reason = TextEditingController();
  bool _sending = false;
  String? _reasonError;
  String? _failure;

  @override
  void dispose() {
    _reason.dispose();
    super.dispose();
  }

  Future<void> _send() async {
    if (_sending) return;
    final l10n = L10n.of(context);
    final reason = _reason.text.trim();
    if (reason.isEmpty) {
      setState(() => _reasonError = l10n.bookingRejectReasonRequired);
      return;
    }
    setState(() {
      _sending = true;
      _failure = null;
    });
    try {
      await widget.inbox.reject(widget.row.id, reason);
      if (mounted) Navigator.of(context).pop(true);
    } on Object catch (error) {
      if (!isServerOrNetworkFailure(error)) rethrow;
      if (!mounted) return;
      setState(() {
        _sending = false;
        _failure = _failureText(l10n, error);
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    final l10n = L10n.of(context);
    final failure = _failure;
    return AlertDialog(
      constraints: PnDialog.form,
      scrollable: true,
      title: Text(l10n.bookingRejectTitle(widget.row.name)),
      content: Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Text(l10n.bookingRejectDesc),
          const SizedBox(height: 16),
          TextField(
            key: const Key('booking-reject-reason'),
            controller: _reason,
            autofocus: true,
            enabled: !_sending,
            minLines: 2,
            maxLines: 4,
            textCapitalization: TextCapitalization.sentences,
            inputFormatters: [LengthLimitingTextInputFormatter(_maxReason)],
            decoration: InputDecoration(
              labelText: l10n.bookingRejectReason,
              hintText: l10n.bookingRejectReasonHint,
              errorText: _reasonError,
              errorMaxLines: 3,
            ),
            onChanged: (_) {
              if (_reasonError != null) setState(() => _reasonError = null);
            },
          ),
          if (failure != null) ...[
            const SizedBox(height: 12),
            Semantics(
              liveRegion: true,
              child: Text(
                failure,
                style: TextStyle(color: context.pn.errorText),
              ),
            ),
          ],
        ],
      ),
      actions: [
        TextButton(
          onPressed: _sending ? null : () => Navigator.of(context).pop(),
          child: Text(l10n.commonCancel),
        ),
        FilledButton(
          key: const Key('booking-reject-send'),
          onPressed: _sending ? null : _send,
          child: Text(l10n.bookingReject),
        ),
      ],
    );
  }
}
