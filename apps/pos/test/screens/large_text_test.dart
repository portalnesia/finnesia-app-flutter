/*
 * Copyright (c) Portalnesia - All Rights Reserved
 * Unauthorized copying of this file, via any medium is strictly prohibited
 * Proprietary and confidential
 * Written by Putu Aditya <aditya@portalnesia.com>
 */

import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:pn_types/src/native/preferences_fake.dart';
import 'package:pn_ui/src/theme/tokens.dart';
import 'package:pos/app/pos_app.dart';
import 'package:pos/booking/booking_chime.dart';
import 'package:pos/native/sound/sound_fake.dart';
import 'package:pos/preferences/app_preferences.dart';
import 'package:pos/printer/printer_service.dart';
import 'package:pos/screens/common/pickers.dart';
import 'package:pos/screens/menu/booking_sound_card.dart';
import 'package:pos/screens/menu/printer_card.dart';
import 'package:pos/screens/payment/done_screen.dart';
import 'package:pos/screens/till/customer_picker_dialog.dart';
import 'package:pos/screens/till/pos_sheet.dart';
import 'package:pos/screens/till/serial_number_sheet.dart';

import '../support/app_harness.dart';
import '../support/booking_inbox_fake.dart';
import '../support/boot_rig.dart';
import '../support/real_text.dart';
import '../support/routed_http.dart';
import 'menu/menu_screen_test.dart' as menu;
import 'payment/print_receipt_test.dart' as payment;
import 'shift/cash_movement_sheet_test.dart' as cash;
import 'shift/shift_gate_screen_test.dart' as gate;
import 'shift/shift_history_screen_test.dart' as history;
import 'shift/shift_screen_test.dart' as shift;
import 'till/quick_product_sheet_test.dart' as product;
import 'till/serial_number_sheet_test.dart' as serial;
import 'till/transaction_detail_sheet_test.dart' as detail;

// A phone with its letters at twice the size, in both languages: every button, title and choice
// below has been seen cut off or broken in the middle of a word there. Drawn with the real fonts.

const _phone = Size(360, 780);

typedef _View = ({Size size, double scale, String language});
typedef _Scene = ({
  Future<void> Function(WidgetTester tester, _View view) show,

  /// What has to read whole, once shown.
  List<Finder Function()> parts,
});

Finder _key(String name) => find.byKey(Key(name));
Finder _segments() =>
    find.byWidgetPredicate((widget) => widget is SegmentedButton);

void _use(WidgetTester tester, _View view) {
  tester.view.physicalSize = view.size;
  tester.view.devicePixelRatio = 1;
  tester.platformDispatcher.textScaleFactorTestValue = view.scale;
  addTearDown(tester.view.reset);
  addTearDown(tester.platformDispatcher.clearTextScaleFactorTestValue);
}

/// The running app in the language of [view], at its size.
Future<void> _as(WidgetTester tester, _View view) async {
  _use(tester, view);
  await tester
      .widget<PosApp>(find.byType(PosApp))
      .language
      .select(view.language == 'en' ? AppLanguage.en : AppLanguage.id);
  await tester.pumpAndSettle();
}

Future<void> _plain(WidgetTester tester, _View view, Widget child) async {
  _use(tester, view);
  await tester.pumpWidget(
    harness(
      Scaffold(body: child),
      locale: Locale(view.language),
      textScale: view.scale,
    ),
  );
  await tester.pumpAndSettle();
}

Future<void> _tap(WidgetTester tester, Finder finder) async {
  await tester.ensureVisible(finder);
  await tester.pumpAndSettle();
  await tester.tap(finder);
  await tester.pumpAndSettle();
}

Future<void> _menuWithQueue(WidgetTester tester, _View view) async {
  await menu.pumpMenu(
    tester,
    size: view.size,
    textScale: view.scale,
    extraStored: {
      windowsPrinterQueueKey: '{"id":"windows-printer://a","name":"Laser"}',
      printerOutputModeKey: 'windows_queue',
    },
  );
  await _as(tester, view);
}

