/*
 * Copyright (c) Portalnesia - All Rights Reserved
 * Unauthorized copying of this file, via any medium is strictly prohibited
 * Proprietary and confidential
 * Written by Putu Aditya <aditya@portalnesia.com>
 */

import 'dart:collection';

import 'package:pos/native/sound/sound_port.dart';

/// A [SoundPort] for tests: records every sound and can be told to fail
/// (`.claude/rules/native-ports.md` §4).
class FakeSound implements SoundPort {
  /// Every sound asked for, in order, including the ones that failed.
  final played = <({String asset, double volume})>[];

  final _failures = Queue<SoundException>();

  /// Makes the next [play] throw [failure].
  void failNext(SoundException failure) => _failures.add(failure);

  @override
  Future<void> play(String asset, {required double volume}) async {
    played.add((asset: asset, volume: volume));
    if (_failures.isNotEmpty) throw _failures.removeFirst();
  }
}
