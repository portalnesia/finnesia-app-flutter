/*
 * Copyright (c) Portalnesia - All Rights Reserved
 * Unauthorized copying of this file, via any medium is strictly prohibited
 * Proprietary and confidential
 * Written by Putu Aditya <aditya@portalnesia.com>
 */

import 'package:flutter/widgets.dart';

/// Why the camera view could not show anything.
enum ScannerFailure {
  /// The cashier said no to the camera, or has switched it off for this app in Settings.
  permissionDenied,

  /// Anything else: no camera on this tablet, one another app is holding, a platform error.
  unavailable,
}

/// The kinds of code a caller can ask the camera to look for.
enum ScanFormat { qr, ean13, ean8, upcA, upcE, code128, code39, itf }

/// Reads barcodes and QR codes with the tablet's camera.
///
/// A port because the real one is a platform plugin, which does not exist under `flutter test`
/// (`.claude/rules/native-ports.md` §1). It is a view rather than a `Future<String>` because a
/// camera preview is a widget: the screen decides where it sits, and closing it is what turns
/// the camera off.
///
/// Lives in `apps/pos` and not in `pn_types` because it names a Flutter type, and `pn_types` is
/// pure Dart.
abstract interface class ScannerPort {
  /// Whether this platform has a camera scanner at all. Where it does not, the button that would
  /// open it is not shown: a control that leads nowhere is worse than none.
  bool get isAvailable;

  /// A live camera view that looks for [formats] only: a caller that wants one kind has no use for
  /// the others lying next to it.
  ///
  /// [onCodes] gets the texts of each camera frame that holds a code, the one nearest the middle of
  /// the picture first, and so the same code many times over: the caller decides what a code means
  /// and when to stop looking. A frame without a code is not reported.
  ///
  /// [failureBuilder] is what the view shows instead of the camera when it cannot have one. The
  /// words are the caller's, because they are the caller's language.
  Widget buildView({
    required Set<ScanFormat> formats,
    required void Function(List<String> codes) onCodes,
    required Widget Function(BuildContext context, ScannerFailure failure)
    failureBuilder,
  });
}
