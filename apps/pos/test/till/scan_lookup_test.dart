/*
 * Copyright (c) Portalnesia - All Rights Reserved
 * Unauthorized copying of this file, via any medium is strictly prohibited
 * Proprietary and confidential
 * Written by Putu Aditya <aditya@portalnesia.com>
 */

import 'dart:async';

import 'package:fake_async/fake_async.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:pn_pos/src/pos_code.dart';
import 'package:pn_types/src/api/api_error.dart';
import 'package:pn_types/src/api/transport.dart';
import 'package:pn_types/src/pos_serial.dart';
import 'package:pn_types/src/product.dart';
import 'package:pos/till/scan_lookup.dart';

const kopi = Product(
  id: 'a',
  name: 'Kopi',
  unitId: 'pcs',
  barcode: '111',
  units: [ProductOtherUnit(unitId: 'dus', quantity: 40)],
  barcodes: [
    ProductBarcode(unitId: 'pcs', barcode: '111'),
    ProductBarcode(unitId: 'dus', barcode: '222'),
  ],
);
const number = POSSerialNumber(
  serialNumberId: 's1',
  productId: 'a',
  number: 'IMEI-1',
  quantity: 1,
);

ProductCodeMatch match(
  Product product, {
  String unitId = 'pcs',
  num factor = 1,
}) => ProductCodeMatch(product: product, unitId: unitId, unitFactor: factor);

ApiError status(int code) => ApiError('no', status: code);

/// A till whose server and device answer what a test sets.
class Till {
  Future<ProductCodeMatch> Function(String code) server = (_) =>
      Future.error(TransportException('offline'));
  Future<List<POSSerialNumber>> Function(String code) serials = (_) async =>
      const [];
  List<Product> copy = const [];
  List<POSSerialNumber> here = const [];
  var serialAsks = 0;

  Future<ScanAnswer> find(String code) => findScannedCode(
    code,
    askProduct: server,
    copy: (code) => findByCode(copy, code),
    serialsHere: (_) => here,
    askSerials: (code) {
      serialAsks++;
      return serials(code);
    },
  );
}

void main() {
  group('the server answers', () {
    test('a barcode of the own unit names no unit', () async {
      final till = Till()..server = (_) async => match(kopi);

      final answer = await till.find('111') as ScannedProduct;

      expect(answer.product, kopi);
      expect(answer.unit, isNull);
    });

    test('a barcode of another unit names it and what it holds', () async {
      final till = Till()
        ..server = (_) async => match(kopi, unitId: 'dus', factor: 40);

      final answer = await till.find('222') as ScannedProduct;

      expect(answer.unit?.unitId, 'dus');
      expect(answer.unit?.factor, 40);
    });

    test('an inactive product and one not for sale are told apart', () async {
      final till = Till()
        ..server = (_) async => match(kopi.copyWith(isActive: false));
      expect(await till.find('111'), isA<ScannedInactive>());

      till.server = (_) async => match(kopi.copyWith(isSellable: false));
      expect(await till.find('111'), isA<ScannedNotSellable>());
    });

    test('a code of no product may be a number on the device', () async {
      final till = Till()
        ..server = ((_) => Future.error(status(404)))
        ..here = [number];

      final answer = await till.find('IMEI-1') as ScannedSerial;

      expect(answer.numbers, [number]);
      expect(till.serialAsks, 0);
    });

    test(
      'or one the server holds, and is unknown when it is neither',
      () async {
        final till = Till()
          ..server = ((_) => Future.error(status(404)))
          ..serials = (_) async => [number];
        expect(await till.find('IMEI-1'), isA<ScannedSerial>());

        till.serials = (_) async => const [];
        expect(await till.find('IMEI-1'), isA<ScannedUnknown>());
      },
    );

    // The copy may still have a product the server says is gone.
    test('is believed over the copy on the device', () async {
      final till = Till()
        ..server = ((_) => Future.error(status(404)))
        ..copy = [kopi];

      expect(await till.find('111'), isA<ScannedUnknown>());
    });

    test('with an error of its own, which is passed on', () async {
      final refused = status(403);
      final till = Till()
        ..server = ((_) => Future.error(refused))
        ..copy = [kopi];

      final answer = await till.find('111') as ScanFailed;

      expect(answer.error, same(refused));
    });
  });

  group('the server cannot be reached', () {
    test('the copy on the device answers, with the unit', () async {
      final till = Till()..copy = [kopi];

      final answer = await till.find('222') as ScannedProduct;

      expect(answer.product, kopi);
      expect(answer.unit?.factor, 40);
    });

    test('then the numbers on the device', () async {
      final till = Till()..here = [number];

      expect(await till.find('IMEI-1'), isA<ScannedSerial>());
    });

    test('and a code in neither is not called unknown', () async {
      expect(await Till().find('999'), isA<ScannedNotOnDevice>());
    });

    test('nor when only the numbers could not be asked', () async {
      final till = Till()
        ..server = ((_) => Future.error(status(404)))
        ..serials = (_) => Future.error(TransportException('gone'));

      expect(await till.find('999'), isA<ScannedNotOnDevice>());
    });
  });

  group('the server is slow', () {
    test('after 2.5 seconds the copy answers, once', () {
      fakeAsync((async) {
        final asked = Completer<ProductCodeMatch>();
        final till = Till()
          ..server = ((_) => asked.future)
          ..copy = [kopi];
        final answers = <ScanAnswer>[];
        till.find('111').then(answers.add);

        async.elapse(const Duration(milliseconds: 2499));
        expect(answers, isEmpty);
        async.elapse(const Duration(milliseconds: 1));
        expect(answers.single, isA<ScannedProduct>());

        asked.complete(match(kopi));
        async.elapse(const Duration(seconds: 20));
        expect(answers, hasLength(1));
      });
    });

    test('a code that is not in the copy waits for it, up to 10 seconds', () {
      fakeAsync((async) {
        final till = Till()
          ..server = ((_) => Completer<ProductCodeMatch>().future);
        ScanAnswer? answer;
        till.find('999').then((a) => answer = a);

        async.elapse(const Duration(milliseconds: 9999));
        expect(answer, isNull);
        async.elapse(const Duration(milliseconds: 1));
        expect(answer, isA<ScannedNotOnDevice>());
      });
    });

    test('an error that arrives after the copy answered is dropped', () {
      fakeAsync((async) {
        final asked = Completer<ProductCodeMatch>();
        final till = Till()
          ..server = ((_) => asked.future)
          ..copy = [kopi];
        ScanAnswer? answer;
        till.find('111').then((a) => answer = a);
        async.elapse(const Duration(seconds: 3));

        asked.completeError(status(500));
        async.flushMicrotasks();

        expect(answer, isA<ScannedProduct>());
      });
    });
  });

  test('a bug is not dressed up as a failed scan', () async {
    final till = Till()..server = (_) => Future.error(StateError('bug'));

    await expectLater(till.find('111'), throwsStateError);
  });
}
