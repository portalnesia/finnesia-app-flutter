// ignore: unused_import
import 'package:intl/intl.dart' as intl;

import 'app_localizations.dart';

// ignore_for_file: type=lint

/// The translations for English (`en`).
class L10nEn extends L10n {
  L10nEn([String locale = 'en']) : super(locale);

  @override
  String get appName => 'Finnesia POS';

  @override
  String get shiftLoadFailed =>
      'This tablet cannot reach the server. Connect to the internet, then try again. Without a connection, the till opens only on shift data read on this tablet in the last 12 hours.';

  @override
  String get shiftRequiredTitle => 'Open a shift first';

  @override
  String get shiftRequiredDesc =>
      'Count the cash in the drawer and enter it as the opening cash before you start selling.';

  @override
  String get shiftOpeningCashLabel => 'Opening cash';

  @override
  String get shiftOpenButton => 'Open shift';

  @override
  String get shiftKeypadBackspace => 'Delete digit';

  @override
  String get shiftOpenUnavailable =>
      'Opening a shift needs a connection to the server. Check the internet, then try again.';

  @override
  String get shiftOpening => 'Opening shift…';

  @override
  String get shiftOpenTitle => 'Shift still open';

  @override
  String get shiftOpenDesc =>
      'A shift is already open at this outlet. Continue it to start selling.';

  @override
  String get shiftOpenStaleDesc =>
      'This shift is still open. Check the figures below before you continue it.';

  @override
  String get shiftNumberLabel => 'Shift number';

  @override
  String get shiftOpenedAtLabel => 'Opened';

  @override
  String get shiftCashierLabel => 'Cashier';

  @override
  String get shiftHeldTitle => 'Shift held by another cashier';

  @override
  String get shiftUnknownCashier => 'another cashier';

  @override
  String shiftContinue(String number) {
    return 'Continue shift $number';
  }

  @override
  String shiftHeldDesc(String number, String cashier) {
    return 'Shift $number was opened by $cashier and is still open. It has to be closed before you can sell at this outlet.';
  }

  @override
  String get tillSearchHint => 'Search a product or scan a barcode';

  @override
  String get tillCategoryAll => 'All';

  @override
  String get tillCatalogLoadFailed =>
      'Could not read the product list. Check the connection and try again.';

  @override
  String get tillNoProducts => 'No products';

  @override
  String get tillNoProductsDesc => 'Try another search or category.';

  @override
  String get tillOutOfStock => 'Out';

  @override
  String get tillCartTitle => 'Cart';

  @override
  String get tillCartEmpty => 'The cart is empty';

  @override
  String get tillCartEmptyDesc => 'Tap a product or scan a barcode to add it.';

  @override
  String get tillClearCart => 'Clear';

  @override
  String get tillClearTitle => 'Clear the cart?';

  @override
  String get tillClearDesc => 'Every item in the cart will be removed.';

  @override
  String get tillSubtotal => 'Subtotal';

  @override
  String get tillDiscount => 'Discount';

  @override
  String get tillTotal => 'Total';

  @override
  String get tillUndo => 'Undo';

  @override
  String tillItemCountDecimal(String count) {
    return '$count items';
  }

