/*
 * Copyright (c) Portalnesia - All Rights Reserved
 * Unauthorized copying of this file, via any medium is strictly prohibited
 * Proprietary and confidential
 * Written by Putu Aditya <aditya@portalnesia.com>
 */

/// The promotions a till cart could use, with where each stands, and the dots on the cart's
/// discount buttons.
///
/// Ported from `finnesia-monorepo/packages/shared/src/pos/pos-promotion.ts` (`promotionOffers`,
/// `lineDiscountMark`, `transactionPromotionMark`; `plan/promo-diskon/README.md`, Improvement
/// 2026-12-12). Locked to the web by the shared `promo-offer-cases.json`. It only reads: which
/// promotion lands, and what it takes off, stays [applyCartPromotions]' business.
library;

import 'package:freezed_annotation/freezed_annotation.dart';
import 'package:pn_types/src/pos.dart';
import 'package:pn_types/src/pos_promotion.dart';

import 'discount_formula.dart';
import 'pos_addon.dart';
import 'pos_calculations.dart';
import 'pos_cart.dart';
import 'pos_promotion.dart';
import 'promotion_engine.dart';

part 'pos_promotion_offer.freezed.dart';
part 'pos_promotion_offer.g.dart';

/// Where a promotion stands for a line or for the transaction.
enum PromotionOfferStatus {
  /// On the line (or the transaction) now.
  @JsonValue('APPLIED')
  applied,

  /// Hand-picked and not picked yet, so the cashier can use it now.
  @JsonValue('AVAILABLE')
  available,

  /// Its condition is not reached yet; the reason says by how much.
  @JsonValue('UNMET')
  unmet,

  /// Its condition is reached but it cannot land; the reason says why.
  @JsonValue('BLOCKED')
  blocked,
}

/// Why a promotion is [PromotionOfferStatus.unmet] or [PromotionOfferStatus.blocked], as data:
/// the screen words it. `need` and `have` are base units for [PromotionOfferMinQty] and the
/// receipt total before the bill discount for [PromotionOfferMinAmount].
@Freezed(unionKey: 'code', unionValueCase: FreezedUnionCase.screamingSnake)
sealed class PromotionOfferReason with _$PromotionOfferReason {
  /// [productIds] names the products the condition counts only when it is a plain list of
  /// products; empty for a category, a brand or every item, which the screen cannot name from
  /// the cart.
  const factory PromotionOfferReason.minQty({
    required num need,
    required num have,
    @JsonKey(name: 'product_ids') required List<String> productIds,
  }) = PromotionOfferMinQty;

  const factory PromotionOfferReason.minAmount({
    required num need,
    required num have,
  }) = PromotionOfferMinAmount;

  /// A promotion already held does not combine with this one (or this one with any).
  const factory PromotionOfferReason.notCombinable({
    @JsonKey(name: 'promotion_name') required String promotionName,
  }) = PromotionOfferNotCombinable;

  /// Every item the promotion covers holds a promotion it cannot join (a hand-picked line
  /// promotion, or a transaction promotion while every priced item is held alone).
  const factory PromotionOfferReason.allNotCombinable() =
      PromotionOfferAllNotCombinable;

  /// The promotion landed on another line (a capped result picks the cheaper one).
  const factory PromotionOfferReason.otherLine() = PromotionOfferOtherLine;

  const factory PromotionOfferReason.notApplied() = PromotionOfferNotApplied;

  factory PromotionOfferReason.fromJson(Map<String, dynamic> json) =>
      _$PromotionOfferReasonFromJson(json);
}

@freezed
abstract class PromotionOffer with _$PromotionOffer {
  const factory PromotionOffer({
    @JsonKey(name: 'promotion_id') required String promotionId,
    required String name,
    @JsonKey(name: 'condition_note') String? conditionNote,
    required PromotionOfferStatus status,

    /// Null for [PromotionOfferStatus.applied] and [PromotionOfferStatus.available].
    PromotionOfferReason? reason,
  }) = _PromotionOffer;

  factory PromotionOffer.fromJson(Map<String, dynamic> json) =>
      _$PromotionOfferFromJson(json);
}

