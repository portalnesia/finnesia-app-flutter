/*
 * Copyright (c) Portalnesia - All Rights Reserved
 * Unauthorized copying of this file, via any medium is strictly prohibited
 * Proprietary and confidential
 * Written by Putu Aditya <aditya@portalnesia.com>
 */

import 'package:pn_types/src/native/printer_fake.dart';
import 'package:pn_types/src/native/printer_port.dart';

/// The start of what a cashier reads when a print does not come out, by what went wrong. The two
/// send them to different places: the printer they cannot reach, or the one that stopped halfway.
const printFailureSentences = {
  (PrinterOp.connect, PrinterFailure.notConnected):
      'Tidak bisa tersambung ke printer.',
  (PrinterOp.write, PrinterFailure.printFailed):
      'Cetakan gagal terkirim utuh ke printer.',
};
