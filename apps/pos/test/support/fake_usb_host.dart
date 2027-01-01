/*
 * Copyright (c) Portalnesia - All Rights Reserved
 * Unauthorized copying of this file, via any medium is strictly prohibited
 * Proprietary and confidential
 * Written by Putu Aditya <aditya@portalnesia.com>
 */

import 'dart:typed_data';

import 'package:pos/native/printer/usb_host.dart';

/// A receipt printer as Android describes it: one configuration, one printer-class interface with
/// a bulk endpoint each way.
UsbDeviceInfo usbPrinter({
  String path = '/dev/bus/usb/001/002',
  int vendorId = 0x0416,
  int productId = 0x5011,
  String? serial,
  String name = 'POS80 Printer',
  bool permitted = true,
  List<List<UsbInterfaceInfo>>? configurations,
}) => (
  path: path,
  vendorId: vendorId,
  productId: productId,
  serial: serial,
  name: name,
  permitted: permitted,
  configurations:
      configurations ??
      [
        [usbInterface()],
      ],
);

UsbInterfaceInfo usbInterface({
  int id = 0,
  int alternate = 0,
  int classCode = 7,
  List<UsbEndpointInfo> endpoints = const [
    (isOut: false, isBulk: true),
    (isOut: true, isBulk: true),
  ],
}) =>
    (id: id, alternate: alternate, classCode: classCode, endpoints: endpoints);

/// The tablet's USB port for tests: devices can be plugged in and pulled out, a permission
/// answered either way, and a write can stop partway.
class FakeUsbHost implements UsbHost {
  FakeUsbHost([List<UsbDeviceInfo> attached = const []])
    : attached = List.of(attached);

  /// What is plugged in. A serial number stays hidden until the device is permitted, as on
  /// Android 10 and later.
  final List<UsbDeviceInfo> attached;

  /// What the cashier answers when Android asks.
  bool allow = true;
  UsbHostException? openFailure;

  /// How many writes go through before one fails; null for all of them.
  int? writesBeforeFailure;

  /// The most one write takes; the rest has to be sent again.
  int? mostPerWrite;

  /// Runs as a write fails, to pull the cable at that moment.
  void Function()? onWriteFailure;

  final asked = <String>[];
  final opened = <(String, UsbTarget)>[];
  final chunks = <Uint8List>[];
  final timeouts = <Duration>[];
  int closed = 0;
  bool isOpen = false;

  @override
  Future<List<UsbDeviceInfo>> devices() async => [
    for (final device in attached)
      (
        path: device.path,
        vendorId: device.vendorId,
        productId: device.productId,
        serial: device.permitted ? device.serial : null,
        name: device.name,
        permitted: device.permitted,
        configurations: device.configurations,
      ),
  ];

  @override
  Future<bool> requestPermission(String path) async {
    asked.add(path);
    final at = attached.indexWhere((device) => device.path == path);
    if (at < 0 || !allow) return false;
    final device = attached[at];
    attached[at] = usbPrinter(
      path: device.path,
      vendorId: device.vendorId,
      productId: device.productId,
      serial: device.serial,
      name: device.name,
      configurations: device.configurations,
    );
    return true;
  }

  @override
  Future<void> open(String path, UsbTarget target) async {
    if (openFailure case final failure?) throw failure;
    opened.add((path, target));
    isOpen = true;
  }

  @override
  Future<int> write(Uint8List bytes, {required Duration timeout}) async {
    if (!isOpen) throw const UsbHostException(UsbHostFailure.failed);
    timeouts.add(timeout);
    if (writesBeforeFailure case final left? when chunks.length >= left) {
      onWriteFailure?.call();
      throw const UsbHostException(UsbHostFailure.failed);
    }
    final sent = switch (mostPerWrite) {
      final most? when most < bytes.length => most,
      _ => bytes.length,
    };
    chunks.add(Uint8List.fromList(bytes.sublist(0, sent)));
    return sent;
  }

  @override
  Future<void> close() async {
    closed++;
    isOpen = false;
  }
}
