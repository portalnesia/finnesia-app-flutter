// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'pos.dart';

// **************************************************************************
// JsonSerializableGenerator
// **************************************************************************

_NamedRef _$NamedRefFromJson(Map<String, dynamic> json) =>
    _NamedRef(id: json['id'] as String, name: json['name'] as String?);

Map<String, dynamic> _$NamedRefToJson(_NamedRef instance) => <String, dynamic>{
  'id': instance.id,
  'name': instance.name,
};

_POSSalePayment _$POSSalePaymentFromJson(Map<String, dynamic> json) =>
    _POSSalePayment(
      id: json['id'] as String,
      method: json['method'] as String,
      methodName: json['method_name'] as String?,
      amount: json['amount'] as num,
      reference: json['reference'] as String?,
    );

Map<String, dynamic> _$POSSalePaymentToJson(_POSSalePayment instance) =>
    <String, dynamic>{
      'id': instance.id,
      'method': instance.method,
      'method_name': instance.methodName,
      'amount': instance.amount,
      'reference': instance.reference,
    };

_SalesInvoiceItemProduct _$SalesInvoiceItemProductFromJson(
  Map<String, dynamic> json,
) => _SalesInvoiceItemProduct(
  id: json['id'] as String,
  name: json['name'] as String?,
  category: json['category'] == null
      ? null
      : Category.fromJson(json['category'] as Map<String, dynamic>),
  unitId: json['unit_id'] as String?,
  units: (json['units'] as List<dynamic>?)
      ?.map((e) => ProductOtherUnit.fromJson(e as Map<String, dynamic>))
      .toList(),
  sku: json['sku'] as String?,
);

Map<String, dynamic> _$SalesInvoiceItemProductToJson(
  _SalesInvoiceItemProduct instance,
) => <String, dynamic>{
  'id': instance.id,
  'name': instance.name,
  'category': ?instance.category?.toJson(),
  'unit_id': ?instance.unitId,
  'units': ?instance.units?.map((e) => e.toJson()).toList(),
  'sku': ?instance.sku,
};

_SalesInvoicePromotion _$SalesInvoicePromotionFromJson(
  Map<String, dynamic> json,
) => _SalesInvoicePromotion(
  id: json['id'] as String,
  invoiceItemId: json['invoice_item_id'] as String?,
  promotionId: json['promotion_id'] as String,
  promotionName: json['promotion_name'] as String,
  sequence: (json['sequence'] as num).toInt(),
  formula: json['formula'] as String,
  discountAmount: json['discount_amount'] as num,
);

Map<String, dynamic> _$SalesInvoicePromotionToJson(
  _SalesInvoicePromotion instance,
) => <String, dynamic>{
  'id': instance.id,
  'invoice_item_id': instance.invoiceItemId,
  'promotion_id': instance.promotionId,
  'promotion_name': instance.promotionName,
  'sequence': instance.sequence,
  'formula': instance.formula,
  'discount_amount': instance.discountAmount,
};

