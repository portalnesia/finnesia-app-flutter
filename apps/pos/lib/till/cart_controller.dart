/*
 * Copyright (c) Portalnesia - All Rights Reserved
 * Unauthorized copying of this file, via any medium is strictly prohibited
 * Proprietary and confidential
 * Written by Putu Aditya <aditya@portalnesia.com>
 */

import 'dart:async';
import 'dart:collection';

import 'package:flutter/foundation.dart';
import 'package:pn_pos/src/pos_addon.dart';
import 'package:pn_pos/src/pos_bundle_recipe.dart';
import 'package:pn_pos/src/pos_bundle_serial.dart';
import 'package:pn_pos/src/pos_bundle_serial.dart' as pos_bundle_serial;
import 'package:pn_pos/src/pos_calculations.dart';
import 'package:pn_pos/src/pos_cart.dart';
import 'package:pn_pos/src/pos_cart.dart' as pos_cart;
import 'package:pn_pos/src/pos_pricing_cache.dart';
import 'package:pn_pos/src/pos_promotion.dart';
import 'package:pn_pos/src/pos_promotion.dart' as pos_promotion;
import 'package:pn_pos/src/pos_promotion_offer.dart';
import 'package:pn_pos/src/pos_promotion_offer.dart' as pos_offer;
import 'package:pn_pos/src/pos_serial.dart';
import 'package:pn_pos/src/pos_serial_cart.dart';
import 'package:pn_pos/src/pos_split.dart';
import 'package:pn_pos/src/pos_transaction_detail.dart';
import 'package:pn_pos/src/pos_visit_charge.dart';
import 'package:pn_pos/src/pos_visit_charge.dart' as pos_visit_charge;
import 'package:pn_types/src/native/analytics_port.dart';
import 'package:pn_types/src/pos.dart';
import 'package:pn_types/src/pos_promotion.dart';
import 'package:pn_types/src/pos_serial.dart';
import 'package:pn_types/src/product.dart';

/// Where the cart reads the numbers it fills production-number lines from: the numbers on hand
/// (`SerialSync.numbers`), the ones other held baskets keep, and the device's date for expiry.
/// [onShort] hears about lines the lots on hand could not cover.
class CartSerialSource {
  const CartSerialSource({
    required this.numbers,
    required this.taken,
    required this.today,
    this.onShort,
  });

  final List<POSSerialNumber> Function() numbers;
  final List<TakenSerial> Function() taken;
  final String Function() today;
  final void Function(List<SerialAutofillShort> short)? onShort;
}

/// The basket on the till.
///
/// Every change is a call to the pure functions of `pn_pos` (`addToCart`, `setLineQty`,
/// `removeLine`); this only holds the list, says when it changed, and remembers one more thing:
/// the line that was just removed, so a slipped thumb costs a tap and not a re-scan
/// (`plan/ui/README.md` §3.5).
///
/// ## Prices and promotions (`plan/promo-diskon`)
///
/// The basket the cashier built is kept as typed ([_entered]); what the till shows and posts is
/// that basket priced from the synced adjustments and with the synced promotions landed on it,
/// for the device's own date and clock ([lines]). It is worked out again after every change, when
/// the customer or the sync changes, and when [refreshClock] reads the minute again. With both
/// add-ons off and no line priced earlier, the lines pass through untouched, so the cart is
/// exactly what it was before promotions existed.
///
/// ## Sales channel (`plan/saluran-penjualan`)
///
/// The basket is priced and promoted on its channel ([salesChannelId]): the one the cashier picked
/// ([setSalesChannel]), else the outlet's default from the sync. Without customer pricing there is
/// no channel (`''`): the cart then prices with the rows made for every channel and the sale sends
/// no channel, as before channels.
class CartController extends ChangeNotifier {
  CartController({
    required this._analytics,
    this._preferences,
    this.outletId = '',
    DateTime Function()? now,
  }) : _now = now ?? DateTime.now;

  final AnalyticsPort _analytics;
  POSPreferences? _preferences;

  /// The company's POS settings the cart is worked out with (tax, mostly).
  POSPreferences? get preferences => _preferences;

  /// The settings were read again (the till's refresh): the basket is worked out with them at
  /// once. The same settings change nothing.
  set preferences(POSPreferences? next) {
    if (next == _preferences) return;
    _preferences = next;
    _changed();
  }

  /// The outlet this till sells from: a promotion may be limited to some outlets.
  final String outletId;

  // The device's clock. A promotion with hours is the till's own business, offline included.
  final DateTime Function() _now;

  // What the cashier rang up, as typed: the cashier's own discounts stay here even while an
  // exclusive promotion keeps them off the line, and come back when it goes.
  List<CartLine> _entered = const [];