  @override
  String tillItemCount(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count items',
      one: '1 item',
    );
    return '$_temp0';
  }

  @override
  String tillQtyLess(String name) {
    return 'Decrease quantity of $name';
  }

  @override
  String tillQtyMore(String name) {
    return 'Increase quantity of $name';
  }

  @override
  String unitChange(String price, String product) {
    return '$price, change the unit of $product';
  }

  @override
  String get unitPickTitle => 'Choose a unit';

  @override
  String unitCount(String count, String quantity) {
    return '$count = $quantity';
  }

  @override
  String unitHolds(String quantity, String unit) {
    return 'holds $quantity $unit';
  }

  @override
  String unitBase(String quantity, String unit) {
    return '= $quantity $unit';
  }

  @override
  String unitNow(String unit, String quantity, String base) {
    return '$unit now holds $quantity $base.';
  }

  @override
  String unitTake(String quantity) {
    return 'Use $quantity';
  }

  @override
  String unitNowOwn(String unit, String quantity) {
    return '$unit is now the main unit of this item, no longer a unit holding $quantity.';
  }

  @override
  String unitTakeOwn(String unit) {
    return 'Use $unit as the main unit';
  }

  @override
  String unitRemoved(String unit) {
    return '$unit is no longer sold. Tap the price to pick another unit.';
  }

  @override
  String get unitRemovedUnnamed =>
      'The unit of this line is no longer sold. Tap the price to pick another unit.';

  @override
  String get unitRemovedCharge =>
      'The unit of this charge is no longer sold. Pick the visit again to update the sale.';

  @override
  String tillRemoveLine(String name) {
    return 'Remove $name';
  }

  @override
  String tillLineRemoved(String name) {
    return '$name removed';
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
      other: '$count not sent',
      one: '$count not sent',
    );
    return '$_temp0';
  }

  @override
  String tillStatusQueueFailed(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count not sent, some failed',
      one: '$count not sent, one failed',
    );
    return '$_temp0';
  }

  @override
  String scanAdded(String name) {
    return '$name added to the cart';
  }

  @override
  String scanAddedUnit(String unit, String name) {
    return '1 $unit of $name added to the cart';
  }

  @override
  String scanUnknown(String code) {
    return 'Barcode $code is not registered yet';
  }

  @override
  String get scanAddProduct => 'Add product';

  @override
  String scanInactive(String name) {
    return '$name is inactive, so it cannot be sold. Activate it on the Products page first.';
  }

  @override
  String scanNotSellable(String name) {
    return '$name is not for sale. If it should be, change that on the Products page first.';
  }

  @override
  String scanNotOnDevice(String code) {
    return 'The server cannot be reached, and $code is not in the copy on this device. Search for the item by name, or scan again once the internet is back.';
  }

  @override
  String scanFailed(String code) {
    return '$code could not be checked. Scan it again.';
  }

  @override
  String get scanCamera => 'Scan with the camera';

  @override
  String scanWaiting(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'Waiting for $count scanned items...',
      one: 'Waiting for $count scanned item...',
    );
    return '$_temp0';
  }

  @override
  String get scanTitle => 'Scan barcode';

  @override
  String get scanReady => 'Ready to scan';

  @override
  String scanChecking(String code) {
    return 'Checking $code';
  }

  @override
  String get scanCameraHint => 'Hold the barcode in the middle of the picture.';

  @override
  String scanCount(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count items added to the cart',
      one: '$count item added to the cart',
    );
    return '$_temp0';
  }

  @override
  String get scanRefused => 'Not added to the cart';

  @override
  String get scanDone => 'Done';

  @override
  String get scanCameraDenied =>
      'Camera access is off. Allow it for this app in Settings, or search for the item by name.';

  @override
  String get scanCameraUnavailable =>
      'The camera cannot be used. Use a scanner, or search for the item by name.';

  @override
  String get scanBarcodeLabel => 'Barcode';

  @override
  String get scanBarcodeTooLong => 'A barcode can be up to 100 characters.';

  @override
  String get commonRetry => 'Try again';

  @override
  String get commonLoading => 'Loading…';

  @override
  String get bootFailed =>
      'The device data could not be opened. This tablet\'s pairing has not been removed. Try again.';

  @override
  String get commonCancel => 'Cancel';

  @override
  String get commonClose => 'Close';

  @override
  String get commonSave => 'Save';

  @override
  String get commonSaving => 'Saving...';

  @override
  String get commonLoadFailed => 'Failed to load data';

  @override
  String get commonSaveFailed => 'Failed to save data';

  @override
  String get commonDelete => 'Delete the last digit';

  @override
  String get commonLanguageId => 'Indonesia';

  @override
  String get commonLanguageEn => 'English';

  @override
  String get commonLanguageLabel => 'Language';

  @override
  String get commonThemeLabel => 'Theme';

  @override
  String get commonThemeSystem => 'Follow system';

  @override
  String get commonThemeLight => 'Light';

  @override
  String get commonThemeDark => 'Dark';

  @override
  String get pairingTitle => 'Pair this tablet';

  @override
  String get pairingSubtitle =>
      'Enter the code from your Finnesia dashboard to connect this tablet to your outlet.';

  @override
  String get pairingDeviceNameLabel => 'Tablet name';

  @override
  String get pairingDeviceNamePlaceholder => 'Register 1';

  @override
  String get pairingDeviceNameHint =>
      'Shown in the dashboard so each tablet is easy to tell apart.';

  @override
  String get pairingCodeLabel => 'Pairing code';

  @override
  String get pairingCodeHint =>
      'In the Finnesia dashboard, open Master › Organization › Outlets & Stores and tap Activate Cashier Device on this outlet. The code lasts 5 minutes.';

  @override
  String get pairingSubmit => 'Pair';

  @override
  String get pairingSubmitting => 'Pairing…';

  @override
  String get pairingScanButton => 'Scan QR';

  @override
  String get pairingScanTitle => 'Scan pairing QR';

  @override
  String get pairingScanHint =>
      'Point the camera at the QR in the Finnesia dashboard.';

  @override
  String get pairingScanDenied =>
      'Camera access is off. Allow it for this app in Settings, or type the code.';

  @override
  String get pairingScanUnavailable =>
      'The camera cannot be used. Type the pairing code instead.';

  @override
  String get pairingInvalidCode => 'The code is 6 letters or digits.';

  @override
  String get pairingCodeRejected =>
      'This code was not recognized, has already been used, or has expired. Generate a new one in the dashboard.';

  @override
  String get pairingUnavailable =>
      'Could not reach the server. Check your internet connection and try again.';

  @override
  String get pairingStorageFailed =>
      'The tablet could not save its data. Try again.';

  @override
  String get pairingDeviceLimitReached =>
      'This outlet has reached its tablet limit. Delete one of the tablets on the dashboard, then try again.';

  @override
  String pairingDeviceLimitReachedWithLimit(int limit) {
    return 'This outlet has reached its limit of $limit cashier tablets. Delete one of them on the dashboard, then try again.';
  }

  @override
  String get tenantLogoLabel => 'Tenant logo';

  @override
  String get loginTitle => 'Sign in';

  @override
  String get loginSubtitle =>
      'Sign in with your account to start selling at this outlet.';

  @override
  String get loginDeviceLabel => 'Device';

  @override
  String get loginSubmit => 'Sign in';

  @override
  String get loginSubmitting => 'Waiting for login…';

  @override
  String get loginWaiting =>
      'Finish signing in on the browser that just opened. This page continues on its own once you are done.';

  @override
  String get loginNotPaired =>
      'This device is not paired yet. Pair it before signing in.';

  @override
  String get loginUnavailable =>
      'Could not reach the server. Check the connection and try again.';

  @override
  String get loginExpired =>
      'That login request has expired. Try signing in again.';

  @override
  String get loginTimeout => 'The login timed out. Try signing in again.';

  @override
  String get loginCancelledInBrowser =>
      'The login was cancelled in the browser. Please sign in again.';

  @override
  String get loginRetry => 'Try again';

  @override
  String get loginResetButton => 'Reset device';

  @override
  String get loginResetTitle => 'Reset this device?';

  @override
  String get loginResetDesc =>
      'This tablet will be released from the outlet and removed from the dashboard, and you will need a new pairing code to connect it again.';

  @override
  String loginResetHeldOrders(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count held baskets will be deleted too.',
      one: '1 held basket will be deleted too.',
    );
    return '$_temp0';
  }

  @override
  String get loginResetConfirm => 'Yes, reset';

  @override
  String get loginResetCancel => 'Cancel';

  @override
  String get loginResetServerFailed =>
      'The tablet was released here, but the server could not be reached. It may still be listed in the dashboard.';

  @override
  String get loginResetQueueBlocked =>
      'Reset is not possible yet: this tablet still has a sale that has not been sent. Sign in and send it, or discard it in Pending sales, before resetting.';

  @override
  String get menuTitle => 'Menu';

  @override
  String get menuBack => 'Back';

  @override
  String get notificationMenuEntry => 'Notifications';

  @override
  String notificationUnreadBadge(int count) {
    return '$count unread';
  }

  @override
  String get notificationInboxTitle => 'Notification inbox';

  @override
  String get notificationInboxEmpty => 'No notifications yet.';

  @override
  String get notificationInboxLoadFailed =>
      'Could not load notifications. Check the connection and try again.';

  @override
  String get notificationInboxMoreFailed =>
      'Could not load more notifications. Tap to try again.';

  @override
  String get notificationMarkRead => 'Mark as read';

  @override
  String get notificationMarkReadFailed =>
      'Could not mark the notification as read. Try again.';

  @override
  String get notificationSelect => 'Select';

  @override
  String get notificationCancelSelection => 'Cancel';

  @override
  String get notificationSelectAll => 'Select all';

  @override
  String get notificationMarkSelectedRead => 'Mark selected as read';

  @override
  String get notificationMarkAllRead => 'Mark all as read';

  @override
  String get notificationMarkAllConfirm => 'Mark ALL notifications as read?';

  @override
  String notificationMarkSelectedConfirm(int count) {
    return 'Mark $count notifications as read?';
  }

  @override
  String get notificationConfirmMarkRead => 'Mark as read';

  @override
  String get notificationMarkBulkReadFailed =>
      'Could not mark notifications as read. Try again.';

  @override
  String notificationSelectedCount(int count) {
    return '$count selected';
  }

  @override
  String get notificationAnnouncementTitle => 'Announcement';

  @override
  String get notificationLinkUnavailable =>
      'This notification link is unsafe or unavailable.';

  @override
  String get notificationOpenFailed =>
      'Could not open the notification. Try again.';

  @override
  String get notificationEnablePush => 'Turn on notifications';

  @override
  String get notificationAnnouncementUnavailable =>
      'This announcement is no longer available.';

  @override
  String get menuAccountSection => 'Account';

  @override
  String get menuSessionSection => 'This device';

  @override
  String get menuCashierLabel => 'Cashier';

  @override
  String get menuUnknownUser => 'Unknown';

  @override
  String get menuDeviceLabel => 'Device';

  @override
  String get companyLabel => 'Company';

  @override
  String get menuOutletLabel => 'Outlet';

  @override
  String get menuShiftSection => 'Shift';

  @override
  String get menuNoShift => 'No shift open';

  @override
  String get menuShiftLoadFailed => 'Could not load the shift.';

  @override
  String get menuOutletLoadFailed => 'Could not load the outlet name.';

  @override
  String get menuSignOut => 'Sign out';

  @override
  String get menuSignOutTitle => 'Sign out of this account?';

  @override
  String get menuSignOutDesc =>
      'The tablet stays paired to this outlet, so there is no pairing to redo. You will need to sign in again to sell.';

  @override
  String get menuSignOutConfirm => 'Yes, sign out';

  @override
  String get menuSignOutFailed => 'Could not sign out. Try again.';

  @override
  String menuSignOutBlocked(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other:
          'You still have $count sales that have not been sent. Send them before signing out.',
      one:
          'You still have $count sale that has not been sent. Send it before signing out.',
    );
    return '$_temp0';
  }

  @override
  String menuVersion(String version, String build) {
    return 'Version $version ($build)';
  }

  @override
  String get menuVersionUnknown => 'Version unknown';

  @override
  String get menuPrinterSection => 'Printer';

  @override
  String get menuPrinterNone => 'No printer yet';

  @override
  String get menuPrinterUnreadable => 'The saved printer cannot be read';

  @override
  String get menuPrinterPair => 'Connect a printer';

  @override
  String get menuPrinterChange => 'Change printer';

  @override
  String get menuPrinterForget => 'Forget printer';

  @override
  String get menuPrinterForgetTitle => 'Forget this printer?';

  @override
  String get menuPrinterForgetDesc =>
      'The tablet will not print to this printer again until you connect one.';

  @override
  String get menuPrinterForgetConfirm => 'Yes, forget it';

  @override
  String get menuPrinterForgetFailed =>
      'Could not forget the printer. Try again.';

  @override
  String get printerOutputChooseTitle => 'Choose printer type';

  @override
  String get printerOutputChooseDesc =>
      'Select how this Windows app should print.';

  @override
  String get printerOutputSectionTitle => 'Printer connection';

  @override
  String get printerOutputFlutterModesNote =>
      'A Windows printer takes ESC/POS commands directly, or a PDF through its driver.';

  @override
  String get printerOutputBluetooth => 'Bluetooth';

  @override
  String get printerOutputWindowsQueue => 'Windows printer';

  @override
  String get printerOutputChooseHint =>
      'Choose Bluetooth or an installed Windows printer.';

  @override
  String get printerOutputSaveFailed =>
      'Could not save the printer selection. Try again.';

  @override
  String get printerLineColumns => 'Characters per line';

  @override
  String get printerLineColumnsHelp =>
      'Choose the width that fits your paper. Print the ruler to check it. 58 mm paper is usually 32, 80 mm paper usually 48.';

  @override
  String printerLineColumnsOption(int columns) {
    return '$columns characters';
  }

  @override
  String get printerAutoCutter => 'This printer has an automatic cutter';

  @override
  String get printerAutoCutterHelp =>
      'Turn this off for manual tear-off printers.';

  @override
  String get printerPrintLogo => 'Print the logo';

  @override
  String get printerPrintLogoHelp =>
      'Turn this off if random characters or blank paper come out at the top of the receipt. The logo also slows down serial printers.';

  @override
  String get printerTearFeed => 'Tear-off margin';

  @override
  String get printerTearFeedHelp =>
      'Blank lines after each receipt so its last row clears the tear bar. Increase it if the footer stays inside the printer; check with the test page.';

  @override
  String printerTearFeedOption(int lines) {
    return '$lines lines';
  }

  @override
  String printerTearFeedDefaultOption(int lines) {
    return '$lines lines (default)';
  }

  @override
  String get printerFormatLoadFailed =>
      'Could not read the printer formatting settings.';

  @override
  String get printerFormatSaveFailed =>
      'Could not save the printer formatting settings. Try again.';

  @override
  String get printerTestPrint => 'Print test page';

  @override
  String get printerTestPrintTitle => 'PRINTER TEST';

  @override
  String get printerTestPrintSent => 'Test page sent to the printer.';

  @override
  String get printerWindowsQueueFormattingNote =>
      'Paper width and cutting are controlled by the Windows printer driver.';

  @override
  String get printerWindowsQueueFormat => 'Print format';

  @override
  String get printerWindowsQueueFormatEscPos => 'Receipt printer (ESC/POS)';

  @override
  String get printerWindowsQueueFormatPdf => 'Regular printer (PDF)';

  @override
  String get printerWindowsQueueFormatEscPosNote =>
      'ESC/POS commands go straight to the printer, the same as over Bluetooth.';

  @override
  String get printerWindowsQueueTitle => 'Select a Windows printer';

  @override
  String get printerWindowsQueueDesc =>
      'Installed Windows printers appear here. Documents are sent as PDF through the selected printer driver.';

  @override
  String get printerWindowsQueueChange => 'Choose Windows printer';

  @override
  String get printerWindowsQueueForget => 'Forget Windows printer';

  @override
  String get printerWindowsQueueEmpty =>
      'No printers are installed in Windows. Install the printer and its driver, then try again.';

  @override
  String get printerWindowsQueueUnavailable => 'Not currently available';

  @override
  String get printerWindowsQueueDefault => 'Default';

  @override
  String get printerWindowsQueueLoadFailed =>
      'Could not list Windows printers. Check the printer setup and try again.';

  @override
  String get printerWindowsQueueSaveFailed =>
      'The printer was selected, but this device could not remember it. Try again.';

  @override
  String get printerWindowsQueueNotConfigured =>
      'Choose an installed Windows printer first.';

  @override
  String get printerWindowsQueueNotFound =>
      'The selected Windows printer is no longer available. Choose it again.';

  @override
  String get printerWindowsQueuePrintFailed =>
      'Could not send the job to the Windows printer.';

  @override
  String get printerWindowsQueueCancelled =>
      'The Windows print job was cancelled.';

  @override
  String get printerWindowsQueueUnsupported =>
      'Windows printer queues are only available in the Windows app.';

  @override
  String get printerWindowsQueueForgetTitle => 'Forget this Windows printer?';

  @override
  String get printerWindowsQueueForgetDesc =>
      'The saved Windows queue will be removed. Your Bluetooth printer setting will remain unchanged.';

  @override
  String get printerWindowsQueueForgetConfirm => 'Yes, forget it';

  @override
  String get printerWindowsQueueForgetFailed =>
      'Could not forget the Windows printer. Try again.';

  @override
  String get inspectorTitle => 'Request inspector';

  @override
  String get inspectorEmpty => 'No requests recorded yet.';

  @override
  String get inspectorClear => 'Clear all';

  @override
  String get inspectorRefresh => 'Refresh';

  @override
  String get inspectorRequestHeaders => 'Request headers';

  @override
  String get inspectorRequestBody => 'Request body';

  @override
  String get inspectorResponseHeaders => 'Response headers';

  @override
  String get inspectorResponseBody => 'Response body';

  @override
  String get menuOpen => 'Menu';

  @override
  String get contactCreated => 'Customer added';

  @override
  String get printerPairTitle => 'Connect a Printer';

  @override
  String get printerPairDesc =>
      'Make sure the printer is on, then scan to find it. The printer you pick is remembered by this tablet.';

  @override
  String get printerScanButton => 'Scan for printers';

  @override
  String get printerScanning => 'Scanning…';

  @override
  String get printerNoneFound =>
      'No printer found. Make sure it is on and within range.';

  @override
  String get printerUnnamed => 'Unnamed';

  @override
  String get printerPairing => 'Connecting…';

  @override
  String printerPaired(String name) {
    return 'Printer connected: $name';
  }

  @override
  String get printerPermissionDenied =>
      'Bluetooth access is denied. Allow Bluetooth for Finnesia POS in Settings, then try again.';

  @override
  String get printerBluetoothOff =>
      'The tablet’s Bluetooth is off. Turn it on and try again.';

  @override
  String get printerScanFailed => 'Could not scan for printers.';

  @override
  String get printerPairFailed => 'Could not connect to the printer.';

  @override
  String get printerUnsupported =>
      'This tablet has no Bluetooth that can be used for a printer.';

  @override
  String get printerSaveFailed =>
      'The printer connected, but the tablet could not remember it. Try choosing it again.';

  @override
  String get printerNotConnected =>
      'Could not connect to the printer. Make sure it is on, near the tablet, and not connected to another device, then try again.';

  @override
  String get printerPrintFailed =>
      'The print did not reach the printer in full. Check the printer’s battery, then turn it off and on before printing again. If it keeps failing and \"Print the logo\" is on, try turning it off.';

  @override
  String get printerOutputUsb => 'USB cable';

  @override
  String get printerOutputLan => 'LAN';

  @override
  String get printerUsbTitle => 'Choose a USB printer';

  @override
  String get printerUsbDesc =>
      'Plug the printer into the tablet with a USB cable, turn it on, then pick it from the list. Choose OK when Android asks for USB access. Android may ask again after the cable is pulled or the tablet is turned off.';

  @override
  String get printerUsbRefresh => 'Refresh the list';

  @override
  String get printerUsbNoneFound =>
      'No USB printer was found. Check that the cable is in and the printer is on, then refresh the list. If it stays empty, try another cable and make sure the tablet port supports USB OTG.';

  @override
  String get printerUsbUnnamed => 'USB printer';

  @override
  String get printerUsbNotFound =>
      'The USB printer was not found. Check that the cable is in and the printer is on, then try again. If it still is not found, choose the printer again in Menu > Printer.';

  @override
  String get printerUsbPermissionDenied =>
      'Access to the USB printer was refused. Try again and choose OK when Android asks for USB access.';

  @override
  String get printerUsbBusy =>
      'The USB printer was found but could not be opened. Close any other cashier app using this printer, then unplug the cable and plug it back in.';

  @override
  String get printerUsbNotPrinter =>
      'This USB device is not a receipt printer. Pick another device from the list.';

  @override
  String get printerUsbPrintFailed =>
      'The print did not fully reach the USB printer. Check the paper and the cover, then turn the printer off and on before printing again. If it keeps failing and \"Print the logo\" is on, try turning it off.';

  @override
  String get printerLanTitle => 'Connect a LAN printer';

  @override
  String get printerLanDesc =>
      'The tablet and the printer must be on the same network, for example the same router. The printer’s IP address is usually on its own self-test page. Give the printer a fixed IP so the address does not change.';

  @override
  String get printerLanHost => 'IP address';

  @override
  String get printerLanPort => 'Port';

  @override
  String get printerLanHostInvalid => 'Enter an IP address like 192.168.1.50.';

  @override
  String get printerLanPortInvalid =>
      'Enter a port from 1 to 65535. Most printers use 9100.';

  @override
  String get printerLanConnect => 'Connect';

  @override
  String get printerLanUnreachable =>
      'The LAN printer did not answer. Check that it is on, its network cable is in, and the tablet is on the same network. If the printer’s IP address changed, change it in Menu > Printer.';

  @override
  String get printerLanRefused =>
      'A device at that address refused the connection. Check the IP address and port, make sure no other device is using the printer, then try again.';

  @override
  String get printerLanPrintFailed =>
      'The print did not fully reach the LAN printer. Check the paper, the cover and the network cable, then turn the printer off and on before printing again. If it keeps failing and \"Print the logo\" is on, try turning it off.';

  @override
  String get printerPrintSuccess => 'Report sent to the printer';

  @override
  String get printerPrintShiftReport => 'Print Report';

  @override
  String get posActiveShift => 'Active Shift';

  @override
  String get posNoActiveShift => 'No active shift';

  @override
  String get posShiftNumber => 'Shift Number';

  @override
  String get posOpenedAt => 'Opened At';

  @override
  String get posOpeningCash => 'Opening Cash';

  @override
  String get posTotalSales => 'Total Sales';

  @override
  String get posTotalTransactions => 'Total Transactions';

  @override
  String get posExpectedCash => 'Expected Cash';

  @override
  String get posShiftRequired => 'Shift Required';

  @override
  String get posShiftRequiredDesc =>
      'You have to open a shift before you can sell.';

  @override
  String get posShiftAlreadyOpen => 'Shift Still Open';

  @override
  String get posShiftAlreadyOpenDesc =>
      'A shift is already open at this outlet. Continue it, or close it before starting a new one.';

  @override
  String get posShiftAlreadyOpenStaleDesc =>
      'This shift is still open. Check it first, then continue or close it.';

  @override
  String posContinueShift(String number) {
    return 'Continue Shift $number';
  }

  @override
  String get posShiftHeldByAnother => 'Shift Held By Another Cashier';

  @override
  String posShiftHeldByAnotherDesc(String number, String cashier) {
    return 'Shift $number was opened by $cashier and has not been closed. Ask that cashier to close it.';
  }

  @override
  String posShiftHeldByAnotherNoOverride(String cashier) {
    return 'Ask $cashier to close their shift, or a supervisor with the Override Cashier Shift permission.';
  }

  @override
  String get posOverrideCloseShift => 'Close Shift (Override)';

  @override
  String posOverrideCloseNotice(String cashier) {
    return 'You are closing a shift held by $cashier. A note is required.';
  }

  @override
  String get posOverrideNoteRequired =>
      'Closing a shift held by another cashier requires a note explaining why';

  @override
  String get posUnknownCashier => 'Unknown';

  @override
  String get posOpenShift => 'Open Shift';

  @override
  String get posOpenShiftSuccess => 'Shift opened';

  @override
  String get posCloseShift => 'Close Shift';

  @override
  String get posCloseShiftSuccess => 'Shift closed';

  @override
  String get posShiftSummary => 'Shift Summary';

  @override
  String get posShiftDetail => 'Shift Detail';

  @override
  String get posShiftOpen => 'Shift Open';

  @override
  String get posShiftClosed => 'Shift Closed';

  @override
  String get posClosedAt => 'Closed At';

  @override
  String get posOutlet => 'Outlet';

  @override
  String get posNotes => 'Notes';

  @override
  String get posTransactions => 'Transactions';

  @override
  String get posEmptyTransactions => 'No transactions yet';

  @override
  String get posSalesByMethod => 'Sales by Method';

  @override
  String get posShiftReportTitle => 'SHIFT CLOSING REPORT';

  @override
  String get posPrintedAt => 'Printed';

  @override
  String get receiptTitle => 'Sales Receipt';

  @override
  String get receiptPrint => 'Print receipt';

  @override
  String get receiptSent => 'Receipt sent to the printer';

  @override
  String get receiptLoadFailed => 'The receipt could not be loaded. Try again.';

  @override
  String get receiptPaymentMethod => 'Method';

  @override
  String get receiptVoided => '*** TRANSACTION VOIDED ***';

  @override
  String get billPrint => 'Print Bill';

  @override
  String get billTitle => 'BILL - NOT PAID';

  @override
  String get billSent => 'Bill sent to the printer';

  @override
  String posPrintCategoryTicket(String category) {
    return 'Print $category';
  }

  @override
  String get posUncategorized => 'Uncategorized';

  @override
  String get receiptNoItems => 'No item details';

  @override
  String receiptPaidBy(String method) {
    return 'Paid ($method)';
  }

  @override
  String get posPaymentsByMethod => 'Payments by Method';

  @override
  String get posTotal => 'Total';

  @override
  String get posDepositSection => 'Deposit';

  @override
  String get posCashSalesLabel => 'Cash Payments';

  @override
  String get posTotalDeposit => 'Total Deposit';

  @override
  String get posNonCashPayments => 'Non-Cash Payments';

  @override
  String get posNoNonCashPayments => 'No non-cash payments in this shift';

  @override
  String get posProductsSoldTitle => 'Products Sold';

  @override
  String get posProductsSoldTotal => 'Products Sold Total';

  @override
  String get posCountedCash => 'Counted Cash';

  @override
  String get posVariance => 'Variance';

  @override
  String get posVarianceNote =>
      'A note is required when the drawer does not match';

  @override
  String get posVarianceReason => 'Variance Reason';

  @override
  String get posShiftNotesPlaceholder => 'Shift note...';

  @override
  String get posCashier => 'Cashier';

  @override
  String get posLoading => 'Loading...';

  @override
  String get posCashMovement => 'Cash Movement';

  @override
  String get posCashMovements => 'Drawer Movements';

  @override
  String get posNoCashMovements => 'No cash movements';

  @override
  String get posCashIn => 'Cash In';

  @override
  String get posCashOut => 'Cash Out';

  @override
  String get posCashDrop => 'Cash Drop';

  @override
  String get posAmount => 'Amount';

  @override
  String get posCashInTotal => 'Total Cash In';

  @override
  String get posCashOutTotal => 'Total Cash Out';

  @override
  String get posCashMovementReason => 'Note / Goods Bought';

  @override
  String get posCashMovementReasonPlaceholder => 'e.g. bought a water gallon';

  @override
  String get posCashMovementAccount => 'Account (optional)';

  @override
  String get posCashMovementAccountRequired => 'Account';

  @override
  String get posCashMovementProduct => 'Goods (optional)';

  @override
  String get posCashMovementSelectProduct => '-- Select Goods --';

  @override
  String get posCashMovementNoProduct => 'No goods found';

  @override
  String get posCashMovementSuccess => 'Cash movement recorded';

  @override
  String get posSelectTenderAccount => 'Select a cash/bank account';

  @override
  String get posSearchTenderAccount => 'Search account...';

  @override
  String get posNoTenderAccount => 'No account found';

  @override
  String get posSearchProduct => 'Search product, SKU, or barcode...';

  @override
  String get posAllCategories => 'All';

  @override
  String get posNoProducts => 'No products';

  @override
  String get posNoProductsDesc =>
      'Try another keyword or pick another category';

  @override
  String get posCatalogLoadFailed =>
      'Could not load the catalogue. Check the connection and try again.';

  @override
  String get posOutOfStock => 'Out';

  @override
  String get posNotFound => 'Not found';

  @override
  String get posCart => 'Cart';

  @override
  String posItemCount(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count items',
      one: '1 item',
    );
    return '$_temp0';
  }

  @override
  String get posCartEmpty => 'Cart is empty';

  @override
  String get posCartEmptyDesc =>
      'Scan a barcode or search for a product to add it to the cart';

  @override
  String get posClearCart => 'Clear';

  @override
  String get posClearCartConfirm => 'Clear the cart?';

  @override
  String get posClearCartConfirmDesc =>
      'Everything in the cart will be removed.';

  @override
  String get posRemoveItem => 'Remove Item';

  @override
  String get posQty => 'Qty';

  @override
  String get posSubtotal => 'Subtotal';

  @override
  String get posDiscount => 'Discount';

  @override
  String posDiscountPercent(String percent) {
    return 'Discount ($percent%)';
  }

  @override
  String get posDiscountAmount => 'Discount (Rp)';

  @override
  String get posLineDiscount => 'Line Discount';

  @override
  String get posBillDiscount => 'Bill Discount';

  @override
  String get posTax => 'Tax';

  @override
  String get posGrandTotal => 'Grand Total';

  @override
  String get posViewCart => 'View Cart';

  @override
  String get posTransactionDetail => 'Transaction Detail';

  @override
  String get posAddTransactionDetail => 'Add transaction detail';

  @override
  String get posCustomer => 'Customer';

  @override
  String get posNoCustomer => 'No Customer';

  @override
  String get posSearchCustomer => 'Search customer...';

  @override
  String get posCustomerMemo => 'Customer Note';

  @override
  String get posCustomerMemoPlaceholder => 'e.g. Budi, take away';

  @override
  String get posTableNumber => 'Table No.';

  @override
  String get posTableNumberPlaceholder => 'e.g. 12';

  @override
  String get posQueueNumber => 'Queue No.';

  @override
  String get posQueueNumberPlaceholder => 'e.g. 45';

  @override
  String get posHoldOrder => 'Hold';

  @override
  String get posHoldLabel => 'Name/Note';

  @override
  String get posHoldLabelPlaceholder => 'e.g. Mrs Sri, table 4';

  @override
  String get posHoldSuccess => 'Order held';

  @override
  String get posHeldOrders => 'Held Orders';

  @override
  String get posNoHeldOrders => 'No held orders';

  @override
  String get posResumeOrder => 'Resume';

  @override
  String get posDropOrder => 'Drop';

  @override
  String get posPay => 'Pay';

  @override
  String get posPaying => 'Processing...';

  @override
  String get posPayment => 'Payment';

  @override
  String get posAddTender => 'Add Method';

  @override
  String get posRemoveTender => 'Remove method';

  @override
  String get posTenderMethodCASH => 'Cash';

  @override
  String get posTenderMethodTRANSFER => 'Transfer';

  @override
  String get posTenderMethodEDC => 'EDC';

  @override
  String get posTenderMethodQRIS => 'QRIS';

  @override
  String get posTenderMethodKOMPLIMEN => 'Complimentary';

  @override
  String get posTenderMethodGIRO => 'Giro';

  @override
  String get posTenderAmount => 'Payment Amount';

  @override
  String get posTenderReference => 'Memo';

  @override
  String get posCashTendered => 'Tendered';

  @override
  String get posExactAmount => 'Exact Amount';

  @override
  String get posPaidAmount => 'Paid';

  @override
  String get posRemaining => 'Remaining';

  @override
  String get posChangeDue => 'Change';

  @override
  String get posConfirmPayment => 'Complete';

  @override
  String get posTenderOverpaidNonCash =>
      'A non-cash payment cannot exceed the bill. Change only ever comes from cash.';

  @override
  String get posTenderEmptyCart => 'The cart is still empty';

  @override
  String get posInsufficientCash =>
      'The payments do not cover the bill yet. Add the missing amount.';

  @override
  String get posPaymentSuccess => 'Payment successful';

  @override
  String get posChangeTitle => 'Change';

  @override
  String get posNewSale => 'New Sale';

  @override
  String get posReceiptNumber => 'Sale No.';

  @override
  String get posReceiptTemporary => 'NOT SENT';

  @override
  String posReceiptTemporaryCode(String code) {
    return 'NOT SENT - Code $code';
  }

  @override
  String get posQueuedRef => 'Code';

  @override
  String get posOfflineNotSaved =>
      'Not sent to the server yet. The sale is saved on this tablet and will be sent automatically once there is a connection.';

  @override
  String get posCheckoutStorageFailed =>
      'The sale could not be saved on this tablet. Nothing has been recorded — do not hand over the goods. Try again.';

  @override
  String get queueTitle => 'Pending sales';

  @override
  String get queueSendNow => 'Send now';

  @override
  String get queueEmpty => 'Every sale has been sent.';

  @override
  String get queueLoadFailed =>
      'The queue could not be read. Check this tablet\'s storage, then try again.';

  @override
  String get queueStatusPending => 'Waiting';

  @override
  String get queueStatusFailed => 'Failed';

  @override
  String get queueRetry => 'Retry';

  @override
  String get queueDiscard => 'Discard';

  @override
  String get queueDiscardTitle => 'Discard this sale?';

  @override
  String get queueDiscardDesc =>
      'The goods have already left the shop. Discarding it without sending leaves the drawer short of what was actually received.';

  @override
  String get queueOpenDetail => 'View details';

  @override
  String get menuQueueTitle => 'Pending sales';

  @override
  String menuQueueCount(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count waiting to send',
      one: '$count waiting to send',
    );
    return '$_temp0';
  }

  @override
  String get menuQueueEmpty => 'Every sale has been sent.';

  @override
  String get posCheckoutRejected => 'The sale was not recorded';

  @override
  String get posPaymentFailed => 'The sale could not be sent. Try again.';

  @override
  String get tillDetailAdd => 'Add transaction detail';

  @override
  String tillDetailCustomer(String name) {
    return 'Customer: $name';
  }

  @override
  String tillDetailMemo(String memo) {
    return 'Note: $memo';
  }

  @override
  String tillDetailTable(String number) {
    return 'Table: $number';
  }

  @override
  String tillDetailQueue(String number) {
    return 'Queue: $number';
  }

  @override
  String get tillDetailDone => 'Done';

  @override
  String get tillDetailSelectCustomer => 'Select customer';

  @override
  String get tillDetailClearCustomer => 'Clear customer';

  @override
  String get tillDetailCustomerNone => 'No customer found.';

  @override
  String get tillDetailCustomerFailed =>
      'The customer list could not be read. Check the connection and try again.';

  @override
  String get tillDetailCreateFailed =>
      'The customer could not be saved. Try again.';

  @override
  String get tillDetailCreateNoAnswer =>
      'The server could not be reached. Check the connection and try again.';

  @override
  String get uiPrevious => 'Previous';

  @override
  String get uiNext => 'Next';

  @override
  String get menuShiftDetail => 'Shift detail';

  @override
  String get menuShiftHistory => 'Shift history';

  @override
  String get shiftHistoryTitle => 'Shift History';

  @override
  String get shiftHistoryAll => 'All';

  @override
  String get shiftHistoryEmpty => 'No shifts yet.';

  @override
  String get shiftHistoryLoadFailed =>
      'The shift history could not be loaded. Check the connection and try again.';

  @override
  String get saleDetailTitle => 'Sale detail';

  @override
  String get saleDetailLoadFailed =>
      'The sale could not be read. Check the connection and try again.';

  @override
  String get saleDetailVoided => 'This sale was voided.';

  @override
  String get saleDetailCashier => 'Cashier';

  @override
  String get saleDetailNoItems => 'The goods for this sale are not available.';

  @override
  String get saleDetailUnknownProduct => 'Unknown item';

  @override
  String get saleDetailTax => 'Tax';

  @override
  String get saleDetailPayments => 'Payments';

  @override
  String get saleDetailTendered => 'Received';

  @override
  String get saleDetailNotes => 'Notes';

  @override
  String get shiftDetailTitle => 'Shift detail';

  @override
  String get shiftDetailOpen => 'Open';

  @override
  String get shiftDetailClosed => 'Closed';

  @override
  String get shiftDetailNone => 'No shift is open. Open one from the till.';

  @override
  String shiftDetailHeldDesc(String number, String cashier) {
    return 'Shift $number was opened by $cashier. Its details are only shown to that cashier, or to a supervisor with the Override Cashier Shift permission.';
  }

  @override
  String get shiftDetailLoadFailed =>
      'The shift could not be read. Check the connection and try again.';

  @override
  String get shiftDetailClosedAtLabel => 'Closed at';

  @override
  String get shiftDetailOutletLabel => 'Outlet';

  @override
  String get shiftDetailFiguresTitle => 'Cash count';

  @override
  String get shiftDetailTransactions => 'Transactions';

  @override
  String get shiftDetailTotalSales => 'Total sales';

  @override
  String get shiftDetailOpeningCash => 'Opening cash';

  @override
  String get shiftDetailCashIn => 'Cash in';

  @override
  String get shiftDetailCashOut => 'Cash out';

  @override
  String get shiftDetailCashDrop => 'Cash drop';

  @override
  String get shiftDetailCashOutAndDrop => 'Cash out and drops';

  @override
  String get shiftDetailExpectedCash => 'Expected cash';

  @override
  String get shiftDetailCountedCash => 'Counted cash';

  @override
  String shiftDetailVarianceShort(String amount) {
    return 'Short $amount';
  }

  @override
  String shiftDetailVarianceOver(String amount) {
    return 'Over $amount';
  }

  @override
  String get shiftDetailVarianceNone => 'Exact';

  @override
  String get shiftDetailVarianceLabel => 'Variance';

  @override
  String get shiftDetailByMethodTitle => 'Sales by method';

  @override
  String get shiftDetailNoSales => 'No sales in this shift yet.';

  @override
  String get shiftDetailNotes => 'Notes';

  @override
  String get shiftDetailTabFigures => 'Summary';

  @override
  String get shiftDetailTabSales => 'Sales';

  @override
  String get shiftDetailTabMovements => 'Cash movements';

  @override
  String get shiftDetailSaleVoided => 'Voided';

  @override
  String get shiftDetailMoreFailed => 'Could not load more. Tap to try again.';

  @override
  String get shiftDetailNoMovements => 'No cash in or out in this shift yet.';

  @override
  String get closeShiftTitle => 'Close shift';

  @override
  String get closeShiftLoadFailed =>
      'Closing a shift needs a connection to the server. Check the internet, then try again.';

  @override
  String closeShiftOverrideNotice(String cashier) {
    return 'You are closing a shift held by $cashier. A note is required.';
  }

  @override
  String get closeShiftNotesLabel => 'Note';

  @override
  String get closeShiftNoteNeededVariance =>
      'The drawer does not match the count. Write the reason before closing.';

  @override
  String get closeShiftNoteNeededOverride =>
      'This is not your shift. Write why you are closing it before closing.';

  @override
  String get closeShiftNoteOptional => 'Optional';

  @override
  String get closeShiftButton => 'Close shift';

  @override
  String get closeShiftClosing => 'Closing shift…';

  @override
  String get closeShiftDone => 'Shift closed.';

  @override
  String get closeShiftRefused => 'The shift could not be closed.';

  @override
  String get closeShiftUncertain =>
      'There was no clear answer from the server, so the shift may already be closed. Check before trying to close it again.';

  @override
  String get shiftCloseCheckingQueue => 'Checking for sales not sent yet…';

  @override
  String shiftCloseBlockedByQueue(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other:
          '$count sales at this outlet have not been sent. Tap to open Pending sales.',
      one:
          '$count sale at this outlet has not been sent. Tap to open Pending sales.',
    );
    return '$_temp0';
  }

  @override
  String shiftCloseBlockedByShiftQueue(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other:
          '$count sales of this shift have not been sent. Tap to open Pending sales.',
      one: '1 sale of this shift has not been sent. Tap to open Pending sales.',
    );
    return '$_temp0';
  }

  @override
  String get shiftHistoryOpenShiftsTitle => 'Open shifts at this outlet';

  @override
  String get shiftHistoryOpenShiftsDesc =>
      'Every cashier still holding a shift. Open one to see its details or close it.';

  @override
  String shiftHistoryOpenedAt(String time) {
    return 'Opened $time';
  }

  @override
  String shiftHistoryTransactions(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count transactions',
      one: '1 transaction',
    );
    return '$_temp0';
  }

  @override
  String shiftHistoryOpenShiftsTotal(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count shifts combined',
    );
    return '$_temp0';
  }

  @override
  String shiftHistoryOpenShiftRowLabel(String number, String cashier) {
    return 'Open shift $number held by $cashier';
  }

  @override
  String get shiftHistoryCashierAll => 'All cashiers';

  @override
  String get shiftHistoryCashierClear => 'Clear the cashier filter';

  @override
  String get shiftHistorySearchCashier => 'Search cashier...';

  @override
  String get shiftHistorySearch => 'Search shift number or cashier';

  @override
  String get shiftHistorySearchClear => 'Clear the search';

  @override
  String get shiftHistoryDatesAll => 'All dates';

  @override
  String get shiftHistoryDatesClear => 'Clear the date filter';

  @override
  String get shiftHistoryNoMatch => 'No shifts match the search or filters.';

  @override
  String get cashMovementTitle => 'Record cash in or out';

  @override
  String get cashMovementAmount => 'Amount';

  @override
  String get cashMovementReasonRequired => 'Reason (required)';

  @override
  String get cashMovementReasonHint => 'For example: bought a water gallon';

  @override
  String get cashMovementAccount => 'Account';

  @override
  String get cashMovementAccountRequired => 'Account (required)';

  @override
  String get cashMovementAccountNone => 'Pick an account';

  @override
  String get cashMovementAccountSearch => 'Search accounts';

  @override
  String get cashMovementAccountEmpty => 'No account found.';

  @override
  String get cashMovementAccountFailed =>
      'The accounts could not be read. Check the connection and try again.';

  @override
  String get cashMovementSettingsFailed =>
      'The cash settings could not be read, so this cannot be saved yet. Check the connection and try again.';

  @override
  String get cashMovementDone => 'Cash recorded.';

  @override
  String get cashMovementRefused => 'The cash movement could not be saved.';

  @override
  String get cashMovementUncertain =>
      'There was no clear answer from the server, so this may already be saved. Check the cash movements list before trying again.';

  @override
  String get tillHold => 'Hold';

  @override
  String get tillHoldTitle => 'Hold this basket';

  @override
  String get tillHoldNameLabel => 'Name (optional)';

  @override
  String get tillHoldNameHint => 'For example: Table 4';

  @override
  String get tillHoldDone => 'Basket held.';

  @override
  String get tillHoldNotStored =>
      'The basket could not be saved on this tablet, so it was not held. It is still on the screen.';

  @override
  String get tillResumeNotStored =>
      'The basket on the screen could not be saved, so the other one was not opened. It is still on the screen.';

  @override
  String get tillHeld => 'Held';

  @override
  String tillHeldCount(int count) {
    return 'Held ($count)';
  }

  @override
  String get heldTitle => 'Held baskets';

  @override
  String get heldEmpty => 'No baskets are held.';

  @override
  String get heldResume => 'Resume';

  @override
  String get heldDrop => 'Discard';

  @override
  String get heldDropTitle => 'Discard this basket?';

  @override
  String heldDropDesc(String label) {
    return 'The contents of basket $label will be lost and cannot be recovered.';
  }

  @override
  String get updateReadyMessage => 'Update ready. Restart the app to apply it.';

  @override
  String get nativeUpdateReadyMessage => 'New version ready to install.';

  @override
  String get nativeUpdateAction => 'Install';

  @override
  String get shiftLeaveTitle => 'Shift still active';

  @override
  String shiftLeaveDesc(String number) {
    return 'Shift $number has not been closed. You can still leave the app, but close the shift at the end of your working hours so the drawer cash matches the report.';
  }

  @override
  String get shiftLeaveStay => 'Back to till';

  @override
  String get shiftLeaveConfirm => 'Leave anyway';

  @override
  String menuSignOutShiftOpen(String number) {
    return 'Shift $number has not been closed. If your working hours are over, close the shift first so the drawer cash matches the report.';
  }

  @override
  String get shiftLeaveExitFailed => 'The app could not be closed. Try again.';

  @override
  String shiftLeaveNoticeBody(String number) {
    return 'Shift $number has not been closed. Close the shift at the end of your working hours so the drawer cash matches the report.';
  }

  @override
  String get quickProductButton => 'New Product';

  @override
  String quickProductAddNamed(String q) {
    return 'Add product \"$q\"';
  }

  @override
  String get quickProductTitle => 'Add Product from Till';

  @override
  String get quickProductName => 'Product name';

  @override
  String get quickProductNamePh => 'e.g. Sweet Iced Tea';

  @override
  String get quickProductPrice => 'Selling price';

  @override
  String get quickProductUnit => 'Unit';

  @override
  String get quickProductUnitPcsNew => 'PCS (created on save)';

  @override
  String get quickProductHint =>
      'Saved as a product without stock tracking. An admin can complete its category, type and accounts later.';

  @override
  String get quickProductSave => 'Save & Add to Cart';

  @override
  String quickProductAdded(String name) {
    return '$name added to the cart';
  }

  @override
  String get quickProductUnitsFailed =>
      'The unit list could not be loaded. The product can still be saved with PCS.';

  @override
  String get quickCustomerTitle => 'Add Customer';

  @override
  String get quickCustomerAdd => 'Add customer';

  @override
  String quickCustomerAddNamed(String q) {
    return 'Add customer \"$q\"';
  }

  @override
  String get quickCustomerName => 'Customer name';

  @override
  String get quickCustomerNamePh => 'e.g. Budi Santoso';

  @override
  String get quickCustomerPhone => 'Phone/mobile';

  @override
  String get quickCustomerPhonePh => '08123456789';

  @override
  String get quickCustomerEmail => 'Email';

  @override
  String get quickCustomerEmailPh => 'name@example.com';

  @override
  String get quickCustomerSave => 'Save & Select Customer';

  @override
  String get quickNameRequired => 'Name is required';

  @override
  String get posNote => 'Note';

  @override
  String get tillLineNote => 'Item note';

  @override
  String tillLineNoteFor(String name) {
    return 'Note for $name';
  }

  @override
  String get tillLineNoteLabel => 'Note';

  @override
  String get tillLineNoteHint => 'e.g. not spicy, no ice';

  @override
  String get tillBillDiscount => 'Bill Discount';

  @override
  String get tillBillDiscountMode => 'Bill discount type';

  @override
  String get tillBillDiscountAmount => 'Rp';

  @override
  String get tillBillDiscountPercent => '%';

  @override
  String tillBillDiscountPercentRow(String percent) {
    return 'Bill Discount ($percent%)';
  }

  @override
  String get tillBillDiscountAdd => 'Add';

  @override
  String get tillBillDiscountEdit => 'Edit bill discount';

  @override
  String get tillMoreActions =>
      'More: split the bill, move items and print kitchen tickets';

  @override
  String get tillMoreActionsShort => 'More';

  @override
  String get tillLineDiscount => 'Line Discount';

  @override
  String tillLineDiscountFor(String name) {
    return 'Discount for $name';
  }

  @override
  String get tillLineDiscountPercent => 'Discount (%)';

  @override
  String get tillLineDiscountAmount => 'Discount (Rp)';

  @override
  String tillLineDiscountValue(String value) {
    return 'Discount: $value';
  }

  @override
  String get tillSplitBill => 'Split Bill';

  @override
  String get tillSplitBillTitle => 'Split Bill';

  @override
  String get tillSplitBillDesc =>
      'Pick the items paid for now. The rest stays in the cart for the next person.';

  @override
  String get tillSplitBillSelectAll => 'All';

  @override
  String tillSplitBillSelectAllLabel(String name) {
    return 'Select all $name';
  }

  @override
  String tillSplitBillDecrease(String name) {
    return 'Decrease $name';
  }

  @override
  String tillSplitBillIncrease(String name) {
    return 'Increase $name';
  }

  @override
  String get tillSplitBillSubtotal => 'Subtotal of this part';

  @override
  String get tillSplitBillDiscountShare => 'Share of the bill discount';

  @override
  String get tillSplitBillTotal => 'Total of this part';

  @override
  String get tillSplitBillPay => 'Pay this part';

  @override
  String get tillSplitBillNoneHint => 'Pick at least one item.';

  @override
  String get tillSplitBillAllHint =>
      'Everything is picked. That is the same as paying the whole bill, so use the Pay button.';

  @override
  String tillSplitBillPartPaid(String count) {
    return 'This part is paid. $count items stay in the cart.';
  }

  @override
  String get posContinueRemaining => 'Continue with the rest of the bill';

  @override
  String get tillMoveLines => 'Move items';

  @override
  String get tillMoveLinesTitle => 'Move items to another order';

  @override
  String get tillMoveLinesDesc =>
      'Pick the items to move out of this cart. The bill discount does not move; a line discount moves in proportion to the units.';

  @override
  String get tillMoveLinesTarget => 'Move to';

  @override
  String get tillMoveLinesNewBasket => 'New order';

  @override
  String get tillMoveLinesNewName => 'Name of the new order';

  @override
  String get tillMoveLinesNewNameHint => 'Leave empty to use the current time';

  @override
  String get tillMoveLinesNoneHint => 'Pick at least one item.';

  @override
  String get tillMoveLinesAllHint =>
      'Every item moves, so this cart will be empty.';

  @override
  String get tillMoveLinesConfirm => 'Move';

  @override
  String tillMoveLinesDone(String count, String label) {
    return '$count items moved to order \"$label\".';
  }

  @override
  String get tillMoveLinesTargetMissing =>
      'The destination order is no longer in the held list, so nothing was moved.';

  @override
  String get tillMoveLinesNotStored =>
      'The items could not be moved because the tablet failed to save. The cart is unchanged.';

  @override
  String get heldMerge => 'Merge';

  @override
  String get heldMergeConfirm => 'Merge order';

  @override
  String get heldMergeNeedsCart =>
      'Merge is available once the cart has items. To open a basket, use Resume.';

  @override
  String get heldMergeTitle => 'Merge this order into the cart?';

  @override
  String heldMergeDesc(String label) {
    return 'Every item on order \"$label\" moves into this cart. Order \"$label\" is then removed from the held list.';
  }

  @override
  String heldMergeDropsDiscount(String label, String discount) {
    return 'The bill discount of order \"$label\" ($discount) does not carry over. This cart\'s own discount stays.';
  }

  @override
  String heldMergeDropsCustomer(String label) {
    return 'The customer on order \"$label\" differs from the customer on this cart, so that customer is not kept.';
  }

  @override
  String tillMergeDone(String label) {
    return 'Order \"$label\" is merged into this cart.';
  }

  @override
  String tillMergeGone(String label) {
    return 'Order \"$label\" is no longer in the held list, so nothing was merged.';
  }

  @override
  String get tillMergeNotStored =>
      'The baskets could not be merged because the tablet failed to save. The cart and the held basket are unchanged.';

  @override
  String get receiptTaxIncludedNote => 'Tax included';

  @override
  String receiptDiscountDetail(String detail) {
    return 'Discount ($detail)';
  }

  @override
  String receiptInitialDiscountCustomer(String value) {
    return 'Customer discount $value';
  }

  @override
  String receiptInitialDiscountProduct(String value) {
    return 'Item discount $value';
  }

  @override
  String receiptInitialDiscountCategory(String category, String value) {
    return '$category discount $value';
  }

  @override
  String get tillTotalsDetail => 'Details';

  @override
  String get tillTotalsSummaryOpen => 'Show the total in detail';

  @override
  String tillBillDiscountTooLarge(String total) {
    return 'The bill discount must be less than the total of $total. To give the sale away, leave this discount out and pay with Complimentary.';
  }

  @override
  String get tillBillDiscountRemove => 'Remove discount';

  @override
  String get tillBillDiscountPreview => 'Deduction';

  @override
  String get tillBillDiscountAllExclusive =>
      'Every item already has a promotion that cannot be combined, so this bill cannot get an extra discount.';

  @override
  String tillBillDiscountPromoLocked(String name) {
    return 'This bill already has the promotion $name, so it cannot get an extra discount.';
  }

  @override
  String tillBillDiscountCapped(String amount) {
    return 'The bill discount can be at most $amount, because the other items already have a promotion that cannot be combined.';
  }

  @override
  String get tillPromoShort => 'Promo';

  @override
  String get tillPromoTransaction => 'Transaction promotions';

  @override
  String get tillPromoTransactionDesc =>
      'Promotions that apply once their condition is met. Check the condition first, then choose Use.';

  @override
  String get tillPromoUse => 'Use';

  @override
  String get tillPromoCancel => 'Cancel';

  @override
  String tillPromoApplied(String amount) {
    return 'Applied · $amount';
  }

  @override
  String tillPromoExclusiveLocked(String name) {
    return 'This item already has the promotion $name, so it cannot get an extra discount.';
  }

  @override
  String get tillPromoTransactionAvailable =>
      'Transaction promotions, one can be used';

  @override
  String get tillPromoTransactionInUse =>
      'Transaction promotions, one is applied';

  @override
  String get tillPromoTransactionInUseAvailable =>
      'Transaction promotions, one is applied and another can be used';

  @override
  String get tillLineDiscountPromoAvailable =>
      'Line discount, a promotion applies to this item';

  @override
  String get tillLineDiscountInUse => 'Line discount, a discount is applied';

  @override
  String get tillLineDiscountInUsePromoAvailable =>
      'Line discount, a discount is applied and another promotion applies to this item';

  @override
  String get tillLineNoteFilled => 'Line note, filled in';

  @override
  String tillPromoReasonMinQty(String need, String item, String have) {
    return 'Buy at least $need $item (now $have)';
  }

  @override
  String get tillPromoReasonItems => 'items of this promotion';

  @override
  String tillPromoReasonMinAmount(String need, String have) {
    return 'Spend at least $need (now $have)';
  }

  @override
  String tillPromoReasonNotCombinable(String name) {
    return 'This item already has the promotion $name, so this promotion cannot be added';
  }

  @override
  String tillPromoReasonNotCombinableBill(String name) {
    return 'This bill already has the promotion $name, so this promotion cannot be added';
  }

  @override
  String get tillPromoReasonAllNotCombinable =>
      'Every item already has a promotion that cannot be combined, so this promotion cannot be added';

  @override
  String get tillPromoReasonOtherLine =>
      'The discount goes to a cheaper item in the cart';

  @override
  String get tillPromoReasonNotApplied => 'Cannot be used on this cart yet';

  @override
  String get tillInitialDiscountChange => 'Change';

  @override
  String get tillInitialDiscountChangeTitle => 'Change starting discount';

  @override
  String tillInitialDiscountChangeDesc(String name) {
    return 'New starting discount for $name. The change is logged with the sale.';
  }

  @override
  String get serialKindUnique => 'IMEI';

  @override
  String get serialKindBatch => 'production number';

  @override
  String serialLineUnique(String numbers) {
    return 'IMEI: $numbers';
  }

  @override
  String serialLineBatch(String numbers) {
    return 'Production no.: $numbers';
  }

  @override
  String serialLineMore(String count) {
    return '+$count more';
  }

  @override
  String serialLineEmpty(String kind) {
    return 'Fill in $kind';
  }

  @override
  String serialLineMissing(String count) {
    return '$count missing';
  }

  @override
  String serialLineOpen(
    String kind,
    String product,
    String filled,
    String quantity,
  ) {
    return 'Fill in $kind for $product, $filled of $quantity filled';
  }

  @override
  String serialStepperLocked(String product) {
    return 'The quantity of $product follows its IMEIs. Add one by scanning an IMEI or tapping the product, remove one by deleting its IMEI.';
  }

  @override
  String serialPayMissing(
    String kind,
    String product,
    String filled,
    String quantity,
  ) {
    return 'Fill in the $kind of $product ($filled of $quantity).';
  }

  @override
  String serialPayExceeds(String product, String filled, String quantity) {
    return '$product has $filled numbers for $quantity items. Remove the extra numbers.';
  }

  @override
  String serialNotAvailable(String number) {
    return 'Number $number is not in this outlet\'s stock, or is already in the cart or a held order. Pick another number.';
  }

  @override
  String get serialUnseen => 'Not yet in this device\'s stock';

  @override
  String serialDuplicateCart(String number) {
    return 'Number $number is already in this cart.';
  }

  @override
  String serialDuplicateHeld(String number) {
    return 'Number $number is already in a held order. Resume that order, or remove the number from it first.';
  }

  @override
  String serialCountExceeds(String number) {
    return 'Number $number is more than the items on this line.';
  }

  @override
  String serialScanNoProduct(String number) {
    return 'Number $number belongs to a product this device has not loaded yet. Find the product in the catalogue first, then scan again.';
  }

  @override
  String serialAutofillShort(String product, String filled, String quantity) {
    return 'The production numbers of $product on this device only cover $filled of $quantity. Fill in the rest in the number dialog.';
  }

  @override
  String mergeSerialConflict(String numbers) {
    return 'Cannot merge: IMEI $numbers is in both orders. Remove it from one of them first.';
  }

  @override
  String moveSerialConflict(String numbers, String name) {
    return 'Cannot move: IMEI $numbers is already in $name.';
  }

  @override
  String get splitSerialPick => 'IMEIs paid now';

  @override
  String get moveSerialPick => 'IMEIs that move';

  @override
  String get receiptSerial => 'SN';

  @override
  String get receiptBatch => 'Prod. No.';

  @override
  String get receiptExpiry => 'EXP';

  @override
  String get receiptComponent => 'Component';

  @override
  String serialComponentTitle(String component, String bundle) {
    return 'Component: $component ($bundle)';
  }

  @override
  String serialComponentLine(String component, String text) {
    return '$component: $text';
  }

  @override
  String serialBundleRecipeUnknown(String bundle) {
    return 'The components of $bundle could not be read. Fill in their numbers later through Serial Number Filling in the back office.';
  }

  @override
  String get serialWarnedStatus => 'Sent, some numbers dropped';

  @override
  String serialWarnedSale(String number) {
    return 'Sale $number';
  }

  @override
  String serialWarningRow(String product, String number, String reason) {
    return '$product: number $number dropped, $reason.';
  }

  @override
  String serialWarningLine(String line) {
    return 'Line $line';
  }

  @override
  String get serialReasonNotAvailable => 'not in the outlet\'s warehouse';

  @override
  String get serialReasonFeatureOff =>
      'the Serial/Production Numbers add-on is off';

  @override
  String get serialReasonDuplicate => 'listed twice in this sale';

  @override
  String get serialReasonOther => 'could not be recorded';

  @override
  String get serialWarnedHint =>
      'The sale is recorded without these numbers. Fill them in through Serial Number Filling in the back office.';

  @override
  String serialWarnedDismiss(String number) {
    return 'Dismiss the note on sale $number';
  }

  @override
  String get serialWarnedBadge => 'Numbers incomplete';

  @override
  String get serialWarnedTitle => 'Numbers dropped when the sale was sent';

  @override
  String serialDialogTitle(String product) {
    return 'Serial/Batch No.: $product';
  }

  @override
  String serialCounter(String filled, String quantity) {
    return '$filled of $quantity filled in';
  }

  @override
  String get serialNumberHint => 'Type or scan a number, then press Enter';

  @override
  String get serialAdd => 'Add';

  @override
  String get serialQuantity => 'Quantity';

  @override
  String serialRemove(String number) {
    return 'Remove number $number';
  }

  @override
  String get serialEmpty => 'No numbers on this line yet.';

  @override
  String get serialSave => 'Save';

  @override
  String get serialCancel => 'Cancel';

  @override
  String get serialAutofill => 'Fill automatically';

  @override
  String get serialPick => 'Pick a number from the warehouse';

  @override
  String get serialSearchPlaceholder => 'Search numbers...';

  @override
  String get serialSearchEmpty => 'No matching numbers in this warehouse.';

  @override
  String serialAvailable(String quantity) {
    return '$quantity left';
  }

  @override
  String get serialExpired => 'Expired';

  @override
  String serialZeroQuantity(String number) {
    return 'Number $number still has a quantity of 0. Enter how many, or remove the number.';
  }

  @override
  String get tillRefresh => 'Refresh data';

  @override
  String tillRefreshFailed(String parts) {
    return 'Could not refresh $parts. The till keeps using the last data it read; try again once the connection is back.';
  }

  @override
  String get tillRefreshPartProducts => 'products';

  @override
  String get tillRefreshPartStock => 'stock';

  @override
  String get tillRefreshPartPricing => 'promotions and special prices';

  @override
  String get tillRefreshPartCustomers => 'customers';

  @override
  String get tillRefreshPartSettings => 'till settings';

  @override
  String get tillRefreshPartMenuOptions => 'add-on options';

  @override
  String get tillRefreshPartSerials => 'serial numbers';

  @override
  String get tillRefreshPartPermissions => 'cashier permissions';

  @override
  String get tillRefreshPartPaymentMethods => 'payment methods';

  @override
  String get tillRefreshPartSales => 'salespeople';

  @override
  String get tillRefreshPartProfile => 'profile';

  @override
  String get tillPricingStale =>
      'Promotions and special prices could not be updated. The till is using the last ones it saved.';

  @override
  String tillStatusCopy(String time) {
    return 'Data last updated $time';
  }

  @override
  String tillStatusOfflineShift(String time) {
    return 'Offline, using the last shift read ($time)';
  }

  @override
  String get shiftEndedElsewhere =>
      'The shift you were using was closed on another device. Sales saved on this tablet will still be sent.';

  @override
  String get shiftEndedElsewhereCartHeld =>
      'The shift you were using was closed on another device. The unpaid basket was saved as a held order: open it again from the Held button once a shift is open. Sales saved on this tablet will still be sent.';

  @override
  String get shiftEndedElsewhereCartNotStored =>
      'The shift you were using was closed on another device. The unpaid basket could not be saved on this tablet, so its items need to be entered again once a shift is open. Sales saved on this tablet will still be sent.';

  @override
  String get tillDetailSalesChannel => 'Sales Channel';

  @override
  String get tillDetailSalesChannelLocked =>
      'Changing the channel needs the Change Sales Channel at the Till permission. Ask the store owner to grant it.';

  @override
  String tillSalesChannelMark(String name) {
    return 'Sales channel: $name';
  }

  @override
  String get tillGridBasePrice => 'Selling price';

  @override
  String get tillGridPriceFrom => 'from';

  @override
  String get tillProductViewGrid => 'Grid view';

  @override
  String get tillProductViewList => 'List view';

  @override
  String get quickProductNameRequired => 'Product name (required)';

  @override
  String get quickCustomerNameRequired => 'Customer name (required)';

  @override
  String get cashMovementAmountRequired => 'Amount (required)';

  @override
  String get cashMovementAmountMissing => 'Enter an amount greater than zero.';

  @override
  String get cashMovementReasonMissing => 'Say what the money was for.';

  @override
  String get cashMovementAccountMissing =>
      'Pick the account on the other side of this movement.';

  @override
  String get closeShiftNotesLabelRequired => 'Note (required)';

  @override
  String get pairingCodeLabelRequired => 'Pairing code (required)';

  @override
  String get salesPerson => 'Salesperson';

  @override
  String get noSalesPerson => 'No salesperson';

  @override
  String get salesPersonSearch => 'Search salespeople';

  @override
  String get salesPersonEmpty => 'No matching salesperson';

  @override
  String get salesPersonOffline =>
      'The salesperson list can\'t be loaded because you\'re offline. Connect to the internet, then try again.';

  @override
  String detailSales(String name) {
    return 'Salesperson: $name';
  }

  @override
  String get lineNoteAndSales => 'Note & Salesperson';

  @override
  String lineNoteAndSalesFor(String name) {
    return 'Note & Salesperson for $name';
  }

  @override
  String get lineNoteAndSalesFilled => 'Note & Salesperson, filled in';

  @override
  String lineSalesFollowsBill(String name) {
    return 'Same as the bill ($name)';
  }

  @override
  String get lineSalesNone => 'Same as the bill (none)';

  @override
  String lineSalesName(String name) {
    return 'Salesperson: $name';
  }

  @override
  String get queueActivityNotLinked =>
      'The offline sale was posted, but it was not linked to its visit. Link it on the web.';

  @override
  String get queueActivityNotLinkedCancelled =>
      'The sale is recorded without the link: the visit was cancelled. Check it on the web.';

  @override
  String get queueActivityNotLinkedNotConfirmed =>
      'The sale is recorded without the link: the reservation is not confirmed yet. Confirm it, then link the sale on the web.';

  @override
  String get queueActivityNotLinkedNotFound =>
      'The sale is recorded without the link: the visit was not found. Check it on the web.';

  @override
  String get queueActivityNotLinkedRefused =>
      'The sale is recorded without the link: that visit cannot be linked. Check it on the web.';

  @override
  String get visit => 'Visit';

  @override
  String visitCount(int count) {
    return 'Visit ($count)';
  }

  @override
  String get visitsTitle => 'Today\'s visits';

  @override
  String get visitSearch => 'Search customer name or code, or staff';

  @override
  String get visitNoCustomer => 'No customer';

  @override
  String get visitNoTime => 'No time';

  @override
  String get visitBilled => 'Paid';

  @override
  String visitCharges(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count unpaid charges',
      one: '1 unpaid charge',
    );
    return '$_temp0';
  }

  @override
  String get visitReading => 'Loading the visit charges...';

  @override
  String get visitChargesLoadFailed =>
      'The charges of this visit couldn\'t be loaded. Check the connection, then choose it again.';

  @override
  String visitChargesUnavailable(String products) {
    return '$products can\'t be sold at this outlet, so it isn\'t on the sale. The charge stays unpaid.';
  }

  @override
  String visitChargesInQueue(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other:
          '$count charges are not billed again: a sale still waiting to be sent already covers them.',
      one: '1 charge is not billed again: a sale still waiting to be sent already covers it.',
    );
    return '$_temp0';
  }

  @override
  String visitChargesInHeld(int count, String names) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other:
          '$count charges were not added because they are already in held sales: $names.',
      one:
          '1 charge was not added because it is already in a held sale: $names.',
    );
    return '$_temp0';
  }

  @override
  String visitCartHeld(String name) {
    return 'The previous cart is held as $name.';
  }

  @override
  String get visitCartNotHeld =>
      'The cart on screen couldn\'t be held, so the visit was not opened. The cart is still on screen.';

  @override
  String visitHeldOpened(String name) {
    return 'The charges of this visit are already in the held sale $name, so that sale was opened.';
  }

  @override
  String get visitChargesReleased =>
      'The visit charges were taken off the sale and stay unpaid.';

  @override
  String visitChargesOther(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count charges from another visit on this sale',
      one: '1 charge from another visit on this sale',
    );
    return '$_temp0';
  }

  @override
  String get visitChargesOtherRemove =>
      'Take the charges of the other visit off this sale';

  @override
  String visitChargeWarning(String reason) {
    return 'The offline sale was posted, but some visit charges need checking: $reason';
  }

  @override
  String chargeFrom(String name) {
    return 'From $name';
  }

  @override
  String get chargeFromVisit => 'From the visit';

  @override
  String get chargeLocked =>
      'Filled in by staff. You cannot change the quantity or note, or remove it.';

  @override
  String get chargeSplitWhole => 'Paid whole, not split by quantity.';

  @override
  String get visitsEmpty => 'No visits today.';

  @override
  String get visitsNoMatch => 'No visit matches the search.';

  @override
  String get visitsLoadFailed =>
      'The visit list couldn\'t be loaded. Check the connection, then try again.';

  @override
  String get visitChoose => 'Choose a visit';

  @override
  String get visitChosen => 'Visit chosen';

  @override
  String get visitRemove => 'Remove the visit from this sale';

  @override
  String visitBilledTo(String label) {
    return 'Billed to visit: $label';
  }

  @override
  String get visitStatusPlanned => 'Planned';

  @override
  String get visitStatusRunning => 'In progress';

  @override
  String get visitStatusDone => 'Done';

  @override
  String get visitStatusNoShow => 'No-show';

  @override
  String get attributesTitle => 'Additional Attributes';

  @override
  String attributeRequiredLabel(String label) {
    return '$label (required)';
  }

  @override
  String get attributeRequired => 'This field is required.';

  @override
  String get attributeSelectPlaceholder => 'Choose one';

  @override
  String get attributeOtherOption => 'Other';

  @override
  String get attributeOtherPlaceholder => 'Write another answer';

  @override
  String get attributeAddRow => 'Add row';

  @override
  String get attributeRemoveRow => 'Remove row';

  @override
  String get attributeCatalogPlaceholder => 'Search, then choose';

  @override
  String get attributeCatalogSearch => 'Search by code or name';

  @override
  String get attributeCatalogEmpty => 'Nothing matches.';

  @override
  String get attributeCatalogFailed =>
      'The list couldn\'t be loaded. Check the connection, then try again.';

  @override
  String get attributeFileOnWeb =>
      'Add this customer on the web: this field needs a file attached.';

  @override
  String get shiftFormWebOnly => 'Fill this in on the web.';

  @override
  String get shiftFormOptional => 'You can leave this form empty.';

  @override
  String get shiftFormsLoadFailed =>
      'The shift forms couldn\'t be loaded. Check the connection, then try again.';

  @override
  String shiftFormsCheck(String names) {
    return 'Check your answers in $names.';
  }

  @override
  String get commonClear => 'Clear';

  @override
  String ticketForMenu(String menu) {
    return 'for $menu';
  }

  @override
  String menuOptionsEdit(String name) {
    return 'Change options for $name';
  }

  @override
  String get menuOptionsEditShort => 'Change options';

  @override
  String menuOptionsEditAll(String count, String name) {
    return 'Applies to all $count $name on this line.';
  }

  @override
  String menuOptionsPickExact(int count) {
    return 'Required, pick $count';
  }

  @override
  String menuOptionsPickAtLeast(int min) {
    return 'Required, at least $min';
  }

  @override
  String menuOptionsPickRange(int min, int max) {
    return 'Required, pick $min to $max';
  }

  @override
  String menuOptionsPickUpTo(int max) {
    return 'Optional, max. $max';
  }

  @override
  String get menuOptionsPickAny => 'Optional';

  @override
  String menuOptionsPicked(int count) {
    return '$count picked';
  }

  @override
  String get menuOptionsNone => 'None';

  @override
  String get menuOptionsFree => 'Free';

  @override
  String get menuOptionsQty => 'Menu quantity';

  @override
  String menuOptionsNeedMore(int count, String group) {
    return 'Pick $count more in $group.';
  }

  @override
  String menuOptionsTooMany(int count, String group) {
    return 'Remove $count in $group.';
  }

  @override
  String menuOptionsAdd(String total) {
    return 'Add $total';
  }

  @override
  String menuOptionsSave(String total) {
    return 'Save $total';
  }

  @override
  String menuOptionsGone(String names) {
    return 'No longer offered: $names. These leave the order once you save.';
  }

  @override
  String menuVariantPick(String kind) {
    return 'Pick $kind.';
  }

  @override
  String get menuVariantAdd => 'Add';

  @override
  String addonDiscountEdit(String label, String name) {
    return '$label for $name';
  }

  @override
  String get bookingButton => 'Bookings';

  @override
  String bookingButtonCount(int count) {
    return 'Bookings ($count)';
  }

  @override
  String get bookingInboxTitle => 'Incoming bookings';

  @override
  String bookingWaitingSection(int count) {
    return 'Waiting for an answer ($count)';
  }

  @override
  String get bookingConfirmedSection => 'Just confirmed automatically';

  @override
  String get bookingEmpty => 'No new bookings';

  @override
  String get bookingEmptyDesc =>
      'Online bookings show up here as they come in.';

  @override
  String bookingMoreWaiting(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count more bookings are',
      one: '1 more booking is',
    );
    return '$_temp0 waiting. Answer the ones shown first and the rest will appear.';
  }

  @override
  String get bookingViewOnly =>
      'Your account can only view these bookings. Ask a colleague with the right to confirm or reject them.';

  @override
  String get bookingOverdue => 'The time has passed without an answer';

  @override
  String bookingStaff(String name) {
    return 'Staff: $name';
  }

  @override
  String bookingStaffAssigned(String name) {
    return 'Staff: $name (picked by the system)';
  }

  @override
  String bookingOutlet(String name) {
    return 'Outlet: $name';
  }

  @override
  String bookingNote(String note) {
    return 'Note: $note';
  }

  @override
  String get bookingConfirm => 'Confirm';

  @override
  String get bookingReject => 'Reject';

  @override
  String bookingConfirmed(String name) {
    return 'Booking of $name confirmed.';
  }

  @override
  String bookingRejected(String name) {
    return 'Booking of $name rejected.';
  }

  @override
  String get bookingAnswerNoReply =>
      'The server has not answered, so the result is not certain. Check the connection, then see whether this booking is still waiting.';

  @override
  String bookingRejectTitle(String name) {
    return 'Reject the booking of $name';
  }

  @override
  String get bookingRejectDesc =>
      'A rejected booking becomes cancelled. The reason stays on the schedule and is not sent to the customer.';

  @override
  String get bookingRejectReason => 'Reason (required)';

  @override
  String get bookingRejectReasonHint => 'e.g. the staff is fully booked';

  @override
  String get bookingRejectReasonRequired =>
      'Write why this booking is rejected.';

  @override
  String bookingArrived(String detail) {
    return 'New booking: $detail';
  }

  @override
  String bookingArrivedCount(int count) {
    return '$count new bookings came in';
  }

  @override
  String get bookingArrivedView => 'View';

  @override
  String get bookingSoundTitle => 'Sound for incoming bookings';

  @override
  String get bookingSoundHelp =>
      'Plays once for each new booking on this device.';

  @override
  String get bookingSoundTone => 'Sound';

  @override
  String get bookingSoundToneBell => 'Bell';

  @override
  String get bookingSoundToneMarimba => 'Marimba';

  @override
  String get bookingSoundToneSoft => 'Soft';

  @override
  String get bookingSoundVolume => 'Volume';

  @override
  String get bookingSoundVolumeLow => 'Low';

  @override
  String get bookingSoundVolumeMedium => 'Medium';

  @override
  String get bookingSoundVolumeHigh => 'High';

  @override
  String get bookingSoundTry => 'Try the sound';

  @override
  String get bookingSoundFailed =>
      'The sound could not be played. Check this device\'s speaker, then try again.';
}
