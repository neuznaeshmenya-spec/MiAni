import 'dart:async';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:miani/core/providers.dart';
import 'package:miani/core/theme/app_theme.dart';
import 'package:miani/core/widgets/anime_poster.dart';
import 'package:miani/features/catalog/domain/anime_summary.dart';
import 'package:miani/features/library/domain/list_status.dart';
import 'package:miani/features/library/presentation/library_controller.dart';
import 'package:miani/features/settings/presentation/settings_controller.dart';
import 'package:miani/l10n/app_localizations.dart';

/// Instant search bottom sheet for one-tap adding inside "My Lists" tabs.
class QuickAddSheet extends ConsumerStatefulWidget {
  const QuickAddSheet({super.key, required this.targetStatus});

  final ListStatus targetStatus;

  @override
  ConsumerState<QuickAddSheet> createState() => _QuickAddSheetState();
}

class _QuickAddSheetState extends ConsumerState<QuickAddSheet> {
  final TextEditingController _controller = TextEditingController();
  Timer? _debounce;
  List<AnimeSummary> _results = const [];
  bool _loading = false;

  @override
  void dispose() {
    _debounce?.cancel();
    _controller.dispose();
    super.dispose();
  }

  void _onQueryChanged(String value) {
    _debounce?.cancel();
    final trimmed = value.trim();
    if (trimmed.length < 2) {
      setState(() {
        _results = const [];
        _loading = false;
      });
      return;
    }
    _debounce = Timer(const Duration(milliseconds: 350), () async {
      setState(() => _loading = true);
      try {
        final items =
            await ref.read(catalogRepositoryProvider).search(trimmed, limit: 15);
        if (!mounted) return;
        setState(() {
          _results = items;
          _loading = false;
        });
      } catch (_) {
        if (!mounted) return;
        setState(() => _loading = false);
      }
    });
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final locale = ref.watch(settingsControllerProvider).localeCode;
    final library = ref.watch(libraryControllerProvider);
    final bottomInset = MediaQuery.viewInsetsOf(context).bottom;

    return Padding(
      padding: EdgeInsets.fromLTRB(16, 4, 16, 16 + bottomInset),
      child: SizedBox(
        height: MediaQuery.sizeOf(context).height * 0.72,
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              '${l10n.quickAddTitle} • ${widget.targetStatus.label(l10n)}',
              style: const TextStyle(fontSize: 17, fontWeight: FontWeight.w700),
            ),
            const SizedBox(height: 12),
            TextField(
              controller: _controller,
              autofocus: true,
              onChanged: _onQueryChanged,
              decoration: InputDecoration(
                hintText: l10n.quickAddHint,
                prefixIcon: const Icon(Icons.search_rounded),
                suffixIcon: _controller.text.isEmpty
                    ? null
                    : IconButton(
                        icon: const Icon(Icons.clear_rounded),
                        onPressed: () {
                          _controller.clear();
                          _onQueryChanged('');
                        },
                      ),
              ),
            ),
            const SizedBox(height: 12),
            Expanded(
              child: _loading
                  ? const Center(child: CircularProgressIndicator())
                  : _results.isEmpty
                      ? Center(
                          child: Text(
                            _controller.text.trim().length < 2
                                ? l10n.quickAddHint
                                : l10n.nothingFound,
                            style:
                                const TextStyle(color: AppTheme.textSecondary),
                          ),
                        )
                      : ListView.separated(
                          itemCount: _results.length,
                          separatorBuilder: (_, _) => const SizedBox(height: 8),
                          itemBuilder: (context, index) {
                            final anime = _results[index];
                            final existing = library[anime.shikimoriId];
                            final isInTarget =
                                existing?.status == widget.targetStatus;

                            return Card(
                              child: ListTile(
                                contentPadding: const EdgeInsets.symmetric(
                                  horizontal: 10,
                                  vertical: 4,
                                ),
                                leading: AnimePoster(
                                  imageUrl: anime.posterUrl,
                                  width: 42,
                                  height: 58,
                                  borderRadius: 8,
                                ),
                                title: Text(
                                  anime.localizedTitle(locale),
                                  maxLines: 2,
                                  overflow: TextOverflow.ellipsis,
                                  style: const TextStyle(
                                    fontSize: 13.5,
                                    fontWeight: FontWeight.w600,
                                  ),
                                ),
                                subtitle: anime.year != null
                                    ? Text(
                                        '${anime.year}',
                                        style: const TextStyle(
                                          color: AppTheme.textSecondary,
                                          fontSize: 12,
                                        ),
                                      )
                                    : null,
                                trailing: isInTarget
                                    ? const Icon(
                                        Icons.check_circle_rounded,
                                        color: AppTheme.accent,
                                      )
                                    : IconButton.filledTonal(
                                        onPressed: () async {
                                          await ref
                                              .read(libraryControllerProvider
                                                  .notifier)
                                              .setStatus(
                                                anime,
                                                widget.targetStatus,
                                              );
                                          if (context.mounted) {
                                            ScaffoldMessenger.of(context)
                                                .showSnackBar(
                                              SnackBar(
                                                duration: const Duration(
                                                  milliseconds: 1200,
                                                ),
                                                content: Text(
                                                  l10n.addedToList(
                                                    widget.targetStatus
                                                        .label(l10n),
                                                  ),
                                                ),
                                              ),
                                            );
                                          }
                                        },
                                        icon: const Icon(Icons.add_rounded),
                                      ),
                              ),
                            );
                          },
                        ),
            ),
          ],
        ),
      ),
    );
  }
}
