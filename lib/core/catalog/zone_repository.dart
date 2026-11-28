import 'dart:async';

import 'package:get/get.dart';

import '../auth/session_store.dart';
import '../config/app_config_controller.dart';
import '../network/api_client.dart';
import 'models/delivery_zone.dart';

class ZoneRepository extends GetxService {
  ZoneRepository({
    ApiClient? apiClient,
    SessionStore? sessionStore,
  })  : _api = apiClient ?? ApiClient(),
        _sessionStore = sessionStore ?? Get.find<SessionStore>();

  final ApiClient _api;
  final SessionStore _sessionStore;

  DeliveryZone? get activeZone {
    final raw = _sessionStore.zoneJson;
    if (raw == null) return null;
    return DeliveryZone.fromJson(raw);
  }

  /// Which delivery zone covers this point — a pure check. Never touches
  /// the saved active zone: tapping an out-of-zone address, or adding a
  /// non-default address elsewhere, must not move what Home is browsing.
  /// Call [commitZone] once the address actually becomes the delivery
  /// address.
  Future<DeliveryZone?> checkZone(double lat, double lng) async {
    final response = await _api.get(
      '/api/zones/resolve',
      query: {
        'lat': lat.toString(),
        'lng': lng.toString(),
      },
    );

    final data = response['data'];
    if (data is! Map) return null;
    return DeliveryZone.fromJson(Map<String, dynamic>.from(data));
  }

  /// Makes [zone] the active delivery zone (the default address moved into
  /// it) and refreshes the market config — a new zone can mean a new
  /// currency and rules. A null zone is ignored: losing coverage is decided
  /// by the caller, never as a side effect of a lookup.
  /// Makes [zone] the active one. [lat] / [lng] is the picked delivery point
  /// inside it (store distances on Screen Builder rows).
  Future<void> commitZone(DeliveryZone? zone,
      {double? lat, double? lng}) async {
    if (zone == null) return;
    await _sessionStore.saveZone(zone.toJson());
    await _sessionStore.saveDeliveryPoint(lat, lng);
    if (Get.isRegistered<AppConfigController>()) {
      unawaited(Get.find<AppConfigController>().refresh(zoneId: zone.id));
    }
  }

  /// Active delivery zones — for picking a sensible map starting point,
  /// and with [withBoundary] for shading the areas on the set-location map.
  Future<List<DeliveryZone>> listZones({bool withBoundary = false}) async {
    final response = await _api.get(
      '/api/zones',
      query: {'include_boundary': withBoundary ? '1' : '0'},
    );
    return (response['data'] as List? ?? const [])
        .whereType<Map>()
        .map((z) => DeliveryZone.fromJson(Map<String, dynamic>.from(z)))
        .toList(growable: false);
  }

  Future<void> clearZone() => _sessionStore.saveZone(null);
}
