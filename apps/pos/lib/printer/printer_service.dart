/*
 * Copyright (c) Portalnesia - All Rights Reserved
 * Unauthorized copying of this file, via any medium is strictly prohibited
 * Proprietary and confidential
 * Written by Putu Aditya <aditya@portalnesia.com>
 */

import 'dart:async';
import 'dart:convert';

import 'package:flutter/foundation.dart';
import 'package:pn_pos/src/pos_escpos_format.dart' show defaultTearFeedLines;
import 'package:pn_types/src/native/print_queue_port.dart';
import 'package:pn_types/src/native/printer_port.dart';
import 'package:pn_types/src/native/store_port.dart';

/// Where the paired printer lives in the local store.
const printerKey = 'printer_device';

/// The USB and the network printer, each in a place of its own so choosing another kind forgets
/// neither.
const usbPrinterKey = 'printer_usb_device';
const lanPrinterKey = 'printer_lan_device';

/// Which kind of printer is used. Missing values remain compatible with saved BLE printers.
const printerOutputModeKey = 'printer_output_mode';

/// The installed Windows queue, stored separately from the legacy BLE identity.
const windowsPrinterQueueKey = 'printer_windows_queue';

/// How a job reaches the saved Windows queue; missing or unknown values mean ESC/POS.
const windowsQueueFormatKey = 'printer_windows_queue_format';

/// Saved text columns, auto-cutter and tear margin shape the ESC/POS bytes sent over BLE, USB, the
/// network or RAW to a Windows queue; the PDF route only takes the columns. [printLogo] is whether this printer
/// gets the company's receipt logo: on by default, the way out for a printer that turns the picture
/// into stray characters or blank paper, or a serial line too slow for it.
const printerFormatSettingsKey = 'printer_format_settings';
const printerColumnOptions = [32, 33, 40, 42, 48];

/// Blank lines fed after a manual-tear ticket. The distance from print head to tear bar varies
/// between printers, so the cashier picks one; a printer with a cutter ignores it.
const printerTearFeedOptions = [3, 4, 5, 6, 8, 10, 12];
typedef PrinterFormatSettings = ({
  int columns,
  bool autoCutter,
  int tearFeedLines,
  bool printLogo,
});
const defaultPrinterFormatSettings = (
  columns: 32,
  autoCutter: false,
  tearFeedLines: defaultTearFeedLines,
  printLogo: true,
);

/// [usb] and [lan] exist on Android only, [windowsQueue] on Windows only.
enum PrinterMode { bluetooth, usb, lan, windowsQueue }

/// ESC/POS hands a receipt printer the same bytes Bluetooth sends, through the spooler's RAW
/// datatype. PDF lets the driver render the page, for an ordinary office printer.
enum WindowsQueueFormat { escPos, pdf }

Future<WindowsQueueFormat> readWindowsQueueFormat(StorePort store) async =>
    await store.read(windowsQueueFormatKey) == 'pdf'
    ? WindowsQueueFormat.pdf
    : WindowsQueueFormat.escPos;

Future<void> saveWindowsQueueFormat(
  WindowsQueueFormat format,
  StorePort store,
) => store.write(windowsQueueFormatKey, switch (format) {
  WindowsQueueFormat.escPos => 'escpos',
  WindowsQueueFormat.pdf => 'pdf',
});

/// Reads saved text-column, cutter, tear-margin and logo preferences; malformed values use the
/// defaults.
Future<PrinterFormatSettings> readPrinterFormatSettings(StorePort store) async {
  final raw = await store.read(printerFormatSettingsKey);
  if (raw == null) return defaultPrinterFormatSettings;
  try {
    final value = jsonDecode(raw);
    if (value is! Map) return defaultPrinterFormatSettings;
    final columns = value['columns'];
    final autoCutter = value['autoCutter'];
    final tearFeedLines = value['tearFeedLines'];
    final printLogo = value['printLogo'];
    return (
      columns: columns is int && printerColumnOptions.contains(columns)
          ? columns
          : defaultPrinterFormatSettings.columns,
      autoCutter: autoCutter is bool
          ? autoCutter
          : defaultPrinterFormatSettings.autoCutter,
      // Absent in settings saved before the margin existed, which read as the default.
      tearFeedLines:
          tearFeedLines is int && printerTearFeedOptions.contains(tearFeedLines)
          ? tearFeedLines
          : defaultPrinterFormatSettings.tearFeedLines,
      // Absent in settings saved before the logo existed, which read as on.
      printLogo: printLogo is bool
          ? printLogo
          : defaultPrinterFormatSettings.printLogo,
    );
  } on FormatException {
    return defaultPrinterFormatSettings;
  }
}

