/*
 * Copyright (c) Portalnesia - All Rights Reserved
 * Unauthorized copying of this file, via any medium is strictly prohibited
 * Proprietary and confidential
 * Written by Putu Aditya <aditya@portalnesia.com>
 */

import 'dart:convert';

import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:pn_pos/src/datetime.dart';
import 'package:pn_pos/src/format.dart';
import 'package:pn_types/src/native/printer_fake.dart';
import 'package:pn_types/src/native/printer_port.dart';
import 'package:pn_types/src/pos_shift.dart';
import 'package:pn_ui/src/theme/tokens.dart';
import 'package:pn_ui/src/widgets/pn_badge.dart';
import 'package:pos/app/pos_app.dart';
import 'package:pos/branding/user_avatar.dart';
import 'package:pos/printer/printer_service.dart';
import 'package:pos/screens/common/entry_row.dart';
import 'package:pos/screens/common/paged_list.dart';
import 'package:pos/screens/shift/shift_history_screen.dart';
import 'package:pos/screens/shift/shift_screen.dart';
import 'package:pos/shift/shift_history_controller.dart';

import '../../support/boot_rig.dart';
import '../../support/real_text.dart';
import '../../support/routed_http.dart';
import 'shift_screen_test.dart'
    show
        movementBody,
        movementsPath,
        page,
        saleBody,
        salesPath,
        settingsPathRoute,
        signedIn,
        summaryBody,
        summaryPath,
        useSize;

// S16: the shifts of this outlet, newest first, and the way into any of them: the drawer that is
// open, and the ones already closed, whoever closed them. Behaviour from `pos-shifts-page.tsx`; the
// shape is this app's own (one list, a status filter, one outlet: the one pairing locked).
//
// Opening a row is the shift screen, so what that screen does with the shift (the figures, the
// report) is `shift_screen_test` and `print_shift_report_test`; what is here is that the right
// shift gets there.

const shiftsPath = '/api/v1/pos/shifts';
const kitchen = PrinterDevice(address: 'AA:BB', name: 'Dapur');

Map<String, Object?> row(
  String id, {
  String status = 'CLOSED',
  String cashierId = 'user_1',
  String cashierName = 'Budi',
  num total = 250000,
}) => {
  'id': id,
  'number': 'SH-$id',
  'cashier_id': cashierId,
  'outlet_id': 'out_1',
  'opened_at': '2026-09-20T01:00:00Z',
  'opening_cash': 100000,
  'total_sales': total,
  'total_transactions': 4,
  'status': status,
  'cashier': {'id': cashierId, 'name': cashierName},
};

Future<({Rig rig, RoutedHttp http})> pumpHistory(
  WidgetTester tester,
  RoutedHttp http, {
  Size size = const Size(1280, 800),
  double textScale = 1,
  bool paired = true,
}) async {
  useSize(tester, size, textScale);
  final rig = Rig({
    ...storedSession(signedIn),
    if (paired)
      printerKey: jsonEncode({
        'address': kitchen.address,
        'name': kitchen.name,
      }),
  });
  rig.printer = FakePrinter([kitchen]);
  await tester.pumpWidget(
    PosApp(
      boot: () => rig.bootWith(http: http),
      language: rig.language,
      theme: rig.theme,
      screens: (
        pairing: (_) => const Text('pairing'),
        login: (_) => const Text('login'),
        till: (_) => const ShiftHistoryScreen(),
      ),
    ),
  );
  await tester.pumpAndSettle();
  return (rig: rig, http: http);
}

/// What opening a shift from the list reads: its figures, its movements and its sales.
void shiftBehind(RoutedHttp http, {String status = 'CLOSED'}) {
  http.respond(
    '/api/v1/outlets/out_1',
    ok({'id': 'out_1', 'name': 'Outlet', 'shift_mode': 'SHARED_DRAWER'}),
  );
  http.respond(
    summaryPath,
    ok(
      summaryBody(
        status: status,
        counted: 275000,
        variance: 0,
        cashierId: 'someone_else',
        cashierName: 'Sari',
      ),
    ),
  );
  http.respond(
    movementsPath,
    ok([movementBody('m1', 'CASH_OUT', 5000, 'Beli galon')]),
  );
  http.respond(salesPath, page([saleBody('a')]));
  http.respond(
    settingsPathRoute,
    ok({'require_shift': true, 'show_product_sales_summary': false}),
  );
}

