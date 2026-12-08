import 'package:flutter_dotenv/flutter_dotenv.dart';

/// Static runtime configuration loaded from the `.env` file.
///
/// Remember to run `flutter pub run build_runner build` after defining
/// new values, or simply restart the app.
class AppConfig {
  AppConfig._();

  static String get supabaseUrl {
    final url = dotenv.env['SUPABASE_URL'] ?? '';
    if (url.isEmpty) {
      throw StateError(
        'SUPABASE_URL is missing. Copy .env.example to .env and fill it in.',
      );
    }
    return url;
  }

  static String get supabasePublishableKey {
    final key = dotenv.env['SUPABASE_ANON_KEY'] ?? '';
    if (key.isEmpty) {
      throw StateError(
        'SUPABASE_ANON_KEY is missing. Copy .env.example to .env and fill it in.',
      );
    }
    return key;
  }

  /// RevenueCat public SDK keys (Project settings → API keys). They are
  /// meant to ship inside the app. The secret key (sk_…) lives only in the
  /// Supabase Edge Functions.
  static String get revenueCatAndroidKey =>
      dotenv.env['REVENUECAT_ANDROID_KEY'] ?? '';
  static String get revenueCatIosKey => dotenv.env['REVENUECAT_IOS_KEY'] ?? '';

  /// Entitlement that unlocks Plus, as named in RevenueCat.
  static const String plusEntitlement = 'plus';

  static const String appName = 'Videospot';
  static const String supportEmail = 'gabrieleforestieri0912@gmail.com';

  /// Public site: legal pages linked from sign-in and account.
  static const String siteUrl = 'https://videospot-app.vercel.app';
  static const String privacyUrl = '$siteUrl/privacy';
  static const String termsUrl = '$siteUrl/termini';

  /// Notification channel used for background playback on Android.
  static const String audioChannelId = 'com.videospot.app.channel.audio';
  static const String audioChannelName = 'Videospot Playback';
}
