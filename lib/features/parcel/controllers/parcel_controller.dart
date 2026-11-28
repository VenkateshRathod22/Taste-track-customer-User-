import 'dart:typed_data';

import 'package:geolocator/geolocator.dart';
import 'package:get/get.dart';
import 'package:shared_preferences/shared_preferences.dart';

import '../../../core/config/app_config_controller.dart';
import '../../../core/i18n/l10n.dart';
import '../../../core/location/models/place_models.dart';
import '../../../core/location/places_repository.dart';
import '../../../core/money/money.dart';
import '../../../core/network/api_exception.dart';
import '../../../core/payments/models/wallet_charge.dart';
import '../data/parcel_repository.dart';
import '../models/parcel_content_category.dart';
import '../models/parcel_quote.dart';
import '../models/parcel_vehicle.dart';
import '../models/parcel_weight_bracket.dart';
import '../../../core/location/current_position.dart';

class ParcelController extends GetxController {
  /// Where the courier collects the package. Starts at the device location;
  /// the customer can change it from the route card.
  final pickup = Rxn<ResolvedPlace>();
  final isLocatingPickup = false.obs;
  final dropoff = Rxn<ResolvedPlace>();
  final vehicle = ParcelVehicle.bike.obs;
  final contents = RxnString();
  final isRequesting = false.obs;
  final errorMessage = ''.obs;
  final isQuoting = false.obs;
  final previewDistanceKm = 0.0.obs;
  final previewFare = 0.0.obs;
  final quote = Rxn<ParcelQuote>();

  /// Currency and formatted fare of the live preview (the pickup market's).
  final previewCurrency = RxnString();
  final previewFareLabel = RxnString();

  /// How the fare is paid: `cash_sender`, `cash_receiver`, `wallet`, `card`
  /// (only the ones the market offers — [paymentMethods]).
  final paymentMethod = 'cash_sender'.obs;
  final paymentMethods =
      <String>['cash_sender', 'cash_receiver', 'wallet', 'card'].obs;

  /// The server's preview of paying the fare from the wallet (it converts
  /// across currencies); null until a preview arrives.
  final walletCharge = Rxn<WalletCharge>();

  /// The wallet option can be picked: the preview says it covers the fare
  /// (never the balance compared with the fare directly). Without a preview
  /// the server decides at booking.
  bool get walletUsable => walletCharge.value?.sufficient ?? true;

  /// Who receives it; the phone is required when the receiver pays cash.
  final receiverName = RxnString();
  final receiverPhone = RxnString();

  /// The customer's most recent request (persisted), so they can come back
  /// to its status after leaving the confirmation screen.
  final lastRequestId = RxnInt();

  // Package details (bottom sheet state).
  final contentCategory = Rxn<ParcelContentCategory>();
  final contentDescription = RxnString();
  final weightBracket = Rxn<ParcelWeightBracket>();
  final declaredValue = RxnDouble();
  final fragile = false.obs;
  final photoBytes = Rxn<Uint8List>();

  /// Per account: cleared on sign-out (AuthRepository) so the next customer
  /// doesn't get this one's "track your parcel" shortcut.
  static const lastRequestKey = 'parcel_last_request_id';

  PlacesRepository get _places => Get.find<PlacesRepository>();
  ParcelRepository get _parcel => Get.find<ParcelRepository>();

  bool get canRequest =>
      pickup.value != null &&
      dropoff.value != null &&
      !isRequesting.value &&
      !needsReceiverPhone &&
      (paymentMethod.value != 'wallet' || walletUsable);

  /// The receiver pays the courier, so the courier must be able to call them.
  bool get needsReceiverPhone =>
      paymentMethod.value == 'cash_receiver' &&
      (receiverPhone.value ?? '').trim().isEmpty;

  /// The live fare in the pickup market's currency.
  String formattedFare() {
    final created = quote.value;
    if (created != null) return created.formattedFare;
    final label = previewFareLabel.value;
    if (label != null && label.isNotEmpty) return label;
    final code = previewCurrency.value;
    return Money.format(fare,
        currency: code == null ? null : CurrencyFormat.resolve(code));
  }

  void selectPaymentMethod(String method) => paymentMethod.value = method;

  void setReceiver({String? name, String? phone}) {
    receiverName.value = (name ?? '').trim().isEmpty ? null : name!.trim();
    receiverPhone.value = (phone ?? '').trim().isEmpty ? null : phone!.trim();
  }

  double get distanceKm => quote.value?.distanceKm ?? previewDistanceKm.value;

  double get fare => quote.value?.fare ?? previewFare.value;