/// Persists local printer formatting preferences used by both output layouts.
Future<void> savePrinterFormatSettings(
  PrinterFormatSettings settings,
  StorePort store,
) async {
  if (!printerColumnOptions.contains(settings.columns)) {
    throw ArgumentError.value(
      settings.columns,
      'columns',
      'Unsupported printer width',
    );
  }
  if (!printerTearFeedOptions.contains(settings.tearFeedLines)) {
    throw ArgumentError.value(
      settings.tearFeedLines,
      'tearFeedLines',
      'Unsupported tear-off margin',
    );
  }
  await store.write(
    printerFormatSettingsKey,
    jsonEncode({
      'columns': settings.columns,
      'autoCutter': settings.autoCutter,
      'tearFeedLines': settings.tearFeedLines,
      'printLogo': settings.printLogo,
    }),
  );
}

/// Reads the output mode. Android uses Bluetooth until the cashier chooses a cable or the network,
/// so a tablet paired before there was a choice keeps printing.
///
/// A missing mode with a legacy BLE printer is the migration path on Windows: it keeps that printer selected
/// without rewriting or discarding the saved `printer_device` value. A fresh Windows install has
/// no implicit choice and lets the caller ask the cashier which type to configure.
Future<PrinterMode?> readPrinterMode(
  StorePort store, {
  required TargetPlatform platform,
}) async {
  final raw = await store.read(printerOutputModeKey);
  if (platform != TargetPlatform.windows) {
    return switch (raw) {
      'usb' => PrinterMode.usb,
      'lan' => PrinterMode.lan,
      _ => PrinterMode.bluetooth,
    };
  }
  if (raw == 'bluetooth') return PrinterMode.bluetooth;
  if (raw == 'windows_queue') return PrinterMode.windowsQueue;
  return await readSavedPrinter(store) == null ? null : PrinterMode.bluetooth;
}

Future<void> savePrinterMode(PrinterMode mode, StorePort store) =>
    store.write(printerOutputModeKey, switch (mode) {
      PrinterMode.bluetooth => 'bluetooth',
      PrinterMode.usb => 'usb',
      PrinterMode.lan => 'lan',
      PrinterMode.windowsQueue => 'windows_queue',
    });

/// Reads the saved installed queue. Invalid data is treated as unconfigured, store failures pass.
Future<WindowsPrintQueue?> readSavedWindowsPrinterQueue(StorePort store) async {
  final raw = await store.read(windowsPrinterQueueKey);
  if (raw == null) return null;
  try {
    final json = jsonDecode(raw);
    if (json case {'id': final String id, 'name': final String name}
        when id.isNotEmpty) {
      return (id: id, name: name, isDefault: false, isAvailable: true);
    }
    return null;
  } on FormatException {
    return null;
  }
}

/// Saves the queue before selecting it, so a failed save never switches the active route.
Future<void> rememberWindowsPrinterQueue(
  WindowsPrintQueue queue,
  StorePort store,
) async {
  await store.write(
    windowsPrinterQueueKey,
    jsonEncode({'id': queue.id, 'name': queue.name}),
  );
  await savePrinterMode(PrinterMode.windowsQueue, store);
}

/// Forgets the queue and clears its mode. Any legacy BLE identity remains untouched.
Future<void> clearWindowsPrinterQueue(StorePort store) async {
  await store.remove(printerOutputModeKey);
  await store.remove(windowsPrinterQueueKey);
}

String _deviceKey(PrinterMode mode) => switch (mode) {
  PrinterMode.bluetooth => printerKey,
  PrinterMode.usb => usbPrinterKey,
  PrinterMode.lan => lanPrinterKey,
  PrinterMode.windowsQueue => throw ArgumentError.value(
    mode,
    'mode',
    'A Windows queue is not a printer device',
  ),
};

/// The printer this tablet has been paired with over [mode], or `null` when there is none.
///
/// Only the address and the name: the address is the identity a reconnect needs, and the name
/// is what the Menu shows so a cashier can tell which printer is configured without walking
/// over to read its label.
///
/// What is stored but no longer a printer — not JSON, the wrong shape, an address that is not
/// a non-empty string — reads as no printer and does not throw: the Menu asks at startup, and
/// one that dies here shows nothing, worse than an unconfigured printer that at least says so.
/// A name that is missing or not a string reads as `''`; it is only a label.
///
/// A failing *store* is different and is not swallowed: [StoreException] passes through.
/// Reading a transient failure as "no printer" would send a cashier to pair one that is in
/// fact paired.
Future<PrinterDevice?> readSavedPrinter(
  StorePort store, {
  PrinterMode mode = PrinterMode.bluetooth,
}) async {
  final raw = await store.read(_deviceKey(mode));
  return raw == null ? null : _decode(raw);
}

