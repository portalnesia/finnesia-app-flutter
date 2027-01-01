/*
 * Copyright (c) Portalnesia - All Rights Reserved
 * Unauthorized copying of this file, via any medium is strictly prohibited
 * Proprietary and confidential
 * Written by Putu Aditya <aditya@portalnesia.com>
 */

import 'package:flutter/material.dart';
import 'package:pn_pos/src/datetime.dart';
import 'package:pn_pos/src/format.dart';
import 'package:pn_pos/src/js_compat.dart';
import 'package:pn_pos/src/pos_pending_sale.dart';
import 'package:pn_pos/src/pos_receipt.dart';
import 'package:pn_pos/src/pos_serial_warning.dart';
import 'package:pn_ui/src/theme/app_theme.dart';
import 'package:pn_ui/src/theme/tokens.dart';
import 'package:pn_ui/src/widgets/state_view.dart';
import 'package:pos/app/app_scope.dart';
import 'package:pos/branding/user_avatar.dart';
import 'package:pos/l10n/app_localizations.dart';
import 'package:pos/printer/print_receipt.dart' show shortRef;
import 'package:pos/queue/pending_sales_controller.dart';
import 'package:pos/screens/common/screen_header.dart';
import 'package:pos/screens/common/serial_warnings.dart';
import 'package:pos/screens/common/tender_label.dart';
import 'package:pos/screens/queue/pending_sale_detail_sheet.dart';
import 'package:pos/state/loadable.dart';

/// S17: every sale this tablet has taken money for and not yet had confirmed
/// (`plan/offline-queue/README.md` §7).
///
/// Reached from the Menu card and the status strip item, both of which push this — there is no
/// list to scroll to it, only ever this one screen.
class PendingSalesScreen extends StatefulWidget {
  const PendingSalesScreen({super.key});

  @override
  State<PendingSalesScreen> createState() => _PendingSalesScreenState();
}

class _PendingSalesScreenState extends State<PendingSalesScreen> {
  PendingSalesController? _controller;

  /// Sales sent with numbers the server dropped, until the cashier closes the note. Not part of
  /// the money queue: they are not pending or failed, and the counters do not count them.
  List<SerialWarningEntry> _warned = const [];

  Future<void> _loadWarned() async {
    final scope = SerialWarningsScope.maybeOf(context);
    if (scope == null) return;
    final entries = await scope.store.readAll(scope.companyId);
    if (mounted) setState(() => _warned = entries);
  }

