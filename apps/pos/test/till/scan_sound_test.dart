/*
 * Copyright (c) Portalnesia - All Rights Reserved
 * Unauthorized copying of this file, via any medium is strictly prohibited
 * Proprietary and confidential
 * Written by Putu Aditya <aditya@portalnesia.com>
 */

import 'dart:convert';
import 'dart:typed_data';

import 'package:flutter_test/flutter_test.dart';
import 'package:pos/native/sound/sound_fake.dart';
import 'package:pos/native/sound/sound_port.dart';
import 'package:pos/till/scan_sound.dart';

/// The samples of a WAV file, between -1 and 1.
List<double> samplesOf(Uint8List wav) {
  final data = ByteData.sublistView(wav);
  return [
    for (var at = 44; at < wav.length; at += 2)
      data.getInt16(at, Endian.little) / 32767,
  ];
}

/// How often the wave rises through zero in a second.
double pitchOf(List<double> samples) {
  var rises = 0;
  for (var i = 1; i < samples.length; i++) {
    if (samples[i - 1] < 0 && samples[i] >= 0) rises++;
  }
  return rises * scanSoundRate / samples.length;
}

void main() {
  test('is a WAV file that says how long it is', () {
    for (final wav in [acceptedScanTone, refusedScanTone]) {
      final data = ByteData.sublistView(wav);
      expect(ascii.decode(wav.sublist(0, 4)), 'RIFF');
      expect(ascii.decode(wav.sublist(8, 16)), 'WAVEfmt ');
      expect(data.getUint32(4, Endian.little), wav.length - 8);
      expect(data.getUint32(24, Endian.little), scanSoundRate);
      expect(data.getUint32(40, Endian.little), wav.length - 44);
    }
  });

  test('an accepted scan is one high tone, a refused one two low ones', () {
    final accepted = samplesOf(acceptedScanTone);
    final refused = samplesOf(refusedScanTone);
    final half = refused.length ~/ 2;

    expect(accepted.length / scanSoundRate, closeTo(0.12, 0.001));
    expect(refused.length / scanSoundRate, closeTo(0.24, 0.001));
    expect(pitchOf(accepted), closeTo(1760, 20));
    expect(pitchOf(refused.sublist(0, half)), closeTo(330, 20));
    expect(pitchOf(refused.sublist(half)), closeTo(220, 20));
  });

  // Cut off at full strength, a tone ends in a click.
  test('a tone starts at a fifth of full strength and fades out', () {
    final samples = samplesOf(acceptedScanTone);

    expect(samples.first.abs(), closeTo(0.2, 0.01));
    expect(samples.last.abs(), lessThan(0.002));
  });

  test('plays through the port, and a device without sound is no error', () {
    final port = FakeSound()..failNext(SoundException('no speaker'));
    ScanSound(port)
      ..accepted()
      ..refused();

    expect(port.tones, [acceptedScanTone, refusedScanTone]);
    expect(port.played, isEmpty);
  });
}
