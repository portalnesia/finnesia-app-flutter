/*
 * Copyright (c) Portalnesia - All Rights Reserved
 * Unauthorized copying of this file, via any medium is strictly prohibited
 * Proprietary and confidential
 * Written by Putu Aditya <aditya@portalnesia.com>
 */

import 'dart:async';
import 'dart:convert';

import 'package:flutter_test/flutter_test.dart';
import 'package:pn_pos/src/pos_till_cache.dart';
import 'package:pn_pos/src/pos_till_cache_fake.dart';
import 'package:pn_pos/src/pos_transaction_detail.dart';
import 'package:pn_types/src/api/client.dart';
import 'package:pn_types/src/api/transport.dart';
import 'package:pn_types/src/api/transport_fake.dart';
import 'package:pn_types/src/master_data.dart';
import 'package:pn_types/src/pos.dart';
import 'package:pos/state/loadable.dart';
import 'package:pos/till/quick_create.dart';
import 'package:pos/till/till_copy.dart';
import 'package:pos/till/transaction_detail_controller.dart';

// Written new. The detail and the picker's two reads are one component's state, so there is no
// object to port. The behaviours are: the picker's first page is read when the sheet opens,
// typing searches the server after a pause, creating a customer is part of picking one, and the
// next queue number is only read when the company asked for it.

/// An [ApiTransport] whose answers the test releases by hand, so two requests can be in flight at
/// once and the test decides which one lands first.
///
/// [FakeApiTransport] cannot express that: it answers in the order it was asked, so a request can
/// never be overtaken and a staleness guard can never be exercised. A guard that no test can reach
/// is a guard nobody has checked.
class HeldTransport implements ApiTransport {
  final requests = <TransportRequest>[];
  final _pending = <Completer<TransportResponse>>[];

  @override
  Future<TransportResponse> send(TransportRequest request) {
    requests.add(request);
    final answer = Completer<TransportResponse>();
    _pending.add(answer);
    return answer.future;
  }

  void release(int index, TransportResponse response) =>
      _pending[index].complete(response);
}

const _json = {'content-type': 'application/json'};

TransportResponse ok(Object? data) => TransportResponse(
  status: 200,
  headers: _json,
  body: jsonEncode({'data': data}),
);

TransportResponse page(List<Map<String, Object?>> items, {String? next}) =>
    TransportResponse(
      status: 200,
      headers: _json,
      body: jsonEncode({
        'data': items,
        'meta': {'next_cursor': next},
      }),
    );

Map<String, Object?> contactJson(String id, String name) => {
  'id': id,
  'name': name,
  'type': 'CUSTOMER',
};

/// What opening the sheet reads, in the order it reads it.
void opening(
  FakeApiTransport transport, {
  List<Map<String, Object?>>? customers,
  String? next,
  bool queueNumber = false,
}) {
  transport.respond(page(customers ?? [contactJson('c1', 'Budi')], next: next));
  if (queueNumber) transport.respond(ok({'next_queue_number': '7'}));
}

({TransactionDetailController controller, FakeApiTransport transport}) rig({
  bool showTableNumber = false,
  bool showQueueNumber = false,
  bool queueNumberAuto = false,
  bool canCreateContact = true,
  String? defaultCustomerId,
  Duration debounce = const Duration(milliseconds: 20),
  Future<List<String?>> Function()? heldQueueNumbers,
}) {
  final transport = FakeApiTransport();
  final controller = TransactionDetailController(
    client: ApiClient(transport: transport, language: () => 'id'),
    outletId: 'out_1',
    showTableNumber: showTableNumber,
    showQueueNumber: showQueueNumber,
    canCreateContact: canCreateContact,
    defaultCustomerId: defaultCustomerId,
    queueNumberAuto: queueNumberAuto,
    debounce: debounce,
    heldQueueNumbers: heldQueueNumbers,
  );
  addTearDown(controller.dispose);
  return (controller: controller, transport: transport);
}

Uri uriOf(TransportRequest request) => Uri.parse(request.path);

List<TransportRequest> contactRequests(FakeApiTransport t) => t.requests
    .where((r) => uriOf(r).path == '/api/v1/master/contacts')
    .toList();

Future<void> settle([int ms = 60]) =>
    Future<void>.delayed(Duration(milliseconds: ms));

