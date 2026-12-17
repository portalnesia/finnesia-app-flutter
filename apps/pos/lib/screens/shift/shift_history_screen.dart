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
import 'package:pn_ui/src/widgets/pn_badge.dart';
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
/// The web's filters (`pos-shifts-page.tsx`) but one: the outlet is the one pairing locked. A row
/// opens the shift screen for *that* shift, so a report can be printed for one that is long closed,
/// without a shift having to be closed first.
class ShiftHistoryScreen extends StatefulWidget {
  const ShiftHistoryScreen({super.key});

  @override
  State<ShiftHistoryScreen> createState() => _ShiftHistoryScreenState();
}

class _ShiftHistoryScreenState extends State<ShiftHistoryScreen> {
  ShiftHistoryController? _controller;
  ShiftCashierSearch? _cashierSearch;
  final _search = TextEditingController();

  /// From here on the status filter fits beside the search field.
  static const _wideFilters = 840.0;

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
    _search.dispose();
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
            LayoutBuilder(
              builder: (context, constraints) => ListenableBuilder(
                listenable: controller,
                builder: (context, _) => _filters(
                  l10n,
                  controller,
                  wide: constraints.maxWidth >= _wideFilters,
                ),
              ),
            ),
            Expanded(
              child: ListenableBuilder(
                listenable: Listenable.merge([
                  controller,
                  controller.openShifts,
                ]),
                builder: (context, _) => PagedListPane<POSShift>(
                  source: controller.shifts,
                  failedTitle: l10n.shiftHistoryLoadFailed,
                  emptyTitle: controller.narrowed
                      ? l10n.shiftHistoryNoMatch
                      : l10n.shiftHistoryEmpty,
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

  Widget _filters(
    L10n l10n,
    ShiftHistoryController controller, {
    required bool wide,
  }) {
    final status = SegmentedButton<ShiftHistoryFilter>(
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
      onSelectionChanged: (next) => controller.setFilter(next.single),
    );
    final dates = controller.dates;
    final cashier = _cashierSearch!.picked;
    return Padding(
      padding: const EdgeInsets.fromLTRB(16, 12, 16, 8),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        spacing: 8,
        children: [
          Row(
            children: [
              Expanded(child: _searchField(l10n, controller)),
              if (wide) ...[const SizedBox(width: 12), status],
              const SizedBox(width: 4),
              IconButton(
                tooltip: l10n.tillRefresh,
                onPressed: controller.load,
                icon: const Icon(Icons.refresh),
              ),
            ],
          ),
          if (!wide) status,
          // Scrolls sideways: with both filters set, a phone has no room for the two side by side.
          SingleChildScrollView(
            scrollDirection: Axis.horizontal,
            child: Row(
              spacing: 8,
              children: [
                _FilterButton(
                  icon: Icons.calendar_today_outlined,
                  label: dates == null
                      ? l10n.shiftHistoryDatesAll
                      : _datesText(dates),
                  clearLabel: l10n.shiftHistoryDatesClear,
                  onPressed: () => _pickDates(controller),
                  onClear: dates == null
                      ? null
                      : () => controller.setDates(null),
                ),
                _FilterButton(
                  icon: Icons.person_outline,
                  label: cashier?.name ?? l10n.shiftHistoryCashierAll,
                  clearLabel: l10n.shiftHistoryCashierClear,
                  onPressed: () => _pickCashier(controller),
                  onClear: cashier == null
                      ? null
                      : () {
                          _cashierSearch!.select(null);
                          controller.setCashier('');
                        },
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _searchField(L10n l10n, ShiftHistoryController controller) =>
      ValueListenableBuilder(
        valueListenable: _search,
        builder: (context, typed, _) => TextField(
          controller: _search,
          textInputAction: TextInputAction.search,
          onChanged: controller.setSearch,
          decoration: InputDecoration(
            hintText: l10n.shiftHistorySearch,
            prefixIcon: const Icon(Icons.search),
            suffixIcon: typed.text.isEmpty
                ? null
                : IconButton(
                    tooltip: l10n.shiftHistorySearchClear,
                    onPressed: () {
                      _search.clear();
                      controller.setSearch('');
                    },
                    icon: const Icon(Icons.clear),
                  ),
          ),
        ),
      );

  String _datesText(({String from, String to}) dates) {
    final words = MaterialLocalizations.of(context);
    final from = words.formatShortDate(DateTime.parse(dates.from));
    if (dates.from == dates.to) return from;
    return '$from – ${words.formatShortDate(DateTime.parse(dates.to))}';
  }

  Future<void> _pickDates(ShiftHistoryController controller) async {
    final dates = controller.dates;
    final today = DateTime.parse(localToday());
    final picked = await showDateRangePicker(
      context: context,
      firstDate: DateTime(2020),
      lastDate: today,
      // The calendar opens on this month, but only while it is the same day as the last one offered:
      // left to the device's clock it can be a day later, and the calendar then opens on [firstDate].
      currentDate: today,
      initialDateRange: dates == null
          ? null
          : DateTimeRange(
              start: DateTime.parse(dates.from),
              end: DateTime.parse(dates.to),
            ),
    );
    if (picked == null || !mounted) return;
    String day(DateTime at) => at.toIso8601String().substring(0, 10);
    await controller.setDates((from: day(picked.start), to: day(picked.end)));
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
      ],
      value: formatCurrency(shift.totalSales),
      valueLines: [
        // In words: which of them is still open is the first thing this list is read for. Nothing
        // for a status this build cannot read: no claim is better than a wrong one.
        if (shift.status != null)
          Padding(
            padding: const EdgeInsets.only(top: 4),
            child: PnBadge(
              text: shift.status == ShiftStatus.open
                  ? l10n.shiftDetailOpen
                  : l10n.shiftDetailClosed,
            ),
          ),
      ],
      onTap: () => _openShift(shift),
    );
  }
}

/// A filter picked somewhere else: what it is set to, and, while it is set, a way to take it away.
class _FilterButton extends StatelessWidget {
  const _FilterButton({
    required this.icon,
    required this.label,
    required this.clearLabel,
    required this.onPressed,
    this.onClear,
  });

  final String label;
  final String clearLabel;
  final VoidCallback onPressed;
  final IconData icon;

  /// Null while nothing is picked.
  final VoidCallback? onClear;

  @override
  Widget build(BuildContext context) => Row(
    mainAxisSize: MainAxisSize.min,
    children: [
      ConstrainedBox(
        constraints: const BoxConstraints(maxWidth: 280),
        child: OutlinedButton.icon(
          onPressed: onPressed,
          icon: Icon(icon),
          style: const ButtonStyle(
            minimumSize: WidgetStatePropertyAll(Size(0, PnTouch.min)),
          ),
          label: Text(label, maxLines: 1, overflow: TextOverflow.ellipsis),
        ),
      ),
      if (onClear != null)
        IconButton(
          tooltip: clearLabel,
          onPressed: onClear,
          icon: const Icon(Icons.clear),
        ),
    ],
  );
}

/// The shifts still open at the outlet, in a card: each is also a row of the history under it, and
/// without an edge of its own the two would read as one list that repeats itself.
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
    final theme = Theme.of(context).textTheme;
    final muted = theme.bodyMedium!.copyWith(color: context.pn.inkMuted);
    final combined = shifts.length > 1;
    final totalSales = shifts.fold<num>(
      0,
      (sum, shift) => sum + shift.totalSales,
    );
    final totalTransactions = shifts.fold<int>(
      0,
      (sum, shift) => sum + shift.totalTransactions,
    );
    return Card(
      margin: const EdgeInsets.only(top: 8, bottom: 16),
      child: Padding(
        padding: const EdgeInsets.fromLTRB(16, 16, 16, 4),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(l10n.shiftHistoryOpenShiftsTitle, style: theme.titleMedium),
            const SizedBox(height: 4),
            Text(l10n.shiftHistoryOpenShiftsDesc, style: muted),
            ...shifts.map((shift) {
              final cashierName = shift.cashier?.name;
              final cashier = cashierName == null || cashierName.isEmpty
                  ? l10n.shiftUnknownCashier
                  : cashierName;
              return Semantics(
                label: l10n.shiftHistoryOpenShiftRowLabel(
                  shift.number,
                  cashier,
                ),
                child: EntryRow(
                  title: cashier,
                  lines: [
                    Text(
                      '${shift.number} · ${l10n.shiftHistoryOpenedAt(formatDateTime(shift.openedAt))}',
                      style: muted,
                    ),
                  ],
                  value: formatCurrency(shift.totalSales),
                  valueLines: [
                    Text(
                      l10n.shiftHistoryTransactions(shift.totalTransactions),
                      style: muted,
                    ),
                  ],
                  divider: combined,
                  onTap: () => onOpen(shift),
                ),
              );
            }),
            if (combined)
              EntryRow(
                title: l10n.shiftHistoryOpenShiftsTotal(shifts.length),
                lines: const [],
                value: formatCurrency(totalSales),
                valueLines: [
                  Text(
                    l10n.shiftHistoryTransactions(totalTransactions),
                    style: muted,
                  ),
                ],
                divider: false,
              ),
          ],
        ),
      ),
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
