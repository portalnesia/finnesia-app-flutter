# Printer output in the Flutter app

## What can be selected

On Windows, **Menu → Printer** lets the cashier choose between the existing Bluetooth printer path and an installed **Windows printer queue**. The queue list comes from printers registered with Windows; the cashier chooses one by its Windows queue identity. The Bluetooth identity and Windows queue are saved separately, so switching modes does not erase the other selection. Existing installations with a saved Bluetooth printer continue to use Bluetooth by default.

On Android, **Menu → Printer** offers **Bluetooth**, **USB cable** and **LAN**. Each choice is saved separately, and a tablet that already had a Bluetooth printer keeps using it without being set up again. All three receive the same ESC/POS bytes, and share the characters per line, cutter, logo and tear-off settings.

## USB and LAN on Android

**USB.** The app writes to the printer's bulk OUT endpoint through Android's USB Host API (`UsbPrinterChannel.kt`; the choice of device and endpoint is in `printer_usb.dart`). Receipt printers that report the printer class (7) are listed first, and ones that report a vendor class (255) are accepted too. The printer is opened for one print and let go afterwards, so another cashier app can use it in between. It is recognised by vendor id, product id and serial number. Two identical printers without a serial number cannot be told apart after they are replugged.

Android asks the cashier for USB access, and may ask again after the cable is pulled or the tablet restarts. Registering the app to open when the printer is plugged in would let the cashier allow it permanently, but it would also bring the app to the front on every plug-in and every start, and Android would offer it as the default for that device. It is not registered; that is the owner's decision.

**LAN.** The app opens a TCP connection to the printer's IPv4 address, port 9100 unless changed. The tablet and the printer must be on the same network, and the printer needs a fixed IP. A raw printer port sends no confirmation: a short receipt can be reported as sent while the printer is out of paper.

**Releasing it.** USB adds Kotlin code and a manifest entry, so it needs a store release. LAN is Dart only and could go out as a Shorebird patch, but only from a build without the USB code.

## How ordinary Windows printers receive documents

The Windows queue path targets ordinary printers that Windows already exposes as installed print queues, including a wired USB printer with its vendor or class driver installed. Finnesia renders receipts and shift reports as PDF, then sends the PDF to the selected queue through Flutter's Windows printing plugin. The Windows print subsystem and installed driver handle the output; this path does **not** send ESC/POS bytes directly over USB or serial.

Each PDF now renders the same ESC/POS text bytes used by Bluetooth, preserving the receipt/report content, column formatting, order, line breaks, dividers, alignment, emphasis, and footer spacing. The PDF uses embedded Noto Sans Mono, keeps rows within the saved Bluetooth column count, and reduces font size when the driver page is too narrow. A 5 mm safe margin prevents content from reaching the queue's non-printable edges. The page size still comes from the selected Windows queue driver; the PDF does not send a cutter command, so cutting remains controlled by the driver.

The mono font and line metrics closely follow the Bluetooth layout, but the physical BLE printhead and Windows driver can still render glyphs differently. The selected queue continues to use the Windows paper and scaling settings.

## Not available in Flutter yet

The browser POS's other connection choices are not silently treated as Flutter features:

- Direct USB is Android only, and serial-port selection is not implemented. On Windows a USB printer is reached through its installed queue.
- LAN by IP address is Android only. On Windows a network printer is reached through its installed queue.
- The browser Print Agent is not implemented in this Flutter app.
- A browser print dialog is not applicable to this Windows desktop path and is not offered.
- There is no dedicated test-page action yet; validation must use an actual receipt or shift report.

The Windows selector therefore offers only Bluetooth and the installed Windows queue, with a note that the other modes are not available here.

## Validation status

Unit and widget tests cover mode selection, preservation of the legacy Bluetooth setting, queue persistence and disappearance, localized queue errors, parsing of Bluetooth layout bytes, PDF column width/wrapping, embedded mono fonts, and submission to a fake queue. These tests prove app-side layout and routing, not paper output.

The Android USB and LAN paths are covered by unit and widget tests with a fake USB host and a fake socket, and the debug APK builds. **No receipt has been printed on a real USB or LAN printer yet.** Before release, check on a real tablet: access refused, the cable pulled and plugged back in, the tablet restarted, the printer held by another app, and a receipt, a bill, category tickets, a shift report and the test page with the logo and cutter on.

The Windows queue change was made in a Linux sandbox with no Windows desktop or physical printer. A Windows build of this change and a real printer job have **not** been verified here. Before rollout, build and run the app on Windows, select an actual installed queue, print both a receipt and a shift report, and check page size, scaling, pagination, and the printer's driver behavior.
