import 'dart:async';

import 'package:flutter/widgets.dart';
import 'package:geolocator/geolocator.dart';
import 'package:get/get.dart';
import 'package:phosphor_icons/phosphor_icons.dart';

import '../../../core/auth/auth_repository.dart';
import '../../../core/auth/session_store.dart';
import '../../../core/catalog/models/delivery_zone.dart';
import '../../../core/catalog/zone_repository.dart';
import '../../../core/location/delivery_address.dart';
import '../../../core/orders/address_repository.dart' show pickDeliveryAddress;
import '../../../core/i18n/l10n.dart';
import '../../../core/location/models/place_models.dart';
import '../../../core/location/places_repository.dart';
import 'home_controller.dart';
import '../../../core/location/current_position.dart';

/// Result the picker sheet closes with when the customer chose "Add new
/// address" — [AddressPickerSheet.show] then runs the add-address flow and
/// only completes once it has finished.
const addressPickerAddNew = 'add-new-address';

/// Whether a saved address can be delivered to, worked out per row.
enum AddressReach { checking, ok, outOfArea, noPin }

class AddressPickerController extends GetxController {
  final isLoading = false.obs;
  final isLocating = false.obs;
  final errorMessage = ''.obs;
  final savedAddresses = <SavedAddress>[].obs;

  /// Per address id. Filled in the background after the list loads.
  final reach = <int, AddressReach>{}.obs;
  final Map<int, DeliveryZone> _zonesById = {};

  /// Last zone check per address (id + pin), kept for the session.
  static final Map<String, DeliveryZone?> _zoneCache = {};

  PlacesRepository get _places => Get.find<PlacesRepository>();
  ZoneRepository get _zones => Get.find<ZoneRepository>();
  SessionStore get _session => Get.find<SessionStore>();
  AuthRepository get _auth => Get.find<AuthRepository>();

  /// The address the app delivers to now (picked here, else the default).
  int? get activeId =>
      pickDeliveryAddress(savedAddresses, _session.deliveryAddressId)?.id;

  /// Last list loaded this session, per signed-in user: reopening the
  /// sheet shows it at once and refreshes in the background (the shimmer
  /// only shows on the first open).
  static List<SavedAddress>? _cache;
  static int? _cacheOwner;

  int? get _owner => _auth.user?.id;

  @override
  void onInit() {
    super.onInit();
    if (_cache != null && _cacheOwner == _owner) {
      savedAddresses.assignAll(_cache!);
      unawaited(_checkReach(_cache!));
    }
    loadAddresses();
  }

  Future<void> loadAddresses() async {
    if (!_auth.isLoggedIn) {
      savedAddresses.clear();
      return;
    }

    isLoading.value = true;
    errorMessage.value = '';

    try {
      final list = await _places.listAddresses();
      savedAddresses.value = list;
      _cache = list;
      _cacheOwner = _owner;
      unawaited(_checkReach(list));
    } catch (error) {
      // Keep what is on screen (the cached list) rather than blanking it.
      if (savedAddresses.isEmpty) {
        errorMessage.value = _auth.mapAuthError(error);
      }
    } finally {
      isLoading.value = false;
    }
  }

  /// Zone checks for every row, in parallel, so out-of-area and pinless
  /// addresses show as such before they're tapped.
  Future<void> _checkReach(List<SavedAddress> list) async {
    await Future.wait(list.map((address) async {
      final lat = address.lat;
      final lng = address.lng;
      if (lat == null || lng == null) {
        reach[address.id] = AddressReach.noPin;
        return;
      }
      final key = '${address.id}:$lat,$lng';
      if (!_zoneCache.containsKey(key)) {
        reach[address.id] = AddressReach.checking;
        try {
          _zoneCache[key] = await _zones.checkZone(lat, lng);
        } catch (_) {
          // Unknown: let the tap check again.
          reach[address.id] = AddressReach.ok;
          return;
        }
      }
      final zone = _zoneCache[key];
      if (zone != null) _zonesById[address.id] = zone;
      reach[address.id] =
          zone == null ? AddressReach.outOfArea : AddressReach.ok;
    }));
  }

