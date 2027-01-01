/*
 * Copyright (c) Portalnesia - All Rights Reserved
 * Unauthorized copying of this file, via any medium is strictly prohibited
 * Proprietary and confidential
 * Written by Putu Aditya <aditya@portalnesia.com>
 */

import 'package:flutter_test/flutter_test.dart';
import 'package:pn_pos/src/pos_addon.dart';
import 'package:pn_pos/src/pos_cart.dart';
import 'package:pn_pos/src/pos_promotion.dart';
import 'package:pn_types/src/addon.dart';
import 'package:pn_types/src/pos_promotion.dart';
import 'package:pn_types/src/product.dart';
import 'package:pos/till/menu_options.dart';

import '../support/menu_options.dart';

// Ported from `apps/web/src/lib/pos-menu-options.test.ts`, plus the panel's prices, which the web
// works out inside `pos-menu-options-dialog.tsx`.

final groups = menuOptionGroups(menuOptions, 'prd_pizza');

MenuPick pick(String groupId, String optionId, [num quantity = 1]) =>
    (groupId: groupId, optionId: optionId, quantity: quantity);

void main() {
  group('picking', () {
    test('replaces the pick of a group that takes one', () {
      final first = setPick(drinks, const [], 'opt_tea', 1);

      expect(setPick(drinks, first, 'opt_cheese_drink', 1), [
        pick('grp_drink', 'opt_cheese_drink'),
      ]);
    });

    test('never goes past the most a group takes, counting units', () {
      final picks = setPick(
        toppings,
        setPick(toppings, const [], 'opt_egg', 2),
        'opt_cheese',
        5,
      );

      expect(picks, [
        pick('grp_topping', 'opt_egg', 2),
        pick('grp_topping', 'opt_cheese'),
      ]);
      expect(pickCount(toppings, picks), 3);
      expect(isGroupFull(toppings, picks), isTrue);
    });

    test('takes one of each at most when a group has no quantity', () {
      final open = requests.copyWith(maxSelect: null);

      expect(setPick(open, const [], 'opt_mild', 4), [
        pick('grp_request', 'opt_mild'),
      ]);
      expect(isGroupFull(open, [pick('grp_request', 'opt_mild', 99)]), isFalse);
    });

    test('drops a pick at zero and leaves the other groups alone', () {
      final picks = [
        pick('grp_topping', 'opt_egg'),
        pick('grp_drink', 'opt_tea'),
      ];

      expect(setPick(toppings, picks, 'opt_egg', 0), [
        pick('grp_drink', 'opt_tea'),
      ]);
    });

    test('offers a single choice only where one is the most', () {
      expect(isSingleChoice(drinks), isTrue);
      expect(isSingleChoice(toppings), isFalse);
    });
  });

  test('the groups every variant offers, in the order of the first', () {
    List<String> shared(List<List<AddonGroup>> lists) => [
      for (final g in groupsInAll(lists)) g.id,
    ];

    expect(
      shared([
        [toppings, drinks, requests],
        [requests, toppings],
      ]),
      ['grp_topping', 'grp_request'],
    );
    expect(
      shared([
        [drinks],
        [],
      ]),
      isEmpty,
    );
    expect(
      shared([
        [drinks, toppings],
      ]),
      ['grp_drink', 'grp_topping'],
    );
    expect(shared([]), isEmpty);
  });

  test('hands the cart the picks in the order the panel lists them', () {
    final selection = menuSelection(groups, menuOptions.products, [
      pick('grp_request', 'opt_mild'),
      pick('grp_topping', 'opt_cheese'),
      pick('grp_topping', 'opt_egg', 2),
      pick('grp_drink', 'opt_tea'),
    ]);

    expect(cartRows(addMenuToCart(const [], pizza, selection, 2)), [
      '2x Margherita Pizza (Tidak pedas)',
      '+ 2x Es Teh',
      '+ 4x Telur',
      '+ 2x Keju',
    ]);
  });

  test(
    'a text choice reads with its quantity only when it is more than one',
    () {
      expect(menuChoiceText('Tidak pedas', 1), 'Tidak pedas');
      expect(menuChoiceText('Sambal', 2), '2x Sambal');
    },
  );

  group('a menu in the cart opened again', () {
    final lines = addMenuToCart(
      const [],
      pizza,
      picks(eggs: 2, freeTea: true, mild: true),
      1,
    );
    final id = lines.first.id;

    test('starts from what the menu has', () {
      final current = currentPicks(groups, lines, id);

      expect(current.picks, [
        pick('grp_drink', 'opt_tea'),
        pick('grp_topping', 'opt_egg', 2),
        pick('grp_request', 'opt_mild'),
      ]);
      expect(current.gone, isEmpty);
    });

    test('leaves out what is not offered any more, and names it', () {
      final now = menuOptionGroups(
        menuOptions.copyWith(
          products: const [tea, cheese],
          groups: [
            drinks,
            toppings,
            requests.copyWith(
              options: const [AddonOption(id: 'opt_cut', name: 'Potong 8')],
            ),
          ],
        ),
        'prd_pizza',
      );

      final current = currentPicks(now, lines, id);

      expect(current.picks, [pick('grp_drink', 'opt_tea')]);
      expect(current.gone, ['Telur', 'Tidak pedas']);
    });

    test('an option that sells another product now is not the same pick', () {
      final now = [
        toppings.copyWith(
          options: const [AddonOption(id: 'opt_egg', productId: 'prd_cheese')],
        ),
      ];

      expect(currentPicks(now, lines, id).gone, contains('Telur'));
    });

    test('keeps more picks than the group allows now, so the cashier decides '
        'which to drop', () {
      final now = [toppings.copyWith(maxSelect: 1)];

      final current = currentPicks(now, lines, id);

      expect(current.picks.single.quantity, 2);
      expect(selectionIssues(now, current.picks).single.have, 2);
    });
  });

  group('what the panel says things cost', () {
    MenuPanelPrices prices(
      List<MenuPick> picks, {
      num qty = 1,
      PriceCartContext? pricing,
    }) => menuPanelPrices(
      pizza,
      groups,
      menuOptions.products,
      picks,
      qty,
      pricing: pricing,
    );

    test('every option, picked or not; an own price wins, 0 is free, a text '
        'has none', () {
      final p = prices(const []);

      expect(p.menu, 50000);
      expect(p.options, {
        ('grp_drink', 'opt_tea'): 0,
        ('grp_drink', 'opt_cheese_drink'): 9000,
        ('grp_topping', 'opt_egg'): 5000,
        ('grp_topping', 'opt_cheese'): 8000,
      });
      expect(p.total, 50000);
    });

    test('the total counts the picks of every menu', () {
      final p = prices([
        pick('grp_topping', 'opt_egg', 2),
        pick('grp_drink', 'opt_tea'),
      ], qty: 3);

      expect(p.total, 3 * (50000 + 2 * 5000));
    });

    test('an adjusted price shows before it is charged, on an option with a '
        'price of its own too it does not', () {
      final pricing = PriceCartContext(
        date: '2026-12-23',
        pricing: cartPricingFromSync(
          const POSPriceAdjustmentSyncResponse(
            enabled: true,
            generalCategoryId: 'umum',
            salesCategories: [POSSalesCategoryItem(id: 'umum', name: 'Umum')],
            priceRows: [
              POSPriceCandidate(
                categoryId: 'umum',
                productId: 'prd_pizza',
                price: 45000,
              ),
              POSPriceCandidate(
                categoryId: 'umum',
                productId: 'prd_egg',
                price: 4000,
              ),
              POSPriceCandidate(
                categoryId: 'umum',
                productId: 'prd_cheese',
                price: 7000,
              ),
            ],
          ),
        )!,
      );

      final p = prices([pick('grp_topping', 'opt_egg')], pricing: pricing);
      final charged = priceCart(
        addMenuToCart(const [], pizza, picks(eggs: 1), 1),
        date: pricing.date,
        pricing: pricing.pricing,
      );

      expect(p.menu, 45000);
      expect(p.options[('grp_topping', 'opt_egg')], 4000);
      expect(p.options[('grp_topping', 'opt_cheese')], 7000);
      expect(p.options[('grp_drink', 'opt_cheese_drink')], 9000);
      expect(
        p.total,
        charged.fold<num>(0, (sum, l) => sum + l.qty * linePrice(l)),
      );
    });
  });

  test('a variant costs in the panel what its line in the cart will', () {
    final variants = coffeeSizes.variants!;
    final pricing = PriceCartContext(
      date: '2026-12-23',
      pricing: cartPricingFromSync(
        const POSPriceAdjustmentSyncResponse(
          enabled: true,
          generalCategoryId: 'umum',
          salesCategories: [POSSalesCategoryItem(id: 'umum', name: 'Umum')],
          priceRows: [
            POSPriceCandidate(
              categoryId: 'umum',
              productId: 'kopi_l',
              price: 21000,
            ),
          ],
        ),
      ),
    );

    expect(variantPrices(variants, 1), {'kopi_s': 18000, 'kopi_l': 25000});
    expect(variantPrices(variants, 1, pricing: pricing), {
      'kopi_s': 18000,
      'kopi_l': 21000,
    });
    expect(variantPrices(const [], 1), isEmpty);
  });

  test('a menu rung up in another unit is priced and named in it', () {
    final boxed = pizza.copyWith(
      units: const [
        ProductOtherUnit(
          unitId: 'u_box',
          quantity: 4,
          sellPrice: 180000,
          unit: ProductUnit(id: 'u_box', name: 'Dus'),
        ),
      ],
    );
    MenuPanelPrices prices(CartUnit? unit) => menuPanelPrices(
      boxed,
      groups,
      menuOptions.products,
      const [],
      2,
      unit: unit,
    );

    final box = prices(const CartUnit(unitId: 'u_box', factor: 4));
    expect(box.menu, 180000);
    expect(box.unit, 'Dus');
    expect(box.total, 360000);
    // An add-on is sold in its own unit, whatever its menu is in.
    expect(box.options, prices(null).options);
    expect(prices(null).menu, 50000);
    expect(prices(null).unit, isNull);
  });

  test('a menu is changed when it offers something or carries something', () {
    final plain = addToCart(
      const [],
      const Product(id: 'x', name: 'X', unitId: 'u'),
    );
    final carrying = addMenuToCart(const [], tea, picks(eggs: 1), 1);

    expect(canEditMenuOptions(menuOptions, plain, plain.first), isFalse);
    expect(canEditMenuOptions(menuOptions, carrying, carrying.first), isTrue);
    expect(canEditMenuOptions(null, carrying, carrying.first), isFalse);
  });
}
