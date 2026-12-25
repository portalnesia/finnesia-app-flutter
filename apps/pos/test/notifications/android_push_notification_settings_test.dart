/*
 * Copyright (c) Portalnesia - All Rights Reserved
 * Unauthorized copying of this file, via any medium is strictly prohibited
 * Proprietary and confidential
 * Written by Putu Aditya <aditya@portalnesia.com>
 */

import 'dart:io';

import 'package:flutter_test/flutter_test.dart';
import 'package:pn_types/src/native/preferences_fake.dart';
import 'package:pn_types/src/native/preferences_port.dart';
import 'package:pos/native/push_messaging/android_firebase_push_messaging.dart';
import 'package:pos/preferences/app_preferences.dart';

/// A background isolate where the storage plugin was never registered.
class _NoPlugin implements PreferencesPort {
  @override
  Future<String?> read(String key) => throw StateError('no plugin');

  @override
  Future<void> write(String key, String value) => throw StateError('no plugin');
}

void main() {
  // The channel plays by name, so a missing or renamed file is silence on the tablet.
  const sound = 'android/app/src/main/res/raw/booking_bell.wav';

  test('uses the POS monochrome drawable for Android notification icon', () {
    expect(
      androidPushNotificationInitializationSettings.android?.defaultIcon,
      'ic_launcher_monochrome',
    );
  });

  test('a booking rings on its own channel', () {
    for (final type in [
      'booking.requested',
      'booking.confirmed',
      'booking.cancelled',
      'booking.till',
    ]) {
      final android = androidPushNotificationDetails(type).android!;

      expect(android.channelId, 'finnesia_pos_bookings', reason: type);
      expect(android.sound?.sound, 'booking_bell');
      expect(android.playSound, isTrue);
    }
  });

  group('the cashier muted the booking sound', () {
    test('a booking then arrives without a sound, anything else as before', () {
      final booking = androidPushNotificationDetails(
        'booking.till',
        sound: BookingSound.muted,
      ).android!;
      final other = androidPushNotificationDetails(
        'sale.created',
        sound: BookingSound.muted,
      ).android!;

      expect(booking.silent, isTrue);
      expect(booking.channelId, 'finnesia_pos_bookings');
      expect(other.silent, isFalse);
    });

    test(
      'the choice is read from the device, and rings when it cannot',
      () async {
        final port = FakePreferences();
        expect(await readBookingSound(port), BookingSound.audible);

        await bookingSoundPreference(port).select(BookingSound.muted);
        expect(await readBookingSound(port), BookingSound.muted);

        expect(await readBookingSound(_NoPlugin()), BookingSound.audible);
      },
    );
  });

  test(
    'everything else keeps the channel it had, with no sound of its own',
    () {
      for (final type in [null, '', 'sale.created', 'bookings', 'booking']) {
        final android = androidPushNotificationDetails(type).android!;

        expect(
          android.channelId,
          'finnesia_pos_notifications',
          reason: '$type',
        );
        expect(android.sound, isNull);
      }
    },
  );

  test('the sound of the channel is in the app, and a release keeps it', () {
    expect(File(sound).existsSync(), isTrue);
    // Nothing refers to the file but a name in Dart, which the resource shrinker cannot see.
    expect(
      File('android/app/src/main/res/raw/keep.xml').readAsStringSync(),
      contains('tools:keep="@raw/booking_bell"'),
    );
  });
}
