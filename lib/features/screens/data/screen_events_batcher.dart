import 'dart:async';
import 'dart:convert';

import 'package:flutter/widgets.dart';
import 'package:http/http.dart' as http;
import 'package:rapidmart_screens/rapidmart_screens.dart';

import '../../../core/config/api_config.dart';
import '../../../core/network/http_client.dart';
import 'screen_request_context.dart';

/// Posts one batch; returns the HTTP status (throws on network failure).
typedef ScreenEventsSender = Future<int> Function(
    List<Map<String, dynamic>> events);

/// Queues Screen Builder analytics (spec §6.6) and posts them to
/// `POST /api/screen-events`:
///
/// - every [interval] (15 s) while there is something queued,
/// - and whenever the app leaves the foreground (inactive / hidden / paused).
///
/// At most [maxBatch] (100, the API limit) events per request; a flush keeps
/// sending batches until the queue is empty. A 2xx or any 4xx drops the batch
/// (4xx won't get better by retrying); 5xx or a network error keeps it for
/// the next flush. The queue is capped at [maxQueue], oldest dropped first.
///
/// Impressions are already deduped per screen session by `ScreenView`.
class ScreenEventsBatcher with WidgetsBindingObserver {
  ScreenEventsBatcher({
    ScreenEventsSender? send,
    this.interval = const Duration(seconds: 15),
    this.maxBatch = 100,
    this.maxQueue = 1000,
    bool observeLifecycle = true,
  }) : _send = send ?? _httpSender() {
    if (observeLifecycle) WidgetsBinding.instance.addObserver(this);
    _observing = observeLifecycle;
  }

  final ScreenEventsSender _send;
  final Duration interval;
  final int maxBatch;
  final int maxQueue;

  final List<Map<String, dynamic>> _queue = [];
  Timer? _timer;
  Future<void>? _inFlight;
  bool _observing = false;
  bool _disposed = false;

  int get pending => _queue.length;

  void add(ScreenEvent event) {
    if (_disposed) return;
    _queue.add(event.toJson());
    if (_queue.length > maxQueue) {
      _queue.removeRange(0, _queue.length - maxQueue);
    }
    _timer ??= Timer(interval, () {
      _timer = null;
      flush();
    });
  }

  /// Sends everything queued now. Concurrent calls share one run.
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
      final delivered = status >= 200 && status < 300;
      final rejected = status >= 400 && status < 500;
      if (delivered || rejected) {
        _queue.removeRange(0, batch.length.clamp(0, _queue.length));
        continue;
      }
      // Server error / offline: keep the batch and try again later.
      if (!_disposed && _queue.isNotEmpty) {
        _timer ??= Timer(interval, () {
          _timer = null;
          flush();
        });
      }
      return;
    }
  }

  @override
  void didChangeAppLifecycleState(AppLifecycleState state) {
    switch (state) {
      case AppLifecycleState.inactive:
      case AppLifecycleState.hidden:
      case AppLifecycleState.paused:
      case AppLifecycleState.detached:
        if (_queue.isNotEmpty) flush();
      case AppLifecycleState.resumed:
        break;
    }
  }

  void dispose() {
    _disposed = true;
    _timer?.cancel();
    _timer = null;
    if (_observing) WidgetsBinding.instance.removeObserver(this);
  }

  static ScreenEventsSender _httpSender({http.Client? client}) {
    final http.Client c = client ?? newHttpClient();
    return (events) async {
      final ctx = ScreenRequestContext.current();
      final uri = Uri.parse('${ApiConfig.baseUrl}/api/screen-events')
          .replace(queryParameters: ctx.query.isEmpty ? null : ctx.query);
      final response = await c
          .post(
            uri,
            headers: {...ctx.headers, 'Content-Type': 'application/json'},
            body: jsonEncode({'events': events}),
          )
          .timeout(const Duration(seconds: 15));
      return response.statusCode;
    };
  }
}
