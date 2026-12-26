import 'package:miani/features/catalog/domain/anime_summary.dart';
import 'package:miani/features/library/domain/list_status.dart';

class OcrBatchItem {
  const OcrBatchItem({
    required this.query,
    this.matches = const [],
    this.selectedAnime,
    this.selected = false,
    this.targetStatus = ListStatus.completed,
    this.isSearching = false,
    this.searched = false,
  });

  final String query;
  final List<AnimeSummary> matches;
  final AnimeSummary? selectedAnime;
  final bool selected;
  final ListStatus targetStatus;
  final bool isSearching;
  final bool searched;

  OcrBatchItem copyWith({
    List<AnimeSummary>? matches,
    AnimeSummary? selectedAnime,
    bool? selected,
    ListStatus? targetStatus,
    bool? isSearching,
    bool? searched,
  }) {
    return OcrBatchItem(
      query: query,
      matches: matches ?? this.matches,
      selectedAnime: selectedAnime ?? this.selectedAnime,
      selected: selected ?? this.selected,
      targetStatus: targetStatus ?? this.targetStatus,
      isSearching: isSearching ?? this.isSearching,
      searched: searched ?? this.searched,
    );
  }
}
