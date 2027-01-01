/*
 * Copyright (c) Portalnesia - All Rights Reserved
 * Unauthorized copying of this file, via any medium is strictly prohibited
 * Proprietary and confidential
 * Written by Putu Aditya <aditya@portalnesia.com>
 */

import 'dart:async';

import 'package:flutter/material.dart';
import 'package:pn_pos/src/datetime.dart';
import 'package:pn_pos/src/format.dart';
import 'package:pn_pos/src/pos_hold_store.dart';
import 'package:pn_pos/src/pos_payment_method_cache.dart';
import 'package:pn_pos/src/pos_pending_sale_store.dart';
import 'package:pn_pos/src/pos_pricing_cache.dart';
import 'package:pn_pos/src/pos_serial_cache_store.dart';
import 'package:pn_pos/src/pos_serial_warning_store.dart';
import 'package:pn_pos/src/pos_till_cache.dart';
import 'package:pn_types/src/api/client.dart';
import 'package:pn_types/src/api/endpoints/master.dart';
import 'package:pn_types/src/api/environment.dart';
import 'package:pn_types/src/native/analytics_port.dart';
import 'package:pn_types/src/native/app_info_port.dart';
import 'package:pn_types/src/native/device_info_port.dart';
import 'package:pn_types/src/native/link_port.dart';
import 'package:pn_types/src/native/opener_port.dart';
import 'package:pn_types/src/native/print_queue_port.dart';
import 'package:pn_types/src/native/printer_port.dart';
import 'package:pn_types/src/native/public_http_port.dart';
import 'package:pn_types/src/native/push_messaging_port.dart';
import 'package:pn_types/src/native/realtime_socket_port.dart';
import 'package:pn_types/src/native/store_port.dart';
import 'package:pn_types/src/pos_shift.dart';
import 'package:pn_types/src/session.dart';
import 'package:pos/booking/booking_chime.dart';
import 'package:pos/booking/booking_inbox_controller.dart';
import 'package:pos/device/device_reset.dart';
import 'package:pos/http/pos_transport.dart';
import 'package:pos/login/login_controller.dart';
import 'package:pos/login/native_login.dart';
import 'package:pos/native/catalog/catalog_store.dart';
import 'package:pos/native/menu_options/menu_options_cache.dart';
import 'package:pos/notifications/push_lifecycle_controller.dart';
import 'package:pos/native/scanner/scanner_port.dart';
import 'package:pos/native/sound/sound_port.dart';
import 'package:pos/pairing/pairing.dart';
import 'package:pos/queue/queue_sync.dart';
import 'package:pos/preferences/app_preferences.dart';
import 'package:pos/preferences/enum_preference.dart';
import 'package:pos/printer/receipt_layouts.dart';
import 'package:pos/printer/receipt_logo.dart';
import 'package:pos/realtime/realtime_feed.dart';
import 'package:pos/session/profile.dart';
import 'package:pos/session/session_holder.dart';
import 'package:pos/till/cart_parking.dart';
import 'package:pos/till/tender_methods.dart';
import 'package:pos/till/till_refresh.dart';

