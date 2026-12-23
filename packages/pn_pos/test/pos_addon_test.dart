/*
 * Copyright (c) Portalnesia - All Rights Reserved
 * Unauthorized copying of this file, via any medium is strictly prohibited
 * Proprietary and confidential
 * Written by Putu Aditya <aditya@portalnesia.com>
 */

// Port of `packages/shared/src/pos/pos-addon.test.ts`: the shared cases of menu-addon-cases.json,
// then what a fixture cannot say (the invariants under any order of operations, and baskets held
// before add-ons existed).
import 'dart:convert';

import 'package:pn_pos/src/js_compat.dart';
import 'package:pn_pos/src/pos_addon.dart';
import 'package:pn_pos/src/pos_calculations.dart';
import 'package:pn_pos/src/pos_cart.dart';
import 'package:pn_pos/src/pos_merge.dart';
import 'package:pn_pos/src/pos_promotion.dart';
import 'package:pn_pos/src/pos_promotion_offer.dart';
import 'package:pn_pos/src/pos_sales.dart';
import 'package:pn_pos/src/pos_serial.dart';
import 'package:pn_pos/src/pos_split.dart';
import 'package:pn_types/src/addon.dart';
import 'package:pn_types/src/pos.dart';
import 'package:pn_types/src/pos_promotion.dart';
import 'package:pn_types/src/pos_serial.dart';
import 'package:pn_types/src/product.dart';
import 'package:test/test.dart';

import 'menu_addon_fixture.dart';
import 'promo_offer_fixture.dart';

num moneyOf(List<CartLine> lines) =>
    lines.fold<num>(0, (sum, l) => sum + calcLineTotal(toCartMathLine(l)));

List<String> idsOf(Object? raw) =>
    [for (final l in jsonList(raw)) l['id']! as String];

Map<String, num> selectionMap(Object? raw) => {
      for (final MapEntry(:key, :value) in (raw! as Json).entries)
        key: value! as num,
    };

CartPricing cartPricing([List<Json> rows = const []]) => CartPricing(
      generalCategoryId: 'umum',
      categoryNames: const {'umum': 'Umum'},
      priceRows: [
        for (final (i, r) in rows.indexed)
          POSPriceCandidate(
            categoryId: 'umum',
            adjustmentId: 'adj$i',
            number: 'ADJ-$i',
            effectiveDate: '2026-01-01',
            createdAt: '2026-01-01T00:00:00Z',
            productId: r['product_id']! as String,
            price: r['price']! as num,
          ),
      ],
      discountRows: const [],
    );

List<CartLine> priced(
  List<CartLine> lines, {
  String? customerDiscount,
  List<Json> rows = const [],
}) =>
    priceCart(
      lines,
      date: '2026-12-23',
      pricing: cartPricing(rows),
      customer: PricingCustomer(defaultDiscountFormula: customerDiscount),
    );

List<CartLine> unpriced(List<CartLine> lines) =>
    priceCart(lines, date: '2026-12-23');

PromotionContext context({List<String> excluded = const []}) =>
    promoOfferContext({
      'context': {'excluded_promotion_ids': excluded},
    });

/// Splits [selection] off a cart and joins it back, as moving lines out and back does.
({List<CartLine> lines, Map<String, String> idMap, CartPromotionHeader header})
    moveBack(
  List<CartLine> lines,
  SplitSelection selection,
  CartPromotionHeader header,
) {
  final (:picked, :remaining) = splitLines(lines, selection);
  // Out to a basket of its own, where the picked lines keep their ids here.
  final out = movePromotionHeader(
    source: header,
    staying: {for (final l in remaining) l.id},
    idMap: {for (final l in picked) l.id: l.id},
  );
  final (lines: joined, :idMap) = mergeLinesTracked(remaining, picked);
  return (
    lines: joined,
    idMap: idMap,
    header: mergePromotionHeader(out.left, out.target, idMap),
  );
}

