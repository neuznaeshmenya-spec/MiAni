import 'package:miani/features/player/domain/resolved_stream.dart';

/// Isolated stream resolution contract so direct stream extraction and
/// Cloudflare Worker proxying can evolve independently of the player UI.
abstract class StreamResolver {
  Future<ResolvedStream> resolve({
    required String embedLink,
    String? preferredQuality,
  });
}
