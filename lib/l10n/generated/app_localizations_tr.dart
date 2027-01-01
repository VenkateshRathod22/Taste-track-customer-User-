// ignore: unused_import
import 'package:intl/intl.dart' as intl;
import 'app_localizations.dart';

// ignore_for_file: type=lint

/// The translations for Turkish (`tr`).
class AppLocalizationsTr extends AppLocalizations {
  AppLocalizationsTr([String locale = 'tr']) : super(locale);

  @override
  String get appTitle => 'Taste Track';

  @override
  String get commonCancel => 'İptal';

  @override
  String get commonConfirm => 'Onayla';

  @override
  String get commonContinue => 'Devam et';

  @override
  String get commonSave => 'Kaydet';

  @override
  String get commonDone => 'Bitti';

  @override
  String get commonClose => 'Kapat';

  @override
  String get commonRetry => 'Tekrar dene';

  @override
  String get commonNext => 'İleri';

  @override
  String get commonBack => 'Geri';

  @override
  String get commonSkip => 'Atla';

  @override
  String get commonSearch => 'Ara';

  @override
  String get commonApply => 'Uygula';

  @override
  String get commonClear => 'Temizle';

  @override
  String get commonClearAll => 'Tümünü temizle';

  @override
  String get commonSeeAll => 'Tümünü gör';

  @override
  String get commonViewAll => 'Tümünü gör';

  @override
  String get commonEdit => 'Düzenle';

  @override
  String get commonDelete => 'Sil';

  @override
  String get commonRemove => 'Kaldır';

  @override
  String get commonAdd => 'Ekle';

  @override
  String get commonShare => 'Paylaş';

  @override
  String get commonCopy => 'Kopyala';

  @override
  String get commonCopied => 'Kopyalandı';

  @override
  String get commonYes => 'Evet';

  @override
  String get commonNo => 'Hayır';

  @override
  String get commonOk => 'Tamam';

  @override
  String get commonLoading => 'Yükleniyor…';

  @override
  String get commonSomethingWentWrong => 'Bir şeyler yanlış gitti';

  @override
  String get commonNoResults => 'Sonuç yok';

  @override
  String get commonOptional => 'İsteğe bağlı';

  @override
  String get commonRequired => 'Zorunlu';

  @override
  String get commonFree => 'Ücretsiz';

  @override
  String get commonTotal => 'Toplam';

  @override
  String get commonSubtotal => 'Ara toplam';

  @override
  String get commonToday => 'Bugün';

  @override
  String get commonYesterday => 'Dün';

  @override
  String get commonTomorrow => 'Yarın';

  @override
  String get settingsTitle => 'Ayarlar';

  @override
  String get settingsSectionNotifications => 'Bildirimler';

  @override
  String get settingsSectionPreferences => 'Tercihler';

  @override
  String get settingsSectionSupport => 'Destek';

  @override
  String get settingsPushNotifications => 'Anlık bildirimler';

  @override
  String get settingsPushNotificationsSubtitle =>
      'Sipariş güncellemeleri ve teslimat';

  @override
  String get settingsPromotions => 'Promosyonlar ve fırsatlar';

  @override
  String get settingsLanguage => 'Dil';

  @override
  String get settingsRtlLayout => 'Sağdan sola düzen';

  @override
  String get settingsRtlAuto => 'Otomatik';

  @override
  String get settingsRtlOn => 'Açık';

  @override
  String get settingsRtlOff => 'Kapalı';

  @override
  String get settingsDarkMode => 'Koyu mod';

  @override
  String get settingsHelpCenter => 'Yardım merkezi';

  @override
  String get settingsTermsPrivacy => 'Koşullar ve gizlilik';

  @override
  String get settingsLogOut => 'Çıkış yap';

  @override
  String get languageTitle => 'Dil';

  @override
  String get languageSubtitle => 'Uygulamada kullanmak istediğiniz dili seçin.';

  @override
  String get languageApplied => 'Dil güncellendi';

  @override
  String get splashTagline => 'Fotoğrafla. Sat. Gönder.';

  @override
  String get welcomeSlide1Chip => 'FOTOĞRAFLA AL';

  @override
  String get welcomeSlide1Title => 'Hedefle. Çek.\nArtık senin.';

  @override
  String get welcomeSlide2Chip => 'HIZLI TESLİMAT';

  @override
  String get welcomeSlide2Title => 'Kapında\ndakikalar içinde.';

  @override
  String get welcomeSlide2Body =>
      'Birçok mağaza için tek sepet — yakındaki satıcılar hazırlar, kuryeler hızlıca getirir.';

  @override
  String get welcomeSlide3Chip => 'SİZİN İÇİN SEÇİLDİ';

  @override
  String get welcomeSlide3Title => 'Tam senin\nzevkine göre.';

  @override
  String get welcomeSlide3Body =>
      'Trend ürünler, flaş fırsatlar ve yeni gelenler — sevdiklerinize göre seçildi.';

  @override
  String get welcomeGetStarted => 'Başla';

  @override
  String get authWelcome => 'Hoş geldiniz';

  @override
  String get authVerifyNumber => 'Numaranızı doğrulayın';

  @override
  String get authPhonePrompt =>
      'Devam etmek için telefon numaranızı girin. Size bir kod göndereceğiz.';

  @override
  String authOtpPrompt(String target) {
    return '$target adresine gönderilen 6 haneli kodu girin.';
  }

  @override
  String get authOtpPromptFallbackTarget => 'telefonunuza';

  @override
  String get authPleaseWait => 'Lütfen bekleyin…';

  @override
  String get authOrContinueWith => 'veya şununla devam et';

  @override
  String get authContinueWithGoogle => 'Google ile devam et';

  @override
  String get authContinueWithApple => 'Apple ile devam et';

  @override
  String authResendIn(String countdown) {
    return 'Almadınız mı? $countdown içinde tekrar gönder';
  }

  @override
  String get authVerifying => 'Doğrulanıyor…';

  @override
  String get authVerifyAndContinue => 'Doğrula ve devam et';

  @override
  String get authSearchCountry => 'Ülke ara';

  @override
  String authErrorInvalidPhone(String country) {
    return '$country için geçerli bir telefon numarası girin.';
  }

  @override
  String get authErrorEnterOtp => '6 haneli kodu girin.';

  @override
  String get logoutConfirmTitle => 'Çıkış yapılsın mı?';

  @override
  String get logoutConfirmBody =>
      'Sipariş vermek için tekrar giriş yapmanız gerekecek.';

  @override
  String get authErrorInvalidPhoneGeneric =>
      'Geçerli bir telefon numarası girin.';

  @override
  String get authErrorIncorrectCode => 'Bu kod yanlış. Tekrar deneyin.';

  @override
  String get authErrorCodeExpired =>
      'Bu kodun süresi doldu. Yeni bir kod isteyin.';

  @override
  String get authErrorTooManyAttempts =>
      'Çok fazla deneme yapıldı. Daha sonra tekrar deneyin.';

  @override
  String get authErrorSignInCancelled => 'Giriş iptal edildi.';

  @override
  String get authErrorAccountExists =>
      'Bu hesap zaten farklı bir giriş yöntemiyle mevcut.';

  @override
  String get authErrorGeneric => 'Kimlik doğrulama başarısız oldu.';

  @override
  String get paymentWallet => 'Cüzdan';

  @override
  String paymentWalletBalance(String amount) {
    return 'Bakiye $amount';
  }

  @override
  String paymentWalletBalanceShort(String amount) {
    return 'Bakiye $amount — yetersiz';
  }

  @override
  String get paymentCashOnDelivery => 'Kapıda ödeme';

  @override
  String get paymentCashOnDeliverySubtitle => 'Teslimatta kuryeye ödeyin';

  @override
  String get paymentTestMode => 'Test modu';

  @override
  String get paymentNoMethods => 'Şu anda kullanılabilir ödeme yöntemi yok.';

  @override
  String get paymentNotCompleted => 'Ödeme tamamlanmadı.';

  @override
  String get paymentCancelled => 'Ödeme iptal edildi.';

  @override
  String get paymentFailed => 'Ödeme başarısız oldu.';

  @override
  String get paymentOrderDescription => 'Sipariş ödemesi';

  @override
  String get checkoutErrorSessionExpired =>
      'Oturumunuzun süresi doldu. Lütfen tekrar giriş yapın.';

  @override
  String checkoutErrorLoadMethods(String reason) {
    return 'Ödeme yöntemleri yüklenemedi. $reason';
  }

  @override
  String checkoutErrorLoadMethodsNetwork(String reason) {
    return 'Ödeme yöntemlerini yüklemek için sunucuya ulaşılamadı. $reason';
  }

  @override
  String get checkoutErrorEmptyCart => 'Sepetiniz boş.';

  @override
  String get checkoutErrorNoAddress =>
      'Siparişi vermeden önce bir teslimat adresi ekleyin.';

  @override
  String checkoutPaymentCancelledUnpaid(String orderNumber) {
    return 'Ödeme iptal edildi. $orderNumber numaralı siparişiniz kaydedildi ve ödenmedi.';
  }

  @override
  String checkoutPaymentFailedUnpaid(String reason, String orderNumber) {
    return '$reason $orderNumber numaralı sipariş kaydedildi ve ödenmedi.';
  }

  @override
  String get errorRequestFailed => 'İstek başarısız oldu';

  @override
  String errorRequestFailedWithCode(int statusCode) {
    return 'İstek başarısız oldu ($statusCode)';
  }

  @override
  String get accountSetupTitle => 'Hesabınızı oluşturun';

  @override
  String get accountSetupSubtitle =>
      'Satıcıların ve kuryelerin kime teslim edeceğini bilmesi için birkaç bilgi yeterli.';

  @override
  String get accountSetupFullName => 'Ad soyad';

  @override
  String get accountSetupEmail => 'E-posta';

  @override
  String get accountSetupErrorName => 'Adınızı girin.';

  @override
  String get commonSaving => 'Kaydediliyor…';

  @override
  String get locationSetupTitle => 'Nereye teslim edelim?';

  @override
  String get locationSetupSubtitle =>
      'Yakındaki satıcıları ve teslimat sürelerini görmek için konumunuzu belirleyin.';

  @override
  String get locationSetupUseCurrent => 'Mevcut konumumu kullan';

  @override
  String get locationSetupSearchHint => 'Bir adres arayın';

  @override
  String get locationSetupSavedAddresses => 'Kayıtlı adresler';

  @override
  String get locationSetupConfirm => 'Konumu onayla';

  @override
  String get locationSetupFindingAddress => 'Adres bulunuyor…';

  @override
  String get locationSetupMovePin =>
      'Pini yerleştirmek için haritayı hareket ettirin';

  @override
  String get locationSetupErrorNoAddress =>
      'Bir adres arayın veya harita pinini taşıyın.';

  @override
  String get locationSetupErrorPickOnMap =>
      'Teslimatı kontrol edebilmemiz için haritadan bir adres seçin.';

  @override
  String get locationSetupErrorOutOfZone =>
      'Üzgünüz, bu bölgeye henüz teslimat yapmıyoruz.';

  @override
  String get locationSetupErrorServicesOff =>
      'Devam etmek için konum hizmetlerini açın.';

  @override
  String get locationSetupErrorPermission =>
      'Teslimat bölgenizi bulmak için konum izni gereklidir.';

  @override
  String get addressLabelHome => 'Ev';

  @override
  String get addressLabelWork => 'İş';

  @override
  String get addressLabelOther => 'Diğer';

  @override
  String get rateTitle => 'Siparişinizi değerlendirin';

  @override
  String get rateStore => 'Mağazayı değerlendir';

  @override
  String get rateStoreSubtitle => 'Ürün kalitesi ve doğruluğu';

  @override
  String get rateDelivery => 'Teslimatı değerlendir';

  @override
  String get rateDeliverySubtitle => 'Hız ve kurye deneyimi';

  @override
  String get rateCommentHint => 'Bir yorum ekleyin (isteğe bağlı)…';

  @override
  String get rateSubmit => 'Değerlendirmeyi gönder';

  @override
  String get ratePickStars =>
      'Önce mağazayı değerlendirmek için yıldızlara dokunun.';

  @override
  String get rateThanks =>
      'Teşekkürler — değerlendirmeniz diğer alışverişçilere yardımcı olur.';

  @override
  String get rateFailed => 'Değerlendirmenizi kaydedemedik. Tekrar deneyin.';

  @override
  String get rateStoreFallback => 'Mağaza';

  @override
  String get rateRiderFallback => 'Kuryeniz';

  @override
  String get notificationsTitle => 'Bildirimler';

  @override
  String get notificationsEmptyTitle => 'Henüz bildirim yok';

  @override
  String get notificationsEmptyBody =>
      'Siparişlerinizle ilgili güncellemeler burada görünecek.';

  @override
  String get notificationsMarkAllRead => 'Tümünü okundu işaretle';

  @override
  String get notificationsLoadFailed => 'Bildirimlerinizi yükleyemedik.';

  @override
  String get profileEditTitle => 'Profili düzenle';

  @override
  String get profileEditSubtitle =>
      'Adınızı, e-postanızı ve fotoğrafınızı güncel tutun.';

  @override
  String get profileSaved => 'Profil güncellendi';

  @override
  String get profilePhotoFailed =>
      'O fotoğrafı yükleyemedik. Başka birini deneyin.';

  @override
  String profileMessagesNew(int count) {
    return '$count yeni';
  }

  @override
  String get profileStores => 'Mağazalar';

  @override
  String get profileInviteFriends => 'Arkadaşlarını davet et';

  @override
  String get referralTitle => 'Arkadaşlarını davet et';

  @override
  String referralBody(String app) {
    return 'Kişisel kodunuzu $app uygulamasına yeni katılan arkadaşlarınızla paylaşın.';
  }

  @override
  String get referralYourCode => 'Kodunuz';

  @override
  String get referralNoCode =>
      'Hesabınız hazır olduğunda davet kodunuz burada görünecek.';

  @override
  String get referralCopied => 'Kod kopyalandı';

  @override
  String get referralShareButton => 'Daveti paylaş';

  @override
  String referralShareMessage(String app, String code) {
    return '$app uygulamasında bana katıl! Kayıt olurken $code kodumu kullan.';
  }

  @override
  String get referralHowTitle => 'Nasıl çalışır';

  @override
  String get referralStep1 => 'Kodunuzu bir arkadaşınızla paylaşın.';

  @override
  String get referralStep2 => 'Hesabını oluştururken bu kodu girer.';

  @override
  String get referralStep3 =>
      'Bölgenizde geçerli davet ödülleri cüzdanınıza eklenir.';

  @override
  String get helpTitle => 'Yardım ve destek';

  @override
  String get helpCallUs => 'Bizi arayın';

  @override
  String get helpEmailUs => 'Bize e-posta gönderin';

  @override
  String get helpTopicsTitle => 'Sık sorulan sorular';

  @override
  String get helpOrderTitle =>
      'Bir siparişle ilgili yardıma mı ihtiyacınız var?';

  @override
  String get helpOrderBody =>
      'Kuryenizle sohbet etmek veya son durumunu görmek için siparişi açın.';

  @override
  String get helpOrderButton => 'Siparişlerimi görüntüle';

  @override
  String get helpNoContacts => 'Destek iletişim bilgileri henüz ayarlanmadı.';

  @override
  String helpCannotOpen(String target) {
    return '$target açılamadı.';
  }

  @override
  String get helpQWhere => 'Siparişim nerede?';

  @override
  String get helpAWhere =>
      'Profil, ardından Siparişlerim bölümüne gidin ve siparişe dokunun. Canlı durum, kuryenin konumu ve onunla sohbet hepsi bu ekranda.';

  @override
  String get helpQCancel => 'Bir siparişi iptal edebilir miyim?';

  @override
  String get helpACancel =>
      'Evet, mağaza onu kabul etmediği sürece. Siparişi açın ve İptal\'e dokunun. Sonrasında destekle iletişime geçin.';

  @override
  String get helpQRefund => 'İadeler nasıl çalışır?';

  @override
  String get helpARefund =>
      'Bir mağaza ödenmiş bir siparişi reddeder veya iptal ederse, tutar orijinal ödeme yönteminize veya cüzdanınıza iade edilir. Başka bir durum için sipariş numaranızla destekle iletişime geçin.';

  @override
  String get helpQSnap => 'Snap to Shop nasıl çalışır?';

  @override
  String get helpASnap =>
      'Bir ürünün fotoğrafını çekin veya seçin, size ulaşan mağazalardan eşleşen ürünleri bulalım.';

  @override
  String get helpQWallet => 'Cüzdan nasıl çalışır?';

  @override
  String get helpAWallet =>
      'Cüzdan ekranından bakiye yükleyin ve ödeme sırasında bakiyenizle ödeme yapın. Bakiyeniz pazarınızın para biriminde tutulur.';

  @override
  String get trackingHelp => 'Yardım';

  @override
  String get trackingCallFailed => 'Kuryenizi arama başlatılamadı.';

  @override
  String get orderPlacedTitle => 'Sipariş verildi';

  @override
  String orderPlacedBody(String store) {
    return 'Siparişinizi $store mağazasına gönderdik. Kabul eder etmez size haber vereceğiz.';
  }

