/*
 * Copyright (c) Portalnesia - All Rights Reserved
 * Unauthorized copying of this file, via any medium is strictly prohibited
 * Proprietary and confidential
 * Written by Putu Aditya <aditya@portalnesia.com>
 */

import 'package:flutter/services.dart';
import 'package:pos/native/printer/usb_host.dart';

/// [UsbHost] over `UsbPrinterChannel.kt`. The only class that calls the channel.
class ChannelUsbHost implements UsbHost {
  static const _channel = MethodChannel('pos/usb_printer');

  @override
  Future<List<UsbDeviceInfo>> devices() async {
    final found = await _call<List<Object?>>('devices') ?? const [];
    return [for (final device in found) _device(device! as Map)];
  }

  @override
  Future<bool> requestPermission(String path) async =>
      await _call<bool>('requestPermission', {'path': path}) ?? false;

  @override
  Future<void> open(String path, UsbTarget target) => _call<void>('open', {
    'path': path,
    'configuration': target.configuration,
    'interface': target.interface,
    'endpoint': target.endpoint,
  });

  @override
  Future<int> write(Uint8List bytes, {required Duration timeout}) async =>
      await _call<int>('write', {
        'bytes': bytes,
        'timeoutMs': timeout.inMilliseconds,
      }) ??
      0;

  @override
  Future<void> close() async {
    try {
      await _call<void>('close');
    } on UsbHostException {
      // A device that is already gone is as released as it gets.
    }
  }

  Future<T?> _call<T>(String method, [Map<String, Object?>? arguments]) async {
    try {
      return await _channel.invokeMethod<T>(method, arguments);
    } on PlatformException catch (failure) {
      throw UsbHostException(switch (failure.code) {
        'gone' => UsbHostFailure.gone,
        'busy' => UsbHostFailure.busy,
        _ => UsbHostFailure.failed,
      });
    } on MissingPluginException {
      throw const UsbHostException(UsbHostFailure.failed);
    }
  }
}

UsbDeviceInfo _device(Map<Object?, Object?> device) => (
  path: device['path']! as String,
  vendorId: device['vendorId']! as int,
  productId: device['productId']! as int,
  serial: device['serial'] as String?,
  name: device['name'] as String? ?? '',
  permitted: device['permitted']! as bool,
  configurations: [
    for (final configuration in device['configurations']! as List)
      [
        for (final interface in configuration as List)
          _interface(interface as Map),
      ],
  ],
);

UsbInterfaceInfo _interface(Map<Object?, Object?> interface) => (
  id: interface['id']! as int,
  alternate: interface['alternate']! as int,
  classCode: interface['classCode']! as int,
  endpoints: [
    for (final endpoint in interface['endpoints']! as List)
      (
        isOut: (endpoint as Map)['isOut']! as bool,
        isBulk: endpoint['isBulk']! as bool,
      ),
  ],
);