void main() {
  restoring();
  group('opening the sheet', () {
    test('reads one page of customers, once', () async {
      final (:controller, :transport) = rig();
      opening(transport);

      await controller.open();

      expect(contactRequests(transport), hasLength(1));
      final query = uriOf(contactRequests(transport).single).queryParameters;
      expect(query['type'], 'CUSTOMER');
      expect(query['page_size'], '50');
      // Nothing typed yet, so there is nothing to search for. Sending an empty `q` would be a
      // LIKE on nothing.
      expect(query.containsKey('q'), isFalse);
    });

    test('shows the customers it read', () async {
      final (:controller, :transport) = rig();
      opening(transport, customers: [contactJson('c1', 'Budi')]);

      await controller.open();

      expect(controller.state, isA<Ready<List<TransactionDetail>>>());
      expect(switch (controller.state) {
        Ready(:final data) => data.single.customerName,
        _ => null,
      }, 'Budi');
    });

    test(
      'does not read the queue number unless the company auto-numbers',
      () async {
        final (:controller, :transport) = rig();
        opening(transport);

        await controller.open();

        expect(
          transport.requests.where(
            (r) => uriOf(r).path == '/api/v1/pos/queue/next',
          ),
          isEmpty,
        );
        expect(controller.queuePlaceholder, isNull);
      },
    );

    test('reads the next queue number when auto-numbering is on', () async {
      final (:controller, :transport) = rig(
        showQueueNumber: true,
        queueNumberAuto: true,
      );
      opening(transport, queueNumber: true);

      await controller.open();

      final ask = transport.requests
          .map(uriOf)
          .singleWhere((u) => u.path == '/api/v1/pos/queue/next');
      expect(ask.queryParameters['outlet_id'], 'out_1');
      expect(controller.queuePlaceholder, '7');
    });

    test(
      'does not read the queue number when only the field is shown',
      () async {
        // `show_queue_number` draws the field; `queue_number_auto` is what asks the server for a
        // number to put in it. The source gates the query on both.
        final (:controller, :transport) = rig(showQueueNumber: true);
        opening(transport);

        await controller.open();

        expect(
          transport.requests.where(
            (u) => uriOf(u).path == '/api/v1/pos/queue/next',
          ),
          isEmpty,
        );
      },
    );

    test('opened twice reads once', () async {
      final (:controller, :transport) = rig();
      opening(transport);

      await controller.open();
      await controller.open();

      expect(contactRequests(transport), hasLength(1));
    });

    test(
      'a list that could not be read is reported, not shown as empty',
      () async {
        final (:controller, :transport) = rig();
        transport.fail(TransportException('offline'));

        await controller.open();

        expect(controller.state, isA<Failed<List<TransactionDetail>>>());
      },
    );

    test('a first attempt that failed can be tried again', () async {
      // The "already read" flag is set on success, not on the attempt. A sheet reopened after a
      // dropped connection must not be stuck on the failure for ever.
      final (:controller, :transport) = rig();
      transport.fail(TransportException('offline'));
      await controller.open();
      transport.respond(page([contactJson('c1', 'Budi')]));

      await controller.open();

      expect(controller.state, isA<Ready<List<TransactionDetail>>>());
      expect(contactRequests(transport), hasLength(2));
    });

    test(
      'a queue number that could not be read does not take the list with it',
      () async {
        // The two reads are separate: a shop that cannot be given a queue number still has to be
        // able to attach a customer.
        final (:controller, :transport) = rig(
          showQueueNumber: true,
          queueNumberAuto: true,
        );
        transport.respond(page([contactJson('c1', 'Budi')]));
        transport.fail(TransportException('offline'));

        await controller.open();

        expect(controller.state, isA<Ready<List<TransactionDetail>>>());
        expect(controller.queuePlaceholder, isNull);
      },
    );
  });

  group('searching', () {
    test('asks the server once the typing stops', () async {
      final (:controller, :transport) = rig();
      opening(transport);
      await controller.open();
      transport.respond(page([contactJson('c2', 'Budi Santoso')]));

      controller.setSearch('bud');
      await settle();

      final asked = contactRequests(transport).last;
      expect(uriOf(asked).queryParameters['q'], 'bud');
      expect(controller.state, isA<Ready<List<TransactionDetail>>>());
    });

    test('does not ask for every letter', () async {
      // A request per keystroke is what N+1 looks like from the UI (`optimization.md` §6.1).
      final (:controller, :transport) = rig(
        debounce: const Duration(milliseconds: 40),
      );
      opening(transport);
      await controller.open();
      transport.respond(page([contactJson('c2', 'Budi Santoso')]));

      controller.setSearch('b');
      controller.setSearch('bu');
      controller.setSearch('bud');
      await settle(120);

      // One read for opening, one for the search.
      expect(contactRequests(transport), hasLength(2));
    });

    // `open()` reads the list once, so it is no retry for a search that failed later.
    test('a failed search can be asked again', () async {
      final (:controller, :transport) = rig(debounce: Duration.zero);
      opening(transport);
      transport.fail(TransportException('offline'));
      transport.respond(page([contactJson('c2', 'Sari')]));

      await controller.open();
      controller.setSearch('sar');
      await settle();
      expect(controller.state, isA<Failed<List<TransactionDetail>>>());

      await controller.retryContacts();

      final rows = (controller.state as Ready<List<TransactionDetail>>).data;
      expect(rows.single.customerId, 'c2');
      expect(
        uriOf(contactRequests(transport).last).queryParameters['q'],
        'sar',
      );
    });

    test('a search that is only spaces is not a search', () async {
      final (:controller, :transport) = rig();
      opening(transport);
      await controller.open();

      controller.setSearch('   ');
      await settle();

      expect(contactRequests(transport), hasLength(1));
    });

    test('the answer to a search that was overtaken is dropped', () async {
      // Two searches in flight, the older one landing last, would put the wrong list on screen
      // (`optimization.md` §6.1). The answers are released out of order on purpose: that is the
      // only arrangement in which the guard does anything.
      final transport = HeldTransport();
      final controller = TransactionDetailController(
        client: ApiClient(transport: transport, language: () => 'id'),
        outletId: 'out_1',
        debounce: Duration.zero,
      );
      addTearDown(controller.dispose);

      controller.setSearch('a');
      await pumpEventQueue();
      controller.setSearch('ab');
      await pumpEventQueue();
      expect(transport.requests, hasLength(2));

      // The newer answer lands first, the older one after it.
      transport.release(1, page([contactJson('new', 'New')]));
      await pumpEventQueue();
      transport.release(0, page([contactJson('old', 'Old')]));
      await pumpEventQueue();

      final shown = switch (controller.state) {
        Ready(:final data) => data.map((d) => d.customerName).toList(),
        _ => null,
      };
      expect(shown, ['New']);
    });

    test('clearing the search reads the first page again', () async {
      final (:controller, :transport) = rig(debounce: Duration.zero);
      opening(transport);
      await controller.open();
      transport.respond(page([contactJson('c2', 'Budi Santoso')]));
      controller.setSearch('bud');
      await settle(10);
      transport.respond(page([contactJson('c1', 'Budi')]));

      controller.setSearch('');
      await settle(10);

      expect(
        uriOf(contactRequests(transport).last).queryParameters.containsKey('q'),
        isFalse,
      );
    });
  });

  group('creating a customer', () {
    test('posts only what was filled in', () async {
      final (:controller, :transport) = rig();
      opening(transport);
      await controller.open();
      transport.respond(ok(contactJson('c9', 'Sari')));

      final result = await controller.create(
        name: 'Sari',
        phone: '0812',
        email: '',
      );

      expect(result, isA<QuickCreateOk>());
      // The till's own route, which `pos.quick_create` reaches: `/master/contacts` needs
      // `master.contact.manage`, which the cashier role no longer holds.
      final sent = transport.requests.last;
      expect(sent.method.wire, 'POST');
      expect(uriOf(sent).path, '/api/v1/pos/customers');
      expect(jsonDecode(sent.body!), {'name': 'Sari', 'phone': '0812'});
    });

    test(
      'trims what the cashier typed, and leaves out what is empty',
      () async {
        final (:controller, :transport) = rig();
        opening(transport);
        await controller.open();
        transport.respond(ok(contactJson('c9', 'Sari')));

        await controller.create(
          name: '  Sari  ',
          phone: '   ',
          email: ' sari@contoh.id ',
        );

        expect(jsonDecode(transport.requests.last.body!), {
          'name': 'Sari',
          'email': 'sari@contoh.id',
        });
      },
    );

    test('sends the answers to the contact attributes, and no key without '
        'any', () async {
      final (:controller, :transport) = rig();
      for (final attributes in [
        {'blood': 'a'},
        <String, Object?>{},
      ]) {
        transport.respond(ok(contactJson('c9', 'Sari')));
        await controller.create(
          name: 'Sari',
          phone: '',
          email: '',
          attributes: attributes,
        );
      }

      expect(
        [for (final r in transport.requests) jsonDecode(r.body!)],
        [
          {
            'name': 'Sari',
            'attributes': {'blood': 'a'},
          },
          {'name': 'Sari'},
        ],
      );
    });

    test('a refused attribute is placed on its field, once the form says it '
        'shows it', () async {
      final (:controller, :transport) = rig();
      final refusal = TransportResponse(
        status: 422,
        headers: _json,
        body: jsonEncode({
          'error': {
            'message': 'Periksa isian',
            'details': [
              {
                'field': 'values.blood',
                'message': 'Golongan Darah wajib diisi',
              },
            ],
          },
        }),
      );
      Future<QuickCreateRejected<Contact>> send(List<String> fields) async {
        transport.respond(refusal);
        return await controller.create(
          name: 'Sari',
          phone: '',
          email: '',
          attributeFields: fields,
        ) as QuickCreateRejected<Contact>;
      }

      final placed = await send(['values.blood']);
      expect(placed.fieldErrors['values.blood'], 'Golongan Darah wajib diisi');
      expect(placed.placedOnFields, isTrue);
      expect((await send(const [])).placedOnFields, isFalse);
    });

    test('a name of only spaces is not sent', () async {
      final (:controller, :transport) = rig();
      opening(transport);
      await controller.open();

      final result = await controller.create(name: '   ', phone: '', email: '');

      expect(result, isA<QuickCreateInvalid>());
      // Nothing was sent: a request with no name would be refused by the server anyway, and
      // this way the cashier is told before it leaves.
      expect(transport.requests.where((r) => r.method.wire == 'POST'), isEmpty);
    });

    test('the server refusing is reported with its own sentence', () async {
      final (:controller, :transport) = rig();
      opening(transport);
      await controller.open();
      transport.respond(
        TransportResponse(
          status: 422,
          headers: _json,
          body: jsonEncode({
            'error': {'message': 'Nama sudah dipakai'},
          }),
        ),
      );

      final result = await controller.create(
        name: 'Sari',
        phone: '',
        email: '',
      );

      expect(result, isA<QuickCreateRejected>());
      expect((result as QuickCreateRejected).message, 'Nama sudah dipakai');
    });

    test('a refusal about the form fields lands on those fields, not in the banner too', () async {
      final (:controller, :transport) = rig();
      opening(transport);
      await controller.open();
      transport.respond(
        TransportResponse(
          status: 422,
          headers: _json,
          body: jsonEncode({
            'error': {
              'message': 'Ditolak',
              'details': [
                {'field': 'name', 'message': 'Nama sudah dipakai'},
                {'field': 'email', 'message': 'Email tidak valid'},
              ],
            },
          }),
        ),
      );

      final result = await controller.create(
        name: 'Sari',
        phone: '',
        email: 'x',
      );

      final rejected = result as QuickCreateRejected;
      expect(rejected.fieldErrors, {
        'name': 'Nama sudah dipakai',
        'email': 'Email tidak valid',
      });
      expect(rejected.placedOnFields, isTrue);
    });

    test('no answer at all is a different answer from a refusal', () async {
      final (:controller, :transport) = rig();
      opening(transport);
      await controller.open();
      transport.fail(TransportException('offline'));

      final result = await controller.create(
        name: 'Sari',
        phone: '',
        email: '',
      );

      expect(result, isA<QuickCreateUnavailable>());
    });

    test('a created customer is offered at the top of the list', () async {
      // The cashier has just made this customer and wants to pick them; making them search for
      // the name they just typed would be a strange way to finish the job.
      final (:controller, :transport) = rig();
      opening(transport, customers: [contactJson('c1', 'Budi')]);
      await controller.open();
      transport.respond(ok(contactJson('c9', 'Sari')));

      await controller.create(name: 'Sari', phone: '', email: '');

      final shown = switch (controller.state) {
        Ready(:final data) => data.map((d) => d.customerName).toList(),
        _ => null,
      };
      expect(shown, ['Sari', 'Budi']);
    });

    test('a created customer is not added twice', () async {
      final (:controller, :transport) = rig();
      opening(transport, customers: [contactJson('c1', 'Budi')]);
      await controller.open();
      transport.respond(ok(contactJson('c9', 'Sari')));
      await controller.create(name: 'Sari', phone: '', email: '');
      transport.respond(ok(contactJson('c9', 'Sari')));

      await controller.create(name: 'Sari', phone: '', email: '');

      final shown = switch (controller.state) {
        Ready(:final data) => data.map((d) => d.customerId).toList(),
        _ => null,
      };
      expect(shown, ['c9', 'c1']);
    });

    test('only one create goes out at a time', () async {
      final (:controller, :transport) = rig();
      opening(transport);
      await controller.open();
      transport.respond(ok(contactJson('c9', 'Sari')));

      final first = controller.create(name: 'Sari', phone: '', email: '');
      final second = controller.create(name: 'Sari', phone: '', email: '');
      await Future.wait([first, second]);

      expect(
        transport.requests.where((r) => r.method.wire == 'POST'),
        hasLength(1),
      );
    });
  });

  group('the detail being edited', () {
    test('starts empty', () {
      final (:controller, :transport) = rig();

      expect(controller.detail, TransactionDetail.empty);
    });

    test('a field the outlet did not ask for is still carried', () {
      // The outlet decides what is *shown*, not what the sale may carry: a table number typed
      // before the preference changed is not thrown away.
      final (:controller, :transport) = rig();

      controller.setTableNumber('12');

      expect(controller.detail.tableNumber, '12');
      expect(controller.showTableNumber, isFalse);
    });

    test('the queue number skips the numbers held baskets already carry, '
        'which the server cannot see', () async {
      final (:controller, :transport) = rig(
        showQueueNumber: true,
        queueNumberAuto: true,
        heldQueueNumbers: () async => ['7', null, 'A1'],
      );
      opening(transport, queueNumber: true);

      await controller.open();

      expect(controller.detail.queueNumber, '8');
      expect(controller.queuePlaceholder, '8');
    });

    test('a fresh sale after a hold is offered the next number on the next '
        'opening', () async {
      final held = <String?>[];
      final (:controller, :transport) = rig(
        showQueueNumber: true,
        queueNumberAuto: true,
        heldQueueNumbers: () async => held,
      );
      opening(transport, queueNumber: true);
      await controller.open();
      expect(controller.detail.queueNumber, '7');

      // The basket carrying 7 is parked; nothing was paid, so the server still says 7.
      held.add(controller.detail.queueNumber);
      transport.respond(ok({'next_queue_number': '7'}));
      controller.reset();
      await controller.open();

      expect(controller.detail.queueNumber, '8');
    });

    // The till's summary row shows the queue number from the first frame. Reading it only when
    // the sheet opened left the row on "Antrian: -" until the cashier opened and closed it.
    test(
      'a fresh till is given its queue number without opening the sheet',
      () async {
        final (:controller, :transport) = rig(
          showQueueNumber: true,
          queueNumberAuto: true,
          heldQueueNumbers: () async => ['7'],
        );
        transport.respond(ok({'next_queue_number': '7'}));

        await controller.loadQueueNumber();

        expect(controller.detail.queueNumber, '8');
        expect(contactRequests(transport), isEmpty);
      },
    );

    test(
      'the sale after a hold or a payment is given its number at once',
      () async {
        final held = <String?>[];
        final (:controller, :transport) = rig(
          showQueueNumber: true,
          queueNumberAuto: true,
          heldQueueNumbers: () async => held,
        );
        transport.respond(ok({'next_queue_number': '7'}));
        await controller.loadQueueNumber();
        expect(controller.detail.queueNumber, '7');

        held.add(controller.detail.queueNumber);
        transport.respond(ok({'next_queue_number': '7'}));
        controller.reset();
        await settle();

        expect(controller.detail.queueNumber, '8');
      },
    );

    test('nothing is read for a till that does not auto-number', () async {
      final (:controller, :transport) = rig(showQueueNumber: true);

      await controller.loadQueueNumber();
      controller.reset();
      await settle();

      expect(transport.requests, isEmpty);
      expect(controller.detail.queueNumber, isEmpty);
    });

    test('the queue number is pre-filled from the server once', () async {
      final (:controller, :transport) = rig(
        showQueueNumber: true,
        queueNumberAuto: true,
      );
      opening(transport, queueNumber: true);

      await controller.open();

      expect(controller.detail.queueNumber, '7');
    });

    test(
      'the queue number is not pre-filled over what the cashier typed',
      () async {
        final (:controller, :transport) = rig(
          showQueueNumber: true,
          queueNumberAuto: true,
        );
        opening(transport, queueNumber: true);
        controller.setQueueNumber('99');

        await controller.open();

        expect(controller.detail.queueNumber, '99');
      },
    );

    test('resetting empties it', () {
      final (:controller, :transport) = rig();
      controller.setTableNumber('12');
      controller.setMemo('tanpa gula');

      controller.reset();

      expect(controller.detail, TransactionDetail.empty);
    });

    test('tells its listeners when the detail changes', () {
      final (:controller, :transport) = rig();
      var told = 0;
      controller.addListener(() => told++);

      controller.setMemo('tanpa gula');

      expect(told, 1);
    });
  });

  // `plan/saluran-penjualan` SPEC §A.9: the picked channel is part of the detail. `''` is the
  // outlet's default, where every sale starts.
  group('the salesperson of the bill', () {
    test('setSales puts id and name on the detail, other fields stay, listeners told', () {
      final (:controller, transport: _) = rig();
      controller.setTableNumber('4');
      var told = 0;
      controller.addListener(() => told++);

      controller.setSales('usr_sales_a', 'Andi Sales');

      expect(controller.detail.salesId, 'usr_sales_a');
      expect(controller.detail.salesName, 'Andi Sales');
      expect(controller.detail.tableNumber, '4');
      expect(told, 1);
    });

    test('null id clears both id and name', () {
      final (:controller, transport: _) = rig();
      controller.setSales('usr_sales_a', 'Andi Sales');

      controller.setSales(null, 'Stale Name');

      expect(controller.detail.salesId, '');
      expect(controller.detail.salesName, isNull);
    });

    test('empty id clears both id and name', () {
      final (:controller, transport: _) = rig();
      controller.setSales('usr_sales_a', 'Andi Sales');

      controller.setSales('', 'Stale Name');

      expect(controller.detail.salesId, '');
      expect(controller.detail.salesName, isNull);
    });

    test('id without a name carries no stale name', () {
      final (:controller, transport: _) = rig();
      controller.setSales('usr_sales_a', 'Andi Sales');

      controller.setSales('usr_sales_b', null);

      expect(controller.detail.salesId, 'usr_sales_b');
      expect(controller.detail.salesName, isNull);
    });

    test('picking another customer keeps the salesperson', () {
      final (:controller, transport: _) = rig();
      controller.setSales('usr_sales_a', 'Andi Sales');

      controller.pickCustomer(
        const TransactionDetail(customerId: 'c5', customerName: 'Sari'),
      );

      expect(controller.detail.salesId, 'usr_sales_a');
      expect(controller.detail.salesName, 'Andi Sales');
    });

    test('reset clears the salesperson with the rest of the detail', () {
      final (:controller, transport: _) = rig(defaultCustomerId: 'c9');
      controller.setSales('usr_sales_a', 'Andi Sales');

      controller.reset();

      expect(controller.detail.salesId, '');
      expect(controller.detail.salesName, isNull);
      expect(controller.detail.customerId, 'c9');
    });

    test('a resumed basket brings its salesperson', () async {
      final (:controller, transport: _) = rig();
      controller.setSales('usr_sales_a', 'Andi Sales');

      await controller.restore(
        const TransactionDetail(
          tableNumber: '4',
          salesId: 'usr_sales_b',
          salesName: 'Budi Sales',
        ),
      );

      expect(controller.detail.salesId, 'usr_sales_b');
      expect(controller.detail.salesName, 'Budi Sales');
    });
  });

  group('the sales channel', () {
    test('a picked channel is kept and told, the other fields stay', () {
      final (:controller, :transport) = rig();
      controller.setTableNumber('4');
      var told = 0;
      controller.addListener(() => told++);

      controller.setSalesChannel('ch_gofood');

      expect(controller.detail.salesChannelId, 'ch_gofood');
      expect(controller.detail.tableNumber, '4');
      expect(told, 1);
    });

    test('the next sale starts on the outlet default again, with the '
        'default customer', () {
      final (:controller, :transport) = rig(defaultCustomerId: 'c9');
      controller.setSalesChannel('ch_gofood');

      controller.reset();

      expect(controller.detail.salesChannelId, '');
      expect(controller.detail.customerId, 'c9');
    });

    test('picking another customer keeps the channel', () {
      final (:controller, :transport) = rig();
      controller.setSalesChannel('ch_gofood');

      controller.pickCustomer(
        const TransactionDetail(customerId: 'c5', customerName: 'Sari'),
      );

      expect(controller.detail.salesChannelId, 'ch_gofood');
    });

    test('a resumed basket brings its channel, and one without brings the '
        'default', () async {
      final (:controller, :transport) = rig();
      controller.setSalesChannel('ch_grab');

      await controller.restore(
        const TransactionDetail(tableNumber: '4', salesChannelId: 'ch_gofood'),
      );
      expect(controller.detail.salesChannelId, 'ch_gofood');

      await controller.restore(const TransactionDetail(tableNumber: '5'));
      expect(controller.detail.salesChannelId, '');
    });
  });

  group('the customer the company nominates', () {
    // The server already attributes a sale to `default_customer_id` when the till sends no
    // customer (`pos_service.go:1509`), and it refuses the sale outright with
    // `pos_customer_required` when there is no default either. The till therefore has to know
    // the id: without it the summary row says "add a detail" for a sale that already has a
    // customer on it, and the cashier is left guessing who the receipt is for.

    test(
      'is attached as soon as the sheet opens, without asking the server',
      () async {
        final (:controller, :transport) = rig(defaultCustomerId: 'c1');
        opening(transport, customers: [contactJson('c1', 'UMUM')]);

        await controller.open();

        expect(controller.detail.customerId, 'c1');
        expect(controller.detail.customerName, 'UMUM');
      },
    );

    test('is attached before the sheet is opened at all', () {
      // The row is drawn on the till, where the sheet may never be opened. A customer that only
      // appeared once the sheet had been opened would make the row lie until then.
      final (:controller, :transport) = rig(defaultCustomerId: 'c1');

      expect(controller.detail.customerId, 'c1');
    });

    test('does not override a customer the cashier already picked', () async {
      final (:controller, :transport) = rig(defaultCustomerId: 'c1');
      opening(
        transport,
        customers: [contactJson('c1', 'UMUM'), contactJson('c2', 'Budi')],
      );

      controller.pickCustomer(
        const TransactionDetail(customerId: 'c2', customerName: 'Budi'),
      );
      await controller.open();

      expect(controller.detail.customerId, 'c2');
      expect(controller.detail.customerName, 'Budi');
    });

    test('a default the list does not name is still attached', () async {
      // The list is one page of fifty. A default customer outside it must still be attached:
      // the id is what the sale carries, and the server does not need the name.
      final (:controller, :transport) = rig(defaultCustomerId: 'c9');
      opening(transport, customers: [contactJson('c1', 'Budi')]);

      await controller.open();

      expect(controller.detail.customerId, 'c9');
      expect(controller.detail.customerName, isNull);
    });

    test('is named without the sheet being opened', () async {
      // The row is drawn on the till from the first frame. Until the name arrived it read
      // "Pelanggan: Pelanggan", and it only arrived once the cashier had opened the sheet.
      final (:controller, :transport) = rig(defaultCustomerId: 'c9');
      transport.respond(ok(contactJson('c9', 'UMUM')));

      await controller.loadDefault();

      expect(controller.detail.customerId, 'c9');
      expect(controller.detail.customerName, 'UMUM');
      // Read by id, so a default outside the picker's first page is found all the same.
      expect(transport.requests.single.path, '/api/v1/master/contacts/c9');
    });

    test('keeps the name for the next sale', () async {
      final (:controller, :transport) = rig(defaultCustomerId: 'c9');
      transport.respond(ok(contactJson('c9', 'UMUM')));
      await controller.loadDefault();

      controller.pickCustomer(
        const TransactionDetail(customerId: 'c2', customerName: 'Budi'),
      );
      controller.reset();

      expect(controller.detail.customerId, 'c9');
      expect(controller.detail.customerName, 'UMUM');
    });

    test('does not put its name on a customer the cashier picked', () async {
      final (:controller, :transport) = rig(defaultCustomerId: 'c9');
      transport.respond(ok(contactJson('c9', 'UMUM')));

      controller.pickCustomer(
        const TransactionDetail(customerId: 'c2', customerName: 'Budi'),
      );
      await controller.loadDefault();

      expect(controller.detail.customerId, 'c2');
      expect(controller.detail.customerName, 'Budi');
    });

    test('stays attached, unnamed, when the name cannot be read', () async {
      // The id is what the sale carries; the name is only for the row.
      final (:controller, :transport) = rig(defaultCustomerId: 'c9');
      transport.fail(TransportException('offline'));

      await controller.loadDefault();

      expect(controller.detail.customerId, 'c9');
      expect(controller.detail.customerName, isNull);
    });

    test('asks for nothing when the company has no default', () async {
      final (:controller, :transport) = rig();

      await controller.loadDefault();

      expect(transport.requests, isEmpty);
    });

    test('there is no default when the company has none', () async {
      final (:controller, :transport) = rig();
      opening(transport);

      await controller.open();

      expect(controller.detail.customerId, isEmpty);
    });
  });

  group('whether a customer may be created here', () {
    // `POST /pos/customers` needs `pos.quick_create` or `master.contact.manage`. A button drawn
    // for someone holding neither would be refused by the server, so it is not drawn at all
    // (R-26).

    test('is asked of the caller, not decided here', () {
      final (:controller, :transport) = rig(canCreateContact: false);

      expect(controller.canCreateContact, isFalse);
    });

    test('can be changed once the caller knows, and the picker hears it', () {
      // The till reads the cashier's permissions after it is built, so the answer arrives late.
      final (:controller, :transport) = rig(canCreateContact: false);
      var heard = 0;
      controller.addListener(() => heard++);

      controller.canCreateContact = true;

      expect(controller.canCreateContact, isTrue);
      expect(heard, 1);
    });

    test('setting the same answer again tells nobody', () {
      final (:controller, :transport) = rig(canCreateContact: true);
      var heard = 0;
      controller.addListener(() => heard++);

      controller.canCreateContact = true;

      expect(heard, 0);
    });

    test('defaults to allowed when the caller does not say', () {
      // The caller is the one holding the permission list; a caller that has not worked it out
      // yet is not the same as one that has said no.
      final transport = FakeApiTransport();
      final controller = TransactionDetailController(
        client: ApiClient(transport: transport, language: () => 'id'),
        outletId: 'out_1',
      );
      addTearDown(controller.dispose);

      expect(controller.canCreateContact, isTrue);
    });
  });
}