  @override
  String orderPlacedNumber(String number) {
    return 'Sipariş $number';
  }

  @override
  String get orderPlacedTrack => 'Siparişi takip et';

  @override
  String get orderPlacedContinue => 'Alışverişe devam et';

  @override
  String get cartAddedTitle => 'Sepete eklendi';

  @override
  String get cartViewCart => 'Sepeti görüntüle';

  @override
  String get snapTitle => 'Snap to Shop';

  @override
  String get snapCaptureHeadline => 'Bir fotoğraftan bulun';

  @override
  String get snapCaptureBody =>
      'Bir ürünün fotoğrafını çekin veya galerinizden seçin, size yakın yerlerden eşleşen ürünleri bulalım.';

  @override
  String get snapTipCenter => 'Ürünü iyi ışıkta ortalayın';

  @override
  String get snapTipOneItem => 'Fotoğraf başına tek ürün en iyi sonucu verir';

  @override
  String get snapTipBackground =>
      'Sade arka planlar daha net eşleşmeler sağlar';

  @override
  String get snapTakePhoto => 'Fotoğraf çek';

  @override
  String get snapChooseFromGallery => 'Galeriden seç';

  @override
  String get snapCameraDenied =>
      'Kamera erişimi kapalı. Ayarlar\'dan izin verin veya galerinizden bir fotoğraf seçin.';

  @override
  String get snapGalleryDenied =>
      'Fotoğraf erişimi kapalı. Bir fotoğraf seçmek için Ayarlar\'dan izin verin.';

  @override
  String get snapCameraUnavailable =>
      'Kamera kullanılamıyor. Galerinizden bir fotoğraf seçmeyi deneyin.';

  @override
  String get snapReadFailed =>
      'Bu görsel okunamadı. Başka bir fotoğraf deneyin.';

  @override
  String get snapAnalyzing => 'Fotoğrafınız analiz ediliyor…';

  @override
  String get snapStepDetect => 'Ürün tespit ediliyor';

  @override
  String get snapStepAttributes => 'Marka, boyut ve renk okunuyor';

  @override
  String get snapStepMatches => 'Yakınınızda eşleşmeler aranıyor';

  @override
  String get snapAnalyzeFailedTitle => 'Bu fotoğrafı analiz edemedik';

  @override
  String get snapAnalyzeFailedBody =>
      'Bağlantınızı kontrol edip tekrar deneyin veya fotoğrafı yeniden çekin.';

  @override
  String get snapNoPhotoTitle => 'Fotoğraf çekilmedi';

  @override
  String get snapNoPhotoBody =>
      'Aramak için bir fotoğraf çekin veya galerinizden seçin.';

  @override
  String get snapRetake => 'Yeniden çek';

  @override
  String get snapLowConfidence =>
      'Düşük görsel güven — en yakın kategori eşleşmeleri gösteriliyor';

  @override
  String get snapDetected => 'Tespit edildi';

  @override
  String get snapRefine => 'Daralt';

  @override
  String get snapNoDetails => 'Hiçbir ayrıntı tespit edilmedi';

  @override
  String get snapYourPhoto => 'Fotoğrafınız';

  @override
  String get snapRefineTitle => 'Aramanızı daraltın';

  @override
  String get snapRefineSubtitle => 'Sonuçları fiyata göre daraltın.';

  @override
  String get snapWhatWeSaw => 'GÖRDÜKLERİMİZ';

  @override
  String get snapMaxPrice => 'MAKS. FİYAT';

  @override
  String snapAttributeLine(String label, String value) {
    return '$label: $value';
  }

  @override
  String snapShowMatches(int count) {
    return 'Eşleşmeleri göster ($count)';
  }

  @override
  String get storeNotFoundTitle => 'Mağaza bulunamadı';

  @override
  String get storeNotFoundBody =>
      'Bu mağaza kapanmış veya artık kullanılamıyor olabilir.';

  @override
  String get storeLoadFailedBody =>
      'Bu mağazayı yükleyemedik. Bağlantınızı kontrol edip tekrar deneyin.';

  @override
  String get storeTabAll => 'Tümü';

  @override
  String get storeTabTopRated => 'En çok beğenilen';

  @override
  String get storeTabNewest => 'Yeni';

  @override
  String get storeTabLowestPrice => 'En düşük fiyat';

  @override
  String get storeNoProducts => 'Henüz ürün yok';

  @override
  String get storeProductsLoadFailed => 'Ürünler yüklenemedi';

  @override
  String get storeLoadMoreFailed => 'Daha fazla ürün yüklenemedi';