/// What the app is made of once it is up: the pieces this layer wires together.
///
/// A [ChangeNotifier] so the UI can rebuild when the session or the endpoint pick changes: the
/// session is written from places that do not own the widget tree (pairing saves it from its
/// screen), and `SessionHolder` is read synchronously by the transport, so it cannot be a
/// widget's state itself.
class AppServices extends ChangeNotifier {
  AppServices({
    required this.session,
    required this.client,
    required this.loginDeps,
    required this.deviceInfo,
    required this.appInfo,
    required this.printer,
    required this.printQueue,
    required this.scanner,
    required this.holdStore,
    required PendingSaleStore Function(String companyId) pendingSaleStore,
    required this.analytics,
    required this.language,
    required this.theme,
    required this.productView,
    LinkPort? link,
    PushMessagingPort? pushMessaging,
    this.pricingCacheStore,
    this.paymentMethodCacheStore,
    this.serialCacheStore,
    this.serialWarningStore,
    this.tillCacheStore,
    this.menuOptionsCacheStore,
    this.catalogStore,
    RealtimeSocketPort? realtimeSocket,
    this.sound,
    BookingChimeSettings? chimeSettings,
  }) : pendingSaleStore = pendingSaleStore(session.current?.companyId ?? '') {
    pushController = pushMessaging == null
        ? null
        : PushLifecycleController(
            client: client,
            messaging: pushMessaging,
            session: session,
            store: loginDeps.store,
            deviceInfo: deviceInfo,
            locale: () => language.value.name,
            onBookingPush: _readBookings,
          );
    final sound = this.sound;
    bookingChime = sound == null || chimeSettings == null
        ? null
        : BookingChime(
            inbox: bookingInbox,
            sound: sound,
            settings: chimeSettings,
            companyId: () => session.current?.companyId ?? '',
          );
    _realtime = realtimeSocket == null
        ? null
        : RealtimeFeed(
            client: client,
            session: session,
            socket: realtimeSocket,
            onBookingsChanged: _readBookings,
            onVisitsChanged: () => visitsChanged.value++,
          );
    queueSync = QueueSync(
      client: client,
      queue: this.pendingSaleStore,
      session: session,
      analytics: analytics,
      serialWarnings: serialWarningStore,
    );
    _lastAnalyticsSession = session.current;
    _setAccountMode(session.current?.branding?.accountMode, force: true);
    _unsubscribe = session.subscribe((next) {
      final previous = _lastAnalyticsSession;
      _lastAnalyticsSession = next;
      final signedOut =
          previous?.sessionToken.isNotEmpty == true &&
          next?.sessionToken.isEmpty == true;
      if (signedOut) _analyticsSignedOut = true;
      if (next == null || next.sessionToken.isNotEmpty) {
        _analyticsSignedOut = false;
      }
      // Nobody is signed in, so there is no shift at the till to show a detail of or to remind
      // anyone of. Cleared here, as the session changes, and not by the shift gate as it is torn
      // down: the screens that stay mounted listen to these, and a write during the tear-down
      // marks them dirty while the tree is locked.
      if (next == null || next.sessionToken.isEmpty) {
        activeShift.value = null;
        shiftLeaveReminder.value = null;
        shiftKeptAt.value = null;
        bookingInbox.clear();
      }
      _setAccountMode(
        next == null || _analyticsSignedOut ? null : next.branding?.accountMode,
      );
      notifyListeners();
      // The login poll is served without `RequireAuth`, so the profile it hands over is an id with
      // nothing else (`GetProfile`, `&model.User{ID: userID}`). A login that brought only that is
      // completed from `/api/auth/me` straight away; one that brought a name or an email is not
      // asked again.
      final signedIn =
          previous?.sessionToken.isNotEmpty != true &&
          next != null &&
          next.sessionToken.isNotEmpty;
      if (signedIn && !_namesSomeone(next.user)) unawaited(refreshProfile());
    });
    // An incoming App Link is the browser's way of saying the login is done: wake the poll now
    // instead of letting it sit out its two-second interval.
    //
    // Injected, like every other port — deliberately NOT read from the `activeLink` global. A
    // global lookup here meant every boot on Windows (including every `flutter test`) constructed
    // the real plugin, which opens a platform channel that needs a Flutter binding and fails
    // asynchronously from inside the plugin's own `onListen`. Nothing a `try` here could catch,
    // and not something a login should ever depend on. `main.dart` is the one place the real
    // ports meet the app, so the app passes it and a test passes nothing.
    //
    // A `null` link means "this platform has no link listener", not "the listener is idle":
    // Android passes none because the lifecycle observer already covers the wake-up
    // (`native/link/active.dart`, `link_port.dart`).
    //
    // The poll is the real path and the link only speeds it up, so a listener that fails is
    // swallowed rather than taken as a login failure.
    _linkSubscription = link?.links.listen(
      (_) => login.pollNow(),
      onError: (_) {},
    );
  }

  late final StreamSubscription<Uri>? _linkSubscription;

  late final void Function() _unsubscribe;

  PosSession? _lastAnalyticsSession;
  String? _analyticsAccountMode;
  bool _analyticsSignedOut = false;

  void _setAccountMode(String? value, {bool force = false}) {
    if (value != null && value.isEmpty) value = null;
    if (!force && value == _analyticsAccountMode) return;
    _analyticsAccountMode = value;
    unawaited(analytics.setUserProperty('account_mode', value));
  }

  final SessionHolder session;

