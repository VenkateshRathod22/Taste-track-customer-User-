/// Settings for the Taste Tracke customer app — edit these before you build it for
/// your phones or the stores (documentation: Mobile apps → Connect the apps
/// to your server).
abstract final class AppConfig {
  /// Your Taste Tracke server: the address of your website and admin, with
  /// https:// and no trailing slash, e.g. 'https://yourdomain.com'.
  ///
  /// Left empty, the app uses a server running on this computer
  /// (http://127.0.0.1:8001, or 10.0.2.2 from the Android emulator) — for
  /// development only.
  static const String baseUrl = '';

  /// Apple Pay through Stripe (optional). Your Apple merchant ID, like
  /// 'merchant.com.yourbrand' — see the documentation: Build for iOS →
  /// Apple Pay. Leave it empty to hide Apple Pay at checkout.
  static const String applePayMerchantId = '';
}
