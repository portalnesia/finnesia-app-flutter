/*
 * Copyright (c) Portalnesia - All Rights Reserved
 * Unauthorized copying of this file, via any medium is strictly prohibited
 * Proprietary and confidential
 * Written by Putu Aditya <aditya@portalnesia.com>
 */

import 'package:pn_pos/src/pos_method_label.dart';
import 'package:pos/l10n/app_localizations.dart';

/// What a payment method is called on screen and on paper: [posMethodLabel] with this app's
/// words for the built-in codes.
///
/// [code] is the method as recorded, [name] what the server resolved for that row
/// (`method_name`, `method_names[code]`), and [knownNames] the till's last loaded list, which
/// names a method the company added on a sale the server has not named yet. A code nothing
/// names is printed as it is, never lost.
String tenderMethodLabel(
  L10n l10n,
  String code, {
  String? name,
  Map<String, String> knownNames = const {},
}) => posMethodLabel(
  code,
  name,
  builtinLabel: (c) => builtinTenderMethodLabel(l10n, c),
  knownNames: knownNames,
);

/// This app's word for a built-in code; any other code as it is.
String builtinTenderMethodLabel(L10n l10n, String code) => switch (code) {
  'CASH' => l10n.posTenderMethodCASH,
  'TRANSFER' => l10n.posTenderMethodTRANSFER,
  'EDC' => l10n.posTenderMethodEDC,
  'QRIS' => l10n.posTenderMethodQRIS,
  'GIRO' => l10n.posTenderMethodGIRO,
  'KOMPLIMEN' => l10n.posTenderMethodKOMPLIMEN,
  _ => code,
};
