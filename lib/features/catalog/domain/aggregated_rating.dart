/// Aggregated rating across Shikimori, MyAnimeList (Jikan), and AniList.
///
/// Normalized to a unified 5-point scale (e.g. `4.6 / 5`).
class AggregatedRating {
  const AggregatedRating({
    this.shikimoriScore10,
    this.malScore10,
    this.anilistScore100,
  });

  final double? shikimoriScore10;
  final double? malScore10;
  final int? anilistScore100;

  double? get shikimori5 =>
      _valid(shikimoriScore10) ? shikimoriScore10! / 2.0 : null;

  double? get mal5 => _valid(malScore10) ? malScore10! / 2.0 : null;

  double? get anilist5 =>
      (anilistScore100 != null && anilistScore100! > 0)
          ? anilistScore100! / 20.0
          : null;

  double? get average5 {
    final values = <double>[
      ?shikimori5,
      ?mal5,
      ?anilist5,
    ];
    if (values.isEmpty) return null;
    final sum = values.reduce((a, b) => a + b);
    return sum / values.length;
  }

  int get sourceCount =>
      (shikimori5 != null ? 1 : 0) +
      (mal5 != null ? 1 : 0) +
      (anilist5 != null ? 1 : 0);

  String get formattedAverage =>
      average5 == null ? '—' : average5!.toStringAsFixed(1);

  static bool _valid(double? score) => score != null && score > 0;
}
