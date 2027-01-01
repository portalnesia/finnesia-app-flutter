/*
 * Copyright (c) Portalnesia - All Rights Reserved
 * Unauthorized copying of this file, via any medium is strictly prohibited
 * Proprietary and confidential
 * Written by Putu Aditya <aditya@portalnesia.com>
 */

import 'dart:async';
import 'dart:convert';

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:pn_pos/src/pos_cart.dart';
import 'package:pn_pos/src/pos_transaction_detail.dart';
import 'package:pn_pos/src/pos_pending_sale.dart';
import 'package:pn_pos/src/pos_pending_sale_store.dart';
import 'package:pn_pos/src/pos_serial.dart';
import 'package:pn_pos/src/pos_tender.dart';
import 'package:pn_types/src/pos_serial.dart';
import 'package:pn_types/src/pos.dart';
import 'package:pn_types/src/pos_promotion.dart';
import 'package:pn_types/src/product.dart';
import 'package:pos/checkout/checkout_service.dart';
import 'package:pos/screens/payment/done_screen.dart';
import 'package:pos/screens/payment/payment_screen.dart';

import '../../support/app_harness.dart';

// S6 and S7. Behaviour from `payment-dialog.tsx` and `change-dialog.tsx`; the layout is this
// app's own (a full screen with the keypad in it, not a dialog over the catalogue).
//
// The controller's own rules are covered by `payment_controller_test.dart`; this is what the
// cashier sees and taps.

const saleJson = '''
{"id":"x1","number":"POS-0001","shift_id":"s1","outlet_id":"o1","cashier_id":"u1",
 "transaction_date":"2026-09-20","subtotal":15000,"discount_amount":0,"tax_amount":0,
 "grand_total":15000,"tendered_amount":20000,"change_amount":5000,
 "status":"POSTED","created_at":"2026-09-20T03:00:00Z"}''';

final sale = POSSale.fromJson(jsonDecode(saleJson) as Map<String, dynamic>);

final lines = [
  CartLine(
    id: 'line_1',
    product: const Product(
      id: 'p1',
      name: 'Kopi',
      unitId: 'u1',
      sellPrice: 15000,
    ),
    qty: 1,
  ),
];

/// A queued sale, as `buildPendingSale` would write it at the moment of payment.
///
/// The ref is 26 characters so the short code below it can be checked: the last six are what
/// goes on the slip.
const queuedEntry = PendingSale(
  clientRef: '01J00000000000000000ABCDE',
  companyId: 'comp_1',
  outletId: 'o1',
  cashierId: 'u1',
  shiftId: 's1',
  status: PendingSaleStatus.pending,
  paidAt: '2026-09-20T03:00:00.000Z',
  createdAt: '2026-09-20T03:00:00.000Z',
  payload: POSCheckoutDTO(
    outletId: 'o1',
    transactionDate: '2026-09-20',
    items: [],
    payments: [POSTenderDTO(method: 'CASH', amount: 20000)],
  ),
  receipt: PendingSaleReceipt(
    outletName: 'Outlet Pusat',
    cashierName: 'Putu',
    subtotal: 15000,
    discountAmount: 0,
    taxAmount: 0,
    grandTotal: 15000,
    tenderedAmount: 20000,
    changeAmount: 5000,
    items: [],
  ),
);

/// A payment screen over a controller, with [submit] standing in for the network.
///
/// The date is given, not read from the clock: a test that built a payload on the wall clock
/// would produce a different sale every day it ran.
Widget paymentScreen({
  num total = 15000,
  List<CartLine>? basket,
  BillDiscount billDiscount = const BillDiscount(),
  Future<CheckoutOutcome> Function(
    POSCheckoutDTO payload, {
    required PendingSale Function(String clientRef) entry,
  })?
  submit,
  void Function(POSCheckoutDTO payload)? onSent,
  void Function(CheckoutOutcome outcome)? onDone,
  List<AppliedTransactionPromo> transactionPromotions = const [],
  List<CartDiscountOverride> discountOverrides = const [],
  bool? serials,
  List<TenderMethodOption>? methods,
  String salesChannelId = '',
  String? salesId,
  bool salesCommission = false,
  TransactionDetail detail = TransactionDetail.empty,
  String? soldToName,
  POSPreferences? preferences,
  VoidCallback? onCancel,
}) => harness(
  PaymentScreen(
    soldToName: soldToName,
    preferences: preferences,
    salesId: salesId,
    salesCommission: salesCommission,
    detail: detail,
    salesChannelId: salesChannelId,
    methods: methods,
    transactionPromotions: transactionPromotions,
    discountOverrides: discountOverrides,
    grandTotal: total,
    lines: basket ?? lines,
    billDiscount: billDiscount,
    shiftId: 's1',
    outletId: 'o1',
    companyId: 'comp_1',
    cashierId: 'user_1',
    outletName: 'Outlet Pusat',
    cashierName: 'Putu',
    transactionDate: '2026-09-20',
    onCancel: onCancel ?? () {},
    submit: submit ?? (payload, {required entry}) async => CheckoutSynced(sale),
    onSent: onSent,
    onDone: onDone,
    serials: serials ?? false,
  ),
);

/// Registers what a queued sale says about its customer: the name the queue lists, and the one the
/// receipt prints.
void customerNames() {
  const settings = POSPreferences(requireShift: false, defaultCustomerId: 'c1');
  for (final (name, detail, listed) in const [
    ('nobody', TransactionDetail.empty, null),
    (
      'the default one',
      TransactionDetail(customerId: 'c1', customerName: 'UMUM'),
      null,
    ),
    (
      'one of their own',
      TransactionDetail(customerId: 'c2', customerName: 'Ibu Sri'),
      'Ibu Sri',
    ),
  ]) {
    testWidgets(
      'a queued sale to $name lists only a customer that was picked',
      (tester) async {
        PendingSale? queued;
        await tester.pumpWidget(
          paymentScreen(
            detail: detail,
            soldToName: listed ?? 'UMUM',
            preferences: settings,
            submit: (payload, {required entry}) async =>
                CheckoutQueued(queued = entry('REF-1')),
          ),
        );
        await type(tester, '15000');
        await tester.tap(find.text('Selesaikan'));
        await tester.pumpAndSettle();

        expect(queued!.receipt.customerName, listed);
        expect(queued!.receipt.soldToName, listed ?? 'UMUM');
      },
    );
  }
}

