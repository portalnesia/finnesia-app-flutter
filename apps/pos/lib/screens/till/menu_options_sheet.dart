/*
 * Copyright (c) Portalnesia - All Rights Reserved
 * Unauthorized copying of this file, via any medium is strictly prohibited
 * Proprietary and confidential
 * Written by Putu Aditya <aditya@portalnesia.com>
 */

import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:pn_pos/src/format.dart';
import 'package:pn_pos/src/js_compat.dart';
import 'package:pn_pos/src/pos_addon.dart';
import 'package:pn_pos/src/pos_cart.dart';
import 'package:pn_pos/src/pos_product_stock.dart';
import 'package:pn_pos/src/pos_promotion.dart';
import 'package:pn_pos/src/pos_variant.dart';
import 'package:pn_types/src/addon.dart';
import 'package:pn_types/src/product.dart';
import 'package:pn_ui/src/layout/window_class.dart';
import 'package:pn_ui/src/theme/app_theme.dart';
import 'package:pn_ui/src/theme/tokens.dart';
import 'package:pos/l10n/app_localizations.dart';
import 'package:pos/screens/till/pos_sheet.dart';
import 'package:pos/till/menu_options.dart';

/// What the cashier picked for one menu. [product] is what is sold: the variant picked, or the
/// product itself. [qty] and [note] are the new line's; they mean nothing for a menu that is
/// changed.
typedef MenuOptionsOrder = ({
  Product product,
  MenuSelection selection,
  num qty,
  String note,
});

/// A menu already in the cart: its picks, the names no longer offered, and how many it is.
typedef MenuOptionsEdit = ({List<MenuPick> picks, List<String> gone, num qty});

/// Asks what a menu is ordered with: which variant when [product] is the row of a variant group,
/// its add-on groups, then how many and a note. With [edit] it changes a menu in the cart, whose
/// quantity and note stay on its own line there.
///
/// [groupsOf] answers the groups a product offers (`menuOptionGroups`), [products] are the ones the
/// options sell, [stock] what is on hand as the catalogue shows it (null while not known), [pricing]
/// what the cart prices its lines with. [unit] is the unit the menu is rung up in, or is in already;
/// null for the product's own. Resolves to null when it was closed without saving.
///
/// A sheet up to a tablet and a dialog on a wide screen, like the number dialog: a sheet that is
/// as wide as a desktop window leaves the options far from the thumb and the eye.
Future<MenuOptionsOrder?> showMenuOptionsSheet(
  BuildContext context, {
  required Product product,
  required List<AddonGroup> Function(String productId) groupsOf,
  required List<Product> products,
  Map<String, num>? stock,
  ValueListenable<PriceCartContext?>? pricing,
  MenuOptionsEdit? edit,
  CartUnit? unit,
}) {
  Widget body(BuildContext _) => MenuOptionsSheet(
    product: product,
    unit: unit,
    groupsOf: groupsOf,
    products: products,
    stock: stock,
    pricing: pricing,
    edit: edit,
  );
  if (context.windowClass == WindowClass.wide) {
    return showDialog<MenuOptionsOrder>(
      context: context,
      builder: (context) => Dialog(
        clipBehavior: Clip.antiAlias,
        child: ConstrainedBox(
          constraints: const BoxConstraints(
            maxWidth: PnDialog.width,
            maxHeight: 720,
          ),
          child: body(context),
        ),
      ),
    );
  }
  return showPosSheet<MenuOptionsOrder>(
    context,
    heightFactor: 0.92,
    // The sheet is not lifted by the keyboard on its own: its bottom edge is taken in, so the
    // button stays above the keys and only the list gives way.
    builder: (context) => Padding(
      padding: EdgeInsets.only(bottom: MediaQuery.viewInsetsOf(context).bottom),
      child: body(context),
    ),
  );
}

/// The body of the panel, for a sheet or a dialog. Pops a [MenuOptionsOrder] on save.
class MenuOptionsSheet extends StatefulWidget {
  const MenuOptionsSheet({
    super.key,
    required this.product,
    required this.groupsOf,
    required this.products,
    this.stock,
    this.pricing,
    this.edit,
    this.unit,
  });

