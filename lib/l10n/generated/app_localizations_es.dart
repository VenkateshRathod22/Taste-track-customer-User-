// ignore: unused_import
import 'package:intl/intl.dart' as intl;
import 'app_localizations.dart';

// ignore_for_file: type=lint

/// The translations for Spanish Castilian (`es`).
class AppLocalizationsEs extends AppLocalizations {
  AppLocalizationsEs([String locale = 'es']) : super(locale);

  @override
  String get appTitle => 'Taste Track';

  @override
  String get commonCancel => 'Cancelar';

  @override
  String get commonConfirm => 'Confirmar';

  @override
  String get commonContinue => 'Continuar';

  @override
  String get commonSave => 'Guardar';

  @override
  String get commonDone => 'Hecho';

  @override
  String get commonClose => 'Cerrar';

  @override
  String get commonRetry => 'Reintentar';

  @override
  String get commonNext => 'Siguiente';

  @override
  String get commonBack => 'Atrás';

  @override
  String get commonSkip => 'Omitir';

  @override
  String get commonSearch => 'Buscar';

  @override
  String get commonApply => 'Aplicar';

  @override
  String get commonClear => 'Borrar';

  @override
  String get commonClearAll => 'Borrar todo';

  @override
  String get commonSeeAll => 'Ver todo';

  @override
  String get commonViewAll => 'Ver todo';

  @override
  String get commonEdit => 'Editar';

  @override
  String get commonDelete => 'Eliminar';

  @override
  String get commonRemove => 'Quitar';

  @override
  String get commonAdd => 'Añadir';

  @override
  String get commonShare => 'Compartir';

  @override
  String get commonCopy => 'Copiar';

  @override
  String get commonCopied => 'Copiado';

  @override
  String get commonYes => 'Sí';

  @override
  String get commonNo => 'No';

  @override
  String get commonOk => 'Aceptar';

  @override
  String get commonLoading => 'Cargando…';

  @override
  String get commonSomethingWentWrong => 'Algo salió mal';

  @override
  String get commonNoResults => 'Sin resultados';

  @override
  String get commonOptional => 'Opcional';

  @override
  String get commonRequired => 'Obligatorio';

  @override
  String get commonFree => 'Gratis';

  @override
  String get commonTotal => 'Total';

  @override
  String get commonSubtotal => 'Subtotal';

  @override
  String get commonToday => 'Hoy';

  @override
  String get commonYesterday => 'Ayer';

  @override
  String get commonTomorrow => 'Mañana';

  @override
  String get settingsTitle => 'Ajustes';

  @override
  String get settingsSectionNotifications => 'Notificaciones';

  @override
  String get settingsSectionPreferences => 'Preferencias';

  @override
  String get settingsSectionSupport => 'Soporte';

  @override
  String get settingsPushNotifications => 'Notificaciones push';

  @override
  String get settingsPushNotificationsSubtitle =>
      'Actualizaciones de pedidos y entregas';

  @override
  String get settingsPromotions => 'Promociones y ofertas';

  @override
  String get settingsLanguage => 'Idioma';

  @override
  String get settingsRtlLayout => 'Diseño de derecha a izquierda';

  @override
  String get settingsRtlAuto => 'Automático';

  @override
  String get settingsRtlOn => 'Activado';

  @override
  String get settingsRtlOff => 'Desactivado';

  @override
  String get settingsDarkMode => 'Modo oscuro';

  @override
  String get settingsHelpCenter => 'Centro de ayuda';

  @override
  String get settingsTermsPrivacy => 'Términos y privacidad';

  @override
  String get settingsLogOut => 'Cerrar sesión';

  @override
  String get languageTitle => 'Idioma';

  @override
  String get languageSubtitle => 'Elige el idioma que quieres usar en la app.';

  @override
  String get languageApplied => 'Idioma actualizado';

  @override
  String get splashTagline => 'Foto. Venta. Envío.';

  @override
  String get welcomeSlide1Chip => 'FOTO Y COMPRA';

  @override
  String get welcomeSlide1Title => 'Apunta. Toma la foto.\nYa es tuyo.';

  @override
  String get welcomeSlide2Chip => 'ENTREGA RÁPIDA';

  @override
  String get welcomeSlide2Title => 'A tu puerta\nen minutos.';

  @override
  String get welcomeSlide2Body =>
      'Un solo carrito para muchas tiendas: los vendedores cercanos lo preparan y los repartidores lo traen rápido.';

  @override
  String get welcomeSlide3Chip => 'SELECCIONADO PARA TI';

  @override
  String get welcomeSlide3Title => 'Hecho para\ntu gusto.';

  @override
  String get welcomeSlide3Body =>
      'Tendencias, ofertas flash y novedades, elegidas según lo que te gusta.';

  @override
  String get welcomeGetStarted => 'Comenzar';

  @override
  String get authWelcome => 'Bienvenido';

  @override
  String get authVerifyNumber => 'Verifica tu número';

  @override
  String get authPhonePrompt =>
      'Ingresa tu número de teléfono para continuar. Te enviaremos un código por mensaje.';

  @override
  String authOtpPrompt(String target) {
    return 'Ingresa el código de 6 dígitos enviado a $target.';
  }

  @override
  String get authOtpPromptFallbackTarget => 'tu teléfono';

  @override
  String get authPleaseWait => 'Espera un momento…';

  @override
  String get authOrContinueWith => 'o continúa con';

  @override
  String get authContinueWithGoogle => 'Continuar con Google';

  @override
  String get authContinueWithApple => 'Continuar con Apple';

  @override
  String authResendIn(String countdown) {
    return '¿No lo recibiste? Reenviar en $countdown';
  }

  @override
  String get authVerifying => 'Verificando…';

  @override
  String get authVerifyAndContinue => 'Verificar y continuar';

  @override
  String get authSearchCountry => 'Buscar país';

  @override
  String authErrorInvalidPhone(String country) {
    return 'Ingresa un número de teléfono válido para $country.';
  }

  @override
  String get authErrorEnterOtp => 'Ingresa el código de 6 dígitos.';

  @override
  String get logoutConfirmTitle => '¿Cerrar sesión?';

  @override
  String get logoutConfirmBody =>
      'Deberás iniciar sesión de nuevo para hacer pedidos.';

  @override
  String get authErrorInvalidPhoneGeneric =>
      'Ingresa un número de teléfono válido.';

  @override
  String get authErrorIncorrectCode =>
      'Ese código es incorrecto. Inténtalo de nuevo.';

  @override
  String get authErrorCodeExpired => 'Este código caducó. Solicita uno nuevo.';

  @override
  String get authErrorTooManyAttempts =>
      'Demasiados intentos. Inténtalo más tarde.';

  @override
  String get authErrorSignInCancelled => 'Se canceló el inicio de sesión.';

  @override
  String get authErrorAccountExists =>
      'Esta cuenta ya existe con otro método de inicio de sesión.';

  @override
  String get authErrorGeneric => 'Error de autenticación.';

  @override
  String get paymentWallet => 'Billetera';

  @override
  String paymentWalletBalance(String amount) {
    return 'Saldo $amount';
  }

  @override
  String paymentWalletBalanceShort(String amount) {
    return 'Saldo $amount — insuficiente';
  }

  @override
  String get paymentCashOnDelivery => 'Pago contra entrega';

  @override
  String get paymentCashOnDeliverySubtitle =>
      'Paga al repartidor cuando llegue';

  @override
  String get paymentTestMode => 'Modo de prueba';

  @override
  String get paymentNoMethods =>
      'No hay métodos de pago disponibles por ahora.';

  @override
  String get paymentNotCompleted => 'El pago no se completó.';

  @override
  String get paymentCancelled => 'Pago cancelado.';

  @override
  String get paymentFailed => 'Error en el pago.';

  @override
  String get paymentOrderDescription => 'Pago del pedido';

  @override
  String get checkoutErrorSessionExpired =>
      'Tu sesión ha caducado. Inicia sesión de nuevo.';

  @override
  String checkoutErrorLoadMethods(String reason) {
    return 'No se pudieron cargar los métodos de pago. $reason';
  }

  @override
  String checkoutErrorLoadMethodsNetwork(String reason) {
    return 'No se pudo conectar con el servidor para cargar los métodos de pago. $reason';
  }

  @override
  String get checkoutErrorEmptyCart => 'Tu carrito está vacío.';

  @override
  String get checkoutErrorNoAddress =>
      'Agrega una dirección de entrega antes de hacer tu pedido.';

  @override
  String checkoutPaymentCancelledUnpaid(String orderNumber) {
    return 'Pago cancelado. Tu pedido $orderNumber está guardado y sin pagar.';
  }

  @override
  String checkoutPaymentFailedUnpaid(String reason, String orderNumber) {
    return '$reason El pedido $orderNumber está guardado y sin pagar.';
  }

  @override
  String get errorRequestFailed => 'Error en la solicitud';

  @override
  String errorRequestFailedWithCode(int statusCode) {
    return 'Error en la solicitud ($statusCode)';
  }

  @override
  String get accountSetupTitle => 'Configura tu cuenta';

  @override
  String get accountSetupSubtitle =>
      'Solo unos datos para que los vendedores y repartidores sepan a quién entregar.';

  @override
  String get accountSetupFullName => 'Nombre completo';

  @override
  String get accountSetupEmail => 'Correo electrónico';

  @override
  String get accountSetupErrorName => 'Ingresa tu nombre.';

  @override
  String get commonSaving => 'Guardando…';

  @override
  String get locationSetupTitle => '¿Dónde entregamos tu pedido?';

  @override
  String get locationSetupSubtitle =>
      'Define tu ubicación para ver vendedores cercanos y tiempos de entrega.';

  @override
  String get locationSetupUseCurrent => 'Usar mi ubicación actual';

  @override
  String get locationSetupSearchHint => 'Buscar una dirección';

  @override
  String get locationSetupSavedAddresses => 'Direcciones guardadas';

  @override
  String get locationSetupConfirm => 'Confirmar ubicación';

  @override
  String get locationSetupFindingAddress => 'Buscando la dirección…';

  @override
  String get locationSetupMovePin => 'Mueve el mapa para ubicar el pin';

  @override
  String get locationSetupErrorNoAddress =>
      'Busca una dirección o mueve el pin en el mapa.';

  @override
  String get locationSetupErrorPickOnMap =>
      'Elige una dirección en el mapa para verificar la entrega.';

  @override
  String get locationSetupErrorOutOfZone =>
      'Lo sentimos, todavía no hacemos entregas en esta zona.';

  @override
  String get locationSetupErrorServicesOff =>
      'Activa los servicios de ubicación para continuar.';

  @override
  String get locationSetupErrorPermission =>
      'Se requiere permiso de ubicación para encontrar tu zona de entrega.';

  @override
  String get addressLabelHome => 'Casa';

  @override
  String get addressLabelWork => 'Trabajo';

  @override
  String get addressLabelOther => 'Otro';

  @override
  String get rateTitle => 'Califica tu pedido';

  @override
  String get rateStore => 'Califica la tienda';

  @override
  String get rateStoreSubtitle => 'Calidad y precisión del producto';

  @override
  String get rateDelivery => 'Califica la entrega';

  @override
  String get rateDeliverySubtitle => 'Rapidez y experiencia del repartidor';

  @override
  String get rateCommentHint => 'Agrega un comentario (opcional)…';

  @override
  String get rateSubmit => 'Enviar calificación';

  @override
  String get ratePickStars =>
      'Toca las estrellas para calificar primero la tienda.';

  @override
  String get rateThanks =>
      'Gracias — tu calificación ayuda a otros compradores.';

  @override
  String get rateFailed =>
      'No pudimos guardar tu calificación. Inténtalo de nuevo.';

  @override
  String get rateStoreFallback => 'La tienda';

  @override
  String get rateRiderFallback => 'Tu repartidor';

  @override
  String get notificationsTitle => 'Notificaciones';

  @override
  String get notificationsEmptyTitle => 'Aún no hay notificaciones';

  @override
  String get notificationsEmptyBody =>
      'Las actualizaciones de tus pedidos aparecerán aquí.';

  @override
  String get notificationsMarkAllRead => 'Marcar todo como leído';

  @override
  String get notificationsLoadFailed => 'No pudimos cargar tus notificaciones.';

  @override
  String get profileEditTitle => 'Editar perfil';

  @override
  String get profileEditSubtitle =>
      'Mantén actualizados tu nombre, correo y foto.';

  @override
  String get profileSaved => 'Perfil actualizado';

  @override
  String get profilePhotoFailed =>
      'No pudimos subir esa foto. Prueba con otra.';

  @override
  String profileMessagesNew(int count) {
    return '$count nuevos';
  }

  @override
  String get profileStores => 'Tiendas';

  @override
  String get profileInviteFriends => 'Invitar amigos';

  @override
  String get referralTitle => 'Invitar amigos';

  @override
  String referralBody(String app) {
    return 'Comparte tu código personal con amigos nuevos en $app.';
  }

  @override
  String get referralYourCode => 'Tu código';

  @override
  String get referralNoCode =>
      'Tu código de invitación aparecerá aquí cuando tu cuenta esté lista.';

  @override
  String get referralCopied => 'Código copiado';

  @override
  String get referralShareButton => 'Compartir invitación';

  @override
  String referralShareMessage(String app, String code) {
    return '¡Únete a $app! Usa mi código $code al registrarte.';
  }

  @override
  String get referralHowTitle => 'Cómo funciona';

  @override
  String get referralStep1 => 'Comparte tu código con un amigo.';

  @override
  String get referralStep2 => 'Lo ingresa al crear su cuenta.';

  @override
  String get referralStep3 =>
      'Cualquier recompensa de invitación disponible en tu zona se añade a tu billetera.';

  @override
  String get helpTitle => 'Ayuda y soporte';

  @override
  String get helpCallUs => 'Llámanos';

  @override
  String get helpEmailUs => 'Escríbenos';

  @override
  String get helpTopicsTitle => 'Preguntas frecuentes';

  @override
  String get helpOrderTitle => '¿Necesitas ayuda con un pedido?';

  @override
  String get helpOrderBody =>
      'Abre el pedido para chatear con tu repartidor o ver su último estado.';

  @override
  String get helpOrderButton => 'Ver mis pedidos';

  @override
  String get helpNoContacts =>
      'Aún no se han configurado los contactos de soporte.';

  @override
  String helpCannotOpen(String target) {
    return 'No se pudo abrir $target.';
  }

  @override
  String get helpQWhere => '¿Dónde está mi pedido?';

  @override
  String get helpAWhere =>
      'Ve a Perfil, luego a Mis pedidos y toca el pedido. El estado en vivo, la ubicación del repartidor y un chat con él están todos en esa pantalla.';

  @override
  String get helpQCancel => '¿Puedo cancelar un pedido?';

  @override
  String get helpACancel =>
      'Sí, mientras la tienda no lo haya aceptado. Abre el pedido y toca Cancelar. Después, contacta a soporte.';

  @override
  String get helpQRefund => '¿Cómo funcionan los reembolsos?';

  @override
  String get helpARefund =>
      'Si una tienda rechaza o cancela un pedido pagado, el monto se devuelve a tu método de pago original o a tu billetera. Para cualquier otro caso, contacta a soporte con tu número de pedido.';

  @override
  String get helpQSnap => '¿Cómo funciona Snap to Shop?';

  @override
  String get helpASnap =>
      'Toma o elige una foto de un producto y encontraremos artículos similares en tiendas que entregan donde tú estás.';

  @override
  String get helpQWallet => '¿Cómo funciona la billetera?';

  @override
  String get helpAWallet =>
      'Recarga desde la pantalla Billetera y paga tus pedidos con tu saldo al momento de pagar. Tu saldo está en la moneda de tu mercado.';

  @override
  String get trackingHelp => 'Ayuda';

  @override
  String get trackingCallFailed =>
      'No se pudo iniciar una llamada a tu repartidor.';

  @override
  String get orderPlacedTitle => 'Pedido realizado';

  @override
  String orderPlacedBody(String store) {
    return 'Enviamos tu pedido a $store. Te avisaremos en cuanto lo acepten.';
  }

