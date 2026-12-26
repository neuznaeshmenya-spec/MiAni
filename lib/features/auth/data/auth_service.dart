import 'dart:async';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter/foundation.dart';
import 'package:google_sign_in/google_sign_in.dart';
import 'package:miani/core/config/app_config.dart';
import 'package:miani/features/auth/domain/app_user.dart';

/// Handles Firebase Google Sign-In with graceful guest fallback when Firebase
/// is not configured.
class AuthService {
  AuthService({required this.firebaseReady});

  final bool firebaseReady;
  bool _googleInitialized = false;

  FirebaseAuth? get _auth => firebaseReady ? FirebaseAuth.instance : null;

  AppUser get currentUser {
    final user = _auth?.currentUser;
    if (user == null) return AppUser.guest;
    return _mapUser(user);
  }

  Stream<AppUser> authStateChanges() {
    final auth = _auth;
    if (auth == null) {
      return Stream<AppUser>.value(AppUser.guest);
    }
    return auth.authStateChanges().map(
          (user) => user == null ? AppUser.guest : _mapUser(user),
        );
  }

  Future<AppUser> signInWithGoogle() async {
    final auth = _auth;
    if (auth == null) {
      throw StateError('Firebase is not configured');
    }

    if (kIsWeb) {
      final provider = GoogleAuthProvider()
        ..setCustomParameters({'prompt': 'select_account'});
      final credential = await auth.signInWithPopup(provider);
      final user = credential.user;
      if (user == null) return AppUser.guest;
      return _mapUser(user);
    }

    // Android / google_sign_in 7.x singleton flow.
    if (!_googleInitialized) {
      await GoogleSignIn.instance.initialize(
        serverClientId: AppConfig.googleWebClientId.isEmpty
            ? null
            : AppConfig.googleWebClientId,
      );
      _googleInitialized = true;
    }

    final account = await GoogleSignIn.instance.authenticate();
    final idToken = account.authentication.idToken;
    if (idToken == null || idToken.isEmpty) {
      throw StateError('Failed to obtain Google ID token');
    }

    final oauthCredential = GoogleAuthProvider.credential(idToken: idToken);
    final result = await auth.signInWithCredential(oauthCredential);
    final user = result.user;
    if (user == null) return AppUser.guest;
    return _mapUser(user);
  }

  Future<void> signOut() async {
    final auth = _auth;
    if (auth == null) return;
    if (!kIsWeb && _googleInitialized) {
      try {
        await GoogleSignIn.instance.signOut();
      } catch (_) {}
    }
    await auth.signOut();
  }

  AppUser _mapUser(User user) => AppUser(
        uid: user.uid,
        displayName: user.displayName,
        email: user.email,
        photoUrl: user.photoURL,
        isGuest: false,
      );
}
