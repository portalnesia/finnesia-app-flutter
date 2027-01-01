import 'dart:async';

import 'package:flutter/foundation.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_localizations/flutter_localizations.dart';
import 'package:intl/intl.dart' as intl;

import 'app_localizations_en.dart';
import 'app_localizations_id.dart';

// ignore_for_file: type=lint

/// Callers can lookup localized strings with an instance of L10n
/// returned by `L10n.of(context)`.
///
/// Applications need to include `L10n.delegate()` in their app's
/// `localizationDelegates` list, and the locales they support in the app's
/// `supportedLocales` list. For example:
///
/// ```dart
/// import 'l10n/app_localizations.dart';
///
/// return MaterialApp(
///   localizationsDelegates: L10n.localizationsDelegates,
///   supportedLocales: L10n.supportedLocales,
///   home: MyApplicationHome(),
/// );
/// ```
///
/// ## Update pubspec.yaml
///
/// Please make sure to update your pubspec.yaml to include the following
/// packages:
///
/// ```yaml
/// dependencies:
///   # Internationalization support.
///   flutter_localizations:
///     sdk: flutter
///   intl: any # Use the pinned version from flutter_localizations
///
///   # Rest of dependencies
/// ```
///
/// ## iOS Applications
///
/// iOS applications define key application metadata, including supported
/// locales, in an Info.plist file that is built into the application bundle.
/// To configure the locales supported by your app, you’ll need to edit this
/// file.
///
/// First, open your project’s ios/Runner.xcworkspace Xcode workspace file.
/// Then, in the Project Navigator, open the Info.plist file under the Runner
/// project’s Runner folder.
///
/// Next, select the Information Property List item, select Add Item from the
/// Editor menu, then select Localizations from the pop-up menu.
///
/// Select and expand the newly-created Localizations item then, for each
/// locale your application supports, add a new item and select the locale
/// you wish to add from the pop-up menu in the Value field. This list should
/// be consistent with the languages listed in the L10n.supportedLocales
/// property.
abstract class L10n {
  L10n(String locale)
    : localeName = intl.Intl.canonicalizedLocale(locale.toString());

  final String localeName;

  static L10n of(BuildContext context) {
    return Localizations.of<L10n>(context, L10n)!;
  }

  static const LocalizationsDelegate<L10n> delegate = _L10nDelegate();

  /// A list of this localizations delegate along with the default localizations
  /// delegates.
  ///
  /// Returns a list of localizations delegates containing this delegate along with
  /// GlobalMaterialLocalizations.delegates.
  ///
  /// Additional delegates can be added by appending to this list in
  /// MaterialApp. This list does not have to be used at all if a custom list
  /// of delegates is preferred or required.
  static const List<LocalizationsDelegate<dynamic>> localizationsDelegates =
      <LocalizationsDelegate<dynamic>>[
        delegate,
        ...GlobalMaterialLocalizations.delegates,
      ];

  /// A list of this localizations delegate's supported locales.
  static const List<Locale> supportedLocales = <Locale>[
    Locale('en'),
    Locale('id'),
  ];

  /// No description provided for @appName.
  ///
  /// In id, this message translates to:
  /// **'Finnesia POS'**
  String get appName;

  /// No description provided for @shiftLoadFailed.
  ///
  /// In id, this message translates to:
  /// **'Tablet belum terhubung ke server. Sambungkan ke internet, lalu coba lagi. Tanpa internet, kasir hanya bisa dibuka dari data shift yang dibaca di tablet ini dalam 12 jam terakhir.'**
  String get shiftLoadFailed;

  /// No description provided for @shiftRequiredTitle.
  ///
  /// In id, this message translates to:
  /// **'Buka shift dulu'**
  String get shiftRequiredTitle;

  /// No description provided for @shiftRequiredDesc.
  ///
  /// In id, this message translates to:
  /// **'Hitung uang di laci, lalu masukkan sebagai modal awal sebelum mulai berjualan.'**
  String get shiftRequiredDesc;

  /// No description provided for @shiftOpeningCashLabel.
  ///
  /// In id, this message translates to:
  /// **'Modal awal'**
  String get shiftOpeningCashLabel;

  /// No description provided for @shiftOpenButton.
  ///
  /// In id, this message translates to:
  /// **'Buka shift'**
  String get shiftOpenButton;

  /// No description provided for @shiftKeypadBackspace.
  ///
  /// In id, this message translates to:
  /// **'Hapus angka'**
  String get shiftKeypadBackspace;

  /// No description provided for @shiftOpenUnavailable.
  ///
  /// In id, this message translates to:
  /// **'Membuka shift butuh koneksi ke server. Periksa internet, lalu coba lagi.'**
  String get shiftOpenUnavailable;

  /// No description provided for @shiftOpening.
  ///
  /// In id, this message translates to:
  /// **'Membuka shift…'**
  String get shiftOpening;

  /// No description provided for @shiftOpenTitle.
  ///
  /// In id, this message translates to:
  /// **'Shift masih terbuka'**
  String get shiftOpenTitle;

  /// No description provided for @shiftOpenDesc.
  ///
  /// In id, this message translates to:
  /// **'Sudah ada shift terbuka di outlet ini. Lanjutkan shift itu untuk mulai berjualan.'**
  String get shiftOpenDesc;

  /// No description provided for @shiftOpenStaleDesc.
  ///
  /// In id, this message translates to:
  /// **'Shift ini masih terbuka. Periksa dulu angka di bawah sebelum melanjutkannya.'**
  String get shiftOpenStaleDesc;

  /// No description provided for @shiftNumberLabel.
  ///
  /// In id, this message translates to:
  /// **'Nomor shift'**
  String get shiftNumberLabel;

  /// No description provided for @shiftOpenedAtLabel.
  ///
  /// In id, this message translates to:
  /// **'Dibuka'**
  String get shiftOpenedAtLabel;

  /// No description provided for @shiftCashierLabel.
  ///
  /// In id, this message translates to:
  /// **'Kasir'**
  String get shiftCashierLabel;

  /// No description provided for @shiftHeldTitle.
  ///
  /// In id, this message translates to:
  /// **'Shift dipegang kasir lain'**
  String get shiftHeldTitle;

  /// No description provided for @shiftUnknownCashier.
  ///
  /// In id, this message translates to:
  /// **'kasir lain'**
  String get shiftUnknownCashier;

  /// No description provided for @shiftContinue.
  ///
  /// In id, this message translates to:
  /// **'Lanjutkan shift {number}'**
  String shiftContinue(String number);

  /// No description provided for @shiftHeldDesc.
  ///
  /// In id, this message translates to:
  /// **'Shift {number} dibuka oleh {cashier} dan belum ditutup. Shift itu perlu ditutup dulu sebelum Anda bisa berjualan di outlet ini.'**
  String shiftHeldDesc(String number, String cashier);

  /// No description provided for @tillSearchHint.
  ///
  /// In id, this message translates to:
  /// **'Cari produk atau pindai barcode'**
  String get tillSearchHint;

  /// No description provided for @tillCategoryAll.
  ///
  /// In id, this message translates to:
  /// **'Semua'**
  String get tillCategoryAll;

  /// No description provided for @tillCatalogLoadFailed.
  ///
  /// In id, this message translates to:
  /// **'Belum bisa membaca daftar produk. Periksa koneksi lalu coba lagi.'**
  String get tillCatalogLoadFailed;

  /// No description provided for @tillNoProducts.
  ///
  /// In id, this message translates to:
  /// **'Tidak ada produk'**
  String get tillNoProducts;

  /// No description provided for @tillNoProductsDesc.
  ///
  /// In id, this message translates to:
  /// **'Coba kata kunci atau kategori lain.'**
  String get tillNoProductsDesc;

  /// No description provided for @tillOutOfStock.
  ///
  /// In id, this message translates to:
  /// **'Habis'**
  String get tillOutOfStock;

  /// No description provided for @tillCartTitle.
  ///
  /// In id, this message translates to:
  /// **'Keranjang'**
  String get tillCartTitle;

  /// No description provided for @tillCartEmpty.
  ///
  /// In id, this message translates to:
  /// **'Keranjang kosong'**
  String get tillCartEmpty;

  /// No description provided for @tillCartEmptyDesc.
  ///
  /// In id, this message translates to:
  /// **'Ketuk produk atau pindai barcode untuk menambahkannya.'**
  String get tillCartEmptyDesc;

  /// No description provided for @tillClearCart.
  ///
  /// In id, this message translates to:
  /// **'Kosongkan'**
  String get tillClearCart;

  /// No description provided for @tillClearTitle.
  ///
  /// In id, this message translates to:
  /// **'Kosongkan keranjang?'**
  String get tillClearTitle;

  /// No description provided for @tillClearDesc.
  ///
  /// In id, this message translates to:
  /// **'Semua item di keranjang akan dihapus.'**
  String get tillClearDesc;

  /// No description provided for @tillSubtotal.
  ///
  /// In id, this message translates to:
  /// **'Subtotal'**
  String get tillSubtotal;

  /// No description provided for @tillDiscount.
  ///
  /// In id, this message translates to:
  /// **'Diskon'**
  String get tillDiscount;

  /// No description provided for @tillTotal.
  ///
  /// In id, this message translates to:
  /// **'Total'**
  String get tillTotal;

  /// No description provided for @tillUndo.
  ///
  /// In id, this message translates to:
  /// **'Urungkan'**
  String get tillUndo;

  /// No description provided for @tillItemCountDecimal.
  ///
  /// In id, this message translates to:
  /// **'{count} item'**
  String tillItemCountDecimal(String count);

  /// No description provided for @tillItemCount.
  ///
  /// In id, this message translates to:
  /// **'{count, plural, =1{1 item} other{{count} item}}'**
  String tillItemCount(int count);

  /// No description provided for @tillQtyLess.
  ///
  /// In id, this message translates to:
  /// **'Kurangi jumlah {name}'**
  String tillQtyLess(String name);

  /// No description provided for @tillQtyMore.
  ///
  /// In id, this message translates to:
  /// **'Tambah jumlah {name}'**
  String tillQtyMore(String name);

  /// No description provided for @unitChange.
  ///
  /// In id, this message translates to:
  /// **'{price}, ganti satuan {product}'**
  String unitChange(String price, String product);

  /// No description provided for @unitPickTitle.
  ///
  /// In id, this message translates to:
  /// **'Pilih satuan'**
  String get unitPickTitle;

  /// No description provided for @unitCount.
  ///
  /// In id, this message translates to:
  /// **'{count} = {quantity}'**
  String unitCount(String count, String quantity);

  /// No description provided for @unitHolds.
  ///
  /// In id, this message translates to:
  /// **'isi {quantity} {unit}'**
  String unitHolds(String quantity, String unit);

  /// No description provided for @unitBase.
  ///
  /// In id, this message translates to:
  /// **'= {quantity} {unit}'**
  String unitBase(String quantity, String unit);

  /// No description provided for @unitNow.
  ///
  /// In id, this message translates to:
  /// **'Isi {unit} sekarang {quantity} {base}.'**
  String unitNow(String unit, String quantity, String base);

  /// No description provided for @unitTake.
  ///
  /// In id, this message translates to:
  /// **'Pakai isi {quantity}'**
  String unitTake(String quantity);

  /// No description provided for @unitNowOwn.
  ///
  /// In id, this message translates to:
  /// **'{unit} sekarang satuan utama barang ini, bukan lagi satuan berisi {quantity}.'**
  String unitNowOwn(String unit, String quantity);

  /// No description provided for @unitTakeOwn.
  ///
  /// In id, this message translates to:
  /// **'Pakai {unit} sebagai satuan utama'**
  String unitTakeOwn(String unit);

  /// No description provided for @unitRemoved.
  ///
  /// In id, this message translates to:
  /// **'{unit} sudah tidak dijual. Ketuk harga untuk memilih satuan lain.'**
  String unitRemoved(String unit);

  /// No description provided for @unitRemovedUnnamed.
  ///
  /// In id, this message translates to:
  /// **'Satuan baris ini sudah tidak dijual. Ketuk harga untuk memilih satuan lain.'**
  String get unitRemovedUnnamed;

  /// No description provided for @unitRemovedCharge.
  ///
  /// In id, this message translates to:
  /// **'Satuan tagihan ini sudah tidak dijual. Pilih lagi kunjungannya untuk memperbarui nota.'**
  String get unitRemovedCharge;

  /// No description provided for @tillRemoveLine.
  ///
  /// In id, this message translates to:
  /// **'Hapus {name}'**
  String tillRemoveLine(String name);

  /// No description provided for @tillLineRemoved.
  ///
  /// In id, this message translates to:
  /// **'{name} dihapus'**
  String tillLineRemoved(String name);

  /// No description provided for @tillStatusShift.
  ///
  /// In id, this message translates to:
  /// **'Shift {number}'**
  String tillStatusShift(String number);

  /// No description provided for @tillStatusQueue.
  ///
  /// In id, this message translates to:
  /// **'{count, plural, other{{count} belum terkirim}}'**
  String tillStatusQueue(int count);

  /// No description provided for @tillStatusQueueFailed.
  ///
  /// In id, this message translates to:
  /// **'{count, plural, other{{count} belum terkirim, ada yang gagal}}'**
  String tillStatusQueueFailed(int count);

  /// No description provided for @scanAdded.
  ///
  /// In id, this message translates to:
  /// **'{name} masuk ke keranjang'**
  String scanAdded(String name);

  /// No description provided for @scanAddedUnit.
  ///
  /// In id, this message translates to:
  /// **'1 {unit} {name} masuk ke keranjang'**
  String scanAddedUnit(String unit, String name);

  /// No description provided for @scanUnknown.
  ///
  /// In id, this message translates to:
  /// **'Barcode {code} belum terdaftar'**
  String scanUnknown(String code);

  /// No description provided for @scanAddProduct.
  ///
  /// In id, this message translates to:
  /// **'Tambah produk'**
  String get scanAddProduct;

  /// No description provided for @scanInactive.
  ///
  /// In id, this message translates to:
  /// **'{name} sudah nonaktif, jadi tidak bisa dijual. Aktifkan dulu di halaman Produk.'**
  String scanInactive(String name);

  /// No description provided for @scanNotSellable.
  ///
  /// In id, this message translates to:
  /// **'{name} bukan barang yang dijual. Kalau memang dijual, ubah dulu di halaman Produk.'**
  String scanNotSellable(String name);

  /// No description provided for @scanNotOnDevice.
  ///
  /// In id, this message translates to:
  /// **'Server belum bisa dihubungi, dan {code} tidak ada di salinan perangkat ini. Cari barangnya lewat nama, atau scan lagi setelah internet kembali.'**
  String scanNotOnDevice(String code);

  /// No description provided for @scanFailed.
  ///
  /// In id, this message translates to:
  /// **'{code} belum bisa diperiksa. Coba scan lagi.'**
  String scanFailed(String code);

  /// No description provided for @scanCamera.
  ///
  /// In id, this message translates to:
  /// **'Scan pakai kamera'**
  String get scanCamera;

  /// No description provided for @scanWaiting.
  ///
  /// In id, this message translates to:
  /// **'{count, plural, other{Menunggu {count} barang yang baru di-scan...}}'**
  String scanWaiting(int count);

  /// No description provided for @scanTitle.
  ///
  /// In id, this message translates to:
  /// **'Scan barcode'**
  String get scanTitle;

  /// No description provided for @scanReady.
  ///
  /// In id, this message translates to:
  /// **'Siap membaca'**
  String get scanReady;

  /// No description provided for @scanChecking.
  ///
  /// In id, this message translates to:
  /// **'Memeriksa {code}'**
  String scanChecking(String code);

  /// No description provided for @scanCameraHint.
  ///
  /// In id, this message translates to:
  /// **'Arahkan barcode ke tengah gambar.'**
  String get scanCameraHint;

  /// No description provided for @scanCount.
  ///
  /// In id, this message translates to:
  /// **'{count, plural, other{{count} barang masuk ke keranjang}}'**
  String scanCount(int count);

  /// No description provided for @scanRefused.
  ///
  /// In id, this message translates to:
  /// **'Belum masuk ke keranjang'**
  String get scanRefused;

  /// No description provided for @scanDone.
  ///
  /// In id, this message translates to:
  /// **'Selesai'**
  String get scanDone;

  /// No description provided for @scanCameraDenied.
  ///
  /// In id, this message translates to:
  /// **'Kamera belum diizinkan. Izinkan akses kamera untuk aplikasi ini di Pengaturan, atau cari barangnya lewat nama.'**
  String get scanCameraDenied;

  /// No description provided for @scanCameraUnavailable.
  ///
  /// In id, this message translates to:
  /// **'Kamera tidak bisa dipakai. Pakai scanner, atau cari barangnya lewat nama.'**
  String get scanCameraUnavailable;

  /// No description provided for @scanBarcodeLabel.
  ///
  /// In id, this message translates to:
  /// **'Barcode'**
  String get scanBarcodeLabel;

  /// No description provided for @scanBarcodeTooLong.
  ///
  /// In id, this message translates to:
  /// **'Barcode paling panjang 100 karakter.'**
  String get scanBarcodeTooLong;

  /// No description provided for @commonRetry.
  ///
  /// In id, this message translates to:
  /// **'Coba lagi'**
  String get commonRetry;

  /// No description provided for @commonLoading.
  ///
  /// In id, this message translates to:
  /// **'Memuat…'**
  String get commonLoading;

  /// No description provided for @bootFailed.
  ///
  /// In id, this message translates to:
  /// **'Data perangkat belum bisa dibuka. Pairing tablet ini tidak dihapus. Coba lagi.'**
  String get bootFailed;

  /// No description provided for @commonCancel.
  ///
  /// In id, this message translates to:
  /// **'Batal'**
  String get commonCancel;

  /// No description provided for @commonClose.
  ///
  /// In id, this message translates to:
  /// **'Tutup'**
  String get commonClose;

  /// No description provided for @commonSave.
  ///
  /// In id, this message translates to:
  /// **'Simpan'**
  String get commonSave;

  /// No description provided for @commonSaving.
  ///
  /// In id, this message translates to:
  /// **'Menyimpan...'**
  String get commonSaving;

  /// No description provided for @commonLoadFailed.
  ///
  /// In id, this message translates to:
  /// **'Gagal memuat data'**
  String get commonLoadFailed;

  /// No description provided for @commonSaveFailed.
  ///
  /// In id, this message translates to:
  /// **'Gagal menyimpan data'**
  String get commonSaveFailed;

  /// No description provided for @commonDelete.
  ///
  /// In id, this message translates to:
  /// **'Hapus angka terakhir'**
  String get commonDelete;

  /// No description provided for @commonLanguageId.
  ///
  /// In id, this message translates to:
  /// **'Indonesia'**
  String get commonLanguageId;

  /// No description provided for @commonLanguageEn.
  ///
  /// In id, this message translates to:
  /// **'English'**
  String get commonLanguageEn;

  /// No description provided for @commonLanguageLabel.
  ///
  /// In id, this message translates to:
  /// **'Bahasa'**
  String get commonLanguageLabel;

  /// No description provided for @commonThemeLabel.
  ///
  /// In id, this message translates to:
  /// **'Tema'**
  String get commonThemeLabel;

  /// No description provided for @commonThemeSystem.
  ///
  /// In id, this message translates to:
  /// **'Ikuti sistem'**
  String get commonThemeSystem;

  /// No description provided for @commonThemeLight.
  ///
  /// In id, this message translates to:
  /// **'Terang'**
  String get commonThemeLight;

  /// No description provided for @commonThemeDark.
  ///
  /// In id, this message translates to:
  /// **'Gelap'**
  String get commonThemeDark;

  /// No description provided for @pairingTitle.
  ///
  /// In id, this message translates to:
  /// **'Pasangkan tablet ini'**
  String get pairingTitle;

  /// No description provided for @pairingSubtitle.
  ///
  /// In id, this message translates to:
  /// **'Masukkan kode dari dashboard Finnesia untuk menghubungkan tablet ini ke outlet Anda.'**
  String get pairingSubtitle;

  /// No description provided for @pairingDeviceNameLabel.
  ///
  /// In id, this message translates to:
  /// **'Nama tablet'**
  String get pairingDeviceNameLabel;

  /// No description provided for @pairingDeviceNamePlaceholder.
  ///
  /// In id, this message translates to:
  /// **'Kasir 1'**
  String get pairingDeviceNamePlaceholder;

  /// No description provided for @pairingDeviceNameHint.
  ///
  /// In id, this message translates to:
  /// **'Tampil di dashboard agar setiap tablet mudah dikenali.'**
  String get pairingDeviceNameHint;

  /// No description provided for @pairingCodeLabel.
  ///
  /// In id, this message translates to:
  /// **'Kode pairing'**
  String get pairingCodeLabel;

  /// No description provided for @pairingCodeHint.
  ///
  /// In id, this message translates to:
  /// **'Buka dashboard Finnesia, menu Master › Organisasi › Outlet & Toko, lalu tekan Aktivasi Perangkat Kasir di outlet ini. Kode berlaku 5 menit.'**
  String get pairingCodeHint;

  /// No description provided for @pairingSubmit.
  ///
  /// In id, this message translates to:
  /// **'Pasangkan'**
  String get pairingSubmit;

  /// No description provided for @pairingSubmitting.
  ///
  /// In id, this message translates to:
  /// **'Memasangkan…'**
  String get pairingSubmitting;

  /// No description provided for @pairingScanButton.
  ///
  /// In id, this message translates to:
  /// **'Pindai QR'**
  String get pairingScanButton;

  /// No description provided for @pairingScanTitle.
  ///
  /// In id, this message translates to:
  /// **'Pindai QR pairing'**
  String get pairingScanTitle;

  /// No description provided for @pairingScanHint.
  ///
  /// In id, this message translates to:
  /// **'Arahkan kamera ke QR di dashboard Finnesia.'**
  String get pairingScanHint;

  /// No description provided for @pairingScanDenied.
  ///
  /// In id, this message translates to:
  /// **'Kamera belum diizinkan. Izinkan akses kamera untuk aplikasi ini di Pengaturan, atau ketik kodenya.'**
  String get pairingScanDenied;

