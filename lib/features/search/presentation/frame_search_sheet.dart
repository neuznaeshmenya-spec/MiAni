import 'dart:typed_data';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:image_picker/image_picker.dart';
import 'package:miani/core/providers.dart';
import 'package:miani/core/theme/app_theme.dart';
import 'package:miani/core/utils/time_formatter.dart';
import 'package:miani/core/widgets/anime_poster.dart';
import 'package:miani/features/library/domain/list_status.dart';
import 'package:miani/features/library/presentation/library_controller.dart';
import 'package:miani/features/search/data/clipboard_image.dart';
import 'package:miani/features/search/domain/trace_match.dart';
import 'package:miani/features/settings/presentation/settings_controller.dart';
import 'package:miani/l10n/app_localizations.dart';

/// Mode 1: Frame search using `trace.moe` API (gallery or Web clipboard paste).
class FrameSearchSheet extends ConsumerStatefulWidget {
  const FrameSearchSheet({super.key});

  @override
  ConsumerState<FrameSearchSheet> createState() => _FrameSearchSheetState();
}

class _FrameSearchSheetState extends ConsumerState<FrameSearchSheet> {
  final ImagePicker _picker = ImagePicker();
  bool _loading = false;
  String? _error;
  List<TraceMatch> _matches = const [];
  Uint8List? _previewBytes;

  Future<void> _pickFromGallery() async {
    final file = await _picker.pickImage(
      source: ImageSource.gallery,
      maxWidth: 1280,
      imageQuality: 85,
    );
    if (file == null) return;
    final bytes = await file.readAsBytes();
    await _runSearch(bytes, filename: file.name);
  }

