/*
 * Copyright (c) Portalnesia - All Rights Reserved
 * Unauthorized copying of this file, via any medium is strictly prohibited
 * Proprietary and confidential
 * Written by Putu Aditya <aditya@portalnesia.com>
 */

/// Plays a short sound that ships with the app.
///
/// A port because the real one is a platform plugin, which does not exist under `flutter test`.
/// Pure types: no plugin import may appear here (`.claude/rules/native-ports.md` §2.1).
abstract interface class SoundPort {
  /// Plays the bundled [asset] once, at [volume] from 0 to 1 of the device's own volume. A sound
  /// still playing gives way to the new one.
  ///
  /// Throws [SoundException] when nothing could be played: the device has no audio output, or
  /// the platform refused.
  Future<void> play(String asset, {required double volume});
}

/// The sound could not be played.
class SoundException implements Exception {
  SoundException(this.message, {this.cause});

  final String message;

  /// Whatever the platform threw, for a debugger. Never printed.
  final Object? cause;

  @override
  String toString() => 'SoundException: $message';
}
