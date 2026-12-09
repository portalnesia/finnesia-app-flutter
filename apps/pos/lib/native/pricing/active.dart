/*
 * Copyright (c) Portalnesia - All Rights Reserved
 * Unauthorized copying of this file, via any medium is strictly prohibited
 * Proprietary and confidential
 * Written by Putu Aditya <aditya@portalnesia.com>
 */

import 'package:pn_pos/src/pos_pricing_cache.dart';
import 'package:pos/native/db/active.dart';
import 'package:pos/native/pricing/pricing_cache_sqlite.dart';

/// Where the synced promotions and price adjustments live: the app's SQLite database.
PricingCacheStore get pricingCacheStore => _pricingCacheStore;
PricingCacheStore _pricingCacheStore = SqlitePricingCacheStore(openAppDbOnce);

/// Replaces the implementation. Called by a test with a fake; not by the app
/// (`.claude/rules/native-ports.md` §2.4).
void setPricingCacheStore(PricingCacheStore impl) => _pricingCacheStore = impl;