@freezed
abstract class PromotionOffers with _$PromotionOffers {
  const factory PromotionOffers({
    /// Promotions on the whole transaction; empty while the cart is.
    @Default(<PromotionOffer>[]) List<PromotionOffer> transaction,

    /// By line id: the line promotions whose result covers the line's item. A line without any
    /// is left out.
    @Default(<String, List<PromotionOffer>>{})
    Map<String, List<PromotionOffer>> lines,

    /// Every hand-picked promotion, line or transaction, as the Promo Transaksi list shows it.
    /// APPLIED only once it takes something off somewhere; a picked one that lands nowhere is not
    /// in use.
    @Default(<PromotionOffer>[]) List<PromotionOffer> manual,
  }) = _PromotionOffers;

  factory PromotionOffers.fromJson(Map<String, dynamic> json) =>
      _$PromotionOffersFromJson(json);
}

/// What the dot on a discount button stands for. The button itself never changes look (a
/// filled button reads as pressed); the dot shows when either is true, and the button's label
/// says which. [inUse]: a discount is on it now. [offer]: a promotion is waiting for it,
/// reached (to pick) or not (to tell the customer "one more and it applies"). A promotion that
/// cannot land there is neither.
@freezed
abstract class DiscountMark with _$DiscountMark {
  const DiscountMark._();

  const factory DiscountMark({
    @JsonKey(name: 'in_use') required bool inUse,
    required bool offer,
  }) = _DiscountMark;

  factory DiscountMark.fromJson(Map<String, dynamic> json) =>
      _$DiscountMarkFromJson(json);

  static const none = DiscountMark(inUse: false, offer: false);

  bool get shown => inUse || offer;
}

const _conditionItemQty = 'ITEM_QTY';
const _conditionTransactionAmount = 'TRANSACTION_AMOUNT';
const _resultItemDiscount = 'ITEM_DISCOUNT';
const _resultTransactionDiscount = 'TRANSACTION_DISCOUNT';
const _scopeAll = 'ALL';

// A rule the engine would drop before trying it never lands, so it is never offered either: a
// condition a person vouches for on a rule nobody can pick, a formula with no step, a threshold
// of 0.
bool _canEverLand(POSPromotionRule r) {
  final ct = r.conditionType;
  if (ct == _conditionItemQty) {
    if (r.minQty <= 0) return false;
  } else if (ct == _conditionTransactionAmount) {
    if (r.minAmount <= 0) return false;
  } else if (!r.isManual) {
    return false;
  }
  return switch (parsePromotionFormula(r.formula)) {
    DiscountFormulaParsed(:final formula) => formula.steps.isNotEmpty,
    DiscountFormulaRejected() => false,
  };
}

// The item side of a line as the engine's target sets read it.
PromoLine _itemOf(CartLine l) => PromoLine(
      key: l.id,
      productId: l.product.id,
      categoryId: l.product.categoryId ?? '',
      brandId: l.product.merekId ?? '',
      quantity: l.qty,
      price: 0,
      isAddon: isAddonLine(l),
    );

num _baseUnits(CartLine l) {
  final ratio = l.product.unit?.conversionRatio ?? 1;
  return l.qty * (ratio > 0 ? ratio : 1);
}

typedef _Held = ({String promotionId, String name});

