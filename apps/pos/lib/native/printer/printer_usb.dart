/*
 * Copyright (c) Portalnesia - All Rights Reserved
 * Unauthorized copying of this file, via any medium is strictly prohibited
 * Proprietary and confidential
 * Written by Putu Aditya <aditya@portalnesia.com>
 */

import 'dart:typed_data';

import 'package:pn_types/src/native/printer_port.dart';
import 'package:pos/native/printer/printer_protocol.dart';
import 'package:pos/native/printer/usb_host.dart';

const _printerClass = 7;

/// Some receipt printers present themselves as a vendor-specific device instead of a printer.
const _vendorClass = 255;

/// The web app's sizes (`pos-usb-printer.ts`): a printer out of paper or with its cover open stops
/// reading, and the transfer would otherwise never end.
const usbChunkBytes = 4096;
const usbChunkTimeout = Duration(seconds: 15);

/// How long Android's question may stay unanswered. Without an end, a question that was lost would
/// keep every later print waiting.
const usbPermissionTimeout = Duration(minutes: 1);

/// A saved printer: `usb:<vendor>:<product>[:<serial>]`, in hex like the label on the device. No
/// path: it changes with every plug.
const _savedPrefix = 'usb:';

/// A printer as it is plugged in now, from a scan: `usbpath:<vendor>:<product>:<path>`. Two
/// printers of one model look the same until Android lets their serial number be read.
const _pluggedPrefix = 'usbpath:';

bool isUsbAddress(String address) =>
    address.startsWith(_savedPrefix) || address.startsWith(_pluggedPrefix);

String _ids(UsbDeviceInfo device) => [
  for (final id in [device.vendorId, device.productId])
    id.toRadixString(16).padLeft(4, '0'),
].join(':');

/// What tells two printers with the same name apart on screen.
String usbAddressLabel(String address) =>
    'USB ${address.split(':').skip(1).take(2).join(':')}';

/// Where a receipt is written to, or null when the device has no such place.
///
/// A printer-class interface wins wherever it is, then a vendor-specific one; every configuration
/// and alternate setting is looked at, not only the first.
UsbTarget? pickUsbTarget(List<List<UsbInterfaceInfo>> configurations) {
  for (final wanted in const [_printerClass, _vendorClass]) {
    for (final (c, interfaces) in configurations.indexed) {
      for (final (i, interface) in interfaces.indexed) {
        if (interface.classCode != wanted) continue;
        final endpoint = interface.endpoints.indexWhere(
          (endpoint) => endpoint.isOut && endpoint.isBulk,
        );
        if (endpoint >= 0) {
          return (configuration: c, interface: i, endpoint: endpoint);
        }
      }
    }
  }
  return null;
}

bool _hasClass(UsbDeviceInfo device, int classCode) => device.configurations
    .any((interfaces) => interfaces.any((i) => i.classCode == classCode));

/// A receipt printer on a USB cable. It is opened for one print and released after it: a held
/// interface locks every other app out, and a cable pulled between two prints leaves nothing stale.
class UsbPrinter implements PrinterPort {
  UsbPrinter(this._host);

  final UsbHost _host;

  /// Where the open printer is plugged in, or null when none is open.
  String? _openPath;

  @override
  Future<List<PrinterDevice>> scan({
    Duration duration = defaultPrinterScanDuration,
    PrinterLink link = PrinterLink.usb,
  }) async {
    final List<UsbDeviceInfo> devices;
    try {
      devices = await _host.devices();
    } on UsbHostException {
      throw PrinterException(PrinterFailure.scanFailed);
    }
    return [
      for (final device in [
        ...devices.where((d) => _hasClass(d, _printerClass)),
        ...devices.where(
          (d) => !_hasClass(d, _printerClass) && _hasClass(d, _vendorClass),
        ),
      ])
        PrinterDevice(
          address: '$_pluggedPrefix${_ids(device)}:${device.path}',
          name: device.name,
        ),
    ];
  }

  @override
  Future<PrinterDevice> connect(String address) async {
    await disconnect();
    try {
      final device = await _find(address);
      if (device == null) throw PrinterException(PrinterFailure.usbNotFound);
      final target = pickUsbTarget(device.configurations);
      if (target == null) {
        throw PrinterException(PrinterFailure.usbNotPrinter);
      }
      await _host.open(device.path, target);
      _openPath = device.path;
      final serial = device.serial;
      return PrinterDevice(
        address: [
          '$_savedPrefix${_ids(device)}',
          if (serial != null && serial.isNotEmpty) serial,
        ].join(':'),
        name: device.name,
      );
    } on UsbHostException catch (failure) {
      throw PrinterException(
        failure.reason == UsbHostFailure.gone
            ? PrinterFailure.usbNotFound
            : PrinterFailure.usbBusy,
      );
    }
  }

  /// The printer at [address], allowed to be used. Its serial number can only be read once it is,
  /// so that is compared last.
  Future<UsbDeviceInfo?> _find(String address) async {
    for (final device in await _host.devices()) {
      if (address == '$_pluggedPrefix${_ids(device)}:${device.path}') {
        return _permitted(device);
      }
      final saved = '$_savedPrefix${_ids(device)}';
      if (address != saved && !address.startsWith('$saved:')) continue;
      final serial = address == saved
          ? ''
          : address.substring(saved.length + 1);

      final permitted = await _permitted(device);
      if (permitted != null && (permitted.serial ?? '') == serial) {
        return permitted;
      }
    }
    return null;
  }

  Future<UsbDeviceInfo?> _permitted(UsbDeviceInfo device) async {
    if (device.permitted) return device;
    final allowed = await _host
        .requestPermission(device.path)
        .timeout(usbPermissionTimeout, onTimeout: () => false);
    final now = (await _host.devices())
        .where((d) => d.path == device.path)
        .firstOrNull;
    // Android closes its question when the cable is pulled, which answers no.
    if (now == null) return null;
    if (!allowed) throw PrinterException(PrinterFailure.usbPermissionDenied);
    return now;
  }

  @override
  Future<void> write(Uint8List bytes) async {
    final path = _openPath;
    if (path == null) throw PrinterException(PrinterFailure.usbPrintFailed);
    try {
      for (final chunk in splitChunks(bytes, usbChunkBytes)) {
        var sent = 0;
        while (sent < chunk.length) {
          final taken = await _host.write(
            Uint8List.sublistView(chunk, sent),
            timeout: usbChunkTimeout,
          );
          if (taken <= 0) throw const UsbHostException(UsbHostFailure.failed);
          sent += taken;
        }
      }
    } on UsbHostException {
      throw PrinterException(
        await _isPlugged(path)
            ? PrinterFailure.usbPrintFailed
            : PrinterFailure.usbNotFound,
      );
    }
  }

  Future<bool> _isPlugged(String path) async {
    try {
      return (await _host.devices()).any((device) => device.path == path);
    } on UsbHostException {
      return true;
    }
  }

  @override
  Future<void> disconnect() async {
    if (_openPath == null) return;
    _openPath = null;
    await _host.close();
  }
}
