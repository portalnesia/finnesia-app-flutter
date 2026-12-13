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
import 'package:pn_types/src/tenant.dart';
import 'package:pos/screens/till/promotion_permissions.dart';
import 'package:pos/state/granted_permissions.dart';

// The rule itself (`sales.sales_channel.override`, owners pass) is `pn_pos`'s and tested there;
// this is that both kinds of [PromotionPermissions] answer the channel question the way they
// answer the other two (`plan/saluran-penjualan` SPEC §A.9).

UserCompany member(String role) => UserCompany(
  id: 'uc_1',
  userId: 'u_1',
  companyId: 'comp_1',
  role: role,
  isActive: true,
);

Future<GrantedPermissions> granted(String role, List<String> codes) async {
  final transport = FakeApiTransport()
    ..respond(
      TransportResponse(
        status: 200,
        headers: const {'content-type': 'application/json'},
        body: jsonEncode({'data': codes}),
      ),
    );
  final permissions = GrantedPermissions(
    client: ApiClient(transport: transport, language: () => 'id'),
    membership: member(role),
  );
  addTearDown(permissions.dispose);
  await permissions.load();
  return permissions;
}

void main() {
  group('changing the sales channel', () {
    test('fixed: only when given, and none gives nothing', () {
      expect(
        const PromotionPermissions.fixed(canOverrideSalesChannel: true)
            .canOverrideSalesChannel,
        isTrue,
      );
      expect(
        const PromotionPermissions.fixed(
          canOverridePromotion: true,
          canOverrideInitialDiscount: true,
        ).canOverrideSalesChannel,
        isFalse,
      );
      expect(PromotionPermissions.none.canOverrideSalesChannel, isFalse);
    });

    test('live: read from the cashier\'s permissions, apart from the other '
        'two', () async {
      final channel = PromotionPermissions.live(
        await granted('cashier', ['sales.sales_channel.override']),
      );
      expect(channel.canOverrideSalesChannel, isTrue);
      expect(channel.canOverridePromotion, isFalse);
      expect(channel.canOverrideInitialDiscount, isFalse);

      final others = PromotionPermissions.live(
        await granted('cashier', [
          'promotion.override',
          'sales.initial_discount.override',
        ]),
      );
      expect(others.canOverrideSalesChannel, isFalse);
    });

    test('live: the owner may, without asking', () async {
      final owner = PromotionPermissions.live(await granted('owner', []));
      expect(owner.canOverrideSalesChannel, isTrue);
    });
  });
}
