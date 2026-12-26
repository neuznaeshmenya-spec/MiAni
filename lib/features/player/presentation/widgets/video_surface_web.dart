import 'dart:ui_web' as ui_web;
import 'package:flutter/material.dart';
import 'package:miani/core/theme/app_theme.dart';
import 'package:miani/features/player/domain/resolved_stream.dart';
import 'package:miani/features/player/domain/skip_interval.dart';
import 'package:miani/features/player/presentation/widgets/skip_overlay.dart';
import 'package:miani/features/player/presentation/widgets/video_surface_types.dart';
import 'package:miani/l10n/app_localizations.dart';
import 'package:web/web.dart' as web;

/// Web video surface supporting HTML5 `<video playsinline>` for direct/proxied
/// streams and a CORS-safe `<iframe>` embed fallback (ideal for iOS Safari PWA).
class PlatformVideoSurface extends StatefulWidget {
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
  State<PlatformVideoSurface> createState() => _PlatformVideoSurfaceState();
}

class _PlatformVideoSurfaceState extends State<PlatformVideoSurface> {
  static int _viewCounter = 0;
  late String _viewType;
  web.HTMLVideoElement? _videoElement;
  double _positionSeconds = 0;
  bool _autoSkippedOp = false;

  String? get _directUrl => widget.stream.urlForQuality(widget.quality);

  @override
  void initState() {
    super.initState();
    _registerView();
  }

  @override
  void didUpdateWidget(covariant PlatformVideoSurface oldWidget) {
    super.didUpdateWidget(oldWidget);
    final oldDirect = oldWidget.stream.urlForQuality(oldWidget.quality);
    if (oldDirect != _directUrl ||
        oldWidget.stream.embedUrl != widget.stream.embedUrl) {
      _autoSkippedOp = false;
      _registerView();
    }
  }

  void _registerView() {
    _viewCounter++;
    _viewType = 'miani-player-view-$_viewCounter';
    final direct = _directUrl;

    if (direct != null && direct.isNotEmpty) {
      ui_web.platformViewRegistry.registerViewFactory(_viewType, (int _) {
        final video = web.HTMLVideoElement()
          ..src = direct
          ..controls = true
          ..autoplay = false
          ..setAttribute('playsinline', 'true')
          ..setAttribute('webkit-playsinline', 'true')
          ..style.width = '100%'
          ..style.height = '100%'
          ..style.backgroundColor = '#000000';

        if (widget.initialPositionSeconds > 0) {
          video.currentTime = widget.initialPositionSeconds.toDouble();
        }

        video.onTimeUpdate.listen((_) {
          final sec = video.currentTime.toDouble();
          final dur = video.duration.isFinite ? video.duration.toDouble() : 0.0;
          if (mounted) {
            setState(() => _positionSeconds = sec);
          }
          widget.onPosition?.call(sec, dur);

          if (widget.autoSkipOpening && !_autoSkippedOp) {
            for (final interval in widget.skipIntervals) {
              if (interval.type == SkipType.op && interval.contains(sec)) {
                _autoSkippedOp = true;
                video.currentTime = interval.endSeconds;
                break;
              }
            }
          }
        });

        video.onEnded.listen((_) => widget.onCompleted?.call());
        _videoElement = video;
        return video;
      });
    } else if (widget.stream.embedUrl.isNotEmpty) {
      _videoElement = null;
      final embed = widget.stream.embedUrl;
      ui_web.platformViewRegistry.registerViewFactory(_viewType, (int _) {
        final iframe = web.HTMLIFrameElement()
          ..src = embed
          ..style.border = '0'
          ..style.width = '100%'
          ..style.height = '100%'
          ..style.backgroundColor = '#000000'
          ..setAttribute(
            'allow',
            'autoplay; fullscreen; encrypted-media; picture-in-picture',
          )
          ..allowFullscreen = true;
        return iframe;
      });
    }
  }

  SkipInterval? get _currentSkip {
    for (final interval in widget.skipIntervals) {
      if (interval.contains(_positionSeconds)) return interval;
    }
    return null;
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final hasDirect = _directUrl != null && _directUrl!.isNotEmpty;
    final hasEmbed = widget.stream.embedUrl.isNotEmpty;

    if (!hasDirect && !hasEmbed) {
      return ColoredBox(
        color: Colors.black,
        child: Center(
          child: Text(
            l10n.playerLoadError,
            style: const TextStyle(color: AppTheme.textSecondary),
          ),
        ),
      );
    }

    return Stack(
      fit: StackFit.expand,
      children: [
        HtmlElementView(key: ValueKey(_viewType), viewType: _viewType),
        if (hasDirect)
          SkipOverlay(
            activeInterval: _currentSkip,
            positionSeconds: _positionSeconds,
            hasAnySkipData: widget.skipIntervals.isNotEmpty,
            onSkip: (target) {
              if (_videoElement != null) {
                _videoElement!.currentTime = target;
              }
            },
          ),
      ],
    );
  }
}
