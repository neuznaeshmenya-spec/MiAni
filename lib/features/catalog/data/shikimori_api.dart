import 'package:miani/core/config/app_config.dart';
import 'package:miani/core/network/dio_client.dart';
import 'package:miani/core/network/memory_cache.dart';
import 'package:miani/features/catalog/domain/anime_details.dart';
import 'package:miani/features/catalog/domain/anime_summary.dart';

/// Raw edge returned by Shikimori `/api/animes/{id}/related`.
class ShikimoriRelationEdge {
  const ShikimoriRelationEdge({
    required this.anime,
    required this.relation,
    this.relationRussian,
  });

  final AnimeSummary anime;
  final String relation;
  final String? relationRussian;
}

class ShikimoriApi {
  ShikimoriApi(this._client);

  final DioClient _client;
  final MemoryCache<List<AnimeSummary>> _listCache = MemoryCache(maxEntries: 60);
  final MemoryCache<Map<String, dynamic>> _detailCache =
      MemoryCache(maxEntries: 100);
  final MemoryCache<List<ShikimoriRelationEdge>> _relatedCache =
      MemoryCache(maxEntries: 120);

  String _url(String path, [Map<String, dynamic>? query]) {
    final uri = Uri.parse('${AppConfig.shikimoriBaseUrl}$path').replace(
      queryParameters: query?.map((k, v) => MapEntry(k, v.toString())),
    );
    return _client.wrapWithProxy(uri.toString());
  }

  Future<List<AnimeSummary>> fetchOngoings({int limit = 24}) async {
    final cacheKey = 'ongoings:$limit';
    final cached = _listCache.get(cacheKey);
    if (cached != null) return cached;

    final response = await _client.dio.get<List<dynamic>>(
      _url('/api/animes', {
        'status': 'ongoing',
        'order': 'popularity',
        'limit': limit,
        'censored': 'true',
      }),
    );
    final items = (response.data ?? const [])
        .whereType<Map<String, dynamic>>()
        .map(parseSummary)
        .toList();
    _listCache.set(cacheKey, items, ttl: const Duration(minutes: 15));
    return items;
  }

  Future<List<AnimeSummary>> fetchPopular({int limit = 24, int page = 1}) async {
    final cacheKey = 'popular:$limit:$page';
    final cached = _listCache.get(cacheKey);
    if (cached != null) return cached;

    final response = await _client.dio.get<List<dynamic>>(
      _url('/api/animes', {
        'order': 'ranked',
        'limit': limit,
        'page': page,
        'censored': 'true',
      }),
    );
    final items = (response.data ?? const [])
        .whereType<Map<String, dynamic>>()
        .map(parseSummary)
        .toList();
    _listCache.set(cacheKey, items, ttl: const Duration(minutes: 20));
    return items;
  }

  Future<List<AnimeSummary>> searchAnime(String query, {int limit = 20}) async {
    final trimmed = query.trim();
    if (trimmed.isEmpty) return const [];

    final cacheKey = 'search:${trimmed.toLowerCase()}:$limit';
    final cached = _listCache.get(cacheKey);
    if (cached != null) return cached;

    final response = await _client.dio.get<List<dynamic>>(
      _url('/api/animes', {
        'search': trimmed,
        'limit': limit,
      }),
    );
    final items = (response.data ?? const [])
        .whereType<Map<String, dynamic>>()
        .map(parseSummary)
        .toList();
    _listCache.set(cacheKey, items, ttl: const Duration(minutes: 5));
    return items;
  }

  Future<AnimeDetails> fetchDetails(int shikimoriId) async {
    final cacheKey = 'detail:$shikimoriId';
    Map<String, dynamic>? data = _detailCache.get(cacheKey);
    if (data == null) {
      final response = await _client.dio.get<Map<String, dynamic>>(
        _url('/api/animes/$shikimoriId'),
      );
      data = response.data ?? <String, dynamic>{};
      _detailCache.set(cacheKey, data, ttl: const Duration(minutes: 30));
    }

    final summary = parseSummary(data);
    final rawGenres = (data['genres'] as List<dynamic>?) ?? const [];
    final genres = rawGenres.whereType<Map<String, dynamic>>().map((g) {
      return AnimeGenre(
        name: (g['name'] as String?) ?? '',
        russian: g['russian'] as String?,
      );
    }).toList();

    final nextEpRaw = data['next_episode_at'] as String?;

    return AnimeDetails(
      summary: summary,
      descriptionRu: data['description'] as String?,
      genres: genres,
      durationMinutes: (data['duration'] as num?)?.toInt(),
      nextEpisodeAt: nextEpRaw != null ? DateTime.tryParse(nextEpRaw) : null,
    );
  }

  Future<List<ShikimoriRelationEdge>> fetchRelated(int shikimoriId) async {
    final cacheKey = 'related:$shikimoriId';
    final cached = _relatedCache.get(cacheKey);
    if (cached != null) return cached;

    final response = await _client.dio.get<List<dynamic>>(
      _url('/api/animes/$shikimoriId/related'),
    );
    final edges = <ShikimoriRelationEdge>[];
    for (final raw in response.data ?? const []) {
      if (raw is! Map<String, dynamic>) continue;
      final animeMap = raw['anime'];
      if (animeMap is! Map<String, dynamic>) continue;
      edges.add(
        ShikimoriRelationEdge(
          anime: parseSummary(animeMap),
          relation: (raw['relation'] as String?) ?? 'Other',
          relationRussian: raw['relation_russian'] as String?,
        ),
      );
    }
    _relatedCache.set(cacheKey, edges, ttl: const Duration(minutes: 30));
    return edges;
  }

  static AnimeSummary parseSummary(Map<String, dynamic> map) {
    final id = (map['id'] as num?)?.toInt() ?? 0;
    final image = map['image'] as Map<String, dynamic>?;
    final rawPoster =
        (image?['original'] as String?) ?? (image?['preview'] as String?);
    String? posterUrl;
    if (rawPoster != null && rawPoster.isNotEmpty) {
      posterUrl = rawPoster.startsWith('http')
          ? rawPoster
          : '${AppConfig.shikimoriBaseUrl}$rawPoster';
    }

    final englishList = map['english'] as List<dynamic>?;
    final english = (englishList != null && englishList.isNotEmpty)
        ? englishList.first?.toString()
        : null;

    final airedOn = map['aired_on'] as String?;
    int? year;
    if (airedOn != null && airedOn.length >= 4) {
      year = int.tryParse(airedOn.substring(0, 4));
    }

    final rawScore = map['score'];
    final score = rawScore is num
        ? rawScore.toDouble()
        : double.tryParse(rawScore?.toString() ?? '');

    return AnimeSummary(
      shikimoriId: id,
      malId: id, // Shikimori anime IDs mirror MyAnimeList IDs.
      name: (map['name'] as String?) ?? '',
      russian: map['russian'] as String?,
      english: english,
      posterUrl: posterUrl,
      kind: map['kind'] as String?,
      status: map['status'] as String?,
      score: (score != null && score > 0) ? score : null,
      episodes: (map['episodes'] as num?)?.toInt() ?? 0,
      episodesAired: (map['episodes_aired'] as num?)?.toInt() ?? 0,
      year: year,
    );
  }
}
