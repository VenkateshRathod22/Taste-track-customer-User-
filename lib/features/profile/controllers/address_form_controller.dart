import 'dart:async';

import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:google_maps_flutter/google_maps_flutter.dart';

import '../../../core/auth/auth_repository.dart';
import '../../../core/auth/session_store.dart';
import '../../../core/catalog/zone_repository.dart';
import '../../../core/config/app_config_controller.dart';
import '../../../core/i18n/l10n.dart';
import '../../../core/location/models/place_models.dart';
import '../../../core/location/delivery_address.dart';
import '../../../core/location/places_repository.dart';
import '../../../core/location/current_position.dart';
import '../../home/controllers/home_controller.dart';

/// Add / edit one saved address. Pass the [SavedAddress] as the route
/// argument to edit; omit it to create.
class AddressFormController extends GetxController {
  final searchController = TextEditingController();
  final searchFocus = FocusNode();
  final line2Controller = TextEditingController();
  final buildingController = TextEditingController();
  final floorController = TextEditingController();
  final flatController = TextEditingController();
  final notesController = TextEditingController();
  final customLabelController = TextEditingController();

  /// Stored as canonical English (`Home`, `Work`) and translated only for
  /// display — see addressLabelDisplay.
  static const presetLabels = ['Home', 'Work'];

  static const labelMaxLength = 40;
  static const notesMaxLength = 255;

  final label = 'Home'.obs;
  final suggestions = <PlacePrediction>[].obs;
  final showSuggestions = false.obs;
  final isSearching = false.obs;
  final isSaving = false.obs;
  final isDeleting = false.obs;
  final makeDefault = false.obs;
  final errorMessage = ''.obs;

  /// Set once a place is picked (or carried over from the edited address) —
  /// without coordinates we cannot check the address is deliverable.
  final line1 = ''.obs;
  final city = ''.obs;
  String? _state;
  String? _postalCode;
  String _country = AppConfigController.currentCountryCode;
  final lat = RxnDouble();
  final lng = RxnDouble();

  Timer? _debounce;
  bool _suppressSearch = false;

  // ── map (the pin is the address) ──────────────────────────────────────
  GoogleMapController? _map;
  Timer? _idleDebounce;
  int _geocodeRequest = 0;

  /// Where a search pick or "locate me" sent the camera: the idle event
  /// that ends that move must not re-geocode over the chosen place.
  LatLng? _movedTo;

  /// Where the fixed pin points; follows the camera.
  late LatLng mapCenter;

  /// Reverse-geocoding the pin.
  final isResolving = false.obs;

  /// Readable address at the pin (shown under the map).
  final pinAddress = ''.obs;

  PlacesRepository get _places => Get.find<PlacesRepository>();
  ZoneRepository get _zones => Get.find<ZoneRepository>();
  AuthRepository get _auth => Get.find<AuthRepository>();
  SessionStore get _session => Get.find<SessionStore>();

  /// The address being edited, captured when the route was pushed —
  /// `Get.arguments` changes with every later navigation.
  final SavedAddress? editing =
      Get.arguments is SavedAddress ? Get.arguments as SavedAddress : null;

  bool get isEditing => editing != null;

  /// A new address opened from the picker / checkout starts as the default.
  final bool _defaultOnCreate =
      Get.arguments is Map && (Get.arguments as Map)['makeDefault'] == true;

  bool get isCustomLabel => !presetLabels.contains(label.value);

  bool get canSave =>
      !isSaving.value && !isDeleting.value && line1.value.trim().isNotEmpty;

  @override
  void onInit() {
    super.onInit();
    searchController.addListener(_onSearchChanged);
    final point = _session.deliveryPoint;
    final zone = _zones.activeZone;
    mapCenter = editing?.lat != null && editing?.lng != null
        ? LatLng(editing!.lat!, editing!.lng!)
        : point != null
            ? LatLng(point.lat, point.lng)
            : LatLng(zone?.centerLat ?? 0, zone?.centerLng ?? 0);

    final existing = editing;
    if (existing != null) {
      label.value = existing.label;
      if (isCustomLabel) customLabelController.text = existing.label;
      line1.value = existing.line1;
      city.value = existing.city;
      _state = existing.state;
      _postalCode = existing.postalCode;
      _country = existing.country;
      lat.value = existing.lat;
      lng.value = existing.lng;
      line2Controller.text = existing.line2 ?? '';
      buildingController.text = existing.building ?? '';
      floorController.text = existing.floor ?? '';
      flatController.text = existing.apartment ?? '';
      notesController.text = existing.notes ?? '';
      makeDefault.value = existing.isDefault;

      pinAddress.value = existing.subtitle;
    } else {
      // A new address from the picker / checkout becomes the one we deliver
      // to; the account default stays the customer's call.
      makeDefault.value = false;
    }
  }

