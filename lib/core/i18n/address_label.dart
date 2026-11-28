import 'l10n.dart';

/// Address labels round-trip to the API as canonical English values
/// (`Home`, `Work`, `Other`), so they are stored untranslated and only
/// translated on the way to the screen.
///
/// A label the user typed themselves is passed through unchanged.
String addressLabelDisplay(AppLocalizations l10n, String label) {
  return switch (label.trim().toLowerCase()) {
    'home' => l10n.addressLabelHome,
    'work' => l10n.addressLabelWork,
    'other' => l10n.addressLabelOther,
    'current location' => l10n.addressLabelCurrent,
    _ => label,
  };
}

final _plusCode = RegExp(r'^[A-Z0-9]{4,8}\+[A-Z0-9]{2,3}\b\s*');

/// "V29Q+RMW, Central Jacob Lines, Karachi" → "Central Jacob Lines,
/// Karachi": Google's plus codes read as noise on screen. The stored
/// address keeps them.
String withoutPlusCode(String address) {
  final parts = address
      .split(',')
      .map((p) => p.trim().replaceFirst(_plusCode, ''))
      .where((p) => p.isNotEmpty)
      .toList();
  return parts.isEmpty ? address : parts.join(', ');
}
