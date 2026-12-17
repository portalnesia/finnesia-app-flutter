/*
 * Copyright (c) Portalnesia - All Rights Reserved
 * Unauthorized copying of this file, via any medium is strictly prohibited
 * Proprietary and confidential
 * Written by Putu Aditya <aditya@portalnesia.com>
 */

import 'package:flutter/material.dart';
import 'package:pn_pos/src/datetime.dart';
import 'package:pn_pos/src/format.dart';
import 'package:pn_types/src/pos_shift.dart';
import 'package:pn_ui/src/theme/app_theme.dart';
import 'package:pn_ui/src/theme/tokens.dart';
import 'package:pn_ui/src/widgets/state_view.dart';
import 'package:pos/app/app_scope.dart';
import 'package:pos/branding/user_avatar.dart';
import 'package:pos/l10n/app_localizations.dart';
import 'package:pos/screens/common/entry_row.dart';
import 'package:pos/screens/common/paged_list.dart';
import 'package:pos/screens/common/screen_header.dart';
import 'package:pos/screens/shift/shift_screen.dart';
import 'package:pos/shift/shift_history_controller.dart';
import 'package:pos/state/loadable.dart';

/// S16: the shifts of this outlet, newest first, and the way into any of them.
///
/// The web lists every outlet with five filters (`pos-shifts-page.tsx`). Here the outlet is the one
/// pairing locked, and the only filter is the one a cashier reaches for: which are still open, and
/// which are already closed. A row opens the shift screen for *that* shift, so a report can be
/// printed for one that is long closed, without a shift having to be closed first.
class ShiftHistoryScreen extends StatefulWidget {
  const ShiftHistoryScreen({super.key});

  @override
  State<ShiftHistoryScreen> createState() => _ShiftHistoryScreenState();
}

