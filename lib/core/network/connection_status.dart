import 'package:get/get.dart';

/// Whether the last API request failed for lack of a connection (no
/// network, DNS, TLS or a timeout) rather than with an answer from the
/// server. Set by [ApiClient] on every request; the load error states read
/// it to say "You're offline" instead of "Something went wrong".
abstract final class ConnectionStatus {
  static final offline = false.obs;
}