  /// Short label shown on the parcel screen's "Contents" row once the
  /// package details sheet has been filled in.
  String? packageSummary(AppLocalizations l10n) {
    final category = contentCategory.value;
    if (category == null) return null;

    final parts = <String>[category.label(l10n)];
    final weight = weightBracket.value;
    if (weight != null) parts.add(weight.label(l10n));
    return parts.join(' · ');
  }

  @override
  void onInit() {
    super.onInit();
    everAll([pickup, dropoff, vehicle], (_) {
      // A quote is for one route and vehicle: changing either makes it
      // stale, so the screen falls back to the live preview.
      quote.value = null;
      _refreshPreview();
    });
    _locatePickup();
    _restoreLastRequest();
  }

  void setPickup(ResolvedPlace place) => pickup.value = place;

  void setDropoff(ResolvedPlace place) {
    dropoff.value = place;
  }

  void clearDropoff() => dropoff.value = null;

  void selectVehicle(ParcelVehicle value) => vehicle.value = value;

  void setContents(String value) =>
      contents.value = value.trim().isEmpty ? null : value.trim();

  void setContentCategory(ParcelContentCategory category) =>
      contentCategory.value = category;

  void setContentDescription(String value) =>
      contentDescription.value = value.trim().isEmpty ? null : value.trim();

  void setWeightBracket(ParcelWeightBracket bracket) =>
      weightBracket.value = bracket;

  void setDeclaredValue(double? value) => declaredValue.value = value;

  void toggleFragile() => fragile.value = !fragile.value;

  void setPhoto(Uint8List bytes) => photoBytes.value = bytes;

  void clearPhoto() => photoBytes.value = null;

  /// Folds the package-details sheet fields into the free-text `contents`
  /// string for the courier (in English, the back office's language).
  /// Weight, declared value and photo are also sent as their own fields.
  void savePackageDetails() {
    final category = contentCategory.value;
    if (category == null) return;

    final parts = <String>[category.apiLabel];
    if (weightBracket.value != null) parts.add(weightBracket.value!.apiLabel);
    if (contentDescription.value != null) parts.add(contentDescription.value!);
    if (fragile.value) parts.add('Fragile');

    final joined = parts.join(' · ');
    contents.value = joined.length > 255 ? joined.substring(0, 255) : joined;
  }

  /// Fills [pickup] from the device location. Silent on failure — the
  /// route card then asks the customer to set it by hand.
  Future<void> _locatePickup() async {
    if (pickup.value != null) return;
    isLocatingPickup.value = true;
    try {
      final serviceEnabled = await Geolocator.isLocationServiceEnabled();
      if (!serviceEnabled) return;

      var permission = await Geolocator.checkPermission();
      if (permission == LocationPermission.denied) {
        permission = await Geolocator.requestPermission();
      }
      if (permission == LocationPermission.denied ||
          permission == LocationPermission.deniedForever) {
        return;
      }

      final position = await currentPosition();
      final place =
          await _places.reverseGeocode(position.latitude, position.longitude);
      // Don't overwrite an address the customer picked meanwhile.
      pickup.value ??= place;
    } catch (_) {
      // Leave pickup unset; the customer can choose it manually.
    } finally {
      isLocatingPickup.value = false;
    }
  }

  /// Bumped per preview request so a slow older answer (an earlier route
  /// or vehicle) can't overwrite the latest one.
  int _previewSeq = 0;

  Future<void> _refreshPreview() async {
    final seq = ++_previewSeq;
    final pickupPlace = pickup.value;
    final dropoffPlace = dropoff.value;
    if (pickupPlace == null || dropoffPlace == null) {
      previewDistanceKm.value = 0;
      previewFare.value = 0;
      isQuoting.value = false;
      return;
    }

    isQuoting.value = true;
    try {
      final result = await _parcel.quote(
        pickupLat: pickupPlace.lat,
        pickupLng: pickupPlace.lng,
        dropoffLat: dropoffPlace.lat,
        dropoffLng: dropoffPlace.lng,
        vehicle: vehicle.value.name,
      );
      if (seq != _previewSeq) return;
      previewDistanceKm.value = result.distanceKm;
      previewFare.value = result.fare;
      previewCurrency.value = result.currency;
      previewFareLabel.value = result.fareLabel;
      walletCharge.value = result.wallet;
      if (paymentMethod.value == 'wallet' && !walletUsable) {
        paymentMethod.value = result.paymentMethods
            .firstWhere((m) => m != 'wallet', orElse: () => 'cash_sender');
      }
      if (result.paymentMethods.isNotEmpty) {
        paymentMethods.assignAll(result.paymentMethods);
        if (!result.paymentMethods.contains(paymentMethod.value)) {
          paymentMethod.value = result.paymentMethods.first;
        }
      }
    } catch (_) {
      // Preview is best-effort — the real quote is computed on request.
      // Don't keep showing the previous route's price.
      if (seq != _previewSeq) return;
      previewDistanceKm.value = 0;
      previewFare.value = 0;
      previewFareLabel.value = null;
    } finally {
      if (seq == _previewSeq) isQuoting.value = false;
    }
  }