  // [_entered] priced and promoted; see the class comment.
  List<CartLine> _lines = const [];
  CartPromotionResult _evaluated = const CartPromotionResult(
    lines: [],
    transactionPromotions: [],
    manualPromotions: [],
  );

  PricingSnapshot _pricing = const PricingSnapshot();
  CartPricing? _cartPricing;
  PricingCustomer _customer = const PricingCustomer();
  CartPromotionHeader _header = const CartPromotionHeader();

  // The channel the cashier picked; '' is the outlet's default.
  String _pickedSalesChannelId = '';

  /// The channel the basket is priced and sold on: the one picked, else the outlet's default.
  /// `''` while customer pricing is off or the sync carries no channels.
  String get salesChannelId => _resolveChannel(_pickedSalesChannelId);

  /// The channel's name while it is not the outlet's default, for the mark beside the item
  /// count; `''` on the default and for a channel the sync no longer names.
  String get salesChannelName => nonDefaultSalesChannelName(
    TransactionDetail(salesChannelId: _pickedSalesChannelId),
    _cartPricing,
  );

  /// The channels the cashier may pick from, as the sync lists them; empty while customer
  /// pricing is off.
  List<POSSalesChannelItem> get salesChannels =>
      _cartPricing?.salesChannels ?? const [];

  /// The synced adjustments the cart is priced from; null while customer pricing is off.
  CartPricing? get cartPricing => _cartPricing;

  // [picked] ('' for the outlet's default) as the channel the cart prices with.
  String _resolveChannel(String picked) => effectiveSalesChannelId(
    TransactionDetail(salesChannelId: picked),
    _cartPricing,
  );

  final _gridPricing = ValueNotifier<PriceCartContext?>(null);

  /// What the product grid prices its cards with: the day, the synced rows, the customer and the
  /// channel of this basket. Renewed only when one of them changes, the day and not the minute,
  /// so a line added or the clock read again does not price every card again. Null while customer
  /// pricing is off.
  ValueListenable<PriceCartContext?> get gridPricing => _gridPricing;

  void _refreshGridPricing(DateTime at) {
    final pricing = _cartPricing;
    if (pricing == null) {
      _gridPricing.value = null;
      return;
    }
    final date = _isoDate(at);
    final channel = salesChannelId;
    final shown = _gridPricing.value;
    if (shown != null &&
        shown.date == date &&
        identical(shown.pricing, pricing) &&
        identical(shown.customer, _customer) &&
        shown.salesChannelId == channel) {
      return;
    }
    _gridPricing.value = PriceCartContext(
      date: date,
      pricing: pricing,
      customer: _customer,
      salesChannelId: channel,
    );
  }

  /// The channel the cashier picked; `''` is the outlet's default. The basket is priced again on
  /// it at once.
  void setSalesChannel(String picked) {
    if (picked == _pickedSalesChannelId) return;
    _pickedSalesChannelId = picked;
    _changed();
  }

  @override
  void dispose() {
    _gridPricing.dispose();
    super.dispose();
  }

  // The last removal only: the menu with its add-ons right behind it, and how many menus stood
  // before it. One level, on purpose: a cashier who removed three lines by mistake is looking at
  // the cart, and the line they meant is the last one. The place is counted in menus because the
  // add-ons of the menus before it may change while the notice is up.
  ({List<CartLine> lines, int menusBefore})? _removed;

  /// A view that cannot be changed from outside, so the only way to alter the basket is through
  /// the methods below, which is where listeners are told.
  List<CartLine> get lines => UnmodifiableListView(_lines);

  /// [lines] with what the cashier entered kept on the lines an exclusive promotion holds
  /// ([cartInputLines]): the basket as it is stored or carried on (held, merged, moved, split, or
  /// changed on another line). [lines] is what is shown, posted and printed; an exclusive promotion
  /// strips the cashier's parts from it, and writing it back would lose them for good.
  List<CartLine> get inputLines =>
      UnmodifiableListView(cartInputLines(_lines, _entered));

  /// How many pieces, not how many rows: two of one product is two. An add-on is part of its menu
  /// and not counted.
  num get itemCount => cartItemCount(_lines);

  /// The lines are priced at their unit price (`sell_price` without an adjustment), and a product
  /// with none counts as free, as `pos-page.tsx` does (`p.sell_price ?? 0`): the server is what
  /// refuses a sale it cannot price.
  CartTotals get totals => summary.totals;

  /// The cart's figures: line totals, the transaction promotions, the bill discount and what is
  /// left to pay (`summarizeCart`).
  ///
  /// Worked out once per change and kept: the footer, the bar and Pay all read it on every build.
  CartSummary get summary => _summary ??= summarizeCart(
    _lines,
    _evaluated.transactionPromotions,
    _billDiscount,
    _preferences,
  );
  CartSummary? _summary;