void main() {
  final fixture = readMenuAddonFixture();

  group('fixture: menu-addon-cases', () {
    // One runner per section. A section of the file without a runner here fails the test below.
    final runners = <String, void Function(Json c)>{
      'add': (c) {
        final before = menuCart(c['lines']);
        final got = addMenuToCart(
          before,
          menuProducts[c['product']]!,
          menuSelection(jsonList(c['picks'])),
          c['quantity']! as num,
          note: c['note'] as String?,
        );
        expect(
          menuCartJson(got, lineRenamer(got, idsOf(c['lines']))),
          c['expected'],
        );
        expect(before, menuCart(c['lines']));
      },
      'edit': (c) {
        final before = menuCart(c['lines']);
        final id = c['line'] as String? ?? '';
        final value = c['value'];
        final got = switch (c['op']) {
          'tap' => addToCart(before, menuProducts[c['product']]!),
          'qty' => setLineQty(before, id, value! as num),
          'remove' => removeLine(before, id),
          'sales' => setLineSales(
              before,
              id,
              id: value! as String,
              name: value as String,
            ),
          'note' => setLineNote(before, id, value! as String),
          'discount_amount' =>
            setLineDiscount(before, id, CartDiscountAmount(value! as num)),
          'replace' => replaceMenuSelection(
              before,
              id,
              menuSelection(jsonList(c['picks'])),
            ),
          final op => throw StateError('unread op $op'),
        };
        expect(
          menuCartJson(got, lineRenamer(got, idsOf(c['lines']))),
          c['expected'],
        );
        expect(before, menuCart(c['lines']));
      },
      'config': (c) {
        String key(Object? raw) {
          final lines = menuCart(raw);
          return menuConfigKey(lines.first, addonsOf(lines, lines.first.id));
        }

        expect(key(c['a']) == key(c['b']), c['same']);
      },
      'merge': (c) {
        final target = menuCart(c['target']);
        final incoming = menuCart(c['incoming']);
        final expected = c['expected']! as Json;
        onlyKeys(expected, {'lines', 'id_map'}, 'merge expected');
        final (:lines, :idMap) = mergeLinesTracked(target, incoming);
        final name = lineRenamer(lines, idsOf(c['target']));
        expect(menuCartJson(lines, name), expected['lines']);
        expect(
          idMap.map((from, to) => MapEntry(from, name(to))),
          expected['id_map'],
        );
        expect(target, menuCart(c['target']));
        expect(incoming, menuCart(c['incoming']));
      },
      'split': (c) {
        final lines = menuCart(c['lines']);
        final selection = selectionMap(c['selection']);
        final expected = c['expected']! as Json;
        onlyKeys(
          expected,
          {'picked', 'remaining', 'selected_qty', 'is_all'},
          'split expected',
        );
        final (:picked, :remaining) = splitLines(lines, selection);
        expect(menuCartJson(picked), expected['picked']);
        expect(menuCartJson(remaining), expected['remaining']);
        expect(moneyOf(picked) + moneyOf(remaining), moneyOf(lines));
        final plans = [
          planSplit(lines, selection, const BillDiscount()),
          repricedSplit(
            lines,
            selection,
            const BillDiscount(),
            null,
            (ls) => CartPromotionResult(
              lines: ls,
              transactionPromotions: const [],
              manualPromotions: const [],
            ),
          ),
        ];
        for (final p in plans) {
          expect(
            [p.selectedQty, p.isAll, p.isEmpty],
            [expected['selected_qty'], expected['is_all'], false],
          );
        }
      },
      'move_back': (c) {
        final lines = menuCart(c['lines']);
        final expected = c['expected']! as Json;
        onlyKeys(
          expected,
          {'lines', 'overrides', 'total'},
          'move_back expected',
        );
        final total = closeTo(expected['total']! as num, 1e-6);
        expect(moneyOf(lines), total);
        final back = moveBack(
          lines,
          selectionMap(c['selection']),
          CartPromotionHeader(
            discountOverrides:
                jsonList(c['overrides']).map(menuOverride).toList(),
          ),
        );
        final name = lineRenamer(back.lines, idsOf(c['lines']));
        expect(menuCartJson(back.lines, name), expected['lines']);
        expect(moneyOf(back.lines), total);
        expect(
          [
            for (final o in back.header.discountOverrides)
              o.copyWith(lineId: name(o.lineId!)),
          ],
          jsonList(expected['overrides']).map(menuOverride),
        );
      },
      'totals': (c) {
        final expected = c['expected']! as Json;
        onlyKeys(
          expected,
          {'line_totals', 'starting_discounts', 'grand_total'},
          'totals expected',
        );
        final cart = menuCart(c['lines']);
        final evaluated = applyCartPromotions(
          c['pricing'] == true
              ? priced(
                  cart,
                  customerDiscount: c['customer_discount'] as String?,
                  rows: jsonList(c['price_rows']),
                )
              : unpriced(cart),
          jsonList(c['rules']).map(promoOfferRule).toList(),
          context(),
        );
        expect(
          {
            for (final l in evaluated.lines)
              l.id: (calcLineTotal(toCartMathLine(l)) * 1e6).round() / 1e6,
          },
          expected['line_totals'],
        );
        expect(
          {
            for (final l in evaluated.lines)
              if (l.initialDiscount case final d?) l.id: d.formula,
          },
          expected['starting_discounts'],
        );
        final bill = (c['bill'] ?? const <String, Object?>{}) as Json;
        onlyKeys(bill, {'amount', 'percent'}, 'bill');
        final summary = summarizeCart(
          evaluated.lines,
          evaluated.transactionPromotions,
          BillDiscount(
            amount: bill['amount'] as num?,
            percent: bill['percent'] as num?,
          ),
          null,
        );
        expect(
          summary.grandTotal,
          closeTo(expected['grand_total']! as num, 1e-6),
        );
      },
      'checkout': (c) {
        final expected = c['expected']! as Json;
        onlyKeys(expected, {'items', 'discount_overrides'}, 'checkout');
        final lines = [
          for (final l in menuCart(c['lines']))
            if (l.initialDiscount case final d?)
              l.copyWith(discountFormula: '${d.formula}+${l.discountPercent}')
            else
              l,
        ];
        final items = posCheckoutItems(
          lines,
          taxEnabled: c['tax'] as bool? ?? false,
          salesCommission: c['sales_commission'] as bool? ?? false,
        );
        // As text, so the order of the keys counts too.
        expect(jsonEncode(items), jsonEncode(expected['items']));
        final header = posCheckoutHeader(
          lines,
          const [],
          jsonList(c['overrides']).map(menuOverride).toList(),
        );
        expect(
          header.discountOverrides?.map((o) => o.toJson()).toList(),
          expected['discount_overrides'],
        );
      },
      'panel': (c) {
        final expected = c['expected']! as Json;
        onlyKeys(expected, {'effective_min', 'issues'}, 'panel expected');
        final groups = [
          for (final id in c['groups']! as List<Object?>) menuGroups[id]!,
        ];
        expect(groups.map(effectiveMin), expected['effective_min']);
        final issues = selectionIssues(groups, [
          for (final p in jsonList(c['picks']))
            (
              groupId: p['group']! as String,
              optionId: p['option']! as String,
              quantity: p['quantity']! as num,
            ),
        ]);
        expect(
          [
            for (final i in issues)
              {
                'group': i.groupId,
                'code': i.code.name.toUpperCase(),
                'need': i.need,
                'have': i.have,
              },
          ],
          expected['issues'],
        );
      },
      'text_choice_tax': (c) {
        final expected = c['expected']! as Json;
        onlyKeys(
          expected,
          {'items', 'total_tax', 'grand_total'},
          'text_choice_tax expected',
        );
        final lines = addMenuToCart(
          const [],
          menuProducts[c['product']]!,
          menuSelection(jsonList(c['picks'])),
          c['quantity']! as num,
        );
        expect(
          jsonEncode(posCheckoutItems(lines, taxEnabled: true)),
          jsonEncode(expected['items']),
        );
        final summary = summarizeCart(
          lines,
          const [],
          const BillDiscount(),
          POSPreferences(
            requireShift: false,
            taxEnabled: true,
            priceIncludesTax: c['inclusive_tax']! as bool,
          ),
        );
        expect(
          summary.totals.tax,
          closeTo(expected['total_tax']! as num, 0.005),
        );
        expect(
          summary.grandTotal,
          closeTo(expected['grand_total']! as num, 1e-6),
        );
      },
      'offers': (c) {
        final rules = jsonList(c['rules']).map(promoOfferRule).toList();
        final offers = promotionOffers(
          applyCartPromotions(menuCart(c['lines']), rules, context()),
          rules,
          context(),
        );
        expect(
          {
            for (final MapEntry(:key, :value) in offers.lines.entries)
              key: {
                for (final o in value)
                  o.promotionId: o.toJson()['status'] as String,
              },
          },
          c['expected'],
        );
        final have = (c['have'] ?? const <String, Object?>{}) as Json;
        for (final MapEntry(key: id, :value) in have.entries) {
          final reason = offers.lines.values
              .expand((list) => list)
              .firstWhere((o) => o.promotionId == id)
              .reason;
          expect(
            reason,
            isA<PromotionOfferMinQty>().having((r) => r.have, 'have', value),
          );
        }
      },
    };

    test('has a runner for every section of the file', () {
      expect(
        runners.keys.toSet(),
        fixture.keys.toSet().difference({'comment', 'products', 'groups'}),
      );
    });

    for (final MapEntry(key: section, value: run) in runners.entries) {
      final cases = jsonList(fixture[section]);
      test('$section has cases', () => expect(cases, isNotEmpty));
      for (final c in cases) {
        test('$section: ${c['name']}', () => run(c));
      }
    }
  });

  // -------------------------------------------------------------------------------------------
  // What the fixture does not say.

  final nasi = menuProducts['nasi']!;
  final telur = menuProducts['telur']!;
  Json pick(String group, String option, [num quantity = 1]) =>
      {'group': group, 'option': option, 'quantity': quantity};
  Json egg([num quantity = 1]) => pick('g-tambahan', 'o-telur', quantity);
  final cheese = pick('g-tambahan', 'o-keju');
  Json mild([num quantity = 1]) => pick('g-pedas', 'o-tidak', quantity);
  List<CartLine> rungUp(List<Json> picks, [num qty = 1]) =>
      addMenuToCart(const [], nasi, menuSelection(picks), qty);

  group('selection', () {
    test('reads the picks of a menu back, and putting them again is no change',
        () {
      final lines = rungUp([egg(2), cheese, mild()], 3);
      final menu = lines.first;
      final read = selectionOf(lines, menu.id);
      expect(read.addons, [
        (groupId: 'g-tambahan', optionId: 'o-telur', quantity: 2),
        (groupId: 'g-tambahan', optionId: 'o-keju', quantity: 1),
      ]);
      expect(read.choices, menu.menuChoices);
      final picks = [
        for (final p in read.addons) pick(p.groupId, p.optionId, p.quantity),
        for (final c in read.choices) pick(c.groupId, c.optionId, c.quantity),
      ];
      expect(
        replaceMenuSelection(lines, menu.id, menuSelection(picks)),
        lines,
      );
      final gone = selectionOf(lines, 'gone');
      expect(gone.addons, isEmpty);
      expect(gone.choices, isEmpty);
    });

    test('adds up an option named twice and skips one with no quantity', () {
      final lines = rungUp([
        egg(),
        egg(),
        pick('g-tambahan', 'o-keju', 0),
        mild(),
        mild(double.nan),
      ]);
      expect(
        [for (final l in lines) (l.product.id, l.qty)],
        [('p-nasi', 1), ('p-telur', 2)],
      );
      expect(lines.first.menuChoices!.map((c) => c.quantity), [1]);
    });

    test('counts menus, not add-ons, as the items of a basket', () {
      final lines = addToCart(rungUp([egg(), cheese], 3), telur);
      expect(cartItemCount(lines), 4);
      expect(
        menuLines(lines).map((l) => l.product.id),
        ['p-nasi', 'p-telur'],
      );
    });

    test('one and 1.0 are one quantity and one price', () {
      final lines = rungUp([cheese, mild()]);
      final fromJson = [
        lines[0].copyWith(
          menuChoices: [
            lines[0].menuChoices!.single.copyWith(quantity: 1.0),
          ],
        ),
        lines[1].copyWith(addon: lines[1].addon!.copyWith(fixedPrice: 6000.0)),
      ];
      expect(
        menuConfigKey(fromJson[0], [fromJson[1]]),
        menuConfigKey(lines[0], [lines[1]]),
      );
      expect(mergeLines(lines, fromJson).map((l) => l.qty), [2, 2]);
    });
  });

  group('menuOptionGroups', () {
    final base = menuGroups['g-tambahan']!;
    POSMenuOptionsResponse sync({List<Product>? products}) =>
        POSMenuOptionsResponse(
          groups: [
            base.copyWith(id: 'g1'),
            base.copyWith(id: 'g2'),
            base.copyWith(id: 'off', isActive: false),
          ],
          products: products ?? [telur, menuProducts['keju']!],
          productGroups: const {
            'p-nasi': ['g2', 'off', 'gone', 'g1'],
          },
        );

    test('gives the active groups of the product in its own order', () {
      expect(
        menuOptionGroups(sync(), 'p-nasi').map((g) => g.id),
        ['g2', 'g1'],
      );
      expect(menuOptionGroups(sync(), 'p-telur'), isEmpty);
      expect(menuOptionGroups(null, 'p-nasi'), isEmpty);
    });

    test('leaves out options that cannot be sold, and a group with none left',
        () {
      final first = menuOptionGroups(sync(products: [telur]), 'p-nasi').first;
      expect(first.options.map((o) => o.id), ['o-telur']);
      expect(menuOptionGroups(sync(products: const []), 'p-nasi'), isEmpty);
    });

    test('keeps a text choice, and drops an option switched off', () {
      final group = menuGroups['g-pedas']!;
      final got = menuOptionGroups(
        POSMenuOptionsResponse(
          groups: [
            group.copyWith(
              options: [
                group.options[0],
                group.options[1].copyWith(isActive: false),
              ],
            ),
          ],
          productGroups: const {
            'p-nasi': ['g-pedas'],
          },
        ),
        'p-nasi',
      );
      expect(got.single.options.map((o) => o.id), ['o-tidak']);
    });
  });

  group('prices and discounts of an add-on', () {
    test('sells at the special price whatever the pricing says, 0 included',
        () {
      CartLine line(num? fixedPrice, [num? unitPrice]) => CartLine(
            id: 'x',
            product: telur,
            qty: 1,
            unitPrice: unitPrice,
            addon: CartAddon(
              parentId: 'p',
              groupId: 'g',
              optionId: 'o',
              perUnit: 1,
              fixedPrice: fixedPrice,
            ),
          );
      expect(linePrice(line(0, 9000)), 0);
      expect(linePrice(line(6000, 9000)), 6000);
      expect(linePrice(line(6000)), 6000);
      expect(linePrice(line(null, 9000)), 9000);
      expect(linePrice(line(null)), 10000);
    });

    test('shares the rupiah a formula takes off, worked out on that price', () {
      final lines = [
        for (final l in rungUp([cheese], 4))
          isAddonLine(l) ? l.copyWith(discountFormula: '50+#1000') : l,
      ];
      final (:picked, :remaining) = splitLines(lines, {lines.first.id: 1});
      expect(
        [picked[1].discountAmount, remaining[1].discountAmount],
        [3250, 9750],
      );
      expect(moneyOf(picked) + moneyOf(remaining), moneyOf(lines));
    });

    test('gives back what was entered once an exclusive promotion lets go', () {
      final entered = [
        for (final l in rungUp([egg()]))
          l.copyWith(discountPercent: isAddonLine(l) ? 20 : 10),
      ];
      final exclusive = promoOfferRule(const {
        'id': 'x',
        'formula': '50',
        'condition_type': 'ITEM_QTY',
        'min_qty': 1,
        'result_type': 'ITEM_DISCOUNT',
        'condition': {
          'products': ['p-nasi'],
        },
        'result': {
          'products': ['p-nasi'],
        },
      });
      final lines = applyCartPromotions(entered, [exclusive], context()).lines;
      expect(
        [
          for (final l in lines)
            (l.excludesHeaderDiscount ?? false, l.discountPercent),
        ],
        [(true, null), (false, 20)],
      );
      expect(
        cartInputLines(lines, entered).map((l) => l.discountPercent),
        [10, 20],
      );
    });

    test('takes a promotion off an add-on line and offers it back there', () {
      final lines = rungUp([egg()]);
      final addonId = lines[1].id;
      final eggs = promoOfferRule(const {
        'id': 'egg',
        'name': 'Promo Telur',
        'formula': '20',
        'is_stackable': true,
        'allow_other_discounts': true,
        'condition_type': 'ITEM_QTY',
        'min_qty': 1,
        'result_type': 'ITEM_DISCOUNT',
        'condition': {
          'products': ['p-telur'],
        },
        'result': {
          'products': ['p-telur'],
        },
      });
      final header = CartPromotionHeader(
        excludedPromotionIds: const ['egg'],
        discountOverrides: [promotionOverride('egg', '20', lineId: addonId)],
      );
      CartPromotionResult evaluate(CartPromotionHeader h) =>
          applyCartPromotions(
            lines,
            [eggs],
            context(excluded: h.excludedPromotionIds),
          );
      expect(evaluate(header).lines[1].promotions ?? const [], isEmpty);
      expect(
        releasedPromotions([eggs], header, evaluate).lines.keys,
        [addonId],
      );
      expect(
        posCheckoutHeader(lines, const [], header.discountOverrides)
            .discountOverrides!
            .single
            .lineNo,
        2,
      );
    });

    test('changes and gives back the starting discount of an add-on alone', () {
      List<CartLine> price(List<CartLine> ls) =>
          priced(ls, customerDiscount: '10');
      final lines = price(rungUp([cheese]));
      final addonId = lines[1].id;
      final cancelled = overrideInitialDiscount(lines, addonId, null);
      expect(
        cancelled.override,
        CartDiscountOverride(
          kind: POSDiscountOverrideKind.initialDiscount,
          lineId: addonId,
          before: '10',
        ),
      );
      final again = price(cancelled.lines);
      expect(again.map((l) => l.initialDiscount?.formula), ['10', null]);
      final back =
          restoreInitialDiscount(again, [cancelled.override!], addonId);
      expect(back.overrides, isEmpty);
      expect(
        price(back.lines).map((l) => l.initialDiscount?.formula),
        ['10', '10'],
      );
    });
  });

  group('merging', () {
    test('never lets an add-on look for a line of its own', () {
      final lines = rungUp([egg()]);
      final plain = addToCart(const [], telur).first;
      expect(canFoldLines(lines[1], plain), isFalse);
      expect(canFoldLines(plain, lines[1]), isFalse);
      expect(canFoldLines(lines[1], lines[1].copyWith(id: 'other')), isFalse);
    });

    test('reads the add-ons of both menus', () {
      final a = rungUp([egg()]);
      final b = rungUp([egg()]);
      bool fold(List<CartLine> others) => canFoldLines(
            a.first,
            b.first,
            addonsA: a.sublist(1),
            addonsB: others,
          );
      expect(fold(b.sublist(1)), isTrue);
      expect(fold(const []), isFalse);
      expect(fold([b[1].copyWith(discountPercent: 5)]), isFalse);
    });

    test('keeps the salesperson a basket stamps on a menu and its add-ons', () {
      final source = stampHeaderSales(
        rungUp([egg()]),
        salesId: 's2',
        salesName: 'Budi',
      );
      final lines = mergeLines(rungUp([egg()]), source);
      expect(lines.map((l) => l.salesId), [null, null, 's2', 's2']);
    });
  });

  group('splitting', () {
    test('a menu moved whole leaves nothing of an add-on behind', () {
      // A basket held with a quantity that is off must not strand the rest without a menu.
      final lines = [
        for (final l in rungUp([egg()], 2))
          isAddonLine(l) ? l.copyWith(qty: 5) : l,
      ];
      final (:picked, :remaining) = splitLines(lines, {lines.first.id: 2});
      expect(picked, lines);
      expect(remaining, isEmpty);
    });

    test('leaves add-ons out of the selection', () {
      final lines = rungUp([egg()], 3);
      final [menu, addon] = lines;
      expect(
        normalizeSelection(lines, {menu.id: 2, addon.id: 3}),
        {menu.id: 2},
      );
      expect(
        planSplit(lines, {addon.id: 3}, const BillDiscount()).isEmpty,
        isTrue,
      );
    });
  });

  group('numbers', () {
    final imei = telur.copyWith(serialTracking: SerialTracking.unique);

    test('never makes a numbered add-on, and a scan does not land on one', () {
      final picks = menuSelection([egg()]);
      final lines = addMenuToCart(
        const [],
        nasi,
        (
          addons: [
            (
              group: picks.addons.single.group,
              option: picks.addons.single.option,
              product: imei,
              quantity: 1,
            ),
          ],
          choices: const [],
        ),
        1,
      );
      expect(lines[1].product.serialTracking, isNull);
      final scanned = addSerialToCart(
        lines,
        imei,
        const CartSerial(number: 'A1', quantity: 1),
      );
      expect(
        [
          for (final l in (scanned as AddSerialOk).lines)
            (l.product.id, l.qty, l.serials?.length ?? 0),
        ],
        [('p-nasi', 1, 0), ('p-telur', 1, 0), ('p-telur', 1, 1)],
      );
      // A held basket refreshed from the serial sync may bring the kind of number back.
      final refreshed = [
        for (final l in lines) isAddonLine(l) ? l.copyWith(product: imei) : l,
      ];
      expect(serialPayGate(refreshed, required: true).ok, isTrue);
    });

    test('a scan does not land on a menu with picks', () {
      final phone = nasi.copyWith(serialTracking: SerialTracking.unique);
      for (final picks in [
        [egg()],
        [mild()],
      ]) {
        final lines = addMenuToCart(const [], phone, menuSelection(picks), 1);
        final scanned = addSerialToCart(
          lines,
          phone,
          const CartSerial(number: 'A1', quantity: 1),
        ) as AddSerialOk;
        expect(scanned.lines, hasLength(lines.length + 1));
        expect(scanned.lines.last.serials, hasLength(1));
      }
    });

    test('a menu whose numbers change takes its add-ons along', () {
      const a1 = CartSerial(number: 'A1', quantity: 1);
      const a2 = CartSerial(number: 'A2', quantity: 1);
      final lines = [
        for (final l in rungUp([egg()]))
          if (isAddonLine(l))
            l
          else
            l.copyWith(
              product: nasi.copyWith(serialTracking: SerialTracking.unique),
              serials: const [a1],
            ),
      ];
      final id = lines.first.id;
      expect(setLineSerials(lines, id, const []), isEmpty);
      expect(
        setLineSerials(lines, id, const [a1, a2]).map((l) => l.qty),
        [2, 2],
      );
      expect(removeSerialFromLine(lines, id, 'A1'), isEmpty);
      expect(
        (addSerialToLine(lines, id, a2) as AddSerialOk).lines.map((l) => l.qty),
        [2, 2],
      );
    });
  });

  group('held baskets', () {
    test('an add-on and a choice go through JSON as they are', () {
      for (final l in rungUp([pick('g-minum', 'o-esteh'), egg(), mild()], 2)) {
        final addon = l.addon;
        if (addon != null) {
          expect(
            CartAddon.fromJson(
              jsonDecode(jsonEncode(addon.toJson())) as Map<String, dynamic>,
            ),
            addon,
          );
        }
        for (final c in l.menuChoices ?? const <CartMenuChoice>[]) {
          expect(
            CartMenuChoice.fromJson(
              jsonDecode(jsonEncode(c.toJson())) as Map<String, dynamic>,
            ),
            c,
          );
        }
      }
    });

    test('a text choice with a price follows the tax and ticket of its menu',
        () {
      const tax = ProductTax(id: 't-ppn', rate: 10);
      const group = AddonGroup(
        id: 'g-pedas',
        name: 'Pedas',
        ticketMode: AddonTicketMode.ownCategory,
      );
      final menu = nasi.copyWith(taxId: 't-ppn', tax: tax);
      final lines = addMenuToCart(
        const [],
        menu,
        (
          addons: [
            (
              group: group,
              option:
                  const AddonOption(id: 'o1', productId: 'x', name: 'Pedas'),
              product: telur.copyWith(id: 'x', name: 'Pedas'),
              quantity: 1,
            ),
            (
              group: group,
              option: AddonOption(id: 'o2', productId: telur.id),
              product: telur,
              quantity: 1,
            ),
          ],
          choices: const [],
        ),
        1,
      );

      final sent = posCheckoutItems(lines, taxEnabled: true);

      expect(sent.map((i) => i.taxId), ['t-ppn', 't-ppn', null]);
      expect(lines[1].product.tax, tax);
      expect(sent.map((i) => i.addonTicketMode), [
        null,
        AddonTicketMode.menu,
        AddonTicketMode.ownCategory,
      ]);
    });

    test('a choice held without its option is read, and sold as a text', () {
      final choice = CartMenuChoice.fromJson(const {
        'group_id': 'g-pedas',
        'group': 'Level pedas',
        'name': 'Tidak pedas',
        'quantity': 1,
      });
      final menu = rungUp([mild()], 1).first.copyWith(menuChoices: [choice]);

      final sent = posCheckoutItems([menu], taxEnabled: false);

      expect(sent.single.menuChoices, const [
        MenuChoice(group: 'Level pedas', name: 'Tidak pedas'),
      ]);
    });

    test('a ticket mode a newer build stored reads as the menu ticket', () {
      Json stored(Object? mode) => {
            'parent_id': 'a',
            'group_id': 'g',
            'option_id': 'o',
            'per_unit': 1,
            'ticket_mode': mode,
          };
      expect(
        CartAddon.fromJson(stored('BAR')).ticketMode,
        AddonTicketMode.menu,
      );
      expect(CartAddon.fromJson(stored(null)).ticketMode, AddonTicketMode.menu);
    });

    test('a basket held before add-ons is one without any', () {
      final lines = [
        CartLine(id: 'line_1', product: nasi, qty: 2),
        CartLine(id: 'line_2', product: telur, qty: 1, note: 'matang'),
      ];
      expect(lines.any(isAddonLine), isFalse);
      expect(cartItemCount(lines), 3);
      expect(addToCart(lines, nasi).first.qty, 3);
      expect(
        jsonEncode(posCheckoutItems(lines, taxEnabled: false)),
        jsonEncode([
          for (final l in lines) posCheckoutItem(l, taxEnabled: false),
        ]),
      );
    });
  });

  group('invariants', () {
    test(
      'hold after any order of operations, and dividing or joining lines '
      'keeps the money',
      _invariants,
      timeout: const Timeout(Duration(minutes: 5)),
    );
  });
}

