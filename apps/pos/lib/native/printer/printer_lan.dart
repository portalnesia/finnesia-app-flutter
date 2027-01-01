/*
 * Copyright (c) Portalnesia - All Rights Reserved
 * Unauthorized copying of this file, via any medium is strictly prohibited
 * Proprietary and confidential
 * Written by Putu Aditya <aditya@portalnesia.com>
 */

import 'dart:async';
import 'dart:io';
import 'dart:typed_data';

import 'package:pn_types/src/native/printer_port.dart';
import 'package:pos/native/printer/printer_protocol.dart';

/// The port receipt printers take raw ESC/POS on.
const defaultLanPort = 9100;

const lanConnectTimeout = Duration(seconds: 5);
const lanSendTimeout = Duration(seconds: 15);
const lanChunkBytes = 4096;

const _prefix = 'lan:';

/// What Linux, and so Android, answers when a device turns a connection away.
const _connectionRefused = 111;

bool isLanAddress(String address) => address.startsWith(_prefix);

String lanAddress(String host, int port) => '$_prefix$host:$port';

/// Whether [value] is an IPv4 address, which is what a receipt printer prints on its self-test.
bool isLanHost(String value) =>
    InternetAddress.tryParse(value)?.type == InternetAddressType.IPv4;

bool isLanPort(int? port) => port != null && port >= 1 && port <= 65535;

({String host, int port})? parseLanAddress(String address) {
  if (!isLanAddress(address)) return null;
  final parts = address.substring(_prefix.length).split(':');
  if (parts.length != 2) return null;
  final port = int.tryParse(parts.last);
  if (!isLanHost(parts.first) || !isLanPort(port)) return null;
  return (host: parts.first, port: port!);
}

/// An open connection to a network printer.
abstract interface class LanLink {
  /// Completes once the system has taken [bytes].
  Future<void> send(Uint8List bytes);

  /// Lets what was sent go out, then hangs up. Cannot fail.
  Future<void> close();
}

typedef OpenLanLink = Future<LanLink> Function(
  String host,
  int port,
  Duration timeout,
);

/// A receipt printer on the network, over plain TCP. It is opened for one print and released after
/// it: most of these printers serve one connection at a time, and a held one keeps every other
/// till waiting.
class LanPrinter implements PrinterPort {
  LanPrinter({
    this._open = SocketLanLink.open,
    this._sendTimeout = lanSendTimeout,
  });

  final OpenLanLink _open;
  final Duration _sendTimeout;

  LanLink? _link;

  /// Nothing is looked for: the address is typed.
  @override
  Future<List<PrinterDevice>> scan({
    Duration duration = defaultPrinterScanDuration,
    PrinterLink link = PrinterLink.lan,
  }) async => const [];

  @override
  Future<PrinterDevice> connect(String address) async {
    await disconnect();
    final target = parseLanAddress(address);
    if (target == null) throw PrinterException(PrinterFailure.lanUnreachable);
    try {
      _link = await _open(target.host, target.port, lanConnectTimeout);
    } on SocketException catch (failure) {
      throw PrinterException(
        failure.osError?.errorCode == _connectionRefused
            ? PrinterFailure.lanRefused
            : PrinterFailure.lanUnreachable,
      );
    }
    return PrinterDevice(
      address: address,
      name: '${target.host}:${target.port}',
    );
  }

  @override
  Future<void> write(Uint8List bytes) async {
    final link = _link;
    if (link == null) throw PrinterException(PrinterFailure.lanPrintFailed);
    try {
      for (final chunk in splitChunks(bytes, lanChunkBytes)) {
        await link.send(chunk).timeout(_sendTimeout);
      }
    } on Exception {
      throw PrinterException(PrinterFailure.lanPrintFailed);
    }
  }

  @override
  Future<void> disconnect() async {
    final link = _link;
    _link = null;
    await link?.close();
  }
}

class SocketLanLink implements LanLink {
  SocketLanLink._(this._socket) {
    // Status bytes are read and dropped: unread ones make the hang-up cut off what is still on its
    // way to the printer. Errors come back from `send`.
    _socket.listen((_) {}, onError: (_) {});
    unawaited(_socket.done.then((_) {}, onError: (_) {}));
  }

  final Socket _socket;

  static Future<LanLink> open(String host, int port, Duration timeout) async =>
      SocketLanLink._(await Socket.connect(host, port, timeout: timeout));

  @override
  Future<void> send(Uint8List bytes) {
    _socket.add(bytes);
    return _socket.flush();
  }

  @override
  Future<void> close() async {
    try {
      await _socket.close().timeout(lanConnectTimeout);
    } on Exception {
      // The printer hung up first: `send` has already said so.
    } on StateError {
      // Thrown while a `send` that ran out of time still holds the socket.
    } finally {
      _socket.destroy();
    }
  }
}
