import 'package:flutter_test/flutter_test.dart';
import 'package:miani/core/utils/text_cleaner.dart';
import 'package:miani/core/utils/time_formatter.dart';
import 'package:miani/core/utils/title_selector.dart';
import 'package:miani/features/catalog/domain/aggregated_rating.dart';
import 'package:miani/features/catalog/domain/anime_summary.dart';
import 'package:miani/features/library/data/backup_service.dart';
import 'package:miani/features/library/domain/library_entry.dart';
import 'package:miani/features/library/domain/list_status.dart';
import 'package:miani/features/settings/domain/app_settings.dart';

void main() {
  group('AggregatedRating', () {
    test('normalizes Shikimori, MAL, and AniList to 5-point scale', () {
      const rating = AggregatedRating(
        shikimoriScore10: 9.0, // 4.5
        malScore10: 9.4, // 4.7
        anilistScore100: 92, // 4.6
      );
      expect(rating.average5, closeTo(4.6, 0.001));
      expect(rating.sourceCount, 3);
      expect(rating.formattedAverage, '4.6');
    });

    test('handles missing sources gracefully', () {
      const rating = AggregatedRating(shikimoriScore10: 8.4);
      expect(rating.average5, closeTo(4.2, 0.001));
      expect(rating.sourceCount, 1);

      const empty = AggregatedRating();
      expect(empty.average5, isNull);
      expect(empty.formattedAverage, '—');
    });
  });

  group('TitleSelector', () {
    test('prefers Russian when locale is ru with fallback', () {
      expect(
        TitleSelector.pickTitle(
          localeCode: 'ru',
          russian: 'Атака титанов',
          english: 'Attack on Titan',
        ),
        'Атака титанов',
      );
      expect(
        TitleSelector.pickTitle(
          localeCode: 'ru',
          russian: '',
          english: 'Frieren',
          romaji: 'Sousou no Frieren',
        ),
        'Frieren',
      );
    });

    test('strips BBCode and HTML tags from descriptions', () {
      expect(
        TitleSelector.stripMarkup('[character=1]Эрен[/character]<br>Тест &amp; ok'),
        'Эрен\nТест & ok',
      );
    });
  });

  group('OcrTextCleaner', () {
    test('removes episode badges, HD noise, statuses, and duplicates', () {
      const raw = '''
HD
1080p
Просмотрено
• Атака титанов HD 25 из 25
Атака титанов (2013)
12 эп.
Фрирен: Провожающая в последний путь - Просмотрено
Solo Leveling 1080p
---
''';
      final titles = OcrTextCleaner.extractTitles(raw);
      expect(titles, [
        'Атака титанов',
        'Фрирен: Провожающая в последний путь',
        'Solo Leveling',
      ]);
    });
  });

  group('BackupService', () {
    test('round-trips library entries and settings JSON', () {
      const service = BackupService();
      final entry = LibraryEntry(
        anime: const AnimeSummary(
          shikimoriId: 52991,
          malId: 52991,
          name: 'Sousou no Frieren',
          russian: 'Фрирен: Провожающая в последний путь',
        ),
        status: ListStatus.watching,
        lastEpisode: 12,
        translationId: 610,
        translationTitle: 'AniLibria.TV',
        positionSeconds: 345,
        updatedAt: DateTime.utc(2026, 12, 1),
      );
      const settings = AppSettings(localeCode: 'ru', autoSkipOpening: true);

      final encoded = service.encode(entries: [entry], settings: settings);
      final decoded = service.decode(encoded);

      expect(decoded.entries.length, 1);
      expect(decoded.entries.first.shikimoriId, 52991);
      expect(decoded.entries.first.status, ListStatus.watching);
      expect(decoded.entries.first.lastEpisode, 12);
      expect(decoded.entries.first.translationTitle, 'AniLibria.TV');
      expect(decoded.entries.first.positionSeconds, 345);
      expect(decoded.settings?.autoSkipOpening, isTrue);
    });
  });

  group('formatSeconds', () {
    test('formats mm:ss and hh:mm:ss', () {
      expect(formatSeconds(0), '00:00');
      expect(formatSeconds(85), '01:25');
      expect(formatSeconds(3723), '1:02:03');
    });
  });
}
