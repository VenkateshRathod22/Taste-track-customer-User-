// ignore: unused_import
import 'package:intl/intl.dart' as intl;
import 'app_localizations.dart';

// ignore_for_file: type=lint

/// The translations for English (`en`).
class AppLocalizationsEn extends AppLocalizations {
  AppLocalizationsEn([String locale = 'en']) : super(locale);

  @override
  String get appTitle => 'Taste Track';

  @override
  String get commonCancel => 'Cancel';

  @override
  String get commonConfirm => 'Confirm';

  @override
  String get commonContinue => 'Continue';

  @override
  String get commonSave => 'Save';

  @override
  String get commonDone => 'Done';

  @override
  String get commonClose => 'Close';

  @override
  String get commonRetry => 'Retry';

  @override
  String get commonNext => 'Next';

  @override
  String get commonBack => 'Back';

  @override
  String get commonSkip => 'Skip';

  @override
  String get commonSearch => 'Search';

  @override
  String get commonApply => 'Apply';

  @override
  String get commonClear => 'Clear';

  @override
  String get commonClearAll => 'Clear all';

  @override
  String get commonSeeAll => 'See all';

  @override
  String get commonViewAll => 'View all';

  @override
  String get commonEdit => 'Edit';

  @override
  String get commonDelete => 'Delete';

  @override
  String get commonRemove => 'Remove';

  @override
  String get commonAdd => 'Add';

  @override
  String get commonShare => 'Share';

  @override
  String get commonCopy => 'Copy';

  @override
  String get commonCopied => 'Copied';

  @override
  String get commonYes => 'Yes';

  @override
  String get commonNo => 'No';

  @override
  String get commonOk => 'OK';

  @override
  String get commonLoading => 'Loading…';

  @override
  String get commonSomethingWentWrong => 'Something went wrong';

  @override
  String get commonNoResults => 'No results';

  @override
  String get commonOptional => 'Optional';

  @override
  String get commonRequired => 'Required';

  @override
  String get commonFree => 'Free';

  @override
  String get commonTotal => 'Total';

  @override
  String get commonSubtotal => 'Subtotal';

  @override
  String get commonToday => 'Today';

  @override
  String get commonYesterday => 'Yesterday';

  @override
  String get commonTomorrow => 'Tomorrow';

  @override
  String get settingsTitle => 'Settings';

  @override
  String get settingsSectionNotifications => 'Notifications';

  @override
  String get settingsSectionPreferences => 'Preferences';

  @override
  String get settingsSectionSupport => 'Support';

  @override
  String get settingsPushNotifications => 'Push notifications';

  @override
  String get settingsPushNotificationsSubtitle => 'Order updates & delivery';

  @override
  String get settingsPromotions => 'Promotions & deals';

  @override
  String get settingsLanguage => 'Language';

  @override
  String get settingsRtlLayout => 'Right-to-left layout';

  @override
  String get settingsRtlAuto => 'Auto';

  @override
  String get settingsRtlOn => 'On';

  @override
  String get settingsRtlOff => 'Off';

  @override
  String get settingsDarkMode => 'Dark mode';

  @override
  String get settingsHelpCenter => 'Help center';

  @override
  String get settingsTermsPrivacy => 'Terms & privacy';

  @override
  String get settingsLogOut => 'Log out';

  @override
  String get languageTitle => 'Language';

  @override
  String get languageSubtitle =>
      'Choose the language you want to use across the app.';

  @override
  String get languageApplied => 'Language updated';

  @override
  String get splashTagline => 'Snap it. Sell it. Ship it.';

  @override
  String get welcomeSlide1Chip => 'SNAP TO SHOP';

  @override
  String get welcomeSlide1Title => 'Point. Snap.\nIt\'s yours.';

  @override
  String get welcomeSlide2Chip => 'FAST DELIVERY';

  @override
  String get welcomeSlide2Title => 'At your door\nin minutes.';

  @override
  String get welcomeSlide2Body =>
      'One cart across many stores — nearby sellers pack it, riders bring it fast.';

  @override
  String get welcomeSlide3Chip => 'PICKED FOR YOU';

  @override
  String get welcomeSlide3Title => 'Made for\nyour taste.';

  @override
  String get welcomeSlide3Body =>
      'Trending finds, flash deals and new arrivals — matched to what you love.';

  @override
  String get welcomeGetStarted => 'Get started';

  @override
  String get authWelcome => 'Welcome';

  @override
  String get authVerifyNumber => 'Verify your number';

  @override
  String get authPhonePrompt =>
      'Enter your phone number to continue. We\'ll text you a code.';

  @override
  String authOtpPrompt(String target) {
    return 'Enter the 6-digit code sent to $target.';
  }

  @override
  String get authOtpPromptFallbackTarget => 'your phone';

  @override
  String get authPleaseWait => 'Please wait…';

  @override
  String get authOrContinueWith => 'or continue with';

  @override
  String get authContinueWithGoogle => 'Continue with Google';

  @override
  String get authContinueWithApple => 'Continue with Apple';

  @override
  String authResendIn(String countdown) {
    return 'Didn\'t get it? Resend in $countdown';
  }

  @override
  String get authVerifying => 'Verifying…';

  @override
  String get authVerifyAndContinue => 'Verify & continue';

  @override
  String get authSearchCountry => 'Search country';

  @override
  String authErrorInvalidPhone(String country) {
    return 'Enter a valid phone number for $country.';
  }

  @override
  String get authErrorEnterOtp => 'Enter the 6-digit code.';

  @override
  String get logoutConfirmTitle => 'Log out?';

  @override
  String get logoutConfirmBody =>
      'You\'ll need to sign in again to place orders.';

  @override
  String get authErrorInvalidPhoneGeneric => 'Enter a valid phone number.';

  @override
  String get authErrorIncorrectCode => 'That code is incorrect. Try again.';

  @override
  String get authErrorCodeExpired => 'This code expired. Request a new one.';

  @override
  String get authErrorTooManyAttempts => 'Too many attempts. Try again later.';

  @override
  String get authErrorSignInCancelled => 'Sign-in was cancelled.';

  @override
  String get authErrorAccountExists =>
      'This account already exists with a different sign-in method.';

  @override
  String get authErrorGeneric => 'Authentication failed.';

  @override
  String get paymentWallet => 'Wallet';

  @override
  String paymentWalletBalance(String amount) {
    return 'Balance $amount';
  }

  @override
  String paymentWalletBalanceShort(String amount) {
    return 'Balance $amount — not enough';
  }

  @override
  String get paymentCashOnDelivery => 'Cash on delivery';

  @override
  String get paymentCashOnDeliverySubtitle => 'Pay the rider when it arrives';

  @override
  String get paymentTestMode => 'Test mode';

  @override
  String get paymentNoMethods => 'No payment methods are available right now.';

  @override
  String get paymentNotCompleted => 'Payment was not completed.';

  @override
  String get paymentCancelled => 'Payment cancelled.';

  @override
  String get paymentFailed => 'Payment failed.';

  @override
  String get paymentOrderDescription => 'Order payment';

  @override
  String get checkoutErrorSessionExpired =>
      'Your session has expired. Please sign in again.';

  @override
  String checkoutErrorLoadMethods(String reason) {
    return 'Could not load payment methods. $reason';
  }

  @override
  String checkoutErrorLoadMethodsNetwork(String reason) {
    return 'Could not reach the server to load payment methods. $reason';
  }

  @override
  String get checkoutErrorEmptyCart => 'Your cart is empty.';

  @override
  String get checkoutErrorNoAddress =>
      'Add a delivery address before placing your order.';

  @override
  String checkoutPaymentCancelledUnpaid(String orderNumber) {
    return 'Payment cancelled. Your order $orderNumber is saved and unpaid.';
  }

  @override
  String checkoutPaymentFailedUnpaid(String reason, String orderNumber) {
    return '$reason Order $orderNumber is saved and unpaid.';
  }

  @override
  String get errorRequestFailed => 'Request failed';

  @override
  String errorRequestFailedWithCode(int statusCode) {
    return 'Request failed ($statusCode)';
  }

  @override
  String get accountSetupTitle => 'Set up your account';

  @override
  String get accountSetupSubtitle =>
      'Just a few details so sellers and riders know who to deliver to.';

  @override
  String get accountSetupFullName => 'Full name';

  @override
  String get accountSetupEmail => 'Email';

  @override
  String get accountSetupErrorName => 'Enter your name.';

  @override
  String get commonSaving => 'Saving…';

  @override
  String get locationSetupTitle => 'Where should we deliver?';

  @override
  String get locationSetupSubtitle =>
      'Set your location to see nearby sellers and delivery times.';

  @override
  String get locationSetupUseCurrent => 'Use my current location';

  @override
  String get locationSetupSearchHint => 'Search for an address';

  @override
  String get locationSetupSavedAddresses => 'Saved addresses';

  @override
  String get locationSetupConfirm => 'Confirm location';

  @override
  String get locationSetupFindingAddress => 'Finding address…';

  @override
  String get locationSetupMovePin => 'Move the map to set your pin';

  @override
  String get locationSetupErrorNoAddress =>
      'Search for an address or move the map pin.';

  @override
  String get locationSetupErrorPickOnMap =>
      'Pick an address on the map so we can check delivery.';

  @override
  String get locationSetupErrorOutOfZone =>
      'Sorry, we do not deliver to this area yet.';

  @override
  String get locationSetupErrorServicesOff =>
      'Turn on location services to continue.';

  @override
  String get locationSetupErrorPermission =>
      'Location permission is required to find your delivery zone.';

  @override
  String get addressLabelHome => 'Home';

  @override
  String get addressLabelWork => 'Work';

  @override
  String get addressLabelOther => 'Other';

  @override
  String get rateTitle => 'Rate your order';

  @override
  String get rateStore => 'Rate the store';

  @override
  String get rateStoreSubtitle => 'Product quality & accuracy';

  @override
  String get rateDelivery => 'Rate the delivery';

  @override
  String get rateDeliverySubtitle => 'Speed & rider experience';

  @override
  String get rateCommentHint => 'Add a comment (optional)…';

  @override
  String get rateSubmit => 'Submit rating';

  @override
  String get ratePickStars => 'Tap the stars to rate the store first.';

  @override
  String get rateThanks => 'Thanks — your rating helps other shoppers.';

  @override
  String get rateFailed => 'We couldn\'t save your rating. Try again.';

  @override
  String get rateStoreFallback => 'The store';

  @override
  String get rateRiderFallback => 'Your rider';

  @override
  String get notificationsTitle => 'Notifications';

  @override
  String get notificationsEmptyTitle => 'No notifications yet';

  @override
  String get notificationsEmptyBody =>
      'Updates about your orders will show up here.';

  @override
  String get notificationsMarkAllRead => 'Mark all read';

  @override
  String get notificationsLoadFailed => 'We couldn\'t load your notifications.';

  @override
  String get profileEditTitle => 'Edit profile';

  @override
  String get profileEditSubtitle =>
      'Keep your name, email and photo up to date.';

  @override
  String get profileSaved => 'Profile updated';

  @override
  String get profilePhotoFailed =>
      'We couldn\'t upload that photo. Try another one.';

  @override
  String profileMessagesNew(int count) {
    return '$count new';
  }

  @override
  String get profileStores => 'Stores';

  @override
  String get profileInviteFriends => 'Invite friends';

  @override
  String get referralTitle => 'Invite friends';

  @override
  String referralBody(String app) {
    return 'Share your personal code with friends who are new to $app.';
  }

  @override
  String get referralYourCode => 'Your code';

  @override
  String get referralNoCode =>
      'Your invite code appears here once your account is ready.';

  @override
  String get referralCopied => 'Code copied';

  @override
  String get referralShareButton => 'Share invite';

  @override
  String referralShareMessage(String app, String code) {
    return 'Join me on $app! Use my code $code when you sign up.';
  }

  @override
  String get referralHowTitle => 'How it works';

  @override
  String get referralStep1 => 'Share your code with a friend.';

  @override
  String get referralStep2 => 'They enter it when they create their account.';

  @override
  String get referralStep3 =>
      'Any invite rewards running in your area are added to your wallet.';

  @override
  String get helpTitle => 'Help & support';

  @override
  String get helpCallUs => 'Call us';

  @override
  String get helpEmailUs => 'Email us';

  @override
  String get helpTopicsTitle => 'Common questions';

  @override
  String get helpOrderTitle => 'Need help with an order?';

  @override
  String get helpOrderBody =>
      'Open the order to chat with your rider or see its latest status.';

  @override
  String get helpOrderButton => 'View my orders';

  @override
  String get helpNoContacts => 'Support contacts haven\'t been set up yet.';

  @override
  String helpCannotOpen(String target) {
    return 'Couldn\'t open $target.';
  }

  @override
  String get helpQWhere => 'Where is my order?';

  @override
  String get helpAWhere =>
      'Go to Profile, then My orders, and tap the order. Live status, the rider\'s location and a chat with your rider are all on that screen.';

  @override
  String get helpQCancel => 'Can I cancel an order?';

  @override
  String get helpACancel =>
      'Yes, until the store accepts it. Open the order and tap Cancel. After that, contact support.';

  @override
  String get helpQRefund => 'How do refunds work?';

  @override
  String get helpARefund =>
      'If a store rejects or cancels a paid order, the amount is returned to your original payment method or wallet. For anything else, contact support with your order number.';

  @override
  String get helpQSnap => 'How does Snap to Shop work?';

  @override
  String get helpASnap =>
      'Take or pick a photo of a product and we\'ll find matching items from stores that deliver to you.';

  @override
  String get helpQWallet => 'How does the wallet work?';

  @override
  String get helpAWallet =>
      'Top up from the Wallet screen and pay for orders with your balance at checkout. Your balance is in your market\'s currency.';

  @override
  String get trackingHelp => 'Help';

  @override
  String get trackingCallFailed => 'Couldn\'t start a call to your rider.';

  @override
  String get orderPlacedTitle => 'Order placed';

  @override
  String orderPlacedBody(String store) {
    return 'We\'ve sent your order to $store. We\'ll notify you as soon as they accept it.';
  }

  @override
  String orderPlacedNumber(String number) {
    return 'Order $number';
  }

  @override
  String get orderPlacedTrack => 'Track order';

  @override
  String get orderPlacedContinue => 'Continue shopping';

