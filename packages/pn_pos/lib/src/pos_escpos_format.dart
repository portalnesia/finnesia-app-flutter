/*
 * Copyright (c) Portalnesia - All Rights Reserved
 * Unauthorized copying of this file, via any medium is strictly prohibited
 * Proprietary and confidential
 * Written by Putu Aditya <aditya@portalnesia.com>
 */

/// Render-to-command: the ESC/POS equivalent of the customer receipt, the kitchen/bar
/// category ticket, and the shift closing report.
///
/// Ported from `apps/web/src/lib/pos-escpos-format.ts` in `finnesia-monorepo`.
///
/// Same data ([posReceiptLines], [PrintableLine], the shift summary), same content, but
/// built into raw printer bytes instead of JSX. Labels arrive **pre-translated** — the
/// caller already has a translation function, so these stay pure functions with no
/// language context, exactly as `.claude/rules/style.md` §7.1 requires. That is also what
/// makes them testable with `dart test` and no device.
///
/// ## Why the inputs are named parameters rather than ported types
///
/// The source takes `POSSale` and `ShiftSummaryResponse` — forty-odd fields each, most of
/// them loaded by a relation this formatter never reads. Dart has no structural typing, so
/// each entry point asks for the fields it actually uses ([ReceiptSale],
/// [ShiftReportSummary]) instead of forcing a caller to build a whole wire type to print
/// one ticket. Same reasoning as `hasCashTender` and `openShiftNotice`
/// (`.claude/rules/patterns.md` §2.1). It also means the API layer can declare the real
/// wire types once, in one place, without this module owning a thinner second copy of them.
///
/// ## Payment methods are codes, named by the caller
///
/// A method is the code as recorded: a built-in code, the id of a method the company added,
/// or a `GIRO` from before 2026-09-09. `labels.tenderMethod` and `labels.paidByMethod` get
/// the code and, when the server resolved one, its name (`method_name`, `method_names`);
/// the caller decides the label (`posMethodLabel`), so this module stays free of any
/// language context.
library;

import 'dart:typed_data';

import 'package:pn_types/src/addon.dart';
import 'package:pn_types/src/pos.dart';
import 'package:pn_types/src/pos_promotion.dart';

import 'datetime.dart';
import 'escpos.dart';
import 'format.dart';
import 'js_compat.dart';
import 'pos_print_category.dart';
import 'pos_receipt.dart';
import 'pos_receipt_layout.dart';
import 'pos_tender.dart';
import 'tax_presentation.dart';

/// Blank lines fed after a manual-tear ticket so its last row clears the tear bar.
///
/// Six LFs at the default 1/6-inch line spacing is about 25 mm, past the tear bar of a 58 mm
/// portable printer with room to spare. The cashier can change it in the printer settings
/// when a printer's tear bar sits further from the head.
const defaultTearFeedLines = 6;

/// Blank lines fed before a manual-tear ticket, so the title does not start on the torn edge.
const _topPaddingLines = 2;

/// Manual-tear printers need a margin at the start and enough tail to reach the tear bar.
/// A printer with its own cutter supplies that margin after each cut, so it needs no padding.
///
/// Both margins are bare LFs, not ESC d n: see [cmdLineFeeds] for the printers that ignore it.
///
/// The receipt logo, when there is one, comes next: the server sends it as a complete command
/// (centring on, the picture, centring off), so it is pasted as it is, above the title. Without one
/// (null or empty) the ticket keeps the bytes it had before logos existed.
List<Uint8List> _ticketStart(bool autoCutter, Uint8List? logo) => [
      cmdInit(),
      if (!autoCutter) cmdLineFeeds(_topPaddingLines),
      if (logo != null && logo.isNotEmpty) logo,
    ];

/// Automatic cutters feed past their blade before a partial cut; manual-tear printers get
/// [tearFeedLines] of tail feed only and must not receive an ESC/POS cut command.
List<Uint8List> _ticketEnd(bool autoCutter, int tearFeedLines) =>
    autoCutter ? [cmdCut()] : [cmdLineFeeds(tearFeedLines)];

/// One payment row as a receipt or report reads it.
///
/// A record rather than a class: two fields, compared by value, never serialized.
/// `.claude/rules/patterns.md` §2a.2.
///
/// [methodName] is the name the server resolved for the payment; null for an older server and
/// for a sale not sent yet.
typedef PaymentLine = ({String method, String? methodName, num amount});

/// The sale fields the customer receipt prints.
///
/// [createdAt] and [transactionDate] are both nullable because the source's chain is
/// `sale.created_at || sale.transaction_date`: the first one that is non-empty wins, and
/// if neither is, the date row prints the `-` that [formatDateTime] gives for an empty
/// value. See [formatReceiptEscPos].
///
/// [invoiceItems] is `sale.invoice?.items`; pass `null` or an empty list for a sale whose
/// invoice was not loaded. A sale from the list endpoint carries no invoice relation, and
/// the receipt must render its "no items" row rather than throw on the way to the printer.
typedef ReceiptSale = ({
  String number,
  String? createdAt,
  String? transactionDate,
  String? outletName,
  String? cashierName,
  String? tableNumber,
  String? queueNumber,
  num subtotal,
  num discountAmount,

  /// Set when the bill discount was a percentage; [discountAmount] is what it came to.
  num? discountPercent,
  num taxAmount,
  num grandTotal,
  num tenderedAmount,
  num changeAmount,

  /// The **wire** value, not [POSSaleStatus]. The comparison below goes through
  /// `POSSaleStatus.voided.wire`, so the string is still written down once — but a status
  /// this client does not recognise must print as itself rather than be rejected by a
  /// parse that has no fallback. [POSSaleStatus.tryParse] is the door for callers that
  /// need to branch on it.
  String status,
  InvoiceItems? invoiceItems,

  /// The tax side of the same lines ([taxPresentationItemOf] of `sale.invoice?.items`): which
  /// part of [taxAmount] is already inside the printed prices. Null for a sale whose invoice
  /// was not loaded, which prints the whole [taxAmount] as added, as before.
  List<TaxPresentationItem>? taxItems,
  List<PaymentLine>? payments,

  /// The invoice's stored total of the transaction promotions; null on a sale without them.
  /// Part of [discountAmount], which [posReceiptBill] splits again.
  num? promotionDiscountAmount,

  /// The invoice's transaction promotions, printed by name above the cashier's bill discount.
  List<SalesInvoicePromotion>? promotions,
});