  /// The platform's identifier for this installation. Read at pairing to build the device
  /// fingerprint, so a reinstall does not register a second tablet.
  final DeviceInfoPort deviceInfo;

  /// Which build this is: the Menu shows it.
  final AppInfoPort appInfo;

  /// The thermal printer: paired from the Menu, written to by the reports.
  final PrinterPort printer;

  /// The installed Windows print queue used for ordinary-driver PDF output.
  final PrintQueuePort printQueue;

  /// The camera that reads the pairing QR.
  final ScannerPort scanner;

  /// Where baskets the cashier parked are kept (`.claude/rules/project.md` §5: SQLite, not
  /// something the system can clear).
  final HoldOrderStore holdStore;

  /// Where sales that have not reached the server are kept.
  ///
  /// The **same** contract reason as [holdStore] and a stronger one: the money has already been
  /// taken, so this may not be something the system can clear (`project.md` §5, `security.md`
  /// §5). Bound to the tenant, which is why it is built from the session and not a global — and
  /// built **once**, because a device that pairs after boot gets a whole new [AppServices]
  /// rather than a new store under this one (`pos_app.dart` `_rebind`).
  final PendingSaleStore pendingSaleStore;

  /// Where the synced promotions and price adjustments are kept for offline pricing
  /// (`plan/promo-diskon`). Null: the till does not sync them at all and prices from the
  /// product, which is what a test that boots the app without one wants, since a sync would
  /// take answers its fake transport queued for other requests.
  final PricingCacheStore? pricingCacheStore;

  /// Where the till's last loaded payment methods are kept for offline use. Null: the till asks
  /// for no list and offers the five methods the server has always accepted, which is what a
  /// test that boots the app without one wants, for the reason given at [pricingCacheStore].
  final PaymentMethodCacheStore? paymentMethodCacheStore;

  /// The company's payment methods for the till. Loaded when the till opens ([TenderMethods]);
  /// built once, like [pendingSaleStore], because the company is fixed for this object's life.
  late final tenderMethods = TenderMethods(
    store: paymentMethodCacheStore,
    companyId: session.current?.companyId ?? '',
    fetch: () =>
        MasterApi.paymentMethodsList(client, query: tillPaymentMethodsQuery),
  );

  /// Where the numbers on hand are kept for checking a number offline (`plan/nomor-seri`). Null:
  /// the till does not sync them and sells without numbers, which is what a test that boots the
  /// app without one wants.
  final SerialCacheStore? serialCacheStore;

  /// Where the numbers the server dropped from queued sales are kept until the cashier has seen
  /// them. Null: they are not kept.
  final SerialWarningStore? serialWarningStore;

  /// Where the copy of the till's first screen is kept, so a till that cannot reach the server
  /// still shows the shop. Null: the till keeps no copy, which is what a test that boots the app
  /// without one wants.
  final TillCacheStore? tillCacheStore;

  /// Where the add-on groups of the menus are kept for selling offline
  /// (`plan/addon-varian-menu`). Null: the till does not sync them and rings every menu up with
  /// one tap, which is what a test that boots the app without one wants.
  final MenuOptionsCacheStore? menuOptionsCacheStore;

  /// Where every product the company sells is kept for scanning and searching offline. Null: the
  /// till does not read the whole catalogue, which is what a test that boots the app without one
  /// wants.
  final CatalogStore? catalogStore;

  /// What the till plays. Null: a scan makes no sound, and new bookings ring nothing.
  final SoundPort? sound;

  /// The company's receipt logo for every POS ticket, kept in [tillCacheStore] for the paired
  /// company and outlet. Read when the till opens or refreshes and when the paper width changes;
  /// a print only reads the kept copy.
  late final receiptLogo = ReceiptLogoKeeper(
    client: client,
    cache: tillCacheStore,
    place: _receiptPlace,
    store: store,
    now: loginDeps.now,
  );

  /// What the company adds to and hides on its receipts, from the settings the till read last.
  late final receiptLayouts = ReceiptLayoutKeeper(
    client: client,
    cache: tillCacheStore,
    place: _receiptPlace,
    store: store,
    now: loginDeps.now,
  );

  ReceiptLogoPlace? _receiptPlace() {
    final current = session.current;
    if (current == null || current.companyId.isEmpty) return null;
    return (companyId: current.companyId, outletId: current.outletId);
  }

