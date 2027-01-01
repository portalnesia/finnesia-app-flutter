/*
 * Copyright (c) Portalnesia - All Rights Reserved
 * Unauthorized copying of this file, via any medium is strictly prohibited
 * Proprietary and confidential
 * Written by Putu Aditya <aditya@portalnesia.com>
 */

import 'dart:convert';

import 'package:pn_pos/src/pos_bundle_serial.dart';
import 'package:pn_pos/src/pos_cart.dart';
import 'package:pn_pos/src/pos_hold.dart';
import 'package:pn_pos/src/pos_hold_store.dart';
import 'package:pn_pos/src/pos_serial.dart';
import 'package:pn_pos/src/price_resolver.dart';
import 'package:pn_types/src/pos_promotion.dart'
    show POSDiscountOverrideKind, POSInitialDiscountSource;
import 'package:pn_types/src/product.dart';
import 'package:sqflite/sqflite.dart';

/// The held-order queue, in SQLite.
///
/// Implements the port's contract (`pn_pos/pos_hold_store.dart`): whole lists in and out.
class SqliteHoldOrderStore implements HoldOrderStore {
  SqliteHoldOrderStore(this._open);

  final Future<Database> Function() _open;

  static const _table = 'held_orders';

  /// Called by `openAppDatabase` when the database is created.
  static Future<void> createTable(Database db) async {
    await db.execute('''
      CREATE TABLE $_table (
        position INTEGER PRIMARY KEY AUTOINCREMENT,
        id TEXT NOT NULL UNIQUE,
        label TEXT NOT NULL,
        outlet_id TEXT NOT NULL,
        customer_id TEXT,
        customer_memo TEXT,
        table_number TEXT,
        queue_number TEXT,
        header_discount REAL NOT NULL,
        held_at TEXT NOT NULL,
        lines TEXT NOT NULL
      )
    ''');
  }

  /// An unreadable store looks empty: a private database that cannot be opened, or one that is
  /// closed, must not take the till down mid-shift (the port's contract).
  ///
  /// A **row** that cannot be read (its lines are not JSON, a field is missing) is left out and the
  /// rest returned. One corrupted basket costs that basket, not the queue. The next write drops it
  /// for good, which loses nothing that was readable.
  @override
  Future<List<HeldOrder>> readAll() async {
    try {
      final db = await _open();
      final rows = await db.query(_table, orderBy: 'position');
      return [for (final row in rows) ?_tryRead(row)];
    } on Object {
      // Anything the storage can throw looks the same to the caller: nothing is held. There is
      // nothing a cashier could do with the difference, and the port says to return empty.
      return const [];
    }
  }

  /// Replaces the whole list, or none of it: one transaction, and one batch inside it, so a write
  /// that fails half way changes nothing and the number of round trips does not grow with the
  /// number of baskets.
  ///
  /// A failure is swallowed (the port's contract): a full or blocked disk leaves the cart in front
  /// of the cashier untouched, and throwing here would interrupt a sale in progress.
  @override
  Future<void> writeAll(List<HeldOrder> orders) async {
    try {
      final db = await _open();
      await db.transaction((txn) async {
        await txn.delete(_table);
        final batch = txn.batch();
        for (final order in orders) {
          batch.insert(_table, _toRow(order));
        }
        await batch.commit(noResult: true);
      });
    } on Object {
      // Only the parking queue is affected, and the transaction has already rolled back.
    }
  }
}

HeldOrder? _tryRead(Map<String, Object?> row) {
  try {
    return _fromRow(row);
  } on Object {
    return null;
  }
}

