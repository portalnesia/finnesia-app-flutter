/*
 * Copyright (c) Portalnesia - All Rights Reserved
 * Unauthorized copying of this file, via any medium is strictly prohibited
 * Proprietary and confidential
 * Written by Putu Aditya <aditya@portalnesia.com>
 */

import 'package:flutter/material.dart';
import 'package:intl/intl.dart';
import 'package:pn_pos/src/format.dart';
import 'package:pn_pos/src/pos_cart.dart';
import 'package:pn_types/src/product.dart';
import 'package:pn_ui/src/layout/window_class.dart';
import 'package:pn_ui/src/theme/app_theme.dart';
import 'package:pn_ui/src/theme/tokens.dart';
import 'package:pn_ui/src/widgets/money_text.dart';
import 'package:pos/l10n/app_localizations.dart';
import 'package:pos/screens/till/cart_pane.dart' show CartUnitOptions;
import 'package:pos/screens/till/pos_sheet.dart';
import 'package:pos/till/cart_controller.dart';

// The content of a unit is kept to four decimals, one more than `formatCount` writes.
final _amount = NumberFormat.decimalPattern(posNumberLocale)
  ..maximumFractionDigits = 4;

/// The names of the units on a cart's products, kept after a product loses one: the line still in
/// it has only the id left.
///
/// Kept with the cart and not with the pane: a phone builds the pane again each time its sheet
/// opens, and a unit is most often lost while the payment screen covers it.
class LineUnitNames {
  LineUnitNames._();

  static final _ofCart = Expando<LineUnitNames>();

  factory LineUnitNames.of(CartController cart) =>
      _ofCart[cart] ??= LineUnitNames._();

  final _names = <String, String>{};

  void remember(Iterable<CartLine> lines) {
    for (final CartLine(:product) in lines) {
      _keep(product.unitId, product.unit?.name);
      for (final u in product.units ?? const <ProductOtherUnit>[]) {
        _keep(u.unitId, u.unit?.name);
      }
    }
  }

  void _keep(String unitId, String? name) {
    if (name != null && name.isNotEmpty) _names[unitId] = name;
  }

  /// The name of the unit [line] is sold in, null when it was never known.
  String? of(CartLine line) {
    final unit = lineUnit(line);
    final name = unit.unit?.name ?? '';
    return name.isNotEmpty ? name : _names[unit.unitId];
  }
}

// A visit charge keeps the unit its worker gave it. A line in another unit can always go back, even
// when the product has only its own left.
bool _canChange(CartLine line) =>
    line.addon == null &&
    line.charge == null &&
    (unitsForSale(line.product).length > 1 || !lineUnit(line).isOwn);

/// Whether [line] shows its unit beside its price, in [LineUnitPrice]. Any other line shows the
/// price alone.
bool showsLineUnit(CartLine line, CartUnitOptions? units) =>
    !lineUnit(line).isOwn || (units != null && _canChange(line));

/// The price of a line with its unit, and what the line comes to in the product's own. With units to
/// choose from, the whole row opens them.
class LineUnitPrice extends StatelessWidget {
  const LineUnitPrice({
    super.key,
    required this.line,
    required this.cart,
    required this.names,
    required this.units,
  });

  final CartLine line;
  final CartController cart;
  final LineUnitNames names;
  final CartUnitOptions? units;

  // Of a box that has become the product's own unit, the unit it was counted in is not known any
  // more.
  String? _baseText(L10n l10n) {
    final unit = lineUnit(line);
    final base = line.product.unit?.name ?? '';
    return unit.unitId == line.product.unitId ||
            unit.factor == 1 ||
            line.qty == 0 ||
            base.isEmpty
        ? null
        : l10n.unitBase(_amount.format(lineBaseQty(line)), base);
  }