void restoring() {
  // A held basket carries the customer's id and nothing else about them, so resuming it has to
  // find the name again for the row: the source resolves it from the picker's own list, and this
  // reads it by id, as `loadDefault` does (a list is one page of fifty, and the customer is not
  // promised to be on it).
  group('taking back what a held basket carried', () {
    const held = TransactionDetail(
      customerId: 'c2',
      customerMemo: 'Alergi kacang',
      tableNumber: '4',
      queueNumber: 'A-7',
    );

    test('puts all four fields back at once, the customer as attached but '
        'not yet named', () async {
      final (:controller, :transport) = rig();
      transport.respond(ok(contactJson('c2', 'Budi')));

      final done = controller.restore(held);

      // Before the name has come: what the cashier sees the moment the basket opens.
      expect(controller.detail.customerId, 'c2');
      expect(controller.detail.customerMemo, 'Alergi kacang');
      expect(controller.detail.tableNumber, '4');
      expect(controller.detail.queueNumber, 'A-7');
      expect(controller.detail.customerName, '');
      await done;
    });

    test('names the customer by id', () async {
      final (:controller, :transport) = rig();
      transport.respond(ok(contactJson('c2', 'Budi')));

      await controller.restore(held);

      expect(controller.detail.customerName, 'Budi');
      expect(transport.requests.single.path, '/api/v1/master/contacts/c2');
    });

    test(
      'a customer whose name cannot be read stays attached, and unnamed',
      () async {
        final (:controller, :transport) = rig();
        transport.fail(TransportException('offline'));

        await controller.restore(held);

        expect(controller.detail.customerId, 'c2');
        expect(controller.detail.customerName, '');
      },
    );

    test(
      'does not name a customer the cashier has changed in the meantime',
      () async {
        final transport = HeldTransport();
        final controller = TransactionDetailController(
          client: ApiClient(transport: transport, language: () => 'id'),
          outletId: 'out_1',
        );
        addTearDown(controller.dispose);
        final done = controller.restore(held);

        controller.pickCustomer(
          const TransactionDetail(customerId: 'c5', customerName: 'Sari'),
        );
        transport.release(0, ok(contactJson('c2', 'Budi')));
        await done;

        expect(controller.detail.customerId, 'c5');
        expect(controller.detail.customerName, 'Sari');
      },
    );

    test('a basket with no customer asks for no name', () async {
      final (:controller, :transport) = rig();

      await controller.restore(const TransactionDetail(tableNumber: '4'));

      expect(transport.requests, isEmpty);
      expect(controller.detail.customerName, isNull);
      expect(controller.detail.tableNumber, '4');
    });
  });

  group('customer pricing', () {
    test('a customer picked from the list brings its price and discount categories', () async {
      final (:controller, :transport) = rig();
      opening(
        transport,
        customers: [
          {
            ...contactJson('c1', 'Toko Maju'),
            'price_category_id': 'grosir',
            'discount_category_id': 'member',
            'default_discount_formula': '5',
          },
        ],
      );
      await controller.open();
      final row = switch (controller.state) {
        Ready(:final data) => data.single,
        _ => TransactionDetail.empty,
      };

      controller.pickCustomer(row);

      final pricing = controller.detail.pricingCustomer;
      expect(pricing.priceCategoryId, 'grosir');
      expect(pricing.discountCategoryId, 'member');
      expect(pricing.defaultDiscountFormula, '5');
    });

    test('picking no customer takes the categories off', () async {
      final (:controller, :transport) = rig();
      controller.pickCustomer(
        const TransactionDetail(customerId: 'c1', customerPriceCategoryId: 'g'),
      );
      controller.pickCustomer(TransactionDetail.empty);
      expect(controller.detail.pricingCustomer.priceCategoryId, '');
    });
  });

  group('customer pricing read by id', () {
    Map<String, Object?> priced(String id, String name) => {
      ...contactJson(id, name),
      'price_category_id': 'grosir',
      'discount_category_id': 'member',
    };

    test('the default customer brings its categories, and keeps them for the next sale', () async {
      final (:controller, :transport) = rig(defaultCustomerId: 'c9');
      transport.respond(ok(priced('c9', 'UMUM')));
      await controller.loadDefault();
      expect(controller.detail.pricingCustomer.priceCategoryId, 'grosir');

      controller.reset();
      expect(controller.detail.pricingCustomer.discountCategoryId, 'member');
    });

    test('a resumed basket reads its customer categories back', () async {
      final (:controller, :transport) = rig();
      transport.respond(ok(priced('c2', 'Budi')));
      await controller.restore(const TransactionDetail(customerId: 'c2'));
      expect(controller.detail.pricingCustomer.priceCategoryId, 'grosir');
    });
  });

  group('the activity item of the sale', () {
    const item = ActivityItemForSale(
      itemId: 'ai_1',
      label: 'Janji Temu · 21 Des 2026',
      customer: (id: 'c1', name: 'Budi'),
      sales: (id: 's1', name: 'Dr. Dewi'),
    );
    Map<String, Object?> priced(String id, String name) => {
      ...contactJson(id, name),
      'price_category_id': 'grosir',
    };

    test('brings its customer, then their pricing', () async {
      final (:controller, :transport) = rig(defaultCustomerId: 'c9');
      transport.respond(ok(priced('c1', 'Budi')));
      controller.setMemo('catatan');

      final done = controller.pickActivityItem(item, salesOn: true);
      // On the sale at once: the read only prices it.
      expect(controller.detail.activityItemId, 'ai_1');
      expect(controller.detail.customerId, 'c1');
      expect(controller.detail.customerName, 'Budi');
      expect(controller.detail.salesId, 's1');
      await done;

      expect(uriOf(transport.requests.single).path, endsWith('/c1'));
      expect(controller.detail.customerPriceCategoryId, 'grosir');
      expect(controller.detail.activityItemLabel, item.label);
      expect(controller.detail.customerMemo, 'catatan');
    });

    test(
      'offline the customer is priced once the connection is back',
      () async {
        final (:controller, :transport) = rig();
        transport.fail(TransportException('offline'));
        await controller.pickActivityItem(item, salesOn: false);
        expect(controller.detail.customerId, 'c1');
        expect(controller.detail.salesId, '');

        transport.respond(ok(priced('c1', 'Budi')));
        await controller.retryUnreadContacts();

        expect(controller.detail.customerPriceCategoryId, 'grosir');
      },
    );

    test('the customer already on the sale keeps their pricing, without a '
        'read', () async {
      final (:controller, :transport) = rig();
      controller.pickCustomer(
        const TransactionDetail(
          customerId: 'c1',
          customerName: 'Budi',
          customerPriceCategoryId: 'grosir',
        ),
      );

      await controller.pickActivityItem(item, salesOn: false);

      expect(controller.detail.customerPriceCategoryId, 'grosir');
      expect(controller.detail.activityItemId, 'ai_1');
      expect(transport.requests, isEmpty);
    });

    test('an item without a customer leaves the one on the sale, without a '
        'read', () async {
      final (:controller, :transport) = rig(defaultCustomerId: 'c9');
      await controller.pickActivityItem(
        const ActivityItemForSale(itemId: 'ai_2', label: 'x'),
        salesOn: true,
      );
      expect(controller.detail.customerId, 'c9');
      expect(controller.detail.activityItemId, 'ai_2');
      expect(transport.requests, isEmpty);
    });

    test('is taken off by the cashier, leaving the customer, and by the next '
        'sale', () async {
      final (:controller, :transport) = rig();
      var told = 0;
      controller
        ..setActivityItem('ai_1', 'Janji Temu')
        ..pickCustomer(const TransactionDetail(customerId: 'c1'))
        ..addListener(() => told++)
        ..removeActivityItem();
      expect(told, 1);
      expect(controller.detail.activityItemId, '');
      expect(controller.detail.activityItemLabel, isNull);
      expect(controller.detail.customerId, 'c1');

      controller
        ..setActivityItem('ai_1', 'Janji Temu')
        ..reset();
      expect(controller.detail.activityItemId, '');
      controller.setActivityItem(null, 'tanpa id');
      expect(controller.detail.activityItemLabel, isNull);
      expect(transport.requests, isEmpty);
    });
  });

  // A contact that could not be read offline is read again once the server is reachable (the
  // till calls [retryUnreadContacts] when a sync gets through), and its live pricing then
  // replaces what the sale was priced with meanwhile.
  group('reading a customer again once the connection is back', () {
    Map<String, Object?> priced(String id, String name, String category) => {
      ...contactJson(id, name),
      'price_category_id': category,
      'discount_category_id': 'member',
    };

    test('the default customer, unread at start, is read and priced', () async {
      final (:controller, :transport) = rig(defaultCustomerId: 'c9');
      transport.fail(TransportException('offline'));
      await controller.loadDefault();
      expect(controller.detail.pricingCustomer.priceCategoryId, '');

      transport.respond(ok(priced('c9', 'UMUM', 'grosir')));
      await controller.retryUnreadContacts();

      expect(controller.detail.customerName, 'UMUM');
      expect(controller.detail.pricingCustomer.priceCategoryId, 'grosir');
      // Kept for the next sale.
      controller.reset();
      expect(controller.detail.pricingCustomer.priceCategoryId, 'grosir');

      // Read once: nothing is asked again.
      final asked = transport.requests.length;
      await controller.retryUnreadContacts();
      expect(transport.requests.length, asked);
    });

    test('is tried again while it still cannot be read', () async {
      final (:controller, :transport) = rig(defaultCustomerId: 'c9');
      transport.fail(TransportException('offline'));
      await controller.loadDefault();

      transport.fail(TransportException('offline'));
      await controller.retryUnreadContacts();
      transport.respond(ok(priced('c9', 'UMUM', 'grosir')));
      await controller.retryUnreadContacts();

      expect(controller.detail.pricingCustomer.priceCategoryId, 'grosir');
    });

    test("a resumed basket's customer, unread offline, is read and its live "
        'pricing replaces what the basket carried', () async {
      final (:controller, :transport) = rig();
      transport.fail(TransportException('offline'));
      await controller.restore(
        const TransactionDetail(
          customerId: 'c2',
          customerPriceCategoryId: 'grosir',
        ),
      );
      expect(controller.detail.pricingCustomer.priceCategoryId, 'grosir');

      transport.respond(ok(priced('c2', 'Budi', 'grosir_baru')));
      await controller.retryUnreadContacts();

      expect(controller.detail.customerName, 'Budi');
      expect(controller.detail.pricingCustomer.priceCategoryId, 'grosir_baru');
      expect(transport.requests.last.path, '/api/v1/master/contacts/c2');
    });

    test('a customer changed meanwhile is not read again', () async {
      final (:controller, :transport) = rig();
      transport.fail(TransportException('offline'));
      await controller.restore(const TransactionDetail(customerId: 'c2'));
      controller.pickCustomer(
        const TransactionDetail(customerId: 'c5', customerName: 'Sari'),
      );
      final asked = transport.requests.length;

      await controller.retryUnreadContacts();

      expect(transport.requests.length, asked);
      expect(controller.detail.customerId, 'c5');
    });

    test('a refusal is an answer, and is not asked again', () async {
      final (:controller, :transport) = rig(defaultCustomerId: 'c9');
      transport.respond(
        TransportResponse(status: 404, headers: _json, body: '{}'),
      );
      await controller.loadDefault();
      final asked = transport.requests.length;

      await controller.retryUnreadContacts();

      expect(transport.requests.length, asked);
    });

    test('nothing unread asks nothing', () async {
      final (:controller, :transport) = rig();
      await controller.retryUnreadContacts();
      expect(transport.requests, isEmpty);
    });

    test('a server error is not an answer, and is asked again', () async {
      final (:controller, :transport) = rig(defaultCustomerId: 'c9');
      transport.respond(
        TransportResponse(status: 503, headers: _json, body: '{}'),
      );
      await controller.loadDefault();

      transport.respond(ok(priced('c9', 'UMUM', 'grosir')));
      await controller.retryUnreadContacts();

      expect(transport.requests, hasLength(2));
      expect(controller.detail.pricingCustomer.priceCategoryId, 'grosir');
    });

    test('two retries at once read each customer once', () async {
      final (:controller, :transport) = rig(defaultCustomerId: 'c9');
      transport.fail(TransportException('offline'));
      await controller.loadDefault();
      transport.fail(TransportException('offline'));
      await controller.restore(const TransactionDetail(customerId: 'c2'));
      final before = transport.requests.length;
      // Answers for twice as many reads as there should be: a second read is counted, not thrown.
      transport
        ..respond(ok(priced('c9', 'UMUM', 'grosir')))
        ..respond(ok(priced('c2', 'Budi', 'grosir')))
        ..respond(ok(priced('c9', 'UMUM', 'grosir')))
        ..respond(ok(priced('c2', 'Budi', 'grosir')));

      await Future.wait([
        controller.retryUnreadContacts(),
        controller.retryUnreadContacts(),
      ]);

      final paths = [
        for (final r in transport.requests.skip(before)) uriOf(r).path,
      ];
      expect(paths, [
        '/api/v1/master/contacts/c9',
        '/api/v1/master/contacts/c2',
      ]);
      expect(controller.detail.customerName, 'Budi');
    });

    test('a resumed basket of the default customer is read once, by the '
        "default's read", () async {
      final (:controller, :transport) = rig(defaultCustomerId: 'c9');
      transport.fail(TransportException('offline'));
      await controller.loadDefault();
      transport.fail(TransportException('offline'));
      await controller.restore(
        const TransactionDetail(
          customerId: 'c9',
          customerPriceCategoryId: 'lama',
        ),
      );
      final before = transport.requests.length;
      transport
        ..respond(ok(priced('c9', 'UMUM', 'grosir')))
        ..respond(ok(priced('c9', 'UMUM', 'grosir')));

      await controller.retryUnreadContacts();

      expect(transport.requests.length - before, 1);
      expect(controller.detail.pricingCustomer.priceCategoryId, 'grosir');
      // Nothing is left to read.
      await controller.retryUnreadContacts();
      expect(transport.requests.length - before, 1);
    });

    test('a slow read of the customer before does not clear the mark of the '
        'customer the sale has now', () async {
      final transport = HeldTransport();
      final controller = TransactionDetailController(
        client: ApiClient(transport: transport, language: () => 'id'),
        outletId: 'out_1',
      );
      addTearDown(controller.dispose);
      TransportResponse serverError() =>
          TransportResponse(status: 503, headers: _json, body: '{}');

      // X could not be read, and is read again slowly.
      final restoringX = controller.restore(
        const TransactionDetail(customerId: 'cx'),
      );
      transport.release(0, serverError());
      await restoringX;
      final retryingX = controller.retryUnreadContacts();
      await pumpEventQueue();
      expect(transport.requests, hasLength(2));

      // Meanwhile the cashier resumes Z, which cannot be read either.
      final restoringZ = controller.restore(
        const TransactionDetail(customerId: 'cz'),
      );
      transport.release(2, serverError());
      await restoringZ;

      // X's read lands now.
      transport.release(1, ok(contactJson('cx', 'Xena')));
      await retryingX;
      expect(controller.detail.customerId, 'cz');

      // Z is still unread, so it is asked again.
      final retryingZ = controller.retryUnreadContacts();
      await pumpEventQueue();
      expect(transport.requests, hasLength(4));
      expect(uriOf(transport.requests[3]).path, '/api/v1/master/contacts/cz');
      transport.release(3, ok(contactJson('cz', 'Zaki')));
      await retryingZ;
      expect(controller.detail.customerName, 'Zaki');
    });
  });

  // The till's refresh reads the POS settings again and puts them on the detail: a table number
  // switched on, or another default customer, reaches the till without a new shift.
  group('applying the settings again', () {
    test('switches the table and queue fields, and says so', () {
      final (:controller, transport: _) = rig();
      var told = 0;
      controller.addListener(() => told++);

      controller.applyPreferences(
        const POSPreferences(
          requireShift: true,
          showTableNumber: true,
          showQueueNumber: true,
        ),
      );

      expect(controller.showTableNumber, isTrue);
      expect(controller.showQueueNumber, isTrue);
      expect(told, 1);
    });

    test('the same settings change nothing and ask nothing', () {
      final (:controller, :transport) = rig(showTableNumber: true);
      var told = 0;
      controller.addListener(() => told++);

      controller.applyPreferences(
        const POSPreferences(requireShift: true, showTableNumber: true),
      );

      expect(told, 0);
      expect(transport.requests, isEmpty);
    });

    test('a new default customer takes the place of the old one, and is '
        'named', () async {
      final (:controller, :transport) = rig(defaultCustomerId: 'c1');
      transport.respond(ok(contactJson('c2', 'UMUM BARU')));

      controller.applyPreferences(
        const POSPreferences(requireShift: true, defaultCustomerId: 'c2'),
      );
      await settle();

      expect(controller.defaultCustomerId, 'c2');
      expect(controller.detail.customerId, 'c2');
      expect(controller.detail.customerName, 'UMUM BARU');
      // The next sale starts from the new default too.
      controller.reset();
      expect(controller.detail.customerId, 'c2');
    });

    test(
      'a customer the cashier picked stays when the default changes',
      () async {
        final (:controller, :transport) = rig(defaultCustomerId: 'c1');
        controller.pickCustomer(
          const TransactionDetail(customerId: 'c7', customerName: 'Budi'),
        );
        transport.respond(ok(contactJson('c2', 'UMUM BARU')));

        controller.applyPreferences(
          const POSPreferences(requireShift: true, defaultCustomerId: 'c2'),
        );
        await settle();

        expect(controller.detail.customerId, 'c7');
      },
    );

    test('a default taken away leaves a fresh sale without one', () {
      final (:controller, transport: _) = rig(defaultCustomerId: 'c1');

      controller.applyPreferences(const POSPreferences(requireShift: true));

      expect(controller.detail.customerId, '');
    });

    test('queue numbering switched on reads the next number', () async {
      final (:controller, :transport) = rig(showQueueNumber: true);
      transport.respond(ok({'next_queue_number': '12'}));

      controller.applyPreferences(
        const POSPreferences(
          requireShift: true,
          showQueueNumber: true,
          queueNumberAuto: true,
        ),
      );
      await settle();

      expect(controller.detail.queueNumber, '12');
    });
  });

  group('refreshing', () {
    test('reads the default customer and the picker\'s page again', () async {
      final (:controller, :transport) = rig(defaultCustomerId: 'c1');
      opening(transport, customers: [contactJson('c1', 'UMUM')]);
      await controller.open();

      transport
        ..respond(ok(contactJson('c1', 'UMUM (baru)')))
        ..respond(
          page([contactJson('c1', 'UMUM (baru)'), contactJson('c3', 'Sari')]),
        );
      expect(await controller.refresh(), isNull);

      expect(controller.detail.customerName, 'UMUM (baru)');
      final rows = (controller.state as Ready<List<TransactionDetail>>).data;
      expect(rows.map((r) => r.customerName), ['UMUM (baru)', 'Sari']);
    });

    test(
      'keeps the picker\'s rows when the read fails, and answers why',
      () async {
        final (:controller, :transport) = rig();
        opening(transport, customers: [contactJson('c1', 'Budi')]);
        await controller.open();

        transport.fail(TransportException('offline'));
        final failure = await controller.refresh();

        expect(failure, isA<TransportException>());
        final rows = (controller.state as Ready<List<TransactionDetail>>).data;
        expect(rows.map((r) => r.customerName), ['Budi']);
      },
    );

    test(
      'a default customer that could not be read is a failure too',
      () async {
        final (:controller, :transport) = rig(defaultCustomerId: 'c1');
        transport
          ..respond(
            TransportResponse(
              status: 503,
              headers: _json,
              body: '{"error":{"message":"down"}}',
            ),
          )
          ..respond(page([contactJson('c1', 'UMUM')]));

        expect(await controller.refresh(), isNotNull);
      },
    );
  });

  group('the copy kept on the tablet', () {
    final savedAt = DateTime.utc(2026, 12, 13, 9);

    ({TransactionDetailController controller, FakeApiTransport transport})
    copied(FakeTillCacheStore store, {String? defaultCustomerId}) {
      final transport = FakeApiTransport();
      final controller = TransactionDetailController(
        client: ApiClient(transport: transport, language: () => 'id'),
        outletId: 'out_1',
        defaultCustomerId: defaultCustomerId,
        debounce: const Duration(milliseconds: 20),
        copy: TillCopy(
          store: store,
          companyId: 'comp_1',
          outletId: 'out_1',
          now: () => savedAt,
        ),
      );
      addTearDown(controller.dispose);
      return (controller: controller, transport: transport);
    }

    test('keeps the picker\'s first page and the default customer', () async {
      final store = FakeTillCacheStore();
      final (:controller, :transport) = copied(store, defaultCustomerId: 'c1');
      transport.respond(ok(contactJson('c1', 'UMUM')));
      await controller.loadDefault();
      opening(transport, customers: [contactJson('c1', 'UMUM')]);
      await controller.open();
      await settle(10);

      final kept = await store.read('comp_1', 'out_1');
      expect(kept.defaultCustomer?.value.name, 'UMUM');
      expect(kept.customers?.value.map((c) => c.name), ['UMUM']);
    });

    test('names who the server books the sale to', () async {
      final store = FakeTillCacheStore();
      final first = copied(store, defaultCustomerId: 'c1');
      // Nothing read yet, nothing kept.
      expect(first.controller.soldToName, isNull);
      first.transport.respond(ok(contactJson('c1', 'UMUM')));
      await first.controller.loadDefault();
      expect(first.controller.soldToName, 'UMUM');

      // Opened again: the copy names it while the read is out, and when the server cannot answer.
      final again = copied(store, defaultCustomerId: 'c1');
      again.transport.respond(
        TransportResponse(status: 500, headers: _json, body: '{}'),
      );
      await again.controller.loadDefault();
      await settle(10);
      expect(again.controller.detail.customerName, isNull);
      expect(again.controller.soldToName, 'UMUM');

      again.controller.pickCustomer(TransactionDetail.empty);
      expect(again.controller.soldToName, 'UMUM');
      again.controller.pickCustomer(
        const TransactionDetail(customerId: 'c5', customerName: 'Sari'),
      );
      expect(again.controller.soldToName, 'Sari');
      // A customer of its own whose name is not known is not the default one.
      again.controller.pickCustomer(const TransactionDetail(customerId: 'c6'));
      expect(again.controller.soldToName, isNull);

      // The copy of another default says nothing about this one.
      final other = copied(store, defaultCustomerId: 'c2');
      other.transport.respond(
        TransportResponse(status: 500, headers: _json, body: '{}'),
      );
      await other.controller.loadDefault();
      await settle(10);
      expect(other.controller.soldToName, isNull);
    });

    test('offline, the picker offers the copy, searched by name', () async {
      final store = FakeTillCacheStore();
      await store.write(
        'comp_1',
        'out_1',
        TillCache(
          customers: TillCachePart(
            value: const [
              Contact(id: 'c1', name: 'Budi'),
              Contact(id: 'c2', name: 'Sari'),
            ],
            savedAt: savedAt,
          ),
        ),
      );
      final (:controller, :transport) = copied(store);
      transport.fail(TransportException('offline'));

      await controller.open();
      expect(
        (controller.state as Ready<List<TransactionDetail>>).data.map(
          (r) => r.customerName,
        ),
        ['Budi', 'Sari'],
      );

      transport.fail(TransportException('offline'));
      controller.setSearch('sar');
      await settle();
      expect(
        (controller.state as Ready<List<TransactionDetail>>).data.map(
          (r) => r.customerName,
        ),
        ['Sari'],
      );
    });

    test('offline, the default customer is named from the copy', () async {
      final store = FakeTillCacheStore();
      await store.write(
        'comp_1',
        'out_1',
        TillCache(
          defaultCustomer: TillCachePart(
            value: const Contact(id: 'c1', name: 'UMUM'),
            savedAt: savedAt,
          ),
        ),
      );
      final (:controller, :transport) = copied(store, defaultCustomerId: 'c1');
      transport.fail(TransportException('offline'));

      await controller.loadDefault();

      expect(controller.detail.customerName, 'UMUM');
    });

    // The copy of another default is not this one's name.
    test('a kept default of another customer is not used', () async {
      final store = FakeTillCacheStore();
      await store.write(
        'comp_1',
        'out_1',
        TillCache(
          defaultCustomer: TillCachePart(
            value: const Contact(id: 'c9', name: 'LAMA'),
            savedAt: savedAt,
          ),
        ),
      );
      final (:controller, :transport) = copied(store, defaultCustomerId: 'c1');
      transport.fail(TransportException('offline'));

      await controller.loadDefault();

      expect(controller.detail.customerName, isNull);
    });
  });
}
