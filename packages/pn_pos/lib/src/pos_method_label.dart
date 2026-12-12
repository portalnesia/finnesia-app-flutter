/*
 * Copyright (c) Portalnesia - All Rights Reserved
 * Unauthorized copying of this file, via any medium is strictly prohibited
 * Proprietary and confidential
 * Written by Putu Aditya <aditya@portalnesia.com>
 */

/// What a payment method is called on the till, and which methods the till offers.
///
/// Ported from `finnesia-monorepo/apps/web/src/lib/pos-method-label.ts`. Pure: the
/// translation of a built-in code comes in as [builtinLabel] from the caller, so this stays
/// free of Flutter and of any language context (`.claude/rules/style.md` §7).
library;

import 'package:pn_types/src/master_data.dart';

import 'pos_tender.dart';

// Codes that have a translation of their own (the `posTenderMethod<CODE>` keys). GIRO stays:
// a shift or a sale recorded before it was taken off the till can still carry it.
const _builtinCodes = ['CASH', 'TRANSFER', 'EDC', 'QRIS', 'GIRO', 'KOMPLIMEN'];

// The till's list before methods became the company's own. Only used when no list was ever
// loaded on this device (first start without a connection): the server still takes these codes.
const _legacyTillCodes = ['CASH', 'TRANSFER', 'EDC', 'QRIS', 'KOMPLIMEN'];

/// One label for a payment method on every till screen: the name the server sent, else the
/// translation of a built-in code, else the stored list, else the code as it is.
///
/// [knownNames] is code to name from the last stored method list; it names a method the
/// company added on a sale made on this device that has not come back from the server yet.
String posMethodLabel(
  String code,
  String? name, {
  required String Function(String code) builtinLabel,
  Map<String, String> knownNames = const {},
}) {
  final given = name?.trim() ?? '';
  if (given.isNotEmpty) return given;
  if (_builtinCodes.contains(code)) return builtinLabel(code);
  final known = knownNames[code]?.trim() ?? '';
  if (known.isNotEmpty) return known;
  return code;
}

/// Code to name, for [posMethodLabel]'s `knownNames`.
Map<String, String> methodNamesOf(List<TenderMethodOption> options) => {
      for (final o in options) o.code: o.name,
    };

/// The five methods the till offered before the list became the company's, labelled by
/// [builtinLabel].
List<TenderMethodOption> builtinTenderOptions(
  String Function(String code) builtinLabel,
) =>
    [
      for (final code in _legacyTillCodes)
        TenderMethodOption(code: code, name: builtinLabel(code)),
    ];

/// The buttons of the till: active methods ticked for the till, in the owner's order.
///
/// The server already filters (`show_in=pos&active_only=true`); this keeps a stale or
/// unfiltered answer from putting a switched-off method on the till. The sort is stable on
/// purpose: `Array.prototype.sort` is in the source, Dart's `List.sort` is not, and two
/// methods with the same order must not swap places between loads.
List<TenderMethodOption> tillMethodOptions(List<PaymentMethod> methods) {
  final shown = [
    for (final (index, m) in methods.indexed)
      if (m.isActive && m.showInPos) (index: index, method: m),
  ];
  shown.sort((a, b) {
    final byOrder = a.method.sortOrder.compareTo(b.method.sortOrder);
    return byOrder != 0 ? byOrder : a.index.compareTo(b.index);
  });
  return [
    for (final s in shown)
      TenderMethodOption(code: s.method.code, name: s.method.name),
  ];
}
