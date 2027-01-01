// ignore: unused_import
import 'package:intl/intl.dart' as intl;
import 'app_localizations.dart';

// ignore_for_file: type=lint

/// The translations for French (`fr`).
class AppLocalizationsFr extends AppLocalizations {
  AppLocalizationsFr([String locale = 'fr']) : super(locale);

  @override
  String get appTitle => 'Taste Track';

  @override
  String get commonCancel => 'Annuler';

  @override
  String get commonConfirm => 'Confirmer';

  @override
  String get commonContinue => 'Continuer';

  @override
  String get commonSave => 'Enregistrer';

  @override
  String get commonDone => 'Terminé';

  @override
  String get commonClose => 'Fermer';

  @override
  String get commonRetry => 'Réessayer';

  @override
  String get commonNext => 'Suivant';

  @override
  String get commonBack => 'Retour';

  @override
  String get commonSkip => 'Passer';

  @override
  String get commonSearch => 'Rechercher';

  @override
  String get commonApply => 'Appliquer';

  @override
  String get commonClear => 'Effacer';

  @override
  String get commonClearAll => 'Tout effacer';

  @override
  String get commonSeeAll => 'Tout voir';

  @override
  String get commonViewAll => 'Tout voir';

  @override
  String get commonEdit => 'Modifier';

  @override
  String get commonDelete => 'Supprimer';

  @override
  String get commonRemove => 'Retirer';

  @override
  String get commonAdd => 'Ajouter';

  @override
  String get commonShare => 'Partager';

  @override
  String get commonCopy => 'Copier';

  @override
  String get commonCopied => 'Copié';

  @override
  String get commonYes => 'Oui';

  @override
  String get commonNo => 'Non';

  @override
  String get commonOk => 'OK';

  @override
  String get commonLoading => 'Chargement…';

  @override
  String get commonSomethingWentWrong => 'Une erreur est survenue';

  @override
  String get commonNoResults => 'Aucun résultat';

  @override
  String get commonOptional => 'Facultatif';

  @override
  String get commonRequired => 'Obligatoire';

  @override
  String get commonFree => 'Gratuit';

  @override
  String get commonTotal => 'Total';

  @override
  String get commonSubtotal => 'Sous-total';

  @override
  String get commonToday => 'Aujourd\'hui';

  @override
  String get commonYesterday => 'Hier';

  @override
  String get commonTomorrow => 'Demain';

  @override
  String get settingsTitle => 'Paramètres';

  @override
  String get settingsSectionNotifications => 'Notifications';

  @override
  String get settingsSectionPreferences => 'Préférences';

  @override
  String get settingsSectionSupport => 'Assistance';

  @override
  String get settingsPushNotifications => 'Notifications push';

  @override
  String get settingsPushNotificationsSubtitle =>
      'Mises à jour des commandes et livraisons';

  @override
  String get settingsPromotions => 'Promotions et offres';

  @override
  String get settingsLanguage => 'Langue';

  @override
  String get settingsRtlLayout => 'Disposition de droite à gauche';

  @override
  String get settingsRtlAuto => 'Auto';

  @override
  String get settingsRtlOn => 'Activé';

  @override
  String get settingsRtlOff => 'Désactivé';

  @override
  String get settingsDarkMode => 'Mode sombre';

  @override
  String get settingsHelpCenter => 'Centre d\'aide';

  @override
  String get settingsTermsPrivacy => 'Conditions et confidentialité';

  @override
  String get settingsLogOut => 'Déconnexion';

  @override
  String get languageTitle => 'Langue';

  @override
  String get languageSubtitle =>
      'Choisissez la langue à utiliser dans l\'application.';

  @override
  String get languageApplied => 'Langue mise à jour';

  @override
  String get splashTagline => 'Photographiez-le. Vendez-le. Expédiez-le.';

  @override
  String get welcomeSlide1Chip => 'PHOTO POUR ACHETER';

  @override
  String get welcomeSlide1Title => 'Visez. Photographiez.\nC\'est à vous.';

  @override
  String get welcomeSlide2Chip => 'LIVRAISON RAPIDE';

  @override
  String get welcomeSlide2Title => 'À votre porte\nen quelques minutes.';

  @override
  String get welcomeSlide2Body =>
      'Un seul panier pour plusieurs boutiques — les vendeurs proches le préparent, les livreurs l\'apportent vite.';

  @override
  String get welcomeSlide3Chip => 'SÉLECTIONNÉ POUR VOUS';

  @override
  String get welcomeSlide3Title => 'Pensé pour\nvos goûts.';

  @override
  String get welcomeSlide3Body =>
      'Tendances, offres flash et nouveautés — adaptées à ce que vous aimez.';

  @override
  String get welcomeGetStarted => 'Commencer';

  @override
  String get authWelcome => 'Bienvenue';

  @override
  String get authVerifyNumber => 'Vérifiez votre numéro';

  @override
  String get authPhonePrompt =>
      'Entrez votre numéro de téléphone pour continuer. Nous vous enverrons un code par SMS.';

  @override
  String authOtpPrompt(String target) {
    return 'Entrez le code à 6 chiffres envoyé à $target.';
  }

  @override
  String get authOtpPromptFallbackTarget => 'votre téléphone';

  @override
  String get authPleaseWait => 'Veuillez patienter…';

  @override
  String get authOrContinueWith => 'ou continuer avec';

  @override
  String get authContinueWithGoogle => 'Continuer avec Google';

  @override
  String get authContinueWithApple => 'Continuer avec Apple';

  @override
  String authResendIn(String countdown) {
    return 'Vous ne l\'avez pas reçu ? Renvoyer dans $countdown';
  }

  @override
  String get authVerifying => 'Vérification…';

  @override
  String get authVerifyAndContinue => 'Vérifier et continuer';

  @override
  String get authSearchCountry => 'Rechercher un pays';

  @override
  String authErrorInvalidPhone(String country) {
    return 'Entrez un numéro de téléphone valide pour $country.';
  }

  @override
  String get authErrorEnterOtp => 'Entrez le code à 6 chiffres.';

  @override
  String get logoutConfirmTitle => 'Se déconnecter ?';

  @override
  String get logoutConfirmBody =>
      'Vous devrez vous reconnecter pour passer des commandes.';

  @override
  String get authErrorInvalidPhoneGeneric =>
      'Entrez un numéro de téléphone valide.';

  @override
  String get authErrorIncorrectCode => 'Ce code est incorrect. Réessayez.';

  @override
  String get authErrorCodeExpired =>
      'Ce code a expiré. Demandez-en un nouveau.';

  @override
  String get authErrorTooManyAttempts =>
      'Trop de tentatives. Réessayez plus tard.';

  @override
  String get authErrorSignInCancelled => 'La connexion a été annulée.';

  @override
  String get authErrorAccountExists =>
      'Ce compte existe déjà avec une autre méthode de connexion.';

  @override
  String get authErrorGeneric => 'Échec de l\'authentification.';

  @override
  String get paymentWallet => 'Portefeuille';

  @override
  String paymentWalletBalance(String amount) {
    return 'Solde $amount';
  }

  @override
  String paymentWalletBalanceShort(String amount) {
    return 'Solde $amount — insuffisant';
  }

  @override
  String get paymentCashOnDelivery => 'Paiement à la livraison';

  @override
  String get paymentCashOnDeliverySubtitle => 'Payez le livreur à l\'arrivée';

  @override
  String get paymentTestMode => 'Mode test';

  @override
  String get paymentNoMethods =>
      'Aucun mode de paiement disponible pour le moment.';

  @override
  String get paymentNotCompleted => 'Le paiement n\'a pas été finalisé.';

  @override
  String get paymentCancelled => 'Paiement annulé.';

  @override
  String get paymentFailed => 'Échec du paiement.';

  @override
  String get paymentOrderDescription => 'Paiement de la commande';

  @override
  String get checkoutErrorSessionExpired =>
      'Votre session a expiré. Veuillez vous reconnecter.';

  @override
  String checkoutErrorLoadMethods(String reason) {
    return 'Impossible de charger les modes de paiement. $reason';
  }

  @override
  String checkoutErrorLoadMethodsNetwork(String reason) {
    return 'Impossible de joindre le serveur pour charger les modes de paiement. $reason';
  }

  @override
  String get checkoutErrorEmptyCart => 'Votre panier est vide.';

  @override
  String get checkoutErrorNoAddress =>
      'Ajoutez une adresse de livraison avant de passer votre commande.';

  @override
  String checkoutPaymentCancelledUnpaid(String orderNumber) {
    return 'Paiement annulé. Votre commande $orderNumber est enregistrée et non payée.';
  }

  @override
  String checkoutPaymentFailedUnpaid(String reason, String orderNumber) {
    return '$reason La commande $orderNumber est enregistrée et non payée.';
  }

  @override
  String get errorRequestFailed => 'Échec de la requête';

  @override
  String errorRequestFailedWithCode(int statusCode) {
    return 'Échec de la requête ($statusCode)';
  }

  @override
  String get accountSetupTitle => 'Configurez votre compte';

  @override
  String get accountSetupSubtitle =>
      'Juste quelques informations pour que les vendeurs et livreurs sachent où livrer.';

  @override
  String get accountSetupFullName => 'Nom complet';

  @override
  String get accountSetupEmail => 'E-mail';

  @override
  String get accountSetupErrorName => 'Entrez votre nom.';

  @override
  String get commonSaving => 'Enregistrement…';

  @override
  String get locationSetupTitle => 'Où devons-nous livrer ?';

  @override
  String get locationSetupSubtitle =>
      'Définissez votre position pour voir les vendeurs proches et les délais de livraison.';

  @override
  String get locationSetupUseCurrent => 'Utiliser ma position actuelle';

  @override
  String get locationSetupSearchHint => 'Rechercher une adresse';

  @override
  String get locationSetupSavedAddresses => 'Adresses enregistrées';

  @override
  String get locationSetupConfirm => 'Confirmer la position';

  @override
  String get locationSetupFindingAddress => 'Recherche de l\'adresse…';

  @override
  String get locationSetupMovePin =>
      'Déplacez la carte pour positionner le repère';

  @override
  String get locationSetupErrorNoAddress =>
      'Recherchez une adresse ou déplacez le repère sur la carte.';

  @override
  String get locationSetupErrorPickOnMap =>
      'Choisissez une adresse sur la carte pour que nous puissions vérifier la livraison.';

  @override
  String get locationSetupErrorOutOfZone =>
      'Désolé, nous ne livrons pas encore cette zone.';

  @override
  String get locationSetupErrorServicesOff =>
      'Activez les services de localisation pour continuer.';

  @override
  String get locationSetupErrorPermission =>
      'L\'autorisation de localisation est requise pour trouver votre zone de livraison.';

  @override
  String get addressLabelHome => 'Domicile';

  @override
  String get addressLabelWork => 'Travail';

  @override
  String get addressLabelOther => 'Autre';

  @override
  String get rateTitle => 'Évaluez votre commande';

  @override
  String get rateStore => 'Évaluer le magasin';

  @override
  String get rateStoreSubtitle => 'Qualité et exactitude des produits';

  @override
  String get rateDelivery => 'Évaluer la livraison';

  @override
  String get rateDeliverySubtitle => 'Rapidité et expérience du livreur';

  @override
  String get rateCommentHint => 'Ajoutez un commentaire (facultatif)…';

  @override
  String get rateSubmit => 'Envoyer l\'évaluation';

  @override
  String get ratePickStars =>
      'Touchez les étoiles pour évaluer d\'abord le magasin.';

  @override
  String get rateThanks => 'Merci — votre avis aide les autres clients.';

  @override
  String get rateFailed =>
      'Nous n\'avons pas pu enregistrer votre avis. Réessayez.';

  @override
  String get rateStoreFallback => 'Le magasin';

  @override
  String get rateRiderFallback => 'Votre livreur';

  @override
  String get notificationsTitle => 'Notifications';

  @override
  String get notificationsEmptyTitle => 'Aucune notification pour l\'instant';

  @override
  String get notificationsEmptyBody =>
      'Les mises à jour de vos commandes apparaîtront ici.';

  @override
  String get notificationsMarkAllRead => 'Tout marquer comme lu';

  @override
  String get notificationsLoadFailed =>
      'Nous n\'avons pas pu charger vos notifications.';

  @override
  String get profileEditTitle => 'Modifier le profil';

  @override
  String get profileEditSubtitle => 'Gardez votre nom, e-mail et photo à jour.';

  @override
  String get profileSaved => 'Profil mis à jour';

  @override
  String get profilePhotoFailed =>
      'Nous n\'avons pas pu importer cette photo. Essayez-en une autre.';

  @override
  String profileMessagesNew(int count) {
    return '$count nouveaux';
  }

  @override
  String get profileStores => 'Magasins';

  @override
  String get profileInviteFriends => 'Inviter des amis';

  @override
  String get referralTitle => 'Inviter des amis';

  @override
  String referralBody(String app) {
    return 'Partagez votre code personnel avec des amis qui débutent sur $app.';
  }

  @override
  String get referralYourCode => 'Votre code';

  @override
  String get referralNoCode =>
      'Votre code d\'invitation apparaîtra ici une fois votre compte prêt.';

  @override
  String get referralCopied => 'Code copié';

  @override
  String get referralShareButton => 'Partager l\'invitation';

  @override
  String referralShareMessage(String app, String code) {
    return 'Rejoignez-moi sur $app ! Utilisez mon code $code lors de votre inscription.';
  }

  @override
  String get referralHowTitle => 'Comment ça marche';

  @override
  String get referralStep1 => 'Partagez votre code avec un ami.';

  @override
  String get referralStep2 => 'Il le saisit lors de la création de son compte.';

  @override
  String get referralStep3 =>
      'Toute récompense d\'invitation disponible dans votre région est ajoutée à votre portefeuille.';

  @override
  String get helpTitle => 'Aide et assistance';

  @override
  String get helpCallUs => 'Appelez-nous';

  @override
  String get helpEmailUs => 'Envoyez-nous un e-mail';

  @override
  String get helpTopicsTitle => 'Questions fréquentes';

  @override
  String get helpOrderTitle => 'Besoin d\'aide avec une commande ?';

  @override
  String get helpOrderBody =>
      'Ouvrez la commande pour discuter avec votre livreur ou voir son dernier statut.';

  @override
  String get helpOrderButton => 'Voir mes commandes';

  @override
  String get helpNoContacts =>
      'Les contacts d\'assistance n\'ont pas encore été configurés.';

  @override
  String helpCannotOpen(String target) {
    return 'Impossible d\'ouvrir $target.';
  }

  @override
  String get helpQWhere => 'Où est ma commande ?';

  @override
  String get helpAWhere =>
      'Allez dans Profil, puis Mes commandes, et touchez la commande. Le statut en direct, la position du livreur et une discussion avec lui sont tous sur cet écran.';

  @override
  String get helpQCancel => 'Puis-je annuler une commande ?';

  @override
  String get helpACancel =>
      'Oui, tant que le magasin ne l\'a pas acceptée. Ouvrez la commande et touchez Annuler. Ensuite, contactez l\'assistance.';

  @override
  String get helpQRefund => 'Comment fonctionnent les remboursements ?';

  @override
  String get helpARefund =>
      'Si un magasin refuse ou annule une commande payée, le montant est remboursé sur votre moyen de paiement d\'origine ou votre portefeuille. Pour toute autre question, contactez l\'assistance avec votre numéro de commande.';

  @override
  String get helpQSnap => 'Comment fonctionne Snap to Shop ?';

  @override
  String get helpASnap =>
      'Prenez ou choisissez une photo d\'un produit et nous trouverons des articles correspondants chez les magasins qui vous livrent.';

  @override
  String get helpQWallet => 'Comment fonctionne le portefeuille ?';

  @override
  String get helpAWallet =>
      'Rechargez depuis l\'écran Portefeuille et payez vos commandes avec votre solde au moment du paiement. Votre solde est dans la devise de votre marché.';

  @override
  String get trackingHelp => 'Aide';

  @override
  String get trackingCallFailed =>
      'Impossible de démarrer un appel vers votre livreur.';

  @override
  String get orderPlacedTitle => 'Commande passée';

  @override
  String orderPlacedBody(String store) {
    return 'Nous avons envoyé votre commande à $store. Nous vous préviendrons dès qu\'il l\'acceptera.';
  }

  @override
  String orderPlacedNumber(String number) {
    return 'Commande $number';
  }

  @override
  String get orderPlacedTrack => 'Suivre la commande';

  @override
  String get orderPlacedContinue => 'Continuer mes achats';

