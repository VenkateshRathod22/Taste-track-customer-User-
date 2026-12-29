import 'package:app_links/app_links.dart';
import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:rapidmart_ui/rapidmart_ui.dart';
import 'package:shared_preferences/shared_preferences.dart';

import '../auth/auth_repository.dart';
import '../auth/logout_action.dart';
import '../auth/session_store.dart';
import '../network/api_client.dart';
import '../network/token_renewal.dart';
import '../notifications/notification_service.dart';
import '../config/app_config_controller.dart';
import '../i18n/locale_controller.dart';
import '../catalog/catalog_controller.dart';
import '../catalog/catalog_repository.dart';
import '../catalog/product_repository.dart';
import '../catalog/restaurant_repository.dart';
import '../catalog/shop_repository.dart';
import '../orders/address_repository.dart';
import '../orders/order_repository.dart';
import '../chat/chat_repository.dart';
import '../payments/payment_repository.dart';
import '../payments/payment_service.dart';
import '../realtime/realtime_service.dart';
import '../catalog/zone_repository.dart';
import '../location/places_repository.dart';
import '../../features/notifications/data/inbox_controller.dart';
import '../../features/wallet/controllers/wallet_controller.dart';
import '../../features/screens/data/screen_deep_link.dart';
import '../../features/engagement/data/coupon_repository.dart';
import '../../features/engagement/data/pending_link_store.dart';
import '../../features/engagement/data/favourites_controller.dart';
import '../../features/engagement/data/favourites_repository.dart';
import '../../features/engagement/data/link_opener.dart';
import '../../features/engagement/data/referral_repository.dart';
import '../../features/engagement/data/review_repository.dart';
import '../i18n/l10n.dart';
import '../../features/screens/data/screen_services.dart';
import '../config/api_config.dart';
import '../navigation/app_nav.dart';
import '../../features/parcel/data/parcel_repository.dart';
import '../../features/patients/controllers/patient_controller.dart';
import '../../features/patients/data/patient_repository.dart';
import '../../features/prescriptions/data/prescription_repository.dart';
import '../../features/consultations/data/doctor_repository.dart';
import '../../features/consultations/data/consultation_repository.dart';
import '../../features/lab_tests/data/lab_test_repository.dart';
import '../../features/promotions/data/promotion_repository.dart';
import '../../features/search/data/search_repository.dart';
import '../../features/search/data/visual_search_repository.dart';
import '../../features/sellers/data/seller_credit_repository.dart';

class AppBinding {
  const AppBinding._();

