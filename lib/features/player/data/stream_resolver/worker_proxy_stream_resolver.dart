import 'package:miani/core/config/app_config.dart';
import 'package:miani/core/network/dio_client.dart';
import 'package:miani/features/player/data/stream_resolver/kodik_stream_resolver.dart';
import 'package:miani/features/player/data/stream_resolver/stream_resolver.dart';
import 'package:miani/features/player/domain/resolved_stream.dart';

/// Resolves playable HLS/MP4 URLs via a user-deployed Cloudflare Worker proxy.
///
/// Expected Worker endpoint contract:
/// `GET <proxyUrl>/resolve?url=<encoded_embed_link>`
/// Returns JSON:
/// `{ "embedUrl": "...", "sources": { "720p": "https://...", "480p": "..." }, "headers": {} }`
class WorkerProxyStreamResolver implements StreamResolver {
  WorkerProxyStreamResolver({
    required DioClient client,
    required String proxyBaseUrl,
  })  : _client = client,
        _proxyBaseUrl = AppConfig.normalizeProxyUrl(proxyBaseUrl),
        _fallback = KodikStreamResolver(client);

  final DioClient _client;
  final String _proxyBaseUrl;
  final KodikStreamResolver _fallback;

  @override
  Future<ResolvedStream> resolve({
    required String embedLink,
    String? preferredQuality,
  }) async {
    if (_proxyBaseUrl.isEmpty) {
      return _fallback.resolve(
        embedLink: embedLink,
        preferredQuality: preferredQuality,
      );
    }

    try {
      final endpoint = '$_proxyBaseUrl/resolve?url='
          '${Uri.encodeQueryComponent(embedLink)}';
      final response = await _client.dio.get<Map<String, dynamic>>(endpoint);
      final data = response.data;
      if (data == null) {
        return await _fallback.resolve(embedLink: embedLink);
      }

      final rawSources = data['sources'];
      final sources = <String, String>{};
      if (rawSources is Map) {
        for (final entry in rawSources.entries) {
          final url = entry.value?.toString().trim() ?? '';
          if (url.isNotEmpty) {
            sources[entry.key.toString()] = url;
          }
        }
      }

      final rawHeaders = data['headers'];
      final headers = <String, String>{};
      if (rawHeaders is Map) {
        for (final entry in rawHeaders.entries) {
          headers[entry.key.toString()] = entry.value.toString();
        }
      }

      final embedUrl = (data['embedUrl'] as String?) ?? embedLink;
      return ResolvedStream(
        embedUrl: embedUrl,
        sourcesByQuality: sources,
        headers: headers,
        isDirectPlayable: sources.isNotEmpty,
      );
    } catch (_) {
      return _fallback.resolve(embedLink: embedLink);
    }
  }
}
