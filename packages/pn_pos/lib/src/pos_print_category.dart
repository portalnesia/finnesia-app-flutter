/*
 * Copyright (c) Portalnesia - All Rights Reserved
 * Unauthorized copying of this file, via any medium is strictly prohibited
 * Proprietary and confidential
 * Written by Putu Aditya <aditya@portalnesia.com>
 */

/// Kitchen and bar ticket grouping by top-level category.
///
/// Ported from `apps/web/src/lib/pos-print-category.ts` in `finnesia-monorepo`.
///
/// Both entry points here take their text through parameters — [Product]'s name, and the
/// `uncategorizedLabel` / `fallbackName` labels. That is what `.claude/rules/style.md` §7.1
/// requires of reusable logic: it must not reach for a translation itself, and `pn_pos` has
/// no language context by design. The caller resolves the label and passes it in.
library;

import 'dart:collection' show UnmodifiableListView;

import 'package:pn_types/src/addon.dart';
import 'package:pn_types/src/category.dart';
import 'package:pn_types/src/product.dart';

import 'js_compat.dart';
import 'pos_addon.dart';
import 'pos_cart.dart';
import 'pos_receipt.dart';

/// A line as a ticket prints it.
typedef PrintableLine = ({
  String id,
  String name,
  num quantity,

  /// The name of the unit sold, when it is not the product's own; null otherwise.
  String? unit,
  String categoryKey,
  String categoryName,

  /// What the cashier typed for the kitchen; printed under the item on a ticket.
  String? note,
});

/// What a ticket prints under a line because of add-ons: the text choices and add-ons of a menu, or
/// the menu an add-on on its own category's ticket belongs to.
typedef TicketExtras = ({
  /// Quantities per menu.
  List<MenuChoice> choices,

  /// The add-ons made with the menu, with the quantity of their whole line.
  List<({String name, num quantity})> children,
  String? forMenu,
});

const TicketExtras _noExtras = (choices: [], children: [], forMenu: null);

/// Ticket lines with their [TicketExtras], from [cartLinesWithCategory],
/// [receiptLinesWithCategory] and [groupByCategory].
///
/// The extras live on the list rather than on [PrintableLine], so a ticket built from plain lines
/// is what it always was. Everything on the way to the printer takes this type and not a
/// `List<PrintableLine>`: a copy made with `map` or `toList` lost its add-ons, and must not compile
/// as a ticket.
final class TicketLines extends UnmodifiableListView<PrintableLine> {
  TicketLines._(super.source, this._extras);

  /// Lines known to have no add-ons.
  TicketLines.plain(super.source) : _extras = const {};

  // By line id.
  final Map<String, TicketExtras> _extras;

  /// What prints under [line]; empty for a line without add-ons.
  TicketExtras extrasOf(PrintableLine line) => _extras[line.id] ?? _noExtras;
}

// One line on its way to a ticket. [menu] is the place of its menu in the same list, null for any
// line that is not an add-on.
typedef _TicketSource = ({
  PrintableLine line,
  List<MenuChoice> choices,
  int? menu,
  AddonTicketMode? mode,
});

// Puts the add-ons where the kitchen looks for them: under their menu, or on the ticket of their own
// category with the menu named. An add-on whose own category prints on the menu's ticket anyway goes
// under the menu, or that ticket would list it apart from its dish.
TicketLines _ticketLines(List<_TicketSource> sources) {
  final kept = <PrintableLine>[];
  final children = <int, List<({String name, num quantity})>>{};
  final forMenu = <String, String>{};
  for (final source in sources) {
    final line = source.line;
    final at = source.menu;
    if (at == null) {
      kept.add(line);
      continue;
    }
    final menu = sources[at].line;
    if (source.mode == AddonTicketMode.ownCategory &&
        line.categoryKey != menu.categoryKey) {
      kept.add(line);
      forMenu[line.id] = menu.name;
    } else {
      (children[at] ??= []).add((name: line.name, quantity: line.quantity));
    }
  }
  return TicketLines._(kept, {
    for (final (i, s) in sources.indexed)
      if (s.choices.isNotEmpty ||
          children.containsKey(i) ||
          forMenu.containsKey(s.line.id))
        s.line.id: (
          choices: s.choices,
          children: children[i] ?? const [],
          forMenu: forMenu[s.line.id],
        ),
  });
}

/// One category's worth of lines, in the order they were rung up.
typedef CategoryGroup = ({
  String key,
  String name,
  TicketLines lines,
});

/// The category a ticket files an item under, as a key/name pair.
///
/// Kitchen and bar tickets are printed per top-level category ("Makanan", "Minuman"), not
/// per the product's own (possibly nested) category — a "Nasi Goreng" sub-category still
/// prints on the "Makanan" ticket.
///
/// Capped at **one level** of ancestor: the categories this app's product list actually
/// preloads (`Category.Parent`, not the whole lineage), which covers the two-level trees
/// every real tenant has used so far. A deeper tree would need the API to preload more, not
/// a loop here.
///
/// Returns `null` for a missing category so the caller can supply its own "uncategorized"
/// label — see [_toPrintableLine].
({String key, String name})? topLevelCategory(Category? category) {
  if (category == null) return null;
  final parent = category.parent;
  return parent != null
      ? (key: parent.id, name: parent.name)
      : (key: category.id, name: category.name);
}

