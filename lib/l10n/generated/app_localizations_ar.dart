// ignore: unused_import
import 'package:intl/intl.dart' as intl;
import 'app_localizations.dart';

// ignore_for_file: type=lint

/// The translations for Arabic (`ar`).
class AppLocalizationsAr extends AppLocalizations {
  AppLocalizationsAr([String locale = 'ar']) : super(locale);

  @override
  String get appTitle => 'رابيد مارت';

  @override
  String get commonCancel => 'إلغاء';

  @override
  String get commonConfirm => 'تأكيد';

  @override
  String get commonContinue => 'متابعة';

  @override
  String get commonSave => 'حفظ';

  @override
  String get commonDone => 'تم';

  @override
  String get commonClose => 'إغلاق';

  @override
  String get commonRetry => 'إعادة المحاولة';

  @override
  String get commonNext => 'التالي';

  @override
  String get commonBack => 'رجوع';

  @override
  String get commonSkip => 'تخطي';

  @override
  String get commonSearch => 'بحث';

  @override
  String get commonApply => 'تطبيق';

  @override
  String get commonClear => 'مسح';

  @override
  String get commonClearAll => 'مسح الكل';

  @override
  String get commonSeeAll => 'عرض الكل';

  @override
  String get commonViewAll => 'عرض الكل';

  @override
  String get commonEdit => 'تعديل';

  @override
  String get commonDelete => 'حذف';

  @override
  String get commonRemove => 'إزالة';

  @override
  String get commonAdd => 'إضافة';

  @override
  String get commonShare => 'مشاركة';

  @override
  String get commonCopy => 'نسخ';

  @override
  String get commonCopied => 'تم النسخ';

  @override
  String get commonYes => 'نعم';

  @override
  String get commonNo => 'لا';

  @override
  String get commonOk => 'حسناً';

  @override
  String get commonLoading => 'جارٍ التحميل…';

  @override
  String get commonSomethingWentWrong => 'حدث خطأ ما';

  @override
  String get commonNoResults => 'لا توجد نتائج';

  @override
  String get commonOptional => 'اختياري';

  @override
  String get commonRequired => 'مطلوب';

  @override
  String get commonFree => 'مجاني';

  @override
  String get commonTotal => 'الإجمالي';

  @override
  String get commonSubtotal => 'المجموع الفرعي';

  @override
  String get commonToday => 'اليوم';

  @override
  String get commonYesterday => 'أمس';

  @override
  String get commonTomorrow => 'غداً';

  @override
  String get settingsTitle => 'الإعدادات';

  @override
  String get settingsSectionNotifications => 'الإشعارات';

  @override
  String get settingsSectionPreferences => 'التفضيلات';

  @override
  String get settingsSectionSupport => 'الدعم';

  @override
  String get settingsPushNotifications => 'الإشعارات الفورية';

  @override
  String get settingsPushNotificationsSubtitle => 'تحديثات الطلب والتوصيل';

  @override
  String get settingsPromotions => 'العروض والخصومات';

  @override
  String get settingsLanguage => 'اللغة';

  @override
  String get settingsRtlLayout => 'تخطيط من اليمين إلى اليسار';

  @override
  String get settingsRtlAuto => 'تلقائي';

  @override
  String get settingsRtlOn => 'مفعّل';

  @override
  String get settingsRtlOff => 'معطّل';

  @override
  String get settingsDarkMode => 'الوضع الداكن';

  @override
  String get settingsHelpCenter => 'مركز المساعدة';

  @override
  String get settingsTermsPrivacy => 'الشروط والخصوصية';

  @override
  String get settingsLogOut => 'تسجيل الخروج';

  @override
  String get languageTitle => 'اللغة';

  @override
  String get languageSubtitle => 'اختر اللغة التي تريد استخدامها في التطبيق.';

  @override
  String get languageApplied => 'تم تحديث اللغة';

  @override
  String get splashTagline => 'صوّرها. بِعها. اشحنها.';

  @override
  String get welcomeSlide1Chip => 'صوّر واشترِ';

  @override
  String get welcomeSlide1Title => 'وجّه. صوّر.\nصارت لك.';

  @override
  String get welcomeSlide2Chip => 'توصيل سريع';

  @override
  String get welcomeSlide2Title => 'عند بابك\nخلال دقائق.';

  @override
  String get welcomeSlide2Body =>
      'سلة واحدة من متاجر متعددة — البائعون القريبون يجهّزونها والمندوبون يوصلونها بسرعة.';

  @override
  String get welcomeSlide3Chip => 'مختارة لك';

  @override
  String get welcomeSlide3Title => 'مصمّمة\nلذوقك.';

  @override
  String get welcomeSlide3Body =>
      'الأكثر رواجاً، والعروض السريعة، والوصولات الجديدة — مختارة حسب ما تحب.';

  @override
  String get welcomeGetStarted => 'لنبدأ';

  @override
  String get authWelcome => 'أهلاً بك';

  @override
  String get authVerifyNumber => 'تأكيد رقمك';

  @override
  String get authPhonePrompt =>
      'أدخل رقم هاتفك للمتابعة. سنرسل لك رمزاً برسالة نصية.';

  @override
  String authOtpPrompt(String target) {
    return 'أدخل الرمز المكوّن من 6 أرقام المُرسل إلى $target.';
  }

  @override
  String get authOtpPromptFallbackTarget => 'هاتفك';

  @override
  String get authPleaseWait => 'يرجى الانتظار…';

  @override
  String get authOrContinueWith => 'أو تابع باستخدام';

  @override
  String get authContinueWithGoogle => 'المتابعة عبر Google';

  @override
  String get authContinueWithApple => 'المتابعة عبر Apple';

  @override
  String authResendIn(String countdown) {
    return 'لم يصلك الرمز؟ إعادة الإرسال خلال $countdown';
  }

  @override
  String get authVerifying => 'جارٍ التحقق…';

  @override
  String get authVerifyAndContinue => 'تحقّق وتابع';

  @override
  String get authSearchCountry => 'ابحث عن دولة';

  @override
  String authErrorInvalidPhone(String country) {
    return 'أدخل رقم هاتف صالحاً لـ $country.';
  }

  @override
  String get authErrorEnterOtp => 'أدخل الرمز المكوّن من 6 أرقام.';

  @override
  String get logoutConfirmTitle => 'تسجيل الخروج؟';

  @override
  String get logoutConfirmBody =>
      'ستحتاج إلى تسجيل الدخول مرة أخرى لإتمام الطلبات.';

  @override
  String get authErrorInvalidPhoneGeneric => 'أدخل رقم هاتف صالحاً.';

  @override
  String get authErrorIncorrectCode => 'الرمز غير صحيح. حاول مرة أخرى.';

  @override
  String get authErrorCodeExpired =>
      'انتهت صلاحية هذا الرمز. اطلب رمزاً جديداً.';

  @override
  String get authErrorTooManyAttempts => 'محاولات كثيرة جداً. حاول لاحقاً.';

  @override
  String get authErrorSignInCancelled => 'تم إلغاء تسجيل الدخول.';

  @override
  String get authErrorAccountExists =>
      'هذا الحساب موجود بالفعل بطريقة تسجيل دخول مختلفة.';

  @override
  String get authErrorGeneric => 'فشل تسجيل الدخول.';

  @override
  String get paymentWallet => 'المحفظة';

  @override
  String paymentWalletBalance(String amount) {
    return 'الرصيد $amount';
  }

  @override
  String paymentWalletBalanceShort(String amount) {
    return 'الرصيد $amount — غير كافٍ';
  }

  @override
  String get paymentCashOnDelivery => 'الدفع عند الاستلام';

  @override
  String get paymentCashOnDeliverySubtitle => 'ادفع للمندوب عند وصول الطلب';

  @override
  String get paymentTestMode => 'وضع الاختبار';

  @override
  String get paymentNoMethods => 'لا توجد طرق دفع متاحة حالياً.';

  @override
  String get paymentNotCompleted => 'لم تكتمل عملية الدفع.';

  @override
  String get paymentCancelled => 'تم إلغاء الدفع.';

  @override
  String get paymentFailed => 'فشل الدفع.';

  @override
  String get paymentOrderDescription => 'دفع الطلب';

  @override
  String get checkoutErrorSessionExpired =>
      'انتهت صلاحية جلستك. يرجى تسجيل الدخول مرة أخرى.';

  @override
  String checkoutErrorLoadMethods(String reason) {
    return 'تعذّر تحميل طرق الدفع. $reason';
  }

  @override
  String checkoutErrorLoadMethodsNetwork(String reason) {
    return 'تعذّر الوصول إلى الخادم لتحميل طرق الدفع. $reason';
  }

  @override
  String get checkoutErrorEmptyCart => 'سلتك فارغة.';

  @override
  String get checkoutErrorNoAddress => 'أضف عنوان توصيل قبل إتمام الطلب.';

  @override
  String checkoutPaymentCancelledUnpaid(String orderNumber) {
    return 'تم إلغاء الدفع. طلبك $orderNumber محفوظ وغير مدفوع.';
  }

  @override
  String checkoutPaymentFailedUnpaid(String reason, String orderNumber) {
    return '$reason الطلب $orderNumber محفوظ وغير مدفوع.';
  }

  @override
  String get errorRequestFailed => 'فشل الطلب';

  @override
  String errorRequestFailedWithCode(int statusCode) {
    return 'فشل الطلب ($statusCode)';
  }

  @override
  String get accountSetupTitle => 'إعداد حسابك';

  @override
  String get accountSetupSubtitle =>
      'بعض التفاصيل فقط ليعرف البائعون والمندوبون إلى من يوصلون.';

  @override
  String get accountSetupFullName => 'الاسم الكامل';

  @override
  String get accountSetupEmail => 'البريد الإلكتروني';

  @override
  String get accountSetupErrorName => 'أدخل اسمك.';

  @override
  String get commonSaving => 'جارٍ الحفظ…';

  @override
  String get locationSetupTitle => 'إلى أين نوصل طلبك؟';

  @override
  String get locationSetupSubtitle =>
      'حدّد موقعك لعرض البائعين القريبين وأوقات التوصيل.';

  @override
  String get locationSetupUseCurrent => 'استخدام موقعي الحالي';

  @override
  String get locationSetupSearchHint => 'ابحث عن عنوان';

  @override
  String get locationSetupSavedAddresses => 'العناوين المحفوظة';

  @override
  String get locationSetupConfirm => 'تأكيد الموقع';

  @override
  String get locationSetupFindingAddress => 'جارٍ تحديد العنوان…';

  @override
  String get locationSetupMovePin => 'حرّك الخريطة لتحديد الموقع';

  @override
  String get locationSetupErrorNoAddress =>
      'ابحث عن عنوان أو حرّك مؤشر الخريطة.';

  @override
  String get locationSetupErrorPickOnMap =>
      'اختر عنواناً على الخريطة لنتحقق من إمكانية التوصيل.';

  @override
  String get locationSetupErrorOutOfZone =>
      'عذراً، لا نوصل إلى هذه المنطقة بعد.';

  @override
  String get locationSetupErrorServicesOff => 'فعّل خدمات الموقع للمتابعة.';

  @override
  String get locationSetupErrorPermission =>
      'إذن الموقع مطلوب لتحديد منطقة التوصيل الخاصة بك.';

  @override
  String get addressLabelHome => 'المنزل';

  @override
  String get addressLabelWork => 'العمل';

  @override
  String get addressLabelOther => 'آخر';

  @override
  String get rateTitle => 'قيّم طلبك';

  @override
  String get rateStore => 'قيّم المتجر';

  @override
  String get rateStoreSubtitle => 'جودة المنتجات ودقة الطلب';

  @override
  String get rateDelivery => 'قيّم التوصيل';

  @override
  String get rateDeliverySubtitle => 'السرعة وتجربة المندوب';

  @override
  String get rateCommentHint => 'أضف تعليقًا (اختياري)…';

  @override
  String get rateSubmit => 'إرسال التقييم';

  @override
  String get ratePickStars => 'اضغط على النجوم لتقييم المتجر أولًا.';

  @override
  String get rateThanks => 'شكرًا — تقييمك يساعد المتسوقين الآخرين.';

  @override
  String get rateFailed => 'تعذر حفظ تقييمك. حاول مرة أخرى.';

  @override
  String get rateStoreFallback => 'المتجر';

  @override
  String get rateRiderFallback => 'المندوب';

  @override
  String get notificationsTitle => 'الإشعارات';

  @override
  String get notificationsEmptyTitle => 'لا توجد إشعارات بعد';

  @override
  String get notificationsEmptyBody => 'ستظهر هنا تحديثات طلباتك.';

  @override
  String get notificationsMarkAllRead => 'تعيين الكل كمقروء';

  @override
  String get notificationsLoadFailed => 'تعذر تحميل الإشعارات.';

  @override
  String get profileEditTitle => 'تعديل الملف الشخصي';

  @override
  String get profileEditSubtitle =>
      'حافظ على تحديث اسمك وبريدك الإلكتروني وصورتك.';

  @override
  String get profileSaved => 'تم تحديث الملف الشخصي';

  @override
  String get profilePhotoFailed => 'تعذر رفع الصورة. جرّب صورة أخرى.';

  @override
  String profileMessagesNew(int count) {
    return '$count جديدة';
  }

  @override
  String get profileStores => 'المتاجر';

  @override
  String get profileInviteFriends => 'ادعُ أصدقاءك';

  @override
  String get referralTitle => 'ادعُ أصدقاءك';

  @override
  String referralBody(String app) {
    return 'شارك رمزك الشخصي مع أصدقائك الجدد على $app.';
  }

  @override
  String get referralYourCode => 'رمزك';

  @override
  String get referralNoCode => 'سيظهر رمز الدعوة هنا عند جاهزية حسابك.';

  @override
  String get referralCopied => 'تم نسخ الرمز';

  @override
  String get referralShareButton => 'مشاركة الدعوة';

  @override
  String referralShareMessage(String app, String code) {
    return 'انضم إليّ على $app! استخدم رمزي $code عند التسجيل.';
  }

  @override
  String get referralHowTitle => 'كيف تعمل';

  @override
  String get referralStep1 => 'شارك رمزك مع صديق.';

  @override
  String get referralStep2 => 'يدخله عند إنشاء حسابه.';

  @override
  String get referralStep3 =>
      'تُضاف إلى محفظتك أي مكافآت دعوة متاحة في منطقتك.';

  @override
  String get helpTitle => 'المساعدة والدعم';

  @override
  String get helpCallUs => 'اتصل بنا';

  @override
  String get helpEmailUs => 'راسلنا';

  @override
  String get helpTopicsTitle => 'أسئلة شائعة';

  @override
  String get helpOrderTitle => 'تحتاج مساعدة في طلب؟';

  @override
  String get helpOrderBody => 'افتح الطلب لمراسلة المندوب أو معرفة آخر حالة.';

  @override
  String get helpOrderButton => 'عرض طلباتي';

  @override
  String get helpNoContacts => 'لم يتم إعداد بيانات الدعم بعد.';

  @override
  String helpCannotOpen(String target) {
    return 'تعذر فتح $target.';
  }

  @override
  String get helpQWhere => 'أين طلبي؟';

  @override
  String get helpAWhere =>
      'اذهب إلى الملف الشخصي ثم طلباتي واضغط على الطلب. ستجد الحالة المباشرة وموقع المندوب والمحادثة معه في تلك الشاشة.';

  @override
  String get helpQCancel => 'هل يمكنني إلغاء الطلب؟';

  @override
  String get helpACancel =>
      'نعم، قبل أن يقبله المتجر. افتح الطلب واضغط إلغاء. بعد ذلك تواصل مع الدعم.';

  @override
  String get helpQRefund => 'كيف يتم الاسترداد؟';

  @override
  String get helpARefund =>
      'إذا رفض المتجر طلبًا مدفوعًا أو ألغاه، يُعاد المبلغ إلى وسيلة الدفع الأصلية أو المحفظة. لأي أمر آخر تواصل مع الدعم مع رقم الطلب.';

  @override
  String get helpQSnap => 'كيف تعمل ميزة التصوير للتسوق؟';

  @override
  String get helpASnap =>
      'التقط صورة لمنتج أو اخترها وسنجد منتجات مطابقة من المتاجر التي توصل إليك.';

  @override
  String get helpQWallet => 'كيف تعمل المحفظة؟';

  @override
  String get helpAWallet =>
      'اشحن رصيدك من شاشة المحفظة وادفع به عند إتمام الطلب. الرصيد بعملة سوقك.';

  @override
  String get trackingHelp => 'مساعدة';

  @override
  String get trackingCallFailed => 'تعذر الاتصال بالمندوب.';

  @override
  String get orderPlacedTitle => 'تم إرسال الطلب';

  @override
  String orderPlacedBody(String store) {
    return 'أرسلنا طلبك إلى $store. سنبلغك فور قبوله.';
  }

  @override
  String orderPlacedNumber(String number) {
    return 'الطلب $number';
  }

  @override
  String get orderPlacedTrack => 'تتبع الطلب';

  @override
  String get orderPlacedContinue => 'متابعة التسوق';

  @override
  String get cartAddedTitle => 'أُضيف إلى السلة';

  @override
  String get cartViewCart => 'عرض السلة';

  @override
  String get snapTitle => 'التقط وتسوّق';

  @override
  String get snapCaptureHeadline => 'اعثر عليه من صورة';

  @override
  String get snapCaptureBody =>
      'التقط صورة لمنتج أو اختر صورة من معرض الصور، وسنعثر لك على منتجات مطابقة بالقرب منك.';

  @override
  String get snapTipCenter => 'ضع المنتج في منتصف الصورة وفي إضاءة جيدة';

  @override
  String get snapTipOneItem => 'يُفضَّل منتج واحد في كل صورة';

  @override
  String get snapTipBackground => 'الخلفيات البسيطة تعطي نتائج أدق';

  @override
  String get snapTakePhoto => 'التقط صورة';

  @override
  String get snapChooseFromGallery => 'اختر من المعرض';

  @override
  String get snapCameraDenied =>
      'الوصول إلى الكاميرا متوقف. اسمح به من الإعدادات، أو اختر صورة من المعرض.';

  @override
  String get snapGalleryDenied =>
      'الوصول إلى الصور متوقف. اسمح به من الإعدادات لاختيار صورة.';

  @override
  String get snapCameraUnavailable =>
      'الكاميرا غير متاحة. جرّب اختيار صورة من المعرض.';

  @override
  String get snapReadFailed => 'تعذّرت قراءة هذه الصورة. جرّب صورة أخرى.';

  @override
  String get snapAnalyzing => 'جارٍ تحليل صورتك…';

  @override
  String get snapStepDetect => 'جارٍ التعرّف على المنتج';

  @override
  String get snapStepAttributes => 'قراءة العلامة التجارية والحجم واللون';

  @override
  String get snapStepMatches => 'البحث عن منتجات مطابقة بالقرب منك';

  @override
  String get snapAnalyzeFailedTitle => 'تعذّر تحليل هذه الصورة';

