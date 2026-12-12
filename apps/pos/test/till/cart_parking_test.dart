/*
 * Copyright (c) Portalnesia - All Rights Reserved
 * Unauthorized copying of this file, via any medium is strictly prohibited
 * Proprietary and confidential
 * Written by Putu Aditya <aditya@portalnesia.com>
 */

import 'package:flutter_test/flutter_test.dart';
import 'package:pos/till/cart_parking.dart';

// The way the shift gate asks the till to park its basket before sending the cashier to the
// shift screen, when the shift turned out to be closed on another device.

void main() {
  test('with no till open, there is nothing to park', () async {
    final parking = CartParking();

    expect(await parking.park(), CartParkOutcome.noTill);
  });

  test('asks the till that is open, and answers what it did', () async {
    final parking = CartParking();
    var runs = 0;
    Future<CartParkOutcome> run() async {
      runs++;
      return CartParkOutcome.held;
    }

    parking.attach(run);

    expect(await parking.park(), CartParkOutcome.held);
    expect(runs, 1);
  });

  test('a till that went away is not asked', () async {
    final parking = CartParking();
    Future<CartParkOutcome> run() async => CartParkOutcome.held;
    parking
      ..attach(run)
      ..detach(run);

    expect(await parking.park(), CartParkOutcome.noTill);
  });

  test('an older till going away leaves the newer one attached', () async {
    final parking = CartParking();
    Future<CartParkOutcome> older() async => CartParkOutcome.nothingToPark;
    Future<CartParkOutcome> newer() async => CartParkOutcome.held;
    parking
      ..attach(older)
      ..attach(newer)
      ..detach(older);

    expect(await parking.park(), CartParkOutcome.held);
  });
}
