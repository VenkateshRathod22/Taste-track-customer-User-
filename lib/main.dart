import 'dart:async';
import 'dart:developer';

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:firebase_core/firebase_core.dart';
import 'package:firebase_messaging/firebase_messaging.dart';
import 'package:flutter_localizations/flutter_localizations.dart';
import 'package:get/get.dart';
import 'package:rapidmart_customer/init.dart';
import 'package:rapidmart_ui/rapidmart_ui.dart';

import 'core/auth/firebase_auth_bootstrap.dart';
import 'core/auth/session_store.dart';
import 'core/bindings/app_binding.dart';
import 'core/config/app_bootstrap.dart';
import 'core/config/app_config_controller.dart';
import 'core/crash/crash_reporting.dart';
import 'core/config/rapidmart_brand.dart';
import 'core/i18n/locale_controller.dart';
import 'core/notifications/notification_service.dart';
import 'core/routes/app_pages.dart';
import 'firebase_options.dart';
import 'l10n/generated/app_localizations.dart';
import 'shell/route_not_found_screen.dart';

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();
  RapidMartBrand.apply();
  await Firebase.initializeApp(
    options: DefaultFirebaseOptions.currentPlatform,
  );
  // Before anything else can throw: uncaught errors go to Crashlytics.
  await CrashReporting.init();
  FirebaseMessaging.onBackgroundMessage(firebaseMessagingBackgroundHandler);
  await FirebaseAuthBootstrap.configure();
  await AppBinding.init();
  _followBrandColour();
  final darkModeEnabled = Get.find<SessionStore>().darkModeEnabled;
  RapidBrand.setBrightness(
      darkModeEnabled ? Brightness.dark : Brightness.light);
  // Set before runApp so the first frame already renders in the saved language
  // and direction, rather than flashing English on an Arabic device.
  Get.locale = Get.find<LocaleController>().locale;
  SystemChrome.setSystemUIOverlayStyle(
    SystemUiOverlayStyle(
      statusBarColor: Colors.transparent,
      statusBarIconBrightness:
          darkModeEnabled ? Brightness.light : Brightness.dark,
    ),
  );
  try {
    await Init().initialize();
  } catch (e) {
    log("Init initialize error: $e");
  }
  runApp(RapidMartCustomerApp(
      initialThemeMode: darkModeEnabled ? ThemeMode.dark : ThemeMode.light));
  unawaited(AppBinding.startPush());
}

/// The operator's brand colour (bootstrap `branding.primary_color`) drives
/// primary/accent: applied from the cached bootstrap before the first frame,
/// then again whenever a refresh brings a different colour.
// void _followBrandColour() {
//   final config = Get.find<AppConfigController>();
//   RapidMartBrand.applyPrimary(config.branding.primaryColor);
//   ever<AppBootstrap?>(config.bootstrapRx, (next) {
//     if (next != null &&
//         RapidMartBrand.applyPrimary(next.branding.primaryColor)) {
//       Get.forceAppUpdate();
//     }
//   });
// }

void _followBrandColour() {
  final config = Get.find<AppConfigController>();

  debugPrint(
    'API PRIMARY: ${config.branding.primaryColor}',
  );

  RapidMartBrand.applyPrimary(config.branding.primaryColor);

  debugPrint(
    'BRAND PRIMARY: ${RapidBrand.colors.primary}',
  );

  debugPrint(
    'RAPID COLORS PRIMARY: ${RapidColors.primary}',
  );

  ever<AppBootstrap?>(config.bootstrapRx, (next) {
    if (next != null) {
      debugPrint(
        'UPDATED API PRIMARY: ${next.branding.primaryColor}',
      );

      if (RapidMartBrand.applyPrimary(next.branding.primaryColor)) {
        Get.forceAppUpdate();

        debugPrint(
          'UPDATED BRAND PRIMARY: ${RapidBrand.colors.primary}',
        );
      }
    }
  });
}

class RapidMartCustomerApp extends StatelessWidget {
  const RapidMartCustomerApp({super.key, required this.initialThemeMode});

  final ThemeMode initialThemeMode;

  @override
  Widget build(BuildContext context) {
    return GetMaterialApp(
      // The operator's brand from /api/bootstrap, not a compiled-in name.
      onGenerateTitle: (_) => AppConfigController.currentSiteTitle,
      debugShowCheckedModeBanner: false,
      theme: RapidTheme.light(),
      darkTheme: RapidTheme.dark(),
      themeMode: initialThemeMode,
      fallbackLocale: RapidLanguages.fallback.locale,
      supportedLocales: RapidLanguages.supportedLocales,
      localizationsDelegates: const [
        AppLocalizations.delegate,
        GlobalMaterialLocalizations.delegate,
        GlobalWidgetsLocalizations.delegate,
        GlobalCupertinoLocalizations.delegate,
      ],
      initialRoute: AppPages.initial,
      getPages: AppPages.routes,
      unknownRoute: GetPage(
        name: '/not-found',
        page: () => const RouteNotFoundScreen(),
      ),
    );
  }
}
