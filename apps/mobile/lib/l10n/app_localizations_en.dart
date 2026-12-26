// ignore: unused_import
import 'package:intl/intl.dart' as intl;

import 'app_localizations.dart';

// ignore_for_file: type=lint

/// The translations for English (`en`).
class AppLocalizationsEn extends AppLocalizations {
  AppLocalizationsEn([String locale = 'en']) : super(locale);

  @override
  String get appName => 'Kafalati';

  @override
  String get tagline => 'Your receipts and warranties in one place';

  @override
  String get switchLanguage => 'العربية';

  @override
  String get loginTitle => 'Welcome back';

  @override
  String get registerTitle => 'New account';

  @override
  String get emailLabel => 'Email';

  @override
  String get passwordLabel => 'Password';

  @override
  String get passwordHint => '10 characters or more';

  @override
  String get showPassword => 'Show password';

  @override
  String get hidePassword => 'Hide password';

  @override
  String get loginAction => 'Log in';

  @override
  String get registerAction => 'Create account';

  @override
  String get goToRegister => 'No account? Create one';

  @override
  String get goToLogin => 'Have an account? Log in';

  @override
  String get emailInvalid => 'Enter a valid email';

  @override
  String get passwordRequired => 'Enter your password';

  @override
  String get passwordTooShort => 'Use at least 10 characters';

  @override
  String get errorInvalidCredentials => 'Email or password is incorrect';

  @override
  String get errorEmailTaken =>
      'This email already has an account. Try logging in';

  @override
  String get errorRateLimited =>
      'Too many attempts. Wait a little, then try again';

  @override
  String get errorOffline => 'No connection. Check your internet and try again';

  @override
  String get errorUnknown =>
      'Something went wrong on our side. Try again shortly';

  @override
  String get sessionExpired => 'Your session has ended. Log in again';

  @override
  String get homeTitle => 'My products';

  @override
  String get homeEmptyTitle => 'No products yet';

  @override
  String get homeEmptyBody =>
      'Your devices will appear here, with the nearest warranty end first';

  @override
  String get logout => 'Log out';

  @override
  String get welcomeTitle => 'Never lose a warranty again';

  @override
  String get welcomeBody =>
      'Kafalati keeps the receipts for your devices and knows when each warranty ends.';

  @override
  String get stepScanTitle => 'Take a photo of the receipt';

  @override
  String get stepScanBody =>
      'We read the store and the date, and you check them before saving.';

  @override
  String get stepTrackTitle => 'See how long is left';

  @override
  String get stepTrackBody =>
      'All your devices in one list, with the nearest warranty end first.';

  @override
  String get stepRemindTitle => 'Get a reminder in time';

  @override
  String get stepRemindBody =>
      '30 days before and again 7 days before, so you can still get a repair.';

  @override
  String get welcomeRegister => 'Create account';

  @override
  String get welcomeLogin => 'Log in';

  @override
  String get back => 'Back';

  @override
  String get fullNameLabel => 'Full name';

  @override
  String get fullNameInvalid =>
      'Enter your name in letters, 2 to 80 characters';

  @override
  String get countryLabel => 'Country';

  @override
  String get phoneLabel => 'Phone number';

  @override
  String get phoneHint => 'Number from another country? Start it with +';

  @override
  String get phoneInvalid =>
      'This number is not right. Check the country and the digits';

  @override
  String get confirmPasswordLabel => 'Confirm password';

  @override
  String get passwordsDiffer => 'The passwords do not match';

  @override
  String get photoAdd => 'Add your photo';

  @override
  String get photoChange => 'Change photo';

  @override
  String get photoOptional => 'Optional';

  @override
  String get photoCamera => 'Take a photo';

  @override
  String get photoGallery => 'Choose from photos';

  @override
  String get photoRemove => 'Remove photo';

  @override
  String get photoAccessDenied =>
      'We could not open the camera or photos. Allow access in the phone settings';

  @override
  String get photoInvalid => 'This photo does not work. Try another one';