  /// No description provided for @pairingScanUnavailable.
  ///
  /// In id, this message translates to:
  /// **'Kamera tidak bisa dipakai. Ketik kode pairing secara manual.'**
  String get pairingScanUnavailable;

  /// No description provided for @pairingInvalidCode.
  ///
  /// In id, this message translates to:
  /// **'Kode terdiri dari 6 huruf atau angka.'**
  String get pairingInvalidCode;

  /// No description provided for @pairingCodeRejected.
  ///
  /// In id, this message translates to:
  /// **'Kode ini tidak dikenali, sudah dipakai, atau sudah kedaluwarsa. Buat kode baru di dashboard.'**
  String get pairingCodeRejected;

  /// No description provided for @pairingUnavailable.
  ///
  /// In id, this message translates to:
  /// **'Tidak bisa terhubung ke server. Periksa koneksi internet, lalu coba lagi.'**
  String get pairingUnavailable;

  /// No description provided for @pairingStorageFailed.
  ///
  /// In id, this message translates to:
  /// **'Data tablet belum bisa disimpan. Coba lagi.'**
  String get pairingStorageFailed;

  /// No description provided for @pairingDeviceLimitReached.
  ///
  /// In id, this message translates to:
  /// **'Outlet ini sudah mencapai batas tablet kasir. Hapus salah satu tablet di dashboard, lalu coba lagi.'**
  String get pairingDeviceLimitReached;

  /// No description provided for @pairingDeviceLimitReachedWithLimit.
  ///
  /// In id, this message translates to:
  /// **'Outlet ini sudah mencapai batas {limit} tablet kasir. Hapus salah satu tablet di dashboard, lalu coba lagi.'**
  String pairingDeviceLimitReachedWithLimit(int limit);

  /// No description provided for @tenantLogoLabel.
  ///
  /// In id, this message translates to:
  /// **'Logo tenant'**
  String get tenantLogoLabel;

  /// No description provided for @loginTitle.
  ///
  /// In id, this message translates to:
  /// **'Masuk'**
  String get loginTitle;

  /// No description provided for @loginSubtitle.
  ///
  /// In id, this message translates to:
  /// **'Masuk dengan akun Anda untuk mulai berjualan di outlet ini.'**
  String get loginSubtitle;

  /// No description provided for @loginDeviceLabel.
  ///
  /// In id, this message translates to:
  /// **'Perangkat'**
  String get loginDeviceLabel;

  /// No description provided for @loginSubmit.
  ///
  /// In id, this message translates to:
  /// **'Masuk'**
  String get loginSubmit;

  /// No description provided for @loginSubmitting.
  ///
  /// In id, this message translates to:
  /// **'Menunggu login…'**
  String get loginSubmitting;

  /// No description provided for @loginWaiting.
  ///
  /// In id, this message translates to:
  /// **'Selesaikan login di browser yang terbuka. Halaman ini akan lanjut sendiri setelah selesai.'**
  String get loginWaiting;

  /// No description provided for @loginNotPaired.
  ///
  /// In id, this message translates to:
  /// **'Perangkat ini belum dipasangkan. Pasangkan dulu sebelum masuk.'**
  String get loginNotPaired;

  /// No description provided for @loginUnavailable.
  ///
  /// In id, this message translates to:
  /// **'Belum bisa menghubungi server. Periksa koneksi lalu coba lagi.'**
  String get loginUnavailable;

  /// No description provided for @loginExpired.
  ///
  /// In id, this message translates to:
  /// **'Permintaan login sudah kedaluwarsa. Coba masuk lagi.'**
  String get loginExpired;

  /// No description provided for @loginTimeout.
  ///
  /// In id, this message translates to:
  /// **'Waktu login habis. Coba masuk lagi.'**
  String get loginTimeout;

  /// No description provided for @loginCancelledInBrowser.
  ///
  /// In id, this message translates to:
  /// **'Login dibatalkan di browser. Silakan masuk lagi.'**
  String get loginCancelledInBrowser;

  /// No description provided for @loginRetry.
  ///
  /// In id, this message translates to:
  /// **'Coba lagi'**
  String get loginRetry;

  /// No description provided for @loginResetButton.
  ///
  /// In id, this message translates to:
  /// **'Reset perangkat'**
  String get loginResetButton;

  /// No description provided for @loginResetTitle.
  ///
  /// In id, this message translates to:
  /// **'Reset perangkat?'**
  String get loginResetTitle;

  /// No description provided for @loginResetDesc.
  ///
  /// In id, this message translates to:
  /// **'Tablet ini akan dilepas dari outlet dan dihapus dari dashboard, lalu Anda perlu kode pairing baru untuk menyambungkannya lagi.'**
  String get loginResetDesc;

  /// No description provided for @loginResetHeldOrders.
  ///
  /// In id, this message translates to:
  /// **'{count, plural, other{{count} keranjang tertahan ikut dihapus.}}'**
  String loginResetHeldOrders(int count);

  /// No description provided for @loginResetConfirm.
  ///
  /// In id, this message translates to:
  /// **'Ya, reset'**
  String get loginResetConfirm;

  /// No description provided for @loginResetCancel.
  ///
  /// In id, this message translates to:
  /// **'Batal'**
  String get loginResetCancel;

  /// No description provided for @loginResetServerFailed.
  ///
  /// In id, this message translates to:
  /// **'Tablet sudah dilepas di sini, tapi server belum bisa dihubungi. Perangkat mungkin masih terdaftar di dashboard.'**
  String get loginResetServerFailed;

  /// No description provided for @loginResetQueueBlocked.
  ///
  /// In id, this message translates to:
  /// **'Reset belum bisa dilakukan: masih ada penjualan yang belum terkirim di tablet ini. Masuk lalu kirim dulu, atau buang di Penjualan tertunda, sebelum mereset.'**
  String get loginResetQueueBlocked;

  /// No description provided for @menuTitle.
  ///
  /// In id, this message translates to:
  /// **'Menu'**
  String get menuTitle;

  /// No description provided for @menuBack.
  ///
  /// In id, this message translates to:
  /// **'Kembali'**
  String get menuBack;

  /// No description provided for @notificationMenuEntry.
  ///
  /// In id, this message translates to:
  /// **'Notifikasi'**
  String get notificationMenuEntry;

  /// No description provided for @notificationUnreadBadge.
  ///
  /// In id, this message translates to:
  /// **'{count} belum dibaca'**
  String notificationUnreadBadge(int count);

  /// No description provided for @notificationInboxTitle.
  ///
  /// In id, this message translates to:
  /// **'Kotak Masuk Notifikasi'**
  String get notificationInboxTitle;

  /// No description provided for @notificationInboxEmpty.
  ///
  /// In id, this message translates to:
  /// **'Belum ada notifikasi.'**
  String get notificationInboxEmpty;

  /// No description provided for @notificationInboxLoadFailed.
  ///
  /// In id, this message translates to:
  /// **'Belum bisa memuat notifikasi. Periksa koneksi lalu coba lagi.'**
  String get notificationInboxLoadFailed;

  /// No description provided for @notificationInboxMoreFailed.
  ///
  /// In id, this message translates to:
  /// **'Gagal memuat notifikasi berikutnya. Ketuk untuk mencoba lagi.'**
  String get notificationInboxMoreFailed;

  /// No description provided for @notificationMarkRead.
  ///
  /// In id, this message translates to:
  /// **'Tandai sudah dibaca'**
  String get notificationMarkRead;

  /// No description provided for @notificationMarkReadFailed.
  ///
  /// In id, this message translates to:
  /// **'Gagal menandai notifikasi sebagai dibaca. Coba lagi.'**
  String get notificationMarkReadFailed;

  /// No description provided for @notificationSelect.
  ///
  /// In id, this message translates to:
  /// **'Pilih'**
  String get notificationSelect;

  /// No description provided for @notificationCancelSelection.
  ///
  /// In id, this message translates to:
  /// **'Batal'**
  String get notificationCancelSelection;

  /// No description provided for @notificationSelectAll.
  ///
  /// In id, this message translates to:
  /// **'Pilih semua'**
  String get notificationSelectAll;

  /// No description provided for @notificationMarkSelectedRead.
  ///
  /// In id, this message translates to:
  /// **'Tandai pilihan dibaca'**
  String get notificationMarkSelectedRead;

  /// No description provided for @notificationMarkAllRead.
  ///
  /// In id, this message translates to:
  /// **'Tandai semua sudah dibaca'**
  String get notificationMarkAllRead;

  /// No description provided for @notificationMarkAllConfirm.
  ///
  /// In id, this message translates to:
  /// **'Tandai SEMUA notifikasi sebagai sudah dibaca?'**
  String get notificationMarkAllConfirm;

  /// No description provided for @notificationMarkSelectedConfirm.
  ///
  /// In id, this message translates to:
  /// **'Tandai {count} notifikasi sebagai dibaca?'**
  String notificationMarkSelectedConfirm(int count);

  /// No description provided for @notificationConfirmMarkRead.
  ///
  /// In id, this message translates to:
  /// **'Tandai dibaca'**
  String get notificationConfirmMarkRead;

  /// No description provided for @notificationMarkBulkReadFailed.
  ///
  /// In id, this message translates to:
  /// **'Gagal menandai notifikasi sebagai dibaca. Coba lagi.'**
  String get notificationMarkBulkReadFailed;

  /// No description provided for @notificationSelectedCount.
  ///
  /// In id, this message translates to:
  /// **'{count} dipilih'**
  String notificationSelectedCount(int count);

  /// No description provided for @notificationAnnouncementTitle.
  ///
  /// In id, this message translates to:
  /// **'Pengumuman'**
  String get notificationAnnouncementTitle;

  /// No description provided for @notificationLinkUnavailable.
  ///
  /// In id, this message translates to:
  /// **'Tautan notifikasi tidak aman atau tidak tersedia.'**
  String get notificationLinkUnavailable;

  /// No description provided for @notificationOpenFailed.
  ///
  /// In id, this message translates to:
  /// **'Notifikasi belum bisa dibuka. Coba lagi.'**
  String get notificationOpenFailed;

  /// No description provided for @notificationEnablePush.
  ///
  /// In id, this message translates to:
  /// **'Aktifkan notifikasi'**
  String get notificationEnablePush;

  /// No description provided for @notificationAnnouncementUnavailable.
  ///
  /// In id, this message translates to:
  /// **'Pengumuman ini sudah tidak tersedia.'**
  String get notificationAnnouncementUnavailable;

  /// No description provided for @menuAccountSection.
  ///
  /// In id, this message translates to:
  /// **'Akun'**
  String get menuAccountSection;

  /// No description provided for @menuSessionSection.
  ///
  /// In id, this message translates to:
  /// **'Perangkat ini'**
  String get menuSessionSection;

  /// No description provided for @menuCashierLabel.
  ///
  /// In id, this message translates to:
  /// **'Kasir'**
  String get menuCashierLabel;

  /// No description provided for @menuUnknownUser.
  ///
  /// In id, this message translates to:
  /// **'Tidak diketahui'**
  String get menuUnknownUser;

  /// No description provided for @menuDeviceLabel.
  ///
  /// In id, this message translates to:
  /// **'Perangkat'**
  String get menuDeviceLabel;

  /// No description provided for @companyLabel.
  ///
  /// In id, this message translates to:
  /// **'Perusahaan'**
  String get companyLabel;

  /// No description provided for @menuOutletLabel.
  ///
  /// In id, this message translates to:
  /// **'Outlet'**
  String get menuOutletLabel;

  /// No description provided for @menuShiftSection.
  ///
  /// In id, this message translates to:
  /// **'Shift'**
  String get menuShiftSection;

  /// No description provided for @menuNoShift.
  ///
  /// In id, this message translates to:
  /// **'Tidak ada shift terbuka'**
  String get menuNoShift;

  /// No description provided for @menuShiftLoadFailed.
  ///
  /// In id, this message translates to:
  /// **'Gagal memuat data shift.'**
  String get menuShiftLoadFailed;

  /// No description provided for @menuOutletLoadFailed.
  ///
  /// In id, this message translates to:
  /// **'Gagal memuat nama outlet.'**
  String get menuOutletLoadFailed;

  /// No description provided for @menuSignOut.
  ///
  /// In id, this message translates to:
  /// **'Keluar'**
  String get menuSignOut;

  /// No description provided for @menuSignOutTitle.
  ///
  /// In id, this message translates to:
  /// **'Keluar dari akun ini?'**
  String get menuSignOutTitle;

  /// No description provided for @menuSignOutDesc.
  ///
  /// In id, this message translates to:
  /// **'Tablet tetap terpasang di outlet ini, jadi tidak perlu pairing ulang. Anda perlu masuk lagi untuk berjualan.'**
  String get menuSignOutDesc;

  /// No description provided for @menuSignOutConfirm.
  ///
  /// In id, this message translates to:
  /// **'Ya, keluar'**
  String get menuSignOutConfirm;

  /// No description provided for @menuSignOutFailed.
  ///
  /// In id, this message translates to:
  /// **'Gagal mengeluarkan sesi. Coba lagi.'**
  String get menuSignOutFailed;

  /// No description provided for @menuSignOutBlocked.
  ///
  /// In id, this message translates to:
  /// **'{count, plural, other{Anda masih punya {count} penjualan yang belum terkirim. Kirim dulu sebelum keluar.}}'**
  String menuSignOutBlocked(int count);

  /// No description provided for @menuVersion.
  ///
  /// In id, this message translates to:
  /// **'Versi {version} ({build})'**
  String menuVersion(String version, String build);

  /// No description provided for @menuVersionUnknown.
  ///
  /// In id, this message translates to:
  /// **'Versi tidak diketahui'**
  String get menuVersionUnknown;

  /// No description provided for @menuPrinterSection.
  ///
  /// In id, this message translates to:
  /// **'Printer'**
  String get menuPrinterSection;

  /// No description provided for @menuPrinterNone.
  ///
  /// In id, this message translates to:
  /// **'Belum ada printer'**
  String get menuPrinterNone;

  /// No description provided for @menuPrinterUnreadable.
  ///
  /// In id, this message translates to:
  /// **'Printer tersimpan tidak bisa dibaca'**
  String get menuPrinterUnreadable;

  /// No description provided for @menuPrinterPair.
  ///
  /// In id, this message translates to:
  /// **'Sambungkan printer'**
  String get menuPrinterPair;

  /// No description provided for @menuPrinterChange.
  ///
  /// In id, this message translates to:
  /// **'Ganti printer'**
  String get menuPrinterChange;

  /// No description provided for @menuPrinterForget.
  ///
  /// In id, this message translates to:
  /// **'Lupakan printer'**
  String get menuPrinterForget;

  /// No description provided for @menuPrinterForgetTitle.
  ///
  /// In id, this message translates to:
  /// **'Lupakan printer ini?'**
  String get menuPrinterForgetTitle;

  /// No description provided for @menuPrinterForgetDesc.
  ///
  /// In id, this message translates to:
  /// **'Tablet tidak akan mencetak ke printer ini lagi sampai Anda menyambungkan printer.'**
  String get menuPrinterForgetDesc;

  /// No description provided for @menuPrinterForgetConfirm.
  ///
  /// In id, this message translates to:
  /// **'Ya, lupakan'**
  String get menuPrinterForgetConfirm;

  /// No description provided for @menuPrinterForgetFailed.
  ///
  /// In id, this message translates to:
  /// **'Gagal melupakan printer. Coba lagi.'**
  String get menuPrinterForgetFailed;

  /// No description provided for @printerOutputChooseTitle.
  ///
  /// In id, this message translates to:
  /// **'Pilih jenis printer'**
  String get printerOutputChooseTitle;

  /// No description provided for @printerOutputChooseDesc.
  ///
  /// In id, this message translates to:
  /// **'Pilih cara aplikasi Windows ini mencetak.'**
  String get printerOutputChooseDesc;

  /// No description provided for @printerOutputSectionTitle.
  ///
  /// In id, this message translates to:
  /// **'Sambungan printer'**
  String get printerOutputSectionTitle;

  /// No description provided for @printerOutputFlutterModesNote.
  ///
  /// In id, this message translates to:
  /// **'Printer Windows menerima perintah ESC/POS langsung, atau PDF lewat driver-nya.'**
  String get printerOutputFlutterModesNote;

  /// No description provided for @printerOutputBluetooth.
  ///
  /// In id, this message translates to:
  /// **'Bluetooth'**
  String get printerOutputBluetooth;

  /// No description provided for @printerOutputWindowsQueue.
  ///
  /// In id, this message translates to:
  /// **'Printer Windows'**
  String get printerOutputWindowsQueue;

  /// No description provided for @printerOutputChooseHint.
  ///
  /// In id, this message translates to:
  /// **'Pilih Bluetooth atau printer Windows yang sudah terpasang.'**
  String get printerOutputChooseHint;

  /// No description provided for @printerOutputSaveFailed.
  ///
  /// In id, this message translates to:
  /// **'Gagal menyimpan pilihan printer. Coba lagi.'**
  String get printerOutputSaveFailed;

  /// No description provided for @printerLineColumns.
  ///
  /// In id, this message translates to:
  /// **'Karakter per baris'**
  String get printerLineColumns;

  /// No description provided for @printerLineColumnsHelp.
  ///
  /// In id, this message translates to:
  /// **'Pilih lebar yang sesuai dengan kertas. Cetak ruler untuk mengeceknya. Kertas 58 mm biasanya 32, kertas 80 mm biasanya 48.'**
  String get printerLineColumnsHelp;

  /// No description provided for @printerLineColumnsOption.
  ///
  /// In id, this message translates to:
  /// **'{columns} karakter'**
  String printerLineColumnsOption(int columns);

  /// No description provided for @printerAutoCutter.
  ///
  /// In id, this message translates to:
  /// **'Printer ini memiliki pemotong otomatis'**
  String get printerAutoCutter;

  /// No description provided for @printerAutoCutterHelp.
  ///
  /// In id, this message translates to:
  /// **'Matikan untuk printer yang kertasnya disobek manual.'**
  String get printerAutoCutterHelp;

  /// No description provided for @printerPrintLogo.
  ///
  /// In id, this message translates to:
  /// **'Cetak logo'**
  String get printerPrintLogo;

  /// No description provided for @printerPrintLogoHelp.
  ///
  /// In id, this message translates to:
  /// **'Matikan bila di bagian atas struk keluar huruf acak atau kertas kosong. Logo juga memperlambat printer serial.'**
  String get printerPrintLogoHelp;

  /// No description provided for @printerTearFeed.
  ///
  /// In id, this message translates to:
  /// **'Jarak sobek'**
  String get printerTearFeed;

  /// No description provided for @printerTearFeedHelp.
  ///
  /// In id, this message translates to:
  /// **'Baris kosong setelah struk supaya bagian bawahnya melewati gerigi sobek. Tambah bila footer masih tertahan di printer; cek dengan halaman tes.'**
  String get printerTearFeedHelp;

  /// No description provided for @printerTearFeedOption.
  ///
  /// In id, this message translates to:
  /// **'{lines} baris'**
  String printerTearFeedOption(int lines);

  /// No description provided for @printerTearFeedDefaultOption.
  ///
  /// In id, this message translates to:
  /// **'{lines} baris (bawaan)'**
  String printerTearFeedDefaultOption(int lines);

  /// No description provided for @printerFormatLoadFailed.
  ///
  /// In id, this message translates to:
  /// **'Gagal membaca pengaturan format printer.'**
  String get printerFormatLoadFailed;

  /// No description provided for @printerFormatSaveFailed.
  ///
  /// In id, this message translates to:
  /// **'Gagal menyimpan pengaturan format printer. Coba lagi.'**
  String get printerFormatSaveFailed;

  /// No description provided for @printerTestPrint.
  ///
  /// In id, this message translates to:
  /// **'Cetak halaman tes'**
  String get printerTestPrint;

  /// No description provided for @printerTestPrintTitle.
  ///
  /// In id, this message translates to:
  /// **'TES PRINTER'**
  String get printerTestPrintTitle;

  /// No description provided for @printerTestPrintSent.
  ///
  /// In id, this message translates to:
  /// **'Halaman tes terkirim ke printer.'**
  String get printerTestPrintSent;

  /// No description provided for @printerWindowsQueueFormattingNote.
  ///
  /// In id, this message translates to:
  /// **'Lebar kertas dan pemotongan diatur oleh driver printer Windows.'**
  String get printerWindowsQueueFormattingNote;

  /// No description provided for @printerWindowsQueueFormat.
  ///
  /// In id, this message translates to:
  /// **'Format cetak'**
  String get printerWindowsQueueFormat;

  /// No description provided for @printerWindowsQueueFormatEscPos.
  ///
  /// In id, this message translates to:
  /// **'Printer struk (ESC/POS)'**
  String get printerWindowsQueueFormatEscPos;

  /// No description provided for @printerWindowsQueueFormatPdf.
  ///
  /// In id, this message translates to:
  /// **'Printer biasa (PDF)'**
  String get printerWindowsQueueFormatPdf;

  /// No description provided for @printerWindowsQueueFormatEscPosNote.
  ///
  /// In id, this message translates to:
  /// **'Perintah ESC/POS dikirim langsung ke printer, sama seperti lewat Bluetooth.'**
  String get printerWindowsQueueFormatEscPosNote;

  /// No description provided for @printerWindowsQueueTitle.
  ///
  /// In id, this message translates to:
  /// **'Pilih printer Windows'**
  String get printerWindowsQueueTitle;

  /// No description provided for @printerWindowsQueueDesc.
  ///
  /// In id, this message translates to:
  /// **'Printer yang terpasang di Windows akan muncul di sini. Dokumen dikirim sebagai PDF melalui driver printer yang dipilih.'**
  String get printerWindowsQueueDesc;

  /// No description provided for @printerWindowsQueueChange.
  ///
  /// In id, this message translates to:
  /// **'Pilih printer Windows'**
  String get printerWindowsQueueChange;

  /// No description provided for @printerWindowsQueueForget.
  ///
  /// In id, this message translates to:
  /// **'Lupakan printer Windows'**
  String get printerWindowsQueueForget;

  /// No description provided for @printerWindowsQueueEmpty.
  ///
  /// In id, this message translates to:
  /// **'Belum ada printer terpasang di Windows. Pasang printer dan drivernya, lalu coba lagi.'**
  String get printerWindowsQueueEmpty;

