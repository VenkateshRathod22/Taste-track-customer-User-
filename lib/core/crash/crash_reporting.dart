import 'package:firebase_crashlytics/firebase_crashlytics.dart';
import 'package:flutter/foundation.dart';

/// Crash reporting (Firebase Crashlytics). Call [init] right after
/// `Firebase.initializeApp`: from then on uncaught Flutter framework errors
/// and uncaught async errors are recorded.
///
/// Debug builds keep collection off (errors still print to the console as
/// usual), so local development never pollutes the dashboard.
abstract final class CrashReporting {
  static bool _enabled = false;

  static Future<void> init() async {
    try {
      final crashlytics = FirebaseCrashlytics.instance;
      await crashlytics.setCrashlyticsCollectionEnabled(!kDebugMode);
      _enabled = true;

      FlutterError.onError = (details) {
        FlutterError.presentError(details);
        crashlytics.recordFlutterFatalError(details);
      };
      PlatformDispatcher.instance.onError = (error, stack) {
        crashlytics.recordError(error, stack, fatal: true);
        // Logged in debug; the default handler would only print it too.
        debugPrint('Uncaught error: $error');
        return true;
      };
    } catch (error) {
      // No Firebase config on this build (or a test): keep the defaults.
      debugPrint('crash reporting unavailable: $error');
    }
  }

  /// Ties reports to the signed-in account (its id only — never personal
  /// details). Null clears it after sign-out.
  static void setUser(String? id) {
    if (!_enabled) return;
    try {
      FirebaseCrashlytics.instance.setUserIdentifier(id ?? '');
    } catch (_) {}
  }

  /// A handled error worth knowing about (non-fatal).
  static void record(Object error, StackTrace? stack, {String? reason}) {
    if (!_enabled) return;
    try {
      FirebaseCrashlytics.instance.recordError(error, stack, reason: reason);
    } catch (_) {}
  }
}
