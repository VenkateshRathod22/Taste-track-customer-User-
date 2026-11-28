import '../config/api_config.dart';
import '../network/api_client.dart';
import 'models/realtime_models.dart';

class RealtimeRepository {
  RealtimeRepository({ApiClient? client}) : _client = client ?? ApiClient();

  final ApiClient _client;

  /// Fetches the websocket details (Reverb or Pusher).
  ///
  /// Never throws: realtime is an enhancement over polling, so a backend that
  /// is old, down or misconfigured degrades to "disabled" rather than taking
  /// the tracking screen down with it.
  Future<RealtimeConfig> fetchConfig() async {
    try {
      final response = await _client.get('/api/realtime/config');
      return RealtimeConfig.fromJson(response, apiBaseUrl: ApiConfig.baseUrl);
    } catch (_) {
      return const RealtimeConfig.disabled();
    }
  }
}
