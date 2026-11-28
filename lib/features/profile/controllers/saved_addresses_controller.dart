import 'package:get/get.dart';

import '../../../core/auth/auth_repository.dart';
import '../../../core/auth/session_store.dart';
import '../../../core/location/models/place_models.dart';
import '../../../core/location/places_repository.dart';
import '../../home/controllers/home_controller.dart';

/// Saved addresses list — reads and mutates `/api/addresses`.
class SavedAddressesController extends GetxController {
  final addresses = <SavedAddress>[].obs;
  final isLoading = true.obs;
  final errorMessage = ''.obs;

  /// Id of the row whose default/delete request is in flight, so only that
  /// row shows a spinner.
  final busyId = RxnInt();

  PlacesRepository get _places => Get.find<PlacesRepository>();
  AuthRepository get _auth => Get.find<AuthRepository>();
  SessionStore get _session => Get.find<SessionStore>();

  @override
  void onInit() {
    super.onInit();
    load();
  }

  Future<void> load() async {
    isLoading.value = true;
    errorMessage.value = '';

    try {
      addresses.assignAll(await _places.listAddresses());
    } catch (error) {
      addresses.clear();
      errorMessage.value = _auth.mapAuthError(error);
    } finally {
      isLoading.value = false;
    }
  }

  Future<void> setDefault(SavedAddress address) async {
    if (address.isDefault || busyId.value != null) return;

    busyId.value = address.id;
    errorMessage.value = '';

    try {
      await _places.setDefaultAddress(address.id);
      // Chosen as the default: deliver there from now on too.
      await _session.saveDeliveryAddress(id: address.id, name: address.label);
      await _session.saveDeliveryLabel(address.subtitle);
      await _refreshHome();
      await load();
    } catch (error) {
      errorMessage.value = _auth.mapAuthError(error);
    } finally {
      busyId.value = null;
    }
  }

  Future<void> _refreshHome() async {
    if (Get.isRegistered<HomeController>()) {
      await Get.find<HomeController>().onDeliveryLocationChanged();
    }
  }
}
