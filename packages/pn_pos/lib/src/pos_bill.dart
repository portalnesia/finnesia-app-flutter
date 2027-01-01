/*
 * Copyright (c) Portalnesia - All Rights Reserved
 * Unauthorized copying of this file, via any medium is strictly prohibited
 * Proprietary and confidential
 * Written by Putu Aditya <aditya@portalnesia.com>
 */

/// A basket's figures in the shape a printed slip reads: the temporary receipt of a queued sale
/// and the bill printed before paying (KONTRAK-POS-FLUTTER §12) both come from here.
library;

import 'package:pn_types/src/pos.dart';

import 'js_compat.dart';
import 'pos_cart.dart';
import 'pos_escpos_format.dart' show BillSale;
import 'pos_promotion.dart';
import 'pos_receipt.dart';
import 'pos_sales.dart';
import 'tax_presentation.dart';

/// What a slip prints of a basket, taken from the basket's [CartSummary].
typedef CartReceiptFigures = ({
  List<SalesInvoiceItem> items,
  num subtotal,
  num discountAmount,
  num discountPercent,
  num taxAmount,
  num grandTotal,
  num? promotionDiscountAmount,
  List<SalesInvoicePromotion>? promotions,
});

/// The slip figures of [lines] with the [summary] the cart worked out for them (`summarizeCart`,
/// what the footer shows and what Pay asks for). Nothing is added up again apart from it except
/// the line sums the server itself writes, so a slip cannot show another total than the till.
///
/// [lines] are the cart's lines as shown (priced and promoted), and [transactionPromotions] the
/// promotions [summary] was worked out with. [serials] false while the serial number add-on is
/// off: no numbers on the slip, as the sale sends none.
///
/// [salesCommission] is whether the commission add-on is on. With it each line names who the sale
/// will book it to ([salesId] and [salesName] are the bill's own salesperson); without it nobody.
CartReceiptFigures cartReceiptFigures({
  required List<CartLine> lines,
  required List<AppliedTransactionPromo> transactionPromotions,
  required CartSummary summary,
  POSPreferences? preferences,
  bool serials = true,
  bool salesCommission = false,
  String? salesId,
  String? salesName,
}) {
  final salesOf = salesCommission
      ? _lineSales(lines, salesId: salesId, salesName: salesName)
      : (CartLine _) => null;
  // The goods, with their names, prices, discount parts and numbers, in the shape the server
  // stores a sale line: a slip then names promotions and the starting discount the same way a
  // recorded receipt does.
  final items = [
    for (final line in lines)
      cartReceiptItem(
        line,
        preferences: preferences,
        serials: serials,
        sales: salesOf(line),
      ),
  ];
  final bill = summary.bill;
  return (
    items: items,
    // The sum of the **net** line subtotals, not the gross before the line discounts: that is
    // what the server writes into `sale.subtotal` (`pos_service.go:1318-1321`), and a printed
    // slip whose rows do not add up to its own subtotal is one a customer will argue with.
    subtotal: items.fold<num>(0, (sum, i) => sum + i.lineSubtotal),
    // The transaction promotions and the bill discount, as the server's `discount_amount` holds
    // them; the slip splits them again (`posReceiptBill`). A line's own discount is already
    // inside its net subtotal, so putting it here too would take it off twice.
    discountAmount: summary.promotionDiscount + bill.amount,
    discountPercent: bill.percent,
    taxAmount: items.fold<num>(0, (sum, i) => sum + i.lineTax),
    grandTotal: summary.grandTotal,
    promotionDiscountAmount:
        transactionPromotions.isEmpty ? null : summary.promotionDiscount,
    promotions: transactionPromotions.isEmpty
        ? null
        : [
            for (final p in transactionPromotions)
              SalesInvoicePromotion(
                id: 'trx_${p.sequence}',
                promotionId: p.promotionId,
                promotionName: p.name,
                sequence: p.sequence,
                formula: p.formula,
                discountAmount: p.discountAmount,
              ),
          ],
  );
}

/// Who each line is booked to, the way the server books it: its own salesperson, an add-on its
/// menu's, else the bill's.
NamedRef? Function(CartLine) _lineSales(
  List<CartLine> lines, {
  String? salesId,
  String? salesName,
}) {
  final byId = {for (final line in lines) line.id: line};
  return (line) {
    final own = orAbsent(line.salesId) == null
        ? byId[line.addon?.parentId] ?? line
        : line;
    final (:id, :name) =
        effectiveLineSales(own, salesId: salesId, salesName: salesName);
    return id == null ? null : NamedRef(id: id, name: name);
  };
}

/// The bill of a basket that is not paid yet, for `formatBillEscPos`.
///
/// [summary] is the cart's own (`CartController.summary` for the basket on the till), never one
/// worked out here: the bill must show the total the footer shows. [printedAt] is the device's
/// clock, RFC 3339; the bill needs no server and is printed offline as well. [serials],
/// [salesCommission], [salesId] and [salesName] as in [cartReceiptFigures].
BillSale cartBillSale({
  required List<CartLine> lines,
  required List<AppliedTransactionPromo> transactionPromotions,
  required CartSummary summary,
  POSPreferences? preferences,
  required String printedAt,
  String? outletName,
  String? cashierName,
  String? customerName,
  String? tableNumber,
  String? queueNumber,
  bool serials = true,
  bool salesCommission = false,
  String? salesId,
  String? salesName,
}) {
  final figures = cartReceiptFigures(
    lines: lines,
    transactionPromotions: transactionPromotions,
    summary: summary,
    preferences: preferences,
    serials: serials,
    salesCommission: salesCommission,
    salesId: salesId,
    salesName: salesName,
  );
  return (
    printedAt: printedAt,
    outletName: outletName,
    cashierName: cashierName,
    customerName: customerName,
    tableNumber: tableNumber,
    queueNumber: queueNumber,
    subtotal: figures.subtotal,
    discountAmount: figures.discountAmount,
    discountPercent: figures.discountPercent,
    taxAmount: figures.taxAmount,
    grandTotal: figures.grandTotal,
    invoiceItems: invoiceItemsOf(figures.items),
    taxItems: figures.items.map(taxPresentationItemOf).toList(),
    promotionDiscountAmount: figures.promotionDiscountAmount,
    promotions: figures.promotions,
  );
}
