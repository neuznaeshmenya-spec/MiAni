import 'package:miani/core/config/app_config.dart';
import 'package:miani/core/network/dio_client.dart';
import 'package:miani/core/network/memory_cache.dart';

class JikanRatingData {
  const JikanRatingData({
    this.score,
    this.scoredBy,
    this.synopsis,
  });

  final double? score;
  final int? scoredBy;
  final String? synopsis;
}

/// MyAnimeList metadata & ratings via public Jikan v4 API.
class JikanApi {
  JikanApi(this._client);

  final DioClient _client;
  final MemoryCache<JikanRatingData> _cache = MemoryCache(maxEntries: 120);

  Future<JikanRatingData?> fetchAnimeRating(int malId) async {
    final key = 'mal:$malId';
    final cached = _cache.get(key);
    if (cached != null) return cached;

    try {
      final response = await _client.dio.get<Map<String, dynamic>>(
        '${AppConfig.jikanBaseUrl}/anime/$malId',
      );
      final data = response.data?['data'] as Map<String, dynamic>?;
      if (data == null) return null;

      final result = JikanRatingData(
        score: (data['score'] as num?)?.toDouble(),
        scoredBy: (data['scored_by'] as num?)?.toInt(),
        synopsis: data['synopsis'] as String?,
      );
      _cache.set(key, result, ttl: const Duration(hours: 1));
      return result;
    } catch (_) {
      return null;
    }
  }
}
