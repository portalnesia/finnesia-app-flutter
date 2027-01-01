/*
 * Copyright (c) Portalnesia - All Rights Reserved
 * Unauthorized copying of this file, via any medium is strictly prohibited
 * Proprietary and confidential
 * Written by Putu Aditya <aditya@portalnesia.com>
 */

import 'dart:async';

/// The silence that ends a code of a scanner that sends no ending.
const scanIdle = Duration(milliseconds: 100);

/// Some scanners end a code twice (CR and LF), or a while after the last character.
const lateScanEnding = Duration(milliseconds: 300);

// Where a person types too, only a pace nobody types at is a scan.
const _minLength = 6;
const _maxGap = Duration(milliseconds: 50);

/// Collects the characters typed after each other, until a silence ends them.
class ScanPace {
  ScanPace(this._onIdle);

  final void Function() _onIdle;
  final _chars = StringBuffer();
  Duration _first = Duration.zero;
  Duration _last = Duration.zero;
  Timer? _timer;

  bool get isEmpty => _chars.isEmpty;

  /// When the last character was typed, on the keyboard's clock.
  Duration get last => _last;

  /// Whether the characters came at the pace of a scanner.
  bool get isScan =>
      _chars.length >= _minLength &&
      _last - _first <= _maxGap * (_chars.length - 1);

  void add(String char, Duration at) {
    if (_chars.isEmpty) _first = at;
    _chars.write(char);
    _last = at;
    _timer?.cancel();
    _timer = Timer(scanIdle, () {
      // A busy screen fires this timer late, with keys still waiting in line. They go first.
      _timer = Timer(Duration.zero, _onIdle);
    });
  }

  /// The characters so far; the next one starts anew.
  String take() {
    _timer?.cancel();
    final code = _chars.toString();
    _chars.clear();
    return code;
  }
}
