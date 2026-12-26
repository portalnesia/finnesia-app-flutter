/*
 * Copyright (c) Portalnesia - All Rights Reserved
 * Unauthorized copying of this file, via any medium is strictly prohibited
 * Proprietary and confidential
 * Written by Putu Aditya <aditya@portalnesia.com>
 */

import 'dart:async';

import 'package:flutter/foundation.dart';
import 'package:pn_types/src/booking.dart';
import 'package:pn_types/src/native/preferences_port.dart';
import 'package:pos/booking/booking_inbox_controller.dart';
import 'package:pos/native/sound/sound_port.dart';
import 'package:pos/preferences/app_preferences.dart';

/// What the cashier picked for the sound of a new booking, kept on this device.
class BookingChimeSettings {
  BookingChimeSettings(this.port);

  /// Also where [BookingChime] keeps the bookings it already announced.
  final PreferencesPort port;

  late final sound = bookingSoundPreference(port);
  late final tone = bookingTonePreference(port);
  late final volume = bookingVolumePreference(port);

  /// Moves when any of the choices does.
  late final Listenable changes = Listenable.merge([sound, tone, volume]);

  /// Reads the stored choices. Never throws: storage that cannot be read leaves the defaults.
  Future<void> load() =>
      Future.wait([sound.load(), tone.load(), volume.load()]);

  void dispose() {
    sound.dispose();
    tone.dispose();
    volume.dispose();
  }
}

/// Announces the bookings that just came in: one sound for the whole group, once per booking for
/// the life of this device, and never again for one nobody answered.
///
/// Notifies after each group, so the screen in front can say what [arrived].
class BookingChime extends ChangeNotifier {
  BookingChime({
    required this._inbox,
    required this._sound,
    required this.settings,
    required this._companyId,
  }) {
    _inbox.addListener(_onInbox);
    // The list may have been read before anybody listened.
    _onInbox();
  }

  final BookingInboxController _inbox;
  final SoundPort _sound;
  final BookingChimeSettings settings;
  final String Function() _companyId;

  /// More than the inbox ever lists, so a booking still in it is never forgotten.
  static const _remembered = 300;

  /// The ids announced on this device, oldest first, per company.
  final _announced = <String, Future<Set<String>>>{};

  List<BookingInboxRow> _arrived = const [];
  bool _disposed = false;

  /// The bookings of the last group announced.
  List<BookingInboxRow> get arrived => _arrived;

  void _onInbox() {
    final fresh = {..._inbox.fresh};
    if (fresh.isEmpty) return;
    final rows = [
      for (final row in _inbox.items)
        if (fresh.contains(row.id) && !row.overdue) row,
    ];
    _inbox.clearFresh();
    if (rows.isNotEmpty) unawaited(_announce(rows));
  }

  Future<void> _announce(List<BookingInboxRow> rows) async {
    final company = _companyId();
    final announced = await (_announced[company] ??= _read(company));
    if (_disposed) return;
    final arrived = [
      for (final row in rows)
        if (announced.add(row.id)) row,
    ];
    if (arrived.isEmpty) return;
    // Kept before the sound: an app closed while it plays must not ring again when it opens.
    await _keep(company, announced);
    if (_disposed) return;
    _arrived = arrived;
    notifyListeners();
    if (settings.sound.value == BookingSound.audible) await preview();
  }

  /// Plays the picked sound now. Answers whether the device could.
  Future<bool> preview() async {
    try {
      await _sound.play(
        settings.tone.value.asset,
        volume: settings.volume.value.level,
      );
      return true;
    } on SoundException {
      return false;
    }
  }

  static String _key(String company) => 'booking_announced.$company';

  Future<Set<String>> _read(String company) async {
    try {
      final kept = await settings.port.read(_key(company)) ?? '';
      return {...kept.split(',').where((id) => id.isNotEmpty)};
    } on PreferencesException {
      // Ringing once more is better than a booking nobody hears.
      return {};
    }
  }

  Future<void> _keep(String company, Set<String> announced) async {
    if (announced.length > _remembered) {
      announced.removeAll(
        announced.take(announced.length - _remembered).toList(),
      );
    }
    try {
      await settings.port.write(_key(company), announced.join(','));
    } on PreferencesException {
      // Still remembered until the app closes; after that it may ring once more.
    }
  }

  @override
  void dispose() {
    _disposed = true;
    _inbox.removeListener(_onInbox);
    super.dispose();
  }
}
