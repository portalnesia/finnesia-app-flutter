/*
 * Copyright (c) Portalnesia - All Rights Reserved
 * Unauthorized copying of this file, via any medium is strictly prohibited
 * Proprietary and confidential
 * Written by Putu Aditya <aditya@portalnesia.com>
 */

import '../../category.dart';
import '../../master_data.dart';
import '../../pos_serial.dart';
import '../endpoint.dart';
import '../parsers.dart';

/// `finnesia-monorepo/packages/shared/src/api/all-endpoints/master.ts`
abstract final class MasterApi {
  static final categoriesList = ReadEndpoint<List<Category>>(
    '/api/v1/master/categories',
    parseList(Category.fromJson),
  );

  static final coaList = ReadEndpoint<List<ChartOfAccount>>(
    '/api/v1/master/coa',
    parseList(ChartOfAccount.fromJson),
  );

  static final contactsList = ReadEndpoint<List<Contact>>(
    '/api/v1/master/contacts',
    parseList(Contact.fromJson),
  );

  static final contactsGet = ReadEndpointP<ById, Contact>(
    (p) => '/api/v1/master/contacts/${Uri.encodeComponent(p.id)}',
    parseObject(Contact.fromJson),
  );

  // Read by the quick-add product form: once with `q=PCS` to find the company's own PCS, and
  // once for the picker's page.
  static final unitsList = ReadEndpoint<List<Unit>>(
    '/api/v1/master/units',
    parseList(Unit.fromJson),
  );

  // The till's payment buttons. Open to every active member, one page of at most 50; the till
  // asks with `show_in=pos&active_only=true`.
  static final paymentMethodsList = ReadEndpoint<List<PaymentMethod>>(
    '/api/v1/master/payment-methods',
    parseList(PaymentMethod.fromJson),
  );

  // Open to every active member. The till reads one setting of it,
  // `restriction.serial_number.required` (a sale must carry all its numbers).
  static final preferences = ReadEndpoint<CompanyPreference>(
    '/api/v1/master/preferences',
    parseObject(CompanyPreference.fromJson),
  );
}
