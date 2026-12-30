/*
 * Copyright (c) Portalnesia - All Rights Reserved
 * Unauthorized copying of this file, via any medium is strictly prohibited
 * Proprietary and confidential
 * Written by Putu Aditya <aditya@portalnesia.com>
 */

import 'dart:async';
import 'dart:math' as math;
import 'dart:typed_data';

import 'package:pos/native/sound/sound_port.dart';

/// Samples per second of the tones.
const scanSoundRate = 44100;

const _seconds = 0.12;
const _loudest = 0.2;
const _quietest = 0.001;

/// One high tone, and two lower ones: told apart without looking at the screen. The same tones as
/// the web till (`finnesia-monorepo/packages/ui/src/lib/scan-sound.ts`).
final Uint8List acceptedScanTone = _wav(const [1760]);
final Uint8List refusedScanTone = _wav(const [330, 220]);

/// The tones of [pitches] after each other, each a square wave that fades out, as a WAV file.
Uint8List _wav(List<double> pitches) {
  final perTone = (scanSoundRate * _seconds).round();
  final bytes = perTone * pitches.length * 2;
  final file = ByteData(44 + bytes);
  void text(int at, String value) {
    for (var i = 0; i < value.length; i++) {
      file.setUint8(at + i, value.codeUnitAt(i));
    }
  }

  text(0, 'RIFF');
  file.setUint32(4, 36 + bytes, Endian.little);
  text(8, 'WAVEfmt ');
  file
    ..setUint32(16, 16, Endian.little)
    // Uncompressed, one channel.
    ..setUint16(20, 1, Endian.little)
    ..setUint16(22, 1, Endian.little)
    ..setUint32(24, scanSoundRate, Endian.little)
    ..setUint32(28, scanSoundRate * 2, Endian.little)
    ..setUint16(32, 2, Endian.little)
    ..setUint16(34, 16, Endian.little);
  text(36, 'data');
  file.setUint32(40, bytes, Endian.little);

  var at = 44;
  for (final pitch in pitches) {
    for (var i = 0; i < perTone; i++) {
      final gain = _loudest * math.pow(_quietest / _loudest, i / perTone);
      final up = (i * pitch / scanSoundRate) % 1 < 0.5;
      file.setInt16(at, ((up ? gain : -gain) * 32767).round(), Endian.little);
      at += 2;
    }
  }
  return file.buffer.asUint8List();
}

/// What the cashier hears of a scan.
class ScanSound {
  const ScanSound(this._port);

  final SoundPort _port;

  void accepted() => _play(acceptedScanTone);

  void refused() => _play(refusedScanTone);

  /// Not awaited: the next scan does not wait for a sound. A device without one still shows what
  /// became of the scan.
  void _play(Uint8List tone) => unawaited(
    _port
        .playTone(tone)
        .catchError((Object _) {}, test: (error) => error is SoundException),
  );
}