  final Product product;
  final CartUnit? unit;
  final List<AddonGroup> Function(String productId) groupsOf;
  final List<Product> products;
  final Map<String, num>? stock;
  final ValueListenable<PriceCartContext?>? pricing;
  final MenuOptionsEdit? edit;

  @override
  State<MenuOptionsSheet> createState() => _MenuOptionsSheetState();
}

class _MenuOptionsSheetState extends State<MenuOptionsSheet> {
  static final _noPricing = ValueNotifier<PriceCartContext?>(null);

  final _note = TextEditingController();
  late final List<Product> _variants = variantsOf(widget.product);
  late final List<VariantOption> _kinds = _variants.isEmpty
      ? const []
      : widget.product.variantGroup?.options ?? const [];
  late VariantPicks _variantPicks = initialPicks(_kinds, _variants);

  /// Kept whole when the variant changes: a pick of a group the variant does not offer counts for
  /// nothing, and is back once a variant that offers it is.
  late List<MenuPick> _picks = widget.edit?.picks ?? const [];
  late num _qty = widget.edit?.qty ?? 1;
  late final Map<String, Product> _products = {
    for (final p in widget.products) p.id: p,
  };

  @override
  void dispose() {
    _note.dispose();
    super.dispose();
  }

  /// What is sold with the picks so far; null while the variant is not complete.
  Product? get _chosen =>
      _variants.isEmpty ? widget.product : variantFor(_variants, _variantPicks);

  /// The groups to pick from. Before the variant is known only what every variant offers can be
  /// asked.
  List<AddonGroup> _groupsFor(Product? chosen) => chosen == null
      ? groupsInAll([for (final v in _variants) widget.groupsOf(v.id)])
      : widget.groupsOf(chosen.id);

  void _pickVariant(int kind, String value) => setState(
    () => _variantPicks = pickValue(
      _kinds,
      _variants,
      _variantPicks,
      kind,
      value,
    ),
  );

  void _pick(AddonGroup group, String optionId, num quantity) =>
      setState(() => _picks = setPick(group, _picks, optionId, quantity));

  void _clear(AddonGroup group) => setState(
    () => _picks = [
      for (final p in _picks)
        if (p.groupId != group.id) p,
    ],
  );

  void _save(Product product) => Navigator.of(context).pop((
    product: product,
    selection: menuSelection(_groupsFor(product), widget.products, _picks),
    qty: _qty,
    note: _note.text,
  ));

  String? _issueText(L10n l10n, List<AddonGroup> groups) {
    final kind = missingKinds(_kinds, _variantPicks).firstOrNull;
    if (kind != null) return l10n.menuVariantPick(kind);
    final issue = selectionIssues(groups, _picks).firstOrNull;
    if (issue == null) return null;
    final group = groups.firstWhere((g) => g.id == issue.groupId).name;
    return switch (issue.code) {
      SelectionIssueCode.min => l10n.menuOptionsNeedMore(
        issue.need - issue.have,
        group,
      ),
      SelectionIssueCode.max => l10n.menuOptionsTooMany(
        issue.have - issue.need,
        group,
      ),
    };
  }