_SalesInvoiceItem _$SalesInvoiceItemFromJson(Map<String, dynamic> json) =>
    _SalesInvoiceItem(
      id: json['id'] as String,
      quantity: json['quantity'] as num,
      price: json['price'] as num,
      discountPercent: json['discount_percent'] as num?,
      discountAmount: json['discount_amount'] as num?,
      taxId: json['tax_id'] as String?,
      taxRate: json['tax_rate'] as num? ?? 0,
      isTaxInclusive: json['is_tax_inclusive'] as bool? ?? false,
      lineSubtotal: json['line_subtotal'] as num,
      lineTax: json['line_tax'] as num? ?? 0,
      lineTotal: json['line_total'] as num,
      description: json['description'] as String?,
      note: json['note'] as String?,
      product: json['product'] == null
          ? null
          : SalesInvoiceItemProduct.fromJson(
              json['product'] as Map<String, dynamic>,
            ),
      discountFormula: json['discount_formula'] as String?,
      manualDiscountFormula: json['manual_discount_formula'] as String?,
      promotions: (json['promotions'] as List<dynamic>?)
          ?.map(
            (e) => SalesInvoicePromotion.fromJson(e as Map<String, dynamic>),
          )
          .toList(),
      initialDiscountFormula: json['initial_discount_formula'] as String?,
      initialDiscountSource: $enumDecodeNullable(
        _$POSInitialDiscountSourceEnumMap,
        json['initial_discount_source'],
        unknownValue: JsonKey.nullForUndefinedEnumValue,
      ),
      initialDiscountLabel: json['initial_discount_label'] as String?,
      excludesHeaderDiscount: json['excludes_header_discount'] as bool?,
      serialNumbers: (json['serial_numbers'] as List<dynamic>?)
          ?.map((e) => POSSerialAssignment.fromJson(e as Map<String, dynamic>))
          .toList(),
      parentItemId: json['parent_item_id'] as String?,
      lineOrder: (json['line_order'] as num?)?.toInt(),
      addonTicketMode: $enumDecodeNullable(
        _$AddonTicketModeEnumMap,
        json['addon_ticket_mode'],
        unknownValue: AddonTicketMode.menu,
      ),
      menuChoices: (json['menu_choices'] as List<dynamic>?)
          ?.map((e) => MenuChoice.fromJson(e as Map<String, dynamic>))
          .toList(),
      unitId: json['unit_id'] as String?,
      unitFactor: json['unit_factor'] as num?,
      unit: json['unit'] == null
          ? null
          : ProductUnit.fromJson(json['unit'] as Map<String, dynamic>),
      sales: json['sales'] == null
          ? null
          : NamedRef.fromJson(json['sales'] as Map<String, dynamic>),
    );

Map<String, dynamic> _$SalesInvoiceItemToJson(
  _SalesInvoiceItem instance,
) => <String, dynamic>{
  'id': instance.id,
  'quantity': instance.quantity,
  'price': instance.price,
  'discount_percent': ?instance.discountPercent,
  'discount_amount': ?instance.discountAmount,
  'tax_id': ?instance.taxId,
  'tax_rate': instance.taxRate,
  'is_tax_inclusive': instance.isTaxInclusive,
  'line_subtotal': instance.lineSubtotal,
  'line_tax': instance.lineTax,
  'line_total': instance.lineTotal,
  'description': instance.description,
  'note': ?instance.note,
  'product': instance.product?.toJson(),
  'discount_formula': ?instance.discountFormula,
  'manual_discount_formula': ?instance.manualDiscountFormula,
  'promotions': ?instance.promotions?.map((e) => e.toJson()).toList(),
  'initial_discount_formula': ?instance.initialDiscountFormula,
  'initial_discount_source':
      ?_$POSInitialDiscountSourceEnumMap[instance.initialDiscountSource],
  'initial_discount_label': ?instance.initialDiscountLabel,
  'excludes_header_discount': ?instance.excludesHeaderDiscount,
  'serial_numbers': ?instance.serialNumbers?.map((e) => e.toJson()).toList(),
  'parent_item_id': ?instance.parentItemId,
  'line_order': ?instance.lineOrder,
  'addon_ticket_mode': ?_$AddonTicketModeEnumMap[instance.addonTicketMode],
  'menu_choices': ?instance.menuChoices?.map((e) => e.toJson()).toList(),
  'unit_id': ?instance.unitId,
  'unit_factor': ?instance.unitFactor,
  'unit': ?instance.unit?.toJson(),
  'sales': ?instance.sales?.toJson(),
};

const _$POSInitialDiscountSourceEnumMap = {
  POSInitialDiscountSource.adjustment: 'ADJUSTMENT',
  POSInitialDiscountSource.customer: 'CUSTOMER',
  POSInitialDiscountSource.product: 'PRODUCT',
};

const _$AddonTicketModeEnumMap = {
  AddonTicketMode.menu: 'MENU',
  AddonTicketMode.ownCategory: 'OWN_CATEGORY',
};

