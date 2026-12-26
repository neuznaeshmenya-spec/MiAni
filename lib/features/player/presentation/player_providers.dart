import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:miani/core/providers.dart';
import 'package:miani/features/player/domain/skip_interval.dart';
import 'package:miani/features/player/domain/translation_group.dart';
import 'package:miani/features/settings/presentation/settings_controller.dart';

final translationsProvider =
    FutureProvider.family<List<TranslationGroup>, int>((ref, shikimoriId) {
  final token = ref.watch(
    settingsControllerProvider.select((s) => s.effectiveKodikToken),
  );
  if (token.isEmpty) return Future.value(const []);
  return ref.watch(kodikApiProvider).fetchTranslations(
        shikimoriId: shikimoriId,
        token: token,
      );
});

final skipIntervalsProvider = FutureProvider.family<
    List<SkipInterval>, ({int malId, int episode})>((ref, params) {
  return ref.watch(aniSkipApiProvider).fetchSkipTimes(
        malId: params.malId,
        episode: params.episode,
      );
});
