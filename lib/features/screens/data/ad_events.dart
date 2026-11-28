import 'dart:async';
import 'dart:convert';

import 'package:flutter/widgets.dart';
import 'package:http/http.dart' as http;
import 'package:rapidmart_screens/rapidmart_screens.dart' show ScreenEventType;

import '../../../core/config/api_config.dart';
import 'screen_request_context.dart';

/// Posts one batch of `{ad, type}` events; returns the HTTP status.
typedef AdEventsSender = Future<int> Function(
    List<Map<String, dynamic>> events);

/// Sponsored placements' impressions and taps (`POST /api/ad-events`):
/// batched every [interval] and when the app leaves the foreground, at most
/// [maxBatch] per request (the API limit). An ad counts one impression per
/// [impressionWindow] on this device, however often its section scrolls by.
/// 2xx / 4xx drop the batch; 5xx or offline keep it for the next flush.
class AdEvents with WidgetsBindingObserver {
  AdEvents({
    AdEventsSender? send,
    this.interval = const Duration(seconds: 10),
    this.maxBatch = 50,
    this.impressionWindow = const Duration(minutes: 30),
    bool observeLifecycle = true,
    DateTime Function()? now,
  })  : _send = send ?? _httpSender(),
        _now = now ?? DateTime.now {
    if (observeLifecycle) WidgetsBinding.instance.addObserver(this);
  }

  static AdEvents? _instance;

  /// The app-wide reporter.
  static AdEvents get instance => _instance ??= AdEvents();

  final AdEventsSender _send;
  final DateTime Function() _now;
  final Duration interval;
  final int maxBatch;
  final Duration impressionWindow;

  final List<Map<String, dynamic>> _queue = [];
  final Map<int, DateTime> _seen = {};
  Timer? _timer;
  Future<void>? _inFlight;

  int get pending => _queue.length;

  void add(int adId, ScreenEventType type) {
    if (type == ScreenEventType.impression) {
      final last = _seen[adId];
      final now = _now();
      if (last != null && now.difference(last) < impressionWindow) return;
      _seen[adId] = now;
    }
    _queue.add({
      'ad': adId,
      'type': type == ScreenEventType.tap ? 'tap' : 'impression'
    });
    if (_queue.length > 500) _queue.removeRange(0, _queue.length - 500);
    _timer ??= Timer(interval, () {
      _timer = null;
      flush();
    });
  }

  Future<void> flush() {
    _timer?.cancel();
    _timer = null;
    return _inFlight ??= _drain().whenComplete(() => _inFlight = null);
  }

  Future<void> _drain() async {
    while (_queue.isNotEmpty) {
      final batch = _queue.take(maxBatch).toList();
      int status;
      try {
        status = await _send(batch);
      } catch (_) {
        status = -1;
      }
      if (status >= 200 && status < 500) {
        _queue.removeRange(0, batch.length.clamp(0, _queue.length));
        continue;
      }
      _timer ??= Timer(interval, () {
        _timer = null;
        flush();
      });
      return;
    }
  }

  @override
  void didChangeAppLifecycleState(AppLifecycleState state) {
    if (state != AppLifecycleState.resumed && _queue.isNotEmpty) flush();
  }

  static AdEventsSender _httpSender() {
    final client = http.Client();
    return (events) async {
      final ctx = ScreenRequestContext.current();
      final response = await client
          .post(
            Uri.parse('${ApiConfig.baseUrl}/api/ad-events'),
            headers: {...ctx.headers, 'Content-Type': 'application/json'},
            body: jsonEncode({'events': events}),
          )
          .timeout(const Duration(seconds: 15));
      return response.statusCode;
    };
  }
}
