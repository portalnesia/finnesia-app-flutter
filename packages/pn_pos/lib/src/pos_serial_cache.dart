/*
 * Copyright (c) Portalnesia - All Rights Reserved
 * Unauthorized copying of this file, via any medium is strictly prohibited
 * Proprietary and confidential
 * Written by Putu Aditya <aditya@portalnesia.com>
 */

// The serial and production numbers on hand where the outlet sells from, kept on the device so the
// till can pick and check numbers offline.
//
// Ported from the pure part of `finnesia-monorepo/apps/web/src/components/pos/use-pos-serial-sync.ts`
// (`readSerialCache`, `applySerialSync`, `runSerialSync`, `findCachedSerial`, `cachedLotsOf`,
// `serialPlace`). The web keeps the list in `localStorage`; here it goes through
// [SerialCacheStore]. The rhythm (till opened, shift changed, after a sale, every five minutes) is
// the app's `SerialSync`.
//
// Differences from the source, on purpose:
// - The till does not read the company's add-on list: the add-on is on when a list is kept for the
//   company and outlet ([serialNumbersEnabled]), and the server's `enabled: false` removes it.
// - The "numbers required" setting (`GET /master/preferences`) is kept with the list
//   ([SerialCache.required]), so it holds offline. Never read is null, which is "not required",
//   as the web reads a preference it has not loaded.
// - `POSSerialSyncResponse` reads absent lists as empty, so every answer carries `products` and
//   `bundles` (the server always sends them).

// ignore_for_file: invalid_annotation_target (freezed reads json_serializable's options from the factory constructor, which is the pattern its docs prescribe)

import 'package:freezed_annotation/freezed_annotation.dart';
import 'package:pn_types/src/pos_serial.dart';

import 'pos_serial.dart';
import 'pos_serial_cache_store.dart';

part 'pos_serial_cache.freezed.dart';
part 'pos_serial_cache.g.dart';

/// The numbers on hand where the outlet sells from, as this device last read them.
@freezed
abstract class SerialCache with _$SerialCache {
  @JsonSerializable(explicitToJson: true)
  const factory SerialCache({
    required List<POSSerialNumber> numbers,

    /// The server's clock at that read: the `since` of the next one.
    @JsonKey(name: 'synced_at') required String syncedAt,

    /// The warehouse the list is about. The checkout takes numbers from the shift's warehouse, so
    /// a list of another one is useless. Null: not known.
    @JsonKey(name: 'warehouse_id') String? warehouseId,

    /// The products numbered now and the bundles reaching them, whole from the latest answer
    /// (`pos_bundle_recipe.dart`). Null: no answer carried them yet.
    List<POSSerialProduct>? products,
    List<POSSerialBundle>? bundles,

    /// `restriction.serial_number.required` as last read. Null: never read, which is "not
    /// required".
    bool? required,
  }) = _SerialCache;

  factory SerialCache.fromJson(Map<String, dynamic> json) =>
      _$SerialCacheFromJson(json);
}

/// Where a till's serial read is about: the outlet and, once the shift is known, the warehouse it
/// sells from. The checkout takes numbers from the shift's warehouse (`pos_service.go`
/// `shift.WarehouseID`), so the reads name it too; without it the server answers for the outlet's
/// default warehouse. The query of `PosApi.serialNumbers` and `PosApi.serialNumbersLookup`.
Map<String, String> serialPlace(String outletId, String? warehouseId) => {
      'outlet_id': outletId,
      if (warehouseId != null && warehouseId.isNotEmpty)
        'warehouse_id': warehouseId,
    };

/// [cache], unless it is about another warehouse than [warehouseId]. Unknown on either side (no
/// shift read yet; a list stored before the answer named its warehouse) keeps it: the till still
/// sells offline from what it has.
SerialCache? serialCacheForWarehouse(SerialCache? cache, String? warehouseId) {
  if (cache == null) return null;
  final mine = cache.warehouseId;
  if (warehouseId != null &&
      warehouseId.isNotEmpty &&
      mine != null &&
      mine.isNotEmpty &&
      mine != warehouseId) {
    return null;
  }
  return cache;
}

/// The stored list of a company and outlet, unless it is about another warehouse
/// ([serialCacheForWarehouse]).
Future<SerialCache?> readSerialCache(
  SerialCacheStore store,
  String companyId,
  String outletId, [
  String? warehouseId,
]) async =>
    serialCacheForWarehouse(await store.read(companyId, outletId), warehouseId);

