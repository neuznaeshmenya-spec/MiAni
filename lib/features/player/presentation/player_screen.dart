import 'dart:async';
import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:miani/core/providers.dart';
import 'package:miani/core/theme/app_theme.dart';
import 'package:miani/core/widgets/state_views.dart';
import 'package:miani/features/catalog/domain/anime_details.dart';
import 'package:miani/features/catalog/presentation/catalog_providers.dart';
import 'package:miani/features/library/presentation/library_controller.dart';
import 'package:miani/features/player/domain/resolved_stream.dart';
import 'package:miani/features/player/domain/translation_group.dart';
import 'package:miani/features/player/presentation/player_providers.dart';
import 'package:miani/features/player/presentation/widgets/video_surface.dart';
import 'package:miani/features/settings/presentation/settings_controller.dart';
import 'package:miani/l10n/app_localizations.dart';
import 'package:url_launcher/url_launcher.dart';

class PlayerScreen extends ConsumerStatefulWidget {
  const PlayerScreen({
    super.key,
    required this.shikimoriId,
    this.initialEpisode,
    this.initialPositionSeconds,
  });

  final int shikimoriId;
  final int? initialEpisode;
  final int? initialPositionSeconds;

  @override
  ConsumerState<PlayerScreen> createState() => _PlayerScreenState();
}

class _PlayerScreenState extends ConsumerState<PlayerScreen> {
  int? _selectedTranslationId;
  int? _selectedEpisodeNumber;
  String? _selectedQuality;
  bool _autoNext = true;
  bool _resolving = false;
  ResolvedStream? _resolvedStream;
  DateTime _lastSavedAt = DateTime.fromMillisecondsSinceEpoch(0);
  int _lastPositionSeconds = 0;

  void _initSelectionFromLibrary(List<TranslationGroup> groups) {
    if (groups.isEmpty) return;
    final entry = ref.read(libraryControllerProvider)[widget.shikimoriId];

    if (_selectedTranslationId == null) {
      TranslationGroup chosen = groups.first;
      if (entry?.translationId != null) {
        chosen = groups.firstWhere(
          (g) => g.id == entry!.translationId,
          orElse: () => groups.first,
        );
      }
      _selectedTranslationId = chosen.id;
    }

    final activeGroup = groups.firstWhere(
      (g) => g.id == _selectedTranslationId,
      orElse: () => groups.first,
    );

    if (_selectedEpisodeNumber == null) {
      final preferred = widget.initialEpisode ??
          ((entry != null && entry.lastEpisode > 0) ? entry.lastEpisode : 1);
      final hasPreferred =
          activeGroup.episodes.any((e) => e.number == preferred);
      _selectedEpisodeNumber = hasPreferred
          ? preferred
          : (activeGroup.episodes.isNotEmpty
              ? activeGroup.episodes.first.number
              : 1);
      _resolveCurrent(activeGroup);
    }
  }

  Future<void> _resolveCurrent(TranslationGroup group) async {
    final ep = group.episodes.firstWhere(
      (e) => e.number == _selectedEpisodeNumber,
      orElse: () => group.episodes.first,
    );
    setState(() {
      _resolving = true;
      _resolvedStream = null;
    });

    final stream = await ref.read(streamResolverProvider).resolve(
          embedLink: ep.embedLink,
          preferredQuality: _selectedQuality,
        );

    if (!mounted) return;
    setState(() {
      _resolvedStream = stream;
      _selectedQuality = stream.availableQualities.isNotEmpty
          ? (stream.availableQualities.contains(_selectedQuality)
              ? _selectedQuality
              : stream.availableQualities.first)
          : null;
      _resolving = false;
    });
  }

  void _persistProgress({
    required AnimeDetails details,
    required TranslationGroup group,
    required int positionSeconds,
    bool force = false,
  }) {
    final now = DateTime.now();
    if (!force && now.difference(_lastSavedAt).inSeconds < 5) return;
    _lastSavedAt = now;
    _lastPositionSeconds = positionSeconds;
    ref.read(libraryControllerProvider.notifier).updateProgress(
          anime: details.summary,
          episode: _selectedEpisodeNumber ?? 1,
          translationId: group.id,
          translationTitle: group.title,
          positionSeconds: positionSeconds,
        );
  }

  Future<void> _openExternal(String url) async {
    final uri = Uri.tryParse(url);
    if (uri == null) return;
    await launchUrl(uri, mode: LaunchMode.externalApplication);
  }