_SalesInvoice _$SalesInvoiceFromJson(Map<String, dynamic> json) =>
    _SalesInvoice(
      items:
          (json['items'] as List<dynamic>?)
              ?.map((e) => SalesInvoiceItem.fromJson(e as Map<String, dynamic>))
              .toList() ??
          const <SalesInvoiceItem>[],
      promotionDiscountAmount: json['promotion_discount_amount'] as num?,
      promotions: (json['promotions'] as List<dynamic>?)
          ?.map(
            (e) => SalesInvoicePromotion.fromJson(e as Map<String, dynamic>),
          )
          .toList(),
      sales: json['sales'] == null
          ? null
          : NamedRef.fromJson(json['sales'] as Map<String, dynamic>),
      customer: json['customer'] == null
          ? null
          : NamedRef.fromJson(json['customer'] as Map<String, dynamic>),
    );

Map<String, dynamic> _$SalesInvoiceToJson(_SalesInvoice instance) =>
    <String, dynamic>{
      'items': instance.items.map((e) => e.toJson()).toList(),
      'promotion_discount_amount': ?instance.promotionDiscountAmount,
      'promotions': ?instance.promotions?.map((e) => e.toJson()).toList(),
      'sales': ?instance.sales?.toJson(),
      'customer': ?instance.customer?.toJson(),
    };

_POSSale _$POSSaleFromJson(Map<String, dynamic> json) => _POSSale(
  id: json['id'] as String,
  number: json['number'] as String,
  shiftId: json['shift_id'] as String,
  outletId: json['outlet_id'] as String,
  cashierId: json['cashier_id'] as String,
  transactionDate: json['transaction_date'] as String,
  subtotal: json['subtotal'] as num,
  discountAmount: json['discount_amount'] as num,
  discountPercent: json['discount_percent'] as num? ?? 0,
  taxAmount: json['tax_amount'] as num,
  grandTotal: json['grand_total'] as num,
  tenderedAmount: json['tendered_amount'] as num,
  changeAmount: json['change_amount'] as num,
  status: $enumDecodeNullable(
    _$POSSaleStatusEnumMap,
    json['status'],
    unknownValue: JsonKey.nullForUndefinedEnumValue,
  ),
  createdAt: json['created_at'] as String,
  invoiceId: json['invoice_id'] as String?,
  clientRef: json['client_ref'] as String?,
  paidAt: json['paid_at'] as String?,
  notes: json['notes'] as String?,
  tableNumber: json['table_number'] as String?,
  queueNumber: json['queue_number'] as String?,
  payments: (json['payments'] as List<dynamic>?)
      ?.map((e) => POSSalePayment.fromJson(e as Map<String, dynamic>))
      .toList(),
  invoice: json['invoice'] == null
      ? null
      : SalesInvoice.fromJson(json['invoice'] as Map<String, dynamic>),
  cashier: json['cashier'] == null
      ? null
      : NamedRef.fromJson(json['cashier'] as Map<String, dynamic>),
  serialWarnings: (json['serial_warnings'] as List<dynamic>?)
      ?.map((e) => POSSerialWarning.fromJson(e as Map<String, dynamic>))
      .toList(),
  activityItem: json['activity_item'] == null
      ? null
      : POSSaleActivityItem.fromJson(
          json['activity_item'] as Map<String, dynamic>,
        ),
  activityLinkWarning: json['activity_link_warning'] as String?,
  branchId: json['branch_id'] as String?,
  salesChannel: json['sales_channel'] == null
      ? null
      : NamedRef.fromJson(json['sales_channel'] as Map<String, dynamic>),
);

Map<String, dynamic> _$POSSaleToJson(_POSSale instance) => <String, dynamic>{
  'id': instance.id,
  'number': instance.number,
  'shift_id': instance.shiftId,
  'outlet_id': instance.outletId,
  'cashier_id': instance.cashierId,
  'transaction_date': instance.transactionDate,
  'subtotal': instance.subtotal,
  'discount_amount': instance.discountAmount,
  'discount_percent': instance.discountPercent,
  'tax_amount': instance.taxAmount,
  'grand_total': instance.grandTotal,
  'tendered_amount': instance.tenderedAmount,
  'change_amount': instance.changeAmount,
  'status': _$POSSaleStatusEnumMap[instance.status],
  'created_at': instance.createdAt,
  'invoice_id': instance.invoiceId,
  'client_ref': instance.clientRef,
  'paid_at': instance.paidAt,
  'notes': instance.notes,
  'table_number': instance.tableNumber,
  'queue_number': instance.queueNumber,
  'payments': instance.payments,
  'invoice': instance.invoice,
  'cashier': instance.cashier,
  'serial_warnings': ?instance.serialWarnings,
  'activity_item': ?instance.activityItem,
  'activity_link_warning': ?instance.activityLinkWarning,
  'branch_id': ?instance.branchId,
  'sales_channel': ?instance.salesChannel,
};

