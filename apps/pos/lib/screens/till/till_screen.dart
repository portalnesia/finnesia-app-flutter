/*
 * Copyright (c) Portalnesia - All Rights Reserved
 * Unauthorized copying of this file, via any medium is strictly prohibited
 * Proprietary and confidential
 * Written by Putu Aditya <aditya@portalnesia.com>
 */

import 'dart:async';

import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:flutter/semantics.dart' show SemanticsService;
import 'package:flutter/services.dart';
import 'package:pn_pos/src/datetime.dart';
import 'package:pn_pos/src/format.dart';
import 'package:pn_pos/src/permission_viewer.dart';
import 'package:pn_pos/src/pos_addon.dart';
import 'package:pn_pos/src/pos_bill.dart';
import 'package:pn_pos/src/pos_bundle_recipe.dart';
import 'package:pn_pos/src/pos_bundle_serial.dart';
import 'package:pn_pos/src/pos_cart.dart';
import 'package:pn_pos/src/pos_code.dart' show findByCode;
import 'package:pn_pos/src/pos_escpos_format.dart' show BillSale;
import 'package:pn_pos/src/pos_hold.dart';
import 'package:pn_pos/src/pos_promotion.dart';
import 'package:pn_pos/src/pos_serial.dart';
import 'package:pn_pos/src/pos_serial_cache.dart';
import 'package:pn_pos/src/pos_serial_cart.dart';
import 'package:pn_pos/src/pos_split.dart';
import 'package:pn_pos/src/pos_variant.dart';
import 'package:pn_types/src/addon.dart';
import 'package:pn_types/src/api/client.dart';
import 'package:pn_types/src/api/endpoints/master.dart';
import 'package:pn_types/src/api/endpoints/features.dart';
import 'package:pn_types/src/api/endpoints/pos.dart';
import 'package:pn_types/src/api/endpoints/products.dart';
import 'package:pn_types/src/pos.dart';
import 'package:pn_types/src/pos_serial.dart';
import 'package:pn_types/src/pos_shift.dart';
import 'package:pn_types/src/product.dart';
import 'package:pn_ui/src/layout/window_class.dart';
import 'package:pn_ui/src/theme/app_theme.dart';
import 'package:pn_ui/src/theme/tokens.dart';
import 'package:pn_ui/src/widgets/status_strip.dart';
import 'package:pn_ui/src/widgets/top_notice.dart';
import 'package:pos/app/app_scope.dart';
import 'package:pos/booking/booking_chime.dart';
import 'package:pos/bootstrap.dart';
import 'package:pos/checkout/checkout_service.dart';
import 'package:pos/l10n/app_localizations.dart';
import 'package:pos/preferences/app_preferences.dart';
import 'package:pos/printer/print_receipt.dart'
    show printBill, readCachedOutletName;
import 'package:pos/screens/common/item_count.dart';
import 'package:pos/screens/common/print_flow.dart';
import 'package:pos/screens/common/serial_warnings.dart' show formatSerialCount;
import 'package:pos/screens/payment/done_screen.dart';
import 'package:pos/screens/payment/payment_screen.dart';
import 'package:pos/screens/queue/pending_sales_screen.dart';
import 'package:pn_types/src/company_feature.dart';
import 'package:pos/screens/till/activity_picker_sheet.dart';
import 'package:pos/screens/till/booking_inbox_sheet.dart';
import 'package:pos/screens/till/cart_pane.dart';
import 'package:pos/screens/till/held_orders_sheet.dart';
import 'package:pos/screens/till/hold_dialogs.dart';
import 'package:pos/screens/till/menu_options_sheet.dart';
import 'package:pos/screens/till/move_lines_sheet.dart';
import 'package:pos/screens/till/catalog_pane.dart';
import 'package:pos/screens/till/pos_sheet.dart';
import 'package:pos/screens/till/promotion_permissions.dart';
import 'package:pos/screens/till/quick_product_sheet.dart';
import 'package:pos/screens/till/scan_camera_sheet.dart';
import 'package:pos/screens/till/serial_number_sheet.dart';
import 'package:pos/screens/till/split_bill_sheet.dart';
import 'package:pos/queue/queue_sync.dart';
import 'package:pos/till/activity_items_controller.dart';
import 'package:pos/till/cart_controller.dart';
import 'package:pos/till/cart_parking.dart';
import 'package:pos/till/catalog_controller.dart';
import 'package:pos/till/catalog_sync.dart';
import 'package:pos/till/hold_controller.dart';
import 'package:pos/till/menu_options.dart';
import 'package:pos/till/menu_options_sync.dart';
import 'package:pos/till/pricing_sync.dart';
import 'package:pos/till/quick_create_access.dart';
import 'package:pos/till/sales_commission_feature.dart';
import 'package:pos/till/sales_picker_controller.dart';
import 'package:pos/till/scan_buffer.dart' show ScanRead;
import 'package:pos/till/scan_keyboard.dart';
import 'package:pos/till/scan_lookup.dart';
import 'package:pos/till/scan_queue.dart';
import 'package:pos/till/scan_sound.dart';
import 'package:pos/till/serial_sync.dart';
import 'package:pos/till/till_copy.dart';
import 'package:pos/till/till_refresh.dart';
import 'package:pos/till/transaction_detail_controller.dart';
import 'package:pos/till/visit_billing.dart';
import 'package:pos/session/profile.dart';
import 'package:pos/state/loadable.dart'
    show Ready, failedReadText, isServerOrNetworkFailure;
import 'package:intl/intl.dart' show DateFormat;

/// Digits typed in the search field that are a barcode, not part of a name.
final _barcodeDigits = RegExp(r'^\d{8,}$');

/// A product that is never read must not hold up the codes scanned after it.
const _productReadLimit = Duration(seconds: 10);

/// How long the last keys of a scan may take to reach the search field.
const _lateKeysFor = Duration(milliseconds: 300);

/// S5: where the cashier sells. Signed-in cashiers land here, with no home screen in between
/// (every tap before the first sale is a tap the shop pays for on every shift).
///
/// Two columns from 840 dp: the catalogue, and the cart beside it. Under that the cart is a
/// bar with the total that opens a sheet, so the catalogue keeps the whole screen
/// (`plan/ui/README.md` §3.1).
class TillScreen extends StatefulWidget {
  const TillScreen({
    super.key,
    this.shift,
    this.preferences,
    this.clock,
    this.now,
  });

  /// The shift the cashier is working in, or null when the company runs without shifts.
  final POSShift? shift;

  /// The company's POS preferences, or null when they have not been read.
  ///
  /// Read from the same answer the shift gate is decided on, so this screen does not ask for the
  /// settings a second time. Null means "not known yet", which draws the detail row without the
  /// table and queue fields rather than guessing at them.
  final POSPreferences? preferences;

  /// Time since some fixed point, for telling a scanner from a person. Tests hand in their own.
  final Duration Function()? clock;

  /// The device's date and time, for a promotion with hours. Tests hand in their own; the cart
  /// reads the device's clock otherwise.
  final DateTime Function()? now;

  @override
  State<TillScreen> createState() => _TillScreenState();
}

class _TillScreenState extends State<TillScreen> {
  CartController? _cart;
  CatalogController? _catalog;
  TransactionDetailController? _detail;
  HoldController? _hold;
  QuickCreateAccess? _access;
  PricingSync? _pricingSync;
  MenuOptionsSync? _menuSync;
  SerialSync? _serialSync;
  CatalogSync? _catalogSync;

  /// The products an app from before [CatalogSync] kept, for a device whose server cannot send the
  /// whole catalogue yet.
  List<Product> _olderProducts = const [];
  QueueSync? _queueSync;
  TillCopy? _copy;
  TillRefresh? _tillRefresh;
  SalesCommissionFeature? _salesFeature;
  SalesPickerController? _salesPicker;
  ActivityItemsController? _visits;
  Future<List<CompanyFeature>>? _featuresRead;

  /// One request for the add-ons when several parts ask for them at the same moment.
  Future<List<CompanyFeature>> _companyFeatures(ApiClient client) =>
      _featuresRead ??= FeaturesApi.company
          .call(client)
          .whenComplete(() => _featuresRead = null);
  Timer? _minute;

  /// The company's POS settings in use: the gate's, until a refresh reads them again.
  POSPreferences? _preferences;

  /// A refresh is reading everything: what fails is said once, at its end, in one notice.
  var _refreshing = false;

  /// Whether the till was last told that it prices from the stored lists, so it is told once
  /// when that starts and not at every ask that keeps failing.
  var _toldPricingStored = false;
  final _search = TextEditingController();
  late final ScanKeyboard _scanKeys;
  late final _scans = ScanQueue<ScanAnswer>(
    find: _findScanned,
    apply: _applyScan,
    isPaused: () => !_canScan,
  )..addListener(_onScans);

  /// The routes a scan still reaches: the till, and the cart and the camera over it.
  ModalRoute<Object?>? _route;
  ModalRoute<Object?>? _cartRoute;
  ModalRoute<Object?>? _cameraRoute;

  /// Owns the `client_ref` that makes a retry safe. One per till screen, so the ref belongs to
  /// this cashier's basket and not to another device's.
  CheckoutService? _checkout;

  /// The code typed in the search field and still being looked up: a second Enter adds nothing.
  var _typedCode = '';

  @override
  void initState() {
    super.initState();
    _scanKeys = ScanKeyboard(
      onRead: _onScanRead,
      isInFront: () => _canScan,
      clock: widget.clock,
    );
  }

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    // Runs again whenever something covers the till or uncovers it.
    _route = ModalRoute.of(context);
    _onFrontChanged();
    if (_cart != null) return;
    final services = AppScope.of(context);
    final outletId = services.session.current?.outletId ?? '';
    _preferences = widget.preferences;
    // What the till last read here, for its first draw and for when the server cannot be
    // reached. Per company and outlet, like everything else the tablet keeps.
    final copy = TillCopy(
      store: services.tillCacheStore,
      companyId: services.session.current?.companyId ?? '',
      outletId: outletId,
      now: _deviceNow,
    );
    _copy = copy;
    if (_preferences case final read?) {
      unawaited(copy.keep(preferences: read));
      unawaited(services.receiptLayouts.keep(read));
    } else {
      unawaited(_preferencesFromCopy());
    }
    // The sales commission add-on, read now and with each refresh: the sales fields and checkout read
    // [SalesCommissionFeature.isOn], so it is a listenable held here, not a request per
    // render or per line. A failed read answers what was kept (or off), and the till
    // sells the same either way; nothing is awaited, so the first draw never waits.
    final salesFeature = SalesCommissionFeature(
      api: services.client,
      copy: copy,
      load: () => _companyFeatures(services.client),
    );
    _salesFeature = salesFeature;
    _salesPicker = SalesPickerController(client: services.client, copy: copy);
    unawaited(_readSales(salesFeature, _salesPicker!));
    final visits = ActivityItemsController(
      api: services.client,
      outletId: outletId,
      copy: copy,
      loadFeatures: () => _companyFeatures(services.client),
      now: _deviceNow,
      changes: services.visitsChanged,
    );
    _visits = visits;
    unawaited(visits.refresh());
    final cart = CartController(
      analytics: services.analytics,
      preferences: _preferences,
      outletId: outletId,
      now: widget.now,
    );
    _cart = cart;
    _startPricing(services, cart, outletId);
    _startMenuOptions(services, outletId);
    _startSerials(services, outletId);
    // The payment buttons, read when the prices are: the stored list at once, then the server's.
    // Not awaited, and never throws for a failed read: the payment screen offers the stored list,
    // or the methods the server has always accepted, meanwhile.
    unawaited(services.tenderMethods.load());
    // The receipt logo for this printer's paper width, kept for the bill and receipts printed
    // later, offline included. Not awaited and never a failure the cashier sees: without it the
    // tickets print without a logo.
    unawaited(services.receiptLogo.refresh());
    _checkout = CheckoutService(
      client: services.client,
      // The queue belongs to the tenant the device is paired with, which is why the store is
      // built from the session rather than being a global (`plan/offline-queue/README.md`
      // §4.1). A store bound to another company would read its own queue as empty.
      queue: services.pendingSaleStore,
      analytics: services.analytics,
    );
    _startCatalogue(services);
    final catalog = CatalogController(
      client: services.client,
      outletId: services.session.current?.outletId ?? '',
      analytics: services.analytics,
      copy: copy,
      catalogue: _catalogSync?.copy,
    );
    _catalog = catalog;
    // Not awaited: each part reports its own state, and a bug it rethrows stays loud.
    catalog.load();

