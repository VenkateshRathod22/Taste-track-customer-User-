import 'package:get/get.dart';

import '../../../core/catalog/catalog_repository.dart';
import '../../features/categories/data/categories.dart';

class CatalogController extends GetxController {
  final isLoading = true.obs;
  final categories = <CategoryItem>[].obs;
  final groceryCategories = <CategoryItem>[].obs;
  final pharmacyCategories = <CategoryItem>[].obs;
  final shopsCategories = <CategoryItem>[].obs;
  final foodCategories = <CategoryItem>[].obs;
  final errorMessage = ''.obs;

  CatalogRepository get _catalog => Get.find<CatalogRepository>();

  @override
  void onInit() {
    super.onInit();
    loadCategories();
    loadModuleCategories();
  }

  Future<void> loadCategories({bool force = false}) async {
    isLoading.value = true;
    errorMessage.value = '';

    try {
      categories.assignAll(await _catalog.fetchCategories(force: force));
    } catch (error) {
      // Keep whatever was loaded before; the screen shows an error + Retry
      // when there's nothing to show.
      errorMessage.value = error.toString();
    } finally {
      isLoading.value = false;
    }
  }

  Future<void> loadModuleCategories({bool force = false}) async {
    await Future.wait([
      _loadModule('grocery', groceryCategories, force: force),
      _loadModule('pharmacy', pharmacyCategories, force: force),
      _loadModule('shops', shopsCategories, force: force),
      _loadModule('food', foodCategories, force: force),
    ]);
  }

  Future<void> _loadModule(String module, RxList<CategoryItem> target,
      {required bool force}) async {
    try {
      target.assignAll(
          await _catalog.fetchCategories(module: module, force: force));
    } catch (_) {
      // Module category rails are supplementary — leave empty on failure
      // rather than surfacing an error state on top of the module screen.
    }
  }

  List<CategoryItem> get featuredCategories =>
      categories.where((category) => category.featured).toList(growable: false);
}