  /// No description provided for @printerWindowsQueueUnavailable.
  ///
  /// In id, this message translates to:
  /// **'Sedang tidak tersedia'**
  String get printerWindowsQueueUnavailable;

  /// No description provided for @printerWindowsQueueDefault.
  ///
  /// In id, this message translates to:
  /// **'Default'**
  String get printerWindowsQueueDefault;

  /// No description provided for @printerWindowsQueueLoadFailed.
  ///
  /// In id, this message translates to:
  /// **'Belum bisa memuat daftar printer Windows. Periksa pengaturan printer lalu coba lagi.'**
  String get printerWindowsQueueLoadFailed;

  /// No description provided for @printerWindowsQueueSaveFailed.
  ///
  /// In id, this message translates to:
  /// **'Printer sudah dipilih, tetapi perangkat gagal mengingatnya. Coba lagi.'**
  String get printerWindowsQueueSaveFailed;

  /// No description provided for @printerWindowsQueueNotConfigured.
  ///
  /// In id, this message translates to:
  /// **'Pilih printer Windows yang sudah terpasang terlebih dahulu.'**
  String get printerWindowsQueueNotConfigured;

  /// No description provided for @printerWindowsQueueNotFound.
  ///
  /// In id, this message translates to:
  /// **'Printer Windows yang dipilih sudah tidak tersedia. Pilih lagi.'**
  String get printerWindowsQueueNotFound;

  /// No description provided for @printerWindowsQueuePrintFailed.
  ///
  /// In id, this message translates to:
  /// **'Cetakan belum bisa dikirim ke printer Windows.'**
  String get printerWindowsQueuePrintFailed;

  /// No description provided for @printerWindowsQueueCancelled.
  ///
  /// In id, this message translates to:
  /// **'Pekerjaan cetak Windows dibatalkan.'**
  String get printerWindowsQueueCancelled;

  /// No description provided for @printerWindowsQueueUnsupported.
  ///
  /// In id, this message translates to:
  /// **'Printer Windows hanya tersedia di aplikasi Windows.'**
  String get printerWindowsQueueUnsupported;

  /// No description provided for @printerWindowsQueueForgetTitle.
  ///
  /// In id, this message translates to:
  /// **'Lupakan printer Windows ini?'**
  String get printerWindowsQueueForgetTitle;

  /// No description provided for @printerWindowsQueueForgetDesc.
  ///
  /// In id, this message translates to:
  /// **'Queue Windows yang tersimpan akan dihapus. Pengaturan printer Bluetooth tetap seperti semula.'**
  String get printerWindowsQueueForgetDesc;

  /// No description provided for @printerWindowsQueueForgetConfirm.
  ///
  /// In id, this message translates to:
  /// **'Ya, lupakan'**
  String get printerWindowsQueueForgetConfirm;

  /// No description provided for @printerWindowsQueueForgetFailed.
  ///
  /// In id, this message translates to:
  /// **'Gagal melupakan printer Windows. Coba lagi.'**
  String get printerWindowsQueueForgetFailed;

  /// No description provided for @inspectorTitle.
  ///
  /// In id, this message translates to:
  /// **'Inspector request'**
  String get inspectorTitle;

  /// No description provided for @inspectorEmpty.
  ///
  /// In id, this message translates to:
  /// **'Belum ada request yang tercatat.'**
  String get inspectorEmpty;

  /// No description provided for @inspectorClear.
  ///
  /// In id, this message translates to:
  /// **'Hapus semua'**
  String get inspectorClear;

  /// No description provided for @inspectorRefresh.
  ///
  /// In id, this message translates to:
  /// **'Muat ulang'**
  String get inspectorRefresh;

  /// No description provided for @inspectorRequestHeaders.
  ///
  /// In id, this message translates to:
  /// **'Header request'**
  String get inspectorRequestHeaders;

  /// No description provided for @inspectorRequestBody.
  ///
  /// In id, this message translates to:
  /// **'Isi request'**
  String get inspectorRequestBody;

  /// No description provided for @inspectorResponseHeaders.
  ///
  /// In id, this message translates to:
  /// **'Header respons'**
  String get inspectorResponseHeaders;

  /// No description provided for @inspectorResponseBody.
  ///
  /// In id, this message translates to:
  /// **'Isi respons'**
  String get inspectorResponseBody;

  /// No description provided for @menuOpen.
  ///
  /// In id, this message translates to:
  /// **'Menu'**
  String get menuOpen;

  /// No description provided for @contactCreated.
  ///
  /// In id, this message translates to:
  /// **'Pelanggan berhasil ditambahkan'**
  String get contactCreated;

  /// No description provided for @printerPairTitle.
  ///
  /// In id, this message translates to:
  /// **'Sambungkan Printer'**
  String get printerPairTitle;

  /// No description provided for @printerPairDesc.
  ///
  /// In id, this message translates to:
  /// **'Pastikan printer menyala, lalu pindai untuk mencarinya. Printer yang dipilih akan diingat tablet ini.'**
  String get printerPairDesc;

  /// No description provided for @printerScanButton.
  ///
  /// In id, this message translates to:
  /// **'Pindai printer'**
  String get printerScanButton;

  /// No description provided for @printerScanning.
  ///
  /// In id, this message translates to:
  /// **'Memindai…'**
  String get printerScanning;

  /// No description provided for @printerNoneFound.
  ///
  /// In id, this message translates to:
  /// **'Tidak ada printer ditemukan. Pastikan printer menyala dan dalam jangkauan.'**
  String get printerNoneFound;

  /// No description provided for @printerUnnamed.
  ///
  /// In id, this message translates to:
  /// **'Tanpa nama'**
  String get printerUnnamed;

  /// No description provided for @printerPairing.
  ///
  /// In id, this message translates to:
  /// **'Menyambungkan…'**
  String get printerPairing;

  /// No description provided for @printerPaired.
  ///
  /// In id, this message translates to:
  /// **'Printer tersambung: {name}'**
  String printerPaired(String name);

  /// No description provided for @printerPermissionDenied.
  ///
  /// In id, this message translates to:
  /// **'Akses Bluetooth ditolak. Izinkan Bluetooth untuk Finnesia POS di Pengaturan, lalu coba lagi.'**
  String get printerPermissionDenied;

  /// No description provided for @printerBluetoothOff.
  ///
  /// In id, this message translates to:
  /// **'Bluetooth tablet sedang mati. Nyalakan Bluetooth lalu coba lagi.'**
  String get printerBluetoothOff;

  /// No description provided for @printerScanFailed.
  ///
  /// In id, this message translates to:
  /// **'Gagal memindai printer.'**
  String get printerScanFailed;

  /// No description provided for @printerPairFailed.
  ///
  /// In id, this message translates to:
  /// **'Gagal menyambungkan ke printer.'**
  String get printerPairFailed;

  /// No description provided for @printerUnsupported.
  ///
  /// In id, this message translates to:
  /// **'Tablet ini tidak punya Bluetooth yang bisa dipakai untuk printer.'**
  String get printerUnsupported;

  /// No description provided for @printerSaveFailed.
  ///
  /// In id, this message translates to:
  /// **'Printer tersambung, tetapi tablet gagal mengingatnya. Coba pilih lagi.'**
  String get printerSaveFailed;

  /// No description provided for @printerNotConnected.
  ///
  /// In id, this message translates to:
  /// **'Tidak bisa tersambung ke printer. Pastikan printer menyala, dekat dengan tablet, dan tidak sedang tersambung ke perangkat lain, lalu coba lagi.'**
  String get printerNotConnected;

  /// No description provided for @printerPrintFailed.
  ///
  /// In id, this message translates to:
  /// **'Cetakan gagal terkirim utuh ke printer. Cek baterai printer, lalu matikan dan nyalakan lagi sebelum mencetak ulang. Kalau terus gagal dan \"Cetak logo\" menyala, coba matikan.'**
  String get printerPrintFailed;

  /// No description provided for @printerOutputUsb.
  ///
  /// In id, this message translates to:
  /// **'Kabel USB'**
  String get printerOutputUsb;

  /// No description provided for @printerOutputLan.
  ///
  /// In id, this message translates to:
  /// **'LAN'**
  String get printerOutputLan;

  /// No description provided for @printerUsbTitle.
  ///
  /// In id, this message translates to:
  /// **'Pilih printer USB'**
  String get printerUsbTitle;

  /// No description provided for @printerUsbDesc.
  ///
  /// In id, this message translates to:
  /// **'Colokkan printer ke tablet lewat kabel USB, nyalakan, lalu pilih printernya di daftar. Pilih OK saat Android meminta akses USB. Android bisa memintanya lagi setelah kabel dicabut atau tablet dimatikan.'**
  String get printerUsbDesc;

  /// No description provided for @printerUsbRefresh.
  ///
  /// In id, this message translates to:
  /// **'Muat ulang daftar'**
  String get printerUsbRefresh;

  /// No description provided for @printerUsbNoneFound.
  ///
  /// In id, this message translates to:
  /// **'Tidak ada printer USB yang terbaca. Pastikan kabel tercolok dan printer menyala, lalu muat ulang daftar. Kalau tetap kosong, coba kabel lain dan pastikan port tablet mendukung USB OTG.'**
  String get printerUsbNoneFound;

  /// No description provided for @printerUsbUnnamed.
  ///
  /// In id, this message translates to:
  /// **'Printer USB'**
  String get printerUsbUnnamed;

  /// No description provided for @printerUsbNotFound.
  ///
  /// In id, this message translates to:
  /// **'Printer USB tidak terbaca. Pastikan kabel tercolok dan printer menyala, lalu coba lagi. Kalau tetap tidak terbaca, pilih ulang printernya di Menu > Printer.'**
  String get printerUsbNotFound;

  /// No description provided for @printerUsbPermissionDenied.
  ///
  /// In id, this message translates to:
  /// **'Akses ke printer USB ditolak. Coba lagi, lalu pilih OK saat Android meminta akses USB.'**
  String get printerUsbPermissionDenied;

  /// No description provided for @printerUsbBusy.
  ///
  /// In id, this message translates to:
  /// **'Printer USB terbaca, tapi tidak bisa dibuka. Tutup aplikasi kasir lain yang memakai printer ini, lalu cabut dan colok lagi kabelnya.'**
  String get printerUsbBusy;

  /// No description provided for @printerUsbNotPrinter.
  ///
  /// In id, this message translates to:
  /// **'Perangkat USB ini bukan printer struk. Pilih perangkat lain di daftar.'**
  String get printerUsbNotPrinter;

  /// No description provided for @printerUsbPrintFailed.
  ///
  /// In id, this message translates to:
  /// **'Cetakan gagal terkirim utuh ke printer USB. Cek kertas dan penutup printer, lalu matikan dan nyalakan printer sebelum mencetak ulang. Kalau terus gagal dan \"Cetak logo\" menyala, coba matikan.'**
  String get printerUsbPrintFailed;

  /// No description provided for @printerLanTitle.
  ///
  /// In id, this message translates to:
  /// **'Sambungkan printer LAN'**
  String get printerLanTitle;

  /// No description provided for @printerLanDesc.
  ///
  /// In id, this message translates to:
  /// **'Tablet dan printer harus tersambung ke jaringan yang sama, misalnya router yang sama. Alamat IP printer biasanya tercetak di halaman tes bawaannya. Atur IP tetap di printer supaya alamatnya tidak berubah.'**
  String get printerLanDesc;

  /// No description provided for @printerLanHost.
  ///
  /// In id, this message translates to:
  /// **'Alamat IP'**
  String get printerLanHost;

  /// No description provided for @printerLanPort.
  ///
  /// In id, this message translates to:
  /// **'Port'**
  String get printerLanPort;

  /// No description provided for @printerLanHostInvalid.
  ///
  /// In id, this message translates to:
  /// **'Isi alamat IP seperti 192.168.1.50.'**
  String get printerLanHostInvalid;

  /// No description provided for @printerLanPortInvalid.
  ///
  /// In id, this message translates to:
  /// **'Isi port dengan angka 1 sampai 65535. Kebanyakan printer memakai 9100.'**
  String get printerLanPortInvalid;

  /// No description provided for @printerLanConnect.
  ///
  /// In id, this message translates to:
  /// **'Sambungkan'**
  String get printerLanConnect;

  /// No description provided for @printerLanUnreachable.
  ///
  /// In id, this message translates to:
  /// **'Printer LAN tidak menjawab. Pastikan printer menyala, kabel jaringannya tercolok, dan tablet ada di jaringan yang sama. Kalau alamat IP printer berubah, ganti di Menu > Printer.'**
  String get printerLanUnreachable;

  /// No description provided for @printerLanRefused.
  ///
  /// In id, this message translates to:
  /// **'Ada perangkat di alamat itu, tapi sambungannya ditolak. Cek alamat IP dan port, pastikan printer tidak sedang dipakai perangkat lain, lalu coba lagi.'**
  String get printerLanRefused;

  /// No description provided for @printerLanPrintFailed.
  ///
  /// In id, this message translates to:
  /// **'Cetakan gagal terkirim utuh ke printer LAN. Cek kertas, penutup printer, dan kabel jaringan, lalu matikan dan nyalakan printer sebelum mencetak ulang. Kalau terus gagal dan \"Cetak logo\" menyala, coba matikan.'**
  String get printerLanPrintFailed;

  /// No description provided for @printerPrintSuccess.
  ///
  /// In id, this message translates to:
  /// **'Laporan terkirim ke printer'**
  String get printerPrintSuccess;

  /// No description provided for @printerPrintShiftReport.
  ///
  /// In id, this message translates to:
  /// **'Cetak Laporan'**
  String get printerPrintShiftReport;

  /// No description provided for @posActiveShift.
  ///
  /// In id, this message translates to:
  /// **'Shift Aktif'**
  String get posActiveShift;

  /// No description provided for @posNoActiveShift.
  ///
  /// In id, this message translates to:
  /// **'Tidak ada shift aktif'**
  String get posNoActiveShift;

  /// No description provided for @posShiftNumber.
  ///
  /// In id, this message translates to:
  /// **'Nomor Shift'**
  String get posShiftNumber;

  /// No description provided for @posOpenedAt.
  ///
  /// In id, this message translates to:
  /// **'Dibuka Pada'**
  String get posOpenedAt;

  /// No description provided for @posOpeningCash.
  ///
  /// In id, this message translates to:
  /// **'Kas Awal'**
  String get posOpeningCash;

  /// No description provided for @posTotalSales.
  ///
  /// In id, this message translates to:
  /// **'Total Penjualan'**
  String get posTotalSales;

  /// No description provided for @posTotalTransactions.
  ///
  /// In id, this message translates to:
  /// **'Total Transaksi'**
  String get posTotalTransactions;

  /// No description provided for @posExpectedCash.
  ///
  /// In id, this message translates to:
  /// **'Kas Seharusnya'**
  String get posExpectedCash;

  /// No description provided for @posShiftRequired.
  ///
  /// In id, this message translates to:
  /// **'Shift Diperlukan'**
  String get posShiftRequired;

  /// No description provided for @posShiftRequiredDesc.
  ///
  /// In id, this message translates to:
  /// **'Anda harus membuka shift sebelum dapat bertransaksi.'**
  String get posShiftRequiredDesc;

  /// No description provided for @posShiftAlreadyOpen.
  ///
  /// In id, this message translates to:
  /// **'Shift Masih Terbuka'**
  String get posShiftAlreadyOpen;

  /// No description provided for @posShiftAlreadyOpenDesc.
  ///
  /// In id, this message translates to:
  /// **'Sudah ada shift terbuka di outlet ini. Lanjutkan shift tersebut, atau tutup dulu sebelum memulai yang baru.'**
  String get posShiftAlreadyOpenDesc;

  /// No description provided for @posShiftAlreadyOpenStaleDesc.
  ///
  /// In id, this message translates to:
  /// **'Shift ini masih terbuka. Periksa dulu, lalu lanjutkan atau tutup shift tersebut.'**
  String get posShiftAlreadyOpenStaleDesc;

  /// No description provided for @posContinueShift.
  ///
  /// In id, this message translates to:
  /// **'Lanjutkan Shift {number}'**
  String posContinueShift(String number);

  /// No description provided for @posShiftHeldByAnother.
  ///
  /// In id, this message translates to:
  /// **'Shift Dipegang Kasir Lain'**
  String get posShiftHeldByAnother;

  /// No description provided for @posShiftHeldByAnotherDesc.
  ///
  /// In id, this message translates to:
  /// **'Shift {number} dibuka oleh {cashier} dan belum ditutup. Minta kasir tersebut menutupnya.'**
  String posShiftHeldByAnotherDesc(String number, String cashier);

  /// No description provided for @posShiftHeldByAnotherNoOverride.
  ///
  /// In id, this message translates to:
  /// **'Minta {cashier} menutup shiftnya, atau atasan yang memiliki izin Override Shift Kasir.'**
  String posShiftHeldByAnotherNoOverride(String cashier);

  /// No description provided for @posOverrideCloseShift.
  ///
  /// In id, this message translates to:
  /// **'Tutup Shift (Override)'**
  String get posOverrideCloseShift;

  /// No description provided for @posOverrideCloseNotice.
  ///
  /// In id, this message translates to:
  /// **'Anda akan menutup shift milik {cashier}. Catatan wajib diisi.'**
  String posOverrideCloseNotice(String cashier);

  /// No description provided for @posOverrideNoteRequired.
  ///
  /// In id, this message translates to:
  /// **'Menutup shift kasir lain wajib disertai catatan alasan'**
  String get posOverrideNoteRequired;

  /// No description provided for @posUnknownCashier.
  ///
  /// In id, this message translates to:
  /// **'Tidak diketahui'**
  String get posUnknownCashier;

  /// No description provided for @posOpenShift.
  ///
  /// In id, this message translates to:
  /// **'Buka Shift'**
  String get posOpenShift;

  /// No description provided for @posOpenShiftSuccess.
  ///
  /// In id, this message translates to:
  /// **'Shift berhasil dibuka'**
  String get posOpenShiftSuccess;

  /// No description provided for @posCloseShift.
  ///
  /// In id, this message translates to:
  /// **'Tutup Shift'**
  String get posCloseShift;

  /// No description provided for @posCloseShiftSuccess.
  ///
  /// In id, this message translates to:
  /// **'Shift berhasil ditutup'**
  String get posCloseShiftSuccess;

  /// No description provided for @posShiftSummary.
  ///
  /// In id, this message translates to:
  /// **'Ringkasan Shift'**
  String get posShiftSummary;

  /// No description provided for @posShiftDetail.
  ///
  /// In id, this message translates to:
  /// **'Detail Shift'**
  String get posShiftDetail;

  /// No description provided for @posShiftOpen.
  ///
  /// In id, this message translates to:
  /// **'Shift Terbuka'**
  String get posShiftOpen;

  /// No description provided for @posShiftClosed.
  ///
  /// In id, this message translates to:
  /// **'Shift Tertutup'**
  String get posShiftClosed;

  /// No description provided for @posClosedAt.
  ///
  /// In id, this message translates to:
  /// **'Ditutup Pada'**
  String get posClosedAt;

  /// No description provided for @posOutlet.
  ///
  /// In id, this message translates to:
  /// **'Outlet'**
  String get posOutlet;

  /// No description provided for @posNotes.
  ///
  /// In id, this message translates to:
  /// **'Catatan'**
  String get posNotes;

  /// No description provided for @posTransactions.
  ///
  /// In id, this message translates to:
  /// **'Transaksi'**
  String get posTransactions;

  /// No description provided for @posEmptyTransactions.
  ///
  /// In id, this message translates to:
  /// **'Belum ada transaksi'**
  String get posEmptyTransactions;

  /// No description provided for @posSalesByMethod.
  ///
  /// In id, this message translates to:
  /// **'Penjualan per Metode'**
  String get posSalesByMethod;

  /// No description provided for @posShiftReportTitle.
  ///
  /// In id, this message translates to:
  /// **'LAPORAN TUTUP SHIFT'**
  String get posShiftReportTitle;

  /// No description provided for @posPrintedAt.
  ///
  /// In id, this message translates to:
  /// **'Dicetak'**
  String get posPrintedAt;

  /// No description provided for @receiptTitle.
  ///
  /// In id, this message translates to:
  /// **'Struk Penjualan'**
  String get receiptTitle;

  /// No description provided for @receiptPrint.
  ///
  /// In id, this message translates to:
  /// **'Cetak struk'**
  String get receiptPrint;

  /// No description provided for @receiptSent.
  ///
  /// In id, this message translates to:
  /// **'Struk terkirim ke printer'**
  String get receiptSent;

  /// No description provided for @receiptLoadFailed.
  ///
  /// In id, this message translates to:
  /// **'Struk belum bisa dimuat. Coba lagi.'**
  String get receiptLoadFailed;

  /// No description provided for @receiptPaymentMethod.
  ///
  /// In id, this message translates to:
  /// **'Metode'**
  String get receiptPaymentMethod;

  /// No description provided for @receiptVoided.
  ///
  /// In id, this message translates to:
  /// **'*** TRANSAKSI DIBATALKAN ***'**
  String get receiptVoided;

  /// No description provided for @billPrint.
  ///
  /// In id, this message translates to:
  /// **'Cetak Tagihan'**
  String get billPrint;

  /// No description provided for @billTitle.
  ///
  /// In id, this message translates to:
  /// **'TAGIHAN - BELUM DIBAYAR'**
  String get billTitle;

  /// No description provided for @billSent.
  ///
  /// In id, this message translates to:
  /// **'Tagihan terkirim ke printer'**
  String get billSent;

  /// No description provided for @posPrintCategoryTicket.
  ///
  /// In id, this message translates to:
  /// **'Cetak {category}'**
  String posPrintCategoryTicket(String category);

  /// No description provided for @posUncategorized.
  ///
  /// In id, this message translates to:
  /// **'Tanpa Kategori'**
  String get posUncategorized;

  /// No description provided for @receiptNoItems.
  ///
  /// In id, this message translates to:
  /// **'Tidak ada rincian barang'**
  String get receiptNoItems;

