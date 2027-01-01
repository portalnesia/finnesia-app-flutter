/*
 * Copyright (c) Portalnesia - All Rights Reserved
 * Unauthorized copying of this file, via any medium is strictly prohibited
 * Proprietary and confidential
 * Written by Putu Aditya <aditya@portalnesia.com>
 */

import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:pn_pos/src/pos_pending_sale.dart';
import 'package:pn_pos/src/pos_serial_warning.dart';
import 'package:pn_pos/src/pos_serial_warning_fake.dart';
import 'package:pn_types/src/api/transport.dart';
import 'package:pn_types/src/pos.dart';
import 'package:pn_types/src/pos_serial.dart';
import 'package:pn_types/src/session.dart';
import 'package:pos/app/pos_app.dart';
import 'package:pos/branding/user_avatar.dart';
import 'package:pos/l10n/app_localizations.dart';
import 'package:pos/screens/common/serial_warnings.dart';
import 'package:pos/screens/queue/pending_sales_screen.dart';
import 'package:pos/screens/till/pos_sheet.dart';

import '../../support/boot_rig.dart';

// S17: every sale this tablet has taken money for and not yet had confirmed
// (`plan/offline-queue/README.md` §7). Reached through a button on a stand-in till screen, the
// way it is really reached through the Menu card and the status strip item — both of which push
// this same screen and are tested where they live.
//
// The store is seeded **after** the app has booted and settled, never before: Q6's queue sync
// runs one pass the moment `PosApp` comes up (`plan/offline-queue/findings.md` F17), and a row
// written before that pass would already be in flight, or already sent and gone, before this
// screen ever opens — for a reason that has nothing to do with what these tests are about. That
// pass's own behaviour is `queue_sync_test.dart`'s to cover, not this file's.

final l10n = lookupL10n(const Locale('id'));

final signedIn = paired.copyWith(user: const SessionUser(id: 'user_1'));

const draft = POSCheckoutDTO(
  outletId: 'out_1',
  transactionDate: '2026-09-20',
  items: [
    POSCheckoutItemDTO(
      productId: 'p1',
      unitId: 'u1',
      quantity: 1,
      price: 15000,
    ),
  ],
  payments: [POSTenderDTO(method: 'CASH', amount: 15000)],
);

PendingSale entry({
  String ref = 'REF-1',
  PendingSaleStatus status = PendingSaleStatus.pending,
  String? error,
  String paidAt = '2026-09-20T03:00:00.000Z',
}) => PendingSale(
  clientRef: ref,
  companyId: 'comp_1',
  outletId: 'out_1',
  cashierId: 'user_1',
  status: status,
  error: error,
  paidAt: paidAt,
  createdAt: paidAt,
  payload: draft,
  receipt: const PendingSaleReceipt(
    subtotal: 15000,
    discountAmount: 0,
    taxAmount: 0,
    grandTotal: 15000,
    tenderedAmount: 15000,
    changeAmount: 0,
    items: [],
  ),
);

const detailedItems = [
  SalesInvoiceItem(
    id: 'l1',
    quantity: 2,
    price: 15000,
    lineSubtotal: 30000,
    lineTotal: 30000,
    note: 'kurang manis',
    product: SalesInvoiceItemProduct(id: 'p1', name: 'Kopi Susu'),
  ),
  SalesInvoiceItem(
    id: 'a1',
    parentItemId: 'l1',
    quantity: 2,
    price: 0,
    lineSubtotal: 0,
    lineTotal: 0,
    product: SalesInvoiceItemProduct(id: 'p9', name: 'Gula Aren'),
  ),
  SalesInvoiceItem(
    id: 'l2',
    quantity: 1,
    price: 10000,
    lineSubtotal: 10000,
    lineTotal: 10000,
    product: SalesInvoiceItemProduct(id: 'p2', name: 'Roti Bakar'),
  ),
  SalesInvoiceItem(
    id: 'l3',
    quantity: 1,
    price: 5000,
    lineSubtotal: 5000,
    lineTotal: 5000,
    product: SalesInvoiceItemProduct(id: 'p3', name: 'Air Mineral'),
  ),
];

