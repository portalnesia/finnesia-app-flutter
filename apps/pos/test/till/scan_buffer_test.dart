/*
 * Copyright (c) Portalnesia - All Rights Reserved
 * Unauthorized copying of this file, via any medium is strictly prohibited
 * Proprietary and confidential
 * Written by Putu Aditya <aditya@portalnesia.com>
 */

import 'package:fake_async/fake_async.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:pos/till/scan_buffer.dart';

const fast = Duration(milliseconds: 8);
const slow = Duration(milliseconds: 250);

/// A keyboard on a clock a test moves.
class Keys {
  Keys(this.async) {
    keys = ScanKeys(onRead: reads.add, now: () => async.elapsed);
  }

  final FakeAsync async;
  late final ScanKeys keys;
  final reads = <ScanRead>[];

  List<String> get codes => [for (final read in reads) read.code];

  bool char(
    String char, {
    ScanFocus focus = ScanFocus.till,
    bool repeat = false,
  }) => keys.character(char, at: async.elapsed, focus: focus, repeat: repeat);

  /// Types [text], [gap] after each character. Answers whether every key was taken.
  bool type(
    String text, {
    Duration gap = fast,
    ScanFocus focus = ScanFocus.till,
  }) {
    var taken = true;
    for (final c in text.split('')) {
      taken = char(c, focus: focus) && taken;
      async.elapse(gap);
    }
    return taken;
  }

  bool end({ScanFocus focus = ScanFocus.till, bool repeat = false}) =>
      keys.ending(ScanEnding.enter, focus: focus, repeat: repeat);
}

void withKeys(void Function(Keys keys, FakeAsync async) body) =>
    fakeAsync((async) => body(Keys(async), async));