  @override
  String orderPlacedNumber(String number) {
    return 'Pedido $number';
  }

  @override
  String get orderPlacedTrack => 'Rastrear pedido';

  @override
  String get orderPlacedContinue => 'Seguir comprando';

  @override
  String get cartAddedTitle => 'Añadido al carrito';

  @override
  String get cartViewCart => 'Ver carrito';

  @override
  String get snapTitle => 'Snap to Shop';

  @override
  String get snapCaptureHeadline => 'Encuéntralo a partir de una foto';

  @override
  String get snapCaptureBody =>
      'Toma una foto de un producto o elige una de tu galería, y encontraremos artículos similares cerca de ti.';

  @override
  String get snapTipCenter => 'Centra el producto con buena luz';

  @override
  String get snapTipOneItem => 'Un solo producto por foto funciona mejor';

  @override
  String get snapTipBackground =>
      'Los fondos lisos dan coincidencias más precisas';

  @override
  String get snapTakePhoto => 'Tomar una foto';

  @override
  String get snapChooseFromGallery => 'Elegir de la galería';

  @override
  String get snapCameraDenied =>
      'El acceso a la cámara está desactivado. Actívalo en Ajustes, o elige una foto de tu galería.';

  @override
  String get snapGalleryDenied =>
      'El acceso a las fotos está desactivado. Actívalo en Ajustes para elegir una foto.';

  @override
  String get snapCameraUnavailable =>
      'Cámara no disponible. Prueba a elegir una foto de tu galería.';

  @override
  String get snapReadFailed =>
      'No se pudo leer esa imagen. Prueba con otra foto.';

  @override
  String get snapAnalyzing => 'Analizando tu foto…';

  @override
  String get snapStepDetect => 'Detectando el producto';

  @override
  String get snapStepAttributes => 'Leyendo marca, tamaño y color';

  @override
  String get snapStepMatches => 'Buscando coincidencias cerca de ti';

  @override
  String get snapAnalyzeFailedTitle => 'No pudimos analizar esa foto';

  @override
  String get snapAnalyzeFailedBody =>
      'Revisa tu conexión e inténtalo de nuevo, o vuelve a tomar la foto.';

  @override
  String get snapNoPhotoTitle => 'No se capturó ninguna foto';

  @override
  String get snapNoPhotoBody =>
      'Toma una foto o elige una de tu galería para buscar.';

  @override
  String get snapRetake => 'Repetir foto';

  @override
  String get snapLowConfidence =>
      'Confianza visual baja — mostrando las coincidencias de categoría más cercanas';

  @override
  String get snapDetected => 'Detectado';

  @override
  String get snapRefine => 'Refinar';

  @override
  String get snapNoDetails => 'No se detectaron detalles';

  @override
  String get snapYourPhoto => 'Tu foto';

  @override
  String get snapRefineTitle => 'Refina tu búsqueda';

  @override
  String get snapRefineSubtitle => 'Acota los resultados por precio.';

  @override
  String get snapWhatWeSaw => 'LO QUE VIMOS';

  @override
  String get snapMaxPrice => 'PRECIO MÁXIMO';

  @override
  String snapAttributeLine(String label, String value) {
    return '$label: $value';
  }

  @override
  String snapShowMatches(int count) {
    return 'Mostrar resultados ($count)';
  }

  @override
  String get storeNotFoundTitle => 'Tienda no encontrada';

  @override
  String get storeNotFoundBody =>
      'Puede que esta tienda haya cerrado o ya no esté disponible.';

  @override
  String get storeLoadFailedBody =>
      'No pudimos cargar esta tienda. Revisa tu conexión e inténtalo de nuevo.';

  @override
  String get storeTabAll => 'Todo';

  @override
  String get storeTabTopRated => 'Mejor calificadas';

  @override
  String get storeTabNewest => 'Nuevas';

  @override
  String get storeTabLowestPrice => 'Precio más bajo';

  @override
  String get storeNoProducts => 'Aún no hay productos';

  @override
  String get storeProductsLoadFailed => 'No se pudieron cargar los productos';

  @override
  String get storeLoadMoreFailed => 'No se pudieron cargar más productos';

