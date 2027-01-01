/*
 * Copyright (c) Portalnesia - All Rights Reserved
 * Unauthorized copying of this file, via any medium is strictly prohibited
 * Proprietary and confidential
 * Written by Putu Aditya <aditya@portalnesia.com>
 */

import 'dart:math' show max, min;

import 'package:freezed_annotation/freezed_annotation.dart';
import 'package:pn_types/src/pos.dart';

part 'pos_tender.freezed.dart';
part 'pos_tender.g.dart';

/// A method the till offers: the code a payment records (a built-in code, or the id of a
/// method the company added) and the name shown on its button.
///
/// The list comes from the company's payment methods, so no method is hardcoded here. Cash
/// stays the only method that gives change. JSON because the till keeps its last list on the
/// tablet for offline use (`PaymentMethodCacheStore`).
@freezed
abstract class TenderMethodOption with _$TenderMethodOption {
  const factory TenderMethodOption({
    required String code,
    required String name,
  }) = _TenderMethodOption;

  factory TenderMethodOption.fromJson(Map<String, dynamic> json) =>
      _$TenderMethodOptionFromJson(json);
}

const _cashCode = 'CASH';

/// Whether [method], a code as recorded, is cash. Only `CASH` is: a method the company added
/// (its code is a ULID) never gives change.
bool isCashTender(String method) => method == _cashCode;

/// The method a fresh payment starts on: cash when the till offers it (most sales are paid
/// exactly in cash), otherwise the first method of the list.
String firstTenderMethod(List<TenderMethodOption> options) {
  if (options.any((o) => o.code == _cashCode)) return _cashCode;
  return options.firstOrNull?.code ?? _cashCode;
}

/// The method an added payment row starts on: the first non-cash method in list order, since
/// the first row is usually cash and the extra row covers the rest. A list of cash alone
/// repeats its first method.
String nextTenderMethod(List<TenderMethodOption> options) {
  final nonCash = options.where((o) => !isCashTender(o.code)).firstOrNull;
  return nonCash?.code ?? options.firstOrNull?.code ?? _cashCode;
}

/// A receipt's "cash tendered / change" line only makes sense when real cash actually
/// changed hands. sale.tendered_amount/change_amount are totals across every payment
/// method, so a pure KOMPLIMEN (or TRANSFER/EDC/QRIS-only) sale still carried a tendered
/// amount equal to the bill and a change of 0 — printing as if the customer had paid cash
/// for a free give-away.
///
/// Takes the codes rather than the payments: the shift report feeds it `sales_by_method`
/// keys, the receipt its payment rows.
bool hasCashTender(Iterable<String>? methods) =>
    (methods ?? const <String>[]).any(isCashTender);

/// A payment row the cashier is still editing.
@freezed
abstract class TenderDraft with _$TenderDraft {
  const factory TenderDraft({
    required String id,
    required String method,
    required num amount,
    String? reference,
  }) = _TenderDraft;
}

enum TenderProblem {
  insufficient,
  overpaidNonCash,
  emptyCart,
}

@freezed
abstract class TenderSummary with _$TenderSummary {
  const factory TenderSummary({
    required num paid,
    required num remaining,
    required num change,
  }) = _TenderSummary;
}

TenderSummary tenderSummary(List<TenderDraft> tenders, num grandTotal) {
  num paid = 0;
  for (final t in tenders) {
    paid += t.amount.isFinite ? t.amount : 0;
  }
  return TenderSummary(
    paid: paid,
    remaining: max(0, grandTotal - paid),
    change: max(0, paid - grandTotal),
  );
}

/// Either the payload the API takes, or the reason it cannot be built.
///
/// A `sealed class`, not two nullable fields. The TypeScript source is a discriminated
/// union `{ tenders } | { problem }`; translating that into two nullable fields would
/// let a caller write `result.tenders!` on the failure branch and crash on the money
/// path. The compiler now forces both branches to be handled, and there is no `!`.
///
/// `.claude/rules/patterns.md` §2a.3.
@freezed
sealed class TenderBuildResult with _$TenderBuildResult {
  const factory TenderBuildResult.ok(List<POSTenderDTO> tenders) =
      TenderBuildOk;
  const factory TenderBuildResult.failed(TenderProblem problem) =
      TenderBuildFailed;
}