PendingSale detailed({
  PendingSaleStatus status = PendingSaleStatus.pending,
  String? error,
}) => entry(ref: '01JQ0000000000000000ABC123', status: status, error: error)
    .copyWith(
      payload: draft.copyWith(
        tableNumber: '12',
        queueNumber: '45',
        notes: 'Dibawa pulang',
        customerId: 'cust_secret',
        payments: const [POSTenderDTO(method: 'CASH', amount: 50000)],
      ),
      receipt: const PendingSaleReceipt(
        cashierName: 'Sari',
        subtotal: 45000,
        discountAmount: 5000,
        taxAmount: 4000,
        grandTotal: 44000,
        tenderedAmount: 50000,
        changeAmount: 6000,
        items: detailedItems,
      ),
    );

Finder inSheet(Finder finder) =>
    find.descendant(of: find.byType(BottomSheet), matching: finder);

Future<void> openDetail(WidgetTester tester, {String ref = 'REF-1'}) async {
  await tester.ensureVisible(find.byKey(Key('pending-open-$ref')));
  await tester.pumpAndSettle();
  // Near its top: a tall row's centre can be below the screen.
  await tester.tapAt(
    tester.getTopLeft(find.byKey(Key('pending-open-$ref'))) +
        const Offset(40, 24),
  );
  await tester.pumpAndSettle();
}

const detailedRef = '01JQ0000000000000000ABC123';

Widget _openButton(BuildContext context) => Center(
  child: TextButton(
    onPressed: () => Navigator.of(
      context,
    ).push(MaterialPageRoute<void>(builder: (_) => const PendingSalesScreen())),
    child: const Text('open pending sales'),
  ),
);

/// Boots the app on an empty queue and lets it settle, so Q6's boot-time pass has nothing to do
/// and touches no HTTP fake at all.
Future<Rig> bootEmpty(WidgetTester tester) async {
  final rig = Rig(storedSession(signedIn));
  await tester.pumpWidget(
    PosApp(
      boot: rig.boot,
      language: rig.language,
      theme: rig.theme,
      screens: (
        pairing: (_) => const Text('pairing'),
        login: (_) => const Text('login'),
        till: _openButton,
      ),
    ),
  );
  await tester.pumpAndSettle();
  return rig;
}

Future<void> openQueue(WidgetTester tester) async {
  await tester.tap(find.text('open pending sales'));
  await tester.pumpAndSettle();
}

/// Boots empty, writes [seed] straight to the store, then opens the screen so its one load()
/// reads what is already there.
Future<Rig> pumpQueue(
  WidgetTester tester, {
  List<PendingSale> seed = const [],
}) async {
  final rig = await bootEmpty(tester);
  for (final e in seed) {
    await rig.pendingSaleStore.enqueue(e);
  }
  await openQueue(tester);
  return rig;
}

TransportResponse json(int status, String body) => TransportResponse(
  status: status,
  headers: const {'content-type': 'application/json'},
  body: body,
);

/// A `Text` with nothing in it, which is what a reason line with a null/empty reason would
/// render as. Used to prove the widened condition did not add a blank row.
Finder _blankText() => find.byWidgetPredicate(
  (w) =>
      w is Text && (w.data ?? w.textSpan?.toPlainText() ?? '').trim().isEmpty,
);

/// What `/pos/shifts/active` answers: no shift open.
TransportResponse noShift() => json(200, '{"data":null}');

