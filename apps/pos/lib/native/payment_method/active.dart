/*
 * Copyright (c) Portalnesia - All Rights Reserved
 * Unauthorized copying of this file, via any medium is strictly prohibited
 * Proprietary and confidential
 * Written by Putu Aditya <aditya@portalnesia.com>
 */

import 'package:pn_pos/src/pos_payment_method_cache.dart';
import 'package:pos/native/db/active.dart';
import 'package:pos/native/payment_method/payment_method_cache_sqlite.dart';

/// Where the till's last loaded payment methods live: the app's SQLite database.
PaymentMethodCacheStore get paymentMethodCacheStore => _paymentMethodCacheStore;
PaymentMethodCacheStore _paymentMethodCacheStore =
    SqlitePaymentMethodCacheStore(openAppDbOnce);

/// Replaces the implementation. Called by a test with a fake; not by the app
/// (`.claude/rules/native-ports.md` §2.4).
void setPaymentMethodCacheStore(PaymentMethodCacheStore impl) =>
    _paymentMethodCacheStore = impl;
