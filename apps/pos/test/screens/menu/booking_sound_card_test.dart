/*
 * Copyright (c) Portalnesia - All Rights Reserved
 * Unauthorized copying of this file, via any medium is strictly prohibited
 * Proprietary and confidential
 * Written by Putu Aditya <aditya@portalnesia.com>
 */

import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:pn_types/src/native/preferences_fake.dart';
import 'package:pn_types/src/session.dart';
import 'package:pn_ui/src/widgets/top_notice.dart';
import 'package:pos/app/app_scope.dart';
import 'package:pos/app/pos_app.dart';
import 'package:pos/booking/booking_chime.dart';
import 'package:pos/l10n/app_localizations.dart';
import 'package:pos/native/sound/sound_fake.dart';
import 'package:pos/native/sound/sound_port.dart';
import 'package:pos/screens/menu/booking_sound_card.dart';
import 'package:pos/screens/menu/menu_screen.dart';

import '../../support/app_harness.dart';
import '../../support/booking_inbox_fake.dart';
import '../../support/boot_rig.dart';
import '../../support/routed_http.dart';

final l10n = lookupL10n(const Locale('id'));

void main() {
  tearDown(dismissTopNotice);

  late FakePreferences port;
  late FakeSound sound;

  setUp(() {
    port = FakePreferences();
    sound = FakeSound();
  });

  Future<void> pumpCard(
    WidgetTester tester, {
    Size size = const Size(800, 1280),
    double textScale = 1,
  }) async {
    await tester.useSize(size);
    final chime = BookingChime(
      inbox: FakeBookingInbox(),
      sound: sound,
      settings: BookingChimeSettings(port),
      companyId: () => 'comp_1',
    );
    addTearDown(chime.dispose);
    await tester.pumpWidget(
      harness(
        textScale: textScale,
        Scaffold(
          body: SingleChildScrollView(
            padding: const EdgeInsets.all(32),
            child: BookingSoundCard(chime: chime),
          ),
        ),
      ),
    );
  }

  final tryIt = find.byKey(const Key('booking-sound-try'));

  testWidgets('the choices are kept and heard', (tester) async {
    await pumpCard(tester);

    await tester.tap(find.text(l10n.bookingSoundToneSoft));
    await tester.tap(find.text(l10n.bookingSoundVolumeLow));
    await tester.pumpAndSettle();
    await tester.tap(tryIt);
    await tester.pumpAndSettle();

    expect(port.values, {'booking_tone': 'soft', 'booking_volume': 'low'});
    expect(sound.played.single.asset, 'assets/chimes/soft.wav');
  });

  testWidgets('muting closes the other choices and is kept', (tester) async {
    await pumpCard(tester);

    await tester.tap(find.byKey(const Key('booking-sound-switch')));
    await tester.pumpAndSettle();
    await tester.tap(find.text(l10n.bookingSoundToneSoft), warnIfMissed: false);
    await tester.pumpAndSettle();

    expect(port.values, {'booking_sound': 'muted'});
    expect(tester.widget<OutlinedButton>(tryIt).onPressed, isNull);
  });

  testWidgets('a device that cannot play it says so', (tester) async {
    sound.failNext(SoundException('no audio device'));
    await pumpCard(tester);

    await tester.tap(tryIt);
    await tester.pump();

    expect(find.text(l10n.bookingSoundFailed), findsOneWidget);
    await tester.pump(const Duration(seconds: 5));
    await tester.pumpAndSettle();
  });

  for (final width in const [360.0, 800.0, 1280.0]) {
    testWidgets('fits at $width wide with large text', (tester) async {
      await pumpCard(tester, size: Size(width, 900), textScale: 1.6);

      expect(tester.takeException(), isNull);
    });
  }

  group('on the menu', () {
    Future<void> pumpMenu(WidgetTester tester, {required bool enabled}) async {
      final http = RoutedHttp()
        ..respond('/api/v1/outlets/out_1', ok({'id': 'out_1', 'name': 'Pusat'}))
        ..respond(activePath, ok(null))
        ..respond('/api/v1/notifications/unread-count', ok({'total': 0}))
        ..respond('/api/v1/pos/booking-inbox', ok({'enabled': enabled}));
      final rig = Rig(
        storedSession(
          paired.copyWith(
            user: const SessionUser(id: 'user_1', name: 'Budi'),
          ),
        ),
      );
      rig
        ..sound = sound
        ..chimeSettings = BookingChimeSettings(rig.preferences);
      await tester.useSize(const Size(800, 1280));
      await tester.pumpWidget(
        PosApp(
          boot: () => rig.bootWith(http: http),
          language: rig.language,
          theme: rig.theme,
          screens: (
            pairing: (_) => const Text('pairing'),
            login: (_) => const Text('login'),
            till: (_) => const MenuScreen(),
          ),
        ),
      );
      await tester.pumpAndSettle();
      final services = AppScope.of(tester.element(find.byType(MenuScreen)));
      await services.bookingInbox.refresh();
      await tester.pumpAndSettle();
    }

    testWidgets('is there where bookings come in', (tester) async {
      await pumpMenu(tester, enabled: true);

      expect(find.byType(BookingSoundCard), findsOneWidget);
    });

    testWidgets('is absent where the company takes none', (tester) async {
      await pumpMenu(tester, enabled: false);

      expect(find.byType(BookingSoundCard), findsNothing);
    });
  });
}