/// Every promotion that applies here and now for each line and for the transaction, with where
/// it stands, so the till can show the ones not reached yet ("buy one more") next to the ones in
/// use. [evaluated] is [applyCartPromotions]' result for the same [rules] and [ctx].
///
/// A promotion the cashier took off is left out (the released list offers it back), as is one
/// out of schedule or one that can never land. A line promotion is listed on the lines its
/// result covers (with a price and a quantity, as the engine needs). Quantities are counted in
/// base units over every line the condition covers. A capped result whose line also counts
/// toward the condition needs its cap on top of the minimum, since the units it gives away do
/// not count (buy 2, the third free, needs 3). Rules keep the order they were synced in.
PromotionOffers promotionOffers(
  CartPromotionResult evaluated,
  List<POSPromotionRule>? rules,
  PromotionContext ctx,
) {
  final lines = [
    for (final l in evaluated.lines)
      if (l.qty > 0) l,
  ];
  if (rules == null || rules.isEmpty || lines.isEmpty) {
    return const PromotionOffers();
  }
  final excluded = ctx.excludedPromotionIds.toSet();
  final picked = ctx.manualPromotionIds.toSet();
  final live = [
    for (final r in rules)
      if (!excluded.contains(r.id) &&
          promotionScheduleApplies(r, ctx) &&
          _canEverLand(r))
        r,
  ];
  final stackable = {for (final r in rules) r.id: r.isStackable};
  final engines = {for (final r in live) r.id: promoRuleFromSync(r)};
  final items = {for (final l in lines) l.id: _itemOf(l)};
  final preferences = POSPreferences(
    requireShift: false,
    taxEnabled: ctx.taxEnabled,
    priceIncludesTax: ctx.taxInclusive,
  );
  final total = roundMoney2(
    totalsOfLines(lines, preferences: preferences).grandTotal,
  );

  PromotionOffer offer(
    POSPromotionRule r,
    PromotionOfferStatus status, [
    PromotionOfferReason? reason,
  ]) =>
      PromotionOffer(
        promotionId: r.id,
        name: r.name,
        conditionNote: r.conditionNote,
        status: status,
        reason: reason,
      );

  // The condition not reached, or null when it is. extra is what a capped result takes out of it.
  PromotionOfferReason? unmet(POSPromotionRule r, num extra) {
    final engine = engines[r.id]!;
    if (r.conditionType == _conditionItemQty) {
      num have = 0;
      for (final l in lines) {
        if (engine.condition.matches(items[l.id]!)) have += _baseUnits(l);
      }
      final need = engine.minQty + extra;
      if (have >= need) return null;
      final c = engine.condition;
      final plainProducts =
          c.scope != _scopeAll && c.categories.isEmpty && c.brands.isEmpty;
      return PromotionOfferReason.minQty(
        need: need,
        have: have,
        productIds: plainProducts ? [...r.condition.products] : const [],
      );
    }
    if (r.conditionType == _conditionTransactionAmount) {
      if (total >= engine.minAmount) return null;
      return PromotionOfferReason.minAmount(
          need: engine.minAmount, have: total);
    }
    return null;
  }

  // The first promotion already held that this one cannot be combined with, by name.
  String? blocker(POSPromotionRule r, List<_Held> held) {
    for (final p in held) {
      if (stackable[p.promotionId] == false) return p.name;
    }
    if (!r.isStackable && held.isNotEmpty) return held.first.name;
    return null;
  }

  PromotionOffer standing(
    POSPromotionRule r,
    List<_Held> held,
    num extra,
    bool elsewhere, [
    bool free = false,
  ]) {
    if (held.any((p) => p.promotionId == r.id)) {
      return offer(r, PromotionOfferStatus.applied);
    }
    // A hand-picked one is only offered when picking it would land it: one not reached, kept off
    // by a promotion already held, or on a line the promotions already made free (the engine
    // skips a line with nothing left to take off) says so before it is picked, as after.
    final missing = unmet(r, extra);
    if (missing != null) return offer(r, PromotionOfferStatus.unmet, missing);
    final name = blocker(r, held);
    if (name != null) {
      return offer(
        r,
        PromotionOfferStatus.blocked,
        PromotionOfferReason.notCombinable(promotionName: name),
      );
    }
    if (free) {
      return offer(
        r,
        PromotionOfferStatus.blocked,
        const PromotionOfferReason.notApplied(),
      );
    }
    if (r.isManual && !picked.contains(r.id)) {
      return offer(r, PromotionOfferStatus.available);
    }
    return offer(
      r,
      PromotionOfferStatus.blocked,
      elsewhere
          ? const PromotionOfferReason.otherLine()
          : const PromotionOfferReason.notApplied(),
    );
  }

  final lineRules = [
    for (final r in live)
      if (r.resultType == _resultItemDiscount) r,
  ];
  final out = <String, List<PromotionOffer>>{};
  for (final l in lines) {
    if (linePrice(l) <= 0) continue;
    final item = items[l.id]!;
    final held = [
      for (final p in l.promotions ?? const <AppliedLinePromo>[])
        (promotionId: p.promotionId, name: p.name),
    ];
    // The promotions held take the whole line: nothing is left for another one.
    final heldOff = (l.promotions ?? const <AppliedLinePromo>[])
        .fold<num>(0, (sum, p) => sum + p.discountAmount);
    final free = held.isNotEmpty && heldOff >= l.qty * linePrice(l) - 0.005;
    final list = <PromotionOffer>[];
    for (final r in lineRules) {
      final engine = engines[r.id]!;
      if (!engine.result.matches(item)) continue;
      final extra =
          engine.maxDiscountedQty > 0 && engine.condition.matches(item)
              ? engine.maxDiscountedQty
              : 0;
      final elsewhere = lines.any(
        (o) =>
            o.id != l.id &&
            (o.promotions ?? const <AppliedLinePromo>[])
                .any((p) => p.promotionId == r.id),
      );
      list.add(standing(r, held, extra, elsewhere, free));
    }
    if (list.isNotEmpty) out[l.id] = list;
  }

  final transactionHeld = [
    for (final p in evaluated.transactionPromotions)
      (promotionId: p.promotionId, name: p.name),
  ];
  // A transaction promotion does not reach an item holding a promotion that combines with no
  // other; with every priced item held there is nothing for it to take off.
  final priced = [
    for (final l in lines)
      if (linePrice(l) > 0) l,
  ];
  final allHeldAlone = priced.isNotEmpty &&
      priced.every(
        (l) => (l.promotions ?? const <AppliedLinePromo>[])
            .any((p) => stackable[p.promotionId] == false),
      );
  final transaction = <PromotionOffer>[];
  final byTransaction = <String, PromotionOffer>{};
  for (final r in live) {
    if (r.resultType != _resultTransactionDiscount) continue;
    final base = standing(r, transactionHeld, 0, false);
    final o = allHeldAlone &&
            base.status != PromotionOfferStatus.applied &&
            base.status != PromotionOfferStatus.unmet &&
            base.reason is! PromotionOfferNotCombinable
        ? offer(
            r,
            PromotionOfferStatus.blocked,
            const PromotionOfferReason.allNotCombinable(),
          )
        : base;
    transaction.add(o);
    byTransaction[r.id] = o;
  }

  // A hand-picked line promotion stands for the whole basket: in use when it is on any line,
  // kept off when every item it covers holds a promotion it cannot join or cannot take it for
  // another reason (picking it would change nothing), offered while it can still land, and
  // otherwise picked but landing nowhere, so not in use.
  final manual = <PromotionOffer>[];
  for (final r in live) {
    if (!r.isManual) continue;
    final trx = byTransaction[r.id];
    if (trx != null) {
      manual.add(trx);
      continue;
    }
    if (r.resultType != _resultItemDiscount) continue;
    final onLines = [
      for (final list in out.values)
        for (final o in list)
          if (o.promotionId == r.id) o,
    ];
    final missing = unmet(r, 0);
    if (onLines.any((o) => o.status == PromotionOfferStatus.applied)) {
      manual.add(offer(r, PromotionOfferStatus.applied));
    } else if (missing != null) {
      manual.add(offer(r, PromotionOfferStatus.unmet, missing));
    } else if (onLines.isNotEmpty &&
        onLines.every((o) => o.reason is PromotionOfferNotCombinable)) {
      manual.add(
        offer(
          r,
          PromotionOfferStatus.blocked,
          const PromotionOfferReason.allNotCombinable(),
        ),
      );
    } else if (onLines.isNotEmpty &&
        onLines.every((o) => o.status == PromotionOfferStatus.blocked)) {
      manual.add(
        offer(
          r,
          PromotionOfferStatus.blocked,
          const PromotionOfferReason.notApplied(),
        ),
      );
    } else if (!picked.contains(r.id)) {
      manual.add(offer(r, PromotionOfferStatus.available));
    } else {
      manual.add(
        offer(
          r,
          PromotionOfferStatus.blocked,
          const PromotionOfferReason.notApplied(),
        ),
      );
    }
  }
  return PromotionOffers(transaction: transaction, lines: out, manual: manual);
}