    final access = QuickCreateAccess(
      client: services.client,
      membership: resolvePermissionViewer(services.session.current)
          .activeUserCompany,
    );
    _access = access;

    final preferences = _preferences;
    _detail = TransactionDetailController(
      client: services.client,
      outletId: services.session.current?.outletId ?? '',
      copy: copy,
      showTableNumber: preferences?.showTableNumber ?? false,
      showQueueNumber: preferences?.showQueueNumber ?? false,
      queueNumberAuto: preferences?.queueNumberAuto ?? false,
      defaultCustomerId: preferences?.defaultCustomerId,
      // `POST /pos/customers` needs `pos.quick_create` or `master.contact.manage`. Until the
      // cashier's permissions are read the button is not drawn: a control the server refuses is
      // worse than no control (R-26). The owner needs no read and has it from the start.
      canCreateContact: access.canAddCustomer,
      heldQueueNumbers: () async => [
        for (final order in await listHeldOrders(
          services.holdStore,
          services.session.current?.outletId ?? '',
        ))
          order.queueNumber,
      ],
    );
    access.addListener(_applyAccess);
    // Not awaited: the buttons appear when the answer arrives, and a bug it rethrows stays loud.
    access.load();
    // Not awaited: the row shows "Pelanggan" until the name arrives, and a bug it rethrows stays
    // loud.
    _detail!.loadDefault();
    // Not awaited either: the row shows "-" until the queue number arrives.
    _detail!.loadQueueNumber();

    // The customer's categories and the picked channel price the cart.
    _detail!.addListener(_applyDetail);

    final cashierId = services.session.current?.user?.id;
    _hold = HoldController(
      store: services.holdStore,
      outletId: services.session.current?.outletId ?? '',
      cart: _cart!,
      detail: _detail!,
      analytics: services.analytics,
      cashierId: cashierId == null || cashierId.isEmpty ? null : cashierId,
      serialRecipes: () {
        final sync = _serialSync;
        return sync != null && sync.enabled ? sync.recipes : null;
      },
      currentProducts: () => _catalogSync?.products ?? const [],
    );
    // Not awaited: the count shows when it arrives, and a bug it rethrows stays loud.
    _hold!.refresh();
    visits.billing = VisitBilling(
      cart: _cart!,
      detail: _detail!,
      hold: _hold!,
      queue: services.pendingSaleStore,
      onPlaced: () => unawaited(_attachUnknownBundles()),
    );

    // Sales the queue sent (here or later) left the stock, and their numbers with it.
    _queueSync = services.queueSync..salesSent.addListener(_onSalesSent);