/// Every translated string the customer receipt needs.
///
/// Passed in rather than looked up, so this module stays a pure function with no language
/// context (`.claude/rules/style.md` §7.1). [tenderMethod] and [paidByMethod] are
/// functions because the caller's translation needs the method name as an argument.
class ReceiptEscPosLabels {
  const ReceiptEscPosLabels({
    required this.title,
    required this.cashier,
    required this.tableNumber,
    required this.queueNumber,
    required this.discount,
    required this.subtotal,
    required this.tax,
    required this.paymentMethodLabel,
    required this.paymentTotal,
    required this.cashTendered,
    required this.change,
    required this.voided,
    required this.noItems,
    required this.tenderMethod,
    required this.paidByMethod,
    required this.taxIncludedNote,
    required this.note,
    required this.discountPercent,
    required this.discountDetail,
    required this.initialDiscount,
    required this.finnesiaBranding,
    this.serial,
  });

  final String title;
  final String cashier;
  final String tableNumber;
  final String queueNumber;
  final String discount;
  final String subtotal;
  final String tax;
  final String paymentMethodLabel;
  final String paymentTotal;
  final String cashTendered;
  final String change;
  final String voided;
  final String noItems;

  /// The method's label from its code and the name the server resolved, if any.
  final String Function(String method, String? name) tenderMethod;
  final String Function(String method, String? name) paidByMethod;

  /// The row for the tax already inside tax-inclusive prices ("Termasuk PPN"), printed with
  /// its amount instead of a "Pajak" row that would read as charged on top.
  final String taxIncludedNote;

  /// Prefix of a line note, printed as "  Catatan: ..." under the item name.
  final String note;

  /// Bill discount row when a percentage was used, e.g. "Diskon (10%)".
  final String Function(String percent) discountPercent;

  /// Line discount row when the line carries a tiered discount, e.g. "Diskon (10% + 5%)".
  /// [detail] is already in words; never the formula syntax.
  final String Function(String detail) discountDetail;

  /// The starting discount under a line, by where it came from: [source] customer, product or
  /// adjustment ([label] is then the sales category's name), null for a source this build does
  /// not know; [value] the discount in words ("5%", "5% + 2%").
  final String Function(
    POSInitialDiscountSource? source,
    String label,
    String value,
  ) initialDiscount;
  final String finnesiaBranding;

  /// Prefixes of the serial and production number rows under a line ("SN", "No. Produksi",
  /// "ED", and "Komponen" over a bundle component's numbers). Without them the numbers are not
  /// printed.
  final ReceiptSerialLabels? serial;
}

/// The words for one discount under a receipt line; shared by the paper and the screen receipt.
String receiptDiscountRowLabel(
  ReceiptDiscountRow row,
  ReceiptEscPosLabels labels,
) =>
    switch (row) {
      ReceiptPromotionRow(:final name) => name,
      ReceiptInitialDiscountRow(:final source, :final label, :final text) =>
        labels.initialDiscount(source, label, text),
      ReceiptManualDiscountRow(:final percent) =>
        percent == null ? labels.discount : labels.discountPercent(percent),
    };

/// A name and an amount on one row; a name too long for it is wrapped above the amount instead
/// of cut, so the customer still reads which discount it was.
List<Uint8List> _labelledAmount(
  String label,
  String amount,
  int columns, [
  String indent = '',
]) {
  if (indent.length + label.length + 1 + amount.length <= columns) {
    return [cmdLineColumns('$indent$label', amount, columns)];
  }
  return [
    ...cmdTextWrapped(label, columns, indent),
    cmdLineColumns('', amount, columns)
  ];
}

/// The single discount row of an old-style line, with its tiered discount in words when it has
/// one. A cut formula would state the wrong discount, so one that does not fit goes under the
/// plain row, wrapped.
List<Uint8List> _lineDiscountRows(
  ReceiptLine line,
  ReceiptEscPosLabels labels,
  int columns,
  String indent,
) {
  final amount = '-${formatCurrency(line.discount)}';
  final detail = line.discountDetail;
  final label =
      detail == null ? labels.discount : labels.discountDetail(detail);
  if (indent.length + label.length + 1 + amount.length <= columns) {
    return [cmdLineColumns('$indent$label', amount, columns)];
  }
  return [
    cmdLineColumns('$indent${labels.discount}', amount, columns),
    ...cmdTextWrapped(label, columns, '$indent  '),
  ];
}