/// A line's discount button: in use while the line holds a promotion, a starting discount or
/// the cashier's own step; an offer while a promotion for its item is AVAILABLE or UNMET,
/// whatever the line already holds. [offers] may be null while promotions are off.
DiscountMark lineDiscountMark(PromotionOffers? offers, CartLine line) =>
    DiscountMark(
      inUse: (line.promotions?.isNotEmpty ?? false) ||
          line.initialDiscount != null ||
          (line.discountFormula?.isNotEmpty ?? false) ||
          (line.discountPercent ?? 0) > 0 ||
          (line.discountAmount ?? 0) > 0,
      offer: (offers?.lines[line.id] ?? const <PromotionOffer>[]).any(
        (o) =>
            o.status == PromotionOfferStatus.available ||
            o.status == PromotionOfferStatus.unmet,
      ),
    );

/// The transaction's promotions button, read off what its dialog lists (the transaction
/// promotions and every hand-picked one): in use while one takes something off; an offer while
/// one can be added now. A picked one that lands nowhere is neither.
DiscountMark transactionPromotionMark(PromotionOffers? offers) {
  final list = [
    ...?offers?.transaction,
    ...?offers?.manual,
  ];
  return DiscountMark(
    inUse: list.any((o) => o.status == PromotionOfferStatus.applied),
    offer: list.any((o) => o.status == PromotionOfferStatus.available),
  );
}