/// Turns the payment rows into the payload the API takes, or names why it cannot.
///
/// Same rules the service enforces, so the button disables instead of the cashier
/// discovering the rejection after pressing it:
///   - the tenders together have to cover the bill
///   - change is only ever handed back from the drawer, so the overpayment must be
///     covered by the cash rows; a transfer above the bill is an unallocated receipt
///     this flow does not create
///
/// The account each tender lands in is deliberately absent: it comes from the POS
/// preferences, set once by whoever keeps the books. A cashier cannot be expected to pick
/// a chart-of-accounts entry, and a wrong one is a bookkeeping error nobody notices until
/// reconciliation.
TenderBuildResult buildPOSTenders(List<TenderDraft> tenders, num grandTotal) {
  if (grandTotal <= 0)
    return const TenderBuildResult.failed(TenderProblem.emptyCart);

  // A row the cashier added but left at zero is not a payment; the server rejects
  // amount <= 0 outright.
  final filled =
      tenders.where((t) => t.amount.isFinite && t.amount > 0).toList();
  final summary = tenderSummary(filled, grandTotal);
  if (summary.paid < grandTotal) {
    return const TenderBuildResult.failed(TenderProblem.insufficient);
  }

  num cashPaid = 0;
  for (final t in filled) {
    if (isCashTender(t.method)) cashPaid += t.amount;
  }
  if (summary.change > cashPaid) {
    return const TenderBuildResult.failed(TenderProblem.overpaidNonCash);
  }

  return TenderBuildResult.ok([
    for (final t in filled)
      POSTenderDTO(
        method: t.method,
        amount: t.amount,
        // `trim() || undefined` in the source: a whitespace-only reference is absent,
        // not an empty string.
        reference: _normalizeReference(t.reference),
      ),
  ]);
}

/// Trims a reference, or drops it when there is nothing left.
///
/// Written without `!` on purpose: `.claude/rules/security.md` §2 forbids null
/// assertions on the money path, and "the reference is null" is a normal state here.
String? _normalizeReference(String? reference) {
  final trimmed = reference?.trim();
  if (trimmed == null || trimmed.isEmpty) return null;
  return trimmed;
}

/// The payments as the server books them: the change comes off the cash rows in order, and a row it
/// uses up is not booked. What is sent to the server stays [tenders] as the cashier took them.
///
/// Ported from `settledTenders` in `pos-tender.ts`.
List<POSTenderDTO> settledTenders(List<POSTenderDTO> tenders, num grandTotal) {
  var change = -_tenderUnits(grandTotal);
  for (final t in tenders) {
    change += _tenderUnits(t.amount);
  }
  final settled = <POSTenderDTO>[];
  for (final t in tenders) {
    var units = _tenderUnits(t.amount);
    if (isCashTender(t.method) && change > 0) {
      final returned = min(units, change);
      units -= returned;
      change -= returned;
    }
    if (units > 0) settled.add(t.copyWith(amount: units / 10000));
  }
  return settled;
}

/// [amount] in ten-thousandths, the scale the server splits payments at, so the rows carry its
/// exact amounts.
int _tenderUnits(num amount) =>
    amount.isFinite ? (amount * 10000 + 0.5).floor() : 0;

/// Change is only ever handed back from the drawer.
num tenderChange(List<TenderDraft> tenders, num grandTotal) =>
    tenderSummary(tenders, grandTotal).change;

/// Shared by the outlet-level override form and the company-wide POS settings page —
/// both store one COA id per non-cash tender method and need identical set/clear
/// behavior: an empty accountId clears the override back to "use company default"
/// rather than storing an empty string.
Map<String, String> setTenderMethodAccount(
  Map<String, String>? current,
  String method,
  String accountId,
) {
  final next = {...?current};
  if (accountId.isNotEmpty) {
    next[method] = accountId;
  } else {
    next.remove(method);
  }
  return next;
}
