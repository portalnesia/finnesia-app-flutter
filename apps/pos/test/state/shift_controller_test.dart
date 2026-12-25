/*
 * Copyright (c) Portalnesia - All Rights Reserved
 * Unauthorized copying of this file, via any medium is strictly prohibited
 * Proprietary and confidential
 * Written by Putu Aditya <aditya@portalnesia.com>
 */

import 'dart:convert';

import 'package:flutter_test/flutter_test.dart';
import 'package:pn_pos/src/pos_till_cache.dart';
import 'package:pn_pos/src/pos_till_cache_fake.dart';
import 'package:pn_pos/src/shift_gate.dart';
import 'package:pn_types/src/api/api_error.dart';
import 'package:pn_types/src/api/client.dart';
import 'package:pn_types/src/api/http_method.dart';
import 'package:pn_types/src/api/transport.dart';
import 'package:pn_types/src/api/transport_fake.dart';
import 'package:pn_types/src/native/analytics_fake.dart';
import 'package:pn_types/src/pos_shift.dart';
import 'package:pos/shift/shift_forms_controller.dart';
import 'package:pos/shift/submit_problem.dart';
import 'package:pos/state/loadable.dart';
import 'package:pos/state/shift_controller.dart';
import 'package:pos/till/cart_parking.dart';

// Written new: the decision is spread over a page (two queries and a `useSyncExternalStore`)
// and the gate's open form, so there is no single source to port. What is ported is the rule
// (`resolveShiftGate`, in `pn_pos`) and the reason the resume decision is kept in memory only
// (`plan/ui/findings.md` F6).

String shiftJson({String id = 's1', String cashierId = 'u1'}) => jsonEncode({
  'id': id,
  'number': 'SH-0001',
  'cashier_id': cashierId,
  'outlet_id': 'out_1',
  'opened_at': '2026-09-20T01:00:00Z',
  'opening_cash': 100000,
  'total_sales': 0,
  'total_transactions': 0,
});

TransportResponse ok(String data) => TransportResponse(
  status: 200,
  headers: {'content-type': 'application/json'},
  body: '{"data":$data}',
);

TransportResponse failure(int status, String message) => TransportResponse(
  status: status,
  headers: {'content-type': 'application/json'},
  body: jsonEncode({
    'error': {'message': message},
  }),
);

TransportResponse settings({bool requireShift = true}) =>
    ok('{"require_shift":$requireShift}');

/// What the till reads when it opens: the active shift, then the settings.
void answer(
  FakeApiTransport transport, {
  String? shift,
  bool requireShift = true,
}) {
  transport.respond(ok(shift ?? 'null'));
  transport.respond(settings(requireShift: requireShift));
}

/// Neither read is answered: the tablet has no connection.
void offline(FakeApiTransport transport) => transport
  ..fail(TransportException('down'))
  ..fail(TransportException('down'));

/// The device clock in these tests.
final now = DateTime.utc(2026, 12, 13, 9);

({
  ShiftController controller,
  FakeApiTransport transport,
  FakeAnalytics analytics,
})
rig({
  String userId = 'u1',
  TillCacheStore? store,
  DateTime Function()? clock,
  Future<CartParkOutcome> Function()? onShiftEnded,
}) {
  final transport = FakeApiTransport();
  final analytics = FakeAnalytics();
  final controller = ShiftController(
    client: ApiClient(transport: transport, language: () => 'id'),
    outletId: 'out_1',
    userId: userId,
    analytics: analytics,
    copyStore: store,
    companyId: 'co_1',
    now: clock ?? () => now,
    onShiftEnded: onShiftEnded,
  );
  addTearDown(controller.dispose);
  return (controller: controller, transport: transport, analytics: analytics);
}

