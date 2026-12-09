/*
 * Copyright (c) Portalnesia - All Rights Reserved
 * Unauthorized copying of this file, via any medium is strictly prohibited
 * Proprietary and confidential
 * Written by Putu Aditya <aditya@portalnesia.com>
 */

import 'package:pn_pos/src/pos_receipt.dart';
import 'package:pn_types/src/pos.dart';

/// A line of a recorded sale, as the receipt logic in `pn_pos` reads it. Shared by the sale
/// detail sheet and the printed receipt, so the two cannot disagree about what a sale sold.
///
/// The mapping itself is `invoiceItemOf` in `pn_pos`, because the temporary receipt's goods
/// (`cartReceiptItem`) are checked against it there: a promoted cart line and the posted line
/// must name the same discounts. Kept here as the app's one entry point to it.
InvoiceItem toInvoiceItem(SalesInvoiceItem item) => invoiceItemOf(item);
