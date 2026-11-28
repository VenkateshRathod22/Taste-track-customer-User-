import 'package:get/get.dart';

import '../controllers/search_controller.dart';

/// One controller per search page, tagged like ProductDetailBinding. Search
/// can sit in the stack more than once (search → product → store → "search
/// in category", or search → Snap → results): a shared lazyPut would hand
/// the new page the old controller, whose `onInit` already ran, so its route
/// arguments (query, category, Snap result) would be dropped.
class SearchBinding extends Bindings {
  static int _seq = 0;
  static String lastTag = '';

  @override
  void dependencies() {
    lastTag = 'search-${_seq++}';
    Get.put(SearchController(), tag: lastTag);
  }
}
