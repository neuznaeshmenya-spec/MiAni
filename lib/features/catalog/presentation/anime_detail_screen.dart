import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:miani/core/theme/app_theme.dart';
import 'package:miani/core/widgets/anime_poster.dart';
import 'package:miani/core/widgets/state_views.dart';
import 'package:miani/features/catalog/domain/aggregated_rating.dart';
import 'package:miani/features/catalog/domain/anime_details.dart';
import 'package:miani/features/catalog/presentation/catalog_providers.dart';
import 'package:miani/features/library/domain/list_status.dart';
import 'package:miani/features/library/presentation/library_controller.dart';
import 'package:miani/features/settings/presentation/settings_controller.dart';
import 'package:miani/l10n/app_localizations.dart';

class AnimeDetailScreen extends ConsumerStatefulWidget {
  const AnimeDetailScreen({
    super.key,
    required this.shikimoriId,
    this.initialEpisode,
    this.initialPositionSeconds,
  });

  final int shikimoriId;
  final int? initialEpisode;
  final int? initialPositionSeconds;

  @override
  ConsumerState<AnimeDetailScreen> createState() => _AnimeDetailScreenState();
}

class _AnimeDetailScreenState extends ConsumerState<AnimeDetailScreen> {
  bool _ratingsExpanded = false;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final locale = ref.watch(settingsControllerProvider).localeCode;
    final detailsAsync = ref.watch(animeDetailsProvider(widget.shikimoriId));
    final entry = ref.watch(
      libraryControllerProvider.select((m) => m[widget.shikimoriId]),
    );

