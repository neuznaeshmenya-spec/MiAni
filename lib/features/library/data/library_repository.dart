import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:miani/core/storage/local_store.dart';
import 'package:miani/features/library/domain/library_entry.dart';

/// Persists each user's anime library strictly partitioned by `uid`.
///
/// Local storage keys are scoped (`miani_library_v1_<uid>`) and Firestore paths
/// are scoped (`users/<uid>/library/<shikimoriId>`) so friends' accounts can
/// never mix.
class LibraryRepository {
  LibraryRepository({
    required this._store,
    required this._firebaseReady,
  });

  final LocalStore _store;
  final bool _firebaseReady;

  String _localKey(String uid) => 'miani_library_v1_$uid';

  CollectionReference<Map<String, dynamic>> _remoteCol(String uid) =>
      FirebaseFirestore.instance.collection('users').doc(uid).collection('library');

  Map<int, LibraryEntry> loadLocal(String uid) {
    final list = _store.readJsonList(_localKey(uid));
    if (list == null) return <int, LibraryEntry>{};
    final result = <int, LibraryEntry>{};
    for (final raw in list) {
      if (raw is! Map) continue;
      try {
        final entry = LibraryEntry.fromJson(Map<String, dynamic>.from(raw));
        result[entry.shikimoriId] = entry;
      } catch (_) {
        continue;
      }
    }
    return result;
  }

  Future<void> saveLocal(String uid, Map<int, LibraryEntry> entries) async {
    final encoded = entries.values.map((e) => e.toJson()).toList();
    await _store.writeJsonList(_localKey(uid), encoded);
  }

  Future<Map<int, LibraryEntry>> fetchRemote(String uid) async {
    if (!_firebaseReady || uid.isEmpty || uid == 'guest') {
      return <int, LibraryEntry>{};
    }
    final snapshot = await _remoteCol(uid).get();
    final map = <int, LibraryEntry>{};
    for (final doc in snapshot.docs) {
      try {
        final entry = LibraryEntry.fromJson(doc.data());
        map[entry.shikimoriId] = entry;
      } catch (_) {
        continue;
      }
    }
    return map;
  }

  Future<void> upsertRemote(String uid, LibraryEntry entry) async {
    if (!_firebaseReady || uid.isEmpty || uid == 'guest') return;
    await _remoteCol(uid).doc(entry.shikimoriId.toString()).set(entry.toJson());
  }

  Future<void> deleteRemote(String uid, int shikimoriId) async {
    if (!_firebaseReady || uid.isEmpty || uid == 'guest') return;
    await _remoteCol(uid).doc(shikimoriId.toString()).delete();
  }

  /// Last-write-wins merge keyed by `shikimoriId`.
  Map<int, LibraryEntry> merge({
    required Map<int, LibraryEntry> local,
    required Map<int, LibraryEntry> remote,
  }) {
    final merged = Map<int, LibraryEntry>.from(local);
    for (final entry in remote.entries) {
      final existing = merged[entry.key];
      if (existing == null || entry.value.updatedAt.isAfter(existing.updatedAt)) {
        merged[entry.key] = entry.value;
      }
    }
    return merged;
  }
}
