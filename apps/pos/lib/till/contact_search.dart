/*
 * Copyright (c) Portalnesia - All Rights Reserved
 * Unauthorized copying of this file, via any medium is strictly prohibited
 * Proprietary and confidential
 * Written by Putu Aditya <aditya@portalnesia.com>
 */

import 'package:pn_pos/src/pos_till_cache.dart';
import 'package:pn_types/src/api/client.dart';
import 'package:pn_types/src/api/endpoints/master.dart';
import 'package:pn_types/src/api/transport.dart';
import 'package:pn_types/src/master_data.dart';

/// One page of a contact picker search: the server's page for [type], or [cached] searched
/// here when the server cannot be reached.
///
/// Shared by the customer picker and the salesperson picker, which differ only in [type]
/// (`patterns.md` §2.1): one behaviour, one fallback, no second copy to drift. A server error
/// is thrown as before — it is an answer, and the picker shows it. Only a transport failure
/// falls back, and only when a cache was kept: [cached] null means nothing was kept, so the
/// failure is thrown for the caller to show. When the fallback answers, `fellBack` carries the
/// transport error so the caller can still report the page as stale rather than fresh.
/// `nextCursor` is the server's next page, null when this was the last.
Future<
  ({List<Contact> contacts, String? nextCursor, TransportException? fellBack})
>
searchContacts(
  ApiClient api, {
  required ContactType type,
  required String query,
  required List<Contact>? cached,
}) async {
  try {
    final page = await MasterApi.contactsList(
      api,
      query: {
        'type': type.wire,
        'page_size': 50,
        // An empty `q` would be a LIKE on nothing.
        if (query.isNotEmpty) 'q': query,
      },
    );
    return (contacts: page.items, nextCursor: page.nextCursor, fellBack: null);
  } on TransportException catch (error) {
    if (cached == null) rethrow;
    return (
      contacts: filterCachedContacts(cached, query),
      nextCursor: null,
      fellBack: error,
    );
  }
}
