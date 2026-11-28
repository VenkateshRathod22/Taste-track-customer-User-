/// When the "How was your order?" sheet may ask the server for a prompt.
///
/// Pure state, no Flutter or GetX, so the rules are unit-tested:
///
///  - only for a signed-in customer ([userKey] non-empty),
///  - once per session: one check per signed-in user per app run — a resume
///    is a new session only after the app sat in the background for
///    [newSessionAfter] (so flipping to another app and back never re-asks),
///  - only while the host (the home tab, nothing pushed or open on top of it)
///    is visible — never during checkout/payment, over a dialog or sheet, or
///    over the tracking screen of an active order,
///  - never two checks at once.
class ReviewPromptGate {
  ReviewPromptGate({
    this.newSessionAfter = const Duration(minutes: 30),
    DateTime Function()? clock,
  }) : _clock = clock ?? DateTime.now;

  final Duration newSessionAfter;
  final DateTime Function() _clock;

  String? _checkedFor;
  DateTime? _backgroundedAt;
  bool _inFlight = false;

  bool get inFlight => _inFlight;

  bool shouldCheck({required String? userKey, required bool hostVisible}) {
    if (userKey == null || userKey.isEmpty) return false;
    if (!hostVisible || _inFlight) return false;
    return _checkedFor != userKey;
  }

  /// Marks this session as checked before the request goes out, so a slow or
  /// failed request is never retried within the same session.
  void begin(String userKey) {
    _checkedFor = userKey;
    _inFlight = true;
  }

  void end() => _inFlight = false;

  void onBackgrounded() => _backgroundedAt ??= _clock();

  void onResumed() {
    final since = _backgroundedAt;
    _backgroundedAt = null;
    if (since != null && _clock().difference(since) >= newSessionAfter) {
      _checkedFor = null;
    }
  }

  /// Whether the sheet may be shown right now.
  static bool hostVisible({
    required bool routeIsCurrent,
    required int tabIndex,
    bool dialogOpen = false,
    bool bottomSheetOpen = false,
  }) =>
      routeIsCurrent && tabIndex == 0 && !dialogOpen && !bottomSheetOpen;
}
