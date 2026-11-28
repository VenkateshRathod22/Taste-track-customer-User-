import 'dart:async';

import 'package:flutter/material.dart';
import 'package:get/get.dart';

import '../../../core/catalog/restaurant_repository.dart';
import '../../../core/catalog/zone_repository.dart';
import '../../search/data/search_products.dart';
import '../../sellers/data/sellers.dart';

class FoodSearchController extends GetxController {
  final searchTextController = TextEditingController();
  final searchFocusNode = FocusNode();

  final query = ''.obs;
  final restaurants = <Seller>[].obs;

  /// Dishes whose name matches, from restaurants delivering to the zone.
  final dishes = <SearchProduct>[].obs;

  /// No delivery zone yet — the screen asks for a location.
  final needsLocation = false.obs;

  /// Bumped per request so a slow older response can't overwrite a newer one.
  int _token = 0;
  final isLoading = false.obs;
  final hasSearched = false.obs;

  /// The last search request failed — show Retry, not "no results".
  final loadFailed = false.obs;

  Timer? _debounce;

  RestaurantRepository get _restaurants => Get.find<RestaurantRepository>();
  ZoneRepository get _zones => Get.find<ZoneRepository>();

  bool get showEmptyState => !hasSearched.value && query.value.trim().isEmpty;

  @override
  void onInit() {
    super.onInit();
    searchTextController.addListener(_onQueryChanged);
    searchFocusNode.requestFocus();
  }

  @override
  void onClose() {
    _debounce?.cancel();
    searchTextController.removeListener(_onQueryChanged);
    searchTextController.dispose();
    searchFocusNode.dispose();
    super.onClose();
  }

  void _onQueryChanged() {
    query.value = searchTextController.text;
    _debounce?.cancel();
    final trimmed = query.value.trim();
    if (trimmed.isEmpty) {
      hasSearched.value = false;
      _token++;
      isLoading.value = false;
      restaurants.clear();
      dishes.clear();
      return;
    }
    _debounce = Timer(const Duration(milliseconds: 350), () => search(trimmed));
  }

  Future<void> search(String term) async {
    final trimmed = term.trim();
    if (trimmed.isEmpty) return;

    final token = ++_token;
    isLoading.value = true;
    hasSearched.value = true;
    loadFailed.value = false;

    try {
      final zoneId = _zones.activeZone?.id;
      needsLocation.value = zoneId == null;
      if (zoneId == null) {
        restaurants.clear();
        dishes.clear();
        return;
      }
      final results = await Future.wait([
        _restaurants.fetchRestaurants(
            search: trimmed, zoneId: zoneId, perPage: 30),
        _restaurants.searchDishes(search: trimmed, zoneId: zoneId, perPage: 30),
      ]);
      if (token != _token) return;
      restaurants.assignAll(openFirst(results[0] as List<Seller>));
      dishes.assignAll(results[1] as List<SearchProduct>);
    } catch (_) {
      if (token != _token) return;
      restaurants.clear();
      dishes.clear();
      loadFailed.value = true;
    } finally {
      if (token == _token) isLoading.value = false;
    }
  }

  void retry() => search(query.value);

  void clearQuery() {
    searchTextController.clear();
    query.value = '';
    hasSearched.value = false;
    _token++;
    isLoading.value = false;
    restaurants.clear();
    dishes.clear();
    searchFocusNode.requestFocus();
  }
}
