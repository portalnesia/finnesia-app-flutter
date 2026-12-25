/*
 * Copyright (c) Portalnesia - All Rights Reserved
 * Unauthorized copying of this file, via any medium is strictly prohibited
 * Proprietary and confidential
 * Written by Putu Aditya <aditya@portalnesia.com>
 */

import 'package:pn_pos/src/format.dart';
import 'package:pn_pos/src/pos_bundle_serial.dart';
import 'package:pn_pos/src/pos_cart.dart';
import 'package:pn_pos/src/pos_receipt.dart';
import 'package:pn_pos/src/pos_serial.dart';
import 'package:pn_types/src/pos.dart';
import 'package:pn_types/src/pos_serial.dart';
import 'package:test/test.dart';

import 'serial_fixture.dart';

// Ported from `finnesia-monorepo/packages/shared/src/pos/pos-serial.test.ts`. The cases come from
// the shared fixture the web runner reads too, so the two tills cannot drift apart; cases specific
// to this module sit below the fixture groups.

final fixture = readSerialFixture();

const labels =
    SerialReceiptLabels(serial: 'SN', batch: 'No. Produksi', expiry: 'ED');

const bundleLabels = ReceiptSerialLabels(
  serial: 'SN',
  batch: 'No. Produksi',
  expiry: 'ED',
  component: 'Komponen',
);

CartLine line(Map<String, Object?> l) => serialFixtureLine(fixture, l);

List<CartLine> lines(Object? raw) =>
    [for (final l in raw! as List) line(l as Map<String, Object?>)];

List<TakenSerial> taken(Object? raw) => [
      for (final t in (raw as List?) ?? const [])
        TakenSerial(
          productId: serialFixtureProduct(
            fixture,
            (t as Map)['product']! as String,
          ).id,
          number: t['number']! as String,
          quantity: t['quantity'] as num? ?? 1,
        ),
    ];

void expectLines(List<CartLine> actual, Object? expected) {
  final rows = [for (final e in expected! as List) e as Map<String, Object?>];
  expect(actual.length, rows.length);
  for (var i = 0; i < rows.length; i++) {
    final e = rows[i];
    if (e['id'] == '*') {
      expect(actual[i].id, isNot(''));
    } else {
      expect(actual[i].id, e['id']);
    }
    expect(actual[i].qty, e['qty']);
    expect(actual[i].serials ?? const <CartSerial>[], serialsOf(e['serials']));
  }
}

void expectAdd(AddSerialResult result, Map<String, Object?> expected) {
  if (expected['ok'] == true) {
    switch (result) {
      case AddSerialOk(:final lines):
        expectLines(lines, expected['lines']);
      case AddSerialFailed(:final code):
        fail('expected ok, got ${code.wire}');
    }
    return;
  }
  switch (result) {
    case AddSerialOk():
      fail('expected ${expected['code']}, got ok');
    case AddSerialFailed(:final code, :final number, :final where):
      expect(code.wire, expected['code']);
      expect(number, expected['number']);
      if (expected['where'] != null) expect(where?.name, expected['where']);
  }
}

/// One group per fixture section, with the "has cases" guard the web runner has.
void section(String name, void Function(Map<String, Object?> c) run) {
  group('fixture: $name', () {
    final cases = serialCases(fixture, name);
    test('has cases', () => expect(cases, isNotEmpty));
    for (final c in cases) {
      test(c['name']! as String, () => run(c));
    }
  });
}

