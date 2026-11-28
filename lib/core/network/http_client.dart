import 'dart:io';

import 'package:http/http.dart' as http;
import 'package:http/io_client.dart';

/// An HTTP client that drops idle connections before the server does.
///
/// LiteSpeed and Apache close an idle keep-alive connection after 5 seconds;
/// dart:io keeps it for 15 and reuses it, so a request sent 5–15 seconds after
/// the last one could go out on a closed socket and fail as "couldn't reach
/// the server". Use this instead of `http.Client()` for anything long-lived.
http.Client newHttpClient() =>
    IOClient(HttpClient()..idleTimeout = const Duration(seconds: 3));