  /// Every change to the basket tells listeners, so this is where the kept [summary] goes stale.
  @override
  void notifyListeners() {
    _summary = null;
    _releasedPromotions = null;
    _promotionOffers = null;
    super.notifyListeners();
  }

  /// The promotions cancelled on this basket (Batalkan) that are still synced: on the sale, and
  /// on the lines that would hold them again ([releasedPromotions] of `pn_pos`). Worked out once
  /// per change.
  ReleasedPromotions get releasedPromotions =>
      _releasedPromotions ??= pos_promotion.releasedPromotions(
        promotionRules,
        _header,
        (header) => evaluate(_entered, header),
      );
  ReleasedPromotions? _releasedPromotions;

  /// The promotions on the whole sale, in the order they were applied.
  List<AppliedTransactionPromo> get transactionPromotions =>
      _evaluated.transactionPromotions;

  /// Hand-picked promotions that apply here and now, picked or not ("Promo Transaksi").
  List<POSPromotionRule> get manualPromotions => _evaluated.manualPromotions;

  /// The synced promotions, in the order the sync lists them; empty while the add-on is off.
  List<POSPromotionRule> get promotionRules =>
      _pricing.promotions?.promotions ?? const [];

  /// What was picked, taken off and logged for promotions in this basket.
  CartPromotionHeader get promotionHeader => _header;

  bool get canUndoRemove => _removed != null;

  /// The visit charges the cashier removed from this basket (`pos.visit_charge.update`): the
  /// checkout deletes them. Emptying the basket or taking the visit off it deletes nothing, so
  /// both forget these.
  List<String> get removedChargeIds => _removedChargeIds;
  List<String> _removedChargeIds = const [];

  BillDiscount _billDiscount = const BillDiscount();

  /// The whole-bill discount the cashier typed: a percentage or a flat amount, never both. It is
  /// what the till shows and what a stored basket keeps, never capped; what it comes to is
  /// [resolvedBillDiscount].
  BillDiscount get billDiscount => _billDiscount;

  /// What [billDiscount] comes to: a percent of the lines not held by an exclusive promotion,
  /// rounded to a whole rupiah as the server rounds it, or a flat amount capped at what the
  /// promotions leave. Without promotions this is the old figure against the cart total.
  ResolvedBillDiscount get resolvedBillDiscount => summary.bill;

  /// What the customer pays: the cart total less the transaction promotions and the bill
  /// discount. Tax is not reduced.
  num get payable => summary.grandTotal;

  /// [lines] priced and promoted as this cart would be, now: for a basket about to be stored or
  /// a part of a split bill. [header] defaults to this basket's picks.
  CartPromotionResult evaluate(
    List<CartLine> lines, [
    CartPromotionHeader? header,
  ]) => _evaluateFor(lines, header ?? _header, _customer);

  /// What a basket that is not on the till comes to here and now, as it would once resumed:
  /// [lines] (a held basket's, as entered) priced for [customer] (the basket's own, a walk-in
  /// when it has none) on [salesChannelId] (the basket's own; `''` is the outlet's default, never
  /// the channel on the till), with its [header] and its [billDiscount]. The basket on the till is
  /// not touched and no listener is told: it is for a held basket's bill (KONTRAK-POS-FLUTTER §12).
  ({
    List<CartLine> lines,
    List<AppliedTransactionPromo> transactionPromotions,
    CartSummary summary,
  })
  summarizeBasket(
    List<CartLine> lines, {
    required BillDiscount billDiscount,
    CartPromotionHeader header = const CartPromotionHeader(),
    PricingCustomer customer = const PricingCustomer(),
    String salesChannelId = '',
  }) {
    final evaluated = _evaluateFor(
      lines,
      header,
      customer,
      null,
      _resolveChannel(salesChannelId),
    );
    return (
      lines: evaluated.lines,
      transactionPromotions: evaluated.transactionPromotions,
      summary: summarizeCart(
        evaluated.lines,
        evaluated.transactionPromotions,
        pos_cart.setBillDiscount(billDiscount),
        _preferences,
      ),
    );
  }

  /// [salesChannelId] is a resolved channel (a held basket's own); null is this basket's.
  CartPromotionResult _evaluateFor(
    List<CartLine> lines,
    CartPromotionHeader picks,
    PricingCustomer customer, [
    DateTime? at,
    String? salesChannelId,
  ]) {
    final rules = _pricing.promotions?.promotions;
    final pricing = _cartPricing;
    if (rules == null && pricing == null && !lines.any(hasPricingParts)) {
      return CartPromotionResult(
        lines: lines,
        transactionPromotions: const [],
        manualPromotions: const [],
      );
    }
    final channel = salesChannelId ?? this.salesChannelId;
    final ctx = _promotionContext(picks, at ?? _now(), channel);
    return applyCartPromotions(
      priceCart(
        lines,
        date: ctx.date,
        pricing: pricing,
        customer: customer,
        salesChannelId: channel,
      ),
      rules,
      ctx,
    );
  }