const _$POSSaleStatusEnumMap = {
  POSSaleStatus.posted: 'POSTED',
  POSSaleStatus.voided: 'VOID',
};

_POSSaleActivityItem _$POSSaleActivityItemFromJson(Map<String, dynamic> json) =>
    _POSSaleActivityItem(
      id: json['id'] as String,
      typeName: json['type_name'] as String,
      activityDate: json['activity_date'] as String,
      time: json['time'] as String?,
      staffName: json['staff_name'] as String? ?? '',
    );

Map<String, dynamic> _$POSSaleActivityItemToJson(
  _POSSaleActivityItem instance,
) => <String, dynamic>{
  'id': instance.id,
  'type_name': instance.typeName,
  'activity_date': instance.activityDate,
  'time': instance.time,
  'staff_name': instance.staffName,
};

_POSActivityCustomer _$POSActivityCustomerFromJson(Map<String, dynamic> json) =>
    _POSActivityCustomer(
      id: json['id'] as String,
      code: json['code'] as String?,
      name: json['name'] as String,
    );

Map<String, dynamic> _$POSActivityCustomerToJson(
  _POSActivityCustomer instance,
) => <String, dynamic>{
  'id': instance.id,
  'code': instance.code,
  'name': instance.name,
};

_POSActivityItem _$POSActivityItemFromJson(Map<String, dynamic> json) =>
    _POSActivityItem(
      id: json['id'] as String,
      typeName: json['type_name'] as String,
      activityDate: json['activity_date'] as String,
      time: json['time'] as String?,
      status: $enumDecodeNullable(
        _$POSActivityItemStatusEnumMap,
        json['status'],
        unknownValue: JsonKey.nullForUndefinedEnumValue,
      ),
      customer: json['customer'] == null
          ? null
          : POSActivityCustomer.fromJson(
              json['customer'] as Map<String, dynamic>,
            ),
      sales: json['sales'] == null
          ? null
          : NamedRef.fromJson(json['sales'] as Map<String, dynamic>),
      staffName: json['staff_name'] as String? ?? '',
      outletId: json['outlet_id'] as String?,
      outletName: json['outlet_name'] as String?,
      saleCount: (json['sale_count'] as num?)?.toInt() ?? 0,
      chargeCount: (json['charge_count'] as num?)?.toInt() ?? 0,
      paid: json['paid'] as bool?,
    );

Map<String, dynamic> _$POSActivityItemToJson(_POSActivityItem instance) =>
    <String, dynamic>{
      'id': instance.id,
      'type_name': instance.typeName,
      'activity_date': instance.activityDate,
      'time': instance.time,
      'status': _$POSActivityItemStatusEnumMap[instance.status],
      'customer': instance.customer,
      'sales': instance.sales,
      'staff_name': instance.staffName,
      'outlet_id': instance.outletId,
      'outlet_name': instance.outletName,
      'sale_count': instance.saleCount,
      'charge_count': instance.chargeCount,
      'paid': instance.paid,
    };

const _$POSActivityItemStatusEnumMap = {
  POSActivityItemStatus.planned: 'planned',
  POSActivityItemStatus.running: 'running',
  POSActivityItemStatus.done: 'done',
  POSActivityItemStatus.noShow: 'no_show',
};

_POSVisitLine _$POSVisitLineFromJson(Map<String, dynamic> json) =>
    _POSVisitLine(
      chargeId: json['charge_id'] as String,
      product: Product.fromJson(json['product'] as Map<String, dynamic>),
      quantity: json['quantity'] as num,
      unitId: json['unit_id'] as String?,
      unitFactor: json['unit_factor'] as num?,
      note: json['note'] as String?,
      sales: json['sales'] == null
          ? null
          : NamedRef.fromJson(json['sales'] as Map<String, dynamic>),
    );

