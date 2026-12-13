/*
 * Copyright (c) Portalnesia - All Rights Reserved
 * Unauthorized copying of this file, via any medium is strictly prohibited
 * Proprietary and confidential
 * Written by Putu Aditya <aditya@portalnesia.com>
 */

import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:pn_types/src/session.dart';
import 'package:pos/app/app_scope.dart';
import 'package:pos/bootstrap.dart';
import 'package:pos/branding/user_avatar.dart';

import '../support/boot_rig.dart';
import '../support/app_harness.dart';

// The header avatar: the cashier signed in, as a 40x40 circle, the way the web's user menu shows
// them (`user-menu.tsx`): their photo, or the first letter of their name when there is no photo
// or it does not load. The company's logo is not used here any more.

PosSession signedInAs(SessionUser user) => paired.copyWith(user: user);

/// The avatar inside a real app scope, so it reads the session the way it does at runtime.
Future<AppServices> pumpAvatar(WidgetTester tester, PosSession session) async {
  final services = await Rig(storedSession(session)).ready();
  await tester.pumpWidget(
    harness(
      AppScope(
        services: services,
        child: const Center(child: UserAvatar()),
      ),
    ),
  );
  await tester.pump();
  return services;
}

void main() {
  group('UserAvatar', () {
    testWidgets('is 40 by 40', (tester) async {
      await pumpAvatar(
        tester,
        signedInAs(const SessionUser(id: 'u1', name: 'Budi')),
      );

      expect(tester.getSize(find.byType(UserAvatar)), const Size(40, 40));
    });

    testWidgets('shows the first letter of the name, as the web does', (
      tester,
    ) async {
      await pumpAvatar(
        tester,
        signedInAs(const SessionUser(id: 'u1', name: 'putu Aditya')),
      );

      expect(find.text('P'), findsOneWidget);
    });

    testWidgets('shows U for a cashier without a name, as the web does', (
      tester,
    ) async {
      await pumpAvatar(
        tester,
        signedInAs(const SessionUser(id: 'u1', email: 'budi@toko.id')),
      );

      expect(find.text('U'), findsOneWidget);
    });

    // The profile is kept in the session in the background, after the header was drawn.
    testWidgets('is drawn again when the session gets the profile', (
      tester,
    ) async {
      final services = await pumpAvatar(
        tester,
        signedInAs(const SessionUser(id: 'user_1')),
      );
      expect(find.text('U'), findsOneWidget);

      await services.session.updateUser(
        const SessionUser(id: 'user_1', name: 'Putu Aditya'),
      );
      await tester.pump();

      expect(find.text('P'), findsOneWidget);
      expect(find.bySemanticsLabel('Putu Aditya'), findsOneWidget);
    });

    testWidgets('draws nothing when nobody is signed in', (tester) async {
      await pumpAvatar(tester, paired);

      expect(find.byType(Text), findsNothing);
      expect(find.byType(Image), findsNothing);
    });

    testWidgets('shows the photo of the account', (tester) async {
      await pumpAvatar(
        tester,
        signedInAs(
          const SessionUser(
            id: 'u1',
            name: 'Budi',
            picture: 'https://content.portalnesia.com/u/budi.jpg',
          ),
        ),
      );

      expect(
        tester.widget<Image>(find.byType(Image)).image,
        isA<NetworkImage>().having(
          (image) => image.url,
          'url',
          'https://content.portalnesia.com/u/budi.jpg',
        ),
      );
      expect(find.byType(ClipOval), findsOneWidget);
    });

    // The photo of a product came as a path once and broke; a photo is loaded the same way, from
    // the paired server.
    testWidgets('loads a photo sent as a path from the paired server', (
      tester,
    ) async {
      await pumpAvatar(
        tester,
        signedInAs(
          const SessionUser(
            id: 'u1',
            name: 'Budi',
            picture: '/static/u/budi.jpg?signature=s',
          ),
        ),
      );

      expect(
        tester.widget<Image>(find.byType(Image)).image,
        isA<NetworkImage>().having(
          (image) => image.url,
          'url',
          'https://erp.perusahaan.com/static/u/budi.jpg?signature=s',
        ),
      );
    });

    testWidgets('a photo that cannot be loaded from anywhere is the letter', (
      tester,
    ) async {
      await pumpAvatar(
        tester,
        signedInAs(
          const SessionUser(
            id: 'u1',
            name: 'Budi',
            picture: '//evil.example/x.png',
          ),
        ),
      );

      expect(find.byType(Image), findsNothing);
      expect(find.text('B'), findsOneWidget);
    });

    testWidgets('a photo that fails to load falls back to the letter', (
      tester,
    ) async {
      await pumpAvatar(
        tester,
        signedInAs(
          const SessionUser(
            id: 'u1',
            name: 'Budi',
            picture: 'https://content.portalnesia.com/u/budi.jpg',
          ),
        ),
      );
      await tester.runAsync(() async {});
      await tester.pump();

      expect(find.text('B'), findsOneWidget);
    });

    testWidgets('says who it is to a screen reader', (tester) async {
      await pumpAvatar(
        tester,
        signedInAs(const SessionUser(id: 'u1', name: 'Budi')),
      );

      expect(find.bySemanticsLabel('Budi'), findsOneWidget);
    });
  });
}