  /// When the till's data is read again: the refresh button, and the return to the front
  /// ([onForeground]). The till screen attaches the work while it is open.
  late final tillRefresh = TillRefresh(now: loginDeps.now);

  /// Drains [pendingSaleStore] in the background (`plan/offline-queue/README.md` §5.2, step Q6).
  late final QueueSync queueSync;

  /// Where product-usage events go (`plan/firebase/README.md`).
  final AnalyticsPort analytics;

  /// Optional FCM lifecycle for platforms that provide push messaging.
  late final PushLifecycleController? pushController;

  /// The online bookings of the outlet's branch, for the till's panel. Empty until something reads
  /// it: the realtime socket ([startRealtime]) or a push.
  late final bookingInbox = BookingInboxController(
    api: client,
    outletId: () {
      final current = session.current;
      final signedIn = current != null && current.sessionToken.isNotEmpty;
      return signedIn ? current.outletId : '';
    },
  );

  /// Rings once for each group of new bookings in [bookingInbox]. Null: the app has no sound to
  /// play them with, which is what a test that boots it without one wants.
  late final BookingChime? bookingChime;

  /// Counts the times the outlet's visits may have changed on the server. The till's visit count
  /// reads again when it moves.
  final visitsChanged = ValueNotifier<int>(0);

  /// The server's own word that something changed. Null: nobody says so, and the till reads only
  /// when it refreshes, which is what a test that boots the app without a socket wants.
  late final RealtimeFeed? _realtime;

  void _readBookings() => unawaited(bookingInbox.refresh());

  /// Every call to the tenant's API goes through this: the host and the bearer come from
  /// [session] on each request (`PosTransport`), never from the caller.
  final ApiClient client;

  /// What `loginNative` and `refreshSession` take. Its store, HTTP and session are the ones
  /// pairing uses too, so a device paired here is logged in against the same storage.
  final LoginDeps loginDeps;

  /// The tablet's local store: the session, and which printer is paired.
  StorePort get store => loginDeps.store;

  /// The login the sign-in screen drives, and the app's way of telling it it is back.
  ///
  /// Here rather than in the screen because the boot resumes a login by itself, and the app's
  /// return to the foreground happens above any screen (`plan/ui/findings.md` F29).
  late final login = LoginController(() => loginDeps, analytics: analytics);

  /// Counts the shifts closed from inside the app. The shift gate reads the shift again when it
  /// moves: the drawer it let the cashier into no longer exists, and the till it is showing is
  /// selling into it.
  ///
  /// Not a stream of shifts: the gate re-reads the server rather than trusting a payload, so all it
  /// needs to be told is that something changed.
  final shiftClosed = ValueNotifier<int>(0);

  /// The drawer open at the till, as the shift gate last read it — null before it has read
  /// anything, and when no shift is open. The gate keeps this current; the shell above it reads
  /// it to decide whether the shift detail action has anything to show.
  final activeShift = ValueNotifier<POSShift?>(null);

  /// The open shift the cashier at the till should be reminded of before leaving the app, or
  /// null when there is nothing to remind (no shift, another cashier's shift, shifts switched off,
  /// or a read that has not answered). The gate keeps this current with `shouldWarnOnLeave`;
  /// the app's exit paths read it.
  final shiftLeaveReminder = ValueNotifier<POSShift?>(null);

  /// When the answer the shift gate stands on was read, while it is the copy kept on the tablet
  /// because the server could not be reached; null while the gate stands on the server's own
  /// answer. The gate keeps this current; the till marks itself offline from it.
  final shiftKeptAt = ValueNotifier<DateTime?>(null);

  /// Counts the times the till reached the server again (a refresh, a promotion sync that got
  /// through). The shift gate reads the shift again when it moves while it stands on the kept
  /// copy: the drawer the till sells into may have been closed somewhere else meanwhile.
  final shiftRecheck = ValueNotifier<int>(0);

  /// Counts the sales the server refused because the shift is gone (`pos_shift_closed`,
  /// `pos_shift_not_yours`). The shift gate reads the shift again when it moves, whatever it
  /// stands on, and sends the cashier to the shift screen once the basket is parked.
  final shiftRejected = ValueNotifier<int>(0);