  /// No description provided for @receiptPaidBy.
  ///
  /// In id, this message translates to:
  /// **'Bayar ({method})'**
  String receiptPaidBy(String method);

  /// No description provided for @posPaymentsByMethod.
  ///
  /// In id, this message translates to:
  /// **'Pembayaran per Metode'**
  String get posPaymentsByMethod;

  /// No description provided for @posTotal.
  ///
  /// In id, this message translates to:
  /// **'Total'**
  String get posTotal;

  /// No description provided for @posDepositSection.
  ///
  /// In id, this message translates to:
  /// **'Setoran'**
  String get posDepositSection;

  /// No description provided for @posCashSalesLabel.
  ///
  /// In id, this message translates to:
  /// **'Pembayaran Tunai'**
  String get posCashSalesLabel;

  /// No description provided for @posTotalDeposit.
  ///
  /// In id, this message translates to:
  /// **'Total Setoran'**
  String get posTotalDeposit;

  /// No description provided for @posNonCashPayments.
  ///
  /// In id, this message translates to:
  /// **'Pembayaran Non Tunai'**
  String get posNonCashPayments;

  /// No description provided for @posNoNonCashPayments.
  ///
  /// In id, this message translates to:
  /// **'Tidak ada pembayaran non tunai di shift ini'**
  String get posNoNonCashPayments;

  /// No description provided for @posProductsSoldTitle.
  ///
  /// In id, this message translates to:
  /// **'Rincian Produk'**
  String get posProductsSoldTitle;

  /// No description provided for @posProductsSoldTotal.
  ///
  /// In id, this message translates to:
  /// **'Total Rincian Produk'**
  String get posProductsSoldTotal;

  /// No description provided for @posCountedCash.
  ///
  /// In id, this message translates to:
  /// **'Kas Dihitung'**
  String get posCountedCash;

  /// No description provided for @posVariance.
  ///
  /// In id, this message translates to:
  /// **'Selisih'**
  String get posVariance;

  /// No description provided for @posVarianceNote.
  ///
  /// In id, this message translates to:
  /// **'Catatan selisih wajib diisi bila ada selisih'**
  String get posVarianceNote;

  /// No description provided for @posVarianceReason.
  ///
  /// In id, this message translates to:
  /// **'Alasan Selisih'**
  String get posVarianceReason;

  /// No description provided for @posShiftNotesPlaceholder.
  ///
  /// In id, this message translates to:
  /// **'Catatan shift...'**
  String get posShiftNotesPlaceholder;

  /// No description provided for @posCashier.
  ///
  /// In id, this message translates to:
  /// **'Kasir'**
  String get posCashier;

  /// No description provided for @posLoading.
  ///
  /// In id, this message translates to:
  /// **'Memuat...'**
  String get posLoading;

  /// No description provided for @posCashMovement.
  ///
  /// In id, this message translates to:
  /// **'Mutasi Kas'**
  String get posCashMovement;

  /// No description provided for @posCashMovements.
  ///
  /// In id, this message translates to:
  /// **'Mutasi Kas Laci'**
  String get posCashMovements;

  /// No description provided for @posNoCashMovements.
  ///
  /// In id, this message translates to:
  /// **'Tidak ada mutasi kas'**
  String get posNoCashMovements;

  /// No description provided for @posCashIn.
  ///
  /// In id, this message translates to:
  /// **'Kas Masuk'**
  String get posCashIn;

  /// No description provided for @posCashOut.
  ///
  /// In id, this message translates to:
  /// **'Kas Keluar'**
  String get posCashOut;

  /// No description provided for @posCashDrop.
  ///
  /// In id, this message translates to:
  /// **'Setor Kas'**
  String get posCashDrop;

  /// No description provided for @posAmount.
  ///
  /// In id, this message translates to:
  /// **'Jumlah'**
  String get posAmount;

  /// No description provided for @posCashInTotal.
  ///
  /// In id, this message translates to:
  /// **'Total Kas Masuk'**
  String get posCashInTotal;

  /// No description provided for @posCashOutTotal.
  ///
  /// In id, this message translates to:
  /// **'Total Kas Keluar'**
  String get posCashOutTotal;

  /// No description provided for @posCashMovementReason.
  ///
  /// In id, this message translates to:
  /// **'Keterangan / Barang yang Dibeli'**
  String get posCashMovementReason;

  /// No description provided for @posCashMovementReasonPlaceholder.
  ///
  /// In id, this message translates to:
  /// **'misal: beli galon air minum'**
  String get posCashMovementReasonPlaceholder;

  /// No description provided for @posCashMovementAccount.
  ///
  /// In id, this message translates to:
  /// **'Akun (opsional)'**
  String get posCashMovementAccount;

  /// No description provided for @posCashMovementAccountRequired.
  ///
  /// In id, this message translates to:
  /// **'Akun'**
  String get posCashMovementAccountRequired;

  /// No description provided for @posCashMovementProduct.
  ///
  /// In id, this message translates to:
  /// **'Barang (opsional)'**
  String get posCashMovementProduct;

  /// No description provided for @posCashMovementSelectProduct.
  ///
  /// In id, this message translates to:
  /// **'-- Pilih Barang --'**
  String get posCashMovementSelectProduct;

  /// No description provided for @posCashMovementNoProduct.
  ///
  /// In id, this message translates to:
  /// **'Barang tidak ditemukan'**
  String get posCashMovementNoProduct;

  /// No description provided for @posCashMovementSuccess.
  ///
  /// In id, this message translates to:
  /// **'Mutasi kas berhasil dicatat'**
  String get posCashMovementSuccess;

  /// No description provided for @posSelectTenderAccount.
  ///
  /// In id, this message translates to:
  /// **'Pilih akun kas/bank'**
  String get posSelectTenderAccount;

  /// No description provided for @posSearchTenderAccount.
  ///
  /// In id, this message translates to:
  /// **'Cari akun...'**
  String get posSearchTenderAccount;

  /// No description provided for @posNoTenderAccount.
  ///
  /// In id, this message translates to:
  /// **'Akun tidak ditemukan'**
  String get posNoTenderAccount;

  /// No description provided for @posSearchProduct.
  ///
  /// In id, this message translates to:
  /// **'Cari produk, SKU, atau barcode...'**
  String get posSearchProduct;

  /// No description provided for @posAllCategories.
  ///
  /// In id, this message translates to:
  /// **'Semua'**
  String get posAllCategories;

  /// No description provided for @posNoProducts.
  ///
  /// In id, this message translates to:
  /// **'Tidak ada produk'**
  String get posNoProducts;

  /// No description provided for @posNoProductsDesc.
  ///
  /// In id, this message translates to:
  /// **'Coba kata kunci lain atau pilih kategori lain'**
  String get posNoProductsDesc;

  /// No description provided for @posCatalogLoadFailed.
  ///
  /// In id, this message translates to:
  /// **'Gagal memuat katalog. Periksa koneksi lalu coba lagi.'**
  String get posCatalogLoadFailed;

  /// No description provided for @posOutOfStock.
  ///
  /// In id, this message translates to:
  /// **'Habis'**
  String get posOutOfStock;

  /// No description provided for @posNotFound.
  ///
  /// In id, this message translates to:
  /// **'Tidak ditemukan'**
  String get posNotFound;

  /// No description provided for @posCart.
  ///
  /// In id, this message translates to:
  /// **'Keranjang'**
  String get posCart;

  /// No description provided for @posItemCount.
  ///
  /// In id, this message translates to:
  /// **'{count} barang'**
  String posItemCount(int count);

  /// No description provided for @posCartEmpty.
  ///
  /// In id, this message translates to:
  /// **'Keranjang kosong'**
  String get posCartEmpty;

  /// No description provided for @posCartEmptyDesc.
  ///
  /// In id, this message translates to:
  /// **'Scan barcode atau cari produk untuk menambah ke keranjang'**
  String get posCartEmptyDesc;

  /// No description provided for @posClearCart.
  ///
  /// In id, this message translates to:
  /// **'Kosongkan'**
  String get posClearCart;

  /// No description provided for @posClearCartConfirm.
  ///
  /// In id, this message translates to:
  /// **'Kosongkan keranjang?'**
  String get posClearCartConfirm;

  /// No description provided for @posClearCartConfirmDesc.
  ///
  /// In id, this message translates to:
  /// **'Semua barang di keranjang akan dihapus.'**
  String get posClearCartConfirmDesc;

  /// No description provided for @posRemoveItem.
  ///
  /// In id, this message translates to:
  /// **'Hapus Item'**
  String get posRemoveItem;

  /// No description provided for @posQty.
  ///
  /// In id, this message translates to:
  /// **'Qty'**
  String get posQty;

  /// No description provided for @posSubtotal.
  ///
  /// In id, this message translates to:
  /// **'Subtotal'**
  String get posSubtotal;

  /// No description provided for @posDiscount.
  ///
  /// In id, this message translates to:
  /// **'Diskon'**
  String get posDiscount;

  /// No description provided for @posDiscountPercent.
  ///
  /// In id, this message translates to:
  /// **'Diskon ({percent}%)'**
  String posDiscountPercent(String percent);

  /// No description provided for @posDiscountAmount.
  ///
  /// In id, this message translates to:
  /// **'Diskon (Rp)'**
  String get posDiscountAmount;

  /// No description provided for @posLineDiscount.
  ///
  /// In id, this message translates to:
  /// **'Diskon Baris'**
  String get posLineDiscount;

  /// No description provided for @posBillDiscount.
  ///
  /// In id, this message translates to:
  /// **'Diskon Nota'**
  String get posBillDiscount;

  /// No description provided for @posTax.
  ///
  /// In id, this message translates to:
  /// **'Pajak'**
  String get posTax;

  /// No description provided for @posGrandTotal.
  ///
  /// In id, this message translates to:
  /// **'Grand Total'**
  String get posGrandTotal;

  /// No description provided for @posViewCart.
  ///
  /// In id, this message translates to:
  /// **'Lihat Keranjang'**
  String get posViewCart;

  /// No description provided for @posTransactionDetail.
  ///
  /// In id, this message translates to:
  /// **'Detail Transaksi'**
  String get posTransactionDetail;

  /// No description provided for @posAddTransactionDetail.
  ///
  /// In id, this message translates to:
  /// **'Tambah detail transaksi'**
  String get posAddTransactionDetail;

  /// No description provided for @posCustomer.
  ///
  /// In id, this message translates to:
  /// **'Pelanggan'**
  String get posCustomer;

  /// No description provided for @posNoCustomer.
  ///
  /// In id, this message translates to:
  /// **'Tanpa Pelanggan'**
  String get posNoCustomer;

  /// No description provided for @posSearchCustomer.
  ///
  /// In id, this message translates to:
  /// **'Cari pelanggan...'**
  String get posSearchCustomer;

  /// No description provided for @posCustomerMemo.
  ///
  /// In id, this message translates to:
  /// **'Catatan Pelanggan'**
  String get posCustomerMemo;

  /// No description provided for @posCustomerMemoPlaceholder.
  ///
  /// In id, this message translates to:
  /// **'misal: Budi, take away'**
  String get posCustomerMemoPlaceholder;

  /// No description provided for @posTableNumber.
  ///
  /// In id, this message translates to:
  /// **'No. Meja'**
  String get posTableNumber;

  /// No description provided for @posTableNumberPlaceholder.
  ///
  /// In id, this message translates to:
  /// **'misal: 12'**
  String get posTableNumberPlaceholder;

  /// No description provided for @posQueueNumber.
  ///
  /// In id, this message translates to:
  /// **'No. Antrian'**
  String get posQueueNumber;

  /// No description provided for @posQueueNumberPlaceholder.
  ///
  /// In id, this message translates to:
  /// **'misal: 45'**
  String get posQueueNumberPlaceholder;

  /// No description provided for @posHoldOrder.
  ///
  /// In id, this message translates to:
  /// **'Tahan'**
  String get posHoldOrder;

  /// No description provided for @posHoldLabel.
  ///
  /// In id, this message translates to:
  /// **'Nama/Keterangan'**
  String get posHoldLabel;

  /// No description provided for @posHoldLabelPlaceholder.
  ///
  /// In id, this message translates to:
  /// **'mis. Bu Sri, meja 4'**
  String get posHoldLabelPlaceholder;

  /// No description provided for @posHoldSuccess.
  ///
  /// In id, this message translates to:
  /// **'Transaksi ditahan'**
  String get posHoldSuccess;

  /// No description provided for @posHeldOrders.
  ///
  /// In id, this message translates to:
  /// **'Transaksi Ditahan'**
  String get posHeldOrders;

  /// No description provided for @posNoHeldOrders.
  ///
  /// In id, this message translates to:
  /// **'Tidak ada transaksi ditahan'**
  String get posNoHeldOrders;

  /// No description provided for @posResumeOrder.
  ///
  /// In id, this message translates to:
  /// **'Lanjutkan'**
  String get posResumeOrder;

  /// No description provided for @posDropOrder.
  ///
  /// In id, this message translates to:
  /// **'Buang'**
  String get posDropOrder;

  /// No description provided for @posPay.
  ///
  /// In id, this message translates to:
  /// **'Bayar'**
  String get posPay;

  /// No description provided for @posPaying.
  ///
  /// In id, this message translates to:
  /// **'Memproses...'**
  String get posPaying;

  /// No description provided for @posPayment.
  ///
  /// In id, this message translates to:
  /// **'Pembayaran'**
  String get posPayment;

  /// No description provided for @posAddTender.
  ///
  /// In id, this message translates to:
  /// **'Tambah Metode'**
  String get posAddTender;

  /// No description provided for @posRemoveTender.
  ///
  /// In id, this message translates to:
  /// **'Hapus metode'**
  String get posRemoveTender;

  /// No description provided for @posTenderMethodCASH.
  ///
  /// In id, this message translates to:
  /// **'Tunai'**
  String get posTenderMethodCASH;

  /// No description provided for @posTenderMethodTRANSFER.
  ///
  /// In id, this message translates to:
  /// **'Transfer'**
  String get posTenderMethodTRANSFER;

  /// No description provided for @posTenderMethodEDC.
  ///
  /// In id, this message translates to:
  /// **'EDC'**
  String get posTenderMethodEDC;

  /// No description provided for @posTenderMethodQRIS.
  ///
  /// In id, this message translates to:
  /// **'QRIS'**
  String get posTenderMethodQRIS;

  /// No description provided for @posTenderMethodKOMPLIMEN.
  ///
  /// In id, this message translates to:
  /// **'Komplimen'**
  String get posTenderMethodKOMPLIMEN;

  /// No description provided for @posTenderMethodGIRO.
  ///
  /// In id, this message translates to:
  /// **'Giro'**
  String get posTenderMethodGIRO;

  /// No description provided for @posTenderAmount.
  ///
  /// In id, this message translates to:
  /// **'Jumlah Pembayaran'**
  String get posTenderAmount;

  /// No description provided for @posTenderReference.
  ///
  /// In id, this message translates to:
  /// **'Memo'**
  String get posTenderReference;

  /// No description provided for @posCashTendered.
  ///
  /// In id, this message translates to:
  /// **'Bayar'**
  String get posCashTendered;

  /// No description provided for @posExactAmount.
  ///
  /// In id, this message translates to:
  /// **'Uang Pas'**
  String get posExactAmount;

  /// No description provided for @posPaidAmount.
  ///
  /// In id, this message translates to:
  /// **'Terbayar'**
  String get posPaidAmount;

  /// No description provided for @posRemaining.
  ///
  /// In id, this message translates to:
  /// **'Sisa'**
  String get posRemaining;

  /// No description provided for @posChangeDue.
  ///
  /// In id, this message translates to:
  /// **'Kembalian'**
  String get posChangeDue;

  /// No description provided for @posConfirmPayment.
  ///
  /// In id, this message translates to:
  /// **'Selesaikan'**
  String get posConfirmPayment;

  /// No description provided for @posTenderOverpaidNonCash.
  ///
  /// In id, this message translates to:
  /// **'Pembayaran non-tunai tidak boleh melebihi total belanja. Kembalian hanya dari tunai.'**
  String get posTenderOverpaidNonCash;

  /// No description provided for @posTenderEmptyCart.
  ///
  /// In id, this message translates to:
  /// **'Keranjang masih kosong'**
  String get posTenderEmptyCart;

  /// No description provided for @posInsufficientCash.
  ///
  /// In id, this message translates to:
  /// **'Pembayaran belum menutup tagihan. Tambahkan kekurangannya.'**
  String get posInsufficientCash;

  /// No description provided for @posPaymentSuccess.
  ///
  /// In id, this message translates to:
  /// **'Pembayaran berhasil'**
  String get posPaymentSuccess;

  /// No description provided for @posChangeTitle.
  ///
  /// In id, this message translates to:
  /// **'Kembalian'**
  String get posChangeTitle;

  /// No description provided for @posNewSale.
  ///
  /// In id, this message translates to:
  /// **'Transaksi Baru'**
  String get posNewSale;

  /// No description provided for @posReceiptNumber.
  ///
  /// In id, this message translates to:
  /// **'No. Transaksi'**
  String get posReceiptNumber;

  /// No description provided for @posReceiptTemporary.
  ///
  /// In id, this message translates to:
  /// **'SEMENTARA'**
  String get posReceiptTemporary;

  /// No description provided for @posReceiptTemporaryCode.
  ///
  /// In id, this message translates to:
  /// **'SEMENTARA - Kode {code}'**
  String posReceiptTemporaryCode(String code);

  /// No description provided for @posQueuedRef.
  ///
  /// In id, this message translates to:
  /// **'Kode'**
  String get posQueuedRef;

  /// No description provided for @posOfflineNotSaved.
  ///
  /// In id, this message translates to:
  /// **'Belum terkirim ke server. Penjualan sudah tersimpan di tablet ini dan akan dikirim otomatis begitu ada koneksi.'**
  String get posOfflineNotSaved;

  /// No description provided for @posCheckoutStorageFailed.
  ///
  /// In id, this message translates to:
  /// **'Penjualan tidak bisa disimpan di tablet ini. Uang belum tercatat — jangan serahkan barang. Coba lagi.'**
  String get posCheckoutStorageFailed;

  /// No description provided for @queueTitle.
  ///
  /// In id, this message translates to:
  /// **'Penjualan tertunda'**
  String get queueTitle;

  /// No description provided for @queueSendNow.
  ///
  /// In id, this message translates to:
  /// **'Kirim sekarang'**
  String get queueSendNow;

  /// No description provided for @queueEmpty.
  ///
  /// In id, this message translates to:
  /// **'Semua penjualan sudah terkirim.'**
  String get queueEmpty;

  /// No description provided for @queueLoadFailed.
  ///
  /// In id, this message translates to:
  /// **'Antrian tidak bisa dibaca. Periksa penyimpanan tablet ini, lalu coba lagi.'**
  String get queueLoadFailed;

  /// No description provided for @queueStatusPending.
  ///
  /// In id, this message translates to:
  /// **'Menunggu'**
  String get queueStatusPending;

  /// No description provided for @queueStatusFailed.
  ///
  /// In id, this message translates to:
  /// **'Gagal'**
  String get queueStatusFailed;

  /// No description provided for @queueRetry.
  ///
  /// In id, this message translates to:
  /// **'Ulangi'**
  String get queueRetry;

  /// No description provided for @queueDiscard.
  ///
  /// In id, this message translates to:
  /// **'Buang'**
  String get queueDiscard;

  /// No description provided for @queueDiscardTitle.
  ///
  /// In id, this message translates to:
  /// **'Buang penjualan ini?'**
  String get queueDiscardTitle;

  /// No description provided for @queueDiscardDesc.
  ///
  /// In id, this message translates to:
  /// **'Barang sudah keluar dari toko. Membuang tanpa mengirim membuat catatan kas berkurang dari uang yang sebenarnya diterima.'**
  String get queueDiscardDesc;

  /// No description provided for @queueOpenDetail.
  ///
  /// In id, this message translates to:
  /// **'Lihat rincian'**
  String get queueOpenDetail;

  /// No description provided for @menuQueueTitle.
  ///
  /// In id, this message translates to:
  /// **'Penjualan tertunda'**
  String get menuQueueTitle;

  /// No description provided for @menuQueueCount.
  ///
  /// In id, this message translates to:
  /// **'{count, plural, other{{count} menunggu dikirim}}'**
  String menuQueueCount(int count);

  /// No description provided for @menuQueueEmpty.
  ///
  /// In id, this message translates to:
  /// **'Semua sudah terkirim.'**
  String get menuQueueEmpty;

  /// No description provided for @posCheckoutRejected.
  ///
  /// In id, this message translates to:
  /// **'Penjualan tidak tercatat'**
  String get posCheckoutRejected;

  /// No description provided for @posPaymentFailed.
  ///
  /// In id, this message translates to:
  /// **'Penjualan belum bisa dikirim. Coba lagi.'**
  String get posPaymentFailed;

  /// No description provided for @tillDetailAdd.
  ///
  /// In id, this message translates to:
  /// **'Tambah detail transaksi'**
  String get tillDetailAdd;

  /// No description provided for @tillDetailCustomer.
  ///
  /// In id, this message translates to:
  /// **'Pelanggan: {name}'**
  String tillDetailCustomer(String name);

  /// No description provided for @tillDetailMemo.
  ///
  /// In id, this message translates to:
  /// **'Catatan: {memo}'**
  String tillDetailMemo(String memo);

  /// No description provided for @tillDetailTable.
  ///
  /// In id, this message translates to:
  /// **'Meja: {number}'**
  String tillDetailTable(String number);

  /// No description provided for @tillDetailQueue.
  ///
  /// In id, this message translates to:
  /// **'Antrian: {number}'**
  String tillDetailQueue(String number);

  /// No description provided for @tillDetailDone.
  ///
  /// In id, this message translates to:
  /// **'Selesai'**
  String get tillDetailDone;

  /// No description provided for @tillDetailSelectCustomer.
  ///
  /// In id, this message translates to:
  /// **'Pilih pelanggan'**
  String get tillDetailSelectCustomer;

  /// No description provided for @tillDetailClearCustomer.
  ///
  /// In id, this message translates to:
  /// **'Hapus pelanggan'**
  String get tillDetailClearCustomer;

