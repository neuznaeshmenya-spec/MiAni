import 'package:miani/core/config/app_config.dart';
import 'package:miani/core/network/dio_client.dart';
import 'package:miani/core/network/memory_cache.dart';
import 'package:miani/features/player/domain/translation_group.dart';

/// Client for Kodik search API keyed by `shikimori_id`.
class KodikApi {
  KodikApi(this._client);

  final DioClient _client;
  final MemoryCache<List<TranslationGroup>> _cache =
      MemoryCache(maxEntries: 80);

  Future<List<TranslationGroup>> fetchTranslations({
    required int shikimoriId,
    required String token,
  }) async {
    final cleanToken = token.trim();
    if (cleanToken.isEmpty) return const [];

    final cacheKey = 'kodik:$shikimoriId';
    final cached = _cache.get(cacheKey);
    if (cached != null) return cached;

    final rawUri = Uri.parse('${AppConfig.kodikBaseUrl}/search').replace(
      queryParameters: {
        'token': cleanToken,
        'shikimori_id': shikimoriId.toString(),
        'with_episodes': 'true',
      },
    );

    final response = await _client.dio.get<Map<String, dynamic>>(
      _client.wrapWithProxy(rawUri.toString()),
    );
    final rawResults = (response.data?['results'] as List<dynamic>?) ?? const [];

    final groups = <int, TranslationGroup>{};
    for (final item in rawResults) {
      if (item is! Map<String, dynamic>) continue;
      final translation = item['translation'] as Map<String, dynamic>?;
      if (translation == null) continue;

      final trId = (translation['id'] as num?)?.toInt() ?? 0;
      final trTitle = (translation['title'] as String?) ?? 'Unknown';
      final trType = (translation['type'] as String?) ?? 'voice';
      final seasonLink = normalizeKodikLink((item['link'] as String?) ?? '');

      final episodes = _extractEpisodes(item, seasonLink);
      final existing = groups[trId];
      if (existing == null || episodes.length > existing.episodes.length) {
        groups[trId] = TranslationGroup(
          id: trId,
          title: trTitle,
          type: trType,
          seasonLink: seasonLink,
          episodes: episodes,
        );
      }
    }

    final sorted = groups.values.toList()
      ..sort((a, b) => b.episodesCount.compareTo(a.episodesCount));
    _cache.set(cacheKey, sorted, ttl: const Duration(minutes: 15));
    return sorted;
  }

  List<EpisodeItem> _extractEpisodes(
    Map<String, dynamic> item,
    String fallbackLink,
  ) {
    final result = <EpisodeItem>[];
    final seasons = item['seasons'];
    if (seasons is Map) {
      for (final seasonEntry in seasons.values) {
        if (seasonEntry is! Map) continue;
        final eps = seasonEntry['episodes'];
        if (eps is! Map) continue;
        for (final epEntry in eps.entries) {
          final number = int.tryParse(epEntry.key.toString());
          if (number == null) continue;
          final rawVal = epEntry.value;
          final link = rawVal is String
              ? rawVal
              : (rawVal is Map ? (rawVal['link'] as String?) ?? '' : '');
          if (link.isEmpty) continue;
          result.add(
            EpisodeItem(
              number: number,
              embedLink: normalizeKodikLink(link),
            ),
          );
        }
      }
    }

    if (result.isEmpty && fallbackLink.isNotEmpty) {
      result.add(EpisodeItem(number: 1, embedLink: fallbackLink));
    }

    result.sort((a, b) => a.number.compareTo(b.number));
    return result;
  }

  static String normalizeKodikLink(String raw) {
    final trimmed = raw.trim();
    if (trimmed.isEmpty) return '';
    if (trimmed.startsWith('//')) return 'https:$trimmed';
    if (trimmed.startsWith('http://') || trimmed.startsWith('https://')) {
      return trimmed;
    }
    return 'https://$trimmed';
  }
}