void main() {
  group('what the cashier sees', () {
    testWidgets('says every sale is sent when the queue is empty', (
      tester,
    ) async {
      await pumpQueue(tester);

      expect(find.text(l10n.queueEmpty), findsOneWidget);
    });

    // The avatar went into a trailing slot that already held Kirim sekarang. Wrapping rather
    // than replacing keeps the button a cashier pushes to flush the queue by hand.
    testWidgets('keeps Kirim sekarang beside the user avatar', (tester) async {
      await pumpQueue(tester);

      expect(find.byType(UserAvatar), findsOneWidget);
      expect(
        find.widgetWithText(TextButton, l10n.queueSendNow),
        findsOneWidget,
      );
    });

    testWidgets('lists a pending sale: when, how much, and Menunggu', (
      tester,
    ) async {
      await pumpQueue(tester, seed: [entry()]);

      expect(find.textContaining('20 Sep 2026'), findsOneWidget);
      expect(find.text('Rp 15.000'), findsOneWidget);
      expect(find.text(l10n.queueStatusPending), findsOneWidget);
    });

    testWidgets('shows a failed sale with the server sentence, and Gagal', (
      tester,
    ) async {
      await pumpQueue(
        tester,
        seed: [entry(status: PendingSaleStatus.failed, error: 'Stok habis')],
      );

      expect(find.text(l10n.queueStatusFailed), findsOneWidget);
      expect(find.text('Stok habis'), findsOneWidget);
    });

    testWidgets('shows the reason on a pending sale too, without Ulangi', (
      tester,
    ) async {
      // A sale the server blocks (402, or 403 `outlet_inactive`) stays `pending` and is retried
      // by the drain loop, so the cashier never sees `Gagal`. Without the reason here the row
      // says "Menunggu" forever with no explanation of why it is not going through
      // (spec §3a 5). There is no Ulangi: the pass already retries it, and there is nothing to
      // fix from the till.
      await pumpQueue(
        tester,
        seed: [entry(error: 'Masa berlaku langganan telah berakhir')],
      );

      expect(find.text(l10n.queueStatusPending), findsOneWidget);
      expect(
        find.text('Masa berlaku langganan telah berakhir'),
        findsOneWidget,
      );
      expect(find.widgetWithText(FilledButton, l10n.queueRetry), findsNothing);
    });

    testWidgets('a pending sale with no reason shows no reason line', (
      tester,
    ) async {
      // The regression guard for the widened condition: an ordinary waiting sale must not grow
      // a blank line where the reason would be. Asserted as "no empty Text", which is exactly
      // the shape a wrong condition would produce, without depending on the screen's fixed
      // chrome.
      await pumpQueue(tester, seed: [entry()]);

      expect(find.text(l10n.queueStatusPending), findsOneWidget);
      expect(_blankText(), findsNothing);
    });

    testWidgets('a failed sale keeps its reason and its Ulangi button', (
      tester,
    ) async {
      // The other half of the widened condition: it must not have removed the reason or the
      // button from the case that already worked.
      await pumpQueue(
        tester,
        seed: [entry(status: PendingSaleStatus.failed, error: 'Stok habis')],
      );

      expect(find.text('Stok habis'), findsOneWidget);
      expect(
        find.widgetWithText(FilledButton, l10n.queueRetry),
        findsOneWidget,
      );
    });

    testWidgets('a failed sale with an empty reason shows no reason line', (
      tester,
    ) async {
      // An empty string is not an explanation, and the condition checks `isNotEmpty` for that
      // reason.
      await pumpQueue(
        tester,
        seed: [entry(status: PendingSaleStatus.failed, error: '')],
      );

      expect(find.text(l10n.queueStatusFailed), findsOneWidget);
      expect(_blankText(), findsNothing);
    });

    testWidgets('offers Ulangi only for a failed sale', (tester) async {
      await pumpQueue(
        tester,
        seed: [
          entry(ref: 'REF-1'),
          entry(ref: 'REF-2', status: PendingSaleStatus.failed, error: 'no'),
        ],
      );

      expect(
        find.widgetWithText(FilledButton, l10n.queueRetry),
        findsOneWidget,
      );
    });

    testWidgets('says the queue could not be read, not that it is empty', (
      tester,
    ) async {
      final rig = await bootEmpty(tester);
      await rig.pendingSaleStore.enqueue(entry());
      rig.pendingSaleStore.failRead = true;

      await openQueue(tester);

      expect(find.text(l10n.queueLoadFailed), findsOneWidget);
      expect(find.text(l10n.queueEmpty), findsNothing);
    });
  });

  group('telling one sale from another', () {
    testWidgets('names the goods, the method, table, queue and code', (
      tester,
    ) async {
      await pumpQueue(tester, seed: [detailed()]);

      // The add-on is not counted: three menu lines, the first named.
      expect(
        find.text('2x Kopi Susu, ${l10n.serialLineMore('2')}'),
        findsOneWidget,
      );
      expect(
        find.text(
          '${l10n.posTenderMethodCASH} · ${l10n.posTableNumber} 12 · '
          '${l10n.posQueueNumber} 45 · ${l10n.posQueuedRef} ABC123',
        ),
        findsOneWidget,
      );
      expect(find.textContaining('cust_secret'), findsNothing);
    });

    testWidgets('one line of goods says no "more"', (tester) async {
      final sale = detailed();
      await pumpQueue(
        tester,
        seed: [
          sale.copyWith(
            receipt: sale.receipt.copyWith(items: [detailedItems.first]),
          ),
        ],
      );

      expect(find.text('2x Kopi Susu'), findsOneWidget);
    });

    testWidgets('a method the company added is named', (tester) async {
      final sale = detailed();
      await pumpQueue(
        tester,
        seed: [
          sale.copyWith(
            payload: sale.payload.copyWith(
              payments: const [
                POSTenderDTO(method: 'CASH', amount: 20000),
                POSTenderDTO(method: 'QRIS', amount: 24000, reference: 'R-9'),
              ],
            ),
          ),
        ],
      );

      expect(
        find.textContaining(
          '${l10n.posTenderMethodCASH}, ${l10n.posTenderMethodQRIS}',
        ),
        findsOneWidget,
      );
    });

    testWidgets('tapping the row opens everything the entry holds', (
      tester,
    ) async {
      // Tall enough that the whole sheet is laid out at once.
      tester.view.physicalSize = const Size(800, 3000);
      tester.view.devicePixelRatio = 1;
      addTearDown(tester.view.reset);
      await pumpQueue(
        tester,
        seed: [detailed(status: PendingSaleStatus.failed, error: 'Stok habis')],
      );
      await openDetail(tester, ref: detailedRef);

      expect(inSheet(find.byType(PosSheetHeader)), findsOneWidget);
      for (final text in [
        '${l10n.posQueuedRef} ABC123',
        l10n.queueStatusFailed,
        'Stok habis',
        'Sari',
        '12',
        '45',
        'Kopi Susu',
        '+ 2x Gula Aren',
        'Roti Bakar',
        'Air Mineral',
        l10n.tillSubtotal,
        'Rp 45.000',
        l10n.tillDiscount,
        '-Rp 5.000',
        l10n.saleDetailTax,
        'Rp 4.000',
        'Rp 44.000',
        l10n.saleDetailPayments,
        l10n.posTenderMethodCASH,
        l10n.saleDetailTendered,
        l10n.posChangeDue,
        'Rp 6.000',
        'Dibawa pulang',
      ]) {
        expect(inSheet(find.text(text)), findsWidgets, reason: text);
      }
      expect(find.textContaining('cust_secret'), findsNothing);
    });

    testWidgets('tax inside the prices is told as included', (tester) async {
      final sale = detailed();
      await pumpQueue(
        tester,
        seed: [
          sale.copyWith(
            receipt: sale.receipt.copyWith(
              items: [
                detailedItems.first.copyWith(
                  isTaxInclusive: true,
                  lineTax: 4000,
                ),
              ],
            ),
          ),
        ],
      );
      await openDetail(tester, ref: detailedRef);
      await tester.scrollUntilVisible(
        inSheet(find.text(l10n.receiptTaxIncludedNote)),
        100,
        scrollable: inSheet(find.byType(Scrollable)).first,
      );

      expect(inSheet(find.text(l10n.saleDetailTax)), findsNothing);
    });

    testWidgets('a payment reads as the server will record it, without the '
        'change, and cash given back whole is not one', (tester) async {
      final sale = detailed();
      await pumpQueue(
        tester,
        seed: [
          sale.copyWith(
            payload: sale.payload.copyWith(
              payments: const [
                POSTenderDTO(method: 'CASH', amount: 5000),
                POSTenderDTO(method: 'QRIS', amount: 40000),
                POSTenderDTO(method: 'CASH', amount: 7000),
              ],
            ),
            receipt: sale.receipt.copyWith(
              tenderedAmount: 52000,
              changeAmount: 8000,
            ),
          ),
        ],
      );
      await openDetail(tester, ref: detailedRef);
      await tester.scrollUntilVisible(
        inSheet(find.text('Rp 8.000')),
        100,
        scrollable: inSheet(find.byType(Scrollable)).first,
      );

      expect(inSheet(find.text('Rp 40.000')), findsOneWidget);
      expect(inSheet(find.text('Rp 4.000')), findsWidgets);
      expect(inSheet(find.text('Rp 7.000')), findsNothing);
      expect(inSheet(find.text(l10n.posTenderMethodCASH)), findsOneWidget);
    });

    testWidgets('the detail names who served, each once', (tester) async {
      const ani = NamedRef(id: 's1', name: 'Ani');
      const dewi = NamedRef(id: 's2', name: 'Dewi');
      final sale = detailed();
      await pumpQueue(
        tester,
        seed: [
          sale.copyWith(
            receipt: sale.receipt.copyWith(
              items: [
                for (final (i, item) in detailedItems.indexed)
                  item.copyWith(sales: i == 2 ? dewi : ani),
              ],
            ),
          ),
        ],
      );
      await openDetail(tester, ref: detailedRef);

      expect(inSheet(find.text(l10n.salesPerson)), findsOneWidget);
      expect(inSheet(find.text('Ani, Dewi')), findsOneWidget);
    });

    testWidgets('the row says it opens, on a 48 dp target at least', (
      tester,
    ) async {
      final semantics = tester.ensureSemantics();
      await pumpQueue(tester, seed: [entry()]);

      final row = find.byKey(const Key('pending-open-REF-1'));
      expect(tester.getSize(row).height, greaterThanOrEqualTo(48));
      expect(find.byIcon(Icons.chevron_right), findsOneWidget);
      expect(
        tester.getSemantics(row),
        isSemantics(isButton: true, hasTapAction: true),
      );
      expect(tester.getSemantics(row).label, contains(l10n.queueOpenDetail));
      semantics.dispose();
    });

    testWidgets('Ulangi and Buang do not open the detail', (tester) async {
      await pumpQueue(
        tester,
        seed: [entry(status: PendingSaleStatus.failed, error: 'no')],
      );

      await tester.tap(find.widgetWithText(TextButton, l10n.queueDiscard));
      await tester.pumpAndSettle();
      expect(find.byType(BottomSheet), findsNothing);
      await tester.tap(find.widgetWithText(TextButton, l10n.commonCancel));
      await tester.pumpAndSettle();

      await tester.tap(find.widgetWithText(FilledButton, l10n.queueRetry));
      await tester.pumpAndSettle();
      expect(find.byType(BottomSheet), findsNothing);
      expect(find.text(l10n.queueStatusPending), findsOneWidget);
    });

    testWidgets('an old entry without goods has no summary, and reads its '
        'payload', (tester) async {
      await pumpQueue(tester, seed: [entry()]);

      expect(find.textContaining('x '), findsNothing);
      expect(_blankText(), findsNothing);
      await openDetail(tester);

      expect(inSheet(find.text(l10n.saleDetailUnknownProduct)), findsOneWidget);
      expect(inSheet(find.text('1 x Rp 15.000')), findsOneWidget);
      expect(inSheet(find.text(l10n.saleDetailCashier)), findsNothing);
      expect(inSheet(find.text(l10n.posTableNumber)), findsNothing);
      expect(tester.takeException(), isNull);
    });

    testWidgets('an entry with no goods anywhere says so', (tester) async {
      await pumpQueue(
        tester,
        seed: [
          entry().copyWith(
            payload: draft.copyWith(items: const [], payments: const []),
          ),
        ],
      );
      await openDetail(tester);

      expect(inSheet(find.text(l10n.saleDetailNoItems)), findsOneWidget);
      expect(inSheet(find.text(l10n.saleDetailPayments)), findsNothing);
      expect(tester.takeException(), isNull);
    });

    for (final (size, scale) in [
      (const Size(360, 780), 1.0),
      (const Size(360, 780), 2.0),
      (const Size(1280, 800), 1.0),
    ]) {
      testWidgets('long text does not overflow at $size, text x$scale', (
        tester,
      ) async {
        tester.view.physicalSize = size;
        tester.view.devicePixelRatio = 1;
        tester.platformDispatcher.textScaleFactorTestValue = scale;
        addTearDown(tester.view.reset);
        addTearDown(tester.platformDispatcher.clearTextScaleFactorTestValue);
        final sale = detailed(
          status: PendingSaleStatus.failed,
          error:
              'Stok barang tidak mencukupi di gudang outlet ini untuk dijual',
        );
        await pumpQueue(
          tester,
          seed: [
            sale.copyWith(
              payload: sale.payload.copyWith(
                tableNumber: 'Teras belakang dekat kolam nomor 12',
              ),
              receipt: sale.receipt.copyWith(
                customerName: 'Ibu Sri Rahayu Wulandari Kusumawardani',
                grandTotal: 987654321,
                items: [
                  detailedItems.first.copyWith(
                    quantity: 1000,
                    product: const SalesInvoiceItemProduct(
                      id: 'p1',
                      name:
                          'Kopi Susu Gula Aren Ukuran Besar Dengan Es Terpisah',
                    ),
                  ),
                  ...detailedItems.skip(1),
                ],
              ),
            ),
          ],
        );

        await openDetail(tester, ref: detailedRef);
        await tester.drag(
          inSheet(find.byType(ListView)),
          const Offset(0, -3000),
        );
        await tester.pumpAndSettle();
        expect(tester.takeException(), isNull);
      });
    }

    testWidgets('names the customer in the list and in the sheet, when known', (
      tester,
    ) async {
      final sale = detailed();
      await pumpQueue(
        tester,
        seed: [
          sale.copyWith(
            receipt: sale.receipt.copyWith(customerName: 'Ibu Sri'),
          ),
        ],
      );
      expect(find.textContaining('Ibu Sri · '), findsOneWidget);

      await openDetail(tester, ref: detailedRef);
      expect(inSheet(find.text(l10n.posCustomer)), findsOneWidget);
      expect(inSheet(find.text('Ibu Sri')), findsOneWidget);
    });
  });

  group('retrying', () {
    testWidgets('puts a failed sale back to Menunggu', (tester) async {
      await pumpQueue(
        tester,
        seed: [entry(status: PendingSaleStatus.failed, error: 'no')],
      );

      await tester.tap(find.widgetWithText(FilledButton, l10n.queueRetry));
      await tester.pumpAndSettle();

      expect(find.text(l10n.queueStatusPending), findsOneWidget);
      expect(find.text(l10n.queueStatusFailed), findsNothing);
    });
  });

  group('discarding', () {
    testWidgets('asks first', (tester) async {
      await pumpQueue(tester, seed: [entry()]);

      await tester.tap(find.widgetWithText(TextButton, l10n.queueDiscard));
      await tester.pumpAndSettle();

      expect(find.text(l10n.queueDiscardTitle), findsOneWidget);
      // Still there: nothing has been thrown away yet.
      expect(find.text(l10n.queueStatusPending), findsOneWidget);
    });

    testWidgets('keeps the sale when the cashier backs out', (tester) async {
      await pumpQueue(tester, seed: [entry()]);
      await tester.tap(find.widgetWithText(TextButton, l10n.queueDiscard));
      await tester.pumpAndSettle();

      await tester.tap(find.widgetWithText(TextButton, l10n.commonCancel));
      await tester.pumpAndSettle();

      expect(find.text(l10n.queueStatusPending), findsOneWidget);
    });

    testWidgets('removes the sale once confirmed', (tester) async {
      await pumpQueue(tester, seed: [entry()]);
      await tester.tap(find.widgetWithText(TextButton, l10n.queueDiscard));
      await tester.pumpAndSettle();

      await tester.tap(find.widgetWithText(FilledButton, l10n.queueDiscard));
      await tester.pumpAndSettle();

      expect(find.text(l10n.queueEmpty), findsOneWidget);
    });
  });

  group('sending now', () {
    testWidgets('drains the queue, and shows what is left', (tester) async {
      final rig = await pumpQueue(tester, seed: [entry()]);
      rig.http
        ..respond(noShift())
        ..respond(
          json(
            200,
            '{"data":{"id":"x1","number":"POS-0001","shift_id":"s1",'
            '"outlet_id":"out_1","cashier_id":"user_1",'
            '"transaction_date":"2026-09-20","subtotal":15000,'
            '"discount_amount":0,"tax_amount":0,"grand_total":15000,'
            '"tendered_amount":15000,"change_amount":0,"status":"POSTED",'
            '"created_at":"2026-09-20T03:00:00Z"}}',
          ),
        );

      await tester.tap(find.widgetWithText(TextButton, l10n.queueSendNow));
      await tester.pumpAndSettle();

      expect(
        rig.http.calls.where((c) => c.request.path != profilePath),
        hasLength(2),
      );
      expect(find.text(l10n.queueEmpty), findsOneWidget);
    });
  });

  // A queued sale the server posted without some numbers: not pending, not failed, so it is not
  // in the money queue; the cashier reads it from a store of its own until they close the note.
  group('numbers the server dropped', () {
    SerialWarningEntry note({
      String ref = 'REF-9',
      String? number = 'POS-0042',
    }) => SerialWarningEntry(
      companyId: 'comp_1',
      clientRef: ref,
      saleId: 'sale-$ref',
      saleNumber: number,
      paidAt: '2026-09-20T03:00:00.000Z',
      itemNames: const ['HP Samsung A15', 'Susu UHT'],
      warnings: const [
        POSSerialWarning(
          lineNo: 1,
          productId: 'p1',
          number: 'IMEI-2',
          code: 'serial_not_available',
        ),
        POSSerialWarning(lineNo: 7, number: 'LOT-9', code: 'weird_code'),
      ],
    );

    Future<FakeSerialWarningStore> pumpWarned(
      WidgetTester tester, {
      List<SerialWarningEntry> notes = const [],
      List<PendingSale> seed = const [],
    }) async {
      final store = FakeSerialWarningStore();
      for (final n in notes) {
        await store.put(n);
      }
      final rig = await bootEmpty(tester);
      for (final e in seed) {
        await rig.pendingSaleStore.enqueue(e);
      }
      await tester.pumpWidget(
        PosApp(
          boot: rig.boot,
          language: rig.language,
          theme: rig.theme,
          screens: (
            pairing: (_) => const Text('pairing'),
            login: (_) => const Text('login'),
            till: (context) => Center(
              child: TextButton(
                onPressed: () => Navigator.of(context).push(
                  MaterialPageRoute<void>(
                    builder: (_) => SerialWarningsScope(
                      store: store,
                      companyId: 'comp_1',
                      child: const PendingSalesScreen(),
                    ),
                  ),
                ),
                child: const Text('open pending sales'),
              ),
            ),
          ),
        ),
      );
      await tester.pumpAndSettle();
      await openQueue(tester);
      return store;
    }

    testWidgets(
      'lists the sale, each number with its goods and why, and what to do',
      (tester) async {
        await pumpWarned(tester, notes: [note()]);

        expect(find.text(l10n.serialWarnedStatus), findsOneWidget);
        expect(find.text('Penjualan POS-0042'), findsOneWidget);
        expect(
          find.text(
            'HP Samsung A15: nomor IMEI-2 dilepas, tidak ada di stok gudang outlet.',
          ),
          findsOneWidget,
        );
        // A line whose name is not known is told by its place, and an unknown code is not hidden.
        expect(
          find.text('Baris 7: nomor LOT-9 dilepas, tidak bisa dicatat.'),
          findsOneWidget,
        );
        expect(find.text(l10n.serialWarnedHint), findsOneWidget);
        // Not an empty queue: there is something to read.
        expect(find.text(l10n.queueEmpty), findsNothing);
      },
    );

    SerialWarningEntry unlinked(String key) => SerialWarningEntry(
      companyId: 'comp_1',
      clientRef: 'REF-9',
      saleNumber: 'POS-0042',
      paidAt: '2026-09-20T03:00:00.000Z',
      warnings: const [],
      activityLinkWarning: key,
    );

    for (final (key, text) in [
      (
        'pos_activity_item_cancelled',
        () => l10n.queueActivityNotLinkedCancelled,
      ),
      (
        'pos_activity_item_not_confirmed',
        () => l10n.queueActivityNotLinkedNotConfirmed,
      ),
      (
        'pos_activity_item_not_found',
        () => l10n.queueActivityNotLinkedNotFound,
      ),
      (
        'pos_activity_item_link_refused',
        () => l10n.queueActivityNotLinkedRefused,
      ),
      ('a_key_this_version_does_not_know', () => l10n.queueActivityNotLinked),
    ]) {
      testWidgets('says why the visit was not linked: $key', (tester) async {
        await pumpWarned(tester, notes: [unlinked(key)]);

        expect(find.text('Penjualan POS-0042'), findsOneWidget);
        expect(find.text(text()), findsOneWidget);
        // Nothing about numbers: none were dropped.
        expect(find.text(l10n.serialWarnedStatus), findsNothing);
        expect(find.text(l10n.serialWarnedHint), findsNothing);
      });
    }

    testWidgets('a visit charge that could not be marked paid is told in the '
        'server\'s words', (tester) async {
      const reason = 'Oli Mesin sudah dibayar di nota lain.';
      await pumpWarned(tester, notes: [unlinked(reason)]);

      expect(find.text(l10n.visitChargeWarning(reason)), findsOneWidget);
    });

    testWidgets('a sale with both says both', (tester) async {
      await pumpWarned(
        tester,
        notes: [
          note().copyWith(activityLinkWarning: 'pos_activity_item_cancelled'),
        ],
      );

      expect(find.text(l10n.serialWarnedStatus), findsOneWidget);
      expect(find.text(l10n.serialWarnedHint), findsOneWidget);
      expect(find.text(l10n.queueActivityNotLinkedCancelled), findsOneWidget);
    });

    testWidgets('closing the note removes it without asking', (tester) async {
      final store = await pumpWarned(tester, notes: [note()]);

      await tester.tap(find.byKey(const Key('warned-dismiss-REF-9')));
      await tester.pumpAndSettle();

      expect(find.byKey(const Key('warned-REF-9')), findsNothing);
      expect(await store.readAll('comp_1'), isEmpty);
      expect(find.text(l10n.queueEmpty), findsOneWidget);
    });

    testWidgets(
      'does not touch the money queue: a pending sale stays pending',
      (tester) async {
        await pumpWarned(tester, notes: [note()], seed: [entry()]);

        expect(find.text(l10n.queueStatusPending), findsOneWidget);
        expect(find.text(l10n.serialWarnedStatus), findsOneWidget);
        expect(find.text(l10n.queueStatusFailed), findsNothing);
      },
    );

    testWidgets('without a store there is nothing extra', (tester) async {
      await pumpQueue(tester);

      expect(find.text(l10n.serialWarnedStatus), findsNothing);
      expect(find.text(l10n.queueEmpty), findsOneWidget);
    });
  });
}
