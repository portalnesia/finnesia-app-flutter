/*
 * Copyright (c) Portalnesia - All Rights Reserved
 * Unauthorized copying of this file, via any medium is strictly prohibited
 * Proprietary and confidential
 * Written by Putu Aditya <aditya@portalnesia.com>
 */

import 'package:flutter/material.dart';
import 'package:pn_ui/src/theme/app_theme.dart';
import 'package:pn_ui/src/theme/tokens.dart';
import 'package:pn_ui/src/widgets/top_notice.dart';
import 'package:pos/booking/booking_chime.dart';
import 'package:pos/l10n/app_localizations.dart';
import 'package:pos/preferences/app_preferences.dart';
import 'package:pos/preferences/enum_preference.dart';

/// The sound of a new online booking on this device: on or off, which one, how loud, and a button
/// to hear it.
///
/// Muted, the choices stay readable but closed: they change nothing anybody would hear.
class BookingSoundCard extends StatelessWidget {
  const BookingSoundCard({super.key, required this.chime});

  final BookingChime chime;

  Future<void> _try(BuildContext context) async {
    final played = await chime.preview();
    if (played || !context.mounted) return;
    showTopNotice(context, message: L10n.of(context).bookingSoundFailed);
  }

  @override
  Widget build(BuildContext context) {
    final l10n = L10n.of(context);
    final settings = chime.settings;
    return ListenableBuilder(
      listenable: settings.changes,
      builder: (context, _) {
        final audible = settings.sound.value == BookingSound.audible;
        return Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Material(
              color: Colors.transparent,
              child: SwitchListTile.adaptive(
                key: const Key('booking-sound-switch'),
                contentPadding: EdgeInsets.zero,
                title: Text(
                  l10n.bookingSoundTitle,
                  style: Theme.of(context).textTheme.titleSmall,
                ),
                subtitle: Text(l10n.bookingSoundHelp),
                value: audible,
                onChanged: (on) => settings.sound.select(
                  on ? BookingSound.audible : BookingSound.muted,
                ),
              ),
            ),
            const SizedBox(height: 8),
            _Choice(
              label: l10n.bookingSoundTone,
              preference: settings.tone,
              enabled: audible,
              names: {
                BookingTone.bell: l10n.bookingSoundToneBell,
                BookingTone.marimba: l10n.bookingSoundToneMarimba,
                BookingTone.soft: l10n.bookingSoundToneSoft,
              },
            ),
            const SizedBox(height: 12),
            _Choice(
              label: l10n.bookingSoundVolume,
              preference: settings.volume,
              enabled: audible,
              names: {
                BookingVolume.low: l10n.bookingSoundVolumeLow,
                BookingVolume.medium: l10n.bookingSoundVolumeMedium,
                BookingVolume.high: l10n.bookingSoundVolumeHigh,
              },
            ),
            const SizedBox(height: 12),
            SizedBox(
              height: PnTouch.min,
              child: OutlinedButton(
                key: const Key('booking-sound-try'),
                onPressed: audible ? () => _try(context) : null,
                child: Text(l10n.bookingSoundTry),
              ),
            ),
          ],
        );
      },
    );
  }
}

/// A label beside a few named choices; the choices take a line of their own when the row is narrow.
class _Choice<T extends Enum> extends StatelessWidget {
  const _Choice({
    required this.label,
    required this.preference,
    required this.enabled,
    required this.names,
  });

  final String label;
  final EnumPreference<T> preference;
  final bool enabled;
  final Map<T, String> names;

  @override
  Widget build(BuildContext context) => Wrap(
    alignment: WrapAlignment.spaceBetween,
    crossAxisAlignment: WrapCrossAlignment.center,
    spacing: 12,
    runSpacing: 8,
    children: [
      Text(
        label,
        style: Theme.of(context).textTheme.bodyMedium!
            .copyWith(color: enabled ? null : context.pn.inkMuted),
      ),
      SegmentedButton<T>(
        showSelectedIcon: false,
        segments: [
          for (final MapEntry(key: value, value: name) in names.entries)
            ButtonSegment(value: value, label: Text(name)),
        ],
        selected: {preference.value},
        onSelectionChanged: enabled
            ? (picked) => preference.select(picked.single)
            : null,
      ),
    ],
  );
}
