import 'dart:async';
import 'dart:math';

import 'package:flutter/material.dart';
import 'package:geolocator/geolocator.dart';
import 'package:get/get.dart';
import 'package:google_maps_flutter/google_maps_flutter.dart';
import 'package:phosphor_icons/phosphor_icons.dart';

import '../../../core/auth/auth_repository.dart';
import '../../../core/auth/session_store.dart';
import '../../../core/catalog/models/delivery_zone.dart';
import '../../../core/catalog/zone_repository.dart';
import '../../../core/config/app_config_controller.dart';
import '../../../core/location/models/place_models.dart';
import '../../../core/location/places_repository.dart';
import '../../../core/i18n/l10n.dart';
import '../../../core/navigation/app_nav.dart';
import '../../home/controllers/home_controller.dart';
import '../../../core/location/current_position.dart';

class LocationSetupController extends GetxController {
  /// Before we know anything better: the whole map, nothing pre-selected.
  /// Never a hard-coded city — the app ships to every market.
  static const LatLng worldCenter = LatLng(20, 0);
  static const double worldZoom = 2;
  static const double defaultZoom = 14;

  final searchController = TextEditingController();
  final isLoading = false.obs;
  final isSearching = false.obs;
  final isResolvingMap = false.obs;
  final isMapReady = false.obs;
  final errorMessage = ''.obs;
  final selectedLabel = 'Home'.obs;
  final suggestions = <PlacePrediction>[].obs;
  final savedAddresses = <SavedAddress>[].obs;
  final selectedPlace = Rxn<ResolvedPlace>();
  final showSuggestions = false.obs;
  final mapCenter = worldCenter.obs;

  /// The market's delivery zones with their drawn areas: shaded on the map,
  /// checked against the pin locally, listed as quick jumps in search.
  final zones = <DeliveryZone>[].obs;

  /// The zone under the pin, once there is a place and drawn zones.
  final pinZone = Rxn<DeliveryZone>();

  /// True when the pin sits outside every drawn zone. Null while unknown
  /// (no place yet, or no boundaries to check against — the server still
  /// checks on confirm).
  final pinOutside = RxnBool();

  /// The full-screen search (field focused).
  final searchOpen = false.obs;
  final searchFocus = FocusNode();

  /// Zoom the map opens at — street level once a real start point is known.
  double _startZoom = worldZoom;

  /// The camera settling after the map first loads isn't the customer
  /// choosing a spot, so that first idle must not reverse-geocode.
  bool _ignoreNextIdle = true;

  GoogleMapController? _mapController;
  Timer? _debounce;
  Timer? _mapMoveDebounce;
  double? _biasLat;
  double? _biasLng;
  bool _suppressSearch = false;
  bool _programmaticMove = false;
  int _geocodeRequestId = 0;

  AuthRepository get _auth => Get.find<AuthRepository>();

  /// False in guest mode (browsing before sign-in).
  bool get signedIn => _auth.isLoggedIn;
  ZoneRepository get _zones => Get.find<ZoneRepository>();
  PlacesRepository get _places => Get.find<PlacesRepository>();
  SessionStore get _session => Get.find<SessionStore>();

  bool get canConfirm =>
      selectedPlace.value != null &&
      !isLoading.value &&
      !isResolvingMap.value &&
      pinOutside.value != true;

  /// Shaded delivery areas for the map.
  Set<Polygon> zonePolygons(Color color) => {
        for (final zone in zones)
          if (zone.boundary.length >= 3)
            Polygon(
              polygonId: PolygonId('zone-${zone.id}'),
              points: [for (final p in zone.boundary) LatLng(p.lat, p.lng)],
              fillColor: color.withValues(alpha: 0.10),
              strokeColor: color.withValues(alpha: 0.85),
              strokeWidth: 2,
              consumeTapEvents: false,
            ),
      };

