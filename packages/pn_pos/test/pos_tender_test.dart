/*
 * Copyright (c) Portalnesia - All Rights Reserved
 * Unauthorized copying of this file, via any medium is strictly prohibited
 * Proprietary and confidential
 * Written by Putu Aditya <aditya@portalnesia.com>
 */

import 'package:pn_pos/src/pos_tender.dart';
import 'package:pn_types/src/pos.dart';
import 'package:test/test.dart';

// Oracle port of `finnesia-monorepo/packages/shared/src/pos/pos-tender.test.ts`.
// Inputs and expectations copied unchanged. 34 cases, plus 1 added below (GIRO).
TenderDraft cash(num amount) =>
    TenderDraft(id: 't1', method: 'CASH', amount: amount);

TenderDraft transfer(num amount, [String id = 't2']) =>
    TenderDraft(id: id, method: 'TRANSFER', amount: amount);

TenderMethodOption option(String code) =>
    TenderMethodOption(code: code, name: code);

/// Unwraps a successful build, failing loudly on the other branch.
///
/// `TenderBuildResult` is a sealed class, so this replaces the `built.tenders!` the
/// TypeScript tests could not have written either — there is no null to assert on.
List<POSTenderDTO> ok(TenderBuildResult r) => switch (r) {
      TenderBuildOk(:final tenders) => tenders,
      TenderBuildFailed(:final problem) =>
        fail('expected tenders, got problem: ${problem.name}'),
    };

/// Unwraps a failed build, failing loudly on the other branch.
TenderProblem failed(TenderBuildResult r) => switch (r) {
      TenderBuildOk(:final tenders) =>
        fail('expected a problem, got ${tenders.length} tender(s)'),
      TenderBuildFailed(:final problem) => problem,
    };