  /// No description provided for @tillDetailCustomerNone.
  ///
  /// In id, this message translates to:
  /// **'Tidak ada pelanggan ditemukan.'**
  String get tillDetailCustomerNone;

  /// No description provided for @tillDetailCustomerFailed.
  ///
  /// In id, this message translates to:
  /// **'Belum bisa membaca daftar pelanggan. Periksa koneksi lalu coba lagi.'**
  String get tillDetailCustomerFailed;

  /// No description provided for @tillDetailCreateFailed.
  ///
  /// In id, this message translates to:
  /// **'Pelanggan belum bisa disimpan. Coba lagi.'**
  String get tillDetailCreateFailed;

  /// No description provided for @tillDetailCreateNoAnswer.
  ///
  /// In id, this message translates to:
  /// **'Belum bisa menghubungi server. Periksa koneksi lalu coba lagi.'**
  String get tillDetailCreateNoAnswer;

  /// No description provided for @uiPrevious.
  ///
  /// In id, this message translates to:
  /// **'Sebelumnya'**
  String get uiPrevious;

  /// No description provided for @uiNext.
  ///
  /// In id, this message translates to:
  /// **'Berikutnya'**
  String get uiNext;

  /// No description provided for @menuShiftDetail.
  ///
  /// In id, this message translates to:
  /// **'Detail shift'**
  String get menuShiftDetail;

  /// No description provided for @menuShiftHistory.
  ///
  /// In id, this message translates to:
  /// **'Riwayat shift'**
  String get menuShiftHistory;

  /// No description provided for @shiftHistoryTitle.
  ///
  /// In id, this message translates to:
  /// **'Riwayat Shift'**
  String get shiftHistoryTitle;

  /// No description provided for @shiftHistoryAll.
  ///
  /// In id, this message translates to:
  /// **'Semua'**
  String get shiftHistoryAll;

  /// No description provided for @shiftHistoryEmpty.
  ///
  /// In id, this message translates to:
  /// **'Belum ada shift.'**
  String get shiftHistoryEmpty;

  /// No description provided for @shiftHistoryLoadFailed.
  ///
  /// In id, this message translates to:
  /// **'Riwayat shift belum bisa dimuat. Periksa koneksi, lalu coba lagi.'**
  String get shiftHistoryLoadFailed;

  /// No description provided for @saleDetailTitle.
  ///
  /// In id, this message translates to:
  /// **'Detail penjualan'**
  String get saleDetailTitle;

  /// No description provided for @saleDetailLoadFailed.
  ///
  /// In id, this message translates to:
  /// **'Detail penjualan belum bisa dibaca. Periksa koneksi, lalu coba lagi.'**
  String get saleDetailLoadFailed;

  /// No description provided for @saleDetailVoided.
  ///
  /// In id, this message translates to:
  /// **'Penjualan ini dibatalkan.'**
  String get saleDetailVoided;

  /// No description provided for @saleDetailCashier.
  ///
  /// In id, this message translates to:
  /// **'Kasir'**
  String get saleDetailCashier;

  /// No description provided for @saleDetailNoItems.
  ///
  /// In id, this message translates to:
  /// **'Rincian barang tidak tersedia untuk penjualan ini.'**
  String get saleDetailNoItems;

  /// No description provided for @saleDetailUnknownProduct.
  ///
  /// In id, this message translates to:
  /// **'Barang tidak dikenal'**
  String get saleDetailUnknownProduct;

  /// No description provided for @saleDetailTax.
  ///
  /// In id, this message translates to:
  /// **'Pajak'**
  String get saleDetailTax;

  /// No description provided for @saleDetailPayments.
  ///
  /// In id, this message translates to:
  /// **'Pembayaran'**
  String get saleDetailPayments;

  /// No description provided for @saleDetailTendered.
  ///
  /// In id, this message translates to:
  /// **'Uang diterima'**
  String get saleDetailTendered;

  /// No description provided for @saleDetailNotes.
  ///
  /// In id, this message translates to:
  /// **'Catatan'**
  String get saleDetailNotes;

  /// No description provided for @shiftDetailTitle.
  ///
  /// In id, this message translates to:
  /// **'Detail shift'**
  String get shiftDetailTitle;

  /// No description provided for @shiftDetailOpen.
  ///
  /// In id, this message translates to:
  /// **'Terbuka'**
  String get shiftDetailOpen;

  /// No description provided for @shiftDetailClosed.
  ///
  /// In id, this message translates to:
  /// **'Ditutup'**
  String get shiftDetailClosed;

  /// No description provided for @shiftDetailNone.
  ///
  /// In id, this message translates to:
  /// **'Tidak ada shift yang terbuka. Buka shift dari layar kasir.'**
  String get shiftDetailNone;

  /// No description provided for @shiftDetailHeldDesc.
  ///
  /// In id, this message translates to:
  /// **'Shift {number} dibuka oleh {cashier}. Rinciannya hanya tampil untuk kasir itu, atau atasan dengan izin Override Shift Kasir.'**
  String shiftDetailHeldDesc(String number, String cashier);

  /// No description provided for @shiftDetailLoadFailed.
  ///
  /// In id, this message translates to:
  /// **'Rincian shift belum bisa dibaca. Periksa koneksi, lalu coba lagi.'**
  String get shiftDetailLoadFailed;

  /// No description provided for @shiftDetailClosedAtLabel.
  ///
  /// In id, this message translates to:
  /// **'Ditutup pada'**
  String get shiftDetailClosedAtLabel;

  /// No description provided for @shiftDetailOutletLabel.
  ///
  /// In id, this message translates to:
  /// **'Outlet'**
  String get shiftDetailOutletLabel;

  /// No description provided for @shiftDetailFiguresTitle.
  ///
  /// In id, this message translates to:
  /// **'Hitungan kas'**
  String get shiftDetailFiguresTitle;

  /// No description provided for @shiftDetailTransactions.
  ///
  /// In id, this message translates to:
  /// **'Jumlah transaksi'**
  String get shiftDetailTransactions;

  /// No description provided for @shiftDetailTotalSales.
  ///
  /// In id, this message translates to:
  /// **'Total penjualan'**
  String get shiftDetailTotalSales;

  /// No description provided for @shiftDetailOpeningCash.
  ///
  /// In id, this message translates to:
  /// **'Modal awal'**
  String get shiftDetailOpeningCash;

  /// No description provided for @shiftDetailCashIn.
  ///
  /// In id, this message translates to:
  /// **'Kas masuk'**
  String get shiftDetailCashIn;

  /// No description provided for @shiftDetailCashOut.
  ///
  /// In id, this message translates to:
  /// **'Kas keluar'**
  String get shiftDetailCashOut;

  /// No description provided for @shiftDetailCashDrop.
  ///
  /// In id, this message translates to:
  /// **'Setoran'**
  String get shiftDetailCashDrop;

  /// No description provided for @shiftDetailCashOutAndDrop.
  ///
  /// In id, this message translates to:
  /// **'Kas keluar dan setoran'**
  String get shiftDetailCashOutAndDrop;

  /// No description provided for @shiftDetailExpectedCash.
  ///
  /// In id, this message translates to:
  /// **'Kas yang seharusnya ada'**
  String get shiftDetailExpectedCash;

  /// No description provided for @shiftDetailCountedCash.
  ///
  /// In id, this message translates to:
  /// **'Kas terhitung'**
  String get shiftDetailCountedCash;

  /// No description provided for @shiftDetailVarianceShort.
  ///
  /// In id, this message translates to:
  /// **'Kurang {amount}'**
  String shiftDetailVarianceShort(String amount);

  /// No description provided for @shiftDetailVarianceOver.
  ///
  /// In id, this message translates to:
  /// **'Lebih {amount}'**
  String shiftDetailVarianceOver(String amount);

  /// No description provided for @shiftDetailVarianceNone.
  ///
  /// In id, this message translates to:
  /// **'Pas'**
  String get shiftDetailVarianceNone;

  /// No description provided for @shiftDetailVarianceLabel.
  ///
  /// In id, this message translates to:
  /// **'Selisih'**
  String get shiftDetailVarianceLabel;

  /// No description provided for @shiftDetailByMethodTitle.
  ///
  /// In id, this message translates to:
  /// **'Penjualan per metode'**
  String get shiftDetailByMethodTitle;

  /// No description provided for @shiftDetailNoSales.
  ///
  /// In id, this message translates to:
  /// **'Belum ada penjualan di shift ini.'**
  String get shiftDetailNoSales;

  /// No description provided for @shiftDetailNotes.
  ///
  /// In id, this message translates to:
  /// **'Catatan'**
  String get shiftDetailNotes;

  /// No description provided for @shiftDetailTabFigures.
  ///
  /// In id, this message translates to:
  /// **'Ringkasan'**
  String get shiftDetailTabFigures;

  /// No description provided for @shiftDetailTabSales.
  ///
  /// In id, this message translates to:
  /// **'Transaksi'**
  String get shiftDetailTabSales;

  /// No description provided for @shiftDetailTabMovements.
  ///
  /// In id, this message translates to:
  /// **'Mutasi kas'**
  String get shiftDetailTabMovements;

  /// No description provided for @shiftDetailSaleVoided.
  ///
  /// In id, this message translates to:
  /// **'Dibatalkan'**
  String get shiftDetailSaleVoided;

  /// No description provided for @shiftDetailMoreFailed.
  ///
  /// In id, this message translates to:
  /// **'Belum bisa memuat lebih banyak. Ketuk untuk mencoba lagi.'**
  String get shiftDetailMoreFailed;

  /// No description provided for @shiftDetailNoMovements.
  ///
  /// In id, this message translates to:
  /// **'Belum ada kas masuk atau keluar di shift ini.'**
  String get shiftDetailNoMovements;

  /// No description provided for @closeShiftTitle.
  ///
  /// In id, this message translates to:
  /// **'Tutup shift'**
  String get closeShiftTitle;

  /// No description provided for @closeShiftLoadFailed.
  ///
  /// In id, this message translates to:
  /// **'Menutup shift butuh koneksi ke server. Periksa internet, lalu coba lagi.'**
  String get closeShiftLoadFailed;

  /// No description provided for @closeShiftOverrideNotice.
  ///
  /// In id, this message translates to:
  /// **'Anda menutup shift milik {cashier}. Catatan wajib diisi.'**
  String closeShiftOverrideNotice(String cashier);

  /// No description provided for @closeShiftNotesLabel.
  ///
  /// In id, this message translates to:
  /// **'Catatan'**
  String get closeShiftNotesLabel;

  /// No description provided for @closeShiftNoteNeededVariance.
  ///
  /// In id, this message translates to:
  /// **'Drawer tidak sama dengan hitungan. Tulis alasannya sebelum menutup.'**
  String get closeShiftNoteNeededVariance;

  /// No description provided for @closeShiftNoteNeededOverride.
  ///
  /// In id, this message translates to:
  /// **'Anda bukan pemegang shift ini. Tulis alasan menutupnya sebelum menutup.'**
  String get closeShiftNoteNeededOverride;

  /// No description provided for @closeShiftNoteOptional.
  ///
  /// In id, this message translates to:
  /// **'Boleh dikosongkan'**
  String get closeShiftNoteOptional;

  /// No description provided for @closeShiftButton.
  ///
  /// In id, this message translates to:
  /// **'Tutup shift'**
  String get closeShiftButton;

  /// No description provided for @closeShiftClosing.
  ///
  /// In id, this message translates to:
  /// **'Menutup shift…'**
  String get closeShiftClosing;

  /// No description provided for @closeShiftDone.
  ///
  /// In id, this message translates to:
  /// **'Shift ditutup.'**
  String get closeShiftDone;

  /// No description provided for @closeShiftRefused.
  ///
  /// In id, this message translates to:
  /// **'Shift belum bisa ditutup.'**
  String get closeShiftRefused;

  /// No description provided for @closeShiftUncertain.
  ///
  /// In id, this message translates to:
  /// **'Belum ada jawaban pasti dari server, jadi shift mungkin sudah tertutup. Periksa dulu sebelum mencoba menutup lagi.'**
  String get closeShiftUncertain;

  /// No description provided for @shiftCloseCheckingQueue.
  ///
  /// In id, this message translates to:
  /// **'Memeriksa penjualan yang belum terkirim…'**
  String get shiftCloseCheckingQueue;

  /// No description provided for @shiftCloseBlockedByQueue.
  ///
  /// In id, this message translates to:
  /// **'{count, plural, other{{count} penjualan di outlet ini belum terkirim. Ketuk untuk membuka Penjualan tertunda.}}'**
  String shiftCloseBlockedByQueue(int count);

  /// No description provided for @shiftCloseBlockedByShiftQueue.
  ///
  /// In id, this message translates to:
  /// **'{count, plural, other{{count} penjualan shift ini belum terkirim. Ketuk untuk membuka Penjualan tertunda.}}'**
  String shiftCloseBlockedByShiftQueue(int count);

  /// No description provided for @shiftHistoryOpenShiftsTitle.
  ///
  /// In id, this message translates to:
  /// **'Shift terbuka di outlet ini'**
  String get shiftHistoryOpenShiftsTitle;

  /// No description provided for @shiftHistoryOpenShiftsDesc.
  ///
  /// In id, this message translates to:
  /// **'Semua kasir yang masih memegang shift. Buka satu shift untuk melihat rinciannya atau menutupnya.'**
  String get shiftHistoryOpenShiftsDesc;

  /// No description provided for @shiftHistoryOpenedAt.
  ///
  /// In id, this message translates to:
  /// **'Buka {time}'**
  String shiftHistoryOpenedAt(String time);

  /// No description provided for @shiftHistoryTransactions.
  ///
  /// In id, this message translates to:
  /// **'{count, plural, other{{count} transaksi}}'**
  String shiftHistoryTransactions(int count);

  /// No description provided for @shiftHistoryOpenShiftsTotal.
  ///
  /// In id, this message translates to:
  /// **'{count, plural, other{Gabungan {count} shift}}'**
  String shiftHistoryOpenShiftsTotal(int count);

  /// No description provided for @shiftHistoryOpenShiftRowLabel.
  ///
  /// In id, this message translates to:
  /// **'Buka shift {number} milik {cashier}'**
  String shiftHistoryOpenShiftRowLabel(String number, String cashier);

  /// No description provided for @shiftHistoryCashierAll.
  ///
  /// In id, this message translates to:
  /// **'Semua kasir'**
  String get shiftHistoryCashierAll;

  /// No description provided for @shiftHistoryCashierClear.
  ///
  /// In id, this message translates to:
  /// **'Hapus filter kasir'**
  String get shiftHistoryCashierClear;

  /// No description provided for @shiftHistorySearchCashier.
  ///
  /// In id, this message translates to:
  /// **'Cari kasir...'**
  String get shiftHistorySearchCashier;

  /// No description provided for @shiftHistorySearch.
  ///
  /// In id, this message translates to:
  /// **'Cari nomor shift atau kasir'**
  String get shiftHistorySearch;

  /// No description provided for @shiftHistorySearchClear.
  ///
  /// In id, this message translates to:
  /// **'Hapus pencarian'**
  String get shiftHistorySearchClear;

  /// No description provided for @shiftHistoryDatesAll.
  ///
  /// In id, this message translates to:
  /// **'Semua tanggal'**
  String get shiftHistoryDatesAll;

  /// No description provided for @shiftHistoryDatesClear.
  ///
  /// In id, this message translates to:
  /// **'Hapus filter tanggal'**
  String get shiftHistoryDatesClear;

  /// No description provided for @shiftHistoryNoMatch.
  ///
  /// In id, this message translates to:
  /// **'Tidak ada shift yang cocok dengan pencarian atau filter.'**
  String get shiftHistoryNoMatch;

  /// No description provided for @cashMovementTitle.
  ///
  /// In id, this message translates to:
  /// **'Catat kas masuk atau keluar'**
  String get cashMovementTitle;

  /// No description provided for @cashMovementAmount.
  ///
  /// In id, this message translates to:
  /// **'Jumlah'**
  String get cashMovementAmount;

  /// No description provided for @cashMovementReasonRequired.
  ///
  /// In id, this message translates to:
  /// **'Alasan (wajib)'**
  String get cashMovementReasonRequired;

  /// No description provided for @cashMovementReasonHint.
  ///
  /// In id, this message translates to:
  /// **'Misalnya: beli galon air'**
  String get cashMovementReasonHint;

  /// No description provided for @cashMovementAccount.
  ///
  /// In id, this message translates to:
  /// **'Akun'**
  String get cashMovementAccount;

  /// No description provided for @cashMovementAccountRequired.
  ///
  /// In id, this message translates to:
  /// **'Akun (wajib)'**
  String get cashMovementAccountRequired;

  /// No description provided for @cashMovementAccountNone.
  ///
  /// In id, this message translates to:
  /// **'Pilih akun'**
  String get cashMovementAccountNone;

  /// No description provided for @cashMovementAccountSearch.
  ///
  /// In id, this message translates to:
  /// **'Cari akun'**
  String get cashMovementAccountSearch;

  /// No description provided for @cashMovementAccountEmpty.
  ///
  /// In id, this message translates to:
  /// **'Akun tidak ditemukan.'**
  String get cashMovementAccountEmpty;

  /// No description provided for @cashMovementAccountFailed.
  ///
  /// In id, this message translates to:
  /// **'Akun belum bisa dibaca. Periksa koneksi, lalu coba lagi.'**
  String get cashMovementAccountFailed;

  /// No description provided for @cashMovementSettingsFailed.
  ///
  /// In id, this message translates to:
  /// **'Pengaturan kas belum bisa dibaca, jadi catatan belum bisa disimpan. Periksa koneksi, lalu coba lagi.'**
  String get cashMovementSettingsFailed;

  /// No description provided for @cashMovementDone.
  ///
  /// In id, this message translates to:
  /// **'Kas tercatat.'**
  String get cashMovementDone;

  /// No description provided for @cashMovementRefused.
  ///
  /// In id, this message translates to:
  /// **'Catatan kas belum bisa disimpan.'**
  String get cashMovementRefused;

  /// No description provided for @cashMovementUncertain.
  ///
  /// In id, this message translates to:
  /// **'Belum ada jawaban pasti dari server, jadi catatan ini mungkin sudah tersimpan. Periksa daftar Mutasi kas sebelum mencoba lagi.'**
  String get cashMovementUncertain;

  /// No description provided for @tillHold.
  ///
  /// In id, this message translates to:
  /// **'Tahan'**
  String get tillHold;

  /// No description provided for @tillHoldTitle.
  ///
  /// In id, this message translates to:
  /// **'Tahan keranjang'**
  String get tillHoldTitle;

  /// No description provided for @tillHoldNameLabel.
  ///
  /// In id, this message translates to:
  /// **'Nama (boleh kosong)'**
  String get tillHoldNameLabel;

  /// No description provided for @tillHoldNameHint.
  ///
  /// In id, this message translates to:
  /// **'Misalnya: Meja 4'**
  String get tillHoldNameHint;

  /// No description provided for @tillHoldDone.
  ///
  /// In id, this message translates to:
  /// **'Keranjang ditahan.'**
  String get tillHoldDone;

  /// No description provided for @tillHoldNotStored.
  ///
  /// In id, this message translates to:
  /// **'Keranjang belum bisa disimpan di tablet ini, jadi tidak ditahan. Isinya tetap di layar.'**
  String get tillHoldNotStored;

  /// No description provided for @tillResumeNotStored.
  ///
  /// In id, this message translates to:
  /// **'Keranjang yang sedang tampil belum bisa disimpan, jadi keranjang lain tidak dibuka. Isinya tetap di layar.'**
  String get tillResumeNotStored;

  /// No description provided for @tillHeld.
  ///
  /// In id, this message translates to:
  /// **'Ditahan'**
  String get tillHeld;

  /// No description provided for @tillHeldCount.
  ///
  /// In id, this message translates to:
  /// **'Ditahan ({count})'**
  String tillHeldCount(int count);

  /// No description provided for @heldTitle.
  ///
  /// In id, this message translates to:
  /// **'Keranjang ditahan'**
  String get heldTitle;

  /// No description provided for @heldEmpty.
  ///
  /// In id, this message translates to:
  /// **'Tidak ada keranjang yang ditahan.'**
  String get heldEmpty;

  /// No description provided for @heldResume.
  ///
  /// In id, this message translates to:
  /// **'Lanjutkan'**
  String get heldResume;

  /// No description provided for @heldDrop.
  ///
  /// In id, this message translates to:
  /// **'Buang'**
  String get heldDrop;

  /// No description provided for @heldDropTitle.
  ///
  /// In id, this message translates to:
  /// **'Buang keranjang ini?'**
  String get heldDropTitle;

  /// No description provided for @heldDropDesc.
  ///
  /// In id, this message translates to:
  /// **'Isi keranjang {label} akan hilang dan tidak bisa dikembalikan.'**
  String heldDropDesc(String label);

  /// No description provided for @updateReadyMessage.
  ///
  /// In id, this message translates to:
  /// **'Pembaruan siap. Restart aplikasi untuk menerapkannya.'**
  String get updateReadyMessage;

  /// No description provided for @nativeUpdateReadyMessage.
  ///
  /// In id, this message translates to:
  /// **'Versi baru siap dipasang.'**
  String get nativeUpdateReadyMessage;

  /// No description provided for @nativeUpdateAction.
  ///
  /// In id, this message translates to:
  /// **'Pasang'**
  String get nativeUpdateAction;

  /// No description provided for @shiftLeaveTitle.
  ///
  /// In id, this message translates to:
  /// **'Shift masih aktif'**
  String get shiftLeaveTitle;

  /// No description provided for @shiftLeaveDesc.
  ///
  /// In id, this message translates to:
  /// **'Shift {number} belum ditutup. Anda tetap boleh keluar dari aplikasi, tapi tutup shift di akhir jam kerja agar kas laci cocok dengan laporan.'**
  String shiftLeaveDesc(String number);

  /// No description provided for @shiftLeaveStay.
  ///
  /// In id, this message translates to:
  /// **'Kembali ke kasir'**
  String get shiftLeaveStay;

  /// No description provided for @shiftLeaveConfirm.
  ///
  /// In id, this message translates to:
  /// **'Tetap keluar'**
  String get shiftLeaveConfirm;

