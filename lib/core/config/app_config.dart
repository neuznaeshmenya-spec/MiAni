/// Build-time configuration injected via `--dart-define` flags.
class AppConfig {
  const AppConfig._();

  static const String kodikToken = String.fromEnvironment('KODIK_TOKEN');
  static const String streamProxyUrl =
      String.fromEnvironment('STREAM_PROXY_URL');

  static const String firebaseApiKey =
      String.fromEnvironment('FIREBASE_API_KEY');
  static const String firebaseAppIdAndroid =
      String.fromEnvironment('FIREBASE_APP_ID_ANDROID');
  static const String firebaseAppIdWeb =
      String.fromEnvironment('FIREBASE_APP_ID_WEB');
  static const String firebaseMessagingSenderId =
      String.fromEnvironment('FIREBASE_MESSAGING_SENDER_ID');
  static const String firebaseProjectId =
      String.fromEnvironment('FIREBASE_PROJECT_ID');
  static const String firebaseAuthDomain =
      String.fromEnvironment('FIREBASE_AUTH_DOMAIN');
  static const String firebaseStorageBucket =
      String.fromEnvironment('FIREBASE_STORAGE_BUCKET');
  static const String googleWebClientId =
      String.fromEnvironment('GOOGLE_WEB_CLIENT_ID');

  static const String shikimoriBaseUrl = 'https://shikimori.one';
  static const String jikanBaseUrl = 'https://api.jikan.moe/v4';
  static const String anilistGraphQlUrl = 'https://graphql.anilist.co';
  static const String traceMoeBaseUrl = 'https://api.trace.moe';
  static const String kodikBaseUrl = 'https://kodikapi.com';
  static const String aniSkipBaseUrl = 'https://api.aniskip.com/v2';

  static bool get isFirebaseConfigured =>
      firebaseApiKey.isNotEmpty &&
      firebaseProjectId.isNotEmpty &&
      firebaseMessagingSenderId.isNotEmpty &&
      (firebaseAppIdAndroid.isNotEmpty || firebaseAppIdWeb.isNotEmpty);

  static String normalizeProxyUrl(String? raw) {
    final value = (raw ?? '').trim();
    if (value.isEmpty) return '';
    return value.endsWith('/') ? value.substring(0, value.length - 1) : value;
  }
}