void main() {
  // The receipt rows write a lot's units as the receipt writes its quantities.
  setUpAll(initializePosNumberFormat);

  section('add', (c) {
    final input = lines(c['lines']);
    final before = [...input];
    expectAdd(
      addSerialToLine(
        input,
        c['line_id']! as String,
        CartSerial.fromJson(c['serial']! as Map<String, Object?>),
        taken: taken(c['taken']),
      ),
      c['expect']! as Map<String, Object?>,
    );
    expect(input, before);
  });

  section('add_to_cart', (c) {
    expectAdd(
      addSerialToCart(
        lines(c['lines']),
        serialFixtureProduct(fixture, c['product']! as String),
        CartSerial.fromJson(c['serial']! as Map<String, Object?>),
      ),
      c['expect']! as Map<String, Object?>,
    );
  });

  section('remove', (c) {
    expectLines(
      removeSerialFromLine(
        lines(c['lines']),
        c['line_id']! as String,
        c['number']! as String,
      ),
      c['expect'],
    );
  });

  section('autofill', (c) {
    final expected = c['expect']! as Map<String, Object?>;
    final lots = serialsOf(c['lots']);
    final today = c['today']! as String;
    expect(
      [for (final l in sortLotsForAutofill(lots, today)) l.number],
      expected['order'],
    );
    final result = autofillBatchLine(
      lines(c['lines']),
      c['line_id']! as String,
      lots,
      today,
      taken: taken(c['taken_quantities']),
    );
    expect(result.short, expected['short']);
    expect(
      result.lines.firstWhere((l) => l.id == c['line_id']).serials,
      serialsOf(expected['serials']),
    );
  });

  section('fold', (c) {
    final expected = c['expect']! as Map<String, Object?>;
    final p = serialFixtureProduct(fixture, c['product']! as String);
    final a = serialsOf(c['a']);
    final b = serialsOf(c['b']);
    expect(
      serialFoldConflicts(
        CartLine(id: 'a', product: p, qty: 1, serials: a),
        CartLine(id: 'b', product: p, qty: 1, serials: b),
      ),
      expected['conflicts'],
    );
    if (expected['serials'] != null) {
      expect(foldSerials(a, b), serialsOf(expected['serials']));
    }
  });

  section('merge', (c) {
    expect(
      basketSerialConflicts(lines(c['target']), lines(c['incoming'])),
      c['expect'],
    );
  });

  section('split', (c) {
    final expected = c['expect']! as Map<String, Object?>;
    final quantities = c['picked_quantities'] as Map?;
    final result = splitLineSerials(
      line(c['line']! as Map<String, Object?>),
      c['move']! as num,
      SerialPick(
        numbers: (c['picked'] as List?)?.cast<String>(),
        quantities: quantities?.map((k, v) => MapEntry(k as String, v as num)),
      ),
    );
    switch (result) {
      case SplitSerialOk(:final picked, :final remaining):
        expect(expected['ok'], true);
        expect(picked, serialsOf(expected['picked']));
        expect(remaining, serialsOf(expected['remaining']));
      case SplitSerialFailed(:final code):
        expect(expected['ok'], false);
        expect(code.wire, expected['code']);
    }
  });

  section('gate', (c) {
    final gate = serialPayGate(
      lines(c['lines']),
      required: c['required']! as bool,
    );
    expect(gateJson(gate), c['expect']);
  });

  section('payload', (c) {
    final got = serialCheckoutPayload(line(c['line']! as Map<String, Object?>));
    expect(got?.map((s) => s.toJson()).toList(), c['expect']);
  });

  section('receipt', (c) {
    final columns = c['columns']! as int;
    final rows = serialReceiptRows(
      [
        for (final s in c['serials']! as List)
          POSSerialAssignment.fromJson(s as Map<String, Object?>),
      ],
      labels,
      columns,
    );
    expect(rows, c['expect']);
    for (final row in rows) {
      expect(row.length, lessThanOrEqualTo(columns));
    }
  });

  // A numbered bundle as the checks see it: one line per numbered component, then the pay gate
  // over them.
  section('bundle_cart', (c) {
    final expected = c['expect']! as Map<String, Object?>;
    final view = serialView(lines(c['lines']));
    final rows = [for (final v in expected['view']! as List) v as Map];
    expect(view.length, rows.length);
    for (var i = 0; i < rows.length; i++) {
      expect(view[i].id, rows[i]['id']);
      expect(view[i].product.name, rows[i]['name']);
      expect(view[i].product.serialTracking?.wire, rows[i]['tracking']);
      expect(view[i].qty, rows[i]['qty']);
      expect(view[i].serials ?? const [], serialsOf(rows[i]['serials']));
    }
    expect(
      gateJson(serialPayGate(view, required: c['required']! as bool)),
      expected['gate'],
    );
  });

  section('bundle_payload', (c) {
    final got = bundleCheckoutPayload(line(c['line']! as Map<String, Object?>));
    expect(got?.map((s) => s.toJson()).toList(), c['expect']);
  });

  // Each case goes the way a posted sale does, as the web runner (`pos-receipt.test.ts`): the
  // line as the server returns it (`invoiceItemOf` → `posReceiptLines`), then its number rows.
  section('bundle_receipt', (c) {
    final columns = c['columns']! as int;
    final [receipt] = posReceiptLines(
      invoiceItems: invoiceItemsOf([
        SalesInvoiceItem(
          id: 'itm_1',
          quantity: 1,
          price: 10000,
          lineSubtotal: 10000,
          lineTotal: 10000,
          product: SalesInvoiceItemProduct(
            id: c['line_product_id']! as String,
            name: '',
          ),
          serialNumbers: [
            for (final s in c['serials']! as List)
              POSSerialAssignment.fromJson(s as Map<String, Object?>),
          ],
        ),
      ]),
      fallbackName: '',
    );
    final rows =
        receiptSerialRows(receipt.serials ?? const [], bundleLabels, columns);
    expect(rows, c['expect']);
  });

  group('pos-serial', () {
    test(
        'formats an expiry date as the receipt prints it, and leaves anything else alone',
        () {
      expect(formatSerialExpiry('2027-12-31'), '31-12-2027');
      expect(formatSerialExpiry('2027-12-31T00:00:00Z'), '31-12-2027');
      expect(formatSerialExpiry(''), '');
    });

    test(
        'collects the numbers held in other baskets, one entry per number with its quantity',
        () {
      final held = [
        CartLine(
          id: 'h1',
          product: serialFixtureProduct(fixture, 'phone'),
          qty: 1,
          serials: const [CartSerial(number: 'A1', quantity: 1)],
        ),
        CartLine(
          id: 'h2',
          product: serialFixtureProduct(fixture, 'drug'),
          qty: 3,
          serials: const [CartSerial(number: 'LOT-1', quantity: 3)],
        ),
        CartLine(
          id: 'h3',
          product: serialFixtureProduct(fixture, 'cable'),
          qty: 1,
        ),
      ];
      expect(takenSerials(held), const [
        TakenSerial(productId: 'p-phone', number: 'A1', quantity: 1),
        TakenSerial(productId: 'p-drug', number: 'LOT-1', quantity: 3),
      ]);
    });

    test(
        'treats a line stored before numbers existed (no serials field) as having none',
        () {
      final old = CartLine(
        id: 'l1',
        product: serialFixtureProduct(fixture, 'phone'),
        qty: 1,
      );
      expect(serialPayGate([old], required: true).missing, const [
        SerialGateLine(
          lineId: 'l1',
          productName: 'Samsung A15',
          filled: 0,
          quantity: 1,
        ),
      ]);
      expect(serialCheckoutPayload(old), isEmpty);
    });

    test('a line id that is not in the cart changes nothing', () {
      final input = [
        line({'id': 'l1', 'product': 'phone', 'qty': 1, 'serials': []}),
      ];
      final result = addSerialToLine(
        input,
        'nope',
        const CartSerial(number: 'A1', quantity: 1),
      );
      expect(
        result,
        const AddSerialFailed(
          code: SerialErrorCode.lineNotFound,
          number: 'A1',
        ),
      );
    });
  });
}

/// The gate in the fixture's JSON shape.
Map<String, Object?> gateJson(SerialPayGateResult gate) => {
      'ok': gate.ok,
      'missing': [for (final m in gate.missing) m.toJson()],
      'exceeds': [for (final m in gate.exceeds) m.toJson()],
    };
