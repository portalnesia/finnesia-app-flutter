/*
 * Copyright (c) Portalnesia - All Rights Reserved
 * Unauthorized copying of this file, via any medium is strictly prohibited
 * Proprietary and confidential
 * Written by Putu Aditya <aditya@portalnesia.com>
 */

import 'package:flutter/material.dart';
import 'package:pn_types/src/native/preferences_port.dart';
import 'package:pos/preferences/enum_preference.dart';

/// The interface languages. The [name] is what is stored and what the API receives as
/// `Accept-Language`, so a name is never changed once a build has written it.
enum AppLanguage {
  id,
  en;

  Locale get locale => Locale(name);
}

/// Indonesian unless the cashier picks another (owner decision D9).
EnumPreference<AppLanguage> languagePreference(PreferencesPort port) =>
    EnumPreference(
      port: port,
      key: 'language',
      values: AppLanguage.values,
      fallback: AppLanguage.id,
    );

/// The system's choice until the cashier makes their own (README §2.1).
EnumPreference<ThemeMode> themePreference(PreferencesPort port) =>
    EnumPreference(
      port: port,
      key: 'theme',
      values: ThemeMode.values,
      fallback: ThemeMode.system,
    );

/// How the catalogue is drawn: a grid of cards, or one row per product. The key has the web
/// till's name (`pos_product_view`), but each app keeps its own choice on the device.
enum ProductViewMode { grid, list }

/// The grid until the cashier picks the list.
EnumPreference<ProductViewMode> productViewPreference(PreferencesPort port) =>
    EnumPreference(
      port: port,
      key: 'pos_product_view',
      values: ProductViewMode.values,
      fallback: ProductViewMode.grid,
    );

/// Whether a new online booking makes a sound on this device.
enum BookingSound { audible, muted }

/// Audible until the cashier mutes it: a booking nobody hears is a customer nobody answers.
EnumPreference<BookingSound> bookingSoundPreference(PreferencesPort port) =>
    EnumPreference(
      port: port,
      key: 'booking_sound',
      values: BookingSound.values,
      fallback: BookingSound.audible,
    );

/// The sounds that ship with the app, each named after its file in `assets/chimes/`.
enum BookingTone {
  bell,
  marimba,
  soft;

  String get asset => 'assets/chimes/$name.wav';
}

EnumPreference<BookingTone> bookingTonePreference(PreferencesPort port) =>
    EnumPreference(
      port: port,
      key: 'booking_tone',
      values: BookingTone.values,
      fallback: BookingTone.bell,
    );

/// How loud the sound is, as a share of the device's own volume. The steps are far apart because
/// the ear hears half the amplitude as only a little quieter.
enum BookingVolume {
  low(0.25),
  medium(0.6),
  high(1);

  const BookingVolume(this.level);

  final double level;
}

/// Loud until the cashier turns it down: a shop is noisy.
EnumPreference<BookingVolume> bookingVolumePreference(PreferencesPort port) =>
    EnumPreference(
      port: port,
      key: 'booking_volume',
      values: BookingVolume.values,
      fallback: BookingVolume.high,
    );
