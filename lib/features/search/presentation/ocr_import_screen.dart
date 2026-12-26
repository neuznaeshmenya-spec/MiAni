import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:image_picker/image_picker.dart';
import 'package:miani/core/providers.dart';
import 'package:miani/core/theme/app_theme.dart';
import 'package:miani/core/utils/text_cleaner.dart';
import 'package:miani/core/widgets/anime_poster.dart';
import 'package:miani/features/library/domain/library_entry.dart';
import 'package:miani/features/library/domain/list_status.dart';
import 'package:miani/features/library/presentation/library_controller.dart';
import 'package:miani/features/search/domain/ocr_batch_item.dart';
import 'package:miani/features/settings/presentation/settings_controller.dart';
import 'package:miani/l10n/app_localizations.dart';

/// Mode 2: Bulk import from Anixart/jut.su list screenshot via OCR (rus+eng).
class OcrImportScreen extends ConsumerStatefulWidget {
  const OcrImportScreen({super.key});

  @override
  ConsumerState<OcrImportScreen> createState() => _OcrImportScreenState();
}

class _OcrImportScreenState extends ConsumerState<OcrImportScreen> {
  final ImagePicker _picker = ImagePicker();
  final TextEditingController _manualLineController = TextEditingController();

  bool _recognizing = false;
  bool _batchSearching = false;
  bool _showResults = false;
  int _progressCurrent = 0;
  int _progressTotal = 0;

  List<String> _draftLines = [];
  List<OcrBatchItem> _batchItems = [];
  ListStatus _defaultTargetStatus = ListStatus.completed;

  @override
  void dispose() {
    _manualLineController.dispose();
    super.dispose();
  }

