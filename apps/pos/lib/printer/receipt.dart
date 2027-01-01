/*
 * Copyright (c) Portalnesia - All Rights Reserved
 * Unauthorized copying of this file, via any medium is strictly prohibited
 * Proprietary and confidential
 * Written by Putu Aditya <aditya@portalnesia.com>
 */

import 'dart:typed_data';

import 'package:pn_pos/src/pos_escpos_format.dart'
    show
        BillEscPosLabels,
        BillSale,
        ReceiptEscPosLabels,
        ReceiptSale,
        defaultTearFeedLines,
        formatBillEscPos,
        formatReceiptEscPos;
import 'package:pn_pos/src/pos_receipt_layout.dart'
    show ReceiptLayoutUse, ReceiptNameUse;
import 'package:pn_pos/src/pos_receipt.dart'
    show ReceiptSerialLabels, invoiceItemsOf;
import 'package:pn_pos/src/tax_presentation.dart' show taxPresentationItemOf;
import 'package:pn_types/src/pos.dart';
import 'package:pn_types/src/pos_promotion.dart';
import 'package:pos/l10n/app_localizations.dart';
import 'package:pos/screens/common/tender_label.dart';

const receiptBrandingText = 'Finnesia.com\nAplikasi Kasir Otomatis';

/// The customer receipt of [sale], as the bytes for the printer.
///
/// The layout is `formatReceiptEscPos`'s, ported from the web app and checked byte for byte
/// against it. This hands it what it cannot fetch for itself: the words, in the cashier's language
/// (`style.md` §7: the formatter takes its labels from the caller), and the figures.
///
/// [sale] must carry its invoice and its payments, which only the single-sale endpoint loads: a
/// sale without them prints "no item details", which is a receipt that says nothing of what was
/// bought. [outletName] and [footerText] are the shop's; the Finnesia branding always follows any
/// configured footer. [methodNames] is the till's last loaded method list (code to name), for a
/// payment the server sent without its name ([tenderMethodLabel]). [logo] is the receipt logo's
/// printer command, pasted above the title, and [layout] what the company adds and hides here;
/// [name] is which of the company's and the outlet's names stand under the title. Without them the
/// bytes are the ones printed before.
Uint8List receiptBytes(
  POSSale sale, {
  required L10n l10n,
  String? outletName,
  String? footerText,
  int columns = 32,
  bool autoCutter = false,
  int tearFeedLines = defaultTearFeedLines,
  Map<String, String> methodNames = const {},
  Uint8List? logo,
  ReceiptLayoutUse? layout,
  ReceiptNameUse? name,
}) => receiptBytesFor(
  receiptData(sale, outletName: outletName),
  l10n: l10n,
  footerText: footerText,
  columns: columns,
  autoCutter: autoCutter,
  tearFeedLines: tearFeedLines,
  methodNames: methodNames,
  logo: logo,
  layout: layout,
  name: name,
);

/// The normalized receipt fields shared by the ESC/POS and Windows PDF renderers.
ReceiptSale receiptData(POSSale sale, {String? outletName}) => (
  number: sale.number,
  createdAt: sale.createdAt,
  transactionDate: sale.transactionDate,
  outletName: outletName,
  cashierName: sale.cashier?.name,
  tableNumber: sale.tableNumber,
  queueNumber: sale.queueNumber,
  subtotal: sale.subtotal,
  discountAmount: sale.discountAmount,
  discountPercent: sale.discountPercent,
  taxAmount: sale.taxAmount,
  grandTotal: sale.grandTotal,
  tenderedAmount: sale.tenderedAmount,
  changeAmount: sale.changeAmount,
  // The wire value, so a status this build does not know still prints as itself.
  status: sale.status?.wire ?? '',
  invoiceItems: invoiceItemsOf(sale.invoice?.items ?? const []),
  taxItems: sale.invoice?.items.map(taxPresentationItemOf).toList(),
  payments: [
    for (final p in sale.payments ?? const <POSSalePayment>[])
      (method: p.method, methodName: p.methodName, amount: p.amount),
  ],
  promotionDiscountAmount: sale.invoice?.promotionDiscountAmount,
  promotions: sale.invoice?.promotions,
);