/// The one line shape both mappers below produce.
///
/// Building the item's own printable name/category is the same two lookups regardless of
/// where the line comes from (a posted sale's invoice items, or the live cart) — only the
/// input differs, so both share this. `.claude/rules/patterns.md` §2.1.
PrintableLine _toPrintableLine({
  required String id,
  required String name,
  required num quantity,
  required Category? category,
  required String uncategorizedLabel,
  String? note,
  String? unit,
}) {
  final top = topLevelCategory(category);
  return (
    id: id,
    name: name,
    quantity: quantity,
    unit: unit,
    // The sentinel key is the source's, and it is load-bearing: every uncategorized line
    // must land in ONE group, so the key has to be a constant rather than the label. Using
    // the label would merge two different labels into one group and split the same label
    // across two if the caller ever passed different text.
    categoryKey: top?.key ?? '__none__',
    categoryName: top?.name ?? uncategorizedLabel,
    note: trimmedNote(note),
  );
}

/// A completed sale's lines, for the category tickets printed alongside (or instead of) the
/// customer receipt.
///
/// Requires the API to have preloaded `Invoice.Items.Product.Category` (and
/// `.Category.Parent`) — see `pos_sale_repository.go` `FindByID`.
///
/// The name chain is `product?.name || description || fallbackName`, and as in
/// [posReceiptLines] the JavaScript `||` treats `''` as absent. Dart's `??` does not, so the
/// empty case is handled explicitly; a literal port would print a blank line on a kitchen
/// ticket, which is worse than on a receipt — the kitchen has nothing to cook from.
///
/// Add-ons go with their menus as on a cart's ticket.
TicketLines receiptLinesWithCategory({
  required InvoiceItems? invoiceItems,
  required String fallbackName,
  required String uncategorizedLabel,
}) {
  final items = invoiceItems ?? InvoiceItems.plain(const []);
  final at = {for (final (i, item) in items.indexed) item.id: i};
  return _ticketLines([
    for (final item in items)
      (
        line: _toPrintableLine(
          id: item.id,
          name:
              firstNonEmpty([item.productName, item.description, fallbackName]),
          quantity: item.quantity,
          category: item.category,
          uncategorizedLabel: uncategorizedLabel,
          note: item.note,
          unit: item.soldUnit?.name,
        ),
        choices: items.choicesOf(item),
        menu: at[items.menuOf(item)?.id],
        mode: items.ticketModeOf(item),
      ),
  ]);
}

/// The live (or held) cart's lines, for printing a kitchen/bar ticket before the sale ever
/// reaches the server — a hold is never posted, so it has no invoice to read lines from.
TicketLines cartLinesWithCategory(
  List<CartLine> lines,
  String uncategorizedLabel,
) {
  final menus = {
    for (final (i, l) in lines.indexed)
      if (!isAddonLine(l)) l.id: i,
  };
  return _ticketLines([
    for (final line in lines)
      (
        line: _toPrintableLine(
          id: line.id,
          // No `||` chain here: the cart line's product is required and its name is
          // required, so there is nothing to fall back to. The source is the same.
          name: line.product.name,
          quantity: line.qty,
          category: line.product.category,
          uncategorizedLabel: uncategorizedLabel,
          note: line.note,
          unit: cartLineUnitName(line),
        ),
        choices: [
          for (final c in line.menuChoices ?? const <CartMenuChoice>[])
            MenuChoice(group: c.group, name: c.name, quantity: c.quantity),
        ],
        menu: menus[line.addon?.parentId],
        mode: line.addon?.ticketMode,
      ),
  ]);
}

/// Groups lines by category, **in first-seen order, not alphabetically** — the category a
/// cashier rang up first is the one they expect to see (and print) first.
///
/// Built with a map for the lookup and a list for the order, exactly as the source does:
/// `Map` iteration order in Dart is insertion order, but relying on that would be relying on
/// an implementation detail when the list states the intent outright.
List<CategoryGroup> groupByCategory(TicketLines lines) {
  final groups = <({String key, String name, List<PrintableLine> lines})>[];
  final byKey = <String, int>{};
  for (final line in lines) {
    final existing = byKey[line.categoryKey];
    if (existing == null) {
      byKey[line.categoryKey] = groups.length;
      groups.add((
        key: line.categoryKey,
        name: line.categoryName,
        lines: [line],
      ));
    } else {
      groups[existing].lines.add(line);
    }
  }
  return [
    for (final g in groups)
      (
        key: g.key,
        name: g.name,
        lines: TicketLines._(g.lines, lines._extras),
      ),
  ];
}