  @override
  String storeReviewCount(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count reseñas',
      one: '1 reseña',
    );
    return '$_temp0';
  }

  @override
  String storeOrdersCount(String orders) {
    return '$orders pedidos';
  }

  @override
  String get storeFreeDelivery => 'Entrega gratis';

  @override
  String storeDeliveryFee(String fee) {
    return 'Entrega $fee';
  }

  @override
  String storeFreeDeliveryOver(String amount) {
    return 'gratis en compras mayores a $amount';
  }

  @override
  String storeShareText(String store, String app) {
    return 'Mira $store en $app';
  }

  @override
  String get storeVerified => 'Tienda verificada';

  @override
  String get storeFeaturedTitle => 'Tiendas destacadas';

  @override
  String get storeNoShops => 'No se encontraron tiendas';

  @override
  String get productCouldNotAddTitle => 'No se pudo añadir';

  @override
  String get productCouldNotAddBody =>
      'Este artículo no se pudo añadir a tu carrito.';

  @override
  String get productAiListing => 'Ficha con IA';

  @override
  String get productInStock => 'En stock';

  @override
  String get productOutOfStock => 'Agotado';

  @override
  String get productRequiresPrescription => 'Requiere receta';

  @override
  String get productDescription => 'Descripción';

  @override
  String get productSimilarItems => 'Artículos similares';

  @override
  String get productFrequentlyBought => 'Comprados juntos frecuentemente';

  @override
  String get productAddToCart => 'Añadir al carrito';

  @override
  String get productVerified => 'Verificado';

  @override
  String get productVisitStore => 'Visitar tienda';

  @override
  String get productOptions => 'Opciones';

  @override
  String get productNotFound => 'Este producto ya no está disponible.';

  @override
  String get productLoadFailed =>
      'No se pudo cargar este producto. Revisa tu conexión e inténtalo de nuevo.';

  @override
  String productVariantPriceDelta(String label, String price) {
    return '$label · +$price';
  }

  @override
  String productSaveDiscount(String amount) {
    return 'Ahorra $amount';
  }

  @override
  String productReviewCount(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count reseñas',
      one: '1 reseña',
    );
    return '$_temp0';
  }

  @override
  String productShareText(String title, String price, String app) {
    return 'Mira $title ($price) en $app';
  }

  @override
  String productShareTextFromStore(
      String title, String price, String store, String app) {
    return 'Mira $title ($price) de $store en $app';
  }

  @override
  String get dishInvalid => 'Plato no válido';

  @override
  String get dishNotFound => 'Plato no encontrado';

  @override
  String get dishLoadFailed => 'No pudimos cargar este plato.';

  @override
  String get dishNoteHint => 'Agrega una nota para la cocina…';

  @override
  String get dishUnavailableNow => 'Este plato no se puede pedir ahora.';

  @override
  String get dishAddItem => 'Añadir artículo';

  @override
  String get dishRuleChooseOne => 'Elige 1';

  @override
  String get dishRuleUpToOne => 'Elige hasta 1';

  @override
  String dishRuleChooseN(int count) {
    return 'Elige $count';
  }

  @override
  String dishRuleChooseRange(int min, int max) {
    return 'Elige entre $min y $max';
  }

  @override
  String dishRuleUpToN(int count) {
    return 'Elige hasta $count';
  }

  @override
  String dishRuleAtLeastN(int count) {
    return 'Elige al menos $count';
  }

  @override
  String dishPickRequired(String group) {
    return 'Elige un $group.';
  }

  @override
  String dishPickAtLeast(int count, String group) {
    return 'Elige al menos $count de $group.';
  }

  @override
  String get dishOptionUnavailable => 'No disponible';

  @override
  String get common2TryAgain => 'Intentar de nuevo';

  @override
  String get common2GoBack => 'Volver';

  @override
  String get common2NetworkError =>
      'No se pudo conectar con el servidor. Revisa tu conexión e inténtalo de nuevo.';

  @override
  String get common2SessionExpired =>
      'Tu sesión ha caducado. Inicia sesión de nuevo.';

  @override
  String get authResendCode => 'Reenviar código';

  @override
  String get authCodeResent => 'Te enviamos un nuevo código.';

  @override
  String authTermsApp(String app) {
    return 'Al continuar, aceptas los Términos y la Política de privacidad de $app.';
  }

  @override
  String onbWelcomeSlide1BodyApp(String app) {
    return 'Apunta tu cámara a lo que quieras — $app lo encuentra con vendedores cercanos a ti.';
  }

  @override
  String get onbSplashTagline => 'Todo lo que necesitas, entregado rápido.';

  @override
  String get onbEmailHint => 'nombre@ejemplo.com';

  @override
  String get profileShopping => 'Compras';

  @override
  String get profileAccount => 'Cuenta';

  @override
  String get profileMyOrders => 'Mis pedidos';

  @override
  String get profileMessages => 'Mensajes';

  @override
  String get profileAddresses => 'Direcciones';

  @override
  String get profileAddContact => 'Agrega tus datos de contacto';

  @override
  String get profileYourAccount => 'Tu cuenta';

  @override
  String get profileWalletBalance => 'Saldo de la billetera';

  @override
  String get settingsTerms => 'Términos del servicio';

  @override
  String get settingsPrivacy => 'Política de privacidad';

  @override
  String get addressAddNew => 'Añadir nueva dirección';

  @override
  String get addressDefaultHint =>
      'Toca una dirección para marcarla como predeterminada: los nuevos pedidos se entregarán ahí.';

  @override
  String get addressEmptyTitle => 'Aún no hay direcciones guardadas';

  @override
  String get addressEmptyBody =>
      'Agrega una para que sepamos dónde enviar tus pedidos.';

  @override
  String get addressDefaultBadge => 'Predeterminada';

  @override
  String get addressEditTitle => 'Editar dirección';

  @override
  String get addressAddTitle => 'Añadir dirección';

  @override
  String get addressSearchLabel => 'Buscar dirección';

  @override
  String get addressSearchHint => 'Calle, zona o referencia';

  @override
  String get addressLine2Label => 'Apartamento, piso, edificio (opcional)';

  @override
  String get addressLine2Hint => 'Depto 4B';

  @override
  String get addressNoteLabel => 'Nota de entrega (opcional)';

  @override
  String get addressNoteHint => 'Dejar en la puerta';

  @override
  String get addressSaveAs => 'Guardar como';

  @override
  String get addressCustomLabelHint => 'Casa de mamá';

  @override
  String get addressSaveChanges => 'Guardar cambios';

  @override
  String get addressSave => 'Guardar dirección';

  @override
  String get addressDeleteTitle => '¿Eliminar esta dirección?';

  @override
  String get addressDeleteBody => 'Se eliminará de tu cuenta.';

  @override
  String get addressSetDefault => 'Establecer como predeterminada';

  @override
  String get addressSetDefaultBody =>
      'Los pedidos se entregan aquí a menos que lo cambies.';

  @override
  String get addressErrorPickStreet =>
      'Busca tu dirección y selecciónala de la lista.';

  @override
  String get addressErrorPickFromSearch =>
      'Elige la dirección desde la búsqueda para que podamos verificar la entrega.';

  @override
  String get addressErrorName => 'Ponle un nombre a esta dirección.';

  @override
  String get walletAvailableBalance => 'Saldo disponible';

  @override
  String get walletTopUp => 'Recargar';

  @override
  String get walletTransactions => 'Transacciones';

  @override
  String get walletNoActivity => 'Aún no hay actividad en la billetera.';

  @override
  String get walletLoadFailed => 'No pudimos cargar tu billetera.';

  @override
  String get walletTopUpTitle => 'Recargar billetera';

  @override
  String walletTopUpAdded(String amount) {
    return 'Se añadieron $amount a tu billetera.';
  }

  @override
  String get walletOtherAmount => 'Ingresar otro monto';

  @override
  String get walletPayWith => 'Pagar con';

  @override
  String get walletAddFunds => 'Añadir fondos';

  @override
  String walletAddAmount(String amount) {
    return 'Añadir $amount';
  }

  @override
  String get walletInvalidAmount => 'Ingresa un monto válido.';

  @override
  String walletMinTopUp(String amount) {
    return 'La recarga mínima es $amount.';
  }

  @override
  String walletMaxTopUp(String amount) {
    return 'La recarga máxima es $amount.';
  }

  @override
  String get walletChooseMethod => 'Elige primero un método de pago.';

  @override
  String get ordersTabActive => 'Activos';

  @override
  String get ordersTabPast => 'Anteriores';

  @override
  String get ordersCannotReorder => 'No se puede volver a pedir';

  @override
  String get ordersItemsUnavailable =>
      'Estos artículos ya no están disponibles.';

  @override
  String get ordersLoadFailed => 'No pudimos cargar tus pedidos.';

  @override
  String get ordersEmptyActiveTitle => 'No hay pedidos en curso';

  @override
  String get ordersEmptyActiveBody =>
      'Tus pedidos en curso y su progreso aparecerán aquí.';

  @override
  String get ordersEmptyPastTitle => 'Aún no hay pedidos anteriores';

  @override
  String get ordersEmptyPastBody =>
      'Los pedidos entregados y cancelados se guardan aquí.';

  @override
  String get ordersThisWeek => 'Esta semana';

  @override
  String get ordersEarlier => 'Anteriormente';

  @override
  String ordersItemCount(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count artículos',
      one: '1 artículo',
    );
    return '$_temp0';
  }

  @override
  String ordersStatusPreparing(String status) {
    return '$status · preparando';
  }

  @override
  String get ordersArrivingSoon => 'Llega pronto';

  @override
  String ordersArrivingIn(int minutes) {
    return 'Llega en ~$minutes min';
  }

  @override
  String ordersRiderNearby(String eta, String rider) {
    return '$eta · $rider está cerca';
  }

  @override
  String get ordersWaitingStore => 'Esperando confirmación de la tienda';

  @override
  String get ordersWaitingRestaurant =>
      'Esperando confirmación del restaurante';

  @override
  String get ordersWaitingPharmacist =>
      'Esperando confirmación del farmacéutico';

  @override
  String get ordersWaitingCourier => 'Esperando confirmación del mensajero';

  @override
  String get ordersPreparing => 'Preparando tu pedido';

  @override
  String ordersEstimatedDelivery(String time) {
    return 'Entrega estimada $time';
  }

  @override
  String get ordersTrack => 'Rastrear';

  @override
  String get ordersDelivered => 'Entregado';

  @override
  String get ordersReorder => 'Volver a pedir';

  @override
  String get ordersRate => 'Calificar pedido';

  @override
  String get ordersReceipt => 'Recibo';

  @override
  String ordersPlacedOn(String date) {
    return 'Realizado el $date';
  }

  @override
  String get ordersPaid => 'Pagado';

  @override
  String get ordersUnpaid => 'Sin pagar';

  @override
  String get trackingCancelTitle => '¿Cancelar pedido?';

  @override
  String get trackingCancelOrder => 'Cancelar pedido';

  @override
  String get trackingKeepIt => 'Conservarlo';

  @override
  String get trackingCancelBody =>
      'Se notificará a la tienda y se reembolsará cualquier pago.';

  @override
  String get trackingCancelled => 'Tu pedido ha sido cancelado.';

  @override
  String get trackingCancelFailed => 'Este pedido ya no se pudo cancelar.';

  @override
  String get trackingOrderFallback => 'Pedido';

  @override
  String get trackingNotFound => 'No se pudo encontrar este pedido.';

  @override
  String get trackingLoadFailed => 'No pudimos cargar este pedido.';

  @override
  String get trackingStore => 'Tienda';

  @override
  String get trackingDeliveryAddress => 'Dirección de entrega';

  @override
  String get trackingRider => 'Repartidor';

  @override
  String trackingAboutMin(int minutes) {
    return 'Unos $minutes min';
  }

  @override
  String trackingArrivingIn(int minutes) {
    return 'Llega en unos $minutes min';
  }

  @override
  String get trackingLive => 'En vivo';

  @override
  String trackingMinAway(int minutes) {
    return 'A $minutes min';
  }

  @override
  String get trackingOrderStatus => 'Estado del pedido';

  @override
  String trackingConfirmedBy(String store) {
    return 'Confirmado por $store';
  }

  @override
  String trackingItems(int count) {
    return 'Artículos ($count)';
  }

  @override
  String get trackingDiscount => 'Descuento';

  @override
  String get trackingDelivery => 'Entrega';

  @override
  String get trackingServiceFee => 'Tarifa de servicio';

  @override
  String get trackingTip => 'Propina';

  @override
  String get chatSayHelloRider => 'Saluda a tu repartidor';

  @override
  String get chatSayHelloDoctor => 'Saluda a tu doctor';

  @override
  String get chatSayHelloStore => 'Saluda a la tienda';

  @override
  String get chatHintRider => 'Mensaje para tu repartidor…';

  @override
  String get chatHintDoctor => 'Mensaje para tu doctor…';

  @override
  String get chatHintStore => 'Mensaje para la tienda…';

  @override
  String get chatTypeRider => 'Repartidor';

  @override
  String get chatTypeDoctor => 'Doctor';

  @override
  String get chatTypeStore => 'Tienda';

  @override
  String get chatQrWhereAreYou => '¿Dónde estás?';

  @override
  String get chatQrAtGate => 'Estoy en la entrada';

  @override
  String get chatQrCallMe => 'Por favor llámame';

  @override
  String get chatQrThanks => '¡Gracias!';

  @override
  String get chatQrDoctorHello => 'Hola, doctor';

  @override
  String get chatQrDoctorMedication =>
      'Tengo una pregunta sobre mi medicamento';

  @override
  String get chatQrDoctorSymptoms => 'Me gustaría describir mis síntomas';

  @override
  String get chatQrStoreReady => '¿Está listo mi pedido?';

  @override
  String get chatQrStoreChange => '¿Puedo cambiar mi pedido?';

  @override
  String get chatSendFailed => 'No se pudo enviar';

  @override
  String get chatSendFailedBody => 'Inténtalo de nuevo.';

  @override
  String get chatNotFound => 'Conversación no encontrada.';

  @override
  String chatOrderTagId(int id) {
    return 'Pedido #$id';
  }

  @override
  String get chatNow => 'Ahora';

  @override
  String chatMinutesShort(int count) {
    return '$count min';
  }

  @override
  String chatDaysShort(int count) {
    return '$count d';
  }

  @override
  String get chatSearchHint => 'Buscar mensajes';

  @override
  String get chatEmpty =>
      'Aún no hay chats.\nAbre una entrega activa para escribirle a tu repartidor.';

  @override
  String chatYouPrefix(String text) {
    return 'Tú: $text';
  }

  @override
  String get chatNoMessages => 'Aún no hay mensajes';

  @override
  String get navHome => 'Inicio';

  @override
  String get navCart => 'Carrito';

  @override
  String get navProfile => 'Perfil';

  @override
  String get homeModuleFood => 'Comida';

  @override
  String get foodCravingTitle => '¿Qué se te antoja?';

  @override
  String get foodRestaurants => 'Restaurantes';

  @override
  String get foodLoadFailed =>
      'No pudimos cargar los restaurantes. Revisa tu conexión e inténtalo de nuevo.';

  @override
  String get foodFilterAll => 'Todo';

  @override
  String get foodFilterNearby => 'Cerca';

  @override
  String get foodFilterTopRated => 'Mejor calificados';

  @override
  String get foodFilterOffers => 'Ofertas';

  @override
  String get foodFilterFreeDelivery => 'Entrega gratis';

  @override
  String get foodFilterUnder30 => 'Menos de 30 min';

  @override
  String get foodTopRatedNearYou => 'Mejor calificados cerca de ti';

  @override
  String get foodTrendingNow => 'Tendencia ahora';

  @override
  String get foodOffersForYou => 'Ofertas para ti';

  @override
  String get foodFastestNearYou => 'Los más rápidos cerca de ti';

  @override
  String get foodSearchHint => 'Buscar platillos y restaurantes';

  @override
  String get foodNoRestaurantsMatch =>
      'Ningún restaurante coincide con este filtro todavía';

  @override
  String get foodFreeDelivery => 'Entrega gratis';

  @override
  String get foodVerifiedStore => 'Tienda verificada';

  @override
  String get foodRestaurantLoadFailed => 'No pudimos cargar este restaurante.';

  @override
  String foodRatingsCount(String count) {
    return '$count calificaciones';
  }

  @override
  String get foodDeliveryTime => 'Tiempo de entrega';

  @override
  String get foodDeliveryFee => 'Costo de envío';

  @override
  String get foodMenuPopular => 'Popular';

  @override
  String get foodNoItemsInCategory => 'No hay artículos en esta categoría';

  @override
  String get foodSearchIdleTitle => 'Buscar restaurantes';

  @override
  String get foodSearchIdleBody =>
      'Busca por nombre del restaurante o un platillo del menú';

  @override
  String get foodSearchFailed =>
      'La búsqueda falló. Revisa tu conexión e inténtalo de nuevo.';

  @override
  String foodSearchNoResults(String query) {
    return 'No hay restaurantes para “$query”';
  }

  @override
  String get foodSearchFieldHint => 'Buscar restaurantes y platillos';

  @override
  String get promoKicker => 'PROMO';

  @override
  String get categoryLoadFailed =>
      'No se pudo cargar esta categoría. Revisa tu conexión e inténtalo de nuevo.';

  @override
  String get categoryNotFound => 'Esta categoría no está disponible.';

  @override
  String get categoryStoresNearYou => 'Tiendas cerca de ti';

  @override
  String get categoryPopularNow => 'Popular ahora mismo';

  @override
  String categorySeeAllCount(int count) {
    return 'Ver las $count';
  }

  @override
  String get categoryEmpty => 'Nada en esta categoría en tu zona todavía.';

  @override
  String categoryStoreCount(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count tiendas',
      one: '1 tienda',
    );
    return '$_temp0';
  }

  @override
  String categorySearchIn(String category) {
    return 'Buscar en $category';
  }

  @override
  String get categoryAllTitle => 'Todas las categorías';

  @override
  String categoryBrowseCount(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'Explorar $count departamentos',
      one: 'Explorar 1 departamento',
    );
    return '$_temp0';
  }

  @override
  String get categoryListLoadFailed =>
      'No se pudieron cargar las categorías. Revisa tu conexión e inténtalo de nuevo.';

  @override
  String get categoryListEmpty => 'Aún no hay categorías.';

  @override
  String promoFromPrice(String price) {
    return 'Desde $price';
  }

  @override
  String promoPercentOff(String percent) {
    return '$percent% de descuento';
  }

  @override
  String promoAmountOff(String amount) {
    return '$amount de descuento';
  }

  @override
  String get promoSpecialPrice => 'Precio especial';

  @override
  String get promoSpecialOffer => 'Oferta especial';

  @override
  String get promoLoadFailed =>
      'No se pudo cargar esta promoción. Revisa tu conexión e inténtalo de nuevo.';

  @override
  String get promoNotFound =>
      'Esta promoción ha terminado o no está disponible.';

  @override
  String promoProductCount(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count productos',
      one: '1 producto',
      zero: 'Sin productos',
    );
    return '$_temp0';
  }

  @override
  String get promoNoProducts =>
      'Aún no hay productos en esta promoción en tu zona.';

  @override
  String promoUseCode(String code) {
    return 'Usa el código $code';
  }

  @override
  String searchMatchCount(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count coincidencias',
      one: '1 coincidencia',
      zero: 'Sin coincidencias',
    );
    return '$_temp0';
  }

  @override
  String get searchRankedBySimilarity => 'Ordenado por similitud';

  @override
  String get searchRecent => 'Recientes';

  @override
  String get searchNoRecent => 'No hay búsquedas recientes';

  @override
  String get searchTrending => 'Tendencia cerca de ti';

  @override
  String get searchNoTrending => 'Aún no hay búsquedas en tendencia';

  @override
  String get searchSnapCardBody =>
      '¿No sabes cómo describirlo? Apunta tu cámara hacia él.';

  @override
  String get searchPharmacyAll => 'Todo';

  @override
  String get searchPharmacyPrescription => 'Con receta';

  @override
  String get searchPharmacyOtc => 'Sin receta';

  @override
  String get searchPharmacyBrand => 'Marca';

  @override
  String get searchFilters => 'Filtros';

  @override
  String searchFiltersCount(int count) {
    return 'Filtros ($count)';
  }

  @override
  String get searchSortBy => 'Ordenar por';

  @override
  String get searchSortRelevance => 'Mejor coincidencia';

  @override
  String get searchSortPrice => 'Precio más bajo';

  @override
  String get searchSortRating => 'Mejor calificados';

  @override
  String get searchSortNewest => 'Más recientes';

  @override
  String searchItemCount(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count artículos',
      one: '1 artículo',
      zero: 'Sin artículos',
    );
    return '$_temp0';
  }

  @override
  String searchResultCount(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count resultados',
      one: '1 resultado',
      zero: 'Sin resultados',
    );
    return '$_temp0';
  }

  @override
  String searchShowResults(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'Mostrar $count resultados',
      one: 'Mostrar 1 resultado',
      zero: 'Sin resultados',
    );
    return '$_temp0';
  }

  @override
  String get searchLoadFailed =>
      'No se pudieron cargar los resultados. Revisa tu conexión e inténtalo de nuevo.';

  @override
  String get searchNoProducts => 'No se encontraron productos';

  @override
  String searchNoResultsFor(String term) {
    return 'No hay resultados para “$term”';
  }

  @override
  String get searchVisualMatches => 'Coincidencias visuales';

  @override
  String get searchHintGrocery => 'Buscar en la tienda';

  @override
  String get searchHintProducts => 'Buscar productos';

  @override
  String get searchRxBadge => 'Rx';

  @override
  String get searchOtcBadge => 'Sin receta';

  @override
  String get searchPrice => 'Precio';

  @override
  String get searchPriceMin => 'Mín';

  @override
  String get searchPriceMax => 'Máx';

  @override
  String get searchInStockOnly => 'Solo en stock';

  @override
  String get searchReset => 'Restablecer';

  @override
  String get cartAddMoreItems => 'Añadir más artículos';

  @override
  String get cartBackToCarts => 'Volver a tus carritos';

  @override
  String get cartCheckout => 'Pagar';

  @override
  String cartDeliveryIn(String eta) {
    return 'Entrega en $eta';
  }

  @override
  String get cartEmptyBody =>
      'Añade artículos de una tienda de abarrotes, un restaurante o una tienda para empezar.';

  @override
  String get cartEmptyTitle => 'Tus carritos están vacíos';

  @override
  String get cartFeesAtCheckout =>
      'La entrega, la tarifa de servicio, la propina y los códigos promocionales se calculan al pagar.';

  @override
  String cartGoToCheckout(int count, String subtotal) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count artículos',
      one: '1 artículo',
    );
    return '$_temp0 · Pagar · $subtotal';
  }

  @override
  String cartItemsSubtotal(int count, String subtotal) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count artículos',
      one: '1 artículo',
    );
    return '$_temp0 · $subtotal';
  }

  @override
  String get cartKindGrocery => 'Abarrotes';

  @override
  String get cartKindRestaurant => 'Restaurante';

  @override
  String get cartKindShop => 'Tienda';

  @override
  String cartQtyTimes(int qty) {
    return '$qty×';
  }

  @override
  String get cartStartShopping => 'Empezar a comprar';

  @override
  String get cartThisCartEmpty => 'Este carrito está vacío';

  @override
  String get cartYourCarts => 'Tus carritos';

  @override
  String get checkoutAddMore => 'Añadir más';

  @override
  String get checkoutAddressLoadError =>
      'No se pudieron cargar tus direcciones guardadas.';

  @override
  String get checkoutBasketEmpty => 'Esta cesta está vacía.';

  @override
  String get checkoutCalculating => 'Calculando tu total…';

  @override
  String get checkoutChange => 'Cambiar';

  @override
  String get checkoutCustomTipInvalid => 'Ingresa un monto válido.';

  @override
  String checkoutCustomTipMax(String amount) {
    return 'La propina puede ser como máximo $amount.';
  }

  @override
  String get checkoutCustomTipSet => 'Establecer propina';

  @override
  String get checkoutCustomTipTitle => 'Propina personalizada';

  @override
  String get checkoutDeliverTo => 'Entregar a';

  @override
  String get checkoutDeliveryFee => 'Costo de envío';

  @override
  String get checkoutDiscount => 'Descuento';

  @override
  String get checkoutErrorLoadMethodsOffline =>
      'No se pudieron cargar los métodos de pago. Revisa tu conexión.';

  @override
  String checkoutEta(int minutes) {
    return 'Entrega estimada en unos $minutes min';
  }

  @override
  String get checkoutNoAddress =>
      'Aún no hay dirección de entrega. Toca Cambiar para añadir una.';

  @override
  String get checkoutOrderUnpaidTitle => 'Pedido guardado — sin pagar';

  @override
  String get checkoutPayment => 'Pago';

  @override
  String checkoutPaymentProcessing(String orderNumber) {
    return 'El pago de tu pedido $orderNumber todavía se está procesando. Actualizaremos el pedido en cuanto se confirme.';
  }

  @override
  String get checkoutPlaceFailed => 'No se pudo realizar tu pedido.';

  @override
  String get checkoutPlaceOrder => 'Realizar pedido';

  @override
  String checkoutPlaceOrderTotal(String total) {
    return 'Realizar pedido · $total';
  }

  @override
  String checkoutPromoApplied(String code) {
    return '$code aplicado';
  }

  @override
  String checkoutPromoDiscount(String code) {
    return 'Promoción ($code)';
  }

  @override
  String get checkoutPromoHint => 'Ingresa el código promocional';

  @override
  String get checkoutPromoInvalid =>
      'Este código promocional no es válido para este pedido.';

  @override
  String get checkoutPromoTitle => 'Código promocional';

  @override
  String get checkoutQuoteNetworkError =>
      'No se pudo calcular tu total. Revisa tu conexión e inténtalo de nuevo.';

  @override
  String get checkoutRiderTip => 'Propina para el repartidor';

  @override
  String get checkoutRxRequired =>
      'Uno o más artículos necesitan una receta aprobada. Toca para subir una.';

  @override
  String get checkoutServiceFee => 'Tarifa de servicio';

  @override
  String get checkoutSetDeliveryLocation => 'Definir ubicación de entrega';

  @override
  String get checkoutSingleStoreNote =>
      'Pago de una sola tienda — una entrega para tu carrito.';

  @override
  String get checkoutTipOther => 'Otro';

  @override
  String get checkoutTipYourRider => 'Dale propina a tu repartidor';

  @override
  String get checkoutTitle => 'Pago';

  @override
  String get checkoutYourOrder => 'Tu pedido';

  @override
  String get consultBookTitle => 'Reservar consulta';

  @override
  String get consultBookingFailed =>
      'No se pudo reservar la consulta. Inténtalo de nuevo.';

  @override
  String consultButton(String fee) {
    return 'Consultar · $fee';
  }

  @override
  String get consultChatOnlyNote =>
      'Las videollamadas llegarán pronto — esta consulta se realiza por chat.';

  @override
  String get consultMethodsError =>
      'No se pudieron cargar los métodos de pago.';

  @override
  String consultRetryPayment(String fee) {
    return 'Reintentar pago · $fee';
  }

  @override
  String get consultUnpaidSaved =>
      'Tu consulta está reservada pero aún no se ha pagado — toca Reintentar pago para pagarla.';

  @override
  String get doctorAvailableNow => 'Disponible ahora';

  @override
  String get doctorBook => 'Reservar';

  @override
  String get doctorConsult => 'Consultar';

  @override
  String get doctorEmpty =>
      'No hay doctores disponibles para esta especialidad en este momento.';

  @override
  String get doctorEmptyOnline =>
      'No hay doctores en línea para esta especialidad en este momento.';

  @override
  String get doctorFeePrefix => 'Tarifa';

  @override
  String doctorHeroFrom(String fee) {
    return 'desde $fee por consulta';
  }

  @override
  String doctorHeroOnline(int count) {
    return '$count en línea ahora';
  }

  @override
  String get doctorHeroTitle => 'Habla con un doctor';

  @override
  String get doctorHeroVerified => 'Doctores verificados';

  @override
  String get doctorListSubtitle =>
      'Consultas por chat con doctores verificados';

  @override
  String get doctorListTitle => 'Consultar a un doctor';

  @override
  String get doctorLoadError =>
      'No se pudieron cargar los doctores. Revisa tu conexión e inténtalo de nuevo.';

  @override
  String get doctorNextPrefix => 'Siguiente:';

  @override
  String get doctorOnlineNow => 'En línea ahora';

  @override
  String get doctorSpecialtyChild => 'Pediatría';

  @override
  String get doctorSpecialtyDental => 'Dental';

  @override
  String get doctorSpecialtyGeneral => 'General';

  @override
  String get doctorSpecialtyMental => 'Salud mental';

  @override
  String get doctorSpecialtySkinHair => 'Piel y cabello';

  @override
  String get doctorSpecialtyWomens => 'Salud de la mujer';

  @override
  String get doctorUnavailable => 'No disponible';

  @override
  String get doctorVerifiedNote =>
      'Todos los doctores están verificados. Obtén una receta digital que puedes usar en la app.';

  @override
  String doctorYearsExp(int years) {
    String _temp0 = intl.Intl.pluralLogic(
      years,
      locale: localeName,
      other: '$years años de exp.',
      one: '1 año de exp.',
    );
    return '$_temp0';
  }

  @override
  String get labAddAddress => 'Añadir dirección';

  @override
  String get labAdded => 'Añadido';

  @override
  String get labAvailableSlots => 'Horarios disponibles';

  @override
  String get labBookFailed =>
      'No se pudo reservar tu horario. Inténtalo de nuevo.';

  @override
  String get labBooked =>
      'Análisis reservado. Un flebotomista te visitará en el horario que elegiste.';

  @override
  String get labCatalogSubtitle => 'Toma de muestra a domicilio';

  @override
  String get labCatalogTitle => 'Reservar un análisis';

  @override
  String labChooseSlotCount(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'Elegir horario · $count análisis',
      one: 'Elegir horario · 1 análisis',
    );
    return '$_temp0';
  }

  @override
  String get labCollectionAddress => 'Dirección de toma de muestra';

  @override
  String get labEmptyCatalog => 'No hay análisis disponibles por ahora.';

  @override
  String get labHomeCollectionBody =>
      'Un flebotomista te visita en el horario que elijas.';

  @override
  String get labHomeCollectionTitle => 'Toma de muestra a domicilio gratis';

  @override
  String get labIndividualTests => 'Análisis individuales';

  @override
  String get labLoadError =>
      'No se pudieron cargar los análisis. Revisa tu conexión e inténtalo de nuevo.';

  @override
  String get labNoAddresses => 'Aún no hay direcciones guardadas.';

  @override
  String get labNoFasting => 'Sin ayuno';

  @override
  String labNoResults(String query) {
    return 'Ningún análisis coincide con \"$query\".';
  }

  @override
  String labParameters(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count parámetros',
      one: '1 parámetro',
    );
    return '$_temp0';
  }

  @override
  String get labPopularPackages => 'Paquetes populares';

  @override
  String labReportIn(String time) {
    return 'Resultado $time';
  }

  @override
  String get labSearchHint => 'Buscar análisis, ej. hemograma, tiroides…';

  @override
  String labSlotLabel(String day, String time) {
    return '$day · $time';
  }

  @override
  String get labSlotPassed => 'Ese horario ya pasó. Elige otro.';

  @override
  String get labSlotTitle => 'Elegir un horario';

  @override
  String get labStepLoadError =>
      'No se pudieron cargar tus direcciones y métodos de pago.';

  @override
  String get patientAddFailed =>
      'No se pudo añadir a esta persona. Inténtalo de nuevo.';

  @override
  String get patientAddMember => 'Añadir miembro';

  @override
  String get patientAddTitle => 'Añadir familiar';

  @override
  String get patientMyself => 'Yo mismo';

  @override
  String get patientName => 'Nombre';

  @override
  String get patientNameHint => 'Nombre completo';

  @override
  String get patientRelation => 'Relación';

  @override
  String get patientRelationChild => 'Hijo/a';

  @override
  String get patientRelationOther => 'Otro';

  @override
  String get patientRelationParent => 'Padre/Madre';

  @override
  String get patientRelationSpouse => 'Cónyuge';

  @override
  String get patientWhoFor => '¿Para quién es esto?';

  @override
  String get payRefunded => 'Este pago fue reembolsado.';

  @override
  String get payStillProcessing => 'Tu pago todavía se está procesando.';

  @override
  String get payWith => 'Pagar con';

  @override
  String get rxApproveAndPay => 'Aprobar y pagar';

  @override
  String get rxDropzoneBody => 'Foto clara o PDF · JPG, PNG · hasta 10 MB';

  @override
  String get rxExpiredBody => 'Sube una nueva receta para pedir de nuevo.';

  @override
  String get rxExpiredTitle => 'Esta receta ha caducado';

  @override
  String get rxFiles => 'Archivos';

  @override
  String rxFilesAdded(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count archivos añadidos',
      one: '1 archivo añadido',
    );
    return '$_temp0';
  }

  @override
  String rxFilesCount(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count archivos',
      one: '1 archivo',
    );
    return '$_temp0';
  }

  @override
  String rxForPatient(String name) {
    return 'Para $name';
  }

  @override
  String get rxGallery => 'Galería';

  @override
  String get rxHow1Body => 'Toma una foto o adjunta un archivo de tu doctor.';

  @override
  String get rxHow2Body =>
      'Un farmacéutico certificado revisa la dosis y confirma el precio.';

  @override
  String get rxHow2Title => 'El farmacéutico la revisa';

  @override
  String get rxHow3Body =>
      'Te enviamos la cotización — la apruebas antes de preparar tu pedido.';

  @override
  String get rxHow4Body => 'Entrega discreta en tu dirección.';

  @override
  String get rxHow4Title => 'Entregado en tu puerta';

  @override
  String get rxHowItWorks => 'Cómo funciona';

  @override
  String get rxListEmptyBody =>
      'Sube una receta y un farmacéutico la revisará y te enviará una cotización.';

  @override
  String get rxListEmptyTitle => 'Aún no hay recetas';

  @override
  String rxListItemTitle(String id) {
    return 'Receta #$id';
  }

  @override
  String get rxListTitle => 'Mis recetas';

  @override
  String get rxLoadError =>
      'No se pudieron cargar tus recetas. Revisa tu conexión e inténtalo de nuevo.';

  @override
  String get rxPayStartFailed =>
      'No se pudo iniciar el pago. Inténtalo de nuevo.';

  @override
  String get rxPaymentConfirmed =>
      'Pago confirmado. Tu pedido de farmacia está en camino.';

  @override
  String get rxPharmacistQuote => 'Cotización del farmacéutico';

  @override
  String get rxPrivacyNote =>
      'Tu receta es privada. Solo el farmacéutico asignado puede verla.';

  @override
  String rxQuoteAmount(String amount) {
    return 'Cotización: $amount';
  }

  @override
  String get rxRejectedTitle => 'No se pudo completar';

  @override
  String get rxSendToPharmacist => 'Enviar al farmacéutico';

  @override
  String get rxStatusApproved => 'Confirmada';

  @override
  String get rxStatusExpired => 'Caducada';

  @override
  String get rxStatusLoadError => 'No se pudo cargar esta receta.';

  @override
  String get rxStatusQuoted => 'Cotización lista';

  @override
  String get rxStatusRejected => 'Rechazada';

  @override
  String get rxStatusSubmitted => 'Enviada';

  @override
  String get rxStatusTitle => 'Estado de la receta';

  @override
  String get rxStatusUnderReview => 'El farmacéutico la está revisando';

  @override
  String get rxStepApprovedBody => 'Preparando tu pedido para la entrega.';

  @override
  String get rxStepQuotedBody => 'Aprueba y paga para confirmar tu pedido.';

  @override
  String get rxStepReviewBody => 'Verificando la dosis y disponibilidad.';

  @override
  String get rxStepSubmittedBody => 'Un farmacéutico la revisará en breve.';

  @override
  String get rxSubmitFailed =>
      'No se pudo enviar tu receta. Inténtalo de nuevo.';

  @override
  String get rxTakePhoto => 'Tomar foto';

  @override
  String get rxUploadCta => 'Subir una receta';

  @override
  String get rxUploadSubtitle => 'Revisada por un farmacéutico certificado';

  @override
  String get rxUploadTitle => 'Pedir con receta';

  @override
  String get rxUploadYourRx => 'Sube tu receta';

  @override
  String get rxViewMyOrders => 'Ver mis pedidos';

  @override
  String get rxViewOrder => 'Ver pedido';

  @override
  String labConfirmBooking(String total) {
    return 'Confirmar reserva · $total';
  }

  @override
  String get trackingUnpaidTitle => 'Pago no completado';

  @override
  String get trackingUnpaidBody =>
      'Tu pedido está guardado pero aún no se ha pagado.';

  @override
  String get trackingPayNow => 'Pagar ahora';

  @override
  String get trackingPaymentReceived => 'Pago recibido.';

  @override
  String get trackingChooseMethod => 'Elegir un método de pago';

  @override
  String get homeSetDeliveryLocation => 'Definir ubicación de entrega';

  @override
  String get homeDeliverTo => 'Entregar a';

  @override
  String get homeNotifications => 'Notificaciones';

  @override
  String get homeSearchEverything => 'Buscar todo';

  @override
  String get homeSnapToShop => 'Foto y compra';

  @override
  String get homeWhatDoYouNeed => '¿Qué necesitas?';

  @override
  String get homePopularNearYou => 'Popular cerca de ti';

  @override
  String get homeOrderAgain => 'Volver a pedir';

  @override
  String get homeMyOrders => 'Mis pedidos';

  @override
  String homeDeliveryFeeAmount(String amount) {
    return 'Entrega $amount';
  }

  @override
  String get homeLoadFailedTitle => 'No pudimos cargar tu inicio';

  @override
  String get homeLoadFailedBody =>
      'Revisa tu conexión a internet e inténtalo de nuevo.';

  @override
  String get homeEmptyNoLocationTitle => 'Define tu ubicación de entrega';

  @override
  String get homeEmptyNoLocationBody =>
      'Dinos dónde estás y te mostraremos tiendas y productos que puedan llegar a ti.';

  @override
  String get homeEmptyNoStoresTitle => 'No hay tiendas cerca';

  @override
  String get homeEmptyNoStoresBody =>
      'Nada entrega en esta zona por ahora. Vuelve pronto o prueba con otra dirección.';

  @override
  String get homeEmptyChooseLocation => 'Elegir ubicación';

  @override
  String get homeChangeLocation => 'Cambiar ubicación de entrega';

  @override
  String get homeThisAddress => 'esta dirección';

  @override
  String get homeNoCoverageTitle => 'Todavía no entregamos aquí';

  @override
  String homeNoCoverageBody(String location) {
    return 'Todavía no entregamos en $location. Elige una dirección en una zona que cubrimos.';
  }

  @override
  String homeNoCoverageBodyBrand(String app, String location) {
    return '$app todavía no entrega en $location. Elige una dirección en una zona que cubrimos.';
  }

  @override
  String get homeModuleGrocery => 'Abarrotes';

  @override
  String get homeModulePharmacy => 'Farmacia';

  @override
  String get homeModuleShops => 'Tiendas';

  @override
  String get homeModuleParcel => 'Enviar un paquete';

  @override
  String get homeModuleFoodSubtitle => 'Restaurantes cerca de ti';

  @override
  String get homeModuleGrocerySubtitle => 'Frescos y necesidades diarias';

  @override
  String get homeModulePharmacySubtitle => 'Medicinas y bienestar';

  @override
  String get homeModuleShopsSubtitle => 'Todo lo demás';

  @override
  String get homeModuleParcelSubtitle => 'Envía un paquete por la ciudad';

  @override
  String get homeComingSoon => 'Próximamente';

  @override
  String get homeModuleComingSoonBody =>
      'Este servicio aún no está disponible en tu zona.';

  @override
  String homeModuleOnTheWay(String module) {
    return '$module está en camino';
  }

  @override
  String get homeAddressNeedsPin =>
      'Esta dirección necesita una ubicación en el mapa. Agrégala de nuevo.';

  @override
  String get homeNoSavedAddresses =>
      'Aún no hay direcciones guardadas. Añade una para empezar.';

  @override
  String get homeAddNewAddress => 'Añadir nueva dirección';

  @override
  String get homeAddressDefault => 'Predeterminada';

  @override
  String get homeAddressActive => 'Activa';

  @override
  String get homeCartOutOfZoneTitle =>
      'Algunas cestas no se pueden entregar aquí';

  @override
  String homeCartOutOfZoneBody(String stores) {
    return '$stores no entrega en tu nueva dirección. ¿Quitar estos artículos de tu carrito?';
  }

  @override
  String get homeCartOutOfZoneKeep => 'Conservar por ahora';

  @override
  String get homeCartOutOfZoneRemove => 'Quitar';

  @override
  String get grocerySearchHint => 'Buscar en la tienda';

  @override
  String get grocerySearchProducts => 'Buscar productos';

  @override
  String groceryStoreName(String app) {
    return '$app Abarrotes';
  }

  @override
  String groceryDeliveryIn(String eta) {
    return 'Entrega en $eta';
  }

  @override
  String get groceryChange => 'Cambiar';

  @override
  String get groceryShopByCategory => 'Comprar por categoría';

  @override
  String get groceryHighlightsTitle => 'Destacados de la semana';

  @override
  String get groceryBrandAisleTitle => 'Selección fresca';

  @override
  String get groceryBestSellers => 'Más vendidos cerca de ti';

  @override
  String get groceryFreeDeliveryUnlocked => 'Tienes entrega gratis';

  @override
  String groceryAddForFreeDelivery(String amount) {
    return 'Añade $amount para entrega gratis';
  }

  @override
  String groceryItemCount(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count artículos',
      one: '1 artículo',
    );
    return '$_temp0';
  }

  @override
  String get groceryAisleEmpty => 'Aún no hay productos en este pasillo.';

  @override
  String get groceryAisleLoadFailed =>
      'No pudimos cargar este pasillo. Revisa tu conexión e inténtalo de nuevo.';

  @override
  String grocerySearchIn(String category) {
    return 'Buscar en $category';
  }

  @override
  String get pharmacySearchHint => 'Buscar medicinas y productos de salud';

  @override
  String get pharmacyRxTitle => 'Pedir con receta';

  @override
  String get pharmacyRxBody =>
      'Sube tu receta — un farmacéutico certificado la prepara y entrega.';

  @override
  String get pharmacyMyPrescriptions => 'Mis recetas';

  @override
  String get pharmacyFindMedicine => 'Buscar un medicamento';

  @override
  String get pharmacyConsultDoctor => 'Consultar a un doctor';

  @override
  String get pharmacyBookLabTest => 'Reservar un análisis';

  @override
  String get pharmacyShopByNeed => 'Comprar por necesidad de salud';

  @override
  String get pharmacyWellness => 'Esenciales de bienestar';

  @override
  String get pharmacyVitamins => 'Vitaminas y suplementos';

  @override
  String get pharmacyColdFlu => 'Cuidado para resfriado y gripe';

  @override
  String get pharmacyPainRelief => 'Alivio del dolor';

  @override
  String get pharmacyAssuranceTitle => 'Medicinas genuinas.';

  @override
  String get pharmacyAssuranceBody =>
      'Cada pedido es verificado por un farmacéutico certificado.';

  @override
  String get shopsSearchHint => 'Buscar productos y marcas';

  @override
  String get shopsCategories => 'Categorías';

  @override
  String get shopsTopStores => 'Tiendas destacadas';

  @override
  String get shopsAllShops => 'Todas las tiendas';

  @override
  String get shopsNoneNearby => 'Aún no hay tiendas cerca';

  @override
  String get shopsLoadFailed =>
      'No pudimos cargar las tiendas. Revisa tu conexión e inténtalo de nuevo.';

  @override
  String get parcelSubtitle => 'Mensajería de puerta a puerta';

  @override
  String get parcelTrackLast => 'Revisa tu último paquete';

  @override
  String get parcelChooseVehicle => 'Elegir un vehículo';

  @override
  String get parcelPackageDetails => 'Detalles del paquete';

  @override
  String get parcelPickupFrom => 'Recoger en';

  @override
  String get parcelPickupFromTitle => 'Recoger en';

  @override
  String get parcelLocatingPickup => 'Buscando tu ubicación…';

  @override
  String get parcelAddPickup => 'Añadir una dirección de recogida';

  @override
  String get parcelDropOffAt => 'Entregar en';

  @override
  String get parcelDropOffTitle => 'Entregar en';

  @override
  String get parcelAddDestination => 'Añadir una dirección de destino';

  @override
  String get parcelContents => 'Contenido';

  @override
  String get parcelContentsHint => 'Documentos, comida, electrónicos…';

  @override
  String get parcelEstFare => 'Tarifa estimada';

  @override
  String parcelDistanceKm(String distance) {
    return '$distance km';
  }

  @override
  String parcelDistanceMi(String distance) {
    return '$distance mi';
  }

  @override
  String get parcelFindCourier => 'Buscar un mensajero';

  @override
  String get parcelPhotoUploadFailed =>
      'No pudimos subir la foto. Quítala o inténtalo de nuevo.';

  @override
  String get parcelRequestFailed =>
      'No se pudo solicitar un mensajero. Inténtalo de nuevo.';

  @override
  String get parcelAddressSearchFailed =>
      'La búsqueda de dirección falló. Revisa tu conexión e inténtalo de nuevo.';

  @override
  String get parcelVehicleBike => 'Bicicleta';

  @override
  String get parcelVehicleCar => 'Auto';

  @override
  String get parcelVehicleVan => 'Camioneta';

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
  String get parcelCategoryDocuments => 'Documentos';

  @override
  String get parcelCategoryFood => 'Comida';

  @override
  String get parcelCategoryElectronics => 'Electrónicos';

  @override
  String get parcelCategoryClothing => 'Ropa';

  @override
  String get parcelCategoryGifts => 'Regalos';

  @override
  String get parcelCategoryOther => 'Otro';

  @override
  String get parcelWhatSending => '¿Qué estás enviando?';

  @override
  String get parcelDescribeContents => 'Describe el contenido';

  @override
  String get parcelDescribeHint =>
      'ej. 2 sobres sellados con papeles legales, mantener en posición vertical.';

  @override
  String get parcelApproxWeight => 'Peso aproximado';

  @override
  String get parcelDeclaredValue => 'Valor declarado';

  @override
  String get parcelHandling => 'Manejo';

  @override
  String get parcelFragileTitle => 'Frágil — manejar con cuidado';

  @override
  String get parcelFragileBody =>
      'Se le indica al mensajero mantenerlo vertical y seguro.';

  @override
  String get parcelAddPhoto => 'Añadir una foto';

  @override
  String get parcelSaveDetails => 'Guardar detalles';

  @override
  String get parcelStatusSearching => 'Estamos buscándote un mensajero';

  @override
  String get parcelStatusAssigned => 'Un mensajero está en camino';

  @override
  String get parcelStatusPickedUp => 'Tu paquete ha sido recogido';

  @override
  String get parcelStatusDelivered => 'Tu paquete fue entregado';

  @override
  String get parcelStatusCancelled => 'Esta solicitud fue cancelada';

  @override
  String get parcelStatusLoadFailed => 'No pudimos cargar esta solicitud';

  @override
  String get parcelSearchingBody =>
      'Recibirás una notificación en cuanto un mensajero acepte tu paquete.';

  @override
  String get parcelStatusPullToRefresh =>
      'Desliza hacia abajo para actualizar el estado.';

  @override
  String get parcelStatusStale =>
      'No se pudo actualizar — mostrando el último estado conocido.';

  @override
  String get parcelDropOff => 'Entrega';

  @override
  String get parcelVehicle => 'Vehículo';

  @override
  String get parcelCourier => 'Mensajero';

  @override
  String get parcelFare => 'Tarifa';

  @override
  String get foodRestaurantNotFound =>
      'Este restaurante ya no está disponible.';

  @override
  String get storePausedTitle => 'No está recibiendo pedidos por ahora';

  @override
  String storePausedBody(String store) {
    return '$store ha pausado los nuevos pedidos. Puedes explorar y pedir en cuanto regresen.';
  }

  @override
  String get optStockOutOfStock => 'Agotado';

  @override
  String optStockLeft(int count) {
    return 'Quedan $count';
  }

  @override
  String optStockOnlyLeft(int count, String name) {
    return 'Solo quedan $count de $name';
  }

  @override
  String get optStockLimitTitle => 'Cantidad limitada';

  @override
  String optStockChipOut(String name) {
    return '$name · Agotado';
  }

  @override
  String get hoursOpeningHours => 'Horario de atención';

  @override
  String get hoursShowSchedule => 'Mostrar horario de atención';

  @override
  String get hoursHideSchedule => 'Ocultar horario de atención';

  @override
  String get hoursClosed => 'Cerrado';

  @override
  String get hoursOpen24h => 'Abierto las 24 horas';

  @override
  String get hoursOpenNow => 'Abierto ahora';

  @override
  String get hoursClosedNowTitle => 'Cerrado en este momento';

  @override
  String hoursOpensTodayAt(String time) {
    return 'Abre hoy a las $time';
  }

  @override
  String hoursOpensTomorrowAt(String time) {
    return 'Abre mañana a las $time';
  }

  @override
  String hoursOpensDayAt(String day, String time) {
    return 'Abre el $day a las $time';
  }

  @override
  String get hoursBrowseNote => 'Aún puedes explorar y pedir en cuanto abra.';

  @override
  String hoursTagOpensAt(String time) {
    return 'Abre a las $time';
  }

  @override
  String get hoursTagOpensTomorrow => 'Abre mañana';

  @override
  String hoursTagOpensDay(String day) {
    return 'Abre el $day';
  }

  @override
  String get hoursTagPaused => 'En pausa';

  @override
  String hoursStoreClosedTitle(String store) {
    return '$store está cerrado en este momento';
  }

  @override
  String get hoursAddWhenOpen => 'Puedes añadir artículos en cuanto abra.';

  @override
  String hoursCartClosedNotice(String store) {
    return '$store está cerrado en este momento. Puedes realizar este pedido en cuanto abra.';
  }

  @override
  String hoursCartPausedNotice(String store) {
    return '$store ha pausado los nuevos pedidos. Puedes realizar este pedido en cuanto regresen.';
  }

  @override
  String get hoursCheckoutClosedBody =>
      'Realizar pedido se desbloquea en cuanto abra la tienda.';

  @override
  String get hoursCheckAgain => 'Comprobar de nuevo';

  @override
  String get hoursNoOpenStores => 'No hay tiendas abiertas en este momento';

  @override
  String get screenIncreaseQuantity => 'Aumentar cantidad';

  @override
  String get screenDecreaseQuantity => 'Disminuir cantidad';

  @override
  String screenInCart(int count) {
    return '$count en el carrito';
  }

  @override
  String get screenRx => 'Rx';

  @override
  String get screenOfficialStore => 'Tienda oficial';

  @override
  String get screenStorePaused => 'En pausa';

  @override
  String get screenFreeDeliveryUnlocked => 'Has desbloqueado la entrega gratis';

  @override
  String screenAddMoreForFreeDelivery(String amount) {
    return 'Añade $amount más para entrega gratis';
  }

  @override
  String get screenSoon => 'Pronto';

  @override
  String get screenDismiss => 'Descartar';

  @override
  String screenSlideLabel(int index, int count) {
    return 'Diapositiva $index de $count';
  }

  @override
  String get screenHeaderGreeting => '¿Qué quieres hoy?';

  @override
  String get screenLoadFailedTitle => 'No pudimos cargar esta página';

  @override
  String get screenLoadFailedBody =>
      'Revisa tu conexión a internet e inténtalo de nuevo.';

  @override
  String get screenRefreshFailed =>
      'No se pudo actualizar. Mostrando la última versión guardada.';

  @override
  String get screenNotFoundTitle => 'Esta página no está disponible';

  @override
  String get screenNotFoundBody =>
      'Puede haber terminado o movido. Prueba a buscar en su lugar.';

  @override
  String get screenEmptyTitle => 'Nada aquí todavía';

  @override
  String get screenEmptyBody =>
      'Nada en esta sección entrega en tu zona por ahora.';

  @override
  String get screenBrowseAisle => 'Ver todos los artículos';

  @override
  String get screenSearchCategory => 'Buscar en esta categoría';

  @override
  String get screenListEmpty => 'Nada que mostrar aquí por ahora.';

  @override
  String get screenListLoadFailed => 'No pudimos cargar esta lista.';

  @override
  String get screenListLoadMoreFailed =>
      'No se pudo cargar más. Toca para reintentar.';

  @override
  String get screenNoMatches => 'Ninguna tienda coincide con estos filtros.';

  @override
  String screenEndsIn(String time) {
    return 'Termina en $time';
  }

  @override
  String screenCountdownDays(int count) {
    return '$count d';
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
    return 'Quedan $count';
  }

  @override
  String get screenCopyCode => 'Copiar código';

  @override
  String get screenCopied => 'Copiado';

  @override
  String screenCouponCode(String code) {
    return 'Código $code';
  }

  @override
  String get screenAllAisles => 'Todos los pasillos';

  @override
  String screenMinOrder(String amount) {
    return 'Pedido mín. $amount';
  }

  @override
  String screenExpires(String date) {
    return 'Caduca $date';
  }

  @override
  String get screenViewOrder => 'Ver pedido';

  @override
  String get screenChipOpenNow => 'Abierto ahora';

  @override
  String get screenChipFreeDelivery => 'Entrega gratis';

  @override
  String get screenChipTopRated => 'Mejor calificados';

  @override
  String get screenChipUnder30 => 'Menos de 30 min';

  @override
  String get screenChipOffers => 'Ofertas';

  @override
  String get screenChipNew => 'Nuevo';

  @override
  String screenCouponCopied(String code) {
    return 'Código $code copiado. Lo añadiremos al pagar.';
  }

  @override
  String screenCouponCopiedStore(String code, String store) {
    return 'Código $code copiado. Lo añadiremos cuando pagues en $store.';
  }

  @override
  String get screenPreviewBanner => 'Vista previa — no publicado';

  @override
  String get screenPreviewInvalidTitle =>
      'Este enlace de vista previa ha caducado';

  @override
  String get screenPreviewInvalidBody =>
      'Crea una nueva vista previa desde el Creador de pantallas y escanéala de nuevo.';

  @override
  String reviewPromptTitle(String store) {
    return '¿Qué tal tu pedido de $store?';
  }

  @override
  String get reviewPromptSubtitle =>
      'Tu valoración ayuda a la tienda y a otros clientes.';

  @override
  String get reviewPromptNotNow => 'Ahora no';

  @override
  String get reviewPromptRateItems => 'Valorar también los productos';

  @override
  String get rateItemsTitle => 'Valora los productos';

  @override
  String get rateItemsSubtitle =>
      'Opcional: tus estrellas aparecen en la página de cada producto.';

  @override
  String get orderYourRating => 'Tu valoración';

  @override
  String get orderRatingStore => 'Tienda';

  @override
  String get orderRatingDelivery => 'Entrega';

  @override
  String get cancelReasonTitle => '¿Por qué cancelas?';

  @override
  String get cancelReasonSubtitle =>
      'Esto ayuda a la tienda y a nosotros a mejorar.';

  @override
  String get cancelReasonChangedMind => 'Cambié de opinión';

  @override
  String get cancelReasonOrderedByMistake => 'Pedido por error';

  @override
  String get cancelReasonWrongAddress => 'Dirección de entrega incorrecta';

  @override
  String get cancelReasonTakingTooLong => 'Está tardando demasiado';

  @override
  String get cancelReasonPaymentIssue => 'Problema con el pago';

  @override
  String get cancelReasonFoundElsewhere => 'Encontré una mejor opción';

  @override
  String get cancelReasonOther => 'Otro motivo';

  @override
  String get cancelReasonNoteHint => '¿Algo más que debamos saber? (opcional)';

  @override
  String get cancelReasonNoteRequired => 'Cuéntanos un poco sobre el motivo.';

  @override
  String get ordersPaymentPending => 'Pago pendiente';

  @override
  String get ordersPaymentPendingHint =>
      'Paga para enviar este pedido a la tienda';

  @override
  String get ordersBadgeRefunded => 'Reembolsado';

  @override
  String get ordersBadgePartiallyRefunded => 'Reembolsado parcialmente';

  @override
  String get ordersBadgeCashOnDelivery => 'Pago contra entrega';

  @override
  String get ordersBadgeAwaitingPayment => 'Esperando pago';

  @override
  String ordersRefundedAmount(String amount) {
    return '$amount reembolsado';
  }

  @override
  String ordersCancelledBecause(String reason) {
    return 'Motivo: $reason';
  }

  @override
  String get ordersDownloadReceipt => 'Descargar PDF';

  @override
  String get ordersReceiptFailed =>
      'No se pudo generar el recibo. Inténtalo de nuevo.';

  @override
  String get ordersReceiptPreparing => 'Preparando tu recibo…';

  @override
  String get trackingCancellationTitle => 'Por qué se canceló';

  @override
  String get trackingRejectionTitle => 'Por qué la tienda lo rechazó';

  @override
  String get trackingDeliveryProofTitle => 'Foto de entrega';

  @override
  String get trackingDeliveryProofBody =>
      'Tomada por tu repartidor en la puerta.';

  @override
  String get trackingDeliveryProofFailed => 'No se pudo cargar la foto.';

  @override
  String get trackingHistoryTitle => 'Historial del pedido';

  @override
  String get trackingArrivingSoon => 'Llegando pronto';

  @override
  String get trackingGetHelp => 'Obtener ayuda con este pedido';

  @override
  String get trackingGetHelpHint =>
      'Artículos que faltan, retrasos o problemas de pago';

  @override
  String trackingPaymentRefundedNote(String amount) {
    return 'Se ha reembolsado $amount.';
  }

  @override
  String get helpWhatsApp => 'WhatsApp';

  @override
  String get helpWhatsAppSubtitle => 'Chatea con nosotros';

  @override
  String helpOrderContextTitle(String number) {
    return 'Ayuda con el pedido $number';
  }

  @override
  String get helpOrderContextBody =>
      'Contáctanos abajo y sabremos de qué pedido se trata.';

  @override
  String helpOrderMessage(String number) {
    return 'Hola, necesito ayuda con el pedido $number.';
  }

  @override
  String helpOrderSubject(String number) {
    return 'Pedido $number';
  }

  @override
  String get helpPoliciesTitle => 'Políticas';

  @override
  String get helpRefundPolicy => 'Política de reembolsos';

  @override
  String get helpCookiePolicy => 'Política de cookies';

  @override
  String get chatConsultationTag => 'Consulta médica';

  @override
  String get chatLoadEarlier => 'Cargar mensajes anteriores';

  @override
  String get notificationsRefreshFailed =>
      'No se pudo actualizar. Mostrando lo que teníamos.';

  @override
  String get accountDeleteTitle => 'Eliminar cuenta';

  @override
  String accountDeleteIntro(int days) {
    return 'Tu cuenta se elimina $days días después de que confirmes. Hasta entonces puedes iniciar sesión y cancelar.';
  }

  @override
  String get accountDeleteIntroNow =>
      'Tu cuenta se elimina poco después de que confirmes.';

  @override
  String get accountDeleteWhatGoes => 'Qué eliminamos';

  @override
  String get accountDeleteWhatStays => 'Qué conservamos';

  @override
  String get accountDeleteBlockedTitle => 'Termina esto primero';

  @override
  String accountDeleteWalletWarning(String amount) {
    return 'Tu billetera todavía tiene $amount. Al eliminar tu cuenta renuncias a ese saldo y no podrá reembolsarse después.';
  }

  @override
  String get accountDeleteWalletConsent =>
      'Entiendo que perderé el saldo de mi billetera';

  @override
  String get accountDeleteReasonLabel => '¿Por qué te vas? (opcional)';

  @override
  String accountDeleteTypeToConfirm(String word) {
    return 'Escribe $word para confirmar';
  }

  @override
  String get accountDeleteConfirmWord => 'ELIMINAR';

  @override
  String get accountDeleteButton => 'Eliminar mi cuenta';

  @override
  String get accountDeleteCodeTitle => 'Confirma que eres tú';

  @override
  String accountDeleteCodeBody(String phone) {
    return 'Ingresa el código de 6 dígitos que enviamos a $phone.';
  }

  @override
  String get accountDeleteCodeButton => 'Confirmar y eliminar';

  @override
  String get accountDeletePendingTitle => 'Eliminación programada';

  @override
  String accountDeletePendingBody(String date) {
    return 'Tu cuenta se eliminará el $date. Todavía puedes cambiar de opinión hasta entonces.';
  }

  @override
  String get accountDeleteCancelButton => 'Cancelar eliminación';

  @override
  String get accountDeleteCancelled =>
      'Eliminación cancelada. Tu cuenta sigue activa.';

  @override
  String accountDeleteScheduledToast(String date) {
    return 'Tu cuenta se eliminará el $date. Inicia sesión antes de esa fecha para cancelar.';
  }

  @override
  String get accountDeleteReauthNeeded =>
      'Confirma que eres tú iniciando sesión de nuevo.';

  @override
  String get accountDeletePromptTitle =>
      'Tu cuenta está programada para eliminarse';

  @override
  String accountDeletePromptBody(String date) {
    return 'Se eliminará el $date. ¿Quieres conservarla?';
  }

  @override
  String get accountDeleteKeepButton => 'Conservar mi cuenta';

  @override
  String get accountDeleteContinueButton => 'Continuar con la eliminación';

  @override
  String get settingsSectionAccount => 'Cuenta';

  @override
  String get settingsDeleteAccount => 'Eliminar cuenta';

  @override
  String get settingsSignInMethods => 'Métodos de inicio de sesión';

  @override
  String get authLinkPhoneInUse =>
      'Este número de teléfono pertenece a una cuenta que inicia sesión de otra forma. Inicia sesión con Google o Apple y luego añade el número en Ajustes → Métodos de inicio de sesión.';

  @override
  String get authLinkEmailInUse =>
      'Este correo electrónico pertenece a una cuenta que inicia sesión de otra forma. Inicia sesión de esa forma primero (por ejemplo, con tu número de teléfono) y luego añade Google o Apple en Ajustes → Métodos de inicio de sesión.';

  @override
  String get authLinkConflict =>
      'Ese método de inicio de sesión ya pertenece a otra cuenta con pedidos o dinero. Contacta a soporte para fusionar las dos cuentas.';

  @override
  String get authLinkAlreadyLinked =>
      'Este método de inicio de sesión ya está vinculado a tu cuenta.';

  @override
  String get signInMethodsTitle => 'Métodos de inicio de sesión';

  @override
  String get signInMethodsIntro =>
      'Añade otra forma de iniciar sesión en esta misma cuenta, para que nunca termines con dos cuentas.';

  @override
  String get signInMethodPhone => 'Número de teléfono';

  @override
  String get signInMethodGoogle => 'Google';

  @override
  String get signInMethodApple => 'Apple';

  @override
  String get signInMethodLinked => 'Vinculado';

  @override
  String get signInMethodAdd => 'Añadir';

  @override
  String get signInMethodAdded => 'Método de inicio de sesión añadido.';

  @override
  String get signInMethodPhoneHint =>
      'Número de teléfono con código de país, p. ej. +92 300 1234567';

  @override
  String get signInMethodSendCode => 'Enviar código';

  @override
  String get signInMethodVerify => 'Verificar';

  @override
  String get pushPrimerTitle => 'Entérate dónde está tu pedido';

  @override
  String get pushPrimerBody =>
      'Activa las notificaciones para saber cuándo se confirma tu pedido, cuándo va en camino y cuándo se entrega.';

  @override
  String get pushPrimerAllow => 'Activar notificaciones';

  @override
  String get pushPrimerLater => 'Ahora no';

  @override
  String get routeNotFoundBody =>
      'El enlace puede estar desactualizado. Vuelve al inicio para seguir comprando.';

  @override
  String get routeNotFoundHome => 'Ir al inicio';

  @override
  String cartItemOutOfStock(String title) {
    return '$title está agotado en este momento.';
  }

  @override
  String get catalogAll => 'Todos';

  @override
  String get foodMenuSearchHint => 'Buscar en este menú';

  @override
  String get foodMenuLoadFailed => 'No pudimos cargar el menú.';

  @override
  String foodMenuNoResults(String query) {
    return 'Ningún plato coincide con “$query”';
  }

  @override
  String get foodSoldOut => 'Agotado';

  @override
  String get storeSearchHint => 'Buscar en esta tienda';

  @override
  String storeSearchNoResults(String query) {
    return 'Ningún producto coincide con “$query”';
  }

  @override
  String get promoEnded => 'Esta oferta ha terminado';

  @override
  String promoStartsIn(String time) {
    return 'Comienza en $time';
  }

  @override
  String promoEndsIn(String time) {
    return 'Termina en $time';
  }

  @override
  String get cartIssueUnavailable =>
      'Ya no está disponible — quítalo para pagar';

  @override
  String get cartIssueOutOfStock => 'Agotado — quítalo para pagar';

  @override
  String get cartIssueOptionUnavailable =>
      'Una opción que elegiste ya no está disponible';

  @override
  String cartIssueOnlyLeft(int count) {
    return 'Solo quedan $count — reduce la cantidad';
  }

  @override
  String cartIssuePriceChanged(String price) {
    return 'Precio actualizado (antes $price)';
  }

  @override
  String get cartFixItemsToCheckout =>
      'Corrige los artículos marcados arriba para pagar';

  @override
  String ordersReorderSomeUnavailable(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count artículos ya no están disponibles y se omitieron',
      one: '1 artículo ya no está disponible y se omitió',
    );
    return '$_temp0';
  }

  @override
  String get snapTooManyRequests =>
      'Demasiadas búsquedas seguidas. Espera un minuto e inténtalo de nuevo.';

  @override
  String get snapUnavailableTitle => 'La búsqueda por foto no está disponible';

  @override
  String get snapUnavailableBody => 'Escribe lo que buscas.';

  @override
  String get snapSearchByName => 'Buscar por nombre';

  @override
  String get foodSearchDishes => 'Platos';

  @override
  String engCouponCopied(String code) {
    return 'Código $code copiado — se completará en tu próximo pago';
  }

  @override
  String get engCouponEnded => 'Terminado';

  @override
  String get engCouponExpired => 'Vencido';

  @override
  String engCouponExpires(String date) {
    return 'Válido hasta $date';
  }

  @override
  String engCouponMaxDiscount(String amount) {
    return 'Hasta $amount de descuento';
  }

  @override
  String engCouponMinSpend(String amount) {
    return 'Pedido mín. $amount';
  }

  @override
  String get engCouponReferral => 'Recompensa por invitar';

  @override
  String get engCouponUse => 'Usar';

  @override
  String get engCouponUsed => 'Usado';

  @override
  String get engCouponsEmptyBody =>
      'Los cupones que ganas al invitar amigos, o que te enviamos, aparecen aquí.';

  @override
  String get engCouponsEmptyTitle => 'Aún no tienes cupones';

  @override
  String get engCouponsTitle => 'Mis cupones';

  @override
  String get engFavouriteAdd => 'Añadir a favoritos';

  @override
  String get engFavouriteFailed =>
      'No se pudieron actualizar tus favoritos. Inténtalo de nuevo.';

  @override
  String get engFavouriteRemove => 'Quitar de favoritos';

  @override
  String get engFavouriteSignIn => 'Inicia sesión para guardar favoritos';

  @override
  String get engFavourites => 'Favoritos';

  @override
  String get engFavouritesEmptyItemsBody =>
      'Toca el corazón en cualquier producto para encontrarlo aquí después.';

  @override
  String get engFavouritesEmptyItemsTitle =>
      'Aún no tienes artículos guardados';

  @override
  String get engFavouritesEmptyStoresBody =>
      'Toca el corazón en una tienda o restaurante para tenerlo a mano.';

  @override
  String get engFavouritesEmptyStoresTitle => 'Aún no tienes tiendas guardadas';

  @override
  String get engFavouritesItems => 'Artículos';

  @override
  String get engFavouritesStores => 'Tiendas';

  @override
  String get engPromoSaveFailed =>
      'No se pudo guardar tu configuración de promociones. Inténtalo de nuevo.';

  @override
  String engPromotionShareText(String name, String url) {
    return 'Mira esta oferta: $name\n$url';
  }

  @override
  String get engReferralApplied =>
      '¡Código aplicado! Tu recompensa llega después de que se entregue tu primer pedido.';

  @override
  String get engReferralCodeHint => 'Código de invitación de tu amigo';

  @override
  String get engReferralEarned => 'Ganado';

  @override
  String get engReferralFieldLabel => 'Código de invitación (opcional)';

  @override
  String get engReferralHaveCode => '¿Tienes el código de un amigo?';

  @override
  String engReferralHeadlineReward(String reward) {
    return 'Gana $reward por cada amigo cuyo primer pedido se entregue.';
  }

  @override
  String get engReferralInvited => 'Amigos que se unieron';

  @override
  String engReferralMinOrder(String amount) {
    return 'Su primer pedido debe ser de al menos $amount.';
  }

  @override
  String get engReferralNothing => 'nada';

  @override
  String get engReferralPaused =>
      'Las recompensas por invitar están pausadas por ahora.';

  @override
  String get engReferralRedeemedClosed =>
      'El código de invitación que ingresaste no puede ganar una recompensa.';

  @override
  String get engReferralRedeemedPending =>
      'Ingresaste el código de un amigo — tu recompensa llega después de que se entregue tu primer pedido.';

  @override
  String get engReferralRedeemedRewarded =>
      'Obtuviste tu recompensa por invitar. ¡Gracias por unirte!';

  @override
  String get engReferralRewarded => 'Recompensado';

  @override
  String engReferralShareWithLink(String app, String code, String url) {
    return '¡Únete a $app! Usa mi código $code al registrarte: $url';
  }

  @override
  String engReferralShareWithReward(
      String app, String code, String reward, String url) {
    return '¡Únete a $app y obtén $reward! Usa mi código $code al registrarte: $url';
  }

  @override
  String get engReferralStep3NoRewards =>
      'Las recompensas por invitar vigentes en tu zona se añaden una vez que se entrega su primer pedido.';

  @override
  String engReferralStep3Rewards(String referrer, String referred) {
    return 'Cuando su primer pedido se entregue y se pague, tú recibes $referrer y ellos reciben $referred.';
  }

  @override
  String get engReportBody =>
      'Cuéntanos qué está mal. Nuestro equipo revisa cada reporte.';

  @override
  String get engReportFake => 'Falso o engañoso';

  @override
  String get engReportIrrelevant => 'No trata sobre este producto o tienda';

  @override
  String get engReportNoteHint => 'Añade detalles (opcional)';

  @override
  String get engReportOffensive => 'Ofensivo o abusivo';

  @override
  String get engReportOther => 'Otra cosa';

  @override
  String get engReportPersonalInfo => 'Comparte información personal';

  @override
  String get engReportSend => 'Enviar reporte';

  @override
  String get engReportSignIn => 'Inicia sesión para reportar una reseña';

  @override
  String get engReportSpam => 'Spam o publicidad';

  @override
  String get engReportThanks => 'Gracias — nuestro equipo lo revisará.';

  @override
  String get engReportTitle => 'Reportar reseña';

  @override
  String get engReviewAnonymous => 'Cliente';

  @override
  String engReviewCount(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count reseñas',
      one: '1 reseña',
      zero: 'Sin reseñas',
    );
    return '$_temp0';
  }

  @override
  String get engReviewMore => 'Más';

  @override
  String engReviewPhoto(int index, int count) {
    return 'Foto $index de $count';
  }

  @override
  String get engReviewReport => 'Reportar';

  @override
  String get engReviewReported => 'Reportado';

  @override
  String get engReviewSellerReply => 'Respuesta de la tienda';

  @override
  String get engReviewSortHighest => 'Más alta';

  @override
  String get engReviewSortLowest => 'Más baja';

  @override
  String get engReviewSortNewest => 'Más reciente';

  @override
  String get engReviewSortPhotos => 'Con fotos';

  @override
  String engReviewStarsFilter(int stars) {
    return '$stars estrellas';
  }

  @override
  String engReviewStarsShare(int stars, int count) {
    return '$stars estrellas: $count';
  }

  @override
  String get engReviewsEmpty => 'Aún no hay reseñas';

  @override
  String get engReviewsNoneMatch => 'Ninguna reseña coincide con este filtro.';

  @override
  String engReviewsSeeAll(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'Ver las $count reseñas',
      one: 'Ver 1 reseña',
    );
    return '$_temp0';
  }

  @override
  String get engReviewsTitle => 'Calificaciones y reseñas';

  @override
  String get consultCancelBooking => 'Cancelar reserva';

  @override
  String get consultDoctorNotes => 'Notas del médico';

  @override
  String get consultListEmptyBody =>
      'Reserva un chat con un médico verificado y aparecerá aquí.';

  @override
  String get consultListEmptyTitle => 'Aún no hay consultas';

  @override
  String get consultListLoadError =>
      'No se pudieron cargar tus consultas. Revisa tu conexión e inténtalo de nuevo.';

  @override
  String get consultListTitle => 'Mis consultas';

  @override
  String get consultOpenChat => 'Abrir chat';

  @override
  String consultPayNow(String fee) {
    return 'Pagar ahora · $fee';
  }

  @override
  String get consultPaymentProcessing =>
      'Tu pago aún se está procesando. Tu consulta se abrirá en cuanto se confirme.';

  @override
  String get consultStatusCancelled => 'Cancelada';

  @override
  String get consultStatusCompleted => 'Completada';

  @override
  String get consultStatusInProgress => 'En curso';

  @override
  String get consultStatusPaid => 'Pagada';

  @override
  String get consultStatusPending => 'Esperando pago';

  @override
  String doctorNoResults(String query) {
    return 'Ningún médico coincide con \"$query\".';
  }

  @override
  String get doctorSearchHint => 'Buscar médicos o especialidades';

  @override
  String get labAwaitingPayment => 'Esperando pago';

  @override
  String get labBookingDetailTitle => 'Reserva de laboratorio';

  @override
  String get labBookingsEmptyBody =>
      'Reserva una prueba y un flebotomista recogerá la muestra en tu casa.';

  @override
  String get labBookingsEmptyTitle => 'Aún no hay reservas de laboratorio';

  @override
  String get labBookingsLoadError =>
      'No se pudieron cargar tus reservas de laboratorio. Revisa tu conexión e inténtalo de nuevo.';

  @override
  String get labBookingsTitle => 'Mis reservas de laboratorio';

  @override
  String get labCancelBooking => 'Cancelar reserva';

  @override
  String get labCancelConfirm =>
      '¿Cancelar esta reserva? Cualquier pago se reembolsa.';

  @override
  String get labCancelReason => 'Motivo';

  @override
  String get labCancelled => 'Reserva cancelada.';

  @override
  String get labChangeCutoff =>
      'Las reservas se pueden cambiar o cancelar hasta 2 horas antes de la visita.';

  @override
  String get labInstructions => 'Instrucciones';

  @override
  String get labInstructionsHint =>
      'p. ej. Código de la puerta, en ayunas desde las 8 pm';

  @override
  String get labInstructionsLabel => 'Instrucciones para la visita (opcional)';

  @override
  String get labNoSlots =>
      'No hay horarios de recolección disponibles en los próximos días.';

  @override
  String get labPaid => 'Pago confirmado. Tu reserva está lista.';

  @override
  String labPayWith(String method) {
    return 'Pagar con $method';
  }

  @override
  String get labReschedule => 'Cambiar hora';

  @override
  String labRescheduled(String slot) {
    return 'Reserva movida a $slot.';
  }

  @override
  String get labSlotFull => 'Completo';

  @override
  String get labSlotsLoadError =>
      'No se pudieron cargar los horarios disponibles.';

  @override
  String get labTests => 'Pruebas';

  @override
  String labTimezoneNote(String zone) {
    return 'Los horarios son la hora local del laboratorio ($zone).';
  }

  @override
  String get payCheckAgain => 'Comprobar de nuevo';

  @override
  String get payCheckFailed =>
      'No se pudo comprobar el pago. Inténtalo de nuevo.';

  @override
  String get payCheckLater => 'Lo comprobaré más tarde';

  @override
  String get payProcessingBody =>
      'El proveedor de pagos aún no lo ha confirmado. No pagues de nuevo — actualizaremos esto en cuanto se confirme.';

  @override
  String get payProcessingTitle => 'Procesando pago';

  @override
  String get rxActionFailed => 'Algo salió mal. Inténtalo de nuevo.';

  @override
  String get rxAnyNearbyBody =>
      'La primera farmacia cercana que la revise enviará la cotización.';

  @override
  String get rxAnyNearbyPharmacy => 'Cualquier farmacia cercana';

  @override
  String get rxAwaitingQuote => 'La farmacia está preparando tu cotización.';

  @override
  String get rxCheckoutAdd => 'Añadir';

  @override
  String get rxCheckoutAddPhotos => 'O añade fotos de una nueva receta';

  @override
  String get rxCheckoutNeeded =>
      'Algunos artículos necesitan receta. Toca para adjuntar una.';

  @override
  String get rxCheckoutNeededBody =>
      'Elige una receta que ya hayas subido o añade fotos. La farmacia la revisará antes de preparar tu pedido.';

  @override
  String get rxCheckoutPickerEmpty =>
      'Aún no tienes recetas que puedas usar — añade fotos abajo.';

  @override
  String get rxCheckoutPickerTitle => 'Adjuntar una receta';

  @override
  String rxCheckoutSelected(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count recetas adjuntadas',
      one: '1 receta adjuntada',
    );
    return '$_temp0';
  }

  @override
  String get rxCheckoutUploadFailed =>
      'No se pudieron subir las fotos de tu receta. Inténtalo de nuevo.';

  @override
  String get rxHow3BodyQuote =>
      'La farmacia envía una cotización desde su inventario — pagas como en cualquier pedido.';

  @override
  String get rxHow3Title => 'Revisa la cotización';

  @override
  String get rxLinkedOrders => 'Pedidos';

  @override
  String get rxNotesHint => 'p. ej. Necesito suministro para un mes';

  @override
  String get rxNotesLabel => 'Nota para el farmacéutico (opcional)';

  @override
  String get rxOpenPage => 'Abrir página de la receta';

  @override
  String get rxPickerAwaitingReview => 'Esperando revisión';

  @override
  String get rxQuoteAccepted => 'Pediste a partir de esta cotización.';

  @override
  String get rxQuoteCheckout => 'Revisar y pagar';

  @override
  String get rxQuoteCheckoutTitle => 'Pagar cotización';

  @override
  String get rxQuoteDecline => 'Rechazar cotización';

  @override
  String get rxQuoteDeclineConfirm =>
      '¿Rechazar esta cotización? Aún puedes usar la receta para otros pedidos.';

  @override
  String get rxQuoteDeclined => 'Cotización rechazada.';

  @override
  String get rxQuoteExpired => 'Esta cotización ha vencido.';

  @override
  String get rxQuoteFeesNote => 'El envío y las tarifas se añaden al pagar.';

  @override
  String rxQuoteFrom(String pharmacy) {
    return 'Cotización de $pharmacy';
  }

  @override
  String rxQuoteInsteadOf(String name) {
    return 'En lugar de $name';
  }

  @override
  String get rxQuoteItemsSubtotal => 'Subtotal de artículos';

  @override
  String get rxQuoteNotOpen => 'Esta cotización ya no está abierta.';

  @override
  String get rxQuoteUnavailable => 'No disponible';

  @override
  String rxQuoteUnavailableCount(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count artículos no están disponibles',
      one: '1 artículo no está disponible',
    );
    return '$_temp0';
  }

  @override
  String rxQuoteValidUntil(String date) {
    return 'Abierta hasta $date';
  }

  @override
  String get rxRejectedBody => 'El farmacéutico no pudo aceptar esta receta.';

  @override
  String get rxSendTo => 'Enviar a';

  @override
  String get rxStatusApprovedReusable => 'Aprobada';

  @override
  String get rxStatusPendingReview => 'Esperando revisión';

  @override
  String get rxStepApproved => 'Aprobada';

  @override
  String rxStepApprovedUntil(String date) {
    return 'Úsala para pedidos hasta $date.';
  }

  @override
  String get rxStepQuoteReady => 'Cotización lista';

  @override
  String get rxStepQuoteReadyBody =>
      'Revisa la cotización de la farmacia y paga.';

  @override
  String get rxStepReview => 'Revisión del farmacéutico';

  @override
  String get rxStepUploaded => 'Subida';

  @override
  String get rxStepUploadedBody => 'Hemos recibido tu receta.';

  @override
  String get rxUploadAgain => 'Subir de nuevo';

  @override
  String get rxUsableForOrders =>
      'Puedes usarla para tus próximos pedidos de farmacia';

  @override
  String get rxUsedUp => 'Se ha usado en tantos pedidos como permite';

  @override
  String rxUsesLeft(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count pedidos más',
      one: '1 pedido más',
      zero: 'No quedan pedidos',
    );
    return '$_temp0';
  }

  @override
  String rxValidUntil(String date) {
    return 'Válida hasta $date';
  }

  @override
  String get rxYourFiles => 'Tu receta';

  @override
  String get trackingRiderAtDoor => 'Tu repartidor está en la puerta';

  @override
  String get trackingRiderAtDoorBody =>
      'Por favor, recíbelo para recoger tu pedido.';

  @override
  String get trackingDeliveryFailed => 'No se pudo completar la entrega';

  @override
  String get trackingReturningBody =>
      'Tu repartidor no pudo entregar el pedido. Va de regreso a la tienda — te mantendremos al tanto.';

  @override
  String trackingReturningReason(String reason) {
    return '$reason. El pedido va de regreso a la tienda — te mantendremos al tanto.';
  }

  @override
  String get trackingReturnedTitle => 'Devuelto a la tienda';

  @override
  String get trackingReturnedBody =>
      'El pedido no se pudo entregar y volvió a la tienda. Cualquier pago se reembolsa según nuestra política de reembolsos.';

  @override
  String trackingReturnedReason(String reason) {
    return '$reason. El pedido volvió a la tienda. Cualquier pago se reembolsa según nuestra política de reembolsos.';
  }

  @override
  String get trackingRxChecking => 'La farmacia está revisando tu receta';

  @override
  String get trackingRxCheckingBody =>
      'Confirmarán tu pedido una vez que se apruebe la receta.';

  @override
  String get trackingRxRejected => 'Receta no aceptada';

  @override
  String get trackingRxRejectedBody =>
      'La farmacia no pudo aceptar la receta para este pedido.';

  @override
  String get ordersDeliveryFailed => 'Entrega fallida · regresando a la tienda';

  @override
  String get parcelMyParcels => 'Mis paquetes';

  @override
  String get parcelHistoryTitle => 'Mis paquetes';

  @override
  String get parcelHistoryEmptyTitle => 'Aún no hay paquetes';

  @override
  String get parcelHistoryEmptyBody =>
      'Envía algo por la ciudad y rastréalo aquí.';

  @override
  String get parcelHistoryLoadFailed => 'No pudimos cargar tus paquetes.';

  @override
  String get parcelPayment => 'Pago';

  @override
  String get parcelPayCashPickup => 'Efectivo al recoger';

  @override
  String get parcelPayCashPickupHint => 'Pagas al mensajero cuando lo recoja';

  @override
  String get parcelPayCashDropoff => 'Pago contra entrega';

  @override
  String get parcelPayCashDropoffHint =>
      'El destinatario paga al mensajero en la puerta';

  @override
  String get parcelPayWallet => 'Billetera';

  @override
  String get parcelPayWalletHint =>
      'Se paga ahora desde el saldo de tu billetera';

  @override
  String get parcelPayCard => 'Tarjeta';

  @override
  String get parcelPayCardHint =>
      'Paga ahora — buscamos un mensajero en cuanto se pague';

  @override
  String get parcelReceiver => 'Destinatario';

  @override
  String get parcelReceiverAdd => 'Añade el nombre y teléfono del destinatario';

  @override
  String get parcelReceiverName => 'Nombre del destinatario';

  @override
  String get parcelReceiverPhone => 'Teléfono del destinatario';

  @override
  String get parcelReceiverPhoneRequired =>
      'Añade el teléfono del destinatario — él paga al mensajero';

  @override
  String get parcelReceiverSave => 'Guardar';

  @override
  String get parcelStatusAwaitingPayment => 'Esperando tu pago';

  @override
  String get parcelAwaitingPaymentBody =>
      'Paga para enviar tu paquete; buscamos un mensajero en cuanto se pague.';

  @override
  String get parcelPayNow => 'Pagar ahora';

  @override
  String get parcelPaymentFailed =>
      'El pago no se completó. Inténtalo de nuevo o elige otra forma de pago.';

  @override
  String get parcelStatusReturned =>
      'Tu paquete fue devuelto a la dirección de recogida';

  @override
  String get parcelReturningTitle => 'Tu paquete está regresando';

  @override
  String get parcelReturningBody =>
      'El mensajero no pudo entregarlo y lo está devolviendo a la dirección de recogida.';

  @override
  String parcelFailedReason(String reason) {
    return 'Entrega fallida: $reason';
  }

  @override
  String get parcelCourierAtDoor => 'El mensajero está en el punto de entrega';

  @override
  String get parcelCancel => 'Cancelar solicitud';

  @override
  String get parcelCancelConfirmTitle => '¿Cancelar este paquete?';

  @override
  String get parcelCancelConfirmBody =>
      'El mensajero no lo recogerá. Todo lo que hayas pagado se reembolsa.';

  @override
  String get parcelCancelKeep => 'Conservarlo';

  @override
  String get parcelCancelled => 'Solicitud de paquete cancelada.';

  @override
  String get parcelCancelFailed =>
      'No pudimos cancelar la solicitud. Inténtalo de nuevo.';

  @override
  String get parcelCallCourier => 'Llamar al mensajero';

  @override
  String get parcelStepRequested => 'Solicitado';

  @override
  String get parcelStepAssigned => 'Mensajero asignado';

  @override
  String get parcelStepPickedUp => 'Recogido';

  @override
  String get parcelStepDelivered => 'Entregado';

  @override
  String parcelRefunded(String amount) {
    return 'Se reembolsó $amount.';
  }

  @override
  String get parcelGetHelp => 'Obtener ayuda';

  @override
  String get supportTicketsTitle => 'Mis solicitudes de soporte';

  @override
  String get supportNewTicket => 'Nueva solicitud';

  @override
  String get supportTicketsEmptyTitle => 'Aún no hay solicitudes de soporte';

  @override
  String get supportTicketsEmptyBody =>
      'Pregúntanos sobre un pedido, un paquete, un pago o tu cuenta — te respondemos aquí mismo.';

  @override
  String get supportLoadFailed =>
      'No pudimos cargar esto. Revisa tu conexión e inténtalo de nuevo.';

  @override
  String get supportNewTitle => 'Contactar a soporte';

  @override
  String get supportWhatAbout => '¿De qué se trata?';

  @override
  String get supportMessageLabel => 'Describe el problema';

  @override
  String get supportMessageHint => 'Cuéntanos qué pasó. Las fotos ayudan.';

  @override
  String get supportAddPhoto => 'Añadir foto';

  @override
  String get supportRemovePhoto => 'Quitar foto';

  @override
  String get supportSend => 'Enviar';

  @override
  String get supportSendRequest => 'Enviar solicitud';

  @override
  String get supportMessageTooShort =>
      'Por favor, escribe un poco más para poder ayudarte.';

  @override
  String get supportChooseCategory => 'Elige de qué trata tu solicitud.';

  @override
  String get supportPhotoFailed =>
      'No pudimos subir una foto. Quítala o inténtalo de nuevo.';

  @override
  String get supportSendFailed => 'No pudimos enviar eso. Inténtalo de nuevo.';

  @override
  String supportAboutOrder(String number) {
    return 'Sobre el pedido $number';
  }

  @override
  String supportAboutParcel(String number) {
    return 'Sobre el paquete $number';
  }

  @override
  String get supportReplyHint => 'Escribe una respuesta…';

  @override
  String get supportClose => 'Cerrar';

  @override
  String get supportReopen => 'Reabrir';

  @override
  String get supportClosedNote =>
      'Esta solicitud está cerrada. Reábrela si todavía necesitas ayuda.';

  @override
  String get supportCloseConfirm =>
      '¿Cerrar esta solicitud? Puedes reabrirla después si todavía necesitas ayuda.';

  @override
  String get supportYou => 'Tú';

  @override
  String get supportAgent => 'Soporte';

  @override
  String get supportStatusOpen => 'Esperando a soporte';

  @override
  String get supportStatusPending => 'Soporte respondió';

  @override
  String get supportStatusResolved => 'Resuelto';

  @override
  String get supportStatusClosed => 'Cerrado';

  @override
  String supportMaxPhotos(int count) {
    return 'Puedes añadir hasta $count fotos.';
  }

  @override
  String get helpWriteToUs => 'Escríbenos';

  @override
  String get helpWriteToUsBody =>
      'Envía una solicitud con fotos; te respondemos en la app.';

  @override
  String get helpMyTickets => 'Mis solicitudes de soporte';

  @override
  String get helpMyTicketsBody => 'Tus solicitudes y nuestras respuestas';

  @override
  String helpUnreadReplies(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count respuestas nuevas de soporte',
      one: '1 respuesta nueva de soporte',
    );
    return '$_temp0';
  }

  @override
  String checkoutTaxIncluded(String tax) {
    return 'Incluye $tax';
  }

  @override
  String get navOrders => 'Pedidos';

  @override
  String get errorRequestTimeout =>
      'Esto está tardando demasiado. Revisa tu conexión e inténtalo de nuevo.';

  @override
  String get errorWriteTimeout =>
      'El servidor no respondió a tiempo. Revisa tu conexión. Si estabas haciendo un pedido o pagando, revisa Mis pedidos antes de volver a intentarlo.';

  @override
  String paymentWalletConverted(String amount) {
    return '≈ $amount de tu billetera';
  }

  @override
  String get paymentWalletOtherCurrency =>
      'Tu billetera está en otra moneda y no puede pagar este pedido.';

  @override
  String get checkoutRiderNoteTitle => 'Nota para el repartidor';

  @override
  String get checkoutRiderNoteHint =>
      'Código de la puerta, punto de referencia, dónde dejarlo (opcional)';

  @override
  String get paymentApplePay => 'Apple Pay';

  @override
  String get paymentGooglePay => 'Google Pay';

  @override
  String paymentPaidFromWallet(String amount) {
    return 'Pagado desde la billetera: $amount';
  }

  @override
  String paymentPaidFromWalletConverted(
      String amount, String total, String rate) {
    return 'Pagado desde la billetera: $amount (≈ $total a $rate)';
  }

  @override
  String walletConvertedFrom(String amount) {
    return '$amount convertido';
  }

  @override
  String get patientEditTitle => 'Editar familiar';

  @override
  String get patientSave => 'Guardar';

  @override
  String get patientRemove => 'Quitar de la familia';

  @override
  String get patientSaveFailed =>
      'No se pudo guardar este cambio. Inténtalo de nuevo.';

  @override
  String rxCheckoutLimits(int prescriptions, int files) {
    return 'Hasta $prescriptions recetas y $files fotos o archivos por pedido.';
  }

  @override
  String labPackageTestCount(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count análisis',
      one: '1 análisis',
    );
    return '$_temp0';
  }

  @override
  String labPackageSave(String amount) {
    return 'Ahorra $amount';
  }

  @override
  String labPackageSeparately(String amount) {
    return '$amount si se reserva por separado';
  }

  @override
  String labPackageOverlap(String package) {
    return 'Este paquete comparte análisis con $package. Quita ese primero.';
  }

  @override
  String labIncludedIn(String package) {
    return 'Incluido en $package';
  }

  @override
  String get labIncludedTests => 'Análisis incluidos';

  @override
  String get settingsPushBlockedBySystem =>
      'Desactivadas en los ajustes de tu teléfono. Toca para abrirlos.';

  @override
  String get cardOfficialBadge => 'Oficial';

  @override
  String cardOnlyLeft(int count) {
    return 'Solo quedan $count';
  }

  @override
  String get foodBestsellers => 'Los más vendidos';

  @override
  String get foodMenuIndexTitle => 'Menú';

  @override
  String get foodMenuIndexOpen => 'Ver secciones del menú';

  @override
  String get guestSignInTitle => 'Inicia sesión para disfrutarlo todo';

  @override
  String get guestSignInBody =>
      'Sigue tus pedidos, guarda direcciones y favoritos, y usa tu monedero.';

  @override
  String get guestSignInButton => 'Iniciar sesión o registrarse';

  @override
  String get guestOrdersTitle => 'Aquí verás tus pedidos';

  @override
  String get guestOrdersBody =>
      'Inicia sesión para hacer pedidos, seguirlos en directo y repetirlos con un toque.';

  @override
  String get guestHaveAccount => 'Iniciar sesión';

  @override
  String get checkoutInstructionsTitle => 'Instrucciones de entrega';

  @override
  String get checkoutInstructionLeaveAtDoor => 'Déjalo en mi puerta';

  @override
  String get checkoutInstructionNoDoorbell => 'No toques el timbre';

  @override
  String get checkoutInstructionCallOnArrival => 'Llama al llegar';

  @override
  String get checkoutInstructionLeaveWithSecurity => 'Déjalo en seguridad';

  @override
  String get checkoutSummaryTitle => 'Resumen del pago';

  @override
  String checkoutYouSave(String amount) {
    return 'Ahorras $amount en este pedido';
  }

  @override
  String checkoutSavedTab(String amount) {
    return '¡Ahorraste $amount!';
  }

  @override
  String get ordersRatePrompt => '¿Qué puntuación le das?';

  @override
  String ordersRateStars(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'Puntuar con $count estrellas',
      one: 'Puntuar con 1 estrella',
    );
    return '$_temp0';
  }

  @override
  String get trackingRateHero => '¿Qué tal tu pedido?';

  @override
  String get trackingCopyNumber => 'Copiar número de pedido';

  @override
  String get foodMinOrder => 'Pedido mínimo';

  @override
  String foodAddMoreToOrder(String amount) {
    return 'Añade $amount más para hacer tu pedido';
  }

  @override
  String get cartViewBasket => 'Ver cesta';

  @override
  String cartBelowMinimum(String amount, String store) {
    return 'Añade $amount más para llegar al pedido mínimo de $store';
  }

  @override
  String get storeSortTitle => 'Ordenar';

  @override
  String get storeSortRecommended => 'Recomendado';

  @override
  String get storeSortRating => 'Mejor valorados';

  @override
  String get storeSortEta => 'Entrega más rápida';

  @override
  String get storeSortDistance => 'Más cercanos';

  @override
  String get storeSortNewest => 'Más nuevos';

  @override
  String get storeSortPopular => 'Más populares';

  @override
  String get storeCuisines => 'Cocinas';

  @override
  String get storeListView => 'Vista de lista';

  @override
  String get storeGridView => 'Vista de cuadrícula';

  @override
  String get productShowMore => 'más';

  @override
  String get productOffersTitle => 'Ofertas';

  @override
  String productOfferCode(String code) {
    return 'Código: $code';
  }

  @override
  String get productDeliveryTitle => 'Entrega';

  @override
  String productArrivesIn(String eta) {
    return 'Llega en $eta';
  }

  @override
  String productArrivesInFrom(String eta, String store) {
    return 'Llega en $eta desde $store';
  }

  @override
  String productOrderWithin(int minutes) {
    return 'Pide en $minutes min — la tienda cierra pronto';
  }

  @override
  String get searchFilterSearchHint => 'Buscar en los filtros';

  @override
  String get searchFilterNoMatch => 'Ningún filtro coincide';

  @override
  String get searchRating => 'Valoración';

  @override
  String searchRatingAtLeast(String rating) {
    return '$rating+';
  }

  @override
  String get searchDealsDelivery => 'Ofertas y entrega';

  @override
  String get searchOnSale => 'En oferta';

  @override
  String get searchCategory => 'Categoría';

  @override
  String get searchStore => 'Tienda';

  @override
  String get searchSortPriceLow => 'Precio: de menor a mayor';

  @override
  String get searchSortPriceHigh => 'Precio: de mayor a menor';

  @override
  String searchPriceRange(String min, String max) {
    return 'Los precios van de $min a $max';
  }

  @override
  String get checkoutFarFromAddress => 'Pareces estar lejos de esta dirección';

  @override
  String get checkoutReceiverTitle => 'Datos del destinatario';

  @override
  String get checkoutChangeReceiver => 'Cambiar destinatario';

  @override
  String get checkoutReceiverName => 'Nombre del destinatario';

  @override
  String get checkoutReceiverPhone => 'Teléfono del destinatario';

  @override
  String get checkoutUseMyDetails => 'Usar mis datos';

  @override
  String get checkoutReceiverMissing =>
      'Añade el nombre y el teléfono del destinatario';

  @override
  String get navOffers => 'Ofertas';

  @override
  String get offersSearchHint => 'Buscar ofertas';

  @override
  String get offersEmptyTitle => 'No hay ofertas por ahora';

  @override
  String get offersEmptyBody =>
      'Aquí aparecerán nuevos cupones y ofertas cerca de ti. Vuelve pronto.';

  @override
  String get searchPriceDrop => 'Precio más bajo en 30 días';

  @override
  String get searchSortPopular => 'Más vendidos';

  @override
  String get productLowestIn30Days => 'Precio más bajo en 30 días';

  @override
  String get productSpecsTitle => 'Especificaciones';

  @override
  String productSpecsShowAll(int count) {
    return 'Ver las $count';
  }

  @override
  String get productSpecsShowLess => 'Ver menos';

  @override
  String get productBestSeller => 'Más vendido';

  @override
  String get checkoutUpsellApply => 'Aplicar';

  @override
  String get checkoutDeliveryTimeTitle => 'Hora de entrega';

  @override
  String get checkoutDeliverNow => 'Lo antes posible';

  @override
  String get checkoutDeliverNowClosed => 'La tienda está cerrada ahora';

  @override
  String checkoutDeliverNowEta(int minutes) {
    return 'Unos $minutes min';
  }

  @override
  String get checkoutSchedule => 'Programar';

  @override
  String get checkoutSchedulePick => 'Elige la hora de entrega';

  @override
  String get checkoutScheduleTitle => 'Elige la hora de entrega';

  @override
  String ordersScheduledFor(String slot) {
    return 'Programado · $slot';
  }

  @override
  String get hoursScheduleNote =>
      'Puedes pedir ahora y elegir una hora de entrega para cuando abra.';

  @override
  String get adTag => 'Anuncio';

  @override
  String get screenMinSpend => 'Gasto mín.';

  @override
  String get screenExpiresLabel => 'Vence';

  @override
  String cartStoresSeparate(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count tiendas',
      one: '1 tienda',
    );
    return '$_temp0 · cada una entrega por separado';
  }

  @override
  String get cartClearAll => 'Vaciar todo';

  @override
  String get cartClearAllTitle => '¿Vaciar todos los carritos?';

  @override
  String get cartClearAllBody =>
      'Se quitarán todos los productos de todos los carritos.';

  @override
  String get cartRemoveCart => 'Quitar este carrito';

  @override
  String get cartOptions => 'Opciones del carrito';

  @override
  String get cartAddItems => 'Añadir productos';

  @override
  String cartMinOrderRemaining(String amount, String minimum) {
    return 'Añade $amount más para llegar al mínimo de $minimum';
  }

  @override
  String get cartScheduleLater => 'Programar para más tarde';

  @override
  String get checkoutPayWith => 'Pagar con';

  @override
  String get checkoutReceiver => 'Recibe';

  @override
  String get checkoutAddNote => 'Añadir nota';

  @override
  String get checkoutNoteAdded => 'Nota añadida';

  @override
  String get checkoutVouchers => 'Cupones';

  @override
  String get checkoutAddCode => 'Añadir código';

  @override
  String get checkoutVoucherApplied => 'Aplicado';

  @override
  String get checkoutBestOffer => 'Mejor oferta';

  @override
  String get checkoutYouSaveLabel => 'Ahorras';

  @override
  String get checkoutTotalSavings => 'Ahorro total';

  @override
  String get checkoutOrderTotal => 'Total del pedido';

  @override
  String get checkoutTipDockTitle => 'Alégrale el día a tu repartidor';

  @override
  String get checkoutTipDockBody => 'Toda la propina es para tu repartidor.';

  @override
  String get checkoutHideTips => 'Ocultar propinas';

  @override
  String get checkoutPayWithApplePay => 'Pagar con Apple Pay';

  @override
  String get checkoutPayWithGooglePay => 'Pagar con Google Pay';

  @override
  String get checkoutTipCustom => 'Otra';

  @override
  String get checkoutAddVoucher => 'Añadir un cupón';

  @override
  String get checkoutVoucherHint => 'Introduce un código o elige una oferta';

  @override
  String checkoutYouSaveAmount(String amount) {
    return 'Ahorras $amount';
  }

  @override
  String get addressLabelCurrent => 'Ubicación actual';

  @override
  String get homeAddressOutOfArea => 'Fuera de nuestra zona de entrega';

  @override
  String get homeAddressAddPin => 'Añade un pin para entregar aquí';

  @override
  String get homeAddressDeliveringHere => 'Entregando aquí';

  @override
  String get homeAddressEdit => 'Editar dirección';

  @override
  String get addressBuildingLabel => 'Edificio / torre (opcional)';

  @override
  String get addressBuildingHint => 'Torre Al Noor';

  @override
  String get addressFloorLabel => 'Planta';

  @override
  String get addressFlatLabel => 'Piso / puerta';

  @override
  String get addressMoreDetailsLabel => 'Detalles de la calle (opcional)';

  @override
  String get addressPinTitle => 'Fija el punto de entrega';

  @override
  String get addressPinAdjust => 'Ajustar el pin en el mapa';

  @override
  String get addressPinSet => 'Fijar el pin en el mapa';

  @override
  String get addressPinHelp => 'El repartidor va al punto exacto';

  @override
  String get addressPinConfirm => 'Confirmar ubicación';

  @override
  String get addressStreetDetailsHint => 'Junto a la mezquita, puerta 2';

  @override
  String get walletBalanceHint => 'Se usa al pagar cuando eliges Monedero';

  @override
  String get walletBalanceEmptyHint =>
      'Añade dinero una vez y paga con un toque';

  @override
  String get walletInviteHint => 'Las recompensas llegan a este monedero';

  @override
  String get walletFilterAll => 'Todo';

  @override
  String get walletFilterIn => 'Entradas';

  @override
  String get walletFilterOut => 'Salidas';

  @override
  String get walletFilterEmpty => 'Aún no hay nada aquí';

  @override
  String get walletBalanceAfterHint => 'Saldo tras cada una';

  @override
  String get walletHowTitle => 'Cómo se llena tu monedero';

  @override
  String get walletHowTopUp => 'Recarga';

  @override
  String get walletHowTopUpBody =>
      'Con cualquiera de tus métodos de pago, cuando quieras';

  @override
  String get walletHowRefunds => 'Los reembolsos vuelven aquí';

  @override
  String get walletHowRefundsBody =>
      'Por artículos que faltan y pedidos cancelados';

  @override
  String get walletHowInvites => 'Recompensas por invitar';

  @override
  String get walletHowInvitesBody => 'De amigos que se unen con tu código';

  @override
  String walletBalanceShort(String amount) {
    return 'Saldo $amount';
  }

  @override
  String get walletAmountLabel => 'Importe';

  @override
  String walletTopUpRange(String min, String max) {
    return 'Mín. $min · máx. $max por recarga';
  }

  @override
  String get walletNewBalance => 'Nuevo saldo';

  @override
  String get locationSetupPinHint =>
      'Mueve el mapa para poner el pin en tu puerta.';

  @override
  String get locationSetupStreetHint => 'Busca calle, zona o edificio';

  @override
  String get locationSetupDeliverHere => 'Entregamos aquí';

  @override
  String get locationSetupNotHereTitle => 'Aún no entregamos aquí';

  @override
  String get locationSetupNotHereBody => 'Mueve el pin a la zona sombreada.';

  @override
  String locationSetupGoToZone(String zone) {
    return 'Ir a $zone';
  }

  @override
  String get locationSetupWhereWeDeliver => 'Dónde entregamos';

  @override
  String get locationSetupCurrentShort => 'Ubicación actual';

  @override
  String get locationSetupCurrentHint => 'Lo más preciso para los repartidores';

  @override
  String locationSetupSignInLine(String signIn) {
    return '¿Tienes cuenta? $signIn para usar tus direcciones guardadas';
  }

  @override
  String get locationSetupUseSaved => 'Elegir una dirección guardada';

  @override
  String get locationSetupResults => 'Resultados';

  @override
  String get checkoutDelivery => 'Entrega';

  @override
  String get checkoutPickup => 'Recogida';

  @override
  String get checkoutPickupFrom => 'Recoger en la tienda';

  @override
  String get checkoutPickupNoFee =>
      'Sin gastos de envío. Te avisaremos cuando esté listo.';

  @override
  String get checkoutPickupDirections => 'Cómo llegar';

  @override
  String get checkoutPickupTimeTitle => 'Hora de recogida';

  @override
  String get trackingReadyToCollect => 'Listo para recoger';

  @override
  String get trackingCollectFrom => 'Lo recogerás en';

  @override
  String trackingShowOrderNumber(String number) {
    return 'Muestra el pedido $number en el mostrador';
  }

  @override
  String get walletPayInStore => 'Pagar en tienda';

  @override
  String get walletPayInStoreHint =>
      'Muestra un código en el mostrador de una tienda Taste Track';

  @override
  String get walletPayInStoreTitle => 'Muestra esto en el mostrador';

  @override
  String get walletPayInStoreBody =>
      'El cajero lo escanea para añadir la compra a tu cuenta y cobrarla de tu monedero. Solo funciona una vez.';

  @override
  String walletPayInStoreExpires(String time) {
    return 'Nuevo código en $time';
  }

  @override
  String get walletPayInStoreNewCode => 'Obtener un código nuevo';

  @override
  String get loadErrorOfflineTitle => 'Sin conexión';

  @override
  String get loadErrorOfflineBody =>
      'Revisa tu conexión a internet e inténtalo de nuevo.';

  @override
  String get loadErrorFailedBody =>
      'No pudimos cargar esto. Inténtalo de nuevo en un momento.';

  @override
  String get loadErrorInlineTitle => 'No se pudo cargar';

  @override
  String get loadErrorInlineOfflineBody => 'Revisa tu conexión.';

  @override
  String get loadErrorInlineFailedBody => 'Inténtalo de nuevo.';

  @override
  String get loadErrorMore => 'No se pudo cargar más';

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