final Map<String, _Scene> scenes = {
  'the shift screen': (
    show: (tester, view) async {
      final http = RoutedHttp();
      shift.backend(http);
      await shift.pumpShift(
        tester,
        http,
        size: view.size,
        textScale: view.scale,
      );
      await _as(tester, view);
    },
    parts: [
      _segments,
      () => find.byType(OutlinedButton).at(0),
      () => find.byType(OutlinedButton).at(1),
      () => find.byType(FilledButton),
    ],
  ),
  'recording cash': (
    show: (tester, view) async {
      final http = RoutedHttp();
      cash.backend(http);
      await cash.openSheet(
        tester,
        http,
        size: view.size,
        textScale: view.scale,
      );
      await _as(tester, view);
    },
    parts: [_segments, () => find.byType(PosSheetHeader)],
  ),
  'the shift history': (
    show: (tester, view) async {
      final http = RoutedHttp()
        ..respond(history.shiftsPath, shift.page([]))
        ..respond(history.shiftsPath, shift.page([]));
      await history.pumpHistory(
        tester,
        http,
        size: view.size,
        textScale: view.scale,
      );
      await _as(tester, view);
    },
    parts: [_segments],
  ),
  'a shift already open': (
    show: (tester, view) async {
      final http = RoutedHttp();
      gate.backend(http, shift: gate.shiftBody());
      await gate.pumpGate(
        tester,
        gate.signedInRig(),
        http,
        size: view.size,
        textScale: view.scale,
      );
      await _as(tester, view);
    },
    parts: [() => find.byType(FilledButton)],
  ),
  'the theme': (
    show: (tester, view) async {
      await menu.pumpMenu(tester, size: view.size, textScale: view.scale);
      await _as(tester, view);
    },
    parts: [() => find.byType(ThemePicker, skipOffstage: false)],
  ),
  'the printer card': (
    show: (tester, view) async {
      await menu.pumpMenu(tester, size: view.size, textScale: view.scale);
      await _as(tester, view);
    },
    parts: [
      () => find.descendant(
        of: find.byType(PrinterCard, skipOffstage: false),
        matching: _segments(),
      ),
    ],
  ),
  'the printer card on Windows': (
    show: (tester, view) async {
      debugDefaultTargetPlatformOverride = TargetPlatform.windows;
      try {
        await _menuWithQueue(tester, view);
      } finally {
        debugDefaultTargetPlatformOverride = null;
      }
    },
    parts: [
      () => find.byType(PrinterCard, skipOffstage: false),
      () =>
          find.byType(SegmentedButton<WindowsQueueFormat>, skipOffstage: false),
    ],
  ),
  'the booking sound': (
    show: (tester, view) async {
      final chime = BookingChime(
        inbox: FakeBookingInbox(),
        sound: FakeSound(),
        settings: BookingChimeSettings(FakePreferences()),
        companyId: () => 'comp_1',
      );
      addTearDown(chime.dispose);
      await _plain(
        tester,
        view,
        SingleChildScrollView(
          padding: const EdgeInsets.all(32),
          child: BookingSoundCard(chime: chime),
        ),
      );
    },
    parts: [() => find.byType(BookingSoundCard)],
  ),
  'the rest of a split bill': (
    show: (tester, view) async {
      final rig = Rig(storedSession(payment.signedIn));
      await tester.pumpWidget(
        PosApp(
          boot: () => rig.bootWith(http: RoutedHttp()),
          language: rig.language,
          theme: rig.theme,
          screens: (
            pairing: (_) => const SizedBox(),
            login: (_) => const SizedBox(),
            till: (_) => DoneScreen(
              sale: payment.sale(),
              onNewSale: () {},
              continuesOrder: true,
            ),
          ),
        ),
      );
      await tester.pumpAndSettle();
      await _as(tester, view);
    },
    parts: [() => find.byType(FilledButton)],
  ),
  'a new product': (
    show: (tester, view) async {
      final http = RoutedHttp();
      product.units(http);
      await product.openSheet(tester, http);
      await _as(tester, view);
    },
    parts: [
      () => _key('quick-product-save'),
      () => find.byType(PosSheetHeader),
    ],
  ),
  'a new customer': (
    show: (tester, view) async {
      final (:controller, :transport) = detail.rig();
      detail.opening(transport);
      await controller.open();
      await _plain(
        tester,
        view,
        Builder(
          builder: (context) => TextButton(
            onPressed: () =>
                showCustomerPickerDialog(context, controller: controller),
            child: const Text('open'),
          ),
        ),
      );
      await _tap(tester, find.text('open'));
      transport.respond(detail.ok(null));
      await _tap(tester, _key('add-customer'));
      await tester.ensureVisible(_key('save-customer'));
      await tester.pumpAndSettle();
    },
    parts: [
      () => _key('save-customer'),
      () => find.byType(OutlinedButton),
      () => find
          .ancestor(of: find.byIcon(Icons.close), matching: find.byType(Row))
          .first,
    ],
  ),
  'the numbers of a batch': (
    show: (tester, view) async {
      await _plain(
        tester,
        view,
        Builder(
          builder: (context) => TextButton(
            onPressed: () => showSerialNumberDialog(
              context,
              line: serial.lotLine(),
              lines: [serial.lotLine()],
              taken: const [],
              numbers: [serial.batchLot('B-1', 9)],
              today: serial.today,
            ),
            child: const Text('open'),
          ),
        ),
      );
      await _tap(tester, find.text('open'));
    },
    parts: [
      () => find.byType(PosSheetHeader),
      () => _key('serial-autofill'),
      () => _key('serial-cancel'),
      () => _key('serial-save'),
    ],
  ),
};

