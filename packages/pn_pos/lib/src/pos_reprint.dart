/*
 * Copyright (c) Portalnesia - All Rights Reserved
 * Unauthorized copying of this file, via any medium is strictly prohibited
 * Proprietary and confidential
 * Written by Putu Aditya <aditya@portalnesia.com>
 */

import 'permissions.dart';

/// Printing the receipt of a recorded sale again.
///
/// Ported from `reprintAllowed` in `apps/web/src/components/pos/pos-print-controls.tsx`
/// (finnesia-monorepo). The first print, right after checkout, needs nothing; any print after
/// that needs this code. The server cannot hold it back, because the receipt is drawn on the
/// device, so the till is where it is enforced.
const receiptReprintPermission = 'pos.sale.reprint';

/// Whether a recorded sale's receipt may be printed again.
bool canReprintReceipt(Permissions permissions) =>
    permissions.can(receiptReprintPermission);