  static Future<void> init() async {
    final prefs = await SharedPreferences.getInstance();
    final sessionStore = SessionStore(prefs);

    final apiClient = Get.put<ApiClient>(
      ApiClient(token: sessionStore.accessToken),
      permanent: true,
    );

    Get.put<SessionStore>(sessionStore, permanent: true);
    Get.put<LocaleController>(
      LocaleController(sessionStore: sessionStore),
      permanent: true,
    );
    final auth = Get.put<AuthRepository>(
      AuthRepository(
        sessionStore: sessionStore,
        apiClient: apiClient,
      ),
      permanent: true,
    )..onSessionExpired = handleSessionExpired;
    // Any authenticated call that comes back 401 signs the customer out
    // once, app-wide — see ApiClient.onUnauthorized.
    ApiClient.onUnauthorized = auth.handleUnauthorized;
    // …but first, an expired token is silently renewed through Firebase and
    // the request retried once; only a failed renewal reaches the handler.
    ApiClient.tokenRenewal = TokenRenewal(
      renew: auth.renewSession,
      currentToken: () => sessionStore.accessToken,
    );
    Get.put<CatalogRepository>(CatalogRepository(), permanent: true);
    Get.put<ShopRepository>(ShopRepository(), permanent: true);
    Get.put<ProductRepository>(ProductRepository(), permanent: true);
    Get.put<SellerCreditRepository>(SellerCreditRepository(), permanent: true);
    Get.put<RestaurantRepository>(RestaurantRepository(), permanent: true);
    Get.put<OrderRepository>(OrderRepository(), permanent: true);
    Get.put<AddressRepository>(AddressRepository(), permanent: true);
    Get.put<ChatRepository>(ChatRepository(), permanent: true);
    Get.put<PaymentRepository>(PaymentRepository(), permanent: true);
    Get.put<PaymentService>(PaymentService(), permanent: true);
    // Connects lazily on first subscribe, so a logged-out launch opens no socket.
    Get.put<RealtimeService>(RealtimeService(sessionStore: sessionStore),
        permanent: true);
    // Screen Builder: repository + disk cache, analytics batcher (flushes
    // every 15 s and when the app goes to the background), dismissals.
    Get.put<ScreenServices>(ScreenServices.create(prefs), permanent: true);
    // rapidmart:// links (Screen Builder device preview, spec P2.9) — the
    // one that cold-started the app is held until the splash has routed.
    // Engagement (docs/ENGAGEMENT.md): favourites, reviews, referrals,
    // granted coupons. Registered before deep links (invite links use the
    // referral repository).
    final favouritesRepository = Get.put<FavouritesRepository>(
        FavouritesRepository(sessionStore: sessionStore),
        permanent: true);
    Get.put<FavouritesController>(
      FavouritesController(
        api: favouritesRepository,
        isSignedIn: () => (sessionStore.accessToken ?? '').isNotEmpty,
        onError: (_, {required added}) =>
            RapidToast.error(l10n.engFavouriteFailed),
      ),
      permanent: true,
    );
    Get.put<ReviewRepository>(ReviewRepository(sessionStore: sessionStore),
        permanent: true);
    Get.put<ReferralRepository>(
        ReferralRepository(prefs: prefs, sessionStore: sessionStore),
        permanent: true);
    Get.put<CouponRepository>(CouponRepository(sessionStore: sessionStore),
        permanent: true);
    // Content links opened before sign-in wait here until the shell
    // (docs/ENGAGEMENT.md §Links).
    Get.put<PendingLinkStore>(PendingLinkStore(prefs: prefs), permanent: true);

    // rapidmart:// and verified https links: Screen Builder device previews
    // (spec P2.9) and content links (product, store, promotion, invite,
    // order — docs/ENGAGEMENT.md §Links). A link that cold-started the app
    // is held until the splash has routed.
    try {
      Get.put<DeepLinkService>(
        DeepLinkService(
          links: AppLinks().uriLinkStream,
          appApiBase: () => ApiConfig.baseUrl,
          openPreview: AppNav.toScreenPreview,
          parseContent: EngagementLinkOpener.parse,
          openContent: EngagementLinkOpener.open,
        ),
        permanent: true,
      );
    } catch (error) {
      debugPrint('deep links unavailable: $error');
    }
    Get.put<ZoneRepository>(ZoneRepository(sessionStore: sessionStore),
        permanent: true);
    // Cached market first (synchronous), then a background refresh — see
    // AppConfigController. Registered after ZoneRepository so the refresh can
    // send the saved zone.
    final appConfig = Get.put<AppConfigController>(
      AppConfigController(sessionStore: sessionStore),
      permanent: true,
    );
    appConfig.refresh();
    Get.put<PlacesRepository>(PlacesRepository(sessionStore: sessionStore),
        permanent: true);
    Get.put<ParcelRepository>(ParcelRepository(sessionStore: sessionStore),
        permanent: true);
    Get.put<PatientRepository>(PatientRepository(sessionStore: sessionStore),
        permanent: true);
    Get.put<PatientController>(PatientController(), permanent: true);
    Get.put<PrescriptionRepository>(
        PrescriptionRepository(sessionStore: sessionStore),
        permanent: true);
    Get.put<DoctorRepository>(DoctorRepository(sessionStore: sessionStore),
        permanent: true);
    Get.put<ConsultationRepository>(
        ConsultationRepository(sessionStore: sessionStore),
        permanent: true);
    Get.put<LabTestRepository>(LabTestRepository(sessionStore: sessionStore),
        permanent: true);
    Get.put<PromotionRepository>(PromotionRepository(), permanent: true);
    Get.put<SearchRepository>(
      SearchRepository(sessionStore: sessionStore),
      permanent: true,
    );
    Get.put<VisualSearchRepository>(VisualSearchRepository(), permanent: true);
    Get.put<CatalogController>(CatalogController(), permanent: true);
    Get.put<InboxController>(
      InboxController(sessionStore: sessionStore),
      permanent: true,
    );
    // Lazy: only hits the wallet API once a screen actually reads it.
    Get.lazyPut<WalletController>(() => WalletController(), fenix: true);

    // Registered now so everything can find it; started by [startPush]
    // after runApp so FCM / APNs never hold the first frame.
    Get.put<NotificationService>(NotificationService(), permanent: true);
  }

  /// Called un-awaited right after runApp: local notifications, FCM
  /// listeners, the cold-start message and token registration. The
  /// permission prompt comes later, after sign-in (PushPermissionPrompt).
  static Future<void> startPush() async {
    try {
      final notifications = Get.find<NotificationService>();
      await notifications.init();
      // registerCurrentToken respects the Settings push toggle.
      if (Get.find<SessionStore>().accessToken != null) {
        await notifications.registerCurrentToken();
      }
    } catch (_) {
      // Push is optional: a simulator without APNs must still run the app.
    }
  }
}