  /// The closest zone to the pin, for "Go to …" when it's outside.
  DeliveryZone? get nearestZone {
    final place = selectedPlace.value;
    DeliveryZone? best;
    var bestDistance = double.infinity;
    for (final zone in zones) {
      if (zone.centerLat == null || zone.centerLng == null) continue;
      final d = place == null
          ? 0.0
          : (zone.centerLat! - place.lat).abs() +
              (zone.centerLng! - place.lng).abs();
      if (d < bestDistance) {
        bestDistance = d;
        best = zone;
      }
    }
    return best;
  }

  /// Opened from the address picker (e.g. at checkout) rather than as an
  /// onboarding step: finishing pops back with `true` instead of going Home.
  late final bool fromPicker;

  CameraPosition get initialCamera =>
      CameraPosition(target: mapCenter.value, zoom: _startZoom);

  @override
  void onInit() {
    super.onInit();
    fromPicker = Get.arguments == true;
    searchController.addListener(_onSearchChanged);
    searchFocus.addListener(() {
      if (searchFocus.hasFocus) searchOpen.value = true;
    });
    unawaited(_loadZones());
    // The active zone is known synchronously, so the map can open there.
    final zone = _zones.activeZone;
    if (zone?.centerLat != null && zone?.centerLng != null) {
      mapCenter.value = LatLng(zone!.centerLat!, zone.centerLng!);
      _startZoom = defaultZoom - 1;
    }
    loadSavedAddresses();
  }

  @override
  void onClose() {
    _debounce?.cancel();
    _mapMoveDebounce?.cancel();
    searchController.dispose();
    searchFocus.dispose();
    _mapController?.dispose();
    _mapController = null;
    super.onClose();
  }

  Future<void> onMapCreated(GoogleMapController controller) async {
    _mapController = controller;
    isMapReady.value = true;

    final place = selectedPlace.value;
    if (place != null && place.lat != 0 && place.lng != 0) {
      await moveMapTo(place.lat, place.lng);
      return;
    }

    // No address is pre-selected: Confirm stays off until the customer
    // moves the pin, searches or uses their location.
    await _moveToStart();
  }

  /// Best starting point when the active zone gave none: where the device
  /// already is (only if location was granted before — no prompt here),
  /// else the centre of a zone in the current market.
  Future<void> _moveToStart() async {
    LatLng? start;
    try {
      final permission = await Geolocator.checkPermission();
      if (permission == LocationPermission.always ||
          permission == LocationPermission.whileInUse) {
        final last = await Geolocator.getLastKnownPosition();
        if (last != null) start = LatLng(last.latitude, last.longitude);
      }
    } catch (_) {}

    // Where they are is a real guess at their door, so it's resolved (and
    // zone-checked) at once; a zone overview isn't, so it waits for a move.
    if (start != null) {
      if (selectedPlace.value != null || isClosed) return;
      await moveMapTo(start.latitude, start.longitude);
      await _resolveMapCenter(start);
      return;
    }

    DeliveryZone? pick;
    try {
      final list = zones.isNotEmpty
          ? zones.toList()
          : await _zones.listZones(withBoundary: true);
      final activeId = _zones.activeZone?.id;
      final marketId = Get.isRegistered<AppConfigController>()
          ? Get.find<AppConfigController>().market.id
          : null;
      for (final zone in list) {
        if (zone.centerLat == null || zone.centerLng == null) continue;
        if (zone.id == activeId) {
          pick = zone;
          break;
        }
        if (zone.marketId == marketId) pick ??= zone;
      }
      pick ??= list.where((z) => z.centerLat != null).firstOrNull;
    } catch (_) {}

    // The customer may have searched or picked meanwhile — don't yank them.
    if (pick == null || selectedPlace.value != null || isClosed) return;
    await _fitZone(pick);
  }

  /// The part of the map the search bar and sheet leave uncovered, kept
  /// current by the screen; the zone overview is fitted into it.
  Size mapViewport = const Size(360, 420);

