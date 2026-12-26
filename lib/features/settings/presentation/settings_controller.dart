import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:miani/core/providers.dart';
import 'package:miani/features/auth/presentation/auth_controller.dart';
import 'package:miani/features/settings/domain/app_settings.dart';

final settingsControllerProvider =
    NotifierProvider<SettingsController, AppSettings>(SettingsController.new);

class SettingsController extends Notifier<AppSettings> {
  @override
  AppSettings build() {
    final repo = ref.watch(settingsRepositoryProvider);
    final local = repo.loadLocal();

    final uid = ref.watch(currentUidProvider);
    if (uid != 'guest') {
      Future.microtask(() async {
        final remote = await repo.fetchRemote(uid);
        if (remote != null && ref.mounted) {
          state = remote.copyWith(
            kodikTokenOverride: state.kodikTokenOverride.isNotEmpty
                ? state.kodikTokenOverride
                : remote.kodikTokenOverride,
            proxyUrlOverride: state.proxyUrlOverride.isNotEmpty
                ? state.proxyUrlOverride
                : remote.proxyUrlOverride,
          );
          await repo.saveLocal(state);
        }
      });
    }

    return local;
  }

  Future<void> setLocale(String localeCode) =>
      _update(state.copyWith(localeCode: localeCode == 'en' ? 'en' : 'ru'));

  Future<void> setAutoSkipOpening(bool value) =>
      _update(state.copyWith(autoSkipOpening: value));

  Future<void> setKodikToken(String token) =>
      _update(state.copyWith(kodikTokenOverride: token.trim()));

  Future<void> setProxyUrl(String url) =>
      _update(state.copyWith(proxyUrlOverride: url.trim()));

  Future<void> _update(AppSettings next) async {
    state = next;
    final repo = ref.read(settingsRepositoryProvider);
    await repo.saveLocal(next);
    final uid = ref.read(currentUidProvider);
    await repo.saveRemote(uid, next);
  }
}
