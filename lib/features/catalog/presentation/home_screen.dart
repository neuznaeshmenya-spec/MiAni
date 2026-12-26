import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:miani/core/theme/app_theme.dart';
import 'package:miani/core/widgets/anime_poster.dart';
import 'package:miani/core/widgets/state_views.dart';
import 'package:miani/features/catalog/domain/anime_summary.dart';
import 'package:miani/features/catalog/presentation/catalog_providers.dart';
import 'package:miani/features/library/presentation/library_controller.dart';
import 'package:miani/features/settings/presentation/settings_controller.dart';
import 'package:miani/l10n/app_localizations.dart';

class HomeScreen extends ConsumerWidget {
  const HomeScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = AppLocalizations.of(context);
    final locale = ref.watch(settingsControllerProvider).localeCode;
    final ongoingsAsync = ref.watch(ongoingsProvider);
    final popularAsync = ref.watch(popularProvider);
    final library = ref.watch(libraryControllerProvider);

    return Scaffold(
      appBar: AppBar(
        title: Row(
          children: [
            Container(
              width: 28,
              height: 28,
              decoration: BoxDecoration(
                color: AppTheme.primary,
                borderRadius: BorderRadius.circular(8),
              ),
              alignment: Alignment.center,
              child: const Text(
                'M',
                style: TextStyle(
                  color: Colors.white,
                  fontWeight: FontWeight.w800,
                  fontSize: 16,
                ),
              ),
            ),
            const SizedBox(width: 10),
            Text(l10n.appTitle),
          ],
        ),
      ),
      body: RefreshIndicator(
        onRefresh: () async {
          ref.invalidate(ongoingsProvider);
          ref.invalidate(popularProvider);
          await Future.wait([
            ref.read(ongoingsProvider.future),
            ref.read(popularProvider.future),
          ]);
        },
        child: CustomScrollView(
          slivers: [
            SliverToBoxAdapter(
              child: Padding(
                padding: const EdgeInsets.fromLTRB(16, 12, 16, 10),
                child: Text(
                  l10n.ongoingsTitle,
                  style: const TextStyle(
                    fontSize: 18,
                    fontWeight: FontWeight.w700,
                  ),
                ),
              ),
            ),
            SliverToBoxAdapter(
              child: SizedBox(
                height: 224,
                child: ongoingsAsync.when(
                  loading: () =>
                      const Center(child: CircularProgressIndicator()),
                  error: (_, _) => ErrorStateView(
                    message: l10n.networkError,
                    retryLabel: l10n.retry,
                    onRetry: () => ref.invalidate(ongoingsProvider),
                  ),
                  data: (items) => ListView.separated(
                    padding: const EdgeInsets.symmetric(horizontal: 16),
                    scrollDirection: Axis.horizontal,
                    itemCount: items.length,
                    separatorBuilder: (_, _) => const SizedBox(width: 12),
                    itemBuilder: (context, index) {
                      final anime = items[index];
                      return SizedBox(
                        width: 126,
                        child: _AnimeGridCard(
                          anime: anime,
                          localeCode: locale,
                          inLibrary: library.containsKey(anime.shikimoriId),
                          onTap: () => context.push('/anime/${anime.shikimoriId}'),
                        ),
                      );
                    },
                  ),
                ),
              ),
            ),
            SliverToBoxAdapter(
              child: Padding(
                padding: const EdgeInsets.fromLTRB(16, 20, 16, 12),
                child: Text(
                  l10n.popularTitle,
                  style: const TextStyle(
                    fontSize: 18,
                    fontWeight: FontWeight.w700,
                  ),
                ),
              ),
            ),
            popularAsync.when(
              loading: () => const SliverToBoxAdapter(
                child: Padding(
                  padding: EdgeInsets.all(32),
                  child: Center(child: CircularProgressIndicator()),
                ),
              ),
              error: (_, _) => SliverToBoxAdapter(
                child: ErrorStateView(
                  message: l10n.networkError,
                  retryLabel: l10n.retry,
                  onRetry: () => ref.invalidate(popularProvider),
                ),
              ),
              data: (items) => SliverPadding(
                padding: const EdgeInsets.fromLTRB(16, 0, 16, 24),
                sliver: SliverGrid(
                  gridDelegate: const SliverGridDelegateWithMaxCrossAxisExtent(
                    maxCrossAxisExtent: 156,
                    mainAxisSpacing: 14,
                    crossAxisSpacing: 12,
                    childAspectRatio: 0.59,
                  ),
                  delegate: SliverChildBuilderDelegate(
                    (context, index) {
                      final anime = items[index];
                      return _AnimeGridCard(
                        anime: anime,
                        localeCode: locale,
                        inLibrary: library.containsKey(anime.shikimoriId),
                        onTap: () => context.push('/anime/${anime.shikimoriId}'),
                      );
                    },
                    childCount: items.length,
                  ),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _AnimeGridCard extends StatelessWidget {
  const _AnimeGridCard({
    required this.anime,
    required this.localeCode,
    required this.inLibrary,
    required this.onTap,
  });

  final AnimeSummary anime;
  final String localeCode;
  final bool inLibrary;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final score5 = anime.scoreOutOfFive;
    return InkWell(
      onTap: onTap,
      borderRadius: BorderRadius.circular(12),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Expanded(
            child: Stack(
              fit: StackFit.expand,
              children: [
                AnimePoster(imageUrl: anime.posterUrl, borderRadius: 12),
                if (score5 != null)
                  Positioned(
                    top: 6,
                    left: 6,
                    child: Container(
                      padding: const EdgeInsets.symmetric(
                        horizontal: 6,
                        vertical: 3,
                      ),
                      decoration: BoxDecoration(
                        color: Colors.black.withValues(alpha: 0.72),
                        borderRadius: BorderRadius.circular(8),
                      ),
                      child: Row(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          const Icon(
                            Icons.star_rounded,
                            size: 13,
                            color: AppTheme.warning,
                          ),
                          const SizedBox(width: 2),
                          Text(
                            score5.toStringAsFixed(1),
                            style: const TextStyle(
                              fontSize: 11,
                              fontWeight: FontWeight.w700,
                              color: Colors.white,
                            ),
                          ),
                        ],
                      ),
                    ),
                  ),
                if (inLibrary)
                  Positioned(
                    top: 6,
                    right: 6,
                    child: Container(
                      padding: const EdgeInsets.all(4),
                      decoration: BoxDecoration(
                        color: AppTheme.primary,
                        borderRadius: BorderRadius.circular(8),
                      ),
                      child: const Icon(
                        Icons.bookmark_rounded,
                        size: 13,
                        color: Colors.white,
                      ),
                    ),
                  ),
              ],
            ),
          ),
          const SizedBox(height: 6),
          Text(
            anime.localizedTitle(localeCode),
            maxLines: 2,
            overflow: TextOverflow.ellipsis,
            style: const TextStyle(
              fontSize: 12.5,
              fontWeight: FontWeight.w600,
              height: 1.2,
            ),
          ),
        ],
      ),
    );
  }
}