  @override
  Widget build(BuildContext context) {
    final l10n = L10n.of(context);
    final edit = widget.edit;
    final chosen = _chosen;
    final groups = _groupsFor(chosen);
    return ValueListenableBuilder<PriceCartContext?>(
      valueListenable: widget.pricing ?? _noPricing,
      builder: (context, pricing, _) {
        final prices = menuPanelPrices(
          chosen ?? widget.product,
          groups,
          widget.products,
          _picks,
          _qty,
          pricing: pricing,
          unit: widget.unit,
        );
        final byVariant = variantPrices(_variants, _qty, pricing: pricing);
        final card = variantCard(
          widget.product,
          (p) => byVariant[p.id] ?? prices.menu,
        );
        final name = card.name;
        final total = formatCurrency(prices.total);
        return Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            PosSheetHeader(
              title: edit == null ? name : l10n.menuOptionsEdit(name),
            ),
            Expanded(
              child: SingleChildScrollView(
                key: const Key('menu-options-list'),
                padding: const EdgeInsets.all(16),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    _Intro(
                      price: chosen == null
                          ? [
                              if (card.priceVaries) l10n.tillGridPriceFrom,
                              formatCurrency(card.price),
                            ].join(' ')
                          : [
                              formatCurrency(prices.menu),
                              ?prices.unit,
                            ].join(' / '),
                      variant: _variants.isEmpty ? null : chosen?.name,
                      name: name,
                      edit: edit,
                    ),
                    for (var kind = 0; kind < _kinds.length; kind++)
                      _Kind(
                        kinds: _kinds,
                        kind: kind,
                        variants: _variants,
                        picks: _variantPicks,
                        stock: widget.stock,
                        prices: byVariant,
                        onPick: (value) => _pickVariant(kind, value),
                      ),
                    for (final group in groups)
                      _Group(
                        group: group,
                        picks: _picks,
                        products: _products,
                        stock: widget.stock,
                        prices: prices.options,
                        onPick: (optionId, quantity) =>
                            _pick(group, optionId, quantity),
                        onClear: () => _clear(group),
                      ),
                    if (edit == null) ...[
                      const SizedBox(height: 24),
                      _MenuQty(
                        name: name,
                        qty: _qty,
                        onChanged: (qty) => setState(() => _qty = qty),
                      ),
                      const SizedBox(height: 16),
                      TextField(
                        key: const Key('menu-options-note'),
                        controller: _note,
                        textCapitalization: TextCapitalization.sentences,
                        textInputAction: TextInputAction.done,
                        // The limit the checkout takes; the server rejects a longer note.
                        maxLength: maxLineNoteLength,
                        decoration: InputDecoration(
                          labelText: l10n.tillLineNoteLabel,
                          hintText: l10n.tillLineNoteHint,
                        ),
                      ),
                    ],
                  ],
                ),
              ),
            ),
            _Footer(
              issue: _issueText(l10n, groups),
              label: chosen == null
                  ? l10n.menuVariantAdd
                  : edit == null
                  ? l10n.menuOptionsAdd(total)
                  : l10n.menuOptionsSave(total),
              onConfirm: chosen == null ? null : () => _save(chosen),
            ),
          ],
        );
      },
    );
  }
}

/// The menu's own price with the [variant] it is for, and for a menu being changed what the change
/// covers and what leaves.
class _Intro extends StatelessWidget {
  const _Intro({
    required this.price,
    required this.variant,
    required this.name,
    required this.edit,
  });

  final String price;
  final String? variant;
  final String name;
  final MenuOptionsEdit? edit;

  @override
  Widget build(BuildContext context) {
    final l10n = L10n.of(context);
    final theme = Theme.of(context).textTheme;
    final pn = context.pn;
    final edit = this.edit;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Text(
          [
            price,
            ?variant,
            if (edit != null && edit.qty > 1)
              l10n.menuOptionsEditAll(jsNumber(edit.qty), name),
          ].join(' · '),
          style: theme.bodyMedium!.copyWith(color: pn.inkMuted),
        ),
        if (edit != null && edit.gone.isNotEmpty)
          Padding(
            padding: const EdgeInsets.only(top: 12),
            child: DecoratedBox(
              key: const Key('menu-options-gone'),
              decoration: BoxDecoration(
                border: Border.all(color: pn.border),
                borderRadius: BorderRadius.circular(PnRadius.control),
              ),
              child: Padding(
                padding: const EdgeInsets.all(12),
                child: Text(
                  l10n.menuOptionsGone(edit.gone.join(', ')),
                  style: theme.bodyMedium,
                ),
              ),
            ),
          ),
      ],
    );
  }
}

/// Without a stock answer yet nothing is called sold out.
bool _isSoldOut(Product? product, Map<String, num>? stock) {
  final type = product?.type;
  if (stock == null || product == null || type == null) return false;
  final onHand = resolveProductStockBadge(type, stock[product.id]).quantity;
  return onHand != null && onHand <= 0;
}