    // The shell's refresh button and the return to the app run this screen's refresh. After the
    // frame: attaching tells the shell above, which may be building right now.
    final refresh = services.tillRefresh;
    _tillRefresh = refresh;
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (mounted) refresh.attach(_refreshAll);
    });
    // The shift gate parks the basket through this when the shift turns out to be gone.
    _cartParking = services.cartParking..attach(_parkCart);
    _bookingChime = services.bookingChime?..addListener(_onBookingArrived);
  }

  /// Reads whether Komisi Sales is on and, when it is, the salespeople: they are kept on the tablet,
  /// so the picker has them once the connection is gone.
  Future<void> _readSales(
    SalesCommissionFeature feature,
    SalesPickerController picker,
  ) async {
    final on = await feature.read(now: DateTime.now());
    if (on && mounted) await picker.open();
  }

  BookingChime? _bookingChime;

  /// Names what the sound was about, or stands in for it on a muted device. Over whatever screen
  /// is in front: the cashier may be in the menu or taking a payment.
  void _onBookingArrived() {
    if (!mounted) return;
    final arrived = _bookingChime!.arrived;
    final l10n = L10n.of(context);
    showTopNotice(
      context,
      message: arrived.length == 1
          ? l10n.bookingArrived(
              '${arrived.single.typeName}, ${bookingWhenText(arrived.single)}',
            )
          : l10n.bookingArrivedCount(arrived.length),
      actionLabel: l10n.bookingArrivedView,
      onAction: _openBookings,
    );
  }

  bool _bookingsOpen = false;

  /// Once: the notice of a new booking can be tapped while the list is already open.
  Future<void> _openBookings() async {
    if (!mounted || _bookingsOpen) return;
    _bookingsOpen = true;
    try {
      await showBookingInboxSheet(
        context,
        inbox: AppScope.of(context).bookingInbox,
      );
    } finally {
      _bookingsOpen = false;
    }
  }

  CartParking? _cartParking;

  /// Keeps the basket as a held basket because the shift it was rung up in is gone, before the
  /// gate sends the cashier to the shift screen. Held baskets belong to the outlet, not to a
  /// shift, so it is there to resume once a shift is open again.
  ///
  /// Not while a sale is on its way: that sale is recorded or queued whatever happens next, and
  /// a held copy of its basket could be sold a second time.
  Future<CartParkOutcome> _parkCart() async {
    if (_checkout?.isSending ?? false) return CartParkOutcome.paying;
    // The payment screen or a sheet over the till would outlive it with a basket that is gone.
    Navigator.of(context).popUntil((route) => route.isFirst);
    return switch (await _hold!.hold()) {
      HoldOutcome.held => CartParkOutcome.held,
      HoldOutcome.nothingToHold => CartParkOutcome.nothingToPark,
      HoldOutcome.notStored => CartParkOutcome.notStored,
    };
  }

  /// The gate had no settings to hand over: the ones read here last time stand in, so the
  /// detail row and the tax are drawn as they were rather than guessed.
  Future<void> _preferencesFromCopy() async {
    final kept = (await _copy?.read())?.preferences?.value;
    if (kept == null || !mounted || _preferences != null) return;
    _applyPreferences(kept);
  }

  /// Settings read again: the cart's tax and the detail row follow them at once.
  void _applyPreferences(POSPreferences next) {
    if (next == _preferences) return;
    setState(() => _preferences = next);
    _cart!.preferences = next;
    _detail!.applyPreferences(next);
  }

  /// Reads everything the till shows again, side by side, while the old data stays on screen.
  /// A part that could not be read keeps what it had, and the parts are named in one notice at
  /// the end. Answers whether every part was read.
  Future<bool> _refreshAll() async {
    final services = AppScope.of(context);
    final client = services.client;
    final catalog = _catalog!;
    final detail = _detail!;
    final access = _access!;
    final l10n = L10n.of(context);
    _refreshing = true;
    try {
      // The queue goes too, but its failures are the queue's own status item's to show.
      unawaited(services.queueSync.sync());
      // So does the receipt logo, which is not a part the cashier is told about: a ticket without
      // it still prints.
      unawaited(services.receiptLogo.refresh());
      // Nor the visit count: a read that fails keeps what the button shows.
      unawaited(_visits?.refresh());
      // Nor the catalogue for offline scans: a failed read keeps the one on the device.
      unawaited(_catalogSync?.sync());
      // Nor the online bookings, for the same reason.
      services.refreshBookings();
      // The settings first, then the customers: a new default customer is the one read.
      final settings = _readPart(() async {
        final next = await PosApi.settingsGet(client);
        if (!mounted) return null;
        _applyPreferences(next);
        unawaited(_copy?.keep(preferences: next));
        unawaited(services.receiptLayouts.keep(next));
        return null;
      });
      final parts = <(String, Future<Object?>)>[
        (l10n.tillRefreshPartProducts, _readPart(catalog.refreshProducts)),
        (l10n.tillRefreshPartStock, _readPart(catalog.refreshStock)),
        (
          l10n.tillRefreshPartPricing,
          _readPart(() async {
            final sync = _pricingSync;
            if (sync == null) return null;
            await sync.sync();
            return sync.lastFailure;
          }),
        ),
        (
          l10n.tillRefreshPartMenuOptions,
          _readPart(() async {
            final sync = _menuSync;
            if (sync == null) return null;
            await sync.sync();
            return sync.lastFailure;
          }),
        ),
        (l10n.tillRefreshPartSettings, settings),
        (
          l10n.tillRefreshPartCustomers,
          settings.then((_) => _readPart(detail.refresh)),
        ),
        (
          l10n.tillRefreshPartSerials,
          _readPart(() async {
            final sync = _serialSync;
            if (sync == null) return null;
            await sync.refresh();
            return sync.lastFailure;
          }),
        ),
        (l10n.tillRefreshPartPermissions, _readPart(access.load)),
        (
          l10n.tillRefreshPartPaymentMethods,
          _readPart(() async {
            await services.tenderMethods.load();
            return services.tenderMethods.lastFailure;
          }),
        ),
        (
          l10n.tillRefreshPartSales,
          _readPart(() async {
            final feature = _salesFeature!;
            final on = await feature.read(now: DateTime.now());
            if (!on || !mounted) return feature.lastFailure;
            // Read even when the add-on's own read failed: what was kept says it is on.
            final people = await _salesPicker!.refresh();
            return feature.lastFailure ?? people;
          }),
        ),
        (
          l10n.tillRefreshPartProfile,
          _readPart(() async {
            final user = await fetchProfile(client);
            if (user != null) await services.session.updateUser(user);
            return null;
          }),
        ),
      ];
      final errors = await Future.wait([for (final (_, read) in parts) read]);
      final failed = [
        for (final (index, error) in errors.indexed)
          if (isReportableRefreshFailure(error)) parts[index].$1,
      ];
      if (failed.isNotEmpty) _report(l10n.tillRefreshFailed(failed.join(', ')));
      _recheckShift(services);
      return failed.isEmpty;
    } finally {
      _refreshing = false;
      if (mounted) _toldPricingStored = _pricingSync?.isUsingStored ?? false;
    }
  }

  /// Tells the shift gate the server may be reachable again. A gate standing on the shift kept
  /// for an offline start reads it again (and finds out whether it was closed elsewhere); a gate
  /// on the server's own answer does nothing, so asking costs nothing then.
  void _recheckShift(AppServices services) => services.shiftRecheck.value++;

  /// One part of [_refreshAll]: why it could not be read, or null. A bug is thrown, loud.
  Future<Object?> _readPart(Future<Object?> Function() read) async {
    try {
      return await read();
    } on Object catch (error) {
      if (!isServerOrNetworkFailure(error)) rethrow;
      return error;
    }
  }

  /// The pricing sync changed. Its five-minute asks run on their own, so the first that fails
  /// says that the till prices from the stored lists; the ones that keep failing say nothing new.
  void _onPricing() {
    final sync = _pricingSync;
    if (sync == null || !mounted) return;
    final stored = sync.isUsingStored;
    // A refresh names the part itself, in its own notice.
    if (stored && !_toldPricingStored && !_refreshing) {
      _report(L10n.of(context).tillPricingStale);
    }
    if (!_refreshing) _toldPricingStored = stored;
  }

  /// Sales went out from the queue: their stock and their numbers left the outlet.
  void _onSalesSent() {
    _refreshSerials();
    unawaited(_visits?.refreshCount());
    unawaited(_catalog?.refreshStock());
  }

  /// Keeps every product on the device, to find a scanned code and search offline. Nothing runs
  /// when the app was booted without a store.
  void _startCatalogue(AppServices services) {
    final store = services.catalogStore;
    if (store == null) return;
    final client = services.client;
    final sync = CatalogSync(
      store: store,
      companyId: services.session.current?.companyId ?? '',
      ask: ({version, after}) =>
          PosApi.catalog(client, query: {'version': ?version, 'after': ?after}),
      now: _deviceNow,
    );
    _catalogSync = sync;
    // Not awaited: the till sells while the pages come in.
    unawaited(sync.start());
    unawaited(_readOlderProducts());
  }

  Future<void> _readOlderProducts() async {
    if (await _catalogSync?.copy() != null) return;
    final kept = (await _copy?.read())?.products?.value;
    if (kept != null && mounted) _olderProducts = sellableRows(kept);
  }

  /// Every product this device knows without asking the server.
  List<Product> get _productsHere {
    final products = _catalogSync?.products ?? const <Product>[];
    return products.isEmpty ? _olderProducts : products;
  }

  /// Keeps the add-on groups current, and the products that offer them. Nothing runs when the app
  /// was booted without a store: every product is then rung up with one tap, as it is while
  /// nothing was synced.
  void _startMenuOptions(AppServices services, String outletId) {
    final store = services.menuOptionsCacheStore;
    if (store == null) return;
    final client = services.client;
    final sync = MenuOptionsSync(
      store: store,
      companyId: services.session.current?.companyId ?? '',
      outletId: outletId,
      fetch: () => PosApi.menuOptions(client, query: {'outlet_id': outletId}),
    );
    _menuSync = sync;
    // Not awaited: the stored list, then the answer, reach the till when they arrive.
    sync.start();
  }

  /// Keeps the serial and production numbers on hand current and the cart filling and checking
  /// from them (`plan/nomor-seri`): read where the shift sells from, again after every sale that
  /// went through (here or from the queue). Nothing runs when the app was booted without a store,
  /// and then the till sells without numbers.
  void _startSerials(AppServices services, String outletId) {
    final store = services.serialCacheStore;
    if (store == null) return;
    final client = services.client;
    final sync = SerialSync(
      store: store,
      companyId: services.session.current?.companyId ?? '',
      outletId: outletId,
      warehouseId: widget.shift?.warehouseId,
      fetch: (query) => PosApi.serialNumbers(client, query: query),
      fetchRequired: () async =>
          (await MasterApi.preferences(client)).serialNumberRequired,
      fetchLookup: (query) => PosApi.serialNumbersLookup(client, query: query),
    );
    _serialSync = sync;
    sync.addListener(_applySerials);
    _applySerials();
    // Not awaited: the till sells without numbers until the stored list (or the answer) arrives.
    sync.start();
  }

  /// The add-on came on or went off, or the numbers changed: the cart fills from them only while
  /// it is on.
  void _applySerials() {
    final sync = _serialSync;
    _cart!.serialSource = sync != null && sync.enabled
        ? CartSerialSource(
            numbers: () => sync.numbers,
            taken: () => _hold?.takenSerials ?? const [],
            today: () => localToday(_deviceNow()),
            onShort: _reportShort,
          )
        : null;
  }

  /// Sales went out (here or from the queue): their numbers left the stock.
  void _refreshSerials() => unawaited(_serialSync?.refresh());

  bool get _serialsOn => _serialSync?.enabled ?? false;

  @override
  void didUpdateWidget(TillScreen oldWidget) {
    super.didUpdateWidget(oldWidget);
    // Another shift: its warehouse may be another, and the numbers are read for it.
    if (oldWidget.shift?.id != widget.shift?.id ||
        oldWidget.shift?.warehouseId != widget.shift?.warehouseId) {
      _serialSync?.setWarehouse(widget.shift?.warehouseId);
    }
    // The gate read the settings again (a shift opened, say): the till follows them.
    final preferences = widget.preferences;
    if (preferences != null && preferences != oldWidget.preferences) {
      _applyPreferences(preferences);
    }
  }

  /// Keeps the promotions and price adjustments in sync and the cart priced from them
  /// (`plan/promo-diskon`): the sync's answers go to the cart, and the cart reads the clock again
  /// every minute, since a promotion with hours starts and stops on its own. Nothing runs when the
  /// app was booted without a cache store.
  void _startPricing(
    AppServices services,
    CartController cart,
    String outletId,
  ) {
    final store = services.pricingCacheStore;
    if (store == null) return;
    final client = services.client;
    final sync = PricingSync(
      store: store,
      companyId: services.session.current?.companyId ?? '',
      outletId: outletId,
      // With the channel marker: the channel list, the outlet's default and the promotions of
      // every channel come only to a device that asks for them.
      fetchPromotions: () => PosApi.promotions(
        client,
        query: {'outlet_id': outletId, ...posSalesChannelsQuery},
      ),
      fetchPriceAdjustments: () => PosApi.priceAdjustments(
        client,
        query: {
          'outlet_id': outletId,
          ...posSalesChannelsQuery,
          ...posUnitsQuery,
        },
      ),
      // A sync that reached the server is the till's sign the connection is back: a customer
      // that could not be read offline is read again, and their live pricing replaces the one
      // the sale carried.
      onReached: () {
        final detail = _detail;
        if (detail != null) unawaited(detail.retryUnreadContacts());
        // The same sign for the shift gate: the drawer this till sells into on the kept copy is
        // checked against the server's.
        _recheckShift(services);
      },
    );
    _pricingSync = sync;
    sync.addListener(() => cart.setPricing(sync.snapshot));
    sync.addListener(_onPricing);
    // Not awaited: the cart prices as before until the answer (or the cache) arrives.
    sync.start();
    _minute = Timer.periodic(const Duration(minutes: 1), (_) {
      cart.refreshClock();
    });
  }

  /// The detail's customer and channel to the cart. The two controllers do not listen to each
  /// other (`LAPORAN-A.md`), so this is the one wire between them; both setters are no-ops when
  /// nothing changed.
  void _applyDetail() {
    final detail = _detail!.detail;
    _cart!
      ..setCustomer(detail.pricingCustomer)
      ..setSalesChannel(detail.salesChannelId);
  }

  /// The cashier's permissions arrived: the customer picker follows them, and the header and the
  /// catalogue redraw from [_access].
  void _applyAccess() {
    _detail!.canCreateContact = _access!.canAddCustomer;
    // The cart's promotion actions are drawn from the same answer.
    if (mounted) setState(() {});
  }

  @override
  void dispose() {
    _minute?.cancel();
    // In a microtask: telling the shell now would rebuild it while the tree is being torn down.
    // A newer till's refresh, attached meanwhile, stays.
    final refresh = _tillRefresh;
    if (refresh != null) scheduleMicrotask(() => refresh.detach(_refreshAll));
    _cartParking?.detach(_parkCart);
    _bookingChime?.removeListener(_onBookingArrived);
    _copy?.close();
    _pricingSync?.dispose();
    _queueSync?.salesSent.removeListener(_onSalesSent);
    _menuSync?.dispose();
    _serialSync?.dispose();
    _catalogSync?.dispose();
    _detail?.removeListener(_applyDetail);
    _scanKeys.dispose();
    _scans.dispose();
    _exitWaiting.dispose();
    _access?.removeListener(_applyAccess);
    _access?.dispose();
    _salesPicker?.dispose();
    _visits?.dispose();
    _salesFeature?.dispose();
    _search.dispose();
    _hold?.dispose();
    _detail?.dispose();
    _catalog?.dispose();
    _cart?.dispose();
    super.dispose();
  }

  /// Parks the basket under a name the cashier gives it, and clears the till for the next
  /// customer.
  Future<void> _holdBasket() async {
    final hold = _hold!;
    final name = await showHoldNameDialog(
      context,
      initial: hold.resumedLabel ?? '',
    );
    if (name == null || !mounted) return;
    final l10n = L10n.of(context);
    final outcome = await hold.hold(label: name);
    final message = switch (outcome) {
      HoldOutcome.held => l10n.tillHoldDone,
      HoldOutcome.notStored => l10n.tillHoldNotStored,
      // The button is absent on an empty till, so there is nothing to say.
      HoldOutcome.nothingToHold => null,
    };
    if (message != null) _report(message);
  }

  /// Opens the list of held baskets.
  Future<void> _openHeld() => showHeldOrdersSheet(
    context,
    hold: _hold!,
    onResume: _resumeHeld,
    onMerge: _mergeHeld,
    onPrintBill: _printHeldBill,
  );

  /// Prints the basket on the till as a bill, before it is paid (KONTRAK-POS-FLUTTER §12): the
  /// figures the footer shows ([CartController.summary]), on the receipt's printer, with no
  /// request to the server and nothing changed on the till.
  Future<void> _printBill() {
    final cart = _cart!;
    final detail = _detail!.detail;
    return _runBillPrint(
      (header) => cartBillSale(
        lines: cart.lines,
        transactionPromotions: cart.transactionPromotions,
        summary: cart.summary,
        preferences: _preferences,
        printedAt: header.printedAt,
        outletName: header.outletName,
        cashierName: header.cashierName,
        customerName: detail.customerName,
        tableNumber: detail.tableNumber,
        queueNumber: detail.queueNumber,
        // Off: a basket held while it was on still carries numbers, and they are not printed.
        serials: _serialsOn,
        salesCommission: _salesOn,
        salesId: detail.salesId,
        salesName: detail.salesName,
      ),
      channelId: cart.salesChannelId,
      note: detail.customerMemo,
    );
  }

  /// Prints a held basket's bill without resuming it: worked out as it would be on the till now,
  /// for the customer it was held with, and named by the name it was held with (or one this till
  /// already knows, [HoldController.billCustomerName]).
  Future<void> _printHeldBill(HeldOrder order) {
    final hold = _hold!;
    final held = heldTransactionDetail(order);
    final basket = hold.summarize(order);
    return _runBillPrint(
      (header) => cartBillSale(
        lines: basket.lines,
        transactionPromotions: basket.transactionPromotions,
        summary: basket.summary,
        preferences: _preferences,
        printedAt: header.printedAt,
        outletName: header.outletName,
        cashierName: header.cashierName,
        customerName: hold.billCustomerName(order),
        tableNumber: held.tableNumber,
        queueNumber: held.queueNumber,
        serials: _serialsOn,
        salesCommission: _salesOn,
        salesId: held.salesId,
        salesName: held.salesName,
      ),
      channelId: _cart!.channelOf(held.salesChannelId),
      note: held.customerMemo,
    );
  }

  /// Whether the sales commission add-on is on: with it off no slip names a salesperson.
  bool get _salesOn => _salesFeature?.isOn.value ?? false;

  /// The name of a channel the sync lists, for a receipt layout that prints it.
  String? _channelName(String id) => _cart!.salesChannels
      .where((channel) => channel.id == id)
      .firstOrNull
      ?.name;

  /// The device's clock, which is what a bill is stamped with; tests hand in their own.
  DateTime _deviceNow() => (widget.now ?? DateTime.now)();

  /// The receipt's print flow for a bill: the printer is set up first when there is none, and a
  /// failure says what it says for a receipt (`runPrint`).
  ///
  /// [build] gets the header the till knows without a request: the print time, the cashier, and
  /// the outlet's name kept on the tablet from a receipt (none when it was never read). The shop's
  /// receipt footer comes from the settings the till read last, else the ones kept on the tablet.
  Future<void> _runBillPrint(
    BillSale Function(
      ({String printedAt, String? outletName, String? cashierName}) header,
    )
    build, {
    required String channelId,
    required String note,
  }) {
    final services = AppScope.of(context);
    final l10n = L10n.of(context);
    final session = services.session.current;
    return runPrint(
      context,
      successMessage: l10n.billSent,
      analyticsEvent: 'tenant_bill_printed',
      print: () async => printBill(
        outletId: session?.outletId ?? '',
        channelName: _channelName(channelId),
        note: note,
        build((
          // In UTC with its zone marked, as a queued sale's `paid_at`: the slip shows it in the
          // device's zone, never a local time read as another zone's.
          printedAt: _deviceNow().toUtc().toIso8601String(),
          outletName: await readCachedOutletName(
            services.store,
            session?.outletId ?? '',
          ),
          cashierName: session?.user?.name,
        )),
        footerText: _preferences?.receiptFooterText,
        printer: services.printer,
        printQueue: services.printQueue,
        store: services.store,
        l10n: l10n,
        platform: defaultTargetPlatform,
        receiptLogo: services.receiptLogo,
        receiptLayouts: services.receiptLayouts,
        companyName: session?.pairedCompanyName,
      ),
    );
  }

  /// Takes a held basket back onto the till, parking the one that was there.
  Future<void> _resumeHeld(HeldOrder order) async {
    final outcome = await _hold!.resume(order);
    if (!mounted) return;
    if (outcome == ResumeOutcome.currentNotStored) {
      _report(L10n.of(context).tillResumeNotStored);
      return;
    }
    // The list has done its job; the basket is on the till.
    Navigator.of(context).pop();
  }

  /// Merges a held basket into the one on the till. The sheet stays open, refreshed: a cashier
  /// folding several baskets into one should not have to reopen it each time.
  Future<void> _mergeHeld(HeldOrder order) async {
    final outcome = await _hold!.merge(order);
    if (!mounted) return;
    final l10n = L10n.of(context);
    final message = switch (outcome) {
      MergeOutcome.merged => l10n.tillMergeDone(order.label),
      MergeOutcome.sourceMissing => l10n.tillMergeGone(order.label),
      MergeOutcome.notStored => l10n.tillMergeNotStored,
      MergeOutcome.serialConflict => l10n.mergeSerialConflict(
        _hold!.serialConflicts.join(', '),
      ),
      // The button is off on an empty till, so there is nothing to say.
      MergeOutcome.cartEmpty => null,
    };
    if (message != null) _report(message);
  }

  /// Opens the move-items sheet and, when the cashier confirms, moves the picked lines to the
  /// basket they chose. Nothing changes on the till until the queue has kept the result.
  Future<void> _moveLines() async {
    final cart = _cart!;
    final hold = _hold!;
    if (cart.lines.isEmpty) return;
    // Fresh targets: another till tab or a dropped basket may have changed the queue.
    await hold.refresh();
    if (!mounted) return;
    final request = await showMoveLinesSheet(
      context,
      lines: cart.lines.toList(),
      targets: hold.waiting,
      preferences: _preferences,
    );
    if (request == null || !mounted) return;
    final result = await hold.moveLines(
      request.selection,
      targetId: request.targetId,
      newLabel: request.newLabel,
      picks: request.picks,
    );
    if (!mounted) return;
    final l10n = L10n.of(context);
    final message = switch (result.outcome) {
      MoveOutcome.moved => l10n.tillMoveLinesDone(
        formatSerialCount(result.pieces),
        result.targetLabel,
      ),
      MoveOutcome.targetMissing => l10n.tillMoveLinesTargetMissing,
      MoveOutcome.notStored => l10n.tillMoveLinesNotStored,
      MoveOutcome.serialConflict => l10n.moveSerialConflict(
        hold.serialConflicts.join(', '),
        result.targetLabel,
      ),
      // The sheet refuses to confirm with nothing picked.
      MoveOutcome.nothingSelected => null,
    };
    if (message != null) _report(message);
  }

  /// Adds a product the till does not know yet, named from [name] or with the scanned [barcode],
  /// and rings it up.
  ///
  /// It goes straight into the cart: it was added because a customer is holding it. The search
  /// that missed is cleared so the grid shows the catalogue again.
  Future<void> _addNewProduct(String name, {String barcode = ''}) async {
    if (!mounted) return;
    _closeCamera();
    final created = await showQuickProductSheet(
      context,
      initialName: name,
      initialBarcode: barcode,
    );
    if (created == null || !mounted) return;
    unawaited(_add(created));
    _clearSearch();
    _report(L10n.of(context).quickProductAdded(created.name));
  }

  void _clearSearch() {
    _typedCode = '';
    _search.clear();
    _catalog!.setSearch('');
  }

  /// Every way a product is rung up comes through here (a tap, a scan, the search field, a product
  /// just added), so a menu with add-on groups always asks for them first.
  ///
  /// The row of a variant group is no product to sell: the panel picks one of its variants, unless
  /// there is only one. [unit] is the unit that was scanned, null for the product's own.
  ///
  /// Ends once every dialog it opens is open, so the next scan knows to wait for them.
  Future<void> _add(Product picked, {CartUnit? unit}) async {
    final variants = variantsOf(picked);
    final product = variants.length == 1 ? variants.single : picked;
    if (variants.length <= 1 && _menuGroupsOf(product.id).isEmpty) {
      return _ringUp(product, unit: unit);
    }
    unawaited(_pickMenu(product, unit: unit));
  }

  List<AddonGroup> _menuGroupsOf(String productId) =>
      menuOptionGroups(_menuSync?.options, productId);

  /// Opens the options panel on [product]. [edit] is the menu in the cart it changes.
  ///
  /// Scans wait while it is open: this screen is not the one in front ([_canScan]).
  Future<MenuOptionsOrder?> _openMenuOptions(
    Product product, {
    MenuOptionsEdit? edit,
    CartUnit? unit,
  }) {
    _closeCamera();
    final stock = _catalog!.stock.state;
    return showMenuOptionsSheet(
      context,
      product: product,
      unit: unit,
      groupsOf: _menuGroupsOf,
      products: _menuSync?.options?.products ?? const [],
      stock: stock is Ready<Map<String, num>> ? stock.data : null,
      pricing: _cart!.gridPricing,
      edit: edit,
    );
  }

  /// Asks what the menu [picked] is ordered with and rings it up, then asks for its numbers the
  /// way a tap does, on the very line it landed on. [serial] is the number that was scanned to
  /// ring it up.
  Future<void> _pickMenu(
    Product picked, {
    CartSerial? serial,
    CartUnit? unit,
  }) async {
    final order = await _openMenuOptions(picked, unit: unit);
    if (order == null || !mounted) return;
    final product = order.product;
    final cart = _cart!;
    final sync = _serialSync;
    final on = sync != null && sync.enabled;
    final known = on && product.type == ProductType.bundle
        ? readBundleComponents(sync.recipes, product.id)
        : null;
    final lineId = cart.addMenu(
      product,
      order.selection,
      qty: order.qty,
      note: order.note,
      unit: unit,
      serial: serial,
      bundleComponents: known,
    );
    HapticFeedback.lightImpact();
    if (!on) return;
    if (productTracking(product) == SerialTracking.unique) {
      final line = cart.inputLines.where((l) => l.id == lineId).firstOrNull;
      if (line != null && serialsFilled(line.serials) < lineBaseQty(line)) {
        unawaited(_openSerial(lineId));
      }
    } else if (product.type == ProductType.bundle) {
      if (known == null) {
        unawaited(_ringBundle(product, lineId: lineId));
      } else if (known.isNotEmpty) {
        _openBundleComponent(product.id, lineId: lineId);
      }
    }
  }

  /// "Ubah pilihan" on the menu [lineId] of the cart.
  Future<void> _changeMenu(String lineId) async {
    final cart = _cart!;
    final line = cart.lines.where((l) => l.id == lineId).firstOrNull;
    if (line == null) return;
    final current = currentPicks(
      _menuGroupsOf(line.product.id),
      cart.lines,
      lineId,
    );
    final sold = lineUnit(line);
    final order = await _openMenuOptions(
      line.product,
      edit: (picks: current.picks, gone: current.gone, qty: line.qty),
      unit: sold.isOwn
          ? null
          : CartUnit(unitId: sold.unitId, factor: sold.factor),
    );
    if (order == null || !mounted) return;
    cart.changeMenu(lineId, order.selection);
  }

  /// Selling a line in another unit.
  late final _units = CartUnitOptions(
    priceOf: _cart!.priceOf,
    onChange: _cart!.setUnit,
    onUseLatest: _useLatestUnit,
  );

  /// Takes over what the unit of the line holds now. A worker's charge takes it without changing
  /// anything else the worker wrote.
  void _useLatestUnit(String lineId) {
    final cart = _cart!;
    final line = cart.inputLines.where((l) => l.id == lineId).firstOrNull;
    if (line == null) return;
    if (line.charge != null) return cart.takeChargeContent(lineId);
    if (staleLineUnit(line) case StaleContent(:final factor)) {
      cart.setUnit(
        lineId,
        CartUnit(unitId: lineUnit(line).unitId, factor: factor),
      );
    }
  }

  /// Without a synced list nothing can be said about what a menu offers, so nothing is changed.
  CartMenuOptions? get _menuOptions {
    final options = _menuSync?.options;
    if (options == null) return null;
    return CartMenuOptions(
      canEdit: (line) => canEditMenuOptions(options, _cart!.lines, line),
      onEdit: _changeMenu,
    );
  }

  /// Rings [product] up. With the serial add-on on, a phone opens its IMEI dialog (it is sold by
  /// its IMEI), and a bundle opens the first of its numbered components still short of numbers
  /// (`pos-cart-page.tsx` `addProduct`). A production-number line fills itself in the cart.
  Future<void> _ringUp(Product product, {CartUnit? unit}) async {
    final sync = _serialSync;
    final on = sync != null && sync.enabled;
    final known = on && product.type == ProductType.bundle
        ? readBundleComponents(sync.recipes, product.id)
        : null;
    _cart!.add(product, unit: unit, bundleComponents: known);
    HapticFeedback.lightImpact();
    if (!on) return;
    if (productTracking(product) == SerialTracking.unique) {
      final sold = cartUnitFields(product, unit);
      final line = _cart!.inputLines
          .where(
            (l) =>
                l.product.id == product.id &&
                sameLineUnit(
                  l,
                  l.copyWith(unitId: sold.unitId, unitFactor: sold.unitFactor),
                ) &&
                l.charge == null &&
                !isAddonLine(l) &&
                (l.note ?? '').isEmpty,
          )
          .firstOrNull;
      if (line != null) unawaited(_openSerial(line.id));
    } else if (product.type == ProductType.bundle) {
      if (known == null) {
        await _ringBundle(product);
      } else if (known.isNotEmpty) {
        _openBundleComponent(product.id);
      }
    }
  }

  /// A bundle rung up before the serial sync knew its recipe: read from the bundle itself, online
  /// only (`loadBundleComponents`). Offline the line stays and the cashier is told. [lineId] is the
  /// line it landed on, when the caller knows it.
  Future<void> _ringBundle(Product product, {String? lineId}) async {
    final sync = _serialSync!;
    final client = AppScope.of(context).client;
    final components = await loadBundleComponents(
      sync.recipes,
      product,
      (id) async =>
          (await ProductsApi.get(client, (id: id)).timeout(_productReadLimit))
              .bundleComponents,
    );
    if (!mounted) return;
    if (components == null) {
      _report(L10n.of(context).serialBundleRecipeUnknown(product.name));
      return;
    }
    _cart!.attachComponents(product.id, components);
    if (components.isNotEmpty) {
      _openBundleComponent(product.id, lineId: lineId);
    }
  }

  /// A visit put bundles on the cart before any serial sync knew the recipes: asks for them once, for
  /// all of them. No number dialog opens; Pay asks for the numbers the company requires.
  Future<void> _attachUnknownBundles() async {
    final sync = _serialSync;
    if (sync == null || !sync.enabled || sync.recipes != null) return;
    final bundles = {
      for (final line in _cart!.inputLines)
        if (line.product.type == ProductType.bundle &&
            line.bundleComponents == null &&
            !isAddonLine(line))
          line.product.id: line.product.name,
    };
    if (bundles.isEmpty) return;
    await sync.refresh();
    if (!mounted) return;
    if (sync.recipes == null) {
      _report(
        L10n.of(context).serialBundleRecipeUnknown(bundles.values.join(', ')),
      );
      return;
    }
    for (final id in bundles.keys) {
      _cart!.attachComponents(id, readBundleComponents(sync.recipes, id)!);
    }
  }

  /// Opens the first numbered component of the bundle [productId] that still needs numbers: of the
  /// line [lineId] when it is known, else of the product's line without a note.
  void _openBundleComponent(String productId, {String? lineId}) {
    final bundle = _cart!.inputLines
        .where(
          (l) =>
              numberedBundle(l) &&
              (lineId != null
                  ? l.id == lineId
                  : l.product.id == productId &&
                        l.charge == null &&
                        !isAddonLine(l) &&
                        (l.note ?? '').isEmpty),
        )
        .firstOrNull;
    if (bundle == null) return;
    final short = serialView([bundle])
        .where((v) => v.qty > serialsFilled(v.serials))
        .firstOrNull;
    if (short != null) unawaited(_openSerial(short.id));
  }

  /// The number dialog of the row [serialLineId]: a line's own id, or a bundle component's
  /// (`bundleSerialLineId`). After a component is saved the next one of the same bundle still
  /// short of numbers opens, as on the web.
  Future<void> _openSerial(String serialLineId) async {
    var target = serialLineId;
    while (mounted) {
      final sync = _serialSync;
      if (sync == null || !sync.enabled) return;
      final cart = _cart!;
      final lines = cart.inputLines.toList();
      final view = serialView(lines);
      final line = view.where((l) => l.id == target).firstOrNull;
      if (line == null) return;
      final l10n = L10n.of(context);
      final component = componentOfSerialLineId(target);
      final bundle = component == null
          ? null
          : lines.where((l) => l.id == component.lineId).firstOrNull;
      final title = component == null || bundle == null
          ? null
          : l10n.serialComponentTitle(
              bundle.bundleComponents
                      ?.where((c) => c.productId == component.productId)
                      .firstOrNull
                      ?.name ??
                  '',
              bundle.product.name,
            );
      _closeCamera();
      final saved = await showSerialNumberDialog(
        context,
        line: line,
        // A component is counted in its own unit, whatever the bundle is sold in.
        sold: component == null
            ? lines.where((l) => l.id == target).firstOrNull
            : null,
        lines: view,
        taken: _hold!.takenSerials,
        numbers: sync.numbers,
        lookup: sync.lookup,
        title: title,
        today: localToday(_deviceNow()),
      );
      if (saved == null || !mounted) return;
      if (component == null) {
        cart.setLineSerials(target, saved);
        return;
      }
      cart.setComponentSerials(component.lineId, component.productId, saved);
      final updated = cart.inputLines
          .where((l) => l.id == component.lineId)
          .firstOrNull;
      if (updated == null) return;
      final views = serialView([updated]);
      final at = views.indexWhere((v) => v.id == target);
      final next = views
          .skip(at + 1)
          .where((v) => v.qty > serialsFilled(v.serials))
          .firstOrNull;
      if (next == null) return;
      target = next.id;
    }
  }

  /// The production-number lines the lots on hand could not cover.
  void _reportShort(List<SerialAutofillShort> short) {
    if (!mounted) return;
    final l10n = L10n.of(context);
    for (final s in short) {
      _report(
        l10n.serialAutofillShort(
          s.line.product.name,
          formatSerialCount(s.filled),
          formatSerialCount(s.line.qty),
        ),
      );
    }
  }

  /// Why [lines] may not be paid as far as numbers go, or null when they may
  /// (`serialPayGate`): a line with more numbers than units always; one short of numbers only when
  /// the company requires them. Nothing while the add-on is off.
  String? _payBlockedReason(List<CartLine> lines) {
    final sync = _serialSync;
    if (sync == null || !sync.enabled) return null;
    final required = sync.required;
    final view = serialView(lines);
    final gate = serialPayGate(view, required: required);
    if (gate.ok) return null;
    final l10n = L10n.of(context);
    final exceeds = gate.exceeds.firstOrNull;
    if (exceeds != null) {
      return l10n.serialPayExceeds(
        exceeds.productName,
        formatSerialCount(exceeds.filled),
        formatSerialCount(exceeds.quantity),
      );
    }
    final missing = required ? gate.missing.firstOrNull : null;
    if (missing == null) return null;
    final line = view.where((l) => l.id == missing.lineId).firstOrNull;
    return l10n.serialPayMissing(
      line != null && productTracking(line.product) == SerialTracking.unique
          ? l10n.serialKindUnique
          : l10n.serialKindBatch,
      missing.productName,
      formatSerialCount(missing.filled),
      formatSerialCount(missing.quantity),
    );
  }

  /// The row of numbers under a line opens its dialog; absent while the add-on is off.
  CartSerialSupport? get _serialSupport =>
      _serialsOn ? CartSerialSupport(onOpen: _openSerial) : null;

  /// Opens the split-bill sheet and, when the cashier picks a part, takes the money for it.
  ///
  /// Nothing on the cart changes until the part is paid: closing the sheet or cancelling the
  /// payment leaves the basket exactly as it was.
  Future<void> _split() async {
    final cart = _cart!;
    if (!cart.canSplit) return;
    final part = await showSplitBillSheet(
      context,
      lines: cart.lines.toList(),
      billDiscount: cart.billDiscount,
      preferences: _preferences,
      planner: cart.planPart,
      // The IMEIs the cashier ticks go with the part.
      serialPlanner: cart.planPart,
    );
    if (part == null || !mounted) return;
    await _pay(part: part);
  }

  /// Takes the money, for the whole basket or, with [part], for one part of a split bill.
  ///
  /// The payment screen is pushed, not shown as a dialog: the cashier is counting notes and
  /// reading a figure, and the catalogue is not what they are looking at (`plan/ui/README.md`
  /// §1). The basket is emptied only after the server has recorded the sale. A part leaves the
  /// rest of the basket standing instead.
  Future<void> _pay({SplitPlan? part}) async {
    final cart = _cart!;
    if (cart.lines.isEmpty) return;
    // Every way to Pay comes here (the pane, the bar, a part of a split bill): the part being paid
    // must have its numbers in order too, not only the whole cart.
    final blocked = _payBlockedReason(part?.partLines ?? cart.lines);
    if (blocked != null) {
      _report(blocked);
      return;
    }
    final services = AppScope.of(context);
    final current = services.session.current;
    if (current == null) return;
    // The outlet's name kept on the tablet from a receipt, for the temporary receipt of a sale
    // that cannot be sent: read from the tablet only, so paying stays as fast offline.
    final outletName = await readCachedOutletName(
      services.store,
      current.outletId,
    );
    if (!mounted) return;

    final outcome = await Navigator.of(context).push<CheckoutOutcome>(
      MaterialPageRoute(
        builder: (context) => PaymentScreen(
          grandTotal: part?.partTotal ?? cart.payable,
          billDiscount: part?.partDiscount ?? cart.billDiscount,
          lines: part?.partLines ?? cart.lines,
          transactionPromotions: switch (part) {
            PromotionSplitPlan(:final partTransactionPromotions) =>
              partTransactionPromotions,
            null => cart.transactionPromotions,
            _ => const [],
          },
          discountOverrides: cart.promotionHeader.discountOverrides,
          removedChargeIds: cart.removedChargeIds,
          preferences: _preferences,
          shiftId: widget.shift?.id,
          outletId: current.outletId,
          companyId: current.companyId,
          cashierId: current.user?.id ?? '',
          // The cashier's name comes from the session. The outlet's is not on the shift: it is
          // the one kept from a receipt, and the formatter prints no line when there is none
          // (`plan/offline-queue/README.md` §4.2).
          cashierName: current.user?.name,
          outletName: outletName,
          detail: _detail!.detail,
          soldToName: _detail!.soldToName,
          salesId: _detail!.detail.salesId,
          salesCommission: _salesOn,
          // The effective channel, the outlet's default included: what the basket was priced on.
          salesChannelId: cart.salesChannelId,
          salesChannelName: _channelName(cart.salesChannelId),
          onCancel: () => Navigator.of(context).pop(),
          submit: (draft, {required entry}) async {
            final outcome = await _checkout!.submit(draft, entry: entry);
            // What has to change is on the cart, so the payment closes.
            if (outcome
                case CheckoutRejected(isShiftGone: false, refusedUnits: _?)
                when context.mounted) {
              Navigator.of(context).pop(outcome);
            }
            return outcome;
          },
          serials: _serialsOn,
          methods: services.tenderMethods.options,
        ),
      ),
    );
    if (!mounted) return;

    // A sale that is written down is done as far as the cashier is concerned: the customer gets
    // their change and their receipt, and the queue sends it when it can. A sale the server
    // recorded is the only other one that finishes the payment. A refusal leaves the basket
    // exactly as it was, so the cashier can try again with the same items rather than re-scanning
    // what is in front of them.
    final Widget done;
    String? assignedQueueNumber;
    switch (outcome) {
      case CheckoutQueued(:final entry):
        done = DoneScreen(
          pending: entry,
          continuesOrder: part != null,
          onNewSale: () => Navigator.of(context).pop(),
        );
      case CheckoutSynced(:final sale):
        assignedQueueNumber = sale.queueNumber;
        // The numbers and the pieces just sold left the outlet's stock.
        if (_serialsOn) _refreshSerials();
        unawaited(_catalog!.refreshStock());
        done = DoneScreen(
          sale: sale,
          continuesOrder: part != null,
          onNewSale: () => Navigator.of(context).pop(),
        );
      case CheckoutRejected(isShiftGone: true):
        // Paying again cannot work: the gate reads the shift again, parks this basket and sends
        // the cashier to the shift screen.
        services.shiftRejected.value++;
        return;
      case CheckoutRejected(:final refusedUnits?):
        await _showChangedUnits(refusedUnits);
        return;
      case _:
        return;
    }

    // Queued or posted, the visit it paid for is no longer waiting.
    unawaited(_visits?.refreshCount());

    if (part == null) {
      // Before the cart is cleared, not after: emptying the cart makes the hold controller forget
      // which basket it was a copy of, and the paid one would stay in the queue to be sold again.
      await _hold!.paid();
      if (!mounted) return;
      cart.clear();
      // The detail belonged to the sale that was just paid for. The next customer starts fresh,
      // with the company's default customer attached again.
      _detail!.reset();
    } else {
      // The rest of the bill stays on the till with its customer, memo and table. The queue number
      // the server gave the first part stays too, so the following parts carry the same one.
      cart.applyPaidPart(part);
      final queue = assignedQueueNumber?.trim() ?? '';
      if (queue.isNotEmpty) _detail!.setQueueNumber(queue);
      await _hold!.keepRemaining();
      if (!mounted) return;
    }
    await Navigator.of(context)
        .push<void>(MaterialPageRoute(builder: (_) => done));
  }

  /// The unit of a line was changed or removed in the back office after it came onto the cart. The
  /// lines get the units of now and say so themselves; what the cashier entered stays.
  Future<void> _showChangedUnits(RefusedUnits refused) async {
    _report(refused.message);
    unawaited(_catalogSync?.sync());
    try {
      final page = await ProductsApi.list(
        AppScope.of(context).client,
        query: {
          'ids': refused.productIds.join(','),
          'page_size': refused.productIds.length,
        },
      );
      if (mounted) _cart!.refreshUnits(page.items);
    } on Object catch (error) {
      // The message still names the item and what changed.
      if (!isServerOrNetworkFailure(error)) rethrow;
    }
  }

  /// Whether a code that is read now is for the till: nothing is over it but the cart or the camera.
  bool get _canScan =>
      (_route?.isCurrent ?? false) ||
      (_cartRoute?.isCurrent ?? false) ||
      (_cameraRoute?.isCurrent ?? false);

  /// Something covered the till, or uncovered it: the scans that waited for it go on.
  void _onFrontChanged() {
    if (_canScan) {
      _scans.wake();
    } else if (_exit != null) {
      // Told after the frame: this runs while the tree is being built.
      WidgetsBinding.instance.addPostFrameCallback((_) {
        if (mounted && !_canScan) _cancelExit();
      });
    }
  }

  /// A scanner, or its keys in the search field.
  void _onScanRead(ScanRead read) {
    if (read.inField) {
      _clearSearch();
      _lateKeys = (code: read.code, until: _sinceOpen.elapsed + _lateKeysFor);
    }
    unawaited(_scans.scan(read.code.trim(), ScanSource.scanner));
  }

  /// Android puts a key into the field a moment after it was read here, so the last characters of
  /// a scan can land in a field that was already emptied.
  ({String code, Duration until})? _lateKeys;
  final _sinceOpen = Stopwatch()..start();

  void _onSearchChanged(String text) {
    _typedCode = '';
    if (_lateKeys case final late?
        when text.isNotEmpty &&
            _sinceOpen.elapsed < late.until &&
            late.code.endsWith(text)) {
      _search.clear();
      return;
    }
    _catalog!.setSearch(text);
  }

  /// What [code] stands for. Read beside the codes before it, so it must not look at the cart.
  Future<ScanAnswer> _findScanned(String code) {
    final client = AppScope.of(context).client;
    final sync = _serialSync;
    final serials = sync != null && sync.enabled ? sync : null;
    return findScannedCode(
      code,
      askProduct: (asked) => ProductsApi.byCode(client, query: {'code': asked}),
      copy: (asked) => findByCode(_productsHere, asked),
      serialsHere: (asked) =>
          serials == null ? const [] : findCachedSerial(serials.numbers, asked),
      askSerials: (asked) async =>
          serials == null ? const [] : await serials.lookup(asked),
    );
  }

  /// Puts what a code stands for on the cart, and tells the cashier with a sound and in words.
  Future<ScanOutcome?> _applyScan(
    String code,
    ScanSource source,
    ScanAnswer answer,
  ) async {
    if (!mounted) return null;
    final services = AppScope.of(context);
    if (source != ScanSource.typed && answer is! ScanFailed) {
      unawaited(
        services.analytics.logEvent(
          'tenant_barcode_scanned',
          parameters: {'found': answer is ScannedProduct},
        ),
      );
    }
    // Enter pressed out of habit after a name: the grid already shows what matches it.
    if (source == ScanSource.typed &&
        (answer is ScannedUnknown || answer is ScannedNotOnDevice)) {
      return null;
    }
    final outcome = await _landScan(code, answer);
    if (!mounted) return outcome;
    final sound = services.sound;
    if (sound != null) {
      outcome.isRefused
          ? ScanSound(sound).refused()
          : ScanSound(sound).accepted();
    }
    if (!outcome.isRefused) {
      if (source == ScanSource.typed && _search.text.trim() == code) {
        _clearSearch();
      }
    } else {
      _cancelExit();
      HapticFeedback.heavyImpact();
      final canAdd = answer is ScannedUnknown && _access!.canAddProduct;
      // The open camera shows its own refusals; only what the cashier can do about one is added.
      if (canAdd) {
        showTopNotice(
          context,
          message: outcome.message,
          actionLabel: L10n.of(context).scanAddProduct,
          onAction: () => _addNewProduct('', barcode: code),
          duration: const Duration(seconds: 10),
        );
      } else if (!(_cameraRoute?.isCurrent ?? false)) {
        _report(outcome.message);
      }
    }
    unawaited(
      SemanticsService.sendAnnouncement(
        View.of(context),
        outcome.message,
        Directionality.of(context),
      ),
    );
    return outcome;
  }

  Future<ScanOutcome> _landScan(String code, ScanAnswer answer) async {
    final l10n = L10n.of(context);
    switch (answer) {
      case ScannedProduct(:final product, :final unit):
        await _add(product, unit: unit);
        // It is on the cart once its options are picked.
        if (_menuGroupsOf(product.id).isNotEmpty) {
          return ScanOutcome.accepted(product.name);
        }
        final unitName = product.units
            ?.where((u) => u.unitId == unit?.unitId)
            .firstOrNull
            ?.unit
            ?.name;
        return ScanOutcome.accepted(
          unitName == null || unitName.isEmpty
              ? l10n.scanAdded(product.name)
              : l10n.scanAddedUnit(unitName, product.name),
        );
      case ScannedSerial(:final numbers):
        return _landSerial(numbers);
      case ScannedInactive(:final product):
        return ScanOutcome.refused(l10n.scanInactive(product.name));
      case ScannedNotSellable(:final product):
        return ScanOutcome.refused(l10n.scanNotSellable(product.name));
      case ScannedUnknown():
        return ScanOutcome.refused(l10n.scanUnknown(code));
      case ScannedNotOnDevice():
        return ScanOutcome.refused(l10n.scanNotOnDevice(code));
      case ScanFailed(:final error):
        return ScanOutcome.refused(
          failedReadText(error, l10n.scanFailed(code)),
        );
    }
  }

  /// What the cashier asked for while codes were still being looked up: paying or parking the
  /// basket then would leave their items behind, so it waits for the last one.
  ({Future<void> Function() run, Completer<void> done})? _exit;

  /// How many codes [_exit] waits for; 0 when nothing waits.
  final _exitWaiting = ValueNotifier<int>(0);

  /// Runs [action], after the codes still being looked up. A code that is refused or opens a dialog
  /// needs the cashier first, and calls it off.
  Future<void> _leaveCart(Future<void> Function() action) {
    if (_scans.pending == 0) return action();
    _cancelExit();
    final done = Completer<void>();
    _exit = (run: action, done: done);
    _exitWaiting.value = _scans.pending;
    // The cart says it where it is on screen, above its own buttons.
    final cartShows =
        _cart!.lines.isNotEmpty &&
        (context.windowClass != WindowClass.compact ||
            (_cartRoute?.isCurrent ?? false));
    if (!cartShows) _report(L10n.of(context).scanWaiting(_scans.pending));
    return done.future;
  }

  void _cancelExit() {
    final exit = _exit;
    _exit = null;
    _exitWaiting.value = 0;
    exit?.done.complete();
  }

  /// The line of scanned codes grew or shrank.
  void _onScans() {
    final exit = _exit;
    if (exit == null) return;
    if (!_canScan) return _cancelExit();
    _exitWaiting.value = _scans.pending;
    if (_scans.pending > 0) return;
    _exit = null;
    exit.done.complete(exit.run());
  }

  /// Why Pay is closed: codes it waits for, or [_payBlockedReason].
  String? _payClosedReason() {
    final lines = _cart!.lines;
    if (lines.isEmpty) return null;
    final waiting = _exitWaiting.value;
    return waiting > 0
        ? L10n.of(context).scanWaiting(waiting)
        : _payBlockedReason(lines);
  }

  Future<void> _payAll() => _leaveCart(_pay);

  Future<void> _clearCart() => _leaveCart(() async => _cart!.clear());

  Future<void> _openCamera() => showScanCameraSheet(
    context,
    scanner: AppScope.of(context).scanner,
    onScan: (code) => _scans.scan(code, ScanSource.camera),
    onRoute: (route) {
      _cameraRoute = route;
      _onFrontChanged();
    },
  );

  /// Another dialog is about to ask about the item the camera read.
  void _closeCamera() {
    final route = _cameraRoute;
    _cameraRoute = null;
    if (route != null && route.isActive) {
      Navigator.of(context).removeRoute(route);
    }
  }

  /// Rings the product of a scanned serial or production number up with that number.
  Future<ScanOutcome> _landSerial(List<POSSerialNumber> found) async {
    final cart = _cart!;
    final lines = cart.inputLines.toList();
    // The same number on two products: the one already in the cart is the one being sold.
    final hit =
        found
            .where(
              (n) => lines.any(
                (l) => l.product.id == n.productId && !isAddonLine(l),
              ),
            )
            .firstOrNull ??
        found.first;
    var product = _knownProduct(hit.productId);
    final l10n = L10n.of(context);
    if (product == null) {
      try {
        product = await ProductsApi.get(AppScope.of(context).client, (
          id: hit.productId,
        )).timeout(_productReadLimit);
      } on TimeoutException {
        product = null;
      } on Object catch (error) {
        if (!isServerOrNetworkFailure(error)) rethrow;
      }
    }
    if (product == null || !mounted) {
      return ScanOutcome.refused(l10n.serialScanNoProduct(hit.number));
    }
    final expiry = hit.expiryDate ?? '';
    final serial = CartSerial(
      number: hit.number,
      serialNumberId: hit.serialNumberId,
      expiryDate: expiry.isEmpty ? null : serialDateOnly(expiry),
    );
    // An IMEI inside a bundle on this cart counts as taken too.
    final inBundles = takenSerials(
      serialView(cart.inputLines.where(numberedBundle).toList()),
    );
    final taken = [..._hold!.takenSerials, ...inBundles];
    if (_menuGroupsOf(product.id).isNotEmpty) {
      // A number that rings up one more menu asks for its options too; one for a unit already in
      // the cart only fills that unit in, and a refused one is told below.
      final tried = addSerialToCart(
        cart.inputLines.toList(),
        product,
        serial,
        taken: taken,
      );
      if (tried is AddSerialOk && cartItemCount(tried.lines) > cart.itemCount) {
        unawaited(_pickMenu(product, serial: serial));
        return ScanOutcome.accepted(product.name);
      }
    }
    final result = cart.addSerial(product, serial, taken: taken);
    switch (result) {
      case AddSerialOk():
        HapticFeedback.lightImpact();
        return ScanOutcome.accepted(l10n.scanAdded(product.name));
      case AddSerialFailed(:final code, :final number, :final where):
        return ScanOutcome.refused(switch (code) {
          SerialErrorCode.duplicate =>
            where == SerialHeldWhere.held
                ? l10n.serialDuplicateHeld(number)
                : l10n.serialDuplicateCart(number),
          SerialErrorCode.countExceeds => l10n.serialCountExceeds(number),
          _ => l10n.serialNotAvailable(number),
        });
    }
  }

  /// A product the till already read (a line, the catalogue on screen), so a scanned number rings
  /// its product up without a request, and offline at all.
  Product? _knownProduct(String productId) =>
      _cart!.inputLines
          .where((l) => l.product.id == productId && !isAddonLine(l))
          .firstOrNull
          ?.product ??
      sellableRows(_catalog!.sellable)
          .followedBy(_productsHere)
          .where((p) => p.id == productId)
          .firstOrNull;

  /// The search field's Enter: rings up an exact code, and otherwise leaves the grid to show what
  /// matches. A miss is silent, because it as often means the cashier pressed Enter out of habit
  /// while typing a partial name.
  Future<void> _submitSearch(String text) async {
    final code = text.trim();
    if (code.isEmpty || code == _typedCode) return;
    if (_barcodeDigits.hasMatch(code)) {
      // Nobody types that much of a name in digits: treated as a scan, a miss included.
      _clearSearch();
      await _scans.scan(code, ScanSource.scanner);
      return;
    }
    _typedCode = code;
    await _scans.scan(code, ScanSource.typed);
    if (_typedCode == code) _typedCode = '';
  }

  /// A short fact about something that just happened: a scan was refused, a lookup failed.
  ///
  /// At the top of the screen (`showTopNotice`), not the bottom: the bottom is where Pay is.
  void _report(String message) {
    if (!mounted) return;
    showTopNotice(context, message: message);
  }

  /// When the copy on screen was read, on the device's clock: the time alone on the day it was
  /// read, the day as well after that.
  String _savedAtText(DateTime savedAt) {
    final at = savedAt.toLocal();
    final today = _deviceNow();
    final locale = Localizations.localeOf(context).languageCode == 'id'
        ? 'id_ID'
        : 'en_US';
    final time = DateFormat.Hm(locale).format(at);
    final sameDay =
        at.year == today.year && at.month == today.month && at.day == today.day;
    return sameDay ? time : '${DateFormat.MMMd(locale).format(at)}, $time';
  }

  @override
  Widget build(BuildContext context) {
    final cart = _cart!;
    final catalog = _catalog!;
    final detail = _detail!;
    final l10n = L10n.of(context);
    final services = AppScope.of(context);
    final session = services.session.current;

    final access = _access!;
    final wide = context.windowClass != WindowClass.compact;
    final bookings = services.bookingInbox;
    final hasCamera = services.scanner.isAvailable;
    // Icons alone: beside the search on a wide screen, at the end of the category strip on a narrow
    // one, where the visits and the held baskets already leave the search little room.
    Widget viewSwitch() => _ViewModeSwitch(
      viewMode: services.productView.value,
      onPick: services.productView.select,
    );
    Widget bookingButton() => _BookingButton(
      waiting: bookings.waitingCount,
      onPressed: _openBookings,
    );
    final catalogPane = ListenableBuilder(
      listenable: Listenable.merge([access, services.productView, bookings]),
      builder: (context, _) => CatalogPane(
        catalog: catalog,
        onPick: _add,
        onCreateProduct: access.canAddProduct ? _addNewProduct : null,
        serverBase: session?.baseUrl,
        pricing: cart.gridPricing,
        viewMode: services.productView.value,
        stripAction: wide
            ? null
            : Row(
                mainAxisSize: MainAxisSize.min,
                spacing: 8,
                children: [if (bookings.enabled) bookingButton(), viewSwitch()],
              ),
      ),
    );
    final body = wide
        ? Row(
            children: [
              Expanded(child: catalogPane),
              _CartColumn(
                width: context.windowClass == WindowClass.wide ? 440 : 380,
                child: ListenableBuilder(
                  // The numbers, the gate and "Ubah pilihan" follow the cart and the syncs.
                  listenable: Listenable.merge([
                    cart,
                    _serialSync,
                    _menuSync,
                    _exitWaiting,
                  ]),
                  builder: (context, _) => CartPane(
                    cart: cart,
                    detail: detail,
                    permissions: PromotionPermissions.live(access),
                    onPay: _payAll,
                    onHold: () => _leaveCart(_holdBasket),
                    onSplit: () => _leaveCart(_split),
                    onMove: () => _leaveCart(_moveLines),
                    onClear: _clearCart,
                    onPrintBill: _printBill,
                    units: _units,
                    serial: _serialSupport,
                    menuOptions: _menuOptions,
                    salesOn: _salesFeature?.isOn,
                    salesPicker: _salesPicker,
                    visits: _visits,
                    payBlockedReason: _payClosedReason(),
                  ),
                ),
              ),
            ],
          )
        : Column(
            children: [
              Expanded(child: catalogPane),
              _SummaryBar(
                cart: cart,
                detail: detail,
                access: access,
                onPay: _payAll,
                onHold: () => _leaveCart(_holdBasket),
                onSplit: () => _leaveCart(_split),
                onMove: () => _leaveCart(_moveLines),
                onClear: _clearCart,
                onPrintBill: _printBill,
                onRoute: (route) {
                  _cartRoute = route;
                  _onFrontChanged();
                },
                syncChanges: Listenable.merge([
                  _serialSync,
                  _menuSync,
                  _exitWaiting,
                ]),
                units: _units,
                serial: () => _serialSupport,
                menuOptions: () => _menuOptions,
                salesOn: _salesFeature?.isOn,
                salesPicker: _salesPicker,
                visits: _visits,
                payBlockedReason: _payClosedReason,
              ),
            ],
          );

    return Scaffold(
      body: SafeArea(
        child: Column(
          children: [
            // The queue's own counts, not the store: they are what `QueueSync` already keeps up
            // to date, and re-reading the store here would be a second, disagreeing source of
            // the same number (`plan/offline-queue/README.md` §7).
            ListenableBuilder(
              listenable: Listenable.merge([
                services.queueSync,
                catalog,
                services.shiftKeptAt,
              ]),
              builder: (context, _) {
                final pending = services.queueSync.pendingCount;
                final failed = services.queueSync.failedCount;
                final total = pending + failed;
                final copiedAt = catalog.copySavedAt;
                final shiftKeptAt = services.shiftKeptAt.value;
                return StatusStrip(
                  items: [
                    // The cashier's name used to lead the strip. Removed on the owner's decision
                    // (2026-12-14): it was there on every sale, so the strip took a whole row
                    // above the search field. The name and photo are in the Menu.
                    //
                    // The gate let the cashier in on the shift kept on the tablet, for want of
                    // a connection: the drawer may have been closed elsewhere since, and the
                    // cashier should know they sell on the tablet's word until it reconnects.
                    if (shiftKeptAt != null)
                      (
                        label: l10n.tillStatusOfflineShift(
                          _savedAtText(shiftKeptAt),
                        ),
                        onTap: null,
                      ),
                    // The server could not be reached and the catalogue on screen is the copy
                    // kept on the tablet: from when, so a price or a stock is read for what it
                    // is.
                    if (copiedAt != null)
                      (
                        label: l10n.tillStatusCopy(_savedAtText(copiedAt)),
                        onTap: null,
                      ),
                    // The shift number used to sit here. Removed on the owner's decision
                    // (2026-09-20): it changes every shift, it is a variable rather than a fact
                    // about this session, and it sat directly above the search field the cashier
                    // reads and types into all day. The shift is still named where it is the
                    // subject — the Menu, and the shift gate's own panels.
                    //
                    // Present only while there is something to say (`plan/ui/README.md` R3): the
                    // strip is capped at four items, and a device with nothing queued must not
                    // spend one of them on zero.
                    if (total > 0)
                      (
                        label: failed > 0
                            ? l10n.tillStatusQueueFailed(total)
                            : l10n.tillStatusQueue(total),
                        onTap: () => Navigator.of(context).push(
                          MaterialPageRoute<void>(
                            builder: (_) => const PendingSalesScreen(),
                          ),
                        ),
                      ),
                  ],
                );
              },
            ),
            Padding(
              padding: const EdgeInsets.all(12),
              child: Row(
                children: [
                  Expanded(
                    child: TextField(
                      controller: _search,
                      textInputAction: TextInputAction.done,
                      decoration: InputDecoration(
                        hintText: l10n.tillSearchHint,
                        prefixIcon: const Icon(Icons.search),
                        // Inside the field on a narrow screen, where every button beside it
                        // takes room from what is typed.
                        suffixIcon: hasCamera && !wide
                            ? IconButton(
                                key: const Key('scan-camera-button'),
                                tooltip: l10n.scanCamera,
                                onPressed: _openCamera,
                                icon: const Icon(Icons.qr_code_scanner),
                              )
                            : null,
                      ),
                      onChanged: _onSearchChanged,
                      onSubmitted: _submitSearch,
                    ),
                  ),
                  if (hasCamera && wide)
                    Padding(
                      padding: const EdgeInsets.only(left: 8),
                      child: _HeaderButton(
                        key: const Key('scan-camera-button'),
                        label: l10n.scanCamera,
                        icon: Icons.qr_code_scanner,
                        iconOnly: true,
                        onPressed: _openCamera,
                      ),
                    ),
                  if (wide)
                    ListenableBuilder(
                      listenable: Listenable.merge([
                        services.productView,
                        bookings,
                      ]),
                      builder: (context, _) => Padding(
                        padding: const EdgeInsets.only(left: 8),
                        child: Row(
                          mainAxisSize: MainAxisSize.min,
                          spacing: 8,
                          children: [
                            viewSwitch(),
                            if (bookings.enabled) bookingButton(),
                          ],
                        ),
                      ),
                    ),
                  ListenableBuilder(
                    listenable: access,
                    builder: (context, _) => access.canAddProduct
                        ? Padding(
                            padding: const EdgeInsets.only(left: 8),
                            child: _HeaderButton(
                              key: const Key('quick-product-button'),
                              label: l10n.quickProductButton,
                              icon: Icons.add_box_outlined,
                              iconOnly: !wide,
                              onPressed: () => _addNewProduct(_search.text),
                            ),
                          )
                        : const SizedBox.shrink(),
                  ),
                  ListenableBuilder(
                    listenable: _visits!,
                    builder: (context, _) {
                      final visits = _visits!;
                      if (!visits.isOn) return const SizedBox.shrink();
                      final count = visits.unpaidCount;
                      return Padding(
                        padding: const EdgeInsets.only(left: 8),
                        child: _HeaderButton(
                          key: const Key('visits-button'),
                          label: count == 0
                              ? l10n.visit
                              : l10n.visitCount(count),
                          icon: Icons.event_available_outlined,
                          iconOnly: !wide,
                          badge: count == 0 ? null : '$count',
                          onPressed: () => _leaveCart(
                            () => chooseVisit(
                              this.context,
                              visits: visits,
                              detail: _detail!,
                              salesOn: _salesFeature?.isOn.value ?? false,
                              // The cart that names the visit is behind the bar here.
                              namesVisit: !wide,
                            ),
                          ),
                        ),
                      );
                    },
                  ),
                  const SizedBox(width: 8),
                  ListenableBuilder(
                    listenable: _hold!,
                    builder: (context, _) => _HeaderButton(
                      key: const Key('held-button'),
                      label: _hold!.count == 0
                          ? l10n.tillHeld
                          : l10n.tillHeldCount(_hold!.count),
                      icon: Icons.pause_circle_outline,
                      iconOnly: !wide,
                      badge: _hold!.count == 0 ? null : '${_hold!.count}',
                      onPressed: () => _leaveCart(_openHeld),
                    ),
                  ),
                ],
              ),
            ),
            Expanded(child: body),
          ],
        ),
      ),
    );
  }
}

