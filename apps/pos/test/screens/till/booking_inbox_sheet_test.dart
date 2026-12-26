/*
 * Copyright (c) Portalnesia - All Rights Reserved
 * Unauthorized copying of this file, via any medium is strictly prohibited
 * Proprietary and confidential
 * Written by Putu Aditya <aditya@portalnesia.com>
 */

import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:pn_types/src/api/api_error.dart';
import 'package:pn_types/src/api/transport.dart';
import 'package:pn_types/src/booking.dart';
import 'package:pn_ui/src/widgets/top_notice.dart';
import 'package:pos/l10n/app_localizations.dart';
import 'package:pos/screens/till/booking_inbox_sheet.dart';

import '../../support/app_harness.dart';
import '../../support/booking_inbox_fake.dart';

final l10n = lookupL10n(const Locale('id'));

ApiError refusal(String message) => ApiError(message, status: 409);

void main() {
  tearDown(dismissTopNotice);

  Future<void> open(
    WidgetTester tester,
    FakeBookingInbox inbox, {
    Size size = const Size(1280, 800),
    double textScale = 1,
  }) async {
    await tester.useSize(size);
    await tester.pumpWidget(
      harness(
        textScale: textScale,
        Scaffold(
          body: Builder(
            builder: (context) => TextButton(
              onPressed: () => showBookingInboxSheet(context, inbox: inbox),
              child: const Text('open'),
            ),
          ),
        ),
      ),
    );
    await tester.tap(find.text('open'));
    await tester.pumpAndSettle();
  }

  final confirm = find.byKey(const Key('booking-confirm-b1'));
  final reject = find.byKey(const Key('booking-reject-b1'));
  final reason = find.byKey(const Key('booking-reject-reason'));
  final send = find.byKey(const Key('booking-reject-send'));

  /// Lets a notice go away, so its timer does not outlive the test.
  Future<void> letNoticeGo(WidgetTester tester) async {
    await tester.pump(const Duration(seconds: 5));
    await tester.pumpAndSettle();
  }

  testWidgets('says who, when and what', (tester) async {
    final inbox = FakeBookingInbox(
      items: [bookingRow('b1', note: 'Rambut panjang', staffName: 'Ayu')],
    );
    await open(tester, inbox);

    expect(find.text('Potong rambut'), findsOneWidget);
    expect(find.text('28/12/2026, 10.00 - 10.30'), findsOneWidget);
    expect(find.text('Sari · 081234567890'), findsOneWidget);
    expect(find.text(l10n.bookingNote('Rambut panjang')), findsOneWidget);
    expect(find.text(l10n.bookingStaffAssigned('Ayu')), findsOneWidget);
    expect(find.text(l10n.bookingWaitingSection(1)), findsOneWidget);
  });

  testWidgets('names the outlet, only of a booking that has one', (
    tester,
  ) async {
    await open(
      tester,
      FakeBookingInbox(
        items: [
          bookingRow('b1', outletName: 'Outlet Teuku Umar'),
          bookingRow('b2'),
        ],
      ),
    );

    expect(find.text(l10n.bookingOutlet('Outlet Teuku Umar')), findsOneWidget);
    expect(find.textContaining('Outlet'), findsOneWidget);
  });

  testWidgets('says so when there is nothing', (tester) async {
    await open(tester, FakeBookingInbox());

    expect(find.text(l10n.bookingEmpty), findsOneWidget);
  });

  testWidgets('a cashier without the right only looks', (tester) async {
    await open(
      tester,
      FakeBookingInbox(items: [bookingRow('b1', canAnswer: false)]),
    );

    expect(find.text('Potong rambut'), findsOneWidget);
    expect(confirm, findsNothing);
    expect(reject, findsNothing);
    expect(find.text(l10n.bookingViewOnly), findsOneWidget);
  });

  testWidgets('one taken automatically is listed apart, with nothing to '
      'answer', (tester) async {
    await open(
      tester,
      FakeBookingInbox(
        items: [
          bookingRow('b1', status: BookingStatus.planned, autoConfirmed: true),
        ],
      ),
    );

    expect(find.text(l10n.bookingConfirmedSection), findsOneWidget);
    expect(confirm, findsNothing);
    expect(find.text(l10n.bookingViewOnly), findsNothing);
  });

  testWidgets('an overdue one says its time has passed, and can still be '
      'answered', (tester) async {
    await open(
      tester,
      FakeBookingInbox(items: [bookingRow('b1', overdue: true)]),
    );

    expect(find.text(l10n.bookingOverdue), findsOneWidget);
    expect(confirm, findsOneWidget);
  });

  testWidgets('says how many more are waiting than the list holds', (
    tester,
  ) async {
    await open(
      tester,
      FakeBookingInbox(items: [bookingRow('b1')])..waitingCount = 104,
    );

    expect(find.text(l10n.bookingWaitingSection(104)), findsOneWidget);
    expect(find.text(l10n.bookingMoreWaiting(103)), findsOneWidget);
  });

  testWidgets('confirming sends it once and takes it off the list', (
    tester,
  ) async {
    final inbox = FakeBookingInbox(items: [bookingRow('b1')])
      ..gate = Completer<void>();
    await open(tester, inbox);

    await tester.tap(confirm);
    await tester.pump();
    await tester.tap(confirm, warnIfMissed: false);
    await tester.pump();
    expect(tester.widget<FilledButton>(confirm).onPressed, isNull);
    expect(tester.widget<OutlinedButton>(reject).onPressed, isNull);
    inbox.gate!.complete();
    await tester.pumpAndSettle();

    expect(inbox.confirmed, ['b1']);
    expect(find.text('Potong rambut'), findsNothing);
    expect(find.text(l10n.bookingConfirmed('Sari')), findsOneWidget);
    await letNoticeGo(tester);
  });

  testWidgets('a refused confirmation says why, and can be tried again', (
    tester,
  ) async {
    final inbox = FakeBookingInbox(items: [bookingRow('b1')])
      ..failNext = refusal('Jam ini sudah terisi.');
    await open(tester, inbox);

    await tester.tap(confirm);
    await tester.pumpAndSettle();

    expect(find.text('Jam ini sudah terisi.'), findsOneWidget);
    expect(tester.widget<FilledButton>(confirm).onPressed, isNotNull);
    await letNoticeGo(tester);
  });

  testWidgets('no answer from the server is not told as a refusal', (
    tester,
  ) async {
    final inbox = FakeBookingInbox(items: [bookingRow('b1')])
      ..failNext = TransportException('offline');
    await open(tester, inbox);

    await tester.tap(confirm);
    await tester.pumpAndSettle();

    expect(find.text(l10n.bookingAnswerNoReply), findsOneWidget);
    await letNoticeGo(tester);
  });

  testWidgets('rejecting needs a reason', (tester) async {
    final inbox = FakeBookingInbox(items: [bookingRow('b1')]);
    await open(tester, inbox);

    await tester.tap(reject);
    await tester.pumpAndSettle();
    await tester.enterText(reason, '   ');
    await tester.tap(send);
    await tester.pumpAndSettle();
    expect(find.text(l10n.bookingRejectReasonRequired), findsOneWidget);
    expect(inbox.rejected, isEmpty);

    await tester.enterText(reason, ' Petugas penuh ');
    await tester.tap(send);
    await tester.pumpAndSettle();

    expect(inbox.rejected.single, (id: 'b1', reason: 'Petugas penuh'));
    expect(reason, findsNothing);
    expect(find.text(l10n.bookingRejected('Sari')), findsOneWidget);
    await letNoticeGo(tester);
  });

  testWidgets('a rejection that did not go through keeps the reason', (
    tester,
  ) async {
    final inbox = FakeBookingInbox(items: [bookingRow('b1')])
      ..failNext = refusal('Booking ini sudah dijawab.');
    await open(tester, inbox);

    await tester.tap(reject);
    await tester.pumpAndSettle();
    await tester.enterText(reason, 'Petugas penuh');
    await tester.tap(send);
    await tester.pumpAndSettle();

    expect(find.text('Booking ini sudah dijawab.'), findsOneWidget);
    expect(find.text('Petugas penuh'), findsOneWidget);
    expect(tester.widget<FilledButton>(send).onPressed, isNotNull);
  });

  testWidgets('pulling the list down reads it again', (tester) async {
    final inbox = FakeBookingInbox(items: [bookingRow('b1')]);
    await open(tester, inbox);

    await tester.fling(find.text('Potong rambut'), const Offset(0, 400), 1000);
    await tester.pumpAndSettle();

    expect(inbox.refreshes, 1);
  });

  testWidgets('follows the list while it is open', (tester) async {
    final inbox = FakeBookingInbox();
    await open(tester, inbox);

    inbox.arrive([bookingRow('b1')]);
    await tester.pumpAndSettle();

    expect(confirm, findsOneWidget);
  });

  for (final size in const [Size(360, 740), Size(800, 1280), Size(1280, 800)]) {
    testWidgets('fits at ${size.width} wide with large text', (tester) async {
      final inbox = FakeBookingInbox(
        items: [
          bookingRow(
            'b1',
            type: 'Perawatan rambut lengkap dengan pewarnaan',
            name: 'Ni Luh Putu Ayu Kartika Dewi Lestari',
            note: 'Datang bersama dua anak, mohon disiapkan kursi tambahan',
            staffName: 'Komang Sudarma',
            overdue: true,
          ),
        ],
      );
      await open(tester, inbox, size: size, textScale: 1.6);

      expect(tester.takeException(), isNull);
      expect(tester.getSize(confirm).height, greaterThanOrEqualTo(48));
      expect(tester.getSize(reject).height, tester.getSize(confirm).height);

      await tester.ensureVisible(reject);
      await tester.pumpAndSettle();
      await tester.tap(reject);
      await tester.pumpAndSettle();
      // The keyboard of a phone takes the lower part of the screen.
      tester.view.viewInsets = const FakeViewPadding(bottom: 280);
      await tester.pumpAndSettle();
      expect(tester.takeException(), isNull);
      expect(send.hitTestable(), findsOneWidget);
    });
  }
}
