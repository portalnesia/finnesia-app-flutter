/*
 * Copyright (c) Portalnesia - All Rights Reserved
 * Unauthorized copying of this file, via any medium is strictly prohibited
 * Proprietary and confidential
 * Written by Putu Aditya <aditya@portalnesia.com>
 */

import 'dart:async';

import 'package:audioplayers/audioplayers.dart';
import 'package:audioplayers_platform_interface/audioplayers_platform_interface.dart';
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:pos/native/sound/active.dart' as active;
import 'package:pos/native/sound/sound_audioplayers.dart';
import 'package:pos/native/sound/sound_fake.dart';
import 'package:pos/native/sound/sound_port.dart';

/// The plugin's own seam: what a device would have been told, without a device.
class _FakePlatform extends AudioplayersPlatformInterface {
  final log = <String>[];
  final contexts = <AudioContext>[];
  var players = 0;
  Object? failCreate;
  Object? failSource;
  final _events = <String, StreamController<AudioEvent>>{};

  @override
  Future<void> create(String playerId) async {
    players++;
    final failure = failCreate;
    failCreate = null;
    if (failure != null) throw failure;
    _events[playerId] = StreamController<AudioEvent>.broadcast();
  }

  @override
  Stream<AudioEvent> getEventStream(String playerId) =>
      _events[playerId]!.stream;

  @override
  Future<void> setSourceUrl(
    String playerId,
    String url, {
    bool? isLocal,
    String? mimeType,
  }) async {
    log.add('source $url local=$isLocal');
    _prepare(playerId);
  }

  @override
  Future<void> setSourceBytes(
    String playerId,
    Uint8List bytes, {
    String? mimeType,
  }) async {
    log.add('bytes ${bytes.length} $mimeType');
    _prepare(playerId);
  }

  void _prepare(String playerId) {
    final failure = failSource;
    failSource = null;
    if (failure != null) throw failure;
    scheduleMicrotask(
      () => _events[playerId]!.add(
        const AudioEvent(eventType: AudioEventType.prepared, isPrepared: true),
      ),
    );
  }

  @override
  Future<void> setVolume(String playerId, double volume) async =>
      log.add('volume $volume');

  @override
  Future<void> setAudioContext(String playerId, AudioContext context) async =>
      contexts.add(context);

  @override
  Future<void> resume(String playerId) async => log.add('resume');

  @override
  Future<int?> getCurrentPosition(String playerId) async => 0;

  @override
  dynamic noSuchMethod(Invocation invocation) => Future<void>.value();
}

class _FakeGlobal implements GlobalAudioplayersPlatformInterface {
  @override
  Future<void> init() async {}

  @override
  Stream<GlobalAudioEvent> getGlobalEventStream() => const Stream.empty();

  @override
  dynamic noSuchMethod(Invocation invocation) => Future<void>.value();
}

/// Hands out the asset's own name instead of copying it to a temporary file.
class _NoCopyCache extends AudioCache {
  @override
  Future<String> loadPath(String fileName) async => '/tmp/$fileName';
}

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();
  late _FakePlatform platform;
  late AudioPlayersSound sound;

  setUp(() {
    platform = _FakePlatform();
    AudioplayersPlatformInterface.instance = platform;
    GlobalAudioplayersPlatformInterface.instance = _FakeGlobal();
    sound = AudioPlayersSound(
      cache: _NoCopyCache(),
      patience: const Duration(milliseconds: 50),
    );
  });

  group('AudioPlayersSound', () {
    test('plays the bundled file at the volume asked for', () async {
      await sound.play('assets/chimes/bell.wav', volume: 0.6);

      expect(platform.log, [
        'volume 0.6',
        'source /tmp/assets/chimes/bell.wav local=true',
        'resume',
      ]);
    });

    test(
      'lowers the music of the shop for a moment instead of stopping it',
      () async {
        await sound.play('assets/chimes/bell.wav', volume: 1);

        expect(
          platform.contexts.single.android.audioFocus,
          AndroidAudioFocus.gainTransientMayDuck,
        );
      },
    );

    test('uses one player for every sound', () async {
      await sound.play('assets/chimes/bell.wav', volume: 1);
      await sound.play('assets/chimes/soft.wav', volume: 1);

      expect(platform.players, 1);
    });

    test('a tone has a player of its own and leaves the music alone', () async {
      await sound.play('assets/chimes/bell.wav', volume: 1);
      platform.log.clear();

      await sound.playTone(Uint8List(4));
      await sound.playTone(Uint8List(6));

      expect(platform.players, 2);
      expect(platform.log.where((l) => l.startsWith('bytes')), [
        'bytes 4 audio/wav',
        'bytes 6 audio/wav',
      ]);
      // Focus would be taken from the booking bell, which then stops.
      expect(platform.contexts.last.android.audioFocus, AndroidAudioFocus.none);
    });

    test(
      'a tone that fails is a SoundException, and the next one plays',
      () async {
        platform.failSource = MissingPluginException();
        await expectLater(
          sound.playTone(Uint8List(4)),
          throwsA(isA<SoundException>()),
        );
        platform.log.clear();

        await sound.playTone(Uint8List(4));

        expect(platform.log, contains('resume'));
      },
    );

    for (final failure in <Object>[
      PlatformException(code: 'AndroidAudioError'),
      MissingPluginException(),
    ]) {
      test('${failure.runtimeType} becomes a SoundException, and the next '
          'sound still plays', () async {
        platform.failSource = failure;

        await expectLater(
          sound.play('assets/chimes/bell.wav', volume: 1),
          throwsA(isA<SoundException>()),
        );
        platform.log.clear();
        await sound.play('assets/chimes/bell.wav', volume: 1);
        expect(platform.log, contains('resume'));
      });
    }

    test('a player that could not be made is made again next time', () async {
      platform.failCreate = PlatformException(code: 'no audio device');

      await expectLater(
        sound.play('assets/chimes/bell.wav', volume: 1),
        throwsA(isA<SoundException>()),
      );
      await sound.play('assets/chimes/bell.wav', volume: 1);

      expect(platform.players, 2);
      expect(platform.log.last, 'resume');
    });
  });

  group('active SoundPort', () {
    test('is the real one until something replaces it', () {
      expect(active.sound, isA<AudioPlayersSound>());
    });

    test('can be replaced, and then hands out the replacement', () {
      final original = active.sound;
      addTearDown(() => active.setSound(original));
      final fake = FakeSound();

      active.setSound(fake);

      expect(active.sound, same(fake));
    });
  });
}
