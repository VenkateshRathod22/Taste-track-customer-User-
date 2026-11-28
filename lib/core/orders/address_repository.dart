import 'package:get/get.dart';

import '../auth/session_store.dart';
import '../location/models/place_models.dart';
import '../network/api_client.dart';

export '../location/models/place_models.dart' show SavedAddress;

class AddressRepository extends GetxService {
  AddressRepository({
    SessionStore? sessionStore,
    ApiClient? apiClient,
  })  : _sessionStore = sessionStore ?? Get.find<SessionStore>(),
        _api = apiClient ?? ApiClient();

  final SessionStore _sessionStore;
  final ApiClient _api;

  /// Re-attaches the current bearer token before every call — the session can
  /// change (login, refresh, logout) after this repository was constructed.
  ApiClient get _client {
    _api.setToken(_sessionStore.accessToken);
    return _api;
  }

  /// Swallows failures into an empty list unless [throwOnError] is set —
  /// screens that must not mistake "offline" for "no addresses" pass true.
  Future<List<SavedAddress>> fetchAddresses({bool throwOnError = false}) async {
    try {
      final response = await _client.get('/api/addresses', auth: true);
      return (response['data'] as List? ?? const [])
          .whereType<Map>()
          .map((a) => SavedAddress.fromJson(Map<String, dynamic>.from(a)))
          .toList(growable: false);
    } catch (_) {
      if (throwOnError) rethrow;
      return const [];
    }
  }

  /// The address an order goes to: the one the customer picked to deliver
  /// to now ([SessionStore.deliveryAddressId]), else the account default,
  /// else the most recently added.
  Future<SavedAddress?> defaultAddress({bool throwOnError = false}) async {
    final addresses = await fetchAddresses(throwOnError: throwOnError);
    return pickDeliveryAddress(addresses, _sessionStore.deliveryAddressId);
  }
}

/// The delivering-to-now address from [addresses]: [activeId] when it is
/// still saved, else the default, else the most recently added.
SavedAddress? pickDeliveryAddress(List<SavedAddress> addresses, int? activeId) {
  if (addresses.isEmpty) return null;
  if (activeId != null) {
    for (final a in addresses) {
      if (a.id == activeId) return a;
    }
  }
  for (final a in addresses) {
    if (a.isDefault) return a;
  }
  return addresses.last;
}