/// "2 Dus x Rp 110.000" and the total. A long unit name puts the total on a row of its own, so
/// neither amount is ever cut.
List<Uint8List> _quantityPriceRows(
  num quantity,
  String? unit,
  num price,
  num total,
  int columns, [
  String indent = '',
]) {
  final left = '${countWithUnit(quantity, unit)} x ${formatCurrency(price)}';
  final amount = formatCurrency(total);
  return unit == null
      ? [cmdLineColumns('$indent$left', amount, columns)]
      : _labelledAmount(left, amount, columns, indent);
}

/// Quantity and price of a line with every discount on it. An add-on prints the same rows, under
/// its menu by [indent].
///
/// Quantity x price, not the line total: the discounts under it would otherwise come off a
/// figure they were already taken from, and its tax would show again in the totals.
List<Uint8List> _lineAmountRows(
  ReceiptLine line,
  ReceiptEscPosLabels labels,
  int columns, [
  String indent = '',
]) =>
    [
      ..._quantityPriceRows(
        line.quantity,
        line.unit,
        line.price,
        line.gross,
        columns,
        indent,
      ),
      for (final row in line.discountRows ?? const <ReceiptDiscountRow>[])
        if (row.amount > 0)
          ..._labelledAmount(
            receiptDiscountRowLabel(row, labels),
            '-${formatCurrency(row.amount)}',
            columns,
            indent,
          ),
      // `> 0`, not `>= 0`: a zero discount row is noise on every full-price line.
      if (line.discount > 0)
        ..._lineDiscountRows(line, labels, columns, indent),
    ];

// Under a menu: "  - " a text choice, "  + " an add-on, and the rest of either lined up under its
// name.
const _choicePrefix = '  - ';
const _addonPrefix = '  + ';
const _underAddon = '    ';

/// The text choices of a menu, on a slip and on a kitchen ticket alike. The quantity is per menu
/// and only told when it is more than one.
List<Uint8List> _choiceRows(List<MenuChoice> choices, int columns) => [
      for (final c in choices)
        ...cmdTextWrapped(
          c.quantity > 1 ? '${jsNumber(c.quantity)}x ${c.name}' : c.name,
          columns,
          _choicePrefix,
          _underAddon,
        ),
    ];

/// An add-on without an amount beside it: on a kitchen ticket, and a free one on a slip.
List<Uint8List> _countedAddonRows(String name, num quantity, int columns) =>
    cmdTextWrapped(
      '${jsNumber(quantity)}x $name',
      columns,
      _addonPrefix,
      _underAddon,
    );

List<Uint8List> _addonRows(
  ReceiptLine line,
  ReceiptEscPosLabels labels,
  int columns,
) =>
    line.price == 0
        ? _countedAddonRows(line.name, line.quantity, columns)
        : [
            ...cmdTextWrapped(line.name, columns, _addonPrefix, _underAddon),
            ..._lineAmountRows(line, labels, columns, _underAddon),
          ];

/// The centred, bold title of a customer slip, and the shop's [names] under it. Shared by the
/// receipt and the bill so the two open the same way. The outlet keeps the one row it always had;
/// only the company is wrapped.
List<Uint8List> _saleTitleRows(String title, ReceiptNames names, int columns) =>
    [
      cmdAlign(EscPosAlign.center),
      cmdBold(true),
      cmdText(title),
      cmdBold(false),
      if (names.company case final company?)
        ...cmdTextWrapped(company, columns),
      if (names.outlet case final outlet?) cmdText(outlet),
    ];

/// A row a receipt layout adds. It states its own alignment and ends unbolded; the caller puts the
/// alignment back.
List<Uint8List> _layoutRows(
  List<ReceiptLayoutRow> rows,
  int columns, [
  String indent = '',
]) =>
    [
      for (final row in rows) ...[
        cmdAlign(switch (row.align) {
          POSReceiptAlign.left => EscPosAlign.left,
          POSReceiptAlign.center => EscPosAlign.center,
          POSReceiptAlign.right => EscPosAlign.right,
        }),
        if (row.bold) cmdBold(true),
        ...cmdTextWrapped(row.text, columns, indent),
        if (row.bold) cmdBold(false),
      ],
    ];

/// The rows a layout adds above or below the goods, back at the left after them; nothing without
/// any, so the standard receipt keeps its bytes.
List<Uint8List> _layoutBlock(List<ReceiptLayoutRow> rows, int columns) => [
      if (rows.isNotEmpty) ...[
        ..._layoutRows(rows, columns),
        cmdAlign(EscPosAlign.left),
      ],
    ];

/// "Label: value", or nothing for a value that is absent or empty (the source's `if (value)`).
List<Uint8List> _namedRow(String label, String? value) => [
      if (value != null && value.isNotEmpty) cmdText('$label: $value'),
    ];

/// The cashier, the table and the queue number of a customer slip, without those the layout hides.
List<Uint8List> _whoRows(
  String? cashier,
  String? table,
  String? queue, {
  required ReceiptEscPosLabels labels,
  required ReceiptContent content,
}) =>
    [
      for (final (part, label, value) in [
        (POSReceiptPart.cashier, labels.cashier, cashier),
        (POSReceiptPart.table, labels.tableNumber, table),
        (POSReceiptPart.queue, labels.queueNumber, queue),
      ])
        ..._namedRow(label, content.shown(part, value)),
    ];

