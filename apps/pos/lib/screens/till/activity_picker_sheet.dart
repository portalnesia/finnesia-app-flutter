/*
 * Copyright (c) Portalnesia - All Rights Reserved
 * Unauthorized copying of this file, via any medium is strictly prohibited
 * Proprietary and confidential
 * Written by Putu Aditya <aditya@portalnesia.com>
 */

import 'dart:async';

import 'package:flutter/material.dart';
import 'package:pn_pos/src/datetime.dart';
import 'package:pn_pos/src/pos_transaction_detail.dart';
import 'package:pn_types/src/api/api_error.dart';
import 'package:pn_types/src/pos.dart';
import 'package:pn_ui/src/theme/app_theme.dart';
import 'package:pn_ui/src/widgets/top_notice.dart';
import 'package:pos/l10n/app_localizations.dart';
import 'package:pos/screens/common/paged_list.dart';
import 'package:pos/screens/till/pos_sheet.dart';
import 'package:pos/state/loadable.dart' show isServerOrNetworkFailure;
import 'package:pos/state/paged_loadable.dart';
import 'package:pos/till/activity_items_controller.dart';
import 'package:pos/till/transaction_detail_controller.dart';
import 'package:pos/till/visit_billing.dart';

/// `HH:MM` the way the cashier reads it, or null when the visit has no time.
String? visitTimeText(String? time) =>
    time == null || time.isEmpty ? null : time.replaceFirst(':', '.');

/// [item] as the sale takes it, its date and time worded for the cashier.
ActivityItemForSale visitForSale(POSActivityItem item) =>
    ActivityItemForSale.of(
      item,
      dateText: formatDateOnly(item.activityDate),
      timeText: visitTimeText(item.time),
    );

/// A visit the cashier tapped, with what it still has to pay when that had to be read.
typedef PickedVisit = ({POSActivityItem item, POSActivityItemCharges? charges});

/// Today's visits of the outlet, to bill the sale to one (`pos-visits-dialog.tsx`). Each opening
/// reads again: another till may have billed a visit since. While it is open the list follows the
/// changes the server tells of, behind the rows on screen.
///
/// Answers the tapped visit, or null when the sheet was closed. A visit that is already paid can
/// still be chosen. One with charges is read before the sheet closes: a read that fails leaves the
/// sale as it is, so a visit is never billed without its charges.
Future<PickedVisit?> showActivityPickerSheet(
  BuildContext context, {
  required ActivityItemsController controller,
  required String selectedId,
}) => showPosSheet<PickedVisit>(
  context,
  heightFactor: 0.9,
  builder: (context) => _ActivityPickerBody(
    controller: controller,
    selectedId: selectedId,
    onPick: (picked) => Navigator.of(context).pop(picked),
  ),
);

/// Opens the picker and puts the tapped visit on the sale, with its customer and salesperson.
/// [onPicked] is told at once, before the customer's pricing is read.
Future<void> chooseVisit(
  BuildContext context, {
  required ActivityItemsController visits,
  required TransactionDetailController detail,
  required bool salesOn,
  bool namesVisit = false,
}) async {
  final picked = await showActivityPickerSheet(
    context,
    controller: visits,
    selectedId: detail.detail.activityItemId,
  );
  if (picked == null) return;
  final visit = visitForSale(picked.item);
  final billing = visits.billing;
  if (billing == null) {
    await detail.pickActivityItem(visit, salesOn: salesOn);
    return;
  }
  final placed = await billing.place(visit, picked.charges, salesOn: salesOn);
  if (!context.mounted) return;
  final l10n = L10n.of(context);
  final said = [
    if (namesVisit && placed.stored && placed.opened == null)
      l10n.visitBilledTo(visit.label),
    ..._placedNotices(l10n, placed),
  ];
  if (said.isNotEmpty) showTopNotice(context, message: said.join('\n'));
}

List<String> _placedNotices(L10n l10n, VisitPlaced placed) => [
  if (!placed.stored)
    l10n.visitCartNotHeld
  else if (placed.opened case final label?)
    l10n.visitHeldOpened(label),
  if (placed.heldAs case final name?) l10n.visitCartHeld(name),
  if (placed.queued > 0) l10n.visitChargesInQueue(placed.queued),
  if (placed.held.isNotEmpty)
    l10n.visitChargesInHeld(
      placed.held.fold(0, (sum, h) => sum + h.count),
      placed.held.map((h) => h.label).join(', '),
    ),
  if (placed.unavailable.isNotEmpty)
    l10n.visitChargesUnavailable(placed.unavailable.join(', ')),
];

class _ActivityPickerBody extends StatefulWidget {
  const _ActivityPickerBody({
    required this.controller,
    required this.selectedId,
    required this.onPick,
  });

  final ActivityItemsController controller;
  final String selectedId;
  final ValueChanged<PickedVisit> onPick;

  @override
  State<_ActivityPickerBody> createState() => _ActivityPickerBodyState();
}

