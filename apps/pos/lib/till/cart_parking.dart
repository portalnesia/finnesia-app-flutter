/*
 * Copyright (c) Portalnesia - All Rights Reserved
 * Unauthorized copying of this file, via any medium is strictly prohibited
 * Proprietary and confidential
 * Written by Putu Aditya <aditya@portalnesia.com>
 */

/// What parking the till's basket came to, before the cashier is sent to the shift screen.
enum CartParkOutcome {
  /// Kept as a held basket, to be resumed once a shift is open again.
  held,

  /// The basket was empty: nothing to keep.
  nothingToPark,

  /// The store did not keep it.
  notStored,

  /// A sale was on its way to the server. Its basket is not parked: the sale is recorded or
  /// queued, and a held copy of it could be sold a second time.
  paying,

  /// No till was open.
  noTill,
}

/// A till screen's way of parking its basket.
typedef CartParkRun = Future<CartParkOutcome> Function();

/// How the shift gate asks the till to park its basket when the shift it sells into turned out to
/// be closed on another device, before the till gives way to the shift screen.
///
/// The work is the till screen's ([attach]), because it owns the basket; the gate, above it, only
/// knows when. The same shape as `TillRefresh`.
class CartParking {
  CartParkRun? _run;

  /// A till screen came up.
  void attach(CartParkRun run) => _run = run;

  /// The till screen [run] belongs to is going. A newer screen's stays.
  void detach(CartParkRun run) {
    if (_run == run) _run = null;
  }

  /// Parks the open till's basket, or answers [CartParkOutcome.noTill].
  Future<CartParkOutcome> park() async {
    final run = _run;
    if (run == null) return CartParkOutcome.noTill;
    return run();
  }
}