    return Scaffold(
      appBar: AppBar(),
      body: detailsAsync.when(
        loading: () => const Center(child: CircularProgressIndicator()),
        error: (_, _) => ErrorStateView(
          message: l10n.networkError,
          retryLabel: l10n.retry,
          onRetry: () => ref.invalidate(animeDetailsProvider(widget.shikimoriId)),
        ),
        data: (details) => DefaultTabController(
          length: 2,
          child: NestedScrollView(
            headerSliverBuilder: (context, _) => [
              SliverToBoxAdapter(
                child: Padding(
                  padding: const EdgeInsets.fromLTRB(16, 4, 16, 12),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      _buildHeader(context, details, locale, l10n),
                      const SizedBox(height: 16),
                      _buildRatingCard(details.rating, l10n),
                      const SizedBox(height: 14),
                      _buildActions(context, details, entry?.lastEpisode,
                          entry?.status, l10n),
                    ],
                  ),
                ),
              ),
              SliverPersistentHeader(
                pinned: true,
                delegate: _TabHeaderDelegate(
                  TabBar(
                    tabs: [
                      Tab(text: l10n.tabOverview),
                      Tab(
                        text:
                            '${l10n.tabFranchise} (${details.franchise.length})',
                      ),
                    ],
                  ),
                ),
              ),
            ],
            body: TabBarView(
              children: [
                _buildOverviewTab(details, locale, l10n),
                _buildFranchiseTab(context, details, locale, l10n),
              ],
            ),
          ),
        ),
      ),
    );
  }

  Widget _buildHeader(
    BuildContext context,
    AnimeDetails details,
    String locale,
    AppLocalizations l10n,
  ) {
    final s = details.summary;
    final statusLabel = switch (s.status) {
      'ongoing' => l10n.statusOngoing,
      'released' => l10n.statusReleased,
      'anons' => l10n.statusAnons,
      _ => l10n.statusUnknown,
    };

    return Row(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        AnimePoster(
          imageUrl: s.posterUrl,
          width: 118,
          height: 170,
          borderRadius: 14,
        ),
        const SizedBox(width: 14),
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                details.localizedTitle(locale),
                style: const TextStyle(
                  fontSize: 19,
                  fontWeight: FontWeight.w800,
                  height: 1.2,
                ),
              ),
              if (s.name.isNotEmpty && s.name != details.localizedTitle(locale))
                Padding(
                  padding: const EdgeInsets.only(top: 4),
                  child: Text(
                    s.name,
                    maxLines: 2,
                    overflow: TextOverflow.ellipsis,
                    style: const TextStyle(
                      color: AppTheme.textSecondary,
                      fontSize: 12.5,
                    ),
                  ),
                ),
              const SizedBox(height: 10),
              Wrap(
                spacing: 6,
                runSpacing: 6,
                children: [
                  _Badge(label: statusLabel, color: AppTheme.accent),
                  if (s.year != null) _Badge(label: '${s.year}'),
                  if (s.kind != null) _Badge(label: s.kind!.toUpperCase()),
                  if (s.effectiveEpisodeCount > 0)
                    _Badge(label: l10n.episodesCount(s.effectiveEpisodeCount)),
                ],
              ),
            ],
          ),
        ),
      ],
    );
  }

  Widget _buildRatingCard(AggregatedRating rating, AppLocalizations l10n) {
    return Container(
      decoration: BoxDecoration(
        color: AppTheme.surface,
        borderRadius: BorderRadius.circular(14),
        border: Border.all(color: AppTheme.border),
      ),
      child: Column(
        children: [
          InkWell(
            borderRadius: BorderRadius.circular(14),
            onTap: () => setState(() => _ratingsExpanded = !_ratingsExpanded),
            child: Padding(
              padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 12),
              child: Row(
                children: [
                  const Icon(
                    Icons.star_rounded,
                    color: AppTheme.warning,
                    size: 26,
                  ),
                  const SizedBox(width: 8),
                  Text(
                    l10n.ratingOutOfFive(rating.formattedAverage),
                    style: const TextStyle(
                      fontSize: 18,
                      fontWeight: FontWeight.w800,
                    ),
                  ),
                  const SizedBox(width: 10),
                  Expanded(
                    child: Text(
                      l10n.ratingBreakdown,
                      style: const TextStyle(
                        color: AppTheme.textSecondary,
                        fontSize: 12.5,
                      ),
                    ),
                  ),
                  Icon(
                    _ratingsExpanded
                        ? Icons.expand_less_rounded
                        : Icons.expand_more_rounded,
                    color: AppTheme.textSecondary,
                  ),
                ],
              ),
            ),
          ),
          if (_ratingsExpanded) ...[
            const Divider(height: 1),
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 10),
              child: Column(
                children: [
                  _RatingRow(
                    source: 'Shikimori',
                    rawScore: rating.shikimoriScore10 != null
                        ? '${rating.shikimoriScore10!.toStringAsFixed(2)} / 10'
                        : '—',
                    normalized: rating.shikimori5 != null
                        ? '${rating.shikimori5!.toStringAsFixed(1)} / 5'
                        : '—',
                  ),
                  const SizedBox(height: 6),
                  _RatingRow(
                    source: 'MyAnimeList (Jikan)',
                    rawScore: rating.malScore10 != null
                        ? '${rating.malScore10!.toStringAsFixed(2)} / 10'
                        : '—',
                    normalized: rating.mal5 != null
                        ? '${rating.mal5!.toStringAsFixed(1)} / 5'
                        : '—',
                  ),
                  const SizedBox(height: 6),
                  _RatingRow(
                    source: 'AniList',
                    rawScore: rating.anilistScore100 != null
                        ? '${rating.anilistScore100} / 100'
                        : '—',
                    normalized: rating.anilist5 != null
                        ? '${rating.anilist5!.toStringAsFixed(1)} / 5'
                        : '—',
                  ),
                ],
              ),
            ),
          ],
        ],
      ),
    );
  }

  Widget _buildActions(
    BuildContext context,
    AnimeDetails details,
    int? lastEpisode,
    ListStatus? currentStatus,
    AppLocalizations l10n,
  ) {
    final targetEpisode =
        widget.initialEpisode ?? ((lastEpisode != null && lastEpisode > 0) ? lastEpisode : null);
    final watchLabel = targetEpisode != null
        ? l10n.continueWatching(targetEpisode)
        : l10n.watch;

    return Row(
      children: [
        Expanded(
          child: FilledButton.icon(
            onPressed: () {
              final ep = targetEpisode ?? 1;
              final pos = widget.initialPositionSeconds;
              final query = StringBuffer('?ep=$ep');
              if (pos != null && pos > 0) query.write('&t=$pos');
              context.push('/player/${details.summary.shikimoriId}$query');
            },
            icon: const Icon(Icons.play_arrow_rounded),
            label: Text(watchLabel),
          ),
        ),
        const SizedBox(width: 10),
        OutlinedButton.icon(
          onPressed: () =>
              _showStatusSheet(context, details, currentStatus, l10n),
          icon: Icon(
            currentStatus == null
                ? Icons.bookmark_add_outlined
                : Icons.bookmark_rounded,
            color: currentStatus == null ? null : AppTheme.primary,
          ),
          label: Text(
            currentStatus == null ? l10n.add : currentStatus.label(l10n),
          ),
        ),
      ],
    );
  }

  Future<void> _showStatusSheet(
    BuildContext context,
    AnimeDetails details,
    ListStatus? current,
    AppLocalizations l10n,
  ) async {
    await showModalBottomSheet<void>(
      context: context,
      builder: (ctx) => SafeArea(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            for (final status in ListStatus.values)
              ListTile(
                title: Text(status.label(l10n)),
                trailing: current == status
                    ? const Icon(Icons.check_rounded, color: AppTheme.primary)
                    : null,
                onTap: () async {
                  await ref
                      .read(libraryControllerProvider.notifier)
                      .setStatus(details.summary, status);
                  if (ctx.mounted) Navigator.pop(ctx);
                  if (context.mounted) {
                    ScaffoldMessenger.of(context).showSnackBar(
                      SnackBar(
                        content: Text(l10n.addedToList(status.label(l10n))),
                      ),
                    );
                  }
                },
              ),
            if (current != null)
              ListTile(
                leading: const Icon(
                  Icons.delete_outline_rounded,
                  color: AppTheme.danger,
                ),
                title: Text(
                  l10n.removeFromList,
                  style: const TextStyle(color: AppTheme.danger),
                ),
                onTap: () async {
                  await ref
                      .read(libraryControllerProvider.notifier)
                      .remove(details.summary.shikimoriId);
                  if (ctx.mounted) Navigator.pop(ctx);
                },
              ),
          ],
        ),
      ),
    );
  }

  Widget _buildOverviewTab(
    AnimeDetails details,
    String locale,
    AppLocalizations l10n,
  ) {
    final description = details.localizedDescription(locale);
    return ListView(
      padding: const EdgeInsets.all(16),
      children: [
        Text(
          l10n.synopsis,
          style: const TextStyle(fontSize: 16, fontWeight: FontWeight.w700),
        ),
        const SizedBox(height: 8),
        Text(
          description ?? l10n.noDescription,
          style: const TextStyle(
            color: AppTheme.textSecondary,
            fontSize: 14,
            height: 1.5,
          ),
        ),
        if (details.genres.isNotEmpty) ...[
          const SizedBox(height: 20),
          Text(
            l10n.genres,
            style: const TextStyle(fontSize: 16, fontWeight: FontWeight.w700),
          ),
          const SizedBox(height: 10),
          Wrap(
            spacing: 8,
            runSpacing: 8,
            children: details.genres
                .map((g) => Chip(label: Text(g.localized(locale))))
                .toList(),
          ),
        ],
      ],
    );
  }

  Widget _buildFranchiseTab(
    BuildContext context,
    AnimeDetails details,
    String locale,
    AppLocalizations l10n,
  ) {
    if (details.franchise.isEmpty) {
      return EmptyStateView(
        icon: Icons.account_tree_outlined,
        title: l10n.franchiseEmpty,
      );
    }
    return ListView.separated(
      padding: const EdgeInsets.all(16),
      itemCount: details.franchise.length,
      separatorBuilder: (_, _) => const SizedBox(height: 10),
      itemBuilder: (context, index) {
        final node = details.franchise[index];
        return Card(
          child: ListTile(
            contentPadding: const EdgeInsets.all(10),
            leading: AnimePoster(
              imageUrl: node.anime.posterUrl,
              width: 48,
              height: 68,
              borderRadius: 8,
            ),
            title: Text(
              node.anime.localizedTitle(locale),
              maxLines: 2,
              overflow: TextOverflow.ellipsis,
              style: const TextStyle(fontWeight: FontWeight.w600, fontSize: 14),
            ),
            subtitle: Text(
              [
                node.localizedRelation(locale),
                if (node.anime.year != null) '${node.anime.year}',
                if (node.anime.kind != null) node.anime.kind!.toUpperCase(),
              ].join(' • '),
              style: const TextStyle(
                color: AppTheme.textSecondary,
                fontSize: 12,
              ),
            ),
            trailing: const Icon(Icons.chevron_right_rounded),
            onTap: () => context.push('/anime/${node.anime.shikimoriId}'),
          ),
        );
      },
    );
  }
}

