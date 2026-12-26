import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:miani/core/providers.dart';
import 'package:miani/features/auth/presentation/auth_controller.dart';
import 'package:miani/features/catalog/domain/anime_summary.dart';
import 'package:miani/features/library/domain/library_entry.dart';
import 'package:miani/features/library/domain/list_status.dart';

final libraryControllerProvider =
    NotifierProvider<LibraryController, Map<int, LibraryEntry>>(
  LibraryController.new,
);

/// Manages the active user's library strictly isolated by `uid`.
class LibraryController extends Notifier<Map<int, LibraryEntry>> {
  @override
  Map<int, LibraryEntry> build() {
    final uid = ref.watch(currentUidProvider);
    final repo = ref.watch(libraryRepositoryProvider);
    final local = repo.loadLocal(uid);

    if (uid != 'guest') {
      Future.microtask(() => syncWithRemote());
    }

    return local;
  }

  LibraryEntry? entryFor(int shikimoriId) => state[shikimoriId];

  List<LibraryEntry> byStatus(ListStatus status) {
    final items = state.values.where((e) => e.status == status).toList()
      ..sort((a, b) => b.updatedAt.compareTo(a.updatedAt));
    return items;
  }

  Future<void> setStatus(AnimeSummary anime, ListStatus status) async {
    final existing = state[anime.shikimoriId];
    final next = (existing ??
            LibraryEntry(
              anime: anime,
              status: status,
              updatedAt: DateTime.now().toUtc(),
            ))
        .copyWith(
      anime: anime,
      status: status,
      updatedAt: DateTime.now().toUtc(),
    );
    await _saveEntry(next);
  }

  Future<void> updateProgress({
    required AnimeSummary anime,
    required int episode,
    int? translationId,
    String? translationTitle,
    int positionSeconds = 0,
  }) async {
    final existing = state[anime.shikimoriId];
    final next = LibraryEntry(
      anime: anime,
      status: existing?.status ?? ListStatus.watching,
      lastEpisode: episode,
      translationId: translationId ?? existing?.translationId,
      translationTitle: translationTitle ?? existing?.translationTitle,
      positionSeconds: positionSeconds,
      updatedAt: DateTime.now().toUtc(),
    );
    await _saveEntry(next);
  }

  Future<void> remove(int shikimoriId) async {
    if (!state.containsKey(shikimoriId)) return;
    final uid = ref.read(currentUidProvider);
    final repo = ref.read(libraryRepositoryProvider);
    final updated = Map<int, LibraryEntry>.from(state)..remove(shikimoriId);
    state = updated;
    await repo.saveLocal(uid, updated);
    try {
      await repo.deleteRemote(uid, shikimoriId);
    } catch (_) {}
  }

  Future<int> importEntries(List<LibraryEntry> incoming) async {
    if (incoming.isEmpty) return 0;
    final uid = ref.read(currentUidProvider);
    final repo = ref.read(libraryRepositoryProvider);
    final updated = Map<int, LibraryEntry>.from(state);
    for (final entry in incoming) {
      final existing = updated[entry.shikimoriId];
      if (existing == null || entry.updatedAt.isAfter(existing.updatedAt)) {
        updated[entry.shikimoriId] = entry;
      }
    }
    state = updated;
    await repo.saveLocal(uid, updated);
    if (uid != 'guest') {
      for (final entry in incoming) {
        try {
          await repo.upsertRemote(uid, entry);
        } catch (_) {}
      }
    }
    return incoming.length;
  }

  Future<void> syncWithRemote() async {
    final uid = ref.read(currentUidProvider);
    if (uid == 'guest') return;
    final repo = ref.read(libraryRepositoryProvider);
    try {
      final remote = await repo.fetchRemote(uid);
      final merged = repo.merge(local: state, remote: remote);
      if (!ref.mounted) return;
      state = merged;
      await repo.saveLocal(uid, merged);

      // Push any newer local entries back to Firestore.
      for (final entry in merged.values) {
        final remoteEntry = remote[entry.shikimoriId];
        if (remoteEntry == null ||
            entry.updatedAt.isAfter(remoteEntry.updatedAt)) {
          await repo.upsertRemote(uid, entry);
        }
      }
    } catch (_) {
      // Offline mode keeps local cache intact.
    }
  }

  Future<void> _saveEntry(LibraryEntry entry) async {
    final uid = ref.read(currentUidProvider);
    final repo = ref.read(libraryRepositoryProvider);
    final updated = Map<int, LibraryEntry>.from(state)
      ..[entry.shikimoriId] = entry;
    state = updated;
    await repo.saveLocal(uid, updated);
    try {
      await repo.upsertRemote(uid, entry);
    } catch (_) {}
  }
}