void main() {
  group('isCashTender', () {
    test('treats only cash as cash', () {
      expect(isCashTender('CASH'), isTrue);
      expect(isCashTender('QRIS'), isFalse);
      expect(isCashTender('EDC'), isFalse);
      expect(isCashTender('KOMPLIMEN'), isFalse);
    });

    test('treats a method the company added (its code is a ULID) as non-cash',
        () {
      expect(isCashTender('01JABCDEFGHJKMNPQRSTVWXYZ0'), isFalse);
    });
  });

  group('firstTenderMethod', () {
    test('starts a payment on cash when the till offers it', () {
      expect(
        firstTenderMethod([option('TRANSFER'), option('CASH')]),
        equals('CASH'),
      );
    });

    test('starts on the first listed method when cash is not offered', () {
      expect(
        firstTenderMethod([option('QRIS'), option('TRANSFER')]),
        equals('QRIS'),
      );
    });

    test('falls back to cash for an empty list', () {
      expect(firstTenderMethod(const []), equals('CASH'));
    });
  });

  group('nextTenderMethod', () {
    test('picks the first non-cash method in list order for an added row', () {
      expect(
        nextTenderMethod([option('CASH'), option('01JPM'), option('TRANSFER')]),
        equals('01JPM'),
      );
    });

    test('does not assume Transfer is on the list', () {
      expect(
        nextTenderMethod([option('CASH'), option('QRIS')]),
        equals('QRIS'),
      );
    });

    test('uses the first method when only cash is offered', () {
      expect(nextTenderMethod([option('CASH')]), equals('CASH'));
    });

    test('falls back to cash for an empty list', () {
      expect(nextTenderMethod(const []), equals('CASH'));
    });
  });

  group('buildPOSTenders with an added method', () {
    test(
        'sends the method code unchanged and requires the bill to be paid exactly',
        () {
      const added = TenderDraft(id: 't9', method: '01JPM', amount: 50000);
      expect(
        ok(buildPOSTenders(const [added], 50000)),
        equals(const [POSTenderDTO(method: '01JPM', amount: 50000)]),
      );
      expect(
        failed(buildPOSTenders([added.copyWith(amount: 60000)], 50000)),
        equals(TenderProblem.overpaidNonCash),
      );
    });
  });

  group('hasCashTender', () {
    test('is true when at least one payment is cash', () {
      expect(hasCashTender(const ['TRANSFER', 'CASH']), isTrue);
    });

    test(
        'is false for a pure complimentary sale — no real cash tendered/change to print',
        () {
      expect(hasCashTender(const ['KOMPLIMEN']), isFalse);
    });

    test('is false for a non-cash-only sale (TRANSFER/EDC/QRIS)', () {
      expect(hasCashTender(const ['TRANSFER', 'EDC']), isFalse);
    });

    test('is false for an empty or missing payments list', () {
      expect(hasCashTender(const []), isFalse);
      expect(hasCashTender(null), isFalse);
    });

    // Not in the oracle. The source feeds this function the wire strings from
    // `sales_by_method`, which can carry a GIRO from a shift closed before 2026-09-09 —
    // a method the till no longer offers. GIRO is genuinely not cash, so the answer must
    // be false rather than a throw or a misread.
    test('treats an unknown historical method (GIRO) as not cash', () {
      expect(hasCashTender(const ['GIRO']), isFalse);
      expect(hasCashTender(const ['GIRO', 'CASH']), isTrue);
    });
  });

  group('tenderSummary', () {
    test('reports what is still owed', () {
      expect(
        tenderSummary([cash(30000)], 50000),
        equals(const TenderSummary(paid: 30000, remaining: 20000, change: 0)),
      );
    });

    test('reports change once the bill is covered', () {
      expect(
        tenderSummary([cash(100000)], 75000),
        equals(const TenderSummary(paid: 100000, remaining: 0, change: 25000)),
      );
    });

    // The point of split payment: part card, part cash.
    test('adds up a split tender', () {
      expect(
        tenderSummary([transfer(50000), cash(30000)], 80000),
        equals(const TenderSummary(paid: 80000, remaining: 0, change: 0)),
      );
    });

    test('ignores blank rows the cashier has not filled in yet', () {
      expect(
        tenderSummary([transfer(50000), cash(0)], 80000).remaining,
        equals(30000),
      );
    });
  });

  group('buildPOSTenders', () {
    test('sends one payment per tender row, in the order they were taken', () {
      final built = buildPOSTenders([transfer(50000), cash(30000)], 80000);
      expect(
        ok(built),
        equals(const [
          POSTenderDTO(method: 'TRANSFER', amount: 50000),
          POSTenderDTO(method: 'CASH', amount: 30000),
        ]),
      );
    });

    test('keeps a reference when one was typed', () {
      final built = buildPOSTenders(const [
        TenderDraft(
          id: 't1',
          method: 'TRANSFER',
          amount: 80000,
          reference: 'BCA 8891',
        ),
      ], 80000);
      expect(ok(built).first.reference, equals('BCA 8891'));
    });

    test('refuses a tender that does not cover the bill', () {
      expect(
        failed(buildPOSTenders([cash(30000)], 50000)),
        equals(TenderProblem.insufficient),
      );
    });

    // Change comes out of the drawer. A transfer of more than the bill is not change, it
    // is an unallocated receipt this flow does not create — and the server rejects it, so
    // the button has to know first.
    test('refuses an overpayment that cash cannot cover', () {
      expect(
        failed(buildPOSTenders([transfer(90000)], 80000)),
        equals(TenderProblem.overpaidNonCash),
      );
    });

    test('allows an overpayment as long as the cash part covers the change',
        () {
      expect(
        ok(buildPOSTenders([transfer(50000), cash(50000)], 80000)),
        isNotEmpty,
      );
    });

    test('refuses change larger than the cash taken, even on a split', () {
      // The transfer alone already overshoots the bill, so the drawer would have to hand
      // back more than the cash it took.
      expect(
        failed(buildPOSTenders([transfer(85000), cash(1000)], 80000)),
        equals(TenderProblem.overpaidNonCash),
      );
    });

    test('allows change that the cash part can actually cover on a split', () {
      // Transfer 79.000 + cash 2.000 against an 80.000 bill: 1.000 back out of the 2.000.
      expect(
        ok(buildPOSTenders([transfer(79000), cash(2000)], 80000)),
        isNotEmpty,
      );
    });

    test('drops rows the cashier left at zero', () {
      final built = buildPOSTenders([cash(80000), transfer(0)], 80000);
      expect(ok(built), hasLength(1));
    });

    test('refuses an empty tender', () {
      expect(
        failed(buildPOSTenders(const [], 80000)),
        equals(TenderProblem.insufficient),
      );
    });

    test('refuses a sale with nothing to pay for', () {
      expect(
        failed(buildPOSTenders([cash(0)], 0)),
        equals(TenderProblem.emptyCart),
      );
    });

    // Komplimen is a give-away, not cash in the drawer — it must behave like any other
    // non-cash tender for overpay/change purposes.
    test('accepts a complimentary tender that exactly covers the bill', () {
      final built = buildPOSTenders(const [
        TenderDraft(id: 't1', method: 'KOMPLIMEN', amount: 80000),
      ], 80000);
      expect(
        ok(built),
        equals(const [
          POSTenderDTO(method: 'KOMPLIMEN', amount: 80000),
        ]),
      );
    });

    test('refuses a complimentary overpayment cash cannot cover', () {
      expect(
        failed(
          buildPOSTenders(const [
            TenderDraft(
              id: 't1',
              method: 'KOMPLIMEN',
              amount: 90000,
            ),
          ], 80000),
        ),
        equals(TenderProblem.overpaidNonCash),
      );
    });
  });

  // Shared by the outlet override form and the company-wide POS settings page — both
  // store the same { method: coaId } shape and need identical set/clear behavior.
  group('setTenderMethodAccount', () {
    test('sets the account for a method on an empty map', () {
      expect(
        setTenderMethodAccount(null, 'TRANSFER', 'coa_1'),
        equals({'TRANSFER': 'coa_1'}),
      );
    });

    test('overwrites only the given method, leaving siblings untouched', () {
      const current = {'TRANSFER': 'coa_1', 'EDC': 'coa_2'};
      expect(
        setTenderMethodAccount(current, 'EDC', 'coa_3'),
        equals({'TRANSFER': 'coa_1', 'EDC': 'coa_3'}),
      );
    });

    test(
        'clears the override back to "use company default" when given an empty id',
        () {
      const current = {'TRANSFER': 'coa_1', 'EDC': 'coa_2'};
      expect(
        setTenderMethodAccount(current, 'EDC', ''),
        equals({'TRANSFER': 'coa_1'}),
      );
    });

    test('is a no-op clearing a method that was never set', () {
      expect(
        setTenderMethodAccount(const {'TRANSFER': 'coa_1'}, 'EDC', ''),
        equals({'TRANSFER': 'coa_1'}),
      );
    });
  });

  group('settledTenders', () {
    List<(String, num)> settled(num total, List<(String, num)> rows) => [
          for (final t in settledTenders(
            [for (final (m, a) in rows) POSTenderDTO(method: m, amount: a)],
            total,
          ))
            (t.method, t.amount),
        ];

    test(
        'takes the change off the cash rows in order, as the server books them',
        () {
      expect(settled(40000, [('CASH', 50000)]), [('CASH', 40000)]);
      expect(
        settled(100000, [('QRIS', 60000), ('CASH', 50000)]),
        [('QRIS', 60000), ('CASH', 40000)],
      );
      expect(
        settled(100000, [('CASH', 30000), ('CASH', 80000)]),
        [('CASH', 20000), ('CASH', 80000)],
      );
    });

    test('leaves out a cash row that is given back whole', () {
      expect(
        settled(60000, [('QRIS', 60000), ('CASH', 20000)]),
        [('QRIS', 60000)],
      );
      expect(
        settled(60000, [('CASH', 20000), ('CASH', 60000)]),
        [('CASH', 60000)],
      );
    });

    test('works in ten-thousandths and keeps the other fields', () {
      expect(settled(33333.33335, [('CASH', 50000)]), [('CASH', 33333.3334)]);
      const referred = POSTenderDTO(method: 'QRIS', amount: 5, reference: 'R');
      expect(settledTenders([referred], 5), [referred]);
    });
  });
}
