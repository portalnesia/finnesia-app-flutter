/*
 * Copyright (c) Portalnesia - All Rights Reserved
 * Unauthorized copying of this file, via any medium is strictly prohibited
 * Proprietary and confidential
 * Written by Putu Aditya <aditya@portalnesia.com>
 */

import 'dart:async';
import 'dart:typed_data';

import 'package:audioplayers/audioplayers.dart';
import 'package:pos/native/sound/sound_port.dart';

/// [SoundPort] over `audioplayers`: one verified publisher maintains its Android and its Windows
/// side, so the tablet and the desktop till sound alike without a second package.
class AudioPlayersSound implements SoundPort {
  AudioPlayersSound({
    AudioCache? cache,
    this._patience = const Duration(seconds: 3),
  }) : _givenCache = cache;

  final AudioCache? _givenCache;

  /// How long a sound may take to be ready. The plugin reports even a refused file only after
  /// this, and its own 30 seconds would leave a cashier testing the sound without an answer.
  final Duration _patience;

  // Lazy: a player opens a platform channel, and this object is created when `active.dart` loads.
  // One each, because a player drops what it plays when it is given something new.
  AudioPlayer? _player;
  AudioPlayer? _tonePlayer;

  /// The plugin plays files, so it copies an asset out of the app first. One fixed folder: its
  /// own default is a new folder at every launch, which a till opened daily would pile up.
  late final _cache =
      _givenCache ?? AudioCache(prefix: '', cacheId: 'finnesia_pos_sounds');

  /// The media volume, which the tablet's volume keys change, and a ringer on silent does not
  /// mute. The shop's own music is lowered while the sound plays, not stopped.
  static final _context = AudioContext(
    android: const AudioContextAndroid(
      contentType: AndroidContentType.sonification,
      usageType: AndroidUsageType.media,
      audioFocus: AndroidAudioFocus.gainTransientMayDuck,
    ),
  );

  /// For a tone: no focus is asked for, since that takes it from the sound of the other player,
  /// and the shop's music would dip at every scan.
  static final _toneContext = AudioContext(
    android: const AudioContextAndroid(
      contentType: AndroidContentType.sonification,
      usageType: AndroidUsageType.media,
      audioFocus: AndroidAudioFocus.none,
    ),
  );

  @override
  Future<void> play(String asset, {required double volume}) => _playOn(
    _player ??= AudioPlayer()..audioCache = _cache,
    AssetSource(asset),
    volume: volume,
    context: _context,
  );

  @override
  Future<void> playTone(Uint8List wav) => _playOn(
    _tonePlayer ??= AudioPlayer(),
    BytesSource(wav, mimeType: 'audio/wav'),
    volume: 1,
    context: _toneContext,
  );

  Future<void> _playOn(
    AudioPlayer player,
    Source source, {
    required double volume,
    required AudioContext context,
  }) async {
    AudioPlayer.preparationTimeout = _patience;
    try {
      await player.play(source, volume: volume, ctx: context);
    } on Object catch (failure) {
      // Everything: the plugin answers a device without audio with a platform error, a plain
      // exception or a timeout, and a sound is never worth an error reaching the till.
      if (identical(_player, player)) _player = null;
      if (identical(_tonePlayer, player)) _tonePlayer = null;
      unawaited(_discard(player));
      throw SoundException('the sound could not be played', cause: failure);
    }
  }

  /// Lets go of a player that failed. One that was never created cannot be disposed either, and
  /// there is nothing left to do about it.
  Future<void> _discard(AudioPlayer player) async {
    try {
      await player.dispose();
    } on Object {
      // Nobody asked for this step, and the next sound gets a player of its own.
    }
  }
}