/// The goods of a customer slip: each line with its note, its quantity and price, and every
/// discount on it by name.
List<Uint8List> _saleLineRows(
  List<ReceiptLine> lines,
  ReceiptEscPosLabels labels,
  int columns,
  ReceiptContent content,
) {
  if (lines.isEmpty) return [cmdText(labels.noItems)];
  final ops = <Uint8List>[];
  for (final line in lines) {
    if (line.isAddon) {
      ops.addAll(_addonRows(line, labels, columns));
      continue;
    }
    ops.add(cmdText(line.name));
    final note = content.shown(POSReceiptPart.itemNote, line.note);
    if (note != null) {
      ops.addAll(cmdTextWrapped(note, columns, '  ${labels.note}: ', '  '));
    }
    // One row per number, after the note: the web receipt prints the same rows in the same
    // place, so both tills put out the same bytes.
    final serials = line.serials;
    final serialLabels = labels.serial;
    if (serials != null && serialLabels != null) {
      for (final row in receiptSerialRows(serials, serialLabels, columns)) {
        ops.add(cmdText(row));
      }
    }
    ops.addAll(_lineAmountRows(line, labels, columns));
    ops.addAll(_choiceRows(line.choices, columns));
    ops.addAll(_layoutRows(content.under(line.id), columns, '  '));
  }
  return ops;
}

/// The figures under the goods of a customer slip, from the subtotal down to the total.
typedef _SaleTotals = ({
  num subtotal,
  num discountAmount,
  num? discountPercent,
  num taxAmount,
  num grandTotal,
  List<TaxPresentationItem>? taxItems,
  num? promotionDiscountAmount,
  List<SalesInvoicePromotion>? promotions,
});

/// Subtotal (in the printed prices, [printedSubtotal]), the transaction promotions by name, the
/// cashier's bill discount, the tax and the bold total: the part of the receipt the bill prints
/// unchanged.
List<Uint8List> _saleTotalRows(
  _SaleTotals sale,
  ReceiptEscPosLabels labels,
  int columns,
) {
  final tax = taxInclusivePresentation(sale.taxItems, sale.taxAmount);
  final ops = <Uint8List>[
    cmdLineColumns(
      labels.subtotal,
      formatCurrency(printedSubtotal(sale.subtotal, tax)),
      columns,
    ),
  ];
  // Transaction promotions by name, then what is left of the discount: the cashier's own.
  final bill = posReceiptBill(
    discountAmount: sale.discountAmount,
    promotionDiscountAmount: sale.promotionDiscountAmount,
    promotions: sale.promotions,
  );
  for (final promo in bill.promotions) {
    if (promo.amount > 0) {
      ops.addAll(_labelledAmount(
          promo.name, '-${formatCurrency(promo.amount)}', columns));
    }
  }
  if (bill.manualDiscount > 0) {
    final percent = sale.discountPercent;
    // `percent` set and non-zero, as the source's truthiness test reads it.
    final discountLabel = percent != null && percent != 0
        ? labels.discountPercent(formatDiscountPercent(percent))
        : labels.discount;
    ops.add(cmdLineColumns(
        discountLabel, '-${formatCurrency(bill.manualDiscount)}', columns));
  }
  // Only the tax genuinely added to the printed prices gets a "Pajak" row; the tax already
  // inside a tax-inclusive price is reported as included, so it never reads as charged twice.
  if (tax.addedTax > 0) {
    ops.add(cmdLineColumns(labels.tax, formatCurrency(tax.addedTax), columns));
  }
  if (tax.hasIncludedTax) {
    ops.add(cmdLineColumns(
        labels.taxIncludedNote, formatCurrency(tax.includedTax), columns));
  }
  ops.add(cmdBold(true));
  ops.add(cmdLineColumns(
      labels.paymentTotal, formatCurrency(sale.grandTotal), columns));
  ops.add(cmdBold(false));
  return ops;
}

