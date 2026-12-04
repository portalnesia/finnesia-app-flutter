/*
 * Copyright (c) Portalnesia - All Rights Reserved
 * Unauthorized copying of this file, via any medium is strictly prohibited
 * Proprietary and confidential
 * Written by Putu Aditya <aditya@portalnesia.com>
 */

import 'package:pn_pos/src/permissions.dart';
import 'package:pn_pos/src/pos_reprint.dart';
import 'package:pn_types/src/tenant.dart';
import 'package:test/test.dart';

// Mirrors `reprintAllowed` in `apps/web/src/components/pos/pos-print-controls.tsx`
// (finnesia-monorepo): a receipt printed again from a recorded sale needs pos.sale.reprint; the
// first print after checkout needs nothing.

Permissions granted(List<String> codes) =>
    Permissions.of(membership: null, granted: codes);

void main() {
  group('who may print a receipt again', () {
    test('a cashier holding pos.sale.reprint', () {
      expect(
          canReprintReceipt(
              granted(['pos.cashier.access', 'pos.sale.reprint'])),
          isTrue);
    });

    test('not a cashier holding only the till', () {
      expect(canReprintReceipt(granted(['pos.cashier.access'])), isFalse);
    });

    test('not anyone before the permission list has loaded', () {
      expect(canReprintReceipt(granted([])), isFalse);
    });

    test('anyone granted the wildcard', () {
      expect(canReprintReceipt(granted(['*'])), isTrue);
    });

    test('the owner, without a list', () {
      const owner = UserCompany(
        id: 'm1',
        userId: 'u1',
        companyId: 'co1',
        isActive: true,
        role: 'owner',
        roleId: 'role_sys_owner',
      );
      expect(canReprintReceipt(Permissions.of(membership: owner)), isTrue);
    });
  });
}