  @override
  void onClose() {
    _debounce?.cancel();
    _idleDebounce?.cancel();
    _map?.dispose();
    searchController.dispose();
    searchFocus.dispose();
    line2Controller.dispose();
    buildingController.dispose();
    floorController.dispose();
    flatController.dispose();
    notesController.dispose();
    customLabelController.dispose();
    super.onClose();
  }

  void selectLabel(String value) {
    label.value = value;
    if (presetLabels.contains(value)) customLabelController.clear();
  }

  void _onSearchChanged() {
    if (_suppressSearch) return;

    _debounce?.cancel();
    final query = searchController.text.trim();

    if (query.length < 3) {
      suggestions.clear();
      showSuggestions.value = false;
      return;
    }

    _debounce =
        Timer(const Duration(milliseconds: 350), () => _autocomplete(query));
  }

  Future<void> _autocomplete(String query) async {
    isSearching.value = true;
    errorMessage.value = '';

    try {
      final results = await _places.autocomplete(
        query,
        lat: lat.value,
        lng: lng.value,
      );
      suggestions.assignAll(results);
      showSuggestions.value = results.isNotEmpty;
    } catch (error) {
      suggestions.clear();
      showSuggestions.value = false;
      errorMessage.value = _auth.mapAuthError(error);
    } finally {
      isSearching.value = false;
    }
  }

  Future<void> selectPrediction(PlacePrediction prediction) async {
    isSearching.value = true;
    showSuggestions.value = false;
    errorMessage.value = '';

    try {
      final place = await _places.placeDetails(prediction.placeId);
      line1.value = place.line1;
      city.value = place.city;
      _state = place.state;
      _postalCode = place.postalCode;
      _country = place.country;
      lat.value = place.lat;
      lng.value = place.lng;
      // A landmark's own address often leaves its name out ("Clifton
      // Bridge" → "Khayaban-e-Iqbal Flyover, …"): show what was picked.
      final name = prediction.mainText.trim();
      pinAddress.value = name.isEmpty ||
              place.formattedAddress.toLowerCase().contains(name.toLowerCase())
          ? place.formattedAddress
          : '$name, ${place.formattedAddress}';
      await _moveMap(place.lat, place.lng);

      _suppressSearch = true;
      searchController.clear();
      _suppressSearch = false;
      suggestions.clear();
    } catch (error) {
      errorMessage.value = _auth.mapAuthError(error);
    } finally {
      isSearching.value = false;
    }
  }

  void onMapCreated(GoogleMapController map) {
    _map = map;
    // The map settling where it opened is not a move: an edited address
    // keeps its saved street until the pin is dragged.
    _movedTo = mapCenter;
    // A new address starts wherever the map opens: resolve that point.
    if (!isEditing) _resolvePin();
  }

  void onCameraMove(CameraPosition position) => mapCenter = position.target;

  void onCameraIdle() {
    final target = _movedTo;
    _movedTo = null;
    if (target != null &&
        (target.latitude - mapCenter.latitude).abs() < 1e-5 &&
        (target.longitude - mapCenter.longitude).abs() < 1e-5) {
      return;
    }
    _idleDebounce?.cancel();
    _idleDebounce = Timer(const Duration(milliseconds: 350), _resolvePin);
  }

  /// Fills the street, city and coordinates from the pin. The pin itself
  /// is kept exactly, whatever point the geocoder snapped to.
  Future<void> _resolvePin() async {
    final id = ++_geocodeRequest;
    final at = mapCenter;
    isResolving.value = true;
    errorMessage.value = '';
    try {
      final place = await _places.reverseGeocode(at.latitude, at.longitude);
      if (id != _geocodeRequest) return;
      _apply(place, lat: at.latitude, lng: at.longitude);
    } catch (error) {
      if (id != _geocodeRequest) return;
      // Still a valid pin; the street can come from the search.
      lat.value = at.latitude;
      lng.value = at.longitude;
      errorMessage.value = _auth.mapAuthError(error);
    } finally {
      if (id == _geocodeRequest) isResolving.value = false;
    }
  }

  void _apply(ResolvedPlace place, {required double lat, required double lng}) {
    line1.value = place.line1.isNotEmpty ? place.line1 : place.formattedAddress;
    if (place.city.isNotEmpty) city.value = place.city;
    _state = place.state;
    _postalCode = place.postalCode;
    if (place.country.isNotEmpty) _country = place.country;
    this.lat.value = lat;
    this.lng.value = lng;
    pinAddress.value = place.formattedAddress;
  }

  Future<void> _moveMap(double lat, double lng) async {
    mapCenter = LatLng(lat, lng);
    final map = _map;
    if (map == null) return;
    _idleDebounce?.cancel();
    _movedTo = mapCenter;
    await map.animateCamera(CameraUpdate.newLatLngZoom(mapCenter, 17));
  }