// ---------------------------------------------------------------------------------------------
// The invariants, whatever the cashier does and in whatever order.

/// The source's mulberry32, so a seed that fails there can be looked at here.
class _Random {
  _Random(this._state);

  int _state;

  static int _imul(int a, int b) => (a * b).toSigned(32);
  static int _unsigned(int a, int shift) => a.toUnsigned(32) >> shift;

  double _next() {
    _state = (_state + 0x6d2b79f5).toSigned(32);
    final s = _state;
    var t = _imul(s ^ _unsigned(s, 15), 1 | s);
    t = ((t + _imul(t ^ _unsigned(t, 7), 61 | t)).toSigned(32) ^ t)
        .toSigned(32);
    return (t ^ _unsigned(t, 14)).toUnsigned(32) / 4294967296;
  }

  int below(int n) => (_next() * n).floor();

  T pick<T>(List<T> list) => list[(_next() * list.length).floor()];
}

String? _broken(List<CartLine> lines) {
  final seen = <String>{};
  CartLine? menu;
  for (final l in lines) {
    if (!seen.add(l.id)) return 'id ${l.id} twice';
    final addon = l.addon;
    if (addon == null) {
      menu = l;
      continue;
    }
    if (menu == null || addon.parentId != menu.id) {
      return '${l.id} does not follow its menu';
    }
    if (l.qty != addon.perUnit * menu.qty) {
      return '${l.id} has ${l.qty}, not ${addon.perUnit} x ${menu.qty}';
    }
    if (l.salesId != menu.salesId) {
      return '${l.id} is booked to another salesperson';
    }
    if (l.note != null || l.menuChoices != null) {
      return '${l.id} carries what only a menu has';
    }
  }
  return null;
}