/// Builds the customer receipt.
///
/// [footerText] is the tenant's receipt footer, printed one line per `\n`. [showBranding]
/// adds the Finnesia line for tenants on a plan that shows it. [layout] is what the company adds
/// and hides at this place; without one the receipt is the standard one. [name] is which names stand
/// under the title ([receiptNames]); without it the outlet does.
///
/// ## The date chain
///
/// The source is `formatDateTime(sale.created_at || sale.transaction_date)`. JavaScript's
/// `||` treats `''` as absent, so an empty `created_at` falls through to the transaction
/// date; Dart's `??` only skips `null`. [firstNonEmpty] carries that semantic, and when
/// both are empty it yields `''` — which [formatDateTime] renders as `-`, matching the
/// source rather than throwing.
///
/// ## When the payment breakdown prints
///
/// A single payment has its method named in the header, so the body prints only the cash
/// tendered/change breakdown, and **only when that one method was cash**. A split sale has
/// no single method to name up top, so each payment gets its own "paid by <method>" row
/// with one shared change row at the end.
///
/// `tendered_amount`/`change_amount` total **every** payment method, not cash
/// specifically — printing them for a pure KOMPLIMEN (or transfer/EDC/QRIS-only) sale
/// reads as if the customer paid cash for what was actually free or settled
/// electronically. Hence the [hasCashTender] gate on both branches.
Uint8List formatReceiptEscPos(
  ReceiptSale sale,
  String fallbackProductName,
  ReceiptEscPosLabels labels, [
  String? footerText,
  bool? showBranding,
  int columns = 32,
  bool autoCutter = false,
  int tearFeedLines = defaultTearFeedLines,
  Uint8List? logo,
  ReceiptLayoutUse? layout,
  ReceiptNameUse? name,
]) {
  final payments = sale.payments ?? const <PaymentLine>[];
  final singleMethod = payments.length == 1;
  final date =
      formatDateTime(firstNonEmpty([sale.createdAt, sale.transactionDate]));
  final content = receiptContent(layout, (
    outletName: sale.outletName,
    cashierName: sale.cashierName,
    tableNumber: sale.tableNumber,
    queueNumber: sale.queueNumber,
    date: date,
    items: sale.invoiceItems,
  ));
  final ops = <Uint8List>[
    ..._ticketStart(autoCutter, logo),
    ..._saleTitleRows(
      labels.title,
      receiptNames(layout?.layout, name, outletName: sale.outletName),
      columns,
    ),
  ];
  ops.add(cmdText(sale.number));
  ops.add(cmdAlign(EscPosAlign.left));
  ops.add(cmdText(date));
  ops.addAll(_whoRows(sale.cashierName, sale.tableNumber, sale.queueNumber,
      labels: labels, content: content));
  if (singleMethod) {
    final first = payments.first;
    ops.add(cmdText(
      '${labels.paymentMethodLabel}: '
      '${labels.tenderMethod(first.method, first.methodName)}',
    ));
  }
  ops.addAll(_layoutBlock(content.top, columns));
  ops.add(cmdDivider(columns));
  ops.addAll(_saleLineRows(
    posReceiptLines(
      invoiceItems: sale.invoiceItems,
      fallbackName: fallbackProductName,
    ),
    labels,
    columns,
    content,
  ));
  ops.add(cmdDivider(columns));
  ops.addAll(_saleTotalRows(
    (
      subtotal: sale.subtotal,
      discountAmount: sale.discountAmount,
      discountPercent: sale.discountPercent,
      taxAmount: sale.taxAmount,
      grandTotal: sale.grandTotal,
      taxItems: sale.taxItems,
      promotionDiscountAmount: sale.promotionDiscountAmount,
      promotions: sale.promotions,
    ),
    labels,
    columns,
  ));
  ops.add(cmdText(''));

  final hasCash = hasCashTender(payments.map((p) => p.method));
  if (singleMethod) {
    if (hasCash) {
      ops.add(cmdLineColumns(
          labels.cashTendered, formatCurrency(sale.tenderedAmount), columns));
      ops.add(cmdBold(true));
      ops.add(cmdLineColumns(
          labels.change, formatCurrency(sale.changeAmount), columns));
      ops.add(cmdBold(false));
    }
  } else {
    for (final payment in payments) {
      ops.add(cmdLineColumns(
          labels.paidByMethod(payment.method, payment.methodName),
          formatCurrency(payment.amount),
          columns));
    }
    if (hasCash) {
      ops.add(cmdBold(true));
      ops.add(cmdLineColumns(
          labels.change, formatCurrency(sale.changeAmount), columns));
      ops.add(cmdBold(false));
    }
  }

  if (sale.status == POSSaleStatus.voided.wire) {
    ops.add(cmdAlign(EscPosAlign.center));
    ops.add(cmdBold(true));
    ops.add(cmdText(labels.voided));
    ops.add(cmdBold(false));
  }
  ops.addAll(_layoutBlock(content.bottom, columns));

  if (_hasFooter(footerText, showBranding)) {
    _addFooter(
      ops,
      footerText: footerText,
      showBranding: showBranding,
      brandingText: labels.finnesiaBranding,
    );
  }

  ops.addAll(_ticketEnd(autoCutter, tearFeedLines));
  return buildCommands(ops);
}

/// The fields the bill prints: a basket before it is paid (KONTRAK-POS-FLUTTER §12).
///
/// The receipt's figures without anything of a payment. A basket on the till has no number, no
/// payment and no status yet, so there are no such fields to leave empty by mistake. [printedAt]
/// is the device's clock when the cashier pressed print, RFC 3339; [customerName] is printed when
/// the till knows the name.
typedef BillSale = ({
  String printedAt,
  String? outletName,
  String? cashierName,
  String? customerName,
  String? tableNumber,
  String? queueNumber,
  num subtotal,
  num discountAmount,
  num? discountPercent,
  num taxAmount,
  num grandTotal,
  InvoiceItems? invoiceItems,
  List<TaxPresentationItem>? taxItems,
  num? promotionDiscountAmount,
  List<SalesInvoicePromotion>? promotions,
});

/// The bill's own words; every other row is worded as on the receipt ([receipt]).
class BillEscPosLabels {
  const BillEscPosLabels({
    required this.title,
    required this.customer,
    required this.receipt,
  });

  /// "TAGIHAN - BELUM DIBAYAR": the guest must not take it for a receipt.
  final String title;

  /// Prefix of the customer row, printed as "Pelanggan: ...".
  final String customer;
  final ReceiptEscPosLabels receipt;
}