Finder get filterClosed => find.descendant(
  of: find.byType(SegmentedButton<ShiftHistoryFilter>),
  matching: find.text('Ditutup'),
);
Finder get filterAll => find.text('Semua');

void main() {
  group('the list', () {
    testWidgets(
      'shows each shift with its cashier, its state and what it sold',
      (tester) async {
        final http = RoutedHttp()
          ..respond(
            shiftsPath,
            page([
              row('b', status: 'OPEN', cashierName: 'Budi', total: 99000),
              row('a', cashierName: 'Sari', total: 250000),
            ]),
          )
          ..respond(shiftsPath, page([]));

        await pumpHistory(tester, http);

        expect(find.text('Riwayat Shift'), findsOneWidget);
        expect(find.text('SH-b'), findsOneWidget);
        expect(find.text('SH-a'), findsOneWidget);
        expect(find.textContaining('Sari'), findsOneWidget);
        expect(find.text(formatCurrency(250000)), findsOneWidget);
        expect(find.text(formatCurrency(99000)), findsOneWidget);
        // In words, not only in place: which of them is still open.
        expect(find.text('Terbuka'), findsWidgets);
      },
    );

    // On every screen opened after login, not only the ones whose header was free.
    testWidgets('the user avatar is in the header', (tester) async {
      final http = RoutedHttp()
        ..respond(shiftsPath, page([row('a')]))
        ..respond(shiftsPath, page([]));

      await pumpHistory(tester, http);

      expect(find.byType(UserAvatar), findsOneWidget);
    });

    testWidgets('asks for the shifts of the paired outlet, a page at a time', (
      tester,
    ) async {
      final http = RoutedHttp()
        ..respond(shiftsPath, page([row('a')]))
        ..respond(shiftsPath, page([]));

      await pumpHistory(tester, http);

      final asked = http.calls
          .where((c) => c.path.contains('page_size=25'))
          .single;
      expect(asked.path, contains('outlet_id=out_1'));
      expect(asked.path, contains('page_size=25'));
      expect(asked.path, isNot(contains('status=')));
    });

    testWidgets('asks for the next page when the end comes near', (
      tester,
    ) async {
      final http = RoutedHttp()
        ..respond(
          shiftsPath,
          page([for (var i = 0; i < 25; i++) row('s$i')], next: 'cur_2'),
        )
        ..respond(shiftsPath, page([]))
        ..respond(shiftsPath, page([row('last')]));

      await pumpHistory(tester, http, size: const Size(1280, 600));
      await tester.drag(find.byType(ListView), const Offset(0, -6000));
      await tester.pumpAndSettle();

      final asked = http.calls.where((c) => c.path.contains('page_size=25'));
      expect(asked, hasLength(2));
      expect(asked.last.path, contains('next_cursor=cur_2'));
    });

    testWidgets('says so when there are none', (tester) async {
      final http = RoutedHttp()
        ..respond(shiftsPath, page([]))
        ..respond(shiftsPath, page([]));

      await pumpHistory(tester, http);

      expect(find.text('Belum ada shift.'), findsOneWidget);
    });

    testWidgets('a failed read says so, and can be tried again', (
      tester,
    ) async {
      final http = RoutedHttp()
        ..respond(shiftsPath, refused(500, 'Gagal'))
        ..respond(shiftsPath, page([]))
        ..respond(shiftsPath, page([row('a')]));

      await pumpHistory(tester, http);
      expect(find.text('Gagal'), findsOneWidget);

      await tester.tap(find.text('Coba lagi'));
      await tester.pumpAndSettle();

      expect(find.text('SH-a'), findsOneWidget);
    });

    // Same rule as the shift gate and the Menu: a server that refused explains itself, and its
    // sentence is the one the cashier gets. A 402 SUBSCRIPTION_EXPIRED lands here too — every POS
    // route is refused once the subscription ends — and "check the connection, then try again"
    // sends a cashier to check a router for something only the owner can fix.
    testWidgets('shows the reason the server gave, not a connection hint', (
      tester,
    ) async {
      const reason =
          'Masa berlaku langganan untuk perusahaan ini telah berakhir. '
          'Silakan perbarui langganan Anda';
      final http = RoutedHttp()
        ..respond(shiftsPath, refused(402, reason))
        ..respond(shiftsPath, page([]));

      await pumpHistory(tester, http);

      expect(find.text(reason), findsOneWidget);
      expect(find.textContaining('Periksa koneksi'), findsNothing);
    });

    // A connection that dropped has nobody to speak for it, so the list's own wording is the only
    // advice that fits — and it is the sentence this screen already owned.
    testWidgets('falls back to its own wording when nobody answered', (
      tester,
    ) async {
      final http = RoutedHttp()
        ..fail(shiftsPath)
        ..respond(shiftsPath, page([]));

      await pumpHistory(tester, http);

      expect(
        find.textContaining('Riwayat shift belum bisa dimuat'),
        findsOneWidget,
      );
    });
  });

  group('narrowing it', () {
    testWidgets('a status is asked of the server, and the list is replaced', (
      tester,
    ) async {
      final http = RoutedHttp()
        ..respond(shiftsPath, page([row('b', status: 'OPEN'), row('a')]))
        ..respond(shiftsPath, page([]))
        ..respond(shiftsPath, page([row('a')]));

      await pumpHistory(tester, http);
      await tester.tap(filterClosed);
      await tester.pumpAndSettle();

      expect(http.calls.last.path, contains('status=CLOSED'));
      expect(find.text('SH-b'), findsNothing);
      expect(find.text('SH-a'), findsOneWidget);
    });

    testWidgets('back to all asks for every status again', (tester) async {
      final http = RoutedHttp()
        ..respond(shiftsPath, page([row('a')]))
        ..respond(shiftsPath, page([]))
        ..respond(shiftsPath, page([row('a')]))
        ..respond(shiftsPath, page([row('b'), row('a')]));

      await pumpHistory(tester, http);
      await tester.tap(filterClosed);
      await tester.pumpAndSettle();
      await tester.tap(filterAll);
      await tester.pumpAndSettle();

      expect(http.calls.last.path, isNot(contains('status=')));
      expect(find.text('SH-b'), findsOneWidget);
    });
  });

  group('opening a shift', () {
    // A closed shift cannot have changed, so coming back keeps the list where it was.
    for (final (status, reads) in [('CLOSED', 2), ('OPEN', 4)]) {
      testWidgets(
        'coming back from a $status shift reads $reads lists in all',
        (tester) async {
          final http = RoutedHttp();
          for (var i = 0; i < 4; i++) {
            http.respond(
              shiftsPath,
              page(i.isEven ? [row('s1', status: status)] : []),
            );
          }
          shiftBehind(http, status: status);
          http.respond('/api/v1/team/my-permissions', ok(<String>[]));
          await pumpHistory(tester, http);

          await tester.tap(find.text('SH-s1'));
          await tester.pumpAndSettle();
          Navigator.of(tester.element(find.byType(ShiftScreen))).pop();
          await tester.pumpAndSettle();

          final lists = http.calls
              .where((c) => c.path.split('?').first == shiftsPath)
              .length;
          expect(lists, reads);
          expect(find.text('SH-s1'), findsOneWidget);
        },
      );
    }

    testWidgets('shows that shift, without asking which drawer is open', (
      tester,
    ) async {
      final http = RoutedHttp()
        ..respond(shiftsPath, page([row('s1')]))
        ..respond(shiftsPath, page([]));
      shiftBehind(http);
      await pumpHistory(tester, http);

      await tester.tap(find.text('SH-s1'));
      await tester.pumpAndSettle();

      expect(http.count('/api/v1/pos/shifts/active'), 0);
      expect(http.count(summaryPath), greaterThan(0));
      // Its figures are on screen: the counted cash of a shift closed and counted.
      expect(find.text(formatCurrency(275000)), findsWidgets);
    });

    testWidgets('a closed shift of another cashier can be read and printed, '
        'and nothing else is offered', (tester) async {
      final backend = RoutedHttp()
        ..respond(shiftsPath, page([row('s1', cashierId: 'someone_else')]))
        ..respond(shiftsPath, page([]));
      shiftBehind(backend);
      final (:rig, :http) = await pumpHistory(tester, backend);

      await tester.tap(find.text('SH-s1'));
      await tester.pumpAndSettle();
      expect(find.text('Tutup shift'), findsNothing);
      expect(find.text('Catat kas masuk atau keluar'), findsNothing);
      await tester.tap(find.widgetWithText(OutlinedButton, 'Cetak Laporan'));
      await tester.pumpAndSettle();

      expect(
        String.fromCharCodes(rig.printer.written.single),
        contains('SH-0001'),
      );
      expect(find.text('Laporan terkirim ke printer'), findsOneWidget);
    });
  });

  group('open shifts panel', () {
    testWidgets('refreshes the panel after returning from shift detail', (
      tester,
    ) async {
      final http = RoutedHttp()
        ..respond(shiftsPath, page([]))
        ..respond(
          shiftsPath,
          page([row('s1', status: 'OPEN', cashierName: 'Ayu')]),
        )
        ..respond(
          shiftsPath,
          page([row('s1', status: 'CLOSED', cashierName: 'Ayu')]),
        )
        ..respond(shiftsPath, page([]));
      shiftBehind(http);
      await pumpHistory(tester, http);

      await tester.tap(find.text('Ayu'));
      await tester.pumpAndSettle();
      expect(
        http.calls.where((call) => call.path == summaryPath),
        hasLength(1),
      );

      tester.state<NavigatorState>(find.byType(Navigator)).pop();
      await tester.pumpAndSettle();

      expect(find.text('Shift terbuka di outlet ini'), findsNothing);
      expect(find.text('SH-s1'), findsOneWidget);
    });

    testWidgets('does not show when the outlet has no open shift', (
      tester,
    ) async {
      final http = RoutedHttp()
        ..respond(shiftsPath, page([row('closed')]))
        ..respond(shiftsPath, page([]));

      await pumpHistory(tester, http);

      expect(find.text('Shift terbuka di outlet ini'), findsNothing);
      expect(find.text('SH-closed'), findsOneWidget);
    });

    // An open shift is in both: run together, the two lists read as one that repeats itself.
    testWidgets('sits in a card of its own, apart from the history', (
      tester,
    ) async {
      final open = [
        row('a', status: 'OPEN', cashierName: 'Ayu'),
        row('b', status: 'OPEN', cashierName: 'Budi'),
      ];
      final http = RoutedHttp()
        ..respond(shiftsPath, page([...open, row('c')]))
        ..respond(shiftsPath, page(open));

      await pumpHistory(tester, http);

      final card = find.byType(Card);
      expect(card, findsOneWidget);
      Finder inCard(String text) =>
          find.descendant(of: card, matching: find.text(text));
      expect(inCard('Shift terbuka di outlet ini'), findsOneWidget);
      expect(inCard('Ayu'), findsOneWidget);
      expect(inCard('Gabungan 2 shift'), findsOneWidget);
      expect(inCard('SH-a'), findsNothing);
      expect(
        tester.getTopLeft(find.widgetWithText(EntryRow, 'SH-a')).dy,
        // The card's own edge, without the margin it keeps around itself.
        greaterThanOrEqualTo(
          tester
                  .getBottomLeft(
                    find
                        .descendant(of: card, matching: find.byType(Material))
                        .first,
                  )
                  .dy +
              12,
        ),
      );
    });

    testWidgets('shows one open shift without a combined row', (tester) async {
      final http = RoutedHttp()
        ..respond(shiftsPath, page([]))
        ..respond(
          shiftsPath,
          page([row('open', status: 'OPEN', cashierName: 'Ayu', total: 19000)]),
        );

      await pumpHistory(tester, http);

      expect(find.text('Shift terbuka di outlet ini'), findsOneWidget);
      expect(find.text('Ayu'), findsOneWidget);
      expect(find.textContaining('SH-open · Buka'), findsOneWidget);
      expect(find.text(formatCurrency(19000)), findsOneWidget);
      expect(find.text('4 transaksi'), findsOneWidget);
      expect(find.textContaining('Gabungan'), findsNothing);
    });

    for (final width in [360.0, 1280.0]) {
      for (final textScale in [1.0, 1.3]) {
        testWidgets(
          'combines two shifts at $width dp and $textScale text scale',
          (tester) async {
            final http = RoutedHttp()
              ..respond(shiftsPath, page([]))
              ..respond(
                shiftsPath,
                page([
                  row(
                    'a',
                    status: 'OPEN',
                    total: 19000,
                    cashierName: 'Putu Aditya Pratama Wijaya',
                  ),
                  row('b', status: 'OPEN', total: 21000, cashierName: 'Ayu'),
                ]),
              );

            await pumpHistory(
              tester,
              http,
              size: Size(width, 800),
              textScale: textScale,
            );
            await tester.ensureVisible(find.text('Gabungan 2 shift'));

            expect(tester.takeException(), isNull);
            expect(find.text('Gabungan 2 shift'), findsOneWidget);
            expect(find.text(formatCurrency(40000)), findsOneWidget);
            expect(find.text('8 transaksi'), findsOneWidget);
            expect(find.text('Putu Aditya Pratama Wijaya'), findsOneWidget);
          },
        );
      }
    }
  });

  testWidgets('searches, selects, and clears the cashier filter', (
    tester,
  ) async {
    const cashiersPath = '/api/v1/pos/shifts/cashiers';
    final http = RoutedHttp()
      ..respond(shiftsPath, page([]))
      ..respond(shiftsPath, page([]))
      ..respond(shiftsPath, page([row('selected-filter')]))
      ..respond(shiftsPath, page([]))
      ..respond(cashiersPath, ok([]))
      ..respond(
        cashiersPath,
        ok([
          {'id': 'usr_ayu', 'name': 'Ayu'},
        ]),
      );

    await pumpHistory(tester, http, size: const Size(360, 800), textScale: 1.3);
    // The filters scroll sideways on a phone.
    await tester.ensureVisible(
      find.widgetWithText(OutlinedButton, 'Semua kasir'),
    );
    await tester.pumpAndSettle();
    await tester.tap(find.widgetWithText(OutlinedButton, 'Semua kasir'));
    await tester.pumpAndSettle();
    await tester.pump(const Duration(milliseconds: 300));
    await tester.enterText(
      find.descendant(
        of: find.byType(BottomSheet),
        matching: find.byType(TextField),
      ),
      'ayu',
    );
    await tester.pump(const Duration(milliseconds: 300));
    await tester.pumpAndSettle();

    final search = Uri.parse(http.calls.last.path);
    expect(search.path, cashiersPath);
    expect(search.queryParameters, {'q': 'ayu', 'page_size': '50'});
    await tester.tap(find.text('Ayu'));
    await tester.pumpAndSettle();
    expect(find.widgetWithText(OutlinedButton, 'Ayu'), findsOneWidget);
    expect(
      Uri.parse(http.calls.last.path).queryParameters['cashier_id'],
      'usr_ayu',
    );

    await tester.ensureVisible(find.byTooltip('Hapus filter kasir'));
    await tester.pumpAndSettle();
    await tester.tap(find.byTooltip('Hapus filter kasir'));
    await tester.pumpAndSettle();
    expect(find.widgetWithText(OutlinedButton, 'Semua kasir'), findsOneWidget);
    expect(
      Uri.parse(http.calls.last.path).queryParameters,
      isNot(contains('cashier_id')),
    );
  });

  testWidgets('keeps all cashiers available when the search fails', (
    tester,
  ) async {
    final http = RoutedHttp()
      ..respond(shiftsPath, page([]))
      ..respond(shiftsPath, page([]))
      ..fail('/api/v1/pos/shifts/cashiers');

    await pumpHistory(tester, http);
    await tester.tap(find.widgetWithText(OutlinedButton, 'Semua kasir'));
    await tester.pumpAndSettle();
    await tester.pump(const Duration(milliseconds: 300));
    await tester.pumpAndSettle();

    expect(find.widgetWithText(ListTile, 'Semua kasir'), findsOneWidget);
    expect(find.text('Coba lagi'), findsOneWidget);
  });

  group('searching and dates', () {
    Map<String, String> lastAsked(RoutedHttp http) =>
        Uri.parse(http.calls.last.path).queryParameters;

    testWidgets('searches the server, and one tap takes the search away', (
      tester,
    ) async {
      final http = RoutedHttp()
        ..respond(shiftsPath, page([row('b'), row('a')]))
        ..respond(shiftsPath, page([]))
        ..respond(shiftsPath, page([row('a')]))
        ..respond(shiftsPath, page([row('b'), row('a')]));

      await pumpHistory(tester, http);
      expect(find.byTooltip('Hapus pencarian'), findsNothing);
      await tester.enterText(find.byType(TextField), 'sh-a');
      await tester.pump(const Duration(milliseconds: 300));
      await tester.pumpAndSettle();

      expect(lastAsked(http)['q'], 'sh-a');
      expect(find.text('SH-b'), findsNothing);

      await tester.tap(find.byTooltip('Hapus pencarian'));
      await tester.pump(const Duration(milliseconds: 300));
      await tester.pumpAndSettle();

      expect(lastAsked(http), isNot(contains('q')));
      expect(find.text('SH-b'), findsOneWidget);
      expect(
        tester.widget<TextField>(find.byType(TextField)).controller!.text,
        isEmpty,
      );
    });

    testWidgets('picks a range of days, shows it, and takes it away again', (
      tester,
    ) async {
      final http = RoutedHttp();
      for (var i = 0; i < 4; i++) {
        http.respond(shiftsPath, page([]));
      }

      await pumpHistory(tester, http);
      await tester.tap(find.widgetWithText(OutlinedButton, 'Semua tanggal'));
      await tester.pumpAndSettle();
      final picker = tester.widget<DateRangePickerDialog>(
        find.byType(DateRangePickerDialog),
      );
      // No shift was opened tomorrow.
      final today = DateTime.parse(localToday());
      expect(picker.lastDate, today);
      // It opens on this month, not on the first one it offers.
      expect(picker.currentDate, today);
      expect(find.textContaining('2020'), findsNothing);
      Navigator.of(tester.element(find.byType(DateRangePickerDialog))).pop(
        DateTimeRange(start: DateTime(2026, 9, 3), end: DateTime(2026, 9, 20)),
      );
      await tester.pumpAndSettle();

      expect(lastAsked(http)['date_from'], '2026-09-03');
      expect(lastAsked(http)['date_to'], '2026-09-20');
      expect(find.textContaining('3 Sep'), findsOneWidget);
      expect(find.textContaining('20 Sep'), findsOneWidget);
      expect(find.text('Semua tanggal'), findsNothing);

      await tester.tap(find.byTooltip('Hapus filter tanggal'));
      await tester.pumpAndSettle();
      expect(lastAsked(http), isNot(contains('date_from')));
      expect(find.text('Semua tanggal'), findsOneWidget);
    });

    testWidgets('a single day is written once', (tester) async {
      final http = RoutedHttp();
      for (var i = 0; i < 3; i++) {
        http.respond(shiftsPath, page([]));
      }
      await pumpHistory(tester, http);
      await tester.tap(find.widgetWithText(OutlinedButton, 'Semua tanggal'));
      await tester.pumpAndSettle();
      final day = DateTime(2026, 9, 3);
      Navigator.of(tester.element(find.byType(DateRangePickerDialog)))
          .pop(DateTimeRange(start: day, end: day));
      await tester.pumpAndSettle();

      expect(find.textContaining('3 Sep'), findsOneWidget);
      expect(find.textContaining('–'), findsNothing);
    });

    testWidgets('closing the calendar without picking asks nothing', (
      tester,
    ) async {
      final http = RoutedHttp()
        ..respond(shiftsPath, page([]))
        ..respond(shiftsPath, page([]));
      await pumpHistory(tester, http);
      final before = http.calls.length;
      await tester.tap(find.widgetWithText(OutlinedButton, 'Semua tanggal'));
      await tester.pumpAndSettle();
      Navigator.of(tester.element(find.byType(DateRangePickerDialog))).pop();
      await tester.pumpAndSettle();

      expect(http.calls, hasLength(before));
      expect(find.text('Semua tanggal'), findsOneWidget);
    });

    testWidgets('an empty answer says whether a filter is the reason', (
      tester,
    ) async {
      final http = RoutedHttp();
      for (var i = 0; i < 3; i++) {
        http.respond(shiftsPath, page([]));
      }
      await pumpHistory(tester, http);
      expect(find.text('Belum ada shift.'), findsOneWidget);

      await tester.tap(filterClosed);
      await tester.pumpAndSettle();
      expect(find.text('Belum ada shift.'), findsNothing);
      expect(
        find.text('Tidak ada shift yang cocok dengan pencarian atau filter.'),
        findsOneWidget,
      );
    });

    testWidgets('reads the list and the open shifts again on demand', (
      tester,
    ) async {
      final http = RoutedHttp()
        ..respond(shiftsPath, page([row('a')]))
        ..respond(shiftsPath, page([]))
        ..respond(shiftsPath, page([row('b', status: 'OPEN'), row('a')]))
        ..respond(shiftsPath, page([row('b', status: 'OPEN')]));
      await pumpHistory(tester, http);
      await tester.tap(find.byTooltip('Perbarui data'));
      await tester.pumpAndSettle();

      expect(find.text('SH-b'), findsOneWidget);
      expect(find.text('Shift terbuka di outlet ini'), findsOneWidget);
    });

    testWidgets('the status of a shift is a badge', (tester) async {
      final http = RoutedHttp()
        ..respond(shiftsPath, page([row('b', status: 'OPEN'), row('a')]))
        ..respond(shiftsPath, page([]));
      await pumpHistory(tester, http);

      expect(find.widgetWithText(PnBadge, 'Terbuka'), findsOneWidget);
      expect(find.widgetWithText(PnBadge, 'Ditutup'), findsOneWidget);
    });
  });

  group('the layout', () {
    for (final (size, scale) in [
      (const Size(360, 760), 1.0),
      (const Size(360, 640), 1.3),
      (const Size(600, 960), 1.3),
      (const Size(1280, 800), 1.3),
    ]) {
      testWidgets('keeps every filter in reach at $size and $scale', (
        tester,
      ) async {
        await loadRealFonts(tester);
        final http = RoutedHttp()
          ..respond(shiftsPath, page([row('b', status: 'OPEN'), row('a')]))
          ..respond(shiftsPath, page([]));
        await pumpHistory(tester, http, size: size, textScale: scale);

        expect(tester.takeException(), isNull);
        // The list keeps at least half of the screen.
        expect(
          tester.getTopLeft(find.byType(PagedListPane<POSShift>)).dy,
          lessThan(size.height / 2),
        );
        for (final control in [
          find.byType(TextField),
          find.byType(SegmentedButton<ShiftHistoryFilter>),
          find.widgetWithText(OutlinedButton, 'Semua tanggal'),
          find.widgetWithText(OutlinedButton, 'Semua kasir'),
          find.byTooltip('Perbarui data'),
        ]) {
          await tester.ensureVisible(control);
          await tester.pumpAndSettle();
          expect(control.hitTestable(), findsOneWidget);
          expect(
            tester.getSize(control).height,
            greaterThanOrEqualTo(PnTouch.min),
          );
        }
      });
    }

    testWidgets('fits a small tablet in portrait, with text at 1.3x', (
      tester,
    ) async {
      final http = RoutedHttp()
        ..respond(
          shiftsPath,
          page([
            row(
              'b',
              status: 'OPEN',
              cashierName: 'Nama kasir yang sangat panjang sekali',
            ),
            row('a'),
          ]),
        )
        ..respond(shiftsPath, page([]));

      await pumpHistory(
        tester,
        http,
        size: const Size(600, 960),
        textScale: 1.3,
      );

      expect(tester.takeException(), isNull);
      expect(
        tester.getSize(find.widgetWithText(InkWell, 'SH-b').first).height,
        greaterThanOrEqualTo(PnTouch.primary),
      );
    });
  });
}
