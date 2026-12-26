import 'dart:async';
import 'package:flutter/material.dart';
import 'package:media_kit/media_kit.dart';
import 'package:media_kit_video/media_kit_video.dart';
import 'package:miani/core/theme/app_theme.dart';
import 'package:miani/core/utils/time_formatter.dart';
import 'package:miani/features/player/domain/resolved_stream.dart';
import 'package:miani/features/player/domain/skip_interval.dart';
import 'package:miani/features/player/presentation/widgets/skip_overlay.dart';
import 'package:miani/features/player/presentation/widgets/video_surface_types.dart';
import 'package:miani/l10n/app_localizations.dart';
import 'package:screen_brightness/screen_brightness.dart';
import 'package:volume_controller/volume_controller.dart';
import 'package:wakelock_plus/wakelock_plus.dart';

/// Native Android player powered by `media_kit` with brightness, volume,
/// horizontal seek gestures, double-tap seek, and AniSkip OP/ED handling.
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
  Player? _player;
  VideoController? _controller;
  StreamSubscription<Duration>? _posSub;
  StreamSubscription<bool>? _completedSub;

  double _positionSeconds = 0;
  double _durationSeconds = 0;
  bool _autoSkippedOp = false;
  bool _seekRestored = false;

  String? _gestureHud;
  Timer? _hudTimer;
  double _dragStartBrightness = 0.5;
  double _dragStartVolume = 0.5;
  double _dragStartSeek = 0;

  String? get _activeUrl => widget.stream.urlForQuality(widget.quality);

  @override
  void initState() {
    super.initState();
    _initPlayer();
  }

  @override
  void didUpdateWidget(covariant PlatformVideoSurface oldWidget) {
    super.didUpdateWidget(oldWidget);
    final oldUrl = oldWidget.stream.urlForQuality(oldWidget.quality);
    if (oldUrl != _activeUrl) {
      _autoSkippedOp = false;
      _seekRestored = false;
      _openActiveMedia(startAt: oldUrl == null ? widget.initialPositionSeconds : _positionSeconds.floor());
    }
  }

  Future<void> _initPlayer() async {
    final url = _activeUrl;
    if (url == null || url.isEmpty) return;

    try {
      WakelockPlus.enable();
    } catch (_) {}

    final player = Player();
    final controller = VideoController(player);
    _player = player;
    _controller = controller;

    _posSub = player.stream.position.listen((pos) {
      final sec = pos.inMilliseconds / 1000.0;
      final dur = player.state.duration.inMilliseconds / 1000.0;
      if (!_seekRestored &&
          widget.initialPositionSeconds > 0 &&
          dur > widget.initialPositionSeconds) {
        _seekRestored = true;
        player.seek(Duration(seconds: widget.initialPositionSeconds));
        return;
      }

      if (mounted) {
        setState(() {
          _positionSeconds = sec;
          _durationSeconds = dur;
        });
      }
      widget.onPosition?.call(sec, dur);

      if (widget.autoSkipOpening && !_autoSkippedOp) {
        for (final interval in widget.skipIntervals) {
          if (interval.type == SkipType.op && interval.contains(sec)) {
            _autoSkippedOp = true;
            player.seek(Duration(seconds: interval.endSeconds.ceil()));
            break;
          }
        }
      }
    });

    _completedSub = player.stream.completed.listen((done) {
      if (done) widget.onCompleted?.call();
    });

    await _openActiveMedia(startAt: widget.initialPositionSeconds);
    if (mounted) setState(() {});
  }

  Future<void> _openActiveMedia({required int startAt}) async {
    final url = _activeUrl;
    final player = _player;
    if (url == null || url.isEmpty || player == null) return;
    await player.open(
      Media(url, httpHeaders: widget.stream.headers),
      play: true,
    );
    if (startAt > 0) {
      _seekRestored = false;
    }
  }

  void _showHud(String text) {
    _hudTimer?.cancel();
    setState(() => _gestureHud = text);
    _hudTimer = Timer(const Duration(milliseconds: 900), () {
      if (mounted) setState(() => _gestureHud = null);
    });
  }

  SkipInterval? get _currentSkip {
    for (final interval in widget.skipIntervals) {
      if (interval.contains(_positionSeconds)) return interval;
    }
    return null;
  }

  @override
  void dispose() {
    _hudTimer?.cancel();
    _posSub?.cancel();
    _completedSub?.cancel();
    _player?.dispose();
    try {
      WakelockPlus.disable();
      ScreenBrightness.instance.resetApplicationScreenBrightness();
    } catch (_) {}
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final url = _activeUrl;

    if (url == null || url.isEmpty || _controller == null) {
      return ColoredBox(
        color: Colors.black,
        child: Center(
          child: Padding(
            padding: const EdgeInsets.all(20),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                const Icon(
                  Icons.ondemand_video_rounded,
                  color: AppTheme.textSecondary,
                  size: 40,
                ),
                const SizedBox(height: 10),
                Text(
                  l10n.playerLoadError,
                  textAlign: TextAlign.center,
                  style: const TextStyle(color: AppTheme.textSecondary),
                ),
                if (widget.stream.embedUrl.isNotEmpty &&
                    widget.onOpenExternal != null) ...[
                  const SizedBox(height: 12),
                  FilledButton.icon(
                    onPressed: widget.onOpenExternal,
                    icon: const Icon(Icons.open_in_new_rounded),
                    label: Text(l10n.playerOpenExternal),
                  ),
                ],
              ],
            ),
          ),
        ),
      );
    }

    return LayoutBuilder(
      builder: (context, constraints) {
        final halfWidth = constraints.maxWidth / 2;
        return GestureDetector(
          behavior: HitTestBehavior.translucent,
          onDoubleTapDown: (details) {
            final player = _player;
            if (player == null) return;
            final delta = details.localPosition.dx < halfWidth ? -10 : 10;
            final target = (_positionSeconds + delta).clamp(
              0.0,
              _durationSeconds > 0 ? _durationSeconds : _positionSeconds + 10,
            );
            player.seek(Duration(seconds: target.floor()));
            _showHud(delta > 0 ? '+10s' : '-10s');
          },
          onVerticalDragStart: (details) async {
            final isLeft = details.localPosition.dx < halfWidth;
            try {
              if (isLeft) {
                _dragStartBrightness =
                    await ScreenBrightness.instance.application;
              } else {
                _dragStartVolume = await VolumeController.instance.getVolume();
              }
            } catch (_) {}
          },
          onVerticalDragUpdate: (details) async {
            final isLeft = details.localPosition.dx < halfWidth;
            final delta = -details.primaryDelta! / constraints.maxHeight;
            try {
              if (isLeft) {
                final next = (_dragStartBrightness + delta).clamp(0.05, 1.0);
                _dragStartBrightness = next;
                await ScreenBrightness.instance
                    .setApplicationScreenBrightness(next);
                _showHud('☀ ${(next * 100).round()}%');
              } else {
                final next = (_dragStartVolume + delta).clamp(0.0, 1.0);
                _dragStartVolume = next;
                await VolumeController.instance.setVolume(next);
                _showHud('🔊 ${(next * 100).round()}%');
              }
            } catch (_) {}
          },
          onHorizontalDragStart: (_) => _dragStartSeek = _positionSeconds,
          onHorizontalDragUpdate: (details) {
            final delta = details.primaryDelta! * 0.4;
            final next = (_dragStartSeek + delta).clamp(
              0.0,
              _durationSeconds > 0 ? _durationSeconds : _dragStartSeek + 60,
            );
            _dragStartSeek = next;
            _showHud(formatSeconds(next));
          },
          onHorizontalDragEnd: (_) {
            _player?.seek(Duration(seconds: _dragStartSeek.floor()));
          },
          child: Stack(
            fit: StackFit.expand,
            children: [
              Video(controller: _controller!),
              SkipOverlay(
                activeInterval: _currentSkip,
                positionSeconds: _positionSeconds,
                hasAnySkipData: widget.skipIntervals.isNotEmpty,
                onSkip: (target) {
                  _player?.seek(Duration(seconds: target.floor()));
                },
              ),
              if (_gestureHud != null)
                Center(
                  child: Container(
                    padding: const EdgeInsets.symmetric(
                      horizontal: 16,
                      vertical: 10,
                    ),
                    decoration: BoxDecoration(
                      color: Colors.black.withValues(alpha: 0.72),
                      borderRadius: BorderRadius.circular(12),
                    ),
                    child: Text(
                      _gestureHud!,
                      style: const TextStyle(
                        color: Colors.white,
                        fontSize: 18,
                        fontWeight: FontWeight.w700,
                      ),
                    ),
                  ),
                ),
            ],
          ),
        );
      },
    );
  }
}