/// Builds the bill: the customer receipt's header, goods and totals, titled as unpaid.
///
/// Same rows as [formatReceiptEscPos] from the title to the total, through the same helpers, so a
/// change to how a line or a discount prints reaches both. What a receipt has and a bill must not:
/// the transaction number, the payment method, the cash tendered, the change and the voided mark.
/// What a bill has and a receipt does not: the customer's name.
Uint8List formatBillEscPos(
  BillSale bill,
  String fallbackProductName,
  BillEscPosLabels labels, {
  String? footerText,
  bool? showBranding,
  int columns = 32,
  bool autoCutter = false,
  int tearFeedLines = defaultTearFeedLines,
  Uint8List? logo,
  ReceiptLayoutUse? layout,
  ReceiptNameUse? name,
}) {
  final words = labels.receipt;
  final date = formatDateTime(bill.printedAt);
  final content = receiptContent(layout, (
    outletName: bill.outletName,
    cashierName: bill.cashierName,
    tableNumber: bill.tableNumber,
    queueNumber: bill.queueNumber,
    date: date,
    items: bill.invoiceItems,
  ));
  final ops = <Uint8List>[
    ..._ticketStart(autoCutter, logo),
    ..._saleTitleRows(
      labels.title,
      receiptNames(layout?.layout, name, outletName: bill.outletName),
      columns,
    ),
    cmdAlign(EscPosAlign.left),
    cmdText(date),
    ..._whoRows(bill.cashierName, bill.tableNumber, bill.queueNumber,
        labels: words, content: content),
    // Last of the details, where the web's bill names the customer too.
    ..._namedRow(labels.customer, bill.customerName),
    ..._layoutBlock(content.top, columns),
    cmdDivider(columns),
    ..._saleLineRows(
      posReceiptLines(
        invoiceItems: bill.invoiceItems,
        fallbackName: fallbackProductName,
      ),
      words,
      columns,
      content,
    ),
    cmdDivider(columns),
    ..._saleTotalRows(
      (
        subtotal: bill.subtotal,
        discountAmount: bill.discountAmount,
        discountPercent: bill.discountPercent,
        taxAmount: bill.taxAmount,
        grandTotal: bill.grandTotal,
        taxItems: bill.taxItems,
        promotionDiscountAmount: bill.promotionDiscountAmount,
        promotions: bill.promotions,
      ),
      words,
      columns,
    ),
    cmdText(''),
    ..._layoutBlock(content.bottom, columns),
  ];
  if (_hasFooter(footerText, showBranding)) {
    _addFooter(
      ops,
      footerText: footerText,
      showBranding: showBranding,
      brandingText: words.finnesiaBranding,
    );
  }
  ops.addAll(_ticketEnd(autoCutter, tearFeedLines));
  return buildCommands(ops);
}

/// Every translated string the kitchen/bar ticket needs.
class CategoryTicketEscPosLabels {
  const CategoryTicketEscPosLabels({
    required this.noItems,
    required this.tableNumber,
    required this.queueNumber,
    required this.note,
    this.finnesiaBranding = '',
    this.forMenu,
  });

  final String noItems;
  final String tableNumber;
  final String queueNumber;

  /// Under an add-on printed on its own category's ticket: "untuk Margherita Pizza". Without it
  /// the menu's name is printed as it is, so the ticket never leaves out whose add-on it is.
  final String Function(String menu)? forMenu;

  /// Prefix of a line note, printed as "  Catatan: ..." under the item.
  final String note;

  /// Printed under the lines when the ticket is branded, one line per `\n`.
  final String finnesiaBranding;
}

/// Builds a kitchen/bar ticket for one top-level category.
///
/// [lines] is a group from [groupByCategory]. [outletName] and [saleNumber] are optional
/// because a ticket can be printed from a held basket that was never posted — there is no
/// sale number yet, and an empty string is treated as absent exactly as the source's
/// `if (outletName)` does.
///
/// ## The timestamp is generated here, and that is the source's design
///
/// The source calls `formatDateTime(new Date().toISOString())` — the ticket is stamped
/// when it is printed, not when the basket was filled. That makes this the one function in
/// the module that is **not deterministic**, so [now] exists to inject the clock: the
/// source has no such seam, and a test that read the wall clock would be asserting on the
/// machine's date rather than on the formatter. `apps/pos` passes nothing and gets the
/// source's behaviour. `.claude/rules/native-ports.md` §5.
Uint8List formatCategoryTicketEscPos(
  String categoryName,
  TicketLines lines,
  String? outletName,
  String? saleNumber,
  CategoryTicketEscPosLabels labels, [
  String? tableNumber,
  String? queueNumber,
  DateTime? now,
  int columns = 32,
  bool autoCutter = false,
  bool? showBranding,
  int tearFeedLines = defaultTearFeedLines,
  Uint8List? logo,
]) {
  final ops = <Uint8List>[
    ..._ticketStart(autoCutter, logo),
    cmdAlign(EscPosAlign.center),
    cmdBold(true),
    cmdText(categoryName),
    cmdBold(false),
  ];

  if (outletName != null && outletName.isNotEmpty) {
    ops.add(cmdText(outletName));
  }
  if (saleNumber != null && saleNumber.isNotEmpty) {
    ops.add(cmdText(saleNumber));
  }
  ops.add(cmdText(formatDateTime((now ?? DateTime.now()).toIso8601String())));
  ops.add(cmdAlign(EscPosAlign.left));
  if (tableNumber != null && tableNumber.isNotEmpty) {
    ops.add(cmdText('${labels.tableNumber}: $tableNumber'));
  }
  if (queueNumber != null && queueNumber.isNotEmpty) {
    ops.add(cmdText('${labels.queueNumber}: $queueNumber'));
  }
  ops.add(cmdDivider(columns));

  if (lines.isEmpty) {
    ops.add(cmdAlign(EscPosAlign.center));
    ops.add(cmdText(labels.noItems));
  } else {
    for (final line in lines) {
      final count = 'x${countWithUnit(line.quantity, line.unit)}';
      ops.addAll(line.unit == null
          ? [cmdLineColumns(line.name, count, columns)]
          : _labelledAmount(line.name, count, columns));
      final note = line.note;
      if (note != null) {
        ops.addAll(cmdTextWrapped(note, columns, '  ${labels.note}: ', '  '));
      }
      final extras = lines.extrasOf(line);
      ops.addAll(_choiceRows(extras.choices, columns));
      for (final c in extras.children) {
        ops.addAll(_countedAddonRows(c.name, c.quantity, columns));
      }
      final menu = extras.forMenu;
      if (menu != null) {
        ops.addAll(cmdTextWrapped(
          labels.forMenu?.call(menu) ?? menu,
          columns,
          '  ',
        ));
      }
    }
  }

  // The kitchen ticket has no shop footer, so the branding follows one blank line.
  if (showBranding == true) {
    ops.add(cmdText(''));
    ops.add(cmdAlign(EscPosAlign.center));
    ops.add(cmdText(labels.finnesiaBranding));
  }

  ops.addAll(_ticketEnd(autoCutter, tearFeedLines));
  return buildCommands(ops);
}

