import 'package:shared_preferences/shared_preferences.dart';

/// Announcements the customer closed (`dismiss_key` = `sec_uid:version`,
/// spec §5.12), remembered across launches. Capped so it can't grow forever;
/// a republished section gets a new key and shows again.
class ScreenDismissals {
  ScreenDismissals(this._prefs, {this.limit = 200})
      : _keys = List.of(_prefs.getStringList(_storageKey) ?? const []);

  static const _storageKey = 'screen_dismissed_v1';

  final SharedPreferences _prefs;
  final int limit;
  final List<String> _keys;

  bool contains(String key) => _keys.contains(key);

  /// Forgets every dismissal — on sign-out, so the next account sees the
  /// announcements fresh.
  Future<void> clear() async {
    _keys.clear();
    await _prefs.remove(_storageKey);
  }

  Future<void> add(String key) async {
    if (key.isEmpty || _keys.contains(key)) return;
    _keys.add(key);
    while (_keys.length > limit) {
      _keys.removeAt(0);
    }
    await _prefs.setStringList(_storageKey, _keys);
  }
}