  /// Returns the created request, or null (with [errorMessage] set).
  Future<ParcelQuote?> requestCourier() async {
    if (!canRequest) return null;

    isRequesting.value = true;
    errorMessage.value = '';

    try {
      final pickupPlace = pickup.value;
      final dropoffPlace = dropoff.value;
      if (pickupPlace == null || dropoffPlace == null) return null;

      String? photoUrl;
      final photo = photoBytes.value;
      if (photo != null) {
        try {
          photoUrl = await _parcel.uploadPhoto(photo);
        } catch (_) {
          errorMessage.value = l10n.parcelPhotoUploadFailed;
          return null;
        }
      }

      final created = await _parcel.requestCourier(
        pickupLine1: pickupPlace.line1.isNotEmpty
            ? pickupPlace.line1
            : pickupPlace.formattedAddress,
        pickupCity: pickupPlace.city,
        pickupLat: pickupPlace.lat,
        pickupLng: pickupPlace.lng,
        dropoffLine1: dropoffPlace.line1.isNotEmpty
            ? dropoffPlace.line1
            : dropoffPlace.formattedAddress,
        dropoffCity: dropoffPlace.city,
        dropoffLat: dropoffPlace.lat,
        dropoffLng: dropoffPlace.lng,
        vehicle: vehicle.value.name,
        contents: contents.value,
        declaredValue: declaredValue.value,
        weightKg: weightBracket.value?.weightKg,
        photoUrl: photoUrl,
        paymentMethod: paymentMethod.value,
        receiverName: receiverName.value,
        receiverPhone: receiverPhone.value,
      );

      lastRequestId.value = created.id;
      // The form is spent: clear it so Back from the status screen can't
      // book the same parcel (and debit the wallet) a second time.
      resetForm();
      try {
        final prefs = await SharedPreferences.getInstance();
        await prefs.setInt(lastRequestKey, created.id);
      } catch (_) {
        // Losing the shortcut back to the status screen isn't fatal.
      }
      return created;
    } on ApiException catch (e) {
      // Validation (422) and other server answers carry a localized reason
      // (e.g. outside the service area) — show it rather than a generic one.
      final field = e.fieldErrors?.values.firstOrNull?.firstOrNull;
      errorMessage.value = (e.statusCode == 422 || e.statusCode == 429) &&
              (field ?? e.message).trim().isNotEmpty
          ? (field ?? e.message)
          : l10n.parcelRequestFailed;
      return null;
    } catch (_) {
      errorMessage.value = l10n.parcelRequestFailed;
      return null;
    } finally {
      isRequesting.value = false;
    }
  }

  /// Clears everything about the parcel just booked (drop-off, package
  /// details, receiver, quote). Pickup, vehicle and payment method stay —
  /// the next parcel most likely leaves from the same place the same way.
  void resetForm() {
    dropoff.value = null;
    contents.value = null;
    contentCategory.value = null;
    contentDescription.value = null;
    weightBracket.value = null;
    declaredValue.value = null;
    fragile.value = false;
    photoBytes.value = null;
    receiverName.value = null;
    receiverPhone.value = null;
    quote.value = null;
    walletCharge.value = null;
    errorMessage.value = '';
  }

  Future<void> _restoreLastRequest() async {
    try {
      final prefs = await SharedPreferences.getInstance();
      lastRequestId.value = prefs.getInt(lastRequestKey);
    } catch (_) {
      lastRequestId.value = null;
    }
  }

  /// Market distance in the market's unit (`km` or `mi`), one decimal.
  static String formatDistance(double km, AppLocalizations l10n) {
    final unit = Get.isRegistered<AppConfigController>()
        ? Get.find<AppConfigController>().market.distanceUnit
        : 'km';
    if (unit == 'mi') {
      return l10n.parcelDistanceMi((km * 0.621371).toStringAsFixed(1));
    }
    return l10n.parcelDistanceKm(km.toStringAsFixed(1));
  }
}
