import 'package:get/get.dart';

import '../../features/home/controllers/home_controller.dart';
import '../auth/session_store.dart';
import '../catalog/models/delivery_zone.dart';
import '../catalog/zone_repository.dart';
import 'models/place_models.dart';

/// Makes [address] the one the app delivers to now: Home browses its zone,
/// the header shows it and checkout sends orders there. It does not touch
/// the account default — that only changes when the customer asks.
Future<void> activateDeliveryAddress(
    SavedAddress address, DeliveryZone zone) async {
  final session = Get.find<SessionStore>();
  await Get.find<ZoneRepository>()
      .commitZone(zone, lat: address.lat, lng: address.lng);
  await session.saveDeliveryAddress(id: address.id, name: address.label);
  await session.saveDeliveryLabel(address.subtitle);
  if (Get.isRegistered<HomeController>()) {
    await Get.find<HomeController>().onDeliveryLocationChanged();
  }
}