  /// No description provided for @menuSignOutShiftOpen.
  ///
  /// In id, this message translates to:
  /// **'Shift {number} belum ditutup. Bila jam kerja Anda sudah selesai, tutup shift dulu agar kas laci cocok dengan laporan.'**
  String menuSignOutShiftOpen(String number);

  /// No description provided for @shiftLeaveExitFailed.
  ///
  /// In id, this message translates to:
  /// **'Aplikasi tidak bisa ditutup. Coba lagi.'**
  String get shiftLeaveExitFailed;

  /// No description provided for @shiftLeaveNoticeBody.
  ///
  /// In id, this message translates to:
  /// **'Shift {number} belum ditutup. Tutup shift di akhir jam kerja agar kas laci cocok dengan laporan.'**
  String shiftLeaveNoticeBody(String number);

  /// No description provided for @quickProductButton.
  ///
  /// In id, this message translates to:
  /// **'Produk Baru'**
  String get quickProductButton;

  /// No description provided for @quickProductAddNamed.
  ///
  /// In id, this message translates to:
  /// **'Tambah produk \"{q}\"'**
  String quickProductAddNamed(String q);

  /// No description provided for @quickProductTitle.
  ///
  /// In id, this message translates to:
  /// **'Tambah Produk dari Kasir'**
  String get quickProductTitle;

  /// No description provided for @quickProductName.
  ///
  /// In id, this message translates to:
  /// **'Nama produk'**
  String get quickProductName;

  /// No description provided for @quickProductNamePh.
  ///
  /// In id, this message translates to:
  /// **'Contoh: Es Teh Manis'**
  String get quickProductNamePh;

  /// No description provided for @quickProductPrice.
  ///
  /// In id, this message translates to:
  /// **'Harga jual'**
  String get quickProductPrice;

  /// No description provided for @quickProductUnit.
  ///
  /// In id, this message translates to:
  /// **'Satuan'**
  String get quickProductUnit;

  /// No description provided for @quickProductUnitPcsNew.
  ///
  /// In id, this message translates to:
  /// **'PCS (dibuat saat disimpan)'**
  String get quickProductUnitPcsNew;

  /// No description provided for @quickProductHint.
  ///
  /// In id, this message translates to:
  /// **'Disimpan sebagai produk tanpa stok. Admin bisa melengkapi kategori, jenis, dan akunnya nanti.'**
  String get quickProductHint;

  /// No description provided for @quickProductSave.
  ///
  /// In id, this message translates to:
  /// **'Simpan & Masukkan Keranjang'**
  String get quickProductSave;

  /// No description provided for @quickProductAdded.
  ///
  /// In id, this message translates to:
  /// **'{name} masuk ke keranjang'**
  String quickProductAdded(String name);

  /// No description provided for @quickProductUnitsFailed.
  ///
  /// In id, this message translates to:
  /// **'Daftar satuan tidak bisa dimuat. Produk tetap bisa disimpan dengan PCS.'**
  String get quickProductUnitsFailed;

  /// No description provided for @quickCustomerTitle.
  ///
  /// In id, this message translates to:
  /// **'Tambah Pelanggan'**
  String get quickCustomerTitle;

  /// No description provided for @quickCustomerAdd.
  ///
  /// In id, this message translates to:
  /// **'Tambah pelanggan'**
  String get quickCustomerAdd;

  /// No description provided for @quickCustomerAddNamed.
  ///
  /// In id, this message translates to:
  /// **'Tambah pelanggan \"{q}\"'**
  String quickCustomerAddNamed(String q);

  /// No description provided for @quickCustomerName.
  ///
  /// In id, this message translates to:
  /// **'Nama pelanggan'**
  String get quickCustomerName;

  /// No description provided for @quickCustomerNamePh.
  ///
  /// In id, this message translates to:
  /// **'Contoh: Budi Santoso'**
  String get quickCustomerNamePh;

  /// No description provided for @quickCustomerPhone.
  ///
  /// In id, this message translates to:
  /// **'Telepon/HP'**
  String get quickCustomerPhone;

  /// No description provided for @quickCustomerPhonePh.
  ///
  /// In id, this message translates to:
  /// **'08123456789'**
  String get quickCustomerPhonePh;

  /// No description provided for @quickCustomerEmail.
  ///
  /// In id, this message translates to:
  /// **'Email'**
  String get quickCustomerEmail;

  /// No description provided for @quickCustomerEmailPh.
  ///
  /// In id, this message translates to:
  /// **'nama@contoh.id'**
  String get quickCustomerEmailPh;

  /// No description provided for @quickCustomerSave.
  ///
  /// In id, this message translates to:
  /// **'Simpan & Pilih Pelanggan'**
  String get quickCustomerSave;

  /// No description provided for @quickNameRequired.
  ///
  /// In id, this message translates to:
  /// **'Nama wajib diisi'**
  String get quickNameRequired;

  /// No description provided for @posNote.
  ///
  /// In id, this message translates to:
  /// **'Catatan'**
  String get posNote;

  /// No description provided for @tillLineNote.
  ///
  /// In id, this message translates to:
  /// **'Catatan menu'**
  String get tillLineNote;

  /// No description provided for @tillLineNoteFor.
  ///
  /// In id, this message translates to:
  /// **'Catatan untuk {name}'**
  String tillLineNoteFor(String name);

  /// No description provided for @tillLineNoteLabel.
  ///
  /// In id, this message translates to:
  /// **'Catatan'**
  String get tillLineNoteLabel;

  /// No description provided for @tillLineNoteHint.
  ///
  /// In id, this message translates to:
  /// **'Contoh: tidak pedas, tanpa es'**
  String get tillLineNoteHint;

  /// No description provided for @tillBillDiscount.
  ///
  /// In id, this message translates to:
  /// **'Diskon Nota'**
  String get tillBillDiscount;

  /// No description provided for @tillBillDiscountMode.
  ///
  /// In id, this message translates to:
  /// **'Jenis diskon nota'**
  String get tillBillDiscountMode;

  /// No description provided for @tillBillDiscountAmount.
  ///
  /// In id, this message translates to:
  /// **'Rp'**
  String get tillBillDiscountAmount;

  /// No description provided for @tillBillDiscountPercent.
  ///
  /// In id, this message translates to:
  /// **'%'**
  String get tillBillDiscountPercent;

  /// No description provided for @tillBillDiscountPercentRow.
  ///
  /// In id, this message translates to:
  /// **'Diskon Nota ({percent}%)'**
  String tillBillDiscountPercentRow(String percent);

  /// No description provided for @tillBillDiscountAdd.
  ///
  /// In id, this message translates to:
  /// **'Tambah'**
  String get tillBillDiscountAdd;

  /// No description provided for @tillBillDiscountEdit.
  ///
  /// In id, this message translates to:
  /// **'Ubah diskon nota'**
  String get tillBillDiscountEdit;

  /// No description provided for @tillMoreActions.
  ///
  /// In id, this message translates to:
  /// **'Lainnya: pecah nota, pindah barang, dan cetak tiket dapur'**
  String get tillMoreActions;

  /// No description provided for @tillMoreActionsShort.
  ///
  /// In id, this message translates to:
  /// **'Lainnya'**
  String get tillMoreActionsShort;

  /// No description provided for @tillLineDiscount.
  ///
  /// In id, this message translates to:
  /// **'Diskon Baris'**
  String get tillLineDiscount;

  /// No description provided for @tillLineDiscountFor.
  ///
  /// In id, this message translates to:
  /// **'Diskon untuk {name}'**
  String tillLineDiscountFor(String name);

  /// No description provided for @tillLineDiscountPercent.
  ///
  /// In id, this message translates to:
  /// **'Diskon (%)'**
  String get tillLineDiscountPercent;

  /// No description provided for @tillLineDiscountAmount.
  ///
  /// In id, this message translates to:
  /// **'Diskon (Rp)'**
  String get tillLineDiscountAmount;

  /// No description provided for @tillLineDiscountValue.
  ///
  /// In id, this message translates to:
  /// **'Diskon: {value}'**
  String tillLineDiscountValue(String value);

  /// No description provided for @tillSplitBill.
  ///
  /// In id, this message translates to:
  /// **'Pecah Nota'**
  String get tillSplitBill;

  /// No description provided for @tillSplitBillTitle.
  ///
  /// In id, this message translates to:
  /// **'Pecah Nota'**
  String get tillSplitBillTitle;

  /// No description provided for @tillSplitBillDesc.
  ///
  /// In id, this message translates to:
  /// **'Pilih menu yang dibayar sekarang. Sisanya tetap di keranjang untuk pembayar berikutnya.'**
  String get tillSplitBillDesc;

  /// No description provided for @tillSplitBillSelectAll.
  ///
  /// In id, this message translates to:
  /// **'Semua'**
  String get tillSplitBillSelectAll;

  /// No description provided for @tillSplitBillSelectAllLabel.
  ///
  /// In id, this message translates to:
  /// **'Pilih semua {name}'**
  String tillSplitBillSelectAllLabel(String name);

  /// No description provided for @tillSplitBillDecrease.
  ///
  /// In id, this message translates to:
  /// **'Kurangi {name}'**
  String tillSplitBillDecrease(String name);

  /// No description provided for @tillSplitBillIncrease.
  ///
  /// In id, this message translates to:
  /// **'Tambah {name}'**
  String tillSplitBillIncrease(String name);

  /// No description provided for @tillSplitBillSubtotal.
  ///
  /// In id, this message translates to:
  /// **'Subtotal bagian ini'**
  String get tillSplitBillSubtotal;

  /// No description provided for @tillSplitBillDiscountShare.
  ///
  /// In id, this message translates to:
  /// **'Bagian diskon nota'**
  String get tillSplitBillDiscountShare;

  /// No description provided for @tillSplitBillTotal.
  ///
  /// In id, this message translates to:
  /// **'Total bagian ini'**
  String get tillSplitBillTotal;

  /// No description provided for @tillSplitBillPay.
  ///
  /// In id, this message translates to:
  /// **'Bayar bagian ini'**
  String get tillSplitBillPay;

  /// No description provided for @tillSplitBillNoneHint.
  ///
  /// In id, this message translates to:
  /// **'Pilih minimal satu menu.'**
  String get tillSplitBillNoneHint;

  /// No description provided for @tillSplitBillAllHint.
  ///
  /// In id, this message translates to:
  /// **'Semua menu terpilih. Itu sama dengan membayar seluruh nota, jadi pakai tombol Bayar.'**
  String get tillSplitBillAllHint;

  /// No description provided for @tillSplitBillPartPaid.
  ///
  /// In id, this message translates to:
  /// **'Bagian ini sudah dibayar. Sisa {count} menu tetap di keranjang.'**
  String tillSplitBillPartPaid(String count);

  /// No description provided for @posContinueRemaining.
  ///
  /// In id, this message translates to:
  /// **'Lanjut ke sisa nota'**
  String get posContinueRemaining;

  /// No description provided for @tillMoveLines.
  ///
  /// In id, this message translates to:
  /// **'Pindah barang'**
  String get tillMoveLines;

  /// No description provided for @tillMoveLinesTitle.
  ///
  /// In id, this message translates to:
  /// **'Pindah barang ke nota lain'**
  String get tillMoveLinesTitle;

  /// No description provided for @tillMoveLinesDesc.
  ///
  /// In id, this message translates to:
  /// **'Pilih barang yang dipindah dari keranjang ini. Diskon nota tidak ikut pindah; diskon per barang ikut sesuai jumlahnya.'**
  String get tillMoveLinesDesc;

  /// No description provided for @tillMoveLinesTarget.
  ///
  /// In id, this message translates to:
  /// **'Pindah ke'**
  String get tillMoveLinesTarget;

  /// No description provided for @tillMoveLinesNewBasket.
  ///
  /// In id, this message translates to:
  /// **'Nota baru'**
  String get tillMoveLinesNewBasket;

  /// No description provided for @tillMoveLinesNewName.
  ///
  /// In id, this message translates to:
  /// **'Nama nota baru'**
  String get tillMoveLinesNewName;

  /// No description provided for @tillMoveLinesNewNameHint.
  ///
  /// In id, this message translates to:
  /// **'Kosongkan untuk memakai jam sekarang'**
  String get tillMoveLinesNewNameHint;

  /// No description provided for @tillMoveLinesNoneHint.
  ///
  /// In id, this message translates to:
  /// **'Pilih minimal satu barang.'**
  String get tillMoveLinesNoneHint;

  /// No description provided for @tillMoveLinesAllHint.
  ///
  /// In id, this message translates to:
  /// **'Semua barang dipindah, jadi keranjang ini kosong.'**
  String get tillMoveLinesAllHint;

  /// No description provided for @tillMoveLinesConfirm.
  ///
  /// In id, this message translates to:
  /// **'Pindahkan'**
  String get tillMoveLinesConfirm;

  /// No description provided for @tillMoveLinesDone.
  ///
  /// In id, this message translates to:
  /// **'{count} barang dipindah ke nota \"{label}\".'**
  String tillMoveLinesDone(String count, String label);

  /// No description provided for @tillMoveLinesTargetMissing.
  ///
  /// In id, this message translates to:
  /// **'Nota tujuan sudah tidak ada di daftar ditahan, jadi tidak ada barang yang dipindah.'**
  String get tillMoveLinesTargetMissing;

  /// No description provided for @tillMoveLinesNotStored.
  ///
  /// In id, this message translates to:
  /// **'Barang belum bisa dipindah karena tablet gagal menyimpan. Isi keranjang tidak berubah.'**
  String get tillMoveLinesNotStored;

  /// No description provided for @heldMerge.
  ///
  /// In id, this message translates to:
  /// **'Gabungkan'**
  String get heldMerge;

  /// No description provided for @heldMergeConfirm.
  ///
  /// In id, this message translates to:
  /// **'Gabungkan nota'**
  String get heldMergeConfirm;

  /// No description provided for @heldMergeNeedsCart.
  ///
  /// In id, this message translates to:
  /// **'Gabungkan aktif setelah keranjang berisi barang. Untuk membuka nota, pakai Lanjutkan.'**
  String get heldMergeNeedsCart;

  /// No description provided for @heldMergeTitle.
  ///
  /// In id, this message translates to:
  /// **'Gabungkan nota ke keranjang ini?'**
  String get heldMergeTitle;

  /// No description provided for @heldMergeDesc.
  ///
  /// In id, this message translates to:
  /// **'Semua barang di nota \"{label}\" dipindah ke keranjang ini. Nota \"{label}\" lalu dihapus dari daftar ditahan.'**
  String heldMergeDesc(String label);

  /// No description provided for @heldMergeDropsDiscount.
  ///
  /// In id, this message translates to:
  /// **'Diskon nota \"{label}\" sebesar {discount} tidak ikut. Yang dipakai tetap diskon keranjang ini.'**
  String heldMergeDropsDiscount(String label, String discount);

  /// No description provided for @heldMergeDropsCustomer.
  ///
  /// In id, this message translates to:
  /// **'Pelanggan nota \"{label}\" berbeda dengan pelanggan keranjang ini, jadi pelanggan nota itu tidak dipakai.'**
  String heldMergeDropsCustomer(String label);

  /// No description provided for @tillMergeDone.
  ///
  /// In id, this message translates to:
  /// **'Nota \"{label}\" sudah digabung ke keranjang ini.'**
  String tillMergeDone(String label);

  /// No description provided for @tillMergeGone.
  ///
  /// In id, this message translates to:
  /// **'Nota \"{label}\" sudah tidak ada di daftar ditahan, jadi tidak ada yang digabung.'**
  String tillMergeGone(String label);

  /// No description provided for @tillMergeNotStored.
  ///
  /// In id, this message translates to:
  /// **'Nota belum bisa digabung karena tablet gagal menyimpan. Keranjang dan nota tahan tidak berubah.'**
  String get tillMergeNotStored;

  /// No description provided for @receiptTaxIncludedNote.
  ///
  /// In id, this message translates to:
  /// **'Termasuk PPN'**
  String get receiptTaxIncludedNote;

  /// No description provided for @receiptDiscountDetail.
  ///
  /// In id, this message translates to:
  /// **'Diskon ({detail})'**
  String receiptDiscountDetail(String detail);

  /// No description provided for @receiptInitialDiscountCustomer.
  ///
  /// In id, this message translates to:
  /// **'Diskon pelanggan {value}'**
  String receiptInitialDiscountCustomer(String value);

  /// No description provided for @receiptInitialDiscountProduct.
  ///
  /// In id, this message translates to:
  /// **'Diskon barang {value}'**
  String receiptInitialDiscountProduct(String value);

  /// No description provided for @receiptInitialDiscountCategory.
  ///
  /// In id, this message translates to:
  /// **'Diskon {category} {value}'**
  String receiptInitialDiscountCategory(String category, String value);

  /// No description provided for @tillTotalsDetail.
  ///
  /// In id, this message translates to:
  /// **'Rincian'**
  String get tillTotalsDetail;

  /// No description provided for @tillTotalsSummaryOpen.
  ///
  /// In id, this message translates to:
  /// **'Lihat rincian total'**
  String get tillTotalsSummaryOpen;

  /// No description provided for @tillBillDiscountTooLarge.
  ///
  /// In id, this message translates to:
  /// **'Diskon nota harus lebih kecil dari total belanja {total}. Untuk memberi gratis, simpan tanpa diskon ini lalu bayar dengan Komplimen.'**
  String tillBillDiscountTooLarge(String total);

  /// No description provided for @tillBillDiscountRemove.
  ///
  /// In id, this message translates to:
  /// **'Hapus diskon'**
  String get tillBillDiscountRemove;

  /// No description provided for @tillBillDiscountPreview.
  ///
  /// In id, this message translates to:
  /// **'Potongan'**
  String get tillBillDiscountPreview;

  /// No description provided for @tillBillDiscountAllExclusive.
  ///
  /// In id, this message translates to:
  /// **'Semua barang sudah kena promo yang tidak bisa digabung, jadi nota ini tidak bisa diberi diskon tambahan.'**
  String get tillBillDiscountAllExclusive;

  /// No description provided for @tillBillDiscountPromoLocked.
  ///
  /// In id, this message translates to:
  /// **'Sudah kena promo {name}, jadi nota ini tidak bisa diberi diskon tambahan.'**
  String tillBillDiscountPromoLocked(String name);

  /// No description provided for @tillBillDiscountCapped.
  ///
  /// In id, this message translates to:
  /// **'Diskon nota paling besar {amount}, karena barang lain sudah kena promo yang tidak bisa digabung.'**
  String tillBillDiscountCapped(String amount);

  /// No description provided for @tillPromoShort.
  ///
  /// In id, this message translates to:
  /// **'Promo'**
  String get tillPromoShort;

  /// No description provided for @tillPromoTransaction.
  ///
  /// In id, this message translates to:
  /// **'Promo Transaksi'**
  String get tillPromoTransaction;

  /// No description provided for @tillPromoTransactionDesc.
  ///
  /// In id, this message translates to:
  /// **'Promo yang dipakai bila syaratnya terpenuhi. Periksa syaratnya dulu, lalu pilih Gunakan.'**
  String get tillPromoTransactionDesc;

  /// No description provided for @tillPromoUse.
  ///
  /// In id, this message translates to:
  /// **'Gunakan'**
  String get tillPromoUse;

  /// No description provided for @tillPromoCancel.
  ///
  /// In id, this message translates to:
  /// **'Batalkan'**
  String get tillPromoCancel;

  /// No description provided for @tillPromoApplied.
  ///
  /// In id, this message translates to:
  /// **'Dipakai · {amount}'**
  String tillPromoApplied(String amount);

  /// No description provided for @tillPromoExclusiveLocked.
  ///
  /// In id, this message translates to:
  /// **'Sudah kena promo {name}, jadi barang ini tidak bisa diberi diskon tambahan.'**
  String tillPromoExclusiveLocked(String name);

  /// No description provided for @tillPromoTransactionAvailable.
  ///
  /// In id, this message translates to:
  /// **'Promo Transaksi, ada promo yang bisa dipakai'**
  String get tillPromoTransactionAvailable;

  /// No description provided for @tillPromoTransactionInUse.
  ///
  /// In id, this message translates to:
  /// **'Promo Transaksi, ada promo terpasang'**
  String get tillPromoTransactionInUse;

  /// No description provided for @tillPromoTransactionInUseAvailable.
  ///
  /// In id, this message translates to:
  /// **'Promo Transaksi, ada promo terpasang dan ada promo lain yang bisa dipakai'**
  String get tillPromoTransactionInUseAvailable;

  /// No description provided for @tillLineDiscountPromoAvailable.
  ///
  /// In id, this message translates to:
  /// **'Diskon Baris, ada promo untuk barang ini'**
  String get tillLineDiscountPromoAvailable;

  /// No description provided for @tillLineDiscountInUse.
  ///
  /// In id, this message translates to:
  /// **'Diskon Baris, sudah ada diskon'**
  String get tillLineDiscountInUse;

  /// No description provided for @tillLineDiscountInUsePromoAvailable.
  ///
  /// In id, this message translates to:
  /// **'Diskon Baris, sudah ada diskon dan ada promo lain untuk barang ini'**
  String get tillLineDiscountInUsePromoAvailable;

  /// No description provided for @tillLineNoteFilled.
  ///
  /// In id, this message translates to:
  /// **'Catatan baris, sudah diisi'**
  String get tillLineNoteFilled;

  /// No description provided for @tillPromoReasonMinQty.
  ///
  /// In id, this message translates to:
  /// **'Beli minimal {need} {item} (baru {have})'**
  String tillPromoReasonMinQty(String need, String item, String have);

  /// No description provided for @tillPromoReasonItems.
  ///
  /// In id, this message translates to:
  /// **'barang promo ini'**
  String get tillPromoReasonItems;

  /// No description provided for @tillPromoReasonMinAmount.
  ///
  /// In id, this message translates to:
  /// **'Belanja minimal {need} (baru {have})'**
  String tillPromoReasonMinAmount(String need, String have);

  /// No description provided for @tillPromoReasonNotCombinable.
  ///
  /// In id, this message translates to:
  /// **'Barang ini sudah kena promo {name}, jadi promo ini tidak bisa ditambahkan'**
  String tillPromoReasonNotCombinable(String name);