  @override
  String get cartAddedTitle => 'Added to cart';

  @override
  String get cartViewCart => 'View cart';

  @override
  String get snapTitle => 'Snap to Shop';

  @override
  String get snapCaptureHeadline => 'Find it from a photo';

  @override
  String get snapCaptureBody =>
      'Take a photo of a product or choose one from your gallery, and we\'ll find matching items near you.';

  @override
  String get snapTipCenter => 'Center the item in good light';

  @override
  String get snapTipOneItem => 'One product per photo works best';

  @override
  String get snapTipBackground => 'Plain backgrounds give sharper matches';

  @override
  String get snapTakePhoto => 'Take a photo';

  @override
  String get snapChooseFromGallery => 'Choose from gallery';

  @override
  String get snapCameraDenied =>
      'Camera access is turned off. Allow it in Settings, or choose a photo from your gallery.';

  @override
  String get snapGalleryDenied =>
      'Photo access is turned off. Allow it in Settings to choose a photo.';

  @override
  String get snapCameraUnavailable =>
      'Camera unavailable. Try choosing a photo from your gallery.';

  @override
  String get snapReadFailed => 'Couldn\'t read that image. Try another photo.';

  @override
  String get snapAnalyzing => 'Analyzing your photo…';

  @override
  String get snapStepDetect => 'Detecting the product';

  @override
  String get snapStepAttributes => 'Reading the brand, size and color';

  @override
  String get snapStepMatches => 'Finding matches near you';

  @override
  String get snapAnalyzeFailedTitle => 'We couldn\'t analyze that photo';

  @override
  String get snapAnalyzeFailedBody =>
      'Check your connection and try again, or retake the photo.';

  @override
  String get snapNoPhotoTitle => 'No photo captured';

  @override
  String get snapNoPhotoBody =>
      'Take a photo or choose one from your gallery to search.';

  @override
  String get snapRetake => 'Retake';

  @override
  String get snapLowConfidence =>
      'Low visual confidence — showing closest category matches';

  @override
  String get snapDetected => 'Detected';

  @override
  String get snapRefine => 'Refine';

  @override
  String get snapNoDetails => 'No details detected';

  @override
  String get snapYourPhoto => 'Your photo';

  @override
  String get snapRefineTitle => 'Refine your search';

  @override
  String get snapRefineSubtitle => 'Narrow the matches by price.';

  @override
  String get snapWhatWeSaw => 'WHAT WE SAW';

  @override
  String get snapMaxPrice => 'MAX PRICE';

  @override
  String snapAttributeLine(String label, String value) {
    return '$label: $value';
  }

  @override
  String snapShowMatches(int count) {
    return 'Show matches ($count)';
  }

  @override
  String get storeNotFoundTitle => 'Store not found';

  @override
  String get storeNotFoundBody =>
      'This store may have closed or is no longer available.';

  @override
  String get storeLoadFailedBody =>
      'We couldn\'t load this store. Check your connection and try again.';

  @override
  String get storeTabAll => 'All';

  @override
  String get storeTabTopRated => 'Top rated';

  @override
  String get storeTabNewest => 'New';

  @override
  String get storeTabLowestPrice => 'Lowest price';

  @override
  String get storeNoProducts => 'No products yet';

  @override
  String get storeProductsLoadFailed => 'Couldn\'t load products';

  @override
  String get storeLoadMoreFailed => 'Couldn\'t load more products';

