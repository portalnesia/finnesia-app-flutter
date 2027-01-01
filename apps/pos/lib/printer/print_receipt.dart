/*
 * Copyright (c) Portalnesia - All Rights Reserved
 * Unauthorized copying of this file, via any medium is strictly prohibited
 * Proprietary and confidential
 * Written by Putu Aditya <aditya@portalnesia.com>
 */

import 'dart:convert';

import 'package:flutter/foundation.dart';
import 'package:pn_pos/src/pos_escpos_format.dart' show BillSale;
import 'package:pn_pos/src/pos_pending_sale.dart';
import 'package:pn_pos/src/pos_receipt.dart' show invoiceItemsOf;
import 'package:pn_pos/src/pos_receipt_layout.dart'
    show ReceiptLayoutUse, ReceiptNameUse;
import 'package:pn_pos/src/tax_presentation.dart' show taxPresentationItemOf;
import 'package:pn_types/src/api/api_error.dart';
import 'package:pn_types/src/api/client.dart';
import 'package:pn_types/src/api/endpoints/pos.dart';
import 'package:pn_types/src/api/endpoints/tenant.dart';
import 'package:pn_types/src/api/transport.dart';
import 'package:pn_types/src/native/print_queue_port.dart';
import 'package:pn_types/src/native/printer_port.dart';
import 'package:pn_types/src/native/store_port.dart';
import 'package:pn_types/src/pos.dart';
import 'package:pos/l10n/app_localizations.dart';
import 'package:pos/printer/print_settings.dart';
import 'package:pos/printer/printer_output.dart';
import 'package:pos/printer/printer_service.dart';
import 'package:pos/printer/receipt.dart';
import 'package:pos/printer/receipt_layouts.dart';
import 'package:pos/printer/receipt_logo.dart';
import 'package:pos/printer/windows_print_format.dart';
import 'package:pos/printer/windows_receipt_pdf.dart';

/// Prints the customer receipt of [sale] to the selected printer.
///
/// A sale that came without its invoice or its payments is read again from the single-sale
/// endpoint, which loads them: printed as it is, it would be a receipt of nothing bought. That
/// read failing is the caller's (`ApiError`, `TransportException`): guessing at the goods would
/// hand a customer a wrong receipt.
///
/// The name of the outlet and the footer are the shop's, and optional: neither can be read
/// without the network, and neither is a reason to send the customer away with no receipt. Windows
/// renders the exact ESC/POS bytes used by Bluetooth into a PDF for the selected queue.
///
/// [methodNames] is the till's last loaded method list, for a payment the server sent without a
/// name (an older server). [receiptLogo] gives the company's receipt logo from the copy kept on the
/// tablet; without it, or without a logo kept, the receipt prints as it did before logos existed.
/// [receiptLayouts] gives what the company adds and hides at the sale's outlet; the settings read
/// here win over the ones kept, which stand in while they cannot be read, for the footer and for the
/// names under the title too. [companyName] is the paired company's, null while it is not known.
Future<void> printReceipt(
  POSSale sale, {
  required ApiClient client,
  required PrinterPort printer,
  required PrintQueuePort printQueue,
  required StorePort store,
  required L10n l10n,
  required TargetPlatform platform,
  Map<String, String> methodNames = const {},
  ReceiptLogoSource? receiptLogo,
  ReceiptLayoutSource? receiptLayouts,
  required String? companyName,
}) async {
  final complete = sale.invoice != null && sale.payments != null
      ? sale
      : await PosApi.salesGet(client, (id: sale.id));
  final (settings, outletName) = await (
    readPrintSettings(client),
    readOutletName(client, sale.outletId, store),
  ).wait;
  final printerFormat = await readPrinterFormatSettings(store);
  final logo = await receiptLogo?.forPrint(printerFormat);
  final receipt = receiptData(complete, outletName: outletName);
  final layout = _layoutUse(
    await receiptLayouts?.forPrint(
      outletId: complete.outletId,
      branchId: complete.branchId,
      read: settings,
    ),
    number: complete.number,
    customerName: complete.invoice?.customer?.name,
    channelName: complete.salesChannel?.name,
    note: complete.notes,
    salesName: complete.invoice?.sales?.name,
  );
  final shop = settings ?? await receiptLayouts?.kept();
  Uint8List bytes(Uint8List? logoCommand) => receiptBytesFor(
    receipt,
    l10n: l10n,
    footerText: shop?.receiptFooterText,
    columns: printerFormat.columns,
    autoCutter: printerFormat.autoCutter,
    tearFeedLines: printerFormat.tearFeedLines,
    methodNames: methodNames,
    logo: logoCommand,
    layout: layout,
    name: _nameUse(shop, companyName),
  );
  await printSelectedDocument(
    bluetoothBytes: bytes(logo?.escpos),
    // The driver route reads the text back out of the bytes and refuses a picture command: it gets
    // the bytes without the logo, and draws the logo from its picture.
    buildWindowsPdf: (pageSize) => renderReceiptPdf(
      escPosBytes: bytes(null),
      logo: logo,
      columns: printerFormat.columns,
      pageFormat: windowsQueuePageFormat(pageSize),
    ),
    documentName: l10n.receiptTitle,
    bluetooth: printer,
    printQueue: printQueue,
    store: store,
    platform: platform,
  );
}

