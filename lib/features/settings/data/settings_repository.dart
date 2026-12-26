import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:miani/core/storage/local_store.dart';
import 'package:miani/features/settings/domain/app_settings.dart';

class SettingsRepository {
  SettingsRepository({
    required this._store,
    required this._firebaseReady,
  });

  final LocalStore _store;
  final bool _firebaseReady;

  static const String _localKey = 'miani_settings_v1';

  AppSettings loadLocal() {
    final json = _store.readJsonMap(_localKey);
    if (json == null) return const AppSettings();
    return AppSettings.fromJson(json);
  }

  Future<void> saveLocal(AppSettings settings) =>
      _store.writeJsonMap(_localKey, settings.toJson());

  Future<AppSettings?> fetchRemote(String uid) async {
    if (!_firebaseReady || uid.isEmpty || uid == 'guest') return null;
    try {
      final doc = await FirebaseFirestore.instance
          .collection('users')
          .doc(uid)
          .collection('settings')
          .doc('preferences')
          .get();
      final data = doc.data();
      if (data == null) return null;
      return AppSettings.fromJson(data);
    } catch (_) {
      return null;
    }
  }

  Future<void> saveRemote(String uid, AppSettings settings) async {
    if (!_firebaseReady || uid.isEmpty || uid == 'guest') return;
    try {
      await FirebaseFirestore.instance
          .collection('users')
          .doc(uid)
          .collection('settings')
          .doc('preferences')
          .set(
        {
          ...settings.toJson(),
          // Avoid syncing secret tokens across accounts unexpectedly if blank.
          'updatedAt': DateTime.now().toUtc().toIso8601String(),
        },
        SetOptions(merge: true),
      );
    } catch (_) {
      // Keep local state authoritative while offline.
    }
  }
}
