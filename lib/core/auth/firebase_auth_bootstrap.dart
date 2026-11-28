import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter/foundation.dart';

/// Optional dev helpers for Firebase phone auth.
///
/// Use only with phone numbers whitelisted in Firebase Console
/// (Authentication → Sign-in method → Phone → Phone numbers for testing).
class FirebaseAuthBootstrap {
  const FirebaseAuthBootstrap._();

  static const _testingFlag = bool.fromEnvironment('FIREBASE_AUTH_TESTING');

  static Future<void> configure() async {
    if (!kDebugMode || !_testingFlag) return;

    await FirebaseAuth.instance.setSettings(
      appVerificationDisabledForTesting: true,
    );
  }
}
