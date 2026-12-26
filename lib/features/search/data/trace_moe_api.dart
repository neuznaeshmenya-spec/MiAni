import 'dart:typed_data';
import 'package:dio/dio.dart';
import 'package:miani/core/config/app_config.dart';
import 'package:miani/core/network/dio_client.dart';
import 'package:miani/features/search/domain/trace_match.dart';

/// Public trace.moe API client (no API key required).
class TraceMoeApi {
  TraceMoeApi(this._client);

  final DioClient _client;

  Future<List<TraceMatch>> searchByImageBytes(
    Uint8List bytes, {
    String filename = 'frame.jpg',
    String contentType = 'image/jpeg',
  }) async {
    final formData = FormData.fromMap({
      'image': MultipartFile.fromBytes(
        bytes,
        filename: filename,
        contentType: DioMediaType.parse(contentType),
      ),
    });

    final response = await _client.dio.post<Map<String, dynamic>>(
      '${AppConfig.traceMoeBaseUrl}/search',
      data: formData,
      options: Options(contentType: 'multipart/form-data'),
    );

    final rawList = (response.data?['result'] as List<dynamic>?) ?? const [];
    final results = <TraceMatch>[];
    for (final item in rawList) {
      if (item is! Map<String, dynamic>) continue;
      final anilistId = (item['anilist'] as num?)?.toInt();
      if (anilistId == null || anilistId <= 0) continue;
      final similarity = (item['similarity'] as num?)?.toDouble() ?? 0.0;
      results.add(
        TraceMatch(
          anilistId: anilistId,
          similarity: similarity,
          episode: item['episode']?.toString(),
          fromSeconds: (item['from'] as num?)?.toDouble() ?? 0.0,
          toSeconds: (item['to'] as num?)?.toDouble() ?? 0.0,
          previewImageUrl: item['image'] as String?,
          filename: item['filename'] as String?,
        ),
      );
    }
    return results.take(8).toList();
  }
}
