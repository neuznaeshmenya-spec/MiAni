import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:miani/core/providers.dart';
import 'package:miani/features/catalog/domain/anime_details.dart';
import 'package:miani/features/catalog/domain/anime_summary.dart';

final ongoingsProvider = FutureProvider<List<AnimeSummary>>((ref) {
  return ref.watch(catalogRepositoryProvider).getOngoings(limit: 24);
});

final popularProvider = FutureProvider<List<AnimeSummary>>((ref) {
  return ref.watch(catalogRepositoryProvider).getPopular(limit: 24);
});

final animeDetailsProvider =
    FutureProvider.family<AnimeDetails, int>((ref, shikimoriId) {
  return ref.watch(catalogRepositoryProvider).getAnimeDetails(shikimoriId);
});
