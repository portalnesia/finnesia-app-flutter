/*
 * Copyright (c) Portalnesia - All Rights Reserved
 * Unauthorized copying of this file, via any medium is strictly prohibited
 * Proprietary and confidential
 * Written by Putu Aditya <aditya@portalnesia.com>
 */

import 'package:flutter_test/flutter_test.dart';
import 'package:pn_types/src/api/api_error.dart';
import 'package:pn_types/src/api/client.dart';
import 'package:pn_types/src/api/transport.dart';
import 'package:pn_types/src/api/transport_fake.dart';
import 'package:pn_types/src/tenant.dart';
import 'package:pos/shift/outlet_shift_mode.dart';

TransportResponse _jsonResponse(int status, String body) => TransportResponse(
  status: status,
  headers: const {'content-type': 'application/json'},
  body: body,
);

void main() {
  late FakeApiTransport transport;
  late ApiClient client;

  setUp(() {
    transport = FakeApiTransport();
    client = ApiClient(transport: transport, language: () => 'id');
  });

  test('reads the drawer mode from the paired outlet', () async {
    transport.respond(
      _jsonResponse(
        200,
        '{"data":{"id":"o1","name":"Toko","shift_mode":"PER_CASHIER"}}',
      ),
    );

    expect(await readOutletShiftMode(client, 'o1'), OutletShiftMode.perCashier);
    expect(transport.requests.single.path, '/api/v1/outlets/o1');
  });

  test('returns null when an older server omits the mode', () async {
    transport.respond(_jsonResponse(200, '{"data":{"id":"o1","name":"Toko"}}'));

    expect(await readOutletShiftMode(client, 'o1'), isNull);
  });

  // Not the same as "no mode": closing a shift clears held baskets by this answer, and what
  // is not known must not be read as "everybody's".
  test('a refused or lost read is a failure, not a missing mode', () async {
    transport
      ..respond(_jsonResponse(404, '{"message":"Outlet not found"}'))
      ..fail(TransportException('Offline'));

    await expectLater(
      readOutletShiftMode(client, 'o1'),
      throwsA(isA<ApiError>()),
    );
    await expectLater(
      readOutletShiftMode(client, 'o1'),
      throwsA(isA<TransportException>()),
    );
  });

  test('skips the request when the outlet ID is empty', () async {
    expect(await readOutletShiftMode(client, ''), isNull);
    expect(transport.requests, isEmpty);
  });

  test('propagates unexpected failures', () async {
    await expectLater(readOutletShiftMode(client, 'o1'), throwsStateError);
  });
}
