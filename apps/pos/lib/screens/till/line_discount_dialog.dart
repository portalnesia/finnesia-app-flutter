/*
 * Copyright (c) Portalnesia - All Rights Reserved
 * Unauthorized copying of this file, via any medium is strictly prohibited
 * Proprietary and confidential
 * Written by Putu Aditya <aditya@portalnesia.com>
 */

import 'package:flutter/material.dart';
import 'package:pn_pos/src/pos_cart.dart';
import 'package:pn_pos/src/discount_formula.dart' show formatDiscountNumber;
import 'package:pn_pos/src/format.dart';
import 'package:pn_pos/src/pos_escpos_format.dart' show receiptDiscountRowLabel;
import 'package:pn_pos/src/pos_receipt.dart';
import 'package:pn_ui/src/theme/app_theme.dart';
import 'package:pn_ui/src/theme/tokens.dart';
import 'package:pos/l10n/app_localizations.dart';
import 'package:pos/screens/till/discount_input.dart';
import 'package:pos/printer/receipt.dart' show receiptLabels;
import 'package:pos/screens/till/cart_pane.dart'
    show
        PromoList,
        PromoListRow,
        PromoOfferRow,
        exclusivePromotion,
        lineDiscountRows,
        lineOffers,
        linePromotionToggles,
        promoToggleButton;
import 'package:pos/screens/till/promotion_permissions.dart';
import 'package:pos/till/cart_controller.dart';

/// The discount of one basket line, as a percentage or an amount (`pos-cart-panel.tsx`'s line
/// discount dialog). What is typed goes into the cart at once, so the line and the totals behind
/// the dialog follow along; Close only closes.
///
/// Percent or amount, never both: the server applies the amount when it is present and ignores
/// the percentage, so keeping both would silently drop whichever the cashier thought they set.
/// Typing into one field empties the other.
///
/// A priced or promoted line lists its promotions and its starting discount above the fields,
/// each with what it takes off. They are not the cashier's to type: a cashier with
/// `promotion.override` may turn a promotion off (Batalkan) and on again (Gunakan), one with
/// `sales.initial_discount.override` may change the starting discount (Ubah) or cancel it and use
/// it again the same way, and each is logged for the server. While a promotion
/// that takes no other discount holds the line, the cashier's fields are replaced by a note
/// naming it.
///
/// [permissions] are read live: a permission that arrives while the dialog is open shows its
/// action at once.
Future<void> showLineDiscountDialog(
  BuildContext context, {
  required CartController cart,
  required CartLine line,
  PromotionPermissions permissions = PromotionPermissions.none,
}) => showDialog<void>(
  context: context,
  builder: (context) =>
      _LineDiscountDialog(cart: cart, line: line, permissions: permissions),
);

class _LineDiscountDialog extends StatefulWidget {
  const _LineDiscountDialog({
    required this.cart,
    required this.line,
    required this.permissions,
  });

  final CartController cart;
  final CartLine line;
  final PromotionPermissions permissions;

  @override
  State<_LineDiscountDialog> createState() => _LineDiscountDialogState();
}

class _LineDiscountDialogState extends State<_LineDiscountDialog> {
  late final _percent = TextEditingController(
    text: formatDiscountInput(widget.line.discountPercent),
  );
  late final _amount = TextEditingController(
    text: formatDiscountInput(widget.line.discountAmount),
  );
  final _percentFocus = FocusNode();
  final _amountFocus = FocusNode();

  @override
  void initState() {
    super.initState();
    selectAllOnFocus(_percentFocus, _percent);
    selectAllOnFocus(_amountFocus, _amount);
    // Left, the percent field shows what the line keeps, as the web fills it again from the
    // cart: 150 typed is 100 on the line, and reads 100.
    _percentFocus.addListener(() {
      if (!mounted || _percentFocus.hasFocus) return;
      final live = widget.cart.lines
          .where((l) => l.id == widget.line.id)
          .firstOrNull;
      if (live == null || _percent.text.isEmpty) return;
      _percent.text = formatDiscountInput(live.discountPercent);
    });
  }

  @override
  void dispose() {
    _percent.dispose();
    _amount.dispose();
    _percentFocus.dispose();
    _amountFocus.dispose();
    super.dispose();
  }

  void _setPercent(String text) {
    _amount.clear();
    widget.cart.setLineDiscount(
      widget.line.id,
      CartDiscountPercent(parseDiscountInput(text, percent: true)),
    );
  }

  void _setAmount(String text) {
    _percent.clear();
    widget.cart.setLineDiscount(
      widget.line.id,
      CartDiscountAmount(parseDiscountInput(text)),
    );
  }