/// A button in the row beside the search field.
///
/// On a narrow screen only its icon: the row has no room for the search and two labels, and the
/// search is what the cashier types into all day. The label stays as the tooltip and the
/// screen-reader name, and the button keeps the full touch target.
class _HeaderButton extends StatelessWidget {
  const _HeaderButton({
    super.key,
    required this.label,
    required this.icon,
    required this.iconOnly,
    required this.onPressed,
    this.badge,
  });

  final String label;
  final IconData icon;
  final bool iconOnly;
  final VoidCallback onPressed;

  /// A count drawn on the icon when only the icon is shown, so a narrow screen still says how
  /// many baskets are waiting.
  final String? badge;

  @override
  Widget build(BuildContext context) {
    if (!iconOnly) {
      return SizedBox(
        height: PnTouch.min,
        child: OutlinedButton.icon(
          onPressed: onPressed,
          icon: Icon(icon),
          label: Text(label),
        ),
      );
    }
    final shown = badge;
    return Tooltip(
      message: label,
      child: Semantics(
        button: true,
        label: label,
        excludeSemantics: true,
        child: SizedBox.square(
          dimension: PnTouch.min,
          child: OutlinedButton(
            onPressed: onPressed,
            style: OutlinedButton.styleFrom(
              padding: EdgeInsets.zero,
              minimumSize: const Size.square(PnTouch.min),
            ),
            child: shown == null
                ? Icon(icon)
                : Badge(label: Text(shown), child: Icon(icon)),
          ),
        ),
      ),
    );
  }
}

