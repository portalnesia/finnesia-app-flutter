/*
 * Copyright (c) Portalnesia - All Rights Reserved
 * Unauthorized copying of this file, via any medium is strictly prohibited
 * Proprietary and confidential
 * Written by Putu Aditya <aditya@portalnesia.com>
 */

import 'dart:typed_data';

typedef UsbEndpointInfo = ({bool isOut, bool isBulk});

/// One alternate setting of an interface. Android lists each as an entry of its own, so several
/// can share an [id].
typedef UsbInterfaceInfo = ({
  int id,
  int alternate,
  int classCode,
  List<UsbEndpointInfo> endpoints,
});

/// A device plugged into the tablet. [path] is where it is plugged in now and changes every time;
/// [serial] is null when the device has none, and until [permitted].
typedef UsbDeviceInfo = ({
  String path,
  int vendorId,
  int productId,
  String? serial,
  String name,
  bool permitted,
  List<List<UsbInterfaceInfo>> configurations,
});

/// Where to write, as positions in the lists of [UsbDeviceInfo.configurations].
typedef UsbTarget = ({int configuration, int interface, int endpoint});

enum UsbHostFailure {
  /// The device is no longer plugged in.
  gone,

  /// The device would not open, or its interface is held by another app.
  busy,

  /// Anything else, a transfer that ran out of time included.
  failed,
}

class UsbHostException implements Exception {
  const UsbHostException(this.reason);

  final UsbHostFailure reason;

  @override
  String toString() => 'UsbHostException: ${reason.name}';
}

/// The tablet's USB port: what Android does, with every decision left to `UsbPrinter`.
///
/// Every method but [close] fails with a [UsbHostException].
abstract interface class UsbHost {
  Future<List<UsbDeviceInfo>> devices();

  /// Asks the cashier, when Android has not been told yet, and says what the answer was.
  Future<bool> requestPermission(String path);

  /// Opens the device and claims the interface of [target]. One device is open at a time.
  Future<void> open(String path, UsbTarget target);

  /// Sends [bytes] and says how many the device took, which can be fewer.
  Future<int> write(Uint8List bytes, {required Duration timeout});

  /// Releases the open device. Having none open is not a failure.
  Future<void> close();
}
