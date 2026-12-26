import 'package:firebase_core/firebase_core.dart';
import 'package:flutter/foundation.dart';
import 'package:miani/core/config/app_config.dart';

/// Builds [FirebaseOptions] dynamically from `--dart-define` values so no
/// secrets or project credentials are committed to source control.
class DefaultFirebaseOptions {
  const DefaultFirebaseOptions._();

  static FirebaseOptions? get currentPlatform {
    if (!AppConfig.isFirebaseConfigured) return null;

    if (kIsWeb) {
      if (AppConfig.firebaseAppIdWeb.isEmpty) return null;
      return const FirebaseOptions(
        apiKey: AppConfig.firebaseApiKey,
        appId: AppConfig.firebaseAppIdWeb,
        messagingSenderId: AppConfig.firebaseMessagingSenderId,
        projectId: AppConfig.firebaseProjectId,
        authDomain: AppConfig.firebaseAuthDomain,
        storageBucket: AppConfig.firebaseStorageBucket,
      );
    }

    if (defaultTargetPlatform == TargetPlatform.android) {
      if (AppConfig.firebaseAppIdAndroid.isEmpty) return null;
      return const FirebaseOptions(
        apiKey: AppConfig.firebaseApiKey,
        appId: AppConfig.firebaseAppIdAndroid,
        messagingSenderId: AppConfig.firebaseMessagingSenderId,
        projectId: AppConfig.firebaseProjectId,
        storageBucket: AppConfig.firebaseStorageBucket,
      );
    }

    return null;
  }
}