/// One product's row in the shift report's per-product breakdown, one per unit it was sold in.
typedef ProductSalesLine = ({
  String productName,
  num quantity,

  /// [salesLineUnit] of the row; null for the product's own unit.
  String? unit,
  num unitPrice,
  num total,
});

/// The unit a shift report row was sold in, when it is not the product's own.
///
/// Ported from `salesLineUnit` in `pos-escpos-format.ts`.
String? salesLineUnit({required String unitName, required num unitFactor}) =>
    unitFactor == 0 || unitFactor == 1 ? null : orAbsent(unitName);

/// One itemized non-cash tender in the shift report.
///
/// [method] is the code for the reason in the library doc; [methodName] the name the server
/// resolved, null from an older server.
typedef NonCashTenderLine = ({
  String method,
  String? methodName,
  String? reference,
  num amount,
  String saleNumber,
});

/// The shift summary fields the closing report prints.
typedef ShiftReportSummary = ({
  String number,
  String? cashierName,
  String? openedAt,
  num totalSales,
  num openingCash,
  Map<String, num> salesByMethod,

  /// Code to name for the keys of [salesByMethod]; null from an older server.
  Map<String, String>? methodNames,
  num cashOut,
  num cashDrop,
  List<NonCashTenderLine> nonCashTenders,
  List<ProductSalesLine> productSales,
});

/// Every translated string the shift closing report needs.
class ShiftReportEscPosLabels {
  const ShiftReportEscPosLabels({
    required this.title,
    required this.cashier,
    required this.openedAt,
    required this.printedAt,
    required this.totalSales,
    required this.paymentsByMethod,
    required this.total,
    required this.deposit,
    required this.openingCash,
    required this.cashSales,
    required this.cashOut,
    required this.totalDeposit,
    required this.nonCashPayments,
    required this.tenderMethod,
    required this.noTenders,
    required this.productsSoldTitle,
    required this.productsSoldTotal,
    required this.finnesiaBranding,
  });

  final String title;
  final String cashier;
  final String openedAt;
  final String printedAt;
  final String totalSales;
  final String paymentsByMethod;
  final String total;
  final String deposit;
  final String openingCash;
  final String cashSales;
  final String cashOut;
  final String totalDeposit;
  final String nonCashPayments;

  /// The method's label from its code and the name the server resolved, if any.
  final String Function(String method, String? name) tenderMethod;
  final String noTenders;
  final String productsSoldTitle;
  final String productsSoldTotal;
  final String finnesiaBranding;
}