/// The names under the title, by the choice in [settings]; never read, the outlet.
ReceiptNameUse _nameUse(POSPreferences? settings, String? companyName) => (
  mode: settings?.receiptNameMode ?? POSReceiptNameMode.outlet,
  companyName: companyName,
);

/// [layout] with what the sale knows, or null for the standard receipt.
ReceiptLayoutUse? _layoutUse(
  POSReceiptLayout? layout, {
  String? number,
  String? customerName,
  String? channelName,
  String? note,
  String? salesName,
}) => layout == null
    ? null
    : (
        layout: layout,
        number: number,
        customerName: customerName,
        channelName: channelName,
        note: note,
        salesName: salesName,
      );

/// The outlet's name for a printed header, or null when it cannot be read: a missing name is no
/// reason to hold back the slip.
///
/// A name that was read is kept on the tablet ([saveOutletName]), and one that cannot be read
/// falls back to the kept one: the bill and the receipt of a sale queued offline print it without
/// a request (KONTRAK-POS-FLUTTER §12).
Future<String?> readOutletName(
  ApiClient client,
  String outletId,
  StorePort store,
) async {
  final String name;
  try {
    name = (await TenantApi.outletsGet(client, (id: outletId))).name;
  } on ApiError {
    return readCachedOutletName(store, outletId);
  } on TransportException {
    return readCachedOutletName(store, outletId);
  }
  if (name.isNotEmpty) {
    await saveOutletName(store, outletId, name);
  }
  return name;
}

/// Where the outlet's name is kept, with the id it belongs to: a tablet paired to another outlet
/// must not print this one's name.
const outletNameKey = 'outlet_name';

/// Keeps [name] as the name of [outletId]. A store that cannot write is not a reason to hold back
/// the slip being printed: the name is only missing from a later one.
Future<void> saveOutletName(
  StorePort store,
  String outletId,
  String name,
) async {
  try {
    await store.write(
      outletNameKey,
      jsonEncode({'outlet_id': outletId, 'name': name}),
    );
  } on StoreException {
    return;
  }
}

/// The name kept for [outletId], or null when none is kept for it (never read, another outlet's,
/// or unreadable). Reads the tablet only.
Future<String?> readCachedOutletName(StorePort store, String outletId) async {
  try {
    final raw = await store.read(outletNameKey);
    if (raw == null) return null;
    final kept = jsonDecode(raw);
    if (kept is! Map<String, dynamic> || kept['outlet_id'] != outletId) {
      return null;
    }
    final name = kept['name'];
    return name is String && name.isNotEmpty ? name : null;
  } on StoreException {
    return null;
  } on FormatException {
    return null;
  }
}

/// Prints the bill of a basket that is not paid yet (KONTRAK-POS-FLUTTER §12) to the printer the
/// receipt goes to, with the receipt's paper width, cutter and tear feed.
///
/// Nothing here reaches the network: a guest asks for the bill whether or not the till is online,
/// and the bill has no record to read. [footerText] is the shop's receipt footer when the till
/// already holds its settings; without it the footer kept on the tablet prints. Failures are the
/// printer's, reported by the caller exactly as for a receipt (`runPrint`). The logo comes from the
/// copy kept on the tablet ([receiptLogo]), so it prints offline too, and so does the layout of
/// [outletId] ([receiptLayouts]), whose rows may name the basket's [channelName] and [note]; the
/// standard bill prints neither. [companyName] prints where the kept settings choose it.
Future<void> printBill(
  BillSale bill, {
  required String outletId,
  String? channelName,
  String? note,
  String? footerText,
  required PrinterPort printer,
  required PrintQueuePort printQueue,
  required StorePort store,
  required L10n l10n,
  required TargetPlatform platform,
  ReceiptLogoSource? receiptLogo,
  ReceiptLayoutSource? receiptLayouts,
  required String? companyName,
}) async {
  final printerFormat = await readPrinterFormatSettings(store);
  final logo = await receiptLogo?.forPrint(printerFormat);
  final layout = _layoutUse(
    await receiptLayouts?.forPrint(outletId: outletId),
    customerName: bill.customerName,
    channelName: channelName,
    note: note,
  );
  final kept = await receiptLayouts?.kept();
  Uint8List bytes(Uint8List? logoCommand) => billBytesFor(
    bill,
    l10n: l10n,
    footerText: footerText ?? kept?.receiptFooterText,
    columns: printerFormat.columns,
    autoCutter: printerFormat.autoCutter,
    tearFeedLines: printerFormat.tearFeedLines,
    logo: logoCommand,
    layout: layout,
    name: _nameUse(kept, companyName),
  );
  await printSelectedDocument(
    bluetoothBytes: bytes(logo?.escpos),
    buildWindowsPdf: (pageSize) => renderReceiptPdf(
      escPosBytes: bytes(null),
      logo: logo,
      columns: printerFormat.columns,
      pageFormat: windowsQueuePageFormat(pageSize),
    ),
    documentName: l10n.billPrint,
    bluetooth: printer,
    printQueue: printQueue,
    store: store,
    platform: platform,
  );
}