  @override
  Widget build(BuildContext context) {
    final l10n = L10n.of(context);
    final pn = context.pn;
    final muted = Theme.of(context).textTheme.bodySmall!
        .copyWith(color: pn.inkMuted);
    final name = names.of(line);
    final price = formatCurrency(linePrice(line));
    final text = name == null ? price : '$price / $name';
    final base = _baseText(l10n);
    final units = this.units;
    final change = units != null && _canChange(line);

    final words = Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      mainAxisAlignment: MainAxisAlignment.center,
      children: [
        Row(
          children: [
            Flexible(child: Text(text, style: muted)),
            if (change)
              Icon(Icons.arrow_drop_down, size: 20, color: pn.inkMuted),
          ],
        ),
        if (base != null) Text(base, style: muted),
      ],
    );
    if (!change) return words;
    void pick() => _pick(context, units);
    return Semantics(
      container: true,
      button: true,
      label: l10n.unitChange(text, line.product.name),
      value: base,
      // The tap of the row below is left out with its texts.
      onTap: pick,
      excludeSemantics: true,
      child: InkWell(
        key: Key('line-unit-${line.id}'),
        onTap: pick,
        child: ConstrainedBox(
          constraints: const BoxConstraints(
            minWidth: double.infinity,
            minHeight: PnTouch.min,
          ),
          child: Padding(
            padding: const EdgeInsets.symmetric(vertical: 4),
            child: words,
          ),
        ),
      ),
    );
  }

  Future<void> _pick(BuildContext context, CartUnitOptions units) async {
    final picked = await showLineUnitSheet(
      context,
      cart: cart,
      line: line,
      priceOf: units.priceOf,
    );
    if (picked != null) units.onChange(line.id, picked);
  }
}

/// What changed about the unit of a line since it was added, and how to go on. Draws nothing for a
/// line whose unit is as it was.
class LineUnitNotice extends StatelessWidget {
  const LineUnitNotice({
    super.key,
    required this.line,
    required this.names,
    required this.units,
  });

  final CartLine line;
  final LineUnitNames names;
  final CartUnitOptions? units;

  @override
  Widget build(BuildContext context) {
    final stale = line.addon == null ? staleLineUnit(line) : null;
    if (stale == null) return const SizedBox.shrink();
    final l10n = L10n.of(context);
    final error = Theme.of(context).textTheme.bodySmall!
        .copyWith(color: Theme.of(context).colorScheme.error);
    final name = names.of(line);
    // The till never sells a bundle in another unit, whatever units the product still lists.
    final isBundle =
        line.bundleComponents != null ||
        line.product.type == ProductType.bundle;
    final (text, take) = switch (stale) {
      StaleContent(:final factor) when !isBundle => _changed(
        l10n,
        name ?? '',
        factor,
      ),
      _ when line.charge != null => (l10n.unitRemovedCharge, null),
      _ when name != null => (l10n.unitRemoved(name), null),
      _ => (l10n.unitRemovedUnnamed, null),
    };
    final units = this.units;
    return Container(
      key: Key('line-unit-notice-${line.id}'),
      width: double.infinity,
      padding: const EdgeInsets.only(top: 4),
      child: Wrap(
        spacing: 8,
        runSpacing: 4,
        alignment: WrapAlignment.spaceBetween,
        crossAxisAlignment: WrapCrossAlignment.center,
        children: [
          Text(text, style: error),
          if (take != null && units != null)
            OutlinedButton(
              key: Key('line-unit-take-${line.id}'),
              style: OutlinedButton.styleFrom(
                minimumSize: const Size(0, PnTouch.min),
                padding: const EdgeInsets.symmetric(
                  horizontal: 12,
                  vertical: 8,
                ),
              ),
              onPressed: () => units.onUseLatest(line.id),
              child: Text(take, textAlign: TextAlign.center),
            ),
        ],
      ),
    );
  }

  (String, String?) _changed(L10n l10n, String name, num now) {
    final base = line.product.unit?.name ?? '';
    final unit = lineUnit(line);
    if (unit.unitId == line.product.unitId) {
      return (
        l10n.unitNowOwn(base, _amount.format(unit.factor)),
        l10n.unitTakeOwn(base),
      );
    }
    final quantity = _amount.format(now);
    return (l10n.unitNow(name, quantity, base), l10n.unitTake(quantity));
  }
}

