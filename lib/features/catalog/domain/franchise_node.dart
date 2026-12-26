import 'package:miani/features/catalog/domain/anime_summary.dart';

/// A single season, movie, OVA, or spin-off node inside a franchise graph.
class FranchiseNode {
  const FranchiseNode({
    required this.anime,
    required this.relationKey,
    this.relationRussian,
    required this.depth,
  });

  final AnimeSummary anime;

  /// Canonical relation key from Shikimori (e.g. `Sequel`, `Prequel`, `Side story`).
  final String relationKey;
  final String? relationRussian;

  /// BFS distance from the root anime opened by the user.
  final int depth;

  String localizedRelation(String localeCode) {
    if (localeCode == 'ru' &&
        relationRussian != null &&
        relationRussian!.trim().isNotEmpty) {
      return relationRussian!.trim();
    }
    return relationKey;
  }
}
