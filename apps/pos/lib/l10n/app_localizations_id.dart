// ignore: unused_import
import 'package:intl/intl.dart' as intl;

import 'app_localizations.dart';

// ignore_for_file: type=lint

/// The translations for Indonesian (`id`).
class L10nId extends L10n {
  L10nId([String locale = 'id']) : super(locale);

  @override
  String get appName => 'Finnesia POS';

  @override
  String get shiftLoadFailed =>
      'Tablet belum terhubung ke server. Sambungkan ke internet, lalu coba lagi. Tanpa internet, kasir hanya bisa dibuka dari data shift yang dibaca di tablet ini dalam 12 jam terakhir.';

  @override
  String get shiftRequiredTitle => 'Buka shift dulu';

  @override
  String get shiftRequiredDesc =>
      'Hitung uang di laci, lalu masukkan sebagai modal awal sebelum mulai berjualan.';

  @override
  String get shiftOpeningCashLabel => 'Modal awal';

  @override
  String get shiftOpenButton => 'Buka shift';

  @override
  String get shiftKeypadBackspace => 'Hapus angka';

  @override
  String get shiftOpenUnavailable =>
      'Membuka shift butuh koneksi ke server. Periksa internet, lalu coba lagi.';

  @override
  String get shiftOpening => 'Membuka shift…';

  @override
  String get shiftOpenTitle => 'Shift masih terbuka';

  @override
  String get shiftOpenDesc =>
      'Sudah ada shift terbuka di outlet ini. Lanjutkan shift itu untuk mulai berjualan.';

  @override
  String get shiftOpenStaleDesc =>
      'Shift ini masih terbuka. Periksa dulu angka di bawah sebelum melanjutkannya.';

  @override
  String get shiftNumberLabel => 'Nomor shift';

  @override
  String get shiftOpenedAtLabel => 'Dibuka';

  @override
  String get shiftCashierLabel => 'Kasir';

  @override
  String get shiftHeldTitle => 'Shift dipegang kasir lain';

  @override
  String get shiftUnknownCashier => 'kasir lain';

  @override
  String shiftContinue(String number) {
    return 'Lanjutkan shift $number';
  }

  @override
  String shiftHeldDesc(String number, String cashier) {
    return 'Shift $number dibuka oleh $cashier dan belum ditutup. Shift itu perlu ditutup dulu sebelum Anda bisa berjualan di outlet ini.';
  }

  @override
  String get tillSearchHint => 'Cari produk atau pindai barcode';

  @override
  String get tillCategoryAll => 'Semua';

  @override
  String get tillCatalogLoadFailed =>
      'Belum bisa membaca daftar produk. Periksa koneksi lalu coba lagi.';

  @override
  String get tillNoProducts => 'Tidak ada produk';

  @override
  String get tillNoProductsDesc => 'Coba kata kunci atau kategori lain.';

  @override
  String get tillOutOfStock => 'Habis';

  @override
  String get tillCartTitle => 'Keranjang';

  @override
  String get tillCartEmpty => 'Keranjang kosong';

  @override
  String get tillCartEmptyDesc =>
      'Ketuk produk atau pindai barcode untuk menambahkannya.';

  @override
  String get tillClearCart => 'Kosongkan';

  @override
  String get tillClearTitle => 'Kosongkan keranjang?';

  @override
  String get tillClearDesc => 'Semua item di keranjang akan dihapus.';

  @override
  String get tillSubtotal => 'Subtotal';

  @override
  String get tillDiscount => 'Diskon';

  @override
  String get tillTotal => 'Total';

  @override
  String get tillUndo => 'Urungkan';

  @override
  String tillItemCountDecimal(String count) {
    return '$count item';
  }