/// Asks which unit [line] is sold in: each with what it holds and what it costs. Resolves to null
/// when it was closed, or when the unit the line is in already was picked.
///
/// A sheet on a phone and a dialog on a wider window, like the number dialog of a line.
Future<CartUnit?> showLineUnitSheet(
  BuildContext context, {
  required CartController cart,
  required CartLine line,
  required num Function(CartLine line, CartUnit unit) priceOf,
}) {
  Widget body(BuildContext _) =>
      _LineUnitSheet(cart: cart, line: line, priceOf: priceOf);
  if (context.windowClass == WindowClass.compact) {
    return showPosSheet<CartUnit>(context, heightFactor: 0.6, builder: body);
  }
  return showDialog<CartUnit>(
    context: context,
    builder: (context) => Dialog(
      clipBehavior: Clip.antiAlias,
      child: ConstrainedBox(
        constraints: const BoxConstraints(
          maxWidth: PnDialog.width,
          maxHeight: 640,
        ),
        child: body(context),
      ),
    ),
  );
}

class _LineUnitSheet extends StatelessWidget {
  const _LineUnitSheet({
    required this.cart,
    required this.line,
    required this.priceOf,
  });

  final CartController cart;
  final CartLine line;
  final num Function(CartLine line, CartUnit unit) priceOf;

  @override
  Widget build(BuildContext context) => Column(
    mainAxisSize: MainAxisSize.min,
    crossAxisAlignment: CrossAxisAlignment.stretch,
    children: [
      PosSheetHeader(title: L10n.of(context).unitPickTitle),
      Flexible(
        child: SingleChildScrollView(
          padding: const EdgeInsets.only(bottom: 8),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              // Not in the header, which is one height whatever the length of a name.
              Padding(
                padding: const EdgeInsets.fromLTRB(16, 12, 16, 4),
                child: Text(
                  line.product.name,
                  style: Theme.of(context).textTheme.titleSmall,
                ),
              ),
              // The line as the cart has it now: a price sync or a changed unit can land while the
              // sheet is open.
              ListenableBuilder(
                listenable: cart,
                builder: (context, _) {
                  final live = cart.lines
                      .where((l) => l.id == line.id)
                      .firstOrNull;
                  return _choices(context, live ?? line);
                },
              ),
            ],
          ),
        ),
      ),
    ],
  );

  Widget _choices(BuildContext context, CartLine line) {
    final l10n = L10n.of(context);
    final base = line.product.unit?.name ?? '';
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        for (final u in unitsForSale(line.product))
          if (CartUnit(unitId: u.unitId, factor: u.factor) case final unit)
            _UnitRow(
              key: Key('unit-choice-${u.unitId}'),
              name: u.name,
              holds: u.unitId == line.product.unitId
                  ? null
                  : l10n.unitHolds(_amount.format(u.factor), base),
              price: formatCurrency(priceOf(line, unit)),
              selected: _isIn(line, unit),
              onTap: () =>
                  Navigator.of(context).pop(_isIn(line, unit) ? null : unit),
            ),
      ],
    );
  }

  static bool _isIn(CartLine line, CartUnit unit) => sameLineUnit(
    line,
    line.copyWith(unitId: unit.unitId, unitFactor: unit.factor),
  );
}

/// One unit to pick: the whole row is the target.
class _UnitRow extends StatelessWidget {
  const _UnitRow({
    super.key,
    required this.name,
    required this.holds,
    required this.price,
    required this.selected,
    required this.onTap,
  });

  final String name;
  final String? holds;
  final String price;
  final bool selected;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context).textTheme;
    final pn = context.pn;
    final holds = this.holds;
    return Semantics(
      inMutuallyExclusiveGroup: true,
      checked: selected,
      child: InkWell(
        onTap: onTap,
        child: ConstrainedBox(
          constraints: const BoxConstraints(minHeight: PnTouch.primary),
          child: Padding(
            padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
            child: Row(
              children: [
                Icon(
                  selected
                      ? Icons.radio_button_checked
                      : Icons.radio_button_unchecked,
                  color: selected
                      ? Theme.of(context).colorScheme.primary
                      : pn.inkMuted,
                ),
                const SizedBox(width: 12),
                Expanded(
                  flex: 3,
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      Text(name, style: theme.bodyLarge),
                      if (holds != null)
                        Text(
                          holds,
                          style: theme.bodySmall!.copyWith(color: pn.inkMuted),
                        ),
                    ],
                  ),
                ),
                const SizedBox(width: 12),
                Expanded(
                  flex: 2,
                  child: MoneyText(price, style: theme.bodyMedium),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
