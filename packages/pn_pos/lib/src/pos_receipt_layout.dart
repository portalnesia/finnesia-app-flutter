/*
 * Copyright (c) Portalnesia - All Rights Reserved
 * Unauthorized copying of this file, via any medium is strictly prohibited
 * Proprietary and confidential
 * Written by Putu Aditya <aditya@portalnesia.com>
 */

/// The receipt layouts of a company: which one a receipt uses, and what its rows say for a sale.
///
/// Ported from `packages/shared/src/pos/receipt-layout.ts` in `finnesia-monorepo`;
/// `test/fixtures/receipt-layout-cases.json` is that package's file, so both tills are held to the
/// same rows.
library;

import 'package:pn_types/src/pos.dart';

import 'js_compat.dart';
import 'pos_receipt.dart';

/// The layout of a receipt: the one naming its outlet, else its branch, else the one for every
/// place. The first in the list wins a tie. Null is the standard receipt.
POSReceiptLayout? pickReceiptLayout(
  List<POSReceiptLayout> layouts, {
  required String? outletId,
  required String? branchId,
}) {
  final outlet = orAbsent(outletId);
  final branch = orAbsent(branchId);
  return layouts.where((l) => l.outletIds.contains(outlet)).firstOrNull ??
      layouts.where((l) => l.branchIds.contains(branch)).firstOrNull ??
      layouts
          .where((l) => l.outletIds.isEmpty && l.branchIds.isEmpty)
          .firstOrNull;
}

/// A layout with what the sale knows and the standard receipt does not print. Everything else a
/// row may name is already on the slip.
typedef ReceiptLayoutUse = ({
  POSReceiptLayout layout,

  /// The recorded number; null for a sale not sent yet and for an unpaid bill.
  String? number,
  String? customerName,
  String? channelName,
  String? note,

  /// The salesperson of the whole bill, named when no line has one.
  String? salesName,
});

/// The company's choice of the names under the title, and its name as far as the tablet knows it.
typedef ReceiptNameUse = ({POSReceiptNameMode mode, String? companyName});

/// The names printed under the title, the company's above the outlet's; null is not printed.
typedef ReceiptNames = ({String? company, String? outlet});

/// [layout]'s own choice, else the [general] one, else the outlet. A company not known yet prints
/// the outlet, and the same name twice is one line, as the company writes it. The outlet is left
/// as it came.
ReceiptNames receiptNames(
  POSReceiptLayout? layout,
  ReceiptNameUse? general, {
  required String? outletName,
}) {
  if (layout?.hidden.contains(POSReceiptPart.outlet) ?? false) {
    return (company: null, outlet: null);
  }
  final company = orAbsent(general?.companyName?.trim());
  final outlet = orAbsent(outletName);
  final mode = layout?.nameMode ?? general?.mode ?? POSReceiptNameMode.outlet;
  if (company == null || mode == POSReceiptNameMode.outlet) {
    return (company: null, outlet: outlet);
  }
  final same = outlet?.trim().toLowerCase() == company.toLowerCase();
  return (
    company: company,
    outlet: mode == POSReceiptNameMode.company || same ? null : outlet,
  );
}

/// What the slip prints of the sale by itself, which a row may name as well.
typedef ReceiptSlipFacts = ({
  String? outletName,
  String? cashierName,
  String? tableNumber,
  String? queueNumber,

  /// As the slip prints it.
  String date,
  InvoiceItems? items,
});

/// A row with its placeholders filled.
typedef ReceiptLayoutRow = ({String text, POSReceiptAlign align, bool bold});

/// A layout worked out for one sale. The standard receipt is one that hides and adds nothing.
class ReceiptContent {
  const ReceiptContent._(this._layout, this._items, this.top, this.bottom);

  final POSReceiptLayout? _layout;
  final InvoiceItems? _items;
  final List<ReceiptLayoutRow> top;
  final List<ReceiptLayoutRow> bottom;

  bool hides(POSReceiptPart part) => _layout?.hidden.contains(part) ?? false;

  /// [value], or null when the layout hides the part it belongs to.
  String? shown(POSReceiptPart part, String? value) =>
      hides(part) ? null : value;

  /// The rows under the item of this line id. The receipt asks for none under an add-on.
  List<ReceiptLayoutRow> under(String lineId) {
    final layout = _layout;
    final item = _items?.soldLine(lineId);
    if (layout == null || item == null) return const [];
    return _rows(layout, POSReceiptSlot.item, {
      'sales': item.sales?.name,
      'sku': item.product?.sku,
      'category': item.product?.category?.name,
    });
  }
}

ReceiptContent receiptContent(ReceiptLayoutUse? use, ReceiptSlipFacts slip) {
  if (use == null) return const ReceiptContent._(null, null, [], []);
  final names = {
    for (final item in slip.items?.soldLines ?? const <SalesInvoiceItem>[])
      if (orAbsent(item.sales?.name?.trim()) case final name?) name,
  };
  final values = {
    'sales': names.isEmpty ? use.salesName : names.join(', '),
    'customer': use.customerName,
    'cashier': slip.cashierName,
    'outlet': slip.outletName,
    'number': use.number,
    'date': slip.date,
    'table': slip.tableNumber,
    'queue': slip.queueNumber,
    'channel': use.channelName,
    'note': use.note,
  };
  return ReceiptContent._(
    use.layout,
    slip.items,
    _rows(use.layout, POSReceiptSlot.top, values),
    _rows(use.layout, POSReceiptSlot.bottom, values),
  );
}

List<ReceiptLayoutRow> _rows(
  POSReceiptLayout layout,
  POSReceiptSlot slot,
  Map<String, String?> values,
) =>
    [
      for (final row in layout.rows)
        if (row.slot == slot)
          if (_fill(row.text, values) case final text?)
            (
              text: text,
              align: slot == POSReceiptSlot.item
                  ? POSReceiptAlign.left
                  : row.align,
              bold: row.bold,
            ),
    ];

// Any other use of braces is ordinary text.
final _placeholder = RegExp(r'\{([a-z_]+)\}');

/// [text] with the placeholders that are keys of [values] filled, or null when it names some and
/// none of them has a value.
String? _fill(String text, Map<String, String?> values) {
  var named = false;
  var filled = false;
  final result = text.replaceAllMapped(_placeholder, (match) {
    final name = match[1];
    if (!values.containsKey(name)) return match[0] ?? '';
    named = true;
    final value = values[name]?.trim() ?? '';
    if (value.isNotEmpty) filled = true;
    return value;
  });
  return named && !filled ? null : result;
}
