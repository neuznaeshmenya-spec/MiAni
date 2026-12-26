import 'package:flutter/material.dart';
import 'package:miani/core/theme/app_theme.dart';
import 'package:miani/features/player/domain/skip_interval.dart';
import 'package:miani/l10n/app_localizations.dart';

/// Overlay button rendered above the video player for AniSkip OP/ED skipping
/// or manual `+85s` jump during the first 3 minutes when no intervals exist.
class SkipOverlay extends StatelessWidget {
  const SkipOverlay({
    super.key,
    required this.activeInterval,
    required this.positionSeconds,
    required this.hasAnySkipData,
    required this.onSkip,
  });

  final SkipInterval? activeInterval;
  final double positionSeconds;
  final bool hasAnySkipData;
  final void Function(double targetSeconds) onSkip;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    String? label;
    double? target;

    if (activeInterval != null) {
      label = activeInterval!.type == SkipType.ed
          ? l10n.playerSkipEd
          : l10n.playerSkipOp;
      target = activeInterval!.endSeconds;
    } else if (!hasAnySkipData && positionSeconds >= 0 && positionSeconds <= 180) {
      label = l10n.playerSkipManual;
      target = positionSeconds + 85;
    }

    if (label == null || target == null) return const SizedBox.shrink();

    return Align(
      alignment: Alignment.bottomRight,
      child: Padding(
        padding: const EdgeInsets.only(right: 16, bottom: 56),
        child: Material(
          color: AppTheme.primary.withValues(alpha: 0.92),
          borderRadius: BorderRadius.circular(10),
          child: InkWell(
            borderRadius: BorderRadius.circular(10),
            onTap: () => onSkip(target!),
            child: Padding(
              padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 9),
              child: Row(
                mainAxisSize: MainAxisSize.min,
                children: [
                  const Icon(
                    Icons.fast_forward_rounded,
                    size: 18,
                    color: Colors.white,
                  ),
                  const SizedBox(width: 6),
                  Text(
                    label,
                    style: const TextStyle(
                      color: Colors.white,
                      fontSize: 13,
                      fontWeight: FontWeight.w700,
                    ),
                  ),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }
}
