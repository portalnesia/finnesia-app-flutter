/*
 * Copyright (c) Portalnesia - All Rights Reserved
 * Unauthorized copying of this file, via any medium is strictly prohibited
 * Proprietary and confidential
 * Written by Putu Aditya <aditya@portalnesia.com>
 */

import 'package:flutter/material.dart';
import 'package:pn_types/src/native/preferences_port.dart';
import 'package:pos/preferences/enum_preference.dart';

/// The interface languages. The [name] is what is stored and what the API receives as
/// `Accept-Language`, so a name is never changed once a build has written it.
enum AppLanguage {
  id,
  en;

  Locale get locale => Locale(name);
}

/// Indonesian unless the cashier picks another (owner decision D9).
EnumPreference<AppLanguage> languagePreference(PreferencesPort port) =>
    EnumPreference(
      port: port,
      key: 'language',
      values: AppLanguage.values,
      fallback: AppLanguage.id,
    );

/// The system's choice until the cashier makes their own (README §2.1).
EnumPreference<ThemeMode> themePreference(PreferencesPort port) =>
    EnumPreference(
      port: port,
      key: 'theme',
      values: ThemeMode.values,
      fallback: ThemeMode.system,
    );

/// How the catalogue is drawn: a grid of cards, or one row per product. The key is the web
/// till's (`pos_product_view`), so a device that already carries the web choice keeps it.
enum ProductViewMode { grid, list }

/// The grid until the cashier picks the list.
EnumPreference<ProductViewMode> productViewPreference(PreferencesPort port) =>
    EnumPreference(
      port: port,
      key: 'pos_product_view',
      values: ProductViewMode.values,
      fallback: ProductViewMode.grid,
    );