  Future<void> _pasteClipboard() async {
    final bytes = await readImageFromClipboard();
    if (!mounted) return;
    if (bytes == null || bytes.isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text(AppLocalizations.of(context).noClipboardImage)),
      );
      return;
    }
    await _runSearch(bytes, filename: 'clipboard.png');
  }

  Future<void> _runSearch(Uint8List bytes, {required String filename}) async {
    setState(() {
      _previewBytes = bytes;
      _loading = true;
      _error = null;
      _matches = const [];
    });

    try {
      final rawMatches = await ref
          .read(traceMoeApiProvider)
          .searchByImageBytes(bytes, filename: filename);

      final catalog = ref.read(catalogRepositoryProvider);
      final enriched = await Future.wait(
        rawMatches.map((m) async {
          final summary = await catalog.resolveFromAniListId(m.anilistId);
          return m.copyWith(anime: summary);
        }),
      );

      if (!mounted) return;
      setState(() {
        _matches = enriched;
        _loading = false;
      });
    } catch (_) {
      if (!mounted) return;
      setState(() {
        _error = AppLocalizations.of(context).networkError;
        _loading = false;
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final locale = ref.watch(settingsControllerProvider).localeCode;

    return SizedBox(
      height: MediaQuery.sizeOf(context).height * 0.8,
      child: Padding(
        padding: const EdgeInsets.fromLTRB(16, 4, 16, 16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              l10n.frameSearchTitle,
              style: const TextStyle(fontSize: 17, fontWeight: FontWeight.w700),
            ),
            const SizedBox(height: 12),
            Row(
              children: [
                Expanded(
                  child: FilledButton.icon(
                    onPressed: _loading ? null : _pickFromGallery,
                    icon: const Icon(Icons.photo_library_outlined),
                    label: Text(l10n.pickFromGallery),
                  ),
                ),
                if (supportsClipboardImagePaste) ...[
                  const SizedBox(width: 8),
                  OutlinedButton.icon(
                    onPressed: _loading ? null : _pasteClipboard,
                    icon: const Icon(Icons.content_paste_rounded),
                    label: Text(l10n.pasteFromClipboard),
                  ),
                ],
              ],
            ),
            if (_previewBytes != null) ...[
              const SizedBox(height: 12),
              ClipRRect(
                borderRadius: BorderRadius.circular(12),
                child: Image.memory(
                  _previewBytes!,
                  height: 130,
                  width: double.infinity,
                  fit: BoxFit.cover,
                ),
              ),
            ],
            const SizedBox(height: 12),
            Expanded(
              child: _loading
                  ? Center(
                      child: Column(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          const CircularProgressIndicator(),
                          const SizedBox(height: 10),
                          Text(
                            l10n.searchingFrame,
                            style:
                                const TextStyle(color: AppTheme.textSecondary),
                          ),
                        ],
                      ),
                    )
                  : _error != null
                      ? Center(
                          child: Text(
                            _error!,
                            style: const TextStyle(color: AppTheme.danger),
                          ),
                        )
                      : ListView.separated(
                          itemCount: _matches.length,
                          separatorBuilder: (_, _) =>
                              const SizedBox(height: 10),
                          itemBuilder: (context, index) {
                            final match = _matches[index];
                            final anime = match.anime;
                            final title = anime?.localizedTitle(locale) ??
                                match.filename ??
                                'AniList #${match.anilistId}';

                            return Card(
                              child: Padding(
                                padding: const EdgeInsets.all(10),
                                child: Row(
                                  children: [
                                    AnimePoster(
                                      imageUrl: anime?.posterUrl ??
                                          match.previewImageUrl,
                                      width: 56,
                                      height: 78,
                                      borderRadius: 8,
                                    ),
                                    const SizedBox(width: 12),
                                    Expanded(
                                      child: Column(
                                        crossAxisAlignment:
                                            CrossAxisAlignment.start,
                                        children: [
                                          Text(
                                            title,
                                            maxLines: 2,
                                            overflow: TextOverflow.ellipsis,
                                            style: const TextStyle(
                                              fontSize: 13.5,
                                              fontWeight: FontWeight.w600,
                                            ),
                                          ),
                                          const SizedBox(height: 4),
                                          Text(
                                            l10n.frameMatchSimilarity(
                                              match.similarityPercent,
                                            ),
                                            style: const TextStyle(
                                              color: AppTheme.accent,
                                              fontSize: 12,
                                              fontWeight: FontWeight.w600,
                                            ),
                                          ),
                                          Text(
                                            l10n.frameMatchEpisode(
                                              match.episode ?? '?',
                                              formatSeconds(match.fromSeconds),
                                            ),
                                            style: const TextStyle(
                                              color: AppTheme.textSecondary,
                                              fontSize: 12,
                                            ),
                                          ),
                                          if (anime != null &&
                                              anime.shikimoriId > 0) ...[
                                            const SizedBox(height: 8),
                                            Wrap(
                                              spacing: 8,
                                              children: [
                                                FilledButton.tonal(
                                                  style:
                                                      FilledButton.styleFrom(
                                                    padding: const EdgeInsets
                                                        .symmetric(
                                                      horizontal: 10,
                                                      vertical: 6,
                                                    ),
                                                    minimumSize: Size.zero,
                                                    tapTargetSize:
                                                        MaterialTapTargetSize
                                                            .shrinkWrap,
                                                  ),
                                                  onPressed: () {
                                                    Navigator.pop(context);
                                                    context.push(
                                                      '/anime/${anime.shikimoriId}?ep=${match.episodeNumber}&t=${match.fromSeconds.floor()}',
                                                    );
                                                  },
                                                  child: Text(
                                                    l10n.openCard,
                                                    style: const TextStyle(
                                                      fontSize: 12,
                                                    ),
                                                  ),
                                                ),
                                                OutlinedButton(
                                                  style:
                                                      OutlinedButton.styleFrom(
                                                    padding: const EdgeInsets
                                                        .symmetric(
                                                      horizontal: 10,
                                                      vertical: 6,
                                                    ),
                                                    minimumSize: Size.zero,
                                                    tapTargetSize:
                                                        MaterialTapTargetSize
                                                            .shrinkWrap,
                                                  ),
                                                  onPressed: () async {
                                                    await ref
                                                        .read(
                                                          libraryControllerProvider
                                                              .notifier,
                                                        )
                                                        .setStatus(
                                                          anime,
                                                          ListStatus.planToWatch,
                                                        );
                                                    if (context.mounted) {
                                                      ScaffoldMessenger.of(
                                                        context,
                                                      ).showSnackBar(
                                                        SnackBar(
                                                          content: Text(
                                                            l10n.addedToList(
                                                              ListStatus
                                                                  .planToWatch
                                                                  .label(l10n),
                                                            ),
                                                          ),
                                                        ),
                                                      );
                                                    }
                                                  },
                                                  child: Text(
                                                    l10n.add,
                                                    style: const TextStyle(
                                                      fontSize: 12,
                                                    ),
                                                  ),
                                                ),
                                              ],
                                            ),
                                          ],
                                        ],
                                      ),
                                    ),
                                  ],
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