  @override
  Widget build(BuildContext context) => ListenableBuilder(
    listenable: Listenable.merge([widget.cart, ?widget.permissions.changes]),
    builder: (context, _) {
      // The line as the cart has it now: taking a promotion off changes it under the dialog.
      final live = widget.cart.lines
          .where((l) => l.id == widget.line.id)
          .firstOrNull;
      return _build(context, live ?? widget.line);
    },
  );

  Widget _build(BuildContext context, CartLine line) {
    final l10n = L10n.of(context);
    final theme = Theme.of(context).textTheme;
    final exclusive = exclusivePromotion(line);
    final canOverridePromotion = widget.permissions.canOverridePromotion;
    final canOverrideInitialDiscount =
        widget.permissions.canOverrideInitialDiscount;
    // A cancelled starting discount is still named by the one the line has of its own, so
    // Gunakan says what comes back; while it is cancelled there is no figure.
    final cancelled =
        line.initialDiscount == null && line.initialDiscountOverridden == true;
    final original = cancelled
        ? widget.cart.originalInitialDiscount(line.id)
        : null;
    final initialRows = [
      for (final row
          in lineDiscountRows(
                original == null
                    ? line
                    : line.copyWith(initialDiscount: original),
              ) ??
              const <ReceiptDiscountRow>[])
        if (row is ReceiptInitialDiscountRow) row,
    ];
    final showInitial =
        line.initialDiscount != null ||
        (line.initialDiscountOverridden == true && canOverrideInitialDiscount);
    return AlertDialog(
      constraints: PnDialog.form,
      title: Text(l10n.tillLineDiscount),
      content: SingleChildScrollView(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Text(line.product.name, style: theme.titleSmall),
            const SizedBox(height: 8),
            PromoList(
              children: [
                for (final promo in linePromotionToggles(
                  widget.cart,
                  line,
                  canOverridePromotion: canOverridePromotion,
                ))
                  _PartRow(
                    title: promo.name,
                    amount: promo.amount,
                    actions: [
                      if (canOverridePromotion)
                        promoToggleButton(
                          l10n,
                          widget.cart,
                          promo,
                          key: Key('line-promo-toggle-${promo.id}'),
                          lineId: line.id,
                        ),
                    ],
                  ),
                // Not on the line yet: greyed out with what is missing, or Gunakan for a
                // hand-picked one.
                for (final offer in lineOffers(widget.cart, line))
                  PromoOfferRow(cart: widget.cart, offer: offer, bill: false),
                // Batalkan / Gunakan as for a promotion; a line with no starting discount of its
                // own has nothing to use again, only Ubah.
                if (showInitial)
                  _PartRow(
                    title: initialRows.isEmpty
                        ? null
                        : receiptDiscountRowLabel(
                            initialRows.first,
                            receiptLabels(l10n),
                          ),
                    amount: original == null
                        ? initialRows.firstOrNull?.amount
                        : null,
                    actions: [
                      if (canOverrideInitialDiscount) ...[
                        OutlinedButton(
                          key: const Key('initial-discount-change'),
                          onPressed: () => _changeInitial(context, line),
                          child: Text(l10n.tillInitialDiscountChange),
                        ),
                        if (line.initialDiscount != null)
                          OutlinedButton(
                            key: const Key('initial-discount-toggle'),
                            onPressed: () => widget.cart.changeInitialDiscount(
                              line.id,
                              null,
                            ),
                            child: Text(l10n.tillPromoCancel),
                          )
                        else if (original != null)
                          FilledButton(
                            key: const Key('initial-discount-toggle'),
                            onPressed: () =>
                                widget.cart.restoreInitialDiscount(line.id),
                            child: Text(l10n.tillPromoUse),
                          ),
                      ],
                    ],
                  ),
              ],
            ),
            const SizedBox(height: 12),
            if (exclusive != null)
              Text(
                l10n.tillPromoExclusiveLocked(exclusive.name),
                style: theme.bodyMedium!.copyWith(color: context.pn.inkMuted),
              )
            else ...[
              TextField(
                key: const Key('line-discount-percent'),
                controller: _percent,
                focusNode: _percentFocus,
                autofocus: true,
                keyboardType: const TextInputType.numberWithOptions(
                  decimal: true,
                ),
                inputFormatters: [percentInputFormatter],
                textAlign: TextAlign.end,
                decoration: InputDecoration(
                  labelText: l10n.tillLineDiscountPercent,
                  border: const OutlineInputBorder(),
                ),
                onChanged: _setPercent,
              ),
              const SizedBox(height: 12),
              TextField(
                key: const Key('line-discount-amount'),
                controller: _amount,
                focusNode: _amountFocus,
                // Two decimals, as the web's amount field.
                keyboardType: const TextInputType.numberWithOptions(
                  decimal: true,
                ),
                inputFormatters: [discountInputFormatter],
                textAlign: TextAlign.end,
                decoration: InputDecoration(
                  labelText: l10n.tillLineDiscountAmount,
                  border: const OutlineInputBorder(),
                ),
                onChanged: _setAmount,
              ),
            ],
          ],
        ),
      ),
      actions: [
        TextButton(
          key: const Key('line-discount-close'),
          onPressed: () => Navigator.of(context).pop(),
          child: Text(l10n.commonClose),
        ),
      ],
    );
  }

  Future<void> _changeInitial(BuildContext context, CartLine line) async {
    final formula = await showDialog<String?>(
      context: context,
      // Named for the item, as the web's `openInitialEdit`: the old formula is not the point.
      builder: (context) => _InitialDiscountDialog(name: line.product.name),
    );
    if (formula == null) return;
    widget.cart.changeInitialDiscount(
      line.id,
      formula.isEmpty ? null : formula,
    );
  }
}

