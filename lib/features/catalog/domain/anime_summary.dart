import 'package:miani/core/utils/title_selector.dart';

/// Compact anime representation used in lists, carousels, and search results.
class AnimeSummary {
  const AnimeSummary({
    required this.shikimoriId,
    required this.malId,
    this.anilistId,
    required this.name,
    this.russian,
    this.english,
    this.posterUrl,
    this.kind,
    this.status,
    this.score,
    this.episodes = 0,
    this.episodesAired = 0,
    this.year,
  });

  final int shikimoriId;
  final int malId;
  final int? anilistId;
  final String name;
  final String? russian;
  final String? english;
  final String? posterUrl;
  final String? kind;
  final String? status;
  final double? score; // Shikimori 0-10 score
  final int episodes;
  final int episodesAired;
  final int? year;

  String localizedTitle(String localeCode) => TitleSelector.pickTitle(
        localeCode: localeCode,
        russian: russian,
        english: english,
        romaji: name,
      );

  double? get scoreOutOfFive {
    final s = score;
    if (s == null || s <= 0) return null;
    return s / 2.0;
  }

  int get effectiveEpisodeCount =>
      episodes > 0 ? episodes : (episodesAired > 0 ? episodesAired : 0);

  AnimeSummary copyWith({
    int? anilistId,
    String? russian,
    String? english,
    String? posterUrl,
    double? score,
    int? episodes,
    int? episodesAired,
    int? year,
  }) {
    return AnimeSummary(
      shikimoriId: shikimoriId,
      malId: malId,
      anilistId: anilistId ?? this.anilistId,
      name: name,
      russian: russian ?? this.russian,
      english: english ?? this.english,
      posterUrl: posterUrl ?? this.posterUrl,
      kind: kind,
      status: status,
      score: score ?? this.score,
      episodes: episodes ?? this.episodes,
      episodesAired: episodesAired ?? this.episodesAired,
      year: year ?? this.year,
    );
  }

  Map<String, dynamic> toJson() => {
        'shikimoriId': shikimoriId,
        'malId': malId,
        if (anilistId != null) 'anilistId': anilistId,
        'name': name,
        if (russian != null) 'russian': russian,
        if (english != null) 'english': english,
        if (posterUrl != null) 'posterUrl': posterUrl,
        if (kind != null) 'kind': kind,
        if (status != null) 'status': status,
        if (score != null) 'score': score,
        'episodes': episodes,
        'episodesAired': episodesAired,
        if (year != null) 'year': year,
      };

  factory AnimeSummary.fromJson(Map<String, dynamic> json) => AnimeSummary(
        shikimoriId: (json['shikimoriId'] as num).toInt(),
        malId: (json['malId'] as num? ?? json['shikimoriId'] as num).toInt(),
        anilistId: (json['anilistId'] as num?)?.toInt(),
        name: (json['name'] as String?) ?? '',
        russian: json['russian'] as String?,
        english: json['english'] as String?,
        posterUrl: json['posterUrl'] as String?,
        kind: json['kind'] as String?,
        status: json['status'] as String?,
        score: (json['score'] as num?)?.toDouble(),
        episodes: (json['episodes'] as num?)?.toInt() ?? 0,
        episodesAired: (json['episodesAired'] as num?)?.toInt() ?? 0,
        year: (json['year'] as num?)?.toInt(),
      );
}