class _ActivityPickerBodyState extends State<_ActivityPickerBody> {
  static const _debounce = Duration(milliseconds: 300);

  String _search = '';
  Timer? _timer;

  /// The tapped visit whose charges are being read; the list waits for them.
  String? _readingId;
  late final _items = PagedLoadable<POSActivityItem>(
    (cursor) => widget.controller.readPage(_search, cursor),
  );

  @override
  void initState() {
    super.initState();
    widget.controller.changes?.addListener(_onChanged);
    unawaited(_items.load());
  }

  /// A read that fails says nothing: nobody asked for it, and the rows on screen stay.
  void _onChanged() => unawaited(_items.refreshShown());

  Future<void> _pick(POSActivityItem item) async {
    if (_readingId != null) return;
    if (!(widget.controller.billing?.needsRead(item) ?? false)) {
      widget.onPick((item: item, charges: null));
      return;
    }
    setState(() => _readingId = item.id);
    try {
      final charges = await widget.controller.readCharges(item.id);
      if (mounted) widget.onPick((item: item, charges: charges));
    } on Object catch (error) {
      if (!isServerOrNetworkFailure(error)) rethrow;
      if (!mounted) return;
      setState(() => _readingId = null);
      showTopNotice(
        context,
        // A refusal says what is wrong with the visit; anything else is the connection.
        message:
            error is ApiError &&
                error.status >= 400 &&
                error.status < 500 &&
                error.message.isNotEmpty
            ? error.message
            : L10n.of(context).visitChargesLoadFailed,
      );
    }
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
    widget.controller.changes?.removeListener(_onChanged);
    _items.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final l10n = L10n.of(context);
    // Without the inset the last rows would sit behind the keyboard while searching.
    return Padding(
      padding: EdgeInsets.only(bottom: MediaQuery.viewInsetsOf(context).bottom),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          PosSheetHeader(title: l10n.visitsTitle),
          Padding(
            padding: const EdgeInsets.fromLTRB(16, 12, 16, 8),
            child: TextField(
              key: const Key('activity-search'),
              textInputAction: TextInputAction.search,
              decoration: InputDecoration(
                hintText: l10n.visitSearch,
                prefixIcon: const Icon(Icons.search),
              ),
              onChanged: _onSearch,
            ),
          ),
          Expanded(
            child: PagedListPane<POSActivityItem>(
              source: _items,
              failedTitle: l10n.visitsLoadFailed,
              emptyTitle: _search.isEmpty
                  ? l10n.visitsEmpty
                  : l10n.visitsNoMatch,
              moreFailedLabel: l10n.shiftDetailMoreFailed,
              itemBuilder: (context, item) => _VisitTile(
                item: item,
                selected: item.id == widget.selectedId,
                reading: item.id == _readingId,
                onTap: _readingId == null ? () => _pick(item) : null,
              ),
            ),
          ),
        ],
      ),
    );
  }
}

class _VisitTile extends StatelessWidget {
  const _VisitTile({
    required this.item,
    required this.selected,
    required this.reading,
    required this.onTap,
  });

  final POSActivityItem item;
  final bool selected;
  final bool reading;
  final VoidCallback? onTap;

  @override
  Widget build(BuildContext context) {
    final l10n = L10n.of(context);
    final theme = Theme.of(context).textTheme;
    final customer = item.customer;
    final name = customer == null
        ? l10n.visitNoCustomer
        : [
            customer.name,
            if ((customer.code ?? '').isNotEmpty) customer.code!,
          ].join(' · ');
    final status = switch (item.status) {
      POSActivityItemStatus.planned => l10n.visitStatusPlanned,
      POSActivityItemStatus.running => l10n.visitStatusRunning,
      POSActivityItemStatus.done => l10n.visitStatusDone,
      POSActivityItemStatus.noShow => l10n.visitStatusNoShow,
      null => null,
    };
    final marks = [?status, if (item.isPaid) l10n.visitBilled];
    return ListTile(
      key: Key('activity-${item.id}'),
      contentPadding: EdgeInsets.zero,
      selected: selected,
      trailing: reading
          ? SizedBox.square(
              dimension: 20,
              child: CircularProgressIndicator(
                strokeWidth: 2,
                semanticsLabel: l10n.visitReading,
              ),
            )
          : selected
          ? const Icon(Icons.check)
          : null,
      title: Text(name),
      subtitle: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            [
              visitTimeText(item.time) ?? l10n.visitNoTime,
              item.typeName,
              item.staffName,
              item.outletName ?? '',
            ].where((part) => part.isNotEmpty).join(' · '),
          ),
          if (item.chargeCount > 0)
            Text(
              l10n.visitCharges(item.chargeCount),
              style: theme.bodySmall!.copyWith(fontWeight: FontWeight.w600),
            ),
          if (marks.isNotEmpty)
            Text(
              marks.join(' · '),
              style: theme.bodySmall!.copyWith(color: context.pn.inkMuted),
            ),
        ],
      ),
      onTap: onTap,
    );
  }
}