  @override
  String storeReviewCount(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count reviews',
      one: '1 review',
    );
    return '$_temp0';
  }

  @override
  String storeOrdersCount(String orders) {
    return '$orders orders';
  }

  @override
  String get storeFreeDelivery => 'Free delivery';

  @override
  String storeDeliveryFee(String fee) {
    return '$fee delivery';
  }

  @override
  String storeFreeDeliveryOver(String amount) {
    return 'free over $amount';
  }

  @override
  String storeShareText(String store, String app) {
    return 'Check out $store on $app';
  }

  @override
  String get storeVerified => 'Verified store';

  @override
  String get storeFeaturedTitle => 'Featured stores';

  @override
  String get storeNoShops => 'No shops found';

  @override
  String get productCouldNotAddTitle => 'Could not add';

  @override
  String get productCouldNotAddBody =>
      'This item could not be added to your cart.';

  @override
  String get productAiListing => 'AI listing';

  @override
  String get productInStock => 'In stock';

  @override
  String get productOutOfStock => 'Out of stock';

  @override
  String get productRequiresPrescription => 'Prescription required';

  @override
  String get productDescription => 'Description';

  @override
  String get productSimilarItems => 'Similar items';

  @override
  String get productFrequentlyBought => 'Frequently bought together';

  @override
  String get productAddToCart => 'Add to cart';

  @override
  String get productVerified => 'Verified';

  @override
  String get productVisitStore => 'Visit store';

  @override
  String get productOptions => 'Options';

  @override
  String get productNotFound => 'This product isn\'t available anymore.';

  @override
  String get productLoadFailed =>
      'Could not load this product. Check your connection and try again.';

  @override
  String productVariantPriceDelta(String label, String price) {
    return '$label · +$price';
  }

  @override
  String productSaveDiscount(String amount) {
    return 'Save $amount';
  }

  @override
  String productReviewCount(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count reviews',
      one: '1 review',
    );
    return '$_temp0';
  }

  @override
  String productShareText(String title, String price, String app) {
    return 'Check out $title ($price) on $app';
  }

  @override
  String productShareTextFromStore(
      String title, String price, String store, String app) {
    return 'Check out $title ($price) from $store on $app';
  }

  @override
  String get dishInvalid => 'Invalid dish';

  @override
  String get dishNotFound => 'Dish not found';

  @override
  String get dishLoadFailed => 'We couldn\'t load this dish.';

  @override
  String get dishNoteHint => 'Add a note for the kitchen…';

  @override
  String get dishUnavailableNow => 'This dish can\'t be ordered right now.';

  @override
  String get dishAddItem => 'Add item';

  @override
  String get dishRuleChooseOne => 'Choose 1';

  @override
  String get dishRuleUpToOne => 'Choose up to 1';

  @override
  String dishRuleChooseN(int count) {
    return 'Choose $count';
  }

  @override
  String dishRuleChooseRange(int min, int max) {
    return 'Choose $min to $max';
  }

  @override
  String dishRuleUpToN(int count) {
    return 'Choose up to $count';
  }

  @override
  String dishRuleAtLeastN(int count) {
    return 'Choose at least $count';
  }

  @override
  String dishPickRequired(String group) {
    return 'Please choose a $group.';
  }

  @override
  String dishPickAtLeast(int count, String group) {
    return 'Pick at least $count from $group.';
  }

  @override
  String get dishOptionUnavailable => 'Unavailable';

  @override
  String get common2TryAgain => 'Try again';

  @override
  String get common2GoBack => 'Go back';

  @override
  String get common2NetworkError =>
      'Could not reach the server. Check your connection and try again.';

  @override
  String get common2SessionExpired =>
      'Your session has expired. Please sign in again.';

  @override
  String get authResendCode => 'Resend code';

  @override
  String get authCodeResent => 'We sent you a new code.';

  @override
  String authTermsApp(String app) {
    return 'By continuing you agree to $app\'s Terms & Privacy Policy.';
  }

  @override
  String onbWelcomeSlide1BodyApp(String app) {
    return 'Aim your camera at anything you like — $app finds it from sellers near you.';
  }

  @override
  String get onbSplashTagline => 'Everything you need, delivered fast.';

  @override
  String get onbEmailHint => 'name@example.com';

  @override
  String get profileShopping => 'Shopping';

  @override
  String get profileAccount => 'Account';

  @override
  String get profileMyOrders => 'My orders';

  @override
  String get profileMessages => 'Messages';

  @override
  String get profileAddresses => 'Addresses';

  @override
  String get profileAddContact => 'Add your contact details';

  @override
  String get profileYourAccount => 'Your account';

  @override
  String get profileWalletBalance => 'Wallet balance';

  @override
  String get settingsTerms => 'Terms of service';

  @override
  String get settingsPrivacy => 'Privacy policy';

  @override
  String get addressAddNew => 'Add new address';

  @override
  String get addressDefaultHint =>
      'Tap an address to make it your default — new orders are delivered there.';

  @override
  String get addressEmptyTitle => 'No saved addresses yet';

  @override
  String get addressEmptyBody =>
      'Add one so checkout knows where to send your orders.';

  @override
  String get addressDefaultBadge => 'Default';

  @override
  String get addressEditTitle => 'Edit address';

  @override
  String get addressAddTitle => 'Add address';

  @override
  String get addressSearchLabel => 'Search address';

  @override
  String get addressSearchHint => 'Street, area or landmark';

  @override
  String get addressLine2Label => 'Apartment, floor, building (optional)';

  @override
  String get addressLine2Hint => 'Apt 4B';

  @override
  String get addressNoteLabel => 'Delivery note (optional)';

  @override
  String get addressNoteHint => 'Leave at door';

  @override
  String get addressSaveAs => 'Save as';

  @override
  String get addressCustomLabelHint => 'Mom\'s place';

  @override
  String get addressSaveChanges => 'Save changes';

  @override
  String get addressSave => 'Save address';

  @override
  String get addressDeleteTitle => 'Delete this address?';

  @override
  String get addressDeleteBody => 'It will be removed from your account.';

  @override
  String get addressSetDefault => 'Set as default';

  @override
  String get addressSetDefaultBody =>
      'Orders are delivered here unless you change it.';

  @override
  String get addressErrorPickStreet =>
      'Search for your address and pick it from the list.';

  @override
  String get addressErrorPickFromSearch =>
      'Pick the address from search so we can check delivery.';

  @override
  String get addressErrorName => 'Give this address a name.';

  @override
  String get walletAvailableBalance => 'Available balance';

  @override
  String get walletTopUp => 'Top up';

  @override
  String get walletTransactions => 'Transactions';

  @override
  String get walletNoActivity => 'No wallet activity yet.';

  @override
  String get walletLoadFailed => 'We couldn\'t load your wallet.';

  @override
  String get walletTopUpTitle => 'Top up wallet';

  @override
  String walletTopUpAdded(String amount) {
    return 'Added $amount to your wallet.';
  }

  @override
  String get walletOtherAmount => 'Enter another amount';

  @override
  String get walletPayWith => 'Pay with';

  @override
  String get walletAddFunds => 'Add funds';

  @override
  String walletAddAmount(String amount) {
    return 'Add $amount';
  }

  @override
  String get walletInvalidAmount => 'Enter a valid amount.';

  @override
  String walletMinTopUp(String amount) {
    return 'Minimum top-up is $amount.';
  }

  @override
  String walletMaxTopUp(String amount) {
    return 'Maximum top-up is $amount.';
  }

  @override
  String get walletChooseMethod => 'Choose a payment method first.';

  @override
  String get ordersTabActive => 'Active';

  @override
  String get ordersTabPast => 'Past';

  @override
  String get ordersCannotReorder => 'Cannot reorder';

  @override
  String get ordersItemsUnavailable => 'These items are no longer available.';

  @override
  String get ordersLoadFailed => 'We couldn\'t load your orders.';

  @override
  String get ordersEmptyActiveTitle => 'No orders in progress';

  @override
  String get ordersEmptyActiveBody =>
      'Your live orders and their progress will show up here.';

  @override
  String get ordersEmptyPastTitle => 'No past orders yet';

  @override
  String get ordersEmptyPastBody =>
      'Delivered and cancelled orders are kept here.';

  @override
  String get ordersThisWeek => 'This week';

  @override
  String get ordersEarlier => 'Earlier';

  @override
  String ordersItemCount(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count items',
      one: '1 item',
    );
    return '$_temp0';
  }

  @override
  String ordersStatusPreparing(String status) {
    return '$status · preparing';
  }

  @override
  String get ordersArrivingSoon => 'Arriving soon';

  @override
  String ordersArrivingIn(int minutes) {
    return 'Arriving in ~$minutes min';
  }

  @override
  String ordersRiderNearby(String eta, String rider) {
    return '$eta · $rider is nearby';
  }

  @override
  String get ordersWaitingStore => 'Waiting for the store to confirm';

  @override
  String get ordersWaitingRestaurant => 'Waiting for the restaurant to confirm';

  @override
  String get ordersWaitingPharmacist => 'Waiting for the pharmacist to confirm';

  @override
  String get ordersWaitingCourier => 'Waiting for the courier to confirm';

  @override
  String get ordersPreparing => 'Preparing your order';

  @override
  String ordersEstimatedDelivery(String time) {
    return 'Estimated delivery $time';
  }

  @override
  String get ordersTrack => 'Track';

  @override
  String get ordersDelivered => 'Delivered';

  @override
  String get ordersReorder => 'Reorder';

  @override
  String get ordersRate => 'Rate order';

  @override
  String get ordersReceipt => 'Receipt';

  @override
  String ordersPlacedOn(String date) {
    return 'Placed $date';
  }

  @override
  String get ordersPaid => 'Paid';

  @override
  String get ordersUnpaid => 'Not paid';

  @override
  String get trackingCancelTitle => 'Cancel order?';

  @override
  String get trackingCancelOrder => 'Cancel order';

  @override
  String get trackingKeepIt => 'Keep it';

  @override
  String get trackingCancelBody =>
      'The store will be notified and any payment will be refunded.';

  @override
  String get trackingCancelled => 'Your order has been cancelled.';

  @override
  String get trackingCancelFailed => 'This order could no longer be cancelled.';

  @override
  String get trackingOrderFallback => 'Order';

  @override
  String get trackingNotFound => 'This order could not be found.';

  @override
  String get trackingLoadFailed => 'We couldn\'t load this order.';

  @override
  String get trackingStore => 'Store';

  @override
  String get trackingDeliveryAddress => 'Delivery address';

  @override
  String get trackingRider => 'Rider';

  @override
  String trackingAboutMin(int minutes) {
    return 'About $minutes min';
  }

  @override
  String trackingArrivingIn(int minutes) {
    return 'Arriving in about $minutes min';
  }

  @override
  String get trackingLive => 'Live';

  @override
  String trackingMinAway(int minutes) {
    return '$minutes min away';
  }

  @override
  String get trackingOrderStatus => 'Order status';

  @override
  String trackingConfirmedBy(String store) {
    return 'Confirmed by $store';
  }

  @override
  String trackingItems(int count) {
    return 'Items ($count)';
  }

  @override
  String get trackingDiscount => 'Discount';

  @override
  String get trackingDelivery => 'Delivery';

  @override
  String get trackingServiceFee => 'Service fee';

  @override
  String get trackingTip => 'Tip';

  @override
  String get chatSayHelloRider => 'Say hello to your rider';

  @override
  String get chatSayHelloDoctor => 'Say hello to your doctor';

  @override
  String get chatSayHelloStore => 'Say hello to the store';

  @override
  String get chatHintRider => 'Message your rider…';

  @override
  String get chatHintDoctor => 'Message your doctor…';

  @override
  String get chatHintStore => 'Message the store…';

  @override
  String get chatTypeRider => 'Rider';

  @override
  String get chatTypeDoctor => 'Doctor';

  @override
  String get chatTypeStore => 'Store';

  @override
  String get chatQrWhereAreYou => 'Where are you?';

  @override
  String get chatQrAtGate => 'I\'m at the gate';

  @override
  String get chatQrCallMe => 'Please call me';

  @override
  String get chatQrThanks => 'Thanks!';

  @override
  String get chatQrDoctorHello => 'Hello, doctor';

  @override
  String get chatQrDoctorMedication => 'I have a question about my medication';

  @override
  String get chatQrDoctorSymptoms => 'I\'d like to describe my symptoms';

  @override
  String get chatQrStoreReady => 'Is my order ready?';

  @override
  String get chatQrStoreChange => 'Can I change my order?';

  @override
  String get chatSendFailed => 'Couldn\'t send';

  @override
  String get chatSendFailedBody => 'Please try again.';

  @override
  String get chatNotFound => 'Conversation not found.';

  @override
  String chatOrderTagId(int id) {
    return 'Order #$id';
  }

  @override
  String get chatNow => 'Now';

  @override
  String chatMinutesShort(int count) {
    return '${count}m';
  }

  @override
  String chatDaysShort(int count) {
    return '${count}d';
  }

  @override
  String get chatSearchHint => 'Search messages';

  @override
  String get chatEmpty =>
      'No chats yet.\nOpen an active delivery to message your rider.';

  @override
  String chatYouPrefix(String text) {
    return 'You: $text';
  }

  @override
  String get chatNoMessages => 'No messages yet';

  @override
  String get navHome => 'Home';

  @override
  String get navCart => 'Cart';

  @override
  String get navProfile => 'Profile';

  @override
  String get homeModuleFood => 'Food';

  @override
  String get foodCravingTitle => 'What are you craving?';

  @override
  String get foodRestaurants => 'Restaurants';

  @override
  String get foodLoadFailed =>
      'We couldn\'t load restaurants. Check your connection and try again.';

  @override
  String get foodFilterAll => 'All';

  @override
  String get foodFilterNearby => 'Nearby';

  @override
  String get foodFilterTopRated => 'Top rated';

  @override
  String get foodFilterOffers => 'Offers';

  @override
  String get foodFilterFreeDelivery => 'Free delivery';

  @override
  String get foodFilterUnder30 => 'Under 30 min';

  @override
  String get foodTopRatedNearYou => 'Top rated near you';

  @override
  String get foodTrendingNow => 'Trending now';

  @override
  String get foodOffersForYou => 'Offers for you';

  @override
  String get foodFastestNearYou => 'Fastest near you';

  @override
  String get foodSearchHint => 'Search dishes & restaurants';

  @override
  String get foodNoRestaurantsMatch => 'No restaurants match this filter yet';

  @override
  String get foodFreeDelivery => 'Free delivery';

  @override
  String get foodVerifiedStore => 'Verified store';

  @override
  String get foodRestaurantLoadFailed => 'We couldn\'t load this restaurant.';

  @override
  String foodRatingsCount(String count) {
    return '$count ratings';
  }

  @override
  String get foodDeliveryTime => 'Delivery time';

  @override
  String get foodDeliveryFee => 'Delivery fee';

  @override
  String get foodMenuPopular => 'Popular';

  @override
  String get foodNoItemsInCategory => 'No items in this category';

  @override
  String get foodSearchIdleTitle => 'Find restaurants';

  @override
  String get foodSearchIdleBody =>
      'Search by restaurant name or a dish on the menu';

  @override
  String get foodSearchFailed =>
      'Search failed. Check your connection and try again.';

  @override
  String foodSearchNoResults(String query) {
    return 'No restaurants for “$query”';
  }

  @override
  String get foodSearchFieldHint => 'Search restaurants & dishes';

  @override
  String get promoKicker => 'PROMO';

  @override
  String get categoryLoadFailed =>
      'Could not load this category. Check your connection and try again.';

  @override
  String get categoryNotFound => 'This category isn\'t available.';

  @override
  String get categoryStoresNearYou => 'Stores near you';

  @override
  String get categoryPopularNow => 'Popular right now';

  @override
  String categorySeeAllCount(int count) {
    return 'See all $count';
  }

  @override
  String get categoryEmpty => 'Nothing in this category in your area yet.';

  @override
  String categoryStoreCount(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count stores',
      one: '1 store',
    );
    return '$_temp0';
  }

  @override
  String categorySearchIn(String category) {
    return 'Search in $category';
  }

  @override
  String get categoryAllTitle => 'All categories';

  @override
  String categoryBrowseCount(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'Browse $count departments',
      one: 'Browse 1 department',
    );
    return '$_temp0';
  }

  @override
  String get categoryListLoadFailed =>
      'Could not load categories. Check your connection and try again.';

  @override
  String get categoryListEmpty => 'No categories yet.';

  @override
  String promoFromPrice(String price) {
    return 'From $price';
  }

  @override
  String promoPercentOff(String percent) {
    return '$percent% off';
  }

  @override
  String promoAmountOff(String amount) {
    return '$amount off';
  }

  @override
  String get promoSpecialPrice => 'Special price';

  @override
  String get promoSpecialOffer => 'Special offer';

  @override
  String get promoLoadFailed =>
      'Could not load this promotion. Check your connection and try again.';

  @override
  String get promoNotFound => 'This promotion has ended or isn\'t available.';

  @override
  String promoProductCount(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count products',
      one: '1 product',
      zero: 'No products',
    );
    return '$_temp0';
  }

  @override
  String get promoNoProducts =>
      'No products in this promotion in your area yet.';

  @override
  String promoUseCode(String code) {
    return 'Use code $code';
  }

  @override
  String searchMatchCount(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count matches',
      one: '1 match',
      zero: 'No matches',
    );
    return '$_temp0';
  }

  @override
  String get searchRankedBySimilarity => 'Ranked by similarity';

  @override
  String get searchRecent => 'Recent';

  @override
  String get searchNoRecent => 'No recent searches';

  @override
  String get searchTrending => 'Trending near you';

  @override
  String get searchNoTrending => 'No trending searches yet';

  @override
  String get searchSnapCardBody =>
      'Can\'t describe it? Point your camera at it.';

  @override
  String get searchPharmacyAll => 'All';

  @override
  String get searchPharmacyPrescription => 'Prescription';

  @override
  String get searchPharmacyOtc => 'Over-the-counter';

  @override
  String get searchPharmacyBrand => 'Brand';

  @override
  String get searchFilters => 'Filters';

  @override
  String searchFiltersCount(int count) {
    return 'Filters ($count)';
  }

  @override
  String get searchSortBy => 'Sort by';

  @override
  String get searchSortRelevance => 'Best match';

  @override
  String get searchSortPrice => 'Lowest price';

  @override
  String get searchSortRating => 'Top rated';

  @override
  String get searchSortNewest => 'Newest';

  @override
  String searchItemCount(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count items',
      one: '1 item',
      zero: 'No items',
    );
    return '$_temp0';
  }

  @override
  String searchResultCount(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count results',
      one: '1 result',
      zero: 'No results',
    );
    return '$_temp0';
  }

  @override
  String searchShowResults(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'Show $count results',
      one: 'Show 1 result',
      zero: 'No results',
    );
    return '$_temp0';
  }

  @override
  String get searchLoadFailed =>
      'Could not load results. Check your connection and try again.';

  @override
  String get searchNoProducts => 'No products found';

  @override
  String searchNoResultsFor(String term) {
    return 'No results for “$term”';
  }

  @override
  String get searchVisualMatches => 'Visual matches';

  @override
  String get searchHintGrocery => 'Search grocery';

  @override
  String get searchHintProducts => 'Search products';

  @override
  String get searchRxBadge => 'Rx';

  @override
  String get searchOtcBadge => 'OTC';

  @override
  String get searchPrice => 'Price';

  @override
  String get searchPriceMin => 'Min';

  @override
  String get searchPriceMax => 'Max';

  @override
  String get searchInStockOnly => 'In stock only';

  @override
  String get searchReset => 'Reset';

  @override
  String get cartAddMoreItems => 'Add more items';

  @override
  String get cartBackToCarts => 'Back to your carts';

  @override
  String get cartCheckout => 'Checkout';

  @override
  String cartDeliveryIn(String eta) {
    return 'Delivery in $eta';
  }

  @override
  String get cartEmptyBody =>
      'Add items from grocery, a restaurant, or a shop to get started.';

  @override
  String get cartEmptyTitle => 'Your carts are empty';

  @override
  String get cartFeesAtCheckout =>
      'Delivery, service fee, tip and promo codes are calculated at checkout.';

  @override
  String cartGoToCheckout(int count, String subtotal) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count items',
      one: '1 item',
    );
    return '$_temp0 · Checkout · $subtotal';
  }

  @override
  String cartItemsSubtotal(int count, String subtotal) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count items',
      one: '1 item',
    );
    return '$_temp0 · $subtotal';
  }

  @override
  String get cartKindGrocery => 'Grocery';

  @override
  String get cartKindRestaurant => 'Restaurant';

  @override
  String get cartKindShop => 'Shop';

  @override
  String cartQtyTimes(int qty) {
    return '$qty×';
  }

  @override
  String get cartStartShopping => 'Start shopping';

  @override
  String get cartThisCartEmpty => 'This cart is empty';

  @override
  String get cartYourCarts => 'Your carts';

  @override
  String get checkoutAddMore => 'Add more';

  @override
  String get checkoutAddressLoadError => 'Could not load your saved addresses.';

  @override
  String get checkoutBasketEmpty => 'This basket is empty.';

  @override
  String get checkoutCalculating => 'Calculating your total…';

  @override
  String get checkoutChange => 'Change';

  @override
  String get checkoutCustomTipInvalid => 'Enter a valid amount.';

  @override
  String checkoutCustomTipMax(String amount) {
    return 'Tips can be at most $amount.';
  }

  @override
  String get checkoutCustomTipSet => 'Set tip';

  @override
  String get checkoutCustomTipTitle => 'Custom tip';

  @override
  String get checkoutDeliverTo => 'Deliver to';

  @override
  String get checkoutDeliveryFee => 'Delivery fee';

  @override
  String get checkoutDiscount => 'Discount';

  @override
  String get checkoutErrorLoadMethodsOffline =>
      'Could not load payment methods. Check your connection.';

  @override
  String checkoutEta(int minutes) {
    return 'Estimated delivery in about $minutes min';
  }

  @override
  String get checkoutNoAddress =>
      'No delivery address yet. Tap Change to add one.';

  @override
  String get checkoutOrderUnpaidTitle => 'Order saved — not paid';

  @override
  String get checkoutPayment => 'Payment';

  @override
  String checkoutPaymentProcessing(String orderNumber) {
    return 'Your payment for order $orderNumber is still processing. We will update the order once it clears.';
  }

  @override
  String get checkoutPlaceFailed => 'Could not place your order.';

  @override
  String get checkoutPlaceOrder => 'Place order';

  @override
  String checkoutPlaceOrderTotal(String total) {
    return 'Place order · $total';
  }

  @override
  String checkoutPromoApplied(String code) {
    return '$code applied';
  }

  @override
  String checkoutPromoDiscount(String code) {
    return 'Promo ($code)';
  }

  @override
  String get checkoutPromoHint => 'Enter promo code';

  @override
  String get checkoutPromoInvalid =>
      'This promo code is not valid for this order.';

  @override
  String get checkoutPromoTitle => 'Promo code';

  @override
  String get checkoutQuoteNetworkError =>
      'Could not calculate your total. Check your connection and try again.';

  @override
  String get checkoutRiderTip => 'Rider tip';

  @override
  String get checkoutRxRequired =>
      'One or more items need an approved prescription. Tap to upload one.';

  @override
  String get checkoutServiceFee => 'Service fee';

  @override
  String get checkoutSetDeliveryLocation => 'Set delivery location';

  @override
  String get checkoutSingleStoreNote =>
      'Single-store checkout — one delivery from your cart.';

  @override
  String get checkoutTipOther => 'Other';

  @override
  String get checkoutTipYourRider => 'Tip your rider';

  @override
  String get checkoutTitle => 'Checkout';

  @override
  String get checkoutYourOrder => 'Your order';

  @override
  String get consultBookTitle => 'Book consultation';

  @override
  String get consultBookingFailed =>
      'Could not book the consultation. Please try again.';

  @override
  String consultButton(String fee) {
    return 'Consult · $fee';
  }

  @override
  String get consultChatOnlyNote =>
      'Video calling is coming soon — this consultation takes place over chat.';

  @override
  String get consultMethodsError => 'Could not load payment methods.';

  @override
  String consultRetryPayment(String fee) {
    return 'Retry payment · $fee';
  }

  @override
  String get consultUnpaidSaved =>
      'Your consultation is booked but not paid yet — tap Retry payment to pay for it.';

  @override
  String get doctorAvailableNow => 'Available now';

  @override
  String get doctorBook => 'Book';

  @override
  String get doctorConsult => 'Consult';

  @override
  String get doctorEmpty =>
      'No doctors available for this specialty right now.';

  @override
  String get doctorEmptyOnline =>
      'No doctors are online for this specialty right now.';

  @override
  String get doctorFeePrefix => 'Fee';

  @override
  String doctorHeroFrom(String fee) {
    return 'from $fee per consultation';
  }

  @override
  String doctorHeroOnline(int count) {
    return '$count online now';
  }

  @override
  String get doctorHeroTitle => 'Talk to a doctor';

  @override
  String get doctorHeroVerified => 'Verified doctors';

  @override
  String get doctorListSubtitle => 'Chat consultations with verified doctors';

  @override
  String get doctorListTitle => 'Consult a doctor';

  @override
  String get doctorLoadError =>
      'Could not load doctors. Check your connection and try again.';

  @override
  String get doctorNextPrefix => 'Next:';

  @override
  String get doctorOnlineNow => 'Online now';

  @override
  String get doctorSpecialtyChild => 'Child';

  @override
  String get doctorSpecialtyDental => 'Dental';

  @override
  String get doctorSpecialtyGeneral => 'General';

  @override
  String get doctorSpecialtyMental => 'Mental health';

  @override
  String get doctorSpecialtySkinHair => 'Skin & hair';

  @override
  String get doctorSpecialtyWomens => 'Women\'s health';

  @override
  String get doctorUnavailable => 'Unavailable';

  @override
  String get doctorVerifiedNote =>
      'All doctors are verified. Get a digital prescription you can fill in the app.';

  @override
  String doctorYearsExp(int years) {
    String _temp0 = intl.Intl.pluralLogic(
      years,
      locale: localeName,
      other: '$years yrs exp',
      one: '1 yr exp',
    );
    return '$_temp0';
  }

  @override
  String get labAddAddress => 'Add address';

  @override
  String get labAdded => 'Added';

  @override
  String get labAvailableSlots => 'Available slots';

  @override
  String get labBookFailed => 'Could not book your slot. Please try again.';

  @override
  String get labBooked =>
      'Lab test booked. A phlebotomist will visit at your chosen slot.';

  @override
  String get labCatalogSubtitle => 'Home sample collection';

  @override
  String get labCatalogTitle => 'Book a lab test';

  @override
  String labChooseSlotCount(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'Choose a slot · $count tests',
      one: 'Choose a slot · 1 test',
    );
    return '$_temp0';
  }

  @override
  String get labCollectionAddress => 'Collection address';

  @override
  String get labEmptyCatalog => 'No lab tests are available right now.';

  @override
  String get labHomeCollectionBody =>
      'A phlebotomist visits you at the slot you choose.';

  @override
  String get labHomeCollectionTitle => 'Free home sample collection';

  @override
  String get labIndividualTests => 'Individual tests';

  @override
  String get labLoadError =>
      'Could not load lab tests. Check your connection and try again.';

  @override
  String get labNoAddresses => 'No saved addresses yet.';

  @override
  String get labNoFasting => 'No fasting';

  @override
  String labNoResults(String query) {
    return 'No tests match \"$query\".';
  }

  @override
  String labParameters(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count parameters',
      one: '1 parameter',
    );
    return '$_temp0';
  }

  @override
  String get labPopularPackages => 'Popular packages';

  @override
  String labReportIn(String time) {
    return 'Report $time';
  }

  @override
  String get labSearchHint => 'Search tests, e.g. CBC, thyroid…';

  @override
  String labSlotLabel(String day, String time) {
    return '$day · $time';
  }

  @override
  String get labSlotPassed => 'That slot has passed. Please pick another one.';

  @override
  String get labSlotTitle => 'Choose a slot';

  @override
  String get labStepLoadError =>
      'Could not load your addresses and payment methods.';

  @override
  String get patientAddFailed => 'Could not add this person. Please try again.';

  @override
  String get patientAddMember => 'Add member';

  @override
  String get patientAddTitle => 'Add family member';

  @override
  String get patientMyself => 'Myself';

  @override
  String get patientName => 'Name';

  @override
  String get patientNameHint => 'Full name';

  @override
  String get patientRelation => 'Relation';

  @override
  String get patientRelationChild => 'Child';

  @override
  String get patientRelationOther => 'Other';

  @override
  String get patientRelationParent => 'Parent';

  @override
  String get patientRelationSpouse => 'Spouse';

  @override
  String get patientWhoFor => 'Who is this for?';

  @override
  String get payRefunded => 'This payment was refunded.';

  @override
  String get payStillProcessing => 'Your payment is still processing.';

  @override
  String get payWith => 'Pay with';

  @override
  String get rxApproveAndPay => 'Approve & pay';

  @override
  String get rxDropzoneBody => 'Clear photo or PDF · JPG, PNG · up to 10 MB';

  @override
  String get rxExpiredBody => 'Upload a new prescription to order again.';

  @override
  String get rxExpiredTitle => 'This prescription has expired';

  @override
  String get rxFiles => 'Files';

  @override
  String rxFilesAdded(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count files added',
      one: '1 file added',
    );
    return '$_temp0';
  }

  @override
  String rxFilesCount(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count files',
      one: '1 file',
    );
    return '$_temp0';
  }

  @override
  String rxForPatient(String name) {
    return 'For $name';
  }

  @override
  String get rxGallery => 'Gallery';

  @override
  String get rxHow1Body => 'Snap a photo or attach a file from your doctor.';

  @override
  String get rxHow2Body =>
      'A licensed pharmacist checks the dosage and confirms the price.';

  @override
  String get rxHow2Title => 'Pharmacist reviews it';

  @override
  String get rxHow3Body =>
      'We send you the quote — you approve it before we prepare your order.';

  @override
  String get rxHow4Body => 'Discreet delivery to your address.';

  @override
  String get rxHow4Title => 'Delivered to your door';

  @override
  String get rxHowItWorks => 'How it works';

  @override
  String get rxListEmptyBody =>
      'Upload a prescription and a pharmacist will review it and send you a quote.';

  @override
  String get rxListEmptyTitle => 'No prescriptions yet';

  @override
  String rxListItemTitle(String id) {
    return 'Prescription #$id';
  }

  @override
  String get rxListTitle => 'My prescriptions';

  @override
  String get rxLoadError =>
      'Could not load your prescriptions. Check your connection and try again.';

  @override
  String get rxPayStartFailed => 'Could not start payment. Please try again.';

  @override
  String get rxPaymentConfirmed =>
      'Payment confirmed. Your pharmacy order is on its way.';

  @override
  String get rxPharmacistQuote => 'Pharmacist quote';

  @override
  String get rxPrivacyNote =>
      'Your prescription is private. Only the assigned pharmacist can view it.';

  @override
  String rxQuoteAmount(String amount) {
    return 'Quote: $amount';
  }

  @override
  String get rxRejectedTitle => 'Could not be fulfilled';

  @override
  String get rxSendToPharmacist => 'Send to pharmacist';

  @override
  String get rxStatusApproved => 'Confirmed';

  @override
  String get rxStatusExpired => 'Expired';

  @override
  String get rxStatusLoadError => 'Could not load this prescription.';

  @override
  String get rxStatusQuoted => 'Quote ready';

  @override
  String get rxStatusRejected => 'Rejected';

  @override
  String get rxStatusSubmitted => 'Submitted';

  @override
  String get rxStatusTitle => 'Prescription status';

  @override
  String get rxStatusUnderReview => 'Pharmacist reviewing';

  @override
  String get rxStepApprovedBody => 'Preparing your order for delivery.';

  @override
  String get rxStepQuotedBody => 'Approve and pay to confirm your order.';

  @override
  String get rxStepReviewBody => 'Checking the dosage and availability.';

  @override
  String get rxStepSubmittedBody => 'A pharmacist will review it shortly.';

  @override
  String get rxSubmitFailed =>
      'Could not send your prescription. Please try again.';

  @override
  String get rxTakePhoto => 'Take photo';

  @override
  String get rxUploadCta => 'Upload a prescription';

  @override
  String get rxUploadSubtitle => 'Reviewed by a licensed pharmacist';

  @override
  String get rxUploadTitle => 'Order with prescription';

  @override
  String get rxUploadYourRx => 'Upload your prescription';

  @override
  String get rxViewMyOrders => 'View my orders';

  @override
  String get rxViewOrder => 'View order';

  @override
  String labConfirmBooking(String total) {
    return 'Confirm booking · $total';
  }

  @override
  String get trackingUnpaidTitle => 'Payment not completed';

  @override
  String get trackingUnpaidBody =>
      'Your order is saved but hasn\'t been paid yet.';

  @override
  String get trackingPayNow => 'Pay now';

  @override
  String get trackingPaymentReceived => 'Payment received.';

  @override
  String get trackingChooseMethod => 'Choose a payment method';

  @override
  String get homeSetDeliveryLocation => 'Set delivery location';

  @override
  String get homeDeliverTo => 'Deliver to';

  @override
  String get homeNotifications => 'Notifications';

  @override
  String get homeSearchEverything => 'Search everything';

  @override
  String get homeSnapToShop => 'Snap to shop';

  @override
  String get homeWhatDoYouNeed => 'What do you need?';

  @override
  String get homePopularNearYou => 'Popular near you';

  @override
  String get homeOrderAgain => 'Order again';

  @override
  String get homeMyOrders => 'My orders';

  @override
  String homeDeliveryFeeAmount(String amount) {
    return '$amount delivery';
  }

  @override
  String get homeLoadFailedTitle => 'We couldn\'t load your feed';

  @override
  String get homeLoadFailedBody =>
      'Check your internet connection and try again.';

  @override
  String get homeEmptyNoLocationTitle => 'Set your delivery location';

  @override
  String get homeEmptyNoLocationBody =>
      'Tell us where you are and we\'ll show stores and products that can reach you.';

  @override
  String get homeEmptyNoStoresTitle => 'No stores nearby';

  @override
  String get homeEmptyNoStoresBody =>
      'Nothing is delivering to this area right now. Check back soon or try another address.';

  @override
  String get homeEmptyChooseLocation => 'Choose location';

  @override
  String get homeChangeLocation => 'Change delivery location';

  @override
  String get homeThisAddress => 'this address';

  @override
  String get homeNoCoverageTitle => 'We don\'t deliver here yet';

  @override
  String homeNoCoverageBody(String location) {
    return 'We don\'t deliver to $location yet. Choose an address in an area we serve.';
  }

  @override
  String homeNoCoverageBodyBrand(String app, String location) {
    return '$app doesn\'t deliver to $location yet. Choose an address in an area we serve.';
  }

  @override
  String get homeModuleGrocery => 'Grocery';

  @override
  String get homeModulePharmacy => 'Pharmacy';

  @override
  String get homeModuleShops => 'Shops';

  @override
  String get homeModuleParcel => 'Send a parcel';

  @override
  String get homeModuleFoodSubtitle => 'Restaurants near you';

  @override
  String get homeModuleGrocerySubtitle => 'Fresh & daily needs';

  @override
  String get homeModulePharmacySubtitle => 'Meds & wellness';

  @override
  String get homeModuleShopsSubtitle => 'Everything else';

  @override
  String get homeModuleParcelSubtitle => 'Courier a package across town';

  @override
  String get homeComingSoon => 'Coming soon';

  @override
  String get homeModuleComingSoonBody =>
      'This service isn\'t available in your area yet.';

  @override
  String homeModuleOnTheWay(String module) {
    return '$module is on the way';
  }

  @override
  String get homeAddressNeedsPin =>
      'This address needs a map location. Please add it again.';

  @override
  String get homeNoSavedAddresses =>
      'No saved addresses yet. Add one to get started.';

  @override
  String get homeAddNewAddress => 'Add new address';

  @override
  String get homeAddressDefault => 'Default';

  @override
  String get homeAddressActive => 'Active';

  @override
  String get homeCartOutOfZoneTitle => 'Some baskets can\'t be delivered here';

  @override
  String homeCartOutOfZoneBody(String stores) {
    return '$stores doesn\'t deliver to your new address. Remove these items from your cart?';
  }

  @override
  String get homeCartOutOfZoneKeep => 'Keep for now';

  @override
  String get homeCartOutOfZoneRemove => 'Remove';

  @override
  String get grocerySearchHint => 'Search groceries';

  @override
  String get grocerySearchProducts => 'Search products';

  @override
  String groceryStoreName(String app) {
    return '$app Grocery';
  }

  @override
  String groceryDeliveryIn(String eta) {
    return 'Delivery in $eta';
  }

  @override
  String get groceryChange => 'Change';

  @override
  String get groceryShopByCategory => 'Shop by category';

  @override
  String get groceryHighlightsTitle => 'Highlights of the week';

  @override
  String get groceryBrandAisleTitle => 'Fresh picks';

  @override
  String get groceryBestSellers => 'Best sellers near you';

  @override
  String get groceryFreeDeliveryUnlocked => 'You\'ve got free delivery';

  @override
  String groceryAddForFreeDelivery(String amount) {
    return 'Add $amount for free delivery';
  }

  @override
  String groceryItemCount(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count items',
      one: '1 item',
    );
    return '$_temp0';
  }

  @override
  String get groceryAisleEmpty => 'No products in this aisle yet.';

  @override
  String get groceryAisleLoadFailed =>
      'We couldn\'t load this aisle. Check your connection and try again.';

  @override
  String grocerySearchIn(String category) {
    return 'Search in $category';
  }

  @override
  String get pharmacySearchHint => 'Search medicines & health products';

  @override
  String get pharmacyRxTitle => 'Order with prescription';

  @override
  String get pharmacyRxBody =>
      'Upload your Rx — a licensed pharmacist fills & delivers it.';

  @override
  String get pharmacyMyPrescriptions => 'My prescriptions';

  @override
  String get pharmacyFindMedicine => 'Find a medicine';

  @override
  String get pharmacyConsultDoctor => 'Consult a doctor';

  @override
  String get pharmacyBookLabTest => 'Book a lab test';

  @override
  String get pharmacyShopByNeed => 'Shop by health need';

  @override
  String get pharmacyWellness => 'Wellness essentials';

  @override
  String get pharmacyVitamins => 'Vitamins & supplements';

  @override
  String get pharmacyColdFlu => 'Cold & flu care';

  @override
  String get pharmacyPainRelief => 'Pain relief';

  @override
  String get pharmacyAssuranceTitle => 'Genuine medicines.';

  @override
  String get pharmacyAssuranceBody =>
      'Every order is checked by a licensed pharmacist.';

  @override
  String get shopsSearchHint => 'Search products & brands';

  @override
  String get shopsCategories => 'Categories';

  @override
  String get shopsTopStores => 'Top stores';

  @override
  String get shopsAllShops => 'All shops';

  @override
  String get shopsNoneNearby => 'No shops nearby yet';

  @override
  String get shopsLoadFailed =>
      'We couldn\'t load shops. Check your connection and try again.';

  @override
  String get parcelSubtitle => 'Door-to-door courier';

  @override
  String get parcelTrackLast => 'Check your last parcel';

  @override
  String get parcelChooseVehicle => 'Choose a vehicle';

  @override
  String get parcelPackageDetails => 'Package details';

  @override
  String get parcelPickupFrom => 'Pick up from';

  @override
  String get parcelPickupFromTitle => 'Pick up from';

  @override
  String get parcelLocatingPickup => 'Finding your location…';

  @override
  String get parcelAddPickup => 'Add a pickup address';

  @override
  String get parcelDropOffAt => 'Drop off at';

  @override
  String get parcelDropOffTitle => 'Drop off at';

  @override
  String get parcelAddDestination => 'Add a destination address';

  @override
  String get parcelContents => 'Contents';

  @override
  String get parcelContentsHint => 'Documents, food, electronics…';

  @override
  String get parcelEstFare => 'Est. fare';

  @override
  String parcelDistanceKm(String distance) {
    return '$distance km';
  }

  @override
  String parcelDistanceMi(String distance) {
    return '$distance mi';
  }

  @override
  String get parcelFindCourier => 'Find a courier';

  @override
  String get parcelPhotoUploadFailed =>
      'We couldn\'t upload the photo. Remove it or try again.';

  @override
  String get parcelRequestFailed =>
      'Could not request a courier. Please try again.';

  @override
  String get parcelAddressSearchFailed =>
      'Address search failed. Check your connection and try again.';

  @override
  String get parcelVehicleBike => 'Bike';

  @override
  String get parcelVehicleCar => 'Car';

  @override
  String get parcelVehicleVan => 'Van';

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
  String get parcelCategoryDocuments => 'Documents';

  @override
  String get parcelCategoryFood => 'Food';

  @override
  String get parcelCategoryElectronics => 'Electronics';

  @override
  String get parcelCategoryClothing => 'Clothing';

  @override
  String get parcelCategoryGifts => 'Gifts';

  @override
  String get parcelCategoryOther => 'Other';

  @override
  String get parcelWhatSending => 'What are you sending?';

  @override
  String get parcelDescribeContents => 'Describe the contents';

  @override
  String get parcelDescribeHint =>
      'e.g. 2 sealed envelopes with legal papers, handle upright.';

  @override
  String get parcelApproxWeight => 'Approx. weight';

  @override
  String get parcelDeclaredValue => 'Declared value';

  @override
  String get parcelHandling => 'Handling';

  @override
  String get parcelFragileTitle => 'Fragile — handle with care';

  @override
  String get parcelFragileBody =>
      'The courier is told to keep it upright and secure.';

  @override
  String get parcelAddPhoto => 'Add a photo';

  @override
  String get parcelSaveDetails => 'Save details';

  @override
  String get parcelStatusSearching => 'We\'re finding you a courier';

  @override
  String get parcelStatusAssigned => 'A courier is on the way';

  @override
  String get parcelStatusPickedUp => 'Your parcel has been picked up';

  @override
  String get parcelStatusDelivered => 'Your parcel was delivered';

  @override
  String get parcelStatusCancelled => 'This request was cancelled';

  @override
  String get parcelStatusLoadFailed => 'We couldn\'t load this request';

  @override
  String get parcelSearchingBody =>
      'You\'ll get a notification once a courier accepts your parcel.';

  @override
  String get parcelStatusPullToRefresh => 'Pull down to refresh the status.';

  @override
  String get parcelStatusStale =>
      'Couldn\'t refresh — showing the last known status.';

  @override
  String get parcelDropOff => 'Drop off';

  @override
  String get parcelVehicle => 'Vehicle';

  @override
  String get parcelCourier => 'Courier';

  @override
  String get parcelFare => 'Fare';

  @override
  String get foodRestaurantNotFound =>
      'This restaurant isn\'t available any more.';

  @override
  String get storePausedTitle => 'Not taking orders right now';

  @override
  String storePausedBody(String store) {
    return '$store has paused new orders. You can browse, and order once they\'re back.';
  }

  @override
  String get optStockOutOfStock => 'Out of stock';

  @override
  String optStockLeft(int count) {
    return '$count left';
  }

  @override
  String optStockOnlyLeft(int count, String name) {
    return 'Only $count left of $name';
  }

  @override
  String get optStockLimitTitle => 'Quantity limited';

  @override
  String optStockChipOut(String name) {
    return '$name · Out of stock';
  }

  @override
  String get hoursOpeningHours => 'Opening hours';

  @override
  String get hoursShowSchedule => 'Show opening hours';

  @override
  String get hoursHideSchedule => 'Hide opening hours';

  @override
  String get hoursClosed => 'Closed';

  @override
  String get hoursOpen24h => 'Open 24 hours';

  @override
  String get hoursOpenNow => 'Open now';

  @override
  String get hoursClosedNowTitle => 'Closed right now';

  @override
  String hoursOpensTodayAt(String time) {
    return 'Opens today at $time';
  }

  @override
  String hoursOpensTomorrowAt(String time) {
    return 'Opens tomorrow at $time';
  }

  @override
  String hoursOpensDayAt(String day, String time) {
    return 'Opens $day at $time';
  }

  @override
  String get hoursBrowseNote =>
      'You can still browse, and order once it opens.';

  @override
  String hoursTagOpensAt(String time) {
    return 'Opens $time';
  }

  @override
  String get hoursTagOpensTomorrow => 'Opens tomorrow';

  @override
  String hoursTagOpensDay(String day) {
    return 'Opens $day';
  }

  @override
  String get hoursTagPaused => 'Paused';

  @override
  String hoursStoreClosedTitle(String store) {
    return '$store is closed right now';
  }

  @override
  String get hoursAddWhenOpen => 'You can add items once it opens.';

  @override
  String hoursCartClosedNotice(String store) {
    return '$store is closed right now. You can place this order once it opens.';
  }

  @override
  String hoursCartPausedNotice(String store) {
    return '$store has paused new orders. You can place this order once they\'re back.';
  }

  @override
  String get hoursCheckoutClosedBody =>
      'Place order unlocks as soon as the store opens.';

  @override
  String get hoursCheckAgain => 'Check again';

  @override
  String get hoursNoOpenStores => 'No stores are open right now';

  @override
  String get screenIncreaseQuantity => 'Increase quantity';

  @override
  String get screenDecreaseQuantity => 'Decrease quantity';

  @override
  String screenInCart(int count) {
    return '$count in cart';
  }

  @override
  String get screenRx => 'Rx';

  @override
  String get screenOfficialStore => 'Official store';

  @override
  String get screenStorePaused => 'Paused';

  @override
  String get screenFreeDeliveryUnlocked => 'You\'ve unlocked free delivery';

  @override
  String screenAddMoreForFreeDelivery(String amount) {
    return 'Add $amount more for free delivery';
  }

  @override
  String get screenSoon => 'Soon';

  @override
  String get screenDismiss => 'Dismiss';

  @override
  String screenSlideLabel(int index, int count) {
    return 'Slide $index of $count';
  }

  @override
  String get screenHeaderGreeting => 'What would you like today?';

  @override
  String get screenLoadFailedTitle => 'We couldn\'t load this page';

  @override
  String get screenLoadFailedBody =>
      'Check your internet connection and try again.';

  @override
  String get screenRefreshFailed =>
      'Couldn\'t refresh. Showing the last saved version.';

  @override
  String get screenNotFoundTitle => 'This page isn\'t available';

  @override
  String get screenNotFoundBody =>
      'It may have ended or moved. Try searching instead.';

  @override
  String get screenEmptyTitle => 'Nothing here yet';

  @override
  String get screenEmptyBody =>
      'Nothing in this section delivers to your area right now.';

  @override
  String get screenBrowseAisle => 'Browse all items';

  @override
  String get screenSearchCategory => 'Search this category';

  @override
  String get screenListEmpty => 'Nothing to show here right now.';

  @override
  String get screenListLoadFailed => 'We couldn\'t load this list.';

  @override
  String get screenListLoadMoreFailed =>
      'Couldn\'t load more. Tap to try again.';

  @override
  String get screenNoMatches => 'No stores match these filters.';

  @override
  String screenEndsIn(String time) {
    return 'Ends in $time';
  }

  @override
  String screenCountdownDays(int count) {
    return '${count}d';
  }

  @override
  String screenCountdownHours(int count) {
    return '${count}h';
  }

  @override
  String screenCountdownMinutes(int count) {
    return '${count}m';
  }

  @override
  String screenCountdownSeconds(int count) {
    return '${count}s';
  }

  @override
  String screenStockLeft(int count) {
    return '$count left';
  }

  @override
  String get screenCopyCode => 'Copy code';

  @override
  String get screenCopied => 'Copied';

  @override
  String screenCouponCode(String code) {
    return 'Code $code';
  }

  @override
  String get screenAllAisles => 'All aisles';

  @override
  String screenMinOrder(String amount) {
    return 'Min. order $amount';
  }

  @override
  String screenExpires(String date) {
    return 'Expires $date';
  }

  @override
  String get screenViewOrder => 'View order';

  @override
  String get screenChipOpenNow => 'Open now';

  @override
  String get screenChipFreeDelivery => 'Free delivery';

  @override
  String get screenChipTopRated => 'Top rated';

  @override
  String get screenChipUnder30 => 'Under 30 min';

  @override
  String get screenChipOffers => 'Offers';

  @override
  String get screenChipNew => 'New';

  @override
  String screenCouponCopied(String code) {
    return 'Code $code copied. We\'ll add it at checkout.';
  }

  @override
  String screenCouponCopiedStore(String code, String store) {
    return 'Code $code copied. We\'ll add it when you check out from $store.';
  }

  @override
  String get screenPreviewBanner => 'Preview — not live';

  @override
  String get screenPreviewInvalidTitle => 'This preview link has expired';

  @override
  String get screenPreviewInvalidBody =>
      'Create a new preview from the Screen Builder and scan it again.';

  @override
  String reviewPromptTitle(String store) {
    return 'How was your order from $store?';
  }

  @override
  String get reviewPromptSubtitle =>
      'Your rating helps the store and other shoppers.';

  @override
  String get reviewPromptNotNow => 'Not now';

  @override
  String get reviewPromptRateItems => 'Rate the items too';

  @override
  String get rateItemsTitle => 'Rate the items';

  @override
  String get rateItemsSubtitle =>
      'Optional — your stars show on each product\'s page.';

  @override
  String get orderYourRating => 'Your rating';

  @override
  String get orderRatingStore => 'Store';

  @override
  String get orderRatingDelivery => 'Delivery';

  @override
  String get cancelReasonTitle => 'Why are you cancelling?';

  @override
  String get cancelReasonSubtitle => 'This helps the store and us do better.';

  @override
  String get cancelReasonChangedMind => 'Changed my mind';

  @override
  String get cancelReasonOrderedByMistake => 'Ordered by mistake';

  @override
  String get cancelReasonWrongAddress => 'Wrong delivery address';

  @override
  String get cancelReasonTakingTooLong => 'Taking too long';

  @override
  String get cancelReasonPaymentIssue => 'Problem with payment';

  @override
  String get cancelReasonFoundElsewhere => 'Found a better option';

  @override
  String get cancelReasonOther => 'Other reason';

  @override
  String get cancelReasonNoteHint => 'Anything else we should know? (optional)';

  @override
  String get cancelReasonNoteRequired => 'Tell us a little about the reason.';

  @override
  String get ordersPaymentPending => 'Payment pending';

  @override
  String get ordersPaymentPendingHint => 'Pay to send this order to the store';

  @override
  String get ordersBadgeRefunded => 'Refunded';

  @override
  String get ordersBadgePartiallyRefunded => 'Partially refunded';

  @override
  String get ordersBadgeCashOnDelivery => 'Cash on delivery';

  @override
  String get ordersBadgeAwaitingPayment => 'Awaiting payment';

  @override
  String ordersRefundedAmount(String amount) {
    return '$amount refunded';
  }

  @override
  String ordersCancelledBecause(String reason) {
    return 'Reason: $reason';
  }

  @override
  String get ordersDownloadReceipt => 'Download PDF';

  @override
  String get ordersReceiptFailed =>
      'Couldn\'t create the receipt. Please try again.';

  @override
  String get ordersReceiptPreparing => 'Preparing your receipt…';

  @override
  String get trackingCancellationTitle => 'Why it was cancelled';

  @override
  String get trackingRejectionTitle => 'Why the store declined';

  @override
  String get trackingDeliveryProofTitle => 'Delivery photo';

  @override
  String get trackingDeliveryProofBody => 'Taken by your rider at the door.';

  @override
  String get trackingDeliveryProofFailed => 'The photo couldn\'t be loaded.';

  @override
  String get trackingHistoryTitle => 'Order history';

  @override
  String get trackingArrivingSoon => 'Arriving soon';

  @override
  String get trackingGetHelp => 'Get help with this order';

  @override
  String get trackingGetHelpHint => 'Missing items, delays or payment issues';

  @override
  String trackingPaymentRefundedNote(String amount) {
    return '$amount has been refunded.';
  }

  @override
  String get helpWhatsApp => 'WhatsApp';

  @override
  String get helpWhatsAppSubtitle => 'Chat with us';

  @override
  String helpOrderContextTitle(String number) {
    return 'Help with order $number';
  }

  @override
  String get helpOrderContextBody =>
      'Contact us below and we\'ll know which order it\'s about.';

  @override
  String helpOrderMessage(String number) {
    return 'Hi, I need help with order $number.';
  }

  @override
  String helpOrderSubject(String number) {
    return 'Order $number';
  }

  @override
  String get helpPoliciesTitle => 'Policies';

  @override
  String get helpRefundPolicy => 'Refund policy';

  @override
  String get helpCookiePolicy => 'Cookie policy';

  @override
  String get chatConsultationTag => 'Doctor consultation';

  @override
  String get chatLoadEarlier => 'Load earlier messages';

  @override
  String get notificationsRefreshFailed =>
      'Couldn\'t refresh. Showing what we had.';

  @override
  String get accountDeleteTitle => 'Delete account';

  @override
  String accountDeleteIntro(int days) {
    return 'Your account is deleted $days days after you confirm. Until then you can sign in and cancel.';
  }

  @override
  String get accountDeleteIntroNow =>
      'Your account is deleted shortly after you confirm.';

  @override
  String get accountDeleteWhatGoes => 'What we delete';

  @override
  String get accountDeleteWhatStays => 'What we keep';

  @override
  String get accountDeleteBlockedTitle => 'Finish these first';

  @override
  String accountDeleteWalletWarning(String amount) {
    return 'Your wallet still has $amount. Deleting your account gives it up, and it can\'t be refunded afterwards.';
  }

  @override
  String get accountDeleteWalletConsent =>
      'I understand I lose my wallet balance';

  @override
  String get accountDeleteReasonLabel => 'Why are you leaving? (optional)';

  @override
  String accountDeleteTypeToConfirm(String word) {
    return 'Type $word to confirm';
  }

  @override
  String get accountDeleteConfirmWord => 'DELETE';

  @override
  String get accountDeleteButton => 'Delete my account';

  @override
  String get accountDeleteCodeTitle => 'Confirm it\'s you';

  @override
  String accountDeleteCodeBody(String phone) {
    return 'Enter the 6-digit code we sent to $phone.';
  }

  @override
  String get accountDeleteCodeButton => 'Confirm and delete';

  @override
  String get accountDeletePendingTitle => 'Deletion scheduled';

  @override
  String accountDeletePendingBody(String date) {
    return 'Your account will be deleted on $date. You can still change your mind until then.';
  }

  @override
  String get accountDeleteCancelButton => 'Cancel deletion';

  @override
  String get accountDeleteCancelled =>
      'Deletion cancelled. Your account stays active.';

  @override
  String accountDeleteScheduledToast(String date) {
    return 'Your account will be deleted on $date. Sign in before then to cancel.';
  }

  @override
  String get accountDeleteReauthNeeded =>
      'Confirm it\'s you by signing in again.';

  @override
  String get accountDeletePromptTitle =>
      'Your account is scheduled for deletion';

  @override
  String accountDeletePromptBody(String date) {
    return 'It will be deleted on $date. Do you want to keep it?';
  }

  @override
  String get accountDeleteKeepButton => 'Keep my account';

  @override
  String get accountDeleteContinueButton => 'Continue with deletion';

  @override
  String get settingsSectionAccount => 'Account';

  @override
  String get settingsDeleteAccount => 'Delete account';

  @override
  String get settingsSignInMethods => 'Sign-in methods';

  @override
  String get authLinkPhoneInUse =>
      'This phone number belongs to an account that signs in another way. Sign in with Google or Apple, then add the number under Settings → Sign-in methods.';

  @override
  String get authLinkEmailInUse =>
      'This email belongs to an account that signs in another way. Sign in that way first (for example with your phone number), then add Google or Apple under Settings → Sign-in methods.';

  @override
  String get authLinkConflict =>
      'That sign-in method already belongs to another account with orders or money on it. Contact support to merge the two accounts.';

  @override
  String get authLinkAlreadyLinked =>
      'This sign-in method is already linked to your account.';

  @override
  String get signInMethodsTitle => 'Sign-in methods';

  @override
  String get signInMethodsIntro =>
      'Add another way to sign in to this same account, so you never end up with two accounts.';

  @override
  String get signInMethodPhone => 'Phone number';

  @override
  String get signInMethodGoogle => 'Google';

  @override
  String get signInMethodApple => 'Apple';

  @override
  String get signInMethodLinked => 'Linked';

  @override
  String get signInMethodAdd => 'Add';

  @override
  String get signInMethodAdded => 'Sign-in method added.';

  @override
  String get signInMethodPhoneHint =>
      'Phone number with country code, e.g. +92 300 1234567';

  @override
  String get signInMethodSendCode => 'Send code';

  @override
  String get signInMethodVerify => 'Verify';

  @override
  String get pushPrimerTitle => 'Know where your order is';

  @override
  String get pushPrimerBody =>
      'Turn on notifications to hear when your order is confirmed, on its way and delivered.';

  @override
  String get pushPrimerAllow => 'Turn on notifications';

  @override
  String get pushPrimerLater => 'Not now';

  @override
  String get routeNotFoundBody =>
      'The link may be out of date. Head back home to keep shopping.';

  @override
  String get routeNotFoundHome => 'Go to Home';

  @override
  String cartItemOutOfStock(String title) {
    return '$title is out of stock right now.';
  }

  @override
  String get catalogAll => 'All';

  @override
  String get foodMenuSearchHint => 'Search this menu';

  @override
  String get foodMenuLoadFailed => 'We couldn\'t load the menu.';

  @override
  String foodMenuNoResults(String query) {
    return 'No dishes match “$query”';
  }

  @override
  String get foodSoldOut => 'Sold out';

  @override
  String get storeSearchHint => 'Search this store';

  @override
  String storeSearchNoResults(String query) {
    return 'No products match “$query”';
  }

  @override
  String get promoEnded => 'This offer has ended';

  @override
  String promoStartsIn(String time) {
    return 'Starts in $time';
  }

  @override
  String promoEndsIn(String time) {
    return 'Ends in $time';
  }

  @override
  String get cartIssueUnavailable =>
      'No longer available — remove it to check out';

  @override
  String get cartIssueOutOfStock => 'Out of stock — remove it to check out';

  @override
  String get cartIssueOptionUnavailable =>
      'A choice you picked is no longer available';

  @override
  String cartIssueOnlyLeft(int count) {
    return 'Only $count left — lower the quantity';
  }

  @override
  String cartIssuePriceChanged(String price) {
    return 'Price updated (was $price)';
  }

  @override
  String get cartFixItemsToCheckout =>
      'Fix the items marked above to check out';

  @override
  String ordersReorderSomeUnavailable(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count items are no longer available and were left out',
      one: '1 item is no longer available and was left out',
    );
    return '$_temp0';
  }

  @override
  String get snapTooManyRequests =>
      'Too many searches in a row. Wait a minute and try again.';

  @override
  String get snapUnavailableTitle => 'Photo search isn\'t available';

  @override
  String get snapUnavailableBody => 'Type what you\'re looking for instead.';

  @override
  String get snapSearchByName => 'Search by name';

  @override
  String get foodSearchDishes => 'Dishes';

  @override
  String engCouponCopied(String code) {
    return 'Code $code copied — it\'s filled in at your next checkout';
  }

  @override
  String get engCouponEnded => 'Ended';

  @override
  String get engCouponExpired => 'Expired';

  @override
  String engCouponExpires(String date) {
    return 'Valid until $date';
  }

  @override
  String engCouponMaxDiscount(String amount) {
    return 'Up to $amount off';
  }

  @override
  String engCouponMinSpend(String amount) {
    return 'Min. order $amount';
  }

  @override
  String get engCouponReferral => 'Invite reward';

  @override
  String get engCouponUse => 'Use';

  @override
  String get engCouponUsed => 'Used';

  @override
  String get engCouponsEmptyBody =>
      'Coupons you earn by inviting friends, or that we send you, appear here.';

  @override
  String get engCouponsEmptyTitle => 'No coupons yet';

  @override
  String get engCouponsTitle => 'My coupons';

  @override
  String get engFavouriteAdd => 'Add to favourites';

  @override
  String get engFavouriteFailed =>
      'Couldn\'t update your favourites. Please try again.';

  @override
  String get engFavouriteRemove => 'Remove from favourites';

  @override
  String get engFavouriteSignIn => 'Sign in to save favourites';

  @override
  String get engFavourites => 'Favourites';

  @override
  String get engFavouritesEmptyItemsBody =>
      'Tap the heart on any product to find it here later.';

  @override
  String get engFavouritesEmptyItemsTitle => 'No saved items yet';

  @override
  String get engFavouritesEmptyStoresBody =>
      'Tap the heart on a store or restaurant to keep it close.';

  @override
  String get engFavouritesEmptyStoresTitle => 'No saved stores yet';

  @override
  String get engFavouritesItems => 'Items';

  @override
  String get engFavouritesStores => 'Stores';

  @override
  String get engPromoSaveFailed =>
      'Couldn\'t save your promotions setting. Please try again.';

  @override
  String engPromotionShareText(String name, String url) {
    return 'Check out this offer: $name\n$url';
  }

  @override
  String get engReferralApplied =>
      'Code applied! Your reward arrives after your first order is delivered.';

  @override
  String get engReferralCodeHint => 'Friend\'s invite code';

  @override
  String get engReferralEarned => 'Earned';

  @override
  String get engReferralFieldLabel => 'Invite code (optional)';

  @override
  String get engReferralHaveCode => 'Got a friend\'s code?';

  @override
  String engReferralHeadlineReward(String reward) {
    return 'Earn $reward for every friend whose first order is delivered.';
  }

  @override
  String get engReferralInvited => 'Friends joined';

  @override
  String engReferralMinOrder(String amount) {
    return 'Their first order needs to be at least $amount.';
  }

  @override
  String get engReferralNothing => 'nothing';

  @override
  String get engReferralPaused => 'Invite rewards are paused right now.';

  @override
  String get engReferralRedeemedClosed =>
      'The invite code you entered can\'t earn a reward.';

  @override
  String get engReferralRedeemedPending =>
      'You entered a friend\'s code — your reward arrives after your first order is delivered.';

  @override
  String get engReferralRedeemedRewarded =>
      'You got your invite reward. Thanks for joining!';

  @override
  String get engReferralRewarded => 'Rewarded';

  @override
  String engReferralShareWithLink(String app, String code, String url) {
    return 'Join me on $app! Use my code $code when you sign up: $url';
  }

  @override
  String engReferralShareWithReward(
      String app, String code, String reward, String url) {
    return 'Join me on $app and get $reward! Use my code $code when you sign up: $url';
  }

  @override
  String get engReferralStep3NoRewards =>
      'Any invite rewards running in your area are added once their first order is delivered.';

  @override
  String engReferralStep3Rewards(String referrer, String referred) {
    return 'When their first order is delivered and paid, you get $referrer and they get $referred.';
  }

  @override
  String get engReportBody =>
      'Tell us what\'s wrong. Our team reviews every report.';

  @override
  String get engReportFake => 'Fake or misleading';

  @override
  String get engReportIrrelevant => 'Not about this product or store';

  @override
  String get engReportNoteHint => 'Add details (optional)';

  @override
  String get engReportOffensive => 'Offensive or abusive';

  @override
  String get engReportOther => 'Something else';

  @override
  String get engReportPersonalInfo => 'Shares personal information';

  @override
  String get engReportSend => 'Send report';

  @override
  String get engReportSignIn => 'Sign in to report a review';

  @override
  String get engReportSpam => 'Spam or advertising';

  @override
  String get engReportThanks => 'Thanks — our team will take a look.';

  @override
  String get engReportTitle => 'Report review';

  @override
  String get engReviewAnonymous => 'Customer';

  @override
  String engReviewCount(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count reviews',
      one: '1 review',
      zero: 'No reviews',
    );
    return '$_temp0';
  }

  @override
  String get engReviewMore => 'More';

  @override
  String engReviewPhoto(int index, int count) {
    return 'Photo $index of $count';
  }

  @override
  String get engReviewReport => 'Report';

  @override
  String get engReviewReported => 'Reported';

  @override
  String get engReviewSellerReply => 'Reply from the store';

  @override
  String get engReviewSortHighest => 'Highest';

  @override
  String get engReviewSortLowest => 'Lowest';

  @override
  String get engReviewSortNewest => 'Newest';

  @override
  String get engReviewSortPhotos => 'With photos';

  @override
  String engReviewStarsFilter(int stars) {
    return '$stars stars';
  }

  @override
  String engReviewStarsShare(int stars, int count) {
    return '$stars stars: $count';
  }

  @override
  String get engReviewsEmpty => 'No reviews yet';

  @override
  String get engReviewsNoneMatch => 'No reviews match this filter.';

  @override
  String engReviewsSeeAll(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'See all $count reviews',
      one: 'See 1 review',
    );
    return '$_temp0';
  }

  @override
  String get engReviewsTitle => 'Ratings & reviews';

  @override
  String get consultCancelBooking => 'Cancel booking';

  @override
  String get consultDoctorNotes => 'Doctor\'s notes';

  @override
  String get consultListEmptyBody =>
      'Book a chat with a verified doctor and it will show up here.';

  @override
  String get consultListEmptyTitle => 'No consultations yet';

  @override
  String get consultListLoadError =>
      'Could not load your consultations. Check your connection and try again.';

  @override
  String get consultListTitle => 'My consultations';

  @override
  String get consultOpenChat => 'Open chat';

  @override
  String consultPayNow(String fee) {
    return 'Pay now · $fee';
  }

  @override
  String get consultPaymentProcessing =>
      'Your payment is still processing. Your consultation opens as soon as it is confirmed.';

  @override
  String get consultStatusCancelled => 'Cancelled';

  @override
  String get consultStatusCompleted => 'Completed';

  @override
  String get consultStatusInProgress => 'In progress';

  @override
  String get consultStatusPaid => 'Paid';

  @override
  String get consultStatusPending => 'Awaiting payment';

  @override
  String doctorNoResults(String query) {
    return 'No doctors match \"$query\".';
  }

  @override
  String get doctorSearchHint => 'Search doctors or specialties';

  @override
  String get labAwaitingPayment => 'Awaiting payment';

  @override
  String get labBookingDetailTitle => 'Lab booking';

  @override
  String get labBookingsEmptyBody =>
      'Book a test and a phlebotomist collects the sample at home.';

  @override
  String get labBookingsEmptyTitle => 'No lab bookings yet';

  @override
  String get labBookingsLoadError =>
      'Could not load your lab bookings. Check your connection and try again.';

  @override
  String get labBookingsTitle => 'My lab bookings';

  @override
  String get labCancelBooking => 'Cancel booking';

  @override
  String get labCancelConfirm =>
      'Cancel this booking? Any payment is refunded.';

  @override
  String get labCancelReason => 'Reason';

  @override
  String get labCancelled => 'Booking cancelled.';

  @override
  String get labChangeCutoff =>
      'Bookings can be changed or cancelled until 2 hours before the visit.';

  @override
  String get labInstructions => 'Instructions';

  @override
  String get labInstructionsHint => 'e.g. Gate code, fasting since 8 pm';

  @override
  String get labInstructionsLabel => 'Instructions for the visit (optional)';

  @override
  String get labNoSlots => 'No collection slots are free in the next few days.';

  @override
  String get labPaid => 'Payment confirmed. Your booking is set.';

  @override
  String labPayWith(String method) {
    return 'Pay with $method';
  }

  @override
  String get labReschedule => 'Change time';

  @override
  String labRescheduled(String slot) {
    return 'Booking moved to $slot.';
  }

  @override
  String get labSlotFull => 'Full';

  @override
  String get labSlotsLoadError => 'Could not load the available slots.';

  @override
  String get labTests => 'Tests';

  @override
  String labTimezoneNote(String zone) {
    return 'Times are the lab\'s local time ($zone).';
  }

  @override
  String get payCheckAgain => 'Check again';

  @override
  String get payCheckFailed => 'Could not check the payment. Please try again.';

  @override
  String get payCheckLater => 'I\'ll check later';

  @override
  String get payProcessingBody =>
      'The payment provider hasn\'t confirmed it yet. Don\'t pay again — we\'ll update this as soon as it\'s confirmed.';

  @override
  String get payProcessingTitle => 'Payment processing';

  @override
  String get rxActionFailed => 'Something went wrong. Please try again.';

  @override
  String get rxAnyNearbyBody =>
      'The first pharmacy near you to review it sends the quote.';

  @override
  String get rxAnyNearbyPharmacy => 'Any nearby pharmacy';

  @override
  String get rxAwaitingQuote => 'The pharmacy is preparing your quote.';

  @override
  String get rxCheckoutAdd => 'Add';

  @override
  String get rxCheckoutAddPhotos => 'Or add photos of a new prescription';

  @override
  String get rxCheckoutNeeded =>
      'Some items need a prescription. Tap to attach one.';

  @override
  String get rxCheckoutNeededBody =>
      'Pick a prescription you\'ve uploaded or add photos. The pharmacy checks it before preparing your order.';

  @override
  String get rxCheckoutPickerEmpty =>
      'No prescriptions you can use yet — add photos below.';

  @override
  String get rxCheckoutPickerTitle => 'Attach a prescription';

  @override
  String rxCheckoutSelected(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count prescriptions attached',
      one: '1 prescription attached',
    );
    return '$_temp0';
  }

  @override
  String get rxCheckoutUploadFailed =>
      'Could not upload your prescription photos. Please try again.';

  @override
  String get rxHow3BodyQuote =>
      'The pharmacy sends a quote from its shelves — you check out like any order.';

  @override
  String get rxHow3Title => 'Review the quote';

  @override
  String get rxLinkedOrders => 'Orders';

  @override
  String get rxNotesHint => 'e.g. I need a month\'s supply';

  @override
  String get rxNotesLabel => 'Note for the pharmacist (optional)';

  @override
  String get rxOpenPage => 'Open prescription page';

  @override
  String get rxPickerAwaitingReview => 'Awaiting review';

  @override
  String get rxQuoteAccepted => 'You ordered from this quote.';

  @override
  String get rxQuoteCheckout => 'Review & check out';

  @override
  String get rxQuoteCheckoutTitle => 'Check out quote';

  @override
  String get rxQuoteDecline => 'Decline quote';

  @override
  String get rxQuoteDeclineConfirm =>
      'Decline this quote? You can still use the prescription for other orders.';

  @override
  String get rxQuoteDeclined => 'Quote declined.';

  @override
  String get rxQuoteExpired => 'This quote has expired.';

  @override
  String get rxQuoteFeesNote => 'Delivery and fees are added at checkout.';

  @override
  String rxQuoteFrom(String pharmacy) {
    return 'Quote from $pharmacy';
  }

  @override
  String rxQuoteInsteadOf(String name) {
    return 'Instead of $name';
  }

  @override
  String get rxQuoteItemsSubtotal => 'Items subtotal';

  @override
  String get rxQuoteNotOpen => 'This quote is no longer open.';

  @override
  String get rxQuoteUnavailable => 'Not available';

  @override
  String rxQuoteUnavailableCount(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count items aren\'t available',
      one: '1 item isn\'t available',
    );
    return '$_temp0';
  }

  @override
  String rxQuoteValidUntil(String date) {
    return 'Open until $date';
  }

  @override
  String get rxRejectedBody =>
      'The pharmacist couldn\'t accept this prescription.';

  @override
  String get rxSendTo => 'Send to';

  @override
  String get rxStatusApprovedReusable => 'Approved';

  @override
  String get rxStatusPendingReview => 'Awaiting review';

  @override
  String get rxStepApproved => 'Approved';

  @override
  String rxStepApprovedUntil(String date) {
    return 'Use it for orders until $date.';
  }

  @override
  String get rxStepQuoteReady => 'Quote ready';

  @override
  String get rxStepQuoteReadyBody =>
      'Review the pharmacy\'s quote and check out.';

  @override
  String get rxStepReview => 'Pharmacist review';

  @override
  String get rxStepUploaded => 'Uploaded';

  @override
  String get rxStepUploadedBody => 'We\'ve received your prescription.';

  @override
  String get rxUploadAgain => 'Upload again';

  @override
  String get rxUsableForOrders =>
      'You can use it for your next pharmacy orders';

  @override
  String get rxUsedUp => 'It has been used for as many orders as it allows';

  @override
  String rxUsesLeft(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count more orders',
      one: '1 more order',
      zero: 'No orders left',
    );
    return '$_temp0';
  }

  @override
  String rxValidUntil(String date) {
    return 'Valid until $date';
  }

  @override
  String get rxYourFiles => 'Your prescription';

  @override
  String get trackingRiderAtDoor => 'Your rider is at the door';

  @override
  String get trackingRiderAtDoorBody =>
      'Please meet them to collect your order.';

  @override
  String get trackingDeliveryFailed => 'Delivery couldn\'t be completed';

  @override
  String get trackingReturningBody =>
      'Your rider couldn\'t hand the order over. It\'s going back to the store — we\'ll keep you posted.';

  @override
  String trackingReturningReason(String reason) {
    return '$reason. The order is going back to the store — we\'ll keep you posted.';
  }

  @override
  String get trackingReturnedTitle => 'Returned to the store';

  @override
  String get trackingReturnedBody =>
      'The order couldn\'t be delivered and went back to the store. Any payment is refunded under our refund policy.';

  @override
  String trackingReturnedReason(String reason) {
    return '$reason. The order went back to the store. Any payment is refunded under our refund policy.';
  }

  @override
  String get trackingRxChecking => 'Pharmacy is checking your prescription';

  @override
  String get trackingRxCheckingBody =>
      'They\'ll confirm your order once the prescription is approved.';

  @override
  String get trackingRxRejected => 'Prescription not accepted';

  @override
  String get trackingRxRejectedBody =>
      'The pharmacy couldn\'t accept the prescription for this order.';

  @override
  String get ordersDeliveryFailed =>
      'Delivery failed · going back to the store';

  @override
  String get parcelMyParcels => 'My parcels';

  @override
  String get parcelHistoryTitle => 'My parcels';

  @override
  String get parcelHistoryEmptyTitle => 'No parcels yet';

  @override
  String get parcelHistoryEmptyBody =>
      'Send something across town and track it here.';

  @override
  String get parcelHistoryLoadFailed => 'We couldn\'t load your parcels.';

  @override
  String get parcelPayment => 'Payment';

  @override
  String get parcelPayCashPickup => 'Cash at pickup';

  @override
  String get parcelPayCashPickupHint =>
      'You pay the courier when they collect it';

  @override
  String get parcelPayCashDropoff => 'Cash on delivery';

  @override
  String get parcelPayCashDropoffHint =>
      'The receiver pays the courier at the door';

  @override
  String get parcelPayWallet => 'Wallet';

  @override
  String get parcelPayWalletHint => 'Paid now from your wallet balance';

  @override
  String get parcelPayCard => 'Card';

  @override
  String get parcelPayCardHint =>
      'Pay now — we find a courier as soon as it\'s paid';

  @override
  String get parcelReceiver => 'Receiver';

  @override
  String get parcelReceiverAdd => 'Add the receiver\'s name and phone';

  @override
  String get parcelReceiverName => 'Receiver\'s name';

  @override
  String get parcelReceiverPhone => 'Receiver\'s phone';

  @override
  String get parcelReceiverPhoneRequired =>
      'Add the receiver\'s phone — they pay the courier';

  @override
  String get parcelReceiverSave => 'Save';

  @override
  String get parcelStatusAwaitingPayment => 'Waiting for your payment';

  @override
  String get parcelAwaitingPaymentBody =>
      'Pay to send your parcel; we find a courier as soon as it\'s paid.';

  @override
  String get parcelPayNow => 'Pay now';

  @override
  String get parcelPaymentFailed =>
      'The payment wasn\'t completed. Try again or choose another way to pay.';

  @override
  String get parcelStatusReturned =>
      'Your parcel was returned to the pickup address';

  @override
  String get parcelReturningTitle => 'Your parcel is coming back';

  @override
  String get parcelReturningBody =>
      'The courier couldn\'t deliver it and is bringing it back to the pickup address.';

  @override
  String parcelFailedReason(String reason) {
    return 'Delivery failed: $reason';
  }

  @override
  String get parcelCourierAtDoor => 'The courier is at the drop-off';

  @override
  String get parcelCancel => 'Cancel request';

  @override
  String get parcelCancelConfirmTitle => 'Cancel this parcel?';

  @override
  String get parcelCancelConfirmBody =>
      'The courier won\'t collect it. Anything you paid is refunded.';

  @override
  String get parcelCancelKeep => 'Keep it';

  @override
  String get parcelCancelled => 'Parcel request cancelled.';

  @override
  String get parcelCancelFailed =>
      'We couldn\'t cancel the request. Try again.';

  @override
  String get parcelCallCourier => 'Call the courier';

  @override
  String get parcelStepRequested => 'Requested';

  @override
  String get parcelStepAssigned => 'Courier assigned';

  @override
  String get parcelStepPickedUp => 'Picked up';

  @override
  String get parcelStepDelivered => 'Delivered';

  @override
  String parcelRefunded(String amount) {
    return '$amount was refunded.';
  }

  @override
  String get parcelGetHelp => 'Get help';

  @override
  String get supportTicketsTitle => 'My support requests';

  @override
  String get supportNewTicket => 'New request';

  @override
  String get supportTicketsEmptyTitle => 'No support requests yet';

  @override
  String get supportTicketsEmptyBody =>
      'Ask us about an order, a parcel, a payment or your account — we reply right here.';

  @override
  String get supportLoadFailed =>
      'We couldn\'t load this. Check your connection and try again.';

  @override
  String get supportNewTitle => 'Contact support';

  @override
  String get supportWhatAbout => 'What is it about?';

  @override
  String get supportMessageLabel => 'Describe the problem';

  @override
  String get supportMessageHint => 'Tell us what happened. Photos help.';

  @override
  String get supportAddPhoto => 'Add photo';

  @override
  String get supportRemovePhoto => 'Remove photo';

  @override
  String get supportSend => 'Send';

  @override
  String get supportSendRequest => 'Send request';

  @override
  String get supportMessageTooShort =>
      'Please write a little more so we can help.';

  @override
  String get supportChooseCategory => 'Choose what your request is about.';

  @override
  String get supportPhotoFailed =>
      'We couldn\'t upload a photo. Remove it or try again.';

  @override
  String get supportSendFailed => 'We couldn\'t send that. Try again.';

  @override
  String supportAboutOrder(String number) {
    return 'About order $number';
  }

  @override
  String supportAboutParcel(String number) {
    return 'About parcel $number';
  }

  @override
  String get supportReplyHint => 'Write a reply…';

  @override
  String get supportClose => 'Close';

  @override
  String get supportReopen => 'Reopen';

  @override
  String get supportClosedNote =>
      'This request is closed. Reopen it if you still need help.';

  @override
  String get supportCloseConfirm =>
      'Close this request? You can reopen it later if you still need help.';

  @override
  String get supportYou => 'You';

  @override
  String get supportAgent => 'Support';

  @override
  String get supportStatusOpen => 'Waiting for support';

  @override
  String get supportStatusPending => 'Support replied';

  @override
  String get supportStatusResolved => 'Resolved';

  @override
  String get supportStatusClosed => 'Closed';

  @override
  String supportMaxPhotos(int count) {
    return 'You can add up to $count photos.';
  }

  @override
  String get helpWriteToUs => 'Write to us';

  @override
  String get helpWriteToUsBody =>
      'Send a request with photos; we reply in the app.';

  @override
  String get helpMyTickets => 'My support requests';

  @override
  String get helpMyTicketsBody => 'Your requests and our replies';

  @override
  String helpUnreadReplies(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count new replies from support',
      one: '1 new reply from support',
    );
    return '$_temp0';
  }

  @override
  String checkoutTaxIncluded(String tax) {
    return 'Includes $tax';
  }

  @override
  String get navOrders => 'Orders';

  @override
  String get errorRequestTimeout =>
      'This is taking too long. Check your connection and try again.';

  @override
  String get errorWriteTimeout =>
      'The server didn\'t answer in time. Check your connection. If you were placing an order or paying, check My orders before trying again.';

  @override
  String paymentWalletConverted(String amount) {
    return '≈ $amount from your wallet';
  }

  @override
  String get paymentWalletOtherCurrency =>
      'Your wallet is in another currency and can\'t pay this order.';

  @override
  String get checkoutRiderNoteTitle => 'Note for the rider';

  @override
  String get checkoutRiderNoteHint =>
      'Gate code, landmark, where to leave it (optional)';

  @override
  String get paymentApplePay => 'Apple Pay';

  @override
  String get paymentGooglePay => 'Google Pay';

  @override
  String paymentPaidFromWallet(String amount) {
    return 'Paid from wallet: $amount';
  }

  @override
  String paymentPaidFromWalletConverted(
      String amount, String total, String rate) {
    return 'Paid from wallet: $amount (≈ $total at $rate)';
  }

  @override
  String walletConvertedFrom(String amount) {
    return '$amount converted';
  }

  @override
  String get patientEditTitle => 'Edit family member';

  @override
  String get patientSave => 'Save';

  @override
  String get patientRemove => 'Remove from family';

  @override
  String get patientSaveFailed =>
      'Could not save this change. Please try again.';

  @override
  String rxCheckoutLimits(int prescriptions, int files) {
    return 'Up to $prescriptions prescriptions and $files photos or files per order.';
  }

  @override
  String labPackageTestCount(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count tests',
      one: '1 test',
    );
    return '$_temp0';
  }

  @override
  String labPackageSave(String amount) {
    return 'Save $amount';
  }

  @override
  String labPackageSeparately(String amount) {
    return '$amount if booked separately';
  }

  @override
  String labPackageOverlap(String package) {
    return 'This package shares tests with $package. Remove that one first.';
  }

  @override
  String labIncludedIn(String package) {
    return 'Included in $package';
  }

  @override
  String get labIncludedTests => 'Included tests';

  @override
  String get settingsPushBlockedBySystem =>
      'Turned off in your phone settings. Tap to open them.';

  @override
  String get cardOfficialBadge => 'Official';

  @override
  String cardOnlyLeft(int count) {
    return 'Only $count left';
  }

  @override
  String get foodBestsellers => 'Bestsellers';

  @override
  String get foodMenuIndexTitle => 'Menu';

  @override
  String get foodMenuIndexOpen => 'Browse menu sections';

  @override
  String get guestSignInTitle => 'Sign in for the full experience';

  @override
  String get guestSignInBody =>
      'Track orders, save addresses and favourites, and use your wallet.';

  @override
  String get guestSignInButton => 'Sign in or sign up';

  @override
  String get guestOrdersTitle => 'Your orders live here';

  @override
  String get guestOrdersBody =>
      'Sign in to place orders, track them live and reorder in a tap.';

  @override
  String get guestHaveAccount => 'Sign in';

  @override
  String get checkoutInstructionsTitle => 'Delivery instructions';

  @override
  String get checkoutInstructionLeaveAtDoor => 'Leave at my door';

  @override
  String get checkoutInstructionNoDoorbell => 'Don\'t ring the bell';

  @override
  String get checkoutInstructionCallOnArrival => 'Call when you arrive';

  @override
  String get checkoutInstructionLeaveWithSecurity => 'Leave with security';

  @override
  String get checkoutSummaryTitle => 'Payment summary';

  @override
  String checkoutYouSave(String amount) {
    return 'You\'re saving $amount on this order';
  }

  @override
  String checkoutSavedTab(String amount) {
    return '$amount saved!';
  }

  @override
  String get ordersRatePrompt => 'What would you rate it?';

  @override
  String ordersRateStars(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'Rate $count stars',
      one: 'Rate 1 star',
    );
    return '$_temp0';
  }

  @override
  String get trackingRateHero => 'How was your order?';

  @override
  String get trackingCopyNumber => 'Copy order number';

  @override
  String get foodMinOrder => 'Min. order';

  @override
  String foodAddMoreToOrder(String amount) {
    return 'Add $amount more to place your order';
  }

  @override
  String get cartViewBasket => 'View basket';

  @override
  String cartBelowMinimum(String amount, String store) {
    return 'Add $amount more to reach $store\'s minimum order';
  }

  @override
  String get storeSortTitle => 'Sort';

  @override
  String get storeSortRecommended => 'Recommended';

  @override
  String get storeSortRating => 'Top rated';

  @override
  String get storeSortEta => 'Fastest delivery';

  @override
  String get storeSortDistance => 'Nearest';

  @override
  String get storeSortNewest => 'Newest';

  @override
  String get storeSortPopular => 'Most popular';

  @override
  String get storeCuisines => 'Cuisines';

  @override
  String get storeListView => 'List view';

  @override
  String get storeGridView => 'Grid view';

  @override
  String get productShowMore => 'more';

  @override
  String get productOffersTitle => 'Offers';

  @override
  String productOfferCode(String code) {
    return 'Code: $code';
  }

  @override
  String get productDeliveryTitle => 'Delivery';

  @override
  String productArrivesIn(String eta) {
    return 'Arrives in $eta';
  }

  @override
  String productArrivesInFrom(String eta, String store) {
    return 'Arrives in $eta from $store';
  }

  @override
  String productOrderWithin(int minutes) {
    return 'Order within $minutes min — the store closes soon';
  }

  @override
  String get searchFilterSearchHint => 'Search across filters';

  @override
  String get searchFilterNoMatch => 'No filter matches that';

  @override
  String get searchRating => 'Rating';

  @override
  String searchRatingAtLeast(String rating) {
    return '$rating+';
  }

  @override
  String get searchDealsDelivery => 'Deals & delivery';

  @override
  String get searchOnSale => 'On sale';

  @override
  String get searchCategory => 'Category';

  @override
  String get searchStore => 'Store';

  @override
  String get searchSortPriceLow => 'Price: low to high';

  @override
  String get searchSortPriceHigh => 'Price: high to low';

  @override
  String searchPriceRange(String min, String max) {
    return 'Prices here run from $min to $max';
  }

  @override
  String get checkoutFarFromAddress => 'You seem far from this address';

  @override
  String get checkoutReceiverTitle => 'Receiver details';

  @override
  String get checkoutChangeReceiver => 'Change receiver';

  @override
  String get checkoutReceiverName => 'Receiver\'s name';

  @override
  String get checkoutReceiverPhone => 'Receiver\'s phone';

  @override
  String get checkoutUseMyDetails => 'Use my details';

  @override
  String get checkoutReceiverMissing =>
      'Add the receiver\'s name and phone number';

  @override
  String get navOffers => 'Offers';

  @override
  String get offersSearchHint => 'Search deals';

  @override
  String get offersEmptyTitle => 'No offers right now';

  @override
  String get offersEmptyBody =>
      'New coupons and deals near you will show up here. Check back soon.';

  @override
  String get searchPriceDrop => 'Lowest price in 30 days';

  @override
  String get searchSortPopular => 'Best sellers';

  @override
  String get productLowestIn30Days => 'Lowest price in 30 days';

  @override
  String get productSpecsTitle => 'Specifications';

  @override
  String productSpecsShowAll(int count) {
    return 'Show all $count';
  }

  @override
  String get productSpecsShowLess => 'Show less';

  @override
  String get productBestSeller => 'Best seller';

  @override
  String get checkoutUpsellApply => 'Apply';

  @override
  String get checkoutDeliveryTimeTitle => 'Delivery time';

  @override
  String get checkoutDeliverNow => 'ASAP';

  @override
  String get checkoutDeliverNowClosed => 'The store is closed right now';

  @override
  String checkoutDeliverNowEta(int minutes) {
    return 'About $minutes min';
  }

  @override
  String get checkoutSchedule => 'Schedule';

  @override
  String get checkoutSchedulePick => 'Pick a delivery time';

  @override
  String get checkoutScheduleTitle => 'Choose a delivery time';

  @override
  String ordersScheduledFor(String slot) {
    return 'Scheduled · $slot';
  }

  @override
  String get hoursScheduleNote =>
      'You can still order now and pick a delivery time for when it opens.';

  @override
  String get adTag => 'Ad';

  @override
  String get screenMinSpend => 'Min. spend';

  @override
  String get screenExpiresLabel => 'Expires';

  @override
  String cartStoresSeparate(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count stores',
      one: '1 store',
    );
    return '$_temp0 · each delivers separately';
  }

  @override
  String get cartClearAll => 'Clear all';

  @override
  String get cartClearAllTitle => 'Clear all carts?';

  @override
  String get cartClearAllBody => 'Every item in every cart will be removed.';

  @override
  String get cartRemoveCart => 'Remove this cart';

  @override
  String get cartOptions => 'Cart options';

  @override
  String get cartAddItems => 'Add items';

  @override
  String cartMinOrderRemaining(String amount, String minimum) {
    return 'Add $amount more to reach the $minimum minimum';
  }

  @override
  String get cartScheduleLater => 'Schedule for later';

  @override
  String get checkoutPayWith => 'Pay with';

  @override
  String get checkoutReceiver => 'Receiver';

  @override
  String get checkoutAddNote => 'Add a note';

  @override
  String get checkoutNoteAdded => 'Note added';

  @override
  String get checkoutVouchers => 'Vouchers';

  @override
  String get checkoutAddCode => 'Add code';

  @override
  String get checkoutVoucherApplied => 'Applied';

  @override
  String get checkoutBestOffer => 'Best offer';

  @override
  String get checkoutYouSaveLabel => 'You save';

  @override
  String get checkoutTotalSavings => 'Total savings';

  @override
  String get checkoutOrderTotal => 'Order total';

  @override
  String get checkoutTipDockTitle => 'Make your rider\'s day';

  @override
  String get checkoutTipDockBody => 'The whole tip goes to your rider.';

  @override
  String get checkoutHideTips => 'Hide tips';

  @override
  String get checkoutPayWithApplePay => 'Pay with Apple Pay';

  @override
  String get checkoutPayWithGooglePay => 'Pay with Google Pay';

  @override
  String get checkoutTipCustom => 'Custom';

  @override
  String get checkoutAddVoucher => 'Add a voucher';

  @override
  String get checkoutVoucherHint => 'Enter a code or pick an offer';

  @override
  String checkoutYouSaveAmount(String amount) {
    return 'You save $amount';
  }

  @override
  String get addressLabelCurrent => 'Current location';

  @override
  String get homeAddressOutOfArea => 'Outside our delivery area';

  @override
  String get homeAddressAddPin => 'Add a pin to deliver here';

  @override
  String get homeAddressDeliveringHere => 'Delivering here';

  @override
  String get homeAddressEdit => 'Edit address';

  @override
  String get addressBuildingLabel => 'Building / tower (optional)';

  @override
  String get addressBuildingHint => 'Al Noor Tower';

  @override
  String get addressFloorLabel => 'Floor';

  @override
  String get addressFlatLabel => 'Flat / unit';

  @override
  String get addressMoreDetailsLabel => 'Street details (optional)';

  @override
  String get addressPinTitle => 'Set the delivery pin';

  @override
  String get addressPinAdjust => 'Adjust pin on map';

  @override
  String get addressPinSet => 'Set pin on map';

  @override
  String get addressPinHelp => 'Riders go to the exact pin';

  @override
  String get addressPinConfirm => 'Confirm location';

  @override
  String get addressStreetDetailsHint => 'Near the mosque, Gate 2';

  @override
  String get walletBalanceHint => 'Used at checkout when you pick Wallet';

  @override
  String get walletBalanceEmptyHint => 'Add money once, pay in one tap';

  @override
  String get walletInviteHint => 'Rewards land in this wallet';

  @override
  String get walletFilterAll => 'All';

  @override
  String get walletFilterIn => 'Money in';

  @override
  String get walletFilterOut => 'Money out';

  @override
  String get walletFilterEmpty => 'Nothing here yet';

  @override
  String get walletBalanceAfterHint => 'Balance after each';

  @override
  String get walletHowTitle => 'How your wallet fills up';

  @override
  String get walletHowTopUp => 'Top up';

  @override
  String get walletHowTopUpBody => 'With any of your payment methods, any time';

  @override
  String get walletHowRefunds => 'Refunds come back here';

  @override
  String get walletHowRefundsBody => 'For missing items and cancelled orders';

  @override
  String get walletHowInvites => 'Invite rewards';

  @override
  String get walletHowInvitesBody => 'From friends who join with your code';

  @override
  String walletBalanceShort(String amount) {
    return 'Balance $amount';
  }

  @override
  String get walletAmountLabel => 'Amount';

  @override
  String walletTopUpRange(String min, String max) {
    return 'Min $min · max $max per top up';
  }

  @override
  String get walletNewBalance => 'New balance';

  @override
  String get locationSetupPinHint =>
      'Move the map to put the pin on your door.';

  @override
  String get locationSetupStreetHint => 'Search street, area or building';

  @override
  String get locationSetupDeliverHere => 'We deliver here';

  @override
  String get locationSetupNotHereTitle => 'We don\'t deliver here yet';

  @override
  String get locationSetupNotHereBody => 'Move the pin into the shaded area.';

  @override
  String locationSetupGoToZone(String zone) {
    return 'Go to $zone';
  }

  @override
  String get locationSetupWhereWeDeliver => 'Where we deliver';

  @override
  String get locationSetupCurrentShort => 'Current location';

  @override
  String get locationSetupCurrentHint => 'Most accurate for riders';

  @override
  String locationSetupSignInLine(String signIn) {
    return 'Have an account? $signIn for your saved addresses';
  }

  @override
  String get locationSetupUseSaved => 'Choose a saved address';

  @override
  String get locationSetupResults => 'Results';

  @override
  String get checkoutDelivery => 'Delivery';

  @override
  String get checkoutPickup => 'Pickup';

  @override
  String get checkoutPickupFrom => 'Collect from the store';

  @override
  String get checkoutPickupNoFee =>
      'No delivery fee. We\'ll tell you when it\'s ready.';

  @override
  String get checkoutPickupDirections => 'Directions';

  @override
  String get checkoutPickupTimeTitle => 'Pickup time';

  @override
  String get trackingReadyToCollect => 'Ready to collect';

  @override
  String get trackingCollectFrom => 'You\'ll collect it from';

  @override
  String trackingShowOrderNumber(String number) {
    return 'Show order $number at the counter';
  }

  @override
  String get walletPayInStore => 'Pay in store';

  @override
  String get walletPayInStoreHint =>
      'Show a code at the counter of a Taste Track store';

  @override
  String get walletPayInStoreTitle => 'Show this at the counter';

  @override
  String get walletPayInStoreBody =>
      'The cashier scans it to add the purchase to your account and take it from your wallet. It works once.';

  @override
  String walletPayInStoreExpires(String time) {
    return 'New code in $time';
  }

  @override
  String get walletPayInStoreNewCode => 'Get a new code';

  @override
  String get loadErrorOfflineTitle => 'You\'re offline';

  @override
  String get loadErrorOfflineBody =>
      'Check your internet connection and try again.';

  @override
  String get loadErrorFailedBody =>
      'We couldn\'t load this. Please try again in a moment.';

  @override
  String get loadErrorInlineTitle => 'Couldn\'t load this';

  @override
  String get loadErrorInlineOfflineBody => 'Check your connection.';

  @override
  String get loadErrorInlineFailedBody => 'Please try again.';

  @override
  String get loadErrorMore => 'Couldn\'t load more';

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