  @override
  String get cartAddedTitle => 'Ajouté au panier';

  @override
  String get cartViewCart => 'Voir le panier';

  @override
  String get snapTitle => 'Snap to Shop';

  @override
  String get snapCaptureHeadline => 'Trouvez-le à partir d\'une photo';

  @override
  String get snapCaptureBody =>
      'Prenez une photo d\'un produit ou choisissez-en une dans votre galerie, et nous trouverons des articles correspondants près de vous.';

  @override
  String get snapTipCenter => 'Centrez l\'article dans une bonne lumière';

  @override
  String get snapTipOneItem =>
      'Un seul produit par photo donne de meilleurs résultats';

  @override
  String get snapTipBackground =>
      'Les arrière-plans simples donnent des correspondances plus précises';

  @override
  String get snapTakePhoto => 'Prendre une photo';

  @override
  String get snapChooseFromGallery => 'Choisir dans la galerie';

  @override
  String get snapCameraDenied =>
      'L\'accès à l\'appareil photo est désactivé. Autorisez-le dans Réglages, ou choisissez une photo de votre galerie.';

  @override
  String get snapGalleryDenied =>
      'L\'accès aux photos est désactivé. Autorisez-le dans Réglages pour choisir une photo.';

  @override
  String get snapCameraUnavailable =>
      'Appareil photo indisponible. Essayez de choisir une photo dans votre galerie.';

  @override
  String get snapReadFailed =>
      'Impossible de lire cette image. Essayez une autre photo.';

  @override
  String get snapAnalyzing => 'Analyse de votre photo…';

  @override
  String get snapStepDetect => 'Détection du produit';

  @override
  String get snapStepAttributes =>
      'Lecture de la marque, de la taille et de la couleur';

  @override
  String get snapStepMatches => 'Recherche de correspondances près de vous';

  @override
  String get snapAnalyzeFailedTitle =>
      'Nous n\'avons pas pu analyser cette photo';

  @override
  String get snapAnalyzeFailedBody =>
      'Vérifiez votre connexion et réessayez, ou reprenez la photo.';

  @override
  String get snapNoPhotoTitle => 'Aucune photo capturée';

  @override
  String get snapNoPhotoBody =>
      'Prenez une photo ou choisissez-en une dans votre galerie pour lancer la recherche.';

  @override
  String get snapRetake => 'Reprendre';

  @override
  String get snapLowConfidence =>
      'Confiance visuelle faible — affichage des correspondances de catégorie les plus proches';

  @override
  String get snapDetected => 'Détecté';

  @override
  String get snapRefine => 'Affiner';

  @override
  String get snapNoDetails => 'Aucun détail détecté';

  @override
  String get snapYourPhoto => 'Votre photo';

  @override
  String get snapRefineTitle => 'Affinez votre recherche';

  @override
  String get snapRefineSubtitle => 'Réduisez les résultats par prix.';

  @override
  String get snapWhatWeSaw => 'CE QUE NOUS AVONS VU';

  @override
  String get snapMaxPrice => 'PRIX MAX';

  @override
  String snapAttributeLine(String label, String value) {
    return '$label : $value';
  }

  @override
  String snapShowMatches(int count) {
    return 'Afficher les résultats ($count)';
  }

  @override
  String get storeNotFoundTitle => 'Magasin introuvable';

  @override
  String get storeNotFoundBody =>
      'Ce magasin a peut-être fermé ou n\'est plus disponible.';

  @override
  String get storeLoadFailedBody =>
      'Nous n\'avons pas pu charger ce magasin. Vérifiez votre connexion et réessayez.';

  @override
  String get storeTabAll => 'Tout';

  @override
  String get storeTabTopRated => 'Les mieux notés';

  @override
  String get storeTabNewest => 'Nouveautés';

  @override
  String get storeTabLowestPrice => 'Prix le plus bas';

  @override
  String get storeNoProducts => 'Pas encore de produits';

  @override
  String get storeProductsLoadFailed => 'Impossible de charger les produits';

  @override
  String get storeLoadMoreFailed => 'Impossible de charger plus de produits';