/// One promotion or the starting discount: its name, what it takes off, and what may be done.
class _PartRow extends StatelessWidget {
  const _PartRow({this.title, this.amount, required this.actions});

  /// Null for a starting discount that was removed: only [actions] are drawn.
  final String? title;
  final num? amount;
  final List<Widget> actions;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context).textTheme;
    return PromoListRow(
      details: [
        if (title case final title?) Text(title, style: theme.bodyMedium),
        if (amount case final amount?)
          Text(
            '-${formatCurrency(amount)}',
            style: theme.bodySmall!.copyWith(
              color: Theme.of(context).colorScheme.primary,
            ),
          ),
      ],
      actions: actions,
    );
  }
}

/// The new starting discount of a line: a number and the Rp / % pair. Pops with the formula
/// ("3", "#500"), an empty string for none, or null when cancelled.
class _InitialDiscountDialog extends StatefulWidget {
  const _InitialDiscountDialog({required this.name});

  /// The item's name, for the description.
  final String name;

  @override
  State<_InitialDiscountDialog> createState() => _InitialDiscountDialogState();
}

class _InitialDiscountDialogState extends State<_InitialDiscountDialog> {
  final _text = TextEditingController();
  final _focus = FocusNode();
  // Percent first, as on the web: a starting discount is nearly always one.
  var _percent = true;

  @override
  void initState() {
    super.initState();
    tidyOnBlur(_focus, _text, () => _percent);
  }

  @override
  void dispose() {
    _text.dispose();
    _focus.dispose();
    super.dispose();
  }

  String get _formula {
    var value = parseDiscountInput(_text.text, percent: _percent);
    if (value <= 0) return '';
    if (_percent && value > 100) value = 100;
    return '${_percent ? '' : '#'}${formatDiscountNumber(value.toDouble())}';
  }

  @override
  Widget build(BuildContext context) {
    final l10n = L10n.of(context);
    Widget mode(bool percent, String label, Key key) {
      final pressed = _percent == percent;
      // Switching clears the number, since 10 as rupiah and 10 as percent are different
      // discounts; pressing the mode already on changes nothing (the web's
      // `if (initialMode === mode) return`).
      void select() {
        if (pressed) return;
        setState(() {
          _percent = percent;
          _text.clear();
        });
      }

      final text = Text(label);
      return pressed
          ? FilledButton(key: key, onPressed: select, child: text)
          : OutlinedButton(key: key, onPressed: select, child: text);
    }

    return AlertDialog(
      constraints: PnDialog.form,
      title: Text(l10n.tillInitialDiscountChangeTitle),
      content: Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Text(l10n.tillInitialDiscountChangeDesc(widget.name)),
          const SizedBox(height: 12),
          Row(
            children: [
              Expanded(
                child: TextField(
                  key: const Key('initial-discount-field'),
                  controller: _text,
                  focusNode: _focus,
                  autofocus: true,
                  keyboardType: const TextInputType.numberWithOptions(
                    decimal: true,
                  ),
                  inputFormatters: [
                    _percent ? percentInputFormatter : discountInputFormatter,
                  ],
                  textAlign: TextAlign.end,
                  decoration: InputDecoration(
                    isDense: true,
                    labelText: l10n.tillDiscount,
                    border: const OutlineInputBorder(),
                  ),
                ),
              ),
              const SizedBox(width: 8),
              mode(
                false,
                l10n.tillBillDiscountAmount,
                const Key('initial-discount-amount'),
              ),
              const SizedBox(width: 4),
              mode(
                true,
                l10n.tillBillDiscountPercent,
                const Key('initial-discount-percent'),
              ),
            ],
          ),
        ],
      ),
      actions: [
        TextButton(
          onPressed: () => Navigator.of(context).pop(),
          child: Text(l10n.commonCancel),
        ),
        FilledButton(
          key: const Key('initial-discount-save'),
          onPressed: () => Navigator.of(context).pop(_formula),
          child: Text(l10n.commonSave),
        ),
      ],
    );
  }
}
