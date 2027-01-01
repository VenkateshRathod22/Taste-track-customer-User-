import 'dart:developer';

import 'package:get/get.dart';
import 'package:rapidmart_customer/core/network/api_client.dart';
import 'package:rapidmart_customer/features/sellers/controllers/seller_credit_controller.dart';
import 'package:shared_preferences/shared_preferences.dart';

class Init {
  initialize() async {
    try {
      final sharedPreferences = await SharedPreferences.getInstance();
      Get.lazyPut<SharedPreferences>(() => sharedPreferences);

      // ApiClient
      Get.lazyPut(() => ApiClient());

      // Get.lazyPut(() => NotificationRepo(apiClient: Get.find()));

      // Get Controller's...
      Get.lazyPut(() => SellerCreditController());
    } catch (e) {
      log('---- ${e.toString()} ----', name: "ERROR AT initialize()");
    }
  }
}
