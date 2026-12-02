/*
 * Copyright (c) Portalnesia - All Rights Reserved
 * Unauthorized copying of this file, via any medium is strictly prohibited
 * Proprietary and confidential
 * Written by Putu Aditya <aditya@portalnesia.com>
 */

import 'pos_cart.dart';
import 'pos_hold.dart';

/// Longest memo a merged basket may carry.
///
/// Two memos joined as `target / source` can outgrow what the cashier ever typed, and the memo is
/// sent as `notes` of the checkout. The monorepo's `POSCheckoutDTO.notes` carries no length
/// validation (the column is `text`), so this is the till's own ceiling rather than the server's:
/// long enough that no real memo is cut, short enough that a basket merged many times cannot grow
/// without bound. The web twin (`pos-merge.ts`) has to use the same figure.
const int maxMergedMemoLength = 500;

bool _hasFlatDiscount(CartLine line) => (line.discountAmount ?? 0) > 0;

/// Whether [b] can be added into [a] as one more of the same row (`plan/gabung-nota` K4).
///
/// Same product **and** unit, no note on either, no flat discount on either, and the same percent
/// discount. A noted line is a specific order and a flat discount belongs to one row's quantity
/// (dividing it back out later would invent or lose rupiah), so neither is ever folded.
bool canFoldLines(CartLine a, CartLine b) =>
    a.product.id == b.product.id &&
    a.product.unitId == b.product.unitId &&
    a.note == null &&
    b.note == null &&
    !_hasFlatDiscount(a) &&
    !_hasFlatDiscount(b) &&
    (a.discountPercent ?? 0) == (b.discountPercent ?? 0);

/// Adds [incoming] to [target]: rows that fold ([canFoldLines]) have their quantities added into
/// the row already there; any other line is appended with a fresh id.
///
/// Order: the target's rows first, then the new ones in the order of the source. A line that folds
/// keeps the target's id. The fresh id for the rest matters: two baskets each hold a `line_1`, and
/// putting both in one cart would otherwise give two rows one id. Neither input is changed.
List<CartLine> mergeLines(List<CartLine> target, List<CartLine> incoming) {
  final merged = [...target];
  for (final line in incoming) {
    final at = merged.indexWhere((m) => canFoldLines(m, line));
    if (at == -1) {
      merged.add(line.copyWith(id: newLineId()));
    } else {
      merged[at] = merged[at].copyWith(qty: merged[at].qty + line.qty);
    }
  }
  return merged;
}

/// What merging the header of one basket into another came to.
class MergedHeader {
  const MergedHeader({
    required this.header,
    required this.droppedDiscount,
    required this.customerReplaced,
  });

  /// The target with its empty fields filled in from the source. Its lines and label are the
  /// target's, untouched: the caller sets the merged lines.
  final HeldOrderDraft header;

  /// The source's bill discount, which is not carried over (the target's is used). Empty when the
  /// source had none. The confirmation names it, so the cashier is not surprised by a lower
  /// discount.
  final BillDiscount droppedDiscount;

  /// The source had a customer and the target had another one: the source's is gone from the
  /// merged basket.
  final bool customerReplaced;
}

String? _filled(String? value) {
  final trimmed = (value ?? '').trim();
  return trimmed.isEmpty ? null : trimmed;
}

/// Merges the header of [source] into [target] (`plan/gabung-nota` K2, K3).
///
/// The merged basket is the target's. A field the target left empty (customer, table, queue
/// number) is filled from the source; one it already has is kept. The memo is the one field both
/// can fill: when they differ it becomes `target / source`, cut to [maxMergedMemoLength]. The bill
/// discount is the target's and the source's is reported in [MergedHeader.droppedDiscount].
MergedHeader mergeHeldHeader(HeldOrderDraft target, HeldOrder source) {
  final targetCustomer = _filled(target.customerId);
  final sourceCustomer = _filled(source.customerId);

  final targetMemo = _filled(target.customerMemo);
  final sourceMemo = _filled(source.customerMemo);
  String? memo;
  if (targetMemo == null) {
    memo = sourceMemo;
  } else if (sourceMemo == null || sourceMemo == targetMemo) {
    memo = targetMemo;
  } else {
    memo = '$targetMemo / $sourceMemo';
    if (memo.length > maxMergedMemoLength) {
      memo = memo.substring(0, maxMergedMemoLength);
    }
  }

  return MergedHeader(
    header: target.copyWith(
      customerId: targetCustomer ?? sourceCustomer,
      customerMemo: memo,
      tableNumber: _filled(target.tableNumber) ?? _filled(source.tableNumber),
      queueNumber: _filled(target.queueNumber) ?? _filled(source.queueNumber),
    ),
    droppedDiscount: heldBillDiscount(source),
    customerReplaced: sourceCustomer != null &&
        targetCustomer != null &&
        sourceCustomer != targetCustomer,
  );
}
