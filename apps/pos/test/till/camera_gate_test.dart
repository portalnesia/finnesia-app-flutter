/*
 * Copyright (c) Portalnesia - All Rights Reserved
 * Unauthorized copying of this file, via any medium is strictly prohibited
 * Proprietary and confidential
 * Written by Putu Aditya <aditya@portalnesia.com>
 */

import 'package:flutter_test/flutter_test.dart';
import 'package:pos/till/camera_gate.dart';

String? see(CameraGate gate, List<String> codes, int ms) =>
    gate.see(codes, Duration(milliseconds: ms));

void main() {
  test('reads a code on its second frame, once', () {
    final gate = CameraGate();
    expect(see(gate, ['A'], 0), isNull);
    expect(see(gate, ['A'], 250), 'A');
    for (var at = 500; at < 10000; at += 250) {
      expect(see(gate, ['A'], at), isNull);
    }
  });

  // The camera says nothing at all about a frame without a code.
  test('reads the same code again once nothing was seen for 1.5 seconds', () {
    final gate = CameraGate();
    see(gate, ['A'], 0);
    expect(see(gate, ['A'], 250), 'A');
    expect(see(gate, ['A'], 1749), isNull);
    expect(see(gate, ['A'], 1999), isNull);

    expect(see(gate, ['A'], 3499), isNull);
    expect(see(gate, ['A'], 3749), 'A');
  });

  test('a code that left counts as gone while another is in view', () {
    final gate = CameraGate();
    see(gate, ['A'], 0);
    expect(see(gate, ['A'], 250), 'A');
    for (var at = 500; at <= 2000; at += 250) {
      see(gate, ['B'], at);
    }

    expect(see(gate, ['A'], 2250), isNull);
    expect(see(gate, ['A'], 2500), 'A');
  });

  test('takes the code nearest the centre, and each neighbour once', () {
    final gate = CameraGate();
    see(gate, ['A', 'B'], 0);
    expect(see(gate, ['A', 'B'], 250), 'A');
    see(gate, ['B', 'A'], 500);
    expect(see(gate, ['B', 'A'], 750), 'B');
    expect(see(gate, ['A', 'B'], 1000), isNull);
    expect(see(gate, ['A', 'B'], 1250), isNull);
  });

  test('a code seen in a single frame is a misread', () {
    final gate = CameraGate();
    expect(see(gate, ['MISREAD'], 0), isNull);
    expect(see(gate, ['A'], 250), isNull);
    expect(see(gate, ['A'], 500), 'A');
  });

  test('a camera that was paused makes no code disappear', () {
    final gate = CameraGate();
    see(gate, ['A'], 0);
    expect(see(gate, ['A'], 250), 'A');

    gate.resumed(const Duration(minutes: 1));

    expect(see(gate, ['A'], 61000), isNull);
    expect(see(gate, ['A'], 61250), isNull);
  });
}
