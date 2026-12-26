import 'package:flutter/material.dart';
import 'package:miani/features/player/domain/resolved_stream.dart';
import 'package:miani/features/player/domain/skip_interval.dart';
import 'package:miani/features/player/presentation/widgets/video_surface_types.dart';

class PlatformVideoSurface extends StatelessWidget {
  const PlatformVideoSurface({
    super.key,
    required this.stream,
    required this.quality,
    required this.initialPositionSeconds,
    required this.skipIntervals,
    required this.autoSkipOpening,
    this.onPosition,
    this.onCompleted,
    this.onOpenExternal,
  });

  final ResolvedStream stream;
  final String? quality;
  final int initialPositionSeconds;
  final List<SkipInterval> skipIntervals;
  final bool autoSkipOpening;
  final PositionCallback? onPosition;
  final VoidCallback? onCompleted;
  final VoidCallback? onOpenExternal;

  @override
  Widget build(BuildContext context) {
    return const ColoredBox(
      color: Colors.black,
      child: Center(child: Icon(Icons.play_disabled_rounded, size: 48)),
    );
  }
}