  /// No description provided for @tillPromoReasonNotCombinableBill.
  ///
  /// In id, this message translates to:
  /// **'Nota ini sudah kena promo {name}, jadi promo ini tidak bisa ditambahkan'**
  String tillPromoReasonNotCombinableBill(String name);

  /// No description provided for @tillPromoReasonAllNotCombinable.
  ///
  /// In id, this message translates to:
  /// **'Semua barang sudah kena promo yang tidak bisa digabung, jadi promo ini tidak bisa ditambahkan'**
  String get tillPromoReasonAllNotCombinable;

  /// No description provided for @tillPromoReasonOtherLine.
  ///
  /// In id, this message translates to:
  /// **'Diskonnya diberikan ke barang lain yang lebih murah di keranjang'**
  String get tillPromoReasonOtherLine;

  /// No description provided for @tillPromoReasonNotApplied.
  ///
  /// In id, this message translates to:
  /// **'Belum bisa dipakai di keranjang ini'**
  String get tillPromoReasonNotApplied;

  /// No description provided for @tillInitialDiscountChange.
  ///
  /// In id, this message translates to:
  /// **'Ubah'**
  String get tillInitialDiscountChange;

  /// No description provided for @tillInitialDiscountChangeTitle.
  ///
  /// In id, this message translates to:
  /// **'Ubah diskon awal'**
  String get tillInitialDiscountChangeTitle;

  /// No description provided for @tillInitialDiscountChangeDesc.
  ///
  /// In id, this message translates to:
  /// **'Diskon awal baru untuk {name}. Perubahan dicatat di riwayat penjualan.'**
  String tillInitialDiscountChangeDesc(String name);

  /// No description provided for @serialKindUnique.
  ///
  /// In id, this message translates to:
  /// **'IMEI'**
  String get serialKindUnique;

  /// No description provided for @serialKindBatch.
  ///
  /// In id, this message translates to:
  /// **'nomor produksi'**
  String get serialKindBatch;

  /// No description provided for @serialLineUnique.
  ///
  /// In id, this message translates to:
  /// **'IMEI: {numbers}'**
  String serialLineUnique(String numbers);

  /// No description provided for @serialLineBatch.
  ///
  /// In id, this message translates to:
  /// **'No. Produksi: {numbers}'**
  String serialLineBatch(String numbers);

  /// No description provided for @serialLineMore.
  ///
  /// In id, this message translates to:
  /// **'+{count} lainnya'**
  String serialLineMore(String count);

  /// No description provided for @serialLineEmpty.
  ///
  /// In id, this message translates to:
  /// **'Isi {kind}'**
  String serialLineEmpty(String kind);

  /// No description provided for @serialLineMissing.
  ///
  /// In id, this message translates to:
  /// **'kurang {count}'**
  String serialLineMissing(String count);

  /// No description provided for @serialLineOpen.
  ///
  /// In id, this message translates to:
  /// **'Isi {kind} {product}, terisi {filled} dari {quantity}'**
  String serialLineOpen(
    String kind,
    String product,
    String filled,
    String quantity,
  );

  /// No description provided for @serialStepperLocked.
  ///
  /// In id, this message translates to:
  /// **'Jumlah {product} mengikuti IMEI-nya. Tambah dengan memindai IMEI atau mengetuk barangnya, kurangi dengan menghapus IMEI-nya.'**
  String serialStepperLocked(String product);

  /// No description provided for @serialPayMissing.
  ///
  /// In id, this message translates to:
  /// **'Lengkapi {kind} {product} ({filled} dari {quantity}).'**
  String serialPayMissing(
    String kind,
    String product,
    String filled,
    String quantity,
  );

  /// No description provided for @serialPayExceeds.
  ///
  /// In id, this message translates to:
  /// **'{product} punya {filled} nomor untuk {quantity} barang. Hapus nomor yang berlebih.'**
  String serialPayExceeds(String product, String filled, String quantity);

  /// No description provided for @serialNotAvailable.
  ///
  /// In id, this message translates to:
  /// **'Nomor {number} tidak ada di stok outlet ini, atau sudah dipakai di keranjang atau transaksi ditahan. Pilih nomor lain.'**
  String serialNotAvailable(String number);

  /// No description provided for @serialUnseen.
  ///
  /// In id, this message translates to:
  /// **'Belum terlihat di stok perangkat'**
  String get serialUnseen;

  /// No description provided for @serialDuplicateCart.
  ///
  /// In id, this message translates to:
  /// **'Nomor {number} sudah ada di keranjang ini.'**
  String serialDuplicateCart(String number);

  /// No description provided for @serialDuplicateHeld.
  ///
  /// In id, this message translates to:
  /// **'Nomor {number} sudah dipakai di transaksi yang ditahan. Lanjutkan transaksi itu, atau hapus nomornya dari sana dulu.'**
  String serialDuplicateHeld(String number);

  /// No description provided for @serialCountExceeds.
  ///
  /// In id, this message translates to:
  /// **'Nomor {number} melebihi jumlah barang di baris ini.'**
  String serialCountExceeds(String number);

  /// No description provided for @serialScanNoProduct.
  ///
  /// In id, this message translates to:
  /// **'Nomor {number} milik barang yang belum dimuat di perangkat ini. Cari barangnya dulu di katalog, lalu pindai lagi.'**
  String serialScanNoProduct(String number);

  /// No description provided for @serialAutofillShort.
  ///
  /// In id, this message translates to:
  /// **'Stok nomor produksi {product} di perangkat hanya cukup untuk {filled} dari {quantity}. Isi sisanya di dialog nomor.'**
  String serialAutofillShort(String product, String filled, String quantity);

  /// No description provided for @mergeSerialConflict.
  ///
  /// In id, this message translates to:
  /// **'Tidak bisa digabung: IMEI {numbers} ada di kedua transaksi. Hapus IMEI itu dari salah satunya dulu.'**
  String mergeSerialConflict(String numbers);

  /// No description provided for @moveSerialConflict.
  ///
  /// In id, this message translates to:
  /// **'Tidak bisa dipindah: IMEI {numbers} sudah ada di {name}.'**
  String moveSerialConflict(String numbers, String name);

  /// No description provided for @splitSerialPick.
  ///
  /// In id, this message translates to:
  /// **'IMEI yang ikut dibayar'**
  String get splitSerialPick;

  /// No description provided for @moveSerialPick.
  ///
  /// In id, this message translates to:
  /// **'IMEI yang ikut dipindah'**
  String get moveSerialPick;

  /// No description provided for @receiptSerial.
  ///
  /// In id, this message translates to:
  /// **'SN'**
  String get receiptSerial;

  /// No description provided for @receiptBatch.
  ///
  /// In id, this message translates to:
  /// **'No. Produksi'**
  String get receiptBatch;

  /// No description provided for @receiptExpiry.
  ///
  /// In id, this message translates to:
  /// **'ED'**
  String get receiptExpiry;

  /// No description provided for @receiptComponent.
  ///
  /// In id, this message translates to:
  /// **'Komponen'**
  String get receiptComponent;

  /// No description provided for @serialComponentTitle.
  ///
  /// In id, this message translates to:
  /// **'Komponen: {component} ({bundle})'**
  String serialComponentTitle(String component, String bundle);

  /// No description provided for @serialComponentLine.
  ///
  /// In id, this message translates to:
  /// **'{component}: {text}'**
  String serialComponentLine(String component, String text);

  /// No description provided for @serialBundleRecipeUnknown.
  ///
  /// In id, this message translates to:
  /// **'Komponen {bundle} belum bisa dibaca. Nomornya diisi nanti lewat Pengisian Nomor Seri di backoffice.'**
  String serialBundleRecipeUnknown(String bundle);

  /// No description provided for @serialWarnedStatus.
  ///
  /// In id, this message translates to:
  /// **'Terkirim, ada nomor yang dilepas'**
  String get serialWarnedStatus;

  /// No description provided for @serialWarnedSale.
  ///
  /// In id, this message translates to:
  /// **'Penjualan {number}'**
  String serialWarnedSale(String number);

  /// No description provided for @serialWarningRow.
  ///
  /// In id, this message translates to:
  /// **'{product}: nomor {number} dilepas, {reason}.'**
  String serialWarningRow(String product, String number, String reason);

  /// No description provided for @serialWarningLine.
  ///
  /// In id, this message translates to:
  /// **'Baris {line}'**
  String serialWarningLine(String line);

  /// No description provided for @serialReasonNotAvailable.
  ///
  /// In id, this message translates to:
  /// **'tidak ada di stok gudang outlet'**
  String get serialReasonNotAvailable;

  /// No description provided for @serialReasonFeatureOff.
  ///
  /// In id, this message translates to:
  /// **'add-on Nomor Seri/Produksi tidak aktif'**
  String get serialReasonFeatureOff;

  /// No description provided for @serialReasonDuplicate.
  ///
  /// In id, this message translates to:
  /// **'tertulis dua kali di penjualan ini'**
  String get serialReasonDuplicate;

  /// No description provided for @serialReasonOther.
  ///
  /// In id, this message translates to:
  /// **'tidak bisa dicatat'**
  String get serialReasonOther;

  /// No description provided for @serialWarnedHint.
  ///
  /// In id, this message translates to:
  /// **'Penjualan sudah tercatat tanpa nomor ini. Lengkapi nomornya lewat Pengisian Nomor Seri di backoffice.'**
  String get serialWarnedHint;

  /// No description provided for @serialWarnedDismiss.
  ///
  /// In id, this message translates to:
  /// **'Tutup catatan penjualan {number}'**
  String serialWarnedDismiss(String number);

  /// No description provided for @serialWarnedBadge.
  ///
  /// In id, this message translates to:
  /// **'Nomor belum lengkap'**
  String get serialWarnedBadge;

  /// No description provided for @serialWarnedTitle.
  ///
  /// In id, this message translates to:
  /// **'Nomor yang dilepas saat penjualan dikirim'**
  String get serialWarnedTitle;

  /// No description provided for @serialDialogTitle.
  ///
  /// In id, this message translates to:
  /// **'No. Seri/Produksi: {product}'**
  String serialDialogTitle(String product);

  /// No description provided for @serialCounter.
  ///
  /// In id, this message translates to:
  /// **'Terisi {filled} dari {quantity}'**
  String serialCounter(String filled, String quantity);

  /// No description provided for @serialNumberHint.
  ///
  /// In id, this message translates to:
  /// **'Ketik atau pindai nomor, lalu tekan Enter'**
  String get serialNumberHint;

  /// No description provided for @serialAdd.
  ///
  /// In id, this message translates to:
  /// **'Tambah'**
  String get serialAdd;

  /// No description provided for @serialQuantity.
  ///
  /// In id, this message translates to:
  /// **'Kuantitas'**
  String get serialQuantity;

  /// No description provided for @serialRemove.
  ///
  /// In id, this message translates to:
  /// **'Hapus nomor {number}'**
  String serialRemove(String number);

  /// No description provided for @serialEmpty.
  ///
  /// In id, this message translates to:
  /// **'Belum ada nomor di baris ini.'**
  String get serialEmpty;

  /// No description provided for @serialSave.
  ///
  /// In id, this message translates to:
  /// **'Simpan'**
  String get serialSave;

  /// No description provided for @serialCancel.
  ///
  /// In id, this message translates to:
  /// **'Batal'**
  String get serialCancel;

  /// No description provided for @serialAutofill.
  ///
  /// In id, this message translates to:
  /// **'Isi otomatis'**
  String get serialAutofill;

  /// No description provided for @serialPick.
  ///
  /// In id, this message translates to:
  /// **'Pilih nomor dari gudang'**
  String get serialPick;

  /// No description provided for @serialSearchPlaceholder.
  ///
  /// In id, this message translates to:
  /// **'Cari nomor...'**
  String get serialSearchPlaceholder;

  /// No description provided for @serialSearchEmpty.
  ///
  /// In id, this message translates to:
  /// **'Tidak ada nomor yang cocok di gudang ini.'**
  String get serialSearchEmpty;

  /// No description provided for @serialAvailable.
  ///
  /// In id, this message translates to:
  /// **'Sisa {quantity}'**
  String serialAvailable(String quantity);

  /// No description provided for @serialExpired.
  ///
  /// In id, this message translates to:
  /// **'Kedaluwarsa'**
  String get serialExpired;

  /// No description provided for @serialZeroQuantity.
  ///
  /// In id, this message translates to:
  /// **'Kuantitas nomor {number} masih 0. Isi jumlahnya, atau hapus nomornya.'**
  String serialZeroQuantity(String number);

  /// No description provided for @tillRefresh.
  ///
  /// In id, this message translates to:
  /// **'Perbarui data'**
  String get tillRefresh;

  /// No description provided for @tillRefreshFailed.
  ///
  /// In id, this message translates to:
  /// **'Belum bisa memperbarui {parts}. Kasir tetap memakai data terakhir; coba lagi saat koneksi kembali.'**
  String tillRefreshFailed(String parts);

  /// No description provided for @tillRefreshPartProducts.
  ///
  /// In id, this message translates to:
  /// **'produk'**
  String get tillRefreshPartProducts;

  /// No description provided for @tillRefreshPartStock.
  ///
  /// In id, this message translates to:
  /// **'stok'**
  String get tillRefreshPartStock;

  /// No description provided for @tillRefreshPartPricing.
  ///
  /// In id, this message translates to:
  /// **'promo dan harga khusus'**
  String get tillRefreshPartPricing;

  /// No description provided for @tillRefreshPartCustomers.
  ///
  /// In id, this message translates to:
  /// **'pelanggan'**
  String get tillRefreshPartCustomers;

  /// No description provided for @tillRefreshPartSettings.
  ///
  /// In id, this message translates to:
  /// **'pengaturan kasir'**
  String get tillRefreshPartSettings;

  /// No description provided for @tillRefreshPartMenuOptions.
  ///
  /// In id, this message translates to:
  /// **'pilihan add-on'**
  String get tillRefreshPartMenuOptions;

  /// No description provided for @tillRefreshPartSerials.
  ///
  /// In id, this message translates to:
  /// **'nomor seri'**
  String get tillRefreshPartSerials;

  /// No description provided for @tillRefreshPartPermissions.
  ///
  /// In id, this message translates to:
  /// **'izin kasir'**
  String get tillRefreshPartPermissions;

  /// No description provided for @tillRefreshPartPaymentMethods.
  ///
  /// In id, this message translates to:
  /// **'metode pembayaran'**
  String get tillRefreshPartPaymentMethods;

  /// No description provided for @tillRefreshPartSales.
  ///
  /// In id, this message translates to:
  /// **'sales'**
  String get tillRefreshPartSales;

  /// No description provided for @tillRefreshPartProfile.
  ///
  /// In id, this message translates to:
  /// **'profil'**
  String get tillRefreshPartProfile;

  /// No description provided for @tillPricingStale.
  ///
  /// In id, this message translates to:
  /// **'Promo dan harga khusus belum bisa diperbarui. Kasir memakai daftar terakhir yang tersimpan.'**
  String get tillPricingStale;

  /// No description provided for @tillStatusCopy.
  ///
  /// In id, this message translates to:
  /// **'Data terakhir diperbarui {time}'**
  String tillStatusCopy(String time);

  /// No description provided for @tillStatusOfflineShift.
  ///
  /// In id, this message translates to:
  /// **'Offline, memakai shift terakhir ({time})'**
  String tillStatusOfflineShift(String time);

  /// No description provided for @shiftEndedElsewhere.
  ///
  /// In id, this message translates to:
  /// **'Shift yang Anda pakai sudah ditutup di perangkat lain. Penjualan yang tersimpan di tablet ini tetap akan dikirim.'**
  String get shiftEndedElsewhere;

  /// No description provided for @shiftEndedElsewhereCartHeld.
  ///
  /// In id, this message translates to:
  /// **'Shift yang Anda pakai sudah ditutup di perangkat lain. Keranjang yang belum dibayar disimpan sebagai pesanan tertahan: buka lagi lewat tombol Ditahan setelah shift dibuka. Penjualan yang tersimpan di tablet ini tetap akan dikirim.'**
  String get shiftEndedElsewhereCartHeld;

  /// No description provided for @shiftEndedElsewhereCartNotStored.
  ///
  /// In id, this message translates to:
  /// **'Shift yang Anda pakai sudah ditutup di perangkat lain. Keranjang yang belum dibayar tidak bisa disimpan di tablet ini, jadi barangnya perlu dimasukkan lagi setelah shift dibuka. Penjualan yang tersimpan di tablet ini tetap akan dikirim.'**
  String get shiftEndedElsewhereCartNotStored;

  /// No description provided for @tillDetailSalesChannel.
  ///
  /// In id, this message translates to:
  /// **'Saluran Penjualan'**
  String get tillDetailSalesChannel;

  /// No description provided for @tillDetailSalesChannelLocked.
  ///
  /// In id, this message translates to:
  /// **'Mengganti saluran butuh izin Ganti Saluran Penjualan di Kasir. Minta pemilik toko memberikan izin itu.'**
  String get tillDetailSalesChannelLocked;

  /// No description provided for @tillSalesChannelMark.
  ///
  /// In id, this message translates to:
  /// **'Saluran penjualan: {name}'**
  String tillSalesChannelMark(String name);

  /// No description provided for @tillGridBasePrice.
  ///
  /// In id, this message translates to:
  /// **'Harga jual'**
  String get tillGridBasePrice;

  /// No description provided for @tillGridPriceFrom.
  ///
  /// In id, this message translates to:
  /// **'mulai'**
  String get tillGridPriceFrom;

  /// No description provided for @tillProductViewGrid.
  ///
  /// In id, this message translates to:
  /// **'Tampilan kotak'**
  String get tillProductViewGrid;

  /// No description provided for @tillProductViewList.
  ///
  /// In id, this message translates to:
  /// **'Tampilan daftar'**
  String get tillProductViewList;

  /// No description provided for @quickProductNameRequired.
  ///
  /// In id, this message translates to:
  /// **'Nama produk (wajib)'**
  String get quickProductNameRequired;

  /// No description provided for @quickCustomerNameRequired.
  ///
  /// In id, this message translates to:
  /// **'Nama pelanggan (wajib)'**
  String get quickCustomerNameRequired;

  /// No description provided for @cashMovementAmountRequired.
  ///
  /// In id, this message translates to:
  /// **'Jumlah (wajib)'**
  String get cashMovementAmountRequired;

  /// No description provided for @cashMovementAmountMissing.
  ///
  /// In id, this message translates to:
  /// **'Isi jumlah yang lebih dari nol.'**
  String get cashMovementAmountMissing;

  /// No description provided for @cashMovementReasonMissing.
  ///
  /// In id, this message translates to:
  /// **'Tulis untuk apa uang ini.'**
  String get cashMovementReasonMissing;

  /// No description provided for @cashMovementAccountMissing.
  ///
  /// In id, this message translates to:
  /// **'Pilih akun di sisi lain mutasi ini.'**
  String get cashMovementAccountMissing;

  /// No description provided for @closeShiftNotesLabelRequired.
  ///
  /// In id, this message translates to:
  /// **'Catatan (wajib)'**
  String get closeShiftNotesLabelRequired;

  /// No description provided for @pairingCodeLabelRequired.
  ///
  /// In id, this message translates to:
  /// **'Kode pairing (wajib)'**
  String get pairingCodeLabelRequired;

  /// No description provided for @salesPerson.
  ///
  /// In id, this message translates to:
  /// **'Sales'**
  String get salesPerson;

  /// No description provided for @noSalesPerson.
  ///
  /// In id, this message translates to:
  /// **'Tanpa Sales'**
  String get noSalesPerson;

  /// No description provided for @salesPersonSearch.
  ///
  /// In id, this message translates to:
  /// **'Cari sales'**
  String get salesPersonSearch;

  /// No description provided for @salesPersonEmpty.
  ///
  /// In id, this message translates to:
  /// **'Tidak ada sales yang cocok'**
  String get salesPersonEmpty;

  /// No description provided for @salesPersonOffline.
  ///
  /// In id, this message translates to:
  /// **'Daftar sales belum bisa dimuat karena sedang offline. Sambungkan ke internet, lalu coba lagi.'**
  String get salesPersonOffline;

  /// No description provided for @detailSales.
  ///
  /// In id, this message translates to:
  /// **'Sales: {name}'**
  String detailSales(String name);

  /// No description provided for @lineNoteAndSales.
  ///
  /// In id, this message translates to:
  /// **'Catatan & Sales'**
  String get lineNoteAndSales;

  /// No description provided for @lineNoteAndSalesFor.
  ///
  /// In id, this message translates to:
  /// **'Catatan & Sales untuk {name}'**
  String lineNoteAndSalesFor(String name);

  /// No description provided for @lineNoteAndSalesFilled.
  ///
  /// In id, this message translates to:
  /// **'Catatan & Sales, sudah diisi'**
  String get lineNoteAndSalesFilled;

  /// No description provided for @lineSalesFollowsBill.
  ///
  /// In id, this message translates to:
  /// **'Ikut sales nota ({name})'**
  String lineSalesFollowsBill(String name);

  /// No description provided for @lineSalesNone.
  ///
  /// In id, this message translates to:
  /// **'Ikut sales nota (kosong)'**
  String get lineSalesNone;

  /// No description provided for @lineSalesName.
  ///
  /// In id, this message translates to:
  /// **'Sales: {name}'**
  String lineSalesName(String name);

  /// No description provided for @queueActivityNotLinked.
  ///
  /// In id, this message translates to:
  /// **'Penjualan offline sudah masuk, tetapi tidak tertaut ke kunjungannya. Tautkan lewat web.'**
  String get queueActivityNotLinked;

  /// No description provided for @queueActivityNotLinkedCancelled.
  ///
  /// In id, this message translates to:
  /// **'Penjualan sudah tercatat tanpa tautan: kunjungannya sudah dibatalkan. Periksa kunjungan itu lewat web.'**
  String get queueActivityNotLinkedCancelled;

  /// No description provided for @queueActivityNotLinkedNotConfirmed.
  ///
  /// In id, this message translates to:
  /// **'Penjualan sudah tercatat tanpa tautan: reservasinya belum dikonfirmasi. Konfirmasi lalu tautkan lewat web.'**
  String get queueActivityNotLinkedNotConfirmed;