/// Types digits into the payment keypad, the way a cashier does.
Future<void> type(WidgetTester tester, String digits) async {
  for (final d in digits.split('')) {
    await tester.tap(find.widgetWithText(InkWell, d).first);
    await tester.pump();
  }
}

void main() {
  customerNames();
  group('what the cashier sees', () {
    testWidgets('shows the total, and starts on one cash row for it', (
      tester,
    ) async {
      await tester.pumpWidget(paymentScreen());
      await tester.pumpAndSettle();

      expect(find.text('Rp 15.000'), findsWidgets);
      expect(find.text('Tunai'), findsOneWidget);
      // The amount starts at the exact total, so most sales are one tap.
      expect(find.text('Rp 15.000'), findsWidgets);
    });

    testWidgets('says the payment is short, and by how much', (tester) async {
      await tester.pumpWidget(paymentScreen());
      await tester.pumpAndSettle();

      await tester.tap(find.byKey(const Key('tender-amount')));
      await tester.pumpAndSettle();
      await type(tester, '10000');

      // The reason is on screen, not only the disabled button.
      expect(find.textContaining('Rp 5.000'), findsWidgets);
      final button = tester.widget<FilledButton>(
        find.byKey(const Key('confirm-payment')),
      );
      expect(button.onPressed, isNull);
    });

    testWidgets('says a non-cash row cannot exceed the bill', (tester) async {
      await tester.pumpWidget(paymentScreen());
      await tester.pumpAndSettle();

      await tester.tap(find.text('Transfer'));
      await tester.pumpAndSettle();
      await tester.tap(find.byKey(const Key('tender-amount')));
      await tester.pumpAndSettle();
      await type(tester, '20000');

      expect(find.textContaining('non-tunai'), findsOneWidget);
    });

    testWidgets('shows the change once the drawer covers the bill', (
      tester,
    ) async {
      // A tablet, because that is what the till runs on: at the default 800x600 test viewport
      // the keypad covers the quick amounts, and the tap would land on the pad instead.
      await tester.useSize(const Size(1280, 800));
      await tester.pumpWidget(paymentScreen());
      await tester.pumpAndSettle();

      // The quick-amount button, not the text: the same string appears in the ledger, and
      // tapping a figure is not how a cashier pays.
      await tester.tap(find.widgetWithText(OutlinedButton, 'Rp 20.000'));
      await tester.pumpAndSettle();

      expect(find.text('Rp 5.000'), findsWidgets);
      final button = tester.widget<FilledButton>(
        find.byKey(const Key('confirm-payment')),
      );
      expect(button.onPressed, isNotNull);
    });
  });

  // The buttons are the company's payment methods, as the till last loaded them.
  group('the company list of methods', () {
    const cash = TenderMethodOption(code: 'CASH', name: 'Tunai');
    const wallet = TenderMethodOption(code: '01JPM', name: 'Dompet Toko');
    const qris = TenderMethodOption(code: 'QRIS', name: 'QRIS');

    testWidgets('shows one button per method, named by the list', (
      tester,
    ) async {
      await tester.pumpWidget(
        paymentScreen(methods: const [cash, wallet, qris]),
      );
      await tester.pumpAndSettle();

      for (final name in ['Tunai', 'Dompet Toko', 'QRIS']) {
        expect(find.widgetWithText(OutlinedButton, name), findsOneWidget);
      }
      // Not on the company's list, so not on the till.
      expect(find.widgetWithText(OutlinedButton, 'Transfer'), findsNothing);
      expect(find.widgetWithText(OutlinedButton, 'Komplimen'), findsNothing);
    });

    testWidgets('a method the company added is paid like any non-cash one, '
        'and sent by its code', (tester) async {
      POSCheckoutDTO? sent;
      await tester.pumpWidget(
        paymentScreen(
          methods: const [cash, wallet],
          submit: (p, {required entry}) async {
            sent = p;
            return CheckoutSynced(sale);
          },
        ),
      );
      await tester.pumpAndSettle();

      await tester.tap(find.widgetWithText(OutlinedButton, 'Dompet Toko'));
      await tester.pumpAndSettle();
      // The memo a non-cash row asks for, and no cash keypad shortcuts.
      expect(find.byType(TextField), findsOneWidget);

      await tester.tap(find.byKey(const Key('confirm-payment')));
      await tester.pumpAndSettle();

      expect(sent!.payments.single.method, '01JPM');
      expect(sent!.payments.single.amount, 15000);
    });

    testWidgets(
      'an added row starts on the first non-cash method of the list',
      (tester) async {
        await tester.useSize(const Size(1280, 800));
        POSCheckoutDTO? sent;
        await tester.pumpWidget(
          paymentScreen(
            methods: const [cash, wallet, qris],
            submit: (p, {required entry}) async {
              sent = p;
              return CheckoutSynced(sale);
            },
          ),
        );
        await tester.pumpAndSettle();
        await tester.tap(find.byKey(const Key('tender-amount')));
        await tester.pumpAndSettle();
        await type(tester, '5000');
        await tester.tap(find.byIcon(Icons.add));
        await tester.pumpAndSettle();

        await tester.tap(find.byKey(const Key('confirm-payment')));
        await tester.pumpAndSettle();

        expect(sent!.payments.map((p) => p.method).toList(), ['CASH', '01JPM']);
      },
    );

    testWidgets(
      'many methods all stay reachable, at the size of a button today',
      (tester) async {
        await tester.useSize(const Size(1280, 800));
        final many = [
          cash,
          for (var i = 1; i <= 14; i++)
            TenderMethodOption(code: 'M$i', name: 'Metode Toko $i'),
        ];
        await tester.pumpWidget(paymentScreen(methods: many));
        await tester.pumpAndSettle();

        expect(tester.takeException(), isNull);
        final cashSize = tester.getSize(
          find.widgetWithText(OutlinedButton, 'Tunai'),
        );
        for (final m in many) {
          final button = find.widgetWithText(OutlinedButton, m.name);
          expect(button, findsOneWidget, reason: m.name);
          expect(
            tester.getSize(button).height,
            cashSize.height,
            reason: m.name,
          );
        }
        await tester.ensureVisible(
          find.widgetWithText(OutlinedButton, 'Metode Toko 14'),
        );
        await tester.tap(find.widgetWithText(OutlinedButton, 'Metode Toko 14'));
        await tester.pumpAndSettle();
        expect(find.byType(TextField), findsOneWidget);
      },
    );

    // Never loaded on this device, and offline: the five methods the server has always
    // accepted, so the cashier is not left without a way to take money.
    testWidgets('falls back to the built-in five without a list', (
      tester,
    ) async {
      await tester.pumpWidget(paymentScreen());
      await tester.pumpAndSettle();

      for (final name in ['Tunai', 'Transfer', 'EDC', 'QRIS', 'Komplimen']) {
        expect(find.widgetWithText(OutlinedButton, name), findsOneWidget);
      }
    });
  });

  group('removing the row the keypad is on', () {
    // The crash: the cashier splits a bill, then removes the row they were typing into. The
    // screen kept the removed row's id as the one being edited and looked it up on rebuild.
    Future<void> splitInTwo(WidgetTester tester) async {
      await tester.useSize(const Size(1280, 800));
      await tester.pumpWidget(paymentScreen());
      await tester.pumpAndSettle();
      await tester.tap(find.byIcon(Icons.add));
      await tester.pumpAndSettle();
    }

    testWidgets('moves the keypad to the remaining row', (tester) async {
      await splitInTwo(tester);
      // The keypad is on the first (cash) row; remove exactly that one.
      await tester.tap(find.byIcon(Icons.delete_outline).first);
      await tester.pumpAndSettle();

      expect(tester.takeException(), isNull);
      expect(find.byKey(const Key('tender-amount')), findsOneWidget);
      // Only the transfer row is left: it has the reference field a cash row lacks.
      expect(find.byType(TextField), findsOneWidget);
    });

    testWidgets('drops digits typed for the removed row', (tester) async {
      await splitInTwo(tester);
      await type(tester, '5');
      await tester.tap(find.byIcon(Icons.delete_outline).first);
      await tester.pumpAndSettle();

      expect(tester.takeException(), isNull);
      // The remaining row is the transfer for the whole bill; the typed 5 was the removed
      // row's and must not show on it.
      expect(find.text('Rp 5'), findsNothing);
      expect(find.text('Rp 15.000'), findsWidgets);
    });

    testWidgets('keeps the keypad where it was when another row goes', (
      tester,
    ) async {
      await splitInTwo(tester);
      await tester.tap(find.byIcon(Icons.delete_outline).last);
      await tester.pumpAndSettle();

      expect(tester.takeException(), isNull);
      expect(find.byKey(const Key('tender-amount')), findsOneWidget);
    });
  });

  group('confirming', () {
    testWidgets('sends the rows that were on screen', (tester) async {
      POSCheckoutDTO? sent;
      await tester.pumpWidget(
        paymentScreen(
          submit: (p, {required entry}) async {
            sent = p;
            return CheckoutSynced(sale);
          },
        ),
      );
      await tester.pumpAndSettle();

      await tester.tap(find.byKey(const Key('confirm-payment')));
      await tester.pumpAndSettle();

      expect(sent, isNotNull);
      expect(sent!.outletId, 'o1');
      expect(sent!.shiftId, 's1');
      expect(sent!.payments.single.amount, 15000);
      expect(sent!.items.single.productId, 'p1');
    });

    testWidgets('does not send twice when the button is tapped twice', (
      tester,
    ) async {
      var calls = 0;
      // The request is held open, so a second tap really does land while the first is out.
      final release = Completer<CheckoutOutcome>();
      await tester.pumpWidget(
        paymentScreen(
          submit: (_, {required entry}) {
            calls++;
            return release.future;
          },
        ),
      );
      await tester.pumpAndSettle();

      await tester.tap(find.byKey(const Key('confirm-payment')));
      // A frame, because that is what a finger gives: `tester.tap` twice with no pump in
      // between only ever delivers the first tap, so a test written that way passes with no
      // guard at all (measured: one call, guard removed).
      await tester.pump();
      await tester.tap(
        find.byKey(const Key('confirm-payment')),
        warnIfMissed: false,
      );
      await tester.pump();

      // Two taps must not take the money twice.
      expect(calls, 1);

      release.complete(CheckoutSynced(sale));
      await tester.pumpAndSettle();
    });

    testWidgets(
      'takes the money again after a refusal, but not while one is out',
      (tester) async {
        var calls = 0;
        final first = Completer<CheckoutOutcome>();
        final second = Completer<CheckoutOutcome>();
        await tester.pumpWidget(
          paymentScreen(
            submit: (_, {required entry}) {
              calls++;
              return calls == 1 ? first.future : second.future;
            },
          ),
        );
        await tester.pumpAndSettle();

        await tester.tap(find.byKey(const Key('confirm-payment')));
        await tester.pump();
        // While the first is still out, nothing more is sent.
        expect(calls, 1);

        // The server refused, so nothing was recorded and the cashier may try again.
        first.complete(CheckoutRejected('ditolak', 422));
        await tester.pumpAndSettle();

        await tester.tap(find.byKey(const Key('confirm-payment')));
        await tester.pump();
        expect(calls, 2);

        second.complete(CheckoutSynced(sale));
        await tester.pumpAndSettle();
      },
    );

    testWidgets(
      'nothing can be changed or closed while the sale is being sent',
      (tester) async {
        tester.view.physicalSize = const Size(1280, 1000);
        tester.view.devicePixelRatio = 1;
        addTearDown(tester.view.reset);
        var cancelled = 0;
        final answer = Completer<CheckoutOutcome>();
        await tester.pumpWidget(
          paymentScreen(
            methods: const [
              TenderMethodOption(code: 'CASH', name: 'Tunai'),
              TenderMethodOption(code: 'QRIS', name: 'QRIS'),
            ],
            onCancel: () => cancelled++,
            submit: (_, {required entry}) => answer.future,
          ),
        );
        await tester.pumpAndSettle();
        // Two rows, cash and QRIS, so every control of the screen is there.
        await type(tester, '5000');
        await tester.tap(find.text('Tambah Metode'));
        await tester.pumpAndSettle();
        await tester.tap(find.byKey(const Key('confirm-payment')));
        await tester.pump();

        for (final button in tester.widgetList<ButtonStyleButton>(
          find.bySubtype<ButtonStyleButton>(),
        )) {
          expect(button.onPressed, isNull, reason: '${button.child}');
        }
        expect(
          tester.widget<IconButton>(find.byType(IconButton).first).onPressed,
          isNull,
        );
        expect(
          tester.widget<TextField>(find.byType(TextField)).enabled,
          isFalse,
        );

        // The ways around the buttons: the close icon, a keyboard, and Android's back.
        final before = tester
            .widgetList<Text>(find.byType(Text))
            .map((t) => t.data)
            .toList();
        await tester.tap(find.byIcon(Icons.close), warnIfMissed: false);
        await tester.sendKeyEvent(LogicalKeyboardKey.digit7);
        await tester.pump(const Duration(milliseconds: 200));
        await tester.sendKeyEvent(LogicalKeyboardKey.backspace);
        await tester.pump(const Duration(milliseconds: 200));
        expect(cancelled, 0);
        expect(
          tester.widgetList<Text>(find.byType(Text)).map((t) => t.data),
          before,
        );
        expect(
          tester
              .widget<PopScope<Object?>>(find.byType(PopScope<Object?>).last)
              .canPop,
          isFalse,
        );

        // Refused: everything is the cashier's again.
        answer.complete(CheckoutRejected('ditolak', 422));
        await tester.pumpAndSettle();
        await tester.tap(find.text('Uang Pas'));
        await tester.tap(find.byIcon(Icons.close));
        expect(cancelled, 1);
        expect(
          tester
              .widget<PopScope<Object?>>(find.byType(PopScope<Object?>).last)
              .canPop,
          isTrue,
        );
      },
    );

    testWidgets('hands the sale on when the server records it', (tester) async {
      CheckoutOutcome? done;
      await tester.pumpWidget(paymentScreen(onDone: (o) => done = o));
      await tester.pumpAndSettle();

      await tester.tap(find.byKey(const Key('confirm-payment')));
      await tester.pumpAndSettle();

      expect(done, isA<CheckoutSynced>());
      expect((done! as CheckoutSynced).sale.number, 'POS-0001');
    });
  });

  group('when the sale is not recorded', () {
    testWidgets('shows the sentence the server wrote, unchanged', (
      tester,
    ) async {
      CheckoutOutcome? done;
      await tester.pumpWidget(
        paymentScreen(
          submit: (_, {required entry}) async => CheckoutRejected(
            'Akun untuk metode TRANSFER belum dipetakan',
            422,
          ),
          onDone: (o) => done = o,
        ),
      );
      await tester.pumpAndSettle();

      await tester.tap(find.byKey(const Key('confirm-payment')));
      await tester.pumpAndSettle();

      // The cashier cannot fix an unmapped account; only the server's sentence says what
      // is wrong (F14).
      expect(
        find.text('Akun untuk metode TRANSFER belum dipetakan'),
        findsOneWidget,
      );
      expect(done, isNull);
    });

    testWidgets('keeps the rows so the cashier can fix and try again', (
      tester,
    ) async {
      await tester.pumpWidget(
        paymentScreen(
          submit: (_, {required entry}) async =>
              CheckoutRejected('ditolak', 422),
        ),
      );
      await tester.pumpAndSettle();

      await tester.tap(find.byKey(const Key('confirm-payment')));
      await tester.pumpAndSettle();

      // Still on the payment screen, with the money still on it.
      expect(find.byKey(const Key('confirm-payment')), findsOneWidget);
      expect(find.text('Rp 15.000'), findsWidgets);
    });

    // The shift is gone: paying again cannot work, so the screen hands the refusal back to the
    // till, which reads the shift gate again, parks the basket and sends the cashier to the shift
    // screen. The server's sentence is not left on a form nobody can complete.
    testWidgets('gives way to the till when the shift is gone', (tester) async {
      CheckoutOutcome? done;
      await tester.pumpWidget(
        paymentScreen(
          submit: (_, {required entry}) async =>
              CheckoutRejected('Shift sudah ditutup', 422, 'pos_shift_closed'),
          onDone: (o) => done = o,
        ),
      );
      await tester.pumpAndSettle();

      await tester.tap(find.byKey(const Key('confirm-payment')));
      await tester.pumpAndSettle();

      expect(find.byKey(const Key('confirm-payment')), findsNothing);
      expect(find.text('Shift sudah ditutup'), findsNothing);
      expect(done, isNull);
    });

    testWidgets('moves the cashier on when the sale is written to the queue', (
      tester,
    ) async {
      CheckoutOutcome? done;
      await tester.pumpWidget(
        paymentScreen(
          submit: (payload, {required entry}) async =>
              CheckoutQueued(entry('REF-1')),
          onDone: (o) => done = o,
        ),
      );
      await tester.pumpAndSettle();

      await tester.tap(find.byKey(const Key('confirm-payment')));
      await tester.pumpAndSettle();

      // A queued sale is written down, so the customer can be given their change and their
      // receipt while the queue drains: the screen pops rather than leaving the cashier on a
      // form for a sale that has already left the shop.
      expect(find.byKey(const Key('confirm-payment')), findsNothing);
      // `onDone` is not called: that callback is the till's signal that a sale was **recorded**,
      // and a queued sale is not.
      expect(done, isNull);
    });
  });

  group('when the tablet cannot write the sale down at all', () {
    Widget writeFailure() => paymentScreen(
      submit: (_, {required entry}) async =>
          throw PendingSaleStoreException('disk full (fake)'),
    );

    testWidgets('says so, and stays on the payment screen', (tester) async {
      await tester.pumpWidget(writeFailure());
      await tester.pumpAndSettle();

      await tester.tap(find.byKey(const Key('confirm-payment')));
      await tester.pumpAndSettle();

      // Nothing was recorded and nothing was queued: the money is still on the screen, and the
      // cashier may try again once whatever is wrong with the tablet's storage is fixed.
      expect(find.byKey(const Key('confirm-payment')), findsOneWidget);
      expect(find.text('Rp 15.000'), findsWidgets);
      expect(
        find.text(
          'Penjualan tidak bisa disimpan di tablet ini. Uang belum tercatat '
          '— jangan serahkan barang. Coba lagi.',
        ),
        findsOneWidget,
      );
    });

    testWidgets('is announced to a screen reader when it appears', (
      tester,
    ) async {
      await tester.pumpWidget(writeFailure());
      await tester.pumpAndSettle();

      await tester.tap(find.byKey(const Key('confirm-payment')));
      await tester.pumpAndSettle();

      final semantics = tester.getSemantics(
        find.text(
          'Penjualan tidak bisa disimpan di tablet ini. Uang belum tercatat '
          '— jangan serahkan barang. Coba lagi.',
        ),
      );
      expect(semantics.flagsCollection.isLiveRegion, isTrue);
    });

    testWidgets('goes away once the cashier changes the amount', (
      tester,
    ) async {
      await tester.pumpWidget(writeFailure());
      await tester.pumpAndSettle();
      await tester.tap(find.byKey(const Key('confirm-payment')));
      await tester.pumpAndSettle();

      await type(tester, '1');

      expect(
        find.textContaining('Penjualan tidak bisa disimpan'),
        findsNothing,
      );
    });

    testWidgets('can be tried again', (tester) async {
      var calls = 0;
      await tester.pumpWidget(
        paymentScreen(
          submit: (_, {required entry}) async {
            calls++;
            if (calls == 1) throw PendingSaleStoreException('disk full');
            return CheckoutSynced(sale);
          },
        ),
      );
      await tester.pumpAndSettle();
      await tester.tap(find.byKey(const Key('confirm-payment')));
      await tester.pumpAndSettle();

      await tester.tap(find.byKey(const Key('confirm-payment')));
      await tester.pumpAndSettle();

      expect(calls, 2);
      expect(find.byKey(const Key('confirm-payment')), findsNothing);
    });
  });

  // A phone puts the figures in a scroll area above the keypad, and that area ends around the
  // payment rows. A message written at the bottom of it is built, so `find.text` finds it, yet
  // the cashier never sees it: the button just goes back to "Selesaikan". `hitTestable` is what
  // tells the two apart, because a widget clipped by the scroll area cannot be tapped.
  group('on a phone, the reason the sale did not go through is in view', () {
    // The phone the cashier reported it on, in logical pixels.
    const phone = Size(360, 780);

    testWidgets('the server refusal', (tester) async {
      await tester.useSize(phone);
      await tester.pumpWidget(
        paymentScreen(
          submit: (_, {required entry}) async => CheckoutRejected(
            'Stok Kopi tidak cukup: tersedia 0.00, diminta 1.00',
            422,
            'pos_insufficient_stock',
          ),
        ),
      );
      await tester.pumpAndSettle();

      await tester.tap(find.byKey(const Key('confirm-payment')));
      await tester.pumpAndSettle();

      expect(
        find.byKey(const Key('checkout-refusal')).hitTestable(),
        findsOneWidget,
      );
    });

    testWidgets('the failed write', (tester) async {
      await tester.useSize(phone);
      await tester.pumpWidget(
        paymentScreen(
          submit: (_, {required entry}) async =>
              throw PendingSaleStoreException('disk full (fake)'),
        ),
      );
      await tester.pumpAndSettle();

      await tester.tap(find.byKey(const Key('confirm-payment')));
      await tester.pumpAndSettle();

      expect(
        find.byKey(const Key('checkout-write-failed')).hitTestable(),
        findsOneWidget,
      );
    });

    testWidgets('the payment that does not add up', (tester) async {
      await tester.useSize(phone);
      await tester.pumpWidget(paymentScreen());
      await tester.pumpAndSettle();

      await tester.tap(find.byKey(const Key('tender-amount')));
      await tester.pumpAndSettle();
      await type(tester, '10000');

      expect(
        find.byKey(const Key('tender-problem')).hitTestable(),
        findsOneWidget,
      );
    });
  });

  group('the done screen', () {
    Widget done({VoidCallback? onNewSale}) =>
        harness(DoneScreen(sale: sale, onNewSale: onNewSale ?? () {}));

    testWidgets('shows the change, big, and the figures behind it', (
      tester,
    ) async {
      await tester.pumpWidget(done());
      await tester.pumpAndSettle();

      expect(find.text('Rp 5.000'), findsOneWidget);
      expect(find.text('POS-0001'), findsOneWidget);
      expect(find.text('Rp 20.000'), findsOneWidget);
    });

    testWidgets('waits to be dismissed rather than fading away', (
      tester,
    ) async {
      var started = false;
      await tester.pumpWidget(done(onNewSale: () => started = true));

      // Nothing happens on its own: a toast that fades while the cashier is counting out
      // notes is money out of the drawer.
      await tester.pump(const Duration(seconds: 30));
      expect(find.text('Rp 5.000'), findsOneWidget);
      expect(started, isFalse);

      await tester.tap(find.text('Transaksi Baru'));
      await tester.pumpAndSettle();
      expect(started, isTrue);
    });
  });

  // D-Q3: a sale that has not been sent still gets a slip, and that slip must not pretend to be
  // a recorded one. The goods and the change come from the copy the till wrote, because there is
  // no server record to read them from.
  group('the done screen, for a sale that is still queued', () {
    Widget queued({VoidCallback? onNewSale}) => harness(
      DoneScreen(pending: queuedEntry, onNewSale: onNewSale ?? () {}),
    );

    testWidgets('shows the change the tablet worked out', (tester) async {
      await tester.pumpWidget(queued());
      await tester.pumpAndSettle();

      expect(find.text('Rp 5.000'), findsOneWidget);
      expect(find.text('Rp 15.000'), findsOneWidget);
      expect(find.text('Rp 20.000'), findsOneWidget);
    });

    testWidgets('never invents a transaction number', (tester) async {
      // Only the server issues numbers, and they are sequential and shared by every tablet: a
      // local "last + 1" would collide with a real sale's, and two slips with one number cannot
      // be told apart afterwards (`plan/offline-queue/README.md` D-Q3).
      await tester.pumpWidget(queued());
      await tester.pumpAndSettle();

      expect(find.text('POS-0001'), findsNothing);
      expect(find.text('SEMENTARA'), findsOneWidget);
    });

    testWidgets('carries a short code that ties the slip to the sale', (
      tester,
    ) async {
      await tester.pumpWidget(queued());
      await tester.pumpAndSettle();

      // The tail of the ref, not the head: a ULID's first ten characters are the millisecond it
      // was minted at, so two sales rung up in the same second would show the same code.
      expect(find.text('0ABCDE'), findsOneWidget);
    });

    testWidgets('says the sale has not been sent', (tester) async {
      await tester.pumpWidget(queued());
      await tester.pumpAndSettle();

      expect(find.byKey(const Key('done-not-sent')), findsOneWidget);
    });
  });

  group('the bill discount', () {
    final odd = [
      CartLine(
        id: 'line_1',
        product: const Product(
          id: 'p1',
          name: 'Roti',
          unitId: 'u1',
          sellPrice: 34815,
        ),
        qty: 1,
        note: 'tanpa es',
      ),
    ];

    Future<({POSCheckoutDTO payload, PendingSale entry})> pay(
      WidgetTester tester,
      BillDiscount discount,
      num total,
    ) async {
      late POSCheckoutDTO sent;
      late PendingSale queued;
      await tester.pumpWidget(
        paymentScreen(
          basket: odd,
          billDiscount: discount,
          total: total,
          onSent: (p) => sent = p,
          submit: (payload, {required entry}) async {
            queued = entry('REF-1');
            return CheckoutQueued(queued);
          },
        ),
      );
      await tester.pumpAndSettle();
      await tester.tap(find.byKey(const Key('confirm-payment')));
      await tester.pumpAndSettle();
      return (payload: sent, entry: queued);
    }

    testWidgets('a percent goes to the server as the percent, no amount, '
        'with the line note', (tester) async {
      final r = await pay(tester, const BillDiscount(percent: 10), 31333);

      expect(r.payload.discountPercent, 10);
      expect(r.payload.discountAmount, isNull);
      expect(r.payload.items.single.note, 'tanpa es');
    });

    testWidgets('the queued copy carries the rounded amount and the percent', (
      tester,
    ) async {
      final r = await pay(tester, const BillDiscount(percent: 10), 31333);

      expect(r.entry.receipt.discountAmount, 3482);
      expect(r.entry.receipt.discountPercent, 10);
      expect(r.entry.receipt.grandTotal, 31333);
    });

    testWidgets('a flat amount goes as the amount and no percent', (
      tester,
    ) async {
      final r = await pay(tester, const BillDiscount(amount: 5000), 29815);

      expect(r.payload.discountAmount, 5000);
      expect(r.payload.discountPercent, isNull);
      expect(r.entry.receipt.discountAmount, 5000);
    });

    testWidgets('no discount sends neither', (tester) async {
      final r = await pay(tester, const BillDiscount(), 34815);

      expect(r.payload.discountAmount, isNull);
      expect(r.payload.discountPercent, isNull);
    });
  });

  // `plan/saluran-penjualan` SPEC §A.9: the cart's channel goes with the sale and with its
  // queued copy, so the replay posts the channel the sale was rung up on. '' (customer pricing
  // off, or a sync without channels) sends no key: the server books the outlet's default.
  group('sales channel', () {
    Future<({POSCheckoutDTO payload, PendingSale entry})> pay(
      WidgetTester tester,
      String salesChannelId,
    ) async {
      late POSCheckoutDTO sent;
      late PendingSale queued;
      await tester.pumpWidget(
        paymentScreen(
          salesChannelId: salesChannelId,
          onSent: (p) => sent = p,
          submit: (payload, {required entry}) async {
            queued = entry('REF-1');
            return CheckoutQueued(queued);
          },
        ),
      );
      await tester.pumpAndSettle();
      await tester.tap(find.byKey(const Key('confirm-payment')));
      await tester.pumpAndSettle();
      return (payload: sent, entry: queued);
    }

    testWidgets('the payload and the queued copy carry the channel', (
      tester,
    ) async {
      final r = await pay(tester, 'ch_gofood');

      expect(r.payload.toJson()['sales_channel_id'], 'ch_gofood');
      expect(r.entry.payload.salesChannelId, 'ch_gofood');
      expect(
        toCheckoutPayload(r.entry).toJson()['sales_channel_id'],
        'ch_gofood',
      );
    });

    testWidgets('no channel sends no key, now or from the queue', (
      tester,
    ) async {
      final r = await pay(tester, '');

      expect(r.payload.toJson().containsKey('sales_channel_id'), isFalse);
      expect(
        toCheckoutPayload(r.entry).toJson().containsKey('sales_channel_id'),
        isFalse,
      );
    });
  });

  group('activity item', () {
    testWidgets('goes online and into the queued copy', (tester) async {
      late POSCheckoutDTO sent;
      late PendingSale queued;
      await tester.pumpWidget(
        paymentScreen(
          detail: TransactionDetail.empty.copyWith(
            activityItemId: 'act_1',
            activityItemLabel: 'Servis',
          ),
          onSent: (p) => sent = p,
          submit: (payload, {required entry}) async {
            queued = entry('REF-1');
            return CheckoutQueued(queued);
          },
        ),
      );
      await tester.pumpAndSettle();
      await tester.tap(find.byKey(const Key('confirm-payment')));
      await tester.pumpAndSettle();

      expect(sent.toJson()['activity_item_id'], 'act_1');
      expect(toCheckoutPayload(queued).toJson()['activity_item_id'], 'act_1');
    });
  });

  group('promotions', () {
    testWidgets('sends the transaction promotions and the override log, and takes the bill '
        'discount after the promotions', (tester) async {
      late POSCheckoutDTO sent;
      await tester.pumpWidget(
        paymentScreen(
          total: 10000,
          basket: [
            CartLine(
              id: 'l1',
              product: const Product(
                id: 'p1',
                name: 'Kopi',
                unitId: 'u1',
                sellPrice: 15000,
              ),
              qty: 1,
            ),
          ],
          billDiscount: const BillDiscount(amount: 20000),
          transactionPromotions: const [
            AppliedTransactionPromo(
              promotionId: 'prm_t',
              name: 'Hemat',
              formula: '#5000',
              sequence: 1,
              discountAmount: 5000,
            ),
          ],
          discountOverrides: const [
            CartDiscountOverride(
              kind: POSDiscountOverrideKind.promotion,
              promotionId: 'prm_x',
              before: '10',
            ),
          ],
          onSent: (p) => sent = p,
        ),
      );
      await tester.pumpAndSettle();
      await tester.tap(find.byKey(const Key('confirm-payment')));
      await tester.pumpAndSettle();

      expect(sent.promotions, const [
        POSAppliedPromotionInput(
          promotionId: 'prm_t',
          formula: '#5000',
          amount: 5000,
        ),
      ]);
      expect(sent.discountOverrides?.single.promotionId, 'prm_x');
      // A flat bill discount is capped at what the promotions leave: 15000 - 5000.
      expect(sent.discountAmount, 10000);
    });

    // Offline, the queue sends what it wrote down: the promotions and the log go with it.
    testWidgets('the queued copy carries the transaction promotions and the '
        'override log', (tester) async {
      late PendingSale queued;
      await tester.pumpWidget(
        paymentScreen(
          total: 10000,
          basket: [
            CartLine(
              id: 'l1',
              product: const Product(
                id: 'p1',
                name: 'Kopi',
                unitId: 'u1',
                sellPrice: 15000,
              ),
              qty: 1,
            ),
          ],
          transactionPromotions: const [
            AppliedTransactionPromo(
              promotionId: 'prm_t',
              name: 'Hemat',
              formula: '#5000',
              sequence: 1,
              discountAmount: 5000,
            ),
          ],
          discountOverrides: const [
            CartDiscountOverride(
              kind: POSDiscountOverrideKind.promotion,
              promotionId: 'prm_x',
              before: '10',
            ),
          ],
          submit: (payload, {required entry}) async {
            queued = entry('REF-1');
            return CheckoutQueued(queued);
          },
        ),
      );
      await tester.pumpAndSettle();
      await tester.tap(find.byKey(const Key('confirm-payment')));
      await tester.pumpAndSettle();

      expect(queued.payload.promotions, const [
        POSAppliedPromotionInput(
          promotionId: 'prm_t',
          formula: '#5000',
          amount: 5000,
        ),
      ]);
      expect(queued.payload.discountOverrides?.single.promotionId, 'prm_x');
    });
  });

  // KONTRAK-POS-FLUTTER §9.2: the cashier cannot fix a promotion account, so the server's
  // sentence is shown whole, and the basket stays as it was.
  group('a promotion the server refuses', () {
    for (final code in const [
      'biz_promotion_account_not_found',
      'biz_promotion_account_header',
      'biz_promotion_account_inactive',
      'pos_discount_exceeds_total',
      'pos_total_must_be_positive',
    ]) {
      testWidgets(
        'shows the server message for $code in full, and does not finish',
        (tester) async {
          final message =
              'Akun Promo untuk promo "Jam Ngopi Pagi Sampai Siang" belum diatur ($code). '
              'Minta admin mengaturnya di menu Promo sebelum transaksi ini dibayar.';
          CheckoutOutcome? done;
          await tester.pumpWidget(
            paymentScreen(
              submit: (_, {required entry}) async =>
                  CheckoutRejected(message, 422),
              onDone: (o) => done = o,
            ),
          );
          await tester.pumpAndSettle();
          await tester.tap(find.byKey(const Key('confirm-payment')));
          await tester.pumpAndSettle();

          expect(find.text(message), findsOneWidget);
          final shown = tester.widget<Text>(find.text(message));
          expect(shown.maxLines, isNull);
          expect(shown.overflow, isNot(TextOverflow.ellipsis));
          expect(done, isNull);
        },
      );
    }
  });

  // `plan/nomor-seri` §6.1: the till says whether the add-on is on, and both the request and the
  // queued copy follow it.
  group('serial numbers', () {
    final phone = [
      const CartLine(
        id: 'l1',
        product: Product(
          id: 'hp',
          name: 'HP',
          unitId: 'u1',
          sellPrice: 15000,
          serialTracking: SerialTracking.unique,
        ),
        qty: 1,
        serials: [CartSerial(number: 'IMEI-1')],
      ),
    ];

    Future<({POSCheckoutDTO payload, PendingSale entry})> pay(
      WidgetTester tester, {
      bool? serials,
    }) async {
      late POSCheckoutDTO sent;
      late PendingSale queued;
      await tester.pumpWidget(
        paymentScreen(
          basket: phone,
          serials: serials,
          onSent: (p) => sent = p,
          submit: (payload, {required entry}) async {
            queued = entry('REF-1');
            return CheckoutQueued(queued);
          },
        ),
      );
      await tester.pumpAndSettle();
      await tester.tap(find.byKey(const Key('confirm-payment')));
      await tester.pumpAndSettle();
      return (payload: sent, entry: queued);
    }

    testWidgets('on: the IMEIs go with the sale and its queued copy', (
      tester,
    ) async {
      final r = await pay(tester, serials: true);

      expect(r.payload.items.single.serialNumbers!.single.number, 'IMEI-1');
      expect(
        r.entry.payload.items.single.serialNumbers!.single.number,
        'IMEI-1',
      );
      expect(r.entry.receipt.items.single.serialNumbers, isNotEmpty);
    });

    testWidgets('not said: nothing about numbers is sent or printed', (
      tester,
    ) async {
      final r = await pay(tester);

      expect(
        r.payload.items.single.toJson().containsKey('serial_numbers'),
        isFalse,
      );
      expect(r.entry.payload.items.single.serialNumbers, isNull);
      expect(r.entry.receipt.items.single.serialNumbers, isNull);
    });
  });

  group('sales commission', () {
    final withLineSales = [
      CartLine(
        id: 'line_1',
        product: const Product(
          id: 'p1',
          name: 'Kopi',
          unitId: 'u1',
          sellPrice: 15000,
        ),
        qty: 1,
      ),
      CartLine(
        id: 'line_2',
        product: const Product(
          id: 'p2',
          name: 'Teh',
          unitId: 'u1',
          sellPrice: 10000,
        ),
        qty: 1,
        salesId: 'usr_line',
        salesName: 'Line Sales',
      ),
    ];

    Future<({POSCheckoutDTO payload, PendingSale entry})> pay(
      WidgetTester tester, {
      String? salesId,
      bool salesCommission = false,
      List<CartLine>? basket,
    }) async {
      late POSCheckoutDTO sent;
      late PendingSale queued;
      await tester.pumpWidget(
        paymentScreen(
          basket: basket ?? withLineSales,
          total: 25000,
          salesId: salesId,
          salesCommission: salesCommission,
          onSent: (p) => sent = p,
          submit: (payload, {required entry}) async {
            queued = entry('REF-1');
            return CheckoutQueued(queued);
          },
        ),
      );
      await tester.pumpAndSettle();
      await tester.tap(find.byKey(const Key('confirm-payment')));
      await tester.pumpAndSettle();
      return (payload: sent, entry: queued);
    }

    testWidgets('checkout sends header sales and line sales, queued copy too', (
      tester,
    ) async {
      final r = await pay(tester, salesId: 'usr_head', salesCommission: true);

      expect(r.payload.salesId, 'usr_head');
      expect(r.payload.toJson()['sales_id'], 'usr_head');
      expect(r.payload.items[0].salesId, isNull);
      expect(r.payload.items[1].salesId, 'usr_line');
      expect(r.entry.payload.salesId, 'usr_head');
      expect(r.entry.payload.items[1].salesId, 'usr_line');
      expect(toCheckoutPayload(r.entry).fromQueue, isTrue);
    });

    testWidgets('without bill sales no sales_id header is sent', (
      tester,
    ) async {
      final r = await pay(tester, salesId: null, salesCommission: true);

      expect(r.payload.salesId, isNull);
      expect(r.payload.toJson().containsKey('sales_id'), isFalse);
      expect(r.entry.payload.salesId, isNull);
      expect(r.payload.items[1].salesId, 'usr_line');
    });

    testWidgets('empty bill sales is no header', (tester) async {
      final r = await pay(tester, salesId: '', salesCommission: true);

      expect(r.payload.salesId, isNull);
      expect(r.payload.toJson().containsKey('sales_id'), isFalse);
    });

    testWidgets('add-on off sends no sales_id anywhere, queued copy too', (
      tester,
    ) async {
      final r = await pay(tester, salesId: 'usr_head', salesCommission: false);

      expect(r.payload.salesId, isNull);
      expect(r.payload.toJson().containsKey('sales_id'), isFalse);
      expect(r.payload.items[1].salesId, isNull);
      expect(r.payload.items[1].toJson().containsKey('sales_id'), isFalse);
      expect(r.entry.payload.salesId, isNull);
      expect(r.entry.payload.items[1].salesId, isNull);
    });

    testWidgets('detail salesId is the fallback when param is null', (
      tester,
    ) async {
      late POSCheckoutDTO sent;
      await tester.pumpWidget(
        paymentScreen(
          basket: withLineSales,
          total: 25000,
          salesCommission: true,
          detail: const TransactionDetail(
            salesId: 'usr_from_detail',
            salesName: 'Detail Sales',
          ),
          onSent: (p) => sent = p,
          submit: (payload, {required entry}) async =>
              CheckoutQueued(entry('REF-1')),
        ),
      );
      await tester.pumpAndSettle();
      await tester.tap(find.byKey(const Key('confirm-payment')));
      await tester.pumpAndSettle();

      expect(sent.salesId, 'usr_from_detail');
    });
  });
}