  @override
  String storeReviewCount(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count avis',
      one: '1 avis',
    );
    return '$_temp0';
  }

  @override
  String storeOrdersCount(String orders) {
    return '$orders commandes';
  }

  @override
  String get storeFreeDelivery => 'Livraison gratuite';

  @override
  String storeDeliveryFee(String fee) {
    return 'Livraison $fee';
  }

  @override
  String storeFreeDeliveryOver(String amount) {
    return 'gratuite au-delà de $amount';
  }

  @override
  String storeShareText(String store, String app) {
    return 'Découvrez $store sur $app';
  }

  @override
  String get storeVerified => 'Magasin vérifié';

  @override
  String get storeFeaturedTitle => 'Magasins à la une';

  @override
  String get storeNoShops => 'Aucun magasin trouvé';

  @override
  String get productCouldNotAddTitle => 'Impossible d\'ajouter';

  @override
  String get productCouldNotAddBody =>
      'Cet article n\'a pas pu être ajouté à votre panier.';

  @override
  String get productAiListing => 'Fiche IA';

  @override
  String get productInStock => 'En stock';

  @override
  String get productOutOfStock => 'Rupture de stock';

  @override
  String get productRequiresPrescription => 'Ordonnance requise';

  @override
  String get productDescription => 'Description';

  @override
  String get productSimilarItems => 'Articles similaires';

  @override
  String get productFrequentlyBought => 'Souvent achetés ensemble';

  @override
  String get productAddToCart => 'Ajouter au panier';

  @override
  String get productVerified => 'Vérifié';

  @override
  String get productVisitStore => 'Visiter le magasin';

  @override
  String get productOptions => 'Options';

  @override
  String get productNotFound => 'Ce produit n\'est plus disponible.';

  @override
  String get productLoadFailed =>
      'Impossible de charger ce produit. Vérifiez votre connexion et réessayez.';

  @override
  String productVariantPriceDelta(String label, String price) {
    return '$label · +$price';
  }

  @override
  String productSaveDiscount(String amount) {
    return 'Économisez $amount';
  }

  @override
  String productReviewCount(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count avis',
      one: '1 avis',
    );
    return '$_temp0';
  }

  @override
  String productShareText(String title, String price, String app) {
    return 'Découvrez $title ($price) sur $app';
  }

  @override
  String productShareTextFromStore(
      String title, String price, String store, String app) {
    return 'Découvrez $title ($price) chez $store sur $app';
  }

  @override
  String get dishInvalid => 'Plat invalide';

  @override
  String get dishNotFound => 'Plat introuvable';

  @override
  String get dishLoadFailed => 'Nous n\'avons pas pu charger ce plat.';

  @override
  String get dishNoteHint => 'Ajoutez une note pour la cuisine…';

  @override
  String get dishUnavailableNow =>
      'Ce plat ne peut pas être commandé pour le moment.';

  @override
  String get dishAddItem => 'Ajouter l\'article';

  @override
  String get dishRuleChooseOne => 'Choisissez 1';

  @override
  String get dishRuleUpToOne => 'Choisissez jusqu\'à 1';

  @override
  String dishRuleChooseN(int count) {
    return 'Choisissez $count';
  }

  @override
  String dishRuleChooseRange(int min, int max) {
    return 'Choisissez entre $min et $max';
  }

  @override
  String dishRuleUpToN(int count) {
    return 'Choisissez jusqu\'à $count';
  }

  @override
  String dishRuleAtLeastN(int count) {
    return 'Choisissez au moins $count';
  }

  @override
  String dishPickRequired(String group) {
    return 'Veuillez choisir un $group.';
  }

  @override
  String dishPickAtLeast(int count, String group) {
    return 'Choisissez au moins $count dans $group.';
  }

  @override
  String get dishOptionUnavailable => 'Indisponible';

  @override
  String get common2TryAgain => 'Réessayer';

  @override
  String get common2GoBack => 'Retour';

  @override
  String get common2NetworkError =>
      'Impossible de joindre le serveur. Vérifiez votre connexion et réessayez.';

  @override
  String get common2SessionExpired =>
      'Votre session a expiré. Veuillez vous reconnecter.';

  @override
  String get authResendCode => 'Renvoyer le code';

  @override
  String get authCodeResent => 'Nous vous avons envoyé un nouveau code.';

  @override
  String authTermsApp(String app) {
    return 'En continuant, vous acceptez les conditions d\'utilisation et la politique de confidentialité de $app.';
  }

  @override
  String onbWelcomeSlide1BodyApp(String app) {
    return 'Pointez votre caméra sur ce que vous aimez — $app le trouve chez les vendeurs près de vous.';
  }

  @override
  String get onbSplashTagline =>
      'Tout ce dont vous avez besoin, livré rapidement.';

  @override
  String get onbEmailHint => 'nom@exemple.com';

  @override
  String get profileShopping => 'Achats';

  @override
  String get profileAccount => 'Compte';

  @override
  String get profileMyOrders => 'Mes commandes';

  @override
  String get profileMessages => 'Messages';

  @override
  String get profileAddresses => 'Adresses';

  @override
  String get profileAddContact => 'Ajoutez vos coordonnées';

  @override
  String get profileYourAccount => 'Votre compte';

  @override
  String get profileWalletBalance => 'Solde du portefeuille';

  @override
  String get settingsTerms => 'Conditions d\'utilisation';

  @override
  String get settingsPrivacy => 'Politique de confidentialité';

  @override
  String get addressAddNew => 'Ajouter une nouvelle adresse';

  @override
  String get addressDefaultHint =>
      'Touchez une adresse pour en faire votre adresse par défaut — les nouvelles commandes y seront livrées.';

  @override
  String get addressEmptyTitle => 'Aucune adresse enregistrée';

  @override
  String get addressEmptyBody =>
      'Ajoutez-en une pour que le paiement sache où envoyer vos commandes.';

  @override
  String get addressDefaultBadge => 'Par défaut';

  @override
  String get addressEditTitle => 'Modifier l\'adresse';

  @override
  String get addressAddTitle => 'Ajouter une adresse';

  @override
  String get addressSearchLabel => 'Rechercher une adresse';

  @override
  String get addressSearchHint => 'Rue, quartier ou point de repère';

  @override
  String get addressLine2Label => 'Appartement, étage, bâtiment (facultatif)';

  @override
  String get addressLine2Hint => 'Appt 4B';

  @override
  String get addressNoteLabel => 'Note de livraison (facultatif)';

  @override
  String get addressNoteHint => 'Laisser devant la porte';

  @override
  String get addressSaveAs => 'Enregistrer sous';

  @override
  String get addressCustomLabelHint => 'Chez maman';

  @override
  String get addressSaveChanges => 'Enregistrer les modifications';

  @override
  String get addressSave => 'Enregistrer l\'adresse';

  @override
  String get addressDeleteTitle => 'Supprimer cette adresse ?';

  @override
  String get addressDeleteBody => 'Elle sera retirée de votre compte.';

  @override
  String get addressSetDefault => 'Définir par défaut';

  @override
  String get addressSetDefaultBody =>
      'Les commandes sont livrées ici sauf si vous le modifiez.';

  @override
  String get addressErrorPickStreet =>
      'Recherchez votre adresse et choisissez-la dans la liste.';

  @override
  String get addressErrorPickFromSearch =>
      'Choisissez l\'adresse dans la recherche pour que nous puissions vérifier la livraison.';

  @override
  String get addressErrorName => 'Donnez un nom à cette adresse.';

  @override
  String get walletAvailableBalance => 'Solde disponible';

  @override
  String get walletTopUp => 'Recharger';

  @override
  String get walletTransactions => 'Transactions';

  @override
  String get walletNoActivity =>
      'Aucune activité de portefeuille pour l\'instant.';

  @override
  String get walletLoadFailed =>
      'Nous n\'avons pas pu charger votre portefeuille.';

  @override
  String get walletTopUpTitle => 'Recharger le portefeuille';

  @override
  String walletTopUpAdded(String amount) {
    return '$amount ajouté à votre portefeuille.';
  }

  @override
  String get walletOtherAmount => 'Saisir un autre montant';

  @override
  String get walletPayWith => 'Payer avec';

  @override
  String get walletAddFunds => 'Ajouter des fonds';

  @override
  String walletAddAmount(String amount) {
    return 'Ajouter $amount';
  }

  @override
  String get walletInvalidAmount => 'Saisissez un montant valide.';

  @override
  String walletMinTopUp(String amount) {
    return 'La recharge minimale est de $amount.';
  }

  @override
  String walletMaxTopUp(String amount) {
    return 'La recharge maximale est de $amount.';
  }

  @override
  String get walletChooseMethod => 'Choisissez d\'abord un mode de paiement.';

  @override
  String get ordersTabActive => 'En cours';

  @override
  String get ordersTabPast => 'Passées';

  @override
  String get ordersCannotReorder => 'Impossible de recommander';

  @override
  String get ordersItemsUnavailable => 'Ces articles ne sont plus disponibles.';

  @override
  String get ordersLoadFailed => 'Nous n\'avons pas pu charger vos commandes.';

  @override
  String get ordersEmptyActiveTitle => 'Aucune commande en cours';

  @override
  String get ordersEmptyActiveBody =>
      'Vos commandes en cours et leur progression apparaîtront ici.';

  @override
  String get ordersEmptyPastTitle => 'Pas encore de commandes passées';

  @override
  String get ordersEmptyPastBody =>
      'Les commandes livrées et annulées sont conservées ici.';

  @override
  String get ordersThisWeek => 'Cette semaine';

  @override
  String get ordersEarlier => 'Plus tôt';

  @override
  String ordersItemCount(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count articles',
      one: '1 article',
    );
    return '$_temp0';
  }

  @override
  String ordersStatusPreparing(String status) {
    return '$status · en préparation';
  }

  @override
  String get ordersArrivingSoon => 'Arrive bientôt';

  @override
  String ordersArrivingIn(int minutes) {
    return 'Arrive dans ~$minutes min';
  }

  @override
  String ordersRiderNearby(String eta, String rider) {
    return '$eta · $rider est à proximité';
  }

  @override
  String get ordersWaitingStore => 'En attente de confirmation du magasin';

  @override
  String get ordersWaitingRestaurant =>
      'En attente de confirmation du restaurant';

  @override
  String get ordersWaitingPharmacist =>
      'En attente de confirmation du pharmacien';

  @override
  String get ordersWaitingCourier => 'En attente de confirmation du coursier';

  @override
  String get ordersPreparing => 'Préparation de votre commande';

  @override
  String ordersEstimatedDelivery(String time) {
    return 'Livraison estimée $time';
  }

  @override
  String get ordersTrack => 'Suivre';

  @override
  String get ordersDelivered => 'Livrée';

  @override
  String get ordersReorder => 'Recommander';

  @override
  String get ordersRate => 'Évaluer la commande';

  @override
  String get ordersReceipt => 'Reçu';

  @override
  String ordersPlacedOn(String date) {
    return 'Passée le $date';
  }

  @override
  String get ordersPaid => 'Payée';

  @override
  String get ordersUnpaid => 'Non payée';

  @override
  String get trackingCancelTitle => 'Annuler la commande ?';

  @override
  String get trackingCancelOrder => 'Annuler la commande';

  @override
  String get trackingKeepIt => 'La conserver';

  @override
  String get trackingCancelBody =>
      'Le magasin sera informé et tout paiement sera remboursé.';

  @override
  String get trackingCancelled => 'Votre commande a été annulée.';

  @override
  String get trackingCancelFailed =>
      'Cette commande ne pouvait plus être annulée.';

  @override
  String get trackingOrderFallback => 'Commande';

  @override
  String get trackingNotFound => 'Cette commande est introuvable.';

  @override
  String get trackingLoadFailed =>
      'Nous n\'avons pas pu charger cette commande.';

  @override
  String get trackingStore => 'Magasin';

  @override
  String get trackingDeliveryAddress => 'Adresse de livraison';

  @override
  String get trackingRider => 'Livreur';

  @override
  String trackingAboutMin(int minutes) {
    return 'Environ $minutes min';
  }

  @override
  String trackingArrivingIn(int minutes) {
    return 'Arrive dans environ $minutes min';
  }

  @override
  String get trackingLive => 'En direct';

  @override
  String trackingMinAway(int minutes) {
    return 'À $minutes min';
  }

  @override
  String get trackingOrderStatus => 'Statut de la commande';

  @override
  String trackingConfirmedBy(String store) {
    return 'Confirmée par $store';
  }

  @override
  String trackingItems(int count) {
    return 'Articles ($count)';
  }

  @override
  String get trackingDiscount => 'Remise';

  @override
  String get trackingDelivery => 'Livraison';

  @override
  String get trackingServiceFee => 'Frais de service';

  @override
  String get trackingTip => 'Pourboire';

  @override
  String get chatSayHelloRider => 'Dites bonjour à votre livreur';

  @override
  String get chatSayHelloDoctor => 'Dites bonjour à votre médecin';

  @override
  String get chatSayHelloStore => 'Dites bonjour au magasin';

  @override
  String get chatHintRider => 'Envoyez un message à votre livreur…';

  @override
  String get chatHintDoctor => 'Envoyez un message à votre médecin…';

  @override
  String get chatHintStore => 'Envoyez un message au magasin…';

  @override
  String get chatTypeRider => 'Livreur';

  @override
  String get chatTypeDoctor => 'Médecin';

  @override
  String get chatTypeStore => 'Magasin';

  @override
  String get chatQrWhereAreYou => 'Où êtes-vous ?';

  @override
  String get chatQrAtGate => 'Je suis au portail';

  @override
  String get chatQrCallMe => 'Veuillez m\'appeler';

  @override
  String get chatQrThanks => 'Merci !';

  @override
  String get chatQrDoctorHello => 'Bonjour, docteur';

  @override
  String get chatQrDoctorMedication => 'J\'ai une question sur mon traitement';

  @override
  String get chatQrDoctorSymptoms => 'J\'aimerais décrire mes symptômes';

  @override
  String get chatQrStoreReady => 'Ma commande est-elle prête ?';

  @override
  String get chatQrStoreChange => 'Puis-je modifier ma commande ?';

  @override
  String get chatSendFailed => 'Envoi impossible';

  @override
  String get chatSendFailedBody => 'Veuillez réessayer.';

  @override
  String get chatNotFound => 'Conversation introuvable.';

  @override
  String chatOrderTagId(int id) {
    return 'Commande n° $id';
  }

  @override
  String get chatNow => 'Maintenant';

  @override
  String chatMinutesShort(int count) {
    return '$count min';
  }

  @override
  String chatDaysShort(int count) {
    return '$count j';
  }

  @override
  String get chatSearchHint => 'Rechercher des messages';

  @override
  String get chatEmpty =>
      'Pas encore de discussions.\nOuvrez une livraison en cours pour contacter votre livreur.';

  @override
  String chatYouPrefix(String text) {
    return 'Vous : $text';
  }

  @override
  String get chatNoMessages => 'Aucun message pour l\'instant';

  @override
  String get navHome => 'Accueil';

  @override
  String get navCart => 'Panier';

  @override
  String get navProfile => 'Profil';

  @override
  String get homeModuleFood => 'Restauration';

  @override
  String get foodCravingTitle => 'Envie de quoi aujourd\'hui ?';

  @override
  String get foodRestaurants => 'Restaurants';

  @override
  String get foodLoadFailed =>
      'Nous n\'avons pas pu charger les restaurants. Vérifiez votre connexion et réessayez.';

  @override
  String get foodFilterAll => 'Tout';

  @override
  String get foodFilterNearby => 'À proximité';

  @override
  String get foodFilterTopRated => 'Les mieux notés';

  @override
  String get foodFilterOffers => 'Offres';

  @override
  String get foodFilterFreeDelivery => 'Livraison gratuite';

  @override
  String get foodFilterUnder30 => 'Moins de 30 min';

  @override
  String get foodTopRatedNearYou => 'Les mieux notés près de vous';

  @override
  String get foodTrendingNow => 'Tendance en ce moment';

  @override
  String get foodOffersForYou => 'Offres pour vous';

  @override
  String get foodFastestNearYou => 'Les plus rapides près de vous';

  @override
  String get foodSearchHint => 'Rechercher des plats et des restaurants';

  @override
  String get foodNoRestaurantsMatch =>
      'Aucun restaurant ne correspond encore à ce filtre';

  @override
  String get foodFreeDelivery => 'Livraison gratuite';

  @override
  String get foodVerifiedStore => 'Magasin vérifié';

  @override
  String get foodRestaurantLoadFailed =>
      'Nous n\'avons pas pu charger ce restaurant.';

  @override
  String foodRatingsCount(String count) {
    return '$count avis';
  }

  @override
  String get foodDeliveryTime => 'Délai de livraison';

  @override
  String get foodDeliveryFee => 'Frais de livraison';

  @override
  String get foodMenuPopular => 'Populaire';

  @override
  String get foodNoItemsInCategory => 'Aucun article dans cette catégorie';

  @override
  String get foodSearchIdleTitle => 'Trouver des restaurants';

  @override
  String get foodSearchIdleBody =>
      'Recherchez par nom de restaurant ou par plat du menu';

  @override
  String get foodSearchFailed =>
      'Échec de la recherche. Vérifiez votre connexion et réessayez.';

  @override
  String foodSearchNoResults(String query) {
    return 'Aucun restaurant pour « $query »';
  }

  @override
  String get foodSearchFieldHint => 'Rechercher restaurants et plats';

  @override
  String get promoKicker => 'PROMO';

  @override
  String get categoryLoadFailed =>
      'Impossible de charger cette catégorie. Vérifiez votre connexion et réessayez.';

  @override
  String get categoryNotFound => 'Cette catégorie n\'est pas disponible.';

  @override
  String get categoryStoresNearYou => 'Magasins près de vous';

  @override
  String get categoryPopularNow => 'Populaire en ce moment';

  @override
  String categorySeeAllCount(int count) {
    return 'Tout voir ($count)';
  }

  @override
  String get categoryEmpty =>
      'Rien dans cette catégorie dans votre zone pour l\'instant.';

  @override
  String categoryStoreCount(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count magasins',
      one: '1 magasin',
    );
    return '$_temp0';
  }

  @override
  String categorySearchIn(String category) {
    return 'Rechercher dans $category';
  }

  @override
  String get categoryAllTitle => 'Toutes les catégories';

  @override
  String categoryBrowseCount(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'Parcourir $count rayons',
      one: 'Parcourir 1 rayon',
    );
    return '$_temp0';
  }

  @override
  String get categoryListLoadFailed =>
      'Impossible de charger les catégories. Vérifiez votre connexion et réessayez.';

  @override
  String get categoryListEmpty => 'Pas encore de catégories.';

  @override
  String promoFromPrice(String price) {
    return 'À partir de $price';
  }

  @override
  String promoPercentOff(String percent) {
    return '$percent % de réduction';
  }

  @override
  String promoAmountOff(String amount) {
    return '$amount de réduction';
  }

  @override
  String get promoSpecialPrice => 'Prix spécial';

  @override
  String get promoSpecialOffer => 'Offre spéciale';

  @override
  String get promoLoadFailed =>
      'Impossible de charger cette promotion. Vérifiez votre connexion et réessayez.';

  @override
  String get promoNotFound =>
      'Cette promotion est terminée ou n\'est pas disponible.';

  @override
  String promoProductCount(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count produits',
      one: '1 produit',
      zero: 'Aucun produit',
    );
    return '$_temp0';
  }

  @override
  String get promoNoProducts =>
      'Aucun produit dans cette promotion dans votre zone pour l\'instant.';

  @override
  String promoUseCode(String code) {
    return 'Utiliser le code $code';
  }

  @override
  String searchMatchCount(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count correspondances',
      one: '1 correspondance',
      zero: 'Aucune correspondance',
    );
    return '$_temp0';
  }

  @override
  String get searchRankedBySimilarity => 'Classé par similarité';

  @override
  String get searchRecent => 'Récent';

  @override
  String get searchNoRecent => 'Aucune recherche récente';

  @override
  String get searchTrending => 'Tendance près de vous';

  @override
  String get searchNoTrending => 'Aucune recherche tendance pour l\'instant';

  @override
  String get searchSnapCardBody =>
      'Vous ne savez pas comment le décrire ? Pointez votre caméra dessus.';

  @override
  String get searchPharmacyAll => 'Tout';

  @override
  String get searchPharmacyPrescription => 'Ordonnance';

  @override
  String get searchPharmacyOtc => 'Sans ordonnance';

  @override
  String get searchPharmacyBrand => 'Marque';

  @override
  String get searchFilters => 'Filtres';

  @override
  String searchFiltersCount(int count) {
    return 'Filtres ($count)';
  }

  @override
  String get searchSortBy => 'Trier par';

  @override
  String get searchSortRelevance => 'Meilleure correspondance';

  @override
  String get searchSortPrice => 'Prix le plus bas';

  @override
  String get searchSortRating => 'Les mieux notés';

  @override
  String get searchSortNewest => 'Les plus récents';

  @override
  String searchItemCount(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count articles',
      one: '1 article',
      zero: 'Aucun article',
    );
    return '$_temp0';
  }

  @override
  String searchResultCount(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count résultats',
      one: '1 résultat',
      zero: 'Aucun résultat',
    );
    return '$_temp0';
  }

  @override
  String searchShowResults(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'Afficher $count résultats',
      one: 'Afficher 1 résultat',
      zero: 'Aucun résultat',
    );
    return '$_temp0';
  }

  @override
  String get searchLoadFailed =>
      'Impossible de charger les résultats. Vérifiez votre connexion et réessayez.';

  @override
  String get searchNoProducts => 'Aucun produit trouvé';

  @override
  String searchNoResultsFor(String term) {
    return 'Aucun résultat pour « $term »';
  }

  @override
  String get searchVisualMatches => 'Correspondances visuelles';

  @override
  String get searchHintGrocery => 'Rechercher dans l\'épicerie';

  @override
  String get searchHintProducts => 'Rechercher des produits';

  @override
  String get searchRxBadge => 'Ord.';

  @override
  String get searchOtcBadge => 'Sans ord.';

  @override
  String get searchPrice => 'Prix';

  @override
  String get searchPriceMin => 'Min';

  @override
  String get searchPriceMax => 'Max';

  @override
  String get searchInStockOnly => 'En stock uniquement';

  @override
  String get searchReset => 'Réinitialiser';

  @override
  String get cartAddMoreItems => 'Ajouter plus d\'articles';

  @override
  String get cartBackToCarts => 'Retour à vos paniers';

  @override
  String get cartCheckout => 'Paiement';

  @override
  String cartDeliveryIn(String eta) {
    return 'Livraison en $eta';
  }

  @override
  String get cartEmptyBody =>
      'Ajoutez des articles d\'une épicerie, d\'un restaurant ou d\'une boutique pour commencer.';

  @override
  String get cartEmptyTitle => 'Vos paniers sont vides';

  @override
  String get cartFeesAtCheckout =>
      'La livraison, les frais de service, le pourboire et les codes promo sont calculés au paiement.';

  @override
  String cartGoToCheckout(int count, String subtotal) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count articles',
      one: '1 article',
    );
    return '$_temp0 · Paiement · $subtotal';
  }

  @override
  String cartItemsSubtotal(int count, String subtotal) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count articles',
      one: '1 article',
    );
    return '$_temp0 · $subtotal';
  }

  @override
  String get cartKindGrocery => 'Épicerie';

  @override
  String get cartKindRestaurant => 'Restaurant';

  @override
  String get cartKindShop => 'Boutique';

  @override
  String cartQtyTimes(int qty) {
    return '$qty×';
  }

  @override
  String get cartStartShopping => 'Commencer les achats';

  @override
  String get cartThisCartEmpty => 'Ce panier est vide';

  @override
  String get cartYourCarts => 'Vos paniers';

  @override
  String get checkoutAddMore => 'Ajouter plus';

  @override
  String get checkoutAddressLoadError =>
      'Impossible de charger vos adresses enregistrées.';

  @override
  String get checkoutBasketEmpty => 'Ce panier est vide.';

  @override
  String get checkoutCalculating => 'Calcul de votre total…';

  @override
  String get checkoutChange => 'Modifier';

  @override
  String get checkoutCustomTipInvalid => 'Saisissez un montant valide.';

  @override
  String checkoutCustomTipMax(String amount) {
    return 'Le pourboire ne peut pas dépasser $amount.';
  }

  @override
  String get checkoutCustomTipSet => 'Définir le pourboire';

  @override
  String get checkoutCustomTipTitle => 'Pourboire personnalisé';

  @override
  String get checkoutDeliverTo => 'Livrer à';

  @override
  String get checkoutDeliveryFee => 'Frais de livraison';

  @override
  String get checkoutDiscount => 'Remise';

  @override
  String get checkoutErrorLoadMethodsOffline =>
      'Impossible de charger les modes de paiement. Vérifiez votre connexion.';

  @override
  String checkoutEta(int minutes) {
    return 'Livraison estimée dans environ $minutes min';
  }

  @override
  String get checkoutNoAddress =>
      'Pas encore d\'adresse de livraison. Touchez Modifier pour en ajouter une.';

  @override
  String get checkoutOrderUnpaidTitle => 'Commande enregistrée — non payée';

  @override
  String get checkoutPayment => 'Paiement';

  @override
  String checkoutPaymentProcessing(String orderNumber) {
    return 'Le paiement de la commande $orderNumber est toujours en cours de traitement. Nous mettrons à jour la commande dès qu\'il sera validé.';
  }

  @override
  String get checkoutPlaceFailed => 'Impossible de passer votre commande.';

  @override
  String get checkoutPlaceOrder => 'Passer la commande';

  @override
  String checkoutPlaceOrderTotal(String total) {
    return 'Passer la commande · $total';
  }

  @override
  String checkoutPromoApplied(String code) {
    return '$code appliqué';
  }

  @override
  String checkoutPromoDiscount(String code) {
    return 'Promo ($code)';
  }

  @override
  String get checkoutPromoHint => 'Entrer le code promo';

  @override
  String get checkoutPromoInvalid =>
      'Ce code promo n\'est pas valide pour cette commande.';

  @override
  String get checkoutPromoTitle => 'Code promo';

  @override
  String get checkoutQuoteNetworkError =>
      'Impossible de calculer votre total. Vérifiez votre connexion et réessayez.';

  @override
  String get checkoutRiderTip => 'Pourboire du livreur';

  @override
  String get checkoutRxRequired =>
      'Un ou plusieurs articles nécessitent une ordonnance approuvée. Touchez pour en téléverser une.';

  @override
  String get checkoutServiceFee => 'Frais de service';

  @override
  String get checkoutSetDeliveryLocation => 'Définir le lieu de livraison';

  @override
  String get checkoutSingleStoreNote =>
      'Paiement en un seul magasin — une seule livraison pour votre panier.';

  @override
  String get checkoutTipOther => 'Autre';

  @override
  String get checkoutTipYourRider => 'Laisser un pourboire à votre livreur';

  @override
  String get checkoutTitle => 'Paiement';

  @override
  String get checkoutYourOrder => 'Votre commande';

  @override
  String get consultBookTitle => 'Réserver une consultation';

  @override
  String get consultBookingFailed =>
      'Impossible de réserver la consultation. Veuillez réessayer.';

  @override
  String consultButton(String fee) {
    return 'Consulter · $fee';
  }

  @override
  String get consultChatOnlyNote =>
      'Les appels vidéo arrivent bientôt — cette consultation se déroule par chat.';

  @override
  String get consultMethodsError =>
      'Impossible de charger les modes de paiement.';

  @override
  String consultRetryPayment(String fee) {
    return 'Réessayer le paiement · $fee';
  }

  @override
  String get consultUnpaidSaved =>
      'Votre consultation est réservée mais pas encore payée — touchez Réessayer le paiement pour la régler.';

  @override
  String get doctorAvailableNow => 'Disponible maintenant';

  @override
  String get doctorBook => 'Réserver';

  @override
  String get doctorConsult => 'Consulter';

  @override
  String get doctorEmpty =>
      'Aucun médecin disponible pour cette spécialité pour le moment.';

  @override
  String get doctorEmptyOnline =>
      'Aucun médecin n\'est en ligne pour cette spécialité pour le moment.';

  @override
  String get doctorFeePrefix => 'Tarif';

  @override
  String doctorHeroFrom(String fee) {
    return 'à partir de $fee par consultation';
  }

  @override
  String doctorHeroOnline(int count) {
    return '$count en ligne maintenant';
  }

  @override
  String get doctorHeroTitle => 'Parler à un médecin';

  @override
  String get doctorHeroVerified => 'Médecins vérifiés';

  @override
  String get doctorListSubtitle =>
      'Consultations par chat avec des médecins vérifiés';

  @override
  String get doctorListTitle => 'Consulter un médecin';

  @override
  String get doctorLoadError =>
      'Impossible de charger les médecins. Vérifiez votre connexion et réessayez.';

  @override
  String get doctorNextPrefix => 'Suivant :';

  @override
  String get doctorOnlineNow => 'En ligne maintenant';

  @override
  String get doctorSpecialtyChild => 'Pédiatrie';

  @override
  String get doctorSpecialtyDental => 'Dentaire';

  @override
  String get doctorSpecialtyGeneral => 'Médecine générale';

  @override
  String get doctorSpecialtyMental => 'Santé mentale';

  @override
  String get doctorSpecialtySkinHair => 'Peau et cheveux';

  @override
  String get doctorSpecialtyWomens => 'Santé des femmes';

  @override
  String get doctorUnavailable => 'Indisponible';

  @override
  String get doctorVerifiedNote =>
      'Tous les médecins sont vérifiés. Obtenez une ordonnance numérique que vous pouvez utiliser dans l\'application.';

  @override
  String doctorYearsExp(int years) {
    String _temp0 = intl.Intl.pluralLogic(
      years,
      locale: localeName,
      other: '$years ans d\'exp.',
      one: '1 an d\'exp.',
    );
    return '$_temp0';
  }

  @override
  String get labAddAddress => 'Ajouter une adresse';

  @override
  String get labAdded => 'Ajouté';

  @override
  String get labAvailableSlots => 'Créneaux disponibles';

  @override
  String get labBookFailed =>
      'Impossible de réserver votre créneau. Veuillez réessayer.';

  @override
  String get labBooked =>
      'Analyse réservée. Un préleveur passera au créneau que vous avez choisi.';

  @override
  String get labCatalogSubtitle => 'Prélèvement d\'échantillon à domicile';

  @override
  String get labCatalogTitle => 'Réserver une analyse';

  @override
  String labChooseSlotCount(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'Choisir un créneau · $count analyses',
      one: 'Choisir un créneau · 1 analyse',
    );
    return '$_temp0';
  }

  @override
  String get labCollectionAddress => 'Adresse de prélèvement';

  @override
  String get labEmptyCatalog =>
      'Aucune analyse n\'est disponible pour le moment.';

  @override
  String get labHomeCollectionBody =>
      'Un préleveur vous rend visite au créneau que vous choisissez.';

  @override
  String get labHomeCollectionTitle => 'Prélèvement à domicile gratuit';

  @override
  String get labIndividualTests => 'Analyses individuelles';

  @override
  String get labLoadError =>
      'Impossible de charger les analyses. Vérifiez votre connexion et réessayez.';

  @override
  String get labNoAddresses => 'Aucune adresse enregistrée pour l\'instant.';

  @override
  String get labNoFasting => 'Pas de jeûne requis';

  @override
  String labNoResults(String query) {
    return 'Aucune analyse ne correspond à « $query ».';
  }

  @override
  String labParameters(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count paramètres',
      one: '1 paramètre',
    );
    return '$_temp0';
  }

  @override
  String get labPopularPackages => 'Formules populaires';

  @override
  String labReportIn(String time) {
    return 'Résultat $time';
  }

  @override
  String get labSearchHint => 'Rechercher des analyses, ex. NFS, thyroïde…';

  @override
  String labSlotLabel(String day, String time) {
    return '$day · $time';
  }

  @override
  String get labSlotPassed =>
      'Ce créneau est passé. Veuillez en choisir un autre.';

  @override
  String get labSlotTitle => 'Choisir un créneau';

  @override
  String get labStepLoadError =>
      'Impossible de charger vos adresses et modes de paiement.';

  @override
  String get patientAddFailed =>
      'Impossible d\'ajouter cette personne. Veuillez réessayer.';

  @override
  String get patientAddMember => 'Ajouter un membre';

  @override
  String get patientAddTitle => 'Ajouter un membre de la famille';

  @override
  String get patientMyself => 'Moi-même';

  @override
  String get patientName => 'Nom';

  @override
  String get patientNameHint => 'Nom complet';

  @override
  String get patientRelation => 'Relation';

  @override
  String get patientRelationChild => 'Enfant';

  @override
  String get patientRelationOther => 'Autre';

  @override
  String get patientRelationParent => 'Parent';

  @override
  String get patientRelationSpouse => 'Conjoint(e)';

  @override
  String get patientWhoFor => 'Pour qui est-ce ?';

  @override
  String get payRefunded => 'Ce paiement a été remboursé.';

  @override
  String get payStillProcessing =>
      'Votre paiement est toujours en cours de traitement.';

  @override
  String get payWith => 'Payer avec';

  @override
  String get rxApproveAndPay => 'Approuver et payer';

  @override
  String get rxDropzoneBody => 'Photo nette ou PDF · JPG, PNG · jusqu\'à 10 Mo';

  @override
  String get rxExpiredBody =>
      'Téléversez une nouvelle ordonnance pour commander à nouveau.';

  @override
  String get rxExpiredTitle => 'Cette ordonnance a expiré';

  @override
  String get rxFiles => 'Fichiers';

  @override
  String rxFilesAdded(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count fichiers ajoutés',
      one: '1 fichier ajouté',
    );
    return '$_temp0';
  }

  @override
  String rxFilesCount(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count fichiers',
      one: '1 fichier',
    );
    return '$_temp0';
  }

  @override
  String rxForPatient(String name) {
    return 'Pour $name';
  }

  @override
  String get rxGallery => 'Galerie';

  @override
  String get rxHow1Body =>
      'Prenez une photo ou joignez un fichier de votre médecin.';

  @override
  String get rxHow2Body =>
      'Un pharmacien agréé vérifie le dosage et confirme le prix.';

  @override
  String get rxHow2Title => 'Le pharmacien l\'examine';

  @override
  String get rxHow3Body =>
      'Nous vous envoyons le devis — vous l\'approuvez avant que nous préparions votre commande.';

  @override
  String get rxHow4Body => 'Livraison discrète à votre adresse.';

  @override
  String get rxHow4Title => 'Livré à votre porte';

  @override
  String get rxHowItWorks => 'Comment ça marche';

  @override
  String get rxListEmptyBody =>
      'Téléversez une ordonnance et un pharmacien l\'examinera et vous enverra un devis.';

  @override
  String get rxListEmptyTitle => 'Pas encore d\'ordonnances';

  @override
  String rxListItemTitle(String id) {
    return 'Ordonnance n° $id';
  }

  @override
  String get rxListTitle => 'Mes ordonnances';

  @override
  String get rxLoadError =>
      'Impossible de charger vos ordonnances. Vérifiez votre connexion et réessayez.';

  @override
  String get rxPayStartFailed =>
      'Impossible de démarrer le paiement. Veuillez réessayer.';

  @override
  String get rxPaymentConfirmed =>
      'Paiement confirmé. Votre commande de pharmacie est en route.';

  @override
  String get rxPharmacistQuote => 'Devis du pharmacien';

  @override
  String get rxPrivacyNote =>
      'Votre ordonnance est privée. Seul le pharmacien assigné peut la consulter.';

  @override
  String rxQuoteAmount(String amount) {
    return 'Devis : $amount';
  }

  @override
  String get rxRejectedTitle => 'N\'a pas pu être traitée';

  @override
  String get rxSendToPharmacist => 'Envoyer au pharmacien';

  @override
  String get rxStatusApproved => 'Confirmée';

  @override
  String get rxStatusExpired => 'Expirée';

  @override
  String get rxStatusLoadError => 'Impossible de charger cette ordonnance.';

  @override
  String get rxStatusQuoted => 'Devis prêt';

  @override
  String get rxStatusRejected => 'Rejetée';

  @override
  String get rxStatusSubmitted => 'Envoyée';

  @override
  String get rxStatusTitle => 'Statut de l\'ordonnance';

  @override
  String get rxStatusUnderReview => 'Examen par le pharmacien';

  @override
  String get rxStepApprovedBody =>
      'Préparation de votre commande pour la livraison.';

  @override
  String get rxStepQuotedBody =>
      'Approuvez et payez pour confirmer votre commande.';

  @override
  String get rxStepReviewBody =>
      'Vérification du dosage et de la disponibilité.';

  @override
  String get rxStepSubmittedBody => 'Un pharmacien l\'examinera bientôt.';

  @override
  String get rxSubmitFailed =>
      'Impossible d\'envoyer votre ordonnance. Veuillez réessayer.';

  @override
  String get rxTakePhoto => 'Prendre une photo';

  @override
  String get rxUploadCta => 'Téléverser une ordonnance';

  @override
  String get rxUploadSubtitle => 'Examinée par un pharmacien agréé';

  @override
  String get rxUploadTitle => 'Commander avec ordonnance';

  @override
  String get rxUploadYourRx => 'Téléversez votre ordonnance';

  @override
  String get rxViewMyOrders => 'Voir mes commandes';

  @override
  String get rxViewOrder => 'Voir la commande';

  @override
  String labConfirmBooking(String total) {
    return 'Confirmer la réservation · $total';
  }

  @override
  String get trackingUnpaidTitle => 'Paiement non effectué';

  @override
  String get trackingUnpaidBody =>
      'Votre commande est enregistrée mais n\'a pas encore été payée.';

  @override
  String get trackingPayNow => 'Payer maintenant';

  @override
  String get trackingPaymentReceived => 'Paiement reçu.';

  @override
  String get trackingChooseMethod => 'Choisir un mode de paiement';

  @override
  String get homeSetDeliveryLocation => 'Définir le lieu de livraison';

  @override
  String get homeDeliverTo => 'Livrer à';

  @override
  String get homeNotifications => 'Notifications';

  @override
  String get homeSearchEverything => 'Tout rechercher';

  @override
  String get homeSnapToShop => 'Photo pour acheter';

  @override
  String get homeWhatDoYouNeed => 'De quoi avez-vous besoin ?';

  @override
  String get homePopularNearYou => 'Populaire près de vous';

  @override
  String get homeOrderAgain => 'Recommander';

  @override
  String get homeMyOrders => 'Mes commandes';

  @override
  String homeDeliveryFeeAmount(String amount) {
    return 'Livraison $amount';
  }

  @override
  String get homeLoadFailedTitle => 'Nous n\'avons pas pu charger votre fil';

  @override
  String get homeLoadFailedBody =>
      'Vérifiez votre connexion internet et réessayez.';

  @override
  String get homeEmptyNoLocationTitle => 'Définissez votre lieu de livraison';

  @override
  String get homeEmptyNoLocationBody =>
      'Dites-nous où vous êtes et nous vous montrerons les magasins et produits qui peuvent vous atteindre.';

  @override
  String get homeEmptyNoStoresTitle => 'Aucun magasin à proximité';

  @override
  String get homeEmptyNoStoresBody =>
      'Rien ne livre dans cette zone pour le moment. Revenez bientôt ou essayez une autre adresse.';

  @override
  String get homeEmptyChooseLocation => 'Choisir un lieu';

  @override
  String get homeChangeLocation => 'Changer le lieu de livraison';

  @override
  String get homeThisAddress => 'cette adresse';

  @override
  String get homeNoCoverageTitle => 'Nous ne livrons pas encore ici';

  @override
  String homeNoCoverageBody(String location) {
    return 'Nous ne livrons pas encore à $location. Choisissez une adresse dans une zone que nous desservons.';
  }

  @override
  String homeNoCoverageBodyBrand(String app, String location) {
    return '$app ne livre pas encore à $location. Choisissez une adresse dans une zone que nous desservons.';
  }

  @override
  String get homeModuleGrocery => 'Épicerie';

  @override
  String get homeModulePharmacy => 'Pharmacie';

  @override
  String get homeModuleShops => 'Boutiques';

  @override
  String get homeModuleParcel => 'Envoyer un colis';

  @override
  String get homeModuleFoodSubtitle => 'Restaurants près de vous';

  @override
  String get homeModuleGrocerySubtitle => 'Besoins frais et quotidiens';

  @override
  String get homeModulePharmacySubtitle => 'Médicaments et bien-être';

  @override
  String get homeModuleShopsSubtitle => 'Tout le reste';

  @override
  String get homeModuleParcelSubtitle => 'Faites livrer un colis en ville';

  @override
  String get homeComingSoon => 'Bientôt disponible';

  @override
  String get homeModuleComingSoonBody =>
      'Ce service n\'est pas encore disponible dans votre zone.';

  @override
  String homeModuleOnTheWay(String module) {
    return '$module arrive bientôt';
  }

  @override
  String get homeAddressNeedsPin =>
      'Cette adresse a besoin d\'un emplacement sur la carte. Veuillez l\'ajouter à nouveau.';

  @override
  String get homeNoSavedAddresses =>
      'Pas encore d\'adresses enregistrées. Ajoutez-en une pour commencer.';

  @override
  String get homeAddNewAddress => 'Ajouter une nouvelle adresse';

  @override
  String get homeAddressDefault => 'Par défaut';

  @override
  String get homeAddressActive => 'Active';

  @override
  String get homeCartOutOfZoneTitle =>
      'Certains paniers ne peuvent pas être livrés ici';

  @override
  String homeCartOutOfZoneBody(String stores) {
    return '$stores ne livre pas à votre nouvelle adresse. Retirer ces articles de votre panier ?';
  }

  @override
  String get homeCartOutOfZoneKeep => 'Garder pour l\'instant';

  @override
  String get homeCartOutOfZoneRemove => 'Retirer';

  @override
  String get grocerySearchHint => 'Rechercher des produits d\'épicerie';

  @override
  String get grocerySearchProducts => 'Rechercher des produits';

  @override
  String groceryStoreName(String app) {
    return '$app Épicerie';
  }

  @override
  String groceryDeliveryIn(String eta) {
    return 'Livraison en $eta';
  }

  @override
  String get groceryChange => 'Changer';

  @override
  String get groceryShopByCategory => 'Acheter par catégorie';

  @override
  String get groceryHighlightsTitle => 'Les temps forts de la semaine';

  @override
  String get groceryBrandAisleTitle => 'Sélection fraîcheur';

  @override
  String get groceryBestSellers => 'Meilleures ventes près de vous';

  @override
  String get groceryFreeDeliveryUnlocked => 'Vous avez la livraison gratuite';

  @override
  String groceryAddForFreeDelivery(String amount) {
    return 'Ajoutez $amount pour la livraison gratuite';
  }

  @override
  String groceryItemCount(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count articles',
      one: '1 article',
    );
    return '$_temp0';
  }

  @override
  String get groceryAisleEmpty => 'Pas encore de produits dans ce rayon.';

  @override
  String get groceryAisleLoadFailed =>
      'Nous n\'avons pas pu charger ce rayon. Vérifiez votre connexion et réessayez.';

  @override
  String grocerySearchIn(String category) {
    return 'Rechercher dans $category';
  }

  @override
  String get pharmacySearchHint =>
      'Rechercher médicaments et produits de santé';

  @override
  String get pharmacyRxTitle => 'Commander avec ordonnance';

  @override
  String get pharmacyRxBody =>
      'Téléversez votre ordonnance — un pharmacien agréé la prépare et la livre.';

  @override
  String get pharmacyMyPrescriptions => 'Mes ordonnances';

  @override
  String get pharmacyFindMedicine => 'Trouver un médicament';

  @override
  String get pharmacyConsultDoctor => 'Consulter un médecin';

  @override
  String get pharmacyBookLabTest => 'Réserver une analyse';

  @override
  String get pharmacyShopByNeed => 'Acheter par besoin de santé';

  @override
  String get pharmacyWellness => 'Essentiels bien-être';

  @override
  String get pharmacyVitamins => 'Vitamines et compléments';

  @override
  String get pharmacyColdFlu => 'Soin rhume et grippe';

  @override
  String get pharmacyPainRelief => 'Antidouleurs';

  @override
  String get pharmacyAssuranceTitle => 'Médicaments authentiques.';

  @override
  String get pharmacyAssuranceBody =>
      'Chaque commande est vérifiée par un pharmacien agréé.';

  @override
  String get shopsSearchHint => 'Rechercher produits et marques';

  @override
  String get shopsCategories => 'Catégories';

  @override
  String get shopsTopStores => 'Meilleurs magasins';

  @override
  String get shopsAllShops => 'Toutes les boutiques';

  @override
  String get shopsNoneNearby => 'Pas encore de boutiques à proximité';

  @override
  String get shopsLoadFailed =>
      'Nous n\'avons pas pu charger les boutiques. Vérifiez votre connexion et réessayez.';

  @override
  String get parcelSubtitle => 'Coursier porte-à-porte';

  @override
  String get parcelTrackLast => 'Vérifiez votre dernier colis';

  @override
  String get parcelChooseVehicle => 'Choisir un véhicule';

  @override
  String get parcelPackageDetails => 'Détails du colis';

  @override
  String get parcelPickupFrom => 'Récupérer à';

  @override
  String get parcelPickupFromTitle => 'Récupérer à';

  @override
  String get parcelLocatingPickup => 'Recherche de votre position…';

  @override
  String get parcelAddPickup => 'Ajouter une adresse de collecte';

  @override
  String get parcelDropOffAt => 'Déposer à';

  @override
  String get parcelDropOffTitle => 'Déposer à';

  @override
  String get parcelAddDestination => 'Ajouter une adresse de destination';

  @override
  String get parcelContents => 'Contenu';

  @override
  String get parcelContentsHint => 'Documents, nourriture, électronique…';

  @override
  String get parcelEstFare => 'Tarif estimé';

  @override
  String parcelDistanceKm(String distance) {
    return '$distance km';
  }

  @override
  String parcelDistanceMi(String distance) {
    return '$distance mi';
  }

  @override
  String get parcelFindCourier => 'Trouver un coursier';

  @override
  String get parcelPhotoUploadFailed =>
      'Nous n\'avons pas pu téléverser la photo. Retirez-la ou réessayez.';

  @override
  String get parcelRequestFailed =>
      'Impossible de demander un coursier. Veuillez réessayer.';

  @override
  String get parcelAddressSearchFailed =>
      'La recherche d\'adresse a échoué. Vérifiez votre connexion et réessayez.';

  @override
  String get parcelVehicleBike => 'Vélo';

  @override
  String get parcelVehicleCar => 'Voiture';

  @override
  String get parcelVehicleVan => 'Camionnette';

  @override
  String parcelUpToKg(int kg) {
    return '≤ $kg kg';
  }

  @override
  String get parcelWeightUpTo1 => '≤ 1 kg';

  @override
  String get parcelWeight1To5 => '1 à 5 kg';

  @override
  String get parcelWeight5To20 => '5 à 20 kg';

  @override
  String get parcelWeightOver20 => '20 kg et plus';

  @override
  String get parcelCategoryDocuments => 'Documents';

  @override
  String get parcelCategoryFood => 'Nourriture';

  @override
  String get parcelCategoryElectronics => 'Électronique';

  @override
  String get parcelCategoryClothing => 'Vêtements';

  @override
  String get parcelCategoryGifts => 'Cadeaux';

  @override
  String get parcelCategoryOther => 'Autre';

  @override
  String get parcelWhatSending => 'Qu\'envoyez-vous ?';

  @override
  String get parcelDescribeContents => 'Décrivez le contenu';

  @override
  String get parcelDescribeHint =>
      'ex. 2 enveloppes scellées avec documents légaux, à garder à la verticale.';

  @override
  String get parcelApproxWeight => 'Poids approximatif';

  @override
  String get parcelDeclaredValue => 'Valeur déclarée';

  @override
  String get parcelHandling => 'Manipulation';

  @override
  String get parcelFragileTitle => 'Fragile — à manipuler avec précaution';

  @override
  String get parcelFragileBody =>
      'Le coursier est informé de le garder à la verticale et en sécurité.';

  @override
  String get parcelAddPhoto => 'Ajouter une photo';

  @override
  String get parcelSaveDetails => 'Enregistrer les détails';

  @override
  String get parcelStatusSearching => 'Nous vous trouvons un coursier';

  @override
  String get parcelStatusAssigned => 'Un coursier est en route';

  @override
  String get parcelStatusPickedUp => 'Votre colis a été récupéré';

  @override
  String get parcelStatusDelivered => 'Votre colis a été livré';

  @override
  String get parcelStatusCancelled => 'Cette demande a été annulée';

  @override
  String get parcelStatusLoadFailed =>
      'Nous n\'avons pas pu charger cette demande';

  @override
  String get parcelSearchingBody =>
      'Vous recevrez une notification dès qu\'un coursier acceptera votre colis.';

  @override
  String get parcelStatusPullToRefresh =>
      'Tirez vers le bas pour actualiser le statut.';

  @override
  String get parcelStatusStale =>
      'Impossible d\'actualiser — affichage du dernier statut connu.';

  @override
  String get parcelDropOff => 'Dépose';

  @override
  String get parcelVehicle => 'Véhicule';

  @override
  String get parcelCourier => 'Coursier';

  @override
  String get parcelFare => 'Tarif';

  @override
  String get foodRestaurantNotFound => 'Ce restaurant n\'est plus disponible.';

  @override
  String get storePausedTitle => 'Ne prend pas de commandes pour le moment';

  @override
  String storePausedBody(String store) {
    return '$store a suspendu les nouvelles commandes. Vous pouvez naviguer et commander dès leur retour.';
  }

  @override
  String get optStockOutOfStock => 'Rupture de stock';

  @override
  String optStockLeft(int count) {
    return '$count restants';
  }

  @override
  String optStockOnlyLeft(int count, String name) {
    return 'Plus que $count restants de $name';
  }

  @override
  String get optStockLimitTitle => 'Quantité limitée';

  @override
  String optStockChipOut(String name) {
    return '$name · Rupture de stock';
  }

  @override
  String get hoursOpeningHours => 'Heures d\'ouverture';

  @override
  String get hoursShowSchedule => 'Afficher les heures d\'ouverture';

  @override
  String get hoursHideSchedule => 'Masquer les heures d\'ouverture';

  @override
  String get hoursClosed => 'Fermé';

  @override
  String get hoursOpen24h => 'Ouvert 24h/24';

  @override
  String get hoursOpenNow => 'Ouvert maintenant';

  @override
  String get hoursClosedNowTitle => 'Fermé en ce moment';

  @override
  String hoursOpensTodayAt(String time) {
    return 'Ouvre aujourd\'hui à $time';
  }

  @override
  String hoursOpensTomorrowAt(String time) {
    return 'Ouvre demain à $time';
  }

  @override
  String hoursOpensDayAt(String day, String time) {
    return 'Ouvre $day à $time';
  }

  @override
  String get hoursBrowseNote =>
      'Vous pouvez toujours naviguer et commander dès l\'ouverture.';

  @override
  String hoursTagOpensAt(String time) {
    return 'Ouvre à $time';
  }

  @override
  String get hoursTagOpensTomorrow => 'Ouvre demain';

  @override
  String hoursTagOpensDay(String day) {
    return 'Ouvre $day';
  }

  @override
  String get hoursTagPaused => 'En pause';

  @override
  String hoursStoreClosedTitle(String store) {
    return '$store est fermé en ce moment';
  }

  @override
  String get hoursAddWhenOpen =>
      'Vous pouvez ajouter des articles dès l\'ouverture.';

  @override
  String hoursCartClosedNotice(String store) {
    return '$store est fermé en ce moment. Vous pouvez passer cette commande dès l\'ouverture.';
  }

  @override
  String hoursCartPausedNotice(String store) {
    return '$store a suspendu les nouvelles commandes. Vous pouvez passer cette commande dès leur retour.';
  }

  @override
  String get hoursCheckoutClosedBody =>
      'Passer commande se débloque dès que le magasin ouvre.';

  @override
  String get hoursCheckAgain => 'Vérifier à nouveau';

  @override
  String get hoursNoOpenStores => 'Aucun magasin n\'est ouvert en ce moment';

  @override
  String get screenIncreaseQuantity => 'Augmenter la quantité';

  @override
  String get screenDecreaseQuantity => 'Diminuer la quantité';

  @override
  String screenInCart(int count) {
    return '$count dans le panier';
  }

  @override
  String get screenRx => 'Ord.';

  @override
  String get screenOfficialStore => 'Boutique officielle';

  @override
  String get screenStorePaused => 'En pause';

  @override
  String get screenFreeDeliveryUnlocked =>
      'Vous avez débloqué la livraison gratuite';

  @override
  String screenAddMoreForFreeDelivery(String amount) {
    return 'Ajoutez $amount de plus pour la livraison gratuite';
  }

  @override
  String get screenSoon => 'Bientôt';

  @override
  String get screenDismiss => 'Ignorer';

  @override
  String screenSlideLabel(int index, int count) {
    return 'Diapositive $index sur $count';
  }

  @override
  String get screenHeaderGreeting => 'Que souhaitez-vous aujourd\'hui ?';

  @override
  String get screenLoadFailedTitle => 'Nous n\'avons pas pu charger cette page';

  @override
  String get screenLoadFailedBody =>
      'Vérifiez votre connexion internet et réessayez.';

  @override
  String get screenRefreshFailed =>
      'Actualisation impossible. Affichage de la dernière version enregistrée.';

  @override
  String get screenNotFoundTitle => 'Cette page n\'est pas disponible';

  @override
  String get screenNotFoundBody =>
      'Elle a peut-être pris fin ou été déplacée. Essayez plutôt une recherche.';

  @override
  String get screenEmptyTitle => 'Rien ici pour l\'instant';

  @override
  String get screenEmptyBody =>
      'Rien dans cette section ne livre dans votre zone pour le moment.';

  @override
  String get screenBrowseAisle => 'Parcourir tous les articles';

  @override
  String get screenSearchCategory => 'Rechercher dans cette catégorie';

  @override
  String get screenListEmpty => 'Rien à afficher ici pour le moment.';

  @override
  String get screenListLoadFailed =>
      'Nous n\'avons pas pu charger cette liste.';

  @override
  String get screenListLoadMoreFailed =>
      'Impossible de charger plus. Touchez pour réessayer.';

  @override
  String get screenNoMatches => 'Aucun magasin ne correspond à ces filtres.';

  @override
  String screenEndsIn(String time) {
    return 'Se termine dans $time';
  }

  @override
  String screenCountdownDays(int count) {
    return '$count j';
  }

  @override
  String screenCountdownHours(int count) {
    return '$count h';
  }

  @override
  String screenCountdownMinutes(int count) {
    return '$count min';
  }

  @override
  String screenCountdownSeconds(int count) {
    return '$count s';
  }

  @override
  String screenStockLeft(int count) {
    return '$count restants';
  }

  @override
  String get screenCopyCode => 'Copier le code';

  @override
  String get screenCopied => 'Copié';

  @override
  String screenCouponCode(String code) {
    return 'Code $code';
  }

  @override
  String get screenAllAisles => 'Tous les rayons';

  @override
  String screenMinOrder(String amount) {
    return 'Commande min. $amount';
  }

  @override
  String screenExpires(String date) {
    return 'Expire le $date';
  }

  @override
  String get screenViewOrder => 'Voir la commande';

  @override
  String get screenChipOpenNow => 'Ouvert maintenant';

  @override
  String get screenChipFreeDelivery => 'Livraison gratuite';

  @override
  String get screenChipTopRated => 'Les mieux notés';

  @override
  String get screenChipUnder30 => 'Moins de 30 min';

  @override
  String get screenChipOffers => 'Offres';

  @override
  String get screenChipNew => 'Nouveau';

  @override
  String screenCouponCopied(String code) {
    return 'Code $code copié. Nous l\'ajouterons au paiement.';
  }

  @override
  String screenCouponCopiedStore(String code, String store) {
    return 'Code $code copié. Nous l\'ajouterons quand vous paierez chez $store.';
  }

  @override
  String get screenPreviewBanner => 'Aperçu — non en ligne';

  @override
  String get screenPreviewInvalidTitle => 'Ce lien d\'aperçu a expiré';

  @override
  String get screenPreviewInvalidBody =>
      'Créez un nouvel aperçu depuis le Créateur d\'écrans et scannez-le à nouveau.';

  @override
  String reviewPromptTitle(String store) {
    return 'Comment s\'est passée votre commande chez $store ?';
  }

  @override
  String get reviewPromptSubtitle =>
      'Votre note aide la boutique et les autres clients.';

  @override
  String get reviewPromptNotNow => 'Pas maintenant';

  @override
  String get reviewPromptRateItems => 'Noter aussi les articles';

  @override
  String get rateItemsTitle => 'Notez les articles';

  @override
  String get rateItemsSubtitle =>
      'Facultatif — vos étoiles s\'affichent sur la page de chaque produit.';

  @override
  String get orderYourRating => 'Votre note';

  @override
  String get orderRatingStore => 'Boutique';

  @override
  String get orderRatingDelivery => 'Livraison';

  @override
  String get cancelReasonTitle => 'Pourquoi annulez-vous ?';

  @override
  String get cancelReasonSubtitle =>
      'Cela aide le magasin et nous à nous améliorer.';

  @override
  String get cancelReasonChangedMind => 'J\'ai changé d\'avis';

  @override
  String get cancelReasonOrderedByMistake => 'Commande passée par erreur';

  @override
  String get cancelReasonWrongAddress => 'Mauvaise adresse de livraison';

  @override
  String get cancelReasonTakingTooLong => 'Ça prend trop de temps';

  @override
  String get cancelReasonPaymentIssue => 'Problème de paiement';

  @override
  String get cancelReasonFoundElsewhere => 'J\'ai trouvé une meilleure option';

  @override
  String get cancelReasonOther => 'Autre raison';

  @override
  String get cancelReasonNoteHint =>
      'Autre chose à nous signaler ? (facultatif)';

  @override
  String get cancelReasonNoteRequired =>
      'Dites-nous-en un peu plus sur la raison.';

  @override
  String get ordersPaymentPending => 'Paiement en attente';

  @override
  String get ordersPaymentPendingHint =>
      'Payez pour envoyer cette commande au magasin';

  @override
  String get ordersBadgeRefunded => 'Remboursé';

  @override
  String get ordersBadgePartiallyRefunded => 'Partiellement remboursé';

  @override
  String get ordersBadgeCashOnDelivery => 'Paiement à la livraison';

  @override
  String get ordersBadgeAwaitingPayment => 'Paiement en attente';

  @override
  String ordersRefundedAmount(String amount) {
    return '$amount remboursé';
  }

  @override
  String ordersCancelledBecause(String reason) {
    return 'Motif : $reason';
  }

  @override
  String get ordersDownloadReceipt => 'Télécharger le PDF';

  @override
  String get ordersReceiptFailed =>
      'Impossible de créer le reçu. Veuillez réessayer.';

  @override
  String get ordersReceiptPreparing => 'Préparation de votre reçu…';

  @override
  String get trackingCancellationTitle => 'Pourquoi elle a été annulée';

  @override
  String get trackingRejectionTitle => 'Pourquoi le magasin a refusé';

  @override
  String get trackingDeliveryProofTitle => 'Photo de livraison';

  @override
  String get trackingDeliveryProofBody => 'Prise par votre livreur à la porte.';

  @override
  String get trackingDeliveryProofFailed =>
      'La photo n\'a pas pu être chargée.';

  @override
  String get trackingHistoryTitle => 'Historique des commandes';

  @override
  String get trackingArrivingSoon => 'Arrivée imminente';

  @override
  String get trackingGetHelp => 'Obtenir de l\'aide pour cette commande';

  @override
  String get trackingGetHelpHint =>
      'Articles manquants, retard ou problème de paiement';

  @override
  String trackingPaymentRefundedNote(String amount) {
    return '$amount a été remboursé.';
  }

  @override
  String get helpWhatsApp => 'WhatsApp';

  @override
  String get helpWhatsAppSubtitle => 'Discutez avec nous';

  @override
  String helpOrderContextTitle(String number) {
    return 'Aide pour la commande $number';
  }

  @override
  String get helpOrderContextBody =>
      'Contactez-nous ci-dessous et nous saurons de quelle commande il s\'agit.';

  @override
  String helpOrderMessage(String number) {
    return 'Bonjour, j\'ai besoin d\'aide pour la commande $number.';
  }

  @override
  String helpOrderSubject(String number) {
    return 'Commande $number';
  }

  @override
  String get helpPoliciesTitle => 'Politiques';

  @override
  String get helpRefundPolicy => 'Politique de remboursement';

  @override
  String get helpCookiePolicy => 'Politique relative aux cookies';

  @override
  String get chatConsultationTag => 'Consultation médicale';

  @override
  String get chatLoadEarlier => 'Charger les messages précédents';

  @override
  String get notificationsRefreshFailed =>
      'Impossible d\'actualiser. Affichage des données précédentes.';

  @override
  String get accountDeleteTitle => 'Supprimer le compte';

  @override
  String accountDeleteIntro(int days) {
    return 'Votre compte est supprimé $days jours après votre confirmation. D\'ici là, vous pouvez vous connecter et annuler.';
  }

  @override
  String get accountDeleteIntroNow =>
      'Votre compte est supprimé peu après votre confirmation.';

  @override
  String get accountDeleteWhatGoes => 'Ce que nous supprimons';

  @override
  String get accountDeleteWhatStays => 'Ce que nous conservons';

  @override
  String get accountDeleteBlockedTitle => 'Terminez d\'abord ceci';

  @override
  String accountDeleteWalletWarning(String amount) {
    return 'Votre portefeuille contient encore $amount. Supprimer votre compte vous en fait perdre le bénéfice, et il ne pourra plus être remboursé par la suite.';
  }

  @override
  String get accountDeleteWalletConsent =>
      'Je comprends que je perds le solde de mon portefeuille';

  @override
  String get accountDeleteReasonLabel =>
      'Pourquoi nous quittez-vous ? (facultatif)';

  @override
  String accountDeleteTypeToConfirm(String word) {
    return 'Tapez $word pour confirmer';
  }

  @override
  String get accountDeleteConfirmWord => 'SUPPRIMER';

  @override
  String get accountDeleteButton => 'Supprimer mon compte';

  @override
  String get accountDeleteCodeTitle => 'Confirmez que c\'est bien vous';

  @override
  String accountDeleteCodeBody(String phone) {
    return 'Saisissez le code à 6 chiffres que nous avons envoyé au $phone.';
  }

  @override
  String get accountDeleteCodeButton => 'Confirmer et supprimer';

  @override
  String get accountDeletePendingTitle => 'Suppression programmée';

  @override
  String accountDeletePendingBody(String date) {
    return 'Votre compte sera supprimé le $date. Vous pouvez encore changer d\'avis d\'ici là.';
  }

  @override
  String get accountDeleteCancelButton => 'Annuler la suppression';

  @override
  String get accountDeleteCancelled =>
      'Suppression annulée. Votre compte reste actif.';

  @override
  String accountDeleteScheduledToast(String date) {
    return 'Votre compte sera supprimé le $date. Connectez-vous avant cette date pour annuler.';
  }

  @override
  String get accountDeleteReauthNeeded =>
      'Confirmez que c\'est bien vous en vous reconnectant.';

  @override
  String get accountDeletePromptTitle =>
      'Votre compte est programmé pour suppression';

  @override
  String accountDeletePromptBody(String date) {
    return 'Il sera supprimé le $date. Voulez-vous le conserver ?';
  }

  @override
  String get accountDeleteKeepButton => 'Conserver mon compte';

  @override
  String get accountDeleteContinueButton => 'Poursuivre la suppression';

  @override
  String get settingsSectionAccount => 'Compte';

  @override
  String get settingsDeleteAccount => 'Supprimer le compte';

  @override
  String get settingsSignInMethods => 'Méthodes de connexion';

  @override
  String get authLinkPhoneInUse =>
      'Ce numéro de téléphone appartient à un compte qui se connecte autrement. Connectez-vous avec Google ou Apple, puis ajoutez le numéro dans Paramètres → Méthodes de connexion.';

  @override
  String get authLinkEmailInUse =>
      'Cet e-mail appartient à un compte qui se connecte autrement. Connectez-vous d\'abord de cette façon (par exemple avec votre numéro de téléphone), puis ajoutez Google ou Apple dans Paramètres → Méthodes de connexion.';

  @override
  String get authLinkConflict =>
      'Cette méthode de connexion appartient déjà à un autre compte comportant des commandes ou de l\'argent. Contactez l\'assistance pour fusionner les deux comptes.';

  @override
  String get authLinkAlreadyLinked =>
      'Cette méthode de connexion est déjà associée à votre compte.';

  @override
  String get signInMethodsTitle => 'Méthodes de connexion';

  @override
  String get signInMethodsIntro =>
      'Ajoutez un autre moyen de vous connecter à ce même compte, pour ne jamais vous retrouver avec deux comptes.';

  @override
  String get signInMethodPhone => 'Numéro de téléphone';

  @override
  String get signInMethodGoogle => 'Google';

  @override
  String get signInMethodApple => 'Apple';

  @override
  String get signInMethodLinked => 'Associé';

  @override
  String get signInMethodAdd => 'Ajouter';

  @override
  String get signInMethodAdded => 'Méthode de connexion ajoutée.';

  @override
  String get signInMethodPhoneHint =>
      'Numéro de téléphone avec l\'indicatif du pays, ex. +92 300 1234567';

  @override
  String get signInMethodSendCode => 'Envoyer le code';

  @override
  String get signInMethodVerify => 'Vérifier';

  @override
  String get pushPrimerTitle => 'Sachez où en est votre commande';

  @override
  String get pushPrimerBody =>
      'Activez les notifications pour savoir quand votre commande est confirmée, en route et livrée.';

  @override
  String get pushPrimerAllow => 'Activer les notifications';

  @override
  String get pushPrimerLater => 'Plus tard';

  @override
  String get routeNotFoundBody =>
      'Le lien est peut-être obsolète. Retournez à l\'accueil pour continuer vos achats.';

  @override
  String get routeNotFoundHome => 'Aller à l\'accueil';

  @override
  String cartItemOutOfStock(String title) {
    return '$title est actuellement en rupture de stock.';
  }

  @override
  String get catalogAll => 'Tous';

  @override
  String get foodMenuSearchHint => 'Rechercher dans ce menu';

  @override
  String get foodMenuLoadFailed => 'Nous n\'avons pas pu charger le menu.';

  @override
  String foodMenuNoResults(String query) {
    return 'Aucun plat ne correspond à « $query »';
  }

  @override
  String get foodSoldOut => 'Épuisé';

  @override
  String get storeSearchHint => 'Rechercher dans ce magasin';

  @override
  String storeSearchNoResults(String query) {
    return 'Aucun produit ne correspond à « $query »';
  }

  @override
  String get promoEnded => 'Cette offre est terminée';

  @override
  String promoStartsIn(String time) {
    return 'Commence dans $time';
  }

  @override
  String promoEndsIn(String time) {
    return 'Se termine dans $time';
  }

  @override
  String get cartIssueUnavailable =>
      'N\'est plus disponible — retirez-le pour passer la commande';

  @override
  String get cartIssueOutOfStock =>
      'Rupture de stock — retirez-le pour passer la commande';

  @override
  String get cartIssueOptionUnavailable =>
      'Un choix que vous avez sélectionné n\'est plus disponible';

  @override
  String cartIssueOnlyLeft(int count) {
    return 'Il n\'en reste que $count — réduisez la quantité';
  }

  @override
  String cartIssuePriceChanged(String price) {
    return 'Prix mis à jour (était $price)';
  }

  @override
  String get cartFixItemsToCheckout =>
      'Corrigez les articles indiqués ci-dessus pour passer la commande';

  @override
  String ordersReorderSomeUnavailable(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count articles ne sont plus disponibles et ont été exclus',
      one: '1 article n\'est plus disponible et a été exclu',
    );
    return '$_temp0';
  }

  @override
  String get snapTooManyRequests =>
      'Trop de recherches d\'affilée. Attendez une minute puis réessayez.';

  @override
  String get snapUnavailableTitle =>
      'La recherche par photo n\'est pas disponible';

  @override
  String get snapUnavailableBody => 'Saisissez plutôt ce que vous cherchez.';

  @override
  String get snapSearchByName => 'Rechercher par nom';

  @override
  String get foodSearchDishes => 'Plats';

  @override
  String engCouponCopied(String code) {
    return 'Code $code copié — il sera renseigné lors de votre prochain paiement';
  }

  @override
  String get engCouponEnded => 'Terminé';

  @override
  String get engCouponExpired => 'Expiré';

  @override
  String engCouponExpires(String date) {
    return 'Valable jusqu\'au $date';
  }

  @override
  String engCouponMaxDiscount(String amount) {
    return 'Jusqu\'à $amount de réduction';
  }

  @override
  String engCouponMinSpend(String amount) {
    return 'Commande min. $amount';
  }

  @override
  String get engCouponReferral => 'Récompense de parrainage';

  @override
  String get engCouponUse => 'Utiliser';

  @override
  String get engCouponUsed => 'Utilisé';

  @override
  String get engCouponsEmptyBody =>
      'Les coupons que vous gagnez en invitant des amis, ou que nous vous envoyons, apparaissent ici.';

  @override
  String get engCouponsEmptyTitle => 'Aucun coupon pour l\'instant';

  @override
  String get engCouponsTitle => 'Mes coupons';

  @override
  String get engFavouriteAdd => 'Ajouter aux favoris';

  @override
  String get engFavouriteFailed =>
      'Impossible de mettre à jour vos favoris. Veuillez réessayer.';

  @override
  String get engFavouriteRemove => 'Retirer des favoris';

  @override
  String get engFavouriteSignIn =>
      'Connectez-vous pour enregistrer des favoris';

  @override
  String get engFavourites => 'Favoris';

  @override
  String get engFavouritesEmptyItemsBody =>
      'Touchez le cœur sur un produit pour le retrouver ici plus tard.';

  @override
  String get engFavouritesEmptyItemsTitle =>
      'Aucun article enregistré pour l\'instant';

  @override
  String get engFavouritesEmptyStoresBody =>
      'Touchez le cœur sur un magasin ou un restaurant pour le garder à portée de main.';

  @override
  String get engFavouritesEmptyStoresTitle =>
      'Aucun magasin enregistré pour l\'instant';

  @override
  String get engFavouritesItems => 'Articles';

  @override
  String get engFavouritesStores => 'Magasins';

  @override
  String get engPromoSaveFailed =>
      'Impossible d\'enregistrer votre préférence de promotions. Veuillez réessayer.';

  @override
  String engPromotionShareText(String name, String url) {
    return 'Découvrez cette offre : $name\n$url';
  }

  @override
  String get engReferralApplied =>
      'Code appliqué ! Votre récompense arrive après la livraison de votre première commande.';

  @override
  String get engReferralCodeHint => 'Code de parrainage d\'un ami';

  @override
  String get engReferralEarned => 'Gagné';

  @override
  String get engReferralFieldLabel => 'Code de parrainage (facultatif)';

  @override
  String get engReferralHaveCode => 'Vous avez le code d\'un ami ?';

  @override
  String engReferralHeadlineReward(String reward) {
    return 'Gagnez $reward pour chaque ami dont la première commande est livrée.';
  }

  @override
  String get engReferralInvited => 'Amis inscrits';

  @override
  String engReferralMinOrder(String amount) {
    return 'Leur première commande doit être d\'au moins $amount.';
  }

  @override
  String get engReferralNothing => 'rien';

  @override
  String get engReferralPaused =>
      'Les récompenses de parrainage sont actuellement suspendues.';

  @override
  String get engReferralRedeemedClosed =>
      'Le code de parrainage saisi ne permet pas de gagner de récompense.';

  @override
  String get engReferralRedeemedPending =>
      'Vous avez saisi le code d\'un ami — votre récompense arrive après la livraison de votre première commande.';

  @override
  String get engReferralRedeemedRewarded =>
      'Vous avez reçu votre récompense de parrainage. Merci de nous avoir rejoints !';

  @override
  String get engReferralRewarded => 'Récompensé';

  @override
  String engReferralShareWithLink(String app, String code, String url) {
    return 'Rejoins-moi sur $app ! Utilise mon code $code lors de ton inscription : $url';
  }

  @override
  String engReferralShareWithReward(
      String app, String code, String reward, String url) {
    return 'Rejoins-moi sur $app et obtiens $reward ! Utilise mon code $code lors de ton inscription : $url';
  }

  @override
  String get engReferralStep3NoRewards =>
      'Les récompenses de parrainage en cours dans votre région sont ajoutées dès que la première commande est livrée.';

  @override
  String engReferralStep3Rewards(String referrer, String referred) {
    return 'Quand leur première commande est livrée et payée, vous recevez $referrer et eux reçoivent $referred.';
  }

  @override
  String get engReportBody =>
      'Dites-nous ce qui ne va pas. Notre équipe examine chaque signalement.';

  @override
  String get engReportFake => 'Faux ou trompeur';

  @override
  String get engReportIrrelevant => 'Ne concerne pas ce produit ou ce magasin';

  @override
  String get engReportNoteHint => 'Ajouter des détails (facultatif)';

  @override
  String get engReportOffensive => 'Offensant ou abusif';

  @override
  String get engReportOther => 'Autre chose';

  @override
  String get engReportPersonalInfo => 'Partage des informations personnelles';

  @override
  String get engReportSend => 'Envoyer le signalement';

  @override
  String get engReportSignIn => 'Connectez-vous pour signaler un avis';

  @override
  String get engReportSpam => 'Spam ou publicité';

  @override
  String get engReportThanks => 'Merci — notre équipe va y jeter un œil.';

  @override
  String get engReportTitle => 'Signaler l\'avis';

  @override
  String get engReviewAnonymous => 'Client';

  @override
  String engReviewCount(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count avis',
      one: '1 avis',
      zero: 'Aucun avis',
    );
    return '$_temp0';
  }

  @override
  String get engReviewMore => 'Plus';

  @override
  String engReviewPhoto(int index, int count) {
    return 'Photo $index sur $count';
  }

  @override
  String get engReviewReport => 'Signaler';

  @override
  String get engReviewReported => 'Signalé';

  @override
  String get engReviewSellerReply => 'Réponse du magasin';

  @override
  String get engReviewSortHighest => 'Les mieux notés';

  @override
  String get engReviewSortLowest => 'Les moins bien notés';

  @override
  String get engReviewSortNewest => 'Les plus récents';

  @override
  String get engReviewSortPhotos => 'Avec photos';

  @override
  String engReviewStarsFilter(int stars) {
    return '$stars étoiles';
  }

  @override
  String engReviewStarsShare(int stars, int count) {
    return '$stars étoiles : $count';
  }

  @override
  String get engReviewsEmpty => 'Aucun avis pour l\'instant';

  @override
  String get engReviewsNoneMatch => 'Aucun avis ne correspond à ce filtre.';

  @override
  String engReviewsSeeAll(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'Voir les $count avis',
      one: 'Voir 1 avis',
    );
    return '$_temp0';
  }

  @override
  String get engReviewsTitle => 'Notes et avis';

  @override
  String get consultCancelBooking => 'Annuler la réservation';

  @override
  String get consultDoctorNotes => 'Notes du médecin';

  @override
  String get consultListEmptyBody =>
      'Réservez un chat avec un médecin vérifié et il apparaîtra ici.';

  @override
  String get consultListEmptyTitle => 'Aucune consultation pour l\'instant';

  @override
  String get consultListLoadError =>
      'Impossible de charger vos consultations. Vérifiez votre connexion et réessayez.';

  @override
  String get consultListTitle => 'Mes consultations';

  @override
  String get consultOpenChat => 'Ouvrir le chat';

  @override
  String consultPayNow(String fee) {
    return 'Payer maintenant · $fee';
  }

  @override
  String get consultPaymentProcessing =>
      'Votre paiement est encore en cours de traitement. Votre consultation s\'ouvre dès qu\'il est confirmé.';

  @override
  String get consultStatusCancelled => 'Annulée';

  @override
  String get consultStatusCompleted => 'Terminée';

  @override
  String get consultStatusInProgress => 'En cours';

  @override
  String get consultStatusPaid => 'Payée';

  @override
  String get consultStatusPending => 'Paiement en attente';

  @override
  String doctorNoResults(String query) {
    return 'Aucun médecin ne correspond à « $query ».';
  }

  @override
  String get doctorSearchHint => 'Rechercher des médecins ou des spécialités';

  @override
  String get labAwaitingPayment => 'Paiement en attente';

  @override
  String get labBookingDetailTitle => 'Réservation d\'analyse';

  @override
  String get labBookingsEmptyBody =>
      'Réservez une analyse et un préleveur viendra prendre l\'échantillon à domicile.';

  @override
  String get labBookingsEmptyTitle =>
      'Aucune réservation d\'analyse pour l\'instant';

  @override
  String get labBookingsLoadError =>
      'Impossible de charger vos réservations d\'analyses. Vérifiez votre connexion et réessayez.';

  @override
  String get labBookingsTitle => 'Mes réservations d\'analyses';

  @override
  String get labCancelBooking => 'Annuler la réservation';

  @override
  String get labCancelConfirm =>
      'Annuler cette réservation ? Tout paiement sera remboursé.';

  @override
  String get labCancelReason => 'Motif';

  @override
  String get labCancelled => 'Réservation annulée.';

  @override
  String get labChangeCutoff =>
      'Les réservations peuvent être modifiées ou annulées jusqu\'à 2 heures avant la visite.';

  @override
  String get labInstructions => 'Instructions';

  @override
  String get labInstructionsHint => 'ex. Code du portail, à jeun depuis 20 h';

  @override
  String get labInstructionsLabel => 'Instructions pour la visite (facultatif)';

  @override
  String get labNoSlots =>
      'Aucun créneau de prélèvement n\'est disponible dans les prochains jours.';

  @override
  String get labPaid => 'Paiement confirmé. Votre réservation est validée.';

  @override
  String labPayWith(String method) {
    return 'Payer avec $method';
  }

  @override
  String get labReschedule => 'Changer l\'heure';

  @override
  String labRescheduled(String slot) {
    return 'Réservation déplacée au $slot.';
  }

  @override
  String get labSlotFull => 'Complet';

  @override
  String get labSlotsLoadError =>
      'Impossible de charger les créneaux disponibles.';

  @override
  String get labTests => 'Analyses';

  @override
  String labTimezoneNote(String zone) {
    return 'Les horaires sont ceux du laboratoire ($zone).';
  }

  @override
  String get payCheckAgain => 'Vérifier à nouveau';

  @override
  String get payCheckFailed =>
      'Impossible de vérifier le paiement. Veuillez réessayer.';

  @override
  String get payCheckLater => 'Je vérifierai plus tard';

  @override
  String get payProcessingBody =>
      'Le prestataire de paiement ne l\'a pas encore confirmé. Ne payez pas à nouveau — nous mettrons à jour dès que ce sera confirmé.';

  @override
  String get payProcessingTitle => 'Paiement en cours de traitement';

  @override
  String get rxActionFailed => 'Une erreur est survenue. Veuillez réessayer.';

  @override
  String get rxAnyNearbyBody =>
      'La première pharmacie à proximité qui l\'examine envoie le devis.';

  @override
  String get rxAnyNearbyPharmacy => 'N\'importe quelle pharmacie à proximité';

  @override
  String get rxAwaitingQuote => 'La pharmacie prépare votre devis.';

  @override
  String get rxCheckoutAdd => 'Ajouter';

  @override
  String get rxCheckoutAddPhotos =>
      'Ou ajoutez des photos d\'une nouvelle ordonnance';

  @override
  String get rxCheckoutNeeded =>
      'Certains articles nécessitent une ordonnance. Touchez pour en joindre une.';

  @override
  String get rxCheckoutNeededBody =>
      'Choisissez une ordonnance déjà téléversée ou ajoutez des photos. La pharmacie la vérifie avant de préparer votre commande.';

  @override
  String get rxCheckoutPickerEmpty =>
      'Aucune ordonnance utilisable pour l\'instant — ajoutez des photos ci-dessous.';

  @override
  String get rxCheckoutPickerTitle => 'Joindre une ordonnance';

  @override
  String rxCheckoutSelected(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count ordonnances jointes',
      one: '1 ordonnance jointe',
    );
    return '$_temp0';
  }

  @override
  String get rxCheckoutUploadFailed =>
      'Impossible de téléverser les photos de votre ordonnance. Veuillez réessayer.';

  @override
  String get rxHow3BodyQuote =>
      'La pharmacie envoie un devis à partir de ses rayons — vous payez comme pour toute commande.';

  @override
  String get rxHow3Title => 'Examiner le devis';

  @override
  String get rxLinkedOrders => 'Commandes';

  @override
  String get rxNotesHint => 'ex. J\'ai besoin d\'une réserve d\'un mois';

  @override
  String get rxNotesLabel => 'Note pour le pharmacien (facultatif)';

  @override
  String get rxOpenPage => 'Ouvrir la page de l\'ordonnance';

  @override
  String get rxPickerAwaitingReview => 'Examen en attente';

  @override
  String get rxQuoteAccepted => 'Vous avez commandé à partir de ce devis.';

  @override
  String get rxQuoteCheckout => 'Examiner et payer';

  @override
  String get rxQuoteCheckoutTitle => 'Payer le devis';

  @override
  String get rxQuoteDecline => 'Refuser le devis';

  @override
  String get rxQuoteDeclineConfirm =>
      'Refuser ce devis ? Vous pouvez toujours utiliser l\'ordonnance pour d\'autres commandes.';

  @override
  String get rxQuoteDeclined => 'Devis refusé.';

  @override
  String get rxQuoteExpired => 'Ce devis a expiré.';

  @override
  String get rxQuoteFeesNote =>
      'La livraison et les frais sont ajoutés au paiement.';

  @override
  String rxQuoteFrom(String pharmacy) {
    return 'Devis de $pharmacy';
  }

  @override
  String rxQuoteInsteadOf(String name) {
    return 'Au lieu de $name';
  }

  @override
  String get rxQuoteItemsSubtotal => 'Sous-total des articles';

  @override
  String get rxQuoteNotOpen => 'Ce devis n\'est plus ouvert.';

  @override
  String get rxQuoteUnavailable => 'Non disponible';

  @override
  String rxQuoteUnavailableCount(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count articles ne sont pas disponibles',
      one: '1 article n\'est pas disponible',
    );
    return '$_temp0';
  }

  @override
  String rxQuoteValidUntil(String date) {
    return 'Ouvert jusqu\'au $date';
  }

  @override
  String get rxRejectedBody =>
      'Le pharmacien n\'a pas pu accepter cette ordonnance.';

  @override
  String get rxSendTo => 'Envoyer à';

  @override
  String get rxStatusApprovedReusable => 'Approuvée';

  @override
  String get rxStatusPendingReview => 'Examen en attente';

  @override
  String get rxStepApproved => 'Approuvée';

  @override
  String rxStepApprovedUntil(String date) {
    return 'Utilisez-la pour des commandes jusqu\'au $date.';
  }

  @override
  String get rxStepQuoteReady => 'Devis prêt';

  @override
  String get rxStepQuoteReadyBody =>
      'Examinez le devis de la pharmacie et payez.';

  @override
  String get rxStepReview => 'Examen du pharmacien';

  @override
  String get rxStepUploaded => 'Téléversée';

  @override
  String get rxStepUploadedBody => 'Nous avons bien reçu votre ordonnance.';

  @override
  String get rxUploadAgain => 'Téléverser à nouveau';

  @override
  String get rxUsableForOrders =>
      'Vous pouvez l\'utiliser pour vos prochaines commandes en pharmacie';

  @override
  String get rxUsedUp =>
      'Elle a été utilisée pour le nombre maximal de commandes autorisé';

  @override
  String rxUsesLeft(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count commandes restantes',
      one: '1 commande restante',
      zero: 'Aucune commande restante',
    );
    return '$_temp0';
  }

  @override
  String rxValidUntil(String date) {
    return 'Valable jusqu\'au $date';
  }

  @override
  String get rxYourFiles => 'Votre ordonnance';

  @override
  String get trackingRiderAtDoor => 'Votre livreur est à la porte';

  @override
  String get trackingRiderAtDoorBody =>
      'Veuillez le rencontrer pour récupérer votre commande.';

  @override
  String get trackingDeliveryFailed =>
      'La livraison n\'a pas pu être effectuée';

  @override
  String get trackingReturningBody =>
      'Votre livreur n\'a pas pu remettre la commande. Elle retourne au magasin — nous vous tiendrons informé.';

  @override
  String trackingReturningReason(String reason) {
    return '$reason. La commande retourne au magasin — nous vous tiendrons informé.';
  }

  @override
  String get trackingReturnedTitle => 'Retournée au magasin';

  @override
  String get trackingReturnedBody =>
      'La commande n\'a pas pu être livrée et est retournée au magasin. Tout paiement est remboursé selon notre politique de remboursement.';

  @override
  String trackingReturnedReason(String reason) {
    return '$reason. La commande est retournée au magasin. Tout paiement est remboursé selon notre politique de remboursement.';
  }

  @override
  String get trackingRxChecking => 'La pharmacie vérifie votre ordonnance';

  @override
  String get trackingRxCheckingBody =>
      'Elle confirmera votre commande dès que l\'ordonnance sera approuvée.';

  @override
  String get trackingRxRejected => 'Ordonnance non acceptée';

  @override
  String get trackingRxRejectedBody =>
      'La pharmacie n\'a pas pu accepter l\'ordonnance pour cette commande.';

  @override
  String get ordersDeliveryFailed =>
      'Échec de la livraison · retour au magasin';

  @override
  String get parcelMyParcels => 'Mes colis';

  @override
  String get parcelHistoryTitle => 'Mes colis';

  @override
  String get parcelHistoryEmptyTitle => 'Aucun colis pour l\'instant';

  @override
  String get parcelHistoryEmptyBody =>
      'Envoyez quelque chose à travers la ville et suivez-le ici.';

  @override
  String get parcelHistoryLoadFailed =>
      'Nous n\'avons pas pu charger vos colis.';

  @override
  String get parcelPayment => 'Paiement';

  @override
  String get parcelPayCashPickup => 'Espèces au retrait';

  @override
  String get parcelPayCashPickupHint =>
      'Vous payez le coursier lors de la collecte';

  @override
  String get parcelPayCashDropoff => 'Paiement à la livraison';

  @override
  String get parcelPayCashDropoffHint =>
      'Le destinataire paie le coursier à la porte';

  @override
  String get parcelPayWallet => 'Portefeuille';

  @override
  String get parcelPayWalletHint =>
      'Payé maintenant depuis le solde de votre portefeuille';

  @override
  String get parcelPayCard => 'Carte';

  @override
  String get parcelPayCardHint =>
      'Payez maintenant — nous trouvons un coursier dès que c\'est payé';

  @override
  String get parcelReceiver => 'Destinataire';

  @override
  String get parcelReceiverAdd =>
      'Ajoutez le nom et le téléphone du destinataire';

  @override
  String get parcelReceiverName => 'Nom du destinataire';

  @override
  String get parcelReceiverPhone => 'Téléphone du destinataire';

  @override
  String get parcelReceiverPhoneRequired =>
      'Ajoutez le téléphone du destinataire — il paie le coursier';

  @override
  String get parcelReceiverSave => 'Enregistrer';

  @override
  String get parcelStatusAwaitingPayment => 'En attente de votre paiement';

  @override
  String get parcelAwaitingPaymentBody =>
      'Payez pour envoyer votre colis ; nous trouvons un coursier dès que c\'est payé.';

  @override
  String get parcelPayNow => 'Payer maintenant';

  @override
  String get parcelPaymentFailed =>
      'Le paiement n\'a pas abouti. Réessayez ou choisissez un autre moyen de paiement.';

  @override
  String get parcelStatusReturned =>
      'Votre colis a été retourné à l\'adresse de retrait';

  @override
  String get parcelReturningTitle => 'Votre colis revient';

  @override
  String get parcelReturningBody =>
      'Le coursier n\'a pas pu le livrer et le ramène à l\'adresse de retrait.';

  @override
  String parcelFailedReason(String reason) {
    return 'Échec de la livraison : $reason';
  }

  @override
  String get parcelCourierAtDoor => 'Le coursier est au point de dépose';

  @override
  String get parcelCancel => 'Annuler la demande';

  @override
  String get parcelCancelConfirmTitle => 'Annuler ce colis ?';

  @override
  String get parcelCancelConfirmBody =>
      'Le coursier ne le collectera pas. Tout montant payé est remboursé.';

  @override
  String get parcelCancelKeep => 'Le conserver';

  @override
  String get parcelCancelled => 'Demande de colis annulée.';

  @override
  String get parcelCancelFailed =>
      'Nous n\'avons pas pu annuler la demande. Réessayez.';

  @override
  String get parcelCallCourier => 'Appeler le coursier';

  @override
  String get parcelStepRequested => 'Demandé';

  @override
  String get parcelStepAssigned => 'Coursier assigné';

  @override
  String get parcelStepPickedUp => 'Récupéré';

  @override
  String get parcelStepDelivered => 'Livré';

  @override
  String parcelRefunded(String amount) {
    return '$amount a été remboursé.';
  }

  @override
  String get parcelGetHelp => 'Obtenir de l\'aide';

  @override
  String get supportTicketsTitle => 'Mes demandes d\'assistance';

  @override
  String get supportNewTicket => 'Nouvelle demande';

  @override
  String get supportTicketsEmptyTitle =>
      'Aucune demande d\'assistance pour l\'instant';

  @override
  String get supportTicketsEmptyBody =>
      'Posez-nous une question sur une commande, un colis, un paiement ou votre compte — nous répondons ici même.';

  @override
  String get supportLoadFailed =>
      'Nous n\'avons pas pu charger cette page. Vérifiez votre connexion et réessayez.';

  @override
  String get supportNewTitle => 'Contacter l\'assistance';

  @override
  String get supportWhatAbout => 'De quoi s\'agit-il ?';

  @override
  String get supportMessageLabel => 'Décrivez le problème';

  @override
  String get supportMessageHint =>
      'Dites-nous ce qui s\'est passé. Les photos aident.';

  @override
  String get supportAddPhoto => 'Ajouter une photo';

  @override
  String get supportRemovePhoto => 'Retirer la photo';

  @override
  String get supportSend => 'Envoyer';

  @override
  String get supportSendRequest => 'Envoyer la demande';

  @override
  String get supportMessageTooShort =>
      'Veuillez écrire un peu plus pour que nous puissions vous aider.';

  @override
  String get supportChooseCategory => 'Choisissez le sujet de votre demande.';

  @override
  String get supportPhotoFailed =>
      'Nous n\'avons pas pu téléverser une photo. Retirez-la ou réessayez.';

  @override
  String get supportSendFailed =>
      'Nous n\'avons pas pu envoyer cela. Réessayez.';

  @override
  String supportAboutOrder(String number) {
    return 'À propos de la commande $number';
  }

  @override
  String supportAboutParcel(String number) {
    return 'À propos du colis $number';
  }

  @override
  String get supportReplyHint => 'Écrire une réponse…';

  @override
  String get supportClose => 'Fermer';

  @override
  String get supportReopen => 'Rouvrir';

  @override
  String get supportClosedNote =>
      'Cette demande est fermée. Rouvrez-la si vous avez encore besoin d\'aide.';

  @override
  String get supportCloseConfirm =>
      'Fermer cette demande ? Vous pouvez la rouvrir plus tard si vous avez encore besoin d\'aide.';

  @override
  String get supportYou => 'Vous';

  @override
  String get supportAgent => 'Assistance';

  @override
  String get supportStatusOpen => 'En attente de l\'assistance';

  @override
  String get supportStatusPending => 'L\'assistance a répondu';

  @override
  String get supportStatusResolved => 'Résolu';

  @override
  String get supportStatusClosed => 'Fermé';

  @override
  String supportMaxPhotos(int count) {
    return 'Vous pouvez ajouter jusqu\'à $count photos.';
  }

  @override
  String get helpWriteToUs => 'Écrivez-nous';

  @override
  String get helpWriteToUsBody =>
      'Envoyez une demande avec des photos ; nous répondons dans l\'application.';

  @override
  String get helpMyTickets => 'Mes demandes d\'assistance';

  @override
  String get helpMyTicketsBody => 'Vos demandes et nos réponses';

  @override
  String helpUnreadReplies(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count nouvelles réponses de l\'assistance',
      one: '1 nouvelle réponse de l\'assistance',
    );
    return '$_temp0';
  }

  @override
  String checkoutTaxIncluded(String tax) {
    return '$tax inclus(e)';
  }

  @override
  String get navOrders => 'Commandes';

  @override
  String get errorRequestTimeout =>
      'Cela prend trop de temps. Vérifiez votre connexion et réessayez.';

  @override
  String get errorWriteTimeout =>
      'Le serveur n\'a pas répondu à temps. Vérifiez votre connexion. Si vous étiez en train de passer une commande ou de payer, consultez Mes commandes avant de réessayer.';

  @override
  String paymentWalletConverted(String amount) {
    return '≈ $amount depuis votre portefeuille';
  }

  @override
  String get paymentWalletOtherCurrency =>
      'Votre portefeuille est dans une autre devise et ne peut pas payer cette commande.';

  @override
  String get checkoutRiderNoteTitle => 'Note pour le livreur';

  @override
  String get checkoutRiderNoteHint =>
      'Code du portail, point de repère, où le laisser (facultatif)';

  @override
  String get paymentApplePay => 'Apple Pay';

  @override
  String get paymentGooglePay => 'Google Pay';

  @override
  String paymentPaidFromWallet(String amount) {
    return 'Payé depuis le portefeuille : $amount';
  }

  @override
  String paymentPaidFromWalletConverted(
      String amount, String total, String rate) {
    return 'Payé depuis le portefeuille : $amount (≈ $total au taux $rate)';
  }

  @override
  String walletConvertedFrom(String amount) {
    return '$amount converti';
  }

  @override
  String get patientEditTitle => 'Modifier le membre de la famille';

  @override
  String get patientSave => 'Enregistrer';

  @override
  String get patientRemove => 'Retirer de la famille';

  @override
  String get patientSaveFailed =>
      'Impossible d\'enregistrer cette modification. Veuillez réessayer.';

  @override
  String rxCheckoutLimits(int prescriptions, int files) {
    return 'Jusqu\'à $prescriptions ordonnances et $files photos ou fichiers par commande.';
  }

  @override
  String labPackageTestCount(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count analyses',
      one: '1 analyse',
    );
    return '$_temp0';
  }

  @override
  String labPackageSave(String amount) {
    return 'Économisez $amount';
  }

  @override
  String labPackageSeparately(String amount) {
    return '$amount si réservé séparément';
  }

  @override
  String labPackageOverlap(String package) {
    return 'Cette formule partage des analyses avec $package. Retirez-la d\'abord.';
  }

  @override
  String labIncludedIn(String package) {
    return 'Inclus dans $package';
  }

  @override
  String get labIncludedTests => 'Analyses incluses';

  @override
  String get settingsPushBlockedBySystem =>
      'Désactivées dans les réglages de votre téléphone. Appuyez pour les ouvrir.';

  @override
  String get cardOfficialBadge => 'Officiel';

  @override
  String cardOnlyLeft(int count) {
    return 'Plus que $count';
  }

  @override
  String get foodBestsellers => 'Meilleures ventes';

  @override
  String get foodMenuIndexTitle => 'Menu';

  @override
  String get foodMenuIndexOpen => 'Parcourir les sections du menu';

  @override
  String get guestSignInTitle => 'Connectez-vous pour profiter de tout';

  @override
  String get guestSignInBody =>
      'Suivez vos commandes, enregistrez adresses et favoris, et utilisez votre portefeuille.';

  @override
  String get guestSignInButton => 'Se connecter ou s\'inscrire';

  @override
  String get guestOrdersTitle => 'Vos commandes apparaîtront ici';

  @override
  String get guestOrdersBody =>
      'Connectez-vous pour commander, suivre vos commandes en direct et recommander en un geste.';

  @override
  String get guestHaveAccount => 'Se connecter';

  @override
  String get checkoutInstructionsTitle => 'Instructions de livraison';

  @override
  String get checkoutInstructionLeaveAtDoor => 'Laisser devant ma porte';

  @override
  String get checkoutInstructionNoDoorbell => 'Ne pas sonner';

  @override
  String get checkoutInstructionCallOnArrival => 'Appeler à l\'arrivée';

  @override
  String get checkoutInstructionLeaveWithSecurity => 'Laisser à la sécurité';

  @override
  String get checkoutSummaryTitle => 'Récapitulatif du paiement';

  @override
  String checkoutYouSave(String amount) {
    return 'Vous économisez $amount sur cette commande';
  }

  @override
  String checkoutSavedTab(String amount) {
    return '$amount économisés !';
  }

  @override
  String get ordersRatePrompt => 'Quelle note lui donnez-vous ?';

  @override
  String ordersRateStars(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'Noter $count étoiles',
      one: 'Noter 1 étoile',
    );
    return '$_temp0';
  }

  @override
  String get trackingRateHero => 'Comment s\'est passée votre commande ?';

  @override
  String get trackingCopyNumber => 'Copier le numéro de commande';

  @override
  String get foodMinOrder => 'Commande min.';

  @override
  String foodAddMoreToOrder(String amount) {
    return 'Ajoutez encore $amount pour commander';
  }

  @override
  String get cartViewBasket => 'Voir le panier';

  @override
  String cartBelowMinimum(String amount, String store) {
    return 'Ajoutez encore $amount pour atteindre la commande minimum de $store';
  }

  @override
  String get storeSortTitle => 'Trier';

  @override
  String get storeSortRecommended => 'Recommandé';

  @override
  String get storeSortRating => 'Les mieux notés';

  @override
  String get storeSortEta => 'Livraison la plus rapide';

  @override
  String get storeSortDistance => 'Les plus proches';

  @override
  String get storeSortNewest => 'Les plus récents';

  @override
  String get storeSortPopular => 'Les plus populaires';

  @override
  String get storeCuisines => 'Cuisines';

  @override
  String get storeListView => 'Vue liste';

  @override
  String get storeGridView => 'Vue grille';

  @override
  String get productShowMore => 'plus';

  @override
  String get productOffersTitle => 'Offres';

  @override
  String productOfferCode(String code) {
    return 'Code : $code';
  }

  @override
  String get productDeliveryTitle => 'Livraison';

  @override
  String productArrivesIn(String eta) {
    return 'Arrive en $eta';
  }

  @override
  String productArrivesInFrom(String eta, String store) {
    return 'Arrive en $eta depuis $store';
  }

  @override
  String productOrderWithin(int minutes) {
    return 'Commandez d\'ici $minutes min — la boutique ferme bientôt';
  }

  @override
  String get searchFilterSearchHint => 'Rechercher dans les filtres';

  @override
  String get searchFilterNoMatch => 'Aucun filtre ne correspond';

  @override
  String get searchRating => 'Note';

  @override
  String searchRatingAtLeast(String rating) {
    return '$rating+';
  }

  @override
  String get searchDealsDelivery => 'Offres et livraison';

  @override
  String get searchOnSale => 'En promotion';

  @override
  String get searchCategory => 'Catégorie';

  @override
  String get searchStore => 'Boutique';

  @override
  String get searchSortPriceLow => 'Prix croissant';

  @override
  String get searchSortPriceHigh => 'Prix décroissant';

  @override
  String searchPriceRange(String min, String max) {
    return 'Les prix vont de $min à $max';
  }

  @override
  String get checkoutFarFromAddress => 'Vous semblez loin de cette adresse';

  @override
  String get checkoutReceiverTitle => 'Destinataire';

  @override
  String get checkoutChangeReceiver => 'Changer de destinataire';

  @override
  String get checkoutReceiverName => 'Nom du destinataire';

  @override
  String get checkoutReceiverPhone => 'Téléphone du destinataire';

  @override
  String get checkoutUseMyDetails => 'Utiliser mes informations';

  @override
  String get checkoutReceiverMissing =>
      'Ajoutez le nom et le téléphone du destinataire';

  @override
  String get navOffers => 'Offres';

  @override
  String get offersSearchHint => 'Rechercher des offres';

  @override
  String get offersEmptyTitle => 'Aucune offre pour le moment';

  @override
  String get offersEmptyBody =>
      'Les nouveaux coupons et offres près de chez vous apparaîtront ici. Revenez bientôt.';

  @override
  String get searchPriceDrop => 'Prix le plus bas depuis 30 jours';

  @override
  String get searchSortPopular => 'Meilleures ventes';

  @override
  String get productLowestIn30Days => 'Prix le plus bas depuis 30 jours';

  @override
  String get productSpecsTitle => 'Caractéristiques';

  @override
  String productSpecsShowAll(int count) {
    return 'Tout afficher ($count)';
  }

  @override
  String get productSpecsShowLess => 'Afficher moins';

  @override
  String get productBestSeller => 'Meilleure vente';

  @override
  String get checkoutUpsellApply => 'Appliquer';

  @override
  String get checkoutDeliveryTimeTitle => 'Heure de livraison';

  @override
  String get checkoutDeliverNow => 'Au plus vite';

  @override
  String get checkoutDeliverNowClosed =>
      'La boutique est fermée pour le moment';

  @override
  String checkoutDeliverNowEta(int minutes) {
    return 'Environ $minutes min';
  }

  @override
  String get checkoutSchedule => 'Programmer';

  @override
  String get checkoutSchedulePick => 'Choisissez l’heure de livraison';

  @override
  String get checkoutScheduleTitle => 'Choisir l’heure de livraison';

  @override
  String ordersScheduledFor(String slot) {
    return 'Programmé · $slot';
  }

  @override
  String get hoursScheduleNote =>
      'Vous pouvez commander maintenant et choisir une heure de livraison après l’ouverture.';

  @override
  String get adTag => 'Pub';

  @override
  String get screenMinSpend => 'Dépense min.';

  @override
  String get screenExpiresLabel => 'Expire';

  @override
  String cartStoresSeparate(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count magasins',
      one: '1 magasin',
    );
    return '$_temp0 · chacun livre séparément';
  }

  @override
  String get cartClearAll => 'Tout vider';

  @override
  String get cartClearAllTitle => 'Vider tous les paniers ?';

  @override
  String get cartClearAllBody =>
      'Tous les articles de tous les paniers seront retirés.';

  @override
  String get cartRemoveCart => 'Retirer ce panier';

  @override
  String get cartOptions => 'Options du panier';

  @override
  String get cartAddItems => 'Ajouter des articles';

  @override
  String cartMinOrderRemaining(String amount, String minimum) {
    return 'Ajoutez $amount pour atteindre le minimum de $minimum';
  }

  @override
  String get cartScheduleLater => 'Programmer pour plus tard';

  @override
  String get checkoutPayWith => 'Payer avec';

  @override
  String get checkoutReceiver => 'Destinataire';

  @override
  String get checkoutAddNote => 'Ajouter une note';

  @override
  String get checkoutNoteAdded => 'Note ajoutée';

  @override
  String get checkoutVouchers => 'Bons';

  @override
  String get checkoutAddCode => 'Ajouter un code';

  @override
  String get checkoutVoucherApplied => 'Appliqué';

  @override
  String get checkoutBestOffer => 'Meilleure offre';

  @override
  String get checkoutYouSaveLabel => 'Vous économisez';

  @override
  String get checkoutTotalSavings => 'Économies totales';

  @override
  String get checkoutOrderTotal => 'Total de la commande';

  @override
  String get checkoutTipDockTitle => 'Faites plaisir à votre livreur';

  @override
  String get checkoutTipDockBody =>
      'Le pourboire va entièrement à votre livreur.';

  @override
  String get checkoutHideTips => 'Masquer les pourboires';

  @override
  String get checkoutPayWithApplePay => 'Payer avec Apple Pay';

  @override
  String get checkoutPayWithGooglePay => 'Payer avec Google Pay';

  @override
  String get checkoutTipCustom => 'Autre';

  @override
  String get checkoutAddVoucher => 'Ajouter un bon';

  @override
  String get checkoutVoucherHint => 'Saisissez un code ou choisissez une offre';

  @override
  String checkoutYouSaveAmount(String amount) {
    return 'Vous économisez $amount';
  }

  @override
  String get addressLabelCurrent => 'Position actuelle';

  @override
  String get homeAddressOutOfArea => 'Hors de notre zone de livraison';

  @override
  String get homeAddressAddPin => 'Ajoutez un repère pour être livré ici';

  @override
  String get homeAddressDeliveringHere => 'Livraison ici';

  @override
  String get homeAddressEdit => 'Modifier l\'adresse';

  @override
  String get addressBuildingLabel => 'Immeuble / tour (facultatif)';

  @override
  String get addressBuildingHint => 'Tour Al Noor';

  @override
  String get addressFloorLabel => 'Étage';

  @override
  String get addressFlatLabel => 'Appartement';

  @override
  String get addressMoreDetailsLabel => 'Précisions sur la rue (facultatif)';

  @override
  String get addressPinTitle => 'Placez le repère de livraison';

  @override
  String get addressPinAdjust => 'Ajuster le repère sur la carte';

  @override
  String get addressPinSet => 'Placer le repère sur la carte';

  @override
  String get addressPinHelp => 'Le livreur se rend au repère exact';

  @override
  String get addressPinConfirm => 'Confirmer la position';

  @override
  String get addressStreetDetailsHint => 'Près de la mosquée, porte 2';

  @override
  String get walletBalanceHint =>
      'Utilisé au paiement quand vous choisissez Portefeuille';

  @override
  String get walletBalanceEmptyHint =>
      'Ajoutez de l’argent une fois, payez en un geste';

  @override
  String get walletInviteHint =>
      'Les récompenses arrivent dans ce portefeuille';

  @override
  String get walletFilterAll => 'Tout';

  @override
  String get walletFilterIn => 'Entrées';

  @override
  String get walletFilterOut => 'Sorties';

  @override
  String get walletFilterEmpty => 'Rien ici pour l’instant';

  @override
  String get walletBalanceAfterHint => 'Solde après chacune';

  @override
  String get walletHowTitle => 'Comment votre portefeuille se remplit';

  @override
  String get walletHowTopUp => 'Rechargez';

  @override
  String get walletHowTopUpBody =>
      'Avec n’importe quel moyen de paiement, à tout moment';

  @override
  String get walletHowRefunds => 'Les remboursements reviennent ici';

  @override
  String get walletHowRefundsBody =>
      'Pour les articles manquants et les commandes annulées';

  @override
  String get walletHowInvites => 'Récompenses de parrainage';

  @override
  String get walletHowInvitesBody =>
      'Grâce aux amis qui s’inscrivent avec votre code';

  @override
  String walletBalanceShort(String amount) {
    return 'Solde $amount';
  }

  @override
  String get walletAmountLabel => 'Montant';

  @override
  String walletTopUpRange(String min, String max) {
    return 'Min $min · max $max par recharge';
  }

  @override
  String get walletNewBalance => 'Nouveau solde';

  @override
  String get locationSetupPinHint =>
      'Déplacez la carte pour placer le repère sur votre porte.';

  @override
  String get locationSetupStreetHint =>
      'Rechercher une rue, un quartier ou un immeuble';

  @override
  String get locationSetupDeliverHere => 'Nous livrons ici';

  @override
  String get locationSetupNotHereTitle => 'Nous ne livrons pas encore ici';

  @override
  String get locationSetupNotHereBody =>
      'Placez le repère dans la zone ombrée.';

  @override
  String locationSetupGoToZone(String zone) {
    return 'Aller à $zone';
  }

  @override
  String get locationSetupWhereWeDeliver => 'Où nous livrons';

  @override
  String get locationSetupCurrentShort => 'Position actuelle';

  @override
  String get locationSetupCurrentHint => 'Le plus précis pour les livreurs';

  @override
  String locationSetupSignInLine(String signIn) {
    return 'Vous avez un compte ? $signIn pour vos adresses enregistrées';
  }

  @override
  String get locationSetupUseSaved => 'Choisir une adresse enregistrée';

  @override
  String get locationSetupResults => 'Résultats';

  @override
  String get checkoutDelivery => 'Livraison';

  @override
  String get checkoutPickup => 'Retrait';

  @override
  String get checkoutPickupFrom => 'Retrait en magasin';

  @override
  String get checkoutPickupNoFee =>
      'Pas de frais de livraison. Nous vous prévenons quand c\'est prêt.';

  @override
  String get checkoutPickupDirections => 'Itinéraire';

  @override
  String get checkoutPickupTimeTitle => 'Heure de retrait';

  @override
  String get trackingReadyToCollect => 'Prêt à être retiré';

  @override
  String get trackingCollectFrom => 'Vous le retirerez chez';

  @override
  String trackingShowOrderNumber(String number) {
    return 'Présentez la commande $number au comptoir';
  }

  @override
  String get walletPayInStore => 'Payer en magasin';

  @override
  String get walletPayInStoreHint =>
      'Présentez un code au comptoir d\'un magasin Taste Track';

  @override
  String get walletPayInStoreTitle => 'Présentez ceci au comptoir';

  @override
  String get walletPayInStoreBody =>
      'Le caissier le scanne pour ajouter l\'achat à votre compte et le prélever sur votre portefeuille. Valable une seule fois.';

  @override
  String walletPayInStoreExpires(String time) {
    return 'Nouveau code dans $time';
  }

  @override
  String get walletPayInStoreNewCode => 'Obtenir un nouveau code';

  @override
  String get loadErrorOfflineTitle => 'Vous êtes hors ligne';

  @override
  String get loadErrorOfflineBody =>
      'Vérifiez votre connexion internet et réessayez.';

  @override
  String get loadErrorFailedBody =>
      'Impossible de charger ce contenu. Réessayez dans un instant.';

  @override
  String get loadErrorInlineTitle => 'Chargement impossible';

  @override
  String get loadErrorInlineOfflineBody => 'Vérifiez votre connexion.';

  @override
  String get loadErrorInlineFailedBody => 'Veuillez réessayer.';

  @override
  String get loadErrorMore => 'Impossible d\'en charger plus';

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