  /// The till's way of parking its basket when the shift turns out to be gone. The till screen
  /// attaches it while it is open; the shift gate asks.
  final cartParking = CartParking();

  /// The language and theme the cashier picked. The root reads them to build the app, the menu
  /// changes them, and the API client asks in the language on every request.
  final EnumPreference<AppLanguage> language;
  final EnumPreference<ThemeMode> theme;

  /// How the catalogue is drawn at the till: grid or one row per product. Read by the till
  /// screen through [AppScope]; the toggle writes it.
  final EnumPreference<ProductViewMode> productView;

  // Not persisted: a pick before pairing lasts one launch (README §13.2).
  var _endpoint = EndpointEnvironment.staging;

  /// The endpoint environment pairing will use. Meaningful only while [canPickEndpoint]:
  /// after pairing the host is the session's.
  EndpointEnvironment get endpoint => _endpoint;

  /// Whether the pairing screen may offer a choice of endpoint. Read from the session every
  /// time: the moment pairing saves one, the choice is gone.
  bool get canPickEndpoint =>
      canChooseEndpoint(isPaired: session.current != null);

  /// Picks the endpoint environment pairing will talk to. Does nothing when
  /// [canPickEndpoint] is false: once paired the host belongs to the session, and a release
  /// build has only one (`canonicalHost` ignores the choice there too).
  void chooseEndpoint(EndpointEnvironment choice) {
    if (!canPickEndpoint || choice == _endpoint) return;
    _endpoint = choice;
    notifyListeners();
  }

  @override
  void dispose() {
    _realtime?.dispose();
    _unsubscribe();
    _linkSubscription?.cancel();
    login.dispose();
    queueSync.dispose();
    pushController?.dispose();
    bookingChime?.dispose();
    bookingInbox.dispose();
    visitsChanged.dispose();
    shiftClosed.dispose();
    activeShift.dispose();
    shiftLeaveReminder.dispose();
    shiftKeptAt.dispose();
    shiftRecheck.dispose();
    shiftRejected.dispose();
    tenderMethods.dispose();
    tillRefresh.dispose();
    super.dispose();
  }

  PairingDeps get pairingDeps => (
    store: loginDeps.store,
    http: loginDeps.http,
    session: session,
    deviceInfo: deviceInfo,
    appInfo: appInfo,
    canonicalHost: canonicalHost(_endpoint),
  );

  /// What `resetDevice` takes. The same HTTP port and session the rest of the app uses, so the
  /// device token the request needs is the one pairing stored.
  DeviceResetDeps get deviceResetDeps => (
    http: loginDeps.http,
    session: session,
    holdStore: holdStore,
    pendingSaleStore: pendingSaleStore,
    pricingCache: pricingCacheStore,
    paymentMethodCache: paymentMethodCacheStore,
    serialCache: serialCacheStore,
    serialWarnings: serialWarningStore,
    tillCache: tillCacheStore,
    menuOptionsCache: menuOptionsCacheStore,
    catalogStore: catalogStore,
    analytics: analytics,
  );

  /// Renews the session at launch if it is in the last half of its life, or past its end.
  /// Never throws.
  ///
  /// A bearer session is not extended by use: only a refresh does that. A device that was off for
  /// days comes back here, and this is where it renews.
  ///
  /// A session that has ended is tried too, and that is deliberate. The backend keeps an ended
  /// session refreshable for 14 days after its end (`sessionRefreshGracePeriod`), while access
  /// stays strict, so a tablet that sat idle for ten days recovers here without a login. How far
  /// past the end is still refreshable is the server's to say, not this clock's: a wrong clock
  /// here must not decide that a good session is gone. A session with no readable end is left to
  /// the 401 path.
  Future<void> refreshIfExpiring() async {
    final current = session.current;
    if (current == null || current.sessionToken.isEmpty) return;
    if (!endsWithin(current, refreshWithin, loginDeps.now())) return;

    await _refreshSafely(loginDeps);
  }

  /// Reads the signed-in cashier's profile from the server and keeps it in the session when it
  /// changed, so the header and the Menu show the name and photo the account has now. Never
  /// throws.
  ///
  /// Run at every launch, in the background, and after a login that brought only an id. A
  /// profile that could not be read or kept leaves the session as it was: the header falling back
  /// to a letter is what the cashier had before, and nobody asked for this read, so there is
  /// nobody to tell. Nothing about the failure is logged, because the answer is personal data.
  ///
  /// One read at a time: a launch that also collects a login asks once, not twice.
  Future<void> refreshProfile() => _profileRefresh ??= _readProfile()
      .whenComplete(() => _profileRefresh = null);