/// The way into the online bookings, with how many wait for an answer.
class _BookingButton extends StatelessWidget {
  const _BookingButton({required this.waiting, required this.onPressed});

  final int waiting;
  final VoidCallback onPressed;

  @override
  Widget build(BuildContext context) {
    final l10n = L10n.of(context);
    return _HeaderButton(
      key: const Key('booking-button'),
      label: waiting == 0
          ? l10n.bookingButton
          : l10n.bookingButtonCount(waiting),
      icon: Icons.edit_calendar_outlined,
      iconOnly: true,
      badge: waiting == 0 ? null : '$waiting',
      onPressed: onPressed,
    );
  }
}

/// How the catalogue is drawn, as one button: it shows, and names, the drawing it switches to.
class _ViewModeSwitch extends StatelessWidget {
  const _ViewModeSwitch({required this.viewMode, required this.onPick});

  final ProductViewMode viewMode;
  final ValueChanged<ProductViewMode> onPick;

  @override
  Widget build(BuildContext context) {
    final l10n = L10n.of(context);
    return switch (viewMode) {
      ProductViewMode.grid => _HeaderButton(
        key: const Key('product-view-list'),
        icon: Icons.view_list_outlined,
        label: l10n.tillProductViewList,
        iconOnly: true,
        onPressed: () => onPick(ProductViewMode.list),
      ),
      ProductViewMode.list => _HeaderButton(
        key: const Key('product-view-grid'),
        icon: Icons.view_module_outlined,
        label: l10n.tillProductViewGrid,
        iconOnly: true,
        onPressed: () => onPick(ProductViewMode.grid),
      ),
    };
  }
}

