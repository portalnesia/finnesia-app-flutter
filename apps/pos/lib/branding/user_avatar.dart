/*
 * Copyright (c) Portalnesia - All Rights Reserved
 * Unauthorized copying of this file, via any medium is strictly prohibited
 * Proprietary and confidential
 * Written by Putu Aditya <aditya@portalnesia.com>
 */

import 'package:flutter/material.dart';
import 'package:pn_types/src/file_ref.dart';
import 'package:pos/app/app_scope.dart';

/// Who is signed in at this tablet, as a 40x40 circle at the end of the header.
///
/// The cashier's photo, or the first letter of their name when there is no photo or it does not
/// load: the web's user menu (`user-menu.tsx`) draws the same, so a cashier who uses both sees
/// themselves the same way. On every screen opened after login, not on some of them.
///
/// The circle is fixed rather than fitted, because [PnTouch.primary] sizes the bar and a header
/// that grows with a photo's aspect ratio moves the whole screen's chrome.
class UserAvatar extends StatelessWidget {
  const UserAvatar({super.key});

  /// `PnTouch.primary` is 48; the circle is a touch smaller so the bar's height is not driven by
  /// it and the bar keeps the padding it was drawn with.
  static const size = 40.0;

  @override
  Widget build(BuildContext context) {
    final session = AppScope.of(context).session.current;
    final user = session?.user;
    // Nobody signed in: an empty slot beats a placeholder that claims someone.
    if (user == null) return const SizedBox.shrink();

    final name = user.name ?? '';
    final fallback = CircleAvatar(child: Text(_initial(name)));
    // Through the same resolver as a product photo: a path is loaded from the paired server, and
    // anything that is not a web address is not loaded at all.
    final picture = user.picture;
    final url = picture == null
        ? null
        : resolveServerMedia(picture, session?.baseUrl)?.toString();

    return Semantics(
      label: name.isEmpty ? null : name,
      image: true,
      excludeSemantics: true,
      child: SizedBox(
        width: size,
        height: size,
        child: url == null
            ? fallback
            : ClipOval(
                child: Image.network(
                  url,
                  width: size,
                  height: size,
                  // Cover, not contain: a face fills its circle and loses its edges.
                  fit: BoxFit.cover,
                  // The same circle with the same letter, so a photo that fails to fetch leaves
                  // the header the size it was.
                  errorBuilder: (_, _, _) => fallback,
                ),
              ),
      ),
    );
  }

  /// The first letter of the name, upper case; `U` (user) when there is no name, as the web
  /// does.
  static String _initial(String name) {
    final trimmed = name.trim();
    if (trimmed.isEmpty) return 'U';
    return String.fromCharCode(trimmed.runes.first).toUpperCase();
  }
}