  Future<void>? _profileRefresh;

  Future<void> _readProfile() async {
    final current = session.current;
    // `updateUser` keeps a profile only for the cashier the session names, so a session that
    // names nobody has nothing to ask for.
    if (current == null ||
        current.sessionToken.isEmpty ||
        current.user == null) {
      return;
    }
    try {
      final user = await fetchProfile(client);
      if (user != null) await session.updateUser(user);
    } on Object {
      // Left as it was: see above. The same contract as the Menu's `loadProfile`.
    }
  }

  /// Whether [user] can say who is signed in: a name or an email, as the Menu's card asks.
  static bool _namesSomeone(SessionUser? user) =>
      trimmedText(user?.name) != null || trimmedText(user?.email) != null;

  /// Picks up a login the app was killed in the middle of, if one was left behind.
  ///
  /// Never throws. Nobody has asked for this — it runs on its own at launch — so a failure has
  /// nobody to be shown to, and the sign-in button is still there. That is the source's
  /// contract (`auth-context.tsx`, `resumePendingLogin().catch`), narrowed to the two failures
  /// this can actually have: anything else is a bug and should stay loud.
  ///
  /// Through [login] rather than straight to `resumePendingLogin`, so a cashier who does not
  /// want to wait out a login they were killed in the middle of can stop it: the screen shows
  /// the same waiting state and the same Batal button.
  Future<void> resumeLogin() => login.resume();

  /// Opens the realtime socket whenever a cashier is signed in, from now on.
  void startRealtime() => _realtime?.start();

  /// The till's refresh button: the bookings are read with everything else, for a till whose socket
  /// cannot connect. Does nothing without a socket, like the rest of the feed.
  void refreshBookings() {
    if (_realtime != null) _readBookings();
  }

  /// The app went behind another one. The socket closes: from here the push notification is what
  /// rings for a booking, and the two must not both do it.
  void onBackground() => _realtime?.pause();

  /// Tells a running login that the app is back in the foreground, so it polls now instead of
  /// waiting out the interval it is in.
  ///
  /// The cashier leaves the app to finish signing in at the browser, so coming back is the
  /// ordinary moment the answer is already waiting, and sitting out two more seconds of interval
  /// is two seconds of spinner over an answer that is already there.
  ///
  /// It is also a moment to try the offline queue (D-Q8): a tablet that spent the afternoon out
  /// of coverage gets its pending sales sent the moment a cashier picks it back up, rather than
  /// waiting out whatever is left of the periodic interval.
  ///
  /// And a moment to read the till's data again, once [TillRefresh.autoAfter] has passed since
  /// the last refresh that read everything: products, promotions and customers changed on the
  /// web reach a till that was left in the background. Not awaited: the till keeps working while
  /// it runs.
  ///
  /// The bookings and the visit count are read every time: they change while the app is behind.
  void onForeground() {
    _realtime?.resume();
    login.pollNow();
    queueSync.sync();
    unawaited(tillRefresh.refreshIfStale());
  }
}

sealed class BootResult {
  const BootResult();
}

class BootReady extends BootResult {
  const BootReady(this.services);

  final AppServices services;
}

class BootFailed extends BootResult {
  const BootFailed(this.cause);

  final StoreException cause;
}

/// Half of the backend's seven-day session (`SessionTTL`). Our own policy, not a backend
/// threshold: a bearer session is renewed only by a refresh, and renewing with half of it left
/// leaves three and a half days for a refresh that fails (no network, the server down) before
/// access ends, and then the 14 days the backend keeps it refreshable. If `SessionTTL` changes,
/// revisit this.
const refreshWithin = Duration(hours: 84);

/// `refreshSession`, made safe to hand to the transport: it says `false` for every way it can
/// fail, including a store that cannot take the new session.
Future<bool> _refreshSafely(LoginDeps deps) async {
  try {
    return await refreshSession(deps);
  } on StoreException {
    // The old session is still what is stored, and the request that asked gets its 401.
    return false;
  }
}