  /// Delivers to [address] from now on. The account default stays as it is.
  Future<void> selectAddress(SavedAddress address) async {
    if (!address.hasPin) {
      // Nothing to route a rider to: fix the pin first.
      Get.back(result: address);
      return;
    }

    isLoading.value = true;
    errorMessage.value = '';

    try {
      final zone = _zonesById[address.id] ??
          await _zones.checkZone(address.lat!, address.lng!);
      if (zone == null) {
        reach[address.id] = AddressReach.outOfArea;
        errorMessage.value = l10n.locationSetupErrorOutOfZone;
        return;
      }
      await activateDeliveryAddress(address, zone);
      Get.back();
    } catch (error) {
      errorMessage.value = _auth.mapAuthError(error);
    } finally {
      isLoading.value = false;
    }
  }

  /// Opens the form for [address] once the sheet closes.
  void editAddress(SavedAddress address) => Get.back(result: address);

  Future<void> useCurrentLocation() async {
    isLocating.value = true;
    errorMessage.value = '';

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
      final zone = await _zones.checkZone(place.lat, place.lng);
      if (zone == null) {
        errorMessage.value = l10n.locationSetupErrorOutOfZone;
        return;
      }

      // Standing at a saved address: deliver there. Otherwise keep one
      // reusable "Current location" address (updated, never duplicated), so
      // checkout has somewhere to send the order without cluttering the list
      // or moving the account default.
      if (_auth.isLoggedIn) {
        final target = _savedAddressNear(place.lat, place.lng) ??
            await _upsertCurrentLocation(place);
        await activateDeliveryAddress(target, zone);
        Get.back();
        return;
      }
      // Guest mode: remember it for the account they sign in with.
      await _auth.saveGuestAddress(
        label: 'Other',
        line1: place.line1.isNotEmpty ? place.line1 : place.formattedAddress,
        line2: place.line2,
        city: place.city,
        state: place.state,
        postalCode: place.postalCode,
        country: place.country.isNotEmpty ? place.country : null,
        lat: place.lat,
        lng: place.lng,
      );
      await _zones.commitZone(zone, lat: place.lat, lng: place.lng);
      await _session.saveDeliveryAddress();
      await _session.saveDeliveryLabel(place.formattedAddress);
      await _refreshHome();
      Get.back();
    } catch (error) {
      errorMessage.value = _auth.mapAuthError(error);
    } finally {
      isLocating.value = false;
    }
  }

  static const currentLocationLabel = 'Current location';

  Future<SavedAddress> _upsertCurrentLocation(ResolvedPlace place) async {
    final existing = savedAddresses.firstWhereOrNull(
        (a) => a.label.toLowerCase() == currentLocationLabel.toLowerCase());
    final line1 = place.line1.isNotEmpty ? place.line1 : place.formattedAddress;
    final city = place.city.isNotEmpty ? place.city : place.formattedAddress;
    final country = place.country.isNotEmpty ? place.country : null;
    if (existing != null) {
      return _places.updateAddress(
        existing.id,
        label: currentLocationLabel,
        line1: line1,
        line2: place.line2,
        city: city,
        state: place.state,
        postalCode: place.postalCode,
        country: country,
        lat: place.lat,
        lng: place.lng,
        isDefault: existing.isDefault,
      );
    }
    return _places.createAddress(
      label: currentLocationLabel,
      line1: line1,
      line2: place.line2,
      city: city,
      state: place.state,
      postalCode: place.postalCode,
      country: country,
      lat: place.lat,
      lng: place.lng,
    );
  }

  /// A saved address within ~150 m of the given point, if any.
  SavedAddress? _savedAddressNear(double lat, double lng) {
    SavedAddress? best;
    var bestMeters = 150.0;
    for (final address in savedAddresses) {
      final aLat = address.lat;
      final aLng = address.lng;
      if (aLat == null || aLng == null) continue;
      final meters = Geolocator.distanceBetween(lat, lng, aLat, aLng);
      if (meters <= bestMeters) {
        best = address;
        bestMeters = meters;
      }
    }
    return best;
  }

  void addNewAddress() => Get.back(result: addressPickerAddNew);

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

  Future<void> _refreshHome() async {
    if (Get.isRegistered<HomeController>()) {
      await Get.find<HomeController>().onDeliveryLocationChanged();
    }
  }
}
