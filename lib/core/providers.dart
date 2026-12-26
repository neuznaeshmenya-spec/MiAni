import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:miani/core/network/dio_client.dart';
import 'package:miani/core/storage/local_store.dart';
import 'package:miani/features/auth/data/auth_service.dart';
import 'package:miani/features/catalog/data/anilist_api.dart';
import 'package:miani/features/catalog/data/catalog_repository.dart';
import 'package:miani/features/catalog/data/jikan_api.dart';
import 'package:miani/features/catalog/data/shikimori_api.dart';
import 'package:miani/features/library/data/backup_service.dart';
import 'package:miani/features/library/data/library_repository.dart';
import 'package:miani/features/player/data/aniskip_api.dart';
import 'package:miani/features/player/data/kodik_api.dart';
import 'package:miani/features/player/data/stream_resolver/stream_resolver.dart';
import 'package:miani/features/player/data/stream_resolver/worker_proxy_stream_resolver.dart';
import 'package:miani/features/search/data/ocr_service.dart';
import 'package:miani/features/search/data/trace_moe_api.dart';
import 'package:miani/features/settings/data/settings_repository.dart';
import 'package:miani/features/settings/presentation/settings_controller.dart';
import 'package:shared_preferences/shared_preferences.dart';

/// Overridden in `main.dart` before `runApp`.
final sharedPreferencesProvider = Provider<SharedPreferences>(
  (ref) => throw UnimplementedError('sharedPreferencesProvider not overridden'),
);

/// Overridden in `main.dart` after graceful Firebase initialization.
final firebaseReadyProvider = Provider<bool>((ref) => false);

final localStoreProvider = Provider<LocalStore>(
  (ref) => LocalStore(ref.watch(sharedPreferencesProvider)),
);

final authServiceProvider = Provider<AuthService>(
  (ref) => AuthService(firebaseReady: ref.watch(firebaseReadyProvider)),
);

final settingsRepositoryProvider = Provider<SettingsRepository>(
  (ref) => SettingsRepository(
    store: ref.watch(localStoreProvider),
    firebaseReady: ref.watch(firebaseReadyProvider),
  ),
);

final dioClientProvider = Provider<DioClient>((ref) {
  final proxyUrl = ref.watch(
    settingsControllerProvider.select((s) => s.effectiveProxyUrl),
  );
  return DioClient(proxyBaseUrl: proxyUrl);
});

final shikimoriApiProvider = Provider<ShikimoriApi>(
  (ref) => ShikimoriApi(ref.watch(dioClientProvider)),
);

final jikanApiProvider = Provider<JikanApi>(
  (ref) => JikanApi(ref.watch(dioClientProvider)),
);

final anilistApiProvider = Provider<AniListApi>(
  (ref) => AniListApi(ref.watch(dioClientProvider)),
);

final catalogRepositoryProvider = Provider<CatalogRepository>(
  (ref) => CatalogRepository(
    shikimori: ref.watch(shikimoriApiProvider),
    jikan: ref.watch(jikanApiProvider),
    anilist: ref.watch(anilistApiProvider),
  ),
);

final libraryRepositoryProvider = Provider<LibraryRepository>(
  (ref) => LibraryRepository(
    store: ref.watch(localStoreProvider),
    firebaseReady: ref.watch(firebaseReadyProvider),
  ),
);

final backupServiceProvider = Provider<BackupService>(
  (ref) => const BackupService(),
);

final traceMoeApiProvider = Provider<TraceMoeApi>(
  (ref) => TraceMoeApi(ref.watch(dioClientProvider)),
);

final ocrServiceProvider = Provider<OcrService>(
  (ref) => createOcrService(),
);

final kodikApiProvider = Provider<KodikApi>(
  (ref) => KodikApi(ref.watch(dioClientProvider)),
);

final aniSkipApiProvider = Provider<AniSkipApi>(
  (ref) => AniSkipApi(ref.watch(dioClientProvider)),
);

final streamResolverProvider = Provider<StreamResolver>((ref) {
  final proxyUrl = ref.watch(
    settingsControllerProvider.select((s) => s.effectiveProxyUrl),
  );
  return WorkerProxyStreamResolver(
    client: ref.watch(dioClientProvider),
    proxyBaseUrl: proxyUrl,
  );
});