// A poll every two seconds, as in the source (`native-login.ts`). The wait is the backend's
// `expires_in` from the start call; this is only the fallback, matching the backend's 15 minute
// login request lifetime, and what a resume of a killed app uses.
Future<void> _pollEvery2Seconds() => Future.delayed(const Duration(seconds: 2));
const _pollFor = Duration(minutes: 15);

Duration _osOffset() => DateTime.now().timeZoneOffset;

/// Wires the app together and reads the persisted session.
Future<BootResult> bootstrap({
  required StorePort store,
  required PublicHttpPort http,
  required OpenerPort opener,
  required DeviceInfoPort deviceInfo,
  required AppInfoPort appInfo,
  required PrinterPort printer,
  required PrintQueuePort printQueue,
  required ScannerPort scanner,
  required HoldOrderStore holdStore,

  /// Builds the queue for a tenant. A factory, not a store: the store is bound to a company, and
  /// the company is only known once the session has been read (`plan/offline-queue/README.md`
  /// §4.1). `main.dart` passes the SQLite one; a test passes a fake and never touches a disk.
  required PendingSaleStore Function(String companyId) pendingSaleStore,
  required AnalyticsPort analytics,
  required EnumPreference<AppLanguage> language,
  required EnumPreference<ThemeMode> theme,
  required EnumPreference<ProductViewMode> productView,
  LinkPort? link,
  PushMessagingPort? pushMessaging,
  PricingCacheStore? pricingCacheStore,
  PaymentMethodCacheStore? paymentMethodCacheStore,
  SerialCacheStore? serialCacheStore,
  SerialWarningStore? serialWarningStore,
  TillCacheStore? tillCacheStore,
  MenuOptionsCacheStore? menuOptionsCacheStore,
  CatalogStore? catalogStore,
  RealtimeSocketPort? realtimeSocket,
  SoundPort? sound,
  BookingChimeSettings? chimeSettings,
  Future<void> Function() delay = _pollEvery2Seconds,
  Duration pollTimeout = _pollFor,
  DateTime Function() now = DateTime.now,
  Duration Function() deviceOffset = _osOffset,
}) async {
  // The money formatter throws until it has its locale data. Here, before any screen exists, so
  // no screen has to remember to; it is idempotent and needs no I/O.
  initializePosNumberFormat();
  // The date formatters throw until the zone database is loaded, and fall back to UTC until they
  // are told the tablet's zone (`useFixedLocalZone`).
  await initializePosDateTime();
  useFixedLocalZone(deviceOffset());
  final session = SessionHolder(store);
  try {
    await session.hydrate();
  } on StoreException catch (failure) {
    // Not "unpaired" and not wiped: the session may well be there, and only the Keystore
    // cannot open it right now. Clearing storage to recover would unpair a paired device,
    // so recovery is left to the caller — try again, or a decision the owner has not made.
    return BootFailed(failure);
  }
  final loginDeps = (
    store: store,
    http: http,
    opener: opener,
    session: session,
    delay: delay,
    pollTimeout: pollTimeout,
    now: now,
  );
  final transport = PosTransport(
    session: session,
    http: http,
    refresh: () => _refreshSafely(loginDeps),
    refreshWithin: refreshWithin,
    now: now,
  );
  return BootReady(
    AppServices(
      session: session,
      client: ApiClient(
        transport: transport,
        language: () => language.value.name,
      ),
      loginDeps: loginDeps,
      deviceInfo: deviceInfo,
      appInfo: appInfo,
      printer: printer,
      printQueue: printQueue,
      scanner: scanner,
      holdStore: holdStore,
      pendingSaleStore: pendingSaleStore,
      analytics: analytics,
      language: language,
      theme: theme,
      productView: productView,
      link: link,
      pushMessaging: pushMessaging,
      pricingCacheStore: pricingCacheStore,
      paymentMethodCacheStore: paymentMethodCacheStore,
      serialCacheStore: serialCacheStore,
      serialWarningStore: serialWarningStore,
      tillCacheStore: tillCacheStore,
      menuOptionsCacheStore: menuOptionsCacheStore,
      catalogStore: catalogStore,
      realtimeSocket: realtimeSocket,
      sound: sound,
      chimeSettings: chimeSettings,
    ),
  );
}
