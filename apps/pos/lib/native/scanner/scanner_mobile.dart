/*
 * Copyright (c) Portalnesia - All Rights Reserved
 * Unauthorized copying of this file, via any medium is strictly prohibited
 * Proprietary and confidential
 * Written by Putu Aditya <aditya@portalnesia.com>
 */

import 'package:flutter/foundation.dart';
import 'package:flutter/widgets.dart';
import 'package:mobile_scanner/mobile_scanner.dart';
import 'package:pos/native/scanner/scanner_port.dart';

/// [ScannerPort] over `mobile_scanner`.
///
/// The plugin asks for the camera permission itself the first time the view starts, and reports
/// a refusal through its error builder, which is what [ScannerFailure.permissionDenied] is made
/// from. Not exercised by any test: it needs a camera (`.claude/rules/testing.md` §8).
class MobileScannerReader implements ScannerPort {
  MobileScannerReader({TargetPlatform? platform})
    : _platform = platform ?? defaultTargetPlatform;

  final TargetPlatform _platform;

  // Android only: the plugin also ships iOS, macOS and web, none of which this app targets, and
  // not Windows, where its channels do not exist and opening the view throws.
  @override
  bool get isAvailable => _platform == TargetPlatform.android;

  @override
  Widget buildView({
    required Set<ScanFormat> formats,
    required void Function(List<String> codes) onCodes,
    required Widget Function(BuildContext context, ScannerFailure failure)
    failureBuilder,
  }) => _MobileScannerView(
    formats: formats,
    onCodes: onCodes,
    failureBuilder: failureBuilder,
  );
}

BarcodeFormat _formatOf(ScanFormat format) => switch (format) {
  ScanFormat.qr => BarcodeFormat.qrCode,
  ScanFormat.ean13 => BarcodeFormat.ean13,
  ScanFormat.ean8 => BarcodeFormat.ean8,
  ScanFormat.upcA => BarcodeFormat.upcA,
  ScanFormat.upcE => BarcodeFormat.upcE,
  ScanFormat.code128 => BarcodeFormat.code128,
  ScanFormat.code39 => BarcodeFormat.code39,
  // On Android every ITF value of the plugin is the reader's one ITF, of any length.
  ScanFormat.itf => BarcodeFormat.itf14,
};

/// The texts of [capture], the one nearest the middle of the picture first, each once.
List<String> codesNearestCentre(BarcodeCapture capture) {
  final centre = capture.size.center(Offset.zero);
  double distance(Barcode barcode) {
    // Without a place in the picture it is not put before one that has it.
    if (barcode.corners.isEmpty) return double.infinity;
    final sum = barcode.corners.reduce((a, b) => a + b);
    return (sum / barcode.corners.length.toDouble() - centre).distance;
  }

  final read = [
    for (final barcode in capture.barcodes)
      if (barcode.rawValue case final text? when text.isNotEmpty)
        (text: text, distance: distance(barcode)),
  ]..sort((a, b) => a.distance.compareTo(b.distance));
  return {for (final (:text, distance: _) in read) text}.toList();
}

class _MobileScannerView extends StatefulWidget {
  const _MobileScannerView({
    required this.formats,
    required this.onCodes,
    required this.failureBuilder,
  });

  final Set<ScanFormat> formats;
  final void Function(List<String> codes) onCodes;
  final Widget Function(BuildContext context, ScannerFailure failure)
  failureBuilder;

  @override
  State<_MobileScannerView> createState() => _MobileScannerViewState();
}

class _MobileScannerViewState extends State<_MobileScannerView> {
  late final _controller = MobileScannerController(
    formats: [for (final format in widget.formats) _formatOf(format)],
  );

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) => MobileScanner(
    controller: _controller,
    onDetect: (capture) {
      final codes = codesNearestCentre(capture);
      if (codes.isNotEmpty) widget.onCodes(codes);
    },
    errorBuilder: (context, error) => widget.failureBuilder(
      context,
      error.errorCode == MobileScannerErrorCode.permissionDenied
          ? ScannerFailure.permissionDenied
          : ScannerFailure.unavailable,
    ),
  );
}
