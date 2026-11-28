import 'package:geolocator/geolocator.dart';

import 'current_position.dart';

/// "You seem far from this address" (UI_UX_IMPROVEMENTS §4.7): compares
/// the phone's position with the delivery address. Never asks for location
/// permission — only checks when it was already granted — and never blocks.
abstract final class LocationMismatch {
  /// Farther than this from the address reads as "somewhere else".
  static const thresholdMeters = 2000.0;

  /// The customer closed the warning: quiet for the rest of the session.
  static bool _dismissed = false;

  static void dismiss() => _dismissed = true;

  /// True when the device is known to be more than [thresholdMeters] from
  /// [lat] / [lng]. Any failure (no permission, no fix, timeout) is false.
  static Future<bool> isFarFrom(double? lat, double? lng) async {
    if (_dismissed || lat == null || lng == null) return false;
    try {
      final permission = await Geolocator.checkPermission();
      if (permission != LocationPermission.whileInUse &&
          permission != LocationPermission.always) {
        return false;
      }
      final position = await Geolocator.getLastKnownPosition() ??
          await currentPosition(
            accuracy: LocationAccuracy.low,
            timeLimit: const Duration(seconds: 4),
          );
      return Geolocator.distanceBetween(
              position.latitude, position.longitude, lat, lng) >
          thresholdMeters;
    } catch (_) {
      return false;
    }
  }
}