/// A group of the panel: its name, its rule, and its rows.
class _Section extends StatelessWidget {
  const _Section({
    required this.name,
    required this.rule,
    required this.children,
  });

  final String name;
  final String rule;
  final List<Widget> children;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context).textTheme;
    return Semantics(
      container: true,
      explicitChildNodes: true,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          const SizedBox(height: 20),
          Semantics(header: true, child: Text(name, style: theme.titleSmall)),
          Text(
            rule,
            style: theme.bodySmall!.copyWith(color: context.pn.inkMuted),
          ),
          ...children,
        ],
      ),
    );
  }
}

/// One kind of a variant group ("Ukuran") and the values it is sold in.
class _Kind extends StatelessWidget {
  const _Kind({
    required this.kinds,
    required this.kind,
    required this.variants,
    required this.picks,
    required this.stock,
    required this.prices,
    required this.onPick,
  });

  final List<VariantOption> kinds;
  final int kind;
  final List<Product> variants;
  final VariantPicks picks;
  final Map<String, num>? stock;
  final Map<String, num> prices;
  final ValueChanged<String> onPick;

  @override
  Widget build(BuildContext context) => _Section(
    name: kinds[kind].name,
    rule: L10n.of(context).menuOptionsPickExact(1),
    children: [
      for (final value in kindValues(kinds, variants, kind)) _value(value),
    ],
  );

  Widget _value(String value) {
    final sold = variantsWith(variants, picks, kind, value);
    // A price only where the value alone decides the variant; with more kinds it is the chosen
    // variant's, at the top.
    final price = kinds.length == 1 && sold.isNotEmpty
        ? prices[sold.first.id]
        : null;
    return _OptionRow(
      key: Key('menu-variant-$kind-$value'),
      name: value,
      priceText: price == null ? null : formatCurrency(price),
      soldOut: sold.isNotEmpty && sold.every((p) => _isSoldOut(p, stock)),
      single: true,
      selected: picks[kind] == value,
      onTap: valueOpen(variants, picks, kind, value)
          ? () => onPick(value)
          : null,
    );
  }
}

/// One add-on group: its name, its rule, and its options.
class _Group extends StatelessWidget {
  const _Group({
    required this.group,
    required this.picks,
    required this.products,
    required this.stock,
    required this.prices,
    required this.onPick,
    required this.onClear,
  });

  final AddonGroup group;
  final List<MenuPick> picks;
  final Map<String, Product> products;
  final Map<String, num>? stock;
  final Map<(String, String), num> prices;
  final void Function(String optionId, num quantity) onPick;
  final VoidCallback onClear;

  String _rule(L10n l10n) {
    final min = effectiveMin(group);
    final max = group.maxSelect;
    if (min == 0) {
      return max == null
          ? l10n.menuOptionsPickAny
          : l10n.menuOptionsPickUpTo(max);
    }
    if (max == null) return l10n.menuOptionsPickAtLeast(min);
    return max <= min
        ? l10n.menuOptionsPickExact(min)
        : l10n.menuOptionsPickRange(min, max);
  }

  @override
  Widget build(BuildContext context) {
    final l10n = L10n.of(context);
    final single = isSingleChoice(group);
    final count = pickCount(group, picks);
    final full = isGroupFull(group, picks);
    return _Section(
      name: group.name,
      rule: [
        _rule(l10n),
        if (!single && count > 0) l10n.menuOptionsPicked(count.toInt()),
      ].join(' · '),
      children: [
        if (single && effectiveMin(group) == 0)
          _OptionRow(
            key: Key('menu-option-none-${group.id}'),
            name: l10n.menuOptionsNone,
            single: true,
            selected: count == 0,
            onTap: onClear,
          ),
        for (final option in group.options)
          _option(l10n, option, single: single, full: full),
      ],
    );
  }