void main() {
  for (final MapEntry(key: name, value: scene) in scenes.entries) {
    for (final language in ['id', 'en']) {
      for (final scale in [1.3, 2.0]) {
        testWidgets('$name reads whole at ${scale}x, in $language', (
          tester,
        ) async {
          await loadRealFonts(tester);
          await scene.show(tester, (
            size: _phone,
            scale: scale,
            language: language,
          ));

          expect(tester.takeException(), isNull);
          for (final part in scene.parts) {
            expect(cutLabels(tester, part()), isEmpty);
          }
        });
      }
    }
  }

  testWidgets('choices of several lines are not set in a capsule, whose ends '
      'would cut into them', (tester) async {
    await loadRealFonts(tester);
    await scenes['the printer card on Windows']!.show(tester, (
      size: _phone,
      scale: 2,
      language: 'id',
    ));

    expect(
      tester
          .widget<SegmentedButton<WindowsQueueFormat>>(
            find.byType(
              SegmentedButton<WindowsQueueFormat>,
              skipOffstage: false,
            ),
          )
          .direction,
      Axis.vertical,
    );
  });

  testWidgets('a number typed for a batch reads whole at 2x', (tester) async {
    await loadRealFonts(tester);
    await scenes['the numbers of a batch']!.show(tester, (
      size: _phone,
      scale: 2,
      language: 'id',
    ));
    await _tap(tester, _key('serial-option-B-1'));
    for (final field in [
      'serial-number-field',
      'serial-qty-B-1',
      'serial-search',
    ]) {
      await tester.ensureVisible(_key(field));
      await tester.pumpAndSettle();
      final text = tester.state<EditableTextState>(
        find.descendant(of: _key(field), matching: find.byType(EditableText)),
      );
      expect(
        tester.getSize(find.byWidget(text.widget)).height,
        greaterThanOrEqualTo(text.renderEditable.preferredLineHeight),
        reason: field,
      );
    }
  });

  group('the two buttons under the shift', () {
    Future<List<Rect>> buttons(
      WidgetTester tester,
      Size size,
      double scale,
      String language,
    ) async {
      await loadRealFonts(tester);
      await scenes['the shift screen']!.show(tester, (
        size: size,
        scale: scale,
        language: language,
      ));
      expect(tester.takeException(), isNull);
      return [
        tester.getRect(find.byType(OutlinedButton).at(1)),
        tester.getRect(find.byType(FilledButton)),
      ];
    }

    for (final language in ['id', 'en']) {
      testWidgets('are side by side and as high as each other, in $language', (
        tester,
      ) async {
        final [cash, close] = await buttons(tester, _phone, 1, language);

        expect(cash.size, const Size(158, PnTouch.primary));
        expect(close.size, cash.size);
        expect(close.topLeft, cash.topRight + const Offset(12, 0));
      });

      for (final size in [_phone, const Size(360, 640)]) {
        testWidgets('are under each other, the width of the screen, on a '
            '$size with large letters, in $language', (tester) async {
          final [cash, close] = await buttons(tester, size, 2, language);

          expect(cash.width, size.width - 32);
          expect(close.width, cash.width);
          expect(close.top, cash.bottom + 12);

          // What is above them still scrolls.
          final list = find.byType(Scrollable).first;
          expect(tester.getSize(list).height, greaterThan(100));
          final position = tester.state<ScrollableState>(list).position;
          expect(position.maxScrollExtent, greaterThan(0));
          await tester.drag(list, const Offset(0, -80));
          await tester.pumpAndSettle();
          expect(position.pixels, greaterThan(0));
        });
      }
    }
  });
}