  void _playNextEpisode(TranslationGroup group, AnimeDetails details) {
    final idx =
        group.episodes.indexWhere((e) => e.number == _selectedEpisodeNumber);
    if (idx < 0 || idx + 1 >= group.episodes.length) return;
    final nextEp = group.episodes[idx + 1];
    setState(() {
      _selectedEpisodeNumber = nextEp.number;
      _lastPositionSeconds = 0;
    });
    _persistProgress(
      details: details,
      group: group,
      positionSeconds: 0,
      force: true,
    );
    _resolveCurrent(group);
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final settings = ref.watch(settingsControllerProvider);
    final detailsAsync = ref.watch(animeDetailsProvider(widget.shikimoriId));
    final translationsAsync =
        ref.watch(translationsProvider(widget.shikimoriId));

    return Scaffold(
      appBar: AppBar(
        title: detailsAsync.maybeWhen(
          data: (d) => Text(
            d.localizedTitle(settings.localeCode),
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
          ),
          orElse: () => Text(l10n.watch),
        ),
        actions: [
          if (_resolvedStream != null && _resolvedStream!.embedUrl.isNotEmpty)
            IconButton(
              tooltip: l10n.playerOpenExternal,
              icon: const Icon(Icons.open_in_new_rounded),
              onPressed: () => _openExternal(_resolvedStream!.embedUrl),
            ),
        ],
      ),
      body: detailsAsync.when(
        loading: () => const Center(child: CircularProgressIndicator()),
        error: (_, _) => ErrorStateView(
          message: l10n.networkError,
          retryLabel: l10n.retry,
          onRetry: () => ref.invalidate(animeDetailsProvider(widget.shikimoriId)),
        ),
        data: (details) {
          if (!settings.hasKodikToken) {
            return EmptyStateView(
              icon: Icons.key_off_rounded,
              title: l10n.playerNoKodikToken,
            );
          }

          return translationsAsync.when(
            loading: () => const Center(child: CircularProgressIndicator()),
            error: (_, _) => ErrorStateView(
              message: l10n.networkError,
              retryLabel: l10n.retry,
              onRetry: () =>
                  ref.invalidate(translationsProvider(widget.shikimoriId)),
            ),
            data: (groups) {
              if (groups.isEmpty) {
                return EmptyStateView(
                  icon: Icons.subtitles_off_outlined,
                  title: l10n.playerNoStreams,
                );
              }

              WidgetsBinding.instance.addPostFrameCallback((_) {
                if (mounted && _selectedEpisodeNumber == null) {
                  _initSelectionFromLibrary(groups);
                }
              });

              final activeGroup = groups.firstWhere(
                (g) => g.id == _selectedTranslationId,
                orElse: () => groups.first,
              );
              final activeEpisode = _selectedEpisodeNumber ??
                  (activeGroup.episodes.isNotEmpty
                      ? activeGroup.episodes.first.number
                      : 1);

              final skipAsync = ref.watch(
                skipIntervalsProvider(
                  (malId: details.summary.malId, episode: activeEpisode),
                ),
              );
              final skipIntervals = skipAsync.maybeWhen(
                data: (items) => items,
                orElse: () => const [],
              );

              final entry = ref.read(libraryControllerProvider)[widget.shikimoriId];
              final startSeconds = widget.initialPositionSeconds ??
                  ((entry != null && entry.lastEpisode == activeEpisode)
                      ? entry.positionSeconds
                      : 0);

              return Column(
                children: [
                  // Translation/dub switcher directly above the player.
                  SizedBox(
                    height: 46,
                    child: ListView.separated(
                      padding: const EdgeInsets.symmetric(horizontal: 12),
                      scrollDirection: Axis.horizontal,
                      itemCount: groups.length,
                      separatorBuilder: (_, _) => const SizedBox(width: 8),
                      itemBuilder: (context, index) {
                        final group = groups[index];
                        final selected = group.id == activeGroup.id;
                        return ChoiceChip(
                          selected: selected,
                          label: Text('${group.title} (${group.episodesCount})'),
                          onSelected: (_) {
                            setState(() {
                              _selectedTranslationId = group.id;
                              if (!group.episodes.any(
                                (e) => e.number == _selectedEpisodeNumber,
                              )) {
                                _selectedEpisodeNumber =
                                    group.episodes.isNotEmpty
                                        ? group.episodes.first.number
                                        : 1;
                              }
                            });
                            _persistProgress(
                              details: details,
                              group: group,
                              positionSeconds: _lastPositionSeconds,
                              force: true,
                            );
                            _resolveCurrent(group);
                          },
                        );
                      },
                    ),
                  ),
                  const SizedBox(height: 8),
                  // Video surface (16:9 responsive container).
                  AspectRatio(
                    aspectRatio: 16 / 9,
                    child: _resolving || _resolvedStream == null
                        ? const ColoredBox(
                            color: Colors.black,
                            child: Center(child: CircularProgressIndicator()),
                          )
                        : PlatformVideoSurface(
                            stream: _resolvedStream!,
                            quality: _selectedQuality,
                            initialPositionSeconds: startSeconds,
                            skipIntervals: skipIntervals.cast(),
                            autoSkipOpening: settings.autoSkipOpening,
                            onPosition: (pos, _) => _persistProgress(
                              details: details,
                              group: activeGroup,
                              positionSeconds: pos.floor(),
                            ),
                            onCompleted: _autoNext
                                ? () => _playNextEpisode(activeGroup, details)
                                : null,
                            onOpenExternal: () =>
                                _openExternal(_resolvedStream!.embedUrl),
                          ),
                  ),
                  // Controls strip: quality selector + auto-next toggle.
                  Padding(
                    padding: const EdgeInsets.symmetric(
                      horizontal: 14,
                      vertical: 8,
                    ),
                    child: Row(
                      children: [
                        if (_resolvedStream != null &&
                            _resolvedStream!.availableQualities.isNotEmpty) ...[
                          Text(
                            '${l10n.playerQuality}: ',
                            style: const TextStyle(
                              color: AppTheme.textSecondary,
                              fontSize: 12.5,
                            ),
                          ),
                          DropdownButton<String>(
                            value: _selectedQuality,
                            isDense: true,
                            underline: const SizedBox.shrink(),
                            items: _resolvedStream!.availableQualities
                                .map(
                                  (q) => DropdownMenuItem(
                                    value: q,
                                    child: Text(q),
                                  ),
                                )
                                .toList(),
                            onChanged: (q) =>
                                setState(() => _selectedQuality = q),
                          ),
                        ],
                        const Spacer(),
                        Text(
                          l10n.playerAutoNext,
                          style: const TextStyle(
                            color: AppTheme.textSecondary,
                            fontSize: 12.5,
                          ),
                        ),
                        Switch(
                          value: _autoNext,
                          onChanged: (val) => setState(() => _autoNext = val),
                        ),
                      ],
                    ),
                  ),
                  if (kIsWeb &&
                      _resolvedStream != null &&
                      !_resolvedStream!.isDirectPlayable)
                    Padding(
                      padding: const EdgeInsets.symmetric(horizontal: 14),
                      child: Container(
                        padding: const EdgeInsets.all(10),
                        decoration: BoxDecoration(
                          color: AppTheme.surfaceElevated,
                          borderRadius: BorderRadius.circular(10),
                          border: Border.all(color: AppTheme.border),
                        ),
                        child: Text(
                          l10n.playerWebFallbackHint,
                          style: const TextStyle(
                            fontSize: 12,
                            color: AppTheme.textSecondary,
                          ),
                        ),
                      ),
                    ),
                  const SizedBox(height: 8),
                  // Episodes header & grid.
                  Padding(
                    padding: const EdgeInsets.symmetric(horizontal: 14),
                    child: Align(
                      alignment: Alignment.centerLeft,
                      child: Text(
                        '${l10n.playerEpisodes} (${activeGroup.episodesCount})',
                        style: const TextStyle(
                          fontSize: 15,
                          fontWeight: FontWeight.w700,
                        ),
                      ),
                    ),
                  ),
                  const SizedBox(height: 8),
                  Expanded(
                    child: GridView.builder(
                      padding: const EdgeInsets.fromLTRB(14, 0, 14, 24),
                      gridDelegate:
                          const SliverGridDelegateWithMaxCrossAxisExtent(
                        maxCrossAxisExtent: 86,
                        mainAxisSpacing: 8,
                        crossAxisSpacing: 8,
                        childAspectRatio: 1.9,
                      ),
                      itemCount: activeGroup.episodes.length,
                      itemBuilder: (context, index) {
                        final ep = activeGroup.episodes[index];
                        final selected = ep.number == activeEpisode;
                        return OutlinedButton(
                          style: OutlinedButton.styleFrom(
                            padding: EdgeInsets.zero,
                            backgroundColor: selected
                                ? AppTheme.primary
                                : AppTheme.surface,
                            foregroundColor:
                                selected ? Colors.white : AppTheme.textPrimary,
                            side: BorderSide(
                              color: selected
                                  ? AppTheme.primary
                                  : AppTheme.border,
                            ),
                          ),
                          onPressed: () {
                            setState(() {
                              _selectedEpisodeNumber = ep.number;
                              _lastPositionSeconds = 0;
                            });
                            _persistProgress(
                              details: details,
                              group: activeGroup,
                              positionSeconds: 0,
                              force: true,
                            );
                            _resolveCurrent(activeGroup);
                          },
                          child: Text(
                            '${ep.number}',
                            style: const TextStyle(fontWeight: FontWeight.w700),
                          ),
                        );
                      },
                    ),
                  ),
                ],
              );
            },
          );
        },
      ),
    );
  }
}