  PromotionContext _promotionContext(
    CartPromotionHeader picks,
    DateTime at,
    String salesChannelId,
  ) => PromotionContext(
    date: _isoDate(at),
    clock: _clock(at),
    branchId: _branchId,
    outletId: outletId,
    taxEnabled: _preferences?.taxEnabled == true,
    taxInclusive: _preferences?.priceIncludesTax == true,
    manualPromotionIds: picks.manualPromotionIds,
    excludedPromotionIds: picks.excludedPromotionIds,
    salesChannelId: salesChannelId,
  );

  // When the basket was last worked out: the offers read the same minute as the lines.
  DateTime? _evaluatedAt;

  /// Every promotion that applies here and now for each line and for the sale, with where it
  /// stands ([promotionOffers] of `pn_pos`): the lists of the discount dialogs and the dots on
  /// the cart's buttons. Null while the promotions add-on is off. Worked out once per change,
  /// for the same rules, picks and minute as [lines].
  PromotionOffers? get promotionOffers {
    final rules = _pricing.promotions?.promotions;
    final at = _evaluatedAt;
    if (rules == null || at == null) return null;
    return _promotionOffers ??= pos_offer.promotionOffers(
      _evaluated,
      rules,
      _promotionContext(_header, at, salesChannelId),
    );
  }

  PromotionOffers? _promotionOffers;

  // The outlet's branch as either sync names it (`branch_id || ...`: an empty one is none).
  String get _branchId {
    final fromPromotions = _pricing.promotions?.branchId ?? '';
    if (fromPromotions.isNotEmpty) return fromPromotions;
    return _pricing.priceAdjustments?.branchId ?? '';
  }

  /// Works the basket out again and tells listeners.
  void _changed() {
    final at = _now();
    _evaluatedAt = at;
    _evaluated = _evaluateFor(_entered, _header, _customer, at);
    _lines = _evaluated.lines;
    _refreshGridPricing(at);
    notifyListeners();
  }

  /// The synced promotions and adjustments changed (a sync came back, or an add-on was switched
  /// off): the cart is priced from them at once. The adjustments are read again only when they
  /// changed, so a sync that brought new promotions alone does not price every grid card again.
  void setPricing(PricingSnapshot snapshot) {
    if (snapshot == _pricing) return;
    if (snapshot.priceAdjustments != _pricing.priceAdjustments) {
      _cartPricing = cartPricingFromSync(snapshot.priceAdjustments);
    }
    _pricing = snapshot;
    _changed();
  }

  /// The customer on the sale changed: their categories price the lines.
  void setCustomer(PricingCustomer customer) {
    final same =
        customer.priceCategoryId == _customer.priceCategoryId &&
        customer.discountCategoryId == _customer.discountCategoryId &&
        customer.defaultDiscountFormula == _customer.defaultDiscountFormula;
    if (same) return;
    _customer = customer;
    _changed();
  }

  /// Reads the device's clock again: a promotion with hours starts or stops on its own. The till
  /// calls this every minute while it is open. The grid's prices follow the day on an empty till
  /// too.
  void refreshClock() {
    _refreshGridPricing(_now());
    if (_entered.isEmpty) return;
    _changed();
  }

  /// "Gunakan" / "Batalkan" on a hand-picked promotion.
  void setPromotionPicked(String promotionId, {required bool picked}) {
    final ids = _header.manualPromotionIds.where((id) => id != promotionId);
    _header = _header.copyWith(
      manualPromotionIds: [...ids, if (picked) promotionId],
    );
    _changed();
  }

  /// "Batalkan" on a promotion: it stays off for this basket, and the taking-off is logged for
  /// the server ([lineId] for a line's promotion, none for one on the whole sale).
  void removePromotion(String promotionId, String formula, {String? lineId}) {
    _header = CartPromotionHeader(
      manualPromotionIds: [
        for (final id in _header.manualPromotionIds)
          if (id != promotionId) id,
      ],
      excludedPromotionIds: {
        ..._header.excludedPromotionIds,
        promotionId,
      }.toList(),
      discountOverrides: [
        ..._header.discountOverrides,
        promotionOverride(promotionId, formula, lineId: lineId),
      ],
    );
    _changed();
  }

  /// "Gunakan" on a cancelled promotion: it is no longer taken off, and its entries leave the
  /// override log ([restorePromotionHeader]). A hand-picked one is picked again. Where its
  /// conditions still hold it lands as it did before it was taken off.
  void restorePromotion(String promotionId) {
    _header = restorePromotionHeader(_header, promotionId, promotionRules);
    _changed();
  }

