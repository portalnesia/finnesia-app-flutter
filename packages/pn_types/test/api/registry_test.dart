/*
 * Copyright (c) Portalnesia - All Rights Reserved
 * Unauthorized copying of this file, via any medium is strictly prohibited
 * Proprietary and confidential
 * Written by Putu Aditya <aditya@portalnesia.com>
 */

import 'dart:convert';

import 'package:pn_types/src/api/client.dart';
import 'package:pn_types/src/api/endpoint.dart';
import 'package:pn_types/src/api/endpoints/activity.dart';
import 'package:pn_types/src/api/endpoints/auth.dart';
import 'package:pn_types/src/api/endpoints/features.dart';
import 'package:pn_types/src/api/endpoints/forms.dart';
import 'package:pn_types/src/api/endpoints/master.dart';
import 'package:pn_types/src/api/endpoints/notification.dart';
import 'package:pn_types/src/api/endpoints/push_token.dart';
import 'package:pn_types/src/api/endpoints/pos.dart';
import 'package:pn_types/src/api/endpoints/products.dart';
import 'package:pn_types/src/api/endpoints/realtime.dart';
import 'package:pn_types/src/api/endpoints/team.dart';
import 'package:pn_types/src/api/endpoints/tenant.dart';
import 'package:pn_types/src/api/http_method.dart';
import 'package:pn_types/src/api/transport.dart';
import 'package:pn_types/src/api/transport_fake.dart';
import 'package:pn_types/src/forms.dart';
import 'package:pn_types/src/pos.dart';
import 'package:pn_types/src/pos_serial.dart';
import 'package:pn_types/src/pos_shift.dart';
import 'package:test/test.dart';

// Methods and paths come from the monorepo registry (`packages/shared/src/api/all-endpoints/`).
// `:id` marks a path parameter.

// The parameter used when a path has one. Not a real id: it lets the test tell a built path
// from a template and check that the parameter was actually substituted.
const id = 'ID';

typedef Row = ({
  String key,
  HttpMethod method,
  String path,
  HttpMethod actualMethod,
  String actualPath,
});

Row read(String key, String path, ReadEndpoint<Object?> e) => (
  key: key,
  method: HttpMethod.get,
  path: path,
  actualMethod: e.method,
  actualPath: e.path,
);

Row paged(String key, String path, PagedEndpoint<Object?> e) => (
  key: key,
  method: HttpMethod.get,
  path: path,
  actualMethod: e.method,
  actualPath: e.path,
);

Row pagedP(String key, String path, PagedEndpointP<ById, Object?> e) => (
  key: key,
  method: HttpMethod.get,
  path: path.replaceAll(':id', id),
  actualMethod: e.method,
  actualPath: e.buildPath((id: id)),
);

Row withMeta(String key, String path, MetaEndpoint<Object?> e) => (
  key: key,
  method: HttpMethod.get,
  path: path,
  actualMethod: e.method,
  actualPath: e.path,
);

Row readP(String key, String path, ReadEndpointP<ById, Object?> e) => (
  key: key,
  method: HttpMethod.get,
  path: path.replaceAll(':id', id),
  actualMethod: e.method,
  actualPath: e.buildPath((id: id)),
);

Row write(
  String key,
  HttpMethod method,
  String path,
  WriteEndpoint<Object?, Object?> e,
) => (
  key: key,
  method: method,
  path: path,
  actualMethod: e.method,
  actualPath: e.path,
);

Row writeP(
  String key,
  HttpMethod method,
  String path,
  WriteEndpointP<ById, Object?, Object?> e,
) => (
  key: key,
  method: method,
  path: path.replaceAll(':id', id),
  actualMethod: e.method,
  actualPath: e.buildPath((id: id)),
);

Row activityItemWrite(
  String key,
  String path,
  WriteEndpointP<ActivityItemRef, Object?, Object?> e,
) => (
  key: key,
  method: HttpMethod.post,
  path: path.replaceAll(':typeId', 'TYPE').replaceAll(':id', id),
  actualMethod: e.method,
  actualPath: e.buildPath((typeId: 'TYPE', id: id)),
);

TransportResponse answer(String body) => TransportResponse(
  status: 200,
  headers: {'content-type': 'application/json'},
  body: body,
);

({ApiClient client, FakeApiTransport transport}) makeClient(String body) {
  final transport = FakeApiTransport()..respond(answer(body));
  return (
    client: ApiClient(transport: transport, language: () => 'id'),
    transport: transport,
  );
}

// A recorded sale as the API sends it, for the tests that read one back.
const saleJson = '''
{"id":"x1","number":"POS-0001","shift_id":"s1","outlet_id":"o1","cashier_id":"u1",
 "transaction_date":"2026-09-20","subtotal":15000,"discount_amount":0,"tax_amount":0,
 "grand_total":15000,"tendered_amount":20000,"change_amount":5000,
 "status":"POSTED","created_at":"2026-09-20T03:00:00Z"}''';