Map<String, Object?> _toRow(HeldOrder o) => {
  'id': o.id,
  'label': o.label,
  'outlet_id': o.outletId,
  'customer_id': o.customerId,
  'customer_memo': o.customerMemo,
  'table_number': o.tableNumber,
  'queue_number': o.queueNumber,
  'header_discount': o.headerDiscount,
  'held_at': o.heldAt,
  // The percent bill discount lives in this JSON next to the lines, not in a column: a new
  // column would need a schema migration (there is none yet, see `openAppDatabase`) and the
  // percent is only ever read together with the lines. `header_discount` keeps the flat amount.
  'lines': jsonEncode({
    'lines': [
      for (final l in o.lines)
        {
          'id': l.id,
          'product': l.product.toJson(),
          'qty': l.qty,
          // The unit the line is sold in and what one held when it was picked. Only written for
          // another unit than the product's own, which is also what a basket held before units
          // reads as.
          'unit_id': ?l.unitId,
          'unit_factor': ?l.unitFactor,
          'discount_percent': l.discountPercent,
          'discount_amount': l.discountAmount,
          'note': l.note,
          // What makes the line an add-on of the menu before it, and a menu's text choices
          // (`plan/addon-varian-menu`). Absent on a basket held before add-ons, which then reads
          // as plain lines.
          'addon': l.addon?.toJson(),
          'menu_choices': l.menuChoices?.map((c) => c.toJson()).toList(),
          // The worker's charge the line pays. Absent on a line the cashier rang up, and on a
          // basket held before charges.
          'charge': l.charge?.toJson(),
          // The line's own salesperson (Komisi Sales), for the reason the note is: only ever
          // read with the lines, and absent (null) on a line stored before salespeople. A
          // column would need a schema step for a value only the basket reads.
          'sales_id': l.salesId,
          'sales_name': l.salesName,
          // The pricing parts (`plan/promo-diskon`): the price, the starting discount and whether
          // the cashier changed it, and the promotions worked out when the basket was held.
          // Absent on a basket held before promotions, which then reads as a plain line.
          'discount_formula': l.discountFormula,
          'unit_price': l.unitPrice,
          'price_source': l.priceSource?.wire,
          'initial_discount': l.initialDiscount?.toJson(),
          'initial_discount_overridden': l.initialDiscountOverridden,
          'promotions': l.promotions?.map((p) => p.toJson()).toList(),
          'excludes_header_discount': l.excludesHeaderDiscount,
          // The numbers of the line (`plan/nomor-seri`): the ones typed or scanned, the numbered
          // parts of a bundle, and the numbers of each part. Absent on a basket held before them,
          // and on a line of goods that carry none.
          'serials': l.serials?.map((s) => s.toJson()).toList(),
          'bundle_components': l.bundleComponents
              ?.map((c) => c.toJson())
              .toList(),
          'component_serials': l.componentSerials?.map(
            (productId, list) =>
                MapEntry(productId, [for (final s in list) s.toJson()]),
          ),
        },
    ],
    'header_discount_percent': o.headerDiscountPercent,
    // The customer's pricing, for a basket resumed while the customer cannot be read. In the JSON
    // for the reason the percent is.
    'customer_pricing': {
      'price_category_id': o.customerPriceCategoryId,
      'discount_category_id': o.customerDiscountCategoryId,
      'default_discount_formula': o.customerDiscountFormula,
    },
    // The customer's name, for the basket's bill and for the resumed basket offline; in the JSON
    // for the reason the pricing is. Absent on a basket held before it, which reads as none.
    'customer_name': o.customerName,
    // The channel the cashier picked (`plan/saluran-penjualan`), in the JSON for the reason the
    // percent is. Absent (null, or a basket held before channels) is the outlet's default.
    'sales_channel_id': o.salesChannelId,
    'cashier_id': o.cashierId,
    // The bill's salesperson (Komisi Sales), for the reason the channel is. Absent (null, or
    // a basket held before salespeople) is no salesperson on the bill.
    'sales_id': o.salesId,
    'sales_name': o.salesName,
    // The activity item the basket is paid for, for the reason the channel is. Absent on a basket
    // held before activity items.
    'activity_item_id': o.activityItemId,
    'activity_item_label': o.activityItemLabel,
    // The visit charges the cashier removed, for the same reason. Absent on a basket held before
    // them, which reads as none.
    'removed_charge_ids': o.removedChargeIds,
    // In the same JSON for the reason the percent is: a column would need a schema step, and it
    // is only ever read together with the lines.
    'promotion_header': {
      'manual_promotion_ids': o.promotionHeader.manualPromotionIds,
      'excluded_promotion_ids': o.promotionHeader.excludedPromotionIds,
      'discount_overrides': [
        for (final d in o.promotionHeader.discountOverrides) d.toJson(),
      ],
    },
  }),
};

List<String> _readIds(Object? stored) => [
  for (final id in (stored as List<Object?>?) ?? const []) id! as String,
];

CartPromotionHeader _readPromotionHeader(Object? stored) {
  if (stored is! Map<String, Object?>) return const CartPromotionHeader();
  return CartPromotionHeader(
    manualPromotionIds: _readIds(stored['manual_promotion_ids']),
    excludedPromotionIds: _readIds(stored['excluded_promotion_ids']),
    discountOverrides: [
      for (final d
          in (stored['discount_overrides'] as List<Object?>?) ?? const [])
        if (_knownOverride(d! as Map<String, dynamic>))
          CartDiscountOverride.fromJson(d),
    ],
  );
}

/// An override of a kind this build does not know is left out rather than read: reading it
/// throws, and a throw costs the whole basket.
bool _knownOverride(Map<String, dynamic> stored) =>
    POSDiscountOverrideKind.values.any((k) => k.wire == stored['kind']);

