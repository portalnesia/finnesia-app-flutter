/*
 * Copyright (c) Portalnesia - All Rights Reserved
 * Unauthorized copying of this file, via any medium is strictly prohibited
 * Proprietary and confidential
 * Written by Putu Aditya <aditya@portalnesia.com>
 */

import 'package:pn_ui/src/input/scan_pace.dart';

/// What a scanner sent after the code.
enum ScanEnding { enter, tab, none }

/// What a key was typed at.
enum ScanFocus {
  /// The till itself: no text field has the cursor.
  till,

  /// A text field of the till, which stays free for typing.
  field,

  /// Anything else: a dialog over the till, or a text field in one.
  elsewhere,
}

/// One code. [inField]: its characters went into the text field that had the cursor.
typedef ScanRead = ({String code, ScanEnding ending, bool inField});

/// Shorter is a key pressed by accident.
const _minLength = 3;

/// Reads a barcode scanner, which is a keyboard typing at whatever has focus.
///
/// Every method answers whether the key was taken. A key that was taken must reach nothing else,
/// so the Enter that ends a code presses no button. In a text field the characters are left to the
/// field, and only their pace tells a scan from a person.
///
/// Ported from `useScanKeys` in `finnesia-monorepo/packages/ui/src/hooks/use-scan-keys.ts`.
class ScanKeys {
  ScanKeys({required this.onRead, required this._now});

  final void Function(ScanRead read) onRead;

  /// Time since some fixed point.
  final Duration Function() _now;

  late final _till = ScanPace(() => _finish(ScanEnding.none));
  late final _field = ScanPace(() => _finishField(ScanEnding.none));
  Duration? _lastRead;

  /// One printable character, typed at [at] on the keyboard's clock.
  bool character(
    String char, {
    required Duration at,
    required ScanFocus focus,
    bool repeat = false,
  }) {
    switch (focus) {
      case ScanFocus.elsewhere:
        // The next ending belongs to someone typing there.
        _lastRead = null;
        return false;
      case ScanFocus.field:
        if (repeat) {
          _field.take();
        } else {
          _field.add(char, at);
        }
        return false;
      case ScanFocus.till:
        // The first space is a press on the focused button, and no code starts with a question
        // mark, which a keyboard uses to ask for help.
        if ((char == ' ' || char == '?') && _till.isEmpty) return false;
        if (!repeat) _till.add(char, at);
        return true;
    }
  }

  /// Enter or Tab.
  bool ending(
    ScanEnding ending, {
    required ScanFocus focus,
    bool repeat = false,
  }) {
    switch (focus) {
      case ScanFocus.elsewhere:
        return _isLate;
      case ScanFocus.field:
        if (_field.isScan) {
          _finishField(ending);
          return true;
        }
        _field.take();
        // A code typed by hand may be followed by a held Enter as well.
        if (ending == ScanEnding.enter) _lastRead = _now();
        return false;
      case ScanFocus.till:
        if (!_till.isEmpty) {
          _finish(ending);
          return true;
        }
        return _isLate || (repeat && ending == ScanEnding.enter);
    }
  }

  /// A key that types nothing, or a shortcut. Shift is not one: it belongs to the next character.
  void other({required ScanFocus focus}) {
    if (focus == ScanFocus.field) _field.take();
  }

  bool get _isLate {
    final last = _lastRead;
    return last != null && _now() - last < lateScanEnding;
  }

  void _finish(ScanEnding ending) {
    final code = _till.take();
    if (code.trim().length >= _minLength) _emit(code, ending, inField: false);
  }

  void _finishField(ScanEnding ending) {
    final isScan = _field.isScan;
    final code = _field.take();
    if (isScan) _emit(code, ending, inField: true);
  }

  void _emit(String code, ScanEnding ending, {required bool inField}) {
    _lastRead = _now();
    onRead((code: code, ending: ending, inField: inField));
  }

  void dispose() {
    _till.take();
    _field.take();
  }
}
