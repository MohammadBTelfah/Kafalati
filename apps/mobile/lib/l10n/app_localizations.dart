import 'dart:async';

import 'package:flutter/foundation.dart';
import 'package:flutter/widgets.dart';
import 'package:material_ui/material_ui.dart' show GlobalMaterialLocalizations;
import 'package:intl/intl.dart' as intl;

import 'app_localizations_ar.dart';
import 'app_localizations_en.dart';

// ignore_for_file: type=lint

/// Callers can lookup localized strings with an instance of AppLocalizations
/// returned by `AppLocalizations.of(context)`.
///
/// Applications need to include `AppLocalizations.delegate()` in their app's
/// `localizationDelegates` list, and the locales they support in the app's
/// `supportedLocales` list. For example:
///
/// ```dart
/// import 'l10n/app_localizations.dart';
///
/// return MaterialApp(
///   localizationsDelegates: AppLocalizations.localizationsDelegates,
///   supportedLocales: AppLocalizations.supportedLocales,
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
/// be consistent with the languages listed in the AppLocalizations.supportedLocales
/// property.
abstract class AppLocalizations {
  AppLocalizations(String locale)
    : localeName = intl.Intl.canonicalizedLocale(locale.toString());

  final String localeName;

  static AppLocalizations of(BuildContext context) {
    return Localizations.of<AppLocalizations>(context, AppLocalizations)!;
  }

