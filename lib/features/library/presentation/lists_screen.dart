import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:miani/core/theme/app_theme.dart';
import 'package:miani/core/utils/time_formatter.dart';
import 'package:miani/core/widgets/anime_poster.dart';
import 'package:miani/core/widgets/state_views.dart';
import 'package:miani/features/library/domain/library_entry.dart';
import 'package:miani/features/library/domain/list_status.dart';
import 'package:miani/features/library/presentation/library_controller.dart';
import 'package:miani/features/library/presentation/quick_add_sheet.dart';
import 'package:miani/features/settings/presentation/settings_controller.dart';
import 'package:miani/l10n/app_localizations.dart';

class ListsScreen extends ConsumerStatefulWidget {
  const ListsScreen({super.key});

  @override
  ConsumerState<ListsScreen> createState() => _ListsScreenState();
}

class _ListsScreenState extends ConsumerState<ListsScreen>
    with SingleTickerProviderStateMixin {
  late final TabController _tabController;

  @override
  void initState() {
    super.initState();
    _tabController =
        TabController(length: ListStatus.values.length, vsync: this);
  }

  @override
  void dispose() {
    _tabController.dispose();
    super.dispose();
  }

  ListStatus get _activeStatus => ListStatus.values[_tabController.index];

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final locale = ref.watch(settingsControllerProvider).localeCode;
    final entriesMap = ref.watch(libraryControllerProvider);

    return Scaffold(
      appBar: AppBar(
        title: Text(l10n.navLists),
        bottom: TabBar(
          controller: _tabController,
          isScrollable: true,
          tabAlignment: TabAlignment.start,
          tabs: ListStatus.values.map((status) {
            final count =
                entriesMap.values.where((e) => e.status == status).length;
            return Tab(text: '${status.label(l10n)} ($count)');
          }).toList(),
        ),
      ),
      floatingActionButton: FloatingActionButton(
        backgroundColor: AppTheme.primary,
        foregroundColor: Colors.white,
        tooltip: l10n.quickAddTitle,
        onPressed: () {
          showModalBottomSheet<void>(
            context: context,
            isScrollControlled: true,
            builder: (_) => QuickAddSheet(targetStatus: _activeStatus),
          );
        },
        child: const Icon(Icons.add_rounded),
      ),
      body: TabBarView(
        controller: _tabController,
        children: ListStatus.values.map((status) {
          final items = entriesMap.values
              .where((e) => e.status == status)
              .toList()
            ..sort((a, b) => b.updatedAt.compareTo(a.updatedAt));

          if (items.isEmpty) {
            return EmptyStateView(
              icon: Icons.bookmarks_outlined,
              title: l10n.emptyListTitle,
              subtitle: l10n.emptyListSubtitle,
            );
          }

          return ListView.separated(
            padding: const EdgeInsets.fromLTRB(16, 12, 16, 88),
            itemCount: items.length,
            separatorBuilder: (_, _) => const SizedBox(height: 10),
            itemBuilder: (context, index) {
              final entry = items[index];
              return _LibraryEntryTile(
                entry: entry,
                localeCode: locale,
                l10n: l10n,
              );
            },
          );
        }).toList(),
      ),
    );
  }
}

class _LibraryEntryTile extends ConsumerWidget {
  const _LibraryEntryTile({
    required this.entry,
    required this.localeCode,
    required this.l10n,
  });

  final LibraryEntry entry;
  final String localeCode;
  final AppLocalizations l10n;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final progressParts = <String>[
      if (entry.lastEpisode > 0)
        l10n.lastWatchedInfo(
          entry.lastEpisode,
          formatSeconds(entry.positionSeconds),
        ),
      if (entry.translationTitle != null &&
          entry.translationTitle!.trim().isNotEmpty)
        entry.translationTitle!,
    ];

    return Card(
      child: InkWell(
        borderRadius: BorderRadius.circular(14),
        onTap: () => context.push('/anime/${entry.shikimoriId}'),
        child: Padding(
          padding: const EdgeInsets.all(10),
          child: Row(
            children: [
              AnimePoster(
                imageUrl: entry.anime.posterUrl,
                width: 56,
                height: 80,
                borderRadius: 10,
              ),
              const SizedBox(width: 12),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      entry.anime.localizedTitle(localeCode),
                      maxLines: 2,
                      overflow: TextOverflow.ellipsis,
                      style: const TextStyle(
                        fontSize: 14.5,
                        fontWeight: FontWeight.w600,
                      ),
                    ),
                    if (progressParts.isNotEmpty) ...[
                      const SizedBox(height: 6),
                      Text(
                        progressParts.join(' • '),
                        maxLines: 2,
                        overflow: TextOverflow.ellipsis,
                        style: const TextStyle(
                          fontSize: 12,
                          color: AppTheme.accent,
                        ),
                      ),
                    ],
                  ],
                ),
              ),
              if (entry.lastEpisode > 0)
                IconButton(
                  tooltip: l10n.watch,
                  icon: const Icon(
                    Icons.play_circle_fill_rounded,
                    color: AppTheme.primary,
                    size: 30,
                  ),
                  onPressed: () => context.push(
                    '/player/${entry.shikimoriId}?ep=${entry.lastEpisode}&t=${entry.positionSeconds}',
                  ),
                ),
              PopupMenuButton<String>(
                icon: const Icon(
                  Icons.more_vert_rounded,
                  color: AppTheme.textSecondary,
                ),
                onSelected: (value) async {
                  if (value == '_remove') {
                    await ref
                        .read(libraryControllerProvider.notifier)
                        .remove(entry.shikimoriId);
                  } else {
                    await ref
                        .read(libraryControllerProvider.notifier)
                        .setStatus(entry.anime, ListStatus.fromKey(value));
                  }
                },
                itemBuilder: (_) => [
                  for (final s in ListStatus.values)
                    PopupMenuItem(
                      value: s.key,
                      child: Text(s.label(l10n)),
                    ),
                  const PopupMenuDivider(),
                  PopupMenuItem(
                    value: '_remove',
                    child: Text(
                      l10n.removeFromList,
                      style: const TextStyle(color: AppTheme.danger),
                    ),
                  ),
                ],
              ),
            ],
          ),
        ),
      ),
    );
  }
}