class _CartColumn extends StatelessWidget {
  const _CartColumn({required this.width, required this.child});

  final double width;
  final Widget child;

  @override
  Widget build(BuildContext context) => SizedBox(
    width: width,
    child: DecoratedBox(
      decoration: BoxDecoration(
        color: context.pn.surface,
        border: Border(left: BorderSide(color: context.pn.border)),
      ),
      child: child,
    ),
  );
}

/// The cart on a narrow screen: what it holds and what it comes to, always in view, opening the
/// whole cart on a tap. A fixed height, not a share of the screen.
///
/// [onPay] is here as well as in the cart pane, because on this layout the cart is behind a
/// sheet: a cashier in portrait would otherwise have to open the sheet to reach the one action
/// the screen exists for. It is hidden while the basket is empty, like the one in the pane.
class _SummaryBar extends StatelessWidget {
  const _SummaryBar({
    required this.cart,
    required this.detail,
    required this.onPay,
    required this.onHold,
    required this.onSplit,
    required this.onMove,
    required this.onClear,
    required this.onPrintBill,
    required this.access,
    required this.syncChanges,
    required this.units,
    required this.onRoute,
    required this.serial,
    required this.menuOptions,
    required this.payBlockedReason,
    this.salesOn,
    this.salesPicker,
    this.visits,
  });