/// The cache after one answer. A full read ([delta] false) is the whole list. A delta replaces the
/// numbers it names and removes the ids whose stock ran out. An answer saying the add-on is off
/// empties it (null), so the till stops offering numbers at once.
///
/// Only numbers with stock are kept, and only of a kind this build knows (a null kind cannot be
/// sold right). [SerialCache.required] is carried over: the answer does not carry it.
SerialCache? applySerialSync(
  SerialCache? cache,
  POSSerialSyncResponse answer, {
  required bool delta,
}) {
  if (!answer.enabled) return null;
  final incoming = [
    for (final n in answer.serialNumbers)
      if (n.kind != null) n,
  ];
  final warehouseId = answer.warehouseId.isEmpty ? null : answer.warehouseId;
  List<POSSerialNumber> numbers;
  if (!delta || cache == null) {
    numbers = incoming;
  } else {
    final removed = answer.removedIds.toSet();
    final byId = <String, POSSerialNumber>{
      for (final n in cache.numbers)
        if (!removed.contains(n.serialNumberId)) n.serialNumberId: n,
    };
    for (final n in incoming) {
      byId[n.serialNumberId] = n;
    }
    numbers = byId.values.toList();
  }
  return SerialCache(
    numbers: [
      for (final n in numbers)
        if (n.quantity > 0) n,
    ],
    syncedAt: answer.syncedAt,
    warehouseId: warehouseId,
    products: answer.products,
    bundles: answer.bundles,
    required: cache?.required,
  );
}

/// One read against the server, from where the stored list left off. A list of another warehouse
/// is not continued: the read is whole. A failed [fetch] throws and leaves the stored list as it
/// was: offline, the till sells from it.
///
/// [fetchRequired] reads `restriction.serial_number.required` again (`MasterApi.preferences`,
/// `CompanyPreference.serialNumberRequired`); when it fails the value read before stays.
///
/// [stillWanted] is asked right before the write, as in `syncPricing`: false (the till that asked
/// is gone, and a device reset may have cleared the store meanwhile) writes nothing, so a slow
/// answer cannot put a tenant's numbers back on a released tablet.
Future<SerialCache?> runSerialSync(
  SerialCacheStore store, {
  required String companyId,
  required String outletId,
  required String? warehouseId,
  required Future<POSSerialSyncResponse> Function(String? since) fetch,
  Future<bool> Function()? fetchRequired,
  bool Function()? stillWanted,
}) async {
  final stored = await store.read(companyId, outletId);
  final cache = serialCacheForWarehouse(stored, warehouseId);
  final since = cache?.syncedAt;
  final answer = await fetch(since == null || since.isEmpty ? null : since);
  var next = applySerialSync(cache, answer, delta: since?.isNotEmpty ?? false);
  if (next != null) {
    // The setting is the company's, not the warehouse's: a list dropped for another warehouse
    // still hands its value on.
    next = next.copyWith(
      required: await _readRequired(fetchRequired) ?? stored?.required,
    );
  }
  if (stillWanted?.call() ?? true) {
    await store.write(companyId, outletId, next);
  }
  return next;
}

// The fresh setting, or null when it could not be had (or nobody asked).
Future<bool?> _readRequired(Future<bool> Function()? fetchRequired) async {
  if (fetchRequired == null) return null;
  try {
    return await fetchRequired();
  } on Object {
    // Offline or a failed call: the value read before stays, and the next run asks again.
    return null;
  }
}

/// Numbers are in use at this till: a list is kept for the company and outlet. Before the first
/// sync answered, and after the server said the add-on is off, there is none.
bool serialNumbersEnabled(SerialCache? cache) => cache != null;

/// Whether a numbered line must carry all its numbers before the sale: only while the add-on is on
/// and the setting was read as required. Never read is not required.
bool serialNumbersRequired(SerialCache? cache) => cache?.required == true;

/// The numbers in the list that a scanned code names, across products (the trim and case of
/// [serialKey]).
List<POSSerialNumber> findCachedSerial(
  List<POSSerialNumber> numbers,
  String code,
) {
  final key = serialKey(code);
  if (key.isEmpty) return const [];
  return [
    for (final n in numbers)
      if (serialKey(n.number) == key) n,
  ];
}

/// The numbers on hand of one product, in the shape the cart keeps them.
List<CartSerial> cachedLotsOf(
        List<POSSerialNumber> numbers, String productId) =>
    [
      for (final n in numbers)
        if (n.productId == productId)
          CartSerial(
            number: n.number,
            quantity: n.quantity,
            expiryDate: (n.expiryDate ?? '').isEmpty
                ? null
                : serialDateOnly(n.expiryDate),
            serialNumberId: n.serialNumberId,
          ),
    ];
