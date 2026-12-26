import 'package:miani/core/utils/title_selector.dart';
import 'package:miani/features/catalog/domain/aggregated_rating.dart';
import 'package:miani/features/catalog/domain/anime_summary.dart';
import 'package:miani/features/catalog/domain/franchise_node.dart';

class AnimeGenre {
  const AnimeGenre({
    required this.name,
    this.russian,
  });

  final String name;
  final String? russian;

  String localized(String localeCode) =>
      localeCode == 'ru' && (russian?.isNotEmpty ?? false) ? russian! : name;
}

class AnimeDetails {
  const AnimeDetails({
    required this.summary,
    this.descriptionRu,
    this.descriptionEn,
    this.genres = const [],
    this.durationMinutes,
    this.rating = const AggregatedRating(),
    this.franchise = const [],
    this.nextEpisodeAt,
  });

  final AnimeSummary summary;
  final String? descriptionRu;
  final String? descriptionEn;
  final List<AnimeGenre> genres;
  final int? durationMinutes;
  final AggregatedRating rating;
  final List<FranchiseNode> franchise;
  final DateTime? nextEpisodeAt;

  String localizedTitle(String localeCode) => summary.localizedTitle(localeCode);

  String? localizedDescription(String localeCode) =>
      TitleSelector.pickDescription(
        localeCode: localeCode,
        russian: descriptionRu,
        english: descriptionEn,
      );

  AnimeDetails copyWith({
    AnimeSummary? summary,
    String? descriptionRu,
    String? descriptionEn,
    AggregatedRating? rating,
    List<FranchiseNode>? franchise,
  }) {
    return AnimeDetails(
      summary: summary ?? this.summary,
      descriptionRu: descriptionRu ?? this.descriptionRu,
      descriptionEn: descriptionEn ?? this.descriptionEn,
      genres: genres,
      durationMinutes: durationMinutes,
      rating: rating ?? this.rating,
      franchise: franchise ?? this.franchise,
      nextEpisodeAt: nextEpisodeAt,
    );
  }
}