Map<String, dynamic> _$POSVisitLineToJson(_POSVisitLine instance) =>
    <String, dynamic>{
      'charge_id': instance.chargeId,
      'product': instance.product.toJson(),
      'quantity': instance.quantity,
      'unit_id': ?instance.unitId,
      'unit_factor': ?instance.unitFactor,
      'note': instance.note,
      'sales': instance.sales?.toJson(),
    };

_POSVisitUnavailable _$POSVisitUnavailableFromJson(Map<String, dynamic> json) =>
    _POSVisitUnavailable(
      chargeId: json['charge_id'] as String,
      productName: json['product_name'] as String? ?? '',
    );

Map<String, dynamic> _$POSVisitUnavailableToJson(
  _POSVisitUnavailable instance,
) => <String, dynamic>{
  'charge_id': instance.chargeId,
  'product_name': instance.productName,
};

_POSActivityItemCharges _$POSActivityItemChargesFromJson(
  Map<String, dynamic> json,
) => _POSActivityItemCharges(
  item: POSActivityItem.fromJson(json['item'] as Map<String, dynamic>),
  lines:
      (json['lines'] as List<dynamic>?)
          ?.map((e) => POSVisitLine.fromJson(e as Map<String, dynamic>))
          .toList() ??
      const <POSVisitLine>[],
  unavailable:
      (json['unavailable'] as List<dynamic>?)
          ?.map((e) => POSVisitUnavailable.fromJson(e as Map<String, dynamic>))
          .toList() ??
      const <POSVisitUnavailable>[],
);

Map<String, dynamic> _$POSActivityItemChargesToJson(
  _POSActivityItemCharges instance,
) => <String, dynamic>{
  'item': instance.item.toJson(),
  'lines': instance.lines.map((e) => e.toJson()).toList(),
  'unavailable': instance.unavailable.map((e) => e.toJson()).toList(),
};

_POSCheckoutItemDTO _$POSCheckoutItemDTOFromJson(
  Map<String, dynamic> json,
) => _POSCheckoutItemDTO(
  productId: json['product_id'] as String,
  unitId: json['unit_id'] as String,
  unitFactor: json['unit_factor'] as num?,
  quantity: json['quantity'] as num,
  price: json['price'] as num,
  taxId: json['tax_id'] as String?,
  discountFormula: json['discount_formula'] as String?,
  discountPercent: json['discount_percent'] as num?,
  discountAmount: json['discount_amount'] as num?,
  note: json['note'] as String?,
  manualDiscountFormula: json['manual_discount_formula'] as String?,
  promotions: (json['promotions'] as List<dynamic>?)
      ?.map((e) => POSAppliedPromotionInput.fromJson(e as Map<String, dynamic>))
      .toList(),
  initialDiscountFormula: json['initial_discount_formula'] as String?,
  initialDiscountSource: $enumDecodeNullable(
    _$POSInitialDiscountSourceEnumMap,
    json['initial_discount_source'],
  ),
  initialDiscountLabel: json['initial_discount_label'] as String?,
  excludesHeaderDiscount: json['excludes_header_discount'] as bool?,
  salesId: json['sales_id'] as String?,
  serialNumbers: (json['serial_numbers'] as List<dynamic>?)
      ?.map((e) => POSSerialAssignmentInput.fromJson(e as Map<String, dynamic>))
      .toList(),
  parentLineNo: (json['parent_line_no'] as num?)?.toInt(),
  addonTicketMode: $enumDecodeNullable(
    _$AddonTicketModeEnumMap,
    json['addon_ticket_mode'],
    unknownValue: AddonTicketMode.menu,
  ),
  menuChoices: (json['menu_choices'] as List<dynamic>?)
      ?.map((e) => MenuChoice.fromJson(e as Map<String, dynamic>))
      .toList(),
  activityChargeId: json['activity_charge_id'] as String?,
);