  Future<void> _pickScreenshot() async {
    final file = await _picker.pickImage(source: ImageSource.gallery);
    if (file == null) return;
    final bytes = await file.readAsBytes();

    setState(() {
      _recognizing = true;
      _showResults = false;
    });

    try {
      final rawText = await ref.read(ocrServiceProvider).recognize(
            filePath: file.path,
            bytes: bytes,
            language: 'rus+eng',
          );
      final cleaned = OcrTextCleaner.extractTitles(rawText);
      if (!mounted) return;
      setState(() {
        _draftLines = [..._draftLines, ...cleaned];
        _dedupeDraftLines();
        _recognizing = false;
      });
    } catch (e) {
      if (!mounted) return;
      setState(() => _recognizing = false);
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text('OCR error: $e')),
      );
    }
  }

  Future<void> _showPasteTextDialog() async {
    final controller = TextEditingController();
    final l10n = AppLocalizations.of(context);
    final raw = await showDialog<String>(
      context: context,
      builder: (ctx) => AlertDialog(
        title: Text(l10n.ocrPasteText),
        content: TextField(
          controller: controller,
          maxLines: 8,
          decoration: InputDecoration(hintText: l10n.ocrAddLineHint),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(ctx),
            child: Text(l10n.cancel),
          ),
          FilledButton(
            onPressed: () => Navigator.pop(ctx, controller.text),
            child: Text(l10n.add),
          ),
        ],
      ),
    );
    controller.dispose();
    if (raw == null || raw.trim().isEmpty) return;
    setState(() {
      _draftLines.addAll(OcrTextCleaner.extractTitles(raw));
      _dedupeDraftLines();
      _showResults = false;
    });
  }

  void _dedupeDraftLines() {
    final seen = <String>{};
    _draftLines = _draftLines
        .where((line) => seen.add(line.trim().toLowerCase()))
        .toList();
  }

  void _addManualLine() {
    final value = _manualLineController.text.trim();
    if (value.isEmpty) return;
    setState(() {
      _draftLines.add(value);
      _dedupeDraftLines();
      _manualLineController.clear();
    });
  }

  void _cleanNoiseAgain() {
    setState(() {
      _draftLines = OcrTextCleaner.extractTitles(_draftLines.join('\n'));
    });
  }

  Future<void> _runBatchSearch() async {
    if (_draftLines.isEmpty) return;
    final catalog = ref.read(catalogRepositoryProvider);

    setState(() {
      _batchSearching = true;
      _showResults = true;
      _progressCurrent = 0;
      _progressTotal = _draftLines.length;
      _batchItems = _draftLines
          .map(
            (q) => OcrBatchItem(
              query: q,
              targetStatus: _defaultTargetStatus,
              isSearching: true,
            ),
          )
          .toList();
    });

    for (var i = 0; i < _draftLines.length; i++) {
      final query = _draftLines[i];
      try {
        final matches = await catalog.search(query, limit: 5);
        if (!mounted) return;
        setState(() {
          _batchItems[i] = _batchItems[i].copyWith(
            matches: matches,
            selectedAnime: matches.isNotEmpty ? matches.first : null,
            selected: matches.isNotEmpty,
            isSearching: false,
            searched: true,
          );
          _progressCurrent = i + 1;
        });
      } catch (_) {
        if (!mounted) return;
        setState(() {
          _batchItems[i] = _batchItems[i].copyWith(
            isSearching: false,
            searched: true,
          );
          _progressCurrent = i + 1;
        });
      }
      // Small delay to stay friendly with Shikimori public rate limits.
      await Future<void>.delayed(const Duration(milliseconds: 220));
    }

    if (mounted) {
      setState(() => _batchSearching = false);
    }
  }

  Future<void> _applySelected() async {
    final l10n = AppLocalizations.of(context);
    final now = DateTime.now().toUtc();
    final entries = <LibraryEntry>[];
    for (final item in _batchItems) {
      if (!item.selected || item.selectedAnime == null) continue;
      entries.add(
        LibraryEntry(
          anime: item.selectedAnime!,
          status: item.targetStatus,
          updatedAt: now,
        ),
      );
    }
    if (entries.isEmpty) return;
    final count =
        await ref.read(libraryControllerProvider.notifier).importEntries(entries);
    if (!mounted) return;
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(content: Text(l10n.ocrAddedBatch(count))),
    );
    Navigator.pop(context);
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final locale = ref.watch(settingsControllerProvider).localeCode;
    final selectedCount =
        _batchItems.where((i) => i.selected && i.selectedAnime != null).length;

    return Scaffold(
      appBar: AppBar(
        title: Text(l10n.ocrScreenTitle),
        actions: [
          if (!_showResults && _draftLines.isNotEmpty)
            TextButton(
              onPressed: _cleanNoiseAgain,
              child: Text(l10n.ocrClearNoise),
            ),
        ],
      ),
      body: Column(
        children: [
          Padding(
            padding: const EdgeInsets.fromLTRB(16, 8, 16, 10),
            child: Row(
              children: [
                Expanded(
                  child: FilledButton.icon(
                    onPressed:
                        (_recognizing || _batchSearching) ? null : _pickScreenshot,
                    icon: const Icon(Icons.add_photo_alternate_outlined),
                    label: Text(l10n.ocrPickScreenshot),
                  ),
                ),
                const SizedBox(width: 8),
                OutlinedButton(
                  onPressed: (_recognizing || _batchSearching)
                      ? null
                      : _showPasteTextDialog,
                  child: const Icon(Icons.notes_rounded),
                ),
              ],
            ),
          ),
          if (_recognizing)
            Padding(
              padding: const EdgeInsets.all(24),
              child: Column(
                children: [
                  const CircularProgressIndicator(),
                  const SizedBox(height: 12),
                  Text(
                    l10n.ocrRecognizing,
                    style: const TextStyle(color: AppTheme.textSecondary),
                  ),
                ],
              ),
            )
          else if (!_showResults)
            Expanded(child: _buildDraftEditor(l10n))
          else
            Expanded(child: _buildBatchResults(l10n, locale)),
          if (!_recognizing && !_showResults && _draftLines.isNotEmpty)
            SafeArea(
              top: false,
              child: Padding(
                padding: const EdgeInsets.all(16),
                child: SizedBox(
                  width: double.infinity,
                  child: FilledButton.icon(
                    onPressed: _runBatchSearch,
                    icon: const Icon(Icons.manage_search_rounded),
                    label: Text('${l10n.ocrFindAll} (${_draftLines.length})'),
                  ),
                ),
              ),
            ),
          if (_showResults && !_batchSearching && selectedCount > 0)
            SafeArea(
              top: false,
              child: Padding(
                padding: const EdgeInsets.all(16),
                child: SizedBox(
                  width: double.infinity,
                  child: FilledButton.icon(
                    onPressed: _applySelected,
                    icon: const Icon(Icons.check_rounded),
                    label: Text(l10n.ocrApplySelected(selectedCount)),
                  ),
                ),
              ),
            ),
        ],
      ),
    );
  }

  Widget _buildDraftEditor(AppLocalizations l10n) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Padding(
          padding: const EdgeInsets.symmetric(horizontal: 16),
          child: Row(
            children: [
              Expanded(
                child: TextField(
                  controller: _manualLineController,
                  onSubmitted: (_) => _addManualLine(),
                  decoration: InputDecoration(
                    hintText: l10n.ocrAddLineHint,
                    isDense: true,
                  ),
                ),
              ),
              const SizedBox(width: 8),
              IconButton.filledTonal(
                onPressed: _addManualLine,
                icon: const Icon(Icons.add_rounded),
              ),
            ],
          ),
        ),
        Padding(
          padding: const EdgeInsets.fromLTRB(16, 10, 16, 4),
          child: Row(
            children: [
              Expanded(
                child: Text(
                  l10n.ocrPreviewHint,
                  style: const TextStyle(
                    fontSize: 12,
                    color: AppTheme.textSecondary,
                  ),
                ),
              ),
              DropdownButton<ListStatus>(
                value: _defaultTargetStatus,
                underline: const SizedBox.shrink(),
                items: ListStatus.values
                    .map(
                      (s) => DropdownMenuItem(
                        value: s,
                        child: Text(
                          s.label(l10n),
                          style: const TextStyle(fontSize: 12.5),
                        ),
                      ),
                    )
                    .toList(),
                onChanged: (value) {
                  if (value != null) {
                    setState(() => _defaultTargetStatus = value);
                  }
                },
              ),
            ],
          ),
        ),
        Expanded(
          child: _draftLines.isEmpty
              ? Center(
                  child: Text(
                    l10n.ocrPreviewHint,
                    textAlign: TextAlign.center,
                    style: const TextStyle(color: AppTheme.textSecondary),
                  ),
                )
              : ListView.separated(
                  padding: const EdgeInsets.fromLTRB(16, 8, 16, 12),
                  itemCount: _draftLines.length,
                  separatorBuilder: (_, _) => const SizedBox(height: 8),
                  itemBuilder: (context, index) {
                    return Card(
                      child: ListTile(
                        dense: true,
                        title: Text(_draftLines[index]),
                        trailing: IconButton(
                          icon: const Icon(
                            Icons.close_rounded,
                            color: AppTheme.textSecondary,
                          ),
                          onPressed: () {
                            setState(() => _draftLines.removeAt(index));
                          },
                        ),
                      ),
                    );
                  },
                ),
        ),
      ],
    );
  }

  Widget _buildBatchResults(AppLocalizations l10n, String locale) {
    return Column(
      children: [
        if (_batchSearching)
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 6),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  l10n.ocrSearchingProgress(_progressCurrent, _progressTotal),
                  style: const TextStyle(
                    fontSize: 12.5,
                    color: AppTheme.textSecondary,
                  ),
                ),
                const SizedBox(height: 6),
                LinearProgressIndicator(
                  value: _progressTotal == 0
                      ? null
                      : _progressCurrent / _progressTotal,
                ),
              ],
            ),
          ),
        Expanded(
          child: ListView.separated(
            padding: const EdgeInsets.fromLTRB(16, 8, 16, 16),
            itemCount: _batchItems.length,
            separatorBuilder: (_, _) => const SizedBox(height: 10),
            itemBuilder: (context, index) {
              final item = _batchItems[index];
              final anime = item.selectedAnime;
              return Card(
                child: Padding(
                  padding: const EdgeInsets.all(10),
                  child: Row(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Checkbox(
                        value: item.selected && anime != null,
                        onChanged: anime == null
                            ? null
                            : (val) => setState(() {
                                  _batchItems[index] =
                                      item.copyWith(selected: val ?? false);
                                }),
                      ),
                      AnimePoster(
                        imageUrl: anime?.posterUrl,
                        width: 44,
                        height: 62,
                        borderRadius: 8,
                      ),
                      const SizedBox(width: 10),
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(
                              item.isSearching
                                  ? item.query
                                  : (anime?.localizedTitle(locale) ??
                                      '${item.query} — ${l10n.ocrNoMatches}'),
                              maxLines: 2,
                              overflow: TextOverflow.ellipsis,
                              style: const TextStyle(
                                fontSize: 13.5,
                                fontWeight: FontWeight.w600,
                              ),
                            ),
                            const SizedBox(height: 2),
                            Text(
                              item.query,
                              maxLines: 1,
                              overflow: TextOverflow.ellipsis,
                              style: const TextStyle(
                                fontSize: 11.5,
                                color: AppTheme.textSecondary,
                              ),
                            ),
                            if (anime != null) ...[
                              const SizedBox(height: 6),
                              DropdownButton<ListStatus>(
                                value: item.targetStatus,
                                isDense: true,
                                underline: const SizedBox.shrink(),
                                items: ListStatus.values
                                    .map(
                                      (s) => DropdownMenuItem(
                                        value: s,
                                        child: Text(
                                          s.label(l10n),
                                          style: const TextStyle(fontSize: 12),
                                        ),
                                      ),
                                    )
                                    .toList(),
                                onChanged: (status) {
                                  if (status == null) return;
                                  setState(() {
                                    _batchItems[index] =
                                        item.copyWith(targetStatus: status);
                                  });
                                },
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
    );
  }
}
