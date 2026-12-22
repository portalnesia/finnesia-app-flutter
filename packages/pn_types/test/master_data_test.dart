/*
 * Copyright (c) Portalnesia - All Rights Reserved
 * Unauthorized copying of this file, via any medium is strictly prohibited
 * Proprietary and confidential
 * Written by Putu Aditya <aditya@portalnesia.com>
 */

import 'dart:convert';

import 'package:pn_types/src/master_data.dart';
import 'package:test/test.dart';

Map<String, dynamic> obj(String json) =>
    jsonDecode(json) as Map<String, dynamic>;

void main() {
  group('Contact', () {
    test('reads the price and discount categories and the default discount', () {
      final c = Contact.fromJson(
        obj(
          '{"id":"c1","name":"Budi","price_category_id":"vip","discount_category_id":null,'
          '"default_discount_formula":"10"}',
        ),
      );
      expect(c.priceCategoryId, 'vip');
      expect(c.discountCategoryId, isNull);
      expect(c.defaultDiscountFormula, '10');
    });

    test('reads the fields the customer picker shows', () {
      final c = Contact.fromJson(
        obj(
          '{"id":"c1","name":"Budi","type":"CUSTOMER","phone":"0812","email":"b@x.id"}',
        ),
      );

      expect(c.id, 'c1');
      expect(c.name, 'Budi');
      expect(c.type, ContactType.customer);
      expect(c.phone, '0812');
      expect(c.email, 'b@x.id');
    });

    test('reads a null field as null, not as an error', () {
      // The source declares these `string | null`: the API sends an explicit null.
      final c = Contact.fromJson(
        obj(
          '{"id":"c1","name":"Budi","type":"CUSTOMER","phone":null,"company_name":null}',
        ),
      );

      expect(c.phone, isNull);
      expect(c.companyName, isNull);
    });

    test('reads the wire type, not the Dart name', () {
      ContactType type(String wire) =>
          Contact.fromJson(obj('{"id":"c","name":"n","type":"$wire"}')).type!;

      expect(type('CUSTOMER'), ContactType.customer);
      expect(type('SUPPLIER'), ContactType.supplier);
      expect(type('SALES'), ContactType.sales);
    });

    test('reads a type this build does not know as null', () {
      expect(
        Contact.fromJson(obj('{"id":"c","name":"n","type":"PARTNER"}')).type,
        isNull,
      );
    });

    test('reads the code and the identity fields, null or absent as null', () {
      final c = Contact.fromJson(
        obj(
          '{"id":"c1","name":"Budi","code":"P-001","birth_date":"1990-05-17",'
          '"gender":"male","identity_number":"5201"}',
        ),
      );
      expect(c.code, 'P-001');
      expect(c.birthDate, '1990-05-17');
      expect(c.gender, 'male');
      expect(c.identityNumber, '5201');

      for (final json in [
        '{"id":"c1","name":"Budi"}',
        '{"id":"c1","name":"Budi","code":null,"birth_date":null,"gender":null,'
            '"identity_number":null}',
      ]) {
        final none = Contact.fromJson(obj(json));
        expect(none.code, isNull);
        expect(none.birthDate, isNull);
        expect(none.gender, isNull);
        expect(none.identityNumber, isNull);
      }
    });

    test('is_active absent reads as true, false as false', () {
      expect(Contact.fromJson(obj('{"id":"c","name":"n"}')).isActive, isTrue);
      expect(
        Contact.fromJson(
          obj('{"id":"c","name":"n","is_active":false}'),
        ).isActive,
        isFalse,
      );
    });
  });

  // Replaces `CreateContactDTO`: the till now adds a customer through `POST /pos/customers`
  // (`POSQuickCustomerDTO` in `pos.dart`), which `pos.quick_create` reaches.
  group('Unit', () {
    test('reads the name and symbol the unit picker labels with', () {
      final u = Unit.fromJson(
        obj(
          '{"id":"u1","company_id":"co1","name":"Pieces","symbol":"PCS",'
          '"conversion_ratio":1,"is_base":true,"base_unit_id":null}',
        ),
      );

      expect(u.id, 'u1');
      expect(u.name, 'Pieces');
      expect(u.symbol, 'PCS');
    });

    test('refuses a unit without a symbol rather than inventing one', () {
      expect(
        () => Unit.fromJson(obj('{"id":"u1","name":"Pieces"}')),
        throwsA(isA<TypeError>()),
      );
    });
  });

  group('PaymentMethod', () {
    test('reads the fields the till builds its buttons from, and ignores the '
        'accounts', () {
      final m = PaymentMethod.fromJson(
        obj(
          '{"id":"01JPM","company_id":"co1","code":"01JPM","is_builtin":false,'
          '"name":"Dompet Toko","account_id":"a1",'
          '"account":{"id":"a1","code":"1-1100","name":"Kas"},'
          '"effective_account":null,"show_in_pos":true,"show_in_backoffice":false,'
          '"is_active":true,"sort_order":7,"created_at":"2026-12-12T00:00:00Z"}',
        ),
      );

      expect(m.id, '01JPM');
      expect(m.code, '01JPM');
      expect(m.name, 'Dompet Toko');
      expect(m.isBuiltin, isFalse);
      expect(m.showInPos, isTrue);
      expect(m.isActive, isTrue);
      expect(m.sortOrder, 7);
    });

    // The list endpoint already filters for the till; a row that leaves a flag out or sends
    // it as null still reads, as an active method shown on the till, ordered first.
    test('tolerates missing or null flags and order', () {
      final m = PaymentMethod.fromJson(
        obj(
          '{"id":"m1","code":"CASH","name":"Tunai","is_builtin":null,'
          '"show_in_pos":null,"sort_order":null}',
        ),
      );

      expect(m.isBuiltin, isFalse);
      expect(m.showInPos, isTrue);
      expect(m.isActive, isTrue);
      expect(m.sortOrder, 0);
    });

    test('refuses a method without a code rather than inventing one', () {
      expect(
        () => PaymentMethod.fromJson(obj('{"id":"m1","name":"Tunai"}')),
        throwsA(isA<TypeError>()),
      );
    });
  });

  group('ChartOfAccount', () {
    test('reads the code and the name the account picker labels with', () {
      final a = ChartOfAccount.fromJson(
        obj(
          '{"id":"a1","code":"1-1100","name":"Kas Kecil","type":"ASSET","is_active":true}',
        ),
      );

      expect(a.id, 'a1');
      expect(a.code, '1-1100');
      expect(a.name, 'Kas Kecil');
    });
  });
}