  static const LocalizationsDelegate<AppLocalizations> delegate =
      _AppLocalizationsDelegate();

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
    Locale('ar'),
    Locale('en'),
  ];

  /// No description provided for @appName.
  ///
  /// In ar, this message translates to:
  /// **'كفالتي'**
  String get appName;

  /// No description provided for @tagline.
  ///
  /// In ar, this message translates to:
  /// **'فواتيرك وكفالاتك في مكان واحد'**
  String get tagline;

  /// No description provided for @switchLanguage.
  ///
  /// In ar, this message translates to:
  /// **'English'**
  String get switchLanguage;

  /// No description provided for @loginTitle.
  ///
  /// In ar, this message translates to:
  /// **'أهلًا بعودتك'**
  String get loginTitle;

  /// No description provided for @registerTitle.
  ///
  /// In ar, this message translates to:
  /// **'حساب جديد'**
  String get registerTitle;

  /// No description provided for @emailLabel.
  ///
  /// In ar, this message translates to:
  /// **'البريد الإلكتروني'**
  String get emailLabel;

  /// No description provided for @passwordLabel.
  ///
  /// In ar, this message translates to:
  /// **'كلمة السر'**
  String get passwordLabel;

  /// No description provided for @passwordHint.
  ///
  /// In ar, this message translates to:
  /// **'10 أحرف أو أكثر'**
  String get passwordHint;

  /// No description provided for @showPassword.
  ///
  /// In ar, this message translates to:
  /// **'إظهار كلمة السر'**
  String get showPassword;

  /// No description provided for @hidePassword.
  ///
  /// In ar, this message translates to:
  /// **'إخفاء كلمة السر'**
  String get hidePassword;

  /// No description provided for @loginAction.
  ///
  /// In ar, this message translates to:
  /// **'دخول'**
  String get loginAction;

  /// No description provided for @registerAction.
  ///
  /// In ar, this message translates to:
  /// **'إنشاء الحساب'**
  String get registerAction;

  /// No description provided for @goToRegister.
  ///
  /// In ar, this message translates to:
  /// **'ما عندك حساب؟ أنشئ واحدًا'**
  String get goToRegister;

  /// No description provided for @goToLogin.
  ///
  /// In ar, this message translates to:
  /// **'عندك حساب؟ ادخل من هنا'**
  String get goToLogin;

  /// No description provided for @emailInvalid.
  ///
  /// In ar, this message translates to:
  /// **'اكتب بريدًا إلكترونيًا صحيحًا'**
  String get emailInvalid;

  /// No description provided for @passwordRequired.
  ///
  /// In ar, this message translates to:
  /// **'اكتب كلمة السر'**
  String get passwordRequired;

  /// No description provided for @passwordTooShort.
  ///
  /// In ar, this message translates to:
  /// **'كلمة السر لازم تكون 10 أحرف أو أكثر'**
  String get passwordTooShort;

  /// No description provided for @errorInvalidCredentials.
  ///
  /// In ar, this message translates to:
  /// **'البريد أو كلمة السر غير صحيحة'**
  String get errorInvalidCredentials;

  /// No description provided for @errorEmailTaken.
  ///
  /// In ar, this message translates to:
  /// **'هذا البريد مسجّل من قبل. جرّب الدخول'**
  String get errorEmailTaken;

  /// No description provided for @errorRateLimited.
  ///
  /// In ar, this message translates to:
  /// **'محاولات كثيرة. انتظر قليلًا ثم جرّب مرة ثانية'**
  String get errorRateLimited;

  /// No description provided for @errorOffline.
  ///
  /// In ar, this message translates to:
  /// **'لا يوجد اتصال. تأكد من الإنترنت وجرّب مرة ثانية'**
  String get errorOffline;

  /// No description provided for @errorUnknown.
  ///
  /// In ar, this message translates to:
  /// **'صار خطأ عندنا. جرّب مرة ثانية بعد قليل'**
  String get errorUnknown;

  /// No description provided for @sessionExpired.
  ///
  /// In ar, this message translates to:
  /// **'انتهت جلستك. ادخل مرة ثانية'**
  String get sessionExpired;

  /// No description provided for @homeTitle.
  ///
  /// In ar, this message translates to:
  /// **'منتجاتي'**
  String get homeTitle;

  /// No description provided for @homeEmptyTitle.
  ///
  /// In ar, this message translates to:
  /// **'لا توجد منتجات بعد'**
  String get homeEmptyTitle;

  /// No description provided for @homeEmptyBody.
  ///
  /// In ar, this message translates to:
  /// **'هنا ستظهر أجهزتك، والأقرب لانتهاء الكفالة أولًا'**
  String get homeEmptyBody;

  /// No description provided for @logout.
  ///
  /// In ar, this message translates to:
  /// **'تسجيل الخروج'**
  String get logout;

  /// No description provided for @welcomeTitle.
  ///
  /// In ar, this message translates to:
  /// **'لا تضيّع كفالة بعد اليوم'**
  String get welcomeTitle;

  /// No description provided for @welcomeBody.
  ///
  /// In ar, this message translates to:
  /// **'كفالتي يحفظ فواتير أجهزتك ويعرف متى تنتهي كفالة كل جهاز.'**
  String get welcomeBody;

  /// No description provided for @stepScanTitle.
  ///
  /// In ar, this message translates to:
  /// **'صوّر الفاتورة'**
  String get stepScanTitle;

  /// No description provided for @stepScanBody.
  ///
  /// In ar, this message translates to:
  /// **'نقرأ منها المتجر والتاريخ، وأنت تراجعها قبل الحفظ.'**
  String get stepScanBody;

  /// No description provided for @stepTrackTitle.
  ///
  /// In ar, this message translates to:
  /// **'اعرف كم بقي'**
  String get stepTrackTitle;

  /// No description provided for @stepTrackBody.
  ///
  /// In ar, this message translates to:
  /// **'كل أجهزتك في قائمة واحدة، والأقرب لانتهاء الكفالة أولًا.'**
  String get stepTrackBody;

  /// No description provided for @stepRemindTitle.
  ///
  /// In ar, this message translates to:
  /// **'نذكّرك قبل الانتهاء'**
  String get stepRemindTitle;

  /// No description provided for @stepRemindBody.
  ///
  /// In ar, this message translates to:
  /// **'قبل 30 يومًا ثم قبل 7 أيام، حتى تلحق تصلّح جهازك.'**
  String get stepRemindBody;

  /// No description provided for @welcomeRegister.
  ///
  /// In ar, this message translates to:
  /// **'تسجيل جديد'**
  String get welcomeRegister;

  /// No description provided for @welcomeLogin.
  ///
  /// In ar, this message translates to:
  /// **'تسجيل الدخول'**
  String get welcomeLogin;

  /// No description provided for @back.
  ///
  /// In ar, this message translates to:
  /// **'رجوع'**
  String get back;

  /// No description provided for @fullNameLabel.
  ///
  /// In ar, this message translates to:
  /// **'الاسم الكامل'**
  String get fullNameLabel;

  /// No description provided for @fullNameInvalid.
  ///
  /// In ar, this message translates to:
  /// **'اكتب اسمك بالحروف، من حرفين إلى 80'**
  String get fullNameInvalid;

  /// No description provided for @countryLabel.
  ///
  /// In ar, this message translates to:
  /// **'الدولة'**
  String get countryLabel;

  /// No description provided for @phoneLabel.
  ///
  /// In ar, this message translates to:
  /// **'رقم الهاتف'**
  String get phoneLabel;

  /// No description provided for @phoneHint.
  ///
  /// In ar, this message translates to:
  /// **'رقم دولة ثانية؟ ابدأه بعلامة +'**
  String get phoneHint;

  /// No description provided for @phoneInvalid.
  ///
  /// In ar, this message translates to:
  /// **'الرقم غير صحيح. تأكد من الدولة وعدد الأرقام'**
  String get phoneInvalid;

  /// No description provided for @confirmPasswordLabel.
  ///
  /// In ar, this message translates to:
  /// **'تأكيد كلمة السر'**
  String get confirmPasswordLabel;

  /// No description provided for @passwordsDiffer.
  ///
  /// In ar, this message translates to:
  /// **'كلمتا السر غير متطابقتين'**
  String get passwordsDiffer;

  /// No description provided for @photoAdd.
  ///
  /// In ar, this message translates to:
  /// **'أضف صورتك'**
  String get photoAdd;

  /// No description provided for @photoChange.
  ///
  /// In ar, this message translates to:
  /// **'غيّر الصورة'**
  String get photoChange;

  /// No description provided for @photoOptional.
  ///
  /// In ar, this message translates to:
  /// **'اختيارية'**
  String get photoOptional;

  /// No description provided for @photoCamera.
  ///
  /// In ar, this message translates to:
  /// **'التقط صورة'**
  String get photoCamera;

  /// No description provided for @photoGallery.
  ///
  /// In ar, this message translates to:
  /// **'اختر من الصور'**
  String get photoGallery;

  /// No description provided for @photoRemove.
  ///
  /// In ar, this message translates to:
  /// **'احذف الصورة'**
  String get photoRemove;

  /// No description provided for @photoAccessDenied.
  ///
  /// In ar, this message translates to:
  /// **'ما قدرنا نفتح الكاميرا أو الصور. فعّل الإذن من إعدادات الهاتف'**
  String get photoAccessDenied;

  /// No description provided for @photoInvalid.
  ///
  /// In ar, this message translates to:
  /// **'هذه الصورة لا تعمل. جرّب صورة ثانية'**
  String get photoInvalid;

  /// No description provided for @photoSaved.
  ///
  /// In ar, this message translates to:
  /// **'تم حفظ صورتك'**
  String get photoSaved;

  /// No description provided for @photoRemoved.
  ///
  /// In ar, this message translates to:
  /// **'تم حذف صورتك'**
  String get photoRemoved;

  /// No description provided for @photoFailedAfterRegister.
  ///
  /// In ar, this message translates to:
  /// **'حسابك جاهز، لكن الصورة لم تُرفع. افتح «حسابي» لتجرّب مرة ثانية'**
  String get photoFailedAfterRegister;

  /// No description provided for @profilePhoto.
  ///
  /// In ar, this message translates to:
  /// **'صورتك الشخصية'**
  String get profilePhoto;

  /// No description provided for @errorCheckFields.
  ///
  /// In ar, this message translates to:
  /// **'بعض المعلومات غير صحيحة. راجعها وجرّب مرة ثانية'**
  String get errorCheckFields;

  /// No description provided for @cancel.
  ///
  /// In ar, this message translates to:
  /// **'إلغاء'**
  String get cancel;

  /// No description provided for @retry.
  ///
  /// In ar, this message translates to:
  /// **'جرّب مرة ثانية'**
  String get retry;

  /// No description provided for @undo.
  ///
  /// In ar, this message translates to:
  /// **'تراجع'**
  String get undo;

  /// No description provided for @edit.
  ///
  /// In ar, this message translates to:
  /// **'تعديل'**
  String get edit;

  /// No description provided for @delete.
  ///
  /// In ar, this message translates to:
  /// **'حذف'**
  String get delete;

  /// No description provided for @save.
  ///
  /// In ar, this message translates to:
  /// **'حفظ'**
  String get save;

  /// No description provided for @errorLoad.
  ///
  /// In ar, this message translates to:
  /// **'ما قدرنا نفتح منتجاتك المحفوظة'**
  String get errorLoad;

  /// No description provided for @errorSave.
  ///
  /// In ar, this message translates to:
  /// **'ما انحفظ. جرّب مرة ثانية'**
  String get errorSave;

  /// No description provided for @addProduct.
  ///
  /// In ar, this message translates to:
  /// **'أضف منتج'**
  String get addProduct;

  /// No description provided for @editProduct.
  ///
  /// In ar, this message translates to:
  /// **'تعديل المنتج'**
  String get editProduct;

  /// No description provided for @searchHint.
  ///
  /// In ar, this message translates to:
  /// **'ابحث بالاسم أو المتجر أو الرقم التسلسلي'**
  String get searchHint;

  /// No description provided for @clearSearch.
  ///
  /// In ar, this message translates to:
  /// **'امسح البحث'**
  String get clearSearch;

  /// No description provided for @filterAll.
  ///
  /// In ar, this message translates to:
  /// **'الكل'**
  String get filterAll;

  /// No description provided for @statusValid.
  ///
  /// In ar, this message translates to:
  /// **'سارية'**
  String get statusValid;

  /// No description provided for @statusSoon.
  ///
  /// In ar, this message translates to:
  /// **'تنتهي قريبًا'**
  String get statusSoon;

  /// No description provided for @statusExpired.
  ///
  /// In ar, this message translates to:
  /// **'منتهية'**
  String get statusExpired;

  /// No description provided for @summarySoon.
  ///
  /// In ar, this message translates to:
  /// **'{count, plural, =1{كفالة واحدة تنتهي خلال 30 يومًا} =2{كفالتان تنتهيان خلال 30 يومًا} few{{count} كفالات تنتهي خلال 30 يومًا} many{{count} كفالة تنتهي خلال 30 يومًا} other{{count} كفالة تنتهي خلال 30 يومًا}}'**
  String summarySoon(int count);

  /// No description provided for @summaryValid.
  ///
  /// In ar, this message translates to:
  /// **'لا كفالة تنتهي خلال 30 يومًا'**
  String get summaryValid;

  /// No description provided for @daysLeft.
  ///
  /// In ar, this message translates to:
  /// **'{count, plural, =0{تنتهي اليوم} =1{باقي يوم واحد} =2{باقي يومان} few{باقي {count} أيام} many{باقي {count} يومًا} other{باقي {count} يوم}}'**
  String daysLeft(int count);

  /// No description provided for @monthsLeft.
  ///
  /// In ar, this message translates to:
  /// **'{count, plural, =1{باقي شهر واحد} =2{باقي شهران} few{باقي {count} أشهر} many{باقي {count} شهرًا} other{باقي {count} شهر}}'**
  String monthsLeft(int count);

  /// No description provided for @endedDaysAgo.
  ///
  /// In ar, this message translates to:
  /// **'{count, plural, =1{انتهت أمس} =2{انتهت قبل يومين} few{انتهت قبل {count} أيام} many{انتهت قبل {count} يومًا} other{انتهت قبل {count} يوم}}'**
  String endedDaysAgo(int count);

  /// No description provided for @endedMonthsAgo.
  ///
  /// In ar, this message translates to:
  /// **'{count, plural, =1{انتهت قبل شهر} =2{انتهت قبل شهرين} few{انتهت قبل {count} أشهر} many{انتهت قبل {count} شهرًا} other{انتهت قبل {count} شهر}}'**
  String endedMonthsAgo(int count);

  /// No description provided for @noResultsTitle.
  ///
  /// In ar, this message translates to:
  /// **'لا توجد نتائج'**
  String get noResultsTitle;

  /// No description provided for @noResultsBody.
  ///
  /// In ar, this message translates to:
  /// **'جرّب كلمة ثانية أو اعرض كل المنتجات'**
  String get noResultsBody;

  /// No description provided for @showAll.
  ///
  /// In ar, this message translates to:
  /// **'اعرض الكل'**
  String get showAll;

  /// No description provided for @categoryPhones.
  ///
  /// In ar, this message translates to:
  /// **'هواتف'**
  String get categoryPhones;

  /// No description provided for @categoryComputers.
  ///
  /// In ar, this message translates to:
  /// **'كمبيوتر'**
  String get categoryComputers;

  /// No description provided for @categoryTvAudio.
  ///
  /// In ar, this message translates to:
  /// **'تلفزيون وصوتيات'**
  String get categoryTvAudio;

  /// No description provided for @categoryHomeAppliances.
  ///
  /// In ar, this message translates to:
  /// **'أجهزة منزلية'**
  String get categoryHomeAppliances;

  /// No description provided for @categoryKitchen.
  ///
  /// In ar, this message translates to:
  /// **'مطبخ'**
  String get categoryKitchen;

  /// No description provided for @categoryTools.
  ///
  /// In ar, this message translates to:
  /// **'عدد وأدوات'**
  String get categoryTools;

  /// No description provided for @categoryOther.
  ///
  /// In ar, this message translates to:
  /// **'أخرى'**
  String get categoryOther;

  /// No description provided for @nameLabel.
  ///
  /// In ar, this message translates to:
  /// **'اسم المنتج'**
  String get nameLabel;

  /// No description provided for @nameHint.
  ///
  /// In ar, this message translates to:
  /// **'مثلًا: ثلاجة المطبخ'**
  String get nameHint;

  /// No description provided for @nameRequired.
  ///
  /// In ar, this message translates to:
  /// **'اكتب اسم المنتج'**
  String get nameRequired;

  /// No description provided for @categoryLabel.
  ///
  /// In ar, this message translates to:
  /// **'النوع'**
  String get categoryLabel;

  /// No description provided for @purchaseDateLabel.
  ///
  /// In ar, this message translates to:
  /// **'تاريخ الشراء'**
  String get purchaseDateLabel;

  /// No description provided for @purchaseDateHint.
  ///
  /// In ar, this message translates to:
  /// **'اختر التاريخ'**
  String get purchaseDateHint;

  /// No description provided for @purchaseDateRequired.
  ///
  /// In ar, this message translates to:
  /// **'اختر تاريخ الشراء'**
  String get purchaseDateRequired;

  /// No description provided for @warrantyLabel.
  ///
  /// In ar, this message translates to:
  /// **'مدة الكفالة'**
  String get warrantyLabel;

  /// No description provided for @warrantyOther.
  ///
  /// In ar, this message translates to:
  /// **'مدة أخرى'**
  String get warrantyOther;

  /// No description provided for @warrantyMonthsLabel.
  ///
  /// In ar, this message translates to:
  /// **'عدد الأشهر'**
  String get warrantyMonthsLabel;

  /// No description provided for @warrantyRequired.
  ///
  /// In ar, this message translates to:
  /// **'اختر مدة الكفالة'**
  String get warrantyRequired;

  /// No description provided for @warrantyInvalid.
  ///
  /// In ar, this message translates to:
  /// **'اكتب رقمًا من 1 إلى 600'**
  String get warrantyInvalid;

  /// No description provided for @warrantyMonths.
  ///
  /// In ar, this message translates to:
  /// **'{count, plural, =1{شهر واحد} =2{شهران} few{{count} أشهر} many{{count} شهرًا} other{{count} شهر}}'**
  String warrantyMonths(int count);

  /// No description provided for @warrantyYears.
  ///
  /// In ar, this message translates to:
  /// **'{count, plural, =1{سنة} =2{سنتان} few{{count} سنوات} many{{count} سنة} other{{count} سنة}}'**
  String warrantyYears(int count);

  /// No description provided for @warrantyEndsOn.
  ///
  /// In ar, this message translates to:
  /// **'تنتهي الكفالة في {date}'**
  String warrantyEndsOn(String date);

  /// No description provided for @moreDetails.
  ///
  /// In ar, this message translates to:
  /// **'معلومات إضافية، اختيارية'**
  String get moreDetails;

  /// No description provided for @storeLabel.
  ///
  /// In ar, this message translates to:
  /// **'المتجر'**
  String get storeLabel;

  /// No description provided for @priceLabel.
  ///
  /// In ar, this message translates to:
  /// **'السعر'**
  String get priceLabel;

  /// No description provided for @priceInvalid.
  ///
  /// In ar, this message translates to:
  /// **'اكتب السعر بالأرقام، مثل 12.5'**
  String get priceInvalid;

  /// No description provided for @currencyLabel.
  ///
  /// In ar, this message translates to:
  /// **'العملة'**
  String get currencyLabel;

  /// No description provided for @serialLabel.
  ///
  /// In ar, this message translates to:
  /// **'الرقم التسلسلي'**
  String get serialLabel;

  /// No description provided for @notesLabel.
  ///
  /// In ar, this message translates to:
  /// **'ملاحظات'**
  String get notesLabel;

  /// No description provided for @discardTitle.
  ///
  /// In ar, this message translates to:
  /// **'تترك التعديلات؟'**
  String get discardTitle;

  /// No description provided for @discardBody.
  ///
  /// In ar, this message translates to:
  /// **'ما كتبته لن يُحفظ'**
  String get discardBody;

  /// No description provided for @discardAction.
  ///
  /// In ar, this message translates to:
  /// **'اتركها'**
  String get discardAction;

  /// No description provided for @keepEditing.
  ///
  /// In ar, this message translates to:
  /// **'أكمل التعديل'**
  String get keepEditing;

  /// No description provided for @productDeleted.
  ///
  /// In ar, this message translates to:
  /// **'تم حذف {name}'**
  String productDeleted(String name);

  /// No description provided for @productMissingTitle.
  ///
  /// In ar, this message translates to:
  /// **'المنتج غير موجود'**
  String get productMissingTitle;

  /// No description provided for @productMissingBody.
  ///
  /// In ar, this message translates to:
  /// **'ربما حذفته من قبل'**
  String get productMissingBody;

  /// No description provided for @backHome.
  ///
  /// In ar, this message translates to:
  /// **'ارجع إلى منتجاتي'**
  String get backHome;

  /// No description provided for @warrantyEndLabel.
  ///
  /// In ar, this message translates to:
  /// **'نهاية الكفالة'**
  String get warrantyEndLabel;

  /// No description provided for @remindersLabel.
  ///
  /// In ar, this message translates to:
  /// **'التذكيرات'**
  String get remindersLabel;

  /// No description provided for @reminderNone.
  ///
  /// In ar, this message translates to:
  /// **'لا يوجد تذكير قادم'**
  String get reminderNone;

  /// No description provided for @reminderBody.
  ///
  /// In ar, this message translates to:
  /// **'{count, plural, =1{باقي يوم واحد على نهاية الكفالة. إذا في عطل، راجع المتجر الآن} few{باقي {count} أيام على نهاية الكفالة. إذا في عطل، راجع المتجر الآن} many{باقي {count} يومًا على نهاية الكفالة. إذا في عطل، راجع المتجر الآن} other{باقي {count} يوم على نهاية الكفالة. إذا في عطل، راجع المتجر الآن}}'**
  String reminderBody(int count);

  /// No description provided for @reminderChannelName.
  ///
  /// In ar, this message translates to:
  /// **'تذكيرات الكفالة'**
  String get reminderChannelName;

  /// No description provided for @remindersOff.
  ///
  /// In ar, this message translates to:
  /// **'الإشعارات مغلقة، ولن يصلك تذكير قبل انتهاء الكفالة'**
  String get remindersOff;

  /// No description provided for @remindersTurnOn.
  ///
  /// In ar, this message translates to:
  /// **'فعّل الإشعارات'**
  String get remindersTurnOn;

  /// No description provided for @logoutTitle.
  ///
  /// In ar, this message translates to:
  /// **'تسجيل الخروج؟'**
  String get logoutTitle;

  /// No description provided for @logoutBody.
  ///
  /// In ar, this message translates to:
  /// **'منتجاتك محفوظة في حسابك، وترجع عندما تسجّل الدخول'**
  String get logoutBody;

  /// No description provided for @logoutConfirm.
  ///
  /// In ar, this message translates to:
  /// **'اخرج'**
  String get logoutConfirm;

  /// No description provided for @scanTitle.
  ///
  /// In ar, this message translates to:
  /// **'صوّر الفاتورة'**
  String get scanTitle;

  /// No description provided for @scanBody.
  ///
  /// In ar, this message translates to:
  /// **'نقرأ منها البيانات، وأنت تراجعها قبل الحفظ'**
  String get scanBody;

  /// No description provided for @scanCamera.
  ///
  /// In ar, this message translates to:
  /// **'افتح الكاميرا'**
  String get scanCamera;

  /// No description provided for @scanManual.
  ///
  /// In ar, this message translates to:
  /// **'اكتب البيانات بنفسك'**
  String get scanManual;

  /// No description provided for @scanReading.
  ///
  /// In ar, this message translates to:
  /// **'نقرأ الفاتورة'**
  String get scanReading;

  /// No description provided for @scanOtherImage.
  ///
  /// In ar, this message translates to:
  /// **'اختر صورة ثانية'**
  String get scanOtherImage;

  /// No description provided for @scanUnavailable.
  ///
  /// In ar, this message translates to:
  /// **'قراءة الفواتير لا تعمل الآن. اكتب البيانات بنفسك أو جرّب لاحقًا'**
  String get scanUnavailable;

  /// No description provided for @reviewTitle.
  ///
  /// In ar, this message translates to:
  /// **'راجع البيانات'**
  String get reviewTitle;

  /// No description provided for @scanReview.
  ///
  /// In ar, this message translates to:
  /// **'هذا ما قرأناه من الفاتورة. راجعه وأكمل الناقص قبل الحفظ'**
  String get scanReview;

  /// No description provided for @scanNothing.
  ///
  /// In ar, this message translates to:
  /// **'لم نستطع قراءة الفاتورة. اكتب البيانات بنفسك، والصورة ستُحفظ معها'**
  String get scanNothing;

  /// No description provided for @scanSample.
  ///
  /// In ar, this message translates to:
  /// **'هذه بيانات تجريبية وليست من فاتورتك، لأن قراءة الفواتير غير مفعّلة على الخادم'**
  String get scanSample;

  /// No description provided for @scanCheck.
  ///
  /// In ar, this message translates to:
  /// **'تأكد منه، قد لا يكون صحيحًا'**
  String get scanCheck;

  /// No description provided for @receiptImage.
  ///
  /// In ar, this message translates to:
  /// **'صورة الفاتورة'**
  String get receiptImage;

  /// No description provided for @receiptOpen.
  ///
  /// In ar, this message translates to:
  /// **'افتح صورة الفاتورة'**
  String get receiptOpen;

  /// No description provided for @receiptAdd.
  ///
  /// In ar, this message translates to:
  /// **'أضف صورة الفاتورة'**
  String get receiptAdd;

  /// No description provided for @receiptChange.
  ///
  /// In ar, this message translates to:
  /// **'غيّر صورة الفاتورة'**
  String get receiptChange;

  /// No description provided for @receiptMissing.
  ///
  /// In ar, this message translates to:
  /// **'صورة الفاتورة غير متوفرة'**
  String get receiptMissing;

  /// No description provided for @zoomIn.
  ///
  /// In ar, this message translates to:
  /// **'تكبير'**
  String get zoomIn;

  /// No description provided for @zoomOut.
  ///
  /// In ar, this message translates to:
  /// **'تصغير'**
  String get zoomOut;

  /// No description provided for @syncSaved.
  ///
  /// In ar, this message translates to:
  /// **'محفوظ في حسابك'**
  String get syncSaved;

  /// No description provided for @syncSaving.
  ///
  /// In ar, this message translates to:
  /// **'نحفظ التغييرات في حسابك'**
  String get syncSaving;

  /// No description provided for @syncOffline.
  ///
  /// In ar, this message translates to:
  /// **'لا يوجد اتصال. منتجاتك ظاهرة من هاتفك'**
  String get syncOffline;

  /// No description provided for @syncWaiting.
  ///
  /// In ar, this message translates to:
  /// **'محفوظ على هاتفك، وينتقل إلى حسابك عند الاتصال'**
  String get syncWaiting;

  /// No description provided for @syncFailed.
  ///
  /// In ar, this message translates to:
  /// **'لم نحفظ كل شيء في حسابك بعد. سنجرّب مرة ثانية'**
  String get syncFailed;

  /// No description provided for @syncLoading.
  ///
  /// In ar, this message translates to:
  /// **'نحضر منتجاتك'**
  String get syncLoading;

  /// No description provided for @receiptWaiting.
  ///
  /// In ar, this message translates to:
  /// **'صورة الفاتورة محفوظة في حسابك، وتظهر هنا عند الاتصال'**
  String get receiptWaiting;

  /// No description provided for @issuesNotice.
  ///
  /// In ar, this message translates to:
  /// **'{count, plural, =1{منتج واحد يحتاج قرارك} =2{منتجان يحتاجان قرارك} few{{count} منتجات تحتاج قرارك} other{{count} منتجًا يحتاج قرارك}}'**
  String issuesNotice(int count);

  /// No description provided for @issuesOpen.
  ///
  /// In ar, this message translates to:
  /// **'راجع التغييرات'**
  String get issuesOpen;

  /// No description provided for @issuesTitle.
  ///
  /// In ar, this message translates to:
  /// **'تغييرات للمراجعة'**
  String get issuesTitle;

  /// No description provided for @issuesDone.
  ///
  /// In ar, this message translates to:
  /// **'لا يوجد شيء للمراجعة'**
  String get issuesDone;

  /// No description provided for @issuesDoneBody.
  ///
  /// In ar, this message translates to:
  /// **'لا توجد تغييرات تحتاج قرارك'**
  String get issuesDoneBody;

  /// No description provided for @issueChanged.
  ///
  /// In ar, this message translates to:
  /// **'تغيّر على جهاز آخر قبل أن يصل تعديلك، فأبقينا القيمة المحفوظة'**
  String get issueChanged;

  /// No description provided for @issueDeleted.
  ///
  /// In ar, this message translates to:
  /// **'حُذف المنتج من جهاز آخر قبل أن يصل تعديلك'**
  String get issueDeleted;

  /// No description provided for @issueRejected.
  ///
  /// In ar, this message translates to:
  /// **'لم يُحفظ آخر تعديل في حسابك، لكنه ما زال على هاتفك. عدّل المنتج واحفظه من جديد'**
  String get issueRejected;

  /// No description provided for @issueYours.
  ///
  /// In ar, this message translates to:
  /// **'تعديلك: {value}'**
  String issueYours(String value);

  /// No description provided for @issueSaved.
  ///
  /// In ar, this message translates to:
  /// **'المحفوظ: {value}'**
  String issueSaved(String value);

  /// No description provided for @issueUseMine.
  ///
  /// In ar, this message translates to:
  /// **'استعد تعديلي'**
  String get issueUseMine;

  /// No description provided for @issueKeepSaved.
  ///
  /// In ar, this message translates to:
  /// **'أبقِ المحفوظ'**
  String get issueKeepSaved;

  /// No description provided for @issueRestoreProduct.
  ///
  /// In ar, this message translates to:
  /// **'استعد المنتج مع تعديلي'**
  String get issueRestoreProduct;

  /// No description provided for @issueKeepDeleted.
  ///
  /// In ar, this message translates to:
  /// **'اتركه محذوفًا'**
  String get issueKeepDeleted;

  /// No description provided for @issueDismiss.
  ///
  /// In ar, this message translates to:
  /// **'حسنًا'**
  String get issueDismiss;

  /// No description provided for @issueEmpty.
  ///
  /// In ar, this message translates to:
  /// **'فارغ'**
  String get issueEmpty;

  /// No description provided for @issueNoImage.
  ///
  /// In ar, this message translates to:
  /// **'بدون صورة'**
  String get issueNoImage;

  /// No description provided for @issueHasImage.
  ///
  /// In ar, this message translates to:
  /// **'صورة أخرى'**
  String get issueHasImage;

  /// No description provided for @logoutUnsent.
  ///
  /// In ar, this message translates to:
  /// **'عندك تغييرات لم تُحفظ في حسابك بعد. إذا خرجت الآن ستضيع'**
  String get logoutUnsent;

  /// No description provided for @logoutAnyway.
  ///
  /// In ar, this message translates to:
  /// **'احذفها واخرج'**
  String get logoutAnyway;

  /// No description provided for @menu.
  ///
  /// In ar, this message translates to:
  /// **'القائمة'**
  String get menu;

  /// No description provided for @myPage.
  ///
  /// In ar, this message translates to:
  /// **'حسابي'**
  String get myPage;

  /// No description provided for @settings.
  ///
  /// In ar, this message translates to:
  /// **'الإعدادات'**
  String get settings;

  /// No description provided for @editProfile.
  ///
  /// In ar, this message translates to:
  /// **'تعديل بياناتي'**
  String get editProfile;

  /// No description provided for @profileSaved.
  ///
  /// In ar, this message translates to:
  /// **'تم حفظ بياناتك'**
  String get profileSaved;

  /// No description provided for @savedProducts.
  ///
  /// In ar, this message translates to:
  /// **'المنتجات المحفوظة'**
  String get savedProducts;

  /// No description provided for @memberSince.
  ///
  /// In ar, this message translates to:
  /// **'حسابك منذ'**
  String get memberSince;

  /// No description provided for @changePassword.
  ///
  /// In ar, this message translates to:
  /// **'تغيير كلمة السر'**
  String get changePassword;

  /// No description provided for @changePasswordBody.
  ///
  /// In ar, this message translates to:
  /// **'بعد التغيير نسجّل خروجك من أجهزتك الأخرى'**
  String get changePasswordBody;

  /// No description provided for @currentPasswordLabel.
  ///
  /// In ar, this message translates to:
  /// **'كلمة السر الحالية'**
  String get currentPasswordLabel;

  /// No description provided for @newPasswordLabel.
  ///
  /// In ar, this message translates to:
  /// **'كلمة السر الجديدة'**
  String get newPasswordLabel;

  /// No description provided for @passwordUnchanged.
  ///
  /// In ar, this message translates to:
  /// **'اختر كلمة سر مختلفة عن الحالية'**
  String get passwordUnchanged;

  /// No description provided for @passwordChanged.
  ///
  /// In ar, this message translates to:
  /// **'تغيّرت كلمة السر'**
  String get passwordChanged;

  /// No description provided for @errorWrongPassword.
  ///
  /// In ar, this message translates to:
  /// **'كلمة السر الحالية غير صحيحة'**
  String get errorWrongPassword;

  /// No description provided for @deleteAccount.
  ///
  /// In ar, this message translates to:
  /// **'حذف الحساب'**
  String get deleteAccount;

  /// No description provided for @deleteAccountTitle.
  ///
  /// In ar, this message translates to:
  /// **'تحذف حسابك نهائيًا؟'**
  String get deleteAccountTitle;

  /// No description provided for @deleteAccountBody.
  ///
  /// In ar, this message translates to:
  /// **'نحذف بياناتك ومنتجاتك وصور فواتيرك من كل مكان، ولا يمكن استعادتها'**
  String get deleteAccountBody;

  /// No description provided for @deleteAccountConfirm.
  ///
  /// In ar, this message translates to:
  /// **'احذف حسابي'**
  String get deleteAccountConfirm;

  /// No description provided for @deletingAccount.
  ///
  /// In ar, this message translates to:
  /// **'نحذف حسابك'**
  String get deletingAccount;

  /// No description provided for @accountDeleted.
  ///
  /// In ar, this message translates to:
  /// **'تم حذف حسابك'**
  String get accountDeleted;

  /// No description provided for @languageTitle.
  ///
  /// In ar, this message translates to:
  /// **'اللغة'**
  String get languageTitle;

  /// No description provided for @themeTitle.
  ///
  /// In ar, this message translates to:
  /// **'المظهر'**
  String get themeTitle;

  /// No description provided for @themeSystem.
  ///
  /// In ar, this message translates to:
  /// **'مثل الهاتف'**
  String get themeSystem;

  /// No description provided for @themeLight.
  ///
  /// In ar, this message translates to:
  /// **'فاتح'**
  String get themeLight;

  /// No description provided for @themeDark.
  ///
  /// In ar, this message translates to:
  /// **'داكن'**
  String get themeDark;

  /// No description provided for @reminderTimesTitle.
  ///
  /// In ar, this message translates to:
  /// **'موعد التذكير'**
  String get reminderTimesTitle;

  /// No description provided for @reminderTimesBody.
  ///
  /// In ar, this message translates to:
  /// **'نذكّرك الساعة 10 صباحًا قبل انتهاء الكفالة بـ:'**
  String get reminderTimesBody;

  /// No description provided for @reminderTimesNone.
  ///
  /// In ar, this message translates to:
  /// **'لن يصلك أي تذكير. اختر موعدًا واحدًا على الأقل'**
  String get reminderTimesNone;

  /// No description provided for @daysBefore.
  ///
  /// In ar, this message translates to:
  /// **'{count, plural, =1{يوم واحد} few{{count} أيام} many{{count} يومًا} other{{count} يوم}}'**
  String daysBefore(int count);

  /// No description provided for @lockSettingTitle.
  ///
  /// In ar, this message translates to:
  /// **'قفل التطبيق'**
  String get lockSettingTitle;

  /// No description provided for @lockSettingBody.
  ///
  /// In ar, this message translates to:
  /// **'نطلب البصمة أو الوجه أو رمز الهاتف عند الفتح، وبعد دقيقة خارج التطبيق'**
  String get lockSettingBody;

  /// No description provided for @lockSwitch.
  ///
  /// In ar, this message translates to:
  /// **'اقفل التطبيق'**
  String get lockSwitch;

  /// No description provided for @lockUnavailable.
  ///
  /// In ar, this message translates to:
  /// **'فعّل قفل الشاشة في إعدادات هاتفك أولًا'**
  String get lockUnavailable;

  /// No description provided for @lockTitle.
  ///
  /// In ar, this message translates to:
  /// **'كفالتي مقفل'**
  String get lockTitle;

  /// No description provided for @lockReason.
  ///
  /// In ar, this message translates to:
  /// **'أكّد أنك صاحب الهاتف'**
  String get lockReason;

  /// No description provided for @lockFailed.
  ///
  /// In ar, this message translates to:
  /// **'لم نتأكد منك. جرّب مرة ثانية بعد قليل'**
  String get lockFailed;

  /// No description provided for @lockOpen.
  ///
  /// In ar, this message translates to:
  /// **'افتح القفل'**
  String get lockOpen;

  /// No description provided for @exportTitle.
  ///
  /// In ar, this message translates to:
  /// **'تصدير منتجاتك'**
  String get exportTitle;

  /// No description provided for @exportBody.
  ///
  /// In ar, this message translates to:
  /// **'ملف جدول يفتح في Excel، بدون صور الفواتير'**
  String get exportBody;

  /// No description provided for @exportAction.
  ///
  /// In ar, this message translates to:
  /// **'صدّر المنتجات'**
  String get exportAction;

  /// No description provided for @exportStatus.
  ///
  /// In ar, this message translates to:
  /// **'حالة الكفالة'**
  String get exportStatus;

  /// No description provided for @exportEmpty.
  ///
  /// In ar, this message translates to:
  /// **'لا توجد منتجات للتصدير'**
  String get exportEmpty;

  /// No description provided for @exportFailed.
  ///
  /// In ar, this message translates to:
  /// **'ما قدرنا نجهّز الملف. جرّب مرة ثانية'**
  String get exportFailed;

  /// No description provided for @nextToEnd.
  ///
  /// In ar, this message translates to:
  /// **'أقرب كفالة للانتهاء'**
  String get nextToEnd;

  /// No description provided for @coveredValue.
  ///
  /// In ar, this message translates to:
  /// **'قيمة أجهزتك المكفولة'**
  String get coveredValue;

  /// No description provided for @coveredValueSome.
  ///
  /// In ar, this message translates to:
  /// **'المنتجات التي بلا سعر غير محسوبة'**
  String get coveredValueSome;

  /// No description provided for @timelineTitle.
  ///
  /// In ar, this message translates to:
  /// **'متى تنتهي كفالاتك'**
  String get timelineTitle;

  /// No description provided for @today.
  ///
  /// In ar, this message translates to:
  /// **'اليوم'**
  String get today;
}

class _AppLocalizationsDelegate
    extends LocalizationsDelegate<AppLocalizations> {
  const _AppLocalizationsDelegate();

  @override
  Future<AppLocalizations> load(Locale locale) {
    return SynchronousFuture<AppLocalizations>(lookupAppLocalizations(locale));
  }

  @override
  bool isSupported(Locale locale) =>
      <String>['ar', 'en'].contains(locale.languageCode);

  @override
  bool shouldReload(_AppLocalizationsDelegate old) => false;
}

AppLocalizations lookupAppLocalizations(Locale locale) {
  // Lookup logic when only language code is specified.
  switch (locale.languageCode) {
    case 'ar':
      return AppLocalizationsAr();
    case 'en':
      return AppLocalizationsEn();
  }

  throw FlutterError(
    'AppLocalizations.delegate failed to load unsupported locale "$locale". This is likely '
    'an issue with the localizations generation tool. Please file an issue '
    'on GitHub with a reproducible sample app and the gen-l10n configuration '
    'that was used.',
  );
}