Map<String, dynamic> _$POSCheckoutItemDTOToJson(
  _POSCheckoutItemDTO instance,
) => <String, dynamic>{
  'product_id': instance.productId,
  'unit_id': instance.unitId,
  'unit_factor': ?instance.unitFactor,
  'quantity': instance.quantity,
  'price': instance.price,
  'tax_id': ?instance.taxId,
  'discount_formula': ?instance.discountFormula,
  'discount_percent': ?instance.discountPercent,
  'discount_amount': ?instance.discountAmount,
  'note': ?instance.note,
  'manual_discount_formula': ?instance.manualDiscountFormula,
  'promotions': ?instance.promotions?.map((e) => e.toJson()).toList(),
  'initial_discount_formula': ?instance.initialDiscountFormula,
  'initial_discount_source':
      ?_$POSInitialDiscountSourceEnumMap[instance.initialDiscountSource],
  'initial_discount_label': ?instance.initialDiscountLabel,
  'excludes_header_discount': ?instance.excludesHeaderDiscount,
  'sales_id': ?instance.salesId,
  'serial_numbers': ?instance.serialNumbers?.map((e) => e.toJson()).toList(),
  'parent_line_no': ?instance.parentLineNo,
  'addon_ticket_mode': ?_$AddonTicketModeEnumMap[instance.addonTicketMode],
  'menu_choices': ?instance.menuChoices?.map((e) => e.toJson()).toList(),
  'activity_charge_id': ?instance.activityChargeId,
};

_POSCheckoutDTO _$POSCheckoutDTOFromJson(Map<String, dynamic> json) =>
    _POSCheckoutDTO(
      outletId: json['outlet_id'] as String,
      transactionDate: json['transaction_date'] as String,
      items: (json['items'] as List<dynamic>)
          .map((e) => POSCheckoutItemDTO.fromJson(e as Map<String, dynamic>))
          .toList(),
      payments: (json['payments'] as List<dynamic>)
          .map((e) => POSTenderDTO.fromJson(e as Map<String, dynamic>))
          .toList(),
      shiftId: json['shift_id'] as String?,
      customerId: json['customer_id'] as String?,
      discountAmount: json['discount_amount'] as num?,
      discountPercent: json['discount_percent'] as num?,
      notes: json['notes'] as String?,
      tableNumber: json['table_number'] as String?,
      queueNumber: json['queue_number'] as String?,
      clientRef: json['client_ref'] as String?,
      paidAt: json['paid_at'] as String?,
      salesChannelId: json['sales_channel_id'] as String?,
      salesId: json['sales_id'] as String?,
      activityItemId: json['activity_item_id'] as String?,
      removedChargeIds: (json['removed_charge_ids'] as List<dynamic>?)
          ?.map((e) => e as String)
          .toList(),
      promotions: (json['promotions'] as List<dynamic>?)
          ?.map(
            (e) => POSAppliedPromotionInput.fromJson(e as Map<String, dynamic>),
          )
          .toList(),
      discountOverrides: (json['discount_overrides'] as List<dynamic>?)
          ?.map((e) => POSDiscountOverride.fromJson(e as Map<String, dynamic>))
          .toList(),
      fromQueue: json['from_queue'] as bool?,
    );

Map<String, dynamic> _$POSCheckoutDTOToJson(_POSCheckoutDTO instance) =>
    <String, dynamic>{
      'outlet_id': instance.outletId,
      'transaction_date': instance.transactionDate,
      'items': instance.items.map((e) => e.toJson()).toList(),
      'payments': instance.payments.map((e) => e.toJson()).toList(),
      'shift_id': ?instance.shiftId,
      'customer_id': ?instance.customerId,
      'discount_amount': ?instance.discountAmount,
      'discount_percent': ?instance.discountPercent,
      'notes': ?instance.notes,
      'table_number': ?instance.tableNumber,
      'queue_number': ?instance.queueNumber,
      'client_ref': ?instance.clientRef,
      'paid_at': ?instance.paidAt,
      'sales_channel_id': ?instance.salesChannelId,
      'sales_id': ?instance.salesId,
      'activity_item_id': ?instance.activityItemId,
      'removed_charge_ids': ?instance.removedChargeIds,
      'promotions': ?instance.promotions?.map((e) => e.toJson()).toList(),
      'discount_overrides': ?instance.discountOverrides
          ?.map((e) => e.toJson())
          .toList(),
      'from_queue': ?instance.fromQueue,
    };