class _Badge extends StatelessWidget {
  const _Badge({required this.label, this.color});

  final String label;
  final Color? color;

  @override
  Widget build(BuildContext context) {
    final tint = color ?? AppTheme.textSecondary;
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
      decoration: BoxDecoration(
        color: AppTheme.surfaceElevated,
        borderRadius: BorderRadius.circular(8),
        border: Border.all(color: tint.withValues(alpha: 0.35)),
      ),
      child: Text(
        label,
        style: TextStyle(
          fontSize: 11.5,
          fontWeight: FontWeight.w600,
          color: color ?? AppTheme.textPrimary,
        ),
      ),
    );
  }
}

class _RatingRow extends StatelessWidget {
  const _RatingRow({
    required this.source,
    required this.rawScore,
    required this.normalized,
  });

  final String source;
  final String rawScore;
  final String normalized;

  @override
  Widget build(BuildContext context) {
    return Row(
      children: [
        Expanded(
          child: Text(
            source,
            style: const TextStyle(fontSize: 13, color: AppTheme.textSecondary),
          ),
        ),
        Text(
          rawScore,
          style: const TextStyle(fontSize: 12.5, color: AppTheme.textSecondary),
        ),
        const SizedBox(width: 12),
        SizedBox(
          width: 48,
          child: Text(
            normalized,
            textAlign: TextAlign.right,
            style: const TextStyle(
              fontSize: 13,
              fontWeight: FontWeight.w700,
              color: AppTheme.warning,
            ),
          ),
        ),
      ],
    );
  }
}

class _TabHeaderDelegate extends SliverPersistentHeaderDelegate {
  _TabHeaderDelegate(this.tabBar);

  final TabBar tabBar;

  @override
  double get minExtent => tabBar.preferredSize.height;

  @override
  double get maxExtent => tabBar.preferredSize.height;

  @override
  Widget build(
    BuildContext context,
    double shrinkOffset,
    bool overlapsContent,
  ) {
    return Container(
      color: AppTheme.background,
      child: tabBar,
    );
  }

  @override
  bool shouldRebuild(_TabHeaderDelegate oldDelegate) => false;
}