  Widget _option(
    L10n l10n,
    AddonOption option, {
    required bool single,
    required bool full,
  }) {
    final id = '${group.id}-${option.id}';
    final name = optionName(option, products);
    final priceText = _priceText(l10n, prices[(group.id, option.id)]);
    final soldOut = _isSoldOut(products[option.productId], stock);
    final quantity = pickQuantity(group, option.id, picks);
    if (group.allowQuantity && !single) {
      return _OptionStepper(
        id: id,
        name: name,
        priceText: priceText,
        soldOut: soldOut,
        quantity: quantity,
        canAdd: !full,
        onChanged: (next) => onPick(option.id, next),
      );
    }
    final selected = quantity > 0;
    return _OptionRow(
      key: Key('menu-option-$id'),
      name: name,
      priceText: priceText,
      soldOut: soldOut,
      single: single,
      selected: selected,
      // The boxes left go off once the group is full; one of a single choice replaces the other.
      onTap: single
          ? () => onPick(option.id, 1)
          : full && !selected
          ? null
          : () => onPick(option.id, selected ? 0 : 1),
    );
  }
}

/// An option's name, with "Habis" when none is left. It can still be sold, as in the catalogue.
class _OptionName extends StatelessWidget {
  const _OptionName({required this.name, required this.soldOut, this.style});

  final String name;
  final bool soldOut;
  final TextStyle? style;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context).textTheme;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      mainAxisSize: MainAxisSize.min,
      children: [
        Text(name, style: style ?? theme.bodyLarge),
        if (soldOut)
          Text(
            L10n.of(context).tillOutOfStock,
            style: theme.bodySmall!.copyWith(color: context.pn.errorText),
          ),
      ],
    );
  }
}

/// "+Rp 5.000", or "Gratis"; nothing for a text choice.
String? _priceText(L10n l10n, num? price) => switch (price) {
  null => null,
  0 => l10n.menuOptionsFree,
  _ => '+${formatCurrency(price)}',
};

/// One option taken or not: the whole row is the target. A radio's mark where the group takes one,
/// a box where it takes several.
class _OptionRow extends StatelessWidget {
  const _OptionRow({
    super.key,
    required this.name,
    required this.single,
    required this.selected,
    required this.onTap,
    this.priceText,
    this.soldOut = false,
  });

  final String name;
  final String? priceText;
  final bool soldOut;
  final bool single;
  final bool selected;
  final VoidCallback? onTap;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context).textTheme;
    final pn = context.pn;
    final off = onTap == null;
    final priceText = this.priceText;
    return Semantics(
      inMutuallyExclusiveGroup: single ? true : null,
      checked: selected,
      enabled: !off,
      child: InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(PnRadius.control),
        child: ConstrainedBox(
          constraints: const BoxConstraints(minHeight: PnTouch.min),
          child: Padding(
            padding: const EdgeInsets.symmetric(vertical: 8),
            child: Row(
              children: [
                Icon(
                  single
                      ? (selected
                            ? Icons.radio_button_checked
                            : Icons.radio_button_unchecked)
                      : (selected
                            ? Icons.check_box_outlined
                            : Icons.check_box_outline_blank),
                  color: selected
                      ? Theme.of(context).colorScheme.primary
                      : pn.inkMuted,
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: _OptionName(
                    name: name,
                    soldOut: soldOut,
                    style: off
                        ? theme.bodyLarge!.copyWith(color: pn.inkMuted)
                        : null,
                  ),
                ),
                if (priceText != null) ...[
                  const SizedBox(width: 12),
                  Text(
                    priceText,
                    style: theme.bodyMedium!.copyWith(color: pn.inkMuted),
                  ),
                ],
              ],
            ),
          ),
        ),
      ),
    );
  }
}

/// One option that may be taken more than once. The price sits under the name: beside it, a phone
/// has no room left for the three parts of the stepper.
class _OptionStepper extends StatelessWidget {
  const _OptionStepper({
    required this.id,
    required this.name,
    required this.priceText,
    required this.soldOut,
    required this.quantity,
    required this.canAdd,
    required this.onChanged,
  });

