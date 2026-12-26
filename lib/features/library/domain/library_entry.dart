import 'package:miani/features/catalog/domain/anime_summary.dart';
import 'package:miani/features/library/domain/list_status.dart';

/// Stored per-user anime progress record.
class LibraryEntry {
  const LibraryEntry({
    required this.anime,
    required this.status,
    this.lastEpisode = 0,
    this.translationId,
    this.translationTitle,
    this.positionSeconds = 0,
    required this.updatedAt,
  });

  final AnimeSummary anime;
  final ListStatus status;
  final int lastEpisode;
  final int? translationId;
  final String? translationTitle;
  final int positionSeconds;
  final DateTime updatedAt;

  int get shikimoriId => anime.shikimoriId;

  LibraryEntry copyWith({
    AnimeSummary? anime,
    ListStatus? status,
    int? lastEpisode,
    int? translationId,
    String? translationTitle,
    int? positionSeconds,
    DateTime? updatedAt,
  }) {
    return LibraryEntry(
      anime: anime ?? this.anime,
      status: status ?? this.status,
      lastEpisode: lastEpisode ?? this.lastEpisode,
      translationId: translationId ?? this.translationId,
      translationTitle: translationTitle ?? this.translationTitle,
      positionSeconds: positionSeconds ?? this.positionSeconds,
      updatedAt: updatedAt ?? this.updatedAt,
    );
  }

  Map<String, dynamic> toJson() => {
        'anime': anime.toJson(),
        'status': status.key,
        'lastEpisode': lastEpisode,
        if (translationId != null) 'translationId': translationId,
        if (translationTitle != null) 'translationTitle': translationTitle,
        'positionSeconds': positionSeconds,
        'updatedAt': updatedAt.toUtc().toIso8601String(),
      };

  factory LibraryEntry.fromJson(Map<String, dynamic> json) {
    final animeMap = json['anime'];
    final parsedAnime = animeMap is Map<String, dynamic>
        ? AnimeSummary.fromJson(animeMap)
        : AnimeSummary.fromJson(Map<String, dynamic>.from(animeMap as Map));

    return LibraryEntry(
      anime: parsedAnime,
      status: ListStatus.fromKey(json['status'] as String?),
      lastEpisode: (json['lastEpisode'] as num?)?.toInt() ?? 0,
      translationId: (json['translationId'] as num?)?.toInt(),
      translationTitle: json['translationTitle'] as String?,
      positionSeconds: (json['positionSeconds'] as num?)?.toInt() ?? 0,
      updatedAt: DateTime.tryParse((json['updatedAt'] as String?) ?? '') ??
          DateTime.fromMillisecondsSinceEpoch(0, isUtc: true),
    );
  }
}
