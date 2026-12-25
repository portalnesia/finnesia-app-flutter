/*
 * Copyright (c) Portalnesia - All Rights Reserved
 * Unauthorized copying of this file, via any medium is strictly prohibited
 * Proprietary and confidential
 * Written by Putu Aditya <aditya@portalnesia.com>
 */

import 'package:flutter_test/flutter_test.dart';
import 'package:pn_types/src/native/preferences_fake.dart';
import 'package:pn_types/src/native/preferences_port.dart';
import 'package:pos/booking/booking_chime.dart';
import 'package:pos/native/sound/sound_fake.dart';
import 'package:pos/native/sound/sound_port.dart';
import 'package:pos/preferences/app_preferences.dart';

import '../support/booking_inbox_fake.dart';

void main() {
  late FakePreferences port;
  late FakeSound sound;
  late FakeBookingInbox inbox;

  setUp(() {
    port = FakePreferences();
    sound = FakeSound();
    inbox = FakeBookingInbox();
  });

  /// The chime of an app just opened on this device.
  BookingChime open({String companyId = 'comp_1'}) {
    final chime = BookingChime(
      inbox: inbox,
      sound: sound,
      settings: BookingChimeSettings(port),
      companyId: () => companyId,
    );
    addTearDown(chime.dispose);
    return chime;
  }

  test('a new booking rings once, however often the list is read', () async {
    open();

    inbox.arrive([bookingRow('b1')]);
    await pumpEventQueue();
    inbox.changed();
    inbox.arrive([]);
    await pumpEventQueue();

    expect(sound.played, [(asset: 'assets/chimes/bell.wav', volume: 1.0)]);
    expect(inbox.fresh, isEmpty);
  });

  test('bookings that come in together ring once for all of them', () async {
    final chime = open();

    inbox.arrive([bookingRow('b1'), bookingRow('b2')]);
    await pumpEventQueue();

    expect(sound.played, hasLength(1));
    expect(chime.arrived.map((r) => r.id), ['b1', 'b2']);
  });

  test('the next booking rings again', () async {
    final chime = open();

    inbox.arrive([bookingRow('b1')]);
    await pumpEventQueue();
    inbox.arrive([bookingRow('b2')]);
    await pumpEventQueue();

    expect(sound.played, hasLength(2));
    expect(chime.arrived.map((r) => r.id), ['b2']);
  });

  test('one still waiting after a restart does not ring again', () async {
    open();
    inbox.arrive([bookingRow('b1')]);
    await pumpEventQueue();

    inbox = FakeBookingInbox();
    final reopened = open();
    inbox.arrive([bookingRow('b1')]);
    await pumpEventQueue();

    expect(sound.played, hasLength(1));
    expect(reopened.arrived, isEmpty);
  });

  test('the same booking told twice while the first is being kept rings '
      'once', () async {
    open();
    port.holdReads();

    inbox.arrive([bookingRow('b1')]);
    inbox.arrive([bookingRow('b1')]);
    port.releaseReads();
    await pumpEventQueue();

    expect(sound.played, hasLength(1));
  });

  test('an overdue booking does not ring', () async {
    final chime = open();

    inbox.arrive([bookingRow('b1', overdue: true)]);
    await pumpEventQueue();

    expect(sound.played, isEmpty);
    expect(chime.arrived, isEmpty);
  });

  test('a booking already there when the app opens rings', () async {
    inbox.arrive([bookingRow('b1')]);

    open();
    await pumpEventQueue();

    expect(sound.played, hasLength(1));
  });

  test('muted, it is still told, and does not ring once unmuted', () async {
    final chime = open();
    await chime.settings.sound.select(BookingSound.muted);
    var told = 0;
    chime.addListener(() => told++);

    inbox.arrive([bookingRow('b1')]);
    await pumpEventQueue();
    await chime.settings.sound.select(BookingSound.audible);
    inbox.arrive([bookingRow('b1')]);
    await pumpEventQueue();

    expect(told, 1);
    expect(sound.played, isEmpty);
  });

  test('rings with the tone and the volume the cashier picked', () async {
    final chime = open();
    await chime.settings.tone.select(BookingTone.marimba);
    await chime.settings.volume.select(BookingVolume.low);

    inbox.arrive([bookingRow('b1')]);
    await pumpEventQueue();

    expect(sound.played.single, (
      asset: 'assets/chimes/marimba.wav',
      volume: BookingVolume.low.level,
    ));
  });

  test('a sound that cannot play leaves the booking announced', () async {
    final chime = open();
    sound.failNext(SoundException('no audio device'));

    inbox.arrive([bookingRow('b1')]);
    await pumpEventQueue();
    expect(chime.arrived, hasLength(1));

    inbox.arrive([bookingRow('b2')]);
    await pumpEventQueue();
    expect(sound.played, hasLength(2));
  });

  test('storage that fails costs neither the sound nor a second one', () async {
    open();
    port
      ..failNextRead(PreferencesException('locked'))
      ..failNextWrite(PreferencesException('full'));

    inbox.arrive([bookingRow('b1')]);
    await pumpEventQueue();
    inbox.arrive([bookingRow('b1')]);
    await pumpEventQueue();

    expect(sound.played, hasLength(1));
  });

  test('keeps a bounded number of bookings, the latest ones', () async {
    open();

    inbox.arrive([for (var i = 0; i < 350; i++) bookingRow('b$i')]);
    await pumpEventQueue();

    final kept = port.values['booking_announced.comp_1']!.split(',');
    expect(kept, hasLength(300));
    expect(kept.last, 'b349');
  });

  test('another company on the same device starts with its own list', () async {
    open();
    inbox.arrive([bookingRow('b1')]);
    await pumpEventQueue();

    inbox = FakeBookingInbox();
    open(companyId: 'comp_2');
    inbox.arrive([bookingRow('c1')]);
    await pumpEventQueue();

    expect(port.values['booking_announced.comp_1'], 'b1');
    expect(port.values['booking_announced.comp_2'], 'c1');
  });

  test('nothing rings after it was closed', () async {
    final chime = BookingChime(
      inbox: inbox,
      sound: sound,
      settings: BookingChimeSettings(port),
      companyId: () => 'comp_1',
    );
    port.holdReads();
    inbox.arrive([bookingRow('b1')]);

    chime.dispose();
    port.releaseReads();
    inbox.arrive([bookingRow('b2')]);
    await pumpEventQueue();

    expect(sound.played, isEmpty);
  });

  group('preview', () {
    test('plays what is picked, and says it did', () async {
      final chime = open();
      await chime.settings.tone.select(BookingTone.soft);

      expect(await chime.preview(), isTrue);
      expect(sound.played.single.asset, 'assets/chimes/soft.wav');
    });

    test('says so when the device cannot play it', () async {
      sound.failNext(SoundException('no audio device'));

      expect(await open().preview(), isFalse);
    });
  });
}