  @override
  String get snapAnalyzeFailedBody =>
      'تحقّق من اتصالك وحاول مرة أخرى، أو أعد التقاط الصورة.';

  @override
  String get snapNoPhotoTitle => 'لم يتم التقاط أي صورة';

  @override
  String get snapNoPhotoBody =>
      'التقط صورة أو اختر واحدة من المعرض لبدء البحث.';

  @override
  String get snapRetake => 'إعادة الالتقاط';

  @override
  String get snapLowConfidence =>
      'دقة التعرّف منخفضة — نعرض أقرب النتائج من الفئة نفسها';

  @override
  String get snapDetected => 'تم التعرّف';

  @override
  String get snapRefine => 'تحسين';

  @override
  String get snapNoDetails => 'لم يتم التعرّف على تفاصيل';

  @override
  String get snapYourPhoto => 'صورتك';

  @override
  String get snapRefineTitle => 'حسّن نتائج بحثك';

  @override
  String get snapRefineSubtitle => 'قلّص النتائج حسب السعر.';

  @override
  String get snapWhatWeSaw => 'ما تعرّفنا عليه';

  @override
  String get snapMaxPrice => 'أعلى سعر';

  @override
  String snapAttributeLine(String label, String value) {
    return '$label: $value';
  }

  @override
  String snapShowMatches(int count) {
    return 'عرض النتائج ($count)';
  }

  @override
  String get storeNotFoundTitle => 'المتجر غير موجود';

  @override
  String get storeNotFoundBody => 'ربما أُغلق هذا المتجر أو لم يعد متاحًا.';

  @override
  String get storeLoadFailedBody =>
      'تعذّر تحميل هذا المتجر. تحقّق من اتصالك وحاول مرة أخرى.';

  @override
  String get storeTabAll => 'الكل';

  @override
  String get storeTabTopRated => 'الأعلى تقييمًا';

  @override
  String get storeTabNewest => 'الأحدث';

  @override
  String get storeTabLowestPrice => 'الأقل سعرًا';

  @override
  String get storeNoProducts => 'لا توجد منتجات بعد';

  @override
  String get storeProductsLoadFailed => 'تعذّر تحميل المنتجات';

  @override
  String get storeLoadMoreFailed => 'تعذّر تحميل المزيد من المنتجات';

