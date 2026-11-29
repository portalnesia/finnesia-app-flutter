/*
 * Copyright (c) Portalnesia - All Rights Reserved
 * Unauthorized copying of this file, via any medium is strictly prohibited
 * Proprietary and confidential
 * Written by Putu Aditya <aditya@portalnesia.com>
 */

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:pn_pos/src/pos_cart.dart';
import 'package:pn_pos/src/pos_receipt.dart' show formatDiscountPercent;
import 'package:pos/l10n/app_localizations.dart';
import 'package:pos/till/cart_controller.dart';

/// The discount of one basket line, as a percentage or an amount (`pos-cart-panel.tsx`'s line
/// discount dialog). What is typed goes into the cart at once, so the line and the totals behind
/// the dialog follow along; Close only closes.
///
/// Percent or amount, never both: the server applies the amount when it is present and ignores
/// the percentage, so keeping both would silently drop whichever the cashier thought they set.
/// Typing into one field empties the other.
Future<void> showLineDiscountDialog(
  BuildContext context, {
  required CartController cart,
  required CartLine line,
}) => showDialog<void>(
  context: context,
  builder: (context) => _LineDiscountDialog(cart: cart, line: line),
);

class _LineDiscountDialog extends StatefulWidget {
  const _LineDiscountDialog({required this.cart, required this.line});

  final CartController cart;
  final CartLine line;

  @override
  State<_LineDiscountDialog> createState() => _LineDiscountDialogState();
}

class _LineDiscountDialogState extends State<_LineDiscountDialog> {
  late final _percent = TextEditingController(
    text: switch (widget.line.discountPercent) {
      final p? when p > 0 => formatDiscountPercent(p),
      _ => '',
    },
  );
  late final _amount = TextEditingController(
    text: switch (widget.line.discountAmount) {
      final a? when a > 0 => '${a.round()}',
      _ => '',
    },
  );

  @override
  void dispose() {
    _percent.dispose();
    _amount.dispose();
    super.dispose();
  }

  static num _parse(String text) =>
      num.tryParse(text.trim().replaceAll(',', '.')) ?? 0;

  void _setPercent(String text) {
    _amount.clear();
    widget.cart.setLineDiscount(
      widget.line.id,
      CartDiscountPercent(_parse(text)),
    );
  }

  void _setAmount(String text) {
    _percent.clear();
    widget.cart.setLineDiscount(
      widget.line.id,
      CartDiscountAmount(_parse(text)),
    );
  }

  @override
  Widget build(BuildContext context) {
    final l10n = L10n.of(context);
    final theme = Theme.of(context).textTheme;
    return AlertDialog(
      title: Text(l10n.tillLineDiscount),
      content: Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Text(widget.line.product.name, style: theme.titleSmall),
          const SizedBox(height: 12),
          TextField(
            key: const Key('line-discount-percent'),
            controller: _percent,
            autofocus: true,
            keyboardType: const TextInputType.numberWithOptions(decimal: true),
            inputFormatters: [
              FilteringTextInputFormatter.allow(RegExp('[0-9.,]')),
            ],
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
            keyboardType: TextInputType.number,
            inputFormatters: [FilteringTextInputFormatter.digitsOnly],
            textAlign: TextAlign.end,
            decoration: InputDecoration(
              labelText: l10n.tillLineDiscountAmount,
              border: const OutlineInputBorder(),
            ),
            onChanged: _setAmount,
          ),
        ],
      ),
      actions: [
        FilledButton(
          key: const Key('line-discount-close'),
          onPressed: () => Navigator.of(context).pop(),
          child: Text(l10n.commonClose),
        ),
      ],
    );
  }
}