  /// "Locate me": the device's position, then resolve it.
  Future<void> locateMe() async {
    try {
      final position = await currentPosition();
      await _moveMap(position.latitude, position.longitude);
      await _resolvePin();
    } catch (error) {
      errorMessage.value = _auth.mapAuthError(error);
    }
  }

  String? _text(TextEditingController c) {
    final value = c.text.trim();
    return value.isEmpty ? null : value;
  }

  Future<void> save() async {
    if (isSaving.value) return;

    final street = line1.value.trim();
    if (street.isEmpty) {
      errorMessage.value = l10n.addressErrorPickStreet;
      return;
    }

    final latitude = lat.value;
    final longitude = lng.value;
    if (latitude == null || longitude == null) {
      errorMessage.value = l10n.addressErrorPickFromSearch;
      return;
    }

    final chosenLabel =
        isCustomLabel ? customLabelController.text.trim() : label.value;
    if (chosenLabel.isEmpty) {
      errorMessage.value = l10n.addressErrorName;
      return;
    }

    isSaving.value = true;
    errorMessage.value = '';

    try {
      // Check only: saving a non-default address in another zone must not
      // switch what Home is browsing. The zone is committed below, and only
      // when this becomes the delivery address.
      final zone = await _zones.checkZone(latitude, longitude);
      if (zone == null) {
        errorMessage.value = l10n.locationSetupErrorOutOfZone;
        return;
      }

      final resolvedCity =
          city.value.trim().isEmpty ? zone.city : city.value.trim();
      final line2 = line2Controller.text.trim();
      final notes = notesController.text.trim();
      final existing = editing;

      SavedAddress saved;
      if (existing == null) {
        saved = await _places.createAddress(
          label: chosenLabel,
          line1: street,
          line2: line2.isEmpty ? null : line2,
          building: _text(buildingController),
          floor: _text(floorController),
          apartment: _text(flatController),
          city: resolvedCity,
          state: _state,
          postalCode: _postalCode,
          country: zone.country.isEmpty ? _country : zone.country,
          lat: latitude,
          lng: longitude,
          notes: notes.isEmpty ? null : notes,
          isDefault: makeDefault.value,
        );
      } else {
        saved = await _places.updateAddress(
          existing.id,
          label: chosenLabel,
          line1: street,
          line2: line2.isEmpty ? null : line2,
          building: _text(buildingController),
          floor: _text(floorController),
          apartment: _text(flatController),
          city: resolvedCity,
          state: _state,
          postalCode: _postalCode,
          country: zone.country.isEmpty ? _country : zone.country,
          lat: latitude,
          lng: longitude,
          notes: notes.isEmpty ? null : notes,
          isDefault: makeDefault.value,
        );
      }

      // Deliver here when it was added from the picker / checkout, made
      // the default, or is the address we already deliver to (an edit).
      final isActive =
          existing != null && existing.id == _session.deliveryAddressId;
      if ((existing == null && _defaultOnCreate) ||
          makeDefault.value ||
          isActive) {
        await activateDeliveryAddress(saved, zone);
      }

      Get.back(result: true);
    } catch (error) {
      errorMessage.value = _auth.mapAuthError(error);
    } finally {
      isSaving.value = false;
    }
  }

  Future<void> deleteAddress() async {
    final existing = editing;
    if (existing == null || isDeleting.value) return;

    isDeleting.value = true;
    errorMessage.value = '';

    try {
      await _places.deleteAddress(existing.id);

      // Deleted the address we deliver to: fall back to the default.
      final wasActive = existing.id == _session.deliveryAddressId;
      if (wasActive) await _session.saveDeliveryAddress();

      // Nothing picked to deliver to any more (or the default we fell back
      // to was deleted): adopt the server's new default so the app stops
      // pointing at an address that no longer exists. A different address
      // the customer picked stays as it is.
      if (_session.deliveryAddressId == null &&
          (existing.isDefault || wasActive)) {
        final promoted = (await _places.listAddresses())
            .firstWhereOrNull((item) => item.isDefault);
        if (promoted != null) {
          final pLat = promoted.lat;
          final pLng = promoted.lng;
          if (pLat != null && pLng != null) {
            await _zones.commitZone(await _zones.checkZone(pLat, pLng),
                lat: pLat, lng: pLng);
          }
          await _session.saveDeliveryAddress(
              id: promoted.id, name: promoted.label);
          await _session.saveDeliveryLabel(promoted.subtitle);
          if (Get.isRegistered<HomeController>()) {
            await Get.find<HomeController>().onDeliveryLocationChanged();
          }
        }
      }

      Get.back(result: true);
    } catch (error) {
      errorMessage.value = _auth.mapAuthError(error);
    } finally {
      isDeleting.value = false;
    }
  }
}
