/*
 * Copyright (c) Portalnesia - All Rights Reserved
 * Unauthorized copying of this file, via any medium is strictly prohibited
 * Proprietary and confidential
 * Written by Putu Aditya <aditya@portalnesia.com>
 */

/// Which receipt logo a POS ticket prints, from the copy kept on the tablet
/// (`plan/logo-struk-pos/SPEC.md` §7 in `finnesia-monorepo`).
///
/// The server turns the picture into printer dots for one paper width; the till keeps its answer
/// ([TillCache.receiptLogo]) and a print only reads that copy. A ticket never waits for the network
/// for its logo: a copy that does not fit this printer means this ticket prints without one, and
/// the caller reads the right one in the background.
library;

import 'dart:convert';
import 'dart:typed_data';

import 'package:freezed_annotation/freezed_annotation.dart';
import 'package:pn_types/src/pos.dart';

import 'pos_till_cache.dart';

part 'pos_receipt_logo.freezed.dart';

/// The logo, decoded, as a print uses it: [escpos] pasted after the ticket start, [png] drawn by
/// the Windows driver route, both [width] x [height] printer dots.
typedef PrintLogo = ({Uint8List escpos, Uint8List png, int width, int height});

/// What the kept copy says about the logo of a ticket printed now.
@freezed
sealed class ReceiptLogoPick with _$ReceiptLogoPick {
  /// The logo for this paper width.
  const factory ReceiptLogoPick.ready(PrintLogo logo) = ReceiptLogoReady;

  /// No logo, and nothing to read: the server said there is none, or the kept copy is broken
  /// (reading it again would bring the same answer).
  const factory ReceiptLogoPick.none() = ReceiptLogoNone;

  /// No logo on this ticket, and the logo should be read: never read yet, or read for another
  /// paper width.
  const factory ReceiptLogoPick.fetch() = ReceiptLogoFetch;
}

/// The logo a ticket on [columns]-column paper prints, from [kept] (the copy's part).
ReceiptLogoPick pickReceiptLogo(
  TillCachePart<POSReceiptLogo?>? kept, {
  required int columns,
}) {
  if (kept == null) return const ReceiptLogoPick.fetch();
  final logo = kept.value;
  if (logo == null) return const ReceiptLogoPick.none();
  if (logo.columns != columns) return const ReceiptLogoPick.fetch();
  try {
    final escpos = base64Decode(logo.escpos);
    final png = base64Decode(logo.png);
    if (escpos.isEmpty) return const ReceiptLogoPick.none();
    return ReceiptLogoPick.ready((
      escpos: escpos,
      png: png,
      width: logo.width,
      height: logo.height,
    ));
  } on FormatException {
    return const ReceiptLogoPick.none();
  }
}
