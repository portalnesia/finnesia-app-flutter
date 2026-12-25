/*
 * Copyright (c) Portalnesia - All Rights Reserved
 * Unauthorized copying of this file, via any medium is strictly prohibited
 * Proprietary and confidential
 * Written by Putu Aditya <aditya@portalnesia.com>
 */

import 'package:flutter/widgets.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:pos/l10n/app_localizations.dart';

// The till's words where they had drifted from the web's (`apps/web/src/i18n/{id,en}/pos.ts`).

void main() {
  test('English names the bill discount, its percent row, Move items and More '
      'as the web does', () {
    final en = lookupL10n(const Locale('en'));
    expect(en.tillBillDiscount, 'Bill Discount');
    expect(en.tillBillDiscountPercentRow('10'), 'Bill Discount (10%)');
    expect(en.tillMoveLines, 'Move items');
    expect(
      en.tillMoreActions,
      'More: split the bill, move items and print kitchen tickets',
    );
  });

  test('charges left out of a visit are told in the web words', () {
    final id = lookupL10n(const Locale('id'));
    expect(
      id.visitChargesInQueue(2),
      '2 tagihan tidak ditagih lagi karena sudah diproses di penjualan yang '
      'masih menunggu dikirim.',
    );
    expect(
      id.visitChargesInHeld(3, 'Istri, Anak'),
      '3 tagihan tidak ditambahkan karena sudah ada di nota tertahan: '
      'Istri, Anak.',
    );
  });

  test('Indonesian names Move items and More as the web does', () {
    final id = lookupL10n(const Locale('id'));
    expect(id.tillMoveLines, 'Pindah barang');
    expect(
      id.tillMoreActions,
      'Lainnya: pecah nota, pindah barang, dan cetak tiket dapur',
    );
  });

  // Moving items and merging a held order read word for word as the web's `moveLines*` and
  // `merge*`, the label standing for the web's `{name}`.
  test('Indonesian moves items and merges orders in the web words', () {
    final id = lookupL10n(const Locale('id'));
    expect(id.tillMoveLinesTitle, 'Pindah barang ke nota lain');
    expect(
      id.tillMoveLinesDesc,
      'Pilih barang yang dipindah dari keranjang ini. Diskon nota tidak ikut '
      'pindah; diskon per barang ikut sesuai jumlahnya.',
    );
    expect(id.tillMoveLinesTarget, 'Pindah ke');
    expect(id.tillMoveLinesNewBasket, 'Nota baru');
    expect(id.tillMoveLinesNewName, 'Nama nota baru');
    expect(id.tillMoveLinesNewNameHint, 'Kosongkan untuk memakai jam sekarang');
    expect(id.tillMoveLinesNoneHint, 'Pilih minimal satu barang.');
    expect(id.tillMoveLinesConfirm, 'Pindahkan');
    expect(
      id.tillMoveLinesDone('2', 'Meja 4'),
      '2 barang dipindah ke nota "Meja 4".',
    );
    expect(
      id.tillMoveLinesTargetMissing,
      'Nota tujuan sudah tidak ada di daftar ditahan, jadi tidak ada barang '
      'yang dipindah.',
    );
    expect(id.heldMerge, 'Gabungkan');
    expect(id.heldMergeConfirm, 'Gabungkan nota');
    expect(id.heldMergeTitle, 'Gabungkan nota ke keranjang ini?');
    expect(
      id.heldMergeDesc('Meja 4'),
      'Semua barang di nota "Meja 4" dipindah ke keranjang ini. Nota "Meja 4" '
      'lalu dihapus dari daftar ditahan.',
    );
    expect(
      id.heldMergeDropsDiscount('Meja 4', 'Rp 1.000'),
      'Diskon nota "Meja 4" sebesar Rp 1.000 tidak ikut. Yang dipakai tetap '
      'diskon keranjang ini.',
    );
    expect(
      id.heldMergeDropsCustomer('Meja 4'),
      'Pelanggan nota "Meja 4" berbeda dengan pelanggan keranjang ini, jadi '
      'pelanggan nota itu tidak dipakai.',
    );
    expect(
      id.tillMergeDone('Meja 4'),
      'Nota "Meja 4" sudah digabung ke keranjang ini.',
    );
    expect(
      id.tillMergeGone('Meja 4'),
      'Nota "Meja 4" sudah tidak ada di daftar ditahan, jadi tidak ada yang '
      'digabung.',
    );
  });

  test('English moves items and merges orders in the web words', () {
    final en = lookupL10n(const Locale('en'));
    expect(en.tillMoveLinesTitle, 'Move items to another order');
    expect(
      en.tillMoveLinesDesc,
      'Pick the items to move out of this cart. The bill discount does not '
      'move; a line discount moves in proportion to the units.',
    );
    expect(en.tillMoveLinesTarget, 'Move to');
    expect(en.tillMoveLinesNewBasket, 'New order');
    expect(en.tillMoveLinesNewName, 'Name of the new order');
    expect(en.tillMoveLinesNewNameHint, 'Leave empty to use the current time');
    expect(en.tillMoveLinesNoneHint, 'Pick at least one item.');
    expect(en.tillMoveLinesConfirm, 'Move');
    expect(
      en.tillMoveLinesDone('2', 'Table 4'),
      '2 items moved to order "Table 4".',
    );
    expect(
      en.tillMoveLinesTargetMissing,
      'The destination order is no longer in the held list, so nothing was '
      'moved.',
    );
    expect(en.heldMerge, 'Merge');
    expect(en.heldMergeConfirm, 'Merge order');
    expect(en.heldMergeTitle, 'Merge this order into the cart?');
    expect(
      en.heldMergeDesc('Table 4'),
      'Every item on order "Table 4" moves into this cart. Order "Table 4" is '
      'then removed from the held list.',
    );
    expect(
      en.heldMergeDropsDiscount('Table 4', 'Rp 1.000'),
      'The bill discount of order "Table 4" (Rp 1.000) does not carry over. '
      "This cart's own discount stays.",
    );
    expect(
      en.heldMergeDropsCustomer('Table 4'),
      'The customer on order "Table 4" differs from the customer on this cart, '
      'so that customer is not kept.',
    );
    expect(
      en.tillMergeDone('Table 4'),
      'Order "Table 4" is merged into this cart.',
    );
    expect(
      en.tillMergeGone('Table 4'),
      'Order "Table 4" is no longer in the held list, so nothing was merged.',
    );
  });

  test('the receipt says a tax inside the price is included, as the web', () {
    expect(
      lookupL10n(const Locale('id')).receiptTaxIncludedNote,
      'Termasuk PPN',
    );
    expect(
      lookupL10n(const Locale('en')).receiptTaxIncludedNote,
      'Tax included',
    );
  });
}