  @override
  String storeReviewCount(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count تقييم',
      many: '$count تقييمًا',
      few: '$count تقييمات',
      two: 'تقييمان',
      one: 'تقييم واحد',
      zero: 'لا توجد تقييمات',
    );
    return '$_temp0';
  }

  @override
  String storeOrdersCount(String orders) {
    return '$orders طلب';
  }

  @override
  String get storeFreeDelivery => 'توصيل مجاني';

  @override
  String storeDeliveryFee(String fee) {
    return 'توصيل بـ $fee';
  }

  @override
  String storeFreeDeliveryOver(String amount) {
    return 'مجاني للطلبات فوق $amount';
  }

  @override
  String storeShareText(String store, String app) {
    return 'تصفّح متجر $store على $app';
  }

  @override
  String get storeVerified => 'متجر موثّق';

  @override
  String get storeFeaturedTitle => 'متاجر مميزة';

  @override
  String get storeNoShops => 'لم يتم العثور على متاجر';

  @override
  String get productCouldNotAddTitle => 'تعذّرت الإضافة';

  @override
  String get productCouldNotAddBody => 'تعذّرت إضافة هذا المنتج إلى سلتك.';

  @override
  String get productAiListing => 'قائمة بالذكاء الاصطناعي';

  @override
  String get productInStock => 'متوفر';

  @override
  String get productOutOfStock => 'غير متوفر';

  @override
  String get productRequiresPrescription => 'يتطلب وصفة طبية';

  @override
  String get productDescription => 'الوصف';

  @override
  String get productSimilarItems => 'منتجات مشابهة';

  @override
  String get productFrequentlyBought => 'يُشترى معًا عادةً';

  @override
  String get productAddToCart => 'أضف إلى السلة';

  @override
  String get productVerified => 'موثّق';

  @override
  String get productVisitStore => 'زيارة المتجر';

  @override
  String get productOptions => 'الخيارات';

  @override
  String get productNotFound => 'هذا المنتج لم يعد متاحًا.';

  @override
  String get productLoadFailed =>
      'تعذّر تحميل هذا المنتج. تحقّق من اتصالك وحاول مرة أخرى.';

  @override
  String productVariantPriceDelta(String label, String price) {
    return '$label · +$price';
  }

  @override
  String productSaveDiscount(String amount) {
    return 'وفّر $amount';
  }

  @override
  String productReviewCount(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count تقييم',
      many: '$count تقييمًا',
      few: '$count تقييمات',
      two: 'تقييمان',
      one: 'تقييم واحد',
      zero: 'لا توجد تقييمات',
    );
    return '$_temp0';
  }

  @override
  String productShareText(String title, String price, String app) {
    return 'اطّلع على $title ($price) على $app';
  }

  @override
  String productShareTextFromStore(
      String title, String price, String store, String app) {
    return 'اطّلع على $title ($price) من $store على $app';
  }

  @override
  String get dishInvalid => 'طبق غير صالح';

  @override
  String get dishNotFound => 'لم يتم العثور على الطبق';

  @override
  String get dishLoadFailed => 'تعذّر تحميل هذا الطبق.';

  @override
  String get dishNoteHint => 'أضف ملاحظة للمطبخ…';

  @override
  String get dishUnavailableNow => 'لا يمكن طلب هذا الطبق حاليًا.';

  @override
  String get dishAddItem => 'أضف الصنف';

  @override
  String get dishRuleChooseOne => 'اختر 1';

  @override
  String get dishRuleUpToOne => 'اختر حتى 1';

  @override
  String dishRuleChooseN(int count) {
    return 'اختر $count';
  }

  @override
  String dishRuleChooseRange(int min, int max) {
    return 'اختر من $min إلى $max';
  }

  @override
  String dishRuleUpToN(int count) {
    return 'اختر حتى $count';
  }

  @override
  String dishRuleAtLeastN(int count) {
    return 'اختر $count على الأقل';
  }

  @override
  String dishPickRequired(String group) {
    return 'يرجى اختيار $group.';
  }

  @override
  String dishPickAtLeast(int count, String group) {
    return 'اختر $count على الأقل من $group.';
  }

  @override
  String get dishOptionUnavailable => 'غير متوفر';

  @override
  String get common2TryAgain => 'حاول مرة أخرى';

  @override
  String get common2GoBack => 'رجوع';

  @override
  String get common2NetworkError =>
      'تعذّر الوصول إلى الخادم. تحقّق من اتصالك وحاول مرة أخرى.';

  @override
  String get common2SessionExpired =>
      'انتهت صلاحية جلستك. يرجى تسجيل الدخول مرة أخرى.';

  @override
  String get authResendCode => 'إعادة إرسال الرمز';

  @override
  String get authCodeResent => 'أرسلنا إليك رمزًا جديدًا.';

  @override
  String authTermsApp(String app) {
    return 'بالمتابعة فإنك توافق على شروط $app وسياسة الخصوصية.';
  }

  @override
  String onbWelcomeSlide1BodyApp(String app) {
    return 'وجّه الكاميرا إلى أي شيء يعجبك — و$app يجده لدى البائعين القريبين منك.';
  }

  @override
  String get onbSplashTagline => 'كل ما تحتاجه، يصلك بسرعة.';

  @override
  String get onbEmailHint => 'name@example.com';

  @override
  String get profileShopping => 'التسوق';

  @override
  String get profileAccount => 'الحساب';

  @override
  String get profileMyOrders => 'طلباتي';

  @override
  String get profileMessages => 'الرسائل';

  @override
  String get profileAddresses => 'العناوين';

  @override
  String get profileAddContact => 'أضف بيانات التواصل الخاصة بك';

  @override
  String get profileYourAccount => 'حسابك';

  @override
  String get profileWalletBalance => 'رصيد المحفظة';

  @override
  String get settingsTerms => 'شروط الخدمة';

  @override
  String get settingsPrivacy => 'سياسة الخصوصية';

  @override
  String get addressAddNew => 'إضافة عنوان جديد';

  @override
  String get addressDefaultHint =>
      'اضغط على عنوان لجعله العنوان الافتراضي — تُوصَل الطلبات الجديدة إليه.';

  @override
  String get addressEmptyTitle => 'لا توجد عناوين محفوظة بعد';

  @override
  String get addressEmptyBody => 'أضف عنوانًا لنعرف إلى أين نرسل طلباتك.';

  @override
  String get addressDefaultBadge => 'افتراضي';

  @override
  String get addressEditTitle => 'تعديل العنوان';

  @override
  String get addressAddTitle => 'إضافة عنوان';

  @override
  String get addressSearchLabel => 'البحث عن العنوان';

  @override
  String get addressSearchHint => 'الشارع أو المنطقة أو معلم قريب';

  @override
  String get addressLine2Label => 'الشقة، الطابق، المبنى (اختياري)';

  @override
  String get addressLine2Hint => 'شقة 4ب';

  @override
  String get addressNoteLabel => 'ملاحظة للتوصيل (اختياري)';

  @override
  String get addressNoteHint => 'اتركه عند الباب';

  @override
  String get addressSaveAs => 'حفظ باسم';

  @override
  String get addressCustomLabelHint => 'بيت العائلة';

  @override
  String get addressSaveChanges => 'حفظ التغييرات';

  @override
  String get addressSave => 'حفظ العنوان';

  @override
  String get addressDeleteTitle => 'حذف هذا العنوان؟';

  @override
  String get addressDeleteBody => 'ستتم إزالته من حسابك.';

  @override
  String get addressSetDefault => 'تعيين كعنوان افتراضي';

  @override
  String get addressSetDefaultBody => 'تُوصَل الطلبات إلى هنا ما لم تغيّره.';

  @override
  String get addressErrorPickStreet => 'ابحث عن عنوانك واختره من القائمة.';

  @override
  String get addressErrorPickFromSearch =>
      'اختر العنوان من نتائج البحث لنتحقق من إمكانية التوصيل.';

  @override
  String get addressErrorName => 'أعطِ هذا العنوان اسمًا.';

  @override
  String get walletAvailableBalance => 'الرصيد المتاح';

  @override
  String get walletTopUp => 'شحن';

  @override
  String get walletTransactions => 'المعاملات';

  @override
  String get walletNoActivity => 'لا يوجد نشاط في المحفظة بعد.';

  @override
  String get walletLoadFailed => 'تعذّر تحميل محفظتك.';

  @override
  String get walletTopUpTitle => 'شحن المحفظة';

  @override
  String walletTopUpAdded(String amount) {
    return 'تمت إضافة $amount إلى محفظتك.';
  }

  @override
  String get walletOtherAmount => 'أدخل مبلغًا آخر';

  @override
  String get walletPayWith => 'الدفع عبر';

  @override
  String get walletAddFunds => 'إضافة رصيد';

  @override
  String walletAddAmount(String amount) {
    return 'إضافة $amount';
  }

  @override
  String get walletInvalidAmount => 'أدخل مبلغًا صحيحًا.';

  @override
  String walletMinTopUp(String amount) {
    return 'الحد الأدنى للشحن هو $amount.';
  }

  @override
  String walletMaxTopUp(String amount) {
    return 'الحد الأقصى للشحن هو $amount.';
  }

  @override
  String get walletChooseMethod => 'اختر طريقة الدفع أولًا.';

  @override
  String get ordersTabActive => 'الحالية';

  @override
  String get ordersTabPast => 'السابقة';

  @override
  String get ordersCannotReorder => 'تعذّرت إعادة الطلب';

  @override
  String get ordersItemsUnavailable => 'هذه المنتجات لم تعد متوفرة.';

  @override
  String get ordersLoadFailed => 'تعذّر تحميل طلباتك.';

  @override
  String get ordersEmptyActiveTitle => 'لا توجد طلبات قيد التنفيذ';

  @override
  String get ordersEmptyActiveBody =>
      'ستظهر هنا طلباتك الجارية ومراحل تقدّمها.';

  @override
  String get ordersEmptyPastTitle => 'لا توجد طلبات سابقة بعد';

  @override
  String get ordersEmptyPastBody =>
      'تُحفظ هنا الطلبات التي تم توصيلها أو إلغاؤها.';

  @override
  String get ordersThisWeek => 'هذا الأسبوع';

  @override
  String get ordersEarlier => 'في وقت سابق';

  @override
  String ordersItemCount(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count منتج',
      many: '$count منتجًا',
      few: '$count منتجات',
      two: 'منتجان',
      one: 'منتج واحد',
      zero: 'لا منتجات',
    );
    return '$_temp0';
  }

  @override
  String ordersStatusPreparing(String status) {
    return '$status · قيد التحضير';
  }

  @override
  String get ordersArrivingSoon => 'يصل قريبًا';

  @override
  String ordersArrivingIn(int minutes) {
    return 'يصل خلال ~$minutes د';
  }

  @override
  String ordersRiderNearby(String eta, String rider) {
    return '$eta · $rider بالقرب منك';
  }

  @override
  String get ordersWaitingStore => 'بانتظار تأكيد المتجر';

  @override
  String get ordersWaitingRestaurant => 'بانتظار تأكيد المطعم';

  @override
  String get ordersWaitingPharmacist => 'بانتظار تأكيد الصيدلي';

  @override
  String get ordersWaitingCourier => 'بانتظار تأكيد المندوب';

  @override
  String get ordersPreparing => 'جارٍ تحضير طلبك';

  @override
  String ordersEstimatedDelivery(String time) {
    return 'التوصيل المتوقع $time';
  }

  @override
  String get ordersTrack => 'تتبّع';

  @override
  String get ordersDelivered => 'تم التوصيل';

  @override
  String get ordersReorder => 'إعادة الطلب';

  @override
  String get ordersRate => 'قيّم الطلب';

  @override
  String get ordersReceipt => 'الإيصال';

  @override
  String ordersPlacedOn(String date) {
    return 'تاريخ الطلب $date';
  }

  @override
  String get ordersPaid => 'مدفوع';

  @override
  String get ordersUnpaid => 'غير مدفوع';

  @override
  String get trackingCancelTitle => 'إلغاء الطلب؟';

  @override
  String get trackingCancelOrder => 'إلغاء الطلب';

  @override
  String get trackingKeepIt => 'الإبقاء عليه';

  @override
  String get trackingCancelBody => 'سيتم إشعار المتجر واسترداد أي مبلغ مدفوع.';

  @override
  String get trackingCancelled => 'تم إلغاء طلبك.';

  @override
  String get trackingCancelFailed => 'لم يعد بالإمكان إلغاء هذا الطلب.';

  @override
  String get trackingOrderFallback => 'الطلب';

  @override
  String get trackingNotFound => 'تعذّر العثور على هذا الطلب.';

  @override
  String get trackingLoadFailed => 'تعذّر تحميل هذا الطلب.';

  @override
  String get trackingStore => 'المتجر';

  @override
  String get trackingDeliveryAddress => 'عنوان التوصيل';

  @override
  String get trackingRider => 'المندوب';

  @override
  String trackingAboutMin(int minutes) {
    return 'حوالي $minutes د';
  }

  @override
  String trackingArrivingIn(int minutes) {
    return 'يصل خلال $minutes دقيقة تقريبًا';
  }

  @override
  String get trackingLive => 'مباشر';

  @override
  String trackingMinAway(int minutes) {
    return 'على بُعد $minutes د';
  }

  @override
  String get trackingOrderStatus => 'حالة الطلب';

  @override
  String trackingConfirmedBy(String store) {
    return 'أكّده $store';
  }

  @override
  String trackingItems(int count) {
    return 'المنتجات ($count)';
  }

  @override
  String get trackingDiscount => 'الخصم';

  @override
  String get trackingDelivery => 'التوصيل';

  @override
  String get trackingServiceFee => 'رسوم الخدمة';

  @override
  String get trackingTip => 'الإكرامية';

  @override
  String get chatSayHelloRider => 'ألقِ التحية على مندوب التوصيل';

  @override
  String get chatSayHelloDoctor => 'ألقِ التحية على طبيبك';

  @override
  String get chatSayHelloStore => 'ألقِ التحية على المتجر';

  @override
  String get chatHintRider => 'راسِل مندوب التوصيل…';

  @override
  String get chatHintDoctor => 'راسِل طبيبك…';

  @override
  String get chatHintStore => 'راسِل المتجر…';

  @override
  String get chatTypeRider => 'مندوب التوصيل';

  @override
  String get chatTypeDoctor => 'الطبيب';

  @override
  String get chatTypeStore => 'المتجر';

  @override
  String get chatQrWhereAreYou => 'أين أنت؟';

  @override
  String get chatQrAtGate => 'أنا عند البوابة';

  @override
  String get chatQrCallMe => 'اتصل بي من فضلك';

  @override
  String get chatQrThanks => 'شكرًا!';

  @override
  String get chatQrDoctorHello => 'مرحبًا دكتور';

  @override
  String get chatQrDoctorMedication => 'لدي سؤال عن دوائي';

  @override
  String get chatQrDoctorSymptoms => 'أودّ وصف الأعراض التي أشعر بها';

  @override
  String get chatQrStoreReady => 'هل طلبي جاهز؟';

  @override
  String get chatQrStoreChange => 'هل يمكنني تعديل طلبي؟';

  @override
  String get chatSendFailed => 'تعذّر الإرسال';

  @override
  String get chatSendFailedBody => 'يرجى المحاولة مرة أخرى.';

  @override
  String get chatNotFound => 'المحادثة غير موجودة.';

  @override
  String chatOrderTagId(int id) {
    return 'الطلب #$id';
  }

  @override
  String get chatNow => 'الآن';

  @override
  String chatMinutesShort(int count) {
    return '$count د';
  }

  @override
  String chatDaysShort(int count) {
    return '$count ي';
  }

  @override
  String get chatSearchHint => 'ابحث في الرسائل';

  @override
  String get chatEmpty =>
      'لا توجد محادثات بعد.\nافتح طلبًا قيد التوصيل لمراسلة المندوب.';

  @override
  String chatYouPrefix(String text) {
    return 'أنت: $text';
  }

  @override
  String get chatNoMessages => 'لا توجد رسائل بعد';

  @override
  String get navHome => 'الرئيسية';

  @override
  String get navCart => 'السلة';

  @override
  String get navProfile => 'حسابي';

  @override
  String get homeModuleFood => 'الطعام';

  @override
  String get foodCravingTitle => 'ماذا تشتهي اليوم؟';

  @override
  String get foodRestaurants => 'المطاعم';

  @override
  String get foodLoadFailed =>
      'تعذّر تحميل المطاعم. تحقّق من اتصالك وحاول مرة أخرى.';

  @override
  String get foodFilterAll => 'الكل';

  @override
  String get foodFilterNearby => 'الأقرب';

  @override
  String get foodFilterTopRated => 'الأعلى تقييمًا';

  @override
  String get foodFilterOffers => 'العروض';

  @override
  String get foodFilterFreeDelivery => 'توصيل مجاني';

  @override
  String get foodFilterUnder30 => 'أقل من 30 دقيقة';

  @override
  String get foodTopRatedNearYou => 'الأعلى تقييمًا بالقرب منك';

  @override
  String get foodTrendingNow => 'الأكثر طلبًا الآن';

  @override
  String get foodOffersForYou => 'عروض لك';

  @override
  String get foodFastestNearYou => 'الأسرع توصيلًا بالقرب منك';

  @override
  String get foodSearchHint => 'ابحث عن الأطباق والمطاعم';

  @override
  String get foodNoRestaurantsMatch => 'لا توجد مطاعم تطابق هذا الفلتر حاليًا';

  @override
  String get foodFreeDelivery => 'توصيل مجاني';

  @override
  String get foodVerifiedStore => 'متجر موثّق';

  @override
  String get foodRestaurantLoadFailed => 'تعذّر تحميل هذا المطعم.';

  @override
  String foodRatingsCount(String count) {
    return '$count تقييم';
  }

  @override
  String get foodDeliveryTime => 'مدة التوصيل';

  @override
  String get foodDeliveryFee => 'رسوم التوصيل';

  @override
  String get foodMenuPopular => 'الأكثر شيوعًا';

  @override
  String get foodNoItemsInCategory => 'لا توجد أصناف في هذه الفئة';

  @override
  String get foodSearchIdleTitle => 'ابحث عن المطاعم';

  @override
  String get foodSearchIdleBody => 'ابحث باسم المطعم أو بطبق من القائمة';

  @override
  String get foodSearchFailed => 'فشل البحث. تحقّق من اتصالك وحاول مرة أخرى.';

  @override
  String foodSearchNoResults(String query) {
    return 'لا توجد مطاعم لـ «$query»';
  }

  @override
  String get foodSearchFieldHint => 'ابحث عن المطاعم والأطباق';

  @override
  String get promoKicker => 'عرض';

  @override
  String get categoryLoadFailed =>
      'تعذّر تحميل هذه الفئة. تحقّق من اتصالك وحاول مرة أخرى.';

  @override
  String get categoryNotFound => 'هذه الفئة غير متاحة.';

  @override
  String get categoryStoresNearYou => 'متاجر قريبة منك';

  @override
  String get categoryPopularNow => 'الأكثر رواجًا الآن';

  @override
  String categorySeeAllCount(int count) {
    return 'عرض الكل ($count)';
  }

  @override
  String get categoryEmpty => 'لا يوجد شيء في هذه الفئة في منطقتك بعد.';

  @override
  String categoryStoreCount(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count متجر',
      many: '$count متجرًا',
      few: '$count متاجر',
      two: 'متجران',
      one: 'متجر واحد',
    );
    return '$_temp0';
  }

  @override
  String categorySearchIn(String category) {
    return 'ابحث في $category';
  }

  @override
  String get categoryAllTitle => 'كل الفئات';

  @override
  String categoryBrowseCount(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'تصفّح $count قسم',
      many: 'تصفّح $count قسمًا',
      few: 'تصفّح $count أقسام',
      two: 'تصفّح قسمين',
      one: 'تصفّح قسمًا واحدًا',
    );
    return '$_temp0';
  }

  @override
  String get categoryListLoadFailed =>
      'تعذّر تحميل الفئات. تحقّق من اتصالك وحاول مرة أخرى.';

  @override
  String get categoryListEmpty => 'لا توجد فئات بعد.';

  @override
  String promoFromPrice(String price) {
    return 'ابتداءً من $price';
  }

  @override
  String promoPercentOff(String percent) {
    return 'خصم $percent٪';
  }

  @override
  String promoAmountOff(String amount) {
    return 'خصم $amount';
  }

  @override
  String get promoSpecialPrice => 'سعر خاص';

  @override
  String get promoSpecialOffer => 'عرض خاص';

  @override
  String get promoLoadFailed =>
      'تعذّر تحميل هذا العرض. تحقّق من اتصالك وحاول مرة أخرى.';

  @override
  String get promoNotFound => 'انتهى هذا العرض أو لم يعد متاحًا.';

  @override
  String promoProductCount(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count منتج',
      many: '$count منتجًا',
      few: '$count منتجات',
      two: 'منتجان',
      one: 'منتج واحد',
      zero: 'لا توجد منتجات',
    );
    return '$_temp0';
  }

  @override
  String get promoNoProducts => 'لا توجد منتجات ضمن هذا العرض في منطقتك بعد.';

  @override
  String promoUseCode(String code) {
    return 'استخدم الرمز $code';
  }

  @override
  String searchMatchCount(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count نتيجة مطابقة',
      many: '$count نتيجة مطابقة',
      few: '$count نتائج مطابقة',
      two: 'نتيجتان مطابقتان',
      one: 'نتيجة مطابقة واحدة',
      zero: 'لا توجد نتائج مطابقة',
    );
    return '$_temp0';
  }

  @override
  String get searchRankedBySimilarity => 'مرتبة حسب التشابه';

  @override
  String get searchRecent => 'عمليات البحث الأخيرة';

  @override
  String get searchNoRecent => 'لا توجد عمليات بحث حديثة';

  @override
  String get searchTrending => 'الأكثر بحثًا بالقرب منك';

  @override
  String get searchNoTrending => 'لا توجد عمليات بحث رائجة بعد';

  @override
  String get searchSnapCardBody => 'لا تعرف كيف تصفه؟ وجّه الكاميرا نحوه.';

  @override
  String get searchPharmacyAll => 'الكل';

  @override
  String get searchPharmacyPrescription => 'بوصفة طبية';

  @override
  String get searchPharmacyOtc => 'بدون وصفة';

  @override
  String get searchPharmacyBrand => 'علامة تجارية';

  @override
  String get searchFilters => 'الفلاتر';

  @override
  String searchFiltersCount(int count) {
    return 'الفلاتر ($count)';
  }

  @override
  String get searchSortBy => 'ترتيب حسب';

  @override
  String get searchSortRelevance => 'الأكثر صلة';

  @override
  String get searchSortPrice => 'الأقل سعرًا';

  @override
  String get searchSortRating => 'الأعلى تقييمًا';

  @override
  String get searchSortNewest => 'الأحدث';

  @override
  String searchItemCount(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count صنف',
      many: '$count صنفًا',
      few: '$count أصناف',
      two: 'صنفان',
      one: 'صنف واحد',
      zero: 'لا توجد أصناف',
    );
    return '$_temp0';
  }

  @override
  String searchResultCount(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count نتيجة',
      many: '$count نتيجة',
      few: '$count نتائج',
      two: 'نتيجتان',
      one: 'نتيجة واحدة',
      zero: 'لا توجد نتائج',
    );
    return '$_temp0';
  }

  @override
  String searchShowResults(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'عرض $count نتيجة',
      many: 'عرض $count نتيجة',
      few: 'عرض $count نتائج',
      two: 'عرض نتيجتين',
      one: 'عرض نتيجة واحدة',
      zero: 'لا توجد نتائج',
    );
    return '$_temp0';
  }

  @override
  String get searchLoadFailed =>
      'تعذّر تحميل النتائج. تحقّق من اتصالك وحاول مرة أخرى.';

  @override
  String get searchNoProducts => 'لم يتم العثور على منتجات';

  @override
  String searchNoResultsFor(String term) {
    return 'لا توجد نتائج لـ «$term»';
  }

  @override
  String get searchVisualMatches => 'نتائج مطابقة للصورة';

  @override
  String get searchHintGrocery => 'ابحث في البقالة';

  @override
  String get searchHintProducts => 'ابحث عن المنتجات';

  @override
  String get searchRxBadge => 'بوصفة';

  @override
  String get searchOtcBadge => 'بدون وصفة';

  @override
  String get searchPrice => 'السعر';

  @override
  String get searchPriceMin => 'الأدنى';

  @override
  String get searchPriceMax => 'الأعلى';

  @override
  String get searchInStockOnly => 'المتوفر فقط';

  @override
  String get searchReset => 'إعادة ضبط';

  @override
  String get cartAddMoreItems => 'أضف المزيد من المنتجات';

  @override
  String get cartBackToCarts => 'العودة إلى سلالك';

  @override
  String get cartCheckout => 'الدفع';

  @override
  String cartDeliveryIn(String eta) {
    return 'التوصيل خلال $eta';
  }

  @override
  String get cartEmptyBody => 'أضف منتجات من البقالة أو مطعم أو متجر للبدء.';

  @override
  String get cartEmptyTitle => 'سلالك فارغة';

  @override
  String get cartFeesAtCheckout =>
      'تُحتسب رسوم التوصيل والخدمة والإكرامية ورموز الخصم عند الدفع.';

  @override
  String cartGoToCheckout(int count, String subtotal) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count منتج',
      many: '$count منتجًا',
      few: '$count منتجات',
      two: 'منتجان',
      one: 'منتج واحد',
      zero: 'لا منتجات',
    );
    return '$_temp0 · الدفع · $subtotal';
  }

  @override
  String cartItemsSubtotal(int count, String subtotal) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count منتج',
      many: '$count منتجًا',
      few: '$count منتجات',
      two: 'منتجان',
      one: 'منتج واحد',
      zero: 'لا منتجات',
    );
    return '$_temp0 · $subtotal';
  }

  @override
  String get cartKindGrocery => 'بقالة';

  @override
  String get cartKindRestaurant => 'مطعم';

  @override
  String get cartKindShop => 'متجر';

  @override
  String cartQtyTimes(int qty) {
    return '$qty×';
  }

  @override
  String get cartStartShopping => 'ابدأ التسوق';

  @override
  String get cartThisCartEmpty => 'هذه السلة فارغة';

  @override
  String get cartYourCarts => 'سلالك';

  @override
  String get checkoutAddMore => 'أضف المزيد';

  @override
  String get checkoutAddressLoadError => 'تعذّر تحميل عناوينك المحفوظة.';

  @override
  String get checkoutBasketEmpty => 'هذه السلة فارغة.';

  @override
  String get checkoutCalculating => 'جارٍ حساب الإجمالي…';

  @override
  String get checkoutChange => 'تغيير';

  @override
  String get checkoutCustomTipInvalid => 'أدخل مبلغًا صحيحًا.';

  @override
  String checkoutCustomTipMax(String amount) {
    return 'لا يمكن أن تتجاوز الإكرامية $amount.';
  }

  @override
  String get checkoutCustomTipSet => 'تعيين الإكرامية';

  @override
  String get checkoutCustomTipTitle => 'إكرامية مخصصة';

  @override
  String get checkoutDeliverTo => 'التوصيل إلى';

  @override
  String get checkoutDeliveryFee => 'رسوم التوصيل';

  @override
  String get checkoutDiscount => 'الخصم';

  @override
  String get checkoutErrorLoadMethodsOffline =>
      'تعذّر تحميل طرق الدفع. تحقّق من اتصالك.';

  @override
  String checkoutEta(int minutes) {
    return 'التوصيل المتوقع خلال $minutes دقيقة تقريبًا';
  }

  @override
  String get checkoutNoAddress =>
      'لا يوجد عنوان توصيل بعد. اضغط «تغيير» لإضافة عنوان.';

  @override
  String get checkoutOrderUnpaidTitle => 'تم حفظ الطلب — لم يُدفع';

  @override
  String get checkoutPayment => 'الدفع';

  @override
  String checkoutPaymentProcessing(String orderNumber) {
    return 'لا تزال عملية الدفع للطلب $orderNumber قيد المعالجة. سنحدّث الطلب فور اكتمالها.';
  }

  @override
  String get checkoutPlaceFailed => 'تعذّر تقديم طلبك.';

  @override
  String get checkoutPlaceOrder => 'تأكيد الطلب';

  @override
  String checkoutPlaceOrderTotal(String total) {
    return 'تأكيد الطلب · $total';
  }

  @override
  String checkoutPromoApplied(String code) {
    return 'تم تطبيق $code';
  }

  @override
  String checkoutPromoDiscount(String code) {
    return 'رمز الخصم ($code)';
  }

  @override
  String get checkoutPromoHint => 'أدخل رمز الخصم';

  @override
  String get checkoutPromoInvalid => 'رمز الخصم هذا غير صالح لهذا الطلب.';

  @override
  String get checkoutPromoTitle => 'رمز الخصم';

  @override
  String get checkoutQuoteNetworkError =>
      'تعذّر حساب الإجمالي. تحقّق من اتصالك وحاول مرة أخرى.';

  @override
  String get checkoutRiderTip => 'إكرامية المندوب';

  @override
  String get checkoutRxRequired =>
      'يتطلب منتج واحد أو أكثر وصفة طبية معتمدة. اضغط لرفع وصفة.';

  @override
  String get checkoutServiceFee => 'رسوم الخدمة';

  @override
  String get checkoutSetDeliveryLocation => 'حدّد موقع التوصيل';

  @override
  String get checkoutSingleStoreNote =>
      'الدفع من متجر واحد — توصيل واحد لسلتك.';

  @override
  String get checkoutTipOther => 'مبلغ آخر';

  @override
  String get checkoutTipYourRider => 'إكرامية للمندوب';

  @override
  String get checkoutTitle => 'إتمام الطلب';

  @override
  String get checkoutYourOrder => 'طلبك';

  @override
  String get consultBookTitle => 'حجز استشارة';

  @override
  String get consultBookingFailed =>
      'تعذّر حجز الاستشارة. يُرجى المحاولة مرة أخرى.';

  @override
  String consultButton(String fee) {
    return 'استشارة · $fee';
  }

  @override
  String get consultChatOnlyNote =>
      'مكالمات الفيديو قادمة قريبًا — تتم هذه الاستشارة عبر المحادثة.';

  @override
  String get consultMethodsError => 'تعذّر تحميل طرق الدفع.';

  @override
  String consultRetryPayment(String fee) {
    return 'إعادة محاولة الدفع · $fee';
  }

  @override
  String get consultUnpaidSaved =>
      'تم حجز استشارتك لكنها لم تُدفع بعد — اضغط «إعادة محاولة الدفع» لدفع رسومها.';

  @override
  String get doctorAvailableNow => 'متاحون الآن';

  @override
  String get doctorBook => 'احجز';

  @override
  String get doctorConsult => 'استشر';

  @override
  String get doctorEmpty => 'لا يوجد أطباء متاحون لهذا التخصص حاليًا.';

  @override
  String get doctorEmptyOnline => 'لا يوجد أطباء متصلون لهذا التخصص حاليًا.';

  @override
  String get doctorFeePrefix => 'الرسوم';

  @override
  String doctorHeroFrom(String fee) {
    return 'ابتداءً من $fee للاستشارة';
  }

  @override
  String doctorHeroOnline(int count) {
    return '$count متصل الآن';
  }

  @override
  String get doctorHeroTitle => 'تحدّث إلى طبيب';

  @override
  String get doctorHeroVerified => 'أطباء موثّقون';

  @override
  String get doctorListSubtitle => 'استشارات عبر المحادثة مع أطباء موثّقين';

  @override
  String get doctorListTitle => 'استشر طبيبًا';

  @override
  String get doctorLoadError =>
      'تعذّر تحميل الأطباء. تحقّق من اتصالك وحاول مرة أخرى.';

  @override
  String get doctorNextPrefix => 'التالي:';

  @override
  String get doctorOnlineNow => 'متصل الآن';

  @override
  String get doctorSpecialtyChild => 'الأطفال';

  @override
  String get doctorSpecialtyDental => 'الأسنان';

  @override
  String get doctorSpecialtyGeneral => 'طب عام';

  @override
  String get doctorSpecialtyMental => 'الصحة النفسية';

  @override
  String get doctorSpecialtySkinHair => 'الجلدية والشعر';

  @override
  String get doctorSpecialtyWomens => 'صحة المرأة';

  @override
  String get doctorUnavailable => 'غير متاح';

  @override
  String get doctorVerifiedNote =>
      'جميع الأطباء موثّقون. احصل على وصفة رقمية يمكنك صرفها داخل التطبيق.';

  @override
  String doctorYearsExp(int years) {
    String _temp0 = intl.Intl.pluralLogic(
      years,
      locale: localeName,
      other: 'خبرة $years سنة',
      many: 'خبرة $years سنة',
      few: 'خبرة $years سنوات',
      two: 'خبرة سنتين',
      one: 'خبرة سنة',
      zero: 'بدون خبرة',
    );
    return '$_temp0';
  }

  @override
  String get labAddAddress => 'إضافة عنوان';

  @override
  String get labAdded => 'تمت الإضافة';

  @override
  String get labAvailableSlots => 'المواعيد المتاحة';

  @override
  String get labBookFailed => 'تعذّر حجز موعدك. يُرجى المحاولة مرة أخرى.';

  @override
  String get labBooked =>
      'تم حجز التحليل. سيزورك فني سحب الدم في الموعد الذي اخترته.';

  @override
  String get labCatalogSubtitle => 'سحب العينات من المنزل';

  @override
  String get labCatalogTitle => 'احجز تحليلًا مخبريًا';

  @override
  String labChooseSlotCount(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'اختر موعدًا · $count تحليل',
      many: 'اختر موعدًا · $count تحليلًا',
      few: 'اختر موعدًا · $count تحاليل',
      two: 'اختر موعدًا · تحليلان',
      one: 'اختر موعدًا · تحليل واحد',
    );
    return '$_temp0';
  }

  @override
  String get labCollectionAddress => 'عنوان سحب العينة';

  @override
  String get labEmptyCatalog => 'لا توجد تحاليل متاحة حاليًا.';

  @override
  String get labHomeCollectionBody =>
      'يزورك فني سحب الدم في الموعد الذي تختاره.';

  @override
  String get labHomeCollectionTitle => 'سحب عينات مجاني من المنزل';

  @override
  String get labIndividualTests => 'تحاليل فردية';

  @override
  String get labLoadError =>
      'تعذّر تحميل التحاليل. تحقّق من اتصالك وحاول مرة أخرى.';

  @override
  String get labNoAddresses => 'لا توجد عناوين محفوظة بعد.';

  @override
  String get labNoFasting => 'بدون صيام';

  @override
  String labNoResults(String query) {
    return 'لا توجد تحاليل تطابق «$query».';
  }

  @override
  String labParameters(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count مؤشر',
      many: '$count مؤشرًا',
      few: '$count مؤشرات',
      two: 'مؤشران',
      one: 'مؤشر واحد',
    );
    return '$_temp0';
  }

  @override
  String get labPopularPackages => 'الباقات الأكثر طلبًا';

  @override
  String labReportIn(String time) {
    return 'النتيجة $time';
  }

  @override
  String get labSearchHint => 'ابحث عن تحليل، مثل صورة الدم أو الغدة الدرقية…';

  @override
  String labSlotLabel(String day, String time) {
    return '$day · $time';
  }

  @override
  String get labSlotPassed => 'انقضى هذا الموعد. يُرجى اختيار موعد آخر.';

  @override
  String get labSlotTitle => 'اختر موعدًا';

  @override
  String get labStepLoadError => 'تعذّر تحميل عناوينك وطرق الدفع.';

  @override
  String get patientAddFailed =>
      'تعذّرت إضافة هذا الشخص. يُرجى المحاولة مرة أخرى.';

  @override
  String get patientAddMember => 'إضافة فرد';

  @override
  String get patientAddTitle => 'إضافة فرد من العائلة';

  @override
  String get patientMyself => 'أنا';

  @override
  String get patientName => 'الاسم';

  @override
  String get patientNameHint => 'الاسم الكامل';

  @override
  String get patientRelation => 'صلة القرابة';

  @override
  String get patientRelationChild => 'ابن / ابنة';

  @override
  String get patientRelationOther => 'أخرى';

  @override
  String get patientRelationParent => 'أحد الوالدين';

  @override
  String get patientRelationSpouse => 'الزوج / الزوجة';

  @override
  String get patientWhoFor => 'لمن هذا الطلب؟';

  @override
  String get payRefunded => 'تم استرداد هذا المبلغ.';

  @override
  String get payStillProcessing => 'لا يزال الدفع قيد المعالجة.';

  @override
  String get payWith => 'الدفع بواسطة';

  @override
  String get rxApproveAndPay => 'الموافقة والدفع';

  @override
  String get rxDropzoneBody =>
      'صورة واضحة أو ملف PDF · JPG أو PNG · حتى 10 ميغابايت';

  @override
  String get rxExpiredBody => 'ارفع وصفة جديدة لتطلب مرة أخرى.';

  @override
  String get rxExpiredTitle => 'انتهت صلاحية هذه الوصفة';

  @override
  String get rxFiles => 'الملفات';

  @override
  String rxFilesAdded(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'أُضيف $count ملف',
      many: 'أُضيف $count ملفًا',
      few: 'أُضيفت $count ملفات',
      two: 'أُضيف ملفان',
      one: 'أُضيف ملف واحد',
    );
    return '$_temp0';
  }

  @override
  String rxFilesCount(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count ملف',
      many: '$count ملفًا',
      few: '$count ملفات',
      two: 'ملفان',
      one: 'ملف واحد',
    );
    return '$_temp0';
  }

  @override
  String rxForPatient(String name) {
    return 'لـ $name';
  }

  @override
  String get rxGallery => 'المعرض';

  @override
  String get rxHow1Body => 'التقط صورة أو أرفق ملفًا من طبيبك.';

  @override
  String get rxHow2Body => 'يتحقق صيدلي مرخّص من الجرعة ويؤكد السعر.';

  @override
  String get rxHow2Title => 'يراجعها الصيدلي';

  @override
  String get rxHow3Body =>
      'نرسل إليك عرض السعر — وتوافق عليه قبل أن نجهّز طلبك.';

  @override
  String get rxHow4Body => 'توصيل بسرية تامة إلى عنوانك.';

  @override
  String get rxHow4Title => 'يصل إلى باب منزلك';

  @override
  String get rxHowItWorks => 'كيف تعمل الخدمة';

  @override
  String get rxListEmptyBody =>
      'ارفع وصفة طبية وسيراجعها صيدلي ويرسل إليك عرض سعر.';

  @override
  String get rxListEmptyTitle => 'لا توجد وصفات بعد';

  @override
  String rxListItemTitle(String id) {
    return 'وصفة رقم $id';
  }

  @override
  String get rxListTitle => 'وصفاتي الطبية';

  @override
  String get rxLoadError =>
      'تعذّر تحميل وصفاتك. تحقّق من اتصالك وحاول مرة أخرى.';

  @override
  String get rxPayStartFailed =>
      'تعذّر بدء عملية الدفع. يُرجى المحاولة مرة أخرى.';

  @override
  String get rxPaymentConfirmed =>
      'تم تأكيد الدفع. طلبك من الصيدلية في الطريق.';

  @override
  String get rxPharmacistQuote => 'عرض سعر الصيدلي';

  @override
  String get rxPrivacyNote => 'وصفتك خاصة. لا يطّلع عليها إلا الصيدلي المكلّف.';

  @override
  String rxQuoteAmount(String amount) {
    return 'عرض السعر: $amount';
  }

  @override
  String get rxRejectedTitle => 'تعذّر تنفيذ الوصفة';

  @override
  String get rxSendToPharmacist => 'إرسال إلى الصيدلي';

  @override
  String get rxStatusApproved => 'مؤكَّدة';

  @override
  String get rxStatusExpired => 'منتهية الصلاحية';

  @override
  String get rxStatusLoadError => 'تعذّر تحميل هذه الوصفة.';

  @override
  String get rxStatusQuoted => 'عرض السعر جاهز';

  @override
  String get rxStatusRejected => 'مرفوضة';

  @override
  String get rxStatusSubmitted => 'تم الإرسال';

  @override
  String get rxStatusTitle => 'حالة الوصفة';

  @override
  String get rxStatusUnderReview => 'قيد مراجعة الصيدلي';

  @override
  String get rxStepApprovedBody => 'نجهّز طلبك للتوصيل.';

  @override
  String get rxStepQuotedBody => 'وافق وادفع لتأكيد طلبك.';

  @override
  String get rxStepReviewBody => 'نتحقق من الجرعة والتوفّر.';

  @override
  String get rxStepSubmittedBody => 'سيراجعها صيدلي قريبًا.';

  @override
  String get rxSubmitFailed => 'تعذّر إرسال وصفتك. يُرجى المحاولة مرة أخرى.';

  @override
  String get rxTakePhoto => 'التقاط صورة';

  @override
  String get rxUploadCta => 'رفع وصفة طبية';

  @override
  String get rxUploadSubtitle => 'يراجعها صيدلي مرخّص';

  @override
  String get rxUploadTitle => 'اطلب بوصفة طبية';

  @override
  String get rxUploadYourRx => 'ارفع وصفتك الطبية';

  @override
  String get rxViewMyOrders => 'عرض طلباتي';

  @override
  String get rxViewOrder => 'عرض الطلب';

  @override
  String labConfirmBooking(String total) {
    return 'تأكيد الحجز · $total';
  }

  @override
  String get trackingUnpaidTitle => 'لم يكتمل الدفع';

  @override
  String get trackingUnpaidBody => 'تم حفظ طلبك ولكن لم يتم دفعه بعد.';

  @override
  String get trackingPayNow => 'ادفع الآن';

  @override
  String get trackingPaymentReceived => 'تم استلام الدفع.';

  @override
  String get trackingChooseMethod => 'اختر طريقة الدفع';

  @override
  String get homeSetDeliveryLocation => 'حدّد موقع التوصيل';

  @override
  String get homeDeliverTo => 'التوصيل إلى';

  @override
  String get homeNotifications => 'الإشعارات';

  @override
  String get homeSearchEverything => 'ابحث عن أي شيء';

  @override
  String get homeSnapToShop => 'صوّر وتسوّق';

  @override
  String get homeWhatDoYouNeed => 'ماذا تحتاج؟';

  @override
  String get homePopularNearYou => 'الأكثر رواجًا بالقرب منك';

  @override
  String get homeOrderAgain => 'اطلب مرة أخرى';

  @override
  String get homeMyOrders => 'طلباتي';

  @override
  String homeDeliveryFeeAmount(String amount) {
    return 'توصيل $amount';
  }

  @override
  String get homeLoadFailedTitle => 'تعذّر تحميل الصفحة الرئيسية';

  @override
  String get homeLoadFailedBody => 'تحقّق من اتصالك بالإنترنت وحاول مرة أخرى.';

  @override
  String get homeEmptyNoLocationTitle => 'حدّد موقع التوصيل';

  @override
  String get homeEmptyNoLocationBody =>
      'أخبرنا بموقعك لنعرض لك المتاجر والمنتجات التي يمكنها الوصول إليك.';

  @override
  String get homeEmptyNoStoresTitle => 'لا توجد متاجر قريبة';

  @override
  String get homeEmptyNoStoresBody =>
      'لا يوجد توصيل إلى هذه المنطقة حاليًا. عُد لاحقًا أو جرّب عنوانًا آخر.';

  @override
  String get homeEmptyChooseLocation => 'اختر الموقع';

  @override
  String get homeChangeLocation => 'تغيير موقع التوصيل';

  @override
  String get homeThisAddress => 'هذا العنوان';

  @override
  String get homeNoCoverageTitle => 'لا نوصّل إلى هنا بعد';

  @override
  String homeNoCoverageBody(String location) {
    return 'لا نوصّل إلى $location بعد. اختر عنوانًا في منطقة نخدمها.';
  }

  @override
  String homeNoCoverageBodyBrand(String app, String location) {
    return 'لا يوصّل $app إلى $location بعد. اختر عنوانًا في منطقة نخدمها.';
  }

  @override
  String get homeModuleGrocery => 'البقالة';

  @override
  String get homeModulePharmacy => 'الصيدلية';

  @override
  String get homeModuleShops => 'المتاجر';

  @override
  String get homeModuleParcel => 'أرسل طردًا';

  @override
  String get homeModuleFoodSubtitle => 'مطاعم بالقرب منك';

  @override
  String get homeModuleGrocerySubtitle => 'منتجات طازجة واحتياجات يومية';

  @override
  String get homeModulePharmacySubtitle => 'أدوية وعناية صحية';

  @override
  String get homeModuleShopsSubtitle => 'كل شيء آخر';

  @override
  String get homeModuleParcelSubtitle => 'أرسل طردًا عبر المدينة';

  @override
  String get homeComingSoon => 'قريبًا';

  @override
  String get homeModuleComingSoonBody => 'هذه الخدمة غير متاحة في منطقتك بعد.';

  @override
  String homeModuleOnTheWay(String module) {
    return '$module قادم قريبًا';
  }

  @override
  String get homeAddressNeedsPin =>
      'هذا العنوان يحتاج إلى تحديد موقعه على الخريطة. يرجى إضافته مرة أخرى.';

  @override
  String get homeNoSavedAddresses =>
      'لا توجد عناوين محفوظة بعد. أضف عنوانًا للبدء.';

  @override
  String get homeAddNewAddress => 'إضافة عنوان جديد';

  @override
  String get homeAddressDefault => 'افتراضي';

  @override
  String get homeAddressActive => 'نشط';

  @override
  String get homeCartOutOfZoneTitle => 'بعض السلال لا يمكن توصيلها إلى هنا';

  @override
  String homeCartOutOfZoneBody(String stores) {
    return '$stores لا يوصّل إلى عنوانك الجديد. هل تريد إزالة هذه المنتجات من سلتك؟';
  }

  @override
  String get homeCartOutOfZoneKeep => 'الاحتفاظ بها الآن';

  @override
  String get homeCartOutOfZoneRemove => 'إزالة';

  @override
  String get grocerySearchHint => 'ابحث في البقالة';

  @override
  String get grocerySearchProducts => 'ابحث عن المنتجات';

  @override
  String groceryStoreName(String app) {
    return 'بقالة $app';
  }

  @override
  String groceryDeliveryIn(String eta) {
    return 'التوصيل خلال $eta';
  }

  @override
  String get groceryChange => 'تغيير';

  @override
  String get groceryShopByCategory => 'تسوّق حسب الفئة';

  @override
  String get groceryHighlightsTitle => 'أبرز منتجات الأسبوع';

  @override
  String get groceryBrandAisleTitle => 'مختارات طازجة';

  @override
  String get groceryBestSellers => 'الأكثر مبيعًا بالقرب منك';

  @override
  String get groceryFreeDeliveryUnlocked => 'حصلت على توصيل مجاني';

  @override
  String groceryAddForFreeDelivery(String amount) {
    return 'أضف $amount للحصول على توصيل مجاني';
  }

  @override
  String groceryItemCount(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count منتج',
      many: '$count منتجًا',
      few: '$count منتجات',
      two: 'منتجان',
      one: 'منتج واحد',
      zero: 'لا توجد منتجات',
    );
    return '$_temp0';
  }

  @override
  String get groceryAisleEmpty => 'لا توجد منتجات في هذا القسم بعد.';

  @override
  String get groceryAisleLoadFailed =>
      'تعذّر تحميل هذا القسم. تحقّق من اتصالك وحاول مرة أخرى.';

  @override
  String grocerySearchIn(String category) {
    return 'ابحث في $category';
  }

  @override
  String get pharmacySearchHint => 'ابحث عن الأدوية والمنتجات الصحية';

  @override
  String get pharmacyRxTitle => 'اطلب بوصفة طبية';

  @override
  String get pharmacyRxBody =>
      'ارفع وصفتك الطبية، وسيجهّزها صيدلي مرخّص ويوصلها إليك.';

  @override
  String get pharmacyMyPrescriptions => 'وصفاتي الطبية';

  @override
  String get pharmacyFindMedicine => 'ابحث عن دواء';

  @override
  String get pharmacyConsultDoctor => 'استشر طبيبًا';

  @override
  String get pharmacyBookLabTest => 'احجز تحليلًا مخبريًا';

  @override
  String get pharmacyShopByNeed => 'تسوّق حسب الحاجة الصحية';

  @override
  String get pharmacyWellness => 'أساسيات العافية';

  @override
  String get pharmacyVitamins => 'الفيتامينات والمكمّلات';

  @override
  String get pharmacyColdFlu => 'علاج البرد والإنفلونزا';

  @override
  String get pharmacyPainRelief => 'مسكّنات الألم';

  @override
  String get pharmacyAssuranceTitle => 'أدوية أصلية.';

  @override
  String get pharmacyAssuranceBody => 'يراجع صيدلي مرخّص كل طلب.';

  @override
  String get shopsSearchHint => 'ابحث عن المنتجات والعلامات التجارية';

  @override
  String get shopsCategories => 'الفئات';

  @override
  String get shopsTopStores => 'أفضل المتاجر';

  @override
  String get shopsAllShops => 'كل المتاجر';

  @override
  String get shopsNoneNearby => 'لا توجد متاجر قريبة بعد';

  @override
  String get shopsLoadFailed =>
      'تعذّر تحميل المتاجر. تحقّق من اتصالك وحاول مرة أخرى.';

  @override
  String get parcelSubtitle => 'توصيل من الباب إلى الباب';

  @override
  String get parcelTrackLast => 'تابع طردك الأخير';

  @override
  String get parcelChooseVehicle => 'اختر وسيلة النقل';

  @override
  String get parcelPackageDetails => 'تفاصيل الطرد';

  @override
  String get parcelPickupFrom => 'الاستلام من';

  @override
  String get parcelPickupFromTitle => 'الاستلام من';

  @override
  String get parcelLocatingPickup => 'جارٍ تحديد موقعك…';

  @override
  String get parcelAddPickup => 'أضف عنوان الاستلام';

  @override
  String get parcelDropOffAt => 'التسليم في';

  @override
  String get parcelDropOffTitle => 'التسليم في';

  @override
  String get parcelAddDestination => 'أضف عنوان التسليم';

  @override
  String get parcelContents => 'المحتويات';

  @override
  String get parcelContentsHint => 'مستندات، طعام، إلكترونيات…';

  @override
  String get parcelEstFare => 'الأجرة التقديرية';

  @override
  String parcelDistanceKm(String distance) {
    return '$distance كم';
  }

  @override
  String parcelDistanceMi(String distance) {
    return '$distance ميل';
  }

  @override
  String get parcelFindCourier => 'ابحث عن مندوب توصيل';

  @override
  String get parcelPhotoUploadFailed =>
      'تعذّر رفع الصورة. احذفها أو حاول مرة أخرى.';

  @override
  String get parcelRequestFailed =>
      'تعذّر طلب مندوب توصيل. يرجى المحاولة مرة أخرى.';

  @override
  String get parcelAddressSearchFailed =>
      'فشل البحث عن العنوان. تحقّق من اتصالك وحاول مرة أخرى.';

  @override
  String get parcelVehicleBike => 'دراجة نارية';

  @override
  String get parcelVehicleCar => 'سيارة';

  @override
  String get parcelVehicleVan => 'شاحنة صغيرة';

  @override
  String parcelUpToKg(int kg) {
    return 'حتى $kg كغ';
  }

  @override
  String get parcelWeightUpTo1 => 'حتى 1 كغ';

  @override
  String get parcelWeight1To5 => '1–5 كغ';

  @override
  String get parcelWeight5To20 => '5–20 كغ';

  @override
  String get parcelWeightOver20 => 'أكثر من 20 كغ';

  @override
  String get parcelCategoryDocuments => 'مستندات';

  @override
  String get parcelCategoryFood => 'طعام';

  @override
  String get parcelCategoryElectronics => 'إلكترونيات';

  @override
  String get parcelCategoryClothing => 'ملابس';

  @override
  String get parcelCategoryGifts => 'هدايا';

  @override
  String get parcelCategoryOther => 'أخرى';

  @override
  String get parcelWhatSending => 'ماذا ترسل؟';

  @override
  String get parcelDescribeContents => 'صف المحتويات';

  @override
  String get parcelDescribeHint =>
      'مثال: ظرفان مغلقان بهما أوراق قانونية، يُحملان بشكل عمودي.';

  @override
  String get parcelApproxWeight => 'الوزن التقريبي';

  @override
  String get parcelDeclaredValue => 'القيمة المصرّح بها';

  @override
  String get parcelHandling => 'طريقة التعامل';

  @override
  String get parcelFragileTitle => 'قابل للكسر — تعامل بحذر';

  @override
  String get parcelFragileBody => 'سيُبلَّغ المندوب بإبقائه عموديًا ومُثبّتًا.';

  @override
  String get parcelAddPhoto => 'أضف صورة';

  @override
  String get parcelSaveDetails => 'حفظ التفاصيل';

  @override
  String get parcelStatusSearching => 'نبحث لك عن مندوب توصيل';

  @override
  String get parcelStatusAssigned => 'المندوب في الطريق إليك';

  @override
  String get parcelStatusPickedUp => 'تم استلام طردك';

  @override
  String get parcelStatusDelivered => 'تم تسليم طردك';

  @override
  String get parcelStatusCancelled => 'تم إلغاء هذا الطلب';

  @override
  String get parcelStatusLoadFailed => 'تعذّر تحميل هذا الطلب';

  @override
  String get parcelSearchingBody => 'سيصلك إشعار عندما يقبل مندوب طردك.';

  @override
  String get parcelStatusPullToRefresh => 'اسحب للأسفل لتحديث الحالة.';

  @override
  String get parcelStatusStale => 'تعذّر التحديث — تُعرض آخر حالة معروفة.';

  @override
  String get parcelDropOff => 'التسليم';

  @override
  String get parcelVehicle => 'وسيلة النقل';

  @override
  String get parcelCourier => 'المندوب';

  @override
  String get parcelFare => 'الأجرة';

  @override
  String get foodRestaurantNotFound => 'هذا المطعم لم يعد متاحًا.';

  @override
  String get storePausedTitle => 'لا يستقبل طلبات حاليًا';

  @override
  String storePausedBody(String store) {
    return 'أوقف $store استقبال الطلبات مؤقتًا. يمكنك التصفح والطلب عند عودته.';
  }

  @override
  String get optStockOutOfStock => 'نفد من المخزون';

  @override
  String optStockLeft(int count) {
    return 'متبقٍّ $count';
  }

  @override
  String optStockOnlyLeft(int count, String name) {
    return 'تبقّى $count فقط من $name';
  }

  @override
  String get optStockLimitTitle => 'الكمية محدودة';

  @override
  String optStockChipOut(String name) {
    return '$name · نفد من المخزون';
  }

  @override
  String get hoursOpeningHours => 'ساعات العمل';

  @override
  String get hoursShowSchedule => 'عرض ساعات العمل';

  @override
  String get hoursHideSchedule => 'إخفاء ساعات العمل';

  @override
  String get hoursClosed => 'مغلق';

  @override
  String get hoursOpen24h => 'مفتوح على مدار الساعة';

  @override
  String get hoursOpenNow => 'مفتوح الآن';

  @override
  String get hoursClosedNowTitle => 'مغلق حاليًا';

  @override
  String hoursOpensTodayAt(String time) {
    return 'يفتح اليوم الساعة $time';
  }

  @override
  String hoursOpensTomorrowAt(String time) {
    return 'يفتح غدًا الساعة $time';
  }

  @override
  String hoursOpensDayAt(String day, String time) {
    return 'يفتح يوم $day الساعة $time';
  }

  @override
  String get hoursBrowseNote => 'يمكنك التصفح الآن والطلب عند فتحه.';

  @override
  String hoursTagOpensAt(String time) {
    return 'يفتح $time';
  }

  @override
  String get hoursTagOpensTomorrow => 'يفتح غدًا';

  @override
  String hoursTagOpensDay(String day) {
    return 'يفتح $day';
  }

  @override
  String get hoursTagPaused => 'متوقف مؤقتًا';

  @override
  String hoursStoreClosedTitle(String store) {
    return '$store مغلق حاليًا';
  }

  @override
  String get hoursAddWhenOpen => 'يمكنك إضافة المنتجات عند فتحه.';

  @override
  String hoursCartClosedNotice(String store) {
    return '$store مغلق حاليًا. يمكنك إتمام هذا الطلب عند فتحه.';
  }

  @override
  String hoursCartPausedNotice(String store) {
    return 'أوقف $store استقبال الطلبات مؤقتًا. يمكنك إتمام هذا الطلب عند عودته.';
  }

  @override
  String get hoursCheckoutClosedBody => 'سيُتاح تأكيد الطلب فور فتح المتجر.';

  @override
  String get hoursCheckAgain => 'تحقّق مجددًا';

  @override
  String get hoursNoOpenStores => 'لا توجد متاجر مفتوحة الآن';

  @override
  String get screenIncreaseQuantity => 'زيادة الكمية';

  @override
  String get screenDecreaseQuantity => 'تقليل الكمية';

  @override
  String screenInCart(int count) {
    return '$count في السلة';
  }

  @override
  String get screenRx => 'بوصفة';

  @override
  String get screenOfficialStore => 'متجر رسمي';

  @override
  String get screenStorePaused => 'متوقف مؤقتًا';

  @override
  String get screenFreeDeliveryUnlocked => 'حصلت على توصيل مجاني';

  @override
  String screenAddMoreForFreeDelivery(String amount) {
    return 'أضف $amount أخرى لتحصل على توصيل مجاني';
  }

  @override
  String get screenSoon => 'قريبًا';

  @override
  String get screenDismiss => 'إخفاء';

  @override
  String screenSlideLabel(int index, int count) {
    return 'الشريحة $index من $count';
  }

  @override
  String get screenHeaderGreeting => 'ماذا تطلب اليوم؟';

  @override
  String get screenLoadFailedTitle => 'تعذّر تحميل هذه الصفحة';

  @override
  String get screenLoadFailedBody => 'تحقق من اتصالك بالإنترنت وحاول مرة أخرى.';

  @override
  String get screenRefreshFailed => 'تعذّر التحديث. نعرض آخر نسخة محفوظة.';

  @override
  String get screenNotFoundTitle => 'هذه الصفحة غير متاحة';

  @override
  String get screenNotFoundBody =>
      'ربما انتهت أو نُقلت. جرّب البحث بدلًا من ذلك.';

  @override
  String get screenEmptyTitle => 'لا يوجد شيء هنا بعد';

  @override
  String get screenEmptyBody =>
      'لا يوجد في هذا القسم ما يُوصَّل إلى منطقتك حاليًا.';

  @override
  String get screenBrowseAisle => 'تصفّح كل المنتجات';

  @override
  String get screenSearchCategory => 'ابحث في هذه الفئة';

  @override
  String get screenListEmpty => 'لا يوجد ما يُعرض هنا حاليًا.';

  @override
  String get screenListLoadFailed => 'تعذّر تحميل هذه القائمة.';

  @override
  String get screenListLoadMoreFailed =>
      'تعذّر تحميل المزيد. اضغط للمحاولة مجددًا.';

  @override
  String get screenNoMatches => 'لا توجد متاجر تطابق هذه الفلاتر.';

  @override
  String screenEndsIn(String time) {
    return 'ينتهي خلال $time';
  }

  @override
  String screenCountdownDays(int count) {
    return '$count ي';
  }

  @override
  String screenCountdownHours(int count) {
    return '$count س';
  }

  @override
  String screenCountdownMinutes(int count) {
    return '$count د';
  }

  @override
  String screenCountdownSeconds(int count) {
    return '$count ث';
  }

  @override
  String screenStockLeft(int count) {
    return 'بقي $count';
  }

  @override
  String get screenCopyCode => 'نسخ الرمز';

  @override
  String get screenCopied => 'تم النسخ';

  @override
  String screenCouponCode(String code) {
    return 'الرمز $code';
  }

  @override
  String get screenAllAisles => 'كل الأقسام';

  @override
  String screenMinOrder(String amount) {
    return 'الحد الأدنى للطلب $amount';
  }

  @override
  String screenExpires(String date) {
    return 'ينتهي $date';
  }

  @override
  String get screenViewOrder => 'عرض الطلب';

  @override
  String get screenChipOpenNow => 'مفتوح الآن';

  @override
  String get screenChipFreeDelivery => 'توصيل مجاني';

  @override
  String get screenChipTopRated => 'الأعلى تقييمًا';

  @override
  String get screenChipUnder30 => 'أقل من 30 دقيقة';

  @override
  String get screenChipOffers => 'العروض';

  @override
  String get screenChipNew => 'جديد';

  @override
  String screenCouponCopied(String code) {
    return 'تم نسخ الرمز $code. سنضيفه عند الدفع.';
  }

  @override
  String screenCouponCopiedStore(String code, String store) {
    return 'تم نسخ الرمز $code. سنضيفه عند الدفع من $store.';
  }

  @override
  String get screenPreviewBanner => 'معاينة — غير منشورة';

  @override
  String get screenPreviewInvalidTitle => 'انتهت صلاحية رابط المعاينة هذا';

  @override
  String get screenPreviewInvalidBody =>
      'أنشئ معاينة جديدة من منشئ الشاشات وامسحها مرة أخرى.';

  @override
  String reviewPromptTitle(String store) {
    return 'كيف كان طلبك من $store؟';
  }

  @override
  String get reviewPromptSubtitle => 'تقييمك يساعد المتجر والمتسوقين الآخرين.';

  @override
  String get reviewPromptNotNow => 'ليس الآن';

  @override
  String get reviewPromptRateItems => 'قيّم المنتجات أيضًا';

  @override
  String get rateItemsTitle => 'قيّم المنتجات';

  @override
  String get rateItemsSubtitle => 'اختياري — تظهر نجومك في صفحة كل منتج.';

  @override
  String get orderYourRating => 'تقييمك';

  @override
  String get orderRatingStore => 'المتجر';

  @override
  String get orderRatingDelivery => 'التوصيل';

  @override
  String get cancelReasonTitle => 'لماذا تُلغي الطلب؟';

  @override
  String get cancelReasonSubtitle => 'هذا يساعد المتجر وفريقنا على التحسّن.';

  @override
  String get cancelReasonChangedMind => 'غيّرت رأيي';

  @override
  String get cancelReasonOrderedByMistake => 'طلبت بالخطأ';

  @override
  String get cancelReasonWrongAddress => 'عنوان التوصيل غير صحيح';

  @override
  String get cancelReasonTakingTooLong => 'استغرق وقتًا طويلاً';

  @override
  String get cancelReasonPaymentIssue => 'مشكلة في الدفع';

  @override
  String get cancelReasonFoundElsewhere => 'وجدت خيارًا أفضل';

  @override
  String get cancelReasonOther => 'سبب آخر';

  @override
  String get cancelReasonNoteHint => 'هل هناك ما تود إخبارنا به؟ (اختياري)';

  @override
  String get cancelReasonNoteRequired => 'أخبرنا قليلاً عن السبب.';

  @override
  String get ordersPaymentPending => 'الدفع قيد الانتظار';

  @override
  String get ordersPaymentPendingHint => 'ادفع لإرسال هذا الطلب إلى المتجر';

  @override
  String get ordersBadgeRefunded => 'مسترد';

  @override
  String get ordersBadgePartiallyRefunded => 'مسترد جزئيًا';

  @override
  String get ordersBadgeCashOnDelivery => 'الدفع عند الاستلام';

  @override
  String get ordersBadgeAwaitingPayment => 'بانتظار الدفع';

  @override
  String ordersRefundedAmount(String amount) {
    return 'تم استرداد $amount';
  }

  @override
  String ordersCancelledBecause(String reason) {
    return 'السبب: $reason';
  }

  @override
  String get ordersDownloadReceipt => 'تنزيل PDF';

  @override
  String get ordersReceiptFailed =>
      'تعذّر إنشاء الإيصال. يرجى المحاولة مرة أخرى.';

  @override
  String get ordersReceiptPreparing => 'جارٍ تجهيز إيصالك…';

  @override
  String get trackingCancellationTitle => 'سبب الإلغاء';

  @override
  String get trackingRejectionTitle => 'سبب رفض المتجر';

  @override
  String get trackingDeliveryProofTitle => 'صورة التسليم';

  @override
  String get trackingDeliveryProofBody => 'التقطها مندوبك عند الباب.';

  @override
  String get trackingDeliveryProofFailed => 'تعذّر تحميل الصورة.';

  @override
  String get trackingHistoryTitle => 'سجل الطلب';

  @override
  String get trackingArrivingSoon => 'سيصل قريبًا';

  @override
  String get trackingGetHelp => 'احصل على مساعدة بخصوص هذا الطلب';

  @override
  String get trackingGetHelpHint => 'منتجات ناقصة أو تأخير أو مشكلة في الدفع';

  @override
  String trackingPaymentRefundedNote(String amount) {
    return 'تم استرداد $amount.';
  }

  @override
  String get helpWhatsApp => 'واتساب';

  @override
  String get helpWhatsAppSubtitle => 'تواصل معنا';

  @override
  String helpOrderContextTitle(String number) {
    return 'مساعدة بخصوص الطلب $number';
  }

  @override
  String get helpOrderContextBody => 'تواصل معنا أدناه وسنعرف الطلب المقصود.';

  @override
  String helpOrderMessage(String number) {
    return 'مرحبًا، أحتاج مساعدة بخصوص الطلب $number.';
  }

  @override
  String helpOrderSubject(String number) {
    return 'الطلب $number';
  }

  @override
  String get helpPoliciesTitle => 'السياسات';

  @override
  String get helpRefundPolicy => 'سياسة الاسترداد';

  @override
  String get helpCookiePolicy => 'سياسة ملفات تعريف الارتباط';

  @override
  String get chatConsultationTag => 'استشارة طبية';

  @override
  String get chatLoadEarlier => 'تحميل الرسائل السابقة';

  @override
  String get notificationsRefreshFailed =>
      'تعذّر التحديث. نعرض ما كان متوفرًا لدينا.';

  @override
  String get accountDeleteTitle => 'حذف الحساب';

  @override
  String accountDeleteIntro(int days) {
    return 'يُحذف حسابك بعد $days يومًا من تأكيدك. يمكنك حتى ذلك الوقت تسجيل الدخول وإلغاء الحذف.';
  }

  @override
  String get accountDeleteIntroNow => 'يُحذف حسابك بعد وقت قصير من تأكيدك.';

  @override
  String get accountDeleteWhatGoes => 'ما الذي نحذفه';

  @override
  String get accountDeleteWhatStays => 'ما الذي نحتفظ به';

  @override
  String get accountDeleteBlockedTitle => 'أكمل هذه الأمور أولاً';

  @override
  String accountDeleteWalletWarning(String amount) {
    return 'لا يزال في محفظتك $amount. حذف حسابك يعني التنازل عنه، ولا يمكن استرداده بعد ذلك.';
  }

  @override
  String get accountDeleteWalletConsent => 'أدرك أنني سأفقد رصيد محفظتي';

  @override
  String get accountDeleteReasonLabel => 'لماذا تغادر؟ (اختياري)';

  @override
  String accountDeleteTypeToConfirm(String word) {
    return 'اكتب $word للتأكيد';
  }

  @override
  String get accountDeleteConfirmWord => 'حذف';

  @override
  String get accountDeleteButton => 'حذف حسابي';

  @override
  String get accountDeleteCodeTitle => 'تأكيد أنها أنت';

  @override
  String accountDeleteCodeBody(String phone) {
    return 'أدخل الرمز المكوّن من 6 أرقام الذي أرسلناه إلى $phone.';
  }

  @override
  String get accountDeleteCodeButton => 'تأكيد وحذف';

  @override
  String get accountDeletePendingTitle => 'تم جدولة الحذف';

  @override
  String accountDeletePendingBody(String date) {
    return 'سيُحذف حسابك في $date. يمكنك تغيير رأيك حتى ذلك الحين.';
  }

  @override
  String get accountDeleteCancelButton => 'إلغاء الحذف';

  @override
  String get accountDeleteCancelled => 'تم إلغاء الحذف. يبقى حسابك نشطًا.';

  @override
  String accountDeleteScheduledToast(String date) {
    return 'سيُحذف حسابك في $date. سجّل الدخول قبل ذلك الموعد لإلغاء الحذف.';
  }

  @override
  String get accountDeleteReauthNeeded =>
      'أكّد أنها أنت بتسجيل الدخول مرة أخرى.';

  @override
  String get accountDeletePromptTitle => 'حسابك مُجدوَل للحذف';

  @override
  String accountDeletePromptBody(String date) {
    return 'سيُحذف في $date. هل تريد الاحتفاظ به؟';
  }

  @override
  String get accountDeleteKeepButton => 'الاحتفاظ بحسابي';

  @override
  String get accountDeleteContinueButton => 'المتابعة في الحذف';

  @override
  String get settingsSectionAccount => 'الحساب';

  @override
  String get settingsDeleteAccount => 'حذف الحساب';

  @override
  String get settingsSignInMethods => 'طرق تسجيل الدخول';

  @override
  String get authLinkPhoneInUse =>
      'رقم الهاتف هذا يخص حسابًا يسجّل الدخول بطريقة أخرى. سجّل الدخول عبر Google أو Apple، ثم أضف الرقم من الإعدادات ← طرق تسجيل الدخول.';

  @override
  String get authLinkEmailInUse =>
      'هذا البريد الإلكتروني يخص حسابًا يسجّل الدخول بطريقة أخرى. سجّل الدخول بتلك الطريقة أولاً (برقم هاتفك مثلاً)، ثم أضف Google أو Apple من الإعدادات ← طرق تسجيل الدخول.';

  @override
  String get authLinkConflict =>
      'طريقة تسجيل الدخول هذه تخص حسابًا آخر عليه طلبات أو أموال. تواصل مع الدعم لدمج الحسابين.';

  @override
  String get authLinkAlreadyLinked =>
      'طريقة تسجيل الدخول هذه مرتبطة بحسابك بالفعل.';

  @override
  String get signInMethodsTitle => 'طرق تسجيل الدخول';

  @override
  String get signInMethodsIntro =>
      'أضف طريقة أخرى لتسجيل الدخول إلى الحساب نفسه، حتى لا ينتهي بك الأمر بحسابين.';

  @override
  String get signInMethodPhone => 'رقم الهاتف';

  @override
  String get signInMethodGoogle => 'Google';

  @override
  String get signInMethodApple => 'Apple';

  @override
  String get signInMethodLinked => 'مرتبط';

  @override
  String get signInMethodAdd => 'إضافة';

  @override
  String get signInMethodAdded => 'تمت إضافة طريقة تسجيل الدخول.';

  @override
  String get signInMethodPhoneHint =>
      'رقم الهاتف مع رمز الدولة، مثل ‎+92 300 1234567';

  @override
  String get signInMethodSendCode => 'إرسال الرمز';

  @override
  String get signInMethodVerify => 'تحقّق';

  @override
  String get pushPrimerTitle => 'اعرف أين طلبك';

  @override
  String get pushPrimerBody =>
      'فعّل الإشعارات لتعرف عندما يُؤكَّد طلبك، وعندما يكون في الطريق، وعند تسليمه.';

  @override
  String get pushPrimerAllow => 'تفعيل الإشعارات';

  @override
  String get pushPrimerLater => 'ليس الآن';

  @override
  String get routeNotFoundBody =>
      'قد يكون الرابط قديمًا. عد إلى الصفحة الرئيسية لمتابعة التسوق.';

  @override
  String get routeNotFoundHome => 'الذهاب إلى الرئيسية';

  @override
  String cartItemOutOfStock(String title) {
    return '$title نفد من المخزون حاليًا.';
  }

  @override
  String get catalogAll => 'الكل';

  @override
  String get foodMenuSearchHint => 'ابحث في هذه القائمة';

  @override
  String get foodMenuLoadFailed => 'تعذّر تحميل القائمة.';

  @override
  String foodMenuNoResults(String query) {
    return 'لا توجد أطباق مطابقة لـ «$query»';
  }

  @override
  String get foodSoldOut => 'نفدت الكمية';

  @override
  String get storeSearchHint => 'ابحث في هذا المتجر';

  @override
  String storeSearchNoResults(String query) {
    return 'لا توجد منتجات مطابقة لـ «$query»';
  }

  @override
  String get promoEnded => 'انتهى هذا العرض';

  @override
  String promoStartsIn(String time) {
    return 'يبدأ خلال $time';
  }

  @override
  String promoEndsIn(String time) {
    return 'ينتهي خلال $time';
  }

  @override
  String get cartIssueUnavailable => 'لم يعد متاحًا — أزِله لإتمام الطلب';

  @override
  String get cartIssueOutOfStock => 'نفد من المخزون — أزِله لإتمام الطلب';

  @override
  String get cartIssueOptionUnavailable =>
      'أحد الخيارات التي اخترتها لم يعد متاحًا';

  @override
  String cartIssueOnlyLeft(int count) {
    return 'تبقّى $count فقط — قلّل الكمية';
  }

  @override
  String cartIssuePriceChanged(String price) {
    return 'تم تحديث السعر (كان $price)';
  }

  @override
  String get cartFixItemsToCheckout =>
      'عالج العناصر المحدّدة أعلاه لإتمام الطلب';

  @override
  String ordersReorderSomeUnavailable(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count عنصر لم يعد متاحًا وتم استبعاده',
      many: '$count عنصرًا لم يعد متاحًا وتم استبعاده',
      few: '$count عناصر لم تعد متاحة وتم استبعادها',
      two: 'عنصران لم يعودا متاحين وتم استبعادهما',
      one: 'عنصر واحد لم يعد متاحًا وتم استبعاده',
    );
    return '$_temp0';
  }

  @override
  String get snapTooManyRequests =>
      'عمليات بحث متتالية كثيرة جدًا. انتظر دقيقة وحاول مرة أخرى.';

  @override
  String get snapUnavailableTitle => 'البحث بالصور غير متاح';

  @override
  String get snapUnavailableBody => 'اكتب ما تبحث عنه بدلًا من ذلك.';

  @override
  String get snapSearchByName => 'ابحث بالاسم';

  @override
  String get foodSearchDishes => 'الأطباق';

  @override
  String engCouponCopied(String code) {
    return 'تم نسخ الرمز $code — سيُملأ تلقائيًا عند إتمام طلبك القادم';
  }

  @override
  String get engCouponEnded => 'انتهى';

  @override
  String get engCouponExpired => 'منتهي الصلاحية';

  @override
  String engCouponExpires(String date) {
    return 'صالح حتى $date';
  }

  @override
  String engCouponMaxDiscount(String amount) {
    return 'خصم حتى $amount';
  }

  @override
  String engCouponMinSpend(String amount) {
    return 'الحد الأدنى للطلب $amount';
  }

  @override
  String get engCouponReferral => 'مكافأة الدعوة';

  @override
  String get engCouponUse => 'استخدام';

  @override
  String get engCouponUsed => 'مُستخدَم';

  @override
  String get engCouponsEmptyBody =>
      'تظهر هنا الكوبونات التي تكسبها بدعوة أصدقائك، أو التي نرسلها لك.';

  @override
  String get engCouponsEmptyTitle => 'لا توجد كوبونات بعد';

  @override
  String get engCouponsTitle => 'كوبوناتي';

  @override
  String get engFavouriteAdd => 'إضافة إلى المفضلة';

  @override
  String get engFavouriteFailed =>
      'تعذّر تحديث المفضلة. يرجى المحاولة مرة أخرى.';

  @override
  String get engFavouriteRemove => 'إزالة من المفضلة';

  @override
  String get engFavouriteSignIn => 'سجّل الدخول لحفظ المفضلة';

  @override
  String get engFavourites => 'المفضلة';

  @override
  String get engFavouritesEmptyItemsBody =>
      'اضغط على أيقونة القلب في أي منتج لتجده هنا لاحقًا.';

  @override
  String get engFavouritesEmptyItemsTitle => 'لا توجد عناصر محفوظة بعد';

  @override
  String get engFavouritesEmptyStoresBody =>
      'اضغط على أيقونة القلب في أي متجر أو مطعم لإبقائه قريبًا منك.';

  @override
  String get engFavouritesEmptyStoresTitle => 'لا توجد متاجر محفوظة بعد';

  @override
  String get engFavouritesItems => 'العناصر';

  @override
  String get engFavouritesStores => 'المتاجر';

  @override
  String get engPromoSaveFailed =>
      'تعذّر حفظ إعداد العروض الترويجية. يرجى المحاولة مرة أخرى.';

  @override
  String engPromotionShareText(String name, String url) {
    return 'اطّلع على هذا العرض: $name\n$url';
  }

  @override
  String get engReferralApplied =>
      'تم تطبيق الرمز! ستصلك مكافأتك بعد تسليم طلبك الأول.';

  @override
  String get engReferralCodeHint => 'رمز دعوة صديقك';

  @override
  String get engReferralEarned => 'مكتسب';

  @override
  String get engReferralFieldLabel => 'رمز الدعوة (اختياري)';

  @override
  String get engReferralHaveCode => 'هل لديك رمز من صديق؟';

  @override
  String engReferralHeadlineReward(String reward) {
    return 'اكسب $reward عن كل صديق يُسلَّم طلبه الأول.';
  }

  @override
  String get engReferralInvited => 'الأصدقاء المنضمّون';

  @override
  String engReferralMinOrder(String amount) {
    return 'يجب ألا يقل طلبهم الأول عن $amount.';
  }

  @override
  String get engReferralNothing => 'لا شيء';

  @override
  String get engReferralPaused => 'مكافآت الدعوة متوقفة حاليًا.';

  @override
  String get engReferralRedeemedClosed =>
      'رمز الدعوة الذي أدخلته لا يمكنه الحصول على مكافأة.';

  @override
  String get engReferralRedeemedPending =>
      'أدخلت رمز صديق — ستصلك مكافأتك بعد تسليم طلبك الأول.';

  @override
  String get engReferralRedeemedRewarded =>
      'حصلت على مكافأة الدعوة. شكرًا لانضمامك!';

  @override
  String get engReferralRewarded => 'تمت المكافأة';

  @override
  String engReferralShareWithLink(String app, String code, String url) {
    return 'انضم إليّ على $app! استخدم رمزي $code عند التسجيل: $url';
  }

  @override
  String engReferralShareWithReward(
      String app, String code, String reward, String url) {
    return 'انضم إليّ على $app واحصل على $reward! استخدم رمزي $code عند التسجيل: $url';
  }

  @override
  String get engReferralStep3NoRewards =>
      'تُضاف أي مكافآت دعوة متاحة في منطقتك بمجرد تسليم طلبهم الأول.';

  @override
  String engReferralStep3Rewards(String referrer, String referred) {
    return 'عند تسليم طلبهم الأول ودفعه، تحصل على $referrer ويحصلون على $referred.';
  }

  @override
  String get engReportBody => 'أخبرنا بالمشكلة. يراجع فريقنا كل بلاغ.';

  @override
  String get engReportFake => 'مزيّف أو مضلِّل';

  @override
  String get engReportIrrelevant => 'لا علاقة له بهذا المنتج أو المتجر';

  @override
  String get engReportNoteHint => 'أضف تفاصيل (اختياري)';

  @override
  String get engReportOffensive => 'مسيء أو مهين';

  @override
  String get engReportOther => 'شيء آخر';

  @override
  String get engReportPersonalInfo => 'يشارك معلومات شخصية';

  @override
  String get engReportSend => 'إرسال البلاغ';

  @override
  String get engReportSignIn => 'سجّل الدخول للإبلاغ عن تقييم';

  @override
  String get engReportSpam => 'رسائل مزعجة أو إعلانات';

  @override
  String get engReportThanks => 'شكرًا — سيطّلع فريقنا على الأمر.';

  @override
  String get engReportTitle => 'الإبلاغ عن التقييم';

  @override
  String get engReviewAnonymous => 'عميل';

  @override
  String engReviewCount(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count تقييم',
      many: '$count تقييمًا',
      few: '$count تقييمات',
      two: 'تقييمان',
      one: 'تقييم واحد',
      zero: 'لا توجد تقييمات',
    );
    return '$_temp0';
  }

  @override
  String get engReviewMore => 'المزيد';

  @override
  String engReviewPhoto(int index, int count) {
    return 'الصورة $index من $count';
  }

  @override
  String get engReviewReport => 'إبلاغ';

  @override
  String get engReviewReported => 'تم الإبلاغ';

  @override
  String get engReviewSellerReply => 'رد من المتجر';

  @override
  String get engReviewSortHighest => 'الأعلى تقييمًا';

  @override
  String get engReviewSortLowest => 'الأدنى تقييمًا';

  @override
  String get engReviewSortNewest => 'الأحدث';

  @override
  String get engReviewSortPhotos => 'بالصور';

  @override
  String engReviewStarsFilter(int stars) {
    return '$stars نجوم';
  }

  @override
  String engReviewStarsShare(int stars, int count) {
    return '$stars نجوم: $count';
  }

  @override
  String get engReviewsEmpty => 'لا توجد تقييمات بعد';

  @override
  String get engReviewsNoneMatch => 'لا توجد تقييمات تطابق هذا الفلتر.';

  @override
  String engReviewsSeeAll(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'عرض كل التقييمات ($count)',
      many: 'عرض $count تقييمًا',
      few: 'عرض $count تقييمات',
      two: 'عرض التقييمين',
      one: 'عرض تقييم واحد',
    );
    return '$_temp0';
  }

  @override
  String get engReviewsTitle => 'التقييمات والمراجعات';

  @override
  String get consultCancelBooking => 'إلغاء الحجز';

  @override
  String get consultDoctorNotes => 'ملاحظات الطبيب';

  @override
  String get consultListEmptyBody => 'احجز محادثة مع طبيب موثّق وستظهر هنا.';

  @override
  String get consultListEmptyTitle => 'لا توجد استشارات بعد';

  @override
  String get consultListLoadError =>
      'تعذّر تحميل استشاراتك. تحقّق من اتصالك وحاول مرة أخرى.';

  @override
  String get consultListTitle => 'استشاراتي';

  @override
  String get consultOpenChat => 'فتح المحادثة';

  @override
  String consultPayNow(String fee) {
    return 'ادفع الآن · $fee';
  }

  @override
  String get consultPaymentProcessing =>
      'لا تزال عملية الدفع قيد المعالجة. ستُفتح استشارتك فور تأكيدها.';

  @override
  String get consultStatusCancelled => 'ملغاة';

  @override
  String get consultStatusCompleted => 'مكتملة';

  @override
  String get consultStatusInProgress => 'جارية';

  @override
  String get consultStatusPaid => 'مدفوعة';

  @override
  String get consultStatusPending => 'بانتظار الدفع';

  @override
  String doctorNoResults(String query) {
    return 'لا يوجد أطباء مطابقون لـ «$query».';
  }

  @override
  String get doctorSearchHint => 'ابحث عن الأطباء أو التخصصات';

  @override
  String get labAwaitingPayment => 'بانتظار الدفع';

  @override
  String get labBookingDetailTitle => 'حجز التحليل';

  @override
  String get labBookingsEmptyBody =>
      'احجز تحليلاً وسيأتي فني مختبر لأخذ العينة من منزلك.';

  @override
  String get labBookingsEmptyTitle => 'لا توجد حجوزات تحاليل بعد';

  @override
  String get labBookingsLoadError =>
      'تعذّر تحميل حجوزات تحاليلك. تحقّق من اتصالك وحاول مرة أخرى.';

  @override
  String get labBookingsTitle => 'حجوزات تحاليلي';

  @override
  String get labCancelBooking => 'إلغاء الحجز';

  @override
  String get labCancelConfirm => 'إلغاء هذا الحجز؟ سيُسترد أي مبلغ مدفوع.';

  @override
  String get labCancelReason => 'السبب';

  @override
  String get labCancelled => 'تم إلغاء الحجز.';

  @override
  String get labChangeCutoff =>
      'يمكن تغيير الحجوزات أو إلغاؤها حتى ساعتين قبل الزيارة.';

  @override
  String get labInstructions => 'التعليمات';

  @override
  String get labInstructionsHint =>
      'مثال: رمز البوابة، صائم منذ الساعة 8 مساءً';

  @override
  String get labInstructionsLabel => 'تعليمات للزيارة (اختياري)';

  @override
  String get labNoSlots =>
      'لا توجد مواعيد جمع عينات متاحة في الأيام القليلة القادمة.';

  @override
  String get labPaid => 'تم تأكيد الدفع. حجزك مؤكّد.';

  @override
  String labPayWith(String method) {
    return 'ادفع عبر $method';
  }

  @override
  String get labReschedule => 'تغيير الوقت';

  @override
  String labRescheduled(String slot) {
    return 'تم نقل الحجز إلى $slot.';
  }

  @override
  String get labSlotFull => 'مكتمل';

  @override
  String get labSlotsLoadError => 'تعذّر تحميل المواعيد المتاحة.';

  @override
  String get labTests => 'التحاليل';

  @override
  String labTimezoneNote(String zone) {
    return 'الأوقات بالتوقيت المحلي للمختبر ($zone).';
  }

  @override
  String get payCheckAgain => 'التحقّق مرة أخرى';

  @override
  String get payCheckFailed =>
      'تعذّر التحقّق من الدفع. يرجى المحاولة مرة أخرى.';

  @override
  String get payCheckLater => 'سأتحقق لاحقًا';

  @override
  String get payProcessingBody =>
      'لم يؤكّد مزوّد الدفع العملية بعد. لا تدفع مرة أخرى — سنحدّث هذا فور تأكيدها.';

  @override
  String get payProcessingTitle => 'جارٍ معالجة الدفع';

  @override
  String get rxActionFailed => 'حدث خطأ ما. يرجى المحاولة مرة أخرى.';

  @override
  String get rxAnyNearbyBody => 'يرسل أول صيدلية قريبة منك تراجعه عرض السعر.';

  @override
  String get rxAnyNearbyPharmacy => 'أي صيدلية قريبة';

  @override
  String get rxAwaitingQuote => 'الصيدلية تجهّز عرض سعرك.';

  @override
  String get rxCheckoutAdd => 'إضافة';

  @override
  String get rxCheckoutAddPhotos => 'أو أضف صورًا لوصفة طبية جديدة';

  @override
  String get rxCheckoutNeeded =>
      'تحتاج بعض العناصر إلى وصفة طبية. اضغط لإرفاق واحدة.';

  @override
  String get rxCheckoutNeededBody =>
      'اختر وصفة رفعتها من قبل أو أضف صورًا. تتحقق الصيدلية منها قبل تجهيز طلبك.';

  @override
  String get rxCheckoutPickerEmpty =>
      'لا توجد وصفات يمكنك استخدامها بعد — أضف صورًا أدناه.';

  @override
  String get rxCheckoutPickerTitle => 'إرفاق وصفة طبية';

  @override
  String rxCheckoutSelected(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'إرفاق $count وصفة',
      many: 'إرفاق $count وصفة',
      few: 'إرفاق $count وصفات',
      two: 'إرفاق وصفتين',
      one: 'إرفاق وصفة واحدة',
    );
    return '$_temp0';
  }

  @override
  String get rxCheckoutUploadFailed =>
      'تعذّر رفع صور وصفتك الطبية. يرجى المحاولة مرة أخرى.';

  @override
  String get rxHow3BodyQuote =>
      'ترسل الصيدلية عرض سعر من مخزونها — تتم عملية الدفع كأي طلب.';

  @override
  String get rxHow3Title => 'راجع عرض السعر';

  @override
  String get rxLinkedOrders => 'الطلبات';

  @override
  String get rxNotesHint => 'مثال: أحتاج كمية تكفي شهرًا';

  @override
  String get rxNotesLabel => 'ملاحظة للصيدلي (اختياري)';

  @override
  String get rxOpenPage => 'فتح صفحة الوصفة';

  @override
  String get rxPickerAwaitingReview => 'بانتظار المراجعة';

  @override
  String get rxQuoteAccepted => 'لقد طلبت من عرض السعر هذا.';

  @override
  String get rxQuoteCheckout => 'مراجعة وإتمام الطلب';

  @override
  String get rxQuoteCheckoutTitle => 'إتمام طلب عرض السعر';

  @override
  String get rxQuoteDecline => 'رفض عرض السعر';

  @override
  String get rxQuoteDeclineConfirm =>
      'رفض عرض السعر هذا؟ لا يزال بإمكانك استخدام الوصفة لطلبات أخرى.';

  @override
  String get rxQuoteDeclined => 'تم رفض عرض السعر.';

  @override
  String get rxQuoteExpired => 'انتهت صلاحية عرض السعر هذا.';

  @override
  String get rxQuoteFeesNote =>
      'تُضاف رسوم التوصيل والرسوم الأخرى عند إتمام الطلب.';

  @override
  String rxQuoteFrom(String pharmacy) {
    return 'عرض سعر من $pharmacy';
  }

  @override
  String rxQuoteInsteadOf(String name) {
    return 'بدلاً من $name';
  }

  @override
  String get rxQuoteItemsSubtotal => 'المجموع الفرعي للعناصر';

  @override
  String get rxQuoteNotOpen => 'لم يعد عرض السعر هذا مفتوحًا.';

  @override
  String get rxQuoteUnavailable => 'غير متاح';

  @override
  String rxQuoteUnavailableCount(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count عنصر غير متاح',
      many: '$count عنصرًا غير متاح',
      few: '$count عناصر غير متاحة',
      two: 'عنصران غير متاحين',
      one: 'عنصر واحد غير متاح',
    );
    return '$_temp0';
  }

  @override
  String rxQuoteValidUntil(String date) {
    return 'مفتوح حتى $date';
  }

  @override
  String get rxRejectedBody => 'لم يتمكن الصيدلي من قبول هذه الوصفة.';

  @override
  String get rxSendTo => 'إرسال إلى';

  @override
  String get rxStatusApprovedReusable => 'معتمدة';

  @override
  String get rxStatusPendingReview => 'بانتظار المراجعة';

  @override
  String get rxStepApproved => 'معتمدة';

  @override
  String rxStepApprovedUntil(String date) {
    return 'استخدمها للطلبات حتى $date.';
  }

  @override
  String get rxStepQuoteReady => 'عرض السعر جاهز';

  @override
  String get rxStepQuoteReadyBody => 'راجع عرض سعر الصيدلية وأتمّ الطلب.';

  @override
  String get rxStepReview => 'مراجعة الصيدلي';

  @override
  String get rxStepUploaded => 'تم الرفع';

  @override
  String get rxStepUploadedBody => 'لقد استلمنا وصفتك الطبية.';

  @override
  String get rxUploadAgain => 'رفع مرة أخرى';

  @override
  String get rxUsableForOrders => 'يمكنك استخدامها لطلباتك القادمة من الصيدلية';

  @override
  String get rxUsedUp => 'لقد استُخدمت لأقصى عدد مسموح من الطلبات';

  @override
  String rxUsesLeft(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count طلب إضافي',
      many: '$count طلبًا إضافيًا',
      few: '$count طلبات إضافية',
      two: 'طلبان إضافيان',
      one: 'طلب واحد إضافي',
      zero: 'لا طلبات متبقية',
    );
    return '$_temp0';
  }

  @override
  String rxValidUntil(String date) {
    return 'صالحة حتى $date';
  }

  @override
  String get rxYourFiles => 'وصفتك الطبية';

  @override
  String get trackingRiderAtDoor => 'مندوبك عند الباب';

  @override
  String get trackingRiderAtDoorBody => 'يرجى مقابلته لاستلام طلبك.';

  @override
  String get trackingDeliveryFailed => 'تعذّر إكمال التسليم';

  @override
  String get trackingReturningBody =>
      'تعذّر على مندوبك تسليم الطلب. إنه في طريقه إلى المتجر — سنبقيك على اطلاع.';

  @override
  String trackingReturningReason(String reason) {
    return '$reason. الطلب في طريقه إلى المتجر — سنبقيك على اطلاع.';
  }

  @override
  String get trackingReturnedTitle => 'أُعيد إلى المتجر';

  @override
  String get trackingReturnedBody =>
      'تعذّر تسليم الطلب وأُعيد إلى المتجر. يُسترد أي مبلغ مدفوع وفق سياسة الاسترداد لدينا.';

  @override
  String trackingReturnedReason(String reason) {
    return '$reason. أُعيد الطلب إلى المتجر. يُسترد أي مبلغ مدفوع وفق سياسة الاسترداد لدينا.';
  }

  @override
  String get trackingRxChecking => 'الصيدلية تتحقق من وصفتك الطبية';

  @override
  String get trackingRxCheckingBody =>
      'سيؤكدون طلبك بمجرد الموافقة على الوصفة.';

  @override
  String get trackingRxRejected => 'لم تُقبل الوصفة الطبية';

  @override
  String get trackingRxRejectedBody =>
      'تعذّر على الصيدلية قبول الوصفة الطبية لهذا الطلب.';

  @override
  String get ordersDeliveryFailed => 'فشل التسليم · في طريقه إلى المتجر';

  @override
  String get parcelMyParcels => 'طرودي';

  @override
  String get parcelHistoryTitle => 'طرودي';

  @override
  String get parcelHistoryEmptyTitle => 'لا توجد طرود بعد';

  @override
  String get parcelHistoryEmptyBody => 'أرسل شيئًا عبر المدينة وتتبّعه هنا.';

  @override
  String get parcelHistoryLoadFailed => 'تعذّر تحميل طرودك.';

  @override
  String get parcelPayment => 'الدفع';

  @override
  String get parcelPayCashPickup => 'نقدًا عند الاستلام';

  @override
  String get parcelPayCashPickupHint => 'تدفع للمندوب عند استلامه';

  @override
  String get parcelPayCashDropoff => 'الدفع عند التسليم';

  @override
  String get parcelPayCashDropoffHint => 'يدفع المستلم للمندوب عند الباب';

  @override
  String get parcelPayWallet => 'المحفظة';

  @override
  String get parcelPayWalletHint => 'يُدفع الآن من رصيد محفظتك';

  @override
  String get parcelPayCard => 'البطاقة';

  @override
  String get parcelPayCardHint => 'ادفع الآن — سنجد مندوبًا بمجرد الدفع';

  @override
  String get parcelReceiver => 'المستلم';

  @override
  String get parcelReceiverAdd => 'أضف اسم المستلم ورقم هاتفه';

  @override
  String get parcelReceiverName => 'اسم المستلم';

  @override
  String get parcelReceiverPhone => 'رقم هاتف المستلم';

  @override
  String get parcelReceiverPhoneRequired =>
      'أضف رقم هاتف المستلم — فهو من يدفع للمندوب';

  @override
  String get parcelReceiverSave => 'حفظ';

  @override
  String get parcelStatusAwaitingPayment => 'بانتظار دفعك';

  @override
  String get parcelAwaitingPaymentBody =>
      'ادفع لإرسال طردك؛ سنجد مندوبًا بمجرد الدفع.';

  @override
  String get parcelPayNow => 'ادفع الآن';

  @override
  String get parcelPaymentFailed =>
      'لم تكتمل عملية الدفع. حاول مرة أخرى أو اختر طريقة دفع أخرى.';

  @override
  String get parcelStatusReturned => 'أُعيد طردك إلى عنوان الاستلام';

  @override
  String get parcelReturningTitle => 'طردك في طريقه للعودة';

  @override
  String get parcelReturningBody =>
      'تعذّر على المندوب تسليمه وهو يعيده إلى عنوان الاستلام.';

  @override
  String parcelFailedReason(String reason) {
    return 'فشل التسليم: $reason';
  }

  @override
  String get parcelCourierAtDoor => 'المندوب عند عنوان التسليم';

  @override
  String get parcelCancel => 'إلغاء الطلب';

  @override
  String get parcelCancelConfirmTitle => 'إلغاء هذا الطرد؟';

  @override
  String get parcelCancelConfirmBody =>
      'لن يستلمه المندوب. سيُسترد أي مبلغ دفعته.';

  @override
  String get parcelCancelKeep => 'الاحتفاظ به';

  @override
  String get parcelCancelled => 'تم إلغاء طلب الطرد.';

  @override
  String get parcelCancelFailed => 'تعذّر إلغاء الطلب. حاول مرة أخرى.';

  @override
  String get parcelCallCourier => 'اتصل بالمندوب';

  @override
  String get parcelStepRequested => 'تم الطلب';

  @override
  String get parcelStepAssigned => 'تم تعيين مندوب';

  @override
  String get parcelStepPickedUp => 'تم الاستلام';

  @override
  String get parcelStepDelivered => 'تم التسليم';

  @override
  String parcelRefunded(String amount) {
    return 'تم استرداد $amount.';
  }

  @override
  String get parcelGetHelp => 'الحصول على مساعدة';

  @override
  String get supportTicketsTitle => 'طلبات الدعم الخاصة بي';

  @override
  String get supportNewTicket => 'طلب جديد';

  @override
  String get supportTicketsEmptyTitle => 'لا توجد طلبات دعم بعد';

  @override
  String get supportTicketsEmptyBody =>
      'اسألنا عن طلب أو طرد أو عملية دفع أو حسابك — نرد هنا مباشرة.';

  @override
  String get supportLoadFailed =>
      'تعذّر تحميل هذا. تحقّق من اتصالك وحاول مرة أخرى.';

  @override
  String get supportNewTitle => 'التواصل مع الدعم';

  @override
  String get supportWhatAbout => 'ما الموضوع؟';

  @override
  String get supportMessageLabel => 'صف المشكلة';

  @override
  String get supportMessageHint => 'أخبرنا بما حدث. الصور تساعد.';

  @override
  String get supportAddPhoto => 'إضافة صورة';

  @override
  String get supportRemovePhoto => 'إزالة الصورة';

  @override
  String get supportSend => 'إرسال';

  @override
  String get supportSendRequest => 'إرسال الطلب';

  @override
  String get supportMessageTooShort => 'يرجى كتابة المزيد لنتمكن من المساعدة.';

  @override
  String get supportChooseCategory => 'اختر موضوع طلبك.';

  @override
  String get supportPhotoFailed => 'تعذّر رفع الصورة. أزِلها أو حاول مرة أخرى.';

  @override
  String get supportSendFailed => 'تعذّر إرسال ذلك. حاول مرة أخرى.';

  @override
  String supportAboutOrder(String number) {
    return 'بخصوص الطلب $number';
  }

  @override
  String supportAboutParcel(String number) {
    return 'بخصوص الطرد $number';
  }

  @override
  String get supportReplyHint => 'اكتب ردًا…';

  @override
  String get supportClose => 'إغلاق';

  @override
  String get supportReopen => 'إعادة الفتح';

  @override
  String get supportClosedNote =>
      'هذا الطلب مغلق. أعد فتحه إذا كنت لا تزال بحاجة إلى مساعدة.';

  @override
  String get supportCloseConfirm =>
      'إغلاق هذا الطلب؟ يمكنك إعادة فتحه لاحقًا إذا كنت لا تزال بحاجة إلى مساعدة.';

  @override
  String get supportYou => 'أنت';

  @override
  String get supportAgent => 'الدعم';

  @override
  String get supportStatusOpen => 'بانتظار رد الدعم';

  @override
  String get supportStatusPending => 'رد الدعم';

  @override
  String get supportStatusResolved => 'تم الحل';

  @override
  String get supportStatusClosed => 'مغلق';

  @override
  String supportMaxPhotos(int count) {
    return 'يمكنك إضافة حتى $count صور.';
  }

  @override
  String get helpWriteToUs => 'راسلنا';

  @override
  String get helpWriteToUsBody => 'أرسل طلبًا مع صور؛ نرد داخل التطبيق.';

  @override
  String get helpMyTickets => 'طلبات الدعم الخاصة بي';

  @override
  String get helpMyTicketsBody => 'طلباتك وردودنا';

  @override
  String helpUnreadReplies(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count رد جديد من الدعم',
      many: '$count ردًا جديدًا من الدعم',
      few: '$count ردود جديدة من الدعم',
      two: 'ردان جديدان من الدعم',
      one: 'رد جديد واحد من الدعم',
    );
    return '$_temp0';
  }

  @override
  String checkoutTaxIncluded(String tax) {
    return 'يشمل $tax';
  }

  @override
  String get navOrders => 'الطلبات';

  @override
  String get errorRequestTimeout =>
      'هذا يستغرق وقتًا طويلاً. تحقّق من اتصالك وحاول مرة أخرى.';

  @override
  String get errorWriteTimeout =>
      'لم يستجب الخادم في الوقت المحدد. تحقّق من اتصالك. إذا كنت تقدّم طلبًا أو تدفع، تحقّق من طلباتي قبل المحاولة مرة أخرى.';

  @override
  String paymentWalletConverted(String amount) {
    return '≈ $amount من محفظتك';
  }

  @override
  String get paymentWalletOtherCurrency =>
      'محفظتك بعملة أخرى ولا يمكنها دفع ثمن هذا الطلب.';

  @override
  String get checkoutRiderNoteTitle => 'ملاحظة للمندوب';

  @override
  String get checkoutRiderNoteHint =>
      'رمز البوابة، علامة مميزة، أين تترك الطلب (اختياري)';

  @override
  String get paymentApplePay => 'Apple Pay';

  @override
  String get paymentGooglePay => 'Google Pay';

  @override
  String paymentPaidFromWallet(String amount) {
    return 'تم الدفع من المحفظة: $amount';
  }

  @override
  String paymentPaidFromWalletConverted(
      String amount, String total, String rate) {
    return 'تم الدفع من المحفظة: $amount (≈ $total بسعر $rate)';
  }

  @override
  String walletConvertedFrom(String amount) {
    return '$amount تم تحويلها';
  }

  @override
  String get patientEditTitle => 'تعديل فرد من العائلة';

  @override
  String get patientSave => 'حفظ';

  @override
  String get patientRemove => 'إزالة من العائلة';

  @override
  String get patientSaveFailed =>
      'تعذّر حفظ هذا التغيير. يُرجى المحاولة مرة أخرى.';

  @override
  String rxCheckoutLimits(int prescriptions, int files) {
    return 'بحد أقصى $prescriptions وصفات و$files صور أو ملفات لكل طلب.';
  }

  @override
  String labPackageTestCount(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count تحليل',
      many: '$count تحليلًا',
      few: '$count تحاليل',
      two: 'تحليلان',
      one: 'تحليل واحد',
    );
    return '$_temp0';
  }

  @override
  String labPackageSave(String amount) {
    return 'وفّر $amount';
  }

  @override
  String labPackageSeparately(String amount) {
    return '$amount إذا تم الحجز منفصلاً';
  }

  @override
  String labPackageOverlap(String package) {
    return 'تشترك هذه الباقة في تحاليل مع $package. أزل تلك أولاً.';
  }

  @override
  String labIncludedIn(String package) {
    return 'مُدرَج ضمن $package';
  }

  @override
  String get labIncludedTests => 'التحاليل المُدرَجة';

  @override
  String get settingsPushBlockedBySystem =>
      'مغلقة من إعدادات هاتفك. اضغط لفتحها.';

  @override
  String get cardOfficialBadge => 'رسمي';

  @override
  String cardOnlyLeft(int count) {
    return 'بقي $count فقط';
  }

  @override
  String get foodBestsellers => 'الأكثر مبيعًا';

  @override
  String get foodMenuIndexTitle => 'القائمة';

  @override
  String get foodMenuIndexOpen => 'تصفح أقسام القائمة';

  @override
  String get guestSignInTitle => 'سجّل الدخول لتجربة كاملة';

  @override
  String get guestSignInBody =>
      'تابع طلباتك واحفظ عناوينك ومفضلاتك واستخدم محفظتك.';

  @override
  String get guestSignInButton => 'تسجيل الدخول أو إنشاء حساب';

  @override
  String get guestOrdersTitle => 'طلباتك تظهر هنا';

  @override
  String get guestOrdersBody =>
      'سجّل الدخول لتطلب وتتابع طلباتك مباشرة وتعيد الطلب بنقرة.';

  @override
  String get guestHaveAccount => 'تسجيل الدخول';

  @override
  String get checkoutInstructionsTitle => 'تعليمات التوصيل';

  @override
  String get checkoutInstructionLeaveAtDoor => 'اتركه عند الباب';

  @override
  String get checkoutInstructionNoDoorbell => 'لا تقرع الجرس';

  @override
  String get checkoutInstructionCallOnArrival => 'اتصل عند الوصول';

  @override
  String get checkoutInstructionLeaveWithSecurity => 'اتركه لدى الأمن';

  @override
  String get checkoutSummaryTitle => 'ملخص الدفع';

  @override
  String checkoutYouSave(String amount) {
    return 'توفّر $amount في هذا الطلب';
  }

  @override
  String checkoutSavedTab(String amount) {
    return 'وفّرت $amount!';
  }

  @override
  String get ordersRatePrompt => 'كم تقيّمه؟';

  @override
  String ordersRateStars(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'تقييم بـ$count نجمة',
      few: 'تقييم بـ$count نجوم',
      two: 'تقييم بنجمتين',
      one: 'تقييم بنجمة واحدة',
    );
    return '$_temp0';
  }

  @override
  String get trackingRateHero => 'كيف كان طلبك؟';

  @override
  String get trackingCopyNumber => 'نسخ رقم الطلب';

  @override
  String get foodMinOrder => 'الحد الأدنى للطلب';

  @override
  String foodAddMoreToOrder(String amount) {
    return 'أضف $amount لإتمام طلبك';
  }

  @override
  String get cartViewBasket => 'عرض السلة';

  @override
  String cartBelowMinimum(String amount, String store) {
    return 'أضف $amount للوصول إلى الحد الأدنى للطلب من $store';
  }

  @override
  String get storeSortTitle => 'ترتيب';

  @override
  String get storeSortRecommended => 'المقترح';

  @override
  String get storeSortRating => 'الأعلى تقييمًا';

  @override
  String get storeSortEta => 'الأسرع توصيلًا';

  @override
  String get storeSortDistance => 'الأقرب';

  @override
  String get storeSortNewest => 'الأحدث';

  @override
  String get storeSortPopular => 'الأكثر شعبية';

  @override
  String get storeCuisines => 'المطابخ';

  @override
  String get storeListView => 'عرض القائمة';

  @override
  String get storeGridView => 'عرض الشبكة';

  @override
  String get productShowMore => 'المزيد';

  @override
  String get productOffersTitle => 'العروض';

  @override
  String productOfferCode(String code) {
    return 'الرمز: $code';
  }

  @override
  String get productDeliveryTitle => 'التوصيل';

  @override
  String productArrivesIn(String eta) {
    return 'يصل خلال $eta';
  }

  @override
  String productArrivesInFrom(String eta, String store) {
    return 'يصل خلال $eta من $store';
  }

  @override
  String productOrderWithin(int minutes) {
    return 'اطلب خلال $minutes دقيقة — المتجر يغلق قريبًا';
  }

  @override
  String get searchFilterSearchHint => 'ابحث في الفلاتر';

  @override
  String get searchFilterNoMatch => 'لا توجد فلاتر مطابقة';

  @override
  String get searchRating => 'التقييم';

  @override
  String searchRatingAtLeast(String rating) {
    return '$rating+';
  }

  @override
  String get searchDealsDelivery => 'العروض والتوصيل';

  @override
  String get searchOnSale => 'عليه خصم';

  @override
  String get searchCategory => 'الفئة';

  @override
  String get searchStore => 'المتجر';

  @override
  String get searchSortPriceLow => 'السعر: من الأقل إلى الأعلى';

  @override
  String get searchSortPriceHigh => 'السعر: من الأعلى إلى الأقل';

  @override
  String searchPriceRange(String min, String max) {
    return 'الأسعار هنا من $min إلى $max';
  }

  @override
  String get checkoutFarFromAddress => 'يبدو أنك بعيد عن هذا العنوان';

  @override
  String get checkoutReceiverTitle => 'بيانات المستلم';

  @override
  String get checkoutChangeReceiver => 'تغيير المستلم';

  @override
  String get checkoutReceiverName => 'اسم المستلم';

  @override
  String get checkoutReceiverPhone => 'هاتف المستلم';

  @override
  String get checkoutUseMyDetails => 'استخدم بياناتي';

  @override
  String get checkoutReceiverMissing => 'أضف اسم المستلم ورقم هاتفه';

  @override
  String get navOffers => 'العروض';

  @override
  String get offersSearchHint => 'ابحث عن العروض';

  @override
  String get offersEmptyTitle => 'لا توجد عروض حاليًا';

  @override
  String get offersEmptyBody =>
      'ستظهر هنا الكوبونات والعروض الجديدة القريبة منك. عُد قريبًا.';

  @override
  String get searchPriceDrop => 'أقل سعر خلال 30 يومًا';

  @override
  String get searchSortPopular => 'الأكثر مبيعًا';

  @override
  String get productLowestIn30Days => 'أقل سعر خلال 30 يومًا';

  @override
  String get productSpecsTitle => 'المواصفات';

  @override
  String productSpecsShowAll(int count) {
    return 'عرض الكل ($count)';
  }

  @override
  String get productSpecsShowLess => 'عرض أقل';

  @override
  String get productBestSeller => 'الأكثر مبيعًا';

  @override
  String get checkoutUpsellApply => 'تطبيق';

  @override
  String get checkoutDeliveryTimeTitle => 'وقت التوصيل';

  @override
  String get checkoutDeliverNow => 'في أسرع وقت';

  @override
  String get checkoutDeliverNowClosed => 'المتجر مغلق الآن';

  @override
  String checkoutDeliverNowEta(int minutes) {
    return 'حوالي $minutes دقيقة';
  }

  @override
  String get checkoutSchedule => 'جدولة';

  @override
  String get checkoutSchedulePick => 'اختر وقت التوصيل';

  @override
  String get checkoutScheduleTitle => 'اختر وقت التوصيل';

  @override
  String ordersScheduledFor(String slot) {
    return 'مجدول · $slot';
  }

  @override
  String get hoursScheduleNote =>
      'يمكنك الطلب الآن واختيار وقت توصيل بعد فتحه.';

  @override
  String get adTag => 'إعلان';

  @override
  String get screenMinSpend => 'الحد الأدنى';

  @override
  String get screenExpiresLabel => 'ينتهي';

  @override
  String cartStoresSeparate(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count متجرًا',
      few: '$count متاجر',
      two: 'متجران',
      one: 'متجر واحد',
    );
    return '$_temp0 · كل متجر يوصل بشكل منفصل';
  }

  @override
  String get cartClearAll => 'مسح الكل';

  @override
  String get cartClearAllTitle => 'مسح كل السلال؟';

  @override
  String get cartClearAllBody => 'ستتم إزالة كل المنتجات من كل السلال.';

  @override
  String get cartRemoveCart => 'إزالة هذه السلة';

  @override
  String get cartOptions => 'خيارات السلة';

  @override
  String get cartAddItems => 'أضف منتجات';

  @override
  String cartMinOrderRemaining(String amount, String minimum) {
    return 'أضف $amount للوصول إلى الحد الأدنى $minimum';
  }

  @override
  String get cartScheduleLater => 'جدولة لوقت لاحق';

  @override
  String get checkoutPayWith => 'الدفع عبر';

  @override
  String get checkoutReceiver => 'المستلم';

  @override
  String get checkoutAddNote => 'أضف ملاحظة';

  @override
  String get checkoutNoteAdded => 'تمت إضافة ملاحظة';

  @override
  String get checkoutVouchers => 'القسائم';

  @override
  String get checkoutAddCode => 'أضف رمزًا';

  @override
  String get checkoutVoucherApplied => 'مطبّق';

  @override
  String get checkoutBestOffer => 'أفضل عرض';

  @override
  String get checkoutYouSaveLabel => 'توفّر';

  @override
  String get checkoutTotalSavings => 'إجمالي التوفير';

  @override
  String get checkoutOrderTotal => 'إجمالي الطلب';

  @override
  String get checkoutTipDockTitle => 'أسعِد مندوبك اليوم';

  @override
  String get checkoutTipDockBody => 'تذهب الإكرامية كاملةً إلى مندوبك.';

  @override
  String get checkoutHideTips => 'إخفاء الإكرامية';

  @override
  String get checkoutPayWithApplePay => 'الدفع عبر Apple Pay';

  @override
  String get checkoutPayWithGooglePay => 'الدفع عبر Google Pay';

  @override
  String get checkoutTipCustom => 'مبلغ آخر';

  @override
  String get checkoutAddVoucher => 'أضف قسيمة';

  @override
  String get checkoutVoucherHint => 'أدخل رمزًا أو اختر عرضًا';

  @override
  String checkoutYouSaveAmount(String amount) {
    return 'توفّر $amount';
  }

  @override
  String get addressLabelCurrent => 'الموقع الحالي';

  @override
  String get homeAddressOutOfArea => 'خارج منطقة التوصيل';

  @override
  String get homeAddressAddPin => 'أضف دبوسًا للتوصيل هنا';

  @override
  String get homeAddressDeliveringHere => 'التوصيل هنا';

  @override
  String get homeAddressEdit => 'تعديل العنوان';

  @override
  String get addressBuildingLabel => 'المبنى / البرج (اختياري)';

  @override
  String get addressBuildingHint => 'برج النور';

  @override
  String get addressFloorLabel => 'الطابق';

  @override
  String get addressFlatLabel => 'الشقة / الوحدة';

  @override
  String get addressMoreDetailsLabel => 'تفاصيل الشارع (اختياري)';

  @override
  String get addressPinTitle => 'حدد دبوس التوصيل';

  @override
  String get addressPinAdjust => 'اضبط الدبوس على الخريطة';

  @override
  String get addressPinSet => 'حدد الدبوس على الخريطة';

  @override
  String get addressPinHelp => 'يذهب المندوب إلى الدبوس بالضبط';

  @override
  String get addressPinConfirm => 'تأكيد الموقع';

  @override
  String get addressStreetDetailsHint => 'بالقرب من المسجد، البوابة 2';

  @override
  String get walletBalanceHint => 'يُستخدم عند الدفع عندما تختار المحفظة';

  @override
  String get walletBalanceEmptyHint => 'أضف المال مرة وادفع بلمسة واحدة';

  @override
  String get walletInviteHint => 'تصل المكافآت إلى هذه المحفظة';

  @override
  String get walletFilterAll => 'الكل';

  @override
  String get walletFilterIn => 'وارد';

  @override
  String get walletFilterOut => 'صادر';

  @override
  String get walletFilterEmpty => 'لا شيء هنا بعد';

  @override
  String get walletBalanceAfterHint => 'الرصيد بعد كل عملية';

  @override
  String get walletHowTitle => 'كيف تمتلئ محفظتك';

  @override
  String get walletHowTopUp => 'اشحن';

  @override
  String get walletHowTopUpBody => 'بأي وسيلة دفع لديك، في أي وقت';

  @override
  String get walletHowRefunds => 'المبالغ المستردة تعود هنا';

  @override
  String get walletHowRefundsBody => 'للمنتجات الناقصة والطلبات الملغاة';

  @override
  String get walletHowInvites => 'مكافآت الدعوات';

  @override
  String get walletHowInvitesBody => 'من الأصدقاء الذين ينضمون برمزك';

  @override
  String walletBalanceShort(String amount) {
    return 'الرصيد $amount';
  }

  @override
  String get walletAmountLabel => 'المبلغ';

  @override
  String walletTopUpRange(String min, String max) {
    return 'الحد الأدنى $min · الأقصى $max لكل شحن';
  }

  @override
  String get walletNewBalance => 'الرصيد الجديد';

  @override
  String get locationSetupPinHint => 'حرّك الخريطة لتضع الدبوس على بابك.';

  @override
  String get locationSetupStreetHint => 'ابحث عن شارع أو منطقة أو مبنى';

  @override
  String get locationSetupDeliverHere => 'نوصّل إلى هنا';

  @override
  String get locationSetupNotHereTitle => 'لا نوصّل إلى هنا بعد';

  @override
  String get locationSetupNotHereBody => 'حرّك الدبوس إلى المنطقة المظللة.';

  @override
  String locationSetupGoToZone(String zone) {
    return 'انتقل إلى $zone';
  }

  @override
  String get locationSetupWhereWeDeliver => 'أين نوصّل';

  @override
  String get locationSetupCurrentShort => 'الموقع الحالي';

  @override
  String get locationSetupCurrentHint => 'الأدق للمندوبين';

  @override
  String locationSetupSignInLine(String signIn) {
    return 'لديك حساب؟ $signIn لعناوينك المحفوظة';
  }

  @override
  String get locationSetupUseSaved => 'اختر عنوانًا محفوظًا';

  @override
  String get locationSetupResults => 'النتائج';

  @override
  String get checkoutDelivery => 'التوصيل';

  @override
  String get checkoutPickup => 'استلام';

  @override
  String get checkoutPickupFrom => 'الاستلام من المتجر';

  @override
  String get checkoutPickupNoFee =>
      'بدون رسوم توصيل. سنخبرك عندما يكون جاهزًا.';

  @override
  String get checkoutPickupDirections => 'الاتجاهات';

  @override
  String get checkoutPickupTimeTitle => 'موعد الاستلام';

  @override
  String get trackingReadyToCollect => 'جاهز للاستلام';

  @override
  String get trackingCollectFrom => 'ستستلمه من';

  @override
  String trackingShowOrderNumber(String number) {
    return 'أظهر الطلب $number عند الكاشير';
  }

  @override
  String get walletPayInStore => 'الدفع في المتجر';

  @override
  String get walletPayInStoreHint =>
      'أظهر رمزًا عند الكاشير في أحد متاجر Taste Tracke';

  @override
  String get walletPayInStoreTitle => 'أظهر هذا عند الكاشير';

  @override
  String get walletPayInStoreBody =>
      'يمسحه الكاشير ليضيف المشتريات إلى حسابك ويخصمها من محفظتك. يعمل مرة واحدة فقط.';

  @override
  String walletPayInStoreExpires(String time) {
    return 'رمز جديد خلال $time';
  }

  @override
  String get walletPayInStoreNewCode => 'احصل على رمز جديد';

  @override
  String get loadErrorOfflineTitle => 'أنت غير متصل';

  @override
  String get loadErrorOfflineBody => 'تحقق من اتصالك بالإنترنت وحاول مرة أخرى.';

  @override
  String get loadErrorFailedBody => 'تعذّر تحميل هذا. حاول مرة أخرى بعد قليل.';

  @override
  String get loadErrorInlineTitle => 'تعذّر التحميل';

  @override
  String get loadErrorInlineOfflineBody => 'تحقق من اتصالك.';

  @override
  String get loadErrorInlineFailedBody => 'حاول مرة أخرى.';

  @override
  String get loadErrorMore => 'تعذّر تحميل المزيد';

  @override
  String get storeApplyForCreditTitle => 'Apply for Credit';

  @override
  String get storeApplyForCreditDescription =>
      'Get a credit facility for your business.';

  @override
  String get storeApplyForCreditButton => 'Apply Now';

  @override
  String get creditApplicationSubtitle =>
      'Fill in the details to request a credit facility.';

  @override
  String get creditTypeLabel => 'Credit Type';

  @override
  String get creditTypeB2b => 'Business (B2B)';

  @override
  String get creditTypeB2c => 'Consumer (B2C)';

  @override
  String get creditAmountLabel => 'Requested Amount';

  @override
  String get creditAmountHint => 'Enter credit amount';

  @override
  String get creditAmountRequired => 'Please enter the requested amount.';

  @override
  String get creditAmountInvalid => 'Please enter a valid amount.';

  @override
  String get creditRemarksLabel => 'Remarks (Optional)';

  @override
  String get creditRemarksHint => 'Enter additional remarks';

  @override
  String get creditSubmitButton => 'Submit Application';

  @override
  String get creditApplicationServiceUnavailable =>
      'Credit application service is not connected yet.';

  @override
  String get creditApplicationSubmitFailed =>
      'Unable to submit your application. Please try again.';

  @override
  String get creditApplicationSuccessTitle => 'Request Submitted Successfully!';

  @override
  String get creditApplicationSuccessDescription =>
      'Your credit request has been submitted successfully. Our team will review your application and update you.';

  @override
  String get creditApplicationBackToStore => 'Back to Store';

  @override
  String get creditVendorIdMissing =>
      'Vendor information is missing. Please try again.';

  @override
  String get creditKycTitle => 'KYC Verification';

  @override
  String get creditKycSubtitle =>
      'Complete your identity verification to access credit services.';

  @override
  String get creditKycVendorIdMissing =>
      'Vendor ID is missing. Please open KYC from your vendor account.';

  @override
  String get creditKycDetailsTitle => 'Identity Details';

  @override
  String get creditKycAadhaarNumber => 'Aadhaar Number (Optional)';

  @override
  String get creditKycAadhaarHint => 'Enter your 12-digit Aadhaar number';

  @override
  String get creditKycAadhaarInvalid =>
      'Enter a valid 12-digit Aadhaar number.';

  @override
  String get creditKycPanNumber => 'PAN Number (Optional)';

  @override
  String get creditKycPanHint => 'Example: ABCDE1234F';

  @override
  String get creditKycPanInvalid => 'Enter a valid PAN number.';

  @override
  String get creditKycDocumentsTitle => 'Upload KYC Documents';

  @override
  String get creditKycAadhaarFront => 'Aadhaar Front';

  @override
  String get creditKycAadhaarBack => 'Aadhaar Back';

  @override
  String get creditKycPanCard => 'PAN Card';

  @override
  String get creditKycAdditionalDocument => 'Additional Document';

  @override
  String get creditKycOptional => 'Optional';

  @override
  String get creditKycRequiredLabel => 'Required document';

  @override
  String get creditKycFileRules =>
      'Allowed: JPG, PNG, WEBP and PDF. Maximum 10 MB per file.';

  @override
  String get creditKycChooseFile => 'Upload';

  @override
  String get creditKycChangeFile => 'Change';

  @override
  String get creditKycRemoveFile => 'Remove file';

  @override
  String get creditKycConsent =>
      'I confirm that the information and documents provided are genuine and I consent to their verification.';

  @override
  String get creditKycConsentRequired =>
      'Please accept the KYC verification consent.';

  @override
  String get creditKycRequiredDocuments =>
      'Please upload Aadhaar front, Aadhaar back and PAN card.';

  @override
  String get creditKycFileTooLarge => 'File size must not exceed 10 MB.';

  @override
  String get creditKycFileUnavailable =>
      'Unable to read the selected file. Please select it again.';

  @override
  String get creditKycSubmit => 'Submit KYC';

  @override
  String get creditKycSubmitting => 'Submitting...';

  @override
  String get creditKycSubmitFailed => 'Unable to submit KYC. Please try again.';

  @override
  String get creditKycSubmittedTitle => 'KYC Submitted Successfully';

  @override
  String get creditKycSubmittedBody =>
      'Your documents have been submitted for verification. You can check the status from your account.';

  @override
  String get creditKycOverallStatus => 'Overall Verification Status';

  @override
  String get creditKycStatusSubmitted => 'Submitted';

  @override
  String get creditKycStatusApproved => 'Approved';

  @override
  String get creditKycStatusRejected => 'Rejected';

  @override
  String get creditKycBack => 'Back to Profile';

  @override
  String get creditRequestsTitle => 'Credit Requests';

  @override
  String get creditRequestsSummaryTitle => 'Credit Request Summary';

  @override
  String get creditRequestsVendorsTitle => 'Vendors Applied for Credit';

  @override
  String get creditRequestsTotal => 'Total Requests';

  @override
  String get creditRequestsVendors => 'Vendors';

  @override
  String get creditRequestsRequestedAmount => 'Requested Amount';

  @override
  String get creditRequestsApprovedAmount => 'Approved Amount';

  @override
  String get creditRequestsCount => 'requests';

  @override
  String get creditRequestsStatusFilter => 'Status';

  @override
  String get creditRequestsTypeFilter => 'Credit Type';

  @override
  String get creditRequestsAll => 'All';

  @override
  String get creditRequestsIndividualRequests => 'Individual Requests';

  @override
  String get creditRequestsNoIndividualRequests =>
      'No individual requests available.';

  @override
  String get creditRequestsLoadMore => 'Load More';

  @override
  String get creditRequestsLoadFailed => 'Unable to load credit requests.';

  @override
  String get creditRequestsRetry => 'Retry';

  @override
  String get creditRequestsEmptyTitle => 'No Credit Requests';

  @override
  String get creditRequestsEmptyBody =>
      'Your submitted credit requests will appear here.';

  @override
  String get creditRequestStatusPending => 'Pending';

  @override
  String get creditRequestStatusApproved => 'Approved';

  @override
  String get creditRequestStatusRejected => 'Rejected';

  @override
  String get creditRequestStatusCancelled => 'Cancelled';

  @override
  String get creditRequestDetailTitle => 'Credit Request Details';

  @override
  String get creditRequestDetailLoadFailed => 'Unable to load request details.';

  @override
  String get creditRequestDetailNotFound => 'Credit request details not found.';

  @override
  String creditRequestNumber(String requestId) {
    return 'Credit Request #$requestId';
  }

  @override
  String get creditRequestNumberLabel => 'Request ID';

  @override
  String get creditRequestVendorDetails => 'Vendor Details';

  @override
  String get creditRequestVendorName => 'Vendor Name';

  @override
  String get creditRequestVendorId => 'Vendor ID';

  @override
  String get creditRequestVendorCity => 'Vendor City';

  @override
  String get creditRequestInformation => 'Request Information';

  @override
  String get creditRequestStatus => 'Request Status';

  @override
  String get creditRequestRequestedAt => 'Requested At';

  @override
  String get creditRequestReviewedAt => 'Reviewed At';

  @override
  String get creditRequestRemarks => 'Remarks';

  @override
  String get creditRequestNoRemarks => 'No remarks provided.';

  @override
  String get creditRequestRejectionReason => 'Rejection Reason';

  @override
  String get creditRequestNotApprovedYet => 'Not approved yet';

  @override
  String get creditRequestCancelButton => 'Cancel request';

  @override
  String get creditRequestCancelConfirmTitle => 'Cancel credit request?';

  @override
  String get creditRequestCancelConfirmMessage =>
      'Are you sure you want to cancel this credit request? This action cannot be undone.';

  @override
  String get creditRequestKeepButton => 'Keep request';

  @override
  String get creditRequestCancelSuccess => 'Credit request cancelled.';

  @override
  String get creditRequestCancelFailed =>
      'Unable to cancel credit request. Please try again.';

  @override
  String get creditRequestCancelling => 'Cancelling...';

  @override
  String get creditWalletsTitle => 'Credit Wallets';

  @override
  String get creditWalletsLoadFailed => 'Could not load credit wallets.';

  @override
  String get creditWalletsEmpty => 'No credit wallets found.';

  @override
  String get creditWalletSummaryTitle => 'Credit summary';

  @override
  String get creditWalletTotalApproved => 'Total approved credit';

  @override
  String get creditWalletTotalUsed => 'Total used credit';

  @override
  String get creditWalletTotalAvailable => 'Total available credit';

  @override
  String get creditWalletTotalOutstanding => 'Total outstanding';

  @override
  String get creditWalletApprovedLimit => 'Approved limit';

  @override
  String get creditWalletUsedCredit => 'Used credit';

  @override
  String get creditWalletAvailableBalance => 'Available balance';

  @override
  String get creditWalletOutstandingDues => 'Outstanding dues';

  @override
  String get creditWalletDueDate => 'Due date';

  @override
  String get creditWalletStatusActive => 'Active';

  @override
  String get creditWalletStatusBlocked => 'Blocked';

  @override
  String get creditWalletStatusInactive => 'Inactive';

  @override
  String get creditWalletStatusVerified => 'Verified';

  @override
  String get creditWalletStatusPending => 'Pending';

  @override
  String get creditWalletStatusRejected => 'Rejected';

  @override
  String get creditWalletOverdue => 'Overdue';

  @override
  String get creditWalletDetailTitle => 'Credit wallet details';

  @override
  String get creditWalletDetailFailed =>
      'Could not load credit wallet details.';

  @override
  String get creditWalletDetailNotFound => 'Credit wallet not found.';

  @override
  String get creditWalletInformationTitle => 'Credit information';

  @override
  String get creditWalletVendorId => 'Vendor ID';

  @override
  String get creditWalletVendorSlug => 'Vendor slug';

  @override
  String get creditWalletKycStatus => 'KYC status';

  @override
  String get creditWalletOverdueSince => 'Overdue since';

  @override
  String get creditWalletAccountsTitle => 'Wallet accounts';

  @override
  String get creditWalletType => 'Credit type';

  @override
  String get creditWalletDueDay => 'Due day of month';

  @override
  String get creditWalletValidFrom => 'Valid from';

  @override
  String get creditWalletValidUntil => 'Valid until';

  @override
  String get creditWalletBlockedReason => 'Blocked reason';

  @override
  String get creditWalletOrdersTitle => 'Credit orders';

  @override
  String get creditWalletOrderTotal => 'Order total';

  @override
  String get creditWalletPaymentHistoryTitle => 'Payment history';

  @override
  String get creditWalletTransactionsTitle => 'Transactions';

  @override
  String get creditWalletTransactionsFailed =>
      'Could not load credit transactions.';

  @override
  String get creditWalletTransactionsEmpty => 'No credit transactions found.';

  @override
  String get creditWalletOrder => 'Order';

  @override
  String get creditWalletBalanceBefore => 'Balance before';

  @override
  String get creditWalletBalanceAfter => 'Balance after';

  @override
  String get creditWalletOutstandingAfter => 'Outstanding after';

  @override
  String get creditWalletReference => 'Reference';

  @override
  String get creditWalletDownloadStatement => 'Download statement';

  @override
  String get creditWalletStatementsTitle => 'Monthly statements';

  @override
  String get creditWalletStatementsFailed => 'Could not load statements.';

  @override
  String get creditWalletNoStatements => 'No statements are available.';

  @override
  String get creditWalletStatementDownloadFailed =>
      'Could not prepare the statement PDF. Please try again.';
}