  Future<void> _dismissWarned(String clientRef) async {
    final scope = SerialWarningsScope.maybeOf(context);
    if (scope == null) return;
    await scope.store.remove(scope.companyId, clientRef);
    await _loadWarned();
  }

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    if (_controller != null) return;
    final services = AppScope.of(context);
    _controller = PendingSalesController(
      store: services.pendingSaleStore,
      sync: services.queueSync,
      analytics: services.analytics,
    )..load();
    // A pass over the queue (Kirim sekarang) is what makes a note, so the notes are read again
    // each time the queue is.
    _controller!.addListener(_loadWarned);
    _loadWarned();
  }

  @override
  void dispose() {
    _controller?.removeListener(_loadWarned);
    _controller?.dispose();
    super.dispose();
  }

  /// Throwing a queued sale away leaves the drawer short of money it actually took, so it asks
  /// first. The safe answer is the quiet one and the destructive one is the filled one, so it is
  /// not the easier one to hit (`held_orders_sheet.dart`).
  Future<void> _confirmDiscard(String clientRef) async {
    final l10n = L10n.of(context);
    final confirmed = await showDialog<bool>(
      context: context,
      builder: (context) => AlertDialog(
        title: Text(l10n.queueDiscardTitle),
        content: Text(l10n.queueDiscardDesc),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(context).pop(false),
            child: Text(l10n.commonCancel),
          ),
          FilledButton(
            onPressed: () => Navigator.of(context).pop(true),
            child: Text(l10n.queueDiscard),
          ),
        ],
      ),
    );
    if (confirmed == true) await _controller!.discard(clientRef);
  }

  @override
  Widget build(BuildContext context) {
    final controller = _controller!;
    final l10n = L10n.of(context);

    return Scaffold(
      body: SafeArea(
        child: Column(
          children: [
            ScreenHeader(
              title: l10n.queueTitle,
              trailing: Wrap(
                crossAxisAlignment: WrapCrossAlignment.center,
                children: [
                  // Wrapped, not replaced: the button keeps its place and its enabled state, and
                  // the avatar goes after it.
                  ListenableBuilder(
                    listenable: controller,
                    builder: (context, _) => TextButton(
                      onPressed: controller.isSending
                          ? null
                          : controller.sendNow,
                      child: Text(l10n.queueSendNow),
                    ),
                  ),
                  const UserAvatar(),
                ],
              ),
            ),
            Expanded(
              child: ListenableBuilder(
                listenable: controller,
                builder: (context, _) => switch (controller.state) {
                  Loading() => StateView.loading(label: l10n.commonLoading),
                  Failed() => StateView(
                    title: l10n.queueLoadFailed,
                    actionLabel: l10n.commonRetry,
                    onAction: controller.load,
                  ),
                  Ready(data: []) when _warned.isEmpty => StateView(
                    title: l10n.queueEmpty,
                  ),
                  Ready(:final data) => ListView(
                    padding: const EdgeInsets.symmetric(horizontal: 16),
                    children: [
                      for (final sale in data)
                        _PendingSaleRow(
                          entry: sale,
                          onRetry: () => controller.retry(sale.clientRef),
                          onDiscard: () => _confirmDiscard(sale.clientRef),
                        ),
                      for (final note in _warned)
                        _WarnedSaleRow(
                          entry: note,
                          onDismiss: () => _dismissWarned(note.clientRef),
                        ),
                    ],
                  ),
                },
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _PendingSaleRow extends StatelessWidget {
  const _PendingSaleRow({
    required this.entry,
    required this.onRetry,
    required this.onDiscard,
  });

  final PendingSale entry;
  final VoidCallback onRetry;
  final VoidCallback onDiscard;

  @override
  Widget build(BuildContext context) {
    final l10n = L10n.of(context);
    final pn = context.pn;
    final failed = entry.status == PendingSaleStatus.failed;

    return DecoratedBox(
      decoration: BoxDecoration(
        border: Border(bottom: BorderSide(color: pn.border)),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          // The buttons sit outside the tap area, so pressing one never opens the sale.
          MergeSemantics(
            child: Semantics(
              button: true,
              child: InkWell(
                key: Key('pending-open-${entry.clientRef}'),
                onTap: () => showPendingSaleDetailSheet(context, entry: entry),
                child: Padding(
                  padding: const EdgeInsets.symmetric(vertical: 12),
                  child: Row(
                    children: [
                      Expanded(child: _PendingSaleSummary(entry: entry)),
                      const SizedBox(width: 8),
                      Icon(
                        Icons.chevron_right,
                        color: pn.inkMuted,
                        semanticLabel: l10n.queueOpenDetail,
                      ),
                    ],
                  ),
                ),
              ),
            ),
          ),
          Padding(
            padding: const EdgeInsets.only(bottom: 12),
            child: Align(
              alignment: Alignment.centerRight,
              child: Wrap(
                spacing: 8,
                children: [
                  SizedBox(
                    height: PnTouch.min,
                    child: TextButton(
                      onPressed: onDiscard,
                      child: Text(l10n.queueDiscard),
                    ),
                  ),
                  // Only a failed sale can be retried verbatim: a pending one is already going
                  // to be tried again by the drain loop, and pressing this on it would send
                  // nothing that is not already going to be sent (`isFinalError`, `pn_pos`).
                  if (failed)
                    SizedBox(
                      height: PnTouch.min,
                      child: FilledButton(
                        onPressed: onRetry,
                        child: Text(l10n.queueRetry),
                      ),
                    ),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }
}

/// What tells one queued sale from another: when, how much, what was sold, how it was paid, and
/// why it has not gone through.
class _PendingSaleSummary extends StatelessWidget {
  const _PendingSaleSummary({required this.entry});

  final PendingSale entry;

  /// "2x Kopi Susu, +2 lainnya": the first menu and how many other lines follow it. Add-ons are
  /// part of their menu. Null for an entry that kept no goods.
  String? _goods(L10n l10n) {
    final menus = posReceiptLines(
      invoiceItems: invoiceItemsOf(entry.receipt.items),
      fallbackName: l10n.saleDetailUnknownProduct,
    ).where((line) => !line.isAddon).toList();
    if (menus.isEmpty) return null;
    final first = '${formatCount(menus.first.quantity)}x ${menus.first.name}';
    if (menus.length == 1) return first;
    return '$first, ${l10n.serialLineMore(formatCount(menus.length - 1))}';
  }

  /// Who bought it, how it was paid, where the guest sits and the code the temporary receipt is matched by.
  String _facts(BuildContext context, L10n l10n) {
    final knownNames = AppScope.of(context).tenderMethods.names;
    final methods = {
      for (final payment in entry.recordedPayments)
        tenderMethodLabel(l10n, payment.method, knownNames: knownNames),
    };
    final table = orAbsent(entry.payload.tableNumber);
    final queue = orAbsent(entry.payload.queueNumber);
    return [
      ?orAbsent(entry.receipt.customerName),
      if (methods.isNotEmpty) methods.join(', '),
      if (table != null) '${l10n.posTableNumber} $table',
      if (queue != null) '${l10n.posQueueNumber} $queue',
      '${l10n.posQueuedRef} ${shortRef(entry.clientRef)}',
    ].join(' · ');
  }

  @override
  Widget build(BuildContext context) {
    final l10n = L10n.of(context);
    final theme = Theme.of(context).textTheme;
    final pn = context.pn;
    final failed = entry.status == PendingSaleStatus.failed;
    final error = orAbsent(entry.error);
    final goods = _goods(l10n);
    final errorStyle = theme.bodyMedium!.copyWith(color: pn.errorText);
    final mutedStyle = theme.bodyMedium!.copyWith(color: pn.inkMuted);

    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        // Wraps instead of squeezing the time when the text is large.
        Wrap(
          alignment: WrapAlignment.spaceBetween,
          spacing: 12,
          children: [
            Text(formatDateTime(entry.paidAt), style: theme.bodyLarge),
            Text(
              formatCurrency(entry.receipt.grandTotal),
              style: theme.titleMedium,
            ),
          ],
        ),
        const SizedBox(height: 4),
        if (goods != null) Text(goods, style: theme.bodyLarge),
        Text(_facts(context, l10n), style: mutedStyle),
        const SizedBox(height: 4),
        Text(
          failed ? l10n.queueStatusFailed : l10n.queueStatusPending,
          style: failed ? errorStyle : mutedStyle,
        ),
        // The server's own sentence, unchanged: what to fix is often something only it knows
        // (F14). Shown for a `pending` sale as well as a `failed` one: a sale the server
        // **blocks** (402, or 403 `outlet_inactive`) stays `pending` while the drain loop
        // retries it, so this is the only place the cashier can see why it is not going through
        // (`queue_sync.dart`, spec §3a 5).
        if (error != null) Text(error, style: errorStyle),
      ],
    );
  }
}

/// What did not go with the visit of a sale the server took. A link it dropped is named by its error
/// key; a charge it could not mark paid, by a sentence of its own (`activityWarningText`).
String _notLinked(L10n l10n, String key) => switch (key) {
  final sentence when !RegExp(r'^\w*$').hasMatch(sentence) =>
    l10n.visitChargeWarning(sentence),
  'pos_activity_item_cancelled' => l10n.queueActivityNotLinkedCancelled,
  'pos_activity_item_not_confirmed' => l10n.queueActivityNotLinkedNotConfirmed,
  'pos_activity_item_not_found' => l10n.queueActivityNotLinkedNotFound,
  'pos_activity_item_link_refused' => l10n.queueActivityNotLinkedRefused,
  _ => l10n.queueActivityNotLinked,
};

/// A sale the server took, without some of its numbers or its visit: sent, so neither pending nor
/// failed, but the cashier is told what went and why until they close the note. Nothing to
/// confirm: closing it only forgets the note, the sale stays as it was posted.
class _WarnedSaleRow extends StatelessWidget {
  const _WarnedSaleRow({required this.entry, required this.onDismiss});

  final SerialWarningEntry entry;
  final VoidCallback onDismiss;

  @override
  Widget build(BuildContext context) {
    final l10n = L10n.of(context);
    final theme = Theme.of(context).textTheme;
    final pn = context.pn;
    final number = entry.saleNumber ?? formatDateTime(entry.paidAt);
    return DecoratedBox(
      key: Key('warned-${entry.clientRef}'),
      decoration: BoxDecoration(
        border: Border(bottom: BorderSide(color: pn.border)),
      ),
      child: Padding(
        padding: const EdgeInsets.symmetric(vertical: 12),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(l10n.serialWarnedSale(number), style: theme.bodyLarge),
            const SizedBox(height: 4),
            if (entry.warnings.isNotEmpty) ...[
              Text(
                l10n.serialWarnedStatus,
                style: theme.bodyMedium!.copyWith(color: pn.errorText),
              ),
              const SizedBox(height: 4),
              SerialWarningRows(entry: entry),
            ],
            if (entry.activityLinkWarning case final key?)
              Text(
                _notLinked(l10n, key),
                style: theme.bodyMedium!.copyWith(color: pn.errorText),
              ),
            Align(
              alignment: Alignment.centerRight,
              child: SizedBox(
                height: PnTouch.min,
                child: Semantics(
                  label: l10n.serialWarnedDismiss(number),
                  excludeSemantics: true,
                  button: true,
                  child: TextButton(
                    key: Key('warned-dismiss-${entry.clientRef}'),
                    onPressed: onDismiss,
                    child: Text(l10n.commonClose),
                  ),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
