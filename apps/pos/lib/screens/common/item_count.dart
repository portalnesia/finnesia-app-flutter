/*
 * Copyright (c) Portalnesia - All Rights Reserved
 * Unauthorized copying of this file, via any medium is strictly prohibited
 * Proprietary and confidential
 * Written by Putu Aditya <aditya@portalnesia.com>
 */

import 'package:pos/l10n/app_localizations.dart';
import 'package:pos/screens/common/serial_warnings.dart' show formatSerialCount;

/// "3 item", and "1,5 item" for a basket with a fraction of a unit a worker billed.
String itemCountText(L10n l10n, num count) => count == count.truncate()
    ? l10n.tillItemCount(count.toInt())
    : l10n.tillItemCountDecimal(formatSerialCount(count));