  /// The whole zone in view, shaded, so the first look says where we
  /// deliver. Worked out here rather than with a bounds update, which iOS
  /// applies before the map view has its size (and lands at zoom 2).
  Future<void> _fitZone(DeliveryZone zone) async {
    final points = zone.boundary;
    if (points.length < 3) {
      await moveMapTo(zone.centerLat!, zone.centerLng!, zoom: defaultZoom - 1);
      return;
    }
    var south = points.first.lat, north = south;
    var west = points.first.lng, east = west;
    for (final p in points) {
      south = min(south, p.lat);
      north = max(north, p.lat);
      west = min(west, p.lng);
      east = max(east, p.lng);
    }
    // Web Mercator: 256 points span the world at zoom 0.
    double mercY(double lat) {
      final r = lat * pi / 180;
      return log(tan(pi / 4 + r / 2));
    }

    const margin = 28.0;
    final width = max(mapViewport.width - margin * 2, 80.0);
    final height = max(mapViewport.height - margin * 2, 80.0);
    final zoomX = log(width * 360 / ((east - west) * 256)) / ln2;
    final zoomY =
        log(height * 2 * pi / ((mercY(north) - mercY(south)) * 256)) / ln2;
    final zoom = min(min(zoomX, zoomY), defaultZoom);
    await moveMapTo((south + north) / 2, (west + east) / 2, zoom: zoom);
  }

  Future<void> moveMapTo(double lat, double lng,
      {double zoom = defaultZoom}) async {
    final target = LatLng(lat, lng);
    mapCenter.value = target;

    final map = _mapController;
    if (map == null || !isMapReady.value) return;

    _programmaticMove = true;
    await map.animateCamera(CameraUpdate.newCameraPosition(
      CameraPosition(target: target, zoom: zoom),
    ));
    // Allow gesture-driven reverse geocode again after the camera settles.
    Future<void>.delayed(const Duration(milliseconds: 400), () {
      _programmaticMove = false;
    });
  }

  void onCameraMove(CameraPosition position) {
    mapCenter.value = position.target;
  }

  void onCameraIdle() {
    if (_ignoreNextIdle) {
      _ignoreNextIdle = false;
      return;
    }
    if (_programmaticMove) return;

    // Local and instant, so the zone status keeps up with the drag.
    if (selectedPlace.value != null) {
      _checkPin(mapCenter.value.latitude, mapCenter.value.longitude);
    }
    _mapMoveDebounce?.cancel();
    _mapMoveDebounce = Timer(const Duration(milliseconds: 350), () {
      _resolveMapCenter(mapCenter.value);
    });
  }

  Future<void> _resolveMapCenter(LatLng center) async {
    final requestId = ++_geocodeRequestId;
    isResolvingMap.value = true;
    errorMessage.value = '';

    try {
      final place =
          await _places.reverseGeocode(center.latitude, center.longitude);
      if (requestId != _geocodeRequestId) return;

      _applyPlace(place, moveMap: false);
      // The pin itself, not wherever the geocoder snapped to.
      _checkPin(center.latitude, center.longitude);
    } catch (error) {
      if (requestId != _geocodeRequestId) return;
      errorMessage.value = _auth.mapAuthError(error);
    } finally {
      if (requestId == _geocodeRequestId) {
        isResolvingMap.value = false;
      }
    }
  }

  void _applyPlace(ResolvedPlace place, {required bool moveMap}) {
    selectedPlace.value = place;
    selectedLabel.value = _guessLabel(place);
    _biasLat = place.lat;
    _biasLng = place.lng;
    // The address shows in the sheet; the field is only for searching.
    closeSearch();
    _checkPin(place.lat, place.lng);

    if (moveMap) {
      unawaited(moveMapTo(place.lat, place.lng));
    }
  }

  /// Zones with their boundaries; failures leave the map unshaded and the
  /// check to the server on confirm.
  Future<void> _loadZones() async {
    try {
      final list = await _zones.listZones(withBoundary: true);
      if (isClosed) return;
      zones.assignAll(list.where((z) => z.isActive));
      final place = selectedPlace.value;
      if (place != null) _checkPin(place.lat, place.lng);
    } catch (_) {}
  }

  void _checkPin(double lat, double lng) {
    final drawn = zones.where((z) => z.boundary.length >= 3).toList();
    if (drawn.isEmpty) {
      pinZone.value = null;
      pinOutside.value = null;
      return;
    }
    DeliveryZone? hit;
    for (final zone in drawn) {
      if (zone.contains(lat, lng)) {
        hit = zone;
        break;
      }
    }
    pinZone.value = hit;
    pinOutside.value = hit == null;
  }

