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
import 'package:pn_types/src/pos.dart';
import 'package:pn_ui/src/theme/app_theme.dart';
import 'package:pos/l10n/app_localizations.dart';
import 'package:pos/screens/common/paged_list.dart';
import 'package:pos/screens/till/pos_sheet.dart';
import 'package:pos/state/paged_loadable.dart';
import 'package:pos/till/activity_items_controller.dart';
import 'package:pos/till/transaction_detail_controller.dart';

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

/// Today's visits of the outlet, to bill the sale to one (`pos-visits-dialog.tsx`). Each opening
/// reads again: another till may have billed a visit since.
///
/// Answers the tapped visit, or null when the sheet was closed. A visit that already has a sale
/// can still be chosen.
Future<POSActivityItem?> showActivityPickerSheet(
  BuildContext context, {
  required ActivityItemsController controller,
  required String selectedId,
}) => showPosSheet<POSActivityItem>(
  context,
  heightFactor: 0.9,
  builder: (context) => _ActivityPickerBody(
    controller: controller,
    selectedId: selectedId,
    onPick: (item) => Navigator.of(context).pop(item),
  ),
);

/// Opens the picker and puts the tapped visit on the sale, with its customer and salesperson.
/// [onPicked] is told at once, before the customer's pricing is read.
Future<void> chooseVisit(
  BuildContext context, {
  required ActivityItemsController visits,
  required TransactionDetailController detail,
  required bool salesOn,
  ValueChanged<ActivityItemForSale>? onPicked,
}) async {
  final item = await showActivityPickerSheet(
    context,
    controller: visits,
    selectedId: detail.detail.activityItemId,
  );
  if (item == null) return;
  final visit = visitForSale(item);
  onPicked?.call(visit);
  await detail.pickActivityItem(visit, salesOn: salesOn);
}

class _ActivityPickerBody extends StatefulWidget {
  const _ActivityPickerBody({
    required this.controller,
    required this.selectedId,
    required this.onPick,
  });

  final ActivityItemsController controller;
  final String selectedId;
  final ValueChanged<POSActivityItem> onPick;

  @override
  State<_ActivityPickerBody> createState() => _ActivityPickerBodyState();
}

class _ActivityPickerBodyState extends State<_ActivityPickerBody> {
  static const _debounce = Duration(milliseconds: 300);

  String _search = '';
  Timer? _timer;
  late final _items = PagedLoadable<POSActivityItem>(
    (cursor) => widget.controller.readPage(_search, cursor),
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
                onTap: () => widget.onPick(item),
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
    required this.onTap,
  });

  final POSActivityItem item;
  final bool selected;
  final VoidCallback onTap;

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
    final marks = [?status, if (item.saleCount > 0) l10n.visitBilled];
    return ListTile(
      key: Key('activity-${item.id}'),
      contentPadding: EdgeInsets.zero,
      selected: selected,
      trailing: selected ? const Icon(Icons.check) : null,
      title: Text(name),
      subtitle: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            [
              visitTimeText(item.time) ?? l10n.visitNoTime,
              item.typeName,
              item.staffName,
            ].where((part) => part.isNotEmpty).join(' · '),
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
