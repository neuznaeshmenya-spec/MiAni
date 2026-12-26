/// Resolved playable video source returned by a [StreamResolver].
class ResolvedStream {
  const ResolvedStream({
    required this.embedUrl,
    this.sourcesByQuality = const {},
    this.headers = const {},
    this.isDirectPlayable = false,
  });

  /// Safe fallback embed iframe / external player URL.
  final String embedUrl;

  /// Direct stream URLs keyed by quality label (e.g. `720p`, `480p`, `360p`).
  final Map<String, String> sourcesByQuality;

  /// Optional HTTP headers (e.g. Referer) required for native playback.
  final Map<String, String> headers;

  final bool isDirectPlayable;

  List<String> get availableQualities => sourcesByQuality.keys.toList();

  String? urlForQuality(String? quality) {
    if (sourcesByQuality.isEmpty) return null;
    if (quality != null && sourcesByQuality.containsKey(quality)) {
      return sourcesByQuality[quality];
    }
    for (final preferred in const ['1080p', '720p', '480p', '360p']) {
      if (sourcesByQuality.containsKey(preferred)) {
        return sourcesByQuality[preferred];
      }
    }
    return sourcesByQuality.values.first;
  }
}
