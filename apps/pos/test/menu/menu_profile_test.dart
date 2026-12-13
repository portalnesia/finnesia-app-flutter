/*
 * Copyright (c) Portalnesia - All Rights Reserved
 * Unauthorized copying of this file, via any medium is strictly prohibited
 * Proprietary and confidential
 * Written by Putu Aditya <aditya@portalnesia.com>
 */

import 'dart:convert';

import 'package:flutter_test/flutter_test.dart';
import 'package:pn_types/src/api/client.dart';
import 'package:pn_types/src/api/transport.dart';
import 'package:pn_types/src/api/transport_fake.dart';
import 'package:pn_types/src/native/store_fake.dart';
import 'package:pn_types/src/native/store_port.dart';
import 'package:pn_types/src/session.dart';
import 'package:pos/menu/menu_controller.dart';
import 'package:pos/session/session_holder.dart';

import '../support/boot_rig.dart';

// Reported from a tablet: the Menu's account card said "Tidak diketahui" for a cashier who was
// signed in.
//
// The card falls back to that word when the session carries neither a name nor an email. It is
// reached by a real login: `/api/auth/mobile/poll` is registered **without** `RequireAuth`
// (`auth_routes.go`), so the request has no `ctx.User`, and `GetProfile` answers
// `&model.User{ID: userID}` — an id, an empty name and an empty email. The app stores that
// profile, and nothing later fills it in.
//
// So the fallback is not wrong; it is the only thing it can say. What the screen does about it
// is the subject here.

const _json = {'content-type': 'application/json'};

TransportResponse ok(Object? data) => TransportResponse(
  status: 200,
  headers: _json,
  body: jsonEncode({'data': data}),
);

/// A backend whose profile endpoint answers, and whose outlet read is not needed. [session] is
/// where the Menu keeps what it fetched; a fresh one with nobody signed in by default.
({MenuScreenController menu, FakeApiTransport transport}) rigWithMe({
  required bool hasMe,
  SessionHolder? session,
}) {
  final transport = FakeApiTransport();
  if (hasMe) {
    transport.respond(
      ok({
        'user': {
          'id': 'user_1',
          'name': 'Budi',
          'email': 'budi@perusahaan.com',
        },
        'companies': <Object?>[],
      }),
    );
  }
  final menu = MenuScreenController(
    client: ApiClient(transport: transport, language: () => 'id'),
    session: session ?? SessionHolder(FakeStorePort()),
    // No outlet: this test is about the profile, and an empty outlet asks for nothing.
    outletId: '',
  );
  addTearDown(menu.dispose);
  return (menu: menu, transport: transport);
}

/// A session whose profile is the empty one the poll hands out.
const anonymousProfile = SessionUser(id: 'user_1');

void main() {
  group('a cashier whose profile has no name', () {
    test('is fetched from the server rather than left as "unknown"', () async {
      final (:menu, :transport) = rigWithMe(hasMe: true);

      await menu.loadProfile(anonymousProfile);

      // The id is known and the endpoint takes no parameters: the profile is one request, and it
      // is what turns "Tidak diketahui" back into a name.
      expect(
        transport.requests.map((r) => r.path.split('?').first),
        contains('/api/auth/me'),
      );
      expect(menu.profile?.name, 'Budi');
    });

    // The Menu used to keep what it fetched to itself, and the header behind it still said "U".
    test('is kept in the session, so every screen shows it', () async {
      final store = FakeStorePort();
      final session = SessionHolder(store);
      await session.save(paired.copyWith(user: anonymousProfile));
      final (:menu, transport: _) = rigWithMe(hasMe: true, session: session);

      await menu.loadProfile(anonymousProfile);

      expect(session.current?.user?.name, 'Budi');
      expect(session.current?.user?.email, 'budi@perusahaan.com');
      expect(store.values[sessionKey], contains('Budi'));
    });

    test('does not throw when the fetched profile cannot be stored', () async {
      final store = FakeStorePort();
      final session = SessionHolder(store);
      await session.save(paired.copyWith(user: anonymousProfile));
      final (:menu, transport: _) = rigWithMe(hasMe: true, session: session);
      store.failNext(StoreException('the value could not be stored'));

      await menu.loadProfile(anonymousProfile);

      // The card still names the cashier: the store failing costs the copy, not the screen.
      expect(menu.profile?.name, 'Budi');
    });

    test('is not fetched again when the session already has a name', () async {
      final (:menu, :transport) = rigWithMe(hasMe: false);

      await menu.loadProfile(const SessionUser(id: 'user_1', name: 'Budi'));

      // The session is the fast path: no request, and it is the app's own record of the login.
      expect(transport.requests, isEmpty);
      expect(menu.profile?.name, 'Budi');
    });

    test(
      'is not fetched again when the session already has an email',
      () async {
        final (:menu, :transport) = rigWithMe(hasMe: false);

        await menu.loadProfile(
          const SessionUser(id: 'user_1', email: 'budi@perusahaan.com'),
        );

        // Either one answers "which account is this?", which is the only question the card asks.
        expect(transport.requests, isEmpty);
      },
    );

    test('still shows what it has when the server cannot answer', () async {
      final transport = FakeApiTransport();
      transport.fail(TransportException('offline'));
      final menu = MenuScreenController(
        client: ApiClient(transport: transport, language: () => 'id'),
        session: SessionHolder(FakeStorePort()),
        outletId: '',
      );
      addTearDown(menu.dispose);

      await menu.loadProfile(anonymousProfile);

      // A profile that could not be read must not take the screen down: the cashier can still see
      // their shift and can still sign out (`menu_controller.dart`).
      expect(menu.profile?.id, 'user_1');
    });

    test('with no profile at all, asks for nothing', () async {
      final (:menu, :transport) = rigWithMe(hasMe: true);

      await menu.loadProfile(null);

      // A session with nobody signed in has no profile to complete, and `/auth/me` would be a
      // request the server answers 401.
      expect(transport.requests, isEmpty);
    });
  });
}