void _invariants() {
  const allPicks = <Json>[
    {'group': 'g-tambahan', 'option': 'o-telur', 'quantity': 1},
    {'group': 'g-tambahan', 'option': 'o-telur', 'quantity': 2},
    {'group': 'g-tambahan', 'option': 'o-keju', 'quantity': 1},
    {'group': 'g-pedas', 'option': 'o-tidak', 'quantity': 1},
    {'group': 'g-pedas', 'option': 'o-sedang', 'quantity': 1},
    {'group': 'g-minum', 'option': 'o-esteh', 'quantity': 1},
  ];
  final all = menuProducts.values.toList();
  var splits = 0;
  var folds = 0;
  for (var seed = 1; seed <= 1000; seed++) {
    final r = _Random(seed);
    var cart = <CartLine>[];
    var other = <CartLine>[];
    MenuSelection picks() => menuSelection([
          for (final p in allPicks)
            if (r.below(3) == 0) p,
        ]);
    String anyId() => cart.isEmpty ? 'none' : r.pick(cart).id;
    SplitSelection chosen() =>
        {for (final l in cart) l.id: r.below(l.qty.toInt() + 2)};
    final ops = <String, void Function()>{
      'tap': () => cart = addToCart(cart, r.pick(all)),
      'add': () => cart = addMenuToCart(
            cart,
            r.pick(all.sublist(0, 2)),
            picks(),
            1 + r.below(3),
            note: r.below(5) == 0 ? 'pedas' : null,
          ),
      'qty': () => cart = setLineQty(cart, anyId(), r.below(8)),
      'remove': () => cart = r.below(3) == 0 ? removeLine(cart, anyId()) : cart,
      'replace': () => cart = replaceMenuSelection(cart, anyId(), picks()),
      'sales': () => cart = setLineSales(
            cart,
            anyId(),
            id: r.pick(const ['', 's1', 's2']),
            name: 'x',
          ),
      'note': () =>
          cart = setLineNote(cart, anyId(), r.pick(const [null, 'cepat'])),
      'discount': () => cart = setLineDiscount(
            cart,
            anyId(),
            r.pick([
              const CartDiscountAmount(0),
              const CartDiscountPercent(10),
              CartDiscountAmount(1 + r.below(9000)),
            ]),
          ),
      // The same menu rung up at another till: its add-ons and picks alike, discounts included.
      'twin': () {
        final menus = menuLines(cart);
        if (menus.isEmpty) return;
        final menu = r.pick(menus);
        other = mergeLines(other, [menu, ...addonsOf(cart, menu.id)]);
      },
      'merge': () {
        final before = moneyOf(cart) + moneyOf(other);
        final addons = [...cart, ...other].where(isAddonLine).length;
        final (:lines, :idMap) = mergeLinesTracked(cart, other);
        expect(moneyOf(lines), closeTo(before, 1e-4));
        final byId = {for (final l in lines) l.id: l};
        for (final l in other) {
          expect(byId[idMap[l.id]]?.product.id, l.product.id);
        }
        if (lines.where(isAddonLine).length < addons) folds++;
        cart = lines;
        other = [];
      },
      'move': () {
        final before = moneyOf(cart);
        final (:picked, :remaining) = splitLines(cart, chosen());
        expect(moneyOf(picked) + moneyOf(remaining), closeTo(before, 1e-4));
        expect(_broken(picked), isNull);
        if (picked.isNotEmpty && remaining.isNotEmpty) splits++;
        other = mergeLines(other, picked);
        cart = remaining;
      },
      'pay': () {
        final before = moneyOf(cart);
        final plan = planSplit(cart, chosen(), const BillDiscount());
        expect(
          plan.partTotal + moneyOf(plan.remainingLines),
          closeTo(before, 1e-4),
        );
        expect(plan.selectedQty, cartItemCount(plan.partLines));
        expect(plan.isAll, plan.remainingLines.isEmpty && cart.isNotEmpty);
        expect(_broken(plan.partLines), isNull);
        cart = plan.remainingLines;
      },
      'price': () => cart = r.below(2) == 0
          ? priced(cart, customerDiscount: '10')
          : unpriced(cart),
    };
    final names = ops.keys.toList();
    for (var step = 0; step < 40; step++) {
      final name = r.pick(names);
      ops[name]!();
      final where = 'seed $seed, step $step ($name)';
      expect([_broken(cart), _broken(other)], [null, null], reason: where);
      final items = posCheckoutItems(cart, taxEnabled: false);
      final lineNo = {for (final (i, l) in cart.indexed) l.id: i + 1};
      for (final (i, item) in items.indexed) {
        expect(
          item.parentLineNo,
          lineNo[orAbsent(cart[i].addon?.parentId)],
          reason: where,
        );
      }
    }
    expect(totalsOfLines(cart).grandTotal, closeTo(moneyOf(cart), 1e-4));
  }
  // The run did divide baskets and join menus with add-ons, not only pass over them.
  expect(splits, greaterThan(500));
  expect(folds, greaterThan(150));
}
