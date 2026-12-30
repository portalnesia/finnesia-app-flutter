/*
 * Copyright (c) Portalnesia - All Rights Reserved
 * Unauthorized copying of this file, via any medium is strictly prohibited
 * Proprietary and confidential
 * Written by Putu Aditya <aditya@portalnesia.com>
 */

import '../../addon.dart';
import '../../booking.dart';
import '../../forms.dart';
import '../../master_data.dart';
import '../../pos.dart';
import '../../pos_promotion.dart';
import '../../pos_serial.dart';
import '../../product.dart';
import '../../pos_shift.dart';
import '../endpoint.dart';
import '../http_method.dart';
import '../page.dart';
import '../parsers.dart';
import '../response.dart';

String _nextQueueNumber(Object? data) =>
    (data as Map<String, dynamic>)['next_queue_number'] as String;

ActivityItemPage _activityItems(Object? data, PaginationMeta meta) {
  final json = data as Map<String, dynamic>;
  final items = json['items'];
  return ActivityItemPage(
    enabled: json['enabled'] as bool,
    // A Go nil slice marshals to `null`.
    items: items == null
        ? const []
        : parseList(POSActivityItem.fromJson)(items),
    nextCursor: meta.nextCursor,
    unpaidCount: meta.unpaidCount ?? 0,
  );
}

/// The marker a device that understands sales channels sends to both offline syncs
/// ([PosApi.promotions], [PosApi.priceAdjustments]). Without it the server answers as it does for
/// an older device: no channel list, only the rows and promotions of every channel (or Langsung).
const posSalesChannelsQuery = <String, Object?>{'sales_channels': '1'};

/// The marker a device that sells in other units than the product's own sends to
/// [PosApi.priceAdjustments] and [PosApi.activityItem]. Without it the server leaves out the rows
/// that price another unit, and answers a billed line in the product's own unit.
const posUnitsQuery = <String, Object?>{'units': '1'};

/// `finnesia-monorepo/packages/shared/src/api/all-endpoints/pos.ts` — only the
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

  // The chosen logo as printer dots for `?columns=` (32, 33, 40, 42, 48). Null when the company
  // prints without one or its file cannot be read as a picture: an answer, not a malformed one.
  static final settingsReceiptLogo = ReadEndpoint<POSReceiptLogo?>(
    '/api/v1/pos/settings/receipt-logo',
    parseOrNull(POSReceiptLogo.fromJson),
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

  // Go can send `null` for an empty cashier list.
  static final shiftsCashiers = ReadEndpoint<List<POSShiftCashier>>(
    '/api/v1/pos/shifts/cashiers',
    (data) => data == null
        ? <POSShiftCashier>[]
        : parseList(POSShiftCashier.fromJson)(data),
  );

  // Paged: the history screen scrolls it. Newest first, which is the server's default order.
  static final shiftsList = PagedEndpoint<POSShift>(
    '/api/v1/pos/shifts',
    parseList(POSShift.fromJson),
  );

  // The forms to fill while opening or closing a shift (`?stage=open|close`). Empty while no
  // template is placed there or the Forms add-on is off.
  static final shiftForms = ReadEndpoint<List<POSShiftForm>>(
    '/api/v1/pos/shift-forms',
    (data) => data == null
        ? <POSShiftForm>[]
        : parseList(POSShiftForm.fromJson)(data),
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

  // A shift with no cash movements can return `null` from a Go nil slice.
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

  // The contact attributes the customer form asks. Null while there is no active template or the
  // Forms add-on is off: the form then asks what it always did.
  static final customerAttributes = ReadEndpoint<ContactAttributesDefinition?>(
    '/api/v1/pos/customers/attributes',
    parseOrNull(ContactAttributesDefinition.fromJson),
  );

  // The activity items of one day a sale can be paid for, by time, the ones without a time last.
  // Query: `outlet_id` and `date` (the device's `YYYY-MM-DD`), both required, and `q`. Not behind the add-on gate, so an off add-on answers
  // `enabled: false` instead of refusing.
  static final activityItems = MetaEndpoint<ActivityItemPage>(
    '/api/v1/pos/activity-items',
    _activityItems,
  );

  // One activity item with the lines its workers billed and nobody paid (`?outlet_id=`), each with
  // the product as the outlet's catalogue lists it. Takes [posUnitsQuery].
  static final activityItem = ReadEndpointP<ById, POSActivityItemCharges>(
    (p) => '/api/v1/pos/activity-items/${Uri.encodeComponent(p.id)}',
    parseObject(POSActivityItemCharges.fromJson),
  );

  // The online bookings of the outlet's branch (`?outlet_id=`), under the cashier permission only.
  // Not behind the add-on gate: an off add-on answers `enabled: false`.
  static final bookingInbox = ReadEndpoint<BookingInbox>(
    '/api/v1/pos/booking-inbox',
    parseObject(BookingInbox.fromJson),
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
  // Both syncs above take [posSalesChannelsQuery] next to `outlet_id`; [priceAdjustments] takes
  // [posUnitsQuery] too.

  // Every product the company sells, page by page, to find a scanned code offline: `?version=` is
  // the one the device holds, `after` the `next` of the page before.
  static final catalog = ReadEndpoint<POSCatalogResponse>(
    '/api/v1/pos/catalog',
    parseObject(POSCatalogResponse.fromJson),
  );

  // The add-on groups the till offers with its menus (`?outlet_id=`), cached to sell offline.
  static final menuOptions = ReadEndpoint<POSMenuOptionsResponse>(
    '/api/v1/pos/menu-options',
    parseObject(POSMenuOptionsResponse.fromJson),
  );

  // What the till keeps to pick numbers offline, per place: `outlet_id` (and the shift's
  // `warehouse_id`), or `warehouse_id` alone; neither is a 400. `since` (the last `synced_at`)
  // asks for the delta. `enabled: false` is the add-on switched off: the till drops its cache.
  // Not behind the add-on gate, so an off add-on answers instead of refusing.
  static final serialNumbers = ReadEndpoint<POSSerialSyncResponse>(
    '/api/v1/pos/serial-numbers',
    parseObject(POSSerialSyncResponse.fromJson),
  );

  // A scan online: `code` matches a number exactly, across products, among those with stock in
  // the place's warehouse. Same place query as [serialNumbers].
  static final serialNumbersLookup = ReadEndpoint<List<POSSerialNumber>>(
    '/api/v1/pos/serial-numbers/lookup',
    parseList(POSSerialNumber.fromJson),
  );

  static final stock = ReadEndpoint<Map<String, num>>(
    '/api/v1/pos/stock',
    parseStock,
  );
}