/// Builds the shift closing report.
///
/// The structure follows the reference receipt: cashier/login/printed-at/total sales,
/// payments-by-method with a total, a cash deposit breakdown, an optional per-product
/// breakdown, and non-cash tenders itemized per transaction.
///
/// [printedAt] is passed in rather than read from the clock because the caller already
/// has the instant the button was pressed, and the report is otherwise deterministic.
///
/// [showProductSales] gates the per-product section: the response always carries
/// `product_sales` regardless of the tenant's `show_product_sales_summary` preference, so
/// the preference is applied by the caller and the formatter stays silent unless told.
Uint8List formatShiftReportEscPos(
  ShiftReportSummary summary,
  String printedAt,
  ShiftReportEscPosLabels labels, [
  bool? showProductSales,
  String? footerText,
  bool? showBranding,
  int columns = 32,
  bool autoCutter = false,
  int tearFeedLines = defaultTearFeedLines,
  Uint8List? logo,
]) {
  // `?? 0` is load-bearing, not defensive: a card-only shift has no CASH key at all, and
  // the deposit total would become NaN without it.
  final cashSales = summary.salesByMethod['CASH'] ?? 0;
  final totalDeposit =
      summary.openingCash + cashSales - summary.cashOut - summary.cashDrop;

  final ops = <Uint8List>[
    ..._ticketStart(autoCutter, logo),
    cmdAlign(EscPosAlign.center),
    cmdBold(true),
    cmdText(labels.title),
    cmdBold(false),
    cmdText(summary.number),
    cmdAlign(EscPosAlign.left),
    cmdDivider(columns),
  ];

  final cashierName = summary.cashierName;
  if (cashierName != null && cashierName.isNotEmpty) {
    ops.add(cmdLineColumns(labels.cashier, cashierName, columns));
  }
  ops.add(cmdLineColumns(
      labels.openedAt, formatDateTime(summary.openedAt), columns));
  ops.add(cmdLineColumns(labels.printedAt, formatDateTime(printedAt), columns));
  ops.add(cmdBold(true));
  ops.add(cmdLineColumns(
      labels.totalSales, formatCurrency(summary.totalSales), columns));
  ops.add(cmdBold(false));
  ops.add(cmdDivider(columns));

  ops.add(cmdBold(true));
  ops.add(cmdText(labels.paymentsByMethod));
  ops.add(cmdBold(false));
  // Insertion order, which is what `Object.entries` gives in JavaScript and what `Map`
  // gives in Dart. Stated rather than assumed — a sorted port would print CASH before
  // QRIS and look entirely plausible.
  for (final entry in summary.salesByMethod.entries) {
    ops.add(cmdLineColumns(
        labels.tenderMethod(entry.key, summary.methodNames?[entry.key]),
        formatCurrency(entry.value),
        columns));
  }
  ops.add(cmdLineColumns(
      labels.total, formatCurrency(summary.totalSales), columns));
  ops.add(cmdDivider(columns));

  ops.add(cmdBold(true));
  ops.add(cmdText(labels.deposit));
  ops.add(cmdBold(false));
  ops.add(cmdLineColumns(
      labels.openingCash, formatCurrency(summary.openingCash), columns));
  ops.add(cmdLineColumns(labels.cashSales, formatCurrency(cashSales), columns));
  ops.add(cmdLineColumns(labels.cashOut,
      '-${formatCurrency(summary.cashOut + summary.cashDrop)}', columns));
  ops.add(cmdBold(true));
  ops.add(cmdLineColumns(
      labels.totalDeposit, formatCurrency(totalDeposit), columns));
  ops.add(cmdBold(false));
  ops.add(cmdDivider(columns));

  if (showProductSales == true && summary.productSales.isNotEmpty) {
    // A second divider, so the section is set off from the deposit above it. Present in
    // the source, and it does produce two adjacent divider rows there.
    ops.add(cmdDivider(columns));
    ops.add(cmdBold(true));
    ops.add(cmdText(labels.productsSoldTitle));
    ops.add(cmdBold(false));
    for (final line in summary.productSales) {
      ops.add(cmdText(line.productName));
      ops.addAll(_quantityPriceRows(
        line.quantity,
        line.unit,
        line.unitPrice,
        line.total,
        columns,
      ));
    }
    // Summed from the product lines themselves, not from `total_sales` — the two differ
    // whenever a sale carried a discount or a tax, and the audit requirement (I18) is that
    // this row reconciles against the lines printed above it.
    final productsTotal = summary.productSales.fold<num>(
      0,
      (sum, line) => sum + line.total,
    );
    ops.add(cmdBold(true));
    ops.add(cmdLineColumns(
        labels.productsSoldTotal, formatCurrency(productsTotal), columns));
    ops.add(cmdBold(false));
  }

  ops.add(cmdDivider(columns));
  ops.add(cmdBold(true));
  ops.add(cmdText(labels.nonCashPayments));
  ops.add(cmdBold(false));
  if (summary.nonCashTenders.isEmpty) {
    ops.add(cmdText(labels.noTenders));
  } else {
    // Two lines per tender, not one combined line: sale number + method + reference
    // together routinely exceed a 32-column thermal printer's width, and the amount — the
    // figure that matters most when reconciling — is the one thing that must never get
    // truncated away.
    for (final tender in summary.nonCashTenders) {
      ops.add(cmdText(
        '${tender.saleNumber} '
        '${labels.tenderMethod(tender.method, tender.methodName)}',
      ));
      ops.add(cmdLineColumns(
          tender.reference ?? '', formatCurrency(tender.amount), columns));
    }
  }

  if (_hasFooter(footerText, showBranding)) {
    _addFooter(
      ops,
      footerText: footerText,
      showBranding: showBranding,
      brandingText: labels.finnesiaBranding,
    );
  }

  ops.addAll(_ticketEnd(autoCutter, tearFeedLines));
  return buildCommands(ops);
}

/// Prints a ruler so a cashier can see whether the selected character width fits the paper.
Uint8List formatTestPageEscPos(
  String title,
  String columnsLabel,
  int columns, [
  bool autoCutter = false,
  int tearFeedLines = defaultTearFeedLines,
  Uint8List? logo,
]) {
  final ruler = List.generate(columns, (index) => '${(index + 1) % 10}').join();
  return buildCommands([
    ..._ticketStart(autoCutter, logo),
    cmdAlign(EscPosAlign.center),
    cmdBold(true),
    cmdText(title),
    cmdBold(false),
    cmdText(columnsLabel),
    cmdAlign(EscPosAlign.left),
    cmdText(ruler),
    cmdDivider(columns),
    ..._ticketEnd(autoCutter, tearFeedLines),
  ]);
}

/// Whether the source's `if (footerText || showBranding)` branch runs.
///
/// A blank [footerText] does not open the branch — that is the JavaScript `||` over a
/// string again, and it matters here because opening the branch also re-centers the
/// alignment and emits a blank line.
bool _hasFooter(String? footerText, bool? showBranding) =>
    firstNonEmpty([footerText]).isNotEmpty || showBranding == true;

/// Emits the blank line, the re-centering, the footer lines, and the branding line.
///
/// Shared by the receipt and the shift report: both end with the identical block, and the
/// source's two copies are byte-for-byte the same. `.claude/rules/patterns.md` §2.1.
void _addFooter(
  List<Uint8List> ops, {
  required String? footerText,
  required bool? showBranding,
  required String brandingText,
}) {
  ops.add(cmdText(''));
  ops.add(cmdAlign(EscPosAlign.center));
  // `footerText?.split('\n') ?? []`: an absent footer emits nothing, while an empty
  // string splits to one empty line and so emits a blank row — which is what the source
  // does, and it is only reachable when showBranding opened the branch on its own.
  for (final line in footerText?.split('\n') ?? const <String>[]) {
    ops.add(cmdText(line));
  }
  if (showBranding == true) {
    final hasFooterText =
        footerText?.split('\n').any((line) => line.isNotEmpty) ?? false;
    if (hasFooterText) ops.add(cmdText(''));
    ops.add(cmdText(brandingText));
  }
}
