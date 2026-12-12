/*
 * Copyright (c) Portalnesia - All Rights Reserved
 * Unauthorized copying of this file, via any medium is strictly prohibited
 * Proprietary and confidential
 * Written by Putu Aditya <aditya@portalnesia.com>
 */

import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:pn_pos/src/pos_pricing_cache.dart';
import 'package:pn_types/src/api/client.dart';
import 'package:pn_types/src/api/transport_fake.dart';
import 'package:pn_types/src/native/analytics_fake.dart';
import 'package:pn_types/src/pos_promotion.dart';
import 'package:pn_types/src/product.dart';
import 'package:pos/screens/till/cart_pane.dart';
import 'package:pos/screens/till/hold_dialogs.dart';
import 'package:pos/screens/till/line_note_dialog.dart';
import 'package:pos/screens/till/promotion_permissions.dart';
import 'package:pos/till/cart_controller.dart';
import 'package:pos/till/transaction_detail_controller.dart';

import '../../support/app_harness.dart';

// Improvement 2026-12-12: a dialog with a field or a list is as wide as the customer picker (560)
// whatever it holds, so a short field does not leave it 280 wide on a Windows till; a phone still
// narrows it to the screen.

const _tablet = Size(1000, 1400);
const _phone = Size(360, 740);

// The dialog's own surface, not the full-screen route around it.
double dialogWidth(WidgetTester tester) => tester
    .getSize(
      find
          .descendant(of: find.byType(Dialog), matching: find.byType(Material))
          .first,
    )
    .width;

void expectWidth(WidgetTester tester, Size size) {
  if (size == _tablet) {
    expect(dialogWidth(tester), greaterThanOrEqualTo(560));
  } else {
    // The phone keeps the dialog's inset on each side: smaller than the screen, never wider.
    expect(dialogWidth(tester), lessThan(size.width));
    expect(dialogWidth(tester), greaterThanOrEqualTo(280));
  }
}

Product product(String id, {num price = 10000, String? discount}) => Product(
  id: id,
  name: 'Produk $id',
  unitId: 'unit_1',
  sellPrice: price,
  defaultDiscountFormula: discount,
);

Future<CartController> pumpCart(
  WidgetTester tester,
  Size size, {
  List<POSPromotionRule> rules = const [],
  bool adjustments = false,
  String? discount,
}) async {
  final cart = CartController(analytics: FakeAnalytics());
  final detail = TransactionDetailController(
    client: ApiClient(transport: FakeApiTransport(), language: () => 'id'),
    outletId: 'out_1',
  );
  addTearDown(() {
    cart.dispose();
    detail.dispose();
  });
  cart.setPricing(
    PricingSnapshot(
      promotions: POSPromotionSyncResponse(enabled: true, promotions: rules),
      priceAdjustments: adjustments
          ? const POSPriceAdjustmentSyncResponse(
              enabled: true,
              generalCategoryId: 'umum',
            )
          : null,
    ),
  );
  cart.add(product('a', price: 20000, discount: discount));
  await tester.useSize(size);
  await tester.pumpWidget(
    harness(
      Scaffold(
        body: CartPane(
          cart: cart,
          detail: detail,
          onPay: () {},
          permissions: PromotionPermissions.fixed(
            canOverrideInitialDiscount: true,
          ),
        ),
      ),
    ),
  );
  await tester.pumpAndSettle();
  return cart;
}

Future<void> pumpOpener(
  WidgetTester tester,
  Size size,
  void Function(BuildContext context) open,
) async {
  await tester.useSize(size);
  await tester.pumpWidget(
    harness(
      Scaffold(
        body: Builder(
          builder: (context) => TextButton(
            key: const Key('open'),
            onPressed: () => open(context),
            child: const Text('open'),
          ),
        ),
      ),
    ),
  );
  await tester.tap(find.byKey(const Key('open')));
  await tester.pumpAndSettle();
}

void main() {
  for (final (name, size) in const [('tablet', _tablet), ('phone', _phone)]) {
    group('on a $name', () {
      testWidgets('Diskon Baris', (tester) async {
        final cart = await pumpCart(tester, size);
        await tester.tap(
          find.byKey(Key('line-discount-${cart.lines.first.id}')),
        );
        await tester.pumpAndSettle();
        expectWidth(tester, size);
      });

      testWidgets('Ubah diskon awal', (tester) async {
        final cart = await pumpCart(
          tester,
          size,
          adjustments: true,
          discount: '5',
        );
        await tester.tap(
          find.byKey(Key('line-discount-${cart.lines.first.id}')),
        );
        await tester.pumpAndSettle();
        await tester.tap(find.byKey(const Key('initial-discount-change')));
        await tester.pumpAndSettle();
        // The second dialog, on top of Diskon Baris.
        final top = find
            .descendant(
              of: find.byType(Dialog).last,
              matching: find.byType(Material),
            )
            .first;
        if (size == _tablet) {
          expect(tester.getSize(top).width, greaterThanOrEqualTo(560));
        } else {
          expect(tester.getSize(top).width, lessThan(size.width));
        }
      });

      testWidgets('Diskon Nota', (tester) async {
        await pumpCart(tester, size);
        await tester.tap(find.byKey(const Key('bill-discount')));
        await tester.pumpAndSettle();
        expectWidth(tester, size);
      });

      testWidgets('Promo Transaksi', (tester) async {
        await pumpCart(
          tester,
          size,
          rules: const [
            POSPromotionRule(
              id: 'm1',
              name: 'Member',
              isManual: true,
              conditionType: 'NONE',
              resultType: 'TRANSACTION_DISCOUNT',
              formula: '10',
              condition: POSPromotionTargets(scope: 'ALL'),
              result: POSPromotionTargets(scope: 'ALL'),
              schedule: POSPromotionSchedule(channelPos: true),
            ),
          ],
        );
        await tester.tap(find.byKey(const Key('promo-transaction-open')));
        await tester.pumpAndSettle();
        expectWidth(tester, size);
      });

      testWidgets('Catatan menu', (tester) async {
        await pumpOpener(
          tester,
          size,
          (context) => showLineNoteDialog(context, productName: 'Kopi'),
        );
        expectWidth(tester, size);
      });

      testWidgets('Tahan transaksi', (tester) async {
        await pumpOpener(
          tester,
          size,
          (context) => showHoldNameDialog(context),
        );
        expectWidth(tester, size);
      });
    });
  }
}
