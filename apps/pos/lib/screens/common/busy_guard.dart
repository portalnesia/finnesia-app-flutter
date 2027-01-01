/*
 * Copyright (c) Portalnesia - All Rights Reserved
 * Unauthorized copying of this file, via any medium is strictly prohibited
 * Proprietary and confidential
 * Written by Putu Aditya <aditya@portalnesia.com>
 */

import 'package:flutter/material.dart';

/// Holds a form still while [busy]: nothing in it can be pressed, and it cannot be closed, so what
/// is on screen stays what was sent until the answer is in.
///
/// Touch only. A text field keeps taking a keyboard, so it is given `enabled` as well.
class BusyGuard extends StatelessWidget {
  const BusyGuard({super.key, required this.busy, required this.child});

  final bool busy;
  final Widget child;

  @override
  Widget build(BuildContext context) => PopScope<Object?>(
    canPop: !busy,
    // A sheet dragged down closes without asking PopScope, so the drag is taken here.
    child: GestureDetector(
      onVerticalDragUpdate: busy ? (_) {} : null,
      child: AbsorbPointer(absorbing: busy, child: child),
    ),
  );
}