_POSPreferences _$POSPreferencesFromJson(Map<String, dynamic> json) =>
    _POSPreferences(
      requireShift: json['require_shift'] as bool,
      taxEnabled: json['tax_enabled'] as bool? ?? false,
      priceIncludesTax: json['price_includes_tax'] as bool? ?? false,
      showTableNumber: json['show_table_number'] as bool? ?? false,
      showQueueNumber: json['show_queue_number'] as bool? ?? false,
      queueNumberAuto: json['queue_number_auto'] as bool? ?? false,
      showProductSalesSummary:
          json['show_product_sales_summary'] as bool? ?? false,
      cashAccountId: json['cash_account_id'] as String?,
      defaultCustomerId: json['default_customer_id'] as String?,
      receiptFooterText: json['receipt_footer_text'] as String?,
      receiptNameMode:
          $enumDecodeNullable(
            _$POSReceiptNameModeEnumMap,
            json['receipt_name_mode'],
            unknownValue: POSReceiptNameMode.outlet,
          ) ??
          POSReceiptNameMode.outlet,
      receiptLayouts: json['receipt_layouts'] == null
          ? const <POSReceiptLayout>[]
          : _readLayouts(json['receipt_layouts']),
    );

Map<String, dynamic> _$POSPreferencesToJson(
  _POSPreferences instance,
) => <String, dynamic>{
  'require_shift': instance.requireShift,
  'tax_enabled': instance.taxEnabled,
  'price_includes_tax': instance.priceIncludesTax,
  'show_table_number': instance.showTableNumber,
  'show_queue_number': instance.showQueueNumber,
  'queue_number_auto': instance.queueNumberAuto,
  'show_product_sales_summary': instance.showProductSalesSummary,
  'cash_account_id': instance.cashAccountId,
  'default_customer_id': instance.defaultCustomerId,
  'receipt_footer_text': instance.receiptFooterText,
  'receipt_name_mode': _$POSReceiptNameModeEnumMap[instance.receiptNameMode]!,
  'receipt_layouts': instance.receiptLayouts.map((e) => e.toJson()).toList(),
};

const _$POSReceiptNameModeEnumMap = {
  POSReceiptNameMode.outlet: 'OUTLET',
  POSReceiptNameMode.company: 'COMPANY',
  POSReceiptNameMode.both: 'BOTH',
};

_POSReceiptRow _$POSReceiptRowFromJson(Map<String, dynamic> json) =>
    _POSReceiptRow(
      slot: $enumDecode(_$POSReceiptSlotEnumMap, json['slot']),
      text: json['text'] as String,
      align:
          $enumDecodeNullable(
            _$POSReceiptAlignEnumMap,
            json['align'],
            unknownValue: POSReceiptAlign.left,
          ) ??
          POSReceiptAlign.left,
      bold: json['bold'] as bool? ?? false,
    );

Map<String, dynamic> _$POSReceiptRowToJson(_POSReceiptRow instance) =>
    <String, dynamic>{
      'slot': _$POSReceiptSlotEnumMap[instance.slot]!,
      'text': instance.text,
      'align': _$POSReceiptAlignEnumMap[instance.align]!,
      'bold': instance.bold,
    };

const _$POSReceiptSlotEnumMap = {
  POSReceiptSlot.top: 'top',
  POSReceiptSlot.item: 'item',
  POSReceiptSlot.bottom: 'bottom',
};

const _$POSReceiptAlignEnumMap = {
  POSReceiptAlign.left: 'left',
  POSReceiptAlign.center: 'center',
  POSReceiptAlign.right: 'right',
};

_POSReceiptLayout _$POSReceiptLayoutFromJson(Map<String, dynamic> json) =>
    _POSReceiptLayout(
      id: json['id'] as String? ?? '',
      name: json['name'] as String? ?? '',
      branchIds:
          (json['branch_ids'] as List<dynamic>?)
              ?.map((e) => e as String)
              .toList() ??
          const <String>[],
      outletIds:
          (json['outlet_ids'] as List<dynamic>?)
              ?.map((e) => e as String)
              .toList() ??
          const <String>[],
      hidden: json['hidden'] == null
          ? const <POSReceiptPart>[]
          : _readParts(json['hidden']),
      nameMode: _readNameMode(json['name_mode']),
      rows: json['rows'] == null
          ? const <POSReceiptRow>[]
          : _readRows(json['rows']),
    );

