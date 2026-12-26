import 'package:firebase_core/firebase_core.dart';
import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:media_kit/media_kit.dart';
import 'package:miani/app.dart';
import 'package:miani/core/providers.dart';
import 'package:miani/features/auth/data/firebase_options.dart';
import 'package:shared_preferences/shared_preferences.dart';

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();

  // Initialize native media_kit engine on Android/desktop.
  if (!kIsWeb) {
    try {
      MediaKit.ensureInitialized();
    } catch (_) {
      // Safe fallback in test or unsupported environments.
    }
  }

  final prefs = await SharedPreferences.getInstance();

  var firebaseReady = false;
  final firebaseOptions = DefaultFirebaseOptions.currentPlatform;
  if (firebaseOptions != null) {
    try {
      await Firebase.initializeApp(options: firebaseOptions);
      firebaseReady = true;
    } catch (_) {
      firebaseReady = false;
    }
  }

  runApp(
    ProviderScope(
      overrides: [
        sharedPreferencesProvider.overrideWithValue(prefs),
        firebaseReadyProvider.overrideWithValue(firebaseReady),
      ],
      child: const MiAniApp(),
    ),
  );
}