  /// "Go to Karachi Central": the zone's centre, then what's there.
  Future<void> goToZone(DeliveryZone zone) async {
    final lat = zone.centerLat;
    final lng = zone.centerLng;
    if (lat == null || lng == null) return;
    closeSearch();
    await moveMapTo(lat, lng, zoom: defaultZoom - 1);
    await _resolveMapCenter(LatLng(lat, lng));
  }

  void openSearch() {
    searchOpen.value = true;
    searchFocus.requestFocus();
  }

  void closeSearch() {
    searchFocus.unfocus();
    searchOpen.value = false;
    _suppressSearch = true;
    searchController.clear();
    _suppressSearch = false;
    showSuggestions.value = false;
    suggestions.clear();
  }

  Future<void> loadSavedAddresses() async {
    // Guests have no saved addresses yet.
    if (!_auth.isLoggedIn) {
      savedAddresses.clear();
      return;
    }
    try {
      savedAddresses.value = await _places.listAddresses();
    } catch (_) {
      savedAddresses.clear();
    }
  }

  void _onSearchChanged() {
    if (_suppressSearch) return;

    _debounce?.cancel();
    final query = searchController.text.trim();

    if (query.length < 2) {
      suggestions.clear();
      showSuggestions.value = false;
      return;
    }

    _debounce =
        Timer(const Duration(milliseconds: 350), () => _runAutocomplete(query));
  }