Map<String, dynamic> _$POSReceiptLayoutToJson(
  _POSReceiptLayout instance,
) => <String, dynamic>{
  'id': instance.id,
  'name': instance.name,
  'branch_ids': instance.branchIds,
  'outlet_ids': instance.outletIds,
  'hidden': instance.hidden.map((e) => _$POSReceiptPartEnumMap[e]!).toList(),
  'name_mode': ?_$POSReceiptNameModeEnumMap[instance.nameMode],
  'rows': instance.rows.map((e) => e.toJson()).toList(),
};

const _$POSReceiptPartEnumMap = {
  POSReceiptPart.outlet: 'outlet',
  POSReceiptPart.cashier: 'cashier',
  POSReceiptPart.table: 'table',
  POSReceiptPart.queue: 'queue',
  POSReceiptPart.itemNote: 'item_note',
};

_POSReceiptLogo _$POSReceiptLogoFromJson(Map<String, dynamic> json) =>
    _POSReceiptLogo(
      version: json['version'] as String,
      columns: (json['columns'] as num).toInt(),
      width: (json['width'] as num).toInt(),
      height: (json['height'] as num).toInt(),
      escpos: json['escpos'] as String,
      png: json['png'] as String,
    );

Map<String, dynamic> _$POSReceiptLogoToJson(_POSReceiptLogo instance) =>
    <String, dynamic>{
      'version': instance.version,
      'columns': instance.columns,
      'width': instance.width,
      'height': instance.height,
      'escpos': instance.escpos,
      'png': instance.png,
    };

_POSTenderDTO _$POSTenderDTOFromJson(Map<String, dynamic> json) =>
    _POSTenderDTO(
      method: json['method'] as String,
      amount: json['amount'] as num,
      accountId: json['account_id'] as String?,
      reference: json['reference'] as String?,
    );

Map<String, dynamic> _$POSTenderDTOToJson(_POSTenderDTO instance) =>
    <String, dynamic>{
      'method': instance.method,
      'amount': instance.amount,
      'account_id': ?instance.accountId,
      'reference': ?instance.reference,
    };

_POSQuickCustomerDTO _$POSQuickCustomerDTOFromJson(Map<String, dynamic> json) =>
    _POSQuickCustomerDTO(
      name: json['name'] as String,
      phone: json['phone'] as String?,
      email: json['email'] as String?,
      attributes: json['attributes'] as Map<String, dynamic>?,
    );

Map<String, dynamic> _$POSQuickCustomerDTOToJson(
  _POSQuickCustomerDTO instance,
) => <String, dynamic>{
  'name': instance.name,
  'phone': ?instance.phone,
  'email': ?instance.email,
  'attributes': ?instance.attributes,
};

_POSQuickProductDTO _$POSQuickProductDTOFromJson(Map<String, dynamic> json) =>
    _POSQuickProductDTO(
      name: json['name'] as String,
      sellPrice: json['sell_price'] as num,
      unitId: json['unit_id'] as String?,
      barcode: json['barcode'] as String?,
    );

Map<String, dynamic> _$POSQuickProductDTOToJson(_POSQuickProductDTO instance) =>
    <String, dynamic>{
      'name': instance.name,
      'sell_price': instance.sellPrice,
      'unit_id': ?instance.unitId,
      'barcode': ?instance.barcode,
    };

_POSCatalogResponse _$POSCatalogResponseFromJson(Map<String, dynamic> json) =>
    _POSCatalogResponse(
      version: json['version'] as String? ?? '',
      unchanged: json['unchanged'] as bool? ?? false,
      products:
          (json['products'] as List<dynamic>?)
              ?.map((e) => Product.fromJson(e as Map<String, dynamic>))
              .toList() ??
          const <Product>[],
      next: json['next'] as String?,
      syncedAt: json['synced_at'] as String? ?? '',
    );

Map<String, dynamic> _$POSCatalogResponseToJson(_POSCatalogResponse instance) =>
    <String, dynamic>{
      'version': instance.version,
      'unchanged': instance.unchanged,
      'products': instance.products.map((e) => e.toJson()).toList(),
      'next': instance.next,
      'synced_at': instance.syncedAt,
    };