  /// Changes ([formula]) or removes (null) the starting discount of a line, and logs it.
  ///
  /// Worked on [inputLines], not [lines]: the other lines go back as the cashier left them, so a
  /// line an exclusive promotion holds keeps its own changes for when the promotion goes.
  void changeInitialDiscount(String lineId, String? formula) {
    final result = overrideInitialDiscount(inputLines, lineId, formula);
    final override = result.override;
    if (override == null) return;
    _entered = result.lines;
    _header = _header.copyWith(
      discountOverrides: [..._header.discountOverrides, override],
    );
    _changed();
  }

  /// "Gunakan" on a cancelled starting discount: the line takes its own starting discount again
  /// and its entries leave the log ([restoreInitialDiscount] of `pn_pos`).
  void restoreInitialDiscount(String lineId) {
    if (!_entered.any((line) => line.id == lineId)) return;
    final result = pos_promotion.restoreInitialDiscount(
      inputLines,
      _header.discountOverrides,
      lineId,
    );
    _entered = result.lines;
    _header = _header.copyWith(discountOverrides: result.overrides);
    _changed();
  }

  /// The starting discount [lineId] has of its own, before the cashier changed or cancelled it:
  /// the line priced now as if untouched. Null when it has none, or the line is gone.
  LineInitialDiscount? originalInitialDiscount(String lineId) {
    final line = _entered.where((l) => l.id == lineId).firstOrNull;
    if (line == null) return null;
    return priceCart(
      [line.copyWith(initialDiscountOverridden: null, initialDiscount: null)],
      date: _isoDate(_now()),
      pricing: _cartPricing,
      customer: _customer,
      salesChannelId: salesChannelId,
    ).single.initialDiscount;
  }

  /// The plan of a part of a split bill for [selection]. A priced or promoted cart works each side
  /// out again on its own lines (`repricedSplit`), from what was entered; any other splits exactly
  /// as before. [picks] are the IMEIs the cashier ticked to go with the part; a line without
  /// ticks gives its last numbers.
  SplitPlan planPart(SplitSelection selection, [SerialPicks picks = const {}]) {
    final priced =
        _pricing.promotions != null ||
        _cartPricing != null ||
        _lines.any(hasPricingParts);
    if (!priced) {
      return planSplit(
        _lines,
        selection,
        _billDiscount,
        preferences: _preferences,
        picks: picks,
      );
    }
    return repricedSplit(
      inputLines,
      selection,
      _billDiscount,
      _preferences,
      evaluate,
      picks: picks,
    );
  }

  /// A split bill needs two units or more to have two parts: one piece cannot be shared, and
  /// neither can a visit charge ([canSplitCart]).
  bool get canSplit => canSplitCart(_lines);

  /// One part of a split bill was paid: the cart keeps only what is left, and the bill discount
  /// that is left with it.
  ///
  /// The lines keep their ids (the cashier is still looking at the same rows), and a removal
  /// remembered from before is forgotten: the basket it belonged to has changed under it.
  void applyPaidPart(SplitPlan plan) {
    _entered = List.of(plan.remainingLines);
    _billDiscount = pos_cart.setBillDiscount(plan.remainingDiscount);
    _removed = null;
    // The part that was paid deleted them; the next one must not name them again.
    _removedChargeIds = const [];
    _changed();
  }

  /// Puts [lines] on the till as they are: the ids stay (the cashier is looking at these rows) and
  /// the bill discount stays with the cart, as a flat amount is clamped to the total when it is
  /// paid. Used when merging another basket in and when lines move out to another one.
  ///
  /// [lines] is a basket as entered ([inputLines], or a held basket's lines), never [lines] of a
  /// cart: those lost the cashier's parts on a line an exclusive promotion holds.
  ///
  /// An empty list is an empty till, so the discount goes with it.
  ///
  /// [promotionHeader] replaces the basket's promotion state when given (a merge joins both, a
  /// move keeps what is about the lines that stay). The bill discount stays as entered; what it
  /// comes to on the new lines is worked out with them ([summary]). [removedChargeIds] replaces the
  /// basket's own when given.
  void setLines(
    List<CartLine> lines, {
    CartPromotionHeader? promotionHeader,
    List<String>? removedChargeIds,
  }) {
    _entered = List.of(lines);
    if (promotionHeader != null) _header = promotionHeader;
    if (removedChargeIds != null) _removedChargeIds = removedChargeIds;
    if (_entered.isEmpty) {
      _billDiscount = const BillDiscount();
      _header = const CartPromotionHeader();
      _removedChargeIds = const [];
    }
    _removed = null;
    _changed();
  }