  /// No description provided for @queueActivityNotLinkedNotFound.
  ///
  /// In id, this message translates to:
  /// **'Penjualan sudah tercatat tanpa tautan: kunjungannya tidak ditemukan. Periksa lewat web.'**
  String get queueActivityNotLinkedNotFound;

  /// No description provided for @queueActivityNotLinkedRefused.
  ///
  /// In id, this message translates to:
  /// **'Penjualan sudah tercatat tanpa tautan: kunjungan itu tidak bisa ditautkan. Periksa lewat web.'**
  String get queueActivityNotLinkedRefused;

  /// No description provided for @visit.
  ///
  /// In id, this message translates to:
  /// **'Kunjungan'**
  String get visit;

  /// No description provided for @visitCount.
  ///
  /// In id, this message translates to:
  /// **'Kunjungan ({count})'**
  String visitCount(int count);

  /// No description provided for @visitsTitle.
  ///
  /// In id, this message translates to:
  /// **'Kunjungan hari ini'**
  String get visitsTitle;

  /// No description provided for @visitSearch.
  ///
  /// In id, this message translates to:
  /// **'Cari nama atau kode pelanggan, atau petugas'**
  String get visitSearch;

  /// No description provided for @visitNoCustomer.
  ///
  /// In id, this message translates to:
  /// **'Tanpa pelanggan'**
  String get visitNoCustomer;

  /// No description provided for @visitNoTime.
  ///
  /// In id, this message translates to:
  /// **'Tanpa jam'**
  String get visitNoTime;

  /// No description provided for @visitBilled.
  ///
  /// In id, this message translates to:
  /// **'Sudah dibayar'**
  String get visitBilled;

  /// No description provided for @visitCharges.
  ///
  /// In id, this message translates to:
  /// **'{count, plural, =1{1 tagihan belum dibayar} other{{count} tagihan belum dibayar}}'**
  String visitCharges(int count);

  /// No description provided for @visitReading.
  ///
  /// In id, this message translates to:
  /// **'Memuat tagihan kunjungan...'**
  String get visitReading;

  /// No description provided for @visitChargesLoadFailed.
  ///
  /// In id, this message translates to:
  /// **'Tagihan kunjungan ini belum bisa dimuat. Periksa koneksi, lalu pilih lagi.'**
  String get visitChargesLoadFailed;

  /// No description provided for @visitChargesUnavailable.
  ///
  /// In id, this message translates to:
  /// **'{products} tidak bisa dijual di outlet ini, jadi tidak masuk nota. Tagihannya tetap belum dibayar.'**
  String visitChargesUnavailable(String products);

  /// No description provided for @visitChargesInQueue.
  ///
  /// In id, this message translates to:
  /// **'{count} tagihan tidak ditagih lagi karena sudah diproses di penjualan yang masih menunggu dikirim.'**
  String visitChargesInQueue(int count);

  /// No description provided for @visitChargesInHeld.
  ///
  /// In id, this message translates to:
  /// **'{count} tagihan tidak ditambahkan karena sudah ada di nota tertahan: {names}.'**
  String visitChargesInHeld(int count, String names);

  /// No description provided for @visitCartHeld.
  ///
  /// In id, this message translates to:
  /// **'Keranjang sebelumnya ditahan sebagai {name}.'**
  String visitCartHeld(String name);

  /// No description provided for @visitCartNotHeld.
  ///
  /// In id, this message translates to:
  /// **'Keranjang yang sedang tampil belum bisa ditahan, jadi kunjungan tidak dibuka. Isinya tetap di layar.'**
  String get visitCartNotHeld;

  /// No description provided for @visitHeldOpened.
  ///
  /// In id, this message translates to:
  /// **'Tagihan kunjungan ini sudah ada di nota tertahan {name}, jadi nota itu yang dibuka.'**
  String visitHeldOpened(String name);

  /// No description provided for @visitChargesReleased.
  ///
  /// In id, this message translates to:
  /// **'Tagihan kunjungan dilepas dari nota dan tetap belum dibayar.'**
  String get visitChargesReleased;

  /// No description provided for @visitChargesOther.
  ///
  /// In id, this message translates to:
  /// **'{count, plural, =1{1 tagihan dari kunjungan lain di nota ini} other{{count} tagihan dari kunjungan lain di nota ini}}'**
  String visitChargesOther(int count);

  /// No description provided for @visitChargesOtherRemove.
  ///
  /// In id, this message translates to:
  /// **'Lepas tagihan kunjungan lain dari nota ini'**
  String get visitChargesOtherRemove;

  /// No description provided for @visitChargeWarning.
  ///
  /// In id, this message translates to:
  /// **'Penjualan offline sudah masuk, tetapi ada tagihan kunjungan yang perlu dicek: {reason}'**
  String visitChargeWarning(String reason);

  /// No description provided for @chargeFrom.
  ///
  /// In id, this message translates to:
  /// **'Dari {name}'**
  String chargeFrom(String name);

  /// No description provided for @chargeFromVisit.
  ///
  /// In id, this message translates to:
  /// **'Dari kunjungan'**
  String get chargeFromVisit;

  /// No description provided for @chargeLocked.
  ///
  /// In id, this message translates to:
  /// **'Diisi petugas. Jumlah, catatan, dan hapus terkunci untuk Anda.'**
  String get chargeLocked;

  /// No description provided for @chargeSplitWhole.
  ///
  /// In id, this message translates to:
  /// **'Dibayar utuh, tidak dibagi per jumlah.'**
  String get chargeSplitWhole;

  /// No description provided for @visitsEmpty.
  ///
  /// In id, this message translates to:
  /// **'Belum ada kunjungan hari ini.'**
  String get visitsEmpty;

  /// No description provided for @visitsNoMatch.
  ///
  /// In id, this message translates to:
  /// **'Tidak ada kunjungan yang cocok dengan pencarian.'**
  String get visitsNoMatch;

  /// No description provided for @visitsLoadFailed.
  ///
  /// In id, this message translates to:
  /// **'Daftar kunjungan belum bisa dimuat. Periksa koneksi, lalu coba lagi.'**
  String get visitsLoadFailed;

  /// No description provided for @visitChoose.
  ///
  /// In id, this message translates to:
  /// **'Pilih kunjungan'**
  String get visitChoose;

  /// No description provided for @visitChosen.
  ///
  /// In id, this message translates to:
  /// **'Kunjungan dipilih'**
  String get visitChosen;

  /// No description provided for @visitRemove.
  ///
  /// In id, this message translates to:
  /// **'Lepas kunjungan dari nota ini'**
  String get visitRemove;

  /// No description provided for @visitBilledTo.
  ///
  /// In id, this message translates to:
  /// **'Ditagihkan ke kunjungan: {label}'**
  String visitBilledTo(String label);

  /// No description provided for @visitStatusPlanned.
  ///
  /// In id, this message translates to:
  /// **'Rencana'**
  String get visitStatusPlanned;

  /// No description provided for @visitStatusRunning.
  ///
  /// In id, this message translates to:
  /// **'Berjalan'**
  String get visitStatusRunning;

  /// No description provided for @visitStatusDone.
  ///
  /// In id, this message translates to:
  /// **'Selesai'**
  String get visitStatusDone;

  /// No description provided for @visitStatusNoShow.
  ///
  /// In id, this message translates to:
  /// **'Tidak datang'**
  String get visitStatusNoShow;

  /// No description provided for @attributesTitle.
  ///
  /// In id, this message translates to:
  /// **'Atribut Tambahan'**
  String get attributesTitle;

  /// No description provided for @attributeRequiredLabel.
  ///
  /// In id, this message translates to:
  /// **'{label} (wajib)'**
  String attributeRequiredLabel(String label);

  /// No description provided for @attributeRequired.
  ///
  /// In id, this message translates to:
  /// **'Isian ini wajib diisi.'**
  String get attributeRequired;

  /// No description provided for @attributeSelectPlaceholder.
  ///
  /// In id, this message translates to:
  /// **'Pilih salah satu'**
  String get attributeSelectPlaceholder;

  /// No description provided for @attributeOtherOption.
  ///
  /// In id, this message translates to:
  /// **'Lainnya'**
  String get attributeOtherOption;

  /// No description provided for @attributeOtherPlaceholder.
  ///
  /// In id, this message translates to:
  /// **'Tulis jawaban lain'**
  String get attributeOtherPlaceholder;

  /// No description provided for @attributeAddRow.
  ///
  /// In id, this message translates to:
  /// **'Tambah baris'**
  String get attributeAddRow;

  /// No description provided for @attributeRemoveRow.
  ///
  /// In id, this message translates to:
  /// **'Hapus baris'**
  String get attributeRemoveRow;

  /// No description provided for @attributeCatalogPlaceholder.
  ///
  /// In id, this message translates to:
  /// **'Cari lalu pilih'**
  String get attributeCatalogPlaceholder;

  /// No description provided for @attributeCatalogSearch.
  ///
  /// In id, this message translates to:
  /// **'Cari kode atau nama'**
  String get attributeCatalogSearch;

  /// No description provided for @attributeCatalogEmpty.
  ///
  /// In id, this message translates to:
  /// **'Tidak ada yang cocok.'**
  String get attributeCatalogEmpty;

  /// No description provided for @attributeCatalogFailed.
  ///
  /// In id, this message translates to:
  /// **'Daftar belum bisa dimuat. Periksa koneksi, lalu coba lagi.'**
  String get attributeCatalogFailed;

  /// No description provided for @attributeFileOnWeb.
  ///
  /// In id, this message translates to:
  /// **'Tambah pelanggan ini lewat web: isian ini wajib melampirkan file.'**
  String get attributeFileOnWeb;

  /// No description provided for @shiftFormWebOnly.
  ///
  /// In id, this message translates to:
  /// **'Isi lewat web.'**
  String get shiftFormWebOnly;

  /// No description provided for @shiftFormOptional.
  ///
  /// In id, this message translates to:
  /// **'Formulir ini boleh dikosongkan.'**
  String get shiftFormOptional;

  /// No description provided for @shiftFormsLoadFailed.
  ///
  /// In id, this message translates to:
  /// **'Formulir shift belum bisa dimuat. Periksa koneksi, lalu coba lagi.'**
  String get shiftFormsLoadFailed;

  /// No description provided for @shiftFormsCheck.
  ///
  /// In id, this message translates to:
  /// **'Periksa lagi isian di {names}.'**
  String shiftFormsCheck(String names);

  /// No description provided for @commonClear.
  ///
  /// In id, this message translates to:
  /// **'Kosongkan'**
  String get commonClear;

  /// No description provided for @ticketForMenu.
  ///
  /// In id, this message translates to:
  /// **'untuk {menu}'**
  String ticketForMenu(String menu);

  /// No description provided for @menuOptionsEdit.
  ///
  /// In id, this message translates to:
  /// **'Ubah pilihan {name}'**
  String menuOptionsEdit(String name);

  /// No description provided for @menuOptionsEditShort.
  ///
  /// In id, this message translates to:
  /// **'Ubah pilihan'**
  String get menuOptionsEditShort;

  /// No description provided for @menuOptionsEditAll.
  ///
  /// In id, this message translates to:
  /// **'Berlaku untuk {count} {name} di baris ini.'**
  String menuOptionsEditAll(String count, String name);

  /// No description provided for @menuOptionsPickExact.
  ///
  /// In id, this message translates to:
  /// **'Wajib, pilih {count}'**
  String menuOptionsPickExact(int count);

  /// No description provided for @menuOptionsPickAtLeast.
  ///
  /// In id, this message translates to:
  /// **'Wajib, minimal {min}'**
  String menuOptionsPickAtLeast(int min);

  /// No description provided for @menuOptionsPickRange.
  ///
  /// In id, this message translates to:
  /// **'Wajib, pilih {min} sampai {max}'**
  String menuOptionsPickRange(int min, int max);

  /// No description provided for @menuOptionsPickUpTo.
  ///
  /// In id, this message translates to:
  /// **'Opsional, maks. {max}'**
  String menuOptionsPickUpTo(int max);

  /// No description provided for @menuOptionsPickAny.
  ///
  /// In id, this message translates to:
  /// **'Opsional'**
  String get menuOptionsPickAny;

  /// No description provided for @menuOptionsPicked.
  ///
  /// In id, this message translates to:
  /// **'{count} dipilih'**
  String menuOptionsPicked(int count);

  /// No description provided for @menuOptionsNone.
  ///
  /// In id, this message translates to:
  /// **'Tidak memilih'**
  String get menuOptionsNone;

  /// No description provided for @menuOptionsFree.
  ///
  /// In id, this message translates to:
  /// **'Gratis'**
  String get menuOptionsFree;

  /// No description provided for @menuOptionsQty.
  ///
  /// In id, this message translates to:
  /// **'Jumlah menu'**
  String get menuOptionsQty;

  /// No description provided for @menuOptionsNeedMore.
  ///
  /// In id, this message translates to:
  /// **'Pilih {count} lagi di {group}.'**
  String menuOptionsNeedMore(int count, String group);

  /// No description provided for @menuOptionsTooMany.
  ///
  /// In id, this message translates to:
  /// **'Kurangi {count} di {group}.'**
  String menuOptionsTooMany(int count, String group);

  /// No description provided for @menuOptionsAdd.
  ///
  /// In id, this message translates to:
  /// **'Tambah {total}'**
  String menuOptionsAdd(String total);

  /// No description provided for @menuOptionsSave.
  ///
  /// In id, this message translates to:
  /// **'Simpan {total}'**
  String menuOptionsSave(String total);

  /// No description provided for @menuOptionsGone.
  ///
  /// In id, this message translates to:
  /// **'Tidak ditawarkan lagi: {names}. Pilihan ini hilang dari pesanan setelah disimpan.'**
  String menuOptionsGone(String names);

  /// No description provided for @menuVariantPick.
  ///
  /// In id, this message translates to:
  /// **'Pilih {kind}.'**
  String menuVariantPick(String kind);

  /// No description provided for @menuVariantAdd.
  ///
  /// In id, this message translates to:
  /// **'Tambah'**
  String get menuVariantAdd;

  /// No description provided for @addonDiscountEdit.
  ///
  /// In id, this message translates to:
  /// **'{label} untuk {name}'**
  String addonDiscountEdit(String label, String name);

  /// No description provided for @bookingButton.
  ///
  /// In id, this message translates to:
  /// **'Booking'**
  String get bookingButton;

  /// No description provided for @bookingButtonCount.
  ///
  /// In id, this message translates to:
  /// **'Booking ({count})'**
  String bookingButtonCount(int count);

  /// No description provided for @bookingInboxTitle.
  ///
  /// In id, this message translates to:
  /// **'Booking masuk'**
  String get bookingInboxTitle;

  /// No description provided for @bookingWaitingSection.
  ///
  /// In id, this message translates to:
  /// **'Menunggu jawaban ({count})'**
  String bookingWaitingSection(int count);

  /// No description provided for @bookingConfirmedSection.
  ///
  /// In id, this message translates to:
  /// **'Baru terkonfirmasi otomatis'**
  String get bookingConfirmedSection;

  /// No description provided for @bookingEmpty.
  ///
  /// In id, this message translates to:
  /// **'Belum ada booking baru'**
  String get bookingEmpty;

  /// No description provided for @bookingEmptyDesc.
  ///
  /// In id, this message translates to:
  /// **'Booking online yang masuk akan muncul di sini.'**
  String get bookingEmptyDesc;

  /// No description provided for @bookingMoreWaiting.
  ///
  /// In id, this message translates to:
  /// **'Masih ada {count} booking lain yang menunggu. Jawab yang tampil dulu, sisanya akan menyusul muncul.'**
  String bookingMoreWaiting(int count);

  /// No description provided for @bookingViewOnly.
  ///
  /// In id, this message translates to:
  /// **'Akun Anda hanya bisa melihat booking ini. Untuk mengonfirmasi atau menolaknya, minta rekan yang berhak.'**
  String get bookingViewOnly;

  /// No description provided for @bookingOverdue.
  ///
  /// In id, this message translates to:
  /// **'Jamnya sudah lewat, belum dijawab'**
  String get bookingOverdue;

  /// No description provided for @bookingStaff.
  ///
  /// In id, this message translates to:
  /// **'Petugas: {name}'**
  String bookingStaff(String name);

  /// No description provided for @bookingStaffAssigned.
  ///
  /// In id, this message translates to:
  /// **'Petugas: {name} (dipilihkan sistem)'**
  String bookingStaffAssigned(String name);

  /// No description provided for @bookingOutlet.
  ///
  /// In id, this message translates to:
  /// **'Outlet: {name}'**
  String bookingOutlet(String name);

  /// No description provided for @bookingNote.
  ///
  /// In id, this message translates to:
  /// **'Catatan: {note}'**
  String bookingNote(String note);

  /// No description provided for @bookingConfirm.
  ///
  /// In id, this message translates to:
  /// **'Konfirmasi'**
  String get bookingConfirm;

  /// No description provided for @bookingReject.
  ///
  /// In id, this message translates to:
  /// **'Tolak'**
  String get bookingReject;

  /// No description provided for @bookingConfirmed.
  ///
  /// In id, this message translates to:
  /// **'Booking {name} dikonfirmasi.'**
  String bookingConfirmed(String name);

  /// No description provided for @bookingRejected.
  ///
  /// In id, this message translates to:
  /// **'Booking {name} ditolak.'**
  String bookingRejected(String name);

  /// No description provided for @bookingAnswerNoReply.
  ///
  /// In id, this message translates to:
  /// **'Server belum menjawab, jadi hasilnya belum pasti. Periksa koneksi, lalu lihat lagi apakah booking ini masih menunggu.'**
  String get bookingAnswerNoReply;

  /// No description provided for @bookingRejectTitle.
  ///
  /// In id, this message translates to:
  /// **'Tolak booking {name}'**
  String bookingRejectTitle(String name);

  /// No description provided for @bookingRejectDesc.
  ///
  /// In id, this message translates to:
  /// **'Booking yang ditolak menjadi dibatalkan. Alasannya tersimpan di jadwal dan tidak dikirim ke pelanggan.'**
  String get bookingRejectDesc;

  /// No description provided for @bookingRejectReason.
  ///
  /// In id, this message translates to:
  /// **'Alasan (wajib)'**
  String get bookingRejectReason;

  /// No description provided for @bookingRejectReasonHint.
  ///
  /// In id, this message translates to:
  /// **'misal: jadwal petugas penuh'**
  String get bookingRejectReasonHint;

  /// No description provided for @bookingRejectReasonRequired.
  ///
  /// In id, this message translates to:
  /// **'Tulis alasan menolak booking ini.'**
  String get bookingRejectReasonRequired;

  /// No description provided for @bookingArrived.
  ///
  /// In id, this message translates to:
  /// **'Booking baru: {detail}'**
  String bookingArrived(String detail);

  /// No description provided for @bookingArrivedCount.
  ///
  /// In id, this message translates to:
  /// **'{count} booking baru masuk'**
  String bookingArrivedCount(int count);

  /// No description provided for @bookingArrivedView.
  ///
  /// In id, this message translates to:
  /// **'Lihat'**
  String get bookingArrivedView;

  /// No description provided for @bookingSoundTitle.
  ///
  /// In id, this message translates to:
  /// **'Nada booking masuk'**
  String get bookingSoundTitle;

  /// No description provided for @bookingSoundHelp.
  ///
  /// In id, this message translates to:
  /// **'Berbunyi sekali untuk setiap booking baru di perangkat ini.'**
  String get bookingSoundHelp;

  /// No description provided for @bookingSoundTone.
  ///
  /// In id, this message translates to:
  /// **'Pilihan nada'**
  String get bookingSoundTone;

  /// No description provided for @bookingSoundToneBell.
  ///
  /// In id, this message translates to:
  /// **'Lonceng'**
  String get bookingSoundToneBell;

  /// No description provided for @bookingSoundToneMarimba.
  ///
  /// In id, this message translates to:
  /// **'Marimba'**
  String get bookingSoundToneMarimba;

  /// No description provided for @bookingSoundToneSoft.
  ///
  /// In id, this message translates to:
  /// **'Lembut'**
  String get bookingSoundToneSoft;

  /// No description provided for @bookingSoundVolume.
  ///
  /// In id, this message translates to:
  /// **'Volume'**
  String get bookingSoundVolume;

  /// No description provided for @bookingSoundVolumeLow.
  ///
  /// In id, this message translates to:
  /// **'Pelan'**
  String get bookingSoundVolumeLow;

  /// No description provided for @bookingSoundVolumeMedium.
  ///
  /// In id, this message translates to:
  /// **'Sedang'**
  String get bookingSoundVolumeMedium;

  /// No description provided for @bookingSoundVolumeHigh.
  ///
  /// In id, this message translates to:
  /// **'Keras'**
  String get bookingSoundVolumeHigh;

  /// No description provided for @bookingSoundTry.
  ///
  /// In id, this message translates to:
  /// **'Coba nada'**
  String get bookingSoundTry;

  /// No description provided for @bookingSoundFailed.
  ///
  /// In id, this message translates to:
  /// **'Nada tidak bisa diputar. Periksa pengeras suara perangkat ini, lalu coba lagi.'**
  String get bookingSoundFailed;
}

class _L10nDelegate extends LocalizationsDelegate<L10n> {
  const _L10nDelegate();

  @override
  Future<L10n> load(Locale locale) {
    return SynchronousFuture<L10n>(lookupL10n(locale));
  }

  @override
  bool isSupported(Locale locale) =>
      <String>['en', 'id'].contains(locale.languageCode);

  @override
  bool shouldReload(_L10nDelegate old) => false;
}

L10n lookupL10n(Locale locale) {
  // Lookup logic when only language code is specified.
  switch (locale.languageCode) {
    case 'en':
      return L10nEn();
    case 'id':
      return L10nId();
  }

  throw FlutterError(
    'L10n.delegate failed to load unsupported locale "$locale". This is likely '
    'an issue with the localizations generation tool. Please file an issue '
    'on GitHub with a reproducible sample app and the gen-l10n configuration '
    'that was used.',
  );
}
