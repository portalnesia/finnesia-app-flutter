/*
 * Copyright (c) Portalnesia - All Rights Reserved
 * Unauthorized copying of this file, via any medium is strictly prohibited
 * Proprietary and confidential
 * Written by Putu Aditya <aditya@portalnesia.com>
 */

// The numbers the server dropped from a sale sent from the offline queue. The money was taken and
// the goods left the shop, so the server takes the sale without a number it cannot take (sold
// elsewhere, not in the warehouse) and names it in `serial_warnings`. The cashier has to see which
// numbers went, on the queue screen and in the sales history, until they dismiss it.
//
// The web keeps such a sale in its queue as `warned` (`pos-offline-queue.ts`
// `markSentWithWarnings`, `serialWarningsBySale`). The till keeps it in a store of its own
// (`SerialWarningStore`, table `pos_serial_warnings`), so the money queue and its counters are not
// touched. The same entry keeps why a queued sale was taken without its activity item
// (`activity_link_warning`, a toast on the web), so one sale has one card to dismiss. The reason
// words are `reasonKey` of `pos-serial-warnings.tsx`.

// ignore_for_file: invalid_annotation_target (freezed reads json_serializable's options from the factory constructor, which is the pattern its docs prescribe)

import 'package:freezed_annotation/freezed_annotation.dart';
import 'package:pn_types/src/pos.dart';
import 'package:pn_types/src/pos_serial.dart';

import 'js_compat.dart' show orAbsent;
import 'pos_pending_sale.dart';

part 'pos_serial_warning.freezed.dart';
part 'pos_serial_warning.g.dart';

/// A queued sale the server posted with something dropped: numbers ([warnings]), the link to its
/// activity item ([activityLinkWarning]), or both.
///
/// One per sale ([companyId], [clientRef]): a replay of the same `client_ref` answers the same
/// warnings, and storing it again replaces it.
@freezed
abstract class SerialWarningEntry with _$SerialWarningEntry {
  @JsonSerializable(explicitToJson: true)
  const factory SerialWarningEntry({
    @JsonKey(name: 'company_id') required String companyId,
    @JsonKey(name: 'client_ref') required String clientRef,

    /// The posted sale, as the server answered it; null when the answer did not name it.
    @JsonKey(name: 'sale_id') String? saleId,
    @JsonKey(name: 'sale_number') String? saleNumber,

    /// When the money was taken (the queued sale's `paid_at`).
    @JsonKey(name: 'paid_at') required String paidAt,

    /// The goods' name of each item, in item order: a warning names its line by place.
    @JsonKey(name: 'item_names') @Default(<String>[]) List<String> itemNames,

    /// Empty when only the activity link was dropped.
    required List<POSSerialWarning> warnings,

    /// The error key of the activity link the server did not make; null when it made it or there
    /// was none to make.
    @JsonKey(name: 'activity_link_warning') String? activityLinkWarning,
  }) = _SerialWarningEntry;

  factory SerialWarningEntry.fromJson(Map<String, dynamic> json) =>
      _$SerialWarningEntryFromJson(json);
}

/// Why the server dropped a number, as the cashier reads it. The words are the caller's
/// (`serialReasonNotAvailable`, `serialReasonFeatureOff`, `serialReasonDuplicate`,
/// `serialReasonOther`).
enum SerialWarningReason { notAvailable, featureOff, duplicate, other }

/// The reason of a warning, from its error code.
SerialWarningReason serialWarningReason(String code) => switch (code) {
      'serial_not_available' ||
      'serial_not_available_last' ||
      'serial_insufficient' ||
      'serial_in_transit' =>
        SerialWarningReason.notAvailable,
      'serial_feature_off' => SerialWarningReason.featureOff,
      'serial_duplicate_in_document' => SerialWarningReason.duplicate,
      _ => SerialWarningReason.other,
    };

/// The goods a warning is about, by its 1-based line; null when the line or its name is not known
/// (the row then reads `serialWarningLine`).
String? serialWarningItemName(SerialWarningEntry entry, POSSerialWarning w) {
  final at = w.lineNo - 1;
  if (at < 0 || at >= entry.itemNames.length) return null;
  final name = entry.itemNames[at];
  return name.isEmpty ? null : name;
}

/// The sales posted with dropped numbers, by sale id, for the sales history. A sale that only lost
/// its activity link has no number to name there.
Map<String, SerialWarningEntry> serialWarningsBySale(
  List<SerialWarningEntry> entries,
) =>
    {
      for (final e in entries)
        if (e.warnings.isNotEmpty)
          if (e.saleId case final id? when id.isNotEmpty) id: e,
    };

/// The entry to keep for a queued [sale] the server answered with [posted]; null when nothing was
/// dropped (the sale simply leaves the queue).
SerialWarningEntry? serialWarningEntryOf(PendingSale sale, POSSale? posted) {
  final warnings = posted?.serialWarnings ?? const <POSSerialWarning>[];
  final activityLinkWarning = orAbsent(posted?.activityLinkWarning);
  if (warnings.isEmpty && activityLinkWarning == null) return null;
  return SerialWarningEntry(
    companyId: sale.companyId,
    clientRef: sale.clientRef,
    saleId: posted?.id,
    saleNumber: posted?.number,
    paidAt: sale.paidAt,
    // The receipt's goods are the payload's lines, in the same order.
    itemNames: [
      for (final item in sale.receipt.items)
        item.product?.name ?? item.description ?? '',
    ],
    warnings: warnings,
    activityLinkWarning: activityLinkWarning,
  );
}