// An open drawer as the API sends it.
const shiftJson = '''
{"id":"s1","number":"SHF-001","cashier_id":"u1","outlet_id":"o1",
 "opened_at":"2026-09-20T01:00:00Z","opening_cash":100000,"total_sales":15000,
 "total_transactions":1}''';

void main() {
  final rows = <Row>[
    read('auth.me', '/api/auth/me', AuthApi.me),
    read('features.company', '/api/v1/company-features', FeaturesApi.company),
    read(
      'master.categories.list',
      '/api/v1/master/categories',
      MasterApi.categoriesList,
    ),
    read('master.coa.list', '/api/v1/master/coa', MasterApi.coaList),
    paged(
      'master.contacts.list',
      '/api/v1/master/contacts',
      MasterApi.contactsList,
    ),
    readP(
      'master.contacts.get',
      '/api/v1/master/contacts/:id',
      MasterApi.contactsGet,
    ),
    read('master.units.list', '/api/v1/master/units', MasterApi.unitsList),
    read(
      'master.paymentMethods.list',
      '/api/v1/master/payment-methods',
      MasterApi.paymentMethodsList,
    ),
    read('pos.queue.next', '/api/v1/pos/queue/next', PosApi.queueNext),
    write(
      'pos.products.create',
      HttpMethod.post,
      '/api/v1/pos/products',
      PosApi.productsCreate,
    ),
    write(
      'pos.customers.create',
      HttpMethod.post,
      '/api/v1/pos/customers',
      PosApi.customersCreate,
    ),
    read(
      'pos.customerAttributes',
      '/api/v1/pos/customers/attributes',
      PosApi.customerAttributes,
    ),
    read('pos.shiftForms', '/api/v1/pos/shift-forms', PosApi.shiftForms),
    withMeta(
      'pos.activityItems',
      '/api/v1/pos/activity-items',
      PosApi.activityItems,
    ),
    readP(
      'pos.activityItem',
      '/api/v1/pos/activity-items/:id',
      PosApi.activityItem,
    ),
    write(
      'pos.sales.checkout',
      HttpMethod.post,
      '/api/v1/pos/sales/checkout',
      PosApi.salesCheckout,
    ),
    paged('pos.sales.list', '/api/v1/pos/sales', PosApi.salesList),
    readP('pos.sales.get', '/api/v1/pos/sales/:id', PosApi.salesGet),
    read('pos.settings.get', '/api/v1/pos/settings', PosApi.settingsGet),
    read(
      'pos.settings.receiptLogo',
      '/api/v1/pos/settings/receipt-logo',
      PosApi.settingsReceiptLogo,
    ),
    read(
      'pos.shifts.getActive',
      '/api/v1/pos/shifts/active',
      PosApi.shiftsGetActive,
    ),
    readP(
      'pos.shifts.getSummary',
      '/api/v1/pos/shifts/:id',
      PosApi.shiftsGetSummary,
    ),
    read(
      'pos.shifts.cashiers',
      '/api/v1/pos/shifts/cashiers',
      PosApi.shiftsCashiers,
    ),
    paged('pos.shifts.list', '/api/v1/pos/shifts', PosApi.shiftsList),
    write(
      'pos.shifts.open',
      HttpMethod.post,
      '/api/v1/pos/shifts/open',
      PosApi.shiftsOpen,
    ),
    writeP(
      'pos.shifts.close',
      HttpMethod.post,
      '/api/v1/pos/shifts/:id/close',
      PosApi.shiftsClose,
    ),
    readP(
      'pos.shifts.cashMovements',
      '/api/v1/pos/shifts/:id/cash-movements',
      PosApi.shiftsCashMovements,
    ),
    writeP(
      'pos.shifts.recordCashMovement',
      HttpMethod.post,
      '/api/v1/pos/shifts/:id/cash-movement',
      PosApi.shiftsRecordCashMovement,
    ),
    read('pos.stock', '/api/v1/pos/stock', PosApi.stock),
    read('pos.promotions', '/api/v1/pos/promotions', PosApi.promotions),
    read('pos.menuOptions.get', '/api/v1/pos/menu-options', PosApi.menuOptions),
    read(
      'pos.serialNumbers',
      '/api/v1/pos/serial-numbers',
      PosApi.serialNumbers,
    ),
    read(
      'pos.serialNumbersLookup',
      '/api/v1/pos/serial-numbers/lookup',
      PosApi.serialNumbersLookup,
    ),
    readP('products.get', '/api/v1/products/:id', ProductsApi.get),
    read('products.byCode', '/api/v1/products/by-code', ProductsApi.byCode),
    read('pos.catalog', '/api/v1/pos/catalog', PosApi.catalog),
    read(
      'master.preferences',
      '/api/v1/master/preferences',
      MasterApi.preferences,
    ),
    read(
      'pos.priceAdjustments',
      '/api/v1/pos/price-adjustments',
      PosApi.priceAdjustments,
    ),
    paged('products.list', '/api/v1/products', ProductsApi.list),
    pagedP(
      'forms.catalogs.items.list',
      '/api/v1/forms/catalogs/:id/items',
      FormsApi.catalogItems,
    ),
    readP('tenant.outlets.get', '/api/v1/outlets/:id', TenantApi.outletsGet),
    read(
      'team.permissions.my',
      '/api/v1/team/my-permissions',
      TeamApi.permissionsMy,
    ),
    read('notification.list', '/api/v1/notifications', NotificationApi.list),
    read(
      'notification.unreadCount',
      '/api/v1/notifications/unread-count',
      NotificationApi.unreadCount,
    ),
    write(
      'notification.markRead',
      HttpMethod.post,
      '/api/v1/notifications/mark-read',
      NotificationApi.markRead,
    ),
    write(
      'notification.open',
      HttpMethod.post,
      '/api/v1/notifications/open',
      NotificationApi.open,
    ),
    write(
      'pushToken.register',
      HttpMethod.post,
      '/api/v1/push-tokens',
      PushTokenApi.register,
    ),
    write(
      'pushToken.unregister',
      HttpMethod.post,
      '/api/v1/push-tokens/unregister',
      PushTokenApi.unregister,
    ),
    read('pos.bookingInbox', '/api/v1/pos/booking-inbox', PosApi.bookingInbox),
    write(
      'realtime.ticket',
      HttpMethod.post,
      '/api/v1/realtime/ticket',
      RealtimeApi.ticket,
    ),
    activityItemWrite(
      'activity.items.confirm',
      '/api/v1/activity-schedule/schedule/:typeId/items/:id/confirm',
      ActivityApi.confirm,
    ),
    activityItemWrite(
      'activity.items.reject',
      '/api/v1/activity-schedule/schedule/:typeId/items/:id/reject',
      ActivityApi.reject,
    ),
  ];

  group('the registry table', () {
    test('has the 52 endpoints the POS uses', () {
      expect(rows, hasLength(52));
    });

    test(
      'declares every endpoint with the method and path of the source registry',
      () {
        for (final r in rows) {
          expect(r.actualMethod, r.method, reason: r.key);
          expect(r.actualPath, r.path, reason: r.key);
        }
      },
    );

    // Method AND path: `master.contacts` is a GET and a POST on one path.
    test('has no two endpoints on the same method and path', () {
      final seen = <String>{};
      for (final r in rows) {
        expect(
          seen.add('${r.actualMethod.wire} ${r.actualPath}'),
          isTrue,
          reason: r.key,
        );
      }
    });

    test('has no duplicate keys', () {
      expect(rows.map((r) => r.key).toSet(), hasLength(rows.length));
    });

    // A path is a path on the tenant host, never an absolute URL: the host comes from
    // pairing, and a template that leaked through would be a request to `/things/:id`.
    test('builds only relative API paths, with no placeholder left', () {
      for (final r in rows) {
        expect(r.actualPath, startsWith('/api/'), reason: r.key);
        expect(r.actualPath, isNot(contains(':')), reason: r.key);
        expect(r.actualPath, isNot(contains('?')), reason: r.key);
      }
    });
  });

  group('a path parameter', () {
    // The id is not trusted: it becomes one segment, whatever it contains.
    const nasty = 'a b/c?d#e';
    const encoded = 'a%20b%2Fc%3Fd%23e';

    test('is encoded into a single path segment', () {
      final paths = [
        PosApi.salesGet.buildPath((id: nasty)),
        PosApi.shiftsGetSummary.buildPath((id: nasty)),
        PosApi.shiftsClose.buildPath((id: nasty)),
        PosApi.shiftsCashMovements.buildPath((id: nasty)),
        PosApi.shiftsRecordCashMovement.buildPath((id: nasty)),
        TenantApi.outletsGet.buildPath((id: nasty)),
        MasterApi.contactsGet.buildPath((id: nasty)),
        ProductsApi.get.buildPath((id: nasty)),
      ];

      for (final p in paths) {
        expect(p, contains(encoded), reason: p);
        expect(p, isNot(contains(' ')), reason: p);
        expect(p, isNot(contains('?')), reason: p);
        expect(p, isNot(contains('#')), reason: p);
        // Read back as a URL, the id is exactly one segment — its slash did not split it.
        expect(Uri.parse(p).pathSegments, contains(nasty), reason: p);
      }
    });
  });

  group('through the real registry', () {
    test(
      'checkout posts its DTO as the JSON body and returns the sale',
      () async {
        final t = makeClient('{"data":$saleJson}');

        final sale = await PosApi.salesCheckout(
          t.client,
          const POSCheckoutDTO(
            outletId: 'o1',
            transactionDate: '2026-09-20',
            items: [
              POSCheckoutItemDTO(
                productId: 'p1',
                unitId: 'u1',
                quantity: 2,
                price: 7500,
              ),
            ],
            payments: [POSTenderDTO(method: 'CASH', amount: 20000)],
            clientRef: '01J8ZV0000000000000000ABCD',
          ),
        );

        expect(sale.number, 'POS-0001');
        expect(sale.changeAmount, 5000);
        final sent = t.transport.requests.single;
        expect(sent.method, HttpMethod.post);
        expect(sent.path, '/api/v1/pos/sales/checkout');
        expect(jsonDecode(sent.body!), {
          'outlet_id': 'o1',
          'transaction_date': '2026-09-20',
          'items': [
            {'product_id': 'p1', 'unit_id': 'u1', 'quantity': 2, 'price': 7500},
          ],
          'payments': [
            {'method': 'CASH', 'amount': 20000},
          ],
          'client_ref': '01J8ZV0000000000000000ABCD',
        });
      },
    );

    test(
      'answering a booking sends nothing but the reason to refuse',
      () async {
        const item = (typeId: 't 1', id: 'i1');
        final yes = makeClient('{"data":{}}');
        await ActivityApi.confirm(yes.client, item, null);
        final no = makeClient('{"data":{}}');
        await ActivityApi.reject(no.client, item, 'Penuh');

        expect(
          yes.transport.requests.single.path,
          '/api/v1/activity-schedule/schedule/t%201/items/i1/confirm',
        );
        expect(yes.transport.requests.single.body, isNull);
        expect(jsonDecode(no.transport.requests.single.body!), {
          'reason': 'Penuh',
        });
      },
    );

    test('the realtime ticket comes back as the ticket alone', () async {
      final t = makeClient('{"data":{"ticket":"tkt","expires_in":30}}');

      expect(await RealtimeApi.ticket(t.client, null), 'tkt');
      expect(t.transport.requests.single.body, isNull);
    });

    test('the POS settings come back as POSPreferences', () async {
      final t = makeClient(
        '{"data":{"require_shift":true,"show_table_number":true}}',
      );

      final settings = await PosApi.settingsGet(t.client);

      expect(settings.requireShift, isTrue);
      expect(settings.showTableNumber, isTrue);
      expect(settings.showQueueNumber, isFalse);
    });

    test(
      'the receipt logo comes back as POSReceiptLogo, for the columns asked',
      () async {
        final t = makeClient(
          '{"data":{"version":"v1","columns":42,"width":336,"height":128,'
          '"escpos":"G2EB","png":"iVBO"}}',
        );

        final logo = await PosApi.settingsReceiptLogo(
          t.client,
          query: {'columns': 42},
        );

        expect(logo, isNotNull);
        expect(logo!.version, 'v1');
        expect(logo.columns, 42);
        expect(logo.width, 336);
        expect(logo.height, 128);
        expect(logo.escpos, 'G2EB');
        expect(logo.png, 'iVBO');
        expect(
          t.transport.requests.single.path,
          '/api/v1/pos/settings/receipt-logo?columns=42',
        );
      },
    );

    // No logo chosen, none uploaded, or a file the server could not read as a picture: an answer,
    // not a malformed response.
    test('no receipt logo comes back as null', () async {
      final t = makeClient('{"data":null}');

      final logo = await PosApi.settingsReceiptLogo(
        t.client,
        query: {'columns': 32},
      );

      expect(logo, isNull);
    });

    test('the sales of a shift come back as POSSales', () async {
      final t = makeClient(
        '{"data":[$saleJson],"meta":{"next_cursor":"cur_9"}}',
      );

      final sales = await PosApi.salesList(
        t.client,
        query: {'shift_id': 's1', 'page_size': 50},
      );

      expect(sales.items.single.number, 'POS-0001');
      expect(sales.nextCursor, 'cur_9');
      expect(
        t.transport.requests.single.path,
        '/api/v1/pos/sales?shift_id=s1&page_size=50',
      );
    });

    test('the activity items come back with the add-on state and the count '
        'of the whole day', () async {
      final t = makeClient(
        '{"data":{"enabled":true,"items":[{"id":"ai_1","type_name":"Janji Temu",'
        '"activity_date":"2026-12-21","time":"09:00","status":"planned",'
        '"customer":{"id":"c1","code":"P-001","name":"Budi"},'
        '"sales":{"id":"s1","name":"Dr. Dewi"},"staff_name":"Dr. Dewi",'
        '"sale_count":0}]},"meta":{"page_size":25,"next_cursor":"cur_2","unpaid_count":7}}',
      );

      final page = await PosApi.activityItems(
        t.client,
        cursor: 'cur_1',
        query: {'outlet_id': 'o1', 'date': '2026-12-21', 'q': 'budi'},
      );

      expect(page.enabled, isTrue);
      expect(page.unpaidCount, 7);
      expect(page.nextCursor, 'cur_2');
      expect(page.items.single.customer?.code, 'P-001');
      expect(
        t.transport.requests.single.path,
        '/api/v1/pos/activity-items?outlet_id=o1&date=2026-12-21&q=budi&next_cursor=cur_1',
      );
    });

    test('a scanned code comes back as a product in a unit', () async {
      final t = makeClient(
        '{"data":{"product":{"id":"p1","name":"Mie","unit_id":"bks"},'
        '"unit_id":"dus","unit_factor":40,"barcode":"A&B 1"}}',
      );

      final match = await ProductsApi.byCode(
        t.client,
        query: {'code': 'A&B 1'},
      );

      expect(match.product.id, 'p1');
      expect(match.unitId, 'dus');
      expect(match.unitFactor, 40);
      expect(Uri.parse(t.transport.requests.single.path).queryParameters, {
        'code': 'A&B 1',
      });
    });

    test(
      'a catalogue page is asked with the version held and where to go on',
      () async {
        final t = makeClient(
          '{"data":{"version":"v2","unchanged":false,"products":[],"next":null,'
          '"synced_at":"2026-12-31T01:00:00Z"}}',
        );

        final page = await PosApi.catalog(
          t.client,
          query: {'version': 'v1', 'after': 'p500'},
        );

        expect(page.version, 'v2');
        expect(
          t.transport.requests.single.path,
          '/api/v1/pos/catalog?version=v1&after=p500',
        );
      },
    );

    test('one activity item comes back with what its workers billed', () async {
      final t = makeClient(
        '{"data":{"item":{"id":"ai_1","type_name":"Servis",'
        '"activity_date":"2026-12-25","sale_count":0,"charge_count":1,'
        '"paid":false},"lines":[{"charge_id":"ch_1","quantity":1.5,'
        '"note":"Sisi kiri","sales":{"id":"s1","name":"Dewi"},'
        '"product":{"id":"p1","name":"Oli","unit_id":"u1","sell_price":50000}}],'
        '"unavailable":[{"charge_id":"ch_2","product_name":"Busi"}]}}',
      );

      final visit = await PosApi.activityItem(
        t.client,
        (id: 'ai_1'),
        query: {'outlet_id': 'o1'},
      );

      expect(visit.item.chargeCount, 1);
      expect(visit.lines.single.chargeId, 'ch_1');
      expect(visit.lines.single.quantity, 1.5);
      expect(visit.lines.single.product.sellPrice, 50000);
      expect(visit.lines.single.sales?.name, 'Dewi');
      expect(visit.unavailable.single.productName, 'Busi');
      expect(
        t.transport.requests.single.path,
        '/api/v1/pos/activity-items/ai_1?outlet_id=o1',
      );
    });

    test('an activity item with nothing billed reads as no lines', () async {
      final visit = await PosApi.activityItem(
        makeClient(
          '{"data":{"item":{"id":"ai_1","type_name":"Servis",'
          '"activity_date":"2026-12-25"},"lines":null}}',
        ).client,
        (id: 'ai_1'),
      );
      expect(visit.lines, isEmpty);
      expect(visit.unavailable, isEmpty);
    });

    // The add-on off is an answer, not a refusal: the till hides its button.
    test(
      'activity items with the add-on off read as disabled and empty',
      () async {
        for (final body in [
          '{"data":{"enabled":false,"items":null}}',
          '{"data":{"enabled":false,"items":[]},"meta":{"page_size":25,"unpaid_count":0}}',
          '{"data":{"enabled":false,"items":[]},"meta":{"next_cursor":""}}',
        ]) {
          final page = await PosApi.activityItems(makeClient(body).client);
          expect(page.enabled, isFalse);
          expect(page.items, isEmpty);
          expect(page.unpaidCount, 0);
          expect(page.nextCursor, isNull);
        }
      },
    );

    test('the customer attributes come back as a definition, or null', () async {
      final t = makeClient(
        '{"data":{"template_id":"t1","template_version_id":"v1","name":"Pasien",'
        '"fields":[{"key":"blood","label":"Golongan Darah","type":"select",'
        '"required":true,"help":"","width":"half",'
        '"options":[{"value":"a","label":"A"}],'
        '"config":{"min":null,"max":null,"decimals":null,"unit":"",'
        '"allow_other":true,"catalog_id":"","multiple":false,"columns":null}}],'
        '"fields_off":{"dx":"feat_clinic"}}}',
      );

      final def = await PosApi.customerAttributes(t.client);

      expect(def?.fields.single.type, FormFieldType.select);
      expect(def?.fields.single.config.allowOther, isTrue);
      expect(def?.fieldsOff, {'dx': 'feat_clinic'});
      expect(
        await PosApi.customerAttributes(makeClient('{"data":null}').client),
        isNull,
      );
    });

    test('the shift forms come back as a list, and null as none', () async {
      final forms = await PosApi.shiftForms(
        makeClient(
          '{"data":[{"template_id":"t1","version_id":"v1","name":"Buka toko",'
          '"required":true,"can_fill":true,"fields_off":{"dx":"feat_clinic"},'
          '"fields":[{"key":"suhu","label":"Suhu","type":"number"}]},'
          '{"template_id":"t2","version_id":"v2","name":"Kosong",'
          '"required":false,"can_fill":false,"fields_off":null,"fields":null}]}',
        ).client,
      );

      expect(forms.first.required, isTrue);
      expect(forms.first.canFill, isTrue);
      expect(forms.first.fields.single.type, FormFieldType.number);
      expect(forms.first.fieldsOff, {'dx': 'feat_clinic'});
      expect(forms.last.canFill, isFalse);
      expect(forms.last.fields, isEmpty);
      expect(
        await PosApi.shiftForms(makeClient('{"data":null}').client),
        isEmpty,
      );
    });

    test('one sale comes back as a POSSale', () async {
      final t = makeClient('{"data":$saleJson}');

      final sale = await PosApi.salesGet(t.client, (id: 'x1'));

      expect(sale.grandTotal, 15000);
      expect(t.transport.requests.single.path, '/api/v1/pos/sales/x1');
    });

    test('opening a shift posts the float and returns the shift', () async {
      final t = makeClient('{"data":$shiftJson}');

      final shift = await PosApi.shiftsOpen(
        t.client,
        const OpenShiftDTO(outletId: 'o1', openingCash: 100000),
      );

      expect(shift.id, 's1');
      expect(t.transport.requests.single.path, '/api/v1/pos/shifts/open');
      expect(jsonDecode(t.transport.requests.single.body!), {
        'outlet_id': 'o1',
        'opening_cash': 100000,
        'supports_unit_discount': true,
        'forms_supported': true,
      });
    });

    test('closing a shift posts the count to its own record', () async {
      final t = makeClient('{"data":$shiftJson}');

      final shift = await PosApi.shiftsClose(t.client, (
        id: 's1',
      ), const CloseShiftDTO(countedCash: 100000, notes: 'pas'));

      expect(shift.id, 's1');
      expect(t.transport.requests.single.path, '/api/v1/pos/shifts/s1/close');
      expect(jsonDecode(t.transport.requests.single.body!), {
        'counted_cash': 100000,
        'notes': 'pas',
        'forms_supported': true,
      });
    });

    test(
      'the cash movements of a shift come back as POSCashMovements',
      () async {
        final t = makeClient('''
        {"data":[{"id":"m1","shift_id":"s1","type":"CASH_OUT","amount":5000,
         "reason":"Parkir","created_at":"2026-09-20T03:00:00Z"}]}''');

        final movements = await PosApi.shiftsCashMovements(t.client, (
          id: 's1',
        ));

        expect(movements.single.type, CashMovementType.cashOut);
        expect(
          t.transport.requests.single.path,
          '/api/v1/pos/shifts/s1/cash-movements',
        );
      },
    );

    test('searches shift cashiers and parses their IDs and names', () async {
      final t = makeClient('{"data":[{"id":"u1","name":"Ayu"}]}');

      final cashiers = await PosApi.shiftsCashiers(
        t.client,
        query: {'q': 'ayu', 'page_size': 20},
      );

      expect(cashiers, [const POSShiftCashier(id: 'u1', name: 'Ayu')]);
      final uri = Uri.parse(t.transport.requests.single.path);
      expect(uri.path, '/api/v1/pos/shifts/cashiers');
      expect(uri.queryParameters, {'q': 'ayu', 'page_size': '20'});
    });

    test('a null shift cashier list comes back empty', () async {
      final t = makeClient('{"data":null}');

      expect(await PosApi.shiftsCashiers(t.client), isEmpty);
    });

    test('the active shift comes back as a POSShift', () async {
      final t = makeClient('{"data":$shiftJson}');

      final shift = await PosApi.shiftsGetActive(
        t.client,
        query: {'outlet_id': 'o1'},
      );

      expect(shift!.number, 'SHF-001');
      expect(shift.cashierId, 'u1');
      expect(
        t.transport.requests.single.path,
        '/api/v1/pos/shifts/active?outlet_id=o1',
      );
    });

    test('a shift summary comes back as a ShiftSummaryResponse', () async {
      final t = makeClient('''
        {"data":{"shift_id":"s1","number":"SHF-001","status":"OPEN","outlet_id":"o1",
         "cashier_id":"u1","opened_at":"2026-09-20T01:00:00Z","total_transactions":1,
         "total_sales":15000,"opening_cash":100000,"expected_cash":115000,
         "cash_in":0,"cash_out":0,"cash_drop":0}}''');

      final summary = await PosApi.shiftsGetSummary(t.client, (id: 's1'));

      expect(summary.expectedCash, 115000);
      expect(summary.nonCashTenders, isEmpty);
      expect(t.transport.requests.single.path, '/api/v1/pos/shifts/s1');
    });

    test('the shift list comes back page by page, as POSShifts', () async {
      final t = makeClient(
        '{"data":[$shiftJson,$shiftJson],"meta":{"next_cursor":"cur_3"}}',
      );

      final page = await PosApi.shiftsList(
        t.client,
        query: {'outlet_id': 'o1', 'status': 'CLOSED', 'page_size': 25},
      );

      expect(page.items, hasLength(2));
      expect(page.nextCursor, 'cur_3');
      expect(
        t.transport.requests.single.path,
        '/api/v1/pos/shifts?outlet_id=o1&status=CLOSED&page_size=25',
      );
    });

    test('an active shift that is null is an answer, not an error', () async {
      final t = makeClient('{"data":null}');

      expect(await PosApi.shiftsGetActive(t.client), isNull);
    });

    test('stock reads product id to quantity', () async {
      final t = makeClient('{"data":{"p1":3,"p2":2.5}}');

      expect(await PosApi.stock(t.client), {'p1': 3, 'p2': 2.5});
    });

    test(
      'the next queue number is the string, not the wrapper object',
      () async {
        final t = makeClient('{"data":{"next_queue_number":"A-014"}}');

        expect(await PosApi.queueNext(t.client), 'A-014');
      },
    );

    test('products come back as Products', () async {
      final t = makeClient(
        '''
        {"data":[{"id":"p1","name":"Kopi","unit_id":"u1","sell_price":15000,"type":"INVENTORY"}]}''',
      );

      final products = await ProductsApi.list(
        t.client,
        query: {'page_size': 50},
      );

      expect(products.items.single.name, 'Kopi');
      expect(products.items.single.sellPrice, 15000);
      expect(t.transport.requests.single.path, '/api/v1/products?page_size=50');
    });

    test('categories come back as Categories', () async {
      final t = makeClient('{"data":[{"id":"c1","name":"Minuman"}]}');

      expect((await MasterApi.categoriesList(t.client)).single.name, 'Minuman');
    });

    test('customers come back as Contacts, filtered by the query', () async {
      final t = makeClient('''
        {"data":[{"id":"c1","name":"Budi","type":"CUSTOMER","phone":null}]}''');

      final contacts = await MasterApi.contactsList(
        t.client,
        query: {'type': 'CUSTOMER', 'q': 'bud', 'page_size': 50},
      );

      expect(contacts.items.single.name, 'Budi');
      expect(
        t.transport.requests.single.path,
        '/api/v1/master/contacts?type=CUSTOMER&q=bud&page_size=50',
      );
    });

    test(
      'adding a customer from the till posts only name, phone and email',
      () async {
        final t = makeClient(
          '{"data":{"id":"c2","name":"Sari","type":"CUSTOMER"}}',
        );

        final created = await PosApi.customersCreate(
          t.client,
          const POSQuickCustomerDTO(name: 'Sari', phone: '0812'),
        );

        expect(created.id, 'c2');
        final sent = t.transport.requests.single;
        expect(sent.method, HttpMethod.post);
        expect(sent.path, '/api/v1/pos/customers');
        // An unfilled field is absent, not `null`: the server validates these `omitempty`.
        expect(jsonDecode(sent.body!), {'name': 'Sari', 'phone': '0812'});
      },
    );

    test(
      'adding a product from the till posts the unit only when one is picked',
      () async {
        final t = makeClient(
          '{"data":{"id":"p9","name":"Es Teh","unit_id":"u1","sell_price":5000,"type":"NON_INVENTORY"}}',
        );

        final created = await PosApi.productsCreate(
          t.client,
          const POSQuickProductDTO(name: 'Es Teh', sellPrice: 5000),
        );

        expect(created.id, 'p9');
        expect(created.sellPrice, 5000);
        final sent = t.transport.requests.single;
        expect(sent.path, '/api/v1/pos/products');
        // No `unit_id` means PCS, which the server creates when the company has none.
        expect(jsonDecode(sent.body!), {'name': 'Es Teh', 'sell_price': 5000});
      },
    );

    test('a picked unit is sent as unit_id', () async {
      final t = makeClient(
        '{"data":{"id":"p9","name":"Es Teh","unit_id":"u7","sell_price":0,"type":"NON_INVENTORY"}}',
      );

      await PosApi.productsCreate(
        t.client,
        const POSQuickProductDTO(name: 'Es Teh', sellPrice: 0, unitId: 'u7'),
      );

      expect(jsonDecode(t.transport.requests.single.body!), {
        'name': 'Es Teh',
        'sell_price': 0,
        'unit_id': 'u7',
      });
    });

    // The till asks for what it shows: active methods ticked for the till, one page.
    test('payment methods come back typed, filtered for the till', () async {
      final t = makeClient(
        '{"data":[{"id":"01JPM","company_id":"co1","code":"01JPM",'
        '"is_builtin":false,"name":"Dompet Toko","account_id":null,'
        '"effective_account":null,"show_in_pos":true,"show_in_backoffice":true,'
        '"is_active":true,"sort_order":3}]}',
      );

      final methods = await MasterApi.paymentMethodsList(
        t.client,
        query: {'show_in': 'pos', 'active_only': true, 'page_size': 50},
      );

      expect(methods.single.code, '01JPM');
      expect(methods.single.name, 'Dompet Toko');
      expect(
        t.transport.requests.single.path,
        '/api/v1/master/payment-methods?show_in=pos&active_only=true&page_size=50',
      );
    });

    test('units come back as Units, filtered by the query', () async {
      final t = makeClient(
        '''
        {"data":[{"id":"u1","company_id":"co1","name":"Pieces","symbol":"PCS","conversion_ratio":1,"is_base":true}]}''',
      );

      final units = await MasterApi.unitsList(
        t.client,
        query: {'q': 'PCS', 'page_size': 10},
      );

      expect(units.single.symbol, 'PCS');
      expect(units.single.name, 'Pieces');
      expect(
        t.transport.requests.single.path,
        '/api/v1/master/units?q=PCS&page_size=10',
      );
    });

    test('the serial sync carries the place and comes back typed', () async {
      final t = makeClient(
        '{"data":{"enabled":true,"warehouse_id":"wh1","serial_numbers":['
        '{"serial_number_id":"sn1","product_id":"p1","number":"A1","kind":"UNIQUE",'
        '"quantity":1,"expiry_date":null,"note":null}],"removed_ids":[],'
        '"products":[{"product_id":"p1","serial_tracking":"UNIQUE"}],"bundles":[],'
        '"synced_at":"2026-12-12T03:00:00Z"}}',
      );

      final sync = await PosApi.serialNumbers(
        t.client,
        query: {
          'outlet_id': 'o1',
          'warehouse_id': 'wh1',
          'since': '2026-12-12T02:00:00Z',
        },
      );

      expect(sync.serialNumbers.single.number, 'A1');
      expect(sync.warehouseId, 'wh1');
      final sent = t.transport.requests.single;
      expect(sent.method, HttpMethod.get);
      expect(
        sent.path,
        '/api/v1/pos/serial-numbers?outlet_id=o1&warehouse_id=wh1'
        '&since=2026-12-12T02%3A00%3A00Z',
      );
    });

    test('the serial lookup carries the place and the code', () async {
      final t = makeClient(
        '{"data":[{"serial_number_id":"sn1","product_id":"p1","number":"A1",'
        '"kind":"UNIQUE","quantity":1,"expiry_date":null,"note":null}]}',
      );

      final found = await PosApi.serialNumbersLookup(
        t.client,
        query: {'outlet_id': 'o1', 'code': 'A1'},
      );

      expect(found.single.productId, 'p1');
      expect(
        t.transport.requests.single.path,
        '/api/v1/pos/serial-numbers/lookup?outlet_id=o1&code=A1',
      );
    });

    test('one product comes back by its id', () async {
      final t = makeClient(
        '{"data":{"id":"p1","name":"HP","unit_id":"u1","serial_tracking":"UNIQUE"}}',
      );

      final p = await ProductsApi.get(t.client, (id: 'p1'));

      expect(p.serialTracking, SerialTracking.unique);
      expect(t.transport.requests.single.path, '/api/v1/products/p1');
    });

    test('the company preferences come back with the serial setting', () async {
      final t = makeClient(
        '{"data":{"id":"x","restriction":{"serial_number":{"required":false}}}}',
      );

      final prefs = await MasterApi.preferences(t.client);

      expect(prefs.serialNumberRequired, isFalse);
    });

    test('accounts come back as ChartOfAccounts', () async {
      final t = makeClient(
        '{"data":[{"id":"a1","code":"1-1100","name":"Kas Kecil"}]}',
      );

      expect((await MasterApi.coaList(t.client)).single.code, '1-1100');
    });

    test('my permissions come back as the strings the server grants', () async {
      final t = makeClient(
        '{"data":["pos.cashier.access","pos.shift.override"]}',
      );

      final granted = await TeamApi.permissionsMy(t.client);

      expect(granted, ['pos.cashier.access', 'pos.shift.override']);
      expect(t.transport.requests.single.path, '/api/v1/team/my-permissions');
    });

    test(
      'an owner is granted the wildcard, which is a string like any other',
      () async {
        // `team_service.go` answers `["*"]` for an owner or superadmin.
        final t = makeClient('{"data":["*"]}');

        expect(await TeamApi.permissionsMy(t.client), ['*']);
      },
    );

    test('no permissions at all is an empty list, not an error', () async {
      final t = makeClient('{"data":null}');

      expect(await TeamApi.permissionsMy(t.client), isEmpty);
    });

    test('an outlet comes back as an Outlet', () async {
      final t = makeClient('{"data":{"id":"o1","name":"Kasir Utama"}}');

      final outlet = await TenantApi.outletsGet(t.client, (id: 'o1'));

      expect(outlet.name, 'Kasir Utama');
      expect(t.transport.requests.single.path, '/api/v1/outlets/o1');
    });

    test('recording a cash movement returns nothing', () async {
      final t = makeClient('{"data":null}');

      await PosApi.shiftsRecordCashMovement(
        t.client,
        (id: 's1'),
        const CashMovementDTO(
          type: CashMovementType.cashOut,
          amount: 5000,
          reason: 'Parkir',
        ),
      );

      expect(
        t.transport.requests.single.path,
        '/api/v1/pos/shifts/s1/cash-movement',
      );
      expect(jsonDecode(t.transport.requests.single.body!), {
        'type': 'CASH_OUT',
        'amount': 5000,
        'reason': 'Parkir',
      });
    });
  });
}
