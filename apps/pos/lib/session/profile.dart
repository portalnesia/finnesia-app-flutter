/*
 * Copyright (c) Portalnesia - All Rights Reserved
 * Unauthorized copying of this file, via any medium is strictly prohibited
 * Proprietary and confidential
 * Written by Putu Aditya <aditya@portalnesia.com>
 */

import 'package:pn_types/src/api/client.dart';
import 'package:pn_types/src/api/endpoints/auth.dart';
import 'package:pn_types/src/session.dart';

/// A trimmed, non-empty string, or nothing at all.
///
/// `users.name` is NOT NULL but not non-empty, so a profile provisioned from an OIDC account can
/// arrive as `""`. Stored as-is, every display site's `name || email` check treats it as present
/// and shows a blank where the email should have been.
String? trimmedText(Object? value) {
  if (value is! String) return null;
  final trimmed = value.trim();
  return trimmed.isEmpty ? null : trimmed;
}

/// The cashier as the server sends a user (the login, the poll, `/api/auth/me`), or null when
/// the payload is not one.
///
/// Email as well as name: the backend's user always carries one, and the Menu has to be able to
/// say which cashier is signed in even when the profile has no name. The photo is the OIDC
/// `picture` claim, sent only when the account has one.
SessionUser? readSessionUser(Object? value) {
  if (value is! Map<String, dynamic>) return null;
  final id = value['id'];
  if (id is! String) return null;
  return SessionUser(
    id: id,
    name: trimmedText(value['name']),
    email: trimmedText(value['email']),
    picture: trimmedText(value['picture']),
  );
}

/// The signed-in cashier's profile as the server has it now, or null when the answer names
/// nobody. A failed read is thrown, for the caller to report or to swallow.
Future<SessionUser?> fetchProfile(ApiClient client) async {
  final data = await AuthApi.me(client);
  if (data is! Map<String, dynamic>) return null;
  final user = readSessionUser(data['user']);
  if (user == null || user.id.isEmpty) return null;
  return user;
}
