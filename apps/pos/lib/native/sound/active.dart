/*
 * Copyright (c) Portalnesia - All Rights Reserved
 * Unauthorized copying of this file, via any medium is strictly prohibited
 * Proprietary and confidential
 * Written by Putu Aditya <aditya@portalnesia.com>
 */

import 'package:pos/native/sound/sound_audioplayers.dart';
import 'package:pos/native/sound/sound_port.dart';

SoundPort get sound => _sound;
SoundPort _sound = AudioPlayersSound();

/// Replaces the implementation. Called by a test with a fake; not by the app
/// (`.claude/rules/native-ports.md` §2.4).
void setSound(SoundPort impl) => _sound = impl;
