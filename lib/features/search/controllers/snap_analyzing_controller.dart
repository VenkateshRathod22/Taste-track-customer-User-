import 'dart:async';
import 'dart:typed_data';

import 'package:get/get.dart';
import 'package:phosphor_icons/phosphor_icons.dart';

import '../../../core/config/app_config_controller.dart';
import '../../../core/navigation/app_nav.dart';
import '../../../core/network/api_exception.dart';
import '../data/visual_search_repository.dart';

/// [rateLimited]: the 10-per-minute visual search limit (HTTP 429).
enum SnapAnalyzeFailure { none, noPhoto, failed, rateLimited, unavailable }

class SnapAnalyzingController extends GetxController {
  final step = 0.obs;
  final isSearching = true.obs;
  final failure = SnapAnalyzeFailure.none.obs;

  /// Icons for the three progress steps; labels are localized by the screen.
  static const stepIcons = [
    PhosphorIconsRegular.crosshairSimple,
    PhosphorIconsRegular.palette,
    PhosphorIconsRegular.magnifyingGlass,
  ];

  VisualSearchRepository get _repo => Get.find<VisualSearchRepository>();

  /// The shopper's photo, as handed over by the capture screen.
  late final Uint8List? imageBytes = _readBytes();
  late final String mimeType = _readMime();

  final _timers = <Timer>[];

  Uint8List? _readBytes() {
    final args = Get.arguments;
    if (args is Map) {
      final raw = args['bytes'];
      if (raw is Uint8List) return raw.isEmpty ? null : raw;
      if (raw is List<int> && raw.isNotEmpty) return Uint8List.fromList(raw);
    }
    return null;
  }

  String _readMime() {
    final args = Get.arguments;
    if (args is Map && args['mimeType'] is String) {
      return args['mimeType'] as String;
    }
    return 'image/jpeg';
  }

  @override
  void onInit() {
    super.onInit();
    _run();
  }

  @override
  void onClose() {
    _cancelTimers();
    super.onClose();
  }

  void retry() {
    if (isSearching.value) return;
    _run();
  }

  /// Back to the capture screen to take or pick another photo.
  void retake() => AppNav.back();

  /// Photo search is off on the server: carry on with a typed search.
  void searchByName() => AppNav.openSearch();

  void _cancelTimers() {
    for (final t in _timers) {
      t.cancel();
    }
    _timers.clear();
  }

  Future<void> _run() async {
    final bytes = imageBytes;
    if (bytes == null) {
      failure.value = SnapAnalyzeFailure.noPhoto;
      isSearching.value = false;
      return;
    }

    failure.value = SnapAnalyzeFailure.none;
    isSearching.value = true;
    step.value = 0;
    _cancelTimers();
    _timers
      ..add(Timer(const Duration(milliseconds: 500), () => step.value = 1))
      ..add(Timer(const Duration(milliseconds: 1100), () => step.value = 2));

    try {
      final result = await _repo.search(imageBytes: bytes, mimeType: mimeType);
      if (isClosed) return;
      _cancelTimers();
      AppNav.openSearch(snap: true, visualResult: result);
    } catch (e) {
      if (isClosed) return;
      _cancelTimers();
      failure.value = switch (e) {
        ApiException(statusCode: 429) => SnapAnalyzeFailure.rateLimited,
        // Turned off, or the server lost its AI key since the app started.
        ApiException(code: 'snap_unavailable' || 'snap_disabled') =>
          SnapAnalyzeFailure.unavailable,
        _ => SnapAnalyzeFailure.failed,
      };
      isSearching.value = false;
      if (failure.value == SnapAnalyzeFailure.unavailable &&
          Get.isRegistered<AppConfigController>()) {
        // Hides the camera buttons again.
        Get.find<AppConfigController>().refresh();
      }
    }
  }
}