  /// Puts the charges of the visit [itemId] on the basket as the worker has them now ([fresh], from
  /// `visitChargeLines`): the ones already there are brought up to date, the rest of the basket
  /// stays ([refreshVisitCharges]). Production numbers fill in as for a tap. What the cashier had
  /// removed is no longer deleted: it is billed again, or stays unpaid.
  void placeVisitCharges(String itemId, List<CartLine> fresh) {
    final before = _entered;
    _entered = _filled(
      before,
      refreshVisitCharges(before, itemId, [
        for (final line in fresh)
          line.copyWith(product: _ownProduct(line.product)),
      ]),
    );
    _removedChargeIds = const [];
    // Undoing an older removal could put a charge back that is on the basket again.
    _removed = null;
    _changed();
  }

  /// Takes the charges of the visit [itemId] off the basket; they stay unpaid. Answers whether there
  /// were any.
  bool releaseVisitCharges(String itemId) {
    if (_removed?.lines.first.charge?.itemId == itemId) _removed = null;
    if (!hasVisitCharges(_entered, itemId)) return false;
    _entered = withoutVisitCharges(_entered, itemId);
    _changed();
    return true;
  }

  /// The visit whose charges were removed is off the sale: they stay unpaid instead.
  void forgetRemovedCharges() {
    if (_removedChargeIds.isEmpty) return;
    _removedChargeIds = const [];
    notifyListeners();
  }

  void setBillDiscount(BillDiscount discount) {
    _billDiscount = pos_cart.setBillDiscount(discount);
    _changed();
  }

  /// Takes a whole basket in place of the one there: what a resumed held basket is.
  ///
  /// The lines get ids of this controller's own. The ones they arrive with come from `addToCart`'s
  /// counter, which starts again at 1 after a restart, so a basket held yesterday would hand its
  /// `line_1` to a cart whose next scan is also `line_1`, and the two would render as one row.
  void replaceAll(
    List<CartLine> lines, {
    BillDiscount billDiscount = const BillDiscount(),
    CartPromotionHeader promotionHeader = const CartPromotionHeader(),
    List<String> removedChargeIds = const [],
  }) {
    _billDiscount = pos_cart.setBillDiscount(billDiscount);
    _removedChargeIds = removedChargeIds;
    final ids = <String, String>{};
    _entered = [
      for (final line in lines)
        line.copyWith(
          // A new id per line even when two arrive with the same one.
          id: ids[line.id] = 'resumed_${++_resumedSequence}',
          // An add-on names its menu by id, so it follows the menu, which stands before it, to
          // its new one.
          addon: switch (line.addon) {
            null => null,
            final addon => addon.copyWith(
              parentId: ids[addon.parentId] ?? addon.parentId,
            ),
          },
        ),
    ];
    // The override log names lines by id, so it follows them to their new ones.
    _header = promotionHeader.copyWith(
      discountOverrides: [
        for (final o in promotionHeader.discountOverrides)
          o.lineId == null ? o : o.copyWith(lineId: ids[o.lineId] ?? o.lineId),
      ],
    );
    _removed = null;
    _changed();
  }

  int _resumedSequence = 0;

  /// What the cart takes serial and production numbers from (`plan/nomor-seri`); null while the
  /// add-on is off, and then no line is filled.
  CartSerialSource? serialSource;

  /// [after] with the units the production-number lines gained filled from the lots on hand
  /// (`autofillGrownBatchLines`): nearest expiry first, less what this cart and the held baskets
  /// already hold. Lines that ran short are told to [CartSerialSource.onShort].
  List<CartLine> _filled(List<CartLine> before, List<CartLine> after) {
    final source = serialSource;
    if (source == null) return after;
    final result = autofillGrownBatchLines(
      before,
      after,
      source.numbers(),
      source.taken(),
      source.today(),
    );
    if (result.short.isNotEmpty) source.onShort?.call(result.short);
    return result.lines;
  }

  /// [product] as a line keeps it: a variant without its group and the group's other variants, which
  /// only the catalogue reads and which every held basket would otherwise be stored with.
  Product _ownProduct(Product product) =>
      product.variantGroup == null && product.variants == null
      ? product
      : product.copyWith(variantGroup: null, variants: null);

  /// Rings [product] up, one [unit] of it (null is its own unit): each unit is a line of its own. A
  /// bundle gets [bundleComponents] (its numbered components, from the serial sync) on a line that
  /// has none yet.
  void add(
    Product product, {
    CartUnit? unit,
    List<BundleSerialComponent>? bundleComponents,
  }) {
    final before = _entered;
    var next = addToCart(before, _ownProduct(product), unit);
    if (bundleComponents != null) {
      next = attachBundleComponents(next, product.id, bundleComponents);
    }
    _entered = _filled(before, next);
    _changed();
    unawaited(_analytics.logEvent('tenant_item_added_to_cart'));
  }

