// ignore: unused_import
import 'package:intl/intl.dart' as intl;

import 'app_localizations.dart';

// ignore_for_file: type=lint

/// The translations for Arabic (`ar`).
class AppLocalizationsAr extends AppLocalizations {
  AppLocalizationsAr([String locale = 'ar']) : super(locale);

  @override
  String get appName => 'كفالتي';

  @override
  String get tagline => 'فواتيرك وكفالاتك في مكان واحد';

  @override
  String get switchLanguage => 'English';

  @override
  String get loginTitle => 'أهلًا بعودتك';

  @override
  String get registerTitle => 'حساب جديد';

  @override
  String get emailLabel => 'البريد الإلكتروني';

  @override
  String get passwordLabel => 'كلمة السر';

  @override
  String get passwordHint => '10 أحرف أو أكثر';

  @override
  String get showPassword => 'إظهار كلمة السر';

  @override
  String get hidePassword => 'إخفاء كلمة السر';

  @override
  String get loginAction => 'دخول';

  @override
  String get registerAction => 'إنشاء الحساب';

  @override
  String get goToRegister => 'ما عندك حساب؟ أنشئ واحدًا';

  @override
  String get goToLogin => 'عندك حساب؟ ادخل من هنا';

  @override
  String get emailInvalid => 'اكتب بريدًا إلكترونيًا صحيحًا';

  @override
  String get passwordRequired => 'اكتب كلمة السر';

  @override
  String get passwordTooShort => 'كلمة السر لازم تكون 10 أحرف أو أكثر';

  @override
  String get errorInvalidCredentials => 'البريد أو كلمة السر غير صحيحة';

  @override
  String get errorEmailTaken => 'هذا البريد مسجّل من قبل. جرّب الدخول';

  @override
  String get errorRateLimited =>
      'محاولات كثيرة. انتظر قليلًا ثم جرّب مرة ثانية';

  @override
  String get errorOffline => 'لا يوجد اتصال. تأكد من الإنترنت وجرّب مرة ثانية';

  @override
  String get errorUnknown => 'صار خطأ عندنا. جرّب مرة ثانية بعد قليل';

  @override
  String get sessionExpired => 'انتهت جلستك. ادخل مرة ثانية';

  @override
  String get homeTitle => 'منتجاتي';

  @override
  String get homeEmptyTitle => 'لا توجد منتجات بعد';

  @override
  String get homeEmptyBody => 'هنا ستظهر أجهزتك، والأقرب لانتهاء الكفالة أولًا';

  @override
  String get logout => 'تسجيل الخروج';

  @override
  String get welcomeTitle => 'لا تضيّع كفالة بعد اليوم';

  @override
  String get welcomeBody =>
      'كفالتي يحفظ فواتير أجهزتك ويعرف متى تنتهي كفالة كل جهاز.';

  @override
  String get stepScanTitle => 'صوّر الفاتورة';

  @override
  String get stepScanBody =>
      'نقرأ منها المتجر والتاريخ، وأنت تراجعها قبل الحفظ.';

  @override
  String get stepTrackTitle => 'اعرف كم بقي';

  @override
  String get stepTrackBody =>
      'كل أجهزتك في قائمة واحدة، والأقرب لانتهاء الكفالة أولًا.';

  @override
  String get stepRemindTitle => 'نذكّرك قبل الانتهاء';

  @override
  String get stepRemindBody =>
      'قبل 30 يومًا ثم قبل 7 أيام، حتى تلحق تصلّح جهازك.';

  @override
  String get welcomeRegister => 'تسجيل جديد';

  @override
  String get welcomeLogin => 'تسجيل الدخول';

  @override
  String get back => 'رجوع';

  @override
  String get fullNameLabel => 'الاسم الكامل';

  @override
  String get fullNameInvalid => 'اكتب اسمك بالحروف، من حرفين إلى 80';

  @override
  String get countryLabel => 'الدولة';

  @override
  String get phoneLabel => 'رقم الهاتف';

  @override
  String get phoneHint => 'رقم دولة ثانية؟ ابدأه بعلامة +';

  @override
  String get phoneInvalid => 'الرقم غير صحيح. تأكد من الدولة وعدد الأرقام';