/// The last six characters of a `client_ref`, which is what ties a temporary receipt to its sale.
///
/// A ULID is 26 characters and its **first** ten are the millisecond it was minted at, so a slip
/// carrying the head of the ref would show two sales rung up in the same second as the same code.
/// The tail is the random part, and six characters of Crockford base32 is 30 bits — far more than
/// a shift's worth of sales needs to stay apart, and short enough to read off a slip.
String shortRef(String clientRef) =>
    (clientRef.length <= 6
            ? clientRef
            : clientRef.substring(clientRef.length - 6))
        .toUpperCase();

/// Prints the **temporary** receipt of a sale that has not reached the server.
///
/// The same formatter as the recorded one (`formatReceiptEscPos`, ported byte for byte), given
/// what the tablet knows. Only the number differs (`plan/offline-queue/README.md` D-Q3): the server
/// gives it, so "SEMENTARA - Kode ABC123" stands in its place, with the code the queue lists the
/// sale under ([shortRef]). A plain hyphen, since receipt printers have no middle dot. The marker is
/// not a layout's `{number}`, which stays empty.
///
/// The goods come from the entry's own copy, written at the moment of payment: there is no server
/// record to read them from, which is exactly why the copy exists. Nothing here reaches the network.
///
/// The queued payments carry codes only, so a method the company added is named from [methodNames],
/// the till's last loaded list; without it the code prints as it is. The logo comes from the copy
/// kept on the tablet ([receiptLogo]), and the layout and the shop's footer from the settings kept
/// there ([receiptLayouts]), as do the names under the title, with [companyName] for the company's.
Future<void> printPendingReceipt(
  PendingSale entry, {
  required PrinterPort printer,
  required PrintQueuePort printQueue,
  required StorePort store,
  required L10n l10n,
  required TargetPlatform platform,
  Map<String, String> methodNames = const {},
  ReceiptLogoSource? receiptLogo,
  ReceiptLayoutSource? receiptLayouts,
  required String? companyName,
}) async {
  final printerFormat = await readPrinterFormatSettings(store);
  final logo = await receiptLogo?.forPrint(printerFormat);
  final receipt = (
    number: l10n.posReceiptTemporaryCode(shortRef(entry.clientRef)),
    createdAt: entry.paidAt,
    transactionDate: entry.paidAt,
    outletName: entry.receipt.outletName,
    cashierName: entry.receipt.cashierName,
    tableNumber: entry.payload.tableNumber,
    queueNumber: entry.payload.queueNumber,
    subtotal: entry.receipt.subtotal,
    discountAmount: entry.receipt.discountAmount,
    discountPercent: entry.receipt.discountPercent,
    taxAmount: entry.receipt.taxAmount,
    grandTotal: entry.receipt.grandTotal,
    tenderedAmount: entry.receipt.tenderedAmount,
    changeAmount: entry.receipt.changeAmount,
    status: '',
    invoiceItems: invoiceItemsOf(entry.receipt.items),
    taxItems: entry.receipt.items.map(taxPresentationItemOf).toList(),
    payments: [
      for (final payment in entry.recordedPayments)
        (method: payment.method, methodName: null, amount: payment.amount),
    ],
    promotionDiscountAmount: entry.receipt.promotionDiscountAmount,
    promotions: entry.receipt.promotions,
  );
  final layout = _layoutUse(
    await receiptLayouts?.forPrint(outletId: entry.outletId),
    customerName: entry.receipt.soldToName ?? entry.receipt.customerName,
    channelName: entry.receipt.salesChannelName,
    note: entry.payload.notes,
  );
  final kept = await receiptLayouts?.kept();
  Uint8List bytes(Uint8List? logoCommand) => receiptBytesFor(
    receipt,
    l10n: l10n,
    footerText: kept?.receiptFooterText,
    columns: printerFormat.columns,
    autoCutter: printerFormat.autoCutter,
    tearFeedLines: printerFormat.tearFeedLines,
    methodNames: methodNames,
    logo: logoCommand,
    layout: layout,
    name: _nameUse(kept, companyName),
  );
  await printSelectedDocument(
    bluetoothBytes: bytes(logo?.escpos),
    buildWindowsPdf: (pageSize) => renderReceiptPdf(
      escPosBytes: bytes(null),
      logo: logo,
      columns: printerFormat.columns,
      pageFormat: windowsQueuePageFormat(pageSize),
    ),
    documentName: l10n.receiptTitle,
    bluetooth: printer,
    printQueue: printQueue,
    store: store,
    platform: platform,
  );
}
