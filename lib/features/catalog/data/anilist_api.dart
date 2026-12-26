import 'package:miani/core/config/app_config.dart';
import 'package:miani/core/network/dio_client.dart';
import 'package:miani/core/network/memory_cache.dart';

class AniListMediaData {
  const AniListMediaData({
    required this.anilistId,
    this.malId,
    this.averageScore,
    this.description,
    this.englishTitle,
    this.romajiTitle,
    this.nativeTitle,
    this.coverUrl,
    this.episodes,
  });

  final int anilistId;
  final int? malId;
  final int? averageScore; // 0-100
  final String? description;
  final String? englishTitle;
  final String? romajiTitle;
  final String? nativeTitle;
  final String? coverUrl;
  final int? episodes;
}

/// AniList GraphQL client for ratings and `trace.moe` ID resolution.
class AniListApi {
  AniListApi(this._client);

  final DioClient _client;
  final MemoryCache<AniListMediaData> _cache = MemoryCache(maxEntries: 150);

  static const String _mediaFields = '''
    id
    idMal
    averageScore
    description(asHtml: false)
    episodes
    title {
      english
      romaji
      native
    }
    coverImage {
      large
    }
  ''';

  Future<AniListMediaData?> fetchByMalId(int malId) => _query(
        cacheKey: 'mal:$malId',
        query: 'query (\$id: Int) { Media(idMal: \$id, type: ANIME) { $_mediaFields } }',
        variables: {'id': malId},
      );

  Future<AniListMediaData?> fetchByAniListId(int anilistId) => _query(
        cacheKey: 'al:$anilistId',
        query: 'query (\$id: Int) { Media(id: \$id, type: ANIME) { $_mediaFields } }',
        variables: {'id': anilistId},
      );

  Future<AniListMediaData?> _query({
    required String cacheKey,
    required String query,
    required Map<String, dynamic> variables,
  }) async {
    final cached = _cache.get(cacheKey);
    if (cached != null) return cached;

    try {
      final response = await _client.dio.post<Map<String, dynamic>>(
        AppConfig.anilistGraphQlUrl,
        data: {
          'query': query,
          'variables': variables,
        },
      );
      final media =
          response.data?['data']?['Media'] as Map<String, dynamic>?;
      if (media == null) return null;

      final title = media['title'] as Map<String, dynamic>?;
      final cover = media['coverImage'] as Map<String, dynamic>?;
      final result = AniListMediaData(
        anilistId: (media['id'] as num).toInt(),
        malId: (media['idMal'] as num?)?.toInt(),
        averageScore: (media['averageScore'] as num?)?.toInt(),
        description: media['description'] as String?,
        englishTitle: title?['english'] as String?,
        romajiTitle: title?['romaji'] as String?,
        nativeTitle: title?['native'] as String?,
        coverUrl: cover?['large'] as String?,
        episodes: (media['episodes'] as num?)?.toInt(),
      );
      _cache.set(cacheKey, result, ttl: const Duration(hours: 1));
      return result;
    } catch (_) {
      return null;
    }
  }
}