  @override
  String storeReviewCount(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count değerlendirme',
      one: '1 değerlendirme',
    );
    return '$_temp0';
  }

  @override
  String storeOrdersCount(String orders) {
    return '$orders sipariş';
  }

  @override
  String get storeFreeDelivery => 'Ücretsiz teslimat';

  @override
  String storeDeliveryFee(String fee) {
    return '$fee teslimat';
  }

  @override
  String storeFreeDeliveryOver(String amount) {
    return '$amount üzeri ücretsiz';
  }

  @override
  String storeShareText(String store, String app) {
    return '$store mağazasına $app üzerinden göz atın';
  }

  @override
  String get storeVerified => 'Onaylı mağaza';

  @override
  String get storeFeaturedTitle => 'Öne çıkan mağazalar';

  @override
  String get storeNoShops => 'Mağaza bulunamadı';

  @override
  String get productCouldNotAddTitle => 'Eklenemedi';

  @override
  String get productCouldNotAddBody => 'Bu ürün sepetinize eklenemedi.';

  @override
  String get productAiListing => 'Yapay zeka listelemesi';

  @override
  String get productInStock => 'Stokta var';

  @override
  String get productOutOfStock => 'Stokta yok';

  @override
  String get productRequiresPrescription => 'Reçete gerekli';

  @override
  String get productDescription => 'Açıklama';

  @override
  String get productSimilarItems => 'Benzer ürünler';

  @override
  String get productFrequentlyBought => 'Sık birlikte alınanlar';

  @override
  String get productAddToCart => 'Sepete ekle';

  @override
  String get productVerified => 'Onaylı';

  @override
  String get productVisitStore => 'Mağazayı ziyaret et';

  @override
  String get productOptions => 'Seçenekler';

  @override
  String get productNotFound => 'Bu ürün artık mevcut değil.';

  @override
  String get productLoadFailed =>
      'Bu ürün yüklenemedi. Bağlantınızı kontrol edip tekrar deneyin.';

  @override
  String productVariantPriceDelta(String label, String price) {
    return '$label · +$price';
  }

  @override
  String productSaveDiscount(String amount) {
    return '$amount tasarruf edin';
  }

  @override
  String productReviewCount(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count değerlendirme',
      one: '1 değerlendirme',
    );
    return '$_temp0';
  }

  @override
  String productShareText(String title, String price, String app) {
    return '$title ($price) ürününe $app üzerinden göz atın';
  }

  @override
  String productShareTextFromStore(
      String title, String price, String store, String app) {
    return '$store mağazasından $title ($price) ürününe $app üzerinden göz atın';
  }

  @override
  String get dishInvalid => 'Geçersiz yemek';

  @override
  String get dishNotFound => 'Yemek bulunamadı';

  @override
  String get dishLoadFailed => 'Bu yemeği yükleyemedik.';

  @override
  String get dishNoteHint => 'Mutfak için bir not ekleyin…';

  @override
  String get dishUnavailableNow => 'Bu yemek şu anda sipariş edilemiyor.';

  @override
  String get dishAddItem => 'Ürün ekle';

  @override
  String get dishRuleChooseOne => '1 seçin';

  @override
  String get dishRuleUpToOne => 'En fazla 1 seçin';

  @override
  String dishRuleChooseN(int count) {
    return '$count seçin';
  }

  @override
  String dishRuleChooseRange(int min, int max) {
    return '$min ile $max arası seçin';
  }

  @override
  String dishRuleUpToN(int count) {
    return 'En fazla $count seçin';
  }

  @override
  String dishRuleAtLeastN(int count) {
    return 'En az $count seçin';
  }

  @override
  String dishPickRequired(String group) {
    return 'Lütfen bir $group seçin.';
  }

  @override
  String dishPickAtLeast(int count, String group) {
    return '$group içinden en az $count seçin.';
  }

  @override
  String get dishOptionUnavailable => 'Kullanılamıyor';

  @override
  String get common2TryAgain => 'Tekrar dene';

  @override
  String get common2GoBack => 'Geri dön';

  @override
  String get common2NetworkError =>
      'Sunucuya ulaşılamadı. Bağlantınızı kontrol edip tekrar deneyin.';

  @override
  String get common2SessionExpired =>
      'Oturumunuzun süresi doldu. Lütfen tekrar giriş yapın.';

  @override
  String get authResendCode => 'Kodu tekrar gönder';

  @override
  String get authCodeResent => 'Size yeni bir kod gönderdik.';

  @override
  String authTermsApp(String app) {
    return 'Devam ederek $app Kullanım Koşulları ve Gizlilik Politikası\'nı kabul etmiş olursunuz.';
  }

  @override
  String onbWelcomeSlide1BodyApp(String app) {
    return 'Kameranızı beğendiğiniz her şeye doğrultun — $app onu size yakın satıcılarda bulur.';
  }

  @override
  String get onbSplashTagline =>
      'İhtiyacınız olan her şey, hızlıca teslim edilir.';

  @override
  String get onbEmailHint => 'ad@ornek.com';

  @override
  String get profileShopping => 'Alışveriş';

  @override
  String get profileAccount => 'Hesap';

  @override
  String get profileMyOrders => 'Siparişlerim';

  @override
  String get profileMessages => 'Mesajlar';

  @override
  String get profileAddresses => 'Adresler';

  @override
  String get profileAddContact => 'İletişim bilgilerinizi ekleyin';

  @override
  String get profileYourAccount => 'Hesabınız';

  @override
  String get profileWalletBalance => 'Cüzdan bakiyesi';

  @override
  String get settingsTerms => 'Kullanım koşulları';

  @override
  String get settingsPrivacy => 'Gizlilik politikası';

  @override
  String get addressAddNew => 'Yeni adres ekle';

  @override
  String get addressDefaultHint =>
      'Varsayılan yapmak için bir adrese dokunun — yeni siparişler oraya teslim edilir.';

  @override
  String get addressEmptyTitle => 'Henüz kayıtlı adres yok';

  @override
  String get addressEmptyBody =>
      'Siparişlerinizin nereye gönderileceğini bilmemiz için bir adres ekleyin.';

  @override
  String get addressDefaultBadge => 'Varsayılan';

  @override
  String get addressEditTitle => 'Adresi düzenle';

  @override
  String get addressAddTitle => 'Adres ekle';

  @override
  String get addressSearchLabel => 'Adres ara';

  @override
  String get addressSearchHint => 'Sokak, bölge veya işaret noktası';

  @override
  String get addressLine2Label => 'Daire, kat, bina (isteğe bağlı)';

  @override
  String get addressLine2Hint => 'Daire 4B';

  @override
  String get addressNoteLabel => 'Teslimat notu (isteğe bağlı)';

  @override
  String get addressNoteHint => 'Kapıya bırakın';

  @override
  String get addressSaveAs => 'Farklı kaydet';

  @override
  String get addressCustomLabelHint => 'Annemin evi';

  @override
  String get addressSaveChanges => 'Değişiklikleri kaydet';

  @override
  String get addressSave => 'Adresi kaydet';

  @override
  String get addressDeleteTitle => 'Bu adres silinsin mi?';

  @override
  String get addressDeleteBody => 'Hesabınızdan kaldırılacak.';

  @override
  String get addressSetDefault => 'Varsayılan olarak ayarla';

  @override
  String get addressSetDefaultBody =>
      'Siz değiştirmediğiniz sürece siparişler buraya teslim edilir.';

  @override
  String get addressErrorPickStreet => 'Adresinizi arayın ve listeden seçin.';

  @override
  String get addressErrorPickFromSearch =>
      'Teslimatı kontrol edebilmemiz için adresi aramadan seçin.';

  @override
  String get addressErrorName => 'Bu adrese bir isim verin.';

  @override
  String get walletAvailableBalance => 'Kullanılabilir bakiye';

  @override
  String get walletTopUp => 'Bakiye yükle';

  @override
  String get walletTransactions => 'İşlemler';

  @override
  String get walletNoActivity => 'Henüz cüzdan hareketi yok.';

  @override
  String get walletLoadFailed => 'Cüzdanınızı yükleyemedik.';

  @override
  String get walletTopUpTitle => 'Cüzdana bakiye yükle';

  @override
  String walletTopUpAdded(String amount) {
    return 'Cüzdanınıza $amount eklendi.';
  }

  @override
  String get walletOtherAmount => 'Başka bir tutar girin';

  @override
  String get walletPayWith => 'Şununla öde';

  @override
  String get walletAddFunds => 'Bakiye ekle';

  @override
  String walletAddAmount(String amount) {
    return '$amount ekle';
  }

  @override
  String get walletInvalidAmount => 'Geçerli bir tutar girin.';

  @override
  String walletMinTopUp(String amount) {
    return 'Minimum yükleme tutarı $amount.';
  }

  @override
  String walletMaxTopUp(String amount) {
    return 'Maksimum yükleme tutarı $amount.';
  }

  @override
  String get walletChooseMethod => 'Önce bir ödeme yöntemi seçin.';

  @override
  String get ordersTabActive => 'Aktif';

  @override
  String get ordersTabPast => 'Geçmiş';

  @override
  String get ordersCannotReorder => 'Tekrar sipariş verilemiyor';

  @override
  String get ordersItemsUnavailable => 'Bu ürünler artık mevcut değil.';

  @override
  String get ordersLoadFailed => 'Siparişlerinizi yükleyemedik.';

  @override
  String get ordersEmptyActiveTitle => 'Devam eden sipariş yok';

  @override
  String get ordersEmptyActiveBody =>
      'Aktif siparişleriniz ve ilerlemeleri burada görünecek.';

  @override
  String get ordersEmptyPastTitle => 'Henüz geçmiş sipariş yok';

  @override
  String get ordersEmptyPastBody =>
      'Teslim edilen ve iptal edilen siparişler burada tutulur.';

  @override
  String get ordersThisWeek => 'Bu hafta';

  @override
  String get ordersEarlier => 'Daha önce';

  @override
  String ordersItemCount(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count ürün',
      one: '1 ürün',
    );
    return '$_temp0';
  }

  @override
  String ordersStatusPreparing(String status) {
    return '$status · hazırlanıyor';
  }

  @override
  String get ordersArrivingSoon => 'Yakında geliyor';

  @override
  String ordersArrivingIn(int minutes) {
    return '~$minutes dakika içinde geliyor';
  }

  @override
  String ordersRiderNearby(String eta, String rider) {
    return '$eta · $rider yakınlarda';
  }

  @override
  String get ordersWaitingStore => 'Mağaza onayı bekleniyor';

  @override
  String get ordersWaitingRestaurant => 'Restoran onayı bekleniyor';

  @override
  String get ordersWaitingPharmacist => 'Eczacı onayı bekleniyor';

  @override
  String get ordersWaitingCourier => 'Kurye onayı bekleniyor';

  @override
  String get ordersPreparing => 'Siparişiniz hazırlanıyor';

  @override
  String ordersEstimatedDelivery(String time) {
    return 'Tahmini teslimat $time';
  }

  @override
  String get ordersTrack => 'Takip et';

  @override
  String get ordersDelivered => 'Teslim edildi';

  @override
  String get ordersReorder => 'Tekrar sipariş ver';

  @override
  String get ordersRate => 'Siparişi değerlendir';

  @override
  String get ordersReceipt => 'Fiş';

  @override
  String ordersPlacedOn(String date) {
    return '$date tarihinde verildi';
  }

  @override
  String get ordersPaid => 'Ödendi';

  @override
  String get ordersUnpaid => 'Ödenmedi';

  @override
  String get trackingCancelTitle => 'Sipariş iptal edilsin mi?';

  @override
  String get trackingCancelOrder => 'Siparişi iptal et';

  @override
  String get trackingKeepIt => 'Koru';

  @override
  String get trackingCancelBody =>
      'Mağazaya bildirilecek ve varsa ödeme iade edilecek.';

  @override
  String get trackingCancelled => 'Siparişiniz iptal edildi.';

  @override
  String get trackingCancelFailed => 'Bu sipariş artık iptal edilemedi.';

  @override
  String get trackingOrderFallback => 'Sipariş';

  @override
  String get trackingNotFound => 'Bu sipariş bulunamadı.';

  @override
  String get trackingLoadFailed => 'Bu siparişi yükleyemedik.';

  @override
  String get trackingStore => 'Mağaza';

  @override
  String get trackingDeliveryAddress => 'Teslimat adresi';

  @override
  String get trackingRider => 'Kurye';

  @override
  String trackingAboutMin(int minutes) {
    return 'Yaklaşık $minutes dakika';
  }

  @override
  String trackingArrivingIn(int minutes) {
    return 'Yaklaşık $minutes dakika içinde geliyor';
  }

  @override
  String get trackingLive => 'Canlı';

  @override
  String trackingMinAway(int minutes) {
    return '$minutes dakika uzaklıkta';
  }

  @override
  String get trackingOrderStatus => 'Sipariş durumu';

  @override
  String trackingConfirmedBy(String store) {
    return '$store tarafından onaylandı';
  }

  @override
  String trackingItems(int count) {
    return 'Ürünler ($count)';
  }

  @override
  String get trackingDiscount => 'İndirim';

  @override
  String get trackingDelivery => 'Teslimat';

  @override
  String get trackingServiceFee => 'Hizmet bedeli';

  @override
  String get trackingTip => 'Bahşiş';

  @override
  String get chatSayHelloRider => 'Kuryenize merhaba deyin';

  @override
  String get chatSayHelloDoctor => 'Doktorunuza merhaba deyin';

  @override
  String get chatSayHelloStore => 'Mağazaya merhaba deyin';

  @override
  String get chatHintRider => 'Kuryenize mesaj yazın…';

  @override
  String get chatHintDoctor => 'Doktorunuza mesaj yazın…';

  @override
  String get chatHintStore => 'Mağazaya mesaj yazın…';

  @override
  String get chatTypeRider => 'Kurye';

  @override
  String get chatTypeDoctor => 'Doktor';

  @override
  String get chatTypeStore => 'Mağaza';

  @override
  String get chatQrWhereAreYou => 'Neredesiniz?';

  @override
  String get chatQrAtGate => 'Kapıdayım';

  @override
  String get chatQrCallMe => 'Lütfen beni arayın';

  @override
  String get chatQrThanks => 'Teşekkürler!';

  @override
  String get chatQrDoctorHello => 'Merhaba doktor';

  @override
  String get chatQrDoctorMedication => 'İlacımla ilgili bir sorum var';

  @override
  String get chatQrDoctorSymptoms => 'Belirtilerimi anlatmak istiyorum';

  @override
  String get chatQrStoreReady => 'Siparişim hazır mı?';

  @override
  String get chatQrStoreChange => 'Siparişimi değiştirebilir miyim?';

  @override
  String get chatSendFailed => 'Gönderilemedi';

  @override
  String get chatSendFailedBody => 'Lütfen tekrar deneyin.';

  @override
  String get chatNotFound => 'Konuşma bulunamadı.';

  @override
  String chatOrderTagId(int id) {
    return 'Sipariş #$id';
  }

  @override
  String get chatNow => 'Şimdi';

  @override
  String chatMinutesShort(int count) {
    return '${count}d';
  }

  @override
  String chatDaysShort(int count) {
    return '${count}g';
  }

  @override
  String get chatSearchHint => 'Mesajlarda ara';

  @override
  String get chatEmpty =>
      'Henüz sohbet yok.\nKuryenize mesaj göndermek için aktif bir teslimatı açın.';

  @override
  String chatYouPrefix(String text) {
    return 'Siz: $text';
  }

  @override
  String get chatNoMessages => 'Henüz mesaj yok';

  @override
  String get navHome => 'Ana sayfa';

  @override
  String get navCart => 'Sepet';

  @override
  String get navProfile => 'Profil';

  @override
  String get homeModuleFood => 'Yemek';

  @override
  String get foodCravingTitle => 'Ne canınız çekiyor?';

  @override
  String get foodRestaurants => 'Restoranlar';

  @override
  String get foodLoadFailed =>
      'Restoranları yükleyemedik. Bağlantınızı kontrol edip tekrar deneyin.';

  @override
  String get foodFilterAll => 'Tümü';

  @override
  String get foodFilterNearby => 'Yakındaki';

  @override
  String get foodFilterTopRated => 'En çok beğenilen';

  @override
  String get foodFilterOffers => 'Fırsatlar';

  @override
  String get foodFilterFreeDelivery => 'Ücretsiz teslimat';

  @override
  String get foodFilterUnder30 => '30 dakikanın altında';

  @override
  String get foodTopRatedNearYou => 'Yakınınızda en çok beğenilenler';

  @override
  String get foodTrendingNow => 'Şu anda trend olanlar';

  @override
  String get foodOffersForYou => 'Sizin için fırsatlar';

  @override
  String get foodFastestNearYou => 'Yakınınızdaki en hızlılar';

  @override
  String get foodSearchHint => 'Yemek ve restoran ara';

  @override
  String get foodNoRestaurantsMatch => 'Henüz bu filtreye uyan restoran yok';

  @override
  String get foodFreeDelivery => 'Ücretsiz teslimat';

  @override
  String get foodVerifiedStore => 'Onaylı mağaza';

  @override
  String get foodRestaurantLoadFailed => 'Bu restoranı yükleyemedik.';

  @override
  String foodRatingsCount(String count) {
    return '$count değerlendirme';
  }

  @override
  String get foodDeliveryTime => 'Teslimat süresi';

  @override
  String get foodDeliveryFee => 'Teslimat ücreti';

  @override
  String get foodMenuPopular => 'Popüler';

  @override
  String get foodNoItemsInCategory => 'Bu kategoride ürün yok';

  @override
  String get foodSearchIdleTitle => 'Restoran bul';

  @override
  String get foodSearchIdleBody =>
      'Restoran adına veya menüdeki bir yemeğe göre arayın';

  @override
  String get foodSearchFailed =>
      'Arama başarısız oldu. Bağlantınızı kontrol edip tekrar deneyin.';

  @override
  String foodSearchNoResults(String query) {
    return '“$query” için restoran yok';
  }

  @override
  String get foodSearchFieldHint => 'Restoran ve yemek ara';

  @override
  String get promoKicker => 'PROMOSYON';

  @override
  String get categoryLoadFailed =>
      'Bu kategori yüklenemedi. Bağlantınızı kontrol edip tekrar deneyin.';

  @override
  String get categoryNotFound => 'Bu kategori kullanılamıyor.';

  @override
  String get categoryStoresNearYou => 'Yakınınızdaki mağazalar';

  @override
  String get categoryPopularNow => 'Şu anda popüler';

  @override
  String categorySeeAllCount(int count) {
    return 'Tümünü gör ($count)';
  }

  @override
  String get categoryEmpty => 'Bu kategoride bölgenizde henüz bir şey yok.';

  @override
  String categoryStoreCount(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count mağaza',
      one: '1 mağaza',
    );
    return '$_temp0';
  }

  @override
  String categorySearchIn(String category) {
    return '$category içinde ara';
  }

  @override
  String get categoryAllTitle => 'Tüm kategoriler';

  @override
  String categoryBrowseCount(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count bölüme göz atın',
      one: '1 bölüme göz atın',
    );
    return '$_temp0';
  }

  @override
  String get categoryListLoadFailed =>
      'Kategoriler yüklenemedi. Bağlantınızı kontrol edip tekrar deneyin.';

  @override
  String get categoryListEmpty => 'Henüz kategori yok.';

  @override
  String promoFromPrice(String price) {
    return '$price fiyatından itibaren';
  }

  @override
  String promoPercentOff(String percent) {
    return '%$percent indirim';
  }

  @override
  String promoAmountOff(String amount) {
    return '$amount indirim';
  }

  @override
  String get promoSpecialPrice => 'Özel fiyat';

  @override
  String get promoSpecialOffer => 'Özel fırsat';

  @override
  String get promoLoadFailed =>
      'Bu promosyon yüklenemedi. Bağlantınızı kontrol edip tekrar deneyin.';

  @override
  String get promoNotFound => 'Bu promosyon sona erdi veya kullanılamıyor.';

  @override
  String promoProductCount(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count ürün',
      one: '1 ürün',
      zero: 'Ürün yok',
    );
    return '$_temp0';
  }

  @override
  String get promoNoProducts => 'Bu promosyonda bölgenizde henüz ürün yok.';

  @override
  String promoUseCode(String code) {
    return '$code kodunu kullanın';
  }

  @override
  String searchMatchCount(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count eşleşme',
      one: '1 eşleşme',
      zero: 'Eşleşme yok',
    );
    return '$_temp0';
  }

  @override
  String get searchRankedBySimilarity => 'Benzerliğe göre sıralandı';

  @override
  String get searchRecent => 'Son aramalar';

  @override
  String get searchNoRecent => 'Son zamanlarda arama yok';

  @override
  String get searchTrending => 'Yakınınızda trend olanlar';

  @override
  String get searchNoTrending => 'Henüz trend arama yok';

  @override
  String get searchSnapCardBody =>
      'Nasıl tarif edeceğinizi bilmiyor musunuz? Kameranızı ona doğrultun.';

  @override
  String get searchPharmacyAll => 'Tümü';

  @override
  String get searchPharmacyPrescription => 'Reçeteli';

  @override
  String get searchPharmacyOtc => 'Reçetesiz';

  @override
  String get searchPharmacyBrand => 'Marka';

  @override
  String get searchFilters => 'Filtreler';

  @override
  String searchFiltersCount(int count) {
    return 'Filtreler ($count)';
  }

  @override
  String get searchSortBy => 'Sırala';

  @override
  String get searchSortRelevance => 'En iyi eşleşme';

  @override
  String get searchSortPrice => 'En düşük fiyat';

  @override
  String get searchSortRating => 'En çok beğenilen';

  @override
  String get searchSortNewest => 'En yeni';

  @override
  String searchItemCount(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count ürün',
      one: '1 ürün',
      zero: 'Ürün yok',
    );
    return '$_temp0';
  }

  @override
  String searchResultCount(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count sonuç',
      one: '1 sonuç',
      zero: 'Sonuç yok',
    );
    return '$_temp0';
  }

  @override
  String searchShowResults(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count sonucu göster',
      one: '1 sonucu göster',
      zero: 'Sonuç yok',
    );
    return '$_temp0';
  }

  @override
  String get searchLoadFailed =>
      'Sonuçlar yüklenemedi. Bağlantınızı kontrol edip tekrar deneyin.';

  @override
  String get searchNoProducts => 'Ürün bulunamadı';

  @override
  String searchNoResultsFor(String term) {
    return '“$term” için sonuç yok';
  }

  @override
  String get searchVisualMatches => 'Görsel eşleşmeler';

  @override
  String get searchHintGrocery => 'Markette ara';

  @override
  String get searchHintProducts => 'Ürün ara';

  @override
  String get searchRxBadge => 'Reçete';

  @override
  String get searchOtcBadge => 'Reçetesiz';

  @override
  String get searchPrice => 'Fiyat';

  @override
  String get searchPriceMin => 'Min';

  @override
  String get searchPriceMax => 'Maks';

  @override
  String get searchInStockOnly => 'Yalnızca stokta olanlar';

  @override
  String get searchReset => 'Sıfırla';

  @override
  String get cartAddMoreItems => 'Daha fazla ürün ekle';

  @override
  String get cartBackToCarts => 'Sepetlerinize dönün';

  @override
  String get cartCheckout => 'Ödeme';

  @override
  String cartDeliveryIn(String eta) {
    return '$eta içinde teslimat';
  }

  @override
  String get cartEmptyBody =>
      'Başlamak için market, restoran veya mağazadan ürün ekleyin.';

  @override
  String get cartEmptyTitle => 'Sepetleriniz boş';

  @override
  String get cartFeesAtCheckout =>
      'Teslimat, hizmet bedeli, bahşiş ve promosyon kodları ödeme sırasında hesaplanır.';

  @override
  String cartGoToCheckout(int count, String subtotal) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count ürün',
      one: '1 ürün',
    );
    return '$_temp0 · Ödeme · $subtotal';
  }

  @override
  String cartItemsSubtotal(int count, String subtotal) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count ürün',
      one: '1 ürün',
    );
    return '$_temp0 · $subtotal';
  }

  @override
  String get cartKindGrocery => 'Market';

  @override
  String get cartKindRestaurant => 'Restoran';

  @override
  String get cartKindShop => 'Mağaza';

  @override
  String cartQtyTimes(int qty) {
    return '$qty×';
  }

  @override
  String get cartStartShopping => 'Alışverişe başla';

  @override
  String get cartThisCartEmpty => 'Bu sepet boş';

  @override
  String get cartYourCarts => 'Sepetleriniz';

  @override
  String get checkoutAddMore => 'Daha fazla ekle';

  @override
  String get checkoutAddressLoadError => 'Kayıtlı adresleriniz yüklenemedi.';

  @override
  String get checkoutBasketEmpty => 'Bu sepet boş.';

  @override
  String get checkoutCalculating => 'Toplamınız hesaplanıyor…';

  @override
  String get checkoutChange => 'Değiştir';

  @override
  String get checkoutCustomTipInvalid => 'Geçerli bir tutar girin.';

  @override
  String checkoutCustomTipMax(String amount) {
    return 'Bahşiş en fazla $amount olabilir.';
  }

  @override
  String get checkoutCustomTipSet => 'Bahşiş belirle';

  @override
  String get checkoutCustomTipTitle => 'Özel bahşiş';

  @override
  String get checkoutDeliverTo => 'Teslimat adresi';

  @override
  String get checkoutDeliveryFee => 'Teslimat ücreti';

  @override
  String get checkoutDiscount => 'İndirim';

  @override
  String get checkoutErrorLoadMethodsOffline =>
      'Ödeme yöntemleri yüklenemedi. Bağlantınızı kontrol edin.';

  @override
  String checkoutEta(int minutes) {
    return 'Yaklaşık $minutes dakika içinde tahmini teslimat';
  }

  @override
  String get checkoutNoAddress =>
      'Henüz teslimat adresi yok. Eklemek için Değiştir\'e dokunun.';

  @override
  String get checkoutOrderUnpaidTitle => 'Sipariş kaydedildi — ödenmedi';

  @override
  String get checkoutPayment => 'Ödeme';

  @override
  String checkoutPaymentProcessing(String orderNumber) {
    return '$orderNumber numaralı siparişinizin ödemesi hâlâ işleniyor. Tamamlandığında siparişi güncelleyeceğiz.';
  }

  @override
  String get checkoutPlaceFailed => 'Siparişiniz verilemedi.';

  @override
  String get checkoutPlaceOrder => 'Siparişi ver';

  @override
  String checkoutPlaceOrderTotal(String total) {
    return 'Siparişi ver · $total';
  }

  @override
  String checkoutPromoApplied(String code) {
    return '$code uygulandı';
  }

  @override
  String checkoutPromoDiscount(String code) {
    return 'Promosyon ($code)';
  }

  @override
  String get checkoutPromoHint => 'Promosyon kodunu girin';

  @override
  String get checkoutPromoInvalid =>
      'Bu promosyon kodu bu sipariş için geçerli değil.';

  @override
  String get checkoutPromoTitle => 'Promosyon kodu';

  @override
  String get checkoutQuoteNetworkError =>
      'Toplamınız hesaplanamadı. Bağlantınızı kontrol edip tekrar deneyin.';

  @override
  String get checkoutRiderTip => 'Kurye bahşişi';

  @override
  String get checkoutRxRequired =>
      'Bir veya daha fazla ürün onaylı reçete gerektiriyor. Yüklemek için dokunun.';

  @override
  String get checkoutServiceFee => 'Hizmet bedeli';

  @override
  String get checkoutSetDeliveryLocation => 'Teslimat konumunu belirle';

  @override
  String get checkoutSingleStoreNote =>
      'Tek mağaza ödemesi — sepetinizden tek teslimat.';

  @override
  String get checkoutTipOther => 'Diğer';

  @override
  String get checkoutTipYourRider => 'Kuryenize bahşiş verin';

  @override
  String get checkoutTitle => 'Ödeme';

  @override
  String get checkoutYourOrder => 'Siparişiniz';

  @override
  String get consultBookTitle => 'Konsültasyon ayırt';

  @override
  String get consultBookingFailed =>
      'Konsültasyon ayırtılamadı. Lütfen tekrar deneyin.';

  @override
  String consultButton(String fee) {
    return 'Danış · $fee';
  }

  @override
  String get consultChatOnlyNote =>
      'Görüntülü arama yakında geliyor — bu konsültasyon sohbet üzerinden yapılır.';

  @override
  String get consultMethodsError => 'Ödeme yöntemleri yüklenemedi.';

  @override
  String consultRetryPayment(String fee) {
    return 'Ödemeyi tekrar dene · $fee';
  }

  @override
  String get consultUnpaidSaved =>
      'Konsültasyonunuz ayırtıldı ama henüz ödenmedi — ödemek için Ödemeyi tekrar dene\'ye dokunun.';

  @override
  String get doctorAvailableNow => 'Şimdi müsait';

  @override
  String get doctorBook => 'Randevu al';

  @override
  String get doctorConsult => 'Danış';

  @override
  String get doctorEmpty => 'Şu anda bu uzmanlık için müsait doktor yok.';

  @override
  String get doctorEmptyOnline =>
      'Şu anda bu uzmanlık için çevrim içi doktor yok.';

  @override
  String get doctorFeePrefix => 'Ücret';

  @override
  String doctorHeroFrom(String fee) {
    return 'konsültasyon başına $fee\'den itibaren';
  }

  @override
  String doctorHeroOnline(int count) {
    return 'şu anda $count çevrim içi';
  }

  @override
  String get doctorHeroTitle => 'Bir doktorla konuşun';

  @override
  String get doctorHeroVerified => 'Onaylı doktorlar';

  @override
  String get doctorListSubtitle =>
      'Onaylı doktorlarla sohbet üzerinden konsültasyon';

  @override
  String get doctorListTitle => 'Bir doktora danışın';

  @override
  String get doctorLoadError =>
      'Doktorlar yüklenemedi. Bağlantınızı kontrol edip tekrar deneyin.';

  @override
  String get doctorNextPrefix => 'Sıradaki:';

  @override
  String get doctorOnlineNow => 'Şu anda çevrim içi';

  @override
  String get doctorSpecialtyChild => 'Çocuk';

  @override
  String get doctorSpecialtyDental => 'Diş';

  @override
  String get doctorSpecialtyGeneral => 'Genel';

  @override
  String get doctorSpecialtyMental => 'Ruh sağlığı';

  @override
  String get doctorSpecialtySkinHair => 'Cilt ve saç';

  @override
  String get doctorSpecialtyWomens => 'Kadın sağlığı';

  @override
  String get doctorUnavailable => 'Müsait değil';

  @override
  String get doctorVerifiedNote =>
      'Tüm doktorlar onaylıdır. Uygulamada kullanabileceğiniz dijital bir reçete alın.';

  @override
  String doctorYearsExp(int years) {
    String _temp0 = intl.Intl.pluralLogic(
      years,
      locale: localeName,
      other: '$years yıl deneyim',
      one: '1 yıl deneyim',
    );
    return '$_temp0';
  }

  @override
  String get labAddAddress => 'Adres ekle';

  @override
  String get labAdded => 'Eklendi';

  @override
  String get labAvailableSlots => 'Müsait randevular';

  @override
  String get labBookFailed => 'Randevunuz ayırtılamadı. Lütfen tekrar deneyin.';

  @override
  String get labBooked =>
      'Tahlil ayırtıldı. Seçtiğiniz randevuda bir flebotomist size gelecek.';

  @override
  String get labCatalogSubtitle => 'Evden numune alımı';

  @override
  String get labCatalogTitle => 'Tahlil randevusu alın';

  @override
  String labChooseSlotCount(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'Randevu seçin · $count tahlil',
      one: 'Randevu seçin · 1 tahlil',
    );
    return '$_temp0';
  }

  @override
  String get labCollectionAddress => 'Numune alım adresi';

  @override
  String get labEmptyCatalog => 'Şu anda kullanılabilir tahlil yok.';

  @override
  String get labHomeCollectionBody =>
      'Bir flebotomist seçtiğiniz randevuda sizi ziyaret eder.';

  @override
  String get labHomeCollectionTitle => 'Ücretsiz evden numune alımı';

  @override
  String get labIndividualTests => 'Bireysel tahliller';

  @override
  String get labLoadError =>
      'Tahliller yüklenemedi. Bağlantınızı kontrol edip tekrar deneyin.';

  @override
  String get labNoAddresses => 'Henüz kayıtlı adres yok.';

  @override
  String get labNoFasting => 'Aç kalmaya gerek yok';

  @override
  String labNoResults(String query) {
    return '\"$query\" ile eşleşen tahlil yok.';
  }

  @override
  String labParameters(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count parametre',
      one: '1 parametre',
    );
    return '$_temp0';
  }

  @override
  String get labPopularPackages => 'Popüler paketler';

  @override
  String labReportIn(String time) {
    return 'Sonuç $time';
  }

  @override
  String get labSearchHint => 'Tahlil ara, örn. tam kan sayımı, tiroid…';

  @override
  String labSlotLabel(String day, String time) {
    return '$day · $time';
  }

  @override
  String get labSlotPassed => 'O randevu geçti. Lütfen başka bir tane seçin.';

  @override
  String get labSlotTitle => 'Randevu seçin';

  @override
  String get labStepLoadError =>
      'Adresleriniz ve ödeme yöntemleriniz yüklenemedi.';

  @override
  String get patientAddFailed => 'Bu kişi eklenemedi. Lütfen tekrar deneyin.';

  @override
  String get patientAddMember => 'Üye ekle';

  @override
  String get patientAddTitle => 'Aile üyesi ekle';

  @override
  String get patientMyself => 'Kendim';

  @override
  String get patientName => 'Ad';

  @override
  String get patientNameHint => 'Ad soyad';

  @override
  String get patientRelation => 'Yakınlık';

  @override
  String get patientRelationChild => 'Çocuk';

  @override
  String get patientRelationOther => 'Diğer';

  @override
  String get patientRelationParent => 'Ebeveyn';

  @override
  String get patientRelationSpouse => 'Eş';

  @override
  String get patientWhoFor => 'Bu kimin için?';

  @override
  String get payRefunded => 'Bu ödeme iade edildi.';

  @override
  String get payStillProcessing => 'Ödemeniz hâlâ işleniyor.';

  @override
  String get payWith => 'Şununla öde';

  @override
  String get rxApproveAndPay => 'Onayla ve öde';

  @override
  String get rxDropzoneBody =>
      'Net fotoğraf veya PDF · JPG, PNG · 10 MB\'a kadar';

  @override
  String get rxExpiredBody =>
      'Tekrar sipariş vermek için yeni bir reçete yükleyin.';

  @override
  String get rxExpiredTitle => 'Bu reçetenin süresi doldu';

  @override
  String get rxFiles => 'Dosyalar';

  @override
  String rxFilesAdded(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count dosya eklendi',
      one: '1 dosya eklendi',
    );
    return '$_temp0';
  }

  @override
  String rxFilesCount(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count dosya',
      one: '1 dosya',
    );
    return '$_temp0';
  }

  @override
  String rxForPatient(String name) {
    return '$name için';
  }

  @override
  String get rxGallery => 'Galeri';

  @override
  String get rxHow1Body =>
      'Doktorunuzdan bir fotoğraf çekin veya dosya ekleyin.';

  @override
  String get rxHow2Body =>
      'Lisanslı bir eczacı dozu kontrol eder ve fiyatı onaylar.';

  @override
  String get rxHow2Title => 'Eczacı inceler';

  @override
  String get rxHow3Body =>
      'Size fiyat teklifini gönderiyoruz — siparişinizi hazırlamadan önce onaylıyorsunuz.';

  @override
  String get rxHow4Body => 'Adresinize gizli teslimat.';

  @override
  String get rxHow4Title => 'Kapınıza teslim edilir';

  @override
  String get rxHowItWorks => 'Nasıl çalışır';

  @override
  String get rxListEmptyBody =>
      'Bir reçete yükleyin, bir eczacı inceleyip size fiyat teklifi gönderecek.';

  @override
  String get rxListEmptyTitle => 'Henüz reçete yok';

  @override
  String rxListItemTitle(String id) {
    return 'Reçete #$id';
  }

  @override
  String get rxListTitle => 'Reçetelerim';

  @override
  String get rxLoadError =>
      'Reçeteleriniz yüklenemedi. Bağlantınızı kontrol edip tekrar deneyin.';

  @override
  String get rxPayStartFailed => 'Ödeme başlatılamadı. Lütfen tekrar deneyin.';

  @override
  String get rxPaymentConfirmed => 'Ödeme onaylandı. Eczane siparişiniz yolda.';

  @override
  String get rxPharmacistQuote => 'Eczacı fiyat teklifi';

  @override
  String get rxPrivacyNote =>
      'Reçeteniz özeldir. Yalnızca atanan eczacı görebilir.';

  @override
  String rxQuoteAmount(String amount) {
    return 'Teklif: $amount';
  }

  @override
  String get rxRejectedTitle => 'Karşılanamadı';

  @override
  String get rxSendToPharmacist => 'Eczacıya gönder';

  @override
  String get rxStatusApproved => 'Onaylandı';

  @override
  String get rxStatusExpired => 'Süresi doldu';

  @override
  String get rxStatusLoadError => 'Bu reçete yüklenemedi.';

  @override
  String get rxStatusQuoted => 'Teklif hazır';

  @override
  String get rxStatusRejected => 'Reddedildi';

  @override
  String get rxStatusSubmitted => 'Gönderildi';

  @override
  String get rxStatusTitle => 'Reçete durumu';

  @override
  String get rxStatusUnderReview => 'Eczacı inceliyor';

  @override
  String get rxStepApprovedBody => 'Siparişiniz teslimat için hazırlanıyor.';

  @override
  String get rxStepQuotedBody =>
      'Siparişinizi onaylamak için onaylayın ve ödeyin.';

  @override
  String get rxStepReviewBody => 'Doz ve stok durumu kontrol ediliyor.';

  @override
  String get rxStepSubmittedBody => 'Bir eczacı kısa süre içinde inceleyecek.';

  @override
  String get rxSubmitFailed =>
      'Reçeteniz gönderilemedi. Lütfen tekrar deneyin.';

  @override
  String get rxTakePhoto => 'Fotoğraf çek';

  @override
  String get rxUploadCta => 'Reçete yükle';

  @override
  String get rxUploadSubtitle => 'Lisanslı bir eczacı tarafından incelenir';

  @override
  String get rxUploadTitle => 'Reçeteyle sipariş ver';

  @override
  String get rxUploadYourRx => 'Reçetenizi yükleyin';

  @override
  String get rxViewMyOrders => 'Siparişlerimi görüntüle';

  @override
  String get rxViewOrder => 'Siparişi görüntüle';

  @override
  String labConfirmBooking(String total) {
    return 'Randevuyu onayla · $total';
  }

  @override
  String get trackingUnpaidTitle => 'Ödeme tamamlanmadı';

  @override
  String get trackingUnpaidBody => 'Siparişiniz kaydedildi ama henüz ödenmedi.';

  @override
  String get trackingPayNow => 'Şimdi öde';

  @override
  String get trackingPaymentReceived => 'Ödeme alındı.';

  @override
  String get trackingChooseMethod => 'Bir ödeme yöntemi seçin';

  @override
  String get homeSetDeliveryLocation => 'Teslimat konumunu belirle';

  @override
  String get homeDeliverTo => 'Teslimat adresi';

  @override
  String get homeNotifications => 'Bildirimler';

  @override
  String get homeSearchEverything => 'Her şeyi ara';

  @override
  String get homeSnapToShop => 'Fotoğrafla al';

  @override
  String get homeWhatDoYouNeed => 'Neye ihtiyacınız var?';

  @override
  String get homePopularNearYou => 'Yakınınızda popüler';

  @override
  String get homeOrderAgain => 'Tekrar sipariş ver';

  @override
  String get homeMyOrders => 'Siparişlerim';

  @override
  String homeDeliveryFeeAmount(String amount) {
    return '$amount teslimat';
  }

  @override
  String get homeLoadFailedTitle => 'Akışınızı yükleyemedik';

  @override
  String get homeLoadFailedBody =>
      'İnternet bağlantınızı kontrol edip tekrar deneyin.';

  @override
  String get homeEmptyNoLocationTitle => 'Teslimat konumunuzu belirleyin';

  @override
  String get homeEmptyNoLocationBody =>
      'Bize nerede olduğunuzu söyleyin, size ulaşabilecek mağazaları ve ürünleri gösterelim.';

  @override
  String get homeEmptyNoStoresTitle => 'Yakında mağaza yok';

  @override
  String get homeEmptyNoStoresBody =>
      'Şu anda bu bölgeye hiçbir yer teslimat yapmıyor. Yakında tekrar kontrol edin veya başka bir adres deneyin.';

  @override
  String get homeEmptyChooseLocation => 'Konum seç';

  @override
  String get homeChangeLocation => 'Teslimat konumunu değiştir';

  @override
  String get homeThisAddress => 'bu adres';

  @override
  String get homeNoCoverageTitle => 'Buraya henüz teslimat yapmıyoruz';

  @override
  String homeNoCoverageBody(String location) {
    return '$location adresine henüz teslimat yapmıyoruz. Hizmet verdiğimiz bir bölgede adres seçin.';
  }

  @override
  String homeNoCoverageBodyBrand(String app, String location) {
    return '$app $location adresine henüz teslimat yapmıyor. Hizmet verdiğimiz bir bölgede adres seçin.';
  }

  @override
  String get homeModuleGrocery => 'Market';

  @override
  String get homeModulePharmacy => 'Eczane';

  @override
  String get homeModuleShops => 'Mağazalar';

  @override
  String get homeModuleParcel => 'Kargo gönder';

  @override
  String get homeModuleFoodSubtitle => 'Yakınınızdaki restoranlar';

  @override
  String get homeModuleGrocerySubtitle => 'Taze ve günlük ihtiyaçlar';

  @override
  String get homeModulePharmacySubtitle => 'İlaç ve sağlık';

  @override
  String get homeModuleShopsSubtitle => 'Geri kalan her şey';

  @override
  String get homeModuleParcelSubtitle => 'Şehir içi kargo gönderin';

  @override
  String get homeComingSoon => 'Yakında';

  @override
  String get homeModuleComingSoonBody =>
      'Bu hizmet henüz bölgenizde mevcut değil.';

  @override
  String homeModuleOnTheWay(String module) {
    return '$module yolda';
  }

  @override
  String get homeAddressNeedsPin =>
      'Bu adres için harita konumu gerekiyor. Lütfen tekrar ekleyin.';

  @override
  String get homeNoSavedAddresses =>
      'Henüz kayıtlı adres yok. Başlamak için bir tane ekleyin.';

  @override
  String get homeAddNewAddress => 'Yeni adres ekle';

  @override
  String get homeAddressDefault => 'Varsayılan';

  @override
  String get homeAddressActive => 'Aktif';

  @override
  String get homeCartOutOfZoneTitle => 'Bazı sepetler buraya teslim edilemiyor';

  @override
  String homeCartOutOfZoneBody(String stores) {
    return '$stores yeni adresinize teslimat yapmıyor. Bu ürünler sepetinizden kaldırılsın mı?';
  }

  @override
  String get homeCartOutOfZoneKeep => 'Şimdilik tut';

  @override
  String get homeCartOutOfZoneRemove => 'Kaldır';

  @override
  String get grocerySearchHint => 'Market ürünü ara';

  @override
  String get grocerySearchProducts => 'Ürün ara';

  @override
  String groceryStoreName(String app) {
    return '$app Market';
  }

  @override
  String groceryDeliveryIn(String eta) {
    return '$eta içinde teslimat';
  }

  @override
  String get groceryChange => 'Değiştir';

  @override
  String get groceryShopByCategory => 'Kategoriye göre alışveriş';

  @override
  String get groceryHighlightsTitle => 'Haftanın öne çıkanları';

  @override
  String get groceryBrandAisleTitle => 'Taze seçimler';

  @override
  String get groceryBestSellers => 'Yakınınızdaki çok satanlar';

  @override
  String get groceryFreeDeliveryUnlocked => 'Ücretsiz teslimat kazandınız';

  @override
  String groceryAddForFreeDelivery(String amount) {
    return 'Ücretsiz teslimat için $amount daha ekleyin';
  }

  @override
  String groceryItemCount(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count ürün',
      one: '1 ürün',
    );
    return '$_temp0';
  }

  @override
  String get groceryAisleEmpty => 'Bu reyonda henüz ürün yok.';

  @override
  String get groceryAisleLoadFailed =>
      'Bu reyonu yükleyemedik. Bağlantınızı kontrol edip tekrar deneyin.';

  @override
  String grocerySearchIn(String category) {
    return '$category içinde ara';
  }

  @override
  String get pharmacySearchHint => 'İlaç ve sağlık ürünü ara';

  @override
  String get pharmacyRxTitle => 'Reçeteyle sipariş ver';

  @override
  String get pharmacyRxBody =>
      'Reçetenizi yükleyin — lisanslı bir eczacı hazırlayıp teslim eder.';

  @override
  String get pharmacyMyPrescriptions => 'Reçetelerim';

  @override
  String get pharmacyFindMedicine => 'İlaç bul';

  @override
  String get pharmacyConsultDoctor => 'Doktora danışın';

  @override
  String get pharmacyBookLabTest => 'Tahlil randevusu alın';

  @override
  String get pharmacyShopByNeed => 'Sağlık ihtiyacına göre alışveriş';

  @override
  String get pharmacyWellness => 'Sağlık temelleri';

  @override
  String get pharmacyVitamins => 'Vitaminler ve takviyeler';

  @override
  String get pharmacyColdFlu => 'Soğuk algınlığı ve grip bakımı';

  @override
  String get pharmacyPainRelief => 'Ağrı kesiciler';

  @override
  String get pharmacyAssuranceTitle => 'Orijinal ilaçlar.';

  @override
  String get pharmacyAssuranceBody =>
      'Her sipariş lisanslı bir eczacı tarafından kontrol edilir.';

  @override
  String get shopsSearchHint => 'Ürün ve marka ara';

  @override
  String get shopsCategories => 'Kategoriler';

  @override
  String get shopsTopStores => 'En iyi mağazalar';

  @override
  String get shopsAllShops => 'Tüm mağazalar';

  @override
  String get shopsNoneNearby => 'Yakında henüz mağaza yok';

  @override
  String get shopsLoadFailed =>
      'Mağazaları yükleyemedik. Bağlantınızı kontrol edip tekrar deneyin.';

  @override
  String get parcelSubtitle => 'Kapıdan kapıya kurye';

  @override
  String get parcelTrackLast => 'Son kargonuzu kontrol edin';

  @override
  String get parcelChooseVehicle => 'Bir araç seçin';

  @override
  String get parcelPackageDetails => 'Paket detayları';

  @override
  String get parcelPickupFrom => 'Teslim alma noktası';

  @override
  String get parcelPickupFromTitle => 'Teslim alma noktası';

  @override
  String get parcelLocatingPickup => 'Konumunuz bulunuyor…';

  @override
  String get parcelAddPickup => 'Bir teslim alma adresi ekleyin';

  @override
  String get parcelDropOffAt => 'Teslim noktası';

  @override
  String get parcelDropOffTitle => 'Teslim noktası';

  @override
  String get parcelAddDestination => 'Bir varış adresi ekleyin';

  @override
  String get parcelContents => 'İçerik';

  @override
  String get parcelContentsHint => 'Belgeler, yiyecek, elektronik…';

  @override
  String get parcelEstFare => 'Tahmini ücret';

  @override
  String parcelDistanceKm(String distance) {
    return '$distance km';
  }

  @override
  String parcelDistanceMi(String distance) {
    return '$distance mil';
  }

  @override
  String get parcelFindCourier => 'Kurye bul';

  @override
  String get parcelPhotoUploadFailed =>
      'Fotoğraf yüklenemedi. Kaldırın veya tekrar deneyin.';

  @override
  String get parcelRequestFailed =>
      'Kurye talep edilemedi. Lütfen tekrar deneyin.';

  @override
  String get parcelAddressSearchFailed =>
      'Adres araması başarısız oldu. Bağlantınızı kontrol edip tekrar deneyin.';

  @override
  String get parcelVehicleBike => 'Motosiklet';

  @override
  String get parcelVehicleCar => 'Araba';

  @override
  String get parcelVehicleVan => 'Minivan';

  @override
  String parcelUpToKg(int kg) {
    return '≤ $kg kg';
  }

  @override
  String get parcelWeightUpTo1 => '≤ 1 kg';

  @override
  String get parcelWeight1To5 => '1–5 kg';

  @override
  String get parcelWeight5To20 => '5–20 kg';

  @override
  String get parcelWeightOver20 => '20+ kg';

  @override
  String get parcelCategoryDocuments => 'Belgeler';

  @override
  String get parcelCategoryFood => 'Yiyecek';

  @override
  String get parcelCategoryElectronics => 'Elektronik';

  @override
  String get parcelCategoryClothing => 'Giyim';

  @override
  String get parcelCategoryGifts => 'Hediyeler';

  @override
  String get parcelCategoryOther => 'Diğer';

  @override
  String get parcelWhatSending => 'Ne gönderiyorsunuz?';

  @override
  String get parcelDescribeContents => 'İçeriği açıklayın';

  @override
  String get parcelDescribeHint =>
      'örn. yasal belgeler içeren 2 mühürlü zarf, dik tutulmalı.';

  @override
  String get parcelApproxWeight => 'Yaklaşık ağırlık';

  @override
  String get parcelDeclaredValue => 'Beyan edilen değer';

  @override
  String get parcelHandling => 'Taşıma';

  @override
  String get parcelFragileTitle => 'Kırılacak eşya — dikkatli taşıyın';

  @override
  String get parcelFragileBody => 'Kuryeye dik ve güvenli tutması söylenir.';

  @override
  String get parcelAddPhoto => 'Fotoğraf ekle';

  @override
  String get parcelSaveDetails => 'Detayları kaydet';

  @override
  String get parcelStatusSearching => 'Size bir kurye buluyoruz';

  @override
  String get parcelStatusAssigned => 'Bir kurye yolda';

  @override
  String get parcelStatusPickedUp => 'Kargonuz teslim alındı';

  @override
  String get parcelStatusDelivered => 'Kargonuz teslim edildi';

  @override
  String get parcelStatusCancelled => 'Bu talep iptal edildi';

  @override
  String get parcelStatusLoadFailed => 'Bu talebi yükleyemedik';

  @override
  String get parcelSearchingBody =>
      'Bir kurye kargonuzu kabul ettiğinde bildirim alacaksınız.';

  @override
  String get parcelStatusPullToRefresh => 'Durumu yenilemek için aşağı çekin.';

  @override
  String get parcelStatusStale =>
      'Yenilenemedi — son bilinen durum gösteriliyor.';

  @override
  String get parcelDropOff => 'Teslim noktası';

  @override
  String get parcelVehicle => 'Araç';

  @override
  String get parcelCourier => 'Kurye';

  @override
  String get parcelFare => 'Ücret';

  @override
  String get foodRestaurantNotFound => 'Bu restoran artık mevcut değil.';

  @override
  String get storePausedTitle => 'Şu anda sipariş almıyor';

  @override
  String storePausedBody(String store) {
    return '$store yeni siparişleri durdurdu. Göz atabilir, geri döndüklerinde sipariş verebilirsiniz.';
  }

  @override
  String get optStockOutOfStock => 'Stokta yok';

  @override
  String optStockLeft(int count) {
    return '$count adet kaldı';
  }

  @override
  String optStockOnlyLeft(int count, String name) {
    return '$name ürününden sadece $count adet kaldı';
  }

  @override
  String get optStockLimitTitle => 'Miktar sınırlı';

  @override
  String optStockChipOut(String name) {
    return '$name · Stokta yok';
  }

  @override
  String get hoursOpeningHours => 'Çalışma saatleri';

  @override
  String get hoursShowSchedule => 'Çalışma saatlerini göster';

  @override
  String get hoursHideSchedule => 'Çalışma saatlerini gizle';

  @override
  String get hoursClosed => 'Kapalı';

  @override
  String get hoursOpen24h => '24 saat açık';

  @override
  String get hoursOpenNow => 'Şu anda açık';

  @override
  String get hoursClosedNowTitle => 'Şu anda kapalı';

  @override
  String hoursOpensTodayAt(String time) {
    return 'Bugün $time saatinde açılıyor';
  }

  @override
  String hoursOpensTomorrowAt(String time) {
    return 'Yarın $time saatinde açılıyor';
  }

  @override
  String hoursOpensDayAt(String day, String time) {
    return '$day günü $time saatinde açılıyor';
  }

  @override
  String get hoursBrowseNote =>
      'Yine de göz atabilir, açıldığında sipariş verebilirsiniz.';

  @override
  String hoursTagOpensAt(String time) {
    return '$time saatinde açılıyor';
  }

  @override
  String get hoursTagOpensTomorrow => 'Yarın açılıyor';

  @override
  String hoursTagOpensDay(String day) {
    return '$day günü açılıyor';
  }

  @override
  String get hoursTagPaused => 'Durduruldu';

  @override
  String hoursStoreClosedTitle(String store) {
    return '$store şu anda kapalı';
  }

  @override
  String get hoursAddWhenOpen => 'Açıldığında ürün ekleyebilirsiniz.';

  @override
  String hoursCartClosedNotice(String store) {
    return '$store şu anda kapalı. Açıldığında bu siparişi verebilirsiniz.';
  }

  @override
  String hoursCartPausedNotice(String store) {
    return '$store yeni siparişleri durdurdu. Geri döndüklerinde bu siparişi verebilirsiniz.';
  }

  @override
  String get hoursCheckoutClosedBody =>
      'Mağaza açılır açılmaz sipariş verme açılır.';

  @override
  String get hoursCheckAgain => 'Tekrar kontrol et';

  @override
  String get hoursNoOpenStores => 'Şu anda açık mağaza yok';

  @override
  String get screenIncreaseQuantity => 'Miktarı artır';

  @override
  String get screenDecreaseQuantity => 'Miktarı azalt';

  @override
  String screenInCart(int count) {
    return 'Sepette $count';
  }

  @override
  String get screenRx => 'Reçete';

  @override
  String get screenOfficialStore => 'Resmi mağaza';

  @override
  String get screenStorePaused => 'Durduruldu';

  @override
  String get screenFreeDeliveryUnlocked =>
      'Ücretsiz teslimatın kilidini açtınız';

  @override
  String screenAddMoreForFreeDelivery(String amount) {
    return 'Ücretsiz teslimat için $amount daha ekleyin';
  }

  @override
  String get screenSoon => 'Yakında';

  @override
  String get screenDismiss => 'Kapat';

  @override
  String screenSlideLabel(int index, int count) {
    return '$count slayttan $index.';
  }

  @override
  String get screenHeaderGreeting => 'Bugün ne istersiniz?';

  @override
  String get screenLoadFailedTitle => 'Bu sayfayı yükleyemedik';

  @override
  String get screenLoadFailedBody =>
      'İnternet bağlantınızı kontrol edip tekrar deneyin.';

  @override
  String get screenRefreshFailed =>
      'Yenilenemedi. Son kaydedilen sürüm gösteriliyor.';

  @override
  String get screenNotFoundTitle => 'Bu sayfa kullanılamıyor';

  @override
  String get screenNotFoundBody =>
      'Sona ermiş veya taşınmış olabilir. Bunun yerine aramayı deneyin.';

  @override
  String get screenEmptyTitle => 'Burada henüz bir şey yok';

  @override
  String get screenEmptyBody =>
      'Bu bölümde şu anda bölgenize teslimat yapan bir şey yok.';

  @override
  String get screenBrowseAisle => 'Tüm ürünlere göz atın';

  @override
  String get screenSearchCategory => 'Bu kategoride ara';

  @override
  String get screenListEmpty => 'Şu anda burada gösterilecek bir şey yok.';

  @override
  String get screenListLoadFailed => 'Bu listeyi yükleyemedik.';

  @override
  String get screenListLoadMoreFailed =>
      'Daha fazlası yüklenemedi. Tekrar denemek için dokunun.';

  @override
  String get screenNoMatches => 'Bu filtrelere uyan mağaza yok.';

  @override
  String screenEndsIn(String time) {
    return '$time içinde bitiyor';
  }

  @override
  String screenCountdownDays(int count) {
    return '${count}g';
  }

  @override
  String screenCountdownHours(int count) {
    return '${count}s';
  }

  @override
  String screenCountdownMinutes(int count) {
    return '${count}d';
  }

  @override
  String screenCountdownSeconds(int count) {
    return '${count}sn';
  }

  @override
  String screenStockLeft(int count) {
    return '$count adet kaldı';
  }

  @override
  String get screenCopyCode => 'Kodu kopyala';

  @override
  String get screenCopied => 'Kopyalandı';

  @override
  String screenCouponCode(String code) {
    return 'Kod $code';
  }

  @override
  String get screenAllAisles => 'Tüm reyonlar';

  @override
  String screenMinOrder(String amount) {
    return 'Min. sipariş $amount';
  }

  @override
  String screenExpires(String date) {
    return '$date tarihinde sona eriyor';
  }

  @override
  String get screenViewOrder => 'Siparişi görüntüle';

  @override
  String get screenChipOpenNow => 'Şu anda açık';

  @override
  String get screenChipFreeDelivery => 'Ücretsiz teslimat';

  @override
  String get screenChipTopRated => 'En çok beğenilen';

  @override
  String get screenChipUnder30 => '30 dakikanın altında';

  @override
  String get screenChipOffers => 'Fırsatlar';

  @override
  String get screenChipNew => 'Yeni';

  @override
  String screenCouponCopied(String code) {
    return '$code kodu kopyalandı. Ödeme sırasında ekleyeceğiz.';
  }

  @override
  String screenCouponCopiedStore(String code, String store) {
    return '$code kodu kopyalandı. $store mağazasından ödeme yaparken ekleyeceğiz.';
  }

  @override
  String get screenPreviewBanner => 'Önizleme — yayında değil';

  @override
  String get screenPreviewInvalidTitle =>
      'Bu önizleme bağlantısının süresi doldu';

  @override
  String get screenPreviewInvalidBody =>
      'Ekran Oluşturucu\'dan yeni bir önizleme oluşturun ve tekrar tarayın.';

  @override
  String reviewPromptTitle(String store) {
    return '$store siparişiniz nasıldı?';
  }

  @override
  String get reviewPromptSubtitle =>
      'Puanınız mağazaya ve diğer alışverişçilere yardımcı olur.';

  @override
  String get reviewPromptNotNow => 'Şimdi değil';

  @override
  String get reviewPromptRateItems => 'Ürünleri de puanla';

  @override
  String get rateItemsTitle => 'Ürünleri puanla';

  @override
  String get rateItemsSubtitle =>
      'İsteğe bağlı — yıldızlarınız her ürünün sayfasında görünür.';

  @override
  String get orderYourRating => 'Puanınız';

  @override
  String get orderRatingStore => 'Mağaza';

  @override
  String get orderRatingDelivery => 'Teslimat';

  @override
  String get cancelReasonTitle => 'Neden iptal ediyorsunuz?';

  @override
  String get cancelReasonSubtitle =>
      'Bu, mağazanın ve bizim daha iyi olmamıza yardımcı olur.';

  @override
  String get cancelReasonChangedMind => 'Fikrimi değiştirdim';

  @override
  String get cancelReasonOrderedByMistake => 'Yanlışlıkla sipariş verdim';

  @override
  String get cancelReasonWrongAddress => 'Yanlış teslimat adresi';

  @override
  String get cancelReasonTakingTooLong => 'Çok uzun sürüyor';

  @override
  String get cancelReasonPaymentIssue => 'Ödeme sorunu';

  @override
  String get cancelReasonFoundElsewhere => 'Daha iyi bir seçenek buldum';

  @override
  String get cancelReasonOther => 'Başka bir neden';

  @override
  String get cancelReasonNoteHint =>
      'Bilmemiz gereken başka bir şey var mı? (isteğe bağlı)';

  @override
  String get cancelReasonNoteRequired => 'Nedeni hakkında biraz bilgi verin.';

  @override
  String get ordersPaymentPending => 'Ödeme bekleniyor';

  @override
  String get ordersPaymentPendingHint =>
      'Bu siparişi mağazaya göndermek için ödeme yapın';

  @override
  String get ordersBadgeRefunded => 'İade edildi';

  @override
  String get ordersBadgePartiallyRefunded => 'Kısmen iade edildi';

  @override
  String get ordersBadgeCashOnDelivery => 'Kapıda ödeme';

  @override
  String get ordersBadgeAwaitingPayment => 'Ödeme bekleniyor';

  @override
  String ordersRefundedAmount(String amount) {
    return '$amount iade edildi';
  }

  @override
  String ordersCancelledBecause(String reason) {
    return 'Neden: $reason';
  }

  @override
  String get ordersDownloadReceipt => 'PDF indir';

  @override
  String get ordersReceiptFailed =>
      'Makbuz oluşturulamadı. Lütfen tekrar deneyin.';

  @override
  String get ordersReceiptPreparing => 'Makbuzunuz hazırlanıyor…';

  @override
  String get trackingCancellationTitle => 'Neden iptal edildi';

  @override
  String get trackingRejectionTitle => 'Mağaza neden reddetti';

  @override
  String get trackingDeliveryProofTitle => 'Teslimat fotoğrafı';

  @override
  String get trackingDeliveryProofBody => 'Kuryeniz tarafından kapıda çekildi.';

  @override
  String get trackingDeliveryProofFailed => 'Fotoğraf yüklenemedi.';

  @override
  String get trackingHistoryTitle => 'Sipariş geçmişi';

  @override
  String get trackingArrivingSoon => 'Yakında geliyor';

  @override
  String get trackingGetHelp => 'Bu sipariş için yardım alın';

  @override
  String get trackingGetHelpHint => 'Eksik ürün, gecikme veya ödeme sorunu';

  @override
  String trackingPaymentRefundedNote(String amount) {
    return '$amount iade edildi.';
  }

  @override
  String get helpWhatsApp => 'WhatsApp';

  @override
  String get helpWhatsAppSubtitle => 'Bizimle sohbet edin';

  @override
  String helpOrderContextTitle(String number) {
    return '$number numaralı sipariş için yardım';
  }

  @override
  String get helpOrderContextBody =>
      'Aşağıdan bize ulaşın, hangi siparişle ilgili olduğunu anlayacağız.';

  @override
  String helpOrderMessage(String number) {
    return 'Merhaba, $number numaralı siparişimle ilgili yardıma ihtiyacım var.';
  }

  @override
  String helpOrderSubject(String number) {
    return 'Sipariş $number';
  }

  @override
  String get helpPoliciesTitle => 'Politikalar';

  @override
  String get helpRefundPolicy => 'İade politikası';

  @override
  String get helpCookiePolicy => 'Çerez politikası';

  @override
  String get chatConsultationTag => 'Doktor konsültasyonu';

  @override
  String get chatLoadEarlier => 'Önceki mesajları yükle';

  @override
  String get notificationsRefreshFailed =>
      'Yenilenemedi. Elimizdeki veriler gösteriliyor.';

  @override
  String get accountDeleteTitle => 'Hesabı sil';

  @override
  String accountDeleteIntro(int days) {
    return 'Onayladıktan $days gün sonra hesabınız silinir. O zamana kadar giriş yapıp iptal edebilirsiniz.';
  }

  @override
  String get accountDeleteIntroNow =>
      'Onayladıktan kısa bir süre sonra hesabınız silinir.';

  @override
  String get accountDeleteWhatGoes => 'Neleri sileriz';

  @override
  String get accountDeleteWhatStays => 'Neleri saklarız';

  @override
  String get accountDeleteBlockedTitle => 'Önce bunları tamamlayın';

  @override
  String accountDeleteWalletWarning(String amount) {
    return 'Cüzdanınızda hâlâ $amount var. Hesabınızı silmek bu bakiyeden vazgeçmeniz anlamına gelir ve sonrasında iade edilemez.';
  }

  @override
  String get accountDeleteWalletConsent =>
      'Cüzdan bakiyemi kaybedeceğimi anlıyorum';

  @override
  String get accountDeleteReasonLabel => 'Neden ayrılıyorsunuz? (isteğe bağlı)';

  @override
  String accountDeleteTypeToConfirm(String word) {
    return 'Onaylamak için $word yazın';
  }

  @override
  String get accountDeleteConfirmWord => 'SİL';

  @override
  String get accountDeleteButton => 'Hesabımı sil';

  @override
  String get accountDeleteCodeTitle => 'Sizin olduğunuzu onaylayın';

  @override
  String accountDeleteCodeBody(String phone) {
    return '$phone numarasına gönderdiğimiz 6 haneli kodu girin.';
  }

  @override
  String get accountDeleteCodeButton => 'Onayla ve sil';

  @override
  String get accountDeletePendingTitle => 'Silme işlemi planlandı';

  @override
  String accountDeletePendingBody(String date) {
    return 'Hesabınız $date tarihinde silinecek. O zamana kadar fikrinizi değiştirebilirsiniz.';
  }

  @override
  String get accountDeleteCancelButton => 'Silme işlemini iptal et';

  @override
  String get accountDeleteCancelled =>
      'Silme işlemi iptal edildi. Hesabınız aktif kalmaya devam ediyor.';

  @override
  String accountDeleteScheduledToast(String date) {
    return 'Hesabınız $date tarihinde silinecek. İptal etmek için o tarihten önce giriş yapın.';
  }

  @override
  String get accountDeleteReauthNeeded =>
      'Tekrar giriş yaparak sizin olduğunuzu onaylayın.';

  @override
  String get accountDeletePromptTitle => 'Hesabınızın silinmesi planlandı';

  @override
  String accountDeletePromptBody(String date) {
    return '$date tarihinde silinecek. Hesabınızı tutmak ister misiniz?';
  }

  @override
  String get accountDeleteKeepButton => 'Hesabımı tut';

  @override
  String get accountDeleteContinueButton => 'Silme işlemine devam et';

  @override
  String get settingsSectionAccount => 'Hesap';

  @override
  String get settingsDeleteAccount => 'Hesabı sil';

  @override
  String get settingsSignInMethods => 'Giriş yöntemleri';

  @override
  String get authLinkPhoneInUse =>
      'Bu telefon numarası başka bir yöntemle giriş yapan bir hesaba ait. Google veya Apple ile giriş yapın, ardından Ayarlar → Giriş yöntemleri altından numarayı ekleyin.';

  @override
  String get authLinkEmailInUse =>
      'Bu e-posta başka bir yöntemle giriş yapan bir hesaba ait. Önce o yöntemle giriş yapın (örneğin telefon numaranızla), ardından Ayarlar → Giriş yöntemleri altından Google veya Apple\'ı ekleyin.';

  @override
  String get authLinkConflict =>
      'Bu giriş yöntemi, üzerinde sipariş veya bakiye bulunan başka bir hesaba zaten ait. İki hesabı birleştirmek için destek ekibiyle iletişime geçin.';

  @override
  String get authLinkAlreadyLinked =>
      'Bu giriş yöntemi zaten hesabınıza bağlı.';

  @override
  String get signInMethodsTitle => 'Giriş yöntemleri';

  @override
  String get signInMethodsIntro =>
      'Aynı hesaba giriş yapmak için başka bir yöntem ekleyin, böylece asla iki ayrı hesabınız olmaz.';

  @override
  String get signInMethodPhone => 'Telefon numarası';

  @override
  String get signInMethodGoogle => 'Google';

  @override
  String get signInMethodApple => 'Apple';

  @override
  String get signInMethodLinked => 'Bağlandı';

  @override
  String get signInMethodAdd => 'Ekle';

  @override
  String get signInMethodAdded => 'Giriş yöntemi eklendi.';

  @override
  String get signInMethodPhoneHint =>
      'Ülke koduyla birlikte telefon numarası, örn. +92 300 1234567';

  @override
  String get signInMethodSendCode => 'Kod gönder';

  @override
  String get signInMethodVerify => 'Doğrula';

  @override
  String get pushPrimerTitle => 'Siparişinizin nerede olduğunu bilin';

  @override
  String get pushPrimerBody =>
      'Siparişiniz onaylandığında, yolda olduğunda ve teslim edildiğinde haberdar olmak için bildirimleri açın.';

  @override
  String get pushPrimerAllow => 'Bildirimleri aç';

  @override
  String get pushPrimerLater => 'Şimdi değil';

  @override
  String get routeNotFoundBody =>
      'Bağlantı güncel olmayabilir. Alışverişe devam etmek için ana sayfaya dönün.';

  @override
  String get routeNotFoundHome => 'Ana sayfaya git';

  @override
  String cartItemOutOfStock(String title) {
    return '$title şu anda stokta yok.';
  }

  @override
  String get catalogAll => 'Tümü';

  @override
  String get foodMenuSearchHint => 'Bu menüde ara';

  @override
  String get foodMenuLoadFailed => 'Menü yüklenemedi.';

  @override
  String foodMenuNoResults(String query) {
    return '“$query” ile eşleşen yemek yok';
  }

  @override
  String get foodSoldOut => 'Tükendi';

  @override
  String get storeSearchHint => 'Bu mağazada ara';

  @override
  String storeSearchNoResults(String query) {
    return '“$query” ile eşleşen ürün yok';
  }

  @override
  String get promoEnded => 'Bu teklif sona erdi';

  @override
  String promoStartsIn(String time) {
    return '$time içinde başlıyor';
  }

  @override
  String promoEndsIn(String time) {
    return '$time içinde sona eriyor';
  }

  @override
  String get cartIssueUnavailable =>
      'Artık mevcut değil — ödeme yapmak için kaldırın';

  @override
  String get cartIssueOutOfStock => 'Stokta yok — ödeme yapmak için kaldırın';

  @override
  String get cartIssueOptionUnavailable =>
      'Seçtiğiniz bir seçenek artık mevcut değil';

  @override
  String cartIssueOnlyLeft(int count) {
    return 'Sadece $count adet kaldı — miktarı azaltın';
  }

  @override
  String cartIssuePriceChanged(String price) {
    return 'Fiyat güncellendi (önceki: $price)';
  }

  @override
  String get cartFixItemsToCheckout =>
      'Ödeme yapmak için yukarıda işaretlenen ürünleri düzeltin';

  @override
  String ordersReorderSomeUnavailable(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count ürün artık mevcut değil ve çıkarıldı',
      one: '1 ürün artık mevcut değil ve çıkarıldı',
    );
    return '$_temp0';
  }

  @override
  String get snapTooManyRequests =>
      'Art arda çok fazla arama yaptınız. Bir dakika bekleyip tekrar deneyin.';

  @override
  String get snapUnavailableTitle => 'Fotoğrafla arama kullanılamıyor';

  @override
  String get snapUnavailableBody => 'Bunun yerine aradığınızı yazın.';

  @override
  String get snapSearchByName => 'Ada göre ara';

  @override
  String get foodSearchDishes => 'Yemekler';

  @override
  String engCouponCopied(String code) {
    return '$code kodu kopyalandı — bir sonraki ödemenizde otomatik doldurulacak';
  }

  @override
  String get engCouponEnded => 'Sona erdi';

  @override
  String get engCouponExpired => 'Süresi doldu';

  @override
  String engCouponExpires(String date) {
    return '$date tarihine kadar geçerli';
  }

  @override
  String engCouponMaxDiscount(String amount) {
    return '$amount tutarına kadar indirim';
  }

  @override
  String engCouponMinSpend(String amount) {
    return 'Min. sipariş $amount';
  }

  @override
  String get engCouponReferral => 'Davet ödülü';

  @override
  String get engCouponUse => 'Kullan';

  @override
  String get engCouponUsed => 'Kullanıldı';

  @override
  String get engCouponsEmptyBody =>
      'Arkadaşlarınızı davet ederek kazandığınız veya size gönderdiğimiz kuponlar burada görünür.';

  @override
  String get engCouponsEmptyTitle => 'Henüz kupon yok';

  @override
  String get engCouponsTitle => 'Kuponlarım';

  @override
  String get engFavouriteAdd => 'Favorilere ekle';

  @override
  String get engFavouriteFailed =>
      'Favorileriniz güncellenemedi. Lütfen tekrar deneyin.';

  @override
  String get engFavouriteRemove => 'Favorilerden kaldır';

  @override
  String get engFavouriteSignIn => 'Favorilerinizi kaydetmek için giriş yapın';

  @override
  String get engFavourites => 'Favoriler';

  @override
  String get engFavouritesEmptyItemsBody =>
      'Daha sonra burada bulmak için herhangi bir üründeki kalbe dokunun.';

  @override
  String get engFavouritesEmptyItemsTitle => 'Henüz kaydedilmiş ürün yok';

  @override
  String get engFavouritesEmptyStoresBody =>
      'Yakınınızda tutmak için bir mağaza veya restorandaki kalbe dokunun.';

  @override
  String get engFavouritesEmptyStoresTitle => 'Henüz kaydedilmiş mağaza yok';

  @override
  String get engFavouritesItems => 'Ürünler';

  @override
  String get engFavouritesStores => 'Mağazalar';

  @override
  String get engPromoSaveFailed =>
      'Promosyon ayarınız kaydedilemedi. Lütfen tekrar deneyin.';

  @override
  String engPromotionShareText(String name, String url) {
    return 'Bu teklife göz atın: $name\\n$url';
  }

  @override
  String get engReferralApplied =>
      'Kod uygulandı! Ödülünüz ilk siparişiniz teslim edildikten sonra ulaşır.';

  @override
  String get engReferralCodeHint => 'Arkadaşın davet kodu';

  @override
  String get engReferralEarned => 'Kazanıldı';

  @override
  String get engReferralFieldLabel => 'Davet kodu (isteğe bağlı)';

  @override
  String get engReferralHaveCode => 'Bir arkadaşının kodu var mı?';

  @override
  String engReferralHeadlineReward(String reward) {
    return 'İlk siparişi teslim edilen her arkadaşınız için $reward kazanın.';
  }

  @override
  String get engReferralInvited => 'Katılan arkadaşlar';

  @override
  String engReferralMinOrder(String amount) {
    return 'İlk siparişlerinin en az $amount olması gerekir.';
  }

  @override
  String get engReferralNothing => 'hiçbir şey';

  @override
  String get engReferralPaused => 'Davet ödülleri şu anda duraklatıldı.';

  @override
  String get engReferralRedeemedClosed =>
      'Girdiğiniz davet kodu bir ödül kazandıramaz.';

  @override
  String get engReferralRedeemedPending =>
      'Bir arkadaşının kodunu girdiniz — ödülünüz ilk siparişiniz teslim edildikten sonra ulaşır.';

  @override
  String get engReferralRedeemedRewarded =>
      'Davet ödülünüzü aldınız. Katıldığınız için teşekkürler!';

  @override
  String get engReferralRewarded => 'Ödüllendirildi';

  @override
  String engReferralShareWithLink(String app, String code, String url) {
    return '$app uygulamasında bana katıl! Kayıt olurken $code kodumu kullan: $url';
  }

  @override
  String engReferralShareWithReward(
      String app, String code, String reward, String url) {
    return '$app uygulamasında bana katıl ve $reward kazan! Kayıt olurken $code kodumu kullan: $url';
  }

  @override
  String get engReferralStep3NoRewards =>
      'Bölgenizde geçerli davet ödülleri, ilk siparişleri teslim edildiğinde eklenir.';

  @override
  String engReferralStep3Rewards(String referrer, String referred) {
    return 'İlk siparişleri teslim edilip ödendiğinde siz $referrer, onlar $referred kazanır.';
  }

  @override
  String get engReportBody =>
      'Sorunu bize anlatın. Ekibimiz her bildirimi inceler.';

  @override
  String get engReportFake => 'Sahte veya yanıltıcı';

  @override
  String get engReportIrrelevant => 'Bu ürün veya mağazayla ilgili değil';

  @override
  String get engReportNoteHint => 'Ayrıntı ekleyin (isteğe bağlı)';

  @override
  String get engReportOffensive => 'Saldırgan veya kaba';

  @override
  String get engReportOther => 'Başka bir şey';

  @override
  String get engReportPersonalInfo => 'Kişisel bilgi paylaşıyor';

  @override
  String get engReportSend => 'Bildirimi gönder';

  @override
  String get engReportSignIn =>
      'Bir değerlendirmeyi bildirmek için giriş yapın';

  @override
  String get engReportSpam => 'Spam veya reklam';

  @override
  String get engReportThanks => 'Teşekkürler — ekibimiz inceleyecek.';

  @override
  String get engReportTitle => 'Değerlendirmeyi bildir';

  @override
  String get engReviewAnonymous => 'Müşteri';

  @override
  String engReviewCount(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count değerlendirme',
      one: '1 değerlendirme',
      zero: 'Değerlendirme yok',
    );
    return '$_temp0';
  }

  @override
  String get engReviewMore => 'Daha fazla';

  @override
  String engReviewPhoto(int index, int count) {
    return 'Fotoğraf $index / $count';
  }

  @override
  String get engReviewReport => 'Bildir';

  @override
  String get engReviewReported => 'Bildirildi';

  @override
  String get engReviewSellerReply => 'Mağazanın yanıtı';

  @override
  String get engReviewSortHighest => 'En yüksek';

  @override
  String get engReviewSortLowest => 'En düşük';

  @override
  String get engReviewSortNewest => 'En yeni';

  @override
  String get engReviewSortPhotos => 'Fotoğraflı';

  @override
  String engReviewStarsFilter(int stars) {
    return '$stars yıldız';
  }

  @override
  String engReviewStarsShare(int stars, int count) {
    return '$stars yıldız: $count';
  }

  @override
  String get engReviewsEmpty => 'Henüz değerlendirme yok';

  @override
  String get engReviewsNoneMatch => 'Bu filtreyle eşleşen değerlendirme yok.';

  @override
  String engReviewsSeeAll(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count değerlendirmenin tümünü gör',
      one: '1 değerlendirmeyi gör',
    );
    return '$_temp0';
  }

  @override
  String get engReviewsTitle => 'Puanlar ve değerlendirmeler';

  @override
  String get consultCancelBooking => 'Randevuyu iptal et';

  @override
  String get consultDoctorNotes => 'Doktor notları';

  @override
  String get consultListEmptyBody =>
      'Onaylı bir doktorla sohbet randevusu alın, burada görünsün.';

  @override
  String get consultListEmptyTitle => 'Henüz konsültasyon yok';

  @override
  String get consultListLoadError =>
      'Konsültasyonlarınız yüklenemedi. Bağlantınızı kontrol edip tekrar deneyin.';

  @override
  String get consultListTitle => 'Konsültasyonlarım';

  @override
  String get consultOpenChat => 'Sohbeti aç';

  @override
  String consultPayNow(String fee) {
    return 'Şimdi öde · $fee';
  }

  @override
  String get consultPaymentProcessing =>
      'Ödemeniz hâlâ işleniyor. Onaylanır onaylanmaz konsültasyonunuz açılır.';

  @override
  String get consultStatusCancelled => 'İptal edildi';

  @override
  String get consultStatusCompleted => 'Tamamlandı';

  @override
  String get consultStatusInProgress => 'Devam ediyor';

  @override
  String get consultStatusPaid => 'Ödendi';

  @override
  String get consultStatusPending => 'Ödeme bekleniyor';

  @override
  String doctorNoResults(String query) {
    return '\"$query\" ile eşleşen doktor yok.';
  }

  @override
  String get doctorSearchHint => 'Doktor veya uzmanlık alanı ara';

  @override
  String get labAwaitingPayment => 'Ödeme bekleniyor';

  @override
  String get labBookingDetailTitle => 'Laboratuvar randevusu';

  @override
  String get labBookingsEmptyBody =>
      'Bir tahlil randevusu alın, bir flebotomist numuneyi evden alsın.';

  @override
  String get labBookingsEmptyTitle => 'Henüz laboratuvar randevusu yok';

  @override
  String get labBookingsLoadError =>
      'Laboratuvar randevularınız yüklenemedi. Bağlantınızı kontrol edip tekrar deneyin.';

  @override
  String get labBookingsTitle => 'Laboratuvar randevularım';

  @override
  String get labCancelBooking => 'Randevuyu iptal et';

  @override
  String get labCancelConfirm =>
      'Bu randevu iptal edilsin mi? Varsa ödeme iade edilir.';

  @override
  String get labCancelReason => 'Neden';

  @override
  String get labCancelled => 'Randevu iptal edildi.';

  @override
  String get labChangeCutoff =>
      'Randevular, ziyaretten 2 saat öncesine kadar değiştirilebilir veya iptal edilebilir.';

  @override
  String get labInstructions => 'Talimatlar';

  @override
  String get labInstructionsHint => 'örn. Kapı kodu, saat 20:00\'den beri aç';

  @override
  String get labInstructionsLabel => 'Ziyaret için talimatlar (isteğe bağlı)';

  @override
  String get labNoSlots => 'Önümüzdeki birkaç günde boş numune alım saati yok.';

  @override
  String get labPaid => 'Ödeme onaylandı. Randevunuz kesinleşti.';

  @override
  String labPayWith(String method) {
    return '$method ile öde';
  }

  @override
  String get labReschedule => 'Saati değiştir';

  @override
  String labRescheduled(String slot) {
    return 'Randevu $slot saatine taşındı.';
  }

  @override
  String get labSlotFull => 'Dolu';

  @override
  String get labSlotsLoadError => 'Uygun saatler yüklenemedi.';

  @override
  String get labTests => 'Tahliller';

  @override
  String labTimezoneNote(String zone) {
    return 'Saatler laboratuvarın yerel saatidir ($zone).';
  }

  @override
  String get payCheckAgain => 'Tekrar kontrol et';

  @override
  String get payCheckFailed =>
      'Ödeme kontrol edilemedi. Lütfen tekrar deneyin.';

  @override
  String get payCheckLater => 'Daha sonra kontrol ederim';

  @override
  String get payProcessingBody =>
      'Ödeme sağlayıcısı henüz onaylamadı. Tekrar ödeme yapmayın — onaylanır onaylanmaz burayı güncelleyeceğiz.';

  @override
  String get payProcessingTitle => 'Ödeme işleniyor';

  @override
  String get rxActionFailed => 'Bir şeyler ters gitti. Lütfen tekrar deneyin.';

  @override
  String get rxAnyNearbyBody =>
      'Yakınınızdaki ilk değerlendiren eczane teklifi gönderir.';

  @override
  String get rxAnyNearbyPharmacy => 'Yakındaki herhangi bir eczane';

  @override
  String get rxAwaitingQuote => 'Eczane teklifinizi hazırlıyor.';

  @override
  String get rxCheckoutAdd => 'Ekle';

  @override
  String get rxCheckoutAddPhotos =>
      'Veya yeni bir reçetenin fotoğraflarını ekleyin';

  @override
  String get rxCheckoutNeeded =>
      'Bazı ürünler için reçete gerekiyor. Eklemek için dokunun.';

  @override
  String get rxCheckoutNeededBody =>
      'Yüklediğiniz bir reçeteyi seçin veya fotoğraf ekleyin. Eczane, siparişinizi hazırlamadan önce bunu kontrol eder.';

  @override
  String get rxCheckoutPickerEmpty =>
      'Kullanabileceğiniz reçete henüz yok — aşağıdan fotoğraf ekleyin.';

  @override
  String get rxCheckoutPickerTitle => 'Reçete ekle';

  @override
  String rxCheckoutSelected(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count reçete eklendi',
      one: '1 reçete eklendi',
    );
    return '$_temp0';
  }

  @override
  String get rxCheckoutUploadFailed =>
      'Reçete fotoğraflarınız yüklenemedi. Lütfen tekrar deneyin.';

  @override
  String get rxHow3BodyQuote =>
      'Eczane rafındaki ürünlerden bir teklif gönderir — herhangi bir sipariş gibi ödeme yaparsınız.';

  @override
  String get rxHow3Title => 'Teklifi inceleyin';

  @override
  String get rxLinkedOrders => 'Siparişler';

  @override
  String get rxNotesHint => 'örn. Bir aylık ihtiyacım var';

  @override
  String get rxNotesLabel => 'Eczacı için not (isteğe bağlı)';

  @override
  String get rxOpenPage => 'Reçete sayfasını aç';

  @override
  String get rxPickerAwaitingReview => 'İnceleme bekleniyor';

  @override
  String get rxQuoteAccepted => 'Bu teklif üzerinden sipariş verdiniz.';

  @override
  String get rxQuoteCheckout => 'İncele ve öde';

  @override
  String get rxQuoteCheckoutTitle => 'Teklifi öde';

  @override
  String get rxQuoteDecline => 'Teklifi reddet';

  @override
  String get rxQuoteDeclineConfirm =>
      'Bu teklif reddedilsin mi? Reçeteyi yine de başka siparişler için kullanabilirsiniz.';

  @override
  String get rxQuoteDeclined => 'Teklif reddedildi.';

  @override
  String get rxQuoteExpired => 'Bu teklifin süresi doldu.';

  @override
  String get rxQuoteFeesNote => 'Teslimat ve ücretler ödeme sırasında eklenir.';

  @override
  String rxQuoteFrom(String pharmacy) {
    return '$pharmacy eczanesinden teklif';
  }

  @override
  String rxQuoteInsteadOf(String name) {
    return '$name yerine';
  }

  @override
  String get rxQuoteItemsSubtotal => 'Ürünler ara toplamı';

  @override
  String get rxQuoteNotOpen => 'Bu teklif artık açık değil.';

  @override
  String get rxQuoteUnavailable => 'Mevcut değil';

  @override
  String rxQuoteUnavailableCount(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count ürün mevcut değil',
      one: '1 ürün mevcut değil',
    );
    return '$_temp0';
  }

  @override
  String rxQuoteValidUntil(String date) {
    return '$date tarihine kadar açık';
  }

  @override
  String get rxRejectedBody => 'Eczacı bu reçeteyi kabul edemedi.';

  @override
  String get rxSendTo => 'Gönderilecek yer';

  @override
  String get rxStatusApprovedReusable => 'Onaylandı';

  @override
  String get rxStatusPendingReview => 'İnceleme bekleniyor';

  @override
  String get rxStepApproved => 'Onaylandı';

  @override
  String rxStepApprovedUntil(String date) {
    return '$date tarihine kadar siparişlerde kullanın.';
  }

  @override
  String get rxStepQuoteReady => 'Teklif hazır';

  @override
  String get rxStepQuoteReadyBody =>
      'Eczanenin teklifini inceleyin ve ödemeyi yapın.';

  @override
  String get rxStepReview => 'Eczacı incelemesi';

  @override
  String get rxStepUploaded => 'Yüklendi';

  @override
  String get rxStepUploadedBody => 'Reçetenizi aldık.';

  @override
  String get rxUploadAgain => 'Tekrar yükle';

  @override
  String get rxUsableForOrders =>
      'Sonraki eczane siparişlerinizde kullanabilirsiniz';

  @override
  String get rxUsedUp => 'İzin verdiği kadar sipariş için kullanıldı';

  @override
  String rxUsesLeft(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count sipariş hakkı daha',
      one: '1 sipariş hakkı daha',
      zero: 'Sipariş hakkı kalmadı',
    );
    return '$_temp0';
  }

  @override
  String rxValidUntil(String date) {
    return '$date tarihine kadar geçerli';
  }

  @override
  String get rxYourFiles => 'Reçeteniz';

  @override
  String get trackingRiderAtDoor => 'Kuryeniz kapıda';

  @override
  String get trackingRiderAtDoorBody =>
      'Siparişinizi almak için lütfen onunla buluşun.';

  @override
  String get trackingDeliveryFailed => 'Teslimat tamamlanamadı';

  @override
  String get trackingReturningBody =>
      'Kuryeniz siparişi teslim edemedi. Mağazaya geri dönüyor — sizi bilgilendireceğiz.';

  @override
  String trackingReturningReason(String reason) {
    return '$reason. Sipariş mağazaya geri dönüyor — sizi bilgilendireceğiz.';
  }

  @override
  String get trackingReturnedTitle => 'Mağazaya iade edildi';

  @override
  String get trackingReturnedBody =>
      'Sipariş teslim edilemedi ve mağazaya geri döndü. Varsa ödeme, iade politikamız kapsamında iade edilir.';

  @override
  String trackingReturnedReason(String reason) {
    return '$reason. Sipariş mağazaya geri döndü. Varsa ödeme, iade politikamız kapsamında iade edilir.';
  }

  @override
  String get trackingRxChecking => 'Eczane reçetenizi kontrol ediyor';

  @override
  String get trackingRxCheckingBody =>
      'Reçete onaylanır onaylanmaz siparişinizi onaylayacaklar.';

  @override
  String get trackingRxRejected => 'Reçete kabul edilmedi';

  @override
  String get trackingRxRejectedBody =>
      'Eczane bu sipariş için reçeteyi kabul edemedi.';

  @override
  String get ordersDeliveryFailed =>
      'Teslimat başarısız · mağazaya geri dönüyor';

  @override
  String get parcelMyParcels => 'Paketlerim';

  @override
  String get parcelHistoryTitle => 'Paketlerim';

  @override
  String get parcelHistoryEmptyTitle => 'Henüz paket yok';

  @override
  String get parcelHistoryEmptyBody =>
      'Şehrin bir yerine bir şey gönderin ve buradan takip edin.';

  @override
  String get parcelHistoryLoadFailed => 'Paketleriniz yüklenemedi.';

  @override
  String get parcelPayment => 'Ödeme';

  @override
  String get parcelPayCashPickup => 'Teslim alımda nakit';

  @override
  String get parcelPayCashPickupHint =>
      'Kurye paketi aldığında ona ödeme yaparsınız';

  @override
  String get parcelPayCashDropoff => 'Teslimatta nakit';

  @override
  String get parcelPayCashDropoffHint => 'Alıcı, kapıda kuryeye ödeme yapar';

  @override
  String get parcelPayWallet => 'Cüzdan';

  @override
  String get parcelPayWalletHint => 'Şimdi cüzdan bakiyenizden ödenir';

  @override
  String get parcelPayCard => 'Kart';

  @override
  String get parcelPayCardHint =>
      'Şimdi ödeyin — ödeme yapılır yapılmaz kurye buluruz';

  @override
  String get parcelReceiver => 'Alıcı';

  @override
  String get parcelReceiverAdd => 'Alıcının adını ve telefonunu ekleyin';

  @override
  String get parcelReceiverName => 'Alıcının adı';

  @override
  String get parcelReceiverPhone => 'Alıcının telefonu';

  @override
  String get parcelReceiverPhoneRequired =>
      'Alıcının telefonunu ekleyin — kuryeye ödemeyi o yapar';

  @override
  String get parcelReceiverSave => 'Kaydet';

  @override
  String get parcelStatusAwaitingPayment => 'Ödemeniz bekleniyor';

  @override
  String get parcelAwaitingPaymentBody =>
      'Paketinizi göndermek için ödeme yapın; ödeme yapılır yapılmaz kurye buluruz.';

  @override
  String get parcelPayNow => 'Şimdi öde';

  @override
  String get parcelPaymentFailed =>
      'Ödeme tamamlanamadı. Tekrar deneyin veya başka bir ödeme yöntemi seçin.';

  @override
  String get parcelStatusReturned =>
      'Paketiniz teslim alma adresine iade edildi';

  @override
  String get parcelReturningTitle => 'Paketiniz geri geliyor';

  @override
  String get parcelReturningBody =>
      'Kurye teslim edemedi ve paketi teslim alma adresine geri getiriyor.';

  @override
  String parcelFailedReason(String reason) {
    return 'Teslimat başarısız: $reason';
  }

  @override
  String get parcelCourierAtDoor => 'Kurye teslimat noktasında';

  @override
  String get parcelCancel => 'Talebi iptal et';

  @override
  String get parcelCancelConfirmTitle => 'Bu paket iptal edilsin mi?';

  @override
  String get parcelCancelConfirmBody =>
      'Kurye paketi teslim almayacak. Ödediğiniz her şey iade edilir.';

  @override
  String get parcelCancelKeep => 'Vazgeçme';

  @override
  String get parcelCancelled => 'Paket talebi iptal edildi.';

  @override
  String get parcelCancelFailed => 'Talep iptal edilemedi. Tekrar deneyin.';

  @override
  String get parcelCallCourier => 'Kuryeyi ara';

  @override
  String get parcelStepRequested => 'Talep edildi';

  @override
  String get parcelStepAssigned => 'Kurye atandı';

  @override
  String get parcelStepPickedUp => 'Teslim alındı';

  @override
  String get parcelStepDelivered => 'Teslim edildi';

  @override
  String parcelRefunded(String amount) {
    return '$amount iade edildi.';
  }

  @override
  String get parcelGetHelp => 'Yardım alın';

  @override
  String get supportTicketsTitle => 'Destek taleplerim';

  @override
  String get supportNewTicket => 'Yeni talep';

  @override
  String get supportTicketsEmptyTitle => 'Henüz destek talebi yok';

  @override
  String get supportTicketsEmptyBody =>
      'Bir sipariş, paket, ödeme veya hesabınız hakkında bize sorun — size tam burada yanıt veririz.';

  @override
  String get supportLoadFailed =>
      'Bu yüklenemedi. Bağlantınızı kontrol edip tekrar deneyin.';

  @override
  String get supportNewTitle => 'Destekle iletişime geç';

  @override
  String get supportWhatAbout => 'Ne hakkında?';

  @override
  String get supportMessageLabel => 'Sorunu açıklayın';

  @override
  String get supportMessageHint =>
      'Ne olduğunu anlatın. Fotoğraflar yardımcı olur.';

  @override
  String get supportAddPhoto => 'Fotoğraf ekle';

  @override
  String get supportRemovePhoto => 'Fotoğrafı kaldır';

  @override
  String get supportSend => 'Gönder';

  @override
  String get supportSendRequest => 'Talebi gönder';

  @override
  String get supportMessageTooShort =>
      'Yardımcı olabilmemiz için lütfen biraz daha yazın.';

  @override
  String get supportChooseCategory => 'Talebinizin ne hakkında olduğunu seçin.';

  @override
  String get supportPhotoFailed =>
      'Bir fotoğraf yüklenemedi. Kaldırın veya tekrar deneyin.';

  @override
  String get supportSendFailed => 'Bu gönderilemedi. Tekrar deneyin.';

  @override
  String supportAboutOrder(String number) {
    return '$number numaralı sipariş hakkında';
  }

  @override
  String supportAboutParcel(String number) {
    return '$number numaralı paket hakkında';
  }

  @override
  String get supportReplyHint => 'Bir yanıt yazın…';

  @override
  String get supportClose => 'Kapat';

  @override
  String get supportReopen => 'Yeniden aç';

  @override
  String get supportClosedNote =>
      'Bu talep kapatıldı. Hâlâ yardıma ihtiyacınız varsa yeniden açın.';

  @override
  String get supportCloseConfirm =>
      'Bu talep kapatılsın mı? Hâlâ yardıma ihtiyacınız olursa daha sonra yeniden açabilirsiniz.';

  @override
  String get supportYou => 'Siz';

  @override
  String get supportAgent => 'Destek';

  @override
  String get supportStatusOpen => 'Destek bekleniyor';

  @override
  String get supportStatusPending => 'Destek yanıtladı';

  @override
  String get supportStatusResolved => 'Çözüldü';

  @override
  String get supportStatusClosed => 'Kapatıldı';

  @override
  String supportMaxPhotos(int count) {
    return 'En fazla $count fotoğraf ekleyebilirsiniz.';
  }

  @override
  String get helpWriteToUs => 'Bize yazın';

  @override
  String get helpWriteToUsBody =>
      'Fotoğraflarla bir talep gönderin; uygulama içinde yanıtlarız.';

  @override
  String get helpMyTickets => 'Destek taleplerim';

  @override
  String get helpMyTicketsBody => 'Talepleriniz ve yanıtlarımız';

  @override
  String helpUnreadReplies(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'Destekten $count yeni yanıt',
      one: 'Destekten 1 yeni yanıt',
    );
    return '$_temp0';
  }

  @override
  String checkoutTaxIncluded(String tax) {
    return '$tax dahildir';
  }

  @override
  String get navOrders => 'Siparişler';

  @override
  String get errorRequestTimeout =>
      'Bu çok uzun sürüyor. Bağlantınızı kontrol edip tekrar deneyin.';

  @override
  String get errorWriteTimeout =>
      'Sunucu zamanında yanıt vermedi. Bağlantınızı kontrol edin. Sipariş veriyor veya ödeme yapıyorsanız, tekrar denemeden önce Siparişlerim\'i kontrol edin.';

  @override
  String paymentWalletConverted(String amount) {
    return '≈ $amount cüzdanınızdan';
  }

  @override
  String get paymentWalletOtherCurrency =>
      'Cüzdanınız başka bir para biriminde, bu yüzden bu siparişi ödeyemez.';

  @override
  String get checkoutRiderNoteTitle => 'Kurye için not';

  @override
  String get checkoutRiderNoteHint =>
      'Kapı kodu, yer işareti, nereye bırakılacağı (isteğe bağlı)';

  @override
  String get paymentApplePay => 'Apple Pay';

  @override
  String get paymentGooglePay => 'Google Pay';

  @override
  String paymentPaidFromWallet(String amount) {
    return 'Cüzdandan ödendi: $amount';
  }

  @override
  String paymentPaidFromWalletConverted(
      String amount, String total, String rate) {
    return 'Cüzdandan ödendi: $amount (≈ $total, kur $rate)';
  }

  @override
  String walletConvertedFrom(String amount) {
    return '$amount dönüştürüldü';
  }

  @override
  String get patientEditTitle => 'Aile üyesini düzenle';

  @override
  String get patientSave => 'Kaydet';

  @override
  String get patientRemove => 'Aileden kaldır';

  @override
  String get patientSaveFailed =>
      'Bu değişiklik kaydedilemedi. Lütfen tekrar deneyin.';

  @override
  String rxCheckoutLimits(int prescriptions, int files) {
    return 'Sipariş başına en fazla $prescriptions reçete ve $files fotoğraf veya dosya.';
  }

  @override
  String labPackageTestCount(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count tahlil',
      one: '1 tahlil',
    );
    return '$_temp0';
  }

  @override
  String labPackageSave(String amount) {
    return '$amount tasarruf edin';
  }

  @override
  String labPackageSeparately(String amount) {
    return 'Ayrı ayrı ayırtılırsa $amount';
  }

  @override
  String labPackageOverlap(String package) {
    return 'Bu paket, $package ile aynı tahlilleri içeriyor. Önce onu kaldırın.';
  }

  @override
  String labIncludedIn(String package) {
    return '$package içinde';
  }

  @override
  String get labIncludedTests => 'Dahil edilen tahliller';

  @override
  String get settingsPushBlockedBySystem =>
      'Telefon ayarlarınızda kapalı. Açmak için dokunun.';

  @override
  String get cardOfficialBadge => 'Resmi';

  @override
  String cardOnlyLeft(int count) {
    return 'Son $count adet';
  }

  @override
  String get foodBestsellers => 'Çok satanlar';

  @override
  String get foodMenuIndexTitle => 'Menü';

  @override
  String get foodMenuIndexOpen => 'Menü bölümlerine göz at';

  @override
  String get guestSignInTitle => 'Tüm özellikler için giriş yap';

  @override
  String get guestSignInBody =>
      'Siparişlerini takip et, adreslerini ve favorilerini kaydet, cüzdanını kullan.';

  @override
  String get guestSignInButton => 'Giriş yap veya kaydol';

  @override
  String get guestOrdersTitle => 'Siparişlerin burada görünecek';

  @override
  String get guestOrdersBody =>
      'Sipariş vermek, canlı takip etmek ve tek dokunuşla tekrar sipariş vermek için giriş yap.';

  @override
  String get guestHaveAccount => 'Giriş yap';

  @override
  String get checkoutInstructionsTitle => 'Teslimat talimatları';

  @override
  String get checkoutInstructionLeaveAtDoor => 'Kapımın önüne bırak';

  @override
  String get checkoutInstructionNoDoorbell => 'Zili çalma';

  @override
  String get checkoutInstructionCallOnArrival => 'Gelince ara';

  @override
  String get checkoutInstructionLeaveWithSecurity => 'Güvenliğe bırak';

  @override
  String get checkoutSummaryTitle => 'Ödeme özeti';

  @override
  String checkoutYouSave(String amount) {
    return 'Bu siparişte $amount tasarruf ediyorsun';
  }

  @override
  String checkoutSavedTab(String amount) {
    return '$amount tasarruf!';
  }

  @override
  String get ordersRatePrompt => 'Kaç puan verirsin?';

  @override
  String ordersRateStars(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count yıldız ver',
      one: '1 yıldız ver',
    );
    return '$_temp0';
  }

  @override
  String get trackingRateHero => 'Siparişin nasıldı?';

  @override
  String get trackingCopyNumber => 'Sipariş numarasını kopyala';

  @override
  String get foodMinOrder => 'Min. sipariş';

  @override
  String foodAddMoreToOrder(String amount) {
    return 'Sipariş vermek için $amount daha ekle';
  }

  @override
  String get cartViewBasket => 'Sepeti gör';

  @override
  String cartBelowMinimum(String amount, String store) {
    return '$store minimum siparişine ulaşmak için $amount daha ekle';
  }

  @override
  String get storeSortTitle => 'Sırala';

  @override
  String get storeSortRecommended => 'Önerilen';

  @override
  String get storeSortRating => 'En yüksek puanlı';

  @override
  String get storeSortEta => 'En hızlı teslimat';

  @override
  String get storeSortDistance => 'En yakın';

  @override
  String get storeSortNewest => 'En yeni';

  @override
  String get storeSortPopular => 'En popüler';

  @override
  String get storeCuisines => 'Mutfaklar';

  @override
  String get storeListView => 'Liste görünümü';

  @override
  String get storeGridView => 'Izgara görünümü';

  @override
  String get productShowMore => 'daha fazla';

  @override
  String get productOffersTitle => 'Fırsatlar';

  @override
  String productOfferCode(String code) {
    return 'Kod: $code';
  }

  @override
  String get productDeliveryTitle => 'Teslimat';

  @override
  String productArrivesIn(String eta) {
    return '$eta içinde gelir';
  }

  @override
  String productArrivesInFrom(String eta, String store) {
    return '$store mağazasından $eta içinde gelir';
  }

  @override
  String productOrderWithin(int minutes) {
    return '$minutes dk içinde sipariş ver — mağaza yakında kapanıyor';
  }

  @override
  String get searchFilterSearchHint => 'Filtrelerde ara';

  @override
  String get searchFilterNoMatch => 'Eşleşen filtre yok';

  @override
  String get searchRating => 'Puan';

  @override
  String searchRatingAtLeast(String rating) {
    return '$rating+';
  }

  @override
  String get searchDealsDelivery => 'Fırsatlar ve teslimat';

  @override
  String get searchOnSale => 'İndirimde';

  @override
  String get searchCategory => 'Kategori';

  @override
  String get searchStore => 'Mağaza';

  @override
  String get searchSortPriceLow => 'Fiyat: düşükten yükseğe';

  @override
  String get searchSortPriceHigh => 'Fiyat: yüksekten düşüğe';

  @override
  String searchPriceRange(String min, String max) {
    return 'Fiyatlar $min ile $max arasında';
  }

  @override
  String get checkoutFarFromAddress => 'Bu adresten uzak görünüyorsun';

  @override
  String get checkoutReceiverTitle => 'Alıcı bilgileri';

  @override
  String get checkoutChangeReceiver => 'Alıcıyı değiştir';

  @override
  String get checkoutReceiverName => 'Alıcının adı';

  @override
  String get checkoutReceiverPhone => 'Alıcının telefonu';

  @override
  String get checkoutUseMyDetails => 'Benim bilgilerimi kullan';

  @override
  String get checkoutReceiverMissing =>
      'Alıcının adını ve telefon numarasını ekle';

  @override
  String get navOffers => 'Fırsatlar';

  @override
  String get offersSearchHint => 'Fırsat ara';

  @override
  String get offersEmptyTitle => 'Şu anda fırsat yok';

  @override
  String get offersEmptyBody =>
      'Yakınındaki yeni kuponlar ve fırsatlar burada görünecek. Yakında tekrar bak.';

  @override
  String get searchPriceDrop => 'Son 30 günün en düşük fiyatı';

  @override
  String get searchSortPopular => 'En çok satanlar';

  @override
  String get productLowestIn30Days => 'Son 30 günün en düşük fiyatı';

  @override
  String get productSpecsTitle => 'Özellikler';

  @override
  String productSpecsShowAll(int count) {
    return '$count özelliğin tümünü göster';
  }

  @override
  String get productSpecsShowLess => 'Daha az göster';

  @override
  String get productBestSeller => 'Çok satan';

  @override
  String get checkoutUpsellApply => 'Uygula';

  @override
  String get checkoutDeliveryTimeTitle => 'Teslimat zamanı';

  @override
  String get checkoutDeliverNow => 'En kısa sürede';

  @override
  String get checkoutDeliverNowClosed => 'Mağaza şu anda kapalı';

  @override
  String checkoutDeliverNowEta(int minutes) {
    return 'Yaklaşık $minutes dk';
  }

  @override
  String get checkoutSchedule => 'Planla';

  @override
  String get checkoutSchedulePick => 'Teslimat zamanı seçin';

  @override
  String get checkoutScheduleTitle => 'Teslimat zamanını seçin';

  @override
  String ordersScheduledFor(String slot) {
    return 'Planlandı · $slot';
  }

  @override
  String get hoursScheduleNote =>
      'Şimdi sipariş verip açıldıktan sonrası için teslimat zamanı seçebilirsiniz.';

  @override
  String get adTag => 'Reklam';

  @override
  String get screenMinSpend => 'Min. harcama';

  @override
  String get screenExpiresLabel => 'Bitiş';

  @override
  String cartStoresSeparate(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count mağaza',
      one: '1 mağaza',
    );
    return '$_temp0 · her biri ayrı teslim eder';
  }

  @override
  String get cartClearAll => 'Tümünü temizle';

  @override
  String get cartClearAllTitle => 'Tüm sepetler temizlensin mi?';

  @override
  String get cartClearAllBody => 'Tüm sepetlerdeki tüm ürünler kaldırılacak.';

  @override
  String get cartRemoveCart => 'Bu sepeti kaldır';

  @override
  String get cartOptions => 'Sepet seçenekleri';

  @override
  String get cartAddItems => 'Ürün ekle';

  @override
  String cartMinOrderRemaining(String amount, String minimum) {
    return '$minimum minimuma ulaşmak için $amount daha ekleyin';
  }

  @override
  String get cartScheduleLater => 'Sonrası için planla';

  @override
  String get checkoutPayWith => 'Ödeme yöntemi';

  @override
  String get checkoutReceiver => 'Alıcı';

  @override
  String get checkoutAddNote => 'Not ekle';

  @override
  String get checkoutNoteAdded => 'Not eklendi';

  @override
  String get checkoutVouchers => 'Kuponlar';

  @override
  String get checkoutAddCode => 'Kod ekle';

  @override
  String get checkoutVoucherApplied => 'Uygulandı';

  @override
  String get checkoutBestOffer => 'En iyi teklif';

  @override
  String get checkoutYouSaveLabel => 'Kazancın';

  @override
  String get checkoutTotalSavings => 'Toplam tasarruf';

  @override
  String get checkoutOrderTotal => 'Sipariş toplamı';

  @override
  String get checkoutTipDockTitle => 'Kuryenin gününü güzelleştir';

  @override
  String get checkoutTipDockBody => 'Bahşişin tamamı kuryene gider.';

  @override
  String get checkoutHideTips => 'Bahşişi gizle';

  @override
  String get checkoutPayWithApplePay => 'Apple Pay ile öde';

  @override
  String get checkoutPayWithGooglePay => 'Google Pay ile öde';

  @override
  String get checkoutTipCustom => 'Diğer';

  @override
  String get checkoutAddVoucher => 'Kupon ekle';

  @override
  String get checkoutVoucherHint => 'Kod gir veya bir teklif seç';

  @override
  String checkoutYouSaveAmount(String amount) {
    return '$amount tasarruf';
  }

  @override
  String get addressLabelCurrent => 'Mevcut konum';

  @override
  String get homeAddressOutOfArea => 'Teslimat alanımızın dışında';

  @override
  String get homeAddressAddPin => 'Buraya teslimat için konum iğnesi ekle';

  @override
  String get homeAddressDeliveringHere => 'Buraya teslimat';

  @override
  String get homeAddressEdit => 'Adresi düzenle';

  @override
  String get addressBuildingLabel => 'Bina / kule (isteğe bağlı)';

  @override
  String get addressBuildingHint => 'Al Noor Kulesi';

  @override
  String get addressFloorLabel => 'Kat';

  @override
  String get addressFlatLabel => 'Daire';

  @override
  String get addressMoreDetailsLabel => 'Sokak ayrıntıları (isteğe bağlı)';

  @override
  String get addressPinTitle => 'Teslimat iğnesini yerleştir';

  @override
  String get addressPinAdjust => 'Haritada iğneyi ayarla';

  @override
  String get addressPinSet => 'Haritada iğneyi yerleştir';

  @override
  String get addressPinHelp => 'Kurye tam iğneye gelir';

  @override
  String get addressPinConfirm => 'Konumu onayla';

  @override
  String get addressStreetDetailsHint => 'Caminin yanı, 2. kapı';

  @override
  String get walletBalanceHint => 'Ödemede Cüzdan’ı seçtiğinde kullanılır';

  @override
  String get walletBalanceEmptyHint => 'Bir kez para ekle, tek dokunuşla öde';

  @override
  String get walletInviteHint => 'Ödüller bu cüzdana gelir';

  @override
  String get walletFilterAll => 'Tümü';

  @override
  String get walletFilterIn => 'Gelen';

  @override
  String get walletFilterOut => 'Giden';

  @override
  String get walletFilterEmpty => 'Burada henüz bir şey yok';

  @override
  String get walletBalanceAfterHint => 'Her işlemden sonra bakiye';

  @override
  String get walletHowTitle => 'Cüzdanın nasıl dolar';

  @override
  String get walletHowTopUp => 'Para yükle';

  @override
  String get walletHowTopUpBody =>
      'Herhangi bir ödeme yönteminle, istediğin zaman';

  @override
  String get walletHowRefunds => 'İadeler buraya döner';

  @override
  String get walletHowRefundsBody =>
      'Eksik ürünler ve iptal edilen siparişler için';

  @override
  String get walletHowInvites => 'Davet ödülleri';

  @override
  String get walletHowInvitesBody => 'Kodunla katılan arkadaşlardan';

  @override
  String walletBalanceShort(String amount) {
    return 'Bakiye $amount';
  }

  @override
  String get walletAmountLabel => 'Tutar';

  @override
  String walletTopUpRange(String min, String max) {
    return 'Yükleme başına en az $min · en fazla $max';
  }

  @override
  String get walletNewBalance => 'Yeni bakiye';

  @override
  String get locationSetupPinHint =>
      'İğneyi kapına getirmek için haritayı kaydır.';

  @override
  String get locationSetupStreetHint => 'Sokak, bölge veya bina ara';

  @override
  String get locationSetupDeliverHere => 'Buraya teslimat yapıyoruz';

  @override
  String get locationSetupNotHereTitle => 'Buraya henüz teslimat yapmıyoruz';

  @override
  String get locationSetupNotHereBody => 'İğneyi gölgeli alana taşı.';

  @override
  String locationSetupGoToZone(String zone) {
    return '$zone bölgesine git';
  }

  @override
  String get locationSetupWhereWeDeliver => 'Teslimat yaptığımız yerler';

  @override
  String get locationSetupCurrentShort => 'Mevcut konum';

  @override
  String get locationSetupCurrentHint => 'Kuryeler için en doğrusu';

  @override
  String locationSetupSignInLine(String signIn) {
    return 'Hesabın var mı? Kayıtlı adreslerin için $signIn';
  }

  @override
  String get locationSetupUseSaved => 'Kayıtlı bir adres seç';

  @override
  String get locationSetupResults => 'Sonuçlar';

  @override
  String get checkoutDelivery => 'Teslimat';

  @override
  String get checkoutPickup => 'Gel-al';

  @override
  String get checkoutPickupFrom => 'Mağazadan teslim al';

  @override
  String get checkoutPickupNoFee =>
      'Teslimat ücreti yok. Hazır olunca haber vereceğiz.';

  @override
  String get checkoutPickupDirections => 'Yol tarifi';

  @override
  String get checkoutPickupTimeTitle => 'Teslim alma zamanı';

  @override
  String get trackingReadyToCollect => 'Teslim almaya hazır';

  @override
  String get trackingCollectFrom => 'Şuradan teslim alacaksınız';

  @override
  String trackingShowOrderNumber(String number) {
    return '$number numaralı siparişi kasada gösterin';
  }

  @override
  String get walletPayInStore => 'Mağazada öde';

  @override
  String get walletPayInStoreHint =>
      'Taste Track mağazasında kasada bir kod gösterin';

  @override
  String get walletPayInStoreTitle => 'Bunu kasada gösterin';

  @override
  String get walletPayInStoreBody =>
      'Kasiyer bunu tarayarak alışverişi hesabınıza ekler ve tutarı cüzdanınızdan düşer. Yalnızca bir kez çalışır.';

  @override
  String walletPayInStoreExpires(String time) {
    return '$time içinde yeni kod';
  }

  @override
  String get walletPayInStoreNewCode => 'Yeni kod al';

  @override
  String get loadErrorOfflineTitle => 'Çevrimdışısınız';

  @override
  String get loadErrorOfflineBody =>
      'İnternet bağlantınızı kontrol edip tekrar deneyin.';

  @override
  String get loadErrorFailedBody =>
      'Bu yüklenemedi. Lütfen birazdan tekrar deneyin.';

  @override
  String get loadErrorInlineTitle => 'Yüklenemedi';

  @override
  String get loadErrorInlineOfflineBody => 'Bağlantınızı kontrol edin.';

  @override
  String get loadErrorInlineFailedBody => 'Lütfen tekrar deneyin.';

  @override
  String get loadErrorMore => 'Daha fazlası yüklenemedi';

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
