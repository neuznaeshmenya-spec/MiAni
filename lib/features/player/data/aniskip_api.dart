import 'package:miani/core/config/app_config.dart';
import 'package:miani/core/network/dio_client.dart';
import 'package:miani/core/network/memory_cache.dart';
import 'package:miani/features/player/domain/skip_interval.dart';

/// Client for AniSkip API v2 (`op`, `ed`, `recap` intervals by `mal_id`).
///
/// NOTE: AniSkip v2 requires repeated `types=` query parameters rather than a
/// comma-separated list.
class AniSkipApi {
  AniSkipApi(this._client);

  final DioClient _client;
  final MemoryCache<List<SkipInterval>> _cache = MemoryCache(maxEntries: 120);

  Future<List<SkipInterval>> fetchSkipTimes({
    required int malId,
    required int episode,
    double episodeLengthSeconds = 0,
  }) async {
    final cacheKey = 'skip:$malId:$episode';
    final cached = _cache.get(cacheKey);
    if (cached != null) return cached;

    try {
      final uri = Uri.parse(
        '${AppConfig.aniSkipBaseUrl}/skip-times/$malId/$episode',
      ).replace(
        queryParameters: {
          'types': ['op', 'ed', 'mixed-op', 'mixed-ed', 'recap'],
          'episodeLength': episodeLengthSeconds.toStringAsFixed(0),
        },
      );

      final response =
          await _client.dio.get<Map<String, dynamic>>(uri.toString());
      final found = (response.data?['found'] as bool?) ?? false;
      if (!found) {
        _cache.set(cacheKey, const [], ttl: const Duration(hours: 2));
        return const [];
      }

      final rawResults =
          (response.data?['results'] as List<dynamic>?) ?? const [];
      final intervals = <SkipInterval>[];
      for (final raw in rawResults) {
        if (raw is! Map<String, dynamic>) continue;
        final skipTypeRaw = (raw['skipType'] as String?) ?? '';
        final intervalMap = raw['interval'] as Map<String, dynamic>?;
        if (intervalMap == null) continue;

        final start = (intervalMap['startTime'] as num?)?.toDouble();
        final end = (intervalMap['endTime'] as num?)?.toDouble();
        if (start == null || end == null || end <= start) continue;

        final type = switch (skipTypeRaw) {
          'op' || 'mixed-op' => SkipType.op,
          'ed' || 'mixed-ed' => SkipType.ed,
          _ => SkipType.recap,
        };
        intervals.add(
          SkipInterval(type: type, startSeconds: start, endSeconds: end),
        );
      }

      _cache.set(cacheKey, intervals, ttl: const Duration(hours: 6));
      return intervals;
    } catch (_) {
      return const [];
    }
  }
}
