/*
 * Copyright (c) Portalnesia - All Rights Reserved
 * Unauthorized copying of this file, via any medium is strictly prohibited
 * Proprietary and confidential
 * Written by Putu Aditya <aditya@portalnesia.com>
 */

import 'dart:async';

import 'package:pn_pos/src/pos_cart.dart' show CartUnit;
import 'package:pn_pos/src/pos_code.dart' show CodeMatch;
import 'package:pn_types/src/api/api_error.dart';
import 'package:pn_types/src/api/transport.dart';
import 'package:pn_types/src/pos_serial.dart';
import 'package:pn_types/src/product.dart';

/// What a scanned code stands for.
sealed class ScanAnswer {
  const ScanAnswer();
}

final class ScannedProduct extends ScanAnswer {
  const ScannedProduct(this.product, {this.unit});

  final Product product;

  /// Null for the product's own unit.
  final CartUnit? unit;
}

/// A serial or production number, or the same number on several products.
final class ScannedSerial extends ScanAnswer {
  const ScannedSerial(this.numbers);

  final List<POSSerialNumber> numbers;
}

final class ScannedInactive extends ScanAnswer {
  const ScannedInactive(this.product);

  final Product product;
}

final class ScannedNotSellable extends ScanAnswer {
  const ScannedNotSellable(this.product);

  final Product product;
}

/// The server knows no such code.
final class ScannedUnknown extends ScanAnswer {
  const ScannedUnknown();
}

/// The server could not be asked and the device does not have the code.
final class ScannedNotOnDevice extends ScanAnswer {
  const ScannedNotOnDevice();
}

/// The server refused to look the code up.
final class ScanFailed extends ScanAnswer {
  const ScanFailed(this.error);

  final ApiError error;
}

/// A customer is waiting: past this, the copy on the device answers for a slow server.
const _slow = Duration(milliseconds: 2500);

/// A request that never ends must not hold up the codes scanned after it.
const _limit = Duration(seconds: 10);

ScanAnswer _productAnswer(Product product, String unitId, num factor) {
  if (product.isActive == false) return ScannedInactive(product);
  if (product.isSellable == false) return ScannedNotSellable(product);
  return ScannedProduct(
    product,
    unit: unitId == product.unitId
        ? null
        : CartUnit(unitId: unitId, factor: factor),
  );
}

/// What [code] stands for: the server is asked first, and the device answers when the server
/// cannot be reached or takes too long.
///
/// It answers exactly once: whatever the server says after the device has answered is dropped, so
/// one scan never becomes two items. Ported from `findScannedCode` in
/// `finnesia-monorepo/apps/web/src/lib/pos-scan-lookup.ts`; the till has no "offline" event, so a
/// server that cannot be reached is only known from the request that failed.
///
/// [askProduct] throws a 404 when no product has the code. [copy] and [serialsHere] read the
/// device; [askSerials] asks the server for a number the device does not hold.
Future<ScanAnswer> findScannedCode(
  String code, {
  required Future<ProductCodeMatch> Function(String code) askProduct,
  required CodeMatch? Function(String code) copy,
  required List<POSSerialNumber> Function(String code) serialsHere,
  required Future<List<POSSerialNumber>> Function(String code) askSerials,
}) {
  ScanAnswer? inCopy() => switch (copy(code)) {
    final hit? => _productAnswer(hit.product, hit.unitId, hit.unitFactor),
    null => null,
  };
  ScanAnswer onDevice() {
    final found = inCopy();
    if (found != null) return found;
    final numbers = serialsHere(code);
    return numbers.isEmpty
        ? const ScannedNotOnDevice()
        : ScannedSerial(numbers);
  }

  Future<ScanAnswer> asSerial() async {
    final here = serialsHere(code);
    final numbers = here.isNotEmpty ? here : await askSerials(code);
    return numbers.isEmpty ? const ScannedUnknown() : ScannedSerial(numbers);
  }

  Future<ScanAnswer> askServer() async {
    try {
      final ProductCodeMatch match;
      try {
        match = await askProduct(code);
      } on ApiError catch (error) {
        if (error.status != 404) rethrow;
        return await asSerial();
      }
      return _productAnswer(match.product, match.unitId, match.unitFactor);
    } on TransportException {
      return onDevice();
    } on ApiError catch (error) {
      return ScanFailed(error);
    }
  }

  final answered = Completer<ScanAnswer>();
  void settle(ScanAnswer answer) {
    if (!answered.isCompleted) answered.complete(answer);
  }

  final slow = Timer(_slow, () {
    final found = inCopy();
    if (found != null) settle(found);
  });
  final limit = Timer(_limit, () => settle(onDevice()));
  askServer().then(
    settle,
    onError: (Object error, StackTrace stack) {
      if (!answered.isCompleted) answered.completeError(error, stack);
    },
  );
  return answered.future.whenComplete(() {
    slow.cancel();
    limit.cancel();
  });
}
