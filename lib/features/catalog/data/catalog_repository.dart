import 'dart:collection';
import 'package:miani/features/catalog/data/anilist_api.dart';
import 'package:miani/features/catalog/data/jikan_api.dart';
import 'package:miani/features/catalog/data/shikimori_api.dart';
import 'package:miani/features/catalog/domain/aggregated_rating.dart';
import 'package:miani/features/catalog/domain/anime_details.dart';
import 'package:miani/features/catalog/domain/anime_summary.dart';
import 'package:miani/features/catalog/domain/franchise_node.dart';

/// Orchestrates Shikimori, Jikan (MAL), and AniList into unified catalog data.
class CatalogRepository {
  CatalogRepository({
    required this.shikimori,
    required this.jikan,
    required this.anilist,
  });

  final ShikimoriApi shikimori;
  final JikanApi jikan;
  final AniListApi anilist;

  /// Core anime franchise relation types traversed during BFS expansion.
  static const Set<String> _franchiseRelations = {
    'Sequel',
    'Prequel',
    'Side story',
    'Spin-off',
    'Parent story',
    'Alternative version',
    'Alternative setting',
    'Summary',
    'Full story',
  };

  Future<List<AnimeSummary>> getOngoings({int limit = 24}) =>
      shikimori.fetchOngoings(limit: limit);

  Future<List<AnimeSummary>> getPopular({int limit = 24, int page = 1}) =>
      shikimori.fetchPopular(limit: limit, page: page);

  Future<List<AnimeSummary>> search(String query, {int limit = 20}) =>
      shikimori.searchAnime(query, limit: limit);

  Future<AnimeDetails> getAnimeDetails(int shikimoriId) async {
    final base = await shikimori.fetchDetails(shikimoriId);
    final malId = base.summary.malId;

    // Fetch Jikan, AniList, and franchise graph concurrently.
    final results = await Future.wait<Object?>([
      jikan.fetchAnimeRating(malId),
      anilist.fetchByMalId(malId),
      collectFranchise(shikimoriId),
    ]);

    final malData = results[0] as JikanRatingData?;
    final aniListData = results[1] as AniListMediaData?;
    final franchise = results[2] as List<FranchiseNode>;

    final rating = AggregatedRating(
      shikimoriScore10: base.summary.score,
      malScore10: malData?.score,
      anilistScore100: aniListData?.averageScore,
    );

    final summary = base.summary.copyWith(
      anilistId: aniListData?.anilistId,
      english: base.summary.english ?? aniListData?.englishTitle,
    );

    return base.copyWith(
      summary: summary,
      descriptionEn: malData?.synopsis ?? aniListData?.description,
      rating: rating,
      franchise: franchise,
    );
  }

  /// Collects seasons, movies, and OVAs of a franchise via bounded BFS on
  /// Shikimori's `/related` graph.
  Future<List<FranchiseNode>> collectFranchise(
    int rootShikimoriId, {
    int maxDepth = 2,
    int maxNodes = 25,
  }) async {
    final visited = <int>{rootShikimoriId};
    final queue = Queue<({int id, int depth})>()
      ..add((id: rootShikimoriId, depth: 0));
    final nodes = <FranchiseNode>[];

    while (queue.isNotEmpty && nodes.length < maxNodes) {
      final current = queue.removeFirst();
      if (current.depth >= maxDepth) continue;

      List<ShikimoriRelationEdge> edges;
      try {
        edges = await shikimori.fetchRelated(current.id);
      } catch (_) {
        continue;
      }

      for (final edge in edges) {
        final nextId = edge.anime.shikimoriId;
        if (nextId <= 0 || visited.contains(nextId)) continue;
        if (!_franchiseRelations.contains(edge.relation) &&
            current.depth > 0) {
          continue;
        }
        visited.add(nextId);
        nodes.add(
          FranchiseNode(
            anime: edge.anime,
            relationKey: edge.relation,
            relationRussian: edge.relationRussian,
            depth: current.depth + 1,
          ),
        );
        if (nodes.length >= maxNodes) break;
        if (_franchiseRelations.contains(edge.relation)) {
          queue.add((id: nextId, depth: current.depth + 1));
        }
      }
    }

    nodes.sort((a, b) {
      final yearA = a.anime.year ?? 9999;
      final yearB = b.anime.year ?? 9999;
      if (yearA != yearB) return yearA.compareTo(yearB);
      return a.depth.compareTo(b.depth);
    });
    return nodes;
  }

  /// Resolves an AniList ID (e.g. from `trace.moe`) into a Shikimori summary.
  Future<AnimeSummary?> resolveFromAniListId(int anilistId) async {
    final media = await anilist.fetchByAniListId(anilistId);
    if (media == null) return null;
    if (media.malId != null && media.malId! > 0) {
      try {
        final details = await shikimori.fetchDetails(media.malId!);
        return details.summary.copyWith(anilistId: anilistId);
      } catch (_) {
        // Fallback to AniList summary if Shikimori is unreachable.
      }
    }
    return AnimeSummary(
      shikimoriId: media.malId ?? 0,
      malId: media.malId ?? 0,
      anilistId: media.anilistId,
      name: media.romajiTitle ?? media.englishTitle ?? 'Untitled',
      english: media.englishTitle,
      posterUrl: media.coverUrl,
      episodes: media.episodes ?? 0,
      score: media.averageScore != null ? media.averageScore! / 10.0 : null,
    );
  }
}