  @override
  String get photoSaved => 'Your photo is saved';

  @override
  String get photoRemoved => 'Your photo is removed';

  @override
  String get photoFailedAfterRegister =>
      'Your account is ready, but the photo was not uploaded. Open My page to try again';

  @override
  String get profilePhoto => 'Your profile photo';

  @override
  String get errorCheckFields =>
      'Some details are not right. Check them and try again';

  @override
  String get cancel => 'Cancel';

  @override
  String get retry => 'Try again';

  @override
  String get undo => 'Undo';

  @override
  String get edit => 'Edit';

  @override
  String get delete => 'Delete';

  @override
  String get save => 'Save';

  @override
  String get errorLoad => 'We could not open your saved products';

  @override
  String get errorSave => 'It was not saved. Try again';

  @override
  String get addProduct => 'Add product';

  @override
  String get editProduct => 'Edit product';

  @override
  String get searchHint => 'Search name, store or serial number';

  @override
  String get clearSearch => 'Clear search';

  @override
  String get filterAll => 'All';

  @override
  String get statusValid => 'Valid';

  @override
  String get statusSoon => 'Ending soon';

  @override
  String get statusExpired => 'Expired';

  @override
  String summarySoon(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count warranties end within 30 days',
      one: '1 warranty ends within 30 days',
    );
    return '$_temp0';
  }

  @override
  String get summaryValid => 'No warranty ends within 30 days';

  @override
  String daysLeft(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count days left',
      one: '1 day left',
      zero: 'Ends today',
    );
    return '$_temp0';
  }

  @override
  String monthsLeft(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count months left',
      one: '1 month left',
    );
    return '$_temp0';
  }

  @override
  String endedDaysAgo(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'Ended $count days ago',
      one: 'Ended yesterday',
    );
    return '$_temp0';
  }

  @override
  String endedMonthsAgo(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'Ended $count months ago',
      one: 'Ended 1 month ago',
    );
    return '$_temp0';
  }

  @override
  String get noResultsTitle => 'No results';

  @override
  String get noResultsBody => 'Try another word, or show all products';

  @override
  String get showAll => 'Show all';

  @override
  String get categoryPhones => 'Phones';

  @override
  String get categoryComputers => 'Computers';

  @override
  String get categoryTvAudio => 'TV and audio';

  @override
  String get categoryHomeAppliances => 'Home appliances';

  @override
  String get categoryKitchen => 'Kitchen';

  @override
  String get categoryTools => 'Tools';

  @override
  String get categoryOther => 'Other';

  @override
  String get nameLabel => 'Product name';

  @override
  String get nameHint => 'For example: kitchen fridge';

  @override
  String get nameRequired => 'Enter the product name';

  @override
  String get categoryLabel => 'Type';

  @override
  String get purchaseDateLabel => 'Purchase date';

  @override
  String get purchaseDateHint => 'Choose the date';

  @override
  String get purchaseDateRequired => 'Choose the purchase date';

  @override
  String get warrantyLabel => 'Warranty length';

  @override
  String get warrantyOther => 'Other';

  @override
  String get warrantyMonthsLabel => 'Number of months';

  @override
  String get warrantyRequired => 'Choose the warranty length';

  @override
  String get warrantyInvalid => 'Enter a number from 1 to 600';

  @override
  String warrantyMonths(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count months',
      one: '1 month',
    );
    return '$_temp0';
  }

  @override
  String warrantyYears(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count years',
      one: '1 year',
    );
    return '$_temp0';
  }

  @override
  String warrantyEndsOn(String date) {
    return 'The warranty ends on $date';
  }

  @override
  String get moreDetails => 'More details, optional';

  @override
  String get storeLabel => 'Store';

  @override
  String get priceLabel => 'Price';

  @override
  String get priceInvalid => 'Enter the price in digits, like 12.5';

  @override
  String get currencyLabel => 'Currency';

  @override
  String get serialLabel => 'Serial number';

  @override
  String get notesLabel => 'Notes';

  @override
  String get discardTitle => 'Discard your changes?';

  @override
  String get discardBody => 'What you entered will not be saved';

  @override
  String get discardAction => 'Discard';

  @override
  String get keepEditing => 'Keep editing';

  @override
  String productDeleted(String name) {
    return '$name was deleted';
  }

  @override
  String get productMissingTitle => 'This product is gone';

  @override
  String get productMissingBody => 'You may have deleted it';

  @override
  String get backHome => 'Back to my products';

  @override
  String get warrantyEndLabel => 'Warranty ends';

  @override
  String get remindersLabel => 'Reminders';

  @override
  String get reminderNone => 'No reminder ahead';

  @override
  String reminderBody(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other:
          '$count days of warranty left. If anything is wrong, contact the store now',
      one:
          '1 day of warranty left. If anything is wrong, contact the store now',
    );
    return '$_temp0';
  }

  @override
  String get reminderChannelName => 'Warranty reminders';

  @override
  String get remindersOff =>
      'Notifications are off, so you will not be reminded before a warranty ends';

  @override
  String get remindersTurnOn => 'Turn on notifications';

  @override
  String get logoutTitle => 'Log out?';

  @override
  String get logoutBody =>
      'Your products are saved in your account, and return when you sign in';

  @override
  String get logoutConfirm => 'Log out';

  @override
  String get scanTitle => 'Photograph the receipt';

  @override
  String get scanBody =>
      'We read the details, and you review them before saving';

  @override
  String get scanCamera => 'Open the camera';

  @override
  String get scanManual => 'Enter the details yourself';

  @override
  String get scanReading => 'Reading the receipt';

  @override
  String get scanOtherImage => 'Choose another image';

  @override
  String get scanUnavailable =>
      'Reading receipts is not working now. Enter the details yourself or try later';

  @override
  String get reviewTitle => 'Review the details';

  @override
  String get scanReview =>
      'This is what we read from the receipt. Check it and fill in what is missing before saving';

  @override
  String get scanNothing =>
      'We could not read the receipt. Enter the details yourself, and the image will be saved with them';

  @override
  String get scanSample =>
      'This is sample data, not your receipt, because reading receipts is not turned on for this server';

  @override
  String get scanCheck => 'Check this, it may be wrong';

  @override
  String get receiptImage => 'Receipt image';

  @override
  String get receiptOpen => 'Open the receipt image';

  @override
  String get receiptAdd => 'Add a receipt image';

  @override
  String get receiptChange => 'Change the receipt image';

  @override
  String get receiptMissing => 'The receipt image is not available';

  @override
  String get zoomIn => 'Zoom in';

  @override
  String get zoomOut => 'Zoom out';

  @override
  String get syncSaved => 'Saved in your account';

  @override
  String get syncSaving => 'Saving your changes in your account';

  @override
  String get syncOffline =>
      'No connection. Your products are shown from your phone';

  @override
  String get syncWaiting =>
      'Saved on your phone, and goes to your account once you are online';

  @override
  String get syncFailed =>
      'Not everything is saved in your account yet. We will try again';

  @override
  String get syncLoading => 'Getting your products';

  @override
  String get receiptWaiting =>
      'The receipt image is in your account, and appears here once you are online';

  @override
  String issuesNotice(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count products need your decision',
      one: 'One product needs your decision',
    );
    return '$_temp0';
  }

  @override
  String get issuesOpen => 'Review the changes';

  @override
  String get issuesTitle => 'Changes to review';

  @override
  String get issuesDone => 'Nothing to review';

  @override
  String get issuesDoneBody => 'No changes need your decision';

  @override
  String get issueChanged =>
      'It changed on another device before your edit arrived, so we kept the saved value';

  @override
  String get issueDeleted =>
      'The product was deleted on another device before your edit arrived';

  @override
  String get issueRejected =>
      'The last edit was not saved in your account, but it is still on your phone. Edit the product and save it again';

  @override
  String issueYours(String value) {
    return 'Your edit: $value';
  }

  @override
  String issueSaved(String value) {
    return 'Saved: $value';
  }

  @override
  String get issueUseMine => 'Use my edit';

  @override
  String get issueKeepSaved => 'Keep the saved value';

  @override
  String get issueRestoreProduct => 'Restore the product with my edit';

  @override
  String get issueKeepDeleted => 'Leave it deleted';

  @override
  String get issueDismiss => 'OK';

  @override
  String get issueEmpty => 'Empty';

  @override
  String get issueNoImage => 'No image';

  @override
  String get issueHasImage => 'A different image';

  @override
  String get logoutUnsent =>
      'Some changes are not saved in your account yet. If you log out now, they are lost';

  @override
  String get logoutAnyway => 'Discard them and log out';

  @override
  String get menu => 'Menu';

  @override
  String get myPage => 'My page';

  @override
  String get settings => 'Settings';

  @override
  String get editProfile => 'Edit my details';

  @override
  String get profileSaved => 'Your details are saved';

  @override
  String get savedProducts => 'Saved products';

  @override
  String get memberSince => 'Member since';

  @override
  String get changePassword => 'Change password';

  @override
  String get changePasswordBody =>
      'After the change, you are logged out on your other devices';

  @override
  String get currentPasswordLabel => 'Current password';

  @override
  String get newPasswordLabel => 'New password';

  @override
  String get passwordUnchanged =>
      'Choose a password that differs from the current one';

  @override
  String get passwordChanged => 'Your password is changed';

  @override
  String get errorWrongPassword => 'The current password is incorrect';

  @override
  String get deleteAccount => 'Delete account';

  @override
  String get deleteAccountTitle => 'Delete your account for good?';

  @override
  String get deleteAccountBody =>
      'Your details, products and receipt images are deleted everywhere and cannot be restored';

  @override
  String get deleteAccountConfirm => 'Delete my account';

  @override
  String get deletingAccount => 'Deleting your account';

  @override
  String get accountDeleted => 'Your account is deleted';

  @override
  String get languageTitle => 'Language';

  @override
  String get themeTitle => 'Appearance';

  @override
  String get themeSystem => 'Same as phone';

  @override
  String get themeLight => 'Light';

  @override
  String get themeDark => 'Dark';

  @override
  String get reminderTimesTitle => 'Reminder times';

  @override
  String get reminderTimesBody =>
      'We remind you at 10 in the morning, this long before a warranty ends:';

  @override
  String get reminderTimesNone =>
      'You will get no reminders. Choose at least one time';

  @override
  String daysBefore(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count days',
      one: '1 day',
    );
    return '$_temp0';
  }

  @override
  String get lockSettingTitle => 'App lock';

  @override
  String get lockSettingBody =>
      'Asks for your fingerprint, face or phone code when opening, and after a minute away';

  @override
  String get lockSwitch => 'Lock the app';

  @override
  String get lockUnavailable =>
      'Set up a screen lock in your phone settings first';

  @override
  String get lockTitle => 'Kafalati is locked';

  @override
  String get lockReason => 'Confirm that this is your phone';

  @override
  String get lockFailed =>
      'We could not confirm it is you. Try again in a moment';

  @override
  String get lockOpen => 'Unlock';

  @override
  String get exportTitle => 'Export your products';

  @override
  String get exportBody =>
      'A table that opens in Excel, without the receipt images';

  @override
  String get exportAction => 'Export products';

  @override
  String get exportStatus => 'Warranty status';

  @override
  String get exportEmpty => 'There are no products to export';

  @override
  String get exportFailed => 'The file could not be prepared. Try again';

  @override
  String get nextToEnd => 'Next warranty to end';

  @override
  String get coveredValue => 'Value under warranty';

  @override
  String get coveredValueSome => 'Products without a price are not counted';

  @override
  String get timelineTitle => 'When your warranties end';

  @override
  String get today => 'Today';
}
