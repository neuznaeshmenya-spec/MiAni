import 'dart:async';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:miani/core/providers.dart';
import 'package:miani/core/theme/app_theme.dart';
import 'package:miani/core/widgets/anime_poster.dart';
import 'package:miani/core/widgets/state_views.dart';
import 'package:miani/features/catalog/domain/anime_summary.dart';
import 'package:miani/features/search/presentation/frame_search_sheet.dart';
import 'package:miani/features/settings/presentation/settings_controller.dart';
import 'package:miani/l10n/app_localizations.dart';

class SearchScreen extends ConsumerStatefulWidget {
  const SearchScreen({super.key});

  @override
  ConsumerState<SearchScreen> createState() => _SearchScreenState();
}

class _SearchScreenState extends ConsumerState<SearchScreen> {
  final TextEditingController _controller = TextEditingController();
  Timer? _debounce;
  List<AnimeSummary> _results = const [];
  bool _loading = false;
  String? _error;

  @override
  void dispose() {
    _debounce?.cancel();
    _controller.dispose();
    super.dispose();
  }

  void _onChanged(String value) {
    _debounce?.cancel();
    final trimmed = value.trim();
    if (trimmed.isEmpty) {
      setState(() {
        _results = const [];
        _loading = false;
        _error = null;
      });
      return;
    }

    _debounce = Timer(const Duration(milliseconds: 350), () async {
      setState(() {
        _loading = true;
        _error = null;
      });
      try {
        final items =
            await ref.read(catalogRepositoryProvider).search(trimmed, limit: 25);
        if (!mounted) return;
        setState(() {
          _results = items;
          _loading = false;
        });
      } catch (_) {
        if (!mounted) return;
        setState(() {
          _error = AppLocalizations.of(context).networkError;
          _loading = false;
        });
      }
    });
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final locale = ref.watch(settingsControllerProvider).localeCode;

    return Scaffold(
      appBar: AppBar(title: Text(l10n.navSearch)),
      body: Column(
        children: [
          Padding(
            padding: const EdgeInsets.fromLTRB(16, 4, 16, 12),
            child: TextField(
              controller: _controller,
              onChanged: _onChanged,
              textInputAction: TextInputAction.search,
              decoration: InputDecoration(
                hintText: l10n.searchHint,
                prefixIcon: const Icon(Icons.search_rounded),
                suffixIcon: _controller.text.isEmpty
                    ? null
                    : IconButton(
                        icon: const Icon(Icons.clear_rounded),
                        onPressed: () {
                          _controller.clear();
                          _onChanged('');
                        },
                      ),
              ),
            ),
          ),
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: 16),
            child: Row(
              children: [
                Expanded(
                  child: _ModeActionCard(
                    icon: Icons.image_search_rounded,
                    color: AppTheme.primary,
                    title: l10n.searchByFrame,
                    subtitle: l10n.searchByFrameDesc,
                    onTap: () => showModalBottomSheet<void>(
                      context: context,
                      isScrollControlled: true,
                      builder: (_) => const FrameSearchSheet(),
                    ),
                  ),
                ),
                const SizedBox(width: 10),
                Expanded(
                  child: _ModeActionCard(
                    icon: Icons.document_scanner_rounded,
                    color: AppTheme.accent,
                    title: l10n.searchByOcr,
                    subtitle: l10n.searchByOcrDesc,
                    onTap: () => context.push('/ocr-import'),
                  ),
                ),
              ],
            ),
          ),
          const SizedBox(height: 12),
          Expanded(
            child: _loading
                ? const Center(child: CircularProgressIndicator())
                : _error != null
                    ? ErrorStateView(
                        message: _error!,
                        retryLabel: l10n.retry,
                        onRetry: () => _onChanged(_controller.text),
                      )
                    : _controller.text.trim().isEmpty
                        ? EmptyStateView(
                            icon: Icons.saved_search_rounded,
                            title: l10n.searchHint,
                          )
                        : _results.isEmpty
                            ? EmptyStateView(
                                icon: Icons.search_off_rounded,
                                title: l10n.nothingFound,
                              )
                            : ListView.separated(
                                padding: const EdgeInsets.fromLTRB(
                                  16,
                                  4,
                                  16,
                                  24,
                                ),
                                itemCount: _results.length,
                                separatorBuilder: (_, _) =>
                                    const SizedBox(height: 10),
                                itemBuilder: (context, index) {
                                  final anime = _results[index];
                                  return Card(
                                    child: ListTile(
                                      contentPadding: const EdgeInsets.all(10),
                                      leading: AnimePoster(
                                        imageUrl: anime.posterUrl,
                                        width: 50,
                                        height: 70,
                                        borderRadius: 8,
                                      ),
                                      title: Text(
                                        anime.localizedTitle(locale),
                                        maxLines: 2,
                                        overflow: TextOverflow.ellipsis,
                                        style: const TextStyle(
                                          fontWeight: FontWeight.w600,
                                          fontSize: 14,
                                        ),
                                      ),
                                      subtitle: Text(
                                        [
                                          if (anime.year != null)
                                            '${anime.year}',
                                          if (anime.kind != null)
                                            anime.kind!.toUpperCase(),
                                          if (anime.scoreOutOfFive != null)
                                            '★ ${anime.scoreOutOfFive!.toStringAsFixed(1)}',
                                        ].join(' • '),
                                        style: const TextStyle(
                                          color: AppTheme.textSecondary,
                                          fontSize: 12,
                                        ),
                                      ),
                                      trailing:
                                          const Icon(Icons.chevron_right_rounded),
                                      onTap: () => context
                                          .push('/anime/${anime.shikimoriId}'),
                                    ),
                                  );
                                },
                              ),
          ),
        ],
      ),
    );
  }
}

class _ModeActionCard extends StatelessWidget {
  const _ModeActionCard({
    required this.icon,
    required this.color,
    required this.title,
    required this.subtitle,
    required this.onTap,
  });

  final IconData icon;
  final Color color;
  final String title;
  final String subtitle;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return InkWell(
      borderRadius: BorderRadius.circular(14),
      onTap: onTap,
      child: Ink(
        padding: const EdgeInsets.all(12),
        decoration: BoxDecoration(
          color: AppTheme.surface,
          borderRadius: BorderRadius.circular(14),
          border: Border.all(color: color.withValues(alpha: 0.35)),
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Icon(icon, color: color, size: 24),
            const SizedBox(height: 8),
            Text(
              title,
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
              style: const TextStyle(fontSize: 13.5, fontWeight: FontWeight.w700),
            ),
            const SizedBox(height: 2),
            Text(
              subtitle,
              maxLines: 2,
              overflow: TextOverflow.ellipsis,
              style: const TextStyle(
                fontSize: 11,
                color: AppTheme.textSecondary,
                height: 1.25,
              ),
            ),
          ],
        ),
      ),
    );
  }
}