void main() {
  group('outside a text field', () {
    test('a code ends with Enter, and none of its keys reach a button', () {
      withKeys((keys, _) {
        expect(keys.type('8991234567890'), isTrue);
        expect(keys.end(), isTrue);

        expect(keys.reads, [
          (code: '8991234567890', ending: ScanEnding.enter, inField: false),
        ]);
      });
    });

    test('or with Tab', () {
      withKeys((keys, _) {
        keys.type('899123');
        expect(keys.keys.ending(ScanEnding.tab, focus: ScanFocus.till), isTrue);

        expect(keys.reads.single.ending, ScanEnding.tab);
      });
    });

    test('or with 100 ms of silence, for a scanner that sends no ending', () {
      withKeys((keys, async) {
        keys.type('899123', gap: Duration.zero);
        async.elapse(const Duration(milliseconds: 99));
        expect(keys.reads, isEmpty);
        async.elapse(const Duration(milliseconds: 1));

        expect(keys.reads, [
          (code: '899123', ending: ScanEnding.none, inField: false),
        ]);
      });
    });

    test('two scans right after each other are two codes', () {
      withKeys((keys, _) {
        keys
          ..type('111111')
          ..end()
          ..type('222222')
          ..end();

        expect(keys.codes, ['111111', '222222']);
      });
    });

    test('a code of three characters counts, a shorter one does not', () {
      withKeys((keys, _) {
        keys
          ..type('12')
          ..end()
          ..type('A-1')
          ..end();

        expect(keys.codes, ['A-1']);
      });
    });

    test('someone typing slowly scans nothing', () {
      withKeys((keys, _) {
        keys
          ..type('899123', gap: slow)
          ..end();

        expect(keys.reads, isEmpty);
      });
    });

    test('Enter with nothing typed is left to the focused button', () {
      withKeys((keys, _) => expect(keys.end(), isFalse));
    });

    test('a first space or question mark is not the start of a code', () {
      withKeys((keys, _) {
        expect(keys.char(' '), isFalse);
        expect(keys.char('?'), isFalse);
        keys
          ..type('AB 12')
          ..end();

        expect(keys.codes, ['AB 12']);
      });
    });

    test('a held key adds nothing', () {
      withKeys((keys, _) {
        keys.type('899');
        expect(keys.char('9', repeat: true), isTrue);
        keys.end();

        expect(keys.codes, ['899']);
      });
    });
  });

  group('an ending that comes late', () {
    test('within 300 ms presses nothing', () {
      withKeys((keys, async) {
        keys
          ..type('899123')
          ..end();
        async.elapse(const Duration(milliseconds: 299));
        expect(keys.end(), isTrue);

        expect(keys.codes, ['899123']);
      });
    });

    test('after that it is somebody pressing Enter', () {
      withKeys((keys, async) {
        keys
          ..type('899123')
          ..end();
        async.elapse(const Duration(milliseconds: 300));

        expect(keys.end(), isFalse);
      });
    });

    // The code may have opened a dialog by then, whose button has focus.
    test('presses nothing in a dialog either', () {
      withKeys((keys, _) {
        keys
          ..type('899123')
          ..end();

        expect(keys.end(focus: ScanFocus.elsewhere), isTrue);
      });
    });

    test('but there a typed character makes the next Enter a real one', () {
      withKeys((keys, _) {
        keys
          ..type('899123')
          ..end();
        expect(keys.char('5', focus: ScanFocus.elsewhere), isFalse);

        expect(keys.end(focus: ScanFocus.elsewhere), isFalse);
      });
    });
  });

  test('keys typed elsewhere are neither taken nor read', () {
    withKeys((keys, async) {
      expect(keys.type('899123', focus: ScanFocus.elsewhere), isFalse);
      expect(keys.end(focus: ScanFocus.elsewhere), isFalse);
      async.elapse(const Duration(seconds: 1));

      expect(keys.reads, isEmpty);
    });
  });

  group('inside the search field', () {
    test('the pace of a scanner is a scan, and its Enter submits nothing', () {
      withKeys((keys, _) {
        // The characters stay the field's: only their pace tells.
        expect(keys.type('899123', focus: ScanFocus.field), isFalse);
        expect(keys.end(focus: ScanFocus.field), isTrue);

        expect(keys.reads, [
          (code: '899123', ending: ScanEnding.enter, inField: true),
        ]);
      });
    });

    test('and so is one without an ending', () {
      withKeys((keys, async) {
        keys.type('899123', focus: ScanFocus.field, gap: Duration.zero);
        async.elapse(const Duration(milliseconds: 100));

        expect(keys.codes, ['899123']);
      });
    });

    test('a person typing keeps the Enter', () {
      withKeys((keys, _) {
        keys.type('899123', focus: ScanFocus.field, gap: slow);

        expect(keys.end(focus: ScanFocus.field), isFalse);
        expect(keys.reads, isEmpty);
      });
    });

    test('a quick hand is still a person at 60 ms a key', () {
      withKeys((keys, _) {
        keys.type(
          '899123',
          focus: ScanFocus.field,
          gap: const Duration(milliseconds: 60),
        );

        expect(keys.end(focus: ScanFocus.field), isFalse);
        expect(keys.reads, isEmpty);
      });
    });

    test('five characters are too few to tell', () {
      withKeys((keys, _) {
        keys.type('89912', focus: ScanFocus.field);

        expect(keys.end(focus: ScanFocus.field), isFalse);
      });
    });

    test('text typed before the scan is not part of the code', () {
      withKeys((keys, async) {
        keys.type('ko', focus: ScanFocus.field, gap: slow);
        async.elapse(const Duration(seconds: 1));
        keys
          ..type('899123', focus: ScanFocus.field)
          ..end(focus: ScanFocus.field);

        expect(keys.codes, ['899123']);
      });
    });

    test('a key that edits the text starts over', () {
      withKeys((keys, _) {
        keys.type('899', focus: ScanFocus.field);
        keys.keys.other(focus: ScanFocus.field);
        keys.type('123', focus: ScanFocus.field);

        expect(keys.end(focus: ScanFocus.field), isFalse);
      });
    });
  });

  test('a screen that is gone reads nothing more', () {
    withKeys((keys, async) {
      keys.type('899123', gap: Duration.zero);
      keys.keys.dispose();
      async.elapse(const Duration(seconds: 1));

      expect(keys.reads, isEmpty);
    });
  });
}
