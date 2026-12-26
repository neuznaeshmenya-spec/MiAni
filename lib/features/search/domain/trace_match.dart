import 'package:miani/features/catalog/domain/anime_summary.dart';

class TraceMatch {
  const TraceMatch({
    required this.anilistId,
    required this.similarity,
    this.episode,
    this.fromSeconds = 0,
    this.toSeconds = 0,
    this.previewImageUrl,
    this.filename,
    this.anime,
  });

  final int anilistId;
  final double similarity; // 0.0 - 1.0
  final String? episode;
  final double fromSeconds;
  final double toSeconds;
  final String? previewImageUrl;
  final String? filename;
  final AnimeSummary? anime;

  int get episodeNumber => int.tryParse(episode ?? '') ?? 1;

  String get similarityPercent => (similarity * 100).toStringAsFixed(1);

  TraceMatch copyWith({AnimeSummary? anime}) => TraceMatch(
        anilistId: anilistId,
        similarity: similarity,
        episode: episode,
        fromSeconds: fromSeconds,
        toSeconds: toSeconds,
        previewImageUrl: previewImageUrl,
        filename: filename,
        anime: anime ?? this.anime,
      );
}