void main() {
  group('reading what the till needs', () {
    test(
      'asks for the shift of the paired outlet, and for the settings, once',
      () async {
        final (:controller, :transport, analytics: _) = rig();
        answer(transport);

        await controller.load();

        expect(transport.requests, hasLength(2));
        final active = transport.requests.singleWhere(
          (r) => r.path.startsWith('/api/v1/pos/shifts/active'),
        );
        expect(active.path, contains('outlet_id=out_1'));
        expect(
          transport.requests.where((r) => r.path == '/api/v1/pos/settings'),
          hasLength(1),
        );
      },
    );

    test('has decided nothing until both have answered', () async {
      final (:controller, :transport, analytics: _) = rig();
      answer(transport);

      final loading = controller.load();

      expect(controller.gate, ShiftGateState.loading);
      await loading;
    });

    test('says why it could not read, and reads again when asked', () async {
      final (:controller, :transport, analytics: _) = rig();
      transport.respond(failure(500, 'boom'));
      transport.respond(settings());

      await controller.load();

      expect(controller.state, isA<Failed<ShiftContext>>());
      // Failed is not "no shift": the till must not offer to open one it may already have.
      expect(controller.gate, ShiftGateState.loading);

      answer(transport);
      await controller.load();
      expect(controller.gate, ShiftGateState.shiftRequired);
    });
  });

  group('which screen the cashier gets', () {
    test('a shift is required and none is open', () async {
      final (:controller, :transport, analytics: _) = rig();
      answer(transport);
      await controller.load();

      expect(controller.gate, ShiftGateState.shiftRequired);
    });

    test('no shift is required, so the till is open', () async {
      final (:controller, :transport, analytics: _) = rig();
      answer(transport, requireShift: false);
      await controller.load();

      expect(controller.gate, ShiftGateState.cart);
    });

    test('the cashier own shift is shown first, not sold into', () async {
      final (:controller, :transport, analytics: _) = rig();
      answer(transport, shift: shiftJson());
      await controller.load();

      expect(controller.gate, ShiftGateState.alreadyOpen);
    });

    test('and continuing it opens the till', () async {
      final (:controller, :transport, analytics: _) = rig();
      answer(transport, shift: shiftJson());
      await controller.load();

      controller.resume();

      expect(controller.gate, ShiftGateState.cart);
    });

    test(
      'another cashier drawer stays theirs, whatever was continued',
      () async {
        final (:controller, :transport, analytics: _) = rig();
        answer(transport, shift: shiftJson(cashierId: 'someone_else'));
        await controller.load();

        controller.resume();

        expect(controller.gate, ShiftGateState.heldByOther);
      },
    );

    test('a decision about one shift does not carry to another', () async {
      final (:controller, :transport, analytics: _) = rig();
      answer(transport, shift: shiftJson(id: 'yesterday'));
      await controller.load();
      controller.resume();

      // The shift was closed elsewhere and a new one opened: the answer given to the old one
      // must not open the new one (F6, "silently resume yesterday's shift").
      answer(transport, shift: shiftJson(id: 'today'));
      await controller.load();

      expect(controller.gate, ShiftGateState.alreadyOpen);
    });

    test('a new controller starts with nothing continued', () async {
      final first = rig();
      answer(first.transport, shift: shiftJson());
      await first.controller.load();
      first.controller.resume();

      final second = rig();
      answer(second.transport, shift: shiftJson());
      await second.controller.load();

      // Memory only: a launch, or the next cashier, sees the shift again.
      expect(second.controller.gate, ShiftGateState.alreadyOpen);
    });
  });

  group('opening a shift', () {
    test('sends the outlet and the counted cash', () async {
      final (:controller, :transport, analytics: _) = rig();
      answer(transport);
      await controller.load();
      transport.respond(ok(shiftJson()));
      answer(transport, shift: shiftJson());

      await controller.open(150000);

      final open = transport.requests[2];
      expect(open.method, HttpMethod.post);
      expect(open.path, '/api/v1/pos/shifts/open');
      expect(jsonDecode(open.body!), {
        'outlet_id': 'out_1',
        'opening_cash': 150000,
        // Without it the server refuses the shift where a discount per unit is used.
        'supports_unit_discount': true,
        'forms_supported': true,
      });
    });

    test(
      'opens the till without asking to continue what was just opened',
      () async {
        final (:controller, :transport, analytics: _) = rig();
        answer(transport);
        await controller.load();
        transport.respond(ok(shiftJson()));
        answer(transport, shift: shiftJson());

        await controller.open(0);

        // Opening is the decision to continue, already made.
        expect(controller.gate, ShiftGateState.cart);
        expect(controller.openProblem, isNull);
      },
    );

    group('with the forms of opening a shift', () {
      Future<ShiftFormsController> formsOf(FakeApiTransport transport) async {
        final forms = ShiftFormsController(
          ApiClient(transport: transport, language: () => 'id'),
          ShiftStage.open,
        );
        addTearDown(forms.dispose);
        transport.respond(
          ok(
            '[{"template_id":"t1","version_id":"v1","name":"Buka toko",'
            '"required":true,"can_fill":true,"fields":'
            '[{"key":"a","label":"A","type":"text","required":true}]}]',
          ),
        );
        await forms.load();
        return forms;
      }

      test('sends nothing while a required answer is empty', () async {
        final (:controller, :transport, analytics: _) = rig();
        answer(transport);
        await controller.load();
        final forms = await formsOf(transport);

        await controller.open(0, forms: forms);

        expect(transport.requests, hasLength(3));
        expect(forms.entries.single.missing, {'values.a'});
        expect(controller.isOpening, isFalse);
      });

      test('sends the answers, and puts a refusal of one on its field, '
          'keeping what was typed', () async {
        final (:controller, :transport, analytics: _) = rig();
        answer(transport);
        await controller.load();
        final forms = await formsOf(transport);
        final entry = forms.entries.single;
        entry.answer(entry.values, 'a', 'values.a', 'ya');
        transport.respond(
          TransportResponse(
            status: 422,
            headers: {'content-type': 'application/json'},
            body: jsonEncode({
              'error': {
                'message': 'Ditolak',
                'details': [
                  {'field': 'forms.0.values.a', 'message': 'Salah'},
                ],
              },
            }),
          ),
        );

        // Read again after the refusal; an answer that does not come changes nothing.
        transport.fail(TransportException('down'));
        await controller.open(0, forms: forms);

        expect(jsonDecode(transport.requests[3].body!)['forms'], [
          {
            'template_id': 't1',
            'version_id': 'v1',
            'values': {'a': 'ya'},
          },
        ]);
        expect(entry.refused, {'values.a': 'Salah'});
        expect(entry.values, {'a': 'ya'});
        expect(controller.openProblem?.placedOnFields, isTrue);
      });
    });

    test('says what the server said when it refuses', () async {
      final (:controller, :transport, analytics: _) = rig();
      answer(transport);
      await controller.load();
      transport.respond(failure(422, 'Shift sudah terbuka di outlet ini'));

      await controller.open(0);

      expect(
        controller.openProblem?.message,
        'Shift sudah terbuka di outlet ini',
      );
      expect(controller.gate, ShiftGateState.shiftRequired);
      // Refused, so there is nothing new to read.
      expect(transport.requests, hasLength(3));
    });

    // A 5xx may have committed before it failed, so "no shift" is not known any more: the
    // cashier who taps again would be told a drawer is open that the screen never showed.
    test('checks the server when a failure may have gone through', () async {
      final (:controller, :transport, analytics: _) = rig();
      answer(transport);
      await controller.load();
      transport.respond(failure(500, 'boom'));
      answer(transport, shift: shiftJson());

      await controller.open(0);

      expect(transport.requests, hasLength(5));
      // The shift is there now, and the cashier did not knowingly continue it.
      expect(controller.gate, ShiftGateState.alreadyOpen);
    });

    test('a refusal about the opening cash goes on that field, and is placed '
        'there', () async {
      final (:controller, :transport, analytics: _) = rig();
      answer(transport);
      await controller.load();
      transport.respond(
        TransportResponse(
          status: 422,
          headers: {'content-type': 'application/json'},
          body: jsonEncode({
            'error': {
              'message': 'Ditolak',
              'details': [
                {'field': 'opening_cash', 'message': 'Tidak boleh negatif'},
              ],
            },
          }),
        ),
      );

      await controller.open(0);

      final SubmitProblem? problem = controller.openProblem;
      expect(problem?.fieldErrors, {'opening_cash': 'Tidak boleh negatif'});
      expect(problem?.placedOnFields, isTrue);
      expect(problem?.mayHaveSucceeded, isFalse);

      controller.openingCashEdited();
      expect(controller.openProblem?.fieldErrors, isEmpty);
    });

    test('a server error may have opened it: it is not the server\'s to '
        'explain', () async {
      final (:controller, :transport, analytics: _) = rig();
      answer(transport);
      await controller.load();
      transport.respond(failure(500, 'boom'));
      answer(transport);

      await controller.open(0);

      expect(controller.openProblem?.mayHaveSucceeded, isTrue);
    });

    test('a refusal is final, so it does not read again', () async {
      final (:controller, :transport, analytics: _) = rig();
      answer(transport);
      await controller.load();
      transport.respond(failure(409, 'nope'));

      await controller.open(0);

      expect(transport.requests, hasLength(3));
    });

    test('says the server could not be reached, without a message', () async {
      final (:controller, :transport, analytics: _) = rig();
      answer(transport);
      await controller.load();
      transport.fail(TransportException('offline'));

      await controller.open(0);

      expect(controller.openProblem, isNotNull);
      expect(controller.openProblem?.message, isNull);
      expect(controller.gate, ShiftGateState.shiftRequired);
    });

    test('forgets the last problem when the cashier tries again', () async {
      final (:controller, :transport, analytics: _) = rig();
      answer(transport);
      await controller.load();
      transport.respond(failure(422, 'nope'));
      await controller.open(0);
      transport.respond(ok(shiftJson()));
      answer(transport, shift: shiftJson());

      await controller.open(0);

      expect(controller.openProblem, isNull);
    });

    test('a double tap opens one shift', () async {
      final (:controller, :transport, analytics: _) = rig();
      answer(transport);
      await controller.load();
      transport.respond(ok(shiftJson()));
      answer(transport, shift: shiftJson());

      final first = controller.open(0);
      final second = controller.open(0);
      await Future.wait([first, second]);

      expect(
        transport.requests.where((r) => r.path == '/api/v1/pos/shifts/open'),
        hasLength(1),
      );
    });

    test('is busy while it is out, so the screen can say so', () async {
      final (:controller, :transport, analytics: _) = rig();
      answer(transport);
      await controller.load();
      transport.respond(ok(shiftJson()));
      answer(transport, shift: shiftJson());

      final opening = controller.open(0);
      expect(controller.isOpening, isTrue);
      await opening;

      expect(controller.isOpening, isFalse);
    });
  });

  test('says nothing after it is disposed', () async {
    final transport = FakeApiTransport();
    final controller = ShiftController(
      client: ApiClient(transport: transport, language: () => 'id'),
      outletId: 'out_1',
      userId: 'u1',
      analytics: FakeAnalytics(),
    );
    answer(transport);

    final loading = controller.load();
    controller.dispose();

    // A screen closed mid-request is `notifyListeners` after `dispose` if this is not guarded.
    await expectLater(loading, completes);
  });

  test('says nothing after it is disposed, even when it was opening', () async {
    final transport = FakeApiTransport();
    final controller = ShiftController(
      client: ApiClient(transport: transport, language: () => 'id'),
      outletId: 'out_1',
      userId: 'u1',
      analytics: FakeAnalytics(),
    );
    answer(transport);
    await controller.load();
    transport.respond(ok(shiftJson()));
    answer(transport, shift: shiftJson());

    // Signing out replaces the screen while the request is out.
    final opening = controller.open(0);
    controller.dispose();

    await expectLater(opening, completes);
  });

  // The gate without a connection: the last answer it read, kept per company, outlet and cashier,
  // opens the till only when the server did not answer at all, the copy is at most twelve hours
  // old, and either the shift is the cashier's own and open or shifts are switched off.
  group('without a connection', () {
    /// A tablet that read [shift] and the settings [age] before [now], for cashier u1.
    Future<FakeTillCacheStore> keptFrom({
      String? shift,
      bool requireShift = true,
      Duration age = const Duration(hours: 1),
    }) async {
      final store = FakeTillCacheStore();
      final earlier = rig(store: store, clock: () => now.subtract(age));
      answer(earlier.transport, shift: shift, requireShift: requireShift);
      await earlier.controller.load();
      return store;
    }

    test(
      'every read that worked is kept for the cashier at this outlet',
      () async {
        final store = FakeTillCacheStore();
        final (:controller, :transport, analytics: _) = rig(store: store);
        answer(transport, shift: shiftJson());

        await controller.load();

        final kept = await store.readShiftContext('co_1', 'out_1', 'u1');
        expect(kept?.shift?.id, 's1');
        expect(kept?.preferences.requireShift, isTrue);
        expect(kept?.savedAt, now);
        expect(await store.readShiftContext('co_1', 'out_1', 'u2'), isNull);
        expect(controller.keptAt, isNull);
      },
    );

    test(
      'opens on the cashier own open shift, and says it is the kept one',
      () async {
        final store = await keptFrom(shift: shiftJson());
        final (:controller, :transport, analytics: _) = rig(store: store);
        offline(transport);

        await controller.load();

        expect(controller.state, isA<Ready<ShiftContext>>());
        expect(controller.activeShift?.id, 's1');
        expect(controller.keptAt, now.subtract(const Duration(hours: 1)));
        // Still the cashier's conscious decision to continue it (F6), as with a server answer.
        expect(controller.gate, ShiftGateState.alreadyOpen);
        controller.resume();
        expect(controller.gate, ShiftGateState.cart);
      },
    );

    test('opens with shifts switched off, with no shift kept', () async {
      final store = await keptFrom(requireShift: false);
      final (:controller, :transport, analytics: _) = rig(store: store);
      offline(transport);

      await controller.load();

      expect(controller.gate, ShiftGateState.cart);
      expect(controller.keptAt, isNotNull);
    });

    test('a copy of exactly twelve hours still opens', () async {
      final store = await keptFrom(
        shift: shiftJson(),
        age: const Duration(hours: 12),
      );
      final (:controller, :transport, analytics: _) = rig(store: store);
      offline(transport);

      await controller.load();

      expect(controller.state, isA<Ready<ShiftContext>>());
    });

    test(
      'a copy older than twelve hours does not: the connection is asked for',
      () async {
        final store = await keptFrom(
          shift: shiftJson(),
          age: const Duration(hours: 12, minutes: 1),
        );
        final (:controller, :transport, analytics: _) = rig(store: store);
        offline(transport);

        await controller.load();

        final state = controller.state;
        expect(state, isA<Failed<ShiftContext>>());
        expect(
          (state as Failed<ShiftContext>).error,
          isA<TransportException>(),
        );
        expect(controller.keptAt, isNull);
      },
    );

    test('another cashier copy does not open this cashier till', () async {
      final store = await keptFrom(shift: shiftJson());
      final (:controller, :transport, analytics: _) = rig(
        store: store,
        userId: 'u2',
      );
      offline(transport);

      await controller.load();

      expect(controller.state, isA<Failed<ShiftContext>>());
    });

    test('a kept shift held by another cashier does not open it', () async {
      final store = await keptFrom(shift: shiftJson(cashierId: 'someone_else'));
      final (:controller, :transport, analytics: _) = rig(store: store);
      offline(transport);

      await controller.load();

      expect(controller.state, isA<Failed<ShiftContext>>());
    });

    test('no shift kept while one is required does not open it', () async {
      final store = await keptFrom();
      final (:controller, :transport, analytics: _) = rig(store: store);
      offline(transport);

      await controller.load();

      expect(controller.state, isA<Failed<ShiftContext>>());
    });

    test(
      'a server that answered with an error is not hidden behind the copy',
      () async {
        final store = await keptFrom(shift: shiftJson());
        final (:controller, :transport, analytics: _) = rig(store: store);
        transport.respond(failure(402, 'Langganan berakhir'));
        transport.respond(failure(402, 'Langganan berakhir'));

        await controller.load();

        final state = controller.state;
        expect(state, isA<Failed<ShiftContext>>());
        expect((state as Failed<ShiftContext>).error, isA<ApiError>());
        expect(controller.keptAt, isNull);
      },
    );

    test('without a store, a dropped connection fails as before', () async {
      final (:controller, :transport, analytics: _) = rig();
      offline(transport);

      await controller.load();

      expect(controller.state, isA<Failed<ShiftContext>>());
    });

    group('when the connection comes back', () {
      test('reads again only while the gate stands on the copy', () async {
        final (:controller, :transport, analytics: _) = rig();
        answer(transport, requireShift: false);
        await controller.load();

        await controller.recheck();

        expect(transport.requests, hasLength(2));
      });

      test(
        'the shift still open: the till stays, and the copy is gone',
        () async {
          final store = await keptFrom(shift: shiftJson());
          final (:controller, :transport, analytics: _) = rig(store: store);
          offline(transport);
          await controller.load();
          controller.resume();

          answer(transport, shift: shiftJson());
          await controller.recheck();

          expect(controller.keptAt, isNull);
          expect(controller.gate, ShiftGateState.cart);
          expect(controller.shiftEndedElsewhere, isFalse);
        },
      );

      test('the shift closed elsewhere: the cashier is told, and the till '
          'gives way to the shift screen', () async {
        final store = await keptFrom(shift: shiftJson());
        final (:controller, :transport, analytics: _) = rig(store: store);
        offline(transport);
        await controller.load();
        controller.resume();

        answer(transport);
        await controller.recheck();

        expect(controller.keptAt, isNull);
        expect(controller.gate, ShiftGateState.shiftRequired);
        expect(controller.shiftEndedElsewhere, isTrue);
      });

      test('another shift opened meanwhile is not the one continued', () async {
        final store = await keptFrom(shift: shiftJson());
        final (:controller, :transport, analytics: _) = rig(store: store);
        offline(transport);
        await controller.load();
        controller.resume();

        answer(transport, shift: shiftJson(id: 's2'));
        await controller.recheck();

        expect(controller.gate, ShiftGateState.alreadyOpen);
        expect(controller.shiftEndedElsewhere, isTrue);
      });

      test('still no connection: the till keeps selling on the copy', () async {
        final store = await keptFrom(shift: shiftJson());
        final (:controller, :transport, analytics: _) = rig(store: store);
        offline(transport);
        await controller.load();
        controller.resume();

        offline(transport);
        await controller.recheck();

        expect(controller.gate, ShiftGateState.cart);
        expect(controller.keptAt, isNotNull);
        expect(controller.shiftEndedElsewhere, isFalse);
      });

      test(
        'the notice goes once the cashier opens or continues a shift',
        () async {
          final store = await keptFrom(shift: shiftJson());
          final (:controller, :transport, analytics: _) = rig(store: store);
          offline(transport);
          await controller.load();
          controller.resume();
          answer(transport, shift: shiftJson(id: 's2'));
          await controller.recheck();

          controller.resume();

          expect(controller.shiftEndedElsewhere, isFalse);
        },
      );
    });

    test(
      'opening a shift without a connection says so, and keeps nothing',
      () async {
        final store = FakeTillCacheStore();
        final (:controller, :transport, analytics: _) = rig(store: store);
        answer(transport);
        await controller.load();
        final writes = store.shiftWrites;
        transport.fail(TransportException('down'));

        await controller.open(0);

        expect(controller.openProblem?.message, isNull);
        expect(controller.openProblem, isNotNull);
        expect(store.shiftWrites, writes);
      },
    );
  });

  // The shift the till sells into turned out to be closed elsewhere: the basket is parked before
  // the till gives way, because leaving was not the cashier's choice.
  group('when the shift turns out to be gone', () {
    /// A controller selling into the cashier's own shift s1, read from the server.
    Future<
      ({
        ShiftController controller,
        FakeApiTransport transport,
        List<ShiftGateState> gatesWhenParked,
      })
    >
    selling({CartParkOutcome parked = CartParkOutcome.held}) async {
      final gates = <ShiftGateState>[];
      late final ShiftController controller;
      final r = rig(
        onShiftEnded: () async {
          gates.add(controller.gate);
          return parked;
        },
      );
      controller = r.controller;
      answer(r.transport, shift: shiftJson());
      await controller.load();
      controller.resume();
      return (
        controller: controller,
        transport: r.transport,
        gatesWhenParked: gates,
      );
    }

    test('a refused sale reads the shift again, even on the server own '
        'answer', () async {
      final (:controller, :transport, gatesWhenParked: _) = await selling();

      answer(transport, shift: shiftJson());
      await controller.confirmShift();

      expect(transport.requests, hasLength(4));
      expect(controller.gate, ShiftGateState.cart);
      expect(controller.shiftEndedElsewhere, isFalse);
    });

    test('the basket is parked while the till is still there, then the '
        'cashier goes to the shift screen and is told', () async {
      final (:controller, :transport, :gatesWhenParked) = await selling();

      answer(transport);
      await controller.confirmShift();

      expect(gatesWhenParked, [ShiftGateState.cart]);
      expect(controller.gate, ShiftGateState.shiftRequired);
      expect(controller.shiftEndedElsewhere, isTrue);
      expect(controller.cartParked, CartParkOutcome.held);
    });

    test('parks once, not at every read that follows', () async {
      final (:controller, :transport, :gatesWhenParked) = await selling();
      answer(transport);
      await controller.confirmShift();

      answer(transport);
      await controller.confirmShift();

      expect(gatesWhenParked, hasLength(1));
    });

    test('a shift closed from inside the app parks nothing', () async {
      final (:controller, :transport, :gatesWhenParked) = await selling();

      answer(transport);
      await controller.load();

      expect(gatesWhenParked, isEmpty);
      expect(controller.shiftEndedElsewhere, isFalse);
    });

    test(
      'with shifts switched off the till stays, and nothing is parked',
      () async {
        var parks = 0;
        final (:controller, :transport, analytics: _) = rig(
          onShiftEnded: () async {
            parks++;
            return CartParkOutcome.held;
          },
        );
        answer(transport, shift: shiftJson(), requireShift: false);
        await controller.load();

        answer(transport, requireShift: false);
        await controller.confirmShift();

        expect(controller.gate, ShiftGateState.cart);
        expect(parks, 0);
      },
    );

    test('opening a new shift forgets what was parked', () async {
      final (:controller, :transport, gatesWhenParked: _) = await selling();
      answer(transport);
      await controller.confirmShift();

      transport.respond(ok(shiftJson(id: 's2')));
      answer(transport, shift: shiftJson(id: 's2'));
      await controller.open(0);

      expect(controller.cartParked, isNull);
      expect(controller.shiftEndedElsewhere, isFalse);
    });
  });

  group('analytics', () {
    test(
      'logs tenant_shift_open with opening_cash once a shift is opened',
      () async {
        final (:controller, :transport, :analytics) = rig();
        answer(transport);
        await controller.load();
        transport.respond(ok(shiftJson()));
        answer(transport, shift: shiftJson());

        await controller.open(150000);

        expect(analytics.logged.map((e) => e.$1), ['tenant_shift_open']);
        expect(analytics.logged.single.$2, {'opening_cash': 150000});
      },
    );

    test('logs nothing when the server refuses to open one', () async {
      final (:controller, :transport, :analytics) = rig();
      answer(transport);
      await controller.load();
      transport.respond(failure(422, 'Shift sudah terbuka di outlet ini'));

      await controller.open(0);

      expect(analytics.logged, isEmpty);
    });

    test(
      'logs shift_open_blocked with already_open for the cashier\'s own drawer',
      () async {
        final (:controller, :transport, :analytics) = rig();
        answer(transport, shift: shiftJson());

        await controller.load();

        // Record equality is field-wise `==`, and `Map` is identity-only — so the parameters are
        // asserted separately (`analytics_test.dart` in `pn_types`).
        expect(analytics.logged.map((e) => e.$1), [
          'tenant_shift_open_blocked',
        ]);
        expect(analytics.logged.single.$2, {'reason': 'already_open'});
      },
    );

    test(
      'logs shift_open_blocked with held_by_other for another cashier\'s '
      'drawer, and once only even after a resume that changes nothing',
      () async {
        // Ownership is decided before the resumed check (`shift_gate.dart`), so another
        // cashier's shift is `heldByOther` the moment it is read — `resume()` cannot move it.
        final (:controller, :transport, :analytics) = rig();
        answer(transport, shift: shiftJson(cashierId: 'someone_else'));
        await controller.load();

        controller.resume();

        expect(analytics.logged.map((e) => e.$1), [
          'tenant_shift_open_blocked',
        ]);
        expect(analytics.logged.single.$2, {'reason': 'held_by_other'});
      },
    );

    test('does not repeat the event while the gate stays blocked', () async {
      final (:controller, :transport, :analytics) = rig();
      answer(transport, shift: shiftJson());
      await controller.load();

      // Reading again answers with the same gate: the cashier has not done anything new.
      answer(transport, shift: shiftJson());
      await controller.load();

      expect(
        analytics.logged.where((e) => e.$1 == 'tenant_shift_open_blocked'),
        hasLength(1),
      );
    });

    test('logs nothing while a shift is required and none is open', () async {
      final (:controller, :transport, :analytics) = rig();
      answer(transport);

      await controller.load();

      expect(analytics.logged, isEmpty);
    });
  });
}