  /// Rings up [qty] of the menu [product] with its [selection] from the options panel
  /// (`addMenuToCart`), and answers the id of the line it landed on: a new one, or the same order
  /// already there. [serial] is the number that was scanned to ring it up; [unit] and
  /// [bundleComponents] as in [add].
  String addMenu(
    Product product,
    MenuSelection selection, {
    num qty = 1,
    String? note,
    CartUnit? unit,
    CartSerial? serial,
    List<BundleSerialComponent>? bundleComponents,
  }) {
    final before = _entered;
    final had = {for (final line in before) line.id: line.qty};
    var next = addMenuToCart(
      before,
      _ownProduct(product),
      selection,
      qty,
      note: note,
      unit: unit,
    );
    // Always there: `addMenuToCart` adds a menu line or raises the quantity of one.
    final menu = menuLines(next).firstWhere((line) => line.qty != had[line.id]);
    if (bundleComponents != null) {
      next = attachBundleComponents(next, product.id, bundleComponents);
    }
    if (serial != null) {
      next = pos_cart.setLineSerials(next, menu.id, [...?menu.serials, serial]);
    }
    _entered = _filled(before, next);
    _changed();
    unawaited(_analytics.logEvent('tenant_item_added_to_cart'));
    return menu.id;
  }

  /// "Ubah pilihan": gives the menu [lineId] other picks, for all of its units
  /// (`replaceMenuSelection`). Its quantity, note and own discounts stay.
  void changeMenu(String lineId, MenuSelection selection) {
    if (!_entered.any((line) => line.id == lineId)) return;
    _entered = replaceMenuSelection(_entered, lineId, selection);
    _changed();
  }

  /// Gives the bundle lines of [productId] that have none yet their numbered [components]: the
  /// recipe read after the line went in.
  void attachComponents(
    String productId,
    List<BundleSerialComponent> components,
  ) {
    final next = attachBundleComponents(_entered, productId, components);
    if (identical(next, _entered)) return;
    _entered = next;
    _changed();
  }

  /// Puts the scanned or typed [serial] of [product] in the cart (`addSerialToCart`): on its line,
  /// or a new one. [taken] are the numbers other baskets hold. Refused, nothing changes.
  AddSerialResult addSerial(
    Product product,
    CartSerial serial, {
    List<TakenSerial> taken = const [],
  }) {
    final result = addSerialToCart(
      _entered,
      _ownProduct(product),
      serial,
      taken: taken,
    );
    if (result case AddSerialOk(:final lines)) {
      _entered = lines;
      _changed();
    }
    return result;
  }

  /// The numbers the dialog saved for [lineId] (`setLineSerials`): an IMEI removed takes its unit
  /// with it.
  void setLineSerials(String lineId, List<CartSerial> serials) {
    if (!_entered.any((line) => line.id == lineId)) return;
    _entered = pos_cart.setLineSerials(_entered, lineId, serials);
    _changed();
  }

  /// The numbers the dialog saved for the component [productId] of the bundle line [lineId].
  void setComponentSerials(
    String lineId,
    String productId,
    List<CartSerial> serials,
  ) {
    if (!_entered.any((line) => line.id == lineId)) return;
    _entered = pos_bundle_serial.setComponentSerials(
      _entered,
      lineId,
      productId,
      serials,
    );
    _changed();
  }

  void setQty(String lineId, num qty) {
    if (!_entered.any((line) => line.id == lineId)) return;
    final before = _entered;
    _entered = _filled(before, setLineQty(before, lineId, qty));
    _changed();
  }

  /// Sells the line [lineId] in another [unit] (`setLineUnit`): its quantity stays, its price follows
  /// the unit, and production numbers fill in for what it holds now.
  void setUnit(String lineId, CartUnit unit) {
    if (!_entered.any((line) => line.id == lineId)) return;
    final before = _entered;
    _entered = _filled(before, setLineUnit(before, lineId, unit));
    _changed();
  }

  /// Bills the worker's charge on [lineId] by what its unit holds now (`takeChargeContent`), once
  /// the content was changed after the charge was made.
  void takeChargeContent(String lineId) {
    if (!_entered.any((line) => line.id == lineId)) return;
    final before = _entered;
    _entered = _filled(
      before,
      pos_visit_charge.takeChargeContent(before, lineId),
    );
    _changed();
  }

  /// Gives the lines the units their products have now ([products], read again after the back office
  /// changed one). A line keeps the content it was sold with, so `staleLineUnit` tells what changed;
  /// nothing the cashier entered is touched.
  void refreshUnits(List<Product> products) {
    if (products.isEmpty) return;
    _entered = refreshLineUnits(_entered, products);
    if (_removed case (:final lines, :final menusBefore)) {
      _removed = (
        lines: refreshLineUnits(lines, products),
        menusBefore: menusBefore,
      );
    }
    _changed();
  }