  @override
  String get confirmPasswordLabel => 'تأكيد كلمة السر';

  @override
  String get passwordsDiffer => 'كلمتا السر غير متطابقتين';

  @override
  String get photoAdd => 'أضف صورتك';

  @override
  String get photoChange => 'غيّر الصورة';

  @override
  String get photoOptional => 'اختيارية';

  @override
  String get photoCamera => 'التقط صورة';

  @override
  String get photoGallery => 'اختر من الصور';

  @override
  String get photoRemove => 'احذف الصورة';

  @override
  String get photoAccessDenied =>
      'ما قدرنا نفتح الكاميرا أو الصور. فعّل الإذن من إعدادات الهاتف';

  @override
  String get photoInvalid => 'هذه الصورة لا تعمل. جرّب صورة ثانية';

  @override
  String get photoSaved => 'تم حفظ صورتك';

  @override
  String get photoRemoved => 'تم حذف صورتك';

  @override
  String get photoFailedAfterRegister =>
      'حسابك جاهز، لكن الصورة لم تُرفع. افتح «حسابي» لتجرّب مرة ثانية';

  @override
  String get profilePhoto => 'صورتك الشخصية';

  @override
  String get errorCheckFields =>
      'بعض المعلومات غير صحيحة. راجعها وجرّب مرة ثانية';

  @override
  String get cancel => 'إلغاء';

  @override
  String get retry => 'جرّب مرة ثانية';

  @override
  String get undo => 'تراجع';

  @override
  String get edit => 'تعديل';

  @override
  String get delete => 'حذف';

  @override
  String get save => 'حفظ';

  @override
  String get errorLoad => 'ما قدرنا نفتح منتجاتك المحفوظة';

  @override
  String get errorSave => 'ما انحفظ. جرّب مرة ثانية';

  @override
  String get addProduct => 'أضف منتج';

  @override
  String get editProduct => 'تعديل المنتج';

  @override
  String get searchHint => 'ابحث بالاسم أو المتجر أو الرقم التسلسلي';

  @override
  String get clearSearch => 'امسح البحث';

  @override
  String get filterAll => 'الكل';

  @override
  String get statusValid => 'سارية';

  @override
  String get statusSoon => 'تنتهي قريبًا';

  @override
  String get statusExpired => 'منتهية';