class _ShiftHistoryScreenState extends State<ShiftHistoryScreen> {
  ShiftHistoryController? _controller;
  ShiftCashierSearch? _cashierSearch;

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    if (_controller != null) return;
    final services = AppScope.of(context);
    _cashierSearch = ShiftCashierSearch(client: services.client);
    // Not awaited: the controller reports its own state, and a bug it rethrows stays loud.
    _controller = ShiftHistoryController(
      client: services.client,
      outletId: services.session.current?.outletId ?? '',
    )..load();
  }

  @override
  void dispose() {
    _controller?.dispose();
    _cashierSearch?.dispose();
    super.dispose();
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
              title: l10n.shiftHistoryTitle,
              trailing: const UserAvatar(),
            ),
            Padding(
              padding: const EdgeInsets.fromLTRB(16, 12, 16, 8),
              child: ListenableBuilder(
                listenable: controller,
                builder: (context, _) => SizedBox(
                  width: double.infinity,
                  child: SegmentedButton<ShiftHistoryFilter>(
                    showSelectedIcon: false,
                    style: const ButtonStyle(
                      minimumSize: WidgetStatePropertyAll(Size(0, PnTouch.min)),
                    ),
                    segments: [
                      ButtonSegment(
                        value: ShiftHistoryFilter.all,
                        label: Text(l10n.shiftHistoryAll),
                      ),
                      ButtonSegment(
                        value: ShiftHistoryFilter.open,
                        label: Text(l10n.shiftDetailOpen),
                      ),
                      ButtonSegment(
                        value: ShiftHistoryFilter.closed,
                        label: Text(l10n.shiftDetailClosed),
                      ),
                    ],
                    selected: {controller.filter},
                    onSelectionChanged: (next) =>
                        controller.setFilter(next.single),
                  ),
                ),
              ),
            ),
            ListenableBuilder(
              listenable: controller,
              builder: (context, _) => Padding(
                padding: const EdgeInsets.fromLTRB(16, 0, 16, 8),
                child: Row(
                  children: [
                    Expanded(
                      child: OutlinedButton.icon(
                        onPressed: () => _pickCashier(controller),
                        icon: const Icon(Icons.person_outline),
                        style: const ButtonStyle(
                          minimumSize: WidgetStatePropertyAll(
                            Size(0, PnTouch.min),
                          ),
                        ),
                        label: Align(
                          alignment: Alignment.centerLeft,
                          child: Text(
                            _cashierSearch?.picked?.name ??
                                l10n.shiftHistoryCashierAll,
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                          ),
                        ),
                      ),
                    ),
                    if (_cashierSearch?.picked != null) ...[
                      const SizedBox(width: 4),
                      IconButton(
                        tooltip: l10n.shiftHistoryCashierClear,
                        onPressed: () {
                          _cashierSearch!.select(null);
                          controller.setCashier('');
                        },
                        icon: const Icon(Icons.clear),
                        constraints: const BoxConstraints(
                          minWidth: PnTouch.min,
                          minHeight: PnTouch.min,
                        ),
                      ),
                    ],
                  ],
                ),
              ),
            ),
            Expanded(
              child: ListenableBuilder(
                listenable: controller.openShifts,
                builder: (context, _) => PagedListPane<POSShift>(
                  source: controller.shifts,
                  failedTitle: l10n.shiftHistoryLoadFailed,
                  emptyTitle: l10n.shiftHistoryEmpty,
                  moreFailedLabel: l10n.shiftDetailMoreFailed,
                  header: _openPanel(l10n, controller),
                  itemBuilder: (context, shift) => _row(context, l10n, shift),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget? _openPanel(L10n l10n, ShiftHistoryController controller) {
    final state = controller.openShifts.state;
    if (state case Ready(:final data) when data.isNotEmpty) {
      return _OpenShiftsPanel(shifts: data, l10n: l10n, onOpen: _openShift);
    }
    return null;
  }

  Future<void> _pickCashier(ShiftHistoryController controller) async {
    final search = _cashierSearch!;
    search.setQuery('');
    await showModalBottomSheet<void>(
      context: context,
      isScrollControlled: true,
      builder: (context) => _CashierSheet(
        search: search,
        onPick: (value) {
          search.select(value);
          controller.setCashier(value?.id ?? '');
          Navigator.of(context).pop();
        },
      ),
    );
  }

  void _openShift(POSShift shift) {
    Navigator.of(context)
        .push(
          MaterialPageRoute<void>(builder: (_) => ShiftScreen(shift: shift)),
        )
        .then((_) {
          // A closed shift cannot have changed in there: reading again would only throw the
          // list back to its first page.
          if (mounted && shift.status != ShiftStatus.closed) {
            _controller?.load();
          }
        });
  }

  Widget _row(BuildContext context, L10n l10n, POSShift shift) {
    final pn = context.pn;
    final theme = Theme.of(context).textTheme;
    final cashier = shift.cashier?.name;
    final opened = formatDateTime(shift.openedAt);
    return EntryRow(
      title: shift.number,
      lines: [
        Text(
          (cashier != null && cashier.isNotEmpty)
              ? '$cashier · $opened'
              : opened,
          style: theme.bodyMedium!.copyWith(color: pn.inkMuted),
        ),
        // In words: which of them is still open is the first thing this list is read for. Nothing
        // for a status this build cannot read: no claim is better than a wrong one.
        if (shift.status != null)
          Text(
            shift.status == ShiftStatus.open
                ? l10n.shiftDetailOpen
                : l10n.shiftDetailClosed,
            style: theme.bodyMedium,
          ),
      ],
      value: formatCurrency(shift.totalSales),
      onTap: () => _openShift(shift),
    );
  }
}

class _OpenShiftsPanel extends StatelessWidget {
  const _OpenShiftsPanel({
    required this.shifts,
    required this.l10n,
    required this.onOpen,
  });
  final List<POSShift> shifts;
  final L10n l10n;
  final ValueChanged<POSShift> onOpen;
  @override
  Widget build(BuildContext context) {
    final totalSales = shifts.fold<num>(
      0,
      (sum, shift) => sum + shift.totalSales,
    );
    final totalTransactions = shifts.fold<int>(
      0,
      (sum, shift) => sum + shift.totalTransactions,
    );
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Padding(
          padding: const EdgeInsets.only(top: 16, bottom: 4),
          child: Text(
            l10n.shiftHistoryOpenShiftsTitle,
            style: Theme.of(context).textTheme.titleMedium,
          ),
        ),
        Text(l10n.shiftHistoryOpenShiftsDesc),
        ...shifts.map((shift) {
          final cashierName = shift.cashier?.name;
          final cashier = cashierName == null || cashierName.isEmpty
              ? l10n.shiftUnknownCashier
              : cashierName;
          return Semantics(
            label: l10n.shiftHistoryOpenShiftRowLabel(shift.number, cashier),
            child: EntryRow(
              title: cashier,
              lines: [
                Text(
                  '${shift.number} · ${l10n.shiftHistoryOpenedAt(formatDateTime(shift.openedAt))}',
                ),
              ],
              value: formatCurrency(shift.totalSales),
              valueLines: [
                Text(l10n.shiftHistoryTransactions(shift.totalTransactions)),
              ],
              onTap: () => onOpen(shift),
            ),
          );
        }),
        if (shifts.length > 1)
          EntryRow(
            title: l10n.shiftHistoryOpenShiftsTotal(shifts.length),
            lines: const [],
            value: formatCurrency(totalSales),
            valueLines: [
              Text(l10n.shiftHistoryTransactions(totalTransactions)),
            ],
          ),
      ],
    );
  }
}

