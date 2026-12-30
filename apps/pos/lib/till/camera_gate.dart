/*
 * Copyright (c) Portalnesia - All Rights Reserved
 * Unauthorized copying of this file, via any medium is strictly prohibited
 * Proprietary and confidential
 * Written by Putu Aditya <aditya@portalnesia.com>
 */

/// How long a code must be out of view before it counts as shown again.
const _gone = Duration(milliseconds: 1500);

// Part of a wide barcode can pass for a shorter valid one in a single frame.
const _framesNeeded = 2;

class _Sighting {
  int frames = 0;
  bool isRead = false;
  Duration? missingSince;
}

/// Decides which code of the camera frames counts as a read: each code once while it stays in view.
///
/// Ported from `CameraGate` in `finnesia-monorepo/packages/ui/src/lib/camera-gate.ts`. The tablet's
/// camera only reports the frames that hold a code, so silence is read as a view without one, and
/// the owner tells apart the silence of a camera that was paused ([resumed]).
class CameraGate {
  final _seen = <String, _Sighting>{};
  Duration? _lastFrame;

  /// Takes the codes of one frame, nearest the centre first, and returns the one to read, if any.
  String? see(List<String> codes, Duration at) {
    if (codes.isEmpty) return null;
    if (_lastFrame case final last? when at - last >= _gone) _seen.clear();
    _lastFrame = at;
    _seen.removeWhere((code, sighting) {
      if (codes.contains(code)) return false;
      return at - (sighting.missingSince ??= at) >= _gone;
    });
    for (final code in codes) {
      _seen.putIfAbsent(code, _Sighting.new).missingSince = null;
    }
    final nearest = _seen[codes.first]!;
    if (nearest.isRead || ++nearest.frames < _framesNeeded) return null;
    nearest.isRead = true;
    return codes.first;
  }

  /// The camera was off until [at]: no code left the view meanwhile.
  void resumed(Duration at) {
    if (_lastFrame != null) _lastFrame = at;
  }
}