  /// The syncs the sheet follows while it is open: the rows of numbers and the Pay gate the serial
  /// one, "Ubah pilihan" the add-on one.
  final Listenable syncChanges;

  final CartUnitOptions units;

  /// Told which route the sheet is: the till goes on scanning under it.
  final ValueChanged<ModalRoute<Object?>> onRoute;

  /// Read live inside the sheet, like [access]: the add-on and the gate change while it is open.
  final CartSerialSupport? Function() serial;
  final CartMenuOptions? Function() menuOptions;
  final String? Function() payBlockedReason;

  /// The sales commission add-on and its picker, for the cart sheet this bar opens.
  final ValueListenable<bool>? salesOn;
  final SalesPickerController? salesPicker;
  final ActivityItemsController? visits;

  final CartController cart;
  final TransactionDetailController detail;
  final Future<void> Function() onPrintBill;

  /// Read live inside the sheet: permissions that arrive while it is open reach its lines at
  /// once, not at the next opening.
  final QuickCreateAccess access;
  final VoidCallback onPay;
  final Future<void> Function() onHold;
  final Future<void> Function() onSplit;
  final Future<void> Function() onMove;
  final VoidCallback onClear;

  @override
  Widget build(BuildContext context) {
    final l10n = L10n.of(context);
    final theme = Theme.of(context).textTheme;
    final pn = context.pn;

    return ListenableBuilder(
      listenable: Listenable.merge([cart, detail]),
      builder: (context, _) => Material(
        color: pn.surface,
        shape: Border(top: BorderSide(color: pn.border)),
        child: InkWell(
          onTap: () => showPosSheet<void>(
            context,
            heightFactor: 0.85,
            builder: (_) => ScanThrough(
              onRoute: onRoute,
              child: ListenableBuilder(
                listenable: Listenable.merge([cart, syncChanges]),
                builder: (sheetContext, _) => CartPane(
                  cart: cart,
                  detail: detail,
                  permissions: PromotionPermissions.live(access),
                  onPay: onPay,
                  onSplit: onSplit,
                  onClear: onClear,
                  onPrintBill: onPrintBill,
                  units: units,
                  serial: serial(),
                  menuOptions: menuOptions(),
                  salesOn: salesOn,
                  salesPicker: salesPicker,
                  visits: visits,
                  payBlockedReason: payBlockedReason(),
                  onMove: () async {
                    await onMove();
                    // Everything moved: the cart is empty, and the sheet has nothing left to show.
                    if (sheetContext.mounted && cart.lines.isEmpty) {
                      Navigator.of(sheetContext).pop();
                    }
                  },
                  onHold: () async {
                    await onHold();
                    // Parked: the cart is empty, and the sheet has nothing left to show.
                    if (sheetContext.mounted && cart.lines.isEmpty) {
                      Navigator.of(sheetContext).pop();
                    }
                  },
                ),
              ),
            ),
          ),
          child: ConstrainedBox(
            // A floor, not a fixed height. It was `SizedBox(height: PnTouch.primary)`, which
            // held while the bar carried two lines of text; the Pay button makes three things
            // to fit, and at 360 dp with 1.3x text a fixed 56 dp overflowed by 50 (measured by
            // the layout test). The bar grows instead, because a control that does not fit is
            // worse than a bar that is taller than the minimum tap target.
            constraints: const BoxConstraints(minHeight: PnTouch.primary),
            child: Padding(
              padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 4),
              child: Row(
                children: [
                  // Two lines, so the total is never the thing that gives way: at 360 dp and a
                  // large text size a single line would not hold the count, the total and the
                  // label together, and a total that is cut off is a wrong number.
                  Expanded(
                    child: Column(
                      mainAxisAlignment: MainAxisAlignment.center,
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        ItemCountWithChannel(
                          count: itemCountText(l10n, cart.itemCount),
                          style: theme.bodySmall,
                          channelName: cart.salesChannelName,
                          markKey: const Key('summary-sales-channel'),
                          gap: 6,
                        ),
                        FittedBox(
                          fit: BoxFit.scaleDown,
                          alignment: Alignment.centerLeft,
                          child: Text(
                            // What Pay will ask for: after promotions and the bill discount.
                            formatCurrency(cart.payable),
                            maxLines: 1,
                            style: theme.titleMedium,
                          ),
                        ),
                      ],
                    ),
                  ),
                  const SizedBox(width: 12),
                  // The cart stays reachable while the bar also carries Pay. Replacing the
                  // label with the button would have made the sheet unreachable from here,
                  // and the sheet is where a line is corrected.
                  Text(l10n.tillCartTitle, style: theme.labelLarge),
                  if (cart.lines.isNotEmpty) ...[
                    const SizedBox(width: 12),
                    SizedBox(
                      height: PnTouch.primary - 8,
                      child: FilledButton(
                        key: const Key('pay'),
                        onPressed: onPay,
                        child: Text(l10n.posPay),
                      ),
                    ),
                  ],
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }
}
