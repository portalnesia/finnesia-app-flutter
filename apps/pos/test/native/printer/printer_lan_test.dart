/*
 * Copyright (c) Portalnesia - All Rights Reserved
 * Unauthorized copying of this file, via any medium is strictly prohibited
 * Proprietary and confidential
 * Written by Putu Aditya <aditya@portalnesia.com>
 */

import 'dart:async';
import 'dart:io';
import 'dart:typed_data';

import 'package:flutter_test/flutter_test.dart';
import 'package:pn_types/src/native/printer_port.dart';
import 'package:pos/native/printer/printer_lan.dart';

class _FakeLink implements LanLink {
  final sent = <Uint8List>[];
  int closed = 0;
  bool stuck = false;
  Object? failure;

  @override
  Future<void> send(Uint8List bytes) {
    if (failure case final error?) return Future.error(error);
    if (stuck) return Completer<void>().future;
    sent.add(bytes);
    return Future.value();
  }

  @override
  Future<void> close() async => closed++;
}

void main() {
  Matcher throwsPrinter(PrinterFailure reason) => throwsA(
    isA<PrinterException>().having((e) => e.reason, 'reason', reason),
  );

  late _FakeLink link;
  late List<(String, int, Duration)> opened;
  late LanPrinter printer;

  setUp(() {
    link = _FakeLink();
    opened = [];
    printer = LanPrinter(
      open: (host, port, timeout) async {
        opened.add((host, port, timeout));
        return link;
      },
      sendTimeout: const Duration(milliseconds: 20),
    );
  });

  LanPrinter failing(Object error) =>
      LanPrinter(open: (host, port, timeout) => Future.error(error));

  group('an address', () {
    test('goes there and back', () {
      expect(lanAddress('192.168.1.50', 9100), 'lan:192.168.1.50:9100');
      expect(parseLanAddress('lan:192.168.1.50:9100'), (
        host: '192.168.1.50',
        port: 9100,
      ));
    });

    test('of something else is not one', () {
      for (final address in [
        '',
        'AA:BB:CC:DD:EE:FF',
        'usb:0416:5011',
        'lan:',
        'lan:192.168.1.50',
        'lan:192.168.1.50:0',
        'lan:192.168.1.50:70000',
        'lan:printer:9100',
      ]) {
        expect(parseLanAddress(address), isNull, reason: address);
      }
    });

    test('is four numbers up to 255', () {
      for (final good in ['192.168.1.50', '10.0.0.1']) {
        expect(isLanHost(good), isTrue, reason: good);
      }
      for (final bad in [
        '',
        '192.168.1',
        '192.168.1.256',
        '192.168.1.',
        'a.b.c.d',
        '192.168.1.5 0',
        '::1',
      ]) {
        expect(isLanHost(bad), isFalse, reason: bad);
      }
    });
  });

  group('connect', () {
    test('opens the address, and names the printer by it', () async {
      final connected = await printer.connect('lan:192.168.1.50:9100');

      expect(opened, [('192.168.1.50', 9100, lanConnectTimeout)]);
      expect(
        connected,
        const PrinterDevice(
          address: 'lan:192.168.1.50:9100',
          name: '192.168.1.50:9100',
        ),
      );
    });

    test(
      'nothing answering, and being turned away, read differently',
      () async {
        await expectLater(
          failing(const SocketException('timed out'))
              .connect('lan:10.0.0.1:9100'),
          throwsPrinter(PrinterFailure.lanUnreachable),
        );
        // 111 is Linux's (Android) code for it.
        await expectLater(
          failing(const SocketException('x', osError: OSError('refused', 111)))
              .connect('lan:10.0.0.1:9100'),
          throwsPrinter(PrinterFailure.lanRefused),
        );
      },
    );

    test('an address that cannot be read opens nothing', () async {
      await expectLater(
        printer.connect('AA:BB'),
        throwsPrinter(PrinterFailure.lanUnreachable),
      );
      expect(opened, isEmpty);
    });
  });

  group('write', () {
    final bytes = Uint8List.fromList([
      for (var i = 0; i < lanChunkBytes + 5; i++) i % 251,
    ]);

    test('sends every byte in order', () async {
      await printer.connect('lan:10.0.0.1:9100');

      await printer.write(bytes);

      expect(link.sent, hasLength(2));
      expect([for (final chunk in link.sent) ...chunk], bytes);
    });

    test(
      'a printer that stops reading, or hangs up, fails the print',
      () async {
        for (final break_ in <void Function()>[
          () => link.stuck = true,
          () => link.failure = const SocketException('reset'),
        ]) {
          link = _FakeLink();
          break_();
          await printer.connect('lan:10.0.0.1:9100');

          await expectLater(
            printer.write(bytes),
            throwsPrinter(PrinterFailure.lanPrintFailed),
          );
        }
      },
    );

    test('nothing is written without a connection', () async {
      await expectLater(
        printer.write(bytes),
        throwsPrinter(PrinterFailure.lanPrintFailed),
      );
    });
  });

  test('disconnect closes the connection once', () async {
    await printer.connect('lan:10.0.0.1:9100');

    await printer.disconnect();
    await printer.disconnect();

    expect(link.closed, 1);
  });

  test('a new connection closes the one before it', () async {
    await printer.connect('lan:10.0.0.1:9100');
    await printer.connect('lan:10.0.0.2:9100');

    expect(link.closed, 1);
  });

  test('is not looked for: the address is typed', () async {
    expect(await printer.scan(), isEmpty);
  });
}