  Future<void> _runAutocomplete(String query) async {
    isSearching.value = true;
    errorMessage.value = '';

    try {
      final results = await _places.autocomplete(
        query,
        lat: _biasLat ?? mapCenter.value.latitude,
        lng: _biasLng ?? mapCenter.value.longitude,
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
    isLoading.value = true;
    errorMessage.value = '';
    showSuggestions.value = false;

    try {
      final place = await _places.placeDetails(prediction.placeId);
      _applyPlace(place, moveMap: true);
    } catch (error) {
      errorMessage.value = _auth.mapAuthError(error);
    } finally {
      isLoading.value = false;
    }
  }

  Future<void> confirmSelected() async {
    final place = selectedPlace.value;
    if (place == null) {
      errorMessage.value = l10n.locationSetupErrorNoAddress;
      return;
    }

    await confirmLocation(
      label: selectedLabel.value,
      line1: place.line1,
      line2: place.line2,
      city: place.city,
      state: place.state,
      postalCode: place.postalCode,
      country: place.country,
      lat: place.lat,
      lng: place.lng,
      deliveryLabel: place.formattedAddress,
    );
  }

  Future<void> confirmSavedAddress(SavedAddress address) async {
    selectedLabel.value = address.label;
    selectedPlace.value = ResolvedPlace(
      placeId: null,
      formattedAddress: address.subtitle,
      line1: address.line1,
      line2: address.line2,
      city: address.city,
      state: address.state,
      postalCode: address.postalCode,
      country: address.country,
      lat: address.lat ?? 0,
      lng: address.lng ?? 0,
    );

    final lat = address.lat;
    final lng = address.lng;
    if (lat == null || lng == null) {
      errorMessage.value = l10n.locationSetupErrorPickOnMap;
      return;
    }

    await moveMapTo(lat, lng);

    // Already saved — promote it to default instead of posting a duplicate.
    isLoading.value = true;
    errorMessage.value = '';
    try {
      final zone = await _zones.checkZone(lat, lng);
      if (zone == null) {
        errorMessage.value = l10n.locationSetupErrorOutOfZone;
        return;
      }
      await _places.setDefaultAddress(address.id);
      await _zones.commitZone(zone, lat: lat, lng: lng);
      await _auth.refreshUser();
      await _finish(address.subtitle);
    } catch (error) {
      errorMessage.value = _auth.mapAuthError(error);
    } finally {
      isLoading.value = false;
    }
  }

  Future<void> confirmLocation({
    required String line1,
    required String city,
    String label = 'Home',
    String? line2,
    String? state,
    String? postalCode,
    double? lat,
    double? lng,
    String? deliveryLabel,
    String? country,
  }) async {
    isLoading.value = true;
    errorMessage.value = '';

    try {
      if (lat == null || lng == null) {
        errorMessage.value = l10n.locationSetupErrorPickOnMap;
        return;
      }

      // Check first; the zone only becomes active once the address is saved.
      final zone = await _zones.checkZone(lat, lng);
      if (zone == null) {
        errorMessage.value = l10n.locationSetupErrorOutOfZone;
        return;
      }

      // The place's own city — a zone can span several; its city is only
      // the fallback when geocoding found none.
      final resolvedCity = city.trim().isNotEmpty ? city.trim() : zone.city;
      final resolvedCountry = country != null && country.isNotEmpty
          ? country
          : (zone.country.isNotEmpty
              ? zone.country
              : AppConfigController.currentCountryCode);
      if (_auth.isLoggedIn) {
        await _auth.saveAddress(
          label: label,
          line1: line1,
          line2: line2,
          city: resolvedCity,
          state: state,
          postalCode: postalCode,
          country: resolvedCountry,
          lat: lat,
          lng: lng,
        );
      } else {
        // Guest mode: kept on the device, saved to the account at sign-in.
        await _auth.saveGuestAddress(
          label: label,
          line1: line1,
          line2: line2,
          city: resolvedCity,
          state: state,
          postalCode: postalCode,
          country: resolvedCountry,
          lat: lat,
          lng: lng,
        );
      }
      await _zones.commitZone(zone, lat: lat, lng: lng);
      await _finish(deliveryLabel ?? zone.name);
    } catch (error) {
      errorMessage.value = _auth.mapAuthError(error);
    } finally {
      isLoading.value = false;
    }
  }

  /// Shared tail of every successful confirm: remember the browsing label,
  /// then either return to the opener or continue onboarding into Home.
  Future<void> _finish(String deliveryLabel) async {
    // The address just saved / promoted is the default: deliver there.
    await _session.saveDeliveryAddress();
    await _session.saveDeliveryLabel(deliveryLabel);

    if (fromPicker) {
      if (Get.isRegistered<HomeController>()) {
        await Get.find<HomeController>().onDeliveryLocationChanged();
      }
      Get.back(result: true);
      return;
    }

    AppNav.toMain();
    if (Get.isRegistered<HomeController>()) {
      await Get.find<HomeController>().onDeliveryLocationChanged();
    }
  }

  Future<void> useCurrentLocation() async {
    isLoading.value = true;
    errorMessage.value = '';
    closeSearch();

    try {
      final serviceEnabled = await Geolocator.isLocationServiceEnabled();
      if (!serviceEnabled) {
        errorMessage.value = l10n.locationSetupErrorServicesOff;
        return;
      }

      var permission = await Geolocator.checkPermission();
      if (permission == LocationPermission.denied) {
        permission = await Geolocator.requestPermission();
      }

      if (permission == LocationPermission.denied ||
          permission == LocationPermission.deniedForever) {
        errorMessage.value = l10n.locationSetupErrorPermission;
        return;
      }

      final position = await currentPosition();
      final place =
          await _places.reverseGeocode(position.latitude, position.longitude);
      _applyPlace(place, moveMap: true);
    } catch (error) {
      errorMessage.value = _auth.mapAuthError(error);
    } finally {
      isLoading.value = false;
    }
  }

  String _guessLabel(ResolvedPlace place) {
    final haystack = '${place.line1} ${place.formattedAddress}'.toLowerCase();
    if (haystack.contains('home')) return 'Home';
    if (haystack.contains('work') || haystack.contains('office')) return 'Work';
    return selectedLabel.value;
  }

  IconData iconForLabel(String label) {
    switch (label.toLowerCase()) {
      case 'home':
        return PhosphorIconsRegular.house;
      case 'work':
        return PhosphorIconsRegular.briefcase;
      default:
        return PhosphorIconsRegular.mapPin;
    }
  }
}
