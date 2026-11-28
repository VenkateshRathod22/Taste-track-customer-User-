import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:phosphor_icons/phosphor_icons.dart';

import '../../../core/auth/auth_repository.dart';
import '../../../core/config/app_config_controller.dart';
import '../../../core/i18n/l10n.dart';
import '../../../core/navigation/app_nav.dart';
import '../../../core/routes/app_routes.dart';

/// The visual half of a welcome slide: a poster still and, where one exists,
/// a short muted loop made from that same frame (assets/onboarding/). The
/// copy lives in the ARB files and is resolved per-slide by
/// [welcomeSlideCopy], so this stays const.
class WelcomeSlide {
  const WelcomeSlide({required this.icon, required this.poster, this.video});

  final IconData icon;

  /// First frame of the loop; shown while it loads, as the slide itself
  /// when there is no loop, and whenever the system asks for reduced motion.
  final String poster;
  final String? video;
}

const kWelcomeSlides = [
  WelcomeSlide(
    icon: PhosphorIconsFill.camera,
    poster: 'assets/onboarding/snap_poster.jpg',
  ),
  WelcomeSlide(
    icon: PhosphorIconsFill.lightning,
    poster: 'assets/onboarding/delivery_poster.jpg',
    video: 'assets/onboarding/delivery.mp4',
  ),
  WelcomeSlide(
    icon: PhosphorIconsFill.sparkle,
    poster: 'assets/onboarding/picked_poster.jpg',
    video: 'assets/onboarding/picked.mp4',
  ),
];

class WelcomeSlideCopy {
  const WelcomeSlideCopy({
    required this.chipLabel,
    required this.title,
    required this.body,
  });

  final String chipLabel;
  final String title;
  final String body;
}

WelcomeSlideCopy welcomeSlideCopy(AppLocalizations l10n, int index) {
  switch (index) {
    case 0:
      return WelcomeSlideCopy(
        chipLabel: l10n.welcomeSlide1Chip,
        title: l10n.welcomeSlide1Title,
        body:
            l10n.onbWelcomeSlide1BodyApp(AppConfigController.currentSiteTitle),
      );
    case 1:
      return WelcomeSlideCopy(
        chipLabel: l10n.welcomeSlide2Chip,
        title: l10n.welcomeSlide2Title,
        body: l10n.welcomeSlide2Body,
      );
    default:
      return WelcomeSlideCopy(
        chipLabel: l10n.welcomeSlide3Chip,
        title: l10n.welcomeSlide3Title,
        body: l10n.welcomeSlide3Body,
      );
  }
}

/// The Snap to Shop slide's place in [kWelcomeSlides].
const kSnapWelcomeSlide = 0;

class WelcomeController extends GetxController {
  WelcomeController({bool? snapToShop})
      : snapToShop = snapToShop ?? AppConfigController.snapToShopAvailable;

  /// Decided once: the splash has already waited for the bootstrap.
  final bool snapToShop;

  /// The slides shown, as indexes into [kWelcomeSlides]: the Snap to Shop
  /// one only when the server can serve it.
  late final List<int> slides = [
    for (var i = 0; i < kWelcomeSlides.length; i++)
      if (i != kSnapWelcomeSlide || snapToShop) i,
  ];

  final page = 0.obs;
  final pageController = PageController();

  Future<void> _finishOnboarding() async {
    await Get.find<AuthRepository>().markOnboardingComplete();
    // Guest mode: pick where to browse first; sign-in waits for checkout.
    AppNav.offNamed(AppRoutes.locationSetup);
  }

  void onPageChanged(int index) => page.value = index;

  void next() {
    if (page.value < slides.length - 1) {
      pageController.nextPage(
        duration: const Duration(milliseconds: 300),
        curve: Curves.easeInOut,
      );
    } else {
      _finishOnboarding();
    }
  }

  void skip() => _finishOnboarding();

  @override
  void onClose() {
    pageController.dispose();
    super.onClose();
  }
}
