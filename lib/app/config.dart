import 'dart:io' show Platform;

/// App-wide settings. Since version 2.0 the app talks to the nestiy.com API
/// (the same accounts as the website and the Smart Office app) instead of
/// Firebase. Firebase stays only for push notifications and the one-time
/// hand-off of people still signed in from version 1.
class AppConfig {
  AppConfig._();

  /// Website the API lives on. Override for testing with
  /// `--dart-define=NESTIY_SITE=http://10.0.2.2:8099`.
  static const String siteUrl = String.fromEnvironment('NESTIY_SITE', defaultValue: 'https://www.nestiy.com');

  static String get apiBase => '$siteUrl/api';

  /// Turns a path the API returns (e.g. a photo's `/api/photos.php?...`) into a full address.
  static String absolute(String pathOrUrl) =>
      pathOrUrl.startsWith('http') ? pathOrUrl : '$siteUrl$pathOrUrl';

  static const String supportEmail = 'hello@nestiy.com';

  /// Google sign-in keeps the Google clients of the app's Firebase project; nestiy.com
  /// accepts their tokens (google_app_client_ids in the website's config.php).
  /// Android asks Google for a token addressed to the project's web client.
  static const String googleServerClientId = '482392428890-n358j9emt3chvd4n9emi4vdmf3viubie.apps.googleusercontent.com';

  /// The iOS client (GoogleService-Info.plist CLIENT_ID); must match the URL scheme in Info.plist.
  static const String googleIosClientId = '482392428890-h7l1sv5142km8bhmul0oomqrrg1nhgja.apps.googleusercontent.com';

  /// Sent as `X-Nestiy-Device` so people can tell their signed-in devices apart.
  static String get deviceLabel => Platform.isIOS ? 'Nestiy for iPhone' : 'Nestiy for Android';
}
