import 'package:flutter/foundation.dart';
import 'package:geolocator/geolocator.dart';

/// The device's position for "Use my current location".
///
/// On Android, geolocator goes through Google's fused provider, which first
/// asks the customer to turn on Google Location Accuracy. Saying "No thanks"
/// makes it report the location service as disabled even though GPS is on —
/// so that answer falls back to the platform's own location manager (GPS /
/// network) instead of failing.
Future<Position> currentPosition({
  LocationAccuracy accuracy = LocationAccuracy.high,
  Duration? timeLimit,
}) async {
  try {
    return await Geolocator.getCurrentPosition(
      locationSettings:
          LocationSettings(accuracy: accuracy, timeLimit: timeLimit),
    );
  } on LocationServiceDisabledException {
    if (defaultTargetPlatform != TargetPlatform.android ||
        !await Geolocator.isLocationServiceEnabled()) {
      rethrow;
    }
    return Geolocator.getCurrentPosition(
      locationSettings: AndroidSettings(
        accuracy: accuracy,
        timeLimit: timeLimit,
        forceLocationManager: true,
      ),
    );
  }
}
