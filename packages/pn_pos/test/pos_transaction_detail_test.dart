/*
 * Copyright (c) Portalnesia - All Rights Reserved
 * Unauthorized copying of this file, via any medium is strictly prohibited
 * Proprietary and confidential
 * Written by Putu Aditya <aditya@portalnesia.com>
 */

import 'package:pn_pos/src/pos_promotion.dart';
import 'package:pn_pos/src/pos_transaction_detail.dart';
import 'package:pn_types/src/master_data.dart';
import 'package:pn_types/src/pos.dart';
import 'package:pn_types/src/pos_promotion.dart';
import 'package:test/test.dart';

// Written new: there is no module to port and no `.test.ts` to be an oracle. The behaviours
// are the ones that decide what the server is sent and what the cashier is shown.
//
// The empty case is the one that matters: an optional field sent as `''` is a customer that
// does not exist, and the checkout is refused **after** the money is taken.

const _budi = TransactionDetail(customerId: 'c1', customerName: 'Budi');

void main() {
  group('a detail nobody has filled in', () {
    test('has no customer, no memo, no table and no queue', () {
      const detail = TransactionDetail.empty;

      expect(detail.customerId, isEmpty);
      expect(detail.customerName, isNull);
      expect(detail.customerMemo, isEmpty);
      expect(detail.tableNumber, isEmpty);
      expect(detail.queueNumber, isEmpty);
    });

    test("is what a fresh transaction starts from", () {
      // `EMPTY_TRANSACTION_DETAIL` in the source, and what `resetCart` writes back.
      expect(TransactionDetail.empty, const TransactionDetail());
    });

    test('shows none of its four fields', () {
      const detail = TransactionDetail.empty;

      expect(detail.shownCustomerName, isNull);
      expect(detail.shownTableNumber, isNull);
      expect(detail.shownQueueNumber, isNull);
      expect(detail.shownMemo, isNull);
      expect(detail.hasAnything, isFalse);
    });
  });

  group('picking a customer', () {
    test('carries the name as well as the id', () {
      final detail = TransactionDetail.empty.withCustomerOf(_budi);

      expect(detail.customerId, 'c1');
      expect(detail.customerName, 'Budi');
    });

    test('an unknown id leaves no name behind', () {
      // The picker offers a free-text "create this customer" option, and the source clears the
      // name when the id it sends matches nothing in the list it holds.
      final detail = _budi.withCustomerOf(
        const TransactionDetail(customerId: 'gone'),
      );

      expect(detail.customerId, 'gone');
      expect(detail.customerName, isNull);
    });

    test('replacing a customer does not keep the old name', () {
      final detail = _budi.withCustomerOf(
        const TransactionDetail(customerId: 'c2', customerName: 'Siti'),
      );

      expect(detail.customerId, 'c2');
      expect(detail.customerName, 'Siti');
    });

    test('replacing a priced customer leaves none of the old pricing behind',
        () {
      // Siti's pricing is not known here: the sale must price as Umum, never as Budi's
      // wholesale category under Siti's name.
      const pricedBudi = TransactionDetail(
        customerId: 'c1',
        customerName: 'Budi',
        customerPriceCategoryId: 'grosir',
        customerDiscountCategoryId: 'member',
        customerDiscountFormula: '5',
      );

      final detail = pricedBudi.withCustomerOf(
        const TransactionDetail(customerId: 'c2', customerName: 'Siti'),
      );

      expect(detail.customerPriceCategoryId, '');
      expect(detail.customerDiscountCategoryId, '');
      expect(detail.customerDiscountFormula, isNull);
    });

    test('clearing the customer clears the name with it', () {
      final detail = _budi.withCustomerOf(TransactionDetail.empty);

      expect(detail.customerId, isEmpty);
      expect(detail.customerName, isNull);
    });

    test('picking somebody new keeps the rest of the detail', () {
      const detail = TransactionDetail(
        customerId: 'c1',
        customerName: 'Budi',
        tableNumber: '12',
        customerMemo: 'tanpa gula',
      );

      final next = detail.withCustomerOf(
        const TransactionDetail(customerId: 'c2', customerName: 'Siti'),
      );

      expect(next.tableNumber, '12');
      expect(next.customerMemo, 'tanpa gula');
    });
  });

  group('a customer whose name is not known yet', () {
    test('still counts as a customer, so the row says so', () {
      // No path in the till produces this today: the picker always sends the name it has. The
      // rule is kept because it is the source's, and because the held-basket path in C7 is what
      // produces it (held orders store ids, and the source resolves the name back from the
      // picker's list). Collapsing the rule now is the change C7 would have to undo.
      const detail = TransactionDetail(customerId: 'c1');

      expect(detail.shownCustomerName, '');
      expect(detail.hasAnything, isTrue);
    });
  });

  group('what the summary row has to show', () {
    test('does not trim what the cashier typed', () {
      // The source tests `detail.tableNumber &&` and never trims: a table number of spaces is
      // truthy in JavaScript, so the row prints them. Trimming here would be a divergence the
      // source does not have. `buildCheckoutPayload` is where trimming belongs, and that is a
      // different rule (what the server is sent).
      const detail = TransactionDetail(tableNumber: '   ');

      expect(detail.shownTableNumber, '   ');
    });

    test('shows the table, the queue and the memo when they are filled in', () {
      const detail = TransactionDetail(
        customerMemo: 'tanpa gula',
        tableNumber: '12',
        queueNumber: '45',
      );

      expect(detail.shownCustomerName, isNull);
      expect(detail.shownTableNumber, '12');
      expect(detail.shownQueueNumber, '45');
      expect(detail.shownMemo, 'tanpa gula');
      expect(detail.hasAnything, isTrue);
    });

    test('counts a memo on its own as something to show', () {
      expect(
        const TransactionDetail(customerMemo: 'tanpa gula').hasAnything,
        isTrue,
      );
    });
  });

  group('where the note goes', () {
    // The owner's rule (2026-09-21): the note is folded into the customer's parentheses for the
    // company's **default** customer, and stands on its own for any other. The default is a
    // shared walk-in record, so the note is what tells one of its sales from another; a customer
    // the cashier picked by name is already identified by that name.
    //
    // The note is never printed twice and never dropped, whatever the combination.

    test('a picked customer keeps the note on its own row', () {
      const detail = TransactionDetail(
        customerId: 'c1',
        customerName: 'Budi',
        customerMemo: 'meja 4',
      );

      expect(detail.summaryTexts(isDefaultCustomer: false), (
        customer: 'Budi',
        memo: 'meja 4',
      ));
    });

    test('the default customer carries the note in parentheses', () {
      const detail = TransactionDetail(
        customerId: 'c1',
        customerName: 'UMUM',
        customerMemo: 'meja 4',
      );

      expect(detail.summaryTexts(isDefaultCustomer: true), (
        customer: 'UMUM (meja 4)',
        memo: null,
      ));
    });

    test('the default customer with no note is just the name', () {
      const detail = TransactionDetail(customerId: 'c1', customerName: 'UMUM');

      expect(detail.summaryTexts(isDefaultCustomer: true), (
        customer: 'UMUM',
        memo: null,
      ));
    });

    test('a note with nobody attached keeps its own row', () {
      // There is no customer to fold it into, so folding it would drop it.
      const detail = TransactionDetail(customerMemo: 'meja 4');

      expect(detail.summaryTexts(isDefaultCustomer: true), (
        customer: null,
        memo: 'meja 4',
      ));
    });

    test('nothing filled in says nothing', () {
      expect(TransactionDetail.empty.summaryTexts(isDefaultCustomer: true), (
        customer: null,
        memo: null,
      ));
      expect(TransactionDetail.empty.summaryTexts(isDefaultCustomer: false), (
        customer: null,
        memo: null,
      ));
    });

    test('a customer whose name is unknown keeps the note on its own row', () {
      // `customerName` null means the name is not known yet; folding would print "(meja 4)" as
      // if the note were the customer.
      const detail =
          TransactionDetail(customerId: 'c1', customerMemo: 'meja 4');

      expect(detail.summaryTexts(isDefaultCustomer: true), (
        customer: '',
        memo: 'meja 4',
      ));
    });

    test('the note is not trimmed on its way into the parentheses', () {
      const detail = TransactionDetail(
        customerId: 'c1',
        customerName: 'UMUM',
        customerMemo: '  meja 4  ',
      );

      expect(
        detail.summaryTexts(isDefaultCustomer: true).customer,
        'UMUM (  meja 4  )',
      );
    });
  });

  group('equality', () {
    test('two details with the same fields are the same detail', () {
      expect(_budi,
          const TransactionDetail(customerId: 'c1', customerName: 'Budi'));
    });

    test('a changed field makes a different detail', () {
      expect(_budi, isNot(_budi.copyWith(tableNumber: '12')));
    });
  });

  group('customer pricing', () {
    const contact = Contact(
      id: 'c1',
      name: 'Toko Maju',
      priceCategoryId: 'grosir',
      discountCategoryId: 'member',
      defaultDiscountFormula: '5',
    );

    test(
        'a customer read from a contact carries its price and discount categories',
        () {
      final detail = TransactionDetail.fromContact(contact);
      expect(detail.customerId, 'c1');
      expect(detail.customerName, 'Toko Maju');
      final pricing = detail.pricingCustomer;
      expect(pricing.priceCategoryId, 'grosir');
      expect(pricing.discountCategoryId, 'member');
      expect(pricing.defaultDiscountFormula, '5');
    });

    test(
        'picking another customer takes the categories of that one, and clearing takes them off',
        () {
      final picked = TransactionDetail.empty.withCustomerOf(
        TransactionDetail.fromContact(contact),
      );
      expect(picked.pricingCustomer.priceCategoryId, 'grosir');
      final cleared = picked.withCustomerOf(TransactionDetail.empty);
      expect(cleared.customerId, '');
      expect(cleared.pricingCustomer.priceCategoryId, '');
      expect(cleared.pricingCustomer.defaultDiscountFormula, isNull);
    });

    test('a walk-in sale prices as Umum', () {
      expect(TransactionDetail.empty.pricingCustomer.priceCategoryId, '');
      expect(TransactionDetail.empty.pricingCustomer.discountCategoryId, '');
    });
  });

  // Port of the logic cases of `apps/web/src/lib/pos-transaction-detail.test.ts` "the sale
  // channel". Its two source-guard tests read the web page's text; the till's wiring is locked by
  // the controller and screen tests instead.
  group('the sale channel', () {
    const channels = [
      POSSalesChannelItem(id: 'ch_langsung', name: 'Langsung', isSystem: true),
      POSSalesChannelItem(id: 'ch_gofood', name: 'GoFood'),
    ];
    const pricing = CartPricing(
      generalCategoryId: 'sc_umum',
      categoryNames: {},
      priceRows: [],
      discountRows: [],
      salesChannels: channels,
      channelNames: {
        'ch_langsung': 'Langsung',
        'ch_gofood': 'GoFood Kuta Utara'
      },
      defaultSalesChannelId: 'ch_langsung',
    );
    const goFood = TransactionDetail(salesChannelId: 'ch_gofood');
    const langsung = TransactionDetail(salesChannelId: 'ch_langsung');

    test('starts on the outlet default and follows what the cashier picked',
        () {
      expect(TransactionDetail.empty.salesChannelId, '');
      expect(
        effectiveSalesChannelId(TransactionDetail.empty, pricing),
        'ch_langsung',
      );
      expect(effectiveSalesChannelId(goFood, pricing), 'ch_gofood');
    });

    test('is none while customer pricing is off, so the sale sends no channel',
        () {
      expect(effectiveSalesChannelId(goFood, null), '');
    });

    test(
        'is stored on a held basket only when picked, so an old or default basket reads as the outlet default',
        () {
      expect(heldSalesChannel(TransactionDetail.empty), isNull);
      expect(heldSalesChannel(goFood), 'ch_gofood');
    });

    test(
        'names the channel for the cart header only while it is not the outlet default',
        () {
      expect(nonDefaultSalesChannelName(goFood, pricing), 'GoFood Kuta Utara');
      // The default, picked or not, needs no mark: every sale starts there.
      expect(nonDefaultSalesChannelName(TransactionDetail.empty, pricing), '');
      expect(nonDefaultSalesChannelName(langsung, pricing), '');
      // Customer pricing off: there is no channel at all.
      expect(nonDefaultSalesChannelName(goFood, null), '');
      // An outlet whose default is GoFood marks a sale moved to Langsung.
      const goFoodDefault = CartPricing(
        generalCategoryId: 'sc_umum',
        categoryNames: {},
        priceRows: [],
        discountRows: [],
        salesChannels: channels,
        channelNames: {
          'ch_langsung': 'Langsung',
          'ch_gofood': 'GoFood Kuta Utara',
        },
        defaultSalesChannelId: 'ch_gofood',
      );
      expect(nonDefaultSalesChannelName(langsung, goFoodDefault), 'Langsung');
      // A channel the sync no longer names is not shown as a bare id.
      expect(
        nonDefaultSalesChannelName(
          const TransactionDetail(salesChannelId: 'ch_gone'),
          pricing,
        ),
        '',
      );
    });

    test(
        'shows the picker only with more than one channel, locked without the permission',
        () {
      expect(
        salesChannelPicker(null, canOverride: true),
        (show: false, locked: true),
      );
      const single = CartPricing(
        generalCategoryId: 'sc_umum',
        categoryNames: {},
        priceRows: [],
        discountRows: [],
        salesChannels: [
          POSSalesChannelItem(id: 'ch_langsung', name: 'Langsung'),
        ],
      );
      expect(salesChannelPicker(single, canOverride: true).show, isFalse);
      expect(
        salesChannelPicker(pricing, canOverride: true),
        (show: true, locked: false),
      );
      expect(
        salesChannelPicker(pricing, canOverride: false),
        (show: true, locked: true),
      );
    });

    test('picking another customer keeps the channel', () {
      final picked = goFood.withCustomerOf(_budi);
      expect(picked.customerId, 'c1');
      expect(picked.salesChannelId, 'ch_gofood');
      expect(
        picked.withCustomerOf(TransactionDetail.empty).salesChannelId,
        'ch_gofood',
      );
    });
  });

  // Oracle: pos-transaction-detail.test.ts "heldSales leaves out an empty salesperson".
  group('heldSales', () {
    test('leaves out an empty salesperson', () {
      expect(TransactionDetail.empty.salesId, '');
      expect(
          heldSales(TransactionDetail.empty), (salesId: null, salesName: null));
      // A name without an id is not a salesperson.
      expect(
        heldSales(const TransactionDetail(salesId: '', salesName: 'Ayu')),
        (salesId: null, salesName: null),
      );
      expect(
        heldSales(const TransactionDetail(salesId: 'sls_a', salesName: 'Ayu')),
        (salesId: 'sls_a', salesName: 'Ayu'),
      );
      expect(
        heldSales(const TransactionDetail(salesId: 'sls_a')),
        (salesId: 'sls_a', salesName: null),
      );
    });
  });

  // Oracle: pos-transaction-detail.test.ts "activity item on the sale".
  group('activity item on the sale', () {
    const item = ActivityItemForSale(
      itemId: 'ai_1',
      label: 'Janji Temu · 21 Des 2026 · 09.00',
      customer: (id: 'cust_budi', name: 'Budi'),
      sales: (id: 'sls_dewi', name: 'Dr. Dewi'),
    );
    const umum = TransactionDetail(
      customerId: 'cust_umum',
      customerName: 'UMUM',
      customerPriceCategoryId: 'pc_1',
      customerDiscountCategoryId: 'dc_1',
      customerDiscountFormula: '10',
    );

    test('starts with no item', () {
      expect(TransactionDetail.empty.activityItemId, '');
      expect(TransactionDetail.empty.activityItemLabel, isNull);
    });

    test(
        'puts the item and its customer on the sale, replacing the default customer',
        () {
      final detail = umum.withActivityItem(item, salesOn: false);
      expect(detail.activityItemId, 'ai_1');
      expect(detail.activityItemLabel, item.label);
      expect(detail.customerId, 'cust_budi');
      expect(detail.customerName, 'Budi');
      // The default customer's pricing must not stay behind on the new customer.
      expect(detail.customerPriceCategoryId, '');
      expect(detail.customerDiscountCategoryId, '');
      expect(detail.customerDiscountFormula, isNull);
    });

    test('keeps the customer already on the sale when the item names none', () {
      final detail = umum.withActivityItem(
        const ActivityItemForSale(itemId: 'ai_1', label: 'x'),
        salesOn: false,
      );
      expect(detail.customerId, 'cust_umum');
      expect(detail.customerPriceCategoryId, 'pc_1');
      expect(detail.activityItemId, 'ai_1');
    });

    test('takes the salesperson only while Komisi Sales is on', () {
      final on = TransactionDetail.empty.withActivityItem(item, salesOn: true);
      expect((on.salesId, on.salesName), ('sls_dewi', 'Dr. Dewi'));
      final off =
          TransactionDetail.empty.withActivityItem(item, salesOn: false);
      expect((off.salesId, off.salesName), ('', null));
      const none = ActivityItemForSale(itemId: 'ai_1', label: 'x');
      expect(
        TransactionDetail.empty.withActivityItem(none, salesOn: true).salesId,
        '',
      );
    });

    test('lets the cashier take the item off again without losing the customer',
        () {
      final detail = TransactionDetail.empty
          .withActivityItem(item, salesOn: true)
          .withoutActivityItem();
      expect(detail.activityItemId, '');
      expect(detail.activityItemLabel, isNull);
      expect(detail.customerId, 'cust_budi');
      expect(detail.salesId, 'sls_dewi');
    });

    // The web spreads the detail when the customer changes, so the item stays.
    test('another customer keeps the item', () {
      final detail = TransactionDetail.empty
          .withActivityItem(item, salesOn: false)
          .withCustomerOf(umum);
      expect(detail.customerId, 'cust_umum');
      expect(detail.activityItemId, 'ai_1');
    });
  });

  // Oracle: pos-transaction-detail.test.ts "activity item in a held basket".
  group('activity item in a held basket', () {
    test('stores the item and its text only while one is on the sale', () {
      expect(
        heldActivityItem(
          const TransactionDetail(
            activityItemId: 'ai_1',
            activityItemLabel: 'Janji Temu · 21 Des 2026',
          ),
        ),
        (id: 'ai_1', label: 'Janji Temu · 21 Des 2026'),
      );
      expect(
        heldActivityItem(TransactionDetail.empty),
        (id: null, label: null),
      );
    });

    test('keeps the id even when the label was not known', () {
      for (final label in [null, '']) {
        expect(
          heldActivityItem(
            TransactionDetail(activityItemId: 'ai_1', activityItemLabel: label),
          ),
          (id: 'ai_1', label: null),
        );
      }
    });

    test('reads them back, and reads a basket held before as having none', () {
      expect(
        activityFromHeld('ai_1', 'Janji Temu'),
        (id: 'ai_1', label: 'Janji Temu'),
      );
      expect(activityFromHeld(null, null), (id: '', label: null));
      // A label with no id is no item.
      expect(activityFromHeld(null, 'x'), (id: '', label: null));
      expect(activityFromHeld('', 'x'), (id: '', label: null));
    });
  });

  // Oracle: the label of `use-activity-item-for-sale.ts`.
  group('an activity item picked from the list', () {
    const row = POSActivityItem(
      id: 'ai_1',
      typeName: 'Janji Temu',
      activityDate: '2026-12-21',
      time: '09:00',
      customer: POSActivityCustomer(id: 'c1', code: 'P-1', name: 'Budi'),
      sales: NamedRef(id: 's1', name: 'Dr. Dewi'),
    );

    test('is named by its type, date and time', () {
      expect(
        ActivityItemForSale.of(row, dateText: '21 Des 2026', timeText: '09.00'),
        const ActivityItemForSale(
          itemId: 'ai_1',
          label: 'Janji Temu · 21 Des 2026 · 09.00',
          customer: (id: 'c1', name: 'Budi'),
          sales: (id: 's1', name: 'Dr. Dewi'),
        ),
      );
    });

    test('leaves out a time it does not have, and names nobody it lacks', () {
      final item = ActivityItemForSale.of(
        row.copyWith(customer: null, sales: null),
        dateText: '21 Des 2026',
      );
      expect(item.label, 'Janji Temu · 21 Des 2026');
      expect(item.customer, isNull);
      expect(item.sales, isNull);
    });
  });
}
