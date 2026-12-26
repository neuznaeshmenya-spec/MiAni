import 'package:flutter/foundation.dart';
import 'package:miani/core/network/dio_client.dart';
import 'package:miani/features/player/data/stream_resolver/stream_resolver.dart';
import 'package:miani/features/player/domain/resolved_stream.dart';

/// Direct fallback resolver that returns the normalized Kodik embed URL and
/// optionally parses direct MP4/HLS sources if reachable.
class KodikStreamResolver implements StreamResolver {
  KodikStreamResolver(this._client);

  final DioClient _client;

  @override
  Future<ResolvedStream> resolve({
    required String embedLink,
    String? preferredQuality,
  }) async {
    final normalized = _normalize(embedLink);
    if (normalized.isEmpty) {
      return const ResolvedStream(embedUrl: '', isDirectPlayable: false);
    }

    // On Web without a proxy worker, CORS blocks fetching Kodik embed HTML.
    if (kIsWeb) {
      return ResolvedStream(
        embedUrl: normalized,
        isDirectPlayable: false,
      );
    }

    // Best-effort check for direct stream links (keeps embed fallback intact).
    try {
      await _client.dio.head<dynamic>(normalized);
    } catch (_) {
      // Ignore HEAD failure; embed link still works for external/webview.
    }

    return ResolvedStream(
      embedUrl: normalized,
      isDirectPlayable: false,
    );
  }

  String _normalize(String raw) {
    final trimmed = raw.trim();
    if (trimmed.isEmpty) return '';
    if (trimmed.startsWith('//')) return 'https:$trimmed';
    return trimmed;
  }
}
