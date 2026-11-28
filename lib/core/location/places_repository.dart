import 'package:get/get.dart';

import '../auth/session_store.dart';
import '../config/app_config_controller.dart';
import '../network/api_client.dart';
import 'models/place_models.dart';

class PlacesRepository extends GetxService {
  PlacesRepository({
    SessionStore? sessionStore,
    ApiClient? apiClient,
  })  : _sessionStore = sessionStore ?? Get.find<SessionStore>(),
        _api = apiClient ?? ApiClient();

  final SessionStore _sessionStore;
  final ApiClient _api;

  ApiClient get _client {
    _api.setToken(_sessionStore.accessToken);
    return _api;
  }

  Future<List<PlacePrediction>> autocomplete(
    String input, {
    double? lat,
    double? lng,
    String? country,
  }) async {
    if (input.trim().length < 2) return [];

    final response = await _client.get(
      '/api/places/autocomplete',
      auth: true,
      query: {
        'input': input.trim(),
        if (lat != null) 'lat': lat.toString(),
        if (lng != null) 'lng': lng.toString(),
        if (country != null) 'country': country,
      },
    );

    final data = response['data'];
    if (data is! List) return [];

    return data
        .map((item) =>
            PlacePrediction.fromJson(Map<String, dynamic>.from(item as Map)))
        .where((item) => item.placeId.isNotEmpty)
        .toList();
  }

  Future<ResolvedPlace> placeDetails(String placeId) async {
    final response = await _client.get(
      '/api/places/${Uri.encodeComponent(placeId)}',
      auth: true,
    );

    return ResolvedPlace.fromJson(
        Map<String, dynamic>.from(response['data'] as Map));
  }

  Future<ResolvedPlace> reverseGeocode(double lat, double lng) async {
    final response = await _client.get(
      '/api/geocode/reverse',
      auth: true,
      query: {
        'lat': lat.toString(),
        'lng': lng.toString(),
      },
    );

    return ResolvedPlace.fromJson(
        Map<String, dynamic>.from(response['data'] as Map));
  }

  Future<List<SavedAddress>> listAddresses() async {
    final response = await _client.get('/api/addresses', auth: true);
    final data = response['data'];
    if (data is! List) return [];

    return data
        .map((item) =>
            SavedAddress.fromJson(Map<String, dynamic>.from(item as Map)))
        .toList();
  }

  /// Marks [addressId] as the account default — the address checkout sends
  /// orders to.
  Future<void> setDefaultAddress(int addressId) async {
    await _client.patch('/api/addresses/$addressId/default', auth: true);
  }

  /// Saves a new address and returns it as stored.
  Future<SavedAddress> createAddress({
    required String label,
    required String line1,
    required String city,
    String? line2,
    String? building,
    String? floor,
    String? apartment,
    String? state,
    String? postalCode,
    String? country,
    double? lat,
    double? lng,
    String? notes,
    bool isDefault = false,
  }) async {
    final response = await _client.post(
      '/api/addresses',
      auth: true,
      body: _addressBody(
        label: label,
        line1: line1,
        city: city,
        line2: line2,
        building: building,
        floor: floor,
        apartment: apartment,
        state: state,
        postalCode: postalCode,
        country: country ?? AppConfigController.currentCountryCode,
        lat: lat,
        lng: lng,
        notes: notes,
        isDefault: isDefault,
      ),
    );
    final data = Map<String, dynamic>.from(response['data'] as Map);
    final address = data['address'] is Map ? data['address'] as Map : data;
    return SavedAddress.fromJson(Map<String, dynamic>.from(address));
  }

  Future<SavedAddress> updateAddress(
    int addressId, {
    required String label,
    required String line1,
    required String city,
    String? line2,
    String? building,
    String? floor,
    String? apartment,
    String? state,
    String? postalCode,
    String? country,
    double? lat,
    double? lng,
    String? notes,
    bool isDefault = false,
  }) async {
    final response = await _client.put(
      '/api/addresses/$addressId',
      auth: true,
      body: _addressBody(
        label: label,
        line1: line1,
        city: city,
        line2: line2,
        building: building,
        floor: floor,
        apartment: apartment,
        state: state,
        postalCode: postalCode,
        country: country ?? AppConfigController.currentCountryCode,
        lat: lat,
        lng: lng,
        notes: notes,
        isDefault: isDefault,
      ),
    );

    return SavedAddress.fromJson(
      Map<String, dynamic>.from(response['data'] as Map),
    );
  }

  Future<void> deleteAddress(int addressId) async {
    await _client.delete('/api/addresses/$addressId', auth: true);
  }

  Map<String, dynamic> _addressBody({
    required String label,
    required String line1,
    required String city,
    String? line2,
    String? building,
    String? floor,
    String? apartment,
    String? state,
    String? postalCode,
    required String country,
    double? lat,
    double? lng,
    String? notes,
    required bool isDefault,
  }) {
    return {
      'label': label,
      'line1': line1,
      'line2': line2,
      'building': building,
      'floor': floor,
      'apartment': apartment,
      'city': city,
      'state': state,
      'postal_code': postalCode,
      'country': country,
      'lat': lat,
      'lng': lng,
      'notes': notes,
      'is_default': isDefault,
    };
  }
}