  final String id;
  final String name;
  final String? priceText;
  final bool soldOut;
  final num quantity;
  final bool canAdd;
  final ValueChanged<num> onChanged;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context).textTheme;
    final priceText = this.priceText;
    return Row(
      children: [
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              _OptionName(name: name, soldOut: soldOut),
              if (priceText != null)
                Text(
                  priceText,
                  style: theme.bodyMedium!.copyWith(color: context.pn.inkMuted),
                ),
            ],
          ),
        ),
        _Stepper(
          name: name,
          value: quantity,
          minusKey: Key('menu-option-minus-$id'),
          valueKey: Key('menu-option-qty-$id'),
          plusKey: Key('menu-option-plus-$id'),
          onMinus: quantity <= 0 ? null : () => onChanged(quantity - 1),
          onPlus: canAdd ? () => onChanged(quantity + 1) : null,
        ),
      ],
    );
  }
}

/// How many of the menu, with the picks above for each.
class _MenuQty extends StatelessWidget {
  const _MenuQty({
    required this.name,
    required this.qty,
    required this.onChanged,
  });

  final String name;
  final num qty;
  final ValueChanged<num> onChanged;

  @override
  Widget build(BuildContext context) => Row(
    children: [
      Expanded(
        child: Text(
          L10n.of(context).menuOptionsQty,
          style: Theme.of(context).textTheme.titleSmall,
        ),
      ),
      _Stepper(
        name: name,
        value: qty,
        minusKey: const Key('menu-options-minus'),
        valueKey: const Key('menu-options-qty'),
        plusKey: const Key('menu-options-plus'),
        onMinus: qty <= 1 ? null : () => onChanged(qty - 1),
        onPlus: () => onChanged(qty + 1),
      ),
    ],
  );
}

class _Stepper extends StatelessWidget {
  const _Stepper({
    required this.name,
    required this.value,
    required this.minusKey,
    required this.valueKey,
    required this.plusKey,
    required this.onMinus,
    required this.onPlus,
  });

  final String name;
  final num value;
  final Key minusKey;
  final Key valueKey;
  final Key plusKey;
  final VoidCallback? onMinus;
  final VoidCallback? onPlus;

  @override
  Widget build(BuildContext context) {
    final l10n = L10n.of(context);
    return Row(
      mainAxisSize: MainAxisSize.min,
      children: [
        IconButton(
          key: minusKey,
          tooltip: l10n.tillSplitBillDecrease(name),
          icon: const Icon(Icons.remove),
          onPressed: onMinus,
        ),
        SizedBox(
          width: 40,
          child: Text(
            jsNumber(value),
            key: valueKey,
            textAlign: TextAlign.center,
            style: Theme.of(context).textTheme.titleMedium,
          ),
        ),
        IconButton(
          key: plusKey,
          tooltip: l10n.tillSplitBillIncrease(name),
          icon: const Icon(Icons.add),
          onPressed: onPlus,
        ),
      ],
    );
  }
}

/// The save button, and over it the first thing that keeps it off.
class _Footer extends StatelessWidget {
  const _Footer({
    required this.issue,
    required this.label,
    required this.onConfirm,
  });

  final String? issue;
  final String label;
  final VoidCallback? onConfirm;

  @override
  Widget build(BuildContext context) {
    final pn = context.pn;
    final issue = this.issue;
    return DecoratedBox(
      decoration: BoxDecoration(
        border: Border(top: BorderSide(color: pn.border)),
      ),
      child: Padding(
        padding: const EdgeInsets.fromLTRB(16, 12, 16, 16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          mainAxisSize: MainAxisSize.min,
          children: [
            if (issue != null)
              Padding(
                padding: const EdgeInsets.only(bottom: 8),
                child: Semantics(
                  liveRegion: true,
                  child: Text(
                    issue,
                    key: const Key('menu-options-issue'),
                    style: Theme.of(context).textTheme.bodyMedium!
                        .copyWith(color: pn.inkMuted),
                  ),
                ),
              ),
            SizedBox(
              height: PnTouch.primary,
              child: FilledButton(
                key: const Key('menu-options-confirm'),
                onPressed: issue == null ? onConfirm : null,
                child: Text(label),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