class _CashierSheet extends StatefulWidget {
  const _CashierSheet({required this.search, required this.onPick});
  final ShiftCashierSearch search;
  final ValueChanged<({String id, String name})?> onPick;

  @override
  State<_CashierSheet> createState() => _CashierSheetState();
}

class _CashierSheetState extends State<_CashierSheet> {
  String _query = '';

  @override
  Widget build(BuildContext context) {
    final l10n = L10n.of(context);
    final search = widget.search;
    return Padding(
      padding: EdgeInsets.only(bottom: MediaQuery.viewInsetsOf(context).bottom),
      child: FractionallySizedBox(
        heightFactor: .75,
        widthFactor: 1,
        child: SafeArea(
          top: false,
          child: Column(
            children: [
              Padding(
                padding: const EdgeInsets.all(16),
                child: TextField(
                  autofocus: true,
                  textInputAction: TextInputAction.search,
                  onChanged: (query) {
                    _query = query;
                    search.setQuery(query);
                  },
                  decoration: InputDecoration(
                    hintText: l10n.shiftHistorySearchCashier,
                  ),
                ),
              ),
              Expanded(
                child: ListenableBuilder(
                  listenable: search,
                  builder: (context, _) {
                    final state = search.state;
                    final rows = state is Ready<List<POSShiftCashier>>
                        ? state.data
                        : const <POSShiftCashier>[];
                    final status = switch (state) {
                      Loading() => StateView.loading(label: l10n.commonLoading),
                      Failed(:final error) => StateView(
                        title: failedReadText(error, l10n.commonLoadFailed),
                        actionLabel: l10n.commonRetry,
                        onAction: () => search.setQuery(_query),
                      ),
                      Ready() => null,
                    };
                    return ListView.builder(
                      itemCount: rows.length + 1 + (status == null ? 0 : 1),
                      itemBuilder: (context, i) {
                        if (i == 0) {
                          return ListTile(
                            minVerticalPadding: 12,
                            title: Text(l10n.shiftHistoryCashierAll),
                            onTap: () => widget.onPick(null),
                          );
                        }
                        if (status != null) return status;
                        final cashier = rows[i - 1];
                        return ListTile(
                          title: Text(cashier.name),
                          onTap: () => widget.onPick((
                            id: cashier.id,
                            name: cashier.name,
                          )),
                        );
                      },
                    );
                  },
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
