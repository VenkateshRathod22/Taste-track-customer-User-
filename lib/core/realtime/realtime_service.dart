import 'dart:async';

import 'package:get/get.dart';
import 'package:rapidmart_realtime/rapidmart_realtime.dart';

import '../auth/session_store.dart';
import '../network/http_client.dart';
import 'realtime_repository.dart';

/// Live order sync — Reverb (self-hosted) or Pusher, whichever the server
/// says (docs/REALTIME.md), through the shared `rapidmart_realtime` client.
///
/// One socket for the whole app, any number of channels at once. Screens call
/// [subscribe] for a channel's events and [unsubscribe] when they leave; claims
/// are counted, so two screens watching the same order don't fight over it.
///
/// Every failure path is soft. Realtime is a latency improvement over
/// polling, not the source of truth — callers keep a polling fallback
/// (AdaptivePoller), so a dead socket never surfaces as an error.
class RealtimeService extends GetxService {
  RealtimeService({
    RealtimeRepository? repository,
    SessionStore? sessionStore,
    RealtimeClient? client,
  }) {
    final store = sessionStore ?? Get.find<SessionStore>();
    final repo = repository ?? RealtimeRepository();
    this.client = client ??
        RealtimeClient(
          loadConfig: repo.fetchConfig,
          accessToken: () => store.accessToken,
          httpClient: newHttpClient(),
        );
  }

  late final RealtimeClient client;
  late final RealtimeLifecycleObserver _lifecycle = RealtimeLifecycleObserver(client);

  final _claims = <String, int>{};
  final _streams = <String, StreamController<RealtimeEvent>>{};
  final _feeds = <String, StreamSubscription<RealtimeEvent>>{};

  /// Exposed so screens can show a "live" indicator, and so controllers can
  /// decide how fast to poll.
  final isConnected = false.obs;

  /// False while realtime is off on the server (or not known yet) — callers
  /// should not wait on events that will never arrive.
  bool get isEnabled => client.isEnabled;

  /// Every reconnect (and return from the background): refetch, events may
  /// have been missed while the socket was down.
  Stream<void> get reconnected => client.reconnected;

  @override
  void onInit() {
    super.onInit();
    client.state.addListener(_syncState);
    _lifecycle.attach();
  }

  void _syncState() => isConnected.value = client.isConnected;

  /// Connects if there is anything to listen to. Safe to call repeatedly.
  Future<void> ensureConnected() => client.connect();

  /// Claims [channel] and returns its event stream (shared by every claimant).
  /// The stream stays open, and quiet, while realtime is unavailable.
  Stream<RealtimeEvent> subscribe(String channel) {
    _claims[channel] = (_claims[channel] ?? 0) + 1;
    final controller = _streams.putIfAbsent(channel, () => StreamController<RealtimeEvent>.broadcast());
    _feeds[channel] ??= client.subscribe(channel).listen(controller.add);
    return controller.stream;
  }

  /// Releases one claim on [channel]; leaves it once the last claim goes.
  Future<void> unsubscribe(String channel) async {
    final remaining = (_claims[channel] ?? 1) - 1;
    if (remaining > 0) {
      _claims[channel] = remaining;
      return;
    }
    _claims.remove(channel);
    await _feeds.remove(channel)?.cancel();
    await _streams.remove(channel)?.close();
  }

  /// Drops the connection and every channel — on sign-out, so the next user
  /// doesn't inherit the previous one's channels.
  Future<void> disconnect() async {
    for (final feed in _feeds.values) {
      await feed.cancel();
    }
    _feeds.clear();
    for (final controller in _streams.values) {
      await controller.close();
    }
    _streams.clear();
    _claims.clear();
    await client.disconnect();
    isConnected.value = false;
  }

  @override
  void onClose() {
    _lifecycle.detach();
    client.state.removeListener(_syncState);
    unawaited(disconnect());
    super.onClose();
  }
}