/// The same ESC/POS bytes, for a caller that has receipt fields but not a [POSSale].
///
/// The **temporary** receipt of a queued sale is that caller: it has no server record at all, and
/// it prints from the copy the till wrote at the moment of payment (`plan/offline-queue/README.md`
/// D-Q3). Sharing this function keeps the recorded and temporary receipt layouts together.
Uint8List receiptBytesFor(
  ReceiptSale sale, {
  required L10n l10n,
  String? footerText,
  int columns = 32,
  bool autoCutter = false,
  int tearFeedLines = defaultTearFeedLines,
  Map<String, String> methodNames = const {},
  Uint8List? logo,
  ReceiptLayoutUse? layout,
  ReceiptNameUse? name,
}) => formatReceiptEscPos(
  sale,
  l10n.saleDetailUnknownProduct,
  receiptLabels(l10n, methodNames: methodNames),
  footerText,
  true,
  columns,
  autoCutter,
  tearFeedLines,
  logo,
  layout,
  name,
);

/// The bill of a basket not paid yet, as the bytes for the printer (KONTRAK-POS-FLUTTER §12).
///
/// `formatBillEscPos` prints the receipt's rows with the receipt's words ([receiptLabels]) under
/// its own title; the shop's [footerText] and the Finnesia branding follow, as on the receipt.
Uint8List billBytesFor(
  BillSale bill, {
  required L10n l10n,
  String? footerText,
  int columns = 32,
  bool autoCutter = false,
  int tearFeedLines = defaultTearFeedLines,
  Uint8List? logo,
  ReceiptLayoutUse? layout,
  ReceiptNameUse? name,
}) => formatBillEscPos(
  bill,
  l10n.saleDetailUnknownProduct,
  BillEscPosLabels(
    title: l10n.billTitle,
    customer: l10n.posCustomer,
    receipt: receiptLabels(l10n),
  ),
  footerText: footerText,
  showBranding: true,
  columns: columns,
  autoCutter: autoCutter,
  tearFeedLines: tearFeedLines,
  logo: logo,
  layout: layout,
  name: name,
);

/// Translated labels shared by ESC/POS and PDF receipt renderers. [methodNames] names a method
/// the server sent without a name ([tenderMethodLabel]).
ReceiptEscPosLabels receiptLabels(
  L10n l10n, {
  Map<String, String> methodNames = const {},
}) => ReceiptEscPosLabels(
  title: l10n.receiptTitle,
  cashier: l10n.posCashier,
  tableNumber: l10n.posTableNumber,
  queueNumber: l10n.posQueueNumber,
  discount: l10n.posDiscount,
  subtotal: l10n.posSubtotal,
  tax: l10n.posTax,
  paymentMethodLabel: l10n.receiptPaymentMethod,
  paymentTotal: l10n.posTotal,
  cashTendered: l10n.posCashTendered,
  change: l10n.posChangeDue,
  voided: l10n.receiptVoided,
  noItems: l10n.receiptNoItems,
  tenderMethod: (code, name) =>
      tenderMethodLabel(l10n, code, name: name, knownNames: methodNames),
  paidByMethod: (code, name) => l10n.receiptPaidBy(
    tenderMethodLabel(l10n, code, name: name, knownNames: methodNames),
  ),
  taxIncludedNote: l10n.receiptTaxIncludedNote,
  note: l10n.posNote,
  discountPercent: (percent) => l10n.posDiscountPercent(percent),
  discountDetail: (detail) => l10n.receiptDiscountDetail(detail),
  initialDiscount: (source, label, value) =>
      initialDiscountLabel(l10n, source, label, value),
  // The footer is unconditional for Flutter customer receipts, regardless of tenant plan.
  finnesiaBranding: receiptBrandingText,
  // A line with no numbers prints none of this, so the words cost nothing on a sale without them.
  serial: ReceiptSerialLabels(
    serial: l10n.receiptSerial,
    batch: l10n.receiptBatch,
    expiry: l10n.receiptExpiry,
    component: l10n.receiptComponent,
  ),
);

/// The starting discount under a line, by where it came from (contract §6): the customer's or
/// the item's own default, or the sales category's name for a price adjustment. [value] is
/// already words ("5%", "5% + 2%"). A source this build does not know is told by its label, the
/// same way as an adjustment: the label is what the server stored for the receipt.
String initialDiscountLabel(
  L10n l10n,
  POSInitialDiscountSource? source,
  String label,
  String value,
) => switch (source) {
  POSInitialDiscountSource.customer => l10n.receiptInitialDiscountCustomer(
    value,
  ),
  POSInitialDiscountSource.product => l10n.receiptInitialDiscountProduct(value),
  POSInitialDiscountSource.adjustment ||
  null => l10n.receiptInitialDiscountCategory(label, value),
};