  /// The price of one [unit] of [line] for this customer, channel and quantity: what the cart would
  /// charge if the line were put in it. Changes nothing.
  num priceOf(CartLine line, CartUnit unit) {
    final priced = priceCart(
      setLineUnit(_entered, line.id, unit),
      date: _isoDate(_now()),
      pricing: _cartPricing,
      customer: _customer,
      salesChannelId: salesChannelId,
    );
    return linePrice(priced.where((l) => l.id == line.id).firstOrNull ?? line);
  }

  void setLineNote(String lineId, String? note) {
    if (!_entered.any((line) => line.id == lineId)) return;
    _entered = pos_cart.setLineNote(_entered, lineId, note);
    _changed();
  }

  /// The salesperson of one line; a null or empty [id] clears it, so the line
  /// follows the bill's salesperson again. Delegates to `pn_pos` `setLineSales`.
  void setLineSales(String lineId, {String? id, String? name}) {
    if (!_entered.any((line) => line.id == lineId)) return;
    _entered = pos_cart.setLineSales(_entered, lineId, id: id, name: name);
    _changed();
  }

  /// Percent or amount, never both: the server applies the amount when it is present and ignores
  /// the percentage, so the other kind is cleared.
  void setLineDiscount(String lineId, CartDiscount discount) {
    if (!_entered.any((line) => line.id == lineId)) return;
    _entered = pos_cart.setLineDiscount(_entered, lineId, discount);
    _changed();
  }

  /// Takes a menu out with its add-ons. An add-on is not removed on its own: it is changed with
  /// its menu's picks ([changeMenu]).
  void remove(String lineId) {
    final menus = menuLines(_entered);
    final index = menus.indexWhere((line) => line.id == lineId);
    if (index < 0) return;
    _removed = (
      lines: [menus[index], ...addonsOf(_entered, lineId)],
      menusBefore: index,
    );
    final before = _entered;
    _entered = removeLine(before, lineId);
    _removedChargeIds = removedCharges(_removedChargeIds, before, _entered);
    _changed();
    unawaited(_analytics.logEvent('tenant_item_removed_from_cart'));
  }

  /// Puts back the menu that was removed last with its add-ons, where it was (or at the end, if
  /// the cart is shorter now). Does nothing when there is nothing to put back.
  void undoRemove() {
    final removed = _removed;
    if (removed == null) return;
    _removed = null;
    final before = _entered;
    final menus = menuLines(before);
    final [menu, ...addons] = removed.lines;

    // Only a line in the same unit, or a box would come back as one more piece. And only one that
    // carries the same note and the same picks: either one makes it a specific
    // order, and folding it into another would hand the kitchen the wrong dish. A visit charge is a
    // line of its own, so it neither joins nor is joined.
    final picks = menuConfigKey(menu, addons);
    final held = addonsByMenu(before);
    final same = menus
        .where(
          (line) =>
              line.charge == null &&
              menu.charge == null &&
              line.product.id == menu.product.id &&
              sameLineUnit(line, menu) &&
              line.note == menu.note &&
              menuConfigKey(line, held[line.id] ?? const []) == picks,
        )
        .firstOrNull;
    if (same != null) {
      // The product was rung up again in the meantime. A second row for one product would
      // print twice on the receipt, so the quantities are joined into the row that is there.
      _entered = _filled(
        before,
        setLineQty(before, same.id, same.qty + menu.qty),
      );
    } else {
      // Before the menu that stands there now, so never between a menu and its add-ons.
      final at = removed.menusBefore < menus.length
          ? before.indexOf(menus[removed.menusBefore])
          : before.length;
      _entered = [...before.take(at), ...removed.lines, ...before.skip(at)];
    }
    _removedChargeIds = pendingRemovals(_removedChargeIds, _entered);
    _changed();
  }

  /// Empties the basket. The screen asks first, so there is no undo for this one.
  void clear() {
    final hadLines = _entered.isNotEmpty;
    if (!hadLines &&
        _billDiscount == const BillDiscount() &&
        _removedChargeIds.isEmpty &&
        _header == const CartPromotionHeader()) {
      return;
    }
    _entered = const [];
    _billDiscount = const BillDiscount();
    _header = const CartPromotionHeader();
    _removed = null;
    _removedChargeIds = const [];
    _changed();
    if (hadLines) unawaited(_analytics.logEvent('tenant_cart_cleared'));
  }
}

String _two(int n) => n.toString().padLeft(2, '0');

// The device's local date and clock, as the promotion schedule reads them.
String _isoDate(DateTime at) => '${at.year}-${_two(at.month)}-${_two(at.day)}';
String _clock(DateTime at) =>
    '${_two(at.hour)}:${_two(at.minute)}:${_two(at.second)}';
