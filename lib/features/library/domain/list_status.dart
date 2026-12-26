import 'package:miani/l10n/app_localizations.dart';

/// User list tabs matching Anixart/Shikimori semantics.
enum ListStatus {
  watching('watching'),
  planToWatch('plan_to_watch'),
  completed('completed'),
  onHold('on_hold'),
  dropped('dropped'),
  notWatching('not_watching');

  const ListStatus(this.key);

  final String key;

  String label(AppLocalizations l10n) => switch (this) {
        ListStatus.watching => l10n.listWatching,
        ListStatus.planToWatch => l10n.listPlanToWatch,
        ListStatus.completed => l10n.listCompleted,
        ListStatus.onHold => l10n.listOnHold,
        ListStatus.dropped => l10n.listDropped,
        ListStatus.notWatching => l10n.listNotWatching,
      };

  static ListStatus fromKey(String? key) {
    for (final status in ListStatus.values) {
      if (status.key == key) return status;
    }
    return ListStatus.planToWatch;
  }
}
