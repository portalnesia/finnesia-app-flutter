/*
 * Copyright (c) Portalnesia - All Rights Reserved
 * Unauthorized copying of this file, via any medium is strictly prohibited
 * Proprietary and confidential
 * Written by Putu Aditya <aditya@portalnesia.com>
 */

import 'dart:convert';

import 'package:flutter_test/flutter_test.dart';
import 'package:pn_types/src/api/api_error.dart';
import 'package:pn_types/src/api/client.dart';
import 'package:pn_types/src/api/transport.dart';
import 'package:pn_types/src/api/transport_fake.dart';
import 'package:pn_types/src/session.dart';
import 'package:pos/session/profile.dart';

// The one reader of the cashier's profile, for the login, the Menu and the till's refresh.

const _json = {'content-type': 'application/json'};

TransportResponse ok(Object? data) => TransportResponse(
  status: 200,
  headers: _json,
  body: jsonEncode({'data': data}),
);

void main() {
  group('readSessionUser', () {
    test('reads the id, the name, the email and the photo', () {
      expect(
        readSessionUser({
          'id': 'user_1',
          'name': 'Budi',
          'email': 'budi@perusahaan.com',
          'picture': 'https://content.portalnesia.com/u/budi.jpg',
        }),
        const SessionUser(
          id: 'user_1',
          name: 'Budi',
          email: 'budi@perusahaan.com',
          picture: 'https://content.portalnesia.com/u/budi.jpg',
        ),
      );
    });

    // `omitempty` on the server: an account without a photo sends no key, and one with an empty
    // photo must not reach an `Image.network` either.
    test('reads a missing, blank or non-string photo as none', () {
      for (final picture in [null, '', '   ', 42]) {
        final user = readSessionUser({'id': 'user_1', 'picture': ?picture});
        expect(user?.picture, isNull, reason: '$picture');
      }
    });

    test('trims the text and drops what is blank', () {
      final user = readSessionUser({
        'id': 'user_1',
        'name': '  ',
        'email': ' b@p.com ',
      });

      expect(user?.name, isNull);
      expect(user?.email, 'b@p.com');
    });

    test('is nothing for a payload that is not a user', () {
      expect(readSessionUser(null), isNull);
      expect(readSessionUser('user_1'), isNull);
      expect(readSessionUser({'name': 'Budi'}), isNull);
      expect(readSessionUser({'id': 7}), isNull);
    });
  });

  group('fetchProfile', () {
    test('reads the cashier from /api/auth/me', () async {
      final transport = FakeApiTransport()
        ..respond(
          ok({
            'user': {
              'id': 'user_1',
              'name': 'Budi',
              'picture': 'https://content.portalnesia.com/u/budi.jpg',
            },
          }),
        );

      final user = await fetchProfile(
        ApiClient(transport: transport, language: () => 'id'),
      );

      expect(transport.requests.single.path.split('?').first, '/api/auth/me');
      expect(user?.name, 'Budi');
      expect(user?.picture, 'https://content.portalnesia.com/u/budi.jpg');
    });

    // The poll that signs a tablet in answers a user with an empty id; so may an older server.
    test('is nothing when the answer names nobody', () async {
      final transport = FakeApiTransport()
        ..respond(
          ok({
            'user': {'id': '', 'name': 'Budi'},
          }),
        );

      expect(
        await fetchProfile(
          ApiClient(transport: transport, language: () => 'id'),
        ),
        isNull,
      );
    });

    test('lets a failed read through, for the caller to report', () async {
      final transport = FakeApiTransport()
        ..respond(
          TransportResponse(
            status: 503,
            headers: _json,
            body: jsonEncode({
              'error': {'message': 'down'},
            }),
          ),
        );

      await expectLater(
        fetchProfile(ApiClient(transport: transport, language: () => 'id')),
        throwsA(isA<ApiError>()),
      );
    });
  });
}