  @override
  String summarySoon(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count كفالة تنتهي خلال 30 يومًا',
      many: '$count كفالة تنتهي خلال 30 يومًا',
      few: '$count كفالات تنتهي خلال 30 يومًا',
      two: 'كفالتان تنتهيان خلال 30 يومًا',
      one: 'كفالة واحدة تنتهي خلال 30 يومًا',
    );
    return '$_temp0';
  }

  @override
  String get summaryValid => 'لا كفالة تنتهي خلال 30 يومًا';

  @override
  String daysLeft(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'باقي $count يوم',
      many: 'باقي $count يومًا',
      few: 'باقي $count أيام',
      two: 'باقي يومان',
      one: 'باقي يوم واحد',
      zero: 'تنتهي اليوم',
    );
    return '$_temp0';
  }

  @override
  String monthsLeft(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'باقي $count شهر',
      many: 'باقي $count شهرًا',
      few: 'باقي $count أشهر',
      two: 'باقي شهران',
      one: 'باقي شهر واحد',
    );
    return '$_temp0';
  }

  @override
  String endedDaysAgo(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'انتهت قبل $count يوم',
      many: 'انتهت قبل $count يومًا',
      few: 'انتهت قبل $count أيام',
      two: 'انتهت قبل يومين',
      one: 'انتهت أمس',
    );
    return '$_temp0';
  }

  @override
  String endedMonthsAgo(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'انتهت قبل $count شهر',
      many: 'انتهت قبل $count شهرًا',
      few: 'انتهت قبل $count أشهر',
      two: 'انتهت قبل شهرين',
      one: 'انتهت قبل شهر',
    );
    return '$_temp0';
  }

  @override
  String get noResultsTitle => 'لا توجد نتائج';

  @override
  String get noResultsBody => 'جرّب كلمة ثانية أو اعرض كل المنتجات';

  @override
  String get showAll => 'اعرض الكل';

  @override
  String get categoryPhones => 'هواتف';

  @override
  String get categoryComputers => 'كمبيوتر';

  @override
  String get categoryTvAudio => 'تلفزيون وصوتيات';

  @override
  String get categoryHomeAppliances => 'أجهزة منزلية';

  @override
  String get categoryKitchen => 'مطبخ';

  @override
  String get categoryTools => 'عدد وأدوات';

  @override
  String get categoryOther => 'أخرى';

  @override
  String get nameLabel => 'اسم المنتج';

  @override
  String get nameHint => 'مثلًا: ثلاجة المطبخ';

  @override
  String get nameRequired => 'اكتب اسم المنتج';

  @override
  String get categoryLabel => 'النوع';

  @override
  String get purchaseDateLabel => 'تاريخ الشراء';

  @override
  String get purchaseDateHint => 'اختر التاريخ';

  @override
  String get purchaseDateRequired => 'اختر تاريخ الشراء';

  @override
  String get warrantyLabel => 'مدة الكفالة';

  @override
  String get warrantyOther => 'مدة أخرى';

  @override
  String get warrantyMonthsLabel => 'عدد الأشهر';

  @override
  String get warrantyRequired => 'اختر مدة الكفالة';

  @override
  String get warrantyInvalid => 'اكتب رقمًا من 1 إلى 600';

  @override
  String warrantyMonths(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count شهر',
      many: '$count شهرًا',
      few: '$count أشهر',
      two: 'شهران',
      one: 'شهر واحد',
    );
    return '$_temp0';
  }

  @override
  String warrantyYears(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count سنة',
      many: '$count سنة',
      few: '$count سنوات',
      two: 'سنتان',
      one: 'سنة',
    );
    return '$_temp0';
  }

  @override
  String warrantyEndsOn(String date) {
    return 'تنتهي الكفالة في $date';
  }

  @override
  String get moreDetails => 'معلومات إضافية، اختيارية';

  @override
  String get storeLabel => 'المتجر';

  @override
  String get priceLabel => 'السعر';

  @override
  String get priceInvalid => 'اكتب السعر بالأرقام، مثل 12.5';

  @override
  String get currencyLabel => 'العملة';

  @override
  String get serialLabel => 'الرقم التسلسلي';

  @override
  String get notesLabel => 'ملاحظات';

  @override
  String get discardTitle => 'تترك التعديلات؟';

  @override
  String get discardBody => 'ما كتبته لن يُحفظ';

  @override
  String get discardAction => 'اتركها';

  @override
  String get keepEditing => 'أكمل التعديل';

  @override
  String productDeleted(String name) {
    return 'تم حذف $name';
  }

  @override
  String get productMissingTitle => 'المنتج غير موجود';

  @override
  String get productMissingBody => 'ربما حذفته من قبل';

  @override
  String get backHome => 'ارجع إلى منتجاتي';

  @override
  String get warrantyEndLabel => 'نهاية الكفالة';

  @override
  String get remindersLabel => 'التذكيرات';

  @override
  String get reminderNone => 'لا يوجد تذكير قادم';

  @override
  String reminderBody(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'باقي $count يوم على نهاية الكفالة. إذا في عطل، راجع المتجر الآن',
      many: 'باقي $count يومًا على نهاية الكفالة. إذا في عطل، راجع المتجر الآن',
      few: 'باقي $count أيام على نهاية الكفالة. إذا في عطل، راجع المتجر الآن',
      one: 'باقي يوم واحد على نهاية الكفالة. إذا في عطل، راجع المتجر الآن',
    );
    return '$_temp0';
  }

  @override
  String get reminderChannelName => 'تذكيرات الكفالة';

  @override
  String get remindersOff =>
      'الإشعارات مغلقة، ولن يصلك تذكير قبل انتهاء الكفالة';

  @override
  String get remindersTurnOn => 'فعّل الإشعارات';

  @override
  String get logoutTitle => 'تسجيل الخروج؟';

  @override
  String get logoutBody => 'منتجاتك محفوظة في حسابك، وترجع عندما تسجّل الدخول';

  @override
  String get logoutConfirm => 'اخرج';

  @override
  String get scanTitle => 'صوّر الفاتورة';

  @override
  String get scanBody => 'نقرأ منها البيانات، وأنت تراجعها قبل الحفظ';

  @override
  String get scanCamera => 'افتح الكاميرا';

  @override
  String get scanManual => 'اكتب البيانات بنفسك';

  @override
  String get scanReading => 'نقرأ الفاتورة';

  @override
  String get scanOtherImage => 'اختر صورة ثانية';

  @override
  String get scanUnavailable =>
      'قراءة الفواتير لا تعمل الآن. اكتب البيانات بنفسك أو جرّب لاحقًا';

  @override
  String get reviewTitle => 'راجع البيانات';

  @override
  String get scanReview =>
      'هذا ما قرأناه من الفاتورة. راجعه وأكمل الناقص قبل الحفظ';

  @override
  String get scanNothing =>
      'لم نستطع قراءة الفاتورة. اكتب البيانات بنفسك، والصورة ستُحفظ معها';

  @override
  String get scanSample =>
      'هذه بيانات تجريبية وليست من فاتورتك، لأن قراءة الفواتير غير مفعّلة على الخادم';

  @override
  String get scanCheck => 'تأكد منه، قد لا يكون صحيحًا';

  @override
  String get receiptImage => 'صورة الفاتورة';

  @override
  String get receiptOpen => 'افتح صورة الفاتورة';

  @override
  String get receiptAdd => 'أضف صورة الفاتورة';

  @override
  String get receiptChange => 'غيّر صورة الفاتورة';

  @override
  String get receiptMissing => 'صورة الفاتورة غير متوفرة';

  @override
  String get zoomIn => 'تكبير';

  @override
  String get zoomOut => 'تصغير';

  @override
  String get syncSaved => 'محفوظ في حسابك';

  @override
  String get syncSaving => 'نحفظ التغييرات في حسابك';

  @override
  String get syncOffline => 'لا يوجد اتصال. منتجاتك ظاهرة من هاتفك';

  @override
  String get syncWaiting => 'محفوظ على هاتفك، وينتقل إلى حسابك عند الاتصال';

  @override
  String get syncFailed => 'لم نحفظ كل شيء في حسابك بعد. سنجرّب مرة ثانية';

  @override
  String get syncLoading => 'نحضر منتجاتك';

  @override
  String get receiptWaiting =>
      'صورة الفاتورة محفوظة في حسابك، وتظهر هنا عند الاتصال';

  @override
  String issuesNotice(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count منتجًا يحتاج قرارك',
      few: '$count منتجات تحتاج قرارك',
      two: 'منتجان يحتاجان قرارك',
      one: 'منتج واحد يحتاج قرارك',
    );
    return '$_temp0';
  }

  @override
  String get issuesOpen => 'راجع التغييرات';

  @override
  String get issuesTitle => 'تغييرات للمراجعة';

  @override
  String get issuesDone => 'لا يوجد شيء للمراجعة';

  @override
  String get issuesDoneBody => 'لا توجد تغييرات تحتاج قرارك';

  @override
  String get issueChanged =>
      'تغيّر على جهاز آخر قبل أن يصل تعديلك، فأبقينا القيمة المحفوظة';

  @override
  String get issueDeleted => 'حُذف المنتج من جهاز آخر قبل أن يصل تعديلك';

  @override
  String get issueRejected =>
      'لم يُحفظ آخر تعديل في حسابك، لكنه ما زال على هاتفك. عدّل المنتج واحفظه من جديد';

  @override
  String issueYours(String value) {
    return 'تعديلك: $value';
  }

  @override
  String issueSaved(String value) {
    return 'المحفوظ: $value';
  }

  @override
  String get issueUseMine => 'استعد تعديلي';

  @override
  String get issueKeepSaved => 'أبقِ المحفوظ';

  @override
  String get issueRestoreProduct => 'استعد المنتج مع تعديلي';

  @override
  String get issueKeepDeleted => 'اتركه محذوفًا';

  @override
  String get issueDismiss => 'حسنًا';

  @override
  String get issueEmpty => 'فارغ';

  @override
  String get issueNoImage => 'بدون صورة';

  @override
  String get issueHasImage => 'صورة أخرى';

  @override
  String get logoutUnsent =>
      'عندك تغييرات لم تُحفظ في حسابك بعد. إذا خرجت الآن ستضيع';

  @override
  String get logoutAnyway => 'احذفها واخرج';

  @override
  String get menu => 'القائمة';

  @override
  String get myPage => 'حسابي';

  @override
  String get settings => 'الإعدادات';

  @override
  String get editProfile => 'تعديل بياناتي';

  @override
  String get profileSaved => 'تم حفظ بياناتك';

  @override
  String get savedProducts => 'المنتجات المحفوظة';

  @override
  String get memberSince => 'حسابك منذ';

  @override
  String get changePassword => 'تغيير كلمة السر';

  @override
  String get changePasswordBody => 'بعد التغيير نسجّل خروجك من أجهزتك الأخرى';

  @override
  String get currentPasswordLabel => 'كلمة السر الحالية';

  @override
  String get newPasswordLabel => 'كلمة السر الجديدة';

  @override
  String get passwordUnchanged => 'اختر كلمة سر مختلفة عن الحالية';

  @override
  String get passwordChanged => 'تغيّرت كلمة السر';

  @override
  String get errorWrongPassword => 'كلمة السر الحالية غير صحيحة';

  @override
  String get deleteAccount => 'حذف الحساب';

  @override
  String get deleteAccountTitle => 'تحذف حسابك نهائيًا؟';

  @override
  String get deleteAccountBody =>
      'نحذف بياناتك ومنتجاتك وصور فواتيرك من كل مكان، ولا يمكن استعادتها';

  @override
  String get deleteAccountConfirm => 'احذف حسابي';

  @override
  String get deletingAccount => 'نحذف حسابك';

  @override
  String get accountDeleted => 'تم حذف حسابك';

  @override
  String get languageTitle => 'اللغة';

  @override
  String get themeTitle => 'المظهر';

  @override
  String get themeSystem => 'مثل الهاتف';

  @override
  String get themeLight => 'فاتح';

  @override
  String get themeDark => 'داكن';

  @override
  String get reminderTimesTitle => 'موعد التذكير';

  @override
  String get reminderTimesBody =>
      'نذكّرك الساعة 10 صباحًا قبل انتهاء الكفالة بـ:';

  @override
  String get reminderTimesNone =>
      'لن يصلك أي تذكير. اختر موعدًا واحدًا على الأقل';

  @override
  String daysBefore(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count يوم',
      many: '$count يومًا',
      few: '$count أيام',
      one: 'يوم واحد',
    );
    return '$_temp0';
  }

  @override
  String get lockSettingTitle => 'قفل التطبيق';

  @override
  String get lockSettingBody =>
      'نطلب البصمة أو الوجه أو رمز الهاتف عند الفتح، وبعد دقيقة خارج التطبيق';

  @override
  String get lockSwitch => 'اقفل التطبيق';

  @override
  String get lockUnavailable => 'فعّل قفل الشاشة في إعدادات هاتفك أولًا';

  @override
  String get lockTitle => 'كفالتي مقفل';

  @override
  String get lockReason => 'أكّد أنك صاحب الهاتف';

  @override
  String get lockFailed => 'لم نتأكد منك. جرّب مرة ثانية بعد قليل';

  @override
  String get lockOpen => 'افتح القفل';

  @override
  String get exportTitle => 'تصدير منتجاتك';

  @override
  String get exportBody => 'ملف جدول يفتح في Excel، بدون صور الفواتير';

  @override
  String get exportAction => 'صدّر المنتجات';

  @override
  String get exportStatus => 'حالة الكفالة';

  @override
  String get exportEmpty => 'لا توجد منتجات للتصدير';

  @override
  String get exportFailed => 'ما قدرنا نجهّز الملف. جرّب مرة ثانية';

  @override
  String get nextToEnd => 'أقرب كفالة للانتهاء';

  @override
  String get coveredValue => 'قيمة أجهزتك المكفولة';

  @override
  String get coveredValueSome => 'المنتجات التي بلا سعر غير محسوبة';

  @override
  String get timelineTitle => 'متى تنتهي كفالاتك';

  @override
  String get today => 'اليوم';
}