CartLine _readLine(Map<String, Object?> l) {
  final source = l['price_source'] as String?;
  final initial = l['initial_discount'] as Map<String, dynamic>?;
  final promotions = l['promotions'] as List<Object?>?;
  final addon = l['addon'] as Map<String, dynamic>?;
  final charge = l['charge'] as Map<String, dynamic>?;
  final choices = l['menu_choices'] as List<Object?>?;
  final serials = l['serials'] as List<Object?>?;
  final components = l['bundle_components'] as List<Object?>?;
  final componentSerials = l['component_serials'] as Map<String, Object?>?;
  return CartLine(
    id: l['id']! as String,
    product: Product.fromJson(l['product']! as Map<String, dynamic>),
    qty: l['qty']! as num,
    unitId: l['unit_id'] as String?,
    unitFactor: l['unit_factor'] as num?,
    discountPercent: l['discount_percent'] as num?,
    discountAmount: l['discount_amount'] as num?,
    note: l['note'] as String?,
    addon: addon == null ? null : CartAddon.fromJson(addon),
    menuChoices: choices == null
        ? null
        : [
            for (final c in choices)
              CartMenuChoice.fromJson(c! as Map<String, dynamic>),
          ],
    charge: charge == null ? null : CartCharge.fromJson(charge),
    salesId: l['sales_id'] as String?,
    salesName: l['sales_name'] as String?,
    discountFormula: l['discount_formula'] as String?,
    unitPrice: l['unit_price'] as num?,
    // A value a newer build wrote reads as none: an unknown name must not cost the cashier the
    // whole basket, which is what a throw here does (`readAll` leaves the row out).
    priceSource: PriceSource.values.where((v) => v.wire == source).firstOrNull,
    initialDiscount: _readInitialDiscount(initial),
    initialDiscountOverridden: l['initial_discount_overridden'] as bool?,
    promotions: promotions == null
        ? null
        : [
            for (final p in promotions)
              AppliedLinePromo.fromJson(p! as Map<String, dynamic>),
          ],
    excludesHeaderDiscount: l['excludes_header_discount'] as bool?,
    serials: serials == null ? null : _readSerials(serials),
    bundleComponents: components == null
        ? null
        : [
            for (final c in components)
              BundleSerialComponent.fromJson(c! as Map<String, dynamic>),
          ],
    componentSerials: componentSerials == null
        ? null
        : {
            for (final e in componentSerials.entries)
              e.key: _readSerials(e.value! as List<Object?>),
          },
  );
}

List<CartSerial> _readSerials(List<Object?> stored) => [
  for (final s in stored) CartSerial.fromJson(s! as Map<String, dynamic>),
];

LineInitialDiscount? _readInitialDiscount(Map<String, dynamic>? stored) {
  if (stored == null) return null;
  if (POSInitialDiscountSource.tryParse(stored['source'] as String?) == null) {
    return null;
  }
  return LineInitialDiscount.fromJson(stored);
}

HeldOrder _fromRow(Map<String, Object?> row) {
  // A row written before notes and percents existed holds the bare list of lines.
  final stored = jsonDecode(row['lines']! as String);
  final lines = stored is Map<String, Object?>
      ? stored['lines']! as List<Object?>
      : stored as List<Object?>;
  final percent = stored is Map<String, Object?>
      ? stored['header_discount_percent'] as num?
      : null;
  final pricing = stored is Map<String, Object?>
      ? stored['customer_pricing'] as Map<String, Object?>?
      : null;
  return HeldOrder(
    id: row['id']! as String,
    label: row['label']! as String,
    outletId: row['outlet_id']! as String,
    customerId: row['customer_id'] as String?,
    customerPriceCategoryId: pricing?['price_category_id'] as String?,
    customerDiscountCategoryId: pricing?['discount_category_id'] as String?,
    customerDiscountFormula: pricing?['default_discount_formula'] as String?,
    customerName: stored is Map<String, Object?>
        ? stored['customer_name'] as String?
        : null,
    customerMemo: row['customer_memo'] as String?,
    tableNumber: row['table_number'] as String?,
    queueNumber: row['queue_number'] as String?,
    salesChannelId: stored is Map<String, Object?>
        ? stored['sales_channel_id'] as String?
        : null,
    cashierId: stored is Map<String, Object?>
        ? stored['cashier_id'] as String?
        : null,
    salesId: stored is Map<String, Object?>
        ? stored['sales_id'] as String?
        : null,
    salesName: stored is Map<String, Object?>
        ? stored['sales_name'] as String?
        : null,
    activityItemId: stored is Map<String, Object?>
        ? stored['activity_item_id'] as String?
        : null,
    activityItemLabel: stored is Map<String, Object?>
        ? stored['activity_item_label'] as String?
        : null,
    removedChargeIds: stored is Map<String, Object?>
        ? _readIds(stored['removed_charge_ids'])
        : const [],
    headerDiscount: row['header_discount']! as num,
    headerDiscountPercent: percent,
    heldAt: row['held_at']! as String,
    lines: [for (final l in lines) _readLine(l! as Map<String, Object?>)],
    promotionHeader: _readPromotionHeader(
      stored is Map<String, Object?> ? stored['promotion_header'] : null,
    ),
  );
}