  @override
  String tillItemCount(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count item',
      one: '1 item',
    );
    return '$_temp0';
  }

  @override
  String tillQtyLess(String name) {
    return 'Kurangi jumlah $name';
  }

  @override
  String tillQtyMore(String name) {
    return 'Tambah jumlah $name';
  }

  @override
  String unitChange(String price, String product) {
    return '$price, ganti satuan $product';
  }

  @override
  String get unitPickTitle => 'Pilih satuan';

  @override
  String unitCount(String count, String quantity) {
    return '$count = $quantity';
  }

  @override
  String unitHolds(String quantity, String unit) {
    return 'isi $quantity $unit';
  }

  @override
  String unitBase(String quantity, String unit) {
    return '= $quantity $unit';
  }

  @override
  String unitNow(String unit, String quantity, String base) {
    return 'Isi $unit sekarang $quantity $base.';
  }

  @override
  String unitTake(String quantity) {
    return 'Pakai isi $quantity';
  }

  @override
  String unitNowOwn(String unit, String quantity) {
    return '$unit sekarang satuan utama barang ini, bukan lagi satuan berisi $quantity.';
  }

  @override
  String unitTakeOwn(String unit) {
    return 'Pakai $unit sebagai satuan utama';
  }

  @override
  String unitRemoved(String unit) {
    return '$unit sudah tidak dijual. Ketuk harga untuk memilih satuan lain.';
  }

  @override
  String get unitRemovedUnnamed =>
      'Satuan baris ini sudah tidak dijual. Ketuk harga untuk memilih satuan lain.';

  @override
  String get unitRemovedCharge =>
      'Satuan tagihan ini sudah tidak dijual. Pilih lagi kunjungannya untuk memperbarui nota.';

  @override
  String tillRemoveLine(String name) {
    return 'Hapus $name';
  }

  @override
  String tillLineRemoved(String name) {
    return '$name dihapus';
  }

  @override
  String tillStatusShift(String number) {
    return 'Shift $number';
  }

  @override
  String tillStatusQueue(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count belum terkirim',
    );
    return '$_temp0';
  }

  @override
  String tillStatusQueueFailed(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count belum terkirim, ada yang gagal',
    );
    return '$_temp0';
  }

  @override
  String scanAdded(String name) {
    return '$name masuk ke keranjang';
  }

  @override
  String scanAddedUnit(String unit, String name) {
    return '1 $unit $name masuk ke keranjang';
  }

  @override
  String scanUnknown(String code) {
    return 'Barcode $code belum terdaftar';
  }

  @override
  String get scanAddProduct => 'Tambah produk';

  @override
  String scanInactive(String name) {
    return '$name sudah nonaktif, jadi tidak bisa dijual. Aktifkan dulu di halaman Produk.';
  }

  @override
  String scanNotSellable(String name) {
    return '$name bukan barang yang dijual. Kalau memang dijual, ubah dulu di halaman Produk.';
  }

  @override
  String scanNotOnDevice(String code) {
    return 'Server belum bisa dihubungi, dan $code tidak ada di salinan perangkat ini. Cari barangnya lewat nama, atau scan lagi setelah internet kembali.';
  }

  @override
  String scanFailed(String code) {
    return '$code belum bisa diperiksa. Coba scan lagi.';
  }

  @override
  String get scanCamera => 'Scan pakai kamera';

  @override
  String scanWaiting(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'Menunggu $count barang yang baru di-scan...',
    );
    return '$_temp0';
  }

  @override
  String get scanTitle => 'Scan barcode';

  @override
  String get scanReady => 'Siap membaca';

  @override
  String scanChecking(String code) {
    return 'Memeriksa $code';
  }

  @override
  String get scanCameraHint => 'Arahkan barcode ke tengah gambar.';

  @override
  String scanCount(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count barang masuk ke keranjang',
    );
    return '$_temp0';
  }

  @override
  String get scanRefused => 'Belum masuk ke keranjang';

  @override
  String get scanDone => 'Selesai';

  @override
  String get scanCameraDenied =>
      'Kamera belum diizinkan. Izinkan akses kamera untuk aplikasi ini di Pengaturan, atau cari barangnya lewat nama.';

  @override
  String get scanCameraUnavailable =>
      'Kamera tidak bisa dipakai. Pakai scanner, atau cari barangnya lewat nama.';

  @override
  String get scanBarcodeLabel => 'Barcode';

  @override
  String get scanBarcodeTooLong => 'Barcode paling panjang 100 karakter.';

  @override
  String get commonRetry => 'Coba lagi';

  @override
  String get commonLoading => 'Memuat…';

  @override
  String get bootFailed =>
      'Data perangkat belum bisa dibuka. Pairing tablet ini tidak dihapus. Coba lagi.';

  @override
  String get commonCancel => 'Batal';

  @override
  String get commonClose => 'Tutup';

  @override
  String get commonSave => 'Simpan';

  @override
  String get commonSaving => 'Menyimpan...';

  @override
  String get commonLoadFailed => 'Gagal memuat data';

  @override
  String get commonSaveFailed => 'Gagal menyimpan data';

  @override
  String get commonDelete => 'Hapus angka terakhir';

  @override
  String get commonLanguageId => 'Indonesia';

  @override
  String get commonLanguageEn => 'English';

  @override
  String get commonLanguageLabel => 'Bahasa';

  @override
  String get commonThemeLabel => 'Tema';

  @override
  String get commonThemeSystem => 'Ikuti sistem';

  @override
  String get commonThemeLight => 'Terang';

  @override
  String get commonThemeDark => 'Gelap';

  @override
  String get pairingTitle => 'Pasangkan tablet ini';

  @override
  String get pairingSubtitle =>
      'Masukkan kode dari dashboard Finnesia untuk menghubungkan tablet ini ke outlet Anda.';

  @override
  String get pairingDeviceNameLabel => 'Nama tablet';

  @override
  String get pairingDeviceNamePlaceholder => 'Kasir 1';

  @override
  String get pairingDeviceNameHint =>
      'Tampil di dashboard agar setiap tablet mudah dikenali.';

  @override
  String get pairingCodeLabel => 'Kode pairing';

  @override
  String get pairingCodeHint =>
      'Buka dashboard Finnesia, menu Master › Organisasi › Outlet & Toko, lalu tekan Aktivasi Perangkat Kasir di outlet ini. Kode berlaku 5 menit.';

  @override
  String get pairingSubmit => 'Pasangkan';

  @override
  String get pairingSubmitting => 'Memasangkan…';

  @override
  String get pairingScanButton => 'Pindai QR';

  @override
  String get pairingScanTitle => 'Pindai QR pairing';

  @override
  String get pairingScanHint => 'Arahkan kamera ke QR di dashboard Finnesia.';

  @override
  String get pairingScanDenied =>
      'Kamera belum diizinkan. Izinkan akses kamera untuk aplikasi ini di Pengaturan, atau ketik kodenya.';

  @override
  String get pairingScanUnavailable =>
      'Kamera tidak bisa dipakai. Ketik kode pairing secara manual.';

  @override
  String get pairingInvalidCode => 'Kode terdiri dari 6 huruf atau angka.';

  @override
  String get pairingCodeRejected =>
      'Kode ini tidak dikenali, sudah dipakai, atau sudah kedaluwarsa. Buat kode baru di dashboard.';

  @override
  String get pairingUnavailable =>
      'Tidak bisa terhubung ke server. Periksa koneksi internet, lalu coba lagi.';

  @override
  String get pairingStorageFailed =>
      'Data tablet belum bisa disimpan. Coba lagi.';

  @override
  String get pairingDeviceLimitReached =>
      'Outlet ini sudah mencapai batas tablet kasir. Hapus salah satu tablet di dashboard, lalu coba lagi.';

  @override
  String pairingDeviceLimitReachedWithLimit(int limit) {
    return 'Outlet ini sudah mencapai batas $limit tablet kasir. Hapus salah satu tablet di dashboard, lalu coba lagi.';
  }

  @override
  String get tenantLogoLabel => 'Logo tenant';

  @override
  String get loginTitle => 'Masuk';

  @override
  String get loginSubtitle =>
      'Masuk dengan akun Anda untuk mulai berjualan di outlet ini.';

  @override
  String get loginDeviceLabel => 'Perangkat';

  @override
  String get loginSubmit => 'Masuk';

  @override
  String get loginSubmitting => 'Menunggu login…';

  @override
  String get loginWaiting =>
      'Selesaikan login di browser yang terbuka. Halaman ini akan lanjut sendiri setelah selesai.';

  @override
  String get loginNotPaired =>
      'Perangkat ini belum dipasangkan. Pasangkan dulu sebelum masuk.';

  @override
  String get loginUnavailable =>
      'Belum bisa menghubungi server. Periksa koneksi lalu coba lagi.';

  @override
  String get loginExpired =>
      'Permintaan login sudah kedaluwarsa. Coba masuk lagi.';

  @override
  String get loginTimeout => 'Waktu login habis. Coba masuk lagi.';

  @override
  String get loginCancelledInBrowser =>
      'Login dibatalkan di browser. Silakan masuk lagi.';

  @override
  String get loginRetry => 'Coba lagi';

  @override
  String get loginResetButton => 'Reset perangkat';

  @override
  String get loginResetTitle => 'Reset perangkat?';

  @override
  String get loginResetDesc =>
      'Tablet ini akan dilepas dari outlet dan dihapus dari dashboard, lalu Anda perlu kode pairing baru untuk menyambungkannya lagi.';

  @override
  String loginResetHeldOrders(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count keranjang tertahan ikut dihapus.',
    );
    return '$_temp0';
  }

  @override
  String get loginResetConfirm => 'Ya, reset';

  @override
  String get loginResetCancel => 'Batal';

  @override
  String get loginResetServerFailed =>
      'Tablet sudah dilepas di sini, tapi server belum bisa dihubungi. Perangkat mungkin masih terdaftar di dashboard.';

  @override
  String get loginResetQueueBlocked =>
      'Reset belum bisa dilakukan: masih ada penjualan yang belum terkirim di tablet ini. Masuk lalu kirim dulu, atau buang di Penjualan tertunda, sebelum mereset.';

  @override
  String get menuTitle => 'Menu';

  @override
  String get menuBack => 'Kembali';

  @override
  String get notificationMenuEntry => 'Notifikasi';

  @override
  String notificationUnreadBadge(int count) {
    return '$count belum dibaca';
  }

  @override
  String get notificationInboxTitle => 'Kotak Masuk Notifikasi';

  @override
  String get notificationInboxEmpty => 'Belum ada notifikasi.';

  @override
  String get notificationInboxLoadFailed =>
      'Belum bisa memuat notifikasi. Periksa koneksi lalu coba lagi.';

  @override
  String get notificationInboxMoreFailed =>
      'Gagal memuat notifikasi berikutnya. Ketuk untuk mencoba lagi.';

  @override
  String get notificationMarkRead => 'Tandai sudah dibaca';

  @override
  String get notificationMarkReadFailed =>
      'Gagal menandai notifikasi sebagai dibaca. Coba lagi.';

  @override
  String get notificationSelect => 'Pilih';

  @override
  String get notificationCancelSelection => 'Batal';

  @override
  String get notificationSelectAll => 'Pilih semua';

  @override
  String get notificationMarkSelectedRead => 'Tandai pilihan dibaca';

  @override
  String get notificationMarkAllRead => 'Tandai semua sudah dibaca';

  @override
  String get notificationMarkAllConfirm =>
      'Tandai SEMUA notifikasi sebagai sudah dibaca?';

  @override
  String notificationMarkSelectedConfirm(int count) {
    return 'Tandai $count notifikasi sebagai dibaca?';
  }

  @override
  String get notificationConfirmMarkRead => 'Tandai dibaca';

  @override
  String get notificationMarkBulkReadFailed =>
      'Gagal menandai notifikasi sebagai dibaca. Coba lagi.';

  @override
  String notificationSelectedCount(int count) {
    return '$count dipilih';
  }

  @override
  String get notificationAnnouncementTitle => 'Pengumuman';

  @override
  String get notificationLinkUnavailable =>
      'Tautan notifikasi tidak aman atau tidak tersedia.';

  @override
  String get notificationOpenFailed =>
      'Notifikasi belum bisa dibuka. Coba lagi.';

  @override
  String get notificationEnablePush => 'Aktifkan notifikasi';

  @override
  String get notificationAnnouncementUnavailable =>
      'Pengumuman ini sudah tidak tersedia.';

  @override
  String get menuAccountSection => 'Akun';

  @override
  String get menuSessionSection => 'Perangkat ini';

  @override
  String get menuCashierLabel => 'Kasir';

  @override
  String get menuUnknownUser => 'Tidak diketahui';

  @override
  String get menuDeviceLabel => 'Perangkat';

  @override
  String get companyLabel => 'Perusahaan';

  @override
  String get menuOutletLabel => 'Outlet';

  @override
  String get menuShiftSection => 'Shift';

  @override
  String get menuNoShift => 'Tidak ada shift terbuka';

  @override
  String get menuShiftLoadFailed => 'Gagal memuat data shift.';

  @override
  String get menuOutletLoadFailed => 'Gagal memuat nama outlet.';

  @override
  String get menuSignOut => 'Keluar';

  @override
  String get menuSignOutTitle => 'Keluar dari akun ini?';

  @override
  String get menuSignOutDesc =>
      'Tablet tetap terpasang di outlet ini, jadi tidak perlu pairing ulang. Anda perlu masuk lagi untuk berjualan.';

  @override
  String get menuSignOutConfirm => 'Ya, keluar';

  @override
  String get menuSignOutFailed => 'Gagal mengeluarkan sesi. Coba lagi.';

  @override
  String menuSignOutBlocked(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other:
          'Anda masih punya $count penjualan yang belum terkirim. Kirim dulu sebelum keluar.',
    );
    return '$_temp0';
  }

  @override
  String menuVersion(String version, String build) {
    return 'Versi $version ($build)';
  }

  @override
  String get menuVersionUnknown => 'Versi tidak diketahui';

  @override
  String get menuPrinterSection => 'Printer';

  @override
  String get menuPrinterNone => 'Belum ada printer';

  @override
  String get menuPrinterUnreadable => 'Printer tersimpan tidak bisa dibaca';

  @override
  String get menuPrinterPair => 'Sambungkan printer';

  @override
  String get menuPrinterChange => 'Ganti printer';

  @override
  String get menuPrinterForget => 'Lupakan printer';

  @override
  String get menuPrinterForgetTitle => 'Lupakan printer ini?';

  @override
  String get menuPrinterForgetDesc =>
      'Tablet tidak akan mencetak ke printer ini lagi sampai Anda menyambungkan printer.';

  @override
  String get menuPrinterForgetConfirm => 'Ya, lupakan';

  @override
  String get menuPrinterForgetFailed => 'Gagal melupakan printer. Coba lagi.';

  @override
  String get printerOutputChooseTitle => 'Pilih jenis printer';

  @override
  String get printerOutputChooseDesc =>
      'Pilih cara aplikasi Windows ini mencetak.';

  @override
  String get printerOutputSectionTitle => 'Sambungan printer';

  @override
  String get printerOutputFlutterModesNote =>
      'Printer Windows menerima perintah ESC/POS langsung, atau PDF lewat driver-nya.';

  @override
  String get printerOutputBluetooth => 'Bluetooth';

  @override
  String get printerOutputWindowsQueue => 'Printer Windows';

  @override
  String get printerOutputChooseHint =>
      'Pilih Bluetooth atau printer Windows yang sudah terpasang.';

  @override
  String get printerOutputSaveFailed =>
      'Gagal menyimpan pilihan printer. Coba lagi.';

  @override
  String get printerLineColumns => 'Karakter per baris';

  @override
  String get printerLineColumnsHelp =>
      'Pilih lebar yang sesuai dengan kertas. Cetak ruler untuk mengeceknya. Kertas 58 mm biasanya 32, kertas 80 mm biasanya 48.';

  @override
  String printerLineColumnsOption(int columns) {
    return '$columns karakter';
  }

  @override
  String get printerAutoCutter => 'Printer ini memiliki pemotong otomatis';

  @override
  String get printerAutoCutterHelp =>
      'Matikan untuk printer yang kertasnya disobek manual.';

  @override
  String get printerPrintLogo => 'Cetak logo';

  @override
  String get printerPrintLogoHelp =>
      'Matikan bila di bagian atas struk keluar huruf acak atau kertas kosong. Logo juga memperlambat printer serial.';

  @override
  String get printerTearFeed => 'Jarak sobek';

  @override
  String get printerTearFeedHelp =>
      'Baris kosong setelah struk supaya bagian bawahnya melewati gerigi sobek. Tambah bila footer masih tertahan di printer; cek dengan halaman tes.';

  @override
  String printerTearFeedOption(int lines) {
    return '$lines baris';
  }

  @override
  String printerTearFeedDefaultOption(int lines) {
    return '$lines baris (bawaan)';
  }

  @override
  String get printerFormatLoadFailed =>
      'Gagal membaca pengaturan format printer.';

  @override
  String get printerFormatSaveFailed =>
      'Gagal menyimpan pengaturan format printer. Coba lagi.';

  @override
  String get printerTestPrint => 'Cetak halaman tes';

  @override
  String get printerTestPrintTitle => 'TES PRINTER';

  @override
  String get printerTestPrintSent => 'Halaman tes terkirim ke printer.';

  @override
  String get printerWindowsQueueFormattingNote =>
      'Lebar kertas dan pemotongan diatur oleh driver printer Windows.';

  @override
  String get printerWindowsQueueFormat => 'Format cetak';

  @override
  String get printerWindowsQueueFormatEscPos => 'Printer struk (ESC/POS)';

  @override
  String get printerWindowsQueueFormatPdf => 'Printer biasa (PDF)';

  @override
  String get printerWindowsQueueFormatEscPosNote =>
      'Perintah ESC/POS dikirim langsung ke printer, sama seperti lewat Bluetooth.';

  @override
  String get printerWindowsQueueTitle => 'Pilih printer Windows';

  @override
  String get printerWindowsQueueDesc =>
      'Printer yang terpasang di Windows akan muncul di sini. Dokumen dikirim sebagai PDF melalui driver printer yang dipilih.';

  @override
  String get printerWindowsQueueChange => 'Pilih printer Windows';

  @override
  String get printerWindowsQueueForget => 'Lupakan printer Windows';

  @override
  String get printerWindowsQueueEmpty =>
      'Belum ada printer terpasang di Windows. Pasang printer dan drivernya, lalu coba lagi.';

  @override
  String get printerWindowsQueueUnavailable => 'Sedang tidak tersedia';

  @override
  String get printerWindowsQueueDefault => 'Default';

  @override
  String get printerWindowsQueueLoadFailed =>
      'Belum bisa memuat daftar printer Windows. Periksa pengaturan printer lalu coba lagi.';

  @override
  String get printerWindowsQueueSaveFailed =>
      'Printer sudah dipilih, tetapi perangkat gagal mengingatnya. Coba lagi.';

  @override
  String get printerWindowsQueueNotConfigured =>
      'Pilih printer Windows yang sudah terpasang terlebih dahulu.';

  @override
  String get printerWindowsQueueNotFound =>
      'Printer Windows yang dipilih sudah tidak tersedia. Pilih lagi.';

  @override
  String get printerWindowsQueuePrintFailed =>
      'Cetakan belum bisa dikirim ke printer Windows.';

  @override
  String get printerWindowsQueueCancelled =>
      'Pekerjaan cetak Windows dibatalkan.';

  @override
  String get printerWindowsQueueUnsupported =>
      'Printer Windows hanya tersedia di aplikasi Windows.';

  @override
  String get printerWindowsQueueForgetTitle => 'Lupakan printer Windows ini?';

  @override
  String get printerWindowsQueueForgetDesc =>
      'Queue Windows yang tersimpan akan dihapus. Pengaturan printer Bluetooth tetap seperti semula.';

  @override
  String get printerWindowsQueueForgetConfirm => 'Ya, lupakan';

  @override
  String get printerWindowsQueueForgetFailed =>
      'Gagal melupakan printer Windows. Coba lagi.';

  @override
  String get inspectorTitle => 'Inspector request';

  @override
  String get inspectorEmpty => 'Belum ada request yang tercatat.';

  @override
  String get inspectorClear => 'Hapus semua';

  @override
  String get inspectorRefresh => 'Muat ulang';

  @override
  String get inspectorRequestHeaders => 'Header request';

  @override
  String get inspectorRequestBody => 'Isi request';

  @override
  String get inspectorResponseHeaders => 'Header respons';

  @override
  String get inspectorResponseBody => 'Isi respons';

  @override
  String get menuOpen => 'Menu';

  @override
  String get contactCreated => 'Pelanggan berhasil ditambahkan';

  @override
  String get printerPairTitle => 'Sambungkan Printer';

  @override
  String get printerPairDesc =>
      'Pastikan printer menyala, lalu pindai untuk mencarinya. Printer yang dipilih akan diingat tablet ini.';

  @override
  String get printerScanButton => 'Pindai printer';

  @override
  String get printerScanning => 'Memindai…';

  @override
  String get printerNoneFound =>
      'Tidak ada printer ditemukan. Pastikan printer menyala dan dalam jangkauan.';

  @override
  String get printerUnnamed => 'Tanpa nama';

  @override
  String get printerPairing => 'Menyambungkan…';

  @override
  String printerPaired(String name) {
    return 'Printer tersambung: $name';
  }

  @override
  String get printerPermissionDenied =>
      'Akses Bluetooth ditolak. Izinkan Bluetooth untuk Finnesia POS di Pengaturan, lalu coba lagi.';

  @override
  String get printerBluetoothOff =>
      'Bluetooth tablet sedang mati. Nyalakan Bluetooth lalu coba lagi.';

  @override
  String get printerScanFailed => 'Gagal memindai printer.';

  @override
  String get printerPairFailed => 'Gagal menyambungkan ke printer.';

  @override
  String get printerUnsupported =>
      'Tablet ini tidak punya Bluetooth yang bisa dipakai untuk printer.';

  @override
  String get printerSaveFailed =>
      'Printer tersambung, tetapi tablet gagal mengingatnya. Coba pilih lagi.';

  @override
  String get printerNotConnected =>
      'Tidak bisa tersambung ke printer. Pastikan printer menyala, dekat dengan tablet, dan tidak sedang tersambung ke perangkat lain, lalu coba lagi.';

  @override
  String get printerPrintFailed =>
      'Cetakan gagal terkirim utuh ke printer. Cek baterai printer, lalu matikan dan nyalakan lagi sebelum mencetak ulang. Kalau terus gagal dan \"Cetak logo\" menyala, coba matikan.';

  @override
  String get printerOutputUsb => 'Kabel USB';

  @override
  String get printerOutputLan => 'LAN';

  @override
  String get printerUsbTitle => 'Pilih printer USB';

  @override
  String get printerUsbDesc =>
      'Colokkan printer ke tablet lewat kabel USB, nyalakan, lalu pilih printernya di daftar. Pilih OK saat Android meminta akses USB. Android bisa memintanya lagi setelah kabel dicabut atau tablet dimatikan.';

  @override
  String get printerUsbRefresh => 'Muat ulang daftar';

  @override
  String get printerUsbNoneFound =>
      'Tidak ada printer USB yang terbaca. Pastikan kabel tercolok dan printer menyala, lalu muat ulang daftar. Kalau tetap kosong, coba kabel lain dan pastikan port tablet mendukung USB OTG.';

  @override
  String get printerUsbUnnamed => 'Printer USB';

  @override
  String get printerUsbNotFound =>
      'Printer USB tidak terbaca. Pastikan kabel tercolok dan printer menyala, lalu coba lagi. Kalau tetap tidak terbaca, pilih ulang printernya di Menu > Printer.';

  @override
  String get printerUsbPermissionDenied =>
      'Akses ke printer USB ditolak. Coba lagi, lalu pilih OK saat Android meminta akses USB.';

  @override
  String get printerUsbBusy =>
      'Printer USB terbaca, tapi tidak bisa dibuka. Tutup aplikasi kasir lain yang memakai printer ini, lalu cabut dan colok lagi kabelnya.';

  @override
  String get printerUsbNotPrinter =>
      'Perangkat USB ini bukan printer struk. Pilih perangkat lain di daftar.';

  @override
  String get printerUsbPrintFailed =>
      'Cetakan gagal terkirim utuh ke printer USB. Cek kertas dan penutup printer, lalu matikan dan nyalakan printer sebelum mencetak ulang. Kalau terus gagal dan \"Cetak logo\" menyala, coba matikan.';

  @override
  String get printerLanTitle => 'Sambungkan printer LAN';

  @override
  String get printerLanDesc =>
      'Tablet dan printer harus tersambung ke jaringan yang sama, misalnya router yang sama. Alamat IP printer biasanya tercetak di halaman tes bawaannya. Atur IP tetap di printer supaya alamatnya tidak berubah.';

  @override
  String get printerLanHost => 'Alamat IP';

  @override
  String get printerLanPort => 'Port';

  @override
  String get printerLanHostInvalid => 'Isi alamat IP seperti 192.168.1.50.';

  @override
  String get printerLanPortInvalid =>
      'Isi port dengan angka 1 sampai 65535. Kebanyakan printer memakai 9100.';

  @override
  String get printerLanConnect => 'Sambungkan';

  @override
  String get printerLanUnreachable =>
      'Printer LAN tidak menjawab. Pastikan printer menyala, kabel jaringannya tercolok, dan tablet ada di jaringan yang sama. Kalau alamat IP printer berubah, ganti di Menu > Printer.';

  @override
  String get printerLanRefused =>
      'Ada perangkat di alamat itu, tapi sambungannya ditolak. Cek alamat IP dan port, pastikan printer tidak sedang dipakai perangkat lain, lalu coba lagi.';

  @override
  String get printerLanPrintFailed =>
      'Cetakan gagal terkirim utuh ke printer LAN. Cek kertas, penutup printer, dan kabel jaringan, lalu matikan dan nyalakan printer sebelum mencetak ulang. Kalau terus gagal dan \"Cetak logo\" menyala, coba matikan.';

  @override
  String get printerPrintSuccess => 'Laporan terkirim ke printer';

  @override
  String get printerPrintShiftReport => 'Cetak Laporan';

  @override
  String get posActiveShift => 'Shift Aktif';

  @override
  String get posNoActiveShift => 'Tidak ada shift aktif';

  @override
  String get posShiftNumber => 'Nomor Shift';

  @override
  String get posOpenedAt => 'Dibuka Pada';

  @override
  String get posOpeningCash => 'Kas Awal';

  @override
  String get posTotalSales => 'Total Penjualan';

  @override
  String get posTotalTransactions => 'Total Transaksi';

  @override
  String get posExpectedCash => 'Kas Seharusnya';

  @override
  String get posShiftRequired => 'Shift Diperlukan';

  @override
  String get posShiftRequiredDesc =>
      'Anda harus membuka shift sebelum dapat bertransaksi.';

  @override
  String get posShiftAlreadyOpen => 'Shift Masih Terbuka';

  @override
  String get posShiftAlreadyOpenDesc =>
      'Sudah ada shift terbuka di outlet ini. Lanjutkan shift tersebut, atau tutup dulu sebelum memulai yang baru.';

  @override
  String get posShiftAlreadyOpenStaleDesc =>
      'Shift ini masih terbuka. Periksa dulu, lalu lanjutkan atau tutup shift tersebut.';

  @override
  String posContinueShift(String number) {
    return 'Lanjutkan Shift $number';
  }

  @override
  String get posShiftHeldByAnother => 'Shift Dipegang Kasir Lain';

  @override
  String posShiftHeldByAnotherDesc(String number, String cashier) {
    return 'Shift $number dibuka oleh $cashier dan belum ditutup. Minta kasir tersebut menutupnya.';
  }

  @override
  String posShiftHeldByAnotherNoOverride(String cashier) {
    return 'Minta $cashier menutup shiftnya, atau atasan yang memiliki izin Override Shift Kasir.';
  }

  @override
  String get posOverrideCloseShift => 'Tutup Shift (Override)';

  @override
  String posOverrideCloseNotice(String cashier) {
    return 'Anda akan menutup shift milik $cashier. Catatan wajib diisi.';
  }

  @override
  String get posOverrideNoteRequired =>
      'Menutup shift kasir lain wajib disertai catatan alasan';

  @override
  String get posUnknownCashier => 'Tidak diketahui';

  @override
  String get posOpenShift => 'Buka Shift';

  @override
  String get posOpenShiftSuccess => 'Shift berhasil dibuka';

  @override
  String get posCloseShift => 'Tutup Shift';

  @override
  String get posCloseShiftSuccess => 'Shift berhasil ditutup';

  @override
  String get posShiftSummary => 'Ringkasan Shift';

  @override
  String get posShiftDetail => 'Detail Shift';

  @override
  String get posShiftOpen => 'Shift Terbuka';

  @override
  String get posShiftClosed => 'Shift Tertutup';

  @override
  String get posClosedAt => 'Ditutup Pada';

  @override
  String get posOutlet => 'Outlet';

  @override
  String get posNotes => 'Catatan';

  @override
  String get posTransactions => 'Transaksi';

  @override
  String get posEmptyTransactions => 'Belum ada transaksi';

  @override
  String get posSalesByMethod => 'Penjualan per Metode';

  @override
  String get posShiftReportTitle => 'LAPORAN TUTUP SHIFT';

  @override
  String get posPrintedAt => 'Dicetak';

  @override
  String get receiptTitle => 'Struk Penjualan';

  @override
  String get receiptPrint => 'Cetak struk';

  @override
  String get receiptSent => 'Struk terkirim ke printer';

  @override
  String get receiptLoadFailed => 'Struk belum bisa dimuat. Coba lagi.';

  @override
  String get receiptPaymentMethod => 'Metode';

  @override
  String get receiptVoided => '*** TRANSAKSI DIBATALKAN ***';

  @override
  String get billPrint => 'Cetak Tagihan';

  @override
  String get billTitle => 'TAGIHAN - BELUM DIBAYAR';

  @override
  String get billSent => 'Tagihan terkirim ke printer';

  @override
  String posPrintCategoryTicket(String category) {
    return 'Cetak $category';
  }

  @override
  String get posUncategorized => 'Tanpa Kategori';

  @override
  String get receiptNoItems => 'Tidak ada rincian barang';

  @override
  String receiptPaidBy(String method) {
    return 'Bayar ($method)';
  }

  @override
  String get posPaymentsByMethod => 'Pembayaran per Metode';

  @override
  String get posTotal => 'Total';

  @override
  String get posDepositSection => 'Setoran';

  @override
  String get posCashSalesLabel => 'Pembayaran Tunai';

  @override
  String get posTotalDeposit => 'Total Setoran';

  @override
  String get posNonCashPayments => 'Pembayaran Non Tunai';

  @override
  String get posNoNonCashPayments =>
      'Tidak ada pembayaran non tunai di shift ini';

  @override
  String get posProductsSoldTitle => 'Rincian Produk';

  @override
  String get posProductsSoldTotal => 'Total Rincian Produk';

  @override
  String get posCountedCash => 'Kas Dihitung';

  @override
  String get posVariance => 'Selisih';

  @override
  String get posVarianceNote => 'Catatan selisih wajib diisi bila ada selisih';

  @override
  String get posVarianceReason => 'Alasan Selisih';

  @override
  String get posShiftNotesPlaceholder => 'Catatan shift...';

  @override
  String get posCashier => 'Kasir';

  @override
  String get posLoading => 'Memuat...';

  @override
  String get posCashMovement => 'Mutasi Kas';

  @override
  String get posCashMovements => 'Mutasi Kas Laci';

  @override
  String get posNoCashMovements => 'Tidak ada mutasi kas';

  @override
  String get posCashIn => 'Kas Masuk';

  @override
  String get posCashOut => 'Kas Keluar';

  @override
  String get posCashDrop => 'Setor Kas';

  @override
  String get posAmount => 'Jumlah';

  @override
  String get posCashInTotal => 'Total Kas Masuk';

  @override
  String get posCashOutTotal => 'Total Kas Keluar';

  @override
  String get posCashMovementReason => 'Keterangan / Barang yang Dibeli';

  @override
  String get posCashMovementReasonPlaceholder => 'misal: beli galon air minum';

  @override
  String get posCashMovementAccount => 'Akun (opsional)';

  @override
  String get posCashMovementAccountRequired => 'Akun';

  @override
  String get posCashMovementProduct => 'Barang (opsional)';

  @override
  String get posCashMovementSelectProduct => '-- Pilih Barang --';

  @override
  String get posCashMovementNoProduct => 'Barang tidak ditemukan';

  @override
  String get posCashMovementSuccess => 'Mutasi kas berhasil dicatat';

  @override
  String get posSelectTenderAccount => 'Pilih akun kas/bank';

  @override
  String get posSearchTenderAccount => 'Cari akun...';

  @override
  String get posNoTenderAccount => 'Akun tidak ditemukan';

  @override
  String get posSearchProduct => 'Cari produk, SKU, atau barcode...';

  @override
  String get posAllCategories => 'Semua';

  @override
  String get posNoProducts => 'Tidak ada produk';

  @override
  String get posNoProductsDesc =>
      'Coba kata kunci lain atau pilih kategori lain';

  @override
  String get posCatalogLoadFailed =>
      'Gagal memuat katalog. Periksa koneksi lalu coba lagi.';

  @override
  String get posOutOfStock => 'Habis';

  @override
  String get posNotFound => 'Tidak ditemukan';

  @override
  String get posCart => 'Keranjang';

  @override
  String posItemCount(int count) {
    return '$count barang';
  }

  @override
  String get posCartEmpty => 'Keranjang kosong';

  @override
  String get posCartEmptyDesc =>
      'Scan barcode atau cari produk untuk menambah ke keranjang';

  @override
  String get posClearCart => 'Kosongkan';

  @override
  String get posClearCartConfirm => 'Kosongkan keranjang?';

  @override
  String get posClearCartConfirmDesc =>
      'Semua barang di keranjang akan dihapus.';

  @override
  String get posRemoveItem => 'Hapus Item';

  @override
  String get posQty => 'Qty';

  @override
  String get posSubtotal => 'Subtotal';

  @override
  String get posDiscount => 'Diskon';

  @override
  String posDiscountPercent(String percent) {
    return 'Diskon ($percent%)';
  }

  @override
  String get posDiscountAmount => 'Diskon (Rp)';

  @override
  String get posLineDiscount => 'Diskon Baris';

  @override
  String get posBillDiscount => 'Diskon Nota';

  @override
  String get posTax => 'Pajak';

  @override
  String get posGrandTotal => 'Grand Total';

  @override
  String get posViewCart => 'Lihat Keranjang';

  @override
  String get posTransactionDetail => 'Detail Transaksi';

  @override
  String get posAddTransactionDetail => 'Tambah detail transaksi';

  @override
  String get posCustomer => 'Pelanggan';

  @override
  String get posNoCustomer => 'Tanpa Pelanggan';

  @override
  String get posSearchCustomer => 'Cari pelanggan...';

  @override
  String get posCustomerMemo => 'Catatan Pelanggan';

  @override
  String get posCustomerMemoPlaceholder => 'misal: Budi, take away';

  @override
  String get posTableNumber => 'No. Meja';

  @override
  String get posTableNumberPlaceholder => 'misal: 12';

  @override
  String get posQueueNumber => 'No. Antrian';

  @override
  String get posQueueNumberPlaceholder => 'misal: 45';

  @override
  String get posHoldOrder => 'Tahan';

  @override
  String get posHoldLabel => 'Nama/Keterangan';

  @override
  String get posHoldLabelPlaceholder => 'mis. Bu Sri, meja 4';

  @override
  String get posHoldSuccess => 'Transaksi ditahan';

  @override
  String get posHeldOrders => 'Transaksi Ditahan';

  @override
  String get posNoHeldOrders => 'Tidak ada transaksi ditahan';

  @override
  String get posResumeOrder => 'Lanjutkan';

  @override
  String get posDropOrder => 'Buang';

  @override
  String get posPay => 'Bayar';

  @override
  String get posPaying => 'Memproses...';

  @override
  String get posPayment => 'Pembayaran';

  @override
  String get posAddTender => 'Tambah Metode';

  @override
  String get posRemoveTender => 'Hapus metode';

  @override
  String get posTenderMethodCASH => 'Tunai';

  @override
  String get posTenderMethodTRANSFER => 'Transfer';

  @override
  String get posTenderMethodEDC => 'EDC';

  @override
  String get posTenderMethodQRIS => 'QRIS';

  @override
  String get posTenderMethodKOMPLIMEN => 'Komplimen';

  @override
  String get posTenderMethodGIRO => 'Giro';

  @override
  String get posTenderAmount => 'Jumlah Pembayaran';

  @override
  String get posTenderReference => 'Memo';

  @override
  String get posCashTendered => 'Bayar';

  @override
  String get posExactAmount => 'Uang Pas';

  @override
  String get posPaidAmount => 'Terbayar';

  @override
  String get posRemaining => 'Sisa';

  @override
  String get posChangeDue => 'Kembalian';

  @override
  String get posConfirmPayment => 'Selesaikan';

  @override
  String get posTenderOverpaidNonCash =>
      'Pembayaran non-tunai tidak boleh melebihi total belanja. Kembalian hanya dari tunai.';

  @override
  String get posTenderEmptyCart => 'Keranjang masih kosong';

  @override
  String get posInsufficientCash =>
      'Pembayaran belum menutup tagihan. Tambahkan kekurangannya.';

  @override
  String get posPaymentSuccess => 'Pembayaran berhasil';

  @override
  String get posChangeTitle => 'Kembalian';

  @override
  String get posNewSale => 'Transaksi Baru';

  @override
  String get posReceiptNumber => 'No. Transaksi';

  @override
  String get posReceiptTemporary => 'SEMENTARA';

  @override
  String posReceiptTemporaryCode(String code) {
    return 'SEMENTARA - Kode $code';
  }

  @override
  String get posQueuedRef => 'Kode';

  @override
  String get posOfflineNotSaved =>
      'Belum terkirim ke server. Penjualan sudah tersimpan di tablet ini dan akan dikirim otomatis begitu ada koneksi.';

  @override
  String get posCheckoutStorageFailed =>
      'Penjualan tidak bisa disimpan di tablet ini. Uang belum tercatat — jangan serahkan barang. Coba lagi.';

  @override
  String get queueTitle => 'Penjualan tertunda';

  @override
  String get queueSendNow => 'Kirim sekarang';

  @override
  String get queueEmpty => 'Semua penjualan sudah terkirim.';

  @override
  String get queueLoadFailed =>
      'Antrian tidak bisa dibaca. Periksa penyimpanan tablet ini, lalu coba lagi.';

  @override
  String get queueStatusPending => 'Menunggu';

  @override
  String get queueStatusFailed => 'Gagal';

  @override
  String get queueRetry => 'Ulangi';

  @override
  String get queueDiscard => 'Buang';

  @override
  String get queueDiscardTitle => 'Buang penjualan ini?';

  @override
  String get queueDiscardDesc =>
      'Barang sudah keluar dari toko. Membuang tanpa mengirim membuat catatan kas berkurang dari uang yang sebenarnya diterima.';

  @override
  String get queueOpenDetail => 'Lihat rincian';

  @override
  String get menuQueueTitle => 'Penjualan tertunda';

  @override
  String menuQueueCount(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count menunggu dikirim',
    );
    return '$_temp0';
  }

  @override
  String get menuQueueEmpty => 'Semua sudah terkirim.';

  @override
  String get posCheckoutRejected => 'Penjualan tidak tercatat';

  @override
  String get posPaymentFailed => 'Penjualan belum bisa dikirim. Coba lagi.';

  @override
  String get tillDetailAdd => 'Tambah detail transaksi';

  @override
  String tillDetailCustomer(String name) {
    return 'Pelanggan: $name';
  }

  @override
  String tillDetailMemo(String memo) {
    return 'Catatan: $memo';
  }

  @override
  String tillDetailTable(String number) {
    return 'Meja: $number';
  }

  @override
  String tillDetailQueue(String number) {
    return 'Antrian: $number';
  }

  @override
  String get tillDetailDone => 'Selesai';

  @override
  String get tillDetailSelectCustomer => 'Pilih pelanggan';

  @override
  String get tillDetailClearCustomer => 'Hapus pelanggan';

  @override
  String get tillDetailCustomerNone => 'Tidak ada pelanggan ditemukan.';

  @override
  String get tillDetailCustomerFailed =>
      'Belum bisa membaca daftar pelanggan. Periksa koneksi lalu coba lagi.';

  @override
  String get tillDetailCreateFailed =>
      'Pelanggan belum bisa disimpan. Coba lagi.';

  @override
  String get tillDetailCreateNoAnswer =>
      'Belum bisa menghubungi server. Periksa koneksi lalu coba lagi.';

  @override
  String get uiPrevious => 'Sebelumnya';

  @override
  String get uiNext => 'Berikutnya';

  @override
  String get menuShiftDetail => 'Detail shift';

  @override
  String get menuShiftHistory => 'Riwayat shift';

  @override
  String get shiftHistoryTitle => 'Riwayat Shift';

  @override
  String get shiftHistoryAll => 'Semua';

  @override
  String get shiftHistoryEmpty => 'Belum ada shift.';

  @override
  String get shiftHistoryLoadFailed =>
      'Riwayat shift belum bisa dimuat. Periksa koneksi, lalu coba lagi.';

  @override
  String get saleDetailTitle => 'Detail penjualan';

  @override
  String get saleDetailLoadFailed =>
      'Detail penjualan belum bisa dibaca. Periksa koneksi, lalu coba lagi.';

  @override
  String get saleDetailVoided => 'Penjualan ini dibatalkan.';

  @override
  String get saleDetailCashier => 'Kasir';

  @override
  String get saleDetailNoItems =>
      'Rincian barang tidak tersedia untuk penjualan ini.';

  @override
  String get saleDetailUnknownProduct => 'Barang tidak dikenal';

  @override
  String get saleDetailTax => 'Pajak';

  @override
  String get saleDetailPayments => 'Pembayaran';

  @override
  String get saleDetailTendered => 'Uang diterima';

  @override
  String get saleDetailNotes => 'Catatan';

  @override
  String get shiftDetailTitle => 'Detail shift';

  @override
  String get shiftDetailOpen => 'Terbuka';

  @override
  String get shiftDetailClosed => 'Ditutup';

  @override
  String get shiftDetailNone =>
      'Tidak ada shift yang terbuka. Buka shift dari layar kasir.';

  @override
  String shiftDetailHeldDesc(String number, String cashier) {
    return 'Shift $number dibuka oleh $cashier. Rinciannya hanya tampil untuk kasir itu, atau atasan dengan izin Override Shift Kasir.';
  }

  @override
  String get shiftDetailLoadFailed =>
      'Rincian shift belum bisa dibaca. Periksa koneksi, lalu coba lagi.';

  @override
  String get shiftDetailClosedAtLabel => 'Ditutup pada';

  @override
  String get shiftDetailOutletLabel => 'Outlet';

  @override
  String get shiftDetailFiguresTitle => 'Hitungan kas';

  @override
  String get shiftDetailTransactions => 'Jumlah transaksi';

  @override
  String get shiftDetailTotalSales => 'Total penjualan';

  @override
  String get shiftDetailOpeningCash => 'Modal awal';

  @override
  String get shiftDetailCashIn => 'Kas masuk';

  @override
  String get shiftDetailCashOut => 'Kas keluar';

  @override
  String get shiftDetailCashDrop => 'Setoran';

  @override
  String get shiftDetailCashOutAndDrop => 'Kas keluar dan setoran';

  @override
  String get shiftDetailExpectedCash => 'Kas yang seharusnya ada';

  @override
  String get shiftDetailCountedCash => 'Kas terhitung';

  @override
  String shiftDetailVarianceShort(String amount) {
    return 'Kurang $amount';
  }

  @override
  String shiftDetailVarianceOver(String amount) {
    return 'Lebih $amount';
  }

  @override
  String get shiftDetailVarianceNone => 'Pas';

  @override
  String get shiftDetailVarianceLabel => 'Selisih';

  @override
  String get shiftDetailByMethodTitle => 'Penjualan per metode';

  @override
  String get shiftDetailNoSales => 'Belum ada penjualan di shift ini.';

  @override
  String get shiftDetailNotes => 'Catatan';

  @override
  String get shiftDetailTabFigures => 'Ringkasan';

  @override
  String get shiftDetailTabSales => 'Transaksi';

  @override
  String get shiftDetailTabMovements => 'Mutasi kas';

  @override
  String get shiftDetailSaleVoided => 'Dibatalkan';

  @override
  String get shiftDetailMoreFailed =>
      'Belum bisa memuat lebih banyak. Ketuk untuk mencoba lagi.';

  @override
  String get shiftDetailNoMovements =>
      'Belum ada kas masuk atau keluar di shift ini.';

  @override
  String get closeShiftTitle => 'Tutup shift';

  @override
  String get closeShiftLoadFailed =>
      'Menutup shift butuh koneksi ke server. Periksa internet, lalu coba lagi.';

  @override
  String closeShiftOverrideNotice(String cashier) {
    return 'Anda menutup shift milik $cashier. Catatan wajib diisi.';
  }

  @override
  String get closeShiftNotesLabel => 'Catatan';

  @override
  String get closeShiftNoteNeededVariance =>
      'Drawer tidak sama dengan hitungan. Tulis alasannya sebelum menutup.';

  @override
  String get closeShiftNoteNeededOverride =>
      'Anda bukan pemegang shift ini. Tulis alasan menutupnya sebelum menutup.';

  @override
  String get closeShiftNoteOptional => 'Boleh dikosongkan';

  @override
  String get closeShiftButton => 'Tutup shift';

  @override
  String get closeShiftClosing => 'Menutup shift…';

  @override
  String get closeShiftDone => 'Shift ditutup.';

  @override
  String get closeShiftRefused => 'Shift belum bisa ditutup.';

  @override
  String get closeShiftUncertain =>
      'Belum ada jawaban pasti dari server, jadi shift mungkin sudah tertutup. Periksa dulu sebelum mencoba menutup lagi.';

  @override
  String get shiftCloseCheckingQueue =>
      'Memeriksa penjualan yang belum terkirim…';

  @override
  String shiftCloseBlockedByQueue(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other:
          '$count penjualan di outlet ini belum terkirim. Ketuk untuk membuka Penjualan tertunda.',
    );
    return '$_temp0';
  }

  @override
  String shiftCloseBlockedByShiftQueue(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other:
          '$count penjualan shift ini belum terkirim. Ketuk untuk membuka Penjualan tertunda.',
    );
    return '$_temp0';
  }

  @override
  String get shiftHistoryOpenShiftsTitle => 'Shift terbuka di outlet ini';

  @override
  String get shiftHistoryOpenShiftsDesc =>
      'Semua kasir yang masih memegang shift. Buka satu shift untuk melihat rinciannya atau menutupnya.';

  @override
  String shiftHistoryOpenedAt(String time) {
    return 'Buka $time';
  }

  @override
  String shiftHistoryTransactions(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count transaksi',
    );
    return '$_temp0';
  }

  @override
  String shiftHistoryOpenShiftsTotal(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'Gabungan $count shift',
    );
    return '$_temp0';
  }

  @override
  String shiftHistoryOpenShiftRowLabel(String number, String cashier) {
    return 'Buka shift $number milik $cashier';
  }

  @override
  String get shiftHistoryCashierAll => 'Semua kasir';

  @override
  String get shiftHistoryCashierClear => 'Hapus filter kasir';

  @override
  String get shiftHistorySearchCashier => 'Cari kasir...';

  @override
  String get shiftHistorySearch => 'Cari nomor shift atau kasir';

  @override
  String get shiftHistorySearchClear => 'Hapus pencarian';

  @override
  String get shiftHistoryDatesAll => 'Semua tanggal';

  @override
  String get shiftHistoryDatesClear => 'Hapus filter tanggal';

  @override
  String get shiftHistoryNoMatch =>
      'Tidak ada shift yang cocok dengan pencarian atau filter.';

  @override
  String get cashMovementTitle => 'Catat kas masuk atau keluar';

  @override
  String get cashMovementAmount => 'Jumlah';

  @override
  String get cashMovementReasonRequired => 'Alasan (wajib)';

  @override
  String get cashMovementReasonHint => 'Misalnya: beli galon air';

  @override
  String get cashMovementAccount => 'Akun';

  @override
  String get cashMovementAccountRequired => 'Akun (wajib)';

  @override
  String get cashMovementAccountNone => 'Pilih akun';

  @override
  String get cashMovementAccountSearch => 'Cari akun';

  @override
  String get cashMovementAccountEmpty => 'Akun tidak ditemukan.';

  @override
  String get cashMovementAccountFailed =>
      'Akun belum bisa dibaca. Periksa koneksi, lalu coba lagi.';

  @override
  String get cashMovementSettingsFailed =>
      'Pengaturan kas belum bisa dibaca, jadi catatan belum bisa disimpan. Periksa koneksi, lalu coba lagi.';

  @override
  String get cashMovementDone => 'Kas tercatat.';

  @override
  String get cashMovementRefused => 'Catatan kas belum bisa disimpan.';

  @override
  String get cashMovementUncertain =>
      'Belum ada jawaban pasti dari server, jadi catatan ini mungkin sudah tersimpan. Periksa daftar Mutasi kas sebelum mencoba lagi.';

  @override
  String get tillHold => 'Tahan';

  @override
  String get tillHoldTitle => 'Tahan keranjang';

  @override
  String get tillHoldNameLabel => 'Nama (boleh kosong)';

  @override
  String get tillHoldNameHint => 'Misalnya: Meja 4';

  @override
  String get tillHoldDone => 'Keranjang ditahan.';

  @override
  String get tillHoldNotStored =>
      'Keranjang belum bisa disimpan di tablet ini, jadi tidak ditahan. Isinya tetap di layar.';

  @override
  String get tillResumeNotStored =>
      'Keranjang yang sedang tampil belum bisa disimpan, jadi keranjang lain tidak dibuka. Isinya tetap di layar.';

  @override
  String get tillHeld => 'Ditahan';

  @override
  String tillHeldCount(int count) {
    return 'Ditahan ($count)';
  }

  @override
  String get heldTitle => 'Keranjang ditahan';

  @override
  String get heldEmpty => 'Tidak ada keranjang yang ditahan.';

  @override
  String get heldResume => 'Lanjutkan';

  @override
  String get heldDrop => 'Buang';

  @override
  String get heldDropTitle => 'Buang keranjang ini?';

  @override
  String heldDropDesc(String label) {
    return 'Isi keranjang $label akan hilang dan tidak bisa dikembalikan.';
  }

  @override
  String get updateReadyMessage =>
      'Pembaruan siap. Restart aplikasi untuk menerapkannya.';

  @override
  String get nativeUpdateReadyMessage => 'Versi baru siap dipasang.';

  @override
  String get nativeUpdateAction => 'Pasang';

  @override
  String get shiftLeaveTitle => 'Shift masih aktif';

  @override
  String shiftLeaveDesc(String number) {
    return 'Shift $number belum ditutup. Anda tetap boleh keluar dari aplikasi, tapi tutup shift di akhir jam kerja agar kas laci cocok dengan laporan.';
  }

  @override
  String get shiftLeaveStay => 'Kembali ke kasir';

  @override
  String get shiftLeaveConfirm => 'Tetap keluar';

  @override
  String menuSignOutShiftOpen(String number) {
    return 'Shift $number belum ditutup. Bila jam kerja Anda sudah selesai, tutup shift dulu agar kas laci cocok dengan laporan.';
  }

  @override
  String get shiftLeaveExitFailed => 'Aplikasi tidak bisa ditutup. Coba lagi.';

  @override
  String shiftLeaveNoticeBody(String number) {
    return 'Shift $number belum ditutup. Tutup shift di akhir jam kerja agar kas laci cocok dengan laporan.';
  }

  @override
  String get quickProductButton => 'Produk Baru';

  @override
  String quickProductAddNamed(String q) {
    return 'Tambah produk \"$q\"';
  }

  @override
  String get quickProductTitle => 'Tambah Produk dari Kasir';

  @override
  String get quickProductName => 'Nama produk';

  @override
  String get quickProductNamePh => 'Contoh: Es Teh Manis';

  @override
  String get quickProductPrice => 'Harga jual';

  @override
  String get quickProductUnit => 'Satuan';

  @override
  String get quickProductUnitPcsNew => 'PCS (dibuat saat disimpan)';

  @override
  String get quickProductHint =>
      'Disimpan sebagai produk tanpa stok. Admin bisa melengkapi kategori, jenis, dan akunnya nanti.';

  @override
  String get quickProductSave => 'Simpan & Masukkan Keranjang';

  @override
  String quickProductAdded(String name) {
    return '$name masuk ke keranjang';
  }

  @override
  String get quickProductUnitsFailed =>
      'Daftar satuan tidak bisa dimuat. Produk tetap bisa disimpan dengan PCS.';

  @override
  String get quickCustomerTitle => 'Tambah Pelanggan';

  @override
  String get quickCustomerAdd => 'Tambah pelanggan';

  @override
  String quickCustomerAddNamed(String q) {
    return 'Tambah pelanggan \"$q\"';
  }

  @override
  String get quickCustomerName => 'Nama pelanggan';

  @override
  String get quickCustomerNamePh => 'Contoh: Budi Santoso';

  @override
  String get quickCustomerPhone => 'Telepon/HP';

  @override
  String get quickCustomerPhonePh => '08123456789';

  @override
  String get quickCustomerEmail => 'Email';

  @override
  String get quickCustomerEmailPh => 'nama@contoh.id';

  @override
  String get quickCustomerSave => 'Simpan & Pilih Pelanggan';

  @override
  String get quickNameRequired => 'Nama wajib diisi';

  @override
  String get posNote => 'Catatan';

  @override
  String get tillLineNote => 'Catatan menu';

  @override
  String tillLineNoteFor(String name) {
    return 'Catatan untuk $name';
  }

  @override
  String get tillLineNoteLabel => 'Catatan';

  @override
  String get tillLineNoteHint => 'Contoh: tidak pedas, tanpa es';

  @override
  String get tillBillDiscount => 'Diskon Nota';

  @override
  String get tillBillDiscountMode => 'Jenis diskon nota';

  @override
  String get tillBillDiscountAmount => 'Rp';

  @override
  String get tillBillDiscountPercent => '%';

  @override
  String tillBillDiscountPercentRow(String percent) {
    return 'Diskon Nota ($percent%)';
  }

  @override
  String get tillBillDiscountAdd => 'Tambah';

  @override
  String get tillBillDiscountEdit => 'Ubah diskon nota';

  @override
  String get tillMoreActions =>
      'Lainnya: pecah nota, pindah barang, dan cetak tiket dapur';

  @override
  String get tillMoreActionsShort => 'Lainnya';

  @override
  String get tillLineDiscount => 'Diskon Baris';

  @override
  String tillLineDiscountFor(String name) {
    return 'Diskon untuk $name';
  }

  @override
  String get tillLineDiscountPercent => 'Diskon (%)';

  @override
  String get tillLineDiscountAmount => 'Diskon (Rp)';

  @override
  String tillLineDiscountValue(String value) {
    return 'Diskon: $value';
  }

  @override
  String get tillSplitBill => 'Pecah Nota';

  @override
  String get tillSplitBillTitle => 'Pecah Nota';

  @override
  String get tillSplitBillDesc =>
      'Pilih menu yang dibayar sekarang. Sisanya tetap di keranjang untuk pembayar berikutnya.';

  @override
  String get tillSplitBillSelectAll => 'Semua';

  @override
  String tillSplitBillSelectAllLabel(String name) {
    return 'Pilih semua $name';
  }

  @override
  String tillSplitBillDecrease(String name) {
    return 'Kurangi $name';
  }

  @override
  String tillSplitBillIncrease(String name) {
    return 'Tambah $name';
  }

  @override
  String get tillSplitBillSubtotal => 'Subtotal bagian ini';

  @override
  String get tillSplitBillDiscountShare => 'Bagian diskon nota';

  @override
  String get tillSplitBillTotal => 'Total bagian ini';

  @override
  String get tillSplitBillPay => 'Bayar bagian ini';

  @override
  String get tillSplitBillNoneHint => 'Pilih minimal satu menu.';

  @override
  String get tillSplitBillAllHint =>
      'Semua menu terpilih. Itu sama dengan membayar seluruh nota, jadi pakai tombol Bayar.';

  @override
  String tillSplitBillPartPaid(String count) {
    return 'Bagian ini sudah dibayar. Sisa $count menu tetap di keranjang.';
  }

  @override
  String get posContinueRemaining => 'Lanjut ke sisa nota';

  @override
  String get tillMoveLines => 'Pindah barang';

  @override
  String get tillMoveLinesTitle => 'Pindah barang ke nota lain';

  @override
  String get tillMoveLinesDesc =>
      'Pilih barang yang dipindah dari keranjang ini. Diskon nota tidak ikut pindah; diskon per barang ikut sesuai jumlahnya.';

  @override
  String get tillMoveLinesTarget => 'Pindah ke';

  @override
  String get tillMoveLinesNewBasket => 'Nota baru';

  @override
  String get tillMoveLinesNewName => 'Nama nota baru';

  @override
  String get tillMoveLinesNewNameHint => 'Kosongkan untuk memakai jam sekarang';

  @override
  String get tillMoveLinesNoneHint => 'Pilih minimal satu barang.';

  @override
  String get tillMoveLinesAllHint =>
      'Semua barang dipindah, jadi keranjang ini kosong.';

  @override
  String get tillMoveLinesConfirm => 'Pindahkan';

  @override
  String tillMoveLinesDone(String count, String label) {
    return '$count barang dipindah ke nota \"$label\".';
  }

  @override
  String get tillMoveLinesTargetMissing =>
      'Nota tujuan sudah tidak ada di daftar ditahan, jadi tidak ada barang yang dipindah.';

  @override
  String get tillMoveLinesNotStored =>
      'Barang belum bisa dipindah karena tablet gagal menyimpan. Isi keranjang tidak berubah.';

  @override
  String get heldMerge => 'Gabungkan';

  @override
  String get heldMergeConfirm => 'Gabungkan nota';

  @override
  String get heldMergeNeedsCart =>
      'Gabungkan aktif setelah keranjang berisi barang. Untuk membuka nota, pakai Lanjutkan.';

  @override
  String get heldMergeTitle => 'Gabungkan nota ke keranjang ini?';

  @override
  String heldMergeDesc(String label) {
    return 'Semua barang di nota \"$label\" dipindah ke keranjang ini. Nota \"$label\" lalu dihapus dari daftar ditahan.';
  }

  @override
  String heldMergeDropsDiscount(String label, String discount) {
    return 'Diskon nota \"$label\" sebesar $discount tidak ikut. Yang dipakai tetap diskon keranjang ini.';
  }

  @override
  String heldMergeDropsCustomer(String label) {
    return 'Pelanggan nota \"$label\" berbeda dengan pelanggan keranjang ini, jadi pelanggan nota itu tidak dipakai.';
  }

  @override
  String tillMergeDone(String label) {
    return 'Nota \"$label\" sudah digabung ke keranjang ini.';
  }

  @override
  String tillMergeGone(String label) {
    return 'Nota \"$label\" sudah tidak ada di daftar ditahan, jadi tidak ada yang digabung.';
  }

  @override
  String get tillMergeNotStored =>
      'Nota belum bisa digabung karena tablet gagal menyimpan. Keranjang dan nota tahan tidak berubah.';

  @override
  String get receiptTaxIncludedNote => 'Termasuk PPN';

  @override
  String receiptDiscountDetail(String detail) {
    return 'Diskon ($detail)';
  }

  @override
  String receiptInitialDiscountCustomer(String value) {
    return 'Diskon pelanggan $value';
  }

  @override
  String receiptInitialDiscountProduct(String value) {
    return 'Diskon barang $value';
  }

  @override
  String receiptInitialDiscountCategory(String category, String value) {
    return 'Diskon $category $value';
  }

  @override
  String get tillTotalsDetail => 'Rincian';

  @override
  String get tillTotalsSummaryOpen => 'Lihat rincian total';

  @override
  String tillBillDiscountTooLarge(String total) {
    return 'Diskon nota harus lebih kecil dari total belanja $total. Untuk memberi gratis, simpan tanpa diskon ini lalu bayar dengan Komplimen.';
  }

  @override
  String get tillBillDiscountRemove => 'Hapus diskon';

  @override
  String get tillBillDiscountPreview => 'Potongan';

  @override
  String get tillBillDiscountAllExclusive =>
      'Semua barang sudah kena promo yang tidak bisa digabung, jadi nota ini tidak bisa diberi diskon tambahan.';

  @override
  String tillBillDiscountPromoLocked(String name) {
    return 'Sudah kena promo $name, jadi nota ini tidak bisa diberi diskon tambahan.';
  }

  @override
  String tillBillDiscountCapped(String amount) {
    return 'Diskon nota paling besar $amount, karena barang lain sudah kena promo yang tidak bisa digabung.';
  }

  @override
  String get tillPromoShort => 'Promo';

  @override
  String get tillPromoTransaction => 'Promo Transaksi';

  @override
  String get tillPromoTransactionDesc =>
      'Promo yang dipakai bila syaratnya terpenuhi. Periksa syaratnya dulu, lalu pilih Gunakan.';

  @override
  String get tillPromoUse => 'Gunakan';

  @override
  String get tillPromoCancel => 'Batalkan';

  @override
  String tillPromoApplied(String amount) {
    return 'Dipakai · $amount';
  }

  @override
  String tillPromoExclusiveLocked(String name) {
    return 'Sudah kena promo $name, jadi barang ini tidak bisa diberi diskon tambahan.';
  }

  @override
  String get tillPromoTransactionAvailable =>
      'Promo Transaksi, ada promo yang bisa dipakai';

  @override
  String get tillPromoTransactionInUse =>
      'Promo Transaksi, ada promo terpasang';

  @override
  String get tillPromoTransactionInUseAvailable =>
      'Promo Transaksi, ada promo terpasang dan ada promo lain yang bisa dipakai';

  @override
  String get tillLineDiscountPromoAvailable =>
      'Diskon Baris, ada promo untuk barang ini';

  @override
  String get tillLineDiscountInUse => 'Diskon Baris, sudah ada diskon';

  @override
  String get tillLineDiscountInUsePromoAvailable =>
      'Diskon Baris, sudah ada diskon dan ada promo lain untuk barang ini';

  @override
  String get tillLineNoteFilled => 'Catatan baris, sudah diisi';

  @override
  String tillPromoReasonMinQty(String need, String item, String have) {
    return 'Beli minimal $need $item (baru $have)';
  }

  @override
  String get tillPromoReasonItems => 'barang promo ini';

  @override
  String tillPromoReasonMinAmount(String need, String have) {
    return 'Belanja minimal $need (baru $have)';
  }

  @override
  String tillPromoReasonNotCombinable(String name) {
    return 'Barang ini sudah kena promo $name, jadi promo ini tidak bisa ditambahkan';
  }

  @override
  String tillPromoReasonNotCombinableBill(String name) {
    return 'Nota ini sudah kena promo $name, jadi promo ini tidak bisa ditambahkan';
  }

  @override
  String get tillPromoReasonAllNotCombinable =>
      'Semua barang sudah kena promo yang tidak bisa digabung, jadi promo ini tidak bisa ditambahkan';

  @override
  String get tillPromoReasonOtherLine =>
      'Diskonnya diberikan ke barang lain yang lebih murah di keranjang';

  @override
  String get tillPromoReasonNotApplied => 'Belum bisa dipakai di keranjang ini';

  @override
  String get tillInitialDiscountChange => 'Ubah';

  @override
  String get tillInitialDiscountChangeTitle => 'Ubah diskon awal';

  @override
  String tillInitialDiscountChangeDesc(String name) {
    return 'Diskon awal baru untuk $name. Perubahan dicatat di riwayat penjualan.';
  }

  @override
  String get serialKindUnique => 'IMEI';

  @override
  String get serialKindBatch => 'nomor produksi';

  @override
  String serialLineUnique(String numbers) {
    return 'IMEI: $numbers';
  }

  @override
  String serialLineBatch(String numbers) {
    return 'No. Produksi: $numbers';
  }

  @override
  String serialLineMore(String count) {
    return '+$count lainnya';
  }

  @override
  String serialLineEmpty(String kind) {
    return 'Isi $kind';
  }

  @override
  String serialLineMissing(String count) {
    return 'kurang $count';
  }

  @override
  String serialLineOpen(
    String kind,
    String product,
    String filled,
    String quantity,
  ) {
    return 'Isi $kind $product, terisi $filled dari $quantity';
  }

  @override
  String serialStepperLocked(String product) {
    return 'Jumlah $product mengikuti IMEI-nya. Tambah dengan memindai IMEI atau mengetuk barangnya, kurangi dengan menghapus IMEI-nya.';
  }

  @override
  String serialPayMissing(
    String kind,
    String product,
    String filled,
    String quantity,
  ) {
    return 'Lengkapi $kind $product ($filled dari $quantity).';
  }

  @override
  String serialPayExceeds(String product, String filled, String quantity) {
    return '$product punya $filled nomor untuk $quantity barang. Hapus nomor yang berlebih.';
  }

  @override
  String serialNotAvailable(String number) {
    return 'Nomor $number tidak ada di stok outlet ini, atau sudah dipakai di keranjang atau transaksi ditahan. Pilih nomor lain.';
  }

  @override
  String get serialUnseen => 'Belum terlihat di stok perangkat';

  @override
  String serialDuplicateCart(String number) {
    return 'Nomor $number sudah ada di keranjang ini.';
  }

  @override
  String serialDuplicateHeld(String number) {
    return 'Nomor $number sudah dipakai di transaksi yang ditahan. Lanjutkan transaksi itu, atau hapus nomornya dari sana dulu.';
  }

  @override
  String serialCountExceeds(String number) {
    return 'Nomor $number melebihi jumlah barang di baris ini.';
  }

  @override
  String serialScanNoProduct(String number) {
    return 'Nomor $number milik barang yang belum dimuat di perangkat ini. Cari barangnya dulu di katalog, lalu pindai lagi.';
  }

  @override
  String serialAutofillShort(String product, String filled, String quantity) {
    return 'Stok nomor produksi $product di perangkat hanya cukup untuk $filled dari $quantity. Isi sisanya di dialog nomor.';
  }

  @override
  String mergeSerialConflict(String numbers) {
    return 'Tidak bisa digabung: IMEI $numbers ada di kedua transaksi. Hapus IMEI itu dari salah satunya dulu.';
  }

  @override
  String moveSerialConflict(String numbers, String name) {
    return 'Tidak bisa dipindah: IMEI $numbers sudah ada di $name.';
  }

  @override
  String get splitSerialPick => 'IMEI yang ikut dibayar';

  @override
  String get moveSerialPick => 'IMEI yang ikut dipindah';

  @override
  String get receiptSerial => 'SN';

  @override
  String get receiptBatch => 'No. Produksi';

  @override
  String get receiptExpiry => 'ED';

  @override
  String get receiptComponent => 'Komponen';

  @override
  String serialComponentTitle(String component, String bundle) {
    return 'Komponen: $component ($bundle)';
  }

  @override
  String serialComponentLine(String component, String text) {
    return '$component: $text';
  }

  @override
  String serialBundleRecipeUnknown(String bundle) {
    return 'Komponen $bundle belum bisa dibaca. Nomornya diisi nanti lewat Pengisian Nomor Seri di backoffice.';
  }

  @override
  String get serialWarnedStatus => 'Terkirim, ada nomor yang dilepas';

  @override
  String serialWarnedSale(String number) {
    return 'Penjualan $number';
  }

  @override
  String serialWarningRow(String product, String number, String reason) {
    return '$product: nomor $number dilepas, $reason.';
  }

  @override
  String serialWarningLine(String line) {
    return 'Baris $line';
  }

  @override
  String get serialReasonNotAvailable => 'tidak ada di stok gudang outlet';

  @override
  String get serialReasonFeatureOff => 'add-on Nomor Seri/Produksi tidak aktif';

  @override
  String get serialReasonDuplicate => 'tertulis dua kali di penjualan ini';

  @override
  String get serialReasonOther => 'tidak bisa dicatat';

  @override
  String get serialWarnedHint =>
      'Penjualan sudah tercatat tanpa nomor ini. Lengkapi nomornya lewat Pengisian Nomor Seri di backoffice.';

  @override
  String serialWarnedDismiss(String number) {
    return 'Tutup catatan penjualan $number';
  }

  @override
  String get serialWarnedBadge => 'Nomor belum lengkap';

  @override
  String get serialWarnedTitle => 'Nomor yang dilepas saat penjualan dikirim';

  @override
  String serialDialogTitle(String product) {
    return 'No. Seri/Produksi: $product';
  }

  @override
  String serialCounter(String filled, String quantity) {
    return 'Terisi $filled dari $quantity';
  }

  @override
  String get serialNumberHint => 'Ketik atau pindai nomor, lalu tekan Enter';

  @override
  String get serialAdd => 'Tambah';

  @override
  String get serialQuantity => 'Kuantitas';

  @override
  String serialRemove(String number) {
    return 'Hapus nomor $number';
  }

  @override
  String get serialEmpty => 'Belum ada nomor di baris ini.';

  @override
  String get serialSave => 'Simpan';

  @override
  String get serialCancel => 'Batal';

  @override
  String get serialAutofill => 'Isi otomatis';

  @override
  String get serialPick => 'Pilih nomor dari gudang';

  @override
  String get serialSearchPlaceholder => 'Cari nomor...';

  @override
  String get serialSearchEmpty => 'Tidak ada nomor yang cocok di gudang ini.';

  @override
  String serialAvailable(String quantity) {
    return 'Sisa $quantity';
  }

  @override
  String get serialExpired => 'Kedaluwarsa';

  @override
  String serialZeroQuantity(String number) {
    return 'Kuantitas nomor $number masih 0. Isi jumlahnya, atau hapus nomornya.';
  }

  @override
  String get tillRefresh => 'Perbarui data';

  @override
  String tillRefreshFailed(String parts) {
    return 'Belum bisa memperbarui $parts. Kasir tetap memakai data terakhir; coba lagi saat koneksi kembali.';
  }

  @override
  String get tillRefreshPartProducts => 'produk';

  @override
  String get tillRefreshPartStock => 'stok';

  @override
  String get tillRefreshPartPricing => 'promo dan harga khusus';

  @override
  String get tillRefreshPartCustomers => 'pelanggan';

  @override
  String get tillRefreshPartSettings => 'pengaturan kasir';

  @override
  String get tillRefreshPartMenuOptions => 'pilihan add-on';

  @override
  String get tillRefreshPartSerials => 'nomor seri';

  @override
  String get tillRefreshPartPermissions => 'izin kasir';

  @override
  String get tillRefreshPartPaymentMethods => 'metode pembayaran';

  @override
  String get tillRefreshPartSales => 'sales';

  @override
  String get tillRefreshPartProfile => 'profil';

  @override
  String get tillPricingStale =>
      'Promo dan harga khusus belum bisa diperbarui. Kasir memakai daftar terakhir yang tersimpan.';

  @override
  String tillStatusCopy(String time) {
    return 'Data terakhir diperbarui $time';
  }

  @override
  String tillStatusOfflineShift(String time) {
    return 'Offline, memakai shift terakhir ($time)';
  }

  @override
  String get shiftEndedElsewhere =>
      'Shift yang Anda pakai sudah ditutup di perangkat lain. Penjualan yang tersimpan di tablet ini tetap akan dikirim.';

  @override
  String get shiftEndedElsewhereCartHeld =>
      'Shift yang Anda pakai sudah ditutup di perangkat lain. Keranjang yang belum dibayar disimpan sebagai pesanan tertahan: buka lagi lewat tombol Ditahan setelah shift dibuka. Penjualan yang tersimpan di tablet ini tetap akan dikirim.';

  @override
  String get shiftEndedElsewhereCartNotStored =>
      'Shift yang Anda pakai sudah ditutup di perangkat lain. Keranjang yang belum dibayar tidak bisa disimpan di tablet ini, jadi barangnya perlu dimasukkan lagi setelah shift dibuka. Penjualan yang tersimpan di tablet ini tetap akan dikirim.';

  @override
  String get tillDetailSalesChannel => 'Saluran Penjualan';

  @override
  String get tillDetailSalesChannelLocked =>
      'Mengganti saluran butuh izin Ganti Saluran Penjualan di Kasir. Minta pemilik toko memberikan izin itu.';

  @override
  String tillSalesChannelMark(String name) {
    return 'Saluran penjualan: $name';
  }

  @override
  String get tillGridBasePrice => 'Harga jual';

  @override
  String get tillGridPriceFrom => 'mulai';

  @override
  String get tillProductViewGrid => 'Tampilan kotak';

  @override
  String get tillProductViewList => 'Tampilan daftar';

  @override
  String get quickProductNameRequired => 'Nama produk (wajib)';

  @override
  String get quickCustomerNameRequired => 'Nama pelanggan (wajib)';

  @override
  String get cashMovementAmountRequired => 'Jumlah (wajib)';

  @override
  String get cashMovementAmountMissing => 'Isi jumlah yang lebih dari nol.';

  @override
  String get cashMovementReasonMissing => 'Tulis untuk apa uang ini.';

  @override
  String get cashMovementAccountMissing =>
      'Pilih akun di sisi lain mutasi ini.';

  @override
  String get closeShiftNotesLabelRequired => 'Catatan (wajib)';

  @override
  String get pairingCodeLabelRequired => 'Kode pairing (wajib)';

  @override
  String get salesPerson => 'Sales';

  @override
  String get noSalesPerson => 'Tanpa Sales';

  @override
  String get salesPersonSearch => 'Cari sales';

  @override
  String get salesPersonEmpty => 'Tidak ada sales yang cocok';

  @override
  String get salesPersonOffline =>
      'Daftar sales belum bisa dimuat karena sedang offline. Sambungkan ke internet, lalu coba lagi.';

  @override
  String detailSales(String name) {
    return 'Sales: $name';
  }

  @override
  String get lineNoteAndSales => 'Catatan & Sales';

  @override
  String lineNoteAndSalesFor(String name) {
    return 'Catatan & Sales untuk $name';
  }

  @override
  String get lineNoteAndSalesFilled => 'Catatan & Sales, sudah diisi';

  @override
  String lineSalesFollowsBill(String name) {
    return 'Ikut sales nota ($name)';
  }

  @override
  String get lineSalesNone => 'Ikut sales nota (kosong)';

  @override
  String lineSalesName(String name) {
    return 'Sales: $name';
  }

  @override
  String get queueActivityNotLinked =>
      'Penjualan offline sudah masuk, tetapi tidak tertaut ke kunjungannya. Tautkan lewat web.';

  @override
  String get queueActivityNotLinkedCancelled =>
      'Penjualan sudah tercatat tanpa tautan: kunjungannya sudah dibatalkan. Periksa kunjungan itu lewat web.';

  @override
  String get queueActivityNotLinkedNotConfirmed =>
      'Penjualan sudah tercatat tanpa tautan: reservasinya belum dikonfirmasi. Konfirmasi lalu tautkan lewat web.';

  @override
  String get queueActivityNotLinkedNotFound =>
      'Penjualan sudah tercatat tanpa tautan: kunjungannya tidak ditemukan. Periksa lewat web.';

  @override
  String get queueActivityNotLinkedRefused =>
      'Penjualan sudah tercatat tanpa tautan: kunjungan itu tidak bisa ditautkan. Periksa lewat web.';

  @override
  String get visit => 'Kunjungan';

  @override
  String visitCount(int count) {
    return 'Kunjungan ($count)';
  }

  @override
  String get visitsTitle => 'Kunjungan hari ini';

  @override
  String get visitSearch => 'Cari nama atau kode pelanggan, atau petugas';

  @override
  String get visitNoCustomer => 'Tanpa pelanggan';

  @override
  String get visitNoTime => 'Tanpa jam';

  @override
  String get visitBilled => 'Sudah dibayar';

  @override
  String visitCharges(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count tagihan belum dibayar',
      one: '1 tagihan belum dibayar',
    );
    return '$_temp0';
  }

  @override
  String get visitReading => 'Memuat tagihan kunjungan...';

  @override
  String get visitChargesLoadFailed =>
      'Tagihan kunjungan ini belum bisa dimuat. Periksa koneksi, lalu pilih lagi.';

  @override
  String visitChargesUnavailable(String products) {
    return '$products tidak bisa dijual di outlet ini, jadi tidak masuk nota. Tagihannya tetap belum dibayar.';
  }

  @override
  String visitChargesInQueue(int count) {
    return '$count tagihan tidak ditagih lagi karena sudah diproses di penjualan yang masih menunggu dikirim.';
  }

  @override
  String visitChargesInHeld(int count, String names) {
    return '$count tagihan tidak ditambahkan karena sudah ada di nota tertahan: $names.';
  }

  @override
  String visitCartHeld(String name) {
    return 'Keranjang sebelumnya ditahan sebagai $name.';
  }

  @override
  String get visitCartNotHeld =>
      'Keranjang yang sedang tampil belum bisa ditahan, jadi kunjungan tidak dibuka. Isinya tetap di layar.';

  @override
  String visitHeldOpened(String name) {
    return 'Tagihan kunjungan ini sudah ada di nota tertahan $name, jadi nota itu yang dibuka.';
  }

  @override
  String get visitChargesReleased =>
      'Tagihan kunjungan dilepas dari nota dan tetap belum dibayar.';

  @override
  String visitChargesOther(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count tagihan dari kunjungan lain di nota ini',
      one: '1 tagihan dari kunjungan lain di nota ini',
    );
    return '$_temp0';
  }

  @override
  String get visitChargesOtherRemove =>
      'Lepas tagihan kunjungan lain dari nota ini';

  @override
  String visitChargeWarning(String reason) {
    return 'Penjualan offline sudah masuk, tetapi ada tagihan kunjungan yang perlu dicek: $reason';
  }

  @override
  String chargeFrom(String name) {
    return 'Dari $name';
  }

  @override
  String get chargeFromVisit => 'Dari kunjungan';

  @override
  String get chargeLocked =>
      'Diisi petugas. Jumlah, catatan, dan hapus terkunci untuk Anda.';

  @override
  String get chargeSplitWhole => 'Dibayar utuh, tidak dibagi per jumlah.';

  @override
  String get visitsEmpty => 'Belum ada kunjungan hari ini.';

  @override
  String get visitsNoMatch =>
      'Tidak ada kunjungan yang cocok dengan pencarian.';

  @override
  String get visitsLoadFailed =>
      'Daftar kunjungan belum bisa dimuat. Periksa koneksi, lalu coba lagi.';

  @override
  String get visitChoose => 'Pilih kunjungan';

  @override
  String get visitChosen => 'Kunjungan dipilih';

  @override
  String get visitRemove => 'Lepas kunjungan dari nota ini';

  @override
  String visitBilledTo(String label) {
    return 'Ditagihkan ke kunjungan: $label';
  }

  @override
  String get visitStatusPlanned => 'Rencana';

  @override
  String get visitStatusRunning => 'Berjalan';

  @override
  String get visitStatusDone => 'Selesai';

  @override
  String get visitStatusNoShow => 'Tidak datang';

  @override
  String get attributesTitle => 'Atribut Tambahan';

  @override
  String attributeRequiredLabel(String label) {
    return '$label (wajib)';
  }

  @override
  String get attributeRequired => 'Isian ini wajib diisi.';

  @override
  String get attributeSelectPlaceholder => 'Pilih salah satu';

  @override
  String get attributeOtherOption => 'Lainnya';

  @override
  String get attributeOtherPlaceholder => 'Tulis jawaban lain';

  @override
  String get attributeAddRow => 'Tambah baris';

  @override
  String get attributeRemoveRow => 'Hapus baris';

  @override
  String get attributeCatalogPlaceholder => 'Cari lalu pilih';

  @override
  String get attributeCatalogSearch => 'Cari kode atau nama';

  @override
  String get attributeCatalogEmpty => 'Tidak ada yang cocok.';

  @override
  String get attributeCatalogFailed =>
      'Daftar belum bisa dimuat. Periksa koneksi, lalu coba lagi.';

  @override
  String get attributeFileOnWeb =>
      'Tambah pelanggan ini lewat web: isian ini wajib melampirkan file.';

  @override
  String get shiftFormWebOnly => 'Isi lewat web.';

  @override
  String get shiftFormOptional => 'Formulir ini boleh dikosongkan.';

  @override
  String get shiftFormsLoadFailed =>
      'Formulir shift belum bisa dimuat. Periksa koneksi, lalu coba lagi.';

  @override
  String shiftFormsCheck(String names) {
    return 'Periksa lagi isian di $names.';
  }

  @override
  String get commonClear => 'Kosongkan';

  @override
  String ticketForMenu(String menu) {
    return 'untuk $menu';
  }

  @override
  String menuOptionsEdit(String name) {
    return 'Ubah pilihan $name';
  }

  @override
  String get menuOptionsEditShort => 'Ubah pilihan';

  @override
  String menuOptionsEditAll(String count, String name) {
    return 'Berlaku untuk $count $name di baris ini.';
  }

  @override
  String menuOptionsPickExact(int count) {
    return 'Wajib, pilih $count';
  }

  @override
  String menuOptionsPickAtLeast(int min) {
    return 'Wajib, minimal $min';
  }

  @override
  String menuOptionsPickRange(int min, int max) {
    return 'Wajib, pilih $min sampai $max';
  }

  @override
  String menuOptionsPickUpTo(int max) {
    return 'Opsional, maks. $max';
  }

  @override
  String get menuOptionsPickAny => 'Opsional';

  @override
  String menuOptionsPicked(int count) {
    return '$count dipilih';
  }

  @override
  String get menuOptionsNone => 'Tidak memilih';

  @override
  String get menuOptionsFree => 'Gratis';

  @override
  String get menuOptionsQty => 'Jumlah menu';

  @override
  String menuOptionsNeedMore(int count, String group) {
    return 'Pilih $count lagi di $group.';
  }

  @override
  String menuOptionsTooMany(int count, String group) {
    return 'Kurangi $count di $group.';
  }

  @override
  String menuOptionsAdd(String total) {
    return 'Tambah $total';
  }

  @override
  String menuOptionsSave(String total) {
    return 'Simpan $total';
  }

  @override
  String menuOptionsGone(String names) {
    return 'Tidak ditawarkan lagi: $names. Pilihan ini hilang dari pesanan setelah disimpan.';
  }

  @override
  String menuVariantPick(String kind) {
    return 'Pilih $kind.';
  }

  @override
  String get menuVariantAdd => 'Tambah';

  @override
  String addonDiscountEdit(String label, String name) {
    return '$label untuk $name';
  }

  @override
  String get bookingButton => 'Booking';

  @override
  String bookingButtonCount(int count) {
    return 'Booking ($count)';
  }

  @override
  String get bookingInboxTitle => 'Booking masuk';

  @override
  String bookingWaitingSection(int count) {
    return 'Menunggu jawaban ($count)';
  }

  @override
  String get bookingConfirmedSection => 'Baru terkonfirmasi otomatis';

  @override
  String get bookingEmpty => 'Belum ada booking baru';

  @override
  String get bookingEmptyDesc =>
      'Booking online yang masuk akan muncul di sini.';

  @override
  String bookingMoreWaiting(int count) {
    return 'Masih ada $count booking lain yang menunggu. Jawab yang tampil dulu, sisanya akan menyusul muncul.';
  }

  @override
  String get bookingViewOnly =>
      'Akun Anda hanya bisa melihat booking ini. Untuk mengonfirmasi atau menolaknya, minta rekan yang berhak.';

  @override
  String get bookingOverdue => 'Jamnya sudah lewat, belum dijawab';

  @override
  String bookingStaff(String name) {
    return 'Petugas: $name';
  }

  @override
  String bookingStaffAssigned(String name) {
    return 'Petugas: $name (dipilihkan sistem)';
  }

  @override
  String bookingOutlet(String name) {
    return 'Outlet: $name';
  }

  @override
  String bookingNote(String note) {
    return 'Catatan: $note';
  }

  @override
  String get bookingConfirm => 'Konfirmasi';

  @override
  String get bookingReject => 'Tolak';

  @override
  String bookingConfirmed(String name) {
    return 'Booking $name dikonfirmasi.';
  }

  @override
  String bookingRejected(String name) {
    return 'Booking $name ditolak.';
  }

  @override
  String get bookingAnswerNoReply =>
      'Server belum menjawab, jadi hasilnya belum pasti. Periksa koneksi, lalu lihat lagi apakah booking ini masih menunggu.';

  @override
  String bookingRejectTitle(String name) {
    return 'Tolak booking $name';
  }

  @override
  String get bookingRejectDesc =>
      'Booking yang ditolak menjadi dibatalkan. Alasannya tersimpan di jadwal dan tidak dikirim ke pelanggan.';

  @override
  String get bookingRejectReason => 'Alasan (wajib)';

  @override
  String get bookingRejectReasonHint => 'misal: jadwal petugas penuh';

  @override
  String get bookingRejectReasonRequired => 'Tulis alasan menolak booking ini.';

  @override
  String bookingArrived(String detail) {
    return 'Booking baru: $detail';
  }

  @override
  String bookingArrivedCount(int count) {
    return '$count booking baru masuk';
  }

  @override
  String get bookingArrivedView => 'Lihat';

  @override
  String get bookingSoundTitle => 'Nada booking masuk';

  @override
  String get bookingSoundHelp =>
      'Berbunyi sekali untuk setiap booking baru di perangkat ini.';

  @override
  String get bookingSoundTone => 'Pilihan nada';

  @override
  String get bookingSoundToneBell => 'Lonceng';

  @override
  String get bookingSoundToneMarimba => 'Marimba';

  @override
  String get bookingSoundToneSoft => 'Lembut';

  @override
  String get bookingSoundVolume => 'Volume';

  @override
  String get bookingSoundVolumeLow => 'Pelan';

  @override
  String get bookingSoundVolumeMedium => 'Sedang';

  @override
  String get bookingSoundVolumeHigh => 'Keras';

  @override
  String get bookingSoundTry => 'Coba nada';

  @override
  String get bookingSoundFailed =>
      'Nada tidak bisa diputar. Periksa pengeras suara perangkat ini, lalu coba lagi.';
}
