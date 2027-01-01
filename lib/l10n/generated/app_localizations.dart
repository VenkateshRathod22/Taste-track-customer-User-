import 'dart:async';

import 'package:flutter/foundation.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_localizations/flutter_localizations.dart';
import 'package:intl/intl.dart' as intl;

import 'app_localizations_ar.dart';
import 'app_localizations_en.dart';
import 'app_localizations_es.dart';
import 'app_localizations_fr.dart';
import 'app_localizations_hi.dart';
import 'app_localizations_tr.dart';
import 'app_localizations_ur.dart';

// ignore_for_file: type=lint

/// Callers can lookup localized strings with an instance of AppLocalizations
/// returned by `AppLocalizations.of(context)`.
///
/// Applications need to include `AppLocalizations.delegate()` in their app's
/// `localizationDelegates` list, and the locales they support in the app's
/// `supportedLocales` list. For example:
///
/// ```dart
/// import 'generated/app_localizations.dart';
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
  /// GlobalMaterialLocalizations.delegate, GlobalCupertinoLocalizations.delegate,
  /// and GlobalWidgetsLocalizations.delegate.
  ///
  /// Additional delegates can be added by appending to this list in
  /// MaterialApp. This list does not have to be used at all if a custom list
  /// of delegates is preferred or required.
  static const List<LocalizationsDelegate<dynamic>> localizationsDelegates =
      <LocalizationsDelegate<dynamic>>[
    delegate,
    GlobalMaterialLocalizations.delegate,
    GlobalCupertinoLocalizations.delegate,
    GlobalWidgetsLocalizations.delegate,
  ];

  /// A list of this localizations delegate's supported locales.
  static const List<Locale> supportedLocales = <Locale>[
    Locale('ar'),
    Locale('en'),
    Locale('es'),
    Locale('fr'),
    Locale('hi'),
    Locale('tr'),
    Locale('ur')
  ];

  /// Application name shown in the OS task switcher
  ///
  /// In en, this message translates to:
  /// **'Taste Track'**
  String get appTitle;

  /// No description provided for @commonCancel.
  ///
  /// In en, this message translates to:
  /// **'Cancel'**
  String get commonCancel;

  /// No description provided for @commonConfirm.
  ///
  /// In en, this message translates to:
  /// **'Confirm'**
  String get commonConfirm;

  /// No description provided for @commonContinue.
  ///
  /// In en, this message translates to:
  /// **'Continue'**
  String get commonContinue;

  /// No description provided for @commonSave.
  ///
  /// In en, this message translates to:
  /// **'Save'**
  String get commonSave;

  /// No description provided for @commonDone.
  ///
  /// In en, this message translates to:
  /// **'Done'**
  String get commonDone;

  /// No description provided for @commonClose.
  ///
  /// In en, this message translates to:
  /// **'Close'**
  String get commonClose;

  /// No description provided for @commonRetry.
  ///
  /// In en, this message translates to:
  /// **'Retry'**
  String get commonRetry;

  /// No description provided for @commonNext.
  ///
  /// In en, this message translates to:
  /// **'Next'**
  String get commonNext;

  /// No description provided for @commonBack.
  ///
  /// In en, this message translates to:
  /// **'Back'**
  String get commonBack;

  /// No description provided for @commonSkip.
  ///
  /// In en, this message translates to:
  /// **'Skip'**
  String get commonSkip;

  /// No description provided for @commonSearch.
  ///
  /// In en, this message translates to:
  /// **'Search'**
  String get commonSearch;

  /// No description provided for @commonApply.
  ///
  /// In en, this message translates to:
  /// **'Apply'**
  String get commonApply;

  /// No description provided for @commonClear.
  ///
  /// In en, this message translates to:
  /// **'Clear'**
  String get commonClear;

  /// No description provided for @commonClearAll.
  ///
  /// In en, this message translates to:
  /// **'Clear all'**
  String get commonClearAll;

  /// No description provided for @commonSeeAll.
  ///
  /// In en, this message translates to:
  /// **'See all'**
  String get commonSeeAll;

  /// No description provided for @commonViewAll.
  ///
  /// In en, this message translates to:
  /// **'View all'**
  String get commonViewAll;

  /// No description provided for @commonEdit.
  ///
  /// In en, this message translates to:
  /// **'Edit'**
  String get commonEdit;

  /// No description provided for @commonDelete.
  ///
  /// In en, this message translates to:
  /// **'Delete'**
  String get commonDelete;

  /// No description provided for @commonRemove.
  ///
  /// In en, this message translates to:
  /// **'Remove'**
  String get commonRemove;

  /// No description provided for @commonAdd.
  ///
  /// In en, this message translates to:
  /// **'Add'**
  String get commonAdd;

  /// No description provided for @commonShare.
  ///
  /// In en, this message translates to:
  /// **'Share'**
  String get commonShare;

  /// No description provided for @commonCopy.
  ///
  /// In en, this message translates to:
  /// **'Copy'**
  String get commonCopy;

  /// No description provided for @commonCopied.
  ///
  /// In en, this message translates to:
  /// **'Copied'**
  String get commonCopied;

  /// No description provided for @commonYes.
  ///
  /// In en, this message translates to:
  /// **'Yes'**
  String get commonYes;

  /// No description provided for @commonNo.
  ///
  /// In en, this message translates to:
  /// **'No'**
  String get commonNo;

  /// No description provided for @commonOk.
  ///
  /// In en, this message translates to:
  /// **'OK'**
  String get commonOk;

  /// No description provided for @commonLoading.
  ///
  /// In en, this message translates to:
  /// **'Loading…'**
  String get commonLoading;

  /// No description provided for @commonSomethingWentWrong.
  ///
  /// In en, this message translates to:
  /// **'Something went wrong'**
  String get commonSomethingWentWrong;

  /// No description provided for @commonNoResults.
  ///
  /// In en, this message translates to:
  /// **'No results'**
  String get commonNoResults;

  /// No description provided for @commonOptional.
  ///
  /// In en, this message translates to:
  /// **'Optional'**
  String get commonOptional;

  /// No description provided for @commonRequired.
  ///
  /// In en, this message translates to:
  /// **'Required'**
  String get commonRequired;

  /// No description provided for @commonFree.
  ///
  /// In en, this message translates to:
  /// **'Free'**
  String get commonFree;

  /// No description provided for @commonTotal.
  ///
  /// In en, this message translates to:
  /// **'Total'**
  String get commonTotal;

  /// No description provided for @commonSubtotal.
  ///
  /// In en, this message translates to:
  /// **'Subtotal'**
  String get commonSubtotal;

  /// No description provided for @commonToday.
  ///
  /// In en, this message translates to:
  /// **'Today'**
  String get commonToday;

  /// No description provided for @commonYesterday.
  ///
  /// In en, this message translates to:
  /// **'Yesterday'**
  String get commonYesterday;

  /// No description provided for @commonTomorrow.
  ///
  /// In en, this message translates to:
  /// **'Tomorrow'**
  String get commonTomorrow;

  /// No description provided for @settingsTitle.
  ///
  /// In en, this message translates to:
  /// **'Settings'**
  String get settingsTitle;

  /// No description provided for @settingsSectionNotifications.
  ///
  /// In en, this message translates to:
  /// **'Notifications'**
  String get settingsSectionNotifications;

  /// No description provided for @settingsSectionPreferences.
  ///
  /// In en, this message translates to:
  /// **'Preferences'**
  String get settingsSectionPreferences;

  /// No description provided for @settingsSectionSupport.
  ///
  /// In en, this message translates to:
  /// **'Support'**
  String get settingsSectionSupport;

  /// No description provided for @settingsPushNotifications.
  ///
  /// In en, this message translates to:
  /// **'Push notifications'**
  String get settingsPushNotifications;

  /// No description provided for @settingsPushNotificationsSubtitle.
  ///
  /// In en, this message translates to:
  /// **'Order updates & delivery'**
  String get settingsPushNotificationsSubtitle;

  /// No description provided for @settingsPromotions.
  ///
  /// In en, this message translates to:
  /// **'Promotions & deals'**
  String get settingsPromotions;

  /// No description provided for @settingsLanguage.
  ///
  /// In en, this message translates to:
  /// **'Language'**
  String get settingsLanguage;

  /// No description provided for @settingsRtlLayout.
  ///
  /// In en, this message translates to:
  /// **'Right-to-left layout'**
  String get settingsRtlLayout;

  /// No description provided for @settingsRtlAuto.
  ///
  /// In en, this message translates to:
  /// **'Auto'**
  String get settingsRtlAuto;

  /// No description provided for @settingsRtlOn.
  ///
  /// In en, this message translates to:
  /// **'On'**
  String get settingsRtlOn;

  /// No description provided for @settingsRtlOff.
  ///
  /// In en, this message translates to:
  /// **'Off'**
  String get settingsRtlOff;

  /// No description provided for @settingsDarkMode.
  ///
  /// In en, this message translates to:
  /// **'Dark mode'**
  String get settingsDarkMode;

  /// No description provided for @settingsHelpCenter.
  ///
  /// In en, this message translates to:
  /// **'Help center'**
  String get settingsHelpCenter;

  /// No description provided for @settingsTermsPrivacy.
  ///
  /// In en, this message translates to:
  /// **'Terms & privacy'**
  String get settingsTermsPrivacy;

  /// No description provided for @settingsLogOut.
  ///
  /// In en, this message translates to:
  /// **'Log out'**
  String get settingsLogOut;

  /// No description provided for @languageTitle.
  ///
  /// In en, this message translates to:
  /// **'Language'**
  String get languageTitle;

  /// Explanatory line under the language picker header
  ///
  /// In en, this message translates to:
  /// **'Choose the language you want to use across the app.'**
  String get languageSubtitle;

  /// Snackbar confirmation after switching language
  ///
  /// In en, this message translates to:
  /// **'Language updated'**
  String get languageApplied;

  /// No description provided for @splashTagline.
  ///
  /// In en, this message translates to:
  /// **'Snap it. Sell it. Ship it.'**
  String get splashTagline;

  /// No description provided for @welcomeSlide1Chip.
  ///
  /// In en, this message translates to:
  /// **'SNAP TO SHOP'**
  String get welcomeSlide1Chip;

  /// No description provided for @welcomeSlide1Title.
  ///
  /// In en, this message translates to:
  /// **'Point. Snap.\nIt\'s yours.'**
  String get welcomeSlide1Title;

  /// No description provided for @welcomeSlide2Chip.
  ///
  /// In en, this message translates to:
  /// **'FAST DELIVERY'**
  String get welcomeSlide2Chip;

  /// No description provided for @welcomeSlide2Title.
  ///
  /// In en, this message translates to:
  /// **'At your door\nin minutes.'**
  String get welcomeSlide2Title;

  /// No description provided for @welcomeSlide2Body.
  ///
  /// In en, this message translates to:
  /// **'One cart across many stores — nearby sellers pack it, riders bring it fast.'**
  String get welcomeSlide2Body;

  /// No description provided for @welcomeSlide3Chip.
  ///
  /// In en, this message translates to:
  /// **'PICKED FOR YOU'**
  String get welcomeSlide3Chip;

  /// No description provided for @welcomeSlide3Title.
  ///
  /// In en, this message translates to:
  /// **'Made for\nyour taste.'**
  String get welcomeSlide3Title;

  /// No description provided for @welcomeSlide3Body.
  ///
  /// In en, this message translates to:
  /// **'Trending finds, flash deals and new arrivals — matched to what you love.'**
  String get welcomeSlide3Body;

  /// No description provided for @welcomeGetStarted.
  ///
  /// In en, this message translates to:
  /// **'Get started'**
  String get welcomeGetStarted;

  /// No description provided for @authWelcome.
  ///
  /// In en, this message translates to:
  /// **'Welcome'**
  String get authWelcome;

  /// No description provided for @authVerifyNumber.
  ///
  /// In en, this message translates to:
  /// **'Verify your number'**
  String get authVerifyNumber;

  /// No description provided for @authPhonePrompt.
  ///
  /// In en, this message translates to:
  /// **'Enter your phone number to continue. We\'ll text you a code.'**
  String get authPhonePrompt;

  /// No description provided for @authOtpPrompt.
  ///
  /// In en, this message translates to:
  /// **'Enter the 6-digit code sent to {target}.'**
  String authOtpPrompt(String target);

  /// Substituted into authOtpPrompt when the masked number is unavailable
  ///
  /// In en, this message translates to:
  /// **'your phone'**
  String get authOtpPromptFallbackTarget;

  /// No description provided for @authPleaseWait.
  ///
  /// In en, this message translates to:
  /// **'Please wait…'**
  String get authPleaseWait;

  /// No description provided for @authOrContinueWith.
  ///
  /// In en, this message translates to:
  /// **'or continue with'**
  String get authOrContinueWith;

  /// No description provided for @authContinueWithGoogle.
  ///
  /// In en, this message translates to:
  /// **'Continue with Google'**
  String get authContinueWithGoogle;

  /// No description provided for @authContinueWithApple.
  ///
  /// In en, this message translates to:
  /// **'Continue with Apple'**
  String get authContinueWithApple;

  /// No description provided for @authResendIn.
  ///
  /// In en, this message translates to:
  /// **'Didn\'t get it? Resend in {countdown}'**
  String authResendIn(String countdown);

  /// No description provided for @authVerifying.
  ///
  /// In en, this message translates to:
  /// **'Verifying…'**
  String get authVerifying;

  /// No description provided for @authVerifyAndContinue.
  ///
  /// In en, this message translates to:
  /// **'Verify & continue'**
  String get authVerifyAndContinue;

  /// No description provided for @authSearchCountry.
  ///
  /// In en, this message translates to:
  /// **'Search country'**
  String get authSearchCountry;

  /// No description provided for @authErrorInvalidPhone.
  ///
  /// In en, this message translates to:
  /// **'Enter a valid phone number for {country}.'**
  String authErrorInvalidPhone(String country);

  /// No description provided for @authErrorEnterOtp.
  ///
  /// In en, this message translates to:
  /// **'Enter the 6-digit code.'**
  String get authErrorEnterOtp;

  /// No description provided for @logoutConfirmTitle.
  ///
  /// In en, this message translates to:
  /// **'Log out?'**
  String get logoutConfirmTitle;

  /// No description provided for @logoutConfirmBody.
  ///
  /// In en, this message translates to:
  /// **'You\'ll need to sign in again to place orders.'**
  String get logoutConfirmBody;

  /// No description provided for @authErrorInvalidPhoneGeneric.
  ///
  /// In en, this message translates to:
  /// **'Enter a valid phone number.'**
  String get authErrorInvalidPhoneGeneric;

  /// No description provided for @authErrorIncorrectCode.
  ///
  /// In en, this message translates to:
  /// **'That code is incorrect. Try again.'**
  String get authErrorIncorrectCode;

  /// No description provided for @authErrorCodeExpired.
  ///
  /// In en, this message translates to:
  /// **'This code expired. Request a new one.'**
  String get authErrorCodeExpired;

  /// No description provided for @authErrorTooManyAttempts.
  ///
  /// In en, this message translates to:
  /// **'Too many attempts. Try again later.'**
  String get authErrorTooManyAttempts;

  /// No description provided for @authErrorSignInCancelled.
  ///
  /// In en, this message translates to:
  /// **'Sign-in was cancelled.'**
  String get authErrorSignInCancelled;

  /// No description provided for @authErrorAccountExists.
  ///
  /// In en, this message translates to:
  /// **'This account already exists with a different sign-in method.'**
  String get authErrorAccountExists;

  /// No description provided for @authErrorGeneric.
  ///
  /// In en, this message translates to:
  /// **'Authentication failed.'**
  String get authErrorGeneric;

  /// No description provided for @paymentWallet.
  ///
  /// In en, this message translates to:
  /// **'Wallet'**
  String get paymentWallet;

  /// No description provided for @paymentWalletBalance.
  ///
  /// In en, this message translates to:
  /// **'Balance {amount}'**
  String paymentWalletBalance(String amount);

  /// Wallet subtitle when the balance cannot cover the order total
  ///
  /// In en, this message translates to:
  /// **'Balance {amount} — not enough'**
  String paymentWalletBalanceShort(String amount);

  /// No description provided for @paymentCashOnDelivery.
  ///
  /// In en, this message translates to:
  /// **'Cash on delivery'**
  String get paymentCashOnDelivery;

  /// No description provided for @paymentCashOnDeliverySubtitle.
  ///
  /// In en, this message translates to:
  /// **'Pay the rider when it arrives'**
  String get paymentCashOnDeliverySubtitle;

  /// No description provided for @paymentTestMode.
  ///
  /// In en, this message translates to:
  /// **'Test mode'**
  String get paymentTestMode;

  /// No description provided for @paymentNoMethods.
  ///
  /// In en, this message translates to:
  /// **'No payment methods are available right now.'**
  String get paymentNoMethods;

  /// No description provided for @paymentNotCompleted.
  ///
  /// In en, this message translates to:
  /// **'Payment was not completed.'**
  String get paymentNotCompleted;

  /// No description provided for @paymentCancelled.
  ///
  /// In en, this message translates to:
  /// **'Payment cancelled.'**
  String get paymentCancelled;

  /// No description provided for @paymentFailed.
  ///
  /// In en, this message translates to:
  /// **'Payment failed.'**
  String get paymentFailed;

  /// No description provided for @paymentOrderDescription.
  ///
  /// In en, this message translates to:
  /// **'Order payment'**
  String get paymentOrderDescription;

  /// No description provided for @checkoutErrorSessionExpired.
  ///
  /// In en, this message translates to:
  /// **'Your session has expired. Please sign in again.'**
  String get checkoutErrorSessionExpired;

  /// No description provided for @checkoutErrorLoadMethods.
  ///
  /// In en, this message translates to:
  /// **'Could not load payment methods. {reason}'**
  String checkoutErrorLoadMethods(String reason);

  /// No description provided for @checkoutErrorLoadMethodsNetwork.
  ///
  /// In en, this message translates to:
  /// **'Could not reach the server to load payment methods. {reason}'**
  String checkoutErrorLoadMethodsNetwork(String reason);

  /// No description provided for @checkoutErrorEmptyCart.
  ///
  /// In en, this message translates to:
  /// **'Your cart is empty.'**
  String get checkoutErrorEmptyCart;

  /// No description provided for @checkoutErrorNoAddress.
  ///
  /// In en, this message translates to:
  /// **'Add a delivery address before placing your order.'**
  String get checkoutErrorNoAddress;

  /// No description provided for @checkoutPaymentCancelledUnpaid.
  ///
  /// In en, this message translates to:
  /// **'Payment cancelled. Your order {orderNumber} is saved and unpaid.'**
  String checkoutPaymentCancelledUnpaid(String orderNumber);

  /// No description provided for @checkoutPaymentFailedUnpaid.
  ///
  /// In en, this message translates to:
  /// **'{reason} Order {orderNumber} is saved and unpaid.'**
  String checkoutPaymentFailedUnpaid(String reason, String orderNumber);

  /// No description provided for @errorRequestFailed.
  ///
  /// In en, this message translates to:
  /// **'Request failed'**
  String get errorRequestFailed;

  /// No description provided for @errorRequestFailedWithCode.
  ///
  /// In en, this message translates to:
  /// **'Request failed ({statusCode})'**
  String errorRequestFailedWithCode(int statusCode);

  /// No description provided for @accountSetupTitle.
  ///
  /// In en, this message translates to:
  /// **'Set up your account'**
  String get accountSetupTitle;

  /// No description provided for @accountSetupSubtitle.
  ///
  /// In en, this message translates to:
  /// **'Just a few details so sellers and riders know who to deliver to.'**
  String get accountSetupSubtitle;

  /// No description provided for @accountSetupFullName.
  ///
  /// In en, this message translates to:
  /// **'Full name'**
  String get accountSetupFullName;

  /// No description provided for @accountSetupEmail.
  ///
  /// In en, this message translates to:
  /// **'Email'**
  String get accountSetupEmail;

  /// No description provided for @accountSetupErrorName.
  ///
  /// In en, this message translates to:
  /// **'Enter your name.'**
  String get accountSetupErrorName;

  /// No description provided for @commonSaving.
  ///
  /// In en, this message translates to:
  /// **'Saving…'**
  String get commonSaving;

  /// No description provided for @locationSetupTitle.
  ///
  /// In en, this message translates to:
  /// **'Where should we deliver?'**
  String get locationSetupTitle;

  /// No description provided for @locationSetupSubtitle.
  ///
  /// In en, this message translates to:
  /// **'Set your location to see nearby sellers and delivery times.'**
  String get locationSetupSubtitle;

  /// No description provided for @locationSetupUseCurrent.
  ///
  /// In en, this message translates to:
  /// **'Use my current location'**
  String get locationSetupUseCurrent;

  /// No description provided for @locationSetupSearchHint.
  ///
  /// In en, this message translates to:
  /// **'Search for an address'**
  String get locationSetupSearchHint;

  /// No description provided for @locationSetupSavedAddresses.
  ///
  /// In en, this message translates to:
  /// **'Saved addresses'**
  String get locationSetupSavedAddresses;

  /// No description provided for @locationSetupConfirm.
  ///
  /// In en, this message translates to:
  /// **'Confirm location'**
  String get locationSetupConfirm;

  /// No description provided for @locationSetupFindingAddress.
  ///
  /// In en, this message translates to:
  /// **'Finding address…'**
  String get locationSetupFindingAddress;

  /// No description provided for @locationSetupMovePin.
  ///
  /// In en, this message translates to:
  /// **'Move the map to set your pin'**
  String get locationSetupMovePin;

  /// No description provided for @locationSetupErrorNoAddress.
  ///
  /// In en, this message translates to:
  /// **'Search for an address or move the map pin.'**
  String get locationSetupErrorNoAddress;

  /// No description provided for @locationSetupErrorPickOnMap.
  ///
  /// In en, this message translates to:
  /// **'Pick an address on the map so we can check delivery.'**
  String get locationSetupErrorPickOnMap;

  /// No description provided for @locationSetupErrorOutOfZone.
  ///
  /// In en, this message translates to:
  /// **'Sorry, we do not deliver to this area yet.'**
  String get locationSetupErrorOutOfZone;

  /// No description provided for @locationSetupErrorServicesOff.
  ///
  /// In en, this message translates to:
  /// **'Turn on location services to continue.'**
  String get locationSetupErrorServicesOff;

  /// No description provided for @locationSetupErrorPermission.
  ///
  /// In en, this message translates to:
  /// **'Location permission is required to find your delivery zone.'**
  String get locationSetupErrorPermission;

  /// Display name for the canonical 'Home' address label. The stored value stays English so it round-trips with the API.
  ///
  /// In en, this message translates to:
  /// **'Home'**
  String get addressLabelHome;

  /// No description provided for @addressLabelWork.
  ///
  /// In en, this message translates to:
  /// **'Work'**
  String get addressLabelWork;

  /// No description provided for @addressLabelOther.
  ///
  /// In en, this message translates to:
  /// **'Other'**
  String get addressLabelOther;

  /// No description provided for @rateTitle.
  ///
  /// In en, this message translates to:
  /// **'Rate your order'**
  String get rateTitle;

  /// No description provided for @rateStore.
  ///
  /// In en, this message translates to:
  /// **'Rate the store'**
  String get rateStore;

  /// No description provided for @rateStoreSubtitle.
  ///
  /// In en, this message translates to:
  /// **'Product quality & accuracy'**
  String get rateStoreSubtitle;

  /// No description provided for @rateDelivery.
  ///
  /// In en, this message translates to:
  /// **'Rate the delivery'**
  String get rateDelivery;

  /// No description provided for @rateDeliverySubtitle.
  ///
  /// In en, this message translates to:
  /// **'Speed & rider experience'**
  String get rateDeliverySubtitle;

  /// No description provided for @rateCommentHint.
  ///
  /// In en, this message translates to:
  /// **'Add a comment (optional)…'**
  String get rateCommentHint;

  /// No description provided for @rateSubmit.
  ///
  /// In en, this message translates to:
  /// **'Submit rating'**
  String get rateSubmit;

  /// No description provided for @ratePickStars.
  ///
  /// In en, this message translates to:
  /// **'Tap the stars to rate the store first.'**
  String get ratePickStars;

  /// No description provided for @rateThanks.
  ///
  /// In en, this message translates to:
  /// **'Thanks — your rating helps other shoppers.'**
  String get rateThanks;

  /// No description provided for @rateFailed.
  ///
  /// In en, this message translates to:
  /// **'We couldn\'t save your rating. Try again.'**
  String get rateFailed;

  /// No description provided for @rateStoreFallback.
  ///
  /// In en, this message translates to:
  /// **'The store'**
  String get rateStoreFallback;

  /// No description provided for @rateRiderFallback.
  ///
  /// In en, this message translates to:
  /// **'Your rider'**
  String get rateRiderFallback;

  /// No description provided for @notificationsTitle.
  ///
  /// In en, this message translates to:
  /// **'Notifications'**
  String get notificationsTitle;

  /// No description provided for @notificationsEmptyTitle.
  ///
  /// In en, this message translates to:
  /// **'No notifications yet'**
  String get notificationsEmptyTitle;

  /// No description provided for @notificationsEmptyBody.
  ///
  /// In en, this message translates to:
  /// **'Updates about your orders will show up here.'**
  String get notificationsEmptyBody;

  /// No description provided for @notificationsMarkAllRead.
  ///
  /// In en, this message translates to:
  /// **'Mark all read'**
  String get notificationsMarkAllRead;

  /// No description provided for @notificationsLoadFailed.
  ///
  /// In en, this message translates to:
  /// **'We couldn\'t load your notifications.'**
  String get notificationsLoadFailed;

  /// No description provided for @profileEditTitle.
  ///
  /// In en, this message translates to:
  /// **'Edit profile'**
  String get profileEditTitle;

  /// No description provided for @profileEditSubtitle.
  ///
  /// In en, this message translates to:
  /// **'Keep your name, email and photo up to date.'**
  String get profileEditSubtitle;

  /// No description provided for @profileSaved.
  ///
  /// In en, this message translates to:
  /// **'Profile updated'**
  String get profileSaved;

  /// No description provided for @profilePhotoFailed.
  ///
  /// In en, this message translates to:
  /// **'We couldn\'t upload that photo. Try another one.'**
  String get profilePhotoFailed;

  /// No description provided for @profileMessagesNew.
  ///
  /// In en, this message translates to:
  /// **'{count} new'**
  String profileMessagesNew(int count);

  /// No description provided for @profileStores.
  ///
  /// In en, this message translates to:
  /// **'Stores'**
  String get profileStores;

  /// No description provided for @profileInviteFriends.
  ///
  /// In en, this message translates to:
  /// **'Invite friends'**
  String get profileInviteFriends;

  /// No description provided for @referralTitle.
  ///
  /// In en, this message translates to:
  /// **'Invite friends'**
  String get referralTitle;

  /// No description provided for @referralBody.
  ///
  /// In en, this message translates to:
  /// **'Share your personal code with friends who are new to {app}.'**
  String referralBody(String app);

  /// No description provided for @referralYourCode.
  ///
  /// In en, this message translates to:
  /// **'Your code'**
  String get referralYourCode;

  /// No description provided for @referralNoCode.
  ///
  /// In en, this message translates to:
  /// **'Your invite code appears here once your account is ready.'**
  String get referralNoCode;

  /// No description provided for @referralCopied.
  ///
  /// In en, this message translates to:
  /// **'Code copied'**
  String get referralCopied;

  /// No description provided for @referralShareButton.
  ///
  /// In en, this message translates to:
  /// **'Share invite'**
  String get referralShareButton;

  /// No description provided for @referralShareMessage.
  ///
  /// In en, this message translates to:
  /// **'Join me on {app}! Use my code {code} when you sign up.'**
  String referralShareMessage(String app, String code);

  /// No description provided for @referralHowTitle.
  ///
  /// In en, this message translates to:
  /// **'How it works'**
  String get referralHowTitle;

  /// No description provided for @referralStep1.
  ///
  /// In en, this message translates to:
  /// **'Share your code with a friend.'**
  String get referralStep1;

  /// No description provided for @referralStep2.
  ///
  /// In en, this message translates to:
  /// **'They enter it when they create their account.'**
  String get referralStep2;

  /// No description provided for @referralStep3.
  ///
  /// In en, this message translates to:
  /// **'Any invite rewards running in your area are added to your wallet.'**
  String get referralStep3;

  /// No description provided for @helpTitle.
  ///
  /// In en, this message translates to:
  /// **'Help & support'**
  String get helpTitle;

  /// No description provided for @helpCallUs.
  ///
  /// In en, this message translates to:
  /// **'Call us'**
  String get helpCallUs;

  /// No description provided for @helpEmailUs.
  ///
  /// In en, this message translates to:
  /// **'Email us'**
  String get helpEmailUs;

  /// No description provided for @helpTopicsTitle.
  ///
  /// In en, this message translates to:
  /// **'Common questions'**
  String get helpTopicsTitle;

  /// No description provided for @helpOrderTitle.
  ///
  /// In en, this message translates to:
  /// **'Need help with an order?'**
  String get helpOrderTitle;

  /// No description provided for @helpOrderBody.
  ///
  /// In en, this message translates to:
  /// **'Open the order to chat with your rider or see its latest status.'**
  String get helpOrderBody;

  /// No description provided for @helpOrderButton.
  ///
  /// In en, this message translates to:
  /// **'View my orders'**
  String get helpOrderButton;

  /// No description provided for @helpNoContacts.
  ///
  /// In en, this message translates to:
  /// **'Support contacts haven\'t been set up yet.'**
  String get helpNoContacts;

  /// No description provided for @helpCannotOpen.
  ///
  /// In en, this message translates to:
  /// **'Couldn\'t open {target}.'**
  String helpCannotOpen(String target);

  /// No description provided for @helpQWhere.
  ///
  /// In en, this message translates to:
  /// **'Where is my order?'**
  String get helpQWhere;

  /// No description provided for @helpAWhere.
  ///
  /// In en, this message translates to:
  /// **'Go to Profile, then My orders, and tap the order. Live status, the rider\'s location and a chat with your rider are all on that screen.'**
  String get helpAWhere;

  /// No description provided for @helpQCancel.
  ///
  /// In en, this message translates to:
  /// **'Can I cancel an order?'**
  String get helpQCancel;

  /// No description provided for @helpACancel.
  ///
  /// In en, this message translates to:
  /// **'Yes, until the store accepts it. Open the order and tap Cancel. After that, contact support.'**
  String get helpACancel;

  /// No description provided for @helpQRefund.
  ///
  /// In en, this message translates to:
  /// **'How do refunds work?'**
  String get helpQRefund;

  /// No description provided for @helpARefund.
  ///
  /// In en, this message translates to:
  /// **'If a store rejects or cancels a paid order, the amount is returned to your original payment method or wallet. For anything else, contact support with your order number.'**
  String get helpARefund;

  /// No description provided for @helpQSnap.
  ///
  /// In en, this message translates to:
  /// **'How does Snap to Shop work?'**
  String get helpQSnap;

  /// No description provided for @helpASnap.
  ///
  /// In en, this message translates to:
  /// **'Take or pick a photo of a product and we\'ll find matching items from stores that deliver to you.'**
  String get helpASnap;

  /// No description provided for @helpQWallet.
  ///
  /// In en, this message translates to:
  /// **'How does the wallet work?'**
  String get helpQWallet;

  /// No description provided for @helpAWallet.
  ///
  /// In en, this message translates to:
  /// **'Top up from the Wallet screen and pay for orders with your balance at checkout. Your balance is in your market\'s currency.'**
  String get helpAWallet;

  /// No description provided for @trackingHelp.
  ///
  /// In en, this message translates to:
  /// **'Help'**
  String get trackingHelp;

  /// No description provided for @trackingCallFailed.
  ///
  /// In en, this message translates to:
  /// **'Couldn\'t start a call to your rider.'**
  String get trackingCallFailed;

  /// No description provided for @orderPlacedTitle.
  ///
  /// In en, this message translates to:
  /// **'Order placed'**
  String get orderPlacedTitle;

  /// No description provided for @orderPlacedBody.
  ///
  /// In en, this message translates to:
  /// **'We\'ve sent your order to {store}. We\'ll notify you as soon as they accept it.'**
  String orderPlacedBody(String store);

  /// No description provided for @orderPlacedNumber.
  ///
  /// In en, this message translates to:
  /// **'Order {number}'**
  String orderPlacedNumber(String number);

  /// No description provided for @orderPlacedTrack.
  ///
  /// In en, this message translates to:
  /// **'Track order'**
  String get orderPlacedTrack;

  /// No description provided for @orderPlacedContinue.
  ///
  /// In en, this message translates to:
  /// **'Continue shopping'**
  String get orderPlacedContinue;

  /// No description provided for @cartAddedTitle.
  ///
  /// In en, this message translates to:
  /// **'Added to cart'**
  String get cartAddedTitle;

  /// No description provided for @cartViewCart.
  ///
  /// In en, this message translates to:
  /// **'View cart'**
  String get cartViewCart;

  /// No description provided for @snapTitle.
  ///
  /// In en, this message translates to:
  /// **'Snap to Shop'**
  String get snapTitle;

  /// No description provided for @snapCaptureHeadline.
  ///
  /// In en, this message translates to:
  /// **'Find it from a photo'**
  String get snapCaptureHeadline;

  /// No description provided for @snapCaptureBody.
  ///
  /// In en, this message translates to:
  /// **'Take a photo of a product or choose one from your gallery, and we\'ll find matching items near you.'**
  String get snapCaptureBody;

  /// No description provided for @snapTipCenter.
  ///
  /// In en, this message translates to:
  /// **'Center the item in good light'**
  String get snapTipCenter;

  /// No description provided for @snapTipOneItem.
  ///
  /// In en, this message translates to:
  /// **'One product per photo works best'**
  String get snapTipOneItem;

  /// No description provided for @snapTipBackground.
  ///
  /// In en, this message translates to:
  /// **'Plain backgrounds give sharper matches'**
  String get snapTipBackground;

  /// No description provided for @snapTakePhoto.
  ///
  /// In en, this message translates to:
  /// **'Take a photo'**
  String get snapTakePhoto;

  /// No description provided for @snapChooseFromGallery.
  ///
  /// In en, this message translates to:
  /// **'Choose from gallery'**
  String get snapChooseFromGallery;

  /// No description provided for @snapCameraDenied.
  ///
  /// In en, this message translates to:
  /// **'Camera access is turned off. Allow it in Settings, or choose a photo from your gallery.'**
  String get snapCameraDenied;

  /// No description provided for @snapGalleryDenied.
  ///
  /// In en, this message translates to:
  /// **'Photo access is turned off. Allow it in Settings to choose a photo.'**
  String get snapGalleryDenied;

  /// No description provided for @snapCameraUnavailable.
  ///
  /// In en, this message translates to:
  /// **'Camera unavailable. Try choosing a photo from your gallery.'**
  String get snapCameraUnavailable;

  /// No description provided for @snapReadFailed.
  ///
  /// In en, this message translates to:
  /// **'Couldn\'t read that image. Try another photo.'**
  String get snapReadFailed;

  /// No description provided for @snapAnalyzing.
  ///
  /// In en, this message translates to:
  /// **'Analyzing your photo…'**
  String get snapAnalyzing;

  /// No description provided for @snapStepDetect.
  ///
  /// In en, this message translates to:
  /// **'Detecting the product'**
  String get snapStepDetect;

  /// No description provided for @snapStepAttributes.
  ///
  /// In en, this message translates to:
  /// **'Reading the brand, size and color'**
  String get snapStepAttributes;

  /// No description provided for @snapStepMatches.
  ///
  /// In en, this message translates to:
  /// **'Finding matches near you'**
  String get snapStepMatches;

  /// No description provided for @snapAnalyzeFailedTitle.
  ///
  /// In en, this message translates to:
  /// **'We couldn\'t analyze that photo'**
  String get snapAnalyzeFailedTitle;

  /// No description provided for @snapAnalyzeFailedBody.
  ///
  /// In en, this message translates to:
  /// **'Check your connection and try again, or retake the photo.'**
  String get snapAnalyzeFailedBody;

  /// No description provided for @snapNoPhotoTitle.
  ///
  /// In en, this message translates to:
  /// **'No photo captured'**
  String get snapNoPhotoTitle;

  /// No description provided for @snapNoPhotoBody.
  ///
  /// In en, this message translates to:
  /// **'Take a photo or choose one from your gallery to search.'**
  String get snapNoPhotoBody;

  /// No description provided for @snapRetake.
  ///
  /// In en, this message translates to:
  /// **'Retake'**
  String get snapRetake;

  /// No description provided for @snapLowConfidence.
  ///
  /// In en, this message translates to:
  /// **'Low visual confidence — showing closest category matches'**
  String get snapLowConfidence;

  /// No description provided for @snapDetected.
  ///
  /// In en, this message translates to:
  /// **'Detected'**
  String get snapDetected;

  /// No description provided for @snapRefine.
  ///
  /// In en, this message translates to:
  /// **'Refine'**
  String get snapRefine;

  /// No description provided for @snapNoDetails.
  ///
  /// In en, this message translates to:
  /// **'No details detected'**
  String get snapNoDetails;

  /// No description provided for @snapYourPhoto.
  ///
  /// In en, this message translates to:
  /// **'Your photo'**
  String get snapYourPhoto;

  /// No description provided for @snapRefineTitle.
  ///
  /// In en, this message translates to:
  /// **'Refine your search'**
  String get snapRefineTitle;

  /// No description provided for @snapRefineSubtitle.
  ///
  /// In en, this message translates to:
  /// **'Narrow the matches by price.'**
  String get snapRefineSubtitle;

  /// No description provided for @snapWhatWeSaw.
  ///
  /// In en, this message translates to:
  /// **'WHAT WE SAW'**
  String get snapWhatWeSaw;

  /// No description provided for @snapMaxPrice.
  ///
  /// In en, this message translates to:
  /// **'MAX PRICE'**
  String get snapMaxPrice;

  /// No description provided for @snapAttributeLine.
  ///
  /// In en, this message translates to:
  /// **'{label}: {value}'**
  String snapAttributeLine(String label, String value);

  /// No description provided for @snapShowMatches.
  ///
  /// In en, this message translates to:
  /// **'Show matches ({count})'**
  String snapShowMatches(int count);

  /// No description provided for @storeNotFoundTitle.
  ///
  /// In en, this message translates to:
  /// **'Store not found'**
  String get storeNotFoundTitle;

  /// No description provided for @storeNotFoundBody.
  ///
  /// In en, this message translates to:
  /// **'This store may have closed or is no longer available.'**
  String get storeNotFoundBody;

  /// No description provided for @storeLoadFailedBody.
  ///
  /// In en, this message translates to:
  /// **'We couldn\'t load this store. Check your connection and try again.'**
  String get storeLoadFailedBody;

  /// No description provided for @storeTabAll.
  ///
  /// In en, this message translates to:
  /// **'All'**
  String get storeTabAll;

  /// No description provided for @storeTabTopRated.
  ///
  /// In en, this message translates to:
  /// **'Top rated'**
  String get storeTabTopRated;

  /// No description provided for @storeTabNewest.
  ///
  /// In en, this message translates to:
  /// **'New'**
  String get storeTabNewest;

  /// No description provided for @storeTabLowestPrice.
  ///
  /// In en, this message translates to:
  /// **'Lowest price'**
  String get storeTabLowestPrice;

  /// No description provided for @storeNoProducts.
  ///
  /// In en, this message translates to:
  /// **'No products yet'**
  String get storeNoProducts;

  /// No description provided for @storeProductsLoadFailed.
  ///
  /// In en, this message translates to:
  /// **'Couldn\'t load products'**
  String get storeProductsLoadFailed;

  /// No description provided for @storeLoadMoreFailed.
  ///
  /// In en, this message translates to:
  /// **'Couldn\'t load more products'**
  String get storeLoadMoreFailed;

  /// No description provided for @storeReviewCount.
  ///
  /// In en, this message translates to:
  /// **'{count, plural, =1{1 review} other{{count} reviews}}'**
  String storeReviewCount(int count);

  /// No description provided for @storeOrdersCount.
  ///
  /// In en, this message translates to:
  /// **'{orders} orders'**
  String storeOrdersCount(String orders);

  /// No description provided for @storeFreeDelivery.
  ///
  /// In en, this message translates to:
  /// **'Free delivery'**
  String get storeFreeDelivery;

  /// No description provided for @storeDeliveryFee.
  ///
  /// In en, this message translates to:
  /// **'{fee} delivery'**
  String storeDeliveryFee(String fee);

  /// No description provided for @storeFreeDeliveryOver.
  ///
  /// In en, this message translates to:
  /// **'free over {amount}'**
  String storeFreeDeliveryOver(String amount);

  /// No description provided for @storeShareText.
  ///
  /// In en, this message translates to:
  /// **'Check out {store} on {app}'**
  String storeShareText(String store, String app);

  /// No description provided for @storeVerified.
  ///
  /// In en, this message translates to:
  /// **'Verified store'**
  String get storeVerified;

  /// No description provided for @storeFeaturedTitle.
  ///
  /// In en, this message translates to:
  /// **'Featured stores'**
  String get storeFeaturedTitle;

  /// No description provided for @storeNoShops.
  ///
  /// In en, this message translates to:
  /// **'No shops found'**
  String get storeNoShops;

  /// No description provided for @productCouldNotAddTitle.
  ///
  /// In en, this message translates to:
  /// **'Could not add'**
  String get productCouldNotAddTitle;

  /// No description provided for @productCouldNotAddBody.
  ///
  /// In en, this message translates to:
  /// **'This item could not be added to your cart.'**
  String get productCouldNotAddBody;

  /// No description provided for @productAiListing.
  ///
  /// In en, this message translates to:
  /// **'AI listing'**
  String get productAiListing;

  /// No description provided for @productInStock.
  ///
  /// In en, this message translates to:
  /// **'In stock'**
  String get productInStock;

  /// No description provided for @productOutOfStock.
  ///
  /// In en, this message translates to:
  /// **'Out of stock'**
  String get productOutOfStock;

  /// No description provided for @productRequiresPrescription.
  ///
  /// In en, this message translates to:
  /// **'Prescription required'**
  String get productRequiresPrescription;

  /// No description provided for @productDescription.
  ///
  /// In en, this message translates to:
  /// **'Description'**
  String get productDescription;

  /// No description provided for @productSimilarItems.
  ///
  /// In en, this message translates to:
  /// **'Similar items'**
  String get productSimilarItems;

  /// No description provided for @productFrequentlyBought.
  ///
  /// In en, this message translates to:
  /// **'Frequently bought together'**
  String get productFrequentlyBought;

  /// No description provided for @productAddToCart.
  ///
  /// In en, this message translates to:
  /// **'Add to cart'**
  String get productAddToCart;

  /// No description provided for @productVerified.
  ///
  /// In en, this message translates to:
  /// **'Verified'**
  String get productVerified;

  /// No description provided for @productVisitStore.
  ///
  /// In en, this message translates to:
  /// **'Visit store'**
  String get productVisitStore;

  /// No description provided for @productOptions.
  ///
  /// In en, this message translates to:
  /// **'Options'**
  String get productOptions;

  /// No description provided for @productNotFound.
  ///
  /// In en, this message translates to:
  /// **'This product isn\'t available anymore.'**
  String get productNotFound;

  /// No description provided for @productLoadFailed.
  ///
  /// In en, this message translates to:
  /// **'Could not load this product. Check your connection and try again.'**
  String get productLoadFailed;

  /// No description provided for @productVariantPriceDelta.
  ///
  /// In en, this message translates to:
  /// **'{label} · +{price}'**
  String productVariantPriceDelta(String label, String price);

  /// No description provided for @productSaveDiscount.
  ///
  /// In en, this message translates to:
  /// **'Save {amount}'**
  String productSaveDiscount(String amount);

  /// No description provided for @productReviewCount.
  ///
  /// In en, this message translates to:
  /// **'{count, plural, =1{1 review} other{{count} reviews}}'**
  String productReviewCount(int count);

  /// No description provided for @productShareText.
  ///
  /// In en, this message translates to:
  /// **'Check out {title} ({price}) on {app}'**
  String productShareText(String title, String price, String app);

  /// No description provided for @productShareTextFromStore.
  ///
  /// In en, this message translates to:
  /// **'Check out {title} ({price}) from {store} on {app}'**
  String productShareTextFromStore(
      String title, String price, String store, String app);

  /// No description provided for @dishInvalid.
  ///
  /// In en, this message translates to:
  /// **'Invalid dish'**
  String get dishInvalid;

  /// No description provided for @dishNotFound.
  ///
  /// In en, this message translates to:
  /// **'Dish not found'**
  String get dishNotFound;

  /// No description provided for @dishLoadFailed.
  ///
  /// In en, this message translates to:
  /// **'We couldn\'t load this dish.'**
  String get dishLoadFailed;

  /// No description provided for @dishNoteHint.
  ///
  /// In en, this message translates to:
  /// **'Add a note for the kitchen…'**
  String get dishNoteHint;

  /// No description provided for @dishUnavailableNow.
  ///
  /// In en, this message translates to:
  /// **'This dish can\'t be ordered right now.'**
  String get dishUnavailableNow;

  /// No description provided for @dishAddItem.
  ///
  /// In en, this message translates to:
  /// **'Add item'**
  String get dishAddItem;

  /// No description provided for @dishRuleChooseOne.
  ///
  /// In en, this message translates to:
  /// **'Choose 1'**
  String get dishRuleChooseOne;

  /// No description provided for @dishRuleUpToOne.
  ///
  /// In en, this message translates to:
  /// **'Choose up to 1'**
  String get dishRuleUpToOne;

  /// No description provided for @dishRuleChooseN.
  ///
  /// In en, this message translates to:
  /// **'Choose {count}'**
  String dishRuleChooseN(int count);

  /// No description provided for @dishRuleChooseRange.
  ///
  /// In en, this message translates to:
  /// **'Choose {min} to {max}'**
  String dishRuleChooseRange(int min, int max);

  /// No description provided for @dishRuleUpToN.
  ///
  /// In en, this message translates to:
  /// **'Choose up to {count}'**
  String dishRuleUpToN(int count);

  /// No description provided for @dishRuleAtLeastN.
  ///
  /// In en, this message translates to:
  /// **'Choose at least {count}'**
  String dishRuleAtLeastN(int count);

  /// No description provided for @dishPickRequired.
  ///
  /// In en, this message translates to:
  /// **'Please choose a {group}.'**
  String dishPickRequired(String group);

  /// No description provided for @dishPickAtLeast.
  ///
  /// In en, this message translates to:
  /// **'Pick at least {count} from {group}.'**
  String dishPickAtLeast(int count, String group);

  /// No description provided for @dishOptionUnavailable.
  ///
  /// In en, this message translates to:
  /// **'Unavailable'**
  String get dishOptionUnavailable;

  /// No description provided for @common2TryAgain.
  ///
  /// In en, this message translates to:
  /// **'Try again'**
  String get common2TryAgain;

  /// No description provided for @common2GoBack.
  ///
  /// In en, this message translates to:
  /// **'Go back'**
  String get common2GoBack;

  /// No description provided for @common2NetworkError.
  ///
  /// In en, this message translates to:
  /// **'Could not reach the server. Check your connection and try again.'**
  String get common2NetworkError;

  /// No description provided for @common2SessionExpired.
  ///
  /// In en, this message translates to:
  /// **'Your session has expired. Please sign in again.'**
  String get common2SessionExpired;

  /// No description provided for @authResendCode.
  ///
  /// In en, this message translates to:
  /// **'Resend code'**
  String get authResendCode;

  /// No description provided for @authCodeResent.
  ///
  /// In en, this message translates to:
  /// **'We sent you a new code.'**
  String get authCodeResent;

  /// No description provided for @authTermsApp.
  ///
  /// In en, this message translates to:
  /// **'By continuing you agree to {app}\'s Terms & Privacy Policy.'**
  String authTermsApp(String app);

  /// No description provided for @onbWelcomeSlide1BodyApp.
  ///
  /// In en, this message translates to:
  /// **'Aim your camera at anything you like — {app} finds it from sellers near you.'**
  String onbWelcomeSlide1BodyApp(String app);

  /// No description provided for @onbSplashTagline.
  ///
  /// In en, this message translates to:
  /// **'Everything you need, delivered fast.'**
  String get onbSplashTagline;

  /// No description provided for @onbEmailHint.
  ///
  /// In en, this message translates to:
  /// **'name@example.com'**
  String get onbEmailHint;

  /// No description provided for @profileShopping.
  ///
  /// In en, this message translates to:
  /// **'Shopping'**
  String get profileShopping;

  /// No description provided for @profileAccount.
  ///
  /// In en, this message translates to:
  /// **'Account'**
  String get profileAccount;

  /// No description provided for @profileMyOrders.
  ///
  /// In en, this message translates to:
  /// **'My orders'**
  String get profileMyOrders;

  /// No description provided for @profileMessages.
  ///
  /// In en, this message translates to:
  /// **'Messages'**
  String get profileMessages;

  /// No description provided for @profileAddresses.
  ///
  /// In en, this message translates to:
  /// **'Addresses'**
  String get profileAddresses;

  /// No description provided for @profileAddContact.
  ///
  /// In en, this message translates to:
  /// **'Add your contact details'**
  String get profileAddContact;

  /// No description provided for @profileYourAccount.
  ///
  /// In en, this message translates to:
  /// **'Your account'**
  String get profileYourAccount;

  /// No description provided for @profileWalletBalance.
  ///
  /// In en, this message translates to:
  /// **'Wallet balance'**
  String get profileWalletBalance;

  /// No description provided for @settingsTerms.
  ///
  /// In en, this message translates to:
  /// **'Terms of service'**
  String get settingsTerms;

  /// No description provided for @settingsPrivacy.
  ///
  /// In en, this message translates to:
  /// **'Privacy policy'**
  String get settingsPrivacy;

  /// No description provided for @addressAddNew.
  ///
  /// In en, this message translates to:
  /// **'Add new address'**
  String get addressAddNew;

  /// No description provided for @addressDefaultHint.
  ///
  /// In en, this message translates to:
  /// **'Tap an address to make it your default — new orders are delivered there.'**
  String get addressDefaultHint;

  /// No description provided for @addressEmptyTitle.
  ///
  /// In en, this message translates to:
  /// **'No saved addresses yet'**
  String get addressEmptyTitle;

  /// No description provided for @addressEmptyBody.
  ///
  /// In en, this message translates to:
  /// **'Add one so checkout knows where to send your orders.'**
  String get addressEmptyBody;

  /// No description provided for @addressDefaultBadge.
  ///
  /// In en, this message translates to:
  /// **'Default'**
  String get addressDefaultBadge;

  /// No description provided for @addressEditTitle.
  ///
  /// In en, this message translates to:
  /// **'Edit address'**
  String get addressEditTitle;

  /// No description provided for @addressAddTitle.
  ///
  /// In en, this message translates to:
  /// **'Add address'**
  String get addressAddTitle;

  /// No description provided for @addressSearchLabel.
  ///
  /// In en, this message translates to:
  /// **'Search address'**
  String get addressSearchLabel;

  /// No description provided for @addressSearchHint.
  ///
  /// In en, this message translates to:
  /// **'Street, area or landmark'**
  String get addressSearchHint;

  /// No description provided for @addressLine2Label.
  ///
  /// In en, this message translates to:
  /// **'Apartment, floor, building (optional)'**
  String get addressLine2Label;

  /// No description provided for @addressLine2Hint.
  ///
  /// In en, this message translates to:
  /// **'Apt 4B'**
  String get addressLine2Hint;

  /// No description provided for @addressNoteLabel.
  ///
  /// In en, this message translates to:
  /// **'Delivery note (optional)'**
  String get addressNoteLabel;

  /// No description provided for @addressNoteHint.
  ///
  /// In en, this message translates to:
  /// **'Leave at door'**
  String get addressNoteHint;

  /// No description provided for @addressSaveAs.
  ///
  /// In en, this message translates to:
  /// **'Save as'**
  String get addressSaveAs;

  /// No description provided for @addressCustomLabelHint.
  ///
  /// In en, this message translates to:
  /// **'Mom\'s place'**
  String get addressCustomLabelHint;

  /// No description provided for @addressSaveChanges.
  ///
  /// In en, this message translates to:
  /// **'Save changes'**
  String get addressSaveChanges;

  /// No description provided for @addressSave.
  ///
  /// In en, this message translates to:
  /// **'Save address'**
  String get addressSave;

  /// No description provided for @addressDeleteTitle.
  ///
  /// In en, this message translates to:
  /// **'Delete this address?'**
  String get addressDeleteTitle;

  /// No description provided for @addressDeleteBody.
  ///
  /// In en, this message translates to:
  /// **'It will be removed from your account.'**
  String get addressDeleteBody;

  /// No description provided for @addressSetDefault.
  ///
  /// In en, this message translates to:
  /// **'Set as default'**
  String get addressSetDefault;

  /// No description provided for @addressSetDefaultBody.
  ///
  /// In en, this message translates to:
  /// **'Orders are delivered here unless you change it.'**
  String get addressSetDefaultBody;

  /// No description provided for @addressErrorPickStreet.
  ///
  /// In en, this message translates to:
  /// **'Search for your address and pick it from the list.'**
  String get addressErrorPickStreet;

  /// No description provided for @addressErrorPickFromSearch.
  ///
  /// In en, this message translates to:
  /// **'Pick the address from search so we can check delivery.'**
  String get addressErrorPickFromSearch;

  /// No description provided for @addressErrorName.
  ///
  /// In en, this message translates to:
  /// **'Give this address a name.'**
  String get addressErrorName;

  /// No description provided for @walletAvailableBalance.
  ///
  /// In en, this message translates to:
  /// **'Available balance'**
  String get walletAvailableBalance;

  /// No description provided for @walletTopUp.
  ///
  /// In en, this message translates to:
  /// **'Top up'**
  String get walletTopUp;

  /// No description provided for @walletTransactions.
  ///
  /// In en, this message translates to:
  /// **'Transactions'**
  String get walletTransactions;

  /// No description provided for @walletNoActivity.
  ///
  /// In en, this message translates to:
  /// **'No wallet activity yet.'**
  String get walletNoActivity;

  /// No description provided for @walletLoadFailed.
  ///
  /// In en, this message translates to:
  /// **'We couldn\'t load your wallet.'**
  String get walletLoadFailed;

  /// No description provided for @walletTopUpTitle.
  ///
  /// In en, this message translates to:
  /// **'Top up wallet'**
  String get walletTopUpTitle;

  /// No description provided for @walletTopUpAdded.
  ///
  /// In en, this message translates to:
  /// **'Added {amount} to your wallet.'**
  String walletTopUpAdded(String amount);

  /// No description provided for @walletOtherAmount.
  ///
  /// In en, this message translates to:
  /// **'Enter another amount'**
  String get walletOtherAmount;

  /// No description provided for @walletPayWith.
  ///
  /// In en, this message translates to:
  /// **'Pay with'**
  String get walletPayWith;

  /// No description provided for @walletAddFunds.
  ///
  /// In en, this message translates to:
  /// **'Add funds'**
  String get walletAddFunds;

  /// No description provided for @walletAddAmount.
  ///
  /// In en, this message translates to:
  /// **'Add {amount}'**
  String walletAddAmount(String amount);

  /// No description provided for @walletInvalidAmount.
  ///
  /// In en, this message translates to:
  /// **'Enter a valid amount.'**
  String get walletInvalidAmount;

  /// No description provided for @walletMinTopUp.
  ///
  /// In en, this message translates to:
  /// **'Minimum top-up is {amount}.'**
  String walletMinTopUp(String amount);

  /// No description provided for @walletMaxTopUp.
  ///
  /// In en, this message translates to:
  /// **'Maximum top-up is {amount}.'**
  String walletMaxTopUp(String amount);

  /// No description provided for @walletChooseMethod.
  ///
  /// In en, this message translates to:
  /// **'Choose a payment method first.'**
  String get walletChooseMethod;

  /// No description provided for @ordersTabActive.
  ///
  /// In en, this message translates to:
  /// **'Active'**
  String get ordersTabActive;

  /// No description provided for @ordersTabPast.
  ///
  /// In en, this message translates to:
  /// **'Past'**
  String get ordersTabPast;

  /// No description provided for @ordersCannotReorder.
  ///
  /// In en, this message translates to:
  /// **'Cannot reorder'**
  String get ordersCannotReorder;

  /// No description provided for @ordersItemsUnavailable.
  ///
  /// In en, this message translates to:
  /// **'These items are no longer available.'**
  String get ordersItemsUnavailable;

  /// No description provided for @ordersLoadFailed.
  ///
  /// In en, this message translates to:
  /// **'We couldn\'t load your orders.'**
  String get ordersLoadFailed;

  /// No description provided for @ordersEmptyActiveTitle.
  ///
  /// In en, this message translates to:
  /// **'No orders in progress'**
  String get ordersEmptyActiveTitle;

  /// No description provided for @ordersEmptyActiveBody.
  ///
  /// In en, this message translates to:
  /// **'Your live orders and their progress will show up here.'**
  String get ordersEmptyActiveBody;

  /// No description provided for @ordersEmptyPastTitle.
  ///
  /// In en, this message translates to:
  /// **'No past orders yet'**
  String get ordersEmptyPastTitle;

  /// No description provided for @ordersEmptyPastBody.
  ///
  /// In en, this message translates to:
  /// **'Delivered and cancelled orders are kept here.'**
  String get ordersEmptyPastBody;

  /// No description provided for @ordersThisWeek.
  ///
  /// In en, this message translates to:
  /// **'This week'**
  String get ordersThisWeek;

  /// No description provided for @ordersEarlier.
  ///
  /// In en, this message translates to:
  /// **'Earlier'**
  String get ordersEarlier;

  /// No description provided for @ordersItemCount.
  ///
  /// In en, this message translates to:
  /// **'{count, plural, =1{1 item} other{{count} items}}'**
  String ordersItemCount(int count);

  /// No description provided for @ordersStatusPreparing.
  ///
  /// In en, this message translates to:
  /// **'{status} · preparing'**
  String ordersStatusPreparing(String status);

  /// No description provided for @ordersArrivingSoon.
  ///
  /// In en, this message translates to:
  /// **'Arriving soon'**
  String get ordersArrivingSoon;

  /// No description provided for @ordersArrivingIn.
  ///
  /// In en, this message translates to:
  /// **'Arriving in ~{minutes} min'**
  String ordersArrivingIn(int minutes);

  /// No description provided for @ordersRiderNearby.
  ///
  /// In en, this message translates to:
  /// **'{eta} · {rider} is nearby'**
  String ordersRiderNearby(String eta, String rider);

  /// No description provided for @ordersWaitingStore.
  ///
  /// In en, this message translates to:
  /// **'Waiting for the store to confirm'**
  String get ordersWaitingStore;

  /// No description provided for @ordersWaitingRestaurant.
  ///
  /// In en, this message translates to:
  /// **'Waiting for the restaurant to confirm'**
  String get ordersWaitingRestaurant;

  /// No description provided for @ordersWaitingPharmacist.
  ///
  /// In en, this message translates to:
  /// **'Waiting for the pharmacist to confirm'**
  String get ordersWaitingPharmacist;

  /// No description provided for @ordersWaitingCourier.
  ///
  /// In en, this message translates to:
  /// **'Waiting for the courier to confirm'**
  String get ordersWaitingCourier;

  /// No description provided for @ordersPreparing.
  ///
  /// In en, this message translates to:
  /// **'Preparing your order'**
  String get ordersPreparing;

  /// No description provided for @ordersEstimatedDelivery.
  ///
  /// In en, this message translates to:
  /// **'Estimated delivery {time}'**
  String ordersEstimatedDelivery(String time);

  /// No description provided for @ordersTrack.
  ///
  /// In en, this message translates to:
  /// **'Track'**
  String get ordersTrack;

  /// No description provided for @ordersDelivered.
  ///
  /// In en, this message translates to:
  /// **'Delivered'**
  String get ordersDelivered;

  /// No description provided for @ordersReorder.
  ///
  /// In en, this message translates to:
  /// **'Reorder'**
  String get ordersReorder;

  /// No description provided for @ordersRate.
  ///
  /// In en, this message translates to:
  /// **'Rate order'**
  String get ordersRate;

  /// No description provided for @ordersReceipt.
  ///
  /// In en, this message translates to:
  /// **'Receipt'**
  String get ordersReceipt;

  /// No description provided for @ordersPlacedOn.
  ///
  /// In en, this message translates to:
  /// **'Placed {date}'**
  String ordersPlacedOn(String date);

  /// No description provided for @ordersPaid.
  ///
  /// In en, this message translates to:
  /// **'Paid'**
  String get ordersPaid;

  /// No description provided for @ordersUnpaid.
  ///
  /// In en, this message translates to:
  /// **'Not paid'**
  String get ordersUnpaid;

  /// No description provided for @trackingCancelTitle.
  ///
  /// In en, this message translates to:
  /// **'Cancel order?'**
  String get trackingCancelTitle;

  /// No description provided for @trackingCancelOrder.
  ///
  /// In en, this message translates to:
  /// **'Cancel order'**
  String get trackingCancelOrder;

  /// No description provided for @trackingKeepIt.
  ///
  /// In en, this message translates to:
  /// **'Keep it'**
  String get trackingKeepIt;

  /// No description provided for @trackingCancelBody.
  ///
  /// In en, this message translates to:
  /// **'The store will be notified and any payment will be refunded.'**
  String get trackingCancelBody;

  /// No description provided for @trackingCancelled.
  ///
  /// In en, this message translates to:
  /// **'Your order has been cancelled.'**
  String get trackingCancelled;

  /// No description provided for @trackingCancelFailed.
  ///
  /// In en, this message translates to:
  /// **'This order could no longer be cancelled.'**
  String get trackingCancelFailed;

  /// No description provided for @trackingOrderFallback.
  ///
  /// In en, this message translates to:
  /// **'Order'**
  String get trackingOrderFallback;

  /// No description provided for @trackingNotFound.
  ///
  /// In en, this message translates to:
  /// **'This order could not be found.'**
  String get trackingNotFound;

  /// No description provided for @trackingLoadFailed.
  ///
  /// In en, this message translates to:
  /// **'We couldn\'t load this order.'**
  String get trackingLoadFailed;

  /// No description provided for @trackingStore.
  ///
  /// In en, this message translates to:
  /// **'Store'**
  String get trackingStore;

  /// No description provided for @trackingDeliveryAddress.
  ///
  /// In en, this message translates to:
  /// **'Delivery address'**
  String get trackingDeliveryAddress;

  /// No description provided for @trackingRider.
  ///
  /// In en, this message translates to:
  /// **'Rider'**
  String get trackingRider;

  /// No description provided for @trackingAboutMin.
  ///
  /// In en, this message translates to:
  /// **'About {minutes} min'**
  String trackingAboutMin(int minutes);

  /// No description provided for @trackingArrivingIn.
  ///
  /// In en, this message translates to:
  /// **'Arriving in about {minutes} min'**
  String trackingArrivingIn(int minutes);

  /// No description provided for @trackingLive.
  ///
  /// In en, this message translates to:
  /// **'Live'**
  String get trackingLive;

  /// No description provided for @trackingMinAway.
  ///
  /// In en, this message translates to:
  /// **'{minutes} min away'**
  String trackingMinAway(int minutes);

  /// No description provided for @trackingOrderStatus.
  ///
  /// In en, this message translates to:
  /// **'Order status'**
  String get trackingOrderStatus;

  /// No description provided for @trackingConfirmedBy.
  ///
  /// In en, this message translates to:
  /// **'Confirmed by {store}'**
  String trackingConfirmedBy(String store);

  /// No description provided for @trackingItems.
  ///
  /// In en, this message translates to:
  /// **'Items ({count})'**
  String trackingItems(int count);

  /// No description provided for @trackingDiscount.
  ///
  /// In en, this message translates to:
  /// **'Discount'**
  String get trackingDiscount;

  /// No description provided for @trackingDelivery.
  ///
  /// In en, this message translates to:
  /// **'Delivery'**
  String get trackingDelivery;

  /// No description provided for @trackingServiceFee.
  ///
  /// In en, this message translates to:
  /// **'Service fee'**
  String get trackingServiceFee;

  /// No description provided for @trackingTip.
  ///
  /// In en, this message translates to:
  /// **'Tip'**
  String get trackingTip;

  /// No description provided for @chatSayHelloRider.
  ///
  /// In en, this message translates to:
  /// **'Say hello to your rider'**
  String get chatSayHelloRider;

  /// No description provided for @chatSayHelloDoctor.
  ///
  /// In en, this message translates to:
  /// **'Say hello to your doctor'**
  String get chatSayHelloDoctor;

  /// No description provided for @chatSayHelloStore.
  ///
  /// In en, this message translates to:
  /// **'Say hello to the store'**
  String get chatSayHelloStore;

  /// No description provided for @chatHintRider.
  ///
  /// In en, this message translates to:
  /// **'Message your rider…'**
  String get chatHintRider;

  /// No description provided for @chatHintDoctor.
  ///
  /// In en, this message translates to:
  /// **'Message your doctor…'**
  String get chatHintDoctor;

  /// No description provided for @chatHintStore.
  ///
  /// In en, this message translates to:
  /// **'Message the store…'**
  String get chatHintStore;

  /// No description provided for @chatTypeRider.
  ///
  /// In en, this message translates to:
  /// **'Rider'**
  String get chatTypeRider;

  /// No description provided for @chatTypeDoctor.
  ///
  /// In en, this message translates to:
  /// **'Doctor'**
  String get chatTypeDoctor;

  /// No description provided for @chatTypeStore.
  ///
  /// In en, this message translates to:
  /// **'Store'**
  String get chatTypeStore;

  /// No description provided for @chatQrWhereAreYou.
  ///
  /// In en, this message translates to:
  /// **'Where are you?'**
  String get chatQrWhereAreYou;

  /// No description provided for @chatQrAtGate.
  ///
  /// In en, this message translates to:
  /// **'I\'m at the gate'**
  String get chatQrAtGate;

  /// No description provided for @chatQrCallMe.
  ///
  /// In en, this message translates to:
  /// **'Please call me'**
  String get chatQrCallMe;

  /// No description provided for @chatQrThanks.
  ///
  /// In en, this message translates to:
  /// **'Thanks!'**
  String get chatQrThanks;

  /// No description provided for @chatQrDoctorHello.
  ///
  /// In en, this message translates to:
  /// **'Hello, doctor'**
  String get chatQrDoctorHello;

  /// No description provided for @chatQrDoctorMedication.
  ///
  /// In en, this message translates to:
  /// **'I have a question about my medication'**
  String get chatQrDoctorMedication;

  /// No description provided for @chatQrDoctorSymptoms.
  ///
  /// In en, this message translates to:
  /// **'I\'d like to describe my symptoms'**
  String get chatQrDoctorSymptoms;

  /// No description provided for @chatQrStoreReady.
  ///
  /// In en, this message translates to:
  /// **'Is my order ready?'**
  String get chatQrStoreReady;

  /// No description provided for @chatQrStoreChange.
  ///
  /// In en, this message translates to:
  /// **'Can I change my order?'**
  String get chatQrStoreChange;

  /// No description provided for @chatSendFailed.
  ///
  /// In en, this message translates to:
  /// **'Couldn\'t send'**
  String get chatSendFailed;

  /// No description provided for @chatSendFailedBody.
  ///
  /// In en, this message translates to:
  /// **'Please try again.'**
  String get chatSendFailedBody;

  /// No description provided for @chatNotFound.
  ///
  /// In en, this message translates to:
  /// **'Conversation not found.'**
  String get chatNotFound;

  /// No description provided for @chatOrderTagId.
  ///
  /// In en, this message translates to:
  /// **'Order #{id}'**
  String chatOrderTagId(int id);

  /// No description provided for @chatNow.
  ///
  /// In en, this message translates to:
  /// **'Now'**
  String get chatNow;

  /// No description provided for @chatMinutesShort.
  ///
  /// In en, this message translates to:
  /// **'{count}m'**
  String chatMinutesShort(int count);

  /// No description provided for @chatDaysShort.
  ///
  /// In en, this message translates to:
  /// **'{count}d'**
  String chatDaysShort(int count);

  /// No description provided for @chatSearchHint.
  ///
  /// In en, this message translates to:
  /// **'Search messages'**
  String get chatSearchHint;

  /// No description provided for @chatEmpty.
  ///
  /// In en, this message translates to:
  /// **'No chats yet.\nOpen an active delivery to message your rider.'**
  String get chatEmpty;

  /// No description provided for @chatYouPrefix.
  ///
  /// In en, this message translates to:
  /// **'You: {text}'**
  String chatYouPrefix(String text);

  /// No description provided for @chatNoMessages.
  ///
  /// In en, this message translates to:
  /// **'No messages yet'**
  String get chatNoMessages;

  /// No description provided for @navHome.
  ///
  /// In en, this message translates to:
  /// **'Home'**
  String get navHome;

  /// No description provided for @navCart.
  ///
  /// In en, this message translates to:
  /// **'Cart'**
  String get navCart;

  /// No description provided for @navProfile.
  ///
  /// In en, this message translates to:
  /// **'Profile'**
  String get navProfile;

  /// No description provided for @homeModuleFood.
  ///
  /// In en, this message translates to:
  /// **'Food'**
  String get homeModuleFood;

  /// No description provided for @foodCravingTitle.
  ///
  /// In en, this message translates to:
  /// **'What are you craving?'**
  String get foodCravingTitle;

  /// No description provided for @foodRestaurants.
  ///
  /// In en, this message translates to:
  /// **'Restaurants'**
  String get foodRestaurants;

  /// No description provided for @foodLoadFailed.
  ///
  /// In en, this message translates to:
  /// **'We couldn\'t load restaurants. Check your connection and try again.'**
  String get foodLoadFailed;

  /// No description provided for @foodFilterAll.
  ///
  /// In en, this message translates to:
  /// **'All'**
  String get foodFilterAll;

  /// No description provided for @foodFilterNearby.
  ///
  /// In en, this message translates to:
  /// **'Nearby'**
  String get foodFilterNearby;

  /// No description provided for @foodFilterTopRated.
  ///
  /// In en, this message translates to:
  /// **'Top rated'**
  String get foodFilterTopRated;

  /// No description provided for @foodFilterOffers.
  ///
  /// In en, this message translates to:
  /// **'Offers'**
  String get foodFilterOffers;

  /// No description provided for @foodFilterFreeDelivery.
  ///
  /// In en, this message translates to:
  /// **'Free delivery'**
  String get foodFilterFreeDelivery;

  /// No description provided for @foodFilterUnder30.
  ///
  /// In en, this message translates to:
  /// **'Under 30 min'**
  String get foodFilterUnder30;

  /// No description provided for @foodTopRatedNearYou.
  ///
  /// In en, this message translates to:
  /// **'Top rated near you'**
  String get foodTopRatedNearYou;

  /// No description provided for @foodTrendingNow.
  ///
  /// In en, this message translates to:
  /// **'Trending now'**
  String get foodTrendingNow;

  /// No description provided for @foodOffersForYou.
  ///
  /// In en, this message translates to:
  /// **'Offers for you'**
  String get foodOffersForYou;

  /// No description provided for @foodFastestNearYou.
  ///
  /// In en, this message translates to:
  /// **'Fastest near you'**
  String get foodFastestNearYou;

  /// No description provided for @foodSearchHint.
  ///
  /// In en, this message translates to:
  /// **'Search dishes & restaurants'**
  String get foodSearchHint;

  /// No description provided for @foodNoRestaurantsMatch.
  ///
  /// In en, this message translates to:
  /// **'No restaurants match this filter yet'**
  String get foodNoRestaurantsMatch;

  /// No description provided for @foodFreeDelivery.
  ///
  /// In en, this message translates to:
  /// **'Free delivery'**
  String get foodFreeDelivery;

  /// No description provided for @foodVerifiedStore.
  ///
  /// In en, this message translates to:
  /// **'Verified store'**
  String get foodVerifiedStore;

  /// No description provided for @foodRestaurantLoadFailed.
  ///
  /// In en, this message translates to:
  /// **'We couldn\'t load this restaurant.'**
  String get foodRestaurantLoadFailed;

  /// No description provided for @foodRatingsCount.
  ///
  /// In en, this message translates to:
  /// **'{count} ratings'**
  String foodRatingsCount(String count);

  /// No description provided for @foodDeliveryTime.
  ///
  /// In en, this message translates to:
  /// **'Delivery time'**
  String get foodDeliveryTime;

  /// No description provided for @foodDeliveryFee.
  ///
  /// In en, this message translates to:
  /// **'Delivery fee'**
  String get foodDeliveryFee;

  /// No description provided for @foodMenuPopular.
  ///
  /// In en, this message translates to:
  /// **'Popular'**
  String get foodMenuPopular;

  /// No description provided for @foodNoItemsInCategory.
  ///
  /// In en, this message translates to:
  /// **'No items in this category'**
  String get foodNoItemsInCategory;

  /// No description provided for @foodSearchIdleTitle.
  ///
  /// In en, this message translates to:
  /// **'Find restaurants'**
  String get foodSearchIdleTitle;

  /// No description provided for @foodSearchIdleBody.
  ///
  /// In en, this message translates to:
  /// **'Search by restaurant name or a dish on the menu'**
  String get foodSearchIdleBody;

  /// No description provided for @foodSearchFailed.
  ///
  /// In en, this message translates to:
  /// **'Search failed. Check your connection and try again.'**
  String get foodSearchFailed;

  /// No description provided for @foodSearchNoResults.
  ///
  /// In en, this message translates to:
  /// **'No restaurants for “{query}”'**
  String foodSearchNoResults(String query);

  /// No description provided for @foodSearchFieldHint.
  ///
  /// In en, this message translates to:
  /// **'Search restaurants & dishes'**
  String get foodSearchFieldHint;

  /// No description provided for @promoKicker.
  ///
  /// In en, this message translates to:
  /// **'PROMO'**
  String get promoKicker;

  /// No description provided for @categoryLoadFailed.
  ///
  /// In en, this message translates to:
  /// **'Could not load this category. Check your connection and try again.'**
  String get categoryLoadFailed;

  /// No description provided for @categoryNotFound.
  ///
  /// In en, this message translates to:
  /// **'This category isn\'t available.'**
  String get categoryNotFound;

  /// No description provided for @categoryStoresNearYou.
  ///
  /// In en, this message translates to:
  /// **'Stores near you'**
  String get categoryStoresNearYou;

  /// No description provided for @categoryPopularNow.
  ///
  /// In en, this message translates to:
  /// **'Popular right now'**
  String get categoryPopularNow;

  /// No description provided for @categorySeeAllCount.
  ///
  /// In en, this message translates to:
  /// **'See all {count}'**
  String categorySeeAllCount(int count);

  /// No description provided for @categoryEmpty.
  ///
  /// In en, this message translates to:
  /// **'Nothing in this category in your area yet.'**
  String get categoryEmpty;

  /// No description provided for @categoryStoreCount.
  ///
  /// In en, this message translates to:
  /// **'{count, plural, =1{1 store} other{{count} stores}}'**
  String categoryStoreCount(int count);

  /// No description provided for @categorySearchIn.
  ///
  /// In en, this message translates to:
  /// **'Search in {category}'**
  String categorySearchIn(String category);

  /// No description provided for @categoryAllTitle.
  ///
  /// In en, this message translates to:
  /// **'All categories'**
  String get categoryAllTitle;

  /// No description provided for @categoryBrowseCount.
  ///
  /// In en, this message translates to:
  /// **'{count, plural, =1{Browse 1 department} other{Browse {count} departments}}'**
  String categoryBrowseCount(int count);

  /// No description provided for @categoryListLoadFailed.
  ///
  /// In en, this message translates to:
  /// **'Could not load categories. Check your connection and try again.'**
  String get categoryListLoadFailed;

  /// No description provided for @categoryListEmpty.
  ///
  /// In en, this message translates to:
  /// **'No categories yet.'**
  String get categoryListEmpty;

  /// No description provided for @promoFromPrice.
  ///
  /// In en, this message translates to:
  /// **'From {price}'**
  String promoFromPrice(String price);

  /// No description provided for @promoPercentOff.
  ///
  /// In en, this message translates to:
  /// **'{percent}% off'**
  String promoPercentOff(String percent);

  /// No description provided for @promoAmountOff.
  ///
  /// In en, this message translates to:
  /// **'{amount} off'**
  String promoAmountOff(String amount);

  /// No description provided for @promoSpecialPrice.
  ///
  /// In en, this message translates to:
  /// **'Special price'**
  String get promoSpecialPrice;

  /// No description provided for @promoSpecialOffer.
  ///
  /// In en, this message translates to:
  /// **'Special offer'**
  String get promoSpecialOffer;

  /// No description provided for @promoLoadFailed.
  ///
  /// In en, this message translates to:
  /// **'Could not load this promotion. Check your connection and try again.'**
  String get promoLoadFailed;

  /// No description provided for @promoNotFound.
  ///
  /// In en, this message translates to:
  /// **'This promotion has ended or isn\'t available.'**
  String get promoNotFound;

  /// No description provided for @promoProductCount.
  ///
  /// In en, this message translates to:
  /// **'{count, plural, =0{No products} =1{1 product} other{{count} products}}'**
  String promoProductCount(int count);

  /// No description provided for @promoNoProducts.
  ///
  /// In en, this message translates to:
  /// **'No products in this promotion in your area yet.'**
  String get promoNoProducts;

  /// No description provided for @promoUseCode.
  ///
  /// In en, this message translates to:
  /// **'Use code {code}'**
  String promoUseCode(String code);

  /// No description provided for @searchMatchCount.
  ///
  /// In en, this message translates to:
  /// **'{count, plural, =0{No matches} =1{1 match} other{{count} matches}}'**
  String searchMatchCount(int count);

  /// No description provided for @searchRankedBySimilarity.
  ///
  /// In en, this message translates to:
  /// **'Ranked by similarity'**
  String get searchRankedBySimilarity;

  /// No description provided for @searchRecent.
  ///
  /// In en, this message translates to:
  /// **'Recent'**
  String get searchRecent;

  /// No description provided for @searchNoRecent.
  ///
  /// In en, this message translates to:
  /// **'No recent searches'**
  String get searchNoRecent;

  /// No description provided for @searchTrending.
  ///
  /// In en, this message translates to:
  /// **'Trending near you'**
  String get searchTrending;

  /// No description provided for @searchNoTrending.
  ///
  /// In en, this message translates to:
  /// **'No trending searches yet'**
  String get searchNoTrending;

  /// No description provided for @searchSnapCardBody.
  ///
  /// In en, this message translates to:
  /// **'Can\'t describe it? Point your camera at it.'**
  String get searchSnapCardBody;

  /// No description provided for @searchPharmacyAll.
  ///
  /// In en, this message translates to:
  /// **'All'**
  String get searchPharmacyAll;

  /// No description provided for @searchPharmacyPrescription.
  ///
  /// In en, this message translates to:
  /// **'Prescription'**
  String get searchPharmacyPrescription;

  /// No description provided for @searchPharmacyOtc.
  ///
  /// In en, this message translates to:
  /// **'Over-the-counter'**
  String get searchPharmacyOtc;

  /// No description provided for @searchPharmacyBrand.
  ///
  /// In en, this message translates to:
  /// **'Brand'**
  String get searchPharmacyBrand;

  /// No description provided for @searchFilters.
  ///
  /// In en, this message translates to:
  /// **'Filters'**
  String get searchFilters;

  /// No description provided for @searchFiltersCount.
  ///
  /// In en, this message translates to:
  /// **'Filters ({count})'**
  String searchFiltersCount(int count);

  /// No description provided for @searchSortBy.
  ///
  /// In en, this message translates to:
  /// **'Sort by'**
  String get searchSortBy;

  /// No description provided for @searchSortRelevance.
  ///
  /// In en, this message translates to:
  /// **'Best match'**
  String get searchSortRelevance;

  /// No description provided for @searchSortPrice.
  ///
  /// In en, this message translates to:
  /// **'Lowest price'**
  String get searchSortPrice;

  /// No description provided for @searchSortRating.
  ///
  /// In en, this message translates to:
  /// **'Top rated'**
  String get searchSortRating;

  /// No description provided for @searchSortNewest.
  ///
  /// In en, this message translates to:
  /// **'Newest'**
  String get searchSortNewest;

  /// No description provided for @searchItemCount.
  ///
  /// In en, this message translates to:
  /// **'{count, plural, =0{No items} =1{1 item} other{{count} items}}'**
  String searchItemCount(int count);

  /// No description provided for @searchResultCount.
  ///
  /// In en, this message translates to:
  /// **'{count, plural, =0{No results} =1{1 result} other{{count} results}}'**
  String searchResultCount(int count);

  /// No description provided for @searchShowResults.
  ///
  /// In en, this message translates to:
  /// **'{count, plural, =0{No results} =1{Show 1 result} other{Show {count} results}}'**
  String searchShowResults(int count);

  /// No description provided for @searchLoadFailed.
  ///
  /// In en, this message translates to:
  /// **'Could not load results. Check your connection and try again.'**
  String get searchLoadFailed;

  /// No description provided for @searchNoProducts.
  ///
  /// In en, this message translates to:
  /// **'No products found'**
  String get searchNoProducts;

  /// No description provided for @searchNoResultsFor.
  ///
  /// In en, this message translates to:
  /// **'No results for “{term}”'**
  String searchNoResultsFor(String term);

  /// No description provided for @searchVisualMatches.
  ///
  /// In en, this message translates to:
  /// **'Visual matches'**
  String get searchVisualMatches;

  /// No description provided for @searchHintGrocery.
  ///
  /// In en, this message translates to:
  /// **'Search grocery'**
  String get searchHintGrocery;

  /// No description provided for @searchHintProducts.
  ///
  /// In en, this message translates to:
  /// **'Search products'**
  String get searchHintProducts;

  /// No description provided for @searchRxBadge.
  ///
  /// In en, this message translates to:
  /// **'Rx'**
  String get searchRxBadge;

  /// No description provided for @searchOtcBadge.
  ///
  /// In en, this message translates to:
  /// **'OTC'**
  String get searchOtcBadge;

  /// No description provided for @searchPrice.
  ///
  /// In en, this message translates to:
  /// **'Price'**
  String get searchPrice;

  /// No description provided for @searchPriceMin.
  ///
  /// In en, this message translates to:
  /// **'Min'**
  String get searchPriceMin;

  /// No description provided for @searchPriceMax.
  ///
  /// In en, this message translates to:
  /// **'Max'**
  String get searchPriceMax;

  /// No description provided for @searchInStockOnly.
  ///
  /// In en, this message translates to:
  /// **'In stock only'**
  String get searchInStockOnly;

  /// No description provided for @searchReset.
  ///
  /// In en, this message translates to:
  /// **'Reset'**
  String get searchReset;

  /// No description provided for @cartAddMoreItems.
  ///
  /// In en, this message translates to:
  /// **'Add more items'**
  String get cartAddMoreItems;

  /// No description provided for @cartBackToCarts.
  ///
  /// In en, this message translates to:
  /// **'Back to your carts'**
  String get cartBackToCarts;

  /// No description provided for @cartCheckout.
  ///
  /// In en, this message translates to:
  /// **'Checkout'**
  String get cartCheckout;

  /// No description provided for @cartDeliveryIn.
  ///
  /// In en, this message translates to:
  /// **'Delivery in {eta}'**
  String cartDeliveryIn(String eta);

  /// No description provided for @cartEmptyBody.
  ///
  /// In en, this message translates to:
  /// **'Add items from grocery, a restaurant, or a shop to get started.'**
  String get cartEmptyBody;

  /// No description provided for @cartEmptyTitle.
  ///
  /// In en, this message translates to:
  /// **'Your carts are empty'**
  String get cartEmptyTitle;

  /// No description provided for @cartFeesAtCheckout.
  ///
  /// In en, this message translates to:
  /// **'Delivery, service fee, tip and promo codes are calculated at checkout.'**
  String get cartFeesAtCheckout;

  /// No description provided for @cartGoToCheckout.
  ///
  /// In en, this message translates to:
  /// **'{count, plural, =1{1 item} other{{count} items}} · Checkout · {subtotal}'**
  String cartGoToCheckout(int count, String subtotal);

  /// No description provided for @cartItemsSubtotal.
  ///
  /// In en, this message translates to:
  /// **'{count, plural, =1{1 item} other{{count} items}} · {subtotal}'**
  String cartItemsSubtotal(int count, String subtotal);

  /// No description provided for @cartKindGrocery.
  ///
  /// In en, this message translates to:
  /// **'Grocery'**
  String get cartKindGrocery;

  /// No description provided for @cartKindRestaurant.
  ///
  /// In en, this message translates to:
  /// **'Restaurant'**
  String get cartKindRestaurant;

  /// No description provided for @cartKindShop.
  ///
  /// In en, this message translates to:
  /// **'Shop'**
  String get cartKindShop;

  /// No description provided for @cartQtyTimes.
  ///
  /// In en, this message translates to:
  /// **'{qty}×'**
  String cartQtyTimes(int qty);

  /// No description provided for @cartStartShopping.
  ///
  /// In en, this message translates to:
  /// **'Start shopping'**
  String get cartStartShopping;

  /// No description provided for @cartThisCartEmpty.
  ///
  /// In en, this message translates to:
  /// **'This cart is empty'**
  String get cartThisCartEmpty;

  /// No description provided for @cartYourCarts.
  ///
  /// In en, this message translates to:
  /// **'Your carts'**
  String get cartYourCarts;

  /// No description provided for @checkoutAddMore.
  ///
  /// In en, this message translates to:
  /// **'Add more'**
  String get checkoutAddMore;

  /// No description provided for @checkoutAddressLoadError.
  ///
  /// In en, this message translates to:
  /// **'Could not load your saved addresses.'**
  String get checkoutAddressLoadError;

  /// No description provided for @checkoutBasketEmpty.
  ///
  /// In en, this message translates to:
  /// **'This basket is empty.'**
  String get checkoutBasketEmpty;

  /// No description provided for @checkoutCalculating.
  ///
  /// In en, this message translates to:
  /// **'Calculating your total…'**
  String get checkoutCalculating;

  /// No description provided for @checkoutChange.
  ///
  /// In en, this message translates to:
  /// **'Change'**
  String get checkoutChange;

  /// No description provided for @checkoutCustomTipInvalid.
  ///
  /// In en, this message translates to:
  /// **'Enter a valid amount.'**
  String get checkoutCustomTipInvalid;

  /// No description provided for @checkoutCustomTipMax.
  ///
  /// In en, this message translates to:
  /// **'Tips can be at most {amount}.'**
  String checkoutCustomTipMax(String amount);

  /// No description provided for @checkoutCustomTipSet.
  ///
  /// In en, this message translates to:
  /// **'Set tip'**
  String get checkoutCustomTipSet;

  /// No description provided for @checkoutCustomTipTitle.
  ///
  /// In en, this message translates to:
  /// **'Custom tip'**
  String get checkoutCustomTipTitle;

  /// No description provided for @checkoutDeliverTo.
  ///
  /// In en, this message translates to:
  /// **'Deliver to'**
  String get checkoutDeliverTo;

  /// No description provided for @checkoutDeliveryFee.
  ///
  /// In en, this message translates to:
  /// **'Delivery fee'**
  String get checkoutDeliveryFee;

  /// No description provided for @checkoutDiscount.
  ///
  /// In en, this message translates to:
  /// **'Discount'**
  String get checkoutDiscount;

  /// No description provided for @checkoutErrorLoadMethodsOffline.
  ///
  /// In en, this message translates to:
  /// **'Could not load payment methods. Check your connection.'**
  String get checkoutErrorLoadMethodsOffline;

  /// No description provided for @checkoutEta.
  ///
  /// In en, this message translates to:
  /// **'Estimated delivery in about {minutes} min'**
  String checkoutEta(int minutes);

  /// No description provided for @checkoutNoAddress.
  ///
  /// In en, this message translates to:
  /// **'No delivery address yet. Tap Change to add one.'**
  String get checkoutNoAddress;

  /// No description provided for @checkoutOrderUnpaidTitle.
  ///
  /// In en, this message translates to:
  /// **'Order saved — not paid'**
  String get checkoutOrderUnpaidTitle;

  /// No description provided for @checkoutPayment.
  ///
  /// In en, this message translates to:
  /// **'Payment'**
  String get checkoutPayment;

  /// No description provided for @checkoutPaymentProcessing.
  ///
  /// In en, this message translates to:
  /// **'Your payment for order {orderNumber} is still processing. We will update the order once it clears.'**
  String checkoutPaymentProcessing(String orderNumber);

  /// No description provided for @checkoutPlaceFailed.
  ///
  /// In en, this message translates to:
  /// **'Could not place your order.'**
  String get checkoutPlaceFailed;

  /// No description provided for @checkoutPlaceOrder.
  ///
  /// In en, this message translates to:
  /// **'Place order'**
  String get checkoutPlaceOrder;

  /// No description provided for @checkoutPlaceOrderTotal.
  ///
  /// In en, this message translates to:
  /// **'Place order · {total}'**
  String checkoutPlaceOrderTotal(String total);

  /// No description provided for @checkoutPromoApplied.
  ///
  /// In en, this message translates to:
  /// **'{code} applied'**
  String checkoutPromoApplied(String code);

  /// No description provided for @checkoutPromoDiscount.
  ///
  /// In en, this message translates to:
  /// **'Promo ({code})'**
  String checkoutPromoDiscount(String code);

  /// No description provided for @checkoutPromoHint.
  ///
  /// In en, this message translates to:
  /// **'Enter promo code'**
  String get checkoutPromoHint;

  /// No description provided for @checkoutPromoInvalid.
  ///
  /// In en, this message translates to:
  /// **'This promo code is not valid for this order.'**
  String get checkoutPromoInvalid;

  /// No description provided for @checkoutPromoTitle.
  ///
  /// In en, this message translates to:
  /// **'Promo code'**
  String get checkoutPromoTitle;

  /// No description provided for @checkoutQuoteNetworkError.
  ///
  /// In en, this message translates to:
  /// **'Could not calculate your total. Check your connection and try again.'**
  String get checkoutQuoteNetworkError;

  /// No description provided for @checkoutRiderTip.
  ///
  /// In en, this message translates to:
  /// **'Rider tip'**
  String get checkoutRiderTip;

  /// No description provided for @checkoutRxRequired.
  ///
  /// In en, this message translates to:
  /// **'One or more items need an approved prescription. Tap to upload one.'**
  String get checkoutRxRequired;

  /// No description provided for @checkoutServiceFee.
  ///
  /// In en, this message translates to:
  /// **'Service fee'**
  String get checkoutServiceFee;

  /// No description provided for @checkoutSetDeliveryLocation.
  ///
  /// In en, this message translates to:
  /// **'Set delivery location'**
  String get checkoutSetDeliveryLocation;

  /// No description provided for @checkoutSingleStoreNote.
  ///
  /// In en, this message translates to:
  /// **'Single-store checkout — one delivery from your cart.'**
  String get checkoutSingleStoreNote;

  /// No description provided for @checkoutTipOther.
  ///
  /// In en, this message translates to:
  /// **'Other'**
  String get checkoutTipOther;

  /// No description provided for @checkoutTipYourRider.
  ///
  /// In en, this message translates to:
  /// **'Tip your rider'**
  String get checkoutTipYourRider;

  /// No description provided for @checkoutTitle.
  ///
  /// In en, this message translates to:
  /// **'Checkout'**
  String get checkoutTitle;

  /// No description provided for @checkoutYourOrder.
  ///
  /// In en, this message translates to:
  /// **'Your order'**
  String get checkoutYourOrder;

  /// No description provided for @consultBookTitle.
  ///
  /// In en, this message translates to:
  /// **'Book consultation'**
  String get consultBookTitle;

  /// No description provided for @consultBookingFailed.
  ///
  /// In en, this message translates to:
  /// **'Could not book the consultation. Please try again.'**
  String get consultBookingFailed;

  /// No description provided for @consultButton.
  ///
  /// In en, this message translates to:
  /// **'Consult · {fee}'**
  String consultButton(String fee);

  /// No description provided for @consultChatOnlyNote.
  ///
  /// In en, this message translates to:
  /// **'Video calling is coming soon — this consultation takes place over chat.'**
  String get consultChatOnlyNote;

  /// No description provided for @consultMethodsError.
  ///
  /// In en, this message translates to:
  /// **'Could not load payment methods.'**
  String get consultMethodsError;

  /// No description provided for @consultRetryPayment.
  ///
  /// In en, this message translates to:
  /// **'Retry payment · {fee}'**
  String consultRetryPayment(String fee);

  /// No description provided for @consultUnpaidSaved.
  ///
  /// In en, this message translates to:
  /// **'Your consultation is booked but not paid yet — tap Retry payment to pay for it.'**
  String get consultUnpaidSaved;

  /// No description provided for @doctorAvailableNow.
  ///
  /// In en, this message translates to:
  /// **'Available now'**
  String get doctorAvailableNow;

  /// No description provided for @doctorBook.
  ///
  /// In en, this message translates to:
  /// **'Book'**
  String get doctorBook;

  /// No description provided for @doctorConsult.
  ///
  /// In en, this message translates to:
  /// **'Consult'**
  String get doctorConsult;

  /// No description provided for @doctorEmpty.
  ///
  /// In en, this message translates to:
  /// **'No doctors available for this specialty right now.'**
  String get doctorEmpty;

  /// No description provided for @doctorEmptyOnline.
  ///
  /// In en, this message translates to:
  /// **'No doctors are online for this specialty right now.'**
  String get doctorEmptyOnline;

  /// No description provided for @doctorFeePrefix.
  ///
  /// In en, this message translates to:
  /// **'Fee'**
  String get doctorFeePrefix;

  /// No description provided for @doctorHeroFrom.
  ///
  /// In en, this message translates to:
  /// **'from {fee} per consultation'**
  String doctorHeroFrom(String fee);

  /// No description provided for @doctorHeroOnline.
  ///
  /// In en, this message translates to:
  /// **'{count} online now'**
  String doctorHeroOnline(int count);

  /// No description provided for @doctorHeroTitle.
  ///
  /// In en, this message translates to:
  /// **'Talk to a doctor'**
  String get doctorHeroTitle;

  /// No description provided for @doctorHeroVerified.
  ///
  /// In en, this message translates to:
  /// **'Verified doctors'**
  String get doctorHeroVerified;

  /// No description provided for @doctorListSubtitle.
  ///
  /// In en, this message translates to:
  /// **'Chat consultations with verified doctors'**
  String get doctorListSubtitle;

  /// No description provided for @doctorListTitle.
  ///
  /// In en, this message translates to:
  /// **'Consult a doctor'**
  String get doctorListTitle;

  /// No description provided for @doctorLoadError.
  ///
  /// In en, this message translates to:
  /// **'Could not load doctors. Check your connection and try again.'**
  String get doctorLoadError;

  /// No description provided for @doctorNextPrefix.
  ///
  /// In en, this message translates to:
  /// **'Next:'**
  String get doctorNextPrefix;

  /// No description provided for @doctorOnlineNow.
  ///
  /// In en, this message translates to:
  /// **'Online now'**
  String get doctorOnlineNow;

  /// No description provided for @doctorSpecialtyChild.
  ///
  /// In en, this message translates to:
  /// **'Child'**
  String get doctorSpecialtyChild;

  /// No description provided for @doctorSpecialtyDental.
  ///
  /// In en, this message translates to:
  /// **'Dental'**
  String get doctorSpecialtyDental;

  /// No description provided for @doctorSpecialtyGeneral.
  ///
  /// In en, this message translates to:
  /// **'General'**
  String get doctorSpecialtyGeneral;

  /// No description provided for @doctorSpecialtyMental.
  ///
  /// In en, this message translates to:
  /// **'Mental health'**
  String get doctorSpecialtyMental;

  /// No description provided for @doctorSpecialtySkinHair.
  ///
  /// In en, this message translates to:
  /// **'Skin & hair'**
  String get doctorSpecialtySkinHair;

  /// No description provided for @doctorSpecialtyWomens.
  ///
  /// In en, this message translates to:
  /// **'Women\'s health'**
  String get doctorSpecialtyWomens;

  /// No description provided for @doctorUnavailable.
  ///
  /// In en, this message translates to:
  /// **'Unavailable'**
  String get doctorUnavailable;

  /// No description provided for @doctorVerifiedNote.
  ///
  /// In en, this message translates to:
  /// **'All doctors are verified. Get a digital prescription you can fill in the app.'**
  String get doctorVerifiedNote;

  /// No description provided for @doctorYearsExp.
  ///
  /// In en, this message translates to:
  /// **'{years, plural, =1{1 yr exp} other{{years} yrs exp}}'**
  String doctorYearsExp(int years);

  /// No description provided for @labAddAddress.
  ///
  /// In en, this message translates to:
  /// **'Add address'**
  String get labAddAddress;

  /// No description provided for @labAdded.
  ///
  /// In en, this message translates to:
  /// **'Added'**
  String get labAdded;

  /// No description provided for @labAvailableSlots.
  ///
  /// In en, this message translates to:
  /// **'Available slots'**
  String get labAvailableSlots;

  /// No description provided for @labBookFailed.
  ///
  /// In en, this message translates to:
  /// **'Could not book your slot. Please try again.'**
  String get labBookFailed;

  /// No description provided for @labBooked.
  ///
  /// In en, this message translates to:
  /// **'Lab test booked. A phlebotomist will visit at your chosen slot.'**
  String get labBooked;

  /// No description provided for @labCatalogSubtitle.
  ///
  /// In en, this message translates to:
  /// **'Home sample collection'**
  String get labCatalogSubtitle;

  /// No description provided for @labCatalogTitle.
  ///
  /// In en, this message translates to:
  /// **'Book a lab test'**
  String get labCatalogTitle;

  /// No description provided for @labChooseSlotCount.
  ///
  /// In en, this message translates to:
  /// **'{count, plural, =1{Choose a slot · 1 test} other{Choose a slot · {count} tests}}'**
  String labChooseSlotCount(int count);

  /// No description provided for @labCollectionAddress.
  ///
  /// In en, this message translates to:
  /// **'Collection address'**
  String get labCollectionAddress;

  /// No description provided for @labEmptyCatalog.
  ///
  /// In en, this message translates to:
  /// **'No lab tests are available right now.'**
  String get labEmptyCatalog;

  /// No description provided for @labHomeCollectionBody.
  ///
  /// In en, this message translates to:
  /// **'A phlebotomist visits you at the slot you choose.'**
  String get labHomeCollectionBody;

  /// No description provided for @labHomeCollectionTitle.
  ///
  /// In en, this message translates to:
  /// **'Free home sample collection'**
  String get labHomeCollectionTitle;

  /// No description provided for @labIndividualTests.
  ///
  /// In en, this message translates to:
  /// **'Individual tests'**
  String get labIndividualTests;

  /// No description provided for @labLoadError.
  ///
  /// In en, this message translates to:
  /// **'Could not load lab tests. Check your connection and try again.'**
  String get labLoadError;

  /// No description provided for @labNoAddresses.
  ///
  /// In en, this message translates to:
  /// **'No saved addresses yet.'**
  String get labNoAddresses;

  /// No description provided for @labNoFasting.
  ///
  /// In en, this message translates to:
  /// **'No fasting'**
  String get labNoFasting;

  /// No description provided for @labNoResults.
  ///
  /// In en, this message translates to:
  /// **'No tests match \"{query}\".'**
  String labNoResults(String query);

  /// No description provided for @labParameters.
  ///
  /// In en, this message translates to:
  /// **'{count, plural, =1{1 parameter} other{{count} parameters}}'**
  String labParameters(int count);

  /// No description provided for @labPopularPackages.
  ///
  /// In en, this message translates to:
  /// **'Popular packages'**
  String get labPopularPackages;

  /// No description provided for @labReportIn.
  ///
  /// In en, this message translates to:
  /// **'Report {time}'**
  String labReportIn(String time);

  /// No description provided for @labSearchHint.
  ///
  /// In en, this message translates to:
  /// **'Search tests, e.g. CBC, thyroid…'**
  String get labSearchHint;

  /// No description provided for @labSlotLabel.
  ///
  /// In en, this message translates to:
  /// **'{day} · {time}'**
  String labSlotLabel(String day, String time);

  /// No description provided for @labSlotPassed.
  ///
  /// In en, this message translates to:
  /// **'That slot has passed. Please pick another one.'**
  String get labSlotPassed;

  /// No description provided for @labSlotTitle.
  ///
  /// In en, this message translates to:
  /// **'Choose a slot'**
  String get labSlotTitle;

  /// No description provided for @labStepLoadError.
  ///
  /// In en, this message translates to:
  /// **'Could not load your addresses and payment methods.'**
  String get labStepLoadError;

  /// No description provided for @patientAddFailed.
  ///
  /// In en, this message translates to:
  /// **'Could not add this person. Please try again.'**
  String get patientAddFailed;

  /// No description provided for @patientAddMember.
  ///
  /// In en, this message translates to:
  /// **'Add member'**
  String get patientAddMember;

  /// No description provided for @patientAddTitle.
  ///
  /// In en, this message translates to:
  /// **'Add family member'**
  String get patientAddTitle;

  /// No description provided for @patientMyself.
  ///
  /// In en, this message translates to:
  /// **'Myself'**
  String get patientMyself;

  /// No description provided for @patientName.
  ///
  /// In en, this message translates to:
  /// **'Name'**
  String get patientName;

  /// No description provided for @patientNameHint.
  ///
  /// In en, this message translates to:
  /// **'Full name'**
  String get patientNameHint;

  /// No description provided for @patientRelation.
  ///
  /// In en, this message translates to:
  /// **'Relation'**
  String get patientRelation;

  /// No description provided for @patientRelationChild.
  ///
  /// In en, this message translates to:
  /// **'Child'**
  String get patientRelationChild;

  /// No description provided for @patientRelationOther.
  ///
  /// In en, this message translates to:
  /// **'Other'**
  String get patientRelationOther;

  /// No description provided for @patientRelationParent.
  ///
  /// In en, this message translates to:
  /// **'Parent'**
  String get patientRelationParent;

  /// No description provided for @patientRelationSpouse.
  ///
  /// In en, this message translates to:
  /// **'Spouse'**
  String get patientRelationSpouse;

  /// No description provided for @patientWhoFor.
  ///
  /// In en, this message translates to:
  /// **'Who is this for?'**
  String get patientWhoFor;

  /// No description provided for @payRefunded.
  ///
  /// In en, this message translates to:
  /// **'This payment was refunded.'**
  String get payRefunded;

  /// No description provided for @payStillProcessing.
  ///
  /// In en, this message translates to:
  /// **'Your payment is still processing.'**
  String get payStillProcessing;

  /// No description provided for @payWith.
  ///
  /// In en, this message translates to:
  /// **'Pay with'**
  String get payWith;

  /// No description provided for @rxApproveAndPay.
  ///
  /// In en, this message translates to:
  /// **'Approve & pay'**
  String get rxApproveAndPay;

  /// No description provided for @rxDropzoneBody.
  ///
  /// In en, this message translates to:
  /// **'Clear photo or PDF · JPG, PNG · up to 10 MB'**
  String get rxDropzoneBody;

  /// No description provided for @rxExpiredBody.
  ///
  /// In en, this message translates to:
  /// **'Upload a new prescription to order again.'**
  String get rxExpiredBody;

  /// No description provided for @rxExpiredTitle.
  ///
  /// In en, this message translates to:
  /// **'This prescription has expired'**
  String get rxExpiredTitle;

  /// No description provided for @rxFiles.
  ///
  /// In en, this message translates to:
  /// **'Files'**
  String get rxFiles;

  /// No description provided for @rxFilesAdded.
  ///
  /// In en, this message translates to:
  /// **'{count, plural, =1{1 file added} other{{count} files added}}'**
  String rxFilesAdded(int count);

  /// No description provided for @rxFilesCount.
  ///
  /// In en, this message translates to:
  /// **'{count, plural, =1{1 file} other{{count} files}}'**
  String rxFilesCount(int count);

  /// No description provided for @rxForPatient.
  ///
  /// In en, this message translates to:
  /// **'For {name}'**
  String rxForPatient(String name);

  /// No description provided for @rxGallery.
  ///
  /// In en, this message translates to:
  /// **'Gallery'**
  String get rxGallery;

  /// No description provided for @rxHow1Body.
  ///
  /// In en, this message translates to:
  /// **'Snap a photo or attach a file from your doctor.'**
  String get rxHow1Body;

  /// No description provided for @rxHow2Body.
  ///
  /// In en, this message translates to:
  /// **'A licensed pharmacist checks the dosage and confirms the price.'**
  String get rxHow2Body;

  /// No description provided for @rxHow2Title.
  ///
  /// In en, this message translates to:
  /// **'Pharmacist reviews it'**
  String get rxHow2Title;

  /// No description provided for @rxHow3Body.
  ///
  /// In en, this message translates to:
  /// **'We send you the quote — you approve it before we prepare your order.'**
  String get rxHow3Body;

  /// No description provided for @rxHow4Body.
  ///
  /// In en, this message translates to:
  /// **'Discreet delivery to your address.'**
  String get rxHow4Body;

  /// No description provided for @rxHow4Title.
  ///
  /// In en, this message translates to:
  /// **'Delivered to your door'**
  String get rxHow4Title;

  /// No description provided for @rxHowItWorks.
  ///
  /// In en, this message translates to:
  /// **'How it works'**
  String get rxHowItWorks;

  /// No description provided for @rxListEmptyBody.
  ///
  /// In en, this message translates to:
  /// **'Upload a prescription and a pharmacist will review it and send you a quote.'**
  String get rxListEmptyBody;

  /// No description provided for @rxListEmptyTitle.
  ///
  /// In en, this message translates to:
  /// **'No prescriptions yet'**
  String get rxListEmptyTitle;

  /// No description provided for @rxListItemTitle.
  ///
  /// In en, this message translates to:
  /// **'Prescription #{id}'**
  String rxListItemTitle(String id);

  /// No description provided for @rxListTitle.
  ///
  /// In en, this message translates to:
  /// **'My prescriptions'**
  String get rxListTitle;

  /// No description provided for @rxLoadError.
  ///
  /// In en, this message translates to:
  /// **'Could not load your prescriptions. Check your connection and try again.'**
  String get rxLoadError;

  /// No description provided for @rxPayStartFailed.
  ///
  /// In en, this message translates to:
  /// **'Could not start payment. Please try again.'**
  String get rxPayStartFailed;

  /// No description provided for @rxPaymentConfirmed.
  ///
  /// In en, this message translates to:
  /// **'Payment confirmed. Your pharmacy order is on its way.'**
  String get rxPaymentConfirmed;

  /// No description provided for @rxPharmacistQuote.
  ///
  /// In en, this message translates to:
  /// **'Pharmacist quote'**
  String get rxPharmacistQuote;

  /// No description provided for @rxPrivacyNote.
  ///
  /// In en, this message translates to:
  /// **'Your prescription is private. Only the assigned pharmacist can view it.'**
  String get rxPrivacyNote;

  /// No description provided for @rxQuoteAmount.
  ///
  /// In en, this message translates to:
  /// **'Quote: {amount}'**
  String rxQuoteAmount(String amount);

  /// No description provided for @rxRejectedTitle.
  ///
  /// In en, this message translates to:
  /// **'Could not be fulfilled'**
  String get rxRejectedTitle;

  /// No description provided for @rxSendToPharmacist.
  ///
  /// In en, this message translates to:
  /// **'Send to pharmacist'**
  String get rxSendToPharmacist;

  /// No description provided for @rxStatusApproved.
  ///
  /// In en, this message translates to:
  /// **'Confirmed'**
  String get rxStatusApproved;

  /// No description provided for @rxStatusExpired.
  ///
  /// In en, this message translates to:
  /// **'Expired'**
  String get rxStatusExpired;

  /// No description provided for @rxStatusLoadError.
  ///
  /// In en, this message translates to:
  /// **'Could not load this prescription.'**
  String get rxStatusLoadError;

  /// No description provided for @rxStatusQuoted.
  ///
  /// In en, this message translates to:
  /// **'Quote ready'**
  String get rxStatusQuoted;

  /// No description provided for @rxStatusRejected.
  ///
  /// In en, this message translates to:
  /// **'Rejected'**
  String get rxStatusRejected;

  /// No description provided for @rxStatusSubmitted.
  ///
  /// In en, this message translates to:
  /// **'Submitted'**
  String get rxStatusSubmitted;

  /// No description provided for @rxStatusTitle.
  ///
  /// In en, this message translates to:
  /// **'Prescription status'**
  String get rxStatusTitle;

  /// No description provided for @rxStatusUnderReview.
  ///
  /// In en, this message translates to:
  /// **'Pharmacist reviewing'**
  String get rxStatusUnderReview;

  /// No description provided for @rxStepApprovedBody.
  ///
  /// In en, this message translates to:
  /// **'Preparing your order for delivery.'**
  String get rxStepApprovedBody;

  /// No description provided for @rxStepQuotedBody.
  ///
  /// In en, this message translates to:
  /// **'Approve and pay to confirm your order.'**
  String get rxStepQuotedBody;

  /// No description provided for @rxStepReviewBody.
  ///
  /// In en, this message translates to:
  /// **'Checking the dosage and availability.'**
  String get rxStepReviewBody;

  /// No description provided for @rxStepSubmittedBody.
  ///
  /// In en, this message translates to:
  /// **'A pharmacist will review it shortly.'**
  String get rxStepSubmittedBody;

  /// No description provided for @rxSubmitFailed.
  ///
  /// In en, this message translates to:
  /// **'Could not send your prescription. Please try again.'**
  String get rxSubmitFailed;

  /// No description provided for @rxTakePhoto.
  ///
  /// In en, this message translates to:
  /// **'Take photo'**
  String get rxTakePhoto;

  /// No description provided for @rxUploadCta.
  ///
  /// In en, this message translates to:
  /// **'Upload a prescription'**
  String get rxUploadCta;

  /// No description provided for @rxUploadSubtitle.
  ///
  /// In en, this message translates to:
  /// **'Reviewed by a licensed pharmacist'**
  String get rxUploadSubtitle;

  /// No description provided for @rxUploadTitle.
  ///
  /// In en, this message translates to:
  /// **'Order with prescription'**
  String get rxUploadTitle;

  /// No description provided for @rxUploadYourRx.
  ///
  /// In en, this message translates to:
  /// **'Upload your prescription'**
  String get rxUploadYourRx;

  /// No description provided for @rxViewMyOrders.
  ///
  /// In en, this message translates to:
  /// **'View my orders'**
  String get rxViewMyOrders;

  /// No description provided for @rxViewOrder.
  ///
  /// In en, this message translates to:
  /// **'View order'**
  String get rxViewOrder;

  /// No description provided for @labConfirmBooking.
  ///
  /// In en, this message translates to:
  /// **'Confirm booking · {total}'**
  String labConfirmBooking(String total);

  /// No description provided for @trackingUnpaidTitle.
  ///
  /// In en, this message translates to:
  /// **'Payment not completed'**
  String get trackingUnpaidTitle;

  /// No description provided for @trackingUnpaidBody.
  ///
  /// In en, this message translates to:
  /// **'Your order is saved but hasn\'t been paid yet.'**
  String get trackingUnpaidBody;

  /// No description provided for @trackingPayNow.
  ///
  /// In en, this message translates to:
  /// **'Pay now'**
  String get trackingPayNow;

  /// No description provided for @trackingPaymentReceived.
  ///
  /// In en, this message translates to:
  /// **'Payment received.'**
  String get trackingPaymentReceived;

  /// No description provided for @trackingChooseMethod.
  ///
  /// In en, this message translates to:
  /// **'Choose a payment method'**
  String get trackingChooseMethod;

  /// No description provided for @homeSetDeliveryLocation.
  ///
  /// In en, this message translates to:
  /// **'Set delivery location'**
  String get homeSetDeliveryLocation;

  /// No description provided for @homeDeliverTo.
  ///
  /// In en, this message translates to:
  /// **'Deliver to'**
  String get homeDeliverTo;

  /// No description provided for @homeNotifications.
  ///
  /// In en, this message translates to:
  /// **'Notifications'**
  String get homeNotifications;

  /// No description provided for @homeSearchEverything.
  ///
  /// In en, this message translates to:
  /// **'Search everything'**
  String get homeSearchEverything;

  /// No description provided for @homeSnapToShop.
  ///
  /// In en, this message translates to:
  /// **'Snap to shop'**
  String get homeSnapToShop;

  /// No description provided for @homeWhatDoYouNeed.
  ///
  /// In en, this message translates to:
  /// **'What do you need?'**
  String get homeWhatDoYouNeed;

  /// No description provided for @homePopularNearYou.
  ///
  /// In en, this message translates to:
  /// **'Popular near you'**
  String get homePopularNearYou;

  /// No description provided for @homeOrderAgain.
  ///
  /// In en, this message translates to:
  /// **'Order again'**
  String get homeOrderAgain;

  /// No description provided for @homeMyOrders.
  ///
  /// In en, this message translates to:
  /// **'My orders'**
  String get homeMyOrders;

  /// No description provided for @homeDeliveryFeeAmount.
  ///
  /// In en, this message translates to:
  /// **'{amount} delivery'**
  String homeDeliveryFeeAmount(String amount);

  /// No description provided for @homeLoadFailedTitle.
  ///
  /// In en, this message translates to:
  /// **'We couldn\'t load your feed'**
  String get homeLoadFailedTitle;

  /// No description provided for @homeLoadFailedBody.
  ///
  /// In en, this message translates to:
  /// **'Check your internet connection and try again.'**
  String get homeLoadFailedBody;

  /// No description provided for @homeEmptyNoLocationTitle.
  ///
  /// In en, this message translates to:
  /// **'Set your delivery location'**
  String get homeEmptyNoLocationTitle;

  /// No description provided for @homeEmptyNoLocationBody.
  ///
  /// In en, this message translates to:
  /// **'Tell us where you are and we\'ll show stores and products that can reach you.'**
  String get homeEmptyNoLocationBody;

  /// No description provided for @homeEmptyNoStoresTitle.
  ///
  /// In en, this message translates to:
  /// **'No stores nearby'**
  String get homeEmptyNoStoresTitle;

  /// No description provided for @homeEmptyNoStoresBody.
  ///
  /// In en, this message translates to:
  /// **'Nothing is delivering to this area right now. Check back soon or try another address.'**
  String get homeEmptyNoStoresBody;

  /// No description provided for @homeEmptyChooseLocation.
  ///
  /// In en, this message translates to:
  /// **'Choose location'**
  String get homeEmptyChooseLocation;

  /// No description provided for @homeChangeLocation.
  ///
  /// In en, this message translates to:
  /// **'Change delivery location'**
  String get homeChangeLocation;

  /// No description provided for @homeThisAddress.
  ///
  /// In en, this message translates to:
  /// **'this address'**
  String get homeThisAddress;

  /// No description provided for @homeNoCoverageTitle.
  ///
  /// In en, this message translates to:
  /// **'We don\'t deliver here yet'**
  String get homeNoCoverageTitle;

  /// No description provided for @homeNoCoverageBody.
  ///
  /// In en, this message translates to:
  /// **'We don\'t deliver to {location} yet. Choose an address in an area we serve.'**
  String homeNoCoverageBody(String location);

  /// No description provided for @homeNoCoverageBodyBrand.
  ///
  /// In en, this message translates to:
  /// **'{app} doesn\'t deliver to {location} yet. Choose an address in an area we serve.'**
  String homeNoCoverageBodyBrand(String app, String location);

  /// No description provided for @homeModuleGrocery.
  ///
  /// In en, this message translates to:
  /// **'Grocery'**
  String get homeModuleGrocery;

  /// No description provided for @homeModulePharmacy.
  ///
  /// In en, this message translates to:
  /// **'Pharmacy'**
  String get homeModulePharmacy;

  /// No description provided for @homeModuleShops.
  ///
  /// In en, this message translates to:
  /// **'Shops'**
  String get homeModuleShops;

  /// No description provided for @homeModuleParcel.
  ///
  /// In en, this message translates to:
  /// **'Send a parcel'**
  String get homeModuleParcel;

  /// No description provided for @homeModuleFoodSubtitle.
  ///
  /// In en, this message translates to:
  /// **'Restaurants near you'**
  String get homeModuleFoodSubtitle;

  /// No description provided for @homeModuleGrocerySubtitle.
  ///
  /// In en, this message translates to:
  /// **'Fresh & daily needs'**
  String get homeModuleGrocerySubtitle;

  /// No description provided for @homeModulePharmacySubtitle.
  ///
  /// In en, this message translates to:
  /// **'Meds & wellness'**
  String get homeModulePharmacySubtitle;

  /// No description provided for @homeModuleShopsSubtitle.
  ///
  /// In en, this message translates to:
  /// **'Everything else'**
  String get homeModuleShopsSubtitle;

  /// No description provided for @homeModuleParcelSubtitle.
  ///
  /// In en, this message translates to:
  /// **'Courier a package across town'**
  String get homeModuleParcelSubtitle;

  /// No description provided for @homeComingSoon.
  ///
  /// In en, this message translates to:
  /// **'Coming soon'**
  String get homeComingSoon;

  /// No description provided for @homeModuleComingSoonBody.
  ///
  /// In en, this message translates to:
  /// **'This service isn\'t available in your area yet.'**
  String get homeModuleComingSoonBody;

  /// No description provided for @homeModuleOnTheWay.
  ///
  /// In en, this message translates to:
  /// **'{module} is on the way'**
  String homeModuleOnTheWay(String module);

  /// No description provided for @homeAddressNeedsPin.
  ///
  /// In en, this message translates to:
  /// **'This address needs a map location. Please add it again.'**
  String get homeAddressNeedsPin;

  /// No description provided for @homeNoSavedAddresses.
  ///
  /// In en, this message translates to:
  /// **'No saved addresses yet. Add one to get started.'**
  String get homeNoSavedAddresses;

  /// No description provided for @homeAddNewAddress.
  ///
  /// In en, this message translates to:
  /// **'Add new address'**
  String get homeAddNewAddress;

  /// No description provided for @homeAddressDefault.
  ///
  /// In en, this message translates to:
  /// **'Default'**
  String get homeAddressDefault;

  /// No description provided for @homeAddressActive.
  ///
  /// In en, this message translates to:
  /// **'Active'**
  String get homeAddressActive;

  /// No description provided for @homeCartOutOfZoneTitle.
  ///
  /// In en, this message translates to:
  /// **'Some baskets can\'t be delivered here'**
  String get homeCartOutOfZoneTitle;

  /// No description provided for @homeCartOutOfZoneBody.
  ///
  /// In en, this message translates to:
  /// **'{stores} doesn\'t deliver to your new address. Remove these items from your cart?'**
  String homeCartOutOfZoneBody(String stores);

  /// No description provided for @homeCartOutOfZoneKeep.
  ///
  /// In en, this message translates to:
  /// **'Keep for now'**
  String get homeCartOutOfZoneKeep;

  /// No description provided for @homeCartOutOfZoneRemove.
  ///
  /// In en, this message translates to:
  /// **'Remove'**
  String get homeCartOutOfZoneRemove;

  /// No description provided for @grocerySearchHint.
  ///
  /// In en, this message translates to:
  /// **'Search groceries'**
  String get grocerySearchHint;

  /// No description provided for @grocerySearchProducts.
  ///
  /// In en, this message translates to:
  /// **'Search products'**
  String get grocerySearchProducts;

  /// No description provided for @groceryStoreName.
  ///
  /// In en, this message translates to:
  /// **'{app} Grocery'**
  String groceryStoreName(String app);

  /// No description provided for @groceryDeliveryIn.
  ///
  /// In en, this message translates to:
  /// **'Delivery in {eta}'**
  String groceryDeliveryIn(String eta);

  /// No description provided for @groceryChange.
  ///
  /// In en, this message translates to:
  /// **'Change'**
  String get groceryChange;

  /// No description provided for @groceryShopByCategory.
  ///
  /// In en, this message translates to:
  /// **'Shop by category'**
  String get groceryShopByCategory;

  /// No description provided for @groceryHighlightsTitle.
  ///
  /// In en, this message translates to:
  /// **'Highlights of the week'**
  String get groceryHighlightsTitle;

  /// No description provided for @groceryBrandAisleTitle.
  ///
  /// In en, this message translates to:
  /// **'Fresh picks'**
  String get groceryBrandAisleTitle;

  /// No description provided for @groceryBestSellers.
  ///
  /// In en, this message translates to:
  /// **'Best sellers near you'**
  String get groceryBestSellers;

  /// No description provided for @groceryFreeDeliveryUnlocked.
  ///
  /// In en, this message translates to:
  /// **'You\'ve got free delivery'**
  String get groceryFreeDeliveryUnlocked;

  /// No description provided for @groceryAddForFreeDelivery.
  ///
  /// In en, this message translates to:
  /// **'Add {amount} for free delivery'**
  String groceryAddForFreeDelivery(String amount);

  /// No description provided for @groceryItemCount.
  ///
  /// In en, this message translates to:
  /// **'{count, plural, =1{1 item} other{{count} items}}'**
  String groceryItemCount(int count);

  /// No description provided for @groceryAisleEmpty.
  ///
  /// In en, this message translates to:
  /// **'No products in this aisle yet.'**
  String get groceryAisleEmpty;

  /// No description provided for @groceryAisleLoadFailed.
  ///
  /// In en, this message translates to:
  /// **'We couldn\'t load this aisle. Check your connection and try again.'**
  String get groceryAisleLoadFailed;

  /// No description provided for @grocerySearchIn.
  ///
  /// In en, this message translates to:
  /// **'Search in {category}'**
  String grocerySearchIn(String category);

  /// No description provided for @pharmacySearchHint.
  ///
  /// In en, this message translates to:
  /// **'Search medicines & health products'**
  String get pharmacySearchHint;

  /// No description provided for @pharmacyRxTitle.
  ///
  /// In en, this message translates to:
  /// **'Order with prescription'**
  String get pharmacyRxTitle;

  /// No description provided for @pharmacyRxBody.
  ///
  /// In en, this message translates to:
  /// **'Upload your Rx — a licensed pharmacist fills & delivers it.'**
  String get pharmacyRxBody;

  /// No description provided for @pharmacyMyPrescriptions.
  ///
  /// In en, this message translates to:
  /// **'My prescriptions'**
  String get pharmacyMyPrescriptions;

  /// No description provided for @pharmacyFindMedicine.
  ///
  /// In en, this message translates to:
  /// **'Find a medicine'**
  String get pharmacyFindMedicine;

  /// No description provided for @pharmacyConsultDoctor.
  ///
  /// In en, this message translates to:
  /// **'Consult a doctor'**
  String get pharmacyConsultDoctor;

  /// No description provided for @pharmacyBookLabTest.
  ///
  /// In en, this message translates to:
  /// **'Book a lab test'**
  String get pharmacyBookLabTest;

  /// No description provided for @pharmacyShopByNeed.
  ///
  /// In en, this message translates to:
  /// **'Shop by health need'**
  String get pharmacyShopByNeed;

  /// No description provided for @pharmacyWellness.
  ///
  /// In en, this message translates to:
  /// **'Wellness essentials'**
  String get pharmacyWellness;

  /// No description provided for @pharmacyVitamins.
  ///
  /// In en, this message translates to:
  /// **'Vitamins & supplements'**
  String get pharmacyVitamins;

  /// No description provided for @pharmacyColdFlu.
  ///
  /// In en, this message translates to:
  /// **'Cold & flu care'**
  String get pharmacyColdFlu;

  /// No description provided for @pharmacyPainRelief.
  ///
  /// In en, this message translates to:
  /// **'Pain relief'**
  String get pharmacyPainRelief;

  /// No description provided for @pharmacyAssuranceTitle.
  ///
  /// In en, this message translates to:
  /// **'Genuine medicines.'**
  String get pharmacyAssuranceTitle;

  /// No description provided for @pharmacyAssuranceBody.
  ///
  /// In en, this message translates to:
  /// **'Every order is checked by a licensed pharmacist.'**
  String get pharmacyAssuranceBody;

  /// No description provided for @shopsSearchHint.
  ///
  /// In en, this message translates to:
  /// **'Search products & brands'**
  String get shopsSearchHint;

  /// No description provided for @shopsCategories.
  ///
  /// In en, this message translates to:
  /// **'Categories'**
  String get shopsCategories;

  /// No description provided for @shopsTopStores.
  ///
  /// In en, this message translates to:
  /// **'Top stores'**
  String get shopsTopStores;

  /// No description provided for @shopsAllShops.
  ///
  /// In en, this message translates to:
  /// **'All shops'**
  String get shopsAllShops;

  /// No description provided for @shopsNoneNearby.
  ///
  /// In en, this message translates to:
  /// **'No shops nearby yet'**
  String get shopsNoneNearby;

  /// No description provided for @shopsLoadFailed.
  ///
  /// In en, this message translates to:
  /// **'We couldn\'t load shops. Check your connection and try again.'**
  String get shopsLoadFailed;

  /// No description provided for @parcelSubtitle.
  ///
  /// In en, this message translates to:
  /// **'Door-to-door courier'**
  String get parcelSubtitle;

  /// No description provided for @parcelTrackLast.
  ///
  /// In en, this message translates to:
  /// **'Check your last parcel'**
  String get parcelTrackLast;

  /// No description provided for @parcelChooseVehicle.
  ///
  /// In en, this message translates to:
  /// **'Choose a vehicle'**
  String get parcelChooseVehicle;

  /// No description provided for @parcelPackageDetails.
  ///
  /// In en, this message translates to:
  /// **'Package details'**
  String get parcelPackageDetails;

  /// No description provided for @parcelPickupFrom.
  ///
  /// In en, this message translates to:
  /// **'Pick up from'**
  String get parcelPickupFrom;

  /// No description provided for @parcelPickupFromTitle.
  ///
  /// In en, this message translates to:
  /// **'Pick up from'**
  String get parcelPickupFromTitle;

  /// No description provided for @parcelLocatingPickup.
  ///
  /// In en, this message translates to:
  /// **'Finding your location…'**
  String get parcelLocatingPickup;

  /// No description provided for @parcelAddPickup.
  ///
  /// In en, this message translates to:
  /// **'Add a pickup address'**
  String get parcelAddPickup;

  /// No description provided for @parcelDropOffAt.
  ///
  /// In en, this message translates to:
  /// **'Drop off at'**
  String get parcelDropOffAt;

  /// No description provided for @parcelDropOffTitle.
  ///
  /// In en, this message translates to:
  /// **'Drop off at'**
  String get parcelDropOffTitle;

  /// No description provided for @parcelAddDestination.
  ///
  /// In en, this message translates to:
  /// **'Add a destination address'**
  String get parcelAddDestination;

  /// No description provided for @parcelContents.
  ///
  /// In en, this message translates to:
  /// **'Contents'**
  String get parcelContents;

  /// No description provided for @parcelContentsHint.
  ///
  /// In en, this message translates to:
  /// **'Documents, food, electronics…'**
  String get parcelContentsHint;

  /// No description provided for @parcelEstFare.
  ///
  /// In en, this message translates to:
  /// **'Est. fare'**
  String get parcelEstFare;

  /// No description provided for @parcelDistanceKm.
  ///
  /// In en, this message translates to:
  /// **'{distance} km'**
  String parcelDistanceKm(String distance);

  /// No description provided for @parcelDistanceMi.
  ///
  /// In en, this message translates to:
  /// **'{distance} mi'**
  String parcelDistanceMi(String distance);

  /// No description provided for @parcelFindCourier.
  ///
  /// In en, this message translates to:
  /// **'Find a courier'**
  String get parcelFindCourier;

  /// No description provided for @parcelPhotoUploadFailed.
  ///
  /// In en, this message translates to:
  /// **'We couldn\'t upload the photo. Remove it or try again.'**
  String get parcelPhotoUploadFailed;

  /// No description provided for @parcelRequestFailed.
  ///
  /// In en, this message translates to:
  /// **'Could not request a courier. Please try again.'**
  String get parcelRequestFailed;

  /// No description provided for @parcelAddressSearchFailed.
  ///
  /// In en, this message translates to:
  /// **'Address search failed. Check your connection and try again.'**
  String get parcelAddressSearchFailed;

  /// No description provided for @parcelVehicleBike.
  ///
  /// In en, this message translates to:
  /// **'Bike'**
  String get parcelVehicleBike;

  /// No description provided for @parcelVehicleCar.
  ///
  /// In en, this message translates to:
  /// **'Car'**
  String get parcelVehicleCar;

  /// No description provided for @parcelVehicleVan.
  ///
  /// In en, this message translates to:
  /// **'Van'**
  String get parcelVehicleVan;

  /// No description provided for @parcelUpToKg.
  ///
  /// In en, this message translates to:
  /// **'≤ {kg} kg'**
  String parcelUpToKg(int kg);

  /// No description provided for @parcelWeightUpTo1.
  ///
  /// In en, this message translates to:
  /// **'≤ 1 kg'**
  String get parcelWeightUpTo1;

  /// No description provided for @parcelWeight1To5.
  ///
  /// In en, this message translates to:
  /// **'1–5 kg'**
  String get parcelWeight1To5;

  /// No description provided for @parcelWeight5To20.
  ///
  /// In en, this message translates to:
  /// **'5–20 kg'**
  String get parcelWeight5To20;

  /// No description provided for @parcelWeightOver20.
  ///
  /// In en, this message translates to:
  /// **'20+ kg'**
  String get parcelWeightOver20;

  /// No description provided for @parcelCategoryDocuments.
  ///
  /// In en, this message translates to:
  /// **'Documents'**
  String get parcelCategoryDocuments;

  /// No description provided for @parcelCategoryFood.
  ///
  /// In en, this message translates to:
  /// **'Food'**
  String get parcelCategoryFood;

  /// No description provided for @parcelCategoryElectronics.
  ///
  /// In en, this message translates to:
  /// **'Electronics'**
  String get parcelCategoryElectronics;

  /// No description provided for @parcelCategoryClothing.
  ///
  /// In en, this message translates to:
  /// **'Clothing'**
  String get parcelCategoryClothing;

  /// No description provided for @parcelCategoryGifts.
  ///
  /// In en, this message translates to:
  /// **'Gifts'**
  String get parcelCategoryGifts;

  /// No description provided for @parcelCategoryOther.
  ///
  /// In en, this message translates to:
  /// **'Other'**
  String get parcelCategoryOther;

  /// No description provided for @parcelWhatSending.
  ///
  /// In en, this message translates to:
  /// **'What are you sending?'**
  String get parcelWhatSending;

  /// No description provided for @parcelDescribeContents.
  ///
  /// In en, this message translates to:
  /// **'Describe the contents'**
  String get parcelDescribeContents;

  /// No description provided for @parcelDescribeHint.
  ///
  /// In en, this message translates to:
  /// **'e.g. 2 sealed envelopes with legal papers, handle upright.'**
  String get parcelDescribeHint;

  /// No description provided for @parcelApproxWeight.
  ///
  /// In en, this message translates to:
  /// **'Approx. weight'**
  String get parcelApproxWeight;

  /// No description provided for @parcelDeclaredValue.
  ///
  /// In en, this message translates to:
  /// **'Declared value'**
  String get parcelDeclaredValue;

  /// No description provided for @parcelHandling.
  ///
  /// In en, this message translates to:
  /// **'Handling'**
  String get parcelHandling;

  /// No description provided for @parcelFragileTitle.
  ///
  /// In en, this message translates to:
  /// **'Fragile — handle with care'**
  String get parcelFragileTitle;

  /// No description provided for @parcelFragileBody.
  ///
  /// In en, this message translates to:
  /// **'The courier is told to keep it upright and secure.'**
  String get parcelFragileBody;

  /// No description provided for @parcelAddPhoto.
  ///
  /// In en, this message translates to:
  /// **'Add a photo'**
  String get parcelAddPhoto;

  /// No description provided for @parcelSaveDetails.
  ///
  /// In en, this message translates to:
  /// **'Save details'**
  String get parcelSaveDetails;

  /// No description provided for @parcelStatusSearching.
  ///
  /// In en, this message translates to:
  /// **'We\'re finding you a courier'**
  String get parcelStatusSearching;

  /// No description provided for @parcelStatusAssigned.
  ///
  /// In en, this message translates to:
  /// **'A courier is on the way'**
  String get parcelStatusAssigned;

  /// No description provided for @parcelStatusPickedUp.
  ///
  /// In en, this message translates to:
  /// **'Your parcel has been picked up'**
  String get parcelStatusPickedUp;

  /// No description provided for @parcelStatusDelivered.
  ///
  /// In en, this message translates to:
  /// **'Your parcel was delivered'**
  String get parcelStatusDelivered;

  /// No description provided for @parcelStatusCancelled.
  ///
  /// In en, this message translates to:
  /// **'This request was cancelled'**
  String get parcelStatusCancelled;

  /// No description provided for @parcelStatusLoadFailed.
  ///
  /// In en, this message translates to:
  /// **'We couldn\'t load this request'**
  String get parcelStatusLoadFailed;

  /// No description provided for @parcelSearchingBody.
  ///
  /// In en, this message translates to:
  /// **'You\'ll get a notification once a courier accepts your parcel.'**
  String get parcelSearchingBody;

  /// No description provided for @parcelStatusPullToRefresh.
  ///
  /// In en, this message translates to:
  /// **'Pull down to refresh the status.'**
  String get parcelStatusPullToRefresh;

  /// No description provided for @parcelStatusStale.
  ///
  /// In en, this message translates to:
  /// **'Couldn\'t refresh — showing the last known status.'**
  String get parcelStatusStale;

  /// No description provided for @parcelDropOff.
  ///
  /// In en, this message translates to:
  /// **'Drop off'**
  String get parcelDropOff;

  /// No description provided for @parcelVehicle.
  ///
  /// In en, this message translates to:
  /// **'Vehicle'**
  String get parcelVehicle;

  /// No description provided for @parcelCourier.
  ///
  /// In en, this message translates to:
  /// **'Courier'**
  String get parcelCourier;

  /// No description provided for @parcelFare.
  ///
  /// In en, this message translates to:
  /// **'Fare'**
  String get parcelFare;

  /// No description provided for @foodRestaurantNotFound.
  ///
  /// In en, this message translates to:
  /// **'This restaurant isn\'t available any more.'**
  String get foodRestaurantNotFound;

  /// No description provided for @storePausedTitle.
  ///
  /// In en, this message translates to:
  /// **'Not taking orders right now'**
  String get storePausedTitle;

  /// No description provided for @storePausedBody.
  ///
  /// In en, this message translates to:
  /// **'{store} has paused new orders. You can browse, and order once they\'re back.'**
  String storePausedBody(String store);

  /// No description provided for @optStockOutOfStock.
  ///
  /// In en, this message translates to:
  /// **'Out of stock'**
  String get optStockOutOfStock;

  /// No description provided for @optStockLeft.
  ///
  /// In en, this message translates to:
  /// **'{count} left'**
  String optStockLeft(int count);

  /// No description provided for @optStockOnlyLeft.
  ///
  /// In en, this message translates to:
  /// **'Only {count} left of {name}'**
  String optStockOnlyLeft(int count, String name);

  /// No description provided for @optStockLimitTitle.
  ///
  /// In en, this message translates to:
  /// **'Quantity limited'**
  String get optStockLimitTitle;

  /// No description provided for @optStockChipOut.
  ///
  /// In en, this message translates to:
  /// **'{name} · Out of stock'**
  String optStockChipOut(String name);

  /// No description provided for @hoursOpeningHours.
  ///
  /// In en, this message translates to:
  /// **'Opening hours'**
  String get hoursOpeningHours;

  /// No description provided for @hoursShowSchedule.
  ///
  /// In en, this message translates to:
  /// **'Show opening hours'**
  String get hoursShowSchedule;

  /// No description provided for @hoursHideSchedule.
  ///
  /// In en, this message translates to:
  /// **'Hide opening hours'**
  String get hoursHideSchedule;

  /// No description provided for @hoursClosed.
  ///
  /// In en, this message translates to:
  /// **'Closed'**
  String get hoursClosed;

  /// No description provided for @hoursOpen24h.
  ///
  /// In en, this message translates to:
  /// **'Open 24 hours'**
  String get hoursOpen24h;

  /// No description provided for @hoursOpenNow.
  ///
  /// In en, this message translates to:
  /// **'Open now'**
  String get hoursOpenNow;

  /// No description provided for @hoursClosedNowTitle.
  ///
  /// In en, this message translates to:
  /// **'Closed right now'**
  String get hoursClosedNowTitle;

  /// No description provided for @hoursOpensTodayAt.
  ///
  /// In en, this message translates to:
  /// **'Opens today at {time}'**
  String hoursOpensTodayAt(String time);

  /// No description provided for @hoursOpensTomorrowAt.
  ///
  /// In en, this message translates to:
  /// **'Opens tomorrow at {time}'**
  String hoursOpensTomorrowAt(String time);

  /// No description provided for @hoursOpensDayAt.
  ///
  /// In en, this message translates to:
  /// **'Opens {day} at {time}'**
  String hoursOpensDayAt(String day, String time);

  /// No description provided for @hoursBrowseNote.
  ///
  /// In en, this message translates to:
  /// **'You can still browse, and order once it opens.'**
  String get hoursBrowseNote;

  /// No description provided for @hoursTagOpensAt.
  ///
  /// In en, this message translates to:
  /// **'Opens {time}'**
  String hoursTagOpensAt(String time);

  /// No description provided for @hoursTagOpensTomorrow.
  ///
  /// In en, this message translates to:
  /// **'Opens tomorrow'**
  String get hoursTagOpensTomorrow;

  /// No description provided for @hoursTagOpensDay.
  ///
  /// In en, this message translates to:
  /// **'Opens {day}'**
  String hoursTagOpensDay(String day);

  /// No description provided for @hoursTagPaused.
  ///
  /// In en, this message translates to:
  /// **'Paused'**
  String get hoursTagPaused;

  /// No description provided for @hoursStoreClosedTitle.
  ///
  /// In en, this message translates to:
  /// **'{store} is closed right now'**
  String hoursStoreClosedTitle(String store);

  /// No description provided for @hoursAddWhenOpen.
  ///
  /// In en, this message translates to:
  /// **'You can add items once it opens.'**
  String get hoursAddWhenOpen;

  /// No description provided for @hoursCartClosedNotice.
  ///
  /// In en, this message translates to:
  /// **'{store} is closed right now. You can place this order once it opens.'**
  String hoursCartClosedNotice(String store);

  /// No description provided for @hoursCartPausedNotice.
  ///
  /// In en, this message translates to:
  /// **'{store} has paused new orders. You can place this order once they\'re back.'**
  String hoursCartPausedNotice(String store);

  /// No description provided for @hoursCheckoutClosedBody.
  ///
  /// In en, this message translates to:
  /// **'Place order unlocks as soon as the store opens.'**
  String get hoursCheckoutClosedBody;

  /// No description provided for @hoursCheckAgain.
  ///
  /// In en, this message translates to:
  /// **'Check again'**
  String get hoursCheckAgain;

  /// No description provided for @hoursNoOpenStores.
  ///
  /// In en, this message translates to:
  /// **'No stores are open right now'**
  String get hoursNoOpenStores;

  /// No description provided for @screenIncreaseQuantity.
  ///
  /// In en, this message translates to:
  /// **'Increase quantity'**
  String get screenIncreaseQuantity;

  /// No description provided for @screenDecreaseQuantity.
  ///
  /// In en, this message translates to:
  /// **'Decrease quantity'**
  String get screenDecreaseQuantity;

  /// No description provided for @screenInCart.
  ///
  /// In en, this message translates to:
  /// **'{count} in cart'**
  String screenInCart(int count);

  /// No description provided for @screenRx.
  ///
  /// In en, this message translates to:
  /// **'Rx'**
  String get screenRx;

  /// No description provided for @screenOfficialStore.
  ///
  /// In en, this message translates to:
  /// **'Official store'**
  String get screenOfficialStore;

  /// No description provided for @screenStorePaused.
  ///
  /// In en, this message translates to:
  /// **'Paused'**
  String get screenStorePaused;

  /// No description provided for @screenFreeDeliveryUnlocked.
  ///
  /// In en, this message translates to:
  /// **'You\'ve unlocked free delivery'**
  String get screenFreeDeliveryUnlocked;

  /// No description provided for @screenAddMoreForFreeDelivery.
  ///
  /// In en, this message translates to:
  /// **'Add {amount} more for free delivery'**
  String screenAddMoreForFreeDelivery(String amount);

  /// No description provided for @screenSoon.
  ///
  /// In en, this message translates to:
  /// **'Soon'**
  String get screenSoon;

  /// No description provided for @screenDismiss.
  ///
  /// In en, this message translates to:
  /// **'Dismiss'**
  String get screenDismiss;

  /// No description provided for @screenSlideLabel.
  ///
  /// In en, this message translates to:
  /// **'Slide {index} of {count}'**
  String screenSlideLabel(int index, int count);

  /// No description provided for @screenHeaderGreeting.
  ///
  /// In en, this message translates to:
  /// **'What would you like today?'**
  String get screenHeaderGreeting;

  /// No description provided for @screenLoadFailedTitle.
  ///
  /// In en, this message translates to:
  /// **'We couldn\'t load this page'**
  String get screenLoadFailedTitle;

  /// No description provided for @screenLoadFailedBody.
  ///
  /// In en, this message translates to:
  /// **'Check your internet connection and try again.'**
  String get screenLoadFailedBody;

  /// No description provided for @screenRefreshFailed.
  ///
  /// In en, this message translates to:
  /// **'Couldn\'t refresh. Showing the last saved version.'**
  String get screenRefreshFailed;

  /// No description provided for @screenNotFoundTitle.
  ///
  /// In en, this message translates to:
  /// **'This page isn\'t available'**
  String get screenNotFoundTitle;

  /// No description provided for @screenNotFoundBody.
  ///
  /// In en, this message translates to:
  /// **'It may have ended or moved. Try searching instead.'**
  String get screenNotFoundBody;

  /// No description provided for @screenEmptyTitle.
  ///
  /// In en, this message translates to:
  /// **'Nothing here yet'**
  String get screenEmptyTitle;

  /// No description provided for @screenEmptyBody.
  ///
  /// In en, this message translates to:
  /// **'Nothing in this section delivers to your area right now.'**
  String get screenEmptyBody;

  /// No description provided for @screenBrowseAisle.
  ///
  /// In en, this message translates to:
  /// **'Browse all items'**
  String get screenBrowseAisle;

  /// No description provided for @screenSearchCategory.
  ///
  /// In en, this message translates to:
  /// **'Search this category'**
  String get screenSearchCategory;

  /// No description provided for @screenListEmpty.
  ///
  /// In en, this message translates to:
  /// **'Nothing to show here right now.'**
  String get screenListEmpty;

  /// No description provided for @screenListLoadFailed.
  ///
  /// In en, this message translates to:
  /// **'We couldn\'t load this list.'**
  String get screenListLoadFailed;

  /// No description provided for @screenListLoadMoreFailed.
  ///
  /// In en, this message translates to:
  /// **'Couldn\'t load more. Tap to try again.'**
  String get screenListLoadMoreFailed;

  /// No description provided for @screenNoMatches.
  ///
  /// In en, this message translates to:
  /// **'No stores match these filters.'**
  String get screenNoMatches;

  /// No description provided for @screenEndsIn.
  ///
  /// In en, this message translates to:
  /// **'Ends in {time}'**
  String screenEndsIn(String time);

  /// No description provided for @screenCountdownDays.
  ///
  /// In en, this message translates to:
  /// **'{count}d'**
  String screenCountdownDays(int count);

  /// No description provided for @screenCountdownHours.
  ///
  /// In en, this message translates to:
  /// **'{count}h'**
  String screenCountdownHours(int count);

  /// No description provided for @screenCountdownMinutes.
  ///
  /// In en, this message translates to:
  /// **'{count}m'**
  String screenCountdownMinutes(int count);

  /// No description provided for @screenCountdownSeconds.
  ///
  /// In en, this message translates to:
  /// **'{count}s'**
  String screenCountdownSeconds(int count);

  /// No description provided for @screenStockLeft.
  ///
  /// In en, this message translates to:
  /// **'{count} left'**
  String screenStockLeft(int count);

  /// No description provided for @screenCopyCode.
  ///
  /// In en, this message translates to:
  /// **'Copy code'**
  String get screenCopyCode;

  /// No description provided for @screenCopied.
  ///
  /// In en, this message translates to:
  /// **'Copied'**
  String get screenCopied;

  /// Coupon spotlight line before the minimum order, e.g. Code SAVE15
  ///
  /// In en, this message translates to:
  /// **'Code {code}'**
  String screenCouponCode(String code);

  /// Last tile of the bento category mosaic, opens every category
  ///
  /// In en, this message translates to:
  /// **'All aisles'**
  String get screenAllAisles;

  /// No description provided for @screenMinOrder.
  ///
  /// In en, this message translates to:
  /// **'Min. order {amount}'**
  String screenMinOrder(String amount);

  /// No description provided for @screenExpires.
  ///
  /// In en, this message translates to:
  /// **'Expires {date}'**
  String screenExpires(String date);

  /// No description provided for @screenViewOrder.
  ///
  /// In en, this message translates to:
  /// **'View order'**
  String get screenViewOrder;

  /// No description provided for @screenChipOpenNow.
  ///
  /// In en, this message translates to:
  /// **'Open now'**
  String get screenChipOpenNow;

  /// No description provided for @screenChipFreeDelivery.
  ///
  /// In en, this message translates to:
  /// **'Free delivery'**
  String get screenChipFreeDelivery;

  /// No description provided for @screenChipTopRated.
  ///
  /// In en, this message translates to:
  /// **'Top rated'**
  String get screenChipTopRated;

  /// No description provided for @screenChipUnder30.
  ///
  /// In en, this message translates to:
  /// **'Under 30 min'**
  String get screenChipUnder30;

  /// No description provided for @screenChipOffers.
  ///
  /// In en, this message translates to:
  /// **'Offers'**
  String get screenChipOffers;

  /// No description provided for @screenChipNew.
  ///
  /// In en, this message translates to:
  /// **'New'**
  String get screenChipNew;

  /// No description provided for @screenCouponCopied.
  ///
  /// In en, this message translates to:
  /// **'Code {code} copied. We\'ll add it at checkout.'**
  String screenCouponCopied(String code);

  /// No description provided for @screenCouponCopiedStore.
  ///
  /// In en, this message translates to:
  /// **'Code {code} copied. We\'ll add it when you check out from {store}.'**
  String screenCouponCopiedStore(String code, String store);

  /// No description provided for @screenPreviewBanner.
  ///
  /// In en, this message translates to:
  /// **'Preview — not live'**
  String get screenPreviewBanner;

  /// No description provided for @screenPreviewInvalidTitle.
  ///
  /// In en, this message translates to:
  /// **'This preview link has expired'**
  String get screenPreviewInvalidTitle;

  /// No description provided for @screenPreviewInvalidBody.
  ///
  /// In en, this message translates to:
  /// **'Create a new preview from the Screen Builder and scan it again.'**
  String get screenPreviewInvalidBody;

  /// No description provided for @reviewPromptTitle.
  ///
  /// In en, this message translates to:
  /// **'How was your order from {store}?'**
  String reviewPromptTitle(String store);

  /// No description provided for @reviewPromptSubtitle.
  ///
  /// In en, this message translates to:
  /// **'Your rating helps the store and other shoppers.'**
  String get reviewPromptSubtitle;

  /// No description provided for @reviewPromptNotNow.
  ///
  /// In en, this message translates to:
  /// **'Not now'**
  String get reviewPromptNotNow;

  /// No description provided for @reviewPromptRateItems.
  ///
  /// In en, this message translates to:
  /// **'Rate the items too'**
  String get reviewPromptRateItems;

  /// No description provided for @rateItemsTitle.
  ///
  /// In en, this message translates to:
  /// **'Rate the items'**
  String get rateItemsTitle;

  /// No description provided for @rateItemsSubtitle.
  ///
  /// In en, this message translates to:
  /// **'Optional — your stars show on each product\'s page.'**
  String get rateItemsSubtitle;

  /// No description provided for @orderYourRating.
  ///
  /// In en, this message translates to:
  /// **'Your rating'**
  String get orderYourRating;

  /// No description provided for @orderRatingStore.
  ///
  /// In en, this message translates to:
  /// **'Store'**
  String get orderRatingStore;

  /// No description provided for @orderRatingDelivery.
  ///
  /// In en, this message translates to:
  /// **'Delivery'**
  String get orderRatingDelivery;

  /// No description provided for @cancelReasonTitle.
  ///
  /// In en, this message translates to:
  /// **'Why are you cancelling?'**
  String get cancelReasonTitle;

  /// No description provided for @cancelReasonSubtitle.
  ///
  /// In en, this message translates to:
  /// **'This helps the store and us do better.'**
  String get cancelReasonSubtitle;

  /// No description provided for @cancelReasonChangedMind.
  ///
  /// In en, this message translates to:
  /// **'Changed my mind'**
  String get cancelReasonChangedMind;

  /// No description provided for @cancelReasonOrderedByMistake.
  ///
  /// In en, this message translates to:
  /// **'Ordered by mistake'**
  String get cancelReasonOrderedByMistake;

  /// No description provided for @cancelReasonWrongAddress.
  ///
  /// In en, this message translates to:
  /// **'Wrong delivery address'**
  String get cancelReasonWrongAddress;

  /// No description provided for @cancelReasonTakingTooLong.
  ///
  /// In en, this message translates to:
  /// **'Taking too long'**
  String get cancelReasonTakingTooLong;

  /// No description provided for @cancelReasonPaymentIssue.
  ///
  /// In en, this message translates to:
  /// **'Problem with payment'**
  String get cancelReasonPaymentIssue;

  /// No description provided for @cancelReasonFoundElsewhere.
  ///
  /// In en, this message translates to:
  /// **'Found a better option'**
  String get cancelReasonFoundElsewhere;

  /// No description provided for @cancelReasonOther.
  ///
  /// In en, this message translates to:
  /// **'Other reason'**
  String get cancelReasonOther;

  /// No description provided for @cancelReasonNoteHint.
  ///
  /// In en, this message translates to:
  /// **'Anything else we should know? (optional)'**
  String get cancelReasonNoteHint;

  /// No description provided for @cancelReasonNoteRequired.
  ///
  /// In en, this message translates to:
  /// **'Tell us a little about the reason.'**
  String get cancelReasonNoteRequired;

  /// No description provided for @ordersPaymentPending.
  ///
  /// In en, this message translates to:
  /// **'Payment pending'**
  String get ordersPaymentPending;

  /// No description provided for @ordersPaymentPendingHint.
  ///
  /// In en, this message translates to:
  /// **'Pay to send this order to the store'**
  String get ordersPaymentPendingHint;

  /// No description provided for @ordersBadgeRefunded.
  ///
  /// In en, this message translates to:
  /// **'Refunded'**
  String get ordersBadgeRefunded;

  /// No description provided for @ordersBadgePartiallyRefunded.
  ///
  /// In en, this message translates to:
  /// **'Partially refunded'**
  String get ordersBadgePartiallyRefunded;

  /// No description provided for @ordersBadgeCashOnDelivery.
  ///
  /// In en, this message translates to:
  /// **'Cash on delivery'**
  String get ordersBadgeCashOnDelivery;

  /// No description provided for @ordersBadgeAwaitingPayment.
  ///
  /// In en, this message translates to:
  /// **'Awaiting payment'**
  String get ordersBadgeAwaitingPayment;

  /// No description provided for @ordersRefundedAmount.
  ///
  /// In en, this message translates to:
  /// **'{amount} refunded'**
  String ordersRefundedAmount(String amount);

  /// No description provided for @ordersCancelledBecause.
  ///
  /// In en, this message translates to:
  /// **'Reason: {reason}'**
  String ordersCancelledBecause(String reason);

  /// No description provided for @ordersDownloadReceipt.
  ///
  /// In en, this message translates to:
  /// **'Download PDF'**
  String get ordersDownloadReceipt;

  /// No description provided for @ordersReceiptFailed.
  ///
  /// In en, this message translates to:
  /// **'Couldn\'t create the receipt. Please try again.'**
  String get ordersReceiptFailed;

  /// No description provided for @ordersReceiptPreparing.
  ///
  /// In en, this message translates to:
  /// **'Preparing your receipt…'**
  String get ordersReceiptPreparing;

  /// No description provided for @trackingCancellationTitle.
  ///
  /// In en, this message translates to:
  /// **'Why it was cancelled'**
  String get trackingCancellationTitle;

  /// No description provided for @trackingRejectionTitle.
  ///
  /// In en, this message translates to:
  /// **'Why the store declined'**
  String get trackingRejectionTitle;

  /// No description provided for @trackingDeliveryProofTitle.
  ///
  /// In en, this message translates to:
  /// **'Delivery photo'**
  String get trackingDeliveryProofTitle;

  /// No description provided for @trackingDeliveryProofBody.
  ///
  /// In en, this message translates to:
  /// **'Taken by your rider at the door.'**
  String get trackingDeliveryProofBody;

  /// No description provided for @trackingDeliveryProofFailed.
  ///
  /// In en, this message translates to:
  /// **'The photo couldn\'t be loaded.'**
  String get trackingDeliveryProofFailed;

  /// No description provided for @trackingHistoryTitle.
  ///
  /// In en, this message translates to:
  /// **'Order history'**
  String get trackingHistoryTitle;

  /// No description provided for @trackingArrivingSoon.
  ///
  /// In en, this message translates to:
  /// **'Arriving soon'**
  String get trackingArrivingSoon;

  /// No description provided for @trackingGetHelp.
  ///
  /// In en, this message translates to:
  /// **'Get help with this order'**
  String get trackingGetHelp;

  /// No description provided for @trackingGetHelpHint.
  ///
  /// In en, this message translates to:
  /// **'Missing items, delays or payment issues'**
  String get trackingGetHelpHint;

  /// No description provided for @trackingPaymentRefundedNote.
  ///
  /// In en, this message translates to:
  /// **'{amount} has been refunded.'**
  String trackingPaymentRefundedNote(String amount);

  /// No description provided for @helpWhatsApp.
  ///
  /// In en, this message translates to:
  /// **'WhatsApp'**
  String get helpWhatsApp;

  /// No description provided for @helpWhatsAppSubtitle.
  ///
  /// In en, this message translates to:
  /// **'Chat with us'**
  String get helpWhatsAppSubtitle;

  /// No description provided for @helpOrderContextTitle.
  ///
  /// In en, this message translates to:
  /// **'Help with order {number}'**
  String helpOrderContextTitle(String number);

  /// No description provided for @helpOrderContextBody.
  ///
  /// In en, this message translates to:
  /// **'Contact us below and we\'ll know which order it\'s about.'**
  String get helpOrderContextBody;

  /// No description provided for @helpOrderMessage.
  ///
  /// In en, this message translates to:
  /// **'Hi, I need help with order {number}.'**
  String helpOrderMessage(String number);

  /// No description provided for @helpOrderSubject.
  ///
  /// In en, this message translates to:
  /// **'Order {number}'**
  String helpOrderSubject(String number);

  /// No description provided for @helpPoliciesTitle.
  ///
  /// In en, this message translates to:
  /// **'Policies'**
  String get helpPoliciesTitle;

  /// No description provided for @helpRefundPolicy.
  ///
  /// In en, this message translates to:
  /// **'Refund policy'**
  String get helpRefundPolicy;

  /// No description provided for @helpCookiePolicy.
  ///
  /// In en, this message translates to:
  /// **'Cookie policy'**
  String get helpCookiePolicy;

  /// No description provided for @chatConsultationTag.
  ///
  /// In en, this message translates to:
  /// **'Doctor consultation'**
  String get chatConsultationTag;

  /// No description provided for @chatLoadEarlier.
  ///
  /// In en, this message translates to:
  /// **'Load earlier messages'**
  String get chatLoadEarlier;

  /// No description provided for @notificationsRefreshFailed.
  ///
  /// In en, this message translates to:
  /// **'Couldn\'t refresh. Showing what we had.'**
  String get notificationsRefreshFailed;

  /// No description provided for @accountDeleteTitle.
  ///
  /// In en, this message translates to:
  /// **'Delete account'**
  String get accountDeleteTitle;

  /// No description provided for @accountDeleteIntro.
  ///
  /// In en, this message translates to:
  /// **'Your account is deleted {days} days after you confirm. Until then you can sign in and cancel.'**
  String accountDeleteIntro(int days);

  /// No description provided for @accountDeleteIntroNow.
  ///
  /// In en, this message translates to:
  /// **'Your account is deleted shortly after you confirm.'**
  String get accountDeleteIntroNow;

  /// No description provided for @accountDeleteWhatGoes.
  ///
  /// In en, this message translates to:
  /// **'What we delete'**
  String get accountDeleteWhatGoes;

  /// No description provided for @accountDeleteWhatStays.
  ///
  /// In en, this message translates to:
  /// **'What we keep'**
  String get accountDeleteWhatStays;

  /// No description provided for @accountDeleteBlockedTitle.
  ///
  /// In en, this message translates to:
  /// **'Finish these first'**
  String get accountDeleteBlockedTitle;

  /// No description provided for @accountDeleteWalletWarning.
  ///
  /// In en, this message translates to:
  /// **'Your wallet still has {amount}. Deleting your account gives it up, and it can\'t be refunded afterwards.'**
  String accountDeleteWalletWarning(String amount);

  /// No description provided for @accountDeleteWalletConsent.
  ///
  /// In en, this message translates to:
  /// **'I understand I lose my wallet balance'**
  String get accountDeleteWalletConsent;

  /// No description provided for @accountDeleteReasonLabel.
  ///
  /// In en, this message translates to:
  /// **'Why are you leaving? (optional)'**
  String get accountDeleteReasonLabel;

  /// No description provided for @accountDeleteTypeToConfirm.
  ///
  /// In en, this message translates to:
  /// **'Type {word} to confirm'**
  String accountDeleteTypeToConfirm(String word);

  /// No description provided for @accountDeleteConfirmWord.
  ///
  /// In en, this message translates to:
  /// **'DELETE'**
  String get accountDeleteConfirmWord;

  /// No description provided for @accountDeleteButton.
  ///
  /// In en, this message translates to:
  /// **'Delete my account'**
  String get accountDeleteButton;

  /// No description provided for @accountDeleteCodeTitle.
  ///
  /// In en, this message translates to:
  /// **'Confirm it\'s you'**
  String get accountDeleteCodeTitle;

  /// No description provided for @accountDeleteCodeBody.
  ///
  /// In en, this message translates to:
  /// **'Enter the 6-digit code we sent to {phone}.'**
  String accountDeleteCodeBody(String phone);

  /// No description provided for @accountDeleteCodeButton.
  ///
  /// In en, this message translates to:
  /// **'Confirm and delete'**
  String get accountDeleteCodeButton;

  /// No description provided for @accountDeletePendingTitle.
  ///
  /// In en, this message translates to:
  /// **'Deletion scheduled'**
  String get accountDeletePendingTitle;

  /// No description provided for @accountDeletePendingBody.
  ///
  /// In en, this message translates to:
  /// **'Your account will be deleted on {date}. You can still change your mind until then.'**
  String accountDeletePendingBody(String date);

  /// No description provided for @accountDeleteCancelButton.
  ///
  /// In en, this message translates to:
  /// **'Cancel deletion'**
  String get accountDeleteCancelButton;

  /// No description provided for @accountDeleteCancelled.
  ///
  /// In en, this message translates to:
  /// **'Deletion cancelled. Your account stays active.'**
  String get accountDeleteCancelled;

  /// No description provided for @accountDeleteScheduledToast.
  ///
  /// In en, this message translates to:
  /// **'Your account will be deleted on {date}. Sign in before then to cancel.'**
  String accountDeleteScheduledToast(String date);

  /// No description provided for @accountDeleteReauthNeeded.
  ///
  /// In en, this message translates to:
  /// **'Confirm it\'s you by signing in again.'**
  String get accountDeleteReauthNeeded;

  /// No description provided for @accountDeletePromptTitle.
  ///
  /// In en, this message translates to:
  /// **'Your account is scheduled for deletion'**
  String get accountDeletePromptTitle;

  /// No description provided for @accountDeletePromptBody.
  ///
  /// In en, this message translates to:
  /// **'It will be deleted on {date}. Do you want to keep it?'**
  String accountDeletePromptBody(String date);

  /// No description provided for @accountDeleteKeepButton.
  ///
  /// In en, this message translates to:
  /// **'Keep my account'**
  String get accountDeleteKeepButton;

  /// No description provided for @accountDeleteContinueButton.
  ///
  /// In en, this message translates to:
  /// **'Continue with deletion'**
  String get accountDeleteContinueButton;

  /// No description provided for @settingsSectionAccount.
  ///
  /// In en, this message translates to:
  /// **'Account'**
  String get settingsSectionAccount;

  /// No description provided for @settingsDeleteAccount.
  ///
  /// In en, this message translates to:
  /// **'Delete account'**
  String get settingsDeleteAccount;

  /// No description provided for @settingsSignInMethods.
  ///
  /// In en, this message translates to:
  /// **'Sign-in methods'**
  String get settingsSignInMethods;

  /// No description provided for @authLinkPhoneInUse.
  ///
  /// In en, this message translates to:
  /// **'This phone number belongs to an account that signs in another way. Sign in with Google or Apple, then add the number under Settings → Sign-in methods.'**
  String get authLinkPhoneInUse;

  /// No description provided for @authLinkEmailInUse.
  ///
  /// In en, this message translates to:
  /// **'This email belongs to an account that signs in another way. Sign in that way first (for example with your phone number), then add Google or Apple under Settings → Sign-in methods.'**
  String get authLinkEmailInUse;

  /// No description provided for @authLinkConflict.
  ///
  /// In en, this message translates to:
  /// **'That sign-in method already belongs to another account with orders or money on it. Contact support to merge the two accounts.'**
  String get authLinkConflict;

  /// No description provided for @authLinkAlreadyLinked.
  ///
  /// In en, this message translates to:
  /// **'This sign-in method is already linked to your account.'**
  String get authLinkAlreadyLinked;

  /// No description provided for @signInMethodsTitle.
  ///
  /// In en, this message translates to:
  /// **'Sign-in methods'**
  String get signInMethodsTitle;

  /// No description provided for @signInMethodsIntro.
  ///
  /// In en, this message translates to:
  /// **'Add another way to sign in to this same account, so you never end up with two accounts.'**
  String get signInMethodsIntro;

  /// No description provided for @signInMethodPhone.
  ///
  /// In en, this message translates to:
  /// **'Phone number'**
  String get signInMethodPhone;

  /// No description provided for @signInMethodGoogle.
  ///
  /// In en, this message translates to:
  /// **'Google'**
  String get signInMethodGoogle;

  /// No description provided for @signInMethodApple.
  ///
  /// In en, this message translates to:
  /// **'Apple'**
  String get signInMethodApple;

  /// No description provided for @signInMethodLinked.
  ///
  /// In en, this message translates to:
  /// **'Linked'**
  String get signInMethodLinked;

  /// No description provided for @signInMethodAdd.
  ///
  /// In en, this message translates to:
  /// **'Add'**
  String get signInMethodAdd;

  /// No description provided for @signInMethodAdded.
  ///
  /// In en, this message translates to:
  /// **'Sign-in method added.'**
  String get signInMethodAdded;

  /// No description provided for @signInMethodPhoneHint.
  ///
  /// In en, this message translates to:
  /// **'Phone number with country code, e.g. +92 300 1234567'**
  String get signInMethodPhoneHint;

  /// No description provided for @signInMethodSendCode.
  ///
  /// In en, this message translates to:
  /// **'Send code'**
  String get signInMethodSendCode;

  /// No description provided for @signInMethodVerify.
  ///
  /// In en, this message translates to:
  /// **'Verify'**
  String get signInMethodVerify;

  /// No description provided for @pushPrimerTitle.
  ///
  /// In en, this message translates to:
  /// **'Know where your order is'**
  String get pushPrimerTitle;

  /// No description provided for @pushPrimerBody.
  ///
  /// In en, this message translates to:
  /// **'Turn on notifications to hear when your order is confirmed, on its way and delivered.'**
  String get pushPrimerBody;

  /// No description provided for @pushPrimerAllow.
  ///
  /// In en, this message translates to:
  /// **'Turn on notifications'**
  String get pushPrimerAllow;

  /// No description provided for @pushPrimerLater.
  ///
  /// In en, this message translates to:
  /// **'Not now'**
  String get pushPrimerLater;

  /// No description provided for @routeNotFoundBody.
  ///
  /// In en, this message translates to:
  /// **'The link may be out of date. Head back home to keep shopping.'**
  String get routeNotFoundBody;

  /// No description provided for @routeNotFoundHome.
  ///
  /// In en, this message translates to:
  /// **'Go to Home'**
  String get routeNotFoundHome;

  /// No description provided for @cartItemOutOfStock.
  ///
  /// In en, this message translates to:
  /// **'{title} is out of stock right now.'**
  String cartItemOutOfStock(String title);

  /// No description provided for @catalogAll.
  ///
  /// In en, this message translates to:
  /// **'All'**
  String get catalogAll;

  /// No description provided for @foodMenuSearchHint.
  ///
  /// In en, this message translates to:
  /// **'Search this menu'**
  String get foodMenuSearchHint;

  /// No description provided for @foodMenuLoadFailed.
  ///
  /// In en, this message translates to:
  /// **'We couldn\'t load the menu.'**
  String get foodMenuLoadFailed;

  /// No description provided for @foodMenuNoResults.
  ///
  /// In en, this message translates to:
  /// **'No dishes match “{query}”'**
  String foodMenuNoResults(String query);

  /// No description provided for @foodSoldOut.
  ///
  /// In en, this message translates to:
  /// **'Sold out'**
  String get foodSoldOut;

  /// No description provided for @storeSearchHint.
  ///
  /// In en, this message translates to:
  /// **'Search this store'**
  String get storeSearchHint;

  /// No description provided for @storeSearchNoResults.
  ///
  /// In en, this message translates to:
  /// **'No products match “{query}”'**
  String storeSearchNoResults(String query);

  /// No description provided for @promoEnded.
  ///
  /// In en, this message translates to:
  /// **'This offer has ended'**
  String get promoEnded;

  /// No description provided for @promoStartsIn.
  ///
  /// In en, this message translates to:
  /// **'Starts in {time}'**
  String promoStartsIn(String time);

  /// No description provided for @promoEndsIn.
  ///
  /// In en, this message translates to:
  /// **'Ends in {time}'**
  String promoEndsIn(String time);

  /// No description provided for @cartIssueUnavailable.
  ///
  /// In en, this message translates to:
  /// **'No longer available — remove it to check out'**
  String get cartIssueUnavailable;

  /// No description provided for @cartIssueOutOfStock.
  ///
  /// In en, this message translates to:
  /// **'Out of stock — remove it to check out'**
  String get cartIssueOutOfStock;

  /// No description provided for @cartIssueOptionUnavailable.
  ///
  /// In en, this message translates to:
  /// **'A choice you picked is no longer available'**
  String get cartIssueOptionUnavailable;

  /// No description provided for @cartIssueOnlyLeft.
  ///
  /// In en, this message translates to:
  /// **'Only {count} left — lower the quantity'**
  String cartIssueOnlyLeft(int count);

  /// No description provided for @cartIssuePriceChanged.
  ///
  /// In en, this message translates to:
  /// **'Price updated (was {price})'**
  String cartIssuePriceChanged(String price);

  /// No description provided for @cartFixItemsToCheckout.
  ///
  /// In en, this message translates to:
  /// **'Fix the items marked above to check out'**
  String get cartFixItemsToCheckout;

  /// No description provided for @ordersReorderSomeUnavailable.
  ///
  /// In en, this message translates to:
  /// **'{count, plural, =1{1 item is no longer available and was left out} other{{count} items are no longer available and were left out}}'**
  String ordersReorderSomeUnavailable(int count);

  /// No description provided for @snapTooManyRequests.
  ///
  /// In en, this message translates to:
  /// **'Too many searches in a row. Wait a minute and try again.'**
  String get snapTooManyRequests;

  /// No description provided for @snapUnavailableTitle.
  ///
  /// In en, this message translates to:
  /// **'Photo search isn\'t available'**
  String get snapUnavailableTitle;

  /// No description provided for @snapUnavailableBody.
  ///
  /// In en, this message translates to:
  /// **'Type what you\'re looking for instead.'**
  String get snapUnavailableBody;

  /// No description provided for @snapSearchByName.
  ///
  /// In en, this message translates to:
  /// **'Search by name'**
  String get snapSearchByName;

  /// No description provided for @foodSearchDishes.
  ///
  /// In en, this message translates to:
  /// **'Dishes'**
  String get foodSearchDishes;

  /// No description provided for @engCouponCopied.
  ///
  /// In en, this message translates to:
  /// **'Code {code} copied — it\'s filled in at your next checkout'**
  String engCouponCopied(String code);

  /// No description provided for @engCouponEnded.
  ///
  /// In en, this message translates to:
  /// **'Ended'**
  String get engCouponEnded;

  /// No description provided for @engCouponExpired.
  ///
  /// In en, this message translates to:
  /// **'Expired'**
  String get engCouponExpired;

  /// No description provided for @engCouponExpires.
  ///
  /// In en, this message translates to:
  /// **'Valid until {date}'**
  String engCouponExpires(String date);

  /// No description provided for @engCouponMaxDiscount.
  ///
  /// In en, this message translates to:
  /// **'Up to {amount} off'**
  String engCouponMaxDiscount(String amount);

  /// No description provided for @engCouponMinSpend.
  ///
  /// In en, this message translates to:
  /// **'Min. order {amount}'**
  String engCouponMinSpend(String amount);

  /// No description provided for @engCouponReferral.
  ///
  /// In en, this message translates to:
  /// **'Invite reward'**
  String get engCouponReferral;

  /// No description provided for @engCouponUse.
  ///
  /// In en, this message translates to:
  /// **'Use'**
  String get engCouponUse;

  /// No description provided for @engCouponUsed.
  ///
  /// In en, this message translates to:
  /// **'Used'**
  String get engCouponUsed;

  /// No description provided for @engCouponsEmptyBody.
  ///
  /// In en, this message translates to:
  /// **'Coupons you earn by inviting friends, or that we send you, appear here.'**
  String get engCouponsEmptyBody;

  /// No description provided for @engCouponsEmptyTitle.
  ///
  /// In en, this message translates to:
  /// **'No coupons yet'**
  String get engCouponsEmptyTitle;

  /// No description provided for @engCouponsTitle.
  ///
  /// In en, this message translates to:
  /// **'My coupons'**
  String get engCouponsTitle;

  /// No description provided for @engFavouriteAdd.
  ///
  /// In en, this message translates to:
  /// **'Add to favourites'**
  String get engFavouriteAdd;

  /// No description provided for @engFavouriteFailed.
  ///
  /// In en, this message translates to:
  /// **'Couldn\'t update your favourites. Please try again.'**
  String get engFavouriteFailed;

  /// No description provided for @engFavouriteRemove.
  ///
  /// In en, this message translates to:
  /// **'Remove from favourites'**
  String get engFavouriteRemove;

  /// No description provided for @engFavouriteSignIn.
  ///
  /// In en, this message translates to:
  /// **'Sign in to save favourites'**
  String get engFavouriteSignIn;

  /// No description provided for @engFavourites.
  ///
  /// In en, this message translates to:
  /// **'Favourites'**
  String get engFavourites;

  /// No description provided for @engFavouritesEmptyItemsBody.
  ///
  /// In en, this message translates to:
  /// **'Tap the heart on any product to find it here later.'**
  String get engFavouritesEmptyItemsBody;

  /// No description provided for @engFavouritesEmptyItemsTitle.
  ///
  /// In en, this message translates to:
  /// **'No saved items yet'**
  String get engFavouritesEmptyItemsTitle;

  /// No description provided for @engFavouritesEmptyStoresBody.
  ///
  /// In en, this message translates to:
  /// **'Tap the heart on a store or restaurant to keep it close.'**
  String get engFavouritesEmptyStoresBody;

  /// No description provided for @engFavouritesEmptyStoresTitle.
  ///
  /// In en, this message translates to:
  /// **'No saved stores yet'**
  String get engFavouritesEmptyStoresTitle;

  /// No description provided for @engFavouritesItems.
  ///
  /// In en, this message translates to:
  /// **'Items'**
  String get engFavouritesItems;

  /// No description provided for @engFavouritesStores.
  ///
  /// In en, this message translates to:
  /// **'Stores'**
  String get engFavouritesStores;

  /// No description provided for @engPromoSaveFailed.
  ///
  /// In en, this message translates to:
  /// **'Couldn\'t save your promotions setting. Please try again.'**
  String get engPromoSaveFailed;

  /// No description provided for @engPromotionShareText.
  ///
  /// In en, this message translates to:
  /// **'Check out this offer: {name}\n{url}'**
  String engPromotionShareText(String name, String url);

  /// No description provided for @engReferralApplied.
  ///
  /// In en, this message translates to:
  /// **'Code applied! Your reward arrives after your first order is delivered.'**
  String get engReferralApplied;

  /// No description provided for @engReferralCodeHint.
  ///
  /// In en, this message translates to:
  /// **'Friend\'s invite code'**
  String get engReferralCodeHint;

  /// No description provided for @engReferralEarned.
  ///
  /// In en, this message translates to:
  /// **'Earned'**
  String get engReferralEarned;

  /// No description provided for @engReferralFieldLabel.
  ///
  /// In en, this message translates to:
  /// **'Invite code (optional)'**
  String get engReferralFieldLabel;

  /// No description provided for @engReferralHaveCode.
  ///
  /// In en, this message translates to:
  /// **'Got a friend\'s code?'**
  String get engReferralHaveCode;

  /// No description provided for @engReferralHeadlineReward.
  ///
  /// In en, this message translates to:
  /// **'Earn {reward} for every friend whose first order is delivered.'**
  String engReferralHeadlineReward(String reward);

  /// No description provided for @engReferralInvited.
  ///
  /// In en, this message translates to:
  /// **'Friends joined'**
  String get engReferralInvited;

  /// No description provided for @engReferralMinOrder.
  ///
  /// In en, this message translates to:
  /// **'Their first order needs to be at least {amount}.'**
  String engReferralMinOrder(String amount);

  /// No description provided for @engReferralNothing.
  ///
  /// In en, this message translates to:
  /// **'nothing'**
  String get engReferralNothing;

  /// No description provided for @engReferralPaused.
  ///
  /// In en, this message translates to:
  /// **'Invite rewards are paused right now.'**
  String get engReferralPaused;

  /// No description provided for @engReferralRedeemedClosed.
  ///
  /// In en, this message translates to:
  /// **'The invite code you entered can\'t earn a reward.'**
  String get engReferralRedeemedClosed;

  /// No description provided for @engReferralRedeemedPending.
  ///
  /// In en, this message translates to:
  /// **'You entered a friend\'s code — your reward arrives after your first order is delivered.'**
  String get engReferralRedeemedPending;

  /// No description provided for @engReferralRedeemedRewarded.
  ///
  /// In en, this message translates to:
  /// **'You got your invite reward. Thanks for joining!'**
  String get engReferralRedeemedRewarded;

  /// No description provided for @engReferralRewarded.
  ///
  /// In en, this message translates to:
  /// **'Rewarded'**
  String get engReferralRewarded;

  /// No description provided for @engReferralShareWithLink.
  ///
  /// In en, this message translates to:
  /// **'Join me on {app}! Use my code {code} when you sign up: {url}'**
  String engReferralShareWithLink(String app, String code, String url);

  /// No description provided for @engReferralShareWithReward.
  ///
  /// In en, this message translates to:
  /// **'Join me on {app} and get {reward}! Use my code {code} when you sign up: {url}'**
  String engReferralShareWithReward(
      String app, String code, String reward, String url);

  /// No description provided for @engReferralStep3NoRewards.
  ///
  /// In en, this message translates to:
  /// **'Any invite rewards running in your area are added once their first order is delivered.'**
  String get engReferralStep3NoRewards;

  /// No description provided for @engReferralStep3Rewards.
  ///
  /// In en, this message translates to:
  /// **'When their first order is delivered and paid, you get {referrer} and they get {referred}.'**
  String engReferralStep3Rewards(String referrer, String referred);

  /// No description provided for @engReportBody.
  ///
  /// In en, this message translates to:
  /// **'Tell us what\'s wrong. Our team reviews every report.'**
  String get engReportBody;

  /// No description provided for @engReportFake.
  ///
  /// In en, this message translates to:
  /// **'Fake or misleading'**
  String get engReportFake;

  /// No description provided for @engReportIrrelevant.
  ///
  /// In en, this message translates to:
  /// **'Not about this product or store'**
  String get engReportIrrelevant;

  /// No description provided for @engReportNoteHint.
  ///
  /// In en, this message translates to:
  /// **'Add details (optional)'**
  String get engReportNoteHint;

  /// No description provided for @engReportOffensive.
  ///
  /// In en, this message translates to:
  /// **'Offensive or abusive'**
  String get engReportOffensive;

  /// No description provided for @engReportOther.
  ///
  /// In en, this message translates to:
  /// **'Something else'**
  String get engReportOther;

  /// No description provided for @engReportPersonalInfo.
  ///
  /// In en, this message translates to:
  /// **'Shares personal information'**
  String get engReportPersonalInfo;

  /// No description provided for @engReportSend.
  ///
  /// In en, this message translates to:
  /// **'Send report'**
  String get engReportSend;

  /// No description provided for @engReportSignIn.
  ///
  /// In en, this message translates to:
  /// **'Sign in to report a review'**
  String get engReportSignIn;

  /// No description provided for @engReportSpam.
  ///
  /// In en, this message translates to:
  /// **'Spam or advertising'**
  String get engReportSpam;

  /// No description provided for @engReportThanks.
  ///
  /// In en, this message translates to:
  /// **'Thanks — our team will take a look.'**
  String get engReportThanks;

  /// No description provided for @engReportTitle.
  ///
  /// In en, this message translates to:
  /// **'Report review'**
  String get engReportTitle;

  /// No description provided for @engReviewAnonymous.
  ///
  /// In en, this message translates to:
  /// **'Customer'**
  String get engReviewAnonymous;

  /// No description provided for @engReviewCount.
  ///
  /// In en, this message translates to:
  /// **'{count, plural, =0{No reviews} =1{1 review} other{{count} reviews}}'**
  String engReviewCount(int count);

  /// No description provided for @engReviewMore.
  ///
  /// In en, this message translates to:
  /// **'More'**
  String get engReviewMore;

  /// No description provided for @engReviewPhoto.
  ///
  /// In en, this message translates to:
  /// **'Photo {index} of {count}'**
  String engReviewPhoto(int index, int count);

  /// No description provided for @engReviewReport.
  ///
  /// In en, this message translates to:
  /// **'Report'**
  String get engReviewReport;

  /// No description provided for @engReviewReported.
  ///
  /// In en, this message translates to:
  /// **'Reported'**
  String get engReviewReported;

  /// No description provided for @engReviewSellerReply.
  ///
  /// In en, this message translates to:
  /// **'Reply from the store'**
  String get engReviewSellerReply;

  /// No description provided for @engReviewSortHighest.
  ///
  /// In en, this message translates to:
  /// **'Highest'**
  String get engReviewSortHighest;

  /// No description provided for @engReviewSortLowest.
  ///
  /// In en, this message translates to:
  /// **'Lowest'**
  String get engReviewSortLowest;

  /// No description provided for @engReviewSortNewest.
  ///
  /// In en, this message translates to:
  /// **'Newest'**
  String get engReviewSortNewest;

  /// No description provided for @engReviewSortPhotos.
  ///
  /// In en, this message translates to:
  /// **'With photos'**
  String get engReviewSortPhotos;

  /// No description provided for @engReviewStarsFilter.
  ///
  /// In en, this message translates to:
  /// **'{stars} stars'**
  String engReviewStarsFilter(int stars);

  /// No description provided for @engReviewStarsShare.
  ///
  /// In en, this message translates to:
  /// **'{stars} stars: {count}'**
  String engReviewStarsShare(int stars, int count);

  /// No description provided for @engReviewsEmpty.
  ///
  /// In en, this message translates to:
  /// **'No reviews yet'**
  String get engReviewsEmpty;

  /// No description provided for @engReviewsNoneMatch.
  ///
  /// In en, this message translates to:
  /// **'No reviews match this filter.'**
  String get engReviewsNoneMatch;

  /// No description provided for @engReviewsSeeAll.
  ///
  /// In en, this message translates to:
  /// **'{count, plural, =1{See 1 review} other{See all {count} reviews}}'**
  String engReviewsSeeAll(int count);

  /// No description provided for @engReviewsTitle.
  ///
  /// In en, this message translates to:
  /// **'Ratings & reviews'**
  String get engReviewsTitle;

  /// No description provided for @consultCancelBooking.
  ///
  /// In en, this message translates to:
  /// **'Cancel booking'**
  String get consultCancelBooking;

  /// No description provided for @consultDoctorNotes.
  ///
  /// In en, this message translates to:
  /// **'Doctor\'s notes'**
  String get consultDoctorNotes;

  /// No description provided for @consultListEmptyBody.
  ///
  /// In en, this message translates to:
  /// **'Book a chat with a verified doctor and it will show up here.'**
  String get consultListEmptyBody;

  /// No description provided for @consultListEmptyTitle.
  ///
  /// In en, this message translates to:
  /// **'No consultations yet'**
  String get consultListEmptyTitle;

  /// No description provided for @consultListLoadError.
  ///
  /// In en, this message translates to:
  /// **'Could not load your consultations. Check your connection and try again.'**
  String get consultListLoadError;

  /// No description provided for @consultListTitle.
  ///
  /// In en, this message translates to:
  /// **'My consultations'**
  String get consultListTitle;

  /// No description provided for @consultOpenChat.
  ///
  /// In en, this message translates to:
  /// **'Open chat'**
  String get consultOpenChat;

  /// No description provided for @consultPayNow.
  ///
  /// In en, this message translates to:
  /// **'Pay now · {fee}'**
  String consultPayNow(String fee);

  /// No description provided for @consultPaymentProcessing.
  ///
  /// In en, this message translates to:
  /// **'Your payment is still processing. Your consultation opens as soon as it is confirmed.'**
  String get consultPaymentProcessing;

  /// No description provided for @consultStatusCancelled.
  ///
  /// In en, this message translates to:
  /// **'Cancelled'**
  String get consultStatusCancelled;

  /// No description provided for @consultStatusCompleted.
  ///
  /// In en, this message translates to:
  /// **'Completed'**
  String get consultStatusCompleted;

  /// No description provided for @consultStatusInProgress.
  ///
  /// In en, this message translates to:
  /// **'In progress'**
  String get consultStatusInProgress;

  /// No description provided for @consultStatusPaid.
  ///
  /// In en, this message translates to:
  /// **'Paid'**
  String get consultStatusPaid;

  /// No description provided for @consultStatusPending.
  ///
  /// In en, this message translates to:
  /// **'Awaiting payment'**
  String get consultStatusPending;

  /// No description provided for @doctorNoResults.
  ///
  /// In en, this message translates to:
  /// **'No doctors match \"{query}\".'**
  String doctorNoResults(String query);

  /// No description provided for @doctorSearchHint.
  ///
  /// In en, this message translates to:
  /// **'Search doctors or specialties'**
  String get doctorSearchHint;

  /// No description provided for @labAwaitingPayment.
  ///
  /// In en, this message translates to:
  /// **'Awaiting payment'**
  String get labAwaitingPayment;

  /// No description provided for @labBookingDetailTitle.
  ///
  /// In en, this message translates to:
  /// **'Lab booking'**
  String get labBookingDetailTitle;

  /// No description provided for @labBookingsEmptyBody.
  ///
  /// In en, this message translates to:
  /// **'Book a test and a phlebotomist collects the sample at home.'**
  String get labBookingsEmptyBody;

  /// No description provided for @labBookingsEmptyTitle.
  ///
  /// In en, this message translates to:
  /// **'No lab bookings yet'**
  String get labBookingsEmptyTitle;

  /// No description provided for @labBookingsLoadError.
  ///
  /// In en, this message translates to:
  /// **'Could not load your lab bookings. Check your connection and try again.'**
  String get labBookingsLoadError;

  /// No description provided for @labBookingsTitle.
  ///
  /// In en, this message translates to:
  /// **'My lab bookings'**
  String get labBookingsTitle;

  /// No description provided for @labCancelBooking.
  ///
  /// In en, this message translates to:
  /// **'Cancel booking'**
  String get labCancelBooking;

  /// No description provided for @labCancelConfirm.
  ///
  /// In en, this message translates to:
  /// **'Cancel this booking? Any payment is refunded.'**
  String get labCancelConfirm;

  /// No description provided for @labCancelReason.
  ///
  /// In en, this message translates to:
  /// **'Reason'**
  String get labCancelReason;

  /// No description provided for @labCancelled.
  ///
  /// In en, this message translates to:
  /// **'Booking cancelled.'**
  String get labCancelled;

  /// No description provided for @labChangeCutoff.
  ///
  /// In en, this message translates to:
  /// **'Bookings can be changed or cancelled until 2 hours before the visit.'**
  String get labChangeCutoff;

  /// No description provided for @labInstructions.
  ///
  /// In en, this message translates to:
  /// **'Instructions'**
  String get labInstructions;

  /// No description provided for @labInstructionsHint.
  ///
  /// In en, this message translates to:
  /// **'e.g. Gate code, fasting since 8 pm'**
  String get labInstructionsHint;

  /// No description provided for @labInstructionsLabel.
  ///
  /// In en, this message translates to:
  /// **'Instructions for the visit (optional)'**
  String get labInstructionsLabel;

  /// No description provided for @labNoSlots.
  ///
  /// In en, this message translates to:
  /// **'No collection slots are free in the next few days.'**
  String get labNoSlots;

  /// No description provided for @labPaid.
  ///
  /// In en, this message translates to:
  /// **'Payment confirmed. Your booking is set.'**
  String get labPaid;

  /// No description provided for @labPayWith.
  ///
  /// In en, this message translates to:
  /// **'Pay with {method}'**
  String labPayWith(String method);

  /// No description provided for @labReschedule.
  ///
  /// In en, this message translates to:
  /// **'Change time'**
  String get labReschedule;

  /// No description provided for @labRescheduled.
  ///
  /// In en, this message translates to:
  /// **'Booking moved to {slot}.'**
  String labRescheduled(String slot);

  /// No description provided for @labSlotFull.
  ///
  /// In en, this message translates to:
  /// **'Full'**
  String get labSlotFull;

  /// No description provided for @labSlotsLoadError.
  ///
  /// In en, this message translates to:
  /// **'Could not load the available slots.'**
  String get labSlotsLoadError;

  /// No description provided for @labTests.
  ///
  /// In en, this message translates to:
  /// **'Tests'**
  String get labTests;

  /// No description provided for @labTimezoneNote.
  ///
  /// In en, this message translates to:
  /// **'Times are the lab\'s local time ({zone}).'**
  String labTimezoneNote(String zone);

  /// No description provided for @payCheckAgain.
  ///
  /// In en, this message translates to:
  /// **'Check again'**
  String get payCheckAgain;

  /// No description provided for @payCheckFailed.
  ///
  /// In en, this message translates to:
  /// **'Could not check the payment. Please try again.'**
  String get payCheckFailed;

  /// No description provided for @payCheckLater.
  ///
  /// In en, this message translates to:
  /// **'I\'ll check later'**
  String get payCheckLater;

  /// No description provided for @payProcessingBody.
  ///
  /// In en, this message translates to:
  /// **'The payment provider hasn\'t confirmed it yet. Don\'t pay again — we\'ll update this as soon as it\'s confirmed.'**
  String get payProcessingBody;

  /// No description provided for @payProcessingTitle.
  ///
  /// In en, this message translates to:
  /// **'Payment processing'**
  String get payProcessingTitle;

  /// No description provided for @rxActionFailed.
  ///
  /// In en, this message translates to:
  /// **'Something went wrong. Please try again.'**
  String get rxActionFailed;

  /// No description provided for @rxAnyNearbyBody.
  ///
  /// In en, this message translates to:
  /// **'The first pharmacy near you to review it sends the quote.'**
  String get rxAnyNearbyBody;

  /// No description provided for @rxAnyNearbyPharmacy.
  ///
  /// In en, this message translates to:
  /// **'Any nearby pharmacy'**
  String get rxAnyNearbyPharmacy;

  /// No description provided for @rxAwaitingQuote.
  ///
  /// In en, this message translates to:
  /// **'The pharmacy is preparing your quote.'**
  String get rxAwaitingQuote;

  /// No description provided for @rxCheckoutAdd.
  ///
  /// In en, this message translates to:
  /// **'Add'**
  String get rxCheckoutAdd;

  /// No description provided for @rxCheckoutAddPhotos.
  ///
  /// In en, this message translates to:
  /// **'Or add photos of a new prescription'**
  String get rxCheckoutAddPhotos;

  /// No description provided for @rxCheckoutNeeded.
  ///
  /// In en, this message translates to:
  /// **'Some items need a prescription. Tap to attach one.'**
  String get rxCheckoutNeeded;

  /// No description provided for @rxCheckoutNeededBody.
  ///
  /// In en, this message translates to:
  /// **'Pick a prescription you\'ve uploaded or add photos. The pharmacy checks it before preparing your order.'**
  String get rxCheckoutNeededBody;

  /// No description provided for @rxCheckoutPickerEmpty.
  ///
  /// In en, this message translates to:
  /// **'No prescriptions you can use yet — add photos below.'**
  String get rxCheckoutPickerEmpty;

  /// No description provided for @rxCheckoutPickerTitle.
  ///
  /// In en, this message translates to:
  /// **'Attach a prescription'**
  String get rxCheckoutPickerTitle;

  /// No description provided for @rxCheckoutSelected.
  ///
  /// In en, this message translates to:
  /// **'{count, plural, =1{1 prescription attached} other{{count} prescriptions attached}}'**
  String rxCheckoutSelected(int count);

  /// No description provided for @rxCheckoutUploadFailed.
  ///
  /// In en, this message translates to:
  /// **'Could not upload your prescription photos. Please try again.'**
  String get rxCheckoutUploadFailed;

  /// No description provided for @rxHow3BodyQuote.
  ///
  /// In en, this message translates to:
  /// **'The pharmacy sends a quote from its shelves — you check out like any order.'**
  String get rxHow3BodyQuote;

  /// No description provided for @rxHow3Title.
  ///
  /// In en, this message translates to:
  /// **'Review the quote'**
  String get rxHow3Title;

  /// No description provided for @rxLinkedOrders.
  ///
  /// In en, this message translates to:
  /// **'Orders'**
  String get rxLinkedOrders;

  /// No description provided for @rxNotesHint.
  ///
  /// In en, this message translates to:
  /// **'e.g. I need a month\'s supply'**
  String get rxNotesHint;

  /// No description provided for @rxNotesLabel.
  ///
  /// In en, this message translates to:
  /// **'Note for the pharmacist (optional)'**
  String get rxNotesLabel;

  /// No description provided for @rxOpenPage.
  ///
  /// In en, this message translates to:
  /// **'Open prescription page'**
  String get rxOpenPage;

  /// No description provided for @rxPickerAwaitingReview.
  ///
  /// In en, this message translates to:
  /// **'Awaiting review'**
  String get rxPickerAwaitingReview;

  /// No description provided for @rxQuoteAccepted.
  ///
  /// In en, this message translates to:
  /// **'You ordered from this quote.'**
  String get rxQuoteAccepted;

  /// No description provided for @rxQuoteCheckout.
  ///
  /// In en, this message translates to:
  /// **'Review & check out'**
  String get rxQuoteCheckout;

  /// No description provided for @rxQuoteCheckoutTitle.
  ///
  /// In en, this message translates to:
  /// **'Check out quote'**
  String get rxQuoteCheckoutTitle;

  /// No description provided for @rxQuoteDecline.
  ///
  /// In en, this message translates to:
  /// **'Decline quote'**
  String get rxQuoteDecline;

  /// No description provided for @rxQuoteDeclineConfirm.
  ///
  /// In en, this message translates to:
  /// **'Decline this quote? You can still use the prescription for other orders.'**
  String get rxQuoteDeclineConfirm;

  /// No description provided for @rxQuoteDeclined.
  ///
  /// In en, this message translates to:
  /// **'Quote declined.'**
  String get rxQuoteDeclined;

  /// No description provided for @rxQuoteExpired.
  ///
  /// In en, this message translates to:
  /// **'This quote has expired.'**
  String get rxQuoteExpired;

  /// No description provided for @rxQuoteFeesNote.
  ///
  /// In en, this message translates to:
  /// **'Delivery and fees are added at checkout.'**
  String get rxQuoteFeesNote;

  /// No description provided for @rxQuoteFrom.
  ///
  /// In en, this message translates to:
  /// **'Quote from {pharmacy}'**
  String rxQuoteFrom(String pharmacy);

  /// No description provided for @rxQuoteInsteadOf.
  ///
  /// In en, this message translates to:
  /// **'Instead of {name}'**
  String rxQuoteInsteadOf(String name);

  /// No description provided for @rxQuoteItemsSubtotal.
  ///
  /// In en, this message translates to:
  /// **'Items subtotal'**
  String get rxQuoteItemsSubtotal;

  /// No description provided for @rxQuoteNotOpen.
  ///
  /// In en, this message translates to:
  /// **'This quote is no longer open.'**
  String get rxQuoteNotOpen;

  /// No description provided for @rxQuoteUnavailable.
  ///
  /// In en, this message translates to:
  /// **'Not available'**
  String get rxQuoteUnavailable;

  /// No description provided for @rxQuoteUnavailableCount.
  ///
  /// In en, this message translates to:
  /// **'{count, plural, =1{1 item isn\'t available} other{{count} items aren\'t available}}'**
  String rxQuoteUnavailableCount(int count);

  /// No description provided for @rxQuoteValidUntil.
  ///
  /// In en, this message translates to:
  /// **'Open until {date}'**
  String rxQuoteValidUntil(String date);

  /// No description provided for @rxRejectedBody.
  ///
  /// In en, this message translates to:
  /// **'The pharmacist couldn\'t accept this prescription.'**
  String get rxRejectedBody;

  /// No description provided for @rxSendTo.
  ///
  /// In en, this message translates to:
  /// **'Send to'**
  String get rxSendTo;

  /// No description provided for @rxStatusApprovedReusable.
  ///
  /// In en, this message translates to:
  /// **'Approved'**
  String get rxStatusApprovedReusable;

  /// No description provided for @rxStatusPendingReview.
  ///
  /// In en, this message translates to:
  /// **'Awaiting review'**
  String get rxStatusPendingReview;

  /// No description provided for @rxStepApproved.
  ///
  /// In en, this message translates to:
  /// **'Approved'**
  String get rxStepApproved;

  /// No description provided for @rxStepApprovedUntil.
  ///
  /// In en, this message translates to:
  /// **'Use it for orders until {date}.'**
  String rxStepApprovedUntil(String date);

  /// No description provided for @rxStepQuoteReady.
  ///
  /// In en, this message translates to:
  /// **'Quote ready'**
  String get rxStepQuoteReady;

  /// No description provided for @rxStepQuoteReadyBody.
  ///
  /// In en, this message translates to:
  /// **'Review the pharmacy\'s quote and check out.'**
  String get rxStepQuoteReadyBody;

  /// No description provided for @rxStepReview.
  ///
  /// In en, this message translates to:
  /// **'Pharmacist review'**
  String get rxStepReview;

  /// No description provided for @rxStepUploaded.
  ///
  /// In en, this message translates to:
  /// **'Uploaded'**
  String get rxStepUploaded;

  /// No description provided for @rxStepUploadedBody.
  ///
  /// In en, this message translates to:
  /// **'We\'ve received your prescription.'**
  String get rxStepUploadedBody;

  /// No description provided for @rxUploadAgain.
  ///
  /// In en, this message translates to:
  /// **'Upload again'**
  String get rxUploadAgain;

  /// No description provided for @rxUsableForOrders.
  ///
  /// In en, this message translates to:
  /// **'You can use it for your next pharmacy orders'**
  String get rxUsableForOrders;

  /// No description provided for @rxUsedUp.
  ///
  /// In en, this message translates to:
  /// **'It has been used for as many orders as it allows'**
  String get rxUsedUp;

  /// No description provided for @rxUsesLeft.
  ///
  /// In en, this message translates to:
  /// **'{count, plural, =0{No orders left} =1{1 more order} other{{count} more orders}}'**
  String rxUsesLeft(int count);

  /// No description provided for @rxValidUntil.
  ///
  /// In en, this message translates to:
  /// **'Valid until {date}'**
  String rxValidUntil(String date);

  /// No description provided for @rxYourFiles.
  ///
  /// In en, this message translates to:
  /// **'Your prescription'**
  String get rxYourFiles;

  /// No description provided for @trackingRiderAtDoor.
  ///
  /// In en, this message translates to:
  /// **'Your rider is at the door'**
  String get trackingRiderAtDoor;

  /// No description provided for @trackingRiderAtDoorBody.
  ///
  /// In en, this message translates to:
  /// **'Please meet them to collect your order.'**
  String get trackingRiderAtDoorBody;

  /// No description provided for @trackingDeliveryFailed.
  ///
  /// In en, this message translates to:
  /// **'Delivery couldn\'t be completed'**
  String get trackingDeliveryFailed;

  /// No description provided for @trackingReturningBody.
  ///
  /// In en, this message translates to:
  /// **'Your rider couldn\'t hand the order over. It\'s going back to the store — we\'ll keep you posted.'**
  String get trackingReturningBody;

  /// No description provided for @trackingReturningReason.
  ///
  /// In en, this message translates to:
  /// **'{reason}. The order is going back to the store — we\'ll keep you posted.'**
  String trackingReturningReason(String reason);

  /// No description provided for @trackingReturnedTitle.
  ///
  /// In en, this message translates to:
  /// **'Returned to the store'**
  String get trackingReturnedTitle;

  /// No description provided for @trackingReturnedBody.
  ///
  /// In en, this message translates to:
  /// **'The order couldn\'t be delivered and went back to the store. Any payment is refunded under our refund policy.'**
  String get trackingReturnedBody;

  /// No description provided for @trackingReturnedReason.
  ///
  /// In en, this message translates to:
  /// **'{reason}. The order went back to the store. Any payment is refunded under our refund policy.'**
  String trackingReturnedReason(String reason);

  /// No description provided for @trackingRxChecking.
  ///
  /// In en, this message translates to:
  /// **'Pharmacy is checking your prescription'**
  String get trackingRxChecking;

  /// No description provided for @trackingRxCheckingBody.
  ///
  /// In en, this message translates to:
  /// **'They\'ll confirm your order once the prescription is approved.'**
  String get trackingRxCheckingBody;

  /// No description provided for @trackingRxRejected.
  ///
  /// In en, this message translates to:
  /// **'Prescription not accepted'**
  String get trackingRxRejected;

  /// No description provided for @trackingRxRejectedBody.
  ///
  /// In en, this message translates to:
  /// **'The pharmacy couldn\'t accept the prescription for this order.'**
  String get trackingRxRejectedBody;

  /// No description provided for @ordersDeliveryFailed.
  ///
  /// In en, this message translates to:
  /// **'Delivery failed · going back to the store'**
  String get ordersDeliveryFailed;

  /// No description provided for @parcelMyParcels.
  ///
  /// In en, this message translates to:
  /// **'My parcels'**
  String get parcelMyParcels;

  /// No description provided for @parcelHistoryTitle.
  ///
  /// In en, this message translates to:
  /// **'My parcels'**
  String get parcelHistoryTitle;

  /// No description provided for @parcelHistoryEmptyTitle.
  ///
  /// In en, this message translates to:
  /// **'No parcels yet'**
  String get parcelHistoryEmptyTitle;

  /// No description provided for @parcelHistoryEmptyBody.
  ///
  /// In en, this message translates to:
  /// **'Send something across town and track it here.'**
  String get parcelHistoryEmptyBody;

  /// No description provided for @parcelHistoryLoadFailed.
  ///
  /// In en, this message translates to:
  /// **'We couldn\'t load your parcels.'**
  String get parcelHistoryLoadFailed;

  /// No description provided for @parcelPayment.
  ///
  /// In en, this message translates to:
  /// **'Payment'**
  String get parcelPayment;

  /// No description provided for @parcelPayCashPickup.
  ///
  /// In en, this message translates to:
  /// **'Cash at pickup'**
  String get parcelPayCashPickup;

  /// No description provided for @parcelPayCashPickupHint.
  ///
  /// In en, this message translates to:
  /// **'You pay the courier when they collect it'**
  String get parcelPayCashPickupHint;

  /// No description provided for @parcelPayCashDropoff.
  ///
  /// In en, this message translates to:
  /// **'Cash on delivery'**
  String get parcelPayCashDropoff;

  /// No description provided for @parcelPayCashDropoffHint.
  ///
  /// In en, this message translates to:
  /// **'The receiver pays the courier at the door'**
  String get parcelPayCashDropoffHint;

  /// No description provided for @parcelPayWallet.
  ///
  /// In en, this message translates to:
  /// **'Wallet'**
  String get parcelPayWallet;

  /// No description provided for @parcelPayWalletHint.
  ///
  /// In en, this message translates to:
  /// **'Paid now from your wallet balance'**
  String get parcelPayWalletHint;

  /// No description provided for @parcelPayCard.
  ///
  /// In en, this message translates to:
  /// **'Card'**
  String get parcelPayCard;

  /// No description provided for @parcelPayCardHint.
  ///
  /// In en, this message translates to:
  /// **'Pay now — we find a courier as soon as it\'s paid'**
  String get parcelPayCardHint;

  /// No description provided for @parcelReceiver.
  ///
  /// In en, this message translates to:
  /// **'Receiver'**
  String get parcelReceiver;

  /// No description provided for @parcelReceiverAdd.
  ///
  /// In en, this message translates to:
  /// **'Add the receiver\'s name and phone'**
  String get parcelReceiverAdd;

  /// No description provided for @parcelReceiverName.
  ///
  /// In en, this message translates to:
  /// **'Receiver\'s name'**
  String get parcelReceiverName;

  /// No description provided for @parcelReceiverPhone.
  ///
  /// In en, this message translates to:
  /// **'Receiver\'s phone'**
  String get parcelReceiverPhone;

  /// No description provided for @parcelReceiverPhoneRequired.
  ///
  /// In en, this message translates to:
  /// **'Add the receiver\'s phone — they pay the courier'**
  String get parcelReceiverPhoneRequired;

  /// No description provided for @parcelReceiverSave.
  ///
  /// In en, this message translates to:
  /// **'Save'**
  String get parcelReceiverSave;

  /// No description provided for @parcelStatusAwaitingPayment.
  ///
  /// In en, this message translates to:
  /// **'Waiting for your payment'**
  String get parcelStatusAwaitingPayment;

  /// No description provided for @parcelAwaitingPaymentBody.
  ///
  /// In en, this message translates to:
  /// **'Pay to send your parcel; we find a courier as soon as it\'s paid.'**
  String get parcelAwaitingPaymentBody;

  /// No description provided for @parcelPayNow.
  ///
  /// In en, this message translates to:
  /// **'Pay now'**
  String get parcelPayNow;

  /// No description provided for @parcelPaymentFailed.
  ///
  /// In en, this message translates to:
  /// **'The payment wasn\'t completed. Try again or choose another way to pay.'**
  String get parcelPaymentFailed;

  /// No description provided for @parcelStatusReturned.
  ///
  /// In en, this message translates to:
  /// **'Your parcel was returned to the pickup address'**
  String get parcelStatusReturned;

  /// No description provided for @parcelReturningTitle.
  ///
  /// In en, this message translates to:
  /// **'Your parcel is coming back'**
  String get parcelReturningTitle;

  /// No description provided for @parcelReturningBody.
  ///
  /// In en, this message translates to:
  /// **'The courier couldn\'t deliver it and is bringing it back to the pickup address.'**
  String get parcelReturningBody;

  /// No description provided for @parcelFailedReason.
  ///
  /// In en, this message translates to:
  /// **'Delivery failed: {reason}'**
  String parcelFailedReason(String reason);

  /// No description provided for @parcelCourierAtDoor.
  ///
  /// In en, this message translates to:
  /// **'The courier is at the drop-off'**
  String get parcelCourierAtDoor;

  /// No description provided for @parcelCancel.
  ///
  /// In en, this message translates to:
  /// **'Cancel request'**
  String get parcelCancel;

  /// No description provided for @parcelCancelConfirmTitle.
  ///
  /// In en, this message translates to:
  /// **'Cancel this parcel?'**
  String get parcelCancelConfirmTitle;

  /// No description provided for @parcelCancelConfirmBody.
  ///
  /// In en, this message translates to:
  /// **'The courier won\'t collect it. Anything you paid is refunded.'**
  String get parcelCancelConfirmBody;

  /// No description provided for @parcelCancelKeep.
  ///
  /// In en, this message translates to:
  /// **'Keep it'**
  String get parcelCancelKeep;

  /// No description provided for @parcelCancelled.
  ///
  /// In en, this message translates to:
  /// **'Parcel request cancelled.'**
  String get parcelCancelled;

  /// No description provided for @parcelCancelFailed.
  ///
  /// In en, this message translates to:
  /// **'We couldn\'t cancel the request. Try again.'**
  String get parcelCancelFailed;

  /// No description provided for @parcelCallCourier.
  ///
  /// In en, this message translates to:
  /// **'Call the courier'**
  String get parcelCallCourier;

  /// No description provided for @parcelStepRequested.
  ///
  /// In en, this message translates to:
  /// **'Requested'**
  String get parcelStepRequested;

  /// No description provided for @parcelStepAssigned.
  ///
  /// In en, this message translates to:
  /// **'Courier assigned'**
  String get parcelStepAssigned;

  /// No description provided for @parcelStepPickedUp.
  ///
  /// In en, this message translates to:
  /// **'Picked up'**
  String get parcelStepPickedUp;

  /// No description provided for @parcelStepDelivered.
  ///
  /// In en, this message translates to:
  /// **'Delivered'**
  String get parcelStepDelivered;

  /// No description provided for @parcelRefunded.
  ///
  /// In en, this message translates to:
  /// **'{amount} was refunded.'**
  String parcelRefunded(String amount);

  /// No description provided for @parcelGetHelp.
  ///
  /// In en, this message translates to:
  /// **'Get help'**
  String get parcelGetHelp;

  /// No description provided for @supportTicketsTitle.
  ///
  /// In en, this message translates to:
  /// **'My support requests'**
  String get supportTicketsTitle;

  /// No description provided for @supportNewTicket.
  ///
  /// In en, this message translates to:
  /// **'New request'**
  String get supportNewTicket;

  /// No description provided for @supportTicketsEmptyTitle.
  ///
  /// In en, this message translates to:
  /// **'No support requests yet'**
  String get supportTicketsEmptyTitle;

  /// No description provided for @supportTicketsEmptyBody.
  ///
  /// In en, this message translates to:
  /// **'Ask us about an order, a parcel, a payment or your account — we reply right here.'**
  String get supportTicketsEmptyBody;

  /// No description provided for @supportLoadFailed.
  ///
  /// In en, this message translates to:
  /// **'We couldn\'t load this. Check your connection and try again.'**
  String get supportLoadFailed;

  /// No description provided for @supportNewTitle.
  ///
  /// In en, this message translates to:
  /// **'Contact support'**
  String get supportNewTitle;

  /// No description provided for @supportWhatAbout.
  ///
  /// In en, this message translates to:
  /// **'What is it about?'**
  String get supportWhatAbout;

  /// No description provided for @supportMessageLabel.
  ///
  /// In en, this message translates to:
  /// **'Describe the problem'**
  String get supportMessageLabel;

  /// No description provided for @supportMessageHint.
  ///
  /// In en, this message translates to:
  /// **'Tell us what happened. Photos help.'**
  String get supportMessageHint;

  /// No description provided for @supportAddPhoto.
  ///
  /// In en, this message translates to:
  /// **'Add photo'**
  String get supportAddPhoto;

  /// No description provided for @supportRemovePhoto.
  ///
  /// In en, this message translates to:
  /// **'Remove photo'**
  String get supportRemovePhoto;

  /// No description provided for @supportSend.
  ///
  /// In en, this message translates to:
  /// **'Send'**
  String get supportSend;

  /// No description provided for @supportSendRequest.
  ///
  /// In en, this message translates to:
  /// **'Send request'**
  String get supportSendRequest;

  /// No description provided for @supportMessageTooShort.
  ///
  /// In en, this message translates to:
  /// **'Please write a little more so we can help.'**
  String get supportMessageTooShort;

  /// No description provided for @supportChooseCategory.
  ///
  /// In en, this message translates to:
  /// **'Choose what your request is about.'**
  String get supportChooseCategory;

  /// No description provided for @supportPhotoFailed.
  ///
  /// In en, this message translates to:
  /// **'We couldn\'t upload a photo. Remove it or try again.'**
  String get supportPhotoFailed;

  /// No description provided for @supportSendFailed.
  ///
  /// In en, this message translates to:
  /// **'We couldn\'t send that. Try again.'**
  String get supportSendFailed;

  /// No description provided for @supportAboutOrder.
  ///
  /// In en, this message translates to:
  /// **'About order {number}'**
  String supportAboutOrder(String number);

  /// No description provided for @supportAboutParcel.
  ///
  /// In en, this message translates to:
  /// **'About parcel {number}'**
  String supportAboutParcel(String number);

  /// No description provided for @supportReplyHint.
  ///
  /// In en, this message translates to:
  /// **'Write a reply…'**
  String get supportReplyHint;

  /// No description provided for @supportClose.
  ///
  /// In en, this message translates to:
  /// **'Close'**
  String get supportClose;

  /// No description provided for @supportReopen.
  ///
  /// In en, this message translates to:
  /// **'Reopen'**
  String get supportReopen;

  /// No description provided for @supportClosedNote.
  ///
  /// In en, this message translates to:
  /// **'This request is closed. Reopen it if you still need help.'**
  String get supportClosedNote;

  /// No description provided for @supportCloseConfirm.
  ///
  /// In en, this message translates to:
  /// **'Close this request? You can reopen it later if you still need help.'**
  String get supportCloseConfirm;

  /// No description provided for @supportYou.
  ///
  /// In en, this message translates to:
  /// **'You'**
  String get supportYou;

  /// No description provided for @supportAgent.
  ///
  /// In en, this message translates to:
  /// **'Support'**
  String get supportAgent;

  /// No description provided for @supportStatusOpen.
  ///
  /// In en, this message translates to:
  /// **'Waiting for support'**
  String get supportStatusOpen;

  /// No description provided for @supportStatusPending.
  ///
  /// In en, this message translates to:
  /// **'Support replied'**
  String get supportStatusPending;

  /// No description provided for @supportStatusResolved.
  ///
  /// In en, this message translates to:
  /// **'Resolved'**
  String get supportStatusResolved;

  /// No description provided for @supportStatusClosed.
  ///
  /// In en, this message translates to:
  /// **'Closed'**
  String get supportStatusClosed;

  /// No description provided for @supportMaxPhotos.
  ///
  /// In en, this message translates to:
  /// **'You can add up to {count} photos.'**
  String supportMaxPhotos(int count);

  /// No description provided for @helpWriteToUs.
  ///
  /// In en, this message translates to:
  /// **'Write to us'**
  String get helpWriteToUs;

  /// No description provided for @helpWriteToUsBody.
  ///
  /// In en, this message translates to:
  /// **'Send a request with photos; we reply in the app.'**
  String get helpWriteToUsBody;

  /// No description provided for @helpMyTickets.
  ///
  /// In en, this message translates to:
  /// **'My support requests'**
  String get helpMyTickets;

  /// No description provided for @helpMyTicketsBody.
  ///
  /// In en, this message translates to:
  /// **'Your requests and our replies'**
  String get helpMyTicketsBody;

  /// No description provided for @helpUnreadReplies.
  ///
  /// In en, this message translates to:
  /// **'{count, plural, =1{1 new reply from support} other{{count} new replies from support}}'**
  String helpUnreadReplies(int count);

  /// No description provided for @checkoutTaxIncluded.
  ///
  /// In en, this message translates to:
  /// **'Includes {tax}'**
  String checkoutTaxIncluded(String tax);

  /// No description provided for @navOrders.
  ///
  /// In en, this message translates to:
  /// **'Orders'**
  String get navOrders;

  /// No description provided for @errorRequestTimeout.
  ///
  /// In en, this message translates to:
  /// **'This is taking too long. Check your connection and try again.'**
  String get errorRequestTimeout;

  /// No description provided for @errorWriteTimeout.
  ///
  /// In en, this message translates to:
  /// **'The server didn\'t answer in time. Check your connection. If you were placing an order or paying, check My orders before trying again.'**
  String get errorWriteTimeout;

  /// No description provided for @paymentWalletConverted.
  ///
  /// In en, this message translates to:
  /// **'≈ {amount} from your wallet'**
  String paymentWalletConverted(String amount);

  /// No description provided for @paymentWalletOtherCurrency.
  ///
  /// In en, this message translates to:
  /// **'Your wallet is in another currency and can\'t pay this order.'**
  String get paymentWalletOtherCurrency;

  /// No description provided for @checkoutRiderNoteTitle.
  ///
  /// In en, this message translates to:
  /// **'Note for the rider'**
  String get checkoutRiderNoteTitle;

  /// No description provided for @checkoutRiderNoteHint.
  ///
  /// In en, this message translates to:
  /// **'Gate code, landmark, where to leave it (optional)'**
  String get checkoutRiderNoteHint;

  /// No description provided for @paymentApplePay.
  ///
  /// In en, this message translates to:
  /// **'Apple Pay'**
  String get paymentApplePay;

  /// No description provided for @paymentGooglePay.
  ///
  /// In en, this message translates to:
  /// **'Google Pay'**
  String get paymentGooglePay;

  /// No description provided for @paymentPaidFromWallet.
  ///
  /// In en, this message translates to:
  /// **'Paid from wallet: {amount}'**
  String paymentPaidFromWallet(String amount);

  /// No description provided for @paymentPaidFromWalletConverted.
  ///
  /// In en, this message translates to:
  /// **'Paid from wallet: {amount} (≈ {total} at {rate})'**
  String paymentPaidFromWalletConverted(
      String amount, String total, String rate);

  /// No description provided for @walletConvertedFrom.
  ///
  /// In en, this message translates to:
  /// **'{amount} converted'**
  String walletConvertedFrom(String amount);

  /// No description provided for @patientEditTitle.
  ///
  /// In en, this message translates to:
  /// **'Edit family member'**
  String get patientEditTitle;

  /// No description provided for @patientSave.
  ///
  /// In en, this message translates to:
  /// **'Save'**
  String get patientSave;

  /// No description provided for @patientRemove.
  ///
  /// In en, this message translates to:
  /// **'Remove from family'**
  String get patientRemove;

  /// No description provided for @patientSaveFailed.
  ///
  /// In en, this message translates to:
  /// **'Could not save this change. Please try again.'**
  String get patientSaveFailed;

  /// No description provided for @rxCheckoutLimits.
  ///
  /// In en, this message translates to:
  /// **'Up to {prescriptions} prescriptions and {files} photos or files per order.'**
  String rxCheckoutLimits(int prescriptions, int files);

  /// No description provided for @labPackageTestCount.
  ///
  /// In en, this message translates to:
  /// **'{count, plural, =1{1 test} other{{count} tests}}'**
  String labPackageTestCount(int count);

  /// No description provided for @labPackageSave.
  ///
  /// In en, this message translates to:
  /// **'Save {amount}'**
  String labPackageSave(String amount);

  /// No description provided for @labPackageSeparately.
  ///
  /// In en, this message translates to:
  /// **'{amount} if booked separately'**
  String labPackageSeparately(String amount);

  /// No description provided for @labPackageOverlap.
  ///
  /// In en, this message translates to:
  /// **'This package shares tests with {package}. Remove that one first.'**
  String labPackageOverlap(String package);

  /// No description provided for @labIncludedIn.
  ///
  /// In en, this message translates to:
  /// **'Included in {package}'**
  String labIncludedIn(String package);

  /// No description provided for @labIncludedTests.
  ///
  /// In en, this message translates to:
  /// **'Included tests'**
  String get labIncludedTests;

  /// No description provided for @settingsPushBlockedBySystem.
  ///
  /// In en, this message translates to:
  /// **'Turned off in your phone settings. Tap to open them.'**
  String get settingsPushBlockedBySystem;

  /// Short mark at the foot of a product card from the platform's official store
  ///
  /// In en, this message translates to:
  /// **'Official'**
  String get cardOfficialBadge;

  /// Low-stock signal under a product price
  ///
  /// In en, this message translates to:
  /// **'Only {count} left'**
  String cardOnlyLeft(int count);

  /// Restaurant menu block of the dishes ordered most in the last 30 days
  ///
  /// In en, this message translates to:
  /// **'Bestsellers'**
  String get foodBestsellers;

  /// Title of the restaurant menu section index sheet, and heading for dishes without a section
  ///
  /// In en, this message translates to:
  /// **'Menu'**
  String get foodMenuIndexTitle;

  /// Accessibility label of the menu-index button beside the restaurant's section tabs
  ///
  /// In en, this message translates to:
  /// **'Browse menu sections'**
  String get foodMenuIndexOpen;

  /// Guest mode: heading of the sign-in card on the Account tab
  ///
  /// In en, this message translates to:
  /// **'Sign in for the full experience'**
  String get guestSignInTitle;

  /// Guest mode: what an account adds
  ///
  /// In en, this message translates to:
  /// **'Track orders, save addresses and favourites, and use your wallet.'**
  String get guestSignInBody;

  /// Guest mode: button that opens sign-in
  ///
  /// In en, this message translates to:
  /// **'Sign in or sign up'**
  String get guestSignInButton;

  /// Guest mode: Orders tab heading
  ///
  /// In en, this message translates to:
  /// **'Your orders live here'**
  String get guestOrdersTitle;

  /// Guest mode: Orders tab text
  ///
  /// In en, this message translates to:
  /// **'Sign in to place orders, track them live and reorder in a tap.'**
  String get guestOrdersBody;

  /// Guest mode: link on the first location screen for customers who already have an account
  ///
  /// In en, this message translates to:
  /// **'Sign in'**
  String get guestHaveAccount;

  /// Checkout card title above the doorstep tiles and the rider note
  ///
  /// In en, this message translates to:
  /// **'Delivery instructions'**
  String get checkoutInstructionsTitle;

  /// Checkout doorstep tile
  ///
  /// In en, this message translates to:
  /// **'Leave at my door'**
  String get checkoutInstructionLeaveAtDoor;

  /// Checkout doorstep tile
  ///
  /// In en, this message translates to:
  /// **'Don\'t ring the bell'**
  String get checkoutInstructionNoDoorbell;

  /// Checkout doorstep tile
  ///
  /// In en, this message translates to:
  /// **'Call when you arrive'**
  String get checkoutInstructionCallOnArrival;

  /// Checkout doorstep tile (security desk or reception)
  ///
  /// In en, this message translates to:
  /// **'Leave with security'**
  String get checkoutInstructionLeaveWithSecurity;

  /// Checkout card title above the bill lines
  ///
  /// In en, this message translates to:
  /// **'Payment summary'**
  String get checkoutSummaryTitle;

  /// Checkout savings line under the total
  ///
  /// In en, this message translates to:
  /// **'You\'re saving {amount} on this order'**
  String checkoutYouSave(String amount);

  /// Green tab above the checkout total
  ///
  /// In en, this message translates to:
  /// **'{amount} saved!'**
  String checkoutSavedTab(String amount);

  /// Inline star prompt on a delivered order card
  ///
  /// In en, this message translates to:
  /// **'What would you rate it?'**
  String get ordersRatePrompt;

  /// Accessibility label of one inline rating star
  ///
  /// In en, this message translates to:
  /// **'{count, plural, =1{Rate 1 star} other{Rate {count} stars}}'**
  String ordersRateStars(int count);

  /// Big rating prompt at the top of a delivered order
  ///
  /// In en, this message translates to:
  /// **'How was your order?'**
  String get trackingRateHero;

  /// Accessibility label of the copyable order number in the order screen title
  ///
  /// In en, this message translates to:
  /// **'Copy order number'**
  String get trackingCopyNumber;

  /// Restaurant info card stat label above the store's minimum order
  ///
  /// In en, this message translates to:
  /// **'Min. order'**
  String get foodMinOrder;

  /// Basket bar under the store's minimum order
  ///
  /// In en, this message translates to:
  /// **'Add {amount} more to place your order'**
  String foodAddMoreToOrder(String amount);

  /// Basket bar button while below the store's minimum order (opens the basket, not checkout)
  ///
  /// In en, this message translates to:
  /// **'View basket'**
  String get cartViewBasket;

  /// Basket screen message above a disabled checkout button
  ///
  /// In en, this message translates to:
  /// **'Add {amount} more to reach {store}\'s minimum order'**
  String cartBelowMinimum(String amount, String store);

  /// Store list sort dropdown chip and sheet title
  ///
  /// In en, this message translates to:
  /// **'Sort'**
  String get storeSortTitle;

  /// Store list default order (the screen editor's)
  ///
  /// In en, this message translates to:
  /// **'Recommended'**
  String get storeSortRecommended;

  /// Store list sort option
  ///
  /// In en, this message translates to:
  /// **'Top rated'**
  String get storeSortRating;

  /// Store list sort option
  ///
  /// In en, this message translates to:
  /// **'Fastest delivery'**
  String get storeSortEta;

  /// Store list sort option
  ///
  /// In en, this message translates to:
  /// **'Nearest'**
  String get storeSortDistance;

  /// Store list sort option
  ///
  /// In en, this message translates to:
  /// **'Newest'**
  String get storeSortNewest;

  /// Store list sort option
  ///
  /// In en, this message translates to:
  /// **'Most popular'**
  String get storeSortPopular;

  /// Store list cuisines dropdown chip and sheet title
  ///
  /// In en, this message translates to:
  /// **'Cuisines'**
  String get storeCuisines;

  /// Accessibility label of the store list's list toggle
  ///
  /// In en, this message translates to:
  /// **'List view'**
  String get storeListView;

  /// Accessibility label of the store list's grid toggle
  ///
  /// In en, this message translates to:
  /// **'Grid view'**
  String get storeGridView;

  /// Expands a product name cut at two lines
  ///
  /// In en, this message translates to:
  /// **'more'**
  String get productShowMore;

  /// Product page card of the store's offers
  ///
  /// In en, this message translates to:
  /// **'Offers'**
  String get productOffersTitle;

  /// Voucher code under an offer on the product page
  ///
  /// In en, this message translates to:
  /// **'Code: {code}'**
  String productOfferCode(String code);

  /// Product page delivery promise card title
  ///
  /// In en, this message translates to:
  /// **'Delivery'**
  String get productDeliveryTitle;

  /// Delivery promise
  ///
  /// In en, this message translates to:
  /// **'Arrives in {eta}'**
  String productArrivesIn(String eta);

  /// Delivery promise with the store name
  ///
  /// In en, this message translates to:
  /// **'Arrives in {eta} from {store}'**
  String productArrivesInFrom(String eta, String store);

  /// Product page delivery card when the store closes within 90 minutes
  ///
  /// In en, this message translates to:
  /// **'Order within {minutes} min — the store closes soon'**
  String productOrderWithin(int minutes);

  /// Search field at the top of the filter sheet
  ///
  /// In en, this message translates to:
  /// **'Search across filters'**
  String get searchFilterSearchHint;

  /// Filter sheet search with no matching category or store
  ///
  /// In en, this message translates to:
  /// **'No filter matches that'**
  String get searchFilterNoMatch;

  /// Filter sheet rail entry
  ///
  /// In en, this message translates to:
  /// **'Rating'**
  String get searchRating;

  /// Rating floor tile, e.g. 4.5+
  ///
  /// In en, this message translates to:
  /// **'{rating}+'**
  String searchRatingAtLeast(String rating);

  /// Filter sheet rail entry: on sale, free delivery, in stock
  ///
  /// In en, this message translates to:
  /// **'Deals & delivery'**
  String get searchDealsDelivery;

  /// Filter: only discounted items
  ///
  /// In en, this message translates to:
  /// **'On sale'**
  String get searchOnSale;

  /// Filter sheet rail entry
  ///
  /// In en, this message translates to:
  /// **'Category'**
  String get searchCategory;

  /// Filter sheet rail entry
  ///
  /// In en, this message translates to:
  /// **'Store'**
  String get searchStore;

  /// Sort option
  ///
  /// In en, this message translates to:
  /// **'Price: low to high'**
  String get searchSortPriceLow;

  /// Sort option
  ///
  /// In en, this message translates to:
  /// **'Price: high to low'**
  String get searchSortPriceHigh;

  /// Hint under the price fields
  ///
  /// In en, this message translates to:
  /// **'Prices here run from {min} to {max}'**
  String searchPriceRange(String min, String max);

  /// Checkout warning when the phone is over 2 km from the delivery address
  ///
  /// In en, this message translates to:
  /// **'You seem far from this address'**
  String get checkoutFarFromAddress;

  /// Checkout card title
  ///
  /// In en, this message translates to:
  /// **'Receiver details'**
  String get checkoutReceiverTitle;

  /// Checkout: order for someone else
  ///
  /// In en, this message translates to:
  /// **'Change receiver'**
  String get checkoutChangeReceiver;

  /// Checkout field
  ///
  /// In en, this message translates to:
  /// **'Receiver\'s name'**
  String get checkoutReceiverName;

  /// Checkout field
  ///
  /// In en, this message translates to:
  /// **'Receiver\'s phone'**
  String get checkoutReceiverPhone;

  /// Checkout: back to receiving the order yourself
  ///
  /// In en, this message translates to:
  /// **'Use my details'**
  String get checkoutUseMyDetails;

  /// Checkout error when ordering for someone else without their details
  ///
  /// In en, this message translates to:
  /// **'Add the receiver\'s name and phone number'**
  String get checkoutReceiverMissing;

  /// Bottom navigation tab: the Offers page (coupons, deals, stores with offers)
  ///
  /// In en, this message translates to:
  /// **'Offers'**
  String get navOffers;

  /// Search field placeholder on the Offers tab
  ///
  /// In en, this message translates to:
  /// **'Search deals'**
  String get offersSearchHint;

  /// Offers tab empty state title when nothing is on offer
  ///
  /// In en, this message translates to:
  /// **'No offers right now'**
  String get offersEmptyTitle;

  /// Offers tab empty state body
  ///
  /// In en, this message translates to:
  /// **'New coupons and deals near you will show up here. Check back soon.'**
  String get offersEmptyBody;

  /// Search filter: products at their lowest price of the last 30 days
  ///
  /// In en, this message translates to:
  /// **'Lowest price in 30 days'**
  String get searchPriceDrop;

  /// Sort option: best-selling products first
  ///
  /// In en, this message translates to:
  /// **'Best sellers'**
  String get searchSortPopular;

  /// Product page line: the current price is the lowest of the last 30 days
  ///
  /// In en, this message translates to:
  /// **'Lowest price in 30 days'**
  String get productLowestIn30Days;

  /// Product page card title: product specifications
  ///
  /// In en, this message translates to:
  /// **'Specifications'**
  String get productSpecsTitle;

  /// Expands the specifications table
  ///
  /// In en, this message translates to:
  /// **'Show all {count}'**
  String productSpecsShowAll(int count);

  /// Collapses the specifications table
  ///
  /// In en, this message translates to:
  /// **'Show less'**
  String get productSpecsShowLess;

  /// Product page rank row prefix, before e.g. '#3 in Pizza'
  ///
  /// In en, this message translates to:
  /// **'Best seller'**
  String get productBestSeller;

  /// Checkout savings banner button: apply the suggested code
  ///
  /// In en, this message translates to:
  /// **'Apply'**
  String get checkoutUpsellApply;

  /// Checkout card title: when to deliver
  ///
  /// In en, this message translates to:
  /// **'Delivery time'**
  String get checkoutDeliveryTimeTitle;

  /// Delivery time option: as soon as possible
  ///
  /// In en, this message translates to:
  /// **'ASAP'**
  String get checkoutDeliverNow;

  /// Subtitle when ASAP isn't possible because the store is closed
  ///
  /// In en, this message translates to:
  /// **'The store is closed right now'**
  String get checkoutDeliverNowClosed;

  /// ASAP subtitle with the promised minutes
  ///
  /// In en, this message translates to:
  /// **'About {minutes} min'**
  String checkoutDeliverNowEta(int minutes);

  /// Delivery time option: pick a slot
  ///
  /// In en, this message translates to:
  /// **'Schedule'**
  String get checkoutSchedule;

  /// Schedule option subtitle before a slot is picked
  ///
  /// In en, this message translates to:
  /// **'Pick a delivery time'**
  String get checkoutSchedulePick;

  /// Slot picker sheet title
  ///
  /// In en, this message translates to:
  /// **'Choose a delivery time'**
  String get checkoutScheduleTitle;

  /// Order card / tracking: the booked slot, e.g. 'Scheduled · Tomorrow, 9:00 – 9:30 AM'
  ///
  /// In en, this message translates to:
  /// **'Scheduled · {slot}'**
  String ordersScheduledFor(String slot);

  /// Store closed banner body when the store takes scheduled orders
  ///
  /// In en, this message translates to:
  /// **'You can still order now and pick a delivery time for when it opens.'**
  String get hoursScheduleNote;

  /// Short tag on a sponsored (paid) store or product card
  ///
  /// In en, this message translates to:
  /// **'Ad'**
  String get adTag;

  /// Voucher fact label: the minimum order
  ///
  /// In en, this message translates to:
  /// **'Min. spend'**
  String get screenMinSpend;

  /// Voucher fact label: when it ends
  ///
  /// In en, this message translates to:
  /// **'Expires'**
  String get screenExpiresLabel;

  /// Carts header line: number of stores, each delivered on its own
  ///
  /// In en, this message translates to:
  /// **'{count, plural, =1{1 store} other{{count} stores}} · each delivers separately'**
  String cartStoresSeparate(int count);

  /// Carts header link: empty every cart
  ///
  /// In en, this message translates to:
  /// **'Clear all'**
  String get cartClearAll;

  /// Confirm dialog title before emptying every cart
  ///
  /// In en, this message translates to:
  /// **'Clear all carts?'**
  String get cartClearAllTitle;

  /// Confirm dialog body before emptying every cart
  ///
  /// In en, this message translates to:
  /// **'Every item in every cart will be removed.'**
  String get cartClearAllBody;

  /// Cart card menu action: delete this store's cart
  ///
  /// In en, this message translates to:
  /// **'Remove this cart'**
  String get cartRemoveCart;

  /// Accessibility label of a cart card's ⋯ menu
  ///
  /// In en, this message translates to:
  /// **'Cart options'**
  String get cartOptions;

  /// Cart card button when the minimum order isn't met
  ///
  /// In en, this message translates to:
  /// **'Add items'**
  String get cartAddItems;

  /// Cart card: how much more reaches the store's minimum order
  ///
  /// In en, this message translates to:
  /// **'Add {amount} more to reach the {minimum} minimum'**
  String cartMinOrderRemaining(String amount, String minimum);

  /// Closed store cart: order now for later
  ///
  /// In en, this message translates to:
  /// **'Schedule for later'**
  String get cartScheduleLater;

  /// Checkout section title: choose a payment method
  ///
  /// In en, this message translates to:
  /// **'Pay with'**
  String get checkoutPayWith;

  /// Small label above the receiver's name
  ///
  /// In en, this message translates to:
  /// **'Receiver'**
  String get checkoutReceiver;

  /// Instruction tile: add a note for the rider
  ///
  /// In en, this message translates to:
  /// **'Add a note'**
  String get checkoutAddNote;

  /// Instruction tile once a rider note is written
  ///
  /// In en, this message translates to:
  /// **'Note added'**
  String get checkoutNoteAdded;

  /// Checkout section title for promo codes
  ///
  /// In en, this message translates to:
  /// **'Vouchers'**
  String get checkoutVouchers;

  /// Voucher rail tile: type a promo code
  ///
  /// In en, this message translates to:
  /// **'Add code'**
  String get checkoutAddCode;

  /// Corner tag on the voucher that is applied
  ///
  /// In en, this message translates to:
  /// **'Applied'**
  String get checkoutVoucherApplied;

  /// Corner tag on a better voucher the server suggests
  ///
  /// In en, this message translates to:
  /// **'Best offer'**
  String get checkoutBestOffer;

  /// Voucher fact label: the discount amount
  ///
  /// In en, this message translates to:
  /// **'You save'**
  String get checkoutYouSaveLabel;

  /// Order summary strip: everything saved
  ///
  /// In en, this message translates to:
  /// **'Total savings'**
  String get checkoutTotalSavings;

  /// Order summary: the amount to pay
  ///
  /// In en, this message translates to:
  /// **'Order total'**
  String get checkoutOrderTotal;

  /// Tip panel above the pay button
  ///
  /// In en, this message translates to:
  /// **'Make your rider\'s day'**
  String get checkoutTipDockTitle;

  /// Tip panel subtitle
  ///
  /// In en, this message translates to:
  /// **'The whole tip goes to your rider.'**
  String get checkoutTipDockBody;

  /// Accessibility label: close the tip panel
  ///
  /// In en, this message translates to:
  /// **'Hide tips'**
  String get checkoutHideTips;

  /// Accessibility label of the Apple Pay button
  ///
  /// In en, this message translates to:
  /// **'Pay with Apple Pay'**
  String get checkoutPayWithApplePay;

  /// Accessibility label of the Google Pay button
  ///
  /// In en, this message translates to:
  /// **'Pay with Google Pay'**
  String get checkoutPayWithGooglePay;

  /// Tip chip that opens a custom amount
  ///
  /// In en, this message translates to:
  /// **'Custom'**
  String get checkoutTipCustom;

  /// Checkout row that opens the vouchers sheet
  ///
  /// In en, this message translates to:
  /// **'Add a voucher'**
  String get checkoutAddVoucher;

  /// Checkout voucher row subtitle when nothing is applied
  ///
  /// In en, this message translates to:
  /// **'Enter a code or pick an offer'**
  String get checkoutVoucherHint;

  /// Checkout voucher row: the discount of the applied code
  ///
  /// In en, this message translates to:
  /// **'You save {amount}'**
  String checkoutYouSaveAmount(String amount);

  /// Saved address label for the spot the customer used their location at
  ///
  /// In en, this message translates to:
  /// **'Current location'**
  String get addressLabelCurrent;

  /// Address row note: we don't deliver there
  ///
  /// In en, this message translates to:
  /// **'Outside our delivery area'**
  String get homeAddressOutOfArea;

  /// Address row note: the address has no map pin yet
  ///
  /// In en, this message translates to:
  /// **'Add a pin to deliver here'**
  String get homeAddressAddPin;

  /// Badge on the address the app delivers to now
  ///
  /// In en, this message translates to:
  /// **'Delivering here'**
  String get homeAddressDeliveringHere;

  /// Accessibility label: edit a saved address
  ///
  /// In en, this message translates to:
  /// **'Edit address'**
  String get homeAddressEdit;

  /// Address form field: building or tower name
  ///
  /// In en, this message translates to:
  /// **'Building / tower (optional)'**
  String get addressBuildingLabel;

  /// Address form field example
  ///
  /// In en, this message translates to:
  /// **'Al Noor Tower'**
  String get addressBuildingHint;

  /// Address form field: floor
  ///
  /// In en, this message translates to:
  /// **'Floor'**
  String get addressFloorLabel;

  /// Address form field: flat / apartment number
  ///
  /// In en, this message translates to:
  /// **'Flat / unit'**
  String get addressFlatLabel;

  /// Address form field: anything else about the address
  ///
  /// In en, this message translates to:
  /// **'Street details (optional)'**
  String get addressMoreDetailsLabel;

  /// Map screen title: place the delivery pin
  ///
  /// In en, this message translates to:
  /// **'Set the delivery pin'**
  String get addressPinTitle;

  /// Address form row that opens the map
  ///
  /// In en, this message translates to:
  /// **'Adjust pin on map'**
  String get addressPinAdjust;

  /// Address form row when no pin yet
  ///
  /// In en, this message translates to:
  /// **'Set pin on map'**
  String get addressPinSet;

  /// Address form row subtitle
  ///
  /// In en, this message translates to:
  /// **'Riders go to the exact pin'**
  String get addressPinHelp;

  /// Map screen button
  ///
  /// In en, this message translates to:
  /// **'Confirm location'**
  String get addressPinConfirm;

  /// Address form example for the street details field
  ///
  /// In en, this message translates to:
  /// **'Near the mosque, Gate 2'**
  String get addressStreetDetailsHint;

  /// No description provided for @walletBalanceHint.
  ///
  /// In en, this message translates to:
  /// **'Used at checkout when you pick Wallet'**
  String get walletBalanceHint;

  /// No description provided for @walletBalanceEmptyHint.
  ///
  /// In en, this message translates to:
  /// **'Add money once, pay in one tap'**
  String get walletBalanceEmptyHint;

  /// No description provided for @walletInviteHint.
  ///
  /// In en, this message translates to:
  /// **'Rewards land in this wallet'**
  String get walletInviteHint;

  /// No description provided for @walletFilterAll.
  ///
  /// In en, this message translates to:
  /// **'All'**
  String get walletFilterAll;

  /// No description provided for @walletFilterIn.
  ///
  /// In en, this message translates to:
  /// **'Money in'**
  String get walletFilterIn;

  /// No description provided for @walletFilterOut.
  ///
  /// In en, this message translates to:
  /// **'Money out'**
  String get walletFilterOut;

  /// No description provided for @walletFilterEmpty.
  ///
  /// In en, this message translates to:
  /// **'Nothing here yet'**
  String get walletFilterEmpty;

  /// No description provided for @walletBalanceAfterHint.
  ///
  /// In en, this message translates to:
  /// **'Balance after each'**
  String get walletBalanceAfterHint;

  /// No description provided for @walletHowTitle.
  ///
  /// In en, this message translates to:
  /// **'How your wallet fills up'**
  String get walletHowTitle;

  /// No description provided for @walletHowTopUp.
  ///
  /// In en, this message translates to:
  /// **'Top up'**
  String get walletHowTopUp;

  /// No description provided for @walletHowTopUpBody.
  ///
  /// In en, this message translates to:
  /// **'With any of your payment methods, any time'**
  String get walletHowTopUpBody;

  /// No description provided for @walletHowRefunds.
  ///
  /// In en, this message translates to:
  /// **'Refunds come back here'**
  String get walletHowRefunds;

  /// No description provided for @walletHowRefundsBody.
  ///
  /// In en, this message translates to:
  /// **'For missing items and cancelled orders'**
  String get walletHowRefundsBody;

  /// No description provided for @walletHowInvites.
  ///
  /// In en, this message translates to:
  /// **'Invite rewards'**
  String get walletHowInvites;

  /// No description provided for @walletHowInvitesBody.
  ///
  /// In en, this message translates to:
  /// **'From friends who join with your code'**
  String get walletHowInvitesBody;

  /// No description provided for @walletBalanceShort.
  ///
  /// In en, this message translates to:
  /// **'Balance {amount}'**
  String walletBalanceShort(String amount);

  /// No description provided for @walletAmountLabel.
  ///
  /// In en, this message translates to:
  /// **'Amount'**
  String get walletAmountLabel;

  /// No description provided for @walletTopUpRange.
  ///
  /// In en, this message translates to:
  /// **'Min {min} · max {max} per top up'**
  String walletTopUpRange(String min, String max);

  /// No description provided for @walletNewBalance.
  ///
  /// In en, this message translates to:
  /// **'New balance'**
  String get walletNewBalance;

  /// No description provided for @locationSetupPinHint.
  ///
  /// In en, this message translates to:
  /// **'Move the map to put the pin on your door.'**
  String get locationSetupPinHint;

  /// No description provided for @locationSetupStreetHint.
  ///
  /// In en, this message translates to:
  /// **'Search street, area or building'**
  String get locationSetupStreetHint;

  /// No description provided for @locationSetupDeliverHere.
  ///
  /// In en, this message translates to:
  /// **'We deliver here'**
  String get locationSetupDeliverHere;

  /// No description provided for @locationSetupNotHereTitle.
  ///
  /// In en, this message translates to:
  /// **'We don\'t deliver here yet'**
  String get locationSetupNotHereTitle;

  /// No description provided for @locationSetupNotHereBody.
  ///
  /// In en, this message translates to:
  /// **'Move the pin into the shaded area.'**
  String get locationSetupNotHereBody;

  /// No description provided for @locationSetupGoToZone.
  ///
  /// In en, this message translates to:
  /// **'Go to {zone}'**
  String locationSetupGoToZone(String zone);

  /// No description provided for @locationSetupWhereWeDeliver.
  ///
  /// In en, this message translates to:
  /// **'Where we deliver'**
  String get locationSetupWhereWeDeliver;

  /// No description provided for @locationSetupCurrentShort.
  ///
  /// In en, this message translates to:
  /// **'Current location'**
  String get locationSetupCurrentShort;

  /// No description provided for @locationSetupCurrentHint.
  ///
  /// In en, this message translates to:
  /// **'Most accurate for riders'**
  String get locationSetupCurrentHint;

  /// No description provided for @locationSetupSignInLine.
  ///
  /// In en, this message translates to:
  /// **'Have an account? {signIn} for your saved addresses'**
  String locationSetupSignInLine(String signIn);

  /// No description provided for @locationSetupUseSaved.
  ///
  /// In en, this message translates to:
  /// **'Choose a saved address'**
  String get locationSetupUseSaved;

  /// No description provided for @locationSetupResults.
  ///
  /// In en, this message translates to:
  /// **'Results'**
  String get locationSetupResults;

  /// No description provided for @checkoutDelivery.
  ///
  /// In en, this message translates to:
  /// **'Delivery'**
  String get checkoutDelivery;

  /// No description provided for @checkoutPickup.
  ///
  /// In en, this message translates to:
  /// **'Pickup'**
  String get checkoutPickup;

  /// No description provided for @checkoutPickupFrom.
  ///
  /// In en, this message translates to:
  /// **'Collect from the store'**
  String get checkoutPickupFrom;

  /// No description provided for @checkoutPickupNoFee.
  ///
  /// In en, this message translates to:
  /// **'No delivery fee. We\'ll tell you when it\'s ready.'**
  String get checkoutPickupNoFee;

  /// No description provided for @checkoutPickupDirections.
  ///
  /// In en, this message translates to:
  /// **'Directions'**
  String get checkoutPickupDirections;

  /// No description provided for @checkoutPickupTimeTitle.
  ///
  /// In en, this message translates to:
  /// **'Pickup time'**
  String get checkoutPickupTimeTitle;

  /// No description provided for @trackingReadyToCollect.
  ///
  /// In en, this message translates to:
  /// **'Ready to collect'**
  String get trackingReadyToCollect;

  /// No description provided for @trackingCollectFrom.
  ///
  /// In en, this message translates to:
  /// **'You\'ll collect it from'**
  String get trackingCollectFrom;

  /// No description provided for @trackingShowOrderNumber.
  ///
  /// In en, this message translates to:
  /// **'Show order {number} at the counter'**
  String trackingShowOrderNumber(String number);

  /// No description provided for @walletPayInStore.
  ///
  /// In en, this message translates to:
  /// **'Pay in store'**
  String get walletPayInStore;

  /// No description provided for @walletPayInStoreHint.
  ///
  /// In en, this message translates to:
  /// **'Show a code at the counter of a Taste Track store'**
  String get walletPayInStoreHint;

  /// No description provided for @walletPayInStoreTitle.
  ///
  /// In en, this message translates to:
  /// **'Show this at the counter'**
  String get walletPayInStoreTitle;

  /// No description provided for @walletPayInStoreBody.
  ///
  /// In en, this message translates to:
  /// **'The cashier scans it to add the purchase to your account and take it from your wallet. It works once.'**
  String get walletPayInStoreBody;

  /// No description provided for @walletPayInStoreExpires.
  ///
  /// In en, this message translates to:
  /// **'New code in {time}'**
  String walletPayInStoreExpires(String time);

  /// No description provided for @walletPayInStoreNewCode.
  ///
  /// In en, this message translates to:
  /// **'Get a new code'**
  String get walletPayInStoreNewCode;

  /// No description provided for @loadErrorOfflineTitle.
  ///
  /// In en, this message translates to:
  /// **'You\'re offline'**
  String get loadErrorOfflineTitle;

  /// No description provided for @loadErrorOfflineBody.
  ///
  /// In en, this message translates to:
  /// **'Check your internet connection and try again.'**
  String get loadErrorOfflineBody;

  /// No description provided for @loadErrorFailedBody.
  ///
  /// In en, this message translates to:
  /// **'We couldn\'t load this. Please try again in a moment.'**
  String get loadErrorFailedBody;

  /// No description provided for @loadErrorInlineTitle.
  ///
  /// In en, this message translates to:
  /// **'Couldn\'t load this'**
  String get loadErrorInlineTitle;

  /// No description provided for @loadErrorInlineOfflineBody.
  ///
  /// In en, this message translates to:
  /// **'Check your connection.'**
  String get loadErrorInlineOfflineBody;

  /// No description provided for @loadErrorInlineFailedBody.
  ///
  /// In en, this message translates to:
  /// **'Please try again.'**
  String get loadErrorInlineFailedBody;

  /// No description provided for @loadErrorMore.
  ///
  /// In en, this message translates to:
  /// **'Couldn\'t load more'**
  String get loadErrorMore;

  /// No description provided for @storeApplyForCreditTitle.
  ///
  /// In en, this message translates to:
  /// **'Apply for Credit'**
  String get storeApplyForCreditTitle;

  /// No description provided for @storeApplyForCreditDescription.
  ///
  /// In en, this message translates to:
  /// **'Get a credit facility for your business.'**
  String get storeApplyForCreditDescription;

  /// No description provided for @storeApplyForCreditButton.
  ///
  /// In en, this message translates to:
  /// **'Apply Now'**
  String get storeApplyForCreditButton;

  /// No description provided for @creditApplicationSubtitle.
  ///
  /// In en, this message translates to:
  /// **'Fill in the details to request a credit facility.'**
  String get creditApplicationSubtitle;

  /// No description provided for @creditTypeLabel.
  ///
  /// In en, this message translates to:
  /// **'Credit Type'**
  String get creditTypeLabel;

  /// No description provided for @creditTypeB2b.
  ///
  /// In en, this message translates to:
  /// **'Business (B2B)'**
  String get creditTypeB2b;

  /// No description provided for @creditTypeB2c.
  ///
  /// In en, this message translates to:
  /// **'Consumer (B2C)'**
  String get creditTypeB2c;

  /// No description provided for @creditAmountLabel.
  ///
  /// In en, this message translates to:
  /// **'Requested Amount'**
  String get creditAmountLabel;

  /// No description provided for @creditAmountHint.
  ///
  /// In en, this message translates to:
  /// **'Enter credit amount'**
  String get creditAmountHint;

  /// No description provided for @creditAmountRequired.
  ///
  /// In en, this message translates to:
  /// **'Please enter the requested amount.'**
  String get creditAmountRequired;

  /// No description provided for @creditAmountInvalid.
  ///
  /// In en, this message translates to:
  /// **'Please enter a valid amount.'**
  String get creditAmountInvalid;

  /// No description provided for @creditRemarksLabel.
  ///
  /// In en, this message translates to:
  /// **'Remarks (Optional)'**
  String get creditRemarksLabel;

  /// No description provided for @creditRemarksHint.
  ///
  /// In en, this message translates to:
  /// **'Enter additional remarks'**
  String get creditRemarksHint;

  /// No description provided for @creditSubmitButton.
  ///
  /// In en, this message translates to:
  /// **'Submit Application'**
  String get creditSubmitButton;

  /// No description provided for @creditApplicationServiceUnavailable.
  ///
  /// In en, this message translates to:
  /// **'Credit application service is not connected yet.'**
  String get creditApplicationServiceUnavailable;

  /// No description provided for @creditApplicationSubmitFailed.
  ///
  /// In en, this message translates to:
  /// **'Unable to submit your application. Please try again.'**
  String get creditApplicationSubmitFailed;

  /// No description provided for @creditApplicationSuccessTitle.
  ///
  /// In en, this message translates to:
  /// **'Request Submitted Successfully!'**
  String get creditApplicationSuccessTitle;

  /// No description provided for @creditApplicationSuccessDescription.
  ///
  /// In en, this message translates to:
  /// **'Your credit request has been submitted successfully. Our team will review your application and update you.'**
  String get creditApplicationSuccessDescription;

  /// No description provided for @creditApplicationBackToStore.
  ///
  /// In en, this message translates to:
  /// **'Back to Store'**
  String get creditApplicationBackToStore;

  /// No description provided for @creditVendorIdMissing.
  ///
  /// In en, this message translates to:
  /// **'Vendor information is missing. Please try again.'**
  String get creditVendorIdMissing;

  /// No description provided for @creditKycTitle.
  ///
  /// In en, this message translates to:
  /// **'KYC Verification'**
  String get creditKycTitle;

  /// No description provided for @creditKycSubtitle.
  ///
  /// In en, this message translates to:
  /// **'Complete your identity verification to access credit services.'**
  String get creditKycSubtitle;

  /// No description provided for @creditKycVendorIdMissing.
  ///
  /// In en, this message translates to:
  /// **'Vendor ID is missing. Please open KYC from your vendor account.'**
  String get creditKycVendorIdMissing;

  /// No description provided for @creditKycDetailsTitle.
  ///
  /// In en, this message translates to:
  /// **'Identity Details'**
  String get creditKycDetailsTitle;

  /// No description provided for @creditKycAadhaarNumber.
  ///
  /// In en, this message translates to:
  /// **'Aadhaar Number (Optional)'**
  String get creditKycAadhaarNumber;

  /// No description provided for @creditKycAadhaarHint.
  ///
  /// In en, this message translates to:
  /// **'Enter your 12-digit Aadhaar number'**
  String get creditKycAadhaarHint;

  /// No description provided for @creditKycAadhaarInvalid.
  ///
  /// In en, this message translates to:
  /// **'Enter a valid 12-digit Aadhaar number.'**
  String get creditKycAadhaarInvalid;

  /// No description provided for @creditKycPanNumber.
  ///
  /// In en, this message translates to:
  /// **'PAN Number (Optional)'**
  String get creditKycPanNumber;

  /// No description provided for @creditKycPanHint.
  ///
  /// In en, this message translates to:
  /// **'Example: ABCDE1234F'**
  String get creditKycPanHint;

  /// No description provided for @creditKycPanInvalid.
  ///
  /// In en, this message translates to:
  /// **'Enter a valid PAN number.'**
  String get creditKycPanInvalid;

  /// No description provided for @creditKycDocumentsTitle.
  ///
  /// In en, this message translates to:
  /// **'Upload KYC Documents'**
  String get creditKycDocumentsTitle;

  /// No description provided for @creditKycAadhaarFront.
  ///
  /// In en, this message translates to:
  /// **'Aadhaar Front'**
  String get creditKycAadhaarFront;

  /// No description provided for @creditKycAadhaarBack.
  ///
  /// In en, this message translates to:
  /// **'Aadhaar Back'**
  String get creditKycAadhaarBack;

  /// No description provided for @creditKycPanCard.
  ///
  /// In en, this message translates to:
  /// **'PAN Card'**
  String get creditKycPanCard;

  /// No description provided for @creditKycAdditionalDocument.
  ///
  /// In en, this message translates to:
  /// **'Additional Document'**
  String get creditKycAdditionalDocument;

  /// No description provided for @creditKycOptional.
  ///
  /// In en, this message translates to:
  /// **'Optional'**
  String get creditKycOptional;

  /// No description provided for @creditKycRequiredLabel.
  ///
  /// In en, this message translates to:
  /// **'Required document'**
  String get creditKycRequiredLabel;

  /// No description provided for @creditKycFileRules.
  ///
  /// In en, this message translates to:
  /// **'Allowed: JPG, PNG, WEBP and PDF. Maximum 10 MB per file.'**
  String get creditKycFileRules;

  /// No description provided for @creditKycChooseFile.
  ///
  /// In en, this message translates to:
  /// **'Upload'**
  String get creditKycChooseFile;

  /// No description provided for @creditKycChangeFile.
  ///
  /// In en, this message translates to:
  /// **'Change'**
  String get creditKycChangeFile;

  /// No description provided for @creditKycRemoveFile.
  ///
  /// In en, this message translates to:
  /// **'Remove file'**
  String get creditKycRemoveFile;

  /// No description provided for @creditKycConsent.
  ///
  /// In en, this message translates to:
  /// **'I confirm that the information and documents provided are genuine and I consent to their verification.'**
  String get creditKycConsent;

  /// No description provided for @creditKycConsentRequired.
  ///
  /// In en, this message translates to:
  /// **'Please accept the KYC verification consent.'**
  String get creditKycConsentRequired;

  /// No description provided for @creditKycRequiredDocuments.
  ///
  /// In en, this message translates to:
  /// **'Please upload Aadhaar front, Aadhaar back and PAN card.'**
  String get creditKycRequiredDocuments;

  /// No description provided for @creditKycFileTooLarge.
  ///
  /// In en, this message translates to:
  /// **'File size must not exceed 10 MB.'**
  String get creditKycFileTooLarge;

  /// No description provided for @creditKycFileUnavailable.
  ///
  /// In en, this message translates to:
  /// **'Unable to read the selected file. Please select it again.'**
  String get creditKycFileUnavailable;

  /// No description provided for @creditKycSubmit.
  ///
  /// In en, this message translates to:
  /// **'Submit KYC'**
  String get creditKycSubmit;

  /// No description provided for @creditKycSubmitting.
  ///
  /// In en, this message translates to:
  /// **'Submitting...'**
  String get creditKycSubmitting;

  /// No description provided for @creditKycSubmitFailed.
  ///
  /// In en, this message translates to:
  /// **'Unable to submit KYC. Please try again.'**
  String get creditKycSubmitFailed;

  /// No description provided for @creditKycSubmittedTitle.
  ///
  /// In en, this message translates to:
  /// **'KYC Submitted Successfully'**
  String get creditKycSubmittedTitle;

  /// No description provided for @creditKycSubmittedBody.
  ///
  /// In en, this message translates to:
  /// **'Your documents have been submitted for verification. You can check the status from your account.'**
  String get creditKycSubmittedBody;

  /// No description provided for @creditKycOverallStatus.
  ///
  /// In en, this message translates to:
  /// **'Overall Verification Status'**
  String get creditKycOverallStatus;

  /// No description provided for @creditKycStatusSubmitted.
  ///
  /// In en, this message translates to:
  /// **'Submitted'**
  String get creditKycStatusSubmitted;

  /// No description provided for @creditKycStatusApproved.
  ///
  /// In en, this message translates to:
  /// **'Approved'**
  String get creditKycStatusApproved;

  /// No description provided for @creditKycStatusRejected.
  ///
  /// In en, this message translates to:
  /// **'Rejected'**
  String get creditKycStatusRejected;

  /// No description provided for @creditKycBack.
  ///
  /// In en, this message translates to:
  /// **'Back to Profile'**
  String get creditKycBack;

  /// No description provided for @creditRequestsTitle.
  ///
  /// In en, this message translates to:
  /// **'Credit Requests'**
  String get creditRequestsTitle;

  /// No description provided for @creditRequestsSummaryTitle.
  ///
  /// In en, this message translates to:
  /// **'Credit Request Summary'**
  String get creditRequestsSummaryTitle;

  /// No description provided for @creditRequestsVendorsTitle.
  ///
  /// In en, this message translates to:
  /// **'Vendors Applied for Credit'**
  String get creditRequestsVendorsTitle;

  /// No description provided for @creditRequestsTotal.
  ///
  /// In en, this message translates to:
  /// **'Total Requests'**
  String get creditRequestsTotal;

  /// No description provided for @creditRequestsVendors.
  ///
  /// In en, this message translates to:
  /// **'Vendors'**
  String get creditRequestsVendors;

  /// No description provided for @creditRequestsRequestedAmount.
  ///
  /// In en, this message translates to:
  /// **'Requested Amount'**
  String get creditRequestsRequestedAmount;

  /// No description provided for @creditRequestsApprovedAmount.
  ///
  /// In en, this message translates to:
  /// **'Approved Amount'**
  String get creditRequestsApprovedAmount;

  /// No description provided for @creditRequestsCount.
  ///
  /// In en, this message translates to:
  /// **'requests'**
  String get creditRequestsCount;

  /// No description provided for @creditRequestsStatusFilter.
  ///
  /// In en, this message translates to:
  /// **'Status'**
  String get creditRequestsStatusFilter;

  /// No description provided for @creditRequestsTypeFilter.
  ///
  /// In en, this message translates to:
  /// **'Credit Type'**
  String get creditRequestsTypeFilter;

  /// No description provided for @creditRequestsAll.
  ///
  /// In en, this message translates to:
  /// **'All'**
  String get creditRequestsAll;

  /// No description provided for @creditRequestsIndividualRequests.
  ///
  /// In en, this message translates to:
  /// **'Individual Requests'**
  String get creditRequestsIndividualRequests;

  /// No description provided for @creditRequestsNoIndividualRequests.
  ///
  /// In en, this message translates to:
  /// **'No individual requests available.'**
  String get creditRequestsNoIndividualRequests;

  /// No description provided for @creditRequestsLoadMore.
  ///
  /// In en, this message translates to:
  /// **'Load More'**
  String get creditRequestsLoadMore;

  /// No description provided for @creditRequestsLoadFailed.
  ///
  /// In en, this message translates to:
  /// **'Unable to load credit requests.'**
  String get creditRequestsLoadFailed;

  /// No description provided for @creditRequestsRetry.
  ///
  /// In en, this message translates to:
  /// **'Retry'**
  String get creditRequestsRetry;

  /// No description provided for @creditRequestsEmptyTitle.
  ///
  /// In en, this message translates to:
  /// **'No Credit Requests'**
  String get creditRequestsEmptyTitle;

  /// No description provided for @creditRequestsEmptyBody.
  ///
  /// In en, this message translates to:
  /// **'Your submitted credit requests will appear here.'**
  String get creditRequestsEmptyBody;

  /// No description provided for @creditRequestStatusPending.
  ///
  /// In en, this message translates to:
  /// **'Pending'**
  String get creditRequestStatusPending;

  /// No description provided for @creditRequestStatusApproved.
  ///
  /// In en, this message translates to:
  /// **'Approved'**
  String get creditRequestStatusApproved;

  /// No description provided for @creditRequestStatusRejected.
  ///
  /// In en, this message translates to:
  /// **'Rejected'**
  String get creditRequestStatusRejected;

  /// No description provided for @creditRequestStatusCancelled.
  ///
  /// In en, this message translates to:
  /// **'Cancelled'**
  String get creditRequestStatusCancelled;

  /// No description provided for @creditRequestDetailTitle.
  ///
  /// In en, this message translates to:
  /// **'Credit Request Details'**
  String get creditRequestDetailTitle;

  /// No description provided for @creditRequestDetailLoadFailed.
  ///
  /// In en, this message translates to:
  /// **'Unable to load request details.'**
  String get creditRequestDetailLoadFailed;

  /// No description provided for @creditRequestDetailNotFound.
  ///
  /// In en, this message translates to:
  /// **'Credit request details not found.'**
  String get creditRequestDetailNotFound;

  /// No description provided for @creditRequestNumber.
  ///
  /// In en, this message translates to:
  /// **'Credit Request #{requestId}'**
  String creditRequestNumber(String requestId);

  /// No description provided for @creditRequestNumberLabel.
  ///
  /// In en, this message translates to:
  /// **'Request ID'**
  String get creditRequestNumberLabel;

  /// No description provided for @creditRequestVendorDetails.
  ///
  /// In en, this message translates to:
  /// **'Vendor Details'**
  String get creditRequestVendorDetails;

  /// No description provided for @creditRequestVendorName.
  ///
  /// In en, this message translates to:
  /// **'Vendor Name'**
  String get creditRequestVendorName;

  /// No description provided for @creditRequestVendorId.
  ///
  /// In en, this message translates to:
  /// **'Vendor ID'**
  String get creditRequestVendorId;

  /// No description provided for @creditRequestVendorCity.
  ///
  /// In en, this message translates to:
  /// **'Vendor City'**
  String get creditRequestVendorCity;

  /// No description provided for @creditRequestInformation.
  ///
  /// In en, this message translates to:
  /// **'Request Information'**
  String get creditRequestInformation;

  /// No description provided for @creditRequestStatus.
  ///
  /// In en, this message translates to:
  /// **'Request Status'**
  String get creditRequestStatus;

  /// No description provided for @creditRequestRequestedAt.
  ///
  /// In en, this message translates to:
  /// **'Requested At'**
  String get creditRequestRequestedAt;

  /// No description provided for @creditRequestReviewedAt.
  ///
  /// In en, this message translates to:
  /// **'Reviewed At'**
  String get creditRequestReviewedAt;

  /// No description provided for @creditRequestRemarks.
  ///
  /// In en, this message translates to:
  /// **'Remarks'**
  String get creditRequestRemarks;

  /// No description provided for @creditRequestNoRemarks.
  ///
  /// In en, this message translates to:
  /// **'No remarks provided.'**
  String get creditRequestNoRemarks;

  /// No description provided for @creditRequestRejectionReason.
  ///
  /// In en, this message translates to:
  /// **'Rejection Reason'**
  String get creditRequestRejectionReason;

  /// No description provided for @creditRequestNotApprovedYet.
  ///
  /// In en, this message translates to:
  /// **'Not approved yet'**
  String get creditRequestNotApprovedYet;

  /// No description provided for @creditRequestCancelButton.
  ///
  /// In en, this message translates to:
  /// **'Cancel request'**
  String get creditRequestCancelButton;

  /// No description provided for @creditRequestCancelConfirmTitle.
  ///
  /// In en, this message translates to:
  /// **'Cancel credit request?'**
  String get creditRequestCancelConfirmTitle;

  /// No description provided for @creditRequestCancelConfirmMessage.
  ///
  /// In en, this message translates to:
  /// **'Are you sure you want to cancel this credit request? This action cannot be undone.'**
  String get creditRequestCancelConfirmMessage;

  /// No description provided for @creditRequestKeepButton.
  ///
  /// In en, this message translates to:
  /// **'Keep request'**
  String get creditRequestKeepButton;

  /// No description provided for @creditRequestCancelSuccess.
  ///
  /// In en, this message translates to:
  /// **'Credit request cancelled.'**
  String get creditRequestCancelSuccess;

  /// No description provided for @creditRequestCancelFailed.
  ///
  /// In en, this message translates to:
  /// **'Unable to cancel credit request. Please try again.'**
  String get creditRequestCancelFailed;

  /// No description provided for @creditRequestCancelling.
  ///
  /// In en, this message translates to:
  /// **'Cancelling...'**
  String get creditRequestCancelling;

  /// No description provided for @creditWalletsTitle.
  ///
  /// In en, this message translates to:
  /// **'Credit Wallets'**
  String get creditWalletsTitle;

  /// No description provided for @creditWalletsLoadFailed.
  ///
  /// In en, this message translates to:
  /// **'Could not load credit wallets.'**
  String get creditWalletsLoadFailed;

  /// No description provided for @creditWalletsEmpty.
  ///
  /// In en, this message translates to:
  /// **'No credit wallets found.'**
  String get creditWalletsEmpty;

  /// No description provided for @creditWalletSummaryTitle.
  ///
  /// In en, this message translates to:
  /// **'Credit summary'**
  String get creditWalletSummaryTitle;

  /// No description provided for @creditWalletTotalApproved.
  ///
  /// In en, this message translates to:
  /// **'Total approved credit'**
  String get creditWalletTotalApproved;

  /// No description provided for @creditWalletTotalUsed.
  ///
  /// In en, this message translates to:
  /// **'Total used credit'**
  String get creditWalletTotalUsed;

  /// No description provided for @creditWalletTotalAvailable.
  ///
  /// In en, this message translates to:
  /// **'Total available credit'**
  String get creditWalletTotalAvailable;

  /// No description provided for @creditWalletTotalOutstanding.
  ///
  /// In en, this message translates to:
  /// **'Total outstanding'**
  String get creditWalletTotalOutstanding;

  /// No description provided for @creditWalletApprovedLimit.
  ///
  /// In en, this message translates to:
  /// **'Approved limit'**
  String get creditWalletApprovedLimit;

  /// No description provided for @creditWalletUsedCredit.
  ///
  /// In en, this message translates to:
  /// **'Used credit'**
  String get creditWalletUsedCredit;

  /// No description provided for @creditWalletAvailableBalance.
  ///
  /// In en, this message translates to:
  /// **'Available balance'**
  String get creditWalletAvailableBalance;

  /// No description provided for @creditWalletOutstandingDues.
  ///
  /// In en, this message translates to:
  /// **'Outstanding dues'**
  String get creditWalletOutstandingDues;

  /// No description provided for @creditWalletDueDate.
  ///
  /// In en, this message translates to:
  /// **'Due date'**
  String get creditWalletDueDate;

  /// No description provided for @creditWalletStatusActive.
  ///
  /// In en, this message translates to:
  /// **'Active'**
  String get creditWalletStatusActive;

  /// No description provided for @creditWalletStatusBlocked.
  ///
  /// In en, this message translates to:
  /// **'Blocked'**
  String get creditWalletStatusBlocked;

  /// No description provided for @creditWalletStatusInactive.
  ///
  /// In en, this message translates to:
  /// **'Inactive'**
  String get creditWalletStatusInactive;

  /// No description provided for @creditWalletStatusVerified.
  ///
  /// In en, this message translates to:
  /// **'Verified'**
  String get creditWalletStatusVerified;

  /// No description provided for @creditWalletStatusPending.
  ///
  /// In en, this message translates to:
  /// **'Pending'**
  String get creditWalletStatusPending;

  /// No description provided for @creditWalletStatusRejected.
  ///
  /// In en, this message translates to:
  /// **'Rejected'**
  String get creditWalletStatusRejected;

  /// No description provided for @creditWalletOverdue.
  ///
  /// In en, this message translates to:
  /// **'Overdue'**
  String get creditWalletOverdue;

  /// No description provided for @creditWalletDetailTitle.
  ///
  /// In en, this message translates to:
  /// **'Credit wallet details'**
  String get creditWalletDetailTitle;

  /// No description provided for @creditWalletDetailFailed.
  ///
  /// In en, this message translates to:
  /// **'Could not load credit wallet details.'**
  String get creditWalletDetailFailed;

  /// No description provided for @creditWalletDetailNotFound.
  ///
  /// In en, this message translates to:
  /// **'Credit wallet not found.'**
  String get creditWalletDetailNotFound;

  /// No description provided for @creditWalletInformationTitle.
  ///
  /// In en, this message translates to:
  /// **'Credit information'**
  String get creditWalletInformationTitle;

  /// No description provided for @creditWalletVendorId.
  ///
  /// In en, this message translates to:
  /// **'Vendor ID'**
  String get creditWalletVendorId;

  /// No description provided for @creditWalletVendorSlug.
  ///
  /// In en, this message translates to:
  /// **'Vendor slug'**
  String get creditWalletVendorSlug;

  /// No description provided for @creditWalletKycStatus.
  ///
  /// In en, this message translates to:
  /// **'KYC status'**
  String get creditWalletKycStatus;

  /// No description provided for @creditWalletOverdueSince.
  ///
  /// In en, this message translates to:
  /// **'Overdue since'**
  String get creditWalletOverdueSince;

  /// No description provided for @creditWalletAccountsTitle.
  ///
  /// In en, this message translates to:
  /// **'Wallet accounts'**
  String get creditWalletAccountsTitle;

  /// No description provided for @creditWalletType.
  ///
  /// In en, this message translates to:
  /// **'Credit type'**
  String get creditWalletType;

  /// No description provided for @creditWalletDueDay.
  ///
  /// In en, this message translates to:
  /// **'Due day of month'**
  String get creditWalletDueDay;

  /// No description provided for @creditWalletValidFrom.
  ///
  /// In en, this message translates to:
  /// **'Valid from'**
  String get creditWalletValidFrom;

  /// No description provided for @creditWalletValidUntil.
  ///
  /// In en, this message translates to:
  /// **'Valid until'**
  String get creditWalletValidUntil;

  /// No description provided for @creditWalletBlockedReason.
  ///
  /// In en, this message translates to:
  /// **'Blocked reason'**
  String get creditWalletBlockedReason;

  /// No description provided for @creditWalletOrdersTitle.
  ///
  /// In en, this message translates to:
  /// **'Credit orders'**
  String get creditWalletOrdersTitle;

  /// No description provided for @creditWalletOrderTotal.
  ///
  /// In en, this message translates to:
  /// **'Order total'**
  String get creditWalletOrderTotal;

  /// No description provided for @creditWalletPaymentHistoryTitle.
  ///
  /// In en, this message translates to:
  /// **'Payment history'**
  String get creditWalletPaymentHistoryTitle;

  /// No description provided for @creditWalletTransactionsTitle.
  ///
  /// In en, this message translates to:
  /// **'Transactions'**
  String get creditWalletTransactionsTitle;

  /// No description provided for @creditWalletTransactionsFailed.
  ///
  /// In en, this message translates to:
  /// **'Could not load credit transactions.'**
  String get creditWalletTransactionsFailed;

  /// No description provided for @creditWalletTransactionsEmpty.
  ///
  /// In en, this message translates to:
  /// **'No credit transactions found.'**
  String get creditWalletTransactionsEmpty;

  /// No description provided for @creditWalletOrder.
  ///
  /// In en, this message translates to:
  /// **'Order'**
  String get creditWalletOrder;

  /// No description provided for @creditWalletBalanceBefore.
  ///
  /// In en, this message translates to:
  /// **'Balance before'**
  String get creditWalletBalanceBefore;

  /// No description provided for @creditWalletBalanceAfter.
  ///
  /// In en, this message translates to:
  /// **'Balance after'**
  String get creditWalletBalanceAfter;

  /// No description provided for @creditWalletOutstandingAfter.
  ///
  /// In en, this message translates to:
  /// **'Outstanding after'**
  String get creditWalletOutstandingAfter;

  /// No description provided for @creditWalletReference.
  ///
  /// In en, this message translates to:
  /// **'Reference'**
  String get creditWalletReference;

  /// No description provided for @creditWalletDownloadStatement.
  ///
  /// In en, this message translates to:
  /// **'Download statement'**
  String get creditWalletDownloadStatement;

  /// No description provided for @creditWalletStatementsTitle.
  ///
  /// In en, this message translates to:
  /// **'Monthly statements'**
  String get creditWalletStatementsTitle;

  /// No description provided for @creditWalletStatementsFailed.
  ///
  /// In en, this message translates to:
  /// **'Could not load statements.'**
  String get creditWalletStatementsFailed;

  /// No description provided for @creditWalletNoStatements.
  ///
  /// In en, this message translates to:
  /// **'No statements are available.'**
  String get creditWalletNoStatements;

  /// No description provided for @creditWalletStatementDownloadFailed.
  ///
  /// In en, this message translates to:
  /// **'Could not prepare the statement PDF. Please try again.'**
  String get creditWalletStatementDownloadFailed;
}

class _AppLocalizationsDelegate
    extends LocalizationsDelegate<AppLocalizations> {
  const _AppLocalizationsDelegate();

  @override
  Future<AppLocalizations> load(Locale locale) {
    return SynchronousFuture<AppLocalizations>(lookupAppLocalizations(locale));
  }

  @override
  bool isSupported(Locale locale) => <String>[
        'ar',
        'en',
        'es',
        'fr',
        'hi',
        'tr',
        'ur'
      ].contains(locale.languageCode);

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
    case 'es':
      return AppLocalizationsEs();
    case 'fr':
      return AppLocalizationsFr();
    case 'hi':
      return AppLocalizationsHi();
    case 'tr':
      return AppLocalizationsTr();
    case 'ur':
      return AppLocalizationsUr();
  }

  throw FlutterError(
      'AppLocalizations.delegate failed to load unsupported locale "$locale". This is likely '
      'an issue with the localizations generation tool. Please file an issue '
      'on GitHub with a reproducible sample app and the gen-l10n configuration '
      'that was used.');
}
