class EpisodeItem {
  const EpisodeItem({
    required this.number,
    required this.embedLink,
    this.title,
  });

  final int number;
  final String embedLink;
  final String? title;
}

class TranslationGroup {
  const TranslationGroup({
    required this.id,
    required this.title,
    required this.type,
    required this.seasonLink,
    required this.episodes,
  });

  final int id;
  final String title;

  /// Kodik translation type: `voice` or `subtitles`.
  final String type;
  final String seasonLink;
  final List<EpisodeItem> episodes;

  int get episodesCount => episodes.length;
}