PrinterDevice? _decode(String raw) {
  try {
    final json = jsonDecode(raw);
    if (json case {'address': final String address} when address.isNotEmpty) {
      final name = json['name'];
      return PrinterDevice(address: address, name: name is String ? name : '');
    }
    return null;
  } on FormatException {
    return null;
  }
}

/// Pairs a printer and remembers it, so the next print has nothing to pick.
///
/// What is saved is what the connection reported, not what was passed in: the name a scan
/// showed can differ, and the Menu shows what was saved. A printer that would not connect is
/// not remembered — the failure goes to the caller as it is, before anything is written.
Future<PrinterDevice> pairPrinter(
  PrinterDevice device, {
  required PrinterPort printer,
  required StorePort store,
}) async {
  final connected = await printer.connect(device.address);
  await rememberPrinter(connected, store);
  return connected;
}

/// Writes [device] as the paired printer. Split out of [pairPrinter] for a caller that has to
/// decide, between connecting and remembering, that the pairing is no longer wanted.
///
/// A USB or network printer is selected along with it, after it is saved, so a failed save never
/// switches the kind in use. Bluetooth is what a tablet uses when nothing was chosen.
Future<void> rememberPrinter(
  PrinterDevice device,
  StorePort store, {
  PrinterMode mode = PrinterMode.bluetooth,
}) async {
  await store.write(
    _deviceKey(mode),
    jsonEncode({'address': device.address, 'name': device.name}),
  );
  if (mode != PrinterMode.bluetooth) await savePrinterMode(mode, store);
}

/// Forgets the paired printer and drops the link to it.
///
/// The link goes too, as the web's `forgetPrinter` does: forgetting a printer while staying
/// connected to it would leave a link nothing can reach and a GATT slot taken. Only Bluetooth holds
/// one: dropping it for the others would cut off a print that is still running.
Future<void> clearPrinter({
  required PrinterPort printer,
  required StorePort store,
  PrinterMode mode = PrinterMode.bluetooth,
}) async {
  if (mode == PrinterMode.bluetooth) await printer.disconnect();
  await store.remove(_deviceKey(mode));
}

/// The last job of each printer that is opened per job, for the next one to wait for.
final _lastJob = Expando<Future<void>>();

/// Opens the USB or network printer at [address], runs [job], and lets go of it whatever happens.
///
/// One at a time: a second tap on Cetak would otherwise open the same printer in the middle of the
/// first slip and mix the two.
Future<PrinterDevice> usePrinterOnce(
  PrinterPort printer,
  String address, [
  Future<void> Function()? job,
]) async {
  final previous = _lastJob[printer];
  final done = Completer<void>();
  _lastJob[printer] = done.future;
  try {
    await previous;
    final connected = await printer.connect(address);
    await job?.call();
    return connected;
  } finally {
    await printer.disconnect();
    done.complete();
  }
}

/// Prints a document on the printer saved for [mode], connecting first: the BLE link does not survive a restart, and
/// re-pairing on every print would make the button useless, so the saved address is
/// reconnected on its own.
///
/// Throws [PrinterException] with the reason the port gave. `notConnected` also when no
/// printer is saved, which the UI turns into an offer to pair (the web signals that with
/// `false` so its caller can fall back to CSS; a tablet has no such fallback).
///
/// The source wrapped the connect in `catch { throw PrinterError('notConnected') }`, which
/// threw away the reason its own port had worked out: a cashier with Bluetooth off read
/// "switch the printer on", advice that cannot help, when `printer.bluetoothOff` had been
/// written for exactly that. Nothing is caught here. The port promises a [PrinterException],
/// and anything else is a bug that should not be dressed up as "not connected".
Future<void> printDocument(
  Uint8List bytes, {
  required PrinterPort printer,
  required StorePort store,
  PrinterMode mode = PrinterMode.bluetooth,
}) async {
  final saved = await readSavedPrinter(store, mode: mode);
  if (saved == null) {
    throw PrinterException(switch (mode) {
      PrinterMode.usb => PrinterFailure.usbNotFound,
      PrinterMode.lan => PrinterFailure.lanUnreachable,
      _ => PrinterFailure.notConnected,
    });
  }
  if (mode != PrinterMode.bluetooth) {
    await usePrinterOnce(printer, saved.address, () => printer.write(bytes));
    return;
  }

  await printer.connect(saved.address);
  await printer.write(bytes);
}
