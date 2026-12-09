/*
 * Copyright (c) Portalnesia - All Rights Reserved
 * Unauthorized copying of this file, via any medium is strictly prohibited
 * Proprietary and confidential
 * Written by Putu Aditya <aditya@portalnesia.com>
 */

import '../../master_data.dart';
import '../../pos.dart';
import '../../pos_promotion.dart';
import '../../product.dart';
import '../../pos_shift.dart';
import '../endpoint.dart';
import '../http_method.dart';
import '../parsers.dart';

String _nextQueueNumber(Object? data) =>
    (data as Map<String, dynamic>)['next_queue_number'] as String;

/// `finnesia-monorepo/packages/shared/src/api/all-endpoints/pos.ts` — only the 17
/// endpoints the POS uses; device, void and settings-update are the web app's.
///
/// Every entry carries its own request and response types, so a payload of the wrong shape
/// is a compile error at the call site (`api-client/README.md` §1).
abstract final class PosApi {
  static final queueNext = ReadEndpoint<String>(
    '/api/v1/pos/queue/next',
    _nextQueueNumber,
  );

  static final salesCheckout = WriteEndpoint<POSCheckoutDTO, POSSale>(
    HttpMethod.post,
    '/api/v1/pos/sales/checkout',
    parseObject(POSSale.fromJson),
    (dto) => dto.toJson(),
  );

  // Paged: the shift screen scrolls it, so the cursor of the next page comes with the rows.
  static final salesList = PagedEndpoint<POSSale>(
    '/api/v1/pos/sales',
    parseList(POSSale.fromJson),
  );

  // Without `invoice` (the goods sold): the sale detail screen adds that model.
  static final salesGet = ReadEndpointP<ById, POSSale>(
    (p) => '/api/v1/pos/sales/${Uri.encodeComponent(p.id)}',
    parseObject(POSSale.fromJson),
  );

  static final settingsGet = ReadEndpoint<POSPreferences>(
    '/api/v1/pos/settings',
    parseObject(POSPreferences.fromJson),
  );

  // Null when no shift is open: that is an answer, not a malformed response.
  static final shiftsGetActive = ReadEndpoint<POSShift?>(
    '/api/v1/pos/shifts/active',
    parseOrNull(POSShift.fromJson),
  );

  static final shiftsGetSummary = ReadEndpointP<ById, ShiftSummaryResponse>(
    (p) => '/api/v1/pos/shifts/${Uri.encodeComponent(p.id)}',
    parseObject(ShiftSummaryResponse.fromJson),
  );

  // Paged: the history screen scrolls it. Newest first, which is the server's default order.
  static final shiftsList = PagedEndpoint<POSShift>(
    '/api/v1/pos/shifts',
    parseList(POSShift.fromJson),
  );

  static final shiftsOpen = WriteEndpoint<OpenShiftDTO, POSShift>(
    HttpMethod.post,
    '/api/v1/pos/shifts/open',
    parseObject(POSShift.fromJson),
    (dto) => dto.toJson(),
  );

  static final shiftsClose = WriteEndpointP<ById, CloseShiftDTO, POSShift>(
    HttpMethod.post,
    (p) => '/api/v1/pos/shifts/${Uri.encodeComponent(p.id)}/close',
    parseObject(POSShift.fromJson),
    (dto) => dto.toJson(),
  );

  // The only POS list endpoint the server does not paginate, so a drawer with no movements
  // arrives as `{"data":null}` (a Go nil slice) instead of `[]`. Null here means "none", the
  // same reading `parseStrings` and `ShiftSummaryResponse` give the collections Go nils.
  static final shiftsCashMovements = ReadEndpointP<ById, List<POSCashMovement>>(
    (p) => '/api/v1/pos/shifts/${Uri.encodeComponent(p.id)}/cash-movements',
    (data) => data == null
        ? <POSCashMovement>[]
        : parseList(POSCashMovement.fromJson)(data),
  );

  // The response carries nothing.
  static final shiftsRecordCashMovement =
      WriteEndpointP<ById, CashMovementDTO, void>(
        HttpMethod.post,
        (p) => '/api/v1/pos/shifts/${Uri.encodeComponent(p.id)}/cash-movement',
        parseNothing,
        (dto) => dto.toJson(),
      );

  // Adding a product or a customer from the till (`pos.quick_create`): create only, a narrow
  // body. The till's cashier role holds `pos.quick_create` and not the master permissions, so
  // these, not `/master/contacts`, are the routes it may post to.
  static final productsCreate = WriteEndpoint<POSQuickProductDTO, Product>(
    HttpMethod.post,
    '/api/v1/pos/products',
    parseObject(Product.fromJson),
    (dto) => dto.toJson(),
  );

  static final customersCreate = WriteEndpoint<POSQuickCustomerDTO, Contact>(
    HttpMethod.post,
    '/api/v1/pos/customers',
    parseObject(Contact.fromJson),
    (dto) => dto.toJson(),
  );

  // What the till keeps to price offline, per outlet (`?outlet_id=`): the promotions that may
  // apply there (upcoming ones included) and the price adjustments of the outlet's branch.
  // `enabled: false` is the add-on switched off: the till drops its cache.
  static final promotions = ReadEndpoint<POSPromotionSyncResponse>(
    '/api/v1/pos/promotions',
    parseObject(POSPromotionSyncResponse.fromJson),
  );

  static final priceAdjustments = ReadEndpoint<POSPriceAdjustmentSyncResponse>(
    '/api/v1/pos/price-adjustments',
    parseObject(POSPriceAdjustmentSyncResponse.fromJson),
  );

  static final stock = ReadEndpoint<Map<String, num>>(
    '/api/v1/pos/stock',
    parseStock,
  );
}
